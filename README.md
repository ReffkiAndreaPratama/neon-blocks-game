# Neon Blocks

![Godot](https://img.shields.io/badge/Godot-4.7-478cbf?logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Web%20%7C%20Android%20%7C%20Desktop-lightgrey)
![License](https://img.shields.io/badge/license-MIT-green)

A synthwave-themed fruit-block puzzle: arrange fruit pieces on an 8x8 grid, clear full rows and columns, and chase combos. Built with Godot 4.7 and targeting HTML5 so it can be played right away on a phone through the browser.

![Title](docs/screenshot-gameplay.png)

## Features

- Drag & drop three block pieces at a time; automatic refill once all are used.
- **HOLD**: store or swap one piece for later (once per tray set).
- **Golden star block**: every 9 pieces, a special piece appears - when placed, its entire row and column explode.
- 24 block shapes (line, square, L, T, S/Z and more).
- Full rows/columns explode with animation and a combo score bonus; **CLEAN bonus +1000** if the board is empty after the explosion.
- Golden hint on the last cell of nearly full rows/columns.
- **Title screen**, best score, and a **NEW BEST!** banner.
- **Mute** (speaker icon, persisted) + **procedural chiptune background music**.
- Best score saved (`user://neon_blocks.cfg`).
- Juice effects: explosion animation, block shadows, green/red placement preview, spark particles, screen shake.
- Fruit wallpaper background (CC0) tiled with a neon overlay.
- Procedural SFX (no audio files).
- Vertical 480x800 layout, supporting tap & drag on touch screens.

## Controls

| Action | Control |
| --- | --- |
| Pick up a block | Click/tap and hold on a piece |
| Move | Drag with the mouse / finger (the block is lifted on mobile) |
| Place | Release over the grid |
| Return | Release outside the board area |
| Hold | HOLD button (bottom left) or the `H` key |
| Mute | Speaker icon (bottom right) or the `M` key |
| Restart | `R` (while playing / on game over) |
| Start / restart | Tap the screen or `Space` |

## Running

1. Open Godot 4.7, choose **Import**, then select `neon-blocks/project.godot`.
2. Press **F5**.

### Demo mode (optional)

```powershell
godot --path neon-blocks -- --demo   # the bot places blocks automatically
```

## Project structure

```
neon-blocks/
├─ project.godot
├─ icon.svg
├─ scenes/main.tscn
├─ assets/fruits/         # fruit icons + CC0 wallpaper (see Credits)
└─ scripts/
   ├─ main.gd              # board, spawning, score, drag & drop input, demo
   ├─ piece.gd             # draggable fruit piece
   ├─ block_art.gd         # tile + fruit icon drawing
   ├─ background.gd        # tiled fruit wallpaper
   ├─ hud.gd               # score, combo, game over
   └─ sfx.gd               # procedural SFX
```

## Asset credits

- **Pixel fruit pack** - fruit icons, **CC0** license, from OpenGameArt. Cropped and downscaled to 64x64.
- **Assets Free: Backgrounds of Fruit & Sprites** - fruit wallpaper, **CC0** license, from OpenGameArt.
- Source details are in `assets/fruits/LICENSE.txt`.
- Block tiles, grid, HUD and effects are drawn in code with a neon palette.
- SFX are synthesized procedurally; fonts use Godot's built-in font.

## Web build (HTML5)

The Godot 4.7.2 export template must be installed (`%APPDATA%\Godot\export_templates\4.7.2.stable\`). Then:

1. In the editor: **Project > Export > Web**, export to the `build/web` folder.
2. Zip the **contents** of `build/web`, upload to itch.io as *Kind of project: HTML* with the embed set to `480 x 800`.

Or from the CLI:

```powershell
godot --headless --path neon-blocks --export-release "Web" "build/web/index.html"
```

## License

MIT - see [LICENSE](LICENSE). Third-party assets keep their own licenses (see Credits).
