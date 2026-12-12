# Demos

Julia ports of the official C# demos from [godot-demo-projects](https://github.com/godotengine/godot-demo-projects) (`mono/`), plus original demos written for Godot-julia.

| Demo | Source | Shows |
|------|--------|-------|
| [dodge_the_creeps](dodge_the_creeps) | `mono/dodge_the_creeps` ("Your first 2D game") | `@export` of a `PackedScene`, `@signal`, signals connected in scenes, async game-over with `godot_task` + `@await to_signal`, calling other scripts |
| [pong](pong) | `mono/pong` | 2D areas, `script_type` to test for another script's class, exported properties set in the scene |
| [squash_the_creeps](squash_the_creeps) | `mono/squash_the_creeps` ("Your first 3D game") | `CharacterBody3D`, slide collisions, connecting a script signal to a closure |
| [multiplayer_pong](multiplayer_pong) | `mono/multiplayer_pong` | ENet multiplayer with `@rpc` (`:any_peer`, `:call_local`, `:unreliable`) and `rpc(node, :method, ...)` |
| [editor_plugin](editor_plugin) | new | A `@tool` `EditorPlugin` in Julia (dock + button that edits the scene) and a `@tool` `@global_class` node that runs in the editor |
| [MagicalElf](MagicalElf) | new | Godot 4.8 `Trail3D` fireball, rocket and magical twirls around a dancing illustrated elf |

Scenes and assets of the ports are copied unchanged from upstream (`scripts/port_csharp_demo.jl`); only script paths, signal connection methods and exported member names are converted to the Julia scripts' snake_case names. Each port's README keeps the upstream asset credits.

## Running

Open a demo folder in the Godot editor after copying `addons/godot_julia` into it (or run `julia demos/run.jl <demo>` once, which does that).

`julia demos/run.jl [demo...]` runs every demo headlessly by default and fails on errors, script errors or leaks. The games are played by `driver.gd`, which is injected as an autoload for the run: it starts a Dodge game and goes through game over, lets the Pong ball bounce, waits for Squash mobs, connects a host and a client process for multiplayer Pong, and exercises MagicalElf's controls. The editor-plugin demo runs in the headless editor, where `editor_driver.gd` presses the Julia dock's button.

Set `GDJL_DEMO_RENDERED=true` to run games with a graphical display instead, enabling render-dependent checks such as MagicalElf's trail lengths. Imports and the editor-plugin demo remain headless.

## License

The four ported demos (code and scenes) are MIT licensed by the Godot Engine contributors ([LICENSE.md](LICENSE.md)); the assets' own licenses are listed in each demo's README. The editor-plugin demo, MagicalElf's original artwork and code, and the demo runner (`run.jl`, `driver.gd`, `editor_driver.gd`) are part of Godot-julia and licensed under the Apache License 2.0 ([LICENSE](../LICENSE)). MagicalElf also uses CC0 particle textures credited in its README.
