# radix: js
# Inkpath path geometry: flatten curves, simplify, offset, outline a stroke, join, reverse, smooth.
# Pure functions on plain points {x, y} and Inkpath nodes {x, y, cx1, cy1, cx2, cy2}; no page needed (it also loads in Node for tests).
# A node's cx1/cy1 is the handle BEFORE it and cx2/cy2 the handle AFTER it, the same as the rest of Inkpath.
def _cbraqr_1(root):
    js("'use strict'")
    EPS = 1e-9
    hyp = Math.hypot
    corner = lambda x, y: {"x": x, "y": y, "cx1": x, "cy1": y, "cx2": x, "cy2": y}
    isCorner = lambda n: (hyp(n.cx1 - n.x, n.cy1 - n.y) < 0.01) and (hyp(n.cx2 - n.x, n.cy2 - n.y) < 0.01)
    # ---------- curves to points ----------
    def cubicPoint(p0, p1, p2, p3, t):
        u = 1 - t
        a = (u * u) * u
        b = ((3 * u) * u) * t
        c = ((3 * u) * t) * t
        d = (t * t) * t
        return {"x": (((a * p0.x) + (b * p1.x)) + (c * p2.x)) + (d * p3.x), "y": (((a * p0.y) + (b * p1.y)) + (c * p2.y)) + (d * p3.y)}
    # a path's nodes as a polyline: curves are sampled more where they are longer (tolerance in pixels)
    def flattenNodes(nodes, closed, tol):
        tol = tol or 0.35
        out = []
        if (not nodes) or (not nodes.length):
            return out
        segs = nodes.length if closed else (nodes.length - 1)
        out.push({"x": nodes[0].x, "y": nodes[0].y})
        cfor let i = 0; i < segs; i += 1:
            const a = nodes[i]
            const b = nodes[(i + 1) % nodes.length]
            const p0 = {"x": a.x, "y": a.y}
            const p1 = {"x": a.cx2, "y": a.cy2}
            const p2 = {"x": b.cx1, "y": b.cy1}
            const p3 = {"x": b.x, "y": b.y}
            const straight = (hyp(p1.x - p0.x, p1.y - p0.y) < 0.01) and (hyp(p2.x - p3.x, p2.y - p3.y) < 0.01)
            if straight:
                if not (closed and (i == (segs - 1))):
                    out.push({"x": p3.x, "y": p3.y})
                continue
            const len = (hyp(p1.x - p0.x, p1.y - p0.y) + hyp(p2.x - p1.x, p2.y - p1.y)) + hyp(p3.x - p2.x, p3.y - p2.y)
            const n = Math.max(4, Math.min(64, Math.ceil(Math.sqrt(len / tol) * 1.4)))
            cfor let k = 1; k <= n; k += 1:
                if (closed and (i == (segs - 1))) and (k == n):
                    break
                out.push(cubicPoint(p0, p1, p2, p3, k / n))
        return out
    # ---------- measuring ----------
    def polyArea(pts):
        a = 0
        cfor let i = 0; i < pts.length; i += 1:
            const p = pts[i]
            const q = pts[(i + 1) % pts.length]
            a += (p.x * q.y) - (q.x * p.y)
        return a / 2
    def polyLength(pts, closed):
        l = 0
        cfor let i = 1; i < pts.length; i += 1:
            l += hyp(pts[i].x - pts[i - 1].x, pts[i].y - pts[i - 1].y)
        if closed and (pts.length > 1):
            l += hyp(pts[0].x - pts[pts.length - 1].x, pts[0].y - pts[pts.length - 1].y)
        return l
    def bounds(pts):
        x1 = Infinity
        y1 = Infinity
        x2 = -Infinity
        y2 = -Infinity
        for p in pts:
            x1 = Math.min(x1, p.x)
            y1 = Math.min(y1, p.y)
            x2 = Math.max(x2, p.x)
            y2 = Math.max(y2, p.y)
        return {"x": x1, "y": y1, "w": x2 - x1, "h": y2 - y1}
    def distToSegment(p, a, b):
        dx = b.x - a.x
        dy = b.y - a.y
        l2 = (dx * dx) + (dy * dy)
        if l2 < EPS:
            return hyp(p.x - a.x, p.y - a.y)
        t = (((p.x - a.x) * dx) + ((p.y - a.y) * dy)) / l2
        t = Math.max(0, Math.min(1, t))
        return hyp(p.x - (a.x + (t * dx)), p.y - (a.y + (t * dy)))
    # the largest distance from any point of a to the polyline b (to check that a simplified line stays close)
    def maxDeviation(a, b, closed):
        worst = 0
        for p in a:
            let best = Infinity
            const n = b.length if closed else (b.length - 1)
            cfor let i = 0; i < n; i += 1:
                best = Math.min(best, distToSegment(p, b[i], b[(i + 1) % b.length]))
            worst = Math.max(worst, best)
        return worst
    # ---------- simplify (Ramer-Douglas-Peucker) ----------
    def rdp(pts, eps, closed):
        if pts.length < 3:
            return pts.slice()
        if closed:
            # split the loop at its two most distant points so both halves are simplified as open lines
            let a = 0
            let b = 0
            let best = -1
            cfor let i = 0; i < pts.length; i += 1:
                const d = hyp(pts[i].x - pts[0].x, pts[i].y - pts[0].y)
                if d > best:
                    best = d
                    b = i
            if b == 0:
                return pts.slice()
            const left = rdp(pts.slice(a, b + 1), eps, False)
            const right = rdp(pts.slice(b).concat([pts[0]]), eps, False)
            return left.slice(0, -1).concat(right.slice(0, -1))
        idx = 0
        dmax = 0
        cfor let i = 1; i < (pts.length - 1); i += 1:
            const d = distToSegment(pts[i], pts[0], pts[pts.length - 1])
            if d > dmax:
                dmax = d
                idx = i
        if dmax <= eps:
            return [pts[0], pts[pts.length - 1]]
        return rdp(pts.slice(0, idx + 1), eps, False).slice(0, -1).concat(rdp(pts.slice(idx), eps, False))
    # points to smooth nodes: handles follow the neighbours (Catmull-Rom), but a sharp turn stays a corner
    def pointsToNodes(pts, closed, opts):
        opts = opts or {}
        cornerAngle = ((55 if (opts.cornerAngle == undefined) else opts.cornerAngle) * Math.PI) / 180
        tension = (1 / 6) if (opts.tension == undefined) else opts.tension
        n = pts.length
        nodes = []
        if n == 0:
            return nodes
        cfor let i = 0; i < n; i += 1:
            const p = pts[i]
            const prev = pts[((i - 1) + n) % n] if closed else pts[Math.max(0, i - 1)]
            const next = pts[(i + 1) % n] if closed else pts[Math.min(n - 1, i + 1)]
            const ends = (not closed) and ((i == 0) or (i == (n - 1)))
            let isSharp = ends
            if not ends:
                const ax = prev.x - p.x
                const ay = prev.y - p.y
                const bx = next.x - p.x
                const by = next.y - p.y
                const la = hyp(ax, ay)
                const lb = hyp(bx, by)
                if (la > EPS) and (lb > EPS):
                    const turn = Math.PI - Math.acos(Math.max(-1, Math.min(1, ((ax * bx) + (ay * by)) / (la * lb))))
                    isSharp = turn > cornerAngle
            if isSharp:
                nodes.push(corner(p.x, p.y))
                continue
            const tx = (next.x - prev.x) * tension
            const ty = (next.y - prev.y) * tension
            # handles are never longer than a third of the neighbouring gaps, so a curve cannot overshoot
            const lp = hyp(prev.x - p.x, prev.y - p.y) / 3
            const ln = hyp(next.x - p.x, next.y - p.y) / 3
            const tl = hyp(tx, ty) or 1
            const f1 = Math.min(1, lp / tl)
            const f2 = Math.min(1, ln / tl)
            nodes.push({"x": p.x, "y": p.y, "cx1": p.x - (tx * f1), "cy1": p.y - (ty * f1), "cx2": p.x + (tx * f2), "cy2": p.y + (ty * f2)})
        return nodes
    # simplify a path: fewer nodes, same shape within `tol` pixels. Returns { nodes, before, after }.
    def simplifyNodes(nodes, closed, tol):
        tol = 1.5 if (tol == undefined) else tol
        flat = flattenNodes(nodes, closed, 0.25)
        simple = rdp(flat, tol, closed)
        out = pointsToNodes(simple, closed, {"cornerAngle": 50})
        return {"nodes": out, "before": nodes.length, "after": out.length}
    # ---------- offsetting ----------
    def segmentIntersection(a, b, c, d):
        r = {"x": b.x - a.x, "y": b.y - a.y}
        s = {"x": d.x - c.x, "y": d.y - c.y}
        den = (r.x * s.y) - (r.y * s.x)
        if Math.abs(den) < EPS:
            return None
        t = (((c.x - a.x) * s.y) - ((c.y - a.y) * s.x)) / den
        u = (((c.x - a.x) * r.y) - ((c.y - a.y) * r.x)) / den
        if (((t > 1e-6) and (t < (1 - 1e-6))) and (u > 1e-6)) and (u < (1 - 1e-6)):
            return {"x": a.x + (t * r.x), "y": a.y + (t * r.y), "t": t, "u": u}
        return None
    # cut out the little loops an offset makes inside sharp inner corners
    def removeLoops(pts, closed):
        if pts.length > 700:
            return pts
        out = pts.slice()
        changed = True
        guard = 0
        js(r"""while (changed && guard++ < 6) {
            changed = false;
            const n = out.length, segCount = closed ? n : n - 1;
            outer:
            for (let i = 0; i < segCount; i++) {
                for (let j = i + 2; j < segCount; j++) {
                    if (closed && i === 0 && j === segCount - 1) continue;
                    const x = segmentIntersection(out[i], out[(i + 1) % n], out[j], out[(j + 1) % n]);
                    if (!x) continue;
                    // keep the larger side of the loop
                    const inner = out.slice(i + 1, j + 1), outerPart = out.slice(j + 1).concat(out.slice(0, i + 1));
                    const ia = Math.abs(polyArea(inner.concat([{ x: x.x, y: x.y }]))), oa = Math.abs(polyArea(outerPart.concat([{ x: x.x, y: x.y }])));
                    out = (ia < oa || !closed) ? out.slice(0, i + 1).concat([{ x: x.x, y: x.y }]).concat(out.slice(j + 1)) : [{ x: x.x, y: x.y }].concat(inner);
                    changed = true; break outer;
                }
            }
        }""")
        return out
    # move a polyline sideways by d (positive = to the left of the direction it runs). join: 'miter' | 'round' | 'bevel'
    def offsetLine(pts, d, closed, join, miterLimit):
        join = join or "miter"
        miterLimit = miterLimit or 4
        n = pts.length
        out = []
        if n < 2:
            return pts.slice()
        @arrow
        def _cbraqr_2(i):
            const a = pts[i]
            b = pts[(i + 1) % n]
            l = hyp(b.x - a.x, b.y - a.y) or 1
            return {"x": (b.x - a.x) / l, "y": (b.y - a.y) / l}
        dir = _cbraqr_2
        nrm = lambda v: {"x": v.y * d, "y": (-v.x) * d}
        # left normal times d (screen y points down)
        segs = n if closed else (n - 1)
        cfor let i = 0; i < n; i += 1:
            const p = pts[i]
            if (not closed) and (i == 0):
                const v = nrm(dir(0))
                out.push({"x": p.x + v.x, "y": p.y + v.y})
                continue
            if (not closed) and (i == (n - 1)):
                const v = nrm(dir(n - 2))
                out.push({"x": p.x + v.x, "y": p.y + v.y})
                continue
            const d0 = dir((((i - 1) + n) % n) if closed else (i - 1))
            const d1 = dir(i)
            const n0 = nrm(d0)
            const n1 = nrm(d1)
            const cross = (d0.x * d1.y) - (d0.y * d1.x)
            const dotp = (d0.x * d1.x) + (d0.y * d1.y)
            const outside = (cross * d) > 0
            # the offset side is the outer side of the turn
            if (Math.abs(cross) < 1e-6) and (dotp > 0):
                out.push({"x": p.x + n1.x, "y": p.y + n1.y})
                continue
            const mx = n0.x + n1.x
            const my = n0.y + n1.y
            const ml = hyp(mx, my)
            if not outside:
                # inner corner: the two offset lines cross; use their meeting point (the loop removal cleans the rest)
                out.push({"x": p.x + n0.x, "y": p.y + n0.y})
                out.push({"x": p.x + n1.x, "y": p.y + n1.y})
                continue
            const cosHalf = ml / (2 * Math.abs(d))
            # cos of half the turn angle
            const miterRatio = 1 / Math.max(cosHalf, 1e-6)
            if ((join == "miter") and (miterRatio <= miterLimit)) and (ml > 1e-6):
                const s = ((2 * d) * d) / (ml * ml)
                out.push({"x": p.x + (mx * s), "y": p.y + (my * s)})
            elif join == "round":
                const a0 = Math.atan2(n0.y, n0.x)
                let a1 = Math.atan2(n1.y, n1.x)
                let diff = a1 - a0
                while diff > Math.PI:
                    diff -= 2 * Math.PI
                while diff < (-Math.PI):
                    diff += 2 * Math.PI
                const steps = Math.max(2, Math.ceil(Math.abs(diff) / (Math.PI / 12)))
                cfor let k = 0; k <= steps; k += 1:
                    const a = a0 + (diff * (k / steps))
                    out.push({"x": p.x + (Math.cos(a) * Math.abs(d)), "y": p.y + (Math.sin(a) * Math.abs(d))})
            else:
                out.push({"x": p.x + n0.x, "y": p.y + n0.y})
                out.push({"x": p.x + n1.x, "y": p.y + n1.y})
        return removeLoops(out, closed)
    # a closed shape made bigger (d > 0) or smaller (d < 0). Works on a polyline; the result is a polyline.
    def offsetPolygon(pts, d, join, miterLimit):
        if pts.length < 3:
            return pts.slice()
        clockwise = polyArea(pts) > 0
        # y points down, so a positive area runs clockwise on screen
        side = d if clockwise else (-d)
        # grow outward whichever way the shape runs (the left of a clockwise shape is outside)
        return offsetLine(pts, side, True, join, miterLimit)
    # ---------- outline a stroke ----------
    # gives { contours: [polygon, ...] } where the first contour is the outside and any others are holes (closed paths make a ring)
    def strokeOutline(pts, width, closed, cap, join, miterLimit):
        cap = cap or "butt"
        join = join or "miter"
        hw = width / 2
        if pts.length < 2:
            return {"contours": []}
        if closed:
            const a = offsetLine(pts, hw, True, join, miterLimit)
            const b = offsetLine(pts, -hw, True, join, miterLimit)
            # the bigger loop is the outside
            const A = Math.abs(polyArea(a))
            const B = Math.abs(polyArea(b))
            return {"contours": [a, b] if (A >= B) else [b, a], "ring": True}
        left = offsetLine(pts, hw, False, join, miterLimit)
        right = offsetLine(pts, -hw, False, join, miterLimit).reverse()
        # which way is "forward" at the ends decides which way the caps bulge
        d1 = {"x": pts[pts.length - 1].x - pts[pts.length - 2].x, "y": pts[pts.length - 1].y - pts[pts.length - 2].y}
        d0 = {"x": pts[1].x - pts[0].x, "y": pts[1].y - pts[0].y}
        lastL = left[left.length - 1]
        lastR = right[0]
        firstR = right[right.length - 1]
        firstL = left[0]
        poly1 = left.concat(capPoints(lastL, lastR, d1, cap, hw)).concat(right).concat(capPoints(firstR, firstL, {"x": -d0.x, "y": -d0.y}, cap, hw))
        return {"contours": [removeLoops(poly1, True)], "ring": False}
    # the points of a cap that joins `from` to `to` bulging along direction dir
    def capPoints(from_, to, dir, cap, hw):
        l = hyp(dir.x, dir.y) or 1
        ux = dir.x / l
        uy = dir.y / l
        if cap == "square":
            return [{"x": from_.x + (ux * hw), "y": from_.y + (uy * hw)}, {"x": to.x + (ux * hw), "y": to.y + (uy * hw)}]
        if cap == "round":
            const mid = {"x": (from_.x + to.x) / 2, "y": (from_.y + to.y) / 2}
            const a0 = Math.atan2(from_.y - mid.y, from_.x - mid.x)
            const out = []
            const bulge = Math.atan2(uy, ux)
            # rotate from a0 to a0 + 180 degrees in the direction that passes through the bulge direction
            let diff = Math.PI
            const test = Math.atan2(Math.sin(a0 + (diff / 2)), Math.cos(a0 + (diff / 2)))
            let dd = test - bulge
            while dd > Math.PI:
                dd -= 2 * Math.PI
            while dd < (-Math.PI):
                dd += 2 * Math.PI
            if Math.abs(dd) > (Math.PI / 2):
                diff = -Math.PI
            cfor let k = 1; k < 12; k += 1:
                const a = a0 + (diff * (k / 12))
                out.push({"x": mid.x + (Math.cos(a) * hw), "y": mid.y + (Math.sin(a) * hw)})
            return out
        return []
    # ---------- small path operations ----------
    def reverseNodes(nodes):
        return nodes.slice().reverse().map(lambda n: {"x": n.x, "y": n.y, "cx1": n.cx2, "cy1": n.cy2, "cx2": n.cx1, "cy2": n.cy1})
    # join two open paths where their ends are closest; returns the new node list
    def joinNodes(a, b):
        ends = lambda n: [n[0], n[n.length - 1]]
        ea = ends(a)
        eb = ends(b)
        best = Infinity
        ia = 0
        ib = 0
        cfor let i = 0; i < 2; i += 1:
            cfor let j = 0; j < 2; j += 1:
                const d = hyp(ea[i].x - eb[j].x, ea[i].y - eb[j].y)
                if d < best:
                    best = d
                    ia = i
                    ib = j
        A = a.map(clone) if (ia == 1) else reverseNodes(a)
        B = b.map(clone) if (ib == 0) else reverseNodes(b)
        last = A[A.length - 1]
        first = B[0]
        if best < 0.5:
            last.cx2 = first.cx2
            last.cy2 = first.cy2
            return A.concat(B.slice(1))
        return A.concat(B)
    def clone(n):
        return {"x": n.x, "y": n.y, "cx1": n.cx1, "cy1": n.cy1, "cx2": n.cx2, "cy2": n.cy2}
    # add a node in the middle of every segment (de Casteljau, so the shape does not change)
    def subdivideNodes(nodes, closed):
        out = []
        segs = nodes.length if closed else (nodes.length - 1)
        cfor let i = 0; i < nodes.length; i += 1:
            const a = clone(nodes[i])
            if i >= segs:
                out.push(a)
                continue
            const b = nodes[(i + 1) % nodes.length]
            const p0 = {"x": a.x, "y": a.y}
            const p1 = {"x": a.cx2, "y": a.cy2}
            const p2 = {"x": b.cx1, "y": b.cy1}
            const p3 = {"x": b.x, "y": b.y}
            const m = lambda p, q: {"x": (p.x + q.x) / 2, "y": (p.y + q.y) / 2}
            const p01 = m(p0, p1)
            const p12 = m(p1, p2)
            const p23 = m(p2, p3)
            const p012 = m(p01, p12)
            const p123 = m(p12, p23)
            const mid = m(p012, p123)
            a.cx2 = p01.x
            a.cy2 = p01.y
            out.push(a)
            out.push({"x": mid.x, "y": mid.y, "cx1": p012.x, "cy1": p012.y, "cx2": p123.x, "cy2": p123.y})
            # the next node's incoming handle shrinks to the second half
            nodes[(i + 1) % nodes.length] = Object.assign({}, b, {"cx1": p23.x, "cy1": p23.y})
        return out
    # turn every node smooth (handles from the neighbours) or sharp (no handles)
    def smoothNodes(nodes, closed):
        return pointsToNodes(nodes.map(lambda n: {"x": n.x, "y": n.y}), closed, {"cornerAngle": 181})
    def sharpNodes(nodes):
        return nodes.map(lambda n: corner(n.x, n.y))
    # the closest point on a path to (x, y): { point, segment, t, distance }, for adding a node by clicking the line
    def nearestOnNodes(nodes, closed, x, y):
        best = None
        segs = nodes.length if closed else (nodes.length - 1)
        cfor let i = 0; i < segs; i += 1:
            const a = nodes[i]
            const b = nodes[(i + 1) % nodes.length]
            const p0 = {"x": a.x, "y": a.y}
            const p1 = {"x": a.cx2, "y": a.cy2}
            const p2 = {"x": b.cx1, "y": b.cy1}
            const p3 = {"x": b.x, "y": b.y}
            cfor let k = 0; k <= 40; k += 1:
                const t = k / 40
                const p = cubicPoint(p0, p1, p2, p3, t)
                const d = hyp(p.x - x, p.y - y)
                if (not best) or (d < best.distance):
                    best = {"point": p, "segment": i, "t": t, "distance": d}
        return best
    def insertNodeAt(nodes, closed, segment, t):
        a = nodes[segment]
        bi = (segment + 1) % nodes.length
        b = nodes[bi]
        p0 = {"x": a.x, "y": a.y}
        p1 = {"x": a.cx2, "y": a.cy2}
        p2 = {"x": b.cx1, "y": b.cy1}
        p3 = {"x": b.x, "y": b.y}
        lerp = lambda p, q: {"x": p.x + ((q.x - p.x) * t), "y": p.y + ((q.y - p.y) * t)}
        p01 = lerp(p0, p1)
        p12 = lerp(p1, p2)
        p23 = lerp(p2, p3)
        p012 = lerp(p01, p12)
        p123 = lerp(p12, p23)
        m = lerp(p012, p123)
        out = nodes.map(clone)
        out[segment].cx2 = p01.x
        out[segment].cy2 = p01.y
        out[bi].cx1 = p23.x
        out[bi].cy1 = p23.y
        out.splice(segment + 1, 0, {"x": m.x, "y": m.y, "cx1": p012.x, "cy1": p012.y, "cx2": p123.x, "cy2": p123.y})
        return out
    # sharp-cornered nodes straight from a polyline
    def polylineToNodes(pts):
        return pts.map(lambda p: corner(p.x, p.y))
    api = {"corner": corner, "isCorner": isCorner, "flattenNodes": flattenNodes, "cubicPoint": cubicPoint, "polyArea": polyArea, "polyLength": polyLength, "bounds": bounds, "distToSegment": distToSegment, "maxDeviation": maxDeviation, "rdp": rdp, "pointsToNodes": pointsToNodes, "simplifyNodes": simplifyNodes, "offsetLine": offsetLine, "offsetPolygon": offsetPolygon, "strokeOutline": strokeOutline, "removeLoops": removeLoops, "reverseNodes": reverseNodes, "joinNodes": joinNodes, "subdivideNodes": subdivideNodes, "smoothNodes": smoothNodes, "sharpNodes": sharpNodes, "nearestOnNodes": nearestOnNodes, "insertNodeAt": insertNodeAt, "polylineToNodes": polylineToNodes, "segmentIntersection": segmentIntersection}
    if ((typeof(module)) != "undefined") and module.exports:
        module.exports = api
    root.InkGeom = api
_cbraqr_1(window if ((typeof(window)) != "undefined") else globalThis)
