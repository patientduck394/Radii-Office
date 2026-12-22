# radix: js wrap
# Pally Blend isolation (Unlicense / CC0): a blend mode only mixes with its SIBLINGS, the things in the same group (the page itself counts as the group of everything that
# is not in a group). A group is drawn on its own clear layer first and then put on the page as one piece, so what is inside a group can never blend with what is outside.
# Used by the page on screen (every group gets an isolated wrapper) and by every picture of the page (PNG, PDF, thumbnails, bots).
js("'use strict'")
js(r"""var PL = window.PL = window.PL || {};""")
declare PL
def _cbv6ym_1(e):
    return not (not (((e and (not e.hidden)) and e.blend) and (e.blend != "normal")))
blended = _cbv6ym_1
# the elements as a tree: { e } for a loose element, { g, kids } for a group (inner groups are nested)
def _cbv6ym_2(p, els):
    def _cbv6ym_3(e):
        c = []
        if PL.gChain:
            c = PL.gChain(p, e).slice().reverse()
        elif e.g:
            c = [e.g]
        return c
    chain = _cbv6ym_3
    # outer group first
    def build(list, parent):
        out = []
        taken = {}
        def _cbv6ym_4(e, i):
            if taken[i]:
                return
            c = chain(e)
            at = (c.indexOf(parent) + 1) if parent else 0
            next = c[at]
            if not next:
                out.push({"e": e})
                return
            sub = []
            def _cbv6ym_5(x, j):
                if (not taken[j]) and (chain(x).indexOf(next) >= 0):
                    taken[j] = 1
                    sub.push(x)
            list.forEach(_cbv6ym_5)
            out.push({"g": next, "kids": build(sub, next)})
        list.forEach(_cbv6ym_4)
        return out
    return build(els, None)
PL.isoTree = _cbv6ym_2
def _cbv6ym_6(it):
    return blended(it.e) if it.e else it.kids.some(anyBlend)
anyBlend = _cbv6ym_6
# null when nothing needs a layer (no blended element sits inside a group), so ordinary pages are drawn the plain way
def _cbv6ym_7(p):
    def _cbv6ym_8(e):
        return e.g and blended(e)
    if ((not p) or (not p.els)) or (not p.els.some(_cbv6ym_8)):
        return None
    def _cbv6ym_9(e):
        return (not e.hidden) and (e.type != "adjust")
    tree = PL.isoTree(p, p.els.filter(_cbv6ym_9))
    def _cbv6ym_10(it):
        return it.g and anyBlend(it)
    return tree if tree.some(_cbv6ym_10) else None
PL.isoPlan = _cbv6ym_7
# an isolated group is drawn twice: once on a clear layer (that gives its shape, the "where is something" mask) and once on a layer that starts with the PAGE BACKGROUND,
# so a blend mode inside the group always mixes with the background color too. The background layer is kept only where the group has something, and goes on the page as one piece.
def _cbv6ym_11(ctx, items, imgs, scale, drawEl, pg):
    def _cbv6ym_12(it):
        if it.e:
            drawEl(ctx, it.e, imgs)
            return
        if not anyBlend(it):
            PL.isoDraw(ctx, it.kids, imgs, scale, drawEl, pg)
            return
        # nothing inside blends: no layer needed
        def _cbv6ym_13():
            c = document.createElement("canvas")
            c.width = W
            c.height = H
            x = c.getContext("2d")
            x.scale(scale, scale)
            return {"c": c, "x": x}
        W = ctx.canvas.width
        H = ctx.canvas.height
        mk = _cbv6ym_13
        shape = mk()
        PL.isoDraw(shape.x, it.kids, imgs, scale, drawEl, pg)
        look = mk()
        if pg and PL.paintBg:
            PL.paintBg(look.x, pg)
        PL.isoDraw(look.x, it.kids, imgs, scale, drawEl, pg)
        look.x.save()
        look.x.setTransform(1, 0, 0, 1, 0, 0)
        look.x.globalCompositeOperation = "destination-in"
        look.x.drawImage(shape.c, 0, 0)
        look.x.restore()
        ctx.save()
        ctx.setTransform(1, 0, 0, 1, 0, 0)
        ctx.drawImage(look.c, 0, 0)
        ctx.restore()
    items.forEach(_cbv6ym_12)
PL.isoDraw = _cbv6ym_11
# on screen: a group that holds a blended element gets an isolating wrapper that has the page background at the bottom and is cut to the group's shape (a mask picture)
def _cbv6ym_14(p, box, nodes):
    tree = PL.isoPlan(p)
    if not tree:
        return
    bg = p.bg or {"t": "solid", "c": "#fff"}
    bgCss = PL.cssGrad(bg, p.w, p.h) if ((bg.t == "grad") and PL.cssGrad) else (bg.c or "#fff")
    js(r"""(function place(items, parent) {
      items.forEach(function (it) {
        if (it.e) { if (nodes[it.e.id]) parent.appendChild(nodes[it.e.id]); return; }
        if (!anyBlend(it)) { place(it.kids, parent); return; }
        var w = document.createElement('div'), mask = ''; w.className = 'isog';
        try {
          var cv = document.createElement('canvas'); cv.width = Math.max(1, Math.round(p.w)); cv.height = Math.max(1, Math.round(p.h)); var cx = cv.getContext('2d'), imgs = {};
          (function pics(list) { list.forEach(function (x) { if (x.e) { var ci = PL.imgCache && x.e.type === 'image' && PL.imgCache[x.e.img]; if (ci && ci.im && ci.im.complete) imgs[x.e.id] = ci.im; } else pics(x.kids); }); })(it.kids);
          PL.isoDraw(cx, it.kids, imgs, 1, PL.drawEl, p); mask = 'url(' + cv.toDataURL('image/png') + ')';
        } catch (e) { mask = ''; }
        w.style.cssText = 'position:absolute;left:0;top:0;width:' + p.w + 'px;height:' + p.h + 'px;isolation:isolate;pointer-events:none' + (mask ? ';-webkit-mask-image:' + mask + ';mask-image:' + mask + ';-webkit-mask-size:100% 100%;mask-size:100% 100%' : '');
        var back = document.createElement('div'); back.style.cssText = 'position:absolute;left:0;top:0;width:100%;height:100%;pointer-events:none;background:' + bgCss; w.appendChild(back);
        parent.appendChild(w); place(it.kids, w);
      });
    })(tree, box);""")
PL.isoDom = _cbv6ym_14
