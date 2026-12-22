# radix: js wrap
# Palette: page sizes and starter templates. A template is a function of the page size, so it fits any of the sizes.
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
js(r"""var uid = PL.uid = function () { return Math.random().toString(36).slice(2, 9); };""")
declare uid
PL.SIZES = [["Instagram post", 1080, 1080], ["Instagram story", 1080, 1920], ["Presentation", 1920, 1080], ["Poster", 1200, 1600], ["A4 document", 794, 1123], ["YouTube thumbnail", 1280, 720], ["Facebook cover", 1640, 624], ["Business card", 1050, 600], ["Logo", 800, 800], ["Banner", 1500, 500], ["Flyer", 1100, 1700], ["Square", 1000, 1000]]
def _cbwg1c_1(o):
    return Object.assign({"id": uid(), "x": 0, "y": 0, "w": 100, "h": 100, "rot": 0, "opacity": 1}, o)
base = _cbwg1c_1
js(r"""var T = PL.T = {
    text: function (text, x, y, w, size, o) { return base(Object.assign({ type: 'text', text: text, x: x, y: y, w: w, h: size * 1.3, font: 'Inter', size: size, bold: false, italic: false, underline: false, align: 'left', color: '#14161f', ls: 0, lh: 1.2, upper: false }, o || {})); },
    shape: function (shape, x, y, w, h, fill, o) { return base(Object.assign({ type: 'shape', shape: shape, x: x, y: y, w: w, h: h, fill: fill, stroke: null, sw: 0, radius: 0 }, o || {})); }
  };""")
declare T
def _cbwg1c_2(a, c1, c2):
    return {"a": a, "c1": c1, "c2": c2}
G = _cbwg1c_2
def _cbwg1c_3(w, h, bg, els):
    return {"id": uid(), "w": w, "h": h, "bg": bg or {"t": "solid", "c": "#ffffff"}, "els": els or []}
PL.page = _cbwg1c_3
# each template: [name, [sizeIndex it was made for], function(w, h) -> page]
def _cbwg1c_4(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "grad", "a": 160, "c1": "#00d4ff", "c2": "#1d4ed8"}, [T.shape("circle", w * 0.62, (-u) * 0.18, u * 0.7, u * 0.7, "#ffd23f", {"opacity": 0.95}), T.shape("blob", (-u) * 0.12, h - (u * 0.42), u * 0.7, u * 0.55, "#ff7f11", {"opacity": 0.9}), T.text("POOL\nPARTY", w * 0.08, h * 0.2, w * 0.84, u * 0.2, {"font": "Impact", "color": "#ffffff", "lh": 0.95, "ls": 2}), T.text("Saturday, 3 pm. Bring a towel and a friend!", w * 0.08, h * 0.62, w * 0.6, u * 0.052, {"font": "Rounded", "color": "#ffffff", "bold": True, "lh": 1.3})])
def _cbwg1c_5(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#fff4e6"}, [T.shape("burst", w * 0.12, h * 0.1, u * 0.76, u * 0.76, "#ff5a00", {}), T.text("SALE", w * 0.12, h * 0.3, u * 0.76, u * 0.24, {"font": "Impact", "color": "#ffffff", "align": "center"}), T.text("up to 50% off", w * 0.12, h * 0.56, u * 0.76, u * 0.07, {"font": "Futura", "color": "#fff4e6", "align": "center", "bold": True}), T.text("This weekend only, in the shop and online", w * 0.1, h * 0.9, w * 0.8, u * 0.035, {"font": "Inter", "color": "#7a3b00", "align": "center"})])
def _cbwg1c_6(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#14161f"}, [T.text("“", w * 0.08, h * 0.04, u * 0.3, u * 0.38, {"font": "Georgia", "color": "#7c5cff"}), T.text("Make something you would want to look at twice.", w * 0.1, h * 0.28, w * 0.8, u * 0.085, {"font": "Georgia", "color": "#ffffff", "lh": 1.25}), T.shape("rect", w * 0.1, h * 0.78, u * 0.12, u * 0.012, "#00d4ff"), T.text("Your Name", w * 0.1, h * 0.8, w * 0.6, u * 0.04, {"font": "Inter", "color": "#9aa3b5", "bold": True})])
def _cbwg1c_7(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "grad", "a": 180, "c1": "#2a1b5c", "c2": "#7c5cff"}, [T.shape("circle", w * 0.15, h * 0.12, w * 0.7, w * 0.7, G(180, "#ff7f11", "#ffd23f"), {}), T.shape("rect", 0, h * 0.5, w, h * 0.5, "#14161f", {"opacity": 0.5}), T.text("LIVE\nMUSIC", w * 0.08, h * 0.52, w * 0.84, u * 0.15, {"font": "Impact", "color": "#ffffff", "lh": 0.95}), T.text("Friday 21 June, 8 pm\nThe Old Boathouse", w * 0.08, h * 0.82, w * 0.8, u * 0.04, {"font": "Futura", "color": "#ffd23f", "bold": True, "lh": 1.4})])
def _cbwg1c_8(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#ffffff"}, [T.shape("rect", 0, 0, w * 0.36, h, G(180, "#00d4ff", "#3b82f6"), {}), T.shape("circle", w * 0.3, h * 0.62, h * 0.5, h * 0.5, "#ffd23f", {}), T.text("A clear title\nfor your idea", w * 0.44, h * 0.26, w * 0.5, u * 0.1, {"font": "Inter", "color": "#14161f", "bold": True, "lh": 1.1}), T.text("Presented by your name", w * 0.44, h * 0.62, w * 0.5, u * 0.04, {"font": "Inter", "color": "#5a6478"})])
def _cbwg1c_9(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#f4efe3"}, [T.text("Hello,\ncreative world.", w * 0.1, h * 0.28, w * 0.8, u * 0.14, {"font": "Georgia", "color": "#2b2b2b", "lh": 1.05}), T.shape("rect", w * 0.1, h * 0.74, w * 0.12, 6, "#c0392b", {}), T.text("palette studio", w * 0.1, h * 0.78, w * 0.5, u * 0.035, {"font": "Courier", "color": "#2b2b2b", "upper": True, "ls": 4})])
def _cbwg1c_10(w, h):
    u = w
    return PL.page(w, h, {"t": "grad", "a": 160, "c1": "#ff5a00", "c2": "#ffd23f"}, [T.shape("circle", w * 0.1, h * 0.12, w * 0.8, w * 0.8, "#ffffff", {"opacity": 0.18}), T.text("NEW", w * 0.1, h * 0.28, w * 0.8, u * 0.3, {"font": "Impact", "color": "#ffffff", "align": "center"}), T.text("Something fresh just landed. Swipe up to see it!", w * 0.12, h * 0.52, w * 0.76, u * 0.075, {"font": "Rounded", "color": "#ffffff", "align": "center", "bold": True, "lh": 1.25}), T.shape("round", w * 0.25, h * 0.78, w * 0.5, u * 0.14, "#ffffff", {"radius": 999}), T.text("Swipe up", w * 0.25, h * 0.805, w * 0.5, u * 0.06, {"font": "Inter", "color": "#ff5a00", "align": "center", "bold": True})])
def _cbwg1c_11(w, h):
    return PL.page(w, h, {"t": "grad", "a": 120, "c1": "#14161f", "c2": "#3b2a8f"}, [T.shape("star", w * 0.64, h * 0.08, h * 0.5, h * 0.5, "#ffd23f", {"rot": 12}), T.text("YOU WON'T\nBELIEVE\nTHIS!", w * 0.05, h * 0.1, w * 0.62, h * 0.26, {"font": "Impact", "color": "#ffffff", "lh": 0.95}), T.shape("round", w * 0.05, h * 0.82, w * 0.3, h * 0.11, "#ff5a00", {"radius": 999}), T.text("WATCH NOW", w * 0.05, h * 0.838, w * 0.3, h * 0.07, {"font": "Futura", "color": "#ffffff", "bold": True, "align": "center"})])
def _cbwg1c_12(w, h):
    return PL.page(w, h, {"t": "solid", "c": "#ffffff"}, [T.shape("rect", 0, 0, w * 0.06, h, G(180, "#7c5cff", "#00d4ff"), {}), T.text("Your Name", w * 0.12, h * 0.2, w * 0.7, h * 0.14, {"font": "Inter", "color": "#14161f", "bold": True}), T.text("Creative director", w * 0.12, h * 0.38, w * 0.7, h * 0.07, {"font": "Inter", "color": "#7c5cff", "bold": True}), T.text("hello@example.com\n+1 555 0100\nexample.com", w * 0.12, h * 0.62, w * 0.7, h * 0.07, {"font": "Inter", "color": "#5a6478", "lh": 1.5})])
def _cbwg1c_13(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#ffffff"}, [T.shape("circle", u * 0.1, u * 0.1, u * 0.8, u * 0.8, G(160, "#00d4ff", "#1d4ed8"), {}), T.shape("ring", u * 0.17, u * 0.17, u * 0.66, u * 0.66, "#ffffff", {"opacity": 0.5}), T.text("P", u * 0.1, u * 0.2, u * 0.8, u * 0.5, {"font": "Georgia", "color": "#ffffff", "align": "center", "bold": True}), T.text("STUDIO", u * 0.1, u * 0.7, u * 0.8, u * 0.06, {"font": "Futura", "color": "#ffffff", "align": "center", "ls": 6, "bold": True})])
def _cbwg1c_14(w, h):
    u = Math.min(w, h)
    return PL.page(w, h, {"t": "solid", "c": "#e7f6ff"}, [T.shape("round", u * 0.08, u * 0.08, u * 0.84, u * 0.84, "#ffffff", {"radius": u * 0.06, "shadow": {"x": 0, "y": 12, "b": 30, "c": "rgba(29,78,216,.25)"}}), T.shape("circle", u * 0.14, u * 0.14, u * 0.14, u * 0.14, "#ff7f11", {}), T.text("TIP", u * 0.32, u * 0.165, u * 0.4, u * 0.08, {"font": "Futura", "color": "#1d4ed8", "bold": True, "ls": 6}), T.text("Keep one idea per slide, and make it big.", u * 0.14, u * 0.34, u * 0.72, u * 0.09, {"font": "Inter", "color": "#14161f", "bold": True, "lh": 1.2}), T.text("palette studio", u * 0.14, u * 0.8, u * 0.5, u * 0.035, {"font": "Inter", "color": "#7a89a6"})])
def _cbwg1c_15(w, h):
    return PL.page(w, h, {"t": "grad", "a": 90, "c1": "#00d4ff", "c2": "#7c5cff"}, [T.shape("circle", w * 0.78, (-h) * 0.4, h * 1.4, h * 1.4, "#ffffff", {"opacity": 0.18}), T.text("Make it yours", w * 0.06, h * 0.3, w * 0.6, h * 0.22, {"font": "Rounded", "color": "#ffffff", "bold": True}), T.text("Drag in a photo, change the words, download.", w * 0.06, h * 0.62, w * 0.6, h * 0.09, {"font": "Inter", "color": "#ffffff"})])
PL.TEMPLATES = [["Pool party", 0, _cbwg1c_4], ["Big sale", 0, _cbwg1c_5], ["Quote", 0, _cbwg1c_6], ["Event poster", 3, _cbwg1c_7], ["Title slide", 2, _cbwg1c_8], ["Minimal title", 2, _cbwg1c_9], ["Story announcement", 1, _cbwg1c_10], ["Thumbnail", 5, _cbwg1c_11], ["Business card", 7, _cbwg1c_12], ["Logo badge", 8, _cbwg1c_13], ["Tip of the day", 0, _cbwg1c_14], ["Cover photo", 6, _cbwg1c_15]]
PL.GRADS = [["#00d4ff", "#1d4ed8", 160], ["#ff7f11", "#ffd23f", 160], ["#f4511e", "#ff9a3c", 140], ["#7c5cff", "#00d4ff", 120], ["#14161f", "#3b2a8f", 140], ["#a1ffce", "#faffd1", 160], ["#ff9a9e", "#fad0c4", 160], ["#667eea", "#764ba2", 135], ["#0ea5e9", "#22d3ee", 90], ["#fbc2eb", "#a6c1ee", 135], ["#434343", "#000000", 180], ["#f6d365", "#fda085", 135]]
PL.COLORS = ["#ffffff", "#f4efe3", "#d9deea", "#9aa3b5", "#5a6478", "#14161f", "#000000", "#ef4444", "#f4511e", "#ff7f11", "#ffd23f", "#84cc16", "#10b981", "#00d4ff", "#3b82f6", "#1d4ed8", "#7c5cff", "#ec4899"]
PL.STICKERS = ["star", "heart", "burst", "cloud", "drop", "bubble", "arrow", "blob", "ring", "cross", "hex", "pent"]
PL.EMOJI = ["✨", "⭐", "❤️", "🔥", "🎉", "🌈", "☀️", "🌺", "👍", "😎", "💡", "🎵", "🚀", "🍕", "☕", "📷"]
