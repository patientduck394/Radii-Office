# radix: js strict wrap
# Radii Plugins: plugins that extend Writeout, Flowbin and Pally. One small core shared by the three apps; each app plugs in its own "host" (what a plugin may touch).
# A plugin is a piece of JavaScript. It runs inside the page, so it can do anything the app can do: only install plugins you trust! Plugins are kept in this
# browser (localStorage), can be turned on and off, and are removed cleanly (their commands, styles and listeners go away). Uncopyright.
R = (window.RadiiPlugins := window.RadiiPlugins or {})
apps = {}
MAX = 200 * 1024
def fn_s(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
esc = fn_s
def fn_app(app):
    return "radii_plugins_" + app
K = fn_app
def fn_app_2(app):
    try:
        var l = JSON.parse(localStorage.getItem(K(app)) or "[]")
        return l if Array.isArray(l) else []
    except Exception as e:
        return []
load = fn_app_2
def fn_app_3(app):
    try:
        def map_p(p):
            return {"id": p.id, "name": p.name, "version": p.version, "description": p.description, "author": p.author, "license": p.license, "code": p.code, "enabled": p.enabled, "added": p.added}
        localStorage.setItem(K(app), JSON.stringify(apps[app].list.map(map_p)))
    except Exception as e:
        # storage may be blocked
        pass
save = fn_app_3
def fn_s_2(s):
    h = 5381
    cfor var i = 0; i < s.length; i += 1:
        h = (h << 5) + h + s.charCodeAt(i) | 0
    return (h >>> 0).toString(36)
hash = fn_s_2
# a plugin can start with a header comment:  // ==Plugin==  // @name Word counter  // @description ...  // @version 1.0  // @author me  // ==/Plugin==
def readMeta(code):
    m = regex(r"==Plugin==([\s\S]*?)==\/Plugin==", "").exec(code)
    meta = {}
    if m:
        def each_l(l):
            x = regex(r"@(\w+)[ \t]*=?[ \t]*(.*)$", "").exec(l)
            if x:
                meta[x[1]] = x[2].trim()
        m[1].split("\n").forEach(each_l)
    return meta
# PluginScript plugins start with one line saying which app they help (required):   helping Writeout   or   helping Writeout, Pally
# The line is taken out before the script runs (its place is kept empty so error line numbers stay right).
APP_NAMES = {"writeout": "Writeout", "flowbin": "Flowbin", "pally": "Pally"}
def readHelping(code):
    m = regex(r"^helping[ \t]+([^\n#]*?)[ \t]*(#[^\n]*)?$", "m").exec(String(code))
    if not m:
        return {"apps": [], "names": [], "code": code, "problem": "Add a line near the top that says which app your plugin helps, for example:  helping Writeout"}
    parts = m[1].split(regex(r"\s*(?:,|\band\b)\s*", "")).filter(Boolean)
    var apps = []
    names = []
    bad = None
    def each_x(x):
        k = x.toLowerCase()
        if APP_NAMES[k]:
            if apps.indexOf(k) < 0:
                apps.push(k)
                names.push(APP_NAMES[k])
        elif not bad:
            bad = x
    parts.forEach(each_x)
    if bad or not apps.length:
        return {"apps": [], "names": [], "code": code, "problem": "I do not know the app \"" + (bad or "") + "\" in your helping line. The apps are Writeout, Flowbin and Pally."}
    return {"apps": apps, "names": names, "code": String(code).replace(m[0], ""), "problem": ""}
def toast(app, msg):
    a = apps[app]
    if a and a.host and a.host.toast:
        a.host.toast(msg)
    else:
        try:
            console.log("[plugins] " + msg)
        except Exception as e:
            # none
            pass
# the object a plugin receives (api): the same for every app, plus what the app's host adds under api.<app>
def makeApi(a, p):
    scope = p.id
    def toast_2(m):
        toast(a.name, String(m))
    def command_2(c):
        # a command shows in the app's Plugins menu: api.command({ id, label, hint, run })
        if not c or not c.label or typeof(c.run) != "function":
            raise Error("A command needs a label and a run function")
        cid = scope + ":" + (c.id or c.label)
        a.cmds.set(cid, {"id": cid, "plugin": p.name, "label": String(c.label), "hint": String(c.hint) if c.hint else "", "run": c.run, "key": c.key or ""})
        p._cmds.push(cid)
        a.changed()
        return cid
    def on_2(ev, fn):
        if typeof(fn) != "function":
            return
        (a.handlers[ev] := a.handlers[ev] or []).push({"plugin": p.id, "fn": fn})
    def style_2(css):
        s = document.createElement("style")
        s.setAttribute("data-plugin", p.id)
        s.textContent = String(css or "")
        document.head.appendChild(s)
        p._els.push(s)
        return s
    def on_unload(fn):
        if typeof(fn) == "function":
            p._off.push(fn)
    def get_2(k, d):
        try:
            var v = localStorage.getItem("radii_pl_" + a.name + "_" + p.id + "_" + k)
            return d if v == None else JSON.parse(v)
        except Exception as e:
            return d
    def set_2(k, v):
        try:
            localStorage.setItem("radii_pl_" + a.name + "_" + p.id + "_" + k, JSON.stringify(v))
        except Exception as e:
            # full
            pass
    def remove_2(k):
        try:
            localStorage.removeItem("radii_pl_" + a.name + "_" + p.id + "_" + k)
        except Exception as e:
            # none
            pass
    def keydown_style_2(open, close, css):
        # a Keydown style made from CSS, known in every document of the app:  api.keydownStyle('[[', ']]', 'background:#ff4400; &::before{content:"★ "}')  or just a name: api.keydownStyle('hot', css) makes {hot}text{/hot}
        KN = window.KeydownNext
        if not KN or not KN.defineStyle:
            raise Error("Keydown styles need Keydown Next, and this app does not have it")
        if css == undefined:
            css = close
            close = None
        open = String(open)
        if not close and regex(r"^[A-Za-z][\w-]*$", "").test(open):
            close = "{/" + open + "}"
            open = "{" + open + "}"
        KN.defineStyle(open, close or open, css)
        p._kd = p._kd or []
        p._kd.push(open)
        def push_fn():
            try:
                KN.removeStyle(open)
            except Exception as e:
                # gone
                pass
        p._off.push(push_fn)
        return open
    def keydown_css_2(text, css):
        # the inline form that carries its CSS:  [text]{css='...'}
        return "[" + String(text) + "]{css=\"" + String(css).replace(regex(r'"', "g"), "'").replace(regex(r"\n", "g"), " ") + "\"}"
    def dialog_2(title, body, buttons):
        return dialog(title, body, buttons)
    def prompt_2(q, d):
        return window.prompt(q, "" if d == None else d)
    def confirm_2(q):
        return window.confirm(q)
    api = {"app": a.name, "id": p.id, "name": p.name, "toast": toast_2, "command": command_2, "on": on_2, "style": style_2, "onUnload": on_unload, "storage": {"get": get_2, "set": set_2, "remove": remove_2}, "keydownStyle": keydown_style_2, "keydownCss": keydown_css_2, "dialog": dialog_2, "prompt": prompt_2, "confirm": confirm_2}
    if a.host and a.host.api:
        var extra = a.host.api(api, p) or {}
        def each_k(k):
            api[k] = extra[k]
        Object.keys(extra).forEach(each_k)
    return api
# PluginScript (a Python-like language, see pluginscript.js): what a script can call. The app's host adds its own functions with host.script(api).
def scriptGlobals(a, p, api):
    g = {}
    g.app = a.name
    g.plugin_name = p.name
    def toast_3(m):
        api.toast("" if m == None else String(m))
        return None
    g.toast = toast_3
    def command_3(label, fn, o):
        def fn_f(f, opts):
            def run_2():
                return f()
            api.command({"label": String(label), "hint": String(opts.hint) if opts and opts.hint else "", "run": run_2})
            return f
        reg = fn_f
        if typeof(fn) != "function":
            def fn_f_2(f):
                return reg(f, fn)
            return fn_f_2
        # used as a decorator: @command("Label")
        reg(fn, o)
        return None
    g.command = command_3
    def on_3(ev, fn):
        def fn_f_3(f):
            def on_fn(d):
                f(d)
            api.on(String(ev), on_fn)
            return f
        reg = fn_f_3
        if typeof(fn) != "function":
            return reg
        reg(fn)
        return None
    g.on = on_3
    def style_3(css):
        api.style(css)
        return None
    g.style = style_3
    # Keydown styles from CSS:  keydown_style("hot", "background:#ff4400; color:#fff; &::before{content:'★ '}")  then {hot}text{/hot} works in every document.
    # keydown_style("[[", "]]", css) picks your own markers. keydown_css("text", css) gives the text  [text]{css="..."}  that carries its own CSS.
    def keydown_style_3(a1, a2, a3):
        return api.keydownStyle(a1, a2) if a3 == undefined else api.keydownStyle(a1, a2, a3)
    g.keydown_style = keydown_style_3
    def keydown_unstyle_2(open):
        KN = window.KeydownNext
        if KN and KN.removeStyle:
            KN.removeStyle(String(open))
        return None
    g.keydown_unstyle = keydown_unstyle_2
    def keydown_css_3(text, css):
        return api.keydownCss(text, css)
    g.keydown_css = keydown_css_3
    def storage_get_2(k, d):
        v = api.storage.get(String(k), None if d == undefined else d)
        return v
    g.storage_get = storage_get_2
    def storage_set_2(k, v):
        api.storage.set(String(k), v)
        return None
    g.storage_set = storage_set_2
    def storage_remove_2(k):
        api.storage.remove(String(k))
        return None
    g.storage_remove = storage_remove_2
    def ask_2(q, d):
        v = window.prompt(String(q), "" if d == None else String(d))
        return None if v is null else v
    g.ask = ask_2
    def confirm_3(q):
        return window.confirm(String(q))
    g.confirm = confirm_3
    def dialog_3(title, text):
        dialog(String(title), "<div style=\"white-space:pre-wrap\">" + esc(String("" if text == None else text)) + "</div>", [{"label": "OK", "primary": True}])
        return None
    g.dialog = dialog_3
    def today_2():
        return Date().toISOString().slice(0, 10)
    g.today = today_2
    def now_2():
        return Date().toISOString().slice(0, 19).replace("T", " ")
    g.now = now_2
    if a.host and a.host.script:
        var extra = a.host.script(api, p) or {}
        def each_k_2(k):
            g[k] = extra[k]
        Object.keys(extra).forEach(each_k_2)
    return g
def run(a, p):
    p._cmds = []
    p._els = []
    p._off = []
    p.error = ""
    try:
        var api = makeApi(a, p)
        if window.PluginScript and PluginScript.looksLike(p.code):
            p.lang = "PluginScript"
            var h = readHelping(p.code)
            # every PluginScript plugin says which app it helps, like:  helping Writeout
            if h.problem:
                raise Error(h.problem)
            if h.apps.indexOf(a.name) < 0:
                p.error = "This plugin helps " + h.names.join(" and ") + ", so it stays off in " + a.name.charAt(0).toUpperCase() + a.name.slice(1) + "."
                p.running = False
                p.skipped = True
                return
            p.skipped = False
            def print_2(s):
                try:
                    console.log("[" + p.name + "] " + s)
                except Exception as e:
                    # none
                    pass
            PluginScript.run(h.code, scriptGlobals(a, p, api), {"print": print_2})
        else:
            p.lang = "JavaScript"
            Function("api", "Radii", "\"use strict\";\n" + p.code + "\n//# sourceURL=radii-plugin-" + p.id + ".js")(api, api)
        p.running = True
    except Exception as e:
        p.error = String(e) if e and e.ps else e and e.message or String(e)
        p.running = False
        unload(a, p)
        toast(a.name, "The plugin " + p.name + " hit a problem: " + p.error)
def unload(a, p):
    def each_f(f):
        try:
            f()
        except Exception as e:
            # ignore
            pass
    (p._off or []).forEach(each_f)
    def each_c(c):
        a.cmds.delete(c)
    (p._cmds or []).forEach(each_c)
    def each_n(n):
        n.remove()
    (p._els or []).forEach(each_n)
    def each_ev(ev):
        def keep_h(h):
            return h.plugin != p.id
        a.handlers[ev] = a.handlers[ev].filter(keep_h)
    Object.keys(a.handlers).forEach(each_ev)
    p._cmds = []
    p._els = []
    p._off = []
    p.running = False
    a.changed()
# ---------- the public side ----------
def init_2(name, host):
    def changed_2():
        def each_f_2(f):
            try:
                f()
            except Exception as e:
                # ignore
                pass
        a.listeners.forEach(each_f_2)
    a = (apps[name] := {"name": name, "host": host or {}, "list": load(name), "cmds": Map(), "handlers": {}, "listeners": [], "changed": changed_2})
    def each_p(p):
        if p.enabled != False:
            run(a, p)
    a.list.forEach(each_p)
    return R
R.init = init_2
def list_2(app):
    return apps[app].list if apps[app] else []
R.list = list_2
def commands_2(app):
    return Array.from(apps[app].cmds.values()) if apps[app] else []
R.commands = commands_2
def on_change(app, fn):
    if apps[app]:
        apps[app].listeners.push(fn)
R.onChange = on_change
def emit_2(app, ev, data):
    a = apps[app]
    if not a or not a.handlers[ev]:
        return
    def each_h(h):
        try:
            h.fn(data)
        except Exception as e:
            toast(app, "A plugin failed on " + ev + ": " + (e and e.message or e))
    a.handlers[ev].slice().forEach(each_h)
R.emit = emit_2
def install_2(app, code, fallbackName):
    a = apps[app]
    if not a:
        raise Error("Plugins are not ready yet")
    code = String(code or "")
    if code.trim().length < 5:
        raise Error("That plugin is empty")
    if code.length > MAX:
        raise Error("That plugin is too big (up to 200 KB)")
    meta = readMeta(code)
    name = (meta.name or fallbackName or "Plugin").slice(0, 60)
    id = name.toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "").slice(0, 30) + "-" + hash(name)
    def keep_p(p):
        return p.id == id
    old = a.list.filter(keep_p)[0]
    if old:
        unload(a, old)
        def keep_p_2(p):
            return p != old
        a.list = a.list.filter(keep_p_2)
    p = {"id": id, "name": name, "version": meta.version or "1.0", "description": meta.description or "", "author": meta.author or "", "license": meta.license or "", "code": code, "enabled": True, "added": Date.now()}
    a.list.push(p)
    save(app)
    run(a, p)
    a.changed()
    return p
R.install = install_2
def set_enabled(app, id, on):
    def keep_x(x):
        return x.id == id
    a = apps[app]
    p = a and a.list.filter(keep_x)[0]
    if not p:
        return
    p.enabled = not not on
    if on:
        run(a, p)
    else:
        unload(a, p)
    save(app)
    a.changed()
R.setEnabled = set_enabled
def remove_3(app, id):
    def keep_x_2(x):
        return x.id == id
    a = apps[app]
    p = a and a.list.filter(keep_x_2)[0]
    if not p:
        return
    unload(a, p)
    def keep_x_3(x):
        return x != p
    a.list = a.list.filter(keep_x_3)
    save(app)
    a.changed()
R.remove = remove_3
def run_command(app, id):
    c = apps[app] and apps[app].cmds.get(id)
    if not c:
        return
    try:
        var r = c.run()
        if r and r.catch:
            def on_error(e):
                toast(app, "The command failed: " + (String(e) if e and e.ps else e and e.message or e))
            r.catch(on_error)
    except Exception as e:
        toast(app, "The command failed: " + (String(e) if e and e.ps else e and e.message or e))
R.runCommand = run_command
# ---------- syntax highlighting (own tokenizer: PluginScript and JavaScript) ----------
PY_KW = "helping def return if elif else while for in break continue pass and or not is lambda try except finally raise global import from as del"
JS_KW = "function var let const return if else for while do break continue new this typeof instanceof try catch finally throw switch case default in of class extends async await"
PY_BI = "print len range str int float bool list dict sum min max abs round sorted reversed enumerate zip map filter any all type isinstance sqrt sin cos tan floor ceil pi random randint choice shuffle clamp ask confirm toast command on dialog storage_get storage_set storage_remove today now style Exception keydown_style keydown_unstyle keydown_css"
def fn_s_3(s):
    return RegExp("^(?:" + s.split(" ").join("|") + ")$")
wordRe = fn_s_3
RE_PYKW = wordRe(PY_KW)
RE_JSKW = wordRe(JS_KW)
RE_PYBI = wordRe(PY_BI)
def hlEsc(s):
    return s.replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
def span(c, s):
    return "<span class=\"rpl-" + c + "\">" + hlEsc(s) + "</span>"
def highlight(code, lang):
    js_ = lang == "JavaScript"
    out = ""
    re = regex("(\\/\\/[^\\n]*|\\/\\*[\\s\\S]*?\\*\\/)|(`(?:\\\\.|[^`\\\\])*`|\"(?:\\\\.|[^\"\\\\\\n])*\"|'(?:\\\\.|[^'\\\\\\n])*')|(\\b\\d[\\d_]*\\.?\\d*(?:[eE][+-]?\\d+)?\\b)|([A-Za-z_$][\\w$]*)|([\\s\\S])", "g") if js_ else regex("(#[^\\n]*)|(\"\"\"[\\s\\S]*?\"\"\"|'''[\\s\\S]*?'''|[fFrRbB]{0,2}\"(?:\\\\.|[^\"\\\\\\n])*\"|[fFrRbB]{0,2}'(?:\\\\.|[^'\\\\\\n])*')|(@[A-Za-z_]\\w*)|(\\b\\d[\\d_]*\\.?\\d*(?:[eE][+-]?\\d+)?\\b)|([A-Za-z_]\\w*)|([\\s\\S])", "g")
    var m
    prevWord = ""
    while (m := re.exec(code)):
        if m[1] != undefined:
            out += "<span class=\"rpl-c\">" + hlEsc(m[1]).replace(regex(r"(@\w+)", "g"), "<span class=\"rpl-meta\">$1</span>") + "</span>"
            continue
        if m[2] != undefined:
            var isF = not js_ and regex(r"^[fF]", "").test(m[2]) or js_ and m[2][0] == "`"
            out += "<span class=\"rpl-s\">" + hlEsc(m[2]).replace(regex(r"(\{[^{}\n]*\}|\$\{[^}\n]*\})", "g"), "</span><span class=\"rpl-i\">$1</span><span class=\"rpl-s\">") + "</span>" if isF else span("s", m[2])
            continue
        if not js_ and m[3] != undefined:
            out += span("d", m[3])
            prevWord = ""
            continue
        var numI = 3 if js_ else 4
        var idI = 4 if js_ else 5
        var chI = 5 if js_ else 6
        if m[numI] != undefined:
            out += span("n", m[numI])
            continue
        if m[idI] != undefined:
            var w = m[idI]
            var next = code.charAt(re.lastIndex)
            var nextNonSpace = code.slice(re.lastIndex).match(regex(r"^\s*(.)", ""))
            if RE_JSKW.test(w) if js_ else RE_PYKW.test(w):
                out += span("k", w)
                prevWord = w
                continue
            if regex(r"^(True|False|None|true|false|null|undefined)$", "").test(w):
                out += span("b", w)
                prevWord = ""
                continue
            if not js_ and prevWord == "def":
                out += span("f", w)
                prevWord = ""
                continue
            if js_ and prevWord == "function":
                out += span("f", w)
                prevWord = ""
                continue
            if not js_ and RE_PYBI.test(w):
                out += span("bi", w)
                prevWord = ""
                continue
            if js_ and (w == "api" or w == "Radii" or w == "window" or w == "document"):
                out += span("bi", w)
                prevWord = ""
                continue
            if nextNonSpace and nextNonSpace[1] == "(":
                out += span("fc", w)
                prevWord = ""
                continue
            out += hlEsc(w)
            prevWord = ""
            continue
        out += hlEsc(m[chI])
        if regex(r"\S", "").test(m[chI]):
            prevWord = ""
    return out
R.highlight = highlight
# ---------- the Plugins window ----------
ICON = {"puzzle": "<svg viewBox=\"0 0 24 24\" width=\"20\" height=\"20\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M10 4a2 2 0 1 1 4 0v1h3a2 2 0 0 1 2 2v3h-1a2 2 0 1 0 0 4h1v3a2 2 0 0 1-2 2h-3v-1a2 2 0 1 0-4 0v1H7a2 2 0 0 1-2-2v-3h1a2 2 0 1 0 0-4H5V7a2 2 0 0 1 2-2h3z\"/></svg>", "x": "<svg viewBox=\"0 0 24 24\" width=\"18\" height=\"18\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"><path d=\"M6 6l12 12M18 6L6 18\"/></svg>", "code": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M8 8l-4 4 4 4M16 8l4 4-4 4M13.5 6l-3 12\"/></svg>", "trash": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M4 7h16M10 11v6M14 11v6M6 7l1 12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2l1-12M9 7V4h6v3\"/></svg>", "plus": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\"><path d=\"M12 5v14M5 12h14\"/></svg>", "check": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M5 13l4 4L19 7\"/></svg>", "copy": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"9\" y=\"9\" width=\"11\" height=\"11\" rx=\"2\"/><path d=\"M5 15V6a2 2 0 0 1 2-2h8\"/></svg>", "up": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M12 16V5M7 9l5-5 5 5M5 20h14\"/></svg>", "link": "<svg viewBox=\"0 0 24 24\" width=\"16\" height=\"16\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1\"/></svg>"}
CSS = "" + ".rpl-back{--ac:#4f8cff;--bg:light-dark(#fff,#16171b);--bg2:light-dark(#f4f5f8,#1e2026);--bg3:light-dark(#eaecf2,#272a32);--ln:light-dark(#e1e4ec,#2c2f38);--tx:light-dark(#14161c,#eceef3);--dim:light-dark(#646a7a,#9aa0b0);position:fixed;inset:0;z-index:2147483000;background:rgba(8,10,16,.55);-webkit-backdrop-filter:blur(6px);backdrop-filter:blur(6px);display:grid;place-items:center;font:14px/1.5 system-ui,-apple-system,\"Segoe UI\",sans-serif;animation:rplFade .18s ease-out}" + "@keyframes rplFade{from{opacity:0}}@keyframes rplPop{from{opacity:0;transform:translateY(12px) scale(.98)}}" + ".rpl-win{width:min(900px,96vw);height:min(780px,92vh);display:flex;flex-direction:column;border-radius:22px;background:var(--bg);color:var(--tx);border:1px solid var(--ln);box-shadow:0 30px 90px rgba(0,0,0,.5),0 0 0 1px rgba(255,255,255,.02) inset;overflow:hidden;animation:rplPop .26s cubic-bezier(.2,.9,.3,1)}" + ".rpl-win.sm{height:auto;max-height:90vh;width:min(560px,94vw)}" + ".rpl-head{display:flex;align-items:center;gap:14px;padding:18px 22px 14px}.rpl-logo{width:44px;height:44px;border-radius:14px;display:grid;place-items:center;color:#fff;background:linear-gradient(135deg,#4f8cff,#9b6bff);box-shadow:0 6px 18px rgba(79,140,255,.35)}" + ".rpl-head h2{margin:0;font-size:19px;letter-spacing:-.01em}.rpl-head small{display:block;color:var(--dim);font-size:12.5px;margin-top:1px}.rpl-grow{flex:1;min-width:0}" + ".rpl-x{width:36px;height:36px;border-radius:12px;border:1px solid var(--ln);background:var(--bg2);color:var(--dim);display:grid;place-items:center;cursor:pointer;transition:.15s}.rpl-x:hover{color:var(--tx);background:var(--bg3)}" + ".rpl-tabs{display:flex;gap:6px;padding:0 22px 14px;border-bottom:1px solid var(--ln);overflow-x:auto}.rpl-tab{font:inherit;font-weight:600;font-size:13px;padding:8px 14px;border-radius:999px;border:1px solid transparent;background:transparent;color:var(--dim);cursor:pointer;white-space:nowrap;transition:.15s}.rpl-tab:hover{color:var(--tx);background:var(--bg2)}.rpl-tab.on{background:var(--ac);color:#fff;box-shadow:0 4px 14px rgba(79,140,255,.35)}.rpl-tab em{font-style:normal;opacity:.75;margin-left:5px;font-weight:500}" + ".rpl-body{flex:1;overflow:auto;padding:18px 22px 24px;display:grid;gap:14px;align-content:start}.rpl-foot{display:flex;gap:8px;justify-content:flex-end;padding:12px 22px;border-top:1px solid var(--ln)}" + ".rpl-warn{display:flex;gap:10px;align-items:flex-start;padding:11px 14px;border-radius:14px;background:light-dark(#fff6e0,#2a2312);border:1px solid light-dark(#f2d58a,#5b4a1b);color:light-dark(#6b4a00,#f0d58f);font-size:13px}" + ".rpl-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(360px,1fr));gap:12px}" + ".rpl-card{display:grid;grid-template-columns:auto 1fr auto;gap:4px 14px;align-items:center;padding:14px;border-radius:18px;border:1px solid var(--ln);background:var(--bg2);transition:.15s}.rpl-card:hover{border-color:color-mix(in srgb,var(--ac) 45%,var(--ln));transform:translateY(-1px);box-shadow:0 10px 30px rgba(0,0,0,.12)}.rpl-card.off{opacity:.62}" + ".rpl-av{grid-row:span 2;width:48px;height:48px;border-radius:15px;display:grid;place-items:center;color:#fff;font-weight:800;font-size:17px;letter-spacing:-.02em;text-shadow:0 1px 2px rgba(0,0,0,.25)}" + ".rpl-ttl{display:flex;gap:8px;align-items:center;flex-wrap:wrap;min-width:0}.rpl-ttl b{font-size:15px}.rpl-desc{grid-column:2/4;color:var(--dim);font-size:13px}.rpl-meta-row{grid-column:2/4;display:flex;gap:6px;flex-wrap:wrap;margin-top:2px}" + ".rpl-chip{display:inline-flex;align-items:center;gap:4px;padding:2px 9px;border-radius:999px;font-size:11.5px;font-weight:600;background:var(--bg3);color:var(--dim);border:1px solid var(--ln)}.rpl-chip.ps{background:light-dark(#e8f0ff,#1a2a4d);color:light-dark(#2457c5,#8fb3ff);border-color:transparent}.rpl-chip.js{background:light-dark(#fff3d6,#3a3115);color:light-dark(#8a6200,#ffd978);border-color:transparent}.rpl-chip.lic{background:light-dark(#e6f7ec,#16301f);color:light-dark(#1b7a3d,#7ee2a0);border-color:transparent}.rpl-chip.cmd{background:transparent;font-family:ui-monospace,Menlo,monospace;font-weight:500}" + ".rpl-act{display:flex;gap:6px;align-items:center}.rpl-btn{font:inherit;font-weight:600;font-size:13px;display:inline-flex;align-items:center;gap:6px;padding:8px 14px;border-radius:12px;border:1px solid var(--ln);background:var(--bg);color:var(--tx);cursor:pointer;transition:.15s;white-space:nowrap}.rpl-btn:hover{background:var(--bg3)}.rpl-btn:disabled{opacity:.55;cursor:default}.rpl-btn.pri{background:var(--ac);border-color:var(--ac);color:#fff;box-shadow:0 4px 14px rgba(79,140,255,.35)}.rpl-btn.pri:hover{filter:brightness(1.08)}.rpl-btn.pri:disabled{box-shadow:none;background:var(--bg3);color:var(--dim);border-color:var(--ln)}.rpl-btn.dng{color:#e5484d}.rpl-btn.dng:hover{background:rgba(229,72,77,.12)}.rpl-btn.ic{padding:8px 10px}" + ".rpl-sw{position:relative;width:42px;height:24px;flex:none}.rpl-sw input{position:absolute;inset:0;opacity:0;margin:0;cursor:pointer;z-index:1}.rpl-sw i{position:absolute;inset:0;border-radius:999px;background:var(--bg3);border:1px solid var(--ln);transition:.18s}.rpl-sw i::after{content:\"\";position:absolute;left:2px;top:2px;width:18px;height:18px;border-radius:50%;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.35);transition:.18s}.rpl-sw input:checked+i{background:var(--ac);border-color:var(--ac)}.rpl-sw input:checked+i::after{transform:translateX(18px)}" + ".rpl-err{grid-column:2/4;color:#e5484d;font-size:12.5px}.rpl-empty{text-align:center;color:var(--dim);padding:34px 10px;border:1.5px dashed var(--ln);border-radius:18px}.rpl-empty b{display:block;color:var(--tx);font-size:15px;margin-bottom:4px}" + ".rpl-h{margin:4px 0 -2px;font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:.08em;color:var(--dim)}.rpl-note{color:var(--dim);font-size:13px}" + ".rpl-ed{position:relative;border-radius:16px;border:1px solid var(--ln);background:light-dark(#fbfbfd,#0f1014);overflow:hidden}.rpl-ed:focus-within{border-color:var(--ac);box-shadow:0 0 0 3px color-mix(in srgb,var(--ac) 25%,transparent)}" + ".rpl-ed pre,.rpl-ed textarea{margin:0;padding:14px 16px 14px 56px;font:12.5px/1.6 ui-monospace,\"SF Mono\",Menlo,Consolas,monospace;tab-size:4;white-space:pre;border:0;width:100%;box-sizing:border-box;letter-spacing:0}.rpl-ed pre{position:absolute;inset:0;overflow:hidden;pointer-events:none;color:var(--tx)}.rpl-ed textarea{position:relative;display:block;background:transparent;color:transparent;caret-color:var(--tx);resize:none;outline:none;overflow:auto;min-height:230px}.rpl-ed textarea::selection{background:color-mix(in srgb,var(--ac) 35%,transparent);color:transparent}" + ".rpl-gut{position:absolute;left:0;top:0;bottom:0;width:42px;padding:14px 8px 14px 0;box-sizing:border-box;text-align:right;color:var(--dim);opacity:.55;font:12.5px/1.6 ui-monospace,\"SF Mono\",Menlo,monospace;background:light-dark(#f3f4f8,#14151a);border-right:1px solid var(--ln);overflow:hidden;white-space:pre;user-select:none;pointer-events:none}" + ".rpl-view{border-radius:16px;border:1px solid var(--ln);background:light-dark(#fbfbfd,#0f1014);overflow:auto;max-height:62vh;position:relative}.rpl-view pre{margin:0;padding:14px 16px 14px 56px;font:12.5px/1.6 ui-monospace,\"SF Mono\",Menlo,monospace;white-space:pre;tab-size:4;color:var(--tx)}" + ".rpl-c{color:light-dark(#8a909e,#6b7285);font-style:italic}.rpl-meta{color:light-dark(#b05a00,#ffb454);font-style:normal;font-weight:600}.rpl-s{color:light-dark(#18794e,#8fd694)}.rpl-i{color:light-dark(#9a3da8,#e19cf0)}.rpl-n{color:light-dark(#b25a00,#ffb26b)}.rpl-k{color:light-dark(#a626a4,#d291f0);font-weight:600}.rpl-b{color:light-dark(#b25a00,#ffb26b);font-weight:600}.rpl-f{color:light-dark(#0b5fd8,#7db5ff);font-weight:600}.rpl-fc{color:light-dark(#0b5fd8,#7db5ff)}.rpl-bi{color:light-dark(#0b7285,#6ad6e4)}.rpl-d{color:light-dark(#9a3da8,#e19cf0);font-weight:600}" + ".rpl-in{font:inherit;width:100%;box-sizing:border-box;padding:10px 12px;border-radius:12px;border:1px solid var(--ln);background:var(--bg2);color:var(--tx)}.rpl-in:focus{outline:none;border-color:var(--ac);box-shadow:0 0 0 3px color-mix(in srgb,var(--ac) 25%,transparent)}" + ".rpl-row{display:flex;gap:8px;align-items:center;flex-wrap:wrap}.rpl-doc{padding:12px 14px;border-radius:14px;background:var(--bg2);border:1px solid var(--ln);font-size:12.5px;color:var(--dim)}.rpl-doc code{font-family:ui-monospace,Menlo,monospace;color:var(--tx)}" + ".rpl-toast{position:absolute;left:50%;bottom:18px;transform:translateX(-50%);padding:8px 14px;border-radius:12px;background:var(--tx);color:var(--bg);font-weight:600;font-size:13px;animation:rplPop .2s}"
def ensureCss():
    s = document.getElementById("rpl-css")
    if not s:
        s = document.createElement("style")
        s.id = "rpl-css"
        document.head.appendChild(s)
    if s.textContent != CSS:
        s.textContent = CSS
def mk(tag, cls, html):
    n = document.createElement(tag)
    if cls:
        n.className = cls
    if html != None:
        n.innerHTML = html
    return n
HUES = [[217, 262], [168, 205], [338, 12], [28, 48], [262, 312], [142, 175], [195, 228], [8, 345]]
def avatar(name):
    h = hash(name)
    pair = HUES[parseInt(h, 36) % HUES.length]
    words = String(name).split(regex(r"\s+", "")).filter(Boolean)
    ini = ((words[0] or "?")[0] + (words[1][0] if words[1] else (words[0] or "")[1] or "")).toUpperCase()
    return "<div class=\"rpl-av\" style=\"background:linear-gradient(135deg,hsl(" + pair[0] + " 80% 58%),hsl(" + pair[1] + " 78% 52%))\">" + esc(ini) + "</div>"
def cmdNames(code):
    out = []
    re = regex("(?:@command|command)\\s*\\(\\s*(?:label\\s*=\\s*)?[\"']([^\"']+)[\"']|label\\s*:\\s*[\"']([^\"']+)[\"']", "g")
    var m
    while (m := re.exec(code)) and out.length < 12:
        out.push(m[1] or m[2])
    return out
def langOf(code):
    return "PluginScript" if window.PluginScript and PluginScript.looksLike(code) else "JavaScript"
def dialog(title, body, buttons, opts):
    ensureCss()
    opts = opts or {}
    def fn_resolve(resolve):
        back = mk("div", "rpl-back")
        win = mk("div", "rpl-win sm")
        head = mk("div", "rpl-head")
        x = mk("button", "rpl-x", ICON.x)
        bd = mk("div", "rpl-body")
        ft = mk("div", "rpl-foot")
        def fn_v(v):
            back.remove()
            document.removeEventListener("keydown", onKey, True)
            resolve(v)
        def fn_e(e):
            if e.key == "Escape":
                e.stopPropagation()
                done(undefined)
        done = fn_v
        onKey = fn_e
        head.innerHTML = "<div class=\"rpl-grow\"><h2>" + esc(title) + "</h2></div>"
        def onclick_2():
            done(undefined)
        x.onclick = onclick_2
        head.appendChild(x)
        if typeof(body) == "string":
            bd.innerHTML = body
        elif body:
            bd.appendChild(body)
        def each_b(b):
            n = mk("button", "rpl-btn" + (" pri" if b.primary else ""), esc(b.label))
            def onclick_3():
                done(b.label if b.value == undefined else b.value)
            n.onclick = onclick_3
            ft.appendChild(n)
        (buttons or []).forEach(each_b)
        win.appendChild(head)
        win.appendChild(bd)
        if buttons and buttons.length:
            win.appendChild(ft)
        back.appendChild(win)
        def on_mousedown(e):
            if e.target == back:
                done(undefined)
        back.addEventListener("mousedown", on_mousedown)
        document.addEventListener("keydown", onKey, True)
        document.body.appendChild(back)
    return Promise(fn_resolve)
R.dialog = dialog
# a read-only, highlighted view of some code, with line numbers and a Copy button
def codeView(title, code, lang):
    ensureCss()
    wrap = mk("div")
    box = mk("div", "rpl-view")
    gut = mk("div", "rpl-gut")
    pre = mk("pre")
    pre.innerHTML = highlight(code, lang) + "\n"
    n = code.split("\n").length
    def map_2(_, i):
        return i + 1
    gut.textContent = Array.apply(None, Array(n)).map(map_2).join("\n")
    gut.style.position = "sticky"
    gut.style.float = "left"
    gut.style.height = "auto"
    gut.style.minHeight = "100%"
    box.appendChild(gut)
    box.appendChild(pre)
    wrap.appendChild(box)
    copy = mk("button", "rpl-btn", ICON.copy + "Copy code")
    def onclick_4():
        def then_2():
            copy.innerHTML = ICON.check + "Copied!"
        def then_3():
            copy.textContent = "Press Ctrl+C"
        (navigator.clipboard.writeText(code) if navigator.clipboard else Promise.reject()).then(then_2, then_3)
    copy.onclick = onclick_4
    d = dialog(title, wrap, [])
    wins = document.querySelectorAll(".rpl-win.sm")
    w = wins[wins.length - 1]
    if w:
        w.classList.remove("sm")
        w.style.height = "auto"
        w.style.maxHeight = "88vh"
        var ft = mk("div", "rpl-foot")
        ft.appendChild(copy)
        w.appendChild(ft)
    return d
def open_manager(app):
    a = apps[app]
    if not a:
        return
    ensureCss()
    tab = "installed"
    presets = a.host.presets and a.host.presets() or []
    examples = a.host.examples and a.host.examples() or []
    appName = app[0].toUpperCase() + app.slice(1)
    back = mk("div", "rpl-back")
    win = mk("div", "rpl-win")
    head = mk("div", "rpl-head")
    tabs = mk("div", "rpl-tabs")
    body = mk("div", "rpl-body")
    def fn_2():
        back.remove()
        document.removeEventListener("keydown", onKey, True)
    def fn_e_2(e):
        if e.key == "Escape" and not document.querySelector(".rpl-back ~ .rpl-back"):
            e.stopPropagation()
            done()
    done = fn_2
    onKey = fn_e_2
    x = mk("button", "rpl-x", ICON.x)
    x.onclick = done
    head.innerHTML = "<div class=\"rpl-logo\">" + ICON.puzzle + "</div><div class=\"rpl-grow\"><h2>Plugins</h2><small>Extend " + esc(appName) + " with your own commands</small></div>"
    head.appendChild(x)
    win.appendChild(head)
    win.appendChild(tabs)
    win.appendChild(body)
    back.appendChild(win)
    def on_mousedown_2(e):
        if e.target == back:
            done()
    back.addEventListener("mousedown", on_mousedown_2)
    document.addEventListener("keydown", onKey, True)
    def fn_m(m):
        t = mk("div", "rpl-toast", esc(m))
        win.appendChild(t)
        def later():
            t.remove()
        setTimeout(later, 2200)
    flash = fn_m
    def fn_name(name):
        return confirm("Install \"" + name + "\"?\n\nA plugin can do anything this app can do. Only install plugins you trust!")
    trust = fn_name
    def fn_3():
        return mk("div", "rpl-warn", "<span>⚠</span><span>A plugin is code that runs inside " + esc(appName) + ". It can read and change everything you can. <b>Only install plugins you trust!</b></span>")
    warn = fn_3
    def pluginCard(p):
        def keep_x_4(x):
            return x.plugin == p.name
        c = mk("div", "rpl-card" + (" off" if p.enabled == False else ""))
        t = mk("div", "rpl-ttl")
        act = mk("div", "rpl-act")
        cmds = R.commands(app).filter(keep_x_4)
        c.innerHTML = avatar(p.name)
        t.innerHTML = "<b>" + esc(p.name) + "</b><span class=\"rpl-chip " + ("ps" if p.lang == "PluginScript" else "js") + "\">" + esc(p.lang or langOf(p.code)) + "</span><span class=\"rpl-chip\">v" + esc(p.version) + "</span>" + ("<span class=\"rpl-chip lic\">" + esc(p.license) + "</span>" if p.license else "")
        c.appendChild(t)
        sw = mk("label", "rpl-sw", "<input type=\"checkbox\"" + (" checked" if p.enabled != False else "") + "><i></i>")
        sw.title = "Turn on or off"
        def onchange_2():
            R.setEnabled(app, p.id, sw.firstChild.checked)
            draw()
        sw.firstChild.onchange = onchange_2
        vw = mk("button", "rpl-btn ic", ICON.code + "<span>Code</span>")
        def onclick_5():
            codeView(p.name, p.code, p.lang or langOf(p.code))
        vw.onclick = onclick_5
        rm = mk("button", "rpl-btn dng ic", ICON.trash)
        rm.title = "Remove"
        def onclick_6():
            if confirm("Remove the plugin " + p.name + "?"):
                R.remove(app, p.id)
                draw()
        rm.onclick = onclick_6
        act.appendChild(vw)
        act.appendChild(rm)
        act.appendChild(sw)
        c.appendChild(act)
        if p.description:
            c.appendChild(mk("div", "rpl-desc", esc(p.description) + (" <span style=\"opacity:.7\">· by " + esc(p.author) + "</span>" if p.author else "")))
        if p.error:
            c.appendChild(mk("div", "rpl-err", "Problem: " + esc(p.error)))
        elif cmds.length:
            def map_x(x):
                return "<span class=\"rpl-chip cmd\">" + esc(x.label) + "</span>"
            c.appendChild(mk("div", "rpl-meta-row", cmds.slice(0, 8).map(map_x).join("") + ("<span class=\"rpl-chip\">+" + (cmds.length - 8) + " more</span>" if cmds.length > 8 else "")))
        return c
    def offerCard(e, kind):
        def any_x(x):
            return x.name == e.name
        have = a.list.some(any_x)
        c = mk("div", "rpl-card")
        t = mk("div", "rpl-ttl")
        meta = readMeta(e.code)
        lang = langOf(e.code)
        c.innerHTML = avatar(e.name)
        t.innerHTML = "<b>" + esc(e.name) + "</b><span class=\"rpl-chip " + ("ps" if lang == "PluginScript" else "js") + "\">" + esc(lang) + "</span>" + ("<span class=\"rpl-chip\">" + esc(e.tag) + "</span>" if e.tag else "") + ("<span class=\"rpl-chip lic\">" + esc(meta.license) + "</span>" if meta.license else "")
        c.appendChild(t)
        act = mk("div", "rpl-act")
        vw = mk("button", "rpl-btn ic", ICON.code + "<span>Code</span>")
        add = mk("button", "rpl-btn" + ("" if have else " pri"), ICON.check + "Added" if have else ICON.plus + "Add")
        def onclick_7():
            codeView(e.name, e.code, lang)
        vw.onclick = onclick_7
        add.disabled = have
        def onclick_8():
            try:
                R.install(app, e.code, e.name)
                flash(e.name + " added!")
                draw()
            except Exception as er:
                alert(er.message)
        add.onclick = onclick_8
        act.appendChild(vw)
        act.appendChild(add)
        c.appendChild(act)
        c.appendChild(mk("div", "rpl-desc", esc(e.about or "")))
        names = cmdNames(e.code)
        if names.length:
            def map_n(n):
                return "<span class=\"rpl-chip cmd\">" + esc(n) + "</span>"
            c.appendChild(mk("div", "rpl-meta-row", names.slice(0, 6).map(map_n).join("") + ("<span class=\"rpl-chip\">+" + (names.length - 6) + "</span>" if names.length > 6 else "")))
        return c
    def addTab():
        box = mk("div")
        ed = mk("div", "rpl-ed")
        gut = mk("div", "rpl-gut")
        pre = mk("pre")
        ta = mk("textarea")
        ta.spellcheck = False
        ta.setAttribute("wrap", "off")
        ta.placeholder = "# ==Plugin==\n# @name My plugin\n# @description What it does\n# @version 1.0\n# @license = Unlicense\n# ==/Plugin==\n\nhelping " + (APP_NAMES[app] or "Writeout") + "\n\n@command(\"Say hi\")\ndef say_hi():\n    toast(\"Hi from my plugin!\")\n"
        def fn_4():
            v = ta.value
            lang = langOf(v)
            pre.innerHTML = highlight(v, lang) + "\n"
            n = Math.max(v.split("\n").length, 14)
            def map_3(_, i):
                return i + 1
            gut.textContent = Array.apply(None, Array(n)).map(map_3).join("\n")
            pre.scrollTop = ta.scrollTop
            pre.scrollLeft = ta.scrollLeft
            gut.scrollTop = ta.scrollTop
            lg.textContent = langOf(v) if v.trim() else "PluginScript or JavaScript"
        sync = fn_4
        lg = mk("span", "rpl-chip ps", "PluginScript or JavaScript")
        ta.addEventListener("input", sync)
        def on_scroll():
            pre.scrollTop = ta.scrollTop
            pre.scrollLeft = ta.scrollLeft
            gut.scrollTop = ta.scrollTop
        ta.addEventListener("scroll", on_scroll)
        def on_keydown(e):
            if e.key == "Tab":
                e.preventDefault()
                var s = ta.selectionStart
                ta.value = ta.value.slice(0, s) + "    " + ta.value.slice(ta.selectionEnd)
                ta.selectionStart = ta.selectionEnd = s + 4
                sync()
        ta.addEventListener("keydown", on_keydown)
        ed.appendChild(pre)
        ed.appendChild(gut)
        ed.appendChild(ta)
        box.appendChild(ed)
        sync()
        r1 = mk("div", "rpl-row")
        inst = mk("button", "rpl-btn pri", ICON.plus + "Install this plugin")
        pick = mk("button", "rpl-btn", ICON.up + "Pick a file")
        file = mk("input")
        file.type = "file"
        file.accept = ".js,.ps,.txt,text/javascript,text/plain"
        file.style.display = "none"
        def onclick_9():
            try:
                var code = ta.value
                var nm = readMeta(code).name or "Plugin"
                if not trust(nm):
                    return
                R.install(app, code, nm)
                ta.value = ""
                sync()
                flash("Installed " + nm + "!")
                tab = "installed"
                draw()
            except Exception as e:
                alert(e.message)
        inst.onclick = onclick_9
        def onchange_3():
            f = file.files[0]
            file.value = ""
            if not f:
                return
            fr = FileReader()
            def onload_2():
                ta.value = String(fr.result)
                sync()
                flash("Loaded " + f.name + ". Press Install when you are ready!")
            fr.onload = onload_2
            fr.readAsText(f)
        file.onchange = onchange_3
        def onclick_10():
            file.click()
        pick.onclick = onclick_10
        r1.appendChild(inst)
        r1.appendChild(pick)
        r1.appendChild(file)
        r1.appendChild(lg)
        url = mk("input", "rpl-in")
        url.type = "text"
        url.placeholder = "https://example.com/my-plugin.js (the site has to allow it)"
        r2 = mk("div", "rpl-row")
        fu = mk("button", "rpl-btn", ICON.link + "Load from this address")
        def onclick_11():
            u = url.value.trim()
            if not regex(r"^https:\/\/", "i").test(u):
                return alert("Use an https:// address")
            def then_r(r):
                if not r.ok:
                    raise Error("That address answered " + r.status)
                return r.text()
            def then_t(t):
                ta.value = t
                sync()
                url.value = ""
                flash("Loaded! Read it, then press Install.")
            def on_error_2(e):
                alert("Could not get that plugin: " + e.message)
            fetch(u).then(then_r).then(then_t).catch(on_error_2)
        fu.onclick = onclick_11
        r2.appendChild(url)
        r2.appendChild(fu)
        r2.firstChild.style.flex = "1"
        frag = mk("div", "rpl-body")
        frag.style.padding = "0"
        frag.appendChild(warn())
        frag.appendChild(mk("div", "rpl-h", "Write or paste a plugin"))
        frag.appendChild(box)
        frag.appendChild(r1)
        frag.appendChild(mk("div", "rpl-h", "Or load one"))
        frag.appendChild(r2)
        doc = a.host.docs() if a.host.docs else ""
        frag.appendChild(mk("div", "rpl-doc", "<b>PluginScript</b> is a Python-like language. Start your plugin with a header like <code># @license = Unlicense</code>." + ("<br><br>" + esc(doc) if doc else "")))
        return frag
    def draw():
        tabs.innerHTML = ""
        defs = [["installed", "Installed", a.list.length], ["presets", "Presets", presets.length], ["examples", "Small examples", examples.length], ["add", "Add a plugin", None]]
        def each_d(d):
            if (d[0] == "presets" or d[0] == "examples") and not d[2]:
                return
            b = mk("button", "rpl-tab" + (" on" if tab == d[0] else ""), esc(d[1]) + ("<em>" + d[2] + "</em>" if d[2] != None else ""))
            def onclick_12():
                tab = d[0]
                draw()
            b.onclick = onclick_12
            tabs.appendChild(b)
        defs.forEach(each_d)
        body.innerHTML = ""
        if tab == "installed":
            body.appendChild(warn())
            if not a.list.length:
                var em = mk("div", "rpl-empty", "<b>No plugins yet</b>Add a ready-made preset, or write your own!")
                var go = mk("button", "rpl-btn pri", ICON.plus + "Browse presets")
                go.style.marginTop = "12px"
                def onclick_13():
                    tab = "presets" if presets.length else "add"
                    draw()
                go.onclick = onclick_13
                em.appendChild(go)
                body.appendChild(em)
            else:
                var g = mk("div", "rpl-grid")
                def each_p_2(p):
                    g.appendChild(pluginCard(p))
                a.list.forEach(each_p_2)
                body.appendChild(g)
        elif tab == "presets" or tab == "examples":
            body.appendChild(mk("div", "rpl-note", "Ready-made plugin bundles written in PluginScript. Press <b>Code</b> to read how one works before you add it!" if tab == "presets" else "Tiny plugins that show how the pieces fit together."))
            var g2 = mk("div", "rpl-grid")
            def each_e(e):
                g2.appendChild(offerCard(e, tab))
            (presets if tab == "presets" else examples).forEach(each_e)
            body.appendChild(g2)
        else:
            body.appendChild(addTab())
    def on_change_fn():
        if document.body.contains(back) and tab == "installed":
            var st = body.scrollTop
            draw()
            body.scrollTop = st
    R.onChange(app, on_change_fn)
    document.body.appendChild(back)
    draw()
R.openManager = open_manager
# a simple menu a host can use to show the commands of the plugins
def command_menu(app, anchor):
    cmds = R.commands(app)
    ensureCss()
    def map_c(c):
        def run_3():
            R.runCommand(app, c.id)
        return {"label": c.label, "hint": c.plugin, "run": run_3}
    items = cmds.map(map_c)
    def run_4():
        R.openManager(app)
    items.push({"label": "Manage plugins…", "hint": "", "run": run_4})
    return items
R.commandMenu = command_menu
