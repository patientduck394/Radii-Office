/* Pally Offset path: Inset (shrink) and Outset (grow) any shape by a distance. Uses Clipper (Angus Johnson, Boost Software License, clipper.js)
   to do the geometry, loaded the first time you use it. The result is a normal path you can keep editing with the Node editor. Unlicense. */
(function () {
  'use strict';
  var P = window.Palette, X = window.PallyPro, PL = window.PL; if (!P || !X || !PL) return;
  var SCALE = 100;
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function clone(o) { return JSON.parse(JSON.stringify(o)); }
  function load() {
    return new Promise(function (ok, no) {
      if (window.ClipperLib) return ok(); var s = document.createElement('script'); s.src = 'clipper.js?v=2'; s.onload = function () { window.ClipperLib ? ok() : no(new Error('Could not load the geometry code.')); }; s.onerror = function () { no(new Error('Could not load the geometry code. Are you online?')); }; document.head.appendChild(s);
    });
  }
  function frame(e) { var r = (e.rot || 0) * Math.PI / 180; return { cx: e.x + e.w / 2, cy: e.y + e.h / 2, c: Math.cos(r), s: Math.sin(r), fx: e.flipX ? -1 : 1, fy: e.flipY ? -1 : 1 }; }
  function l2p(F, x, y) { x *= F.fx; y *= F.fy; return [F.cx + x * F.c - y * F.s, F.cy + x * F.s + y * F.c]; }
  function v2p(F, x, y) { x *= F.fx; y *= F.fy; return [x * F.c - y * F.s, x * F.s + y * F.c]; }
  /* the outline as page points, curves cut into short straight pieces */
  function flatten(e) {
    var F = frame(e), N = e.pn.map(function (n) { var p = l2p(F, n[0] * e.w - e.w / 2, n[1] * e.h - e.h / 2), o = v2p(F, n[2] * e.w, n[3] * e.h), i = n.length > 4 ? v2p(F, n[4] * e.w, n[5] * e.h) : o; return { x: p[0], y: p[1], ox: o[0], oy: o[1], ix: i[0], iy: i[1] }; });
    var closed = !e.open, out = [], n = N.length, sc = closed ? n : n - 1;
    for (var s = 0; s < sc; s++) {
      var a = N[s], b = N[(s + 1) % n]; if (out.length === 0) out.push([a.x, a.y]);
      if (!a.ox && !a.oy && !b.ix && !b.iy) { out.push([b.x, b.y]); continue; }
      var ch = Math.hypot(b.x - a.x, b.y - a.y) + Math.hypot(a.ox, a.oy) + Math.hypot(b.ix, b.iy), steps = Math.max(8, Math.min(96, Math.ceil(ch / 5)));
      for (var t = 1; t <= steps; t++) { var u = t / steps, v = 1 - u; out.push([v * v * v * a.x + 3 * v * v * u * (a.x + a.ox) + 3 * v * u * u * (b.x - b.ix) + u * u * u * b.x, v * v * v * a.y + 3 * v * v * u * (a.y + a.oy) + 3 * v * u * u * (b.y - b.iy) + u * u * u * b.y]); }
    }
    if (closed && out.length > 1) { var f = out[0], l = out[out.length - 1]; if (Math.hypot(f[0] - l[0], f[1] - l[1]) < 1e-6) out.pop(); }
    return { pts: out, closed: closed };
  }
  function area(path) { return Math.abs(ClipperLib.Clipper.Area(path)); }
  /* returns the polygons that are left after moving the outline by d (positive = outward) */
  function offsetPaths(e, d, join) {
    var f = flatten(e), path = f.pts.map(function (p) { return { X: Math.round(p[0] * SCALE), Y: Math.round(p[1] * SCALE) }; });
    if (f.closed && !ClipperLib.Clipper.Orientation(path)) path.reverse();
    var jt = join === 'miter' ? ClipperLib.JoinType.jtMiter : join === 'square' ? ClipperLib.JoinType.jtSquare : ClipperLib.JoinType.jtRound;
    var co = new ClipperLib.ClipperOffset(4, 0.25 * SCALE), sol = new ClipperLib.Paths();
    co.AddPath(path, jt, f.closed ? ClipperLib.EndType.etClosedPolygon : (join === 'round' ? ClipperLib.EndType.etOpenRound : ClipperLib.EndType.etOpenButt)); co.Execute(sol, d * SCALE);
    var res = sol.map(function (p) { return ClipperLib.Clipper.CleanPolygon(p, 0.15 * SCALE) || p; }).filter(function (p) { return p && p.length >= 3; });
    res.sort(function (a, b) { return area(b) - area(a); }); return res;
  }
  function writePath(e, poly) {
    var pts = poly.map(function (p) { return [p.X / SCALE, p.Y / SCALE]; }), x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; pts.forEach(function (p) { x1 = Math.min(x1, p[0]); y1 = Math.min(y1, p[1]); x2 = Math.max(x2, p[0]); y2 = Math.max(y2, p[1]); });
    var w = Math.max(1, x2 - x1), h = Math.max(1, y2 - y1); e.pn = pts.map(function (p) { return [(p[0] - x1) / w, (p[1] - y1) / h, 0, 0]; }); e.x = x1; e.y = y1; e.w = w; e.h = h; e.rot = 0; e.flipX = false; e.flipY = false; e.open = false; e.shape = 'path';
  }
  function apply(d, join, keep) {
    var ids = P.sel(), list = pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0 && e.type === 'shape'; });
    if (!list.length) { X.toast('Select a shape first!'); return; }
    return load().then(function () {
      var made = [], failed = 0, empty = 0, p = pg();
      list.forEach(function (orig) {
        var e = keep ? clone(orig) : orig; if (keep) e.id = PL.uid(); if (!window.PallyNode || !PallyNode.toPath(e)) { failed++; return; }
        var polys = offsetPaths(e, d, join); if (!polys.length) { empty++; return; }
        writePath(e, polys[0]); if (keep) { p.els.splice(p.els.indexOf(orig) + 1, 0, e); } made.push(e.id);
        for (var i = 1; i < polys.length; i++) { var c = clone(e); c.id = PL.uid(); writePath(c, polys[i]); p.els.splice(p.els.indexOf(e) + 1, 0, c); made.push(c.id); }
      });
      if (!made.length) { X.toast(empty ? 'Nothing is left. The distance is too big for this shape!' : 'That shape cannot be changed this way yet!'); return; }
      P.drawPage(); P.commit(); P.select(made); P.render && P.render(); X.toast((d > 0 ? 'Outset' : 'Inset') + ' done!' + (failed ? ' Some shapes were skipped.' : ''));
    }).catch(function (err) { X.toast(err.message || 'That did not work!'); });
  }
  var KEY = 'pally_offset', st = { d: 20, join: 'round', keep: false }; try { Object.assign(st, JSON.parse(localStorage.getItem(KEY) || '{}')); } catch (e) { }
  function panel(a) {
    X.open(a, '<h5>Inset and outset</h5><p class="pro-none" style="margin-top:0">Moves the outline of the selected shape inward or outward!</p><label>Distance (px)<input type="number" id="ofd" min="0.5" step="1" value="' + st.d + '"></label>'
      + '<div class="pro-seg" id="ofj">' + [['round', 'Round'], ['miter', 'Sharp'], ['square', 'Square']].map(function (j) { return '<button type="button" data-v="' + j[0] + '"' + (st.join === j[0] ? ' class="on"' : '') + '>' + j[1] + '</button>'; }).join('') + '</div>'
      + '<label>Keep the original<input type="checkbox" id="ofk"' + (st.keep ? ' checked' : '') + '></label><div class="pro-row"><button class="pro-go" id="ofo">Outset (grow)</button><button class="pro-go" id="ofi">Inset (shrink)</button></div>',
      function (p) {
        var save = function () { st.d = Math.max(0.5, +p.querySelector('#ofd').value || 20); st.keep = p.querySelector('#ofk').checked; try { localStorage.setItem(KEY, JSON.stringify(st)); } catch (e) { } };
        p.querySelector('#ofj').onclick = function (ev) { var b = ev.target.closest('button'); if (!b) return; st.join = b.dataset.v; p.querySelectorAll('#ofj button').forEach(function (x) { x.classList.toggle('on', x === b); }); save(); };
        p.querySelector('#ofo').onclick = function () { save(); apply(st.d, st.join, st.keep); }; p.querySelector('#ofi').onclick = function () { save(); apply(-st.d, st.join, st.keep); };
      });
  }
  X.btn('auto', 'Offset path', panel);
  window.PallyOffset = { apply: apply, panel: panel };
})();
