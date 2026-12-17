"""Playwright checks for local ZIPs and Pages, including browsers denying mouse capture."""
import sys
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image, ImageChops, ImageStat

url = sys.argv[1]
mode = sys.argv[2] if len(sys.argv)>2 else 'normal'
def different(first, last):
    # Ignore HUD changes. Confirm that the actual world moved.
    crop = (45,85,435,214)
    delta = ImageChops.difference(first.crop(crop), last.crop(crop))
    assert max(ImageStat.Stat(delta).mean)>1.5, '3D view did not change'

with sync_playwright() as p:
    browser = p.chromium.launch(args=["--enable-unsafe-swiftshader"])
    context = browser.new_context(offline=url.startswith('file:'),viewport={'width':480,'height':270})
    if mode=='denied':
        context.add_init_script("""HTMLCanvasElement.prototype.requestPointerLock = function() {
          setTimeout(()=>document.dispatchEvent(new Event("pointerlockerror")),0);
          return Promise.reject(new DOMException('Mouse capture blocked','UnknownError'));
        }""")
    if mode=='missing':
        context.add_init_script('HTMLCanvasElement.prototype.requestPointerLock=undefined')
    page = context.new_page()
    page.set_default_timeout(90000)
    errors, requests = [], []
    page.on('console', lambda m: print(m.type, m.text[:240],flush=True))
    page.on('pageerror', lambda err: errors.append(str(err)))
    page.on('request', lambda r: requests.append(r.url[:100]))
    page.goto(url)
    page.click('#play:enabled')
    page.wait_for_timeout(1000)
    def shot(i):
        path=Path('/tmp')/f'{mode}-{i}.png'
        page.screenshot(path=str(path))
        print(i,flush=True)
        return Image.open(path).convert("RGB")
    start=shot('start')
    assert page.locator('#cover').is_hidden(), 'Start screen covers a running game'
    if mode=='normal':
        assert page.evaluate('document.pointerLockElement === document.querySelector("canvas")')
        # Headless Chromium follows mouse.move() with an equal opposite warp under lock.
        # Supply one relative motion to test the captured browser-to-Godot input path.
        page.dispatch_event("#canvas","pointermove",{"movementX":210,"movementY":-25})
        page.wait_for_timeout(650)
        turned=shot('look')
        different(start,turned)
        start=turned
    else:
        assert page.locator('#fallback').is_visible()
        page.mouse.move(90,146)
        page.mouse.down()
        page.mouse.move(380,146)
        page.mouse.up()
        page.wait_for_timeout(600)
        dragged=shot('drag')
        different(start,dragged)
        page.keyboard.down('ArrowRight')
        page.wait_for_timeout(900)
        page.keyboard.up('ArrowRight')
        page.wait_for_timeout(500)
        start=shot('turn')
        different(dragged,start)
    page.keyboard.down('w')
    page.wait_for_timeout(1250)
    page.keyboard.up('w')
    page.wait_for_timeout(700)
    different(start,shot('walk'))
    page.keyboard.press('Escape')
    page.wait_for_timeout(800)
    paused=shot('pause')
    assert page.evaluate('!document.pointerLockElement')
    page.mouse.click(114,231)
    page.wait_for_timeout(800)
    different(paused,shot('resume'))
    assert page.locator('#cover').is_hidden()
    assert not errors, errors
    if url.startswith('file:'):
        assert not any(x.startswith('http') for x in requests)
    print('PASS',mode,requests,flush=True)
    browser.close()
