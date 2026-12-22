# radix: js wrap
# =====================================================================
# Overshare link! Open a file shared through Overshare (overshare.radii-office.com) in its own app, and it updates live:
# when anyone changes the file, you see it here, and when you change it, they see it there!
# The link looks like  https://radii-office.com/taskra/?file=os_abc123#overshare=<file id>.<key>&n=<your name>
# It plugs a "shared file" into the app's own "keep a file on this computer" code (RadiiCollab.disk, radii-collab.js),
# so every app that can save and open its own file format (.kd, .tk, .zr ...) works the same way!
# One identical copy at the site root, loaded by each app after radii-collab.js!
# =====================================================================
js("'use strict'")
PHOSPHOR = "https://binlet.radii-office.com" if regex("[#&]via=binlet", "").test(location.hash) else "https://phosphor.radii-office.com"
om = regex("[#&]o=([^&]*)", "").exec(location.hash)
local_ = regex("^(localhost|127\\.0\\.0\\.1)$", "").test(location.hostname)
# A file sent in Phosphor chat: #phosphor-copy=1 opens a PRIVATE copy (the chat hands the text over), #overshare=<id>.<key>&via=phosphor opens the LIVE shared copy that Phosphor keeps
if regex("[#&]phosphor-copy=1", "").test(location.hash):
    privateCopy()
    return
m = regex("[#&]overshare=([a-z0-9]+)\\.([a-z0-9]+)", "i").exec(location.hash)
if not m:
    return
slug = m[1]
key = m[2]
nm = regex("[#&]n=([^&]*)", "").exec(location.hash)
via = regex("[#&]via=(phosphor|binlet)", "").test(location.hash)
API = decodeURIComponent(om[1]) if (local_ and om) else (PHOSPHOR if via else "https://overshare.radii-office.com")
NAME_KEY = "overshare_name"
name = ""
try:
    name = ((decodeURIComponent(nm[1]) if nm else "") or localStorage.getItem(NAME_KEY)) or ""
except Exception as e:
    name = decodeURIComponent(nm[1]) if nm else ""
name = name.replace(regex("[^\\w .'-]", "g"), "").slice(0, 24)
cid = Math.random().toString(36).slice(2, 12).padEnd(10, "x")
def _cbkac0_1(s):
    return String(s).replace(regex("\\r\\n?", "g"), "\n")
norm = _cbkac0_1
state = {"name": "", "role": "view", "here": [], "status": "Connecting...", "ok": False}
pill = None
closed = False
def esc(s):
    def _cbkac0_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex("[&<>\"]", "g"), _cbkac0_2)
def draw():
    if closed:
        return
    if not pill:
        pill = document.createElement("div")
        pill.setAttribute("role", "status")
        pill.style.cssText = "position:fixed;left:12px;bottom:12px;z-index:2147482000;max-width:min(92vw,420px);font:600 12.5px/1.35 system-ui,-apple-system,\"Segoe UI\",sans-serif;color:#2b0f3a;background:#fbf0ff;border:1.5px solid #d663ff;border-radius:14px;padding:8px 30px 8px 12px;box-shadow:0 6px 22px rgba(120,30,160,.28)"
        document.body.appendChild(pill)
    def _cbkac0_3(p):
        return ((("<span style=\"display:inline-flex;align-items:center;gap:4px;margin-right:8px\"><i style=\"width:9px;height:9px;border-radius:50%;background:" + esc(p.color)) + ";display:inline-block\"></i>") + esc(p.name)) + "</span>"
    people = state.here.map(_cbkac0_3).join("")
    ask = (not name) and (not state.noNameNeeded)
    pill.innerHTML = ((((((("<button id=\"os-x\" type=\"button\" title=\"Hide this box (the file keeps syncing)\" aria-label=\"Hide the Overshare box\" style=\"position:absolute;top:5px;right:6px;width:22px;height:22px;border:0;border-radius:50%;background:#f0d2fb;color:#7b1fa2;font:700 13px/1 system-ui,sans-serif;cursor:pointer;padding:0\">&#x2715;</button><div><b style=\"color:#a93ad4\">Overshare</b> · " + esc(state.name or "a shared file")) + " · ") + esc(state.status)) + (" · <b>view only</b> (your changes stay on this page)" if (state.role == "view") else "")) + "</div>") + ((("<div style=\"margin-top:3px\">" + people) + "</div>") if people else "")) + ("<div style=\"margin-top:6px\"><input id=\"os-name\" maxlength=\"24\" placeholder=\"Your name\" aria-label=\"Your name\" style=\"font:inherit;padding:3px 8px;border:1.5px solid #d663ff;border-radius:8px;width:130px\"> <button id=\"os-go\" type=\"button\" style=\"font:inherit;font-weight:700;border:0;border-radius:999px;padding:3px 12px;color:#fff;background:#a93ad4;cursor:pointer\">Join in!</button></div>" if ask else "")) + ((("<div style=\"margin-top:3px;opacity:.8\">Shared in " + ("Binlet" if regex("binlet", "").test(PHOSPHOR) else "Phosphor")) + " chat</div>") if via else (((((("<div style=\"margin-top:3px\"><a href=\"" + esc(API)) + "/f/") + esc(slug)) + "#k=") + esc(key)) + "\" target=\"_blank\" rel=\"noopener\" style=\"color:#7b1fa2\">Open in Overshare</a></div>"))
    def _cbkac0_4():
        closed = True
        if pill:
            pill.remove()
            pill = None
    pill.querySelector("#os-x").addEventListener("click", _cbkac0_4)
    go = pill.querySelector("#os-go")
    if go:
        def _cbkac0_5():
            v = (pill.querySelector("#os-name").value or "").trim().replace(regex("[^\\w .'-]", "g"), "").slice(0, 24) or "Guest"
            name = v
            try:
                localStorage.setItem(NAME_KEY, v)
            except Exception as e:
                pass
            draw()
        go.addEventListener("click", _cbkac0_5)
# a stand-in for a file on this computer: getFile() and createWritable(), but it talks to the shared copy
def makeHandle():
    rev = 0
    text = ""
    counter = 0
    seen = -1
    last = 0
    bump = ""
    hbAt = 0
    fileName = "shared"
    def post(body):
        body.cid = cid
        body.name = name or "Guest"
        def _cbkac0_6(r):
            def _cbkac0_7():
                return {}
            def _cbkac0_8(d):
                if not r.ok:
                    var e = new Error(d.error or "Overshare cannot be reached")
                    e.status = r.status
                    raise e
                return d
            return r.json().catch(_cbkac0_7).then(_cbkac0_8)
        return fetch(((API + "/api/files/") + slug) + "/sync", {"method": "POST", "headers": {"content-type": "application/json", "x-overshare-key": key}, "body": JSON.stringify(body)}).then(_cbkac0_6)
    def got(d):
        state.here = d.here or state.here
        state.ok = True
    def refresh():
        if (Date.now() - last) < 600:
            return Promise.resolve()
        hb = (Date.now() - hbAt) > 10000
        def _cbkac0_9(d):
            last = Date.now()
            if hb:
                hbAt = last
            got(d)
            if d.text != undefined:
                text = norm(d.text)
            rev = d.rev
            if rev != seen:
                seen = rev
                counter += 1
            state.status = "Live"
            draw()
        def _cbkac0_10(e):
            state.ok = False
            state.status = "This file is no longer shared" if (e.status == 404) else "Offline, trying again..."
            draw()
        return post({"rev": rev, "hb": hb}).then(_cbkac0_9).catch(_cbkac0_10)
    def _cbkac0_11():
        def _cbkac0_12(r):
            def _cbkac0_13():
                return {}
            def _cbkac0_14(d):
                if not r.ok:
                    raise new Error(d.error or "That shared file was not found, or its link is turned off")
                fileName = d.file.name
                this.name = fileName
                text = norm(d.content)
                rev = d.file.rev
                seen = rev
                counter = 1
                last = Date.now()
                state.name = fileName
                state.role = "view" if (d.file.role == "view") else "edit"
                state.here = d.here or []
                state.status = "Live"
                state.noNameNeeded = not (not d.file.keys)
                draw()
                return d.file
            return r.json().catch(_cbkac0_13).then((_cbkac0_14).bind(this))
        return fetch((API + "/api/files/") + slug, {"headers": {"x-overshare-key": key}}).then((_cbkac0_12).bind(this))
    def _cbkac0_15():
        def _cbkac0_16():
            if bump == "go":
                counter += 1
                bump = ""
            elif bump == "wait1":
                bump = "go"
            def _cbkac0_17():
                return Promise.resolve(text)
            return {"lastModified": counter, "size": text.length, "name": fileName, "text": _cbkac0_17}
        return refresh().then(_cbkac0_16)
    def _cbkac0_18():
        buf = ""
        def _cbkac0_19(t):
            buf = norm(t if ((typeof(t)) == "string") else ((t and t.data) or t))
            return Promise.resolve()
        def _cbkac0_20():
            if state.role == "view":
                return Promise.resolve()
            def _cbkac0_21(d):
                last = Date.now()
                got(d)
                if (d.text != undefined) and (norm(d.text) != buf):
                    text = norm(d.text)
                    rev = d.rev
                    seen = rev
                    counter += 1
                    bump = "wait1"
                else:
                    text = buf
                    rev = d.rev
                    seen = rev
                state.status = "Live"
                draw()
            return post({"rev": rev, "text": buf, "hb": (Date.now() - hbAt) > 10000}).then(_cbkac0_21)
        return Promise.resolve({"write": _cbkac0_19, "close": _cbkac0_20})
    return {"name": fileName, "first": _cbkac0_11, "getFile": _cbkac0_15, "createWritable": _cbkac0_18}
def start():
    C = window.RadiiCollab
    if (((((not C) or (not C.ready)) or (not C.ready())) or (not C.disk)) or (not C.disk.useRemote)) or (not window.radiiFileFormat):
        return False
    hd = makeHandle()
    def _cbkac0_22(f):
        return C.disk.useRemote(hd, f.name)
    def _cbkac0_23():
        state.status = "Live"
        draw()
    def _cbkac0_24(e):
        state.status = e.message or "Could not open the shared file"
        draw()
    hd.first().then(_cbkac0_22).then(_cbkac0_23).catch(_cbkac0_24)
    return True
def boot():
    draw()
    tries = 0
    def _cbkac0_25():
        tries += 1
        if start() or (tries > 60):
            clearInterval(t)
            if tries > 60:
                state.status = "This app cannot open shared files"
                draw()
    t = setInterval(_cbkac0_25, 250)
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", boot)
else:
    boot()
# a private copy: the Phosphor window that opened this page sends the file's text, and the app opens it as a new document that nothing else shares
def privateCopy():
    origin = decodeURIComponent(om[1]) if (local_ and om) else PHOSPHOR
    # the chat window (Phosphor) and the Tiv code editor may hand a file over; Tiv shows the app in a frame or opens it in a tab
    origins = [origin, "https://tiv.radii-office.com"]
    tivo = regex("[#&]tivo=([^&]*)", "").exec(location.hash)
    if local_ and tivo:
        origins.push(decodeURIComponent(tivo[1]))
    got = False
    def note(text):
        var n = document.createElement("div")
        n.setAttribute("role", "status")
        n.style.cssText = "position:fixed;left:12px;bottom:12px;z-index:2147482000;max-width:min(92vw,420px);font:600 12.5px/1.35 system-ui,-apple-system,\"Segoe UI\",sans-serif;color:#d8f7ff;background:#073a4a;border:1.5px solid #22d3ee;border-radius:12px;padding:8px 12px;box-shadow:0 6px 22px rgba(0,0,0,.25)"
        n.textContent = text
        document.body.appendChild(n)
        def _cbkac0_26():
            n.remove()
        setTimeout(_cbkac0_26, 9000)
    def _cbkac0_27(e):
        if (((got or (origins.indexOf(e.origin) < 0)) or (not e.data)) or (e.data.type != "phosphor-file")) or ((typeof(e.data.text)) != "string"):
            return
        got = True
        d = e.data
        tries = 0
        def _cbkac0_28():
            tries += 1
            C = window.RadiiCollab
            if (window.radiiFileFormat and ((typeof(window.radiiFileFormat.load)) == "function")) and (((not C) or (not C.ready)) or C.ready()):
                clearInterval(t)
                try:
                    window.radiiFileFormat.load(d.text)
                    note(("A private copy of " + String(d.name or "the file").slice(0, 60)) + " is open. Nothing you change here is shared!")
                except Exception as err:
                    note("That file could not be opened: " + (err.message if (err and err.message) else "unknown problem"))
            elif tries > 80:
                clearInterval(t)
                note("This app cannot open that file.")
        t = setInterval(_cbkac0_28, 250)
    window.addEventListener("message", _cbkac0_27)
    def ping():
        target = window.opener or (window.parent if (window.parent != window) else None)
        if not target:
            return
        def _cbkac0_29(o):
            try:
                target.postMessage({"type": "phosphor-ready"}, o)
            except Exception as e:
                # the other window is gone
                pass
        origins.forEach(_cbkac0_29)
    n = 0
    ping()
    def _cbkac0_30():
        js(r"""if (got || ++n > 60) { clearInterval(iv); return; }""")
        ping()
    iv = setInterval(_cbkac0_30, 500)
