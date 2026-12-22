# radix: js
# The small toolbox every Wython program can use (len, range, str, ...). It runs inside the sealed runner frame, and in the tests. Uncopyright.
def fn_root_lgi9(root):
    use strict
    def make(S, out):
        H = {}
        ticks = 0
        def __g_2(names):
            def each_n(n):
                if not Object.prototype.hasOwnProperty.call(S, n) and not n in H:
                    S[n] = undefined
            names.forEach(each_n)
        H.__g = __g_2
        def __tick_2():
            if (++ticks) > 3000000:
                ticks = 0
                raise Error("This loop ran too long, so it was stopped")
        H.__tick = __tick_2
        def __reset_ticks():
            ticks = 0
        H.__resetTicks = __reset_ticks
        def __in_2(a, b):
            if Array.isArray(b) or typeof(b) == "string":
                return b.indexOf(a) >= 0
            if isinstance(b, Set) or isinstance(b, Map):
                return b.has(a)
            if b and typeof(b.includes) == "function" and (isinstance(b, H.Heap) or isinstance(b, H.Deque)):
                return b.includes(a)
            if b and typeof(b) == "object":
                return Object.prototype.hasOwnProperty.call(b, a)
            return False
        H.__in = __in_2
        def __iter_2(x):
            if Array.isArray(x):
                return x
            if typeof(x) == "string":
                return Array.from(x)
            if isinstance(x, Set):
                return Array.from(x)
            if isinstance(x, Map):
                return Array.from(x.keys())
            if x and typeof(x[Symbol.iterator]) == "function":
                return Array.from(x)
            if x and typeof(x) == "object":
                return Object.keys(x)
            if x is null or x == undefined:
                return []
            raise TypeError("Cannot loop over " + String(x))
        H.__iter = __iter_2
        def __cls_2(C):
            def apply_2(t, th, args):
                return new t(*args)
            return Proxy(C, {"apply": apply_2})
        H.__cls = __cls_2
        # ----- algebraic effects: perform Ask("Name?") pauses a function; a handle block answers and decides whether to resume it -----
        fxStack = []
        fxDecl = {}
        def __effect_2(name, params):
            fxDecl[name] = params
        H.__effect = __effect_2
        def __handle_2(thunk, handlers):
            frame = {"h": handlers, "active": True, "waiting": None}
            def fn_2():
                frame.active = False
                i = fxStack.indexOf(frame)
                if i >= 0:
                    fxStack.splice(i, 1)
            finish = fn_2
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
            return Promise(fn_resolve)
        H.__handle = __handle_2
        def __perform_2(name, args):
            decl = fxDecl[name]
            if decl and decl.length != args.length:
                return Promise.reject(TypeError("The effect " + name + " takes " + decl.length + " value(s) but got " + args.length))
            frame = None
            cfor var i = fxStack.length - 1; i >= 0; i -= 1:
                var f = fxStack[i]
                if f.active and Object.prototype.hasOwnProperty.call(f.h, name):
                    frame = f
                    break
            if not frame:
                return Promise.reject(Error("Nobody handles the effect " + name + ". Wrap the code in \"handle ...:\" with an \"on " + name + "(...)\" clause"))
            def fn_resumebody(resumeBody, failBody):
                prev = frame.waiting
                used = False
                restP = None
                def fn_3():
                    if used:
                        raise Error("resume can only be used once")
                    used = True
                    def fn_res(res, rej):
                        frame.waiting = {"res": res, "rej": rej}
                    restP = Promise(fn_res)
                arm = fn_3
                def fn_v(v):
                    arm()
                    if frame.active:
                        resumeBody(v)
                    return restP
                resume = fn_v
                def fn_err(err):
                    arm()
                    if frame.active:
                        failBody(err if isinstance(err, Error) else Error(String(err)))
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
            return Promise(fn_resumebody)
        H.__perform = __perform_2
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
        @function
        def Eta(ms, mode):
            if not isinstance(this, Eta):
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
        @function
        def __tick_3():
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
        Eta.prototype.__tick = __tick_3
        def until_2(when):
            t = (when if when > 1e12 else when * 1000) if typeof(when) == "number" else Date(when).getTime()
            return new Eta(Math.max(0, t - Date.now()))
        Eta.until = until_2
        def track_2(total):
            return new Eta(total, "track")
        Eta.track = track_2
        @function
        def report_2(done):
            if this.mode != "track":
                raise Error("report() is for Eta.track(total)")
            this.n = Math.max(0, Math.min(this.total, Number(done) or 0))
            this.samples.push([Date.now(), this.n])
            if this.samples.length > 10:
                this.samples.shift()
            __etaStart(this)
            if this.done:
                this.__tick()
            return this
        Eta.prototype.report = report_2
        @function
        def advance_2(by):
            return this.report(this.n + (1 if by == undefined else by))
        Eta.prototype.advance = advance_2
        @function
        def pause_2():
            if not this.paused:
                this.left = this.remaining
                this.paused = True
            return this
        Eta.prototype.pause = pause_2
        @function
        def resume_2():
            if this.paused:
                this.paused = False
                this.end = Date.now() + (this.left if this.mode == "count" else 0)
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.resume = resume_2
        @function
        def add_2(ms):
            if this.mode == "count":
                if this.paused:
                    this.left = Math.max(0, this.left + ms)
                else:
                    this.end += ms
                this.total += ms
                this.fired = False
                __etaStart(this)
            return this
        Eta.prototype.add = add_2
        @function
        def reset_2(ms):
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
        Eta.prototype.reset = reset_2
        @function
        def stop_2():
            this.fired = True
            return this
        Eta.prototype.stop = stop_2
        @function
        def on_tick_2(fn):
            if typeof(fn) == "function" and this.tickers.length < 10:
                this.tickers.push(fn)
            return this
        Eta.prototype.on_tick = on_tick_2
        @function
        def on_done_2(fn):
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
        Eta.prototype.on_done = on_done_2
        @function
        def get_2():
            if this.mode == "count":
                return this.left if this.paused else Math.max(0, this.end - Date.now())
            if this.n >= this.total:
                return 0
            r = this.rate
            return (this.total - this.n) / r * 1000 if r > 0 else None
        Object.defineProperty(Eta.prototype, "remaining", {"get": get_2})
        @function
        def get_3():
            # units per second, from the recent reports
            a = this.samples[0]
            b = this.samples[this.samples.length - 1]
            if not a or not b or b[0] <= a[0]:
                return 0
            return (b[1] - a[1]) / ((b[0] - a[0]) / 1000)
        Object.defineProperty(Eta.prototype, "rate", {"get": get_3})
        @function
        def get_4():
            return Math.max(0, this.total - this.remaining) if this.mode == "count" else Date.now() - this.t0
        Object.defineProperty(Eta.prototype, "elapsed", {"get": get_4})
        @function
        def get_5():
            if this.mode == "count":
                return Math.min(1, Math.max(0, 1 - this.remaining / this.total)) if this.total > 0 else 1
            return Math.min(1, this.n / this.total)
        Object.defineProperty(Eta.prototype, "pct", {"get": get_5})
        @function
        def get_6():
            return this.remaining <= 0 if this.mode == "count" else this.n >= this.total
        Object.defineProperty(Eta.prototype, "done", {"get": get_6})
        @function
        def get_7():
            return "done" if this.done else human(this.remaining)
        Object.defineProperty(Eta.prototype, "text", {"get": get_7})
        @function
        def get_8():
            r = this.remaining
            return None if r is null else Math.ceil(r / 1000)
        Object.defineProperty(Eta.prototype, "seconds", {"get": get_8})
        @function
        def value_of():
            r = this.remaining
            return NaN if r is null else r
        Eta.prototype.valueOf = value_of
        @function
        def to_string():
            return this.text
        Eta.prototype.toString = to_string
        @function
        def to_json():
            return {"text": this.text, "remaining": this.remaining, "seconds": this.seconds, "elapsed": this.elapsed, "pct": this.pct, "done": this.done, "paused": this.paused, "rate": this.rate}
        Eta.prototype.toJSON = to_json
        H.Eta = Eta
        H.human_time = human
        # ----- data types that JavaScript does not have: Heap, Deque and Gamma -----
        # Heap: always hands out the smallest item first (or the biggest, or the best by a key function)
        @function
        def Heap(key, max):
            if not isinstance(this, Heap):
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
        @function
        def push_2(x):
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
        Heap.prototype.push = push_2
        @function
        def push_all_2(xs):
            me = this
            def each_x(x):
                me.push(x)
            H.__iter(xs).forEach(each_x)
            return this
        Heap.prototype.push_all = push_all_2
        @function
        def pop_2():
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
        Heap.prototype.pop = pop_2
        @function
        def peek_2():
            return this.a[0] if this.a.length else None
        Heap.prototype.peek = peek_2
        @function
        def clear_2():
            this.a = []
            return this
        Heap.prototype.clear = clear_2
        @function
        def includes_2(x):
            return this.a.indexOf(x) >= 0
        Heap.prototype.includes = includes_2
        @function
        def to_list_2():
            c = new Heap(this.key, this.max)
            c.a = this.a.slice()
            var out = []
            while c.a.length:
                out.push(c.pop())
            return out
        Heap.prototype.to_list = to_list_2
        @function
        def to_json_2():
            return this.to_list()
        Heap.prototype.toJSON = to_json_2
        @function
        def fn_4():
            return this.to_list()[Symbol.iterator]()
        Heap.prototype[Symbol.iterator] = fn_4
        @function
        def get_9():
            return this.a.length
        Object.defineProperty(Heap.prototype, "size", {"get": get_9})
        @function
        def get_10():
            return this.a.length == 0
        Object.defineProperty(Heap.prototype, "empty", {"get": get_10})
        def from_2(xs, key, max):
            return new Heap(key, max).push_all(xs)
        Heap.from = from_2
        H.Heap = Heap
        def min_heap(key):
            return new Heap(key, False)
        H.MinHeap = min_heap
        def max_heap(key):
            return new Heap(key, True)
        H.MaxHeap = max_heap
        # Deque: a line you can add to and take from at BOTH ends, quickly
        @function
        def Deque(items, max_size):
            if not isinstance(this, Deque):
                return new Deque(items, max_size)
            this.buf = Array(8)
            this.head = 0
            this.n = 0
            this.cap = Math.floor(max_size) if typeof(max_size) == "number" and max_size > 0 else 0
            if items:
                var me = this
                def each_x_2(x):
                    me.push_back(x)
                H.__iter(items).forEach(each_x_2)
        @function
        def __grow_2():
            nb = Array(this.buf.length * 2)
            cfor var i = 0; i < this.n; i += 1:
                nb[i] = this.buf[(this.head + i) % this.buf.length]
            this.buf = nb
            this.head = 0
        Deque.prototype.__grow = __grow_2
        @function
        def push_back_2(x):
            if this.cap and this.n >= this.cap:
                this.pop_front()
            if this.n == this.buf.length:
                this.__grow()
            this.buf[(this.head + this.n) % this.buf.length] = x
            this.n += 1
            return this.n
        Deque.prototype.push_back = push_back_2
        @function
        def push_front_2(x):
            if this.cap and this.n >= this.cap:
                this.pop_back()
            if this.n == this.buf.length:
                this.__grow()
            this.head = (this.head - 1 + this.buf.length) % this.buf.length
            this.buf[this.head] = x
            this.n += 1
            return this.n
        Deque.prototype.push_front = push_front_2
        @function
        def pop_front_2():
            if not this.n:
                return None
            x = this.buf[this.head]
            this.buf[this.head] = undefined
            this.head = (this.head + 1) % this.buf.length
            this.n -= 1
            return x
        Deque.prototype.pop_front = pop_front_2
        @function
        def pop_back_2():
            if not this.n:
                return None
            i = (this.head + this.n - 1) % this.buf.length
            x = this.buf[i]
            this.buf[i] = undefined
            this.n -= 1
            return x
        Deque.prototype.pop_back = pop_back_2
        @function
        def peek_front_2():
            return this.buf[this.head] if this.n else None
        Deque.prototype.peek_front = peek_front_2
        @function
        def peek_back_2():
            return this.buf[(this.head + this.n - 1) % this.buf.length] if this.n else None
        Deque.prototype.peek_back = peek_back_2
        @function
        def get_11(i):
            if i < 0:
                i += this.n
            return this.buf[(this.head + i) % this.buf.length] if i >= 0 and i < this.n else None
        Deque.prototype.get = get_11
        @function
        def rotate_2(k):
            k = Math.trunc(k or 1)
            cfor var i = 0; i < Math.abs(k) % Math.max(1, this.n); i += 1:
                if k > 0:
                    this.push_front(this.pop_back())
                else:
                    this.push_back(this.pop_front())
            return this
        Deque.prototype.rotate = rotate_2
        @function
        def clear_3():
            this.buf = Array(8)
            this.head = 0
            this.n = 0
            return this
        Deque.prototype.clear = clear_3
        @function
        def includes_3(x):
            return this.to_list().indexOf(x) >= 0
        Deque.prototype.includes = includes_3
        @function
        def to_list_3():
            var out = []
            cfor var i = 0; i < this.n; i += 1:
                out.push(this.buf[(this.head + i) % this.buf.length])
            return out
        Deque.prototype.to_list = to_list_3
        @function
        def to_json_3():
            return this.to_list()
        Deque.prototype.toJSON = to_json_3
        @function
        def fn_5():
            return this.to_list()[Symbol.iterator]()
        Deque.prototype[Symbol.iterator] = fn_5
        Deque.prototype.append = Deque.prototype.push_back
        Deque.prototype.appendleft = Deque.prototype.push_front
        Deque.prototype.popleft = Deque.prototype.pop_front
        Deque.prototype.pop = Deque.prototype.pop_back
        Deque.prototype.peek = Deque.prototype.peek_front
        @function
        def get_12():
            return this.n
        Object.defineProperty(Deque.prototype, "size", {"get": get_12})
        @function
        def get_13():
            return this.n == 0
        Object.defineProperty(Deque.prototype, "empty", {"get": get_13})
        H.Deque = Deque
        # Gamma: a number that glides. It stays between a min and a max, moves smoothly to new targets, remembers where it has been,
        # tells you when it changes, and still works in maths (gamma + 1). Made for bars, counters and anything that should not jump.
        def linear_2(t):
            return t
        def in_2(t):
            return t * t * t
        def out_2(t):
            return 1 - Math.pow(1 - t, 3)
        def in_out(t):
            return 4 * t * t * t if t < .5 else 1 - Math.pow(-2 * t + 2, 3) / 2
        def bounce_2(t):
            c1 = 1.70158
            c3 = c1 + 1
            return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2)
        def spring_2(t):
            return t if t == 0 or t == 1 else Math.pow(2, -10 * t) * Math.sin((t * 10 - .75) * (2 * Math.PI) / 3) + 1
        EASES = {"linear": linear_2, "in": in_2, "out": out_2, "in-out": in_out, "bounce": bounce_2, "spring": spring_2}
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
        @function
        def Gamma(value, min, max):
            if not isinstance(this, Gamma):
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
        @function
        def __put_2(x):
            x = Math.min(this.max, Math.max(this.min, Number(x) or 0))
            if x != this.v:
                this.v = x
                this.hist.push(x)
                if this.hist.length > 50:
                    this.hist.shift()
        Gamma.prototype.__put = __put_2
        @function
        def __fire_2(done):
            me = this
            def each_f_3(f):
                try:
                    f(me.v, done)
                except Exception as e:
                    if H.__err:
                        H.__err(e)
            this.subs.slice().forEach(each_f_3)
        Gamma.prototype.__fire = __fire_2
        @function
        def set_2(x):
            this.anim = None
            this.tgt = None
            this.__put(x)
            this.__fire(True)
            if H.__gammaHook:
                H.__gammaHook()
            return this
        Gamma.prototype.set = set_2
        @function
        def add_3(d):
            return this.set(this.v + d)
        Gamma.prototype.add = add_3
        @function
        def to_2(target, ms, ease):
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
        Gamma.prototype.to = to_2
        @function
        def stop_3():
            this.anim = None
            this.tgt = None
            return this
        Gamma.prototype.stop = stop_3
        @function
        def on_2(fn):
            if typeof(fn) == "function" and this.subs.length < 20:
                this.subs.push(fn)
            return this
        Gamma.prototype.on = on_2
        @function
        def history_2(n):
            return this.hist.slice(-(n or 10))
        Gamma.prototype.history = history_2
        @function
        def value_of_2():
            return this.v
        Gamma.prototype.valueOf = value_of_2
        @function
        def to_string_2():
            return String(this.v)
        Gamma.prototype.toString = to_string_2
        @function
        def to_json_4():
            return this.v
        Gamma.prototype.toJSON = to_json_4
        @function
        def get_14():
            return this.v
        @function
        def set_3(x):
            this.set(x)
        Object.defineProperty(Gamma.prototype, "value", {"get": get_14, "set": set_3})
        @function
        def get_15():
            return this.v if this.tgt is null else this.tgt
        Object.defineProperty(Gamma.prototype, "target", {"get": get_15})
        @function
        def get_16():
            return not this.anim
        Object.defineProperty(Gamma.prototype, "done", {"get": get_16})
        @function
        def get_17():
            span = this.max - this.min
            return (this.v - this.min) / span if isFinite(span) and span > 0 else 0
        Object.defineProperty(Gamma.prototype, "pct", {"get": get_17})
        @function
        def get_18():
            return (this.anim.to - this.anim.from) / this.anim.ms * 1000 if this.anim else 0
        Object.defineProperty(Gamma.prototype, "velocity", {"get": get_18})
        H.Gamma = Gamma
        def len_2(x):
            if x == None:
                return 0
            if typeof(x.size) == "number" and not (isinstance(x, Set) or isinstance(x, Map)):
                return x.size
            if typeof(x) == "string" or Array.isArray(x):
                return x.length
            if isinstance(x, Set) or isinstance(x, Map):
                return x.size
            return Object.keys(x).length
        H.len = len_2
        def range_2(a, b, s):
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
        H.range = range_2
        def str_2(x):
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
        H.str = str_2
        def int_2(x):
            n = parseFloat(x) if typeof(x) == "string" else Number(x)
            return Math.trunc(n) if isFinite(n) else 0
        H.int = int_2
        def float_2(x):
            n = Number(x)
            return n if isFinite(n) else 0
        H.float = float_2
        H.abs = Math.abs
        def round_2(x, d):
            f = Math.pow(10, d or 0)
            return Math.round(x * f) / f
        H.round = round_2
        @function
        def min_2():
            a = arguments[0] if arguments.length == 1 and Array.isArray(arguments[0]) else Array.prototype.slice.call(arguments)
            return Math.min.apply(None, a)
        H.min = min_2
        @function
        def max_2():
            a = arguments[0] if arguments.length == 1 and Array.isArray(arguments[0]) else Array.prototype.slice.call(arguments)
            return Math.max.apply(None, a)
        H.max = max_2
        def sum_2(a):
            def reduce_x(x, y):
                return x + y
            return (a or []).reduce(reduce_x, 0)
        H.sum = sum_2
        def keys_2(o):
            return Object.keys(o or {})
        H.keys = keys_2
        def values_2(o):
            return Object.values(o or {})
        H.values = values_2
        def items_2(o):
            return Object.entries(o or {})
        H.items = items_2
        def sorted_2(a, key):
            c = Array.from(a or [])
            def compare_x(x, y):
                p = key(x)
                q = key(y)
                return -1 if p < q else (1 if p > q else 0)
            def compare_x_2(x, y):
                return -1 if x < y else (1 if x > y else 0)
            return c.sort(compare_x) if key else c.sort(compare_x_2)
        H.sorted = sorted_2
        def reversed_2(a):
            return Array.from(a or []).reverse()
        H.reversed = reversed_2
        def enumerate_2(a):
            def map_x(x, i):
                return [i, x]
            return H.__iter(a).map(map_x)
        H.enumerate = enumerate_2
        @function
        def print_2():
            def call_fn_x(x):
                return x if typeof(x) == "string" else H.str(x)
            s = Array.prototype.map.call(arguments, call_fn_x).join(" ")
            if out:
                out("log", s)
        H.print = print_2
        H.log = H.print
        def now_2():
            return Date().toISOString().slice(0, 19).replace("T", " ")
        H.now = now_2
        def today_2():
            return Date().toISOString().slice(0, 10)
        H.today = today_2
        def timestamp_2():
            return Math.floor(Date.now() / 1000)
        H.timestamp = timestamp_2
        H.random = Math.random
        def randint_2(a, b):
            a = Math.ceil(a)
            b = Math.floor(b)
            return a + Math.floor(Math.random() * (b - a + 1))
        H.randint = randint_2
        def choice_2(l):
            return l[Math.floor(Math.random() * l.length)]
        H.choice = choice_2
        def shuffle_2(l):
            c = l.slice()
            cfor var i = c.length - 1; i > 0; i -= 1:
                var j = Math.floor(Math.random() * (i + 1))
                var t = c[i]
                c[i] = c[j]
                c[j] = t
            return c
        H.shuffle = shuffle_2
        def sleep_2(ms):
            def fn_r(r):
                setTimeout(r, Math.min(Math.max(0, Number(ms) or 0), 60000))
            return Promise(fn_r)
        H.sleep = sleep_2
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
