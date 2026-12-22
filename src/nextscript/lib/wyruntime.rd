# radix: js
# The small toolbox every Wython program can use (len, range, str, ...). It runs inside the sealed runner frame, and in the tests. Uncopyright.
def fn_root_lgi9(root):
    use strict
    def make(S, out):
        H = {}
        ticks = 0
        def fn_names(names):
            def each_n(n):
                if not Object.prototype.hasOwnProperty.call(S, n) and not n in H:
                    S[n] = undefined
            names.forEach(each_n)
        H.__g = fn_names
        def fn_2():
            if (++ticks) > 3000000:
                ticks = 0
                raise new Error("This loop ran too long, so it was stopped")
        H.__tick = fn_2
        def fn_3():
            ticks = 0
        H.__resetTicks = fn_3
        def fn_a(a, b):
            if Array.isArray(b) or typeof(b) == "string":
                return b.indexOf(a) >= 0
            if b instanceof Set or b instanceof Map:
                return b.has(a)
            if b and typeof(b.includes) == "function" and (b instanceof H.Heap or b instanceof H.Deque):
                return b.includes(a)
            if b and typeof(b) == "object":
                return Object.prototype.hasOwnProperty.call(b, a)
            return False
        H.__in = fn_a
        def fn_x(x):
            if Array.isArray(x):
                return x
            if typeof(x) == "string":
                return Array.from(x)
            if x instanceof Set:
                return Array.from(x)
            if x instanceof Map:
                return Array.from(x.keys())
            if x and typeof(x[Symbol.iterator]) == "function":
                return Array.from(x)
            if x and typeof(x) == "object":
                return Object.keys(x)
            if x is null or x == undefined:
                return []
            raise new TypeError("Cannot loop over " + String(x))
        H.__iter = fn_x
        def fn_c(C):
            def fn_t(t, th, args):
                return new t(*args)
            return new Proxy(C, {"apply": fn_t})
        H.__cls = fn_c
        # ----- algebraic effects: perform Ask("Name?") pauses a function; a handle block answers and decides whether to resume it -----
        fxStack = []
        fxDecl = {}
        def fn_name(name, params):
            fxDecl[name] = params
        H.__effect = fn_name
        def fn_thunk(thunk, handlers):
            frame = {"h": handlers, "active": True, "waiting": None}
            def fn_4():
                frame.active = False
                i = fxStack.indexOf(frame)
                if i >= 0:
                    fxStack.splice(i, 1)
            finish = fn_4
            frame.finish = finish
            def fn_resolve(resolve, reject):
                frame.waiting = {"res": resolve, "rej": reject}
                fxStack.push(frame)
                var body
                try:
                    body = Promise.resolve(thunk())
                except Exception as e:
                    finish()
                    reject(e)
                    return
                def then_v(v):
                    if not frame.active:
                        return
                    rf = handlers.__return if Object.prototype.hasOwnProperty.call(handlers, "__return") else None
                    def then_out(out):
                        if not frame.active:
                            return
                        finish()
                        frame.waiting.res(out)
                    return Promise.resolve(rf(v) if rf else v).then(then_out)
                def on_error(e):
                    if not frame.active:
                        return
                    finish()
                    frame.waiting.rej(e)
                body.then(then_v).catch(on_error)
            return new Promise(fn_resolve)
        H.__handle = fn_thunk
        def fn_name_2(name, args):
            decl = fxDecl[name]
            if decl and decl.length != args.length:
                return Promise.reject(new TypeError("The effect " + name + " takes " + decl.length + " value(s) but got " + args.length))
            frame = None
            cfor var i = fxStack.length - 1; i >= 0; i -= 1:
                var f = fxStack[i]
                if f.active and Object.prototype.hasOwnProperty.call(f.h, name):
                    frame = f
                    break
            if not frame:
                return Promise.reject(new Error("Nobody handles the effect " + name + ". Wrap the code in \"handle ...:\" with an \"on " + name + "(...)\" clause"))
            def fn_resumebody(resumeBody, failBody):
                prev = frame.waiting
                used = False
                restP = None
                def fn_5():
                    if used:
                        raise new Error("resume can only be used once")
                    used = True
                    def fn_res(res, rej):
                        frame.waiting = {"res": res, "rej": rej}
                    restP = new Promise(fn_res)
                arm = fn_5
                def fn_v(v):
                    arm()
                    if frame.active:
                        resumeBody(v)
                    return restP
                resume = fn_v
                def fn_err(err):
                    arm()
                    if frame.active:
                        failBody(err if err instanceof Error else new Error(String(err)))
                    return restP
                resume.fail = resume["throw"] = fn_err
                def then_2():
                    return frame.h[name].apply(None, args.concat([resume]))
                def then_R(R):
                    if used:
                        if R == undefined:
                            return restP.then(prev.res, prev.rej)
                        prev.res(R)
                        return
                    if not frame.active:
                        return
                    frame.finish()
                    prev.res(R)
                def then_e(e):
                    # the handler did not resume: the paused code is thrown away and R is the answer
                    frame.finish()
                    prev.rej(e)
                Promise.resolve().then(then_2).then(then_R, then_e)
            return new Promise(fn_resumebody)
        H.__perform = fn_name_2
        # ----- Eta: time left. A countdown (Eta(5000)) or an estimate from progress (Eta.track(100) then report(40)) -----
        etas = []
        eTimer = 0
        def human(ms):
            if ms is null or ms == undefined or not isFinite(ms):
                return "estimating..."
            s = Math.ceil(ms / 1000)
            if s <= 0:
                return "done"
            def fn_n(n):
                return "0" + n if n < 10 else "" + n
            d = Math.floor(s / 86400)
            h2 = Math.floor(s % 86400 / 3600)
            m = Math.floor(s % 3600 / 60)
            sec = s % 60
            pad = fn_n
            if d:
                return d + "d " + pad(h2) + "h"
            if h2:
                return h2 + "h " + pad(m) + "m"
            if m:
                return m + "m " + pad(sec) + "s"
            return sec + "s"
        def Eta(ms, mode):
            if not this instanceof Eta:
                return new Eta(ms, mode)
            now = Date.now()
            this.mode = "track" if mode == "track" else "count"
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
            if etas.indexOf(e) < 0 and etas.length < 50:
                etas.push(e)
            if not eTimer:
                eTimer = setInterval(eTick, 250)
        def eTick():
            live = []
            def each_e(e):
                if e.fired and not e.paused:
                    return
                if not e.paused:
                    e.__tick()
                if not e.fired:
                    live.push(e)
            etas.forEach(each_e)
            def keep_e(e):
                return e.paused and live.indexOf(e) < 0
            etas = live.concat(etas.filter(keep_e))
            if not etas.length:
                clearInterval(eTimer)
                eTimer = 0
            if H.__gammaHook:
                H.__gammaHook()
        def fn_6():
            me = this
            def each_f(f):
                try:
                    f(me)
                except Exception as x:
                    if H.__err:
                        H.__err(x)
            this.tickers.slice().forEach(each_f)
            if this.done and not this.fired:
                this.fired = True
                def each_f_2(f):
                    try:
                        f(me)
                    except Exception as x:
                        if H.__err:
                            H.__err(x)
                this.dones.slice().forEach(each_f_2)
        Eta.prototype.__tick = fn_6
        def fn_when(when):
            t = (when if when > 1e12 else when * 1000) if typeof(when) == "number" else new Date(when).getTime()
            return new Eta(Math.max(0, t - Date.now()))
        Eta.until = fn_when
        def fn_total(total):
            return new Eta(total, "track")
        Eta.track = fn_total
        def fn_done(done):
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
        Eta.prototype.report = fn_done
        def fn_by(by):
            return this.report(this.n + (1 if by == undefined else by))
        Eta.prototype.advance = fn_by
        def fn_7():
            if not this.paused:
                this.left = this.remaining
                this.paused = True
            return this
        Eta.prototype.pause = fn_7
        def fn_8():
            if this.paused:
                this.paused = False
                this.end = Date.now() + (this.left if this.mode == "count" else 0)
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.resume = fn_8
        def fn_ms(ms):
            if this.mode == "count":
                if this.paused:
                    this.left = Math.max(0, this.left + ms)
                else:
                    this.end += ms
                this.total += ms
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.add = fn_ms
        def fn_ms_2(ms):
            now = Date.now()
            this.t0 = now
            this.fired = False
            this.paused = False
            if this.mode == "count":
                this.total = this.total if ms == undefined else Math.max(0, Number(ms) or 0)
                this.end = now + this.total
            else:
                this.n = 0
                this.samples = [[now, 0]]
            __etaStart(this)
            return this
        Eta.prototype.reset = fn_ms_2
        def fn_9():
            this.fired = True
            return this
        Eta.prototype.stop = fn_9
        def fn_fn(fn):
            if typeof(fn) == "function" and this.tickers.length < 10:
                this.tickers.push(fn)
            return this
        Eta.prototype.on_tick = fn_fn
        def fn_fn_2(fn):
            if typeof(fn) != "function":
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
        Eta.prototype.on_done = fn_fn_2
        def fn_10():
            if this.mode == "count":
                return this.left if this.paused else Math.max(0, this.end - Date.now())
            if this.n >= this.total:
                return 0
            r = this.rate
            return (this.total - this.n) / r * 1000 if r > 0 else None
        Object.defineProperty(Eta.prototype, "remaining", {"get": fn_10})
        def fn_11():
            # units per second, from the recent reports
            a = this.samples[0]
            b = this.samples[this.samples.length - 1]
            if not a or not b or b[0] <= a[0]:
                return 0
            return (b[1] - a[1]) / ((b[0] - a[0]) / 1000)
        Object.defineProperty(Eta.prototype, "rate", {"get": fn_11})
        def fn_12():
            return Math.max(0, this.total - this.remaining) if this.mode == "count" else Date.now() - this.t0
        Object.defineProperty(Eta.prototype, "elapsed", {"get": fn_12})
        def fn_13():
            if this.mode == "count":
                return Math.min(1, Math.max(0, 1 - this.remaining / this.total)) if this.total > 0 else 1
            return Math.min(1, this.n / this.total)
        Object.defineProperty(Eta.prototype, "pct", {"get": fn_13})
        def fn_14():
            return this.remaining <= 0 if this.mode == "count" else this.n >= this.total
        Object.defineProperty(Eta.prototype, "done", {"get": fn_14})
        def fn_15():
            return "done" if this.done else human(this.remaining)
        Object.defineProperty(Eta.prototype, "text", {"get": fn_15})
        def fn_16():
            r = this.remaining
            return None if r is null else Math.ceil(r / 1000)
        Object.defineProperty(Eta.prototype, "seconds", {"get": fn_16})
        def fn_17():
            r = this.remaining
            return NaN if r is null else r
        Eta.prototype.valueOf = fn_17
        def fn_18():
            return this.text
        Eta.prototype.toString = fn_18
        def fn_19():
            return {"text": this.text, "remaining": this.remaining, "seconds": this.seconds, "elapsed": this.elapsed, "pct": this.pct, "done": this.done, "paused": this.paused, "rate": this.rate}
        Eta.prototype.toJSON = fn_19
        H.Eta = Eta
        H.human_time = human
        # ----- data types that JavaScript does not have: Heap, Deque and Gamma -----
        # Heap: always hands out the smallest item first (or the biggest, or the best by a key function)
        def Heap(key, max):
            if not this instanceof Heap:
                return new Heap(key, max)
            this.a = []
            this.key = key if typeof(key) == "function" else None
            this.max = not not max
        def fn_h(h, x):
            return h.key(x) if h.key else x
        hk = fn_h
        def fn_h_2(h, x, y):
            p = hk(h, x)
            q = hk(h, y)
            return p > q if h.max else p < q
        hless = fn_h_2
        def fn_x_2(x):
            a = this.a
            i = a.length
            a.push(x)
            while i > 0:
                var p = i - 1 >> 1
                if not hless(this, a[i], a[p]):
                    break
                var t = a[i]
                a[i] = a[p]
                a[p] = t
                i = p
            return this.a.length
        Heap.prototype.push = fn_x_2
        def fn_xs(xs):
            me = this
            def each_x(x):
                me.push(x)
            H.__iter(xs).forEach(each_x)
            return this
        Heap.prototype.push_all = fn_xs
        def fn_20():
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
                    var l = 2 * i + 1
                    var r = l + 1
                    var m = i
                    if l < n and hless(this, a[l], a[m]):
                        m = l
                    if r < n and hless(this, a[r], a[m]):
                        m = r
                    if m == i:
                        break
                    var t = a[i]
                    a[i] = a[m]
                    a[m] = t
                    i = m
            return top
        Heap.prototype.pop = fn_20
        def fn_21():
            return this.a[0] if this.a.length else None
        Heap.prototype.peek = fn_21
        def fn_22():
            this.a = []
            return this
        Heap.prototype.clear = fn_22
        def fn_x_3(x):
            return this.a.indexOf(x) >= 0
        Heap.prototype.includes = fn_x_3
        def fn_23():
            c = new Heap(this.key, this.max)
            c.a = this.a.slice()
            var out = []
            while c.a.length:
                out.push(c.pop())
            return out
        Heap.prototype.to_list = fn_23
        def fn_24():
            return this.to_list()
        Heap.prototype.toJSON = fn_24
        def fn_25():
            return this.to_list()[Symbol.iterator]()
        Heap.prototype[Symbol.iterator] = fn_25
        def fn_26():
            return this.a.length
        Object.defineProperty(Heap.prototype, "size", {"get": fn_26})
        def fn_27():
            return this.a.length == 0
        Object.defineProperty(Heap.prototype, "empty", {"get": fn_27})
        def fn_xs_2(xs, key, max):
            return new Heap(key, max).push_all(xs)
        Heap.from = fn_xs_2
        H.Heap = Heap
        def fn_key(key):
            return new Heap(key, False)
        H.MinHeap = fn_key
        def fn_key_2(key):
            return new Heap(key, True)
        H.MaxHeap = fn_key_2
        # Deque: a line you can add to and take from at BOTH ends, quickly
        def Deque(items, max_size):
            if not this instanceof Deque:
                return new Deque(items, max_size)
            this.buf = new Array(8)
            this.head = 0
            this.n = 0
            this.cap = Math.floor(max_size) if typeof(max_size) == "number" and max_size > 0 else 0
            if items:
                var me = this
                def each_x_2(x):
                    me.push_back(x)
                H.__iter(items).forEach(each_x_2)
        def fn_28():
            nb = new Array(this.buf.length * 2)
            cfor var i = 0; i < this.n; i += 1:
                nb[i] = this.buf[(this.head + i) % this.buf.length]
            this.buf = nb
            this.head = 0
        Deque.prototype.__grow = fn_28
        def fn_x_4(x):
            if this.cap and this.n >= this.cap:
                this.pop_front()
            if this.n == this.buf.length:
                this.__grow()
            this.buf[(this.head + this.n) % this.buf.length] = x
            this.n += 1
            return this.n
        Deque.prototype.push_back = fn_x_4
        def fn_x_5(x):
            if this.cap and this.n >= this.cap:
                this.pop_back()
            if this.n == this.buf.length:
                this.__grow()
            this.head = (this.head - 1 + this.buf.length) % this.buf.length
            this.buf[this.head] = x
            this.n += 1
            return this.n
        Deque.prototype.push_front = fn_x_5
        def fn_29():
            if not this.n:
                return None
            x = this.buf[this.head]
            this.buf[this.head] = undefined
            this.head = (this.head + 1) % this.buf.length
            this.n -= 1
            return x
        Deque.prototype.pop_front = fn_29
        def fn_30():
            if not this.n:
                return None
            i = (this.head + this.n - 1) % this.buf.length
            x = this.buf[i]
            this.buf[i] = undefined
            this.n -= 1
            return x
        Deque.prototype.pop_back = fn_30
        def fn_31():
            return this.buf[this.head] if this.n else None
        Deque.prototype.peek_front = fn_31
        def fn_32():
            return this.buf[(this.head + this.n - 1) % this.buf.length] if this.n else None
        Deque.prototype.peek_back = fn_32
        def fn_i(i):
            if i < 0:
                i += this.n
            return this.buf[(this.head + i) % this.buf.length] if i >= 0 and i < this.n else None
        Deque.prototype.get = fn_i
        def fn_k(k):
            k = Math.trunc(k or 1)
            cfor var i = 0; i < Math.abs(k) % Math.max(1, this.n); i += 1:
                if k > 0:
                    this.push_front(this.pop_back())
                else:
                    this.push_back(this.pop_front())
            return this
        Deque.prototype.rotate = fn_k
        def fn_33():
            this.buf = new Array(8)
            this.head = 0
            this.n = 0
            return this
        Deque.prototype.clear = fn_33
        def fn_x_6(x):
            return this.to_list().indexOf(x) >= 0
        Deque.prototype.includes = fn_x_6
        def fn_34():
            var out = []
            cfor var i = 0; i < this.n; i += 1:
                out.push(this.buf[(this.head + i) % this.buf.length])
            return out
        Deque.prototype.to_list = fn_34
        def fn_35():
            return this.to_list()
        Deque.prototype.toJSON = fn_35
        def fn_36():
            return this.to_list()[Symbol.iterator]()
        Deque.prototype[Symbol.iterator] = fn_36
        Deque.prototype.append = Deque.prototype.push_back
        Deque.prototype.appendleft = Deque.prototype.push_front
        Deque.prototype.popleft = Deque.prototype.pop_front
        Deque.prototype.pop = Deque.prototype.pop_back
        Deque.prototype.peek = Deque.prototype.peek_front
        def fn_37():
            return this.n
        Object.defineProperty(Deque.prototype, "size", {"get": fn_37})
        def fn_38():
            return this.n == 0
        Object.defineProperty(Deque.prototype, "empty", {"get": fn_38})
        H.Deque = Deque
        # Gamma: a number that glides. It stays between a min and a max, moves smoothly to new targets, remembers where it has been,
        # tells you when it changes, and still works in maths (gamma + 1). Made for bars, counters and anything that should not jump.
        def fn_t_2(t):
            return t
        def fn_t_3(t):
            return t * t * t
        def fn_t_4(t):
            return 1 - Math.pow(1 - t, 3)
        def fn_t_5(t):
            return 4 * t * t * t if t < .5 else 1 - Math.pow(-2 * t + 2, 3) / 2
        def fn_t_6(t):
            c1 = 1.70158
            c3 = c1 + 1
            return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2)
        def fn_t_7(t):
            return t if t == 0 or t == 1 else Math.pow(2, -10 * t) * Math.sin((t * 10 - .75) * (2 * Math.PI) / 3) + 1
        EASES = {"linear": fn_t_2, "in": fn_t_3, "out": fn_t_4, "in-out": fn_t_5, "bounce": fn_t_6, "spring": fn_t_7}
        gammas = []
        gTimer = 0
        def gTick():
            now = Date.now()
            live = []
            def each_g(g):
                if not g.anim:
                    return
                a = g.anim
                t = Math.min(1, (now - a.t0) / a.ms)
                nv = a.from + (a.to - a.from) * a.ease(t)
                g.__put(nv)
                if t >= 1:
                    g.__put(a.to)
                    g.anim = None
                    g.__fire(True)
                else:
                    g.__fire(False)
                    live.push(g)
            gammas.forEach(each_g)
            gammas = live
            gTimer = setTimeout(gTick, 16) if gammas.length else 0
            if H.__gammaHook:
                H.__gammaHook()
        def Gamma(value, min, max):
            if not this instanceof Gamma:
                return new Gamma(value, min, max)
            this.min = min if typeof(min) == "number" else -Infinity
            this.max = max if typeof(max) == "number" else Infinity
            this.v = 0
            this.anim = None
            this.hist = []
            this.subs = []
            this.tgt = None
            this.__gamma = True
            this.__put(value if typeof(value) == "number" else 0)
            this.hist = [this.v]
        def fn_x_7(x):
            x = Math.min(this.max, Math.max(this.min, Number(x) or 0))
            if x != this.v:
                this.v = x
                this.hist.push(x)
                if this.hist.length > 50:
                    this.hist.shift()
        Gamma.prototype.__put = fn_x_7
        def fn_done_2(done):
            me = this
            def each_f_3(f):
                try:
                    f(me.v, done)
                except Exception as e:
                    if H.__err:
                        H.__err(e)
            this.subs.slice().forEach(each_f_3)
        Gamma.prototype.__fire = fn_done_2
        def fn_x_8(x):
            this.anim = None
            this.tgt = None
            this.__put(x)
            this.__fire(True)
            if H.__gammaHook:
                H.__gammaHook()
            return this
        Gamma.prototype.set = fn_x_8
        def fn_d(d):
            return this.set(this.v + d)
        Gamma.prototype.add = fn_d
        def fn_target(target, ms, ease):
            target = Math.min(this.max, Math.max(this.min, Number(target) or 0))
            ms = Math.min(60000, Math.max(0, Number(ms) if Number(ms) == Number(ms) else 400))
            if not ms:
                return this.set(target)
            this.tgt = target
            this.anim = {"from": this.v, "to": target, "t0": Date.now(), "ms": ms, "ease": EASES[ease] or EASES.out}
            if gammas.indexOf(this) < 0:
                gammas.push(this)
            if not gTimer:
                gTimer = setTimeout(gTick, 16)
            return this
        Gamma.prototype.to = fn_target
        def fn_39():
            this.anim = None
            this.tgt = None
            return this
        Gamma.prototype.stop = fn_39
        def fn_fn_3(fn):
            if typeof(fn) == "function" and this.subs.length < 20:
                this.subs.push(fn)
            return this
        Gamma.prototype.on = fn_fn_3
        def fn_n_2(n):
            return this.hist.slice(-(n or 10))
        Gamma.prototype.history = fn_n_2
        def fn_40():
            return this.v
        Gamma.prototype.valueOf = fn_40
        def fn_41():
            return String(this.v)
        Gamma.prototype.toString = fn_41
        def fn_42():
            return this.v
        Gamma.prototype.toJSON = fn_42
        def fn_43():
            return this.v
        def fn_x_9(x):
            this.set(x)
        Object.defineProperty(Gamma.prototype, "value", {"get": fn_43, "set": fn_x_9})
        def fn_44():
            return this.v if this.tgt is null else this.tgt
        Object.defineProperty(Gamma.prototype, "target", {"get": fn_44})
        def fn_45():
            return not this.anim
        Object.defineProperty(Gamma.prototype, "done", {"get": fn_45})
        def fn_46():
            span = this.max - this.min
            return (this.v - this.min) / span if isFinite(span) and span > 0 else 0
        Object.defineProperty(Gamma.prototype, "pct", {"get": fn_46})
        def fn_47():
            return (this.anim.to - this.anim.from) / this.anim.ms * 1000 if this.anim else 0
        Object.defineProperty(Gamma.prototype, "velocity", {"get": fn_47})
        H.Gamma = Gamma
        def fn_x_10(x):
            if x == None:
                return 0
            if typeof(x.size) == "number" and not (x instanceof Set or x instanceof Map):
                return x.size
            if typeof(x) == "string" or Array.isArray(x):
                return x.length
            if x instanceof Set or x instanceof Map:
                return x.size
            return Object.keys(x).length
        H.len = fn_x_10
        def fn_a_2(a, b, s):
            if b == undefined:
                b = a
                a = 0
            s = s or 1
            r = []
            if s > 0:
                cfor var i = a; i < b and r.length < 1e6; i += s:
                    r.push(i)
            else:
                cfor i = a; i > b and r.length < 1e6; i += s:
                    r.push(i)
            return r
        H.range = fn_a_2
        def fn_x_11(x):
            if x is null or x == undefined:
                return "None"
            if x == True:
                return "True"
            if x == False:
                return "False"
            if typeof(x) == "object":
                try:
                    return JSON.stringify(x)
                except Exception as e:
                    return String(x)
            return String(x)
        H.str = fn_x_11
        def fn_x_12(x):
            n = parseFloat(x) if typeof(x) == "string" else Number(x)
            return Math.trunc(n) if isFinite(n) else 0
        H.int = fn_x_12
        def fn_x_13(x):
            n = Number(x)
            return n if isFinite(n) else 0
        H.float = fn_x_13
        H.abs = Math.abs
        def fn_x_14(x, d):
            f = Math.pow(10, d or 0)
            return Math.round(x * f) / f
        H.round = fn_x_14
        def fn_48():
            a = arguments[0] if arguments.length == 1 and Array.isArray(arguments[0]) else Array.prototype.slice.call(arguments)
            return Math.min.apply(None, a)
        H.min = fn_48
        def fn_49():
            a = arguments[0] if arguments.length == 1 and Array.isArray(arguments[0]) else Array.prototype.slice.call(arguments)
            return Math.max.apply(None, a)
        H.max = fn_49
        def fn_a_3(a):
            def reduce_x(x, y):
                return x + y
            return (a or []).reduce(reduce_x, 0)
        H.sum = fn_a_3
        def fn_o(o):
            return Object.keys(o or {})
        H.keys = fn_o
        def fn_o_2(o):
            return Object.values(o or {})
        H.values = fn_o_2
        def fn_o_3(o):
            return Object.entries(o or {})
        H.items = fn_o_3
        def fn_a_4(a, key):
            c = Array.from(a or [])
            def compare_x(x, y):
                p = key(x)
                q = key(y)
                return -1 if p < q else (1 if p > q else 0)
            def compare_x_2(x, y):
                return -1 if x < y else (1 if x > y else 0)
            return c.sort(compare_x) if key else c.sort(compare_x_2)
        H.sorted = fn_a_4
        def fn_a_5(a):
            return Array.from(a or []).reverse()
        H.reversed = fn_a_5
        def fn_a_6(a):
            def map_x(x, i):
                return [i, x]
            return H.__iter(a).map(map_x)
        H.enumerate = fn_a_6
        def fn_50():
            def call_fn_x(x):
                return x if typeof(x) == "string" else H.str(x)
            s = Array.prototype.map.call(arguments, call_fn_x).join(" ")
            if out:
                out("log", s)
        H.print = fn_50
        H.log = H.print
        def fn_51():
            return new Date().toISOString().slice(0, 19).replace("T", " ")
        H.now = fn_51
        def fn_52():
            return new Date().toISOString().slice(0, 10)
        H.today = fn_52
        def fn_53():
            return Math.floor(Date.now() / 1000)
        H.timestamp = fn_53
        H.random = Math.random
        def fn_a_7(a, b):
            a = Math.ceil(a)
            b = Math.floor(b)
            return a + Math.floor(Math.random() * (b - a + 1))
        H.randint = fn_a_7
        def fn_l(l):
            return l[Math.floor(Math.random() * l.length)]
        H.choice = fn_l
        def fn_l_2(l):
            c = l.slice()
            cfor var i = c.length - 1; i > 0; i -= 1:
                var j = Math.floor(Math.random() * (i + 1))
                var t = c[i]
                c[i] = c[j]
                c[j] = t
            return c
        H.shuffle = fn_l_2
        def fn_ms_3(ms):
            def fn_r(r):
                setTimeout(r, Math.min(Math.max(0, Number(ms) or 0), 60000))
            return new Promise(fn_r)
        H.sleep = fn_ms_3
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
fn_root_lgi9(window if typeof(window) != "undefined" else globalThis)
