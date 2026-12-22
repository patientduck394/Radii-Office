# radix: js wrap
# Custom fonts for Pally and Vida (Unlicense). One shared library per browser:
# - add .ttf .otf .woff .woff2 files (they are kept in IndexedDB and registered with the page)
# - or use a font that is already installed on the computer, by name (Chrome can list them all)
# RadiiFonts.attach(list) puts every custom font into an app's [name, stack] font list; RadiiFonts.onChange(fn) tells the app to redraw.
# RadiiFonts.used(names) gives font files to embed into a saved project, RadiiFonts.adopt(items) registers fonts that came inside an opened project.
js("'use strict'")
items = []
subs = []
lists = []
ready = None
def _cbg9d0_1(s):
    def _cbg9d0_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cbg9d0_2)
esc = _cbg9d0_1
def idb():
    def _cbg9d0_3(ok, no):
        r = indexedDB.open("radii-fonts", 1)
        def _cbg9d0_4():
            r.result.createObjectStore("kv")
        r.onupgradeneeded = _cbg9d0_4
        def _cbg9d0_5():
            ok(r.result)
        r.onsuccess = _cbg9d0_5
        def _cbg9d0_6():
            no(r.error)
        r.onerror = _cbg9d0_6
    return new Promise(_cbg9d0_3)
async def persist():
    try:
        var d = await idb()
        d.transaction("kv", "readwrite").objectStore("kv").put(JSON.stringify(items), "fonts")
    except Exception as e:
        pass
async def restore():
    try:
        var d = await idb()
        def _cbg9d0_7(ok):
            q = d.transaction("kv").objectStore("kv").get("fonts")
            def _cbg9d0_8():
                ok(JSON.parse(q.result) if q.result else [])
            q.onsuccess = _cbg9d0_8
            def _cbg9d0_9():
                ok([])
            q.onerror = _cbg9d0_9
        return await new Promise(_cbg9d0_7)
    except Exception as e:
        return []
def stackOf(f):
    return (("\"" + f.name.replace(regex("\"", "g"), "")) + "\",") + (f.fallback or "sans-serif")
async def register(f):
    if f.system:
        return True
    try:
        var ff = new FontFace(f.name, ("url(" + f.data) + ")")
        await ff.load()
        document.fonts.add(ff)
        return True
    except Exception as e:
        return False
def sync():
    def _cbg9d0_10(L):
        cfor var i = L.length - 1; i >= 0; i -= 1:
            if L[i][2] == "custom":
                L.splice(i, 1)
        def _cbg9d0_11(f):
            L.push([f.name, stackOf(f), "custom"])
        items.forEach(_cbg9d0_11)
    lists.forEach(_cbg9d0_10)
    def _cbg9d0_12(fn):
        try:
            fn()
        except Exception as e:
            pass
    subs.forEach(_cbg9d0_12)
def nice(name):
    return name.replace(regex("\\.(ttf|otf|woff2?)$", "i"), "").replace(regex("[-_]+", "g"), " ").replace(regex("\\s+", "g"), " ").trim().slice(0, 40) or "My font"
def readFile(file):
    def _cbg9d0_13(ok, no):
        r = new FileReader()
        def _cbg9d0_14():
            ok(r.result)
        r.onload = _cbg9d0_14
        def _cbg9d0_15():
            no(r.error)
        r.onerror = _cbg9d0_15
        r.readAsDataURL(file)
    return new Promise(_cbg9d0_13)
js(r"""var R = window.RadiiFonts = {
    ready: function () { if (!ready) ready = restore().then(async function (a) { items = a || []; for (var i = 0; i < items.length; i++) await register(items[i]); sync(); return items; }); return ready; },
    list: function () { return items.slice(); },
    attach: function (list) { if (lists.indexOf(list) < 0) lists.push(list); R.ready().then(sync); },
    onChange: function (fn) { subs.push(fn); },
    addFile: async function (file) {
      if (!/\.(ttf|otf|woff2?)$/i.test(file.name)) throw new Error('Pick a .ttf, .otf, .woff or .woff2 file!');
      if (file.size > 6 * 1024 * 1024) throw new Error('That font file is over 6 MB!');
      var name = nice(file.name), k = 2, base = name; while (items.some(function (x) { return x.name.toLowerCase() === name.toLowerCase(); })) name = base + ' ' + (k++);
      var f = { name: name, data: await readFile(file) };
      if (!(await register(f))) throw new Error('The browser could not read that font!');
      items.push(f); await persist(); sync(); return f;
    },
    addSystem: async function (name) {
      name = String(name || '').trim().replace(/"/g, ''); if (!name) throw new Error('Type the name of the font!');
      if (items.some(function (x) { return x.name.toLowerCase() === name.toLowerCase(); })) throw new Error('You already have that one!');
      var f = { name: name, system: true }; items.push(f); await persist(); sync(); return f;
    },
    remove: async function (name) { items = items.filter(function (x) { return x.name !== name; }); await persist(); sync(); },
    used: function (names) { var set = {}; (names || []).forEach(function (n) { set[n] = 1; }); return items.filter(function (f) { return set[f.name] && !f.system; }).map(function (f) { return { name: f.name, data: f.data }; }); },
    adopt: async function (arr) { var changed = false; for (var i = 0; i < (arr || []).length; i++) { var f = arr[i]; if (!f || !f.name || !/^data:/.test(f.data || '') || items.some(function (x) { return x.name === f.name; })) continue; if (await register(f)) { items.push({ name: f.name, data: f.data }); changed = true; } } if (changed) { await persist(); sync(); } },
    // a window to manage them
    dialog: function () {
      var back = document.createElement('div'); back.className = 'rf-back'; back.innerHTML = '<div class="rf-dlg" role="dialog" aria-label="Fonts"><h2>Your fonts</h2><p>Add a font file, or use a font that is already on this computer. They show up in every font list in Pally and Vida!</p><div class="rf-row"><button type="button" class="rf-b rf-pri" data-a="file">Add font files…</button><input type="file" accept=".ttf,.otf,.woff,.woff2" multiple hidden></div><div class="rf-row"><input class="rf-in" placeholder="Name of an installed font, like Avenir Next" spellcheck="false"><button type="button" class="rf-b" data-a="sys">Use it</button><button type="button" class="rf-b" data-a="all" title="List every font installed on this computer (Chrome asks first)">Browse installed</button></div><div class="rf-msg"></div><div class="rf-list"></div><div class="rf-all"></div><div class="rf-row end"><button type="button" class="rf-b rf-pri" data-a="done">Done</button></div></div>';
      document.body.appendChild(back);
      var q = function (s) { return back.querySelector(s); }, msg = function (t, bad) { var m = q('.rf-msg'); m.textContent = t || ''; m.style.color = bad ? '#b91c1c' : '#0e7490'; };
      var draw = function () { var l = q('.rf-list'); l.innerHTML = items.length ? items.map(function (f) { return '<div class="rf-item"><span style="font-family:' + esc(stackOf(f)) + '">' + esc(f.name) + ' · The quick brown fox</span><small>' + (f.system ? 'installed' : 'file') + '</small><button type="button" class="rf-x" data-rm="' + esc(f.name) + '" title="Remove">×</button></div>'; }).join('') : '<p class="rf-none">No custom fonts yet!</p>'; };
      draw();
      var close = function () { back.remove(); };
      back.addEventListener('mousedown', function (e) { if (e.target === back) close(); });
      back.addEventListener('click', async function (e) {
        var t = e.target.closest('[data-a],[data-rm],[data-pick]'); if (!t) return;
        try {
          if (t.dataset.rm) { await R.remove(t.dataset.rm); draw(); return; }
          if (t.dataset.pick) { await R.addSystem(t.dataset.pick); draw(); msg('Added ' + t.dataset.pick + '!'); return; }
          var a = t.dataset.a;
          if (a === 'file') q('input[type=file]').click();
          else if (a === 'sys') { var v = q('.rf-in').value; await R.addSystem(v); q('.rf-in').value = ''; draw(); msg('Added! If it looks plain, the name may be spelled differently.'); }
          else if (a === 'all') {
            if (!window.queryLocalFonts) { msg('This browser cannot list installed fonts, but you can still type a name above.', true); return; }
            var all = await window.queryLocalFonts(), fam = {}; all.forEach(function (x) { fam[x.family] = 1; });
            q('.rf-all').innerHTML = '<h3>Installed fonts</h3>' + Object.keys(fam).sort().map(function (n) { return '<button type="button" class="rf-chip" data-pick="' + esc(n) + '" style="font-family:\'' + esc(n) + '\'">' + esc(n) + '</button>'; }).join('');
          } else if (a === 'done') close();
        } catch (x) { msg(x.message || 'That did not work.', true); }
      });
      q('input[type=file]').addEventListener('change', async function (e) { var fs = [].slice.call(e.target.files); e.target.value = ''; for (var i = 0; i < fs.length; i++) { try { var f = await R.addFile(fs[i]); msg('Added ' + f.name + '!'); } catch (x) { msg(x.message, true); } } draw(); });
    },
  };""")
declare R
st = document.createElement("style")
st.textContent = ".rf-back{position:fixed;inset:0;z-index:200;display:grid;place-items:center;padding:16px;background:rgba(6,8,16,.55);backdrop-filter:blur(4px)}.rf-dlg{width:min(560px,100%);max-height:88vh;overflow:auto;padding:20px 22px;border-radius:18px;background:var(--panel,#fff);color:var(--ink,#0f172a);border:1px solid var(--line,#cbd5e1);box-shadow:0 30px 80px rgba(0,0,0,.4);font:500 13px system-ui,sans-serif}.rf-dlg h2{margin:0 0 6px;font-size:18px}.rf-dlg p{margin:0 0 12px;color:var(--dim,#64748b)}.rf-row{display:flex;gap:8px;align-items:center;margin:10px 0}.rf-row.end{justify-content:flex-end}.rf-in{flex:1;height:34px;padding:0 10px;border-radius:9px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f8fafc);color:inherit;font:inherit}.rf-b{height:34px;padding:0 14px;border-radius:10px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f1f5f9);color:inherit;font:700 13px system-ui,sans-serif;cursor:pointer}.rf-pri{background:#06b6d4;border-color:#0891b2;color:#083344}.rf-msg{min-height:18px;font-weight:700}.rf-item{display:flex;align-items:center;gap:10px;padding:8px 10px;margin-bottom:6px;border-radius:10px;border:1px solid var(--line,#e2e8f0);background:var(--card,#f8fafc)}.rf-item span{flex:1;font-size:16px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.rf-item small{color:var(--dim,#64748b)}.rf-x{width:24px;height:24px;border:0;border-radius:50%;background:rgba(100,116,139,.25);color:inherit;font-size:16px;cursor:pointer}.rf-none{margin:6px 0}.rf-all h3{margin:14px 0 6px;font-size:13px}.rf-all{max-height:200px;overflow:auto}.rf-chip{margin:3px;padding:4px 10px;border-radius:999px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f1f5f9);color:inherit;font-size:14px;cursor:pointer}.rf-chip:hover{border-color:#06b6d4}"
document.head.appendChild(st)
