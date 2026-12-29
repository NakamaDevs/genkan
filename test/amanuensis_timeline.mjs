// Run from the repository root with node test/amanuensis_timeline.mjs.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';

const makeTimeline = vm.runInNewContext(
  fs.readFileSync('scripts/amanuensis/timeline.js', 'utf8') + '\nmakeTimeline',
  { btoa },
);
const speak = {},
  originals = {};
for (const lang of ['en', 'es']) {
  const body = fs.readFileSync(
    'content/' + (lang === 'es' ? 'es/' : '') + 'projects/amanuensis.md',
    'utf8',
  );
  const cues = [...body.matchAll(/<li data-start="([\d.]+)" data-end="([\d.]+)">([^<]+)<\/li>/g)];
  originals[lang] = cues.map((m) => m[3].trim());
  assert.equal(cues.length, 8);
  const bytes = fs.readFileSync('web/projects/amanuensis/' + lang + '.wav');
  assert.equal(bytes.readUInt32LE(24), 16000);
  assert.equal(bytes.readUInt16LE(22), 1);
  assert.equal(bytes.readUInt16LE(34), 16);
  const ends = cues.map((m) => Number(m[2]));
  assert.equal(ends.at(-1), (bytes.length - 44) / 32000);
  speak[lang] = {
    bytes: new Uint8Array(bytes),
    starts: cues.map((m) => Number(m[1])),
    ends,
    duration: ends.at(-1),
    url: 'data:audio/wav;base64,' + bytes.toString('base64'),
  };
}
function pcm(url) {
  const b = Buffer.from(url.split(',')[1], 'base64');
  assert.equal(b.readUInt32LE(4), b.length - 8);
  assert.equal(b.readUInt32LE(40), b.length - 44);
  return b.subarray(44);
}
for (const lang of ['es', 'en']) {
  const src = speak[lang],
    project = makeTimeline(src, originals[lang]),
    wav = pcm(src.url);
  const change = (op, i, p) => {
    assert(project.apply(op, i, p), op);
    const view = project.view();
    assert.equal(view.lines.length, view.starts.length);
    assert.equal(pcm(view.url).length, Math.round(32000 * view.duration));
    for (let k = 0; k < view.lines.length; k++) {
      assert(view.ends[k] > view.starts[k] && view.ends[k] <= view.duration + 0.0001);
      if (k) assert(view.starts[k] >= view.ends[k - 1] - 0.00001);
    }
    return view;
  };
  assert(!project.apply('mergeNext', 0));
  assert(!project.apply('before', 0));
  assert(!project.apply('after', 7));
  assert(!project.apply('split', 0, { text: 'Test', at: 0 }));
  assert(!project.apply('edit', 2, '  '));
  const sample = originals[lang][1];
  let v = change('split', 1, { text: sample, at: sample.indexOf(' ', 9) });
  assert.equal(v.lines.length, 9);
  assert.equal(v.starts[2], v.ends[1]);
  assert.equal(v.url, src.url);
  v = change('mergePrev', 2);
  assert.equal(v.lines[1].text, sample);
  v = change('swap', 0);
  assert.equal(v.lines[0].speaker, 1);
  v = change('mergeNext', 0);
  assert.equal(v.lines.length, 7);
  v = change('edit', 0, 'Texto de prueba');
  assert.equal(v.lines[0].text, 'Texto de prueba');
  v = change('restore', 0);
  assert.equal(v.lines[0].text, originals[lang].slice(0, 2).join(' '));
  project.reset();
  assert(!project.canUndo);
  change('swap', 1);
  change('mute', 0);
  assert(!project.canJoin(0), 'merging would hide the muted range');
  assert(!project.apply('mergePrev', 1));
  change('mute', 0);
  assert(project.canJoin(0));
  project.reset();
  v = change('mute', 2);
  assert.equal(v.duration, src.duration);
  assert(v.lines[2].muted);
  const start = Math.round(32000 * src.starts[2]),
    end = Math.round(32000 * src.ends[2]);
  const muted = pcm(v.url);
  assert(muted.subarray(start, end).every((b) => b === 0));
  assert(muted.subarray(0, start).equals(wav.subarray(0, start)));
  v = change('mute', 2);
  assert(pcm(v.url).equals(wav));
  v = change('remove', 2);
  assert.equal(v.lines.length, 7);
  assert(pcm(v.url).equals(Buffer.concat([wav.subarray(0, start), wav.subarray(end)])));
  project.undo();
  assert(pcm(project.view().url).equals(wav));
  v = change('before', 2);
  assert.equal(v.starts[0], 0);
  assert(pcm(v.url).equals(wav.subarray(start)));
  v = change('after', 2);
  assert.equal(v.lines.length, 3);
  assert(pcm(v.url).equals(wav.subarray(start, Math.round(src.ends[4] * 32000))));
  v = change('remove', 1);
  v = change('remove', 1);
  assert.equal(v.lines.length, 1);
  assert(!project.apply('remove', 0));
  project.reset();
  assert.equal(project.view().url, src.url);
  assert.equal(project.view().lines.length, 8);
  console.log(lang, 'OK · cue timing, edits, voice changes, trim, mute, PCM, reset and undo');
}
