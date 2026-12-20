# PowerShell 7+, run_checks.ps1, Windows / .NET Framework 4.x; isolated restored C# checks.
$ErrorActionPreference = 'Stop'
$project_root = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $project_root
try {
    $compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (-not (Test-Path -LiteralPath $compiler)) { throw 'The .NET Framework C# compiler is unavailable' }
    New-Item -ItemType Directory -Path '.local' -Force | Out-Null
    $source_root = 'RecoveredUnity\Assets\Scripts\Assembly-CSharp'
    $managed_sources = Get-ChildItem -LiteralPath $source_root -Filter '*.cs' |
        # Unity-backed providers are compiled and exercised by RecoveredProjectAudit in the real Editor.
        Where-Object Name -notin @('OriginalCombatRules.cs', 'OriginalCombatData.cs', 'TTRTRes.cs', 'OriginalBuildProfile14.cs', 'OriginalGameData.cs', 'OriginalCustom92.cs', 'OriginalFxLib.Catalog.cs', 'TTRTConfig.cs', 'TTRTSession.cs') |
        ForEach-Object { Join-Path $source_root $_.Name }
    $bridge_arguments = @('/nologo', '/target:exe', '/out:.local\CombatBridgeChecks.exe',
        '/reference:RecoveredUnity\Assets\Plugins\MoonSharp.Interpreter.dll') +
        @($managed_sources) + @('Verification\CombatBridgeChecks.cs')
    & $compiler @bridge_arguments
    if ($LASTEXITCODE -ne 0) { throw "Combat bridge compilation failed: $LASTEXITCODE" }
    Copy-Item -LiteralPath 'RecoveredUnity/Assets/Plugins/MoonSharp.Interpreter.dll' -Destination '.local/MoonSharp.Interpreter.dll'
    & '.\.local\CombatBridgeChecks.exe' 'RecoveredUnity\Assets\Resources\originalcombatlua\battle_skill.txt'
    if ($LASTEXITCODE -ne 0) { throw "Combat bridge checks failed: $LASTEXITCODE" }
    & $compiler /nologo /target:exe '/out:.local\CombatSlotsChecks.exe' (Join-Path $source_root 'OriginalCombatRules.cs') 'Verification\CombatSlotsChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "Slot compilation failed: $LASTEXITCODE" }
    & '.\.local\CombatSlotsChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "Native-derived slot checks failed: $LASTEXITCODE" }
    $pure_sources = @('PatrolTask15.cs', 'OriginalCombatGeometry.cs', 'OriginalCocosTransform.cs',
        'OriginalMail14.cs', 'OriginalMailAttachment14.cs', 'OriginalFusionRules14.cs',
        'OriginalCombatRoles13.cs', 'OriginalUiLayout142.cs') |
        ForEach-Object { Join-Path $source_root $_ }
    & $compiler /nologo /target:exe '/out:.local\PureNativeChecks.exe' @pure_sources 'Verification\PureNativeChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "Pure native-derived compilation failed: $LASTEXITCODE" }
    & '.\.local\PureNativeChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "Pure native-derived checks failed: $LASTEXITCODE" }
    & $compiler /nologo /target:exe '/out:.local\SettlementChecks.exe' (Join-Path $source_root 'OriginalBattleSettlement.cs') 'Verification\SettlementChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "Battle settlement compilation failed: $LASTEXITCODE" }
    & '.\.local\SettlementChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "Battle settlement checks failed: $LASTEXITCODE" }
    & $compiler /nologo /target:exe '/out:.local\LimitedPartnerChecks.exe' (Join-Path $source_root 'OriginalLimitedPartner15.cs') (Join-Path $source_root 'OriginalLimitedPartnerConfig15.cs') 'Verification\LimitedPartnerChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "Limited partner compilation failed: $LASTEXITCODE" }
    & '.\.local\LimitedPartnerChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "Limited partner lifecycle checks failed: $LASTEXITCODE" }
    & $compiler /nologo /target:exe '/out:.local\CombatContentChecks.exe' (Join-Path $source_root 'OriginalProgression13.cs') (Join-Path $source_root 'OriginalNativeCommands141.cs') (Join-Path $source_root 'OriginalSkillMesh15.cs') 'Verification\CombatContentChecks.cs'
    if ($LASTEXITCODE -ne 0) { throw "Combat content compilation failed: $LASTEXITCODE" }
    & '.\.local\CombatContentChecks.exe'
    if ($LASTEXITCODE -ne 0) { throw "Combat content checks failed: $LASTEXITCODE" }

} finally {
    Pop-Location
}
