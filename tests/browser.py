"""Run against an extracted file URL or a Pages project URL."""
import sys
from playwright.sync_api import sync_playwright
url = sys.argv[1]
with sync_playwright() as p:
    browser = p.chromium.launch(args=["--enable-unsafe-swiftshader"])
    context = browser.new_context(offline=url.startswith('file:'),viewport={'width':640,'height':360})
    page = context.new_page()
    errors, requests = [], []
    page.on('console', lambda m: print(m.type, m.text[:260],flush=True))
    page.on('pageerror', lambda err: (print('PAGE ERROR',err,flush=True),errors.append(str(err))))
    page.on('request', lambda r: requests.append(r.url[:100]))
    page.goto(url, timeout=60000)
    page.wait_for_selector('#play:enabled', timeout=60000)
    print('Ready',flush=True)
    page.click('#play')
    print('Started',flush=True)
    page.wait_for_function('document.pointerLockElement === document.querySelector("canvas") && !!document.pointerLockElement',timeout=12000)
    print('Mouse captured',flush=True)
    page.wait_for_timeout(1700)
    page.screenshot(path='/tmp/web1.png')
    page.keyboard.down('w')
    page.wait_for_timeout(1200)
    page.keyboard.up('w')
    page.mouse.move(390,150)
    page.wait_for_timeout(700)
    page.screenshot(path='/tmp/web2.png')
    page.keyboard.press('Escape')
    page.wait_for_timeout(800)
    page.screenshot(path='/tmp/web3.png')
    print(requests, errors)
    assert not errors
    assert not any(x.startswith('http') for x in requests) if url.startswith('file:') else True
    browser.close()
