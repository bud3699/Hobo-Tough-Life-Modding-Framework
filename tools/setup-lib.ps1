<#
.SYNOPSIS
  Populates src/HoboModFramework/lib/ from your Hobo: Tough Life install.
.DESCRIPTION
  Needs BepInEx 6 IL2CPP installed and the game run once (so BepInEx/interop exists).
  Works in Windows PowerShell 5.1 and PowerShell 7 (Windows/Linux).
  Or set HOBO_GAME_DIR to the game folder.
.EXAMPLE
  ./tools/setup-lib.ps1
  ./tools/setup-lib.ps1 -GameDir "D:\Games\Hobo Tough Life" -Force
#>
param(
  [string]$GameDir = $env:HOBO_GAME_DIR,
  [switch]$Force
)
$ErrorActionPreference = 'Stop'

$AppId = 632300
$GameFolder = 'Hobo Tough Life'
$Required = @(
  '0Harmony.dll','Assembly-CSharp-firstpass.dll','Assembly-CSharp.dll','BepInEx.Core.dll',
  'BepInEx.Unity.IL2CPP.dll','Il2CppInterop.Runtime.dll','Il2CppSystem.dll','Il2Cppmscorlib.dll',
  'Unity.Addressables.dll','Unity.ResourceManager.dll','Unity.TextMeshPro.dll',
  'UnityEngine.AnimationModule.dll','UnityEngine.AssetBundleModule.dll','UnityEngine.AudioModule.dll',
  'UnityEngine.CoreModule.dll','UnityEngine.ImageConversionModule.dll','UnityEngine.InputLegacyModule.dll',
  'UnityEngine.UI.dll','UnityEngine.dll')

$libDir = Join-Path (Join-Path $PSScriptRoot '..') 'src/HoboModFramework/lib'

function Get-Missing { $Required | Where-Object { -not (Test-Path (Join-Path $libDir $_)) } }

if (-not $Force -and -not (Get-Missing)) {
  Write-Host 'lib/ is already set up (use -Force to refresh it).'
  exit 0
}

function Find-GameDir {
  $roots = New-Object System.Collections.Generic.List[string]
  $isWindows = ($env:OS -eq 'Windows_NT')
  if ($isWindows) {
    foreach ($reg in @(@('HKCU:\Software\Valve\Steam','SteamPath'),
                       @('HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','InstallPath'))) {
      $v = (Get-ItemProperty -Path $reg[0] -ErrorAction SilentlyContinue).($reg[1])
      if ($v) { $roots.Add(($v -replace '/', '\')) }
    }
    foreach ($p in @("${env:ProgramFiles(x86)}\Steam", "$env:ProgramFiles\Steam")) { if ($p) { $roots.Add($p) } }
  } else {
    $h = $HOME
    foreach ($p in @("$h/.steam/steam","$h/.steam/root","$h/.local/share/Steam",
                     "$h/.var/app/com.valvesoftware.Steam/.local/share/Steam",
                     "$h/Library/Application Support/Steam")) { $roots.Add($p) }
  }
  $roots = @($roots | Where-Object { $_ -and (Test-Path (Join-Path $_ 'steamapps')) } | Select-Object -Unique)

  $all = New-Object System.Collections.Generic.List[string]
  foreach ($r in $roots) {
    $all.Add($r)
    $vdf = Join-Path $r 'steamapps/libraryfolders.vdf'
    if (Test-Path $vdf) {
      foreach ($m in (Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"')) {
        $lib = $m.Matches[0].Groups[1].Value -replace '\\\\', '\'
        if (Test-Path (Join-Path $lib 'steamapps')) { $all.Add($lib) }
      }
    }
  }
  foreach ($r in ($all | Select-Object -Unique)) {
    $inst = $GameFolder
    $manifest = Join-Path $r "steamapps/appmanifest_$AppId.acf"
    if (Test-Path $manifest) {
      $m = Select-String -Path $manifest -Pattern '"installdir"\s+"([^"]+)"' | Select-Object -First 1
      if ($m) { $inst = $m.Matches[0].Groups[1].Value }
    }
    $cand = Join-Path $r "steamapps/common/$inst"
    if (Test-Path $cand) { return $cand }
  }
  return $null
}

if (-not $GameDir) { $GameDir = Find-GameDir }
if (-not $GameDir -or -not (Test-Path $GameDir)) {
  Write-Error @"
Could not find a Hobo: Tough Life install.
Point the script at it with either:
  `$env:HOBO_GAME_DIR = 'D:\Games\Hobo Tough Life'; ./tools/setup-lib.ps1
  ./tools/setup-lib.ps1 -GameDir 'D:\Games\Hobo Tough Life'
"@
}
Write-Host "Game folder: $GameDir"

$core = Join-Path $GameDir 'BepInEx/core'
$interop = Join-Path $GameDir 'BepInEx/interop'
if (-not (Test-Path $core) -or -not (Test-Path $interop)) {
  Write-Error @"
BepInEx 6 IL2CPP isn't fully set up in that folder (need BepInEx/core and BepInEx/interop).
Install BepInEx 6 IL2CPP (see docs/Installation_Guide.md), run the game once so it generates
the interop assemblies, close it, then run this again.
"@
}

New-Item -ItemType Directory -Force -Path $libDir | Out-Null
Copy-Item -Path (Join-Path $core '*.dll') -Destination $libDir -Force
Copy-Item -Path (Join-Path $interop '*.dll') -Destination $libDir -Force
Write-Host ("Copied {0} DLLs into {1}" -f (Get-ChildItem $libDir -Filter *.dll).Count, $libDir)

$miss = @(Get-Missing)
if ($miss.Count -gt 0) {
  Write-Error ("Still missing required DLLs (is the BepInEx interop folder complete? run the game once):`n  - " + ($miss -join "`n  - "))
}
Write-Host 'Done. lib/ is ready to build.'
