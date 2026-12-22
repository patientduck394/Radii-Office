# radix: js wrap
# Waterflow! A clear, glassy notebook. Notes live in this browser (IndexedDB), are written in Keydown,
# and are edited live with Keydown.js (keydown-engine.js), the same engine as Writeout and Bitbook.
js("'use strict'")
KD = window.Keydown
$ = lambda id: document.getElementById(id)
body = document.body
if not KD:
    document.body.insertAdjacentHTML("afterbegin", "<p style=\"padding:30px\">Waterflow could not load its Keydown engine. Reload the page!</p>")
    return
# ---------- small helpers ----------
uid = lambda: Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
esc = lambda t: String("" if (t == None) else t).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
@arrow
def _cbmrt7_1(k, v):
    try:
        return localStorage.getItem(k) if (v == undefined) else (localStorage.removeItem(k) if (v is null) else localStorage.setItem(k, v))
    except Exception as e:
        return None
LS = _cbmrt7_1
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
    @arrow
    def _cbmrt7_2():
        t.hidden = True
    toastT = setTimeout(_cbmrt7_2, 2600)
@arrow
def _cbmrt7_3(ts):
    d = new Date(ts)
    n = new Date()
    same = d.toDateString() == n.toDateString()
    if same:
        return d.toLocaleTimeString([], {"hour": "numeric", "minute": "2-digit"})
    days = Math.floor((n - d) / 864e5)
    if (days < 7) and (days >= 0):
        return d.toLocaleDateString([], {"weekday": "short"})
    return d.toLocaleDateString([], {"month": "short", "day": "numeric", "year": undefined if (d.getFullYear() == n.getFullYear()) else "numeric"})
when = _cbmrt7_3
ymd = lambda d: (((d.getFullYear() + "-") + String(d.getMonth() + 1).padStart(2, "0")) + "-") + String(d.getDate()).padStart(2, "0")
# ---------- Poolside Keydown (PK): a note is written in PK or in Classic Keydown ('kd') ----------
PKX = window.PK
isPK = lambda n: ((not (not n)) and (n.lang == "pk")) and (not (not PKX))
BL = lambda: window.BitLang
playing = lambda: not (not document.querySelector("#wf-stage .bl-view"))
# a BitLang program has taken over the note: nothing of it is saved
WM = lambda: window.WaterflowMore
wikiOut = lambda t: WM().wikiOut(t) if (WM() and WM().wikiOut) else t
# [[Note title]] becomes a link the engine draws
wikiIn = lambda t: WM().wikiIn(t) if (WM() and WM().wikiIn) else t
kdOf = lambda n: wikiOut(PKX.toKD(n.text or "") if isPK(n) else (n.text or ""))
# the Keydown the engine draws
keep = lambda n, kd: PKX.toPK(wikiIn(kd)) if isPK(n) else wikiIn(kd)
# what a note stores, from drawn Keydown
newLang = lambda: "kd" if ((S.kd == "classic") or (not PKX)) else "pk"
# ---------- settings ----------
DEF = {"theme": "day", "kd": "poolside", "width": 780, "bubbles": True, "sound": False, "spell": True, "outline": True, "mode": "visual"}
S = Object.assign({}, DEF)
try:
    Object.assign(S, JSON.parse(LS("waterflow2_settings") or "{}"))
except Exception as e:
    pass
def skin():
    body.dataset.kd = ("poolside" if isPK(cur) else "classic") if cur else ("classic" if (S.kd == "classic") else "poolside")
def applySettings():
    body.dataset.theme = S.theme
    skin()
    document.documentElement.style.setProperty("--doc-w", S.width + "px")
    body.classList.toggle("wf-nobubbles", not S.bubbles)
    body.classList.toggle("wf-noside", not S.outline)
    $("wf-visual").setAttribute("spellcheck", "true" if S.spell else "false")
    m = document.querySelector("meta[name=\"theme-color\"]")
    if m:
        m.content = "#0a2540" if (S.theme == "night") else ("#ff9f43" if (S.theme == "sand") else "#36cdee")
    LS("waterflow2_settings", JSON.stringify(S))
# a soft water-drop blip on gel buttons (off unless you turn sounds on)
actx = None
def blip():
    if not S.sound:
        return
    try:
        js(r"""actx = actx || new (window.AudioContext || window.webkitAudioContext)();""")
        const o = actx.createOscillator()
        const g = actx.createGain()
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
@arrow
def _cbmrt7_4(e):
    if e.target.closest and e.target.closest(".wf-gel, .wf-st, .wf-modes button"):
        blip()
document.addEventListener("click", _cbmrt7_4)
# ---------- storage: IndexedDB, with localStorage as the fallback ----------
def _cbmrt7_5():
    db = None
    @arrow
    def _cbmrt7_9():
        @arrow
        def _cbmrt7_10(res):
            try:
                const r = indexedDB.open("waterflow2", 1)
                @arrow
                def _cbmrt7_11():
                    r.result.createObjectStore("notes", {"keyPath": "id"})
                r.onupgradeneeded = _cbmrt7_11
                @arrow
                def _cbmrt7_12():
                    db = r.result
                    res(True)
                r.onsuccess = _cbmrt7_12
                r.onerror = lambda: res(False)
            except Exception as e:
                res(False)
        return new Promise(_cbmrt7_10)
    open = _cbmrt7_9
    @arrow
    def _cbmrt7_13():
        try:
            return JSON.parse(LS("waterflow2_notes_ls") or "[]")
        except Exception as e:
            return []
    lsAll = _cbmrt7_13
    ready = None
    usingLS = False
    mem = None
    js(r"""const init = () => ready || (ready = open().then((ok) => { usingLS = !ok; }));""")
    declare init
    async def _cbmrt7_14():
        await init()
        if usingLS:
            mem = lsAll()
            return mem.slice()
        @arrow
        def _cbmrt7_15(res):
            q = db.transaction("notes").objectStore("notes").getAll()
            q.onsuccess = lambda: res(q.result or [])
            q.onerror = lambda: res([])
        return new Promise(_cbmrt7_15)
    async def _cbmrt7_16(n):
        await init()
        if usingLS:
            mem = mem or lsAll()
            const i = mem.findIndex(lambda x: x.id == n.id)
            if i < 0:
                mem.push(n)
            else:
                mem[i] = n
            LS("waterflow2_notes_ls", JSON.stringify(mem))
            return
        @arrow
        def _cbmrt7_17(res):
            t = db.transaction("notes", "readwrite")
            t.objectStore("notes").put(n)
            t.oncomplete = lambda: res()
            t.onerror = lambda: res()
        return new Promise(_cbmrt7_17)
    async def _cbmrt7_18(id):
        await init()
        if usingLS:
            mem = (mem or lsAll()).filter(lambda x: x.id != id)
            LS("waterflow2_notes_ls", JSON.stringify(mem))
            return
        @arrow
        def _cbmrt7_19(res):
            t = db.transaction("notes", "readwrite")
            t.objectStore("notes").delete(id)
            t.oncomplete = lambda: res()
            t.onerror = lambda: res()
        return new Promise(_cbmrt7_19)
    return {"all": _cbmrt7_14, "put": _cbmrt7_16, "del": _cbmrt7_18}
store = _cbmrt7_5()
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
saveNbs = lambda: LS("waterflow2_nbs", JSON.stringify(nbs))
def loadScratch():
    t = ""
    try:
        t = sessionStorage.getItem("waterflow2_scratch")
    except Exception as e:
        pass
    scratch = {"id": "scratch", "scratch": True, "title": "Scratch", "text": "# Scratch\nA one-time table: everything here is wiped when you close Waterflow. Use it for quick thoughts that do not need a home!" if ((t is null) or (t == undefined)) else t, "nb": "", "tags": [], "pinned": False, "color": "", "created": Date.now(), "updated": Date.now(), "trashed": 0}
def blank(extra):
    return Object.assign({"id": uid(), "lang": newLang(), "title": "", "text": "", "nb": "", "tags": [], "pinned": False, "color": "", "created": Date.now(), "updated": Date.now(), "trashed": 0}, extra or {})
# ---------- saving ----------
dirty = new Set()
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
        const n = notes.find(lambda x: x.id == id)
        if n:
            await store.put(n)
    setSaved()
    meter()
def setSaved():
    $("wf-saved").textContent = "Saved"
    $("wf-saved").classList.remove("busy")
@arrow
def _cbmrt7_20():
    if dirty.size:
        const ids = Array.from(dirty)
        dirty.clear()
        @arrow
        def _cbmrt7_21(id):
            n = notes.find(lambda x: x.id == id)
            if n:
                store.put(n)
        ids.forEach(_cbmrt7_21)
window.addEventListener("pagehide", _cbmrt7_20)
# ---------- the Keydown highlighter (Monokai), the same one the Source mode of Writeout and Bitbook uses ----------
def _cbmrt7_22(t):
    def _cbmrt7_23(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}[c]
    return String(t).replace(regex("[&<>]", "g"), _cbmrt7_23)
escH = _cbmrt7_22
def _cbmrt7_24(cls, t):
    return ((("<span class=\"" + cls) + "\">") + escH(t)) + "</span>"
sp = _cbmrt7_24
# chip and tag marks: ++R+ ++ ;;R; !!#R# #R# ##  ~X~ =R= ^^R^ %R% &&  *sp(  @family-1@  and friends
MARKS = "\\{(?:bar|mark|tip)(?:\\s+[#\\w-]+)*(?:\\|[^{}\\n]*)?\\}|\\{/?(?:sc|dots|dim|tip)\\}|\\+\\+[A-Z]{1,2}(?:==|~~|\\^\\^|!!|%%|\\?\\?|##|\\.\\.|--|,,|\\|\\||<<|>>|\\(\\(|\\)\\)|\"\"|\\x27\\x27|\\]\\]|\\}\\}|::|//|;;|\\*\\*|__|&&|@@|[=~^!%?*#\\-/:.,;<>|_+$)}@(&\"\\x27{\\[0-9]\\]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\)|[=~^!%?*#\\-/:.,;&+$@_0-9][}:]|[=~^!%?*#\\-/:.,;&+$@_0-9]\\(|[+~!%?*:^=/\\-@;#&.,_$|<>()\\[\\]{}\"\\x271234567890])|;;[A-Z]{1,2}[;:~]|(?:~~|==|//|\\(\\()[A-Z]{1,2}[~=./(^]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}[#!]?|[!?]{2}[A-Z]{1,2}[!?]|#\\/[A-Z]{1,2}[\\/=~+^%!?#.\\-*@&$|<>_()\\[\\]{}\"1-4]|#[A-Z]{1,2}#(?:[_~=.][a-z]*)?|~[A-Z][A-Z0-9-]*~|=[A-Z]{1,2}=|\\^\\^[A-Z]{1,2}\\^|%[A-Z]{1,2}%|%\\d{1,2}%[A-Z]{1,2}%|&&|@[a-z0-9]+(?:-[1-5])?@|##|#_|#~|#=|#\\]|#-|#\\[\\[|#\\[|#>|\\+\\+|;;|\\^\\^|!!|\\?\\?|\\*>|\\+>"
INLINE = new RegExp(("(`[^`\\n]+`(?:\\{[A-Za-z0-9|-]+\\})?)|(\\$\\$[^$\\n]+\\$\\$|\\$[^$\\n]+\\$)|(\\[\\[[^\\]\\n]+\\]\\]|\\[[^\\]\\n]+\\]\\([^)\\n]+\\))|(\\*\\*[^*\\n]+\\*\\*)|(\\{\\{[^{}\\n]*\\}\\}|\\[\\^[^\\]\\n]+\\]|\\{align=[a-z]+\\})|(#[A-Z]{1,2}(?:\\.[a-z]+)?\\(|\\*sp\\(|#[%^+:;][A-Z]{1,2}[%^+:;]|!!?[#^~=+%:;\\-?/*@!&<>()\\[\\]{}|_,.\"\\x270-9]\\]?[A-Z]{1,2}#)|(" + MARKS) + ")|(\\*[^*\\s][^*\\n]*\\*)|(⟪…[^⟫\\n]*⟫)|(\\[(?:__|##)\\d+(?:\\|[^\\]\\n]*)?\\])", "g")
# (bold, italic and the (...) forms hold more Keydown inside them, so their insides are colored too)
def hlInline(t):
    out = ""
    last = 0
    let m
    re = new RegExp(INLINE.source, "g")
    # (its own copy: the insides are colored by calling this again)
    js(r"""while ((m = re.exec(t))) {
            if (m.index > last) out += escH(t.slice(last, m.index));
            let end = m.index + m[0].length;
            if (m[4]) out += '<span class="m-b">**' + hlInline(m[0].slice(2, -2)) + '**</span>';
            else if (m[8]) out += '<span class="m-i">*' + hlInline(m[0].slice(1, -1)) + '*</span>';
            else if (m[6]) {
                // a name( ... ): the closing ) is the one that matches, counting any ( ) inside
                let depth = 1, i = end;
                const paren = m[0].charAt(m[0].length - 1) === '(';
                const closer = paren ? ')' : m[0].charAt(m[0].length - 1);   // (#:G:text: and its cousins end with the same mark that opened them)
                if (paren) { while (i < t.length && depth > 0) { if (t.charAt(i) === '(') depth++; else if (t.charAt(i) === ')') depth--; i++; } }
                else {
                    depth = 1;
                    while (i < t.length) {
                        const ch = t.charAt(i);
                        if (ch === '$') { const z = t.indexOf('$', i + 1); if (z > 0) { i = z + 1; continue; } }   // (math inside can hold the mark)
                        if (ch === closer) { depth = 0; i++; break; }
                        i++;
                    }
                }
                if (depth === 0) { out += sp('m-n', m[0]) + hlInline(t.slice(end, i - 1)) + sp('m-n', closer); end = i; re.lastIndex = i; }
                else out += sp('m-n', m[0]);
            } else out += sp(m[10] ? 'm-p' : m[9] ? 'm-f' : m[1] ? 'm-s' : m[2] ? 'm-t' : m[3] ? 'm-l' : m[5] ? 'm-p' : 'm-n', m[0]);
            last = end;
            if (m[0].length === 0) re.lastIndex++;
            else if (end !== m.index + m[0].length) re.lastIndex = end;
        }""")
    return out + escH(t.slice(last))
CODE_RE = regex("(#.*$)|(\"(?:[^\"\\\\]|\\\\.)*\"|'(?:[^'\\\\]|\\\\.)*')|\\b(\\d+(?:\\.\\d+)?)\\b|\\b(fn|var|temp|if|elif|else|while|for|in|return|break|continue|and|or|not|true|false|null)\\b|\\b([A-Za-z_]\\w*)(?=\\()", "g")
def hlCode(t):
    out = ""
    last = 0
    let m
    CODE_RE.lastIndex = 0
    js(r"""while ((m = CODE_RE.exec(t))) {
            if (m.index > last) out += escH(t.slice(last, m.index));
            out += sp(m[1] ? 'm-c' : m[2] ? 'm-s' : m[3] ? 'm-n' : m[4] ? 'm-k' : 'm-h', m[0]);
            last = m.index + m[0].length;
        }""")
    return out + escH(t.slice(last))
PH = regex("⟪…[^⟫\\n]*⟫", "")
def hlLines(text):
    fence = False
    def _cbmrt7_25(line):
        let m
        if regex("^\\s*⟪…[^⟫\\n]*⟫\\s*$", "").test(line):
            return sp("m-f", line)
        js(r"""if (!fence && (m = /^(@@[a-z]+)(=?)("[^"]*")?(```)\s*$/.exec(line.trim()))) { fence = true; return sp('m-k', m[1]) + escH(m[2]) + (m[3] ? sp('m-s', m[3]) : '') + sp('m-p', m[4]); }""")
        js(r"""if ((m = /^(\s*```)([A-Za-z0-9_+#.-]*)(\{[^}]*\})?\s*$/.exec(line)) && !fence && (m[2] || m[3])) { fence = true; return sp('m-p', m[1]) + (m[2] ? sp('m-k', m[2]) : '') + (m[3] ? sp('m-s', m[3]) : ''); }""")
        if regex("^\\s*```", "").test(line):
            fence = not fence
            return sp("m-p", line)
        if fence:
            return hlCode(line)
        js(r"""if ((m = /^(\|+)(.*)$/.exec(line)) && !/^\|.*\|(\{[a-z]+\})?\s*$/.test(line)) return sp('m-d', m[1]) + highlight(m[2]);""")
        if regex("^\\s*([-*_=])\\1{2,}\\s*$", "").test(line):
            return sp("m-d", line)
        js(r"""if ((m = /^(\s*)(#{1,6}|#=)(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-h', m[2] + m[3]) + '<span class="m-h">' + hlInline(m[4]) + '</span>';""")
        js(r"""if ((m = /^(\s*)(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + hlInline(m[4]);""")
        js(r"""if ((m = /^(\s*)([*+\-.~=])(\s+)(.*)$/.exec(line))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + hlInline(m[4]);""")
        js(r"""if ((m = /^(::[a-z]+)(\{[^}]*\})?(.*)$/.exec(line))) return sp('m-k', m[1]) + (m[2] ? sp('m-p', m[2]) : '') + hlInline(m[3]);""")
        js(r"""if ((m = /^(@@[a-z]+)(=")(.*)(")\s*$/.exec(line))) return sp('m-k', m[1]) + escH(m[2]) + sp('m-s', m[3]) + escH(m[4]);""")
        if regex("^\\|.*\\|(\\{[a-z]+\\})?\\s*$", "").test(line):
            def _cbmrt7_26(c, i, a):
                return hlInline(c)
            return line.split("|").map(_cbmrt7_26).join(sp("m-k", "|"))
        return hlInline(line)
    return String(text).split("\n").map(_cbmrt7_25)
def highlight(text):
    return hlLines(text).join("\n")
# ---------- Poolside Keydown in the Source box ----------
PK_IN = new RegExp((("<(" + window.PK.NAMES.join("|")) + ((("|(?:" + Array.from(window.PK.PSL_SET).join("|")) + ")-[1-5]") if (window.PK.PSL_SET and window.PK.PSL_SET.size) else "")) + ")\\s([^<>\\n]+)>", "g") if window.PK else regex("$^", "g")
# Poolside chips are set aside as markers, the rest is colored as Keydown, then the chips are colored and put back
def withHold(t, color):
    hold = []
    s = t
    let prev
    do:
        prev = s
        @arrow
        def _cbmrt7_27(all, name, body):
            hold.push([name, body])
            return ("" + (hold.length - 1)) + ""
        s = s.replace(PK_IN, _cbmrt7_27)
    while s != prev
    fill = lambda str: str.replace(regex("\\uE100(\\d+)\\uE101", "g"), lambda m, i: (sp("m-p", ("<" + hold[i][0]) + " ") + fill(hlInline(hold[i][1]))) + sp("m-p", ">"))
    return fill(color(s))
def highlightPK(text):
    fence = False
    @arrow
    def _cbmrt7_28(l):
        let m
        if regex("^\\s*```", "").test(l):
            fence = not fence
            return hlLines(l)[0]
        if fence:
            return hlCode(l)
        js(r"""if ((m = /^(\s*)(\/{1,4})(\s+)(.*)$/.exec(l))) return escH(m[1]) + sp('m-h', m[2] + m[3]) + '<span class="m-h">' + withHold(m[4], hlInline) + '</span>';""")
        js(r"""if ((m = /^(\s*)(<[<>:!?%*+\-=~$#^@&])(\s)(.*)$/.exec(l))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + withHold(m[4], hlInline);""")
        js(r"""if ((m = /^(\s*)(\([+.~=*]?\))(\s)(.*)$/.exec(l))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + withHold(m[4], hlInline);""")
        js(r"""if ((m = /^(\s*)(\/~)(\s+)(.*)$/.exec(l))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + sp('m-p', m[4]);""")
        js(r"""if ((m = /^(\s*)(\(_)(\s+)(.*?)(\s+)(_\))\s*$/.exec(l))) return escH(m[1]) + sp('m-k', m[2]) + escH(m[3]) + sp('m-p', m[4]) + escH(m[5]) + sp('m-k', m[6]);""")
        return withHold(l, lambda x: hlLines(x)[0])
    return String(text).split("\n").map(_cbmrt7_28).join("\n")
# typing in Visual: a line written with Poolside marks becomes Keydown the moment Enter or Space is pressed, so the editor formats it
def pkLive(onlyIfChanged):
    if (not isPK(cur)) or (mode != "visual"):
        return False
    sel = window.getSelection()
    if (not sel.rangeCount) or (not sel.isCollapsed):
        return False
    root = $("wf-visual")
    b = sel.anchorNode
    while b and (b.parentNode != root):
        b = b.parentNode
    if ((not b) or (b.nodeType != 1)) or regex("^(H[1-6]|UL|OL|TABLE|PRE|BLOCKQUOTE)$", "").test(b.tagName):
        return False
    if b.children.length and Array.from(b.children).some(lambda c: c.tagName != "BR"):
        # a line that already holds a chip or a bold word: only the plain text just typed after it is translated
        const n = sel.anchorNode
        if (((not n) or (n.nodeType != 3)) or (n.parentNode != b)) or (sel.anchorOffset != n.nodeValue.length):
            return False
        const t = n.nodeValue.replace(regex("\\u00a0", "g"), " ")
        const k = PKX.toKD("x" + t).slice(1)
        if k == t:
            return False
        n.nodeValue = k.replace(regex(" $", ""), " ")
        const r2 = document.createRange()
        r2.setStart(n, n.nodeValue.length)
        r2.collapse(True)
        sel.removeAllRanges()
        sel.addRange(r2)
        return True
    txt = b.textContent.replace(regex("\\u00a0", "g"), " ")
    kd = PKX.toKD(txt)
    if kd == txt:
        return False
    b.textContent = kd.replace(regex(" $", ""), " ")
    # (a plain space at the end would collapse, and the next letter would stick to the mark)
    r = document.createRange()
    r.selectNodeContents(b)
    r.collapse(False)
    sel.removeAllRanges()
    sel.addRange(r)
    return True
# ---------- text helpers ----------
plain = lambda t: String(t or "").replace(regex("^\\s*(\\/{1,4}|<[<>:!?%*+\\-=~$#^@&]|\\([+.~=*]?\\)|\\/~)\\s", "gm"), " ").replace(regex("<[a-z]+\\s", "g"), " ").replace(regex("^::[a-z]+.*$", "gm"), " ").replace(regex("```[^\\n]*", "g"), " ").replace(regex("[#*~=`>|_^%&+;!@$\\[\\]{}\\\\]", "g"), " ").replace(regex("\\s+", "g"), " ").trim()
titleOf = lambda n: ((n.title or "").trim() or plain(n.text).slice(0, 48)) or "Untitled note"
@arrow
def _cbmrt7_29(t):
    p = plain(t)
    return p.split(" ").length if p else 0
words = _cbmrt7_29
@arrow
def _cbmrt7_30(n):
    lines = String(n.text or "").replace(regex("@@program[^\\n]*```[\\s\\S]*?```", "g"), "").split("\n").filter(lambda l: l.trim() and (not regex("^\\s*(#{1,6}|\\/{1,4})\\s", "").test(l)))
    return plain(lines.join(" ")).slice(0, 170)
preview = _cbmrt7_30
@arrow
def _cbmrt7_31(id):
    b = nbs.find(lambda x: x.id == id)
    return b.name if b else ""
nbName = _cbmrt7_31
# ---------- the rail ----------
live = lambda: notes.filter(lambda n: not n.trashed)
def inStream(n):
    if stream.kind == "trash":
        return not (not n.trashed)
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
        return not (not ((WM() and WM().inBinder) and WM().inBinder(n, stream.id)))
    if stream.kind == "today":
        return (ymd(new Date(n.created)) == ymd(new Date())) or (ymd(new Date(n.updated)) == ymd(new Date()))
    return True
def streamRow(kind, label, icon, count, extra):
    on = (stream.kind == kind) and ((not extra) or (stream.id == extra.id))
    return ((((((((((((("<button type=\"button\" class=\"wf-st" + (" on" if on else "")) + "\" data-kind=\"") + kind) + "\"") + (((" data-id=\"" + esc(extra.id)) + "\"") if extra else "")) + ">") + ((("<i class=\"wf-dot\" style=\"background:" + extra.color) + "\"></i>") if (extra and extra.color) else icon)) + "<span>") + esc(label)) + "</span><em>") + ("" if (count == None) else count)) + "</em>") + ((((("<i class=\"wf-st-more\" role=\"button\" tabindex=\"0\" data-id=\"" + esc(extra.id)) + "\" title=\"Notebook options: rename, color or delete\">") + ICON.more) + "</i>") if (kind == "nb") else "")) + "</button>"
def renderRail():
    l = live()
    $("wf-streams").innerHTML = (((streamRow("all", "All notes", ICON.all, l.length) + streamRow("pinned", "Pinned", ICON.star, l.filter(lambda n: n.pinned).length)) + streamRow("today", "Today", ICON.day, l.filter(lambda n: inStreamToday(n)).length)) + streamRow("scratch", "Scratch", ICON.scratch, "")) + streamRow("trash", "Trash", ICON.trash, notes.filter(lambda n: n.trashed).length or "")
    $("wf-nbs").innerHTML = nbs.map(lambda b: streamRow("nb", b.name, ICON.book, l.filter(lambda n: n.nb == b.id).length, {"id": b.id, "color": b.color})).join("") or "<p class=\"wf-none\" style=\"padding:4px 8px;text-align:left;font-size:12px\">Notebooks group your notes. Press + to make one!</p>"
    tc = {}
    @arrow
    def _cbmrt7_33(n):
        @arrow
        def _cbmrt7_34(t):
            tc[t] = (tc[t] or 0) + 1
        return (n.tags or []).forEach(_cbmrt7_34)
    l.forEach(_cbmrt7_33)
    tags = Object.keys(tc).sort(lambda a, b: (tc[b] - tc[a]) or a.localeCompare(b)).slice(0, 30)
    $("wf-tagcloud").innerHTML = tags.map(lambda t: ((((("<button type=\"button\" class=\"wf-tag" + (" on" if ((stream.kind == "tag") and (stream.name == t)) else "")) + "\" data-tag=\"") + esc(t)) + "\">#") + esc(t)) + "</button>").join("") or "<span class=\"wf-none\" style=\"padding:0 6px;font-size:12px\">Tags you add show up here!</span>"
    try:
        if WM() and WM().rail:
            WM().rail()
    except Exception as e:
        pass
inStreamToday = lambda n: ymd(new Date(n.updated)) == ymd(new Date())
@arrow
def _cbmrt7_35(e):
    mo = e.target.closest(".wf-st-more")
    if mo:
        e.stopPropagation()
        notebookDialog(mo.dataset.id)
        return
    st = e.target.closest(".wf-st")
    tg = e.target.closest(".wf-tag")
    if st:
        stream = {"kind": "nb", "id": st.dataset.id} if (st.dataset.kind == "nb") else {"kind": st.dataset.kind}
        body.dataset.rail = ""
        if stream.kind == "scratch":
            openNote(scratch)
        renderAll()
    if tg:
        stream = {"kind": "tag", "name": tg.dataset.tag}
        body.dataset.rail = ""
        renderAll()
$("wf-rail").addEventListener("click", _cbmrt7_35)
@arrow
def _cbmrt7_36(e):
    st = e.target.closest(".wf-st[data-kind=\"nb\"]")
    if st:
        e.preventDefault()
        notebookDialog(st.dataset.id)
$("wf-rail").addEventListener("contextmenu", _cbmrt7_36)
@arrow
def _cbmrt7_37(e):
    mo = e.target.closest and e.target.closest(".wf-st-more")
    if mo and ((e.key == "Enter") or (e.key == " ")):
        e.preventDefault()
        e.stopPropagation()
        notebookDialog(mo.dataset.id)
$("wf-rail").addEventListener("keydown", _cbmrt7_37)
# ---------- the list ----------
def listTitle():
    if stream.kind == "nb":
        return nbName(stream.id) or "Notebook"
    if stream.kind == "tag":
        return "#" + stream.name
    if stream.kind == "binder":
        return ((WM() and WM().binderName) and WM().binderName(stream.id)) or "Binder"
    return {"all": "All notes", "pinned": "Pinned", "today": "Today", "trash": "Trash", "scratch": "Scratch"}[stream.kind]
def renderList():
    $("wf-listtitle").textContent = listTitle()
    $("wf-nbopts").hidden = (stream.kind != "nb") and (stream.kind != "binder")
    q = $("wf-q").value.trim().toLowerCase()
    arr = [scratch] if (stream.kind == "scratch") else notes.filter(inStream)
    if q:
        arr = arr.filter(lambda n: ((((n.title + " ") + n.text) + " ") + (n.tags or []).join(" ")).toLowerCase().includes(q))
    by = $("wf-sort").value
    arr.sort(lambda a, b: (b.pinned - a.pinned) or (titleOf(a).localeCompare(titleOf(b)) if (by == "title") else ((b.created - a.created) if (by == "created") else ((words(b.text) - words(a.text)) if (by == "words") else (String(a.color or "~").localeCompare(String(b.color or "~")) if (by == "color") else ((a.updated - b.updated) if (by == "old") else (b.updated - a.updated)))))))
    $("wf-listcount").textContent = arr.length + (" note" if (arr.length == 1) else " notes")
    $("wf-cards").innerHTML = arr.map(lambda n: ((((((((((((((("<button type=\"button\" class=\"wf-cardn" + (" on" if (cur and (cur.id == n.id)) else "")) + "\" data-id=\"") + esc(n.id)) + "\" role=\"listitem\" style=\"--c:") + ((n.color or (n.nb and (nbs.find(lambda b: b.id == n.nb) or {}).color)) or "transparent")) + "\"><b><span>") + esc(titleOf(n))) + "</span>") + (ICON.pin if n.pinned else "")) + "</b><p>") + esc(preview(n) or "Empty note")) + "</p><small>") + esc(when(n.updated))) + ((("<i>" + esc(nbName(n.nb))) + "</i>") if n.nb else "")) + (n.tags or []).slice(0, 2).map(lambda t: ("<i>#" + esc(t)) + "</i>").join("")) + "</small></button>").join("") or (("<div class=\"wf-none\">" + ("Nothing matches that search!" if q else ("The trash is empty!" if (stream.kind == "trash") else "No notes here yet. Press New note!"))) + "</div>")
@arrow
def _cbmrt7_38(e):
    c = e.target.closest(".wf-cardn")
    if c:
        const n = scratch if (c.dataset.id == "scratch") else notes.find(lambda x: x.id == c.dataset.id)
        if n:
            openNote(n)
$("wf-cards").addEventListener("click", _cbmrt7_38)
@arrow
def _cbmrt7_39():
    if stream.kind == "nb":
        notebookDialog(stream.id)
    elif ((stream.kind == "binder") and WM()) and WM().binderDialog:
        WM().binderDialog(stream.id)
$("wf-nbopts").addEventListener("click", _cbmrt7_39)
$("wf-q").addEventListener("input", renderList)
$("wf-sort").addEventListener("change", renderList)
@arrow
def _cbmrt7_40():
    renderRail()
    renderList()
renderAll = _cbmrt7_40
# ---------- the note ----------
def showMode(m):
    mode = m
    S.mode = m
    LS("waterflow2_settings", JSON.stringify(S))
    document.querySelectorAll(".wf-modes button").forEach(lambda b: b.setAttribute("aria-selected", "true" if (b.dataset.mode == m) else "false"))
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
        const v = $("wf-view")
        v.innerHTML = KD.render(kdOf(cur))
        try:
            KD.upgrade(v)
        except Exception as e:
            pass
    else:
        $("wf-source").value = cur.text
        paintSource()
    s = $("wf-stage")
    @arrow
    def _cbmrt7_41(p):
        p.scrollTop = 0
    s.querySelectorAll(".wf-pane").forEach(_cbmrt7_41)
def readMode():
    # the text as the visible editor has it
    if not cur:
        return
    if playing():
        return
    if (mode == "visual") and ed:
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
document.querySelectorAll(".wf-modes button").forEach(lambda b: b.addEventListener("click", lambda: switchMode(b.dataset.mode)))
def paintSource():
    t = $("wf-source").value
    $("wf-hl").innerHTML = (highlightPK(t) if isPK(cur) else highlight(t)) + "\n"
@arrow
def _cbmrt7_42():
    cur.text = $("wf-source").value
    paintSource()
    afterTextChange(True)
$("wf-source").addEventListener("input", _cbmrt7_42)
@arrow
def _cbmrt7_43(e):
    $("wf-hl").scrollTop = e.target.scrollTop
    $("wf-hl").scrollLeft = e.target.scrollLeft
$("wf-source").addEventListener("scroll", _cbmrt7_43)
@arrow
def _cbmrt7_44(e):
    if e.key == "Tab":
        e.preventDefault()
        const t = e.target
        const a = t.selectionStart
        t.setRangeText("    ", a, t.selectionEnd, "end")
        t.dispatchEvent(new Event("input"))
$("wf-source").addEventListener("keydown", _cbmrt7_44)
def afterTextChange(save):
    if not cur:
        return
    if save:
        touch(cur)
    $("wf-stats").textContent = ((words(cur.text).toLocaleString() + " words, ") + Math.max(1, Math.round(words(cur.text) / 220))) + " min read"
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
    @arrow
    def _cbmrt7_45(l):
        m = (regex("^(\\/{1,4})\\s+(.+)$", "") if isPK(cur) else regex("^(#{1,6})\\s+(.+)$", "")).exec(l)
        if m:
            hs.push([m[1].length, plain(m[2]) or m[2], hs.length])
    String(cur.text or "").split("\n").forEach(_cbmrt7_45)
    $("wf-outline").innerHTML = hs.map(lambda h: ((((("<button type=\"button\" class=\"l" + h[0]) + "\" data-i=\"") + h[2]) + "\">") + esc(h[1])) + "</button>").join("") if hs.length else "<p>Headings (start a line with #) show up here!</p>"
@arrow
def _cbmrt7_46(e):
    b = e.target.closest("button")
    if not b:
        return
    i = Number(b.dataset.i)
    if mode == "source":
        const ta = $("wf-source")
        let pos = 0
        let k = -1
        const lines = ta.value.split("\n")
        cfor let j = 0; j < lines.length; j += 1:
            if (regex("^\\/{1,4}\\s+", "") if isPK(cur) else regex("^#{1,6}\\s+", "")).test(lines[j]):
                k += 1
                if k == i:
                    break
            pos += lines[j].length + 1
        ta.focus()
        ta.setSelectionRange(pos, pos)
        const ratio = pos / Math.max(1, ta.value.length)
        ta.scrollTop = Math.max(0, (ratio * ta.scrollHeight) - 80)
        $("wf-hl").scrollTop = ta.scrollTop
    else:
        const root = $("wf-view") if (mode == "view") else $("wf-visual")
        const h = Array.from(root.querySelectorAll("h1,h2,h3,h4"))[i]
        if h:
            h.scrollIntoView({"behavior": "smooth", "block": "start"})
$("wf-outline").addEventListener("click", _cbmrt7_46)
def info():
    if not cur:
        return
    $("wf-info").innerHTML = (((((((("<dt>Created</dt><dd>" + esc(new Date(cur.created).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}))) + "</dd><dt>Edited</dt><dd>") + esc(new Date(cur.updated).toLocaleString([], {"dateStyle": "medium", "timeStyle": "short"}))) + "</dd><dt>Words</dt><dd>") + words(cur.text).toLocaleString()) + "</dd><dt>Characters</dt><dd>") + String(cur.text or "").length.toLocaleString()) + "</dd>") + ((("<dt>Notebook</dt><dd>" + esc(nbName(cur.nb))) + "</dd>") if cur.nb else "")
    $("wf-when").textContent = "Edited " + when(cur.updated)
def renderMeta():
    $("wf-title").value = cur.title or ""
    $("wf-title").readOnly = not (not cur.scratch)
    $("wf-pin").classList.toggle("on", not (not cur.pinned))
    $("wf-nbselect").innerHTML = "<option value=\"\">No notebook</option>" + nbs.map(lambda b: ((((("<option value=\"" + esc(b.id)) + "\"") + (" selected" if (cur.nb == b.id) else "")) + ">") + esc(b.name)) + "</option>").join("")
    $("wf-chips").innerHTML = (cur.tags or []).map(lambda t: ((((("<span class=\"wf-chip\">#" + esc(t)) + "<button type=\"button\" data-rm=\"") + esc(t)) + "\" aria-label=\"Remove tag ") + esc(t)) + "\">×</button></span>").join("")
    $("wf-colors").innerHTML = COLORS.map(lambda c: ((((((("<button type=\"button\" data-c=\"" + c) + "\" class=\"") + ("on" if ((cur.color or "") == c) else "")) + "\" style=\"background:") + (c or "linear-gradient(135deg,#fff 45%,#e5484d 46%,#e5484d 54%,#fff 55%)")) + "\" aria-label=\"Color ") + (c or "none")) + "\"></button>").join("")
    $("wf-nbselect").disabled = not (not cur.scratch)
    $("wf-taginput").disabled = not (not cur.scratch)
def openNote(n):
    if cur and (cur != n):
        readMode()
        if ((not cur.scratch) and (dirty.has(cur.id) == False)) and False:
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
        history.replaceState(None, "", location.pathname if n.scratch else ("#n=" + n.id))
    except Exception as e:
        pass
    renderList()
    if ((not n.text) and (not n.title)) and (not n.scratch):
        setTimeout(lambda: $("wf-title").focus(), 50)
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
@arrow
def _cbmrt7_47():
    readMode()
    if cur:
        touch(cur)
    closeNote()
    renderAll()
$("wf-back").addEventListener("click", _cbmrt7_47)
@arrow
def _cbmrt7_48():
    cur.title = $("wf-title").value
    touch(cur)
    clearTimeout(openNote.t)
    openNote.t = setTimeout(renderList, 500)
$("wf-title").addEventListener("input", _cbmrt7_48)
@arrow
def _cbmrt7_49(e):
    if e.key == "Enter":
        e.preventDefault()
        if mode == "source":
            $("wf-source").focus()
        elif mode == "visual":
            $("wf-visual").focus()
$("wf-title").addEventListener("keydown", _cbmrt7_49)
@arrow
def _cbmrt7_50():
    if cur.scratch:
        return
    cur.pinned = not cur.pinned
    touch(cur)
    $("wf-pin").classList.toggle("on", cur.pinned)
    renderAll()
$("wf-pin").addEventListener("click", _cbmrt7_50)
@arrow
def _cbmrt7_51():
    cur.nb = $("wf-nbselect").value
    touch(cur)
    info()
    renderAll()
$("wf-nbselect").addEventListener("change", _cbmrt7_51)
@arrow
def _cbmrt7_52(e):
    b = e.target.closest("button")
    if not b:
        return
    cur.color = b.dataset.c
    touch(cur)
    renderMeta()
    renderList()
$("wf-colors").addEventListener("click", _cbmrt7_52)
@arrow
def _cbmrt7_53(e):
    b = e.target.closest("[data-rm]")
    if not b:
        return
    cur.tags = cur.tags.filter(lambda t: t != b.dataset.rm)
    touch(cur)
    renderMeta()
    renderRail()
    renderList()
$("wf-chips").addEventListener("click", _cbmrt7_53)
@arrow
def _cbmrt7_54(e):
    if (e.key != "Enter") and (e.key != ","):
        return
    e.preventDefault()
    t = e.target.value.trim().replace(regex("^#+", ""), "").replace(regex("[\\s,#]+", "g"), "-").toLowerCase().slice(0, 30)
    if t and (not (cur.tags or []).includes(t)):
        cur.tags = (cur.tags or []).concat(t)
        touch(cur)
        renderMeta()
        renderRail()
        renderList()
    e.target.value = ""
$("wf-taginput").addEventListener("keydown", _cbmrt7_54)
# ---------- creating, daily notes, notebooks, trash ----------
def newNote(extra, open):
    n = blank(Object.assign({"nb": stream.id if (stream.kind == "nb") else ""}, extra or {}))
    notes.push(n)
    touch(n)
    renderAll()
    if open != False:
        if (stream.kind == "scratch") or (stream.kind == "trash"):
            stream = {"kind": "all"}
            renderAll()
        mode = "visual" if (mode == "view") else mode
        openNote(n)
    return n
def today():
    key = ymd(new Date())
    n = notes.find(lambda x: (not x.trashed) and (x.title == key))
    if not n:
        let jb = nbs.find(lambda b: b.name == "Journal")
        if not jb:
            jb = {"id": uid(), "name": "Journal", "color": COLORS[6]}
            nbs.push(jb)
            saveNbs()
        n = blank({"title": key, "nb": jb.id, "tags": ["journal"], "text": (("/ " if (newLang() == "pk") else "# ") + new Date().toLocaleDateString([], {"weekday": "long", "month": "long", "day": "numeric"})) + "\n"})
        notes.push(n)
        touch(n)
    stream = {"kind": "today"}
    renderAll()
    openNote(n)
# a notebook's name, color and removal
def notebookDialog(id):
    nb = nbs.find(lambda b: b.id == id)
    if not nb:
        return
    count = notes.filter(lambda n: (n.nb == id) and (not n.trashed)).length
    @arrow
    def _cbmrt7_55(b):
        name = b.querySelector("#nb-name")
        @arrow
        def _cbmrt7_56():
            v = name.value.trim().slice(0, 40)
            if v and (v != nb.name):
                nb.name = v
                saveNbs()
                renderAll()
                if cur:
                    renderMeta()
        save = _cbmrt7_56
        name.addEventListener("change", save)
        @arrow
        def _cbmrt7_57(e):
            if e.key == "Enter":
                save()
                closeDialog()
        name.addEventListener("keydown", _cbmrt7_57)
        @arrow
        def _cbmrt7_58(e):
            c = e.target.closest("button")
            if not c:
                return
            nb.color = c.dataset.c
            saveNbs()
            b.querySelectorAll("#nb-colors button").forEach(lambda x: x.classList.toggle("on", x == c))
            renderAll()
        b.querySelector("#nb-colors").addEventListener("click", _cbmrt7_58)
        b.querySelector("#nb-kw").addEventListener("click", lambda: exportNotebook(id))
        @arrow
        def _cbmrt7_59():
            if not confirm((("Delete the notebook \"" + nb.name) + "\"?") + (" Its notes will stay in All notes." if count else "")):
                return
            @arrow
            def _cbmrt7_60(n):
                if n.nb == id:
                    n.nb = ""
                    touch(n)
            notes.forEach(_cbmrt7_60)
            nbs = nbs.filter(lambda x: x.id != id)
            saveNbs()
            if (stream.kind == "nb") and (stream.id == id):
                stream = {"kind": "all"}
            closeDialog()
            if cur:
                renderMeta()
            renderAll()
            toast("Notebook deleted!")
        b.querySelector("#nb-del").addEventListener("click", _cbmrt7_59)
        setTimeout(lambda: name.focus(), 30)
    dialog("Notebook", ((((((((((("<div class=\"wf-row\"><span>Name</span><input type=\"text\" id=\"nb-name\" maxlength=\"40\" value=\"" + esc(nb.name)) + "\"></div>") + "<div class=\"wf-row\"><span>Color<small>The color on its notes in the list</small></span><span class=\"wf-colors wf-nbcolors\" id=\"nb-colors\">") + COLORS.map(lambda c: ((((((("<button type=\"button\" data-c=\"" + c) + "\" class=\"") + ("on" if ((nb.color or "") == c) else "")) + "\" style=\"background:") + (c or "linear-gradient(135deg,#fff 45%,#ff8a1b 46%,#ff8a1b 54%,#fff 55%)")) + "\" aria-label=\"Color ") + (c or "none")) + "\"></button>").join("")) + "</span></div>") + "<div class=\"wf-row\"><span>Save this notebook<small>A .kw file with its ") + count) + (" note" if (count == 1) else " notes")) + ", which Waterflow can open again</small></span><button type=\"button\" class=\"wf-btn\" id=\"nb-kw\">Export .kw</button></div>") + "<div class=\"wf-row\"><span>Delete this notebook<small>") + (((("Its " + count) + (" note stays" if (count == 1) else " notes stay")) + " in All notes, just without a notebook.") if count else "It has no notes in it.")) + "</small></span><button type=\"button\" class=\"wf-btn danger\" id=\"nb-del\">Delete notebook</button></div>", _cbmrt7_55)
def addNotebook():
    name = (prompt("Name the new notebook") or "").trim()
    if not name:
        return
    b = {"id": uid(), "name": name.slice(0, 40), "color": COLORS[1 + (nbs.length % (COLORS.length - 1))]}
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
    notes = notes.filter(lambda x: x != n)
    await store.del(n.id)
    if cur == n:
        closeNote()
    renderAll()
    meter()
$("wf-new").addEventListener("click", lambda: newNote())
$("wf-empty-new").addEventListener("click", lambda: newNote())
$("wf-addnb").addEventListener("click", addNotebook)
@arrow
def _cbmrt7_61():
    body.dataset.rail = "" if (body.dataset.rail == "open") else "open"
$("wf-railopen").addEventListener("click", _cbmrt7_61)
@arrow
def _cbmrt7_62(e):
    if ((body.dataset.rail == "open") and (not e.target.closest("#wf-rail"))) and (not e.target.closest("#wf-railopen")):
        body.dataset.rail = ""
document.addEventListener("click", _cbmrt7_62)
# ---------- inserting (the toolbar) ----------
TOOLS_KD = [["B", "Bold", "wf-b", lambda s: ("**" + (s or "bold")) + "**"], ["I", "Italic", "wf-i", lambda s: ("*" + (s or "italic")) + "*"], ["Code", "Inline code", "", lambda s: ("`" + (s or "code")) + "`"], ["Highlight", "Highlight with a color chip", "", lambda s: ("#Y#" + (s or "highlight")) + "#"], ["Blank", "A blank to fill in", "", lambda: "[__8|answer]"], ["Divider", "A divider line", "", None, "::divider{aqua|Section|blue}"], ["Heading", "A heading", "", None, "# Heading"], ["List", "A bulleted list", "", None, "- First\n- Second\n- Third"], ["Quote", "A quote", "", None, "> A thought worth keeping"], ["Code block", "A styled code block", "", None, "```js{terminal|Code}\nconsole.log(\"flow!\");\n```"], ["Table", "A table", "", None, "| Name | Note |\n| --- | --- |\n| One | First |"], ["Math", "An equation", "", None, "$$e^{i\\pi} + 1 = 0$$"], ["Practice box", "Room to write", "", None, "::blank{box|3|Write here}"]]
# the same tools in Poolside Keydown's own marks (in Visual they are turned into Keydown as they go in)
TOOLS_PK = [["B", "Bold", "wf-b", lambda s: ("<b " + (s or "bold")) + ">"], ["I", "Italic", "wf-i", lambda s: ("<i " + (s or "italic")) + ">"], ["Ring", "An orange ring chip", "", lambda s: ("<ring " + (s or "ring")) + ">"], ["Buoy", "An orange bubble chip", "", lambda s: ("<buoy " + (s or "buoy")) + ">"], ["Foam", "A cyan bubble chip", "", lambda s: ("<foam " + (s or "foam")) + ">"], ["Deep", "A blue bubble chip", "", lambda s: ("<deep " + (s or "deep")) + ">"], ["Tile", "A blue toast chip", "", lambda s: ("<tile " + (s or "tile")) + ">"], ["Drop", "A water drop", "", lambda s: ("<drop " + (s or "drop")) + ">"], ["Halo", "A halo mark", "", lambda s: ("<halo " + (s or "halo")) + ">"], ["Blank", "A blank to fill in", "", lambda: "<blank 8|answer>"], ["Divider", "A divider line", "", None, "/~ rope | Section | blue"], ["Heading", "A heading", "", None, "/ Heading"], ["List", "A ring list", "", None, "() First\n() Second\n() Third"], ["Quote", "A quiet quote", "", None, "<< A thought worth keeping"], ["Callout", "A callout", "", None, "<! Heads up"], ["Code block", "A styled code block", "", None, "```js{terminal|Code}\nconsole.log(\"flow!\");\n```"], ["Table", "A table", "", None, "[= Name | Note =]\n[ One | First ]\n[ Two | Second ]"], ["Cover", "A pool cover over a secret", "", lambda s: ("<cover " + (s or "secret")) + ">"], ["Link", "A link", "", lambda s: ("<link https://example.com " + (s or "link")) + ">"], ["Math", "An equation", "", None, "$$e^{i\\pi} + 1 = 0$$"], ["Practice box", "Room to write", "", None, "(_ box|3|Write here _)"]]
TOOLS = TOOLS_PK
def buildTools():
    TOOLS = TOOLS_PK if isPK(cur) else TOOLS_KD
    $("wf-tools").innerHTML = (TOOLS.map(lambda t, i: ((((((("<button type=\"button\" class=\"" + t[2]) + "\" data-t=\"") + i) + "\" title=\"") + esc(t[1])) + "\">") + esc(t[0])) + "</button>").join("") + ("<button type=\"button\" data-t=\"chips\" title=\"Every Poolside chip\">Chips</button><button type=\"button\" data-t=\"notes\" title=\"Quotes, callouts and notes\">Notes</button><button type=\"button\" data-t=\"dividers\" title=\"All the lane dividers\">Dividers</button><button type=\"button\" data-t=\"codes\" title=\"Code block styles\">Code</button>" if isPK(cur) else "")) + "<button type=\"button\" data-t=\"psl\" title=\"Poolside Style Lookup: search 4,500 Poolside styles\">Styles</button><button type=\"button\" data-t=\"skills\" title=\"Dice, timers, flashcards and more\">Skills</button>"
def insertText(snippet, wrapFn):
    if not cur:
        return
    if mode == "source":
        const ta = $("wf-source")
        const a = ta.selectionStart
        const b = ta.selectionEnd
        const sel = ta.value.slice(a, b)
        const text = wrapFn(sel) if wrapFn else snippet
        const pre = "\n" if (((not wrapFn) and (a > 0)) and (ta.value[a - 1] != "\n")) else ""
        ta.focus()
        ta.setRangeText(pre + text, a, b, "end")
        ta.dispatchEvent(new Event("input"))
        return
    # Visual: a word-sized mark is typed at the caret and formatted at once; whole blocks are added at the end of the note
    if wrapFn:
        const sel = String((window.getSelection and window.getSelection()) or "")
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
        ed.setText(((ed.getText().replace(regex("\\s+$", ""), "") + "\n\n") + (PKX.toKD(snippet) if isPK(cur) else snippet)) + "\n")
        cur.text = keep(cur, ed.getText())
        touch(cur)
        afterTextChange(False)
        const v = $("wf-visual")
        v.scrollTop = v.scrollHeight
@arrow
def _cbmrt7_63(e):
    if e.target.closest("button"):
        e.preventDefault()
$("wf-tools").addEventListener("mousedown", _cbmrt7_63)
@arrow
def _cbmrt7_64(e):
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
$("wf-tools").addEventListener("click", _cbmrt7_64)
# Poolside Style Lookup: any of the 8,550 Poolside styles, put on the selected words (or a sample word)
def pslOpen():
    if not window.PSL:
        toast("Poolside Style Lookup did not load!")
        return
    @arrow
    def _cbmrt7_65(st):
        pk = cur and isPK(cur)
        insertText(None, lambda sel: (((("<" + st.id) + " ") + (sel or "Text")) + ">") if pk else (((("@" + st.id) + "@") + (sel or "Text")) + "@"))
    window.PSL.open({"verb": "put it on your words", "insert": _cbmrt7_65})
# every Poolside chip, to put on the selected words (or on a sample word)
def chipsMenu(btn):
    names = PKX.NAMES.filter(lambda n: (((n != "blank") and (n != "box")) and (n != "b")) and (n != "i"))
    menu(btn, names.map(lambda n: [n, lambda: insertText(None, lambda sel: ((("<" + n) + " ") + (sel or n)) + ">")]))
def notesMenu(btn):
    menu(btn, PKX.NOTES.map(lambda n: [(n[0] + "   ") + n[1], lambda: insertText(n[1] + " A thought worth keeping")]))
def dividersMenu(btn):
    menu(btn, Object.keys(PKX.DIVIDERS).map(lambda d: [d, lambda: insertText(("/~ " + d) + " | Section | blue")]))
def codesMenu(btn):
    menu(btn, Object.keys(PKX.FENCES).map(lambda f: [f, lambda: insertText(("```js{" + f) + "|Code}\nconsole.log(\"flow!\");\n```")]))
def skillsMenu(btn):
    if mode != "visual":
        toast("Skills live in Visual mode: switch to Visual to add one!")
        return
    list = KD.skills or []
    @arrow
    def _cbmrt7_67(s):
        @arrow
        def _cbmrt7_68():
            try:
                ed.insertSkill(s.name)
                cur.text = keep(cur, ed.getText())
                touch(cur)
                afterTextChange(False)
            except Exception as e:
                toast("That skill did not open!")
        return [s.label or s.name, _cbmrt7_68]
    menu(btn, list.map(_cbmrt7_67))
# ---------- menus and dialogs ----------
def menu(anchor, items):
    m = $("wf-menu")
    m.innerHTML = items.map(lambda it, i: "<hr>" if (it == "-") else (((((("<button type=\"button\" data-i=\"" + i) + "\" class=\"") + (it[2] or "")) + "\">") + esc(it[0])) + "</button>")).join("")
    m.hidden = False
    r = anchor.getBoundingClientRect()
    m.style.left = Math.max(8, Math.min(innerWidth - 210, r.right - 190)) + "px"
    m.style.top = Math.min((innerHeight - m.offsetHeight) - 8, r.bottom + 6) + "px"
    @arrow
    def _cbmrt7_69(e):
        b = e.target.closest("button")
        if not b:
            return
        m.hidden = True
        items[Number(b.dataset.i)][1]()
    m.onclick = _cbmrt7_69
@arrow
def _cbmrt7_70(e):
    m = $("wf-menu")
    if (not m.hidden) and (not m.contains(e.target)):
        m.hidden = True
document.addEventListener("mousedown", _cbmrt7_70)
def dialog(title, html, after):
    $("wf-dlg-title").textContent = title
    $("wf-dlg-body").innerHTML = html
    $("wf-dialog").hidden = False
    if after:
        after($("wf-dlg-body"))
@arrow
def _cbmrt7_71():
    $("wf-dialog").hidden = True
closeDialog = _cbmrt7_71
$("wf-dlg-x").addEventListener("click", closeDialog)
@arrow
def _cbmrt7_72(e):
    if e.target == $("wf-dialog"):
        closeDialog()
$("wf-dialog").addEventListener("mousedown", _cbmrt7_72)
@arrow
def _cbmrt7_73(e):
    if not cur:
        return
    items = []
    if cur.trashed:
        @arrow
        def _cbmrt7_74():
            restore(cur)
            closeNote()
        @arrow
        def _cbmrt7_75():
            if confirm("Delete this note forever?"):
                wipe(cur)
        items.push(["Restore", _cbmrt7_74], ["Delete forever", _cbmrt7_75, "danger"])
    else:
        @arrow
        def _cbmrt7_76():
            readMode()
            try:
                navigator.clipboard.writeText(cur.text)
                toast("Copied the Keydown text!")
            except Exception as x:
                toast("Could not copy here!")
        items.push(["Duplicate", duplicate], ["Switch to Classic Keydown" if isPK(cur) else "Switch to Poolside Keydown", convertLang] if PKX else "-", ["Export as .kdp" if isPK(cur) else "Export as .kd", lambda: exportNote(cur)], ["Export as .kd (plain Keydown)", lambda: exportNote(cur, True)] if isPK(cur) else "-", ["Copy as Keydown", _cbmrt7_76], ["Print or save as PDF", printNote])
        if not cur.scratch:
            items.push("-", ["Move to trash", lambda: trash(cur), "danger"])
        else:
            @arrow
            def _cbmrt7_77():
                cur.text = ""
                loadMode()
                touch(cur)
                afterTextChange(False)
            items.push("-", ["Clear the scratch note", _cbmrt7_77, "danger"])
    menu($("wf-more"), items)
$("wf-more").addEventListener("click", _cbmrt7_73)
def convertLang():
    if (not cur) or (not PKX):
        return
    readMode()
    kd = kdOf(cur)
    to = "kd" if isPK(cur) else "pk"
    cur.lang = to
    cur.text = PKX.toPK(kd) if (to == "pk") else kd
    touch(cur)
    skin()
    buildTools()
    $("wf-source").placeholder = "Write Poolside Keydown here" if (to == "pk") else "Write Keydown here"
    loadMode()
    afterTextChange(False)
    renderList()
    toast("This note is written in Poolside Keydown now!" if (to == "pk") else "This note is written in Classic Keydown now!")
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
    @arrow
    def _cbmrt7_78():
        body.dataset.printing = ""
        v.hidden = was != "view"
        window.removeEventListener("afterprint", done)
    done = _cbmrt7_78
    window.addEventListener("afterprint", done)
    setTimeout(lambda: window.print(), 80)
# ---------- files: .kd, backups, and the old Waterflow ----------
@arrow
def _cbmrt7_79(name, text, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([text], {"type": type or "text/plain"}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    setTimeout(lambda: URL.revokeObjectURL(a.href), 4000)
download = _cbmrt7_79
fileName = lambda n: (titleOf(n).replace(regex("[^\\w\\- ]+", "g"), "").trim() or "note").slice(0, 60)
def kdFile(n):
    head = ["---", "format: \"keydown-text\"", "app: \"Waterflow\"", "title: " + JSON.stringify(titleOf(n)), "created: " + new Date(n.created).toISOString()]
    if (n.tags or []).length:
        head.push(("tags: [" + n.tags.join(", ")) + "]")
    return head.concat(["---", "", kdOf(n), ""]).join("\n")
# Poolside Keydown notes are saved as .kdp: the same header, then the note exactly as it is written in Poolside Keydown
def kdpFile(n):
    head = ["---", "format: \"poolside-keydown-text\"", "app: \"Waterflow\"", "title: " + JSON.stringify(titleOf(n)), "created: " + new Date(n.created).toISOString()]
    if (n.tags or []).length:
        head.push(("tags: [" + n.tags.join(", ")) + "]")
    return head.concat(["---", "", String(n.text or "").replace(regex("\\s+$", ""), ""), ""]).join("\n")
def exportNote(n, plain):
    readMode()
    if isPK(n) and (not plain):
        download(fileName(n) + ".kdp", kdpFile(n))
        toast(("Exported " + fileName(n)) + ".kdp!")
    else:
        download(fileName(n) + ".kd", kdFile(n))
        toast(("Exported " + fileName(n)) + ".kd!")
# a whole notebook is a .kw file: its name and color, and every note in it (each keeps its own language)
def exportNotebook(id):
    nb = nbs.find(lambda b: b.id == id)
    if not nb:
        return
    readMode()
    list = notes.filter(lambda n: ((n.nb == id) and (not n.trashed)) and (not n.scratch))
    out = {"format": "waterflow-notebook", "version": 1, "app": "Waterflow", "exported": new Date().toISOString(), "notebook": {"name": nb.name, "color": nb.color or ""}, "notes": list.map(lambda n: {"title": n.title or "", "text": n.text or "", "lang": "pk" if (n.lang == "pk") else "kd", "tags": n.tags or [], "pinned": not (not n.pinned), "color": n.color or "", "created": n.created, "updated": n.updated})}
    name = (nb.name.replace(regex("[^\\w\\- ]+", "g"), "").trim() or "notebook").slice(0, 60)
    download(name + ".kw", JSON.stringify(out, None, 1), "application/json")
    toast(((("Exported " + name) + ".kw with ") + list.length) + (" note!" if (list.length == 1) else " notes!"))
def importNotebook(o):
    src = o.notebook or {}
    name = String(src.name or "Notebook").slice(0, 40)
    nb = nbs.find(lambda b: b.name == name)
    if not nb:
        nb = {"id": uid(), "name": name, "color": src.color or ""}
        nbs.push(nb)
        saveNbs()
    made = 0
    @arrow
    def _cbmrt7_80(n):
        dup = notes.find(lambda x: ((((x.nb == nb.id) and (not x.trashed)) and (x.title == (n.title or ""))) and (x.created == n.created)) and (x.text == (n.text or "")))
        if dup:
            return
        nn = blank({"lang": "pk" if (n.lang == "pk") else "kd", "title": n.title or "", "text": n.text or "", "nb": nb.id, "tags": n.tags if Array.isArray(n.tags) else [], "pinned": not (not n.pinned), "color": n.color or "", "created": n.created or Date.now()})
        notes.push(nn)
        touch(nn)
        made += 1
    (o.notes or []).forEach(_cbmrt7_80)
    return made
def fromKd(text, name):
    meta = {}
    bodyText = String(text).replace(regex("\\r", "g"), "")
    m = regex("^---\\n([\\s\\S]*?)\\n---\\n?", "").exec(bodyText)
    if m:
        bodyText = bodyText.slice(m[0].length).replace(regex("^\\n", ""), "")
        @arrow
        def _cbmrt7_81(l):
            k = regex("^([a-z_]+):\\s*(.*)$", "").exec(l)
            if k:
                meta[k[1]] = k[2]
        m[1].split("\n").forEach(_cbmrt7_81)
    title = name.replace(regex("\\.[^.]+$", ""), "")
    try:
        if meta.title:
            title = JSON.parse(meta.title)
    except Exception as e:
        title = meta.title or title
    tags = meta.tags.replace(regex("[\\[\\]]", "g"), "").split(",").map(lambda t: t.trim()).filter(Boolean) if meta.tags else []
    # an old export keeps the page as HTML after the header: it becomes Keydown text
    if regex("^\\s*<(div|h[1-6]|p|span|ul|ol|table)\\b", "i").test(bodyText):
        const d = document.createElement("div")
        d.innerHTML = bodyText
        try:
            bodyText = KD.toText(d)
        except Exception as e:
            pass
    return blank({"lang": "kd", "title": title, "text": bodyText.replace(regex("\\s+$", ""), "") + "\n", "tags": tags, "created": Date.parse(meta.created) if (meta.created and (not isNaN(Date.parse(meta.created)))) else Date.now()})
def fromKdp(text, name):
    n = fromKd(text, name)
    n.lang = "pk"
    return n
async def importFiles(files):
    made = 0
    lastNb = None
    for f in files:
        const text = await f.text()
        if regex("\\.kw$", "i").test(f.name):
            try:
                const o = JSON.parse(text)
                if ((not o) or (o.format != "waterflow-notebook")) or (not Array.isArray(o.notes)):
                    raise 0
                made += importNotebook(o)
                lastNb = nbs.find(lambda b: b.name == String((o.notebook or {}).name or "Notebook").slice(0, 40)) or lastNb
            except Exception as e:
                toast(f.name + " is not a Waterflow notebook!")
        elif regex("\\.kdp$", "i").test(f.name):
            const n = fromKdp(text, f.name)
            notes.push(n)
            touch(n)
            made += 1
        elif regex("\\.(json|waterflow)$", "i").test(f.name):
            try:
                const o = JSON.parse(text)
                if (not o) or (not Array.isArray(o.notes)):
                    raise 0
                @arrow
                def _cbmrt7_82(b):
                    if not nbs.find(lambda x: x.id == b.id):
                        nbs.push(b)
                (o.notebooks or []).forEach(_cbmrt7_82)
                saveNbs()
                @arrow
                def _cbmrt7_83(n):
                    ex = notes.find(lambda x: x.id == n.id)
                    if ex:
                        if (n.updated or 0) > ex.updated:
                            Object.assign(ex, n)
                            touch(ex)
                    else:
                        const nn = Object.assign(blank(), n)
                        notes.push(nn)
                        touch(nn)
                        made += 1
                o.notes.forEach(_cbmrt7_83)
            except Exception as e:
                toast(f.name + " is not a Waterflow backup!")
        else:
            const n = fromKd(text, f.name)
            notes.push(n)
            touch(n)
            made += 1
    if lastNb and (files.length == 1):
        stream = {"kind": "nb", "id": lastNb.id}
    renderAll()
    toast((("Brought in " + made) + (" note!" if (made == 1) else " notes!")) if made else "Nothing new to bring in!")
    if ((made == 1) and (files.length == 1)) and (not lastNb):
        openNote(notes[notes.length - 1])
@arrow
def _cbmrt7_84(e):
    importFiles(Array.from(e.target.files))
    e.target.value = ""
$("wf-file").addEventListener("change", _cbmrt7_84)
@arrow
def _cbmrt7_85(e):
    if e.dataTransfer and Array.from(e.dataTransfer.types or []).includes("Files"):
        e.preventDefault()
window.addEventListener("dragover", _cbmrt7_85)
@arrow
def _cbmrt7_86(e):
    if (e.dataTransfer and e.dataTransfer.files) and e.dataTransfer.files.length:
        e.preventDefault()
        importFiles(Array.from(e.dataTransfer.files))
window.addEventListener("drop", _cbmrt7_86)
def dataDialog():
    @arrow
    def _cbmrt7_87(b):
        @arrow
        def _cbmrt7_88():
            readMode()
            download(("waterflow-backup-" + ymd(new Date())) + ".waterflow", JSON.stringify({"app": "Waterflow", "version": 2, "exported": new Date().toISOString(), "notebooks": nbs, "notes": notes}, None, 1), "application/json")
            toast("Backup saved!")
        b.querySelector("#d-all").onclick = _cbmrt7_88
        b.querySelector("#d-one").onclick = lambda: cur and exportNote(cur)
        dk = b.querySelector("#d-onekd")
        if dk:
            dk.onclick = lambda: cur and exportNote(cur, True)
        @arrow
        def _cbmrt7_89():
            if stream.kind == "nb":
                exportNotebook(stream.id)
        b.querySelector("#d-nb").onclick = _cbmrt7_89
        b.querySelector("#d-imp").onclick = lambda: $("wf-file").click()
        @arrow
        async def _cbmrt7_90():
            t = notes.filter(lambda n: n.trashed)
            if not t.length:
                return
            if not confirm(("Delete " + t.length) + " notes forever?"):
                return
            for n in t:
                await wipe(n)
            closeDialog()
            toast("Trash emptied!")
        b.querySelector("#d-trash").onclick = _cbmrt7_90
        @arrow
        def _cbmrt7_91():
            closeDialog()
            importLegacy(True)
        b.querySelector("#d-leg").onclick = _cbmrt7_91
    dialog("Your notes, your files", ((((((((((((((((((("<h4>Export</h4>" + "<div class=\"wf-row\"><span>All notes<small>One backup file with every note and notebook</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-all\">Export backup</button></div>") + "<div class=\"wf-row\"><span>This note<small>") + ("A .kdp file (Poolside Keydown), or plain Keydown as .kd" if (cur and isPK(cur)) else "A .kd file other Radii apps can open")) + "</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-one\"") + ("" if cur else " disabled")) + ">Export ") + (".kdp" if (cur and isPK(cur)) else ".kd")) + "</button>") + ("<button type=\"button\" class=\"wf-btn\" id=\"d-onekd\">Export .kd</button>" if (cur and isPK(cur)) else "")) + "</div>") + "<div class=\"wf-row\"><span>A notebook<small>") + ("A .kw file with every note in the open notebook" if (stream.kind == "nb") else "Open a notebook first, then export it as a .kw file")) + "</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-nb\"") + ("" if (stream.kind == "nb") else " disabled")) + ">Export .kw</button></div>") + "<h4>Import</h4><div class=\"wf-row\"><span>.kd, .kdp, .kw, .txt, .md or a Waterflow backup<small>You can also drop files anywhere in the window</small></span><button type=\"button\" class=\"wf-btn\" id=\"d-imp\">Choose files</button></div>") + "<h4>Clean up</h4><div class=\"wf-row\"><span>Trash<small>") + notes.filter(lambda n: n.trashed).length) + " notes waiting (they are removed for good after 30 days)</small></span><button type=\"button\" class=\"wf-btn danger\" id=\"d-trash\">Empty the trash</button></div>") + "<h4>The old Waterflow</h4><div class=\"wf-row\"><span>Waterflow Legacy<small>Still available in The Archives</small></span><a class=\"wf-btn\" href=\"/waterflow-legacy/\">Open Legacy</a><button type=\"button\" class=\"wf-btn\" id=\"d-leg\">Bring its notes in</button></div>", _cbmrt7_87)
$("wf-open-data").addEventListener("click", dataDialog)
def legacySlots():
    out = []
    @arrow
    def _cbmrt7_92(p):
        v = LS("waterflow_save_slot_" + p[0])
        if v and (v.replace(regex("<[^>]*>", "g"), "").trim().length > 24):
            out.push([p[1], v])
    [["1", "Legacy: Primary Pad"], ["2", "Legacy: Secondary Pad"]].forEach(_cbmrt7_92)
    return out
def legacyOffer():
    box = $("wf-legacy")
    s = legacySlots()
    if (not s.length) or (LS("waterflow2_legacy_done") == "1"):
        box.hidden = True
        return
    box.hidden = False
    box.innerHTML = ("<b>Found notes from Waterflow Legacy!</b><br>Bring " + ("your pad" if (s.length == 1) else (("your " + s.length) + " pads"))) + " into this Waterflow. The old app keeps its copy!<br><button type=\"button\" class=\"wf-gel\" id=\"wf-legacy-go\">Bring them in</button>"
    box.querySelector("#wf-legacy-go").onclick = lambda: importLegacy(False)
def importLegacy(manual):
    s = legacySlots()
    if not s.length:
        toast("There are no Waterflow Legacy notes in this browser!")
        return
    nb = nbs.find(lambda b: b.name == "From Legacy")
    if not nb:
        nb = {"id": uid(), "name": "From Legacy", "color": COLORS[2]}
        nbs.push(nb)
        saveNbs()
    @arrow
    def _cbmrt7_93(p):
        d = document.createElement("div")
        d.innerHTML = p[1]
        t = ""
        try:
            t = KD.toText(d)
        except Exception as e:
            t = d.textContent
        n = blank({"title": p[0].replace("Legacy: ", ""), "text": PKX.toPK(t.replace(regex("\\s+$", ""), "") + "\n") if (PKX and (newLang() == "pk")) else (t.replace(regex("\\s+$", ""), "") + "\n"), "nb": nb.id})
        notes.push(n)
        touch(n)
    s.forEach(_cbmrt7_93)
    LS("waterflow2_legacy_done", "1")
    stream = {"kind": "nb", "id": nb.id}
    renderAll()
    legacyOffer()
    toast(("Brought in " + s.length) + (" pad!" if (s.length == 1) else " pads!"))
# ---------- settings and the guide ----------
def settingsDialog():
    sw = lambda id, on: ((("<input type=\"checkbox\" class=\"wf-switch\" id=\"" + id) + "\"") + (" checked" if on else "")) + ">"
    @arrow
    def _cbmrt7_94(b):
        b.querySelector("#s-theme").value = S.theme
        b.querySelector("#s-kd").value = "classic" if (S.kd == "classic") else "poolside"
        b.querySelector("#s-width").value = String(S.width)
        @arrow
        def _cbmrt7_95(id, key, fn):
            el = b.querySelector(id)
            @arrow
            def _cbmrt7_96():
                S[key] = el.checked if (el.type == "checkbox") else (Number(el.value) if (key == "width") else el.value)
                applySettings()
                if fn:
                    fn()
            el.onchange = _cbmrt7_96
        bind = _cbmrt7_95
        bind("#s-theme", "theme")
        bind("#s-kd", "kd")
        bind("#s-width", "width")
        bind("#s-bub", "bubbles")
        bind("#s-snd", "sound", blip)
        bind("#s-spl", "spell")
        bind("#s-out", "outline")
    dialog("Settings", (((((((((((((("<div class=\"wf-row\"><span>Look<small>Day water, night water or warm sand</small></span><select id=\"s-theme\"><option value=\"day\">Aero day</option><option value=\"night\">Lagoon night</option><option value=\"sand\">Warm sand</option></select></div>" + "<div class=\"wf-row\"><span>Keydown for new notes<small>Poolside Keydown has its own marks (/ Title, &lt;ring text&gt;, () lists) and styles. Classic Keydown is the one Writeout uses. You can switch any note from its ... menu</small></span><select id=\"s-kd\"><option value=\"poolside\">Poolside Keydown</option><option value=\"classic\">Classic Keydown</option></select></div>") + "<div class=\"wf-row\"><span>Page width<small>How wide the note paper is</small></span><select id=\"s-width\"><option value=\"640\">Narrow</option><option value=\"780\">Comfortable</option><option value=\"960\">Wide</option></select></div>") + "<div class=\"wf-row\"><span>Drifting bubbles</span>") + sw("s-bub", S.bubbles)) + "</div>") + "<div class=\"wf-row\"><span>Water-drop sounds<small>A soft blip on the gel buttons</small></span>") + sw("s-snd", S.sound)) + "</div>") + "<div class=\"wf-row\"><span>Spell checking</span>") + sw("s-spl", S.spell)) + "</div>") + "<div class=\"wf-row\"><span>Outline panel</span>") + sw("s-out", S.outline)) + "</div>") + "<h4>Shortcuts</h4><div class=\"wf-row\"><span><kbd>Ctrl</kbd> <kbd>K</kbd> quick switcher<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>N</kbd> new note<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>F</kbd> focus mode<br><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>M</kbd> switch View, Visual and Source</span></div>", _cbmrt7_94)
$("wf-open-settings").addEventListener("click", settingsDialog)
@arrow
def _cbmrt7_97():
    pk = PKX and (isPK(cur) if cur else (S.kd != "classic"))
    @arrow
    def _cbmrt7_98(b):
        try:
            KD.upgrade(b)
        except Exception as e:
            pass
    dialog("Poolside Keydown" if pk else "Every Keydown tag", ((((PKX.guide(lambda t: KD.render(t)) + "<h4>Everything else is Keydown</h4>") if pk else "") + "<div class=\"keydown-doc\" style=\"padding:4px 0\">") + KD.guide()) + "</div>", _cbmrt7_98)
$("wf-open-guide").addEventListener("click", _cbmrt7_97)
# ---------- the quick switcher ----------
palSel = 0
palItems = []
def commands():
    @arrow
    def _cbmrt7_99():
        o = ["day", "night", "sand"]
        S.theme = o[(o.indexOf(S.theme) + 1) % 3]
        applySettings()
    @arrow
    def _cbmrt7_100():
        try:
            BL().openDocs()
        except Exception as e:
            toast("The BitLang guide did not open!")
    return [["New note", "Ctrl+Alt+N", lambda: newNote()], ["Open today's note", "", today], ["New notebook", "", addNotebook], ["Switch mode: View, Visual, Source", "Ctrl+Alt+M", cycleMode], ["Focus mode", "Ctrl+Alt+F", toggleFocus], ["Theme: next look", "", _cbmrt7_99], ["Settings", "", settingsDialog], ["Import, export and backups", "", dataDialog], ["Keydown guide", "", lambda: $("wf-open-guide").click()], ["BitLang guide (programs)", "", _cbmrt7_100], ["Print or save as PDF", "", lambda: cur and printNote()], ["Switch this note between Poolside and Classic Keydown", "", convertLang]].concat([["Delete this note", "forever" if cur.trashed else "to the trash", deleteCurrent], ["Recolor this note", "", recolorCurrent]] if cur else []).concat(WM().commands() if (WM() and WM().commands) else [])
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
    @arrow
    def _cbmrt7_101(b):
        @arrow
        def _cbmrt7_102(e):
            x = e.target.closest("button")
            if (not x) or (not cur):
                return
            cur.color = x.dataset.c
            touch(cur)
            renderMeta()
            renderList()
            closeDialog()
            toast("Recolored!" if cur.color else "Color removed!")
        b.querySelector("#rc-colors").addEventListener("click", _cbmrt7_102)
    dialog("Recolor this note", ("<div class=\"wf-colors\" id=\"rc-colors\">" + COLORS.map(lambda c: ((((((("<button type=\"button\" data-c=\"" + c) + "\" class=\"") + ("on" if ((cur.color or "") == c) else "")) + "\" title=\"") + ("Use this color" if c else "No color")) + "\" style=\"background:") + (c or "linear-gradient(135deg,#fff 46%,#e5484d 47% 53%,#fff 54%)")) + "\"></button>").join("")) + "</div>", _cbmrt7_101)
def palRender():
    q = $("wf-palq").value.trim().toLowerCase()
    cmds = commands().filter(lambda c: (not q) or c[0].toLowerCase().includes(q)).map(lambda c: {"label": c[0], "hint": c[1], "run": c[2], "cmd": True})
    @arrow
    def _cbmrt7_104(n):
        @arrow
        def _cbmrt7_105():
            stream = {"kind": "all"}
            renderAll()
            openNote(n)
        return {"label": titleOf(n), "hint": nbName(n.nb) or when(n.updated), "run": _cbmrt7_105}
    ns = (notes.filter(lambda n: (not n.trashed) and ((((titleOf(n) + " ") + (n.tags or []).join(" ")) + " ") + n.text).toLowerCase().includes(q)) if q else live().slice().sort(lambda a, b: b.updated - a.updated).slice(0, 8)).slice(0, 30).map(_cbmrt7_104)
    palItems = ns.concat(cmds if q else cmds.slice(0, 4))
    palSel = Math.min(palSel, Math.max(0, palItems.length - 1))
    $("wf-pallist").innerHTML = palItems.map(lambda it, i: ((((((((("<button type=\"button\" class=\"wf-palrow" + (" on" if (i == palSel) else "")) + "\" data-i=\"") + i) + "\" role=\"option\">") + (ICON.plus if it.cmd else ICON.all)) + "<span>") + esc(it.label)) + "</span><small>") + esc(it.hint or "")) + "</small></button>").join("") or "<div class=\"wf-none\">Nothing found!</div>"
def palOpen():
    $("wf-palette").hidden = False
    $("wf-palq").value = ""
    palSel = 0
    palRender()
    setTimeout(lambda: $("wf-palq").focus(), 20)
@arrow
def _cbmrt7_106():
    $("wf-palette").hidden = True
palClose = _cbmrt7_106
def palGo(i):
    it = palItems[i]
    if not it:
        return
    palClose()
    it.run()
@arrow
def _cbmrt7_107():
    palSel = 0
    palRender()
$("wf-palq").addEventListener("input", _cbmrt7_107)
@arrow
def _cbmrt7_108(e):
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
$("wf-palq").addEventListener("keydown", _cbmrt7_108)
@arrow
def _cbmrt7_109(e):
    b = e.target.closest("button")
    if b:
        palGo(Number(b.dataset.i))
$("wf-pallist").addEventListener("click", _cbmrt7_109)
@arrow
def _cbmrt7_110(e):
    if e.target == $("wf-palette"):
        palClose()
$("wf-palette").addEventListener("mousedown", _cbmrt7_110)
$("wf-open-palette").addEventListener("click", palOpen)
def cycleMode():
    if not cur:
        return
    switchMode("source" if (mode == "visual") else ("view" if (mode == "source") else "visual"))
def toggleFocus():
    body.classList.toggle("wf-focus")
    toast("Focus mode on. Press Ctrl+Alt+F to leave!" if body.classList.contains("wf-focus") else "Focus mode off!")
@arrow
def _cbmrt7_111(e):
    mod = e.ctrlKey or e.metaKey
    if ((mod and (not e.altKey)) and (not e.shiftKey)) and (e.key.toLowerCase() == "k"):
        e.preventDefault()
        palOpen()
    elif (mod and e.altKey) and (e.code == "KeyN"):
        e.preventDefault()
        newNote()
    elif (mod and e.altKey) and (e.code == "KeyF"):
        e.preventDefault()
        toggleFocus()
    elif (mod and e.altKey) and (e.code == "KeyM"):
        e.preventDefault()
        cycleMode()
    elif (mod and (not e.altKey)) and (e.key.toLowerCase() == "s"):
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
document.addEventListener("keydown", _cbmrt7_111)
# ---------- storage meter ----------
async def meter():
    used = notes.reduce(lambda a, n: ((a + (n.text or "").length) + (n.title or "").length) + 200, 0)
    quota = 0
    try:
        if navigator.storage and navigator.storage.estimate:
            const e = await navigator.storage.estimate()
            quota = e.quota or 0
    except Exception as e:
        pass
    fmt = lambda b: ((b / 1048576).toFixed(1) + " MB") if (b > 1048576) else (Math.max(1, Math.round(b / 1024)) + " KB")
    $("wf-meter-n").textContent = fmt(used)
    $("wf-meter-fill").style.width = Math.max(3, Math.min(100, ((used / quota) * 100) if quota else ((used / 52428800) * 100))) + "%"
# ---------- start ----------
async def boot():
    applySettings()
    loadScratch()
    buildTools()
    mode = S.mode if ["view", "visual", "source"].includes(S.mode) else "visual"
    @arrow
    def _cbmrt7_112(t):
        if (cur and (mode == "visual")) and (not playing()):
            cur.text = keep(cur, t)
            afterTextChange(True)
    ed = KD.editor($("wf-visual"), {"value": "", "delay": 300, "spellcheck": S.spell, "onChange": _cbmrt7_112})
    @arrow
    def _cbmrt7_113():
        if (cur and (mode == "visual")) and (not playing()):
            cur.text = keep(cur, ed.getText())
            afterTextChange(True)
    $("wf-visual").addEventListener("input", _cbmrt7_113)
    # BitLang programs (@@program) come alive in Visual and View, and play over the note
    @arrow
    def _cbmrt7_114(id):
        el = $(id)
        el.setAttribute("data-bl-host", "")
        q = 0
        @arrow
        def _cbmrt7_115():
            clearTimeout(q)
            @arrow
            def _cbmrt7_116():
                try:
                    if BL() and (not playing()):
                        BL().hydrate(el)
                except Exception as e:
                    pass
            q = setTimeout(_cbmrt7_116, 60)
        wake = _cbmrt7_115
        new MutationObserver(wake).observe(el, {"childList": True, "subtree": True})
        wake()
    ["wf-visual", "wf-view"].forEach(_cbmrt7_114)
    @arrow
    def _cbmrt7_117(e):
        if ((e.key == "Enter") and (not e.shiftKey)) and (not e.isComposing):
            pkLive()
    $("wf-stage").addEventListener("keydown", _cbmrt7_117, True)
    @arrow
    def _cbmrt7_118(e):
        if ((e.key == " ") and (not e.isComposing)) and pkLive():
            try:
                ed.format()
            except Exception as x:
                pass
            cur.text = keep(cur, ed.getText())
            afterTextChange(True)
    $("wf-visual").addEventListener("keyup", _cbmrt7_118)
    notes = await store.all()
    # the trash empties itself after 30 days
    old = notes.filter(lambda n: n.trashed and ((Date.now() - n.trashed) > (30 * 864e5)))
    for n in old:
        await store.del(n.id)
    notes = notes.filter(lambda n: not old.includes(n))
    # notes and notebooks colored before Waterflow went Poolside move to the nearest pool color
    moved = False
    @arrow
    def _cbmrt7_119(n):
        if OLD_COLOR[n.color]:
            n.color = OLD_COLOR[n.color]
            dirty.add(n.id)
            moved = True
    notes.forEach(_cbmrt7_119)
    @arrow
    def _cbmrt7_120(b):
        if OLD_COLOR[b.color]:
            b.color = OLD_COLOR[b.color]
            moved = True
    nbs.forEach(_cbmrt7_120)
    if moved:
        saveNbs()
        flush()
    showMode(mode)
    renderAll()
    meter()
    legacyOffer()
    m = regex("#n=([\\w-]+)", "").exec(location.hash)
    first = m and notes.find(lambda n: n.id == m[1])
    if first:
        openNote(first)
    elif not notes.length:
        const pkOn = newLang() == "pk"
        const hello = blank({"title": "Welcome to Waterflow", "tags": ["welcome"], "pinned": True, "color": COLORS[3], "text": "/ Welcome to Waterflow!\nThis note is written in <b Poolside Keydown>: Waterflow's own marks, symbols and styles. Type a mark, press Space or Enter, and it turns into formatting!\n\n// Try these\n() A heading starts with a slash: / Title, // Section\n() A quiet quote: << a thought\n() A callout: <! heads up\n() A <ring ring chip>, a <foam foam chip>, a <tile tile chip> and a <drop water drop>\n() A blank to fill in: <blank 8|answer>\n\n/~ rope | Lanes | blue\n\n// Find your way\n(+) Press Ctrl+K to find anything, or Ctrl+Alt+N for a new note\n(+) Switch between View, Visual and Source at the top\n(+) Open the Guide (bottom left) for every Poolside mark\n<< Prefer plain Keydown? Switch any note from its ... menu!\n" if pkOn else "# Welcome to Waterflow!\nThis is a note, and it is written in **Keydown**: type a tag, press Space or Enter, and it turns into formatting right away!\n\n## Try these\n- Type `#G#a green highlight#` and press Space\n- Write `**bold**` or `*italic*`, then press Enter\n- Add a divider: `::divider{aqua|Section|blue}`\n- A blank to fill in: [__8|answer]\n\n## Find your way\n- Press Ctrl+K to find anything, or Ctrl+Alt+N for a new note\n- Switch between View, Visual and Source at the top\n- Make notebooks on the left, and add #tags to any note!\n"})
        notes.push(hello)
        await store.put(hello)
        renderAll()
        openNote(hello)
        body.dataset.view = "list"
@arrow
def _cbmrt7_121():
    m = regex("#n=([\\w-]+)", "").exec(location.hash)
    n = m and notes.find(lambda x: x.id == m[1])
    if n and (n != cur):
        openNote(n)
window.addEventListener("hashchange", _cbmrt7_121)
@arrow
def _cbmrt7_122(s):
    stream = s
    renderAll()
window.Waterflow = {"stream": lambda: stream, "notes": lambda: notes, "open": lambda id: openNote(notes.find(lambda n: n.id == id)), "newNote": newNote, "highlight": highlight, "cur": lambda: cur, "nbs": lambda: nbs, "saveNbs": saveNbs, "touch": touch, "flush": flush, "renderAll": renderAll, "renderList": renderList, "renderRail": renderRail, "toast": toast, "dialog": dialog, "closeDialog": closeDialog, "menu": menu, "readMode": readMode, "loadMode": loadMode, "mode": lambda: mode, "insertText": insertText, "blank": blank, "titleOf": titleOf, "plain": plain, "words": words, "isPK": isPK, "kdOf": kdOf, "PK": lambda: PKX, "uid": uid, "ymd": ymd, "esc": esc, "when": when, "openNote": lambda n: openNote(n), "setStream": _cbmrt7_122, "settings": lambda: S, "applySettings": applySettings, "afterTextChange": afterTextChange, "COLORS": COLORS, "newLang": newLang, "store": lambda: store}
boot()
