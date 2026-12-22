# radix: js
# Tidepool blocks: every block's look (spec), its category and what it does when it runs.
# A block in a project is { op, args: { name: value | block }, next: block, subs: { sub: block, sub2: block } } (plus id).
# A spec such as "move {steps|n|10} steps" has slots written {name|type|default|menu}:
# n number, s text, b true/false socket, c color, m drop-down menu (the 4th part names the menu), v variable name, l list name.
def _cbv6v3_1(global_):
    js("'use strict'")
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
    rad = lambda d: (d * Math.PI) / 180
    @arrow
    def _cbv6v3_2(rt, th, name):
        name = String(name)
        if name == "_myself_":
            return th.t
        if name == "_stage_":
            return rt.stage()
        return rt.byName(name)
    sprOf = _cbv6v3_2
    @arrow
    def _cbv6v3_3(rt, th, to):
        to = String(to)
        if to == "_mouse_":
            return [rt.mouse.x, rt.mouse.y]
        if to == "_random_":
            return [Math.round((Math.random() * 480) - 240), Math.round((Math.random() * 360) - 180)]
        s = rt.byName(to)
        return [s.x, s.y] if s else None
    pointOf = _cbv6v3_3
    lst = lambda rt, th, n: rt.getList(th.t, str(n))
    @arrow
    def _cbv6v3_4(i, len):
        if i == "last":
            return len
        if (i == "random") or (i == "any"):
            return Math.floor(Math.random() * len) + 1
        n = Math.floor(num(i))
        return n
    idx = _cbv6v3_4
    # ---------- motion ----------
    def _cbv6v3_5(th, a):
        t = th.t
        s = num(a("steps"))
        r = rad(90 - t.dir)
        this.moveTo(t, t.x + (Math.cos(r) * s), t.y + (Math.sin(r) * s))
    B("move", "motion", "stack", "move {steps|n|10} steps", _cbv6v3_5)
    def _cbv6v3_6(th, a):
        th.t.dir = U.wrapDir(th.t.dir + num(a("deg")))
        this._redraw = True
    B("turn_r", "motion", "stack", "turn right {deg|n|15} degrees", _cbv6v3_6)
    def _cbv6v3_7(th, a):
        th.t.dir = U.wrapDir(th.t.dir - num(a("deg")))
        this._redraw = True
    B("turn_l", "motion", "stack", "turn left {deg|n|15} degrees", _cbv6v3_7)
    def _cbv6v3_8(th, a):
        this.moveTo(th.t, a("x"), a("y"))
    B("goto_xy", "motion", "stack", "go to x: {x|n|0} y: {y|n|0}", _cbv6v3_8)
    def _cbv6v3_9(th, a):
        p = pointOf(this, th, a("to"))
        if p:
            this.moveTo(th.t, p[0], p[1])
    B("goto", "motion", "stack", "go to {to|m|_random_|goto}", _cbv6v3_9)
    @generator
    def _cbv6v3_10(th, a):
        yield from glide(this, th, num(a("secs")), num(a("x")), num(a("y")))
    B("glide", "motion", "stack", "glide {secs|n|1} secs to x: {x|n|0} y: {y|n|0}", _cbv6v3_10)
    @generator
    def _cbv6v3_11(th, a):
        p = pointOf(this, th, a("to"))
        if p:
            yield from glide(this, th, num(a("secs")), p[0], p[1])
    B("glide_to", "motion", "stack", "glide {secs|n|1} secs to {to|m|_random_|goto}", _cbv6v3_11)
    @generator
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
            rt.moveTo(t, x0 + ((x - x0) * k), y0 + ((y - y0) * k))
            if k >= 1:
                return
            yield from rt.tickYield(th)
            if th.dead:
                return
    def _cbv6v3_12(th, a):
        th.t.dir = U.wrapDir(num(a("dir")))
        this._redraw = True
    B("point_dir", "motion", "stack", "point in direction {dir|n|90}", _cbv6v3_12)
    def _cbv6v3_13(th, a):
        p = pointOf(this, th, a("to"))
        if not p:
            return
        th.t.dir = U.wrapDir(90 - ((Math.atan2(p[1] - th.t.y, p[0] - th.t.x) * 180) / Math.PI))
        this._redraw = True
    B("point_towards", "motion", "stack", "point towards {to|m|_mouse_|goto}", _cbv6v3_13)
    def _cbv6v3_14(th, a):
        this.moveTo(th.t, th.t.x + num(a("n")), th.t.y)
    B("change_x", "motion", "stack", "change x by {n|n|10}", _cbv6v3_14)
    def _cbv6v3_15(th, a):
        this.moveTo(th.t, num(a("n")), th.t.y)
    B("set_x", "motion", "stack", "set x to {n|n|0}", _cbv6v3_15)
    def _cbv6v3_16(th, a):
        this.moveTo(th.t, th.t.x, th.t.y + num(a("n")))
    B("change_y", "motion", "stack", "change y by {n|n|10}", _cbv6v3_16)
    def _cbv6v3_17(th, a):
        this.moveTo(th.t, th.t.x, num(a("n")))
    B("set_y", "motion", "stack", "set y to {n|n|0}", _cbv6v3_17)
    def _cbv6v3_18(th):
        this.bounce(th.t)
    B("bounce", "motion", "stack", "if on edge, bounce", _cbv6v3_18)
    def _cbv6v3_19(th, a):
        s = a("style")
        th.t.rot = "all" if (s == "all around") else ("lr" if (s == "left-right") else "none")
        this._redraw = True
    B("rotstyle", "motion", "stack", "set rotation style {style|m|left-right|rotstyle}", _cbv6v3_19)
    def _cbv6v3_20(th):
        return Math.round(th.t.x * 100) / 100
    B("x_pos", "motion", "rep", "x position", _cbv6v3_20)
    def _cbv6v3_21(th):
        return Math.round(th.t.y * 100) / 100
    B("y_pos", "motion", "rep", "y position", _cbv6v3_21)
    def _cbv6v3_22(th):
        return Math.round(th.t.dir * 100) / 100
    B("direction", "motion", "rep", "direction", _cbv6v3_22)
    # ---------- looks ----------
    @arrow
    def _cbv6v3_23(th, text, think, secs):
        th.t._say = None if (String(text) == "") else {"text": str(text), "think": think, "until": (performance.now() + (secs * 1000)) if secs else 0}
    say = _cbv6v3_23
    def _cbv6v3_24(th, a):
        say(th, a("text"), False)
        this._redraw = True
    B("say", "looks", "stack", "say {text|s|Hello!}", _cbv6v3_24)
    @generator
    def _cbv6v3_25(th, a):
        s = num(a("secs"))
        say(th, a("text"), False, s)
        me = th.t._say
        yield from this.wait(th, s * 1000)
        if th.t._say == me:
            th.t._say = None
    B("say_for", "looks", "stack", "say {text|s|Hello!} for {secs|n|2} seconds", _cbv6v3_25)
    def _cbv6v3_26(th, a):
        say(th, a("text"), True)
        this._redraw = True
    B("think", "looks", "stack", "think {text|s|Hmm...}", _cbv6v3_26)
    @generator
    def _cbv6v3_27(th, a):
        s = num(a("secs"))
        say(th, a("text"), True, s)
        me = th.t._say
        yield from this.wait(th, s * 1000)
        if th.t._say == me:
            th.t._say = None
    B("think_for", "looks", "stack", "think {text|s|Hmm...} for {secs|n|2} seconds", _cbv6v3_27)
    @arrow
    def _cbv6v3_28(t, v):
        if ((typeof(v)) == "number") or (U.isNumLike(v) and (not t.costumes.some(lambda c: c.name == String(v)))):
            return Math.round(num(v)) - 1
        i = t.costumes.findIndex(lambda c: c.name == String(v))
        if i >= 0:
            return i
        s = String(v)
        if s == "next costume":
            return t.cur + 1
        if s == "previous costume":
            return t.cur - 1
        return None
    findCostume = _cbv6v3_28
    def _cbv6v3_29(th, a):
        i = findCostume(th.t, a("c"))
        if (i != None) and th.t.costumes.length:
            th.t.cur = ((i % th.t.costumes.length) + th.t.costumes.length) % th.t.costumes.length
            this._redraw = True
    B("switch_costume", "looks", "stack", "switch costume to {c|m||costume}", _cbv6v3_29)
    def _cbv6v3_30(th):
        n = th.t.costumes.length
        if n:
            th.t.cur = (th.t.cur + 1) % n
        this._redraw = True
    B("next_costume", "looks", "stack", "next costume", _cbv6v3_30)
    def setBackdrop(rt, v):
        st = rt.stage()
        i = findCostume(st, v)
        if (i == None) or (not st.costumes.length):
            return
        n = ((i % st.costumes.length) + st.costumes.length) % st.costumes.length
        changed = n != st.cur
        st.cur = n
        rt._redraw = True
        name = st.costumes[n].name
        return rt.startHats("when_backdrop", lambda h: h.args.b == name) if changed else []
    def _cbv6v3_31(th, a):
        setBackdrop(this, a("b"))
    B("switch_backdrop", "looks", "stack", "switch backdrop to {b|m||backdrop}", _cbv6v3_31)
    def _cbv6v3_32():
        st = this.stage()
        setBackdrop(this, st.cur + 2)
    B("next_backdrop", "looks", "stack", "next backdrop", _cbv6v3_32)
    def _cbv6v3_33(th, a):
        th.t.size = clamp(th.t.size + num(a("n")), 5, 540)
        this._redraw = True
    B("change_size", "looks", "stack", "change size by {n|n|10}", _cbv6v3_33)
    def _cbv6v3_34(th, a):
        th.t.size = clamp(num(a("n")), 5, 540)
        this._redraw = True
    B("set_size", "looks", "stack", "set size to {n|n|100} %", _cbv6v3_34)
    def _cbv6v3_35(th, a):
        f = th.t._fx
        f[a("fx")] = num(f[a("fx")]) + num(a("v"))
        this._redraw = True
    B("change_effect", "looks", "stack", "change {fx|m|color|effect} effect by {v|n|25}", _cbv6v3_35)
    def _cbv6v3_36(th, a):
        th.t._fx[a("fx")] = num(a("v"))
        this._redraw = True
    B("set_effect", "looks", "stack", "set {fx|m|color|effect} effect to {v|n|0}", _cbv6v3_36)
    def _cbv6v3_37(th):
        th.t._fx = {}
        this._redraw = True
    B("clear_effects", "looks", "stack", "clear graphic effects", _cbv6v3_37)
    def _cbv6v3_38(th):
        th.t.visible = True
        this._redraw = True
    B("show", "looks", "stack", "show", _cbv6v3_38)
    def _cbv6v3_39(th):
        th.t.visible = False
        this._redraw = True
    B("hide", "looks", "stack", "hide", _cbv6v3_39)
    def _cbv6v3_40(th, a):
        ls = this.targets.filter(lambda q: not q.isStage).map(lambda q: q.layer)
        th.t.layer = (Math.min(*ls) - 1) if (a("where") == "back") else (Math.max(*ls) + 1)
        this._redraw = True
    B("goto_layer", "looks", "stack", "go to {where|m|front|layer} layer", _cbv6v3_40)
    def _cbv6v3_41(th, a):
        list = this.targets.filter(lambda q: not q.isStage).sort(lambda p, q: p.layer - q.layer)
        i = list.indexOf(th.t)
        n = Math.round(num(a("n"))) * (1 if (a("dir") == "forward") else (-1))
        list.splice(i, 1)
        list.splice(clamp(i + n, 0, list.length), 0, th.t)
        @arrow
        def _cbv6v3_42(q, k):
            q.layer = k
        list.forEach(_cbv6v3_42)
        this._redraw = True
    B("move_layers", "looks", "stack", "go {dir|m|backward|fwdback} {n|n|1} layers", _cbv6v3_41)
    def _cbv6v3_43(th, a):
        c = this.costume(th.t)
        return (c.name if c else "") if (a("what") == "name") else (th.t.cur + 1)
    B("costume_val", "looks", "rep", "costume {what|m|number|numname}", _cbv6v3_43)
    def _cbv6v3_44(th, a):
        st = this.stage()
        c = this.costume(st)
        return (c.name if c else "") if (a("what") == "name") else (st.cur + 1)
    B("backdrop_val", "looks", "rep", "backdrop {what|m|number|numname}", _cbv6v3_44)
    def _cbv6v3_45(th):
        return Math.round(th.t.size)
    B("size_val", "looks", "rep", "size", _cbv6v3_45)
    # ---------- sound ----------
    @arrow
    def _cbv6v3_46(t, rt, v):
        all = t.sounds
        i = all.findIndex(lambda s: s.name == String(v))
        if (i < 0) and U.isNumLike(v):
            i = Math.round(num(v)) - 1
        return all[i] or None
    findSound = _cbv6v3_46
    @generator
    def _cbv6v3_47(th, a):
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
        @arrow
        def _cbv6v3_48():
            done = True
        src.addEventListener("ended", _cbv6v3_48)
        while (not done) and (not th.dead):
            yield from this.tickYield(th)
    B("play_sound_until", "sound", "stack", "play sound {s|m||sound} until done", _cbv6v3_47)
    @generator
    def wait2(rt, th, promise):
        let res
        let err
        fin = False
        @arrow
        def _cbv6v3_49(v):
            res = v
            fin = True
        @arrow
        def _cbv6v3_50(e):
            err = e
            fin = True
        promise.then(_cbv6v3_49, _cbv6v3_50)
        while (not fin) and (not th.dead):
            yield
        if err:
            raise err
        return res
    def _cbv6v3_51(th, a):
        s = findSound(th.t, this, a("s"))
        if not s:
            return
        @arrow
        def _cbv6v3_52(b):
            this.playBuffer(b, th.t)
        @arrow
        def _cbv6v3_53():
            pass
        this.soundBuffer(s).then(_cbv6v3_52, _cbv6v3_53)
    B("start_sound", "sound", "stack", "start sound {s|m||sound}", _cbv6v3_51)
    def _cbv6v3_54():
        this.stopSounds()
    B("stop_sounds", "sound", "stack", "stop all sounds", _cbv6v3_54)
    def _cbv6v3_55(th, a):
        th.t.volume = clamp(th.t.volume + num(a("n")), 0, 100)
    B("change_volume", "sound", "stack", "change volume by {n|n|-10}", _cbv6v3_55)
    def _cbv6v3_56(th, a):
        th.t.volume = clamp(num(a("n")), 0, 100)
    B("set_volume", "sound", "stack", "set volume to {n|n|100} %", _cbv6v3_56)
    def _cbv6v3_57(th):
        return Math.round(th.t.volume)
    B("volume_val", "sound", "rep", "volume", _cbv6v3_57)
    @generator
    def _cbv6v3_58(th, a):
        secs = (num(a("beats")) * 60) / this.tempo
        this.tone(440 * Math.pow(2, (num(a("note")) - 69) / 12), secs, th.t)
        yield from this.wait(th, secs * 1000)
    B("play_note", "sound", "stack", "play note {note|n|60} for {beats|n|0.5} beats", _cbv6v3_58)
    @generator
    def _cbv6v3_59(th, a):
        yield from this.wait(th, ((num(a("beats")) * 60) / this.tempo) * 1000)
    B("rest", "sound", "stack", "rest for {beats|n|0.25} beats", _cbv6v3_59)
    def _cbv6v3_60(th, a):
        this.tempo = clamp(num(a("n")), 20, 500)
    B("set_tempo", "sound", "stack", "set tempo to {n|n|60} bpm", _cbv6v3_60)
    def _cbv6v3_61(th, a):
        this.tempo = clamp(this.tempo + num(a("n")), 20, 500)
    B("change_tempo", "sound", "stack", "change tempo by {n|n|20}", _cbv6v3_61)
    def _cbv6v3_62():
        return this.tempo
    B("tempo_val", "sound", "rep", "tempo", _cbv6v3_62)
    # ---------- events ----------
    B("when_flag", "events", "hat", "when flag clicked", None)
    B("when_key", "events", "hat", "when {key|m|space|key} key pressed", None)
    B("when_clicked", "events", "hat", "when this sprite clicked", None)
    B("when_stage_clicked", "events", "hat", "when stage clicked", None)
    B("when_backdrop", "events", "hat", "when backdrop switches to {b|m||backdrop}", None)
    B("when_gt", "events", "hat", "when {what|m|timer|gtwhat} > {n|n|10}", None)
    B("when_broadcast", "events", "hat", "when I receive {msg|m|message1|broadcast}", None)
    def _cbv6v3_63(th, a):
        this.broadcast(a("msg"))
    B("broadcast", "events", "stack", "broadcast {msg|m|message1|broadcast}", _cbv6v3_63)
    @generator
    def _cbv6v3_64(th, a):
        ts = this.broadcast(a("msg"))
        yield
        while ts.some(lambda x: not x.dead) and (not th.dead):
            yield from this.tickYield(th)
    B("broadcast_wait", "events", "stack", "broadcast {msg|m|message1|broadcast} and wait", _cbv6v3_64)
    # ---------- control ----------
    @generator
    def _cbv6v3_65(th, a):
        yield from this.wait(th, num(a("secs")) * 1000)
    B("wait", "control", "stack", "wait {secs|n|1} seconds", _cbv6v3_65)
    @generator
    def _cbv6v3_66(th, a, b):
        n = Math.round(num(a("n")))
        cfor let i = 0; (i < n) and (not th.dead); i += 1:
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("repeat", "control", "c", "repeat {n|n|10}", _cbv6v3_66)
    @generator
    def _cbv6v3_67(th, a, b):
        cfor ; ; :
            if th.dead:
                return
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("forever", "control", "c", "forever", _cbv6v3_67, {"cap": True})
    @generator
    def _cbv6v3_68(th, a, b):
        if bool(a("cond")):
            yield from this.chain(b.subs and b.subs.sub, th)
    B("if", "control", "c", "if {cond|b} then", _cbv6v3_68)
    @generator
    def _cbv6v3_69(th, a, b):
        if bool(a("cond")):
            yield from this.chain(b.subs and b.subs.sub, th)
        else:
            yield from this.chain(b.subs and b.subs.sub2, th)
    B("if_else", "control", "c", "if {cond|b} then", _cbv6v3_69, {"else": True})
    @generator
    def _cbv6v3_70(th, a):
        while (not bool(a("cond"))) and (not th.dead):
            yield from this.tickYield(th)
    B("wait_until", "control", "stack", "wait until {cond|b}", _cbv6v3_70)
    @generator
    def _cbv6v3_71(th, a, b):
        while (not bool(a("cond"))) and (not th.dead):
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("repeat_until", "control", "c", "repeat until {cond|b}", _cbv6v3_71)
    @generator
    def _cbv6v3_72(th, a, b):
        while bool(a("cond")) and (not th.dead):
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("while", "control", "c", "while {cond|b}", _cbv6v3_72)
    @generator
    def _cbv6v3_73(th, a, b):
        n = Math.round(num(a("n")))
        name = a("var")
        cfor let i = 1; (i <= n) and (not th.dead); i += 1:
            this.setVar(th.t, name, i)
            yield from this.chain(b.subs and b.subs.sub, th)
            yield from this.tickYield(th)
    B("for_each", "control", "c", "for each {var|v|i} in {n|n|10}", _cbv6v3_73)
    def _cbv6v3_74(th, a):
        w = a("what")
        if w == "all":
            const keep = th
            this.stopThreads()
            keep.dead = True
            this.stopSounds()
            this.cloneCount = 0
            this.targets = this.targets.filter(lambda t: not t._clone)
            this.proj.targets = this.targets
        elif w == "this script":
            raise U.STOP
        else:
            for x in this.threads:
                if (x != th) and (x.t == th.t):
                    x.dead = True
        raise U.STOP
    B("stop", "control", "cap", "stop {what|m|all|stopopt}", _cbv6v3_74)
    B("when_clone", "control", "hat", "when I start as a clone", None)
    def _cbv6v3_75(th, a):
        t = sprOf(this, th, a("of"))
        if t:
            this.cloneOf(t)
    B("create_clone", "control", "stack", "create clone of {of|m|_myself_|clonetarget}", _cbv6v3_75)
    def _cbv6v3_76(th):
        if th.t._clone:
            this.deleteClone(th.t)
            raise U.STOP
    B("delete_clone", "control", "cap", "delete this clone", _cbv6v3_76)
    def _cbv6v3_77(th, a):
        raise new Ret(a("v"))
    B("return", "control", "cap", "return {v|s|0}", _cbv6v3_77)
    def Ret(v):
        this.v = v
    # ---------- sensing ----------
    def _cbv6v3_78(th, a):
        w = String(a("what"))
        t = th.t
        if w == "_mouse_":
            return this.touchingPoint(t, this.mouse.x, this.mouse.y)
        if w == "_edge_":
            return this.edgeTouch(t)
        return this.targets.some(lambda o: ((((o != t) and (not o.isStage)) and (o.name == w)) and ((not t._clone) or (o != t._orig))) and this.touchingTarget(t, o))
    B("touching", "sensing", "bool", "touching {what|m|_mouse_|touch}?", _cbv6v3_78)
    def _cbv6v3_79(th, a):
        return this.touchingColor(th.t, a("color"))
    B("touching_color", "sensing", "bool", "touching color {color|c|#ff0000}?", _cbv6v3_79)
    def _cbv6v3_80(th, a):
        p = pointOf(this, th, a("to"))
        return Math.hypot(p[0] - th.t.x, p[1] - th.t.y) if p else 10000
    B("distance", "sensing", "rep", "distance to {to|m|_mouse_|goto}", _cbv6v3_80)
    @generator
    def _cbv6v3_81(th, a):
        done = False
        @arrow
        def _cbv6v3_82():
            done = True
        this.askAndWait(th, a("q")).then(_cbv6v3_82)
        while (not done) and (not th.dead):
            yield
    B("ask", "sensing", "stack", "ask {q|s|What is your name?} and wait", _cbv6v3_81)
    def _cbv6v3_83():
        return this.answer
    B("answer", "sensing", "rep", "answer", _cbv6v3_83)
    def _cbv6v3_84(th, a):
        return this.keyPressed(a("key"))
    B("key_pressed", "sensing", "bool", "key {key|m|space|key} pressed?", _cbv6v3_84)
    def _cbv6v3_85():
        return this.mouse.down
    B("mouse_down", "sensing", "bool", "mouse down?", _cbv6v3_85)
    def _cbv6v3_86():
        return this.mouse.x
    B("mouse_x", "sensing", "rep", "mouse x", _cbv6v3_86)
    def _cbv6v3_87():
        return this.mouse.y
    B("mouse_y", "sensing", "rep", "mouse y", _cbv6v3_87)
    def _cbv6v3_88(th, a):
        th.t.drag = a("mode") == "draggable"
    B("set_drag", "sensing", "stack", "set drag mode {mode|m|draggable|drag}", _cbv6v3_88)
    def _cbv6v3_89():
        return Math.round(this.timer() * 1000) / 1000
    B("timer_val", "sensing", "rep", "timer", _cbv6v3_89)
    def _cbv6v3_90():
        this.timerStart = Date.now()
    B("reset_timer", "sensing", "stack", "reset timer", _cbv6v3_90)
    def _cbv6v3_91(th, a):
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
        if (p == "costume name") or (p == "backdrop name"):
            const c = this.costume(t)
            return c.name if c else ""
        if p == "backdrop #":
            return t.cur + 1
        if p == "size":
            return t.size
        if p == "volume":
            return t.volume
        return t.vars[p] if (t.vars and (p in t.vars)) else (this.proj.vars[p] if ((this.proj.vars[p] != None) and t.isStage) else 0)
    B("attr_of", "sensing", "rep", "{prop|m|x position|attrs} of {of|m|_stage_|attrtarget}", _cbv6v3_91)
    def _cbv6v3_92(th, a):
        d = new Date()
        u = a("unit")
        return d.getFullYear() if (u == "year") else ((d.getMonth() + 1) if (u == "month") else (d.getDate() if (u == "date") else ((d.getDay() + 1) if (u == "day of week") else (d.getHours() if (u == "hour") else (d.getMinutes() if (u == "minute") else d.getSeconds())))))
    B("current", "sensing", "rep", "current {unit|m|year|timeunit}", _cbv6v3_92)
    def _cbv6v3_93():
        return (Date.now() - Date.UTC(2000, 0, 1)) / 864e5
    B("days_since", "sensing", "rep", "days since 2000", _cbv6v3_93)
    # ---------- operators ----------
    def _cbv6v3_94(th, a):
        return num(a("a")) + num(a("b"))
    B("add", "operators", "rep", "{a|n|} + {b|n|}", _cbv6v3_94)
    def _cbv6v3_95(th, a):
        return num(a("a")) - num(a("b"))
    B("sub", "operators", "rep", "{a|n|} - {b|n|}", _cbv6v3_95)
    def _cbv6v3_96(th, a):
        return num(a("a")) * num(a("b"))
    B("mul", "operators", "rep", "{a|n|} * {b|n|}", _cbv6v3_96)
    def _cbv6v3_97(th, a):
        return num(a("a")) / num(a("b"))
    B("div", "operators", "rep", "{a|n|} / {b|n|}", _cbv6v3_97)
    def _cbv6v3_98(th, a):
        x = num(a("from"))
        y = num(a("to"))
        if x > y:
            const t = x
            x = y
            y = t
        return (x + Math.floor(Math.random() * ((y - x) + 1))) if (Number.isInteger(x) and Number.isInteger(y)) else (x + (Math.random() * (y - x)))
    B("random", "operators", "rep", "pick random {from|n|1} to {to|n|10}", _cbv6v3_98)
    def _cbv6v3_99(th, a):
        return cmp(a("a"), a("b")) > 0
    B("gt", "operators", "bool", "{a|s|} > {b|s|50}", _cbv6v3_99)
    def _cbv6v3_100(th, a):
        return cmp(a("a"), a("b")) < 0
    B("lt", "operators", "bool", "{a|s|} < {b|s|50}", _cbv6v3_100)
    def _cbv6v3_101(th, a):
        return cmp(a("a"), a("b")) == 0
    B("eq", "operators", "bool", "{a|s|} = {b|s|50}", _cbv6v3_101)
    def _cbv6v3_102(th, a):
        return cmp(a("a"), a("b")) >= 0
    B("gte", "operators", "bool", "{a|s|} >= {b|s|50}", _cbv6v3_102)
    def _cbv6v3_103(th, a):
        return cmp(a("a"), a("b")) <= 0
    B("lte", "operators", "bool", "{a|s|} <= {b|s|50}", _cbv6v3_103)
    def _cbv6v3_104(th, a):
        return cmp(a("a"), a("b")) != 0
    B("neq", "operators", "bool", "{a|s|} != {b|s|50}", _cbv6v3_104)
    def _cbv6v3_105(th, a):
        return bool(a("a")) and bool(a("b"))
    B("and", "operators", "bool", "{a|b} and {b|b}", _cbv6v3_105)
    def _cbv6v3_106(th, a):
        return bool(a("a")) or bool(a("b"))
    B("or", "operators", "bool", "{a|b} or {b|b}", _cbv6v3_106)
    def _cbv6v3_107(th, a):
        return not bool(a("a"))
    B("not", "operators", "bool", "not {a|b}", _cbv6v3_107)
    def _cbv6v3_108(th, a):
        return str(a("a")) + str(a("b"))
    B("join", "operators", "rep", "join {a|s|apple } {b|s|banana}", _cbv6v3_108)
    def _cbv6v3_109(th, a):
        return str(a("s")).charAt(Math.floor(num(a("n"))) - 1)
    B("letter_of", "operators", "rep", "letter {n|n|1} of {s|s|apple}", _cbv6v3_109)
    def _cbv6v3_110(th, a):
        return str(a("s")).length
    B("length_of", "operators", "rep", "length of {s|s|apple}", _cbv6v3_110)
    def _cbv6v3_111(th, a):
        return str(a("a")).toLowerCase().includes(str(a("b")).toLowerCase())
    B("contains", "operators", "bool", "{a|s|apple} contains {b|s|a} ?", _cbv6v3_111)
    def _cbv6v3_112(th, a):
        x = num(a("a"))
        y = num(a("b"))
        if not y:
            return NaN
        r = x % y
        return (r + y) if ((r * y) < 0) else r
    B("mod", "operators", "rep", "{a|n|} mod {b|n|}", _cbv6v3_112)
    def _cbv6v3_113(th, a):
        return Math.round(num(a("a")))
    B("round", "operators", "rep", "round {a|n|}", _cbv6v3_113)
    def _cbv6v3_114(th, a):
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
                return (Math.asin(x) * 180) / Math.PI
            case "acos":
                return (Math.acos(x) * 180) / Math.PI
            case "atan":
                return (Math.atan(x) * 180) / Math.PI
            case "ln":
                return Math.log(x)
            case "log":
                return Math.log10(x)
            case "e ^":
                return Math.exp(x)
            case "10 ^":
                return Math.pow(10, x)
        return 0
    B("mathop", "operators", "rep", "{op|m|abs|mathop} of {n|n|10}", _cbv6v3_114)
    def _cbv6v3_115(th, a):
        return Math.pow(num(a("a")), num(a("b")))
    B("power", "operators", "rep", "{a|n|2} ^ {b|n|3}", _cbv6v3_115)
    def _cbv6v3_116(th, a):
        return U.isNumLike(a("v"))
    B("is_number", "operators", "bool", "{v|s|123} is a number?", _cbv6v3_116)
    def _cbv6v3_117(th, a):
        return str(a("a")).split(str(a("b"))).join(str(a("c")))
    B("replace", "operators", "rep", "replace {a|s|hello} {b|s|l} with {c|s|L}", _cbv6v3_117)
    def _cbv6v3_118(th, a):
        return str(a("s")).toLowerCase() if (a("what") == "lowercase") else str(a("s")).toUpperCase()
    B("casechange", "operators", "rep", "{what|m|uppercase|case} {s|s|text}", _cbv6v3_118)
    def _cbv6v3_119(th, a):
        return str(a("s")).charCodeAt(0) or 0
    B("unicode_of", "operators", "rep", "unicode of {s|s|a}", _cbv6v3_119)
    def _cbv6v3_120():
        return True
    B("true", "operators", "bool", "true", _cbv6v3_120)
    def _cbv6v3_121():
        return False
    B("false", "operators", "bool", "false", _cbv6v3_121)
    # ---------- variables and lists ----------
    def _cbv6v3_122(th, a, b):
        return this.getVar(th.t, b.args.name)
    B("var", "data", "rep", "{name|v}", _cbv6v3_122, {"variable": True})
    def _cbv6v3_123(th, a):
        this.setVar(th.t, a("var"), a("v"))
    B("set_var", "data", "stack", "set {var|v|} to {v|s|0}", _cbv6v3_123)
    def _cbv6v3_124(th, a):
        n = a("var")
        this.setVar(th.t, n, num(this.getVar(th.t, n)) + num(a("n")))
    B("change_var", "data", "stack", "change {var|v|} by {n|n|1}", _cbv6v3_124)
    def _cbv6v3_125(th, a):
        setMon(this, th, "v", a("var"), True)
    B("show_var", "data", "stack", "show variable {var|v|}", _cbv6v3_125)
    def _cbv6v3_126(th, a):
        setMon(this, th, "v", a("var"), False)
    B("hide_var", "data", "stack", "hide variable {var|v|}", _cbv6v3_126)
    def setMon(rt, th, kind, name, vis):
        js(r"""const k = kind + ':' + name, m = rt.proj.monitors[k] || (rt.proj.monitors[k] = { kind, name, x: 6, y: 6 + Object.keys(rt.proj.monitors).length * 26 });""")
        declare k, m
        m.visible = vis
        rt._redraw = True
    def _cbv6v3_127(th, a, b):
        return this.getList(th.t, b.args.name).map(str).join(" ")
    B("list_val", "data", "rep", "{name|l}", _cbv6v3_127, {"variable": True})
    def _cbv6v3_128(th, a):
        lst(this, th, a("list")).push(a("item"))
    B("list_add", "data", "stack", "add {item|s|thing} to {list|l|}", _cbv6v3_128)
    def _cbv6v3_129(th, a):
        l = lst(this, th, a("list"))
        i = a("i")
        if i == "all":
            l.length = 0
            return
        n = idx(i, l.length)
        if (n >= 1) and (n <= l.length):
            l.splice(n - 1, 1)
    B("list_delete", "data", "stack", "delete {i|s|1} of {list|l|}", _cbv6v3_129)
    def _cbv6v3_130(th, a):
        lst(this, th, a("list")).length = 0
    B("list_delete_all", "data", "stack", "delete all of {list|l|}", _cbv6v3_130)
    def _cbv6v3_131(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length + 1)
        if (n >= 1) and (n <= (l.length + 1)):
            l.splice(n - 1, 0, a("item"))
    B("list_insert", "data", "stack", "insert {item|s|thing} at {i|s|1} of {list|l|}", _cbv6v3_131)
    def _cbv6v3_132(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length)
        if (n >= 1) and (n <= l.length):
            l[n - 1] = a("item")
    B("list_replace", "data", "stack", "replace item {i|s|1} of {list|l|} with {item|s|thing}", _cbv6v3_132)
    def _cbv6v3_133(th, a):
        l = lst(this, th, a("list"))
        n = idx(a("i"), l.length)
        return l[n - 1] if ((n >= 1) and (n <= l.length)) else ""
    B("list_item", "data", "rep", "item {i|s|1} of {list|l|}", _cbv6v3_133)
    def _cbv6v3_134(th, a):
        l = lst(this, th, a("list"))
        i = l.findIndex(lambda x: cmp(x, a("item")) == 0)
        return i + 1
    B("list_index", "data", "rep", "item # of {item|s|thing} in {list|l|}", _cbv6v3_134)
    def _cbv6v3_135(th, a):
        return lst(this, th, a("list")).length
    B("list_length", "data", "rep", "length of {list|l|}", _cbv6v3_135)
    def _cbv6v3_136(th, a):
        return lst(this, th, a("list")).some(lambda x: cmp(x, a("item")) == 0)
    B("list_contains", "data", "bool", "{list|l|} contains {item|s|thing} ?", _cbv6v3_136)
    def _cbv6v3_137(th, a):
        setMon(this, th, "l", a("list"), True)
    B("show_list", "data", "stack", "show list {list|l|}", _cbv6v3_137)
    def _cbv6v3_138(th, a):
        setMon(this, th, "l", a("list"), False)
    B("hide_list", "data", "stack", "hide list {list|l|}", _cbv6v3_138)
    def _cbv6v3_139(th, a):
        return lst(this, th, a("list")).map(str).join(str(a("sep")))
    B("list_join", "data", "rep", "join all of {list|l|} with {sep|s|,}", _cbv6v3_139)
    def _cbv6v3_140(th, a):
        l = lst(this, th, a("list"))
        l.length = 0
        str(a("text")).split(str(a("sep"))).forEach(lambda x: l.push(x))
    B("list_split", "data", "stack", "put words of {text|s|a b c} split by {sep|s| } into {list|l|}", _cbv6v3_140)
    # ---------- pen ----------
    def _cbv6v3_141():
        this.clearPen()
    B("pen_clear", "pen", "stack", "erase all", _cbv6v3_141)
    def _cbv6v3_142(th):
        this.stamp(th.t)
    B("pen_stamp", "pen", "stack", "stamp", _cbv6v3_142)
    def _cbv6v3_143(th):
        th.t._pen.down = True
        this.penLine(th.t, th.t.x, th.t.y, th.t.x, th.t.y)
    B("pen_down", "pen", "stack", "pen down", _cbv6v3_143)
    def _cbv6v3_144(th):
        th.t._pen.down = False
    B("pen_up", "pen", "stack", "pen up", _cbv6v3_144)
    def _cbv6v3_145(th, a):
        h = U.hexToHsv(a("c"))
        p = th.t._pen
        p.h = h[0]
        p.s = h[1]
        p.v = h[2]
    B("pen_color", "pen", "stack", "set pen color to {c|c|#0fb88a}", _cbv6v3_145)
    PEN = {"color": "h", "saturation": "s", "brightness": "v", "transparency": "a"}
    def _cbv6v3_146(th, a):
        p = th.t._pen
        const k = PEN[a("p")]
        p[k] = (p[k] + num(a("v"))) if (k == "h") else clamp(p[k] + num(a("v")), 0, 100)
    B("pen_change", "pen", "stack", "change pen {p|m|color|penparam} by {v|n|10}", _cbv6v3_146)
    def _cbv6v3_147(th, a):
        p = th.t._pen
        const k = PEN[a("p")]
        p[k] = num(a("v")) if (k == "h") else clamp(num(a("v")), 0, 100)
    B("pen_set", "pen", "stack", "set pen {p|m|color|penparam} to {v|n|50}", _cbv6v3_147)
    def _cbv6v3_148(th, a):
        th.t._pen.size = clamp(th.t._pen.size + num(a("n")), 1, 1200)
    B("pen_size_change", "pen", "stack", "change pen size by {n|n|1}", _cbv6v3_148)
    def _cbv6v3_149(th, a):
        th.t._pen.size = clamp(num(a("n")), 1, 1200)
    B("pen_size_set", "pen", "stack", "set pen size to {n|n|3}", _cbv6v3_149)
    # ---------- my blocks ----------
    B("proc_def", "myblocks", "hat", "define", None, {"special": True})
    @generator
    def _cbv6v3_150(th, a, b):
        proc = this.proj.procs[b.procId]
        if not proc:
            return
        hat = findDef(this, b.procId)
        if not hat:
            return
        vals = {}
        @arrow
        def _cbv6v3_151(p):
            vals[p.name] = a(p.name)
        proc.params.forEach(_cbv6v3_151)
        if th.frames.length > 400:
            raise new Error("A custom block called itself too many times!")
        th.frames.push({"vals": vals})
        if proc.warp:
            th.warp += 1
        out = ""
        try:
            yield from this.chain(hat.next, th)
        except Exception as e:
            if e instanceof Ret:
                out = e.v
            else:
                raise e
        finally:
            th.frames.pop()
            if proc.warp:
                th.warp -= 1
        return out
    B("proc_call", "myblocks", "stack", "custom", _cbv6v3_150, {"special": True})
    def _cbv6v3_152(th, a, b):
        f = th.frames[th.frames.length - 1]
        return f.vals[b.args.name] if ((f and f.vals) and (b.args.name in f.vals)) else 0
    B("arg", "myblocks", "rep", "{name|v}", _cbv6v3_152, {"variable": True})
    def findDef(rt, id):
        rt._defs = rt._defs or {}
        c = rt._defs[id]
        if c and rt.targets.some(lambda t: t.scripts.some(lambda s: s.b == c)):
            return c
        for t in rt.targets:
            for s in t.scripts:
                if (s.b and (s.b.op == "proc_def")) and (s.b.procId == id):
                    rt._defs[id] = s.b
                    return s.b
        return None
    R.prototype.ops = OPS
    # the "{c|...}" thread-end signal must also end a thread that is returning
    gen0 = R.prototype._gen
    @generator
    def _cbv6v3_153(th, block):
        try:
            yield from this.chain(block, th)
        except Exception as e:
            if (e != U.STOP) and (not (e instanceof Ret)):
                th.dead = True
                this.onError(e, th)
        th.dead = True
    R.prototype._gen = _cbv6v3_153
    # ---------- menus ----------
    KEYS = ["space", "up arrow", "down arrow", "right arrow", "left arrow", "enter", "any"].concat("abcdefghijklmnopqrstuvwxyz0123456789".split(""))
    lab = lambda arr: arr.map(lambda x: [x, x])
    MENUS = {"key": lambda: lab(KEYS), "effect": lambda: lab(["color", "brightness", "ghost", "saturation", "grayscale", "blur", "invert"]), "rotstyle": lambda: lab(["left-right", "all around", "don't rotate"]), "stopopt": lambda: lab(["all", "this script", "other scripts in sprite"]), "mathop": lambda: lab(["abs", "floor", "ceiling", "sqrt", "sin", "cos", "tan", "asin", "acos", "atan", "ln", "log", "e ^", "10 ^"]), "timeunit": lambda: lab(["year", "month", "date", "day of week", "hour", "minute", "second"]), "drag": lambda: lab(["draggable", "not draggable"]), "layer": lambda: lab(["front", "back"]), "fwdback": lambda: lab(["forward", "backward"]), "numname": lambda: lab(["number", "name"]), "gtwhat": lambda: lab(["timer"]), "penparam": lambda: lab(["color", "saturation", "brightness", "transparency"]), "case": lambda: lab(["uppercase", "lowercase"]), "goto": lambda c: [["_random_", "random position"], ["_mouse_", "mouse-pointer"]].concat(c.sprites.filter(lambda s: s != c.target).map(lambda s: [s, s])), "touch": lambda c: [["_mouse_", "mouse-pointer"], ["_edge_", "edge"]].concat(c.sprites.filter(lambda s: s != c.target).map(lambda s: [s, s])), "clonetarget": lambda c: [["_myself_", "myself"]].concat(c.sprites.filter(lambda s: s != c.target).map(lambda s: [s, s])), "attrtarget": lambda c: [["_stage_", "Stage"]].concat(c.sprites.map(lambda s: [s, s])), "attrs": lambda c: lab(["backdrop #", "backdrop name", "volume"]) if (c.target and c.target.isStage) else lab(["x position", "y position", "direction", "costume #", "costume name", "size", "volume"]), "costume": lambda c: (c.target.costumes.map(lambda x: [x.name, x.name]) if c.target else []).concat([["next costume", "next costume"], ["previous costume", "previous costume"]] if (c.target and (not c.target.isStage)) else []), "backdrop": lambda c: c.backdrops.map(lambda x: [x, x]).concat([["next backdrop", "next backdrop"], ["previous backdrop", "previous backdrop"]]), "sound": lambda c: c.target.sounds.map(lambda x: [x.name, x.name]) if c.target else [], "broadcast": lambda c: c.messages.map(lambda x: [x, x]).concat([["__new__", "New message..."]]), "v": lambda c: c.vars.map(lambda x: [x, x]), "l": lambda c: c.lists.map(lambda x: [x, x])}
    # "{x|m|default|menu}" for the stage's own costumes ("backdrop") accepts "next backdrop" too: handled by findCostume
    # ---------- palette ----------
    PALETTE = {"motion": ["move", "turn_r", "turn_l", "--", "goto", "goto_xy", "glide_to", "glide", "--", "point_dir", "point_towards", "--", "change_x", "set_x", "change_y", "set_y", "--", "bounce", "rotstyle", "--", "x_pos", "y_pos", "direction"], "looks": ["say_for", "say", "think_for", "think", "--", "switch_costume", "next_costume", "switch_backdrop", "next_backdrop", "--", "change_size", "set_size", "--", "change_effect", "set_effect", "clear_effects", "--", "show", "hide", "--", "goto_layer", "move_layers", "--", "costume_val", "backdrop_val", "size_val"], "sound": ["play_sound_until", "start_sound", "stop_sounds", "--", "play_note", "rest", "--", "change_volume", "set_volume", "volume_val", "--", "set_tempo", "change_tempo", "tempo_val"], "events": ["when_flag", "when_key", "when_clicked", "when_stage_clicked", "when_backdrop", "when_gt", "--", "when_broadcast", "broadcast", "broadcast_wait"], "control": ["wait", "--", "repeat", "forever", "for_each", "--", "if", "if_else", "wait_until", "repeat_until", "while", "--", "stop", "--", "when_clone", "create_clone", "delete_clone"], "sensing": ["touching", "touching_color", "distance", "--", "ask", "answer", "--", "key_pressed", "mouse_down", "mouse_x", "mouse_y", "set_drag", "--", "timer_val", "reset_timer", "--", "attr_of", "current", "days_since"], "operators": ["add", "sub", "mul", "div", "--", "random", "--", "gt", "lt", "eq", "gte", "lte", "neq", "--", "and", "or", "not", "--", "join", "letter_of", "length_of", "contains", "replace", "casechange", "unicode_of", "--", "mod", "round", "mathop", "power", "is_number", "--", "true", "false"], "data": ["@makevar", "@vars", "set_var", "change_var", "show_var", "hide_var", "--", "@makelist", "@lists", "list_add", "list_delete", "list_delete_all", "list_insert", "list_replace", "list_item", "list_index", "list_length", "list_contains", "list_join", "list_split", "show_list", "hide_list"], "pen": ["pen_clear", "pen_stamp", "pen_down", "pen_up", "--", "pen_color", "pen_change", "pen_set", "--", "pen_size_change", "pen_size_set"], "myblocks": ["@makeblock", "@procs", "return"]}
    ORDER = ["motion", "looks", "sound", "events", "control", "sensing", "operators", "pen", "data", "myblocks"]
    def parseSpec(spec):
        out = []
        last = 0
        let m
        re = regex("\\{([^}]*)\\}", "g")
        js(r"""while ((m = re.exec(spec))) { if (m.index > last) out.push({ t: 'text', v: spec.slice(last, m.index) }); const p = m[1].split('|'); out.push({ t: 'in', name: p[0], type: p[1] || 's', def: p[2] === undefined ? '' : p[2], menu: p[3] || null }); last = re.lastIndex; }""")
        if last < spec.length:
            out.push({"t": "text", "v": spec.slice(last)})
        return out
    forin k in OPS:
        OPS[k].parts = parseSpec(OPS[k].spec)
    global_.TidepoolBlocks = {"OPS": OPS, "CATS": CATS, "MENUS": MENUS, "PALETTE": PALETTE, "ORDER": ORDER, "parseSpec": parseSpec, "Ret": Ret, "B": B, "EXTS": []}
_cbv6v3_1(window if ((typeof(window)) != "undefined") else globalThis)
