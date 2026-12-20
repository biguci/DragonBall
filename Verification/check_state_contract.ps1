# PowerShell 7+, check_state_contract.ps1, Windows/Unity; compile-only API check, not dependency implementations or gameplay.
param(
    [Parameter(Mandatory = $true)][string]$UnityEditorData,
    [string]$MetadataDll = '.local/addressed-dlls/Assembly-CSharp.dll'
)
$ErrorActionPreference = 'Stop'
$project_root = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $project_root
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
    $references = @(
        (Resolve-Path -LiteralPath $MetadataDll).Path,
        (Join-Path $UnityEditorData 'Managed/UnityEngine/UnityEngine.CoreModule.dll'),
        (Join-Path $UnityEditorData 'Managed/UnityEngine/UnityEngine.JSONSerializeModule.dll'),
        (Join-Path $UnityEditorData 'UnityReferenceAssemblies/unity-4.8-api/Facades/netstandard.dll')
    )
    foreach ($reference in $references) {
        if (-not (Test-Path -LiteralPath $reference -PathType Leaf)) { throw "Missing reference: $reference" }
    }
    New-Item -ItemType Directory -Path '.local/state-core-check' -Force | Out-Null
    $sources = Get-ChildItem -LiteralPath 'RecoveredUnity/Assets/Scripts/Assembly-CSharp/StateRecovery' -Filter '*.cs' | ForEach-Object FullName
    $arguments = @('/nologo', '/target:library', '/nowarn:0436', '/out:.local/state-core-check/OriginalState.ContractCompile.dll') +
        @($references | ForEach-Object { '/reference:' + $_ }) + @($sources)
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0) { throw "OriginalState API compilation failed: $LASTEXITCODE" }
    Write-Output 'All OriginalState sources compile against original metadata contracts and Unity references; dependency behavior was not executed.'
} finally {
    Pop-Location
}
