# radix: js
# Tidepool runtime: runs block programs on a stage with sprites, clones, a pen, sounds and speech bubbles.
# Written from scratch for Radii Office (Uncopyright). A project is plain JSON (see blocks.js for what a block looks like):
# { name, targets: [stage, sprite...], vars, lists, procs, monitors, settings }.
# Anything whose name starts with "_" on a target is live state that is never saved.
def fn_global_m1ox(global_):
    use strict
    W = 480
    H = 360
    RES = 2
    STOP = {"stop": True}
    def clamp(v, a, b):
        return Math.min(b, Math.max(a, v))
    NUMLIKE = regex(r"^\s*[-+]?(\d+\.?\d*|\.\d+)(e[-+]?\d+)?\s*$", "i")
    def num(v):
        if typeof(v) == "number":
            return 0 if v != v else v
        if typeof(v) == "boolean":
            return 1 if v else 0
        if v == None:
            return 0
        s = String(v)
        if not s.trim():
            return 0
        n = Number(s)
        return 0 if n != n else n
    def str(v):
        return v if typeof(v) == "string" else ("" if v == None else ((String(v) if Number.isInteger(v) else String(Math.round(v * 1e9) / 1e9)) if typeof(v) == "number" else String(v)))
    def bool(v):
        if typeof(v) == "boolean":
            return v
        if typeof(v) == "string":
            return not (v == "" or v == "0" or v.toLowerCase() == "false")
        return not not v
    def isNumLike(v):
        return typeof(v) == "number" if typeof(v) == "number" or typeof(v) == "boolean" else typeof(v) == "string" and NUMLIKE.test(v)
    def cmp(a, b):
        if isNumLike(a) and isNumLike(b) or typeof(a) == "number" and typeof(b) == "number":
            const x = num(a)
            const y = num(b)
            return 0 if x == y else (-1 if x < y else 1)
        const x = str(a).toLowerCase()
        const y = str(b).toLowerCase()
        return 0 if x == y else (-1 if x < y else 1)
    def wrapDir(d):
        d = d % 360
        if d > 180:
            d -= 360
        if d <= -180:
            d += 360
        return d
    def hsv(h, s, v, a):
        h = (h % 100 + 100) % 100 / 100 * 6
        s = clamp(s, 0, 100) / 100
        v = clamp(v, 0, 100) / 100
        i = Math.floor(h)
        f = h - i
        p = v * (1 - s)
        q = v * (1 - s * f)
        t = v * (1 - s * (1 - f))
        c = [[v, t, p], [q, v, p], [p, v, t], [p, q, v], [t, p, v], [v, p, q]][i % 6]
        return "rgba(" + Math.round(c[0] * 255) + "," + Math.round(c[1] * 255) + "," + Math.round(c[2] * 255) + "," + (1 - clamp(a or 0, 0, 100) / 100) + ")"
    def hexToHsv(hex):
        m = regex(r"^#?([0-9a-f]{6})$", "i").exec(String(hex))
        if not m:
            return [0, 100, 100]
        n = parseInt(m[1], 16)
        r = (n >> 16) / 255
        g = (n >> 8 & 255) / 255
        b = (n & 255) / 255
        mx = Math.max(r, g, b)
        mn = Math.min(r, g, b)
        d = mx - mn
        h = 0
        if d:
            if mx == r:
                h = (g - b) / d % 6
            elif mx == g:
                h = (b - r) / d + 2
            else:
                h = (r - g) / d + 4
            h = (h * 60 + 360) % 360
        return [h / 360 * 100, d / mx * 100 if mx else 0, mx * 100]
    def mk(w, h):
        c = document.createElement("canvas")
        c.width = w
        c.height = h
        return c
    class Runtime:
        def constructor(canvas, opts):
            opts = opts or {}
            this.cv = canvas
            canvas.width = W * RES
            canvas.height = H * RES
            this.ctx = canvas.getContext("2d")
            this.penCv = mk(W * RES, H * RES)
            this.pen = this.penCv.getContext("2d")
            this.pen.scale(RES, RES)
            this.scratch = mk(W, H).getContext("2d", {"willReadFrequently": True})
            this.scratch2 = mk(W, H).getContext("2d", {"willReadFrequently": True})
            this.proj = None
            this.targets = []
            this.threads = []
            this.keys = {}
            this.keyEdge = []
            this.mouse = {"x": 0, "y": 0, "down": False, "inside": False}
            this.timerStart = Date.now()
            this.answer = ""
            this.opts = opts
            this.running = False
            this.turbo = False
            this.fps = 30
            this.images = {}
            this.audio = None
            this.volume = 100
            this.tempo = 60
            this.voices = Set()
            this.cloneCount = 0
            this.maxClones = 300
            def fn():
                pass
            this.onChange = opts.onChange or (fn)
            this.onAsk = opts.onAsk or None
            def fn_e(e):
                console.error(e)
            this.onError = opts.onError or (fn_e)
            this.onMonitors = opts.onMonitors or None
            def fn_2():
                pass
            this.glow = opts.glow or (fn_2)
            this.hatState = {}
            this._tid = 0
            this._frame = 0
            this._raf = 0
            this._last = 0
            this.broadcasts = {}
            this.sayLog = opts.say or None
            this.dragging = None
            this._bindInput()
        # ---------- project ----------
        async def load(proj):
            this.stopAll()
            this.proj = proj
            proj.vars = proj.vars or {}
            proj.lists = proj.lists or {}
            proj.procs = proj.procs or {}
            proj.monitors = proj.monitors or {}
            proj.settings = proj.settings or {}
            this.targets = proj.targets
            for t in this.targets:
                this._initTarget(t)
            this.turbo = not not proj.settings.turbo
            this.fps = proj.settings.fps or 30
            this.clearPen()
            def map_t(t):
                return this.preload(t)
            await Promise.all(this.targets.map(map_t))
            this.render()
        def _initTarget(t):
            t.costumes = t.costumes or []
            t.sounds = t.sounds or []
            t.scripts = t.scripts or []
            t.vars = t.vars or {}
            t.lists = t.lists or {}
            if t.cur == None:
                t.cur = 0
            if not t.isStage:
                if t.x == None:
                    t.x = 0
                if t.y == None:
                    t.y = 0
                if t.dir == None:
                    t.dir = 90
                if t.size == None:
                    t.size = 100
                if t.visible == None:
                    t.visible = True
                if not t.rot:
                    t.rot = "all"
                if t.layer == None:
                    t.layer = this.targets.length
            t.volume = 100 if t.volume == None else t.volume
            this._reset(t)
        def _reset(t):
            t._say = None
            t._fx = t._fx or {}
            t._pen = t._pen or {"down": False, "h": 66.66, "s": 100, "v": 100, "a": 0, "size": 1}
        async def preload(t):
            jobs = []
            for c in t.costumes:
                jobs.push(this.costumeImage(c))
            for s in t.sounds:
                jobs.push(this.soundBuffer(s))
            def map_p(p):
                def on_error():
                    return None
                return p.catch(on_error)
            await Promise.all(jobs.map(map_p))
        def costumeImage(c):
            if c._img and c._img.complete:
                return Promise.resolve(c._img)
            if c._p:
                return c._p
            def fn_res(res, rej):
                im = Image()
                def onload_2():
                    c._img = im
                    if not c.w:
                        c.w = (im.naturalWidth or 64) / (c.res or 1)
                        c.h = (im.naturalHeight or 64) / (c.res or 1)
                    if c.cx == None:
                        c.cx = c.w / 2
                        c.cy = c.h / 2
                    res(im)
                im.onload = onload_2
                def onerror_2():
                    c._p = None
                    rej(Error("costume"))
                im.onerror = onerror_2
                im.src = c.src
            c._p = Promise(fn_res)
            return c._p
        def soundBuffer(s):
            if s._buf:
                return Promise.resolve(s._buf)
            if s._p:
                return s._p
            ac = this.ac()
            if not ac:
                return Promise.reject(Error("no audio"))
            def then_r(r):
                return r.arrayBuffer()
            def then_ab(ab):
                def fn_res_2(res, rej):
                    return ac.decodeAudioData(ab, res, rej)
                return Promise(fn_res_2)
            def then_b(b):
                s._buf = b
                return b
            s._p = fetch(s.src).then(then_r).then(then_ab).then(then_b)
            return s._p
        def ac():
            if not this.audio:
                try:
                    this.audio = new (global_.AudioContext or global_.webkitAudioContext)()
                    this.master = this.audio.createGain()
                    this.master.connect(this.audio.destination)
                except Exception as e:
                    return None
            if this.audio.state == "suspended":
                def on_error_2():
                    pass
                this.audio.resume().catch(on_error_2)
            return this.audio
        def stage():
            return this.targets[0]
        def byName(n):
            n = String(n)
            def find_t(t):
                return not t.isStage and not t._clone and t.name == n
            return this.targets.find(find_t) or None
        def costume(t):
            return t.costumes[(Math.floor(t.cur) % t.costumes.length + t.costumes.length) % t.costumes.length] or None
        def save():
            def stringify_fn_k(k, v):
                return undefined if k[0] == "_" else v
            return JSON.stringify(this.proj, stringify_fn_k)
        # ---------- threads ----------
        def start():
            if this.running:
                return
            this.running = True
            this._last = performance.now()
            def loop(now):
                if not this.running:
                    return
                this._raf = requestAnimationFrame(loop)
                iv = 1000 / (60 if this.turbo else this.fps)
                if now - this._last < iv - 2:
                    return
                this._last = now
                try:
                    this.tick()
                except Exception as e:
                    this.onError(e)
            this._raf = requestAnimationFrame(loop)
        def halt():
            this.running = False
            cancelAnimationFrame(this._raf)
        def spawn(t, block, hat):
            if hat:
                def find_x(x):
                    return not x.dead and x.hat == hat and x.t == t
                old = this.threads.find(find_x)
                if old:
                    old.gen = this._gen(old, block)
                    old.restarted = True
                    return old
            th = {"id": (++this._tid), "t": t, "hat": hat, "dead": False, "warp": 0, "frames": [], "waiting": None}
            th.gen = this._gen(th, block)
            this.threads.push(th)
            return th
        def _gen(th, block):
            try:
                yield from this.chain(block, th)
            except Exception as e:
                if e != STOP:
                    th.dead = True
                    this.onError(e, th)
            th.dead = True
        def chain(b, th):
            cfor ; b; b = b.next:
                if th.dead:
                    return
                o = this.ops[b.op]
                if not o:
                    continue
                def call_fn_n(n):
                    return this.arg(b, n, th)
                r = o.run.call(this, th, call_fn_n, b)
                if r and typeof(r.next) == "function":
                    yield from r
        def arg(b, n, th):
            v = b.args and b.args[n]
            if v and typeof(v) == "object" and v.op:
                return this.reporter(v, th)
            return v
        def reporter(b, th):
            o = this.ops[b.op]
            if not o:
                return 0
            def call_fn_n_2(n):
                return this.arg(b, n, th)
            r = o.run.call(this, th, call_fn_n_2, b)
            if r and typeof(r.next) == "function":
                th.warp += 1
                let x
                try:
                    while not (x := r.next()).done:
                        pass
                finally:
                    th.warp -= 1
                return x.value
            return r
        # end of a loop pass: let the screen update, unless the script runs without screen refresh
        def tickYield(th):
            if th.warp > 0:
                if performance.now() - th.t0 < 400:
                    return
            elif this.turbo and not this._redraw and performance.now() - th.t0 < 12:
                return
            yield
        def wait(th, ms):
            end = performance.now() + ms
            do:
                yield from this.tickYield(th)
            while performance.now() < end and not th.dead
        def startHats(op, test):
            out = []
            for t in this.targets.slice():
                for s in t.scripts:
                    h = s.b
                    if h and h.op == op and (not test or test(h, t)):
                        out.push(this.spawn(t, h.next, h))
            return out
        def broadcast(msg):
            msg = str(msg).toLowerCase()
            def start_hats_fn_h(h):
                return str(h.args.msg).toLowerCase() == msg
            return this.startHats("when_broadcast", start_hats_fn_h)
        def green():
            this.ac()
            this.stopThreads()
            this.startHats("when_flag")
            this.timerStart = Date.now()
            this.start()
        def stopThreads():
            for t in this.threads:
                t.dead = True
            this.threads = []
        def stopAll():
            this.stopThreads()
            for v in [*this.voices]:
                try:
                    v.stop()
                except Exception as e:
                    pass
            this.voices.clear()
            def keep_t(t):
                if t._clone:
                    return False
                return True
            this.targets = this.targets.filter(keep_t)
            if this.proj:
                this.proj.targets = this.targets
            for t in this.targets:
                t._say = None
                t._ask = None
            this.cloneCount = 0
            this.askState = None
            if this.onAsk:
                this.onAsk(None)
            this.render()
        def tick():
            this._frame += 1
            this._redraw = False
            t0 = performance.now()
            budget = 24 if this.turbo else 0
            do:
                for th in this.threads.slice():
                    if th.dead:
                        continue
                    th.t0 = performance.now()
                    if th.waiting and not th.waiting():
                        continue
                    th.waiting = None
                    try:
                        r = th.gen.next()
                        if r.done:
                            th.dead = True
                    except Exception as e:
                        th.dead = True
                        this.onError(e, th)
                def keep_x(x):
                    return not x.dead
                this.threads = this.threads.filter(keep_x)
            while budget and this.threads.length and not this._redraw and performance.now() - t0 < budget
            this.edgeHats()
            this.render()
            this.onChange(this)
        def edgeHats():
            # "when [timer] > n" hats fire when the value crosses n
            for t in this.targets.slice():
                for s in t.scripts:
                    h = s.b
                    if not h or h.op != "when_gt":
                        continue
                    key = t.id + ":" + (h.id or s.x + "," + s.y)
                    v = num(this.reporter({"op": "timer_val", "args": {}}, {"t": t}))
                    lim = num(h.args.n)
                    now = v if h.args.what == "timer" else 0
                    was = this.hatState[key]
                    this.hatState[key] = now > lim
                    if now > lim and not was:
                        this.spawn(t, h.next, h)
        # ---------- clones ----------
        def cloneOf(t):
            if this.cloneCount >= this.maxClones or not t or t.isStage:
                return None
            src = t._orig if t._clone else t
            def stringify_fn_k_2(k, v):
                return undefined if k[0] == "_" else v
            c = JSON.parse(JSON.stringify(t, stringify_fn_k_2))
            c.id = "c" + (++this._tid)
            c._clone = True
            c._orig = src
            c.scripts = src.scripts
            c.costumes = src.costumes
            c.sounds = src.sounds
            this._reset(c)
            c._fx = Object.assign({}, t._fx)
            c._pen = Object.assign({}, t._pen)
            c.layer = (t.layer or 0) - 0.01
            at = this.targets.indexOf(t)
            this.targets.splice(at + 1, 0, c)
            this.cloneCount += 1
            def start_hats_fn_h_2(h, tt):
                return tt == c
            this.startHats("when_clone", start_hats_fn_h_2)
            return c
        def deleteClone(t):
            if not t._clone:
                return
            def keep_x_2(x):
                return x != t
            this.targets = this.targets.filter(keep_x_2)
            if this.proj:
                this.proj.targets = this.targets
            this.cloneCount -= 1
            for th in this.threads:
                if th.t == t:
                    th.dead = True
        # ---------- variables ----------
        def lookup(t, name, lists):
            key = "lists" if lists else "vars"
            if t and t[key] and name in t[key]:
                return t[key]
            if t and t._clone and t._orig[key] and name in t._orig[key] and False:
                return t._orig[key]
            if this.proj[key] and name in this.proj[key]:
                return this.proj[key]
            st = this.stage()
            if st and st[key] and name in st[key]:
                return st[key]
            return None
        def getVar(t, name):
            s = this.lookup(t, name, False)
            return s[name] if s else 0
        def setVar(t, name, v):
            s = this.lookup(t, name, False)
            if s:
                s[name] = v
            else:
                this.proj.vars[name] = v
        def getList(t, name):
            s = this.lookup(t, name, True)
            if s:
                return s[name]
            this.proj.lists[name] = []
            return this.proj.lists[name]
        # ---------- motion ----------
        def moveTo(t, x, y):
            x = clamp(num(x), -2000, 2000)
            y = clamp(num(y), -2000, 2000)
            # fencing: keep a little of the sprite on the stage
            f = this.fence(t, x, y)
            x = f[0]
            y = f[1]
            px = t.x
            py = t.y
            t.x = x
            t.y = y
            if t._pen and t._pen.down and (px != x or py != y):
                this.penLine(t, px, py, x, y)
            this._redraw = True
        def fence(t, x, y):
            b = this.bounds(t, x, y)
            if not b:
                return [x, y]
            inset = Math.min(15, Math.floor(Math.min(b.r - b.l, b.t - b.b) / 2))
            dx = 0
            dy = 0
            if b.l > W / 2 - inset:
                dx = W / 2 - inset - b.l
            if b.r < -W / 2 + inset:
                dx = -W / 2 + inset - b.r
            if b.b > H / 2 - inset:
                dy = H / 2 - inset - b.b
            if b.t < -H / 2 + inset:
                dy = -H / 2 + inset - b.t
            return [x + dx, y + dy]
        # the box around a sprite in stage coordinates (l, r, b, t); null when it has no picture
        def bounds(t, x, y):
            c = this.costume(t)
            if not c or not c.w:
                return None
            x = t.x if x == None else x
            y = t.y if y == None else y
            s = t.size / 100
            a = (t.dir - 90 if t.rot == "all" else 0) * Math.PI / 180
            flip = -1 if t.rot == "lr" and t.dir < 0 else 1
            def map_2([px, py]):
                dx = (px - c.cx) * s * flip
                dy = (py - c.cy) * s
                rx = dx * Math.cos(a) - dy * Math.sin(a)
                ry = dx * Math.sin(a) + dy * Math.cos(a)
                return [x + rx, y - ry]
            pts = [[0, 0], [c.w, 0], [c.w, c.h], [0, c.h]].map(map_2)
            def map_p_2(p):
                return p[0]
            def map_p_3(p):
                return p[1]
            xs = pts.map(map_p_2)
            ys = pts.map(map_p_3)
            return {"l": Math.min(*xs), "r": Math.max(*xs), "b": Math.min(*ys), "t": Math.max(*ys)}
        def bounce(t):
            b = this.bounds(t)
            if not b:
                return
            dx = 0
            dy = 0
            hit = False
            rad = (90 - t.dir) * Math.PI / 180
            vx = Math.cos(rad)
            vy = Math.sin(rad)
            if b.l < -W / 2:
                vx = Math.abs(vx)
                dx = -W / 2 - b.l
                hit = True
            elif b.r > W / 2:
                vx = -Math.abs(vx)
                dx = W / 2 - b.r
                hit = True
            if b.b < -H / 2:
                vy = Math.abs(vy)
                dy = -H / 2 - b.b
                hit = True
            elif b.t > H / 2:
                vy = -Math.abs(vy)
                dy = H / 2 - b.t
                hit = True
            if not hit:
                return
            t.dir = wrapDir(90 - Math.atan2(vy, vx) * 180 / Math.PI)
            this.moveTo(t, t.x + dx, t.y + dy)
        def edgeTouch(t):
            b = this.bounds(t)
            return not not b and (b.l < -W / 2 or b.r > W / 2 or b.b < -H / 2 or b.t > H / 2)
        # ---------- pen ----------
        def penColor(t):
            p = t._pen
            return hsv(p.h, p.s, p.v, p.a)
        def penLine(t, x0, y0, x1, y1):
            c = this.pen
            c.strokeStyle = this.penColor(t)
            c.lineWidth = Math.max(0.5, t._pen.size)
            c.lineCap = "round"
            c.beginPath()
            c.moveTo(W / 2 + x0, H / 2 - y0)
            c.lineTo(W / 2 + x1, H / 2 - y1)
            c.stroke()
            if x0 == x1 and y0 == y1:
                c.fillStyle = c.strokeStyle
                c.beginPath()
                c.arc(W / 2 + x1, H / 2 - y1, Math.max(0.5, t._pen.size) / 2, 0, 7)
                c.fill()
        def clearPen():
            this.pen.save()
            this.pen.setTransform(1, 0, 0, 1, 0, 0)
            this.pen.clearRect(0, 0, W * RES, H * RES)
            this.pen.restore()
            this._redraw = True
        def stamp(t):
            this.drawTarget(this.pen, t, True)
            this._redraw = True
        # ---------- drawing ----------
        def drawTarget(ctx, t, forStamp):
            c = this.costume(t)
            if not c or not c._img or not c._img.complete:
                return
            ctx.save()
            fx = t._fx or {}
            alpha = 1 - clamp(num(fx.ghost), 0, 100) / 100
            ctx.globalAlpha = alpha
            filt = ""
            if fx.color:
                filt += "hue-rotate(" + num(fx.color) * 3.6 + "deg) "
            if fx.brightness:
                filt += "brightness(" + (1 + num(fx.brightness) / 100) + ") "
            if fx.saturation:
                filt += "saturate(" + Math.max(0, 1 + num(fx.saturation) / 100) + ") "
            if fx.grayscale:
                filt += "grayscale(" + clamp(num(fx.grayscale), 0, 100) / 100 + ") "
            if fx.blur:
                filt += "blur(" + Math.max(0, num(fx.blur)) / 10 + "px) "
            if fx.invert:
                filt += "invert(" + clamp(num(fx.invert), 0, 100) / 100 + ") "
            if filt and "filter" in ctx:
                ctx.filter = filt.trim()
            if t.isStage:
                ctx.drawImage(c._img, 0, 0, W, H)
                ctx.restore()
                return
            ctx.translate(W / 2 + t.x, H / 2 - t.y)
            if t.rot == "all":
                ctx.rotate((t.dir - 90) * Math.PI / 180)
            s = t.size / 100
            ctx.scale(s * (-1 if t.rot == "lr" and t.dir < 0 else 1), s)
            ctx.drawImage(c._img, -c.cx, -c.cy, c.w, c.h)
            ctx.restore()
        def render():
            c = this.ctx
            c.setTransform(RES, 0, 0, RES, 0, 0)
            c.clearRect(0, 0, W, H)
            c.fillStyle = "#fff"
            c.fillRect(0, 0, W, H)
            st = this.stage()
            if st:
                this.drawTarget(c, st)
            c.drawImage(this.penCv, 0, 0, W, H)
            def keep_t_2(t):
                return not t.isStage and t.visible
            def compare_a(a, b):
                return a.layer - b.layer
            list = this.targets.filter(keep_t_2).sort(compare_a)
            for t in list:
                this.drawTarget(c, t)
            for t in list:
                if t._say and (not t._say.until or t._say.until > performance.now()):
                    this.drawBubble(c, t)
        def drawBubble(c, t):
            b = this.bounds(t)
            s = t._say
            if not b:
                return
            c.save()
            c.font = "600 13px system-ui, sans-serif"
            words = String(s.text).split(regex(r"\s+", ""))
            lines = []
            line = ""
            for w in words:
                test = line + " " + w if line else w
                if c.measureText(test).width > 150 and line:
                    lines.push(line)
                    line = w
                else:
                    line = test
            lines.push(line)
            def map_l(l):
                return c.measureText(l).width
            bw = Math.max(*lines.map(map_l)) + 20
            bh = lines.length * 16 + 14
            x = W / 2 + b.r - 4
            y = H / 2 - b.t - bh - 4
            left = False
            if x + bw > W - 4:
                x = W / 2 + b.l + 4 - bw
                left = True
            x = clamp(x, 4, W - bw - 4)
            y = clamp(y, 4, H - bh - 4)
            c.fillStyle = "#fff"
            c.strokeStyle = "#8ea0b8"
            c.lineWidth = 2
            c.beginPath()
            c.roundRect(x, y, bw, bh, 12) if c.roundRect else c.rect(x, y, bw, bh)
            c.fill()
            c.stroke()
            if s.think:
                c.beginPath()
                c.arc(x + bw - 6 if left else x + 6, y + bh + 6, 4, 0, 7)
                c.fill()
                c.stroke()
                c.beginPath()
                c.arc(x + bw + 2 if left else x - 2, y + bh + 13, 2.5, 0, 7)
                c.fill()
                c.stroke()
            else:
                c.beginPath()
                tx = x + bw - 14 if left else x + 14
                c.moveTo(tx - 6, y + bh - 1)
                c.lineTo(tx + (8 if left else -8), y + bh + 10)
                c.lineTo(tx + 6, y + bh - 1)
                c.fill()
                c.stroke()
                c.fillStyle = "#fff"
                c.fillRect(tx - 5, y + bh - 3, 11, 4)
            c.fillStyle = "#1e293b"
            c.textBaseline = "top"
            def each_l(l, i):
                return c.fillText(l, x + 10, y + 7 + i * 16)
            lines.forEach(each_l)
            c.restore()
        # ---------- collisions ----------
        def mask(t, ctx, ox, oy):
            # draw only this sprite, shifted so (ox, oy) of the stage is at the canvas corner
            ctx.save()
            ctx.translate(-ox, -oy)
            this.drawTarget(ctx, Object.assign(Object.create(t), {"_fx": {}}), False)
            ctx.restore()
        def touchingTarget(a, b):
            if not a.visible or not b.visible:
                return False
            A = this.bounds(a)
            B = this.bounds(b)
            if not A or not B:
                return False
            l = Math.max(A.l, B.l)
            r = Math.min(A.r, B.r)
            bt = Math.max(A.b, B.b)
            tp = Math.min(A.t, B.t)
            if l >= r or bt >= tp:
                return False
            x0 = Math.floor(l)
            y0 = Math.floor(bt)
            w = Math.max(1, Math.min(W, Math.ceil(r) - x0))
            h = Math.max(1, Math.min(H, Math.ceil(tp) - y0))
            ca = this.scratch
            cb = this.scratch2
            def draw(ctx, t):
                ctx.setTransform(1, 0, 0, 1, 0, 0)
                ctx.clearRect(0, 0, W, H)
                ctx.translate(-(W / 2 + x0), -(H / 2 - (y0 + h)))
                this.drawPlain(ctx, t)
            draw(ca, a)
            draw(cb, b)
            da = ca.getImageData(0, 0, w, h).data
            db = cb.getImageData(0, 0, w, h).data
            for i in range(3, da.length, 4):
                if da[i] > 8 and db[i] > 8:
                    return True
            return False
        def drawPlain(ctx, t):
            fx = t._fx
            t._fx = {}
            this.drawTarget(ctx, t)
            t._fx = fx
        def touchingPoint(t, x, y):
            if not t.visible:
                return False
            b = this.bounds(t)
            if not b or x < b.l or x > b.r or y < b.b or y > b.t:
                return False
            c = this.scratch
            c.setTransform(1, 0, 0, 1, 0, 0)
            c.clearRect(0, 0, 4, 4)
            c.translate(-(W / 2 + Math.floor(x)), -(H / 2 - Math.floor(y) - 1))
            this.drawPlain(c, t)
            return c.getImageData(0, 0, 1, 1).data[3] > 8
        def touchingColor(t, hex, over):
            b = this.bounds(t)
            if not b:
                return False
            x0 = Math.floor(Math.max(b.l, -W / 2))
            y0 = Math.floor(Math.max(b.b, -H / 2))
            w = Math.ceil(Math.min(b.r, W / 2)) - x0
            h = Math.ceil(Math.min(b.t, H / 2)) - y0
            if w < 1 or h < 1:
                return False
            bg = this.scratch
            me = this.scratch2
            bg.setTransform(RES / RES, 0, 0, 1, 0, 0)
            bg.clearRect(0, 0, W, H)
            bg.save()
            bg.translate(-(W / 2 + x0), -(H / 2 - (y0 + h)))
            bg.fillStyle = "#fff"
            bg.fillRect(W / 2 + x0, H / 2 - (y0 + h), w, h)
            st = this.stage()
            if st:
                this.drawTarget(bg, st)
            bg.drawImage(this.penCv, 0, 0, W, H)
            def keep_q(q):
                return not q.isStage and q.visible and q != t
            def compare_p(p, q):
                return p.layer - q.layer
            for o in this.targets.filter(keep_q).sort(compare_p):
                this.drawPlain(bg, o)
            bg.restore()
            me.setTransform(1, 0, 0, 1, 0, 0)
            me.clearRect(0, 0, W, H)
            me.translate(-(W / 2 + x0), -(H / 2 - (y0 + h)))
            this.drawPlain(me, t)
            db = bg.getImageData(0, 0, w, h).data
            dm = me.getImageData(0, 0, w, h).data
            m = regex(r"^#?([0-9a-f]{6})$", "i").exec(String(hex))
            if not m:
                return False
            n = parseInt(m[1], 16)
            R = n >> 16 & 248
            G = n >> 8 & 248
            B = n & 248
            for i in range(0, dm.length, 4):
                if dm[i + 3] > 8 and db[i] & 248 == R and db[i + 1] & 248 == G and db[i + 2] & 248 == B:
                    return True
            return False
        def topAt(x, y):
            def keep_t_3(t):
                return not t.isStage and t.visible
            def compare_a_2(a, b):
                return b.layer - a.layer
            list = this.targets.filter(keep_t_3).sort(compare_a_2)
            for t in list:
                if this.touchingPoint(t, x, y):
                    return t
            return this.stage()
        # ---------- input ----------
        def _bindInput():
            cv = this.cv
            def pos(e):
                r = cv.getBoundingClientRect()
                return [(e.clientX - r.left) / r.width * W - W / 2, H / 2 - (e.clientY - r.top) / r.height * H]
            def on_pointermove(e):
                p = pos(e)
                this.mouse.x = clamp(Math.round(p[0]), -W / 2, W / 2)
                this.mouse.y = clamp(Math.round(p[1]), -H / 2, H / 2)
                this.mouse.inside = True
                if this.dragging:
                    this.dragging.t.x = clamp(p[0] + this.dragging.dx, -W, W)
                    this.dragging.t.y = clamp(p[1] + this.dragging.dy, -H, H)
                    this._redraw = True
                    if not this.running:
                        this.render()
            cv.addEventListener("pointermove", on_pointermove)
            def on_pointerleave():
                this.mouse.inside = False
            cv.addEventListener("pointerleave", on_pointerleave)
            def on_pointerdown(e):
                this.ac()
                p = pos(e)
                this.mouse.down = True
                try:
                    cv.setPointerCapture(e.pointerId)
                except Exception as x:
                    pass
                t = this.topAt(p[0], p[1])
                if t and t.drag and not t.isStage:
                    this.dragging = {"t": t, "dx": t.x - p[0], "dy": t.y - p[1]}
                    def map_q(q):
                        return q.layer or 0
                    mx = Math.max(*this.targets.map(map_q))
                    t.layer = mx + 1
                def start_hats_fn_h_3(h, tt):
                    return tt == t
                this.startHats("when_clicked", start_hats_fn_h_3)
                def start_hats_fn_h_4(h, tt):
                    return tt.isStage and t.isStage
                this.startHats("when_stage_clicked", start_hats_fn_h_4)
                if this.running:
                    # hats start next frame
                    pass
            cv.addEventListener("pointerdown", on_pointerdown)
            def up():
                this.mouse.down = False
                this.dragging = None
            cv.addEventListener("pointerup", up)
            cv.addEventListener("pointercancel", up)
        def keyName(e):
            k = e.key
            if k == " ":
                return "space"
            if k.startsWith("Arrow"):
                return k.slice(5).toLowerCase() + " arrow"
            if k == "Enter":
                return "enter"
            if k == "Escape":
                return "escape"
            return k.toLowerCase() if k.length == 1 else k.toLowerCase()
        def keyDown(e):
            k = this.keyName(e)
            if not this.keys[k]:
                this.keys[k] = True
                def start_hats_fn_h_5(h):
                    return h.args.key == "any" or h.args.key == k
                this.startHats("when_key", start_hats_fn_h_5)
        def keyUp(e):
            del this.keys[this.keyName(e)]
        def keyPressed(k):
            k = String(k).toLowerCase()
            if k == "any":
                return Object.keys(this.keys).length > 0
            return not not this.keys[k]
        def timer():
            return (Date.now() - this.timerStart) / 1000
        # ---------- ask ----------
        def askAndWait(th, question):
            def fn_res_3(res):
                t = th.t
                if not this.onAsk:
                    this.answer = ""
                    res()
                    return
                t._say = {"text": question, "think": False}
                # shown on the stage by the host too
                def done_2(a):
                    this.answer = a
                    t._say = None
                    this.onAsk(None)
                    res()
                this.onAsk({"q": str(question), "t": t, "done": done_2})
            return Promise(fn_res_3)
        # ---------- sound ----------
        def playBuffer(buf, t, vol, rate):
            ac = this.ac()
            if not ac:
                return None
            src = ac.createBufferSource()
            g = ac.createGain()
            src.buffer = buf
            if rate:
                src.playbackRate.value = rate
            g.gain.value = clamp(t.volume if vol == None else vol, 0, 100) / 100 * (this.volume / 100)
            src.connect(g)
            g.connect(ac.destination)
            src.start()
            this.voices.add(src)
            def onended_2():
                return this.voices.delete(src)
            src.onended = onended_2
            return src
        def tone(freq, secs, t, type):
            ac = this.ac()
            if not ac:
                return
            o = ac.createOscillator()
            g = ac.createGain()
            v = clamp(t.volume, 0, 100) / 100 * 0.3
            o.type = type or "triangle"
            o.frequency.value = freq
            now = ac.currentTime
            g.gain.setValueAtTime(0, now)
            g.gain.linearRampToValueAtTime(v, now + 0.01)
            g.gain.setValueAtTime(v, now + Math.max(0.02, secs - 0.05))
            g.gain.linearRampToValueAtTime(0, now + secs)
            o.connect(g)
            g.connect(ac.destination)
            o.start(now)
            o.stop(now + secs + 0.02)
            this.voices.add(o)
            def onended_3():
                return this.voices.delete(o)
            o.onended = onended_3
        def stopSounds():
            for v in [*this.voices]:
                try:
                    v.stop()
                except Exception as e:
                    pass
            this.voices.clear()
    Runtime.W = W
    Runtime.H = H
    Runtime.util = {"num": num, "str": str, "bool": bool, "cmp": cmp, "isNumLike": isNumLike, "clamp": clamp, "wrapDir": wrapDir, "hsv": hsv, "hexToHsv": hexToHsv, "STOP": STOP, "mk": mk}
    global_.TidepoolRuntime = Runtime
fn_global_m1ox(window if typeof(window) != "undefined" else globalThis)
