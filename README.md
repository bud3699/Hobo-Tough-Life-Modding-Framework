# Hobo: Tough Life Modding Framework 

This is a framework for Hobo: Tough Life that allows for the creation and loading of custom mods. It is the first project aimed at making the game fully moddable by providing a foundation for adding new content.

The framework is built on BepInEx and uses a JSON-based system to make adding content as easy as possible. Instead of writing code, you can define your items, models, and recipes in simple text files, and the framework will handle injecting them into the game.

**Note: This project is in its very early stages. Expect bugs, and please back up your save files before using any mods.**

## Getting Started

### For Players
I created an installation guide: [Installation Guide](./docs/Installation_Guide.md)

### For Modders
I didn't get to write a modding guide yet but if you really want to get started you can come and ask me on my Discord server where I'll be more than happy to help: https://discord.gg/r4jPS4MeYG

## Repository Layout

```
docs/        Installation guide, modding guide, developer guide, item ID dump
src/         HoboModFramework (the BepInEx plugin) and HoboMod.DevTools
examples/    Example mods (ShowcaseMod, TestConsumableMod)
```

Ready-to-use builds are published on the Releases page.

### Building from source

Install BepInEx 6 IL2CPP into your game folder and run the game once, then:

```
dotnet build HoboModFramework.sln
```

The first build automatically copies the DLLs it needs from your game install into `src/HoboModFramework/lib/` (Windows, Linux/Proton and macOS Steam installs are auto-detected). If your game isn't found, set the `HOBO_GAME_DIR` environment variable to the game folder, or run the script yourself:

```
# Windows (PowerShell)
./tools/setup-lib.ps1 -GameDir "D:\Games\Hobo Tough Life"

# Linux / macOS
tools/setup-lib.sh --game-dir "/path/to/Hobo Tough Life"
```

