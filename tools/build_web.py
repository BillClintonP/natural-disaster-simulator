"""Generate a portable, single-file web build from the Godot Web preset."""
import base64
import gzip
import shutil
import subprocess
import tempfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
docs = root / 'docs'
docs.mkdir(exist_ok=True)
def pack(path):
    return base64.b64encode(gzip.compress(path.read_bytes(), mtime=0)).decode()

with tempfile.TemporaryDirectory() as d:
    out = Path(d)
    subprocess.run(['godot','--headless','--export-release','Web',str(out/'game.html')],cwd=root,check=True)
    js = (out/'game.js').read_text()
    # Route the official loader's two preloads to embedded data without changing browser fetch.
    if js.count("return fetch(file).then")!=1:
        raise RuntimeError("Check preloader compatibility after upgrading Godot")
    js=js.replace("return fetch(file).then","return embeddedFile(file).then")
    # Godot probes for PWA updates, which aren't available to file:// pages.
    probe='if("serviceWorker"in navigator)'
    if probe not in js: raise RuntimeError("Check PWA probe after upgrading Godot")
    js=js.replace(probe,'if(location.protocol!=="file:" && "serviceWorker"in navigator)')
    html=(root/'tools/shell.html').read_text().replace('@ENGINE@',js.replace('</script','<\\/script'))
    for ext in ('wasm','pck'):
        html=html.replace('@'+ext+'@',pack(out/('game.'+ext)))
    (docs/'index.html').write_text(html)
for name in ['APACHE.txt','FONT-LICENSE.txt','GODOT-LICENSE.txt','GODOT-THIRD-PARTY.txt']:
    shutil.copyfile(root/name,docs/name)
