/* Flowbin plugins: the Flowbin side of Radii Plugins (radii-plugins.js). Plugins get api.flowbin to read and change the workspace,
   plus the shared api.command / api.on / api.storage. Their commands also show in the Ctrl K palette. Uncopyright. */
(function (root) {
  'use strict';
  var R = root.RadiiPlugins, FB = root.Flowbin, UI = FB && FB.ui; if (!R || !FB) return;
  var EX = [
    { name: 'Daily note', about: 'A command that makes a page for today (or opens it if it exists).', code: '// ==Plugin==\n// @name Daily note\n// @description A page for today, one command away\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "Open today\'s note", run: function () {\n  var title = "Notes " + new Date().toISOString().slice(0, 10);\n  var f = api.flowbin.pages().filter(function (p) { return p.title === title; })[0];\n  var p = f || api.flowbin.createPage({ title: title, body: "# " + title + "\\n\\n" });\n  api.flowbin.open(p.id);\n} });' },
    { name: 'Page count', about: 'Tells you how many pages and databases you have.', code: '// ==Plugin==\n// @name Page count\n// @description How many pages and databases are in the workspace\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "How many pages do I have?", run: function () {\n  var all = api.flowbin.pages();\n  var dbs = all.filter(function (p) { return p.type === "database"; }).length;\n  api.toast(all.length + " items: " + (all.length - dbs) + " pages and " + dbs + " databases");\n} });' },
    { name: 'Page created log', about: 'Shows a toast whenever you make a new page (shows how events work).', code: '// ==Plugin==\n// @name Page created log\n// @description Toast on new pages\n// @version 1.0\n// ==/Plugin==\napi.on("change", function (info) {\n  if (info && info.kind === "page-new") api.toast("New page: " + (info.title || "Untitled"));\n});' }
  ];
  R.init('flowbin', {
    toast: function (m) { if (UI && UI.toast) UI.toast(m); },
    examples: function () { return EX; },
    docs: function () { return 'api.flowbin: pages() (not in the trash), get(id), createPage({title, body, parent}), updatePage(id, patch), open(id), search(text), addRows(databaseId, rows). Events (api.on): "change". Commands also appear in Ctrl K.'; },
    api: function () {
      return {
        flowbin: {
          pages: function () { return Object.values(FB.pages()).filter(function (p) { return !p.trashed; }); }, get: function (id) { return FB.get(id); },
          createPage: function (o) { return FB.createPage(o || {}); }, updatePage: function (id, patch) { return FB.updatePage(id, patch || {}); },
          open: function (id) { location.hash = '#/p/' + id; }, search: function (q, n) { return FB.search(String(q || ' '), n || 20); }, addRows: function (dbId, rows) { return FB.addRows(dbId, rows || []); }
        }
      };
    }
  });
  FB.subscribe(function (kind, info) { R.emit('flowbin', 'change', Object.assign({ kind: kind }, info && typeof info === 'object' ? (info.id ? { id: info.id, title: info.title } : info) : {})); });
  root.FlowbinPlugins = { open: function () { R.openManager('flowbin'); } };
})(window);
