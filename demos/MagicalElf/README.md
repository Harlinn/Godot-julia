# Magical Elf: Trail3D

A small Godot 4.8 stage featuring a dancing, manga-inspired illustrated elf and three effects made with actual `Trail3D` nodes: a fireball, a rocket and two intertwined magical ribbons. The figure is intentionally a 2D illustration on a sprite within the 3D scene, not a rigged 3D character. Julia drives the dance, flight paths and controls.

## Run

From the repository root, build the native editor library and generate the Julia bindings as described in the [main README](../../README.md), then run:

```sh
julia demos/run.jl MagicalElf
```

This copies the addon and runs the automated headless demo checks. To see the show, open `demos/MagicalElf/project.godot` in Godot 4.8 after that copy and press F5. Use the on-screen buttons to isolate each spell, show all spells, pause/resume the choreography, or clear the trails. Existing trails naturally fade while paused. The effects loop automatically and do not require user input.

For a graphical test that also verifies the trails have nonzero length, set `GDJL_DEMO_RENDERED=true` and run the same command with a display available. The headless renderer does not issue the render callbacks that generate Trail3D sections.

## Assets and credits

- `assets/elf.svg` is original artwork created for this demo, under the repository's [Apache-2.0 license](../../LICENSE).
- `assets/fire_01.png`, `assets/flare_01.png` and `assets/star_04.png` are from [Kenney's Particle Pack](https://kenney.nl/assets/particle-pack), dedicated to the public domain under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Kenney's credit is appreciated but not required.
- The stage, rocket and trails are Godot primitives and `Trail3D` nodes. No generative AI or third-party character model is used.
