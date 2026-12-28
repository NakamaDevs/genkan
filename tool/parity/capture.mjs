// Captures the page pairs of docs/design/parity.md, to compare them by eye.
//
//   node tool/parity/capture.mjs ref
//   node tool/parity/capture.mjs ours http://127.0.0.1:8080 [home,product]
//
// The pictures, the measurements, and a side-by-side page go to
// build/parity/, which Git ignores. Do not commit a capture of the
// reference. Needs Google Chrome and Node 22 or later, and no package.
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const pairs = {
  home: ['/', '/'],
  vision: ['/vision', '/vision/'],
  updates: ['/updates', '/updates/'],
  article: ['/updates/rex-available-to-everyone', '/updates/a-new-front-door/'],
  product: ['/rex', '/projects/atode/'],
  download: ['/rex/download', '/projects/atode/download/'],
  docs: ['/rex/docs/', '/projects/atode/docs/'],
  doc: ['/rex/docs/linux/installation', '/projects/atode/docs/self-host/'],
  changelog: ['/rex/changelog', '/projects/atode/changelog/'],
  privacy: ['/privacy', '/privacy/'],
  terms: ['/terms', '/terms/'],
  'product-privacy': ['/privacy', '/projects/atode/privacy/'],
  'product-terms': ['/terms', '/projects/atode/terms/'],
};
const chrome = process.env.CHROME
  ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const out = 'build/parity';
const maxHeight = 9000; // The reference changelog is longer than 200 000 px.

const [side, second, third] = process.argv.slice(2);
const only = side === 'ref' ? second : third;
const names = only ? only.split(',') : Object.keys(pairs);
if (!['ref', 'ours'].includes(side) || (side === 'ours' && !second)
    || names.some((name) => !pairs[name])) {
  console.error('Use: capture.mjs ref [names], or capture.mjs ours <address> [names]');
  process.exit(2);
}
const origin = side === 'ref' ? 'https://www.superlogical.com' : second;
// The Python preview server drops connections when many browsers load at once.
const browsers = side === 'ref' ? 4 : 1;
const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

const jobs = [];
for (const name of names) {
  for (const width of [1360, 390]) {
    for (const mode of ['light', 'dark']) {
      jobs.push({ name, width, mode, url: origin + pairs[name][side === 'ref' ? 0 : 1] });
    }
  }
}

// Runs in the page: loads each lazy picture, then measures the page.
const measure = async () => {
  const visible = (e) => e.getBoundingClientRect().height > 0;
  const pictures = [...document.images].filter(visible);
  for (const picture of pictures) picture.loading = 'eager';
  for (let n = 0; n < 40 && pictures.some((p) => !p.complete); n++) {
    await new Promise((done) => setTimeout(done, 50));
  }
  return {
    width: document.documentElement.scrollWidth,
    height: document.documentElement.scrollHeight,
    broken: pictures.filter((p) => !p.naturalWidth).map((p) => p.src),
    headings: [...document.querySelectorAll('h1,h2,h3')].filter(visible)
      .slice(0, 24).map((e) => {
        const style = getComputedStyle(e);
        return `${e.tagName} ${style.fontSize} ${style.fontWeight}`;
      }),
  };
};

async function capture(port, job) {
  const base = `http://127.0.0.1:${port}/json`;
  const tab = await (await fetch(`${base}/new?about:blank`, { method: 'PUT' })).json();
  const socket = new WebSocket(tab.webSocketDebuggerUrl);
  await new Promise((done) => { socket.onopen = done; });
  const waiting = new Map();
  let id = 0;
  socket.onmessage = ({ data }) => {
    const { id: key, result, error } = JSON.parse(data);
    waiting.get(key)?.(result ?? error);
  };
  const send = (method, params = {}) => new Promise((done) => {
    waiting.set(++id, done);
    socket.send(JSON.stringify({ id, method, params }));
  });
  await send('Page.enable');
  await send('Page.bringToFront');
  await send('Emulation.setDeviceMetricsOverride', {
    width: job.width, height: job.width < 600 ? 844 : 900,
    deviceScaleFactor: 1, mobile: job.width < 600,
  });
  await send('Emulation.setEmulatedMedia', { features: [
    { name: 'prefers-color-scheme', value: job.mode },
    { name: 'prefers-reduced-motion', value: 'reduce' },
  ] });
  await send('Page.navigate', { url: job.url });
  await sleep(side === 'ref' ? 2500 : 600);
  const page = (await send('Runtime.evaluate', {
    expression: `(${measure})()`, awaitPromise: true, returnByValue: true,
  })).result.value;
  const { data } = await send('Page.captureScreenshot', {
    captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: job.width, height: Math.min(page.height, maxHeight), scale: 1 },
  });
  const file = `${out}/${side}/${job.name}-${job.width}-${job.mode}`;
  writeFileSync(`${file}.png`, Buffer.from(data, 'base64'));
  writeFileSync(`${file}.json`, JSON.stringify(page, null, 2));
  if (page.width > job.width) console.log(`${file}: wider than the screen, ${page.width} px`);
  if (page.broken.length) console.log(`${file}: broken pictures: ${page.broken.join(' ')}`);
  await fetch(`${base}/close/${tab.id}`);
}

async function work(index) {
  const port = 21000 + Math.floor(Math.random() * 9000) * 4 + index;
  const profile = mkdtempSync(join(tmpdir(), 'parity-'));
  const browser = spawn(chrome, [
    '--headless=new', '--hide-scrollbars', `--remote-debugging-port=${port}`,
    `--user-data-dir=${profile}`, 'about:blank',
  ], { stdio: 'ignore' });
  try {
    for (let n = 0; n < 60; n++) {
      try { await fetch(`http://127.0.0.1:${port}/json/version`); break; } catch { await sleep(150); }
    }
    for (let job = jobs.shift(); job; job = jobs.shift()) await capture(port, job);
  } finally {
    const closed = new Promise((done) => browser.once('exit', done));
    browser.kill();
    await closed;
    rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  }
}

const total = jobs.length;
mkdirSync(`${out}/${side}`, { recursive: true });
const limit = setTimeout(() => { console.error('Stopped after 100 seconds.'); process.exit(1); }, 100000);
await Promise.all(Array.from({ length: browsers }, (_, index) => work(index)));
clearTimeout(limit);

const cells = (name, width, mode) => ['ref', 'ours']
  .map((dir) => `${dir}/${name}-${width}-${mode}.png`)
  .map((file) => (existsSync(`${out}/${file}`) ? `<img src="${file}" width="${width / 2}">` : '<p>Not captured</p>'))
  .join('');
writeFileSync(`${out}/index.html`, `<!doctype html><title>Parity</title>
<style>body{font:14px system-ui}div{display:flex;gap:12px;align-items:start}</style>
${Object.keys(pairs).flatMap((name) => [1360, 390].flatMap((width) => ['light', 'dark'].map((mode) =>
    `<h2>${name}, ${width} px, ${mode}: reference, ours</h2><div>${cells(name, width, mode)}</div>`))).join('\n')}`);
console.log(`${total} captures in ${out}/${side}. Open ${out}/index.html.`);
