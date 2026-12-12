# NADIR · Sector 07

**Solo and LAN FPS for Windows x64** · [Published builds on GitHub](https://github.com/eldex0/NADIR/releases)

**Version 1.5.0** · [Windows installer](https://github.com/eldex0/NADIR/releases/download/v1.5.0/NADIR-Setup-1.5.0.exe) · [Portable game](https://github.com/eldex0/NADIR/releases/download/v1.5.0/NADIR.exe) · [Release notes](https://github.com/eldex0/NADIR/releases/tag/v1.5.0)

Fight drones and soldiers on an orbital platform. Explore ten distinct maps across three solo modes and LAN multiplayer.

- **Survival** pits you against 89 enemies across ten waves. Choose a module between waves and face Nemesis in waves five and ten.
- **Blitz** runs until you fall. Each wave gets harder and every fifth wave offers a module.
- **Story** spans ten chapters, 29 zones and 36 stops. Watch the briefing and cyan guidance for the current objective. Capture a circle for four seconds, activate two relays, or return to the start after the last fight on Zenith. A bonus sprint awards 300 points and 40 credits for arriving within nine seconds. Missing the timer never blocks progress.

Finishing Survival awards 300 extra credits. In Extreme Survival and Blitz, standing still during combat builds heat. Move at least 2.5 m from the hot spot to cool down. The first alert leaves 2.5 seconds to move. Heat damage increases with consecutive pulses.

VEGA helps you in Blitz. ORION joins in Survival. Your Story squad grows from one to three allies, including KESTREL. Hold **F** near a fallen ally for 1.15 seconds to revive them with 60% health. You get one rescue per story zone or group of five waves. Only your own eliminations count toward your score.

## Maps and progression

[Browse the detailed French change log](docs/Finale.md) or open `docs/Finale.html` locally for search.

Use **Tab** to open the map gallery from the main menu, briefing or LAN lobby. Choose a thumbnail or use the arrow keys and Enter. During a match, hold Tab for a live overhead view. **P** opens career statistics from the main menu. Existing overall scores and unlocks carry over. New career counters and per-map records begin with 1.4.0.

Each map has two raised walkways. Jump from a glowing chevron pad to reach one. In Story, look for a gold diamond on the radar to find the chapter’s optional shard. Each of the first nine is worth 75 credits and the last is worth 250. Picking one up saves the reward immediately.

Extreme now allows up to seven concurrent enemies in Survival, shortens spawn intervals and limits passive regeneration to three points per second after six seconds without damage. In Settings, press Tab to toggle camera motion, hints, extra crosshair contrast, vertical mouse inversion and four crosshair colors.

![The ten maps in the selection screen](docs/atlas.png)

## Ten maps

In Survival and Blitz, use the arrows beside **Map** or the left and right arrow keys to preview a location. All ten are available immediately. Your choice is saved locally. In Story, the chapter sets the map and victories unlock the next chapter.

| Chapter | Terrain |
| --- | --- |
| 01 · Signal | An orbital platform with wind turbines and low bunkers |
| 02 · Hive | Hive cells and staggered clusters of pods |
| 03 · Breach | A fractured causeway in the afternoon sun |
| 04 · Nemesis | A circular arena with banks of luminous seating |
| 05 · Citadel | Fortified entrances and two courtyards |
| 06 · Forge | Suspended furnaces, smelting vats and conveyors |
| 07 · Archives | Blue server aisles connected by short cross passages |
| 08 · Storm | An exposed wind farm with rain and low barriers |
| 09 · Core | A reactor surrounded by rotating rings |
| 10 · Zenith | White and gold spires above a summit plaza |

[View all ten maps](docs/cartes.jpg) · [See the chapter briefing](docs/briefing.png)

## LAN multiplayer

Choose **Multi**, press **Play**, choose a mode and a map, then click **Host**. The left and right arrow keys cycle through modes. Up and down change maps. Players joining an ongoing match load the host’s map automatically. Use version 1.5.0 on every PC. Paste an IPv4 address with Ctrl+V. The loopback address 127.0.0.1 only works on the same computer. The game waits up to eight seconds for the first host snapshot. Press Esc to cancel. The match starts immediately on UDP port 7777. Other players enter the host’s local IPv4 address and click **Join**. Use a trusted local network. The host runs the enemies and accepts hit reports from clients. All ten modes are cooperative, with no AI squad or module selection.

- Co-op — ten waves, normal healing.
- Horde — endless waves, enemies get tougher every wave.
- Blitz — endless short waves, faster spawns.
- Nemesis — five waves, Nemesis appears in wave three, reduced healing.
- Duel — five waves, no healing, compare your local scores after the match.
- Sniper — six waves, RAIL only, no healing.
- Defense — eight waves, up to eight enemies at once.
- Chaos — eight waves, human soldiers, tougher enemies.
- Rush — six waves, fast spawns, nine enemies at once.
- Training — endless weak drones, you take no damage.

Players enter at separate positions. Each completed wave grants the same wave bonus to everyone already playing. If you fall, you can watch a surviving teammate and return with 60 HP at the start of the next wave. The team loses when everyone falls. The host still needs to keep the session open.

Scores, credits and purchases stay on each machine. The shop has 24 weapons and 24 skins, including two starting weapons and one free skin.

The game checks GitHub at startup. You can check again in Settings. For a newer release to qualify, it must include the portable `NADIR.exe` and a SHA-256 digest in its asset metadata. Clicking **Update** downloads the file and verifies that digest before attempting a restart. Offline play works without GitHub. The full update and restart sequence still needs a live release test.

![The squad enters the Archives in chapter seven](docs/combat.png)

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

The 1.5.0 Windows executable averaged **171 and 192 FPS** across two separate 11-second automated samples on Archives at 1080p Ultra with the cap disabled. Median frame times were 5.29 and 4.63 ms. The 95th percentiles were 9.89 and 9.61 ms, so some frames exceeded the 6.94 ms budget for 144 Hz. Actual performance varies. Minimum requirements have yet to be established.

## Install and play

Run `NADIR-Setup-1.5.0.exe`, choose your language and desktop shortcut preference, then select **Install** and **Launch game**. The installer uses `%LOCALAPPDATA%\Programs\NADIR` for the current Windows account. To play without installing, run the portable `NADIR.exe`.

The executables are unsigned. The release includes `SHA256SUMS.txt`. Uninstalling through Windows Settings leaves your profile in `%APPDATA%\Godot\app_userdata\NADIR`.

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
| Switch weapons | E, mouse wheel, or 1 to 9 for the first nine slots |
| Open the shop | B in the main menu |
| Reload | R |
| Choose an upgrade | 1, 2, or 3 |
| Change game mode | M in the main menu |
| Pause and view controls | Esc |
| Toggle FPS counter / Fullscreen | F3 / F11 |
| Choose a language | L in the main menu or settings |

## 21 languages

English, Brazilian Portuguese, Czech, Danish, Dutch, Finnish, French, German, Hungarian, Indonesian, Italian, Japanese, Korean, Polish, Romanian, Russian, Simplified Chinese, Spanish, Swedish, Turkish, and Ukrainian.

The game remembers your language choice and gives it priority over the language you selected during installation. Story chapter titles and briefings are translated too.

## Build from source

Open `game/project.godot` in **Godot 4.8 Standard** and press F5. GDScript generates the models, maps, and HUD. The repository includes the audio files. To regenerate them, run `node synth.cjs` from the repository root.

To build the Windows installer, install the Godot 4.8 export templates, the .NET Framework 4.x C# compiler, and NSIS 3.11. Make sure `godot` and `makensis.exe` are on your PATH, then run these PowerShell commands from the repository root.

```powershell
New-Item -ItemType Directory -Force dist
godot --headless --path game --import
godot --headless --path game --export-release Windows
./installer/Build.ps1
```

The 1.5.0 build uses a copy of the Windows release template with `installer/mark.ico` and file version 1.5.0.0. The standard template also works.

### Run the tests

Run these commands from the repository root. Automated progression tests restore health to check that each wave and beacon is reachable. The LAN test uses three ENet peers on one machine. The profile test creates a temporary save. The last two commands require a graphics device. Run the offline connection check in real time. Run the maps test without `--headless` at 1920 × 1080 to produce a gallery. Add `--sector=1` through `--sector=10` after `--test` or the standalone `--bench` to choose another map.

```powershell
godot --headless --path game --fixed-fps 90 --quit-after 86000 -- --test --sector=7
godot --headless --path game --script ../tests/maps.gd -- --bench
godot --headless --path game --fixed-fps 90 --script ../tests/campaign.gd -- --bench
godot --headless --path game --fixed-fps 90 --script ../tests/sessions.gd -- --bench
godot --headless --path game --fixed-fps 90 --script ../tests/mission.gd -- --bench
godot --headless --path game --script ../tests/profile.gd -- --bench
godot --headless --path game --script ../tests/offline.gd -- --bench
godot --headless --path game --fixed-fps 90 --script ../tests/finale.gd -- --bench
godot --path game --script ../tests/locale-test.gd -- --bench
godot --path game --windowed --resolution 1920x1080 -- --bench --sector=7
```

### Translations and credits

The game and installer share [game/locales.txt](game/locales.txt). The NadirUI fonts are renamed subsets of the Noto Sans font families. See the [Godot and font licenses](Licences.txt) and the [NSIS license](installer/NSIS-LICENSE.txt).
