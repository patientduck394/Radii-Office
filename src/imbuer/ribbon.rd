# radix: js
# ribbon.js — Imbuer's Excel-style chrome: icons, ribbon commands, menus,
# color palettes, dialogs, clipboard, Keydown toolbar, formula autocomplete,
# sheet tabs, status bar, find & replace and the File backstage!
# (Grid, selection and editing live in app.js; charts, conditional
# formatting, sort/filter and templates live in features.js!)
# ==========================================
# ICONS (24×24 strokes)
# ==========================================
ICONS = {"save": "<path d=\"M5 3h11l3 3v13a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z\"/><path d=\"M7 3v5h8V3M7 21v-7h10v7\"/>", "undo": "<path d=\"M9 14L4 9l5-5\"/><path d=\"M4 9h11a5 5 0 0 1 0 10h-3\"/>", "redo": "<path d=\"M15 14l5-5-5-5\"/><path d=\"M20 9H9a5 5 0 0 0 0 10h3\"/>", "search": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5\"/>", "diagram": "<rect x=\"3\" y=\"3\" width=\"8\" height=\"6\" rx=\"1.5\"/><rect x=\"13\" y=\"15\" width=\"8\" height=\"6\" rx=\"1.5\"/><path d=\"M7 9v6h6M17 15V9h-4\"/>", "chevUp": "<path d=\"M6 15l6-6 6 6\"/>", "chevDown": "<path d=\"M6 9l6 6 6-6\"/>", "paste": "<rect x=\"5\" y=\"4\" width=\"14\" height=\"17\" rx=\"2\"/><path d=\"M9 2h6v4H9z\"/><path d=\"M8.5 11h7M8.5 15h4.5\"/>", "cut": "<circle cx=\"6\" cy=\"18\" r=\"3\"/><circle cx=\"18\" cy=\"18\" r=\"3\"/><path d=\"M8.2 16L18 3M15.8 16L6 3\"/>", "copy": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"13\" rx=\"2\"/><path d=\"M16 8V5a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h2\"/>", "brush": "<path d=\"M18.4 2.6l3 3-9.2 9.2-3-3z\"/><path d=\"M9.2 11.8c-2.9 0-4.7 2-4.7 4.6 0 1.6-1 3-2 3.1 2.2 1.2 6 .9 7.9-1 1.4-1.4 1.8-2.8 1.8-3.7\"/>", "growFont": "<path d=\"M2.5 19L8 5l5.5 14M4.6 14h6.8\"/><path d=\"M16 10l3-3 3 3M19 7v9\"/>", "shrinkFont": "<path d=\"M2.5 19L8 5l5.5 14M4.6 14h6.8\"/><path d=\"M16 13l3 3 3-3M19 16V7\"/>", "borders": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" stroke-dasharray=\"1.5 2.5\"/><path d=\"M3 20.5h18\" stroke-width=\"2.6\"/>", "bucket": "<path d=\"M4.5 12.5l7-7 7.5 7.5-7 7z\"/><path d=\"M11.5 5.5L8.5 2.5\"/><path d=\"M4.5 12.5h14.5\"/><path d=\"M20.5 15.5s1.8 2.3 1.8 3.6a1.8 1.8 0 0 1-3.6 0c0-1.3 1.8-3.6 1.8-3.6z\"/>", "vTop": "<path d=\"M4 3.5h16M12 21V8M8 12l4-4 4 4\"/>", "vMid": "<path d=\"M4 12h16M12 3v5.5M12 21v-5.5M9 5.5l3 3 3-3M9 18.5l3-3 3 3\"/>", "vBot": "<path d=\"M4 20.5h16M12 3v13M8 12l4 4 4-4\"/>", "wrap": "<path d=\"M3 6h18M3 12h14.5a3.5 3.5 0 0 1 0 7H13M3 18h6\"/><path d=\"M15 16.5L12.5 19l2.5 2.5\"/>", "aLeft": "<path d=\"M3 5h18M3 10h12M3 15h18M3 20h12\"/>", "aCenter": "<path d=\"M3 5h18M6 10h12M3 15h18M6 20h12\"/>", "aRight": "<path d=\"M3 5h18M9 10h12M3 15h18M9 20h12\"/>", "indent": "<path d=\"M3 5h18M11 10h10M11 15h10M3 20h18M3 9l4 3-4 3\"/>", "outdent": "<path d=\"M3 5h18M11 10h10M11 15h10M3 20h18M7 9l-4 3 4 3\"/>", "checkbox": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4\"/><path d=\"M7.5 12.5l3 3 6-7\"/>", "decMore": "<text x=\"1\" y=\"10\" font-size=\"9\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">.0</text><text x=\"7\" y=\"21\" font-size=\"9\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">.00</text><path d=\"M3 15.5h3l-1.5-1.5M6 15.5L4.5 17\"/>", "decLess": "<text x=\"1\" y=\"10\" font-size=\"9\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">.00</text><text x=\"10\" y=\"21\" font-size=\"9\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">.0</text><path d=\"M8 15.5H5l1.5-1.5M5 15.5L6.5 17\"/>", "condFormat": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 9h18M3 15h18M9 3v18\"/><rect x=\"11\" y=\"4.8\" width=\"8\" height=\"2.6\" rx=\".6\" fill=\"#ed7d31\" stroke=\"none\"/><rect x=\"11\" y=\"10.8\" width=\"5\" height=\"2.6\" rx=\".6\" fill=\"#4472c4\" stroke=\"none\"/><rect x=\"11\" y=\"16.8\" width=\"7\" height=\"2.6\" rx=\".6\" fill=\"#70ad47\" stroke=\"none\"/>", "table": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 9.5h18M3 14.8h18M9 9.5V20M15 9.5V20\"/><path d=\"M3 6a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v3.5H3z\" fill=\"currentColor\" opacity=\".3\" stroke=\"none\"/>", "cellStyles": "<rect x=\"3\" y=\"5\" width=\"8\" height=\"6\" rx=\"1.2\" fill=\"#c6efce\" stroke=\"#2e7d32\"/><rect x=\"13\" y=\"5\" width=\"8\" height=\"6\" rx=\"1.2\" fill=\"#ffc7ce\" stroke=\"#9c0006\"/><rect x=\"3\" y=\"13\" width=\"8\" height=\"6\" rx=\"1.2\" fill=\"#ffeb9c\" stroke=\"#9c5700\"/><rect x=\"13\" y=\"13\" width=\"8\" height=\"6\" rx=\"1.2\"/>", "sparkle": "<path d=\"M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z\"/><path d=\"M19 16l.9 2.1L22 19l-2.1.9L19 22l-.9-2.1L16 19l2.1-.9z\"/>", "insertRow": "<rect x=\"3\" y=\"3\" width=\"13\" height=\"13\" rx=\"2\"/><path d=\"M3 9.5h13M9.5 3v13\"/><circle cx=\"17.5\" cy=\"17.5\" r=\"4.5\"/><path d=\"M17.5 15.3v4.4M15.3 17.5h4.4\"/>", "deleteRow": "<rect x=\"3\" y=\"3\" width=\"13\" height=\"13\" rx=\"2\"/><path d=\"M3 9.5h13M9.5 3v13\"/><circle cx=\"17.5\" cy=\"17.5\" r=\"4.5\"/><path d=\"M15.8 15.8l3.4 3.4M19.2 15.8l-3.4 3.4\"/>", "format": "<rect x=\"3\" y=\"3\" width=\"13\" height=\"13\" rx=\"2\"/><path d=\"M3 9.5h13M9.5 3v13\"/><path d=\"M14 21l1.2-3.6 4.6-4.6a1.7 1.7 0 0 1 2.4 2.4l-4.6 4.6z\"/>", "fillDown": "<path d=\"M12 3v13M6.5 10.5L12 16l5.5-5.5M4 21h16\"/>", "eraser": "<path d=\"M20 20H9.5l-5.3-5.3a2 2 0 0 1 0-2.8l8.4-8.4a2 2 0 0 1 2.8 0l4.9 4.9a2 2 0 0 1 0 2.8L12.5 20\"/><path d=\"M8 9l7 7\"/>", "sortFilter": "<path d=\"M4 6h9M4 12h6M4 18h3\"/><path d=\"M18 4v16M14.5 16.5L18 20l3.5-3.5\"/>", "find": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5\"/>", "chartColumn": "<path d=\"M3.5 20.5h17\"/><rect x=\"5\" y=\"11\" width=\"3.5\" height=\"9\" rx=\".6\" fill=\"#4472c4\" stroke=\"none\"/><rect x=\"10.3\" y=\"5\" width=\"3.5\" height=\"15\" rx=\".6\" fill=\"#ed7d31\" stroke=\"none\"/><rect x=\"15.6\" y=\"8.5\" width=\"3.5\" height=\"11.5\" rx=\".6\" fill=\"#70ad47\" stroke=\"none\"/>", "chartBar": "<path d=\"M3.5 3.5v17\"/><rect x=\"4\" y=\"5\" width=\"9\" height=\"3.5\" rx=\".6\" fill=\"#4472c4\" stroke=\"none\"/><rect x=\"4\" y=\"10.3\" width=\"15\" height=\"3.5\" rx=\".6\" fill=\"#ed7d31\" stroke=\"none\"/><rect x=\"4\" y=\"15.6\" width=\"11.5\" height=\"3.5\" rx=\".6\" fill=\"#70ad47\" stroke=\"none\"/>", "chartLine": "<path d=\"M3.5 3.5v17h17\"/><path d=\"M5 16l4.5-5.5 4 3L20 6\" stroke=\"#4472c4\" stroke-width=\"2.2\"/><path d=\"M5 19l4.5-3 4 1L20 12\" stroke=\"#ed7d31\" stroke-width=\"2.2\"/>", "chartPie": "<path d=\"M11 3.5a8.5 8.5 0 1 0 8.5 8.5H11z\" fill=\"#4472c4\" stroke=\"none\"/><path d=\"M13 1.5a8.5 8.5 0 0 1 8.5 8.5H13z\" fill=\"#ed7d31\" stroke=\"none\"/>", "chartArea": "<path d=\"M3.5 20.5V14l5-5 4 4 8-8v15.5z\" fill=\"#4472c4\" opacity=\".8\" stroke=\"none\"/><path d=\"M3.5 20.5V17l5-3 4 2 8-5v9.5z\" fill=\"#ed7d31\" opacity=\".85\" stroke=\"none\"/><path d=\"M3.5 20.5h17\"/>", "chartDoughnut": "<circle cx=\"12\" cy=\"12\" r=\"7\" stroke=\"#4472c4\" stroke-width=\"4\" stroke-dasharray=\"28 16\"/><circle cx=\"12\" cy=\"12\" r=\"7\" stroke=\"#ed7d31\" stroke-width=\"4\" stroke-dasharray=\"16 28\" stroke-dashoffset=\"-28\"/>", "chartScatter": "<path d=\"M3.5 3.5v17h17\"/><circle cx=\"8\" cy=\"15\" r=\"1.6\" fill=\"#4472c4\" stroke=\"none\"/><circle cx=\"11\" cy=\"10\" r=\"1.6\" fill=\"#4472c4\" stroke=\"none\"/><circle cx=\"14\" cy=\"13\" r=\"1.6\" fill=\"#ed7d31\" stroke=\"none\"/><circle cx=\"17\" cy=\"7\" r=\"1.6\" fill=\"#ed7d31\" stroke=\"none\"/><circle cx=\"18.5\" cy=\"11\" r=\"1.6\" fill=\"#4472c4\" stroke=\"none\"/>", "sparkLine": "<rect x=\"2\" y=\"5\" width=\"20\" height=\"14\" rx=\"2\"/><path d=\"M5 15l3-4.5 3 2.5 3-5 3 3.5 2-2\"/>", "sparkColumn": "<rect x=\"2\" y=\"5\" width=\"20\" height=\"14\" rx=\"2\"/><path d=\"M6 16v-3M9.5 16V9M13 16v-5M16.5 16V8\"/>", "sparkWin": "<rect x=\"2\" y=\"5\" width=\"20\" height=\"14\" rx=\"2\"/><path d=\"M6 12V8.5M9.5 12v3.5M13 12V8.5M16.5 12V8.5M5 12h14\"/>", "note": "<path d=\"M4 4h16v11.5L15.5 20H4z\"/><path d=\"M15.5 20v-4.5H20\"/><path d=\"M8 9h8M8 12.5h5\"/>", "calendar": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 10h18M8 3v4M16 3v4\"/>", "clock": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M12 7v5l3 2\"/>", "calc": "<rect x=\"5\" y=\"3\" width=\"14\" height=\"18\" rx=\"2\"/><path d=\"M8 7h8M8 11.5h.01M12 11.5h.01M16 11.5h.01M8 15.5h.01M12 15.5h.01M16 15.5h.01\"/>", "logic": "<circle cx=\"5.5\" cy=\"6\" r=\"2.2\"/><circle cx=\"5.5\" cy=\"18\" r=\"2.2\"/><circle cx=\"18.5\" cy=\"12\" r=\"2.2\"/><path d=\"M7.7 6h2.8a3 3 0 0 1 3 3v0a3 3 0 0 0 2.8 3M7.7 18h2.8a3 3 0 0 0 3-3 3 3 0 0 1 2.8-3\"/>", "showFormulas": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><text x=\"6.5\" y=\"16\" font-size=\"9\" font-style=\"italic\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">fx</text>", "trace": "<circle cx=\"5\" cy=\"6\" r=\"2\"/><circle cx=\"5\" cy=\"18\" r=\"2\"/><rect x=\"15\" y=\"9\" width=\"6\" height=\"6\" rx=\"1\"/><path d=\"M7 7l8 3.5M7 17l8-3.5\"/>", "import": "<path d=\"M12 3v12M7 10l5 5 5-5M4 21h16\"/>", "export": "<path d=\"M12 15V3M7 8l5-5 5 5M4 21h16\"/>", "sortAsc": "<text x=\"2\" y=\"10\" font-size=\"8.5\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">A</text><text x=\"2\" y=\"21\" font-size=\"8.5\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">Z</text><path d=\"M17 4v16M13.5 16.5L17 20l3.5-3.5\"/>", "sortDesc": "<text x=\"2\" y=\"10\" font-size=\"8.5\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">Z</text><text x=\"2\" y=\"21\" font-size=\"8.5\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">A</text><path d=\"M17 4v16M13.5 16.5L17 20l3.5-3.5\"/>", "funnel": "<path d=\"M3 4h18l-7 8.5V19l-4 2v-8.5z\"/>", "funnelX": "<path d=\"M3 4h14l-5.5 7v6L8 19v-8z\"/><path d=\"M16 15l5 5M21 15l-5 5\"/>", "refresh": "<path d=\"M20 11a8 8 0 1 0-2.3 5.7\"/><path d=\"M20 4v7h-7\"/>", "split": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M12 4v16\" stroke-dasharray=\"2 2\"/><path d=\"M5.5 12h3.5M9 12l-1.5-1.5M9 12l-1.5 1.5M18.5 12H15M15 12l1.5-1.5M15 12l1.5 1.5\"/>", "dedupe": "<rect x=\"3\" y=\"3\" width=\"12\" height=\"12\" rx=\"2\"/><rect x=\"9\" y=\"9\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M12.5 15h5\"/>", "dice": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"4\"/><circle cx=\"8\" cy=\"8\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"16\" cy=\"16\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"12\" cy=\"12\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"16\" cy=\"8\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"8\" cy=\"16\" r=\"1.3\" fill=\"currentColor\"/>", "zoom": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5M8 11h6M11 8v6\"/>", "zoomSel": "<path d=\"M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5\"/><rect x=\"8\" y=\"8\" width=\"8\" height=\"8\" rx=\"1\"/>", "freeze": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 9h18M9 3v18\" stroke-width=\"2.6\"/>", "help": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6V14M12 17.5v.01\"/>", "keyboard": "<rect x=\"2\" y=\"6\" width=\"20\" height=\"12\" rx=\"2\"/><path d=\"M6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10\"/>", "home": "<path d=\"M3 11l9-8 9 8v10H3z\"/><path d=\"M9 21v-6h6v6\"/>", "newDoc": "<path d=\"M6 2h9l5 5v15H6z\"/><path d=\"M14 2v6h6M13 12v6M10 15h6\"/>", "folder": "<path d=\"M3 6a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>", "gear": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z\"/>", "layout": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M9 4v16M9 10h12\"/>", "trash": "<path d=\"M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15M10 11v6M14 11v6\"/>", "pencil": "<path d=\"M4 20h4L19 9l-4-4L4 16z\"/><path d=\"M13.5 6.5l4 4\"/>", "eyeOff": "<path d=\"M3 3l18 18M10.6 10.6a2 2 0 0 0 2.8 2.8M9.9 5.1A10 10 0 0 1 12 5c5 0 9 4 10 7a11.8 11.8 0 0 1-2.4 3.6M6.6 6.6A11.8 11.8 0 0 0 2 12c1 3 5 7 10 7a9.7 9.7 0 0 0 5.4-1.6\"/>", "eye": "<path d=\"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "rowH": "<path d=\"M3 4h18M3 20h18M12 7.5v9M9 10l3-3 3 3M9 14l3 3 3-3\"/>", "colW": "<path d=\"M4 3v18M20 3v18M7.5 12h9M10 9l-3 3 3 3M14 9l3 3-3 3\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "minus": "<path d=\"M5 12h14\"/>", "x": "<path d=\"M6 6l12 12M18 6L6 18\"/>", "droplet": "<path d=\"M12 3s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z\"/>", "arrowL": "<path d=\"M15 6l-6 6 6 6\"/>", "arrowR": "<path d=\"M9 6l6 6-6 6\"/>", "duplicate": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2\"/><path d=\"M14 11v6M11 14h6\"/>", "goto": "<path d=\"M5 12h14M13 6l6 6-6 6\"/>", "sigma": "<path d=\"M18 4H6l6 8-6 8h12\"/>"}
# the File screen and its buttons draw these from Vadivam (nova-icons.js has them); an icon Imbuer never drew (like "file") is no longer blank
VADIVAM_FOR = {"home": "home", "newDoc": "newDoc", "file": "file", "folder": "folder", "save": "save", "export": "export", "gear": "gear", "help": "help", "trash": "trash", "table": "table", "clock": "clock", "copy": "copy", "pen": "pen"}
def ico(name, cls):
    v = window.NovaIcons and VADIVAM_FOR[name] and window.NovaIcons[VADIVAM_FOR[name]]
    return ("<svg class=\"ico" + String(" " + cls if cls else "") + "\" data-n=\"" + String(name) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + String(v[1] if v and v[0] == "v" else ICONS[name] or "") + "</svg>")
# ==========================================
# PALETTES & PRESETS
# ==========================================
THEME_COLORS = ["#ffffff", "#000000", "#e7e6e6", "#44546a", "#4472c4", "#ed7d31", "#a5a5a5", "#ffc000", "#5b9bd5", "#70ad47"]
STANDARD_COLORS = ["#c00000", "#ff0000", "#ffc000", "#ffff00", "#92d050", "#00b050", "#00b0f0", "#0070c0", "#002060", "#7030a0"]
GEL_COLORS = ["linear-gradient(180deg,#d9fca8,#8be03a)", "linear-gradient(180deg,#c8ecff,#5cb8f5)", "linear-gradient(180deg,#ffd6e3,#ff7aa5)", "linear-gradient(180deg,#fff1b8,#ffc533)", "linear-gradient(180deg,#eadcff,#a77bf5)", "linear-gradient(180deg,#d4fff4,#3fd6b5)", "linear-gradient(180deg,#ffe0c7,#ff9a4d)", "linear-gradient(180deg,#f4f7fb,#c9d3e0)"]
CHART_COLORS = ["#4472c4", "#ed7d31", "#a5a5a5", "#ffc000", "#5b9bd5", "#70ad47", "#264478", "#9e480e", "#636363", "#997300"]
def hexToRgb(h):
    m = regex(r"^#?([0-9a-f]{6})$", "i").exec(h)
    if not m:
        return [0, 0, 0]
    n = parseInt(m[1], 16)
    return [n >> 16 & 255, n >> 8 & 255, n & 255]
def rgbToHex(r, g, b):
    def map_x(x):
        return Math.max(0, Math.min(255, Math.round(x))).toString(16).padStart(2, "0")
    return "#" + [r, g, b].map(map_x).join("")
def mixHex(a, b, t):
    A = hexToRgb(a)
    B = hexToRgb(b)
    return rgbToHex(A[0] + (B[0] - A[0]) * t, A[1] + (B[1] - A[1]) * t, A[2] + (B[2] - A[2]) * t)
# Excel's theme grid: each theme color with 4 tints and 2 shades!
def themeGrid():
    rows = [THEME_COLORS]
    whites = ["#f2f2f2", "#d9d9d9", "#bfbfbf", "#a6a6a6", "#808080"]
    blacks = ["#7f7f7f", "#595959", "#404040", "#262626", "#0d0d0d"]
    def each_t(t, k):
        def map_c(c, i):
            if i == 0:
                return whites[k]
            if i == 1:
                return blacks[k]
            return mixHex(c, "#ffffff", t) if t > 0 else mixHex(c, "#000000", -t)
        rows.push(THEME_COLORS.map(map_c))
    [0.8, 0.6, 0.4, -0.25, -0.5].forEach(each_t)
    return rows
FONT_LIST = [["Aptos (Default)", ""], ["Arial", "Arial, Helvetica, sans-serif"], ["Calibri", "Calibri, Carlito, sans-serif"], ["Cambria", "Cambria, Georgia, serif"], ["Comic Neue", "'Comic Neue', 'Comic Sans MS', cursive"], ["Courier New", "'Courier New', Courier, monospace"], ["Georgia", "Georgia, serif"], ["Helvetica", "Helvetica, Arial, sans-serif"], ["JetBrains Mono", "'JetBrains Mono', monospace"], ["Roboto", "Roboto, sans-serif"], ["Space Grotesk", "'Space Grotesk', sans-serif"], ["Tahoma", "Tahoma, Verdana, sans-serif"], ["Times New Roman", "'Times New Roman', Times, serif"], ["Trebuchet MS", "'Trebuchet MS', sans-serif"], ["Verdana", "Verdana, sans-serif"]]
FONT_SIZES = [8, 9, 10, 11, 12, 13, 14, 16, 18, 20, 24, 28, 32, 36, 48, 60, 72]
def fontLabel(css):
    if not css:
        return FONT_LIST[0][0].replace(" (Default)", "")
    def find_f(f):
        return f[1] == css
    hit = FONT_LIST.find(find_f)
    if hit:
        return hit[0]
    return css.split(",")[0].replace(regex("['\"]", "g"), "").trim()
lastFill = "#ffff00"
lastFontColor = "#c00000"
lastBorder = "bottom"
# ==========================================
# MENUS (dropdowns, context menus, submenus)
# ==========================================
menuStack = []
def menuOpen():
    return menuStack.length > 0
def closeMenus(level):
    level = level or 0
    while menuStack.length > level:
        m = menuStack.pop()
        m.el.classList.add("closing")
        const el = m.el
        def later():
            return el.remove()
        setTimeout(later, 110)
        if m.anchor:
            m.anchor.classList.remove("menu-on")
        if m.onClose:
            m.onClose()
def placeFloating(el, anchor, opts):
    opts = opts or {}
    vw = window.innerWidth
    vh = window.innerHeight
    w = el.offsetWidth
    h = el.offsetHeight
    let x
    let y
    if opts.point:
        x = opts.point.x
        y = opts.point.y
    elif anchor:
        r = anchor.getBoundingClientRect()
        if opts.side:
            x = r.right - 2
            y = r.top - 5
            if x + w > vw - 6:
                x = r.left - w + 2
        else:
            x = r.right - w if opts.alignRight else r.left
            y = r.bottom + 2
            if y + h > vh - 6 and r.top - h - 2 > 6:
                y = r.top - h - 2
    else:
        x = (vw - w) / 2
        y = (vh - h) / 2
    x = Math.max(6, Math.min(x, vw - w - 6))
    y = Math.max(6, Math.min(y, vh - h - 6))
    el.style.left = x + "px"
    el.style.top = y + "px"
    el.style.transformOrigin = "0 0" if opts.point else ("0 100%" if y < (anchor.getBoundingClientRect().top if anchor else 0) else "0 0")
# items: {label, icon, kbd, run, sub, sep, header, checked, disabled, html, title, cls, keep}
def openMenu(anchor, items, opts):
    opts = opts or {}
    level = opts.level or 0
    closeMenus(level)
    el = document.createElement("div")
    el.className = "menu pop" + (" " + opts.cls if opts.cls else "")
    el.setAttribute("role", "menu")
    host = document.getElementById("menus")
    focusIdx = -1
    btns = []
    def each_it(it):
        if not it:
            return
        if it.sep:
            el.insertAdjacentHTML("beforeend", "<div class=\"m-sep\"></div>")
            return
        if it.header:
            el.insertAdjacentHTML("beforeend", f"<div class=\"m-head\">{escapeHtml(it.header)}</div>")
            return
        if it.node:
            el.appendChild(it.node)
            return
        if it.html and not it.label:
            d = document.createElement("div")
            d.className = "m-html"
            d.innerHTML = it.html
            el.appendChild(d)
            if it.wire:
                it.wire(d)
            return
        b = document.createElement("button")
        b.className = "m-item" + (" " + it.cls if it.cls else "") + (" checked" if it.checked else "")
        b.disabled = not not it.disabled
        if it.title:
            b.title = it.title
        iconHtml = (ico(it.icon) if ICONS[it.icon] else it.icon) if it.icon else ("<span class=\"m-check\">✓</span>" if it.checked else "")
        b.innerHTML = ("<span class=\"m-ico\">" + String(iconHtml) + "</span><span class=\"m-label\"" + String(f" style=\"{it.style}\"" if it.style else "") + ">" + String(it.html or escapeHtml(it.label)) + "</span>" + String(f"<span class=\"m-kbd\">{it.kbd}</span>" if it.kbd else "") + String("<span class=\"m-arrow\">›</span>" if it.sub else ""))
        def on_mousedown(e):
            return e.preventDefault()
        b.addEventListener("mousedown", on_mousedown)
        if it.sub:
            def fn_2():
                if menuStack[level + 1] and menuStack[level + 1].anchor == b:
                    return
                sub = it.sub() if typeof(it.sub) == "function" else it.sub
                openMenu(b, sub, {"level": level + 1, "side": True, "cls": it.subCls})
            openSub = fn_2
            def on_mouseenter():
                clearTimeout(b._t)
                b._t = setTimeout(openSub, 120)
            b.addEventListener("mouseenter", on_mouseenter)
            def on_mouseleave():
                return clearTimeout(b._t)
            b.addEventListener("mouseleave", on_mouseleave)
            b.addEventListener("click", openSub)
            b._openSub = openSub
        else:
            def on_mouseenter_2():
                if menuStack.length > level + 1:
                    closeMenus(level + 1)
            b.addEventListener("mouseenter", on_mouseenter_2)
            def on_click():
                if not it.keep:
                    closeMenus(0)
                playAeroClickSound(620, 0.05)
                if it.run:
                    it.run(b)
            b.addEventListener("click", on_click)
        btns.push(b)
        el.appendChild(b)
    items.forEach(each_it)
    host.appendChild(el)
    placeFloating(el, anchor, opts)
    entry = {"el": el, "anchor": anchor, "onClose": opts.onClose, "btns": btns, "level": level}
    menuStack.push(entry)
    if anchor and level == 0:
        anchor.classList.add("menu-on")
    def on_keydown(e):
        def keep_b(b):
            return not b.disabled
        list = btns.filter(keep_b)
        if e.key == "ArrowDown" or e.key == "ArrowUp":
            e.preventDefault()
            focusIdx = (focusIdx + (1 if e.key == "ArrowDown" else -1) + list.length) % list.length
            list[focusIdx].focus()
        elif e.key == "ArrowRight" and document.activeElement and document.activeElement._openSub:
            document.activeElement._openSub()
        elif e.key == "ArrowLeft" and level > 0:
            closeMenus(level)
            if anchor:
                anchor.focus()
        elif e.key == "Escape":
            e.preventDefault()
            closeMenus(0)
            focusGrid()
    el.addEventListener("keydown", on_keydown)
    if opts.focus:
        def later_2():
            def find_b(b):
                return not b.disabled
            f = btns.find(find_b)
            if f:
                f.focus()
        setTimeout(later_2, 0)
    return el
# Escape closes open menus even when focus stayed on the grid!
def on_keydown_0bgh(e):
    if e.key == "Escape" and menuStack.length and not (document.activeElement and document.activeElement.closest(".menu")):
        e.preventDefault()
        e.stopPropagation()
        closeMenus(0)
document.addEventListener("keydown", on_keydown_0bgh, True)
def on_mousedown_0bgh(e):
    if not menuStack.length:
        return
    if e.target.closest(".menu") or e.target.closest(".menu-on"):
        return
    closeMenus(0)
document.addEventListener("mousedown", on_mousedown_0bgh)
# Color palette dropdown (theme grid + standard + gel + custom)!
def paletteMenu(anchor, opts):
    grid = themeGrid()
    html = "<div class=\"pal\">"
    if opts.auto:
        html += ("<button class=\"pal-auto\" data-c=\"\">" + String("<span class=\"pal-none\"></span>" if opts.auto == "No Fill" else "<span class=\"pal-sw\" style=\"background:#000\"></span>") + String(opts.auto) + "</button>")
    html += "<div class=\"pal-head\">Theme Colors</div><div class=\"pal-grid\">"
    def each_row(row, ri):
        def each_c(c):
            html += ("<button class=\"pal-sw" + String(" top" if ri == 0 else "") + "\" data-c=\"" + String(c) + "\" style=\"background:" + String(c) + "\" title=\"" + String(c) + "\"></button>")
        row.forEach(each_c)
    grid.forEach(each_row)
    html += "</div><div class=\"pal-head\">Standard Colors</div><div class=\"pal-grid one\">"
    def each_c_2(c):
        html += f"<button class=\"pal-sw\" data-c=\"{c}\" style=\"background:{c}\" title=\"{c}\"></button>"
    STANDARD_COLORS.forEach(each_c_2)
    html += "</div>"
    if opts.gel:
        html += "<div class=\"pal-head\">Gel Fills</div><div class=\"pal-grid gel\">"
        def each_c_3(c):
            html += f"<button class=\"pal-sw gelsw\" data-c=\"{c}\" style=\"background:{c}\"></button>"
        GEL_COLORS.forEach(each_c_3)
        html += "</div>"
    html += "<label class=\"pal-more\"><span class=\"pal-rain\"></span>More Colors…<input type=\"color\" value=\"#4472c4\"></label></div>"
    def wire_2(d):
        def on_mousedown_2(e):
            if not e.target.closest("input"):
                e.preventDefault()
        d.addEventListener("mousedown", on_mousedown_2)
        def on_click_2(e):
            b = e.target.closest("[data-c]")
            if not b:
                return
            closeMenus(0)
            opts.onPick(b.dataset.c or None)
        d.addEventListener("click", on_click_2)
        def on_change(e):
            closeMenus(0)
            opts.onPick(e.target.value)
        d.querySelector("input[type=color]").addEventListener("change", on_change)
    openMenu(anchor, [{"html": html, "wire": wire_2}], {"cls": "pal-menu"})
# ==========================================
# DIALOGS
# ==========================================
def openDialog(o):
    def fn_resolve(resolve):
        host = document.getElementById("dlg-host")
        back = document.createElement("div")
        back.className = "dlg-back"
        btns = o.buttons or [{"label": "OK", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}]
        def map_b(b, i):
            return ("<button class=\"dlg-btn" + String(" primary" if b.primary else "") + String(" danger" if b.danger else "") + "\" data-i=\"" + String(i) + "\">" + String(escapeHtml(b.label)) + "</button>")
        back.innerHTML = ("<div class=\"dlg\" role=\"dialog\" aria-modal=\"true\" style=\"" + String("width:" + o.width + "px" if o.width else "") + "\">\n            <div class=\"dlg-head\"><span>" + String(escapeHtml(o.title or "")) + "</span><button class=\"dlg-x\" data-v=\"__x\" title=\"Close\">" + String(ico("x")) + "</button></div>\n            <div class=\"dlg-body\">" + String(o.body or "") + "</div>\n            <div class=\"dlg-foot\">" + String(btns.map(map_b).join("")) + "</div>\n        </div>")
        host.appendChild(back)
        dlg = back.querySelector(".dlg")
        def done(val):
            if o.validate and val is not null and val != undefined and o.validate(dlg, val) == False:
                return
            back.classList.add("closing")
            def later_3():
                return back.remove()
            setTimeout(later_3, 160)
            document.removeEventListener("keydown", onKey, True)
            resolve({"value": val, "el": dlg})
            setTimeout(focusGrid, 0)
        def onKey(e):
            if e.key == "Escape":
                e.preventDefault()
                e.stopPropagation()
                done(None)
            if e.key == "Enter" and not e.shiftKey and e.target.tagName != "TEXTAREA" and not e.target.closest(".dlg-btn"):
                def find_b_2(b):
                    return b.primary
                p = btns.find(find_b_2)
                if p:
                    e.preventDefault()
                    e.stopPropagation()
                    done(p.value)
        document.addEventListener("keydown", onKey, True)
        def on_mousedown_3(e):
            if e.target == back:
                done(None)
        back.addEventListener("mousedown", on_mousedown_3)
        def on_click_3():
            return done(None)
        dlg.querySelector(".dlg-x").addEventListener("click", on_click_3)
        def each_b(b):
            def on_click_4():
                return done(btns[+b.dataset.i].value)
            return b.addEventListener("click", on_click_4)
        dlg.querySelectorAll(".dlg-btn").forEach(each_b)
        if o.onOpen:
            o.onOpen(dlg, done)
        first = dlg.querySelector("input:not([type=checkbox]):not([type=radio]), select, textarea")
        def later_4():
            if first:
                first.focus()
                if first.select:
                    first.select()
            else:
                p = dlg.querySelector(".dlg-btn.primary")
                if p:
                    p.focus()
        setTimeout(later_4, 30)
    return Promise(fn_resolve)
async def confirmDialog(title, text, okLabel, danger):
    r = await openDialog({"title": title, "body": f"<p class=\"dlg-text\">{escapeHtml(text)}</p>", "buttons": [{"label": okLabel or "OK", "value": "ok", "primary": True, "danger": danger}, {"label": "Cancel", "value": None}]})
    return r.value == "ok"
async def promptDialog(title, label, value, hint):
    r = await openDialog({"title": title, "body": ("<label class=\"dlg-field\"><span>" + String(escapeHtml(label)) + "</span><input class=\"dlg-input\" value=\"" + String(escapeHtml(value or "")) + "\" spellcheck=\"false\"></label>" + String(f"<p class=\"dlg-hint\">{escapeHtml(hint)}</p>" if hint else ""))})
    if r.value != "ok":
        return None
    return r.el.querySelector(".dlg-input").value
# ==========================================
# COMMANDS
# ==========================================
def curStyle():
    return sh().styles[idOf(sel.act.r, sel.act.c)] or {}
def styleAll(key, value):
    def change_fn():
        for R in allRanges():
            setStyleProp(R, key, value)
    change(change_fn, {"animate": False})
def toggleStyleKey(key):
    on = not curStyle()[key]
    styleAll(key, on or None)
    pulseSelection()
def pulseSelection():
    if not prefs.anim:
        return
    ov = document.getElementById("ov")
    for R in allRanges():
        const el = document.createElement("div")
        el.className = "fx-pulse"
        placeBox(el, rangeRect(R))
        ov.appendChild(el)
        def later_5():
            return el.remove()
        setTimeout(later_5, 520)
def setBorders(kind, color):
    color = color or "#000000"
    s = sh()
    thick = kind == "thickOutside" or kind == "thickBottom"
    def change_fn_2():
        for R in allRanges():
            cfor let r = R.r0; r <= R.r1; r += 1:
                cfor let c = R.c0; c <= R.c1; c += 1:
                    id = idOf(r, c)
                    const st = Object.assign({}, s.styles[id] or {})
                    def fn_edge(edge, k):
                        st[edge] = (k or "thin") + " " + color
                    set = fn_edge
                    top = r == R.r0
                    bot = r == R.r1
                    left = c == R.c0
                    right = c == R.c1
                    switch kind:
                        case "none":
                            del st.bt
                            del st.bb
                            del st.bl
                            del st.br
                            break
                        case "all":
                            set("bt")
                            set("bb")
                            set("bl")
                            set("br")
                            break
                        case "outside", "thickOutside":
                            if top:
                                set("bt", "thick" if thick else "thin")
                            if bot:
                                set("bb", "thick" if thick else "thin")
                            if left:
                                set("bl", "thick" if thick else "thin")
                            if right:
                                set("br", "thick" if thick else "thin")
                            break
                        case "bottom":
                            if bot:
                                set("bb")
                            break
                        case "top":
                            if top:
                                set("bt")
                            break
                        case "left":
                            if left:
                                set("bl")
                            break
                        case "right":
                            if right:
                                set("br")
                            break
                        case "thickBottom":
                            if bot:
                                set("bb", "thick")
                            break
                        case "doubleBottom":
                            if bot:
                                set("bb", "double")
                            break
                        case "topBottom":
                            if top:
                                set("bt")
                            if bot:
                                set("bb")
                            break
                    if Object.keys(st).length:
                        s.styles[id] = st
                    else:
                        del s.styles[id]
    change(change_fn_2, {"animate": False})
    lastBorder = kind
    pulseSelection()
def setNumFormat(fmt, dec):
    def change_fn_3():
        for R in allRanges():
            setStyleProp(R, "fmt", None if fmt == "general" else fmt)
            setStyleProp(R, "dec", None if dec == undefined else dec)
    change(change_fn_3, {"animate": False})
    pulseSelection()
def bumpDecimals(delta):
    st = curStyle()
    fmt = st.fmt
    v = valueAt(sel.act.r, sel.act.c)
    dec = st.dec
    if dec == undefined:
        if not fmt or fmt == "general":
            t = fmtGeneral(v) if typeof(v) == "number" else ""
            dec = t.split(".")[1].length if t.includes(".") else 0
            fmt = "number"
        else:
            dec = 0 if fmt == "percent" else (FORMATS[fmt].dec if FORMATS[fmt] and FORMATS[fmt].dec != undefined else 2)
    dec = Math.max(0, Math.min(12, dec + delta))
    def change_fn_4():
        for R in allRanges():
            cfor let r = R.r0; r <= R.r1; r += 1:
                cfor let c = R.c0; c <= R.c1; c += 1:
                    id = idOf(r, c)
                    cur = Object.assign({}, sh().styles[id] or {})
                    cur.fmt = cur.fmt if cur.fmt and cur.fmt != "general" else fmt
                    cur.dec = dec
                    sh().styles[id] = cur
    change(change_fn_4, {"animate": False})
def setFontSize(sz):
    sz = Math.max(4, Math.min(200, Math.round(+sz * 2) / 2))
    if not isFinite(sz):
        return
    def change_fn_5():
        for R in allRanges():
            setStyleProp(R, "size", None if sz == 13 else sz)
        # Bigger text gets taller rows (like Excel)!
        s = sh()
        for R in allRanges():
            cfor let r = R.r0; r <= R.r1; r += 1:
                need = DEF_H
                cfor let c = 0; c < s.cols; c += 1:
                    st = s.styles[idOf(r, c)]
                    if st and st.size:
                        need = Math.max(need, Math.ceil(st.size * 1.5 + 4))
                if need > DEF_H:
                    s.rowH[r] = Math.max(need, s.rowH[r] or 0)
    change(change_fn_5, {"rebuild": True})
def growFont(dir):
    cur = curStyle().size or 13
    let next
    if dir > 0:
        def find_s(s):
            return s > cur
        next = FONT_SIZES.find(find_s) or cur + 8
    else:
        def find_s_2(s):
            return s < cur
        next = [*FONT_SIZES].reverse().find(find_s_2) or Math.max(4, cur - 1)
    setFontSize(next)
def setFont(css):
    styleAll("font", css or None)
    pulseSelection()
def needSingleRange():
    if extras.length:
        toast("That command can't be used on multiple selections!")
        return False
    return True
def run_0bgh():
    saveNow()
    flashSaved()
    toast("Saved in this browser! Use File → Save a Copy for a file!")
def run_0bgh_2():
    return pasteFromButton("all")
def run_0bgh_3():
    return doCopy(True)
def run_0bgh_4():
    return doCopy(False)
def run_0bgh_5(el, e):
    return startPainter(e and e.detail == 2)
def run_0bgh_6():
    return growFont(1)
def run_0bgh_7():
    return growFont(-1)
def run_0bgh_8():
    return toggleStyleKey("b")
def run_0bgh_9():
    return toggleStyleKey("i")
def run_0bgh_10():
    return toggleStyleKey("u")
def run_0bgh_11():
    return toggleStyleKey("s")
def run_0bgh_12():
    return setBorders(lastBorder)
def run_0bgh_13():
    styleAll("fill", lastFill)
    pulseSelection()
def run_0bgh_14():
    styleAll("color", lastFontColor)
    pulseSelection()
def run_0bgh_15():
    return styleAll("valign", None if curStyle().valign == "top" else "top")
def run_0bgh_16():
    return styleAll("valign", None if curStyle().valign == "middle" else "middle")
def run_0bgh_17():
    return styleAll("valign", None)
def run_0bgh_18():
    return styleAll("align", None if curStyle().align == "left" else "left")
def run_0bgh_19():
    return styleAll("align", None if curStyle().align == "center" else "center")
def run_0bgh_20():
    return styleAll("align", None if curStyle().align == "right" else "right")
def run_0bgh_21():
    toggleStyleKey("wrap")
    R = rng()
    cfor let r = R.r0; r <= Math.min(R.r1, R.r0 + 200); r += 1:
        autoGrowRowAll(r)
def run_0bgh_22():
    return styleAll("indent", Math.min(15, (curStyle().indent or 0) + 1))
def run_0bgh_23():
    return styleAll("indent", Math.max(0, (curStyle().indent or 0) - 1) or None)
def run_0bgh_24():
    return setNumFormat("currency", 2)
def run_0bgh_25():
    return setNumFormat("percent", 0)
def run_0bgh_26():
    return setNumFormat("comma", 2)
def run_0bgh_27():
    return bumpDecimals(1)
def run_0bgh_28():
    return bumpDecimals(-1)
def run_0bgh_29():
    return formatCellsDialog()
def run_0bgh_30(el):
    return showKeydownBarForCells(el)
def run_0bgh_31():
    return autoSum("SUM")
def run_0bgh_32():
    return insertFunctionDialog()
def run_0bgh_33():
    return togglePref("showFormulas")
def run_0bgh_34():
    return togglePref("limited")
def run_0bgh_35():
    evaluateFormulas()
    toast("Recalculated!")
def run_0bgh_36():
    return editNote(sel.act.r, sel.act.c)
def run_0bgh_37():
    return insertNowValue("date")
def run_0bgh_38():
    return insertNowValue("time")
def run_0bgh_39():
    return openFind(False)
def run_0bgh_40():
    return openFind(True)
def run_0bgh_41():
    return addSheet()
def run_0bgh_42():
    return switchSheet(Math.max(0, book.active - 1))
def run_0bgh_43():
    return switchSheet(Math.min(book.sheets.length - 1, book.active + 1))
def run_0bgh_44():
    return setZoom(Math.round((zf() + 0.1) * 100) / 100)
def run_0bgh_45():
    return setZoom(Math.round((zf() - 0.1) * 100) / 100)
def run_0bgh_46():
    return setZoom(1)
def run_0bgh_47():
    return document.body.classList.toggle("ribbon-min")
def run_0bgh_48():
    return helpDialog("overview")
def run_0bgh_49():
    return helpDialog("keys")
def run_0bgh_50():
    return helpDialog("functions")
def run_0bgh_51():
    return insertRowsAtSel()
def run_0bgh_52():
    return insertColsAtSel()
def run_0bgh_53():
    return deleteRowsAtSel()
def run_0bgh_54():
    return deleteColsAtSel()
def run_0bgh_55():
    allRanges().forEach(poof)
    def change_fn_6():
        return clearContents(None, "all")
    change(change_fn_6)
def run_0bgh_56():
    def change_fn_7():
        return clearContents(None, "formats")
    return change(change_fn_7)
def run_0bgh_57():
    return fillDir("down")
def run_0bgh_58():
    return fillDir("right")
def run_0bgh_59():
    return fillDir("up")
def run_0bgh_60():
    return fillDir("left")
def run_0bgh_61():
    return openBackstage("options")
def run_0bgh_62():
    return openBackstage("new")
def run_0bgh_63():
    return setLayout("excel")
def run_0bgh_64():
    return setLayout("classic")
def run_0bgh_65():
    prefs.sideCollapsed = not prefs.sideCollapsed
    savePrefs()
    applyPrefs()
    afterLayoutShift(380)
CMD = {"save": {"label": "Save", "icon": "save", "run": run_0bgh}, "undo": {"label": "Undo", "icon": "undo", "run": undo, "edit": True}, "redo": {"label": "Redo", "icon": "redo", "run": redo}, "paste": {"label": "Paste", "icon": "paste", "run": run_0bgh_2}, "cut": {"label": "Cut", "icon": "cut", "run": run_0bgh_3}, "copy": {"label": "Copy", "icon": "copy", "run": run_0bgh_4}, "painter": {"label": "Format Painter", "icon": "brush", "run": run_0bgh_5}, "growFont": {"label": "Increase Font Size", "icon": "growFont", "run": run_0bgh_6}, "shrinkFont": {"label": "Decrease Font Size", "icon": "shrinkFont", "run": run_0bgh_7}, "bold": {"label": "Bold", "run": run_0bgh_8}, "italic": {"label": "Italic", "run": run_0bgh_9}, "underline": {"label": "Underline", "run": run_0bgh_10}, "strike": {"label": "Strikethrough", "run": run_0bgh_11}, "borderBottom": {"label": "Borders", "icon": "borders", "run": run_0bgh_12}, "fillColor": {"label": "Fill Color", "icon": "bucket", "run": run_0bgh_13}, "fontColor": {"label": "Font Color", "run": run_0bgh_14}, "alignTop": {"label": "Top Align", "icon": "vTop", "run": run_0bgh_15}, "alignMiddle": {"label": "Middle Align", "icon": "vMid", "run": run_0bgh_16}, "alignBottom": {"label": "Bottom Align", "icon": "vBot", "run": run_0bgh_17}, "alignLeft": {"label": "Align Left", "icon": "aLeft", "run": run_0bgh_18}, "alignCenter": {"label": "Center", "icon": "aCenter", "run": run_0bgh_19}, "alignRight": {"label": "Align Right", "icon": "aRight", "run": run_0bgh_20}, "wrap": {"label": "Wrap Text", "icon": "wrap", "run": run_0bgh_21}, "indent": {"label": "Increase Indent", "icon": "indent", "run": run_0bgh_22}, "outdent": {"label": "Decrease Indent", "icon": "outdent", "run": run_0bgh_23}, "checkbox": {"label": "Insert Checkboxes", "icon": "checkbox", "run": insertCheckboxes}, "fmtCurrency": {"label": "Currency Format", "run": run_0bgh_24}, "fmtPercent": {"label": "Percent Style", "run": run_0bgh_25}, "fmtComma": {"label": "Comma Style", "run": run_0bgh_26}, "decMore": {"label": "Increase Decimal", "icon": "decMore", "run": run_0bgh_27}, "decLess": {"label": "Decrease Decimal", "icon": "decLess", "run": run_0bgh_28}, "formatCellsDialog": {"label": "Format Cells…", "icon": "format", "run": run_0bgh_29}, "keydownCells": {"label": "Keydown Styles", "icon": "sparkle", "run": run_0bgh_30, "edit": True}, "autoSum": {"label": "AutoSum", "icon": "sigma", "run": run_0bgh_31}, "insertFunction": {"label": "Insert Function", "run": run_0bgh_32, "edit": True}, "showFormulas": {"label": "Show Formulas", "icon": "showFormulas", "run": run_0bgh_33}, "limited": {"label": "Limited Grid", "icon": "table", "run": run_0bgh_34}, "calcNow": {"label": "Calculate Now", "icon": "calc", "run": run_0bgh_35}, "traceRefs": {"label": "Trace Precedents", "icon": "trace", "run": tracePrecedents}, "newNote": {"label": "New Note", "icon": "note", "run": run_0bgh_36}, "insertDate": {"label": "Insert Today's Date", "icon": "calendar", "run": run_0bgh_37}, "insertTime": {"label": "Insert Current Time", "icon": "clock", "run": run_0bgh_38}, "find": {"label": "Find", "icon": "find", "run": run_0bgh_39}, "replace": {"label": "Replace", "icon": "find", "run": run_0bgh_40}, "goTo": {"label": "Go To", "icon": "goto", "run": goToDialog}, "addSheet": {"label": "New Sheet", "icon": "plus", "run": run_0bgh_41}, "prevSheet": {"label": "Previous Sheet", "icon": "arrowL", "run": run_0bgh_42}, "nextSheet": {"label": "Next Sheet", "icon": "arrowR", "run": run_0bgh_43}, "zoomIn": {"label": "Zoom In", "icon": "zoom", "run": run_0bgh_44}, "zoomOut": {"label": "Zoom Out", "icon": "zoom", "run": run_0bgh_45}, "zoom100": {"label": "Zoom to 100%", "run": run_0bgh_46}, "zoomSel": {"label": "Zoom to Selection", "icon": "zoomSel", "run": zoomToSelection}, "toggleRibbon": {"label": "Collapse the Ribbon", "icon": "chevUp", "run": run_0bgh_47}, "help": {"label": "Help Deck", "icon": "help", "run": run_0bgh_48}, "shortcuts": {"label": "Keyboard Shortcuts", "icon": "keyboard", "run": run_0bgh_49}, "functionList": {"label": "Function List", "run": run_0bgh_50}, "insertRows": {"label": "Insert Sheet Rows", "icon": "insertRow", "run": run_0bgh_51}, "insertCols": {"label": "Insert Sheet Columns", "icon": "insertRow", "run": run_0bgh_52}, "deleteRows": {"label": "Delete Sheet Rows", "icon": "deleteRow", "run": run_0bgh_53}, "deleteCols": {"label": "Delete Sheet Columns", "icon": "deleteRow", "run": run_0bgh_54}, "clearAll": {"label": "Clear All", "icon": "eraser", "run": run_0bgh_55}, "clearFormats": {"label": "Clear Formats", "icon": "eraser", "run": run_0bgh_56}, "clearContents": {"label": "Clear Contents", "icon": "eraser", "run": deleteSelection}, "fillDown": {"label": "Fill Down", "icon": "fillDown", "run": run_0bgh_57}, "fillRight": {"label": "Fill Right", "icon": "fillDown", "run": run_0bgh_58}, "fillUp": {"label": "Fill Up", "icon": "fillDown", "run": run_0bgh_59}, "fillLeft": {"label": "Fill Left", "icon": "fillDown", "run": run_0bgh_60}, "selectAll": {"label": "Select All", "run": selectAllSmart}, "settings": {"label": "Settings", "icon": "gear", "run": run_0bgh_61}, "templates": {"label": "Templates", "icon": "sparkle", "run": run_0bgh_62}, "layoutExcel": {"label": "Layout: Excel", "icon": "layout", "run": run_0bgh_63}, "layoutClassic": {"label": "Layout: Imbuer Classic", "icon": "layout", "run": run_0bgh_64}, "toggleSide": {"label": "Collapse the Sidebar", "icon": "arrowL", "run": run_0bgh_65}}
# Two looks, one Imbuer: the Excel layout, or the original glassy Imbuer Classic!
def setLayout(l):
    if prefs.layout == l:
        toast("Already in Imbuer Classic!" if l == "classic" else "Already in the Excel layout!")
        return
    prefs.layout = l
    savePrefs()
    def swap():
        applyPrefs()
        syncLayoutCards()
        afterLayoutShift(0)
        if document.getElementById("backstage").hidden and not isEditing():
            focusGrid()
        toast("Imbuer Classic layout: glass, gel and orbs!" if l == "classic" else "Excel layout: clean and familiar!")
    if not prefs.anim:
        swap()
        return
    app = document.getElementById("app")
    app.classList.add("layout-out")
    def later_6():
        swap()
        app.classList.remove("layout-out")
        restartAnim(app, "layout-in")
    setTimeout(later_6, 200)
# The grid area changed size, so re-measure everything that tracks it!
def afterLayoutShift(delay):
    def run():
        window.dispatchEvent(Event("resize"))
        drawSel({"animate": False})
    run()
    if delay:
        setTimeout(run, delay)
def syncLayoutCards():
    def each_b_2(b):
        return b.classList.toggle("on", b.dataset.layout == prefs.layout)
    document.querySelectorAll("[data-layout]").forEach(each_b_2)
# The rest of the commands come from features.js (charts, sorting, filters...)!
def registerCommands(more):
    Object.assign(CMD, more)
def runCmd(id, el, e):
    c = CMD[id]
    if not c:
        return
    if isEditing() and not c.edit:
        commitEdit(0, 0)
    playAeroClickSound(600, 0.06)
    try:
        c.run(el, e)
    except Exception as err:
        console.error(err)
        toast("Something went wrong: " + err.message)
    if not isEditing() and not (document.activeElement and document.activeElement.closest(".dlg, .menu, #find-panel, #backstage, .note-pop")):
        focusGrid()
def togglePref(key):
    prefs[key] = not prefs[key]
    savePrefs()
    applyPrefs()
    syncPrefChecks()
    if key == "headings" or key == "showFormulas" or key == "limited":
        initGrid()
    if key == "limited":
        toast("Limited grid: only what you use shows, press + to add more!" if prefs.limited else "The full grid is back!")
    if key == "dark":
        renderAll(False)
    if key == "showFormulas":
        toast("Showing formulas!" if prefs.showFormulas else "Showing values!")
def syncPrefChecks():
    def each_cb(cb):
        cb.checked = not not prefs[cb.dataset.pref]
    document.querySelectorAll("[data-pref]").forEach(each_cb)
    lg = document.querySelector("[data-cmd=\"limited\"]")
    if lg:
        lg.classList.toggle("on", not not prefs.limited)
    sf = document.querySelector("[data-cmd=\"showFormulas\"]")
    if sf:
        sf.classList.toggle("on", not not prefs.showFormulas)
def setZoom(z):
    z = Math.max(0.25, Math.min(3, z))
    sc = scroller()
    old = zf()
    cx = (sc.scrollLeft + sc.clientWidth / 2) / old
    cy = (sc.scrollTop + sc.clientHeight / 2) / old
    prefs.zoom = z
    savePrefs()
    initGrid()
    sc.scrollLeft = cx * z - sc.clientWidth / 2
    sc.scrollTop = cy * z - sc.clientHeight / 2
    document.getElementById("zoom-slider").value = Math.round(z * 100)
    document.getElementById("zoom-label").textContent = Math.round(z * 100) + "%"
    drawSel({"animate": False})
def zoomToSelection():
    R = rng()
    sc = scroller()
    w = (layout.colX[R.c1 + 1] - layout.colX[R.c0]) / zf()
    h = (layout.rowY[R.r1 + 1] - layout.rowY[R.r0]) / zf()
    z = Math.min((sc.clientWidth - ROWHDR_W - 20) / w, (sc.clientHeight - HDR_H - 20) / h)
    setZoom(Math.round(Math.max(0.25, Math.min(3, z)) * 20) / 20)
    scrollIntoView(R.r0, R.c0)
def flashSaved():
    s = document.getElementById("save-state")
    if not s:
        return
    s.textContent = "Saved"
    restartAnim(s, "blip")
def insertNowValue(kind):
    d = Date()
    val = f"{d.getMonth() + 1}/{d.getDate()}/{d.getFullYear()}" if kind == "date" else ("" + String((d.getHours() + 11) % 12 + 1) + ":" + String(String(d.getMinutes()).padStart(2, "0")) + " " + String("AM" if d.getHours() < 12 else "PM"))
    if isEditing():
        inp = activeInput()
        a = inp.selectionStart
        inp.value = inp.value.slice(0, a) + val + inp.value.slice(inp.selectionEnd)
        inp.setSelectionRange(a + val.length, a + val.length)
        edInput(inp.id == "formula-input")
        return
    s = sh()
    def change_fn_8():
        setRaw(s, sel.act.r, sel.act.c, val)
        autoFormat(s, sel.act.r, sel.act.c, val)
    change(change_fn_8)
    animCell(sel.act.r, sel.act.c, "in")
def insertCheckboxes():
    s = sh()
    def change_fn_9():
        def for_each_selected_fn_r(r, c):
            id = idOf(r, c)
            st = Object.assign({}, s.styles[id] or {})
            st.check = True
            s.styles[id] = st
            v = s.data[id]
            if v == undefined or not regex(r"^(true|false)$", "i").test(v):
                if v == undefined or v == "":
                    s.data[id] = "FALSE"
        forEachSelected(for_each_selected_fn_r)
    change(change_fn_9)
    def for_each_selected_fn_r_2(r, c):
        return animCell(r, c, "pop", (r - rng().r0 + (c - rng().c0)) * 25)
    forEachSelected(for_each_selected_fn_r_2)
def autoGrowRowAll(r):
    s = sh()
    need = DEF_H
    cfor let c = 0; c < s.cols; c += 1:
        st = s.styles[idOf(r, c)]
        t = displayText(r, c)
        if not t or not st or not st.wrap:
            continue
        need = Math.max(need, Math.ceil(measureText(t, st) / Math.max(20, colWidth(c) - 10)) * (st.size or 13) * 1.45 + 6)
    if need > DEF_H:
        s.rowH[r] = Math.ceil(need)
    initGrid()
def selectAllSmart():
    global sel, extras
    R = rng()
    cur = currentRegion(sel.act.r, sel.act.c) if hasData(sel.act.r, sel.act.c) else None
    if cur and rangeSize(cur) > 1 and not (R.r0 == cur.r0 and R.r1 == cur.r1 and R.c0 == cur.c0 and R.c1 == cur.c1):
        sel = {"anchor": {"r": cur.r0, "c": cur.c0}, "focus": {"r": cur.r1, "c": cur.c1}, "act": {**sel.act}}
        extras = []
        drawSel({"shine": True})
    else:
        selectRange({"r0": 1, "r1": lastRow(), "c0": 0, "c1": lastCol()}, {"scroll": False, "shine": True})
def fillDir(dir):
    if not needSingleRange():
        return
    R = rng()
    if dir == "down" or dir == "up":
        if R.r0 == R.r1:
            if dir == "down" and R.r0 > 1:
                applyFill({"r0": R.r0 - 1, "r1": R.r0 - 1, "c0": R.c0, "c1": R.c1}, {"r0": R.r0 - 1, "r1": R.r0, "c0": R.c0, "c1": R.c1})
            return
        const src = {"r0": R.r0, "r1": R.r0, "c0": R.c0, "c1": R.c1} if dir == "down" else {"r0": R.r1, "r1": R.r1, "c0": R.c0, "c1": R.c1}
        copyFill(src, R)
    else:
        if R.c0 == R.c1:
            if dir == "right" and R.c0 > 0:
                applyFill({"r0": R.r0, "r1": R.r1, "c0": R.c0 - 1, "c1": R.c0 - 1}, {"r0": R.r0, "r1": R.r1, "c0": R.c0 - 1, "c1": R.c0})
            return
        const src = {"r0": R.r0, "r1": R.r1, "c0": R.c0, "c1": R.c0} if dir == "right" else {"r0": R.r0, "r1": R.r1, "c0": R.c1, "c1": R.c1}
        copyFill(src, R)
# Ctrl+D / Ctrl+R copy (never series), shifting formulas!
def copyFill(src, R):
    s = sh()
    def change_fn_10():
        cfor let r = R.r0; r <= R.r1; r += 1:
            cfor let c = R.c0; c <= R.c1; c += 1:
                if inRange(src, r, c):
                    continue
                sr = src.r0 if src.r0 == src.r1 else r
                scc = src.c0 if src.c0 == src.c1 else c
                raw = s.data[idOf(sr, scc)]
                setRaw(s, r, c, FormulaEngine.shiftFormula(raw, r - sr, c - scc) if raw and raw[0] == "=" else raw)
                st = s.styles[idOf(sr, scc)]
                if st:
                    s.styles[idOf(r, c)] = JSON.parse(JSON.stringify(st))
                else:
                    del s.styles[idOf(r, c)]
    change(change_fn_10)
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            if not inRange(src, r, c):
                animCell(r, c, "in", (Math.abs(r - src.r0) + Math.abs(c - src.c0)) * 25)
# ==========================================
# FORMAT PAINTER
# ==========================================
def startPainter(sticky):
    R = rng()
    s = sh()
    m = []
    cfor let r = R.r0; r <= R.r1; r += 1:
        row = []
        cfor let c = R.c0; c <= R.c1; c += 1:
            row.push(JSON.parse(JSON.stringify(s.styles[idOf(r, c)])) if s.styles[idOf(r, c)] else None)
        m.push(row)
    painterApply.pending = {"m": m, "sticky": sticky}
    document.body.classList.add("painting")
    document.querySelector("[data-cmd=\"painter\"]").classList.add("on")
    showAnts(R)
    toast("Format Painter is on until you press Esc!" if sticky else "Pick the cells to paint!")
def painterApply():
    p = painterApply.pending
    if not p:
        return
    R = rng()
    s = sh()
    h = p.m.length
    w = p.m[0].length
    def change_fn_11():
        rows = Math.max(R.r1 - R.r0 + 1, h)
        cols = Math.max(R.c1 - R.c0 + 1, w)
        cfor let i = 0; i < rows; i += 1:
            cfor let j = 0; j < cols; j += 1:
                id = idOf(R.r0 + i, R.c0 + j)
                if R.r0 + i > s.rows or R.c0 + j >= s.cols:
                    continue
                st = p.m[i % h][j % w]
                if st:
                    s.styles[id] = JSON.parse(JSON.stringify(st))
                else:
                    del s.styles[id]
    change(change_fn_11)
    pulseSelection()
    playAeroClickSound(820, 0.08)
    if not p.sticky:
        endPainter()
def endPainter():
    painterApply.pending = None
    document.body.classList.remove("painting")
    b = document.querySelector("[data-cmd=\"painter\"]")
    if b:
        b.classList.remove("on")
    if not clip:
        hideAnts()
# ==========================================
# CLIPBOARD
# ==========================================
clip = None
def showAnts(R):
    a = document.getElementById("copy-ants")
    a.hidden = False
    placeBox(a, rangeRect(R), 1)
    a._R = R
    a._sheet = sh().id
def hideAnts():
    a = document.getElementById("copy-ants")
    if a:
        a.hidden = True
def clearClip():
    clip = None
    hideAnts()
    if painterApply.pending:
        endPainter()
    setStatusInfo("")
def onGridScroll():
    a = document.getElementById("copy-ants")
    if a and not a.hidden and a._R and a._sheet == sh().id:
        placeBox(a, rangeRect(a._R), 1)
def clipFromSelection(cut):
    R = rng()
    s = sh()
    cells = []
    lines = []
    html = "<table>"
    cfor let r = R.r0; r <= R.r1; r += 1:
        row = []
        txt = []
        html += "<tr>"
        cfor let c = R.c0; c <= R.c1; c += 1:
            id = idOf(r, c)
            row.push({"raw": s.data[id], "st": JSON.parse(JSON.stringify(s.styles[id])) if s.styles[id] else None, "note": s.notes[id], "v": valueAt(r, c)})
            t = displayText(r, c)
            txt.push("\"" + t.replace(regex(r'"', "g"), "\"\"") + "\"" if regex(r'[\t\n"]', "").test(t) else t)
            html += f"<td>{escapeHtml(t)}</td>"
        html += "</tr>"
        cells.push(row)
        lines.push(txt.join("\t"))
    html += "</table>"
    tsv = lines.join("\n")
    return {"sheetId": s.id, "R": R, "cells": cells, "cut": cut, "tsv": tsv, "html": html}
def onCopy(e, cut):
    if extras.length:
        e.preventDefault()
        toast("That command can't be used on multiple selections!")
        return
    clip = clipFromSelection(cut)
    e.clipboardData.setData("text/plain", clip.tsv)
    e.clipboardData.setData("text/html", clip.html)
    e.preventDefault()
    showAnts(clip.R)
    setStatusInfo("Select destination and press ENTER or choose Paste!")
    toast("Cut! Pick a spot and paste!" if cut else "Copied!")
def doCopy(cut):
    if not needSingleRange():
        return
    clip = clipFromSelection(cut)
    showAnts(clip.R)
    setStatusInfo("Select destination and press ENTER or choose Paste!")
    if navigator.clipboard and navigator.clipboard.writeText:
        def on_error():
            pass
        navigator.clipboard.writeText(clip.tsv).catch(on_error)
    toast("Cut! Pick a spot and paste!" if cut else "Copied!")
def onPaste(e):
    text = e.clipboardData.getData("text/plain")
    e.preventDefault()
    if clip and (text == clip.tsv or not text):
        pasteClip("all")
    elif text:
        pasteExternal(text)
async def pasteFromButton(modeName):
    if clip:
        pasteClip(modeName)
        return
    try:
        text = await navigator.clipboard.readText()
        if text:
            pasteExternal(text)
    except Exception as err:
        toast("Press ⌘V to paste from other apps!")
def parseDelimited(text, delim):
    rows = []
    row = []
    cell = ""
    q = False
    cfor let i = 0; i < text.length; i += 1:
        ch = text[i]
        if q:
            if ch == "\"":
                if text[i + 1] == "\"":
                    cell += "\""
                    i += 1
                else:
                    q = False
            else:
                cell += ch
        elif ch == "\"" and cell == "":
            q = True
        elif ch == delim:
            row.push(cell)
            cell = ""
        elif ch == "\n" or ch == "\r":
            if ch == "\r" and text[i + 1] == "\n":
                i += 1
            row.push(cell)
            rows.push(row)
            row = []
            cell = ""
        else:
            cell += ch
    if cell != "" or row.length:
        row.push(cell)
        rows.push(row)
    return rows
def ensureSize(s, rows, cols):
    grew = False
    if rows > s.rows:
        s.rows = Math.min(MAX_ROWS, rows + 20)
        grew = True
    if cols > s.cols:
        s.cols = Math.min(MAX_COLS, cols + 2)
        grew = True
    return grew
def pasteExternal(text):
    delim = "\t" if text.includes("\t") else ("," if text.split("\n")[0].includes(",") and text.split("\n").length > 1 else "\t")
    rows = parseDelimited(text.replace(regex(r"\n$", ""), ""), delim)
    if not rows.length:
        return
    s = sh()
    r0 = rng().r0
    c0 = rng().c0
    grew = False
    def change_fn_12():
        def map_r(r):
            return r.length
        grew = ensureSize(s, r0 + rows.length - 1, c0 + Math.max(*rows.map(map_r)))
        def each_row_2(row, i):
            def each_v(v, j):
                if r0 + i > s.rows or c0 + j >= s.cols:
                    return
                setRaw(s, r0 + i, c0 + j, v)
                autoFormat(s, r0 + i, c0 + j, v)
            return row.forEach(each_v)
        rows.forEach(each_row_2)
        sel.anchor = {"r": r0, "c": c0}
        def map_r_2(r):
            return r.length
        sel.focus = clampCell({"r": r0 + rows.length - 1, "c": c0 + Math.max(*rows.map(map_r_2)) - 1})
    change(change_fn_12, {"rebuild": grew})
    cascadeIn(rng())
def cascadeIn(R):
    n = 0
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            if (n++) < 400:
                animCell(r, c, "in", Math.min(500, (r - R.r0 + (c - R.c0)) * 22))
def pasteClip(modeName):
    if not clip:
        return
    s = sh()
    def find_x(x):
        return x.id == clip.sheetId
    src = book.sheets.find(find_x)
    D = rng()
    h = clip.cells.length
    w = clip.cells[0].length
    transpose = modeName == "transpose"
    if transpose:
        t = h
        h = w
        w = t
    # Tile when the destination is a whole multiple of the copied block!
    dh = D.r1 - D.r0 + 1
    dw = D.c1 - D.c0 + 1
    tilesR = dh / h if dh % h == 0 else 1
    tilesC = dw / w if dw % w == 0 else 1
    target = {"r0": D.r0, "c0": D.c0, "r1": D.r0 + h * tilesR - 1, "c1": D.c0 + w * tilesC - 1}
    grew = False
    def change_fn_13():
        grew = ensureSize(s, target.r1, target.c1 + 1)
        if clip.cut and src:
            cfor let r = clip.R.r0; r <= clip.R.r1; r += 1:
                cfor let c = clip.R.c0; c <= clip.R.c1; c += 1:
                    const id = idOf(r, c)
                    del src.data[id]
                    del src.styles[id]
                    del src.notes[id]
        cfor let tr = 0; tr < tilesR; tr += 1:
            cfor let tc = 0; tc < tilesC; tc += 1:
                cfor let i = 0; i < h; i += 1:
                    cfor let j = 0; j < w; j += 1:
                        cell = clip.cells[j][i] if transpose else clip.cells[i][j]
                        const r = target.r0 + tr * h + i
                        const c = target.c0 + tc * w + j
                        if r > s.rows or c >= s.cols:
                            continue
                        srcR = clip.R.r0 + (j if transpose else i)
                        srcC = clip.R.c0 + (i if transpose else j)
                        const id = idOf(r, c)
                        if modeName != "formats":
                            raw = cell.raw
                            if modeName == "values":
                                v = cell.v
                                raw = undefined if v is null or v == undefined else (String(v) if typeof(v) == "number" else (("TRUE" if v else "FALSE") if typeof(v) == "boolean" else (v.code if isErrVal(v) else String(v))))
                            elif raw and raw[0] == "=" and not clip.cut:
                                raw = FormulaEngine.shiftFormula(raw, r - srcR, c - srcC)
                            setRaw(s, r, c, raw)
                            if cell.note and modeName == "all":
                                s.notes[id] = cell.note
                        if modeName != "values" and modeName != "formulas":
                            if cell.st:
                                s.styles[id] = JSON.parse(JSON.stringify(cell.st))
                            else:
                                del s.styles[id]
        if clip.cut and src == s and not transpose and tilesR == 1 and tilesC == 1:
            followMove(src, clip.R, target.r0 - clip.R.r0, target.c0 - clip.R.c0)
        sel.anchor = {"r": target.r0, "c": target.c0}
        sel.focus = clampCell({"r": target.r1, "c": target.c1})
        sel.act = {"r": target.r0, "c": target.c0}
    change(change_fn_13, {"rebuild": grew})
    cascadeIn(target)
    if clip.cut:
        clearClip()
    playAeroClickSound(720, 0.07)
# ==========================================
# RIBBON STATE & COMBOS
# ==========================================
def syncRibbonState():
    if not document.getElementById("ribbon"):
        return
    st = curStyle()
    def on(cmd, v):
        def each_b_3(b):
            return b.classList.toggle("on", not not v)
        return document.querySelectorAll(f"[data-cmd=\"{cmd}\"]").forEach(each_b_3)
    on("bold", st.b)
    on("italic", st.i)
    on("underline", st.u)
    on("strike", st.s)
    on("alignLeft", st.align == "left")
    on("alignCenter", st.align == "center")
    on("alignRight", st.align == "right")
    on("alignTop", st.valign == "top")
    on("alignMiddle", st.valign == "middle")
    on("alignBottom", not st.valign or st.valign == "bottom")
    on("wrap", st.wrap)
    on("filter", not not sh().filter)
    fn = document.getElementById("font-name")
    if fn and document.activeElement != fn:
        fn.value = fontLabel(st.font)
        fn.style.fontFamily = st.font or ""
    fs = document.getElementById("font-size")
    if fs and document.activeElement != fs:
        fs.value = st.size or 13
    fm = document.getElementById("fmt-name")
    if fm:
        fm.value = (FORMATS[st.fmt or "general"] or FORMATS.general).label
def wireCombos():
    fn = document.getElementById("font-name")
    def on_keydown_2(e):
        if e.key == "Enter":
            e.preventDefault()
            v = fn.value.trim()
            def find_f_2(f):
                return f[0].toLowerCase() == v.toLowerCase()
            hit = FONT_LIST.find(find_f_2)
            setFont(hit[1] if hit else (("'" + String(v.replace(regex(r"'", "g"), "")) + "', sans-serif") if v else ""))
            focusGrid()
        if e.key == "Escape":
            syncRibbonState()
            focusGrid()
    fn.addEventListener("keydown", on_keydown_2)
    def on_focus():
        if isEditing():
            commitEdit(0, 0)
        fn.select()
    fn.addEventListener("focus", on_focus)
    fs = document.getElementById("font-size")
    def on_keydown_3(e):
        if e.key == "Enter":
            e.preventDefault()
            setFontSize(fs.value)
            focusGrid()
        if e.key == "Escape":
            syncRibbonState()
            focusGrid()
    fs.addEventListener("keydown", on_keydown_3)
    def on_focus_2():
        if isEditing():
            commitEdit(0, 0)
        fs.select()
    fs.addEventListener("focus", on_focus_2)
    nb = document.getElementById("name-box")
    def on_focus_3():
        if isEditing():
            commitEdit(0, 0)
        nb.select()
    nb.addEventListener("focus", on_focus_3)
    def on_keydown_4(e):
        if e.key == "Enter":
            e.preventDefault()
            goToRef(nb.value)
            nb.blur()
            focusGrid()
        if e.key == "Escape":
            nb.blur()
            updateNameBox()
            focusGrid()
    nb.addEventListener("keydown", on_keydown_4)
    def on_blur():
        return setTimeout(updateNameBox, 0)
    nb.addEventListener("blur", on_blur)
    def on_mousedown_4(e):
        e.preventDefault()
        cancelEdit()
    document.getElementById("fx-cancel").addEventListener("mousedown", on_mousedown_4)
    def on_mousedown_5(e):
        e.preventDefault()
        if isEditing():
            commitEdit(0, 0)
    document.getElementById("fx-enter").addEventListener("mousedown", on_mousedown_5)
    def on_click_5():
        return document.body.classList.toggle("fbar-tall")
    document.getElementById("fbar-expand").addEventListener("click", on_click_5)
    bn = document.getElementById("book-name")
    syncBookName()
    def on_input():
        bn.size = Math.max(6, bn.value.length + 1)
    bn.addEventListener("input", on_input)
    def on_change_2():
        book.name = bn.value.trim() or "Book1"
        syncBookName()
        persistSheets()
    bn.addEventListener("change", on_change_2)
    def on_keydown_5(e):
        if e.key == "Enter" or e.key == "Escape":
            bn.blur()
            focusGrid()
    bn.addEventListener("keydown", on_keydown_5)
    document.title = book.name + " - Imbuer"
def syncBookName():
    bn = document.getElementById("book-name")
    bn.value = book.name
    bn.size = Math.max(6, book.name.length + 1)
    document.title = book.name + " - Imbuer"
# Loading a different workbook drops the old clipboard marquee!
def resetTransient():
    global selectedChart, filterHidden
    clip = None
    hideAnts()
    setStatusInfo("")
    selectedChart = None
    filterHidden = {}
# Go to "C10", "A1:D5", "Sheet2!B3" or a whole column/row!
def goToRef(text):
    text = String(text or "").trim()
    if not text:
        return False
    sheetName = None
    ref = text
    bang = text.lastIndexOf("!")
    if bang > 0:
        sheetName = text.slice(0, bang).replace(regex(r"^'|'$", "g"), "").replace(regex(r"''", "g"), "'")
        ref = text.slice(bang + 1)
    if sheetName:
        def find_index_s(s):
            return s.name.toLowerCase() == sheetName.toLowerCase()
        i = book.sheets.findIndex(find_index_s)
        if i < 0:
            toast("There is no sheet named " + sheetName + "!")
            return False
        switchSheet(i)
    refs = FormulaEngine.refsIn("=" + ref.toUpperCase())
    if not refs.length:
        toast("That isn't a cell or range!")
        return False
    x = refs[0].ref
    s = sh()
    R = {"r0": x.r0, "r1": Math.min(x.r1, s.rows), "c0": x.c0, "c1": Math.min(x.c1, s.cols - 1)}
    if R.r0 > s.rows or R.c0 >= s.cols:
        if ensureSize(s, R.r1, R.c1 + 1):
            initGrid()
    if R.r0 == R.r1 and R.c0 == R.c1:
        selectCell(R.r0, R.c0)
    else:
        selectRange(R, {"shine": True})
    return True
async def goToDialog():
    v = await promptDialog("Go To", "Reference (like C10, A1:D5 or Sheet2!B3)", idOf(sel.act.r, sel.act.c))
    if v:
        goToRef(v)
# ==========================================
# MENU DEFINITIONS
# ==========================================
def fnMenu(cat):
    def keep_f(f):
        return f.cat == cat
    def map_f(f):
        def run_2():
            return insertFunctionName(f.name)
        return {"label": f.name, "title": f.sig + " — " + f.desc, "run": run_2}
    return FormulaEngine.functionList().filter(keep_f).map(map_f)
def layout_0bgh():
    def run_3():
        return setLayout("excel")
    def run_4():
        return setLayout("classic")
    def run_5():
        return openBackstage("options")
    return [{"label": "Excel", "icon": "layout", "checked": prefs.layout != "classic", "run": run_3}, {"label": "Imbuer Classic", "icon": "sparkle", "checked": prefs.layout == "classic", "run": run_4}, {"sep": True}, {"label": "Settings…", "icon": "gear", "run": run_5}]
def paste_0bgh():
    def run_6():
        return pasteFromButton("all")
    def run_7():
        return pasteFromButton("values")
    def run_8():
        return pasteFromButton("formulas")
    def run_9():
        return pasteFromButton("formats")
    def run_10():
        return pasteFromButton("transpose")
    return [{"label": "Paste", "icon": "paste", "kbd": "⌘V", "run": run_6}, {"label": "Paste Values", "icon": "paste", "run": run_7}, {"label": "Paste Formulas", "icon": "paste", "run": run_8}, {"label": "Paste Formatting", "icon": "brush", "run": run_9}, {"label": "Transpose", "icon": "refresh", "run": run_10}]
def fonts_0bgh():
    def map_f_2(f):
        def run_11():
            return setFont(f[1])
        return {"label": f[0], "style": ("font-family:" + String(f[1] or "inherit")), "checked": (curStyle().font or "") == f[1], "run": run_11}
    return FONT_LIST.map(map_f_2)
def sizes_0bgh():
    def map_sz(sz):
        def run_12():
            return setFontSize(sz)
        return {"label": String(sz), "checked": (curStyle().size or 13) == sz, "run": run_12}
    return FONT_SIZES.map(map_sz)
def borders_0bgh():
    def b(label, kind):
        def run_13():
            return setBorders(kind)
        return {"label": label, "icon": "borders", "run": run_13}
    def run_14():
        def on_pick(c):
            return setBorders("all" if lastBorder == "none" else lastBorder, c or "#000000")
        return paletteMenu(document.querySelector("[data-menu=\"borders\"]"), {"onPick": on_pick})
    return [b("Bottom Border", "bottom"), b("Top Border", "top"), b("Left Border", "left"), b("Right Border", "right"), {"sep": True}, b("No Border", "none"), b("All Borders", "all"), b("Outside Borders", "outside"), b("Thick Outside Borders", "thickOutside"), {"sep": True}, b("Bottom Double Border", "doubleBottom"), b("Thick Bottom Border", "thickBottom"), b("Top and Bottom Border", "topBottom"), {"sep": True}, {"label": "Border Color…", "icon": "droplet", "run": run_14}]
def num_formats_0bgh():
    def map_k(k):
        def run_15():
            return setNumFormat(k)
        return {"html": f"<span class=\"nf-name\">{FORMATS[k].label}</span><span class=\"nf-sample\">{escapeHtml(sampleFor(k))}</span>", "label": FORMATS[k].label, "checked": (curStyle().fmt or "general") == k, "run": run_15}
    def run_16():
        return formatCellsDialog()
    return Object.keys(FORMATS).map(map_k).concat([{"sep": True}, {"label": "More Number Formats…", "icon": "format", "run": run_16}])
def auto_sum_0bgh():
    def run_17():
        return autoSum("SUM")
    def run_18():
        return autoSum("AVERAGE")
    def run_19():
        return autoSum("COUNT")
    def run_20():
        return autoSum("MAX")
    def run_21():
        return autoSum("MIN")
    def run_22():
        return insertFunctionDialog()
    return [{"html": "<b class=\"glyph sigma\">Σ</b> Sum", "label": "Sum", "run": run_17}, {"label": "Average", "run": run_18}, {"label": "Count Numbers", "run": run_19}, {"label": "Max", "run": run_20}, {"label": "Min", "run": run_21}, {"sep": True}, {"label": "More Functions…", "run": run_22}]
def fill_0bgh():
    def run_23():
        return fillDir("down")
    def run_24():
        return fillDir("right")
    def run_25():
        return fillDir("up")
    def run_26():
        return fillDir("left")
    def run_27():
        return runCmd("fillSeries")
    return [{"label": "Down", "icon": "fillDown", "kbd": "⌘D", "run": run_23}, {"label": "Right", "icon": "arrowR", "kbd": "⌘R", "run": run_24}, {"label": "Up", "icon": "chevUp", "run": run_25}, {"label": "Left", "icon": "arrowL", "run": run_26}, {"sep": True}, {"label": "Series…", "icon": "fillDown", "run": run_27}]
def clear_0bgh():
    def run_28():
        return runCmd("clearAll")
    def run_29():
        return runCmd("clearFormats")
    def run_30():
        return runCmd("clearContents")
    def run_31():
        def change_fn_14():
            return clearContents(None, "notes")
        return change(change_fn_14)
    return [{"label": "Clear All", "icon": "eraser", "run": run_28}, {"label": "Clear Formats", "icon": "eraser", "run": run_29}, {"label": "Clear Contents", "icon": "eraser", "kbd": "Del", "run": run_30}, {"label": "Clear Notes", "icon": "note", "run": run_31}]
def find_select_0bgh():
    def run_32():
        return openFind(False)
    def run_33():
        return openFind(True)
    def run_34():
        def select_where_fn_raw(raw):
            return raw[0] == "="
        return selectWhere(select_where_fn_raw)
    def run_35():
        def select_where_fn_raw_2(raw, id):
            return not not sh().notes[id]
        return selectWhere(select_where_fn_raw_2, True)
    def run_36():
        def select_where_fn_raw_3(raw):
            return raw[0] != "="
        return selectWhere(select_where_fn_raw_3)
    return [{"label": "Find…", "icon": "find", "kbd": "⌘F", "run": run_32}, {"label": "Replace…", "icon": "refresh", "kbd": "⌃H", "run": run_33}, {"label": "Go To…", "icon": "goto", "kbd": "⌘G", "run": goToDialog}, {"sep": True}, {"label": "Select Formulas", "icon": "showFormulas", "run": run_34}, {"label": "Select Notes", "icon": "note", "run": run_35}, {"label": "Select Constants", "icon": "calc", "run": run_36}]
def insert_cells_0bgh():
    def run_37():
        return runCmd("insertRows")
    def run_38():
        return runCmd("insertCols")
    def run_39():
        return addSheet()
    return [{"label": "Insert Sheet Rows", "icon": "insertRow", "run": run_37}, {"label": "Insert Sheet Columns", "icon": "insertRow", "run": run_38}, {"sep": True}, {"label": "Insert Sheet", "icon": "plus", "kbd": "⇧F11", "run": run_39}]
def delete_cells_0bgh():
    def run_40():
        return runCmd("deleteRows")
    def run_41():
        return runCmd("deleteCols")
    def run_42():
        return deleteSheet(book.active)
    return [{"label": "Delete Sheet Rows", "icon": "deleteRow", "run": run_40}, {"label": "Delete Sheet Columns", "icon": "deleteRow", "run": run_41}, {"sep": True}, {"label": "Delete Sheet", "icon": "trash", "run": run_42}]
def format_cells_0bgh():
    def run_43():
        R = rng()
        def change_fn_15():
            cfor let r = R.r0; r <= R.r1; r += 1:
                autoFit("row", r, True)
        change(change_fn_15, {"rebuild": True})
    def run_44():
        R = rng()
        def change_fn_16():
            cfor let c = R.c0; c <= R.c1; c += 1:
                autoFit("col", c, True)
        change(change_fn_16, {"rebuild": True})
    def sub_2():
        def run_45():
            return hideRows(True)
        def run_46():
            return hideCols(True)
        def run_47():
            return hideRows(False)
        def run_48():
            return hideCols(False)
        return [{"label": "Hide Rows", "icon": "eyeOff", "run": run_45}, {"label": "Hide Columns", "icon": "eyeOff", "run": run_46}, {"label": "Unhide Rows", "icon": "eye", "run": run_47}, {"label": "Unhide Columns", "icon": "eye", "run": run_48}]
    def run_49():
        return renameSheetInline(book.active)
    def run_50():
        def on_pick_2(c):
            return setTabColor(book.active, c)
        return paletteMenu(document.querySelector("[data-menu=\"formatCells\"]"), {"auto": "No Color", "onPick": on_pick_2})
    def run_51():
        return formatCellsDialog()
    return [{"header": "Cell Size"}, {"label": "Row Height…", "icon": "rowH", "run": rowHeightDialog}, {"label": "AutoFit Row Height", "icon": "rowH", "run": run_43}, {"label": "Column Width…", "icon": "colW", "run": colWidthDialog}, {"label": "AutoFit Column Width", "icon": "colW", "run": run_44}, {"label": "Default Width…", "icon": "colW", "run": colWidthDialog}, {"header": "Visibility"}, {"label": "Hide & Unhide", "icon": "eyeOff", "sub": sub_2}, {"header": "Organize Sheets"}, {"label": "Rename Sheet", "icon": "pencil", "run": run_49}, {"label": "Tab Color", "icon": "droplet", "run": run_50}, {"sep": True}, {"label": "Format Cells…", "icon": "format", "kbd": "⌘1", "run": run_51}]
def fill_color_0bgh(el):
    def on_pick_3(c):
        if c:
            lastFill = c
        updateColorBars()
        styleAll("fill", c)
        pulseSelection()
    return paletteMenu(el, {"auto": "No Fill", "gel": True, "onPick": on_pick_3})
def font_color_0bgh(el):
    def on_pick_4(c):
        if c:
            lastFontColor = c
        updateColorBars()
        styleAll("color", c)
        pulseSelection()
    return paletteMenu(el, {"auto": "Automatic", "onPick": on_pick_4})
def zoom_0bgh():
    def map_z(z):
        def run_52():
            return setZoom(z / 100)
        return {"label": z + "%", "checked": Math.round(zf() * 100) == z, "run": run_52}
    return [25, 50, 75, 100, 125, 150, 200, 300].map(map_z).concat([{"sep": True}, {"label": "Zoom to Selection", "icon": "zoomSel", "run": zoomToSelection}])
def goto_0bgh():
    def map_s(s, i):
        def run_53():
            return switchSheet(i)
        return {"label": s.name, "icon": "table", "checked": i == book.active, "run": run_53}
    return [{"label": "Go To…", "icon": "goto", "kbd": "⌘G", "run": goToDialog}, {"sep": True}].concat(book.sheets.map(map_s))
def symbols_0bgh():
    sy = ["©", "®", "™", "°", "±", "×", "÷", "≈", "≠", "≤", "≥", "∞", "√", "π", "Σ", "Δ", "µ", "€", "£", "¥", "¢", "§", "¶", "•", "→", "←", "↑", "↓", "★", "☆", "✓", "✗", "♥", "☀", "☁", "⚡"]
    def map_c_2(c):
        return f"<button data-sym=\"{c}\">{c}</button>"
    def wire_3(d):
        def on_click_6(e):
            b = e.target.closest("[data-sym]")
            if not b:
                return
            closeMenus()
            insertSymbol(b.dataset.sym)
        return d.addEventListener("click", on_click_6)
    return [{"html": ("<div class=\"sym-grid\">" + String(sy.map(map_c_2).join("")) + "</div>"), "wire": wire_3}]
def fn_math_0bgh():
    return fnMenu("Math")
def fn_statistical_0bgh():
    return fnMenu("Statistical")
def fn_logical_0bgh():
    return fnMenu("Logical").concat([{"sep": True}], fnMenu("Information"))
def fn_text_0bgh():
    return fnMenu("Text")
def fn_lookup_0bgh():
    return fnMenu("Lookup")
def fn_date_0bgh():
    return fnMenu("Date")
MENUS = {"layout": layout_0bgh, "paste": paste_0bgh, "fonts": fonts_0bgh, "sizes": sizes_0bgh, "borders": borders_0bgh, "numFormats": num_formats_0bgh, "autoSum": auto_sum_0bgh, "fill": fill_0bgh, "clear": clear_0bgh, "findSelect": find_select_0bgh, "insertCells": insert_cells_0bgh, "deleteCells": delete_cells_0bgh, "formatCells": format_cells_0bgh, "fillColor": fill_color_0bgh, "fontColor": font_color_0bgh, "zoom": zoom_0bgh, "goto": goto_0bgh, "symbols": symbols_0bgh, "fnMath": fn_math_0bgh, "fnStatistical": fn_statistical_0bgh, "fnLogical": fn_logical_0bgh, "fnText": fn_text_0bgh, "fnLookup": fn_lookup_0bgh, "fnDate": fn_date_0bgh}
def registerMenus(more):
    Object.assign(MENUS, more)
def sampleFor(fmt):
    v = valueAt(sel.act.r, sel.act.c)
    n = v if typeof(v) == "number" else 1234.5
    if fmt == "general":
        return fmtGeneral(v) if typeof(v) == "number" else ("" if v is null else String(v)).slice(0, 14)
    if fmt == "text":
        return String(v) if typeof(v) == "number" else "Abc"
    return formatValue(n, {"fmt": fmt, "dec": FORMATS[fmt].dec}).slice(0, 26)
def insertSymbol(ch):
    if isEditing():
        inp = activeInput()
        a = inp.selectionStart
        inp.value = inp.value.slice(0, a) + ch + inp.value.slice(inp.selectionEnd)
        inp.setSelectionRange(a + ch.length, a + ch.length)
        inp.focus()
        edInput(inp.id == "formula-input")
    else:
        startEdit({"initial": (sh().data[idOf(sel.act.r, sel.act.c)] or "") + ch})
def selectWhere(test, includeEmpty):
    global sel, extras
    s = sh()
    hits = []
    keys = Set(Object.keys(s.data))
    if includeEmpty:
        def each_k(k):
            return keys.add(k)
        Object.keys(s.notes).forEach(each_k)
    for k in keys:
        raw = s.data[k] or ""
        if (raw != "" or includeEmpty) and test(raw, k):
            hits.push(rcOf(k))
    if not hits.length:
        toast("No cells were found!")
        return
    def compare_a(a, b):
        return a.r - b.r or a.c - b.c
    hits.sort(compare_a)
    first = hits[0]
    sel = {"anchor": {**first}, "focus": {**first}, "act": {**first}}
    def map_p(p):
        return {"r0": p.r, "r1": p.r, "c0": p.c, "c1": p.c}
    extras = hits.slice(1, 400).map(map_p)
    drawSel({"scroll": True})
    toast(hits.length + " cell" + ("" if hits.length == 1 else "s") + " selected!")
def updateColorBars():
    fb = document.getElementById("fill-bar")
    tb = document.getElementById("font-bar")
    if fb:
        fb.style.background = lastFill
    if tb:
        tb.style.background = lastFontColor
# ==========================================
# FORMAT CELLS DIALOG
# ==========================================
async def formatCellsDialog():
    st = curStyle()
    cur = st.fmt or "general"
    v = valueAt(sel.act.r, sel.act.c)
    def map_k_2(k):
        return ("<button class=\"fc-opt" + String(" on" if k == cur else "") + "\" data-f=\"" + String(k) + "\">" + String(FORMATS[k].label) + "</button>")
    body = ("<div class=\"fc-grid\">\n        <div class=\"fc-list\" role=\"listbox\">" + String(Object.keys(FORMATS).map(map_k_2).join("")) + "</div>\n        <div class=\"fc-side\">\n            <div class=\"fc-sample-label\">Sample</div>\n            <div class=\"fc-sample\" id=\"fc-sample\"></div>\n            <label class=\"dlg-field inline\"><span>Decimal places</span><input type=\"number\" id=\"fc-dec\" min=\"0\" max=\"12\" value=\"" + String(st.dec if st.dec != undefined else ((0 if cur == "percent" else FORMATS[cur].dec) if FORMATS[cur].dec != undefined else 2)) + "\"></label>\n            <label class=\"dlg-check\"><input type=\"checkbox\" id=\"fc-sep\"" + String(" checked" if st.sep else "") + "> Use 1000 separator (,)</label>\n            <p class=\"dlg-hint\" id=\"fc-desc\"></p>\n        </div>\n    </div>")
    chosen = cur
    DESC = {"general": "General cells have no specific number format!", "number": "For general display of numbers!", "currency": "For money values, with a $ sign!", "accounting": "Lines up currency symbols and decimal points!", "date": "Shows date serial numbers as dates!", "longdate": "Dates with the weekday spelled out!", "time": "Shows the time of day!", "percent": "Multiplies by 100 and adds a % sign!", "comma": "Thousands separators and decimals!", "fraction": "Shows decimals as the nearest fraction!", "scientific": "Exponent notation for really big or tiny numbers!", "text": "Treats the cell as text, even numbers!"}
    def on_open(d):
        def upd():
            const dec = +d.querySelector("#fc-dec").value
            const sep = d.querySelector("#fc-sep").checked
            sample = v if typeof(v) == "number" else 1234.5678
            d.querySelector("#fc-sample").textContent = String("Abc" if v is null else v) if chosen == "text" else formatValue(sample, {"fmt": chosen, "dec": dec, "sep": sep})
            d.querySelector("#fc-desc").textContent = DESC[chosen] or ""
            decOk = ["number", "currency", "accounting", "percent", "comma", "scientific"].includes(chosen)
            d.querySelector("#fc-dec").disabled = not decOk
            d.querySelector("#fc-sep").disabled = chosen != "number"
        def each_b_4(b):
            def on_click_7():
                def each_x(x):
                    return x.classList.remove("on")
                d.querySelectorAll(".fc-opt").forEach(each_x)
                b.classList.add("on")
                chosen = b.dataset.f
                if FORMATS[chosen].dec != undefined and st.fmt != chosen:
                    d.querySelector("#fc-dec").value = 0 if chosen == "percent" else FORMATS[chosen].dec
                upd()
            return b.addEventListener("click", on_click_7)
        d.querySelectorAll(".fc-opt").forEach(each_b_4)
        d.querySelector("#fc-dec").addEventListener("input", upd)
        d.querySelector("#fc-sep").addEventListener("change", upd)
        upd()
    r = await openDialog({"title": "Format Cells", "body": body, "width": 470, "onOpen": on_open})
    if r.value != "ok":
        return
    dec = +r.el.querySelector("#fc-dec").value
    sep = r.el.querySelector("#fc-sep").checked
    def change_fn_17():
        for R in allRanges():
            setStyleProp(R, "fmt", None if chosen == "general" else chosen)
            setStyleProp(R, "dec", dec if FORMATS[chosen].dec != undefined else None)
            setStyleProp(R, "sep", True if chosen == "number" and sep else None)
    change(change_fn_17)
    pulseSelection()
# ==========================================
# ROWS & COLUMNS (insert/delete keep formulas pointing at the right cells)
# ==========================================
def shiftKeyed(obj, axis, at, n):
    out = {}
    for k in Object.keys(obj):
        p = rcOf(k)
        js(r"""let { r, c } = p;""")
        declare r, c
        if axis == "row":
            if n < 0 and r >= at and r < at - n:
                continue
            if r >= at:
                r += n
        else:
            if n < 0 and c >= at and c < at - n:
                continue
            if c >= at:
                c += n
        if r < 1 or c < 0:
            continue
        out[idOf(r, c)] = obj[k]
    return out
def shiftIndexed(obj, at, n):
    out = {}
    for k in Object.keys(obj):
        i = +k
        if n < 0 and i >= at and i < at - n:
            continue
        if i >= at:
            i += n
        out[i] = obj[k]
    return out
def shiftRangeObj(R, axis, at, n):
    if not R:
        return R
    a = "r0" if axis == "row" else "c0"
    b = "r1" if axis == "row" else "c1"
    X = Object.assign({}, R)
    if n > 0:
        if X[a] >= at:
            X[a] += n
        if X[b] >= at:
            X[b] += n
    else:
        cnt = -n
        end = at + cnt - 1
        if X[a] >= at and X[b] <= end:
            return None
        if X[a] > end:
            X[a] -= cnt
        elif X[a] >= at:
            X[a] = at
        if X[b] > end:
            X[b] -= cnt
        elif X[b] >= at:
            X[b] = at - 1
    return X
def structuralChange(axis, at, n):
    s = sh()
    s.data = shiftKeyed(s.data, axis, at, n)
    s.styles = shiftKeyed(s.styles, axis, at, n)
    s.notes = shiftKeyed(s.notes, axis, at, n)
    s.sparks = shiftKeyed(s.sparks, axis, at, n)
    if axis == "row":
        s.rowH = shiftIndexed(s.rowH, at, n)
        s.hiddenRows = shiftIndexed(s.hiddenRows, at, n)
        s.rows = Math.max(1, Math.min(MAX_ROWS, s.rows + n))
    else:
        s.colW = shiftIndexed(s.colW, at, n)
        s.hiddenCols = shiftIndexed(s.hiddenCols, at, n)
        s.cols = Math.max(1, Math.min(MAX_COLS, s.cols + n))
    # Every formula in the workbook that points here follows the move!
    for other in book.sheets:
        for k in Object.keys(other.data):
            v = other.data[k]
            if typeof(v) == "string" and v[0] == "=":
                other.data[k] = FormulaEngine.adjustFormula(v, {"axis": axis, "at": at, "count": n, "sheet": s.name, "formulaSheet": other.name})
    for id in Object.keys(s.sparks):
        sp = s.sparks[id]
        moved = FormulaEngine.adjustFormula("=" + sp.src, {"axis": axis, "at": at, "count": n, "sheet": s.name, "formulaSheet": s.name}).slice(1)
        if regex(r"#REF!", "").test(moved):
            del s.sparks[id]
        else:
            sp.src = moved
    def map_rule(rule):
        const R = shiftRangeObj(rule, axis, at, n)
        return Object.assign(rule, R) if R else None
    s.cf = s.cf.map(map_rule).filter(Boolean)
    def each_ch(ch):
        const R = shiftRangeObj(ch.src, axis, at, n)
        if R:
            ch.src = R
    s.charts.forEach(each_ch)
    if s.filter:
        R = shiftRangeObj(s.filter, axis, at, n)
        if not R:
            s.filter = None
        else:
            if axis == "col" and s.filter.cols:
                cols = {}
                for k in Object.keys(s.filter.cols):
                    c = +k
                    if n < 0 and c >= at and c < at - n:
                        continue
                    if c >= at:
                        c += n
                    cols[c] = s.filter.cols[k]
                R.cols = cols
            s.filter = Object.assign(s.filter, R)
    # a limited grid shrinks when rows or columns are deleted, and grows when they are inserted inside it
    if axis == "row" and s.limR:
        s.limR = Math.max(1, s.limR + n) if n < 0 else (s.limR + n if at <= s.limR else s.limR)
    if axis == "col" and s.limC:
        s.limC = Math.max(1, s.limC + n) if n < 0 else (s.limC + n if at < s.limC else s.limC)
    if axis == "row" and s.freeze.r >= at:
        s.freeze.r = Math.max(0, s.freeze.r + (n if n > 0 else Math.max(n, at - 1 - s.freeze.r)))
    if axis == "col" and s.freeze.c > at:
        s.freeze.c = Math.max(0, s.freeze.c + (n if n > 0 else Math.max(n, at - s.freeze.c)))
def insertRowsAtSel():
    R = rng()
    n = R.r1 - R.r0 + 1
    if sh().rows + n > MAX_ROWS:
        toast("That would go past " + MAX_ROWS + " rows!")
        return
    def change_fn_18():
        return structuralChange("row", R.r0, n)
    change(change_fn_18, {"rebuild": True})
    cfor let r = R.r0; r < R.r0 + n; r += 1:
        cfor let c = 0; c < Math.min(sh().cols, 30); c += 1:
            animCell(r, c, "in", c * 12)
    toast("Inserted " + n + " row" + ("s" if n > 1 else "") + "!")
def insertColsAtSel():
    R = rng()
    n = R.c1 - R.c0 + 1
    if sh().cols + n > MAX_COLS:
        toast("That would go past " + MAX_COLS + " columns!")
        return
    def change_fn_19():
        return structuralChange("col", R.c0, n)
    change(change_fn_19, {"rebuild": True})
    cfor let c = R.c0; c < R.c0 + n; c += 1:
        cfor let r = 1; r <= Math.min(sh().rows, 40); r += 1:
            animCell(r, c, "in", r * 10)
    toast("Inserted " + n + " column" + ("s" if n > 1 else "") + "!")
def deleteRowsAtSel():
    R = rng()
    s = sh()
    n = R.r1 - R.r0 + 1
    if n >= s.rows:
        toast("You can't delete every row!")
        return
    poof({"r0": R.r0, "r1": R.r1, "c0": 0, "c1": s.cols - 1})
    def later_7():
        def change_fn_20():
            return structuralChange("row", R.r0, -n)
        change(change_fn_20, {"rebuild": True})
        selectCell(Math.min(R.r0, sh().rows), sel.act.c, {"scroll": False})
    setTimeout(later_7, 160 if prefs.anim else 0)
def deleteColsAtSel():
    R = rng()
    s = sh()
    n = R.c1 - R.c0 + 1
    if n >= s.cols:
        toast("You can't delete every column!")
        return
    poof({"r0": 1, "r1": s.rows, "c0": R.c0, "c1": R.c1})
    def later_8():
        def change_fn_21():
            return structuralChange("col", R.c0, -n)
        change(change_fn_21, {"rebuild": True})
        selectCell(sel.act.r, Math.min(R.c0, sh().cols - 1), {"scroll": False})
    setTimeout(later_8, 160 if prefs.anim else 0)
def hideRows(hide):
    R = rng()
    s = sh()
    def change_fn_22():
        if hide:
            cfor let r = R.r0; r <= R.r1; r += 1:
                s.hiddenRows[r] = 1
        elif R.r0 == R.r1:
            s.hiddenRows = {}
        else:
            cfor let r = R.r0; r <= R.r1; r += 1:
                del s.hiddenRows[r]
    change(change_fn_22, {"rebuild": True})
    toast("Rows hidden! Select around them and Unhide to bring them back!" if hide else "Rows unhidden!")
def hideCols(hide):
    R = rng()
    s = sh()
    if hide and R.c1 - R.c0 + 1 >= s.cols:
        toast("You can't hide every column!")
        return
    def change_fn_23():
        if hide:
            cfor let c = R.c0; c <= R.c1; c += 1:
                s.hiddenCols[c] = 1
        elif R.c0 == R.c1:
            s.hiddenCols = {}
        else:
            cfor let c = R.c0; c <= R.c1; c += 1:
                del s.hiddenCols[c]
    change(change_fn_23, {"rebuild": True})
    toast("Columns hidden!" if hide else "Columns unhidden!")
async def rowHeightDialog():
    R = rng()
    v = await promptDialog("Row Height", "Row height (pixels)", sh().rowH[R.r0] or DEF_H)
    if v is null or not +v > 0:
        return
    def change_fn_24():
        cfor let r = R.r0; r <= R.r1; r += 1:
            sh().rowH[r] = Math.min(400, Math.round(+v))
    change(change_fn_24, {"rebuild": True})
async def colWidthDialog():
    R = rng()
    v = await promptDialog("Column Width", "Column width (pixels)", colWidth(R.c0))
    if v is null or not +v > 0:
        return
    def change_fn_25():
        cfor let c = R.c0; c <= R.c1; c += 1:
            sh().colW[c] = Math.min(800, Math.round(+v))
    change(change_fn_25, {"rebuild": True})
# ==========================================
# SHEET TABS
# ==========================================
def drawSheetTabs():
    host = document.getElementById("sheet-tabs")
    if not host:
        return
    ink = document.getElementById("sheet-ink")
    # Same tabs? Just move the highlight (so double-click to rename still lands)!
    existing = [*host.querySelectorAll(".stab")]
    def all_b(b, i):
        return b.textContent == book.sheets[i].name and (b.style.getPropertyValue("--tab") or "") == (book.sheets[i].tabColor or "")
    if existing.length == book.sheets.length and existing.every(all_b):
        def each_b_5(b, i):
            return b.classList.toggle("on", i == book.active)
        existing.forEach(each_b_5)
        requestAnimationFrame(moveSheetInk)
        return
    def each_b_6(b):
        return b.remove()
    existing.forEach(each_b_6)
    def each_b_7(b):
        return b.remove()
    host.querySelectorAll(".stab-edit").forEach(each_b_7)
    def each_s(s, i):
        b = document.createElement("button")
        b.className = "stab" + (" on" if i == book.active else "")
        b.dataset.i = i
        b.textContent = s.name
        if s.tabColor:
            b.style.setProperty("--tab", s.tabColor)
        host.insertBefore(b, ink)
    book.sheets.forEach(each_s)
    requestAnimationFrame(moveSheetInk)
def moveSheetInk():
    host = document.getElementById("sheet-tabs")
    ink = document.getElementById("sheet-ink")
    on = host.querySelector(".stab.on")
    if not on:
        return
    ink.style.left = on.offsetLeft + "px"
    ink.style.width = on.offsetWidth + "px"
    if on.offsetLeft < host.scrollLeft or on.offsetLeft + on.offsetWidth > host.scrollLeft + host.clientWidth:
        on.scrollIntoView({"block": "nearest", "inline": "nearest"})
def uniqueSheetName(base):
    i = 1
    name = base
    def map_s_2(s):
        return s.name.toLowerCase()
    taken = Set(book.sheets.map(map_s_2))
    if regex(r"\d+$", "").test(base):
        m = regex(r"^(.*?)(\d+)$", "").exec(base)
        base = m[1]
        i = +m[2]
    while taken.has(name.toLowerCase()):
        name = base + (++i)
    return name
def addSheet(sheet, at):
    if isEditing():
        commitEdit(0, 0)
    pushUndo()
    n = book.sheets.length + 1
    def any_s(s):
        return s.name.toLowerCase() == "sheet" + n
    while book.sheets.some(any_s):
        n += 1
    s = sheet or newSheet("Sheet" + n)
    idx = Math.max(0, Math.min(book.sheets.length, book.active + 1 if at == undefined else at))
    book.sheets.splice(idx, 0, s)
    if idx <= book.active:
        book.active += 1
    recalc()
    switchSheet(idx)
    tab = document.querySelector(f".stab[data-i=\"{idx}\"]")
    if tab:
        restartAnim(tab, "tab-in")
    persistSheets()
    return s
async def deleteSheet(i):
    global filterHidden
    if book.sheets.length <= 1:
        toast("A workbook needs at least one sheet!")
        return
    s = book.sheets[i]
    if Object.keys(s.data).length:
        ok = await confirmDialog("Delete Sheet", f"Delete \"{s.name}\"? Formulas that use it will show #REF!.", "Delete", True)
        if not ok:
            return
    tab = document.querySelector(f".stab[data-i=\"{i}\"]")
    if tab and prefs.anim:
        tab.classList.add("tab-out")
        def fn_r(r):
            return setTimeout(r, 180)
        await Promise(fn_r)
    pushUndo()
    book.sheets.splice(i, 1)
    book.active = Math.min(book.active - 1 if book.active > i else book.active, book.sheets.length - 1)
    filterHidden = {}
    recalc()
    initGrid()
    drawSheetTabs()
    persistSheets()
def duplicateSheet(i):
    copy = JSON.parse(JSON.stringify(book.sheets[i]))
    copy.id = uid()
    copy.name = uniqueSheetName(book.sheets[i].name.replace(regex(r" \(\d+\)$", ""), "") + " (2)")
    addSheet(copy, i + 1)
def validSheetName(name, except_):
    if not name or name.length > 31:
        return "Sheet names need 1 to 31 characters!"
    if regex(r"[\\/?*[\]:]", "").test(name):
        return "Sheet names can't use \\ / ? * [ ] or :!"
    def any_s_2(s, i):
        return i != except_ and s.name.toLowerCase() == name.toLowerCase()
    if book.sheets.some(any_s_2):
        return "That name is already taken!"
    return None
def renameSheet(i, name):
    err = validSheetName(name, i)
    if err:
        toast(err)
        return False
    old = book.sheets[i].name
    if old == name:
        return True
    pushUndo()
    book.sheets[i].name = name
    for s in book.sheets:
        for k in Object.keys(s.data):
            v = s.data[k]
            if typeof(v) == "string" and v[0] == "=" and v.includes("!"):
                s.data[k] = FormulaEngine.renameSheetInFormula(v, old, name)
    recalc()
    renderAll(False)
    drawSheetTabs()
    persistSheets()
    return True
def renameSheetInline(i):
    tab = document.querySelector(f".stab[data-i=\"{i}\"]")
    if not tab:
        return
    inp = document.createElement("input")
    inp.className = "stab-edit"
    inp.value = book.sheets[i].name
    inp.style.width = Math.max(60, tab.offsetWidth) + "px"
    tab.replaceWith(inp)
    inp.focus()
    inp.select()
    done = False
    def finish(save):
        if done:
            return
        done = True
        name = inp.value.trim()
        inp.remove()
        if save:
            renameSheet(i, name)
        drawSheetTabs()
        focusGrid()
    def on_keydown_6(e):
        e.stopPropagation()
        if e.key == "Enter":
            finish(True)
        if e.key == "Escape":
            finish(False)
    inp.addEventListener("keydown", on_keydown_6)
    def on_blur_2():
        return finish(True)
    inp.addEventListener("blur", on_blur_2)
def setTabColor(i, c):
    pushUndo()
    book.sheets[i].tabColor = c or None
    drawSheetTabs()
    persistSheets()
def moveSheet(from_, to):
    if to < 0 or to >= book.sheets.length or from_ == to:
        return
    pushUndo()
    activeId = sh().id
    const [s] = book.sheets.splice(from_, 1)
    book.sheets.splice(to, 0, s)
    def find_index_x(x):
        return x.id == activeId
    book.active = book.sheets.findIndex(find_index_x)
    recalc()
    renderAll(False)
    # FLIP: tabs slide to their new spots!
    host = document.getElementById("sheet-tabs")
    before = {}
    def each_t_2(t):
        before[t.textContent if book.sheets[+t.dataset.i] else ""] = t.getBoundingClientRect().left
    host.querySelectorAll(".stab").forEach(each_t_2)
    drawSheetTabs()
    if prefs.anim:
        def each_t_3(t):
            was = before[t.textContent]
            if was == undefined:
                return
            dx = was - t.getBoundingClientRect().left
            if not dx:
                return
            t.style.transform = f"translateX({dx}px)"
            t.style.transition = "none"
            def frame():
                t.style.transition = ""
                t.style.transform = ""
            requestAnimationFrame(frame)
        host.querySelectorAll(".stab").forEach(each_t_3)
    persistSheets()
def sheetTabMenu(i, point):
    def run_54():
        return addSheet(undefined, i + 1)
    def run_55():
        return deleteSheet(i)
    def run_56():
        return renameSheetInline(i)
    def run_57():
        return duplicateSheet(i)
    def run_58():
        return moveSheet(i, i - 1)
    def run_59():
        return moveSheet(i, i + 1)
    def run_60():
        def on_pick_5(c):
            return setTabColor(i, c)
        return paletteMenu(document.querySelector(f".stab[data-i=\"{i}\"]"), {"auto": "No Color", "onPick": on_pick_5})
    openMenu(None, [{"label": "Insert Sheet", "icon": "plus", "run": run_54}, {"label": "Delete", "icon": "trash", "disabled": book.sheets.length <= 1, "run": run_55}, {"label": "Rename", "icon": "pencil", "run": run_56}, {"label": "Duplicate", "icon": "duplicate", "run": run_57}, {"sep": True}, {"label": "Move Left", "icon": "arrowL", "disabled": i == 0, "run": run_58}, {"label": "Move Right", "icon": "arrowR", "disabled": i == book.sheets.length - 1, "run": run_59}, {"sep": True}, {"label": "Tab Color", "icon": "droplet", "run": run_60}], {"point": point})
def wireSheetTabs():
    host = document.getElementById("sheet-tabs")
    tdrag = None
    def on_mousedown_6(e):
        t = e.target.closest(".stab")
        if not t or e.button != 0:
            return
        i = +t.dataset.i
        if i != book.active:
            if isEditing() and canPoint():
                switchSheet(i, True)
                e.preventDefault()
                return
            switchSheet(i)
        tdrag = {"i": i, "x": e.clientX, "moved": False}
        def move(ev):
            if not tdrag:
                return
            if Math.abs(ev.clientX - tdrag.x) > 6:
                tdrag.moved = True
            if not tdrag.moved:
                return
            document.body.classList.add("tab-dragging")
            tabs = [*host.querySelectorAll(".stab")]
            to = tabs.length - 1
            cfor let k = 0; k < tabs.length; k += 1:
                r = tabs[k].getBoundingClientRect()
                if ev.clientX < r.left + r.width / 2:
                    to = k
                    break
            def each_x_2(x):
                return x.classList.toggle("drop-here", +x.dataset.i == to and to != tdrag.i)
            host.querySelectorAll(".stab").forEach(each_x_2)
            tdrag.to = to
        def up():
            document.removeEventListener("mousemove", move)
            document.body.classList.remove("tab-dragging")
            def each_x_3(x):
                return x.classList.remove("drop-here")
            host.querySelectorAll(".drop-here").forEach(each_x_3)
            if tdrag and tdrag.moved and tdrag.to != undefined:
                moveSheet(tdrag.i, tdrag.to)
            tdrag = None
        document.addEventListener("mousemove", move)
        document.addEventListener("mouseup", up, {"once": True})
    host.addEventListener("mousedown", on_mousedown_6)
    def on_dblclick(e):
        t = e.target.closest(".stab")
        if t:
            renameSheetInline(+t.dataset.i)
    host.addEventListener("dblclick", on_dblclick)
    def on_contextmenu(e):
        t = e.target.closest(".stab")
        if not t:
            return
        e.preventDefault()
        sheetTabMenu(+t.dataset.i, {"x": e.clientX, "y": e.clientY})
    host.addEventListener("contextmenu", on_contextmenu)
# ==========================================
# STATUS BAR
# ==========================================
def setStatusInfo(t):
    el = document.getElementById("status-info")
    if el:
        el.textContent = t
def fmtStat(n):
    if not isFinite(n):
        return ""
    st = curStyle()
    if st.fmt and st.fmt != "general" and st.fmt != "text":
        return formatValue(n, st)
    return fmtGeneral(Math.round(n * 1e10) / 1e10)
lastStats = ""
def updateStatus():
    el = document.getElementById("status-stats")
    if not el:
        return
    s = sh()
    count = 0
    ncount = 0
    sum = 0
    min = Infinity
    max = -Infinity
    cells = 0
    js(r"""outer:
    for (const R of allRanges()) {
        const r1 = Math.min(R.r1, Math.max(usedBounds(s).r1, R.r0));
        for (let r = R.r0; r <= r1; r++) {
            if (isRowHidden(r)) continue;
            for (let c = R.c0; c <= R.c1; c++) {
                if (++cells > 200000) break outer;
                const raw = s.data[idOf(r, c)];
                if (raw === undefined || raw === '') continue;
                count++;
                const v = valueAt(r, c);
                if (typeof v === 'number') { ncount++; sum += v; if (v < min) min = v; if (v > max) max = v; }
            }
        }
    }""")
    html = ""
    if count > 1:
        if ncount:
            html += f"<span>Average: <b>{escapeHtml(fmtStat(sum / ncount))}</b></span>"
        html += f"<span>Count: <b>{count}</b></span>"
        if ncount:
            html += f"<span class=\"opt\">Min: <b>{escapeHtml(fmtStat(min))}</b></span><span class=\"opt\">Max: <b>{escapeHtml(fmtStat(max))}</b></span>"
            html += f"<span>Sum: <b>{escapeHtml(fmtStat(sum))}</b></span>"
    if html != lastStats:
        el.innerHTML = html
        lastStats = html
        if html:
            restartAnim(el, "blip")
    if s.filter:
        shown = 0
        total = 0
        cfor let r = s.filter.r0 + 1; r <= s.filter.r1; r += 1:
            total += 1
            if not filterHidden[r]:
                shown += 1
        if not clip:
            setStatusInfo("" if shown == total else f"{shown} of {total} records found!")
# ==========================================
# KEYDOWN TOOLBAR (text styles in the editor, or whole cells)
# ==========================================
kdMode = None
def kdBar():
    return document.getElementById("aero-selection-toolbar")
def hideKeydownBar():
    bar = kdBar()
    if not bar:
        return
    bar.classList.remove("show")
    def each_d(d):
        return d.classList.remove("active")
    bar.querySelectorAll(".aero-dropdown").forEach(each_d)
    kdMode = None
def checkKeydownBar():
    if not isEditing():
        if kdMode == "text":
            hideKeydownBar()
        return
    inp = activeInput()
    has = inp.selectionEnd > inp.selectionStart and not FormulaEngine.isFormulaText(inp.value)
    if not has:
        if kdMode == "text":
            hideKeydownBar()
        return
    bar = kdBar()
    kdMode = "text"
    bar.classList.add("show")
    box = (document.getElementById("fbar-wrap") if inp.id == "formula-input" else document.getElementById("editor-wrap")).getBoundingClientRect()
    w = bar.offsetWidth
    h = bar.offsetHeight
    y = box.top - h - 8
    if y < 8:
        y = box.bottom + 8
    bar.style.left = Math.max(8, Math.min(window.innerWidth - w - 8, box.left)) + "px"
    bar.style.top = y + "px"
def showKeydownBarForCells(anchor):
    if isEditing():
        checkKeydownBar()
        if kdMode == "text":
            return
    bar = kdBar()
    if kdMode == "cells":
        hideKeydownBar()
        return
    kdMode = "cells"
    bar.classList.add("show", "cells")
    r = (anchor or document.getElementById("ribbon")).getBoundingClientRect()
    bar.style.left = Math.max(8, Math.min(window.innerWidth - bar.offsetWidth - 8, r.left)) + "px"
    bar.style.top = r.bottom + 6 + "px"
    restartAnim(bar, "pop")
def wrapEditorSelection(open, close):
    inp = activeInput()
    a = inp.selectionStart
    b = inp.selectionEnd
    if b <= a or FormulaEngine.isFormulaText(inp.value):
        return False
    v = inp.value
    inner = v.slice(a, b)
    # Toggle off when the selection is already wrapped!
    if v.slice(a - open.length, a) == open and v.slice(b, b + close.length) == close:
        inp.value = v.slice(0, a - open.length) + inner + v.slice(b + close.length)
        inp.setSelectionRange(a - open.length, b - open.length)
    else:
        inp.value = v.slice(0, a) + open + inner + close + v.slice(b)
        inp.setSelectionRange(a + open.length, b + open.length)
    edInput(inp.id == "formula-input")
    return True
def wrapCells(open, close):
    s = sh()
    n = 0
    def change_fn_26():
        def for_each_selected_fn_r_3(r, c):
            id = idOf(r, c)
            raw = s.data[id]
            if raw == undefined or raw == "" or FormulaEngine.isFormulaText(raw):
                return
            if raw.startsWith(open) and raw.endsWith(close) and raw.length >= open.length + close.length:
                s.data[id] = raw.slice(open.length, raw.length - close.length)
            else:
                s.data[id] = open + raw + close
            n += 1
        forEachSelected(for_each_selected_fn_r_3)
    change(change_fn_26)
    if not n:
        toast("Type some text into the cells first!")
    else:
        def for_each_selected_fn_r_4(r, c):
            return animCell(r, c, "pop", (r - rng().r0 + (c - rng().c0)) * 20)
        forEachSelected(for_each_selected_fn_r_4)
def markersForButton(btn):
    style = btn.getAttribute("data-style")
    if style:
        return {"bold": ["**", "**"], "italic": ["*", "*"], "underline": ["~U~", "~U~"], "code": ["`", "`"], "strike": ["<span class=\"kd-strike\">", "</span>"]}[style]
    cls = btn.getAttribute("data-class")
    if not cls:
        return None
    m = keydownMarkersFor(cls)
    return [m.open, m.close] if m else [f"<span class=\"{cls}\">", "</span>"]
def wireKeydownBar():
    bar = kdBar()
    if not bar:
        return
    def on_mousedown_7(e):
        return e.preventDefault()
    bar.addEventListener("mousedown", on_mousedown_7)
    def on_click_8(e):
        btn = e.target.closest("button, .color-swatch-item, .chip-swatch-item, .effect-swatch-item")
        if not btn:
            return
        if btn.classList.contains("dropdown-toggle"):
            e.stopPropagation()
            playAeroClickSound(500, 0.05)
            parent = btn.parentElement
            def each_d_2(d):
                if d != parent:
                    d.classList.remove("active")
            bar.querySelectorAll(".aero-dropdown").forEach(each_d_2)
            parent.classList.toggle("active")
            return
        playAeroClickSound(600, 0.08)
        marks = markersForButton(btn)
        if not marks:
            return
        if kdMode == "text":
            wrapEditorSelection(marks[0], marks[1])
        else:
            style = btn.getAttribute("data-style")
            if style and style != "code":
                toggleStyleKey({"bold": "b", "italic": "i", "underline": "u", "strike": "s"}[style])
            else:
                wrapCells(marks[0], marks[1])
        def each_d_3(d):
            return d.classList.remove("active")
        bar.querySelectorAll(".aero-dropdown").forEach(each_d_3)
    bar.addEventListener("click", on_click_8)
    def on_mousedown_8(e):
        if kdMode == "cells" and not e.target.closest("#aero-selection-toolbar") and not e.target.closest(".kd-btn"):
            if not e.target.closest("#grid-inner"):
                hideKeydownBar()
    document.addEventListener("mousedown", on_mousedown_8)
# ==========================================
# FORMULA AUTOCOMPLETE + ARGUMENT TIPS
# ==========================================
acState = {"items": [], "idx": 0, "inp": None, "start": 0, "end": 0}
def hideAutocomplete():
    l = document.getElementById("ac-list")
    if l:
        l.hidden = True
    t = document.getElementById("arg-tip")
    if t:
        t.hidden = True
    acState.items = []
def enclosingCall(text, caret):
    def keep_t(t):
        return t.s < caret
    toks = FormulaEngine.tokensOf(text).filter(keep_t)
    stack = []
    cfor let i = 0; i < toks.length; i += 1:
        const t = toks[i]
        if t.t == "lp":
            stack.push({"name": toks[i - 1].v if toks[i - 1] and toks[i - 1].t == "ident" else None, "arg": 0})
        elif t.t == "rp":
            stack.pop()
        elif t.t == "comma" and stack.length:
            stack[stack.length - 1].arg += 1
    cfor let i = stack.length - 1; i >= 0; i -= 1:
        if stack[i].name:
            return stack[i]
    return None
def updateAutocomplete(inp):
    list = document.getElementById("ac-list")
    tip = document.getElementById("arg-tip")
    text = inp.value
    if text[0] != "=" or isKdText(text) or not isEditing():
        hideAutocomplete()
        return
    caret = inp.selectionStart
    before = text.slice(0, caret)
    m = regex(r"(^|[=(,;+\-*/^&<>:\s])([A-Za-z][A-Za-z0-9.]*)$", "").exec(before)
    box = (document.getElementById("fbar-wrap") if inp.id == "formula-input" else document.getElementById("editor-wrap")).getBoundingClientRect()
    fns = FormulaEngine.functionList()
    if m and not regex(r"^[A-Za-z]{1,3}\d+$", "").test(m[2]) and not regex(r"^[A-Za-z0-9.]", "").test(text.slice(caret)):
        pre = m[2].toUpperCase()
        def keep_f_2(f):
            return f.name.startsWith(pre)
        items = fns.filter(keep_f_2).slice(0, 9)
        if items.length and not (items.length == 1 and items[0].name == pre and text[caret] == "("):
            def find_x_2(x):
                return x.name == acState.items[acState.idx].name
            keep = acState.inp == inp and acState.items.length and acState.items[acState.idx] and items.find(find_x_2)
            acState = {"items": items, "idx": items.indexOf(keep) if keep else 0, "inp": inp, "start": caret - m[2].length, "end": caret}
            def map_f_3(f, i):
                return ("<button class=\"ac-item" + String(" on" if i == acState.idx else "") + "\" data-i=\"" + String(i) + "\"><b>" + String(f.name) + "</b><span>" + String(escapeHtml(f.desc)) + "</span></button>")
            list.innerHTML = items.map(map_f_3).join("") + "<div class=\"ac-foot\">Tab to insert!</div>"
            list.hidden = False
            list.style.left = Math.min(window.innerWidth - 330, box.left) + "px"
            list.style.top = box.bottom + 2 + "px"
            tip.hidden = True
            return
    list.hidden = True
    acState.items = []
    call = enclosingCall(text, caret)
    if call:
        def find_x_3(x):
            return x.name == call.name
        f = fns.find(find_x_3)
        if f:
            sig = f.sig
            open = sig.indexOf("(")
            args = sig.slice(open + 1, sig.lastIndexOf(")")).split(regex(r",\s*", ""))
            repeat = args[args.length - 1] == "..."
            idx = call.arg
            if repeat and idx >= args.length - 1:
                idx = args.length - 2
            def map_a(a, i):
                return f"<u>{escapeHtml(a)}</u>" if i == idx else escapeHtml(a)
            tip.innerHTML = ("<b>" + String(f.name) + "</b>(" + String(args.map(map_a).join(", ")) + ")")
            tip.hidden = False
            tip.style.left = Math.min(window.innerWidth - 320, box.left) + "px"
            tip.style.top = box.bottom + 2 + "px"
            return
    tip.hidden = True
def acceptAutocomplete(i):
    f = acState.items[acState.idx if i == undefined else i]
    if not f:
        return
    inp = acState.inp
    v = inp.value
    insert = f.name + "("
    after = v.slice(acState.end)
    skipParen = after[0] == "("
    inp.value = v.slice(0, acState.start) + insert + (after.slice(1) if skipParen else after)
    pos = acState.start + insert.length
    inp.setSelectionRange(pos, pos)
    inp.focus()
    edInput(inp.id == "formula-input")
def autocompleteKey(e):
    list = document.getElementById("ac-list")
    if list.hidden or not acState.items.length:
        return False
    if e.key == "ArrowDown" or e.key == "ArrowUp":
        e.preventDefault()
        acState.idx = (acState.idx + (1 if e.key == "ArrowDown" else -1) + acState.items.length) % acState.items.length
        def each_b_8(b, i):
            return b.classList.toggle("on", i == acState.idx)
        list.querySelectorAll(".ac-item").forEach(each_b_8)
        return True
    if e.key == "Tab":
        e.preventDefault()
        acceptAutocomplete()
        return True
    if e.key == "Escape":
        e.preventDefault()
        hideAutocomplete()
        return True
    return False
def insertFunctionName(name):
    if not isEditing():
        startEdit({"initial": "=" + name + "("})
        return
    inp = activeInput()
    a = inp.selectionStart
    v = inp.value
    pre = name + "("
    if not v.length:
        pre = "=" + pre
    elif v[0] != "=":
        inp.value = "=" + name + "("
        inp.setSelectionRange(inp.value.length, inp.value.length)
        edInput(inp.id == "formula-input")
        return
    inp.value = v.slice(0, a) + pre + v.slice(inp.selectionEnd)
    inp.setSelectionRange(a + pre.length, a + pre.length)
    inp.focus()
    edInput(inp.id == "formula-input")
async def insertFunctionDialog():
    fns = FormulaEngine.functionList()
    def map_f_4(f):
        return f.cat
    cats = ["All", *Set(fns.map(map_f_4))]
    def find_f_3(f):
        return f.name == "SUM"
    chosen = fns.find(find_f_3)
    def map_c_3(c):
        return f"<option>{c}</option>"
    def on_open_2(d, done):
        q = d.querySelector("#if-q")
        cat = d.querySelector("#if-cat")
        list = d.querySelector("#if-list")
        desc = d.querySelector("#if-desc")
        def show():
            desc.innerHTML = f"<code>{escapeHtml(chosen.sig)}</code><p>{escapeHtml(chosen.desc)}</p>" if chosen else ""
        def draw():
            t = q.value.trim().toLowerCase()
            def keep_f_3(f):
                return (cat.value == "All" or f.cat == cat.value) and (not t or f.name.toLowerCase().includes(t) or f.desc.toLowerCase().includes(t))
            items = fns.filter(keep_f_3)
            def map_f_5(f):
                return ("<button class=\"if-item" + String(" on" if chosen and f.name == chosen.name else "") + "\" data-n=\"" + String(f.name) + "\"><b>" + String(f.name) + "</b><span>" + String(f.cat) + "</span></button>")
            list.innerHTML = items.map(map_f_5).join("") or "<p class=\"dlg-hint\">Nothing matches!</p>"
            if items.length and (not chosen or not items.includes(chosen)):
                chosen = items[0]
                list.firstChild.classList.add("on")
            show()
        def on_click_9(e):
            b = e.target.closest(".if-item")
            if not b:
                return
            def find_f_4(f):
                return f.name == b.dataset.n
            chosen = fns.find(find_f_4)
            def each_x_4(x):
                return x.classList.toggle("on", x == b)
            list.querySelectorAll(".if-item").forEach(each_x_4)
            show()
        list.addEventListener("click", on_click_9)
        def on_dblclick_2(e):
            if e.target.closest(".if-item"):
                done("ok")
        list.addEventListener("dblclick", on_dblclick_2)
        q.addEventListener("input", draw)
        cat.addEventListener("change", draw)
        draw()
    r = await openDialog({"title": "Insert Function", "width": 520, "body": ("<div class=\"if-top\"><input class=\"dlg-input\" id=\"if-q\" placeholder=\"Search for a function (like average, lookup, date)…\" spellcheck=\"false\"><select id=\"if-cat\">" + String(cats.map(map_c_3).join("")) + "</select></div>\n            <div class=\"if-list\" id=\"if-list\"></div><div class=\"if-desc\" id=\"if-desc\"></div>"), "buttons": [{"label": "Insert", "value": "ok", "primary": True}, {"label": "Cancel", "value": None}], "onOpen": on_open_2})
    if r.value == "ok" and chosen:
        insertFunctionName(chosen.name)
# ==========================================
# AUTOSUM
# ==========================================
def autoSum(fn):
    global pointRef
    if not needSingleRange():
        return
    s = sh()
    R = rng()
    def isNum(r, c):
        return typeof(valueAt(r, c)) == "number" and not (typeof(s.data[idOf(r, c)]) == "string" and regex(r"^=(SUM|AVERAGE|COUNT|MAX|MIN)\(", "i").test(s.data[idOf(r, c)]))
    if rangeSize(R) > 1:
        # Totals under each column of a block, right away!
        row = R.r1 + 1
        if row > s.rows:
            toast("There is no room below the selection!")
            return
        def change_fn_27():
            cfor let c = R.c0; c <= R.c1; c += 1:
                setRaw(s, row, c, f"={fn}({idOf(R.r0, c)}:{idOf(R.r1, c)})")
        change(change_fn_27)
        cfor let c = R.c0; c <= R.c1; c += 1:
            animCell(row, c, "in", (c - R.c0) * 40)
        return
    js(r"""const { r, c } = sel.act;""")
    declare r, c
    src = None
    r0 = r - 1
    while r0 >= 1 and not isNum(r0, c) and not hasData(r0, c) and r0 > r - 2:
        r0 -= 1
    if r0 >= 1 and isNum(r0, c):
        top = r0
        while top - 1 >= 1 and isNum(top - 1, c):
            top -= 1
        src = {"r0": top, "r1": r0, "c0": c, "c1": c}
    elif c > 0 and isNum(r, c - 1):
        left = c - 1
        while left - 1 >= 0 and isNum(r, left - 1):
            left -= 1
        src = {"r0": r, "r1": r, "c0": left, "c1": c - 1}
    txt = rangeText(src) if src else ""
    startEdit({"initial": f"={fn}({txt})"})
    if src:
        inp = activeInput()
        s0 = fn.length + 2
        inp.setSelectionRange(s0, s0 + txt.length)
        pointRef = {"s": s0, "e": s0 + txt.length, "R": src, "si": book.active, "anchor": {"r": src.r0, "c": src.c0}, "focus": {"r": src.r1, "c": src.c1}}
        inp.setSelectionRange(s0 + txt.length, s0 + txt.length)
        setMode("point")
        drawRefBoxes()
# ==========================================
# TRACE PRECEDENTS
# ==========================================
def tracePrecedents():
    raw = sh().data[idOf(sel.act.r, sel.act.c)]
    layer = document.getElementById("trace-boxes")
    layer.innerHTML = ""
    if not raw or raw[0] != "=":
        toast("Pick a cell with a formula first!")
        return
    def keep_x(x):
        return not x.ref.sheet or x.ref.sheet.toLowerCase() == sh().name.toLowerCase()
    refs = formulaRefs(raw).filter(keep_x)
    if not refs.length:
        toast("That formula doesn't use any cells on this sheet!")
        return
    to = cellRect(sel.act.r, sel.act.c)
    svg = f"<svg class=\"trace-svg\" width=\"{layout.colX[sh().cols]}\" height=\"{layout.rowY[sh().rows + 1]}\">"
    def each_x_5(x, i):
        R = {"r0": x.ref.r0, "r1": Math.min(sh().rows, x.ref.r1), "c0": x.ref.c0, "c1": Math.min(sh().cols - 1, x.ref.c1)}
        rr = rangeRect(R)
        el = document.createElement("div")
        el.className = "trace-box"
        el.style.setProperty("--rc", x.color)
        el.style.animationDelay = i * 90 + "ms"
        placeBox(el, rr)
        layer.appendChild(el)
        fx = rr.x + Math.min(rr.w, 40) / 2
        fy = rr.y + Math.min(rr.h, 24) / 2
        tx = to.x + 8
        ty = to.y + to.h / 2
        svg += f"<path d=\"M{fx} {fy} C {(fx + tx) / 2} {fy}, {(fx + tx) / 2} {ty}, {tx} {ty}\" stroke=\"{x.color}\" style=\"animation-delay:{i * 90}ms\" pathLength=\"1\"/><circle cx=\"{fx}\" cy=\"{fy}\" r=\"3\" fill=\"{x.color}\"/>"
    refs.forEach(each_x_5)
    svg += f"<path d=\"M{to.x + 8} {to.y + to.h / 2} l-7 -4 v8z\" fill=\"#444\"/></svg>"
    layer.insertAdjacentHTML("beforeend", svg)
    clearTimeout(tracePrecedents.t)
    def later_9():
        layer.innerHTML = ""
    tracePrecedents.t = setTimeout(later_9, 6000)
# ==========================================
# FIND & REPLACE
# ==========================================
findState = {"open": False, "replace": False}
def closeFind():
    p = document.getElementById("find-panel")
    if not p or p.hidden:
        return
    p.classList.add("closing")
    def later_10():
        p.hidden = True
        p.classList.remove("closing")
    setTimeout(later_10, 150)
    findState.open = False
def openFind(replace):
    if isEditing():
        commitEdit(0, 0)
    p = document.getElementById("find-panel")
    findState = {"open": True, "replace": replace}
    p.hidden = False
    p.innerHTML = ("<div class=\"fp-head\"><div class=\"fp-tabs\"><button data-ft=\"find\" class=\"" + String("" if replace else "on") + "\">Find</button><button data-ft=\"replace\" class=\"" + String("on" if replace else "") + "\">Replace</button></div><button class=\"fp-x\" title=\"Close\">" + String(ico("x")) + "</button></div>\n        <label class=\"fp-row\"><span>Find what</span><input id=\"fp-find\" spellcheck=\"false\"></label>\n        <label class=\"fp-row\" " + String("" if replace else "hidden") + " id=\"fp-rep-row\"><span>Replace with</span><input id=\"fp-rep\" spellcheck=\"false\"></label>\n        <div class=\"fp-opts\">\n            <label><input type=\"checkbox\" id=\"fp-case\"> Match case</label>\n            <label><input type=\"checkbox\" id=\"fp-whole\"> Entire cell</label>\n            <label><input type=\"checkbox\" id=\"fp-book\"> Whole workbook</label>\n            <label><input type=\"checkbox\" id=\"fp-formulas\"> Look in formulas</label>\n        </div>\n        <div class=\"fp-btns\">\n            <button id=\"fp-all\">Find All</button>\n            <button id=\"fp-next\" class=\"primary\">Find Next</button>\n            <span class=\"fp-rep-btns\" " + String("" if replace else "hidden") + "><button id=\"fp-one\">Replace</button><button id=\"fp-rall\">Replace All</button></span>\n        </div>\n        <div id=\"fp-results\"></div>")
    restartAnim(p, "pop")
    q = p.querySelector("#fp-find")
    cur = displayText(sel.act.r, sel.act.c)
    if findState.lastQuery:
        q.value = findState.lastQuery
    elif cur and cur.length < 40:
        q.value = ""
    q.focus()
    q.select()
    p.querySelector(".fp-x").addEventListener("click", closeFind)
    def each_b_9(b):
        def on_click_10():
            rep = b.dataset.ft == "replace"
            def each_x_6(x):
                return x.classList.toggle("on", x == b)
            p.querySelectorAll("[data-ft]").forEach(each_x_6)
            p.querySelector("#fp-rep-row").hidden = not rep
            p.querySelector(".fp-rep-btns").hidden = not rep
        return b.addEventListener("click", on_click_10)
    p.querySelectorAll("[data-ft]").forEach(each_b_9)
    def on_click_11():
        return findNext()
    p.querySelector("#fp-next").addEventListener("click", on_click_11)
    p.querySelector("#fp-all").addEventListener("click", findAll)
    p.querySelector("#fp-one").addEventListener("click", replaceOne)
    p.querySelector("#fp-rall").addEventListener("click", replaceAll)
    def on_keydown_7(e):
        e.stopPropagation()
        if e.key == "Enter":
            e.preventDefault()
            findNext(-1 if e.shiftKey else 1)
        if e.key == "Escape":
            closeFind()
            focusGrid()
    p.addEventListener("keydown", on_keydown_7)
def findOpts():
    p = document.getElementById("find-panel")
    q = p.querySelector("#fp-find").value
    findState.lastQuery = q
    return {"q": q, "rep": p.querySelector("#fp-rep").value, "matchCase": p.querySelector("#fp-case").checked, "whole": p.querySelector("#fp-whole").checked, "book": p.querySelector("#fp-book").checked, "formulas": p.querySelector("#fp-formulas").checked}
def cellMatches(si, r, c, o):
    s = book.sheets[si]
    raw = s.data[idOf(r, c)]
    if raw == undefined or raw == "":
        return False
    text = String(raw) if o.formulas else (displayText(r, c) if si == book.active else formatValue((calc.values[si] or {})[idOf(r, c)], s.styles[idOf(r, c)]))
    q = o.q
    if not o.matchCase:
        text = text.toLowerCase()
        q = q.toLowerCase()
    return text == q if o.whole else text.includes(q)
def allMatches(o):
    out = []
    def map_s_3(s, i):
        return i
    sheets = book.sheets.map(map_s_3) if o.book else [book.active]
    for si in sheets:
        s = book.sheets[si]
        def compare_a_2(a, b):
            return a.r - b.r or a.c - b.c
        keys = Object.keys(s.data).map(rcOf).sort(compare_a_2)
        for p in keys:
            if cellMatches(si, p.r, p.c, o):
                out.push({"si": si, "r": p.r, "c": p.c})
    return out
def findNext(dir):
    dir = dir or 1
    o = findOpts()
    if not o.q:
        return
    hits = allMatches(o)
    res = document.getElementById("fp-results")
    if not hits.length:
        res.innerHTML = "<p class=\"fp-none\">We couldn't find what you were looking for!</p>"
        restartAnim(res, "shake")
        return
    cur = {"si": book.active, "r": sel.act.r, "c": sel.act.c}
    def key(h):
        return h.si * 1e9 + h.r * 1e4 + h.c
    ck = key(cur)
    def find_h(h):
        return key(h) > ck
    def find_h_2(h):
        return key(h) < ck
    hit = hits.find(find_h) or hits[0] if dir > 0 else [*hits].reverse().find(find_h_2) or hits[hits.length - 1]
    if hit.si != book.active:
        switchSheet(hit.si)
    selectCell(hit.r, hit.c)
    res.innerHTML = ("<p class=\"fp-count\">" + String(hits.indexOf(hit) + 1) + " of " + String(hits.length) + " match" + String("" if hits.length == 1 else "es") + "!</p>")
def findAll():
    o = findOpts()
    if not o.q:
        return
    hits = allMatches(o)
    res = document.getElementById("fp-results")
    if not hits.length:
        res.innerHTML = "<p class=\"fp-none\">We couldn't find what you were looking for!</p>"
        return
    def map_h(h, i):
        return f"<button data-h=\"{i}\"><span>{escapeHtml(book.sheets[h.si].name)}</span><b>{idOf(h.r, h.c)}</b><em>{escapeHtml(String(book.sheets[h.si].data[idOf(h.r, h.c)]).slice(0, 60))}</em></button>"
    res.innerHTML = ("<p class=\"fp-count\">" + String(hits.length) + " cell" + String("" if hits.length == 1 else "s") + " found!</p><div class=\"fp-list\">" + String(hits.slice(0, 300).map(map_h).join("")) + "</div>")
    def each_b_10(b):
        def on_click_12():
            h = hits[+b.dataset.h]
            if h.si != book.active:
                switchSheet(h.si)
            selectCell(h.r, h.c)
        return b.addEventListener("click", on_click_12)
    res.querySelectorAll("[data-h]").forEach(each_b_10)
def replaceIn(raw, o):
    if o.whole:
        return o.rep
    re = RegExp(escapeRegExp(o.q), "g" if o.matchCase else "gi")
    def replace_2():
        return o.rep
    return String(raw).replace(re, replace_2)
def replaceOne():
    o = findOpts()
    if not o.q:
        return
    s = sh()
    o2 = Object.assign({}, o, {"formulas": True})
    if cellMatches(book.active, sel.act.r, sel.act.c, o2):
        id = idOf(sel.act.r, sel.act.c)
        def change_fn_28():
            s.data[id] = replaceIn(s.data[id], o2)
        change(change_fn_28)
        animCell(sel.act.r, sel.act.c, "pop")
    findNext(1)
def replaceAll():
    o = Object.assign(findOpts(), {"formulas": True})
    if not o.q:
        return
    hits = allMatches(o)
    if not hits.length:
        document.getElementById("fp-results").innerHTML = "<p class=\"fp-none\">Nothing to replace!</p>"
        return
    def change_fn_29():
        for h in hits:
            s = book.sheets[h.si]
            id = idOf(h.r, h.c)
            s.data[id] = replaceIn(s.data[id], o)
    change(change_fn_29)
    def keep_h(h):
        return h.si == book.active
    def each_h(h, i):
        return animCell(h.r, h.c, "pop", i * 15)
    hits.filter(keep_h).slice(0, 300).forEach(each_h)
    document.getElementById("fp-results").innerHTML = ("<p class=\"fp-count\">All done! We made " + String(hits.length) + " replacement" + String("" if hits.length == 1 else "s") + "!</p>")
# ==========================================
# CONTEXT MENUS
# ==========================================
def cellContextMenu(e):
    global tabStartCol
    tabStartCol = None
    s = sh()
    id = idOf(sel.act.r, sel.act.c)
    hasNote = not not s.notes[id]
    R = rng()
    fullRows = R.c0 == 0 and R.c1 == lastCol()
    fullCols = R.r0 == 1 and R.r1 == lastRow()
    def run_61():
        return doCopy(True)
    def run_62():
        return doCopy(False)
    def run_63():
        return pasteFromButton("all")
    def sub_3():
        return MENUS.paste().slice(1)
    items = [{"label": "Cut", "icon": "cut", "kbd": "⌘X", "run": run_61}, {"label": "Copy", "icon": "copy", "kbd": "⌘C", "run": run_62}, {"label": "Paste", "icon": "paste", "kbd": "⌘V", "run": run_63}, {"label": "Paste Special", "icon": "paste", "sub": sub_3}, {"sep": True}]
    if fullCols and not fullRows:
        def run_64():
            return ImbuerXL.insertCols("left")
        def run_65():
            return ImbuerXL.insertCols("right")
        def run_66():
            def change_fn_30():
                cfor let c = R.c0; c <= R.c1; c += 1:
                    autoFit("col", c, True)
            return change(change_fn_30, {"rebuild": True})
        def run_67():
            return hideCols(True)
        def run_68():
            return hideCols(False)
        items.push({"label": "Insert Columns", "icon": "insertRow", "run": insertColsAtSel}, {"label": "Insert Several Columns Left…", "icon": "insertRow", "run": run_64}, {"label": "Insert Several Columns Right…", "icon": "insertRow", "run": run_65}, {"label": "Delete Columns", "icon": "deleteRow", "run": deleteColsAtSel}, {"label": "Clear Contents", "icon": "eraser", "run": deleteSelection}, {"sep": True}, {"label": "Column Width…", "icon": "colW", "run": colWidthDialog}, {"label": "AutoFit Width", "icon": "colW", "run": run_66}, {"label": "Hide", "icon": "eyeOff", "run": run_67}, {"label": "Unhide", "icon": "eye", "run": run_68})
    elif fullRows:
        def run_69():
            return ImbuerXL.insertRows("above")
        def run_70():
            return ImbuerXL.insertRows("below")
        def run_71():
            def change_fn_31():
                cfor let r = R.r0; r <= R.r1; r += 1:
                    autoFit("row", r, True)
            return change(change_fn_31, {"rebuild": True})
        def run_72():
            return hideRows(True)
        def run_73():
            return hideRows(False)
        items.push({"label": "Insert Rows", "icon": "insertRow", "run": insertRowsAtSel}, {"label": "Insert Several Rows Above…", "icon": "insertRow", "run": run_69}, {"label": "Insert Several Rows Below…", "icon": "insertRow", "run": run_70}, {"label": "Delete Rows", "icon": "deleteRow", "run": deleteRowsAtSel}, {"label": "Clear Contents", "icon": "eraser", "run": deleteSelection}, {"sep": True}, {"label": "Row Height…", "icon": "rowH", "run": rowHeightDialog}, {"label": "AutoFit Height", "icon": "rowH", "run": run_71}, {"label": "Hide", "icon": "eyeOff", "run": run_72}, {"label": "Unhide", "icon": "eye", "run": run_73})
    else:
        def sub_4():
            def run_74():
                return ImbuerXL.insertRows("above")
            def run_75():
                return ImbuerXL.insertRows("below")
            def run_76():
                return ImbuerXL.insertCols("left")
            def run_77():
                return ImbuerXL.insertCols("right")
            return [{"label": "Rows Above", "icon": "insertRow", "run": insertRowsAtSel}, {"label": "Columns Left", "icon": "insertRow", "run": insertColsAtSel}, {"label": "Several Rows Above…", "icon": "insertRow", "run": run_74}, {"label": "Several Rows Below…", "icon": "insertRow", "run": run_75}, {"label": "Several Columns Left…", "icon": "insertRow", "run": run_76}, {"label": "Several Columns Right…", "icon": "insertRow", "run": run_77}]
        def sub_5():
            return [{"label": "Rows", "icon": "deleteRow", "run": deleteRowsAtSel}, {"label": "Columns", "icon": "deleteRow", "run": deleteColsAtSel}]
        def run_78():
            return ImbuerXL.pullTo()
        def sub_6():
            def run_79():
                return ImbuerXL.drDialog()
            def run_80():
                return ImbuerXL.form()
            return [{"label": "Set Up Data Range…", "icon": "table", "run": run_79}, {"label": "Form View…", "icon": "table", "run": run_80}]
        def run_81():
            return ImbuerXL.queryWindow()
        def run_82():
            return ImbuerXL.listsDialog()
        def run_83():
            return ImbuerXL.reactDialog()
        def sub_7():
            def run_84():
                return runCmd("sortAsc")
            def run_85():
                return runCmd("sortDesc")
            def run_86():
                return runCmd("customSort")
            return [{"label": "Sort A to Z", "icon": "sortAsc", "run": run_84}, {"label": "Sort Z to A", "icon": "sortDesc", "run": run_85}, {"label": "Custom Sort…", "icon": "sortFilter", "run": run_86}]
        def run_87():
            return runCmd("filterByValue")
        def run_88():
            return editNote(sel.act.r, sel.act.c)
        def run_89():
            return editNote(sel.act.r, sel.act.c)
        def run_90():
            def change_fn_32():
                del s.notes[id]
            return change(change_fn_32)
        def run_91():
            return showKeydownBarForCells(None)
        def sub_8():
            def run_92():
                return runCmd("chartColumn")
            def run_93():
                return runCmd("chartLine")
            def run_94():
                return runCmd("chartPie")
            def run_95():
                return runCmd("chartBar")
            return [{"label": "Column", "icon": "chartColumn", "run": run_92}, {"label": "Line", "icon": "chartLine", "run": run_93}, {"label": "Pie", "icon": "chartPie", "run": run_94}, {"label": "Bar", "icon": "chartBar", "run": run_95}]
        items.push({"label": "Insert", "icon": "insertRow", "sub": sub_4}, {"label": "Delete", "icon": "deleteRow", "sub": sub_5}, {"label": "Clear Contents", "icon": "eraser", "kbd": "Del", "run": deleteSelection}, {"label": "Pull to…", "icon": "fillDown", "run": run_78}, {"label": "Data Range", "icon": "table", "sub": sub_6}, {"label": "Query Window (SQL)…", "icon": "table", "run": run_81}, {"label": "Dropdown Lists…", "icon": "validation", "run": run_82}, {"label": "React to Click…", "icon": "link", "run": run_83}, {"sep": True}, {"label": "Sort", "icon": "sortFilter", "sub": sub_7}, {"label": "Filter by This Value", "icon": "funnel", "run": run_87}, {"sep": True}, {"label": "Edit Note", "icon": "note", "run": run_88} if hasNote else {"label": "New Note", "icon": "note", "run": run_89}, {"label": "Delete Note", "icon": "trash", "run": run_90} if hasNote else None, {"sep": True}, {"label": "Format Cells…", "icon": "format", "kbd": "⌘1", "run": formatCellsDialog}, {"label": "Keydown Styles…", "icon": "sparkle", "run": run_91}, {"label": "Insert Chart", "icon": "chartColumn", "sub": sub_8})
    openMenu(None, items, {"point": {"x": e.clientX, "y": e.clientY}})
# ==========================================
# SHORTCUTS
# ==========================================
def handleShortcut(e):
    mod = modKey(e)
    k = e.key.toLowerCase()
    if e.key == "Escape" and painterApply.pending:
        endPainter()
        return True
    if typeof(selectedChart) != "undefined" and selectedChart and (e.key == "Delete" or e.key == "Backspace"):
        deleteChart(selectedChart)
        return True
    if e.key == "Enter" and not mod and not e.shiftKey and clip and not document.getElementById("copy-ants").hidden:
        pasteClip("all")
        clearClip()
        return True
    if mod and not e.altKey:
        if k == "z" and not e.shiftKey:
            undo()
            return True
        if k == "z" and e.shiftKey or k == "y":
            redo()
            return True
        if k == "b":
            runCmd("bold")
            return True
        if k == "i":
            runCmd("italic")
            return True
        if k == "u":
            runCmd("underline")
            return True
        if k == "5" or k == "x" and e.shiftKey:
            runCmd("strike")
            return True
        if k == "d":
            fillDir("down")
            return True
        if k == "r":
            fillDir("right")
            return True
        if e.key == ";" or e.code == "Semicolon":
            insertNowValue("time" if e.shiftKey else "date")
            return True
        if k == "f":
            openFind(False)
            return True
        if k == "h" and not isMac():
            openFind(True)
            return True
        if k == "g":
            goToDialog()
            return True
        if k == "a":
            selectAllSmart()
            return True
        if e.code == "Backquote":
            togglePref("showFormulas")
            return True
        if k == "s":
            runCmd("save")
            return True
        if k == "k":
            document.getElementById("cmd-search").focus()
            return True
        if k == "1":
            formatCellsDialog()
            return True
        if k == "l" and e.shiftKey:
            runCmd("filter")
            return True
        if e.key == "%" or e.shiftKey and e.code == "Digit5":
            runCmd("fmtPercent")
            return True
        if e.key == "$" or e.shiftKey and e.code == "Digit4":
            runCmd("fmtCurrency")
            return True
        if e.key == "PageDown":
            runCmd("nextSheet")
            return True
        if e.key == "PageUp":
            runCmd("prevSheet")
            return True
    if e.ctrlKey and isMac() and (e.key == "PageDown" or e.key == "PageUp"):
        runCmd("nextSheet" if e.key == "PageDown" else "prevSheet")
        return True
    if e.ctrlKey and k == "h":
        openFind(True)
        return True
    if e.altKey and e.code == "Equal":
        autoSum("SUM")
        return True
    if e.key == "F5":
        goToDialog()
        return True
    if e.key == "F9":
        runCmd("calcNow")
        return True
    if e.key == "F11" and e.shiftKey:
        addSheet()
        return True
    if e.key == "F3" and e.shiftKey:
        insertFunctionDialog()
        return True
    return False
# ==========================================
# COMMAND SEARCH (title bar)
# ==========================================
def wireCommandSearch():
    inp = document.getElementById("cmd-search")
    res = document.getElementById("cmd-results")
    items = []
    idx = 0
    def draw():
        q = inp.value.trim().toLowerCase()
        if not q:
            res.hidden = True
            return
        def keep_k(k):
            return CMD[k].label and CMD[k].label.toLowerCase().includes(q)
        def map_k_3(k):
            def run_96():
                return runCmd(k)
            return {"label": CMD[k].label, "icon": CMD[k].icon, "run": run_96}
        cmds = Object.keys(CMD).filter(keep_k).map(map_k_3)
        def keep_f_4(f):
            return f.name.toLowerCase().startsWith(q)
        def map_f_6(f):
            def run_97():
                return insertFunctionName(f.name)
            return {"label": "Insert " + f.name + "()", "sub": f.desc, "icon": "calc", "run": run_97}
        fns = FormulaEngine.functionList().filter(keep_f_4).slice(0, 4).map(map_f_6)
        def map_s_4(s, i):
            return {"s": s, "i": i}
        def keep_x_2(x):
            return x.s.name.toLowerCase().includes(q)
        def map_x_2(x):
            def run_98():
                return switchSheet(x.i)
            return {"label": "Go to sheet " + x.s.name, "icon": "table", "run": run_98}
        sheets = book.sheets.map(map_s_4).filter(keep_x_2).map(map_x_2)
        def run_99():
            return goToRef(q)
        ref = [{"label": "Go to " + q.toUpperCase(), "icon": "goto", "run": run_99}] if regex(r"^('?[^!]+'?!)?\$?[a-z]{1,3}\$?\d+(:\$?[a-z]{1,3}\$?\d+)?$", "i").test(q) else []
        items = ref.concat(cmds.slice(0, 8), sheets.slice(0, 3), fns)
        idx = 0
        def map_it(it, i):
            return ("<button class=\"m-item" + String(" kb" if i == 0 else "") + "\" data-i=\"" + String(i) + "\"><span class=\"m-ico\">" + String(ico(it.icon) if it.icon and ICONS[it.icon] else "") + "</span><span class=\"m-label\">" + String(escapeHtml(it.label)) + String(f"<small>{escapeHtml(it.sub)}</small>" if it.sub else "") + "</span></button>")
        res.innerHTML = items.map(map_it).join("") if items.length else "<div class=\"m-head\">No matching tools!</div>"
        res.hidden = False
    def go(i):
        it = items[i]
        if not it:
            return
        inp.value = ""
        res.hidden = True
        inp.blur()
        it.run()
    inp.addEventListener("input", draw)
    def on_focus_4():
        if isEditing():
            commitEdit(0, 0)
        draw()
    inp.addEventListener("focus", on_focus_4)
    def on_blur_3():
        def later_11():
            res.hidden = True
        return setTimeout(later_11, 150)
    inp.addEventListener("blur", on_blur_3)
    def on_keydown_8(e):
        if e.key == "ArrowDown" or e.key == "ArrowUp":
            e.preventDefault()
            idx = (idx + (1 if e.key == "ArrowDown" else -1) + items.length) % Math.max(1, items.length)
            def each_b_11(b, i):
                return b.classList.toggle("kb", i == idx)
            res.querySelectorAll(".m-item").forEach(each_b_11)
        if e.key == "Enter":
            e.preventDefault()
            go(idx)
        if e.key == "Escape":
            inp.value = ""
            res.hidden = True
            inp.blur()
            focusGrid()
    inp.addEventListener("keydown", on_keydown_8)
    def on_mousedown_9(e):
        return e.preventDefault()
    res.addEventListener("mousedown", on_mousedown_9)
    def on_click_13(e):
        b = e.target.closest("[data-i]")
        if b:
            go(+b.dataset.i)
    res.addEventListener("click", on_click_13)
# ==========================================
# BUILD UI
# ==========================================
def buildUi():
    global persistSheets
    def each_el(el):
        el.outerHTML = ico(el.dataset.ico)
    document.querySelectorAll("[data-ico]").forEach(each_el)
    # Ribbon tabs with a sliding ink bar!
    tabs = document.getElementById("ribbon-tabs")
    ink = document.getElementById("tab-ink")
    def moveInk():
        on = tabs.querySelector(".rtab.on")
        if not on:
            return
        ink.style.left = on.offsetLeft + "px"
        ink.style.width = on.offsetWidth + "px"
    def on_click_14(e):
        const t = e.target.closest(".rtab")
        if not t:
            return
        playAeroClickSound(560, 0.05)
        if t.dataset.tab == "file":
            openBackstage("home")
            return
        if document.body.classList.contains("ribbon-min"):
            document.body.classList.remove("ribbon-min")
        def each_x_7(x):
            return x.classList.toggle("on", x == t)
        tabs.querySelectorAll(".rtab").forEach(each_x_7)
        def each_p(p):
            on = p.dataset.panel == t.dataset.tab
            p.classList.toggle("on", on)
            if on:
                restartAnim(p, "panel-in")
        document.querySelectorAll(".rpanel").forEach(each_p)
        moveInk()
        try:
            localStorage.setItem("imbuer-tab", t.dataset.tab)
        except Exception as err:
            pass
    tabs.addEventListener("click", on_click_14)
    try:
        saved = localStorage.getItem("imbuer-tab")
        if saved and saved != "file":
            t = tabs.querySelector(f"[data-tab=\"{saved}\"]")
            if t:
                def each_x_8(x):
                    return x.classList.toggle("on", x == t)
                tabs.querySelectorAll(".rtab").forEach(each_x_8)
                def each_p_2(p):
                    return p.classList.toggle("on", p.dataset.panel == saved)
                document.querySelectorAll(".rpanel").forEach(each_p_2)
    except Exception as err:
        pass
    requestAnimationFrame(moveInk)
    def on_resize():
        moveInk()
        moveSheetInk()
    window.addEventListener("resize", on_resize)
    # Buttons → commands, arrows → menus!
    def on_mousedown_10(e):
        b = e.target.closest("[data-cmd], [data-menu]")
        if b and not b.closest(".dlg") and not b.matches("input"):
            e.preventDefault()
    document.addEventListener("mousedown", on_mousedown_10)
    def on_click_15(e):
        m = e.target.closest("[data-menu]")
        if m and not m.closest(".menu"):
            id = m.dataset.menu
            if menuStack.length and menuStack[0].anchor == m:
                closeMenus(0)
                return
            if isEditing() and not ["fonts", "sizes"].includes(id):
                commitEdit(0, 0)
            playAeroClickSound(540, 0.05)
            def_ = MENUS[id]
            if not def_:
                return
            items = def_(m)
            if Array.isArray(items):
                openMenu(m, items, {"cls": "menu-" + id})
            return
        c = e.target.closest("[data-cmd]")
        if c and not c.closest(".menu") and not c.disabled:
            runCmd(c.dataset.cmd, c, e)
    document.addEventListener("click", on_click_15)
    def each_cb_2(cb):
        def on_change_3():
            return togglePref(cb.dataset.pref)
        return cb.addEventListener("change", on_change_3)
    document.querySelectorAll("[data-pref]").forEach(each_cb_2)
    syncPrefChecks()
    wireCombos()
    updateColorBars()
    wireSheetTabs()
    wireKeydownBar()
    wireCommandSearch()
    if typeof(wireFeatures) == "function":
        wireFeatures()
    ac = document.getElementById("ac-list")
    def on_mousedown_11(e):
        e.preventDefault()
        b = e.target.closest(".ac-item")
        if b:
            acceptAutocomplete(+b.dataset.i)
    ac.addEventListener("mousedown", on_mousedown_11)
    # Right-click menus on cells and headers!
    def on_contextmenu_2(e):
        if e.target.closest(".chart-obj"):
            return
        e.preventDefault()
        if isEditing():
            return
        cellContextMenu(e)
    document.getElementById("grid-inner").addEventListener("contextmenu", on_contextmenu_2)
    # Zoom: slider, and Ctrl/⌘ + wheel over the grid!
    zs = document.getElementById("zoom-slider")
    zs.value = Math.round(zf() * 100)
    document.getElementById("zoom-label").textContent = Math.round(zf() * 100) + "%"
    def on_input_2():
        return setZoom(+zs.value / 100)
    zs.addEventListener("input", on_input_2)
    def on_wheel(e):
        if not e.ctrlKey and not e.metaKey:
            return
        e.preventDefault()
        setZoom(Math.round(zf() * (1.08 if e.deltaY < 0 else 1 / 1.08) * 100) / 100)
    scroller().addEventListener("wheel", on_wheel, {"passive": False})
    # Saved-state chip in the title bar!
    origPersist = persistSheets
    def persist_sheets():
        s = document.getElementById("save-state")
        if s:
            s.textContent = "Saving…"
        origPersist()
        clearTimeout(persistSheets.t2)
        persistSheets.t2 = setTimeout(flashSaved, 400)
    persistSheets = persist_sheets
    wireBackstage()
# ==========================================
# BACKSTAGE (File tab)
# ==========================================
def openBackstage(page):
    if isEditing():
        commitEdit(0, 0)
    bs = document.getElementById("backstage")
    bs.hidden = False
    restartAnim(bs, "bs-in")
    showBackstagePage(page or "home")
def closeBackstage():
    bs = document.getElementById("backstage")
    bs.classList.add("bs-out")
    def later_12():
        bs.hidden = True
        bs.classList.remove("bs-out")
        focusGrid()
    setTimeout(later_12, 200)
def showBackstagePage(page):
    def each_b_12(b):
        return b.classList.toggle("on", b.dataset.bs == page)
    document.querySelectorAll(".bs-nav [data-bs]").forEach(each_b_12)
    body = document.getElementById("bs-body")
    # Documents: every workbook saved in this browser (open, new, copy, rename, delete)
    if page == "docs" and window.RadiiDocs:
        def set_title_fn():
            return book and book.name or ""
        window.RadiiDocs.setTitle(set_title_fn)
        body.innerHTML = ""
        window.RadiiDocs.mount(body)
        return
    tpl = TEMPLATES if typeof(TEMPLATES) != "undefined" else []
    def map_t(t, i):
        return ("<button class=\"tpl\" data-tpl=\"" + String(i) + "\"><div class=\"tpl-thumb\" style=\"--a:" + String(t.color) + "\">" + String(t.thumb or "") + "</div><b>" + String(escapeHtml(t.name)) + "</b><span>" + String(escapeHtml(t.desc)) + "</span></button>")
    tplCards = tpl.map(map_t).join("")
    blank = "<button class=\"tpl\" data-new=\"1\"><div class=\"tpl-thumb blank\"><div class=\"tpl-grid\"></div></div><b>Blank workbook</b><span>Start fresh!</span></button>"
    hour = Date().getHours()
    greet = "Good morning" if hour < 12 else ("Good afternoon" if hour < 18 else "Good evening")
    html = ""
    if page == "home" or page == "new":
        html = ("<h1>" + String(greet + "!" if page == "home" else "New") + "</h1><div class=\"tpl-row\">" + String(blank) + String(tplCards) + "</div>")
        if page == "home":
            def reduce_n(n, x):
                return n + Object.keys(x.data).length
            s = book.sheets.reduce(reduce_n, 0)
            # every saved workbook lives right here (open, rename, copy, delete), like Writeout's Home
            if window.RadiiDocs:
                html += "<h2>Your documents</h2><div class=\"rd-embed\" id=\"bs-docs\"></div>"
            else:
                html += ("<h2>This workbook</h2><div class=\"bs-card\"><img src=\"favicon-96.png\" alt=\"\"><div><b>" + String(escapeHtml(book.name)) + "</b><span>" + String(book.sheets.length) + " sheet" + String("s" if book.sheets.length > 1 else "") + " · " + String(s) + " filled cell" + String("" if s == 1 else "s") + " · saves automatically in this browser!</span></div></div>")
    elif page == "open":
        html = ("<h1>Open</h1><div class=\"bs-actions\"><button class=\"bs-big\" data-act=\"browse\">" + String(ico("folder")) + "<b>Browse…</b><span>Open an Imbuer .ks workbook (old and new), or a CSV/TSV file as a new sheet!</span></button></div><p class=\"bs-note\">Tip: you can also drag a .ks or .csv file anywhere onto Imbuer!</p>")
    elif page == "save":
        html = ("<h1>Save a Copy</h1><div class=\"bs-actions\">\n            <button class=\"bs-big\" data-act=\"saveKs\">" + String(ico("save")) + "<b>Imbuer Workbook (.ks)</b><span>Every sheet, style, chart, note and rule!</span></button>\n            <button class=\"bs-big\" data-act=\"exportCsv\">" + String(ico("export")) + "<b>CSV (this sheet)</b><span>Plain values for other spreadsheet apps!</span></button>\n        </div><p class=\"bs-note\">Your work also saves automatically in this browser, every time you make a change!</p>")
    elif page == "export":
        html = ("<h1>Export</h1><div class=\"bs-actions\">\n            <button class=\"bs-big\" data-act=\"exportCsv\">" + String(ico("export")) + "<b>CSV</b><span>Comma-separated values of this sheet!</span></button>\n            <button class=\"bs-big\" data-act=\"exportTsv\">" + String(ico("export")) + "<b>TSV</b><span>Tab-separated values of this sheet!</span></button>\n            <button class=\"bs-big\" data-act=\"exportHtml\">" + String(ico("table")) + "<b>HTML Table</b><span>A web page of this sheet, with its colors!</span></button>\n        </div>")
    elif page == "options":
        def fn_k(k, label, hint):
            return ("<label class=\"bs-opt\"><input type=\"checkbox\" data-pref=\"" + String(k) + "\"" + String(" checked" if prefs[k] else "") + "><span><b>" + String(label) + "</b><em>" + String(hint) + "</em></span></label>")
        opt = fn_k
        def fn_id(id, name, hint):
            return ("<button class=\"lay-card" + String(" on" if prefs.layout == id or id == "excel" and prefs.layout != "classic" else "") + "\" data-layout=\"" + String(id) + "\">\n            <div class=\"lay-thumb lay-" + String(id) + "\"><i class=\"lt-side\"></i><i class=\"lt-bar\"></i><i class=\"lt-grid\"></i><i class=\"lt-orb\"></i></div>\n            <b>" + String(name) + "</b><span>" + String(hint) + "</span></button>")
        card = fn_id
        html = ("<h1>Settings</h1><h2 class=\"first\">Layout</h2><div class=\"lay-cards\">\n            " + String(card("excel", "Excel", "A ribbon, a title bar and a clean grid, like the spreadsheet you know!")) + "\n            " + String(card("classic", "Imbuer Classic", "The original Imbuer: a glass sidebar, lime gel headers and drifting orbs!")) + "\n        </div><h2>Options</h2><div class=\"bs-opts\">\n            " + String(opt("anim", "Animations", "The gliding selection box, ripples, cascades and chart animations!")) + "\n            " + String(opt("sound", "Sounds", "Soft Aero clicks on buttons!")) + "\n            " + String(opt("dark", "Dark Mode", "Easy on the eyes at night!")) + "\n            " + String(opt("gridlines", "Gridlines", "The light lines between cells!")) + "\n            " + String(opt("headings", "Headings", "Column letters and row numbers!")) + "\n            " + String(opt("formulaBar", "Formula Bar", "The name box and fx bar above the grid!")) + "\n            " + String(opt("limited", "Limited Grid", "Only the rows and columns you use show up, and + adds more (the sheet keeps all of them)!")) + "\n            " + String(opt("showFormulas", "Show Formulas", "Cells show formulas instead of results!")) + "\n        </div><h2>Danger zone</h2><button class=\"bs-danger\" data-act=\"reset\">" + String(ico("trash")) + " Erase this workbook</button>")
    elif page == "about":
        html = f"<h1>About Imbuer</h1><div class=\"bs-about\"><img src=\"favicon-96.png\" alt=\"\"><div><b>Imbuer</b><span>Radii Office's spreadsheet, now with {FormulaEngine.functionList().length} functions, charts, sparklines, conditional formatting, filters, multiple sheets and Keydown styles!</span><span>Formulas run in a TypeScript engine (with a silent Lua cross-check)!</span></div></div>"
    body.innerHTML = html
    docsBox = body.querySelector("#bs-docs")
    if docsBox and window.RadiiDocs:
        def set_title_fn_2():
            return book and book.name or ""
        window.RadiiDocs.setTitle(set_title_fn_2)
        window.RadiiDocs.mount(docsBox)
    if window.RadiiDocs and window.RadiiDocs.onRename:
        def on_rename_fn(n):
            book.name = n
            syncBookName()
            persistSheets()
        window.RadiiDocs.onRename(on_rename_fn)
    restartAnim(body, "panel-in")
    def each_cb_3(cb):
        def on_change_4():
            return togglePref(cb.dataset.pref)
        return cb.addEventListener("change", on_change_4)
    body.querySelectorAll("[data-pref]").forEach(each_cb_3)
    def each_b_13(b):
        def on_click_16():
            return setLayout(b.dataset.layout)
        return b.addEventListener("click", on_click_16)
    body.querySelectorAll("[data-layout]").forEach(each_b_13)
def wireBackstage():
    bs = document.getElementById("backstage")
    def on_click_17(e):
        b = e.target.closest("[data-bs]")
        if not b:
            return
        if b.dataset.bs == "close":
            closeBackstage()
        else:
            showBackstagePage(b.dataset.bs)
    bs.querySelector(".bs-nav").addEventListener("click", on_click_17)
    def on_keydown_9(e):
        if e.key == "Escape":
            closeBackstage()
    bs.addEventListener("keydown", on_keydown_9)
    async def on_click_18(e):
        global book
        t = e.target.closest("[data-tpl]")
        if t:
            closeBackstage()
            if window.RadiiDocs:
                RadiiDocs.archive()
            loadTemplate(+t.dataset.tpl)
            return
        if e.target.closest("[data-new]"):
            closeBackstage()
            def any_s_3(s):
                return Object.keys(s.data).length
            hasData = book.sheets.some(any_s_3)
            if hasData and not await confirmDialog("New Workbook", "Start a new blank workbook? The one you have now is kept in File > Documents!", "Start New"):
                return
            if hasData and window.RadiiDocs:
                RadiiDocs.archive()
            pushUndo()
            book = newBook()
            resetTransient()
            recalc()
            initGrid()
            drawSheetTabs()
            syncBookName()
            persistSheets()
            return
        a = e.target.closest("[data-act]")
        if not a:
            return
        act = a.dataset.act
        if act == "browse":
            document.getElementById("file-loader-gate").click()
        if act == "saveKs":
            exportSheetsFile()
        if act == "exportCsv":
            exportDelimited(",")
        if act == "exportTsv":
            exportDelimited("\t")
        if act == "exportHtml":
            exportHtmlTable()
        if act == "reset":
            if await confirmDialog("Erase Workbook", "Erase every sheet in this workbook? You can still undo this right after!", "Erase", True):
                pushUndo()
                book = newBook()
                resetTransient()
                recalc()
                initGrid()
                drawSheetTabs()
                syncBookName()
                persistSheets()
                closeBackstage()
    document.getElementById("bs-body").addEventListener("click", on_click_18)
    def on_change_5(e):
        importSheetsFile(e)
        closeBackstage()
    document.getElementById("file-loader-gate").addEventListener("change", on_change_5)
    # Drag & drop files onto the app!
    def on_dragover(e):
        if e.dataTransfer and [*e.dataTransfer.types].includes("Files"):
            e.preventDefault()
            document.body.classList.add("drop-on")
    document.addEventListener("dragover", on_dragover)
    def on_dragleave(e):
        if not e.relatedTarget:
            document.body.classList.remove("drop-on")
    document.addEventListener("dragleave", on_dragleave)
    def on_drop(e):
        document.body.classList.remove("drop-on")
        f = e.dataTransfer and e.dataTransfer.files and e.dataTransfer.files[0]
        if not f:
            return
        e.preventDefault()
        readFileIntoBook(f)
    document.addEventListener("drop", on_drop)
def download(name, text, type):
    blob = Blob([text], {"type": type or "text/plain"})
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = name
    document.body.appendChild(a)
    a.click()
    def later_13():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(later_13, 500)
# The file "Keep a file on this computer" writes and reads: an Imbuer workbook (.ks), the same as Save a copy
def make_0bgh():
    return JSON.stringify({"imbuer": 2, "book": book})
def load_0bgh(text):
    global book
    parsed = JSON.parse(text)
    if not parsed or parsed.imbuer != 2 or not parsed.book or not Array.isArray(parsed.book.sheets):
        raise Error("That is not an Imbuer workbook")
    book = parsed.book
    book.sheets.forEach(fixSheet)
    book.active = Math.min(book.active | 0, book.sheets.length - 1)
    resetTransient()
    recalc()
    initGrid()
    drawSheetTabs()
    syncBookName()
    persistSheets()
window.radiiFileFormat = {"ext": ".ks", "mime": "application/json", "make": make_0bgh, "load": load_0bgh}
def safeFileName(n):
    return (n or "Book1").replace(regex(r'[\\/:*?"<>|]+', "g"), "_")
def exportSheetsFile():
    playAeroClickSound(750, 0.12)
    payload = {"imbuer": 2, "book": book}
    download(safeFileName(book.name) + ".ks", JSON.stringify(payload), "application/json")
    toast("Saved a copy!")
def exportDelimited(delim):
    s = sh()
    u = usedBounds(s)
    lines = []
    cfor let r = 1; r <= u.r1; r += 1:
        row = []
        cfor let c = 0; c <= u.c1; c += 1:
            t = displayText(r, c)
            row.push("\"" + t.replace(regex(r'"', "g"), "\"\"") + "\"" if regex(r'["\n\r]', "").test(t) or t.includes(delim) else t)
        lines.push(row.join(delim))
    download(safeFileName(book.name + " - " + s.name) + (".csv" if delim == "," else ".tsv"), lines.join("\n"), "text/csv" if delim == "," else "text/tab-separated-values")
    toast("Exported " + s.name + "!")
def exportHtmlTable():
    s = sh()
    u = usedBounds(s)
    html = f"<!DOCTYPE html><html><head><meta charset=\"utf-8\"><title>{escapeHtml(book.name)} - {escapeHtml(s.name)}</title><style>body{{font-family:Aptos,Calibri,Segoe UI,Arial,sans-serif;padding:20px}}table{{border-collapse:collapse}}td{{border:1px solid #d4d4d4;padding:4px 8px;font-size:13px}}</style></head><body><h2>{escapeHtml(s.name)}</h2><table>"
    cfor let r = 1; r <= u.r1; r += 1:
        html += "<tr>"
        cfor let c = 0; c <= u.c1; c += 1:
            v = cellView(r, c)
            html += ("<td style=\"" + String(v.style.replace(regex(r"position:sticky;|top:[^;]+;|left:[^;]+;|z-index:[^;]+;", "g"), "")) + "\">" + String(escapeHtml(displayText(r, c))) + "</td>")
        html += "</tr>"
    html += "</table></body></html>"
    download(safeFileName(book.name + " - " + s.name) + ".html", html, "text/html")
    toast("Exported an HTML table!")
def importSheetsFile(event):
    playAeroClickSound(850, 0.15)
    file = event.target.files[0]
    if not file:
        return
    readFileIntoBook(file)
    event.target.value = ""
def readFileIntoBook(file):
    reader = FileReader()
    async def onload_2(e):
        global book
        text = String(e.target.result or "")
        name = file.name.replace(regex(r"\.[^.]+$", ""), "")
        if regex(r"\.(csv|tsv|txt)$", "i").test(file.name):
            delim = "\t" if regex(r"\.tsv$", "i").test(file.name) or text.includes("\t") and not text.split("\n")[0].includes(",") else ","
            importDelimitedSheet(text, delim, name)
            return
        try:
            parsed = JSON.parse(text)
            if parsed and parsed.imbuer == 2 and parsed.book and Array.isArray(parsed.book.sheets):
                if not await confirmDialog("Open Workbook", f"Open \"{parsed.book.name or name}\"? It replaces this workbook (you can undo)!", "Open"):
                    return
                pushUndo()
                book = parsed.book
                book.sheets.forEach(fixSheet)
                book.active = Math.min(book.active | 0, book.sheets.length - 1)
            else:
                # Classic .ks: { data, styles } (or a bare cell map)!
                legacy = {"cellData": parsed.data, "cellStyles": parsed.styles or {}} if parsed.data else {"cellData": parsed, "cellStyles": {}}
                b = migrateLegacy(legacy)
                s = b.sheets[0]
                s.name = uniqueSheetName(name.slice(0, 31).replace(regex(r"[\\/?*[\]:]", "g"), "") or "Imported")
                addSheet(s, book.sheets.length)
                toast("Opened " + file.name + " as a new sheet!")
                return
            resetTransient()
            recalc()
            initGrid()
            drawSheetTabs()
            syncBookName()
            persistSheets()
            toast("Opened " + file.name + "!")
        except Exception as err:
            toast("That file isn't a workbook Imbuer can read!")
    reader.onload = onload_2
    reader.readAsText(file)
def importDelimitedSheet(text, delim, name):
    rows = parseDelimited(text.replace(regex(r"\r?\n$", ""), ""), delim)
    s = newSheet(uniqueSheetName((name or "Imported").slice(0, 31).replace(regex(r"[\\/?*[\]:]", "g"), "") or "Imported"))
    s.rows = Math.max(100, Math.min(MAX_ROWS, rows.length + 20))
    def map_r_3(r):
        return r.length
    s.cols = Math.max(26, Math.min(MAX_COLS, Math.max(*rows.map(map_r_3)) + 2))
    def each_row_3(row, i):
        def each_v_2(v, j):
            if i + 1 <= s.rows and j < s.cols and v != "":
                s.data[idOf(i + 1, j)] = v
                autoFormat(s, i + 1, j, v)
        return row.forEach(each_v_2)
    rows.forEach(each_row_3)
    def all_v(v):
        return v and typeof(FormulaEngine.parseLiteral(v).value) == "string"
    if rows.length > 1 and rows[0].every(all_v):
        def each_v_3(v, j):
            s.styles[idOf(1, j)] = Object.assign({}, s.styles[idOf(1, j)] or {}, {"b": True})
        rows[0].forEach(each_v_3)
        s.freeze = {"r": 1, "c": 0}
    addSheet(s, book.sheets.length)
    cfor let c = 0; c < Math.min(s.cols, 30); c += 1:
        def any_k(k):
            return rcOf(k).c == c
        if Object.keys(s.data).some(any_k):
            autoFit("col", c, True)
    initGrid()
    toast("Imported " + rows.length + " rows!")
# ==========================================
# HELP
# ==========================================
def helpDialog(tab):
    fns = FormulaEngine.functionList()
    keys = [["Move around", "Arrows, Tab, Enter"], ["Jump to the edge of data", "⌘ + Arrow"], ["Select a range", "Shift + Arrow, or drag"], ["Add another range", "⌘ + click"], ["Edit the cell", "F2 or double-click"], ["Fill the whole selection", "⌘ + Enter while typing"], ["New line in a cell", "⌥ + Enter"], ["Absolute reference ($A$1)", "F4 while typing"], ["Insert a function name", "Tab in the suggestions"], ["Undo / Redo", "⌘Z / ⌘⇧Z"], ["Cut / Copy / Paste", "⌘X / ⌘C / ⌘V"], ["Bold / Italic / Underline", "⌘B / ⌘I / ⌘U"], ["Fill Down / Right", "⌘D / ⌘R"], ["Today / Now", "⌘; / ⌘⇧;"], ["Find / Replace", "⌘F / ⌃H"], ["Go To", "⌘G or F5"], ["AutoSum", "⌥="], ["Show formulas", "⌘`"], ["Filter", "⌘⇧L"], ["Format Cells", "⌘1"], ["Select all / region", "⌘A"], ["Whole row / column", "⇧Space / ⌃Space"], ["Next / previous sheet", "⌘PgDn / ⌘PgUp"], ["New sheet", "⇧F11"], ["Zoom", "⌘ + scroll"], ["Search tools", "⌘K"], ["Move a block", "Drag the selection border (⌥ to copy)"], ["Series fill", "Drag the little square"]]
    tabs = {"overview": "Overview", "keys": "Shortcuts", "functions": "Functions", "keydown": "Keydown"}
    def map_k_4(k):
        return ("<button data-ht=\"" + String(k) + "\" class=\"" + String("on" if k == tab else "") + "\">" + String(tabs[k]) + "</button>")
    def map_k_5(k):
        return f"<tr><td>{k[0]}</td><td><kbd>{escapeHtml(k[1])}</kbd></td></tr>"
    def map_x_3(x):
        return f"<tr><td><code>{escapeHtml(x[0])}</code></td><td>{applyKeydownFormatting(x[0])}</td></tr>"
    body = ("<div class=\"help-tabs\">" + String(Object.keys(tabs).map(map_k_4).join("")) + "</div>\n    <div class=\"help-page\" data-hp=\"overview\" " + String("" if tab == "overview" else "hidden") + ">\n        <div class=\"help-cards\">\n            <div><b>Formulas</b><span>Start with =, like <code>=SUM(A1:A5)</code> or <code>=IF(B2&gt;10,\"big\",\"small\")</code>! Click cells while typing to drop in references!</span></div>\n            <div><b>Fill handle</b><span>Drag the square on the selection corner to continue 1, 2, 3…, Jan, Feb…, Mon, Tue… or copy formulas!</span></div>\n            <div><b>Many sheets</b><span>Use + at the bottom! Reference other sheets like <code>=Sheet2!A1</code>!</span></div>\n            <div><b>Charts &amp; sparklines</b><span>Select data, then Insert → Column, Line, Pie and more! Drag charts around!</span></div>\n            <div><b>Conditional formatting</b><span>Data bars, color scales, icon sets and highlight rules in Home!</span></div>\n            <div><b>Keydown styles</b><span>Select text while editing a cell to style it with gel orbs, chips and effects!</span></div>\n        </div>\n    </div>\n    <div class=\"help-page\" data-hp=\"keys\" " + String("" if tab == "keys" else "hidden") + "><table class=\"help-keys\">" + String(keys.map(map_k_5).join("")) + "</table></div>\n    <div class=\"help-page\" data-hp=\"functions\" " + String("" if tab == "functions" else "hidden") + "><input class=\"dlg-input\" id=\"help-fq\" placeholder=\"Search " + String(fns.length) + " functions…\"><div class=\"help-fns\" id=\"help-fns\"></div></div>\n    <div class=\"help-page\" data-hp=\"keydown\" " + String("" if tab == "keydown" else "hidden") + ">\n        <p class=\"dlg-hint\">Type these markers around text in any cell, or select text while editing and pick a style!</p>\n        <table class=\"help-keys\">" + String([["**bold**", "**"], ["*italic*", "*"], ["`code`", "`"], ["=Y=gel orb=Y=", "=Y="], ["#C#bubble chip#", "#C#"], ["~GL~glow tube~GL~", "~GL~"], ["&&sparkle&&", "&&"], ["# heading", "# "], ["* bullet point", "* "]].map(map_x_3).join("")) + "</table>\n    </div>")
    def on_open_3(d):
        def each_b_14(b):
            def on_click_19():
                def each_x_9(x):
                    return x.classList.toggle("on", x == b)
                d.querySelectorAll("[data-ht]").forEach(each_x_9)
                def each_p_3(p):
                    p.hidden = p.dataset.hp != b.dataset.ht
                    if not p.hidden:
                        restartAnim(p, "panel-in")
                d.querySelectorAll("[data-hp]").forEach(each_p_3)
            return b.addEventListener("click", on_click_19)
        d.querySelectorAll("[data-ht]").forEach(each_b_14)
        q = d.querySelector("#help-fq")
        list = d.querySelector("#help-fns")
        def draw():
            t = q.value.trim().toLowerCase()
            def keep_f_5(f):
                return not t or f.name.toLowerCase().includes(t) or f.desc.toLowerCase().includes(t)
            def map_f_7(f):
                return f"<div><code>{escapeHtml(f.sig)}</code><span>{escapeHtml(f.desc)}</span><em>{f.cat}</em></div>"
            list.innerHTML = fns.filter(keep_f_5).map(map_f_7).join("")
        q.addEventListener("input", draw)
        draw()
    openDialog({"title": "Imbuer Help Deck", "body": body, "width": 640, "buttons": [{"label": "Dismiss", "value": "ok", "primary": True}], "onOpen": on_open_3})
# Legacy entry points (old buttons and scripts) still work!
def toggleModal(show):
    if show:
        helpDialog("overview")
def addNewRow():
    def change_fn_33():
        sh().rows = Math.min(MAX_ROWS, sh().rows + 1)
    change(change_fn_33, {"rebuild": True})
def addNewColumn():
    def change_fn_34():
        sh().cols = Math.min(MAX_COLS, sh().cols + 1)
    change(change_fn_34, {"rebuild": True})
def deleteLastRow():
    if sh().rows <= 1:
        return
    def change_fn_35():
        return structuralChange("row", sh().rows, -1)
    change(change_fn_35, {"rebuild": True})
def deleteLastColumn():
    if sh().cols <= 1:
        return
    def change_fn_36():
        return structuralChange("col", sh().cols - 1, -1)
    change(change_fn_36, {"rebuild": True})
if typeof(globalThis) != "undefined":
    Object.assign(globalThis, {"persistSheets": persistSheets, "restoreSheets": restoreSheets, "deleteLastRow": deleteLastRow, "deleteLastColumn": deleteLastColumn, "addNewRow": addNewRow, "addNewColumn": addNewColumn, "initGrid": initGrid, "evaluateFormulas": evaluateFormulas, "computeFormula": computeFormula})
