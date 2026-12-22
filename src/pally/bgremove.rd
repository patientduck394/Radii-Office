# radix: js wrap
# Pally: Remove background (Unlicense). No AI model, no upload: it works from the colors of the picture itself, in this browser.
# 1. It reads the colors along the picture's edge (or the spots you click) as "the background".
# 2. Every pixel close enough to those colors, joined to the outside, becomes see-through (or everywhere, if you choose that).
# 3. Trim and Soften clean the edge, and the Erase and Restore brushes fix whatever is left.
# It works best on plain or smoothly shaded backgrounds.
js("'use strict'")
PB = {}
if (typeof(window)) != "undefined":
    window.PallyBG = PB
# ---------- the pixel work (no screen needed, so it can be tested on its own) ----------
def dist(r1, g1, b1, r2, g2, b2):
    rm = (r1 + r2) / 2
    dr = r1 - r2
    dg = g1 - g2
    db = b1 - b2
    return Math.sqrt(((((2 + (rm / 256)) * dr) * dr) + ((4 * dg) * dg)) + (((2 + ((255 - rm) / 256)) * db) * db))
# the main colors along the edge, found by a small k-means
def _cbq48s_1(d, w, h):
    pts = []
    t = 2
    step = Math.max(1, Math.round(Math.max(w, h) / 220))
    def add(x, y):
        var i = ((y * w) + x) * 4
        if d[i + 3] > 40:
            pts.push([d[i], d[i + 1], d[i + 2]])
    cfor var x = 0; x < w; x += step:
        cfor var k = 0; k < t; k += 1:
            add(x, k)
            add(x, (h - 1) - k)
    cfor var y = 0; y < h; y += step:
        cfor var k2 = 0; k2 < t; k2 += 1:
            add(k2, y)
            add((w - 1) - k2, y)
    if not pts.length:
        return [[255, 255, 255]]
    cs = [pts[0]]
    far = pts[0]
    best = -1
    var i
    var j
    cfor j = 1; j < 3; j += 1:
        best = -1
        cfor i = 0; i < pts.length; i += 3:
            var m = 1e9
            cfor var c = 0; c < cs.length; c += 1:
                m = Math.min(m, dist(pts[i][0], pts[i][1], pts[i][2], cs[c][0], cs[c][1], cs[c][2]))
            if m > best:
                best = m
                far = pts[i]
        if best < 40:
            break
        cs.push(far)
    cfor var it = 0; it < 6; it += 1:
        def _cbq48s_2():
            return [0, 0, 0, 0]
        var sum = cs.map(_cbq48s_2)
        cfor i = 0; i < pts.length; i += 1:
            var bi = 0
            var bd = 1e9
            cfor var c2 = 0; c2 < cs.length; c2 += 1:
                var dd = dist(pts[i][0], pts[i][1], pts[i][2], cs[c2][0], cs[c2][1], cs[c2][2])
                if dd < bd:
                    bd = dd
                    bi = c2
            sum[bi][0] += pts[i][0]
            sum[bi][1] += pts[i][1]
            sum[bi][2] += pts[i][2]
            sum[bi][3] += 1
        def _cbq48s_3(c3, n):
            s = sum[n]
            return [s[0] / s[3], s[1] / s[3], s[2] / s[3], s[3]] if s[3] else c3
        cs = cs.map(_cbq48s_3)
    tot = pts.length
    def _cbq48s_4(c4):
        return ((c4[3] or tot) / tot) > 0.08
    def _cbq48s_5(c5):
        return [c5[0], c5[1], c5[2]]
    return cs.filter(_cbq48s_4).map(_cbq48s_5)
PB.edgeColors = _cbq48s_1
# opts: { colors, tol (0-100), mode ('outside' | 'all'), trim (px), soft (px) }; manual: Uint8Array (1 erased, 2 restored) or null. Returns the alpha channel.
def _cbq48s_6(d, w, h, o, manual):
    n = w * h
    thr = o.tol * 4.4
    cs = o.colors
    var i
    near = new Uint8Array(n)
    M = new Uint8Array(n)
    cfor i = 0; i < n; i += 1:
        var p = i * 4
        var m = 1e9
        if d[p + 3] < 8:
            near[i] = 1
            continue
        cfor var c = 0; c < cs.length; c += 1:
            var dd = dist(d[p], d[p + 1], d[p + 2], cs[c][0], cs[c][1], cs[c][2])
            if dd < m:
                m = dd
        near[i] = 1 if (m <= thr) else 0
    if o.mode == "all":
        M.set(near)
    else:
        var stack = new Int32Array(n)
        var sp = 0
        def _cbq48s_7(k):
            if near[k] and (not M[k]):
                M[k] = 1
                js(r"""stack[sp++] = k;""")
        var push = _cbq48s_7
        cfor var x = 0; x < w; x += 1:
            push(x)
            push(((h - 1) * w) + x)
        cfor var y = 0; y < h; y += 1:
            push(y * w)
            push(((y * w) + w) - 1)
        while sp:
            js(r"""var k2 = stack[--sp], kx = k2 % w;""")
            declare k2, kx
            if kx > 0:
                push(k2 - 1)
            if kx < (w - 1):
                push(k2 + 1)
            if k2 >= w:
                push(k2 - w)
            if k2 < (n - w):
                push(k2 + w)
    A = new Float32Array(n)
    cfor i = 0; i < n; i += 1:
        A[i] = 0 if M[i] else 255
    # trim: shave the edge of what is kept, which removes the light halo around cut-out objects
    cfor var t = 0; t < (o.trim | 0); t += 1:
        var B = new Float32Array(A)
        cfor var yy = 1; yy < (h - 1); yy += 1:
            cfor var xx = 1; xx < (w - 1); xx += 1:
                var q = (yy * w) + xx
                if (A[q] > 0) and ((((A[q - 1] == 0) or (A[q + 1] == 0)) or (A[q - w] == 0)) or (A[q + w] == 0)):
                    B[q] = 0
        A = B
    # soften: a box blur, run twice, so the edge fades instead of stepping
    r = Math.round(o.soft or 0)
    if r > 0:
        A = blur(A, w, h, r)
        A = blur(A, w, h, r)
    out = new Uint8ClampedArray(n)
    cfor i = 0; i < n; i += 1:
        out[i] = 0 if (manual and (manual[i] == 1)) else (255 if (manual and (manual[i] == 2)) else A[i])
    return out
PB.alpha = _cbq48s_6
def blur(A, w, h, r):
    T = new Float32Array(A.length)
    O = new Float32Array(A.length)
    var x
    var y
    var s
    var k
    cnt = (2 * r) + 1
    cfor y = 0; y < h; y += 1:
        s = 0
        cfor k = -r; k <= r; k += 1:
            s += A[(y * w) + Math.min(w - 1, Math.max(0, k))]
        cfor x = 0; x < w; x += 1:
            T[(y * w) + x] = s / cnt
            s += A[(y * w) + Math.min(w - 1, (x + r) + 1)] - A[(y * w) + Math.max(0, x - r)]
    cfor x = 0; x < w; x += 1:
        s = 0
        cfor k = -r; k <= r; k += 1:
            s += T[(Math.min(h - 1, Math.max(0, k)) * w) + x]
        cfor y = 0; y < h; y += 1:
            O[(y * w) + x] = s / cnt
            s += T[(Math.min(h - 1, (y + r) + 1) * w) + x] - T[(Math.max(0, y - r) * w) + x]
    return O
# o (optional): { key: [r,g,b] (the background color), spill: 0-100, w, h }. Spill cleanup: along the cut edge, a green (or blue, or red) screen leaves a tinted rim on the subject,
# so on those edge pixels the key color's channel is pulled down to the next strongest channel
def _cbq48s_8(srcData, A, o):
    out = new Uint8ClampedArray(srcData)
    n = A.length
    var i
    cfor i = 0; i < n; i += 1:
        out[(i * 4) + 3] = Math.min(out[(i * 4) + 3], A[i])
    if ((o and (o.spill > 0)) and o.key) and o.w:
        def _cbq48s_9(a, b):
            return b - a
        var w = o.w
        var h = o.h
        var kc = o.key
        var ch = 1 if ((kc[1] >= kc[0]) and (kc[1] >= kc[2])) else (2 if ((kc[2] >= kc[0]) and (kc[2] >= kc[1])) else 0)
        var sorted = kc.slice().sort(_cbq48s_9)
        if (sorted[0] - sorted[1]) >= 30:
            # only a clearly green, blue or red screen leaves spill; a gray or white background does not
            var rad = Math.max(4, Math.round(Math.max(w, h) / 150))
            var band = new Uint8Array(n)
            var x
            var y
            var dx
            var dy
            var t = o.spill / 100
            cfor y = 0; y < h; y += 1:
                cfor x = 0; x < w; x += 1:
                    var k = (y * w) + x
                    if A[k] < 6:
                        continue
                    var edge = A[k] < 250
                    if not edge:
                        cfor dy = -rad; (dy <= rad) and (not edge); dy += rad:
                            cfor dx = -rad; dx <= rad; dx += rad:
                                var xx = x + dx
                                var yy = y + dy
                                if (((xx < 0) or (yy < 0)) or (xx >= w)) or (yy >= h):
                                    continue
                                if A[(yy * w) + xx] < 30:
                                    edge = True
                                    break
                    if edge:
                        band[k] = 1
            cfor i = 0; i < n; i += 1:
                if not band[i]:
                    continue
                def _cbq48s_10(c):
                    return c != ch
                var p = i * 4
                var others = [0, 1, 2].filter(_cbq48s_10)
                var lim = Math.max(out[p + others[0]], out[p + others[1]])
                if out[p + ch] > lim:
                    out[p + ch] = Math.round(out[p + ch] - ((out[p + ch] - lim) * t))
    return out
PB.apply = _cbq48s_8
# the manual layer at another size (for the full-size result)
def _cbq48s_11(m, w0, h0, w1, h1):
    if not m:
        return None
    o = new Uint8Array(w1 * h1)
    cfor var y = 0; y < h1; y += 1:
        var sy = Math.min(h0 - 1, Math.floor((y * h0) / h1))
        cfor var x = 0; x < w1; x += 1:
            o[(y * w1) + x] = m[(sy * w0) + Math.min(w0 - 1, Math.floor((x * w0) / w1))]
    return o
PB.scaleManual = _cbq48s_11
# ---------- the window ----------
BACKS = [["Checker", ""], ["White", "#ffffff"], ["Black", "#0b0f14"], ["Orange", "#f97316"], ["Cyan", "#22d3ee"]]
def _cbq48s_12(src, done):
    if (typeof(document)) == "undefined":
        return
    im = new Image()
    def _cbq48s_13():
        build(im)
    im.onload = _cbq48s_13
    def _cbq48s_14():
        alert("That picture could not be opened.")
    im.onerror = _cbq48s_14
    im.src = src
    def build(img):
        FW = img.naturalWidth
        FH = img.naturalHeight
        k = Math.min(1, 900 / Math.max(FW, FH))
        w = Math.max(1, Math.round(FW * k))
        h = Math.max(1, Math.round(FH * k))
        oc = document.createElement("canvas")
        oc.width = w
        oc.height = h
        ox = oc.getContext("2d", {"willReadFrequently": True})
        ox.drawImage(img, 0, 0, w, h)
        orig = ox.getImageData(0, 0, w, h)
        od = orig.data
        st = {"colors": PB.edgeColors(od, w, h), "picked": False, "tol": 18, "trim": 1, "soft": 1, "spill": 80, "mode": "outside", "tool": "pick", "brush": 36, "back": 0, "compare": False}
        manual = new Uint8Array(w * h)
        undo = []
        autoA = None
        back = el("div", "dlg-back")
        dlg = el("div", "dlg bgr")
        back.appendChild(dlg)
        dlg.innerHTML = ((((((((((("<h2>Remove background</h2><p class=\"bgsub\">It reads the colors around the edge of the picture. Click the background to teach it a color, then trim and tidy.</p>" + "<div class=\"bgrow\"><div class=\"bgview\" id=\"bgview\"><canvas id=\"bgc\"></canvas></div><div class=\"bgside\">") + "<div class=\"bgtools\" id=\"bgtools\"><button type=\"button\" data-t=\"pick\">Pick background</button><button type=\"button\" data-t=\"erase\">Erase</button><button type=\"button\" data-t=\"restore\">Restore</button></div>") + "<div class=\"bgcols\" id=\"bgcols\"></div>") + "<label class=\"bgl\">Tolerance <b id=\"vtol\"></b><input type=\"range\" id=\"rtol\" min=\"0\" max=\"100\" step=\"1\"></label>") + "<label class=\"bgl\">Trim the edge <b id=\"vtrim\"></b><input type=\"range\" id=\"rtrim\" min=\"0\" max=\"6\" step=\"1\"></label>") + "<label class=\"bgl\">Soften <b id=\"vsoft\"></b><input type=\"range\" id=\"rsoft\" min=\"0\" max=\"8\" step=\"1\"></label>") + "<label class=\"bgl\" title=\"A green or blue screen tints the edge of what you keep. This pulls that color back out of the edge.\">Remove color fringe <b id=\"vspill\"></b><input type=\"range\" id=\"rspill\" min=\"0\" max=\"100\" step=\"5\"></label>") + "<label class=\"bgl\" id=\"bgbrl\">Brush size <b id=\"vbr\"></b><input type=\"range\" id=\"rbr\" min=\"6\" max=\"120\" step=\"2\"></label>") + "<div class=\"bgmode\"><button type=\"button\" data-m=\"outside\">Only the outside</button><button type=\"button\" data-m=\"all\">Everywhere</button></div>") + "<div class=\"bgback\" id=\"bgback\"></div>") + "<div class=\"bgbtns\"><button type=\"button\" class=\"btn sm\" id=\"bgauto\">Auto again</button><button type=\"button\" class=\"btn sm\" id=\"bgundo\">Undo brush</button><button type=\"button\" class=\"btn sm\" id=\"bgcmp\" title=\"Hold to see the original\">Hold: original</button></div>") + "</div></div><div class=\"row\"><button type=\"button\" class=\"btn\" id=\"bgcancel\">Cancel</button><button type=\"button\" class=\"btn pri\" id=\"bgok\">Remove background</button></div>"
        document.body.appendChild(back)
        def _cbq48s_15(id):
            return dlg.querySelector("#" + id)
        q = _cbq48s_15
        cv = q("bgc")
        cx = cv.getContext("2d")
        view = q("bgview")
        cv.width = w
        cv.height = h
        res = document.createElement("canvas")
        res.width = w
        res.height = h
        rx = res.getContext("2d")
        def opts():
            return {"colors": st.colors, "tol": st.tol, "mode": st.mode, "trim": st.trim, "soft": st.soft}
        def recompute():
            autoA = PB.alpha(od, w, h, opts(), None)
            paint()
        def paint():
            a = new Uint8ClampedArray(w * h)
            cfor var i = 0; i < a.length; i += 1:
                a[i] = 0 if (manual[i] == 1) else (255 if (manual[i] == 2) else autoA[i])
            cx.clearRect(0, 0, w, h)
            if st.compare:
                cx.drawImage(oc, 0, 0)
                return
            rx.putImageData(new ImageData(PB.apply(od, a, {"key": st.colors[0], "spill": st.spill, "w": w, "h": h}), w, h), 0, 0)
            cx.drawImage(res, 0, 0)
        raf = 0
        def later(f):
            if raf:
                return
            def _cbq48s_16():
                raf = 0
                f()
            raf = requestAnimationFrame(_cbq48s_16)
        def chrome():
            def _cbq48s_17(b):
                b.classList.toggle("on", b.dataset.t == st.tool)
            [].forEach.call(dlg.querySelectorAll("#bgtools button"), _cbq48s_17)
            def _cbq48s_18(b):
                b.classList.toggle("on", b.dataset.m == st.mode)
            [].forEach.call(dlg.querySelectorAll(".bgmode button"), _cbq48s_18)
            q("vtol").textContent = st.tol
            q("vtrim").textContent = st.trim + " px"
            q("vsoft").textContent = st.soft + " px"
            q("vspill").textContent = st.spill + "%"
            q("rspill").value = st.spill
            q("vbr").textContent = st.brush
            q("rtol").value = st.tol
            q("rtrim").value = st.trim
            q("rsoft").value = st.soft
            q("rbr").value = st.brush
            q("bgbrl").style.display = "none" if (st.tool == "pick") else ""
            view.style.cursor = "crosshair" if (st.tool == "pick") else "cell"
            bk = BACKS[st.back]
            view.style.background = bk[1] or ""
            view.classList.toggle("checker", not bk[1])
            cols = q("bgcols")
            cols.innerHTML = ""
            def _cbq48s_19(c, i):
                sw = el("button", "bgsw")
                sw.type = "button"
                sw.title = ("Background color " + (i + 1)) + " (click to forget it)"
                sw.style.background = ((((("rgb(" + Math.round(c[0])) + ",") + Math.round(c[1])) + ",") + Math.round(c[2])) + ")"
                def _cbq48s_20():
                    if st.colors.length > 1:
                        st.colors.splice(i, 1)
                        chrome()
                        recompute()
                sw.addEventListener("click", _cbq48s_20)
                cols.appendChild(sw)
            st.colors.forEach(_cbq48s_19)
            bb = q("bgback")
            bb.innerHTML = "<span>Behind it</span>"
            def _cbq48s_21(b, i):
                sw = el("button", "bgbk" + (" on" if (i == st.back) else ""))
                sw.type = "button"
                sw.title = b[0]
                if b[1]:
                    sw.style.background = b[1]
                else:
                    sw.classList.add("checker")
                def _cbq48s_22():
                    st.back = i
                    chrome()
                sw.addEventListener("click", _cbq48s_22)
                bb.appendChild(sw)
            BACKS.forEach(_cbq48s_21)
        def _cbq48s_23(e):
            b = e.target.closest("button")
            if b:
                st.tool = b.dataset.t
                chrome()
        q("bgtools").addEventListener("click", _cbq48s_23)
        def _cbq48s_24(e):
            b = e.target.closest("button")
            if b:
                st.mode = b.dataset.m
                chrome()
                recompute()
        dlg.querySelector(".bgmode").addEventListener("click", _cbq48s_24)
        def _cbq48s_25(p):
            def _cbq48s_26(e):
                st[p[1]] = +e.target.value
                chrome()
                if p[1] == "spill":
                    later(paint)
                elif p[1] != "brush":
                    later(recompute)
            q(p[0]).addEventListener("input", _cbq48s_26)
        [["rtol", "tol"], ["rtrim", "trim"], ["rsoft", "soft"], ["rspill", "spill"], ["rbr", "brush"]].forEach(_cbq48s_25)
        def _cbq48s_27():
            st.colors = PB.edgeColors(od, w, h)
            st.picked = False
            st.tol = 18
            st.mode = "outside"
            manual.fill(0)
            undo = []
            chrome()
            recompute()
        q("bgauto").addEventListener("click", _cbq48s_27)
        def _cbq48s_28():
            if undo.length:
                manual = undo.pop()
                paint()
        q("bgundo").addEventListener("click", _cbq48s_28)
        cmp = q("bgcmp")
        def _cbq48s_29():
            st.compare = True
            paint()
        cmp.addEventListener("pointerdown", _cbq48s_29)
        def _cbq48s_30(n):
            def _cbq48s_31():
                if st.compare:
                    st.compare = False
                    paint()
            cmp.addEventListener(n, _cbq48s_31)
        ["pointerup", "pointerleave", "pointercancel"].forEach(_cbq48s_30)
        # clicking and painting on the picture
        def at(e):
            r = cv.getBoundingClientRect()
            return [((e.clientX - r.left) / r.width) * w, ((e.clientY - r.top) / r.height) * h, w / r.width]
        down = False
        last = None
        def stamp(p):
            rad = (st.brush * p[2]) / 2
            v = 1 if (st.tool == "erase") else 2
            x0 = Math.max(0, Math.floor(p[0] - rad))
            x1 = Math.min(w - 1, Math.ceil(p[0] + rad))
            y0 = Math.max(0, Math.floor(p[1] - rad))
            y1 = Math.min(h - 1, Math.ceil(p[1] + rad))
            cfor var y = y0; y <= y1; y += 1:
                cfor var x = x0; x <= x1; x += 1:
                    if (((x - p[0]) * (x - p[0])) + ((y - p[1]) * (y - p[1]))) <= (rad * rad):
                        manual[(y * w) + x] = v
        def stroke(p):
            if last:
                var n = Math.ceil(Math.hypot(p[0] - last[0], p[1] - last[1]) / Math.max(1, (st.brush * p[2]) / 4))
                cfor var i = 1; i <= n; i += 1:
                    stamp([last[0] + (((p[0] - last[0]) * i) / n), last[1] + (((p[1] - last[1]) * i) / n), p[2]])
            else:
                stamp(p)
            last = p
            later(paint)
        def _cbq48s_32(e):
            p = at(e)
            if st.tool == "pick":
                var x = Math.max(0, Math.min(w - 1, Math.floor(p[0])))
                var y = Math.max(0, Math.min(h - 1, Math.floor(p[1])))
                var i = ((y * w) + x) * 4
                var c = [od[i], od[i + 1], od[i + 2]]
                if not st.picked:
                    st.colors = [c]
                    st.picked = True
                elif st.colors.length < 5:
                    st.colors.push(c)
                chrome()
                recompute()
                return
            down = True
            last = None
            undo.push(new Uint8Array(manual))
            if undo.length > 12:
                undo.shift()
            cv.setPointerCapture(e.pointerId)
            stroke(p)
        cv.addEventListener("pointerdown", _cbq48s_32)
        def _cbq48s_33(e):
            if down:
                stroke(at(e))
        cv.addEventListener("pointermove", _cbq48s_33)
        def _cbq48s_34(n):
            def _cbq48s_35():
                down = False
                last = None
            cv.addEventListener(n, _cbq48s_35)
        ["pointerup", "pointercancel"].forEach(_cbq48s_34)
        def _cbq48s_36():
            document.removeEventListener("keydown", onKey, True)
            back.remove()
        close = _cbq48s_36
        def onKey(e):
            if e.key == "Escape":
                e.stopPropagation()
                close()
        document.addEventListener("keydown", onKey, True)
        q("bgcancel").addEventListener("click", close)
        def _cbq48s_37(e):
            if e.target == back:
                close()
        back.addEventListener("pointerdown", _cbq48s_37)
        def _cbq48s_38():
            btn = q("bgok")
            btn.disabled = True
            btn.textContent = "Working..."
            def _cbq48s_39():
                fc = document.createElement("canvas")
                fc.width = FW
                fc.height = FH
                fx = fc.getContext("2d", {"willReadFrequently": True})
                fx.drawImage(img, 0, 0)
                fd = fx.getImageData(0, 0, FW, FH)
                s = FW / w
                A = PB.alpha(fd.data, FW, FH, {"colors": st.colors, "tol": st.tol, "mode": st.mode, "trim": Math.round(st.trim * s), "soft": Math.round(st.soft * s)}, PB.scaleManual(manual, w, h, FW, FH))
                fx.putImageData(new ImageData(PB.apply(fd.data, A, {"key": st.colors[0], "spill": st.spill, "w": FW, "h": FH}), FW, FH), 0, 0)
                close()
                done(fc.toDataURL("image/png"))
            setTimeout(_cbq48s_39, 30)
        q("bgok").addEventListener("click", _cbq48s_38)
        chrome()
        recompute()
    def el(t, c):
        e = document.createElement(t)
        if c:
            e.className = c
        return e
PB.open = _cbq48s_12
if (typeof(module)) != "undefined":
    module.exports = PB
