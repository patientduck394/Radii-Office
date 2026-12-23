/* Tidepool blocks: every block's look (spec), its category and what it does when it runs.
   A block in a project is { op, args: { name: value | block }, next: block, subs: { sub: block, sub2: block } } (plus id).
   A spec such as "move {steps|n|10} steps" has slots written {name|type|default|menu}:
     n number, s text, b true/false socket, c color, m drop-down menu (the 4th part names the menu), v variable name, l list name. */
(function (global) {
    'use strict';
    const R = global.TidepoolRuntime, U = R.util, num = U.num, str = U.str, bool = U.bool, cmp = U.cmp, clamp = U.clamp;
    const OPS = {};
    const CATS = {
        motion: { name: 'Motion', color: '#3f8cf3', icon: 'move' }, looks: { name: 'Looks', color: '#8f6bff', icon: 'eye' }, sound: { name: 'Sound', color: '#d65bd0', icon: 'sound' },
        events: { name: 'Events', color: '#f2a516', icon: 'flag' }, control: { name: 'Control', color: '#ee8a2e', icon: 'loop' }, sensing: { name: 'Sensing', color: '#21b5d6', icon: 'search' },
        operators: { name: 'Operators', color: '#35bf6e', icon: 'calc' }, data: { name: 'Variables', color: '#ff7a45', icon: 'var' }, pen: { name: 'Pen', color: '#0fb88a', icon: 'pen' }, myblocks: { name: 'My Blocks', color: '#e8507c', icon: 'puzzle' }
    };
    // kind: hat (starts a script), stack, c (holds blocks inside), cap (nothing can follow), rep (round reporter), bool (true/false reporter)
    function B(op, cat, kind, spec, run, extra) { OPS[op] = Object.assign({ op, cat, kind, spec, run }, extra || {}); }
    const rad = (d) => d * Math.PI / 180;
    const sprOf = (rt, th, name) => { name = String(name); if (name === '_myself_') return th.t; if (name === '_stage_') return rt.stage(); return rt.byName(name); };
    const pointOf = (rt, th, to) => { to = String(to); if (to === '_mouse_') return [rt.mouse.x, rt.mouse.y]; if (to === '_random_') return [Math.round(Math.random() * 480 - 240), Math.round(Math.random() * 360 - 180)]; const s = rt.byName(to); return s ? [s.x, s.y] : null; };
    const lst = (rt, th, n) => rt.getList(th.t, str(n));
    const idx = (i, len) => { if (i === 'last') return len; if (i === 'random' || i === 'any') return Math.floor(Math.random() * len) + 1; const n = Math.floor(num(i)); return n; };

    /* ---------- motion ---------- */
    B('move', 'motion', 'stack', 'move {steps|n|10} steps', function (th, a) { const t = th.t, s = num(a('steps')), r = rad(90 - t.dir); this.moveTo(t, t.x + Math.cos(r) * s, t.y + Math.sin(r) * s); });
    B('turn_r', 'motion', 'stack', 'turn right {deg|n|15} degrees', function (th, a) { th.t.dir = U.wrapDir(th.t.dir + num(a('deg'))); this._redraw = true; });
    B('turn_l', 'motion', 'stack', 'turn left {deg|n|15} degrees', function (th, a) { th.t.dir = U.wrapDir(th.t.dir - num(a('deg'))); this._redraw = true; });
    B('goto_xy', 'motion', 'stack', 'go to x: {x|n|0} y: {y|n|0}', function (th, a) { this.moveTo(th.t, a('x'), a('y')); });
    B('goto', 'motion', 'stack', 'go to {to|m|_random_|goto}', function (th, a) { const p = pointOf(this, th, a('to')); if (p) this.moveTo(th.t, p[0], p[1]); });
    B('glide', 'motion', 'stack', 'glide {secs|n|1} secs to x: {x|n|0} y: {y|n|0}', function* (th, a) { yield* glide(this, th, num(a('secs')), num(a('x')), num(a('y'))); });
    B('glide_to', 'motion', 'stack', 'glide {secs|n|1} secs to {to|m|_random_|goto}', function* (th, a) { const p = pointOf(this, th, a('to')); if (p) yield* glide(this, th, num(a('secs')), p[0], p[1]); });
    function* glide(rt, th, secs, x, y) {
        const t = th.t, x0 = t.x, y0 = t.y, t0 = performance.now(), ms = Math.max(0, secs) * 1000;
        if (ms < 1) { rt.moveTo(t, x, y); return; }
        for (;;) { const k = Math.min(1, (performance.now() - t0) / ms); rt.moveTo(t, x0 + (x - x0) * k, y0 + (y - y0) * k); if (k >= 1) return; yield* rt.tickYield(th); if (th.dead) return; }
    }
    B('point_dir', 'motion', 'stack', 'point in direction {dir|n|90}', function (th, a) { th.t.dir = U.wrapDir(num(a('dir'))); this._redraw = true; });
    B('point_towards', 'motion', 'stack', 'point towards {to|m|_mouse_|goto}', function (th, a) { const p = pointOf(this, th, a('to')); if (!p) return; th.t.dir = U.wrapDir(90 - Math.atan2(p[1] - th.t.y, p[0] - th.t.x) * 180 / Math.PI); this._redraw = true; });
    B('change_x', 'motion', 'stack', 'change x by {n|n|10}', function (th, a) { this.moveTo(th.t, th.t.x + num(a('n')), th.t.y); });
    B('set_x', 'motion', 'stack', 'set x to {n|n|0}', function (th, a) { this.moveTo(th.t, num(a('n')), th.t.y); });
    B('change_y', 'motion', 'stack', 'change y by {n|n|10}', function (th, a) { this.moveTo(th.t, th.t.x, th.t.y + num(a('n'))); });
    B('set_y', 'motion', 'stack', 'set y to {n|n|0}', function (th, a) { this.moveTo(th.t, th.t.x, num(a('n'))); });
    B('bounce', 'motion', 'stack', 'if on edge, bounce', function (th) { this.bounce(th.t); });
    B('rotstyle', 'motion', 'stack', 'set rotation style {style|m|left-right|rotstyle}', function (th, a) { const s = a('style'); th.t.rot = s === 'all around' ? 'all' : s === 'left-right' ? 'lr' : 'none'; this._redraw = true; });
    B('x_pos', 'motion', 'rep', 'x position', function (th) { return Math.round(th.t.x * 100) / 100; });
    B('y_pos', 'motion', 'rep', 'y position', function (th) { return Math.round(th.t.y * 100) / 100; });
    B('direction', 'motion', 'rep', 'direction', function (th) { return Math.round(th.t.dir * 100) / 100; });

    /* ---------- looks ---------- */
    const say = (th, text, think, secs) => { th.t._say = String(text) === '' ? null : { text: str(text), think, until: secs ? performance.now() + secs * 1000 : 0 }; };
    B('say', 'looks', 'stack', 'say {text|s|Hello!}', function (th, a) { say(th, a('text'), false); this._redraw = true; });
    B('say_for', 'looks', 'stack', 'say {text|s|Hello!} for {secs|n|2} seconds', function* (th, a) { const s = num(a('secs')); say(th, a('text'), false, s); const me = th.t._say; yield* this.wait(th, s * 1000); if (th.t._say === me) th.t._say = null; });
    B('think', 'looks', 'stack', 'think {text|s|Hmm...}', function (th, a) { say(th, a('text'), true); this._redraw = true; });
    B('think_for', 'looks', 'stack', 'think {text|s|Hmm...} for {secs|n|2} seconds', function* (th, a) { const s = num(a('secs')); say(th, a('text'), true, s); const me = th.t._say; yield* this.wait(th, s * 1000); if (th.t._say === me) th.t._say = null; });
    const findCostume = (t, v) => {
        if (typeof v === 'number' || (U.isNumLike(v) && !t.costumes.some((c) => c.name === String(v)))) return Math.round(num(v)) - 1;
        const i = t.costumes.findIndex((c) => c.name === String(v)); if (i >= 0) return i;
        const s = String(v); if (s === 'next costume') return t.cur + 1; if (s === 'previous costume') return t.cur - 1; return null;
    };
    B('switch_costume', 'looks', 'stack', 'switch costume to {c|m||costume}', function (th, a) { const i = findCostume(th.t, a('c')); if (i != null && th.t.costumes.length) { th.t.cur = ((i % th.t.costumes.length) + th.t.costumes.length) % th.t.costumes.length; this._redraw = true; } });
    B('next_costume', 'looks', 'stack', 'next costume', function (th) { const n = th.t.costumes.length; if (n) th.t.cur = (th.t.cur + 1) % n; this._redraw = true; });
    function setBackdrop(rt, v) {
        const st = rt.stage(), i = findCostume(st, v); if (i == null || !st.costumes.length) return;
        const n = ((i % st.costumes.length) + st.costumes.length) % st.costumes.length, changed = n !== st.cur; st.cur = n; rt._redraw = true;
        const name = st.costumes[n].name; return changed ? rt.startHats('when_backdrop', (h) => h.args.b === name) : [];
    }
    B('switch_backdrop', 'looks', 'stack', 'switch backdrop to {b|m||backdrop}', function (th, a) { setBackdrop(this, a('b')); });
    B('next_backdrop', 'looks', 'stack', 'next backdrop', function () { const st = this.stage(); setBackdrop(this, st.cur + 2); });
    B('change_size', 'looks', 'stack', 'change size by {n|n|10}', function (th, a) { th.t.size = clamp(th.t.size + num(a('n')), 5, 540); this._redraw = true; });
    B('set_size', 'looks', 'stack', 'set size to {n|n|100} %', function (th, a) { th.t.size = clamp(num(a('n')), 5, 540); this._redraw = true; });
    B('change_effect', 'looks', 'stack', 'change {fx|m|color|effect} effect by {v|n|25}', function (th, a) { const f = th.t._fx; f[a('fx')] = num(f[a('fx')]) + num(a('v')); this._redraw = true; });
    B('set_effect', 'looks', 'stack', 'set {fx|m|color|effect} effect to {v|n|0}', function (th, a) { th.t._fx[a('fx')] = num(a('v')); this._redraw = true; });
    B('clear_effects', 'looks', 'stack', 'clear graphic effects', function (th) { th.t._fx = {}; this._redraw = true; });
    B('show', 'looks', 'stack', 'show', function (th) { th.t.visible = true; this._redraw = true; });
    B('hide', 'looks', 'stack', 'hide', function (th) { th.t.visible = false; this._redraw = true; });
    B('goto_layer', 'looks', 'stack', 'go to {where|m|front|layer} layer', function (th, a) { const ls = this.targets.filter((q) => !q.isStage).map((q) => q.layer); th.t.layer = a('where') === 'back' ? Math.min(...ls) - 1 : Math.max(...ls) + 1; this._redraw = true; });
    B('move_layers', 'looks', 'stack', 'go {dir|m|backward|fwdback} {n|n|1} layers', function (th, a) {
        const list = this.targets.filter((q) => !q.isStage).sort((p, q) => p.layer - q.layer), i = list.indexOf(th.t), n = Math.round(num(a('n'))) * (a('dir') === 'forward' ? 1 : -1);
        list.splice(i, 1); list.splice(clamp(i + n, 0, list.length), 0, th.t); list.forEach((q, k) => { q.layer = k; }); this._redraw = true;
    });
    B('costume_val', 'looks', 'rep', 'costume {what|m|number|numname}', function (th, a) { const c = this.costume(th.t); return a('what') === 'name' ? (c ? c.name : '') : th.t.cur + 1; });
    B('backdrop_val', 'looks', 'rep', 'backdrop {what|m|number|numname}', function (th, a) { const st = this.stage(), c = this.costume(st); return a('what') === 'name' ? (c ? c.name : '') : st.cur + 1; });
    B('size_val', 'looks', 'rep', 'size', function (th) { return Math.round(th.t.size); });

    /* ---------- sound ---------- */
    const findSound = (t, rt, v) => { const all = t.sounds; let i = all.findIndex((s) => s.name === String(v)); if (i < 0 && U.isNumLike(v)) i = Math.round(num(v)) - 1; return all[i] || null; };
    B('play_sound_until', 'sound', 'stack', 'play sound {s|m||sound} until done', function* (th, a) {
        const s = findSound(th.t, this, a('s')); if (!s) return; let buf; try { buf = yield* wait2(this, th, this.soundBuffer(s)); } catch (e) { return; }
        if (!buf) return; const src = this.playBuffer(buf, th.t); if (!src) return; let done = false; src.addEventListener('ended', () => { done = true; });
        while (!done && !th.dead) yield* this.tickYield(th);
    });
    function* wait2(rt, th, promise) { let res, err, fin = false; promise.then((v) => { res = v; fin = true; }, (e) => { err = e; fin = true; }); while (!fin && !th.dead) yield; if (err) throw err; return res; }
    B('start_sound', 'sound', 'stack', 'start sound {s|m||sound}', function (th, a) { const s = findSound(th.t, this, a('s')); if (!s) return; this.soundBuffer(s).then((b) => { this.playBuffer(b, th.t); }, () => { }); });
    B('stop_sounds', 'sound', 'stack', 'stop all sounds', function () { this.stopSounds(); });
    B('change_volume', 'sound', 'stack', 'change volume by {n|n|-10}', function (th, a) { th.t.volume = clamp(th.t.volume + num(a('n')), 0, 100); });
    B('set_volume', 'sound', 'stack', 'set volume to {n|n|100} %', function (th, a) { th.t.volume = clamp(num(a('n')), 0, 100); });
    B('volume_val', 'sound', 'rep', 'volume', function (th) { return Math.round(th.t.volume); });
    B('play_note', 'sound', 'stack', 'play note {note|n|60} for {beats|n|0.5} beats', function* (th, a) { const secs = num(a('beats')) * 60 / this.tempo; this.tone(440 * Math.pow(2, (num(a('note')) - 69) / 12), secs, th.t); yield* this.wait(th, secs * 1000); });
    B('rest', 'sound', 'stack', 'rest for {beats|n|0.25} beats', function* (th, a) { yield* this.wait(th, num(a('beats')) * 60 / this.tempo * 1000); });
    B('set_tempo', 'sound', 'stack', 'set tempo to {n|n|60} bpm', function (th, a) { this.tempo = clamp(num(a('n')), 20, 500); });
    B('change_tempo', 'sound', 'stack', 'change tempo by {n|n|20}', function (th, a) { this.tempo = clamp(this.tempo + num(a('n')), 20, 500); });
    B('tempo_val', 'sound', 'rep', 'tempo', function () { return this.tempo; });

    /* ---------- events ---------- */
    B('when_flag', 'events', 'hat', 'when flag clicked', null);
    B('when_key', 'events', 'hat', 'when {key|m|space|key} key pressed', null);
    B('when_clicked', 'events', 'hat', 'when this sprite clicked', null);
    B('when_stage_clicked', 'events', 'hat', 'when stage clicked', null);
    B('when_backdrop', 'events', 'hat', 'when backdrop switches to {b|m||backdrop}', null);
    B('when_gt', 'events', 'hat', 'when {what|m|timer|gtwhat} > {n|n|10}', null);
    B('when_broadcast', 'events', 'hat', 'when I receive {msg|m|message1|broadcast}', null);
    B('broadcast', 'events', 'stack', 'broadcast {msg|m|message1|broadcast}', function (th, a) { this.broadcast(a('msg')); });
    B('broadcast_wait', 'events', 'stack', 'broadcast {msg|m|message1|broadcast} and wait', function* (th, a) { const ts = this.broadcast(a('msg')); yield; while (ts.some((x) => !x.dead) && !th.dead) yield* this.tickYield(th); });

    /* ---------- control ---------- */
    B('wait', 'control', 'stack', 'wait {secs|n|1} seconds', function* (th, a) { yield* this.wait(th, num(a('secs')) * 1000); });
    B('repeat', 'control', 'c', 'repeat {n|n|10}', function* (th, a, b) { const n = Math.round(num(a('n'))); for (let i = 0; i < n && !th.dead; i++) { yield* this.chain(b.subs && b.subs.sub, th); yield* this.tickYield(th); } });
    B('forever', 'control', 'c', 'forever', function* (th, a, b) { for (;;) { if (th.dead) return; yield* this.chain(b.subs && b.subs.sub, th); yield* this.tickYield(th); } }, { cap: true });
    B('if', 'control', 'c', 'if {cond|b} then', function* (th, a, b) { if (bool(a('cond'))) yield* this.chain(b.subs && b.subs.sub, th); });
    B('if_else', 'control', 'c', 'if {cond|b} then', function* (th, a, b) { if (bool(a('cond'))) yield* this.chain(b.subs && b.subs.sub, th); else yield* this.chain(b.subs && b.subs.sub2, th); }, { else: true });
    B('wait_until', 'control', 'stack', 'wait until {cond|b}', function* (th, a) { while (!bool(a('cond')) && !th.dead) yield* this.tickYield(th); });
    B('repeat_until', 'control', 'c', 'repeat until {cond|b}', function* (th, a, b) { while (!bool(a('cond')) && !th.dead) { yield* this.chain(b.subs && b.subs.sub, th); yield* this.tickYield(th); } });
    B('while', 'control', 'c', 'while {cond|b}', function* (th, a, b) { while (bool(a('cond')) && !th.dead) { yield* this.chain(b.subs && b.subs.sub, th); yield* this.tickYield(th); } });
    B('for_each', 'control', 'c', 'for each {var|v|i} in {n|n|10}', function* (th, a, b) { const n = Math.round(num(a('n'))), name = a('var'); for (let i = 1; i <= n && !th.dead; i++) { this.setVar(th.t, name, i); yield* this.chain(b.subs && b.subs.sub, th); yield* this.tickYield(th); } });
    B('stop', 'control', 'cap', 'stop {what|m|all|stopopt}', function (th, a) {
        const w = a('what');
        if (w === 'all') { const keep = th; this.stopThreads(); keep.dead = true; this.stopSounds(); this.cloneCount = 0; this.targets = this.targets.filter((t) => !t._clone); this.proj.targets = this.targets; }
        else if (w === 'this script') { throw U.STOP; }
        else { for (const x of this.threads) if (x !== th && x.t === th.t) x.dead = true; }
        throw U.STOP;
    });
    B('when_clone', 'control', 'hat', 'when I start as a clone', null);
    B('create_clone', 'control', 'stack', 'create clone of {of|m|_myself_|clonetarget}', function (th, a) { const t = sprOf(this, th, a('of')); if (t) this.cloneOf(t); });
    B('delete_clone', 'control', 'cap', 'delete this clone', function (th) { if (th.t._clone) { this.deleteClone(th.t); throw U.STOP; } });
    B('return', 'control', 'cap', 'return {v|s|0}', function (th, a) { throw new Ret(a('v')); });
    function Ret(v) { this.v = v; }

    /* ---------- sensing ---------- */
    B('touching', 'sensing', 'bool', 'touching {what|m|_mouse_|touch}?', function (th, a) {
        const w = String(a('what')), t = th.t;
        if (w === '_mouse_') return this.touchingPoint(t, this.mouse.x, this.mouse.y);
        if (w === '_edge_') return this.edgeTouch(t);
        return this.targets.some((o) => o !== t && !o.isStage && o.name === w && (!t._clone || o !== t._orig) && this.touchingTarget(t, o));
    });
    B('touching_color', 'sensing', 'bool', 'touching color {color|c|#ff0000}?', function (th, a) { return this.touchingColor(th.t, a('color')); });
    B('distance', 'sensing', 'rep', 'distance to {to|m|_mouse_|goto}', function (th, a) { const p = pointOf(this, th, a('to')); return p ? Math.hypot(p[0] - th.t.x, p[1] - th.t.y) : 10000; });
    B('ask', 'sensing', 'stack', 'ask {q|s|What is your name?} and wait', function* (th, a) { let done = false; this.askAndWait(th, a('q')).then(() => { done = true; }); while (!done && !th.dead) yield; });
    B('answer', 'sensing', 'rep', 'answer', function () { return this.answer; });
    B('key_pressed', 'sensing', 'bool', 'key {key|m|space|key} pressed?', function (th, a) { return this.keyPressed(a('key')); });
    B('mouse_down', 'sensing', 'bool', 'mouse down?', function () { return this.mouse.down; });
    B('mouse_x', 'sensing', 'rep', 'mouse x', function () { return this.mouse.x; });
    B('mouse_y', 'sensing', 'rep', 'mouse y', function () { return this.mouse.y; });
    B('set_drag', 'sensing', 'stack', 'set drag mode {mode|m|draggable|drag}', function (th, a) { th.t.drag = a('mode') === 'draggable'; });
    B('timer_val', 'sensing', 'rep', 'timer', function () { return Math.round(this.timer() * 1000) / 1000; });
    B('reset_timer', 'sensing', 'stack', 'reset timer', function () { this.timerStart = Date.now(); });
    B('attr_of', 'sensing', 'rep', '{prop|m|x position|attrs} of {of|m|_stage_|attrtarget}', function (th, a) {
        const t = sprOf(this, th, a('of')); if (!t) return 0; const p = String(a('prop'));
        if (p === 'x position') return t.x; if (p === 'y position') return t.y; if (p === 'direction') return t.dir; if (p === 'costume #') return t.cur + 1;
        if (p === 'costume name' || p === 'backdrop name') { const c = this.costume(t); return c ? c.name : ''; } if (p === 'backdrop #') return t.cur + 1; if (p === 'size') return t.size; if (p === 'volume') return t.volume;
        return t.vars && p in t.vars ? t.vars[p] : (this.proj.vars[p] != null && t.isStage ? this.proj.vars[p] : 0);
    });
    B('current', 'sensing', 'rep', 'current {unit|m|year|timeunit}', function (th, a) { const d = new Date(), u = a('unit'); return u === 'year' ? d.getFullYear() : u === 'month' ? d.getMonth() + 1 : u === 'date' ? d.getDate() : u === 'day of week' ? d.getDay() + 1 : u === 'hour' ? d.getHours() : u === 'minute' ? d.getMinutes() : d.getSeconds(); });
    B('days_since', 'sensing', 'rep', 'days since 2000', function () { return (Date.now() - Date.UTC(2000, 0, 1)) / 864e5; });

    /* ---------- operators ---------- */
    B('add', 'operators', 'rep', '{a|n|} + {b|n|}', function (th, a) { return num(a('a')) + num(a('b')); });
    B('sub', 'operators', 'rep', '{a|n|} - {b|n|}', function (th, a) { return num(a('a')) - num(a('b')); });
    B('mul', 'operators', 'rep', '{a|n|} * {b|n|}', function (th, a) { return num(a('a')) * num(a('b')); });
    B('div', 'operators', 'rep', '{a|n|} / {b|n|}', function (th, a) { return num(a('a')) / num(a('b')); });
    B('random', 'operators', 'rep', 'pick random {from|n|1} to {to|n|10}', function (th, a) { let x = num(a('from')), y = num(a('to')); if (x > y) { const t = x; x = y; y = t; } return Number.isInteger(x) && Number.isInteger(y) ? x + Math.floor(Math.random() * (y - x + 1)) : x + Math.random() * (y - x); });
    B('gt', 'operators', 'bool', '{a|s|} > {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) > 0; });
    B('lt', 'operators', 'bool', '{a|s|} < {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) < 0; });
    B('eq', 'operators', 'bool', '{a|s|} = {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) === 0; });
    B('gte', 'operators', 'bool', '{a|s|} >= {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) >= 0; });
    B('lte', 'operators', 'bool', '{a|s|} <= {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) <= 0; });
    B('neq', 'operators', 'bool', '{a|s|} != {b|s|50}', function (th, a) { return cmp(a('a'), a('b')) !== 0; });
    B('and', 'operators', 'bool', '{a|b} and {b|b}', function (th, a) { return bool(a('a')) && bool(a('b')); });
    B('or', 'operators', 'bool', '{a|b} or {b|b}', function (th, a) { return bool(a('a')) || bool(a('b')); });
    B('not', 'operators', 'bool', 'not {a|b}', function (th, a) { return !bool(a('a')); });
    B('join', 'operators', 'rep', 'join {a|s|apple } {b|s|banana}', function (th, a) { return str(a('a')) + str(a('b')); });
    B('letter_of', 'operators', 'rep', 'letter {n|n|1} of {s|s|apple}', function (th, a) { return str(a('s')).charAt(Math.floor(num(a('n'))) - 1); });
    B('length_of', 'operators', 'rep', 'length of {s|s|apple}', function (th, a) { return str(a('s')).length; });
    B('contains', 'operators', 'bool', '{a|s|apple} contains {b|s|a} ?', function (th, a) { return str(a('a')).toLowerCase().includes(str(a('b')).toLowerCase()); });
    B('mod', 'operators', 'rep', '{a|n|} mod {b|n|}', function (th, a) { const x = num(a('a')), y = num(a('b')); if (!y) return NaN; const r = x % y; return r * y < 0 ? r + y : r; });
    B('round', 'operators', 'rep', 'round {a|n|}', function (th, a) { return Math.round(num(a('a'))); });
    B('mathop', 'operators', 'rep', '{op|m|abs|mathop} of {n|n|10}', function (th, a) {
        const x = num(a('n')); switch (a('op')) { case 'abs': return Math.abs(x); case 'floor': return Math.floor(x); case 'ceiling': return Math.ceil(x); case 'sqrt': return Math.sqrt(x); case 'sin': return Math.round(Math.sin(rad(x)) * 1e10) / 1e10; case 'cos': return Math.round(Math.cos(rad(x)) * 1e10) / 1e10; case 'tan': return Math.tan(rad(x)); case 'asin': return Math.asin(x) * 180 / Math.PI; case 'acos': return Math.acos(x) * 180 / Math.PI; case 'atan': return Math.atan(x) * 180 / Math.PI; case 'ln': return Math.log(x); case 'log': return Math.log10(x); case 'e ^': return Math.exp(x); case '10 ^': return Math.pow(10, x); } return 0;
    });
    B('power', 'operators', 'rep', '{a|n|2} ^ {b|n|3}', function (th, a) { return Math.pow(num(a('a')), num(a('b'))); });
    B('is_number', 'operators', 'bool', '{v|s|123} is a number?', function (th, a) { return U.isNumLike(a('v')); });
    B('replace', 'operators', 'rep', 'replace {a|s|hello} {b|s|l} with {c|s|L}', function (th, a) { return str(a('a')).split(str(a('b'))).join(str(a('c'))); });
    B('casechange', 'operators', 'rep', '{what|m|uppercase|case} {s|s|text}', function (th, a) { return a('what') === 'lowercase' ? str(a('s')).toLowerCase() : str(a('s')).toUpperCase(); });
    B('unicode_of', 'operators', 'rep', 'unicode of {s|s|a}', function (th, a) { return str(a('s')).charCodeAt(0) || 0; });
    B('true', 'operators', 'bool', 'true', function () { return true; });
    B('false', 'operators', 'bool', 'false', function () { return false; });

    /* ---------- variables and lists ---------- */
    B('var', 'data', 'rep', '{name|v}', function (th, a, b) { return this.getVar(th.t, b.args.name); }, { variable: true });
    B('set_var', 'data', 'stack', 'set {var|v|} to {v|s|0}', function (th, a) { this.setVar(th.t, a('var'), a('v')); });
    B('change_var', 'data', 'stack', 'change {var|v|} by {n|n|1}', function (th, a) { const n = a('var'); this.setVar(th.t, n, num(this.getVar(th.t, n)) + num(a('n'))); });
    B('show_var', 'data', 'stack', 'show variable {var|v|}', function (th, a) { setMon(this, th, 'v', a('var'), true); });
    B('hide_var', 'data', 'stack', 'hide variable {var|v|}', function (th, a) { setMon(this, th, 'v', a('var'), false); });
    function setMon(rt, th, kind, name, vis) { const k = kind + ':' + name, m = rt.proj.monitors[k] || (rt.proj.monitors[k] = { kind, name, x: 6, y: 6 + Object.keys(rt.proj.monitors).length * 26 }); m.visible = vis; rt._redraw = true; }
    B('list_val', 'data', 'rep', '{name|l}', function (th, a, b) { return this.getList(th.t, b.args.name).map(str).join(' '); }, { variable: true });
    B('list_add', 'data', 'stack', 'add {item|s|thing} to {list|l|}', function (th, a) { lst(this, th, a('list')).push(a('item')); });
    B('list_delete', 'data', 'stack', 'delete {i|s|1} of {list|l|}', function (th, a) { const l = lst(this, th, a('list')), i = a('i'); if (i === 'all') { l.length = 0; return; } const n = idx(i, l.length); if (n >= 1 && n <= l.length) l.splice(n - 1, 1); });
    B('list_delete_all', 'data', 'stack', 'delete all of {list|l|}', function (th, a) { lst(this, th, a('list')).length = 0; });
    B('list_insert', 'data', 'stack', 'insert {item|s|thing} at {i|s|1} of {list|l|}', function (th, a) { const l = lst(this, th, a('list')), n = idx(a('i'), l.length + 1); if (n >= 1 && n <= l.length + 1) l.splice(n - 1, 0, a('item')); });
    B('list_replace', 'data', 'stack', 'replace item {i|s|1} of {list|l|} with {item|s|thing}', function (th, a) { const l = lst(this, th, a('list')), n = idx(a('i'), l.length); if (n >= 1 && n <= l.length) l[n - 1] = a('item'); });
    B('list_item', 'data', 'rep', 'item {i|s|1} of {list|l|}', function (th, a) { const l = lst(this, th, a('list')), n = idx(a('i'), l.length); return n >= 1 && n <= l.length ? l[n - 1] : ''; });
    B('list_index', 'data', 'rep', 'item # of {item|s|thing} in {list|l|}', function (th, a) { const l = lst(this, th, a('list')), i = l.findIndex((x) => cmp(x, a('item')) === 0); return i + 1; });
    B('list_length', 'data', 'rep', 'length of {list|l|}', function (th, a) { return lst(this, th, a('list')).length; });
    B('list_contains', 'data', 'bool', '{list|l|} contains {item|s|thing} ?', function (th, a) { return lst(this, th, a('list')).some((x) => cmp(x, a('item')) === 0); });
    B('show_list', 'data', 'stack', 'show list {list|l|}', function (th, a) { setMon(this, th, 'l', a('list'), true); });
    B('hide_list', 'data', 'stack', 'hide list {list|l|}', function (th, a) { setMon(this, th, 'l', a('list'), false); });
    B('list_join', 'data', 'rep', 'join all of {list|l|} with {sep|s|,}', function (th, a) { return lst(this, th, a('list')).map(str).join(str(a('sep'))); });
    B('list_split', 'data', 'stack', 'put words of {text|s|a b c} split by {sep|s| } into {list|l|}', function (th, a) { const l = lst(this, th, a('list')); l.length = 0; str(a('text')).split(str(a('sep'))).forEach((x) => l.push(x)); });

    /* ---------- pen ---------- */
    B('pen_clear', 'pen', 'stack', 'erase all', function () { this.clearPen(); });
    B('pen_stamp', 'pen', 'stack', 'stamp', function (th) { this.stamp(th.t); });
    B('pen_down', 'pen', 'stack', 'pen down', function (th) { th.t._pen.down = true; this.penLine(th.t, th.t.x, th.t.y, th.t.x, th.t.y); });
    B('pen_up', 'pen', 'stack', 'pen up', function (th) { th.t._pen.down = false; });
    B('pen_color', 'pen', 'stack', 'set pen color to {c|c|#0fb88a}', function (th, a) { const h = U.hexToHsv(a('c')), p = th.t._pen; p.h = h[0]; p.s = h[1]; p.v = h[2]; });
    const PEN = { color: 'h', saturation: 's', brightness: 'v', transparency: 'a' };
    B('pen_change', 'pen', 'stack', 'change pen {p|m|color|penparam} by {v|n|10}', function (th, a) { const p = th.t._pen, k = PEN[a('p')]; p[k] = k === 'h' ? p[k] + num(a('v')) : clamp(p[k] + num(a('v')), 0, 100); });
    B('pen_set', 'pen', 'stack', 'set pen {p|m|color|penparam} to {v|n|50}', function (th, a) { const p = th.t._pen, k = PEN[a('p')]; p[k] = k === 'h' ? num(a('v')) : clamp(num(a('v')), 0, 100); });
    B('pen_size_change', 'pen', 'stack', 'change pen size by {n|n|1}', function (th, a) { th.t._pen.size = clamp(th.t._pen.size + num(a('n')), 1, 1200); });
    B('pen_size_set', 'pen', 'stack', 'set pen size to {n|n|3}', function (th, a) { th.t._pen.size = clamp(num(a('n')), 1, 1200); });

    /* ---------- my blocks ---------- */
    B('proc_def', 'myblocks', 'hat', 'define', null, { special: true });
    B('proc_call', 'myblocks', 'stack', 'custom', function* (th, a, b) {
        const proc = this.proj.procs[b.procId]; if (!proc) return;
        const hat = findDef(this, b.procId); if (!hat) return;
        const vals = {}; proc.params.forEach((p) => { vals[p.name] = a(p.name); });
        if (th.frames.length > 400) throw new Error('A custom block called itself too many times!');
        th.frames.push({ vals }); if (proc.warp) th.warp++;
        let out = '';
        try { yield* this.chain(hat.next, th); } catch (e) { if (e instanceof Ret) out = e.v; else throw e; } finally { th.frames.pop(); if (proc.warp) th.warp--; }
        return out;
    }, { special: true });
    B('arg', 'myblocks', 'rep', '{name|v}', function (th, a, b) { const f = th.frames[th.frames.length - 1]; return f && f.vals && b.args.name in f.vals ? f.vals[b.args.name] : 0; }, { variable: true });
    function findDef(rt, id) {
        rt._defs = rt._defs || {};
        const c = rt._defs[id]; if (c && rt.targets.some((t) => t.scripts.some((s) => s.b === c))) return c;
        for (const t of rt.targets) for (const s of t.scripts) if (s.b && s.b.op === 'proc_def' && s.b.procId === id) { rt._defs[id] = s.b; return s.b; }
        return null;
    }
    R.prototype.ops = OPS;
    // the "{c|...}" thread-end signal must also end a thread that is returning
    const gen0 = R.prototype._gen;
    R.prototype._gen = function* (th, block) { try { yield* this.chain(block, th); } catch (e) { if (e !== U.STOP && !(e instanceof Ret)) { th.dead = true; this.onError(e, th); } } th.dead = true; };

    /* ---------- menus ---------- */
    const KEYS = ['space', 'up arrow', 'down arrow', 'right arrow', 'left arrow', 'enter', 'any'].concat('abcdefghijklmnopqrstuvwxyz0123456789'.split(''));
    const lab = (arr) => arr.map((x) => [x, x]);
    const MENUS = {
        key: () => lab(KEYS), effect: () => lab(['color', 'brightness', 'ghost', 'saturation', 'grayscale', 'blur', 'invert']), rotstyle: () => lab(['left-right', 'all around', "don't rotate"]),
        stopopt: () => lab(['all', 'this script', 'other scripts in sprite']), mathop: () => lab(['abs', 'floor', 'ceiling', 'sqrt', 'sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'ln', 'log', 'e ^', '10 ^']),
        timeunit: () => lab(['year', 'month', 'date', 'day of week', 'hour', 'minute', 'second']), drag: () => lab(['draggable', 'not draggable']), layer: () => lab(['front', 'back']), fwdback: () => lab(['forward', 'backward']),
        numname: () => lab(['number', 'name']), gtwhat: () => lab(['timer']), penparam: () => lab(['color', 'saturation', 'brightness', 'transparency']), case: () => lab(['uppercase', 'lowercase']),
        goto: (c) => [['_random_', 'random position'], ['_mouse_', 'mouse-pointer']].concat(c.sprites.filter((s) => s !== c.target).map((s) => [s, s])),
        touch: (c) => [['_mouse_', 'mouse-pointer'], ['_edge_', 'edge']].concat(c.sprites.filter((s) => s !== c.target).map((s) => [s, s])),
        clonetarget: (c) => [['_myself_', 'myself']].concat(c.sprites.filter((s) => s !== c.target).map((s) => [s, s])),
        attrtarget: (c) => [['_stage_', 'Stage']].concat(c.sprites.map((s) => [s, s])),
        attrs: (c) => (c.target && c.target.isStage ? lab(['backdrop #', 'backdrop name', 'volume']) : lab(['x position', 'y position', 'direction', 'costume #', 'costume name', 'size', 'volume'])),
        costume: (c) => (c.target ? c.target.costumes.map((x) => [x.name, x.name]) : []).concat(c.target && !c.target.isStage ? [['next costume', 'next costume'], ['previous costume', 'previous costume']] : []),
        backdrop: (c) => c.backdrops.map((x) => [x, x]).concat([['next backdrop', 'next backdrop'], ['previous backdrop', 'previous backdrop']]),
        sound: (c) => (c.target ? c.target.sounds.map((x) => [x.name, x.name]) : []),
        broadcast: (c) => c.messages.map((x) => [x, x]).concat([['__new__', 'New message...']]),
        v: (c) => c.vars.map((x) => [x, x]), l: (c) => c.lists.map((x) => [x, x])
    };
    // "{x|m|default|menu}" for the stage's own costumes ("backdrop") accepts "next backdrop" too: handled by findCostume
    /* ---------- palette ---------- */
    const PALETTE = {
        motion: ['move', 'turn_r', 'turn_l', '--', 'goto', 'goto_xy', 'glide_to', 'glide', '--', 'point_dir', 'point_towards', '--', 'change_x', 'set_x', 'change_y', 'set_y', '--', 'bounce', 'rotstyle', '--', 'x_pos', 'y_pos', 'direction'],
        looks: ['say_for', 'say', 'think_for', 'think', '--', 'switch_costume', 'next_costume', 'switch_backdrop', 'next_backdrop', '--', 'change_size', 'set_size', '--', 'change_effect', 'set_effect', 'clear_effects', '--', 'show', 'hide', '--', 'goto_layer', 'move_layers', '--', 'costume_val', 'backdrop_val', 'size_val'],
        sound: ['play_sound_until', 'start_sound', 'stop_sounds', '--', 'play_note', 'rest', '--', 'change_volume', 'set_volume', 'volume_val', '--', 'set_tempo', 'change_tempo', 'tempo_val'],
        events: ['when_flag', 'when_key', 'when_clicked', 'when_stage_clicked', 'when_backdrop', 'when_gt', '--', 'when_broadcast', 'broadcast', 'broadcast_wait'],
        control: ['wait', '--', 'repeat', 'forever', 'for_each', '--', 'if', 'if_else', 'wait_until', 'repeat_until', 'while', '--', 'stop', '--', 'when_clone', 'create_clone', 'delete_clone'],
        sensing: ['touching', 'touching_color', 'distance', '--', 'ask', 'answer', '--', 'key_pressed', 'mouse_down', 'mouse_x', 'mouse_y', 'set_drag', '--', 'timer_val', 'reset_timer', '--', 'attr_of', 'current', 'days_since'],
        operators: ['add', 'sub', 'mul', 'div', '--', 'random', '--', 'gt', 'lt', 'eq', 'gte', 'lte', 'neq', '--', 'and', 'or', 'not', '--', 'join', 'letter_of', 'length_of', 'contains', 'replace', 'casechange', 'unicode_of', '--', 'mod', 'round', 'mathop', 'power', 'is_number', '--', 'true', 'false'],
        data: ['@makevar', '@vars', 'set_var', 'change_var', 'show_var', 'hide_var', '--', '@makelist', '@lists', 'list_add', 'list_delete', 'list_delete_all', 'list_insert', 'list_replace', 'list_item', 'list_index', 'list_length', 'list_contains', 'list_join', 'list_split', 'show_list', 'hide_list'],
        pen: ['pen_clear', 'pen_stamp', 'pen_down', 'pen_up', '--', 'pen_color', 'pen_change', 'pen_set', '--', 'pen_size_change', 'pen_size_set'],
        myblocks: ['@makeblock', '@procs', 'return']
    };
    const ORDER = ['motion', 'looks', 'sound', 'events', 'control', 'sensing', 'operators', 'pen', 'data', 'myblocks'];
    function parseSpec(spec) {
        const out = []; let last = 0, m; const re = /\{([^}]*)\}/g;
        while ((m = re.exec(spec))) { if (m.index > last) out.push({ t: 'text', v: spec.slice(last, m.index) }); const p = m[1].split('|'); out.push({ t: 'in', name: p[0], type: p[1] || 's', def: p[2] === undefined ? '' : p[2], menu: p[3] || null }); last = re.lastIndex; }
        if (last < spec.length) out.push({ t: 'text', v: spec.slice(last) });
        return out;
    }
    for (const k in OPS) OPS[k].parts = parseSpec(OPS[k].spec);
    global.TidepoolBlocks = { OPS, CATS, MENUS, PALETTE, ORDER, parseSpec, Ret, B, EXTS: [] };
})(typeof window !== 'undefined' ? window : globalThis);
