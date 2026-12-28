// Checks the pinned Atode demo in a browser (ATODE-AC18).
//
//   node tool/demo/check.mjs http://127.0.0.1:8788
//
// The pictures go to build/demo-check/, which Git ignores. Needs Google
// Chrome and Node 22 or later, and no package.
import { spawn } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const site = process.argv[2]?.replace(/\/$/, '');
if (!site) {
  console.error('Use: check.mjs <address of the site>');
  process.exit(2);
}
const address = `${site}/projects/atode/demo/`;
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
const profile = mkdtempSync(join(tmpdir(), 'demo-check-'));
const browser = spawn(chrome, [
  '--headless=new', '--hide-scrollbars', `--remote-debugging-port=${port}`,
  `--user-data-dir=${profile}`, 'about:blank',
], { stdio: 'ignore' });
const limit = setTimeout(() => {
  console.error('Stopped after 60 seconds.');
  browser.kill();
  process.exit(1);
}, 60000);

try {
  for (let n = 0; n < 60; n++) {
    try { await fetch(`http://127.0.0.1:${port}/json/version`); break; } catch { await sleep(150); }
  }
  const tab = await (await fetch(`http://127.0.0.1:${port}/json/new?about:blank`, { method: 'PUT' })).json();
  const socket = new WebSocket(tab.webSocketDebuggerUrl);
  await new Promise((done) => { socket.onopen = done; });
  const waiting = new Map();
  const requests = [];
  const errors = [];
  let id = 0;
  socket.onmessage = ({ data }) => {
    const { id: key, result, error, method, params } = JSON.parse(data);
    if (key) waiting.get(key)?.(result ?? error);
    if (method === 'Network.requestWillBeSent') requests.push(params.request.url);
    if (method === 'Network.webSocketCreated') requests.push(params.url);
    if (method === 'Network.responseReceived' && params.response.status >= 400) {
      errors.push(`${params.response.status} ${params.response.url}`);
    }
    if (method === 'Runtime.exceptionThrown') errors.push(params.exceptionDetails.text);
    if (method === 'Log.entryAdded' && params.entry.level === 'error') errors.push(params.entry.text);
  };
  const send = (method, params = {}) => new Promise((done) => {
    waiting.set(++id, done);
    socket.send(JSON.stringify({ id, method, params }));
  });
  // Runs [action] in the page with [values], and gives its result.
  const run = async (action, ...values) => {
    const { result, exceptionDetails } = await send('Runtime.evaluate', {
      expression: `(${action})(...${JSON.stringify(values)})`,
      awaitPromise: true, returnByValue: true, userGesture: true,
    });
    if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
    return result.value;
  };
  const until = async (action, ...values) => {
    for (let n = 0; n < 60; n++) {
      if (await run(action, ...values)) return true;
      await sleep(50);
    }
    return false;
  };
  const ready = () => until(() => !!document.querySelector('.stories li'));
  const open = async (url) => { await send('Page.navigate', { url }); await sleep(200); return ready(); };
  const reload = async () => { await send('Page.reload', { ignoreCache: true }); await sleep(300); return ready(); };
  const size = (width, height) => send('Emulation.setDeviceMetricsOverride', {
    width, height, deviceScaleFactor: 1, mobile: width < 600,
  });
  const colors = (value) => send('Emulation.setEmulatedMedia', {
    features: [{ name: 'prefers-color-scheme', value }],
  });
  const picture = async (name) => {
    const { data } = await send('Page.captureScreenshot');
    writeFileSync(`${out}/${name}.png`, Buffer.from(data, 'base64'));
  };
  // Clicks a visible button or link by its text, in [scope].
  const click = (text, scope = 'body') => until((text, scope) => {
    const target = [...document.querySelectorAll(scope)]
      .flatMap((e) => [...e.querySelectorAll('button, a')])
      .find((e) => e.textContent.trim().startsWith(text) && e.getClientRects().length);
    target?.click();
    return !!target;
  }, text, scope);
  // The same, in the row of the link with [title].
  const clickRow = (title, text) => until((title, text) => {
    const row = [...document.querySelectorAll('.stories li')].find((e) => e.textContent.includes(title));
    const target = [...(row?.querySelectorAll('button') ?? [])].find((e) => e.textContent.trim() === text);
    target?.click();
    return !!target;
  }, title, text);
  const row = (title) => run((title) => [...document.querySelectorAll('.stories li')]
    .find((e) => e.textContent.includes(title))?.innerText ?? null, title);
  // A row can also link to its session, so only its first link with a text counts.
  const titles = () => run(() => [...document.querySelectorAll('.stories li')]
    .map((e) => [...e.querySelectorAll('a')].map((a) => a.textContent.trim()).find(Boolean)));

  mkdirSync(out, { recursive: true });
  for (const domain of ['Page', 'Network', 'Runtime', 'Log']) await send(`${domain}.enable`);
  await size(1360, 900);
  await colors('light');

  check('the demo opens', await open(address));
  const navigation = await run(() => [...document.querySelectorAll('nav')]
    .filter((e) => e.getClientRects().length).map((e) => e.innerText).join(' '));
  check('the new navigation shows', ['Saved links', 'Sessions', 'Settings'].every((name) => navigation.includes(name)), navigation.replace(/\s+/g, ' '));
  await picture('desktop-light');

  // Save
  const own = 'A link of the check';
  await run((own) => {
    const [url, title] = document.querySelectorAll('.demo-save input');
    for (const [field, value] of [[url, 'https://check.example/page'], [title, own]]) {
      field.value = value;
      field.dispatchEvent(new Event('input', { bubbles: true }));
      field.dispatchEvent(new Event('change', { bubbles: true }));
    }
  }, own);
  await click('Save', '.demo-save');
  check('a saved link shows', await until((own) => document.querySelector('.stories li')?.textContent.includes(own), own));

  // Read and archive
  const [, second] = await titles();
  const before = await row(own);
  check('"Mark read" is in the row', await clickRow(own, 'Mark read'), before?.replace(/\s+/g, ' '));
  await sleep(200);
  const after = await row(own);
  check('the row changes when the link is read', after !== before, after?.replace(/\s+/g, ' '));
  check('"Archive" is in the row', await clickRow(second, 'Archive'), second);
  const archived = (title) => [...document.querySelectorAll('.stories li')]
    .some((e) => e.textContent.includes(title) && /\bArchived\b/.test(e.innerText));
  check('the row says "Archived"', await until(archived, second), second);

  await reload();
  check('after a reload, the saved link is there and is read', (await row(own)) === after);
  check('after a reload, the archived link is still archived', await run(archived, second));
  await picture('desktop-changed');

  // The other destinations, each below the address of the demo
  for (const name of ['Sessions', 'Settings', 'Saved links']) {
    await click(name, 'nav');
    await sleep(250);
    const { href, heading } = await run(() => ({ href: location.href, heading: document.querySelector('h1')?.textContent }));
    check(`${name} opens below the demo`, href.startsWith(address) && heading?.includes(name), `${href} "${heading}"`);
    if (name === 'Sessions') await picture('sessions');
  }
  await click('Archived');
  await sleep(250);
  const shown = await titles();
  check('the archive has the archived link, and not the other one', shown.includes(second) && !shown.includes(own), shown.join(', '));
  await picture('archive');

  await size(390, 844);
  await colors('dark');
  await open(address);
  const width = await run(() => document.documentElement.scrollWidth);
  check('a phone shows the demo at its width', width <= 390, `${width} px`);
  await picture('phone-dark');

  const hosts = requests.filter((url) => !url.startsWith('data:') && !url.startsWith('about:'));
  const other = hosts.filter((url) => !url.startsWith(address));
  check('each request is for a file of the demo', hosts.length > 0 && other.length === 0,
    `${hosts.length} requests ${other.join(' ')}`);
  check('no error in the console', errors.length === 0, errors.join(' | '));
} finally {
  clearTimeout(limit);
  const closed = new Promise((done) => browser.once('exit', done));
  browser.kill();
  await closed;
  rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
}
console.log(failed ? `${failed} checks failed.` : `All checks pass. Pictures: ${out}/.`);
process.exit(failed ? 1 : 0);
