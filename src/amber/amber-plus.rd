# radix: js wrap
# =====================================================================
# Amber Plus! What PowerPoint, Keynote and LibreOffice Impress have that Amber didn't:
# Charts           column, bar, line, area, pie and donut charts from a little table of numbers (double-click to edit)
# Presenter View   a second window with your notes, the next slide, a timer and Previous / Next buttons
# Pen & Laser      draw on the slide while you present (L laser, D pen, H highlighter, E erase)
# Format Painter   copy how one object looks and paint it onto another
# Line Spacing     tighter or looser lines for a text box
# Footer           footer text, slide numbers and the date on every slide at once
# Charts are ordinary text boxes that hold an SVG picture, so they save, export, animate and show like everything else!
# =====================================================================
js("'use strict'")
if ((not window.OfficeShell) or ((typeof(slides)) == "undefined")) or (not window.AmberShow):
    return
OS = window.OfficeShell
SHOW = window.AmberShow
def _cbxuak_1(m):
    try:
        OS.toast(m)
    except Exception as e:
        pass
toast = _cbxuak_1
def _cbxuak_2(s):
    def _cbxuak_3(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbxuak_3)
esc = _cbxuak_2
def _cbxuak_4():
    return slides[activeSlideIndex]
slide = _cbxuak_4
def _cbxuak_5():
    def _cbxuak_6(e):
        return e.id == activeElementId
    def _cbxuak_7(e):
        return e.id == activeElementId
    return (slide().elements.find(_cbxuak_7) or None) if activeElementId else None
activeEl = _cbxuak_5
def _cbxuak_8():
    try:
        renderThumbnails()
        renderActiveSlide()
        OS.sync()
    except Exception as e:
        pass
    try:
        if (typeof(amberQueueSave)) == "function":
            amberQueueSave()
    except Exception as e:
        pass
redraw = _cbxuak_8
def _cbxuak_9(p):
    return (((p + "-") + Date.now().toString(36)) + "-") + Math.random().toString(36).slice(2, 7)
uid = _cbxuak_9
css = document.createElement("style")
css.textContent = [".am-pdlg label{display:block;font-size:12px;font-weight:700;margin:8px 0 3px;color:#7c2d12}", ".am-pdlg input[type=text],.am-pdlg select,.am-pdlg textarea{width:100%;box-sizing:border-box;font:inherit;font-size:13px;padding:6px 8px;border-radius:8px;border:1px solid rgba(217,119,6,.5);background:#fff;color:#431407}", ".am-pdlg textarea{font-family:ui-monospace,Menlo,monospace;font-size:12px}", ".am-pdlg .row{display:flex;gap:8px}.am-pdlg .row>*{flex:1}", ".am-pdlg .chk{display:flex;gap:6px;align-items:center;font-weight:600}", ".am-pdlg .prev{margin-top:10px;border-radius:12px;background:linear-gradient(135deg,#fbbf24,#d97706);padding:8px;display:flex;justify-content:center}", ".am-pdlg .prev svg{width:100%;max-width:340px;height:auto;display:block}", ".am-pdlg .note{font-size:11px;color:#92400e;margin-top:6px}", "body.am-painting #slide-canvas{cursor:copy}", ".as-ink{position:absolute;inset:0;z-index:20;pointer-events:none;width:100%;height:100%}", ".amber-show.as-tool .as-ink{pointer-events:auto}", ".amber-show.as-tool-laser,.amber-show.as-tool-laser *{cursor:none!important}", ".amber-show.as-tool-pen .as-ink,.amber-show.as-tool-hl .as-ink{cursor:crosshair}", ".as-laser{position:absolute;z-index:21;width:22px;height:22px;margin:-11px 0 0 -11px;border-radius:50%;pointer-events:none;background:radial-gradient(circle,#fff 0 18%,#ff2d2d 30%,rgba(255,45,45,.55) 55%,rgba(255,45,45,0) 72%);box-shadow:0 0 18px 6px rgba(255,45,45,.55);display:none}", ".as-hud button.as-tl{font-size:14px}.as-hud button.as-tl.on{outline:3px solid #0ea5e9;outline-offset:1px}", ".as-hud button.as-pv{width:auto;border-radius:16px;padding:0 10px;font-size:12px}"].join("\n")
document.head.appendChild(css)
# ==================================================================
# CHARTS
# ==================================================================
PALETTES = {"amber": ["#f59e0b", "#0ea5e9", "#22c55e", "#a855f7", "#ef4444", "#14b8a6", "#ec4899", "#64748b"], "poolside": ["#06b6d4", "#f97316", "#0284c7", "#fb923c", "#22d3ee", "#ea580c", "#0e7490", "#fdba74"], "forest": ["#16a34a", "#84cc16", "#0d9488", "#ca8a04", "#15803d", "#65a30d", "#0f766e", "#a16207"], "berry": ["#db2777", "#9333ea", "#e11d48", "#7c3aed", "#f472b6", "#c026d3", "#be123c", "#a78bfa"]}
SAMPLE = "Month, Sales, Costs\nJan, 12, 8\nFeb, 19, 11\nMar, 15, 9\nApr, 24, 13\nMay, 30, 15"
TYPES = {"column": "Column", "bar": "Bar (sideways)", "line": "Line", "area": "Area", "pie": "Pie", "donut": "Donut"}
def parseTable(text):
    def _cbxuak_10(l):
        def _cbxuak_11(c):
            return c.trim()
        return l.split(regex("[,\\t;]", "")).map(_cbxuak_11)
    def _cbxuak_12(r):
        return r.some(Boolean)
    rows = String(text or "").split(regex("\\r?\\n", "")).map(_cbxuak_10).filter(_cbxuak_12)
    if (rows.length < 2) or (rows[0].length < 2):
        return None
    head = rows[0]
    body = rows.slice(1)
    def _cbxuak_13(n, i):
        def _cbxuak_14(r):
            v = parseFloat(String(r[i + 1] or "").replace(regex("[^0-9.\\-eE]", "g"), ""))
            return v if isFinite(v) else 0
        return {"name": n or ("Series " + (i + 1)), "values": body.map(_cbxuak_14)}
    series = head.slice(1).map(_cbxuak_13)
    def _cbxuak_15(r):
        return r[0] or ""
    return {"labels": body.map(_cbxuak_15), "series": series}
def niceStep(range):
    raw = range / 4
    mag = Math.pow(10, Math.floor(Math.log10(raw or 1)))
    n = raw / mag
    return (1 if (n <= 1) else (2 if (n <= 2) else (2.5 if (n <= 2.5) else (5 if (n <= 5) else 10)))) * mag
def _cbxuak_16(v):
    a = Math.abs(v)
    return ((+(v / 1e6).toFixed(1)) + "M") if (a >= 1e6) else (((+(v / 1e3).toFixed(1)) + "k") if (a >= 1e4) else String(+v.toFixed(2)))
fmt = _cbxuak_16
def _cbxuak_17(s, n):
    s = String(s)
    return (s.slice(0, n - 1) + "…") if (s.length > n) else s
clip = _cbxuak_17
def chartSvg(spec):
    W = 480
    H = 270
    cols = PALETTES[spec.palette] or PALETTES.amber
    data = spec.series
    labels = spec.labels
    type = spec.type
    pie = (type == "pie") or (type == "donut")
    def _cbxuak_18(l, i):
        return [l, cols[i % cols.length]]
    def _cbxuak_19(s, i):
        return [s.name, cols[i % cols.length]]
    legendItems = labels.map(_cbxuak_18) if pie else data.map(_cbxuak_19)
    showLegend = spec.legend and (pie or (data.length > 1))
    top = 42 if spec.title else 18
    bottom = (H - 34) if showLegend else (H - 12)
    o = ((((("<svg xmlns=\"http://www.w3.org/2000/svg\" class=\"am-chart\" viewBox=\"0 0 " + W) + " ") + H) + "\" preserveAspectRatio=\"xMidYMid meet\" style=\"width:100%;height:100%;display:block\" data-chart=\"") + esc(JSON.stringify(spec))) + "\" font-family=\"system-ui,sans-serif\">"
    o += ((("<rect x=\"1\" y=\"1\" width=\"" + (W - 2)) + "\" height=\"") + (H - 2)) + "\" rx=\"14\" fill=\"rgba(255,255,255,0.94)\" stroke=\"rgba(0,0,0,0.12)\"/>"
    if spec.title:
        o += ((("<text x=\"" + (W / 2)) + "\" y=\"27\" text-anchor=\"middle\" font-size=\"16\" font-weight=\"800\" fill=\"#1e293b\">") + esc(clip(spec.title, 48))) + "</text>"
    if pie:
        def _cbxuak_20(v):
            return Math.max(0, v)
        def _cbxuak_21(a, b):
            return a + b
        const vals = data[0].values.map(_cbxuak_20)
        const tot = vals.reduce(_cbxuak_21, 0) or 1
        const cx = W / 2
        const cy = ((top + bottom) / 2) + 2
        const R = (Math.min(bottom - top, W - 40) / 2) - 2
        const r0 = (R * 0.56) if (type == "donut") else 0
        let a0 = (-Math.PI) / 2
        def _cbxuak_22(v, i):
            fr = v / tot
            if fr <= 0:
                return
            a1 = a0 + ((fr * Math.PI) * 2)
            big = 1 if (fr > 0.5) else 0
            def _cbxuak_23(r, a):
                return ((cx + (r * Math.cos(a))).toFixed(2) + " ") + (cy + (r * Math.sin(a))).toFixed(2)
            p = _cbxuak_23
            let d
            if fr >= 0.9999:
                d = (((((((((((((("M" + p(R, 0)) + "A") + R) + " ") + R) + " 0 1 1 ") + p(R, Math.PI)) + "A") + R) + " ") + R) + " 0 1 1 ") + p(R, 0)) + (((((((((((((("M" + p(r0, 0)) + "A") + r0) + " ") + r0) + " 0 1 0 ") + p(r0, Math.PI)) + "A") + r0) + " ") + r0) + " 0 1 0 ") + p(r0, 0)) if r0 else "")) + "Z"
            else:
                d = (((((((((("M" + p(R, a0)) + "A") + R) + " ") + R) + " 0 ") + big) + " 1 ") + p(R, a1)) + (((((((((("L" + p(r0, a1)) + "A") + r0) + " ") + r0) + " 0 ") + big) + " 0 ") + p(r0, a0)) if r0 else ((("L" + cx) + " ") + cy))) + "Z"
            o += ((("<path d=\"" + d) + "\" fill=\"") + cols[i % cols.length]) + "\" fill-rule=\"evenodd\" stroke=\"#fff\" stroke-width=\"2\"/>"
            if fr > 0.06:
                const m = (a0 + a1) / 2
                const rr = ((R + r0) / 2) if r0 else (R * 0.64)
                o += ((((("<text x=\"" + (cx + (rr * Math.cos(m))).toFixed(1)) + "\" y=\"") + ((cy + (rr * Math.sin(m))) + 4).toFixed(1)) + "\" text-anchor=\"middle\" font-size=\"12\" font-weight=\"800\" fill=\"#fff\" style=\"paint-order:stroke;stroke:rgba(0,0,0,.35);stroke-width:2px\">") + Math.round(fr * 100)) + "%</text>"
            a0 = a1
        vals.forEach(_cbxuak_22)
    else:
        const horiz = type == "bar"
        let mx = 0
        let mn = 0
        def _cbxuak_24(s):
            def _cbxuak_25(v):
                mx = Math.max(mx, v)
                mn = Math.min(mn, v)
            s.values.forEach(_cbxuak_25)
        data.forEach(_cbxuak_24)
        if mx == mn:
            mx = mn + 1
        const step = niceStep(mx - mn)
        mx = Math.ceil(mx / step) * step
        mn = Math.floor(mn / step) * step
        const L = 64 if horiz else 46
        const Rr = W - 18
        const T = top
        const B = bottom - (4 if horiz else 20)
        const px0 = L
        const px1 = Rr
        const py0 = T
        const py1 = B
        def _cbxuak_26(v):
            return (px0 + (((v - mn) / (mx - mn)) * (px1 - px0))) if horiz else (py1 - (((v - mn) / (mx - mn)) * (py1 - py0)))
        const val = _cbxuak_26
        cfor let t = mn; t <= (mx + (step / 1000)); t += step:
            const pos = val(t)
            if horiz:
                o += ((((((((((((("<line x1=\"" + pos) + "\" y1=\"") + py0) + "\" x2=\"") + pos) + "\" y2=\"") + py1) + "\" stroke=\"#e2e8f0\"/><text x=\"") + pos) + "\" y=\"") + (py1 + 14)) + "\" text-anchor=\"middle\" font-size=\"10\" fill=\"#64748b\">") + fmt(t)) + "</text>"
            else:
                o += ((((((((((((("<line x1=\"" + px0) + "\" y1=\"") + pos) + "\" x2=\"") + px1) + "\" y2=\"") + pos) + "\" stroke=\"#e2e8f0\"/><text x=\"") + (px0 - 6)) + "\" y=\"") + (pos + 3.5)) + "\" text-anchor=\"end\" font-size=\"10\" fill=\"#64748b\">") + fmt(t)) + "</text>"
        const n = labels.length
        const band = ((py1 - py0) if horiz else (px1 - px0)) / n
        const zero = val(0)
        def _cbxuak_27(l, i):
            c = (py0 if horiz else px0) + (band * (i + 0.5))
            if horiz:
                o += ((((("<text x=\"" + (px0 - 6)) + "\" y=\"") + (c + 3.5)) + "\" text-anchor=\"end\" font-size=\"10\" fill=\"#475569\">") + esc(clip(l, 9))) + "</text>"
            else:
                o += ((((("<text x=\"" + c) + "\" y=\"") + (py1 + 14)) + "\" text-anchor=\"middle\" font-size=\"10\" fill=\"#475569\">") + esc(clip(l, 12 if (band > 60) else 6))) + "</text>"
        labels.forEach(_cbxuak_27)
        if (type == "column") or (type == "bar"):
            const k = data.length
            const bw = Math.min(40, (band * 0.78) / k)
            def _cbxuak_28(s, si):
                def _cbxuak_29(v, i):
                    c = (((py0 if horiz else px0) + (band * (i + 0.5))) - ((bw * k) / 2)) + (bw * si)
                    p = val(v)
                    col = cols[si % cols.length]
                    if horiz:
                        o += ((((((((("<rect x=\"" + Math.min(p, zero)) + "\" y=\"") + c) + "\" width=\"") + Math.max(1, Math.abs(p - zero))) + "\" height=\"") + (bw - 1)) + "\" rx=\"3\" fill=\"") + col) + "\"/>"
                    else:
                        o += ((((((((("<rect x=\"" + c) + "\" y=\"") + Math.min(p, zero)) + "\" width=\"") + (bw - 1)) + "\" height=\"") + Math.max(1, Math.abs(p - zero))) + "\" rx=\"3\" fill=\"") + col) + "\"/>"
                s.values.forEach(_cbxuak_29)
            data.forEach(_cbxuak_28)
        else:
            def _cbxuak_30(s, si):
                col = cols[si % cols.length]
                def _cbxuak_31(v, i):
                    return [px0 + (band * (i + 0.5)), val(v)]
                pts = s.values.map(_cbxuak_31)
                def _cbxuak_32(p, i):
                    return ((("L" if i else "M") + p[0].toFixed(1)) + " ") + p[1].toFixed(1)
                line = pts.map(_cbxuak_32).join("")
                if type == "area":
                    o += ((((((((((("<path d=\"" + line) + "L") + pts[pts.length - 1][0].toFixed(1)) + " ") + zero) + "L") + pts[0][0].toFixed(1)) + " ") + zero) + "Z\" fill=\"") + col) + "\" fill-opacity=\"0.35\"/>"
                o += ((("<path d=\"" + line) + "\" fill=\"none\" stroke=\"") + col) + "\" stroke-width=\"3\" stroke-linejoin=\"round\" stroke-linecap=\"round\"/>"
                def _cbxuak_33(p):
                    o += ((((("<circle cx=\"" + p[0].toFixed(1)) + "\" cy=\"") + p[1].toFixed(1)) + "\" r=\"3.5\" fill=\"#fff\" stroke=\"") + col) + "\" stroke-width=\"2\"/>"
                pts.forEach(_cbxuak_33)
            data.forEach(_cbxuak_30)
        o += (((((((("<line x1=\"" + zero) + "\" y1=\"") + py0) + "\" x2=\"") + zero) + "\" y2=\"") + py1) + "\" stroke=\"#94a3b8\"/>") if horiz else (((((((("<line x1=\"" + px0) + "\" y1=\"") + zero) + "\" x2=\"") + px1) + "\" y2=\"") + zero) + "\" stroke=\"#94a3b8\"/>")
    if showLegend:
        def _cbxuak_34(it):
            return 26 + (Math.min(it[0].length, 14) * 6)
        def _cbxuak_35(a, b):
            return a + b
        const widths = legendItems.map(_cbxuak_34)
        const tw = widths.reduce(_cbxuak_35, 0)
        let x = Math.max(8, (W - tw) / 2)
        def _cbxuak_36(it, i):
            o += ((((((((((("<rect x=\"" + x) + "\" y=\"") + (H - 25)) + "\" width=\"11\" height=\"11\" rx=\"3\" fill=\"") + it[1]) + "\"/><text x=\"") + (x + 16)) + "\" y=\"") + (H - 15.5)) + "\" font-size=\"11\" fill=\"#334155\">") + esc(clip(it[0], 14))) + "</text>"
            x += widths[i]
        legendItems.forEach(_cbxuak_36)
    return o + "</svg>"
def chartSpecOf(el):
    if ((not el) or ((typeof(el.content)) != "string")) or (el.content.indexOf("am-chart") < 0):
        return None
    d = document.createElement("div")
    d.innerHTML = el.content
    s = d.querySelector("svg.am-chart")
    try:
        return JSON.parse(s.getAttribute("data-chart")) if s else None
    except Exception as e:
        return None
async def chartDialog(existing):
    global activeElementId, editingElementId
    old = chartSpecOf(existing) if existing else None
    sp = old or {"type": "column", "title": "Quarterly Results", "palette": "amber", "legend": True, "table": SAMPLE}
    box = document.createElement("div")
    box.className = "am-pdlg"
    def _cbxuak_37(s):
        return s.name
    def _cbxuak_38(l, i):
        def _cbxuak_39(s):
            return s.values[i]
        return [l].concat(old.series.map(_cbxuak_39)).join(", ")
    tableText = ((["Label"].concat(old.series.map(_cbxuak_37)).join(", ") + "\n") + old.labels.map(_cbxuak_38).join("\n")) if old else sp.table
    def _cbxuak_40(k):
        return ((((("<option value=\"" + k) + "\"") + (" selected" if (sp.type == k) else "")) + ">") + TYPES[k]) + "</option>"
    def _cbxuak_41(k):
        return (((((("<option value=\"" + k) + "\"") + (" selected" if (sp.palette == k) else "")) + ">") + k[0].toUpperCase()) + k.slice(1)) + "</option>"
    box.innerHTML = ((((((((((((("<div class=\"row\"><div><label>Chart type</label><select id=\"ch-type\">" + Object.keys(TYPES).map(_cbxuak_40).join("")) + "</select></div>") + "<div><label>Colors</label><select id=\"ch-pal\">") + Object.keys(PALETTES).map(_cbxuak_41).join("")) + "</select></div></div>") + "<label>Title</label><input type=\"text\" id=\"ch-title\" value=\"") + esc(sp.title)) + "\">") + "<label>Data (first row names the series, first column names the groups)</label><textarea id=\"ch-data\" rows=\"7\" spellcheck=\"false\">") + esc(tableText)) + "</textarea>") + "<label class=\"chk\"><input type=\"checkbox\" id=\"ch-leg\"") + (" checked" if sp.legend else "")) + "> Show legend</label><div class=\"prev\" id=\"ch-prev\"></div><div class=\"note\">Paste straight from a spreadsheet! Pie and donut charts use the first series!</div>"
    def _cbxuak_42():
        t = parseTable(box.querySelector("#ch-data").value)
        if not t:
            return None
        return {"type": box.querySelector("#ch-type").value, "palette": box.querySelector("#ch-pal").value, "title": box.querySelector("#ch-title").value.trim(), "legend": box.querySelector("#ch-leg").checked, "labels": t.labels, "series": t.series}
    read = _cbxuak_42
    def _cbxuak_43():
        s = read()
        box.querySelector("#ch-prev").innerHTML = chartSvg(s) if s else "<span style=\"color:#7c2d12;font-size:12px\">Needs a header row plus at least one row of numbers!</span>"
    upd = _cbxuak_43
    box.addEventListener("input", upd)
    box.addEventListener("change", upd)
    upd()
    def _cbxuak_44():
        return read() or undefined
    spec = await OS.dialog("Edit Chart" if existing else "Insert Chart", box, [{"label": "Cancel", "value": None}, {"label": "Update" if existing else "Insert", "value": _cbxuak_44, "primary": True}])
    if not spec:
        return
    saveState()
    if existing:
        existing.content = chartSvg(spec)
        toast("Chart updated!")
    else:
        const id = uid("el")
        slide().elements.push({"id": id, "type": "text", "content": chartSvg(spec), "top": 70, "left": 120, "width": 480, "height": 270, "zIndex": slide().elements.length + 1, "fontSize": "16px", "color": "#1e293b", "textAlign": "left"})
        activeElementId = id
        editingElementId = None
        toast("Chart added! Double-click it to change the numbers!")
    redraw()
def editChart():
    el = activeEl()
    if el and chartSpecOf(el):
        chartDialog(el)
    else:
        toast("Select a chart first!")
def _cbxuak_45(e):
    global activeElementId
    n = e.target.closest and e.target.closest("#slide-canvas .slide-element")
    if not n:
        return
    def _cbxuak_46(x):
        return x.id == n.dataset.elId
    el = slide().elements.find(_cbxuak_46)
    if el and chartSpecOf(el):
        e.preventDefault()
        e.stopImmediatePropagation()
        activeElementId = el.id
        chartDialog(el)
document.addEventListener("dblclick", _cbxuak_45, True)
# ==================================================================
# FORMAT PAINTER
# ==================================================================
painter = None
TEXT_PROPS = ["fontSize", "color", "fontFamily", "textAlign", "lineHeight"]
SHAPE_PROPS = ["fillColor", "strokeSync", "strokeColor", "strokeWidth", "cornerRadius", "cornerRx", "cornerRy", "bgBlur", "innerShadow"]
def formatPainter():
    el = activeEl()
    if not el:
        toast("Select the object whose look you want to copy first!")
        return
    painter = {"from": el.id, "props": {}, "shape": el.type == "shape"}
    def _cbxuak_47(k):
        if el[k] != undefined:
            painter.props[k] = JSON.parse(JSON.stringify(el[k]))
    TEXT_PROPS.concat(SHAPE_PROPS if (el.type == "shape") else []).forEach(_cbxuak_47)
    document.body.classList.add("am-painting")
    toast("Now click the object to paint!")
    OS.sync()
def stopPainter():
    painter = None
    document.body.classList.remove("am-painting")
    OS.sync()
def _cbxuak_48(e):
    global activeElementId
    if not painter:
        return
    n = e.target.closest and e.target.closest("#slide-canvas .slide-element")
    if not n:
        if e.target.closest and e.target.closest("#slide-canvas"):
            stopPainter()
        return
    if n.dataset.elId == painter.from:
        return
    def _cbxuak_49(x):
        return x.id == n.dataset.elId
    el = slide().elements.find(_cbxuak_49)
    if not el:
        return
    e.preventDefault()
    e.stopImmediatePropagation()
    saveState()
    def _cbxuak_50(k):
        if (SHAPE_PROPS.indexOf(k) >= 0) and (el.type != "shape"):
            return
        el[k] = JSON.parse(JSON.stringify(painter.props[k]))
    Object.keys(painter.props).forEach(_cbxuak_50)
    activeElementId = el.id
    stopPainter()
    redraw()
    toast("Formatting painted!")
document.addEventListener("mousedown", _cbxuak_48, True)
def _cbxuak_51(e):
    if painter and (e.key == "Escape"):
        stopPainter()
document.addEventListener("keydown", _cbxuak_51, True)
# ==================================================================
# LINE SPACING
# ==================================================================
def lineSpacingMenu():
    el = activeEl()
    cur = el.lineHeight if (el and el.lineHeight) else 0
    def _cbxuak_52(v):
        e = activeEl()
        if not e:
            toast("Select a text box or shape first!")
            return
        saveState()
        e.lineHeight = v or None
        redraw()
        toast((("Line spacing " + v) + "!") if v else "Line spacing reset!")
    set = _cbxuak_52
    def _cbxuak_53(x):
        def _cbxuak_54():
            set(x[1])
        return {"label": x[0], "checked": cur == x[1], "run": _cbxuak_54}
    def _cbxuak_55():
        set(0)
    return [["1.0", 1], ["1.15", 1.15], ["1.5", 1.5], ["2.0", 2], ["2.5", 2.5], ["3.0", 3]].map(_cbxuak_53).concat([{"sep": True}, {"label": "Default spacing", "run": _cbxuak_55}])
# ==================================================================
# FOOTER, SLIDE NUMBERS AND DATE ON EVERY SLIDE
# ==================================================================
FTR = "el-ftr-"
def inkFor(bg):
    m = String(bg or "").match(regex("#([0-9a-f]{6}|[0-9a-f]{3})\\b", "i"))
    if not m:
        return "#ffffff"
    h = m[1]
    if h.length == 3:
        def _cbxuak_56(c):
            return c + c
        h = h.split("").map(_cbxuak_56).join("")
    r = parseInt(h.slice(0, 2), 16)
    g = parseInt(h.slice(2, 4), 16)
    b = parseInt(h.slice(4, 6), 16)
    return "#1e293b" if ((((0.299 * r) + (0.587 * g)) + (0.114 * b)) > 170) else "#ffffff"
def footerState():
    f = {}
    def _cbxuak_57(e):
        if e.id.indexOf(FTR) == 0:
            f[e.id.slice(FTR.length)] = e
    slides[0].elements.forEach(_cbxuak_57)
    def _cbxuak_58(e):
        return e.id.indexOf(FTR) == 0
    def _cbxuak_59(e):
        return e.id.indexOf(FTR) == 0
    first = ((slides.length > 1) and (not slides[0].elements.some(_cbxuak_58))) and slides[1].elements.some(_cbxuak_59)
    def _cbxuak_60(s):
        def _cbxuak_61(e):
            return e.id.indexOf(FTR) == 0
        return s.elements.filter(_cbxuak_61)
    def _cbxuak_62(a):
        return a.length
    any = slides.map(_cbxuak_60).find(_cbxuak_62) or []
    by = {}
    def _cbxuak_63(e):
        by[e.id.slice(FTR.length)] = e
    any.forEach(_cbxuak_63)
    return {"text": by.text.content.replace(regex("<[^>]*>", "g"), "") if by.text else "", "num": not (not by.num), "date": not (not by.date), "skipFirst": first}
def applyFooter(o):
    saveState()
    def _cbxuak_64(s, i):
        def _cbxuak_65(e):
            return e.id.indexOf(FTR) != 0
        s.elements = s.elements.filter(_cbxuak_65)
        if o.clear or (o.skipFirst and (i == 0)):
            return
        color = inkFor(s.background)
        z = 900
        def _cbxuak_66(k, c, left, w, align):
            s.elements.push({"id": FTR + k, "type": "text", "content": c, "top": 368, "left": left, "width": w, "height": 28, "zIndex": z, "fontSize": "12px", "color": color, "textAlign": align})
        add = _cbxuak_66
        if o.text:
            add("text", esc(o.text), 28, 330, "left")
        if o.date:
            add("date", esc(o.dateText), 270, 180, "center")
        if o.num:
            add("num", String(i + 1), 640, 52, "right")
    slides.forEach(_cbxuak_64)
    redraw()
async def footerDialog():
    f = footerState()
    box = document.createElement("div")
    box.className = "am-pdlg"
    box.innerHTML = ((((((((((((("<label>Footer text</label><input type=\"text\" id=\"ft-text\" value=\"" + esc(f.text)) + "\" placeholder=\"Company name, talk title…\">") + "<label class=\"chk\" style=\"margin-top:10px\"><input type=\"checkbox\" id=\"ft-num\"") + (" checked" if f.num else "")) + "> Slide number</label>") + "<label class=\"chk\"><input type=\"checkbox\" id=\"ft-date\"") + (" checked" if f.date else "")) + "> Date <input type=\"text\" id=\"ft-dt\" value=\"") + esc(new Date().toLocaleDateString(undefined, {"year": "numeric", "month": "long", "day": "numeric"}))) + "\" style=\"flex:1\"></label>") + "<label class=\"chk\"><input type=\"checkbox\" id=\"ft-skip\"") + (" checked" if f.skipFirst else "")) + "> Don't show on the title slide</label>") + "<div class=\"note\">Footers are small text boxes you can still move or delete! Run this again after you reorder slides to refresh the numbers!</div>"
    def _cbxuak_67(b):
        return {"text": b.querySelector("#ft-text").value.trim(), "num": b.querySelector("#ft-num").checked, "date": b.querySelector("#ft-date").checked, "dateText": b.querySelector("#ft-dt").value.trim(), "skipFirst": b.querySelector("#ft-skip").checked}
    r = await OS.dialog("Header & Footer", box, [{"label": "Cancel", "value": None}, {"label": "Remove Footers", "value": {"clear": True}, "danger": True}, {"label": "Apply to All", "primary": True, "value": _cbxuak_67}])
    if not r:
        return
    applyFooter(r)
    toast("Footers removed!" if r.clear else "Footer added to every slide!")
# ==================================================================
# PEN, HIGHLIGHTER AND LASER IN THE SLIDE SHOW
# ==================================================================
tools = None
PEN = {"pen": ["#ef4444", 4], "hl": ["rgba(250,204,21,0.45)", 22]}
def setTool(name):
    if not tools:
        return
    tools.tool = None if (tools.tool == name) else name
    el = tools.el
    el.classList.toggle("as-tool", not (not tools.tool))
    def _cbxuak_68(k):
        el.classList.toggle("as-tool-" + k, tools.tool == k)
    ["laser", "pen", "hl"].forEach(_cbxuak_68)
    tools.laser.style.display = "none"
    def _cbxuak_69(b):
        b.classList.toggle("on", b.dataset.tl == tools.tool)
    el.querySelectorAll(".as-tl").forEach(_cbxuak_69)
def clearInk():
    if tools:
        tools.ctx.clearRect(0, 0, tools.cv.width, tools.cv.height)
def installShowTools(el):
    cv = document.createElement("canvas")
    cv.className = "as-ink"
    laser = document.createElement("div")
    laser.className = "as-laser"
    el.appendChild(cv)
    el.appendChild(laser)
    def _cbxuak_70():
        r = el.getBoundingClientRect()
        if (cv.width != r.width) or (cv.height != r.height):
            cv.width = Math.max(1, Math.round(r.width))
            cv.height = Math.max(1, Math.round(r.height))
    size = _cbxuak_70
    size()
    tools = {"el": el, "cv": cv, "ctx": cv.getContext("2d"), "laser": laser, "tool": None, "down": False, "last": None}
    def _cbxuak_71(e):
        r = cv.getBoundingClientRect()
        return [e.clientX - r.left, e.clientY - r.top]
    pos = _cbxuak_71
    def _cbxuak_72(e):
        e.stopPropagation()
        if (tools.tool == "pen") or (tools.tool == "hl"):
            tools.down = True
            tools.last = pos(e)
            try:
                cv.setPointerCapture(e.pointerId)
            except Exception as x:
                pass
            tools.ctx.beginPath()
    cv.addEventListener("pointerdown", _cbxuak_72)
    def _cbxuak_73(e):
        e.stopPropagation()
        p = pos(e)
        if tools.tool == "laser":
            laser.style.display = "block"
            laser.style.left = p[0] + "px"
            laser.style.top = p[1] + "px"
            return
        if not tools.down:
            return
        c = tools.ctx
        k = PEN[tools.tool]
        c.globalCompositeOperation = "source-over"
        c.lineCap = "round"
        c.lineJoin = "round"
        c.strokeStyle = k[0]
        c.lineWidth = k[1]
        c.beginPath()
        c.moveTo(tools.last[0], tools.last[1])
        c.lineTo(p[0], p[1])
        c.stroke()
        tools.last = p
    cv.addEventListener("pointermove", _cbxuak_73)
    def _cbxuak_74(e):
        e.stopPropagation()
        tools.down = False
    cv.addEventListener("pointerup", _cbxuak_74)
    def _cbxuak_75(e):
        e.stopPropagation()
    cv.addEventListener("click", _cbxuak_75)
    def _cbxuak_76(e):
        e.preventDefault()
        e.stopPropagation()
    cv.addEventListener("contextmenu", _cbxuak_76)
    hud = el.querySelector(".as-hud")
    if hud:
        def _cbxuak_77(label, title, attr, fn, cls):
            b = document.createElement("button")
            b.type = "button"
            b.className = cls
            b.title = title
            b.textContent = label
            if attr:
                b.dataset.tl = attr
            def _cbxuak_78(e):
                e.stopPropagation()
                fn()
            b.addEventListener("click", _cbxuak_78)
            hud.insertBefore(b, hud.querySelector(".as-exit"))
        const mk = _cbxuak_77
        def _cbxuak_79():
            setTool("laser")
        mk("🔴", "Laser pointer (L)", "laser", _cbxuak_79, "as-tl")
        def _cbxuak_80():
            setTool("pen")
        mk("✏️", "Pen (D)", "pen", _cbxuak_80, "as-tl")
        def _cbxuak_81():
            setTool("hl")
        mk("🖍️", "Highlighter (H)", "hl", _cbxuak_81, "as-tl")
        mk("🧽", "Erase drawing (E)", "", clearInk, "as-tl")
        mk("🎤 Presenter", "Presenter View (V)", "", presenterView, "as-pv")
    # fresh slide, fresh ink
    count = el.querySelector(".as-count")
    if count:
        new MutationObserver(clearInk).observe(count, {"childList": True, "characterData": True, "subtree": True})
    window.addEventListener("resize", size)
def _cbxuak_82(muts):
    def _cbxuak_83(m):
        def _cbxuak_84(n):
            if ((n.nodeType == 1) and n.classList.contains("amber-show")) and (not n.querySelector(".as-ink")):
                installShowTools(n)
        m.addedNodes.forEach(_cbxuak_84)
        def _cbxuak_85(n):
            if (n.nodeType == 1) and n.classList.contains("amber-show"):
                tools = None
        m.removedNodes.forEach(_cbxuak_85)
    muts.forEach(_cbxuak_83)
new MutationObserver(_cbxuak_82).observe(document.body, {"childList": True})
def _cbxuak_86(e):
    if (((not tools) or e.metaKey) or e.ctrlKey) or e.altKey:
        return
    def _cbxuak_87():
        e.preventDefault()
        e.stopImmediatePropagation()
    k = e.key.toLowerCase()
    stop = _cbxuak_87
    if k == "l":
        stop()
        setTool("laser")
    elif k == "d":
        stop()
        setTool("pen")
    elif k == "h":
        stop()
        setTool("hl")
    elif k == "e":
        stop()
        clearInk()
    elif k == "v":
        stop()
        presenterView()
    elif (k == "escape") and tools.tool:
        stop()
        setTool(tools.tool)
window.addEventListener("keydown", _cbxuak_86, True)
# ==================================================================
# PRESENTER VIEW (a second window: notes, next slide, timer, buttons)
# ==================================================================
pv = None
pvTimer = None
def _cbxuak_88(s):
    d = document.createElement("div")
    def _cbxuak_89(a, b):
        return (a.top - b.top) or (a.left - b.left)
    def _cbxuak_90(e):
        d.innerHTML = e.content or ""
        return (d.textContent or "").trim()
    return s.elements.slice().sort(_cbxuak_89).map(_cbxuak_90).filter(Boolean)
slideText = _cbxuak_88
def _cbxuak_91(s):
    return ((slideText(s)[0] or s.title) or "Untitled slide").slice(0, 80)
titleOf = _cbxuak_91
def presenterView():
    if pv and (not pv.closed):
        pv.focus()
        return
    w = window.open("", "amber-presenter", "width=980,height=640")
    if not w:
        toast("Allow pop-ups to open Presenter View!")
        return
    pv = w
    w.document.write(((((((((("<!doctype html><html><head><meta charset=\"utf-8\"><title>Presenter View</title><style>" + "body{margin:0;font:15px system-ui,sans-serif;background:#1c1917;color:#fef3c7;display:grid;grid-template-columns:1.25fr 1fr;grid-template-rows:auto 1fr auto;height:100vh;gap:14px;padding:14px;box-sizing:border-box}") + ".top{grid-column:1/3;display:flex;align-items:center;gap:18px}.top b{font-size:22px;color:#fbbf24}.top .t{font:800 30px ui-monospace,monospace;color:#fff}.top .c{opacity:.7;font:600 14px ui-monospace,monospace}.sp{flex:1}") + "section{background:#292524;border:1px solid #57534e;border-radius:14px;padding:14px 16px;overflow:auto;min-height:0}section h2{margin:0 0 8px;font-size:12px;letter-spacing:.12em;text-transform:uppercase;color:#fb923c}") + "#cur{font-size:26px;font-weight:800;color:#fff;margin-bottom:8px}#cl{margin:0;padding-left:20px;opacity:.85}#notes{white-space:pre-wrap;font-size:20px;line-height:1.45;color:#fff}#notes.e{opacity:.5;font-style:italic}") + "#nxt{font-size:19px;font-weight:700;color:#fff}.nl{opacity:.75;margin:6px 0 0;padding-left:20px}") + ".bar{grid-column:1/3;display:flex;gap:10px}button{font:800 15px system-ui;padding:10px 20px;border-radius:999px;border:0;cursor:pointer;background:linear-gradient(180deg,#fcd34d,#d97706);color:#431407}button.s{background:#44403c;color:#fef3c7}button.d{background:linear-gradient(180deg,#fca5a5,#dc2626);color:#fff}") + "</style></head><body><div class=\"top\"><b>Presenter View</b><span class=\"t\" id=\"tm\">00:00</span><button class=\"s\" id=\"rs\">Reset timer</button><span class=\"sp\"></span><span class=\"c\" id=\"ck\"></span><span class=\"c\" id=\"ct\"></span></div>") + "<section><h2>Now showing</h2><div id=\"cur\"></div><ul id=\"cl\"></ul><h2 style=\"margin-top:16px\">Speaker notes</h2><div id=\"notes\"></div></section>") + "<section><h2>Up next</h2><div id=\"nxt\"></div><ul class=\"nl\" id=\"nl\"></ul></section>") + "<div class=\"bar\"><button class=\"s\" id=\"pr\">◀ Previous</button><button id=\"nx\">Next ▶</button><span class=\"sp\"></span><button class=\"d\" id=\"en\">End show</button></div></body></html>")
    w.document.close()
    def _cbxuak_92(id):
        return w.document.getElementById(id)
    g = _cbxuak_92
    t0 = Date.now()
    lastKey = ""
    def _cbxuak_93():
        t0 = Date.now()
    g("rs").onclick = _cbxuak_93
    def _cbxuak_94():
        SHOW.prev()
    g("pr").onclick = _cbxuak_94
    def _cbxuak_95():
        SHOW.next()
    g("nx").onclick = _cbxuak_95
    def _cbxuak_96():
        SHOW.exit()
    g("en").onclick = _cbxuak_96
    def _cbxuak_97(e):
        if (e.key == "ArrowRight") or (e.key == " "):
            e.preventDefault()
            SHOW.next()
        elif e.key == "ArrowLeft":
            e.preventDefault()
            SHOW.prev()
        elif e.key == "Escape":
            SHOW.exit()
    w.addEventListener("keydown", _cbxuak_97)
    def _cbxuak_98(a):
        def _cbxuak_99(t):
            return ("<li>" + esc(t.slice(0, 90))) + "</li>"
        return a.slice(1, 7).map(_cbxuak_99).join("")
    li = _cbxuak_98
    def _cbxuak_100():
        if (not pv) or pv.closed:
            clearInterval(pvTimer)
            pv = None
            return
        st = SHOW.state()
        sl = window.Amber.getSlides()
        def _cbxuak_101(n):
            return String(n).padStart(2, "0")
        sec = Math.floor((Date.now() - t0) / 1000)
        p2 = _cbxuak_101
        g("tm").textContent = ((((p2(Math.floor(sec / 3600)) + ":") if (sec >= 3600) else "") + p2(Math.floor(sec / 60) % 60)) + ":") + p2(sec % 60)
        g("ck").textContent = new Date().toLocaleTimeString([], {"hour": "2-digit", "minute": "2-digit"})
        i = st.index if st else activeSlideIndex
        s = sl[i]
        key = (((i + "|") + (st.step if st else 0)) + "|") + (s.notes if s else "")
        g("ct").textContent = (((("Slide " + (i + 1)) + " of ") + sl.length) + ((((" · step " + Math.min(st.step, st.steps)) + "/") + st.steps) if (st and st.steps) else "")) + ("" if st else " · show not running")
        if (key == lastKey) or (not s):
            return
        lastKey = key
        g("cur").textContent = titleOf(s)
        g("cl").innerHTML = li(slideText(s))
        n = (s.notes or "").trim()
        g("notes").textContent = n or "No notes for this slide! Add some in Amber under View, Notes!"
        g("notes").className = "" if n else "e"
        j = i + 1
        while (j < sl.length) and sl[j].hidden:
            j += 1
        if j < sl.length:
            g("nxt").textContent = titleOf(sl[j])
            g("nl").innerHTML = li(slideText(sl[j]))
        else:
            g("nxt").textContent = "End of the show!"
            g("nl").innerHTML = ""
    tick = _cbxuak_100
    clearInterval(pvTimer)
    pvTimer = setInterval(tick, 400)
    tick()
    if not SHOW.isShowing():
        SHOW.start(activeSlideIndex)
def _cbxuak_102():
    return chartDialog(None)
def _cbxuak_103():
    return not (not painter)
def _cbxuak_104():
    return tools.tool if tools else None
window.AmberPlus = {"chartDialog": _cbxuak_102, "editChart": editChart, "chartSvg": chartSvg, "parseTable": parseTable, "chartSpecOf": chartSpecOf, "formatPainter": formatPainter, "painting": _cbxuak_103, "lineSpacingMenu": lineSpacingMenu, "footerDialog": footerDialog, "applyFooter": applyFooter, "presenterView": presenterView, "setTool": setTool, "tool": _cbxuak_104}
