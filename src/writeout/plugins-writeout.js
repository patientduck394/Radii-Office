/* Writeout plugins: the Writeout side of Radii Plugins (../radii-plugins.js). Plugins get api.writeout to read and change the document,
   plus the shared api.command / api.on / api.storage. Uncopyright. */
(function () {
  'use strict';
  var R = window.RadiiPlugins; if (!R) return;
  var ed = function () { return document.getElementById('wysiwyg-canvas'); };
  var toastT = 0;
  function toast(m) { var t = document.getElementById('os-toast'); if (!t) return; t.textContent = m; t.classList.add('show'); clearTimeout(toastT); toastT = setTimeout(function () { t.classList.remove('show'); }, 2600); }
  function text() { try { if (window.KdModes && KdModes.sourceText) return KdModes.sourceText(); } catch (e) { /* fall back */ } try { return window.kdDoc.sourceOf(ed()); } catch (e) { return ed().innerText; } }
  var EX = [
    { name: 'Word counter', about: 'A command that tells you the words and characters of your document or your selection.', code: '// ==Plugin==\n// @name Word counter\n// @description Words and characters of the document or the selection\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "Count words", run: function () {\n  var t = api.writeout.selection() || api.writeout.text();\n  var words = (t.trim().match(/\\S+/g) || []).length;\n  api.toast(words + " words, " + t.length + " characters" + (api.writeout.selection() ? " (selection)" : ""));\n} });' },
    { name: 'Insert date', about: 'Types today\'s date where the cursor is.', code: '// ==Plugin==\n// @name Insert date\n// @description Types today\'s date at the cursor\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "Insert today\'s date", run: function () {\n  api.writeout.insert(new Date().toLocaleDateString(undefined, { weekday: "long", year: "numeric", month: "long", day: "numeric" }));\n} });' },
    { name: 'Shout', about: 'Turns the selected text into CAPITALS.', code: '// ==Plugin==\n// @name Shout\n// @description Makes the selected text UPPERCASE\n// @version 1.0\n// ==/Plugin==\napi.command({ label: "SHOUT the selection", run: function () {\n  var s = api.writeout.selection();\n  if (!s) return api.toast("Select some text first!");\n  api.writeout.insert(s.toUpperCase());\n} });' }
  ];
  R.init('writeout', {
    toast: toast,
    examples: function () { return EX; },
    docs: function () { return 'api.writeout: text() (the document as Keydown text), html(), selection(), insert(text), replaceAll(keydownText). Events (api.on): "ready" and "change".'; },
    api: function () {
      return {
        writeout: {
          text: text, html: function () { return ed().innerHTML; }, selection: function () { return String(window.getSelection ? window.getSelection() : ''); },
          insert: function (t) { var e = ed(); if (!e) return; e.focus(); document.execCommand('insertText', false, String(t)); },
          replaceAll: function (t) { var e = ed(); if (!e || !window.kdDoc || !kdDoc.toEditorHtml) return; e.innerHTML = kdDoc.toEditorHtml(String(t)); e.dispatchEvent(new Event('input', { bubbles: true })); }
        }
      };
    }
  });
  /* events: the page changed (debounced), and everything is ready */
  var ct = 0, e0 = ed();
  if (e0) { e0.addEventListener('input', function () { clearTimeout(ct); ct = setTimeout(function () { R.emit('writeout', 'change', { text: text() }); }, 500); }); }
  setTimeout(function () { R.emit('writeout', 'ready', {}); }, 300);
  window.WriteoutPlugins = { open: function () { R.openManager('writeout'); }, menu: function () { return R.commandMenu('writeout'); } };
})();
