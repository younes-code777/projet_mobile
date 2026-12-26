#Requires -Version 5.1
[CmdletBinding()]
param([string]$DeviceId='', [string]$AndroidSdkPath='', [string]$JavaHome='')
$ErrorActionPreference='Stop'
try {
    . (Join-Path $PSScriptRoot '_Idara.Common.ps1')
    Assert-IdaraWindows
    $project = Resolve-IdaraProject
    [void](Find-IdaraCommand 'git')
    $flutter = Find-IdaraCommand 'flutter'; Assert-IdaraFlutter $flutter
    $tools = Resolve-IdaraToolchain -AndroidSdkPath $AndroidSdkPath -JavaHome $JavaHome
    Assert-IdaraAndroidPackages $tools
    $device = Select-IdaraAndroidDevice -Flutter $flutter -DeviceId $DeviceId
    Push-Location -LiteralPath $project
    try {
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('pub','get','--enforce-lockfile')
        Write-IdaraStep 'Lancement Android en DEMO : SQLite local, aucun identifiant Firebase'
        Invoke-IdaraCommand -FilePath $flutter -ArgumentList @('run','--dart-define=APP_MODE=DEMO','-d',$device)
    } finally { Pop-Location }
} catch { Write-Host ("`nERREUR : " + $_.Exception.Message) -ForegroundColor Red; exit 1 }
