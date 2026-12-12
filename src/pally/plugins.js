/* Pally plugins: the Pally side of Radii Plugins (../radii-plugins.js). Plugins get api.pally to read and change the design, plus the shared api.command / api.on / api.storage. Uncopyright. */
(function () {
  'use strict';
  var P = window.Palette, PL = window.PL, X = window.PallyPro, R = window.RadiiPlugins; if (!P || !PL || !X || !R) return;
  function pg() { var d = P.doc(); return d.pages[d.cur]; }
  function sel() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  var EX = [
    { name: 'Random colors', about: 'Gives every picked shape a new random color (one command).', code: '// ==Plugin==\n// @name Random colors\n// @description Gives every picked shape a new random color\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "Random colors for the picked shapes", run: function () {\n  var els = api.pally.selection().filter(function (e) { return e.type === "shape"; });\n  if (!els.length) return api.toast("Pick some shapes first!");\n  els.forEach(function (e) { e.fill = "hsl(" + Math.floor(Math.random() * 360) + " 80% 55%)"; });\n  api.pally.commit();\n  api.toast("Colored " + els.length + " shapes!");\n} });' },
    { name: 'Rainbow circles', about: 'Adds a row of rainbow circles to the page.', code: '// ==Plugin==\n// @name Rainbow circles\n// @description Adds a row of rainbow circles\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "Add rainbow circles", run: function () {\n  var p = api.pally.page(), n = 7, d = Math.min(p.w / (n + 1), 160);\n  for (var i = 0; i < n; i++) api.pally.addShape("circle", { x: (p.w - n * d) / 2 + i * d, y: p.h / 2 - d / 2, w: d * 0.9, h: d * 0.9, fill: "hsl(" + (i * 360 / n) + " 85% 55%)" });\n  api.pally.commit();\n} });' },
    { name: 'Count things', about: 'Shows how many layers are on the page whenever you press its command.', code: '// ==Plugin==\n// @name Count things\n// @description Counts what is on the page\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "How many things are on this page?", run: function () {\n  var els = api.pally.page().els, kinds = {};\n  els.forEach(function (e) { kinds[e.type] = (kinds[e.type] || 0) + 1; });\n  api.toast(els.length + " layers: " + Object.keys(kinds).map(function (k) { return kinds[k] + " " + k; }).join(", "));\n} });' }
  ];
  R.init('pally', {
    toast: function (m) { X.toast(m); },
    examples: function () { return EX; },
    docs: function () { return 'api.pally: doc(), page(), selection(), select(ids), addShape(shape, props), addText(text, props), update(el, props), remove(els), commit(). Events (api.on): "select" and "change".'; },
    api: function (api) {
      return {
        pally: {
          doc: function () { return P.doc(); }, page: pg, selection: sel, select: function (ids) { P.select((ids || []).map(function (x) { return x && x.id ? x.id : x; })); },
          addShape: function (shape, o) { o = o || {}; var e = PL.T.shape(shape, o.x || 0, o.y || 0, o.w || 200, o.h || 200, o.fill === undefined ? '#ff8a1f' : o.fill, o); pg().els.push(e); P.drawPage(); return e; },
          addText: function (text, o) { o = o || {}; var e = PL.T.text(text, o.x || 0, o.y || 0, o.w || 400, o.size || 48, o); pg().els.push(e); P.drawPage(); return e; },
          update: function (e, props) { Object.assign(e, props || {}); P.drawPage(); }, remove: function (els) { var ids = (els || []).map(function (x) { return x.id || x; }); var p = pg(); p.els = p.els.filter(function (e) { return ids.indexOf(e.id) < 0; }); P.drawPage(); },
          commit: function () { P.drawPage(); P.commit(); }
        }
      };
    }
  });
  /* events for plugins: the design changed, the selection changed */
  var oc = P.commit, os = P.select;
  P.commit = function () { var r = oc.apply(this, arguments); try { R.emit('pally', 'change', { page: pg() }); } catch (e) { /* plugins never break the app */ } return r; };
  P.select = function () { var r = os.apply(this, arguments); try { R.emit('pally', 'select', { selection: sel() }); } catch (e) { /* none */ } return r; };
  function menu(a) {
    var cmds = R.commands('pally');
    X.open(a, '<h5>Plugins</h5>' + (cmds.length ? '<div class="pro-col" id="plc">' + cmds.map(function (c, i) { return '<button class="pro-go" data-i="' + i + '" title="' + (c.plugin || '').replace(/"/g, '') + '">' + c.label.replace(/</g, '&lt;') + '</button>'; }).join('') + '</div>' : '<p class="pro-none" style="margin-top:0">No plugin commands yet!</p>') + '<div class="pro-row"><button class="pro-go" id="plm">Manage plugins…</button></div>', function (p) {
      p.querySelectorAll('#plc [data-i]').forEach(function (b) { b.onclick = function () { X.closePop && X.closePop(); R.runCommand('pally', cmds[+b.dataset.i].id); }; });
      p.querySelector('#plm').onclick = function () { X.closePop && X.closePop(); R.openManager('pally'); };
    });
  }
  X.btn('auto', 'Plugins', menu);
  window.PallyPlugins = { open: function () { R.openManager('pally'); } };
})();
