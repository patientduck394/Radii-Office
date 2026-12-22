# radix: js
# engines/inkpath.js — the build-time vector geometry! Plain JavaScript, Node runs it as-is!
# Cubic Bezier eval, length, bbox, flatten, and SVG path builder!
export def node(x, y, cx1, cy1, cx2, cy2):
    return {"x": x, "y": y, "cx1": cx1 ?? x, "cy1": cy1 ?? y, "cx2": cx2 ?? x, "cy2": cy2 ?? y}
export def cubicPoint(p0, p1, t):
    u = 1.0 - t
    return [((((u ** 3) * p0.x) + (((3 * (u ** 2)) * t) * p0.cx2)) + (((3 * u) * (t ** 2)) * p1.cx1)) + ((t ** 3) * p1.x), ((((u ** 3) * p0.y) + (((3 * (u ** 2)) * t) * p0.cy2)) + (((3 * u) * (t ** 2)) * p1.cy1)) + ((t ** 3) * p1.y)]
export def cubicLength(p0, p1, n=32):
    total = 0.0
    px, py = [p0.x, p0.y]
    cfor let i = 1; i <= n; i += 1:
        const [x, y] = cubicPoint(p0, p1, i / n)
        total += Math.hypot(x - px, y - py)
        px, py = [x, y]
    return total
export def pathLength(nodes):
    if nodes.length < 2:
        return 0.0
    total = 0.0
    cfor let i = 1; i < nodes.length; i += 1:
        total += cubicLength(nodes[i - 1], nodes[i])
    return total
export def pathBbox(nodes):
    if nodes.length == 0:
        return {"x": 0.0, "y": 0.0, "w": 10.0, "h": 10.0}
    xs = nodes.flatMap(lambda nd: [nd.x, nd.cx1, nd.cx2])
    ys = nodes.flatMap(lambda nd: [nd.y, nd.cy1, nd.cy2])
    x0 = Math.min(*xs)
    x1 = Math.max(*xs)
    y0 = Math.min(*ys)
    y1 = Math.max(*ys)
    return {"x": x0, "y": y0, "w": Math.max(x1 - x0, 1.0), "h": Math.max(y1 - y0, 1.0)}
export def flattenPath(nodes, segments=16):
    if nodes.length == 0:
        return []
    pts = [{"x": nodes[0].x, "y": nodes[0].y}]
    cfor let i = 1; i < nodes.length; i += 1:
        cfor let j = 1; j <= segments; j += 1:
            const [x, y] = cubicPoint(nodes[i - 1], nodes[i], j / segments)
            pts.push({"x": x, "y": y})
    return pts
def numstr(n):
    # Whole floats print with a decimal point, matching the committed artifacts!
    return f"{n}.0" if Number.isInteger(n) else String(n)
# Matches the app's buildPathData format: "M x y C cx2 cy2, cx1 cy1, x y"!
export def buildPathData(nodes):
    if nodes.length == 0:
        return ""
    d = f"M {numstr(nodes[0].x)} {numstr(nodes[0].y)}"
    cfor let i = 1; i < nodes.length; i += 1:
        const prev = nodes[i - 1]
        const cur = nodes[i]
        d += (f" C {numstr(prev.cx2)} {numstr(prev.cy2)}," + f" {numstr(cur.cx1)} {numstr(cur.cy1)},") + f" {numstr(cur.x)} {numstr(cur.y)}"
    return d
