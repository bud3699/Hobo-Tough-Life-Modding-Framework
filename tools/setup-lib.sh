#!/usr/bin/env bash
# Populates src/HoboModFramework/lib/ from your Hobo: Tough Life install (needs BepInEx 6 IL2CPP
# installed and the game run once so BepInEx/interop exists). Works on Linux (Steam / Proton),
# macOS and WSL. Windows users: use setup-lib.ps1 (the build runs the right one automatically).
#
# Usage: tools/setup-lib.sh [-g|--game-dir PATH] [-f|--force]
# Or set HOBO_GAME_DIR to the game folder.
set -euo pipefail

APP_ID=632300
GAME_FOLDER="Hobo Tough Life"
REQUIRED=(0Harmony.dll Assembly-CSharp-firstpass.dll Assembly-CSharp.dll BepInEx.Core.dll
  BepInEx.Unity.IL2CPP.dll Il2CppInterop.Runtime.dll Il2CppSystem.dll Il2Cppmscorlib.dll
  Unity.Addressables.dll Unity.ResourceManager.dll Unity.TextMeshPro.dll
  UnityEngine.AnimationModule.dll UnityEngine.AssetBundleModule.dll UnityEngine.AudioModule.dll
  UnityEngine.CoreModule.dll UnityEngine.ImageConversionModule.dll UnityEngine.InputLegacyModule.dll
  UnityEngine.UI.dll UnityEngine.dll)

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
lib_dir="$(cd "$script_dir/.." && pwd)/src/HoboModFramework/lib"
game_dir="${HOBO_GAME_DIR:-}"
force=0

while [ $# -gt 0 ]; do
  case "$1" in
    -g|--game-dir) game_dir="${2:-}"; shift 2 ;;
    -f|--force) force=1; shift ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

missing_required() {
  local f; for f in "${REQUIRED[@]}"; do [ -f "$lib_dir/$f" ] || echo "$f"; done
}

if [ "$force" -eq 0 ] && [ -z "$(missing_required)" ]; then
  echo "lib/ is already set up (use --force to refresh it)."
  exit 0
fi

find_game_dir() {
  local roots=() r lib vdf inst cand
  for r in "$HOME/.steam/steam" "$HOME/.steam/root" "$HOME/.local/share/Steam" \
           "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" \
           "$HOME/Library/Application Support/Steam" \
           "/mnt/c/Program Files (x86)/Steam" "/mnt/c/Program Files/Steam"; do
    [ -d "$r/steamapps" ] && roots+=("$r")
  done
  for r in "${roots[@]}"; do
    vdf="$r/steamapps/libraryfolders.vdf"
    [ -f "$vdf" ] || continue
    while IFS= read -r lib; do
      [ -n "$lib" ] && [ -d "$lib/steamapps" ] && roots+=("$lib")
    done < <(sed -n 's/.*"path"[[:space:]]*"\(.*\)".*/\1/p' "$vdf")
  done
  for r in "${roots[@]}"; do
    inst="$GAME_FOLDER"
    if [ -f "$r/steamapps/appmanifest_$APP_ID.acf" ]; then
      inst="$(sed -n 's/.*"installdir"[[:space:]]*"\(.*\)".*/\1/p' "$r/steamapps/appmanifest_$APP_ID.acf" | head -n1)"
    fi
    cand="$r/steamapps/common/$inst"
    if [ -d "$cand" ]; then echo "$cand"; return 0; fi
  done
  return 1
}

if [ -z "$game_dir" ]; then
  game_dir="$(find_game_dir || true)"
fi
if [ -z "$game_dir" ] || [ ! -d "$game_dir" ]; then
  cat >&2 <<MSG
Could not find a Hobo: Tough Life install.
Point the script at it with either:
  HOBO_GAME_DIR="/path/to/Hobo Tough Life" tools/setup-lib.sh
  tools/setup-lib.sh --game-dir "/path/to/Hobo Tough Life"
MSG
  exit 1
fi
echo "Game folder: $game_dir"

core="$game_dir/BepInEx/core"; interop="$game_dir/BepInEx/interop"
if [ ! -d "$core" ] || [ ! -d "$interop" ]; then
  cat >&2 <<MSG
BepInEx 6 IL2CPP isn't fully set up in that folder (need BepInEx/core and BepInEx/interop).
Install BepInEx 6 IL2CPP (see docs/Installation_Guide.md), run the game once so it generates
the interop assemblies, close it, then run this again.
MSG
  exit 1
fi

mkdir -p "$lib_dir"
cp -f "$core"/*.dll "$lib_dir"/
cp -f "$interop"/*.dll "$lib_dir"/
echo "Copied $(find "$lib_dir" -maxdepth 1 -name '*.dll' | wc -l | tr -d ' ') DLLs into $lib_dir"

miss="$(missing_required)"
if [ -n "$miss" ]; then
  echo "Still missing required DLLs (is the BepInEx interop folder complete? run the game once):" >&2
  echo "$miss" | sed 's/^/  - /' >&2
  exit 1
fi
echo "Done. lib/ is ready to build."
