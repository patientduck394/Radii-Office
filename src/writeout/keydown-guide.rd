# radix: js strict wrap
# =====================================================================
# Keydown Guide! Opens the Keydown article from OpenDB (the same text, always
# up to date) in a window, drawn with Writeout's own Keydown, so every style
# in it looks the way it will in your page. Search it, jump by heading.
# The article is fetched from OpenDB (opendb/data/entries/keydown.kd, or from
# radii-office.com when this copy runs from a file or the desktop app) and
# kept on this device, so the Guide still opens offline after the first time!
# =====================================================================
REL = "../opendb/data/entries/keydown.kd"
ABS = "https://radii-office.com/opendb/data/entries/keydown.kd"
CK = "writeout_keydown_guide_v1"
text = None
back = None
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def strip(src):
    return String(src).replace(regex(r"\r", "g"), "").replace(regex(r"^---\n[\s\S]*?\n---\n", ""), "")
def load():
    if text:
        return Promise.resolve(text)
    def grab(u):
        def then_r(r):
            if not r.ok:
                raise Error(r.status)
            return r.text()
        return fetch(u, {"cache": "no-cache"}).then(then_r)
    def on_error():
        return grab(ABS)
    def then_t(t):
        text = strip(t)
        try:
            localStorage.setItem(CK, text)
        except Exception as e:
            # too big or blocked: fine
            pass
        return text
    def on_error_2(err):
        kept = None
        try:
            kept = localStorage.getItem(CK)
        except Exception as e:
            pass
        if kept:
            text = kept
            return text
        raise err
    return grab(REL).catch(on_error).then(then_t).catch(on_error_2)
CSS = ".kg-back{position:fixed;inset:0;z-index:2147482000;background:rgba(15,23,42,.5);display:grid;place-items:center;padding:14px;backdrop-filter:blur(3px);font-family:system-ui,-apple-system,\"Segoe UI\",sans-serif}" + ".kg-dlg{color-scheme:light;width:min(1100px,100%);height:min(86vh,860px);display:flex;flex-direction:column;background:var(--kg-bg,#fff);color:var(--kg-ink,#10243a);border-radius:14px;box-shadow:0 24px 70px rgba(0,0,0,.4);overflow:hidden}" + ".kg-head{display:flex;align-items:center;gap:12px;padding:10px 14px;color:#fff;background:linear-gradient(180deg,var(--kg-a1,#38bdf8),var(--kg-a2,#0284c7));font-weight:800;font-size:15px}" + ".kg-head b{white-space:nowrap}.kg-head input{flex:1;min-width:0;border:0;border-radius:999px;padding:7px 14px;font:14px system-ui,sans-serif;color:#10243a;background:rgba(255,255,255,.95)}" + ".kg-x{border:0;background:rgba(255,255,255,.22);color:#fff;border-radius:6px;width:28px;height:28px;font-size:15px;cursor:pointer}" + ".kg-main{flex:1;display:flex;min-height:0}.kg-toc{flex:0 0 220px;overflow:auto;padding:10px 6px;border-right:1px solid rgba(100,116,139,.25);font-size:13px}" + ".kg-toc a{display:block;padding:4px 10px;border-radius:6px;color:inherit;text-decoration:none;cursor:pointer;line-height:1.3}.kg-toc a:hover{background:rgba(2,132,199,.12)}" + ".kg-body{flex:1;overflow:auto;padding:6px 26px 30px;font-size:15px;line-height:1.55}" + ".kg-body h2{font-size:22px;margin:26px 0 8px;padding-bottom:4px;border-bottom:1px solid rgba(100,116,139,.3)}.kg-body ul{padding-left:22px}.kg-body li{margin:3px 0}" + ".kg-body code{font:12.5px ui-monospace,Menlo,Consolas,monospace;background:rgba(100,116,139,.16);border-radius:5px;padding:1px 5px}" + ".kg-msg{padding:40px;text-align:center;color:#64748b}.kg-foot{padding:6px 14px;font-size:11px;color:#64748b;border-top:1px solid rgba(100,116,139,.25)}.kg-foot a{color:inherit}" + ".kg-hide{display:none!important}" + "@media (max-width:760px){.kg-toc{display:none}.kg-body{padding:6px 16px 24px}}"
def close():
    if back:
        document.removeEventListener("keydown", onKey, True)
        back.remove()
        back = None
def onKey(e):
    if e.key == "Escape":
        e.preventDefault()
        close()
# split the article at its "## " headings so each section can be searched and jumped to
def sections(src):
    parts = []
    lines = src.split("\n")
    cur = {"title": "Introduction", "lines": []}
    fence = False
    def each_l(l):
        if regex(r"^```", "").test(l.trim()):
            fence = not fence
        m = not fence and regex(r"^##\s+(.+)", "").exec(l)
        if m:
            parts.push(cur)
            cur = {"title": m[1].trim(), "lines": []}
        cur.lines.push(l)
    lines.forEach(each_l)
    parts.push(cur)
    def keep_p(p):
        return p.lines.join("").trim()
    return parts.filter(keep_p)
def draw(src, box, toc, q):
    secs = sections(src)
    box.innerHTML = ""
    toc.innerHTML = ""
    shown = 0
    def each_s(s, i):
        body = s.lines.join("\n")
        if q and body.toLowerCase().indexOf(q) == -1:
            return
        shown += 1
        sec = document.createElement("section")
        sec.id = "kg-s" + i
        html = ""
        try:
            html = kdDoc.textToHtml(body, {"notes": {}}) if window.kdDoc and kdDoc.textToHtml else "<pre>" + esc(body) + "</pre>"
        except Exception as e:
            html = "<pre>" + esc(body) + "</pre>"
        sec.innerHTML = html
        box.appendChild(sec)
        a = document.createElement("a")
        a.textContent = s.title
        def on_click():
            return sec.scrollIntoView({"behavior": "smooth", "block": "start"})
        a.addEventListener("click", on_click)
        toc.appendChild(a)
    secs.forEach(each_s)
    if not shown:
        box.innerHTML = "<p class=\"kg-msg\">Nothing in the Guide matches that! Try another word!</p>"
    # styles drawn in the page need their helpers (Unique Styles, Keydown Next blocks)
    try:
        if typeof(kdEnsureUniqueStyles) == "function":
            kdEnsureUniqueStyles()
    except Exception as e:
        pass
    try:
        if window.KeydownNext and KeydownNext.run:
            KeydownNext.run(box)
    except Exception as e:
        pass
def open(opts):
    opts = opts or {}
    close()
    if not document.getElementById("kg-css"):
        st = document.createElement("style")
        st.id = "kg-css"
        st.textContent = CSS
        document.head.appendChild(st)
    back = document.createElement("div")
    back.className = "kg-back"
    acc = getComputedStyle(document.body).getPropertyValue("--os-accent").trim()
    if acc:
        back.style.setProperty("--kg-a2", acc)
        back.style.setProperty("--kg-a1", "color-mix(in srgb," + acc + " 60%,#fff)")
    back.innerHTML = "<div class=\"kg-dlg\" role=\"dialog\" aria-label=\"Keydown Guide\"><div class=\"kg-head\"><b>Keydown Guide</b><input type=\"search\" placeholder=\"Search every style, tag and rule\" aria-label=\"Search the Guide\"><button type=\"button\" class=\"kg-x\" title=\"Close\">✕</button></div>" + "<div class=\"kg-main\"><nav class=\"kg-toc\"></nav><div class=\"kg-body kd-doc\"><p class=\"kg-msg\">Fetching the Guide from OpenDB!</p></div></div>" + "<div class=\"kg-foot\">This is the OpenDB article <a href=\"../opendb/index.html#/e/keydown\" target=\"_blank\" rel=\"noopener\">Keydown</a>, public domain (CC0), shown here with Writeout's own Keydown!</div></div>"
    document.body.appendChild(back)
    document.addEventListener("keydown", onKey, True)
    def on_mousedown(e):
        if e.target == back:
            close()
    back.addEventListener("mousedown", on_mousedown)
    back.querySelector(".kg-x").addEventListener("click", close)
    box = back.querySelector(".kg-body")
    toc = back.querySelector(".kg-toc")
    inp = back.querySelector("input")
    def then_src(src):
        if not back:
            return
        draw(src, box, toc, "")
        let t
        def on_input():
            clearTimeout(t)
            def later():
                return draw(src, box, toc, inp.value.trim().toLowerCase())
            t = setTimeout(later, 160)
        inp.addEventListener("input", on_input)
        if opts.q:
            inp.value = opts.q
            draw(src, box, toc, String(opts.q).toLowerCase())
        inp.focus()
    def on_error_3():
        if box:
            box.innerHTML = "<p class=\"kg-msg\">The Guide could not be fetched! It needs an internet connection the first time (it is kept for offline use after that). Close this and try again!</p>"
    load().then(then_src).catch(on_error_3)
window.openKeydownGuide = open
def on_domcontentloaded():
    hb = document.getElementById("help-deck-btn")
    if hb and not document.getElementById("keydown-guide-btn"):
        b = document.createElement("button")
        b.id = "keydown-guide-btn"
        b.className = hb.className
        b.textContent = "Keydown Guide"
        def on_click_2():
            return open()
        b.addEventListener("click", on_click_2)
        hb.insertAdjacentElement("afterend", b)
document.addEventListener("DOMContentLoaded", on_domcontentloaded)
