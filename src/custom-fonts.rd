# radix: js strict wrap
# Custom fonts for Pally and Vida (Unlicense). One shared library per browser:
# - add .ttf .otf .woff .woff2 files (they are kept in IndexedDB and registered with the page)
# - or use a font that is already installed on the computer, by name (Chrome can list them all)
# RadiiFonts.attach(list) puts every custom font into an app's [name, stack] font list; RadiiFonts.onChange(fn) tells the app to redraw.
# RadiiFonts.used(names) gives font files to embed into a saved project, RadiiFonts.adopt(items) registers fonts that came inside an opened project.
items = []
subs = []
lists = []
ready = None
def fn_s(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
esc = fn_s
def idb():
    def fn_ok(ok, no):
        r = indexedDB.open("radii-fonts", 1)
        def onupgradeneeded_2():
            r.result.createObjectStore("kv")
        r.onupgradeneeded = onupgradeneeded_2
        def onsuccess_2():
            ok(r.result)
        r.onsuccess = onsuccess_2
        def onerror_2():
            no(r.error)
        r.onerror = onerror_2
    return Promise(fn_ok)
async def persist():
    try:
        var d = await idb()
        d.transaction("kv", "readwrite").objectStore("kv").put(JSON.stringify(items), "fonts")
    except Exception as e:
        pass
async def restore():
    try:
        var d = await idb()
        def fn_ok_2(ok):
            q = d.transaction("kv").objectStore("kv").get("fonts")
            def onsuccess_3():
                ok(JSON.parse(q.result) if q.result else [])
            q.onsuccess = onsuccess_3
            def onerror_3():
                ok([])
            q.onerror = onerror_3
        return await Promise(fn_ok_2)
    except Exception as e:
        return []
def stackOf(f):
    return "\"" + f.name.replace(regex(r'"', "g"), "") + "\"," + (f.fallback or "sans-serif")
async def register(f):
    if f.system:
        return True
    try:
        var ff = new FontFace(f.name, "url(" + f.data + ")")
        await ff.load()
        document.fonts.add(ff)
        return True
    except Exception as e:
        return False
def sync():
    def each_L(L):
        cfor var i = L.length - 1; i >= 0; i -= 1:
            if L[i][2] == "custom":
                L.splice(i, 1)
        def each_f(f):
            L.push([f.name, stackOf(f), "custom"])
        items.forEach(each_f)
    lists.forEach(each_L)
    def each_fn(fn):
        try:
            fn()
        except Exception as e:
            pass
    subs.forEach(each_fn)
def nice(name):
    return name.replace(regex(r"\.(ttf|otf|woff2?)$", "i"), "").replace(regex(r"[-_]+", "g"), " ").replace(regex(r"\s+", "g"), " ").trim().slice(0, 40) or "My font"
def readFile(file):
    def fn_ok_3(ok, no):
        r = FileReader()
        def onload_2():
            ok(r.result)
        r.onload = onload_2
        def onerror_4():
            no(r.error)
        r.onerror = onerror_4
        r.readAsDataURL(file)
    return Promise(fn_ok_3)
def ready_2():
    if not ready:
        async def then_a(a):
            items = a or []
            cfor var i = 0; i < items.length; i += 1:
                await register(items[i])
            sync()
            return items
        ready = restore().then(then_a)
    return ready
def list_2():
    return items.slice()
def attach_2(list):
    if lists.indexOf(list) < 0:
        lists.push(list)
    R.ready().then(sync)
def on_change(fn):
    subs.push(fn)
async def add_file(file):
    if not regex(r"\.(ttf|otf|woff2?)$", "i").test(file.name):
        raise Error("Pick a .ttf, .otf, .woff or .woff2 file!")
    if file.size > 6 * 1024 * 1024:
        raise Error("That font file is over 6 MB!")
    name = nice(file.name)
    k = 2
    base = name
    def any_x(x):
        return x.name.toLowerCase() == name.toLowerCase()
    while items.some(any_x):
        name = base + " " + (k++)
    f = {"name": name, "data": await readFile(file)}
    if not await register(f):
        raise Error("The browser could not read that font!")
    items.push(f)
    await persist()
    sync()
    return f
async def add_system(name):
    name = String(name or "").trim().replace(regex(r'"', "g"), "")
    if not name:
        raise Error("Type the name of the font!")
    def any_x_2(x):
        return x.name.toLowerCase() == name.toLowerCase()
    if items.some(any_x_2):
        raise Error("You already have that one!")
    f = {"name": name, "system": True}
    items.push(f)
    await persist()
    sync()
    return f
async def remove_2(name):
    def keep_x(x):
        return x.name != name
    items = items.filter(keep_x)
    await persist()
    sync()
def used_2(names):
    set = {}
    def each_n(n):
        set[n] = 1
    (names or []).forEach(each_n)
    def keep_f(f):
        return set[f.name] and not f.system
    def map_f(f):
        return {"name": f.name, "data": f.data}
    return items.filter(keep_f).map(map_f)
async def adopt_2(arr):
    changed = False
    cfor var i = 0; i < (arr or []).length; i += 1:
        var f = arr[i]
        def any_x_3(x):
            return x.name == f.name
        if not f or not f.name or not regex(r"^data:", "").test(f.data or "") or items.some(any_x_3):
            continue
        if await register(f):
            items.push({"name": f.name, "data": f.data})
            changed = True
    if changed:
        await persist()
        sync()
def dialog_2():
    # a window to manage them
    back = document.createElement("div")
    back.className = "rf-back"
    back.innerHTML = "<div class=\"rf-dlg\" role=\"dialog\" aria-label=\"Fonts\"><h2>Your fonts</h2><p>Add a font file, or use a font that is already on this computer. They show up in every font list in Pally and Vida!</p><div class=\"rf-row\"><button type=\"button\" class=\"rf-b rf-pri\" data-a=\"file\">Add font files…</button><input type=\"file\" accept=\".ttf,.otf,.woff,.woff2\" multiple hidden></div><div class=\"rf-row\"><input class=\"rf-in\" placeholder=\"Name of an installed font, like Avenir Next\" spellcheck=\"false\"><button type=\"button\" class=\"rf-b\" data-a=\"sys\">Use it</button><button type=\"button\" class=\"rf-b\" data-a=\"all\" title=\"List every font installed on this computer (Chrome asks first)\">Browse installed</button></div><div class=\"rf-msg\"></div><div class=\"rf-list\"></div><div class=\"rf-all\"></div><div class=\"rf-row end\"><button type=\"button\" class=\"rf-b rf-pri\" data-a=\"done\">Done</button></div></div>"
    document.body.appendChild(back)
    def fn_s_2(s):
        return back.querySelector(s)
    def fn_t(t, bad):
        m = q(".rf-msg")
        m.textContent = t or ""
        m.style.color = "#b91c1c" if bad else "#0e7490"
    q = fn_s_2
    msg = fn_t
    def fn_2():
        l = q(".rf-list")
        def map_f_2(f):
            return "<div class=\"rf-item\"><span style=\"font-family:" + esc(stackOf(f)) + "\">" + esc(f.name) + " · The quick brown fox</span><small>" + ("installed" if f.system else "file") + "</small><button type=\"button\" class=\"rf-x\" data-rm=\"" + esc(f.name) + "\" title=\"Remove\">×</button></div>"
        l.innerHTML = items.map(map_f_2).join("") if items.length else "<p class=\"rf-none\">No custom fonts yet!</p>"
    draw = fn_2
    draw()
    def fn_3():
        back.remove()
    close = fn_3
    def on_mousedown(e):
        if e.target == back:
            close()
    back.addEventListener("mousedown", on_mousedown)
    async def on_click(e):
        t = e.target.closest("[data-a],[data-rm],[data-pick]")
        if not t:
            return
        try:
            if t.dataset.rm:
                await R.remove(t.dataset.rm)
                draw()
                return
            if t.dataset.pick:
                await R.addSystem(t.dataset.pick)
                draw()
                msg("Added " + t.dataset.pick + "!")
                return
            var a = t.dataset.a
            if a == "file":
                q("input[type=file]").click()
            elif a == "sys":
                var v = q(".rf-in").value
                await R.addSystem(v)
                q(".rf-in").value = ""
                draw()
                msg("Added! If it looks plain, the name may be spelled differently.")
            elif a == "all":
                if not window.queryLocalFonts:
                    msg("This browser cannot list installed fonts, but you can still type a name above.", True)
                    return
                var all = await window.queryLocalFonts()
                var fam = {}
                def each_x(x):
                    fam[x.family] = 1
                all.forEach(each_x)
                def map_n(n):
                    return "<button type=\"button\" class=\"rf-chip\" data-pick=\"" + esc(n) + "\" style=\"font-family:'" + esc(n) + "'\">" + esc(n) + "</button>"
                q(".rf-all").innerHTML = "<h3>Installed fonts</h3>" + Object.keys(fam).sort().map(map_n).join("")
            elif a == "done":
                close()
        except Exception as x:
            msg(x.message or "That did not work.", True)
    back.addEventListener("click", on_click)
    async def on_change_2(e):
        fs = [].slice.call(e.target.files)
        e.target.value = ""
        cfor var i = 0; i < fs.length; i += 1:
            try:
                var f = await R.addFile(fs[i])
                msg("Added " + f.name + "!")
            except Exception as x:
                msg(x.message, True)
        draw()
    q("input[type=file]").addEventListener("change", on_change_2)
R = (window.RadiiFonts := {"ready": ready_2, "list": list_2, "attach": attach_2, "onChange": on_change, "addFile": add_file, "addSystem": add_system, "remove": remove_2, "used": used_2, "adopt": adopt_2, "dialog": dialog_2})
st = document.createElement("style")
st.textContent = ".rf-back{position:fixed;inset:0;z-index:200;display:grid;place-items:center;padding:16px;background:rgba(6,8,16,.55);backdrop-filter:blur(4px)}.rf-dlg{width:min(560px,100%);max-height:88vh;overflow:auto;padding:20px 22px;border-radius:18px;background:var(--panel,#fff);color:var(--ink,#0f172a);border:1px solid var(--line,#cbd5e1);box-shadow:0 30px 80px rgba(0,0,0,.4);font:500 13px system-ui,sans-serif}.rf-dlg h2{margin:0 0 6px;font-size:18px}.rf-dlg p{margin:0 0 12px;color:var(--dim,#64748b)}.rf-row{display:flex;gap:8px;align-items:center;margin:10px 0}.rf-row.end{justify-content:flex-end}.rf-in{flex:1;height:34px;padding:0 10px;border-radius:9px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f8fafc);color:inherit;font:inherit}.rf-b{height:34px;padding:0 14px;border-radius:10px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f1f5f9);color:inherit;font:700 13px system-ui,sans-serif;cursor:pointer}.rf-pri{background:#06b6d4;border-color:#0891b2;color:#083344}.rf-msg{min-height:18px;font-weight:700}.rf-item{display:flex;align-items:center;gap:10px;padding:8px 10px;margin-bottom:6px;border-radius:10px;border:1px solid var(--line,#e2e8f0);background:var(--card,#f8fafc)}.rf-item span{flex:1;font-size:16px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.rf-item small{color:var(--dim,#64748b)}.rf-x{width:24px;height:24px;border:0;border-radius:50%;background:rgba(100,116,139,.25);color:inherit;font-size:16px;cursor:pointer}.rf-none{margin:6px 0}.rf-all h3{margin:14px 0 6px;font-size:13px}.rf-all{max-height:200px;overflow:auto}.rf-chip{margin:3px;padding:4px 10px;border-radius:999px;border:1px solid var(--line,#cbd5e1);background:var(--card,#f1f5f9);color:inherit;font-size:14px;cursor:pointer}.rf-chip:hover{border-color:#06b6d4}"
document.head.appendChild(st)
