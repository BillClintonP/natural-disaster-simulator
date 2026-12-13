# Breakwater / Stage 1

Open project.godot with Godot 4.7.2 standard and press F5. See PLAY.txt for
the course and controls. Everything in the playable scene is generated
locally from GDScript and the two bundled Open Sans fonts.

- main.gd handles the settings screen, input map, automatic quality and saves.
- player.gd moves a capsule at a fixed physics rate. The controller limits
  acceleration, uses gravity, and checks headroom before standing.
- course.gd builds the training environment. Stairs use a smooth collision
  slope over visible steps. Static geometry is combined per material.
- hud.gd draws the training overlay and input hints.

## Reproduction

With matching official export templates installed and Godot on PATH,
run the following from the project folder on Linux. The screenshot test
requires a working graphical display. It writes PNG files one level up.

    godot --headless --import
    sh tests/run.sh
    godot -s tests/view.gd
    mkdir -p ../Windows ../Linux
    godot --headless --export-release Windows ../Windows/Breakwater.exe
    godot --headless --export-release Linux ../Linux/Breakwater.x86_64
    sh tests/package.sh

For distribution include PLAY.txt and the license texts alongside
the executable and PCK. Runtime does not require Godot or internet.
Open Sans is licensed under Apache 2.0. Godot and its third-party
component notices are bundled in the license files.
