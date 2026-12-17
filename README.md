# Breakwater / Stage 1

[Play on GitHub Pages](https://billclintonp.github.io/natural-disaster-simulator/) · [Offline browser ZIP](https://github.com/BillClintonP/natural-disaster-simulator/raw/refs/heads/downloads/Breakwater-Web.zip) · [Windows ZIP](https://github.com/BillClintonP/natural-disaster-simulator/raw/refs/heads/downloads/Breakwater-Windows.zip)

This first-person training course is the foundation for a university natural disaster simulator. Explore the lookout, jump barriers and crouch tunnel. Disasters and NPCs are reserved for later stages.

**Offline** — extract the browser ZIP and open index.html directly. The full game is inside that file, including the engine, fonts and scene data. From a source checkout, open docs/index.html. Use a recent desktop browser with WebAssembly, WebGL 2 and hardware acceleration. Open the page in a full browser tab. If local files are blocked, use the Pages link.

Click **Enter training**. Move with WASD and look with the mouse. If your browser blocks mouse capture, hold the left mouse button and drag, or turn with the arrow keys. Hold Shift to sprint, Ctrl to crouch, Space to jump and R to reset. Esc pauses and releases the mouse. Click Resume to re-enter. Browser shortcuts can override function keys. Use the settings menu for the FPS counter. Preferences depend on browser storage permissions.

For Windows, extract the Windows ZIP and keep the executable and PCK together. The executable is unsigned. Native Windows performance and operation on managed school PCs still need testing.

**Performance** — Auto targets 60 FPS by adjusting the 3D rendering resolution during play. It uses simplified lighting and keeps the interface sharp. The counter reports measured FPS. Actual performance depends on the processor, graphics driver, refresh rate, power mode and browser. For a slower PC, try Auto with 960 × 540. Low and Medium offer optional shadows.

## Source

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


## Browser build

The single-threaded Web preset does not need cross-origin isolation. The packaging script wraps Godot's loader with an in-memory source for the gzipped WASM and PCK. It skips service worker checks on local files. This prototype is silent.

With Python 3 and Godot 4.7.2 plus matching templates, import as above and run

    python3 tools/build_web.py

Commit the generated docs/index.html with your changes. GitHub Pages serves the root of the gh-pages branch. After testing and committing on main, publish the exact docs tree with a new commit. Keep .nojekyll and the license files.

    git fetch origin gh-pages
    deploy=$(git commit-tree HEAD:docs -p origin/gh-pages -m "Publish $(git rev-parse --short HEAD)")
    git push origin "$deploy:refs/heads/gh-pages"

The downloads branch holds the ZIPs and their SHA-256 checksums independently of the source tree. The browser smoke test uses Pillow and Python Playwright with Chromium installed and runs with networking disabled for file URLs.

    for mode in normal denied missing; do
        python3 tests/browser.py "file://$(pwd)/docs/index.html" "$mode"
    done

Run the moving-camera benchmark on a graphical desktop with real wall time. Compare the last two samples after Auto has had a chance to adjust.

    godot --audio-driver Dummy -s tests/benchmark.gd
