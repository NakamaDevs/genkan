// Edits are ranges of frames in the original 16-bit mono WAV.
// Only cuts change timestamps. Muting preserves the duration.
function makeTimeline(source, script) {
  const hz = 16000,
    frameAt = (s) => Math.round(s * hz),
    length = frameAt(source.duration);
  const initial = () => ({
    lines: script.map((text, i) => ({
      text,
      ref: text,
      speaker: i % 2,
      a: frameAt(source.starts[i]),
      b: frameAt(source.ends[i]),
    })),
    cuts: [],
    mutes: [],
  });
  let state = initial(),
    cache = null;
  const history = [];
  function wave() {
    return source.bytes;
  }
  function offset(point) {
    return point - state.cuts.reduce((sum, [a, b]) => sum + Math.max(0, Math.min(point, b) - a), 0);
  }
  function renderWave() {
    if (!state.cuts.length && !state.mutes.length) return source.url;
    const pcm = wave().slice();
    for (const [a, b] of state.mutes) pcm.fill(0, 44 + a * 2, 44 + b * 2);
    const out = new Uint8Array(44 + offset(length) * 2);
    out.set(pcm.subarray(0, 44));
    let from = 0,
      to = 44;
    for (const [a, b] of [...state.cuts, [length, length]]) {
      out.set(pcm.subarray(44 + from * 2, 44 + a * 2), to);
      to += (a - from) * 2;
      from = b;
    }
    const header = new DataView(out.buffer);
    header.setUint32(4, out.length - 8, true);
    header.setUint32(40, out.length - 44, true);
    const parts = [];
    for (let i = 0; i < out.length; i += 24576)
      parts.push(String.fromCharCode(...out.subarray(i, i + 24576)));
    return 'data:audio/wav;base64,' + btoa(parts.join(''));
  }
  function view() {
    if (!cache)
      cache = {
        url: renderWave(),
        duration: offset(length) / hz,
        starts: state.lines.map((s) => offset(s.a) / hz),
        ends: state.lines.map((s) => offset(s.b) / hz),
        lines: state.lines.map((s) => ({
          ...s,
          muted: state.mutes.some(([a, b]) => s.a >= a && s.b <= b),
        })),
      };
    return cache;
  }
  function joinRanges(ranges, a, b) {
    const result = [];
    for (const [l, r] of [...ranges, [a, b]].sort((x, y) => x[0] - y[0])) {
      const tail = result.at(-1);
      if (tail && l <= tail[1]) tail[1] = Math.max(tail[1], r);
      else result.push([l, r]);
    }
    return result;
  }
  function canJoin(i) {
    const a = state.lines[i],
      b = state.lines[i + 1];
    return !!(
      a &&
      b &&
      a.speaker === b.speaker &&
      // Each bubble has one mute indicator. Never hide a partial mute.
      !state.mutes.some(([x, y]) => x < b.b && y > a.a && (x > a.a || y < b.b)) &&
      !state.cuts.some(([x, y]) => x >= a.b && y <= b.a)
    );
  }
  function joined(i, key = 'text') {
    const x = state.lines[i],
      y = state.lines[i + 1];
    return x[key] + (x.b === y.a && y.continues ? '' : ' ') + y[key];
  }
  function splitTime(s, fraction) {
    // Word timings are approximate. Prefer a quiet point near the caret.
    const samples = new Int16Array(wave().buffer, 44);
    const aim = Math.round(s.a + fraction * (s.b - s.a)),
      radius = Math.min(4800, Math.floor((s.b - s.a) * 0.14));
    const lo = Math.max(s.a + 2400, aim - radius),
      hi = Math.min(s.b - 2400, aim + radius);
    if (lo > hi) return null;
    let best = Infinity,
      point = lo;
    for (let p = lo; p <= hi; p += 80) {
      let power = 0;
      for (let k = p - 240; k < p + 240; k += 4) power += Math.abs(samples[k]);
      const score = power / 120 + Math.abs(p - aim) * 0.045;
      if (score < best) {
        point = p;
        best = score;
      }
    }
    return point;
  }
  function apply(op, i, value) {
    const lines = state.lines.slice(),
      s = lines[i];
    if (!s) return false;
    let { cuts, mutes } = state;
    switch (op) {
      case 'edit':
      case 'restore': {
        const text = op === 'edit' ? value.trim() : s.ref;
        if (!text || text === s.text) return false;
        lines[i] = { ...s, text };
        break;
      }
      case 'swap':
        lines[i] = { ...s, speaker: 1 - s.speaker };
        break;
      case 'mergePrev':
      case 'mergeNext': {
        const j = op === 'mergePrev' ? i - 1 : i;
        if (!canJoin(j)) return false;
        const x = lines[j],
          y = lines[j + 1];
        lines.splice(j, 2, { ...x, b: y.b, text: joined(j), ref: joined(j, 'ref') });
        break;
      }
      case 'split': {
        const { text, at } = value,
          left = text.slice(0, at).trim(),
          right = text.slice(at).trim();
        if (!left || !right || /[\uD800-\uDBFF]$/.test(left)) return false;
        const f = left.length / (left.length + right.length),
          mid = splitTime(s, f);
        if (!mid) return false;
        let r1 = left,
          r2 = right;
        if (text === s.ref) {
          r1 = s.ref.slice(0, at).trim();
          r2 = s.ref.slice(at).trim();
        } else {
          const parts = s.ref.split(/\s+/);
          if (parts.length > 1) {
            const n = Math.max(1, Math.min(parts.length - 1, Math.round(parts.length * f)));
            r1 = parts.slice(0, n).join(' ');
            r2 = parts.slice(n).join(' ');
          }
        }
        const continues = !/\s/.test(text.slice(at - 1, at + 1));
        lines.splice(
          i,
          1,
          { ...s, b: mid, text: left, ref: r1 },
          { ...s, a: mid, text: right, ref: r2, continues },
        );
        break;
      }
      case 'mute':
        if (view().lines[i].muted) {
          mutes = mutes.flatMap(([a, b]) =>
            [
              [a, Math.min(s.a, b)],
              [Math.max(s.b, a), b],
            ].filter(([x, y]) => y > x),
          );
        } else mutes = joinRanges(mutes, s.a, s.b);
        break;
      case 'remove':
        if (lines.length === 1) return false;
        cuts = joinRanges(cuts, s.a, s.b);
        lines.splice(i, 1);
        break;
      case 'before':
        if (i === 0) return false;
        cuts = joinRanges(cuts, 0, s.a);
        lines.splice(0, i);
        break;
      case 'after':
        if (i === lines.length - 1) return false;
        cuts = joinRanges(cuts, s.b, length);
        lines.splice(i + 1);
        break;
      default:
        return false;
    }
    history.push({ state, i });
    if (history.length > 40) history.shift();
    state = { lines, cuts, mutes };
    cache = null;
    return true;
  }
  return {
    view,
    apply,
    canJoin,
    joined,
    get canUndo() {
      return !!history.length;
    },
    undo() {
      const last = history.pop();
      if (!last) return -1;
      state = last.state;
      cache = null;
      return last.i;
    },
    reset() {
      history.length = 0;
      state = initial();
      cache = null;
    },
  };
}
