<p align="center">
  <img src="icon.png" width="96" alt="FPS Starter Kit icon" />
</p>

<h1 align="center">Starter Kit FPS</h1>

<p align="center">
  <strong>Godot 4.5 FPS starter kit with single-player, 2P local split-screen, WebSocket online multiplayer, mobile touch controls, and data-driven weapons—built on CC0 assets with zero external plugins.</strong>
</p>

<p align="center">
  <a href="https://godotengine.org/"><img src="https://img.shields.io/badge/Godot-4.5-478CBF?logo=godotengine&logoColor=white" alt="Godot 4.5" /></a>
  <a href="LICENSE.md"><img src="https://img.shields.io/github/license/Osaka-Research/fps-starter-kit" alt="MIT License" /></a>
  <a href="https://github.com/Osaka-Research/fps-starter-kit/releases"><img src="https://img.shields.io/github/v/release/Osaka-Research/fps-starter-kit" alt="Latest Release" /></a>
  <a href="https://github.com/Osaka-Research/fps-starter-kit/stargazers"><img src="https://img.shields.io/github/stars/Osaka-Research/fps-starter-kit?style=social" alt="GitHub Stars" /></a>
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> ·
  <a href="#why-this-starter-kit">Comparison</a> ·
  <a href="#features">Features</a> ·
  <a href="#how-it-works">How It Works</a> ·
  <a href="#controls--configuration">Controls & Config</a>
</p>

<p align="center">
  <img src="screenshots/screenshot.png" alt="FPS Starter Kit gameplay screenshot" />
</p>

---

## Why This Starter Kit

Wiring a 3D shooter in Godot from scratch usually means rebuilding movement, weapon clipping fixes, networking, split-screen viewports, and mobile touch input before writing a single line of gameplay. This starter kit ships all of them integrated in pure GDScript on Godot 4.5 (`gl_compatibility`) so you can start designing levels and weapons immediately.

| Capability | Typical 1P Template | Starter Kit FPS |
| --- | --- | --- |
| **Play Modes** | Single-player only | Single-player, 2P Local Split-Screen, & Online Multiplayer |
| **Networking** | None | Built-in `WebSocketMultiplayerPeer` (port `9080`, `ws://` / `wss://`) |
| **Mobile & Touch** | Mouse/keyboard only | Auto-enabled multi-touch virtual joystick & per-finger buttons |
| **Weapon Architecture** | Hardcoded in player script | Data-driven `Weapon` `.tres` resources + Layer-2 `SubViewport` |
| **Renderer Compatibility** | Desktop Forward+ only | `gl_compatibility` across Desktop, Mobile, and Web |
| **Dependencies & Assets** | External addons required | Zero plugins; MIT code + CC0 3D models, sprites & audio |

---

## Features

- **Three Play Modes from One Menu**: Launch into **Single Player**, **Local Split-Screen (2P)** with dual `SubViewport` cameras sharing `world_3d`, or **Online Multiplayer** from `objects/mode_menu.tscn`.
- **Tunnel-Ready WebSocket Multiplayer**: Uses `WebSocketMultiplayerPeer` on port `9080` with `MultiplayerSpawner` and `MultiplayerSynchronizer` (`position`, `rotation`, `health`). Join via `ip:port`, bare host, or `ws://` / `wss://` / `https://` tunnel URLs.
- **Non-Clipping Viewmodel Rendering**: Renders equipped weapons in an isolated Layer-2 `SubViewport` (`CameraItem` at FOV `40` vs world camera FOV `80`) so gun barrels never clip into walls.
- **Data-Driven `Weapon` Resources**: Tune cooldown, damage, spread, multi-pellet `shot_count`, knockback, range, sound path, and crosshair per `.tres` resource (`blaster.tres`, `blaster-repeater.tres`).
- **Multi-Touch Mobile & Gamepad Input**: Automatically enables an on-screen floating joystick, look-drag zone, and simultaneous per-finger Shoot, Jump, and Weapon Swap controls when `DisplayServer.is_touchscreen_available()` is true, alongside full joypad stick/trigger bindings.
- **Enemy AI, Pooled Audio & Zero Addons**: Includes hovering raycast enemies (`objects/enemy.gd`), a 12-player `Audio` autoload with randomized pitch variation (`0.9–1.1`), and CC0 `.glb` models, sprites, and `.ogg` sound effects.

---

## Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/Osaka-Research/fps-starter-kit.git
   cd fps-starter-kit
   ```

2. **Open in Godot 4.5**
   Import `project.godot` in the Godot 4.5 editor, or launch directly from the command line:
   ```bash
   godot --path .
   ```

3. **Run and pick a mode**
   Press **F5** (Play) to open `scenes/main.tscn` and choose a mode:
   - **Single Player**: Immediate FPS arena with enemies and interactive 3D test screens.
   - **Local Split-Screen (2P)**: Top/bottom split-screen on one keyboard (`WASD` + Mouse for P1, Arrow keys + `IJKL` for P2).
   - **Host / Join (Online)**: Click **Host** to listen on WebSocket port `9080`, then launch a second instance and **Join** with `127.0.0.1:9080` (or a `wss://` tunnel URL).

---

## How It Works

```mermaid
flowchart TD
    Menu["ModeMenu (mode_menu.gd)"] -->|Single Player| Local1P["Spawn Player 1 + HUD + TouchControls"]
    Menu -->|Local Split-Screen 2P| Split["TopViewport (P1) & BottomViewport (P2) sharing world_3d"]
    Menu -->|Host / Join| Net["Network Autoload (WebSocketMultiplayerPeer :9080)"]
    Net -->|Server / Client| Spawner["MultiplayerSpawner + MultiplayerSynchronizer"]
    Local1P --> Player["Player (player.gd)"]
    Split --> Player
    Spawner --> Player
    Player -->|Layer 2 SubViewport| Weapons["Weapon Resources (weapons/*.tres)"]
    Player -->|Raycast RPC damage| Enemy["Flying Enemies (enemy.gd)"]
    Player -->|Audio Pool| Audio["Audio Autoload (12x AudioStreamPlayer)"]
```

### Project Layout

| Path | Purpose |
| --- | --- |
| `project.godot` | Godot 4.5 project config (`1280x720`, `gl_compatibility`, input map, autoloads) |
| `scenes/main.tscn` | Main arena scene with `Players`, `SplitScreenUI`, `HUD`, `Enemies`, `Level`, and `ModeMenu` |
| `objects/player.gd` | First-person `CharacterBody3D` controller, double jump, raycast shooting, weapon tweening, RPC `damage` |
| `objects/enemy.gd` | Hovering enemy with sine-wave motion, player tracking, dual muzzle flashes, and raycast fire |
| `scripts/network.gd` | `Network` autoload managing `WebSocketMultiplayerPeer` host/join (`DEFAULT_PORT := 9080`) |
| `scripts/mode_menu.gd` | Entry UI for Single Player, Local Split-Screen (2P), and Online Host/Join |
| `scripts/local_input_setup.gd` | Registers Player 2 split-screen input actions (`p2_*`) at runtime |
| `scripts/touch_controls.gd` | Multi-touch virtual joystick, look area, and raw per-finger action buttons |
| `scripts/weapon.gd` | `Weapon` `Resource` class defining model, stats, sound, and crosshair |
| `scripts/audio.gd` | `Audio` autoload pooling 12 `AudioStreamPlayer` nodes with randomized clip selection |
| `weapons/` | Ready-to-use weapon resources (`blaster.tres`, `blaster-repeater.tres`) |

---

## Controls & Configuration

### Controls

| Input | Player 1 (KB / Mouse / Gamepad) | Player 2 (Split-Screen) | Mobile Touch |
| --- | --- | --- | --- |
| **Move** | `W` `A` `S` `D` / Left Stick | `Arrow Keys` | Left-half virtual joystick |
| **Look** | Mouse / Right Stick | `I` `J` `K` `L` | Right-half drag area |
| **Jump** | `Space` / Joypad A (`button 0`) | `N` | Jump button |
| **Shoot** | `Left Click` / Right Trigger (`axis 5`) | `M` | Shoot button |
| **Switch Weapon** | `E` / `Middle Click` / Joypad (`button 10`) | — | Weapon swap button |
| **Release Mouse** | `Esc` | — | — |

### Weapon Resource Properties (`scripts/weapon.gd`)

| Property | Default | Description |
| --- | --- | --- |
| `model` | `PackedScene` | 3D weapon `.glb` scene rendered on camera layer 2 |
| `position` / `rotation` | `Vector3.ZERO` | Local offset and Euler degrees inside `Container` |
| `muzzle_position` | `Vector3.ZERO` | Offset for the muzzle flash `AnimatedSprite3D` |
| `cooldown` | `0.1` | Seconds between shots (`0.1–1.0`) |
| `max_distance` | `10` | Raycast range (`1–20`) |
| `damage` | `25` | Health subtracted per hit (`0–100`) |
| `spread` | `0` | Random raycast X/Y spread (`0–5`) |
| `shot_count` | `1` | Pellets/rays fired per shot (`1–5`) |
| `knockback` | `20` | Self-knockback impulse applied on fire (`0–50`) |
| `sound_shoot` | `String` | Resource path passed to `Audio.play()` |
| `crosshair` | `Texture2D` | HUD crosshair texture swapped on equip |

**Adding or tuning weapons:**
1. Duplicate `weapons/blaster.tres` or `weapons/blaster-repeater.tres` in the `weapons/` folder.
2. Adjust properties (`cooldown`, `damage`, `spread`, `shot_count`, `knockback`) in the Godot Inspector.
3. Open `objects/player.tscn`, select the root `Player` node, and append your `.tres` resource to the `Weapons` array.

### Networking & Single-Player Interactive Props

- **WebSocket Port & URL Handling (`scripts/network.gd`)**: `Network.DEFAULT_PORT` is `9080`. Passing a bare hostname connects to `ws://<host>:9080`; passing `http://` or `https://` automatically upgrades to `ws://` or `wss://` for reverse-proxy tunnels.
- **In-World Test Props (`scenes/main.tscn`)**: Single-player mode includes two optional 3D interactive stations—`AiScreen` (`scripts/ai_screen.gd`, OpenAI-compatible chat completion `POST` panel rendered to a 3D `Label3D`) and `ApiKeyTester` (`scripts/api_key_tester.gd`, Bearer-auth `GET` checker with a 3D status orb and fullscreen toggle). Both are automatically hidden in split-screen and online sessions.

---

## License

- **Code**: [MIT License](LICENSE.md) — Copyright (c) 2025 Kenney.
- **Assets** (2D sprites, 3D models, sound effects): [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/).

---

If this starter kit saved you setup time, consider starring the repository so other Godot developers can find it.
