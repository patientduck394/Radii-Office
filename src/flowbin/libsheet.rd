# radix: js
# My Cheatsheet (Uncopyright /c): your favorite Keydown styles, kept in one notebook for every Radii app.
# The notebook lives in the storage of radii-office.com. Apps on their own address (Phosphor, Flowbin Cloud...) reach it
# through the small hidden page lib/sheet.html, which runs this same file. Nothing is sent to a server.
def fn_root_23wo(root):
    use strict
    KEY = "radii_lib_cheatsheet"
    HOME = "https://radii-office.com"
    MAX = 500
    APPS = regex(r"^https:\/\/(www\.|phosphor\.|flowbin\.|onehub\.|tiv\.|pally\.)?radii-office\.com$", "")
    def cut(s, n):
        return String("" if s == None else s).slice(0, n)
    def read():
        try:
            v = JSON.parse(localStorage.getItem(KEY) or "[]")
            return v if Array.isArray(v) else []
        except Exception as e:
            return []
    def write(l):
        localStorage.setItem(KEY, JSON.stringify(l))
        return l
    # one change to the notebook, always applied to the newest copy of it
    def apply(op):
        list = read()
        o = op or {}
        if o.do == "add":
            code = cut(o.item and o.item.code, 2000).trim()
            if not code:
                return list
            def any_x(x):
                return x.code == code
            if not list.some(any_x):
                list.unshift({"id": Date.now().toString(36) + Math.random().toString(36).slice(2, 6), "code": code, "name": cut(o.item.name, 80), "note": cut(o.item.note, 300), "added": Date.now()})
                list = write(list.slice(0, MAX))
        elif o.do == "remove":
            def keep_x(x):
                return x.id != o.id and x.code != o.id
            list = write(list.filter(keep_x))
        elif o.do == "update":
            def each_x(x):
                if x.id == o.id:
                    if o.name != None:
                        x.name = cut(o.name, 80)
                    if o.note != None:
                        x.note = cut(o.note, 300)
            list.forEach(each_x)
            write(list)
        return list
    # ---------- the hidden page's side ----------
    if root.__LIBSHEET_HOME:
        parent = ""
        def on_message(e):
            d = e.data
            if not APPS.test(e.origin) or e.source != root.parent or not d or d.libsheet != 1:
                return
            parent = e.origin
            list = None
            error = ""
            try:
                list = apply(d.op)
            except Exception as x:
                error = "Could not save: the storage is full or switched off!"
            e.source.postMessage({"libsheet": 1, "id": d.id, "list": list, "error": error}, e.origin)
        addEventListener("message", on_message)
        def on_storage(e):
            if e.key == KEY and parent:
                root.parent.postMessage({"libsheet": 1, "changed": read()}, parent)
        addEventListener("storage", on_storage)
        if root.parent != root:
            root.parent.postMessage({"libsheet": 1, "ready": True}, "*")
        return
    # ---------- the app's side ----------
    remote = location.origin != HOME and APPS.test(location.origin)
    subs = Set()
    def tell(l):
        def each_f(f):
            try:
                f(l)
            except Exception as e:
                # a closed view
                pass
        return subs.forEach(each_f)
    frame = None
    ready = None
    seq = 0
    waiting = Map()
    def connect():
        if ready:
            return ready
        def fn_ok(ok, no):
            frame = document.createElement("iframe")
            frame.src = HOME + "/lib/sheet"
            frame.title = "My Cheatsheet storage"
            frame.setAttribute("aria-hidden", "true")
            frame.tabIndex = -1
            frame.style.cssText = "position:absolute;width:0;height:0;border:0;visibility:hidden"
            def later():
                frame.remove()
                ready = None
                no(Error("I could not reach your notebook just now. Check your connection and try again!"))
            timer = setTimeout(later, 8000)
            def on_message_2(e):
                d = e.data
                if e.origin != HOME or e.source != frame.contentWindow or not d or d.libsheet != 1:
                    return
                if d.ready:
                    clearTimeout(timer)
                    ok()
                elif d.changed:
                    tell(d.changed)
                elif waiting.has(d.id):
                    w = waiting.get(d.id)
                    waiting.delete(d.id)
                    if d.error:
                        w.no(Error(d.error))
                    else:
                        w.ok(d.list)
            addEventListener("message", on_message_2)
            document.body.appendChild(frame)
        ready = Promise(fn_ok)
        return ready
    async def run(op):
        if not remote:
            const l = apply(op)
            if op and op.do:
                tell(l)
            return l
        await connect()
        id = (++seq)
        def fn_ok_2(ok, no):
            waiting.set(id, {"ok": ok, "no": no})
            frame.contentWindow.postMessage({"libsheet": 1, "id": id, "op": op}, HOME)
            def later_2():
                if waiting.delete(id):
                    no(Error("Your notebook did not answer. Try again!"))
            setTimeout(later_2, 8000)
        const l = await Promise(fn_ok_2)
        if op and op.do:
            tell(l)
        return l
    if not remote:
        def on_storage_2(e):
            if e.key == KEY:
                tell(read())
        addEventListener("storage", on_storage_2)
    def list_2():
        return run(None)
    def add_2(item):
        return run({"do": "add", "item": item})
    def remove_2(id):
        return run({"do": "remove", "id": id})
    def update_2(id, patch):
        return run(Object.assign({"do": "update", "id": id}, patch))
    def watch_2(f):
        subs.add(f)
        def fn():
            return subs.delete(f)
        return fn
    root.LibSheet = {"list": list_2, "add": add_2, "remove": remove_2, "update": update_2, "watch": watch_2}
fn_root_23wo(window if typeof(window) != "undefined" else globalThis)
