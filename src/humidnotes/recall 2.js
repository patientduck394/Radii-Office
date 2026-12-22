// Humidnotes copy of Phosphor's Recall Keydown (Ctrl+J): a search box for every Keydown style and its syntax. Type a bit of syntax (#R#, ++, @neon...) or a name (rim chip, wavy,
// jelly) and the matching styles show up drawn as they will look. Enter (or a click) puts the style into the message box, Copy keeps just the syntax.
(() => {
  'use strict';
  const RECENT = 'humidnotes_recall_recent_v1';
  // quick things to drop in (the same list Writeout has under Ctrl+J > Snippets)
  const SNIPPETS = (() => {
      const D = () => new Date();
      const pad = (n) => String(n).padStart(2, '0');
      const out = [];
      const add = (cat, name, syn, extra) => out.push(Object.assign({ cat, name, syn }, extra || {}));
      // dates and times are worked out when you insert them
      const dyn = (cat, name, fn) => add(cat, name, fn(), { dyn: fn });
      dyn('Dates and time', "Today's date", () => D().toLocaleDateString(undefined, { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }));
      dyn('Dates and time', 'Short date', () => D().toLocaleDateString());
      dyn('Dates and time', 'Date as 2026-12-31', () => D().getFullYear() + '-' + pad(D().getMonth() + 1) + '-' + pad(D().getDate()));
      dyn('Dates and time', 'Time now', () => D().toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' }));
      dyn('Dates and time', 'Date and time', () => D().toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' }));
      dyn('Dates and time', 'Weekday', () => D().toLocaleDateString(undefined, { weekday: 'long' }));
      dyn('Dates and time', 'Month and year', () => D().toLocaleDateString(undefined, { month: 'long', year: 'numeric' }));
      dyn('Dates and time', 'Tomorrow', () => new Date(Date.now() + 864e5).toLocaleDateString(undefined, { weekday: 'long', month: 'short', day: 'numeric' }));
      dyn('Dates and time', 'Next week', () => new Date(Date.now() + 7 * 864e5).toLocaleDateString(undefined, { weekday: 'long', month: 'short', day: 'numeric' }));
      // little labels written as chips
      [['TODO', 'O'], ['NOTE', 'B'], ['IDEA', 'Y'], ['WARNING', 'R'], ['DONE', 'G'], ['IMPORTANT', 'PR'], ['FIXME', 'R'], ['DRAFT', 'SL'], ['NEW', 'C'], ['BETA', 'PK'], ['FYI', 'T'], ['REVIEW', 'GL'], ['BLOCKED', 'R'], ['IN PROGRESS', 'O'], ['LATER', 'FG']].forEach(([w, c]) => add('Labels', w + ' label', '#' + c + '#' + w + '#'));
      // starters
      add('Templates', 'Action item', '- [ ] Name: what needs doing (due Friday)', { ph: 'what needs doing' });
      add('Templates', 'Meeting line', '**Meeting:** Title · Date · Who is there', { ph: 'Title' });
      add('Templates', 'Pros and cons', '**Pros:** this is good · **Cons:** this is not', { ph: 'this is good' });
      add('Templates', 'Decision', '**Decision:** what we chose, because why', { ph: 'what we chose' });
      add('Templates', 'Question and answer', '**Q:** the question · **A:** the answer', { ph: 'the question' });
      add('Templates', 'Quote with author', '> "A quote goes here" — Author', { ph: 'A quote goes here' });
      add('Templates', 'Link', '[link words](https://example.com)', { ph: 'link words' });
      add('Templates', 'Picture', '![what the picture shows](https://example.com/picture.png)', { ph: 'what the picture shows' });
      add('Templates', 'Email link', '[Write to me](mailto:name@example.com)', { ph: 'Write to me' });
      add('Templates', 'Signature', '— Your name', { ph: 'Your name' });
      add('Templates', 'Rating with stars', '★★★★☆ four out of five');
      add('Templates', 'Progress bar', '▰▰▰▰▱▱ 66%');
      add('Templates', 'Lorem ipsum', 'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.');
      add('Templates', 'Placeholder name', 'Alex Morgan');
      add('Templates', 'Zero width break', '​');
      // symbols
      const sym = (cat, list) => list.split(' ').forEach((s) => add(cat, s + ' symbol', s));
      sym('Arrows', '→ ← ↑ ↓ ↔ ⇒ ⇐ ⇔ ➜ ↩ ↪ ⟶ ⟵ ↗ ↘');
      sym('Symbols', '✓ ✔ ✗ ✘ ★ ☆ ♥ ♡ • ◦ … — – © ® ™ § ¶ † ‡ № ✦ ✧ ❖ ☀ ☾ ☁ ✿');
      sym('Math', '± × ÷ ≈ ≠ ≤ ≥ ∞ π √ ∑ ∆ µ ° ² ³ ½ ¼ ¾ ‰ ∈ ∩ ∪ ⊂ ∀ ∃ ¬ ∴');
      sym('Money', '€ £ ¥ ¢ ₹ ₩ ₽ ฿ ₿ ¤');
      sym('Emoji', '😀 😂 🙂 😍 😎 🤔 😢 😡 👍 👎 👏 🙌 🎉 ❤️ 💔 ✅ ❌ ⚠️ 💡 🔥 ⭐ 🚀 📌 📎 📝 📅 🔒 🔑 ☕ 🍕 🎵 🌈');
      return out;
  })();
  const GROUPS = ['All', 'Core syntax', 'Styles', 'Chips', 'Aero chips', 'Rim chips', 'Gel styles', 'Mark chips', 'Highlights', 'Wobble and jelly', 'Dark chips', 'Effects', 'Style packs', 'Poolside', 'Unique', 'Snippets', 'Tags'];
  // the category tabs look at the style's category name; the others look at where the entry comes from
  const CATS = { 'Chips': /^(?!.*pack)(?!dark gel).*chip/i,   // (marketplace style packs have their own tab)
    'Aero chips': /aero/i, 'Rim chips': /^rim/i, 'Gel styles': /^gel|\bgel\b/i, 'Mark chips': /mark/i, 'Highlights': /highlight|marker|select|underline|strike|^gel box|bracket|accent|halo|spotlight/i, 'Wobble and jelly': /wobble|jelly/i, 'Dark chips': /^dark|^midnight/i, 'Effects': /effect|neon|glow/i, 'Style packs': /pack/i };
  const PAGE = 30;
  let index = null, loadingData = null, open = null;
  const lower = (s) => String(s).toLowerCase();
  const el = (tag, props, ...kids) => {
    const e = document.createElement(tag);
    for (const [k, v] of Object.entries(props || {})) {
      if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else if (k.startsWith('on')) e.addEventListener(k.slice(2), v); else if (v !== false && v != null) e.setAttribute(k, v);
    }
    kids.flat().forEach((c) => c != null && e.append(c));
    return e;
  };
  function loadData() {
    if (window.PHRECALL) return Promise.resolve(window.PHRECALL);
    if (loadingData) return loadingData;
    loadingData = new Promise((ok, no) => {
      const s = document.createElement('script');
      s.src = 'recall-data.js?v=' + (window.HN_RECALL_V || '1');
      s.onload = () => (window.PHRECALL ? ok(window.PHRECALL) : no(new Error('no data')));
      s.onerror = () => { loadingData = null; no(new Error('Could not load the style list!')); };
      document.head.append(s);
    });
    return loadingData;
  }
  function build(d) {
    if (index) return index;
    const out = [];
    const add = (src, name, cat, syn, extra) => out.push(Object.assign({ src, name, cat, syn, hay: lower(name + ' ' + cat + ' ' + syn) }, extra));
    d.st.forEach(([n, c, o, cl]) => add('Styles', n, d.cats[c], o + 'text' + cl, { open: o, close: cl }));
    d.sy.forEach(([n, syn, sample, ph]) => add('Core syntax', n, 'Core syntax', syn, { sample, ph }));
    if (!d.sy.some((x) => x[1] === '- [ ] text')) { add('Core syntax', 'Checkbox (to do)', 'Core syntax', '- [ ] text', { sample: '- [ ] Buy milk' }); add('Core syntax', 'Checkbox (done)', 'Core syntax', '- [x] text', { sample: '- [x] Buy milk' }); }
    d.ps.forEach(([n, c, syn]) => add('Poolside', n, d.cats[c], syn, {}));
    d.us.forEach(([n, c, syn]) => add('Unique', n, d.cats[c], syn, {}));
    d.dc.forEach(([n, c, syn, o, cl, ph, sample]) => add('Tags', n, d.cats[c], syn, { open: o, close: cl, ph, sample }));
    SNIPPETS.forEach((c) => out.push({ src: 'Snippets', name: c.name, cat: c.cat, syn: c.syn, hay: lower(c.name + ' ' + c.cat + ' snippet ' + c.syn), sample: c.syn.length > 80 ? c.syn.slice(0, 80) + '…' : c.syn, ph: c.ph || null, dyn: c.dyn || null }));
    index = out;
    return out;
  }
  const score = (e, q, ql, tokens) => {
    const syn = lower(e.syn), name = lower(e.name);
    let s = 0;
    if (e.open && e.open.startsWith(q)) s = 100 - Math.min(40, Math.abs(e.open.length - q.length) * 3);
    else if (e.syn.startsWith(q)) s = 95;
    else if (syn.startsWith(ql)) s = 85;
    if (name === ql) s = Math.max(s, 98);
    else if (name.startsWith(ql)) s = Math.max(s, 80);
    if (!s && tokens.every((t) => e.hay.indexOf(t) >= 0)) s = 40 + (name.indexOf(tokens[0]) === 0 ? 20 : 0) - (e.src === 'Poolside' || e.src === 'Unique' ? 5 : 0);
    return s;
  };
  const recent = () => { try { const a = JSON.parse(localStorage.getItem(RECENT) || '[]'); return Array.isArray(a) ? a : []; } catch (e) { return []; } };
  const remember = (syn) => { try { localStorage.setItem(RECENT, JSON.stringify([syn].concat(recent().filter((x) => x !== syn)).slice(0, 12))); } catch (e) {} };
  // what goes around the placeholder word: { pre, inner, post }; inner is null when the entry has no placeholder
  function parts(e, chosen) {
    if (e.dyn) return { pre: e.dyn(), inner: null, post: '' };
    if (e.src === 'Notebook') return { pre: e.full, inner: null, post: '' };
    if (e.ph && e.src === 'Snippets' && e.syn.indexOf(e.ph) >= 0) { const q = e.syn.indexOf(e.ph); return { pre: e.syn.slice(0, q), inner: chosen || e.ph, post: e.syn.slice(q + e.ph.length) }; }
    if (e.src === 'Snippets') return { pre: e.syn, inner: null, post: '' };
    if (e.ph && e.syn.indexOf(e.ph) >= 0) { const q = e.syn.indexOf(e.ph); return { pre: e.syn.slice(0, q), inner: chosen || e.ph, post: e.syn.slice(q + e.ph.length) }; }
    if (e.open != null && e.close != null) return { pre: e.open, inner: chosen || 'Text', post: e.close };
    const i = e.syn.indexOf('Text') >= 0 ? e.syn.indexOf('Text') : e.syn.indexOf('text');
    return i >= 0 ? { pre: e.syn.slice(0, i), inner: chosen || e.syn.substr(i, 4), post: e.syn.slice(i + 4) } : { pre: e.syn, inner: null, post: '' };
  }
  function insert(e, target) {
    const ta = target && target.isConnected ? target : document.getElementById('body');
    if (!ta) return false;
    const start = ta.selectionStart, end = ta.selectionEnd;
    const p = parts(e, ta.value.slice(start, end));
    const text = p.pre + (p.inner || '') + p.post;
    ta.focus();
    ta.setSelectionRange(start, end);
    let ok = false;
    try { ok = document.execCommand('insertText', false, text); } catch (x) { ok = false; }
    if (!ok) { ta.setRangeText(text, start, end, 'end'); ta.dispatchEvent(new Event('input', { bubbles: true })); }
    const a = start + p.pre.length;
    if (p.inner) ta.setSelectionRange(a, a + p.inner.length); else ta.setSelectionRange(start + text.length, start + text.length);
    return true;
  }
  const sampleOf = (e) => (e.sample != null ? e.sample : e.open != null && e.close != null ? e.open + 'Sample' + e.close : e.syn.replace(/Text|text/, 'Sample'));
  async function preview(box, e) {
    try {
      if (!window.HNKeydown) throw new Error('no engine');
      const out = await window.HNKeydown.render(sampleOf(e));
      if (!box.isConnected) return;
      box.textContent = '';
      box.append(out);
      try { window.HNKeydown.fix(out); } catch (x) { /* colors stay */ }
    } catch (x) { box.textContent = sampleOf(e); }
  }

  const noteEntries = () => [];
  async function openRecall() {
    if (open) { open.input.focus(); open.input.select(); return; }
    const active = document.activeElement;
    const target = active && active.matches && active.matches('textarea') ? active : document.getElementById('body');
    if (!target) { if (window.HNToast) window.HNToast('Open a note in Source or Visual mode first!'); return; }
    const input = el('input', { type: 'text', placeholder: 'Search a style or its syntax: #R#, ++, @neon, wavy, jelly...', 'aria-label': 'Search Keydown styles', spellcheck: 'false', autocomplete: 'off' });
    const list = el('div', { class: 'rcl-list' }, el('div', { class: 'rcl-empty', text: 'Loading styles...' }));
    const tabs = el('div', { class: 'rcl-tabs' });
    const box = el('div', { class: 'rcl-box', role: 'dialog', 'aria-label': 'Recall Keydown' },
      el('div', { class: 'rcl-top' }, input, window.HNOpenLib ? el('button', { type: 'button', class: 'rcl-lib', title: 'Ask Lib, the helper bear', 'aria-label': 'Ask Lib', onclick: () => { close(); try { window.HNOpenLib(); } catch (x) { /* Lib is not loaded */ } } }, 'Lib') : null, el('span', { class: 'rcl-esc', text: 'Esc' })), tabs, list,
      el('div', { class: 'rcl-foot', text: 'Enter adds it to your note, ↑ ↓ to move, Esc to close' }));
    const bg = el('div', { class: 'rcl modal-bg' }, box);
    document.body.append(bg);
    let group = 'All', shown = PAGE, sel = 0, results = [];
    const close = () => { bg.remove(); document.removeEventListener('keydown', onKey, true); open = null; if (target && target.isConnected) target.focus(); };
    open = { input };
    const pick = (e, copyOnly) => {
      remember(e.syn);
      if (copyOnly) { navigator.clipboard.writeText(e.dyn ? e.dyn() : e.full || e.syn).then(() => window.PH && window.PH.toast ? 0 : 0).catch(() => {}); const b = bg.querySelector('.rcl-item.sel .rcl-copy'); if (b) b.textContent = 'Copied!'; return; }
      close();
      insert(e, target);
    };
    function draw() {
      const all = (index || []).concat(noteEntries());
      const q = input.value.trim(), ql = lower(q), tokens = ql.split(/\s+/).filter(Boolean);
      const inGroup = (e) => group === 'All' || (CATS[group] ? CATS[group].test(e.cat || '') : e.src === group);
      if (!q) {
        const rec = recent();
        const byRec = rec.map((s) => all.find((e) => e.syn === s)).filter(Boolean).filter(inGroup);
        const core = all.filter((e) => e.src === 'Core syntax' && inGroup(e) && !byRec.includes(e));
        results = group === 'All' || group === 'Core syntax' ? byRec.concat(core) : all.filter(inGroup).slice(0, 400);
      } else {
        results = all.filter(inGroup).map((e) => [e, score(e, q, ql, tokens)]).filter((x) => x[1] > 0).sort((a, b) => b[1] - a[1]).map((x) => x[0]);
      }
      if (sel >= results.length) sel = 0;
      list.textContent = '';
      if (!results.length) { list.append(el('div', { class: 'rcl-empty', text: q ? 'Nothing matches that. Try a color or a style name!' : 'Nothing here yet!' })); return; }
      if (!q) list.append(el('div', { class: 'rcl-head', text: group === 'All' && recent().length ? 'Recent and core syntax' : 'Core syntax' }));
      results.slice(0, shown).forEach((e, i) => {
        const pv = el('div', { class: 'rcl-prev' });
        const row = el('div', { class: 'rcl-item' + (i === sel ? ' sel' : ''), onclick: () => pick(e) },
          pv,
          el('div', { class: 'rcl-info' }, el('div', { class: 'rcl-name', text: e.name }), el('div', { class: 'rcl-cat', text: e.cat }), el('code', { class: 'rcl-syn', text: e.syn })),
          el('div', { class: 'rcl-acts' },
            el('button', { class: 'btn sm primary rcl-add', type: 'button', text: 'Add', onclick: (ev) => { ev.stopPropagation(); pick(e); } }),
            el('button', { class: 'btn sm rcl-copy', type: 'button', text: 'Copy', onclick: (ev) => { ev.stopPropagation(); sel = i; navigator.clipboard.writeText(e.dyn ? e.dyn() : e.full || e.syn).catch(() => {}); remember(e.syn); ev.currentTarget.textContent = 'Copied!'; } })));
        list.append(row);
        preview(pv, e);
      });
      if (results.length > shown) list.append(el('div', { class: 'rcl-more' }, el('button', { class: 'btn sm', type: 'button', text: 'Show ' + Math.min(PAGE, results.length - shown) + ' more (' + (results.length - shown) + ' left)', onclick: () => { shown += PAGE; draw(); } })));
    }
    function drawTabs() {
      tabs.textContent = '';
      GROUPS.forEach((g) => tabs.append(el('button', { class: 'rcl-tab' + (g === group ? ' on' : ''), type: 'button', text: g, onclick: () => { group = g; shown = PAGE; sel = 0; drawTabs(); draw(); input.focus(); } })));
    }
    function move(d) {
      const rows = [...list.querySelectorAll('.rcl-item')];
      if (!rows.length) return;
      sel = Math.max(0, Math.min(rows.length - 1, sel + d));
      rows.forEach((r, i) => r.classList.toggle('sel', i === sel));
      rows[sel].scrollIntoView({ block: 'nearest' });
    }
    function onKey(ev) {
      if (ev.key === 'Escape') { ev.preventDefault(); ev.stopPropagation(); close(); }
      else if (ev.key === 'ArrowDown') { ev.preventDefault(); move(1); }
      else if (ev.key === 'ArrowUp') { ev.preventDefault(); move(-1); }
      else if (ev.key === 'Enter' && ev.target === input) { ev.preventDefault(); const e = results[sel]; if (e) pick(e); }
    }
    document.addEventListener('keydown', onKey, true);
    bg.addEventListener('mousedown', (ev) => { if (ev.target === bg) close(); });
    input.addEventListener('input', () => { shown = PAGE; sel = 0; draw(); });
    drawTabs();
    input.focus();
    try { build(await loadData()); } catch (e) { list.textContent = ''; list.append(el('div', { class: 'rcl-empty', text: e.message })); return; }
    if (open) draw();
  }

  document.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && !e.shiftKey && (lower(e.key) === 'j' || e.code === 'KeyJ')) {   // Ctrl+J (and Ctrl+Alt+J) open Recall; Ask Lib is a button inside it
      e.preventDefault();
      openRecall();
    }
  }, true);
  window.HNRecall = { open: openRecall };
})();
