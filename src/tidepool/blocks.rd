# radix: js
# Tidepool blocks: every block's look (spec), its category and what it does when it runs.
# A block in a project is { op, args: { name: value | block }, next: block, subs: { sub: block, sub2: block } } (plus id).
# A spec such as "move {steps|n|10} steps" has slots written {name|type|default|menu}:
# n number, s text, b true/false socket, c color, m drop-down menu (the 4th part names the menu), v variable name, l list name.
def fn_global_v6v3(global_):
    use strict
    R = global_.TidepoolRuntime
    U = R.util
    num = U.num
    str = U.str
    bool = U.bool
    cmp = U.cmp
    clamp = U.clamp
    OPS = {}
    CATS = {"motion": {"name": "Motion", "color": "#3f8cf3", "icon": "move"}, "looks": {"name": "Looks", "color": "#8f6bff", "icon": "eye"}, "sound": {"name": "Sound", "color": "#d65bd0", "icon": "sound"}, "events": {"name": "Events", "color": "#f2a516", "icon": "flag"}, "control": {"name": "Control", "color": "#ee8a2e", "icon": "loop"}, "sensing": {"name": "Sensing", "color": "#21b5d6", "icon": "search"}, "operators": {"name": "Operators", "color": "#35bf6e", "icon": "calc"}, "data": {"name": "Variables", "color": "#ff7a45", "icon": "var"}, "pen": {"name": "Pen", "color": "#0fb88a", "icon": "pen"}, "myblocks": {"name": "My Blocks", "color": "#e8507c", "icon": "puzzle"}}
    # kind: hat (starts a script), stack, c (holds blocks inside), cap (nothing can follow), rep (round reporter), bool (true/false reporter)
    def B(op, cat, kind, spec, run, extra):
        OPS[op] = Object.assign({"op": op, "cat": cat, "kind": kind, "spec": spec, "run": run}, extra or {})
    def rad(d):
        return d * Math.PI / 180
    def sprOf(rt, th, name):
        name = String(name)
        if name == "_myself_":
            return th.t
        if name == "_stage_":
            return rt.stage()
        return rt.byName(name)
    def pointOf(rt, th, to):
        to = String(to)
        if to == "_mouse_":
            return [rt.mouse.x, rt.mouse.y]
        if to == "_random_":
            return [Math.round(Math.random() * 480 - 240), Math.round(Math.random() * 360 - 180)]
        s = rt.byName(to)
        return [s.x, s.y] if s else None
    def lst(rt, th, n):
        return rt.getList(th.t, str(n))
    def idx(i, len):
        if i == "last":
            return len
        if i == "random" or i == "any":
            return Math.floor(Math.random() * len) + 1
        n = Math.floor(num(i))
        return n
    # ---------- motion ----------
    @function
    def b_fn_th(th, a):
        t = th.t
        s = num(a("steps"))
        r = rad(90 - t.dir)
        this.moveTo(t, t.x + Math.cos(r) * s, t.y + Math.sin(r) * s)
    B("move", "motion", "stack", "move {steps|n|10} steps", b_fn_th)
    @function
    def b_fn_th_2(th, a):
        th.t.dir = U.wrapDir(th.t.dir + num(a("deg")))
        this._redraw = True
    B("turn_r", "motion", "stack", "turn right {deg|n|15} degrees", b_fn_th_2)
    @function
    def b_fn_th_3(th, a):
        th.t.dir = U.wrapDir(th.t.dir - num(a("deg")))
        this._redraw = True
    B("turn_l", "motion", "stack", "turn left {deg|n|15} degrees", b_fn_th_3)
    @function
    def b_fn_th_4(th, a):
        this.moveTo(th.t, a("x"), a("y"))
    B("goto_xy", "motion", "stack", "go to x: {x|n|0} y: {y|n|0}", b_fn_th_4)
    @function
    def b_fn_th_5(th, a):
        p = pointOf(this, th, a("to"))
        if p:
            this.moveTo(th.t, p[0], p[1])
    B("goto", "motion", "stack", "go to {to|m|_random_|goto}", b_fn_th_5)
    @function
    def b_fn_th_6(th, a):
        yield from glide(this, th, num(a("secs")), num(a("x")), num(a("y")))
    B("glide", "motion", "stack", "glide {secs|n|1} secs to x: {x|n|0} y: {y|n|0}", b_fn_th_6)
    @function
    def b_fn_th_7(th, a):
        p = pointOf(this, th, a("to"))
        if p:
            yield from glide(this, th, num(a("secs")), p[0], p[1])
    B("glide_to", "motion", "stack", "glide {secs|n|1} secs to {to|m|_random_|goto}", b_fn_th_7)
    def glide(rt, th, secs, x, y):
        t = th.t
        x0 = t.x
        y0 = t.y
        t0 = performance.now()
        ms = Math.max(0, secs) * 1000
        if ms < 1:
            rt.moveTo(t, x, y)
            return
        cfor ; ; :
            const k = Math.min(1, (performance.now() - t0) / ms)
            rt.moveTo(t, x0 + (x - x0) * k, y0 + (y - y0) * k)
            if k >= 1:
                return
            yield from rt.tickYield(th)
            if th.dead:
                return
    @function
    def b_fn_th_8(th, a):
        th.t.dir = U.wrapDir(num(a("dir")))
        this._redraw = True
    B("point_dir", "motion", "stack", "point in direction {dir|n|90}", b_fn_th_8)
    @function
    def b_fn_th_9(th, a):
        p = pointOf(this, th, a("to"))
        if not p:
            return
        th.t.dir = U.wrapDir(90 - Math.atan2(p[1] - th.t.y, p[0] - th.t.x) * 180 / Math.PI)
        this._redraw = True
    B("point_towards", "motion", "stack", "point towards {to|m|_mouse_|goto}", b_fn_th_9)
    @function
    def b_fn_th_10(th, a):
        this.moveTo(th.t, th.t.x + num(a("n")), th.t.y)
    B("change_x", "motion", "stack", "change x by {n|n|10}", b_fn_th_10)
    @function
    def b_fn_th_11(th, a):
        this.moveTo(th.t, num(a("n")), th.t.y)
    B("set_x", "motion", "stack", "set x to {n|n|0}", b_fn_th_11)
    @function
    def b_fn_th_12(th, a):
        this.moveTo(th.t, th.t.x, th.t.y + num(a("n")))
    B("change_y", "motion", "stack", "change y by {n|n|10}", b_fn_th_12)
    @function
    def b_fn_th_13(th, a):
        this.moveTo(th.t, th.t.x, num(a("n")))
    B("set_y", "motion", "stack", "set y to {n|n|0}", b_fn_th_13)
    @function
    def b_fn_th_14(th):
        this.bounce(th.t)
    B("bounce", "motion", "stack", "if on edge, bounce", b_fn_th_14)
    @function
    def b_fn_th_15(th, a):
        s = a("style")
        th.t.rot = "all" if s == "all around" else ("lr" if s == "left-right" else "none")
        this._redraw = True
    B("rotstyle", "motion", "stack", "set rotation style {style|m|left-right|rotstyle}", b_fn_th_15)
    def b_fn_th_16(th):
        return Math.round(th.t.x * 100) / 100
    B("x_pos", "motion", "rep", "x position", b_fn_th_16)
    def b_fn_th_17(th):
        return Math.round(th.t.y * 100) / 100
    B("y_pos", "motion", "rep", "y position", b_fn_th_17)
    def b_fn_th_18(th):
        return Math.round(th.t.dir * 100) / 100
    B("direction", "motion", "rep", "direction", b_fn_th_18)
    # ---------- looks ----------
    def say(th, text, think, secs):
        th.t._say = None if String(text) == "" else {"text": str(text), "think": think, "until": performance.now() + secs * 1000 if secs else 0}
    @function
    def b_fn_th_19(th, a):
        say(th, a("text"), False)
        this._redraw = True
    B("say", "looks", "stack", "say {text|s|Hello!}", b_fn_th_19)
    @function
    def b_fn_th_20(th, a):
        s = num(a("secs"))
        say(th, a("text"), False, s)
        me = th.t._say
        yield from this.wait(th, s * 1000)
        if th.t._say == me:
            th.t._say = None
    B("say_for", "looks", "stack", "say {text|s|Hello!} for {secs|n|2} seconds", b_fn_th_20)
    @function
    def b_fn_th_21(th, a):
        say(th, a("text"), True)
        this._redraw = True
    B("think", "looks", "stack", "think {text|s|Hmm...}", b_fn_th_21)
    @function
    def b_fn_th_22(th, a):
        s = num(a("secs"))
        say(th, a("text"), True, s)
        me = th.t._say
        yield from this.wait(th, s * 1000)
        if th.t._say == me:
            th.t._say = None
    B("think_for", "looks", "stack", "think {text|s|Hmm...} for {secs|n|2} seconds", b_fn_th_22)
    def findCostume(t, v):
        def any_c(c):
            return c.name == String(v)
        if typeof(v) == "number" or U.isNumLike(v) and not t.costumes.some(any_c):
            return Math.round(num(v)) - 1
        def find_index_c(c):
            return c.name == String(v)
        i = t.costumes.findIndex(find_index_c)
        if i >= 0:
            return i
        s = String(v)
        if s == "next costume":
            return t.cur + 1
        if s == "previous costume":
            return t.cur - 1
        return None
    @function
    def b_fn_th_23(th, a):
        i = findCostume(th.t, a("c"))
        if i != None and th.t.costumes.length:
            th.t.cur = (i % th.t.costumes.length + th.t.costumes.length) % th.t.costumes.length
            this._redraw = True
    B("switch_costume", "looks", "stack", "switch costume to {c|m||costume}", b_fn_th_23)
    @function
    def b_fn_th_24(th):
        n = th.t.costumes.length
        if n:
            th.t.cur = (th.t.cur + 1) % n
        this._redraw = True
    B("next_costume", "looks", "stack", "next costume", b_fn_th_24)
    def setBackdrop(rt, v):
        st = rt.stage()
        i = findCostume(st, v)
        if i == None or not st.costumes.length:
            return
        n = (i % st.costumes.length + st.costumes.length) % st.costumes.length
        changed = n != st.cur
        st.cur = n
        rt._redraw = True
        name = st.costumes[n].name
        def start_hats_fn_h(h):
            return h.args.b == name
        return rt.startHats("when_backdrop", start_hats_fn_h) if changed else []
    @function
    def b_fn_th_25(th, a):
        setBackdrop(this, a("b"))
    B("switch_backdrop", "looks", "stack", "switch backdrop to {b|m||backdrop}", b_fn_th_25)
    @function
    def b_fn():
        st = this.stage()
        setBackdrop(this, st.cur + 2)
    B("next_backdrop", "looks", "stack", "next backdrop", b_fn)
    @function
    def b_fn_th_26(th, a):
        th.t.size = clamp(th.t.size + num(a("n")), 5, 540)
        this._redraw = True
    B("change_size", "looks", "stack", "change size by {n|n|10}", b_fn_th_26)
    @function
    def b_fn_th_27(th, a):
        th.t.size = clamp(num(a("n")), 5, 540)
        this._redraw = True
    B("set_size", "looks", "stack", "set size to {n|n|100} %", b_fn_th_27)
    @function
    def b_fn_th_28(th, a):
        f = th.t._fx
        f[a("fx")] = num(f[a("fx")]) + num(a("v"))
        this._redraw = True
    B("change_effect", "looks", "stack", "change {fx|m|color|effect} effect by {v|n|25}", b_fn_th_28)
    @function
    def b_fn_th_29(th, a):
        th.t._fx[a("fx")] = num(a("v"))
        this._redraw = True
    B("set_effect", "looks", "stack", "set {fx|m|color|effect} effect to {v|n|0}", b_fn_th_29)
    @function
    def b_fn_th_30(th):
        th.t._fx = {}
        this._redraw = True
    B("clear_effects", "looks", "stack", "clear graphic effects", b_fn_th_30)
    @function
    def b_fn_th_31(th):
        th.t.visible = True
        this._redraw = True
    B("show", "looks", "stack", "show", b_fn_th_31)
    @function
    def b_fn_th_32(th):
        th.t.visible = False
        this._redraw = True
    B("hide", "looks", "stack", "hide", b_fn_th_32)
    @function
    def b_fn_th_33(th, a):
        def keep_q(q):
            return not q.isStage
        def map_q(q):
            return q.layer
        ls = this.targets.filter(keep_q).map(map_q)
        th.t.layer = Math.min(*ls) - 1 if a("where") == "back" else Math.max(*ls) + 1
        this._redraw = True
    B("goto_layer", "looks", "stack", "go to {where|m|front|layer} layer", b_fn_th_33)
    @function
    def b_fn_th_34(th, a):
        def keep_q_2(q):
            return not q.isStage
        def compare_p(p, q):
            return p.layer - q.layer
        list = this.targets.filter(keep_q_2).sort(compare_p)
        i = list.indexOf(th.t)
        n = Math.round(num(a("n"))) * (1 if a("dir") == "forward" else -1)
        list.splice(i, 1)
        list.splice(clamp(i + n, 0, list.length), 0, th.t)
        def each_q(q, k):
            q.layer = k
        list.forEach(each_q)
        this._redraw = True
    B("move_layers", "looks", "stack", "go {dir|m|backward|fwdback} {n|n|1} layers", b_fn_th_34)
    @function
    def b_fn_th_35(th, a):
        c = this.costume(th.t)
        return (c.name if c else "") if a("what") == "name" else th.t.cur + 1
    B("costume_val", "looks", "rep", "costume {what|m|number|numname}", b_fn_th_35)
    @function
    def b_fn_th_36(th, a):
        st = this.stage()
        c = this.costume(st)
        return (c.name if c else "") if a("what") == "name" else st.cur + 1
    B("backdrop_val", "looks", "rep", "backdrop {what|m|number|numname}", b_fn_th_36)
    def b_fn_th_37(th):
        return Math.round(th.t.size)
    B("size_val", "looks", "rep", "size", b_fn_th_37)
    # ---------- sound ----------
    def findSound(t, rt, v):
        all = t.sounds
        def find_index_s(s):
            return s.name == String(v)
        i = all.findIndex(find_index_s)
        if i < 0 and U.isNumLike(v):
            i = Math.round(num(v)) - 1
        return all[i] or None
    @function
    def b_fn_th_38(th, a):
        s = findSound(th.t, this, a("s"))
        if not s:
            return
        let buf
        try:
            buf = yield from wait2(this, th, this.soundBuffer(s))
        except Exception as e:
            return
        if not buf:
            return
        src = this.playBuffer(buf, th.t)
        if not src:
            return
        done = False
        def on_ended():
            done = True
        src.addEventListener("ended", on_ended)
        while not done and not th.dead:
            yield from this.tickYield(th)
    B("play_sound_until", "sound", "stack", "play sound {s|m||sound} until done", b_fn_th_38)
    def wait2(rt, th, promise):
        let res
        let err
        fin = False
        def then_v(v):
            res = v
            fin = True
        def then_e(e):
            err = e
            fin = True
        promise.then(then_v, then_e)
        while not fin and not th.dead:
            yield
        if err:
            raise err
        return res
    @function
    def b_fn_th_39(th, a):
        s = findSound(th.t, this, a("s"))
        if not s:
            return
        def then_b(b):
            this.playBuffer(b, th.t)
        def then_2():
            pass
        this.soundBuffer(s).then(then_b, then_2)
    B("start_sound", "sound", "stack", "start sound {s|m||sound}", b_fn_th_39)
    @function
    def b_fn_2():
        this.stopSounds()
    B("stop_sounds", "sound", "stack", "stop all sounds", b_fn_2)
    def b_fn_th_40(th, a):
        th.t.volume = clamp(th.t.volume + num(a("n")), 0, 100)
    B("change_volume", "sound", "stack", "change volume by {n|n|-10}", b_fn_th_40)
    def b_fn_th_41(th, a):
        th.t.volume = clamp(num(a("n")), 0, 100)
    B("set_volume", "sound", "stack", "set volume to {n|n|100} %", b_fn_th_41)
    def b_fn_th_42(th):
        return Math.round(th.t.volume)
    B("volume_val", "sound", "rep", "volume", b_fn_th_42)
    @function
    def b_fn_th_43(th, a):
        secs = num(a("beats")) * 60 / this.tempo
        this.tone(440 * Math.pow(2, (num(a("note")) - 69) / 12), secs, th.t)
        yield from this.wait(th, secs * 1000)
    B("play_note", "sound", "stack", "play note {note|n|60} for {beats|n|0.5} beats", b_fn_th_43)
    @function
    def b_fn_th_44(th, a):
        yield from this.wait(th, num(a("beats")) * 60 / this.tempo * 1000)
    B("rest", "sound", "stack", "rest for {beats|n|0.25} beats", b_fn_th_44)
    @function
    def b_fn_th_45(th, a):
        this.tempo = clamp(num(a("n")), 20, 500)
    B("set_tempo", "sound", "stack", "set tempo to {n|n|60} bpm", b_fn_th_45)
    @function
    def b_fn_th_46(th, a):
        this.tempo = clamp(this.tempo + num(a("n")), 20, 500)
    B("change_tempo", "sound", "stack", "change tempo by {n|n|20}", b_fn_th_46)
    @function
    def b_fn_3():
        return this.tempo
    B("tempo_val", "sound", "rep", "tempo", b_fn_3)
    # ---------- events ----------
    B("when_flag", "events", "hat", "when flag clicked", None)
    B("when_key", "events", "hat", "when {key|m|space|key} key pressed", None)
    B("when_clicked", "events", "hat", "when this sprite clicked", None)
    B("when_stage_clicked", "events", "hat", "when stage clicked", None)
    B("when_backdrop", "events", "hat", "when backdrop switches to {b|m||backdrop}", None)
    B("when_gt", "events", "hat", "when {what|m|timer|gtwhat} > {n|n|10}", None)
    B("when_broadcast", "events", "hat", "when I receive {msg|m|message1|broadcast}", None)
    @function
    def b_fn_th_47(th, a):
        this.broadcast(a("msg"))
    B("broadcast", "events", "stack", "broadcast {msg|m|message1|broadcast}", b_fn_th_47)
    @function
    def b_fn_th_48(th, a):
        ts = this.broadcast(a("msg"))
        yield
        def any_x(x):
            return not x.dead
        while ts.some(any_x) and not th.dead:
            yield from this.tickYield(th)
    B("broadcast_wait", "events", "stack", "broadcast {msg|m|message1|broadcast} and wait", b_fn_th_48)
    # ---------- control ----------
    @function
    def b_fn_th_49(th, a):
        yield from this.wait(th, num(a("secs")) * 1000)
    B("wait", "control", "stack", "wait {secs|n|1} seconds", b_fn_th_49)
    @function
    def b_fn_th_50(th, a, b):
        n = Math.round(num(a("n")))
        cfor let i = 0; i < n and not th.dead; i += 1:
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("repeat", "control", "c", "repeat {n|n|10}", b_fn_th_50)
    @function
    def b_fn_th_51(th, a, b):
        cfor ; ; :
            if th.dead:
                return
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("forever", "control", "c", "forever", b_fn_th_51, {"cap": True})
    @function
    def b_fn_th_52(th, a, b):
        if bool(a("cond")):
            yield from this.chain(b.subs and b.subs.sub, th)
    B("if", "control", "c", "if {cond|b} then", b_fn_th_52)
    @function
    def b_fn_th_53(th, a, b):
        if bool(a("cond")):
            yield from this.chain(b.subs and b.subs.sub, th)
        else:
            yield from this.chain(b.subs and b.subs.sub2, th)
    B("if_else", "control", "c", "if {cond|b} then", b_fn_th_53, {"else": True})
    @function
    def b_fn_th_54(th, a):
        while not bool(a("cond")) and not th.dead:
            yield from this.tickYield(th)
    B("wait_until", "control", "stack", "wait until {cond|b}", b_fn_th_54)
    @function
    def b_fn_th_55(th, a, b):
        while not bool(a("cond")) and not th.dead:
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("repeat_until", "control", "c", "repeat until {cond|b}", b_fn_th_55)
    @function
    def b_fn_th_56(th, a, b):
        while bool(a("cond")) and not th.dead:
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("while", "control", "c", "while {cond|b}", b_fn_th_56)
    @function
    def b_fn_th_57(th, a, b):
        n = Math.round(num(a("n")))
        name = a("var")
        cfor let i = 1; i <= n and not th.dead; i += 1:
            this.setVar(th.t, name, i)
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("for_each", "control", "c", "for each {var|v|i} in {n|n|10}", b_fn_th_57)
    @function
    def b_fn_th_58(th, a):
        w = a("what")
        if w == "all":
            keep = th
            this.stopThreads()
            keep.dead = True
            this.stopSounds()
            this.cloneCount = 0
            def keep_t(t):
                return not t._clone
            this.targets = this.targets.filter(keep_t)
            this.proj.targets = this.targets
        elif w == "this script":
            raise U.STOP
        else:
            for x in this.threads:
                if x != th and x.t == th.t:
                    x.dead = True
        raise U.STOP
    B("stop", "control", "cap", "stop {what|m|all|stopopt}", b_fn_th_58)
    B("when_clone", "control", "hat", "when I start as a clone", None)
    @function
    def b_fn_th_59(th, a):
        t = sprOf(this, th, a("of"))
        if t:
            this.cloneOf(t)
    B("create_clone", "control", "stack", "create clone of {of|m|_myself_|clonetarget}", b_fn_th_59)
    @function
    def b_fn_th_60(th):
        if th.t._clone:
            this.deleteClone(th.t)
            raise U.STOP
    B("delete_clone", "control", "cap", "delete this clone", b_fn_th_60)
    def b_fn_th_61(th, a):
        raise new Ret(a("v"))
    B("return", "control", "cap", "return {v|s|0}", b_fn_th_61)
    @function
    def Ret(v):
        this.v = v
    # ---------- sensing ----------
    @function
    def b_fn_th_62(th, a):
        w = String(a("what"))
        t = th.t
        if w == "_mouse_":
            return this.touchingPoint(t, this.mouse.x, this.mouse.y)
        if w == "_edge_":
            return this.edgeTouch(t)
        def any_o(o):
            return o != t and not o.isStage and o.name == w and (not t._clone or o != t._orig) and this.touchingTarget(t, o)
        return this.targets.some(any_o)
    B("touching", "sensing", "bool", "touching {what|m|_mouse_|touch}?", b_fn_th_62)
    @function
    def b_fn_th_63(th, a):
        return this.touchingColor(th.t, a("color"))
    B("touching_color", "sensing", "bool", "touching color {color|c|#ff0000}?", b_fn_th_63)
    @function
    def b_fn_th_64(th, a):
        p = pointOf(this, th, a("to"))
        return Math.hypot(p[0] - th.t.x, p[1] - th.t.y) if p else 10000
    B("distance", "sensing", "rep", "distance to {to|m|_mouse_|goto}", b_fn_th_64)
    @function
    def b_fn_th_65(th, a):
        done = False
        def then_3():
            done = True
        this.askAndWait(th, a("q")).then(then_3)
        while not done and not th.dead:
            yield
    B("ask", "sensing", "stack", "ask {q|s|What is your name?} and wait", b_fn_th_65)
    @function
    def b_fn_4():
        return this.answer
    B("answer", "sensing", "rep", "answer", b_fn_4)
    @function
    def b_fn_th_66(th, a):
        return this.keyPressed(a("key"))
    B("key_pressed", "sensing", "bool", "key {key|m|space|key} pressed?", b_fn_th_66)
    @function
    def b_fn_5():
        return this.mouse.down
    B("mouse_down", "sensing", "bool", "mouse down?", b_fn_5)
    @function
    def b_fn_6():
        return this.mouse.x
    B("mouse_x", "sensing", "rep", "mouse x", b_fn_6)
    @function
    def b_fn_7():
        return this.mouse.y
    B("mouse_y", "sensing", "rep", "mouse y", b_fn_7)
    def b_fn_th_67(th, a):
        th.t.drag = a("mode") == "draggable"
    B("set_drag", "sensing", "stack", "set drag mode {mode|m|draggable|drag}", b_fn_th_67)
    @function
    def b_fn_8():
        return Math.round(this.timer() * 1000) / 1000
    B("timer_val", "sensing", "rep", "timer", b_fn_8)
    @function
    def b_fn_9():
        this.timerStart = Date.now()
    B("reset_timer", "sensing", "stack", "reset timer", b_fn_9)
    @function
    def b_fn_th_68(th, a):
        t = sprOf(this, th, a("of"))
        if not t:
            return 0
        p = String(a("prop"))
        if p == "x position":
            return t.x
        if p == "y position":
            return t.y
        if p == "direction":
            return t.dir
        if p == "costume #":
            return t.cur + 1
        if p == "costume name" or p == "backdrop name":
            c = this.costume(t)
            return c.name if c else ""
        if p == "backdrop #":
            return t.cur + 1
        if p == "size":
            return t.size
        if p == "volume":
            return t.volume
        return t.vars[p] if t.vars and p in t.vars else (this.proj.vars[p] if this.proj.vars[p] != None and t.isStage else 0)
    B("attr_of", "sensing", "rep", "{prop|m|x position|attrs} of {of|m|_stage_|attrtarget}", b_fn_th_68)
    def b_fn_th_69(th, a):
        d = Date()
        u = a("unit")
        return d.getFullYear() if u == "year" else (d.getMonth() + 1 if u == "month" else (d.getDate() if u == "date" else (d.getDay() + 1 if u == "day of week" else (d.getHours() if u == "hour" else (d.getMinutes() if u == "minute" else d.getSeconds())))))
    B("current", "sensing", "rep", "current {unit|m|year|timeunit}", b_fn_th_69)
    def b_fn_10():
        return (Date.now() - Date.UTC(2000, 0, 1)) / 864e5
    B("days_since", "sensing", "rep", "days since 2000", b_fn_10)
    # ---------- operators ----------
    def b_fn_th_70(th, a):
        return num(a("a")) + num(a("b"))
    B("add", "operators", "rep", "{a|n|} + {b|n|}", b_fn_th_70)
    def b_fn_th_71(th, a):
        return num(a("a")) - num(a("b"))
    B("sub", "operators", "rep", "{a|n|} - {b|n|}", b_fn_th_71)
    def b_fn_th_72(th, a):
        return num(a("a")) * num(a("b"))
    B("mul", "operators", "rep", "{a|n|} * {b|n|}", b_fn_th_72)
    def b_fn_th_73(th, a):
        return num(a("a")) / num(a("b"))
    B("div", "operators", "rep", "{a|n|} / {b|n|}", b_fn_th_73)
    def b_fn_th_74(th, a):
        x = num(a("from"))
        y = num(a("to"))
        if x > y:
            t = x
            x = y
            y = t
        return x + Math.floor(Math.random() * (y - x + 1)) if Number.isInteger(x) and Number.isInteger(y) else x + Math.random() * (y - x)
    B("random", "operators", "rep", "pick random {from|n|1} to {to|n|10}", b_fn_th_74)
    def b_fn_th_75(th, a):
        return cmp(a("a"), a("b")) > 0
    B("gt", "operators", "bool", "{a|s|} > {b|s|50}", b_fn_th_75)
    def b_fn_th_76(th, a):
        return cmp(a("a"), a("b")) < 0
    B("lt", "operators", "bool", "{a|s|} < {b|s|50}", b_fn_th_76)
    def b_fn_th_77(th, a):
        return cmp(a("a"), a("b")) == 0
    B("eq", "operators", "bool", "{a|s|} = {b|s|50}", b_fn_th_77)
    def b_fn_th_78(th, a):
        return cmp(a("a"), a("b")) >= 0
    B("gte", "operators", "bool", "{a|s|} >= {b|s|50}", b_fn_th_78)
    def b_fn_th_79(th, a):
        return cmp(a("a"), a("b")) <= 0
    B("lte", "operators", "bool", "{a|s|} <= {b|s|50}", b_fn_th_79)
    def b_fn_th_80(th, a):
        return cmp(a("a"), a("b")) != 0
    B("neq", "operators", "bool", "{a|s|} != {b|s|50}", b_fn_th_80)
    def b_fn_th_81(th, a):
        return bool(a("a")) and bool(a("b"))
    B("and", "operators", "bool", "{a|b} and {b|b}", b_fn_th_81)
    def b_fn_th_82(th, a):
        return bool(a("a")) or bool(a("b"))
    B("or", "operators", "bool", "{a|b} or {b|b}", b_fn_th_82)
    def b_fn_th_83(th, a):
        return not bool(a("a"))
    B("not", "operators", "bool", "not {a|b}", b_fn_th_83)
    def b_fn_th_84(th, a):
        return str(a("a")) + str(a("b"))
    B("join", "operators", "rep", "join {a|s|apple } {b|s|banana}", b_fn_th_84)
    def b_fn_th_85(th, a):
        return str(a("s")).charAt(Math.floor(num(a("n"))) - 1)
    B("letter_of", "operators", "rep", "letter {n|n|1} of {s|s|apple}", b_fn_th_85)
    def b_fn_th_86(th, a):
        return str(a("s")).length
    B("length_of", "operators", "rep", "length of {s|s|apple}", b_fn_th_86)
    def b_fn_th_87(th, a):
        return str(a("a")).toLowerCase().includes(str(a("b")).toLowerCase())
    B("contains", "operators", "bool", "{a|s|apple} contains {b|s|a} ?", b_fn_th_87)
    def b_fn_th_88(th, a):
        x = num(a("a"))
        y = num(a("b"))
        if not y:
            return NaN
        r = x % y
        return r + y if r * y < 0 else r
    B("mod", "operators", "rep", "{a|n|} mod {b|n|}", b_fn_th_88)
    def b_fn_th_89(th, a):
        return Math.round(num(a("a")))
    B("round", "operators", "rep", "round {a|n|}", b_fn_th_89)
    def b_fn_th_90(th, a):
        x = num(a("n"))
        switch a("op"):
            case "abs":
                return Math.abs(x)
            case "floor":
                return Math.floor(x)
            case "ceiling":
                return Math.ceil(x)
            case "sqrt":
                return Math.sqrt(x)
            case "sin":
                return Math.round(Math.sin(rad(x)) * 1e10) / 1e10
            case "cos":
                return Math.round(Math.cos(rad(x)) * 1e10) / 1e10
            case "tan":
                return Math.tan(rad(x))
            case "asin":
                return Math.asin(x) * 180 / Math.PI
            case "acos":
                return Math.acos(x) * 180 / Math.PI
            case "atan":
                return Math.atan(x) * 180 / Math.PI
            case "ln":
                return Math.log(x)
            case "log":
                return Math.log10(x)
            case "e ^":
                return Math.exp(x)
            case "10 ^":
                return Math.pow(10, x)
        return 0
    B("mathop", "operators", "rep", "{op|m|abs|mathop} of {n|n|10}", b_fn_th_90)
    def b_fn_th_91(th, a):
        return Math.pow(num(a("a")), num(a("b")))
    B("power", "operators", "rep", "{a|n|2} ^ {b|n|3}", b_fn_th_91)
    def b_fn_th_92(th, a):
        return U.isNumLike(a("v"))
    B("is_number", "operators", "bool", "{v|s|123} is a number?", b_fn_th_92)
    def b_fn_th_93(th, a):
        return str(a("a")).split(str(a("b"))).join(str(a("c")))
    B("replace", "operators", "rep", "replace {a|s|hello} {b|s|l} with {c|s|L}", b_fn_th_93)
    def b_fn_th_94(th, a):
        return str(a("s")).toLowerCase() if a("what") == "lowercase" else str(a("s")).toUpperCase()
    B("casechange", "operators", "rep", "{what|m|uppercase|case} {s|s|text}", b_fn_th_94)
    def b_fn_th_95(th, a):
        return str(a("s")).charCodeAt(0) or 0
    B("unicode_of", "operators", "rep", "unicode of {s|s|a}", b_fn_th_95)
    def b_fn_11():
        return True
    B("true", "operators", "bool", "true", b_fn_11)
    def b_fn_12():
        return False
    B("false", "operators", "bool", "false", b_fn_12)
    # ---------- variables and lists ----------
    @function
    def b_fn_th_96(th, a, b):
        return this.getVar(th.t, b.args.name)
    B("var", "data", "rep", "{name|v}", b_fn_th_96, {"variable": True})
    @function
    def b_fn_th_97(th, a):
        this.setVar(th.t, a("var"), a("v"))
    B("set_var", "data", "stack", "set {var|v|} to {v|s|0}", b_fn_th_97)
    @function
    def b_fn_th_98(th, a):
        n = a("var")
        this.setVar(th.t, n, num(this.getVar(th.t, n)) + num(a("n")))
    B("change_var", "data", "stack", "change {var|v|} by {n|n|1}", b_fn_th_98)
    @function
    def b_fn_th_99(th, a):
        setMon(this, th, "v", a("var"), True)
    B("show_var", "data", "stack", "show variable {var|v|}", b_fn_th_99)
    @function
    def b_fn_th_100(th, a):
        setMon(this, th, "v", a("var"), False)
    B("hide_var", "data", "stack", "hide variable {var|v|}", b_fn_th_100)
    def setMon(rt, th, kind, name, vis):
        const k = kind + ":" + name
        m = rt.proj.monitors[k] or (rt.proj.monitors[k] := {"kind": kind, "name": name, "x": 6, "y": 6 + Object.keys(rt.proj.monitors).length * 26})
        m.visible = vis
        rt._redraw = True
    @function
    def b_fn_th_101(th, a, b):
        return this.getList(th.t, b.args.name).map(str).join(" ")
    B("list_val", "data", "rep", "{name|l}", b_fn_th_101, {"variable": True})
    @function
    def b_fn_th_102(th, a):
        lst(this, th, a("list")).push(a("item"))
    B("list_add", "data", "stack", "add {item|s|thing} to {list|l|}", b_fn_th_102)
    @function
    def b_fn_th_103(th, a):
        l = lst(this, th, a("list"))
        i = a("i")
        if i == "all":
            l.length = 0
            return
        n = idx(i, l.length)
        if n >= 1 and n <= l.length:
            l.splice(n - 1, 1)
    B("list_delete", "data", "stack", "delete {i|s|1} of {list|l|}", b_fn_th_103)
    @function
    def b_fn_th_104(th, a):
        lst(this, th, a("list")).length = 0
    B("list_delete_all", "data", "stack", "delete all of {list|l|}", b_fn_th_104)
    @function
    def b_fn_th_105(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length + 1)
        if n >= 1 and n <= l.length + 1:
            l.splice(n - 1, 0, a("item"))
    B("list_insert", "data", "stack", "insert {item|s|thing} at {i|s|1} of {list|l|}", b_fn_th_105)
    @function
    def b_fn_th_106(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length)
        if n >= 1 and n <= l.length:
            l[n - 1] = a("item")
    B("list_replace", "data", "stack", "replace item {i|s|1} of {list|l|} with {item|s|thing}", b_fn_th_106)
    @function
    def b_fn_th_107(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length)
        return l[n - 1] if n >= 1 and n <= l.length else ""
    B("list_item", "data", "rep", "item {i|s|1} of {list|l|}", b_fn_th_107)
    @function
    def b_fn_th_108(th, a):
        def find_index_x(x):
            return cmp(x, a("item")) == 0
        l = lst(this, th, a("list"))
        i = l.findIndex(find_index_x)
        return i + 1
    B("list_index", "data", "rep", "item # of {item|s|thing} in {list|l|}", b_fn_th_108)
    @function
    def b_fn_th_109(th, a):
        return lst(this, th, a("list")).length
    B("list_length", "data", "rep", "length of {list|l|}", b_fn_th_109)
    @function
    def b_fn_th_110(th, a):
        def any_x_2(x):
            return cmp(x, a("item")) == 0
        return lst(this, th, a("list")).some(any_x_2)
    B("list_contains", "data", "bool", "{list|l|} contains {item|s|thing} ?", b_fn_th_110)
    @function
    def b_fn_th_111(th, a):
        setMon(this, th, "l", a("list"), True)
    B("show_list", "data", "stack", "show list {list|l|}", b_fn_th_111)
    @function
    def b_fn_th_112(th, a):
        setMon(this, th, "l", a("list"), False)
    B("hide_list", "data", "stack", "hide list {list|l|}", b_fn_th_112)
    @function
    def b_fn_th_113(th, a):
        return lst(this, th, a("list")).map(str).join(str(a("sep")))
    B("list_join", "data", "rep", "join all of {list|l|} with {sep|s|,}", b_fn_th_113)
    @function
    def b_fn_th_114(th, a):
        l = lst(this, th, a("list"))
        l.length = 0
        def each_x(x):
            return l.push(x)
        str(a("text")).split(str(a("sep"))).forEach(each_x)
    B("list_split", "data", "stack", "put words of {text|s|a b c} split by {sep|s| } into {list|l|}", b_fn_th_114)
    # ---------- pen ----------
    @function
    def b_fn_13():
        this.clearPen()
    B("pen_clear", "pen", "stack", "erase all", b_fn_13)
    @function
    def b_fn_th_115(th):
        this.stamp(th.t)
    B("pen_stamp", "pen", "stack", "stamp", b_fn_th_115)
    @function
    def b_fn_th_116(th):
        th.t._pen.down = True
        this.penLine(th.t, th.t.x, th.t.y, th.t.x, th.t.y)
    B("pen_down", "pen", "stack", "pen down", b_fn_th_116)
    def b_fn_th_117(th):
        th.t._pen.down = False
    B("pen_up", "pen", "stack", "pen up", b_fn_th_117)
    def b_fn_th_118(th, a):
        h = U.hexToHsv(a("c"))
        p = th.t._pen
        p.h = h[0]
        p.s = h[1]
        p.v = h[2]
    B("pen_color", "pen", "stack", "set pen color to {c|c|#0fb88a}", b_fn_th_118)
    PEN = {"color": "h", "saturation": "s", "brightness": "v", "transparency": "a"}
    def b_fn_th_119(th, a):
        p = th.t._pen
        const k = PEN[a("p")]
        p[k] = p[k] + num(a("v")) if k == "h" else clamp(p[k] + num(a("v")), 0, 100)
    B("pen_change", "pen", "stack", "change pen {p|m|color|penparam} by {v|n|10}", b_fn_th_119)
    def b_fn_th_120(th, a):
        p = th.t._pen
        const k = PEN[a("p")]
        p[k] = num(a("v")) if k == "h" else clamp(num(a("v")), 0, 100)
    B("pen_set", "pen", "stack", "set pen {p|m|color|penparam} to {v|n|50}", b_fn_th_120)
    def b_fn_th_121(th, a):
        th.t._pen.size = clamp(th.t._pen.size + num(a("n")), 1, 1200)
    B("pen_size_change", "pen", "stack", "change pen size by {n|n|1}", b_fn_th_121)
    def b_fn_th_122(th, a):
        th.t._pen.size = clamp(num(a("n")), 1, 1200)
    B("pen_size_set", "pen", "stack", "set pen size to {n|n|3}", b_fn_th_122)
    # ---------- my blocks ----------
    B("proc_def", "myblocks", "hat", "define", None, {"special": True})
    @function
    def b_fn_th_123(th, a, b):
        proc = this.proj.procs[b.procId]
        if not proc:
            return
        hat = findDef(this, b.procId)
        if not hat:
            return
        vals = {}
        def each_p(p):
            vals[p.name] = a(p.name)
        proc.params.forEach(each_p)
        if th.frames.length > 400:
            raise Error("A custom block called itself too many times!")
        th.frames.push({"vals": vals})
        if proc.warp:
            th.warp += 1
        out = ""
        try:
            yield from this.chain(hat.next, th)
        except Exception as e:
            if isinstance(e, Ret):
                out = e.v
            else:
                raise e
        finally:
            th.frames.pop()
            if proc.warp:
                th.warp -= 1
        return out
    B("proc_call", "myblocks", "stack", "custom", b_fn_th_123, {"special": True})
    def b_fn_th_124(th, a, b):
        f = th.frames[th.frames.length - 1]
        return f.vals[b.args.name] if f and f.vals and b.args.name in f.vals else 0
    B("arg", "myblocks", "rep", "{name|v}", b_fn_th_124, {"variable": True})
    def findDef(rt, id):
        rt._defs = rt._defs or {}
        c = rt._defs[id]
        def any_t(t):
            def any_s(s):
                return s.b == c
            return t.scripts.some(any_s)
        if c and rt.targets.some(any_t):
            return c
        for t in rt.targets:
            for s in t.scripts:
                if s.b and s.b.op == "proc_def" and s.b.procId == id:
                    rt._defs[id] = s.b
                    return s.b
        return None
    R.prototype.ops = OPS
    # the "{c|...}" thread-end signal must also end a thread that is returning
    gen0 = R.prototype._gen
    @function
    def _gen_2(th, block):
        try:
            yield from this.chain(block, th)
        except Exception as e:
            if e != U.STOP and not isinstance(e, Ret):
                th.dead = True
                this.onError(e, th)
        th.dead = True
    R.prototype._gen = _gen_2
    # ---------- menus ----------
    KEYS = ["space", "up arrow", "down arrow", "right arrow", "left arrow", "enter", "any"].concat("abcdefghijklmnopqrstuvwxyz0123456789".split(""))
    def lab(arr):
        def map_x(x):
            return [x, x]
        return arr.map(map_x)
    def key_2():
        return lab(KEYS)
    def effect_2():
        return lab(["color", "brightness", "ghost", "saturation", "grayscale", "blur", "invert"])
    def rotstyle_2():
        return lab(["left-right", "all around", "don't rotate"])
    def stopopt_2():
        return lab(["all", "this script", "other scripts in sprite"])
    def mathop_2():
        return lab(["abs", "floor", "ceiling", "sqrt", "sin", "cos", "tan", "asin", "acos", "atan", "ln", "log", "e ^", "10 ^"])
    def timeunit_2():
        return lab(["year", "month", "date", "day of week", "hour", "minute", "second"])
    def drag_2():
        return lab(["draggable", "not draggable"])
    def layer_2():
        return lab(["front", "back"])
    def fwdback_2():
        return lab(["forward", "backward"])
    def numname_2():
        return lab(["number", "name"])
    def gtwhat_2():
        return lab(["timer"])
    def penparam_2():
        return lab(["color", "saturation", "brightness", "transparency"])
    def case_2():
        return lab(["uppercase", "lowercase"])
    def goto_2(c):
        def keep_s(s):
            return s != c.target
        def map_s(s):
            return [s, s]
        return [["_random_", "random position"], ["_mouse_", "mouse-pointer"]].concat(c.sprites.filter(keep_s).map(map_s))
    def touch_2(c):
        def keep_s_2(s):
            return s != c.target
        def map_s_2(s):
            return [s, s]
        return [["_mouse_", "mouse-pointer"], ["_edge_", "edge"]].concat(c.sprites.filter(keep_s_2).map(map_s_2))
    def clonetarget_2(c):
        def keep_s_3(s):
            return s != c.target
        def map_s_3(s):
            return [s, s]
        return [["_myself_", "myself"]].concat(c.sprites.filter(keep_s_3).map(map_s_3))
    def attrtarget_2(c):
        def map_s_4(s):
            return [s, s]
        return [["_stage_", "Stage"]].concat(c.sprites.map(map_s_4))
    def attrs_2(c):
        return lab(["backdrop #", "backdrop name", "volume"]) if c.target and c.target.isStage else lab(["x position", "y position", "direction", "costume #", "costume name", "size", "volume"])
    def costume_2(c):
        def map_x_2(x):
            return [x.name, x.name]
        return (c.target.costumes.map(map_x_2) if c.target else []).concat([["next costume", "next costume"], ["previous costume", "previous costume"]] if c.target and not c.target.isStage else [])
    def backdrop_2(c):
        def map_x_3(x):
            return [x, x]
        return c.backdrops.map(map_x_3).concat([["next backdrop", "next backdrop"], ["previous backdrop", "previous backdrop"]])
    def sound_2(c):
        def map_x_4(x):
            return [x.name, x.name]
        return c.target.sounds.map(map_x_4) if c.target else []
    def broadcast_2(c):
        def map_x_5(x):
            return [x, x]
        return c.messages.map(map_x_5).concat([["__new__", "New message..."]])
    def v_2(c):
        def map_x_6(x):
            return [x, x]
        return c.vars.map(map_x_6)
    def l_2(c):
        def map_x_7(x):
            return [x, x]
        return c.lists.map(map_x_7)
    MENUS = {"key": key_2, "effect": effect_2, "rotstyle": rotstyle_2, "stopopt": stopopt_2, "mathop": mathop_2, "timeunit": timeunit_2, "drag": drag_2, "layer": layer_2, "fwdback": fwdback_2, "numname": numname_2, "gtwhat": gtwhat_2, "penparam": penparam_2, "case": case_2, "goto": goto_2, "touch": touch_2, "clonetarget": clonetarget_2, "attrtarget": attrtarget_2, "attrs": attrs_2, "costume": costume_2, "backdrop": backdrop_2, "sound": sound_2, "broadcast": broadcast_2, "v": v_2, "l": l_2}
    # "{x|m|default|menu}" for the stage's own costumes ("backdrop") accepts "next backdrop" too: handled by findCostume
    # ---------- palette ----------
    PALETTE = {"motion": ["move", "turn_r", "turn_l", "--", "goto", "goto_xy", "glide_to", "glide", "--", "point_dir", "point_towards", "--", "change_x", "set_x", "change_y", "set_y", "--", "bounce", "rotstyle", "--", "x_pos", "y_pos", "direction"], "looks": ["say_for", "say", "think_for", "think", "--", "switch_costume", "next_costume", "switch_backdrop", "next_backdrop", "--", "change_size", "set_size", "--", "change_effect", "set_effect", "clear_effects", "--", "show", "hide", "--", "goto_layer", "move_layers", "--", "costume_val", "backdrop_val", "size_val"], "sound": ["play_sound_until", "start_sound", "stop_sounds", "--", "play_note", "rest", "--", "change_volume", "set_volume", "volume_val", "--", "set_tempo", "change_tempo", "tempo_val"], "events": ["when_flag", "when_key", "when_clicked", "when_stage_clicked", "when_backdrop", "when_gt", "--", "when_broadcast", "broadcast", "broadcast_wait"], "control": ["wait", "--", "repeat", "forever", "for_each", "--", "if", "if_else", "wait_until", "repeat_until", "while", "--", "stop", "--", "when_clone", "create_clone", "delete_clone"], "sensing": ["touching", "touching_color", "distance", "--", "ask", "answer", "--", "key_pressed", "mouse_down", "mouse_x", "mouse_y", "set_drag", "--", "timer_val", "reset_timer", "--", "attr_of", "current", "days_since"], "operators": ["add", "sub", "mul", "div", "--", "random", "--", "gt", "lt", "eq", "gte", "lte", "neq", "--", "and", "or", "not", "--", "join", "letter_of", "length_of", "contains", "replace", "casechange", "unicode_of", "--", "mod", "round", "mathop", "power", "is_number", "--", "true", "false"], "data": ["@makevar", "@vars", "set_var", "change_var", "show_var", "hide_var", "--", "@makelist", "@lists", "list_add", "list_delete", "list_delete_all", "list_insert", "list_replace", "list_item", "list_index", "list_length", "list_contains", "list_join", "list_split", "show_list", "hide_list"], "pen": ["pen_clear", "pen_stamp", "pen_down", "pen_up", "--", "pen_color", "pen_change", "pen_set", "--", "pen_size_change", "pen_size_set"], "myblocks": ["@makeblock", "@procs", "return"]}
    ORDER = ["motion", "looks", "sound", "events", "control", "sensing", "operators", "pen", "data", "myblocks"]
    def parseSpec(spec):
        out = []
        last = 0
        let m
        re = regex(r"\{([^}]*)\}", "g")
        while (m := re.exec(spec)):
            if m.index > last:
                out.push({"t": "text", "v": spec.slice(last, m.index)})
            p = m[1].split("|")
            out.push({"t": "in", "name": p[0], "type": p[1] or "s", "def": "" if p[2] == undefined else p[2], "menu": p[3] or None})
            last = re.lastIndex
        if last < spec.length:
            out.push({"t": "text", "v": spec.slice(last)})
        return out
    forin k in OPS:
        OPS[k].parts = parseSpec(OPS[k].spec)
    global_.TidepoolBlocks = {"OPS": OPS, "CATS": CATS, "MENUS": MENUS, "PALETTE": PALETTE, "ORDER": ORDER, "parseSpec": parseSpec, "Ret": Ret, "B": B, "EXTS": []}
fn_global_v6v3(window if typeof(window) != "undefined" else globalThis)
