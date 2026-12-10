# Library References

This folder holds the DLLs needed to build the Framework (NOT a mod using it). They are NOT in the
repository because they are copyrighted - they are copied from your own game install.

## Automatic setup

`dotnet build` fills this folder automatically the first time (see `src/lib.targets`). You can also run it by hand:

```
# Windows (PowerShell)
./tools/setup-lib.ps1 [-GameDir "D:\Games\Hobo Tough Life"] [-Force]

# Linux / macOS
tools/setup-lib.sh [--game-dir "/path/to/Hobo Tough Life"] [--force]
```

The scripts look for your Steam install (including extra Steam library folders) and copy every DLL from
`[Game]/BepInEx/core/` and `[Game]/BepInEx/interop/` into this folder. You can also set `HOBO_GAME_DIR`.

**Requirements:** BepInEx 6 IL2CPP installed in the game folder, and the game run once so BepInEx
generates `BepInEx/interop/`.

Use `-p:HoboSkipLibSetup=true` to skip the automatic step (CI does this by putting the DLLs here first).
