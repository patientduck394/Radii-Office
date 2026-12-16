/* Tidepool runtime: runs block programs on a stage with sprites, clones, a pen, sounds and speech bubbles.
   Written from scratch for Radii Office (Uncopyright). A project is plain JSON (see blocks.js for what a block looks like):
   { name, targets: [stage, sprite...], vars, lists, procs, monitors, settings }.
   Anything whose name starts with "_" on a target is live state that is never saved. */
(function (global) {
    'use strict';
    const W = 480, H = 360, RES = 2;
    const STOP = { stop: true };
    const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
    const NUMLIKE = /^\s*[-+]?(\d+\.?\d*|\.\d+)(e[-+]?\d+)?\s*$/i;
    const num = (v) => { if (typeof v === 'number') return v !== v ? 0 : v; if (typeof v === 'boolean') return v ? 1 : 0; if (v == null) return 0; const s = String(v); if (!s.trim()) return 0; const n = Number(s); return n !== n ? 0 : n; };
    const str = (v) => (typeof v === 'string' ? v : v == null ? '' : typeof v === 'number' ? (Number.isInteger(v) ? String(v) : String(Math.round(v * 1e9) / 1e9)) : String(v));
    const bool = (v) => { if (typeof v === 'boolean') return v; if (typeof v === 'string') return !(v === '' || v === '0' || v.toLowerCase() === 'false'); return !!v; };
    const isNumLike = (v) => typeof v === 'number' || typeof v === 'boolean' ? typeof v === 'number' : typeof v === 'string' && NUMLIKE.test(v);
    function cmp(a, b) {
        if (isNumLike(a) && isNumLike(b) || (typeof a === 'number' && typeof b === 'number')) { const x = num(a), y = num(b); return x === y ? 0 : x < y ? -1 : 1; }
        const x = str(a).toLowerCase(), y = str(b).toLowerCase();
        return x === y ? 0 : x < y ? -1 : 1;
    }
    const wrapDir = (d) => { d = d % 360; if (d > 180) d -= 360; if (d <= -180) d += 360; return d; };
    const hsv = (h, s, v, a) => {
        h = ((h % 100) + 100) % 100 / 100 * 6; s = clamp(s, 0, 100) / 100; v = clamp(v, 0, 100) / 100;
        const i = Math.floor(h), f = h - i, p = v * (1 - s), q = v * (1 - s * f), t = v * (1 - s * (1 - f));
        const c = [[v, t, p], [q, v, p], [p, v, t], [p, q, v], [t, p, v], [v, p, q]][i % 6];
        return 'rgba(' + Math.round(c[0] * 255) + ',' + Math.round(c[1] * 255) + ',' + Math.round(c[2] * 255) + ',' + (1 - clamp(a || 0, 0, 100) / 100) + ')';
    };
    const hexToHsv = (hex) => {
        const m = /^#?([0-9a-f]{6})$/i.exec(String(hex)); if (!m) return [0, 100, 100];
        const n = parseInt(m[1], 16), r = (n >> 16) / 255, g = ((n >> 8) & 255) / 255, b = (n & 255) / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
        let h = 0; if (d) { if (mx === r) h = ((g - b) / d) % 6; else if (mx === g) h = (b - r) / d + 2; else h = (r - g) / d + 4; h = (h * 60 + 360) % 360; }
        return [h / 360 * 100, mx ? d / mx * 100 : 0, mx * 100];
    };
    const mk = (w, h) => { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; };

    class Runtime {
        constructor(canvas, opts) {
            opts = opts || {};
            this.cv = canvas; canvas.width = W * RES; canvas.height = H * RES;
            this.ctx = canvas.getContext('2d');
            this.penCv = mk(W * RES, H * RES); this.pen = this.penCv.getContext('2d'); this.pen.scale(RES, RES);
            this.scratch = mk(W, H).getContext('2d', { willReadFrequently: true });
            this.scratch2 = mk(W, H).getContext('2d', { willReadFrequently: true });
            this.proj = null; this.targets = []; this.threads = []; this.keys = {}; this.keyEdge = []; this.mouse = { x: 0, y: 0, down: false, inside: false };
            this.timerStart = Date.now(); this.answer = ''; this.opts = opts; this.running = false; this.turbo = false; this.fps = 30;
            this.images = {}; this.audio = null; this.volume = 100; this.tempo = 60; this.voices = new Set(); this.cloneCount = 0; this.maxClones = 300;
            this.onChange = opts.onChange || function () { }; this.onAsk = opts.onAsk || null; this.onError = opts.onError || function (e) { console.error(e); };
            this.onMonitors = opts.onMonitors || null; this.glow = opts.glow || function () { }; this.hatState = {};
            this._tid = 0; this._frame = 0; this._raf = 0; this._last = 0; this.broadcasts = {}; this.sayLog = opts.say || null;
            this.dragging = null;
            this._bindInput();
        }

        /* ---------- project ---------- */
        async load(proj) {
            this.stopAll(); this.proj = proj;
            proj.vars = proj.vars || {}; proj.lists = proj.lists || {}; proj.procs = proj.procs || {}; proj.monitors = proj.monitors || {}; proj.settings = proj.settings || {};
            this.targets = proj.targets;
            for (const t of this.targets) this._initTarget(t);
            this.turbo = !!proj.settings.turbo; this.fps = proj.settings.fps || 30;
            this.clearPen();
            await Promise.all(this.targets.map((t) => this.preload(t)));
            this.render();
        }
        _initTarget(t) {
            t.costumes = t.costumes || []; t.sounds = t.sounds || []; t.scripts = t.scripts || []; t.vars = t.vars || {}; t.lists = t.lists || {};
            if (t.cur == null) t.cur = 0;
            if (!t.isStage) { if (t.x == null) t.x = 0; if (t.y == null) t.y = 0; if (t.dir == null) t.dir = 90; if (t.size == null) t.size = 100; if (t.visible == null) t.visible = true; if (!t.rot) t.rot = 'all'; if (t.layer == null) t.layer = this.targets.length; }
            t.volume = t.volume == null ? 100 : t.volume;
            this._reset(t);
        }
        _reset(t) { t._say = null; t._fx = t._fx || {}; t._pen = t._pen || { down: false, h: 66.66, s: 100, v: 100, a: 0, size: 1 }; }
        async preload(t) {
            const jobs = [];
            for (const c of t.costumes) jobs.push(this.costumeImage(c));
            for (const s of t.sounds) jobs.push(this.soundBuffer(s));
            await Promise.all(jobs.map((p) => p.catch(() => null)));
        }
        costumeImage(c) {
            if (c._img && c._img.complete) return Promise.resolve(c._img);
            if (c._p) return c._p;
            c._p = new Promise((res, rej) => {
                const im = new Image();
                im.onload = () => { c._img = im; if (!c.w) { c.w = (im.naturalWidth || 64) / (c.res || 1); c.h = (im.naturalHeight || 64) / (c.res || 1); } if (c.cx == null) { c.cx = c.w / 2; c.cy = c.h / 2; } res(im); };
                im.onerror = () => { c._p = null; rej(new Error('costume')); };
                im.src = c.src;
            });
            return c._p;
        }
        soundBuffer(s) {
            if (s._buf) return Promise.resolve(s._buf);
            if (s._p) return s._p;
            const ac = this.ac();
            if (!ac) return Promise.reject(new Error('no audio'));
            s._p = fetch(s.src).then((r) => r.arrayBuffer()).then((ab) => new Promise((res, rej) => ac.decodeAudioData(ab, res, rej))).then((b) => { s._buf = b; return b; });
            return s._p;
        }
        ac() { if (!this.audio) { try { this.audio = new (global.AudioContext || global.webkitAudioContext)(); this.master = this.audio.createGain(); this.master.connect(this.audio.destination); } catch (e) { return null; } } if (this.audio.state === 'suspended') this.audio.resume().catch(() => { }); return this.audio; }
        stage() { return this.targets[0]; }
        byName(n) { n = String(n); return this.targets.find((t) => !t.isStage && !t._clone && t.name === n) || null; }
        costume(t) { return t.costumes[((Math.floor(t.cur) % t.costumes.length) + t.costumes.length) % t.costumes.length] || null; }
        save() { return JSON.stringify(this.proj, (k, v) => (k[0] === '_' ? undefined : v)); }

        /* ---------- threads ---------- */
        start() { if (this.running) return; this.running = true; this._last = performance.now(); const loop = (now) => { if (!this.running) return; this._raf = requestAnimationFrame(loop); const iv = 1000 / (this.turbo ? 60 : this.fps); if (now - this._last < iv - 2) return; this._last = now; try { this.tick(); } catch (e) { this.onError(e); } }; this._raf = requestAnimationFrame(loop); }
        halt() { this.running = false; cancelAnimationFrame(this._raf); }
        spawn(t, block, hat) {
            if (hat) { const old = this.threads.find((x) => !x.dead && x.hat === hat && x.t === t); if (old) { old.gen = this._gen(old, block); old.restarted = true; return old; } }
            const th = { id: ++this._tid, t, hat, dead: false, warp: 0, frames: [], waiting: null };
            th.gen = this._gen(th, block);
            this.threads.push(th); return th;
        }
        *_gen(th, block) { try { yield* this.chain(block, th); } catch (e) { if (e !== STOP) { th.dead = true; this.onError(e, th); } } th.dead = true; }
        *chain(b, th) {
            for (; b; b = b.next) {
                if (th.dead) return;
                const o = this.ops[b.op];
                if (!o) continue;
                const r = o.run.call(this, th, (n) => this.arg(b, n, th), b);
                if (r && typeof r.next === 'function') yield* r;
            }
        }
        arg(b, n, th) { const v = b.args && b.args[n]; if (v && typeof v === 'object' && v.op) return this.reporter(v, th); return v; }
        reporter(b, th) {
            const o = this.ops[b.op];
            if (!o) return 0;
            const r = o.run.call(this, th, (n) => this.arg(b, n, th), b);
            if (r && typeof r.next === 'function') { th.warp++; let x; try { while (!(x = r.next()).done) { } } finally { th.warp--; } return x.value; }
            return r;
        }
        // end of a loop pass: let the screen update, unless the script runs without screen refresh
        *tickYield(th) {
            if (th.warp > 0) { if (performance.now() - th.t0 < 400) return; }
            else if (this.turbo && !this._redraw && performance.now() - th.t0 < 12) return;
            yield;
        }
        *wait(th, ms) { const end = performance.now() + ms; do { yield* this.tickYield(th); } while (performance.now() < end && !th.dead); }
        startHats(op, test) {
            const out = [];
            for (const t of this.targets.slice()) {
                for (const s of t.scripts) { const h = s.b; if (h && h.op === op && (!test || test(h, t))) out.push(this.spawn(t, h.next, h)); }
            }
            return out;
        }
        broadcast(msg) { msg = str(msg).toLowerCase(); return this.startHats('when_broadcast', (h) => str(h.args.msg).toLowerCase() === msg); }
        green() { this.ac(); this.stopThreads(); this.startHats('when_flag'); this.timerStart = Date.now(); this.start(); }
        stopThreads() { for (const t of this.threads) t.dead = true; this.threads = []; }
        stopAll() {
            this.stopThreads();
            for (const v of [...this.voices]) { try { v.stop(); } catch (e) { } } this.voices.clear();
            this.targets = this.targets.filter((t) => { if (t._clone) { return false; } return true; });
            if (this.proj) this.proj.targets = this.targets;
            for (const t of this.targets) { t._say = null; t._ask = null; }
            this.cloneCount = 0; this.askState = null; if (this.onAsk) this.onAsk(null);
            this.render();
        }
        tick() {
            this._frame++;
            this._redraw = false;
            const t0 = performance.now(), budget = this.turbo ? 24 : 0;
            do {
                for (const th of this.threads.slice()) {
                    if (th.dead) continue;
                    th.t0 = performance.now();
                    if (th.waiting && !th.waiting()) continue;
                    th.waiting = null;
                    try { const r = th.gen.next(); if (r.done) th.dead = true; } catch (e) { th.dead = true; this.onError(e, th); }
                }
                this.threads = this.threads.filter((x) => !x.dead);
            } while (budget && this.threads.length && !this._redraw && performance.now() - t0 < budget);
            this.edgeHats();
            this.render();
            this.onChange(this);
        }
        edgeHats() {
            // "when [timer] > n" hats fire when the value crosses n
            for (const t of this.targets.slice()) for (const s of t.scripts) {
                const h = s.b; if (!h || h.op !== 'when_gt') continue;
                const key = t.id + ':' + (h.id || s.x + ',' + s.y), v = num(this.reporter({ op: 'timer_val', args: {} }, { t })) , lim = num(h.args.n);
                const now = h.args.what === 'timer' ? v : 0, was = this.hatState[key];
                this.hatState[key] = now > lim;
                if (now > lim && !was) this.spawn(t, h.next, h);
            }
        }

        /* ---------- clones ---------- */
        cloneOf(t) {
            if (this.cloneCount >= this.maxClones || !t || t.isStage) return null;
            const src = t._clone ? t._orig : t;
            const c = JSON.parse(JSON.stringify(t, (k, v) => (k[0] === '_' ? undefined : v)));
            c.id = 'c' + (++this._tid); c._clone = true; c._orig = src; c.scripts = src.scripts; c.costumes = src.costumes; c.sounds = src.sounds;
            this._reset(c); c._fx = Object.assign({}, t._fx); c._pen = Object.assign({}, t._pen); c.layer = (t.layer || 0) - 0.01;
            const at = this.targets.indexOf(t); this.targets.splice(at + 1, 0, c);
            this.cloneCount++;
            this.startHats('when_clone', (h, tt) => tt === c);
            return c;
        }
        deleteClone(t) {
            if (!t._clone) return;
            this.targets = this.targets.filter((x) => x !== t); if (this.proj) this.proj.targets = this.targets; this.cloneCount--;
            for (const th of this.threads) if (th.t === t) th.dead = true;
        }

        /* ---------- variables ---------- */
        lookup(t, name, lists) {
            const key = lists ? 'lists' : 'vars';
            if (t && t[key] && name in t[key]) return t[key];
            if (t && t._clone && t._orig[key] && name in t._orig[key] && false) return t._orig[key];
            if (this.proj[key] && name in this.proj[key]) return this.proj[key];
            const st = this.stage(); if (st && st[key] && name in st[key]) return st[key];
            return null;
        }
        getVar(t, name) { const s = this.lookup(t, name, false); return s ? s[name] : 0; }
        setVar(t, name, v) { const s = this.lookup(t, name, false); if (s) s[name] = v; else this.proj.vars[name] = v; }
        getList(t, name) { const s = this.lookup(t, name, true); if (s) return s[name]; this.proj.lists[name] = []; return this.proj.lists[name]; }

        /* ---------- motion ---------- */
        moveTo(t, x, y) {
            x = clamp(num(x), -2000, 2000); y = clamp(num(y), -2000, 2000);
            // fencing: keep a little of the sprite on the stage
            const f = this.fence(t, x, y); x = f[0]; y = f[1];
            const px = t.x, py = t.y;
            t.x = x; t.y = y;
            if (t._pen && t._pen.down && (px !== x || py !== y)) this.penLine(t, px, py, x, y);
            this._redraw = true;
        }
        fence(t, x, y) {
            const b = this.bounds(t, x, y); if (!b) return [x, y];
            const inset = Math.min(15, Math.floor(Math.min(b.r - b.l, b.t - b.b) / 2));
            let dx = 0, dy = 0;
            if (b.l > W / 2 - inset) dx = W / 2 - inset - b.l; if (b.r < -W / 2 + inset) dx = -W / 2 + inset - b.r;
            if (b.b > H / 2 - inset) dy = H / 2 - inset - b.b; if (b.t < -H / 2 + inset) dy = -H / 2 + inset - b.t;
            return [x + dx, y + dy];
        }
        // the box around a sprite in stage coordinates (l, r, b, t); null when it has no picture
        bounds(t, x, y) {
            const c = this.costume(t); if (!c || !c.w) return null;
            x = x == null ? t.x : x; y = y == null ? t.y : y;
            const s = t.size / 100, a = (t.rot === 'all' ? t.dir - 90 : 0) * Math.PI / 180, flip = t.rot === 'lr' && t.dir < 0 ? -1 : 1;
            const pts = [[0, 0], [c.w, 0], [c.w, c.h], [0, c.h]].map(([px, py]) => {
                let dx = (px - c.cx) * s * flip, dy = (py - c.cy) * s;
                const rx = dx * Math.cos(a) - dy * Math.sin(a), ry = dx * Math.sin(a) + dy * Math.cos(a);
                return [x + rx, y - ry];
            });
            const xs = pts.map((p) => p[0]), ys = pts.map((p) => p[1]);
            return { l: Math.min(...xs), r: Math.max(...xs), b: Math.min(...ys), t: Math.max(...ys) };
        }
        bounce(t) {
            const b = this.bounds(t); if (!b) return;
            let dx = 0, dy = 0, hit = false;
            const rad = (90 - t.dir) * Math.PI / 180; let vx = Math.cos(rad), vy = Math.sin(rad);
            if (b.l < -W / 2) { vx = Math.abs(vx); dx = -W / 2 - b.l; hit = true; } else if (b.r > W / 2) { vx = -Math.abs(vx); dx = W / 2 - b.r; hit = true; }
            if (b.b < -H / 2) { vy = Math.abs(vy); dy = -H / 2 - b.b; hit = true; } else if (b.t > H / 2) { vy = -Math.abs(vy); dy = H / 2 - b.t; hit = true; }
            if (!hit) return;
            t.dir = wrapDir(90 - Math.atan2(vy, vx) * 180 / Math.PI);
            this.moveTo(t, t.x + dx, t.y + dy);
        }
        edgeTouch(t) { const b = this.bounds(t); return !!b && (b.l < -W / 2 || b.r > W / 2 || b.b < -H / 2 || b.t > H / 2); }

        /* ---------- pen ---------- */
        penColor(t) { const p = t._pen; return hsv(p.h, p.s, p.v, p.a); }
        penLine(t, x0, y0, x1, y1) {
            const c = this.pen; c.strokeStyle = this.penColor(t); c.lineWidth = Math.max(0.5, t._pen.size); c.lineCap = 'round'; c.beginPath(); c.moveTo(W / 2 + x0, H / 2 - y0); c.lineTo(W / 2 + x1, H / 2 - y1); c.stroke();
            if (x0 === x1 && y0 === y1) { c.fillStyle = c.strokeStyle; c.beginPath(); c.arc(W / 2 + x1, H / 2 - y1, Math.max(0.5, t._pen.size) / 2, 0, 7); c.fill(); }
        }
        clearPen() { this.pen.save(); this.pen.setTransform(1, 0, 0, 1, 0, 0); this.pen.clearRect(0, 0, W * RES, H * RES); this.pen.restore(); this._redraw = true; }
        stamp(t) { this.drawTarget(this.pen, t, true); this._redraw = true; }

        /* ---------- drawing ---------- */
        drawTarget(ctx, t, forStamp) {
            const c = this.costume(t); if (!c || !c._img || !c._img.complete) return;
            ctx.save();
            const fx = t._fx || {};
            let alpha = 1 - clamp(num(fx.ghost), 0, 100) / 100;
            ctx.globalAlpha = alpha;
            let filt = '';
            if (fx.color) filt += 'hue-rotate(' + (num(fx.color) * 3.6) + 'deg) ';
            if (fx.brightness) filt += 'brightness(' + (1 + num(fx.brightness) / 100) + ') ';
            if (fx.saturation) filt += 'saturate(' + Math.max(0, 1 + num(fx.saturation) / 100) + ') ';
            if (fx.grayscale) filt += 'grayscale(' + clamp(num(fx.grayscale), 0, 100) / 100 + ') ';
            if (fx.blur) filt += 'blur(' + Math.max(0, num(fx.blur)) / 10 + 'px) ';
            if (fx.invert) filt += 'invert(' + clamp(num(fx.invert), 0, 100) / 100 + ') ';
            if (filt && 'filter' in ctx) ctx.filter = filt.trim();
            if (t.isStage) { ctx.drawImage(c._img, 0, 0, W, H); ctx.restore(); return; }
            ctx.translate(W / 2 + t.x, H / 2 - t.y);
            if (t.rot === 'all') ctx.rotate((t.dir - 90) * Math.PI / 180);
            const s = t.size / 100;
            ctx.scale(s * (t.rot === 'lr' && t.dir < 0 ? -1 : 1), s);
            ctx.drawImage(c._img, -c.cx, -c.cy, c.w, c.h);
            ctx.restore();
        }
        render() {
            const c = this.ctx; c.setTransform(RES, 0, 0, RES, 0, 0); c.clearRect(0, 0, W, H);
            c.fillStyle = '#fff'; c.fillRect(0, 0, W, H);
            const st = this.stage(); if (st) this.drawTarget(c, st);
            c.drawImage(this.penCv, 0, 0, W, H);
            const list = this.targets.filter((t) => !t.isStage && t.visible).sort((a, b) => a.layer - b.layer);
            for (const t of list) this.drawTarget(c, t);
            for (const t of list) if (t._say && (!t._say.until || t._say.until > performance.now())) this.drawBubble(c, t);
        }
        drawBubble(c, t) {
            const b = this.bounds(t), s = t._say; if (!b) return;
            c.save(); c.font = '600 13px system-ui, sans-serif';
            const words = String(s.text).split(/\s+/), lines = []; let line = '';
            for (const w of words) { const test = line ? line + ' ' + w : w; if (c.measureText(test).width > 150 && line) { lines.push(line); line = w; } else line = test; }
            lines.push(line);
            const bw = Math.max(...lines.map((l) => c.measureText(l).width)) + 20, bh = lines.length * 16 + 14;
            let x = W / 2 + b.r - 4, y = H / 2 - b.t - bh - 4, left = false;
            if (x + bw > W - 4) { x = W / 2 + b.l + 4 - bw; left = true; }
            x = clamp(x, 4, W - bw - 4); y = clamp(y, 4, H - bh - 4);
            c.fillStyle = '#fff'; c.strokeStyle = '#8ea0b8'; c.lineWidth = 2;
            c.beginPath(); c.roundRect ? c.roundRect(x, y, bw, bh, 12) : c.rect(x, y, bw, bh); c.fill(); c.stroke();
            if (s.think) { c.beginPath(); c.arc(left ? x + bw - 6 : x + 6, y + bh + 6, 4, 0, 7); c.fill(); c.stroke(); c.beginPath(); c.arc(left ? x + bw + 2 : x - 2, y + bh + 13, 2.5, 0, 7); c.fill(); c.stroke(); }
            else { c.beginPath(); const tx = left ? x + bw - 14 : x + 14; c.moveTo(tx - 6, y + bh - 1); c.lineTo(tx + (left ? 8 : -8), y + bh + 10); c.lineTo(tx + 6, y + bh - 1); c.fill(); c.stroke(); c.fillStyle = '#fff'; c.fillRect(tx - 5, y + bh - 3, 11, 4); }
            c.fillStyle = '#1e293b'; c.textBaseline = 'top';
            lines.forEach((l, i) => c.fillText(l, x + 10, y + 7 + i * 16));
            c.restore();
        }

        /* ---------- collisions ---------- */
        mask(t, ctx, ox, oy) { // draw only this sprite, shifted so (ox, oy) of the stage is at the canvas corner
            ctx.save(); ctx.translate(-ox, -oy); this.drawTarget(ctx, Object.assign(Object.create(t), { _fx: { }, }) , false); ctx.restore();
        }
        touchingTarget(a, b) {
            if (!a.visible || !b.visible) return false;
            const A = this.bounds(a), B = this.bounds(b); if (!A || !B) return false;
            const l = Math.max(A.l, B.l), r = Math.min(A.r, B.r), bt = Math.max(A.b, B.b), tp = Math.min(A.t, B.t);
            if (l >= r || bt >= tp) return false;
            const x0 = Math.floor(l), y0 = Math.floor(bt), w = Math.max(1, Math.min(W, Math.ceil(r) - x0)), h = Math.max(1, Math.min(H, Math.ceil(tp) - y0));
            const ca = this.scratch, cb = this.scratch2;
            const draw = (ctx, t) => { ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.clearRect(0, 0, W, H); ctx.translate(-(W / 2 + x0), -(H / 2 - (y0 + h))); this.drawPlain(ctx, t); };
            draw(ca, a); draw(cb, b);
            const da = ca.getImageData(0, 0, w, h).data, db = cb.getImageData(0, 0, w, h).data;
            for (let i = 3; i < da.length; i += 4) if (da[i] > 8 && db[i] > 8) return true;
            return false;
        }
        drawPlain(ctx, t) { const fx = t._fx; t._fx = {}; this.drawTarget(ctx, t); t._fx = fx; }
        touchingPoint(t, x, y) {
            if (!t.visible) return false;
            const b = this.bounds(t); if (!b || x < b.l || x > b.r || y < b.b || y > b.t) return false;
            const c = this.scratch; c.setTransform(1, 0, 0, 1, 0, 0); c.clearRect(0, 0, 4, 4);
            c.translate(-(W / 2 + Math.floor(x)), -(H / 2 - Math.floor(y) - 1)); this.drawPlain(c, t);
            return c.getImageData(0, 0, 1, 1).data[3] > 8;
        }
        touchingColor(t, hex, over) {
            const b = this.bounds(t); if (!b) return false;
            const x0 = Math.floor(Math.max(b.l, -W / 2)), y0 = Math.floor(Math.max(b.b, -H / 2)), w = Math.ceil(Math.min(b.r, W / 2)) - x0, h = Math.ceil(Math.min(b.t, H / 2)) - y0;
            if (w < 1 || h < 1) return false;
            const bg = this.scratch, me = this.scratch2;
            bg.setTransform(RES / RES, 0, 0, 1, 0, 0); bg.clearRect(0, 0, W, H);
            bg.save(); bg.translate(-(W / 2 + x0), -(H / 2 - (y0 + h)));
            bg.fillStyle = '#fff'; bg.fillRect(W / 2 + x0, H / 2 - (y0 + h), w, h);
            const st = this.stage(); if (st) this.drawTarget(bg, st);
            bg.drawImage(this.penCv, 0, 0, W, H);
            for (const o of this.targets.filter((q) => !q.isStage && q.visible && q !== t).sort((p, q) => p.layer - q.layer)) this.drawPlain(bg, o);
            bg.restore();
            me.setTransform(1, 0, 0, 1, 0, 0); me.clearRect(0, 0, W, H); me.translate(-(W / 2 + x0), -(H / 2 - (y0 + h))); this.drawPlain(me, t);
            const db = bg.getImageData(0, 0, w, h).data, dm = me.getImageData(0, 0, w, h).data;
            const m = /^#?([0-9a-f]{6})$/i.exec(String(hex)); if (!m) return false;
            const n = parseInt(m[1], 16), R = (n >> 16) & 248, G = (n >> 8) & 248, B = n & 248;
            for (let i = 0; i < dm.length; i += 4) if (dm[i + 3] > 8 && (db[i] & 248) === R && (db[i + 1] & 248) === G && (db[i + 2] & 248) === B) return true;
            return false;
        }
        topAt(x, y) {
            const list = this.targets.filter((t) => !t.isStage && t.visible).sort((a, b) => b.layer - a.layer);
            for (const t of list) if (this.touchingPoint(t, x, y)) return t;
            return this.stage();
        }

        /* ---------- input ---------- */
        _bindInput() {
            const cv = this.cv, pos = (e) => { const r = cv.getBoundingClientRect(); return [(e.clientX - r.left) / r.width * W - W / 2, H / 2 - (e.clientY - r.top) / r.height * H]; };
            cv.addEventListener('pointermove', (e) => { const p = pos(e); this.mouse.x = clamp(Math.round(p[0]), -W / 2, W / 2); this.mouse.y = clamp(Math.round(p[1]), -H / 2, H / 2); this.mouse.inside = true; if (this.dragging) { this.dragging.t.x = clamp(p[0] + this.dragging.dx, -W, W); this.dragging.t.y = clamp(p[1] + this.dragging.dy, -H, H); this._redraw = true; if (!this.running) this.render(); } });
            cv.addEventListener('pointerleave', () => { this.mouse.inside = false; });
            cv.addEventListener('pointerdown', (e) => {
                this.ac(); const p = pos(e); this.mouse.down = true; try { cv.setPointerCapture(e.pointerId); } catch (x) { }
                const t = this.topAt(p[0], p[1]);
                if (t && t.drag && !t.isStage) { this.dragging = { t, dx: t.x - p[0], dy: t.y - p[1] }; const mx = Math.max(...this.targets.map((q) => q.layer || 0)); t.layer = mx + 1; }
                this.startHats('when_clicked', (h, tt) => tt === t);
                this.startHats('when_stage_clicked', (h, tt) => tt.isStage && t.isStage);
                if (this.running) { /* hats start next frame */ }
            });
            const up = () => { this.mouse.down = false; this.dragging = null; };
            cv.addEventListener('pointerup', up); cv.addEventListener('pointercancel', up);
        }
        keyName(e) {
            const k = e.key; if (k === ' ') return 'space'; if (k.startsWith('Arrow')) return k.slice(5).toLowerCase() + ' arrow'; if (k === 'Enter') return 'enter'; if (k === 'Escape') return 'escape';
            return k.length === 1 ? k.toLowerCase() : k.toLowerCase();
        }
        keyDown(e) { const k = this.keyName(e); if (!this.keys[k]) { this.keys[k] = true; this.startHats('when_key', (h) => h.args.key === 'any' || h.args.key === k); } }
        keyUp(e) { delete this.keys[this.keyName(e)]; }
        keyPressed(k) { k = String(k).toLowerCase(); if (k === 'any') return Object.keys(this.keys).length > 0; return !!this.keys[k]; }
        timer() { return (Date.now() - this.timerStart) / 1000; }

        /* ---------- ask ---------- */
        askAndWait(th, question) {
            return new Promise((res) => {
                const t = th.t;
                if (!this.onAsk) { this.answer = ''; res(); return; }
                t._say = { text: question, think: false }; // shown on the stage by the host too
                this.onAsk({ q: str(question), t, done: (a) => { this.answer = a; t._say = null; this.onAsk(null); res(); } });
            });
        }

        /* ---------- sound ---------- */
        playBuffer(buf, t, vol, rate) {
            const ac = this.ac(); if (!ac) return null;
            const src = ac.createBufferSource(), g = ac.createGain(); src.buffer = buf; if (rate) src.playbackRate.value = rate;
            g.gain.value = clamp(vol == null ? t.volume : vol, 0, 100) / 100 * (this.volume / 100); src.connect(g); g.connect(ac.destination);
            src.start(); this.voices.add(src); src.onended = () => this.voices.delete(src);
            return src;
        }
        tone(freq, secs, t, type) {
            const ac = this.ac(); if (!ac) return;
            const o = ac.createOscillator(), g = ac.createGain(), v = clamp(t.volume, 0, 100) / 100 * 0.3;
            o.type = type || 'triangle'; o.frequency.value = freq;
            const now = ac.currentTime; g.gain.setValueAtTime(0, now); g.gain.linearRampToValueAtTime(v, now + 0.01); g.gain.setValueAtTime(v, now + Math.max(0.02, secs - 0.05)); g.gain.linearRampToValueAtTime(0, now + secs);
            o.connect(g); g.connect(ac.destination); o.start(now); o.stop(now + secs + 0.02); this.voices.add(o); o.onended = () => this.voices.delete(o);
        }
        stopSounds() { for (const v of [...this.voices]) { try { v.stop(); } catch (e) { } } this.voices.clear(); }
    }
    Runtime.W = W; Runtime.H = H; Runtime.util = { num, str, bool, cmp, isNumLike, clamp, wrapDir, hsv, hexToHsv, STOP, mk };
    global.TidepoolRuntime = Runtime;
})(typeof window !== 'undefined' ? window : globalThis);
