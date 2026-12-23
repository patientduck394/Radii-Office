// Humidnotes Visual mode (Unlicense / CC0): the note shows as the finished, formatted page. The paragraph (block) your caret is in "breaks open":
// it turns into its plain Keydown text so you can edit the formatting itself, and closes back into formatting when you move to another block.
// The note's text is always the one string n.body; blocks are just parts of it (cut at blank lines, with code fences and $$ kept whole), so
// nothing is converted back and forth and nothing can be lost. Source and View are the other two modes.
(function () {
  'use strict';
  var R = null, forceRaw = false, H = null, box = null, note = null, active = -1, starts = [], cache = new Map(), gen = 0, listT = 0, lastBlock = 0, lastCaret = 0;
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
  function drawAll(openAt, caretIn, selEnd) {
    gen++; R = null; box.innerHTML = '';
    if (!note.body) { var e = document.createElement('div'); e.className = 'vb-empty'; e.textContent = locked() ? 'This note is empty.' : 'Click here and write in Keydown...'; e.addEventListener('click', function () { if (!locked()) { drawAll(0, 0); } }); if (openAt === undefined) { box.append(e); active = -1; return; } }
    for (var i = 0; i < starts.length; i++) {
      var el = document.createElement('div'); box.append(el);
      if (i === openAt) openBlock(el, i, caretIn, selEnd); else fill(el, i);
    }
    active = openAt === undefined ? -1 : openAt;
  }

  // ---------- the open block: inline "break open" ----------
  // Only the piece your caret touches (a bold word, a chip, a link, the # of a heading) shows its Keydown marks. Everything else stays formatted.
  // The editing surface is a contenteditable whose truth is the block's raw text: formatted pieces are locked chips that remember their raw text (data-raw).
  var TOK = /\[\[[^\[\]\n]+\]\]|`[^`\n]+`|\*\*[^*\n]+\*\*|__[^_\n]+__|~~[^~\n]+~~|~_[^\n]+?_~|-_[^\n]+?_-|(?<![*\w])\*[^*\s][^*\n]*\*(?!\*)|%[a-z]+\.[A-Za-z0-9]+\([^)\n]*\)|#[A-Z]{1,3}\.[a-z]+\([^)\n]*\)|#[A-Z]{1,3}\([^)\n]*\)|#[A-Z]{1,3}#[^#\n]*#[#_~=\]\-]?|\[[^\]\n]+\]\([^)\n]+\)|\{badge[^}\n]*\}/g;
  var NOT_SIMPLE = /^\s*(```|~~~|::|\||@@|\$\$|\{[a-z]|<|---|===|\+\+\+|\[\[)|^ {4,}\S|^\t/;
  var simple = function (t) { return !t.split('\n').some(function (l) { return NOT_SIMPLE.test(l); }); };
  function tokens(text) {
    var out = [], m; TOK.lastIndex = 0;
    while ((m = TOK.exec(text))) {
      var html = ''; try { html = m[0].slice(0, 2) === '[[' ? (window.HNLinks ? window.HNLinks.inline(m[0]) : '') : String(window.kdDoc.inlineHtml(m[0])); } catch (e) { html = ''; }
      if (html && html.indexOf('<') >= 0 && html !== esc(m[0])) out.push({ s: m.index, e: m.index + m[0].length, raw: m[0], html: html });
      else TOK.lastIndex = m.index + 1;
    }
    return out;
  }
  function lineInfo(l) {
    var m;
    if ((m = /^(#{1,6}=? )(.*)$/.exec(l))) return { t: 'h' + m[1].replace(/[^#]/g, '').length, mk: m[1], c: m[2] };
    if ((m = /^(-# )(.*)$/.exec(l))) return { t: 'sub', mk: m[1], c: m[2] };
    if ((m = /^(\s*[*+\-.~=] )(.*)$/.exec(l))) return { t: 'li', mk: m[1], c: m[2] };
    if ((m = /^((?:!>|\?>|>>|%>|>) ?)(.*)$/.exec(l))) return { t: 'q', mk: m[1], c: m[2] };
    return { t: 'p', mk: '', c: l };
  }
  function renderRich(root, value, caret) {
    root.textContent = '';
    var pos = 0;
    value.split('\n').forEach(function (ln) {
      var div = document.createElement('div'), info = lineInfo(ln), on = caret != null && caret >= pos && caret <= pos + ln.length, base = pos + info.mk.length;
      div.className = 'vl vl-' + info.t + (on ? ' on' : '');
      if (info.mk) {
        var mk = document.createElement('span');
        if (on) { mk.className = 'vm on'; mk.textContent = info.mk; }
        else { mk.className = 'vm'; mk.contentEditable = 'false'; mk.dataset.raw = info.mk; if (info.t === 'li') mk.textContent = '\u2022'; }
        div.append(mk);
      }
      var at = 0;
      tokens(info.c).forEach(function (tk) {
        if (tk.s > at) div.append(document.createTextNode(info.c.slice(at, tk.s)));
        var sp = document.createElement('span'), touch = on && caret >= base + tk.s && caret <= base + tk.e;
        if (touch) { sp.className = 'vt on'; sp.innerHTML = H.hl(tk.raw); }
        else { sp.className = 'vt'; sp.contentEditable = 'false'; sp.dataset.raw = tk.raw; sp.innerHTML = tk.html; }
        div.append(sp); at = tk.e;
      });
      if (at < info.c.length) div.append(document.createTextNode(info.c.slice(at)));
      if (!ln) div.append(document.createElement('br'));
      root.append(div); pos += ln.length + 1;
    });
    try { window.HNKeydown.fix(root); } catch (e) { /* colors stay */ }
  }
  function nodeText(n) {
    if (n.nodeType === 3) return n.nodeValue;
    if (n.nodeType !== 1 || n.nodeName === 'BR') return '';
    if (n.dataset && n.dataset.raw != null) return n.dataset.raw;
    var t = ''; n.childNodes.forEach(function (c) { t += nodeText(c); }); return t;
  }
  var serial = function (root) { return Array.from(root.childNodes).map(nodeText).join('\n'); };
  function rawPos(root, node, off) {          // a spot in the editor, as a position in the raw text
    var pos = 0, kids = Array.from(root.childNodes), k;
    if (node === root) { for (k = 0; k < off && k < kids.length; k++) pos += nodeText(kids[k]).length + 1; return pos; }
    for (k = 0; k < kids.length; k++) {
      var ln = kids[k];
      if (ln === node || ln.contains(node)) {
        var n = 0, done = false;
        (function walk(x) {
          if (done) return;
          if (x === node) { if (x.nodeType === 3) n += off; else for (var q = 0; q < off; q++) n += nodeText(x.childNodes[q]).length; done = true; return; }
          if (x.nodeType === 3) { n += x.nodeValue.length; return; }
          if (x.dataset && x.dataset.raw != null) { n += x.dataset.raw.length; if (x.contains(node)) done = true; return; }
          x.childNodes.forEach(walk);
        })(ln);
        return pos + n;
      }
      pos += nodeText(ln).length + 1;
    }
    return pos;
  }
  function pointFor(root, off) {
    var kids = Array.from(root.childNodes), pos = 0;
    for (var k = 0; k < kids.length; k++) {
      var ln = kids[k], len = nodeText(ln).length;
      if (off <= pos + len || k === kids.length - 1) {
        var col = Math.max(0, Math.min(len, off - pos)), acc = 0, hit = null;
        (function walk(x) {
          if (hit) return;
          if (x.nodeType === 3) { var L = x.nodeValue.length; if (col <= acc + L) hit = [x, col - acc]; else acc += L; return; }
          if (x.nodeType !== 1 || x.nodeName === 'BR') return;
          if (x.dataset && x.dataset.raw != null) { var R2 = x.dataset.raw.length, par = x.parentNode, ix = Array.prototype.indexOf.call(par.childNodes, x); if (col <= acc) hit = [par, ix]; else if (col <= acc + R2) hit = [par, ix + 1]; else acc += R2; return; }
          x.childNodes.forEach(walk);
        })(ln);
        return hit || [ln, ln.childNodes.length && ln.lastChild.nodeName !== 'BR' ? ln.childNodes.length : 0];
      }
      pos += len + 1;
    }
    return [root, 0];
  }
  function setRaw(root, a, b) {
    var s = window.getSelection(), r = document.createRange(), p = pointFor(root, a), q = b == null || b === a ? p : pointFor(root, b);
    r.setStart(p[0], p[1]); r.setEnd(q[0], q[1]); s.removeAllRanges(); s.addRange(r);
  }
  function rawSel() {                          // [start, end] in the open rich block, or null
    if (!R) return null; var s = window.getSelection(); if (!s.rangeCount || !R.root.contains(s.anchorNode)) return null;
    var a = rawPos(R.root, s.anchorNode, s.anchorOffset), b = rawPos(R.root, s.focusNode, s.focusOffset); return [Math.min(a, b), Math.max(a, b), b];
  }
  function sigOf(value, c) {                   // which line and which piece is open right now
    var pos = 0, lines = value.split('\n');
    for (var k = 0; k < lines.length; k++) {
      if (c >= pos && c <= pos + lines[k].length) {
        var info = lineInfo(lines[k]), base = pos + info.mk.length, t = tokens(info.c).filter(function (x) { return c >= base + x.s && c <= base + x.e; })[0];
        return k + ':' + (t ? t.s : -1);
      }
      pos += lines[k].length + 1;
    }
    return '';
  }
  function pushHist(v, c, merge) {
    var h = R.hist; if (h.i < h.l.length - 1) h.l.length = h.i + 1;
    if (merge && h.l.length > 1 && Date.now() - h.t < 700) h.l[h.l.length - 1] = { v: v, c: c }; else { h.l.push({ v: v, c: c }); h.i = h.l.length - 1; }
    h.t = Date.now();
  }
  function apply(value, c, hist) {             // one edit: save it, show it, put the caret back
    if (hist !== false) pushHist(value, c, hist === 'merge');
    var cur = R; R.value = value;
    if (!commit(value, R.tail, c)) return;     // the block split or merged: drawAll opened the right one
    if (R !== cur) return;
    renderRich(R.root, value, c); R.sig = sigOf(value, c); setRaw(R.root, c);
  }
  function undo(dir) {
    var h = R.hist, k = h.i + dir; if (k < 0 || k >= h.l.length) return; h.i = k; h.t = 0;
    var e = h.l[k]; apply(e.v, e.c, false);
  }
  function openBlock(el, i, caret, selEnd) { if (!forceRaw && !locked() && simple(textOf(i))) openRich(el, i, caret, selEnd); else openRaw(el, i, caret, selEnd); }
  function openRich(el, i, caret, selEnd) {
    var text = textOf(i), value = text.replace(/\n+$/, ''), root;
    el.className = 'vb open rich'; el.dataset.i = i;
    el.innerHTML = '<div id="vrich" class="vrich kd-out" contenteditable="true" spellcheck="false" role="textbox" aria-multiline="true" aria-label="This block"></div>';
    root = el.firstChild;
    var c = Math.max(0, Math.min(value.length, caret == null ? value.length : caret));
    R = { root: root, el: el, value: value, tail: (text.match(/\n*$/) || [''])[0].length, sig: '', composing: false, hist: { l: [{ v: value, c: c }], i: 0, t: 0 } };
    renderRich(root, value, c); R.sig = sigOf(value, c);
    root.focus({ preventScroll: true }); setRaw(root, c, selEnd == null ? null : Math.min(value.length, selEnd));
    wireRich(root);
    var r = el.getBoundingClientRect(), host = box.closest('.read'); if (host) { var hr = host.getBoundingClientRect(); if (r.bottom > hr.bottom - 20) host.scrollTop += r.bottom - hr.bottom + 60; else if (r.top < hr.top + 10) host.scrollTop -= hr.top - r.top + 40; }
    active = i; lastBlock = i;
  }
  function insertRaw(ins, a, b) { var v = R.value; apply(v.slice(0, a) + ins + v.slice(b), a + ins.length, true); }
  function wireRich(root) {
    var token = R;
    var sync = function () { if (R !== token || R.composing) return; var sl = rawSel(); var v = serial(root); apply(v, sl ? sl[2] : v.length, 'merge'); };
    root.addEventListener('input', sync);
    root.addEventListener('compositionstart', function () { R.composing = true; });
    root.addEventListener('compositionend', function () { R.composing = false; sync(); });
    root.addEventListener('beforeinput', function (e) {
      if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
        e.preventDefault(); var sl = rawSel(); if (!sl) return; var v = R.value, ls = v.lastIndexOf('\n', sl[0] - 1) + 1, le = v.indexOf('\n', sl[0]); le = le < 0 ? v.length : le;
        var line = v.slice(ls, le), info = lineInfo(line), ins = '\n';
        if (info.t === 'li' || info.t === 'q') {
          if (!info.c.trim() && sl[0] >= ls + info.mk.length) { apply(v.slice(0, ls) + v.slice(le), ls, true); return; }       // Enter on an empty bullet ends the list
          ins = '\n' + info.mk + (/^\[[ xX]\] /.test(info.c) ? '[ ] ' : '');
        }
        insertRaw(ins, sl[0], sl[1]);
      } else if (e.inputType === 'historyUndo') { e.preventDefault(); undo(-1); }
      else if (e.inputType === 'historyRedo') { e.preventDefault(); undo(1); }
    });
    root.addEventListener('paste', function (e) { e.preventDefault(); var t = (e.clipboardData || window.clipboardData).getData('text/plain').replace(/\r\n?/g, '\n'), sl = rawSel(); if (sl && t) insertRaw(t, sl[0], sl[1]); });
    root.addEventListener('drop', function (e) { e.preventDefault(); });
    root.addEventListener('keydown', function (e) {
      if (e.isComposing) return;
      var sl = rawSel(), mod = e.metaKey || e.ctrlKey, k = e.key.toLowerCase();
      if (e.key === 'Escape') { e.preventDefault(); if (sl) lastCaret = starts[active] + sl[0]; active = -1; drawAll(); return; }
      if (mod && !e.altKey && sl && (k === 'b' || k === 'i')) { e.preventDefault(); var m = k === 'b' ? '**' : '*', v = R.value, mid = v.slice(sl[0], sl[1]) || 'text'; apply(v.slice(0, sl[0]) + m + mid + m + v.slice(sl[1]), sl[0] + m.length + mid.length + m.length, true); return; }
      if (mod && k === 'z') { e.preventDefault(); undo(e.shiftKey ? 1 : -1); return; }
      if (mod && k === 'y') { e.preventDefault(); undo(1); return; }
      if (!sl || sl[0] !== sl[1] || mod || e.altKey || e.shiftKey) return;
      var c = sl[0], v2 = R.value, rects = function () { var s = window.getSelection(), rg = s.getRangeAt(0), rc = rg.getClientRects()[0]; return rc || null; };
      if (e.key === 'ArrowUp' && active > 0) {
        var first = root.firstChild, rc = rects(), lh = parseFloat(getComputedStyle(first).lineHeight) || 24;
        if (!rc || rc.top - first.getBoundingClientRect().top < lh * 0.9 + 4) { e.preventDefault(); goBlock(active - 1, 'end'); }
      } else if (e.key === 'ArrowDown' && active < starts.length - 1) {
        var last = root.lastChild, rc2 = rects(), lh2 = parseFloat(getComputedStyle(last).lineHeight) || 24;
        if (!rc2 || last.getBoundingClientRect().bottom - rc2.bottom < lh2 * 0.9 + 4) { e.preventDefault(); goBlock(active + 1, 'start'); }
      } else if (e.key === 'ArrowLeft' && c === 0 && active > 0) { e.preventDefault(); goBlock(active - 1, 'end'); }
      else if (e.key === 'ArrowRight' && c === v2.length && active < starts.length - 1) { e.preventDefault(); goBlock(active + 1, 'start'); }
      else if (e.key === 'Backspace' && c === 0 && active > 0) { e.preventDefault(); joinUp(); }
    });
  }
  // moving the caret decides which piece is open
  function onSelection() {
    if (!R || R.composing) return; var sl = rawSel(); if (!sl || sl[0] !== sl[1]) return;
    var sig = sigOf(R.value, sl[0]); lastCaret = starts[active] + sl[0];
    if (sig === R.sig) return;
    R.sig = sig; renderRich(R.root, R.value, sl[0]); setRaw(R.root, sl[0]);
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
    ta.addEventListener('input', function () { typed(ta, pre); });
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
  // the shared part of every edit: put the block's new text back into the note and, if the block split or merged, open the right one
  function commit(value, tailN, caretInBlock) {
    var i = active, r = rng(i), caretAbs = r[0] + caretInBlock;
    var vNl = (value.match(/\n*$/) || [''])[0].length, whole = value + '\n'.repeat(Math.max(0, tailN - vNl));
    note.body = note.body.slice(0, r[0]) + whole + note.body.slice(r[1]);
    H.touch(note); H.count(); lastCaret = caretAbs;
    clearTimeout(listT); listT = setTimeout(function () { H.drawList(); if (H.obs()) H.drawRside(); }, 500);
    var ns = segment(note.body), ref = caretAbs === r[0] + whole.length && caretAbs > r[0] ? caretAbs - 1 : caretAbs, j = blockAt(ref, ns);   // a caret at the very end of what was typed stays with it
    var same = ns.length === starts.length && ns.slice(0, i + 1).every(function (v, k) { return v === starts[k]; }) && j === i;
    if (same) { starts = ns; return true; }            // the usual case: just typing, nothing else moves
    starts = ns; drawAll(j, caretAbs - ns[j]); return false;
  }
  function typed(ta, pre) { if (commit(ta.value, +ta.dataset.tail || 0, ta.selectionStart)) paint(ta, pre); }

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
    return map[k - 1] == null ? text.replace(/\s+$/, '').length : map[k - 1] + 1;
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
  // for the [[ suggestions: the open block's text, the caret in it, a way to change it, and where the caret is on screen
  function blockText() { var ta = vbody(); if (ta) return ta.value; return R ? R.value : null; }
  function blockCaret() { var ta = vbody(); if (ta) return ta.selectionStart; var sl = rawSel(); return sl ? sl[0] : null; }
  function blockReplace(a, b, ins) { var ta = vbody(); if (ta) { ta.focus(); ta.setRangeText(ins, a, b, 'end'); ta.dispatchEvent(new Event('input', { bubbles: true })); } else if (R) insertRaw(ins, a, b); }
  function caretRect() { var ta = vbody(); if (ta) { var r = ta.getBoundingClientRect(); return { x: r.left + 20, y: r.top + 24 }; } var s = window.getSelection(); if (!s.rangeCount) return null; var rc = s.getRangeAt(0).getClientRects()[0] || (s.anchorNode && s.anchorNode.nodeType === 1 ? s.anchorNode.getBoundingClientRect() : s.anchorNode && s.anchorNode.parentElement.getBoundingClientRect()); return rc ? { x: rc.left, y: rc.bottom } : null; }
  function caretAbs() { var ta = vbody(); if (ta) return starts[active] + ta.selectionStart; var sl = rawSel(); return sl ? starts[active] + sl[0] : lastCaret; }
  function selAbs() { var ta = vbody(); if (ta) return [starts[active] + ta.selectionStart, starts[active] + ta.selectionEnd]; var sl = rawSel(); return sl ? [starts[active] + sl[0], starts[active] + sl[1]] : [lastCaret, lastCaret]; }
  function vbody() { return document.getElementById('vbody'); }
  function textarea() {
    var ta = vbody(); if (ta) return ta;
    if (!box || !note || locked()) return null;
    forceRaw = true;      // the toolbar types into plain text, so this block stays as raw text until you leave it
    try {
      if (R) { var sl = rawSel() || [R.value.length, R.value.length]; var i0 = active; drawAll(i0, sl[0], sl[1]); }
      else { var i = Math.min(Math.max(0, blockAt(lastCaret)), starts.length - 1); drawAll(i, Math.max(0, lastCaret - starts[i])); }
    } finally { forceRaw = false; }
    return vbody();
  }
  function goto(pos, len) { if (!box) return; var i = blockAt(pos); drawAll(i, pos - starts[i], pos - starts[i] + (len || 0)); var el = box.querySelector('.vb.open'); if (el) el.scrollIntoView({ block: 'center' }); }
  // the text was changed from outside (a live note, a drawing added...): same block stays open and the caret moves with the words
  function replace(n, text, ops, caret) {
    if (n !== note || !box) return;
    var ae = document.activeElement, had = !!(ae && (ae.id === 'vbody' || ae.id === 'vrich')), abs = lastCaret;
    if (had) abs = caretAbs();
    if (ops && window.HNOT) abs = window.HNOT.mapPos(abs, ops, false);
    if (caret != null) abs = caret;
    starts = segment(note.body); abs = Math.max(0, Math.min(abs, note.body.length)); lastCaret = abs; if (active >= starts.length) active = starts.length - 1;
    var j = blockAt(abs); if (had || caret != null) drawAll(j, abs - starts[j]); else drawAll(active >= 0 ? Math.min(active, starts.length - 1) : undefined, active >= 0 ? abs - starts[Math.min(active, starts.length - 1)] : 0);
    H.count();
  }
  function refreshLock() { if (!box || !note) return; var ta = vbody(); if (ta) ta.readOnly = locked(); if (R) R.root.contentEditable = locked() ? 'false' : 'true'; box.querySelectorAll('.vb').forEach(function (e) { e.classList.toggle('locked', locked()); }); }

  function start() {
    H = window.Humidnotes; if (!H || !H.dialog || !window.HNKeydown) return;
    window.HNVisual = { mount: mount, textarea: textarea, goto: goto, replace: replace, refreshLock: refreshLock, caretAbs: caretAbs, selAbs: selAbs, blockText: blockText, blockCaret: blockCaret, blockReplace: blockReplace, caretRect: caretRect };
    document.addEventListener('selectionchange', onSelection);
    if (H.state().ui.mode === 'visual') H.drawPage();
  }
  if (window.Humidnotes) start(); else document.addEventListener('hn-ready', start);
})();
