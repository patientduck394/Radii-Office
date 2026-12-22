# radix: js strict wrap
# Waterflow! A clear, glassy notebook. Notes live in this browser (IndexedDB), are written in Keydown,
# and are edited live with Keydown.js (keydown-engine.js), the same engine as Writeout and Bitbook.
KD = window.Keydown
def $(id):
    return document.getElementById(id)
body = document.body
if not KD:
    document.body.insertAdjacentHTML("afterbegin", "<p style=\"padding:30px\">Waterflow could not load its Keydown engine. Reload the page!</p>")
    return
# ---------- small helpers ----------
def uid():
    return Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
def esc(t):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if t == None else t).replace(regex(r'[&<>"]', "g"), replace_c)
def LS(k, v):
    try:
        return localStorage.getItem(k) if v == undefined else (localStorage.removeItem(k) if v is null else localStorage.setItem(k, v))
    except Exception as e:
        return None
ICON = {"pin": "<svg viewBox=\"0 0 24 24\"><path d=\"M12 17v5M8 3h8l-1 6 3 4H6l3-4z\"/></svg>", "all": "<svg viewBox=\"0 0 24 24\"><path d=\"M6 3h9l4 4v14H6z\"/><path d=\"M14 3v5h5M9 13h7M9 17h7\"/></svg>", "star": "<svg viewBox=\"0 0 24 24\"><path d=\"M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z\"/></svg>", "day": "<svg viewBox=\"0 0 24 24\"><rect x=\"4\" y=\"5\" width=\"16\" height=\"15\" rx=\"2\"/><path d=\"M4 10h16M9 3v4M15 3v4\"/></svg>", "scratch": "<svg viewBox=\"0 0 24 24\"><path d=\"M12 3c3 4 6 7 6 11a6 6 0 0 1-12 0c0-4 3-7 6-11z\"/></svg>", "trash": "<svg viewBox=\"0 0 24 24\"><path d=\"M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13\"/></svg>", "book": "<svg viewBox=\"0 0 24 24\"><path d=\"M5 4h11a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3z\"/><path d=\"M5 17a3 3 0 0 1 3-3h11\"/></svg>", "plus": "<svg viewBox=\"0 0 24 24\"><path d=\"M12 5v14M5 12h14\"/></svg>", "more": "<svg viewBox=\"0 0 24 24\"><circle cx=\"5\" cy=\"12\" r=\"1.7\"/><circle cx=\"12\" cy=\"12\" r=\"1.7\"/><circle cx=\"19\" cy=\"12\" r=\"1.7\"/></svg>"}
# Poolside colors: foam, cyan, blue, deep blue, sun and orange (nothing else)
COLORS = ["", "#5fd8f7", "#18bfe8", "#1b7fe0", "#0b3f9a", "#ffb35c", "#ff8a1b"]
OLD_COLOR = {"#36cdee": "#1b7fe0", "#2fc26a": "#18bfe8", "#e5484d": "#ffb35c", "#a855f7": "#0b3f9a", "#ec4899": "#5fd8f7", "#14b8a6": "#5fd8f7"}
toastT = 0
def toast(msg):
    t = $("wf-toast")
    t.textContent = msg
    t.hidden = False
    clearTimeout(toastT)
    def later():
        t.hidden = True
    toastT = setTimeout(later, 2600)
def when(ts):
    d = Date(ts)
    n = Date()
    same = d.toDateString() == n.toDateString()
    if same:
        return d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"})
    days = Math.floor((n - d) / 864e5)
    if days < 7 and days >= 0:
        return d.toLocaleDateString([], {"weekday": "short"})
    return d.toLocaleDateString([], {"month": "short", "day": "numeric", "year": undefined if d.getFullYear() == n.getFullYear() else "numeric"})
def ymd(d):
    return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0")
# ---------- Poolside Keydown (PK): a note is written in PK or in Classic Keydown ('kd') ----------
PKX = window.PK
def isPK(n):
    return not not n and n.lang == "pk" and not not PKX
def BL():
    return window.BitLang
def playing():
    return not not document.querySelector("#wf-stage .bl-view")
# a BitLang program has taken over the note: nothing of it is saved
def WM():
    return window.WaterflowMore
def wikiOut(t):
    return WM().wikiOut(t) if WM() and WM().wikiOut else t
# [[Note title]] becomes a link the engine draws
def wikiIn(t):
    return WM().wikiIn(t) if WM() and WM().wikiIn else t
def kdOf(n):
    return wikiOut(PKX.toKD(n.text or "") if isPK(n) else n.text or "")
# the Keydown the engine draws
def keep(n, kd):
    return PKX.toPK(wikiIn(kd)) if isPK(n) else wikiIn(kd)
# what a note stores, from drawn Keydown
def newLang():
    return "kd" if S.kd == "classic" or not PKX else "pk"
# ---------- settings ----------
DEF = {"theme": "day", "kd": "poolside", "width": 780, "bubbles": True, "sound": False, "spell": True, "outline": True, "mode": "visual"}
S = Object.assign({}, DEF)
try:
    Object.assign(S, JSON.parse(LS("waterflow2_settings") or "{}"))
except Exception as e:
    pass
def skin():
    body.dataset.kd = ("poolside" if isPK(cur) else "classic") if cur else ("classic" if S.kd == "classic" else "poolside")
def applySettings():
    body.dataset.theme = S.theme
    skin()
    document.documentElement.style.setProperty("--doc-w", S.width + "px")
    body.classList.toggle("wf-nobubbles", not S.bubbles)
    body.classList.toggle("wf-noside", not S.outline)
    $("wf-visual").setAttribute("spellcheck", "true" if S.spell else "false")
    m = document.querySelector("meta[name=\"theme-color\"]")
    if m:
        m.content = "#0a2540" if S.theme == "night" else ("#ff9f43" if S.theme == "sand" else "#36cdee")
    LS("waterflow2_settings", JSON.stringify(S))
# a soft water-drop blip on gel buttons (off unless you turn sounds on)
actx = None
def blip():
    if not S.sound:
        return
    try:
        actx = actx or new (window.AudioContext or window.webkitAudioContext)()
        o = actx.createOscillator()
        g = actx.createGain()
        o.type = "sine"
        o.frequency.setValueAtTime(880, actx.currentTime)
        o.frequency.exponentialRampToValueAtTime(520, actx.currentTime + 0.09)
        g.gain.setValueAtTime(0.05, actx.currentTime)
        g.gain.exponentialRampToValueAtTime(0.0001, actx.currentTime + 0.12)
        o.connect(g)
        g.connect(actx.destination)
        o.start()
        o.stop(actx.currentTime + 0.13)
    except Exception as e:
        pass
def on_click(e):
    if e.target.closest and e.target.closest(".wf-gel, .wf-st, .wf-modes button"):
        blip()
document.addEventListener("click", on_click)
# ---------- storage: IndexedDB, with localStorage as the fallback ----------
def fn_2():
    db = None
    def open():
        def fn_res(res):
            try:
                r = indexedDB.open("waterflow2", 1)
                def onupgradeneeded_2():
                    r.result.createObjectStore("notes", {"keyPath": "id"})
                r.onupgradeneeded = onupgradeneeded_2
                def onsuccess_2():
                    db = r.result
                    res(True)
                r.onsuccess = onsuccess_2
                def onerror_2():
                    return res(False)
                r.onerror = onerror_2
            except Exception as e:
                res(False)
        return Promise(fn_res)
    def lsAll():
        try:
            return JSON.parse(LS("waterflow2_notes_ls") or "[]")
        except Exception as e:
            return []
    ready = None
    usingLS = False
    mem = None
    def init():
        def then_ok(ok):
            usingLS = not ok
        return ready or (ready := open().then(then_ok))
    async def all_2():
        await init()
        if usingLS:
            mem = lsAll()
            return mem.slice()
        def fn_res_2(res):
            q = db.transaction("notes").objectStore("notes").getAll()
            def onsuccess_3():
                return res(q.result or [])
            q.onsuccess = onsuccess_3
            def onerror_3():
                return res([])
            q.onerror = onerror_3
        return Promise(fn_res_2)
    async def put_2(n):
        await init()
        if usingLS:
            mem = mem or lsAll()
            def find_index_x(x):
                return x.id == n.id
            i = mem.findIndex(find_index_x)
            if i < 0:
                mem.push(n)
            else:
                mem[i] = n
            LS("waterflow2_notes_ls", JSON.stringify(mem))
            return
        def fn_res_3(res):
            t = db.transaction("notes", "readwrite")
            t.objectStore("notes").put(n)
            def oncomplete_2():
                return res()
            t.oncomplete = oncomplete_2
            def onerror_4():
                return res()
            t.onerror = onerror_4
        return Promise(fn_res_3)
    async def del_2(id):
        await init()
        if usingLS:
            def keep_x(x):
                return x.id != id
            mem = (mem or lsAll()).filter(keep_x)
            LS("waterflow2_notes_ls", JSON.stringify(mem))
            return
        def fn_res_4(res):
            t = db.transaction("notes", "readwrite")
            t.objectStore("notes").delete(id)
            def oncomplete_3():
                return res()
            t.oncomplete = oncomplete_3
            def onerror_5():
                return res()
            t.onerror = onerror_5
        return Promise(fn_res_4)
    return {"all": all_2, "put": put_2, "del": del_2}
store = fn_2()
# ---------- state ----------
notes = []
nbs = []
cur = None
stream = {"kind": "all"}
mode = "visual"
ed = None
scratch = None
try:
    nbs = JSON.parse(LS("waterflow2_nbs") or "[]")
except Exception as e:
    nbs = []
def saveNbs():
    return LS("waterflow2_nbs", JSON.stringify(nbs))
def loadScratch():
    t = ""
    try:
        t = sessionStorage.getItem("waterflow2_scratch")
    except Exception as e:
        pass
    scratch = {"id": "scratch", "scratch": True, "title": "Scratch", "text": "# Scratch\nA one-time table: everything here is wiped when you close Waterflow. Use it for quick thoughts that do not need a home!" if t is null or t == undefined else t, "nb": "", "tags": [], "pinned": False, "color": "", "created": Date.now(), "updated": Date.now(), "trashed": 0}
def blank(extra):
    return Object.assign({"id": uid(), "lang": newLang(), "title": "", "text": "", "nb": "", "tags": [], "pinned": False, "color": "", "created": Date.now(), "updated": Date.now(), "trashed": 0}, extra or {})
# ---------- saving ----------
dirty = Set()
saveT = 0
def touch(n):
    n.updated = Date.now()
    if n.scratch:
        try:
            sessionStorage.setItem("waterflow2_scratch", n.text)
        except Exception as e:
            pass
        setSaved()
        return
    dirty.add(n.id)
    $("wf-saved").textContent = "Saving"
    $("wf-saved").classList.add("busy")
    clearTimeout(saveT)
    saveT = setTimeout(flush, 450)
async def flush():
    ids = Array.from(dirty)
    dirty.clear()
    for id in ids:
        def find_x(x):
            return x.id == id
        n = notes.find(find_x)
        if n:
            await store.put(n)
    setSaved()
    meter()
def setSaved():
    $("wf-saved").textContent = "Saved"
    $("wf-saved").classList.remove("busy")
def on_pagehide():
    if dirty.size:
        ids = Array.from(dirty)
        dirty.clear()
        def each_id(id):
            def find_x_2(x):
                return x.id == id
            n = notes.find(find_x_2)
            if n:
                store.put(n)
        ids.forEach(each_id)
window.addEventListener("pagehide", on_pagehide)
# ---------- the Keydown highlighter (Monokai), the same one the Source mode of Writeout and Bitbook uses ----------
def escH(t):
    def replace_c_2(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
    return String(t).replace(regex(r"[&<>]", "g"), replace_c_2)
def sp(cls, t):
    return "<span class=\"" + cls + "\">" + escH(t) + "</span>"
# chip and tag marks: ++R+ ++ ;;R; !!#R# #R# ##  ~X~ =R= ^^R^ %R% &&  *sp(  @family-1@  and friends
MARKS = "\\{(?:bar|mark|tip)(?:\\s+[#\\w-]+)*(?:\\|[^{}\\n]*)?\\}|\\{/?(?:sc|dots|dim|tip)\\}|\\+\\+[A-Z]{1,2}(?:==|~~|\\^\\^|!!|%%|\\?\\?|##|\\.\\.|--|,,|\\|\\||<<|>>|\\(\\(|\\)\\)|\"\"|\\x27\\x27|\\]\\]|\\}\\}|::|//|;;|\\*\\*|__|&&|@@|[=~^!%?*#\\-/:.,;<>|_+$)}@(&\"\\x27{\\[0-9]\\]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\)|[=~^!%?*#\\-/:.,;&+$@_0-9][}:]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\(|[+~!%?*:^=/\\-@;#&.,_$|<>()\\[\\]{}\"\\x271234567890])|;;[A-Z]{1,2}[;:~]|(?:~~|==|//|\\(\\()[A-Z]{1,2}[~=./(^]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}[#!]?|[!?]{2}[A-Z]{1,2}[!?]|#\\/[A-Z]{1,2}[\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4]|#[A-Z]{1,2}#(?:[_~=.][a-z]*)?|~[A-Z][A-Z0-9-]*~|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|%\\d{1,2}%[A-Z]{1,2}%|&&|@[a-z0-9]+(?:-[1-5])?@|##|#_|#~|#=|#\\]|#-|#\\[\\[|#\\[|#>|\\+\\+|;;|\\^\\^|!!|\\?\\?|\\*>|\\+>"
INLINE = RegExp("(`[^`\\n]+`(?:\\{[A-Za-z0-9|-]+\\})?)|(\\$\\$[^$\\n]+\\$\\$|\\$[^$\\n]+\\$)|(\\[\\[[^\\]\\n]+\\]\\]|\\[[^\\]\\n]+\\]\\([^)\\n]+\\))|(\\*\\*[^*\\n]+\\*\\*)|(\\{\\{[^{}\\n]*\\}\\}|\\[\\^[^\\]\\n]+\\]|\\{align=[a-z]+\\})|(#[A-Z]{1,2}(?:\\.[a-z]+)?\\(|\\*sp\\(|#[%^+:;][A-Z]{1,2}[%^+:;]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}#)|(" + MARKS + ")|(\\*[^*\\s][^*\\n]*\\*)|(⟪…[^⟫\\n]*⟫)|(\\[(?:__|##)\\d+(?:\\|[^\\]\\n]*)?\\])", "g")
# (bold, italic and the (...) forms hold more Keydown inside them, so their insides are colored too)
def hlInline(t):
    out = ""
    last = 0
    let m
    re = RegExp(INLINE.source, "g")
    # (its own copy: the insides are colored by calling this again)
    while (m := re.exec(t)):
        if m.index > last:
            out += escH(t.slice(last, m.index))
        end = m.index + m[0].length
        if m[4]:
            out += "<span class=\"m-b\">**" + hlInline(m[0].slice(2, -2)) + "**</span>"
        elif m[8]:
            out += "<span class=\"m-i\">*" + hlInline(m[0].slice(1, -1)) + "*</span>"
        elif m[6]:
            # a name( ... ): the closing ) is the one that matches, counting any ( ) inside
            depth = 1
            i = end
            paren = m[0].charAt(m[0].length - 1) == "("
            closer = ")" if paren else m[0].charAt(m[0].length - 1)
            # (#:G:text: and its cousins end with the same mark that opened them)
            if paren:
                while i < t.length and depth > 0:
                    if t.charAt(i) == "(":
                        depth += 1
                    elif t.charAt(i) == ")":
                        depth -= 1
                    i += 1
            else:
                depth = 1
                while i < t.length:
                    ch = t.charAt(i)
                    if ch == "$":
                        z = t.indexOf("$", i + 1)
                        if z > 0:
                            i = z + 1
                            continue
                    # (math inside can hold the mark)
                    if ch == closer:
                        depth = 0
                        i += 1
                        break
                    i += 1
            if depth == 0:
                out += sp("m-n", m[0]) + hlInline(t.slice(end, i - 1)) + sp("m-n", closer)
                end = i
                re.lastIndex = i
            else:
                out += sp("m-n", m[0])
        else:
            out += sp("m-p" if m[10] else ("m-f" if m[9] else ("m-s" if m[1] else ("m-t" if m[2] else ("m-l" if m[3] else ("m-p" if m[5] else "m-n"))))), m[0])
        last = end
        if m[0].length == 0:
            re.lastIndex += 1
        elif end != m.index + m[0].length:
            re.lastIndex = end
    return out + escH(t.slice(last))
CODE_RE = regex("(#.*$)|(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*')|\\b(\\d+(?:\\.\\d+)?)\\b|\\b(fn|var|temp|if|elif|else|while|for|in|return|break|continue|and|or|not|true|false|null)\\b|\\b([A-Za-z_]\\w*)(?=\\()", "g")
def hlCode(t):
    out = ""
    last = 0
    let m
    CODE_RE.lastIndex = 0
    while (m := CODE_RE.exec(t)):
        if m.index > last:
            out += escH(t.slice(last, m.index))
        out += sp("m-c" if m[1] else ("m-s" if m[2] else ("m-n" if m[3] else ("m-k" if m[4] else "m-h"))), m[0])
        last = m.index + m[0].length
    return out + escH(t.slice(last))
PH = regex(r"⟪…[^⟫\n]*⟫", "")
def hlLines(text):
    fence = False
    def map_line(line):
        let m
        if regex(r"^\s*⟪…[^⟫\n]*⟫\s*$", "").test(line):
            return sp("m-f", line)
        if not fence and (m := regex(r'^(@@[a-z]+)(=?)("[^"]*")?(```)\s*$', "").exec(line.trim())):
            fence = True
            return sp("m-k", m[1]) + escH(m[2]) + (sp("m-s", m[3]) if m[3] else "") + sp("m-p", m[4])
        if (m := regex(r"^(\s*```)([A-Za-z0-9_+#.-]*)(\{[^}]*\})?\s*$", "").exec(line)) and not fence and (m[2] or m[3]):
            fence = True
            return sp("m-p", m[1]) + (sp("m-k", m[2]) if m[2] else "") + (sp("m-s", m[3]) if m[3] else "")
        if regex(r"^\s*```", "").test(line):
            fence = not fence
            return sp("m-p", line)
        if fence:
            return hlCode(line)
        if (m := regex(r"^(\|+)(.*)$", "").exec(line)) and not regex(r"^\|.*\|(\{[a-z]+\})?\s*$", "").test(line):
            return sp("m-d", m[1]) + highlight(m[2])
        if regex(r"^\s*([-*_=])\1{2,}\s*$", "").test(line):
            return sp("m-d", line)
        if (m := regex(r"^(\s*)(#{1,6}|#=)(\s+)(.*)$", "").exec(line)):
            return escH(m[1]) + sp("m-h", m[2] + m[3]) + "<span class=\"m-h\">" + hlInline(m[4]) + "</span>"
        if (m := regex(r"^(\s*)(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)(\s+)(.*)$", "").exec(line)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + hlInline(m[4])
        if (m := regex(r"^(\s*)([*+\-.~=])(\s+)(.*)$", "").exec(line)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + hlInline(m[4])
        if (m := regex(r"^(::[a-z]+)(\{[^}]*\})?(.*)$", "").exec(line)):
            return sp("m-k", m[1]) + (sp("m-p", m[2]) if m[2] else "") + hlInline(m[3])
        if (m := regex(r'^(@@[a-z]+)(=")(.*)(")\s*$', "").exec(line)):
            return sp("m-k", m[1]) + escH(m[2]) + sp("m-s", m[3]) + escH(m[4])
        if regex(r"^\|.*\|(\{[a-z]+\})?\s*$", "").test(line):
            def map_c(c, i, a):
                return hlInline(c)
            return line.split("|").map(map_c).join(sp("m-k", "|"))
        return hlInline(line)
    return String(text).split("\n").map(map_line)
def highlight(text):
    return hlLines(text).join("\n")
# ---------- Poolside Keydown in the Source box ----------
PK_IN = RegExp("<(" + window.PK.NAMES.join("|") + ("|(?:" + Array.from(window.PK.PSL_SET).join("|") + ")-[1-5]" if window.PK.PSL_SET and window.PK.PSL_SET.size else "") + ")\\s([^<>\\n]+)>", "g") if window.PK else regex(r"$^", "g")
# Poolside chips are set aside as markers, the rest is colored as Keydown, then the chips are colored and put back
def withHold(t, color):
    hold = []
    s = t
    let prev
    do:
        prev = s
        def replace_all(all, name, body):
            hold.push([name, body])
            return "" + (hold.length - 1) + ""
        s = s.replace(PK_IN, replace_all)
    while s != prev
    def fill(str):
        def replace_m(m, i):
            return sp("m-p", "<" + hold[i][0] + " ") + fill(hlInline(hold[i][1])) + sp("m-p", ">")
        return str.replace(regex(r"\uE100(\d+)\uE101", "g"), replace_m)
    return fill(color(s))
def highlightPK(text):
    fence = False
    def map_l(l):
        let m
        if regex(r"^\s*```", "").test(l):
            fence = not fence
            return hlLines(l)[0]
        if fence:
            return hlCode(l)
        if (m := regex(r"^(\s*)(\/{1,4})(\s+)(.*)$", "").exec(l)):
            return escH(m[1]) + sp("m-h", m[2] + m[3]) + "<span class=\"m-h\">" + withHold(m[4], hlInline) + "</span>"
        if (m := regex(r"^(\s*)(<[<>:!?%*+\-=~$#^@&])(\s)(.*)$", "").exec(l)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + withHold(m[4], hlInline)
        if (m := regex(r"^(\s*)(\([+.~=*]?\))(\s)(.*)$", "").exec(l)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + withHold(m[4], hlInline)
        if (m := regex(r"^(\s*)(\/~)(\s+)(.*)$", "").exec(l)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + sp("m-p", m[4])
        if (m := regex(r"^(\s*)(\(_)(\s+)(.*?)(\s+)(_\))\s*$", "").exec(l)):
            return escH(m[1]) + sp("m-k", m[2]) + escH(m[3]) + sp("m-p", m[4]) + escH(m[5]) + sp("m-k", m[6])
        def with_hold_fn_x(x):
            return hlLines(x)[0]
        return withHold(l, with_hold_fn_x)
    return String(text).split("\n").map(map_l).join("\n")
# typing in Visual: a line written with Poolside marks becomes Keydown the moment Enter or Space is pressed, so the editor formats it
def pkLive(onlyIfChanged):
    if not isPK(cur) or mode != "visual":
        return False
    sel = window.getSelection()
    if not sel.rangeCount or not sel.isCollapsed:
        return False
    root = $("wf-visual")
    b = sel.anchorNode
    while b and b.parentNode != root:
        b = b.parentNode
    if not b or b.nodeType != 1 or regex(r"^(H[1-6]|UL|OL|TABLE|PRE|BLOCKQUOTE)$", "").test(b.tagName):
        return False
    def any_c(c):
        return c.tagName != "BR"
    if b.children.length and Array.from(b.children).some(any_c):
        # a line that already holds a chip or a bold word: only the plain text just typed after it is translated
        n = sel.anchorNode
        if not n or n.nodeType != 3 or n.parentNode != b or sel.anchorOffset != n.nodeValue.length:
            return False
        t = n.nodeValue.replace(regex(r"\u00a0", "g"), " ")
        k = PKX.toKD("x" + t).slice(1)
        if k == t:
            return False
        n.nodeValue = k.replace(regex(r" $", ""), " ")
        r2 = document.createRange()
        r2.setStart(n, n.nodeValue.length)
        r2.collapse(True)
        sel.removeAllRanges()
        sel.addRange(r2)
        return True
    txt = b.textContent.replace(regex(r"\u00a0", "g"), " ")
    kd = PKX.toKD(txt)
    if kd == txt:
        return False
    b.textContent = kd.replace(regex(r" $", ""), " ")
    # (a plain space at the end would collapse, and the next letter would stick to the mark)
    r = document.createRange()
    r.selectNodeContents(b)
    r.collapse(False)
    sel.removeAllRanges()
    sel.addRange(r)
    return True
# ---------- text helpers ----------
def plain(t):
    return String(t or "").replace(regex(r"^\s*(\/{1,4}|<[<>:!?%*+\-=~$#^@&]|\([+.~=*]?\)|\/~)\s", "gm"), " ").replace(regex(r"<[a-z]+\s", "g"), " ").replace(regex(r"^::[a-z]+.*$", "gm"), " ").replace(regex(r"```[^\n]*", "g"), " ").replace(regex(r"[#*~=`>|_^%&+;!@$\[\]{}\\]", "g"), " ").replace(regex(r"\s+", "g"), " ").trim()
def titleOf(n):
    return (n.title or "").trim() or plain(n.text).slice(0, 48) or "Untitled note"
def words(t):
    p = plain(t)
    return p.split(" ").length if p else 0
def preview(n):
    def keep_l(l):
        return l.trim() and not regex(r"^\s*(#{1,6}|\/{1,4})\s", "").test(l)
    lines = String(n.text or "").replace(regex(r"@@program[^\n]*```[\s\S]*?```", "g"), "").split("\n").filter(keep_l)
    return plain(lines.join(" ")).slice(0, 170)
def nbName(id):
    def find_x_3(x):
        return x.id == id
    b = nbs.find(find_x_3)
    return b.name if b else ""
# ---------- the rail ----------
def live():
    def keep_n(n):
        return not n.trashed
    return notes.filter(keep_n)
def inStream(n):
    if stream.kind == "trash":
        return not not n.trashed
    if n.trashed:
        return False
    if stream.kind == "all":
        return True
    if stream.kind == "pinned":
        return n.pinned
    if stream.kind == "nb":
        return n.nb == stream.id
    if stream.kind == "tag":
        return (n.tags or []).includes(stream.name)
    if stream.kind == "binder":
        return not not (WM() and WM().inBinder and WM().inBinder(n, stream.id))
    if stream.kind == "today":
        return ymd(Date(n.created)) == ymd(Date()) or ymd(Date(n.updated)) == ymd(Date())
    return True
def streamRow(kind, label, icon, count, extra):
    on = stream.kind == kind and (not extra or stream.id == extra.id)
    return "<button type=\"button\" class=\"wf-st" + (" on" if on else "") + "\" data-kind=\"" + kind + "\"" + (" data-id=\"" + esc(extra.id) + "\"" if extra else "") + ">" + ("<i class=\"wf-dot\" style=\"background:" + extra.color + "\"></i>" if extra and extra.color else icon) + "<span>" + esc(label) + "</span><em>" + ("" if count == None else count) + "</em>" + ("<i class=\"wf-st-more\" role=\"button\" tabindex=\"0\" data-id=\"" + esc(extra.id) + "\" title=\"Notebook options: rename, color or delete\">" + ICON.more + "</i>" if kind == "nb" else "") + "</button>"
def renderRail():
    l = live()
    def keep_n_2(n):
        return n.pinned
    def keep_n_3(n):
        return inStreamToday(n)
    def keep_n_4(n):
        return n.trashed
    $("wf-streams").innerHTML = streamRow("all", "All notes", ICON.all, l.length) + streamRow("pinned", "Pinned", ICON.star, l.filter(keep_n_2).length) + streamRow("today", "Today", ICON.day, l.filter(keep_n_3).length) + streamRow("scratch", "Scratch", ICON.scratch, "") + streamRow("trash", "Trash", ICON.trash, notes.filter(keep_n_4).length or "")
    def map_b(b):
        def keep_n_5(n):
            return n.nb == b.id
        return streamRow("nb", b.name, ICON.book, l.filter(keep_n_5).length, {"id": b.id, "color": b.color})
    $("wf-nbs").innerHTML = nbs.map(map_b).join("") or "<p class=\"wf-none\" style=\"padding:4px 8px;text-align:left;font-size:12px\">Notebooks group your notes. Press + to make one!</p>"
    tc = {}
    def each_n(n):
        def each_t(t):
            tc[t] = (tc[t] or 0) + 1
        return (n.tags or []).forEach(each_t)
    l.forEach(each_n)
    def compare_a(a, b):
        return tc[b] - tc[a] or a.localeCompare(b)
    tags = Object.keys(tc).sort(compare_a).slice(0, 30)
    def map_t(t):
        return "<button type=\"button\" class=\"wf-tag" + (" on" if stream.kind == "tag" and stream.name == t else "") + "\" data-tag=\"" + esc(t) + "\">#" + esc(t) + "</button>"
    $("wf-tagcloud").innerHTML = tags.map(map_t).join("") or "<span class=\"wf-none\" style=\"padding:0 6px;font-size:12px\">Tags you add show up here!</span>"
    try:
        if WM() and WM().rail:
            WM().rail()
    except Exception as e:
        pass
def inStreamToday(n):
    return ymd(Date(n.updated)) == ymd(Date())
def on_click_2(e):
    mo = e.target.closest(".wf-st-more")
    if mo:
        e.stopPropagation()
        notebookDialog(mo.dataset.id)
        return
    st = e.target.closest(".wf-st")
    tg = e.target.closest(".wf-tag")
    if st:
        stream = {"kind": "nb", "id": st.dataset.id} if st.dataset.kind == "nb" else {"kind": st.dataset.kind}
        body.dataset.rail = ""
        if stream.kind == "scratch":
            openNote(scratch)
        renderAll()
    if tg:
        stream = {"kind": "tag", "name": tg.dataset.tag}
        body.dataset.rail = ""
        renderAll()
$("wf-rail").addEventListener("click", on_click_2)
def on_contextmenu(e):
    st = e.target.closest(".wf-st[data-kind=\"nb\"]")
    if st:
        e.preventDefault()
        notebookDialog(st.dataset.id)
$("wf-rail").addEventListener("contextmenu", on_contextmenu)
def on_keydown(e):
    mo = e.target.closest and e.target.closest(".wf-st-more")
    if mo and (e.key == "Enter" or e.key == " "):
        e.preventDefault()
        e.stopPropagation()
        notebookDialog(mo.dataset.id)
$("wf-rail").addEventListener("keydown", on_keydown)
# ---------- the list ----------
def listTitle():
    if stream.kind == "nb":
        return nbName(stream.id) or "Notebook"
    if stream.kind == "tag":
        return "#" + stream.name
    if stream.kind == "binder":
        return WM() and WM().binderName and WM().binderName(stream.id) or "Binder"
    return {"all": "All notes", "pinned": "Pinned", "today": "Today", "trash": "Trash", "scratch": "Scratch"}[stream.kind]
def renderList():
    $("wf-listtitle").textContent = listTitle()
    $("wf-nbopts").hidden = stream.kind != "nb" and stream.kind != "binder"
    q = $("wf-q").value.trim().toLowerCase()
    arr = [scratch] if stream.kind == "scratch" else notes.filter(inStream)
    if q:
        def keep_n_6(n):
            return (n.title + " " + n.text + " " + (n.tags or []).join(" ")).toLowerCase().includes(q)
        arr = arr.filter(keep_n_6)
    by = $("wf-sort").value
    def compare_a_2(a, b):
        return b.pinned - a.pinned or (titleOf(a).localeCompare(titleOf(b)) if by == "title" else (b.created - a.created if by == "created" else (words(b.text) - words(a.text) if by == "words" else (String(a.color or "~").localeCompare(String(b.color or "~")) if by == "color" else (a.updated - b.updated if by == "old" else b.updated - a.updated)))))
    arr.sort(compare_a_2)
    $("wf-listcount").textContent = arr.length + (" note" if arr.length == 1 else " notes")
    def map_n(n):
        def find_b(b):
            return b.id == n.nb
        def map_t_2(t):
            return "<i>#" + esc(t) + "</i>"
        return "<button type=\"button\" class=\"wf-cardn" + (" on" if cur and cur.id == n.id else "") + "\" data-id=\"" + esc(n.id) + "\" role=\"listitem\" style=\"--c:" + (n.color or n.nb and (nbs.find(find_b) or {}).color or "transparent") + "\"><b><span>" + esc(titleOf(n)) + "</span>" + (ICON.pin if n.pinned else "") + "</b><p>" + esc(preview(n) or "Empty note") + "</p><small>" + esc(when(n.updated)) + ("<i>" + esc(nbName(n.nb)) + "</i>" if n.nb else "") + (n.tags or []).slice(0, 2).map(map_t_2).join("") + "</small></button>"
    $("wf-cards").innerHTML = arr.map(map_n).join("") or "<div class=\"wf-none\">" + ("Nothing matches that search!" if q else ("The trash is empty!" if stream.kind == "trash" else "No notes here yet. Press New note!")) + "</div>"
def on_click_3(e):
    c = e.target.closest(".wf-cardn")
    if c:
        def find_x_4(x):
            return x.id == c.dataset.id
        n = scratch if c.dataset.id == "scratch" else notes.find(find_x_4)
        if n:
            openNote(n)
$("wf-cards").addEventListener("click", on_click_3)
def on_click_4():
    if stream.kind == "nb":
        notebookDialog(stream.id)
    elif stream.kind == "binder" and WM() and WM().binderDialog:
        WM().binderDialog(stream.id)
$("wf-nbopts").addEventListener("click", on_click_4)
$("wf-q").addEventListener("input", renderList)
$("wf-sort").addEventListener("change", renderList)
def renderAll():
    renderRail()
    renderList()
# ---------- the note ----------
def showMode(m):
    mode = m
    S.mode = m
    LS("waterflow2_settings", JSON.stringify(S))
    def each_b(b):
        return b.setAttribute("aria-selected", "true" if b.dataset.mode == m else "false")
    document.querySelectorAll(".wf-modes button").forEach(each_b)
    $("wf-visual").hidden = m != "visual"
    $("wf-view").hidden = m != "view"
    $("wf-srcwrap").hidden = m != "source"
    $("wf-tools").hidden = m == "view"
def loadMode():
    if not cur:
        return
    if mode == "visual":
        ed.setText(kdOf(cur))
    elif mode == "view":
        v = $("wf-view")
        v.innerHTML = KD.render(kdOf(cur))
        try:
            KD.upgrade(v)
        except Exception as e:
            pass
    else:
        $("wf-source").value = cur.text
        paintSource()
    s = $("wf-stage")
    def each_p(p):
        p.scrollTop = 0
    s.querySelectorAll(".wf-pane").forEach(each_p)
def readMode():
    # the text as the visible editor has it
    if not cur:
        return
    if playing():
        return
    if mode == "visual" and ed:
        cur.text = keep(cur, ed.getText())
    elif mode == "source":
        cur.text = $("wf-source").value
def switchMode(m):
    if m == mode:
        return
    readMode()
    showMode(m)
    loadMode()
    afterTextChange(False)
def each_b_2(b):
    def on_click_5():
        return switchMode(b.dataset.mode)
    return b.addEventListener("click", on_click_5)
document.querySelectorAll(".wf-modes button").forEach(each_b_2)
def paintSource():
    t = $("wf-source").value
    $("wf-hl").innerHTML = (highlightPK(t) if isPK(cur) else highlight(t)) + "\n"
def on_input():
    cur.text = $("wf-source").value
    paintSource()
    afterTextChange(True)
$("wf-source").addEventListener("input", on_input)
def on_scroll(e):
    $("wf-hl").scrollTop = e.target.scrollTop
    $("wf-hl").scrollLeft = e.target.scrollLeft
$("wf-source").addEventListener("scroll", on_scroll)
def on_keydown_2(e):
    if e.key == "Tab":
        e.preventDefault()
        t = e.target
        a = t.selectionStart
        t.setRangeText("    ", a, t.selectionEnd, "end")
        t.dispatchEvent(Event("input"))
$("wf-source").addEventListener("keydown", on_keydown_2)
def afterTextChange(save):
    if not cur:
        return
    if save:
        touch(cur)
    $("wf-stats").textContent = words(cur.text).toLocaleString() + " words, " + Math.max(1, Math.round(words(cur.text) / 220)) + " min read"
    outline()
    info()
    try:
        if WM() and WM().changed:
            WM().changed(cur, save)
    except Exception as e:
        pass
    c = document.querySelector(".wf-cardn.on")
    if c and save:
        clearTimeout(afterTextChange.t)
        afterTextChange.t = setTimeout(renderList, 600)
def outline():
    hs = []
    def each_l(l):
        m = (regex(r"^(\/{1,4})\s+(.+)$", "") if isPK(cur) else regex(r"^(#{1,6})\s+(.+)$", "")).exec(l)
        if m:
            hs.push([m[1].length, plain(m[2]) or m[2], hs.length])
    String(cur.text or "").split("\n").forEach(each_l)
    def map_h(h):
        return "<button type=\"button\" class=\"l" + h[0] + "\" data-i=\"" + h[2] + "\">" + esc(h[1]) + "</button>"
    $("wf-outline").innerHTML = hs.map(map_h).join("") if hs.length else "<p>Headings (start a line with #) show up here!</p>"
def on_click_6(e):
    b = e.target.closest("button")
    if not b:
        return
    i = Number(b.dataset.i)
    if mode == "source":
        ta = $("wf-source")
        pos = 0
        k = -1
        lines = ta.value.split("\n")
        for j in range(lines.length):
            if (regex(r"^\/{1,4}\s+", "") if isPK(cur) else regex(r"^#{1,6}\s+", "")).test(lines[j]):
                k += 1
                if k == i:
                    break
            pos += lines[j].length + 1
        ta.focus()
        ta.setSelectionRange(pos, pos)
        ratio = pos / Math.max(1, ta.value.length)
        ta.scrollTop = Math.max(0, ratio * ta.scrollHeight - 80)
        $("wf-hl").scrollTop = ta.scrollTop
    else:
        root = $("wf-view") if mode == "view" else $("wf-visual")
        h = Array.from(root.querySelectorAll("h1,h2,h3,h4"))[i]
        if h:
            h.scrollIntoView({"behavior": "smooth", "block": "start"})
$("wf-outline").addEventListener("click", on_click_6)
def info():
    if not cur:
        return
    $("wf-info").innerHTML = "<dt>Created</dt><dd>" + esc(Date(cur.created).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"})) + "</dd><dt>Edited</dt><dd>" + esc(Date(cur.updated).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"})) + "</dd><dt>Words</dt><dd>" + words(cur.text).toLocaleString() + "</dd><dt>Characters</dt><dd>" + String(cur.text or "").length.toLocaleString() + "</dd>" + ("<dt>Notebook</dt><dd>" + esc(nbName(cur.nb)) + "</dd>" if cur.nb else "")
    $("wf-when").textContent = "Edited " + when(cur.updated)
def renderMeta():
    $("wf-title").value = cur.title or ""
    $("wf-title").readOnly = not not cur.scratch
    $("wf-pin").classList.toggle("on", not not cur.pinned)
    def map_b_2(b):
        return "<option value=\"" + esc(b.id) + "\"" + (" selected" if cur.nb == b.id else "") + ">" + esc(b.name) + "</option>"
    $("wf-nbselect").innerHTML = "<option value=\"\">No notebook</option>" + nbs.map(map_b_2).join("")
    def map_t_3(t):
        return "<span class=\"wf-chip\">#" + esc(t) + "<button type=\"button\" data-rm=\"" + esc(t) + "\" aria-label=\"Remove tag " + esc(t) + "\">×</button></span>"
    $("wf-chips").innerHTML = (cur.tags or []).map(map_t_3).join("")
    def map_c_2(c):
        return "<button type=\"button\" data-c=\"" + c + "\" class=\"" + ("on" if (cur.color or "") == c else "") + "\" style=\"background:" + (c or "linear-gradient(135deg,#fff 45%,#e5484d 46%,#e5484d 54%,#fff 55%)") + "\" aria-label=\"Color " + (c or "none") + "\"></button>"
    $("wf-colors").innerHTML = COLORS.map(map_c_2).join("")
    $("wf-nbselect").disabled = not not cur.scratch
    $("wf-taginput").disabled = not not cur.scratch
def openNote(n):
    if cur and cur != n:
        readMode()
        if not cur.scratch and dirty.has(cur.id) == False and False:
            pass
    cur = n
    $("wf-empty").hidden = True
    $("wf-note").hidden = False
    skin()
    buildTools()
    $("wf-source").placeholder = "Write Poolside Keydown here" if isPK(n) else "Write Keydown here"
    renderMeta()
    showMode(mode)
    loadMode()
    afterTextChange(False)
    body.dataset.view = "edit"
    try:
        history.replaceState(None, "", location.pathname if n.scratch else "#n=" + n.id)
    except Exception as e:
        pass
    renderList()
    if not n.text and not n.title and not n.scratch:
        def later_2():
            return $("wf-title").focus()
        setTimeout(later_2, 50)
    try:
        if WM() and WM().opened:
            WM().opened(n)
    except Exception as e:
        pass
def closeNote():
    cur = None
    skin()
    $("wf-note").hidden = True
    $("wf-empty").hidden = False
    body.dataset.view = "list"
    try:
        history.replaceState(None, "", location.pathname)
    except Exception as e:
        pass
    legacyOffer()
    renderList()
def on_click_7():
    readMode()
    if cur:
        touch(cur)
    closeNote()
    renderAll()
$("wf-back").addEventListener("click", on_click_7)
def on_input_2():
    cur.title = $("wf-title").value
    touch(cur)
    clearTimeout(openNote.t)
    openNote.t = setTimeout(renderList, 500)
$("wf-title").addEventListener("input", on_input_2)
def on_keydown_3(e):
    if e.key == "Enter":
        e.preventDefault()
        if mode == "source":
            $("wf-source").focus()
        elif mode == "visual":
            $("wf-visual").focus()
$("wf-title").addEventListener("keydown", on_keydown_3)
def on_click_8():
    if cur.scratch:
        return
    cur.pinned = not cur.pinned
    touch(cur)
    $("wf-pin").classList.toggle("on", cur.pinned)
    renderAll()
$("wf-pin").addEventListener("click", on_click_8)
def on_change():
    cur.nb = $("wf-nbselect").value
    touch(cur)
    info()
    renderAll()
$("wf-nbselect").addEventListener("change", on_change)
def on_click_9(e):
    b = e.target.closest("button")
    if not b:
        return
    cur.color = b.dataset.c
    touch(cur)
    renderMeta()
    renderList()
$("wf-colors").addEventListener("click", on_click_9)
def on_click_10(e):
    b = e.target.closest("[data-rm]")
    if not b:
        return
    def keep_t(t):
        return t != b.dataset.rm
    cur.tags = cur.tags.filter(keep_t)
    touch(cur)
    renderMeta()
    renderRail()
    renderList()
$("wf-chips").addEventListener("click", on_click_10)
def on_keydown_4(e):
    if e.key != "Enter" and e.key != ",":
        return
    e.preventDefault()
    t = e.target.value.trim().replace(regex(r"^#+", ""), "").replace(regex(r"[\s,#]+", "g"), "-").toLowerCase().slice(0, 30)
    if t and not (cur.tags or []).includes(t):
        cur.tags = (cur.tags or []).concat(t)
        touch(cur)
        renderMeta()
        renderRail()
        renderList()
    e.target.value = ""
$("wf-taginput").addEventListener("keydown", on_keydown_4)
# ---------- creating, daily notes, notebooks, trash ----------
def newNote(extra, open):
    n = blank(Object.assign({"nb": stream.id if stream.kind == "nb" else ""}, extra or {}))
    notes.push(n)
    touch(n)
    renderAll()
    if open != False:
        if stream.kind == "scratch" or stream.kind == "trash":
            stream = {"kind": "all"}
            renderAll()
        mode = "visual" if mode == "view" else mode
        openNote(n)
    return n
def today():
    key = ymd(Date())
    def find_x_5(x):
        return not x.trashed and x.title == key
    n = notes.find(find_x_5)
    if not n:
        def find_b_2(b):
            return b.name == "Journal"
        jb = nbs.find(find_b_2)
        if not jb:
            jb = {"id": uid(), "name": "Journal", "color": COLORS[6]}
            nbs.push(jb)
            saveNbs()
        n = blank({"title": key, "nb": jb.id, "tags": ["journal"], "text": ("/ " if newLang() == "pk" else "# ") + Date().toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"}) + "\n"})
        notes.push(n)
        touch(n)
    stream = {"kind": "today"}
    renderAll()
    openNote(n)
# a notebook's name, color and removal
def notebookDialog(id):
    def find_b_3(b):
        return b.id == id
    nb = nbs.find(find_b_3)
    if not nb:
        return
    def keep_n_7(n):
        return n.nb == id and not n.trashed
    count = notes.filter(keep_n_7).length
    def map_c_3(c):
        return "<button type=\"button\" data-c=\"" + c + "\" class=\"" + ("on" if (nb.color or "") == c else "") + "\" style=\"background:" + (c or "linear-gradient(135deg,#fff 45%,#ff8a1b 46%,#ff8a1b 54%,#fff 55%)") + "\" aria-label=\"Color " + (c or "none") + "\"></button>"
    def dialog_fn_b(b):
        name = b.querySelector("#nb-name")
        def save():
            v = name.value.trim().slice(0, 40)
            if v and v != nb.name:
                nb.name = v
                saveNbs()
                renderAll()
                if cur:
                    renderMeta()
        name.addEventListener("change", save)
        def on_keydown_5(e):
            if e.key == "Enter":
                save()
                closeDialog()
        name.addEventListener("keydown", on_keydown_5)
        def on_click_11(e):
            c = e.target.closest("button")
            if not c:
                return
            nb.color = c.dataset.c
            saveNbs()
            def each_x(x):
                return x.classList.toggle("on", x == c)
            b.querySelectorAll("#nb-colors button").forEach(each_x)
            renderAll()
        b.querySelector("#nb-colors").addEventListener("click", on_click_11)
        def on_click_12():
            return exportNotebook(id)
        b.querySelector("#nb-kw").addEventListener("click", on_click_12)
        def on_click_13():
            if not confirm("Delete the notebook \"" + nb.name + "\"?" + (" Its notes will stay in All notes." if count else "")):
                return
            def each_n_2(n):
                if n.nb == id:
                    n.nb = ""
                    touch(n)
            notes.forEach(each_n_2)
            def keep_x_2(x):
                return x.id != id
            nbs = nbs.filter(keep_x_2)
            saveNbs()
            if stream.kind == "nb" and stream.id == id:
                stream = {"kind": "all"}
            closeDialog()
            if cur:
                renderMeta()
            renderAll()
            toast("Notebook deleted!")
        b.querySelector("#nb-del").addEventListener("click", on_click_13)
        def later_3():
            return name.focus()
        setTimeout(later_3, 30)
    dialog("Notebook", "<div class=\"wf-row\"><span>Name</span><input type=\"text\" id=\"nb-name\" maxlength=\"40\" value=\"" + esc(nb.name) + "\"></div>" + "<div class=\"wf-row\"><span>Color<small>The color on its notes in the list</small></span><span class=\"wf-colors wf-nbcolors\" id=\"nb-colors\">" + COLORS.map(map_c_3).join("") + "</span></div>" + "<div class=\"wf-row\"><span>Save this notebook<small>A .kw file with its " + count + (" note" if count == 1 else " notes") + ", which Waterflow can open again</small></span><button type=\"button\" class=\"wf-btn\" id=\"nb-kw\">Export .kw</button></div>" + "<div class=\"wf-row\"><span>Delete this notebook<small>" + ("Its " + count + (" note stays" if count == 1 else " notes stay") + " in All notes, just without a notebook." if count else "It has no notes in it.") + "</small></span><button type=\"button\" class=\"wf-btn danger\" id=\"nb-del\">Delete notebook</button></div>", dialog_fn_b)
def addNotebook():
    name = (prompt("Name the new notebook") or "").trim()
    if not name:
        return
    b = {"id": uid(), "name": name.slice(0, 40), "color": COLORS[1 + nbs.length % (COLORS.length - 1)]}
    nbs.push(b)
    saveNbs()
    stream = {"kind": "nb", "id": b.id}
    renderAll()
def trash(n):
    n.trashed = Date.now()
    touch(n)
    if cur == n:
        closeNote()
    renderAll()
    toast("Moved to the trash. Open Trash to bring it back!")
def restore(n):
    n.trashed = 0
    touch(n)
    renderAll()
    toast("Restored!")
async def wipe(n):
    def keep_x_3(x):
        return x != n
    notes = notes.filter(keep_x_3)
    await store.del(n.id)
    if cur == n:
        closeNote()
    renderAll()
    meter()
def on_click_14():
    return newNote()
$("wf-new").addEventListener("click", on_click_14)
def on_click_15():
    return newNote()
$("wf-empty-new").addEventListener("click", on_click_15)
$("wf-addnb").addEventListener("click", addNotebook)
def on_click_16():
    body.dataset.rail = "" if body.dataset.rail == "open" else "open"
$("wf-railopen").addEventListener("click", on_click_16)
def on_click_17(e):
    if body.dataset.rail == "open" and not e.target.closest("#wf-rail") and not e.target.closest("#wf-railopen"):
        body.dataset.rail = ""
document.addEventListener("click", on_click_17)
# ---------- inserting (the toolbar) ----------
def fn_s(s):
    return "**" + (s or "bold") + "**"
def fn_s_2(s):
    return "*" + (s or "italic") + "*"
def fn_s_3(s):
    return "`" + (s or "code") + "`"
def fn_s_4(s):
    return "#Y#" + (s or "highlight") + "#"
def fn_3():
    return "[__8|answer]"
TOOLS_KD = [["B", "Bold", "wf-b", fn_s], ["I", "Italic", "wf-i", fn_s_2], ["Code", "Inline code", "", fn_s_3], ["Highlight", "Highlight with a color chip", "", fn_s_4], ["Blank", "A blank to fill in", "", fn_3], ["Divider", "A divider line", "", None, "::divider{aqua|Section|blue}"], ["Heading", "A heading", "", None, "# Heading"], ["List", "A bulleted list", "", None, "- First\n- Second\n- Third"], ["Quote", "A quote", "", None, "> A thought worth keeping"], ["Code block", "A styled code block", "", None, "```js{terminal|Code}\nconsole.log(\"flow!\");\n```"], ["Table", "A table", "", None, "| Name | Note |\n| --- | --- |\n| One | First |"], ["Math", "An equation", "", None, "$$e^{i\\pi} + 1 = 0$$"], ["Practice box", "Room to write", "", None, "::blank{box|3|Write here}"]]
# the same tools in Poolside Keydown's own marks (in Visual they are turned into Keydown as they go in)
def fn_s_5(s):
    return "<b " + (s or "bold") + ">"
def fn_s_6(s):
    return "<i " + (s or "italic") + ">"
def fn_s_7(s):
    return "<ring " + (s or "ring") + ">"
def fn_s_8(s):
    return "<buoy " + (s or "buoy") + ">"
def fn_s_9(s):
    return "<foam " + (s or "foam") + ">"
def fn_s_10(s):
    return "<deep " + (s or "deep") + ">"
def fn_s_11(s):
    return "<tile " + (s or "tile") + ">"
def fn_s_12(s):
    return "<drop " + (s or "drop") + ">"
def fn_s_13(s):
    return "<halo " + (s or "halo") + ">"
def fn_4():
    return "<blank 8|answer>"
def fn_s_14(s):
    return "<cover " + (s or "secret") + ">"
def fn_s_15(s):
    return "<link https://example.com " + (s or "link") + ">"
TOOLS_PK = [["B", "Bold", "wf-b", fn_s_5], ["I", "Italic", "wf-i", fn_s_6], ["Ring", "An orange ring chip", "", fn_s_7], ["Buoy", "An orange bubble chip", "", fn_s_8], ["Foam", "A cyan bubble chip", "", fn_s_9], ["Deep", "A blue bubble chip", "", fn_s_10], ["Tile", "A blue toast chip", "", fn_s_11], ["Drop", "A water drop", "", fn_s_12], ["Halo", "A halo mark", "", fn_s_13], ["Blank", "A blank to fill in", "", fn_4], ["Divider", "A divider line", "", None, "/~ rope | Section | blue"], ["Heading", "A heading", "", None, "/ Heading"], ["List", "A ring list", "", None, "() First\n() Second\n() Third"], ["Quote", "A quiet quote", "", None, "<< A thought worth keeping"], ["Callout", "A callout", "", None, "<! Heads up"], ["Code block", "A styled code block", "", None, "```js{terminal|Code}\nconsole.log(\"flow!\");\n```"], ["Table", "A table", "", None, "[= Name | Note =]\n[ One | First ]\n[ Two | Second ]"], ["Cover", "A pool cover over a secret", "", fn_s_14], ["Link", "A link", "", fn_s_15], ["Math", "An equation", "", None, "$$e^{i\\pi} + 1 = 0$$"], ["Practice box", "Room to write", "", None, "(_ box|3|Write here _)"]]
TOOLS = TOOLS_PK
def buildTools():
    TOOLS = TOOLS_PK if isPK(cur) else TOOLS_KD
    def map_t_4(t, i):
        return "<button type=\"button\" class=\"" + t[2] + "\" data-t=\"" + i + "\" title=\"" + esc(t[1]) + "\">" + esc(t[0]) + "</button>"
    $("wf-tools").innerHTML = TOOLS.map(map_t_4).join("") + ("<button type=\"button\" data-t=\"chips\" title=\"Every Poolside chip\">Chips</button><button type=\"button\" data-t=\"notes\" title=\"Quotes, callouts and notes\">Notes</button><button type=\"button\" data-t=\"dividers\" title=\"All the lane dividers\">Dividers</button><button type=\"button\" data-t=\"codes\" title=\"Code block styles\">Code</button>" if isPK(cur) else "") + "<button type=\"button\" data-t=\"psl\" title=\"Poolside Style Lookup: search 4,500 Poolside styles\">Styles</button><button type=\"button\" data-t=\"skills\" title=\"Dice, timers, flashcards and more\">Skills</button>"
def insertText(snippet, wrapFn):
    if not cur:
        return
    if mode == "source":
        ta = $("wf-source")
        a = ta.selectionStart
        b = ta.selectionEnd
        const sel = ta.value.slice(a, b)
        const text = wrapFn(sel) if wrapFn else snippet
        pre = "\n" if not wrapFn and a > 0 and ta.value[a - 1] != "\n" else ""
        ta.focus()
        ta.setRangeText(pre + text, a, b, "end")
        ta.dispatchEvent(Event("input"))
        return
    # Visual: a word-sized mark is typed at the caret and formatted at once; whole blocks are added at the end of the note
    if wrapFn:
        const sel = String(window.getSelection and window.getSelection() or "")
        let text = wrapFn(sel) if wrapFn else snippet
        if isPK(cur):
            text = PKX.toKD(text)
        const v = $("wf-visual")
        v.focus()
        document.execCommand("insertText", False, text)
        try:
            ed.format()
        except Exception as e:
            pass
        cur.text = keep(cur, ed.getText())
        touch(cur)
        afterTextChange(False)
    else:
        ed.setText(ed.getText().replace(regex(r"\s+$", ""), "") + "\n\n" + (PKX.toKD(snippet) if isPK(cur) else snippet) + "\n")
        cur.text = keep(cur, ed.getText())
        touch(cur)
        afterTextChange(False)
        const v = $("wf-visual")
        v.scrollTop = v.scrollHeight
def on_mousedown(e):
    if e.target.closest("button"):
        e.preventDefault()
$("wf-tools").addEventListener("mousedown", on_mousedown)
def on_click_18(e):
    b = e.target.closest("button")
    if not b:
        return
    if b.dataset.t == "skills":
        skillsMenu(b)
        return
    if b.dataset.t == "chips":
        chipsMenu(b)
        return
    if b.dataset.t == "psl":
        pslOpen()
        return
    if b.dataset.t == "notes":
        notesMenu(b)
        return
    if b.dataset.t == "dividers":
        dividersMenu(b)
        return
    if b.dataset.t == "codes":
        codesMenu(b)
        return
    t = TOOLS[Number(b.dataset.t)]
    if not t:
        return
    if t[3]:
        insertText(None, t[3])
    else:
        insertText(t[4])
$("wf-tools").addEventListener("click", on_click_18)
# Poolside Style Lookup: any of the 8,550 Poolside styles, put on the selected words (or a sample word)
def pslOpen():
    if not window.PSL:
        toast("Poolside Style Lookup did not load!")
        return
    def insert_2(st):
        pk = cur and isPK(cur)
        def insert_text_fn_sel(sel):
            return "<" + st.id + " " + (sel or "Text") + ">" if pk else "@" + st.id + "@" + (sel or "Text") + "@"
        insertText(None, insert_text_fn_sel)
    window.PSL.open({"verb": "put it on your words", "insert": insert_2})
# every Poolside chip, to put on the selected words (or on a sample word)
def chipsMenu(btn):
    def keep_n_8(n):
        return n != "blank" and n != "box" and n != "b" and n != "i"
    names = PKX.NAMES.filter(keep_n_8)
    def map_n_2(n):
        def fn_5():
            def insert_text_fn_sel_2(sel):
                return "<" + n + " " + (sel or n) + ">"
            return insertText(None, insert_text_fn_sel_2)
        return [n, fn_5]
    menu(btn, names.map(map_n_2))
def notesMenu(btn):
    def map_n_3(n):
        def fn_6():
            return insertText(n[1] + " A thought worth keeping")
        return [n[0] + "   " + n[1], fn_6]
    menu(btn, PKX.NOTES.map(map_n_3))
def dividersMenu(btn):
    def map_d(d):
        def fn_7():
            return insertText("/~ " + d + " | Section | blue")
        return [d, fn_7]
    menu(btn, Object.keys(PKX.DIVIDERS).map(map_d))
def codesMenu(btn):
    def map_f(f):
        def fn_8():
            return insertText("```js{" + f + "|Code}\nconsole.log(\"flow!\");\n```")
        return [f, fn_8]
    menu(btn, Object.keys(PKX.FENCES).map(map_f))
def skillsMenu(btn):
    if mode != "visual":
        toast("Skills live in Visual mode: switch to Visual to add one!")
        return
    list = KD.skills or []
    def map_s(s):
        def fn_9():
            try:
                ed.insertSkill(s.name)
                cur.text = keep(cur, ed.getText())
                touch(cur)
                afterTextChange(False)
            except Exception as e:
                toast("That skill did not open!")
        return [s.label or s.name, fn_9]
    menu(btn, list.map(map_s))
# ---------- menus and dialogs ----------
def menu(anchor, items):
    m = $("wf-menu")
    def map_it(it, i):
        return "<hr>" if it == "-" else "<button type=\"button\" data-i=\"" + i + "\" class=\"" + (it[2] or "") + "\">" + esc(it[0]) + "</button>"
    m.innerHTML = items.map(map_it).join("")
    m.hidden = False
    r = anchor.getBoundingClientRect()
    m.style.left = Math.max(8, Math.min(innerWidth - 210, r.right - 190)) + "px"
    m.style.top = Math.min(innerHeight - m.offsetHeight - 8, r.bottom + 6) + "px"
    def onclick_2(e):
        b = e.target.closest("button")
        if not b:
            return
        m.hidden = True
        items[Number(b.dataset.i)][1]()
    m.onclick = onclick_2
def on_mousedown_2(e):
    m = $("wf-menu")
    if not m.hidden and not m.contains(e.target):
        m.hidden = True
document.addEventListener("mousedown", on_mousedown_2)
def dialog(title, html, after):
    $("wf-dlg-title").textContent = title
    $("wf-dlg-body").innerHTML = html
    $("wf-dialog").hidden = False
    if after:
        after($("wf-dlg-body"))
def closeDialog():
    $("wf-dialog").hidden = True
$("wf-dlg-x").addEventListener("click", closeDialog)
def on_mousedown_3(e):
    if e.target == $("wf-dialog"):
        closeDialog()
$("wf-dialog").addEventListener("mousedown", on_mousedown_3)
def on_click_19(e):
    if not cur:
        return
    items = []
    if cur.trashed:
        def fn_10():
            restore(cur)
            closeNote()
        def fn_11():
            if confirm("Delete this note forever?"):
                wipe(cur)
        items.push(["Restore", fn_10], ["Delete forever", fn_11, "danger"])
    else:
        def fn_12():
            return exportNote(cur)
        def fn_13():
            return exportNote(cur, True)
        def fn_14():
            readMode()
            try:
                navigator.clipboard.writeText(cur.text)
                toast("Copied the Keydown text!")
            except Exception as x:
                toast("Could not copy here!")
        items.push(["Duplicate", duplicate], ["Switch to Classic Keydown" if isPK(cur) else "Switch to Poolside Keydown", convertLang] if PKX else "-", ["Export as .kdp" if isPK(cur) else "Export as .kd", fn_12], ["Export as .kd (plain Keydown)", fn_13] if isPK(cur) else "-", ["Copy as Keydown", fn_14], ["Print or save as PDF", printNote])
        if not cur.scratch:
            def fn_15():
                return trash(cur)
            items.push("-", ["Move to trash", fn_15, "danger"])
        else:
            def fn_16():
                cur.text = ""
                loadMode()
                touch(cur)
                afterTextChange(False)
            items.push("-", ["Clear the scratch note", fn_16, "danger"])
    menu($("wf-more"), items)
$("wf-more").addEventListener("click", on_click_19)
def convertLang():
    if not cur or not PKX:
        return
    readMode()
    kd = kdOf(cur)
    to = "kd" if isPK(cur) else "pk"
    cur.lang = to
    cur.text = PKX.toPK(kd) if to == "pk" else kd
    touch(cur)
    skin()
    buildTools()
    $("wf-source").placeholder = "Write Poolside Keydown here" if to == "pk" else "Write Keydown here"
    loadMode()
    afterTextChange(False)
    renderList()
    toast("This note is written in Poolside Keydown now!" if to == "pk" else "This note is written in Classic Keydown now!")
def duplicate():
    readMode()
    n = blank({"lang": cur.lang, "title": (cur.title or titleOf(cur)) + " copy", "text": cur.text, "nb": cur.nb, "tags": (cur.tags or []).slice(), "color": cur.color})
    notes.push(n)
    touch(n)
    renderAll()
    openNote(n)
def printNote():
    readMode()
    v = $("wf-view")
    was = mode
    v.innerHTML = KD.render(kdOf(cur))
    try:
        KD.upgrade(v)
    except Exception as e:
        pass
    v.hidden = False
    body.dataset.printing = "1"
    def done():
        body.dataset.printing = ""
        v.hidden = was != "view"
        window.removeEventListener("afterprint", done)
    window.addEventListener("afterprint", done)
    def later_4():
        return window.print()
    setTimeout(later_4, 80)
# ---------- files: .kd, backups, and the old Waterflow ----------
def download(name, text, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(Blob([text], {"type": type or "text/plain"}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    def later_5():
        return URL.revokeObjectURL(a.href)
    setTimeout(later_5, 4000)
def fileName(n):
    return (titleOf(n).replace(regex(r"[^\w\- ]+", "g"), "").trim() or "note").slice(0, 60)
def kdFile(n):
    head = ["---", "format: \"keydown-text\"", "app: \"Waterflow\"", "title: " + JSON.stringify(titleOf(n)), "created: " + Date(n.created).toISOString()]
    if (n.tags or []).length:
        head.push("tags: [" + n.tags.join(", ") + "]")
    return head.concat(["---", "", kdOf(n), ""]).join("\n")
# Poolside Keydown notes are saved as .kdp: the same header, then the note exactly as it is written in Poolside Keydown
def kdpFile(n):
    head = ["---", "format: \"poolside-keydown-text\"", "app: \"Waterflow\"", "title: " + JSON.stringify(titleOf(n)), "created: " + Date(n.created).toISOString()]
    if (n.tags or []).length:
        head.push("tags: [" + n.tags.join(", ") + "]")
    return head.concat(["---", "", String(n.text or "").replace(regex(r"\s+$", ""), ""), ""]).join("\n")
def exportNote(n, plain):
    readMode()
    if isPK(n) and not plain:
        download(fileName(n) + ".kdp", kdpFile(n))
        toast("Exported " + fileName(n) + ".kdp!")
    else:
        download(fileName(n) + ".kd", kdFile(n))
        toast("Exported " + fileName(n) + ".kd!")
# a whole notebook is a .kw file: its name and color, and every note in it (each keeps its own language)
def exportNotebook(id):
    def find_b_4(b):
        return b.id == id
    nb = nbs.find(find_b_4)
    if not nb:
        return
    readMode()
    def keep_n_9(n):
        return n.nb == id and not n.trashed and not n.scratch
    list = notes.filter(keep_n_9)
    def map_n_4(n):
        return {"title": n.title or "", "text": n.text or "", "lang": "pk" if n.lang == "pk" else "kd", "tags": n.tags or [], "pinned": not not n.pinned, "color": n.color or "", "created": n.created, "updated": n.updated}
    out = {"format": "waterflow-notebook", "version": 1, "app": "Waterflow", "exported": Date().toISOString(), "notebook": {"name": nb.name, "color": nb.color or ""}, "notes": list.map(map_n_4)}
    name = (nb.name.replace(regex(r"[^\w\- ]+", "g"), "").trim() or "notebook").slice(0, 60)
    download(name + ".kw", JSON.stringify(out, None, 1), "application/json")
    toast("Exported " + name + ".kw with " + list.length + (" note!" if list.length == 1 else " notes!"))
def importNotebook(o):
    src = o.notebook or {}
    name = String(src.name or "Notebook").slice(0, 40)
    def find_b_5(b):
        return b.name == name
    nb = nbs.find(find_b_5)
    if not nb:
        nb = {"id": uid(), "name": name, "color": src.color or ""}
        nbs.push(nb)
        saveNbs()
    made = 0
    def each_n_3(n):
        def find_x_6(x):
            return x.nb == nb.id and not x.trashed and x.title == (n.title or "") and x.created == n.created and x.text == (n.text or "")
        dup = notes.find(find_x_6)
        if dup:
            return
        nn = blank({"lang": "pk" if n.lang == "pk" else "kd", "title": n.title or "", "text": n.text or "", "nb": nb.id, "tags": n.tags if Array.isArray(n.tags) else [], "pinned": not not n.pinned, "color": n.color or "", "created": n.created or Date.now()})
        notes.push(nn)
        touch(nn)
        made += 1
    (o.notes or []).forEach(each_n_3)
    return made
def fromKd(text, name):
    meta = {}
    bodyText = String(text).replace(regex(r"\r", "g"), "")
    m = regex(r"^---\n([\s\S]*?)\n---\n?", "").exec(bodyText)
    if m:
        bodyText = bodyText.slice(m[0].length).replace(regex(r"^\n", ""), "")
        def each_l_2(l):
            k = regex(r"^([a-z_]+):\s*(.*)$", "").exec(l)
            if k:
                meta[k[1]] = k[2]
        m[1].split("\n").forEach(each_l_2)
    title = name.replace(regex(r"\.[^.]+$", ""), "")
    try:
        if meta.title:
            title = JSON.parse(meta.title)
    except Exception as e:
        title = meta.title or title
    def map_t_5(t):
        return t.trim()
    tags = meta.tags.replace(regex(r"[\[\]]", "g"), "").split(",").map(map_t_5).filter(Boolean) if meta.tags else []
    # an old export keeps the page as HTML after the header: it becomes Keydown text
    if regex(r"^\s*<(div|h[1-6]|p|span|ul|ol|table)\b", "i").test(bodyText):
        d = document.createElement("div")
        d.innerHTML = bodyText
        try:
            bodyText = KD.toText(d)
        except Exception as e:
            pass
    return blank({"lang": "kd", "title": title, "text": bodyText.replace(regex(r"\s+$", ""), "") + "\n", "tags": tags, "created": Date.parse(meta.created) if meta.created and not isNaN(Date.parse(meta.created)) else Date.now()})
def fromKdp(text, name):
    n = fromKd(text, name)
    n.lang = "pk"
    return n
async def importFiles(files):
    made = 0
    lastNb = None
    for f in files:
        text = await f.text()
        if regex(r"\.kw$", "i").test(f.name):
            try:
                const o = JSON.parse(text)
                if not o or o.format != "waterflow-notebook" or not Array.isArray(o.notes):
                    raise 0
                made += importNotebook(o)
                def find_b_6(b):
                    return b.name == String((o.notebook or {}).name or "Notebook").slice(0, 40)
                lastNb = nbs.find(find_b_6) or lastNb
            except Exception as e:
                toast(f.name + " is not a Waterflow notebook!")
        elif regex(r"\.kdp$", "i").test(f.name):
            const n = fromKdp(text, f.name)
            notes.push(n)
            touch(n)
            made += 1
        elif regex(r"\.(json|waterflow)$", "i").test(f.name):
            try:
                const o = JSON.parse(text)
                if not o or not Array.isArray(o.notes):
                    raise 0
                def each_b_3(b):
                    def find_x_7(x):
                        return x.id == b.id
                    if not nbs.find(find_x_7):
                        nbs.push(b)
                (o.notebooks or []).forEach(each_b_3)
                saveNbs()
                def each_n_4(n):
                    def find_x_8(x):
                        return x.id == n.id
                    ex = notes.find(find_x_8)
                    if ex:
                        if (n.updated or 0) > ex.updated:
                            Object.assign(ex, n)
                            touch(ex)
                    else:
                        nn = Object.assign(blank(), n)
                        notes.push(nn)
                        touch(nn)
                        made += 1
                o.notes.forEach(each_n_4)
            except Exception as e:
                toast(f.name + " is not a Waterflow backup!")
        else:
            const n = fromKd(text, f.name)
            notes.push(n)
            touch(n)
            made += 1
    if lastNb and files.length == 1:
        stream = {"kind": "nb", "id": lastNb.id}
    renderAll()
    toast("Brought in " + made + (" note!" if made == 1 else " notes!") if made else "Nothing new to bring in!")
    if made == 1 and files.length == 1 and not lastNb:
        openNote(notes[notes.length - 1])
def on_change_2(e):
    importFiles(Array.from(e.target.files))
    e.target.value = ""
$("wf-file").addEventListener("change", on_change_2)
def on_dragover(e):
    if e.dataTransfer and Array.from(e.dataTransfer.types or []).includes("Files"):
        e.preventDefault()
window.addEventListener("dragover", on_dragover)
def on_drop(e):
    if e.dataTransfer and e.dataTransfer.files and e.dataTransfer.files.length:
        e.preventDefault()
        importFiles(Array.from(e.dataTransfer.files))
window.addEventListener("drop", on_drop)
def dataDialog():
    def keep_n_10(n):
        return n.trashed
    def dialog_fn_b_2(b):
        def onclick_3():
            readMode()
            download("waterflow-backup-" + ymd(Date()) + ".waterflow", JSON.stringify({"app": "Waterflow", "version": 2, "exported": Date().toISOString(), "notebooks": nbs, "notes": notes}, None, 1), "application/json")
            toast("Backup saved!")
        b.querySelector("#d-all").onclick = onclick_3
        def onclick_4():
            return cur and exportNote(cur)
        b.querySelector("#d-one").onclick = onclick_4
        dk = b.querySelector("#d-onekd")
        if dk:
            def onclick_5():
                return cur and exportNote(cur, True)
            dk.onclick = onclick_5
        def onclick_6():
            if stream.kind == "nb":
                exportNotebook(stream.id)
        b.querySelector("#d-nb").onclick = onclick_6
        def onclick_7():
            return $("wf-file").click()
        b.querySelector("#d-imp").onclick = onclick_7
        async def onclick_8():
            def keep_n_11(n):
                return n.trashed
            t = notes.filter(keep_n_11)
            if not t.length:
                return
            if not confirm("Delete " + t.length + " notes forever?"):
                return
            for n in t:
                await wipe(n)
            closeDialog()
            toast("Trash emptied!")
        b.querySelector("#d-trash").onclick = onclick_8
        def onclick_9():
            closeDialog()
            importLegacy(True)
        b.querySelector("#d-leg").onclick = onclick_9
    dialog("Your notes, your files", "<h4>Export</h4>" + "<div class=\"wf-row\"><span>All notes<small>One backup file with every note and notebook</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-all\">Export backup</button></div>" + "<div class=\"wf-row\"><span>This note<small>" + ("A .kdp file (Poolside Keydown), or plain Keydown as .kd" if cur and isPK(cur) else "A .kd file other Radii apps can open") + "</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-one\"" + ("" if cur else " disabled") + ">Export " + (".kdp" if cur and isPK(cur) else ".kd") + "</button>" + ("<button type=\"button\" class=\"wf-btn\" id=\"d-onekd\">Export .kd</button>" if cur and isPK(cur) else "") + "</div>" + "<div class=\"wf-row\"><span>A notebook<small>" + ("A .kw file with every note in the open notebook" if stream.kind == "nb" else "Open a notebook first, then export it as a .kw file") + "</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-nb\"" + ("" if stream.kind == "nb" else " disabled") + ">Export .kw</button></div>" + "<h4>Import</h4><div class=\"wf-row\"><span>.kd, .kdp, .kw, .txt, .md or a Waterflow backup<small>You can also drop files anywhere in the window</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-imp\">Choose files</button></div>" + "<h4>Clean up</h4><div class=\"wf-row\"><span>Trash<small>" + notes.filter(keep_n_10).length + " notes waiting (they are removed for good after 30 days)</small></span><button type=\"button\" class=\"wf-btn danger\" id=\"d-trash\">Empty the trash</button></div>" + "<h4>The old Waterflow</h4><div class=\"wf-row\"><span>Waterflow Legacy<small>Still available in The Archives</small></span><a class=\"wf-btn\" href=\"/waterflow-legacy/\">Open Legacy</a><button type=\"button\" class=\"wf-btn\" id=\"d-leg\">Bring its notes in</button></div>", dialog_fn_b_2)
$("wf-open-data").addEventListener("click", dataDialog)
def legacySlots():
    out = []
    def each_p_2(p):
        v = LS("waterflow_save_slot_" + p[0])
        if v and v.replace(regex(r"<[^>]*>", "g"), "").trim().length > 24:
            out.push([p[1], v])
    [["1", "Legacy: Primary Pad"], ["2", "Legacy: Secondary Pad"]].forEach(each_p_2)
    return out
def legacyOffer():
    box = $("wf-legacy")
    s = legacySlots()
    if not s.length or LS("waterflow2_legacy_done") == "1":
        box.hidden = True
        return
    box.hidden = False
    box.innerHTML = "<b>Found notes from Waterflow Legacy!</b><br>Bring " + ("your pad" if s.length == 1 else "your " + s.length + " pads") + " into this Waterflow. The old app keeps its copy!<br><button type=\"button\" class=\"wf-gel\" id=\"wf-legacy-go\">Bring them in</button>"
    def onclick_10():
        return importLegacy(False)
    box.querySelector("#wf-legacy-go").onclick = onclick_10
def importLegacy(manual):
    s = legacySlots()
    if not s.length:
        toast("There are no Waterflow Legacy notes in this browser!")
        return
    def find_b_7(b):
        return b.name == "From Legacy"
    nb = nbs.find(find_b_7)
    if not nb:
        nb = {"id": uid(), "name": "From Legacy", "color": COLORS[2]}
        nbs.push(nb)
        saveNbs()
    def each_p_3(p):
        d = document.createElement("div")
        d.innerHTML = p[1]
        t = ""
        try:
            t = KD.toText(d)
        except Exception as e:
            t = d.textContent
        n = blank({"title": p[0].replace("Legacy: ", ""), "text": PKX.toPK(t.replace(regex(r"\s+$", ""), "") + "\n") if PKX and newLang() == "pk" else t.replace(regex(r"\s+$", ""), "") + "\n", "nb": nb.id})
        notes.push(n)
        touch(n)
    s.forEach(each_p_3)
    LS("waterflow2_legacy_done", "1")
    stream = {"kind": "nb", "id": nb.id}
    renderAll()
    legacyOffer()
    toast("Brought in " + s.length + (" pad!" if s.length == 1 else " pads!"))
# ---------- settings and the guide ----------
def settingsDialog():
    def sw(id, on):
        return "<input type=\"checkbox\" class=\"wf-switch\" id=\"" + id + "\"" + (" checked" if on else "") + ">"
    def dialog_fn_b_3(b):
        b.querySelector("#s-theme").value = S.theme
        b.querySelector("#s-kd").value = "classic" if S.kd == "classic" else "poolside"
        b.querySelector("#s-width").value = String(S.width)
        def bind(id, key, fn):
            el = b.querySelector(id)
            def onchange_2():
                S[key] = el.checked if el.type == "checkbox" else (Number(el.value) if key == "width" else el.value)
                applySettings()
                if fn:
                    fn()
            el.onchange = onchange_2
        bind("#s-theme", "theme")
        bind("#s-kd", "kd")
        bind("#s-width", "width")
        bind("#s-bub", "bubbles")
        bind("#s-snd", "sound", blip)
        bind("#s-spl", "spell")
        bind("#s-out", "outline")
    dialog("Settings", "<div class=\"wf-row\"><span>Look<small>Day water, night water or warm sand</small></span><select id=\"s-theme\"><option value=\"day\">Aero day</option><option value=\"night\">Lagoon night</option><option value=\"sand\">Warm sand</option></select></div>" + "<div class=\"wf-row\"><span>Keydown for new notes<small>Poolside Keydown has its own marks (/ Title, &lt;ring text&gt;, () lists) and styles. Classic Keydown is the one Writeout uses. You can switch any note from its ... menu</small></span><select id=\"s-kd\"><option value=\"poolside\">Poolside Keydown</option><option value=\"classic\">Classic Keydown</option></select></div>" + "<div class=\"wf-row\"><span>Page width<small>How wide the note paper is</small></span><select id=\"s-width\"><option value=\"640\">Narrow</option><option value=\"780\">Comfortable</option><option value=\"960\">Wide</option></select></div>" + "<div class=\"wf-row\"><span>Drifting bubbles</span>" + sw("s-bub", S.bubbles) + "</div>" + "<div class=\"wf-row\"><span>Water-drop sounds<small>A soft blip on the gel buttons</small></span>" + sw("s-snd", S.sound) + "</div>" + "<div class=\"wf-row\"><span>Spell checking</span>" + sw("s-spl", S.spell) + "</div>" + "<div class=\"wf-row\"><span>Outline panel</span>" + sw("s-out", S.outline) + "</div>" + "<h4>Shortcuts</h4><div class=\"wf-row\"><span><kbd>Ctrl</kbd> <kbd>K</kbd> quick switcher<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>N</kbd> new note<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>F</kbd> focus mode<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>M</kbd> switch View, Visual and Source</span></div>", dialog_fn_b_3)
$("wf-open-settings").addEventListener("click", settingsDialog)
def on_click_20():
    pk = PKX and (isPK(cur) if cur else S.kd != "classic")
    def guide_fn_t(t):
        return KD.render(t)
    def dialog_fn_b_4(b):
        try:
            KD.upgrade(b)
        except Exception as e:
            pass
    dialog("Poolside Keydown" if pk else "Every Keydown tag", (PKX.guide(guide_fn_t) + "<h4>Everything else is Keydown</h4>" if pk else "") + "<div class=\"keydown-doc\" style=\"padding:4px 0\">" + KD.guide() + "</div>", dialog_fn_b_4)
$("wf-open-guide").addEventListener("click", on_click_20)
# ---------- the quick switcher ----------
palSel = 0
palItems = []
def commands():
    def fn_17():
        return newNote()
    def fn_18():
        o = ["day", "night", "sand"]
        S.theme = o[(o.indexOf(S.theme) + 1) % 3]
        applySettings()
    def fn_19():
        return $("wf-open-guide").click()
    def fn_20():
        try:
            BL().openDocs()
        except Exception as e:
            toast("The BitLang guide did not open!")
    def fn_21():
        return cur and printNote()
    return [["New note", "Ctrl+Alt+N", fn_17], ["Open today's note", "", today], ["New notebook", "", addNotebook], ["Switch mode: View, Visual, Source", "Ctrl+Alt+M", cycleMode], ["Focus mode", "Ctrl+Alt+F", toggleFocus], ["Theme: next look", "", fn_18], ["Settings", "", settingsDialog], ["Import, export and backups", "", dataDialog], ["Keydown guide", "", fn_19], ["BitLang guide (programs)", "", fn_20], ["Print or save as PDF", "", fn_21], ["Switch this note between Poolside and Classic Keydown", "", convertLang]].concat([["Delete this note", "forever" if cur.trashed else "to the trash", deleteCurrent], ["Recolor this note", "", recolorCurrent]] if cur else []).concat(WM().commands() if WM() and WM().commands else [])
def deleteCurrent():
    if not cur:
        return
    if cur.trashed:
        if confirm("Delete this note forever?"):
            wipe(cur)
        return
    trash(cur)
def recolorCurrent():
    if not cur:
        return
    def map_c_4(c):
        return "<button type=\"button\" data-c=\"" + c + "\" class=\"" + ("on" if (cur.color or "") == c else "") + "\" title=\"" + ("Use this color" if c else "No color") + "\" style=\"background:" + (c or "linear-gradient(135deg,#fff 46%,#e5484d 47% 53%,#fff 54%)") + "\"></button>"
    def dialog_fn_b_5(b):
        def on_click_21(e):
            x = e.target.closest("button")
            if not x or not cur:
                return
            cur.color = x.dataset.c
            touch(cur)
            renderMeta()
            renderList()
            closeDialog()
            toast("Recolored!" if cur.color else "Color removed!")
        b.querySelector("#rc-colors").addEventListener("click", on_click_21)
    dialog("Recolor this note", "<div class=\"wf-colors\" id=\"rc-colors\">" + COLORS.map(map_c_4).join("") + "</div>", dialog_fn_b_5)
def palRender():
    q = $("wf-palq").value.trim().toLowerCase()
    def keep_c(c):
        return not q or c[0].toLowerCase().includes(q)
    def map_c_5(c):
        return {"label": c[0], "hint": c[1], "run": c[2], "cmd": True}
    cmds = commands().filter(keep_c).map(map_c_5)
    def keep_n_12(n):
        return not n.trashed and (titleOf(n) + " " + (n.tags or []).join(" ") + " " + n.text).toLowerCase().includes(q)
    def compare_a_3(a, b):
        return b.updated - a.updated
    def map_n_5(n):
        def run_2():
            stream = {"kind": "all"}
            renderAll()
            openNote(n)
        return {"label": titleOf(n), "hint": nbName(n.nb) or when(n.updated), "run": run_2}
    ns = (notes.filter(keep_n_12) if q else live().slice().sort(compare_a_3).slice(0, 8)).slice(0, 30).map(map_n_5)
    palItems = ns.concat(cmds if q else cmds.slice(0, 4))
    palSel = Math.min(palSel, Math.max(0, palItems.length - 1))
    def map_it_2(it, i):
        return "<button type=\"button\" class=\"wf-palrow" + (" on" if i == palSel else "") + "\" data-i=\"" + i + "\" role=\"option\">" + (ICON.plus if it.cmd else ICON.all) + "<span>" + esc(it.label) + "</span><small>" + esc(it.hint or "") + "</small></button>"
    $("wf-pallist").innerHTML = palItems.map(map_it_2).join("") or "<div class=\"wf-none\">Nothing found!</div>"
def palOpen():
    $("wf-palette").hidden = False
    $("wf-palq").value = ""
    palSel = 0
    palRender()
    def later_6():
        return $("wf-palq").focus()
    setTimeout(later_6, 20)
def palClose():
    $("wf-palette").hidden = True
def palGo(i):
    it = palItems[i]
    if not it:
        return
    palClose()
    it.run()
def on_input_3():
    palSel = 0
    palRender()
$("wf-palq").addEventListener("input", on_input_3)
def on_keydown_6(e):
    if e.key == "ArrowDown":
        e.preventDefault()
        palSel = Math.min(palItems.length - 1, palSel + 1)
        palRender()
    elif e.key == "ArrowUp":
        e.preventDefault()
        palSel = Math.max(0, palSel - 1)
        palRender()
    elif e.key == "Enter":
        e.preventDefault()
        palGo(palSel)
    elif e.key == "Escape":
        palClose()
    on = $("wf-pallist").querySelector(".on")
    if on:
        on.scrollIntoView({"block": "nearest"})
$("wf-palq").addEventListener("keydown", on_keydown_6)
def on_click_22(e):
    b = e.target.closest("button")
    if b:
        palGo(Number(b.dataset.i))
$("wf-pallist").addEventListener("click", on_click_22)
def on_mousedown_4(e):
    if e.target == $("wf-palette"):
        palClose()
$("wf-palette").addEventListener("mousedown", on_mousedown_4)
$("wf-open-palette").addEventListener("click", palOpen)
def cycleMode():
    if not cur:
        return
    switchMode("source" if mode == "visual" else ("view" if mode == "source" else "visual"))
def toggleFocus():
    body.classList.toggle("wf-focus")
    toast("Focus mode on. Press Ctrl+Alt+F to leave!" if body.classList.contains("wf-focus") else "Focus mode off!")
def on_keydown_7(e):
    mod = e.ctrlKey or e.metaKey
    if mod and not e.altKey and not e.shiftKey and e.key.toLowerCase() == "k":
        e.preventDefault()
        palOpen()
    elif mod and e.altKey and e.code == "KeyN":
        e.preventDefault()
        newNote()
    elif mod and e.altKey and e.code == "KeyF":
        e.preventDefault()
        toggleFocus()
    elif mod and e.altKey and e.code == "KeyM":
        e.preventDefault()
        cycleMode()
    elif mod and not e.altKey and e.key.toLowerCase() == "s":
        e.preventDefault()
        readMode()
        if cur:
            touch(cur)
            flush()
        toast("Waterflow saves as you type, and just saved again!")
    elif e.key == "Escape":
        if not $("wf-palette").hidden:
            palClose()
        elif not $("wf-dialog").hidden:
            closeDialog()
        elif not $("wf-menu").hidden:
            $("wf-menu").hidden = True
document.addEventListener("keydown", on_keydown_7)
# ---------- storage meter ----------
async def meter():
    def reduce_a(a, n):
        return a + (n.text or "").length + (n.title or "").length + 200
    used = notes.reduce(reduce_a, 0)
    quota = 0
    try:
        if navigator.storage and navigator.storage.estimate:
            const e = await navigator.storage.estimate()
            quota = e.quota or 0
    except Exception as e:
        pass
    def fmt(b):
        return (b / 1048576).toFixed(1) + " MB" if b > 1048576 else Math.max(1, Math.round(b / 1024)) + " KB"
    $("wf-meter-n").textContent = fmt(used)
    $("wf-meter-fill").style.width = Math.max(3, Math.min(100, used / quota * 100 if quota else used / 52428800 * 100)) + "%"
# ---------- start ----------
async def boot():
    applySettings()
    loadScratch()
    buildTools()
    mode = S.mode if ["view", "visual", "source"].includes(S.mode) else "visual"
    def on_change_3(t):
        if cur and mode == "visual" and not playing():
            cur.text = keep(cur, t)
            afterTextChange(True)
    ed = KD.editor($("wf-visual"), {"value": "", "delay": 300, "spellcheck": S.spell, "onChange": on_change_3})
    def on_input_4():
        if cur and mode == "visual" and not playing():
            cur.text = keep(cur, ed.getText())
            afterTextChange(True)
    $("wf-visual").addEventListener("input", on_input_4)
    # BitLang programs (@@program) come alive in Visual and View, and play over the note
    def each_id_2(id):
        el = $(id)
        el.setAttribute("data-bl-host", "")
        q = 0
        def wake():
            clearTimeout(q)
            def later_7():
                try:
                    if BL() and not playing():
                        BL().hydrate(el)
                except Exception as e:
                    pass
            q = setTimeout(later_7, 60)
        MutationObserver(wake).observe(el, {"childList": True, "subtree": True})
        wake()
    ["wf-visual", "wf-view"].forEach(each_id_2)
    def on_keydown_8(e):
        if e.key == "Enter" and not e.shiftKey and not e.isComposing:
            pkLive()
    $("wf-stage").addEventListener("keydown", on_keydown_8, True)
    def on_keyup(e):
        if e.key == " " and not e.isComposing and pkLive():
            try:
                ed.format()
            except Exception as x:
                pass
            cur.text = keep(cur, ed.getText())
            afterTextChange(True)
    $("wf-visual").addEventListener("keyup", on_keyup)
    notes = await store.all()
    # the trash empties itself after 30 days
    def keep_n_13(n):
        return n.trashed and Date.now() - n.trashed > 30 * 864e5
    old = notes.filter(keep_n_13)
    for n in old:
        await store.del(n.id)
    def keep_n_14(n):
        return not old.includes(n)
    notes = notes.filter(keep_n_14)
    # notes and notebooks colored before Waterflow went Poolside move to the nearest pool color
    moved = False
    def each_n_5(n):
        if OLD_COLOR[n.color]:
            n.color = OLD_COLOR[n.color]
            dirty.add(n.id)
            moved = True
    notes.forEach(each_n_5)
    def each_b_4(b):
        if OLD_COLOR[b.color]:
            b.color = OLD_COLOR[b.color]
            moved = True
    nbs.forEach(each_b_4)
    if moved:
        saveNbs()
        flush()
    showMode(mode)
    renderAll()
    meter()
    legacyOffer()
    m = regex(r"#n=([\w-]+)", "").exec(location.hash)
    def find_n(n):
        return n.id == m[1]
    first = m and notes.find(find_n)
    if first:
        openNote(first)
    elif not notes.length:
        pkOn = newLang() == "pk"
        hello = blank({"title": "Welcome to Waterflow", "tags": ["welcome"], "pinned": True, "color": COLORS[3], "text": "/ Welcome to Waterflow!\nThis note is written in <b Poolside Keydown>: Waterflow's own marks, symbols and styles. Type a mark, press Space or Enter, and it turns into formatting!\n\n// Try these\n() A heading starts with a slash: / Title, // Section\n() A quiet quote: << a thought\n() A callout: <! heads up\n() A <ring ring chip>, a <foam foam chip>, a <tile tile chip> and a <drop water drop>\n() A blank to fill in: <blank 8|answer>\n\n/~ rope | Lanes | blue\n\n// Find your way\n(+) Press Ctrl+K to find anything, or Ctrl+Alt+N for a new note\n(+) Switch between View, Visual and Source at the top\n(+) Open the Guide (bottom left) for every Poolside mark\n<< Prefer plain Keydown? Switch any note from its ... menu!\n" if pkOn else "# Welcome to Waterflow!\nThis is a note, and it is written in **Keydown**: type a tag, press Space or Enter, and it turns into formatting right away!\n\n## Try these\n- Type `#G#a green highlight#` and press Space\n- Write `**bold**` or `*italic*`, then press Enter\n- Add a divider: `::divider{aqua|Section|blue}`\n- A blank to fill in: [__8|answer]\n\n## Find your way\n- Press Ctrl+K to find anything, or Ctrl+Alt+N for a new note\n- Switch between View, Visual and Source at the top\n- Make notebooks on the left, and add #tags to any note!\n"})
        notes.push(hello)
        await store.put(hello)
        renderAll()
        openNote(hello)
        body.dataset.view = "list"
def on_hashchange():
    m = regex(r"#n=([\w-]+)", "").exec(location.hash)
    def find_x_9(x):
        return x.id == m[1]
    n = m and notes.find(find_x_9)
    if n and n != cur:
        openNote(n)
window.addEventListener("hashchange", on_hashchange)
def stream_2():
    return stream
def notes_2():
    return notes
def open_2(id):
    def find_n_2(n):
        return n.id == id
    return openNote(notes.find(find_n_2))
def cur_2():
    return cur
def nbs_2():
    return nbs
def mode_2():
    return mode
def pk_2():
    return PKX
def open_note(n):
    return openNote(n)
def set_stream(s):
    stream = s
    renderAll()
def settings_2():
    return S
def store_2():
    return store
window.Waterflow = {"stream": stream_2, "notes": notes_2, "open": open_2, "newNote": newNote, "highlight": highlight, "cur": cur_2, "nbs": nbs_2, "saveNbs": saveNbs, "touch": touch, "flush": flush, "renderAll": renderAll, "renderList": renderList, "renderRail": renderRail, "toast": toast, "dialog": dialog, "closeDialog": closeDialog, "menu": menu, "readMode": readMode, "loadMode": loadMode, "mode": mode_2, "insertText": insertText, "blank": blank, "titleOf": titleOf, "plain": plain, "words": words, "isPK": isPK, "kdOf": kdOf, "PK": pk_2, "uid": uid, "ymd": ymd, "esc": esc, "when": when, "openNote": open_note, "setStream": set_stream, "settings": settings_2, "applySettings": applySettings, "afterTextChange": afterTextChange, "COLORS": COLORS, "newLang": newLang, "store": store_2}
boot()
