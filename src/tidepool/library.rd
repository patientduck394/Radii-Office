# radix: js
# Tidepool library: the sprites and backdrops that come with the app (all drawn here as SVG), sounds made by a tiny synthesizer, and example projects.
# Everything is original artwork for Radii Office (Uncopyright).
def fn_global_ema6(global_):
    use strict
    def svgUri(svg):
        return "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
    def wrap(w, h, body):
        return "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + w + "\" height=\"" + h + "\" viewBox=\"0 0 " + w + " " + h + "\">" + body + "</svg>"
    def eye(x, y, r):
        return "<circle cx=\"" + x + "\" cy=\"" + y + "\" r=\"" + r + "\" fill=\"#fff\"/><circle cx=\"" + (x + r * 0.25) + "\" cy=\"" + y + "\" r=\"" + r * 0.5 + "\" fill=\"#1e293b\"/>"
    # ---------- sprites: [name, [[costume name, w, h, svg body]...]] ----------
    SPRITES = [["Goldfish", [["swim-a", 96, 64, "<path d=\"M8 32 L30 14 L30 50Z\" fill=\"#f59e0b\"/><ellipse cx=\"58\" cy=\"32\" rx=\"32\" ry=\"22\" fill=\"#fbbf24\"/><path d=\"M50 12 Q60 2 72 12Z\" fill=\"#f59e0b\"/><path d=\"M52 50 Q58 60 68 50Z\" fill=\"#f59e0b\"/>" + eye(74, 26, 5) + "<path d=\"M84 36 Q88 38 86 42\" stroke=\"#b45309\" stroke-width=\"2\" fill=\"none\" stroke-linecap=\"round\"/>"], ["swim-b", 96, 64, "<path d=\"M8 22 L30 28 L30 40 L8 46Z\" fill=\"#f59e0b\"/><ellipse cx=\"58\" cy=\"32\" rx=\"32\" ry=\"22\" fill=\"#fbbf24\"/><path d=\"M50 12 Q60 2 72 12Z\" fill=\"#f59e0b\"/><path d=\"M52 50 Q58 60 68 50Z\" fill=\"#f59e0b\"/>" + eye(74, 26, 5) + "<path d=\"M82 38 Q88 40 86 44\" stroke=\"#b45309\" stroke-width=\"2\" fill=\"none\" stroke-linecap=\"round\"/>"]]], ["Crab", [["claws-down", 100, 76, "<g stroke=\"#b91c1c\" stroke-width=\"5\" stroke-linecap=\"round\" fill=\"none\"><path d=\"M24 48 L8 60M30 54 L16 68M76 48 L92 60M70 54 L84 68\"/></g><ellipse cx=\"50\" cy=\"48\" rx=\"30\" ry=\"20\" fill=\"#ef4444\"/><path d=\"M26 40 Q10 30 14 18 Q22 14 28 28Z\" fill=\"#dc2626\"/><path d=\"M74 40 Q90 30 86 18 Q78 14 72 28Z\" fill=\"#dc2626\"/>" + eye(40, 32, 6) + eye(60, 32, 6) + "<path d=\"M42 54 Q50 60 58 54\" stroke=\"#7f1d1d\" stroke-width=\"3\" fill=\"none\" stroke-linecap=\"round\"/>"], ["claws-up", 100, 76, "<g stroke=\"#b91c1c\" stroke-width=\"5\" stroke-linecap=\"round\" fill=\"none\"><path d=\"M24 48 L8 60M30 54 L16 68M76 48 L92 60M70 54 L84 68\"/></g><ellipse cx=\"50\" cy=\"48\" rx=\"30\" ry=\"20\" fill=\"#ef4444\"/><path d=\"M26 38 Q4 30 8 8 Q20 6 28 26Z\" fill=\"#dc2626\"/><path d=\"M74 38 Q96 30 92 8 Q80 6 72 26Z\" fill=\"#dc2626\"/>" + eye(40, 32, 6) + eye(60, 32, 6) + "<path d=\"M42 54 Q50 60 58 54\" stroke=\"#7f1d1d\" stroke-width=\"3\" fill=\"none\" stroke-linecap=\"round\"/>"]]], ["Starfish", [["star-a", 80, 80, "<path d=\"M40 4 L49 29 L76 30 L55 47 L62 74 L40 58 L18 74 L25 47 L4 30 L31 29Z\" fill=\"#fb7185\" stroke=\"#e11d48\" stroke-width=\"3\" stroke-linejoin=\"round\"/><circle cx=\"40\" cy=\"38\" r=\"3\" fill=\"#fecdd3\"/><circle cx=\"32\" cy=\"30\" r=\"2\" fill=\"#fecdd3\"/><circle cx=\"48\" cy=\"30\" r=\"2\" fill=\"#fecdd3\"/>"], ["star-b", 80, 80, "<g transform=\"rotate(18 40 40)\"><path d=\"M40 4 L49 29 L76 30 L55 47 L62 74 L40 58 L18 74 L25 47 L4 30 L31 29Z\" fill=\"#fb7185\" stroke=\"#e11d48\" stroke-width=\"3\" stroke-linejoin=\"round\"/><circle cx=\"40\" cy=\"38\" r=\"3\" fill=\"#fecdd3\"/></g>"]]], ["Beach Ball", [["ball-a", 72, 72, "<circle cx=\"36\" cy=\"36\" r=\"32\" fill=\"#fff\" stroke=\"#334155\" stroke-width=\"3\"/><path d=\"M36 36 L36 4 A32 32 0 0 1 64 20Z\" fill=\"#ef4444\"/><path d=\"M36 36 L64 20 A32 32 0 0 1 64 52Z\" fill=\"#fbbf24\"/><path d=\"M36 36 L64 52 A32 32 0 0 1 36 68Z\" fill=\"#22c55e\"/><path d=\"M36 36 L36 68 A32 32 0 0 1 8 52Z\" fill=\"#3b82f6\"/><path d=\"M36 36 L8 52 A32 32 0 0 1 8 20Z\" fill=\"#a855f7\"/><circle cx=\"36\" cy=\"36\" r=\"5\" fill=\"#fff\"/><path d=\"M22 14 A28 28 0 0 1 40 6\" stroke=\"#ffffffaa\" stroke-width=\"4\" fill=\"none\" stroke-linecap=\"round\"/>"], ["ball-b", 72, 72, "<g transform=\"rotate(36 36 36)\"><circle cx=\"36\" cy=\"36\" r=\"32\" fill=\"#fff\" stroke=\"#334155\" stroke-width=\"3\"/><path d=\"M36 36 L36 4 A32 32 0 0 1 64 20Z\" fill=\"#ef4444\"/><path d=\"M36 36 L64 20 A32 32 0 0 1 64 52Z\" fill=\"#fbbf24\"/><path d=\"M36 36 L64 52 A32 32 0 0 1 36 68Z\" fill=\"#22c55e\"/><path d=\"M36 36 L36 68 A32 32 0 0 1 8 52Z\" fill=\"#3b82f6\"/><path d=\"M36 36 L8 52 A32 32 0 0 1 8 20Z\" fill=\"#a855f7\"/><circle cx=\"36\" cy=\"36\" r=\"5\" fill=\"#fff\"/></g>"]]], ["Rubber Duck", [["duck-a", 84, 76, "<ellipse cx=\"42\" cy=\"52\" rx=\"34\" ry=\"20\" fill=\"#fde047\"/><circle cx=\"56\" cy=\"26\" r=\"17\" fill=\"#fde047\"/><path d=\"M70 24 L84 28 L70 33Z\" fill=\"#fb923c\"/>" + eye(60, 21, 4) + "<path d=\"M16 46 Q26 62 44 56 Q30 56 22 44Z\" fill=\"#facc15\"/>"], ["duck-b", 84, 76, "<ellipse cx=\"42\" cy=\"54\" rx=\"34\" ry=\"19\" fill=\"#fde047\"/><circle cx=\"56\" cy=\"26\" r=\"17\" fill=\"#fde047\"/><path d=\"M70 22 L84 24 L70 31Z\" fill=\"#fb923c\"/><path d=\"M56 20 Q60 16 64 20\" stroke=\"#1e293b\" stroke-width=\"3\" fill=\"none\" stroke-linecap=\"round\"/><path d=\"M14 40 Q24 62 44 58 Q28 56 20 40Z\" fill=\"#facc15\"/>"]]], ["Rocket", [["rocket-a", 56, 96, "<path d=\"M28 4 Q46 24 44 62 L12 62 Q10 24 28 4Z\" fill=\"#e2e8f0\" stroke=\"#64748b\" stroke-width=\"2\"/><circle cx=\"28\" cy=\"34\" r=\"8\" fill=\"#38bdf8\" stroke=\"#0369a1\" stroke-width=\"2\"/><path d=\"M12 50 L0 70 L12 66Z M44 50 L56 70 L44 66Z\" fill=\"#ef4444\"/><path d=\"M18 62 L38 62 L34 72 L22 72Z\" fill=\"#475569\"/><path d=\"M22 72 Q28 94 34 72Z\" fill=\"#fb923c\"/>"], ["rocket-b", 56, 96, "<path d=\"M28 4 Q46 24 44 62 L12 62 Q10 24 28 4Z\" fill=\"#e2e8f0\" stroke=\"#64748b\" stroke-width=\"2\"/><circle cx=\"28\" cy=\"34\" r=\"8\" fill=\"#38bdf8\" stroke=\"#0369a1\" stroke-width=\"2\"/><path d=\"M12 50 L0 70 L12 66Z M44 50 L56 70 L44 66Z\" fill=\"#ef4444\"/><path d=\"M18 62 L38 62 L34 72 L22 72Z\" fill=\"#475569\"/><path d=\"M20 72 Q28 90 36 72Z\" fill=\"#fde047\"/>"]]], ["Robot", [["robot-a", 64, 88, "<rect x=\"30\" y=\"2\" width=\"4\" height=\"12\" fill=\"#64748b\"/><circle cx=\"32\" cy=\"4\" r=\"4\" fill=\"#f43f5e\"/><rect x=\"10\" y=\"14\" width=\"44\" height=\"34\" rx=\"10\" fill=\"#94a3b8\" stroke=\"#475569\" stroke-width=\"3\"/><circle cx=\"23\" cy=\"30\" r=\"6\" fill=\"#22d3ee\"/><circle cx=\"41\" cy=\"30\" r=\"6\" fill=\"#22d3ee\"/><rect x=\"22\" y=\"40\" width=\"20\" height=\"4\" rx=\"2\" fill=\"#475569\"/><rect x=\"14\" y=\"52\" width=\"36\" height=\"28\" rx=\"6\" fill=\"#cbd5e1\" stroke=\"#475569\" stroke-width=\"3\"/><rect x=\"20\" y=\"82\" width=\"8\" height=\"6\" fill=\"#475569\"/><rect x=\"36\" y=\"82\" width=\"8\" height=\"6\" fill=\"#475569\"/>"], ["robot-b", 64, 88, "<rect x=\"30\" y=\"2\" width=\"4\" height=\"12\" fill=\"#64748b\"/><circle cx=\"32\" cy=\"4\" r=\"4\" fill=\"#facc15\"/><rect x=\"10\" y=\"14\" width=\"44\" height=\"34\" rx=\"10\" fill=\"#94a3b8\" stroke=\"#475569\" stroke-width=\"3\"/><rect x=\"17\" y=\"27\" width=\"12\" height=\"6\" rx=\"3\" fill=\"#22d3ee\"/><rect x=\"35\" y=\"27\" width=\"12\" height=\"6\" rx=\"3\" fill=\"#22d3ee\"/><path d=\"M22 42 Q32 48 42 42\" stroke=\"#475569\" stroke-width=\"4\" fill=\"none\" stroke-linecap=\"round\"/><rect x=\"14\" y=\"52\" width=\"36\" height=\"28\" rx=\"6\" fill=\"#cbd5e1\" stroke=\"#475569\" stroke-width=\"3\"/><rect x=\"20\" y=\"82\" width=\"8\" height=\"6\" fill=\"#475569\"/><rect x=\"36\" y=\"82\" width=\"8\" height=\"6\" fill=\"#475569\"/>"]]], ["Balloon", [["balloon-a", 56, 88, "<path d=\"M28 2 Q54 4 52 32 Q50 52 30 58 L26 58 Q6 52 4 32 Q2 4 28 2Z\" fill=\"#a78bfa\"/><path d=\"M22 58 L28 66 L34 58Z\" fill=\"#7c3aed\"/><path d=\"M28 66 Q20 76 28 86\" stroke=\"#64748b\" stroke-width=\"2\" fill=\"none\"/><path d=\"M14 18 Q16 10 24 8\" stroke=\"#ffffff99\" stroke-width=\"4\" fill=\"none\" stroke-linecap=\"round\"/>"]]], ["Turtle", [["turtle-a", 92, 64, "<ellipse cx=\"46\" cy=\"36\" rx=\"30\" ry=\"22\" fill=\"#22c55e\" stroke=\"#15803d\" stroke-width=\"3\"/><path d=\"M30 24 L46 20 L62 24 L66 38 L46 48 L26 38Z\" fill=\"#86efac\" stroke=\"#15803d\" stroke-width=\"2\"/><circle cx=\"80\" cy=\"30\" r=\"10\" fill=\"#4ade80\" stroke=\"#15803d\" stroke-width=\"2\"/>" + eye(83, 27, 3) + "<ellipse cx=\"28\" cy=\"56\" rx=\"9\" ry=\"6\" fill=\"#4ade80\"/><ellipse cx=\"64\" cy=\"56\" rx=\"9\" ry=\"6\" fill=\"#4ade80\"/><path d=\"M16 36 L4 40 L16 42Z\" fill=\"#4ade80\"/>"], ["turtle-b", 92, 64, "<ellipse cx=\"46\" cy=\"36\" rx=\"30\" ry=\"22\" fill=\"#22c55e\" stroke=\"#15803d\" stroke-width=\"3\"/><path d=\"M30 24 L46 20 L62 24 L66 38 L46 48 L26 38Z\" fill=\"#86efac\" stroke=\"#15803d\" stroke-width=\"2\"/><circle cx=\"80\" cy=\"30\" r=\"10\" fill=\"#4ade80\" stroke=\"#15803d\" stroke-width=\"2\"/>" + eye(83, 27, 3) + "<ellipse cx=\"22\" cy=\"54\" rx=\"9\" ry=\"6\" fill=\"#4ade80\"/><ellipse cx=\"70\" cy=\"54\" rx=\"9\" ry=\"6\" fill=\"#4ade80\"/><path d=\"M16 36 L4 34 L16 42Z\" fill=\"#4ade80\"/>"]]], ["Cloud", [["cloud-a", 120, 64, "<path d=\"M24 56 Q4 56 6 40 Q8 26 24 28 Q26 6 50 8 Q66 8 72 22 Q82 14 96 22 Q108 28 104 42 Q114 56 98 56Z\" fill=\"#fff\" stroke=\"#bfdbfe\" stroke-width=\"3\" stroke-linejoin=\"round\"/>"]]], ["Ball", [["ball", 48, 48, "<circle cx=\"24\" cy=\"24\" r=\"21\" fill=\"#3b82f6\" stroke=\"#1d4ed8\" stroke-width=\"3\"/><path d=\"M12 14 A16 16 0 0 1 24 8\" stroke=\"#bfdbfe\" stroke-width=\"4\" fill=\"none\" stroke-linecap=\"round\"/>"]]], ["Block", [["block", 48, 48, "<rect x=\"3\" y=\"3\" width=\"42\" height=\"42\" rx=\"9\" fill=\"#fb923c\" stroke=\"#c2410c\" stroke-width=\"3\"/><path d=\"M10 12 L36 12\" stroke=\"#fed7aa\" stroke-width=\"4\" stroke-linecap=\"round\"/>"]]]]
    # ---------- backdrops ----------
    def BD(name, body):
        return [name, wrap(480, 360, body)]
    def fn_2():
        s = ""
        cfor let x = 0; x <= 480; x += 24:
            s += "<path d=\"M" + x + " 0V360\"/>"
        cfor let y = 0; y <= 360; y += 24:
            s += "<path d=\"M0 " + y + "H480\"/>"
        return s
    BACKDROPS = [BD("Blank", "<rect width=\"480\" height=\"360\" fill=\"#ffffff\"/>"), BD("Pool Deck", "<defs><linearGradient id=\"w\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"#7dd3fc\"/><stop offset=\"1\" stop-color=\"#0ea5e9\"/></linearGradient></defs><rect width=\"480\" height=\"360\" fill=\"url(#w)\"/><g stroke=\"#ffffff55\" stroke-width=\"2\" fill=\"none\"><path d=\"M0 70 Q60 50 120 70 T240 70 T360 70 T480 70\"/><path d=\"M0 150 Q60 130 120 150 T240 150 T360 150 T480 150\"/><path d=\"M0 230 Q60 210 120 230 T240 230 T360 230 T480 230\"/></g><rect y=\"300\" width=\"480\" height=\"60\" fill=\"#fde68a\"/><path d=\"M0 300 H480\" stroke=\"#fbbf24\" stroke-width=\"4\"/><g stroke=\"#f59e0b55\" stroke-width=\"2\"><path d=\"M80 300 V360M160 300 V360M240 300 V360M320 300 V360M400 300 V360\"/></g>"), BD("Sunset", "<defs><linearGradient id=\"s\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"#6d28d9\"/><stop offset=\".5\" stop-color=\"#f472b6\"/><stop offset=\"1\" stop-color=\"#fdba74\"/></linearGradient></defs><rect width=\"480\" height=\"360\" fill=\"url(#s)\"/><circle cx=\"240\" cy=\"230\" r=\"60\" fill=\"#fde047\"/><rect y=\"250\" width=\"480\" height=\"110\" fill=\"#1e3a8a\"/><path d=\"M180 262 H300M200 280 H280M215 298 H265\" stroke=\"#fde04799\" stroke-width=\"5\" stroke-linecap=\"round\"/>"), BD("Night Sky", "<rect width=\"480\" height=\"360\" fill=\"#0f172a\"/><g fill=\"#fff\"><circle cx=\"40\" cy=\"40\" r=\"2\"/><circle cx=\"120\" cy=\"90\" r=\"1.5\"/><circle cx=\"200\" cy=\"30\" r=\"2\"/><circle cx=\"300\" cy=\"70\" r=\"1.5\"/><circle cx=\"390\" cy=\"35\" r=\"2.5\"/><circle cx=\"440\" cy=\"120\" r=\"1.5\"/><circle cx=\"70\" cy=\"170\" r=\"1.5\"/><circle cx=\"250\" cy=\"150\" r=\"2\"/><circle cx=\"350\" cy=\"200\" r=\"1.5\"/><circle cx=\"150\" cy=\"240\" r=\"2\"/><circle cx=\"420\" cy=\"270\" r=\"2\"/><circle cx=\"60\" cy=\"300\" r=\"1.5\"/><circle cx=\"280\" cy=\"310\" r=\"2\"/></g><circle cx=\"390\" cy=\"70\" r=\"26\" fill=\"#fef3c7\"/><circle cx=\"400\" cy=\"62\" r=\"22\" fill=\"#0f172a\"/>"), BD("Meadow", "<defs><linearGradient id=\"k\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"#bae6fd\"/><stop offset=\"1\" stop-color=\"#e0f2fe\"/></linearGradient></defs><rect width=\"480\" height=\"360\" fill=\"url(#k)\"/><path d=\"M0 250 Q120 200 240 240 T480 230 V360 H0Z\" fill=\"#86efac\"/><path d=\"M0 300 Q140 260 280 296 T480 290 V360 H0Z\" fill=\"#4ade80\"/>"), BD("Underwater", "<defs><linearGradient id=\"u\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"#38bdf8\"/><stop offset=\"1\" stop-color=\"#1e3a8a\"/></linearGradient></defs><rect width=\"480\" height=\"360\" fill=\"url(#u)\"/><g fill=\"#ffffff44\"><circle cx=\"60\" cy=\"300\" r=\"8\"/><circle cx=\"80\" cy=\"260\" r=\"5\"/><circle cx=\"400\" cy=\"320\" r=\"9\"/><circle cx=\"420\" cy=\"270\" r=\"6\"/><circle cx=\"250\" cy=\"200\" r=\"4\"/></g><path d=\"M0 330 Q60 300 120 330 T240 330 T360 330 T480 330 V360 H0Z\" fill=\"#fcd34d\"/><path d=\"M70 330 Q60 290 76 262 M76 330 Q88 300 84 276\" stroke=\"#16a34a\" stroke-width=\"6\" fill=\"none\" stroke-linecap=\"round\"/>"), BD("XY Grid", "<rect width=\"480\" height=\"360\" fill=\"#fff\"/><g stroke=\"#e2e8f0\" stroke-width=\"1\">" + fn_2() + "</g><path d=\"M240 0V360M0 180H480\" stroke=\"#0ea5e9\" stroke-width=\"2\"/><g font-family=\"system-ui\" font-size=\"11\" fill=\"#64748b\"><text x=\"246\" y=\"12\">180</text><text x=\"246\" y=\"356\">-180</text><text x=\"4\" y=\"174\">-240</text><text x=\"446\" y=\"174\">240</text><text x=\"246\" y=\"194\">0</text></g>")]
    # ---------- sounds (a small synthesizer that writes WAV files) ----------
    def wavUri(samples, rate):
        n = samples.length
        buf = ArrayBuffer(44 + n * 2)
        v = DataView(buf)
        def w(o, s):
            cfor let i = 0; i < s.length; i += 1:
                v.setUint8(o + i, s.charCodeAt(i))
        w(0, "RIFF")
        v.setUint32(4, 36 + n * 2, True)
        w(8, "WAVE")
        w(12, "fmt ")
        v.setUint32(16, 16, True)
        v.setUint16(20, 1, True)
        v.setUint16(22, 1, True)
        v.setUint32(24, rate, True)
        v.setUint32(28, rate * 2, True)
        v.setUint16(32, 2, True)
        v.setUint16(34, 16, True)
        w(36, "data")
        v.setUint32(40, n * 2, True)
        for i in range(n):
            v.setInt16(44 + i * 2, Math.max(-1, Math.min(1, samples[i])) * 32767, True)
        bytes = Uint8Array(buf)
        s = ""
        for i in range(0, bytes.length, 8192):
            s += String.fromCharCode.apply(None, bytes.subarray(i, i + 8192))
        return "data:audio/wav;base64," + btoa(s)
    def synth(secs, fn):
        rate = 22050
        n = Math.floor(secs * rate)
        a = Float32Array(n)
        for i in range(n):
            a[i] = fn(i / rate, i / n)
        return wavUri(a, rate)
    def env(k, a, r):
        return Math.min(1, k / a) * Math.pow(1 - k, r)
    def fn_3():
        def synth_fn_t(t, k):
            return Math.sin(2 * Math.PI * (700 - 500 * k) * t) * env(k, 0.02, 2) * 0.7
        return synth(0.18, synth_fn_t)
    def fn_4():
        def synth_fn_t_2(t, k):
            return Math.sin(2 * Math.PI * (200 + 120 * Math.sin(k * 18) * (1 - k) + 100 * (1 - k)) * t * 3) * env(k, 0.02, 1.2) * 0.6
        return synth(0.6, synth_fn_t_2)
    def fn_5():
        def synth_fn_t_3(t, k):
            return ((900 - 800 * k) * t % 1 * 2 - 1) * env(k, 0.01, 1.5) * 0.4
        return synth(0.35, synth_fn_t_3)
    def fn_6():
        def synth_fn_t_4(t, k):
            return (Math.sin(2 * Math.PI * 880 * t) + 0.5 * Math.sin(2 * Math.PI * 1320 * t) + 0.25 * Math.sin(2 * Math.PI * 1760 * t)) * env(k, 0.005, 3) * 0.3
        return synth(1.1, synth_fn_t_4)
    def fn_7():
        def synth_fn_t_5(t, k):
            return (1 if Math.sin(2 * Math.PI * (988 if k < 0.3 else 1319) * t) > 0 else -1) * env(k, 0.01, 1) * 0.25
        return synth(0.3, synth_fn_t_5)
    def fn_8():
        def synth_fn_t_6(t, k):
            return (Math.sin(2 * Math.PI * (160 - 110 * k) * t * 2) * 0.9 + (Math.random() * 2 - 1) * 0.2 * (1 - k)) * env(k, 0.003, 3) * 0.8
        return synth(0.4, synth_fn_t_6)
    def fn_9():
        last = 0
        def synth_fn_t_7(t, k):
            last += (Math.random() * 2 - 1 - last) * (0.05 + 0.3 * Math.sin(k * Math.PI))
            return last * Math.sin(k * Math.PI) * 1.2
        return synth(0.7, synth_fn_t_7)
    def fn_10():
        last = 0
        def synth_fn_t_8(t, k):
            last += (Math.random() * 2 - 1 - last) * 0.5
            return last * env(k, 0.01, 2) * 0.8
        return synth(0.55, synth_fn_t_8)
    SOUNDS = [["Pop", fn_3], ["Boing", fn_4], ["Laser", fn_5], ["Chime", fn_6], ["Coin", fn_7], ["Drum", fn_8], ["Whoosh", fn_9], ["Splash", fn_10]]
    # ---------- building blocks of projects ----------
    uid = 0
    def nid():
        return "b" + (++uid).toString(36) + Math.random().toString(36).slice(2, 5)
    def b(op, args, subs):
        return {"id": nid(), "op": op, "args": args or {}, "subs": subs or {}}
    def chain(*bs):
        bs = bs.filter(Boolean)
        cfor let i = 0; i < bs.length - 1; i += 1:
            bs[i].next = bs[i + 1]
        return bs[0]
    def script(x, y, *bs):
        return {"x": x, "y": y, "b": chain(*bs)}
    def R(op, args):
        return {"id": nid(), "op": op, "args": args or {}}
    # a reporter to drop in a slot
    def V(name):
        return {"id": nid(), "op": "var", "args": {"name": name}}
    def costumeOf(def_):
        return {"name": def_[0], "src": svgUri(wrap(def_[1], def_[2], def_[3])), "w": def_[1], "h": def_[2], "cx": def_[1] / 2, "cy": def_[2] / 2, "res": 1}
    def spriteNamed(name, over):
        def find_s(s):
            return s[0] == name
        d = SPRITES.find(find_s) or SPRITES[0]
        return Object.assign({"id": "s" + nid(), "name": d[0], "costumes": d[1].map(costumeOf), "cur": 0, "sounds": [], "scripts": [], "vars": {}, "lists": {}, "x": 0, "y": 0, "dir": 90, "size": 100, "visible": True, "rot": "all", "drag": False, "layer": 1}, over or {})
    def backdrop(name):
        def find_x(x):
            return x[0] == name
        d = BACKDROPS.find(find_x) or BACKDROPS[0]
        return {"name": d[0], "src": svgUri(d[1]), "w": 480, "h": 360, "cx": 240, "cy": 180, "res": 1}
    def stage(bdName):
        return {"id": "stage", "name": "Stage", "isStage": True, "costumes": [backdrop(bdName or "Blank")], "cur": 0, "sounds": [], "scripts": [], "vars": {}, "lists": {}}
    def soundOf(name):
        def find_s_2(s):
            return s[0] == name
        d = SOUNDS.find(find_s_2)
        return {"name": d[0], "src": d[1]()}
    def blank():
        p = {"v": 1, "name": "My project", "targets": [stage("Blank"), spriteNamed("Goldfish", {"name": "Goldfish"})], "vars": {}, "lists": {}, "procs": {}, "monitors": {}, "settings": {}}
        return p
    # ---------- example projects ----------
    def hello__tide_():
        fish = spriteNamed("Goldfish", {"x": -120})
        fish.scripts.push(script(30, 30, b("when_flag"), b("say_for", {"text": "Hello, tide!", "secs": 2}), b("repeat", {"n": 10}, {"sub": chain(b("move", {"steps": 24}), b("next_costume"))}), b("say", {"text": "Click me!"})), script(30, 330, b("when_clicked"), b("start_sound", {"s": "Pop"}), b("turn_r", {"deg": 360})))
        fish.sounds.push(soundOf("Pop"))
        return {"v": 1, "name": "Hello, tide!", "targets": [stage("Pool Deck"), fish], "vars": {}, "lists": {}, "procs": {}, "monitors": {}, "settings": {}}
    def catch_the_starfish():
        duck = spriteNamed("Rubber Duck", {"name": "Duck", "x": 0, "y": -130, "size": 70})
        star = spriteNamed("Starfish", {"name": "Starfish", "x": 0, "y": 150, "size": 55})
        duck.sounds.push(soundOf("Coin"))
        duck.scripts.push(script(20, 20, b("when_flag"), b("set_var", {"var": "score", "v": 0}), b("set_var", {"var": "lives", "v": 3}), b("goto_xy", {"x": 0, "y": -130}), b("forever", {}, {"sub": chain(b("goto_xy", {"x": R("mouse_x"), "y": -130}))})))
        star.scripts.push(script(20, 20, b("when_flag"), b("goto_xy", {"x": R("random", {"from": -200, "to": 200}), "y": 160}), b("forever", {}, {"sub": chain(b("change_y", {"n": -6}), b("next_costume"), b("if", {"cond": R("touching", {"what": "Duck"})}, {"sub": chain(b("change_var", {"var": "score", "n": 1}), b("goto_xy", {"x": R("random", {"from": -200, "to": 200}), "y": 160}))}), b("if", {"cond": R("lt", {"a": R("y_pos"), "b": -170})}, {"sub": chain(b("change_var", {"var": "lives", "n": -1}), b("goto_xy", {"x": R("random", {"from": -200, "to": 200}), "y": 160}))}), b("if", {"cond": R("lt", {"a": V("lives"), "b": 1})}, {"sub": chain(b("say", {"text": "Game over!"}), b("stop", {"what": "all"}))}))})))
        return {"v": 1, "name": "Catch the starfish", "targets": [stage("Underwater"), duck, star], "vars": {"score": 0, "lives": 3}, "lists": {}, "procs": {}, "monitors": {"v:score": {"kind": "v", "name": "score", "x": 6, "y": 6, "visible": True}, "v:lives": {"kind": "v", "name": "lives", "x": 6, "y": 32, "visible": True}}, "settings": {}}
    def spirograph():
        ball = spriteNamed("Ball", {"name": "Pen", "size": 30})
        ball.scripts.push(script(20, 20, b("when_flag"), b("pen_clear"), b("pen_size_set", {"n": 2}), b("pen_down"), b("repeat", {"n": 90}, {"sub": chain(b("move", {"steps": 150}), b("turn_r", {"deg": 144}), b("pen_change", {"p": "color", "v": 2}), b("move", {"steps": 10}), b("turn_r", {"deg": 4}))}), b("pen_up"), b("hide")))
        ball.scripts[0].b.next = chain(b("goto_xy", {"x": 0, "y": 0}), b("show"), b("pen_clear"), b("pen_size_set", {"n": 2}), b("pen_set", {"p": "saturation", "v": 80}), b("pen_down"), b("repeat", {"n": 90}, {"sub": chain(b("move", {"steps": 120}), b("turn_r", {"deg": 144}), b("pen_change", {"p": "color", "v": 2}), b("move", {"steps": 8}), b("turn_r", {"deg": 4}))}), b("pen_up"), b("hide"))
        return {"v": 1, "name": "Spirograph", "targets": [stage("Night Sky"), ball], "vars": {}, "lists": {}, "procs": {}, "monitors": {}, "settings": {"turbo": True}}
    def fish_school__clones_():
        fish = spriteNamed("Goldfish", {"name": "Fish", "size": 50, "x": -240, "y": 0})
        fish.scripts.push(script(20, 20, b("when_flag"), b("hide"), b("repeat", {"n": 12}, {"sub": chain(b("create_clone", {"of": "_myself_"}), b("wait", {"secs": 0.3}))})), script(20, 220, b("when_clone"), b("show"), b("goto_xy", {"x": -230, "y": R("random", {"from": -150, "to": 150})}), b("set_var", {"var": "speed", "v": R("random", {"from": 2, "to": 7})}), b("repeat_until", {"cond": R("gt", {"a": R("x_pos"), "b": 230})}, {"sub": chain(b("move", {"steps": V("speed")}), b("next_costume"))}), b("delete_clone")))
        fish.vars.speed = 3
        return {"v": 1, "name": "Fish school", "targets": [stage("Underwater"), fish], "vars": {}, "lists": {}, "procs": {}, "monitors": {}, "settings": {}}
    def polygons__my_block_():
        pen = spriteNamed("Ball", {"name": "Pen", "size": 25})
        procs = {"p1": {"id": "p1", "name": "polygon", "params": [{"name": "sides", "type": "n"}, {"name": "length", "type": "n"}], "kind": "stack", "warp": True}}
        pen.scripts.push({"x": 20, "y": 20, "b": chain({"id": nid(), "op": "proc_def", "procId": "p1", "args": {}}, b("pen_down"), b("repeat", {"n": {"id": nid(), "op": "arg", "args": {"name": "sides"}}}, {"sub": chain(b("move", {"steps": {"id": nid(), "op": "arg", "args": {"name": "length"}}}), b("turn_r", {"deg": R("div", {"a": 360, "b": {"id": nid(), "op": "arg", "args": {"name": "sides"}}})}))}), b("pen_up"))})
        pen.scripts.push(script(330, 20, b("when_flag"), b("pen_clear"), b("goto_xy", {"x": -150, "y": 40}), b("repeat", {"n": 6}, {"sub": chain(b("pen_color", {"c": "#0fb88a"}), {"id": nid(), "op": "proc_call", "procId": "p1", "args": {"sides": R("add", {"a": 3, "b": 0}), "length": 50}}, b("pen_change", {"p": "color", "v": 15}), b("change_x", {"n": 55}), b("change_var", {"var": "n", "n": 1}))})))
        return {"v": 1, "name": "Polygons", "targets": [stage("XY Grid"), pen], "vars": {"n": 0}, "lists": {}, "procs": procs, "monitors": {}, "settings": {"turbo": True}}
    EXAMPLES = {"Hello, tide!": hello__tide_, "Catch the starfish": catch_the_starfish, "Spirograph": spirograph, "Fish school (clones)": fish_school__clones_, "Polygons (my block)": polygons__my_block_}
    global_.TidepoolLib = {"SPRITES": SPRITES, "BACKDROPS": BACKDROPS, "SOUNDS": SOUNDS, "spriteNamed": spriteNamed, "backdrop": backdrop, "soundOf": soundOf, "costumeOf": costumeOf, "svgUri": svgUri, "blank": blank, "stage": stage, "EXAMPLES": EXAMPLES, "newId": nid, "wrap": wrap}
fn_global_ema6(window if typeof(window) != "undefined" else globalThis)
