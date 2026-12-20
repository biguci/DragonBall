# PowerShell 7, build_offline_preview.ps1, Windows licensed Unity 6000.6.7f1; populate an isolated build copy, execute preview checks, export Xcode.
param(
    [string]$UnityEditor = 'E:/DragonBallBuildTools/Unity-6000.6.7f1/Editor/Unity.exe',
    [Parameter(Mandatory=$true)][string]$BuildProject
)
$ErrorActionPreference='Stop'
$repoRoot=Split-Path -Parent $PSScriptRoot
$sourceProject=Join-Path $repoRoot 'RecoveredUnity'
$buildRoot=[IO.Path]::GetFullPath($BuildProject)
if ($buildRoot.StartsWith($sourceProject,[StringComparison]::OrdinalIgnoreCase)) { throw 'Choose an isolated build directory outside RecoveredUnity' }
if (-not (Test-Path -LiteralPath $UnityEditor -PathType Leaf)) { throw "Unity Editor missing: $UnityEditor" }
New-Item -ItemType Directory -Path $buildRoot -Force | Out-Null
foreach($folder in @('Assets','Packages','ProjectSettings')) {
    $targetFolder=Join-Path $buildRoot $folder
    New-Item -ItemType Directory -Path $targetFolder -Force | Out-Null
    Copy-Item -Path (Join-Path $sourceProject "$folder/*") -Destination $targetFolder -Recurse -Force
}
$editorFolder=Join-Path $buildRoot 'Assets/Editor'
New-Item -ItemType Directory -Path $editorFolder -Force | Out-Null
foreach($name in @('LimitedPartnerChecks.cs','OfflineStateIntegrationAudit.cs','OfflinePreviewBuild.cs','OfflineContentAudit.cs','AdvancedBattleAudit.cs','InventoryRulesAudit.cs')) {
    Copy-Item -LiteralPath (Join-Path $repoRoot "Verification/$name") -Destination $editorFolder -Force
}
foreach($step in @('Advanced','Inventory','Content','Smoke','Export')) {
    $method=if($step -eq 'Content'){'OfflineContentAudit.Run'}elseif($step -eq 'Advanced'){'AdvancedBattleAudit.Run'}elseif($step -eq 'Inventory'){'InventoryRulesAudit.Run'}else{"OfflinePreviewBuild.$step"}
    $arguments=@('-batchmode','-projectPath',('"'+$buildRoot+'"'),'-executeMethod',$method,'-logFile',('"'+(Join-Path $buildRoot "preview-$step.log")+'"'))
    if($step -ne 'Smoke') { $arguments += '-nographics' }
    $process=Start-Process -FilePath $UnityEditor -ArgumentList $arguments -WindowStyle Hidden -PassThru
    $process.WaitForExit()
    Write-Output "Preview $step Unity exit code: $($process.ExitCode)"
    if($process.ExitCode -ne 0) { throw "Preview $step failed; inspect $(Join-Path $buildRoot "preview-$step.log")" }
}
Get-Content -LiteralPath (Join-Path $buildRoot 'offline-preview-export.json')
Write-Output "Validated Xcode preview: $(Join-Path $buildRoot 'OfflinePreviewXcode')"
