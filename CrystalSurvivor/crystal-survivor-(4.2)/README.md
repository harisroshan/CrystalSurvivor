# Crystal Survivor (Godot 4)

A small original top-down survival shooter inspired by the gameplay reference: move around an arena, aim with the mouse, shoot pursuing enemies, and survive as long as possible. The visual assets have been changed to a teal robot, purple slimes, crystal trees, and energy shots.

## Open and run
1. Install Godot 4.2 or newer.
2. Extract `CrystalSurvivor.zip`.
3. In Godot Project Manager, choose **Import** and select `project.godot` from this folder.
4. Open the project and press **F6** (or **F5** to run the main scene).

## Controls
- Move: WASD or arrow keys
- Aim: Mouse
- Shoot: Hold left mouse button or Space
- Restart: Click **PLAY AGAIN** after game over

## Project structure
- `scenes/main.tscn` — main game scene
- `scripts/game.gd` — arena, enemy spawning, HUD, score and game-over flow
- `scripts/player.gd` — player movement, aiming, shooting and health
- `scripts/enemy.gd` — chasing enemies and contact damage
- `scripts/bullet.gd` — projectile movement and hit detection
- `assets/` — original PNG sprites

This is a starter prototype. You can extend it with sound, obstacles with collision, weapon upgrades, waves, and a start menu.
