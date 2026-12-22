# radix: js wrap
# =====================================================================
# Bitbook's Annotate skill: draw right on the note, over the letters!
# Five inks in 16 colors (the 13 Annotate colors plus White, Fog and Black):
# Gel Ink      the Gel Underline (#R#text#_) as a pen: a deep edge, a light-to-color gel core and a gloss on top,
# following your hand at any angle, smoothed as it goes
# Felt Pen     a crisp line in the deep shade of the color
# Highlighter  a wide see-through marker that tints the text under it
# Neon         a bright tube with a soft glow
# Crayon       a waxy, slightly rough stroke
# The drawing lives in the note itself (an <svg class="an-ink-layer" contenteditable="false">, holding every stroke in data-ink),
# so it saves, reloads and travels in .kd files (as @@ink="...") with the rest of the note.
# =====================================================================
js("'use strict'")
# [name, color, deep edge, light] — the Gel Underline's own colors (annotate-hl.css)
COLORS = [["red", "#ef4444", "#dc2626", "#f9b4b4"], ["orange", "#f97316", "#ea580c", "#fdc7a2"], ["gold", "#ea9f08", "#ca8a04", "#f7d99c"], ["yellow", "#ead708", "#caa604", "#f7ef9c"], ["lime", "#84cc16", "#65a30d", "#ceeba2"], ["green", "#10b981", "#059669", "#9fe3cd"], ["turquoise", "#30e5cd", "#26b1a5", "#acf5eb"], ["teal", "#06b6d4", "#0891b2", "#9be2ee"], ["cyan", "#30d3e5", "#26a3b1", "#acedf5"], ["blue", "#3b82f6", "#2563eb", "#b1cdfb"], ["purple", "#a855f7", "#9333ea", "#dcbbfc"], ["pink", "#ec4899", "#db2777", "#f7b6d6"], ["slate", "#b4b4b4", "#6f6f6f", "#e1e1e1"]]
COLOR = {}
@arrow
def _cbow3h_1(c):
    COLOR[c[0]] = c
COLORS.forEach(_cbow3h_1)
# any color: '#rrggbb' works as a color name too (the edge is darker, the light tint is lighter), so apps can offer a custom color picker
HEX6 = regex("^#[0-9a-f]{6}$", "i")
@arrow
def _cbow3h_2(h, t, k):
    v = parseInt(h.slice(1), 16)
    r = [v >> 16, (v >> 8) & 255, v & 255].map(lambda x: Math.round(x + ((t - x) * k)))
    return "#" + r.map(lambda x: x.toString(16).padStart(2, "0")).join("")
mixHex = _cbow3h_2
def colorName(c):
    if COLOR[c]:
        return c
    if ((typeof(c)) == "string") and HEX6.test(c):
        const h = c.toLowerCase()
        if not COLOR[h]:
            COLOR[h] = [h, h, mixHex(h, 0, 0.18), mixHex(h, 255, 0.55)]
        return h
    return "red"
INKS = [["gel", "Gel Ink"], ["pen", "Felt Pen"], ["marker", "Highlighter"], ["neon", "Neon"], ["crayon", "Crayon"]]
SIZES = [["s", "Small", 0.6], ["m", "Medium", 1], ["l", "Large", 1.7]]
# each ink's base width at Medium
# Theme Packs: each pack is a set of ink styles, and every style is drawn in the color you pick
PACKS = [["aero", "Frutiger Aero", [["aero-tube", "Glass Tube"], ["aero-bubbles", "Bubble Trail"], ["aero-aurora", "Glossy Orb"], ["aero-sky", "Aero Chip"]]], ["pool", "Poolside", [["pool-water", "Water"], ["pool-tile", "Swirl Lolly"], ["pool-rope", "Refraction"], ["pool-ripple", "Reflection Shine"]]], ["aero2", "Frutiger Aero 2", [["aero2-pearl", "Glossy Pearl"], ["aero2-vista", "Vista Glow"], ["aero2-brackets", "Gel Brackets"], ["aero2-rings", "Ring Wallpaper"]]], ["pool2", "Poolside 2", [["pool2-mist", "Mist Glow"], ["pool2-chevron", "Lane Chevrons"], ["pool2-outline", "Outline Pill"], ["pool2-deck", "Diagonal Deck"]]], ["aero3", "Frutiger Aero 3", [["aero3-jelly", "Jelly Tube"], ["aero3-silver", "Silver Chrome Pill"], ["aero3-ribbons", "Twisted Ribbons"], ["aero3-streak", "Light Streak"]]], ["pool3", "Poolside 3", [["pool3-glitter", "Glitter Water"], ["pool3-dapple", "Sun Dapples"], ["pool3-checker", "Checker Border"], ["pool3-ombre", "Pool Ombre"]]], ["aero4", "Frutiger Aero 4", [["aero4-peek", "Peek Panel"], ["aero4-trio", "Bubble Trio"], ["aero4-glow", "Glow Tube"], ["aero4-aurora", "Aurora Bar"]]], ["pool4", "Poolside 4", [["pool4-wavelet", "Wavelet Edge"], ["pool4-current", "Current Lines"], ["pool4-gloss", "Wet Gloss"], ["pool4-tape", "Caution Tape"]]], ["cosmic", "Cosmic", [["cosmic-galaxy", "Galaxy"], ["cosmic-comet", "Comet"], ["cosmic-stars", "Stars"], ["cosmic-nebula", "Nebula"]]], ["metal", "Metallic", [["metal-foil", "Foil"], ["metal-chain", "Chain"], ["metal-wire", "Wire"], ["metal-rivet", "Rivets"]]]]
STYLE_NAME = {}
@arrow
def _cbow3h_4(pk):
    @arrow
    def _cbow3h_5(st):
        STYLE_NAME[st[0]] = [pk[1], st[1], pk[0]]
    return pk[2].forEach(_cbow3h_5)
PACKS.forEach(_cbow3h_4)
BASE = {"gel": 9, "pen": 2.6, "marker": 18, "neon": 3.2, "crayon": 6, "aero-tube": 11, "aero-bubbles": 9, "aero-aurora": 14, "aero-sky": 12, "pool-water": 12, "pool-tile": 10, "pool-rope": 9, "pool-ripple": 10, "vapor-glow": 4, "vapor-grid": 12, "vapor-chrome": 9, "vapor-sunset": 10, "candy-stripe": 9, "candy-sprinkles": 12, "candy-gummy": 12, "candy-ribbon": 9, "cosmic-galaxy": 10, "cosmic-comet": 4, "cosmic-stars": 10, "cosmic-nebula": 10, "metal-foil": 8, "metal-chain": 8, "metal-wire": 5, "metal-rivet": 10, "aero2-pearl": 12, "aero2-vista": 12, "aero2-brackets": 12, "aero2-rings": 12, "pool2-mist": 12, "pool2-chevron": 12, "pool2-outline": 12, "pool2-deck": 12, "aero3-jelly": 12, "aero3-silver": 12, "aero3-ribbons": 12, "aero3-streak": 8, "pool3-glitter": 12, "pool3-dapple": 12, "pool3-checker": 12, "pool3-ombre": 12, "aero4-peek": 12, "aero4-trio": 10, "aero4-glow": 8, "aero4-aurora": 12, "pool4-wavelet": 12, "pool4-current": 12, "pool4-gloss": 12, "pool4-tape": 12, "aero": 11, "pool": 12, "vapor": 4, "mint": 9, "galaxy": 10, "rainbow": 8, "lava": 8, "gold": 8}
NS = "http://www.w3.org/2000/svg"
esc = lambda s: String(s).replace(regex("[&<>\"']", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c])
# ---------- drawing a stroke ----------
# a smooth path through the points (quadratic curves between their midpoints)
def pathOf(pts):
    if not pts.length:
        return ""
    r = lambda n: Math.round(n * 10) / 10
    if pts.length == 1:
        return ((("M" + r(pts[0][0])) + " ") + r(pts[0][1])) + "l0.1 0"
    d = (("M" + r(pts[0][0])) + " ") + r(pts[0][1])
    cfor let i = 1; i < (pts.length - 1); i += 1:
        const mx = (pts[i][0] + pts[i + 1][0]) / 2
        const my = (pts[i][1] + pts[i + 1][1]) / 2
        d += (((((("Q" + r(pts[i][0])) + " ") + r(pts[i][1])) + " ") + r(mx)) + " ") + r(my)
    last = pts[pts.length - 1]
    return (((d + "L") + r(last[0])) + " ") + r(last[1])
n = lambda v: Math.max(0.1, v).toFixed(1)
# a row of round dots along the path (a dash of length 0 with round caps is a dot)
dots = lambda d, color, size, gap, offset, extra: line(d, color, size, (((" stroke-dasharray=\"0 " + n(gap)) + "\"") + (((" stroke-dashoffset=\"" + n(offset)) + "\"") if offset else "")) + (extra or ""))
# a color run for one pack style in one color (defined right in the stroke, so every color gets its own)
gid = lambda k, c: ((("url(#ank-" + k) + "-") + c[0]) + ")"
lg = lambda k, c, stops, span: ("<defs>" + grad((k + "-") + c[0], stops, span).replace("id=\"ank-t-", "id=\"ank-")) + "</defs>"
# A stroke's length along its path (good enough to place things a set distance from its ends)
def pathLen(d):
    len = 0
    x = 0
    y = 0
    re = regex("([MLQl])([^MLQl]*)", "g")
    let m
    js(r"""while ((m = re.exec(String(d)))) {
            const v = (m[2].match(/-?\d*\.?\d+/g) || []).map(Number);
            if (m[1] === 'M') { x = v[0]; y = v[1]; }
            else if (m[1] === 'L') { len += Math.hypot(v[0] - x, v[1] - y); x = v[0]; y = v[1]; }
            else if (m[1] === 'l') { len += Math.hypot(v[0], v[1]); x += v[0]; y += v[1]; }
            else if (m[1] === 'Q') {
                // a curve: measured along 8 short pieces of it
                let px = x, py = y;
                for (let k = 1; k <= 8; k++) {
                    const t = k / 8, u = 1 - t;
                    const qx = u * u * x + 2 * u * t * v[0] + t * t * v[2], qy = u * u * y + 2 * u * t * v[1] + t * t * v[3];
                    len += Math.hypot(qx - px, qy - py); px = qx; py = qy;
                }
                x = v[2]; y = v[3];
            }
        }""")
    return len
# the path drawn only between two set distances from its ends (a dash that starts at one inset and ends at the other)
def trim(d, color, width, inset, extra):
    len = pathLen(d)
    span = Math.max(0.1, len - (inset * 2))
    return line(d, color, width, ((((((" stroke-dasharray=\"" + span.toFixed(1)) + " ") + ((len + (inset * 4)) + 10).toFixed(1)) + "\" stroke-dashoffset=\"") + (-inset).toFixed(1)) + "\"") + (extra or ""))
# just the two ends of the path, each a set length (skip trims that much off the very tips)
def caps(d, color, width, size, extra, skip):
    len = pathLen(d)
    k = skip or 0
    cap = Math.min(size, Math.max(0.1, (len / 2) - k))
    return line(d, color, width, ((((((((((" stroke-dasharray=\"" + cap.toFixed(1)) + " ") + Math.max(0.1, (len - (2 * cap)) - (2 * k)).toFixed(1)) + " ") + cap.toFixed(1)) + " ") + (len + 10).toFixed(1)) + "\" stroke-dashoffset=\"") + (-k).toFixed(1)) + "\"") + (extra or ""))
# A real gradient across a stroke's thickness (top to bottom), made of n stacked bands: each band runs from its
# starting point down to the stroke's bottom edge, a little lighter (or darker) than the one before, so they blend
# smoothly. from/to are where the blend starts and ends (0 = top edge, 1 = bottom edge).
def bands(d, w, from_, to, c1, c2, n):
    out = ""
    bottom = w / 2
    cfor let k = 0; k <= n; k += 1:
        const f = (k / n) if n else 0
        const at = from_ + ((to - from_) * f)
        const top = ((-w) / 2) + (w * at)
        const h = bottom - top
        if h <= 0.05:
            break
        const shift = (top + bottom) / 2
        out += line(d, blend(c1, c2, f), h, (" stroke-linecap=\"round\" transform=\"translate(0 " + shift.toFixed(2)) + ")\"")
    return out
@arrow
def _cbow3h_7(a, b, f):
    @arrow
    def _cbow3h_8(i):
        x = parseInt(a.slice(i, i + 2), 16)
        y = parseInt(b.slice(i, i + 2), 16)
        return Math.round(x + ((y - x) * f)).toString(16).padStart(2, "0")
    return "#" + [1, 3, 5].map(_cbow3h_8).join("")
blend = _cbow3h_7
# a shade of a color: k of the way from it to black
@arrow
def _cbow3h_10(hex, k):
    @arrow
    def _cbow3h_11(i):
        v = parseInt(hex.slice(i, i + 2), 16)
        return Math.round(v * (1 - k)).toString(16).padStart(2, "0")
    return "#" + [1, 3, 5].map(_cbow3h_11).join("")
dark = _cbow3h_10
maskN = 0
# a tint of a color: k of the way from it to white
@arrow
def _cbow3h_13(hex, k):
    @arrow
    def _cbow3h_14(i):
        v = parseInt(hex.slice(i, i + 2), 16)
        return Math.round(v + ((255 - v) * k)).toString(16).padStart(2, "0")
    return "#" + [1, 3, 5].map(_cbow3h_14).join("")
mix = _cbow3h_13
up = lambda w, k: (" transform=\"translate(0 " + ((-w) * k).toFixed(2)) + ")\""
# (round ends unless a style asks for its own: a repeated attribute would be ignored, keeping the first)
line = lambda d, color, width, extra: ((((((((("<path d=\"" + d) + "\" fill=\"none\" stroke=\"") + color) + "\" stroke-width=\"") + width) + "\"") + ("" if regex("stroke-linecap=", "").test(extra or "") else " stroke-linecap=\"round\"")) + " stroke-linejoin=\"round\"") + (extra or "")) + "/>"
# the inside of one stroke's <g>, by ink
def strokeSvg(s):
    c = COLOR[colorName(s.c)]
    w = s.w
    d = s.d
    switch s.t:
        case "gel":
            # the Gel Underline, as a tube: deep edge, gel core (light shading toward the top), gloss
            return ((line(d, c[2], w) + line(d, c[1], w * 0.64)) + line(d, c[3], w * 0.26, (" transform=\"translate(0 " + ((-w) * 0.13).toFixed(2)) + ")\" opacity=\"0.9\"")) + line(d, "#ffffff", w * 0.16, (" transform=\"translate(0 " + ((-w) * 0.2).toFixed(2)) + ")\" opacity=\"0.5\"")
        case "pen":
            return line(d, c[2], w)
        case "marker":
            return line(d, c[1], w, " opacity=\"0.38\" style=\"mix-blend-mode:multiply\"")
        case "neon":
            return (((line(d, c[1], w * 5, " opacity=\"0.75\" filter=\"url(#ank-glow)\"") + line(d, c[1], w * 2.4, " opacity=\"0.6\" filter=\"url(#ank-glow-in)\"")) + line(d, c[1], w * 1.5)) + line(d, c[3], w * 0.7)) + line(d, "#ffffff", w * 0.3, " opacity=\"0.85\"")
        case "crayon":
            return line(d, c[1], w, " opacity=\"0.88\" filter=\"url(#ank-wax)\"") + line(d, c[3], w * 0.3, " opacity=\"0.35\" stroke-dasharray=\"1 3\" filter=\"url(#ank-wax)\"")
        case "aero-tube":
            # ---- Theme Packs (each style in the picked color: c[1] color, c[2] deep edge, c[3] light) ----
            return (((lg("aero", c, [c[3], c[1], c[3], "#ffffff"]) + line(d, c[2], w)) + line(d, gid("aero", c), w * 0.72)) + line(d, "#ffffff", w * 0.22, up(w, 0.2) + " opacity=\"0.7\"")) + dots(d, "#ffffff", w * 0.3, w * 2.2, 0, " opacity=\"0.85\"")
        case "aero-bubbles":
            return ((dots(d, c[2], w * 0.95, w * 2.3, 0) + dots(d, c[1], w * 0.78, w * 2.3, 0)) + dots(d, c[3], w * 0.45, w * 2.3, 0, (" transform=\"translate(0 " + (w * 0.1).toFixed(2)) + ")\"")) + dots(d, "#ffffff", w * 0.26, w * 2.3, 0, (((" transform=\"translate(" + ((-w) * 0.16).toFixed(2)) + " ") + ((-w) * 0.16).toFixed(2)) + ")\"")
        case "aero-aurora":
            # Glossy Orb (the gallery's Frutiger Aero 1): a deep, dark glossy pill: dark rim, rich core, a broad pale gloss on top,
            # a bright glow along the bottom, a white ring and a shadow
            return ((((((line(d, "rgba(0,0,0,0.35)", w * 1.1, (" transform=\"translate(0 " + (w * 0.1).toFixed(2)) + ")\" filter=\"url(#ank-glow-in)\"") + line(d, "rgba(255,255,255,0.55)", w * 1.16)) + line(d, dark(c[1], 0.72), w)) + line(d, dark(c[1], 0.55), w * 0.9)) + line(d, dark(c[1], 0.35), w * 0.62)) + line(d, c[1], w * 0.32, (" transform=\"translate(0 " + (w * 0.24).toFixed(2)) + ")\" opacity=\"0.8\" filter=\"url(#ank-glow-in)\"")) + line(d, mix(c[1], 0.35), w * 0.14, (" transform=\"translate(0 " + (w * 0.27).toFixed(2)) + ")\" opacity=\"0.6\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.34, up(w, 0.25) + " opacity=\"0.6\"")
        case "aero-sky":
            js(r"""{ // Aero Chip: the Aero Chip (++R+text++) as a pen: its border gradient (dark at the top, lighter at the bottom),
                // its fill (the color down to 59%, blending into a light tint by 87%), the shine along the top, and the shadow
                const e1 = dark(c[1], 0.5), e2 = dark(c[1], 0.2), light = mix(c[1], 0.45), fw = w * 0.78;
                return line(d, 'rgba(150,150,150,0.55)', w, ' transform="translate(0 ' + (w * 0.16).toFixed(2) + ')"') +
                    bands(d, w, 0, 1, e1, e2, 10) +                // the border: a gradient from top to bottom of the whole stroke
                    bands(d, fw, 0, 1, c[1], c[1], 1) +           // the fill's solid top
                    bands(d, fw, 0.59, 0.87, c[1], light, 9) +    // ...blending into the light tint
                    // the shine stops a set distance short of both ends (measured in the stroke's own width, so it keeps up as the line grows)
                    trim(d, '#ffffff', w * 0.3, w * 0.55, up(w, 0.17) + ' opacity="0.8"');
            }""")
        case "pool-water":
            return ((((lg("pool", c, [c[1], c[3], c[1]]) + line(d, "#ffffff", w * 1.08, " opacity=\"0.9\"")) + line(d, c[2], w)) + line(d, gid("pool", c), w * 0.8)) + line(d, "#ffffff", w * 0.12, (((((" stroke-dasharray=\"" + n(w * 0.9)) + " ") + n(w * 0.7)) + "\"") + up(w, 0.15)) + " opacity=\"0.75\"")) + line(d, "#ffffff", w * 0.08, (((((((" stroke-dasharray=\"" + n(w * 0.5)) + " ") + n(w * 1.1)) + "\" stroke-dashoffset=\"") + n(w * 0.6)) + "\" transform=\"translate(0 ") + (w * 0.18).toFixed(2)) + ")\" opacity=\"0.6\"")
        case "pool-tile":
            # Poolside's other three take after the gallery's Swirl Lolly, Refraction and Reflection Shine, in your one color
            js(r"""{ // Swirl Lolly: pale diagonal stripes in tints of the color, with white between, inside a full-color outline
                const id = 'ank-lolly-' + c[0], t1 = mix(c[1], 0.45), t2 = mix(c[1], 0.22);
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="12" height="12" patternTransform="rotate(-60)">' +
                    '<rect width="12" height="12" fill="#ffffff"/><rect width="4" height="12" fill="' + t1 + '"/><rect x="6" width="4" height="12" fill="' + t2 + '"/></pattern></defs>' +
                    line(d, c[1], w * 1.14) + line(d, 'url(#' + id + ')', w * 0.86);
            }""")
        case "pool-rope":
            js(r"""{ // Refraction: light-to-color water with slanted bands of light crossing it
                const id = 'ank-refract-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="46" height="46" patternTransform="rotate(10)">' +
                    '<rect x="9" width="5" height="46" fill="#ffffff" fill-opacity="0.5"/><rect x="25" width="3" height="46" fill="#ffffff" fill-opacity="0.35"/></pattern></defs>' +
                    line(d, c[1], w) + line(d, mix(c[1], 0.5), w * 0.55, up(w, 0.2) + ' opacity="0.85"') + line(d, 'url(#' + id + ')', w) +
                    line(d, c[2], w * 0.12, ' transform="translate(0 ' + (w * 0.42).toFixed(2) + ')" opacity="0.5"');
            }""")
        case "pool-ripple":
            # Reflection Shine: the color with a flat white shine over its top half and a soft glow along the bottom
            return (line(d, c[1], w) + line(d, mix(c[1], 0.85), w * 0.3, (" transform=\"translate(0 " + (w * 0.28).toFixed(2)) + ")\" opacity=\"0.6\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.46, up(w, 0.24) + " opacity=\"0.6\"")
        case "vapor-glow":
            return ((lg("vapor", c, [c[1], c[3], "#ffffff", c[3]]) + line(d, c[1], w * 4.5, " opacity=\"0.7\" filter=\"url(#ank-glow)\"")) + line(d, gid("vapor", c), w * 1.6)) + line(d, "#ffffff", w * 0.4, " opacity=\"0.8\"")
        case "vapor-grid":
            return ((line(d, c[1], w * 1.4, " opacity=\"0.35\" filter=\"url(#ank-glow-in)\"") + line(d, c[1], w * 0.7, (((" stroke-linecap=\"butt\" stroke-dasharray=\"" + n(w * 0.1)) + " ") + n(w * 0.55)) + "\"")) + line(d, c[3], w * 0.12, up(w, 0.35))) + line(d, c[3], w * 0.12, (" transform=\"translate(0 " + (w * 0.35).toFixed(2)) + ")\"")
        case "vapor-chrome":
            return ((lg("chrome", c, ["#ffffff", c[3], c[1], c[2], c[3]], 36) + line(d, c[2], w)) + line(d, gid("chrome", c), w * 0.78)) + line(d, "#ffffff", w * 0.16, up(w, 0.2) + " opacity=\"0.9\"")
        case "vapor-sunset":
            return ((line(d, c[2], w * 0.34, (" transform=\"translate(0 " + (w * 0.33).toFixed(2)) + ")\"") + line(d, c[1], w * 0.34)) + line(d, c[3], w * 0.34, up(w, 0.33))) + line(d, "#ffffff", w * 0.12, up(w, 0.55) + " opacity=\"0.7\"")
        case "candy-stripe":
            return ((line(d, c[2], w * 1.06) + line(d, "#ffffff", w * 0.88)) + line(d, c[1], w * 0.88, (((" stroke-linecap=\"butt\" stroke-dasharray=\"" + n(w * 0.7)) + " ") + n(w * 0.7)) + "\"")) + line(d, "#ffffff", w * 0.2, up(w, 0.2) + " opacity=\"0.6\"")
        case "candy-sprinkles":
            return ((dots(d, c[1], w * 0.32, w * 1.3, 0, up(w, 0.25)) + dots(d, c[3], w * 0.28, w * 1.5, w * 0.6, (" transform=\"translate(0 " + (w * 0.2).toFixed(2)) + ")\"")) + dots(d, c[2], w * 0.26, w * 1.7, w * 0.3)) + dots(d, "#ffffff", w * 0.22, w * 1.9, w * 1.1, (" transform=\"translate(0 " + (w * 0.35).toFixed(2)) + ")\"")
        case "candy-gummy":
            return ((line(d, c[2], w * 1.04, " opacity=\"0.45\"") + line(d, c[1], w * 0.9, " opacity=\"0.6\"")) + line(d, c[3], w * 0.5, " opacity=\"0.6\"")) + line(d, "#ffffff", w * 0.2, up(w, 0.22) + " opacity=\"0.85\"")
        case "candy-ribbon":
            return ((line(d, c[2], w * 1.05) + line(d, c[1], w * 0.85)) + line(d, c[3], w * 0.25, up(w, 0.22) + " opacity=\"0.7\"")) + line(d, "#ffffff", w * 0.09, (((" stroke-dasharray=\"" + n(w * 0.35)) + " ") + n(w * 0.28)) + "\" opacity=\"0.9\"")
        case "cosmic-galaxy":
            return (((lg("galaxy", c, [c[2], c[1], "#1e1b4b", c[3]]) + line(d, "#1e1b4b", w)) + line(d, gid("galaxy", c), w * 0.78)) + dots(d, "#ffffff", w * 0.18, w * 1.7, 0, up(w, 0.15))) + dots(d, "#fde68a", w * 0.12, w * 2.6, w * 1.1, (" transform=\"translate(0 " + (w * 0.2).toFixed(2)) + ")\"")
        case "cosmic-comet":
            return ((line(d, c[1], w * 3.6, " opacity=\"0.55\" filter=\"url(#ank-glow)\"") + line(d, c[3], w * 1.4)) + line(d, "#ffffff", w * 0.55)) + dots(d, "#ffffff", w * 0.5, w * 4, 0, " opacity=\"0.8\" filter=\"url(#ank-glow-in)\"")
        case "cosmic-stars":
            return ((dots(d, c[1], w * 0.6, w * 2.2, 0, " opacity=\"0.45\" filter=\"url(#ank-glow-in)\"") + dots(d, c[3], w * 0.45, w * 2.2, 0)) + dots(d, "#ffffff", w * 0.22, w * 2.2, 0)) + dots(d, c[3], w * 0.14, w * 1.4, w * 0.7, up(w, 0.3))
        case "cosmic-nebula":
            return (line(d, c[1], w * 2.6, " opacity=\"0.35\" filter=\"url(#ank-glow)\"") + line(d, c[3], w * 1.4, " opacity=\"0.45\" filter=\"url(#ank-glow-in)\"")) + dots(d, "#ffffff", w * 0.12, w * 1.3, 0, " opacity=\"0.8\"")
        case "metal-foil":
            return ((lg("foil", c, [c[3], c[2], "#ffffff", c[1]], 90) + line(d, c[2], w)) + line(d, gid("foil", c), w * 0.76)) + line(d, "#ffffff", w * 0.2, up(w, 0.2) + " opacity=\"0.8\"")
        case "metal-chain":
            return (line(d, c[2], w * 0.95, (((" stroke-dasharray=\"" + n(w * 1.2)) + " ") + n(w * 0.55)) + "\"") + line(d, c[3], w * 0.5, (((" stroke-dasharray=\"" + n(w * 1.2)) + " ") + n(w * 0.55)) + "\"")) + line(d, "#ffffff", w * 0.15, (((((" stroke-dasharray=\"" + n(w * 0.7)) + " ") + n(w * 1.05)) + "\"") + up(w, 0.2)) + " opacity=\"0.7\"")
        case "metal-wire":
            return (line(d, c[2], w * 0.5) + line(d, c[1], w * 0.32)) + line(d, "#ffffff", w * 0.12, up(w, 0.08) + " opacity=\"0.8\"")
        case "metal-rivet":
            return (((lg("rivet", c, [c[3], c[1], c[3]], 60) + line(d, c[2], w, " stroke-linecap=\"butt\"")) + line(d, gid("rivet", c), w * 0.8, " stroke-linecap=\"butt\"")) + dots(d, c[2], w * 0.34, w * 1.5, w * 0.4)) + dots(d, "#ffffff", w * 0.12, w * 1.5, w * 0.4, up(w, 0.06))
        case "aero2-pearl":
            # ---- Frutiger Aero 2 and Poolside 2 (after the gallery's styles of the same names) ----
            # Glossy Pearl: a white pearl tinted with the color, a white ring, a color glow below and a bright gloss
            return (((((line(d, c[1], w * 1.5, " opacity=\"0.3\" filter=\"url(#ank-glow-in)\"") + line(d, "rgba(255,255,255,0.7)", w * 1.16)) + line(d, mix(c[1], 0.45), w)) + line(d, mix(c[1], 0.7), w * 0.9)) + line(d, "#ffffff", w * 0.5, " opacity=\"0.85\"")) + line(d, c[1], w * 0.3, (" transform=\"translate(0 " + (w * 0.26).toFixed(2)) + ")\" opacity=\"0.5\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.42, up(w, 0.2) + " opacity=\"0.95\"")
        case "aero2-vista":
            # Vista Glow: a deep glassy tube, a faint sheen over its top half and a glow rising from the bottom
            return (((line(d, dark(c[1], 0.6), w * 1.06) + line(d, dark(c[1], 0.35), w)) + line(d, c[1], w * 0.6, " opacity=\"0.7\"")) + line(d, mix(c[1], 0.55), w * 0.42, (" transform=\"translate(0 " + (w * 0.2).toFixed(2)) + ")\" opacity=\"0.85\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.46, up(w, 0.24) + " opacity=\"0.22\"")
        case "aero2-brackets":
            # Gel Brackets: a pale body between two glossy gel caps (each cap a set length, whatever the stroke's length)
            return ((line(d, mix(c[1], 0.5), w * 1.08) + line(d, mix(c[1], 0.9), w)) + caps(d, c[1], w, w * 1.1, "")) + caps(d, "#ffffff", w * 0.36, w * 0.75, up(w, 0.2) + " opacity=\"0.85\"", w * 0.15)
        case "aero2-rings":
            js(r"""{ // Ring Wallpaper: a run from deep to bright color, scattered with white rings
                const id = 'ank-rings-' + c[0];
                return lg('ringrun', c, [dark(c[1], 0.3), c[1], mix(c[1], 0.25)], 70) +
                    '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="44" height="30"><g fill="none" stroke="#ffffff">' +
                    '<circle cx="5" cy="8" r="4" stroke-width="1" stroke-opacity="0.4"/><circle cx="17" cy="22" r="5" stroke-width="1" stroke-opacity="0.35"/>' +
                    '<circle cx="29" cy="7" r="3" stroke-width="1" stroke-opacity="0.4"/><circle cx="39" cy="20" r="6" stroke-width="1" stroke-opacity="0.3"/></g></pattern></defs>' +
                    line(d, 'rgba(0,0,0,0.15)', w * 1.05, ' transform="translate(0 ' + (w * 0.1).toFixed(2) + ')"') + line(d, gid('ringrun', c), w) + line(d, 'url(#' + id + ')', w);
            }""")
        case "pool2-mist":
            # Mist Glow: a pale, misty band with a thin rim and a soft halo of the color
            return (line(d, c[1], w * 1.6, " opacity=\"0.45\" filter=\"url(#ank-glow-in)\"") + line(d, mix(c[1], 0.6), w * 1.06)) + line(d, mix(c[1], 0.94), w)
        case "pool2-chevron":
            js(r"""{ // Lane Chevrons: a solid band with see-through chevrons marching along it
                const id = 'ank-chev-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="10" height="12"><path d="M2 0L7 6L2 12" fill="none" stroke="#ffffff" stroke-width="2" stroke-opacity="0.35"/></pattern></defs>' +
                    line(d, c[1], w) + line(d, 'url(#' + id + ')', w);
            }""")
        case "pool2-outline":
            js(r"""{ // Outline Pill: just the outline, see-through in the middle (a mask cuts the inside out)
                const id = 'ank-out-' + (++maskN);
                return '<defs><mask id="' + id + '" maskUnits="userSpaceOnUse" x="-4000" y="-4000" width="12000" height="40000">' + line(d, '#ffffff', w) + line(d, '#000000', w * 0.7) + '</mask></defs>' +
                    line(d, c[1], w, ' mask="url(#' + id + ')"');
            }""")
        case "pool2-deck":
            js(r"""{ // Diagonal Deck: slanted deck planks in tints of the color, over a solid edge along the bottom
                const id = 'ank-deck-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="7" height="7" patternTransform="rotate(55)">' +
                    '<rect width="7" height="7" fill="' + mix(c[1], 0.6) + '"/><rect x="6" width="1" height="7" fill="' + mix(c[1], 0.3) + '"/></pattern></defs>' +
                    line(d, 'url(#' + id + ')', w) + line(d, c[1], w * 0.2, ' transform="translate(0 ' + (w * 0.46).toFixed(2) + ')"');
            }""")
        case "aero3-jelly":
            # ---- Frutiger Aero 3, Poolside 3, Frutiger Aero 4 and Poolside 4 (after the gallery's styles of the same names) ----
            # Jelly Tube: a fat translucent jelly, a bright core, a gloss on top and glints
            return (((line(d, dark(c[1], 0.3), w * 1.04, " opacity=\"0.85\"") + line(d, c[1], w * 0.86, " opacity=\"0.9\"")) + line(d, mix(c[1], 0.5), w * 0.46, (" transform=\"translate(0 " + (w * 0.12).toFixed(2)) + ")\" opacity=\"0.7\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.22, up(w, 0.24) + " opacity=\"0.8\"")) + dots(d, "#ffffff", w * 0.14, w * 2.4, w * 0.5, (((" transform=\"translate(" + ((-w) * 0.12).toFixed(2)) + " ") + (w * 0.1).toFixed(2)) + ")\" opacity=\"0.8\"")
        case "aero3-silver":
            # Silver Chrome Pill: brushed chrome from bright to dark, tinted with the color, in a thin edge of the color
            return ((line(d, c[2], w * 1.06) + bands(d, w, 0, 1, "#f7f9fb", "#6f7c88", 10)) + bands(d, w * 0.9, 0.5, 1, mix(c[1], 0.7), c[1], 6)) + line(d, "#ffffff", w * 0.14, up(w, 0.28) + " opacity=\"0.9\"")
        case "aero3-ribbons":
            # Twisted Ribbons: two ribbons of the color crossing over each other along the stroke
            return ((line(d, c[2], w) + line(d, c[1], w * 0.82, (((" stroke-linecap=\"butt\" stroke-dasharray=\"" + n(w * 1.5)) + " ") + n(w * 1.5)) + "\"")) + line(d, c[3], w * 0.82, (((((" stroke-linecap=\"butt\" stroke-dasharray=\"" + n(w * 1.5)) + " ") + n(w * 1.5)) + "\" stroke-dashoffset=\"") + n(w * 1.5)) + "\"")) + line(d, "#ffffff", w * 0.18, up(w, 0.22) + " opacity=\"0.5\"")
        case "aero3-streak":
            # Light Streak: a hot white core inside a soft colored glow
            return ((line(d, c[1], w * 3.4, " opacity=\"0.55\" filter=\"url(#ank-glow)\"") + line(d, c[1], w * 1.6, " opacity=\"0.85\"")) + line(d, mix(c[1], 0.6), w * 0.9)) + line(d, "#ffffff", w * 0.4)
        case "pool3-glitter":
            # Glitter Water: a water-colored band flecked with white glitter
            return ((((line(d, c[2], w) + line(d, c[1], w * 0.86)) + line(d, mix(c[1], 0.4), w * 0.3, up(w, 0.18) + " opacity=\"0.6\"")) + dots(d, "#ffffff", w * 0.12, w * 0.8, 0, " opacity=\"0.9\"")) + dots(d, mix(c[1], 0.8), w * 0.09, w * 1.1, w * 0.45, (" transform=\"translate(0 " + (w * 0.2).toFixed(2)) + ")\"")) + dots(d, "#ffffff", w * 0.07, w * 1.3, w * 0.7, (" transform=\"translate(0 " + ((-w) * 0.22).toFixed(2)) + ")\" opacity=\"0.8\"")
        case "pool3-dapple":
            # Sun Dapples: the color with soft pools of sunlight floating over it
            return ((line(d, c[1], w) + dots(d, "rgba(255,255,255,0.38)", w * 0.62, w * 1.7, 0, " filter=\"url(#ank-glow-in)\"")) + dots(d, "rgba(255,255,255,0.3)", w * 0.4, w * 1.7, w * 0.85, (" transform=\"translate(0 " + (w * 0.15).toFixed(2)) + ")\" filter=\"url(#ank-glow-in)\"")) + line(d, c[2], w * 0.12, (" transform=\"translate(0 " + (w * 0.46).toFixed(2)) + ")\" opacity=\"0.6\"")
        case "pool3-checker":
            js(r"""{ // Checker Border: a checkerboard of the color and white, like pool-edge tile
                const id = 'ank-chk-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="12" height="12"><rect width="12" height="12" fill="#ffffff"/><rect width="6" height="6" fill="' + c[1] + '"/><rect x="6" y="6" width="6" height="6" fill="' + c[1] + '"/></pattern></defs>' +
                    line(d, c[2], w * 1.12, ' stroke-linecap="butt"') + line(d, 'url(#' + id + ')', w * 0.88, ' stroke-linecap="butt"');
            }""")
        case "pool3-ombre":
            # Pool Ombre: from pale at the top of the stroke to deep at the bottom, with a bright shine
            return (line(d, c[2], w * 1.04) + bands(d, w, 0, 1, mix(c[1], 0.7), dark(c[1], 0.25), 12)) + line(d, "#ffffff", w * 0.16, up(w, 0.26) + " opacity=\"0.7\"")
        case "aero4-peek":
            # Peek Panel: clear Aero glass: a white rim, a faint tint, a diagonal gloss
            return (((line(d, c[2], w * 1.1, " opacity=\"0.7\"") + line(d, "rgba(255,255,255,0.92)", w)) + line(d, c[1], w * 0.88, " opacity=\"0.32\"")) + line(d, "#ffffff", w * 0.36, up(w, 0.2) + " opacity=\"0.55\"")) + line(d, c[1], w * 0.26, (" transform=\"translate(0 " + (w * 0.24).toFixed(2)) + ")\" opacity=\"0.35\" filter=\"url(#ank-glow-in)\"")
        case "aero4-trio":
            # Bubble Trio: bubbles in threes (big, middle, small) drifting along the stroke
            return (((((dots(d, c[2], w * 0.96, w * 3.4, 0) + dots(d, c[1], w * 0.78, w * 3.4, 0)) + dots(d, c[2], w * 0.66, w * 3.4, w * 1.15)) + dots(d, c[1], w * 0.5, w * 3.4, w * 1.15)) + dots(d, c[2], w * 0.44, w * 3.4, w * 2.1)) + dots(d, c[3], w * 0.32, w * 3.4, w * 2.1)) + dots(d, "#ffffff", w * 0.26, w * 3.4, 0, (((" transform=\"translate(" + ((-w) * 0.16).toFixed(2)) + " ") + ((-w) * 0.16).toFixed(2)) + ")\"")
        case "aero4-glow":
            # Glow Tube: a glass tube lit from inside, with a halo
            return (((line(d, c[1], w * 3, " opacity=\"0.45\" filter=\"url(#ank-glow)\"") + line(d, c[2], w * 1.1)) + line(d, c[1], w * 0.86)) + line(d, mix(c[1], 0.55), w * 0.5)) + line(d, "#ffffff", w * 0.24, up(w, 0.2) + " opacity=\"0.85\"")
        case "aero4-aurora":
            js(r"""{ // Aurora Bar: a ribbon that shifts from the color to white and back along its length
                return lg('aur4', c, [c[1], mix(c[1], 0.55), '#ffffff', mix(c[1], 0.45), c[1]], 110) + line(d, 'rgba(0,0,0,0.12)', w * 1.06, ' transform="translate(0 ' + (w * 0.08).toFixed(2) + ')"') +
                    line(d, c[2], w) + line(d, gid('aur4', c), w * 0.84) + line(d, '#ffffff', w * 0.22, up(w, 0.22) + ' opacity="0.6"');
            }""")
        case "pool4-wavelet":
            # Wavelet Edge: a water band with a row of little scallops along its bottom edge
            return ((lg("wvl", c, [c[3], c[1], c[2]]) + line(d, gid("wvl", c), w * 0.9)) + dots(d, "#ffffff", w * 0.3, w * 0.52, 0, (" transform=\"translate(0 " + (w * 0.4).toFixed(2)) + ")\" opacity=\"0.92\"")) + line(d, "#ffffff", w * 0.12, up(w, 0.22) + " opacity=\"0.6\"")
        case "pool4-current":
            js(r"""{ // Current Lines: a solid band with pale lines streaming along it
                const id = 'ank-cur-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="9" height="9" patternTransform="rotate(100)"><rect width="9" height="9" fill="' + c[1] + '"/><rect width="1.4" height="9" fill="#ffffff" fill-opacity="0.32"/></pattern></defs>' +
                    line(d, c[2], w * 1.06) + line(d, 'url(#' + id + ')', w * 0.9);
            }""")
        case "pool4-gloss":
            # Wet Gloss: a glossy band with a wet white sheen across its top half
            return (((line(d, "rgba(0,0,0,0.12)", w * 1.04, (" transform=\"translate(0 " + (w * 0.08).toFixed(2)) + ")\"") + line(d, c[2], w)) + line(d, c[1], w * 0.86)) + line(d, mix(c[1], 0.5), w * 0.28, (" transform=\"translate(0 " + (w * 0.2).toFixed(2)) + ")\" opacity=\"0.7\" filter=\"url(#ank-glow-in)\"")) + line(d, "#ffffff", w * 0.44, up(w, 0.2) + " opacity=\"0.55\"")
        case "pool4-tape":
            js(r"""{ // Caution Tape: slanted stripes of the color and its deep shade
                const id = 'ank-tape-' + c[0];
                return '<defs><pattern id="' + id + '" patternUnits="userSpaceOnUse" width="14" height="14" patternTransform="rotate(-45)"><rect width="14" height="14" fill="' + c[1] + '"/><rect width="7" height="14" fill="' + dark(c[2], 0.45) + '"/></pattern></defs>' +
                    line(d, dark(c[2], 0.5), w * 1.06, ' stroke-linecap="butt"') + line(d, 'url(#' + id + ')', w * 0.9, ' stroke-linecap="butt"');
            }""")
        case "aero":
            # ---- the first themed inks (fixed colors), still drawn in notes that use them ----
            # Frutiger Aero: a glossy sky-to-grass glass tube with bubbles drifting along it
            return (((line(d, "#0369a1", w) + line(d, "url(#ank-t-aero)", w * 0.72)) + line(d, "#ffffff", w * 0.22, up(w, 0.2) + " opacity=\"0.7\"")) + line(d, "#ffffff", w * 0.3, (" stroke-dasharray=\"0 " + (w * 2.2).toFixed(1)) + "\" opacity=\"0.85\"")) + line(d, "#e0f7ff", w * 0.16, (((((" stroke-dasharray=\"0 " + (w * 1.6).toFixed(1)) + "\" stroke-dashoffset=\"") + (w * 0.9).toFixed(1)) + "\" transform=\"translate(0 ") + (w * 0.18).toFixed(2)) + ")\" opacity=\"0.9\"")
        case "pool":
            # Poolside: clear aqua water with light dancing across it, edged in pool tile
            return (((line(d, "#ffffff", w * 1.08, " opacity=\"0.9\"") + line(d, "#0891b2", w)) + line(d, "url(#ank-t-pool)", w * 0.8)) + line(d, "#ffffff", w * 0.12, (((((" stroke-dasharray=\"" + (w * 0.9).toFixed(1)) + " ") + (w * 0.7).toFixed(1)) + "\" transform=\"translate(0 ") + ((-w) * 0.15).toFixed(2)) + ")\" opacity=\"0.75\"")) + line(d, "#ecfeff", w * 0.08, (((((((" stroke-dasharray=\"" + (w * 0.5).toFixed(1)) + " ") + (w * 1.1).toFixed(1)) + "\" stroke-dashoffset=\"") + (w * 0.6).toFixed(1)) + "\" transform=\"translate(0 ") + (w * 0.18).toFixed(2)) + ")\" opacity=\"0.65\"")
        case "vapor":
            # Vaporwave: a sunset glow running pink to purple to cyan
            return (line(d, "url(#ank-t-vapor)", w * 4.5, " opacity=\"0.7\" filter=\"url(#ank-glow)\"") + line(d, "url(#ank-t-vapor)", w * 1.6)) + line(d, "#ffffff", w * 0.4, " opacity=\"0.8\"")
        case "mint":
            # Peppermint: a candy stripe with a shine
            return ((line(d, "#b91c1c", w * 1.06) + line(d, "#ffffff", w * 0.88)) + line(d, "#ef4444", w * 0.88, (((" stroke-linecap=\"butt\" stroke-dasharray=\"" + (w * 0.7).toFixed(1)) + " ") + (w * 0.7).toFixed(1)) + "\"")) + line(d, "#ffffff", w * 0.2, up(w, 0.2) + " opacity=\"0.6\"")
        case "galaxy":
            # Galaxy: deep space with drifting sparkles
            return ((line(d, "#1e1b4b", w) + line(d, "url(#ank-t-galaxy)", w * 0.78)) + line(d, "#ffffff", w * 0.18, (((" stroke-dasharray=\"0 " + (w * 1.7).toFixed(1)) + "\" transform=\"translate(0 ") + ((-w) * 0.15).toFixed(2)) + ")\"")) + line(d, "#fde68a", w * 0.12, (((((" stroke-dasharray=\"0 " + (w * 2.6).toFixed(1)) + "\" stroke-dashoffset=\"") + (w * 1.1).toFixed(1)) + "\" transform=\"translate(0 ") + (w * 0.2).toFixed(2)) + ")\"")
        case "rainbow":
            return line(d, "url(#ank-t-rainbow)", w) + line(d, "#ffffff", w * 0.22, up(w, 0.2) + " opacity=\"0.5\"")
        case "lava":
            # Lava: molten color with a hot glow and cooling crust
            return ((line(d, "#f97316", w * 3.2, " opacity=\"0.55\" filter=\"url(#ank-glow)\"") + line(d, "#7f1d1d", w)) + line(d, "url(#ank-t-lava)", w * 0.7)) + line(d, "#450a0a", w * 0.3, (((" stroke-dasharray=\"" + (w * 0.4).toFixed(1)) + " ") + (w * 1.6).toFixed(1)) + "\" opacity=\"0.55\"")
        case "gold":
            # Gold Foil: shining metal
            return (line(d, "#92400e", w) + line(d, "url(#ank-t-gold)", w * 0.76)) + line(d, "#fffbeb", w * 0.2, up(w, 0.2) + " opacity=\"0.8\"")
    return ""
def grad(id, stops, span):
    const n = stops.length - 1
    return ((((((("<linearGradient id=\"ank-t-" + id) + "\" gradientUnits=\"userSpaceOnUse\" x1=\"0\" y1=\"0\" x2=\"") + (span or 140)) + "\" y2=\"") + Math.round((span or 140) * 0.35)) + "\" spreadMethod=\"reflect\">") + stops.map(lambda c, i: ((("<stop offset=\"" + (i / n).toFixed(3)) + "\" stop-color=\"") + c) + "\"/>").join("")) + "</linearGradient>"
# (the filters cover a fixed, roomy area: measured from a nearly straight stroke's own box, a glow would be clipped flat)
DEFS = (((((((((("<defs><filter id=\"ank-glow\" filterUnits=\"userSpaceOnUse\" x=\"-4000\" y=\"-4000\" width=\"12000\" height=\"40000\"><feGaussianBlur stdDeviation=\"5\"/></filter>" + "<filter id=\"ank-glow-in\" filterUnits=\"userSpaceOnUse\" x=\"-4000\" y=\"-4000\" width=\"12000\" height=\"40000\"><feGaussianBlur stdDeviation=\"2\"/></filter>") + "<filter id=\"ank-wax\" filterUnits=\"userSpaceOnUse\" x=\"-4000\" y=\"-4000\" width=\"12000\" height=\"40000\"><feTurbulence type=\"fractalNoise\" baseFrequency=\"0.9\" numOctaves=\"2\" seed=\"7\" result=\"n\"/>") + "<feDisplacementMap in=\"SourceGraphic\" in2=\"n\" scale=\"2.4\"/></filter>") + grad("aero", ["#38bdf8", "#7dd3fc", "#4ade80", "#a7f3d0"])) + grad("pool", ["#22d3ee", "#67e8f9", "#06b6d4", "#a5f3fc"])) + grad("vapor", ["#ff4fd8", "#a855f7", "#22d3ee"])) + grad("galaxy", ["#4c1d95", "#7c3aed", "#1e3a8a", "#db2777"])) + grad("rainbow", ["#ef4444", "#f97316", "#facc15", "#22c55e", "#06b6d4", "#3b82f6", "#a855f7"], 240)) + grad("lava", ["#f97316", "#facc15", "#ef4444"])) + grad("gold", ["#fde68a", "#b45309", "#fef3c7", "#d97706"], 90)) + "</defs>"
# a stroke from a saved note or a file is checked before it is drawn: a known ink and color, a sane width, a path of plain numbers
def clean(list):
    return (list if Array.isArray(list) else []).filter(lambda s: ((s and ((typeof(s.d)) == "string")) and regex("^[MLQl0-9 .\\-]+$", "").test(s.d)) and (s.d.length < 200000)).map(lambda s: {"t": s.t if BASE[s.t] else "pen", "c": colorName(s.c), "w": Math.max(0.5, Math.min(60, parseFloat(s.w) or 4)), "d": s.d})
def strokesOf(layer):
    try:
        return clean(JSON.parse(layer.getAttribute("data-ink") or "[]"))
    except Exception as e:
        return []
def paint(layer, strokes):
    layer.setAttribute("data-ink", JSON.stringify(strokes))
    layer.innerHTML = DEFS + strokes.map(lambda s, i: ((("<g class=\"ank-stroke\" data-i=\"" + i) + "\">") + strokeSvg(s)) + "</g>").join("")
# the layer's markup for a list of strokes (keydown-doc.js uses this to open @@ink from .kd files)
def layerHtml(strokes, paper):
    list = clean(strokes)
    return (((((((("<svg class=\"an-ink-layer\" xmlns=\"" + NS) + "\" contenteditable=\"false\" aria-hidden=\"true\"") + (((" data-paper=\"" + paper) + "\"") if (paper and regex("^[a-z]+:[a-z]+$", "").test(paper)) else "")) + " data-ink=\"") + esc(JSON.stringify(list))) + "\">") + DEFS) + list.map(lambda s, i: ((("<g class=\"ank-stroke\" data-i=\"" + i) + "\">") + strokeSvg(s)) + "</g>").join("")) + "</svg>"
# ---------- the layer in the note ----------
# the page being drawn on: Bitbook's note, or any element handed to start() (Keydown.js editors, KeydownBox...)
target = None
onStop = None
toLocal = None
ed = lambda: target or document.getElementById("wysiwyg-canvas")
def fit(layer):
    c = ed()
    if (not c) or (not layer):
        return
    layer.setAttribute("width", Math.max(c.scrollWidth, c.clientWidth))
    layer.setAttribute("height", Math.max(c.scrollHeight, c.clientHeight))
# the note's layer, right inside the note (made when first needed; it is absolutely positioned, so where it sits does not matter)
def layerOf(make):
    c = ed()
    if not c:
        return None
    layer = Array.from(c.querySelectorAll("svg.an-ink-layer")).find(lambda l: not l.closest(".bl-view")) or None
    if (not layer) and (not make):
        return None
    if not layer:
        const t = document.createElement("template")
        t.innerHTML = layerHtml([])
        layer = t.content.firstChild
    if not c.contains(layer):
        c.appendChild(layer)
    fit(layer)
    return layer
# notes opened, switched to, or loaded from .kd: draw their strokes again, and keep the layer the right size
tidyQueued = 0
def tidy():
    clearTimeout(tidyQueued)
    @arrow
    def _cbow3h_15():
        c = ed()
        if not c:
            return
        # (a drawing on a playing BitLang program's page belongs to the program: it stays where the program put it)
        all = Array.from(c.querySelectorAll("svg.an-ink-layer")).filter(lambda l: not l.closest(".bl-view"))
        @arrow
        def _cbow3h_16(l, i):
            if i > 0:
                paint(all[0], strokesOf(all[0]).concat(strokesOf(l)))
                l.remove()
        all.forEach(_cbow3h_16)
        layer = all[0]
        if not layer:
            return
        if (not layer.querySelector(".ank-stroke")) and strokesOf(layer).length:
            paint(layer, strokesOf(layer))
        holder0 = layer.parentNode
        wrapped = ((holder0 and (holder0 != c)) and (holder0.parentNode == c)) and (holder0.children.length == 1)
        if (layer.parentNode != c) and (not wrapped):
            const holder = layer.parentNode
            c.appendChild(layer)
            if (((holder != c) and holder) and (not holder.textContent.trim())) and (not holder.querySelector("img, svg, input")):
                holder.remove()
        fit(layer)
    tidyQueued = setTimeout(_cbow3h_15, 80)
def saved():
    c = ed()
    if not c:
        return
    c.dispatchEvent(new Event("input", {"bubbles": True}))
    try:
        if (typeof(autoSaveCanvasContent)) == "function":
            autoSaveCanvasContent()
    except Exception as e:
        pass
# ---------- the Annotate bar and drawing ----------
CSS = "\n#wysiwyg-canvas, .ank-target { position: relative; }\nsvg.an-ink-layer { position: absolute; left: 0; top: 0; overflow: visible; pointer-events: none; z-index: 5; }\nbody.ank-on svg.an-ink-layer { pointer-events: auto; cursor: crosshair; touch-action: none; }\nbody.ank-on.ank-erase svg.an-ink-layer { cursor: cell; }\nbody.ank-on #wysiwyg-canvas, body.ank-on .ank-target { user-select: none; -webkit-user-select: none; }\n.ank-bar { position: fixed; z-index: 2147483600; left: 50%; bottom: calc(44px + env(safe-area-inset-bottom, 0px)); transform: translateX(-50%); display: flex; flex-wrap: wrap; align-items: center; justify-content: center; gap: 6px 10px;\n  max-width: calc(100vw - 16px); box-sizing: border-box; padding: 8px 12px; border-radius: 16px; font: 600 12px system-ui, sans-serif; color: #3b0764;\n  background: linear-gradient(180deg, rgba(255,255,255,0.97), rgba(243,232,255,0.95)); border: 1px solid rgba(147,51,234,0.35); box-shadow: 0 10px 30px rgba(59,7,100,0.25); }\n.ank-bar[hidden] { display: none; }\n.ank-title { font-weight: 800; font-size: 13px; color: #7e22ce; }\n.ank-group { display: flex; flex-wrap: wrap; gap: 4px; align-items: center; }\n.ank-sep { width: 1px; align-self: stretch; background: rgba(147,51,234,0.25); }\n.ank-btn { border: 1px solid transparent; background: transparent; border-radius: 9px; padding: 3px 7px; cursor: pointer; color: inherit; font: inherit; display: inline-flex; align-items: center; gap: 4px; }\n.ank-btn:hover { background: rgba(216,180,254,0.45); }\n.ank-btn.on { background: #fff; border-color: #a855f7; box-shadow: 0 1px 4px rgba(147,51,234,0.3); }\n.ank-btn svg { width: 34px; height: 16px; overflow: visible; }\n.ank-sw { width: 20px; height: 20px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 0 0 1px rgba(0,0,0,0.2); cursor: pointer; padding: 0; }\n.ank-sw.on { box-shadow: 0 0 0 2px #7e22ce; }\n.ank-themes-btn { border-color: rgba(147,51,234,0.35); background: linear-gradient(180deg, #fff, #f3e8ff); }\n.ank-themes { position: absolute; left: 50%; bottom: calc(100% + 8px); transform: translateX(-50%); display: flex; flex-direction: column; gap: 8px;\n  width: min(560px, calc(100vw - 24px)); box-sizing: border-box; padding: 8px; border-radius: 14px; background: linear-gradient(180deg, #ffffff, #faf5ff);\n  border: 1px solid rgba(147,51,234,0.35); box-shadow: 0 10px 30px rgba(59,7,100,0.25); }\n.ank-packs { display: flex; flex-wrap: wrap; gap: 4px; justify-content: center; }\n.ank-pack { border: 1px solid rgba(147,51,234,0.3); background: #fff; color: #6b21a8; border-radius: 999px; padding: 4px 11px; font: 700 12px system-ui, sans-serif; cursor: pointer; }\n.ank-pack:hover { background: #f3e8ff; }\n.ank-pack.on { color: #fff; border-color: #7e22ce; background: linear-gradient(180deg, #d8b4fe, #9333ea); }\n.ank-styles { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 4px; }\n.ank-pack-note { text-align: center; font-size: 11px; color: #6b21a8; opacity: 0.8; }\n.ank-theme { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 6px 4px; border-radius: 10px; border: 1px solid transparent; background: transparent; cursor: pointer; font: inherit; color: inherit; }\n.ank-theme svg { width: 100%; max-width: 92px; height: 34px; overflow: visible; }\n.ank-theme:hover { background: rgba(216,180,254,0.35); }\n.ank-theme.on { border-color: #a855f7; background: #fff; }\n@media (max-width: 520px) { .ank-styles { grid-template-columns: repeat(2, minmax(0, 1fr)); } }\n.ank-done { background: linear-gradient(180deg, #d8b4fe, #9333ea); color: #fff; border-color: #7e22ce; text-shadow: 0 1px 1px rgba(0,0,0,0.3); }\n.ank-done:hover { background: linear-gradient(180deg, #e9d5ff, #a855f7); }\n"
bar = None
on = False
ink = "gel"
color = "red"
size = "m"
erasing = False
undo = []
themesOpen = False
pack = "aero"
redo = []
# every change to the drawing goes through pushU, so a new change forgets what Redo could bring back
@arrow
def _cbow3h_17(list):
    undo.push(list)
    redo.length = 0
pushU = _cbow3h_17
def preview(t):
    s = {"t": t, "c": color, "w": BASE[t] * (0.7 if (t == "marker") else 1), "d": "M3 11Q10 3 17 8T31 6"}
    return (("<svg viewBox=\"0 0 34 16\" aria-hidden=\"true\">" + DEFS) + strokeSvg(s)) + "</svg>"
def buildBar():
    if bar:
        return bar
    bar = document.createElement("div")
    bar.className = "ank-bar"
    bar.hidden = True
    bar.setAttribute("role", "toolbar")
    bar.setAttribute("aria-label", "Annotate")
    document.body.appendChild(bar)
    @arrow
    def _cbow3h_18(e):
        if e.target.closest("button"):
            e.preventDefault()
    bar.addEventListener("mousedown", _cbow3h_18)
    @arrow
    def _cbow3h_19(e):
        b = e.target.closest("button")
        if not b:
            return
        if b.dataset.act == "themes":
            themesOpen = not themesOpen
            # opening the menu shows the pack of the style you are using (after that, the tabs switch freely)
            if themesOpen and STYLE_NAME[ink]:
                pack = STYLE_NAME[ink][2]
            render()
            return
        if b.dataset.pack:
            pack = b.dataset.pack
            render()
            return
        if b.dataset.ink:
            ink = b.dataset.ink
            erasing = False
            themesOpen = False
        elif b.dataset.color:
            color = b.dataset.color
            erasing = False
        elif b.dataset.size:
            size = b.dataset.size
        elif b.dataset.act == "erase":
            erasing = not erasing
        elif b.dataset.act == "undo":
            undoInk()
        elif b.dataset.act == "redo":
            redoInk()
        elif b.dataset.act == "clear":
            const layer = layerOf(False)
            if layer and strokesOf(layer).length:
                pushU(strokesOf(layer))
                paint(layer, [])
                saved()
        elif b.dataset.act == "done":
            stop()
            return
        render()
    bar.addEventListener("click", _cbow3h_19)
    return bar
def render():
    document.body.classList.toggle("ank-erase", erasing)
    style = STYLE_NAME[ink]
    const cur = PACKS.find(lambda pk: pk[0] == pack) or PACKS[0]
    bar.innerHTML = ((((((((((((((((((((((("<span class=\"ank-title\">Annotate</span>" + "<span class=\"ank-group\" aria-label=\"Ink\">") + INKS.map(lambda k: (((((((("<button type=\"button\" class=\"ank-btn" + (" on" if ((k[0] == ink) and (not erasing)) else "")) + "\" data-ink=\"") + k[0]) + "\" title=\"") + k[1]) + "\">") + preview(k[0])) + k[1]) + "</button>").join("")) + "<button type=\"button\" class=\"ank-btn ank-themes-btn") + (" on" if (style and (not erasing)) else "")) + "\" data-act=\"themes\" aria-expanded=\"") + themesOpen) + "\" title=\"Theme Packs: sets of ink styles, in any color\">") + ((preview(ink) + style[1]) if style else "🎨 Theme Packs")) + " ▾</button></span>") + (((((((("<div class=\"ank-themes\" role=\"menu\" aria-label=\"Theme Packs\">" + "<div class=\"ank-packs\">") + PACKS.map(lambda pk: ((((("<button type=\"button\" class=\"ank-pack" + (" on" if (pk[0] == cur[0]) else "")) + "\" data-pack=\"") + pk[0]) + "\">") + pk[1]) + "</button>").join("")) + "</div>") + "<div class=\"ank-styles\">") + cur[2].map(lambda st: (((((((("<button type=\"button\" role=\"menuitem\" class=\"ank-theme" + (" on" if (st[0] == ink) else "")) + "\" data-ink=\"") + st[0]) + "\"><svg viewBox=\"0 0 34 16\" aria-hidden=\"true\">") + DEFS) + strokeSvg({"t": st[0], "c": color, "w": BASE[st[0]] * 0.75, "d": "M3 11Q10 3 17 8T31 6"})) + "</svg>") + st[1]) + "</button>").join("")) + "</div>") + "<div class=\"ank-pack-note\">Every style draws in the color you pick below!</div></div>") if themesOpen else "")) + "<span class=\"ank-sep\"></span><span class=\"ank-group\" aria-label=\"Color\">") + COLORS.map(lambda c: (((((((((("<button type=\"button\" class=\"ank-sw" + (" on" if (c[0] == color) else "")) + "\" data-color=\"") + c[0]) + "\" title=\"") + c[0].charAt(0).toUpperCase()) + c[0].slice(1)) + "\" style=\"background:linear-gradient(180deg,") + c[3]) + ",") + c[1]) + ")\"></button>").join("")) + "</span>") + "<span class=\"ank-sep\"></span><span class=\"ank-group\" aria-label=\"Size\">") + SIZES.map(lambda z: ((((((("<button type=\"button\" class=\"ank-btn" + (" on" if (z[0] == size) else "")) + "\" data-size=\"") + z[0]) + "\" title=\"") + z[1]) + "\">") + z[0].toUpperCase()) + "</button>").join("")) + "</span>") + "<span class=\"ank-sep\"></span><span class=\"ank-group\">") + "<button type=\"button\" class=\"ank-btn") + (" on" if erasing else "")) + "\" data-act=\"erase\" title=\"Eraser: drag over a stroke to remove it\">Eraser</button>") + "<button type=\"button\" class=\"ank-btn\" data-act=\"undo\" title=\"Undo the last change\">Undo</button>") + "<button type=\"button\" class=\"ank-btn\" data-act=\"redo\" title=\"Bring back what you undid\">Redo</button>") + "<button type=\"button\" class=\"ank-btn\" data-act=\"clear\" title=\"Remove every drawing from this note\">Clear</button>") + "<button type=\"button\" class=\"ank-btn ank-done\" data-act=\"done\" title=\"Back to typing (Esc)\">Done</button></span>"
# start(): draw on Bitbook's note; start(element, { onStop }) draws on that element instead (onStop runs when you press Done)
def start(el, opts):
    if on:
        stop()
    if window.GoodNotes:
        window.GoodNotes.started()
    # (a different page starts its own undo list)
    if el and (el.nodeType == 1):
        if el != start.last:
            undo = []
        start.last = el
        target = el
        el.classList.add("ank-target")
    onStop = opts.onStop if (opts and ((typeof(opts.onStop)) == "function")) else None
    # (opts.toLocal(event) -> [x, y] in the page's own pixels, for a page that is zoomed or scaled)
    toLocal = opts.toLocal if (opts and ((typeof(opts.toLocal)) == "function")) else None
    if not ed():
        return
    buildBar()
    on = True
    render()
    bar.hidden = False
    document.body.classList.add("ank-on")
    layerOf(True)
    try:
        document.activeElement and document.activeElement.blur()
    except Exception as e:
        pass
    try:
        if window.OfficeShell:
            window.OfficeShell.toast("Annotate: draw on the note! Pick an ink and a color, then press Done (or Esc) to type again!")
    except Exception as e:
        pass
def stop():
    on = False
    erasing = False
    if bar:
        bar.hidden = True
    document.body.classList.remove("ank-on", "ank-erase")
    layer = layerOf(False)
    # an empty layer leaves the note
    if (layer and (not strokesOf(layer).length)) and (not layer.getAttribute("data-paper")):
        layer.remove()
        saved()
    done = onStop
    if window.GoodNotes:
        window.GoodNotes.stopped()
    target = None
    onStop = None
    toLocal = None
    if done:
        try:
            done()
        except Exception as e:
            pass
# drawing: points are smoothed as they come, so the line flows
cur = None
# (a zoomed page, like Amber's slide, is drawn bigger than its own size: points are scaled back to the page's own pixels)
def local_(layer, e):
    if toLocal:
        try:
            const p = toLocal(e)
            if p:
                return p
        except Exception as err:
            pass
    r = layer.getBoundingClientRect()
    sx = (r.width / (parseFloat(layer.getAttribute("width")) or r.width)) or 1
    sy = (r.height / (parseFloat(layer.getAttribute("height")) or r.height)) or 1
    return [(e.clientX - r.left) / sx, (e.clientY - r.top) / sy]
def eraseAt(layer, e):
    hits = document.elementsFromPoint(e.clientX, e.clientY)
    g = hits.map(lambda h: h.closest and h.closest("g.ank-stroke")).find(lambda x: x and layer.contains(x))
    if not g:
        return
    list = strokesOf(layer)
    pushU(list.slice())
    list.splice(+g.getAttribute("data-i"), 1)
    paint(layer, list)
    saved()
@arrow
def _cbow3h_20(e):
    if (not on) or (e.button > 0):
        return
    layer = layerOf(False)
    if (not layer) or (not ((e.target == layer) or layer.contains(e.target))):
        return
    e.preventDefault()
    if window.GoodNotes and window.GoodNotes.down(e, layer):
        return
    if erasing:
        cur = {"erase": True}
        eraseAt(layer, e)
        return
    p = local_(layer, e)
    cur = {"layer": layer, "pts": [p], "last": p, "t": Date.now(), "s": {"t": ink, "c": color, "w": Math.round((BASE[ink] * SIZES.find(lambda z: z[0] == size)[2]) * 10) / 10, "d": ""}}
    cur.g = document.createElementNS(NS, "g")
    cur.g.setAttribute("class", "ank-stroke ank-live")
    layer.appendChild(cur.g)
    try:
        layer.setPointerCapture(e.pointerId)
    except Exception as err:
        pass
document.addEventListener("pointerdown", _cbow3h_20, True)
@arrow
def _cbow3h_21(e):
    if (not on) or (not cur):
        return
    layer = layerOf(False)
    if cur.erase:
        if e.buttons:
            eraseAt(layer, e)
        return
    raw = local_(cur.layer, e)
    # smoothing: each new point moves only part of the way toward the pointer
    k = 0.45
    p = [cur.last[0] + ((raw[0] - cur.last[0]) * k), cur.last[1] + ((raw[1] - cur.last[1]) * k)]
    if Math.hypot(p[0] - cur.last[0], p[1] - cur.last[1]) < 1.2:
        return
    cur.pts.push(p)
    cur.last = p
    cur.t = Date.now()
    cur.s.d = pathOf(cur.pts)
    cur.g.innerHTML = strokeSvg(cur.s)
document.addEventListener("pointermove", _cbow3h_21, True)
@arrow
def _cbow3h_22(e):
    if not cur:
        return
    if not cur.erase:
        const raw = local_(cur.layer, e)
        if cur.pts.length > 1:
            cur.pts.push(raw)
        cur.s.d = pathOf(cur.pts)
        # hold still at the end of a stroke and it turns into a clean line, circle or box (GoodNotes tools)
        const snapped = window.GoodNotes.snap(cur.pts) if (window.GoodNotes and ((Date.now() - cur.t) > 550)) else None
        if snapped:
            cur.s.d = snapped
        const list = strokesOf(cur.layer)
        pushU(list.slice())
        list.push(cur.s)
        paint(cur.layer, list)
        saved()
    cur = None
end = _cbow3h_22
document.addEventListener("pointerup", end, True)
document.addEventListener("pointercancel", end, True)
# Keys while annotating: caught on the window, before anything else sees them, so Bitbook's own undo (which
# would undo the note and drop the caret into the text) never runs, and nothing gets typed into the note
def undoInk():
    layer = layerOf(False)
    if layer and undo.length:
        redo.push(strokesOf(layer))
        paint(layer, undo.pop())
        saved()
        if window.GoodNotes:
            window.GoodNotes.changed()
def redoInk():
    layer = layerOf(False)
    if layer and redo.length:
        undo.push(strokesOf(layer))
        paint(layer, redo.pop())
        saved()
        if window.GoodNotes:
            window.GoodNotes.changed()
@arrow
def _cbow3h_23(e):
    if not on:
        return
    k = e.key
    if window.GoodNotes and window.GoodNotes.key(e):
        e.preventDefault()
        e.stopImmediatePropagation()
        return
    if k == "Escape":
        e.preventDefault()
        e.stopImmediatePropagation()
        stop()
        return
    mod = e.metaKey or e.ctrlKey
    if mod and ((((k == "z") or (k == "Z")) or (k == "y")) or (k == "Y")):
        e.preventDefault()
        e.stopImmediatePropagation()
        if ((k == "z") or (k == "Z")) and (not e.shiftKey):
            undoInk()
        else:
            redoInk()
        return
    # typing keys stay out of the note while you draw (the bar's buttons still work with the keyboard)
    if bar and bar.contains(e.target):
        return
    if (not mod) and (((((k.length == 1) or (k == "Backspace")) or (k == "Delete")) or (k == "Enter")) or (k == "Tab")):
        e.preventDefault()
        e.stopImmediatePropagation()
window.addEventListener("keydown", _cbow3h_23, True)
# undo from the Edit menu or a touch keyboard arrives as beforeinput: keep that out of the note too
@arrow
def _cbow3h_24(e):
    if not on:
        return
    e.preventDefault()
    e.stopImmediatePropagation()
    if e.inputType == "historyUndo":
        undoInk()
window.addEventListener("beforeinput", _cbow3h_24, True)
# ---------- wiring ----------
def injectCss():
    if document.getElementById("ank-css"):
        return
    st = document.createElement("style")
    st.id = "ank-css"
    st.textContent = CSS
    document.head.appendChild(st)
injectCss()
def wire():
    @arrow
    def _cbow3h_26(item):
        @arrow
        def _cbow3h_27():
            try:
                if (typeof(closeSkillsMenu)) == "function":
                    closeSkillsMenu()
            except Exception as e:
                pass
            m = document.getElementById("skills-menu-popup")
            if m:
                m.style.display = "none"
            start()
        return item.addEventListener("click", _cbow3h_27)
    document.querySelectorAll("#skills-menu-popup [data-skill=\"markup\"]").forEach(_cbow3h_26)
    c = ed()
    if c:
        @arrow
        def _cbow3h_28(recs):
            for r in recs:
                if (r.type == "childList") and (not (r.target.closest and r.target.closest("svg.an-ink-layer"))):
                    tidy()
                    return
        new MutationObserver(_cbow3h_28).observe(c, {"childList": True, "subtree": True})
        window.addEventListener("resize", lambda: fit(layerOf(False)))
        @arrow
        def _cbow3h_29():
            l = layerOf(False)
            if l:
                fit(l)
        c.addEventListener("input", _cbow3h_29)
        tidy()
# (Peeker draws with the same inks: strokeSvg draws one stroke, pathOf smooths points into a path, DEFS holds the filters)
@arrow
def _cbow3h_30(o):
    if o.color:
        color = colorName(o.color)
    if o.ink and BASE[o.ink]:
        ink = o.ink
    erasing = False
    render()
@arrow
def _cbow3h_31(v):
    erasing = not (not v)
    render()
@arrow
def _cbow3h_32():
    if bar:
        render()
window.AnnotateInk = {"start": start, "stop": stop, "isOn": lambda: on, "layerHtml": layerHtml, "strokesOf": strokesOf, "strokeSvg": lambda st: strokeSvg(clean([st])[0] or st), "pathOf": pathOf, "api": {"layerOf": layerOf, "paint": paint, "saved": saved, "pushU": pushU, "local": local_, "ed": ed, "get": lambda: {"ink": ink, "color": color, "w": Math.round((BASE[ink] * SIZES.find(lambda z: z[0] == size)[2]) * 10) / 10}, "set": _cbow3h_30, "setErase": _cbow3h_31, "isErase": lambda: erasing, "rerender": _cbow3h_32, "bar": lambda: bar}, "DEFS": DEFS, "colorName": colorName, "COLORS": COLORS, "INKS": INKS, "PACKS": PACKS, "BASE": BASE}
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", wire)
else:
    wire()
