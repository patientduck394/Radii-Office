/* The NextScript playground. Uncopyright. */
(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); }, code = $('code'), box = $('errors'), KEY = 'nextscript:code';
  var libs = Promise.all(['lib/wyruntime.js', 'lib/keydown-nw.js', 'run.js'].map(function (u) { return fetch(u).then(function (r) { if (!r.ok) throw new Error(u); return r.text(); }); }))
    .then(function (t) { return { wyruntime: t[0], keydown: t[1], run: t[2] }; });
  var show = function (t) { box.textContent = t; box.style.display = t ? 'block' : 'none'; };
  function build() {
    var res = NS.compile(code.value);
    show(res.errors.join('\n'));
    if (!res.ok) return Promise.resolve(null);
    return libs.then(function (l) {
      var page = NS.page(res, l);
      if (/(^|\n)[ \t]*(keydown(\.[\w-]+)*[ \t]*:|keydown[ .])/.test(code.value)) page = page.replace('<style>', '<link rel="stylesheet" href="https://radii-office.com/keydown.css?v=20261220s">\n<style>');
      return { page: page, title: res.title };
    }).catch(function () { show('The playground could not load its files. Check your connection and reload.'); return null; });
  }
  function run() { build().then(function (b) { if (b) $('view').srcdoc = b.page; }); }
  function download(name, text) { var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([text], { type: 'text/plain' })); a.download = name; a.click(); setTimeout(function () { URL.revokeObjectURL(a.href); }, 4000); }
  var slug = function (t) { return t.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'site'; };
  Object.keys(NS_EXAMPLES).forEach(function (n) { var o = document.createElement('option'); o.textContent = n; $('pick').appendChild(o); });
  var saved = null; try { saved = localStorage.getItem(KEY); } catch (e) { /* storage is off */ }
  code.value = saved || NS_EXAMPLES[Object.keys(NS_EXAMPLES)[0]];
  $('pick').addEventListener('change', function () { code.value = NS_EXAMPLES[$('pick').value]; keep(); run(); });
  var keep = function () { try { localStorage.setItem(KEY, code.value); } catch (e) { /* storage is off */ } };
  code.addEventListener('input', keep);
  code.addEventListener('keydown', function (e) {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') { e.preventDefault(); run(); return; }
    if (e.key === 'Tab' && !e.shiftKey) { e.preventDefault(); code.setRangeText('    ', code.selectionStart, code.selectionEnd, 'end'); keep(); }
    if (e.key === 'Enter' && !e.ctrlKey && !e.metaKey) { var before = code.value.slice(0, code.selectionStart).split('\n').pop(); e.preventDefault(); code.setRangeText('\n' + /^ */.exec(before)[0] + (/:\s*$/.test(before) ? '    ' : ''), code.selectionStart, code.selectionEnd, 'end'); keep(); }
  });
  $('run').addEventListener('click', run);
  $('save').addEventListener('click', function () { build().then(function (b) { if (b) download(slug(b.title) + '.html', b.page); }); });
  $('source').addEventListener('click', function () { download('site.ns', code.value); });
  window.addEventListener('message', function (e) { if (e.source === $('view').contentWindow && e.data && e.data.ns === 'error') show(e.data.text); });
  run();
})();
