# radix: js wrap
# Tidepool editor: palette, script workspace with drag and drop, sprites, backdrops, variables, My Blocks, files.
js("'use strict'")
BL = window.TidepoolBlocks
LIB = window.TidepoolLib
RTc = window.TidepoolRuntime
U = RTc.util
OPS = BL.OPS
CATS = BL.CATS
$ = lambda s, r: (r or document).querySelector(s)
@arrow
def _cbo0mw_1(tag, cls, html):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    return e
el = _cbo0mw_1
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
clone = lambda o: JSON.parse(JSON.stringify(o, lambda k, v: undefined if (k[0] == "_") else v))
ALIAS = {"loop": "repeat", "calc": "calculator", "var": "variable", "sound": "volume-2", "full": "fullscreen", "small": "minimize", "brush": "paintbrush", "bolt": "sparkles", "dup": "copy", "search": "radar", "stop": "square"}
ic = lambda n, s: window.TPIcons.svg(ALIAS[n] or n, s if ((typeof(s)) == "number") else 18)
# ---------- state ----------
E = {"proj": None, "S": None, "rt": None, "target": None, "tab": "code", "undo": [], "redo": [], "zoom": 1, "dirty": False, "cat": "motion", "stageMode": "normal"}
window.TP = E
uid = lambda: LIB.newId()
def targets():
    return E.proj.targets
def realTargets():
    return targets().filter(lambda t: not t._clone)
def sprites():
    return realTargets().filter(lambda t: not t.isStage)
def procOf(id):
    return E.proj.procs[id]
def allBlocks(fn):
    # visit every block of every target: fn(block, target)
    @arrow
    def _cbo0mw_2(b, t):
        cfor ; b; b = b.next:
            fn(b, t)
            if b.args:
                forin k in b.args:
                    const v = b.args[k]
                    if (v and ((typeof(v)) == "object")) and v.op:
                        visit(v, t)
            if b.subs:
                forin k in b.subs:
                    if b.subs[k]:
                        visit(b.subs[k], t)
    visit = _cbo0mw_2
    realTargets().forEach(lambda t: t.scripts.forEach(lambda s: visit(s.b, t)))
def menuCtx():
    t = E.target
    msgs = new Set(["message1"])
    @arrow
    def _cbo0mw_3(b):
        if ((((b.op == "broadcast") or (b.op == "broadcast_wait")) or (b.op == "when_broadcast")) and b.args) and ((typeof(b.args.msg)) == "string"):
            msgs.add(b.args.msg)
    allBlocks(_cbo0mw_3)
    st = E.proj.targets[0]
    vars = Object.keys(E.proj.vars).concat(Object.keys(t.vars) if (t and (not t.isStage)) else []).concat([] if (t and t.isStage) else [])
    lists = Object.keys(E.proj.lists).concat(Object.keys(t.lists) if (t and (not t.isStage)) else [])
    return {"sprites": sprites().map(lambda s: s.name), "target": t.name if t else None, "backdrops": st.costumes.map(lambda c: c.name), "messages": [*msgs], "vars": [*new Set(vars)], "lists": [*new Set(lists)], "_t": t}
def menuOpts(key):
    c = menuCtx()
    c.target = E.target
    # menus read c.target.costumes etc.
    f = BL.MENUS[key]
    if not f:
        return []
    mc = Object.assign({}, c, {"target": E.target, "sprites": c.sprites.map(lambda n: n)})
    # goto/touch/clone menus compare against the selected sprite
    if ["goto", "touch", "clonetarget"].includes(key):
        const own = E.target.name if (E.target and (not E.target.isStage)) else None
        return f({"sprites": c.sprites, "target": own}).map(lambda o: o)
    return f(mc)
# ---------- undo ----------
snap = lambda: JSON.stringify({"sc": realTargets().map(lambda t: [t.id, t.scripts]), "procs": E.proj.procs, "vars": E.proj.vars, "lists": E.proj.lists})
def pushUndo():
    E.undo.push(snap())
    if E.undo.length > 60:
        E.undo.shift()
    E.redo = []
    E.dirty = True
def restore(s):
    d = JSON.parse(s)
    js(r"""d.sc.forEach(([id, sc]) => { const t = realTargets().find((x) => x.id === id); if (t) t.scripts = sc; });""")
    E.proj.procs = d.procs
    E.proj.vars = d.vars
    E.proj.lists = d.lists
    E.rt.proj = E.proj
    E.rt._defs = None
    drawAll()
def undo():
    if not E.undo.length:
        return
    E.redo.push(snap())
    restore(E.undo.pop())
def redo():
    if not E.redo.length:
        return
    E.undo.push(snap())
    restore(E.redo.pop())
def changed():
    E.dirty = True
    E.rt._defs = None
    scheduleSave()
# ---------- block elements ----------
def newBlock(op, extra):
    o = OPS[op]
    b = {"id": uid(), "op": op, "args": {}}
    if o and o.parts:
        @arrow
        def _cbo0mw_4(p):
            if ((p.t == "in") and (p.type != "b")) and (not o.variable):
                let d = p.def
                if ((p.type == "n") and (d != "")) and (not isNaN(Number(d))):
                    d = Number(d)
                b.args[p.name] = d
        o.parts.forEach(_cbo0mw_4)
    if (o and o.ext) and o.parts:
        @arrow
        def _cbo0mw_5(p):
            if (p.t == "in") and (p.type == "v"):
                b.args[p.name] = menuCtx().vars[0] or ""
        o.parts.forEach(_cbo0mw_5)
    if o and (o.kind == "c"):
        b.subs = {}
    if op == "when_backdrop":
        b.args.b = E.proj.targets[0].costumes[0].name
    if op == "switch_backdrop":
        b.args.b = E.proj.targets[0].costumes[0].name
    if ((op == "switch_costume") and E.target) and E.target.costumes[0]:
        b.args.c = E.target.costumes[E.target.cur].name if E.target.costumes[E.target.cur] else E.target.costumes[0].name
    if (op == "play_sound_until") or (op == "start_sound"):
        b.args.s = E.target.sounds[0].name if (E.target and E.target.sounds[0]) else ""
    if ((((op == "set_var") or (op == "change_var")) or (op == "show_var")) or (op == "hide_var")) or (op == "for_each"):
        const v = menuCtx().vars[0]
        if op != "for_each":
            b.args.var = v or ""
    if ["list_add", "list_delete", "list_delete_all", "list_insert", "list_replace", "list_item", "list_index", "list_length", "list_contains", "show_list", "hide_list", "list_join", "list_split"].includes(op):
        b.args.list = menuCtx().lists[0] or ""
    return Object.assign(b, extra or {})
def partsOf(b):
    o = OPS[b.op]
    if (b.op == "proc_call") or (b.op == "proc_def"):
        const p = procOf(b.procId)
        if not p:
            return [{"t": "text", "v": "missing block"}]
        const out = []
        if b.op == "proc_def":
            out.push({"t": "text", "v": ("define " + ("boolean " if (p.kind == "bool") else ("reporter " if (p.kind == "reporter") else ""))) + p.name})
        else:
            out.push({"t": "text", "v": p.name})
        @arrow
        def _cbo0mw_6(q):
            if b.op == "proc_def":
                out.push({"t": "chip", "name": q.name, "type": q.type})
            else:
                out.push({"t": "text", "v": q.name})
                out.push({"t": "in", "name": q.name, "type": "b" if (q.type == "b") else q.type, "def": "0" if (q.type == "n") else ""})
        p.params.forEach(_cbo0mw_6)
        return out
    return o.parts
def kindOf(b):
    if b.op == "proc_call":
        const p = procOf(b.procId)
        return "rep" if (p and (p.kind == "reporter")) else ("bool" if (p and (p.kind == "bool")) else "stack")
    if b.op == "proc_def":
        return "hat"
    return OPS[b.op].kind
def catOf(b):
    return "myblocks" if (((b.op == "proc_call") or (b.op == "proc_def")) or (b.op == "arg")) else OPS[b.op].cat
@arrow
def _cbo0mw_7(inp):
    inp.style.width = ("calc(" + Math.max(2, String(inp.value).length)) + "ch + 18px)"
autosize = _cbo0mw_7
def menuSelect(b, p, readonly):
    sel = el("select", "in m")
    cur = p.def if (b.args[p.name] == None) else b.args[p.name]
    key = "v" if (p.type == "v") else ("l" if (p.type == "l") else p.menu)
    opts = menuOpts(key).slice()
    if not opts.some(lambda o: String(o[0]) == String(cur)):
        opts.unshift([cur, "(choose)" if (cur == "") else cur])
    @arrow
    def _cbo0mw_8(o):
        op = el("option")
        op.value = o[0]
        op.textContent = o[1]
        sel.appendChild(op)
    opts.forEach(_cbo0mw_8)
    sel.value = String(cur)
    if readonly:
        sel.disabled = True
    sel.addEventListener("pointerdown", lambda e: e.stopPropagation())
    @arrow
    def _cbo0mw_9():
        v = sel.value
        if v == "__new__":
            v = prompt("New message name:", "message2")
            if not v:
                sel.value = String(cur)
                return
        pushUndo()
        b.args[p.name] = v
        changed()
        if v != sel.value:
            drawScripts()
    sel.addEventListener("change", _cbo0mw_9)
    return sel
def slotEl(b, p):
    v = b.args[p.name]
    if (v and ((typeof(v)) == "object")) and v.op:
        const w = el("span", "slot filled")
        w.appendChild(blockEl(v))
        w.dataset.slot = p.name
        w._b = b
        return w
    const w = el("span", "slot t-" + p.type)
    w.dataset.slot = p.name
    w._b = b
    w._p = p
    if p.type == "b":
        return w
    if ((p.type == "m") or (p.type == "v")) or (p.type == "l"):
        if ((b.op == "var") or (b.op == "list_val")) or (b.op == "arg"):
            w.className = "slot"
            return w
        w.appendChild(menuSelect(b, p))
        return w
    if p.type == "c":
        const c = el("input", "in c")
        c.type = "color"
        c.value = v if regex("^#[0-9a-f]{6}$", "i").test(v) else "#ff0000"
        c.addEventListener("pointerdown", lambda e: e.stopPropagation())
        @arrow
        def _cbo0mw_10():
            b.args[p.name] = c.value
            changed()
        c.addEventListener("input", _cbo0mw_10)
        @arrow
        def _cbo0mw_11():
            pushUndo()
        c.addEventListener("change", _cbo0mw_11)
        w.appendChild(c)
        return w
    inp = el("input", "in " + p.type)
    inp.type = "text"
    inp.value = "" if (v == None) else v
    autosize(inp)
    inp.addEventListener("pointerdown", lambda e: e.stopPropagation())
    @arrow
    def _cbo0mw_12():
        E._undoMark = snap()
    inp.addEventListener("focus", _cbo0mw_12)
    @arrow
    def _cbo0mw_13():
        autosize(inp)
        b.args[p.name] = Number(inp.value) if (((p.type == "n") and (inp.value.trim() != "")) and (not isNaN(Number(inp.value)))) else inp.value
        changed()
    inp.addEventListener("input", _cbo0mw_13)
    @arrow
    def _cbo0mw_14():
        if E._undoMark:
            E.undo.push(E._undoMark)
            E.redo = []
            E._undoMark = None
    inp.addEventListener("change", _cbo0mw_14)
    @arrow
    def _cbo0mw_15(e):
        e.stopPropagation()
        if e.key == "Enter":
            inp.blur()
    inp.addEventListener("keydown", _cbo0mw_15)
    w.appendChild(inp)
    return w
def rowEl(b, parts):
    row = el("div", "row")
    @arrow
    def _cbo0mw_16(p):
        if p.t == "text":
            if p.v.trim() or (p.v == " "):
                row.appendChild(el("span", "lbl", esc(p.v.trim())))
        elif p.t == "chip":
            const c = el("span", "argchip", esc(p.name))
            c.dataset.arg = p.name
            row.appendChild(c)
        else:
            row.appendChild(slotEl(b, p))
    parts.forEach(_cbo0mw_16)
    return row
def blockEl(b):
    kind = kindOf(b)
    o = OPS[b.op]
    cat = catOf(b)
    box = el("div", (("blk k-" + kind) + " c-") + cat)
    box.dataset.id = b.id
    box._b = b
    box.style.setProperty("--c", CATS[cat].color)
    if ((b.op == "var") or (b.op == "list_val")) or (b.op == "arg"):
        box.classList.add("c-" + ("myblocks" if (b.op == "arg") else "data"))
        box.style.setProperty("--c", CATS["myblocks" if (b.op == "arg") else "data"].color)
        box.appendChild(el("div", "row", ("<span class=\"lbl\">" + esc(b.args.name)) + "</span>"))
        return box
    if b.op == "when_backdrop":
        pass
    box.appendChild(rowEl(b, partsOf(b)))
    if kind == "c":
        const s1 = el("div", "sub")
        s1.dataset.sub = "sub"
        s1._b = b
        if b.subs and b.subs.sub:
            s1.appendChild(stackEl(b.subs.sub))
        box.appendChild(s1)
        if o.else:
            box.appendChild(el("div", "row elsebar", "<span class=\"lbl\">else</span>"))
            const s2 = el("div", "sub")
            s2.dataset.sub = "sub2"
            s2._b = b
            if b.subs and b.subs.sub2:
                s2.appendChild(stackEl(b.subs.sub2))
            box.appendChild(s2)
        box.appendChild(el("div", "cfoot"))
    return box
def stackEl(first):
    s = el("div", "stack")
    cfor let b = first; b; b = b.next:
        s.appendChild(blockEl(b))
    return s
# ---------- finding blocks in the model ----------
def locate(block):
    found = None
    @arrow
    def _cbo0mw_17(b, parent, key, t, sc):
        cfor let prev = None; b; prev = b, b = b.next:
            if b == block:
                found = {"kind": "next", "parent": prev, "t": t} if prev else (parent if parent else {"kind": "top", "script": sc, "t": t})
                return
            if b.args:
                forin k in b.args:
                    const v = b.args[k]
                    if (v and ((typeof(v)) == "object")) and v.op:
                        if v == block:
                            found = {"kind": "arg", "parent": b, "key": k, "t": t}
                            return
                        visit(v, None, None, t, sc)
                        if found:
                            return
            if b.subs:
                forin k in b.subs:
                    if b.subs[k]:
                        if b.subs[k] == block:
                            found = {"kind": "sub", "parent": b, "key": k, "t": t}
                            return
                        visit(b.subs[k], None, None, t, sc)
                        if found:
                            return
            if found:
                return
    visit = _cbo0mw_17
    for t in realTargets():
        for sc in t.scripts:
            if sc.b == block:
                return {"kind": "top", "script": sc, "t": t}
            visit(sc.b, None, None, t, sc)
            if found:
                return found
    return found
def detach(block):
    # takes the block (and what follows it) out of the program
    loc = locate(block)
    if not loc:
        return
    if loc.kind == "top":
        loc.t.scripts.splice(loc.t.scripts.indexOf(loc.script), 1)
    elif loc.kind == "next":
        loc.parent.next = None
    elif loc.kind == "sub":
        loc.parent.subs[loc.key] = None
    elif loc.kind == "arg":
        const p = OPS[loc.parent.op].parts.find(lambda q: (q.t == "in") and (q.name == loc.key)) if OPS[loc.parent.op] else None
        loc.parent.args[loc.key] = (0 if (procOf(loc.parent.procId).params.find(lambda q: q.name == loc.key).type == "n") else "") if (loc.parent.op == "proc_call") else ((Number(p.def) if ((p.type == "n") and (p.def != "")) else p.def) if p else "")
    return loc
@arrow
def _cbo0mw_18(b):
    while b.next:
        b = b.next
    return b
lastOf = _cbo0mw_18
# ---------- drawing the workspace ----------
WS = {}
def drawScripts():
    if not WS.canvas:
        return
    t = E.target
    WS.canvas.innerHTML = ""
    @arrow
    def _cbo0mw_19(sc):
        d = el("div", "script")
        d.style.left = sc.x + "px"
        d.style.top = sc.y + "px"
        d._sc = sc
        d.appendChild(stackEl(sc.b))
        WS.canvas.appendChild(d)
    t.scripts.forEach(_cbo0mw_19)
    WS.canvas.style.transform = ("scale(" + E.zoom) + ")"
    sizeCanvas()
def sizeCanvas():
    w = 0
    h = 0
    @arrow
    def _cbo0mw_20(s):
        w = Math.max(w, s.offsetLeft + s.offsetWidth)
        h = Math.max(h, s.offsetTop + s.offsetHeight)
    WS.canvas.querySelectorAll(".script").forEach(_cbo0mw_20)
    WS.canvas.style.width = Math.max(w + 400, 1200) + "px"
    WS.canvas.style.height = Math.max(h + 400, 900) + "px"
# ---------- palette ----------
STAGE_NO = new Set(["move", "turn_r", "turn_l", "goto_xy", "goto", "glide", "glide_to", "point_dir", "point_towards", "change_x", "set_x", "change_y", "set_y", "bounce", "rotstyle", "x_pos", "y_pos", "direction", "say", "say_for", "think", "think_for", "switch_costume", "next_costume", "change_size", "set_size", "show", "hide", "goto_layer", "move_layers", "costume_val", "size_val", "when_clicked", "when_clone", "create_clone", "delete_clone", "touching", "touching_color", "distance", "set_drag", "pen_stamp", "pen_down", "pen_up", "pen_color", "pen_change", "pen_set", "pen_size_change", "pen_size_set"])
def drawPalette():
    pal = WS.palette
    pal.innerHTML = ""
    t = E.target
    @arrow
    def _cbo0mw_21(cat):
        sec = el("div", "psec")
        sec.dataset.cat = cat
        sec.appendChild(el("h4", "", (("<i style=\"background:" + CATS[cat].color) + "\"></i>") + CATS[cat].name))
        @arrow
        def _cbo0mw_22(ent):
            if ent == "--":
                sec.appendChild(el("div", "psep"))
                return
            if ent == "@makevar":
                const b = el("button", "pbtn", "Make a Variable")
                b.onclick = lambda: makeVarDialog(False)
                sec.appendChild(b)
                return
            if ent == "@makelist":
                const b = el("button", "pbtn", "Make a List")
                b.onclick = lambda: makeVarDialog(True)
                sec.appendChild(b)
                return
            if ent == "@makeblock":
                const b = el("button", "pbtn", "Make a Block")
                b.onclick = lambda: makeBlockDialog()
                sec.appendChild(b)
                return
            ctx = menuCtx()
            if ent == "@vars":
                @arrow
                def _cbo0mw_23(n):
                    row = el("div", "pvar")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not (not (E.proj.monitors["v:" + n] or {}).visible)
                    @arrow
                    def _cbo0mw_24():
                        k = "v:" + n
                        js(r"""const m = E.proj.monitors[k] || (E.proj.monitors[k] = { kind: 'v', name: n, x: 6, y: 6 + Object.keys(E.proj.monitors).length * 26 });""")
                        declare m
                        m.visible = cb.checked
                        E.S.reset()
                        changed()
                    cb.onchange = _cbo0mw_24
                    row.appendChild(cb)
                    row.appendChild(paletteBlock(newBlock("var", {"args": {"name": n}}), True))
                    @arrow
                    def _cbo0mw_25(e):
                        e.preventDefault()
                        @arrow
                        def _cbo0mw_26():
                            pushUndo()
                            del E.proj.vars[n]
                            js(r"""(E.target.vars) && delete E.target.vars[n];""")
                            drawAll()
                        ctxMenu(e, [[("Delete the \"" + n) + "\" variable", _cbo0mw_26]])
                    row.oncontextmenu = _cbo0mw_25
                    sec.appendChild(row)
                ctx.vars.forEach(_cbo0mw_23)
                return
            if ent == "@lists":
                @arrow
                def _cbo0mw_27(n):
                    row = el("div", "pvar")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not (not (E.proj.monitors["l:" + n] or {}).visible)
                    @arrow
                    def _cbo0mw_28():
                        k = "l:" + n
                        js(r"""const m = E.proj.monitors[k] || (E.proj.monitors[k] = { kind: 'l', name: n, x: 6, y: 6 + Object.keys(E.proj.monitors).length * 26 });""")
                        declare m
                        m.visible = cb.checked
                        E.S.reset()
                        changed()
                    cb.onchange = _cbo0mw_28
                    row.appendChild(cb)
                    row.appendChild(paletteBlock(newBlock("list_val", {"args": {"name": n}}), True))
                    @arrow
                    def _cbo0mw_29(e):
                        e.preventDefault()
                        @arrow
                        def _cbo0mw_30():
                            pushUndo()
                            del E.proj.lists[n]
                            js(r"""(E.target.lists) && delete E.target.lists[n];""")
                            drawAll()
                        ctxMenu(e, [[("Delete the \"" + n) + "\" list", _cbo0mw_30]])
                    row.oncontextmenu = _cbo0mw_29
                    sec.appendChild(row)
                ctx.lists.forEach(_cbo0mw_27)
                return
            if ent == "@procs":
                @arrow
                def _cbo0mw_31(p):
                    const b = {"id": uid(), "op": "proc_call", "procId": p.id, "args": {}}
                    @arrow
                    def _cbo0mw_32(q):
                        b.args[q.name] = 0 if (q.type == "n") else ""
                    p.params.forEach(_cbo0mw_32)
                    sec.appendChild(paletteBlock(b))
                Object.values(E.proj.procs).forEach(_cbo0mw_31)
                return
            if t.isStage and STAGE_NO.has(ent):
                return
            if ent == "return":
                # only inside custom blocks, still offered
                pass
            if (ent == "ask") and False:
                return
            sec.appendChild(paletteBlock(newBlock(ent)))
        BL.PALETTE[cat].forEach(_cbo0mw_22)
        pal.appendChild(sec)
    catOrder().forEach(_cbo0mw_21)
    # hide categories that ended up empty
    @arrow
    def _cbo0mw_33(s):
        if s.querySelectorAll(".blk,.pbtn").length == 0:
            s.classList.add("empty")
    pal.querySelectorAll(".psec").forEach(_cbo0mw_33)
def paletteBlock(b, isVar):
    w = el("div", "pblk" + (" isvar" if isVar else ""))
    w.appendChild(blockEl(b))
    w._proto = b
    return w
# ---------- drag and drop ----------
drag = None
def beginDrag(e, block, fromPalette, grabEl):
    rect = grabEl.getBoundingClientRect()
    drag = {"block": block, "fromPalette": fromPalette, "startX": e.clientX, "startY": e.clientY, "ox": e.clientX - rect.left, "oy": e.clientY - rect.top, "moved": False, "id": e.pointerId, "proto": clone(block) if fromPalette else None, "grabEl": grabEl, "loc": None, "target": None}
    window.addEventListener("pointermove", onDragMove)
    window.addEventListener("pointerup", onDragEnd)
    window.addEventListener("pointercancel", onDragEnd)
def startReal():
    d = drag
    d.moved = True
    pushUndo()
    if d.fromPalette:
        d.block = clone(d.proto)
        d.block.id = uid()
        regen(d.block)
    else:
        d.loc = detach(d.block)
        const t = E.target
        drawScripts()
    kind = kindOf(d.block)
    d.kind = kind
    d.ghost = el("div", "ghost")
    d.ghost.appendChild(stackEl(d.block) if ((d.block.next or (kindOf(d.block) == "c")) or True) else blockEl(d.block))
    d.ghost.style.setProperty("--z", E.zoom)
    document.body.appendChild(d.ghost)
    d.ind = el("div", "dropind")
    document.body.appendChild(d.ind)
    document.body.classList.add("dragging")
def regen(b):
    b.id = uid()
    if b.args:
        forin k in b.args:
            const v = b.args[k]
            if (v and ((typeof(v)) == "object")) and v.op:
                regen(v)
    if b.subs:
        forin k in b.subs:
            if b.subs[k]:
                regen(b.subs[k])
    if b.next:
        regen(b.next)
def onDragMove(e):
    d = drag
    if (not d) or (e.pointerId != d.id):
        return
    if not d.moved:
        if Math.hypot(e.clientX - d.startX, e.clientY - d.startY) < 4:
            return
        startReal()
    d.ghost.style.left = (e.clientX - d.ox) + "px"
    d.ghost.style.top = (e.clientY - d.oy) + "px"
    ov = overPalette(e)
    d.ghost.classList.toggle("del", ov)
    d.target = None if ov else findTarget(e)
    showIndicator(d.target)
@arrow
def _cbo0mw_34(e):
    r = WS.palette.getBoundingClientRect()
    r2 = $("#cats").getBoundingClientRect()
    return ((((e.clientX >= r.left) and (e.clientX <= r.right)) and (e.clientY >= r.top)) and (e.clientY <= r.bottom)) or ((((e.clientX >= r2.left) and (e.clientX <= r2.right)) and (e.clientY >= r2.top)) and (e.clientY <= r2.bottom))
overPalette = _cbo0mw_34
def findTarget(e):
    d = drag
    kind = d.kind
    g = d.ghost.getBoundingClientRect()
    wsr = WS.scroll.getBoundingClientRect()
    if (((e.clientX < wsr.left) or (e.clientX > wsr.right)) or (e.clientY < wsr.top)) or (e.clientY > wsr.bottom):
        return None
    if (kind == "rep") or (kind == "bool"):
        let best = None
        let area = 1e9
        @arrow
        def _cbo0mw_35(s):
            p = s._p
            ok = s.classList.contains("filled") or (p and ((kind == "bool") if (p.type == "b") else (True if (((p.type == "n") or (p.type == "s")) or (p.type == "c")) else False)))
            if not ok:
                return
            if (p and (p.type == "b")) and (kind != "bool"):
                return
            if s.classList.contains("filled"):
                const sp = (s._b and OPS[s._b.op]) and OPS[s._b.op].parts.find(lambda q: q.name == s.dataset.slot)
                if (sp and (sp.type == "b")) and (kind != "bool"):
                    return
                if (not sp) and (s._b.op == "proc_call"):
                    const pp = procOf(s._b.procId).params.find(lambda q: q.name == s.dataset.slot)
                    if (pp and (pp.type == "b")) and (kind != "bool"):
                        return
            r = s.getBoundingClientRect()
            pad = 8
            if (((e.clientX >= (r.left - pad)) and (e.clientX <= (r.right + pad))) and (e.clientY >= (r.top - pad))) and (e.clientY <= (r.bottom + pad)):
                const a = r.width * r.height
                if a < area:
                    area = a
                    best = {"type": "slot", "slot": s, "rect": r}
        WS.canvas.querySelectorAll(".slot").forEach(_cbo0mw_35)
        return best
    # stacks: find the nearest connection point
    cands = []
    dTop = d.block
    dLast = lastOf(dTop)
    cap = OPS[dLast.op] and ((OPS[dLast.op].kind == "cap") or OPS[dLast.op].cap)
    isHat = kind == "hat"
    @arrow
    def _cbo0mw_36(be):
        b = be._b
        if not b:
            return
        k = kindOf(b)
        if (k == "rep") or (k == "bool"):
            return
        if be.closest(".slot"):
            return
        r = be.getBoundingClientRect()
        own = ownRect(be)
        if ((not isHat) and (k != "cap")) and (not (OPS[b.op] and OPS[b.op].cap)):
            cands.push({"type": "below", "b": b, "x": r.left, "y": own.bottom})
        if (k == "c") and (not isHat):
            @arrow
            def _cbo0mw_37(s):
                sr = s.getBoundingClientRect()
                cands.push({"type": "sub", "b": b, "key": s.dataset.sub, "x": sr.left, "y": sr.top})
            be.querySelectorAll(":scope > .sub").forEach(_cbo0mw_37)
        if ((((not cap) and be.parentElement.parentElement) and be.parentElement.parentElement.classList.contains("script")) and (be == be.parentElement.firstElementChild)) and (k != "hat"):
            cands.push({"type": "above", "b": b, "x": r.left, "y": r.top, "bottomAnchor": True})
    WS.canvas.querySelectorAll(".blk").forEach(_cbo0mw_36)
    let best = None
    bd = 48 * E.zoom
    @arrow
    def _cbo0mw_38(c):
        px = g.left
        py = g.bottom if (c.type == "above") else g.top
        dist = Math.hypot(px - c.x, py - c.y)
        if dist < bd:
            bd = dist
            best = c
    cands.forEach(_cbo0mw_38)
    return best
def ownRect(be):
    # a block's own box, without the blocks that come after it (those are siblings, so the box already excludes them)
    return be.getBoundingClientRect()
def showIndicator(t):
    ind = drag.ind
    document.querySelectorAll(".slot.hl").forEach(lambda s: s.classList.remove("hl"))
    if not t:
        ind.style.display = "none"
        return
    if t.type == "slot":
        ind.style.display = "none"
        t.slot.classList.add("hl")
        return
    ind.style.display = "block"
    ind.style.left = t.x + "px"
    ind.style.top = (t.y - 2) + "px"
    ind.style.width = "90px"
def onDragEnd(e):
    d = drag
    if (not d) or (e.pointerId != d.id):
        return
    window.removeEventListener("pointermove", onDragMove)
    window.removeEventListener("pointerup", onDragEnd)
    window.removeEventListener("pointercancel", onDragEnd)
    drag = None
    document.body.classList.remove("dragging")
    if not d.moved:
        # a click: run the stack
        if not d.fromPalette:
            runScriptOf(d.block)
        else:
            runLoose(d.block)
        return
    d.ghost.remove()
    d.ind.remove()
    document.querySelectorAll(".slot.hl").forEach(lambda s: s.classList.remove("hl"))
    dropDel = overPalette(e)
    t = E.target
    if dropDel:
        drawAll()
        changed()
        return
    tgt = d.target
    wsr = WS.scroll.getBoundingClientRect()
    if tgt and (tgt.type == "slot"):
        const s = tgt.slot
        const host = s._b
        const name = s.dataset.slot
        const old = host.args[name]
        if (old and ((typeof(old)) == "object")) and old.op:
            t.scripts.push({"x": (((e.clientX - wsr.left) + WS.scroll.scrollLeft) / E.zoom) + 30, "y": (((e.clientY - wsr.top) + WS.scroll.scrollTop) / E.zoom) + 30, "b": old})
        host.args[name] = d.block
    elif tgt and (tgt.type == "below"):
        const b = tgt.b
        const rest = b.next
        b.next = d.block
        const last = lastOf(d.block)
        if rest:
            if OPS[last.op] and ((OPS[last.op].kind == "cap") or OPS[last.op].cap):
                t.scripts.push({"x": 40 + (t.scripts.length * 10), "y": 40, "b": rest})
            else:
                last.next = rest
    elif tgt and (tgt.type == "sub"):
        const b = tgt.b
        b.subs = b.subs or {}
        const rest = b.subs[tgt.key]
        b.subs[tgt.key] = d.block
        const last = lastOf(d.block)
        if rest:
            if OPS[last.op] and ((OPS[last.op].kind == "cap") or OPS[last.op].cap):
                t.scripts.push({"x": 60, "y": 60, "b": rest})
            else:
                last.next = rest
    elif tgt and (tgt.type == "above"):
        const top = tgt.b
        const sc = t.scripts.find(lambda s: s.b == top)
        if sc:
            lastOf(d.block).next = top
            sc.b = d.block
            sc.x = Math.min(sc.x, (((e.clientX - d.ox) - wsr.left) + WS.scroll.scrollLeft) / E.zoom)
    else:
        const x = (((e.clientX - d.ox) - wsr.left) + WS.scroll.scrollLeft) / E.zoom
        const y = (((e.clientY - d.oy) - wsr.top) + WS.scroll.scrollTop) / E.zoom
        if (e.clientX < wsr.left) or (e.clientY < wsr.top):
            # dropped somewhere odd: keep it where it came from if possible
            pass
        t.scripts.push({"x": Math.max(8, x), "y": Math.max(8, y), "b": d.block})
    E.rt._defs = None
    drawScripts()
    changed()
    refreshProcState()
def refreshProcState():
    pass
# arg chips in a "define" hat make new argument reporters
def pointerDownWorkspace(e):
    chip = e.target.closest(".argchip")
    if chip:
        e.preventDefault()
        const b = {"id": uid(), "op": "arg", "args": {"name": chip.dataset.arg}}
        beginDrag(e, b, True, chip)
        drag.proto = b
        return
    if e.target.closest("input,select,textarea,button"):
        return
    be = e.target.closest(".blk")
    if (not be) or (e.button > 0):
        return
    # reporters inside slots are grabbed by themselves; stack blocks take what follows
    node = be
    const b = be._b
    e.preventDefault()
    e.stopPropagation()
    beginDrag(e, b, False, node)
def pointerDownPalette(e):
    if e.target.closest("input,select,button"):
        return
    pb = e.target.closest(".pblk")
    if (not pb) or (e.button > 0):
        return
    e.preventDefault()
    beginDrag(e, pb._proto, True, pb.firstElementChild)
async def runScriptOf(block):
    loc = locate(block)
    if not loc:
        return
    top = block
    t = loc.t
    # find the top of the script this block belongs to
    @arrow
    def _cbo0mw_39(s):
        cfor let b = s.b; b; b = b.next:
            if b == block:
                return True
        return JSON.stringify(s.b).includes(("\"id\":\"" + block.id) + "\"")
    sc = t.scripts.find(_cbo0mw_39)
    if sc:
        top = sc.b
    kind = kindOf(top)
    E.rt.ac()
    E.rt.start()
    if (kind == "rep") or (kind == "bool"):
        const v = E.rt.reporter(top, {"t": t, "frames": [], "warp": 0, "t0": performance.now()})
        bubbleAt(String(U.str(v)), top)
        return
    body = top.next if (kind == "hat") else top
    E.rt.spawn(t, body, top if (kind == "hat") else None)
def runLoose(block):
    t = E.target
    kind = kindOf(block)
    E.rt.ac()
    E.rt.start()
    if (kind == "rep") or (kind == "bool"):
        bubbleAt(String(U.str(E.rt.reporter(block, {"t": t, "frames": [], "warp": 0, "t0": performance.now()}))), None)
    elif kind != "hat":
        E.rt.spawn(t, block, None)
def bubbleAt(text, b):
    e = $("#toast")
    e.textContent = text
    e.classList.add("on")
    clearTimeout(bubbleAt._t)
    bubbleAt._t = setTimeout(lambda: e.classList.remove("on"), 1800)
# ---------- context menu ----------
def ctxMenu(e, items):
    closeCtx()
    m = el("div", "ctx")
    @arrow
    def _cbo0mw_40(it):
        if it == "-":
            m.appendChild(el("div", "sep"))
            return
        b = el("button", "", esc(it[0]))
        @arrow
        def _cbo0mw_41():
            closeCtx()
            it[1]()
        b.onclick = _cbo0mw_41
        m.appendChild(b)
    items.forEach(_cbo0mw_40)
    m.style.left = Math.min(e.clientX, innerWidth - 200) + "px"
    m.style.top = Math.min(e.clientY, (innerHeight - (items.length * 32)) - 10) + "px"
    document.body.appendChild(m)
    @arrow
    def _cbo0mw_42():
        @arrow
        def _cbo0mw_43(e):
            if m.contains(e.target):
                return
            window.removeEventListener("pointerdown", h, True)
            closeCtx()
        h = _cbo0mw_43
        window.addEventListener("pointerdown", h, True)
    setTimeout(_cbo0mw_42, 0)
@arrow
def _cbo0mw_44():
    document.querySelectorAll(".ctx").forEach(lambda x: x.remove())
closeCtx = _cbo0mw_44
def wsContext(e):
    e.preventDefault()
    be = e.target.closest(".blk")
    if be and (not e.target.closest(".pblk")):
        const b = be._b
        const items = [["Duplicate", lambda: duplicate(b)], ["Delete block", lambda: deleteOne(b)]]
        if b.op == "proc_def":
            items.unshift(["Edit this block", lambda: makeBlockDialog(procOf(b.procId))])
        ctxMenu(e, items)
        return
    ctxMenu(e, [["Undo", undo], ["Redo", redo], "-", ["Clean up blocks", cleanUp]])
def duplicate(b):
    pushUndo()
    c = clone(b)
    regen(c)
    loc = locate(b)
    @arrow
    def _cbo0mw_45(s):
        return JSON.stringify(s.b).includes(("\"id\":\"" + b.id) + "\"")
    sc = loc and loc.t.scripts.find(_cbo0mw_45)
    x = (sc.x if sc else 40) + 40
    y = (sc.y if sc else 40) + 40
    cc = c
    E.target.scripts.push({"x": x, "y": y, "b": cc})
    drawScripts()
    changed()
def deleteOne(b):
    pushUndo()
    loc = locate(b)
    if not loc:
        return
    nxt = b.next
    b.next = None
    if loc.kind == "top":
        if nxt:
            loc.script.b = nxt
        else:
            loc.t.scripts.splice(loc.t.scripts.indexOf(loc.script), 1)
    elif loc.kind == "next":
        loc.parent.next = nxt
    elif loc.kind == "sub":
        loc.parent.subs[loc.key] = nxt
    elif loc.kind == "arg":
        loc.parent.args[loc.key] = ""
    drawScripts()
    changed()
def cleanUp():
    pushUndo()
    y = 20
    @arrow
    def _cbo0mw_46(sc):
        sc.x = 20
        sc.y = y
        d = el("div", "script")
        d.appendChild(stackEl(sc.b))
        d.style.cssText = "position:absolute;visibility:hidden"
        WS.canvas.appendChild(d)
        y += d.offsetHeight + 24
        d.remove()
    E.target.scripts.sort(lambda a, b: a.y - b.y).forEach(_cbo0mw_46)
    drawScripts()
    changed()
# ---------- dialogs ----------
def modal(title, body, buttons):
    back = el("div", "modal-back")
    m = el("div", "modal")
    m.appendChild(el("h3", "", esc(title)))
    m.appendChild(body)
    bar = el("div", "modal-bar")
    @arrow
    def _cbo0mw_47(b):
        x = el("button", "btn " + (b.cls or ""), esc(b.label))
        @arrow
        def _cbo0mw_48():
            if b.run and (b.run() == False):
                return
            back.remove()
        x.onclick = _cbo0mw_48
        bar.appendChild(x)
    (buttons or []).forEach(_cbo0mw_47)
    m.appendChild(bar)
    back.appendChild(m)
    @arrow
    def _cbo0mw_49(e):
        if e.target == back:
            back.remove()
    back.addEventListener("pointerdown", _cbo0mw_49)
    document.body.appendChild(back)
    @arrow
    def _cbo0mw_50():
        f = m.querySelector("input,select")
        if f:
            f.focus()
    setTimeout(_cbo0mw_50, 0)
    return back
def makeVarDialog(list):
    body = el("div", "form")
    body.innerHTML = ("<label>" + ("List" if list else "Variable")) + " name<input id=\"mv-name\" type=\"text\" maxlength=\"40\"></label><label class=\"chk\"><input type=\"radio\" name=\"sc\" value=\"all\" checked> For all sprites</label><label class=\"chk\"><input type=\"radio\" name=\"sc\" value=\"me\"> For this sprite only</label>"
    if E.target.isStage:
        body.querySelector("[value=me]").parentElement.style.display = "none"
    @arrow
    def _cbo0mw_51():
        n = body.querySelector("#mv-name").value.trim()
        if not n:
            return False
        here = E.target if (body.querySelector("[name=sc]:checked").value == "me") else E.proj
        key = "lists" if list else "vars"
        if (n in E.proj.vars) or (n in E.proj.lists):
            alert("That name is already used!")
            return False
        pushUndo()
        here[key][n] = [] if list else 0
        drawAll()
        changed()
    modal("Make a " + ("List" if list else "Variable"), body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": _cbo0mw_51}])
def makeBlockDialog(existing):
    params = existing.params.map(lambda p: Object.assign({}, p)) if existing else []
    body = el("div", "form")
    @arrow
    def _cbo0mw_52():
        body.innerHTML = ((("<label>Block name<input id=\"mb-name\" type=\"text\" maxlength=\"40\" value=\"" + esc(existing.name if existing else "")) + "\"></label><div class=\"chips\">") + params.map(lambda p, i: ((((((("<span class=\"pchip\">" + esc(p.name)) + " <small>") + ("number" if (p.type == "n") else ("true/false" if (p.type == "b") else "text"))) + "</small><button data-i=\"") + i) + "\" aria-label=\"Remove\">") + ic("x", 12)) + "</button></span>").join("")) + "</div><div class=\"addrow\"><input id=\"mb-pn\" type=\"text\" placeholder=\"Input name\" maxlength=\"20\"><button class=\"btn\" data-t=\"n\">+ number</button><button class=\"btn\" data-t=\"s\">+ text</button><button class=\"btn\" data-t=\"b\">+ true/false</button></div><label>Kind <select id=\"mb-kind\"><option value=\"stack\">Does something (stack block)</option><option value=\"reporter\">Gives a value (round)</option><option value=\"bool\">Gives true / false</option></select></label><label class=\"chk\"><input id=\"mb-warp\" type=\"checkbox\"> Run without screen refresh</label>"
        body.querySelector("#mb-kind").value = existing.kind if existing else "stack"
        body.querySelector("#mb-warp").checked = (not (not existing.warp)) if existing else True
        @arrow
        def _cbo0mw_53(b):
            @arrow
            def _cbo0mw_54():
                n = body.querySelector("#mb-pn").value.trim().replace(regex("\\s+", "g"), "_")
                if (not n) or params.some(lambda p: p.name == n):
                    return
                nm = body.querySelector("#mb-name").value
                k = body.querySelector("#mb-kind").value
                w = body.querySelector("#mb-warp").checked
                params.push({"name": n, "type": b.dataset.t})
                draw()
                body.querySelector("#mb-name").value = nm
                body.querySelector("#mb-kind").value = k
                body.querySelector("#mb-warp").checked = w
            b.onclick = _cbo0mw_54
        body.querySelectorAll(".addrow button").forEach(_cbo0mw_53)
        @arrow
        def _cbo0mw_55(b):
            @arrow
            def _cbo0mw_56():
                nm = body.querySelector("#mb-name").value
                k = body.querySelector("#mb-kind").value
                w = body.querySelector("#mb-warp").checked
                params.splice(+b.dataset.i, 1)
                draw()
                body.querySelector("#mb-name").value = nm
                body.querySelector("#mb-kind").value = k
                body.querySelector("#mb-warp").checked = w
            b.onclick = _cbo0mw_56
        body.querySelectorAll(".pchip button").forEach(_cbo0mw_55)
    draw = _cbo0mw_52
    draw()
    @arrow
    def _cbo0mw_57():
        n = body.querySelector("#mb-name").value.trim()
        if not n:
            return False
        pushUndo()
        if existing:
            existing.name = n
            existing.params = params
            existing.kind = body.querySelector("#mb-kind").value
            existing.warp = body.querySelector("#mb-warp").checked
            # keep existing calls in step
            @arrow
            def _cbo0mw_58(b):
                if (b.op == "proc_call") and (b.procId == existing.id):
                    const na = {}
                    @arrow
                    def _cbo0mw_59(p):
                        na[p.name] = b.args[p.name] if (p.name in b.args) else (0 if (p.type == "n") else "")
                    params.forEach(_cbo0mw_59)
                    b.args = na
            allBlocks(_cbo0mw_58)
        else:
            const id = "p" + Math.random().toString(36).slice(2, 8)
            E.proj.procs[id] = {"id": id, "name": n, "params": params, "kind": body.querySelector("#mb-kind").value, "warp": body.querySelector("#mb-warp").checked}
            E.target.scripts.push({"x": 30 + (E.target.scripts.length * 10), "y": 30, "b": {"id": uid(), "op": "proc_def", "procId": id, "args": {}}})
        drawAll()
        changed()
        selectCat("myblocks")
    modal("Edit the block" if existing else "Make a Block", body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": _cbo0mw_57}])
# ---------- sprites ----------
def drawSprites():
    box = $("#sprites")
    box.innerHTML = ""
    @arrow
    def _cbo0mw_60(s):
        tile = el("div", "tile" + (" on" if (E.target == s) else ""))
        tile.dataset.id = s.id
        c = s.costumes[s.cur]
        tile.innerHTML = ((("<div class=\"th\">" + ((("<img alt=\"\" src=\"" + c.src) + "\">") if c else "")) + "</div><span>") + esc(s.name)) + "</span>"
        tile.onclick = lambda: selectTarget(s)
        @arrow
        def _cbo0mw_61(e):
            e.preventDefault()
            ctxMenu(e, [["Duplicate", lambda: duplicateSprite(s)], ["Delete", lambda: deleteSprite(s)]])
        tile.oncontextmenu = _cbo0mw_61
        box.appendChild(tile)
    sprites().forEach(_cbo0mw_60)
    st = E.proj.targets[0]
    stt = $("#stagetile")
    sc = st.costumes[st.cur]
    stt.className = "stagetile" + (" on" if (E.target == st) else "")
    stt.innerHTML = ((((("<div class=\"th\">" + ((("<img alt=\"\" src=\"" + sc.src) + "\">") if sc else "")) + "</div><span>Stage</span><small>") + st.costumes.length) + " backdrop") + ("" if (st.costumes.length == 1) else "s")) + "</small>"
    stt.onclick = lambda: selectTarget(st)
    drawProps()
def drawProps():
    t = E.target
    box = $("#props")
    if t.isStage:
        box.innerHTML = "<div class=\"pr-row\"><b>Stage</b></div>"
        return
    box.innerHTML = ((((((((((((("<label>Sprite<input id=\"p-name\" type=\"text\" value=\"" + esc(t.name)) + "\"></label><label>x<input id=\"p-x\" type=\"number\" value=\"") + Math.round(t.x)) + "\"></label><label>y<input id=\"p-y\" type=\"number\" value=\"") + Math.round(t.y)) + "\"></label><label>Size<input id=\"p-size\" type=\"number\" value=\"") + Math.round(t.size)) + "\"></label><label>Direction<input id=\"p-dir\" type=\"number\" value=\"") + Math.round(t.dir)) + "\"></label><label class=\"chk\"><input id=\"p-vis\" type=\"checkbox\"") + (" checked" if t.visible else "")) + "> Show</label><label class=\"chk\"><input id=\"p-drag\" type=\"checkbox\"") + (" checked" if t.drag else "")) + "> Draggable</label>"
    @arrow
    def _cbo0mw_62(id, fn):
        x = box.querySelector(id)
        @arrow
        def _cbo0mw_63():
            fn(x)
            E.rt.render()
            E.dirty = True
            scheduleSave()
        x.addEventListener("input", _cbo0mw_63)
    bind = _cbo0mw_62
    @arrow
    def _cbo0mw_64(x):
        n = x.value.trim()
        if n and (not sprites().some(lambda s: (s != t) and (s.name == n))):
            const old = t.name
            t.name = n
            renameRefs(old, n)
            const tn = $("#sprites .tile.on span")
            if tn:
                tn.textContent = n
    bind("#p-name", _cbo0mw_64)
    @arrow
    def _cbo0mw_65(x):
        t.x = Number(x.value) or 0
    bind("#p-x", _cbo0mw_65)
    @arrow
    def _cbo0mw_66(x):
        t.y = Number(x.value) or 0
    bind("#p-y", _cbo0mw_66)
    @arrow
    def _cbo0mw_67(x):
        t.size = Math.max(5, Math.min(540, Number(x.value) or 100))
    bind("#p-size", _cbo0mw_67)
    @arrow
    def _cbo0mw_68(x):
        t.dir = U.wrapDir(Number(x.value) or 0)
    bind("#p-dir", _cbo0mw_68)
    @arrow
    def _cbo0mw_69(x):
        t.visible = x.checked
    bind("#p-vis", _cbo0mw_69)
    @arrow
    def _cbo0mw_70(x):
        t.drag = x.checked
    bind("#p-drag", _cbo0mw_70)
def renameRefs(a, b):
    @arrow
    def _cbo0mw_71(blk):
        if blk.args:
            forin k in blk.args:
                if (blk.args[k] == a) and ["to", "what", "of", "target"].includes(k):
                    blk.args[k] = b
    allBlocks(_cbo0mw_71)
def selectTarget(t):
    E.target = t
    if (E.tab == "sounds") and False:
        pass
    drawAll()
def addSprite(name):
    pushUndo()
    s = LIB.spriteNamed(name)
    n = s.name
    i = 2
    while sprites().some(lambda q: q.name == n):
        js(r"""n = s.name + i++;""")
    s.name = n
    s.x = Math.round((Math.random() * 200) - 100)
    s.y = Math.round((Math.random() * 120) - 60)
    s.layer = Math.max(0, *targets().map(lambda q: q.layer or 0)) + 1
    E.proj.targets.push(s)
    E.rt._initTarget(s)
    @arrow
    def _cbo0mw_72():
        E.rt.render()
        drawSprites()
    E.rt.preload(s).then(_cbo0mw_72)
    E.target = s
    drawAll()
    changed()
def deleteSprite(s):
    if not confirm(("Delete the sprite \"" + s.name) + "\"?"):
        return
    pushUndo()
    E.proj.targets = E.proj.targets.filter(lambda t: t != s)
    E.rt.targets = E.proj.targets
    E.target = E.proj.targets[1] or E.proj.targets[0]
    drawAll()
    changed()
def duplicateSprite(s):
    c = clone(s)
    c.id = "s" + uid()
    n = s.name + "2"
    i = 3
    while sprites().some(lambda q: q.name == n):
        js(r"""n = s.name + i++;""")
    c.name = n
    regenScripts(c)
    c.x += 20
    c.y -= 20
    E.proj.targets.push(c)
    E.rt._initTarget(c)
    @arrow
    def _cbo0mw_73():
        E.rt.render()
        drawSprites()
    E.rt.preload(c).then(_cbo0mw_73)
    E.target = c
    drawAll()
    changed()
def regenScripts(t):
    t.scripts.forEach(lambda s: regen(s.b))
def spriteLibrary():
    body = el("div", "libgrid")
    @arrow
    def _cbo0mw_74(d):
        c = LIB.costumeOf(d[1][0])
        b = el("button", "libitem", ((("<img alt=\"\" src=\"" + c.src) + "\"><span>") + esc(d[0])) + "</span>")
        @arrow
        def _cbo0mw_75():
            back.remove()
            addSprite(d[0])
        b.onclick = _cbo0mw_75
        body.appendChild(b)
    LIB.SPRITES.forEach(_cbo0mw_74)
    back = modal("Choose a sprite", body, [{"label": "Close"}])
def paintNewSprite():
    pushUndo()
    s = LIB.spriteNamed("Ball", {"name": "Sprite"})
    n = "Sprite"
    i = 2
    while sprites().some(lambda q: q.name == n):
        js(r"""n = 'Sprite' + i++;""")
    s.name = n
    s.costumes = [blankVector("costume1")]
    s.layer = Math.max(0, *targets().map(lambda q: q.layer or 0)) + 1
    E.proj.targets.push(s)
    E.rt._initTarget(s)
    E.rt.preload(s)
    E.target = s
    E.tab = "costumes"
    drawAll()
    changed()
def blankVector(name):
    return {"name": name, "src": "data:image/svg+xml;charset=utf-8," + encodeURIComponent("<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 2 2\" width=\"2\" height=\"2\"/>"), "w": 2, "h": 2, "cx": 1, "cy": 1, "res": 1, "kind": "vector", "vec": {"objs": [], "ox": 0, "oy": 0}}
def blankPng():
    c = document.createElement("canvas")
    c.width = 2
    c.height = 2
    return c.toDataURL("image/png")
def uploadSprite():
    inp = el("input")
    inp.type = "file"
    inp.accept = "image/*"
    @arrow
    def _cbo0mw_76():
        f = inp.files[0]
        if not f:
            return
        @arrow
        def _cbo0mw_77(c):
            pushUndo()
            s = LIB.spriteNamed("Ball", {"name": f.name.replace(regex("\\.[^.]+$", ""), "").slice(0, 24) or "Sprite"})
            s.costumes = [c]
            s.layer = Math.max(0, *targets().map(lambda q: q.layer or 0)) + 1
            n = s.name
            i = 2
            while sprites().some(lambda q: q.name == n):
                js(r"""n = s.name + i++;""")
            s.name = n
            E.proj.targets.push(s)
            E.rt._initTarget(s)
            @arrow
            def _cbo0mw_78():
                E.rt.render()
                drawSprites()
            E.rt.preload(s).then(_cbo0mw_78)
            E.target = s
            drawAll()
            changed()
        readCostume(f).then(_cbo0mw_77)
    inp.onchange = _cbo0mw_76
    inp.click()
def readCostume(file):
    @arrow
    def _cbo0mw_79(res, rej):
        r = new FileReader()
        @arrow
        def _cbo0mw_80():
            src = r.result
            im = new Image()
            @arrow
            def _cbo0mw_81():
                big = Math.max(im.naturalWidth, im.naturalHeight)
                w = im.naturalWidth or 64
                h = im.naturalHeight or 64
                out = src
                if (file.type != "image/svg+xml") and (big > 960):
                    const k = 960 / big
                    const c = document.createElement("canvas")
                    c.width = Math.round(w * k)
                    c.height = Math.round(h * k)
                    c.getContext("2d").drawImage(im, 0, 0, c.width, c.height)
                    out = c.toDataURL("image/png")
                    w = c.width
                    h = c.height
                sc = Math.min(1, 480 / w, 360 / h)
                res({"name": file.name.replace(regex("\\.[^.]+$", ""), "").slice(0, 24) or "costume", "src": out, "w": w * sc, "h": h * sc, "cx": (w * sc) / 2, "cy": (h * sc) / 2, "res": 1})
            im.onload = _cbo0mw_81
            im.onerror = lambda: rej(new Error("That picture could not be read"))
            im.src = src
        r.onload = _cbo0mw_80
        r.onerror = rej
        r.readAsDataURL(file)
    return new Promise(_cbo0mw_79)
def backdropLibrary():
    body = el("div", "libgrid")
    @arrow
    def _cbo0mw_82(d):
        b = el("button", "libitem wide", ((("<img alt=\"\" src=\"" + LIB.svgUri(d[1])) + "\"><span>") + esc(d[0])) + "</span>")
        @arrow
        def _cbo0mw_83():
            back.remove()
            st = E.proj.targets[0]
            pushUndo()
            c = LIB.backdrop(d[0])
            n = c.name
            i = 2
            while st.costumes.some(lambda q: q.name == n):
                js(r"""n = d[0] + i++;""")
            c.name = n
            st.costumes.push(c)
            st.cur = st.costumes.length - 1
            @arrow
            def _cbo0mw_84():
                E.rt.render()
                drawAll()
            E.rt.preload(st).then(_cbo0mw_84)
            changed()
        b.onclick = _cbo0mw_83
        body.appendChild(b)
    LIB.BACKDROPS.forEach(_cbo0mw_82)
    back = modal("Choose a backdrop", body, [{"label": "Close"}])
# ---------- tabs and categories ----------
def selectCat(cat):
    E.cat = cat
    if E.tab != "code":
        setTab("code")
    sec = WS.palette.querySelector((".psec[data-cat=\"" + cat) + "\"]")
    if sec:
        WS.palette.scrollTop = sec.offsetTop - WS.palette.offsetTop
    drawCats()
# ---------- extensions ----------
catOrder = lambda: BL.ORDER.concat((E.proj.exts or []).filter(lambda id: CATS[id]))
def usesExt(id):
    n = 0
    @arrow
    def _cbo0mw_85(b):
        if OPS[b.op] and (OPS[b.op].ext == id):
            n += 1
    allBlocks(_cbo0mw_85)
    return n
def removeExt(id):
    n = usesExt(id)
    if n and (not confirm(((("Blocks from " + CATS[id].name) + " are used in this project (") + n) + "). Remove the extension and those blocks?")):
        return
    pushUndo()
    if n:
        @arrow
        def _cbo0mw_86(b):
            cfor let p = None, c = b; c; p = c, c = c.next:
                # handled below
                pass
        const kill = _cbo0mw_86
        @arrow
        def _cbo0mw_87(t):
            t.scripts = t.scripts.filter(lambda sc: not (OPS[sc.b.op] and (OPS[sc.b.op].ext == id)))
        realTargets().forEach(_cbo0mw_87)
        stripExt(id)
    E.proj.exts = E.proj.exts.filter(lambda x: x != id)
    if E.cat == id:
        E.cat = "motion"
    drawAll()
    changed()
def stripExt(id):
    # take extension blocks out of the middle of scripts and out of slots
    @arrow
    def _cbo0mw_88(b):
        while (b and OPS[b.op]) and (OPS[b.op].ext == id):
            b = b.next
        if not b:
            return None
        if b.args:
            forin k in b.args:
                const v = b.args[k]
                if (((v and ((typeof(v)) == "object")) and v.op) and OPS[v.op]) and (OPS[v.op].ext == id):
                    b.args[k] = ""
                elif (v and ((typeof(v)) == "object")) and v.op:
                    b.args[k] = clean(v) or ""
        if b.subs:
            forin k in b.subs:
                b.subs[k] = clean(b.subs[k])
        b.next = clean(b.next)
        return b
    clean = _cbo0mw_88
    @arrow
    def _cbo0mw_89(t):
        @arrow
        def _cbo0mw_90(sc):
            sc.b = clean(sc.b)
            return sc
        t.scripts = t.scripts.map(_cbo0mw_90).filter(lambda sc: sc.b)
    realTargets().forEach(_cbo0mw_89)
def addExt(id):
    E.proj.exts = E.proj.exts or []
    if not E.proj.exts.includes(id):
        pushUndo()
        E.proj.exts.push(id)
        changed()
    E.cat = id
    drawAll()
    setTimeout(lambda: selectCat(id), 0)
def extensionScreen():
    closeCtx()
    old = $("#extscreen")
    if old:
        old.remove()
    groups = ["All"].concat([*new Set(BL.EXTS.map(lambda x: x.group))])
    group = "All"
    back = el("div", "extscreen")
    back.id = "extscreen"
    back.setAttribute("role", "dialog")
    back.setAttribute("aria-label", "Choose an Extension")
    head = el("header", "exthead", ("<button class=\"extclose\" aria-label=\"Close\">" + ic("arrow-left", 20)) + "</button><h2>Choose an Extension</h2>")
    side = el("aside", "extside")
    grid = el("main", "extgrid")
    @arrow
    def _cbo0mw_91():
        side.innerHTML = ""
        @arrow
        def _cbo0mw_92(g):
            n = BL.EXTS.length if (g == "All") else BL.EXTS.filter(lambda x: x.group == g).length
            b = el("button", "extgroup" + (" on" if (g == group) else ""), ((esc(g) + "<small>") + n) + "</small>")
            @arrow
            def _cbo0mw_93():
                group = g
                draw()
            b.onclick = _cbo0mw_93
            side.appendChild(b)
        groups.forEach(_cbo0mw_92)
        grid.innerHTML = ""
        @arrow
        def _cbo0mw_94(x):
            on = (E.proj.exts or []).includes(x.id)
            c = el("button", "extcard" + (" added" if on else ""), (((((((((((("<div class=\"exttile\" style=\"--band:" + (x.band or x.dark)) + ";--tile:") + x.color) + "\"><div class=\"extinner\"><span class=\"extglyph") + (" px" if (x.id == "vectors") else "")) + "\">") + esc(x.glyph)) + "</span></div></div><div class=\"exttext\"><b>") + esc(x.name)) + "</b><span>") + esc(x.desc)) + "</span></div>") + ((("<em class=\"extbadge\">" + ic("check", 14)) + " Added</em>") if on else ""))
            @arrow
            def _cbo0mw_95():
                back.remove()
                addExt(x.id)
                toast((x.name + " is already added!") if on else (("Added " + x.name) + "!"))
            c.onclick = _cbo0mw_95
            grid.appendChild(c)
        BL.EXTS.filter(lambda x: (group == "All") or (x.group == group)).forEach(_cbo0mw_94)
    draw = _cbo0mw_91
    draw()
    back.append(head, el("div", "extbody"))
    back.querySelector(".extbody").append(side, grid)
    back.querySelector(".extclose").onclick = lambda: back.remove()
    @arrow
    def _cbo0mw_96(e):
        if e.key == "Escape":
            back.remove()
    back.addEventListener("keydown", _cbo0mw_96)
    $("#app").appendChild(back)
    back.tabIndex = -1
    back.focus()
def drawCats():
    box = $("#cats")
    box.innerHTML = ""
    @arrow
    def _cbo0mw_97(c):
        b = el("button", ("cat" + (" on" if (E.cat == c) else "")) + (" ext" if CATS[c].ext else ""), ((((("<i style=\"background:" + CATS[c].color) + "\">") + ic(CATS[c].icon, 14)) + "</i><span>") + CATS[c].name) + "</span>")
        b.onclick = lambda: selectCat(c)
        if CATS[c].ext:
            @arrow
            def _cbo0mw_98(e):
                e.preventDefault()
                ctxMenu(e, [[("Remove the " + CATS[c].name) + " extension", lambda: removeExt(c)]])
            b.oncontextmenu = _cbo0mw_98
        box.appendChild(b)
    catOrder().forEach(_cbo0mw_97)
    ab = el("button", "cat addext", ("<i>" + ic("plus", 16)) + "</i><span>Add Extension</span>")
    ab.title = "Add an extension"
    ab.onclick = extensionScreen
    box.appendChild(ab)
def setTab(t):
    if ((E.tab == "costumes") and (t != "costumes")) and window.TidepoolPaint:
        window.TidepoolPaint.flush()
    E.tab = t
    document.querySelectorAll(".tabbtn").forEach(lambda b: b.classList.toggle("on", b.dataset.t == t))
    @arrow
    def _cbo0mw_99(p):
        p.hidden = p.dataset.t != t
    document.querySelectorAll(".tabpane").forEach(_cbo0mw_99)
    cb = document.querySelector(".tabbtn[data-t=costumes] span")
    if cb:
        cb.textContent = "Backdrops" if (E.target and E.target.isStage) else "Costumes"
    if (t == "costumes") and window.TidepoolPaint:
        window.TidepoolPaint.show(E)
    if (t == "sounds") and window.TidepoolPaint:
        window.TidepoolPaint.showSounds(E)
def drawAll():
    drawCats()
    drawPalette()
    drawScripts()
    drawSprites()
    E.S.reset()
    E.rt.render()
    setTab(E.tab)
# ---------- project files ----------
async def loadProject(p, keepName):
    E.rt.stopAll()
    p.targets = p.targets or [LIB.stage()]
    if not p.targets[0].isStage:
        p.targets.unshift(LIB.stage())
    @arrow
    def _cbo0mw_100(t):
        (t.scripts or []).forEach(lambda s: ensureIds(s.b))
    p.targets.forEach(_cbo0mw_100)
    p.exts = p.exts.filter(lambda id: CATS[id]) if Array.isArray(p.exts) else []
    @arrow
    def _cbo0mw_101(b):
        cfor ; b; b = b.next:
            const o = OPS[b.op]
            if (o and o.ext) and (not p.exts.includes(o.ext)):
                p.exts.push(o.ext)
            if b.args:
                forin k in b.args:
                    const v = b.args[k]
                    if (v and ((typeof(v)) == "object")) and v.op:
                        seen(v)
            if b.subs:
                forin k in b.subs:
                    seen(b.subs[k])
    seen = _cbo0mw_101
    p.targets.forEach(lambda t: (t.scripts or []).forEach(lambda s: seen(s.b)))
    E.proj = p
    E.undo = []
    E.redo = []
    await E.rt.load(p)
    E.target = p.targets[1] or p.targets[0]
    E.tab = "code"
    $("#pname").value = p.name or "Untitled"
    drawAll()
    E.dirty = False
def ensureIds(b):
    cfor ; b; b = b.next:
        if not b.id:
            b.id = uid()
        if b.args:
            forin k in b.args:
                const v = b.args[k]
                if (v and ((typeof(v)) == "object")) and v.op:
                    ensureIds(v)
        if b.subs:
            forin k in b.subs:
                ensureIds(b.subs[k])
def download(name, text, type):
    a = el("a")
    a.href = URL.createObjectURL(new Blob([text], {"type": type or "application/json"}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    @arrow
    def _cbo0mw_102():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbo0mw_102, 500)
safeName = lambda: (E.proj.name or "project").replace(regex("[^\\w\\- ]+", "g"), "").trim() or "project"
def saveFile():
    E.proj.name = $("#pname").value or "Untitled"
    download(safeName() + ".tide", E.rt.save())
    E.dirty = False
def openFile():
    inp = el("input")
    inp.type = "file"
    inp.accept = ".tide,.json,application/json"
    @arrow
    async def _cbo0mw_103():
        f = inp.files[0]
        if not f:
            return
        try:
            const p = JSON.parse(await f.text())
            if not p.targets:
                raise new Error("not a Tidepool project")
            await loadProject(p)
            toast(("Opened " + (p.name or f.name)) + "!")
        except Exception as e:
            alert("That file could not be opened: " + e.message)
    inp.onchange = _cbo0mw_103
    inp.click()
async def exportPlayer():
    E.proj.name = $("#pname").value or "Untitled"
    get = lambda f: fetch(f).then(lambda r: r.text())
    rt, bl0, ex, ex2, st, css = await Promise.all([get("runtime.js"), get("blocks.js"), get("extensions.js"), get("extensions2.js"), get("stage.js"), get("tidepool.css")])
    bl = (((bl0 + "\n") + ex) + "\n") + ex2
    data = E.rt.save().replace(regex("<", "g"), "\\u003c")
    html = ((((((((((((("<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(E.proj.name)) + "</title><style>") + css) + "</style></head><body class=\"player\"><div class=\"pbar\"><button id=\"pg\" aria-label=\"Green flag\">&#9873;</button><button id=\"ps\" aria-label=\"Stop\">&#9632;</button><span>") + esc(E.proj.name)) + "</span><em>Made with Tidepool</em></div><div id=\"stage\"></div><script>") + rt.replace(regex("<\\/script>", "g"), "<\\/script>")) + "\n") + bl.replace(regex("<\\/script>", "g"), "<\\/script>")) + "\n") + st.replace(regex("<\\/script>", "g"), "<\\/script>")) + "\nconst S=TidepoolStage.create(document.getElementById(\"stage\"),{captureKeys:true,dragMonitors:false});S.rt.load(") + data) + ").then(()=>{S.reset();S.rt.start();});document.getElementById(\"pg\").onclick=()=>{S.rt.green();S.canvas.focus();};document.getElementById(\"ps\").onclick=()=>{S.rt.stopAll();};</script></body></html>"
    download(safeName() + ".html", html, "text/html")
    toast("Saved a player page you can open anywhere!")
saveT = 0
def scheduleSave():
    clearTimeout(saveT)
    @arrow
    def _cbo0mw_104():
        try:
            localStorage.setItem("tidepool_autosave", E.rt.save())
        except Exception as e:
            pass
    saveT = setTimeout(_cbo0mw_104, 1500)
def toast(m):
    e = $("#toast")
    e.textContent = m
    e.classList.add("on")
    clearTimeout(toast._t)
    toast._t = setTimeout(lambda: e.classList.remove("on"), 2200)
E.toast = toast
E.drawAll = drawAll
E.drawSprites = drawSprites
E.changed = changed
E.pushUndo = pushUndo
E.modal = modal
E.ctxMenu = ctxMenu
E.readCostume = readCostume
E.ic = ic
E.esc = esc
E.el = el
E.clone = clone
# ---------- menus and top bar ----------
def menu(btn, items):
    @arrow
    def _cbo0mw_105(e):
        e.stopPropagation()
        r = btn.getBoundingClientRect()
        ctxMenu({"clientX": r.left, "clientY": r.bottom + 4}, items())
    btn.onclick = _cbo0mw_105
def setupTop():
    @arrow
    def _cbo0mw_107():
        @arrow
        def _cbo0mw_108():
            if (not E.dirty) or confirm("Start a new project? Unsaved changes will be lost."):
                loadProject(LIB.blank())
        return [["New project", _cbo0mw_108], ["Open from your computer...", openFile], ["Save to your computer", saveFile], "-", ["Save as a web page (player)", exportPlayer]]
    menu($("#mFile"), _cbo0mw_107)
    @arrow
    def _cbo0mw_112():
        @arrow
        def _cbo0mw_114(n):
            @arrow
            def _cbo0mw_115():
                if (not E.dirty) or confirm("Open the example? Unsaved changes will be lost."):
                    loadProject(LIB.EXAMPLES[n]())
            return [n, _cbo0mw_115]
        return Object.keys(LIB.EXAMPLES).map(_cbo0mw_114)
    menu($("#mExamples"), _cbo0mw_112)
    @arrow
    def _cbo0mw_119():
        @arrow
        def _cbo0mw_120():
            E.rt.turbo = not E.rt.turbo
            E.proj.settings.turbo = E.rt.turbo
            toast(("Turbo mode " + ("on" if E.rt.turbo else "off")) + "!")
        @arrow
        def _cbo0mw_121():
            E.rt.fps = 60 if (E.rt.fps == 30) else 30
            E.proj.settings.fps = E.rt.fps
            toast(("Running at " + E.rt.fps) + " frames a second!")
        @arrow
        def _cbo0mw_122():
            E.rt.maxClones = 1000 if (E.rt.maxClones == 300) else 300
        return [[("Turn off" if E.rt.turbo else "Turn on") + " turbo mode", _cbo0mw_120], [((("Frame rate: " + E.rt.fps) + " (switch to ") + (60 if (E.rt.fps == 30) else 30)) + ")", _cbo0mw_121], [((("Clone limit: " + E.rt.maxClones) + " (switch to ") + (1000 if (E.rt.maxClones == 300) else 300)) + ")", _cbo0mw_122]]
    menu($("#mSettings"), _cbo0mw_119)
    @arrow
    def _cbo0mw_123():
        E.rt.green()
        E.S.canvas.focus()
    $("#bFlag").onclick = _cbo0mw_123
    @arrow
    def _cbo0mw_124():
        E.rt.stopAll()
        E.S.drawMonitors()
    $("#bStop").onclick = _cbo0mw_124
    @arrow
    def _cbo0mw_125():
        E.stageMode = "small" if (E.stageMode == "normal") else "normal"
        document.body.dataset.stage = E.stageMode
    $("#bSize").onclick = _cbo0mw_125
    @arrow
    def _cbo0mw_126():
        box = $("#stagewrap")
        if document.fullscreenElement:
            document.exitFullscreen()
        else:
            box.requestFullscreen and box.requestFullscreen()
    $("#bFull").onclick = _cbo0mw_126
    @arrow
    def _cbo0mw_127():
        E.proj.name = $("#pname").value
        scheduleSave()
    $("#pname").addEventListener("input", _cbo0mw_127)
    @arrow
    def _cbo0mw_128(e):
        r = e.currentTarget.getBoundingClientRect()
        ctxMenu({"clientX": r.left - 120, "clientY": r.top - 130}, [["Choose a sprite", spriteLibrary], ["Paint", paintNewSprite], ["Upload a picture", uploadSprite], ["Surprise me", lambda: addSprite(LIB.SPRITES[Math.floor(Math.random() * LIB.SPRITES.length)][0])]])
    $("#addSprite").onclick = _cbo0mw_128
    $("#addBackdrop").onclick = backdropLibrary
    @arrow
    def _cbo0mw_129(b):
        b.onclick = lambda: setTab(b.dataset.t)
    document.querySelectorAll(".tabbtn").forEach(_cbo0mw_129)
    @arrow
    def _cbo0mw_130():
        E.zoom = Math.min(1.6, E.zoom + 0.15)
        drawScripts()
    $("#zin").onclick = _cbo0mw_130
    @arrow
    def _cbo0mw_131():
        E.zoom = Math.max(0.5, E.zoom - 0.15)
        drawScripts()
    $("#zout").onclick = _cbo0mw_131
    @arrow
    def _cbo0mw_132():
        E.zoom = 1
        drawScripts()
    $("#zres").onclick = _cbo0mw_132
    @arrow
    def _cbo0mw_133(e):
        if (e.ctrlKey or e.metaKey) and (not e.target.closest("input,textarea,select")):
            const k = e.key.toLowerCase()
            if k == "z":
                e.preventDefault()
                redo() if e.shiftKey else undo()
            elif k == "y":
                e.preventDefault()
                redo()
            elif k == "s":
                e.preventDefault()
                saveFile()
    window.addEventListener("keydown", _cbo0mw_133)
    @arrow
    def _cbo0mw_134(e):
        if E.dirty:
            try:
                localStorage.setItem("tidepool_autosave", E.rt.save())
            except Exception as x:
                pass
    window.addEventListener("beforeunload", _cbo0mw_134)
# ---------- start ----------
async def init():
    host = $("#stage")
    @arrow
    def _cbo0mw_135(err, th):
        console.error(err)
        toast("Oops: " + (err.message if (err and err.message) else err))
    E.S = window.TidepoolStage.create(host, {"onError": _cbo0mw_135, "keysWhen": lambda: (E.tab != "costumes") or True})
    E.rt = E.S.rt
    WS.palette = $("#palette")
    WS.scroll = $("#wsscroll")
    WS.canvas = $("#wscanvas")
    WS.palette.addEventListener("pointerdown", pointerDownPalette)
    WS.canvas.addEventListener("pointerdown", pointerDownWorkspace)
    WS.scroll.addEventListener("contextmenu", wsContext)
    @arrow
    def _cbo0mw_136():
        cur = catOrder()[0]
        @arrow
        def _cbo0mw_137(s):
            if ((s.offsetTop - WS.palette.offsetTop) <= (WS.palette.scrollTop + 30)) and (not s.classList.contains("empty")):
                cur = s.dataset.cat
        WS.palette.querySelectorAll(".psec").forEach(_cbo0mw_137)
        if cur != E.cat:
            E.cat = cur
            drawCats()
    WS.palette.addEventListener("scroll", _cbo0mw_136)
    @arrow
    def _cbo0mw_138(e):
        if e.ctrlKey:
            e.preventDefault()
            E.zoom = Math.max(0.5, Math.min(1.6, E.zoom + (0.1 if (e.deltaY < 0) else (-0.1))))
            drawScripts()
    WS.scroll.addEventListener("wheel", _cbo0mw_138, {"passive": False})
    @arrow
    def _cbo0mw_139(e):
        e.innerHTML = window.TPIcons.svg(e.dataset.ico, (+e.dataset.s) or 18)
        if e.dataset.fill:
            e.firstChild.style.fill = "currentColor"
    document.querySelectorAll("[data-ico]").forEach(_cbo0mw_139)
    setupTop()
    proj = None
    try:
        const s = localStorage.getItem("tidepool_autosave")
        if s and (not regex("[?&]new", "").test(location.search)):
            proj = JSON.parse(s)
    except Exception as e:
        pass
    ex = regex("[?&]example=([^&]+)", "").exec(location.search)
    if ex and LIB.EXAMPLES[decodeURIComponent(ex[1])]:
        proj = LIB.EXAMPLES[decodeURIComponent(ex[1])]()
    await loadProject(proj if (proj and proj.targets) else LIB.EXAMPLES["Hello, tide!"]())
    E.rt.start()
    @arrow
    def _cbo0mw_140():
        pass
    window.addEventListener("resize", _cbo0mw_140)
window.addEventListener("DOMContentLoaded", init)
