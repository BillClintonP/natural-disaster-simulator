# Breakwater · Stage 1 v2 test report

[Play the verified build](https://billclintonp.github.io/natural-disaster-simulator/?v=2) · [Download gameplay screenshots](https://github.com/BillClintonP/natural-disaster-simulator/raw/refs/heads/downloads/Breakwater-Screenshots.zip)

The published game was built from commit 466d798 with Godot 4.7.2 stable. The subsequent source update disables parallel asset imports in the editor and adds this report. Runtime code is unchanged.

## Playability

| Check | Result |
| --- | --- |
| Course and first-person movement | 14 of 14 passed, including collisions, slopes, camera limits, jump, crouch and recovery |
| Settings and input | 16 of 16 passed, including saved keys, sensitivity, pause and 20 consecutive resets |
| Performance settings | 10 of 10 passed, including the 60 FPS cap, 60 Hz physics, adaptive response to 54 FPS, manual override and software graphics detection |
| Browser ZIP | Extracted and opened index.html with Chromium offline. Passed with mouse capture allowed, rejected and unavailable. The only request was for the local file |
| GitHub Pages | Deployment succeeded. The live page and tested HTML matched byte for byte. Passed the blocked-capture test at 963 × 917 |
| Downloads | Downloaded both public game ZIPs again and verified SHA-256 checksums against the originals |
| Windows package | Checked Windows x64 executable format and Godot pack signature. The Windows and Linux game data matched byte for byte. Launched the Linux export headlessly |
| Fresh project | Two imports crashed while Godot was processing both fonts concurrently. Three consecutive fresh imports passed with serial editor imports, then all 40 tests passed |

The previous browser build put a startup error over a running game when Chromium rejected pointer lock. The regression test simulates that rejection. It checks the cover disappears, compares the rendered world before and after dragging, arrow-key turning and walking, then checks Escape and Resume. For allowed capture, Chromium granted actual pointer lock and the test supplied a relative pointer event to avoid headless cursor recentering. The hosted test fetched the live HTTPS document with the host certificate store and passed the verified bytes to Chromium at the Pages URL.

## Performance

The moving-camera benchmark used a two-CPU Linux environment with Mesa llvmpipe software rendering. Each column is a four-second average. Auto adjusts internal 3D resolution while keeping the interface at window resolution.

| Window and build | First sample | Second | Third |
| --- | ---: | ---: | ---: |
| Original 1280 × 720 | 17.24 FPS | 17.43 FPS | 16.23 FPS |
| Optimized 1280 × 720 | 30.73 FPS | 49.69 FPS | 46.03 FPS |
| Optimized 960 × 540 | 41.00 FPS | 59.14 FPS | 57.82 FPS |

The 960 × 540 run ended at a 3D scale of 0.67. The Auto screenshot shows the instantaneous counter. The four Medium images are scripted camera captures from the running Godot scene. The two browser images show the deployed course with mouse capture blocked. Chromium used CPU-based SwiftShader and showed only 5 FPS in the initial live screenshot. The browser checks establish functionality, not a sustained 60 FPS. No GPU-accelerated Windows benchmark was available.

## Check on a school computer

1. Follow school software rules. Extract the whole Windows ZIP and start Breakwater.exe with the network disconnected. Keep the PCK file beside it. The executable is unsigned.
2. Alternatively extract the browser ZIP and open index.html in a current version of Chrome or Edge. Check WebGL 2 and WebAssembly availability. If local files are blocked, try the Pages link when online.
3. Enter training. Try WASD, mouse look, sprint, jump, crouch, reset, Esc and Resume. If mouse capture is blocked, try left-button drag or the arrow keys.
4. Keep Auto enabled. Walk the course for one minute and record typical and lowest FPS. Try 960 × 540 if needed. Record the GPU, driver, RAM, OS, browser, screen resolution and power mode.
5. Change sensitivity and a binding, save, then reopen. Repeat on a second PC. Browser storage and application restrictions vary by school.

Physical Windows input, graphics drivers, school policies, offline first launch on Windows and performance on the intended computers still require a real-device check.
