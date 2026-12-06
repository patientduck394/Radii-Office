/* Audy: the studio (piano roll, tracks, sounds, mixer, keyboard, save and export). Sounds come from engine.js, which asks Suave. */
(function () {
  'use strict';
  const A = window.AudyEngine, $ = (s, r) => (r || document).querySelector(s), $$ = (s, r) => [...(r || document).querySelectorAll(s)];
  const ICONS = {
    undo: 'M9 14L4 9l5-5M4 9h10a6 6 0 010 12h-3', redo: 'M15 14l5-5-5-5M20 9H10a6 6 0 000 12h3', plus: 'M12 5v14M5 12h14', open: 'M3 7a2 2 0 012-2h4l2 2h8a2 2 0 012 2v8a2 2 0 01-2 2H5a2 2 0 01-2-2z',
    save: 'M5 3h11l4 4v13a1 1 0 01-1 1H5a1 1 0 01-1-1V4a1 1 0 011-1zM8 3v6h8M8 21v-7h8v7', export: 'M12 3v12M7 8l5-5 5 5M5 21h14', spark: 'M12 3l2 6 6 2-6 2-2 6-2-6-6-2 6-2z',
    pencil: 'M4 20l4-1L19 8l-3-3L5 16zM14 7l3 3', select: 'M4 4h4M10 4h4M16 4h4v4M20 10v4M20 16v4h-4M14 20h-4M8 20H4v-4M4 14v-4M4 8V4', eraser: 'M7 20h13M5 15l8-8 6 6-5 5H8zM9 11l6 6',
    lock: 'M6 11h12v9H6zM8 11V8a4 4 0 018 0v3', zoomin: 'M11 4a7 7 0 100 14 7 7 0 000-14zM21 21l-5-5M8 11h6M11 8v6', zoomout: 'M11 4a7 7 0 100 14 7 7 0 000-14zM21 21l-5-5M8 11h6',
    start: 'M6 5v14M18 5L9 12l9 7z', play: 'M7 4l13 8-13 8z', stop: 'M6 6h12v12H6z', rec: 'M12 7a5 5 0 100 10 5 5 0 000-10z', loop: 'M17 2l4 4-4 4M3 11V9a3 3 0 013-3h15M7 22l-4-4 4-4M21 13v2a3 3 0 01-3 3H3', metro: 'M8 21h8l-2-17h-4zM12 14l5-7',
    trash: 'M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13', copy: 'M9 9h11v11H9zM5 15V4h11', mic: 'M12 3a3 3 0 013 3v5a3 3 0 01-6 0V6a3 3 0 013-3zM6 11a6 6 0 0012 0M12 17v4', file: 'M6 3h9l4 4v14H6zM14 3v5h5',
  };
  $$('[data-i]').forEach((e) => { const p = ICONS[e.dataset.i]; if (p) e.innerHTML = '<svg viewBox="0 0 24 24"><path d="' + p + '"/></svg>'; });
  const svg = (n) => '<svg viewBox="0 0 24 24"><path d="' + ICONS[n] + '"/></svg>';
  const toast = (m) => { const t = $('#toast'); t.textContent = m; t.classList.add('on'); clearTimeout(toast.t); toast.t = setTimeout(() => t.classList.remove('on'), 2400); };
  const uid = () => Math.random().toString(36).slice(2, 9);
  const COLORS = ['#06b6d4', '#f97316', '#38bdf8', '#fb923c', '#0891b2', '#fdba74', '#22d3ee', '#ea580c'];
  const SCALES = { 'Chromatic (off)': null, Major: [0, 2, 4, 5, 7, 9, 11], Minor: [0, 2, 3, 5, 7, 8, 10], Dorian: [0, 2, 3, 5, 7, 9, 10], Phrygian: [0, 1, 3, 5, 7, 8, 10], Lydian: [0, 2, 4, 6, 7, 9, 11], Mixolydian: [0, 2, 4, 5, 7, 9, 10], 'Harmonic minor': [0, 2, 3, 5, 7, 8, 11], 'Major pentatonic': [0, 2, 4, 7, 9], 'Minor pentatonic': [0, 3, 5, 7, 10], Blues: [0, 3, 5, 6, 7, 10] };
  const BLACK = [1, 3, 6, 8, 10];

  // ---------- the song ----------
  const newTrack = (inst, n) => { const c = A.byId[inst] || A.byId.sine; return { id: uid(), name: c.name + (n > 1 ? ' ' + n : ''), inst, color: COLORS[(n + 7) % COLORS.length], vol: 0.8, pan: 0, mute: false, solo: false, fx: {}, notes: [], root: 60 }; };
  let proj = { name: 'Untitled song', bpm: 110, bars: 8, tracks: [] };
  let sel = null;           // the selected track id
  const S = { tool: 'draw', grid: 0.25, key: 0, scale: null, lock: false, chord: 0, vel: 0.8, lastLen: 0.5, ppb: 56, loop: true, metro: false, rec: false, notes: new Set(), rtab: 'sound', ltab: 'tracks', kbOct: 4 };
  let undoStack = [], redoStack = [], lastSnap = '';
  const snap = () => JSON.stringify(proj);
  function commit() { const s = snap(); if (s === lastSnap) return; undoStack.push(lastSnap); if (undoStack.length > 120) undoStack.shift(); redoStack = []; lastSnap = s; changed(); }
  function restore(s) { proj = JSON.parse(s); lastSnap = s; S.notes.clear(); if (!track()) sel = proj.tracks[0] ? proj.tracks[0].id : null; $('#title').value = proj.name; $('#bpm').value = proj.bpm; $('#bars').value = proj.bars; changed(true); }
  const undo = () => { if (!undoStack.length) return; redoStack.push(lastSnap); restore(undoStack.pop()); };
  const redo = () => { if (!redoStack.length) return; undoStack.push(lastSnap); restore(redoStack.pop()); };
  const track = (id) => proj.tracks.find((t) => t.id === (id || sel));
  const len = () => proj.bars * 4;
  let saveT = 0;
  function changed(rebuild) { A.updateTracks(proj.tracks); drawLeft(); drawRight(); dirty = true; clearTimeout(saveT); saveT = setTimeout(autosave, 700); $('#roll').classList.toggle('none', !proj.tracks.length); }

  // ---------- storage ----------
  const idb = (mode, fn) => new Promise((ok, no) => { const r = indexedDB.open('audy', 1); r.onupgradeneeded = () => r.result.createObjectStore('kv'); r.onerror = () => no(r.error); r.onsuccess = () => { const q = fn(r.result.transaction('kv', mode).objectStore('kv')); q.onsuccess = () => ok(q.result); q.onerror = () => no(q.error); }; });
  const assetsOut = () => { const o = {}; for (const t of proj.tracks) if (t.asset && A.assets[t.asset] && !o[t.asset]) o[t.asset] = { name: t.assetName || 'sample', wav: A.bufferToB64Wav(A.assets[t.asset]) }; return o; };
  const fileOut = () => JSON.stringify({ format: 'audy', v: 1, proj, assets: assetsOut() });
  async function load(txt) {
    const d = JSON.parse(txt); if (d.format !== 'audy') throw new Error('This is not an Audy song');
    A.assets = {}; for (const id in d.assets || {}) { try { A.assets[id] = await A.b64ToBuffer(d.assets[id].wav); } catch (e) { /* skip */ } }
    A.stop(true); for (const t of proj.tracks) A.dropTrack(t); A.clearCache(); proj = d.proj; sel = proj.tracks[0] ? proj.tracks[0].id : null; undoStack = []; redoStack = []; lastSnap = snap(); S.notes.clear();
    $('#title').value = proj.name; $('#bpm').value = proj.bpm; $('#bars').value = proj.bars; changed(true); focusTrack();
  }
  const autosave = () => { try { idb('readwrite', (s) => s.put(fileOut(), 'song')).catch(() => {}); } catch (e) { /* private mode */ } };
  const download = (name, data, type) => { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([data], { type })); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 500); };
  const fname = () => (proj.name || 'song').replace(/[^\w\- ]+/g, '').trim() || 'song';

  // ---------- demo ----------
  function demo() {
    const p = { name: 'Poolside Sunrise', bpm: 100, bars: 8, tracks: [] }; const add = (inst, o) => { const t = newTrack(inst, 1); Object.assign(t, o || {}); p.tracks.push(t); return t; };
    const N = (t, s, l, pit, v) => t.notes.push({ s, l, p: pit, v: v == null ? 0.8 : v });
    const chords = [[57, 60, 64], [53, 57, 60], [55, 60, 64], [55, 59, 62]], roots = [45, 41, 48, 43];
    const drums = add('drumkit', { name: 'Drums', color: '#f97316', vol: 0.85 });
    for (let b = 0; b < 8; b++) { const o = b * 4; N(drums, o, 0.25, 0, 1); N(drums, o + 1.5, 0.25, 0, 0.8); N(drums, o + 2.5, 0.25, 0, 0.9); N(drums, o + 1, 0.25, 1, 0.9); N(drums, o + 3, 0.25, 1, 0.9); for (let h = 0; h < 8; h++) N(drums, o + h * 0.5, 0.25, 2, h % 2 ? 0.45 : 0.7); if (b % 4 === 0) N(drums, o, 0.5, 5, 0.6); if (b % 2 === 1) { N(drums, o + 3.5, 0.25, 3, 0.7); } }
    const bass = add('bass', { name: 'Bass', color: '#0891b2', vol: 0.8 });
    for (let b = 0; b < 8; b++) { const r = roots[b % 4], o = b * 4; N(bass, o, 1.25, r, 0.9); N(bass, o + 1.5, 0.5, r, 0.7); N(bass, o + 2, 1, r + 7, 0.8); N(bass, o + 3, 0.75, r + 12, 0.7); }
    const pad = add('pad', { name: 'Pad', color: '#38bdf8', vol: 0.55, fx: { reverb: 0.4 } });
    for (let b = 0; b < 8; b++) for (const x of chords[b % 4]) N(pad, b * 4, 4, x + 12, 0.6);
    const keys = add('electric_piano', { name: 'Keys', color: '#fb923c', vol: 0.65, fx: { reverb: 0.2 } });
    for (let b = 2; b < 8; b++) { const c = chords[b % 4]; for (let i = 0; i < 8; i++) N(keys, b * 4 + i * 0.5, 0.45, c[i % 3] + 12 + (i > 5 ? 12 : 0), i % 4 === 0 ? 0.8 : 0.55); }
    const lead = add('lead', { name: 'Lead', color: '#f97316', vol: 0.5, fx: { reverb: 0.25 } });
    const mel = [[76, 74, 72, 69], [72, 69, 67, 69], [76, 79, 76, 72], [74, 71, 67, 71]];
    for (let b = 4; b < 8; b++) { const m = mel[b % 4]; N(lead, b * 4, 1, m[0]); N(lead, b * 4 + 1, 0.75, m[1]); N(lead, b * 4 + 2, 1, m[2]); N(lead, b * 4 + 3, 0.75, m[3]); }
    const bell = add('bell', { name: 'Bells', color: '#22d3ee', vol: 0.4, fx: { reverb: 0.5 } });
    for (let b = 0; b < 8; b += 1) N(bell, b * 4 + 2, 2, [81, 79, 84, 83][b % 4], 0.6);
    return p;
  }
  function adopt(p) { A.stop(true); for (const t of proj.tracks) A.dropTrack(t); A.clearCache(); proj = p; sel = proj.tracks[0] ? proj.tracks[0].id : null; undoStack = []; redoStack = []; lastSnap = snap(); S.notes.clear(); $('#title').value = proj.name; $('#bpm').value = proj.bpm; $('#bars').value = proj.bars; changed(true); focusTrack(); }

  // ---------- music helpers ----------
  const inScale = (p) => !S.scale || S.scale.includes((((p - S.key) % 12) + 12) % 12);
  const toScale = (p) => { if (!S.lock || !S.scale) return p; for (let d = 0; d < 7; d++) { if (inScale(p + d)) return p + d; if (inScale(p - d)) return p - d; } return p; };
  function chordPitches(p) {
    if (S.chord === 0) return [p]; if (S.chord === 3) return [p, p + 7];
    const degs = S.chord === 2 ? [0, 2, 4, 6] : [0, 2, 4]; if (!S.scale) return degs.map((d, i) => p + [0, 4, 7, 11][i]);
    const n = S.scale.length, rel = (((p - S.key) % 12) + 12) % 12, idx = S.scale.indexOf(rel); if (idx < 0) return degs.map((d, i) => p + [0, 4, 7, 11][i]);
    return degs.map((d) => { const j = idx + d, oct = Math.floor(j / n); return p - rel + oct * 12 + S.scale[j % n]; });
  }
  const isDrum = (t) => t && t.inst === 'drumkit';

  // ---------- the roll ----------
  const cv = $('#cv'), g = cv.getContext('2d'), scroller = $('#scroller'), sizer = $('#sizer');
  const KW = 64, RH = 26, LO = 24, HI = 108; let dirty = true, W = 0, H = 0, dpr = 1;
  const rowH = () => (isDrum(track()) ? 44 : 17), nRows = () => (isDrum(track()) ? 6 : HI - LO + 1);
  const rowOf = (p) => (isDrum(track()) ? p : HI - p), pitchOf = (r) => (isDrum(track()) ? r : HI - r);
  const bx = (b) => KW + b * S.ppb - scroller.scrollLeft, by = (r) => RH + r * rowH() - scroller.scrollTop;
  const beatAt = (x) => (x + scroller.scrollLeft - KW) / S.ppb, rowAt = (y) => Math.floor((y + scroller.scrollTop - RH) / rowH());
  const snapB = (b, floor) => { const q = S.grid; return (floor ? Math.floor(b / q + 1e-6) : Math.round(b / q)) * q; };
  function sizeRoll() {
    dpr = Math.min(2, window.devicePixelRatio || 1); W = scroller.clientWidth; H = scroller.clientHeight; cv.width = W * dpr; cv.height = H * dpr; cv.style.width = W + 'px'; cv.style.height = H + 'px';
    sizer.style.width = KW + len() * S.ppb + 240 + 'px'; sizer.style.height = RH + nRows() * rowH() + 12 + 'px'; dirty = true;
  }
  new ResizeObserver(sizeRoll).observe(scroller); scroller.addEventListener('scroll', () => { dirty = true; });
  function focusTrack() { const t = track(); sizeRoll(); if (!t) return; let m = A.byId[t.inst] ? A.byId[t.inst].home : 60; if (t.notes.length) { const ps = t.notes.map((n) => n.p).sort((a, b) => a - b); m = ps[ps.length >> 1]; } scroller.scrollTop = isDrum(t) ? 0 : Math.max(0, RH + rowOf(m) * rowH() - H / 2); dirty = true; }
  function draw() {
    const t = track(); g.setTransform(dpr, 0, 0, dpr, 0, 0); g.fillStyle = '#f3f9fc'; g.fillRect(0, 0, W, H); if (!t) return;
    const rh = rowH(), n = nRows(), r0 = Math.max(0, rowAt(RH)), r1 = Math.min(n - 1, rowAt(H)), drum = isDrum(t), x0 = KW, endX = bx(len());
    g.save(); g.beginPath(); g.rect(KW, RH, W - KW, H - RH); g.clip();
    for (let r = r0; r <= r1; r++) {
      const p = pitchOf(r), y = by(r); let fill = drum ? (r % 2 ? '#f7fbfd' : '#ffffff') : BLACK.includes(((p % 12) + 12) % 12) ? '#eef5f9' : '#ffffff';
      if (!drum && S.scale) { const rel = (((p - S.key) % 12) + 12) % 12; if (rel === 0) fill = '#ffeedd'; else if (S.scale.includes(rel)) fill = '#e4f9fd'; }
      g.fillStyle = fill; g.fillRect(x0, y, W - x0, rh); g.fillStyle = 'rgba(148,163,184,.25)'; g.fillRect(x0, y + rh - 1, W - x0, 1);
      if (!drum && p % 12 === 0) { g.fillStyle = 'rgba(6,182,212,.35)'; g.fillRect(x0, y + rh - 1, W - x0, 1); }
    }
    const b0 = Math.max(0, Math.floor(beatAt(KW))), b1 = Math.min(len(), Math.ceil(beatAt(W))), gs = S.grid >= 0.25 ? S.grid : 0.25; // grid lines
    for (let b = Math.floor(b0 / gs) * gs; b <= b1 + 1e-6; b += gs) { const x = Math.round(bx(b)) + 0.5, bar = Math.abs(b % 4) < 1e-6, beat = Math.abs(b % 1) < 1e-6; g.fillStyle = bar ? 'rgba(15,23,42,.28)' : beat ? 'rgba(100,116,139,.32)' : 'rgba(148,163,184,.16)'; g.fillRect(x, RH, 1, H - RH); }
    if (endX < W) { g.fillStyle = 'rgba(226,232,240,.7)'; g.fillRect(Math.max(KW, endX), RH, W, H - RH); }
    // the other tracks, ghosted
    g.globalAlpha = 0.14; for (const o of proj.tracks) if (o !== t && !isDrum(o) === !drum) { g.fillStyle = o.color; for (const nt of o.notes) { const r = rowOf(nt.p); if (r < r0 || r > r1) continue; g.fillRect(bx(nt.s), by(r) + 3, Math.max(3, nt.l * S.ppb), rh - 6); } } g.globalAlpha = 1;
    // notes
    for (const nt of t.notes) {
      const r = rowOf(nt.p); if (r < r0 || r > r1) continue; const x = bx(nt.s), w = Math.max(4, nt.l * S.ppb - 1); if (x > W || x + w < KW) continue; const y = by(r) + 1, h = rh - 2, on = S.notes.has(nt);
      g.globalAlpha = 0.45 + 0.55 * (nt.v == null ? 0.8 : nt.v); g.fillStyle = t.color; rr(x, y, w, h, Math.min(6, h / 2)); g.fill(); g.globalAlpha = 1;
      g.fillStyle = 'rgba(255,255,255,.35)'; rr(x + 1, y + 1, Math.max(0, w - 2), Math.min(5, h / 3), 3); g.fill();
      if (on) { g.lineWidth = 2; g.strokeStyle = '#0f172a'; rr(x, y, w, h, Math.min(6, h / 2)); g.stroke(); g.lineWidth = 1; g.strokeStyle = '#fff'; rr(x + 1.5, y + 1.5, w - 3, h - 3, Math.min(5, h / 2)); g.stroke(); }
      if (w > 30 && h > 12 && !drum) { g.fillStyle = 'rgba(255,255,255,.92)'; g.font = '700 10px Inter, sans-serif'; g.fillText(A.noteName(nt.p), x + 5, y + h - 4); }
    }
    if (box) { g.fillStyle = 'rgba(6,182,212,.14)'; g.strokeStyle = '#06b6d4'; g.lineWidth = 1.5; const x = Math.min(box.x0, box.x1), y = Math.min(box.y0, box.y1); g.fillRect(x, y, Math.abs(box.x1 - box.x0), Math.abs(box.y1 - box.y0)); g.strokeRect(x, y, Math.abs(box.x1 - box.x0), Math.abs(box.y1 - box.y0)); }
    g.restore();
    // keys
    g.save(); g.beginPath(); g.rect(0, RH, KW, H - RH); g.clip();
    for (let r = r0; r <= r1; r++) {
      const p = pitchOf(r), y = by(r);
      if (drum) { g.fillStyle = r % 2 ? '#fff1e3' : '#e8fcfe'; g.fillRect(0, y, KW, rh); g.fillStyle = '#0c4a6e'; g.font = '700 12px Inter, sans-serif'; g.fillText(A.DRUMS[p].label, 10, y + rh / 2 + 4); }
      else { const bk = BLACK.includes(((p % 12) + 12) % 12); g.fillStyle = heldKeys.has(p) ? '#fdba74' : bk ? '#1e293b' : '#fff'; g.fillRect(0, y, KW, rh); g.fillStyle = 'rgba(148,163,184,.5)'; g.fillRect(0, y + rh - 1, KW, 1); if (p % 12 === 0) { g.fillStyle = heldKeys.has(p) ? '#7c2d12' : '#0891b2'; g.font = '800 10px Inter, sans-serif'; g.fillText(A.noteName(p), KW - 28, y + rh - 4); } }
    }
    g.fillStyle = 'rgba(148,163,184,.5)'; g.fillRect(KW - 1, RH, 1, H); g.restore();
    // ruler
    g.fillStyle = '#f1f9fc'; g.fillRect(0, 0, W, RH); g.fillStyle = 'rgba(148,163,184,.5)'; g.fillRect(0, RH - 1, W, 1); g.save(); g.beginPath(); g.rect(KW, 0, W - KW, RH); g.clip(); g.font = '700 11px Inter, sans-serif'; g.fillStyle = '#475569';
    for (let b = Math.floor(b0); b <= b1; b++) { const x = Math.round(bx(b)) + 0.5, bar = b % 4 === 0; g.fillStyle = bar ? '#475569' : 'rgba(148,163,184,.7)'; g.fillRect(x, bar ? 4 : RH - 9, 1, bar ? RH - 4 : 8); if (bar) { g.fillStyle = '#0f172a'; g.fillText(String(b / 4 + 1), x + 5, 16); } }
    g.restore(); g.fillStyle = '#f1f9fc'; g.fillRect(0, 0, KW, RH); g.fillStyle = '#0891b2'; g.font = '800 11px Space Grotesk, Inter, sans-serif'; g.fillText(drum ? 'DRUMS' : (S.scale ? A.NOTE_NAMES[S.key] + ' ' + $('#scale').value.split(' ')[0] : 'NOTES'), 8, 17);
    // the playhead
    const ph = A.state.playing ? A.beat() : A.state.from; const px = bx(ph); if (px >= KW - 1 && px <= W) { g.fillStyle = '#f97316'; g.fillRect(Math.round(px), 0, 2, H); g.beginPath(); g.moveTo(px - 6, 0); g.lineTo(px + 7, 0); g.lineTo(px + 1, 10); g.closePath(); g.fill(); }
  }
  function rr(x, y, w, h, r) { g.beginPath(); g.moveTo(x + r, y); g.arcTo(x + w, y, x + w, y + h, r); g.arcTo(x + w, y + h, x, y + h, r); g.arcTo(x, y + h, x, y, r); g.arcTo(x, y, x + w, y, r); g.closePath(); }

  // mouse on the roll
  let drag = null, box = null; const heldKeys = new Set();
  const noteAt = (x, y) => { const t = track(); if (!t) return null; const r = rowAt(y), p = pitchOf(r), b = beatAt(x); for (let i = t.notes.length - 1; i >= 0; i--) { const n = t.notes[i]; if (n.p === p && b >= n.s && b <= n.s + Math.max(n.l, 4 / S.ppb)) return n; } return null; };
  function audition(p, ms) { const t = track(); if (!t) return; const stop = A.fire(t, p, 0.9, 0.7); if (stop) setTimeout(() => stop(), ms || 260); }
  cv.addEventListener('contextmenu', (e) => e.preventDefault());
  cv.addEventListener('pointerdown', (e) => {
    const t = track(); if (!t) return; cv.setPointerCapture(e.pointerId); const rc = cv.getBoundingClientRect(), x = e.clientX - rc.left, y = e.clientY - rc.top; A.ctx();
    if (y < RH && x >= KW) { drag = { kind: 'seek' }; seek(snapB(Math.max(0, Math.min(len(), beatAt(x))))); return; }
    if (x < KW && y >= RH) { const p = pitchOf(rowAt(y)); heldKeys.add(p); const stop = A.fire(t, p, 1.5, 0.8); drag = { kind: 'key', p, stop }; dirty = true; return; }
    if (y < RH) return;
    const nt = noteAt(x, y);
    if (e.button === 2 || S.tool === 'erase') { drag = { kind: 'erase' }; if (nt) { t.notes.splice(t.notes.indexOf(nt), 1); S.notes.delete(nt); drag.did = true; } dirty = true; return; }
    if (nt) {
      if (!S.notes.has(nt)) { if (!e.shiftKey) S.notes.clear(); S.notes.add(nt); } else if (e.shiftKey) { S.notes.delete(nt); dirty = true; return; }
      const edge = x > bx(nt.s + nt.l) - 7 && nt.l * S.ppb > 14; const orig = new Map([...S.notes].map((n) => [n, { s: n.s, l: n.l, p: n.p }]));
      drag = { kind: edge ? 'resize' : 'move', b0: beatAt(x), r0: rowAt(y), orig, main: nt, moved: false }; if (!edge) audition(nt.p); dirty = true; return;
    }
    if (S.tool === 'select') { if (!e.shiftKey) S.notes.clear(); drag = { kind: 'box' }; box = { x0: x, y0: y, x1: x, y1: y }; dirty = true; return; }
    // draw: a new note (or chord)
    S.notes.clear(); const s = Math.max(0, snapB(beatAt(x), true)); let p = pitchOf(rowAt(y)); if (!drum()) p = Math.max(LO, Math.min(HI, toScale(p)));
    if (s >= len()) return; const made = (drum() ? [p] : chordPitches(p)).map((q) => ({ s, l: S.lastLen, p: q, v: S.vel })); made.forEach((n) => { t.notes.push(n); S.notes.add(n); });
    audition(p); drag = { kind: 'resize', b0: s + S.lastLen, r0: rowAt(y), orig: new Map(made.map((n) => [n, { s: n.s, l: n.l, p: n.p }])), main: made[0], moved: false, fresh: true }; dirty = true;
  });
  const drum = () => isDrum(track());
  cv.addEventListener('pointermove', (e) => {
    const rc = cv.getBoundingClientRect(), x = e.clientX - rc.left, y = e.clientY - rc.top, t = track();
    if (!drag) { const nt = t && y > RH && x > KW ? noteAt(x, y) : null; cv.style.cursor = !t ? 'default' : x < KW ? 'pointer' : y < RH ? 'col-resize' : nt && x > bx(nt.s + nt.l) - 7 && nt.l * S.ppb > 14 && S.tool !== 'erase' ? 'ew-resize' : nt ? (S.tool === 'erase' ? 'not-allowed' : 'grab') : S.tool === 'select' ? 'crosshair' : S.tool === 'erase' ? 'default' : 'cell'; return; }
    if (drag.kind === 'seek') { seek(snapB(Math.max(0, Math.min(len(), beatAt(x))))); return; }
    if (drag.kind === 'key') { const p = pitchOf(rowAt(y)); if (p !== drag.p && y > RH) { heldKeys.delete(drag.p); drag.stop && drag.stop(); drag.p = p; heldKeys.add(p); drag.stop = A.fire(t, p, 1.5, 0.8); dirty = true; } return; }
    if (drag.kind === 'erase') { const nt = noteAt(x, y); if (nt) { t.notes.splice(t.notes.indexOf(nt), 1); S.notes.delete(nt); drag.did = true; dirty = true; } return; }
    if (drag.kind === 'box') { box.x1 = x; box.y1 = y; const xa = Math.min(box.x0, box.x1), xb = Math.max(box.x0, box.x1), ya = Math.min(box.y0, box.y1), yb = Math.max(box.y0, box.y1); for (const n of t.notes) { const nx = bx(n.s), ny = by(rowOf(n.p)); const hit = nx < xb && nx + n.l * S.ppb > xa && ny < yb && ny + rowH() > ya; if (hit) S.notes.add(n); else if (!e.shiftKey) S.notes.delete(n); } dirty = true; return; }
    const db = snapB(beatAt(x) - drag.b0 + 0, false), dr = rowAt(y) - drag.r0; drag.moved = true;
    if (drag.kind === 'move') {
      const dp = -dr * (drum() ? -1 : 1); let minS = Infinity; for (const [n, o] of drag.orig) minS = Math.min(minS, o.s); const dbs = Math.max(db, -minS);
      for (const [n, o] of drag.orig) { n.s = o.s + dbs; const np = Math.max(drum() ? 0 : LO, Math.min(drum() ? 5 : HI, o.p + dp)); n.p = drum() ? np : toScale(np); }
      if (drag.main.p !== drag.lastP) { drag.lastP = drag.main.p; audition(drag.main.p, 160); }
    } else { for (const [n, o] of drag.orig) n.l = Math.max(S.grid, snapB(o.l + (drag.fresh ? beatAt(x) - drag.b0 : beatAt(x) - drag.b0))); }
    dirty = true;
  });
  const endDrag = () => {
    if (!drag) return; const d = drag; drag = null; box = null;
    if (d.kind === 'key') { heldKeys.delete(d.p); d.stop && d.stop(); dirty = true; return; }
    if (d.kind === 'resize' || d.kind === 'move') { if (d.kind === 'resize' && d.main) S.lastLen = d.main.l; const t = track(); if (t) { for (const n of S.notes) n.l = Math.min(n.l, len() - n.s); } }
    if (d.kind !== 'seek' && d.kind !== 'box') commit(); dirty = true;
  };
  cv.addEventListener('pointerup', endDrag); cv.addEventListener('pointercancel', endDrag);
  cv.addEventListener('wheel', (e) => { if (e.ctrlKey || e.metaKey) { e.preventDefault(); zoom(e.deltaY < 0 ? 1.12 : 1 / 1.12); } }, { passive: false });
  const zoom = (f) => { S.ppb = Math.max(14, Math.min(220, S.ppb * f)); sizeRoll(); };
  $('#zin').onclick = () => zoom(1.25); $('#zout').onclick = () => zoom(0.8);
  function seek(b) { A.state.from = b; if (A.state.playing) { A.start(proj, b, { loop: S.loop, metro: S.metro, onStop: stopped }); } dirty = true; }

  // ---------- transport ----------
  const stopped = () => { $('#play').innerHTML = svg('play'); if (window.VidaBg) VidaBg.mode('cyan'); if (S.rec) { S.rec = false; $('#rec').classList.remove('on'); } };
  async function play() {
    if (A.state.playing) { A.stop(); return; } A.ctx(); if (!proj.tracks.length) { toast('Add a sound first!'); return; }
    let from = A.state.from; if (from >= len() - 0.01) from = 0; A.start(proj, from, { loop: S.loop, metro: S.metro, onStop: stopped }); $('#play').innerHTML = svg('stop'); if (window.VidaBg) VidaBg.mode('orange');
  }
  $('#play').innerHTML = svg('play'); $('#play').onclick = play; $('#tostart').onclick = () => seek(0);
  $('#rec').onclick = () => { S.rec = !S.rec; $('#rec').classList.toggle('on', S.rec); if (S.rec) { toast('Recording: play the keyboard on your computer or the one below!'); if (!A.state.playing) play(); } };
  $('#loop').onclick = () => { S.loop = !S.loop; $('#loop').classList.toggle('on', S.loop); if (A.state.playing) { A.start(proj, A.beat(), { loop: S.loop, metro: S.metro, onStop: stopped }); } }; $('#loop').classList.add('on');
  $('#metro').onclick = () => { S.metro = !S.metro; $('#metro').classList.toggle('on', S.metro); if (A.state.playing) A.state.metro = S.metro; };
  $('#bpm').onchange = (e) => { const v = Math.max(40, Math.min(240, +e.target.value || 110)); e.target.value = v; A.retime(proj.bpm, v); proj.bpm = v; commit(); };
  $('#bars').onchange = (e) => { const v = Math.max(1, Math.min(64, Math.round(+e.target.value || 8))); e.target.value = v; proj.bars = v; for (const t of proj.tracks) t.notes = t.notes.filter((n) => n.s < v * 4); sizeRoll(); commit(); };
  $('#title').oninput = (e) => { proj.name = e.target.value; clearTimeout(saveT); saveT = setTimeout(autosave, 700); };
  $('#grid').onchange = (e) => { S.grid = +e.target.value; dirty = true; };
  $('#vel').oninput = (e) => { S.vel = +e.target.value; let any = false; for (const n of S.notes) { n.v = S.vel; any = true; } if (any) { dirty = true; } }; $('#vel').onchange = () => { if (S.notes.size) commit(); };
  $('#lockscale').onclick = () => { S.lock = !S.lock; $('#lockscale').classList.toggle('on', S.lock); if (S.lock && !S.scale) toast('Pick a key and a scale first!'); };
  $('#chord').onchange = (e) => { S.chord = +e.target.value; };
  $$('#tools button').forEach((b) => (b.onclick = () => setTool(b.dataset.tool)));
  const setTool = (n) => { S.tool = n; $$('#tools button').forEach((b) => b.classList.toggle('on', b.dataset.tool === n)); };
  A.NOTE_NAMES.forEach((n, i) => { $('#key').insertAdjacentHTML('beforeend', '<option value="' + i + '">' + n + '</option>'); });
  Object.keys(SCALES).forEach((n) => $('#scale').insertAdjacentHTML('beforeend', '<option>' + n + '</option>'));
  $('#key').onchange = (e) => { S.key = +e.target.value; dirty = true; }; $('#scale').onchange = (e) => { S.scale = SCALES[e.target.value]; dirty = true; };

  // ---------- computer + on-screen keyboard ----------
  const KEYMAP = { a: 0, w: 1, s: 2, e: 3, d: 4, f: 5, t: 6, g: 7, y: 8, h: 9, u: 10, j: 11, k: 12, o: 13, l: 14, p: 15, ';': 16, "'": 17 }, DRUMKEYS = { a: 0, s: 1, d: 2, f: 3, g: 4, h: 5 };
  const liveNotes = new Map();
  function liveOn(id, midi) {
    const t = track(); if (!t || liveNotes.has(id)) return; A.ctx(); const stop = A.fire(t, midi, 1.6, 0.8); heldKeys.add(midi); const rec = S.rec && A.state.playing ? { s: Math.max(0, snapB(A.beat(), false)), p: midi, v: 0.8, l: S.grid } : null;
    if (rec) { t.notes.push(rec); } liveNotes.set(id, { stop, midi, rec, t0: A.beat() }); dirty = true; drawKb();
  }
  function liveOff(id) { const l = liveNotes.get(id); if (!l) return; liveNotes.delete(id); l.stop && l.stop(); heldKeys.delete(l.midi); if (l.rec) { l.rec.l = Math.max(S.grid, snapB(Math.max(0, A.beat() - l.rec.s), false)); commit(); } dirty = true; drawKb(); }
  const kb = $('#kb'), kg = kb.getContext('2d'); const K0 = 36, K1 = 96; // C2 .. C7
  const WHITE = []; for (let m = K0; m <= K1; m++) if (!BLACK.includes(m % 12)) WHITE.push(m);
  let kW = 0, kH = 0;
  function keyRect(m) { const ww = kW / WHITE.length; if (!BLACK.includes(m % 12)) { const i = WHITE.indexOf(m); return { x: i * ww, y: 0, w: ww, h: kH, black: false }; } const i = WHITE.indexOf(m - 1); return { x: (i + 1) * ww - ww * 0.3, y: 0, w: ww * 0.6, h: kH * 0.62, black: true }; }
  function drawKb() {
    const d = Math.min(2, window.devicePixelRatio || 1), rc = kb.getBoundingClientRect(); kW = rc.width; kH = rc.height; if (!kW) return; kb.width = kW * d; kb.height = kH * d; kg.setTransform(d, 0, 0, d, 0, 0); kg.clearRect(0, 0, kW, kH);
    const dr = drum(), dk = dr ? [] : null; const pass = (black) => { for (let m = K0; m <= K1; m++) { if (BLACK.includes(m % 12) !== black) continue; const r = keyRect(m), on = heldKeys.has(m);
      kg.fillStyle = on ? '#fdba74' : black ? '#0f172a' : '#ffffff'; kg.strokeStyle = 'rgba(100,116,139,.55)'; rr2(r.x, r.y, r.w, r.h, 5); kg.fill(); if (!black) kg.stroke();
      if (!black && m % 12 === 0) { kg.fillStyle = '#0891b2'; kg.font = '800 11px Inter, sans-serif'; kg.fillText(A.noteName(m), r.x + 4, r.h - 8); }
      if (S.scale && !dr) { const rel = (((m - S.key) % 12) + 12) % 12; if (S.scale.includes(rel)) { kg.fillStyle = rel === 0 ? '#f97316' : '#22d3ee'; kg.beginPath(); kg.arc(r.x + r.w / 2, black ? r.h - 10 : r.h - 24, 3.2, 0, 7); kg.fill(); } } } };
    if (!dr) { pass(false); pass(true); }
    if (dr) { kg.fillStyle = '#0c4a6e'; kg.font = '700 13px Inter, sans-serif'; const w = kW / 6; A.DRUMS.forEach((x, i) => { kg.fillStyle = heldKeys.has(i) ? '#fdba74' : i % 2 ? '#fff1e3' : '#e8fcfe'; rr2(i * w + 4, 6, w - 8, kH - 12, 12); kg.fill(); kg.strokeStyle = 'rgba(6,182,212,.35)'; kg.stroke(); kg.fillStyle = '#0c4a6e'; kg.fillText(x.label + '  (' + 'ASDFGH'[i] + ')', i * w + 18, kH / 2 + 4); }); }
  }
  const rr2 = (x, y, w, h, r) => { kg.beginPath(); kg.moveTo(x, y); kg.lineTo(x + w, y); kg.lineTo(x + w, y + h - r); kg.arcTo(x + w, y + h, x + w - r, y + h, r); kg.lineTo(x + r, y + h); kg.arcTo(x, y + h, x, y + h - r, r); kg.closePath(); };
  function kbHit(e) { const rc = kb.getBoundingClientRect(), x = e.clientX - rc.left, y = e.clientY - rc.top; if (drum()) return Math.min(5, Math.floor(x / (kW / 6))); for (let m = K0; m <= K1; m++) if (BLACK.includes(m % 12)) { const r = keyRect(m); if (x >= r.x && x <= r.x + r.w && y <= r.h) return m; } for (let m = K0; m <= K1; m++) if (!BLACK.includes(m % 12)) { const r = keyRect(m); if (x >= r.x && x <= r.x + r.w) return m; } return null; }
  let kbDown = null; kb.addEventListener('pointerdown', (e) => { kb.setPointerCapture(e.pointerId); const m = kbHit(e); if (m != null) { kbDown = m; liveOn('mouse', m); } });
  kb.addEventListener('pointermove', (e) => { if (kbDown == null) return; const m = kbHit(e); if (m != null && m !== kbDown) { liveOff('mouse'); kbDown = m; liveOn('mouse', m); } });
  kb.addEventListener('pointerup', () => { kbDown = null; liveOff('mouse'); });
  addEventListener('resize', () => drawKb());
  addEventListener('keydown', (e) => {
    const tag = (e.target.tagName || '').toLowerCase(); if (tag === 'input' || tag === 'textarea' || tag === 'select' || e.target.isContentEditable) { if (!(e.key === ' ' && e.target.type === 'range')) return; }
    const k = e.key.toLowerCase(), mod = e.ctrlKey || e.metaKey;
    if (mod) {
      if (k === 'z') { e.preventDefault(); e.shiftKey ? redo() : undo(); } else if (k === 'y') { e.preventDefault(); redo(); } else if (k === 's') { e.preventDefault(); saveFile(); } else if (k === 'e') { e.preventDefault(); exportWav(); }
      else if (k === 'a') { e.preventDefault(); const t = track(); if (t) { t.notes.forEach((n) => S.notes.add(n)); dirty = true; } } else if (k === 'd') { e.preventDefault(); dupNotes(); } else if (k === 'c') { clip = [...S.notes].map((n) => ({ ...n })); } else if (k === 'v') { pasteNotes(); }
      return;
    }
    if (k === ' ') { e.preventDefault(); play(); return; } if (e.repeat) return;
    if (k === 'delete' || k === 'backspace') { const t = track(); if (t && S.notes.size) { t.notes = t.notes.filter((n) => !S.notes.has(n)); S.notes.clear(); commit(); dirty = true; } return; }
    if (k === 'home') { seek(0); return; } if (k === 'z') { S.kbOct = Math.max(1, S.kbOct - 1); toast('Keyboard octave ' + S.kbOct + '!'); return; } if (k === 'x') { S.kbOct = Math.min(7, S.kbOct + 1); toast('Keyboard octave ' + S.kbOct + '!'); return; }
    const map = drum() ? DRUMKEYS : KEYMAP; if (k in map && !e.shiftKey) { liveOn('k' + k, drum() ? map[k] : (S.kbOct + 1) * 12 + map[k]); return; }
    if (k === 'r') { $('#rec').click(); } else if (k === 'l') $('#loop').click(); else if (k === 'm') $('#metro').click(); else if (k === 'escape') { S.notes.clear(); dirty = true; }
  });
  addEventListener('keyup', (e) => { liveOff('k' + e.key.toLowerCase()); });
  let clip = [];
  function dupNotes() { const t = track(); if (!t || !S.notes.size) return; const ns = [...S.notes], a = Math.min(...ns.map((n) => n.s)), b = Math.max(...ns.map((n) => n.s + n.l)), d = Math.ceil((b - a) / 1) ; S.notes.clear(); for (const n of ns) { const c = { ...n, s: n.s + d }; if (c.s < len()) { t.notes.push(c); S.notes.add(c); } } commit(); dirty = true; }
  function pasteNotes() { const t = track(); if (!t || !clip.length) return; const a = Math.min(...clip.map((n) => n.s)), at = A.state.from; S.notes.clear(); for (const n of clip) { const c = { ...n, s: n.s - a + at }; if (c.s < len()) { t.notes.push(c); S.notes.add(c); } } commit(); dirty = true; }

  // ---------- left panel ----------
  const lbody = $('#lbody');
  $$('#ltabs button').forEach((b) => (b.onclick = () => { S.ltab = b.dataset.t; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x === b)); drawLeft(); }));
  function addTrack(inst, swap) {
    const same = proj.tracks.filter((t) => t.inst === inst).length;
    if (swap && track()) { const t = track(); t.inst = inst; if (t.name === (A.byId[t.inst] || {}).name || /^[A-Za-z0-9 \-]+( \d+)?$/.test(t.name)) t.name = A.byId[inst].name; A.clearCache(); } else { const t = newTrack(inst, same + 1); t.color = COLORS[proj.tracks.length % COLORS.length]; proj.tracks.push(t); sel = t.id; }
    commit(); focusTrack(); S.ltab = 'tracks'; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x.dataset.t === 'tracks')); changed(); const nt = track(); if (nt && !(A.byId[nt.inst].kind === 'sampler')) { const stop = A.fire(nt, A.byId[nt.inst].kind === 'drumkit' ? 0 : A.byId[nt.inst].home || 60, 0.8, 0.7); stop && setTimeout(() => stop(), 600); }
  }
  let filter = '';
  function drawLeft() {
    if (S.ltab === 'sounds') {
      lbody.innerHTML = '<input class="srch" placeholder="Search ' + A.CATALOG.length + ' sounds" value="' + filter.replace(/"/g, '') + '"><div class="hint">Click a sound to hear it. Add makes a new track; Swap changes the sound of the selected track.</div>';
      const groups = {}; A.CATALOG.filter((c) => !filter || (c.name + ' ' + c.group + ' ' + c.hint).toLowerCase().includes(filter.toLowerCase())).forEach((c) => (groups[c.group] = groups[c.group] || []).push(c));
      for (const gname in groups) { lbody.insertAdjacentHTML('beforeend', '<div class="h">' + gname + '</div>'); for (const c of groups[gname]) lbody.insertAdjacentHTML('beforeend', '<div class="snd" data-id="' + c.id + '"><b>' + c.name + '</b><button class="add" data-a="add">Add</button><span>' + c.hint + '</span></div>'); }
      const si = $('.srch', lbody); si.oninput = () => { filter = si.value; const p = si.selectionStart; drawLeft(); const n = $('.srch', lbody); n.focus(); n.setSelectionRange(p, p); };
      $$('.snd', lbody).forEach((r) => { r.onclick = (e) => { const c = A.byId[r.dataset.id]; if (e.target.dataset.a === 'add') { addTrack(c.id, false); return; } A.ctx(); const tmp = { id: '_prev', inst: c.id, fx: {}, vol: 0.8, pan: 0, notes: [] }; A.updateTracks([tmp]); const st = A.fire(tmp, c.kind === 'drumkit' ? 0 : c.home || 60, 0.8, 0.8); st && setTimeout(() => st(), 700); }; r.ondblclick = () => addTrack(r.dataset.id, true); });
      return;
    }
    lbody.innerHTML = ''; proj.tracks.forEach((t) => {
      const el = document.createElement('div'); el.className = 'trk' + (t.id === sel ? ' on' : ''); el.style.setProperty('--c', t.color);
      el.innerHTML = '<span class="dot"></span><span class="nm"></span><span class="ms"><button class="m' + (t.mute ? ' on' : '') + '" title="Mute">M</button><button class="s' + (t.solo ? ' on' : '') + '" title="Solo">S</button></span><span class="sub">' + (A.byId[t.inst] || {}).name + ' · ' + t.notes.length + ' notes</span><canvas class="mini-roll" width="240" height="22"></canvas>';
      $('.nm', el).textContent = t.name; el.onclick = (e) => { if (e.target.closest('.ms')) return; sel = t.id; S.notes.clear(); changed(); focusTrack(); };
      $('.nm', el).ondblclick = () => { const n = prompt('Track name', t.name); if (n) { t.name = n.slice(0, 30); commit(); } };
      $('.ms .m', el).onclick = () => { t.mute = !t.mute; changed(); commit(); }; $('.ms .s', el).onclick = () => { t.solo = !t.solo; changed(); commit(); };
      lbody.appendChild(el); miniRoll($('canvas', el), t);
    });
    const add = document.createElement('div'); add.className = 'addrow'; add.textContent = '+ Add a sound'; add.onclick = () => { S.ltab = 'sounds'; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x.dataset.t === 'sounds')); drawLeft(); }; lbody.appendChild(add);
  }
  function miniRoll(c, t) { const x = c.getContext('2d'); x.clearRect(0, 0, c.width, c.height); if (!t.notes.length) return; const ps = t.notes.map((n) => n.p), lo = Math.min(...ps), hi = Math.max(...ps), rng = Math.max(6, hi - lo + 1); x.fillStyle = t.color; for (const n of t.notes) x.fillRect(n.s / len() * c.width, c.height - 3 - ((n.p - lo) / rng) * (c.height - 6), Math.max(1.5, n.l / len() * c.width), 3); }

  // ---------- right panel ----------
  const rbody = $('#rbody');
  $$('#rtabs button').forEach((b) => (b.onclick = () => { S.rtab = b.dataset.t; $$('#rtabs button').forEach((x) => x.classList.toggle('on', x === b)); drawRight(); }));
  function slider(label, val, min, max, step, on, done, fmt) {
    const w = document.createElement('div'); w.className = 'sw'; fmt = fmt || ((v) => (+v).toFixed(2)); w.innerHTML = '<span>' + label + '</span><input type="range" min="' + min + '" max="' + max + '" step="' + step + '" value="' + val + '"><output>' + fmt(val) + '</output>';
    const r = $('input', w), o = $('output', w); r.oninput = () => { o.textContent = fmt(r.value); on(+r.value); }; r.onchange = () => done(+r.value); return w;
  }
  function drawRight() {
    const t = track(); rbody.innerHTML = '';
    if (S.rtab === 'mixer') {
      proj.tracks.forEach((x) => {
        const m = document.createElement('div'); m.className = 'mx'; m.style.setProperty('--c', x.color); m.innerHTML = '<span class="dot"></span><span class="nm"></span><button class="ms-b m' + (x.mute ? ' on' : '') + '">M</button><button class="ms-b s' + (x.solo ? ' on' : '') + '">S</button><input type="range" min="0" max="1.2" step="0.01" value="' + x.vol + '"><div class="meter"><i></i></div>';
        $('.nm', m).textContent = x.name; $('.m', m).onclick = () => { x.mute = !x.mute; changed(); commit(); }; $('.s', m).onclick = () => { x.solo = !x.solo; changed(); commit(); };
        const r = $('input', m); r.oninput = () => { x.vol = +r.value; A.updateTracks(proj.tracks); }; r.onchange = () => commit(); x._m = $('.meter i', m); rbody.appendChild(m);
      });
      const mm = document.createElement('div'); mm.innerHTML = '<div class="h" style="margin-top:16px">Master</div>'; rbody.appendChild(mm); rbody.appendChild(slider('Volume', 0.9, 0, 1.2, 0.01, (v) => A.setMaster(v), () => {})); return;
    }
    if (!t) { rbody.innerHTML = '<div class="hint">No track yet. Open the Sounds tab and add one!</div>'; return; }
    const c = A.byId[t.inst] || {};
    rbody.insertAdjacentHTML('beforeend', '<h3 class="rtitle"></h3><div class="hint"><b>' + c.name + '</b> · ' + (c.hint || '') + '</div>'); $('.rtitle', rbody).textContent = t.name;
    const row = document.createElement('div'); row.className = 'row'; row.innerHTML = '<button class="btn" data-a="swap">Change sound</button><button class="btn" data-a="dup" title="Duplicate this track">' + svg('copy') + '</button><button class="btn" data-a="del" title="Delete this track">' + svg('trash') + '</button>'; rbody.appendChild(row);
    row.onclick = (e) => { const a = e.target.closest('button'); if (!a) return; if (a.dataset.a === 'swap') { S.ltab = 'sounds'; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x.dataset.t === 'sounds')); drawLeft(); } else if (a.dataset.a === 'dup') { const d = JSON.parse(JSON.stringify(t)); d.id = uid(); d.name = t.name + ' copy'; proj.tracks.splice(proj.tracks.indexOf(t) + 1, 0, d); sel = d.id; commit(); changed(); } else if (a.dataset.a === 'del') { A.dropTrack(t); proj.tracks.splice(proj.tracks.indexOf(t), 1); sel = proj.tracks[0] ? proj.tracks[0].id : null; S.notes.clear(); commit(); changed(); focusTrack(); } };
    const pk = document.createElement('div'); pk.className = 'pick'; COLORS.forEach((col) => { const b = document.createElement('button'); b.style.setProperty('--c', col); b.className = col === t.color ? 'on' : ''; b.onclick = () => { t.color = col; commit(); }; pk.appendChild(b); }); rbody.appendChild(pk);
    rbody.insertAdjacentHTML('beforeend', '<div class="h">Level</div>');
    rbody.appendChild(slider('Volume', t.vol, 0, 1.2, 0.01, (v) => { t.vol = v; A.updateTracks(proj.tracks); }, () => commit()));
    rbody.appendChild(slider('Pan', t.pan, -1, 1, 0.01, (v) => { t.pan = v; A.updateTracks(proj.tracks); }, () => commit(), (v) => (v < -0.02 ? 'L' + Math.round(-v * 100) : v > 0.02 ? 'R' + Math.round(v * 100) : 'C')));
    if (c.kind === 'sampler') {
      rbody.insertAdjacentHTML('beforeend', '<div class="h">Sample</div><div class="hint" id="asn">' + (t.assetName ? 'Loaded: ' + t.assetName : 'No sample yet. Load a sound file or record one!') + '</div><div class="row"><button class="btn" data-a="file">' + svg('file') + 'Load file</button><button class="btn" data-a="mic">' + svg('mic') + (recMic ? 'Stop' : 'Record') + '</button></div>');
      rbody.appendChild(slider('Root note', t.root || 60, 36, 84, 1, (v) => { t.root = v; }, () => commit(), (v) => A.noteName(v)));
      rbody.lastElementChild.previousElementSibling; $$('[data-a=file]', rbody)[0].onclick = () => pickFile(); $$('[data-a=mic]', rbody)[0].onclick = () => micToggle();
    }
    rbody.insertAdjacentHTML('beforeend', '<div class="h">Effects (made by Suave)</div>'); t.fx = t.fx || {};
    for (const [k, label, min, max, step, def] of A.FX) {
      const val = t.fx[k] == null ? (def == null ? 0 : def) : t.fx[k]; const fmt = k === 'lowpass' ? (v) => (v >= 19999 ? 'off' : Math.round(v) + '') : k === 'bitcrush' ? (v) => (+v ? v + '' : 'off') : (v) => (+v ? (+v).toFixed(2) : 'off');
      rbody.appendChild(slider(label, val, min, max, step, (v) => { t.fx[k] = v; }, () => { A.clearCache(); commit(); const st = A.fire(t, c.kind === 'drumkit' ? 0 : c.home || 60, 0.8, 0.7); st && setTimeout(() => st(), 600); }, fmt));
    }
    rbody.insertAdjacentHTML('beforeend', '<div class="h">Notes</div>'); const nr = document.createElement('div'); nr.className = 'row'; nr.innerHTML = '<button class="btn" data-n="-12">-12</button><button class="btn" data-n="-1">-1</button><button class="btn" data-n="1">+1</button><button class="btn" data-n="12">+12</button><button class="btn" data-n="clear">Clear</button>'; rbody.appendChild(nr);
    nr.onclick = (e) => { const b = e.target.closest('button'); if (!b) return; if (b.dataset.n === 'clear') { if (t.notes.length && confirm('Remove all notes in ' + t.name + '?')) { t.notes = []; S.notes.clear(); commit(); } return; } if (drum()) return; const d = +b.dataset.n, list = S.notes.size ? [...S.notes] : t.notes; for (const n of list) n.p = Math.max(LO, Math.min(HI, n.p + d)); commit(); dirty = true; };
  }
  async function pickFile() { const i = document.createElement('input'); i.type = 'file'; i.accept = 'audio/*'; i.onchange = async () => { const f = i.files[0]; if (!f) return; try { const b = await A.decode(await f.arrayBuffer()); setAsset(b, f.name); } catch (e) { toast('That file could not be read as sound!'); } }; i.click(); }
  function setAsset(b, name) { const t = track(); if (!t) return; const id = uid(); A.assets[id] = b; t.asset = id; t.assetName = name; commit(); changed(); toast('Sample ready: play it on any note!'); }
  let recMic = null;
  async function micToggle() {
    if (recMic) { recMic.stop(); return; }
    try { const st = await navigator.mediaDevices.getUserMedia({ audio: true }), mr = new MediaRecorder(st), parts = []; mr.ondataavailable = (e) => parts.push(e.data); mr.onstop = async () => { st.getTracks().forEach((x) => x.stop()); recMic = null; drawRight(); try { setAsset(await A.decode(await new Blob(parts).arrayBuffer()), 'Microphone'); } catch (e) { toast('The recording could not be read!'); } }; mr.start(); recMic = mr; drawRight(); toast('Recording! Press Stop when you are done!'); }
    catch (e) { toast('The microphone is not available!'); }
  }

  // ---------- file menu ----------
  function saveFile() { download(fname() + '.audy', fileOut(), 'application/json'); toast('Saved ' + fname() + '.audy!'); }
  $('#save').onclick = saveFile;
  $('#open').onclick = () => { const i = document.createElement('input'); i.type = 'file'; i.accept = '.audy,application/json'; i.onchange = async () => { const f = i.files[0]; if (!f) return; try { await load(await f.text()); toast('Opened ' + f.name + '!'); } catch (e) { toast(e.message || 'That file could not be opened!'); } }; i.click(); };
  $('#new').onclick = () => { if (proj.tracks.some((t) => t.notes.length) && !confirm('Start a new song? Save the current one first if you want to keep it.')) return; adopt({ name: 'Untitled song', bpm: 110, bars: 8, tracks: [] }); S.ltab = 'sounds'; $$('#ltabs button').forEach((x) => x.classList.toggle('on', x.dataset.t === 'sounds')); drawLeft(); };
  $('#demo').onclick = () => { if (proj.tracks.some((t) => t.notes.length) && !confirm('Replace this song with the demo?')) return; adopt(demo()); toast('The demo song is ready: press Space!'); };
  async function exportWav() {
    if (!proj.tracks.some((t) => t.notes.length)) { toast('Write some notes first!'); return; } A.stop(); toast('Rendering your song with Suave...'); await new Promise((r) => setTimeout(r, 60));
    const m = A.mixdown(proj); download(fname() + '.wav', A.wavBytes([m.left, m.right], A.RATE), 'audio/wav'); toast('Exported ' + fname() + '.wav!');
  }
  $('#export').onclick = exportWav;
  $('#undo').onclick = undo; $('#redo').onclick = redo;

  // ---------- frame loop ----------
  const sp = $('#spectrum'), sx = sp.getContext('2d'); let fbuf = null;
  function frame() {
    requestAnimationFrame(frame);
    if (A.state.playing) { dirty = true; const b = A.beat(), px = bx(b); if (px > scroller.clientWidth - 30 || px < KW) scroller.scrollLeft = Math.max(0, b * S.ppb - 60); }
    const b = A.state.playing ? A.beat() : A.state.from, bar = Math.floor(b / 4) + 1, bt = Math.floor(b % 4) + 1, tk = Math.floor((b % 1) * 96); $('#time').textContent = bar + '.' + bt + '.' + String(tk).padStart(2, '0');
    if (dirty) { dirty = false; draw(); }
    if (A.state.playing || sx.k) {
      try { const an = A.masterAnalyser(); fbuf = fbuf || new Uint8Array(an.frequencyBinCount); an.getByteFrequencyData(fbuf); sx.clearRect(0, 0, 220, 40); const n = 28; let any = false; for (let i = 0; i < n; i++) { const v = fbuf[Math.floor(Math.pow(i / n, 1.8) * 120) + 1] / 255; if (v > 0.02) any = true; const h = Math.max(2, v * 38); sx.fillStyle = i < n / 2 ? '#22d3ee' : '#fb923c'; sx.fillRect(i * 8, 40 - h, 6, h); } sx.k = any; } catch (e) { /* no audio yet */ }
      if (S.rtab === 'mixer') for (const t of proj.tracks) { if (!t._m) continue; try { const an = A.trackAnalyser(t), d = new Uint8Array(an.fftSize); an.getByteTimeDomainData(d); let pk = 0; for (let i = 0; i < d.length; i++) pk = Math.max(pk, Math.abs(d[i] - 128)); t._m.style.width = Math.min(100, pk / 128 * 140) + '%'; } catch (e) { /* skip */ } }
    }
  }

  // ---------- start ----------
  (async function boot() {
    $('#roll').classList.add('none'); $('#empty').textContent = 'Loading the Suave sound engine...';
    try { await A.loadSuave(); } catch (e) { $('#empty').textContent = 'The Suave engine could not load: ' + e.message; return; }
    let saved = null; try { saved = await idb('readonly', (s) => s.get('song')); } catch (e) { /* none */ }
    $('#empty').textContent = 'Add a sound from the Sounds tab to start!';
    if (saved) { try { await load(saved); } catch (e) { adopt(demo()); } } else adopt(demo());
    drawKb(); sizeRoll(); focusTrack(); frame(); window.AudyReady = true;
  })();
  window.Audy = { get proj() { return proj; }, S, A, play, track, addTrack, commit, exportWav, demo, adopt };
})();
