#Requires -Version 5.1
[CmdletBinding()]
param([string]$AndroidSdkPath='', [string]$JavaHome='', [switch]$SkipAndroidLicenses, [switch]$SkipTests)
$ErrorActionPreference='Stop'
try {
    . (Join-Path $PSScriptRoot '_Idara.Common.ps1')
    Assert-IdaraWindows
    $project = Resolve-IdaraProject
    Write-IdaraStep 'Vérification de Git et Flutter'
    $git = Find-IdaraCommand 'git'; $flutter = Find-IdaraCommand 'flutter'
    Invoke-IdaraCommand -FilePath $git -ArgumentList @('--version')
    Assert-IdaraFlutter $flutter
    $tools = Resolve-IdaraToolchain -AndroidSdkPath $AndroidSdkPath -JavaHome $JavaHome
    Write-IdaraStep 'Configuration Android et JDK 21'
    Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('config','--android-sdk',$tools.Sdk)
    Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('config','--jdk-dir',$tools.Jdk)
    $manager = Join-Path $tools.Sdk 'cmdline-tools\latest\bin\sdkmanager.bat'
    if (-not (Test-Path -LiteralPath $manager -PathType Leaf)) {
        throw 'sdkmanager.bat absent. Android Studio > SDK Manager > SDK Tools : installer Android SDK Command-line Tools (latest).'
    }
    if (-not $SkipAndroidLicenses) {
        Write-IdaraStep 'Licences Android : lire et répondre vous-même aux demandes'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('doctor','--android-licenses')
    }
    Write-IdaraStep 'Installation des composants Android nécessaires (téléchargement Internet)'
    Invoke-IdaraCommand -FilePath $manager -ArgumentList @('--install','platform-tools','platforms;android-36','build-tools;36.0.0','ndk;28.2.13676358')
    Assert-IdaraAndroidPackages $tools
    Push-Location -LiteralPath $project
    try {
        # L’archive contient le vrai historique, sans configuration Git d’un autre poste.
        $bundle = Join-Path $project 'HISTORIQUE_GIT.bundle'
        if ((-not (Test-Path -LiteralPath (Join-Path $project '.git'))) -and (Test-Path -LiteralPath $bundle)) {
            Write-IdaraStep 'Restauration de l’historique Git fourni (aucune contribution créée)'
            Invoke-IdaraCommand -FilePath $git -ArgumentList @('init','-b','main')
            Invoke-IdaraCommand -FilePath $git -ArgumentList @('fetch',$bundle,'main')
            Invoke-IdaraCommand -FilePath $git -ArgumentList @('reset','--mixed','FETCH_HEAD')
        }
        Write-IdaraStep 'Diagnostic Flutter'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('doctor','-v')
        Write-IdaraStep 'Installation des dépendances du projet'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('pub','get','--enforce-lockfile')
        Write-IdaraStep 'Analyse statique'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('analyze')
        if (-not $SkipTests) {
            Write-IdaraStep 'Tests Flutter sur ce PC : le résultat affiché est le résultat réel'
            Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('test','--concurrency=1')
        }
    } finally { Pop-Location }
    Write-Host "`nPréparation terminée. Brancher un Android puis lancer RUN_DEMO.ps1." -ForegroundColor Green
    Write-Host 'Aucun compte Firebase n’est nécessaire pour DEMO. Aucun APK n’a été compilé par ce script.'
} catch { Write-Host ("`nERREUR : " + $_.Exception.Message) -ForegroundColor Red; exit 1 }
