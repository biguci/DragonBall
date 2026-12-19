# Dependencies

`RecoveredUnity/Assets/Plugins/MoonSharp.Interpreter.dll` is the `net40-client`
assembly from the official **MoonSharp 2.0.0.0** NuGet package.

- Package: https://www.nuget.org/packages/MoonSharp/2.0.0
- Package artifact: https://api.nuget.org/v3-flatcontainer/moonsharp/2.0.0/moonsharp.2.0.0.nupkg
- License: MIT, included at `RecoveredUnity/Assets/Plugins/MoonSharp.LICENSE.txt`.
- Package copyright: 2014–2016 Marco Mastropaolo.

This dependency matches the managed assembly version observed in the APK.
The DLL used by the restored project is the real library, not a metadata stub.

Inspection dependencies are pinned in `requirements.txt` and remain outside the game.
Cpp2IL, ILSpy, AssetRipper, Unity CLI and actionlint executables are excluded from Git.
