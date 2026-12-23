// Humidnotes drawing (Unlicense / CC0). Two ways to draw in a note:
//   Draw a block: a little drawing sits in the text like a picture. It is kept in the note as one line, @@sketch="640x400 grid|p,e11d48,3,10 20 12 22 ...".
//   Draw on the note: ink over the whole page, with Keydown's own inks. It is kept as Keydown's @@ink line, so it shows in every Keydown app.
// Both travel with the note: they are saved, synced, shared live and kept in the version history like the words.
(function () {
  'use strict';
  var H = null, NS = 'http://www.w3.org/2000/svg';
  var COLORS = ['#111827', '#e11d48', '#f97316', '#eab308', '#22c55e', '#06b6d4', '#3b82f6', '#8b5cf6', '#ec4899', '#ffffff', '#6b7280', '#92400e'];
  var SIZES = [['Fine', 2], ['Medium', 4], ['Bold', 8]];
  var PAPERS = [['clear', 'Clear'], ['light', 'Paper'], ['dark', 'Dark'], ['lined', 'Lined'], ['grid', 'Grid'], ['dots', 'Dots']];
  var CANVAS = [['Short', 640, 260], ['Medium', 640, 400], ['Tall', 640, 640], ['Wide', 960, 420]];
  var LINE = /^@@sketch="([^"\n]*)"[ \t]*$/;

  // ---------- the line in the note <-> strokes ----------
  function parse(src) {
    var parts = String(src).split('|'), head = /^(\d{2,4})x(\d{2,4})(?: ([a-z]+))?$/.exec(parts[0] || '');
    if (!head) return null;
    var strokes = [];
    parts.slice(1).forEach(function (p) {
      var q = p.split(','); if (q.length < 4 || !/^[pm]$/.test(q[0]) || !/^[0-9a-f]{6}$/i.test(q[1])) return;
      var n = q.slice(3).join(',').trim().split(/\s+/).map(Number), pts = [];
      for (var i = 0; i + 1 < n.length; i += 2) if (isFinite(n[i]) && isFinite(n[i + 1])) pts.push([n[i], n[i + 1]]);
      if (pts.length) strokes.push({ t: q[0], c: '#' + q[1].toLowerCase(), w: Math.max(1, Math.min(60, +q[2] || 3)), p: pts });
    });
    return { w: +head[1], h: +head[2], paper: head[3] || 'light', strokes: strokes };
  }
  function line(d) {
    return '@@sketch="' + d.w + 'x' + d.h + ' ' + d.paper + d.strokes.map(function (s) { return '|' + s.t + ',' + s.c.slice(1) + ',' + s.w + ',' + s.p.map(function (q) { return Math.round(q[0]) + ' ' + Math.round(q[1]); }).join(' '); }).join('') + '"';
  }
  function pathOf(pts) {
    if (pts.length === 1) return 'M' + pts[0][0] + ' ' + pts[0][1] + 'l0.1 0';
    var d = 'M' + pts[0][0] + ' ' + pts[0][1];
    for (var i = 1; i < pts.length - 1; i++) d += 'Q' + pts[i][0] + ' ' + pts[i][1] + ' ' + (pts[i][0] + pts[i + 1][0]) / 2 + ' ' + (pts[i][1] + pts[i + 1][1]) / 2;
    var l = pts[pts.length - 1]; return d + 'L' + l[0] + ' ' + l[1];
  }
  var uidn = 0;
  function svg(d, live) {
    var id = 'sk' + (++uidn), W = d.w, Hh = d.h, bg = '';
    if (d.paper === 'light') bg = '<rect width="' + W + '" height="' + Hh + '" fill="#fbfaf6"/>';
    else if (d.paper === 'dark') bg = '<rect width="' + W + '" height="' + Hh + '" fill="#1c2029"/>';
    else if (d.paper === 'lined' || d.paper === 'grid' || d.paper === 'dots') {
      var line = '#7f8aa033', sz = d.paper === 'lined' ? 32 : 28;
      bg = '<rect width="' + W + '" height="' + Hh + '" fill="#fbfaf6"/>' + (d.paper === 'dots'
        ? '<defs><pattern id="' + id + 'p" width="' + sz + '" height="' + sz + '" patternUnits="userSpaceOnUse"><circle cx="2" cy="2" r="1.4" fill="#7f8aa0aa"/></pattern></defs><rect width="' + W + '" height="' + Hh + '" fill="url(#' + id + 'p)"/>'
        : '<defs><pattern id="' + id + 'p" width="' + sz + '" height="' + sz + '" patternUnits="userSpaceOnUse"><path d="M0 ' + sz + 'H' + sz + (d.paper === 'grid' ? 'M' + sz + ' 0V' + sz : '') + '" fill="none" stroke="#6b7a9a55" stroke-width="1"/></pattern></defs><rect width="' + W + '" height="' + Hh + '" fill="url(#' + id + 'p)"/>');
    }
    var body = d.strokes.map(function (s, i) {
      return '<path data-i="' + i + '" d="' + pathOf(s.p) + '" fill="none" stroke="' + s.c + '" stroke-width="' + (s.t === 'm' ? s.w * 3.2 : s.w) + '" stroke-linecap="round" stroke-linejoin="round"' + (s.t === 'm' ? ' stroke-opacity=".38"' : '') + '/>';
    }).join('');
    return '<svg xmlns="' + NS + '" viewBox="0 0 ' + W + ' ' + Hh + '" width="' + W + '" height="' + Hh + '" preserveAspectRatio="xMidYMid meet" role="img" aria-label="Drawing">' + bg + '<g id="' + id + 'g">' + body + '</g></svg>';
  }

  // ---------- showing drawings in the read pane ----------
  var PH = /\u27e6sketch(\d+)\u27e7/;
  function wrapRender() {
    var K = window.HNKeydown; if (!K || K.__sk) return; K.__sk = 1;
    var r0 = K.render;
    K.render = function (text, o) {
      var found = [], t = String(text).split('\n').map(function (l) { var m = LINE.exec(l); if (!m) return l; var d = parse(m[1]); if (!d) return l; found.push(d); return '\u27e6sketch' + (found.length - 1) + '\u27e7'; }).join('\n');
      return r0.call(K, t, o).then(function (out) {
        if (!found.length) return out;
        var w = document.createTreeWalker(out, NodeFilter.SHOW_TEXT), hits = [], n;
        while ((n = w.nextNode())) if (PH.test(n.nodeValue)) hits.push(n);
        hits.forEach(function (tn) {
          var i = +PH.exec(tn.nodeValue)[1], d = found[i]; if (!d) return;
          var fig = document.createElement('figure'); fig.className = 'hn-sk'; fig.dataset.sk = i; fig.style.maxWidth = d.w + 'px';
          fig.innerHTML = svg(d) + '<button type="button" class="hn-sk-edit" data-sk="' + i + '" title="Edit this drawing" aria-label="Edit this drawing">' + H.ico('pen', 15) + '</button>';
          var host = tn.parentElement; if (host && host.localName === 'p' && host.textContent.trim() === tn.nodeValue.trim()) host.replaceWith(fig); else tn.replaceWith(fig);
        });
        return out;
      });
    };
  }

  // ---------- finding and changing the drawing lines in a note ----------
  function sketchLines(body) { var out = [], pos = 0; body.split('\n').forEach(function (l) { var m = LINE.exec(l); if (m && parse(m[1])) out.push({ at: pos, len: l.length, d: parse(m[1]) }); pos += l.length + 1; }); return out; }
  function setBody(n, text, caret) {
    var ta = document.getElementById('body');
    if (H.state().ui.mode === 'visual' && window.HNVisual && H.isOpen(n.id)) { n.body = text; H.touch(n); window.HNVisual.replace(n, text, null, null); return; }
    if (ta && H.isOpen(n.id)) { ta.value = text; ta.dispatchEvent(new Event('input', { bubbles: true })); if (caret != null) { ta.focus(); ta.setSelectionRange(caret, caret); } }
    else { n.body = text; H.touch(n); H.drawAll(); }
  }

  // ---------- the drawing window ----------
  function edit(n, which) {                      // which: index of an existing drawing in this note, or -1 for a new one at the caret
    var lines = sketchLines(n.body), cur = which >= 0 ? lines[which] : null;
    var d = cur ? JSON.parse(JSON.stringify(cur.d)) : { w: 640, h: 400, paper: 'light', strokes: [] };
    var startPaper = d.paper, tool = 'p', color = '#111827', size = 4, undo = [], redo = [], drawing = null;
    var ov = document.createElement('div'); ov.className = 'hn-skwin'; ov.setAttribute('role', 'dialog'); ov.setAttribute('aria-label', 'Drawing');
    var sw = COLORS.map(function (c, i) { return '<button class="sw' + (i === 0 ? ' on' : '') + '" data-c="' + c + '" style="--c:' + c + '" aria-label="Color ' + c + '"></button>'; }).join('');
    ov.innerHTML = '<div class="hn-skbar"><button class="btn" data-k="cancel">Cancel</button><b>' + (cur ? 'Edit drawing' : 'New drawing') + '</b><span class="gap"></span>' +
      '<button class="ib" data-k="undo" title="Undo (Ctrl+Z)" aria-label="Undo">' + H.ico('undo') + '</button><button class="ib" data-k="redo" title="Redo (Ctrl+Shift+Z)" aria-label="Redo">' + H.ico('redo') + '</button><button class="btn warn sm" data-k="clear">Clear</button><button class="btn solid" data-k="done">Done</button></div>' +
      '<div class="hn-sktools"><div class="seg"><button data-t="p" class="on" title="Pen" aria-label="Pen">' + H.ico('pen', 17) + '</button><button data-t="m" title="Highlighter" aria-label="Highlighter">' + H.ico('marker', 17) + '</button><button data-t="e" title="Eraser: touch a line to remove it" aria-label="Eraser">' + H.ico('eraser', 17) + '</button></div>' +
      '<div class="swatches">' + sw + '<label class="sw more" title="Any color"><input type="color" value="#111827" aria-label="Pick a color"></label></div>' +
      '<div class="seg">' + SIZES.map(function (z, i) { return '<button data-s="' + z[1] + '" class="' + (i === 1 ? 'on' : '') + '" title="' + z[0] + '"><i style="width:' + (z[1] + 4) + 'px;height:' + (z[1] + 4) + 'px"></i></button>'; }).join('') + '</div>' +
      '<select class="hn-sel" data-k="paper" aria-label="Paper">' + PAPERS.map(function (p) { return '<option value="' + p[0] + '"' + (p[0] === d.paper ? ' selected' : '') + '>' + p[1] + '</option>'; }).join('') + '</select>' +
      '<select class="hn-sel" data-k="size" aria-label="Size of the drawing">' + CANVAS.map(function (c, i) { return '<option value="' + i + '"' + (c[1] === d.w && c[2] === d.h ? ' selected' : '') + '>' + c[0] + ' ' + c[1] + 'x' + c[2] + '</option>'; }).join('') + (CANVAS.some(function (c) { return c[1] === d.w && c[2] === d.h; }) ? '' : '<option value="-1" selected>Custom ' + d.w + 'x' + d.h + '</option>') + '</select></div>' +
      '<div class="hn-skstage"><div class="hn-skpage" id="hn-skpage"></div></div>';
    document.body.append(ov);
    var page = ov.querySelector('#hn-skpage'), svgEl, g;
    function mount() {
      page.innerHTML = svg(d); svgEl = page.firstChild; g = svgEl.lastChild; svgEl.style.touchAction = 'none'; svgEl.style.cursor = tool === 'e' ? 'cell' : 'crosshair';
      svgEl.addEventListener('pointerdown', down); svgEl.addEventListener('pointermove', move); svgEl.addEventListener('pointerup', up); svgEl.addEventListener('pointercancel', up);
    }
    function redraw() { var keep = svgEl.style.cursor; page.innerHTML = svg(d); svgEl = page.firstChild; g = svgEl.lastChild; svgEl.style.touchAction = 'none'; svgEl.style.cursor = keep; ['pointerdown:down', 'pointermove:move', 'pointerup:up', 'pointercancel:up'].forEach(function (s) { svgEl.addEventListener(s.split(':')[0], { down: down, move: move, up: up }[s.split(':')[1]]); }); }
    var pt = function (e) { var r = svgEl.getBoundingClientRect(); return [Math.max(0, Math.min(d.w, (e.clientX - r.left) * d.w / r.width)), Math.max(0, Math.min(d.h, (e.clientY - r.top) * d.h / r.height))]; };
    function hit(p) {      // the stroke closest to a point (within a few pixels)
      var best = -1, bd = 10 * 10;
      d.strokes.forEach(function (s, i) { var r = (s.t === 'm' ? s.w * 1.6 : s.w / 2) + 6; for (var k = 0; k < s.p.length; k++) { var a = s.p[k], b = s.p[k + 1] || a, dx = b[0] - a[0], dy = b[1] - a[1], l = dx * dx + dy * dy, u = l ? Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / l)) : 0, x = a[0] + u * dx - p[0], y = a[1] + u * dy - p[1], q = x * x + y * y; if (q < r * r && q < bd + r * r) { best = i; bd = q; } } });
      return best;
    }
    var erased = [];
    function down(e) {
      if (e.button > 0) return; e.preventDefault(); svgEl.setPointerCapture(e.pointerId);
      var p = pt(e);
      if (tool === 'e') { erased = []; drawing = { erase: true }; eraseAt(p); return; }
      var s = { t: tool, c: color, w: size, p: [p] }; drawing = { s: s, el: document.createElementNS(NS, 'path'), last: p };
      var el = drawing.el; el.setAttribute('fill', 'none'); el.setAttribute('stroke', color); el.setAttribute('stroke-width', tool === 'm' ? size * 3.2 : size); el.setAttribute('stroke-linecap', 'round'); el.setAttribute('stroke-linejoin', 'round'); if (tool === 'm') el.setAttribute('stroke-opacity', '.38');
      el.setAttribute('d', pathOf([p])); g.append(el);
    }
    function eraseAt(p) { var i = hit(p); if (i >= 0) { erased.push({ i: i, s: d.strokes[i] }); d.strokes.splice(i, 1); redraw(); } }
    function move(e) {
      if (!drawing) return; e.preventDefault();
      if (drawing.erase) { eraseAt(pt(e)); return; }
      var evs = e.getCoalescedEvents ? e.getCoalescedEvents() : [e]; if (!evs.length) evs = [e];
      evs.forEach(function (ev) { var p = pt(ev), l = drawing.last; if (Math.abs(p[0] - l[0]) + Math.abs(p[1] - l[1]) >= 1.6) { drawing.s.p.push(p); drawing.last = p; } });
      drawing.el.setAttribute('d', pathOf(drawing.s.p));
    }
    function up() {
      if (!drawing) return;
      if (drawing.erase) { if (erased.length) { undo.push({ del: erased }); redo = []; } erased = []; }
      else { var s = drawing.s; if (s.p.length === 1) s.p.push([s.p[0][0] + 0.1, s.p[0][1]]); d.strokes.push(s); undo.push({ add: s }); redo = []; }
      drawing = null; btns();
    }
    function doUndo() { var a = undo.pop(); if (!a) return; if (a.add) d.strokes.splice(d.strokes.lastIndexOf(a.add), 1); else if (a.del) a.del.slice().reverse().forEach(function (x) { d.strokes.splice(Math.min(x.i, d.strokes.length), 0, x.s); }); else if (a.clear) d.strokes = a.clear.slice(); redo.push(a); redraw(); btns(); }
    function doRedo() { var a = redo.pop(); if (!a) return; if (a.add) d.strokes.push(a.add); else if (a.del) a.del.forEach(function (x) { var i = d.strokes.indexOf(x.s); if (i >= 0) d.strokes.splice(i, 1); }); else if (a.clear) d.strokes = []; undo.push(a); redraw(); btns(); }
    function btns() { ov.querySelector('[data-k=undo]').disabled = !undo.length; ov.querySelector('[data-k=redo]').disabled = !redo.length; }
    function close() { document.removeEventListener('keydown', key, true); ov.remove(); }
    function done() {
      var text = n.body, l = line(d);
      if (!d.strokes.length && !cur) { close(); return; }
      if (cur) { var all = sketchLines(text), c = all[which]; text = text.slice(0, c.at) + l + text.slice(c.at + c.len); setBody(n, text); }
      else {
        var ta = document.getElementById('body'), vis = H.state().ui.mode === 'visual' && window.HNVisual, at = vis ? window.HNVisual.caretAbs() : ta && H.isOpen(n.id) ? ta.selectionEnd : text.length; at = Math.max(0, Math.min(at, text.length));
        var ls = text.lastIndexOf('\n', at - 1) + 1, le = text.indexOf('\n', at); if (le < 0) le = text.length;
        var onBlank = !text.slice(ls, le).trim(), ins = onBlank ? l : '\n\n' + l + '\n', pos = onBlank ? ls : le;
        text = text.slice(0, pos) + ins + (onBlank ? '' : '') + text.slice(pos + (onBlank ? (le - ls) : 0)); setBody(n, text, pos + ins.length);
      }
      close(); H.toast(cur ? 'Drawing saved!' : 'Drawing added!');
    }
    function key(e) {
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); cancel(); return; }
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'z') { e.preventDefault(); e.stopPropagation(); if (e.shiftKey) doRedo(); else doUndo(); }
    }
    function cancel() { if ((undo.length || d.paper !== startPaper) && !confirm('Leave without keeping this drawing?')) return; close(); }
    document.addEventListener('keydown', key, true);
    ov.addEventListener('click', function (e) {
      var b = e.target.closest('button'); if (!b) return;
      if (b.dataset.k === 'cancel') cancel(); else if (b.dataset.k === 'done') done(); else if (b.dataset.k === 'undo') doUndo(); else if (b.dataset.k === 'redo') doRedo();
      else if (b.dataset.k === 'clear') { if (d.strokes.length) { undo.push({ clear: d.strokes.slice() }); redo = []; d.strokes = []; redraw(); btns(); } }
      else if (b.dataset.t) { tool = b.dataset.t; ov.querySelectorAll('[data-t]').forEach(function (x) { x.classList.toggle('on', x === b); }); svgEl.style.cursor = tool === 'e' ? 'cell' : 'crosshair'; }
      else if (b.dataset.c) { color = b.dataset.c; if (tool === 'e') ov.querySelector('[data-t=p]').click(); ov.querySelectorAll('.sw[data-c]').forEach(function (x) { x.classList.toggle('on', x === b); }); }
      else if (b.dataset.s) { size = +b.dataset.s; ov.querySelectorAll('[data-s]').forEach(function (x) { x.classList.toggle('on', x === b); }); }
    });
    ov.addEventListener('input', function (e) { if (e.target.type === 'color') { color = e.target.value; if (tool === 'e') ov.querySelector('[data-t=p]').click(); ov.querySelectorAll('.sw[data-c]').forEach(function (x) { x.classList.remove('on'); }); } });
    ov.addEventListener('change', function (e) {
      var t = e.target; if (t.dataset.k === 'paper') { d.paper = t.value; redraw(); }
      else if (t.dataset.k === 'size' && +t.value >= 0) { var c = CANVAS[+t.value]; d.w = c[1]; d.h = c[2]; d.strokes.forEach(function (s) { s.p = s.p.map(function (q) { return [Math.min(q[0], d.w), Math.min(q[1], d.h)]; }); }); redraw(); }
    });
    mount(); btns();
  }

  // ---------- draw on the note: ink over the whole page, Keydown's own inks ----------
  function drawOn(n) {
    var S = H.state();
    if (!window.AnnotateInk) { H.toast('Keydown is still loading. Try again in a moment!'); return; }
    if (S.ui.mode !== 'view') { S.ui.mode = 'view'; H.save(); H.drawPage(); }
    var wait = 0;
    (function go() {
      var read = document.getElementById('read'), has = read && read.querySelector('.kd-out, p, h1, h2, ul, pre, figure, svg');
      if (!read || (!has && ++wait < 25)) { setTimeout(go, 80); return; }
      read.style.position = 'relative'; read.classList.add('hn-inking');
      window.AnnotateInk.start(read, { onStop: function () {
        read.classList.remove('hn-inking');
        var layer = read.querySelector('svg.an-ink-layer'), list = layer ? window.AnnotateInk.strokesOf(layer) : [];
        var keep = n.body.split('\n').filter(function (l) { return !/^@@ink="strokes='/.test(l); }).join('\n').replace(/\s+$/, '');
        var next = list.length ? keep + '\n\n@@ink="strokes=\'' + list.map(function (k) { return k.t + ':' + k.c + ':' + k.w + ':' + k.d; }).join('|') + '\'"\n' : keep + '\n';
        if (next !== n.body) { n.body = next; H.touch(n); H.drawAll(); H.toast(list.length ? 'Ink saved on this note!' : 'Ink removed'); }
        else H.drawRead();
      } });
    })();
  }

  function menu(anchor) {
    var n = H.note(H.state().ui.sel); if (!n || n.trashed) return;
    var ta = document.getElementById('body'), lines = sketchLines(n.body), at = H.state().ui.mode === 'visual' && window.HNVisual ? window.HNVisual.caretAbs() : ta ? ta.selectionStart : -1, near = lines.findIndex(function (l) { return at >= l.at && at <= l.at + l.len; });
    H.pop(anchor, '<div class="cap">Draw in this note</div><button class="mi" data-a="block"><span class="ico">' + H.ico('image', 16) + '</span>Draw a block here<span class="sub">a drawing in the text</span></button>' +
      (near >= 0 ? '<button class="mi" data-a="edit"><span class="ico">' + H.ico('pen', 16) + '</span>Edit this drawing</button>' : '') +
      '<button class="mi" data-a="on"><span class="ico">' + H.ico('marker', 16) + '</span>Draw on the note<span class="sub">ink over the page</span></button>', function (a) {
      H.closeAll(); if (a === 'block') edit(n, -1); else if (a === 'edit') edit(n, near); else if (a === 'on') drawOn(n);
    }, 250);
  }

  function start() {
    H = window.Humidnotes; if (!H || !H.dialog) return;
    wrapRender();
    document.addEventListener('click', function (e) {
      var b = e.target.closest('[data-sk]'); if (!b || !b.classList.contains('hn-sk-edit')) return;
      var n = H.note(H.state().ui.sel); if (n && !n.trashed) edit(n, +b.dataset.sk);
    });
    window.HNSketch = { menu: menu, edit: edit, drawOn: drawOn, parse: parse, line: line, svg: svg };
    H.drawRead();
  }
  if (window.Humidnotes) start(); else document.addEventListener('hn-ready', start);
})();
