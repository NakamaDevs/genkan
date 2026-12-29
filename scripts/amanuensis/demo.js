// Start only on the bilingual Amanuensis page. The guide and plain
// transcript are also available without scripts or a working audio request.
document.addEventListener('DOMContentLoaded', () => {
  const root = document.getElementById('amanu');
  if (!root) return;
  const $ = (s) => root.querySelector(s),
    all = (s) => [...root.querySelectorAll(s)];
  const lang = document.documentElement.lang === 'es' ? 'es' : 'en';
  const t = (es, en) => (lang === 'es' ? es : en);
  const shots = ['record', 'result', 'interviews', 'quick'];
  const cover = $('#cover img');
  all('.dismiss').forEach((b) => (b.onclick = () => b.closest('dialog').close()));
  all('dialog').forEach((d) =>
    d.addEventListener('click', (e) => {
      if (
        e.target === d &&
        (e.clientX < d.getBoundingClientRect().left ||
          e.clientX > d.getBoundingClientRect().right ||
          e.clientY < d.getBoundingClientRect().top ||
          e.clientY > d.getBoundingClientRect().bottom)
      )
        d.close();
    }),
  );
  function showShot(i) {
    all('.feature').forEach((b, j) => b.setAttribute('aria-pressed', String(i === j)));
    const title = all('.feature strong')[i].textContent;
    $('#shotimg').alt = title;
    $('#shotimg').src = '/projects/amanuensis/' + shots[i] + '.png';
  }
  all('.feature').forEach(
    (b, i) =>
      (b.onclick = () => {
        showShot(i);
        if (innerWidth <= 830) $('#shot').scrollIntoView({ block: 'nearest' });
      }),
  );
  function zoom(img, title) {
    $('#large strong').textContent = title;
    $('#large img').src = img.src;
    $('#large img').alt = img.alt;
    $('#large').showModal();
  }
  $('#shot').onclick = () => zoom($('#shotimg'), $('#shotimg').alt);
  $('#cover').onclick = () =>
    zoom(cover, t('Amanuensis · Tema Estudio', 'Amanuensis · Estudio theme'));

  const sample = $('#sample');
  const fallback = $('#fallback');
  async function load() {
    try {
      const url = sample.dataset.audio;
      const response = await fetch(url, { credentials: 'omit' });
      if (!response.ok) throw Error('Audio unavailable');
      const bytes = new Uint8Array(await response.arrayBuffer());
      const cues = all('#sample-lines li');
      const starts = cues.map((e) => Number(e.dataset.start)),
        ends = cues.map((e) => Number(e.dataset.end));
      // Both sample recordings are PCM at 16 kHz with a 44-byte header.
      const duration = (bytes.length - 44) / 32000;
      if (!ends.length || ends.at(-1) !== duration) throw Error('Unexpected audio length');
      const lines = cues.map((e) => e.textContent.trim());
      const source = { bytes, starts, ends, duration, url };
      const pcm = new Int16Array(bytes.buffer, 44);
      const levels = Array.from({ length: 90 }, (_, i) => {
        const a = Math.floor((i * pcm.length) / 90),
          b = Math.floor(((i + 1) * pcm.length) / 90);
        let sum = 0;
        for (let j = a; j < b; j++) sum += pcm[j] * pcm[j];
        return Math.sqrt(sum / (b - a));
      });
      const max = Math.max(1, ...levels);
      source.bars = levels.map((n) => Math.round(3 + 27 * Math.pow(n / max, 0.67)));
      startDemo(source, lines);
      fallback.querySelector('audio').pause();
      sample.hidden = false;
      fallback.hidden = true;
    } catch {
      fallback.querySelector('p').textContent = t(
        'No se pudo abrir la demo. Puedes leer la entrevista.',
        'The demo could not load. You can still read the interview.',
      );
    }
  }
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver(
      (entries) => {
        if (!entries.some((e) => e.isIntersecting)) return;
        observer.disconnect();
        load();
      },
      { rootMargin: '400px' },
    );
    observer.observe($('#demo'));
  } else load();

  function startDemo(source, lines) {
    const icons = Object.fromEntries(
      [
        'copy',
        'wand',
        'swap',
        'pen',
        'up',
        'down',
        'bin',
        'before',
        'after',
        'scissors',
        'muted',
        'speaker',
        'check',
        'play',
        'pause',
      ].map((name) => [
        name,
        '<svg class="ico" aria-hidden="true" viewBox="0 0 24 24"><use href="/projects/amanuensis/icons.svg#' +
          name +
          '"></use></svg>',
      ]),
    );
    let selected = -1,
      playing = -1,
      editing = -1,
      phase = 'idle',
      timerId,
      frame,
      trimming = false,
      stopAt = null;
    const audio = $('#record'),
      range = $('#position'),
      turns = $('#turns'),
      editor = $('#correction'),
      field = $('#edit');

    const pad = (v) => String(v).padStart(2, '0');
    const time = (n) => pad(Math.floor(n / 60)) + ':' + pad(Math.floor(n % 60));
    const fmt = (s) => {
      const n = Math.round(1000 * s);
      return (
        pad(Math.floor(n / 3600000)) +
        ':' +
        time((n % 3600000) / 1000) +
        ',' +
        String(n % 1000).padStart(3, '0')
      );
    };
    const timeline = makeTimeline(source, lines);
    const mix = () => timeline.view();
    const speaker = (v) =>
      v === 0 ? t('Entrevistador', 'Interviewer') : t('Candidata', 'Candidate');

    const reduced = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    function notice(msg = '') {
      $('#notice').textContent = msg;
      $('#notice').hidden = !msg;
    }
    function reveal(b) {
      if (!b) return;
      const root = turns.getBoundingClientRect(),
        box = b.getBoundingClientRect();
      if (box.height > root.height || box.top < root.top + 3)
        turns.scrollTop += box.top - root.top - 6;
      else if (box.bottom > root.bottom - 3) turns.scrollTop += box.bottom - root.bottom + 6;
    }
    function phaseTo(value) {
      phase = value;
      $('#sample').dataset.state = phase;
      const ready = phase === 'ready',
        waiting = phase === 'idle';
      $('#empty').hidden = !waiting;
      turns.hidden = waiting;
      $('#start').hidden = !waiting;
      $('#reset').hidden = waiting;
      $('#again').hidden = !ready;
      $('#undo').hidden = !ready || !timeline.canUndo;
      $('#trim').hidden = !ready;
      $('#trim-note').hidden = !trimming;
      $('#trim').setAttribute('aria-pressed', String(trimming));
      $('#sample').classList.toggle('trimming', trimming);
      $('#trim').innerHTML =
        (trimming ? icons.check : icons.scissors) +
        '<span>' +
        (trimming
          ? t('Terminar edición de audio', 'Finish editing audio')
          : t('Recortar audio', 'Trim audio')) +
        '</span>';
      all('[data-file]').forEach((b) => (b.hidden = b.dataset.file !== 'wav' && !ready));
      const n = mix().lines.length;
      $('#state').textContent = waiting
        ? t('Ejemplo', 'Sample')
        : ready
          ? n + (n === 1 ? t(' intervención', ' turn') : t(' intervenciones', ' turns'))
          : t('Transcribiendo…', 'Transcribing…');
    }
    const bubble = (i) => all('.turn')[i];
    function actionBar(parent, id, icon, caption, i, full = false, disabled = false) {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.dataset.action = id;
      btn.title = caption;
      btn.disabled = disabled;
      btn.setAttribute('aria-label', caption);
      btn.innerHTML = icons[icon];
      if (full) btn.append(document.createTextNode(caption));
      btn.onclick = (e) => {
        e.stopPropagation();
        runAction(id, i);
      };
      parent.appendChild(btn);
    }
    function showTools(b, i) {
      const s = mix().lines[i],
        picked = selected === i,
        edit = editing === i;
      b.classList.toggle('picked', picked);
      b.classList.toggle('editing', edit);
      const tools = b.querySelector('.actions'),
        cuts = b.querySelector('.cuts'),
        words = b.querySelector('.words');
      words.setAttribute('aria-expanded', String(picked));
      words.hidden = edit;
      tools.hidden = !picked || edit;
      cuts.hidden = !trimming || edit;
      if (picked && !edit && !tools.childElementCount) {
        const add = (id, icon, title) => actionBar(tools, id, icon, title, i);
        add('copy', 'copy', t('Copiar texto', 'Copy text'));
        add('restore', 'wand', t('Retranscribir este fragmento', 'Transcribe this part again'));
        add('swap', 'swap', t('Cambiar a ', 'Change to ') + speaker(1 - s.speaker));
        add('edit', 'pen', t('Corregir texto', 'Edit text'));
        if (timeline.canJoin(i - 1))
          add('mergePrev', 'up', t('Unir con el segmento anterior', 'Merge with previous turn'));
        if (timeline.canJoin(i))
          add('mergeNext', 'down', t('Unir con el segmento siguiente', 'Merge with next turn'));
      }
      if (trimming && !edit && !cuts.childElementCount) {
        const add = (id, icon, title, disabled = false) =>
          actionBar(cuts, id, icon, title, i, true, disabled);
        const voice = speaker(s.speaker).toLowerCase();
        add(
          'mute',
          s.muted ? 'speaker' : 'muted',
          s.muted ? t('Restaurar audio', 'Unmute') : t('Silenciar ', 'Mute ') + voice,
        );
        add('remove', 'bin', t('Eliminar intervención', 'Remove turn'), mix().lines.length === 1);
        add('before', 'before', t('Recortar antes', 'Trim before'), i === 0);
        add('after', 'after', t('Recortar después', 'Trim after'), i === mix().lines.length - 1);
      }
    }
    function selectTurn(i) {
      if (editing !== -1 && editing !== i) closeEditor();
      const last = selected;
      selected = i;
      if (last !== i && last >= 0 && bubble(last)) showTools(bubble(last), last);
      const b = bubble(i);
      if (b) {
        showTools(b, i);
        reveal(b);
      }
    }
    function playLine(i) {
      if (phase !== 'ready' || editing === i) return;
      selectTurn(i);
      notice();
      stopAt = mix().ends[i];
      seek(mix().starts[i]);
      if (audio.paused) listen();
    }
    function makeTurn(s, i) {
      const b = document.createElement('div');
      b.className = 'turn ' + (s.speaker === 0 ? 'ask' : 'reply') + (s.muted ? ' silent' : '');
      const stamp = time(mix().starts[i]),
        name = speaker(s.speaker);
      b.innerHTML =
        '<div class="turn-top"><small>' +
        name +
        '<time>' +
        stamp +
        '</time>' +
        (s.muted ? icons.muted : '') +
        '</small><div class="actions" hidden></div></div><button class="words"></button><div class="cuts" hidden></div>';
      const words = b.querySelector('.words');
      words.textContent = s.text;
      words.setAttribute(
        'aria-label',
        name + ' ' + stamp + '. ' + s.text + (s.muted ? t(' (silenciado)', ' (muted)') : ''),
      );
      words.title = t(
        'Pulsa para escuchar y ver las herramientas. Doble clic o F2 para editar.',
        'Click to listen and show tools. Double-click or press F2 to edit.',
      );
      words.setAttribute('aria-keyshortcuts', 'F2 Shift+Enter');
      words.disabled = phase !== 'ready';
      b.onclick = (e) => {
        if (e.target.closest('.actions,.cuts,#correction')) return;
        playLine(i);
      };
      b.ondblclick = (e) => {
        if (!e.target.closest('.actions,.cuts,#correction')) openEdit(i);
      };
      words.onkeydown = (e) => {
        if (e.key === 'F2' || (e.key === 'Enter' && e.shiftKey)) {
          e.preventDefault();
          openEdit(i);
        }
        if (e.key === 'ArrowDown' && selected === i) {
          e.preventDefault();
          b.querySelector('.actions button')?.focus();
        }
      };
      let since = -999;
      words.onpointerup = (e) => {
        if (e.pointerType !== 'touch') return;
        const n = performance.now();
        if (n - since < 390) {
          e.preventDefault();
          openEdit(i);
          since = -999;
        } else since = n;
      };
      turns.appendChild(b);
      showTools(b, i);
    }
    function closeEditor() {
      if (editing < 0) return;
      const i = editing;
      editing = -1;
      editor.hidden = true;
      $('#editor-home').appendChild(editor);
      if (bubble(i)) showTools(bubble(i), i);
    }
    function draw(i) {
      closeEditor();
      const scroll = turns.scrollTop;
      turns.replaceChildren();
      playing = -1;
      selected = i;
      phaseTo('ready');
      mix().lines.forEach(makeTurn);
      turns.scrollTop = scroll;
      if (i >= 0) {
        reveal(bubble(i));
        bubble(i).querySelector('.words').focus({ preventScroll: true });
      }
    }
    function updateAudio(at) {
      const m = mix();
      stopAt = null;
      audio.pause();
      if (audio.getAttribute('src') !== m.url) audio.src = m.url;
      range.max = m.duration;
      $('#end').textContent = time(m.duration);
      $('#length').textContent = '00:' + time(m.duration);
      seek(at);
      controls();
    }
    function commit(op, i, value) {
      const changed = timeline.apply(op, i, value);
      if (!changed) return false;
      const j =
        op === 'before' ? 0 : op === 'mergePrev' ? i - 1 : Math.min(i, mix().lines.length - 1);
      updateAudio(mix().starts[j]);
      draw(j);
      const messages = {
        mute: mix().lines[j].muted
          ? t(
              'Intervención silenciada. El texto se conserva.',
              'Turn muted. The text stays in the transcript.',
            )
          : t('Audio restaurado.', 'Audio restored.'),
        swap: t('Participante actualizado.', 'Speaker changed.'),
        split: t(
          'Intervención dividida. El tiempo del corte es aproximado.',
          'Turn split. The split time is approximate.',
        ),
        edit: t('Texto corregido.', 'Text updated.'),
        restore: t(
          'Texto actualizado con el ejemplo preparado.',
          'Updated using the prepared transcript.',
        ),
        mergePrev: t('Intervenciones unidas.', 'Turns merged.'),
        mergeNext: t('Intervenciones unidas.', 'Turns merged.'),
      };
      notice(
        messages[op] ||
          t(
            'Recorte aplicado. La duración y los subtítulos se ajustaron al nuevo audio.',
            'Trim applied. Duration and subtitles now match the edited audio.',
          ),
      );
      return true;
    }
    $('#undo').onclick = () => {
      const i = timeline.undo();
      if (i < 0) return;
      updateAudio(mix().starts[i]);
      draw(i);
      notice(t('Se deshizo el último cambio.', 'Last change undone.'));
    };
    $('#trim').onclick = () => {
      if (phase !== 'ready') return;
      audio.pause();
      stopAt = null;
      trimming = !trimming;
      const index = selected >= 0 ? selected : playing;
      draw(index);
      notice();
      if (index < 0) turns.scrollTop = 0;
    };
    const samples = {
      es: [
        ['citas', 'cintas'],
        ['horario', 'armario'],
        ['cuenta', 'cuentas'],
        ['pregunta', 'propuesta'],
        ['hicieron', 'dijeron'],
        ['nombre', 'hombre'],
        ['cambio', 'campo'],
        ['minutos', 'mineros'],
      ],
      en: [
        ['appointments', 'apartments'],
        ['time slot', 'time stop'],
        ['find', 'fine'],
        ['question', 'suggestion'],
        ['change', 'charge'],
        ['name', 'game'],
        ['work', 'walk'],
        ['minutes', 'meetings'],
      ],
    };
    let demoMistake = null;
    function updateExample() {
      const guide = $('#edit-guide'),
        button = $('#example'),
        sample = demoMistake;
      if (!sample) {
        guide.hidden = true;
        button.hidden = true;
        return;
      }
      const { correct, wrong } = sample;
      const state =
        field.value === sample.incorrect
          ? 'fix'
          : field.value !== sample.original
            ? 'custom'
            : sample.tried
              ? 'done'
              : 'try';
      if (sample.state === state) return;
      sample.state = state;
      guide.hidden = state === 'custom';
      button.hidden = state === 'done' || guide.hidden;
      if (guide.hidden) return;
      const context = $('#example-context'),
        step = $('#example-step');
      if (state === 'try') {
        context.textContent = t(
          'En el audio se oye «' + correct + '». Imagina que Amanu entendió «' + wrong + '».',
          'You hear “' + correct + '”. Imagine Amanu heard “' + wrong + '” instead.',
        );
        step.textContent = t('Prueba a corregir esa palabra.', 'Try correcting that word.');
        button.textContent = t('Ver ejemplo', 'Try the example');
      } else if (state === 'fix') {
        context.textContent = t(
          'El texto dice «' + wrong + '» en lugar de «' + correct + '».',
          'The transcript says “' + wrong + '” instead of “' + correct + '”.',
        );
        step.textContent = t(
          'Corrige la palabra a mano o usa la sugerencia.',
          'Edit the word yourself or use the suggestion.',
        );
        button.textContent = t('Usar «' + correct + '»', 'Use “' + correct + '”');
      } else {
        context.textContent = t(
          'Cambiaste «' + wrong + '» por «' + correct + '».',
          'You changed “' + wrong + '” to “' + correct + '”.',
        );
        step.textContent = t(
          'Pulsa «Guardar» para terminar el ejemplo.',
          'Select “Save” to finish the example.',
        );
      }
    }
    function editControls() {
      const text = field.value,
        at = field.selectionStart;
      $('#save').disabled = !text.trim();
      $('#split').disabled =
        at !== field.selectionEnd || !text.slice(0, at).trim() || !text.slice(at).trim();
      updateExample();
    }
    function openEdit(i) {
      if (phase !== 'ready' || editing === i) return;
      audio.pause();
      stopAt = null;
      seek(mix().starts[i]);
      selectTurn(i);
      editing = i;
      const b = bubble(i),
        line = mix().lines[i];
      b.appendChild(editor);
      editor.hidden = false;
      showTools(b, i);
      field.value = line.text;
      demoMistake = null;
      // Only replace a whole word from the prepared sample.
      for (const [correct, wrong] of samples[lang]) {
        const at = line.text.search(new RegExp('\\b' + correct + '\\b'));
        if (at < 0 || !line.ref.includes(correct)) continue;
        demoMistake = {
          correct,
          wrong,
          at,
          original: line.text,
          incorrect: line.text.slice(0, at) + wrong + line.text.slice(at + correct.length),
          tried: false,
        };
        break;
      }
      $('#edit-hint').textContent = t(
        'Para dividir la frase, coloca el cursor entre dos palabras.',
        'To split the sentence, place the cursor between words.',
      );
      field.focus({ preventScroll: true });
      const pos = demoMistake?.at ?? line.text.length;
      field.setSelectionRange(pos, pos + (demoMistake?.correct.length ?? 0));
      editControls();
      reveal(b);
      notice();
    }
    $('#example').onclick = () => {
      if (!demoMistake || editing < 0) return;
      const { correct, wrong, at, original, incorrect } = demoMistake;
      const fix = field.value === incorrect;
      if (!fix && field.value !== original) return;
      demoMistake.tried = true;
      field.value = fix ? original : incorrect;
      field.focus({ preventScroll: true });
      field.setSelectionRange(at, at + (fix ? correct : wrong).length);
      editControls();
      reveal(bubble(editing));
    };
    field.oninput = field.onkeyup = field.onclick = field.onselect = editControls;
    field.onkeydown = (e) => {
      if (e.key === 'Escape') {
        e.preventDefault();
        $('#cancel-edit').click();
      }
      if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
        e.preventDefault();
        $('#save').click();
      }
    };
    $('#cancel-edit').onclick = () => {
      closeEditor();
      bubble(selected)?.querySelector('.words').focus({ preventScroll: true });
    };
    $('#save').onclick = () => {
      if (editing < 0 || !field.value.trim()) return;
      if (!commit('edit', editing, field.value)) {
        $('#cancel-edit').click();
        if (demoMistake?.state === 'done')
          notice(
            t(
              'Ejemplo completado. La palabra coincide con el audio.',
              'Example complete. The word matches the recording.',
            ),
          );
      }
    };
    $('#split').onclick = () => {
      if (editing < 0) return;
      if (!commit('split', editing, { text: field.value, at: field.selectionStart }))
        $('#edit-hint').textContent = t(
          'Elige otro punto. Cada parte necesita texto y tiempo de audio.',
          'Choose a different point. Both parts need text and audio.',
        );
    };
    function review(op, i) {
      const s = mix().lines[i],
        dialog = $('#review'),
        restore = op === 'restore',
        join = op.startsWith('merge');
      const start = op === 'mergePrev' ? i - 1 : i;
      const old = $('#previous'),
        proposed = $('#suggestion');
      proposed.hidden = false;
      $('#previous-text').textContent = s.text;
      $('#suggestion-label').textContent = restore
        ? t('Resultado de ejemplo', 'Sample result')
        : join
          ? t('Texto unido', 'Merged text')
          : t('Intervención seleccionada', 'Selected turn');
      $('#suggestion-text').textContent = join ? timeline.joined(start) : restore ? s.ref : s.text;
      const same = restore && s.text === s.ref;
      old.hidden = !restore || same;
      const cancel = $('#cancel-review');
      cancel.hidden = same;
      cancel.textContent = restore
        ? t('Conservar texto actual', 'Keep current text')
        : t('Cancelar', 'Cancel');
      const titles = {
        restore: t('Retranscribir este fragmento', 'Transcribe this part again'),
        before: t('Recortar antes', 'Trim before'),
        after: t('Recortar después', 'Trim after'),
        remove: t('Eliminar intervención', 'Remove turn'),
      };
      const notes = {
        restore: same
          ? t(
              'El texto ya coincide con la transcripción de ejemplo. Para comparar dos versiones, edita una palabra con el lápiz y guárdala.',
              'The text already matches the sample. To compare versions, use the pencil to change a word and save it.',
            )
          : t(
              'La demo compara tu edición con la transcripción preparada. Solo cambiará este fragmento.',
              'The demo compares your edit with the prepared transcript. Only this turn will change.',
            ),
        before: t(
          'Se eliminará todo lo anterior a esta intervención. Esta frase se conserva.',
          'Everything before this turn will be removed. This sentence stays.',
        ),
        after: t(
          'Se eliminará todo lo posterior a esta intervención. Esta frase se conserva.',
          'Everything after this turn will be removed. This sentence stays.',
        ),
        remove: t(
          'Se quitarán la frase y su audio. Puedes deshacer este cambio.',
          'This removes the text and its audio. You can undo it.',
        ),
      };
      $('#review-title').textContent = join ? t('Unir intervenciones', 'Merge turns') : titles[op];
      $('#review-help').textContent = join
        ? t(
            'Las dos frases quedarán en una sola burbuja.',
            'Both sentences will appear in one bubble.',
          )
        : notes[op];
      const ok = $('#accept');
      ok.textContent = same
        ? t('Entendido', 'Got it')
        : join
          ? t('Unir', 'Merge')
          : restore
            ? t('Usar nuevo resultado', 'Use new result')
            : op === 'remove'
              ? t('Eliminar', 'Remove')
              : t('Recortar', 'Trim');
      ok.onclick = () => {
        dialog.close();
        if (!same) commit(op, i);
      };
      dialog.showModal();
    }
    async function copyLine(i) {
      const text = mix().lines[i].text;
      try {
        await navigator.clipboard.writeText(text);
        notice(t('Texto copiado.', 'Text copied.'));
      } catch {
        const range = document.createRange();
        range.selectNodeContents(bubble(i).querySelector('.words'));
        const selection = window.getSelection();
        selection.removeAllRanges();
        selection.addRange(range);
        notice(
          t(
            'El navegador bloqueó la copia automática. Usa la opción Copiar sobre el texto seleccionado.',
            'Your browser blocked automatic copying. Copy the selected text manually.',
          ),
        );
      }
    }
    function runAction(op, i) {
      if (phase !== 'ready') return;
      selectTurn(i);
      if (op === 'copy') return copyLine(i);
      audio.pause();
      stopAt = null;
      if (op === 'edit') return openEdit(i);
      if (op === 'swap' || op === 'mute') return commit(op, i);
      review(op, i);
    }
    function reset(clear = false) {
      clearTimeout(timerId);
      audio.pause();
      closeEditor();
      if (clear) timeline.reset();
      selected = -1;
      playing = -1;
      trimming = false;
      turns.replaceChildren();
      turns.scrollTop = 0;
      phaseTo('idle');
      notice();
      updateAudio(0);
    }
    function transcribe() {
      if (phase === 'busy') return;
      reset();
      phaseTo('busy');
      $('#reset').focus({ preventScroll: true });
      const lines = mix().lines;
      const finish = () => {
        draw(-1);
        turns.scrollTop = 0;
        if (timeline.canUndo)
          notice(
            t(
              'Conservamos tus ediciones. «Reiniciar demo» restaura el ejemplo original.',
              'Your edits are still here. Reset the demo to restore the original.',
            ),
          );
        sync();
      };
      let count = 0;
      function next() {
        makeTurn(lines[count], count);
        count++;
        $('#state').textContent =
          t('Transcribiendo ', 'Transcribing ') + Math.round((100 * count) / lines.length) + ' %';
        turns.scrollTop = turns.scrollHeight;
        timerId = setTimeout(count === lines.length ? finish : next, 345);
      }
      if (reduced()) finish();
      else timerId = setTimeout(next, 300);
    }
    $('#start').onclick = transcribe;
    $('#again').onclick = transcribe;
    $('#reset').onclick = () => {
      reset(true);
      $('#start').focus({ preventScroll: true });
    };
    function sync() {
      const m = mix(),
        current = audio.currentTime || 0;
      if (stopAt !== null && current >= stopAt) {
        stopAt = null;
        audio.pause();
      }
      range.value = current;
      $('#now').textContent = time(current);
      range.setAttribute('aria-valuetext', time(current));
      const frac = Math.max(0, Math.min(1, current / m.duration));
      range.style.setProperty('--pos', 100 * frac + '%');
      $('#progress')?.setAttribute('width', 360 * frac);
      if (phase !== 'ready') return;
      const idx =
        audio.paused || audio.ended
          ? -1
          : m.starts.findIndex((v, i) => v <= current + 0.001 && current < m.ends[i]);
      if (idx === playing) return;
      playing = idx;
      all('.turn').forEach((b, i) => {
        b.classList.toggle('active', i === idx);
        if (i === idx) {
          b.setAttribute('aria-current', 'true');
          if (editing < 0) reveal(b);
        } else b.removeAttribute('aria-current');
      });
    }
    function label(id, s) {
      $(id).setAttribute('aria-label', s);
      $(id).title = s;
    }
    function controls() {
      const running = !audio.paused;
      $('#play').innerHTML = running ? icons.pause : icons.play;
      label('#play', running ? t('Pausar', 'Pause') : t('Reproducir', 'Play'));
      $('#volume').innerHTML = audio.muted ? icons.muted : icons.speaker;
      label('#volume', audio.muted ? t('Activar sonido', 'Unmute') : t('Silenciar', 'Mute'));
    }
    function seek(seconds) {
      audio.currentTime = Math.min(mix().duration, Math.max(0, seconds));
      sync();
    }
    function listen() {
      if (audio.ended) seek(0);
      audio.play().catch((err) => {
        if (err.name === 'AbortError') return;
        controls();
        notice(t('Pulsa reproducir para escuchar el ejemplo.', 'Press play to hear the sample.'));
      });
    }
    $('#play').onclick = () => {
      stopAt = null;
      if (audio.paused) listen();
      else audio.pause();
    };
    $('#back').onclick = () => {
      stopAt = null;
      seek(audio.currentTime - 10);
    };
    $('#next').onclick = () => {
      stopAt = null;
      seek(audio.currentTime + 10);
    };
    $('#volume').onclick = () => {
      audio.muted = !audio.muted;
      controls();
    };
    audio.onplay = () => {
      controls();
      const tick = () => {
        sync();
        if (!audio.paused) frame = requestAnimationFrame(tick);
      };
      cancelAnimationFrame(frame);
      tick();
    };
    audio.onpause = () => {
      cancelAnimationFrame(frame);
      sync();
      controls();
    };
    audio.onended = () => {
      sync();
      controls();
    };
    audio.onseeked = () => {
      sync();
      controls();
    };
    audio.ontimeupdate = sync;
    range.oninput = () => {
      stopAt = null;
      seek(Number(range.value));
    };
    all('[data-file]').forEach(
      (b) =>
        (b.onclick = () => {
          const ext = b.dataset.file,
            m = mix();
          if (ext !== 'wav' && phase !== 'ready') return;
          const content =
            m.lines
              .map(({ text: q, speaker: voice }, i) =>
                ext === 'srt'
                  ? i +
                    1 +
                    '\n' +
                    fmt(m.starts[i]) +
                    ' --> ' +
                    fmt(m.ends[i]) +
                    '\n' +
                    speaker(voice) +
                    ': ' +
                    q.replace(/\s*\n\s*/g, ' ')
                  : '[' + time(m.starts[i]) + '] ' + speaker(voice) + '\n' + q,
              )
              .join('\n\n') + '\n';
          const a = document.createElement('a');
          a.href =
            ext === 'wav' ? m.url : 'data:text/plain;charset=utf-8,' + encodeURIComponent(content);
          a.download = 'amanu-' + t('ejemplo', 'example') + '.' + ext;
          document.body.append(a);
          a.click();
          a.remove();
        }),
    );

    $('#position').setAttribute('aria-label', t('Posición del audio', 'Playback position'));
    label('#back', t('Retroceder 10 segundos', 'Go back 10 seconds'));
    label('#next', t('Avanzar 10 segundos', 'Skip ahead 10 seconds'));
    $('#trim').title = t(
      'Mostrar u ocultar las herramientas de audio',
      'Show or hide audio editing tools',
    );
    all('[data-file]').find((b) => b.dataset.file === 'wav').title = t(
      'Descargar el audio de ejemplo en WAV',
      'Download the sample recording as a WAV file',
    );
    label('#cover', t('Ampliar imagen de Amanuensis', 'Enlarge the Amanuensis preview'));

    const m = source;
    const rects = m.bars
      .map(
        (v, i) =>
          '<rect x="' +
          i * 4 +
          '" y="' +
          (34 - v) / 2 +
          '" width="2.7" height="' +
          v +
          '" rx="1.35"/>',
      )
      .join('');
    $('#wave').innerHTML =
      '<defs><clipPath id="clip"><rect id="progress" width="0" height="34"/></clipPath></defs><g fill="#51a9b8">' +
      rects +
      '</g><g fill="#91f7ff" clip-path="url(#clip)">' +
      rects +
      '</g>';

    reset();
  }
});
