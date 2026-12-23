// Humidnotes Visual mode (Unlicense / CC0): the note shows as the finished, formatted page. The paragraph (block) your caret is in "breaks open":
// it turns into its plain Keydown text so you can edit the formatting itself, and closes back into formatting when you move to another block.
// The note's text is always the one string n.body; blocks are just parts of it (cut at blank lines, with code fences and $$ kept whole), so
// nothing is converted back and forth and nothing can be lost. Source and View are the other two modes.
(function () {
  'use strict';
  var H = null, box = null, note = null, active = -1, starts = [], cache = new Map(), gen = 0, listT = 0, lastBlock = 0, lastCaret = 0;
  var FENCE = /^\s*(```|~~~)/, MATH = /^\s*\$\$\s*$/, SK = /^@@sketch="[^"\n]*"[ \t]*$/;
  var esc = function (s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); };

  // where each block starts. A block runs from its first line to the start of the next block, so the blank lines after a paragraph belong to it.
  function segment(t) {
    var st = [], pos = 0, fence = false, math = false, prevBlank = true;
    t.split('\n').forEach(function (l) {
      var blank = !l.trim();
      if (!blank && prevBlank && !fence && !math) st.push(pos);
      if (FENCE.test(l)) fence = !fence; else if (!fence && MATH.test(l)) math = !math;
      prevBlank = blank && !fence && !math;
      pos += l.length + 1;
    });
    if (!st.length || st[0] > 0) st.unshift(0);
    return st;
  }
  var rng = function (i) { return [starts[i], i + 1 < starts.length ? starts[i + 1] : note.body.length]; };
  var textOf = function (i) { var r = rng(i); return note.body.slice(r[0], r[1]); };
  var locked = function () { return !note || note.trashed || (window.HNLive && window.HNLive.readOnly(note)); };
  function blockAt(abs, st) { st = st || starts; var j = 0; for (var i = 0; i < st.length; i++) if (st[i] <= abs) j = i; return j; }

  // ---------- the formatted blocks ----------
  function sketchesBefore(i) { var n = 0, t = note.body.slice(0, starts[i]); t.split('\n').forEach(function (l) { if (SK.test(l)) n++; }); return n; }
  function fill(el, i) {
    var text = textOf(i), body = text.replace(/\s+$/, '');
    el.className = 'vb' + (locked() ? ' locked' : '') + (body ? '' : ' vb-gap'); el.dataset.i = i; el.innerHTML = '';
    if (!body) return;
    var done = function (html) {
      if (!el.isConnected && !box.contains(el)) return;
      el.innerHTML = html; el.classList.remove('vb-pending');
      el.querySelectorAll('.kd-tick').forEach(function (t) { t.tabIndex = 0; });
      var k = sketchesBefore(i); if (k) el.querySelectorAll('[data-sk]').forEach(function (x) { x.dataset.sk = +x.dataset.sk + k; });
      try { window.HNKeydown.fix(el); } catch (e) { /* colors stay */ }
    };
    if (cache.has(body)) { done(cache.get(body)); return; }
    el.classList.add('vb-pending'); var g = gen;
    window.HNKeydown.render(body).then(function (out) {
      var w = document.createElement('div'); w.append(out); var h = w.innerHTML;
      if (cache.size > 400) cache.clear(); cache.set(body, h);
      if (g === gen) done(h);
    }).catch(function () { el.classList.remove('vb-pending'); el.innerHTML = '<pre style="white-space:pre-wrap">' + esc(body) + '</pre>'; });
  }
  function drawAll(openAt, caretIn) {
    gen++; box.innerHTML = '';
    if (!note.body) { var e = document.createElement('div'); e.className = 'vb-empty'; e.textContent = locked() ? 'This note is empty.' : 'Click here and write in Keydown...'; e.addEventListener('click', function () { if (!locked()) { drawAll(0, 0); } }); if (openAt === undefined) { box.append(e); active = -1; return; } }
    for (var i = 0; i < starts.length; i++) {
      var el = document.createElement('div'); box.append(el);
      if (i === openAt) openRaw(el, i, caretIn); else fill(el, i);
    }
    active = openAt === undefined ? -1 : openAt;
  }

  // ---------- the open block ----------
  function openRaw(el, i, caret, selEnd) {
    var text = textOf(i);
    el.className = 'vb open'; el.dataset.i = i;
    el.innerHTML = '<div class="vraw"><pre class="vhl" aria-hidden="true"></pre><textarea id="vbody" spellcheck="false" aria-label="This block, as Keydown text" placeholder="Write in Keydown..."' + (locked() ? ' readonly' : '') + '></textarea></div>';
    var ta = el.querySelector('textarea'), pre = el.querySelector('pre'); ta.value = text.replace(/\n+$/, ''); ta.dataset.tail = (text.match(/\n*$/) || [''])[0].length; paint(ta, pre);
    wire(ta, pre, el);
    ta.focus({ preventScroll: true });
    var tl = ta.value.length, c = Math.max(0, Math.min(tl, caret == null ? text.replace(/\s+$/, '').length : caret)); ta.setSelectionRange(c, selEnd == null ? c : Math.min(tl, selEnd));
    var r = el.getBoundingClientRect(), host = box.closest('.read'); if (host) { var hr = host.getBoundingClientRect(); if (r.bottom > hr.bottom - 20) host.scrollTop += r.bottom - hr.bottom + 60; else if (r.top < hr.top + 10) host.scrollTop -= hr.top - r.top + 40; }
    active = i; lastBlock = i;
  }
  function paint(ta, pre) { pre.innerHTML = H.hl(ta.value) + '\n'; }
  function rectAt(pre, off) {              // where the character at (or just before) this text position sits on screen
    var w = document.createTreeWalker(pre, NodeFilter.SHOW_TEXT), n, left = off, r = document.createRange();
    while ((n = w.nextNode())) {
      var L = n.nodeValue.length;
      if (left <= L) {
        var rc = null;
        if (left > 0 && n.nodeValue[left - 1] !== '\n') { r.setStart(n, left - 1); r.setEnd(n, left); rc = r.getClientRects()[0]; }
        if (!rc && left < L && n.nodeValue[left] !== '\n') { r.setStart(n, left); r.setEnd(n, left + 1); rc = r.getClientRects()[0]; }
        return rc || null;
      }
      left -= L;
    }
    return null;
  }
  function visualLine(pre, off, ta) {       // is the caret on the first or the last line the eye sees (a long paragraph wraps)?
    var v = ta.value, end = v.replace(/\s+$/, '').length, lh = parseFloat(getComputedStyle(pre).lineHeight) || 24, c = rectAt(pre, off), e = rectAt(pre, end), pr = pre.getBoundingClientRect();
    if (off > end) return { first: false, last: true };
    if (!c) return { first: off === 0, last: off >= end };
    return { first: c.top - pr.top < lh * 0.9 + 6, last: !e || e.top - c.top < lh * 0.5 };
  }
  function wire(ta, pre, el) {
    ta.addEventListener('input', function () { typed(ta, pre, el); });
    ta.addEventListener('keyup', function () { lastCaret = starts[active] + ta.selectionStart; });
    ta.addEventListener('click', function () { lastCaret = starts[active] + ta.selectionStart; });
    ta.addEventListener('keydown', function (e) {
      if (e.isComposing) return;
      if (e.key === 'Escape') { e.preventDefault(); lastCaret = starts[active] + ta.selectionStart; var a0 = active; active = -1; drawAll(); void a0; return; }
      var collapsed = ta.selectionStart === ta.selectionEnd, mod = e.metaKey || e.ctrlKey || e.altKey || e.shiftKey;
      if (!collapsed || mod) return;
      if (e.key === 'ArrowUp' && active > 0) { var v = visualLine(pre, ta.selectionStart, ta); if (v.first) { e.preventDefault(); goBlock(active - 1, 'end'); } }
      else if (e.key === 'ArrowDown' && active < starts.length - 1) { var v2 = visualLine(pre, ta.selectionStart, ta); if (v2.last) { e.preventDefault(); goBlock(active + 1, 'start'); } }
      else if (e.key === 'ArrowLeft' && ta.selectionStart === 0 && active > 0) { e.preventDefault(); goBlock(active - 1, 'end'); }
      else if (e.key === 'ArrowRight' && ta.selectionStart === ta.value.length && active < starts.length - 1) { e.preventDefault(); goBlock(active + 1, 'start'); }
      else if (e.key === 'Backspace' && ta.selectionStart === 0 && active > 0) { e.preventDefault(); joinUp(); }
    });
  }
  function joinUp() {                     // Backspace at the very start: the blank line above goes away and the two blocks become one
    var s = starts[active], pt = (textOf(active - 1).match(/\n*$/) || [''])[0].length, at = s - pt;
    if (at <= 0 && !textOf(active - 1).trim()) { note.body = note.body.slice(0, starts[active - 1]) + note.body.slice(s); at = starts[active - 1]; }
    else note.body = note.body.slice(0, at) + (pt ? '\n' : '') + note.body.slice(s);
    H.touch(note); H.count(); starts = segment(note.body); var abs = at + (pt ? 1 : 0), j = blockAt(abs, starts); lastCaret = abs; drawAll(j, abs - starts[j]);
  }
  function goBlock(j, where) {
    var t = (function () { var r = [starts[j], j + 1 < starts.length ? starts[j + 1] : note.body.length]; return note.body.slice(r[0], r[1]); })();
    var c = where === 'start' ? 0 : where === 'all' ? t.length : t.replace(/\s+$/, '').length;
    var from = active; active = -1; drawAll(j, c); void from;
  }
  function typed(ta, pre, el) {
    var i = active, r = rng(i), caretAbs = r[0] + ta.selectionStart;
    var tailN = +ta.dataset.tail || 0, vNl = (ta.value.match(/\n*$/) || [''])[0].length, whole = ta.value + '\n'.repeat(Math.max(0, tailN - vNl));
    note.body = note.body.slice(0, r[0]) + whole + note.body.slice(r[1]);
    paint(ta, pre); H.touch(note); H.count(); lastCaret = caretAbs;
    clearTimeout(listT); listT = setTimeout(function () { H.drawList(); if (H.obs()) H.drawRside(); }, 500);
    var ns = segment(note.body), ref = caretAbs === r[0] + whole.length && caretAbs > r[0] ? caretAbs - 1 : caretAbs, j = blockAt(ref, ns);   // a caret at the very end of what was typed stays with it, not with the next block
    var same = ns.length === starts.length && ns.slice(0, i + 1).every(function (v, k) { return v === starts[k]; }) && j === i;
    if (same) { starts = ns; return; }                 // the usual case: just typing, nothing else moves
    var cin = caretAbs - ns[j], sel = ta.selectionEnd - ta.selectionStart; starts = ns; drawAll(j, cin); void sel;
  }

  // ---------- clicking a formatted block opens it with the caret near where you clicked ----------
  function rawIndexFor(el, text, x, y) {
    var pt = null;
    if (document.caretRangeFromPoint) pt = document.caretRangeFromPoint(x, y);
    else if (document.caretPositionFromPoint) { var cp = document.caretPositionFromPoint(x, y); if (cp) { pt = document.createRange(); pt.setStart(cp.offsetNode, cp.offset); } }
    if (!pt || !el.contains(pt.startContainer)) return text.replace(/\s+$/, '').length;
    var pre = document.createRange(); pre.selectNodeContents(el); pre.setEnd(pt.startContainer, pt.startOffset);
    var k = pre.toString().replace(/\s+/g, '').length;                        // letters before the click in what you see
    var seen = el.textContent.replace(/\s+/g, ''), r = 0, map = [];
    for (var i = 0; i < text.length && r < seen.length; i++) { var c = text[i]; if (/\s/.test(c)) continue; if (c === seen[r]) { map[r] = i; r++; } }   // the letters of the text line up with the letters you see; the marks between do not
    if (k <= 0) return 0;
    if (k >= map.length) return text.replace(/\s+$/, '').length;
    return map[k] == null ? text.replace(/\s+$/, '').length : map[k];
  }
  function flipTick(tick, el) {
    var i = +el.dataset.i, r = rng(i), lines = note.body.slice(r[0], r[1]).split('\n'), idx = Array.from(el.querySelectorAll('.kd-tick')).indexOf(tick), k = -1, hit = -1, fence = false;
    for (var q = 0; q < lines.length; q++) { if (FENCE.test(lines[q])) { fence = !fence; continue; } if (fence || !/^\s*[*+\-.~=]\s+\[[ xX]\]\s+\S/.test(lines[q])) continue; if (++k === idx) { hit = q; break; } }
    if (hit < 0) return;
    var on = /\[[xX]\]/.test(lines[hit]); lines[hit] = lines[hit].replace(/\[[ xX]\]/, on ? '[ ]' : '[x]');
    note.body = note.body.slice(0, r[0]) + lines.join('\n') + note.body.slice(r[1]); H.touch(note); fill(el, i);
  }
  function onClick(e) {
    var el = e.target.closest('.vb'); if (!el || !box.contains(el) || el.classList.contains('open')) return;
    var tick = e.target.closest('.kd-tick'); if (tick) { if (!locked()) { e.preventDefault(); flipTick(tick, el); } return; }
    if (e.target.closest('a, button, input, summary, select, textarea, .hn-sk-edit, .fl-chip, .pm-chip, .dc-chip, .tc-chip, [data-skill]')) return;
    var s = window.getSelection(); if (s && !s.isCollapsed && el.contains(s.anchorNode)) return;
    if (locked()) return;
    var i = +el.dataset.i, text = textOf(i), c = rawIndexFor(el, text, e.clientX, e.clientY);
    active = -1; drawAll(i, c);
  }

  // ---------- what the rest of the app uses ----------
  function mount(b, n, focus) {
    box = b; note = n; if (!box) return; box.onclick = null;
    box.addEventListener('click', onClick);
    starts = segment(note.body); active = -1; lastBlock = Math.min(lastBlock, starts.length - 1);
    var open = focus && !locked() && !note.body ? 0 : undefined;
    drawAll(open, 0);
    window.getSelection().removeAllRanges();
  }
  function textarea() {
    var ta = document.getElementById('vbody'); if (ta) return ta;
    if (!box || !note || locked()) return null;
    var i = Math.min(Math.max(0, blockAt(lastCaret)), starts.length - 1); drawAll(i, Math.max(0, lastCaret - starts[i]));
    return document.getElementById('vbody');
  }
  function goto(pos, len) { if (!box) return; var i = blockAt(pos); drawAll(i, pos - starts[i], pos - starts[i] + (len || 0)); var el = box.querySelector('.vb.open'); if (el) el.scrollIntoView({ block: 'center' }); }
  // the text was changed from outside (a live note, a drawing added...): same block stays open and the caret moves with the words
  function replace(n, text, ops, caret) {
    if (n !== note || !box) return;
    var had = document.activeElement && document.activeElement.id === 'vbody', abs = lastCaret;
    if (had) { var t = document.getElementById('vbody'); abs = starts[active] + t.selectionStart; }
    if (ops && window.HNOT) abs = window.HNOT.mapPos(abs, ops, false);
    if (caret != null) abs = caret;
    starts = segment(note.body); abs = Math.max(0, Math.min(abs, note.body.length)); lastCaret = abs; if (active >= starts.length) active = starts.length - 1;
    var j = blockAt(abs); if (had || caret != null) drawAll(j, abs - starts[j]); else drawAll(active >= 0 ? Math.min(active, starts.length - 1) : undefined, active >= 0 ? abs - starts[Math.min(active, starts.length - 1)] : 0);
    H.count();
  }
  function refreshLock() { if (!box || !note) return; var ta = document.getElementById('vbody'); if (ta) ta.readOnly = locked(); box.querySelectorAll('.vb').forEach(function (e) { e.classList.toggle('locked', locked()); }); }

  function start() {
    H = window.Humidnotes; if (!H || !H.dialog || !window.HNKeydown) return;
    window.HNVisual = { mount: mount, textarea: textarea, goto: goto, replace: replace, refreshLock: refreshLock, caretAbs: function () { var ta = document.getElementById('vbody'); return ta ? starts[active] + ta.selectionStart : lastCaret; } };
    if (H.state().ui.mode === 'visual') H.drawPage();
  }
  if (window.Humidnotes) start(); else document.addEventListener('hn-ready', start);
})();
