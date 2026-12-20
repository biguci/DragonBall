# PowerShell 7+, check_state_core.ps1, Windows/.NET Framework; actual staged State sources, no runtime collaborator stubs.
$ErrorActionPreference = 'Stop'
$project_root = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $project_root
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    New-Item -ItemType Directory -Path '.local/state-core-check' -Force | Out-Null
    & $compiler /nologo /target:exe '/out:.local\state-core-check\StateCoreChecks.exe' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Counters.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Schema.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Constructor.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Migrations.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Equipment.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Partners.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\StateRecovery\OriginalState.Tracking.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\OriginalSummon141.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\OriginalMail14.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\OriginalMailAttachment14.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\PatrolTask15.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\PetOwn15.cs' `
        'RecoveredUnity\Assets\Scripts\Assembly-CSharp\RuneLv15.cs' 'Verification\StateCoreChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "State core compilation failed: $LASTEXITCODE" }
    & '.\.local\state-core-check\StateCoreChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "State core checks failed: $LASTEXITCODE" }
} finally {
    Pop-Location
}
