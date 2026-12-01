// End-to-end check of the example app in Chrome, for both JS and Wasm builds.
//
// 1. cd example
//    flutter build web --release --base-href /kpostal_web/ -o build/web-js
//    flutter build web --wasm --release --base-href /kpostal_web/ -o build/web-wasm
// 2. node tool/e2e_demo.cjs [js|wasm|both] [screenshot dir]
//
// Needs the `playwright` npm package. It searches a real address, picks the
// first result and checks that the app shows the returned postcode.
const http = require('http');
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const root = path.resolve(__dirname, '..');
const mode = process.argv[2] || 'both';
const shotDir = path.resolve(process.argv[3] || path.join(root, 'screenshots'));
const query = '판교역로 166';

const types = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript',
  '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png',
  '.otf': 'font/otf', '.ttf': 'font/ttf', '.css': 'text/css',
};

function serve(dir) {
  return new Promise((resolve) => {
    const server = http.createServer((req, res) => {
      let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
      if (!p.startsWith('/kpostal_web/')) { res.writeHead(404); return res.end(); }
      p = p.slice('/kpostal_web/'.length) || 'index.html';
      const file = path.join(dir, p);
      if (!file.startsWith(dir) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
        res.writeHead(404); return res.end();
      }
      res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' });
      fs.createReadStream(file).pipe(res);
    });
    server.listen(0, '127.0.0.1', () => resolve(server));
  });
}

async function postcodeFrame(page) {
  for (let i = 0; i < 60; i++) {
    for (const f of page.frames()) {
      if (/postcode\.map\.kakao\.com/.test(f.url())) {
        const input = f.locator('input[type="text"], input[type="search"]').first();
        if (await input.count()) return f;
      }
    }
    await page.waitForTimeout(500);
  }
  throw new Error('Kakao Postcode frame did not appear');
}

// Flutter exposes text through its semantics tree, often as aria-label.
async function waitForText(page, pattern) {
  const handle = await page.waitForFunction(
    (source) => {
      const re = new RegExp(source);
      for (const el of document.querySelectorAll('flt-semantics-host *')) {
        for (const text of [el.getAttribute('aria-label'), el.textContent]) {
          const m = text && text.match(re);
          if (m) return m[0];
        }
      }
      return null;
    },
    pattern.source,
    { timeout: 20000 },
  ).catch(async (e) => {
    await page.screenshot({ path: path.join(shotDir, 'failure.png') });
    throw e;
  });
  return handle.jsonValue();
}

async function pickFirstResult(page, { onTyping, onResults } = {}) {
  const frame = await postcodeFrame(page);
  const input = frame.locator('input[type="text"], input[type="search"]').first();
  if (onTyping) {
    await input.focus();
    await input.pressSequentially(query, { delay: 120 });
    await onTyping();
  } else {
    await input.fill(query);
  }
  await input.press('Enter');
  // The result list may live in a nested frame of the postcode frame.
  for (let i = 0; i < 40; i++) {
    for (const f of page.frames()) {
      if (!/kakao\.com/.test(f.url())) continue;
      const link = f.locator('.link_post, .list_post a, li a').first();
      if (await link.count() && await link.isVisible().catch(() => false)) {
        if (onResults) {
          await page.waitForTimeout(600);
          await onResults();
        }
        await link.click();
        return;
      }
    }
    await page.waitForTimeout(500);
  }
  throw new Error('No search result to click');
}

async function run(build, browser) {
  const server = await serve(path.join(root, 'example', 'build', `web-${build}`));
  const url = `http://127.0.0.1:${server.address().port}/kpostal_web/`;
  const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
  const loaded = [];
  page.on('response', (r) => loaded.push(r.url()));
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));

  await page.goto(url);
  await page.waitForSelector('flutter-view, flt-glass-pane', { timeout: 60000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);

  // Dialog demo: open, search, pick, and read the result text.
  await page.getByRole('tab', { name: '다이얼로그' }).click();
  await page.getByRole('button', { name: 'showKakaoAddressDialog' }).click();
  await postcodeFrame(page);
  await page.waitForTimeout(1000);
  await page.screenshot({ path: path.join(shotDir, `${build}-1-dialog-open.png`) });
  await pickFirstResult(page);
  const result = await waitForText(page, /\d{5} \S.+/);
  await page.screenshot({ path: path.join(shotDir, `${build}-2-dialog-result.png`) });

  // Inline demo: the widget sits in the layout next to the result table.
  await page.getByRole('tab', { name: '화면에 넣기' }).click();
  await postcodeFrame(page);
  await page.waitForTimeout(1000);
  await pickFirstResult(page);
  await waitForText(page, /roadAddress/);
  // The inline widget puts a fresh search back after a pick.
  await postcodeFrame(page);
  await page.waitForTimeout(1000);
  await page.screenshot({ path: path.join(shotDir, `${build}-3-inline-result.png`) });

  // Mobile web: the sign-up form opens a bottom sheet.
  await page.setViewportSize({ width: 390, height: 844 });
  await page.waitForTimeout(800);
  await page.getByRole('tab', { name: '회원가입' }).click();
  await page.getByRole('button', { name: '주소 검색' }).click();
  await postcodeFrame(page);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: path.join(shotDir, `${build}-4-mobile-sheet.png`) });
  await pickFirstResult(page);
  await page.waitForTimeout(1500);
  await page.screenshot({ path: path.join(shotDir, `${build}-5-mobile-filled.png`) });

  // Mobile web: KakaoAddressField in a shipping form, recorded for the GIF.
  const frames = path.join(shotDir, 'frames');
  fs.rmSync(frames, { recursive: true, force: true });
  fs.mkdirSync(frames, { recursive: true });
  let n = 0;
  const frame = async (repeat = 1) => {
    const buf = await page.screenshot();
    for (let i = 0; i < repeat; i++) {
      fs.writeFileSync(path.join(frames, `f${String(n++).padStart(3, '0')}.png`), buf);
    }
  };
  await page.getByRole('tab', { name: '배송지' }).click();
  await page.waitForTimeout(800);
  await page.screenshot({ path: path.join(shotDir, `${build}-6-field-empty.png`) });
  await frame(6);
  await page.getByRole('button', { name: '배송지를 검색하세요' }).click();
  await postcodeFrame(page);
  await page.waitForTimeout(1200);
  await frame(4);
  await pickFirstResult(page, {
    onTyping: async () => {
      await page.screenshot({ path: path.join(shotDir, `${build}-7-searching.png`) });
      await frame(4);
    },
    onResults: async () => {
      await page.screenshot({ path: path.join(shotDir, `${build}-8-results.png`) });
      await frame(6);
    },
  });
  await waitForText(page, /\(\d{5}\) \S.+/);
  await page.waitForTimeout(800);
  await page.screenshot({ path: path.join(shotDir, `${build}-9-field-filled.png`) });
  await frame(10);

  const usedWasm = loaded.some((u) => u.endsWith('main.dart.wasm'));
  const usedJs = loaded.some((u) => u.endsWith('main.dart.js'));
  await page.close();
  server.close();
  return { build, result, usedWasm, usedJs, errors };
}

(async () => {
  fs.mkdirSync(shotDir, { recursive: true });
  // Prefer the installed Google Chrome; fall back to Playwright's Chromium.
  const browser = await chromium
    .launch({ channel: 'chrome' })
    .catch(() => chromium.launch());
  const builds = mode === 'both' ? ['js', 'wasm'] : [mode];
  let failed = false;
  for (const b of builds) {
    try {
      const r = await run(b, browser);
      console.log(JSON.stringify(r));
      if (b === 'wasm' && !r.usedWasm) failed = true;
    } catch (e) {
      failed = true;
      console.log(JSON.stringify({ build: b, error: String(e) }));
    }
  }
  await browser.close();
  process.exit(failed ? 1 : 0);
})();
