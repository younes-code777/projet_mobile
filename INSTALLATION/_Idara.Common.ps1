#Requires -Version 5.1
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
function Assert-IdaraWindows {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
        throw 'Ce script cible Windows et un appareil Android. Il ne lance aucune compilation sur macOS.'
    }
}
function Write-IdaraStep([string]$Message) { Write-Host "`n=== $Message ===" -ForegroundColor Cyan }
function Resolve-IdaraProject {
    foreach ($candidate in @((Join-Path $PSScriptRoot '..\PROJET'), (Join-Path $PSScriptRoot '..'))) {
        if (Test-Path -LiteralPath (Join-Path $candidate 'pubspec.yaml') -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    throw 'PROJET/pubspec.yaml introuvable. Extraire toute l’archive avant de lancer les scripts.'
}
function Find-IdaraCommand([string]$Name) {
    $cmd = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $cmd) { throw "Commande '$Name' absente du PATH. Consulter INSTALLATION_WINDOWS.md puis rouvrir PowerShell." }
    return $cmd.Source
}
function Invoke-IdaraCommand {
    param([Parameter(Mandatory=$true)][string]$FilePath, [string[]]$ArgumentList=@())
    & $FilePath @ArgumentList
    $code = $LASTEXITCODE
    if ($code -ne 0) { throw "Échec de '$([IO.Path]::GetFileName($FilePath))' (code $code). Lire le message ci-dessus ; l’étape suivante n’a pas été exécutée." }
}
function Read-IdaraJson {
    param([string]$Text, [ValidateSet('Object','Array')][string]$Kind='Object')
    $open = '{'; $close = '}'
    if ($Kind -eq 'Array') { $open = '['; $close = ']' }
    $first = $Text.IndexOf($open); $last = $Text.LastIndexOf($close)
    if ($first -lt 0 -or $last -lt $first) { throw 'La commande Flutter n’a pas retourné de JSON lisible. Exécuter flutter doctor -v.' }
    return ($Text.Substring($first, $last-$first+1) | ConvertFrom-Json)
}
function Assert-IdaraFlutter([string]$Flutter) {
    $raw = & $Flutter --version --machine
    if ($LASTEXITCODE -ne 0) { throw 'Flutter ne démarre pas. Vérifier Git, le PATH et le SDK Flutter.' }
    $version = Read-IdaraJson -Text ($raw -join "`n")
    if ($version.frameworkVersion -ne '3.44.0') {
        throw "Flutter $($version.frameworkVersion) trouvé. Installer Flutter stable 3.44.0 pour conserver les versions vérifiées du projet (Dart 3.12.0). Ne pas lancer flutter upgrade."
    }
    if ($version.dartSdkVersion -notmatch '^3\.12\.') { throw "Version Dart inattendue : $($version.dartSdkVersion). Utiliser le Dart fourni avec Flutter 3.44.0." }
    Write-Host "Flutter $($version.frameworkVersion), Dart $($version.dartSdkVersion)" -ForegroundColor Green
}
function Resolve-IdaraToolchain {
    param([string]$AndroidSdkPath='', [string]$JavaHome='')
    $sdkCandidates = @($AndroidSdkPath, $env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)
    if ($env:LOCALAPPDATA) { $sdkCandidates += (Join-Path $env:LOCALAPPDATA 'Android\Sdk') }
    $sdk = $null
    foreach ($p in $sdkCandidates) {
        if ($p -and (Test-Path -LiteralPath $p -PathType Container)) { $sdk = (Resolve-Path -LiteralPath $p).Path; break }
    }
    if (-not $sdk) { throw 'Android SDK introuvable. Installer Android Studio et ses SDK Tools, ou préciser -AndroidSdkPath.' }
    $javaCandidates = @($JavaHome)
    if ($env:ProgramFiles) { $javaCandidates += (Join-Path $env:ProgramFiles 'Android\Android Studio\jbr') }
    $javaCandidates += $env:JAVA_HOME
    $jdk = $null
    foreach ($p in $javaCandidates) {
        if ($p -and (Test-Path -LiteralPath (Join-Path $p 'bin\java.exe') -PathType Leaf)) { $jdk = (Resolve-Path -LiteralPath $p).Path; break }
    }
    if (-not $jdk) { throw 'JDK introuvable. Utiliser le JBR 21 d’Android Studio ou installer un JDK 21 et préciser -JavaHome.' }
    # java -version écrit sur stderr ; Process évite les faux NativeCommandError de PowerShell 5.1.
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.FileName = Join-Path $jdk 'bin\java.exe'; $info.Arguments = '-version'
    $info.UseShellExecute = $false; $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true; $info.RedirectStandardError = $true
    $proc = New-Object System.Diagnostics.Process; $proc.StartInfo = $info
    [void]$proc.Start()
    $javaText = $proc.StandardOutput.ReadToEnd() + $proc.StandardError.ReadToEnd()
    $proc.WaitForExit(); $javaExit = $proc.ExitCode; $proc.Dispose()
    if ($javaExit -ne 0 -or $javaText -notmatch 'version\s+"21[\."]') {
        throw "JDK 21 requis par cette procédure reproductible. JDK détecté : $javaText Utiliser -JavaHome avec un JDK 21."
    }
    $env:JAVA_HOME = $jdk; $env:ANDROID_HOME = $sdk; $env:ANDROID_SDK_ROOT = $sdk
    $env:Path = (Join-Path $jdk 'bin') + [IO.Path]::PathSeparator + (Join-Path $sdk 'platform-tools') + [IO.Path]::PathSeparator + $env:Path
    return @{ Sdk=$sdk; Jdk=$jdk; Adb=(Join-Path $sdk 'platform-tools\adb.exe') }
}
function Assert-IdaraAndroidPackages([hashtable]$Tools) {
    foreach ($part in @('platform-tools\adb.exe','platforms\android-36\android.jar','build-tools\36.0.0','ndk\28.2.13676358')) {
        if (-not (Test-Path -LiteralPath (Join-Path $Tools.Sdk $part))) {
            throw "Composant Android absent : $part. Exécuter INSTALL_WINDOWS.ps1, ou l’installer dans Android Studio > SDK Manager."
        }
    }
}
function Select-IdaraAndroidDevice {
    param([string]$Flutter, [string]$DeviceId='')
    $raw = & $Flutter devices --machine
    if ($LASTEXITCODE -ne 0) { throw 'Impossible de détecter les appareils. Vérifier le câble USB et adb devices.' }
    $all = @(Read-IdaraJson -Text ($raw -join "`n") -Kind Array)
    $devices = @($all | Where-Object { $_.targetPlatform -like 'android-*' -and $_.isSupported })
    if ($DeviceId) {
        $chosen = @($devices | Where-Object { $_.id -eq $DeviceId })
        if ($chosen.Count -ne 1) { throw "Appareil Android '$DeviceId' non disponible. Exécuter flutter devices ; autoriser le débogage USB sur le téléphone." }
        return $chosen[0].id
    }
    if ($devices.Count -eq 0) { throw 'Aucun Android détecté. Brancher le téléphone, activer Débogage USB, accepter l’autorisation RSA, puis relancer. Voir le guide.' }
    if ($devices.Count -gt 1) {
        $listing = ($devices | ForEach-Object { "$($_.name) : $($_.id)" }) -join '; '
        throw "Plusieurs Android détectés : $listing. Relancer avec -DeviceId ID."
    }
    return $devices[0].id
}
