#Requires -Version 5.1
[CmdletBinding()]
param([switch]$InstallOnDevice, [string]$DeviceId='', [string]$AndroidSdkPath='', [string]$JavaHome='')
$ErrorActionPreference='Stop'
try {
    . (Join-Path $PSScriptRoot '_Idara.Common.ps1')
    Assert-IdaraWindows
    $project = Resolve-IdaraProject
    [void](Find-IdaraCommand 'git')
    $flutter = Find-IdaraCommand 'flutter'; Assert-IdaraFlutter $flutter
    $tools = Resolve-IdaraToolchain -AndroidSdkPath $AndroidSdkPath -JavaHome $JavaHome
    Assert-IdaraAndroidPackages $tools
    $device = $null
    if ($InstallOnDevice) { $device = Select-IdaraAndroidDevice -Flutter $flutter -DeviceId $DeviceId }
    Push-Location -LiteralPath $project
    try {
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('pub','get','--enforce-lockfile')
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('analyze')
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('test','--concurrency=1')
        Write-IdaraStep 'Compilation APK release DEMO sur Windows'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('build','apk','--release','--dart-define=APP_MODE=DEMO')
        $apk = Join-Path $project 'build\app\outputs\flutter-apk\app-release.apk'
        if (-not (Test-Path -LiteralPath $apk -PathType Leaf)) { throw 'Flutter a terminé sans APK au chemin attendu. Vérifier le journal de compilation.' }
        if ((Get-Item -LiteralPath $apk).Length -eq 0) { throw 'L’APK produit est vide.' }
        $dist = Join-Path $project 'dist'; [void](New-Item -ItemType Directory -Force -Path $dist)
        $delivery = Join-Path $dist 'Idara_RDV_DEMO.apk'; Copy-Item -LiteralPath $apk -Destination $delivery -Force
        Write-Host "`nAPK réellement produit : $delivery" -ForegroundColor Green
        Write-Host 'Signature de développement pour la soutenance ; aucune publication Play Store.'
        if ($InstallOnDevice) {
            Invoke-IdaraCommand -FilePath $tools.Adb -ArgumentList @('-s',$device,'install','-r',$delivery)
            Write-Host 'Installation terminée. Ouvrir Idara RDV sur le téléphone.' -ForegroundColor Green
        }
    } finally { Pop-Location }
} catch { Write-Host ("`nERREUR : " + $_.Exception.Message) -ForegroundColor Red; exit 1 }
