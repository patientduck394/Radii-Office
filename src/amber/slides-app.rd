# radix: js
slides = [{"id": "slide-1", "title": "Presentation Title", "background": "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)", "elements": [{"id": "el-1", "type": "text", "content": "WELCOME TO SLIDES", "top": 110, "left": 160, "width": 320, "height": 50, "zIndex": 1, "fontSize": "32px", "color": "#ffffff"}, {"id": "el-2", "type": "text", "content": "Native vector SVG shapes everywhere!", "top": 180, "left": 160, "width": 400, "height": 40, "zIndex": 2, "fontSize": "16px", "color": "#ffffff"}]}]
activeSlideIndex = 0
activeElementId = None
undoStack = []
redoStack = []
snapRules = {"hCenter": True, "vCenter": True, "grid": False, "objects": True}
# Layout options (persisted)! Dual rounding handles adds a mirrored dot!
layoutOpts = {"dualHandles": False}
try:
    if localStorage.getItem("amber_layout_dual_handles") == "1":
        layoutOpts.dualHandles = True
except Exception as e:
    pass
draggedElement = None
dragOffsetX = 0
dragOffsetY = 0
dragSavePending = False
mouseDownActiveId = None
lastNudge = None
editingElementId = None
resizingElement = None
resizeHandleType = None
cornerResizing = None
resizeStartX = 0
resizeStartY = 0
resizeStartWidth = 0
resizeStartHeight = 0
resizeStartLeft = 0
resizeStartTop = 0
# SVG Path Generator Engine for 3D Glossy Shapes
# strokeCss/strokeW override the synced stroke (null = synced with fill)!
# radius overrides corner rounding for roundable shapes (null = shape default)!
# inner = { blur, color, dx, dy } for inset shadows (null = off)!
def getSvgShapeMarkup(shapeType, fillHex, strokeCss, strokeW, radius, inner):
    if not fillHex:
        fillHex = "#38bdf8"
    darkTone = adjustColorBrightness(fillHex, -35)
    lightTone = adjustColorBrightness(fillHex, 35)
    gradId = f"grad-{Math.random().toString(36).substr(2, 9)}"
    sw = 2 if ((strokeW == undefined) or (strokeW is null)) else strokeW
    # Corner radii: {rx, ry} object for per-axis control, scalar for legacy linked!
    let rx
    let ry
    if radius and ((typeof(radius)) == "object"):
        const c48 = lambda v: Math.max(0, Math.min(48, v))
        rx = c48(radius.rx)
        ry = c48(radius.ry)
    else:
        const polyDefault = 0 if ((((shapeType == "triangle") or (shapeType == "star")) or (shapeType == "hexagon")) or (shapeType == "diamond")) else 4
        const r = (20 if (shapeType == "rounded") else (48 if (shapeType == "chip") else polyDefault)) if ((radius == undefined) or (radius is null)) else Math.max(0, Math.min(48, radius))
        rx = ry = r
    # Classic inverted-alpha inset shadow filter!
    innerDef = ""
    innerAttr = ""
    if (inner and (inner.blur >= 0)) and (((inner.blur > 0) or (inner.dx != 0)) or (inner.dy != 0)):
        const ic = parseColorComponents(inner.color) or {"r": 0, "g": 0, "b": 0, "a": 0.45}
        innerDef = f"\n                <filter id=\"inner-{gradId}\" x=\"-40%\" y=\"-40%\" width=\"180%\" height=\"180%\">\n                    <feComponentTransfer in=\"SourceAlpha\" result=\"solidAlpha\">\n                        <feFuncA type=\"linear\" slope=\"50\" intercept=\"0\" />\n                    </feComponentTransfer>\n                    <feComponentTransfer in=\"solidAlpha\" result=\"invAlpha\">\n                        <feFuncA type=\"table\" tableValues=\"1 0\" />\n                    </feComponentTransfer>\n                    <feGaussianBlur in=\"invAlpha\" stdDeviation=\"{inner.blur}\" result=\"soft\" />\n                    <feOffset in=\"soft\" dx=\"{inner.dx}\" dy=\"{inner.dy}\" result=\"placed\" />\n                    <feFlood flood-color=\"rgb({ic.r}, {ic.g}, {ic.b})\" flood-opacity=\"{ic.a}\" result=\"tint\" />\n                    <feComposite in=\"tint\" in2=\"placed\" operator=\"in\" result=\"shade\" />\n                    <feComposite in=\"shade\" in2=\"solidAlpha\" operator=\"in\" result=\"clipped\" />\n                    <feMerge>\n                        <feMergeNode in=\"SourceGraphic\" />\n                        <feMergeNode in=\"clipped\" />\n                    </feMerge>\n                </filter>"
        innerAttr = f" filter=\"url(#inner-{gradId})\""
    pathD = ""
    viewBox = "0 0 100 100"
    switch shapeType:
        case "rect":
            pathD = "<rect x=\"2\" y=\"2\" width=\"96\" height=\"96\" rx=\"4\" />"
            break
        case "rounded":
            pathD = "<rect x=\"2\" y=\"2\" width=\"96\" height=\"96\" rx=\"20\" />"
            break
        case "circle":
            pathD = "<circle cx=\"50\" cy=\"50\" r=\"48\" />"
            break
        case "diamond":
            pathD = "<polygon points=\"50,2 98,50 50,98 2,50\" />"
            break
        case "triangle":
            pathD = "<polygon points=\"50,2 98,98 2,98\" />"
            break
        case "star":
            pathD = "<polygon points=\"50,2 63,35 98,35 70,57 81,91 50,70 19,91 30,57 2,35 37,35\" />"
            break
        case "heart":
            viewBox = "0 0 24 24"
            pathD = "<path d=\"M 12 21.35 l -1.45 -1.32 C 5.4 15.36 2 12.28 2 8.5 C 2 5.42 4.42 3 7.5 3 c 1.74 0 3.41 0.81 4.5 2.09 C 13.09 3.81 14.76 3 16.5 3 C 19.58 3 22 5.42 22 8.5 c 0 3.78 -3.4 6.86 -8.55 11.54 L 12 21.35 Z\" />"
            break
        case "hexagon":
            pathD = "<polygon points=\"25,2 75,2 98,50 75,98 25,98 2,50\" />"
            break
        case "arrow-right":
            pathD = "<polygon points=\"2,25 60,25 60,5 98,50 60,95 60,75 2,75\" />"
            break
        case "arrow-left":
            pathD = "<polygon points=\"40,5 40,25 98,25 98,75 40,75 40,95 2,50\" />"
            break
        case "speech":
            pathD = "<polygon points=\"2,2 98,2 98,70 40,70 15,98 20,70 2,70\" />"
            break
        case "plus":
            pathD = "<polygon points=\"33,2 67,2 67,33 98,33 98,67 67,67 67,98 33,98 33,67 2,67 2,33 33,33\" />"
            break
        case "chip":
            pathD = "<rect x=\"2\" y=\"2\" width=\"96\" height=\"96\" rx=\"24\" />"
            break
        case "ring":
            pathD = "<path d=\"M 50 2 A 48 48 0 1 0 50 98 A 48 48 0 1 0 50 2 Z M 50 28 A 22 22 0 1 1 50 72 A 22 22 0 1 1 50 28 Z\" fill-rule=\"evenodd\" />"
            break
        case "pill":
            pathD = "<rect x=\"2\" y=\"22\" width=\"96\" height=\"56\" rx=\"28\" />"
            break
        case "burst":
            pathD = "<polygon points=\"50,2 60,22 82,12 78,34 98,40 82,54 92,74 70,70 62,92 50,72 38,92 30,70 8,74 18,54 2,40 22,34 18,12 40,22\" />"
            break
        case "shield":
            pathD = "<path d=\"M 50 2 L 90 18 L 90 50 C 90 74 70 90 50 98 C 30 90 10 74 10 50 L 10 18 Z\" />"
            break
        default:
            return ""
    # Roundable rect-based shapes obey the live corner radii!
    if (shapeType == "rect") or (shapeType == "rounded"):
        pathD = pathD.replace(regex("rx=\"[^\"]*\"", ""), f"rx=\"{rx}\" ry=\"{ry}\"")
    # Roundable polygons get real curved corners (sharp when radii are 0)!
    if (((shapeType == "triangle") or (shapeType == "star")) or (shapeType == "hexagon")) or (shapeType == "diamond"):
        const pts = (pathD.match(regex("points=\"([^\"]*)\"", "")) or [])[1] or ""
        const rounded = roundedPolyPath(pts, rx, ry)
        if rounded:
            pathD = f"<path d=\"{rounded}\" />"
    # Aero badge: a glossy gel pill! Vivid fill gradient, a glassy top shine,
    # a soft glow pooling at the bottom and a crisp white rim!
    if shapeType == "chip":
        const chipStroke = strokeCss or "rgba(255,255,255,0.92)"
        const gx = Math.max(2, Math.round(rx * 0.85))
        const gy = Math.max(2, Math.round(ry * 0.85))
        return f"\n        <svg class=\"slide-svg-shape\" viewBox=\"0 0 100 100\" preserveAspectRatio=\"none\">\n            <defs>\n                <linearGradient id=\"{gradId}\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n                    <stop offset=\"0%\" stop-color=\"{lightTone}\" />\n                    <stop offset=\"55%\" stop-color=\"{fillHex}\" />\n                    <stop offset=\"100%\" stop-color=\"{darkTone}\" />\n                </linearGradient>\n                <linearGradient id=\"gloss-{gradId}\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n                    <stop offset=\"0%\" stop-color=\"#ffffff\" stop-opacity=\"0.85\" />\n                    <stop offset=\"100%\" stop-color=\"#ffffff\" stop-opacity=\"0.08\" />\n                </linearGradient>\n                <radialGradient id=\"glow-{gradId}\" cx=\"50%\" cy=\"100%\" r=\"65%\">\n                    <stop offset=\"0%\" stop-color=\"{lightTone}\" stop-opacity=\"0.75\" />\n                    <stop offset=\"100%\" stop-color=\"{lightTone}\" stop-opacity=\"0\" />\n                </radialGradient>\n                <filter id=\"shadow-{gradId}\" x=\"-20%\" y=\"-30%\" width=\"140%\" height=\"160%\">\n                    <feDropShadow dx=\"0\" dy=\"3\" stdDeviation=\"3\" flood-color=\"{darkTone}\" flood-opacity=\"0.45\" />\n                </filter>{innerDef}\n            </defs>\n            <g filter=\"url(#shadow-{gradId})\">\n                <rect x=\"2\" y=\"2\" width=\"96\" height=\"96\" rx=\"{rx}\" ry=\"{ry}\" fill=\"url(#{gradId})\" stroke=\"{chipStroke}\" stroke-width=\"{sw}\" vector-effect=\"non-scaling-stroke\"{innerAttr} />\n                <rect x=\"2\" y=\"2\" width=\"96\" height=\"96\" rx=\"{rx}\" ry=\"{ry}\" fill=\"url(#glow-{gradId})\" />\n                <rect x=\"6\" y=\"6\" width=\"88\" height=\"44\" rx=\"{gx}\" ry=\"{gy}\" fill=\"url(#gloss-{gradId})\" />\n            </g>\n        </svg>\n    "
    shapeStroke = strokeCss or lightTone
    return ("\n        <svg class=\"slide-svg-shape\" viewBox=\"" + String(viewBox) + "\" preserveAspectRatio=\"none\">\n            <defs>\n                <linearGradient id=\"" + String(gradId) + "\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n                    <stop offset=\"0%\" stop-color=\"" + String(fillHex) + "\" />\n                    <stop offset=\"100%\" stop-color=\"" + String(darkTone) + "\" />\n                </linearGradient>\n                <filter id=\"shadow-" + String(gradId) + "\" x=\"-20%\" y=\"-20%\" width=\"140%\" height=\"140%\">\n                    <feDropShadow dx=\"0\" dy=\"4\" stdDeviation=\"4\" flood-color=\"#000000\" flood-opacity=\"0.3\" />\n                </filter>" + String(innerDef) + "\n            </defs>\n            <g filter=\"url(#shadow-" + String(gradId) + ")\">\n                " + String(pathD.replace("/>", f" fill=\"url(#{gradId})\" stroke=\"{shapeStroke}\" stroke-width=\"{sw}\" vector-effect=\"non-scaling-stroke\"{innerAttr} />")) + "\n            </g>\n        </svg>\n    ")
def saveState():
    undoStack.push(JSON.stringify(slides))
    redoStack = []
    if undoStack.length > 30:
        undoStack.shift()
def undo():
    if undoStack.length == 0:
        return
    playAeroClickSound(500, 0.08)
    redoStack.push(JSON.stringify(slides))
    slides = JSON.parse(undoStack.pop())
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
def redo():
    if redoStack.length == 0:
        return
    playAeroClickSound(700, 0.08)
    undoStack.push(JSON.stringify(slides))
    slides = JSON.parse(redoStack.pop())
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
def parseColorComponents(color):
    if (typeof(color)) != "string":
        return None
    c = color.trim().toLowerCase()
    # Hex: #rgb, #rrggbb, #rrggbbaa!
    m = regex("^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$", "").exec(c)
    if m:
        let h = m[1]
        if (h.length == 3) or (h.length == 4):
            h = h.split("").map(lambda ch: ch + ch).join("")
        const r = parseInt(h.slice(0, 2), 16)
        const g = parseInt(h.slice(2, 4), 16)
        const b = parseInt(h.slice(4, 6), 16)
        const a = (Math.round((parseInt(h.slice(6, 8), 16) / 255) * 100) / 100) if (h.length == 8) else 1
        return {"r": r, "g": g, "b": b, "a": a}
    # rgb() / rgba() — numbers or percentages!
    m = regex("^rgba?\\(\\s*([^)]+)\\)$", "").exec(c)
    if m:
        const parts = m[1].split(",").map(lambda s: s.trim())
        if (parts.length < 3) or (parts.length > 4):
            return None
        @arrow
        def _cb80dm_1(v, max):
            if v.endsWith("%"):
                return Math.round((parseFloat(v) / 100) * max)
            return Math.round(parseFloat(v))
        const num = _cb80dm_1
        const r = num(parts[0], 255)
        const g = num(parts[1], 255)
        const b = num(parts[2], 255)
        let a = 1
        if parts.length == 4:
            const av = parts[3]
            a = (parseFloat(av) / 100) if av.endsWith("%") else parseFloat(av)
        if [r, g, b, a].some(lambda v: isNaN(v)):
            return None
        return {"r": Math.max(0, Math.min(255, r)), "g": Math.max(0, Math.min(255, g)), "b": Math.max(0, Math.min(255, b)), "a": Math.max(0, Math.min(1, Math.round(a * 100) / 100))}
    # hsv() / hsva() — h: 0-360, s/v: percents, a: number or percent!
    m = regex("^hsva?\\(\\s*([^)]+)\\)$", "").exec(c)
    if m:
        const parts = m[1].split(",").map(lambda s: s.trim())
        if (parts.length < 3) or (parts.length > 4):
            return None
        const pct = lambda v: parseFloat(v) if v.endsWith("%") else parseFloat(v)
        let h = parseFloat(parts[0])
        let s = pct(parts[1])
        let v = pct(parts[2])
        let a = 1
        if parts.length == 4:
            const av = parts[3]
            a = (parseFloat(av) / 100) if av.endsWith("%") else parseFloat(av)
        if [h, s, v, a].some(lambda x: isNaN(x)):
            return None
        h = ((h % 360) + 360) % 360
        s = Math.max(0, Math.min(100, s))
        v = Math.max(0, Math.min(100, v))
        a = Math.max(0, Math.min(1, Math.round(a * 100) / 100))
        const rgb = hsvToRgb(h, s, v)
        return {"r": rgb.r, "g": rgb.g, "b": rgb.b, "a": a}
    return None
def rgbaString(s):
    a = Math.round(s.a * 100) / 100
    return f"rgba({s.r}, {s.g}, {s.b}, {a})"
# RGB <-> HSV converters (h: 0-360, s/v: 0-100)!
def rgbToHsv(r, g, b):
    r /= 255
    g /= 255
    b /= 255
    max = Math.max(r, g, b)
    min = Math.min(r, g, b)
    d = max - min
    h = 0
    if d != 0:
        if max == r:
            h = 60 * (((g - b) / d) % 6)
        elif max == g:
            h = 60 * (((b - r) / d) + 2)
        else:
            h = 60 * (((r - g) / d) + 4)
    if h < 0:
        h += 360
    s = 0 if (max == 0) else ((d / max) * 100)
    return {"h": Math.round(h) % 360, "s": Math.round(s), "v": Math.round(max * 100)}
def hsvToRgb(h, s, v):
    s /= 100
    v /= 100
    c = v * s
    x = c * (1 - Math.abs(((h / 60) % 2) - 1))
    m = v - c
    rp = 0
    gp = 0
    bp = 0
    if h < 60:
        rp = c
        gp = x
    elif h < 120:
        rp = x
        gp = c
    elif h < 180:
        gp = c
        bp = x
    elif h < 240:
        gp = x
        bp = c
    elif h < 300:
        rp = x
        bp = c
    else:
        rp = c
        bp = x
    return {"r": Math.round((rp + m) * 255), "g": Math.round((gp + m) * 255), "b": Math.round((bp + m) * 255)}
def hsvaString(s):
    hsv = rgbToHsv(s.r, s.g, s.b)
    a = Math.round(s.a * 100) / 100
    return f"hsva({hsv.h}, {hsv.s}%, {hsv.v}%, {a})"
# Stroke resolution: synced strokes derive from fill (legacy look),
# independent strokes use the element's own color + width!
def computeStrokeFor(el):
    fill = (el and el.fillColor) or "#38bdf8"
    width = el.strokeWidth if ((el and (el.strokeWidth != undefined)) and (el.strokeWidth is not null)) else 2
    if (not el) or (el.strokeSync != False):
        return {"css": None, "width": width}
    return {"css": el.strokeColor or adjustColorBrightness(fill, 35), "width": width}
def syncedStrokePreview(fillHex):
    return adjustColorBrightness(fillHex or "#38bdf8", 35)
# Corner rounding: rects, badges PLUS triangle, star, hexagon, diamond!
def isRoundableShape(el):
    return (not (not el)) and (((((((el.shapeType == "rect") or (el.shapeType == "rounded")) or (el.shapeType == "chip")) or (el.shapeType == "triangle")) or (el.shapeType == "star")) or (el.shapeType == "hexagon")) or (el.shapeType == "diamond"))
def cornerRadiusFor(el):
    R = cornerRadiiFor(el)
    return R.rx if R else None
def cornerDefaultFor(shapeType):
    # Polygons default to razor sharp (legacy look); rects keep their baked rounding!
    if shapeType == "rounded":
        return 20
    if shapeType == "chip":
        return 48
    if shapeType == "rect":
        return 4
    return 0
# Per-axis corner radii! Legacy scalar cornerRadius maps to both axes!
def cornerRadiiFor(el):
    if not isRoundableShape(el):
        return None
    clamp48 = lambda v: Math.max(0, Math.min(48, v))
    # Untouched Aero badges are true pills: round ends sized by the SHORT side!
    unset = lambda v: (v == undefined) or (v is null)
    if (((el.shapeType == "chip") and unset(el.cornerRadius)) and unset(el.cornerRx)) and unset(el.cornerRy):
        const w = el.width or 170
        const h = el.height or 48
        return {"rx": clamp48((48 * h) / w), "ry": 48} if (w >= h) else {"rx": 48, "ry": clamp48((48 * w) / h)}
    legacy = cornerDefaultFor(el.shapeType) if ((el.cornerRadius == undefined) or (el.cornerRadius is null)) else clamp48(el.cornerRadius)
    rx = legacy if ((el.cornerRx == undefined) or (el.cornerRx is null)) else clamp48(el.cornerRx)
    ry = legacy if ((el.cornerRy == undefined) or (el.cornerRy is null)) else clamp48(el.cornerRy)
    return {"rx": rx, "ry": ry}
# Rounded polygon paths: chamfer every corner with quadratic curves!
# Each axis auto-clamps to half the shortest edge so stars never invert!
def roundedPolyPath(pointsStr, rx, ry):
    nums = String(pointsStr or "").trim().split(regex("[\\s,]+", "")).map(Number)
    if (nums.length < 6) or nums.some(lambda v: isNaN(v)):
        return None
    n = nums.length / 2
    minLen = Infinity
    cfor let i = 0; i < n; i += 1:
        const j = (i + 1) % n
        minLen = Math.min(minLen, Math.hypot(nums[2 * j] - nums[2 * i], nums[(2 * j) + 1] - nums[(2 * i) + 1]))
    rx = Math.min(rx, (minLen / 2) * 0.999)
    ry = Math.min(ry, (minLen / 2) * 0.999)
    if (not (rx > 0.01)) and (not (ry > 0.01)):
        return None
    @arrow
    def _cb80dm_2(i):
        k = ((i % n) + n) % n
        return [nums[2 * k], nums[(2 * k) + 1]]
    at = _cb80dm_2
    d = ""
    cfor let i = 0; i < n; i += 1:
        const [x0, y0] = at(i - 1)
        const [x1, y1] = at(i)
        const [x2, y2] = at(i + 1)
        const l1 = Math.hypot(x1 - x0, y1 - y0)
        const l2 = Math.hypot(x2 - x1, y2 - y1)
        if (l1 < 1e-6) or (l2 < 1e-6):
            continue
        const ax = x1 - (((x1 - x0) / l1) * rx)
        const ay = y1 - (((y1 - y0) / l1) * rx)
        const bx = x1 + (((x2 - x1) / l2) * ry)
        const by = y1 + (((y2 - y1) / l2) * ry)
        d += (((("M " if (d == "") else "L ") + ax.toFixed(2)) + ",") + ay.toFixed(2)) + " "
        d += ((((((("Q " + x1) + ",") + y1) + " ") + bx.toFixed(2)) + ",") + by.toFixed(2)) + " "
    return d + "Z"
# Inner shadow: normalized options or null when disabled!
def defaultInnerShadow():
    return {"enabled": False, "blur": 6, "color": "rgba(0, 0, 0, 0.45)", "dx": 0, "dy": 2}
def computeInnerFor(el):
    s = el and el.innerShadow
    if (not s) or (s.enabled != True):
        return None
    return {"blur": Math.max(0, Math.min(20, s.blur if ((s.blur != undefined) and (s.blur is not null)) else 6)), "color": s.color or "rgba(0, 0, 0, 0.45)", "dx": Math.max(-12, Math.min(12, s.dx or 0)), "dy": Math.max(-12, Math.min(12, s.dy or 0))}
# Silhouette mask from the live shape geometry — drives shape-hugging frost!
# Recolors the rendered markup to solid white for mask duty!
def shapeMaskUrl(el):
    if not el:
        return None
    markup = getSvgShapeMarkup(el.shapeType, el.fillColor or "#38bdf8", None, 2, cornerRadiiFor(el), None)
    if (not markup) or (markup.indexOf("<defs>") == (-1)):
        return None
    s = markup.replace(regex("<defs>[\\s\\S]*?<\\/defs>", ""), "")
    s = s.replace(regex(" fill=\"url\\(#[^)]*\\)\"", "g"), " fill=\"#ffffff\"")
    s = s.replace(regex(" stroke=\"[^\"]*\"", "g"), "")
    s = s.replace(regex(" stroke-width=\"[^\"]*\"", "g"), "")
    s = s.replace(regex(" filter=\"[^\"]*\"", "g"), "")
    s = s.replace(regex(" opacity=\"[^\"]*\"", "g"), "")
    s = s.replace("<svg ", "<svg xmlns='http://www.w3.org/2000/svg' ")
    s = s.split("\"").join("'")
    if (((s.indexOf("<rect") == (-1)) and (s.indexOf("<polygon") == (-1))) and (s.indexOf("<path") == (-1))) and (s.indexOf("<circle") == (-1)):
        return None
    return ("url(\"data:image/svg+xml," + encodeURIComponent(s)) + "\")"
# Background blur: frosted glass clipped to the TRUE silhouette (0 = off)!
# A dedicated frost layer sits behind the glyph so strokes stay razor sharp!
def applyBgBlur(svgContainer, el):
    if (not el) or (el.type != "shape"):
        return
    glassBase = svgContainer.classList.contains("chip-glass")
    b = Math.max(0, Math.min(24, el.bgBlur)) if el.bgBlur else 0
    if (not b) and (not glassBase):
        return
    frost = document.createElement("div")
    frost.className = "frost-layer"
    maskUrl = shapeMaskUrl(el)
    if maskUrl:
        frost.style.webkitMaskImage = maskUrl
        frost.style.maskImage = maskUrl
        frost.style.webkitMaskSize = "100% 100%"
        frost.style.maskSize = "100% 100%"
        frost.style.webkitMaskRepeat = "no-repeat"
        frost.style.maskRepeat = "no-repeat"
        frost.style.webkitMaskPosition = "center"
        frost.style.maskPosition = "center"
    total = b + (3 if glassBase else 0)
    sat = " saturate(1.3)" if glassBase else ""
    frost.style.backdropFilter = f"blur({total}px){sat}"
    frost.style.webkitBackdropFilter = f"blur({total}px){sat}"
    svgContainer.insertBefore(frost, svgContainer.firstChild)
def adjustColorBrightness(color, percent):
    p = parseColorComponents(color)
    if not p:
        return color
    amt = Math.round(2.55 * percent)
    cl = lambda v: Math.max(0, Math.min(255, v + amt))
    r = cl(p.r)
    g = cl(p.g)
    b = cl(p.b)
    # Preserve translucency as rgba(); solid colors keep legacy hex output!
    if p.a < 1:
        return f"rgba({r}, {g}, {b}, {p.a})"
    return "#" + (((0x1000000 + (r * 0x10000)) + (g * 0x100)) + b).toString(16).slice(1)
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        js(r"""const ctx = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();""")
        declare ctx
        if not window.audioCtx:
            window.audioCtx = ctx
        if ctx.state == "suspended":
            ctx.resume()
        const osc = ctx.createOscillator()
        const gain = ctx.createGain()
        osc.type = "sine"
        osc.frequency.value = frequency
        gain.gain.setValueAtTime(0.04, ctx.currentTime)
        gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration)
        osc.connect(gain)
        gain.connect(ctx.destination)
        osc.start()
        osc.stop(ctx.currentTime + duration)
    except Exception as e:
        pass
@arrow
def _cb80dm_3():
    renderThumbnails()
    renderActiveSlide()
    initTooltips()
    initRgbaPicker()
    dualBox = document.getElementById("dual-handles-box")
    if dualBox:
        dualBox.checked = layoutOpts.dualHandles
    @arrow
    def _cb80dm_4(e):
        if e.key == "F5":
            e.preventDefault()
            startPresentation()
        elif e.key == "Escape":
            if editingElementId is not null:
                editingElementId = None
                renderActiveSlide()
            closeRgbaPicker()
            closeFillPopup()
            exitPresentation()
        elif (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "z"):
            if e.shiftKey:
                redo()
            else:
                undo()
        elif (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "y"):
            redo()
        elif (e.ctrlKey or e.metaKey) and (e.key.toLowerCase() == "s"):
            e.preventDefault()
            exportKaFile()
        elif e.key.indexOf("Arrow") == 0:
            # In presentation mode arrows flip slides; on canvas they nudge!
            const overlay = document.getElementById("presentation-overlay")
            if overlay and (overlay.style.display != "none"):
                e.preventDefault()
                if (e.key == "ArrowRight") or (e.key == "ArrowDown"):
                    nextSlide()
                elif (e.key == "ArrowLeft") or (e.key == "ArrowUp"):
                    prevSlide()
            elif activeElementId and (editingElementId is null):
                const t = e.target
                const typing = t and (t.isContentEditable or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName))
                if not typing:
                    const el = slides[activeSlideIndex].elements.find(lambda item: item.id == activeElementId)
                    if el:
                        e.preventDefault()
                        # Shift-arrow leaps 10px; plain arrows step 1px!
                        const step = 10 if e.shiftKey else 1
                        # Coalesce key-repeat into one undo step per second!
                        const now = Date.now()
                        if ((not lastNudge) or (lastNudge.id != el.id)) or ((now - lastNudge.time) > 1000):
                            saveState()
                        lastNudge = {"id": el.id, "time": now}
                        if e.key == "ArrowLeft":
                            el.left = el.left - step
                        elif e.key == "ArrowRight":
                            el.left = el.left + step
                        elif e.key == "ArrowUp":
                            el.top = el.top - step
                        elif e.key == "ArrowDown":
                            el.top = el.top + step
                        renderActiveSlide()
                        renderThumbnails()
        elif (((e.key == "Delete") or (e.key == "Backspace")) and activeElementId) and (editingElementId is null):
            const t = e.target
            const typing = t and (t.isContentEditable or regex("^(INPUT|TEXTAREA|SELECT)$", "").test(t.tagName))
            if not typing:
                e.preventDefault()
                deleteActiveElement()
    document.addEventListener("keydown", _cb80dm_4)
    @arrow
    def _cb80dm_5(e):
        handleDrag(e)
        handleResize(e)
        handleCornerResize(e)
    document.addEventListener("mousemove", _cb80dm_5)
    @arrow
    def _cb80dm_6():
        stopDrag()
        stopResize()
        stopCornerResize()
    document.addEventListener("mouseup", _cb80dm_6)
    @arrow
    def _cb80dm_7(e):
        isElement = e.target.closest(".slide-element")
        isToolbar = ((e.target.closest(".slides-toolbar") or e.target.closest(".aero-sidebar")) or e.target.closest(".aero-palette-menu")) or e.target.closest("#os-top, #os-status, #os-backstage, .os-menu, .os-dlg-back, .am-pane, #amber-notes, .nv, [id^=\"nv-\"]")
        if ((not isElement) and (not isToolbar)) and ((activeElementId is not null) or (editingElementId is not null)):
            activeElementId = None
            editingElementId = None
            renderActiveSlide()
        hideContextMenu()
        shapesPopup = document.getElementById("shapes-popup")
        if shapesPopup:
            shapesPopup.classList.remove("show")
        snapPopup = document.getElementById("snap-popup")
        if snapPopup:
            snapPopup.classList.remove("show")
    document.addEventListener("click", _cb80dm_7)
document.addEventListener("DOMContentLoaded", _cb80dm_3)
def initTooltips():
    tooltip = document.getElementById("aero-tooltip")
    if not tooltip:
        return
    # Delegated hovering: dynamically added buttons included!
    hoveredEl = None
    @arrow
    def _cb80dm_8(el):
        if el == hoveredEl:
            return
        hoveredEl = el
        if not el:
            tooltip.classList.remove("show")
            return
        text = el.getAttribute("data-tooltip")
        if not text:
            tooltip.classList.remove("show")
            return
        tooltip.innerText = text
        rect = el.getBoundingClientRect()
        tooltip.style.left = (rect.left + 10) + "px"
        tooltip.style.top = (rect.bottom + 8) + "px"
        tooltip.classList.add("show")
    showFor = _cb80dm_8
    @arrow
    def _cb80dm_9(e):
        el = e.target.closest("[data-tooltip]") if (e.target and e.target.closest) else None
        showFor(el)
    document.addEventListener("mouseover", _cb80dm_9)
    @arrow
    def _cb80dm_10(e):
        el = e.target.closest("[data-tooltip]") if (e.target and e.target.closest) else None
        if (el and (hoveredEl == el)) and ((not e.relatedTarget) or (not el.contains(e.relatedTarget))):
            hoveredEl = None
            tooltip.classList.remove("show")
    document.addEventListener("mouseout", _cb80dm_10)
    # Never leave a tooltip stranded after re-renders or drags!
    @arrow
    def _cb80dm_11():
        hoveredEl = None
        tooltip.classList.remove("show")
    document.addEventListener("mousedown", _cb80dm_11)
def handleCanvasContextMenu(e):
    e.preventDefault()
    playAeroClickSound(750, 0.1)
    menu = document.getElementById("context-menu")
    if not menu:
        return
    menu.style.left = e.clientX + "px"
    menu.style.top = e.clientY + "px"
    menu.classList.remove("hiding")
    menu.classList.add("show")
def hideContextMenu():
    menu = document.getElementById("context-menu")
    if menu and menu.classList.contains("show"):
        menu.classList.remove("show")
        menu.classList.add("hiding")
        setTimeout(lambda: menu.classList.remove("hiding"), 120)
def renderThumbnails():
    strip = document.getElementById("thumbnail-strip")
    strip.innerHTML = ""
    # Virtual slide space: matches .slide-surface max 720x405 (16/9)!
    V_W = 720
    V_H = 405
    @arrow
    def _cb80dm_12(slide, idx):
        thumb = document.createElement("div")
        thumb.className = ("thumbnail-card " + String("active" if (idx == activeSlideIndex) else ""))
        @arrow
        def _cb80dm_13():
            playAeroClickSound(500, 0.06)
            activeSlideIndex = idx
            activeElementId = None
            editingElementId = None
            renderThumbnails()
            renderActiveSlide()
        thumb.onclick = _cb80dm_13
        live = document.createElement("div")
        live.className = "thumbnail-live"
        live.style.background = slide.background
        sorted = [*slide.elements].sort(lambda a, b: (a.zIndex or 0) - (b.zIndex or 0))
        @arrow
        def _cb80dm_14(el):
            mini = document.createElement("div")
            mini.className = "thumbnail-live-el"
            l = Math.max(-25, Math.min(100, ((el.left or 0) / V_W) * 100))
            t = Math.max(-25, Math.min(100, ((el.top or 0) / V_H) * 100))
            w = Math.max(2, ((el.width or 60) / V_W) * 100)
            h = Math.max(3, ((el.height or 24) / V_H) * 100)
            mini.style.left = l + "%"
            mini.style.top = t + "%"
            mini.style.width = w + "%"
            mini.style.height = h + "%"
            mini.style.zIndex = el.zIndex or 1
            if el.type == "shape":
                # Real miniature: same vector SVG engine as the canvas!
                mini.classList.add("is-shape")
                const mStroke = computeStrokeFor(el)
                mini.innerHTML = getSvgShapeMarkup(el.shapeType, el.fillColor or "#38bdf8", mStroke.css, mStroke.width, cornerRadiiFor(el), computeInnerFor(el))
                const label = document.createElement("span")
                label.className = "thumb-mini-text"
                const fs = parseFloat(el.fontSize) or 14
                label.style.fontSize = Math.max(2, fs * 0.19) + "px"
                label.style.color = el.color or "#ffffff"
                label.textContent = String(el.content or "").replace(regex("<[^>]*>", "g"), "").slice(0, 24)
                mini.appendChild(label)
                applyBgBlur(mini, el)
            else:
                const fs = parseFloat(el.fontSize) or 18
                mini.style.fontSize = Math.max(2, fs * 0.19) + "px"
                mini.style.color = el.color or "#ffffff"
                const plain = String(el.content or "").replace(regex("<[^>]*>", "g"), "").slice(0, 42)
                mini.textContent = plain or "Text"
                if el.textAlign:
                    mini.style.textAlign = el.textAlign
                if el.fontFamily:
                    mini.style.fontFamily = el.fontFamily
                if el.lineHeight:
                    mini.style.lineHeight = String(el.lineHeight)
                applyElFx(mini, el)
            live.appendChild(mini)
        sorted.forEach(_cb80dm_14)
        num = document.createElement("span")
        num.className = "thumbnail-number"
        num.innerText = idx + 1
        thumb.appendChild(live)
        thumb.appendChild(num)
        strip.appendChild(thumb)
    slides.forEach(_cb80dm_12)
    badge = document.querySelector(".presentation-title-badge .badge-label")
    if badge:
        badge.innerText = f"SLIDE {activeSlideIndex + 1}"
    amberQueueSave()
# ========================================================
# AUTOSAVE: the deck survives reloads (amber_deck_v1)!
# ========================================================
AMBER_DECK_KEY = "amber_deck_v1"
amberSaveTimer = None
def amberQueueSave():
    clearTimeout(amberSaveTimer)
    amberSaveTimer = setTimeout(amberSaveNow, 250)
def amberSaveNow():
    clearTimeout(amberSaveTimer)
    try:
        localStorage.setItem(AMBER_DECK_KEY, JSON.stringify({"app": "amber", "version": 1, "savedAt": new Date().toISOString(), "activeSlideIndex": activeSlideIndex, "slides": slides}))
        if window.Amber and ((typeof(window.Amber.onSaved)) == "function"):
            window.Amber.onSaved()
    except Exception as e:
        pass
def amberRestoreDeck():
    try:
        const raw = localStorage.getItem(AMBER_DECK_KEY)
        if not raw:
            return
        const data = JSON.parse(raw)
        const clean = (data.slides if Array.isArray(data.slides) else []).map(sanitizeKaSlide).filter(Boolean)
        if not clean.length:
            return
        slides = clean
        activeSlideIndex = Math.max(0, Math.min(clean.length - 1, data.activeSlideIndex | 0))
    except Exception as e:
        pass
window.addEventListener("beforeunload", amberSaveNow)
# Rotation, flip, transparency and shadow for any object (set from Amber More)!
AMBER_SHADOWS = {"soft": "drop-shadow(0 6px 10px rgba(0,0,0,.35))", "lift": "drop-shadow(0 16px 14px rgba(0,0,0,.38))", "hard": "drop-shadow(6px 6px 0 rgba(0,0,0,.45))", "long": "drop-shadow(4px 4px 0 rgba(0,0,0,.28)) drop-shadow(8px 8px 0 rgba(0,0,0,.2)) drop-shadow(12px 12px 0 rgba(0,0,0,.12))", "glow": "drop-shadow(0 0 8px rgba(255,255,255,.95)) drop-shadow(0 0 18px rgba(56,189,248,.85))", "ink": "drop-shadow(1.5px 0 0 rgba(0,0,0,.85)) drop-shadow(-1.5px 0 0 rgba(0,0,0,.85)) drop-shadow(0 1.5px 0 rgba(0,0,0,.85)) drop-shadow(0 -1.5px 0 rgba(0,0,0,.85))"}
def applyElFx(div, el):
    if el.rotation:
        div.style.rotate = el.rotation + "deg"
    if el.flipX or el.flipY:
        div.style.scale = (("-1" if el.flipX else "1") + " ") + ("-1" if el.flipY else "1")
    if ((typeof(el.opacity)) == "number") and (el.opacity < 1):
        div.style.opacity = String(el.opacity)
    if el.shadow and AMBER_SHADOWS[el.shadow]:
        div.style.filter = AMBER_SHADOWS[el.shadow]
def renderActiveSlide():
    canvas = document.getElementById("slide-canvas")
    currentSlide = slides[activeSlideIndex]
    canvas.style.background = currentSlide.background
    guideX = document.getElementById("guide-x")
    guideY = document.getElementById("guide-y")
    canvas.innerHTML = ""
    if guideX:
        canvas.appendChild(guideX)
    if guideY:
        canvas.appendChild(guideY)
    document.getElementById("slide-title-input").value = currentSlide.title or f"Slide {activeSlideIndex + 1}"
    currentSlide.elements.sort(lambda a, b: (a.zIndex or 0) - (b.zIndex or 0))
    @arrow
    def _cb80dm_15(el):
        div = document.createElement("div")
        isSelected = el.id == activeElementId
        isEditing = el.id == editingElementId
        div.dataset.elId = el.id
        div.className = ("slide-element " + String("selected" if isSelected else "") + " " + String("editing" if isEditing else ""))
        div.style.top = el.top + "px"
        div.style.left = el.left + "px"
        if el.width:
            div.style.width = el.width + "px"
        if el.height:
            div.style.height = el.height + "px"
        div.style.zIndex = el.zIndex or 1
        div.style.fontSize = el.fontSize or "18px"
        div.style.color = el.color or "#ffffff"
        # Render Native SVG shape background if shape element
        if el.type == "shape":
            const svgContainer = document.createElement("div")
            svgContainer.className = "slide-svg-container"
            if el.shapeType == "chip":
                svgContainer.classList.add("chip-glass")
                # Badge glass follows the live corner rounding!
                const chipR = cornerRadiiFor(el)
                svgContainer.style.borderRadius = ((chipR.rx + "% / ") + chipR.ry) + "%"
            const eStroke = computeStrokeFor(el)
            svgContainer.innerHTML = getSvgShapeMarkup(el.shapeType, el.fillColor or "#38bdf8", eStroke.css, eStroke.width, cornerRadiiFor(el), computeInnerFor(el))
            applyBgBlur(svgContainer, el)
            div.appendChild(svgContainer)
        textSpan = document.createElement("span")
        textSpan.className = "slide-text-content"
        if el.textAlign:
            textSpan.style.textAlign = el.textAlign
        if el.fontFamily:
            div.style.fontFamily = el.fontFamily
        if el.lineHeight:
            div.style.lineHeight = String(el.lineHeight)
        applyElFx(div, el)
        # Only editable when selected AND double-clicked!
        textSpan.contentEditable = "true" if isEditing else "false"
        textSpan.innerHTML = el.content
        @arrow
        def _cb80dm_16():
            el.content = textSpan.innerHTML
            renderThumbnails()
        textSpan.oninput = _cb80dm_16
        @arrow
        def _cb80dm_17():
            activeElementId = el.id
        textSpan.onfocus = _cb80dm_17
        @arrow
        def _cb80dm_18():
            if editingElementId == el.id:
                el.content = textSpan.innerHTML
                editingElementId = None
                renderThumbnails()
                renderActiveSlide()
        textSpan.onblur = _cb80dm_18
        @arrow
        def _cb80dm_19(e):
            e.stopPropagation()
            # While editing this element, ALL mouse activity (caret moves,
            # highlighting text!) must never rebuild the DOM or blur focus!
            if editingElementId == el.id:
                return
            # Was this element already selected BEFORE mousedown?
            # New selections must render (shows highlight + handles)!
            # Repeat clicks skip render so dblclick never breaks!
            wasSelectedBeforeMouseDown = mouseDownActiveId == el.id
            if (editingElementId is not null) and (editingElementId != el.id):
                editingElementId = None
            activeElementId = el.id
            mouseDownActiveId = None
            if not wasSelectedBeforeMouseDown:
                renderActiveSlide()
            else:
                # Already selected: ensure highlight without rebuilding DOM!
                @arrow
                def _cb80dm_20(d):
                    d.classList.toggle("selected", d.dataset.elId == el.id)
                document.querySelectorAll("#slide-canvas .slide-element").forEach(_cb80dm_20)
        div.onclick = _cb80dm_19
        @arrow
        def _cb80dm_21(e):
            e.stopPropagation()
            # Already editing? Let the browser handle word-selection natively!
            if editingElementId == el.id:
                return
            playAeroClickSound(700, 0.06)
            saveState()
            activeElementId = el.id
            editingElementId = el.id
            renderActiveSlide()
            # Focus the freshly rendered editable span for this exact element!
            @arrow
            def _cb80dm_22():
                target = document.querySelector(f"#slide-canvas .slide-element[data-el-id=\"{el.id}\"] .slide-text-content")
                if target:
                    target.focus()
                    try:
                        const range = document.createRange()
                        range.selectNodeContents(target)
                        range.collapse(False)
                        const sel = window.getSelection()
                        sel.removeAllRanges()
                        sel.addRange(range)
                    except Exception as err:
                        pass
            requestAnimationFrame(_cb80dm_22)
        div.ondblclick = _cb80dm_21
        @arrow
        def _cb80dm_23(e):
            # When editing text, let the browser handle caret/selection!
            if editingElementId == el.id:
                return
            if e.target.classList and e.target.classList.contains("resize-handle"):
                return
            if e.target.contentEditable == "true":
                return
            # Remember selection state BEFORE this press for click logic!
            mouseDownActiveId = activeElementId
            draggedElement = el
            dragSavePending = True
            activeElementId = el.id
            rect = div.getBoundingClientRect()
            dragOffsetX = e.clientX - rect.left
            dragOffsetY = e.clientY - rect.top
        div.onmousedown = _cb80dm_23
        if (el.id == activeElementId) and (editingElementId != el.id):
            @arrow
            def _cb80dm_24(handleType):
                handle = document.createElement("div")
                handle.className = f"resize-handle resize-{handleType}"
                @arrow
                def _cb80dm_25(e):
                    e.stopPropagation()
                    # Committing any open text edit before resizing!
                    editingElementId = None
                    saveState()
                    resizingElement = el
                    resizeHandleType = handleType
                    resizeStartX = e.clientX
                    resizeStartY = e.clientY
                    resizeStartWidth = el.width or div.offsetWidth
                    resizeStartHeight = el.height or div.offsetHeight
                    resizeStartLeft = el.left or 0
                    resizeStartTop = el.top or 0
                handle.onmousedown = _cb80dm_25
                div.appendChild(handle)
            ["nw", "n", "ne", "e", "se", "s", "sw", "w"].forEach(_cb80dm_24)
            # Corner rounding handles: Y rides the left edge, X joins the top with dual!
            # No Shift = one axis, Shift = both!
            if isRoundableShape(el):
                const R = cornerRadiiFor(el)
                const wPx = el.width or 120
                const hPx = el.height or 80
                const defs = [{"axis": "y", "left": -6, "top": Math.max(4, ((R.ry / 100) * hPx) - 6), "cursor": "ns-resize"}]
                if layoutOpts.dualHandles:
                    defs.push({"axis": "x", "left": Math.max(4, ((R.rx / 100) * wPx) - 6), "top": -6, "cursor": "ew-resize"})
                @arrow
                def _cb80dm_26(def_):
                    cHandle = document.createElement("div")
                    cHandle.className = "resize-handle corner-handle"
                    cHandle.title = f"Corners {R.rx} x {R.ry} — drag an axis, Shift links both!"
                    cHandle.style.left = def_.left + "px"
                    cHandle.style.top = def_.top + "px"
                    cHandle.style.cursor = def_.cursor
                    @arrow
                    def _cb80dm_27(e):
                        e.stopPropagation()
                        # Committing any open text edit before rounding!
                        editingElementId = None
                        saveState()
                        cornerResizing = {"id": el.id, "axis": def_.axis}
                    cHandle.onmousedown = _cb80dm_27
                    div.appendChild(cHandle)
                defs.forEach(_cb80dm_26)
        div.appendChild(textSpan)
        canvas.appendChild(div)
    currentSlide.elements.forEach(_cb80dm_15)
    updatePickerDots()
# Screen pixels per slide pixel (1 in Classic, the zoom in PowerPoint layout)!
def amberCanvasScale():
    c = document.getElementById("slide-canvas")
    if (not c) or (not c.offsetWidth):
        return 1
    s = c.getBoundingClientRect().width / c.offsetWidth
    return s if (isFinite(s) and (s > 0.05)) else 1
def handleResize(e):
    if not resizingElement:
        return
    S = amberCanvasScale()
    dx = (e.clientX - resizeStartX) / S
    dy = (e.clientY - resizeStartY) / S
    MIN = 10
    if resizeHandleType == "se":
        # Drags down + right: grows width/height!
        resizingElement.width = Math.max(MIN, resizeStartWidth + dx)
        resizingElement.height = Math.max(MIN, resizeStartHeight + dy)
    elif resizeHandleType == "sw":
        # Drags down + left: left edge follows cursor, right edge stays!
        const newWidth = Math.max(MIN, resizeStartWidth - dx)
        const newHeight = Math.max(MIN, resizeStartHeight + dy)
        resizingElement.left = resizeStartLeft + (resizeStartWidth - newWidth)
        resizingElement.width = newWidth
        resizingElement.height = newHeight
    elif resizeHandleType == "ne":
        # Drags up + right: top edge follows cursor, bottom edge stays!
        const newWidth = Math.max(MIN, resizeStartWidth + dx)
        const newHeight = Math.max(MIN, resizeStartHeight - dy)
        resizingElement.width = newWidth
        resizingElement.top = resizeStartTop + (resizeStartHeight - newHeight)
        resizingElement.height = newHeight
    elif resizeHandleType == "nw":
        # Drags up + left: top-left corner follows cursor, bottom-right stays!
        const newWidth = Math.max(MIN, resizeStartWidth - dx)
        const newHeight = Math.max(MIN, resizeStartHeight - dy)
        resizingElement.left = resizeStartLeft + (resizeStartWidth - newWidth)
        resizingElement.top = resizeStartTop + (resizeStartHeight - newHeight)
        resizingElement.width = newWidth
        resizingElement.height = newHeight
    elif resizeHandleType == "e":
        # Drags right: width only, left edge stays!
        resizingElement.width = Math.max(MIN, resizeStartWidth + dx)
    elif resizeHandleType == "w":
        # Drags left: width only, right edge stays!
        const newWidth = Math.max(MIN, resizeStartWidth - dx)
        resizingElement.left = resizeStartLeft + (resizeStartWidth - newWidth)
        resizingElement.width = newWidth
    elif resizeHandleType == "s":
        # Drags down: height only, top edge stays!
        resizingElement.height = Math.max(MIN, resizeStartHeight + dy)
    elif resizeHandleType == "n":
        # Drags up: height only, bottom edge stays!
        const newHeight = Math.max(MIN, resizeStartHeight - dy)
        resizingElement.top = resizeStartTop + (resizeStartHeight - newHeight)
        resizingElement.height = newHeight
    # Shift-constrain: snap uneven shapes to even squares mid-drag!
    if e.shiftKey and resizingElement:
        const size = Math.max(resizingElement.width, resizingElement.height)
        const t = resizeHandleType
        if ((t == "w") or (t == "nw")) or (t == "sw"):
            resizingElement.left = resizeStartLeft + (resizeStartWidth - size)
        if ((t == "n") or (t == "nw")) or (t == "ne"):
            resizingElement.top = resizeStartTop + (resizeStartHeight - size)
        resizingElement.width = size
        resizingElement.height = size
    renderActiveSlide()
def stopResize():
    if resizingElement:
        renderThumbnails()
    resizingElement = None
# Corner rounding drag: each handle drives its own axis, Shift links both!
# X maps pointer distance from the left edge, Y from the top edge!
def handleCornerResize(e):
    if not cornerResizing:
        return
    el = slides[activeSlideIndex].elements.find(lambda item: item.id == cornerResizing.id)
    node = document.querySelector(f"#slide-canvas .slide-element[data-el-id=\"{cornerResizing.id}\"]")
    if ((not el) or (not node)) or (not isRoundableShape(el)):
        return
    rect = node.getBoundingClientRect()
    axis = "y" if (cornerResizing.axis == "y") else "x"
    span = rect.height if (axis == "y") else rect.width
    if span < 1:
        return
    distPx = (e.clientY - rect.top) if (axis == "y") else (e.clientX - rect.left)
    r = Math.max(0, Math.min(48, Math.round((distPx / span) * 100)))
    if e.shiftKey:
        el.cornerRx = r
        el.cornerRy = r
    elif axis == "y":
        el.cornerRy = r
    else:
        el.cornerRx = r
    renderActiveSlide()
def stopCornerResize():
    if cornerResizing:
        renderThumbnails()
    cornerResizing = None
def changeActiveShapeColor(colorHex):
    if not activeElementId:
        return
    saveState()
    el = slides[activeSlideIndex].elements.find(lambda item: item.id == activeElementId)
    if el:
        el.fillColor = colorHex
        renderActiveSlide()
def addShape(shapeType):
    saveState()
    playAeroClickSound(750, 0.1)
    defaultContent = "Shape"
    if shapeType == "chip":
        defaultContent = "Aero Badge"
    newId = f"el-{Date.now().toString(36)}-{Math.random().toString(36).slice(2, 6)}"
    isBadge = shapeType == "chip"
    slides[activeSlideIndex].elements.push({"id": newId, "type": "shape", "shapeType": shapeType, "content": defaultContent, "top": 100, "left": 100, "width": 170 if isBadge else 120, "height": 48 if isBadge else 80, "zIndex": slides[activeSlideIndex].elements.length + 1, "fontSize": "17px" if isBadge else "14px", "color": "#ffffff", "fillColor": "#38bdf8", "strokeSync": True, "strokeColor": None, "strokeWidth": 2, "cornerRadius": None, "cornerRx": None, "cornerRy": None, "bgBlur": 0, "innerShadow": None})
    activeElementId = newId
    editingElementId = None
    document.getElementById("shapes-popup").classList.remove("show")
    renderThumbnails()
    renderActiveSlide()
def changeLayer(action):
    saveState()
    playAeroClickSound(650, 0.08)
    if not activeElementId:
        return
    elements = slides[activeSlideIndex].elements
    el = elements.find(lambda item: item.id == activeElementId)
    if not el:
        return
    if action == "front":
        const maxZ = Math.max(*elements.map(lambda i: i.zIndex or 0), 0)
        el.zIndex = maxZ + 1
    elif action == "forward":
        el.zIndex = (el.zIndex or 0) + 1
    elif action == "backward":
        el.zIndex = Math.max(0, (el.zIndex or 0) - 1)
    elif action == "back":
        el.zIndex = 0
    renderActiveSlide()
def deleteActiveElement():
    saveState()
    playAeroClickSound(450, 0.08)
    if not activeElementId:
        return
    slides[activeSlideIndex].elements = slides[activeSlideIndex].elements.filter(lambda i: i.id != activeElementId)
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
def toggleShapesPopup(e):
    e.stopPropagation()
    playAeroClickSound(750, 0.1)
    document.getElementById("shapes-popup").classList.toggle("show")
    document.getElementById("snap-popup").classList.remove("show")
    closeRgbaPicker()
    closeFillPopup()
def toggleSnapPopup(e):
    e.stopPropagation()
    playAeroClickSound(750, 0.1)
    document.getElementById("snap-popup").classList.toggle("show")
    document.getElementById("shapes-popup").classList.remove("show")
    closeRgbaPicker()
    closeFillPopup()
def toggleSnapRule(ruleKey, isChecked):
    playAeroClickSound(550, 0.06)
    snapRules[ruleKey] = isChecked
def toggleLayoutOpt(optKey, isChecked):
    playAeroClickSound(550, 0.06)
    layoutOpts[optKey] = isChecked
    try:
        if optKey == "dualHandles":
            if isChecked:
                localStorage.setItem("amber_layout_dual_handles", "1")
            else:
                localStorage.removeItem("amber_layout_dual_handles")
    except Exception as e:
        pass
    renderActiveSlide()
def updateSlideTitle(val):
    slides[activeSlideIndex].title = val
def handleDrag(e):
    if not draggedElement:
        return
    # Push undo state once on first actual movement — plain clicks stay clean!
    if dragSavePending:
        saveState()
        dragSavePending = False
    canvas = document.getElementById("slide-canvas")
    guideX = document.getElementById("guide-x")
    guideY = document.getElementById("guide-y")
    canvasRect = canvas.getBoundingClientRect()
    # The PowerPoint layout zooms the slide: work in slide pixels!
    S = amberCanvasScale()
    rawLeft = ((e.clientX - canvasRect.left) - dragOffsetX) / S
    rawTop = ((e.clientY - canvasRect.top) - dragOffsetY) / S
    centerX = (canvasRect.width / S) / 2
    centerY = (canvasRect.height / S) / 2
    snapTolerance = 12
    finalLeft = rawLeft
    finalTop = rawTop
    if snapRules.grid:
        finalLeft = Math.round(rawLeft / 20) * 20
        finalTop = Math.round(rawTop / 20) * 20
    showGuideX = False
    showGuideY = False
    guideXAt = centerX
    guideYAt = centerY
    # Snap by the element's REAL size: its left edge, center or right edge
    # lines up with the slide center or another object's edges/center!
    w = draggedElement.width or 120
    h = draggedElement.height or 40
    xs = []
    ys = []
    if snapRules.hCenter:
        xs.push(centerX)
    if snapRules.vCenter:
        ys.push(centerY)
    if snapRules.objects != False:
        @arrow
        def _cb80dm_28(o):
            if o == draggedElement:
                return
            ow = o.width or 120
            oh = o.height or 40
            xs.push(o.left, o.left + (ow / 2), o.left + ow)
            ys.push(o.top, o.top + (oh / 2), o.top + oh)
        slides[activeSlideIndex].elements.forEach(_cb80dm_28)
    @arrow
    def _cb80dm_29(pos, size, lines):
        best = None
        @arrow
        def _cb80dm_30(off):
            @arrow
            def _cb80dm_31(line):
                d = Math.abs((pos + off) - line)
                if (d < snapTolerance) and ((not best) or (d < best.d)):
                    best = {"d": d, "pos": line - off, "line": line}
            lines.forEach(_cb80dm_31)
        [0, size / 2, size].forEach(_cb80dm_30)
        return best
    bestSnap = _cb80dm_29
    sx = bestSnap(rawLeft, w, xs)
    if sx:
        finalLeft = sx.pos
        showGuideX = True
        guideXAt = sx.line
    sy = bestSnap(rawTop, h, ys)
    if sy:
        finalTop = sy.pos
        showGuideY = True
        guideYAt = sy.line
    finalLeft = Math.min((canvasRect.width / S) - 20, finalLeft)
    finalTop = Math.min((canvasRect.height / S) - 20, finalTop)
    draggedElement.left = finalLeft
    draggedElement.top = finalTop
    if guideX:
        guideX.style.display = "block" if showGuideX else "none"
        guideX.style.left = guideXAt + "px"
    if guideY:
        guideY.style.display = "block" if showGuideY else "none"
        guideY.style.top = guideYAt + "px"
    renderActiveSlide()
def stopDrag():
    if draggedElement and (not dragSavePending):
        renderThumbnails()
    draggedElement = None
    dragSavePending = False
    guideX = document.getElementById("guide-x")
    guideY = document.getElementById("guide-y")
    if guideX:
        guideX.style.display = "none"
    if guideY:
        guideY.style.display = "none"
def addNewSlide():
    saveState()
    playAeroClickSound(650, 0.08)
    slides.push({"id": f"slide-{Date.now().toString(36)}-{Math.random().toString(36).slice(2, 6)}", "title": f"Slide {slides.length + 1}", "background": "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)", "elements": [{"id": f"el-{Date.now().toString(36)}-{Math.random().toString(36).slice(2, 6)}", "type": "text", "content": "New Slide Header", "top": 130, "left": 180, "width": 300, "height": 40, "zIndex": 1, "fontSize": "28px", "color": "#ffffff"}]})
    activeSlideIndex = slides.length - 1
    renderThumbnails()
    renderActiveSlide()
def deleteCurrentSlide():
    saveState()
    playAeroClickSound(450, 0.08)
    if slides.length <= 1:
        return
    slides.splice(activeSlideIndex, 1)
    if activeSlideIndex >= slides.length:
        activeSlideIndex = slides.length - 1
    renderThumbnails()
    renderActiveSlide()
# ========================================================
# .KA FILE FORMAT — portable Amber decks!
# { app:'amber', kind:'slides', version:1, savedAt, activeSlideIndex, slides }
# ========================================================
KA_SHAPE_TYPES = ["rect", "rounded", "circle", "diamond", "triangle", "star", "heart", "hexagon", "arrow-right", "arrow-left", "speech", "plus", "chip", "ring", "pill", "burst", "shield"]
def sanitizeKaNumber(v, fallback):
    return v if (((typeof(v)) == "number") and isFinite(v)) else fallback
def sanitizeKaElement(raw):
    if (not raw) or ((typeof(raw)) != "object"):
        return None
    type = "shape" if (raw.type == "shape") else "text"
    shapeType = raw.shapeType if KA_SHAPE_TYPES.includes(raw.shapeType) else "rect"
    return {"id": raw.id if ((typeof(raw.id)) == "string") else f"el-{Date.now()}-{Math.random().toString(36).slice(2, 7)}", "type": type, "shapeType": shapeType, "content": raw.content if ((typeof(raw.content)) == "string") else "", "top": sanitizeKaNumber(raw.top, 100), "left": sanitizeKaNumber(raw.left, 100), "width": Math.max(10, sanitizeKaNumber(raw.width, 120)), "height": Math.max(10, sanitizeKaNumber(raw.height, 60)), "zIndex": sanitizeKaNumber(raw.zIndex, 1), "fontSize": raw.fontSize if ((typeof(raw.fontSize)) == "string") else "18px", "color": raw.color if ((typeof(raw.color)) == "string") else "#ffffff", "fillColor": raw.fillColor if ((typeof(raw.fillColor)) == "string") else "#38bdf8", "strokeSync": False if (raw.strokeSync == False) else True, "strokeColor": raw.strokeColor if ((typeof(raw.strokeColor)) == "string") else None, "strokeWidth": sanitizeKaNumber(raw.strokeWidth, 2), "cornerRadius": None if ((raw.cornerRadius is null) or (raw.cornerRadius == undefined)) else sanitizeKaNumber(raw.cornerRadius, None), "cornerRx": None if ((raw.cornerRx is null) or (raw.cornerRx == undefined)) else sanitizeKaNumber(raw.cornerRx, None), "cornerRy": None if ((raw.cornerRy is null) or (raw.cornerRy == undefined)) else sanitizeKaNumber(raw.cornerRy, None), "bgBlur": sanitizeKaNumber(raw.bgBlur, 0), "innerShadow": {"enabled": raw.innerShadow.enabled == True, "blur": sanitizeKaNumber(raw.innerShadow.blur, 6), "color": raw.innerShadow.color if ((typeof(raw.innerShadow.color)) == "string") else "rgba(0, 0, 0, 0.45)", "dx": sanitizeKaNumber(raw.innerShadow.dx, 0), "dy": sanitizeKaNumber(raw.innerShadow.dy, 2)} if (raw.innerShadow and ((typeof(raw.innerShadow)) == "object")) else None, "textAlign": raw.textAlign if ["left", "center", "right", "justify"].includes(raw.textAlign) else None, "fontFamily": raw.fontFamily.slice(0, 80) if ((typeof(raw.fontFamily)) == "string") else None, "lineHeight": raw.lineHeight if ((((typeof(raw.lineHeight)) == "number") and (raw.lineHeight >= 0.5)) and (raw.lineHeight <= 5)) else None, "rotation": raw.rotation if (((((typeof(raw.rotation)) == "number") and (raw.rotation >= (-360))) and (raw.rotation <= 360)) and (raw.rotation != 0)) else undefined, "flipX": True if (raw.flipX == True) else undefined, "flipY": True if (raw.flipY == True) else undefined, "opacity": raw.opacity if ((((typeof(raw.opacity)) == "number") and (raw.opacity >= 0.05)) and (raw.opacity < 1)) else undefined, "shadow": raw.shadow if (((typeof(raw.shadow)) == "string") and AMBER_SHADOWS[raw.shadow]) else undefined, "morphId": raw.morphId.slice(0, 80) if ((typeof(raw.morphId)) == "string") else None, "anims": sanitizeKaAnims(raw)}
# Element animations (entrance, emphasis, exit) ride inside .ka files!
KA_ANIM_EFFECTS = ["appear", "fade", "fly", "float", "zoom", "wipe", "bounce", "spin", "grow", "pulse", "teeter", "emSpin", "flash", "fadeOut", "flyOut", "zoomOut", "wipeOut", "shrinkOut"]
def sanitizeKaAnim(raw):
    if ((not raw) or ((typeof(raw)) != "object")) or (not KA_ANIM_EFFECTS.includes(raw.effect)):
        return None
    return {"effect": raw.effect, "dir": raw.dir if ["left", "right", "up", "down"].includes(raw.dir) else "up", "start": raw.start if ["click", "with", "after"].includes(raw.start) else "click", "duration": Math.max(0.05, Math.min(20, sanitizeKaNumber(raw.duration, 0.6))), "delay": Math.max(0, Math.min(60, sanitizeKaNumber(raw.delay, 0))), "order": sanitizeKaNumber(raw.order, 0)}
# Slide comment threads (from collaborators) ride inside .ka files too!
def sanitizeKaComments(raw):
    if not Array.isArray(raw):
        return []
    def _cb80dm_32(c):
        if ((not c) or ((typeof(c.id)) != "string")) or (not Array.isArray(c.items)):
            return None
        def _cb80dm_33(it):
            return {"by": String(it.by or "").slice(0, 40), "name": String(it.name or "Someone").slice(0, 24), "text": String(it.text or "").slice(0, 2000), "at": it.at if ((typeof(it.at)) == "number") else 0}
        return {"id": c.id.slice(0, 40), "items": c.items.slice(0, 100).map(_cb80dm_33)}
    return raw.slice(0, 200).map(_cb80dm_32).filter(Boolean)
# An object can have SEVERAL animations (Float In, then Teeter, then Fade Out)!
# Older decks stored a single "anim": it converts to a one-item list!
def sanitizeKaAnims(raw):
    list = raw.anims if Array.isArray(raw.anims) else ([raw.anim] if raw.anim else [])
    return list.map(sanitizeKaAnim).filter(Boolean).slice(0, 20)
# Slide transitions (Fade, Push, Morph...) ride inside .ka files too!
KA_TRANSITIONS = ["none", "fade", "push", "wipe", "split", "reveal", "cover", "zoom", "flip", "cube", "gallery", "morph", "vortex"]
def sanitizeKaTransition(raw):
    if (((not raw) or ((typeof(raw)) != "object")) or (not KA_TRANSITIONS.includes(raw.type))) or (raw.type == "none"):
        return None
    after = raw.advanceAfter
    return {"type": raw.type, "dir": raw.dir if ["left", "right", "up", "down"].includes(raw.dir) else "left", "duration": Math.max(0.1, Math.min(10, sanitizeKaNumber(raw.duration, 0.8))), "advanceAfter": Math.min(600, after) if ((((typeof(after)) == "number") and isFinite(after)) and (after >= 0)) else None}
def sanitizeKaSlide(raw):
    if (not raw) or ((typeof(raw)) != "object"):
        return None
    elements = raw.elements.map(sanitizeKaElement).filter(Boolean) if Array.isArray(raw.elements) else []
    return {"id": raw.id if ((typeof(raw.id)) == "string") else f"slide-{Date.now()}", "title": raw.title if ((typeof(raw.title)) == "string") else "Untitled Slide", "background": raw.background if ((typeof(raw.background)) == "string") else "linear-gradient(180deg, #fbbf24 0%, #d97706 100%)", "elements": elements, "transition": sanitizeKaTransition(raw.transition), "notes": raw.notes.slice(0, 20000) if ((typeof(raw.notes)) == "string") else "", "hidden": raw.hidden == True, "comments": sanitizeKaComments(raw.comments), **sanitizeKaInk(raw.ink)}
# Annotate drawings (amber-annotate.js): strokes of { t ink, c color, w width, d path in slide pixels }
def sanitizeKaInk(raw):
    if not Array.isArray(raw):
        return {}
    ink = raw.filter(lambda s: ((s and ((typeof(s.d)) == "string")) and (s.d.length < 200000)) and regex("^[MLQl0-9 .\\-]+$", "").test(s.d)).slice(0, 2000).map(lambda s: {"t": String(s.t or "pen").slice(0, 40), "c": String(s.c or "red").slice(0, 20), "w": Math.max(0.5, Math.min(60, parseFloat(s.w) or 4)), "d": s.d})
    return {"ink": ink} if ink.length else {}
def exportKaFile():
    playAeroClickSound(850, 0.12)
    payload = {"app": "amber", "kind": "slides", "version": 1, "savedAt": new Date().toISOString(), "activeSlideIndex": activeSlideIndex, "slides": slides}
    blob = new Blob([JSON.stringify(payload, None, 2)], {"type": "application/json"})
    rawTitle = (slides[activeSlideIndex] and slides[activeSlideIndex].title) or "amber-deck"
    slug = rawTitle.replace(regex("<[^>]*>", "g"), "").replace(regex("[^\\w\\- ]+", "g"), "").trim().replace(regex("\\s+", "g"), "-").slice(0, 40) or "amber-deck"
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = slug + ".ka"
    document.body.appendChild(a)
    a.click()
    a.remove()
    setTimeout(lambda: URL.revokeObjectURL(a.href), 2000)
def importKaFile(e):
    input = e.target
    f = input.files and input.files[0]
    input.value = ""
    if not f:
        return
    reader = new FileReader()
    @arrow
    def _cb80dm_34():
        try:
            const data = JSON.parse(reader.result)
            # Tolerate both full .ka documents and bare slide arrays!
            const deck = data if Array.isArray(data) else data.slides
            if (not Array.isArray(deck)) or (not deck.length):
                raise new Error("empty deck")
            const clean = deck.map(sanitizeKaSlide).filter(Boolean)
            if not clean.length:
                raise new Error("empty deck")
            saveState()
            slides = clean
            const wantIdx = data.activeSlideIndex if (data and (not Array.isArray(data))) else 0
            activeSlideIndex = Math.max(0, Math.min(clean.length - 1, wantIdx | 0))
            activeElementId = None
            editingElementId = None
            renderThumbnails()
            renderActiveSlide()
            playAeroClickSound(850, 0.12)
        except Exception as err:
            playAeroClickSound(300, 0.15)
            alert("Could not open that .ka file!")
    reader.onload = _cb80dm_34
    reader.readAsText(f)
# The file "Keep a file on this computer" writes and reads: a .ka deck, the same as File > Save
def _cb80dm_35():
    return JSON.stringify({"app": "amber", "kind": "slides", "version": 1, "savedAt": new Date().toISOString(), "activeSlideIndex": activeSlideIndex, "slides": slides}, None, 2)
def _cb80dm_36(text):
    data = JSON.parse(text)
    deck = data if Array.isArray(data) else data.slides
    if (not Array.isArray(deck)) or (not deck.length):
        raise new Error("empty deck")
    clean = deck.map(sanitizeKaSlide).filter(Boolean)
    if not clean.length:
        raise new Error("empty deck")
    slides = clean
    wantIdx = data.activeSlideIndex if (data and (not Array.isArray(data))) else 0
    activeSlideIndex = Math.max(0, Math.min(clean.length - 1, wantIdx | 0))
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
window.radiiFileFormat = {"ext": ".ka", "mime": "application/json", "make": _cb80dm_35, "load": _cb80dm_36}
def addTextBox():
    saveState()
    playAeroClickSound(750, 0.1)
    newId = f"el-{Date.now().toString(36)}-{Math.random().toString(36).slice(2, 6)}"
    slides[activeSlideIndex].elements.push({"id": newId, "type": "text", "content": "New Text Box", "top": 80, "left": 80, "width": 180, "height": 40, "zIndex": slides[activeSlideIndex].elements.length + 1, "fontSize": "18px", "color": "#ffffff"})
    activeElementId = newId
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
def changeActiveFontSize(size):
    if not activeElementId:
        return
    saveState()
    el = slides[activeSlideIndex].elements.find(lambda item: item.id == activeElementId)
    if el:
        el.fontSize = size
        renderActiveSlide()
def changeActiveTextColor(color):
    if not activeElementId:
        return
    saveState()
    el = slides[activeSlideIndex].elements.find(lambda item: item.id == activeElementId)
    if el:
        el.color = color
        renderActiveSlide()
# ========================================================
# CUSTOM RGBA COLOR PICKER — 4 sliders (R, G, B, A)!
# Each track previews its own channel ramp live!
# The RGBA tag is typable: copy it out, paste one in!
# ========================================================
rgbaTarget = "text"
rgbaState = {"r": 255, "g": 255, "b": 255, "a": 1}
rgbaSavedThisOpen = False
pickerMode = "rgba"
try:
    if localStorage.getItem("amber_picker_mode") == "hsva":
        pickerMode = "hsva"
except Exception as e:
    pass
# Remembers exact HSV slider positions so integer rounding never jitters the thumb!
lastHsv = None
def setPickerMode(mode):
    if (mode != "rgba") and (mode != "hsva"):
        return
    pickerMode = mode
    lastHsv = None
    try:
        localStorage.setItem("amber_picker_mode", mode)
    except Exception as e:
        pass
    playAeroClickSound(550, 0.06)
    document.getElementById("rgba-mode-rgba").classList.toggle("active", mode == "rgba")
    document.getElementById("rgba-mode-hsva").classList.toggle("active", mode == "hsva")
    refreshRgbaUI(False)
def rgbaTargetDefaults():
    if rgbaTarget == "stroke":
        return "#7dd3fc"
    if rgbaTarget == "innershadow":
        return "rgba(0, 0, 0, 0.5)"
    if rgbaTarget == "fill":
        const el = rgbaCurrentElement()
        if el and (el.shapeType == "chip"):
            return "#ffffff"
        return "#38bdf8"
    return "#ffffff"
def rgbaCurrentElement():
    if not activeElementId:
        return None
    return slides[activeSlideIndex].elements.find(lambda item: item.id == activeElementId) or None
def rgbaShapeElement():
    el = rgbaCurrentElement()
    return el if (el and (el.type == "shape")) else None
def rgbaElementColor(el):
    if not el:
        return rgbaTargetDefaults()
    if rgbaTarget == "fill":
        return (el.fillColor or el.color) or rgbaTargetDefaults()
    if rgbaTarget == "stroke":
        if (el.strokeSync == False) and el.strokeColor:
            return el.strokeColor
        return syncedStrokePreview(el.fillColor)
    if rgbaTarget == "innershadow":
        return (el.innerShadow and el.innerShadow.color) or rgbaTargetDefaults()
    return el.color or rgbaTargetDefaults()
def toggleRgbaPicker(e, target):
    if e:
        e.stopPropagation()
    playAeroClickSound(750, 0.1)
    popup = document.getElementById("rgba-picker-popup")
    if not popup:
        return
    @arrow
    def _cb80dm_37(id):
        p = document.getElementById(id)
        if p:
            p.classList.remove("show")
    ["shapes-popup", "snap-popup", "fill-popup"].forEach(_cb80dm_37)
    # Tapping the active target's button again closes the panel!
    if popup.classList.contains("show") and (rgbaTarget == target):
        closeRgbaPicker()
        return
    rgbaTarget = target
    rgbaSavedThisOpen = False
    lastHsv = None
    parsed = parseColorComponents(rgbaElementColor(rgbaCurrentElement()))
    rgbaState = parsed or parseColorComponents(rgbaTargetDefaults())
    titles = {"text": "TEXT COLOR", "fill": "FILL COLOR", "stroke": "STROKE COLOR", "innershadow": "INNER SHADOW"}
    document.getElementById("rgba-picker-title").innerText = titles[target] or "TEXT COLOR"
    refreshRgbaUI(False)
    popup.classList.add("show")
def closeRgbaPicker():
    popup = document.getElementById("rgba-picker-popup")
    if popup and popup.classList.contains("show"):
        popup.classList.remove("show")
        renderThumbnails()
def refreshRgbaUI(skipTag):
    s = rgbaState
    $ = lambda id: document.getElementById(id)
    if pickerMode == "hsva":
        const hsv = lastHsv or rgbToHsv(s.r, s.g, s.b)
        const aPct = Math.round(s.a * 100)
        # Relabel channels + ranges for HSV!
        const c0 = $("rgba-c0")
        const c1 = $("rgba-c1")
        const c2 = $("rgba-c2")
        c0.innerText = "H"
        c0.className = "rgba-chan rgba-h"
        c1.innerText = "S"
        c1.className = "rgba-chan rgba-s"
        c2.innerText = "V"
        c2.className = "rgba-chan rgba-v"
        const rS = $("rgba-r")
        const gS = $("rgba-g")
        const bS = $("rgba-b")
        rS.max = 360
        gS.max = 100
        bS.max = 100
        rS.value = hsv.h
        gS.value = hsv.s
        bS.value = hsv.v
        $("rgba-a").value = aPct
        $("rgba-r-val").innerText = hsv.h + "°"
        $("rgba-g-val").innerText = hsv.s + "%"
        $("rgba-b-val").innerText = hsv.v + "%"
        $("rgba-a-val").innerText = aPct
        # Hue rainbow ramp, then saturation / value ramps for THIS hue!
        @arrow
        def _cb80dm_38(h2, s2, v2):
            c = hsvToRgb(h2, s2, v2)
            return f"rgb({c.r}, {c.g}, {c.b})"
        const at = _cb80dm_38
        rS.style.background = "linear-gradient(90deg, hsl(0,100%,50%), hsl(60,100%,50%), hsl(120,100%,50%), hsl(180,100%,50%), hsl(240,100%,50%), hsl(300,100%,50%), hsl(360,100%,50%))"
        gS.style.background = f"linear-gradient(90deg, {at(hsv.h, 0, hsv.v)}, {at(hsv.h, 100, hsv.v)})"
        bS.style.background = f"linear-gradient(90deg, {at(hsv.h, hsv.s, 0)}, {at(hsv.h, hsv.s, 100)})"
        $("rgba-a").style.background = f"linear-gradient(90deg, rgba({s.r}, {s.g}, {s.b}, 0), rgba({s.r}, {s.g}, {s.b}, 1)), " + "conic-gradient(#d4d4d4 25%, #ffffff 0 50%, #d4d4d4 0 75%, #ffffff 0) 0 0 / 14px 14px"
        $("rgba-preview").style.background = rgbaString(s)
        if not skipTag:
            const tag = $("rgba-tag-input")
            # Tag mirrors the exact slider values (no rounding drift)!
            if document.activeElement != tag:
                tag.value = f"hsva({hsv.h}, {hsv.s}%, {hsv.v}%, {Math.round(s.a * 100) / 100})"
    else:
        const c0 = $("rgba-c0")
        const c1 = $("rgba-c1")
        const c2 = $("rgba-c2")
        c0.innerText = "R"
        c0.className = "rgba-chan rgba-r"
        c1.innerText = "G"
        c1.className = "rgba-chan rgba-g"
        c2.innerText = "B"
        c2.className = "rgba-chan rgba-b"
        const rS = $("rgba-r")
        const gS = $("rgba-g")
        const bS = $("rgba-b")
        rS.max = 255
        gS.max = 255
        bS.max = 255
        rS.value = s.r
        gS.value = s.g
        bS.value = s.b
        $("rgba-a").value = Math.round(s.a * 100)
        $("rgba-r-val").innerText = s.r
        $("rgba-g-val").innerText = s.g
        $("rgba-b-val").innerText = s.b
        $("rgba-a-val").innerText = Math.round(s.a * 100)
        # Live channel ramps: each track shows its own 0→max gradient!
        rS.style.background = f"linear-gradient(90deg, rgba(0, {s.g}, {s.b}, 1), rgba(255, {s.g}, {s.b}, 1))"
        gS.style.background = f"linear-gradient(90deg, rgba({s.r}, 0, {s.b}, 1), rgba({s.r}, 255, {s.b}, 1))"
        bS.style.background = f"linear-gradient(90deg, rgba({s.r}, {s.g}, 0, 1), rgba({s.r}, {s.g}, 255, 1))"
        $("rgba-a").style.background = f"linear-gradient(90deg, rgba({s.r}, {s.g}, {s.b}, 0), rgba({s.r}, {s.g}, {s.b}, 1)), " + "conic-gradient(#d4d4d4 25%, #ffffff 0 50%, #d4d4d4 0 75%, #ffffff 0) 0 0 / 14px 14px"
        $("rgba-preview").style.background = rgbaString(s)
        if not skipTag:
            const tag = $("rgba-tag-input")
            if document.activeElement != tag:
                tag.value = rgbaString(s)
    updatePickerDots()
def applyRgbaState():
    el = rgbaCurrentElement()
    if not el:
        return
    # One undo step per picker visit — slider drags stay fluid!
    if not rgbaSavedThisOpen:
        saveState()
        rgbaSavedThisOpen = True
    css = rgbaString(rgbaState)
    if rgbaTarget == "fill":
        el.fillColor = css
    elif rgbaTarget == "stroke":
        # Hand-picking a stroke breaks Sync (no visual jump — same color)!
        el.strokeSync = False
        el.strokeColor = css
    elif rgbaTarget == "innershadow":
        # Hand-picking a shadow color wakes the shadow up!
        if not el.innerShadow:
            el.innerShadow = defaultInnerShadow()
        el.innerShadow.color = css
        el.innerShadow.enabled = True
        refreshFillPanel()
    else:
        el.color = css
    renderActiveSlide()
    updatePickerDots()
def onRgbaSliderInput():
    aPct = parseInt(document.getElementById("rgba-a").value, 10)
    if pickerMode == "hsva":
        const h = parseInt(document.getElementById("rgba-r").value, 10)
        const sv = parseInt(document.getElementById("rgba-g").value, 10)
        const vv = parseInt(document.getElementById("rgba-b").value, 10)
        lastHsv = {"h": h, "s": sv, "v": vv}
        const rgb = hsvToRgb(h, sv, vv)
        rgbaState = {"r": rgb.r, "g": rgb.g, "b": rgb.b, "a": Math.round(aPct) / 100}
    else:
        rgbaState = {"r": parseInt(document.getElementById("rgba-r").value, 10), "g": parseInt(document.getElementById("rgba-g").value, 10), "b": parseInt(document.getElementById("rgba-b").value, 10), "a": Math.round(aPct) / 100}
    applyRgbaState()
    refreshRgbaUI(False)
def onRgbaTagInput():
    tag = document.getElementById("rgba-tag-input")
    parsed = parseColorComponents(tag.value)
    if not parsed:
        return
    # Keep the user's typed text intact while they type — just drive sliders!
    rgbaState = parsed
    lastHsv = None
    applyRgbaState()
    refreshRgbaUI(True)
def updatePickerDots():
    textDot = document.getElementById("text-color-dot")
    el = rgbaCurrentElement()
    if textDot:
        textDot.style.background = (el and el.color) or "#ffffff"
    refreshFillDots()
def refreshFillDots():
    el = rgbaCurrentElement()
    fill = (el and (el.fillColor or el.color)) or "#38bdf8"
    sync = (not el) or (el.strokeSync != False)
    stroke = syncedStrokePreview(el and el.fillColor) if sync else ((el and el.strokeColor) or syncedStrokePreview(el and el.fillColor))
    @arrow
    def _cb80dm_39(id):
        d = document.getElementById(id)
        if d:
            d.style.background = fill
    ["fill-btn-dot", "fill-dot"].forEach(_cb80dm_39)
    sDot = document.getElementById("stroke-dot")
    if sDot:
        sDot.style.background = stroke
    iDot2 = document.getElementById("inner-dot")
    if iDot2:
        iDot2.style.background = ((el and el.innerShadow) and el.innerShadow.color) or "rgba(0, 0, 0, 0.45)"
# ========================================================
# FILL & STROKE DROPDOWN PANEL
# ========================================================
fillSavedThisOpen = False
def toggleFillPopup(e):
    if e:
        e.stopPropagation()
    playAeroClickSound(750, 0.1)
    popup = document.getElementById("fill-popup")
    if not popup:
        return
    @arrow
    def _cb80dm_40(id):
        p = document.getElementById(id)
        if p:
            p.classList.remove("show")
    ["shapes-popup", "snap-popup"].forEach(_cb80dm_40)
    closeRgbaPicker()
    if popup.classList.contains("show"):
        popup.classList.remove("show")
        renderThumbnails()
        return
    fillSavedThisOpen = False
    refreshFillPanel()
    popup.classList.add("show")
def closeFillPopup():
    popup = document.getElementById("fill-popup")
    if popup and popup.classList.contains("show"):
        popup.classList.remove("show")
        renderThumbnails()
def refreshFillPanel():
    popup = document.getElementById("fill-popup")
    if not popup:
        return
    el = rgbaShapeElement()
    popup.classList.toggle("no-shape", not el)
    fill = (el and (el.fillColor or el.color)) or "#38bdf8"
    sync = (not el) or (el.strokeSync != False)
    stroke = syncedStrokePreview(el and el.fillColor) if sync else ((el and el.strokeColor) or syncedStrokePreview(el and el.fillColor))
    width = el.strokeWidth if ((el and (el.strokeWidth != undefined)) and (el.strokeWidth is not null)) else 2
    fillDot = document.getElementById("fill-dot")
    if fillDot:
        fillDot.style.background = fill
    strokeDot = document.getElementById("stroke-dot")
    if strokeDot:
        strokeDot.style.background = stroke
    syncBox = document.getElementById("stroke-sync-box")
    if syncBox:
        syncBox.checked = sync
    strokeRow = document.getElementById("stroke-row")
    if strokeRow:
        strokeRow.classList.toggle("synced", sync)
    wSlider = document.getElementById("stroke-width")
    if wSlider:
        wSlider.value = width
    wVal = document.getElementById("stroke-width-val")
    if wVal:
        wVal.innerText = width
    blur = (el and el.bgBlur) or 0
    bSlider = document.getElementById("bg-blur")
    if bSlider:
        bSlider.value = blur
    bVal = document.getElementById("bg-blur-val")
    if bVal:
        bVal.innerText = blur
    inner = (el and el.innerShadow) or defaultInnerShadow()
    iBox = document.getElementById("inner-shadow-box")
    if iBox:
        iBox.checked = inner.enabled == True
    iOpts = document.getElementById("inner-shadow-opts")
    if iOpts:
        iOpts.hidden = inner.enabled != True
    iBlur = document.getElementById("inner-blur")
    if iBlur:
        iBlur.value = inner.blur
    iBlurVal = document.getElementById("inner-blur-val")
    if iBlurVal:
        iBlurVal.innerText = inner.blur
    iDot = document.getElementById("inner-dot")
    if iDot:
        iDot.style.background = inner.color
    iDx = document.getElementById("inner-dx")
    if iDx:
        iDx.value = inner.dx
    iDxVal = document.getElementById("inner-dx-val")
    if iDxVal:
        iDxVal.innerText = inner.dx
    iDy = document.getElementById("inner-dy")
    if iDy:
        iDy.value = inner.dy
    iDyVal = document.getElementById("inner-dy-val")
    if iDyVal:
        iDyVal.innerText = inner.dy
    refreshFillDots()
def openFillPicker(e, target):
    if e:
        e.stopPropagation()
    el = rgbaShapeElement()
    if not el:
        return
    if (target == "stroke") and (el.strokeSync != False):
        # Slick: picking a stroke auto-breaks Sync with zero visual jump!
        saveState()
        fillSavedThisOpen = True
        el.strokeSync = False
        el.strokeColor = syncedStrokePreview(el.fillColor)
        renderActiveSlide()
        refreshFillPanel()
    popup = document.getElementById("fill-popup")
    if popup:
        popup.classList.remove("show")
    toggleRgbaPicker(None, target)
def toggleStrokeSync(checked):
    el = rgbaShapeElement()
    if not el:
        return
    saveState()
    fillSavedThisOpen = True
    el.strokeSync = checked
    if (not checked) and (not el.strokeColor):
        el.strokeColor = syncedStrokePreview(el.fillColor)
    playAeroClickSound(650 if checked else 450, 0.08)
    renderActiveSlide()
    refreshFillPanel()
def onStrokeWidthInput():
    el = rgbaShapeElement()
    if not el:
        return
    if not fillSavedThisOpen:
        saveState()
        fillSavedThisOpen = True
    el.strokeWidth = parseInt(document.getElementById("stroke-width").value, 10)
    document.getElementById("stroke-width-val").innerText = el.strokeWidth
    renderActiveSlide()
def onBgBlurInput():
    el = rgbaShapeElement()
    if not el:
        return
    if not fillSavedThisOpen:
        saveState()
        fillSavedThisOpen = True
    el.bgBlur = parseInt(document.getElementById("bg-blur").value, 10)
    document.getElementById("bg-blur-val").innerText = el.bgBlur
    renderActiveSlide()
def ensureInnerShadow(el):
    if not el.innerShadow:
        el.innerShadow = defaultInnerShadow()
    return el.innerShadow
def toggleInnerShadow(checked):
    el = rgbaShapeElement()
    if not el:
        return
    saveState()
    fillSavedThisOpen = True
    ensureInnerShadow(el).enabled = checked
    playAeroClickSound(650 if checked else 450, 0.08)
    renderActiveSlide()
    refreshFillPanel()
def onInnerBlurInput():
    el = rgbaShapeElement()
    if not el:
        return
    if not fillSavedThisOpen:
        saveState()
        fillSavedThisOpen = True
    ensureInnerShadow(el).blur = parseInt(document.getElementById("inner-blur").value, 10)
    document.getElementById("inner-blur-val").innerText = ensureInnerShadow(el).blur
    renderActiveSlide()
def onInnerOffsetInput():
    el = rgbaShapeElement()
    if not el:
        return
    if not fillSavedThisOpen:
        saveState()
        fillSavedThisOpen = True
    s = ensureInnerShadow(el)
    s.dx = parseInt(document.getElementById("inner-dx").value, 10)
    s.dy = parseInt(document.getElementById("inner-dy").value, 10)
    document.getElementById("inner-dx-val").innerText = s.dx
    document.getElementById("inner-dy-val").innerText = s.dy
    renderActiveSlide()
def initRgbaPicker():
    document.getElementById("rgba-mode-rgba").classList.toggle("active", pickerMode == "rgba")
    document.getElementById("rgba-mode-hsva").classList.toggle("active", pickerMode == "hsva")
    @arrow
    def _cb80dm_41(id):
        slider = document.getElementById(id)
        if slider:
            slider.addEventListener("input", onRgbaSliderInput)
    ["rgba-r", "rgba-g", "rgba-b", "rgba-a"].forEach(_cb80dm_41)
    tag = document.getElementById("rgba-tag-input")
    if tag:
        tag.addEventListener("input", onRgbaTagInput)
        # Click-to-copy: select the whole tag for one-gesture copying!
        @arrow
        def _cb80dm_42():
            try:
                tag.select()
            except Exception as e:
                pass
        tag.addEventListener("focus", _cb80dm_42)
        @arrow
        def _cb80dm_43(e):
            if e.key == "Enter":
                tag.blur()
            e.stopPropagation()
        tag.addEventListener("keydown", _cb80dm_43)
    # Outside clicks close the panel (inside clicks keep sampling colors!)!
    @arrow
    def _cb80dm_44(e):
        popup = document.getElementById("rgba-picker-popup")
        if (not popup) or (not popup.classList.contains("show")):
            return
        if e.target.closest("#rgba-picker-popup"):
            return
        if e.target.closest("#text-color-btn"):
            return
        closeRgbaPicker()
    document.addEventListener("click", _cb80dm_44)
    wSlider = document.getElementById("stroke-width")
    if wSlider:
        wSlider.addEventListener("input", onStrokeWidthInput)
    bSlider = document.getElementById("bg-blur")
    if bSlider:
        bSlider.addEventListener("input", onBgBlurInput)
    @arrow
    def _cb80dm_45(id):
        s = document.getElementById(id)
        if s:
            s.addEventListener("input", onInnerBlurInput)
    ["inner-blur"].forEach(_cb80dm_45)
    @arrow
    def _cb80dm_46(id):
        s = document.getElementById(id)
        if s:
            s.addEventListener("input", onInnerOffsetInput)
    ["inner-dx", "inner-dy"].forEach(_cb80dm_46)
    # Outside clicks close the Fill panel (inside clicks keep tweaking!)!
    @arrow
    def _cb80dm_47(e):
        popup = document.getElementById("fill-popup")
        if (not popup) or (not popup.classList.contains("show")):
            return
        if e.target.closest("#fill-popup"):
            return
        if e.target.closest("#fill-btn"):
            return
        closeFillPopup()
    document.addEventListener("click", _cb80dm_47)
def changeBackground(gradientStr):
    saveState()
    playAeroClickSound(650, 0.08)
    slides[activeSlideIndex].background = gradientStr
    renderThumbnails()
    renderActiveSlide()
def toggleSidebar():
    playAeroClickSound(450, 0.1)
    document.getElementById("sidebar").classList.toggle("collapsed")
def startPresentation():
    playAeroClickSound(850, 0.12)
    document.getElementById("presentation-overlay").style.display = "flex"
    renderPresentationSlide()
def exitPresentation():
    playAeroClickSound(450, 0.08)
    document.getElementById("presentation-overlay").style.display = "none"
def renderPresentationSlide():
    stage = document.getElementById("presentation-canvas")
    currentSlide = slides[activeSlideIndex]
    stage.style.background = currentSlide.background
    stage.innerHTML = ""
    @arrow
    def _cb80dm_48(el):
        div = document.createElement("div")
        div.className = "slide-element"
        div.style.top = el.top + "px"
        div.style.left = el.left + "px"
        if el.width:
            div.style.width = el.width + "px"
        if el.height:
            div.style.height = el.height + "px"
        div.style.zIndex = el.zIndex or 1
        div.style.fontSize = el.fontSize or "18px"
        div.style.color = el.color or "#ffffff"
        div.style.border = "none"
        if el.type == "shape":
            const svgContainer = document.createElement("div")
            svgContainer.className = "slide-svg-container"
            if el.shapeType == "chip":
                svgContainer.classList.add("chip-glass")
                const chipR = cornerRadiiFor(el)
                svgContainer.style.borderRadius = ((chipR.rx + "% / ") + chipR.ry) + "%"
            const pStroke = computeStrokeFor(el)
            svgContainer.innerHTML = getSvgShapeMarkup(el.shapeType, el.fillColor or "#38bdf8", pStroke.css, pStroke.width, cornerRadiiFor(el), computeInnerFor(el))
            applyBgBlur(svgContainer, el)
            div.appendChild(svgContainer)
        div.innerHTML += f"<span class=\"slide-text-content\">{el.content}</span>"
        stage.appendChild(div)
    currentSlide.elements.forEach(_cb80dm_48)
    document.getElementById("present-slide-counter").innerText = f"Slide {activeSlideIndex + 1} / {slides.length}"
def nextSlide():
    playAeroClickSound(600, 0.06)
    if activeSlideIndex < (slides.length - 1):
        activeSlideIndex += 1
        renderPresentationSlide()
def prevSlide():
    playAeroClickSound(600, 0.06)
    if activeSlideIndex > 0:
        activeSlideIndex -= 1
        renderPresentationSlide()
# Hooks for add-ons
window.Amber = window.Amber or {}
window.Amber.getSlides = lambda: slides
window.Amber.getActiveSlideIndex = lambda: activeSlideIndex
window.Amber.applyBackground = lambda bg: changeBackground(bg)
@arrow
def _cb80dm_49(slide):
    saveState()
    copy = JSON.parse(JSON.stringify(slide))
    copy.id = f"slide-{Date.now()}"
    @arrow
    def _cb80dm_50(el):
        el.id = f"el-{Date.now()}-{Math.random().toString(36).slice(2, 7)}"
    copy.elements.forEach(_cb80dm_50)
    slides.splice(activeSlideIndex + 1, 0, copy)
    activeSlideIndex = activeSlideIndex + 1
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
window.Amber.insertSlide = _cb80dm_49
@arrow
def _cb80dm_51(shapeType, def_):
    if (typeof(addShape)) == "function":
        addShape(shapeType)
window.Amber.addShapeType = _cb80dm_51
@arrow
def _cb80dm_52():
    renderThumbnails()
    renderActiveSlide()
window.Amber.refresh = _cb80dm_52
@arrow
def _cb80dm_53(i):
    if (i < 0) or (i >= slides.length):
        return
    activeSlideIndex = i
    activeElementId = None
    editingElementId = None
    renderThumbnails()
    renderActiveSlide()
window.Amber.goToSlide = _cb80dm_53
window.Amber.saveNow = lambda: amberSaveNow()
# Restore the autosaved deck (runs before DOMContentLoaded renders it)!
amberRestoreDeck()
