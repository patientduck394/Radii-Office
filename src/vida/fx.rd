# radix: js wrap
# Vida, part 3: effects. A clip can carry a stack of effects (clip.fxs), applied in order to a picture of the clip, then drawn onto the frame.
# Raster effects change that picture (Chroma Key, Cutout, Glitch, Pixelate...). Two effects draw last: Shake moves the clip, and Explosion breaks it into pieces that fly out.
# fxDraw(c, clip, st, sz, paint, list) is called from the compositor (render.js) with the clip's own transform already on c.
js("'use strict'")
V = window.Vida
clamp = V.clamp
@arrow
def _cbmt01_1(h):
    n = parseInt(String(h).replace("#", "").padEnd(6, "0").slice(0, 6), 16)
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
hexRgb = _cbmt01_1
@arrow
def _cbmt01_2(a, b):
    t = ((a * 374761393) + (b * 668265263)) | 0
    js(r"""t = Math.imul(t ^ (t >>> 13), 1274126177);""")
    js(r"""return (((t ^ (t >>> 16)) >>> 0) % 100000) / 100000;""")
rand = _cbmt01_2
# the same random number for the same two inputs
# icons for the effect tiles (24 grid, stroked)
Object.assign(V.ICONS, {"fx_boom": "<path d=\"M12 3l1.6 4.4L18 5.5l-1.6 4.4L21 11l-4.2 1.8L19 17l-4.5-1.6L12 21l-1.5-5.6L6 17l2.2-4.2L3 11l4.6-1.1L6 5.5l4.4 1.9z\"/>", "fx_fire": "<path d=\"M12 3c1.2 4.2 5.2 5.2 5.2 10.2A5.2 5.2 0 0 1 6.8 13c0-2.2 1.2-3.4 2.4-4.6.1 2.2 1 3.2 2.1 3.4C11.6 8.6 10.8 6 12 3z\"/>", "fx_cut": "<path d=\"M4 8c3-5 12-5 16 0s0 11-8 11S1 13 4 8z\" stroke-dasharray=\"3 2.4\"/><circle cx=\"12\" cy=\"12\" r=\"2\"/>", "fx_key": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"3\"/><path d=\"M3 14l5-5 6 7 3-3 4 4\" />", "fx_glitch": "<path d=\"M3 7h12M9 12h12M3 17h10\"/><path d=\"M17 5v4M6 15v4\"/>", "fx_rgb": "<circle cx=\"9\" cy=\"10\" r=\"5\"/><circle cx=\"15\" cy=\"10\" r=\"5\"/><circle cx=\"12\" cy=\"15\" r=\"5\"/>", "fx_pix": "<rect x=\"4\" y=\"4\" width=\"7\" height=\"7\"/><rect x=\"13\" y=\"4\" width=\"7\" height=\"7\"/><rect x=\"4\" y=\"13\" width=\"7\" height=\"7\"/><rect x=\"13\" y=\"13\" width=\"7\" height=\"7\"/>", "fx_glow": "<circle cx=\"12\" cy=\"12\" r=\"4\"/><path d=\"M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2\"/>", "fx_vig": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"8\"/><rect x=\"8\" y=\"9\" width=\"8\" height=\"6\" rx=\"3\"/>", "fx_grain": "<circle cx=\"6\" cy=\"7\" r=\"1\"/><circle cx=\"12\" cy=\"5\" r=\"1\"/><circle cx=\"18\" cy=\"8\" r=\"1\"/><circle cx=\"9\" cy=\"12\" r=\"1\"/><circle cx=\"15\" cy=\"13\" r=\"1\"/><circle cx=\"5\" cy=\"17\" r=\"1\"/><circle cx=\"11\" cy=\"18\" r=\"1\"/><circle cx=\"18\" cy=\"18\" r=\"1\"/>", "fx_shake": "<path d=\"M4 9l-2 3 2 3M20 9l2 3-2 3M8 6l-1 12M12 4v16M16 6l1 12\"/>", "fx_mirror": "<path d=\"M12 3v18\" stroke-dasharray=\"2 2\"/><path d=\"M9 6L3 12l6 6zM15 6l6 6-6 6z\"/>", "fx_duo": "<circle cx=\"9\" cy=\"12\" r=\"6\"/><circle cx=\"15\" cy=\"12\" r=\"6\"/>", "fx_wave": "<path d=\"M2 9c3-4 5-4 8 0s5 4 8 0 3-3 4-2M2 16c3-4 5-4 8 0s5 4 8 0 3-3 4-2\"/>", "fx_flash": "<path d=\"M13 2L5 14h6l-1 8 9-13h-6z\"/>", "fx_shadow": "<rect x=\"4\" y=\"4\" width=\"11\" height=\"11\" rx=\"2\"/><path d=\"M9 19h10a1 1 0 0 0 1-1V8\"/>", "fx_outline": "<rect x=\"5\" y=\"5\" width=\"14\" height=\"14\" rx=\"4\"/><rect x=\"2.5\" y=\"2.5\" width=\"19\" height=\"19\" rx=\"6\" stroke-dasharray=\"2 2.5\"/>", "fx_meme": "<path d=\"M4 6h16M12 6v13M8.5 19h7\"/>", "fx_fry": "<circle cx=\"12\" cy=\"12\" r=\"8.5\"/><circle cx=\"12\" cy=\"12\" r=\"3.4\"/><path d=\"M5 5l2 2M19 5l-2 2M5 19l2-2M19 19l-2-2\"/>", "fx_vhs": "<rect x=\"3\" y=\"6\" width=\"18\" height=\"12\" rx=\"2\"/><circle cx=\"8.5\" cy=\"12\" r=\"2\"/><circle cx=\"15.5\" cy=\"12\" r=\"2\"/><path d=\"M8.5 15.5h7\"/>", "fx_wasted": "<circle cx=\"12\" cy=\"11\" r=\"7\"/><path d=\"M9.5 20v-2.2M14.5 20v-2.2M9.5 10.5h.01M14.5 10.5h.01M11 14.2h2\"/>", "fx_trig": "<path d=\"M12 4v10\"/><circle cx=\"12\" cy=\"19\" r=\"1\"/><path d=\"M4 8l-2 4 2 4M20 8l2 4-2 4\"/>", "fx_shades": "<path d=\"M2 10h20\"/><path d=\"M4 10h7v4a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3zM13 10h7v4a3 3 0 0 1-3 3h-1a3 3 0 0 1-3-3z\"/>", "fx_bulge": "<circle cx=\"12\" cy=\"12\" r=\"8.5\"/><path d=\"M3.5 12c3-6 14-6 17 0M3.5 12c3 6 14 6 17 0\"/>", "fx_speed": "<path d=\"M12 2v5M12 17v5M2 12h5M17 12h5M5 5l3 3M16 16l3 3M19 5l-3 3M8 16l-3 3\"/>", "fx_rainbow": "<path d=\"M3 18a9 9 0 0 1 18 0M6 18a6 6 0 0 1 12 0M9 18a3 3 0 0 1 6 0\"/>", "fx_punch": "<rect x=\"8\" y=\"8\" width=\"8\" height=\"8\"/><path d=\"M3 3l4 4M21 3l-4 4M3 21l4-4M21 21l-4-4\"/>", "fx_spin": "<path d=\"M20 12a8 8 0 1 1-3-6.2M20 4v4h-4\"/>", "fx_emoji": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M8 14c1 2 3 3 4 3s3-1 4-3M9 9.5h.01M15 9.5h.01\"/>", "fx_thresh": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M12 3a9 9 0 0 1 0 18z\" fill=\"currentColor\"/>", "fx_censor": "<rect x=\"3\" y=\"9\" width=\"18\" height=\"6\" rx=\"1\" fill=\"currentColor\"/>", "fx_flip": "<path d=\"M12 3v18\" stroke-dasharray=\"2 2.2\"/><path d=\"M9 7 3.5 17H9z\"/><path d=\"M15 7l5.5 10H15z\"/>", "fx_wiggle": "<rect x=\"3\" y=\"3\" width=\"6\" height=\"17\" rx=\"1.5\"/><rect x=\"12\" y=\"11\" width=\"9\" height=\"9\" rx=\"1.5\"/>"})
# ---------- the catalog: what each effect is called and which settings it has ----------
# a setting: [key, label, min, max, step, default] for a number, or { k, label, kind: 'color' | 'bool' | 'choice', def, options }
N = lambda k, label, lo, hi, st, def_: {"k": k, "label": label, "kind": "num", "min": lo, "max": hi, "step": st, "def": def_}
C = lambda k, label, def_: {"k": k, "label": label, "kind": "color", "def": def_}
Nw = lambda k, label, lo, hi, st, def_, when: {"k": k, "label": label, "kind": "num", "min": lo, "max": hi, "step": st, "def": def_, "when": when}
B = lambda k, label, def_: {"k": k, "label": label, "kind": "bool", "def": def_}
S = lambda k, label, options, def_: {"k": k, "label": label, "kind": "choice", "options": options, "def": def_}
T = lambda k, label, def_, max: {"k": k, "label": label, "kind": "text", "def": def_, "max": max or 60}
V.FX = {"memetext": {"name": "Meme Text", "icon": "fx_meme", "group": "Meme", "desc": "Big white Impact words with a black outline on the top and bottom, the way memes have always been captioned.", "ps": [T("top", "Top text", "WHEN THE CODE WORKS"), T("bottom", "Bottom text", "AND YOU DON'T KNOW WHY"), N("size", "Size", 3, 20, 0.5, 9), C("color", "Text color", "#ffffff"), C("stroke", "Outline color", "#000000"), B("caps", "All capitals", True)]}, "deepfry": {"name": "Deep Fry", "icon": "fx_fry", "group": "Meme", "desc": "Crunchy, burnt, over-saturated and blocky, like a picture that was shared a thousand times.", "ps": [N("amount", "Fry level", 0, 1, 0.01, 0.8), B("crush", "Crunchy blocks", True), B("noise", "Static noise", True)]}, "vhs": {"name": "VHS Tape", "icon": "fx_vhs", "group": "Meme", "desc": "A worn-out tape: wobbling lines, color bleed, a rolling noise band and scanlines.", "ps": [N("amount", "Wear", 0, 1, 0.01, 0.6), B("osd", "Show PLAY on screen", True)]}, "wasted": {"name": "Wasted", "icon": "fx_wasted", "group": "Meme", "desc": "The picture turns gray and dark, and a big banner slides in. Classic game-over moment.", "ps": [N("at", "Starts at (s)", 0, 60, 0.05, 1), N("dur", "Fade in (s)", 0.1, 4, 0.05, 0.9), T("text", "Words", "WASTED", 24), C("color", "Words color", "#d62828")]}, "triggered": {"name": "Triggered", "icon": "fx_trig", "group": "Meme", "desc": "The clip trembles and glows red, with a banner at the bottom.", "ps": [N("amount", "Shake (px)", 0, 40, 1, 9), B("bar", "Show the banner", True), T("text", "Banner words", "TRIGGERED", 24)]}, "shades": {"name": "Deal With It", "icon": "fx_shades", "group": "Meme", "desc": "Pixel sunglasses slide straight down from above onto the face (put them where you want).", "ps": [N("at", "Drop at (s)", 0, 60, 0.05, 1), N("dur", "Drop time (s)", 0.1, 3, 0.05, 0.7), N("x", "Across (%)", 0, 100, 1, 50), N("y", "Down (%)", 0, 100, 1, 40), N("size", "Size (%)", 5, 100, 1, 36), C("color", "Color", "#000000"), B("shine", "White squares in the lenses", True)]}, "bulge": {"name": "Fisheye", "icon": "fx_bulge", "group": "Meme", "desc": "The middle swells up like a funhouse lens (or pinches in). Turn on pulse to make it breathe.", "ps": [N("amount", "Bulge (pinch below 0)", -1, 1, 0.01, 0.7), N("pulse", "Pulse speed (0 = still)", 0, 8, 0.1, 0)]}, "speedlines": {"name": "Speed Lines", "icon": "fx_speed", "group": "Meme", "desc": "Anime lines rush toward the middle: something dramatic is happening.", "ps": [N("amount", "Lines", 0, 1, 0.01, 0.6), N("speed", "Flicker speed", 1, 30, 1, 14), C("color", "Color", "#ffffff")]}, "rainbow": {"name": "Rainbow Spin", "icon": "fx_rainbow", "group": "Meme", "desc": "All the colors cycle around the color wheel.", "ps": [N("speed", "Cycles per second", 0, 5, 0.05, 0.6), N("sat", "Color boost", 0, 3, 0.05, 1.4)]}, "threshold": {"name": "Black & White", "icon": "fx_thresh", "group": "Meme", "desc": "Only two tones, no grays (like the famous Bad Apple video). Move the cutoff to decide what turns white.", "ps": [N("level", "Cutoff", 0, 1, 0.01, 0.5), C("dark", "Dark color", "#000000"), C("light", "Light color", "#ffffff")]}, "emojirain": {"name": "Emoji Rain", "icon": "fx_emoji", "group": "Meme", "desc": "Emojis fall, float up or bounce all over the clip. Type any emojis you like.", "ps": [T("emoji", "Emojis", "😂💀🔥", 30), N("count", "How many", 1, 80, 1, 24), N("size", "Size (%)", 3, 40, 1, 10), N("speed", "Speed", 0, 10, 0.1, 2.5), S("mode", "Motion", [["fall", "Fall down"], ["rise", "Float up"], ["bounce", "Bounce"]], "fall")]}, "punch": {"name": "Zoom Punch", "icon": "fx_punch", "group": "Meme", "desc": "A sudden crash zoom that snaps in and eases back. Repeat it to pulse to the beat.", "ps": [N("at", "First punch at (s)", 0, 60, 0.05, 1), N("amount", "Zoom", 1, 3, 0.01, 1.4), N("dur", "Length (s)", 0.05, 2, 0.01, 0.35), B("repeat", "Repeat", False), S("unit", "Measure the repeat in", [["bpm", "BPM (beats per minute)"], ["sec", "Seconds between punches"]], "bpm"), Object.assign(N("bpm", "Repeat speed (BPM, one punch per beat)", 6, 600, 1, 120), {"when": lambda f: f.unit != "sec"}), Object.assign(N("every", "Every (s)", 0.1, 10, 0.05, 0.5), {"when": lambda f: f.unit == "sec"})]}, "spin": {"name": "Dizzy Spin", "icon": "fx_spin", "group": "Meme", "desc": "The whole clip turns around and around (or wobbles from side to side).", "ps": [N("speed", "Turns per second", -3, 3, 0.05, 0.5), B("wobble", "Wobble instead of spinning", False), N("angle", "Wobble angle", 1, 45, 1, 12)]}, "flip": {"name": "Flip", "icon": "fx_flip", "group": "Meme", "desc": "The clip flips sideways around its middle: its width goes from normal through nothing to backwards (a negative scale), with a smooth ease in and out. Turn on Keep flipping and it flips back and forth, with a pause between flips.", "ps": [N("at", "Starts at (s)", 0, 60, 0.05, 0), S("unit", "Measure speed in", [["bpm", "BPM (beats per minute)"], ["sec", "Flips per second"]], "bpm"), Object.assign(N("bpm", "Speed (BPM, one flip per beat)", 6, 480, 1, 90), {"when": lambda f: f.unit != "sec"}), Object.assign(N("speed", "Flips per second", 0.1, 8, 0.05, 1.5), {"when": lambda f: f.unit == "sec"}), B("repeat", "Keep flipping", True), Object.assign(N("wait", "Pause between flips (s)", 0, 10, 0.05, 0.5), {"when": lambda f: f.repeat != False}), N("times", "Stops after (0 = never)", 0, 60, 1, 0)]}, "wiggle": {"name": "Bounce", "icon": "fx_wiggle", "group": "Meme", "desc": "The clip squashes wide and slowly stretches back tall, then pops down fast, hopping up a little as it does, and does it again and again at the BPM you set. Turn on Reverse and each bounce plays backwards: a slow stretch up, then a quick drop down, in the same place. Made to match a motion built in Alight Motion.", "ps": [N("at", "Starts at (s)", 0, 60, 0.05, 0), S("unit", "Measure speed in", [["bpm", "BPM (beats per minute)"], ["sec", "Bounces per second"]], "bpm"), Object.assign(N("bpm", "Speed (BPM)", 18, 480, 1, 107), {"when": lambda f: f.unit != "sec"}), Object.assign(N("speed", "Bounces per second", 0.3, 8, 0.05, 1.79), {"when": lambda f: f.unit == "sec"}), N("amount", "Squash and stretch", 0, 1.5, 0.01, 1), N("hop", "Hop up on the pop (%)", 0, 20, 0.1, 6), N("sink", "Sink while it swells (%)", 0, 10, 0.1, 1.5), N("pop", "Pop takes (% of a bounce)", 8, 60, 1, 29), S("anchor", "Stands on", [["bottom", "The ground (bottom edge)"], ["center", "The middle"]], "bottom"), N("times", "Stops after (0 = never)", 0, 60, 1, 0), B("reverse", "Reverse (stretch up slowly, drop down fast)", False)]}, "censor": {"name": "Censor", "icon": "fx_censor", "group": "Meme", "desc": "A black bar or blocky pixels over one spot, for things that should not be seen.", "ps": [S("style", "Kind", [["bar", "Black bar"], ["pixel", "Pixels"]], "bar"), N("x", "Across (%)", 0, 100, 1, 50), N("y", "Down (%)", 0, 100, 1, 50), N("w", "Width (%)", 5, 100, 1, 40), N("h", "Height (%)", 3, 60, 1, 12)]}, "explosion": {"name": "Explosion", "icon": "fx_fire", "group": "Break", "desc": "Rings of fire burst out from the middle and grow outward, flames flood the picture, then burn out. The clip stays whole underneath.", "ps": [N("at", "Starts at (s)", 0, 60, 0.05, 1), N("dur", "Lasts (s)", 0.6, 8, 0.05, 2.4), B("twin", "Two explosions (off = just one)", True), Nw("rings", "Rings (more = longer blast)", 1, 5, 1, 3, lambda g: g.twin != False), N("power", "Size", 0.3, 2.5, 0.05, 1), N("intensity", "Brightness", 0.2, 1.6, 0.05, 1), N("seed", "Look (pick a number)", 1, 99, 1, 7), B("flash", "Bright core", True), B("shock", "Shock ring", True), N("shake", "Camera shake (px)", 0, 40, 1, 8), B("repeat", "Repeat the explosion", False), Nw("every", "Repeat every (s)", 0.3, 30, 0.1, 3, lambda g: not (not g.repeat)), Nw("times", "How many times (0 = until the clip ends)", 0, 50, 1, 0, lambda g: not (not g.repeat))]}, "shatter": {"name": "Shatter", "icon": "fx_boom", "group": "Break", "desc": "The clip breaks into square pieces that fly out (or come back together).", "ps": [N("at", "Starts at (s)", 0, 60, 0.05, 1), N("dur", "Lasts (s)", 0.2, 6, 0.05, 1.4), N("cols", "Pieces across", 4, 28, 1, 14), N("power", "Power", 0.2, 3, 0.05, 1.2), N("spin", "Spin", 0, 3, 0.05, 1), N("gravity", "Gravity", 0, 2, 0.05, 0.6), B("flash", "Flash", True), B("shock", "Shock ring", True), S("mode", "Direction", [["out", "Blow apart"], ["in", "Come together"]], "out")]}, "cutout": {"name": "Cutout", "icon": "fx_cut", "group": "Cut", "desc": "Click points around something on the picture (or draw freehand) and keep only that part. Edit points moves, adds or deletes them later.", "ps": [N("feather", "Soft edge", 0, 60, 1, 0), B("invert", "Cut a hole instead", False), B("smooth", "Smooth the outline", True)], "pts": True}, "chroma": {"name": "Chroma Key", "icon": "fx_key", "group": "Cut", "desc": "Make one color see-through, like a green screen. Pick the color from the picture.", "ps": [C("color", "Key color", "#00ff00"), N("sim", "Similarity", 0, 100, 1, 34), N("smooth", "Smoothness", 0, 100, 1, 14), N("spill", "Spill removal", 0, 100, 1, 45)], "pick": True}, "glitch": {"name": "Glitch", "icon": "fx_glitch", "group": "Look", "desc": "Slices of the picture jump sideways with colored flickers.", "ps": [N("amount", "Amount", 0, 1, 0.01, 0.55), N("speed", "Speed", 1, 30, 1, 10)]}, "rgbsplit": {"name": "RGB Split", "icon": "fx_rgb", "group": "Look", "desc": "The red and blue parts slide apart, like a bad signal.", "ps": [N("amount", "Distance (px)", 0, 80, 1, 12), N("angle", "Angle", 0, 360, 1, 0), N("wobble", "Wobble", 0, 40, 1, 0)]}, "pixelate": {"name": "Pixelate", "icon": "fx_pix", "group": "Look", "desc": "Big square pixels.", "ps": [N("size", "Pixel size", 2, 120, 1, 18)]}, "glow": {"name": "Glow", "icon": "fx_glow", "group": "Look", "desc": "A soft bloom around the bright parts.", "ps": [N("radius", "Spread", 2, 90, 1, 24), N("strength", "Strength", 0, 2, 0.05, 1)]}, "vignette": {"name": "Vignette", "icon": "fx_vig", "group": "Look", "desc": "Dark corners.", "ps": [N("amount", "Darkness", 0, 1, 0.01, 0.6), N("size", "Size", 0.2, 1, 0.01, 0.55)]}, "grain": {"name": "Film Grain", "icon": "fx_grain", "group": "Look", "desc": "Flickering film noise.", "ps": [N("amount", "Amount", 0, 1, 0.01, 0.4)]}, "duotone": {"name": "Duotone", "icon": "fx_duo", "group": "Look", "desc": "Two colors: dark parts and light parts.", "ps": [C("dark", "Dark color", "#0c2f4a"), C("light", "Light color", "#ffb36b")]}, "mirror": {"name": "Mirror", "icon": "fx_mirror", "group": "Look", "desc": "The picture reflects across the middle.", "ps": [S("mode", "Kind", [["h", "Left to right"], ["h2", "Right to left"], ["v", "Top to bottom"], ["quad", "Four ways"]], "h")]}, "wave": {"name": "Wave", "icon": "fx_wave", "group": "Move", "desc": "The picture ripples like water.", "ps": [N("amp", "Height (px)", 0, 120, 1, 16), N("len", "Wavelength (px)", 20, 600, 5, 140), N("speed", "Speed", 0, 12, 0.1, 3)]}, "shake": {"name": "Shake", "icon": "fx_shake", "group": "Move", "desc": "The clip shakes like a rough camera. Turn on bursts to shake for a short time, rest, and shake again.", "ps": [N("amount", "Strength (px)", 0, 120, 1, 14), N("speed", "Speed", 1, 40, 1, 18), B("bursts", "Shake in bursts", False), Nw("at", "First shake starts at (s)", 0, 60, 0.05, 0, lambda g: not (not g.bursts)), Nw("len", "Each shake lasts (s)", 0.05, 10, 0.05, 0.5, lambda g: not (not g.bursts)), Nw("every", "A new shake every (s)", 0.2, 30, 0.1, 2, lambda g: not (not g.bursts)), Nw("times", "How many shakes (0 = until the clip ends)", 0, 50, 1, 0, lambda g: not (not g.bursts)), B("ease", "Ease in and out", True)]}, "flash": {"name": "Flash", "icon": "fx_flash", "group": "Move", "desc": "A quick flash of color.", "ps": [N("at", "At (s)", 0, 60, 0.05, 0.5), N("dur", "Lasts (s)", 0.05, 3, 0.05, 0.35), C("color", "Color", "#ffffff")]}, "shadow": {"name": "Drop Shadow", "icon": "fx_shadow", "group": "Edge", "desc": "A soft shadow under the clip.", "ps": [N("x", "Across", -120, 120, 1, 14), N("y", "Down", -120, 120, 1, 18), N("blur", "Blur", 0, 80, 1, 18), C("color", "Color", "#000000"), N("opacity", "Opacity", 0, 1, 0.01, 0.55)]}, "outline": {"name": "Outline", "icon": "fx_outline", "group": "Edge", "desc": "A colored border around the shape of the clip.", "ps": [N("width", "Width (px)", 1, 40, 1, 6), C("color", "Color", "#22d3ee")]}}
V.FX_ORDER = ["memetext", "deepfry", "vhs", "wasted", "triggered", "shades", "bulge", "speedlines", "rainbow", "threshold", "emojirain", "punch", "spin", "wiggle", "flip", "censor", "explosion", "shatter", "cutout", "chroma", "glitch", "rgbsplit", "pixelate", "glow", "vignette", "grain", "duotone", "mirror", "wave", "shake", "flash", "shadow", "outline"]
@arrow
def _cbmt01_3(type, clip):
    d = V.FX[type]
    f = {"id": V.uid(), "type": type, "on": True}
    @arrow
    def _cbmt01_4(p):
        f[p.k] = p.def
    d.ps.forEach(_cbmt01_4)
    if d.pts:
        f.pts = []
    if (((((type == "explosion") or (type == "shatter")) or (type == "wasted")) or (type == "shades")) or (type == "punch")) and clip:
        f.at = Math.round(Math.min(1, Math.max(0.1, clip.dur * 0.4)) * 20) / 20
    if (type == "flash") and clip:
        f.at = Math.round((clip.dur * 0.3) * 20) / 20
    return f
V.fxNew = _cbmt01_3
V.fxActive = lambda clip: clip.fxs.filter(lambda f: ((f.on != False) and (not f._skip)) and V.FX[f.type]) if (clip.fxs and clip.fxs.length) else []
# ---------- canvases: a few scratch pictures shared by every clip (a clip's effects finish before the next clip starts) ----------
@arrow
def _cbmt01_5():
    c = document.createElement("canvas")
    c.getContext("2d", {"willReadFrequently": True})
    return c
slots = [0, 1, 2].map(_cbmt01_5)
ctxOf = lambda cv: cv.getContext("2d", {"willReadFrequently": True})
cw = 0
ch = 0
@arrow
def _cbmt01_6(w, h):
    if (w == cw) and (h == ch):
        return
    cw = w
    ch = h
    @arrow
    def _cbmt01_7(s):
        s.width = w
        s.height = h
    slots.forEach(_cbmt01_7)
sizeSlots = _cbmt01_6
@arrow
def _cbmt01_8(cv):
    x = ctxOf(cv)
    x.setTransform(1, 0, 0, 1, 0, 0)
    x.globalAlpha = 1
    x.globalCompositeOperation = "source-over"
    x.filter = "none"
    x.shadowColor = "transparent"
    x.clearRect(0, 0, cv.width, cv.height)
    return x
wipe = _cbmt01_8
@arrow
def _cbmt01_9(src):
    d = slots.find(lambda s: (s != src) and (s != slots[2])) or slots[1]
    js(r"""return wipe(d), d;""")
other = _cbmt01_9
scratch = lambda: wipe(slots[2]) and slots[2]
noise = None
@arrow
def _cbmt01_10():
    if noise:
        return noise
    noise = document.createElement("canvas")
    noise.width = noise.height = 160
    x = noise.getContext("2d")
    d = x.createImageData(160, 160)
    cfor let i = 0; i < d.data.length; i += 4:
        const v = Math.random() * 255
        d.data[i] = d.data[i + 1] = d.data[i + 2] = v
        d.data[i + 3] = 255
    x.putImageData(d, 0, 0)
    return noise
noiseTile = _cbmt01_10
# ---------- the raster effects: (picture, settings, env) -> picture ----------
def _cbmt01_11(src, f):
    x = ctxOf(src)
    d = x.getImageData(0, 0, src.width, src.height)
    px = d.data
    kr, kg, kb = hexRgb(f.color)
    kcb = (((-0.169) * kr) - (0.331 * kg)) + (0.5 * kb)
    kcr = ((0.5 * kr) - (0.419 * kg)) - (0.081 * kb)
    sim = f.sim * 1.3
    sm = Math.max(1, f.smooth * 1.3)
    sp = f.spill / 100
    keyHi = 1 if ((kg >= kr) and (kg >= kb)) else (2 if ((kb >= kr) and (kb >= kg)) else 0)
    cfor let i = 0; i < px.length; i += 4:
        const a = px[i + 3]
        if not a:
            continue
        const r = px[i]
        const g = px[i + 1]
        const b = px[i + 2]
        const cb = (((-0.169) * r) - (0.331 * g)) + (0.5 * b)
        const cr = ((0.5 * r) - (0.419 * g)) - (0.081 * b)
        const dist = Math.sqrt(((cb - kcb) * (cb - kcb)) + ((cr - kcr) * (cr - kcr)))
        const t = clamp((dist - sim) / sm, 0, 1)
        px[i + 3] = a * t
        if (sp > 0) and (t > 0):
            # spill: the key color bleeding onto the edges is pulled back toward gray
            const near = 1 - clamp((dist - sim) / (sm + 70), 0, 1)
            const w = sp * near
            if w > 0.01:
                const c3 = [r, g, b]
                const oth = Math.max(r, b) if (keyHi == 1) else (Math.max(r, g) if (keyHi == 2) else Math.max(g, b))
                if c3[keyHi] > oth:
                    const v = c3[keyHi] + ((oth - c3[keyHi]) * w)
                    px[i + keyHi] = v
    x.putImageData(d, 0, 0)
    return src
def _cbmt01_12(src, f, e):
    pts = f.pts
    if ((not pts) or (pts.length < 3)) or f._tr:
        return src
    m = scratch()
    mx = ctxOf(m)
    k = e.k
    mx.setTransform(k, 0, 0, k, m.width / 2, m.height / 2)
    mx.fillStyle = "#fff"
    if f.feather > 0:
        mx.filter = ("blur(" + (f.feather * k)) + "px)"
    mx.beginPath()
    P = pts.map(lambda p: [p[0] * e.sz.w, p[1] * e.sz.h])
    if (f.smooth != False) and (P.length > 3):
        mx.moveTo((P[0][0] + P[P.length - 1][0]) / 2, (P[0][1] + P[P.length - 1][1]) / 2)
        cfor let i = 0; i < P.length; i += 1:
            const a = P[i]
            const b = P[(i + 1) % P.length]
            mx.quadraticCurveTo(a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    else:
        mx.moveTo(P[0][0], P[0][1])
        cfor let i = 1; i < P.length; i += 1:
            mx.lineTo(P[i][0], P[i][1])
    mx.closePath()
    mx.fill()
    mx.filter = "none"
    x = ctxOf(src)
    x.setTransform(1, 0, 0, 1, 0, 0)
    x.globalCompositeOperation = "destination-out" if f.invert else "destination-in"
    x.drawImage(m, 0, 0)
    x.globalCompositeOperation = "source-over"
    return src
def _cbmt01_13(src, f, e):
    d = other(src)
    x = ctxOf(d)
    w = src.width
    h = src.height
    seed = Math.floor(e.tl * f.speed)
    n = 4 + Math.round(f.amount * 14)
    x.drawImage(src, 0, 0)
    cfor let i = 0; i < n; i += 1:
        if rand(seed, (i * 7) + 1) > (0.35 + (f.amount * 0.5)):
            continue
        const y = rand(seed, (i * 13) + 2) * h
        const sh = (0.01 + ((rand(seed, (i * 17) + 3) * 0.12) * (0.4 + f.amount))) * h
        const dx = ((((rand(seed, (i * 19) + 4) - 0.5) * 2) * f.amount) * w) * 0.16
        x.clearRect(0, y, w, sh)
        x.drawImage(src, 0, y, w, sh, dx, y, w, sh)
        if rand(seed, (i * 23) + 5) < 0.45:
            x.globalCompositeOperation = "source-atop"
            x.fillStyle = "rgba(34,211,238,.38)" if (rand(seed, (i * 29) + 6) < 0.5) else "rgba(249,115,22,.38)"
            x.fillRect(0, y, w, sh)
            x.globalCompositeOperation = "source-over"
    return d
def _cbmt01_14(src, f, e):
    x = ctxOf(src)
    w = src.width
    h = src.height
    id = x.getImageData(0, 0, w, h)
    s = id.data
    o = x.createImageData(w, h)
    out = o.data
    wob = (Math.sin(e.tl * 9) * f.wobble) if f.wobble else 0
    dist = (f.amount + wob) * e.k
    ang = (f.angle * Math.PI) / 180
    dx = Math.round(Math.cos(ang) * dist)
    dy = Math.round(Math.sin(ang) * dist)
    cfor let yy = 0; yy < h; yy += 1:
        const yr = clamp(yy - dy, 0, h - 1)
        const yb = clamp(yy + dy, 0, h - 1)
        cfor let xx = 0; xx < w; xx += 1:
            const i = ((yy * w) + xx) * 4
            const ir = ((yr * w) + clamp(xx - dx, 0, w - 1)) * 4
            const ib = ((yb * w) + clamp(xx + dx, 0, w - 1)) * 4
            out[i] = s[ir]
            out[i + 1] = s[i + 1]
            out[i + 2] = s[ib + 2]
            out[i + 3] = Math.max(s[ir + 3], s[i + 3], s[ib + 3])
    x.putImageData(o, 0, 0)
    return src
def _cbmt01_15(src, f, e):
    sz = Math.max(2, f.size * e.k)
    sw = Math.max(1, Math.ceil(src.width / sz))
    sh = Math.max(1, Math.ceil(src.height / sz))
    d = other(src)
    dx = ctxOf(d)
    dx.imageSmoothingEnabled = True
    dx.drawImage(src, 0, 0, src.width, src.height, 0, 0, sw, sh)
    x = wipe(src)
    x.imageSmoothingEnabled = False
    x.drawImage(d, 0, 0, sw, sh, 0, 0, sw * sz, sh * sz)
    return src
def _cbmt01_16(src, f, e):
    d = other(src)
    dx = ctxOf(d)
    dx.filter = ("blur(" + Math.max(1, f.radius * e.k)) + "px)"
    dx.drawImage(src, 0, 0)
    dx.filter = "none"
    x = ctxOf(src)
    x.setTransform(1, 0, 0, 1, 0, 0)
    x.globalCompositeOperation = "lighter"
    x.globalAlpha = clamp(f.strength, 0, 1)
    x.drawImage(d, 0, 0)
    if f.strength > 1:
        x.globalAlpha = f.strength - 1
        x.drawImage(d, 0, 0)
    x.globalAlpha = 1
    x.globalCompositeOperation = "source-over"
    return src
def _cbmt01_17(src, f):
    x = ctxOf(src)
    w = src.width
    h = src.height
    r = Math.hypot(w, h) / 2
    g = x.createRadialGradient(w / 2, h / 2, (r * f.size) * 0.55, w / 2, h / 2, r * (0.55 + (f.size * 0.45)))
    g.addColorStop(0, "rgba(0,0,0,0)")
    g.addColorStop(1, ("rgba(0,0,0," + f.amount) + ")")
    x.globalCompositeOperation = "source-atop"
    x.fillStyle = g
    x.fillRect(0, 0, w, h)
    x.globalCompositeOperation = "source-over"
    return src
def _cbmt01_18(src, f, e):
    x = ctxOf(src)
    nz = noiseTile()
    pat = x.createPattern(nz, "repeat")
    s = Math.floor(e.tl * 24)
    x.save()
    x.globalCompositeOperation = "source-atop"
    x.globalAlpha = f.amount * 0.5
    x.translate(rand(s, 1) * 160, rand(s, 2) * 160)
    x.fillStyle = pat
    x.fillRect(-160, -160, src.width + 320, src.height + 320)
    x.restore()
    x.globalCompositeOperation = "source-over"
    x.globalAlpha = 1
    return src
def _cbmt01_19(src, f):
    x = ctxOf(src)
    d = x.getImageData(0, 0, src.width, src.height)
    px = d.data
    dr, dg, db = hexRgb(f.dark)
    lr, lg, lb = hexRgb(f.light)
    cfor let i = 0; i < px.length; i += 4:
        if not px[i + 3]:
            continue
        const l = (((px[i] * 0.299) + (px[i + 1] * 0.587)) + (px[i + 2] * 0.114)) / 255
        px[i] = dr + ((lr - dr) * l)
        px[i + 1] = dg + ((lg - dg) * l)
        px[i + 2] = db + ((lb - db) * l)
    x.putImageData(d, 0, 0)
    return src
def _cbmt01_20(src, f):
    @arrow
    def _cbmt01_21(flipX, flipY, sx, sy, sw, sh, dx, dy):
        x.save()
        x.translate((dx + sw) if flipX else dx, (dy + sh) if flipY else dy)
        x.scale((-1) if flipX else 1, (-1) if flipY else 1)
        x.drawImage(src, sx, sy, sw, sh, 0, 0, sw, sh)
        x.restore()
    d = other(src)
    x = ctxOf(d)
    w = src.width
    h = src.height
    half = _cbmt01_21
    if f.mode == "v":
        x.drawImage(src, 0, 0, w, h / 2, 0, 0, w, h / 2)
        half(False, True, 0, 0, w, h / 2, 0, h / 2)
    elif f.mode == "h2":
        x.drawImage(src, w / 2, 0, w / 2, h, w / 2, 0, w / 2, h)
        half(True, False, w / 2, 0, w / 2, h, 0, 0)
    else:
        x.drawImage(src, 0, 0, w / 2, h, 0, 0, w / 2, h)
        half(True, False, 0, 0, w / 2, h, w / 2, 0)
    if f.mode == "quad":
        const e2 = other(d)
        const y2 = ctxOf(e2)
        y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2)
        y2.save()
        y2.translate(0, h)
        y2.scale(1, -1)
        y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2)
        y2.restore()
        return e2
    return d
def _cbmt01_22(src, f, e):
    d = other(src)
    x = ctxOf(d)
    w = src.width
    h = src.height
    k = e.k
    step = Math.max(2, Math.round(2 * k))
    cfor let y = 0; y < h; y += step:
        const sh = Math.min(step, h - y)
        const off = (Math.sin((((y / (f.len * k)) * Math.PI) * 2) + (e.tl * f.speed)) * f.amp) * k
        x.drawImage(src, 0, y, w, sh, off, y, w, sh)
    return d
def _cbmt01_23(src, f, e):
    u = (e.tl - f.at) / f.dur
    if (u < 0) or (u > 1):
        return src
    x = ctxOf(src)
    x.globalCompositeOperation = "source-atop"
    x.globalAlpha = Math.pow(1 - u, 1.6)
    x.fillStyle = f.color
    x.fillRect(0, 0, src.width, src.height)
    x.globalAlpha = 1
    x.globalCompositeOperation = "source-over"
    return src
def _cbmt01_24(src, f, e):
    d = other(src)
    x = ctxOf(d)
    r, g, b = hexRgb(f.color)
    x.shadowColor = ((((((("rgba(" + r) + ",") + g) + ",") + b) + ",") + f.opacity) + ")"
    x.shadowBlur = f.blur * e.k
    x.shadowOffsetX = f.x * e.k
    x.shadowOffsetY = f.y * e.k
    x.drawImage(src, 0, 0)
    x.shadowColor = "transparent"
    return d
def _cbmt01_25(src, f, e):
    d = other(src)
    x = ctxOf(d)
    r = f.width * e.k
    n = 16
    cfor let i = 0; i < n; i += 1:
        const a = ((i / n) * Math.PI) * 2
        x.drawImage(src, Math.cos(a) * r, Math.sin(a) * r)
    x.globalCompositeOperation = "source-in"
    x.fillStyle = f.color
    x.fillRect(0, 0, d.width, d.height)
    x.globalCompositeOperation = "source-over"
    x.drawImage(src, 0, 0)
    return d
RAS = {"chroma": _cbmt01_11, "cutout": _cbmt01_12, "glitch": _cbmt01_13, "rgbsplit": _cbmt01_14, "pixelate": _cbmt01_15, "glow": _cbmt01_16, "vignette": _cbmt01_17, "grain": _cbmt01_18, "duotone": _cbmt01_19, "mirror": _cbmt01_20, "wave": _cbmt01_22, "flash": _cbmt01_23, "shadow": _cbmt01_24, "outline": _cbmt01_25}
# ---------- meme effects ----------
@arrow
def _cbmt01_26(src, e):
    w = e.sz.w * e.k
    h = e.sz.h * e.k
    return {"x": (src.width - w) / 2, "y": (src.height - h) / 2, "w": w, "h": h}
rectOf = _cbmt01_26
IMPACT = "Impact, Haettenschweiler, \"Arial Narrow Bold\", \"Arial Black\", sans-serif"
@arrow
def _cbmt01_27(x, R):
    x.save()
    x.beginPath()
    x.rect(R.x, R.y, R.w, R.h)
    x.clip()
clipTo = _cbmt01_27
@arrow
def _cbmt01_28(t):
    str = String(t or "")
    list = [*new Intl.Segmenter(undefined, {"granularity": "grapheme"}).segment(str)].map(lambda g: g.segment) if (((typeof(Intl)) != "undefined") and Intl.Segmenter) else Array.from(str)
    return list.filter(lambda g: g.trim())
glyphs = _cbmt01_28
@arrow
def _cbmt01_29(x, text, maxW):
    words = String(text).split(regex("\\s+", "")).filter(Boolean)
    lines = []
    cur = ""
    for w in words:
        const t = ((cur + " ") + w) if cur else w
        if cur and (x.measureText(t).width > maxW):
            lines.push(cur)
            cur = w
        else:
            cur = t
    if cur:
        lines.push(cur)
    return lines
wrapText = _cbmt01_29
def memeLines(x, text, R, size, color, stroke, top):
    px = size
    lines = []
    cfor let t = 0; t < 10; t += 1:
        x.font = (("900 " + px) + "px ") + IMPACT
        lines = wrapText(x, text, R.w * 0.94)
        if (lines.length <= 3) and lines.every(lambda l: x.measureText(l).width <= (R.w * 0.96)):
            break
        px *= 0.86
    x.textAlign = "center"
    x.textBaseline = "alphabetic"
    x.lineJoin = "round"
    x.lineWidth = px * 0.14
    x.strokeStyle = stroke
    x.fillStyle = color
    lh = px * 1.05
    y0 = (R.y + px) if top else (((R.y + R.h) - (px * 0.28)) - ((lines.length - 1) * lh))
    @arrow
    def _cbmt01_30(l, i):
        yy = y0 + (i * lh)
        x.strokeText(l, R.x + (R.w / 2), yy)
        x.fillText(l, R.x + (R.w / 2), yy)
    lines.forEach(_cbmt01_30)
# the classic pixel shades, read pixel by pixel from the reference picture (27 across, 5 down): # black, w a white square in a lens, . see-through
SHADES = ["###########################", "##w#w########..#w#w########", ".##w#w#######..##w#w######.", "..##w#w#####....##w#w####..", "...########......#######..."]
@arrow
def _cbmt01_31(t):
    n = 7.5625
    d = 2.75
    if t < (1 / d):
        return (n * t) * t
    if t < (2 / d):
        js(r"""return n * (t -= 1.5 / d) * t + 0.75;""")
    if t < (2.5 / d):
        js(r"""return n * (t -= 2.25 / d) * t + 0.9375;""")
    js(r"""return n * (t -= 2.625 / d) * t + 0.984375;""")
bounceOut = _cbmt01_31
def _cbmt01_32(src, f, e):
    x = ctxOf(src)
    R = rectOf(src, e)
    size = (R.h * f.size) / 100
    up = lambda t: String(t) if (f.caps == False) else String(t).toUpperCase()
    clipTo(x, R)
    if f.top:
        memeLines(x, up(f.top), R, size, f.color, f.stroke, True)
    if f.bottom:
        memeLines(x, up(f.bottom), R, size, f.color, f.stroke, False)
    x.restore()
    return src
def _cbmt01_33(src, f, e):
    a = f.amount
    d = other(src)
    x = ctxOf(d)
    w = src.width
    h = src.height
    sc = 1 if (f.crush == False) else (1 / (1 + (a * 2.6)))
    sw = Math.max(8, Math.round(w * sc))
    sh = Math.max(8, Math.round(h * sc))
    t = scratch()
    tx = ctxOf(t)
    tx.drawImage(src, 0, 0, w, h, 0, 0, sw, sh)
    x.filter = ((((("saturate(" + (1 + (a * 4))) + ") contrast(") + (1 + (a * 1.8))) + ") brightness(") + (1 + (a * 0.18))) + ")"
    x.imageSmoothingEnabled = not ((f.crush != False) and (a > 0.15))
    x.drawImage(t, 0, 0, sw, sh, 0, 0, w, h)
    x.filter = "none"
    x.imageSmoothingEnabled = True
    x.globalCompositeOperation = "source-atop"
    x.fillStyle = ("rgba(255,120,0," + (0.28 * a)) + ")"
    x.fillRect(0, 0, w, h)
    if f.noise != False:
        const pat = x.createPattern(noiseTile(), "repeat")
        const s = Math.floor(e.tl * 24)
        x.save()
        x.globalAlpha = a * 0.35
        x.translate(rand(s, 1) * 160, rand(s, 2) * 160)
        x.fillStyle = pat
        x.fillRect(-160, -160, w + 320, h + 320)
        x.restore()
    x.globalCompositeOperation = "source-over"
    return d
def _cbmt01_34(src, f, e):
    a = f.amount
    k = e.k
    w = src.width
    h = src.height
    R = rectOf(src, e)
    d = other(src)
    x = ctxOf(d)
    step = Math.max(2, Math.round(2 * k))
    seed = Math.floor(e.tl * 12)
    bandY = (((e.tl * 0.23) + (rand(seed, 3) * 0.1)) % 1) * h
    bandH = h * (0.04 + (0.04 * a))
    cfor let y = 0; y < h; y += step:
        const sh = Math.min(step, h - y)
        let off = ((Math.sin((y / (40 * k)) + (e.tl * 5)) * a) * 2.2) * k
        const dy = Math.abs(y - bandY)
        if dy < bandH:
            off += ((((rand(seed, y | 0) - 0.3) * a) * 30) * k) * (1 - (dy / bandH))
        x.drawImage(src, 0, y, w, sh, off, y, w, sh)
    RAS.rgbsplit(d, {"amount": a * 6, "angle": 0, "wobble": 0}, e)
    x.globalCompositeOperation = "source-atop"
    x.fillStyle = ("rgba(0,0,0," + (0.16 + (0.18 * a))) + ")"
    cfor let y = R.y; y < (R.y + R.h); y += 3 * k:
        x.fillRect(R.x, y, R.w, 1.3 * k)
    x.save()
    x.globalAlpha = 0.55 * a
    x.fillStyle = x.createPattern(noiseTile(), "repeat")
    x.translate(rand(seed, 9) * 160, 0)
    x.fillRect(-160, bandY - (bandH * 0.4), w + 320, bandH * 0.8)
    x.restore()
    x.fillStyle = ("rgba(70,90,255," + (0.07 * a)) + ")"
    x.fillRect(0, 0, w, h)
    x.globalCompositeOperation = "source-over"
    if f.osd != False:
        const px = Math.max(10, R.h * 0.06)
        clipTo(x, R)
        x.font = ("700 " + px) + "px \"Courier New\", monospace"
        x.textBaseline = "top"
        x.shadowColor = "rgba(0,0,0,.8)"
        x.shadowBlur = 3 * k
        x.fillStyle = "#fff"
        x.fillText("▶ PLAY", R.x + (R.w * 0.05), R.y + (R.h * 0.06))
        x.restore()
    return d
def _cbmt01_35(src, f, e):
    u = clamp((e.tl - f.at) / f.dur, 0, 1)
    if u <= 0:
        return src
    R = rectOf(src, e)
    d = other(src)
    x = ctxOf(d)
    x.filter = ((((("grayscale(" + u) + ") brightness(") + (1 - (0.3 * u))) + ") contrast(") + (1 + (0.15 * u))) + ")"
    x.drawImage(src, 0, 0)
    x.filter = "none"
    bh = (R.h * 0.2) * Math.min(1, u * 1.6)
    cy = R.y + (R.h / 2)
    clipTo(x, R)
    x.globalAlpha = 0.72 * Math.min(1, u * 2)
    x.fillStyle = "#000"
    x.fillRect(R.x, cy - (bh / 2), R.w, bh)
    x.globalAlpha = Math.min(1, u * 2)
    px = (R.h * 0.15) * (0.92 + (0.08 * ease(u)))
    x.font = (("italic 900 " + px) + "px \"Arial Black\", ") + IMPACT
    x.textAlign = "center"
    x.textBaseline = "middle"
    x.lineJoin = "round"
    x.lineWidth = px * 0.06
    x.strokeStyle = "rgba(0,0,0,.6)"
    x.fillStyle = f.color
    word = String(f.text or "WASTED").toUpperCase()
    x.strokeText(word, R.x + (R.w / 2), cy + (px * 0.04))
    x.fillText(word, R.x + (R.w / 2), cy + (px * 0.04))
    x.restore()
    return d
def _cbmt01_36(src, f, e):
    R = rectOf(src, e)
    d = other(src)
    x = ctxOf(d)
    s = Math.floor(e.tl * 24)
    j = f.amount * e.k
    x.drawImage(src, ((rand(s, 5) - 0.5) * 2) * j, ((rand(s, 6) - 0.5) * 2) * j)
    x.globalCompositeOperation = "source-atop"
    x.fillStyle = ("rgba(255,40,40," + (0.18 + (0.14 * rand(s, 7)))) + ")"
    x.fillRect(0, 0, d.width, d.height)
    x.globalCompositeOperation = "source-over"
    if f.bar != False:
        const bh = R.h * 0.14
        const ox = ((rand(s, 8) - 0.5) * j) * 0.6
        clipTo(x, R)
        x.fillStyle = "#e11d1d"
        x.fillRect(R.x + ox, (R.y + R.h) - bh, R.w, bh)
        x.fillStyle = "#fff"
        x.font = (("900 " + (bh * 0.62)) + "px ") + IMPACT
        x.textAlign = "center"
        x.textBaseline = "middle"
        x.fillText(String(f.text or "TRIGGERED").toUpperCase(), (R.x + (R.w / 2)) + ox, ((R.y + R.h) - (bh / 2)) + (bh * 0.03))
        x.restore()
    return d
def _cbmt01_37(src, f, e):
    R = rectOf(src, e)
    x = ctxOf(src)
    t = e.tl - f.at
    if t < 0:
        return src
    cols = SHADES[0].length
    px = ((R.w * f.size) / 100) / cols
    tx = (R.x + ((R.w * f.x) / 100)) - ((px * cols) / 2)
    ty = (R.y + ((R.h * f.y) / 100)) - (px * 2.5)
    u = clamp(t / f.dur, 0, 1)
    y0 = R.y - (px * 7)
    ty2 = y0 + ((ty - y0) * u)
    # a straight, linear drop (no bounce)
    clipTo(x, R)
    @arrow
    def _cbmt01_38(row, j):
        cfor let i = 0; i < cols; i += 1:
            const ch = row[i]
            if ch == ".":
                continue
            x.fillStyle = "#ffffff" if ((ch == "w") and (f.shine != False)) else f.color
            x.fillRect(Math.floor(tx + (i * px)), Math.floor(ty2 + (j * px)), Math.ceil(px) + 0.5, Math.ceil(px) + 0.5)
    SHADES.forEach(_cbmt01_38)
    x.restore()
    return src
def _cbmt01_39(src, f, e):
    R = rectOf(src, e)
    x = ctxOf(src)
    rx = Math.round(R.x)
    ry = Math.round(R.y)
    rw = Math.round(R.w)
    rh = Math.round(R.h)
    if (rw < 4) or (rh < 4):
        return src
    id = x.getImageData(rx, ry, rw, rh)
    s = id.data
    o = x.createImageData(rw, rh)
    out = o.data
    amt = f.amount * ((0.5 + (0.5 * Math.sin(((e.tl * f.pulse) * Math.PI) * 2))) if (f.pulse > 0) else 1)
    cx = rw / 2
    cy = rh / 2
    cfor let yy = 0; yy < rh; yy += 1:
        cfor let xx = 0; xx < rw; xx += 1:
            const nx = (xx - cx) / cx
            const ny = (yy - cy) / cy
            const r2 = (nx * nx) + (ny * ny)
            const i = ((yy * rw) + xx) * 4
            let sx = xx
            let sy = yy
            if r2 < 1:
                const q = 1 - (amt * (1 - r2))
                sx = cx + ((nx * q) * cx)
                sy = cy + ((ny * q) * cy)
            const j = ((clamp(Math.round(sy), 0, rh - 1) * rw) + clamp(Math.round(sx), 0, rw - 1)) * 4
            out[i] = s[j]
            out[i + 1] = s[j + 1]
            out[i + 2] = s[j + 2]
            out[i + 3] = s[j + 3]
    x.putImageData(o, rx, ry)
    return src
def _cbmt01_40(src, f, e):
    R = rectOf(src, e)
    x = ctxOf(src)
    s = Math.floor(e.tl * f.speed)
    n = Math.round(20 + (f.amount * 70))
    cx = R.x + (R.w / 2)
    cy = R.y + (R.h / 2)
    big = Math.hypot(R.w, R.h) / 2
    clipTo(x, R)
    x.fillStyle = f.color
    cfor let i = 0; i < n; i += 1:
        const a = (rand(s, (i * 3) + 1) * Math.PI) * 2
        const wd = (0.004 + (rand(s, (i * 3) + 2) * 0.02)) * (0.6 + f.amount)
        const rin = big * (0.32 + (rand(s, (i * 3) + 3) * 0.3))
        x.globalAlpha = 0.55 + (0.4 * rand(s, (i * 7) + 1))
        x.beginPath()
        x.moveTo(cx + ((Math.cos(a - wd) * big) * 1.05), cy + ((Math.sin(a - wd) * big) * 1.05))
        x.lineTo(cx + (Math.cos(a) * rin), cy + (Math.sin(a) * rin))
        x.lineTo(cx + ((Math.cos(a + wd) * big) * 1.05), cy + ((Math.sin(a + wd) * big) * 1.05))
        x.closePath()
        x.fill()
    x.restore()
    return src
def _cbmt01_41(src, f, e):
    d = other(src)
    x = ctxOf(d)
    x.filter = ((("hue-rotate(" + (((e.tl * f.speed) * 360) % 360)) + "deg) saturate(") + f.sat) + ")"
    x.drawImage(src, 0, 0)
    x.filter = "none"
    return d
def _cbmt01_42(src, f):
    x = ctxOf(src)
    d = x.getImageData(0, 0, src.width, src.height)
    px = d.data
    dr, dg, db = hexRgb(f.dark)
    lr, lg, lb = hexRgb(f.light)
    cut = f.level * 255
    cfor let i = 0; i < px.length; i += 4:
        if not px[i + 3]:
            continue
        const l = ((px[i] * 0.299) + (px[i + 1] * 0.587)) + (px[i + 2] * 0.114)
        const hi = l >= cut
        px[i] = lr if hi else dr
        px[i + 1] = lg if hi else dg
        px[i + 2] = lb if hi else db
    x.putImageData(d, 0, 0)
    return src
def _cbmt01_43(src, f, e):
    R = rectOf(src, e)
    x = ctxOf(src)
    list = glyphs(f.emoji or "😂")
    if not list.length:
        return src
    size = (R.h * f.size) / 100
    n = Math.round(f.count)
    clipTo(x, R)
    x.textAlign = "center"
    x.textBaseline = "middle"
    x.font = size + "px \"Apple Color Emoji\",\"Segoe UI Emoji\",\"Noto Color Emoji\",sans-serif"
    cfor let i = 0; i < n; i += 1:
        const ph = rand(i, 11)
        const sp = (f.speed * (0.3 + (rand(i, 12) * 0.7))) * 0.12
        const px = R.x + (rand(i, 13) * R.w)
        let py
        if f.mode == "rise":
            py = ((R.y + R.h) + size) - (((ph + (e.tl * sp)) % 1) * (R.h + (size * 2)))
        elif f.mode == "bounce":
            py = ((R.y + R.h) - (size / 2)) - ((Math.abs(Math.sin(((e.tl * sp) * 6) + (ph * 6))) * R.h) * (0.3 + (rand(i, 14) * 0.6)))
        else:
            py = (R.y + (((ph + (e.tl * sp)) % 1) * (R.h + (size * 2)))) - size
        x.save()
        x.translate(px, py)
        x.rotate(Math.sin((e.tl * 2) + i) * 0.4)
        x.fillText(list[i % list.length], 0, 0)
        x.restore()
    x.restore()
    return src
def _cbmt01_44(src, f, e):
    R = rectOf(src, e)
    x = ctxOf(src)
    bw = (R.w * f.w) / 100
    bh = (R.h * f.h) / 100
    bx = (R.x + ((R.w * f.x) / 100)) - (bw / 2)
    by = (R.y + ((R.h * f.y) / 100)) - (bh / 2)
    if f.style == "pixel":
        const cell = Math.max(3, bh / 4)
        const sw = Math.max(1, Math.ceil(bw / cell))
        const sh = Math.max(1, Math.ceil(bh / cell))
        const t = scratch()
        const tx = ctxOf(t)
        tx.drawImage(src, bx, by, bw, bh, 0, 0, sw, sh)
        x.save()
        x.imageSmoothingEnabled = False
        x.beginPath()
        x.rect(bx, by, bw, bh)
        x.clip()
        x.drawImage(t, 0, 0, sw, sh, bx, by, sw * cell, sh * cell)
        x.restore()
    else:
        x.fillStyle = "#000"
        x.fillRect(bx, by, bw, bh)
    return src
Object.assign(RAS, {"memetext": _cbmt01_32, "deepfry": _cbmt01_33, "vhs": _cbmt01_34, "wasted": _cbmt01_35, "triggered": _cbmt01_36, "shades": _cbmt01_37, "bulge": _cbmt01_39, "speedlines": _cbmt01_40, "rainbow": _cbmt01_41, "threshold": _cbmt01_42, "emojirain": _cbmt01_43, "censor": _cbmt01_44})
# how far past the clip's own edge an effect can paint (so the picture has room for it)
room = lambda f: (f.radius * 2) if (f.type == "glow") else (((Math.abs(f.x) + Math.abs(f.y)) + (f.blur * 2)) if (f.type == "shadow") else ((f.width * 2) if (f.type == "outline") else (((f.amount + (f.wobble or 0)) + 4) if (f.type == "rgbsplit") else ((f.amp + 4) if (f.type == "wave") else 0))))
# ---------- the two effects that draw last ----------
ease = lambda t: 1 - Math.pow(1 - t, 3)
def explode(c, pic, f, e):
    u = (e.tl - f.at) / f.dur
    W = e.W
    H = e.H
    k = e.k
    cols = Math.max(4, Math.round(f.cols))
    rows = Math.max(2, Math.round((cols * H) / W))
    tw = pic.width / cols
    th = pic.height / rows
    inMode = f.mode == "in"
    if (u <= 0) and (not inMode):
        return "whole"
    if u >= 1:
        return "whole" if inMode else "gone"
    # done: pieces gone (blow apart) or the clip is whole again (come together)
    p = (1 - ease(u)) if inMode else ease(u)
    ga = c.globalAlpha
    cfor let j = 0; j < rows; j += 1:
        cfor let i = 0; i < cols; i += 1:
            const dx = (((i + 0.5) * tw) - (pic.width / 2)) / k
            const dy = (((j + 0.5) * th) - (pic.height / 2)) / k
            const len = Math.hypot(dx, dy) or 1
            const r1 = rand(i + 11, j + 5)
            const r2 = rand(i + 31, j + 17)
            const r3 = rand(i + 47, j + 61)
            const spd = (f.power * Math.max(W, H)) * (0.35 + (r1 * 0.85))
            const vx = ((dx / len) * spd) + (((r2 - 0.5) * W) * 0.3)
            const vy = ((dy / len) * spd) + (((r3 - 0.7) * H) * 0.3)
            const x = dx + (vx * p)
            const y = (dy + (vy * p)) + ((((f.gravity * H) * 0.9) * p) * p)
            const rot = (((r2 - 0.5) * 9) * f.spin) * p
            const a = clamp(u / 0.5, 0, 1) if inMode else (1 - clamp((u - 0.5) / 0.5, 0, 1))
            const s = 1 - ((0.55 * p) * r3)
            c.save()
            c.globalAlpha = ga * a
            c.translate(x, y)
            c.rotate(rot)
            c.scale(s, s)
            c.drawImage(pic, i * tw, j * th, tw, th, (((-tw) / 2) / k) - 0.4, (((-th) / 2) / k) - 0.4, (tw / k) + 0.8, (th / k) + 0.8)
            c.restore()
    c.globalAlpha = ga
    mid = (1 - u) if inMode else u
    if f.flash and (mid < 0.28):
        const a = 1 - (mid / 0.28)
        const g = c.createRadialGradient(0, 0, 0, 0, 0, Math.max(W, H) * 0.7)
        g.addColorStop(0, ("rgba(255,255,255," + (0.95 * a)) + ")")
        g.addColorStop(0.35, ("rgba(255,190,110," + (0.6 * a)) + ")")
        g.addColorStop(1, "rgba(255,120,30,0)")
        c.save()
        c.globalCompositeOperation = "lighter"
        c.fillStyle = g
        c.beginPath()
        c.arc(0, 0, Math.max(W, H) * 0.7, 0, Math.PI * 2)
        c.fill()
        c.restore()
    if f.shock and (mid < 0.6):
        const q = mid / 0.6
        c.save()
        c.globalAlpha = ga * (1 - q)
        c.lineWidth = 3 + (16 * (1 - q))
        c.strokeStyle = "#ffffff"
        c.beginPath()
        c.arc(0, 0, (ease(q) * Math.max(W, H)) * 0.85, 0, Math.PI * 2)
        c.stroke()
        c.lineWidth = 2
        c.strokeStyle = "#22d3ee"
        c.beginPath()
        c.arc(0, 0, (ease(q) * Math.max(W, H)) * 0.75, 0, Math.PI * 2)
        c.stroke()
        c.restore()
    return "pieces"
# ---------- Explosion: a procedural fireball. Hundreds of soft flame sprites fly out of the middle (as radial streaks at first, then rising flames), with a hot core, a flame ring and a shock ring ----------
FIRE_COLORS = [[255, 238, 160], [255, 222, 110], [255, 200, 70], [255, 158, 38], [255, 118, 24], [245, 112, 28], [228, 88, 24], [196, 72, 24], [150, 62, 28], [110, 52, 34]]
flames = None
# wispy flame puffs: 3 irregular shapes for each color of the ramp (a few soft blobs piled up, so no two flames look like perfect circles)
@arrow
def _cbmt01_45():
    if flames:
        return flames
    flames = []
    js(r"""FIRE_COLORS.forEach(([r, g, b], ci) => {
      const row = [];
      for (let v = 0; v < 3; v++) {
        const cv = document.createElement('canvas'); cv.width = cv.height = 64; const x = cv.getContext('2d');
        for (let n = 0; n < 5; n++) { const ox = 32 + (rand(ci * 7 + v, n * 3 + 1) - 0.5) * 22, oy = 32 + (rand(ci * 7 + v, n * 3 + 2) - 0.5) * 30, rad = 11 + rand(ci * 7 + v, n * 3 + 3) * 16, gr = x.createRadialGradient(ox, oy, 0, ox, oy, rad); gr.addColorStop(0, 'rgba(' + r + ',' + g + ',' + b + ',.85)'); gr.addColorStop(0.5, 'rgba(' + r + ',' + g + ',' + b + ',.35)'); gr.addColorStop(1, 'rgba(' + r + ',' + g + ',' + b + ',0)'); x.fillStyle = gr; x.fillRect(0, 0, 64, 64); }
        row.push(cv);
      }
      flames.push(row);
    });""")
    return flames
flameSprites = _cbmt01_45
@arrow
def _cbmt01_46(f, tl):
    if not f.repeat:
        return f.at
    every = Math.max(0.2, f.every or 3)
    t0 = tl - f.at
    if t0 < 0:
        return f.at
    cap = (f.times - 1) if (f.times > 0) else Infinity
    return f.at + (Math.min(Math.floor(t0 / every), cap) * every)
blastAt = _cbmt01_46
# Shake in bursts: how strong the shake is right now (0 to 1) and which burst it is. Without bursts it is always 1.
@arrow
def _cbmt01_47(f, tl):
    if not f.bursts:
        return [1, 0]
    every = Math.max(0.1, f.every or 2)
    len = Math.min(Math.max(0.05, f.len or 0.5), every)
    t0 = tl - (f.at or 0)
    if t0 < 0:
        return [0, 0]
    n = Math.floor(t0 / every)
    ph = t0 - (n * every)
    if ((f.times > 0) and (n >= f.times)) or (ph >= len):
        return [0, n]
    return [1 if (f.ease == False) else Math.pow(Math.sin((Math.PI * ph) / len), 0.7), n]
shakeEnv = _cbmt01_47
V.shakeEnv = shakeEnv
@arrow
def _cbmt01_48(f, tl):
    a = tl - blastAt(f, tl)
    sh = 8 if (f.shake == None) else f.shake
    if ((a < 0) or (a > 0.55)) or (not sh):
        return [0, 0]
    q = 1 - (a / 0.55)
    s = Math.floor(a * 40)
    return [(((rand(s, 31) - 0.5) * 2) * sh) * q, (((rand(s, 37) - 0.5) * 2) * sh) * q]
fireShake = _cbmt01_48
fireCv = None
# one explosion, or a repeating one: every cycle is its own blast with its own look, and a slow one can still be burning when the next starts
def fireball(c, f, env):
    if not f.repeat:
        return fireOnce(c, f, env, f.at, 7 if (f.seed == None) else f.seed)
    every = Math.max(0.2, f.every or 3)
    t0 = env.tl - f.at
    dur = f.dur or 2.4
    if t0 < 0:
        return
    cap = (f.times - 1) if (f.times > 0) else Infinity
    last = Math.min(Math.floor(t0 / every), cap)
    first = Math.max(0, Math.ceil(((t0 - dur) - 0.5) / every))
    cfor let n = first; n <= last; n += 1:
        fireOnce(c, f, env, f.at + (n * every), (7 if (f.seed == None) else f.seed) + (n * 3))
def fireOnce(c, f, env, at, seed):
    tl = env.tl
    dur = f.dur or 2.4
    a0 = tl - at
    if (a0 < 0) or (a0 > (dur + 0.5)):
        return
    U = Math.max(env.sz.w, env.sz.h) * (1 if (f.power == None) else f.power)
    inten = 1 if (f.intensity == None) else f.intensity
    spr = flameSprites()
    ga = c.globalAlpha
    ts = dur / 2.4
    const N = 4200
    # the fire is painted small (512 px across) and scaled up once: it keeps every frame fast
    SIDE = 640
    R = U * 1.2
    res = (R * 2) / SIDE
    if not fireCv:
        fireCv = document.createElement("canvas")
        fireCv.width = fireCv.height = SIDE
    x = fireCv.getContext("2d")
    x.setTransform(1, 0, 0, 1, 0, 0)
    x.globalAlpha = 1
    x.globalCompositeOperation = "source-over"
    x.clearRect(0, 0, SIDE, SIDE)
    x.setTransform(1 / res, 0, 0, 1 / res, SIDE / 2, SIDE / 2)
    RINGS = 1 if (f.twin == False) else Math.max(1, Math.min(5, Math.round(3 if (f.rings == None) else f.rings)))
    per = Math.floor(N / RINGS)
    cfor let pass_ = 0; pass_ < 2; pass_ += 1:
        x.globalCompositeOperation = "lighter" if (pass_ == 0) else "source-over"
        cfor let j = 0; j < RINGS; j += 1:
            cfor let n = 0; n < per; n += 1:
                const i = (j * per) + n
                const r1 = rand((i * 5) + 1, seed)
                const r2 = rand((i * 5) + 2, seed)
                const r3 = rand((i * 5) + 3, seed)
                const r4 = rand((i * 5) + 4, seed)
                const r5 = rand((i * 5) + 5, seed)
                # ring j starts a little after the one before it. Its flames sit in a band just behind the front of the ring, which grows outward and slows down
                const age = (a0 - ((j * 0.17) * ts)) - ((r3 * 0.05) * ts)
                const L = ((1.0 + (1.1 * r4)) * ts) * (1 if (r2 < 0.62) else 1.35)
                if (age < 0) or (age > L):
                    continue
                const q = age / L
                const hot = q < 0.22
                if (pass_ == 0) != hot:
                    continue
                const front = (U * (1.05 - (j * 0.07))) * (1 - Math.exp(((-3.4) * age) / ts))
                const tb = ((0.2 * r2) / 0.62) if (r2 < 0.62) else (0.2 + ((0.72 * (r2 - 0.62)) / 0.38))
                const rho = front * (1 - tb)
                # most flames hug the front of the ring, the rest trail behind it
                const th = ((r1 * Math.PI) * 2) + (Math.sin((age * 3) + (r5 * 9)) * 0.1)
                const settle = age / (age + 0.25)
                const wob = ((Math.sin((age * 8) + (r5 * 21)) * U) * 0.03) * settle
                const rise = (((age * age) * U) * 0.09) / ts
                const px = (Math.cos(th) * rho) + wob
                const py = (((Math.sin(th) * rho) * 0.97) - rise) + (((Math.cos((age * 6) + (r5 * 13)) * U) * 0.02) * settle)
                const size = (U * (0.016 + (0.05 * r5))) * (0.75 + (Math.min(1, age / 0.3) * 0.45))
                const early = age < (0.55 * ts)
                const streak = (1 + (4.2 * (1 - (age / (0.55 * ts))))) if early else 1
                const A = ((((Math.min(1, age / 0.035) * Math.pow(1 - q, 1.0)) * inten) * Math.pow(0.86, j)) * (0.6 + (0.4 * r4))) * (0.05 if hot else 1.15)
                if A < 0.01:
                    continue
                x.globalAlpha = Math.min(0.92, A)
                x.save()
                x.translate(px, py)
                if early:
                    x.rotate(th)
                else:
                    x.rotate((r1 - 0.5) * 0.5)
                const sp = spr[Math.min(9, Math.floor(Math.pow(q, 1.3) * 9.9))][Math.floor(r5 * 99) % 3]
                const w = (size * 2) * streak
                const h = (size * 2) * (1 if early else 1.6)
                x.drawImage(sp, (-w) / 2, (-h) / 2, w, h)
                x.restore()
    x.globalCompositeOperation = "lighter"
    x.globalAlpha = 1
    # a small hot core in the first moments, and a thin ring of flame
    if (f.flash != False) and (a0 < 0.28):
        const q = a0 / 0.28
        const rad = U * (0.05 + (0.22 * (1 - Math.pow(1 - q, 3))))
        const gr = x.createRadialGradient(0, 0, 0, 0, 0, rad)
        gr.addColorStop(0, ("rgba(255,245,190," + (0.5 * (1 - q))) + ")")
        gr.addColorStop(0.5, ("rgba(255,190,70," + (0.3 * (1 - q))) + ")")
        gr.addColorStop(1, "rgba(255,110,20,0)")
        x.fillStyle = gr
        x.beginPath()
        x.arc(0, 0, rad, 0, Math.PI * 2)
        x.fill()
    cfor let j = 0; j < RINGS; j += 1:
        const age = a0 - ((j * 0.17) * ts)
        if (age < 0) or (age > (1.1 * ts)):
            continue
        const q = age / (1.1 * ts)
        const rad = (U * (1.05 - (j * 0.07))) * (1 - Math.exp(((-3.4) * age) / ts))
        const gr = x.createRadialGradient(0, 0, Math.max(0, rad * 0.62), 0, 0, rad * 1.04)
        gr.addColorStop(0, "rgba(255,170,40,0)")
        gr.addColorStop(0.7, ("rgba(255,205,90," + Math.min(1, ((0.55 * (1 - q)) * inten) * Math.pow(0.86, j))) + ")")
        gr.addColorStop(1, "rgba(255,90,10,0)")
        x.fillStyle = gr
        x.beginPath()
        x.arc(0, 0, rad * 1.04, 0, Math.PI * 2)
        x.fill()
    if (f.shock != False) and (a0 < 0.5):
        const q = a0 / 0.5
        x.globalCompositeOperation = "source-over"
        x.globalAlpha = (1 - q) * 0.6
        x.lineWidth = 2 + (8 * (1 - q))
        x.strokeStyle = "rgba(255,238,205,1)"
        x.beginPath()
        x.arc(0, 0, U * (0.12 + (1.1 * (1 - Math.pow(1 - q, 3)))), 0, Math.PI * 2)
        x.stroke()
    x.setTransform(1, 0, 0, 1, 0, 0)
    x.globalAlpha = 1
    x.globalCompositeOperation = "source-over"
    c.save()
    c.globalAlpha = ga
    c.drawImage(fireCv, -R, -R, R * 2, R * 2)
    c.restore()
# ---------- camera layers: the same effects, but they act on the whole picture. Each layer has a start and a length (0 = until the end) ----------
CAM_NO = {"cutout": 1, "chroma": 1, "censor": 1, "shades": 1, "memetext": 1, "outline": 1, "shadow": 1}
V.camFxTypes = lambda: V.FX_ORDER.filter(lambda t: ((V.FX[t] and (not CAM_NO[t])) and (not V.FX[t].pts)) and (not V.FX[t].pick))
@arrow
def _cbmt01_49(type):
    f = V.fxNew(type, {"dur": 3})
    f.start = 0
    f.len = 0
    return f
V.camLayerNew = _cbmt01_49
@arrow
def _cbmt01_50(T):
    c = V.proj.camera
    if ((not c) or (c.on == False)) or (not c.layers):
        return []
    return c.layers.filter(lambda f: (((f.on != False) and V.FX[f.type]) and (T >= (f.start or 0))) and ((not f.len) or (T < (f.start + f.len))))
V.camLayersAt = _cbmt01_50
layA = None
layB = None
# runs every active camera layer over the finished picture src (a canvas the size of the frame) and returns the canvas holding the result
@arrow
def _cbmt01_51(src, T, list):
    P = V.proj
    if not layA:
        layA = document.createElement("canvas")
        layB = document.createElement("canvas")
    @arrow
    def _cbmt01_52(c):
        if (c.width != P.w) or (c.height != P.h):
            c.width = P.w
            c.height = P.h
    [layA, layB].forEach(_cbmt01_52)
    from_ = src
    to = layA
    @arrow
    def _cbmt01_53(f):
        x = to.getContext("2d")
        x.setTransform(1, 0, 0, 1, 0, 0)
        x.globalAlpha = 1
        x.globalCompositeOperation = "source-over"
        x.filter = "none"
        x.clearRect(0, 0, to.width, to.height)
        x.translate(P.w / 2, P.h / 2)
        @arrow
        def _cbmt01_54(p):
            p.drawImage(from_, (-P.w) / 2, (-P.h) / 2)
        V.fxDraw(x, {"id": "camera", "start": f.start or 0, "dur": f.len or 1e6, "fxs": [f]}, {"tl": T - (f.start or 0)}, {"w": P.w, "h": P.h}, _cbmt01_54, [f])
        from_ = to
        to = layB if (from_ == layA) else layA
    list.forEach(_cbmt01_53)
    return from_
V.camFxRun = _cbmt01_51
# ---------- drawing a clip that has effects ----------
@arrow
def _cbmt01_55(c, clip, st, sz, paint, list):
    tl = st.tl
    ex = list.filter(lambda f: f.type == "shatter").pop()
    fire = list.filter(lambda f: f.type == "explosion").pop()
    sh = list.filter(lambda f: f.type == "shake").pop()
    pad = Math.max(30, Math.round(Math.max(sz.w, sz.h) * 0.08))
    @arrow
    def _cbmt01_56(f):
        pad += room(f)
    list.forEach(_cbmt01_56)
    pad = Math.min(pad, 500)
    W = Math.ceil(sz.w + (pad * 2))
    H = Math.ceil(sz.h + (pad * 2))
    k = Math.min(1, 1600 / Math.max(W, H))
    sizeSlots(Math.ceil(W * k), Math.ceil(H * k))
    pic = slots[0]
    x = wipe(pic)
    x.setTransform(k, 0, 0, k, pic.width / 2, pic.height / 2)
    paint(x)
    x.setTransform(1, 0, 0, 1, 0, 0)
    const env = {"k": k, "W": W, "H": H, "sz": sz, "tl": tl, "clip": clip}
    for f in list:
        if ((((((f.type == "shatter") or (f.type == "explosion")) or (f.type == "shake")) or (f.type == "punch")) or (f.type == "spin")) or (f.type == "wiggle")) or (f.type == "flip"):
            continue
        const fn = RAS[f.type]
        if fn:
            pic = fn(pic, f, env) or pic
    c.save()
    if sh:
        const [env, burst] = shakeEnv(sh, tl)
        const amt = sh.amount * env
        const s = Math.floor(tl * sh.speed) + (burst * 101)
        const t = (tl * sh.speed) + (burst * 101)
        if amt > 0:
            c.translate(((((rand(s, 3) * (1 - (t - s))) + (rand(s + 1, 3) * (t - s))) - 0.5) * 2) * amt, ((((rand(s, 9) * (1 - (t - s))) + (rand(s + 1, 9) * (t - s))) - 0.5) * 2) * amt)
    if fire:
        const [fx, fy] = fireShake(fire, tl)
        c.translate(fx, fy)
    # meme effects that move the whole clip: Zoom Punch (a quick crash zoom that eases back) and Dizzy Spin
    @arrow
    def _cbmt01_57(f):
        if f.type == "punch":
            const every = Math.max(0.1, (f.every or 0.5) if ((f.unit == "sec") or (f.bpm == None)) else (60 / f.bpm))
            const t0 = tl - f.at
            if t0 >= 0:
                const n = Math.floor(t0 / every) if f.repeat else 0
                const u = (t0 - (n * every)) / Math.max(0.05, f.dur)
                if (u >= 0) and (u <= 1):
                    const env2 = (u / 0.15) if (u < 0.15) else (1 - ease((u - 0.15) / 0.85))
                    const z = 1 + ((f.amount - 1) * env2)
                    c.scale(z, z)
        elif f.type == "wiggle":
            # Measured from a video made in Alight Motion: every bounce has a slow, soft swell from tall to wide, then a quick pop back to tall with a small hop up. wide = 1.48 wide and 0.56 high, tall = 0.85 wide and 1.14 high (at Squash and stretch 1)
            const t0 = tl - (f.at or 0)
            if t0 >= 0:
                const T = 1 / Math.max(0.3, f.speed if ((f.unit == "sec") or (f.bpm == None)) else (f.bpm / 60))
                const a = f.amount
                const popP = clamp((29 if (f.pop == None) else f.pop) / 100, 0.08, 0.6)
                const cyc = Math.floor(t0 / T)
                const q0 = (t0 - (cyc * T)) / T
                const rev = not (not f.reverse)
                const q = (1 - q0) if rev else q0
                # Reverse plays each bounce backwards: a slow stretch up, then a quick drop down. Where the clip sits does not change.
                if not ((f.times > 0) and (cyc >= f.times)):
                    const sm = lambda x: (x * x) * (3 - (2 * x))
                    const soft = lambda x, k: ((1 - k) * x) + (k * sm(x))
                    const wide = [1 + (0.48 * a), 1 - (0.44 * a)]
                    const tall = [1 - (0.15 * a), 1 + (0.14 * a)]
                    const hopPx = ((f.hop or 0) / 100) * sz.h
                    const sinkPx = ((f.sink or 0) / 100) * sz.h
                    let sx
                    let sy
                    let dy = 0
                    if q < popP:
                        const u = soft(q / popP, 1)
                        const from_ = [1, 1] if ((cyc == 0) and (not rev)) else wide
                        sx = from_[0] + ((tall[0] - from_[0]) * u)
                        sy = from_[1] + ((tall[1] - from_[1]) * u)
                    else:
                        const u = soft((q - popP) / (1 - popP), 0.8)
                        const st = [1, 1] if ((cyc == 0) and rev) else wide
                        sx = tall[0] + ((st[0] - tall[0]) * u)
                        sy = tall[1] + ((st[1] - tall[1]) * u)
                        dy = sinkPx * Math.sin((Math.PI * (q - popP)) / (1 - popP))
                    const lead = 0.06
                    const w = (q + lead) / (popP + lead)
                    if (w >= 0) and (w <= 1):
                        dy -= hopPx * Math.sin(Math.PI * w)
                    elif q > (1 - lead):
                        dy -= hopPx * Math.sin((Math.PI * ((q - 1) + lead)) / (popP + lead))
                    const foot = 0 if (f.anchor == "center") else (sz.h / 2)
                    c.translate(0, foot + dy)
                    c.scale(sx, sy)
                    c.translate(0, -foot)
        elif f.type == "flip":
            # the width goes 1 -> -1 (or back) around the middle, easing in and out; the clip is edge-on for a moment halfway
            const D = 1 / Math.max(0.1, (f.speed or 1.5) if ((f.unit == "sec") or (f.bpm == None)) else (f.bpm / 60))
            const gap = 1e9 if (f.repeat == False) else Math.max(0, 0.5 if (f.wait == None) else f.wait)
            const per = D + gap
            const t0 = tl - (f.at or 0)
            if t0 >= 0:
                const n = Math.floor(t0 / per)
                const q = Math.min(1, (t0 - (n * per)) / D)
                const done = Math.min(n, f.times) if (f.times > 0) else n
                if not ((f.times > 0) and (n >= f.times)):
                    const e = ((2 * q) * q) if (q < 0.5) else (1 - (Math.pow(((-2) * q) + 2, 2) / 2))
                    c.scale(((-1) if (done % 2) else 1) * (1 - (2 * e)), 1)
                else:
                    # the sign of the scale is what flips the picture
                    c.scale((-1) if (f.times % 2) else 1, 1)
        elif f.type == "spin":
            c.rotate((((Math.sin(((tl * f.speed) * Math.PI) * 2) * f.angle) * Math.PI) / 180) if f.wobble else (((tl * f.speed) * Math.PI) * 2))
    list.forEach(_cbmt01_57)
    whole = True
    if ex:
        whole = explode(c, pic, ex, env) == "whole"
    if whole:
        c.drawImage(pic, 0, 0, pic.width, pic.height, (-W) / 2, (-H) / 2, W, H)
    if fire:
        fireball(c, fire, env)
    c.restore()
V.fxDraw = _cbmt01_55
