# Runtime dependencies

- MoonSharp.Interpreter 2.0.0.0: existing MIT-licensed runtime for the original Lua bridge.
- Legacy spine-csharp: 29 unmodified source files from EsotericSoftware/spine-runtimes commit `81eb9c49b436f803394b055a733c7129c0a9471f`. Original Spine Runtimes Software License v2.3 headers and `Assets/ThirdParty/SpineLegacy/LICENSE.txt` are retained. `Json.cs` retains Calvin Rien's MIT notice separately. File hashes: `reports/spine-runtime-upstream.json`.

The compatibility adapter and Unity renderers live outside the unmodified upstream runtime. The adapter normalizes legacy JSON in memory; original Resources bytes are preserved. All 241 actor files were parsed and all 1,209 animations sampled with finite geometry (399,271 sampled vertices). These are Editor/isolated checks, not device observations.

MoonSharp provenance: official net40-client assembly from https://www.nuget.org/packages/MoonSharp/2.0.0 (https://api.nuget.org/v3-flatcontainer/moonsharp/2.0.0/moonsharp.2.0.0.nupkg), copyright 2014–2016 Marco Mastropaolo. This matches the managed assembly version observed in the APK. Inspection dependencies are pinned in requirements.txt and stay outside the game; Cpp2IL, ILSpy, AssetRipper, Unity CLI and actionlint executables are excluded from Git.
