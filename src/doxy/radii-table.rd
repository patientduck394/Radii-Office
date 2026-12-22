# radix: js wrap
# =====================================================================
# Radii Tables! One table tool for Writeout, Bitbook and Amber (identical copies in each).
# - RadiiTable.open({ onInsert(table) }) shows the Insert Table dialog: a new table, or one
# imported from Imbuer (the workbook saved in this browser, or a .ks / .csv / .tsv file),
# with Imbuer's formulas worked out and its bold, colors and number formats kept!
# - RadiiTable.attach(root) gives every table inside root a floating toolbar (add or remove
# rows and columns, header row, style, delete) and Tab / Shift+Tab to hop between cells.
# - RadiiTable.fromRows(rows, opts) builds a table, and RadiiTable.STYLES lists the looks.
# =====================================================================
js("'use strict'")
if window.RadiiTable:
    return
STYLES = [{"id": "auto", "name": "Auto (matches the app)"}, {"id": "blue", "name": "Aero Blue"}, {"id": "green", "name": "Gel Green"}, {"id": "purple", "name": "Amethyst"}, {"id": "amber", "name": "Amber Glow"}, {"id": "plain", "name": "Plain"}, {"id": "dark", "name": "Night Glass"}, {"id": "flat", "name": "Flat"}, {"id": "flatblue", "name": "Flat Blue"}, {"id": "flatgreen", "name": "Flat Green"}, {"id": "flatpurple", "name": "Flat Purple"}]
esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c])
# ---------- the looks ----------
CSS = "\n.rt-table{border-collapse:separate;border-spacing:0;margin:10px 0;min-width:min(320px,100%);max-width:100%;font-size:.95em;line-height:1.4;border-radius:10px;overflow:hidden;--rt-line:#bae6fd;--rt-ink:#0c4a6e;--rt-head:linear-gradient(180deg,#e0f2fe 0%,#7dd3fc 49%,#38bdf8 51%,#0ea5e9 100%);--rt-head-ink:#fff;--rt-row:#fff;--rt-alt:#f0f9ff;border:1px solid var(--rt-line);box-shadow:0 2px 8px rgba(2,132,199,.15)}\n.rt-table td,.rt-table th{padding:6px 12px;border-right:1px solid var(--rt-line);border-bottom:1px solid var(--rt-line);color:var(--rt-ink);background:var(--rt-row);vertical-align:top;min-width:3em;text-align:left}\n.rt-table tr>:last-child{border-right:0}.rt-table tr:last-child>*{border-bottom:0}\n.rt-table tbody tr:nth-child(even)>td{background:var(--rt-alt)}\n.rt-table th{background:var(--rt-head);color:var(--rt-head-ink);font-weight:700;text-shadow:0 1px 1px rgba(0,0,0,.25)}\n.rt-table.rt-green{--rt-line:#bbf7d0;--rt-ink:#14532d;--rt-head:linear-gradient(180deg,#dcfce7 0%,#86efac 49%,#4ade80 51%,#16a34a 100%);--rt-alt:#f0fdf4}\n.rt-table.rt-purple{--rt-line:#e9d5ff;--rt-ink:#581c87;--rt-head:linear-gradient(180deg,#f3e8ff 0%,#d8b4fe 49%,#c084fc 51%,#9333ea 100%);--rt-alt:#faf5ff}\n.rt-table.rt-amber{--rt-line:#fde68a;--rt-ink:#78350f;--rt-head:linear-gradient(180deg,#fef3c7 0%,#fcd34d 49%,#fbbf24 51%,#d97706 100%);--rt-alt:#fffbeb}\n.rt-table.rt-plain{--rt-line:#d4d4d8;--rt-ink:inherit;--rt-head:transparent;--rt-head-ink:inherit;--rt-row:transparent;--rt-alt:transparent;border-radius:0;box-shadow:none}\n.rt-table.rt-plain th{text-shadow:none;border-bottom-width:2px}\n/* Auto: the look tables get when no style is asked for. It takes the app's accent color and, like Markdown in different apps, looks a little different in each Radii Office app. */\n.rt-table.rt-auto{--rt-acc:var(--kd-accent,var(--tw-accent,var(--nv-primary,var(--os-accent,var(--hi,var(--accent,#2563eb))))));--rt-line:color-mix(in srgb,currentColor 20%,transparent);--rt-ink:inherit;--rt-head:color-mix(in srgb,var(--rt-acc) 14%,transparent);--rt-head-ink:inherit;--rt-row:transparent;--rt-alt:color-mix(in srgb,var(--rt-acc) 5%,transparent);border-radius:8px;box-shadow:none}\n.rt-table.rt-auto th{text-shadow:none;border-bottom:2px solid var(--rt-acc)}\n.rt-table.rt-auto tbody tr:hover>td{background:color-mix(in srgb,var(--rt-acc) 10%,transparent)}\nhtml[data-kd-app=\"bitbook\"] .rt-table.rt-auto{border:0;border-radius:0;--rt-head:transparent;--rt-alt:transparent}\nhtml[data-kd-app=\"bitbook\"] .rt-table.rt-auto :is(td,th){border-right:0}\nhtml[data-kd-app=\"bitbook\"] .rt-table.rt-auto th{color:var(--rt-acc);font-weight:700;letter-spacing:.02em}\nhtml[data-kd-app=\"amber\"] .rt-table.rt-auto{border-radius:4px;--rt-head:color-mix(in srgb,currentColor 7%,transparent);--rt-alt:transparent}\nhtml[data-kd-app=\"amber\"] .rt-table.rt-auto th{border-bottom:1px solid var(--rt-line);color:color-mix(in srgb,currentColor 70%,var(--rt-acc));text-transform:uppercase;font-size:.78em;letter-spacing:.07em}\nhtml[data-kd-app=\"imbuer\"] .rt-table.rt-auto{border:0;border-radius:0;border-top:2px solid var(--rt-acc);border-bottom:2px solid var(--rt-acc);--rt-head:transparent;--rt-alt:transparent}\nhtml[data-kd-app=\"imbuer\"] .rt-table.rt-auto :is(td,th){border-right:0}\nhtml[data-kd-app=\"imbuer\"] .rt-table.rt-auto th{border-bottom:1px solid var(--rt-acc)}\nhtml[data-kd-app=\"doxy\"] .rt-table.rt-auto{border-radius:12px;border-color:var(--rt-acc);--rt-alt:color-mix(in srgb,var(--rt-acc) 7%,transparent)}\nhtml[data-kd-app=\"doxy\"] .rt-table.rt-auto th{background:var(--rt-acc);color:#fff;border-bottom:0}\nhtml[data-kd-app=\"humidnotes\"] .rt-table.rt-auto{border:0;border-left:4px solid var(--rt-acc);border-radius:6px;--rt-head:color-mix(in srgb,var(--rt-acc) 12%,transparent);--rt-alt:transparent}\nhtml[data-kd-app=\"humidnotes\"] .rt-table.rt-auto :is(td,th){border-right:0;border-bottom-style:dotted}\nhtml[data-kd-app=\"humidnotes\"] .rt-table.rt-auto th{border-bottom:1px solid var(--rt-acc)}\nhtml[data-kd-app=\"humidnotes\"] .rt-table.rt-auto tbody td:first-child{font-weight:700}\nhtml[data-kd-app=\"waterflow\"] .rt-table.rt-auto{border-radius:0;border:1px solid var(--rt-line);--rt-head:color-mix(in srgb,var(--rt-acc) 10%,transparent);--rt-alt:transparent}\nhtml[data-kd-app=\"waterflow\"] .rt-table.rt-auto :is(td,th){border:1px solid var(--rt-line)}\nhtml[data-kd-app=\"waterflow\"] .rt-table.rt-auto th{border-bottom:1px solid var(--rt-line);text-align:center}\nhtml[data-kd-app=\"flowbin\"] .rt-table.rt-auto{border:0;border-radius:0;--rt-head:transparent;--rt-alt:transparent}\nhtml[data-kd-app=\"flowbin\"] .rt-table.rt-auto :is(td,th){border-right:0}\nhtml[data-kd-app=\"flowbin\"] .rt-table.rt-auto th{border-bottom:1px solid var(--rt-line);font-weight:600;opacity:.75;font-size:.9em}\nhtml[data-kd-app=\"opendb\"] .rt-table.rt-auto,html[data-kd-app=\"docs\"] .rt-table.rt-auto{border-radius:6px;--rt-head:color-mix(in srgb,var(--rt-acc) 20%,transparent)}\nhtml[data-kd-app=\"opendb\"] .rt-table.rt-auto th,html[data-kd-app=\"docs\"] .rt-table.rt-auto th{color:var(--rt-acc);border-bottom-width:1px}\nhtml[data-kd-app=\"phosphor\"] .rt-table.rt-auto{font-size:.88em;border-radius:6px;--rt-alt:transparent}\nhtml[data-kd-app=\"phosphor\"] .rt-table.rt-auto :is(td,th){padding:4px 9px}\nhtml[data-kd-app=\"phosphor\"] .rt-table.rt-auto th{color:var(--rt-acc);border-bottom-width:1px}\n.rt-table.rt-dark{--rt-line:rgba(148,197,255,.35);--rt-ink:#e0f2fe;--rt-head:linear-gradient(180deg,rgba(125,211,252,.55),rgba(14,116,144,.75));--rt-row:rgba(15,23,42,.55);--rt-alt:rgba(30,41,59,.6);backdrop-filter:blur(8px)}\n/* Flat tables: no gradients or shadows. A big rounded outline, thick lines between the cells, a darker header row and striped body rows. */\n.rt-table.rt-flat,.rt-table.rt-flatblue,.rt-table.rt-flatgreen,.rt-table.rt-flatpurple{border-radius:18px;box-shadow:none;border:2px solid var(--rt-line)}\n.rt-table.rt-flat td,.rt-table.rt-flat th,.rt-table.rt-flatblue td,.rt-table.rt-flatblue th,.rt-table.rt-flatgreen td,.rt-table.rt-flatgreen th,.rt-table.rt-flatpurple td,.rt-table.rt-flatpurple th{border-right-width:2px;border-bottom-width:2px;text-shadow:none}\n.rt-table.rt-flat{--rt-line:#9a9a9a;--rt-ink:#333;--rt-head:#d6d6d6;--rt-head-ink:#333;--rt-row:#eee;--rt-alt:#f6f6f6}\n.rt-table.rt-flatblue{--rt-line:#8db5e8;--rt-ink:#1e3a5f;--rt-head:#cfe2f9;--rt-head-ink:#1e3a5f;--rt-row:#ebf3fd;--rt-alt:#f5f9fe}\n.rt-table.rt-flatgreen{--rt-line:#8fcf9f;--rt-ink:#14532d;--rt-head:#d3efd9;--rt-head-ink:#14532d;--rt-row:#edf8f0;--rt-alt:#f6fbf7}\n.rt-table.rt-flatpurple{--rt-line:#b79ae6;--rt-ink:#4c1d95;--rt-head:#e3d6f7;--rt-head-ink:#4c1d95;--rt-row:#f4eefc;--rt-alt:#f9f6fd}\n.rt-table.rt-flat th,.rt-table.rt-flatblue th,.rt-table.rt-flatgreen th,.rt-table.rt-flatpurple th{border-bottom:2px solid var(--rt-line)!important}\n.rt-bar{position:fixed;z-index:2147480000;display:flex;flex-wrap:wrap;gap:3px;padding:4px;border-radius:10px;border:1px solid rgba(14,116,144,.3);background:linear-gradient(180deg,#fff,#e0f2fe);box-shadow:0 6px 18px rgba(2,60,110,.25);font:600 12px system-ui,sans-serif;max-width:calc(100vw - 16px)}\n.rt-bar[hidden]{display:none}\n.rt-bar button{border:1px solid transparent;background:transparent;color:#0c4a6e;border-radius:7px;padding:4px 7px;cursor:pointer;font:inherit;white-space:nowrap}\n.rt-bar button:hover{background:#bae6fd;border-color:#7dd3fc}\n.rt-bar .rt-sep{width:1px;background:#bae6fd;margin:2px 2px}\n.rt-bar .rt-danger{color:#b91c1c}\n.os-dlg.rt-dialog{width:min(640px,calc(100vw - 16px))}.os-dlg.rt-dialog .os-dlg-body{overflow-y:auto}\n.rt-dlg{display:flex;flex-direction:column;gap:12px;min-width:0;font:14px system-ui,sans-serif;color:#0c4a6e}\n.slide-text-content .rt-table,.slide-text-content .rt-table *{text-shadow:none}\n.slide-text-content .rt-table td{font-weight:400}\n.rt-tabs{display:flex;gap:4px;padding:3px;border-radius:10px;background:#e0f2fe;align-self:flex-start}\n.rt-tabs button{border:0;border-radius:8px;padding:6px 14px;background:transparent;color:#0369a1;font:700 13px system-ui,sans-serif;cursor:pointer}\n.rt-tabs button.on{background:#fff;box-shadow:0 1px 3px rgba(2,132,199,.3)}\n.rt-row{display:flex;flex-wrap:wrap;gap:10px 16px;align-items:center}\n.rt-row label{display:flex;align-items:center;gap:6px;font-weight:600}\n.rt-row input[type=number],.rt-row input[type=text],.rt-row select{font:14px system-ui,sans-serif;padding:5px 8px;border-radius:7px;border:1px solid #7dd3fc;background:#fff;color:#0c4a6e}\n.rt-row input[type=number]{width:70px}\n.rt-styles{display:flex;flex-wrap:wrap;gap:6px}\n.rt-styles button{border:2px solid transparent;border-radius:9px;padding:3px;background:#fff;cursor:pointer;display:flex;flex-direction:column;align-items:center;gap:2px;font:600 11px system-ui,sans-serif;color:#0c4a6e}\n.rt-styles button.on{border-color:#0284c7}\n.rt-styles .rt-table{margin:0;min-width:0;font-size:9px;box-shadow:none;pointer-events:none}\n.rt-styles .rt-table td,.rt-styles .rt-table th{padding:1px 6px;min-width:0}\n.rt-preview{max-height:220px;overflow:auto;border-radius:10px;border:1px dashed #7dd3fc;padding:6px;background:#f8fafc}\n.rt-preview .rt-table{margin:0}\n.rt-note{font-size:12.5px;color:#475569}\n.rt-note.bad{color:#b91c1c}\n"
def injectCss():
    try:
        const a = ((location.pathname.split("/")[1] or location.hostname.split(".")[0]) or "").toLowerCase().replace(regex("[^a-z0-9-]", "g"), "")
        if a and (not document.documentElement.hasAttribute("data-kd-app")):
            document.documentElement.setAttribute("data-kd-app", a)
    except Exception as e:
        # no path
        pass
    if document.getElementById("rt-css"):
        return
    st = document.createElement("style")
    st.id = "rt-css"
    st.textContent = CSS
    document.head.appendChild(st)
# ---------- building a table ----------
# rows: arrays of cells; a cell is text, or { text, style }. opts: { header: true, style: 'auto' }
def fromRows(rows, opts):
    opts = opts or {}
    injectCss()
    t = document.createElement("table")
    t.className = "rt-table rt-" + (opts.style if STYLES.some(lambda s: s.id == opts.style) else "auto")
    width = Math.max(1, *rows.map(lambda r: r.length))
    @arrow
    def _cbbm8m_1(parent, cells, tag):
        tr = document.createElement("tr")
        cfor let c = 0; c < width; c += 1:
            const cell = cells[c]
            const td = document.createElement(tag)
            const text = cell.text if (cell and ((typeof(cell)) == "object")) else cell
            if ((text == undefined) or (text is null)) or (text == ""):
                td.appendChild(document.createElement("br"))
            else:
                td.textContent = String(text)
            if (cell and ((typeof(cell)) == "object")) and cell.style:
                td.setAttribute("style", cell.style)
            tr.appendChild(td)
        parent.appendChild(tr)
    addRow = _cbbm8m_1
    body = rows
    if opts.header and rows.length:
        const head = document.createElement("thead")
        addRow(head, rows[0], "th")
        t.appendChild(head)
        body = rows.slice(1)
    tb = document.createElement("tbody")
    body.forEach(lambda r: addRow(tb, r, "td"))
    if not body.length:
        addRow(tb, [], "td")
    t.appendChild(tb)
    return t
def blank(rows, cols):
    out = []
    cfor let r = 0; r < rows; r += 1:
        out.push(new Array(cols).fill(""))
    return out
# ---------- reading Imbuer ----------
colNum = lambda letters: letters.split("").reduce(lambda n, ch: ((n * 26) + ch.charCodeAt(0)) - 64, 0) - 1
@arrow
def _cbbm8m_2(c):
    s = ""
    c += 1
    while c > 0:
        const m = (c - 1) % 26
        s = String.fromCharCode(65 + m) + s
        c = Math.floor((c - 1) / 26)
    return s
colName = _cbbm8m_2
def parseRef(ref):
    m = regex("^([A-Z]+)(\\d+)$", "").exec(String(ref).toUpperCase())
    return {"c": colNum(m[1]), "r": +m[2]} if m else None
def usedArea(sheet):
    r1 = 0
    c1 = -1
    r0 = Infinity
    c0 = Infinity
    @arrow
    def _cbbm8m_3(k):
        v = sheet.data[k]
        if ((v == "") or (v is null)) or (v == undefined):
            return
        p = parseRef(k)
        if not p:
            return
        r0 = Math.min(r0, p.r)
        c0 = Math.min(c0, p.c)
        r1 = Math.max(r1, p.r)
        c1 = Math.max(c1, p.c)
    Object.keys(sheet.data or {}).forEach(_cbbm8m_3)
    return None if (c1 < 0) else {"r0": r0, "c0": c0, "r1": r1, "c1": c1}
def parseRange(text):
    m = regex("^\\s*([A-Za-z]+\\d+)\\s*(?::\\s*([A-Za-z]+\\d+))?\\s*$", "").exec(text or "")
    if not m:
        return None
    a = parseRef(m[1])
    b = parseRef(m[2] or m[1])
    return {"r0": Math.min(a.r, b.r), "r1": Math.max(a.r, b.r), "c0": Math.min(a.c, b.c), "c1": Math.max(a.c, b.c)}
# Imbuer's own number formats (a compact copy of imbuer/app.js formatValue)
def fmtGeneral(n):
    if Number.isInteger(n) and (Math.abs(n) < 1e11):
        return String(n)
    abs = Math.abs(n)
    if (abs != 0) and ((abs >= 1e11) or (abs < 1e-9)):
        return n.toExponential(5).replace(regex("\\.?0+e", ""), "E").replace(regex("e", ""), "E")
    s = String(parseFloat(n.toPrecision(10)))
    if s.length > 11:
        s = String(parseFloat(n.toFixed(Math.max(0, (10 - String(Math.trunc(abs)).length) - (1 if (n < 0) else 0)))))
    return s
@arrow
def _cbbm8m_4(s):
    p = s.split(".")
    p[0] = p[0].replace(regex("\\B(?=(\\d{3})+(?!\\d))", "g"), ",")
    return p.join(".")
commas = _cbbm8m_4
def formatValue(v, st, hint):
    if (v is null) or (v == undefined):
        return ""
    if ((typeof(v)) == "object") and ((typeof(v.code)) == "string"):
        return v.code
    if (typeof(v)) == "boolean":
        return "TRUE" if v else "FALSE"
    if (typeof(v)) != "number":
        return String(v)
    fmt = ((st and st.fmt) or hint) or "general"
    dec = st.dec if (st and (st.dec != undefined)) else (0 if (fmt == "percent") else 2)
    abs = Math.abs(v)
    neg = "-" if (v < 0) else ""
    switch fmt:
        case "number":
            return neg + (commas(abs.toFixed(dec)) if (st and st.sep) else abs.toFixed(dec))
        case "currency":
            return (neg + "$") + commas(abs.toFixed(dec))
        case "accounting":
            return (("$ (" + commas(abs.toFixed(dec))) + ")") if (v < 0) else ("$ -" if (v == 0) else ("$ " + commas(v.toFixed(dec))))
        case "percent":
            return (v * 100).toFixed(dec) + "%"
        case "comma":
            return neg + commas(abs.toFixed(dec))
        case "scientific":
            return v.toExponential(dec).replace("e", "E").replace(regex("E(\\d)", ""), "E+$1")
        case "date", "longdate", "datetime", "time":
            js(r"""{
                const d = new Date(Date.UTC(1899, 11, 30) + Math.round(v * 86400000));
                if (isNaN(d.getTime())) return '#####';
                const opts = fmt === 'date' ? { timeZone: 'UTC' } : fmt === 'longdate' ? { timeZone: 'UTC', weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }
                    : fmt === 'time' ? { timeZone: 'UTC', hour: 'numeric', minute: '2-digit', second: '2-digit' } : { timeZone: 'UTC', year: 'numeric', month: 'numeric', day: 'numeric', hour: 'numeric', minute: '2-digit' };
                return fmt === 'time' ? d.toLocaleTimeString('en-US', opts) : fmt === 'date' ? d.toLocaleDateString('en-US', opts) : d.toLocaleString('en-US', opts);
            }""")
        default:
            return fmtGeneral(v)
# the bits of an Imbuer cell style a document can show
def cellCss(st, value):
    if not st:
        return "text-align:right" if ((typeof(value)) == "number") else ""
    out = []
    if st.fill:
        out.push("background:" + st.fill)
    if st.color:
        out.push("color:" + st.color)
    if st.b:
        out.push("font-weight:700")
    if st.i:
        out.push("font-style:italic")
    deco = [st.u and "underline", st.s and "line-through"].filter(Boolean)
    if deco.length:
        out.push("text-decoration:" + deco.join(" "))
    align = (st.align or st.ha) or ("right" if ((typeof(value)) == "number") else "")
    if regex("^(left|center|right)$", "").test(align):
        out.push("text-align:" + align)
    return out.join(";").replace(regex("[<>\"]", "g"), "")
engineP = None
def loadEngine():
    if window.FormulaEngine:
        return Promise.resolve(window.FormulaEngine)
    if not engineP:
        @arrow
        def _cbbm8m_5(resolve):
            s = document.createElement("script")
            s.src = "/imbuer/formula_engine.js"
            s.onload = lambda: resolve(window.FormulaEngine or None)
            @arrow
            def _cbbm8m_6():
                engineP = None
                resolve(None)
            s.onerror = _cbbm8m_6
            document.head.appendChild(s)
        engineP = new Promise(_cbbm8m_5)
    return engineP
def savedBook():
    try:
        const b = JSON.parse(localStorage.getItem("imbuer-book-v2") or "null")
        if (b and Array.isArray(b.sheets)) and b.sheets.some(lambda s: usedArea(s)):
            return b
    except Exception as e:
        pass
    return None
# A .ks file (Imbuer workbook), or a classic one ({ data, styles } or a bare cell map)
def bookFromKs(text, name):
    p = JSON.parse(text)
    if ((p and (p.imbuer == 2)) and p.book) and Array.isArray(p.book.sheets):
        return p.book
    data = p.data if ((p and p.data) and ((typeof(p.data)) == "object")) else p
    if (not data) or ((typeof(data)) != "object"):
        raise new Error("not a workbook")
    clean = {}
    @arrow
    def _cbbm8m_7(k):
        if regex("^[A-Z]+\\d+$", "").test(k):
            clean[k] = String(data[k])
    Object.keys(data).forEach(_cbbm8m_7)
    return {"name": name, "sheets": [{"name": name or "Sheet1", "data": clean, "styles": {}}]}
def parseDelimited(text, delim):
    rows = []
    row = []
    cell = ""
    q = False
    cfor let i = 0; i < text.length; i += 1:
        const ch = text[i]
        if q:
            if (ch == "\"") and (text[i + 1] == "\""):
                cell += "\""
                i += 1
            elif ch == "\"":
                q = False
            else:
                cell += ch
        elif (ch == "\"") and (cell == ""):
            q = True
        elif ch == delim:
            row.push(cell)
            cell = ""
        elif (ch == "\n") or (ch == "\r"):
            if (ch == "\r") and (text[i + 1] == "\n"):
                i += 1
            row.push(cell)
            rows.push(row)
            row = []
            cell = ""
        else:
            cell += ch
    if (cell != "") or row.length:
        row.push(cell)
        rows.push(row)
    while rows.length and rows[rows.length - 1].every(lambda c: c == ""):
        rows.pop()
    return rows
# one sheet (or a range of it) as rows of { text, style }, with formulas worked out
def sheetRows(book, si, rangeText, keepLook, engine):
    sheet = book.sheets[si]
    area = parseRange(rangeText) if (rangeText and rangeText.trim()) else usedArea(sheet)
    if not area:
        return {"rows": [], "error": "That range does not look right: try something like A1:D10!" if (rangeText and rangeText.trim()) else "That sheet is empty!"}
    if (((area.r1 - area.r0) + 1) * ((area.c1 - area.c0) + 1)) > 5000:
        return {"rows": [], "error": "That is a lot of cells: pick a range with up to 5,000!"}
    values = None
    hints = None
    if engine:
        try:
            const calc = engine.evaluateWorkbook(book.sheets.map(lambda s: {"name": s.name, "data": s.data or {}, "rows": s.rows or 100, "cols": s.cols or 26}))
            values = calc.values[si] or {}
            hints = (calc.hints or [])[si] or {}
        except Exception as e:
            values = None
    rows = []
    cfor let r = area.r0; r <= area.r1; r += 1:
        const row = []
        cfor let c = area.c0; c <= area.c1; c += 1:
            const id = colName(c) + r
            const raw = (sheet.data or {})[id]
            const st = (sheet.styles or {})[id]
            let v = "" if (raw == undefined) else raw
            if (values and (raw != undefined)) and (raw != ""):
                v = String(raw).replace(regex("^'", ""), "") if (st and (st.fmt == "text")) else formatValue(raw if (values[id] == undefined) else values[id], st, hints and hints[id])
            row.push({"text": v, "style": cellCss(st, values[id] if values else None)} if keepLook else v)
        rows.push(row)
    return {"rows": rows, "area": (((colName(area.c0) + area.r0) + ":") + colName(area.c1)) + area.r1, "formulas": not (not values)}
# ---------- the Insert Table dialog ----------
def styleButtons(pick, current):
    wrap = document.createElement("div")
    wrap.className = "rt-styles"
    @arrow
    def _cbbm8m_8(s):
        b = document.createElement("button")
        b.type = "button"
        b.dataset.style = s.id
        b.className = "on" if (s.id == current) else ""
        b.title = s.name
        b.appendChild(fromRows([["A", "B"], ["1", "2"], ["3", "4"]], {"header": True, "style": s.id}))
        b.appendChild(document.createTextNode(s.name))
        @arrow
        def _cbbm8m_9():
            wrap.querySelectorAll("button").forEach(lambda x: x.classList.toggle("on", x == b))
            pick(s.id)
        b.addEventListener("click", _cbbm8m_9)
        wrap.appendChild(b)
    STYLES.forEach(_cbbm8m_8)
    return wrap
def open(opts):
    opts = opts or {}
    injectCss()
    OS = window.OfficeShell
    state = {"mode": "new", "style": opts.style or "auto", "rows": 3, "cols": 3, "header": True, "imp": None, "impHeader": True, "keepLook": True}
    body = document.createElement("div")
    body.className = "rt-dlg"
    body.innerHTML = ((((((((("<div class=\"rt-tabs\"><button type=\"button\" data-mode=\"new\" class=\"on\">New table</button><button type=\"button\" data-mode=\"imbuer\">From Imbuer</button></div>" + "<div class=\"rt-pane\" data-pane=\"new\"><div class=\"rt-row\">") + "<label>Rows <input type=\"number\" min=\"1\" max=\"60\" value=\"3\" data-k=\"rows\"></label>") + "<label>Columns <input type=\"number\" min=\"1\" max=\"15\" value=\"3\" data-k=\"cols\"></label>") + "<label><input type=\"checkbox\" checked data-k=\"header\"> Header row</label></div></div>") + "<div class=\"rt-pane\" data-pane=\"imbuer\" hidden>") + "<div class=\"rt-row\"><label>From <select data-k=\"source\"></select></label><input type=\"file\" accept=\".ks,.json,.csv,.tsv,.txt\" hidden data-k=\"file\"></div>") + "<div class=\"rt-row\"><label>Sheet <select data-k=\"sheet\"></select></label><label>Range <input type=\"text\" placeholder=\"all used cells\" size=\"10\" data-k=\"range\"></label></div>") + "<div class=\"rt-row\"><label><input type=\"checkbox\" checked data-k=\"impHeader\"> First row is a header</label><label><input type=\"checkbox\" checked data-k=\"keepLook\"> Keep Imbuer's bold, colors and alignment</label></div>") + "<div class=\"rt-note\" data-k=\"note\"></div><div class=\"rt-preview\" data-k=\"preview\"></div></div>") + "<div><div class=\"rt-note\" style=\"margin-bottom:6px\">Style</div></div>"
    q = lambda k: body.querySelector(("[data-k=\"" + k) + "\"]")
    @arrow
    def _cbbm8m_10(s):
        state.style = s
        refresh()
    body.lastElementChild.appendChild(styleButtons(_cbbm8m_10, state.style))
    @arrow
    def _cbbm8m_13(b):
        @arrow
        def _cbbm8m_14():
            state.mode = b.dataset.mode
            body.querySelectorAll(".rt-tabs button").forEach(lambda x: x.classList.toggle("on", x == b))
            @arrow
            def _cbbm8m_15(p):
                p.hidden = p.dataset.pane != state.mode
            body.querySelectorAll(".rt-pane").forEach(_cbbm8m_15)
            if (state.mode == "imbuer") and (not state.imp):
                loadSource()
        return b.addEventListener("click", _cbbm8m_14)
    body.querySelectorAll(".rt-tabs button").forEach(_cbbm8m_13)
    @arrow
    def _cbbm8m_17(k):
        @arrow
        def _cbbm8m_18():
            state[k] = Math.max(1, Math.min(60 if (k == "rows") else 15, parseInt(q(k).value, 10) or 1))
        return q(k).addEventListener("input", _cbbm8m_18)
    ["rows", "cols"].forEach(_cbbm8m_17)
    @arrow
    def _cbbm8m_19():
        state.header = q("header").checked
    q("header").addEventListener("change", _cbbm8m_19)
    @arrow
    def _cbbm8m_20():
        state.impHeader = q("impHeader").checked
        refresh()
    q("impHeader").addEventListener("change", _cbbm8m_20)
    @arrow
    def _cbbm8m_21():
        state.keepLook = q("keepLook").checked
        refresh()
    q("keepLook").addEventListener("change", _cbbm8m_21)
    q("range").addEventListener("input", refresh)
    @arrow
    def _cbbm8m_22():
        q("range").value = ""
        refresh()
    q("sheet").addEventListener("change", _cbbm8m_22)
    # where the Imbuer table comes from: this browser's workbook, or a file
    book = savedBook()
    src = q("source")
    src.innerHTML = ((("<option value=\"saved\">Your Imbuer workbook (" + esc(book.name or "Book1")) + ")</option>") if book else "") + "<option value=\"file\">A file (.ks, .csv, .tsv)…</option>"
    src.addEventListener("change", loadSource)
    @arrow
    def _cbbm8m_23():
        f = q("file").files[0]
        if not f:
            return
        reader = new FileReader()
        @arrow
        def _cbbm8m_24():
            text = String(reader.result or "")
            name = f.name.replace(regex("\\.[^.]+$", ""), "")
            try:
                if regex("\\.(csv|tsv|txt)$", "i").test(f.name):
                    const delim = "\t" if (regex("\\.tsv$", "i").test(f.name) or (text.includes("\t") and (not text.split("\n")[0].includes(",")))) else ","
                    const rows = parseDelimited(text, delim)
                    const data = {}
                    @arrow
                    def _cbbm8m_26(r, ri):
                        @arrow
                        def _cbbm8m_27(v, ci):
                            if v != "":
                                data[colName(ci) + (ri + 1)] = v
                        return r.forEach(_cbbm8m_27)
                    rows.forEach(_cbbm8m_26)
                    setBook({"name": name, "sheets": [{"name": name, "data": data, "styles": {}}]}, f.name)
                else:
                    setBook(bookFromKs(text, name), f.name)
            except Exception as e:
                note("That file is not a workbook Imbuer can read!", True)
        reader.onload = _cbbm8m_24
        reader.readAsText(f)
    q("file").addEventListener("change", _cbbm8m_23)
    def setBook(b, label):
        state.imp = b
        q("sheet").innerHTML = b.sheets.map(lambda s, i: ((((("<option value=\"" + i) + "\"") + (" selected" if (i == (b.active | 0)) else "")) + ">") + esc(s.name or ("Sheet" + (i + 1)))) + "</option>").join("")
        if label:
            note(("Opened " + label) + "!")
        refresh()
    def loadSource():
        if (src.value == "saved") and book:
            setBook(book)
        else:
            state.imp = None
            q("preview").innerHTML = ""
            note("Pick a file to take a table from!")
            q("file").click()
    def note(text, bad):
        n = q("note")
        n.textContent = text
        n.classList.toggle("bad", not (not bad))
    last = None
    def refresh():
        if not state.imp:
            return
        @arrow
        def _cbbm8m_28(engine):
            res = sheetRows(state.imp, (+q("sheet").value) or 0, q("range").value, state.keepLook, engine)
            last = res
            pv = q("preview")
            pv.innerHTML = ""
            if res.error:
                note(res.error, True)
                return
            note((((("Cells " + res.area) + " (") + res.rows.length) + " rows)") + (", with formulas worked out!" if engine else "! (Formulas show as written: Imbuer's formula engine did not load.)"))
            pv.appendChild(fromRows(res.rows.slice(0, 12), {"header": state.impHeader, "style": state.style}))
        loadEngine().then(_cbbm8m_28)
    if not book:
        note("No Imbuer workbook is saved in this browser yet, so pick a file!")
    @arrow
    def _cbbm8m_29():
        if state.mode == "new":
            const rows = blank(state.rows, state.cols)
            if state.header:
                rows[0] = rows[0].map(lambda _, i: "Column " + (i + 1))
            return fromRows(rows, {"header": state.header, "style": state.style})
        if ((not last) or last.error) or (not last.rows.length):
            return None
        return fromRows(last.rows, {"header": state.impHeader, "style": state.style})
    build = _cbbm8m_29
    @arrow
    def _cbbm8m_30(table):
        if table and ((typeof(opts.onInsert)) == "function"):
            opts.onInsert(table)
    finish = _cbbm8m_30
    if OS and OS.dialog:
        OS.dialog("Insert Table", body, [{"label": "Cancel", "value": None}, {"label": "Insert", "primary": True, "value": lambda: build()}], {"cls": "rt-dialog"}).then(finish)
    else:
        # a page without the shared shell: a plain modal
        const back = document.createElement("div")
        back.style.cssText = "position:fixed;inset:0;z-index:2147480001;background:rgba(15,40,70,.35);display:grid;place-items:center;padding:16px"
        const box = document.createElement("div")
        box.style.cssText = "background:#fff;border-radius:14px;padding:16px;max-height:90vh;overflow:auto;box-shadow:0 20px 50px rgba(0,0,0,.3)"
        box.innerHTML = "<b style=\"font:700 16px system-ui;color:#0c4a6e\">Insert Table</b>"
        box.appendChild(body)
        const foot = document.createElement("div")
        foot.style.cssText = "display:flex;justify-content:flex-end;gap:8px;margin-top:12px"
        foot.innerHTML = "<button type=\"button\">Cancel</button><button type=\"button\">Insert</button>"
        foot.children[0].onclick = lambda: back.remove()
        @arrow
        def _cbbm8m_31():
            t = build()
            back.remove()
            finish(t)
        foot.children[1].onclick = _cbbm8m_31
        box.appendChild(foot)
        back.appendChild(box)
        document.body.appendChild(back)
# ---------- editing tables: the floating toolbar, and Tab between cells ----------
def attach(root, opts):
    opts = opts or {}
    if (not root) or root.dataset.rtAttached:
        return
    root.dataset.rtAttached = "1"
    injectCss()
    bar = document.createElement("div")
    bar.className = "rt-bar"
    bar.hidden = True
    BTN = [["rowAbove", "↑ Row", "Add a row above"], ["rowBelow", "↓ Row", "Add a row below"], ["colLeft", "← Column", "Add a column to the left"], ["colRight", "→ Column", "Add a column to the right"], ["sep"], ["delRow", "✕ Row", "Delete this row", 1], ["delCol", "✕ Column", "Delete this column", 1], ["sep"], ["header", "Header", "Turn the header row on or off"], ["style", "Style ▾", "Change the table style"], ["sep"], ["delTable", "Delete table", "Delete the whole table", 1]]
    bar.innerHTML = BTN.map(lambda b: "<span class=\"rt-sep\"></span>" if (b[0] == "sep") else (((((((("<button type=\"button\" data-act=\"" + b[0]) + "\" title=\"") + b[2]) + "\"") + (" class=\"rt-danger\"" if b[3] else "")) + ">") + b[1]) + "</button>")).join("")
    document.body.appendChild(bar)
    cell = None
    tableOf = lambda c: c and c.closest("table")
    editable = lambda t: opts.editable(t) if opts.editable else True
    def cellAt(node):
        el = node and (node if (node.nodeType == 1) else node.parentElement)
        c = (el and el.closest) and el.closest("td, th")
        return c if ((c and root.contains(c)) and editable(c.closest("table"))) else None
    def place():
        t = tableOf(cell)
        if (not t) or (not t.isConnected):
            bar.hidden = True
            return
        r = t.getBoundingClientRect()
        bar.hidden = False
        top = (r.top - bar.offsetHeight) - 6
        bar.style.top = Math.max(4, (r.bottom + 6) if (top < 4) else top) + "px"
        bar.style.left = Math.max(4, Math.min((window.innerWidth - bar.offsetWidth) - 4, r.left)) + "px"
    def track():
        sel = window.getSelection()
        c = cellAt(sel.anchorNode) if (sel and sel.rangeCount) else None
        if c:
            cell = c
            place()
        elif not bar.contains(document.activeElement):
            cell = None
            bar.hidden = True
    document.addEventListener("selectionchange", track)
    root.addEventListener("click", track)
    @arrow
    def _cbbm8m_32():
        if not bar.hidden:
            place()
    window.addEventListener("scroll", _cbbm8m_32, True)
    @arrow
    def _cbbm8m_33():
        if not bar.hidden:
            place()
    window.addEventListener("resize", _cbbm8m_33)
    @arrow
    def _cbbm8m_34(t):
        host = t if (t and t.isConnected) else root
        host.dispatchEvent(new Event("input", {"bubbles": True}))
        if (typeof(opts.onChange)) == "function":
            opts.onChange()
    changed = _cbbm8m_34
    @arrow
    def _cbbm8m_35(like, tag):
        c = document.createElement(tag or like.tagName.toLowerCase())
        if like.hasAttribute("contenteditable"):
            c.setAttribute("contenteditable", like.getAttribute("contenteditable"))
        c.appendChild(document.createElement("br"))
        return c
    newCell = _cbbm8m_35
    @arrow
    def _cbbm8m_36(c):
        if not c:
            return
        try:
            if c.getAttribute("contenteditable") == "true":
                c.focus({"preventScroll": True})
            const r = document.createRange()
            r.selectNodeContents(c)
            r.collapse(False)
            const s = window.getSelection()
            s.removeAllRanges()
            s.addRange(r)
        except Exception as e:
            pass
        cell = c
    focusCell = _cbbm8m_36
    colIndex = lambda c: Array.prototype.indexOf.call(c.parentNode.children, c)
    def act(name):
        t = tableOf(cell)
        if not t:
            return
        tr = cell.parentNode
        ci = colIndex(cell)
        rowsAll = Array.from(t.rows)
        if (name == "rowAbove") or (name == "rowBelow"):
            const like = ((t.tBodies[0] and t.tBodies[0].rows[0]) or tr) if (tr.parentNode.tagName == "THEAD") else tr
            const fresh = document.createElement("tr")
            Array.from(like.children).forEach(lambda c: fresh.appendChild(newCell(c, "td")))
            if tr.parentNode.tagName == "THEAD":
                const tb = t.tBodies[0] or t.appendChild(document.createElement("tbody"))
                tb.insertBefore(fresh, tb.firstChild)
            elif name == "rowAbove":
                tr.before(fresh)
            else:
                tr.after(fresh)
            focusCell(fresh.children[Math.min(ci, fresh.children.length - 1)])
        elif (name == "colLeft") or (name == "colRight"):
            if rowsAll[0] and (rowsAll[0].children.length >= 20):
                return
            @arrow
            def _cbbm8m_37(row):
                ref = row.children[Math.min(ci, row.children.length - 1)]
                c = newCell(ref)
                if name == "colLeft":
                    ref.before(c)
                else:
                    ref.after(c)
            rowsAll.forEach(_cbbm8m_37)
            focusCell(tr.children[ci if (name == "colLeft") else (ci + 1)])
        elif name == "delRow":
            if rowsAll.length <= 1:
                return act("delTable")
            const next = tr.nextElementSibling or tr.previousElementSibling
            const sect = tr.parentNode
            tr.remove()
            if not sect.rows.length:
                sect.remove()
            focusCell(next.children[Math.min(ci, next.children.length - 1)] if next else (t.rows[0] and t.rows[0].children[0]))
        elif name == "delCol":
            if tr.children.length <= 1:
                return act("delTable")
            @arrow
            def _cbbm8m_38(row):
                if row.children[ci]:
                    row.children[ci].remove()
            rowsAll.forEach(_cbbm8m_38)
            focusCell(tr.children[Math.min(ci, tr.children.length - 1)])
        elif name == "header":
            const head = t.tHead
            if head:
                # the header row becomes an ordinary first row
                const row = head.rows[0]
                const tb = t.tBodies[0] or t.appendChild(document.createElement("tbody"))
                @arrow
                def _cbbm8m_39(th):
                    td = document.createElement("td")
                    Array.from(th.attributes).forEach(lambda a: td.setAttribute(a.name, a.value))
                    while th.firstChild:
                        td.appendChild(th.firstChild)
                    th.replaceWith(td)
                Array.from(row.children).forEach(_cbbm8m_39)
                tb.insertBefore(row, tb.firstChild)
                head.remove()
            else:
                const row = t.rows[0]
                const th = document.createElement("thead")
                @arrow
                def _cbbm8m_40(td):
                    h = document.createElement("th")
                    Array.from(td.attributes).forEach(lambda a: h.setAttribute(a.name, a.value))
                    while td.firstChild:
                        h.appendChild(td.firstChild)
                    td.replaceWith(h)
                Array.from(row.children).forEach(_cbbm8m_40)
                th.appendChild(row)
                t.insertBefore(th, t.firstChild)
                if (not t.tBodies[0]) or (not t.tBodies[0].rows.length):
                    const tb = t.tBodies[0] or t.appendChild(document.createElement("tbody"))
                    const r2 = document.createElement("tr")
                    Array.from(row.children).forEach(lambda c: r2.appendChild(newCell(c, "td")))
                    tb.appendChild(r2)
            focusCell(t.rows[0].children[0])
        elif name == "delTable":
            const after = t.nextElementSibling
            t.remove()
            cell = None
            bar.hidden = True
            if after:
                focusCell(after)
            changed(root)
            return
        changed(t)
        place()
    bar.addEventListener("mousedown", lambda e: e.preventDefault())
    @arrow
    def _cbbm8m_41(e):
        b = e.target.closest("button")
        if not b:
            return
        e.stopPropagation()
        if b.dataset.act == "style":
            const t = tableOf(cell)
            if not t:
                return
            const items = STYLES.map(lambda s: {"label": ("✓ " if t.classList.contains("rt-" + s.id) else "") + s.name, "run": lambda: setStyle(t, s.id)})
            if window.OfficeShell and window.OfficeShell.openMenu:
                window.OfficeShell.openMenu(b, items)
            else:
                const cur = STYLES.findIndex(lambda s: t.classList.contains("rt-" + s.id))
                setStyle(t, STYLES[(cur + 1) % STYLES.length].id)
            return
        act(b.dataset.act)
    bar.addEventListener("click", _cbbm8m_41)
    def setStyle(t, id):
        STYLES.forEach(lambda s: t.classList.remove("rt-" + s.id))
        t.classList.add("rt-table", "rt-" + id)
        changed(t)
    # Tab and Shift+Tab hop between cells (Tab in the last cell adds a row)
    @arrow
    def _cbbm8m_42(e):
        if (((e.key != "Tab") or e.ctrlKey) or e.metaKey) or e.altKey:
            return
        sel = window.getSelection()
        c = cellAt(sel.anchorNode) if (sel and sel.rangeCount) else None
        if not c:
            return
        e.preventDefault()
        e.stopImmediatePropagation()
        all = Array.from(c.closest("table").querySelectorAll("th, td"))
        i = all.indexOf(c)
        if e.shiftKey:
            if i > 0:
                focusCell(all[i - 1])
            return
        if i < (all.length - 1):
            focusCell(all[i + 1])
            return
        cell = c
        act("rowBelow")
        focusCell(c.parentNode.nextElementSibling.children[0])
    document.addEventListener("keydown", _cbbm8m_42, True)
# ---------- Writeout and Bitbook: a table goes in as its own block, right after the caret's line ----------
def insertIntoEditor(canvas):
    if not canvas:
        return
    range = None
    try:
        const sel = window.getSelection()
        if sel.rangeCount and canvas.contains(sel.anchorNode):
            range = sel.getRangeAt(0).cloneRange()
    except Exception as e:
        pass
    @arrow
    def _cbbm8m_43(table):
        box = None
        if range and canvas.contains(range.startContainer):
            let n = range.startContainer
            while n and (n.parentNode != canvas):
                n = n.parentNode
            box = n if (n and (n.nodeType == 1)) else None
        editable = not (not canvas.querySelector(":scope > [contenteditable=\"true\"]"))
        if ((box and regex("^(DIV|P)$", "").test(box.tagName)) and (not (box.textContent or "").replace(regex("[\\s​]", "g"), ""))) and (not box.querySelector("img, table, [contenteditable=\"false\"]")):
            box.replaceWith(table)
        elif box:
            box.after(table)
        else:
            canvas.appendChild(table)
        if (not table.nextElementSibling) or (table.nextElementSibling.tagName == "TABLE"):
            const d = document.createElement("div")
            if editable:
                d.setAttribute("contenteditable", "true")
            d.appendChild(document.createElement("br"))
            table.after(d)
        canvas.dispatchEvent(new Event("input", {"bubbles": True}))
        try:
            if (typeof(window.autoSaveCanvasContent)) == "function":
                window.autoSaveCanvasContent()
        except Exception as e:
            pass
        # the caret goes into the first cell, ready to type (after the editor has made the cells editable);
        # a label already in it (Column 1) is selected, so typing replaces it
        @arrow
        def _cbbm8m_44():
            first = table.querySelector("th, td")
            if not first:
                return
            try:
                if first.getAttribute("contenteditable") == "true":
                    first.focus()
                else:
                    canvas.focus()
                const r = document.createRange()
                r.selectNodeContents(first)
                if not (first.textContent or "").trim():
                    r.collapse(True)
                const s = window.getSelection()
                s.removeAllRanges()
                s.addRange(r)
            except Exception as e:
                pass
            try:
                table.scrollIntoView({"block": "nearest", "behavior": "smooth"})
            except Exception as e:
                pass
        setTimeout(_cbbm8m_44, 60)
        try:
            if window.OfficeShell:
                window.OfficeShell.toast("Table added! Tab hops between cells, and the bar above it adds rows and columns!")
        except Exception as e:
            pass
    open({"onInsert": _cbbm8m_43})
window.RadiiTable = {"open": open, "attach": attach, "insertIntoEditor": insertIntoEditor, "fromRows": fromRows, "STYLES": STYLES, "injectCss": injectCss, "parseDelimited": parseDelimited}
if document.head:
    injectCss()
# Writeout and Bitbook: every table in the document gets the toolbar
@arrow
def _cbbm8m_45():
    c = document.getElementById("wysiwyg-canvas")
    if c:
        attach(c)
startEditor = _cbbm8m_45
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", startEditor)
else:
    startEditor()
