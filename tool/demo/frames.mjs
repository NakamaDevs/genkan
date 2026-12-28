// Checks the live frames of the Atode page in a browser (ATODE-AC21 to
// ATODE-AC25).
//
//   node tool/demo/frames.mjs http://127.0.0.1:8788 [part]
//
// A part is 1440, 1024, 390, use, focus, colors, or fallback. Each part has
// its own browser, so parts can run at the same time. No part runs them all.
//
// The pictures go to build/demo-check/, which Git ignores. Needs Google
// Chrome and Node 22 or later, and no package.
import { spawn } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const site = process.argv[2]?.replace(/\/$/, '');
if (!site) {
  console.error('Use: frames.mjs <address of the site>');
  process.exit(2);
}
const parts = ['1440', '1024', '390', 'use', 'focus', 'colors', 'fallback'];
const only = process.argv[3];
if (only && !parts.includes(only)) {
  console.error(`The part must be one of: ${parts.join(', ')}.`);
  process.exit(2);
}
const has = (part) => !only || only === part;
const chrome = process.env.CHROME
  ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const out = 'build/demo-check';
const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

let failed = 0;
const check = (name, good, detail = '') => {
  if (!good) failed++;
  console.log(`${good ? 'pass' : 'FAIL'}  ${name}${detail ? `: ${detail}` : ''}`);
};

const port = 21000 + Math.floor(Math.random() * 30000);
const profile = mkdtempSync(join(tmpdir(), 'frames-check-'));
const browser = spawn(chrome, [
  '--headless=new', '--hide-scrollbars', `--remote-debugging-port=${port}`,
  `--user-data-dir=${profile}`, 'about:blank',
], { stdio: 'ignore' });
const limit = setTimeout(() => {
  console.error('Stopped after 180 seconds.');
  browser.kill();
  process.exit(1);
}, 180000);

try {
  for (let n = 0; n < 60; n++) {
    try { await fetch(`http://127.0.0.1:${port}/json/version`); break; } catch { await sleep(150); }
  }
  const tab = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
  const socket = new WebSocket(tab.webSocketDebuggerUrl);
  await new Promise((done) => { socket.onopen = done; });
  const waiting = new Map();
  let requests = [];
  const errors = [];
  let id = 0;
  socket.onmessage = ({ data }) => {
    const { id: key, result, error, method, params } = JSON.parse(data);
    if (key) waiting.get(key)?.(result ?? error);
    if (method === 'Network.requestWillBeSent') requests.push(params.request.url);
    if (method === 'Network.webSocketCreated') requests.push(params.url);
    if (method === 'Runtime.exceptionThrown') {
      errors.push(params.exceptionDetails.exception?.description ?? params.exceptionDetails.text);
    }
  };
  const send = (method, params = {}) => new Promise((done) => {
    waiting.set(++id, done);
    socket.send(JSON.stringify({ id, method, params }));
  });
  const run = async (action, ...values) => {
    const { result, exceptionDetails } = await send('Runtime.evaluate', {
      expression: `(${action})(...${JSON.stringify(values)})`,
      awaitPromise: true, returnByValue: true,
    });
    if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
    return result.value;
  };
  const until = async (action, ...values) => {
    for (let n = 0; n < 100; n++) {
      if (await run(action, ...values)) return true;
      await sleep(50);
    }
    return false;
  };
  const media = (values) => send('Emulation.setEmulatedMedia', {
    media: values.media ?? '',
    features: Object.entries({
      'prefers-color-scheme': 'light', 'prefers-reduced-motion': 'no-preference', ...values,
    }).filter(([name]) => name !== 'media').map(([name, value]) => ({ name, value })),
  });
  const size = (width, height) => send('Emulation.setDeviceMetricsOverride', {
    width, height, deviceScaleFactor: 1, mobile: width < 600,
  });
  const open = async (path = '/projects/atode/') => {
    requests = [];
    await send('Page.navigate', { url: 'about:blank' });
    await send('Page.navigate', { url: site + path });
    await until(() => document.readyState === 'complete');
    await sleep(300);
  };
  const picture = async (name) => {
    const { data } = await send('Page.captureScreenshot');
    writeFileSync(`${out}/${name}.png`, Buffer.from(data, 'base64'));
  };
  // Scrolls to frame [n] and waits until it is live.
  const show = async (n) => {
    await run((n) => document.querySelectorAll('.live')[n]
      .scrollIntoView({ block: 'center', behavior: 'instant' }), n);
    const live = await until((n) => 'on' in document.querySelectorAll('.live')[n].dataset, n);
    await sleep(150);
    return live;
  };
  // The place on the screen of the first visible [selector] in frame [n]
  // whose text starts with [text].
  const place = (n, selector, text) => run((n, selector, text) => {
    const frame = document.querySelectorAll('.live')[n].querySelector('iframe');
    const target = [...frame.contentDocument.querySelectorAll(selector)]
      .find((e) => e.textContent.trim().startsWith(text) && e.getClientRects().length);
    if (!target) return null;
    target.scrollIntoView({ block: 'nearest' });
    const outer = frame.getBoundingClientRect();
    const inner = target.getBoundingClientRect();
    const scale = outer.width / frame.offsetWidth;
    return {
      x: outer.x + (inner.x + inner.width / 2) * scale,
      y: outer.y + (inner.y + inner.height / 2) * scale,
    };
  }, n, selector, text);
  // A real click of the mouse, through the page.
  const click = async (n, selector, text = '') => {
    const at = await place(n, selector, text);
    if (!at) return false;
    for (const type of ['mousePressed', 'mouseReleased']) {
      await send('Input.dispatchMouseEvent', { type, ...at, button: 'left', clickCount: 1 });
    }
    await sleep(250);
    return true;
  };
  const key = async (name, modifiers = 0) => {
    const code = { Tab: 9, Enter: 13 }[name];
    for (const type of ['keyDown', 'keyUp']) {
      await send('Input.dispatchKeyEvent', {
        type, key: name, code: name, windowsVirtualKeyCode: code, modifiers,
        ...(name === 'Enter' && type === 'keyDown' ? { text: '\r' } : {}),
      });
    }
  };
  const state = (n) => run((n) => {
    const box = document.querySelectorAll('.live')[n];
    const frame = box.querySelector('iframe');
    const page = frame.contentDocument;
    const [a, b] = [box.getBoundingClientRect(), frame.getBoundingClientRect()];
    return {
      heading: page.querySelector('#app h1').textContent.trim(),
      filters: page.querySelector('[data-test="filters"]')?.open ?? false,
      width: frame.contentWindow.innerWidth,
      wide: page.documentElement.scrollWidth,
      scale: +(b.width / frame.offsetWidth).toFixed(2),
      fits: Math.abs(a.width - b.width) < 1.5 && Math.abs(a.height - b.height) < 1.5,
      background: getComputedStyle(page.body).backgroundColor,
      still: getComputedStyle(box.querySelector('.live-still')).visibility,
    };
  }, n);
  const lightness = (color) => {
    const [r, g, b] = color.match(/[\d.]+/g).map(Number);
    return (r + g + b) / 3;
  };

  mkdirSync(out, { recursive: true });
  for (const domain of ['Page', 'Network', 'Runtime']) await send(`${domain}.enable`);
  // Without this, a tab in the background matches no `:focus` rule.
  await send('Emulation.setFocusEmulationEnabled', { enabled: true });
  const views = [
    ['computer', /^Saved links/], ['phone', /^Saved links/],
    ['find', /^Saved links/], ['sessions', /^Sessions/], ['data', /^Settings/],
  ];

  await size(1440, 900);
  await media({});
  for (const [width, height] of [[1440, 900], [1024, 768], [390, 844]]) {
    if (!has(`${width}`)) continue;
    await size(width, height);
    await media({});
    await open();
    const started = await run(() => [...document.querySelectorAll('.live iframe')]
      .filter((frame) => frame.contentDocument?.querySelector('#app')).length);
    check(`${width}: the frames far below do not load at the start`, started < views.length, `${started} loaded`);
    for (const [n, [name, heading]] of views.entries()) {
      const live = await show(n);
      check(`${width}: ${name} is live`, live);
      if (!live) continue;
      const now = await state(n);
      check(`${width}: ${name} shows its view, in its window`,
        heading.test(now.heading) && now.fits && now.wide <= now.width && now.still === 'hidden'
        && (name !== 'phone' || now.width === 390) && (name !== 'find' || now.filters),
        JSON.stringify(now));
      await picture(`frame-${name}-${width}`);
    }
    check(`${width}: no frame took the focus`, await run(() => document.activeElement === document.body),
      await run(() => document.activeElement.tagName));
    check(`${width}: the page is not wider than the screen`,
      await run(() => document.documentElement.scrollWidth <= innerWidth));
    const other = requests.filter((url) => !url.startsWith(`${site}/`) && !/^(data|about):/.test(url));
    check(`${width}: each request goes to the same host`, requests.length > 0 && !other.length,
      `${requests.length} requests ${other.join(' ')}`);
  }

  if (has('use')) {
    // Click and scroll
    await size(1440, 900);
    await open();
    await show(0);
    const top = () => run(() => [scrollY, document.querySelector('.live iframe').contentWindow.scrollY]);
    const at = await run(() => {
      const box = document.querySelector('.live').getBoundingClientRect();
      return { x: box.x + box.width / 2, y: box.y + box.height / 2 };
    });
    const before = await top();
    await send('Input.dispatchMouseEvent', { type: 'mouseWheel', ...at, deltaX: 0, deltaY: 200 });
    await sleep(500);
    const after = await top();
    check('the wheel scrolls the app and not the page', after[1] > before[1] && after[0] === before[0], `${before} -> ${after}`);
    const row = () => run(() => document.querySelector('.live iframe').contentDocument.querySelector('.stories li').innerText.replace(/\s+/g, ' '));
    const unread = await row();
    await click(0, '.stories li button', 'Mark read');
    check('a click marks a link as read', (await row()) !== unread, await row());
    await click(0, '#demo-url');
    await send('Input.insertText', { text: 'https://check.example/page' });
    await key('Enter');
    check('the save form works', await until(() => document.querySelector('.live iframe').contentDocument
      .querySelector('.stories li').textContent.includes('check.example')));
    await click(0, 'nav a', 'Sessions');
    check('a click opens another view', /^Sessions/.test((await state(0)).heading));
    const targets = async () => (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).filter((t) => t.type === 'page').length;
    const tabs = await targets();
    await show(1);
    await click(1, 'a.story-title');
    check('a sample link opens no window', (await targets()) === tabs && await run(() => location.pathname === '/projects/atode/'));
    await show(3);
    await click(3, '#app a[href*="session"]:not(nav a)');
    check('a click opens a session', !/^Sessions/.test((await state(3)).heading), (await state(3)).heading);
    await picture('frame-session-open');
  }

  if (has('focus')) {
    // Focus
    await open();
    await show(0);
    await run(() => document.querySelector('.live > a').focus());
    await picture('frame-skip-link');
    check('the link that skips a frame shows, and the frame does not move', await run(() => {
      const box = document.querySelector('.live').getBoundingClientRect();
      const link = document.activeElement.getBoundingClientRect();
      const frame = document.querySelector('.live iframe').getBoundingClientRect();
      return link.width > 60 && link.top >= box.top && link.bottom < box.bottom && Math.abs(frame.top - box.top) < 1;
    }));
    await key('Tab');
    check('Tab goes into the frame', await run(() => document.activeElement.tagName === 'IFRAME'));
    let presses = 1;
    while (presses < 200 && await run(() => document.activeElement === document.querySelector('.live iframe'))) {
      await key('Tab');
      presses++;
    }
    check('Tab goes out of the frame', presses < 200, `${presses} presses, then ${await run(() => document.activeElement.outerHTML.slice(0, 60))}`);
    await key('Tab', 8);
    check('Shift and Tab go back into it', await run(() => document.activeElement === document.querySelector('.live iframe')));
    await run(() => document.querySelector('.live > a').focus());
    await key('Enter');
    await key('Tab');
    check('the link skips the frame', await run(() => document.activeElement !== document.querySelector('.live iframe')
      && document.querySelector('.live iframe').compareDocumentPosition(document.activeElement) === 4));
  }

  if (has('colors')) {
    // Colors
    await open();
    for (const n of [0, 1]) await show(n);
    check('light system: the frame is light', lightness((await state(0)).background) > 200, (await state(0)).background);
    await run(() => document.querySelector('[data-theme-toggle]').click());
    await sleep(100);
    check('the switch makes the frames dark', lightness((await state(0)).background) < 80
      && lightness((await state(1)).background) < 80, (await state(0)).background);
    await run(() => scrollTo({ top: 0, behavior: 'instant' }));
    await picture('frame-switch-dark-1440');
    await show(3);
    check('a frame that loads later is dark too', lightness((await state(3)).background) < 80);
    await picture('frame-sessions-dark-1440');
    await media({ 'prefers-color-scheme': 'dark' });
    await run(() => document.querySelector('[data-theme-toggle]').click());
    await sleep(100);
    check('dark system, light page: the frame is light', lightness((await state(0)).background) > 200);
    await run(() => localStorage.removeItem('theme'));
    await open();
    await show(0);
    check('dark system: the frame is dark', lightness((await state(0)).background) < 80);
    await media({});
    await sleep(100);
    check('the frame follows a change of the system', lightness((await state(0)).background) > 200);
  }

  if (has('fallback')) {
    // The picture stays
    const fallback = () => run(() => [...document.querySelectorAll('.live')].every((box) => !('on' in box.dataset)
      && !box.querySelector('iframe') && getComputedStyle(box.querySelector('.live-still')).visibility === 'visible'));
    await open();
    await show(0);
    await media({ media: 'print' });
    check('print shows the picture', await run(() => {
      const box = document.querySelector('.live');
      return 'on' in box.dataset && getComputedStyle(box.querySelector('iframe')).display === 'none'
        && getComputedStyle(box.querySelector('.live-still')).visibility === 'visible';
    }));
    await media({ 'prefers-reduced-motion': 'reduce' });
    await open();
    check('reduced motion shows the pictures', await fallback());
    check('reduced motion loads no demo', !requests.some((url) => url.includes('/demo/')));
    await media({});
    await send('Emulation.setScriptExecutionDisabled', { value: true });
    await open();
    check('no JavaScript shows the pictures', await fallback());
    await picture('frame-no-script-1440');
    await send('Emulation.setScriptExecutionDisabled', { value: false });
    await send('Network.setCacheDisabled', { cacheDisabled: true });
    await send('Network.setBlockedURLs', { urls: ['*/demo/main.dart.js'] });
    await open();
    await sleep(1000);
    check('a slow or failed demo shows the picture', await run(() => {
      const box = document.querySelector('.live');
      return !('on' in box.dataset) && getComputedStyle(box.querySelector('iframe')).opacity === '0';
    }));
    await sleep(10500);
    check('a failed demo goes away', await run(() => !document.querySelector('.live iframe')));
    await send('Network.setBlockedURLs', { urls: [] });

    await open('/es/projects/atode/');
    check('the Spanish page has the live frame', await show(0));
  }

  check('no error in the page', errors.length === 0, errors.join(' | '));
} finally {
  clearTimeout(limit);
  const closed = new Promise((done) => browser.once('exit', done));
  browser.kill();
  await closed;
  rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
}
console.log(failed ? `${failed} checks failed.` : `All checks pass. Pictures: ${out}/.`);
process.exit(failed ? 1 : 0);
