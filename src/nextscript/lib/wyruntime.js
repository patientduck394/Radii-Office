/* The small toolbox every Wython program can use (len, range, str, ...). It runs inside the sealed runner frame, and in the tests. Uncopyright. */
(function (root) {
  'use strict';
  function make(S, out) {
    var H = {}; var ticks = 0;
    H.__g = function (names) { names.forEach(function (n) { if (!Object.prototype.hasOwnProperty.call(S, n) && !(n in H)) S[n] = undefined; }); };
    H.__tick = function () { if (++ticks > 3000000) { ticks = 0; throw new Error('This loop ran too long, so it was stopped'); } };
    H.__resetTicks = function () { ticks = 0; };
    H.__in = function (a, b) {
      if (Array.isArray(b) || typeof b === 'string') return b.indexOf(a) >= 0;
      if (b instanceof Set || b instanceof Map) return b.has(a);
      if (b && typeof b.includes === 'function' && (b instanceof H.Heap || b instanceof H.Deque)) return b.includes(a);
      if (b && typeof b === 'object') return Object.prototype.hasOwnProperty.call(b, a);
      return false;
    };
    H.__iter = function (x) {
      if (Array.isArray(x)) return x; if (typeof x === 'string') return Array.from(x); if (x instanceof Set) return Array.from(x); if (x instanceof Map) return Array.from(x.keys());
      if (x && typeof x[Symbol.iterator] === 'function') return Array.from(x);
      if (x && typeof x === 'object') return Object.keys(x); if (x === null || x === undefined) return [];
      throw new TypeError('Cannot loop over ' + String(x));
    };
    H.__cls = function (C) { return new Proxy(C, { apply: function (t, th, args) { return new t(...args); } }); };


    // ----- algebraic effects: perform Ask("Name?") pauses a function; a handle block answers and decides whether to resume it -----
    var fxStack = [], fxDecl = {};
    H.__effect = function (name, params) { fxDecl[name] = params; };
    H.__handle = function (thunk, handlers) {
      var frame = { h: handlers, active: true, waiting: null };
      var finish = function () { frame.active = false; var i = fxStack.indexOf(frame); if (i >= 0) fxStack.splice(i, 1); };
      frame.finish = finish;
      return new Promise(function (resolve, reject) {
        frame.waiting = { res: resolve, rej: reject }; fxStack.push(frame);
        var body; try { body = Promise.resolve(thunk()); } catch (e) { finish(); reject(e); return; }
        body.then(function (v) {
          if (!frame.active) return;
          var rf = Object.prototype.hasOwnProperty.call(handlers, '__return') ? handlers.__return : null;
          return Promise.resolve(rf ? rf(v) : v).then(function (out) { if (!frame.active) return; finish(); frame.waiting.res(out); });
        }).catch(function (e) { if (!frame.active) return; finish(); frame.waiting.rej(e); });
      });
    };
    H.__perform = function (name, args) {
      var decl = fxDecl[name];
      if (decl && decl.length !== args.length) return Promise.reject(new TypeError('The effect ' + name + ' takes ' + decl.length + ' value(s) but got ' + args.length));
      var frame = null;
      for (var i = fxStack.length - 1; i >= 0; i--) { var f = fxStack[i]; if (f.active && Object.prototype.hasOwnProperty.call(f.h, name)) { frame = f; break; } }
      if (!frame) return Promise.reject(new Error('Nobody handles the effect ' + name + '. Wrap the code in "handle ...:" with an "on ' + name + '(...)" clause'));
      return new Promise(function (resumeBody, failBody) {
        var prev = frame.waiting, used = false, restP = null;
        var arm = function () { if (used) throw new Error('resume can only be used once'); used = true; restP = new Promise(function (res, rej) { frame.waiting = { res: res, rej: rej }; }); };
        var resume = function (v) { arm(); if (frame.active) resumeBody(v); return restP; };
        resume.fail = resume['throw'] = function (err) { arm(); if (frame.active) failBody(err instanceof Error ? err : new Error(String(err))); return restP; };
        Promise.resolve().then(function () { return frame.h[name].apply(null, args.concat([resume])); }).then(function (R) {
          if (used) { if (R === undefined) return restP.then(prev.res, prev.rej); prev.res(R); return; }
          if (!frame.active) return;
          frame.finish(); prev.res(R);   // the handler did not resume: the paused code is thrown away and R is the answer
        }, function (e) { frame.finish(); prev.rej(e); });
      });
    };

    // ----- Eta: time left. A countdown (Eta(5000)) or an estimate from progress (Eta.track(100) then report(40)) -----
    var etas = [], eTimer = 0;
    function human(ms) {
      if (ms === null || ms === undefined || !isFinite(ms)) return 'estimating...';
      var s = Math.ceil(ms / 1000); if (s <= 0) return 'done';
      var d = Math.floor(s / 86400), h2 = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60), sec = s % 60, pad = function (n) { return n < 10 ? '0' + n : '' + n; };
      if (d) return d + 'd ' + pad(h2) + 'h'; if (h2) return h2 + 'h ' + pad(m) + 'm'; if (m) return m + 'm ' + pad(sec) + 's'; return sec + 's';
    }
    function Eta(ms, mode) {
      if (!(this instanceof Eta)) return new Eta(ms, mode);
      var now = Date.now(); this.mode = mode === 'track' ? 'track' : 'count'; this.t0 = now; this.paused = false; this.total = Math.max(0, Number(ms) || 0);
      this.end = now + this.total; this.left = this.total; this.n = 0; this.samples = [[now, 0]]; this.fired = false; this.tickers = []; this.dones = [];
      if (this.mode === 'track') this.total = Math.max(1, this.total);
      __etaStart(this);
    }
    function __etaStart(e) { if (etas.indexOf(e) < 0 && etas.length < 50) etas.push(e); if (!eTimer) eTimer = setInterval(eTick, 250); }
    function eTick() {
      var live = [];
      etas.forEach(function (e) {
        if (e.fired && !e.paused) return;
        if (!e.paused) e.__tick();
        if (!e.fired) live.push(e);
      });
      etas = live.concat(etas.filter(function (e) { return e.paused && live.indexOf(e) < 0; }));
      if (!etas.length) { clearInterval(eTimer); eTimer = 0; }
      if (H.__gammaHook) H.__gammaHook();
    }
    Eta.prototype.__tick = function () {
      var me = this; this.tickers.slice().forEach(function (f) { try { f(me); } catch (x) { if (H.__err) H.__err(x); } });
      if (this.done && !this.fired) { this.fired = true; this.dones.slice().forEach(function (f) { try { f(me); } catch (x) { if (H.__err) H.__err(x); } }); }
    };
    Eta.until = function (when) { var t = typeof when === 'number' ? (when > 1e12 ? when : when * 1000) : new Date(when).getTime(); return new Eta(Math.max(0, t - Date.now())); };
    Eta.track = function (total) { return new Eta(total, 'track'); };
    Eta.prototype.report = function (done) {
      if (this.mode !== 'track') throw new Error('report() is for Eta.track(total)');
      this.n = Math.max(0, Math.min(this.total, Number(done) || 0)); this.samples.push([Date.now(), this.n]); if (this.samples.length > 10) this.samples.shift();
      __etaStart(this); if (this.done) this.__tick(); return this;
    };
    Eta.prototype.advance = function (by) { return this.report(this.n + (by === undefined ? 1 : by)); };
    Eta.prototype.pause = function () { if (!this.paused) { this.left = this.remaining; this.paused = true; } return this; };
    Eta.prototype.resume = function () { if (this.paused) { this.paused = false; this.end = Date.now() + (this.mode === 'count' ? this.left : 0); this.fired = false; __etaStart(this); } return this; };
    Eta.prototype.add = function (ms) { if (this.mode === 'count') { if (this.paused) this.left = Math.max(0, this.left + ms); else this.end += ms; this.total += ms; this.fired = false; __etaStart(this); } return this; };
    Eta.prototype.reset = function (ms) { var now = Date.now(); this.t0 = now; this.fired = false; this.paused = false; if (this.mode === 'count') { this.total = ms === undefined ? this.total : Math.max(0, Number(ms) || 0); this.end = now + this.total; } else { this.n = 0; this.samples = [[now, 0]]; } __etaStart(this); return this; };
    Eta.prototype.stop = function () { this.fired = true; return this; };
    Eta.prototype.on_tick = function (fn) { if (typeof fn === 'function' && this.tickers.length < 10) this.tickers.push(fn); return this; };
    Eta.prototype.on_done = function (fn) { if (typeof fn !== 'function') return this; if (this.fired) { try { fn(this); } catch (x) { if (H.__err) H.__err(x); } } else if (this.dones.length < 10) this.dones.push(fn); return this; };
    Object.defineProperty(Eta.prototype, 'remaining', { get: function () {
      if (this.mode === 'count') return this.paused ? this.left : Math.max(0, this.end - Date.now());
      if (this.n >= this.total) return 0; var r = this.rate; return r > 0 ? (this.total - this.n) / r * 1000 : null;
    } });
    Object.defineProperty(Eta.prototype, 'rate', { get: function () {   // units per second, from the recent reports
      var a = this.samples[0], b = this.samples[this.samples.length - 1]; if (!a || !b || b[0] <= a[0]) return 0; return (b[1] - a[1]) / ((b[0] - a[0]) / 1000);
    } });
    Object.defineProperty(Eta.prototype, 'elapsed', { get: function () { return this.mode === 'count' ? Math.max(0, this.total - this.remaining) : Date.now() - this.t0; } });
    Object.defineProperty(Eta.prototype, 'pct', { get: function () { if (this.mode === 'count') return this.total > 0 ? Math.min(1, Math.max(0, 1 - this.remaining / this.total)) : 1; return Math.min(1, this.n / this.total); } });
    Object.defineProperty(Eta.prototype, 'done', { get: function () { return this.mode === 'count' ? this.remaining <= 0 : this.n >= this.total; } });
    Object.defineProperty(Eta.prototype, 'text', { get: function () { return this.done ? 'done' : human(this.remaining); } });
    Object.defineProperty(Eta.prototype, 'seconds', { get: function () { var r = this.remaining; return r === null ? null : Math.ceil(r / 1000); } });
    Eta.prototype.valueOf = function () { var r = this.remaining; return r === null ? NaN : r; };
    Eta.prototype.toString = function () { return this.text; };
    Eta.prototype.toJSON = function () { return { text: this.text, remaining: this.remaining, seconds: this.seconds, elapsed: this.elapsed, pct: this.pct, done: this.done, paused: this.paused, rate: this.rate }; };
    H.Eta = Eta; H.human_time = human;

    // ----- data types that JavaScript does not have: Heap, Deque and Gamma -----
    // Heap: always hands out the smallest item first (or the biggest, or the best by a key function)
    function Heap(key, max) {
      if (!(this instanceof Heap)) return new Heap(key, max);
      this.a = []; this.key = typeof key === 'function' ? key : null; this.max = !!max;
    }
    var hk = function (h, x) { return h.key ? h.key(x) : x; };
    var hless = function (h, x, y) { var p = hk(h, x), q = hk(h, y); return h.max ? p > q : p < q; };
    Heap.prototype.push = function (x) {
      var a = this.a, i = a.length; a.push(x);
      while (i > 0) { var p = (i - 1) >> 1; if (!hless(this, a[i], a[p])) break; var t = a[i]; a[i] = a[p]; a[p] = t; i = p; }
      return this.a.length;
    };
    Heap.prototype.push_all = function (xs) { var me = this; H.__iter(xs).forEach(function (x) { me.push(x); }); return this; };
    Heap.prototype.pop = function () {
      var a = this.a; if (!a.length) return null; var top = a[0], last = a.pop();
      if (a.length) { a[0] = last; var i = 0, n = a.length; for (;;) { var l = 2 * i + 1, r = l + 1, m = i; if (l < n && hless(this, a[l], a[m])) m = l; if (r < n && hless(this, a[r], a[m])) m = r; if (m === i) break; var t = a[i]; a[i] = a[m]; a[m] = t; i = m; } }
      return top;
    };
    Heap.prototype.peek = function () { return this.a.length ? this.a[0] : null; };
    Heap.prototype.clear = function () { this.a = []; return this; };
    Heap.prototype.includes = function (x) { return this.a.indexOf(x) >= 0; };
    Heap.prototype.to_list = function () { var c = new Heap(this.key, this.max); c.a = this.a.slice(); var out = []; while (c.a.length) out.push(c.pop()); return out; };
    Heap.prototype.toJSON = function () { return this.to_list(); };
    Heap.prototype[Symbol.iterator] = function () { return this.to_list()[Symbol.iterator](); };
    Object.defineProperty(Heap.prototype, 'size', { get: function () { return this.a.length; } });
    Object.defineProperty(Heap.prototype, 'empty', { get: function () { return this.a.length === 0; } });
    Heap.from = function (xs, key, max) { return new Heap(key, max).push_all(xs); };
    H.Heap = Heap; H.MinHeap = function (key) { return new Heap(key, false); }; H.MaxHeap = function (key) { return new Heap(key, true); };

    // Deque: a line you can add to and take from at BOTH ends, quickly
    function Deque(items, max_size) {
      if (!(this instanceof Deque)) return new Deque(items, max_size);
      this.buf = new Array(8); this.head = 0; this.n = 0; this.cap = typeof max_size === 'number' && max_size > 0 ? Math.floor(max_size) : 0;
      if (items) { var me = this; H.__iter(items).forEach(function (x) { me.push_back(x); }); }
    }
    Deque.prototype.__grow = function () { var nb = new Array(this.buf.length * 2); for (var i = 0; i < this.n; i++) nb[i] = this.buf[(this.head + i) % this.buf.length]; this.buf = nb; this.head = 0; };
    Deque.prototype.push_back = function (x) {
      if (this.cap && this.n >= this.cap) this.pop_front();
      if (this.n === this.buf.length) this.__grow(); this.buf[(this.head + this.n) % this.buf.length] = x; this.n++; return this.n;
    };
    Deque.prototype.push_front = function (x) {
      if (this.cap && this.n >= this.cap) this.pop_back();
      if (this.n === this.buf.length) this.__grow(); this.head = (this.head - 1 + this.buf.length) % this.buf.length; this.buf[this.head] = x; this.n++; return this.n;
    };
    Deque.prototype.pop_front = function () { if (!this.n) return null; var x = this.buf[this.head]; this.buf[this.head] = undefined; this.head = (this.head + 1) % this.buf.length; this.n--; return x; };
    Deque.prototype.pop_back = function () { if (!this.n) return null; var i = (this.head + this.n - 1) % this.buf.length, x = this.buf[i]; this.buf[i] = undefined; this.n--; return x; };
    Deque.prototype.peek_front = function () { return this.n ? this.buf[this.head] : null; };
    Deque.prototype.peek_back = function () { return this.n ? this.buf[(this.head + this.n - 1) % this.buf.length] : null; };
    Deque.prototype.get = function (i) { if (i < 0) i += this.n; return i >= 0 && i < this.n ? this.buf[(this.head + i) % this.buf.length] : null; };
    Deque.prototype.rotate = function (k) { k = Math.trunc(k || 1); for (var i = 0; i < Math.abs(k) % Math.max(1, this.n); i++) { if (k > 0) this.push_front(this.pop_back()); else this.push_back(this.pop_front()); } return this; };
    Deque.prototype.clear = function () { this.buf = new Array(8); this.head = 0; this.n = 0; return this; };
    Deque.prototype.includes = function (x) { return this.to_list().indexOf(x) >= 0; };
    Deque.prototype.to_list = function () { var out = []; for (var i = 0; i < this.n; i++) out.push(this.buf[(this.head + i) % this.buf.length]); return out; };
    Deque.prototype.toJSON = function () { return this.to_list(); };
    Deque.prototype[Symbol.iterator] = function () { return this.to_list()[Symbol.iterator](); };
    Deque.prototype.append = Deque.prototype.push_back; Deque.prototype.appendleft = Deque.prototype.push_front; Deque.prototype.popleft = Deque.prototype.pop_front;
    Deque.prototype.pop = Deque.prototype.pop_back; Deque.prototype.peek = Deque.prototype.peek_front;
    Object.defineProperty(Deque.prototype, 'size', { get: function () { return this.n; } });
    Object.defineProperty(Deque.prototype, 'empty', { get: function () { return this.n === 0; } });
    H.Deque = Deque;

    // Gamma: a number that glides. It stays between a min and a max, moves smoothly to new targets, remembers where it has been,
    // tells you when it changes, and still works in maths (gamma + 1). Made for bars, counters and anything that should not jump.
    var EASES = { linear: function (t) { return t; }, 'in': function (t) { return t * t * t; }, out: function (t) { return 1 - Math.pow(1 - t, 3); }, 'in-out': function (t) { return t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; }, bounce: function (t) { var c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2); }, spring: function (t) { return t === 0 || t === 1 ? t : Math.pow(2, -10 * t) * Math.sin((t * 10 - .75) * (2 * Math.PI) / 3) + 1; } };
    var gammas = [], gTimer = 0;
    function gTick() {
      var now = Date.now(), live = [];
      gammas.forEach(function (g) {
        if (!g.anim) return;
        var a = g.anim, t = Math.min(1, (now - a.t0) / a.ms), nv = a.from + (a.to - a.from) * a.ease(t);
        g.__put(nv); if (t >= 1) { g.__put(a.to); g.anim = null; g.__fire(true); } else { g.__fire(false); live.push(g); }
      });
      gammas = live; gTimer = gammas.length ? setTimeout(gTick, 16) : 0;
      if (H.__gammaHook) H.__gammaHook();
    }
    function Gamma(value, min, max) {
      if (!(this instanceof Gamma)) return new Gamma(value, min, max);
      this.min = typeof min === 'number' ? min : -Infinity; this.max = typeof max === 'number' ? max : Infinity;
      this.v = 0; this.anim = null; this.hist = []; this.subs = []; this.tgt = null; this.__gamma = true;
      this.__put(typeof value === 'number' ? value : 0); this.hist = [this.v];
    }
    Gamma.prototype.__put = function (x) { x = Math.min(this.max, Math.max(this.min, Number(x) || 0)); if (x !== this.v) { this.v = x; this.hist.push(x); if (this.hist.length > 50) this.hist.shift(); } };
    Gamma.prototype.__fire = function (done) { var me = this; this.subs.slice().forEach(function (f) { try { f(me.v, done); } catch (e) { if (H.__err) H.__err(e); } }); };
    Gamma.prototype.set = function (x) { this.anim = null; this.tgt = null; this.__put(x); this.__fire(true); if (H.__gammaHook) H.__gammaHook(); return this; };
    Gamma.prototype.add = function (d) { return this.set(this.v + d); };
    Gamma.prototype.to = function (target, ms, ease) {
      target = Math.min(this.max, Math.max(this.min, Number(target) || 0)); ms = Math.min(60000, Math.max(0, Number(ms) === Number(ms) ? Number(ms) : 400));
      if (!ms) return this.set(target);
      this.tgt = target; this.anim = { from: this.v, to: target, t0: Date.now(), ms: ms, ease: EASES[ease] || EASES.out };
      if (gammas.indexOf(this) < 0) gammas.push(this); if (!gTimer) gTimer = setTimeout(gTick, 16); return this;
    };
    Gamma.prototype.stop = function () { this.anim = null; this.tgt = null; return this; };
    Gamma.prototype.on = function (fn) { if (typeof fn === 'function' && this.subs.length < 20) this.subs.push(fn); return this; };
    Gamma.prototype.history = function (n) { return this.hist.slice(-(n || 10)); };
    Gamma.prototype.valueOf = function () { return this.v; };
    Gamma.prototype.toString = function () { return String(this.v); };
    Gamma.prototype.toJSON = function () { return this.v; };
    Object.defineProperty(Gamma.prototype, 'value', { get: function () { return this.v; }, set: function (x) { this.set(x); } });
    Object.defineProperty(Gamma.prototype, 'target', { get: function () { return this.tgt === null ? this.v : this.tgt; } });
    Object.defineProperty(Gamma.prototype, 'done', { get: function () { return !this.anim; } });
    Object.defineProperty(Gamma.prototype, 'pct', { get: function () { var span = this.max - this.min; return isFinite(span) && span > 0 ? (this.v - this.min) / span : 0; } });
    Object.defineProperty(Gamma.prototype, 'velocity', { get: function () { return this.anim ? (this.anim.to - this.anim.from) / this.anim.ms * 1000 : 0; } });
    H.Gamma = Gamma;
    H.len = function (x) { if (x == null) return 0; if (typeof x.size === 'number' && !(x instanceof Set || x instanceof Map)) return x.size; if (typeof x === 'string' || Array.isArray(x)) return x.length; if (x instanceof Set || x instanceof Map) return x.size; return Object.keys(x).length; };
    H.range = function (a, b, s) { if (b === undefined) { b = a; a = 0; } s = s || 1; var r = []; if (s > 0) for (var i = a; i < b && r.length < 1e6; i += s) r.push(i); else for (i = a; i > b && r.length < 1e6; i += s) r.push(i); return r; };
    H.str = function (x) { if (x === null || x === undefined) return 'None'; if (x === true) return 'True'; if (x === false) return 'False'; if (typeof x === 'object') { try { return JSON.stringify(x); } catch (e) { return String(x); } } return String(x); };
    H.int = function (x) { var n = typeof x === 'string' ? parseFloat(x) : Number(x); return isFinite(n) ? Math.trunc(n) : 0; };
    H.float = function (x) { var n = Number(x); return isFinite(n) ? n : 0; };
    H.abs = Math.abs;
    H.round = function (x, d) { var f = Math.pow(10, d || 0); return Math.round(x * f) / f; };
    H.min = function () { var a = arguments.length === 1 && Array.isArray(arguments[0]) ? arguments[0] : Array.prototype.slice.call(arguments); return Math.min.apply(null, a); };
    H.max = function () { var a = arguments.length === 1 && Array.isArray(arguments[0]) ? arguments[0] : Array.prototype.slice.call(arguments); return Math.max.apply(null, a); };
    H.sum = function (a) { return (a || []).reduce(function (x, y) { return x + y; }, 0); };
    H.keys = function (o) { return Object.keys(o || {}); }; H.values = function (o) { return Object.values(o || {}); }; H.items = function (o) { return Object.entries(o || {}); };
    H.sorted = function (a, key) { var c = Array.from(a || []); return key ? c.sort(function (x, y) { var p = key(x), q = key(y); return p < q ? -1 : p > q ? 1 : 0; }) : c.sort(function (x, y) { return x < y ? -1 : x > y ? 1 : 0; }); };
    H.reversed = function (a) { return Array.from(a || []).reverse(); };
    H.enumerate = function (a) { return H.__iter(a).map(function (x, i) { return [i, x]; }); };
    H.print = function () { var s = Array.prototype.map.call(arguments, function (x) { return typeof x === 'string' ? x : H.str(x); }).join(' '); if (out) out('log', s); };
    H.log = H.print;
    H.now = function () { return new Date().toISOString().slice(0, 19).replace('T', ' '); };
    H.today = function () { return new Date().toISOString().slice(0, 10); };
    H.timestamp = function () { return Math.floor(Date.now() / 1000); };
    H.random = Math.random;
    H.randint = function (a, b) { a = Math.ceil(a); b = Math.floor(b); return a + Math.floor(Math.random() * (b - a + 1)); };
    H.choice = function (l) { return l[Math.floor(Math.random() * l.length)]; };
    H.shuffle = function (l) { var c = l.slice(); for (var i = c.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)); var t = c[i]; c[i] = c[j]; c[j] = t; } return c; };
    H.sleep = function (ms) { return new Promise(function (r) { setTimeout(r, Math.min(Math.max(0, Number(ms) || 0), 60000)); }); };
    H.Math = Math; H.JSON = JSON; H.Date = Date; H.Object = Object; H.Array = Array; H.String = String; H.Number = Number; H.Set = Set; H.Map = Map; H.Promise = Promise; H.RegExp = RegExp; H.Error = Error; H.parseInt = parseInt; H.parseFloat = parseFloat; H.isNaN = isNaN; H.console = { log: H.print };
    return H;
  }
  root.WYRT = { make: make };
})(typeof window !== 'undefined' ? window : globalThis);
