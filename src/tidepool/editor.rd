# radix: js strict wrap
# Tidepool editor: palette, script workspace with drag and drop, sprites, backdrops, variables, My Blocks, files.
BL = window.TidepoolBlocks
LIB = window.TidepoolLib
RTc = window.TidepoolRuntime
U = RTc.util
OPS = BL.OPS
CATS = BL.CATS
def $(s, r):
    return (r or document).querySelector(s)
def el(tag, cls, html):
    e = document.createElement(tag)
    if cls:
        e.className = cls
    if html != None:
        e.innerHTML = html
    return e
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def clone(o):
    def stringify_fn_k(k, v):
        return undefined if k[0] == "_" else v
    return JSON.parse(JSON.stringify(o, stringify_fn_k))
ALIAS = {"loop": "repeat", "calc": "calculator", "var": "variable", "sound": "volume-2", "full": "fullscreen", "small": "minimize", "brush": "paintbrush", "bolt": "sparkles", "dup": "copy", "search": "radar", "stop": "square"}
def ic(n, s):
    return window.TPIcons.svg(ALIAS[n] or n, s if typeof(s) == "number" else 18)
# ---------- state ----------
E = {"proj": None, "S": None, "rt": None, "target": None, "tab": "code", "undo": [], "redo": [], "zoom": 1, "dirty": False, "cat": "motion", "stageMode": "normal"}
window.TP = E
def uid():
    return LIB.newId()
def targets():
    return E.proj.targets
def realTargets():
    def keep_t(t):
        return not t._clone
    return targets().filter(keep_t)
def sprites():
    def keep_t_2(t):
        return not t.isStage
    return realTargets().filter(keep_t_2)
def procOf(id):
    return E.proj.procs[id]
def allBlocks(fn):
    # visit every block of every target: fn(block, target)
    def visit(b, t):
        cfor ; b; b = b.next:
            fn(b, t)
            if b.args:
                forin k in b.args:
                    v = b.args[k]
                    if v and typeof(v) == "object" and v.op:
                        visit(v, t)
            if b.subs:
                forin k in b.subs:
                    if b.subs[k]:
                        visit(b.subs[k], t)
    def each_t(t):
        def each_s(s):
            return visit(s.b, t)
        return t.scripts.forEach(each_s)
    realTargets().forEach(each_t)
def menuCtx():
    t = E.target
    msgs = Set(["message1"])
    def all_blocks_fn_b(b):
        if (b.op == "broadcast" or b.op == "broadcast_wait" or b.op == "when_broadcast") and b.args and typeof(b.args.msg) == "string":
            msgs.add(b.args.msg)
    allBlocks(all_blocks_fn_b)
    st = E.proj.targets[0]
    vars = Object.keys(E.proj.vars).concat(Object.keys(t.vars) if t and not t.isStage else []).concat([] if t and t.isStage else [])
    lists = Object.keys(E.proj.lists).concat(Object.keys(t.lists) if t and not t.isStage else [])
    def map_s(s):
        return s.name
    def map_c(c):
        return c.name
    return {"sprites": sprites().map(map_s), "target": t.name if t else None, "backdrops": st.costumes.map(map_c), "messages": [*msgs], "vars": [*Set(vars)], "lists": [*Set(lists)], "_t": t}
def menuOpts(key):
    c = menuCtx()
    c.target = E.target
    # menus read c.target.costumes etc.
    f = BL.MENUS[key]
    if not f:
        return []
    def map_n(n):
        return n
    mc = Object.assign({}, c, {"target": E.target, "sprites": c.sprites.map(map_n)})
    # goto/touch/clone menus compare against the selected sprite
    if ["goto", "touch", "clonetarget"].includes(key):
        own = E.target.name if E.target and not E.target.isStage else None
        def map_o(o):
            return o
        return f({"sprites": c.sprites, "target": own}).map(map_o)
    return f(mc)
# ---------- undo ----------
def snap():
    def map_t(t):
        return [t.id, t.scripts]
    return JSON.stringify({"sc": realTargets().map(map_t), "procs": E.proj.procs, "vars": E.proj.vars, "lists": E.proj.lists})
def pushUndo():
    E.undo.push(snap())
    if E.undo.length > 60:
        E.undo.shift()
    E.redo = []
    E.dirty = True
def restore(s):
    d = JSON.parse(s)
    def each([id, sc]):
        def find_x(x):
            return x.id == id
        t = realTargets().find(find_x)
        if t:
            t.scripts = sc
    d.sc.forEach(each)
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
        def each_p(p):
            if p.t == "in" and p.type != "b" and not o.variable:
                d = p.def
                if p.type == "n" and d != "" and not isNaN(Number(d)):
                    d = Number(d)
                b.args[p.name] = d
        o.parts.forEach(each_p)
    if o and o.ext and o.parts:
        def each_p_2(p):
            if p.t == "in" and p.type == "v":
                b.args[p.name] = menuCtx().vars[0] or ""
        o.parts.forEach(each_p_2)
    if o and o.kind == "c":
        b.subs = {}
    if op == "when_backdrop":
        b.args.b = E.proj.targets[0].costumes[0].name
    if op == "switch_backdrop":
        b.args.b = E.proj.targets[0].costumes[0].name
    if op == "switch_costume" and E.target and E.target.costumes[0]:
        b.args.c = E.target.costumes[E.target.cur].name if E.target.costumes[E.target.cur] else E.target.costumes[0].name
    if op == "play_sound_until" or op == "start_sound":
        b.args.s = E.target.sounds[0].name if E.target and E.target.sounds[0] else ""
    if op == "set_var" or op == "change_var" or op == "show_var" or op == "hide_var" or op == "for_each":
        v = menuCtx().vars[0]
        if op != "for_each":
            b.args.var = v or ""
    if ["list_add", "list_delete", "list_delete_all", "list_insert", "list_replace", "list_item", "list_index", "list_length", "list_contains", "show_list", "hide_list", "list_join", "list_split"].includes(op):
        b.args.list = menuCtx().lists[0] or ""
    return Object.assign(b, extra or {})
def partsOf(b):
    o = OPS[b.op]
    if b.op == "proc_call" or b.op == "proc_def":
        p = procOf(b.procId)
        if not p:
            return [{"t": "text", "v": "missing block"}]
        out = []
        if b.op == "proc_def":
            out.push({"t": "text", "v": "define " + ("boolean " if p.kind == "bool" else ("reporter " if p.kind == "reporter" else "")) + p.name})
        else:
            out.push({"t": "text", "v": p.name})
        def each_q(q):
            if b.op == "proc_def":
                out.push({"t": "chip", "name": q.name, "type": q.type})
            else:
                out.push({"t": "text", "v": q.name})
                out.push({"t": "in", "name": q.name, "type": "b" if q.type == "b" else q.type, "def": "0" if q.type == "n" else ""})
        p.params.forEach(each_q)
        return out
    return o.parts
def kindOf(b):
    if b.op == "proc_call":
        p = procOf(b.procId)
        return "rep" if p and p.kind == "reporter" else ("bool" if p and p.kind == "bool" else "stack")
    if b.op == "proc_def":
        return "hat"
    return OPS[b.op].kind
def catOf(b):
    return "myblocks" if b.op == "proc_call" or b.op == "proc_def" or b.op == "arg" else OPS[b.op].cat
def autosize(inp):
    inp.style.width = "calc(" + Math.max(2, String(inp.value).length) + "ch + 18px)"
def menuSelect(b, p, readonly):
    sel = el("select", "in m")
    cur = p.def if b.args[p.name] == None else b.args[p.name]
    key = "v" if p.type == "v" else ("l" if p.type == "l" else p.menu)
    opts = menuOpts(key).slice()
    def any_o(o):
        return String(o[0]) == String(cur)
    if not opts.some(any_o):
        opts.unshift([cur, "(choose)" if cur == "" else cur])
    def each_o(o):
        op = el("option")
        op.value = o[0]
        op.textContent = o[1]
        sel.appendChild(op)
    opts.forEach(each_o)
    sel.value = String(cur)
    if readonly:
        sel.disabled = True
    def on_pointerdown(e):
        return e.stopPropagation()
    sel.addEventListener("pointerdown", on_pointerdown)
    def on_change():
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
    sel.addEventListener("change", on_change)
    return sel
def slotEl(b, p):
    v = b.args[p.name]
    if v and typeof(v) == "object" and v.op:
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
    if p.type == "m" or p.type == "v" or p.type == "l":
        if b.op == "var" or b.op == "list_val" or b.op == "arg":
            w.className = "slot"
            return w
        w.appendChild(menuSelect(b, p))
        return w
    if p.type == "c":
        c = el("input", "in c")
        c.type = "color"
        c.value = v if regex(r"^#[0-9a-f]{6}$", "i").test(v) else "#ff0000"
        def on_pointerdown_2(e):
            return e.stopPropagation()
        c.addEventListener("pointerdown", on_pointerdown_2)
        def on_input():
            b.args[p.name] = c.value
            changed()
        c.addEventListener("input", on_input)
        def on_change_2():
            pushUndo()
        c.addEventListener("change", on_change_2)
        w.appendChild(c)
        return w
    inp = el("input", "in " + p.type)
    inp.type = "text"
    inp.value = "" if v == None else v
    autosize(inp)
    def on_pointerdown_3(e):
        return e.stopPropagation()
    inp.addEventListener("pointerdown", on_pointerdown_3)
    def on_focus():
        E._undoMark = snap()
    inp.addEventListener("focus", on_focus)
    def on_input_2():
        autosize(inp)
        b.args[p.name] = Number(inp.value) if p.type == "n" and inp.value.trim() != "" and not isNaN(Number(inp.value)) else inp.value
        changed()
    inp.addEventListener("input", on_input_2)
    def on_change_3():
        if E._undoMark:
            E.undo.push(E._undoMark)
            E.redo = []
            E._undoMark = None
    inp.addEventListener("change", on_change_3)
    def on_keydown(e):
        e.stopPropagation()
        if e.key == "Enter":
            inp.blur()
    inp.addEventListener("keydown", on_keydown)
    w.appendChild(inp)
    return w
def rowEl(b, parts):
    row = el("div", "row")
    def each_p_3(p):
        if p.t == "text":
            if p.v.trim() or p.v == " ":
                row.appendChild(el("span", "lbl", esc(p.v.trim())))
        elif p.t == "chip":
            c = el("span", "argchip", esc(p.name))
            c.dataset.arg = p.name
            row.appendChild(c)
        else:
            row.appendChild(slotEl(b, p))
    parts.forEach(each_p_3)
    return row
def blockEl(b):
    kind = kindOf(b)
    o = OPS[b.op]
    cat = catOf(b)
    box = el("div", "blk k-" + kind + " c-" + cat)
    box.dataset.id = b.id
    box._b = b
    box.style.setProperty("--c", CATS[cat].color)
    if b.op == "var" or b.op == "list_val" or b.op == "arg":
        box.classList.add("c-" + ("myblocks" if b.op == "arg" else "data"))
        box.style.setProperty("--c", CATS["myblocks" if b.op == "arg" else "data"].color)
        box.appendChild(el("div", "row", "<span class=\"lbl\">" + esc(b.args.name) + "</span>"))
        return box
    if b.op == "when_backdrop":
        pass
    box.appendChild(rowEl(b, partsOf(b)))
    if kind == "c":
        s1 = el("div", "sub")
        s1.dataset.sub = "sub"
        s1._b = b
        if b.subs and b.subs.sub:
            s1.appendChild(stackEl(b.subs.sub))
        box.appendChild(s1)
        if o.else:
            box.appendChild(el("div", "row elsebar", "<span class=\"lbl\">else</span>"))
            s2 = el("div", "sub")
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
    def visit(b, parent, key, t, sc):
        cfor let prev = None; b; prev = b, b = b.next:
            if b == block:
                found = {"kind": "next", "parent": prev, "t": t} if prev else (parent if parent else {"kind": "top", "script": sc, "t": t})
                return
            if b.args:
                forin k in b.args:
                    v = b.args[k]
                    if v and typeof(v) == "object" and v.op:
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
        def find_q(q):
            return q.t == "in" and q.name == loc.key
        p = OPS[loc.parent.op].parts.find(find_q) if OPS[loc.parent.op] else None
        def find_q_2(q):
            return q.name == loc.key
        loc.parent.args[loc.key] = (0 if procOf(loc.parent.procId).params.find(find_q_2).type == "n" else "") if loc.parent.op == "proc_call" else ((Number(p.def) if p.type == "n" and p.def != "" else p.def) if p else "")
    return loc
def lastOf(b):
    while b.next:
        b = b.next
    return b
# ---------- drawing the workspace ----------
WS = {}
def drawScripts():
    if not WS.canvas:
        return
    t = E.target
    WS.canvas.innerHTML = ""
    def each_sc(sc):
        d = el("div", "script")
        d.style.left = sc.x + "px"
        d.style.top = sc.y + "px"
        d._sc = sc
        d.appendChild(stackEl(sc.b))
        WS.canvas.appendChild(d)
    t.scripts.forEach(each_sc)
    WS.canvas.style.transform = "scale(" + E.zoom + ")"
    sizeCanvas()
def sizeCanvas():
    w = 0
    h = 0
    def each_s_2(s):
        w = Math.max(w, s.offsetLeft + s.offsetWidth)
        h = Math.max(h, s.offsetTop + s.offsetHeight)
    WS.canvas.querySelectorAll(".script").forEach(each_s_2)
    WS.canvas.style.width = Math.max(w + 400, 1200) + "px"
    WS.canvas.style.height = Math.max(h + 400, 900) + "px"
# ---------- palette ----------
STAGE_NO = Set(["move", "turn_r", "turn_l", "goto_xy", "goto", "glide", "glide_to", "point_dir", "point_towards", "change_x", "set_x", "change_y", "set_y", "bounce", "rotstyle", "x_pos", "y_pos", "direction", "say", "say_for", "think", "think_for", "switch_costume", "next_costume", "change_size", "set_size", "show", "hide", "goto_layer", "move_layers", "costume_val", "size_val", "when_clicked", "when_clone", "create_clone", "delete_clone", "touching", "touching_color", "distance", "set_drag", "pen_stamp", "pen_down", "pen_up", "pen_color", "pen_change", "pen_set", "pen_size_change", "pen_size_set"])
def drawPalette():
    pal = WS.palette
    pal.innerHTML = ""
    t = E.target
    def each_cat(cat):
        sec = el("div", "psec")
        sec.dataset.cat = cat
        sec.appendChild(el("h4", "", "<i style=\"background:" + CATS[cat].color + "\"></i>" + CATS[cat].name))
        def each_ent(ent):
            if ent == "--":
                sec.appendChild(el("div", "psep"))
                return
            if ent == "@makevar":
                const b = el("button", "pbtn", "Make a Variable")
                def onclick_2():
                    return makeVarDialog(False)
                b.onclick = onclick_2
                sec.appendChild(b)
                return
            if ent == "@makelist":
                const b = el("button", "pbtn", "Make a List")
                def onclick_3():
                    return makeVarDialog(True)
                b.onclick = onclick_3
                sec.appendChild(b)
                return
            if ent == "@makeblock":
                const b = el("button", "pbtn", "Make a Block")
                def onclick_4():
                    return makeBlockDialog()
                b.onclick = onclick_4
                sec.appendChild(b)
                return
            ctx = menuCtx()
            if ent == "@vars":
                def each_n(n):
                    row = el("div", "pvar")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not not (E.proj.monitors["v:" + n] or {}).visible
                    def onchange_2():
                        k = "v:" + n
                        m = E.proj.monitors[k] or (E.proj.monitors[k] := {"kind": "v", "name": n, "x": 6, "y": 6 + Object.keys(E.proj.monitors).length * 26})
                        m.visible = cb.checked
                        E.S.reset()
                        changed()
                    cb.onchange = onchange_2
                    row.appendChild(cb)
                    row.appendChild(paletteBlock(newBlock("var", {"args": {"name": n}}), True))
                    def oncontextmenu_2(e):
                        e.preventDefault()
                        def fn_2():
                            pushUndo()
                            del E.proj.vars[n]
                            js(r"""(E.target.vars) && delete E.target.vars[n];""")
                            drawAll()
                        ctxMenu(e, [["Delete the \"" + n + "\" variable", fn_2]])
                    row.oncontextmenu = oncontextmenu_2
                    sec.appendChild(row)
                ctx.vars.forEach(each_n)
                return
            if ent == "@lists":
                def each_n_2(n):
                    row = el("div", "pvar")
                    cb = el("input")
                    cb.type = "checkbox"
                    cb.checked = not not (E.proj.monitors["l:" + n] or {}).visible
                    def onchange_3():
                        k = "l:" + n
                        m = E.proj.monitors[k] or (E.proj.monitors[k] := {"kind": "l", "name": n, "x": 6, "y": 6 + Object.keys(E.proj.monitors).length * 26})
                        m.visible = cb.checked
                        E.S.reset()
                        changed()
                    cb.onchange = onchange_3
                    row.appendChild(cb)
                    row.appendChild(paletteBlock(newBlock("list_val", {"args": {"name": n}}), True))
                    def oncontextmenu_3(e):
                        e.preventDefault()
                        def fn_3():
                            pushUndo()
                            del E.proj.lists[n]
                            js(r"""(E.target.lists) && delete E.target.lists[n];""")
                            drawAll()
                        ctxMenu(e, [["Delete the \"" + n + "\" list", fn_3]])
                    row.oncontextmenu = oncontextmenu_3
                    sec.appendChild(row)
                ctx.lists.forEach(each_n_2)
                return
            if ent == "@procs":
                def each_p_4(p):
                    const b = {"id": uid(), "op": "proc_call", "procId": p.id, "args": {}}
                    def each_q_2(q):
                        b.args[q.name] = 0 if q.type == "n" else ""
                    p.params.forEach(each_q_2)
                    sec.appendChild(paletteBlock(b))
                Object.values(E.proj.procs).forEach(each_p_4)
                return
            if t.isStage and STAGE_NO.has(ent):
                return
            if ent == "return":
                # only inside custom blocks, still offered
                pass
            if ent == "ask" and False:
                return
            sec.appendChild(paletteBlock(newBlock(ent)))
        BL.PALETTE[cat].forEach(each_ent)
        pal.appendChild(sec)
    catOrder().forEach(each_cat)
    # hide categories that ended up empty
    def each_s_3(s):
        if s.querySelectorAll(".blk,.pbtn").length == 0:
            s.classList.add("empty")
    pal.querySelectorAll(".psec").forEach(each_s_3)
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
        t = E.target
        drawScripts()
    kind = kindOf(d.block)
    d.kind = kind
    d.ghost = el("div", "ghost")
    d.ghost.appendChild(stackEl(d.block) if d.block.next or kindOf(d.block) == "c" or True else blockEl(d.block))
    d.ghost.style.setProperty("--z", E.zoom)
    document.body.appendChild(d.ghost)
    d.ind = el("div", "dropind")
    document.body.appendChild(d.ind)
    document.body.classList.add("dragging")
def regen(b):
    b.id = uid()
    if b.args:
        forin k in b.args:
            v = b.args[k]
            if v and typeof(v) == "object" and v.op:
                regen(v)
    if b.subs:
        forin k in b.subs:
            if b.subs[k]:
                regen(b.subs[k])
    if b.next:
        regen(b.next)
def onDragMove(e):
    d = drag
    if not d or e.pointerId != d.id:
        return
    if not d.moved:
        if Math.hypot(e.clientX - d.startX, e.clientY - d.startY) < 4:
            return
        startReal()
    d.ghost.style.left = e.clientX - d.ox + "px"
    d.ghost.style.top = e.clientY - d.oy + "px"
    ov = overPalette(e)
    d.ghost.classList.toggle("del", ov)
    d.target = None if ov else findTarget(e)
    showIndicator(d.target)
def overPalette(e):
    r = WS.palette.getBoundingClientRect()
    r2 = $("#cats").getBoundingClientRect()
    return e.clientX >= r.left and e.clientX <= r.right and e.clientY >= r.top and e.clientY <= r.bottom or e.clientX >= r2.left and e.clientX <= r2.right and e.clientY >= r2.top and e.clientY <= r2.bottom
def findTarget(e):
    d = drag
    kind = d.kind
    g = d.ghost.getBoundingClientRect()
    wsr = WS.scroll.getBoundingClientRect()
    if e.clientX < wsr.left or e.clientX > wsr.right or e.clientY < wsr.top or e.clientY > wsr.bottom:
        return None
    if kind == "rep" or kind == "bool":
        let best = None
        area = 1e9
        def each_s_4(s):
            p = s._p
            ok = s.classList.contains("filled") or p and (kind == "bool" if p.type == "b" else (True if p.type == "n" or p.type == "s" or p.type == "c" else False))
            if not ok:
                return
            if p and p.type == "b" and kind != "bool":
                return
            if s.classList.contains("filled"):
                def find_q_3(q):
                    return q.name == s.dataset.slot
                sp = s._b and OPS[s._b.op] and OPS[s._b.op].parts.find(find_q_3)
                if sp and sp.type == "b" and kind != "bool":
                    return
                if not sp and s._b.op == "proc_call":
                    def find_q_4(q):
                        return q.name == s.dataset.slot
                    pp = procOf(s._b.procId).params.find(find_q_4)
                    if pp and pp.type == "b" and kind != "bool":
                        return
            r = s.getBoundingClientRect()
            pad = 8
            if e.clientX >= r.left - pad and e.clientX <= r.right + pad and e.clientY >= r.top - pad and e.clientY <= r.bottom + pad:
                a = r.width * r.height
                if a < area:
                    area = a
                    best = {"type": "slot", "slot": s, "rect": r}
        WS.canvas.querySelectorAll(".slot").forEach(each_s_4)
        return best
    # stacks: find the nearest connection point
    cands = []
    dTop = d.block
    dLast = lastOf(dTop)
    cap = OPS[dLast.op] and (OPS[dLast.op].kind == "cap" or OPS[dLast.op].cap)
    isHat = kind == "hat"
    def each_be(be):
        b = be._b
        if not b:
            return
        k = kindOf(b)
        if k == "rep" or k == "bool":
            return
        if be.closest(".slot"):
            return
        r = be.getBoundingClientRect()
        own = ownRect(be)
        if not isHat and k != "cap" and not (OPS[b.op] and OPS[b.op].cap):
            cands.push({"type": "below", "b": b, "x": r.left, "y": own.bottom})
        if k == "c" and not isHat:
            def each_s_5(s):
                sr = s.getBoundingClientRect()
                cands.push({"type": "sub", "b": b, "key": s.dataset.sub, "x": sr.left, "y": sr.top})
            be.querySelectorAll(":scope > .sub").forEach(each_s_5)
        if not cap and be.parentElement.parentElement and be.parentElement.parentElement.classList.contains("script") and be == be.parentElement.firstElementChild and k != "hat":
            cands.push({"type": "above", "b": b, "x": r.left, "y": r.top, "bottomAnchor": True})
    WS.canvas.querySelectorAll(".blk").forEach(each_be)
    let best = None
    bd = 48 * E.zoom
    def each_c(c):
        px = g.left
        py = g.bottom if c.type == "above" else g.top
        dist = Math.hypot(px - c.x, py - c.y)
        if dist < bd:
            bd = dist
            best = c
    cands.forEach(each_c)
    return best
def ownRect(be):
    # a block's own box, without the blocks that come after it (those are siblings, so the box already excludes them)
    return be.getBoundingClientRect()
def showIndicator(t):
    ind = drag.ind
    def each_s_6(s):
        return s.classList.remove("hl")
    document.querySelectorAll(".slot.hl").forEach(each_s_6)
    if not t:
        ind.style.display = "none"
        return
    if t.type == "slot":
        ind.style.display = "none"
        t.slot.classList.add("hl")
        return
    ind.style.display = "block"
    ind.style.left = t.x + "px"
    ind.style.top = t.y - 2 + "px"
    ind.style.width = "90px"
def onDragEnd(e):
    d = drag
    if not d or e.pointerId != d.id:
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
    def each_s_7(s):
        return s.classList.remove("hl")
    document.querySelectorAll(".slot.hl").forEach(each_s_7)
    dropDel = overPalette(e)
    t = E.target
    if dropDel:
        drawAll()
        changed()
        return
    tgt = d.target
    wsr = WS.scroll.getBoundingClientRect()
    if tgt and tgt.type == "slot":
        s = tgt.slot
        host = s._b
        name = s.dataset.slot
        old = host.args[name]
        if old and typeof(old) == "object" and old.op:
            t.scripts.push({"x": (e.clientX - wsr.left + WS.scroll.scrollLeft) / E.zoom + 30, "y": (e.clientY - wsr.top + WS.scroll.scrollTop) / E.zoom + 30, "b": old})
        host.args[name] = d.block
    elif tgt and tgt.type == "below":
        const b = tgt.b
        const rest = b.next
        b.next = d.block
        const last = lastOf(d.block)
        if rest:
            if OPS[last.op] and (OPS[last.op].kind == "cap" or OPS[last.op].cap):
                t.scripts.push({"x": 40 + t.scripts.length * 10, "y": 40, "b": rest})
            else:
                last.next = rest
    elif tgt and tgt.type == "sub":
        const b = tgt.b
        b.subs = b.subs or {}
        const rest = b.subs[tgt.key]
        b.subs[tgt.key] = d.block
        const last = lastOf(d.block)
        if rest:
            if OPS[last.op] and (OPS[last.op].kind == "cap" or OPS[last.op].cap):
                t.scripts.push({"x": 60, "y": 60, "b": rest})
            else:
                last.next = rest
    elif tgt and tgt.type == "above":
        def find_s(s):
            return s.b == top
        top = tgt.b
        sc = t.scripts.find(find_s)
        if sc:
            lastOf(d.block).next = top
            sc.b = d.block
            sc.x = Math.min(sc.x, (e.clientX - d.ox - wsr.left + WS.scroll.scrollLeft) / E.zoom)
    else:
        x = (e.clientX - d.ox - wsr.left + WS.scroll.scrollLeft) / E.zoom
        y = (e.clientY - d.oy - wsr.top + WS.scroll.scrollTop) / E.zoom
        if e.clientX < wsr.left or e.clientY < wsr.top:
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
    if not be or e.button > 0:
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
    if not pb or e.button > 0:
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
    def find_s_2(s):
        cfor let b = s.b; b; b = b.next:
            if b == block:
                return True
        return JSON.stringify(s.b).includes("\"id\":\"" + block.id + "\"")
    sc = t.scripts.find(find_s_2)
    if sc:
        top = sc.b
    kind = kindOf(top)
    E.rt.ac()
    E.rt.start()
    if kind == "rep" or kind == "bool":
        v = E.rt.reporter(top, {"t": t, "frames": [], "warp": 0, "t0": performance.now()})
        bubbleAt(String(U.str(v)), top)
        return
    body = top.next if kind == "hat" else top
    E.rt.spawn(t, body, top if kind == "hat" else None)
def runLoose(block):
    t = E.target
    kind = kindOf(block)
    E.rt.ac()
    E.rt.start()
    if kind == "rep" or kind == "bool":
        bubbleAt(String(U.str(E.rt.reporter(block, {"t": t, "frames": [], "warp": 0, "t0": performance.now()}))), None)
    elif kind != "hat":
        E.rt.spawn(t, block, None)
def bubbleAt(text, b):
    e = $("#toast")
    e.textContent = text
    e.classList.add("on")
    clearTimeout(bubbleAt._t)
    def later():
        return e.classList.remove("on")
    bubbleAt._t = setTimeout(later, 1800)
# ---------- context menu ----------
def ctxMenu(e, items):
    closeCtx()
    m = el("div", "ctx")
    def each_it(it):
        if it == "-":
            m.appendChild(el("div", "sep"))
            return
        b = el("button", "", esc(it[0]))
        def onclick_5():
            closeCtx()
            it[1]()
        b.onclick = onclick_5
        m.appendChild(b)
    items.forEach(each_it)
    m.style.left = Math.min(e.clientX, innerWidth - 200) + "px"
    m.style.top = Math.min(e.clientY, innerHeight - items.length * 32 - 10) + "px"
    document.body.appendChild(m)
    def later_2():
        def h(e):
            if m.contains(e.target):
                return
            window.removeEventListener("pointerdown", h, True)
            closeCtx()
        window.addEventListener("pointerdown", h, True)
    setTimeout(later_2, 0)
def closeCtx():
    def each_x(x):
        return x.remove()
    document.querySelectorAll(".ctx").forEach(each_x)
def wsContext(e):
    e.preventDefault()
    be = e.target.closest(".blk")
    if be and not e.target.closest(".pblk"):
        b = be._b
        def fn_4():
            return duplicate(b)
        def fn_5():
            return deleteOne(b)
        items = [["Duplicate", fn_4], ["Delete block", fn_5]]
        if b.op == "proc_def":
            def fn_6():
                return makeBlockDialog(procOf(b.procId))
            items.unshift(["Edit this block", fn_6])
        ctxMenu(e, items)
        return
    ctxMenu(e, [["Undo", undo], ["Redo", redo], "-", ["Clean up blocks", cleanUp]])
def duplicate(b):
    pushUndo()
    c = clone(b)
    regen(c)
    loc = locate(b)
    def find_s_3(s):
        return JSON.stringify(s.b).includes("\"id\":\"" + b.id + "\"")
    sc = loc and loc.t.scripts.find(find_s_3)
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
    def compare_a(a, b):
        return a.y - b.y
    def each_sc_2(sc):
        sc.x = 20
        sc.y = y
        d = el("div", "script")
        d.appendChild(stackEl(sc.b))
        d.style.cssText = "position:absolute;visibility:hidden"
        WS.canvas.appendChild(d)
        y += d.offsetHeight + 24
        d.remove()
    E.target.scripts.sort(compare_a).forEach(each_sc_2)
    drawScripts()
    changed()
# ---------- dialogs ----------
def modal(title, body, buttons):
    back = el("div", "modal-back")
    m = el("div", "modal")
    m.appendChild(el("h3", "", esc(title)))
    m.appendChild(body)
    bar = el("div", "modal-bar")
    def each_b(b):
        x = el("button", "btn " + (b.cls or ""), esc(b.label))
        def onclick_6():
            if b.run and b.run() == False:
                return
            back.remove()
        x.onclick = onclick_6
        bar.appendChild(x)
    (buttons or []).forEach(each_b)
    m.appendChild(bar)
    back.appendChild(m)
    def on_pointerdown_4(e):
        if e.target == back:
            back.remove()
    back.addEventListener("pointerdown", on_pointerdown_4)
    document.body.appendChild(back)
    def later_3():
        f = m.querySelector("input,select")
        if f:
            f.focus()
    setTimeout(later_3, 0)
    return back
def makeVarDialog(list):
    body = el("div", "form")
    body.innerHTML = "<label>" + ("List" if list else "Variable") + " name<input id=\"mv-name\" type=\"text\" maxlength=\"40\"></label><label class=\"chk\"><input type=\"radio\" name=\"sc\" value=\"all\" checked> For all sprites</label><label class=\"chk\"><input type=\"radio\" name=\"sc\" value=\"me\"> For this sprite only</label>"
    if E.target.isStage:
        body.querySelector("[value=me]").parentElement.style.display = "none"
    def run_2():
        n = body.querySelector("#mv-name").value.trim()
        if not n:
            return False
        here = E.target if body.querySelector("[name=sc]:checked").value == "me" else E.proj
        key = "lists" if list else "vars"
        if n in E.proj.vars or n in E.proj.lists:
            alert("That name is already used!")
            return False
        pushUndo()
        here[key][n] = [] if list else 0
        drawAll()
        changed()
    modal("Make a " + ("List" if list else "Variable"), body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": run_2}])
def makeBlockDialog(existing):
    def map_p(p):
        return Object.assign({}, p)
    params = existing.params.map(map_p) if existing else []
    body = el("div", "form")
    def draw():
        def map_p_2(p, i):
            return "<span class=\"pchip\">" + esc(p.name) + " <small>" + ("number" if p.type == "n" else ("true/false" if p.type == "b" else "text")) + "</small><button data-i=\"" + i + "\" aria-label=\"Remove\">" + ic("x", 12) + "</button></span>"
        body.innerHTML = "<label>Block name<input id=\"mb-name\" type=\"text\" maxlength=\"40\" value=\"" + esc(existing.name if existing else "") + "\"></label><div class=\"chips\">" + params.map(map_p_2).join("") + "</div><div class=\"addrow\"><input id=\"mb-pn\" type=\"text\" placeholder=\"Input name\" maxlength=\"20\"><button class=\"btn\" data-t=\"n\">+ number</button><button class=\"btn\" data-t=\"s\">+ text</button><button class=\"btn\" data-t=\"b\">+ true/false</button></div><label>Kind <select id=\"mb-kind\"><option value=\"stack\">Does something (stack block)</option><option value=\"reporter\">Gives a value (round)</option><option value=\"bool\">Gives true / false</option></select></label><label class=\"chk\"><input id=\"mb-warp\" type=\"checkbox\"> Run without screen refresh</label>"
        body.querySelector("#mb-kind").value = existing.kind if existing else "stack"
        body.querySelector("#mb-warp").checked = not not existing.warp if existing else True
        def each_b_2(b):
            def onclick_7():
                n = body.querySelector("#mb-pn").value.trim().replace(regex(r"\s+", "g"), "_")
                def any_p(p):
                    return p.name == n
                if not n or params.some(any_p):
                    return
                nm = body.querySelector("#mb-name").value
                k = body.querySelector("#mb-kind").value
                w = body.querySelector("#mb-warp").checked
                params.push({"name": n, "type": b.dataset.t})
                draw()
                body.querySelector("#mb-name").value = nm
                body.querySelector("#mb-kind").value = k
                body.querySelector("#mb-warp").checked = w
            b.onclick = onclick_7
        body.querySelectorAll(".addrow button").forEach(each_b_2)
        def each_b_3(b):
            def onclick_8():
                nm = body.querySelector("#mb-name").value
                k = body.querySelector("#mb-kind").value
                w = body.querySelector("#mb-warp").checked
                params.splice(+b.dataset.i, 1)
                draw()
                body.querySelector("#mb-name").value = nm
                body.querySelector("#mb-kind").value = k
                body.querySelector("#mb-warp").checked = w
            b.onclick = onclick_8
        body.querySelectorAll(".pchip button").forEach(each_b_3)
    draw()
    def run_3():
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
            def all_blocks_fn_b_2(b):
                if b.op == "proc_call" and b.procId == existing.id:
                    na = {}
                    def each_p_5(p):
                        na[p.name] = b.args[p.name] if p.name in b.args else (0 if p.type == "n" else "")
                    params.forEach(each_p_5)
                    b.args = na
            allBlocks(all_blocks_fn_b_2)
        else:
            id = "p" + Math.random().toString(36).slice(2, 8)
            E.proj.procs[id] = {"id": id, "name": n, "params": params, "kind": body.querySelector("#mb-kind").value, "warp": body.querySelector("#mb-warp").checked}
            E.target.scripts.push({"x": 30 + E.target.scripts.length * 10, "y": 30, "b": {"id": uid(), "op": "proc_def", "procId": id, "args": {}}})
        drawAll()
        changed()
        selectCat("myblocks")
    modal("Edit the block" if existing else "Make a Block", body, [{"label": "Cancel"}, {"label": "OK", "cls": "pri", "run": run_3}])
# ---------- sprites ----------
def drawSprites():
    box = $("#sprites")
    box.innerHTML = ""
    def each_s_8(s):
        tile = el("div", "tile" + (" on" if E.target == s else ""))
        tile.dataset.id = s.id
        c = s.costumes[s.cur]
        tile.innerHTML = "<div class=\"th\">" + ("<img alt=\"\" src=\"" + c.src + "\">" if c else "") + "</div><span>" + esc(s.name) + "</span>"
        def onclick_9():
            return selectTarget(s)
        tile.onclick = onclick_9
        def oncontextmenu_4(e):
            e.preventDefault()
            def fn_7():
                return duplicateSprite(s)
            def fn_8():
                return deleteSprite(s)
            ctxMenu(e, [["Duplicate", fn_7], ["Delete", fn_8]])
        tile.oncontextmenu = oncontextmenu_4
        box.appendChild(tile)
    sprites().forEach(each_s_8)
    st = E.proj.targets[0]
    stt = $("#stagetile")
    sc = st.costumes[st.cur]
    stt.className = "stagetile" + (" on" if E.target == st else "")
    stt.innerHTML = "<div class=\"th\">" + ("<img alt=\"\" src=\"" + sc.src + "\">" if sc else "") + "</div><span>Stage</span><small>" + st.costumes.length + " backdrop" + ("" if st.costumes.length == 1 else "s") + "</small>"
    def onclick_10():
        return selectTarget(st)
    stt.onclick = onclick_10
    drawProps()
def drawProps():
    t = E.target
    box = $("#props")
    if t.isStage:
        box.innerHTML = "<div class=\"pr-row\"><b>Stage</b></div>"
        return
    box.innerHTML = "<label>Sprite<input id=\"p-name\" type=\"text\" value=\"" + esc(t.name) + "\"></label><label>x<input id=\"p-x\" type=\"number\" value=\"" + Math.round(t.x) + "\"></label><label>y<input id=\"p-y\" type=\"number\" value=\"" + Math.round(t.y) + "\"></label><label>Size<input id=\"p-size\" type=\"number\" value=\"" + Math.round(t.size) + "\"></label><label>Direction<input id=\"p-dir\" type=\"number\" value=\"" + Math.round(t.dir) + "\"></label><label class=\"chk\"><input id=\"p-vis\" type=\"checkbox\"" + (" checked" if t.visible else "") + "> Show</label><label class=\"chk\"><input id=\"p-drag\" type=\"checkbox\"" + (" checked" if t.drag else "") + "> Draggable</label>"
    def bind(id, fn):
        x = box.querySelector(id)
        def on_input_3():
            fn(x)
            E.rt.render()
            E.dirty = True
            scheduleSave()
        x.addEventListener("input", on_input_3)
    def bind_fn_x(x):
        n = x.value.trim()
        def any_s(s):
            return s != t and s.name == n
        if n and not sprites().some(any_s):
            old = t.name
            t.name = n
            renameRefs(old, n)
            tn = $("#sprites .tile.on span")
            if tn:
                tn.textContent = n
    bind("#p-name", bind_fn_x)
    def bind_fn_x_2(x):
        t.x = Number(x.value) or 0
    bind("#p-x", bind_fn_x_2)
    def bind_fn_x_3(x):
        t.y = Number(x.value) or 0
    bind("#p-y", bind_fn_x_3)
    def bind_fn_x_4(x):
        t.size = Math.max(5, Math.min(540, Number(x.value) or 100))
    bind("#p-size", bind_fn_x_4)
    def bind_fn_x_5(x):
        t.dir = U.wrapDir(Number(x.value) or 0)
    bind("#p-dir", bind_fn_x_5)
    def bind_fn_x_6(x):
        t.visible = x.checked
    bind("#p-vis", bind_fn_x_6)
    def bind_fn_x_7(x):
        t.drag = x.checked
    bind("#p-drag", bind_fn_x_7)
def renameRefs(a, b):
    def all_blocks_fn_blk(blk):
        if blk.args:
            forin k in blk.args:
                if blk.args[k] == a and ["to", "what", "of", "target"].includes(k):
                    blk.args[k] = b
    allBlocks(all_blocks_fn_blk)
def selectTarget(t):
    E.target = t
    if E.tab == "sounds" and False:
        pass
    drawAll()
def addSprite(name):
    pushUndo()
    s = LIB.spriteNamed(name)
    n = s.name
    i = 2
    def any_q(q):
        return q.name == n
    while sprites().some(any_q):
        n = s.name + (i++)
    s.name = n
    s.x = Math.round(Math.random() * 200 - 100)
    s.y = Math.round(Math.random() * 120 - 60)
    def map_q(q):
        return q.layer or 0
    s.layer = Math.max(0, *targets().map(map_q)) + 1
    E.proj.targets.push(s)
    E.rt._initTarget(s)
    def then_2():
        E.rt.render()
        drawSprites()
    E.rt.preload(s).then(then_2)
    E.target = s
    drawAll()
    changed()
def deleteSprite(s):
    if not confirm("Delete the sprite \"" + s.name + "\"?"):
        return
    pushUndo()
    def keep_t_3(t):
        return t != s
    E.proj.targets = E.proj.targets.filter(keep_t_3)
    E.rt.targets = E.proj.targets
    E.target = E.proj.targets[1] or E.proj.targets[0]
    drawAll()
    changed()
def duplicateSprite(s):
    c = clone(s)
    c.id = "s" + uid()
    n = s.name + "2"
    i = 3
    def any_q_2(q):
        return q.name == n
    while sprites().some(any_q_2):
        n = s.name + (i++)
    c.name = n
    regenScripts(c)
    c.x += 20
    c.y -= 20
    E.proj.targets.push(c)
    E.rt._initTarget(c)
    def then_3():
        E.rt.render()
        drawSprites()
    E.rt.preload(c).then(then_3)
    E.target = c
    drawAll()
    changed()
def regenScripts(t):
    def each_s_9(s):
        return regen(s.b)
    t.scripts.forEach(each_s_9)
def spriteLibrary():
    body = el("div", "libgrid")
    def each_d(d):
        c = LIB.costumeOf(d[1][0])
        b = el("button", "libitem", "<img alt=\"\" src=\"" + c.src + "\"><span>" + esc(d[0]) + "</span>")
        def onclick_11():
            back.remove()
            addSprite(d[0])
        b.onclick = onclick_11
        body.appendChild(b)
    LIB.SPRITES.forEach(each_d)
    back = modal("Choose a sprite", body, [{"label": "Close"}])
def paintNewSprite():
    pushUndo()
    s = LIB.spriteNamed("Ball", {"name": "Sprite"})
    n = "Sprite"
    i = 2
    def any_q_3(q):
        return q.name == n
    while sprites().some(any_q_3):
        n = "Sprite" + (i++)
    s.name = n
    s.costumes = [blankVector("costume1")]
    def map_q_2(q):
        return q.layer or 0
    s.layer = Math.max(0, *targets().map(map_q_2)) + 1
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
    def onchange_4():
        f = inp.files[0]
        if not f:
            return
        def then_c(c):
            pushUndo()
            s = LIB.spriteNamed("Ball", {"name": f.name.replace(regex(r"\.[^.]+$", ""), "").slice(0, 24) or "Sprite"})
            s.costumes = [c]
            def map_q_3(q):
                return q.layer or 0
            s.layer = Math.max(0, *targets().map(map_q_3)) + 1
            n = s.name
            i = 2
            def any_q_4(q):
                return q.name == n
            while sprites().some(any_q_4):
                n = s.name + (i++)
            s.name = n
            E.proj.targets.push(s)
            E.rt._initTarget(s)
            def then_4():
                E.rt.render()
                drawSprites()
            E.rt.preload(s).then(then_4)
            E.target = s
            drawAll()
            changed()
        readCostume(f).then(then_c)
    inp.onchange = onchange_4
    inp.click()
def readCostume(file):
    def fn_res(res, rej):
        r = FileReader()
        def onload_2():
            src = r.result
            im = Image()
            def onload_3():
                big = Math.max(im.naturalWidth, im.naturalHeight)
                w = im.naturalWidth or 64
                h = im.naturalHeight or 64
                out = src
                if file.type != "image/svg+xml" and big > 960:
                    k = 960 / big
                    c = document.createElement("canvas")
                    c.width = Math.round(w * k)
                    c.height = Math.round(h * k)
                    c.getContext("2d").drawImage(im, 0, 0, c.width, c.height)
                    out = c.toDataURL("image/png")
                    w = c.width
                    h = c.height
                sc = Math.min(1, 480 / w, 360 / h)
                res({"name": file.name.replace(regex(r"\.[^.]+$", ""), "").slice(0, 24) or "costume", "src": out, "w": w * sc, "h": h * sc, "cx": w * sc / 2, "cy": h * sc / 2, "res": 1})
            im.onload = onload_3
            def onerror_2():
                return rej(Error("That picture could not be read"))
            im.onerror = onerror_2
            im.src = src
        r.onload = onload_2
        r.onerror = rej
        r.readAsDataURL(file)
    return Promise(fn_res)
def backdropLibrary():
    body = el("div", "libgrid")
    def each_d_2(d):
        b = el("button", "libitem wide", "<img alt=\"\" src=\"" + LIB.svgUri(d[1]) + "\"><span>" + esc(d[0]) + "</span>")
        def onclick_12():
            back.remove()
            st = E.proj.targets[0]
            pushUndo()
            c = LIB.backdrop(d[0])
            n = c.name
            i = 2
            def any_q_5(q):
                return q.name == n
            while st.costumes.some(any_q_5):
                n = d[0] + (i++)
            c.name = n
            st.costumes.push(c)
            st.cur = st.costumes.length - 1
            def then_5():
                E.rt.render()
                drawAll()
            E.rt.preload(st).then(then_5)
            changed()
        b.onclick = onclick_12
        body.appendChild(b)
    LIB.BACKDROPS.forEach(each_d_2)
    back = modal("Choose a backdrop", body, [{"label": "Close"}])
# ---------- tabs and categories ----------
def selectCat(cat):
    E.cat = cat
    if E.tab != "code":
        setTab("code")
    sec = WS.palette.querySelector(".psec[data-cat=\"" + cat + "\"]")
    if sec:
        WS.palette.scrollTop = sec.offsetTop - WS.palette.offsetTop
    drawCats()
# ---------- extensions ----------
def catOrder():
    def keep_id(id):
        return CATS[id]
    return BL.ORDER.concat((E.proj.exts or []).filter(keep_id))
def usesExt(id):
    n = 0
    def all_blocks_fn_b_3(b):
        if OPS[b.op] and OPS[b.op].ext == id:
            n += 1
    allBlocks(all_blocks_fn_b_3)
    return n
def removeExt(id):
    n = usesExt(id)
    if n and not confirm("Blocks from " + CATS[id].name + " are used in this project (" + n + "). Remove the extension and those blocks?"):
        return
    pushUndo()
    if n:
        def fn_b(b):
            cfor let p = None, c = b; c; p = c, c = c.next:
                # handled below
                pass
        kill = fn_b
        def each_t_2(t):
            def keep_sc(sc):
                return not (OPS[sc.b.op] and OPS[sc.b.op].ext == id)
            t.scripts = t.scripts.filter(keep_sc)
        realTargets().forEach(each_t_2)
        stripExt(id)
    def keep_x(x):
        return x != id
    E.proj.exts = E.proj.exts.filter(keep_x)
    if E.cat == id:
        E.cat = "motion"
    drawAll()
    changed()
def stripExt(id):
    # take extension blocks out of the middle of scripts and out of slots
    def clean(b):
        while b and OPS[b.op] and OPS[b.op].ext == id:
            b = b.next
        if not b:
            return None
        if b.args:
            forin k in b.args:
                v = b.args[k]
                if v and typeof(v) == "object" and v.op and OPS[v.op] and OPS[v.op].ext == id:
                    b.args[k] = ""
                elif v and typeof(v) == "object" and v.op:
                    b.args[k] = clean(v) or ""
        if b.subs:
            forin k in b.subs:
                b.subs[k] = clean(b.subs[k])
        b.next = clean(b.next)
        return b
    def each_t_3(t):
        def map_sc(sc):
            sc.b = clean(sc.b)
            return sc
        def keep_sc_2(sc):
            return sc.b
        t.scripts = t.scripts.map(map_sc).filter(keep_sc_2)
    realTargets().forEach(each_t_3)
def addExt(id):
    E.proj.exts = E.proj.exts or []
    if not E.proj.exts.includes(id):
        pushUndo()
        E.proj.exts.push(id)
        changed()
    E.cat = id
    drawAll()
    def later_4():
        return selectCat(id)
    setTimeout(later_4, 0)
def extensionScreen():
    closeCtx()
    old = $("#extscreen")
    if old:
        old.remove()
    def map_x(x):
        return x.group
    groups = ["All"].concat([*Set(BL.EXTS.map(map_x))])
    group = "All"
    back = el("div", "extscreen")
    back.id = "extscreen"
    back.setAttribute("role", "dialog")
    back.setAttribute("aria-label", "Choose an Extension")
    head = el("header", "exthead", "<button class=\"extclose\" aria-label=\"Close\">" + ic("arrow-left", 20) + "</button><h2>Choose an Extension</h2>")
    side = el("aside", "extside")
    grid = el("main", "extgrid")
    def draw():
        side.innerHTML = ""
        def each_g(g):
            def keep_x_2(x):
                return x.group == g
            n = BL.EXTS.length if g == "All" else BL.EXTS.filter(keep_x_2).length
            b = el("button", "extgroup" + (" on" if g == group else ""), esc(g) + "<small>" + n + "</small>")
            def onclick_13():
                group = g
                draw()
            b.onclick = onclick_13
            side.appendChild(b)
        groups.forEach(each_g)
        grid.innerHTML = ""
        def keep_x_3(x):
            return group == "All" or x.group == group
        def each_x_2(x):
            on = (E.proj.exts or []).includes(x.id)
            c = el("button", "extcard" + (" added" if on else ""), "<div class=\"exttile\" style=\"--band:" + (x.band or x.dark) + ";--tile:" + x.color + "\"><div class=\"extinner\"><span class=\"extglyph" + (" px" if x.id == "vectors" else "") + "\">" + esc(x.glyph) + "</span></div></div><div class=\"exttext\"><b>" + esc(x.name) + "</b><span>" + esc(x.desc) + "</span></div>" + ("<em class=\"extbadge\">" + ic("check", 14) + " Added</em>" if on else ""))
            def onclick_14():
                back.remove()
                addExt(x.id)
                toast(x.name + " is already added!" if on else "Added " + x.name + "!")
            c.onclick = onclick_14
            grid.appendChild(c)
        BL.EXTS.filter(keep_x_3).forEach(each_x_2)
    draw()
    back.append(head, el("div", "extbody"))
    back.querySelector(".extbody").append(side, grid)
    def onclick_15():
        return back.remove()
    back.querySelector(".extclose").onclick = onclick_15
    def on_keydown_2(e):
        if e.key == "Escape":
            back.remove()
    back.addEventListener("keydown", on_keydown_2)
    $("#app").appendChild(back)
    back.tabIndex = -1
    back.focus()
def drawCats():
    box = $("#cats")
    box.innerHTML = ""
    def each_c_2(c):
        b = el("button", "cat" + (" on" if E.cat == c else "") + (" ext" if CATS[c].ext else ""), "<i style=\"background:" + CATS[c].color + "\">" + ic(CATS[c].icon, 14) + "</i><span>" + CATS[c].name + "</span>")
        def onclick_16():
            return selectCat(c)
        b.onclick = onclick_16
        if CATS[c].ext:
            def oncontextmenu_5(e):
                e.preventDefault()
                def fn_9():
                    return removeExt(c)
                ctxMenu(e, [["Remove the " + CATS[c].name + " extension", fn_9]])
            b.oncontextmenu = oncontextmenu_5
        box.appendChild(b)
    catOrder().forEach(each_c_2)
    ab = el("button", "cat addext", "<i>" + ic("plus", 16) + "</i><span>Add Extension</span>")
    ab.title = "Add an extension"
    ab.onclick = extensionScreen
    box.appendChild(ab)
def setTab(t):
    if E.tab == "costumes" and t != "costumes" and window.TidepoolPaint:
        window.TidepoolPaint.flush()
    E.tab = t
    def each_b_4(b):
        return b.classList.toggle("on", b.dataset.t == t)
    document.querySelectorAll(".tabbtn").forEach(each_b_4)
    def each_p_6(p):
        p.hidden = p.dataset.t != t
    document.querySelectorAll(".tabpane").forEach(each_p_6)
    cb = document.querySelector(".tabbtn[data-t=costumes] span")
    if cb:
        cb.textContent = "Backdrops" if E.target and E.target.isStage else "Costumes"
    if t == "costumes" and window.TidepoolPaint:
        window.TidepoolPaint.show(E)
    if t == "sounds" and window.TidepoolPaint:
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
    def each_t_4(t):
        def each_s_10(s):
            return ensureIds(s.b)
        (t.scripts or []).forEach(each_s_10)
    p.targets.forEach(each_t_4)
    def keep_id_2(id):
        return CATS[id]
    p.exts = p.exts.filter(keep_id_2) if Array.isArray(p.exts) else []
    def seen(b):
        cfor ; b; b = b.next:
            o = OPS[b.op]
            if o and o.ext and not p.exts.includes(o.ext):
                p.exts.push(o.ext)
            if b.args:
                forin k in b.args:
                    v = b.args[k]
                    if v and typeof(v) == "object" and v.op:
                        seen(v)
            if b.subs:
                forin k in b.subs:
                    seen(b.subs[k])
    def each_t_5(t):
        def each_s_11(s):
            return seen(s.b)
        return (t.scripts or []).forEach(each_s_11)
    p.targets.forEach(each_t_5)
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
                v = b.args[k]
                if v and typeof(v) == "object" and v.op:
                    ensureIds(v)
        if b.subs:
            forin k in b.subs:
                ensureIds(b.subs[k])
def download(name, text, type):
    a = el("a")
    a.href = URL.createObjectURL(Blob([text], {"type": type or "application/json"}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    def later_5():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(later_5, 500)
def safeName():
    return (E.proj.name or "project").replace(regex(r"[^\w\- ]+", "g"), "").trim() or "project"
def saveFile():
    E.proj.name = $("#pname").value or "Untitled"
    download(safeName() + ".tide", E.rt.save())
    E.dirty = False
def openFile():
    inp = el("input")
    inp.type = "file"
    inp.accept = ".tide,.json,application/json"
    async def onchange_5():
        f = inp.files[0]
        if not f:
            return
        try:
            p = JSON.parse(await f.text())
            if not p.targets:
                raise Error("not a Tidepool project")
            await loadProject(p)
            toast("Opened " + (p.name or f.name) + "!")
        except Exception as e:
            alert("That file could not be opened: " + e.message)
    inp.onchange = onchange_5
    inp.click()
async def exportPlayer():
    E.proj.name = $("#pname").value or "Untitled"
    def get(f):
        def then_r(r):
            return r.text()
        return fetch(f).then(then_r)
    rt, bl0, ex, ex2, st, css = await Promise.all([get("runtime.js"), get("blocks.js"), get("extensions.js"), get("extensions2.js"), get("stage.js"), get("tidepool.css")])
    bl = bl0 + "\n" + ex + "\n" + ex2
    data = E.rt.save().replace(regex(r"<", "g"), "\\u003c")
    html = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(E.proj.name) + "</title><style>" + css + "</style></head><body class=\"player\"><div class=\"pbar\"><button id=\"pg\" aria-label=\"Green flag\">&#9873;</button><button id=\"ps\" aria-label=\"Stop\">&#9632;</button><span>" + esc(E.proj.name) + "</span><em>Made with Tidepool</em></div><div id=\"stage\"></div><script>" + rt.replace(regex(r"<\/script>", "g"), "<\\/script>") + "\n" + bl.replace(regex(r"<\/script>", "g"), "<\\/script>") + "\n" + st.replace(regex(r"<\/script>", "g"), "<\\/script>") + "\nconst S=TidepoolStage.create(document.getElementById(\"stage\"),{captureKeys:true,dragMonitors:false});S.rt.load(" + data + ").then(()=>{S.reset();S.rt.start();});document.getElementById(\"pg\").onclick=()=>{S.rt.green();S.canvas.focus();};document.getElementById(\"ps\").onclick=()=>{S.rt.stopAll();};</script></body></html>"
    download(safeName() + ".html", html, "text/html")
    toast("Saved a player page you can open anywhere!")
saveT = 0
def scheduleSave():
    clearTimeout(saveT)
    def later_6():
        try:
            localStorage.setItem("tidepool_autosave", E.rt.save())
        except Exception as e:
            pass
    saveT = setTimeout(later_6, 1500)
def toast(m):
    e = $("#toast")
    e.textContent = m
    e.classList.add("on")
    clearTimeout(toast._t)
    def later_7():
        return e.classList.remove("on")
    toast._t = setTimeout(later_7, 2200)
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
    def onclick_17(e):
        e.stopPropagation()
        r = btn.getBoundingClientRect()
        ctxMenu({"clientX": r.left, "clientY": r.bottom + 4}, items())
    btn.onclick = onclick_17
def setupTop():
    def menu_fn():
        def fn_10():
            if not E.dirty or confirm("Start a new project? Unsaved changes will be lost."):
                loadProject(LIB.blank())
        return [["New project", fn_10], ["Open from your computer...", openFile], ["Save to your computer", saveFile], "-", ["Save as a web page (player)", exportPlayer]]
    menu($("#mFile"), menu_fn)
    def menu_fn_2():
        def map_n_2(n):
            def fn_11():
                if not E.dirty or confirm("Open the example? Unsaved changes will be lost."):
                    loadProject(LIB.EXAMPLES[n]())
            return [n, fn_11]
        return Object.keys(LIB.EXAMPLES).map(map_n_2)
    menu($("#mExamples"), menu_fn_2)
    def menu_fn_3():
        def fn_12():
            E.rt.turbo = not E.rt.turbo
            E.proj.settings.turbo = E.rt.turbo
            toast("Turbo mode " + ("on" if E.rt.turbo else "off") + "!")
        def fn_13():
            E.rt.fps = 60 if E.rt.fps == 30 else 30
            E.proj.settings.fps = E.rt.fps
            toast("Running at " + E.rt.fps + " frames a second!")
        def fn_14():
            E.rt.maxClones = 1000 if E.rt.maxClones == 300 else 300
        return [[("Turn off" if E.rt.turbo else "Turn on") + " turbo mode", fn_12], ["Frame rate: " + E.rt.fps + " (switch to " + (60 if E.rt.fps == 30 else 30) + ")", fn_13], ["Clone limit: " + E.rt.maxClones + " (switch to " + (1000 if E.rt.maxClones == 300 else 300) + ")", fn_14]]
    menu($("#mSettings"), menu_fn_3)
    def onclick_18():
        E.rt.green()
        E.S.canvas.focus()
    $("#bFlag").onclick = onclick_18
    def onclick_19():
        E.rt.stopAll()
        E.S.drawMonitors()
    $("#bStop").onclick = onclick_19
    def onclick_20():
        E.stageMode = "small" if E.stageMode == "normal" else "normal"
        document.body.dataset.stage = E.stageMode
    $("#bSize").onclick = onclick_20
    def onclick_21():
        box = $("#stagewrap")
        if document.fullscreenElement:
            document.exitFullscreen()
        else:
            box.requestFullscreen and box.requestFullscreen()
    $("#bFull").onclick = onclick_21
    def on_input_4():
        E.proj.name = $("#pname").value
        scheduleSave()
    $("#pname").addEventListener("input", on_input_4)
    def onclick_22(e):
        r = e.currentTarget.getBoundingClientRect()
        def fn_15():
            return addSprite(LIB.SPRITES[Math.floor(Math.random() * LIB.SPRITES.length)][0])
        ctxMenu({"clientX": r.left - 120, "clientY": r.top - 130}, [["Choose a sprite", spriteLibrary], ["Paint", paintNewSprite], ["Upload a picture", uploadSprite], ["Surprise me", fn_15]])
    $("#addSprite").onclick = onclick_22
    $("#addBackdrop").onclick = backdropLibrary
    def each_b_5(b):
        def onclick_23():
            return setTab(b.dataset.t)
        b.onclick = onclick_23
    document.querySelectorAll(".tabbtn").forEach(each_b_5)
    def onclick_24():
        E.zoom = Math.min(1.6, E.zoom + 0.15)
        drawScripts()
    $("#zin").onclick = onclick_24
    def onclick_25():
        E.zoom = Math.max(0.5, E.zoom - 0.15)
        drawScripts()
    $("#zout").onclick = onclick_25
    def onclick_26():
        E.zoom = 1
        drawScripts()
    $("#zres").onclick = onclick_26
    def on_keydown_3(e):
        if (e.ctrlKey or e.metaKey) and not e.target.closest("input,textarea,select"):
            k = e.key.toLowerCase()
            if k == "z":
                e.preventDefault()
                redo() if e.shiftKey else undo()
            elif k == "y":
                e.preventDefault()
                redo()
            elif k == "s":
                e.preventDefault()
                saveFile()
    window.addEventListener("keydown", on_keydown_3)
    def on_beforeunload(e):
        if E.dirty:
            try:
                localStorage.setItem("tidepool_autosave", E.rt.save())
            except Exception as x:
                pass
    window.addEventListener("beforeunload", on_beforeunload)
# ---------- start ----------
async def init():
    host = $("#stage")
    def on_error(err, th):
        console.error(err)
        toast("Oops: " + (err.message if err and err.message else err))
    def keys_when():
        return E.tab != "costumes" or True
    E.S = window.TidepoolStage.create(host, {"onError": on_error, "keysWhen": keys_when})
    E.rt = E.S.rt
    WS.palette = $("#palette")
    WS.scroll = $("#wsscroll")
    WS.canvas = $("#wscanvas")
    WS.palette.addEventListener("pointerdown", pointerDownPalette)
    WS.canvas.addEventListener("pointerdown", pointerDownWorkspace)
    WS.scroll.addEventListener("contextmenu", wsContext)
    def on_scroll():
        cur = catOrder()[0]
        def each_s_12(s):
            if s.offsetTop - WS.palette.offsetTop <= WS.palette.scrollTop + 30 and not s.classList.contains("empty"):
                cur = s.dataset.cat
        WS.palette.querySelectorAll(".psec").forEach(each_s_12)
        if cur != E.cat:
            E.cat = cur
            drawCats()
    WS.palette.addEventListener("scroll", on_scroll)
    def on_wheel(e):
        if e.ctrlKey:
            e.preventDefault()
            E.zoom = Math.max(0.5, Math.min(1.6, E.zoom + (0.1 if e.deltaY < 0 else -0.1)))
            drawScripts()
    WS.scroll.addEventListener("wheel", on_wheel, {"passive": False})
    def each_e(e):
        e.innerHTML = window.TPIcons.svg(e.dataset.ico, +e.dataset.s or 18)
        if e.dataset.fill:
            e.firstChild.style.fill = "currentColor"
    document.querySelectorAll("[data-ico]").forEach(each_e)
    setupTop()
    proj = None
    try:
        s = localStorage.getItem("tidepool_autosave")
        if s and not regex(r"[?&]new", "").test(location.search):
            proj = JSON.parse(s)
    except Exception as e:
        pass
    ex = regex(r"[?&]example=([^&]+)", "").exec(location.search)
    if ex and LIB.EXAMPLES[decodeURIComponent(ex[1])]:
        proj = LIB.EXAMPLES[decodeURIComponent(ex[1])]()
    await loadProject(proj if proj and proj.targets else LIB.EXAMPLES["Hello, tide!"]())
    E.rt.start()
    def on_resize():
        pass
    window.addEventListener("resize", on_resize)
window.addEventListener("DOMContentLoaded", init)
