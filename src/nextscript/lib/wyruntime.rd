# radix: js
# The small toolbox every Wython program can use (len, range, str, ...). It runs inside the sealed runner frame, and in the tests. Uncopyright.
def _cblgi9_1(root):
    js("'use strict'")
    def make(S, out):
        H = {}
        ticks = 0
        def _cblgi9_2(names):
            def _cblgi9_3(n):
                if (not Object.prototype.hasOwnProperty.call(S, n)) and (not (n in H)):
                    S[n] = undefined
            names.forEach(_cblgi9_3)
        H.__g = _cblgi9_2
        def _cblgi9_4():
            js(r"""if (++ticks > 3000000) { ticks = 0; throw new Error('This loop ran too long, so it was stopped'); }""")
        H.__tick = _cblgi9_4
        def _cblgi9_5():
            ticks = 0
        H.__resetTicks = _cblgi9_5
        def _cblgi9_6(a, b):
            if Array.isArray(b) or ((typeof(b)) == "string"):
                return b.indexOf(a) >= 0
            if (b instanceof Set) or (b instanceof Map):
                return b.has(a)
            if (b and ((typeof(b.includes)) == "function")) and ((b instanceof H.Heap) or (b instanceof H.Deque)):
                return b.includes(a)
            if b and ((typeof(b)) == "object"):
                return Object.prototype.hasOwnProperty.call(b, a)
            return False
        H.__in = _cblgi9_6
        def _cblgi9_7(x):
            if Array.isArray(x):
                return x
            if (typeof(x)) == "string":
                return Array.from(x)
            if x instanceof Set:
                return Array.from(x)
            if x instanceof Map:
                return Array.from(x.keys())
            if x and ((typeof(x[Symbol.iterator])) == "function"):
                return Array.from(x)
            if x and ((typeof(x)) == "object"):
                return Object.keys(x)
            if (x is null) or (x == undefined):
                return []
            raise new TypeError("Cannot loop over " + String(x))
        H.__iter = _cblgi9_7
        def _cblgi9_8(C):
            def _cblgi9_9(t, th, args):
                return new t(*args)
            return new Proxy(C, {"apply": _cblgi9_9})
        H.__cls = _cblgi9_8
        # ----- algebraic effects: perform Ask("Name?") pauses a function; a handle block answers and decides whether to resume it -----
        fxStack = []
        fxDecl = {}
        def _cblgi9_10(name, params):
            fxDecl[name] = params
        H.__effect = _cblgi9_10
        def _cblgi9_11(thunk, handlers):
            frame = {"h": handlers, "active": True, "waiting": None}
            def _cblgi9_12():
                frame.active = False
                i = fxStack.indexOf(frame)
                if i >= 0:
                    fxStack.splice(i, 1)
            finish = _cblgi9_12
            frame.finish = finish
            def _cblgi9_13(resolve, reject):
                frame.waiting = {"res": resolve, "rej": reject}
                fxStack.push(frame)
                var body
                try:
                    body = Promise.resolve(thunk())
                except Exception as e:
                    finish()
                    reject(e)
                    return
                def _cblgi9_14(v):
                    if not frame.active:
                        return
                    rf = handlers.__return if Object.prototype.hasOwnProperty.call(handlers, "__return") else None
                    def _cblgi9_15(out):
                        if not frame.active:
                            return
                        finish()
                        frame.waiting.res(out)
                    return Promise.resolve(rf(v) if rf else v).then(_cblgi9_15)
                def _cblgi9_16(e):
                    if not frame.active:
                        return
                    finish()
                    frame.waiting.rej(e)
                body.then(_cblgi9_14).catch(_cblgi9_16)
            return new Promise(_cblgi9_13)
        H.__handle = _cblgi9_11
        def _cblgi9_17(name, args):
            decl = fxDecl[name]
            if decl and (decl.length != args.length):
                return Promise.reject(new TypeError((((("The effect " + name) + " takes ") + decl.length) + " value(s) but got ") + args.length))
            frame = None
            cfor var i = fxStack.length - 1; i >= 0; i -= 1:
                var f = fxStack[i]
                if f.active and Object.prototype.hasOwnProperty.call(f.h, name):
                    frame = f
                    break
            if not frame:
                return Promise.reject(new Error(((("Nobody handles the effect " + name) + ". Wrap the code in \"handle ...:\" with an \"on ") + name) + "(...)\" clause"))
            def _cblgi9_18(resumeBody, failBody):
                prev = frame.waiting
                used = False
                restP = None
                def _cblgi9_19():
                    if used:
                        raise new Error("resume can only be used once")
                    used = True
                    def _cblgi9_20(res, rej):
                        frame.waiting = {"res": res, "rej": rej}
                    restP = new Promise(_cblgi9_20)
                arm = _cblgi9_19
                def _cblgi9_21(v):
                    arm()
                    if frame.active:
                        resumeBody(v)
                    return restP
                resume = _cblgi9_21
                def _cblgi9_22(err):
                    arm()
                    if frame.active:
                        failBody(err if (err instanceof Error) else new Error(String(err)))
                    return restP
                resume.fail = resume["throw"] = _cblgi9_22
                def _cblgi9_23():
                    return frame.h[name].apply(None, args.concat([resume]))
                def _cblgi9_24(R):
                    if used:
                        if R == undefined:
                            return restP.then(prev.res, prev.rej)
                        prev.res(R)
                        return
                    if not frame.active:
                        return
                    frame.finish()
                    prev.res(R)
                def _cblgi9_25(e):
                    # the handler did not resume: the paused code is thrown away and R is the answer
                    frame.finish()
                    prev.rej(e)
                Promise.resolve().then(_cblgi9_23).then(_cblgi9_24, _cblgi9_25)
            return new Promise(_cblgi9_18)
        H.__perform = _cblgi9_17
        # ----- Eta: time left. A countdown (Eta(5000)) or an estimate from progress (Eta.track(100) then report(40)) -----
        etas = []
        eTimer = 0
        def human(ms):
            if ((ms is null) or (ms == undefined)) or (not isFinite(ms)):
                return "estimating..."
            s = Math.ceil(ms / 1000)
            if s <= 0:
                return "done"
            def _cblgi9_26(n):
                return ("0" + n) if (n < 10) else ("" + n)
            d = Math.floor(s / 86400)
            h2 = Math.floor((s % 86400) / 3600)
            m = Math.floor((s % 3600) / 60)
            sec = s % 60
            pad = _cblgi9_26
            if d:
                return ((d + "d ") + pad(h2)) + "h"
            if h2:
                return ((h2 + "h ") + pad(m)) + "m"
            if m:
                return ((m + "m ") + pad(sec)) + "s"
            return sec + "s"
        def Eta(ms, mode):
            if not (this instanceof Eta):
                return new Eta(ms, mode)
            now = Date.now()
            this.mode = "track" if (mode == "track") else "count"
            this.t0 = now
            this.paused = False
            this.total = Math.max(0, Number(ms) or 0)
            this.end = now + this.total
            this.left = this.total
            this.n = 0
            this.samples = [[now, 0]]
            this.fired = False
            this.tickers = []
            this.dones = []
            if this.mode == "track":
                this.total = Math.max(1, this.total)
            __etaStart(this)
        def __etaStart(e):
            if (etas.indexOf(e) < 0) and (etas.length < 50):
                etas.push(e)
            if not eTimer:
                eTimer = setInterval(eTick, 250)
        def eTick():
            live = []
            def _cblgi9_27(e):
                if e.fired and (not e.paused):
                    return
                if not e.paused:
                    e.__tick()
                if not e.fired:
                    live.push(e)
            etas.forEach(_cblgi9_27)
            def _cblgi9_28(e):
                return e.paused and (live.indexOf(e) < 0)
            etas = live.concat(etas.filter(_cblgi9_28))
            if not etas.length:
                clearInterval(eTimer)
                eTimer = 0
            if H.__gammaHook:
                H.__gammaHook()
        def _cblgi9_29():
            me = this
            def _cblgi9_30(f):
                try:
                    f(me)
                except Exception as x:
                    if H.__err:
                        H.__err(x)
            this.tickers.slice().forEach(_cblgi9_30)
            if this.done and (not this.fired):
                this.fired = True
                def _cblgi9_31(f):
                    try:
                        f(me)
                    except Exception as x:
                        if H.__err:
                            H.__err(x)
                this.dones.slice().forEach(_cblgi9_31)
        Eta.prototype.__tick = _cblgi9_29
        def _cblgi9_32(when):
            t = (when if (when > 1e12) else (when * 1000)) if ((typeof(when)) == "number") else new Date(when).getTime()
            return new Eta(Math.max(0, t - Date.now()))
        Eta.until = _cblgi9_32
        def _cblgi9_33(total):
            return new Eta(total, "track")
        Eta.track = _cblgi9_33
        def _cblgi9_34(done):
            if this.mode != "track":
                raise new Error("report() is for Eta.track(total)")
            this.n = Math.max(0, Math.min(this.total, Number(done) or 0))
            this.samples.push([Date.now(), this.n])
            if this.samples.length > 10:
                this.samples.shift()
            __etaStart(this)
            if this.done:
                this.__tick()
            return this
        Eta.prototype.report = _cblgi9_34
        def _cblgi9_35(by):
            return this.report(this.n + (1 if (by == undefined) else by))
        Eta.prototype.advance = _cblgi9_35
        def _cblgi9_36():
            if not this.paused:
                this.left = this.remaining
                this.paused = True
            return this
        Eta.prototype.pause = _cblgi9_36
        def _cblgi9_37():
            if this.paused:
                this.paused = False
                this.end = Date.now() + (this.left if (this.mode == "count") else 0)
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.resume = _cblgi9_37
        def _cblgi9_38(ms):
            if this.mode == "count":
                if this.paused:
                    this.left = Math.max(0, this.left + ms)
                else:
                    this.end += ms
                this.total += ms
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.add = _cblgi9_38
        def _cblgi9_39(ms):
            now = Date.now()
            this.t0 = now
            this.fired = False
            this.paused = False
            if this.mode == "count":
                this.total = this.total if (ms == undefined) else Math.max(0, Number(ms) or 0)
                this.end = now + this.total
            else:
                this.n = 0
                this.samples = [[now, 0]]
            __etaStart(this)
            return this
        Eta.prototype.reset = _cblgi9_39
        def _cblgi9_40():
            this.fired = True
            return this
        Eta.prototype.stop = _cblgi9_40
        def _cblgi9_41(fn):
            if ((typeof(fn)) == "function") and (this.tickers.length < 10):
                this.tickers.push(fn)
            return this
        Eta.prototype.on_tick = _cblgi9_41
        def _cblgi9_42(fn):
            if (typeof(fn)) != "function":
                return this
            if this.fired:
                try:
                    fn(this)
                except Exception as x:
                    if H.__err:
                        H.__err(x)
            elif this.dones.length < 10:
                this.dones.push(fn)
            return this
        Eta.prototype.on_done = _cblgi9_42
        def _cblgi9_43():
            if this.mode == "count":
                return this.left if this.paused else Math.max(0, this.end - Date.now())
            if this.n >= this.total:
                return 0
            r = this.rate
            return (((this.total - this.n) / r) * 1000) if (r > 0) else None
        Object.defineProperty(Eta.prototype, "remaining", {"get": _cblgi9_43})
        def _cblgi9_44():
            # units per second, from the recent reports
            a = this.samples[0]
            b = this.samples[this.samples.length - 1]
            if ((not a) or (not b)) or (b[0] <= a[0]):
                return 0
            return (b[1] - a[1]) / ((b[0] - a[0]) / 1000)
        Object.defineProperty(Eta.prototype, "rate", {"get": _cblgi9_44})
        def _cblgi9_45():
            return Math.max(0, this.total - this.remaining) if (this.mode == "count") else (Date.now() - this.t0)
        Object.defineProperty(Eta.prototype, "elapsed", {"get": _cblgi9_45})
        def _cblgi9_46():
            if this.mode == "count":
                return Math.min(1, Math.max(0, 1 - (this.remaining / this.total))) if (this.total > 0) else 1
            return Math.min(1, this.n / this.total)
        Object.defineProperty(Eta.prototype, "pct", {"get": _cblgi9_46})
        def _cblgi9_47():
            return (this.remaining <= 0) if (this.mode == "count") else (this.n >= this.total)
        Object.defineProperty(Eta.prototype, "done", {"get": _cblgi9_47})
        def _cblgi9_48():
            return "done" if this.done else human(this.remaining)
        Object.defineProperty(Eta.prototype, "text", {"get": _cblgi9_48})
        def _cblgi9_49():
            r = this.remaining
            return None if (r is null) else Math.ceil(r / 1000)
        Object.defineProperty(Eta.prototype, "seconds", {"get": _cblgi9_49})
        def _cblgi9_50():
            r = this.remaining
            return NaN if (r is null) else r
        Eta.prototype.valueOf = _cblgi9_50
        def _cblgi9_51():
            return this.text
        Eta.prototype.toString = _cblgi9_51
        def _cblgi9_52():
            return {"text": this.text, "remaining": this.remaining, "seconds": this.seconds, "elapsed": this.elapsed, "pct": this.pct, "done": this.done, "paused": this.paused, "rate": this.rate}
        Eta.prototype.toJSON = _cblgi9_52
        H.Eta = Eta
        H.human_time = human
        # ----- data types that JavaScript does not have: Heap, Deque and Gamma -----
        # Heap: always hands out the smallest item first (or the biggest, or the best by a key function)
        def Heap(key, max):
            if not (this instanceof Heap):
                return new Heap(key, max)
            this.a = []
            this.key = key if ((typeof(key)) == "function") else None
            this.max = not (not max)
        def _cblgi9_53(h, x):
            return h.key(x) if h.key else x
        hk = _cblgi9_53
        def _cblgi9_54(h, x, y):
            p = hk(h, x)
            q = hk(h, y)
            return (p > q) if h.max else (p < q)
        hless = _cblgi9_54
        def _cblgi9_55(x):
            a = this.a
            i = a.length
            a.push(x)
            while i > 0:
                var p = (i - 1) >> 1
                if not hless(this, a[i], a[p]):
                    break
                var t = a[i]
                a[i] = a[p]
                a[p] = t
                i = p
            return this.a.length
        Heap.prototype.push = _cblgi9_55
        def _cblgi9_56(xs):
            me = this
            def _cblgi9_57(x):
                me.push(x)
            H.__iter(xs).forEach(_cblgi9_57)
            return this
        Heap.prototype.push_all = _cblgi9_56
        def _cblgi9_58():
            a = this.a
            if not a.length:
                return None
            top = a[0]
            last = a.pop()
            if a.length:
                a[0] = last
                var i = 0
                var n = a.length
                cfor ; ; :
                    var l = (2 * i) + 1
                    var r = l + 1
                    var m = i
                    if (l < n) and hless(this, a[l], a[m]):
                        m = l
                    if (r < n) and hless(this, a[r], a[m]):
                        m = r
                    if m == i:
                        break
                    var t = a[i]
                    a[i] = a[m]
                    a[m] = t
                    i = m
            return top
        Heap.prototype.pop = _cblgi9_58
        def _cblgi9_59():
            return this.a[0] if this.a.length else None
        Heap.prototype.peek = _cblgi9_59
        def _cblgi9_60():
            this.a = []
            return this
        Heap.prototype.clear = _cblgi9_60
        def _cblgi9_61(x):
            return this.a.indexOf(x) >= 0
        Heap.prototype.includes = _cblgi9_61
        def _cblgi9_62():
            c = new Heap(this.key, this.max)
            c.a = this.a.slice()
            var out = []
            while c.a.length:
                out.push(c.pop())
            return out
        Heap.prototype.to_list = _cblgi9_62
        def _cblgi9_63():
            return this.to_list()
        Heap.prototype.toJSON = _cblgi9_63
        def _cblgi9_64():
            return this.to_list()[Symbol.iterator]()
        Heap.prototype[Symbol.iterator] = _cblgi9_64
        def _cblgi9_65():
            return this.a.length
        Object.defineProperty(Heap.prototype, "size", {"get": _cblgi9_65})
        def _cblgi9_66():
            return this.a.length == 0
        Object.defineProperty(Heap.prototype, "empty", {"get": _cblgi9_66})
        def _cblgi9_67(xs, key, max):
            return new Heap(key, max).push_all(xs)
        Heap.from = _cblgi9_67
        H.Heap = Heap
        def _cblgi9_68(key):
            return new Heap(key, False)
        H.MinHeap = _cblgi9_68
        def _cblgi9_69(key):
            return new Heap(key, True)
        H.MaxHeap = _cblgi9_69
        # Deque: a line you can add to and take from at BOTH ends, quickly
        def Deque(items, max_size):
            if not (this instanceof Deque):
                return new Deque(items, max_size)
            this.buf = new Array(8)
            this.head = 0
            this.n = 0
            this.cap = Math.floor(max_size) if (((typeof(max_size)) == "number") and (max_size > 0)) else 0
            if items:
                var me = this
                def _cblgi9_70(x):
                    me.push_back(x)
                H.__iter(items).forEach(_cblgi9_70)
        def _cblgi9_71():
            nb = new Array(this.buf.length * 2)
            cfor var i = 0; i < this.n; i += 1:
                nb[i] = this.buf[(this.head + i) % this.buf.length]
            this.buf = nb
            this.head = 0
        Deque.prototype.__grow = _cblgi9_71
        def _cblgi9_72(x):
            if this.cap and (this.n >= this.cap):
                this.pop_front()
            if this.n == this.buf.length:
                this.__grow()
            this.buf[(this.head + this.n) % this.buf.length] = x
            this.n += 1
            return this.n
        Deque.prototype.push_back = _cblgi9_72
        def _cblgi9_73(x):
            if this.cap and (this.n >= this.cap):
                this.pop_back()
            if this.n == this.buf.length:
                this.__grow()
            this.head = ((this.head - 1) + this.buf.length) % this.buf.length
            this.buf[this.head] = x
            this.n += 1
            return this.n
        Deque.prototype.push_front = _cblgi9_73
        def _cblgi9_74():
            if not this.n:
                return None
            x = this.buf[this.head]
            this.buf[this.head] = undefined
            this.head = (this.head + 1) % this.buf.length
            this.n -= 1
            return x
        Deque.prototype.pop_front = _cblgi9_74
        def _cblgi9_75():
            if not this.n:
                return None
            i = ((this.head + this.n) - 1) % this.buf.length
            x = this.buf[i]
            this.buf[i] = undefined
            this.n -= 1
            return x
        Deque.prototype.pop_back = _cblgi9_75
        def _cblgi9_76():
            return this.buf[this.head] if this.n else None
        Deque.prototype.peek_front = _cblgi9_76
        def _cblgi9_77():
            return this.buf[((this.head + this.n) - 1) % this.buf.length] if this.n else None
        Deque.prototype.peek_back = _cblgi9_77
        def _cblgi9_78(i):
            if i < 0:
                i += this.n
            return this.buf[(this.head + i) % this.buf.length] if ((i >= 0) and (i < this.n)) else None
        Deque.prototype.get = _cblgi9_78
        def _cblgi9_79(k):
            k = Math.trunc(k or 1)
            cfor var i = 0; i < (Math.abs(k) % Math.max(1, this.n)); i += 1:
                if k > 0:
                    this.push_front(this.pop_back())
                else:
                    this.push_back(this.pop_front())
            return this
        Deque.prototype.rotate = _cblgi9_79
        def _cblgi9_80():
            this.buf = new Array(8)
            this.head = 0
            this.n = 0
            return this
        Deque.prototype.clear = _cblgi9_80
        def _cblgi9_81(x):
            return this.to_list().indexOf(x) >= 0
        Deque.prototype.includes = _cblgi9_81
        def _cblgi9_82():
            var out = []
            cfor var i = 0; i < this.n; i += 1:
                out.push(this.buf[(this.head + i) % this.buf.length])
            return out
        Deque.prototype.to_list = _cblgi9_82
        def _cblgi9_83():
            return this.to_list()
        Deque.prototype.toJSON = _cblgi9_83
        def _cblgi9_84():
            return this.to_list()[Symbol.iterator]()
        Deque.prototype[Symbol.iterator] = _cblgi9_84
        Deque.prototype.append = Deque.prototype.push_back
        Deque.prototype.appendleft = Deque.prototype.push_front
        Deque.prototype.popleft = Deque.prototype.pop_front
        Deque.prototype.pop = Deque.prototype.pop_back
        Deque.prototype.peek = Deque.prototype.peek_front
        def _cblgi9_85():
            return this.n
        Object.defineProperty(Deque.prototype, "size", {"get": _cblgi9_85})
        def _cblgi9_86():
            return this.n == 0
        Object.defineProperty(Deque.prototype, "empty", {"get": _cblgi9_86})
        H.Deque = Deque
        # Gamma: a number that glides. It stays between a min and a max, moves smoothly to new targets, remembers where it has been,
        # tells you when it changes, and still works in maths (gamma + 1). Made for bars, counters and anything that should not jump.
        def _cblgi9_87(t):
            return t
        def _cblgi9_88(t):
            return (t * t) * t
        def _cblgi9_89(t):
            return 1 - Math.pow(1 - t, 3)
        def _cblgi9_90(t):
            return (((4 * t) * t) * t) if (t < .5) else (1 - (Math.pow(((-2) * t) + 2, 3) / 2))
        def _cblgi9_91(t):
            c1 = 1.70158
            c3 = c1 + 1
            return (1 + (c3 * Math.pow(t - 1, 3))) + (c1 * Math.pow(t - 1, 2))
        def _cblgi9_92(t):
            return t if ((t == 0) or (t == 1)) else ((Math.pow(2, (-10) * t) * Math.sin((((t * 10) - .75) * (2 * Math.PI)) / 3)) + 1)
        EASES = {"linear": _cblgi9_87, "in": _cblgi9_88, "out": _cblgi9_89, "in-out": _cblgi9_90, "bounce": _cblgi9_91, "spring": _cblgi9_92}
        gammas = []
        gTimer = 0
        def gTick():
            now = Date.now()
            live = []
            def _cblgi9_93(g):
                if not g.anim:
                    return
                a = g.anim
                t = Math.min(1, (now - a.t0) / a.ms)
                nv = a.from + ((a.to - a.from) * a.ease(t))
                g.__put(nv)
                if t >= 1:
                    g.__put(a.to)
                    g.anim = None
                    g.__fire(True)
                else:
                    g.__fire(False)
                    live.push(g)
            gammas.forEach(_cblgi9_93)
            gammas = live
            gTimer = setTimeout(gTick, 16) if gammas.length else 0
            if H.__gammaHook:
                H.__gammaHook()
        def Gamma(value, min, max):
            if not (this instanceof Gamma):
                return new Gamma(value, min, max)
            this.min = min if ((typeof(min)) == "number") else (-Infinity)
            this.max = max if ((typeof(max)) == "number") else Infinity
            this.v = 0
            this.anim = None
            this.hist = []
            this.subs = []
            this.tgt = None
            this.__gamma = True
            this.__put(value if ((typeof(value)) == "number") else 0)
            this.hist = [this.v]
        def _cblgi9_94(x):
            x = Math.min(this.max, Math.max(this.min, Number(x) or 0))
            if x != this.v:
                this.v = x
                this.hist.push(x)
                if this.hist.length > 50:
                    this.hist.shift()
        Gamma.prototype.__put = _cblgi9_94
        def _cblgi9_95(done):
            me = this
            def _cblgi9_96(f):
                try:
                    f(me.v, done)
                except Exception as e:
                    if H.__err:
                        H.__err(e)
            this.subs.slice().forEach(_cblgi9_96)
        Gamma.prototype.__fire = _cblgi9_95
        def _cblgi9_97(x):
            this.anim = None
            this.tgt = None
            this.__put(x)
            this.__fire(True)
            if H.__gammaHook:
                H.__gammaHook()
            return this
        Gamma.prototype.set = _cblgi9_97
        def _cblgi9_98(d):
            return this.set(this.v + d)
        Gamma.prototype.add = _cblgi9_98
        def _cblgi9_99(target, ms, ease):
            target = Math.min(this.max, Math.max(this.min, Number(target) or 0))
            ms = Math.min(60000, Math.max(0, Number(ms) if (Number(ms) == Number(ms)) else 400))
            if not ms:
                return this.set(target)
            this.tgt = target
            this.anim = {"from": this.v, "to": target, "t0": Date.now(), "ms": ms, "ease": EASES[ease] or EASES.out}
            if gammas.indexOf(this) < 0:
                gammas.push(this)
            if not gTimer:
                gTimer = setTimeout(gTick, 16)
            return this
        Gamma.prototype.to = _cblgi9_99
        def _cblgi9_100():
            this.anim = None
            this.tgt = None
            return this
        Gamma.prototype.stop = _cblgi9_100
        def _cblgi9_101(fn):
            if ((typeof(fn)) == "function") and (this.subs.length < 20):
                this.subs.push(fn)
            return this
        Gamma.prototype.on = _cblgi9_101
        def _cblgi9_102(n):
            return this.hist.slice(-(n or 10))
        Gamma.prototype.history = _cblgi9_102
        def _cblgi9_103():
            return this.v
        Gamma.prototype.valueOf = _cblgi9_103
        def _cblgi9_104():
            return String(this.v)
        Gamma.prototype.toString = _cblgi9_104
        def _cblgi9_105():
            return this.v
        Gamma.prototype.toJSON = _cblgi9_105
        def _cblgi9_106():
            return this.v
        def _cblgi9_107(x):
            this.set(x)
        Object.defineProperty(Gamma.prototype, "value", {"get": _cblgi9_106, "set": _cblgi9_107})
        def _cblgi9_108():
            return this.v if (this.tgt is null) else this.tgt
        Object.defineProperty(Gamma.prototype, "target", {"get": _cblgi9_108})
        def _cblgi9_109():
            return not this.anim
        Object.defineProperty(Gamma.prototype, "done", {"get": _cblgi9_109})
        def _cblgi9_110():
            span = this.max - this.min
            return ((this.v - this.min) / span) if (isFinite(span) and (span > 0)) else 0
        Object.defineProperty(Gamma.prototype, "pct", {"get": _cblgi9_110})
        def _cblgi9_111():
            return (((this.anim.to - this.anim.from) / this.anim.ms) * 1000) if this.anim else 0
        Object.defineProperty(Gamma.prototype, "velocity", {"get": _cblgi9_111})
        H.Gamma = Gamma
        def _cblgi9_112(x):
            if x == None:
                return 0
            if ((typeof(x.size)) == "number") and (not ((x instanceof Set) or (x instanceof Map))):
                return x.size
            if ((typeof(x)) == "string") or Array.isArray(x):
                return x.length
            if (x instanceof Set) or (x instanceof Map):
                return x.size
            return Object.keys(x).length
        H.len = _cblgi9_112
        def _cblgi9_113(a, b, s):
            if b == undefined:
                b = a
                a = 0
            s = s or 1
            r = []
            if s > 0:
                cfor var i = a; (i < b) and (r.length < 1e6); i += s:
                    r.push(i)
            else:
                cfor i = a; (i > b) and (r.length < 1e6); i += s:
                    r.push(i)
            return r
        H.range = _cblgi9_113
        def _cblgi9_114(x):
            if (x is null) or (x == undefined):
                return "None"
            if x == True:
                return "True"
            if x == False:
                return "False"
            if (typeof(x)) == "object":
                try:
                    return JSON.stringify(x)
                except Exception as e:
                    return String(x)
            return String(x)
        H.str = _cblgi9_114
        def _cblgi9_115(x):
            n = parseFloat(x) if ((typeof(x)) == "string") else Number(x)
            return Math.trunc(n) if isFinite(n) else 0
        H.int = _cblgi9_115
        def _cblgi9_116(x):
            n = Number(x)
            return n if isFinite(n) else 0
        H.float = _cblgi9_116
        H.abs = Math.abs
        def _cblgi9_117(x, d):
            f = Math.pow(10, d or 0)
            return Math.round(x * f) / f
        H.round = _cblgi9_117
        def _cblgi9_118():
            a = arguments[0] if ((arguments.length == 1) and Array.isArray(arguments[0])) else Array.prototype.slice.call(arguments)
            return Math.min.apply(None, a)
        H.min = _cblgi9_118
        def _cblgi9_119():
            a = arguments[0] if ((arguments.length == 1) and Array.isArray(arguments[0])) else Array.prototype.slice.call(arguments)
            return Math.max.apply(None, a)
        H.max = _cblgi9_119
        def _cblgi9_120(a):
            def _cblgi9_121(x, y):
                return x + y
            return (a or []).reduce(_cblgi9_121, 0)
        H.sum = _cblgi9_120
        def _cblgi9_122(o):
            return Object.keys(o or {})
        H.keys = _cblgi9_122
        def _cblgi9_123(o):
            return Object.values(o or {})
        H.values = _cblgi9_123
        def _cblgi9_124(o):
            return Object.entries(o or {})
        H.items = _cblgi9_124
        def _cblgi9_125(a, key):
            c = Array.from(a or [])
            def _cblgi9_126(x, y):
                p = key(x)
                q = key(y)
                return (-1) if (p < q) else (1 if (p > q) else 0)
            def _cblgi9_127(x, y):
                return (-1) if (x < y) else (1 if (x > y) else 0)
            return c.sort(_cblgi9_126) if key else c.sort(_cblgi9_127)
        H.sorted = _cblgi9_125
        def _cblgi9_128(a):
            return Array.from(a or []).reverse()
        H.reversed = _cblgi9_128
        def _cblgi9_129(a):
            def _cblgi9_130(x, i):
                return [i, x]
            return H.__iter(a).map(_cblgi9_130)
        H.enumerate = _cblgi9_129
        def _cblgi9_131():
            def _cblgi9_132(x):
                return x if ((typeof(x)) == "string") else H.str(x)
            s = Array.prototype.map.call(arguments, _cblgi9_132).join(" ")
            if out:
                out("log", s)
        H.print = _cblgi9_131
        H.log = H.print
        def _cblgi9_133():
            return new Date().toISOString().slice(0, 19).replace("T", " ")
        H.now = _cblgi9_133
        def _cblgi9_134():
            return new Date().toISOString().slice(0, 10)
        H.today = _cblgi9_134
        def _cblgi9_135():
            return Math.floor(Date.now() / 1000)
        H.timestamp = _cblgi9_135
        H.random = Math.random
        def _cblgi9_136(a, b):
            a = Math.ceil(a)
            b = Math.floor(b)
            return a + Math.floor(Math.random() * ((b - a) + 1))
        H.randint = _cblgi9_136
        def _cblgi9_137(l):
            return l[Math.floor(Math.random() * l.length)]
        H.choice = _cblgi9_137
        def _cblgi9_138(l):
            c = l.slice()
            cfor var i = c.length - 1; i > 0; i -= 1:
                var j = Math.floor(Math.random() * (i + 1))
                var t = c[i]
                c[i] = c[j]
                c[j] = t
            return c
        H.shuffle = _cblgi9_138
        def _cblgi9_139(ms):
            def _cblgi9_140(r):
                setTimeout(r, Math.min(Math.max(0, Number(ms) or 0), 60000))
            return new Promise(_cblgi9_140)
        H.sleep = _cblgi9_139
        H.Math = Math
        H.JSON = JSON
        H.Date = Date
        H.Object = Object
        H.Array = Array
        H.String = String
        H.Number = Number
        H.Set = Set
        H.Map = Map
        H.Promise = Promise
        H.RegExp = RegExp
        H.Error = Error
        H.parseInt = parseInt
        H.parseFloat = parseFloat
        H.isNaN = isNaN
        H.console = {"log": H.print}
        return H
    root.WYRT = {"make": make}
_cblgi9_1(window if ((typeof(window)) != "undefined") else globalThis)
