# PowerShell 7+, check_battle_ui_contract.ps1, Windows/Unity; compile staged Battle/Grid source against metadata APIs, no collaborator execution.
param(
    [Parameter(Mandatory = $true)][string]$UnityEditorData,
    [string]$MetadataDirectory = '.local/addressed-dlls'
)
$ErrorActionPreference = 'Stop'
$project_root = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $project_root
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    $references = @(
        (Join-Path $MetadataDirectory 'Assembly-CSharp.dll'),
        (Join-Path $MetadataDirectory 'UnityEngine.UI.dll'),
        (Join-Path $UnityEditorData 'Managed/UnityEngine/UnityEngine.CoreModule.dll'),
        (Join-Path $UnityEditorData 'Managed/UnityEngine/UnityEngine.UIModule.dll'),
        (Join-Path $UnityEditorData 'UnityReferenceAssemblies/unity-4.8-api/Facades/netstandard.dll')
    )
    foreach ($reference in $references) {
        if (-not (Test-Path -LiteralPath $reference -PathType Leaf)) { throw "Missing reference: $reference" }
    }
    New-Item -ItemType Directory -Path '.local/state-core-check' -Force | Out-Null
    foreach ($type in @('OriginalBattle', 'OriginalOnlyNavigation')) {
        $sources = Get-ChildItem -LiteralPath ('RecoverySources/' + $type) -Filter '*.cs' | ForEach-Object FullName
        $arguments = @('/nologo', '/target:library', '/nowarn:0436', ('/out:.local/state-core-check/' + $type + '.ContractCompile.dll')) +
            @($references | ForEach-Object { '/reference:' + $_ }) + @($sources)
        & $compiler @arguments
        if ($LASTEXITCODE -ne 0) { throw "$type API compilation failed: $LASTEXITCODE" }
        Write-Output "$type staged source API compilation passed; full runtime dependencies were not executed."
    }
} finally {
    Pop-Location
}
