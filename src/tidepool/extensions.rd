# radix: js
# Tidepool extensions: extra block sets you add from the Extension menu (Arrays, Objects, Heaps, Bricks, Tuples, Vectors).
# Values are plain text so they work with variables, speech bubbles and saving: arrays and objects are JSON text, tuples look like (1, 2), vectors like <3, 4>.
def fn_global_zm7l(global_):
    use strict
    BL = global_.TidepoolBlocks
    R = global_.TidepoolRuntime
    U = R.util
    num = U.num
    str = U.str
    bool = U.bool
    B = BL.B
    W = R.W
    H = R.H
    def add(id, name, desc, glyph, color, dark, icon, group, blocks):
        BL.CATS[id] = {"name": name, "color": dark, "icon": icon, "ext": True}
        BL.PALETTE[id] = blocks
        BL.EXTS.push({"id": id, "name": name, "desc": desc, "glyph": glyph, "color": color, "dark": dark, "icon": icon, "group": group})
    # ---- helpers
    def J(v):
        try:
            return JSON.parse(String(v))
        except Exception as e:
            return undefined
    def arr(v):
        if Array.isArray(v):
            return v
        x = J(v)
        return x if Array.isArray(x) else []
    def obj(v):
        x = J(v)
        return x if x and typeof(x) == "object" and not Array.isArray(x) else {}
    def lit(v):
        if typeof(v) != "string":
            return v
        t = v.trim()
        if regex(r"^[\[{]", "").test(t):
            x = J(t)
            if x != undefined:
                return x
        return num(v) if U.isNumLike(v) else v
    # text typed in a slot becomes a number, array or object when it looks like one
    def out(x):
        return JSON.stringify(x) if x is not null and typeof(x) == "object" else ("" if x == undefined else x)
    def at(i, len):
        if i == "last":
            return len
        if i == "random":
            return Math.floor(Math.random() * len) + 1
        return Math.floor(num(i))
    def same(a, b):
        return JSON.stringify(lit(a)) == JSON.stringify(lit(b))
    def getV(rt, th, n):
        return rt.getVar(th.t, str(n))
    def setV(rt, th, n, v):
        return rt.setVar(th.t, str(n), v)
    # ---------- Arrays ----------
    ARR = ["array_empty", "array_of", "array_split", "--", "array_item", "array_length", "array_index", "array_has", "--", "array_add", "array_set", "array_del", "array_insert", "--", "array_join", "array_rev", "array_sort", "array_slice", "--", "array_push_var", "array_set_var"]
    def b_fn():
        return "[]"
    B("array_empty", "arrays", "rep", "empty array", b_fn)
    def b_fn_th(th, a):
        return JSON.stringify([a("a"), a("b"), a("c")].map(lit))
    B("array_of", "arrays", "rep", "array {a|s|1} {b|s|2} {c|s|3}", b_fn_th)
    def b_fn_th_2(th, a):
        return JSON.stringify(str(a("s")).split(str(a("sep"))).map(lit))
    B("array_split", "arrays", "rep", "split {s|s|a b c} into an array by {sep|s| }", b_fn_th_2)
    def b_fn_th_3(th, a):
        l = arr(a("arr"))
        return out(l[at(a("i"), l.length) - 1])
    B("array_item", "arrays", "rep", "item {i|n|1} of array {arr|s|[1,2,3]}", b_fn_th_3)
    def b_fn_th_4(th, a):
        return arr(a("arr")).length
    B("array_length", "arrays", "rep", "length of array {arr|s|[1,2,3]}", b_fn_th_4)
    def b_fn_th_5(th, a):
        x = a("x")
        def find_index_y(y):
            return same(y, x)
        return arr(a("arr")).findIndex(find_index_y) + 1
    B("array_index", "arrays", "rep", "position of {x|s|2} in array {arr|s|[1,2,3]}", b_fn_th_5)
    def b_fn_th_6(th, a):
        x = a("x")
        def any_y(y):
            return same(y, x)
        return arr(a("arr")).some(any_y)
    B("array_has", "arrays", "bool", "array {arr|s|[1,2,3]} contains {x|s|2}?", b_fn_th_6)
    def b_fn_th_7(th, a):
        return JSON.stringify(arr(a("arr")).concat([lit(a("x"))]))
    B("array_add", "arrays", "rep", "array {arr|s|[1,2,3]} with {x|s|4} added", b_fn_th_7)
    def b_fn_th_8(th, a):
        l = arr(a("arr"))
        i = at(a("i"), l.length) - 1
        if i >= 0 and i < l.length:
            l[i] = lit(a("x"))
        return JSON.stringify(l)
    B("array_set", "arrays", "rep", "array {arr|s|[1,2,3]} with item {i|n|1} set to {x|s|9}", b_fn_th_8)
    def b_fn_th_9(th, a):
        l = arr(a("arr"))
        i = at(a("i"), l.length) - 1
        if i >= 0 and i < l.length:
            l.splice(i, 1)
        return JSON.stringify(l)
    B("array_del", "arrays", "rep", "array {arr|s|[1,2,3]} without item {i|n|1}", b_fn_th_9)
    def b_fn_th_10(th, a):
        l = arr(a("arr"))
        i = clampI(at(a("i"), l.length + 1) - 1, 0, l.length)
        l.splice(i, 0, lit(a("x")))
        return JSON.stringify(l)
    B("array_insert", "arrays", "rep", "array {arr|s|[1,2,3]} with {x|s|9} inserted at {i|n|1}", b_fn_th_10)
    def b_fn_th_11(th, a):
        def map_x(x):
            return str(out(x))
        return arr(a("arr")).map(map_x).join(str(a("sep")))
    B("array_join", "arrays", "rep", "join array {arr|s|[1,2,3]} with {sep|s|, }", b_fn_th_11)
    def b_fn_th_12(th, a):
        return JSON.stringify(arr(a("arr")).reverse())
    B("array_rev", "arrays", "rep", "reversed {arr|s|[1,2,3]}", b_fn_th_12)
    def b_fn_th_13(th, a):
        def compare_x(x, y):
            return x - y if typeof(x) == "number" and typeof(y) == "number" else str(out(x)).localeCompare(str(out(y)))
        return JSON.stringify(arr(a("arr")).sort(compare_x))
    B("array_sort", "arrays", "rep", "sorted {arr|s|[3,1,2]}", b_fn_th_13)
    def b_fn_th_14(th, a):
        l = arr(a("arr"))
        return JSON.stringify(l.slice(Math.max(0, num(a("from")) - 1), Math.max(0, num(a("to")))))
    B("array_slice", "arrays", "rep", "items {from|n|1} to {to|n|2} of {arr|s|[1,2,3]}", b_fn_th_14)
    @function
    def b_fn_th_15(th, a):
        l = arr(getV(this, th, a("var")))
        l.push(lit(a("x")))
        setV(this, th, a("var"), JSON.stringify(l))
    B("array_push_var", "arrays", "stack", "add {x|s|thing} to the array in {var|v}", b_fn_th_15)
    @function
    def b_fn_th_16(th, a):
        l = arr(getV(this, th, a("var")))
        i = at(a("i"), l.length) - 1
        if i >= 0 and i < l.length:
            l[i] = lit(a("x"))
        setV(this, th, a("var"), JSON.stringify(l))
    B("array_set_var", "arrays", "stack", "set item {i|n|1} of the array in {var|v} to {x|s|9}", b_fn_th_16)
    def clampI(v, lo, hi):
        return Math.max(lo, Math.min(hi, v))
    # ---------- Objects ----------
    OBJ = ["obj_empty", "obj_of", "--", "obj_get", "obj_has", "obj_keys", "obj_values", "obj_size", "--", "obj_set", "obj_del", "obj_merge", "--", "obj_set_var"]
    def b_fn_2():
        return "{}"
    B("obj_empty", "objects", "rep", "empty object", b_fn_2)
    def b_fn_th_17(th, a):
        return JSON.stringify({[str(a("k"))]: lit(a("v"))})
    B("obj_of", "objects", "rep", "object {k|s|name} : {v|s|Tide}", b_fn_th_17)
    def b_fn_th_18(th, a):
        return out(obj(a("o"))[str(a("key"))])
    B("obj_get", "objects", "rep", "value of {key|s|name} in {o|s|}", b_fn_th_18)
    def b_fn_th_19(th, a):
        return Object.prototype.hasOwnProperty.call(obj(a("o")), str(a("key")))
    B("obj_has", "objects", "bool", "object {o|s|} has {key|s|name}?", b_fn_th_19)
    def b_fn_th_20(th, a):
        return JSON.stringify(Object.keys(obj(a("o"))))
    B("obj_keys", "objects", "rep", "keys of {o|s|}", b_fn_th_20)
    def b_fn_th_21(th, a):
        return JSON.stringify(Object.values(obj(a("o"))))
    B("obj_values", "objects", "rep", "values of {o|s|}", b_fn_th_21)
    def b_fn_th_22(th, a):
        return Object.keys(obj(a("o"))).length
    B("obj_size", "objects", "rep", "size of {o|s|}", b_fn_th_22)
    def b_fn_th_23(th, a):
        o = obj(a("o"))
        o[str(a("key"))] = lit(a("v"))
        return JSON.stringify(o)
    B("obj_set", "objects", "rep", "object {o|s|} with {key|s|name} set to {v|s|Tide}", b_fn_th_23)
    def b_fn_th_24(th, a):
        o = obj(a("o"))
        del o[str(a("key"))]
        return JSON.stringify(o)
    B("obj_del", "objects", "rep", "object {o|s|} without {key|s|name}", b_fn_th_24)
    def b_fn_th_25(th, a):
        return JSON.stringify(Object.assign({}, obj(a("a")), obj(a("b"))))
    B("obj_merge", "objects", "rep", "merge {a|s|} and {b|s|}", b_fn_th_25)
    @function
    def b_fn_th_26(th, a):
        o = obj(getV(this, th, a("var")))
        o[str(a("key"))] = lit(a("v"))
        setV(this, th, a("var"), JSON.stringify(o))
    B("obj_set_var", "objects", "stack", "set {key|s|name} of the object in {var|v} to {v|s|Tide}", b_fn_th_26)
    # ---------- Heaps: the smallest priority comes out first; a heap lives in a variable ----------
    HEAP = ["heap_new", "heap_push", "heap_pop", "--", "heap_top", "heap_top_pri", "heap_size", "heap_empty"]
    def hp(rt, th, n):
        def keep_e(e):
            return Array.isArray(e) and e.length == 2
        return arr(getV(rt, th, n)).filter(keep_e)
    def hsave(rt, th, n, h):
        return setV(rt, th, n, JSON.stringify(h))
    @function
    def b_fn_th_27(th, a):
        hsave(this, th, a("var"), [])
    B("heap_new", "heaps", "stack", "make {var|v} an empty heap", b_fn_th_27)
    @function
    def b_fn_th_28(th, a):
        h = hp(this, th, a("var"))
        h.push([num(a("p")), lit(a("x"))])
        i = h.length - 1
        while i > 0:
            p = i - 1 >> 1
            if h[p][0] <= h[i][0]:
                break
            js(r"""[h[p], h[i]] = [h[i], h[p]];""")
            i = p
        hsave(this, th, a("var"), h)
    B("heap_push", "heaps", "stack", "push {x|s|thing} with priority {p|n|1} onto the heap in {var|v}", b_fn_th_28)
    @function
    def b_fn_th_29(th, a):
        h = hp(this, th, a("var"))
        if not h.length:
            return ""
        top = h[0]
        last = h.pop()
        if h.length:
            h[0] = last
            i = 0
            cfor ; ; :
                l = 2 * i + 1
                r = l + 1
                m = i
                if l < h.length and h[l][0] < h[m][0]:
                    m = l
                if r < h.length and h[r][0] < h[m][0]:
                    m = r
                if m == i:
                    break
                js(r"""[h[m], h[i]] = [h[i], h[m]];""")
                i = m
        hsave(this, th, a("var"), h)
        return out(top[1])
    B("heap_pop", "heaps", "rep", "pop smallest from the heap in {var|v}", b_fn_th_29)
    @function
    def b_fn_th_30(th, a):
        h = hp(this, th, a("var"))
        return out(h[0][1]) if h.length else ""
    B("heap_top", "heaps", "rep", "smallest in the heap in {var|v}", b_fn_th_30)
    @function
    def b_fn_th_31(th, a):
        h = hp(this, th, a("var"))
        return h[0][0] if h.length else ""
    B("heap_top_pri", "heaps", "rep", "smallest priority in the heap in {var|v}", b_fn_th_31)
    @function
    def b_fn_th_32(th, a):
        return hp(this, th, a("var")).length
    B("heap_size", "heaps", "rep", "size of the heap in {var|v}", b_fn_th_32)
    @function
    def b_fn_th_33(th, a):
        return hp(this, th, a("var")).length == 0
    B("heap_empty", "heaps", "bool", "heap in {var|v} is empty?", b_fn_th_33)
    # ---------- Old Bricks (colored squares on the pen layer): kept so older projects still run, no longer in the palette ----------
    BR = ["bk_define", "bk_forget_type", "--", "bk_type_exists", "bk_types", "bk_type_fields", "bk_type_field_kind", "bk_type_parent", "bk_type_sub", "--", "bk_new", "bk_get", "bk_has", "bk_set", "bk_set_var", "bk_change_var", "bk_merge", "--", "bk_fields", "bk_type", "bk_is", "bk_valid", "bk_same", "--", "bk_add_kid", "bk_add_kid_var", "bk_remove_kid", "bk_kids", "bk_kid", "bk_kid_count", "bk_kids_of", "bk_inside", "bk_count_inside", "bk_depth", "--", "bk_to_tag", "bk_from_tag"]
    def bs(rt):
        return rt._bsize or (rt._bsize := 24)
    def bm(rt):
        return rt._bricks or (rt._bricks := Map())
    def paintBrick(rt, c, r, color):
        s = bs(rt)
        x = W / 2 + c * s
        y = H / 2 - (r + 1) * s
        rt.pen.clearRect(x, y, s, s)
        if color:
            rt.pen.fillStyle = color
            rt.pen.fillRect(x, y, s, s)
            rt.pen.strokeStyle = "rgba(0,0,0,.25)"
            rt.pen.lineWidth = 1
            rt.pen.strokeRect(x + .5, y + .5, s - 1, s - 1)
        rt._redraw = True
    def hex(v):
        t = str(v).trim()
        def map_c(c):
            return c + c
        return t.toLowerCase() if regex(r"^#[0-9a-f]{6}$", "i").test(t) else ("#" + t.slice(1).split("").map(map_c).join("").toLowerCase() if regex(r"^#[0-9a-f]{3}$", "i").test(t) else "#c0392b")
    @function
    def b_fn_th_34(th, a):
        this._bsize = Math.max(4, Math.min(240, num(a("n"))))
        bm(this).clear()
    B("brick_size", "bricks", "stack", "set brick size to {n|n|24}", b_fn_th_34)
    @function
    def b_fn_th_35(th, a):
        c = Math.floor(num(a("c")))
        r = Math.floor(num(a("r")))
        col = hex(a("color"))
        bm(this).set(c + "," + r, col)
        paintBrick(this, c, r, col)
    B("brick_place", "bricks", "stack", "place a {color|c|#c0392b} brick at column {c|n|0} row {r|n|0}", b_fn_th_35)
    @function
    def b_fn_th_36(th, a):
        c = Math.floor(num(a("c")))
        r = Math.floor(num(a("r")))
        if bm(this).delete(c + "," + r):
            paintBrick(this, c, r, None)
    B("brick_remove", "bricks", "stack", "remove the brick at column {c|n|0} row {r|n|0}", b_fn_th_36)
    @function
    def b_fn_3():
        for k in [*bm(this).keys()]:
            const [c, r] = k.split(",").map(Number)
            paintBrick(this, c, r, None)
        bm(this).clear()
    B("brick_clear", "bricks", "stack", "remove all bricks", b_fn_3)
    @function
    def b_fn_th_37(th, a):
        return bm(this).has(Math.floor(num(a("c"))) + "," + Math.floor(num(a("r"))))
    B("brick_has", "bricks", "bool", "brick at column {c|n|0} row {r|n|0}?", b_fn_th_37)
    @function
    def b_fn_th_38(th, a):
        return bm(this).get(Math.floor(num(a("c"))) + "," + Math.floor(num(a("r")))) or ""
    B("brick_color", "bricks", "rep", "color of brick at column {c|n|0} row {r|n|0}", b_fn_th_38)
    @function
    def b_fn_th_39(th):
        return bm(this).has(Math.floor(th.t.x / bs(this)) + "," + Math.floor(th.t.y / bs(this)))
    B("brick_on", "bricks", "bool", "this sprite is on a brick?", b_fn_th_39)
    @function
    def b_fn_th_40(th, a):
        return Math.floor(num(a("x")) / bs(this))
    B("brick_col", "bricks", "rep", "column at x {x|n|0}", b_fn_th_40)
    @function
    def b_fn_th_41(th, a):
        return Math.floor(num(a("y")) / bs(this))
    B("brick_row", "bricks", "rep", "row at y {y|n|0}", b_fn_th_41)
    @function
    def b_fn_th_42(th, a):
        return (num(a("c")) + .5) * bs(this)
    B("brick_x", "bricks", "rep", "x of the middle of column {c|n|0}", b_fn_th_42)
    @function
    def b_fn_th_43(th, a):
        return (num(a("r")) + .5) * bs(this)
    B("brick_y", "bricks", "rep", "y of the middle of row {r|n|0}", b_fn_th_43)
    oldClear = R.prototype.clearPen
    @function
    def clear_pen():
        if this._bricks:
            this._bricks.clear()
        return oldClear.call(this)
    R.prototype.clearPen = clear_pen
    # ---------- Tuples: a fixed group of values written like (1, 2) ----------
    TUP = ["tup_two", "tup_three", "--", "tup_item", "tup_first", "tup_second", "tup_length", "--", "tup_swap", "tup_with", "tup_eq", "tup_to_array", "tup_from_array"]
    def tp(v):
        s = str(v).trim()
        if s[0] != "(" or s[s.length - 1] != ")":
            return []
        x = J("[" + s.slice(1, -1) + "]")
        return x if Array.isArray(x) else []
    def tstr(items):
        def map_x_2(x):
            return JSON.stringify(x)
        return "(" + items.map(map_x_2).join(", ") + ")"
    def tl(v):
        return (num(v) if U.isNumLike(v) else v) if typeof(v) == "string" and not regex(r"^[\[{]", "").test(v.trim()) else lit(v)
    def b_fn_th_44(th, a):
        return tstr([tl(a("a")), tl(a("b"))])
    B("tup_two", "tuples", "rep", "tuple {a|s|1} , {b|s|2}", b_fn_th_44)
    def b_fn_th_45(th, a):
        return tstr([tl(a("a")), tl(a("b")), tl(a("c"))])
    B("tup_three", "tuples", "rep", "tuple {a|s|1} , {b|s|2} , {c|s|3}", b_fn_th_45)
    def b_fn_th_46(th, a):
        t = tp(a("t"))
        return out(t[at(a("i"), t.length) - 1])
    B("tup_item", "tuples", "rep", "item {i|n|1} of tuple {t|s|(1, 2)}", b_fn_th_46)
    def b_fn_th_47(th, a):
        return out(tp(a("t"))[0])
    B("tup_first", "tuples", "rep", "first of tuple {t|s|(1, 2)}", b_fn_th_47)
    def b_fn_th_48(th, a):
        return out(tp(a("t"))[1])
    B("tup_second", "tuples", "rep", "second of tuple {t|s|(1, 2)}", b_fn_th_48)
    def b_fn_th_49(th, a):
        return tp(a("t")).length
    B("tup_length", "tuples", "rep", "length of tuple {t|s|(1, 2)}", b_fn_th_49)
    def b_fn_th_50(th, a):
        return tstr(tp(a("t")).reverse())
    B("tup_swap", "tuples", "rep", "swap {t|s|(1, 2)}", b_fn_th_50)
    def b_fn_th_51(th, a):
        t = tp(a("t"))
        i = at(a("i"), t.length) - 1
        if i >= 0 and i < t.length:
            t[i] = tl(a("x"))
        return tstr(t)
    B("tup_with", "tuples", "rep", "tuple {t|s|(1, 2)} with item {i|n|1} replaced by {x|s|9}", b_fn_th_51)
    def b_fn_th_52(th, a):
        return JSON.stringify(tp(a("a"))) == JSON.stringify(tp(a("b")))
    B("tup_eq", "tuples", "bool", "{a|s|(1, 2)} is the same tuple as {b|s|(1, 2)}?", b_fn_th_52)
    def b_fn_th_53(th, a):
        return JSON.stringify(tp(a("t")))
    B("tup_to_array", "tuples", "rep", "tuple {t|s|(1, 2)} as an array", b_fn_th_53)
    def b_fn_th_54(th, a):
        return tstr(arr(a("arr")))
    B("tup_from_array", "tuples", "rep", "array {arr|s|[1,2]} as a tuple", b_fn_th_54)
    # ---------- Vectors: a pair of numbers written like <3, 4> ----------
    VEC = ["vec_new", "vec_x", "vec_y", "--", "vec_add", "vec_sub", "vec_scale", "vec_dot", "--", "vec_len", "vec_norm", "vec_dir", "vec_rot", "vec_dist", "--", "vec_pos", "vec_goto", "vec_move"]
    def rn(n):
        return Math.round(n * 1e6) / 1e6
    def vp(v):
        m = regex(r"^\s*<\s*(-?[\d.]+(?:e[+-]?\d+)?)\s*,\s*(-?[\d.]+(?:e[+-]?\d+)?)\s*>\s*$", "i").exec(str(v))
        return [Number(m[1]), Number(m[2])] if m else [0, 0]
    def vs(x, y):
        return "<" + rn(x) + ", " + rn(y) + ">"
    def b_fn_th_55(th, a):
        return vs(num(a("x")), num(a("y")))
    B("vec_new", "vectors", "rep", "vector x: {x|n|3} y: {y|n|4}", b_fn_th_55)
    def b_fn_th_56(th, a):
        return vp(a("v"))[0]
    B("vec_x", "vectors", "rep", "x of {v|s|<3, 4>}", b_fn_th_56)
    def b_fn_th_57(th, a):
        return vp(a("v"))[1]
    B("vec_y", "vectors", "rep", "y of {v|s|<3, 4>}", b_fn_th_57)
    def b_fn_th_58(th, a):
        p = vp(a("a"))
        q = vp(a("b"))
        return vs(p[0] + q[0], p[1] + q[1])
    B("vec_add", "vectors", "rep", "{a|s|<3, 4>} + {b|s|<1, 1>}", b_fn_th_58)
    def b_fn_th_59(th, a):
        p = vp(a("a"))
        q = vp(a("b"))
        return vs(p[0] - q[0], p[1] - q[1])
    B("vec_sub", "vectors", "rep", "{a|s|<3, 4>} - {b|s|<1, 1>}", b_fn_th_59)
    def b_fn_th_60(th, a):
        p = vp(a("v"))
        const k = num(a("k"))
        return vs(p[0] * k, p[1] * k)
    B("vec_scale", "vectors", "rep", "{v|s|<3, 4>} times {k|n|2}", b_fn_th_60)
    def b_fn_th_61(th, a):
        p = vp(a("a"))
        q = vp(a("b"))
        return rn(p[0] * q[0] + p[1] * q[1])
    B("vec_dot", "vectors", "rep", "dot product of {a|s|<3, 4>} and {b|s|<1, 1>}", b_fn_th_61)
    def b_fn_th_62(th, a):
        p = vp(a("v"))
        return rn(Math.hypot(p[0], p[1]))
    B("vec_len", "vectors", "rep", "length of {v|s|<3, 4>}", b_fn_th_62)
    def b_fn_th_63(th, a):
        p = vp(a("v"))
        l = Math.hypot(p[0], p[1]) or 1
        return vs(p[0] / l, p[1] / l)
    B("vec_norm", "vectors", "rep", "unit vector of {v|s|<3, 4>}", b_fn_th_63)
    def b_fn_th_64(th, a):
        p = vp(a("v"))
        return rn(U.wrapDir(90 - Math.atan2(p[1], p[0]) * 180 / Math.PI))
    B("vec_dir", "vectors", "rep", "direction of {v|s|<3, 4>}", b_fn_th_64)
    def b_fn_th_65(th, a):
        p = vp(a("v"))
        r = -num(a("deg")) * Math.PI / 180
        c = Math.cos(r)
        s = Math.sin(r)
        return vs(p[0] * c - p[1] * s, p[0] * s + p[1] * c)
    B("vec_rot", "vectors", "rep", "rotate {v|s|<3, 4>} by {deg|n|90} degrees", b_fn_th_65)
    def b_fn_th_66(th, a):
        p = vp(a("a"))
        q = vp(a("b"))
        return rn(Math.hypot(p[0] - q[0], p[1] - q[1]))
    B("vec_dist", "vectors", "rep", "distance from {a|s|<0, 0>} to {b|s|<3, 4>}", b_fn_th_66)
    def b_fn_th_67(th):
        return vs(th.t.x, th.t.y)
    B("vec_pos", "vectors", "rep", "position of this sprite", b_fn_th_67)
    @function
    def b_fn_th_68(th, a):
        p = vp(a("v"))
        this.moveTo(th.t, p[0], p[1])
    B("vec_goto", "vectors", "stack", "go to {v|s|<0, 0>}", b_fn_th_68)
    @function
    def b_fn_th_69(th, a):
        p = vp(a("v"))
        this.moveTo(th.t, th.t.x + p[0], th.t.y + p[1])
    B("vec_move", "vectors", "stack", "move by {v|s|<10, 0>}", b_fn_th_69)
    # ---- register the six sets (colors follow the picker cards: bright tile, darker band)
    # ---------- Bricks: struct-like tags. A brick has a type name, typed fields and child bricks, and reads like a tag:
    # <Player hp="10" name="Bo"><Item name="Key" /></Player>. Types can extend other types. A brick is plain JSON text:
    # {"brick":"Player","fields":{"hp":10},"kids":[...]} ----------
    def A(v):
        return JSON.stringify(v)
    def lit2(v):
        return True if v == "true" else (False if v == "false" else lit(v))
    def bt(rt):
        return rt._btypes or (rt._btypes := Map())
    def bkOf(v):
        x = v if typeof(v) == "object" and v else J(str(v))
        return {"brick": x.brick, "fields": x.fields if x.fields and typeof(x.fields) == "object" and not Array.isArray(x.fields) else {}, "kids": x.kids if Array.isArray(x.kids) else []} if x and typeof(x) == "object" and not Array.isArray(x) and typeof(x.brick) == "string" else None
    def bkOut(b):
        return JSON.stringify({"brick": b.brick, "fields": b.fields, "kids": b.kids})
    KINDS = ["number", "text", "boolean", "any"]
    def kindOk(k, v):
        return typeof(v) == "number" or typeof(v) == "string" and v.trim() != "" and U.isNumLike(v) if k == "number" else (typeof(v) == "boolean" or v == "true" or v == "false" if k == "boolean" else (typeof(v) != "object" or v is null if k == "text" else True))
    def kindFix(k, v):
        return num(v) if k == "number" else (bool(v) if k == "boolean" else (str(out(v)) if k == "text" else v))
    def parseDecl(s):
        s = str(s).trim()
        o = {}
        if not s:
            return o
        j = J(s)
        if j and typeof(j) == "object" and not Array.isArray(j):
            forin k in j:
                o[k] = {"def": j[k], "kind": "any"}
            return o
        for part in s.split(","):
            m = regex(r"^\s*([\w-]+)\s*(?::\s*(\w+))?\s*(?:=(.*))?$", "").exec(part)
            if not m:
                continue
            kind = m[2] if KINDS.includes(m[2]) else "any"
            o[m[1]] = {"def": (0 if kind == "number" else (False if kind == "boolean" else "")) if m[3] == undefined else lit2(m[3].trim()), "kind": kind}
        return o
    def chain(rt, name):
        o = []
        n = name
        g = 0
        while n and bt(rt).has(n) and (g++) < 30:
            o.unshift(n)
            n = bt(rt).get(n).parent
        return o
    def declOf(rt, name):
        d = {}
        for t in chain(rt, name):
            Object.assign(d, bt(rt).get(t).fields)
        return d
    def isA(rt, name, t):
        return chain(rt, name).includes(t) or name == t
    def mkBrick(rt, type, over):
        d = declOf(rt, type)
        f = {}
        forin k in d:
            f[k] = d[k].def
        known = bt(rt).has(type)
        ov = parseDecl2(over)
        forin k in ov:
            if known and not d[k]:
                continue
            f[k] = kindFix(d[k].kind, ov[k]) if known and d[k] else ov[k]
        return {"brick": type, "fields": f, "kids": []}
    def parseDecl2(s):
        s = str(s).trim()
        o = {}
        if not s:
            return o
        j = J(s)
        if j and typeof(j) == "object" and not Array.isArray(j):
            return j
        for part in s.split(","):
            i = part.indexOf("=")
            if i > 0:
                o[part.slice(0, i).trim()] = lit2(part.slice(i + 1).trim())
        return o
    def setField(rt, b, k, v):
        k = str(k)
        d = declOf(rt, b.brick)
        if bt(rt).has(b.brick):
            if not d[k] or not kindOk(d[k].kind, lit2(v)):
                return b
            b.fields[k] = kindFix(d[k].kind, lit2(v))
        else:
            b.fields[k] = lit2(v)
        return b
    def esc(s):
        return String(s).replace(regex(r"&", "g"), "&amp;").replace(regex(r'"', "g"), "&quot;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;")
    def unesc(s):
        return s.replace(regex(r"&lt;", "g"), "<").replace(regex(r"&gt;", "g"), ">").replace(regex(r"&quot;", "g"), "\"").replace(regex(r"&amp;", "g"), "&")
    def tagOf(b, ind):
        def map_k(k):
            return " " + k + "=\"" + esc(b.fields[k] if typeof(b.fields[k]) == "string" else JSON.stringify(b.fields[k])) + "\""
        pad = "  ".repeat(ind)
        const at = Object.keys(b.fields).map(map_k).join("")
        kids = b.kids.map(bkOf).filter(Boolean)
        if not kids.length:
            return pad + "<" + b.brick + at + " />"
        def map_k_2(k):
            return tagOf(k, ind + 1)
        return pad + "<" + b.brick + at + ">\n" + kids.map(map_k_2).join("\n") + "\n" + pad + "</" + b.brick + ">"
    def parseTag(s):
        i = 0
        def ws():
            while i < s.length and regex(r"\s", "").test(s[i]):
                i += 1
        def one():
            ws()
            if s[i] != "<":
                raise 0
            i += 1
            nm = regex(r"^[A-Za-z_][\w.-]*", "").exec(s.slice(i))
            if not nm:
                raise 0
            i += nm[0].length
            const b = {"brick": nm[0], "fields": {}, "kids": []}
            cfor ; ; :
                ws()
                m = regex(r'^([\w-]+)\s*=\s*"([^"]*)"', "").exec(s.slice(i))
                if not m:
                    break
                i += m[0].length
                raw = unesc(m[2])
                b.fields[m[1]] = True if raw == "true" else (False if raw == "false" else lit(raw))
            if s.startsWith("/>", i):
                i += 2
                return b
            if s[i] != ">":
                raise 0
            i += 1
            cfor ; ; :
                ws()
                if s.startsWith("</", i):
                    end = s.indexOf(">", i)
                    if end < 0 or s.slice(i + 2, end).trim() != b.brick:
                        raise 0
                    i = end + 1
                    return b
                b.kids.push(one())
        try:
            b = one()
            return b
        except Exception as e:
            return None
    def allIn(b):
        def flat_map_k(k):
            return [k].concat(allIn(k))
        return b.kids.map(bkOf).filter(Boolean).flatMap(flat_map_k)
    def depthOf(b):
        return 1 + Math.max(0, *b.kids.map(bkOf).filter(Boolean).map(depthOf))
    def needB(v):
        return bkOf(v) or {"brick": "", "fields": {}, "kids": []}
    @function
    def b_fn_th_70(th, a):
        n = str(a("name")).trim()
        if not regex(r"^[A-Za-z_][\w.-]*$", "").test(n):
            return
        p = str(a("parent")).trim()
        bt(this).set(n, {"parent": p if p and p != n else "", "fields": parseDecl(a("f"))})
    B("bk_define", "bricks", "stack", "define brick type {name|s|Player} extending {parent|s|} with fields {f|s|hp:number=10, name:text=Bo}", b_fn_th_70)
    @function
    def b_fn_th_71(th, a):
        bt(this).delete(str(a("name")))
    B("bk_forget_type", "bricks", "stack", "forget brick type {name|s|Player}", b_fn_th_71)
    @function
    def b_fn_th_72(th, a):
        return bt(this).has(str(a("name")))
    B("bk_type_exists", "bricks", "bool", "brick type {name|s|Player} exists?", b_fn_th_72)
    @function
    def b_fn_4():
        return A([*bt(this).keys()])
    B("bk_types", "bricks", "rep", "all brick types", b_fn_4)
    @function
    def b_fn_th_73(th, a):
        return A(Object.keys(declOf(this, str(a("name")))))
    B("bk_type_fields", "bricks", "rep", "fields of brick type {name|s|Player}", b_fn_th_73)
    @function
    def b_fn_th_74(th, a):
        d = declOf(this, str(a("name")))[str(a("f"))]
        return d.kind if d else ""
    B("bk_type_field_kind", "bricks", "rep", "kind of field {f|s|hp} in brick type {name|s|Player}", b_fn_th_74)
    @function
    def b_fn_th_75(th, a):
        t = bt(this).get(str(a("name")))
        return t.parent if t else ""
    B("bk_type_parent", "bricks", "rep", "parent of brick type {name|s|Player}", b_fn_th_75)
    @function
    def b_fn_th_76(th, a):
        return isA(this, str(a("a")), str(a("b")))
    B("bk_type_sub", "bricks", "bool", "type {a|s|Boss} is a kind of {b|s|Player}?", b_fn_th_76)
    @function
    def b_fn_th_77(th, a):
        return bkOut(mkBrick(this, str(a("type")), a("f")))
    B("bk_new", "bricks", "rep", "new {type|s|Player} brick with {f|s|name=Bo}", b_fn_th_77)
    def b_fn_th_78(th, a):
        b = needB(a("b"))
        v = b.fields[str(a("f"))]
        return "" if v == undefined else out(v)
    B("bk_get", "bricks", "rep", "{f|s|hp} of brick {b|s|}", b_fn_th_78)
    def b_fn_th_79(th, a):
        return Object.prototype.hasOwnProperty.call(needB(a("b")).fields, str(a("f")))
    B("bk_has", "bricks", "bool", "brick {b|s|} has field {f|s|hp}?", b_fn_th_79)
    @function
    def b_fn_th_80(th, a):
        b = bkOf(a("b"))
        return bkOut(setField(this, b, a("f"), a("v"))) if b else str(a("b"))
    B("bk_set", "bricks", "rep", "brick {b|s|} with {f|s|hp} set to {v|s|5}", b_fn_th_80)
    @function
    def b_fn_th_81(th, a):
        b = bkOf(getV(this, th, a("var")))
        if b:
            setV(this, th, a("var"), bkOut(setField(this, b, a("f"), a("v"))))
    B("bk_set_var", "bricks", "stack", "set field {f|s|hp} of the brick in {var|v} to {v|s|5}", b_fn_th_81)
    @function
    def b_fn_th_82(th, a):
        b = bkOf(getV(this, th, a("var")))
        if b:
            setV(this, th, a("var"), bkOut(setField(this, b, a("f"), num(b.fields[str(a("f"))]) + num(a("n")))))
    B("bk_change_var", "bricks", "stack", "change field {f|s|hp} of the brick in {var|v} by {n|n|1}", b_fn_th_82)
    def b_fn_th_83(th, a):
        return A(Object.keys(needB(a("b")).fields))
    B("bk_fields", "bricks", "rep", "field names of brick {b|s|}", b_fn_th_83)
    def b_fn_th_84(th, a):
        return needB(a("b")).brick
    B("bk_type", "bricks", "rep", "type of brick {b|s|}", b_fn_th_84)
    @function
    def b_fn_th_85(th, a):
        b = bkOf(a("b"))
        return not not b and isA(this, b.brick, str(a("t")))
    B("bk_is", "bricks", "bool", "brick {b|s|} is a {t|s|Player}?", b_fn_th_85)
    @function
    def b_fn_th_86(th, a):
        b = bkOf(a("b"))
        if not b or not bt(this).has(b.brick):
            return False
        d = declOf(this, b.brick)
        def all_k(k):
            return k in b.fields and kindOk(d[k].kind, b.fields[k])
        def all_k_2(k):
            return k in d
        return Object.keys(d).every(all_k) and Object.keys(b.fields).every(all_k_2)
    B("bk_valid", "bricks", "bool", "brick {b|s|} fits its type?", b_fn_th_86)
    def b_fn_th_87(th, a):
        b = bkOf(a("b"))
        const k = bkOf(a("k"))
        if not b or not k:
            return str(a("b"))
        b.kids.push(k)
        return bkOut(b)
    B("bk_add_kid", "bricks", "rep", "brick {b|s|} with the child {k|s|} added", b_fn_th_87)
    @function
    def b_fn_th_88(th, a):
        b = bkOf(getV(this, th, a("var")))
        const k = bkOf(a("k"))
        if b and k:
            b.kids.push(k)
            setV(this, th, a("var"), bkOut(b))
    B("bk_add_kid_var", "bricks", "stack", "add the child {k|s|} to the brick in {var|v}", b_fn_th_88)
    def b_fn_th_89(th, a):
        return A(needB(a("b")).kids)
    B("bk_kids", "bricks", "rep", "children of brick {b|s|}", b_fn_th_89)
    def b_fn_th_90(th, a):
        const k = needB(a("b")).kids[Math.floor(num(a("i"))) - 1]
        return bkOut(bkOf(k) or needB("")) if k else ""
    B("bk_kid", "bricks", "rep", "child {i|n|1} of brick {b|s|}", b_fn_th_90)
    def b_fn_th_91(th, a):
        return needB(a("b")).kids.length
    B("bk_kid_count", "bricks", "rep", "number of children of brick {b|s|}", b_fn_th_91)
    @function
    def b_fn_th_92(th, a):
        t = str(a("t"))
        def keep_k(k):
            x = bkOf(k)
            return x and isA(this, x.brick, t)
        return A(needB(a("b")).kids.filter(keep_k))
    B("bk_kids_of", "bricks", "rep", "children of brick {b|s|} that are a {t|s|Item}", b_fn_th_92)
    @function
    def b_fn_th_93(th, a):
        t = str(a("t"))
        def keep_x(x):
            return isA(this, x.brick, t)
        def map_x_3(x):
            return JSON.parse(bkOut(x))
        return A(allIn(needB(a("b"))).filter(keep_x).map(map_x_3))
    B("bk_inside", "bricks", "rep", "every brick inside {b|s|} that is a {t|s|Item}", b_fn_th_93)
    def b_fn_th_94(th, a):
        return allIn(needB(a("b"))).length
    B("bk_count_inside", "bricks", "rep", "how many bricks are inside {b|s|} (all levels)", b_fn_th_94)
    def b_fn_th_95(th, a):
        b = bkOf(a("b"))
        return depthOf(b) if b else 0
    B("bk_depth", "bricks", "rep", "depth of brick {b|s|}", b_fn_th_95)
    def b_fn_th_96(th, a):
        b = bkOf(a("b"))
        if not b:
            return str(a("b"))
        b.kids.splice(Math.floor(num(a("i"))) - 1, 1)
        return bkOut(b)
    B("bk_remove_kid", "bricks", "rep", "brick {b|s|} without child number {i|n|1}", b_fn_th_96)
    def b_fn_th_97(th, a):
        b = bkOf(a("b"))
        return tagOf(b, 0) if b else ""
    B("bk_to_tag", "bricks", "rep", "show brick {b|s|} as a tag", b_fn_th_97)
    def b_fn_th_98(th, a):
        b = parseTag(str(a("t")))
        return bkOut(b) if b else ""
    B("bk_from_tag", "bricks", "rep", "brick from the tag {t|s|<Player hp=\"10\" />}", b_fn_th_98)
    def b_fn_th_99(th, a):
        x = bkOf(a("a"))
        y = bkOf(a("b"))
        return not not x and not not y and bkOut(x) == bkOut(y)
    B("bk_same", "bricks", "bool", "brick {a|s|} is the same as {b|s|}?", b_fn_th_99)
    @function
    def b_fn_th_100(th, a):
        b = bkOf(a("b"))
        c = bkOf(a("c"))
        if not b or not c:
            return str(a("b"))
        forin k in c.fields:
            setField(this, b, k, c.fields[k])
        return bkOut(b)
    B("bk_merge", "bricks", "rep", "brick {b|s|} with fields from {c|s|} copied in", b_fn_th_100)
    oldLoad = R.prototype.load
    @function
    def load_2():
        this._btypes = None
        return oldLoad.apply(this, arguments)
    R.prototype.load = load_2
    add("arrays", "Arrays", "Blocks for managing arrays.", "[ ]", "#e70000", "#cc0000", "brackets", "Data", ARR)
    add("objects", "Objects", "Blocks for managing objects.", "{ }", "#e79900", "#d08700", "braces", "Data", OBJ)
    add("heaps", "Heaps", "Blocks for managing heaps.", "+ +", "#e7e400", "#cfcc00", "pyramid", "Data", HEAP)
    add("bricks", "Bricks", "Structs as typed tags with children.", "< >", "#1ce700", "#17c400", "blocks", "Data", BR)
    add("tuples", "Tuples", "Blocks for managing tuples.", "( )", "#00eff3", "#00c4cc", "parentheses", "Data", TUP)
    add("vectors", "Vectors", "Blocks for working with vectors.", "x y", "#00a2e7", "#008ed0", "angle", "Math", VEC)
    BAND = {"arrays": "#9f0000", "objects": "#9f5f00", "heaps": "#9f9a00", "bricks": "#009f02", "tuples": "#00aebb", "vectors": "#005d9f"}
    def each_e(e):
        e.band = BAND[e.id]
    BL.EXTS.forEach(each_e)
    forin k in BL.OPS:
        if not BL.OPS[k].parts:
            BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec)
    for e in BL.EXTS:
        for op in BL.PALETTE[e.id]:
            if BL.OPS[op]:
                BL.OPS[op].ext = e.id
    BL.H = {"add": add, "J": J, "arr": arr, "obj": obj, "lit": lit, "out": out, "at": at, "same": same, "getV": getV, "setV": setV, "vp": vp, "vs": vs, "tp": tp, "tstr": tstr, "rn": rn}
fn_global_zm7l(window if typeof(window) != "undefined" else globalThis)
