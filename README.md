# NADIR · Sector 07

**Single-player FPS for Windows x64** · [Download the installer](https://github.com/eldex0/NADIR/releases/download/v1.1.0/NADIR-Setup-1.1.0.exe) · [Download the portable version](https://github.com/eldex0/NADIR/releases/latest/download/NADIR.exe) · [All releases](https://github.com/eldex0/NADIR/releases)

Survive five waves of drones on an orbital platform and take down Nemesis. Between waves, choose whether to boost your damage, reinforce your armor, or shorten your dash cooldown. Play offline across three difficulty levels and beat your personal best.

![Fighting drones on the orbital platform during wave four](docs/combat.png)

## Why NADIR exists

**NADIR was built solely to demonstrate what the model can do.** According to the person who ran the test, **GPT-6.3 Astra** created the original game from a single prompt. A follow-up request added the translations, the custom installer, and the GitHub release.

> [!WARNING]
> **This demo may contain bugs and translation errors.** Future updates are possible, but there’s no release schedule.

## Hardware NADIR was optimized for

| Component | Test system |
| --- | --- |
| **GPU** | **NVIDIA GeForce RTX 3050 Laptop GPU · 4 GB VRAM** |
| **CPU** | **Intel Core i5-12450H · 8 cores, 12 threads** |
| **Memory** | **16 GB RAM** |
| **Display** | **1920 × 1080 · 144 Hz** |

By default, NADIR uses Godot’s Mobile renderer with Vulkan, **Ultra** quality, native resolution, 2× MSAA, and a **144 FPS** cap. Static scenery is grouped into meshes to reduce draw calls. On battery power, try the Balanced preset at 60 FPS.

The table describes the laptop used for testing. Minimum system requirements haven’t been established.

## Install and play

1. Run [NADIR-Setup-1.1.0.exe](https://github.com/eldex0/NADIR/releases/download/v1.1.0/NADIR-Setup-1.1.0.exe), select your language, and choose whether to create a desktop shortcut.
2. Click **Install**, then **Launch game**. The installer places the game in `%LOCALAPPDATA%\Programs\NADIR` for your Windows account.

**Portable version** — To play without installing, download and run [NADIR.exe](https://github.com/eldex0/NADIR/releases/download/v1.1.0/NADIR.exe).

The executables are unsigned. The [release page](https://github.com/eldex0/NADIR/releases/tag/v1.1.0) includes SHA-256 checksums. Uninstalling through Windows Settings leaves your preferences and high score in `%APPDATA%\Godot\app_userdata\NADIR`.

<details>
<summary>Preview the installer and language menu</summary>

![NADIR installer with English selected](docs/installation.png)

![Language menu showing all 21 languages](docs/langues.png)

</details>

<a name="commandes"></a>

## Controls

| Action | Key or button |
| --- | --- |
| Move | WASD or ZQSD, depending on your keyboard layout |
| Fire / Aim | Left click / Hold right click |
| Jump / Double jump | Press Space once or twice |
| Dash | Shift |
| Switch weapons | E or mouse wheel |
| Reload | R |
| Choose an upgrade | 1, 2, or 3 |
| Pause and view controls | Esc |
| Toggle FPS counter / Fullscreen | F3 / F11 |
| Choose a language | L in the main menu or settings |

## 21 languages

English, Brazilian Portuguese, Czech, Danish, Dutch, Finnish, French, German, Hungarian, Indonesian, Italian, Japanese, Korean, Polish, Romanian, Russian, Simplified Chinese, Spanish, Swedish, Turkish, and Ukrainian.

The game remembers your language choice and gives it priority over the language you selected during installation.

## Build from source

Open `game/project.godot` in **Godot 4.4.1 Standard** and press F5. GDScript generates the models, arena, and HUD. The repository includes the audio files. To regenerate them, run `node synth.cjs` from the repository root.

To build the Windows installer, install the Godot 4.4.1 export templates, the .NET Framework 4.x C# compiler, and NSIS 3.11. Make sure `godot` and `makensis.exe` are on your PATH, then run these PowerShell commands from the repository root.

```powershell
New-Item -ItemType Directory -Force dist
godot --headless --path game --import
godot --headless --path game --export-release Windows
Copy-Item Licences.txt,Lisez-moi.txt -Destination dist
./installer/Build.ps1
```

The Windows export template used for the published release also includes the project icon and version number 1.1.0.

### Run the tests

These commands simulate a full playthrough, cycle through the localized screens, and benchmark combat performance, respectively.

```powershell
godot --headless --path game --fixed-fps 90 --quit-after 17000 -- --test
godot --path game --script ../tests/locale-test.gd -- --bench
godot --path game --windowed --resolution 1920x1080 -- --bench
```

### Translations and credits

The game and installer share [game/locales.txt](game/locales.txt). The NadirUI fonts are renamed subsets of the Noto Sans font families. See the [Godot and font licenses](Licences.txt) and the [NSIS license](installer/NSIS-LICENSE.txt).

