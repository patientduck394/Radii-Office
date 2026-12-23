/* Boardly engine (Unlicense / CC0): the geometry of a whiteboard. No page code here.
   An object: { id, t, c (color), s (size), ...}   t = pen | hl (highlighter) | line | arrow | rect | ellipse | text | sticky
   pen and hl have pts [[x,y],...]; line and arrow have x1 y1 x2 y2; rect, ellipse, text and sticky have x y w h (text and sticky also text). */
(function (root) {
    'use strict';
    const uid = () => 'o' + Date.now().toString(36).slice(-4) + Math.random().toString(36).slice(2, 6);
    const dist = (px, py, ax, ay, bx, by) => { const dx = bx - ax, dy = by - ay, l2 = dx * dx + dy * dy; let t = l2 ? ((px - ax) * dx + (py - ay) * dy) / l2 : 0; t = Math.max(0, Math.min(1, t)); return Math.hypot(px - (ax + t * dx), py - (ay + t * dy)); };
    // Douglas-Peucker: keeps the shape of a line with far fewer points
    function simplify(pts, tol) {
        if (pts.length < 3) return pts.slice(); tol = tol || 0.8; const keep = new Array(pts.length).fill(false); keep[0] = keep[pts.length - 1] = true; const stack = [[0, pts.length - 1]];
        while (stack.length) { const [a, b] = stack.pop(); let mx = 0, mi = -1; for (let i = a + 1; i < b; i++) { const d = dist(pts[i][0], pts[i][1], pts[a][0], pts[a][1], pts[b][0], pts[b][1]); if (d > mx) { mx = d; mi = i; } } if (mx > tol && mi > 0) { keep[mi] = true; stack.push([a, mi], [mi, b]); } }
        return pts.filter((_, i) => keep[i]);
    }
    // a smooth path through the points: quadratic curves with the points as control and the midpoints as ends
    function smooth(pts) {
        if (!pts.length) return ''; if (pts.length === 1) return 'M' + pts[0][0] + ' ' + pts[0][1] + 'l0.01 0';
        if (pts.length === 2) return 'M' + pts[0][0] + ' ' + pts[0][1] + 'L' + pts[1][0] + ' ' + pts[1][1];
        let d = 'M' + pts[0][0] + ' ' + pts[0][1];
        for (let i = 1; i < pts.length - 1; i++) { const mx = (pts[i][0] + pts[i + 1][0]) / 2, my = (pts[i][1] + pts[i + 1][1]) / 2; d += 'Q' + pts[i][0] + ' ' + pts[i][1] + ' ' + mx + ' ' + my; }
        const l = pts[pts.length - 1]; return d + 'L' + l[0] + ' ' + l[1];
    }
    function bounds(o) {
        if (o.pts) { const xs = o.pts.map((p) => p[0]), ys = o.pts.map((p) => p[1]), h = (o.s || 4) / 2; return { x0: Math.min(...xs) - h, y0: Math.min(...ys) - h, x1: Math.max(...xs) + h, y1: Math.max(...ys) + h }; }
        if (o.t === 'line' || o.t === 'arrow') { const h = (o.s || 4) / 2; return { x0: Math.min(o.x1, o.x2) - h, y0: Math.min(o.y1, o.y2) - h, x1: Math.max(o.x1, o.x2) + h, y1: Math.max(o.y1, o.y2) + h }; }
        return { x0: o.x, y0: o.y, x1: o.x + o.w, y1: o.y + o.h };
    }
    // does a point (with some slack) touch the object? used for selecting and erasing
    function hit(o, px, py, slack) {
        slack = slack || 6;
        if (o.pts) { const r = (o.s || 4) / 2 + slack; for (let i = 0; i < o.pts.length - 1; i++) if (dist(px, py, o.pts[i][0], o.pts[i][1], o.pts[i + 1][0], o.pts[i + 1][1]) <= r) return true; return o.pts.length === 1 && Math.hypot(px - o.pts[0][0], py - o.pts[0][1]) <= r; }
        if (o.t === 'line' || o.t === 'arrow') return dist(px, py, o.x1, o.y1, o.x2, o.y2) <= (o.s || 4) / 2 + slack;
        if (o.t === 'ellipse') { const cx = o.x + o.w / 2, cy = o.y + o.h / 2, rx = o.w / 2 + slack, ry = o.h / 2 + slack; const v = ((px - cx) * (px - cx)) / (rx * rx) + ((py - cy) * (py - cy)) / (ry * ry); const inner = Math.max(0, o.w / 2 - slack), inY = Math.max(0, o.h / 2 - slack); const iv = inner && inY ? ((px - cx) * (px - cx)) / (inner * inner) + ((py - cy) * (py - cy)) / (inY * inY) : 2; return v <= 1 && (o.fill || iv >= 1); }
        const inside = px >= o.x - slack && px <= o.x + o.w + slack && py >= o.y - slack && py <= o.y + o.h + slack;
        if (o.t === 'rect' && !o.fill) return inside && !(px > o.x + slack && px < o.x + o.w - slack && py > o.y + slack && py < o.y + o.h - slack);
        return inside;
    }
    function move(o, dx, dy) { if (o.pts) o.pts = o.pts.map((p) => [p[0] + dx, p[1] + dy]); else if (o.t === 'line' || o.t === 'arrow') { o.x1 += dx; o.y1 += dy; o.x2 += dx; o.y2 += dy; } else { o.x += dx; o.y += dy; } return o; }
    const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    const wrapText = (text, maxChars) => { const out = []; String(text).split('\n').forEach((line) => { let cur = ''; line.split(/\s+/).forEach((w) => { if ((cur + ' ' + w).trim().length > maxChars && cur) { out.push(cur); cur = w; } else cur = (cur + ' ' + w).trim(); }); out.push(cur); }); return out; };
    // the markup for one object (used on screen and for export)
    function markup(o, ink) {
        const c = o.c || ink || '#222', s = o.s || 4, st = 'stroke="' + c + '" stroke-width="' + s + '" stroke-linecap="round" stroke-linejoin="round" fill="none"';
        if (o.t === 'pen') return '<path d="' + smooth(o.pts) + '" ' + st + '/>';
        if (o.t === 'hl') return '<path d="' + smooth(o.pts) + '" stroke="' + c + '" stroke-width="' + s * 4 + '" stroke-linecap="butt" stroke-linejoin="round" fill="none" opacity="0.35"/>';
        if (o.t === 'line' || o.t === 'arrow') { let m = '<line x1="' + o.x1 + '" y1="' + o.y1 + '" x2="' + o.x2 + '" y2="' + o.y2 + '" ' + st + '/>'; if (o.t === 'arrow') { const a = Math.atan2(o.y2 - o.y1, o.x2 - o.x1), L = 10 + s * 2; m += '<path d="M' + (o.x2 - L * Math.cos(a - 0.45)) + ' ' + (o.y2 - L * Math.sin(a - 0.45)) + 'L' + o.x2 + ' ' + o.y2 + 'L' + (o.x2 - L * Math.cos(a + 0.45)) + ' ' + (o.y2 - L * Math.sin(a + 0.45)) + '" ' + st + '/>'; } return m; }
        if (o.t === 'rect') return '<rect x="' + o.x + '" y="' + o.y + '" width="' + o.w + '" height="' + o.h + '" rx="4" ' + st + '/>';
        if (o.t === 'ellipse') return '<ellipse cx="' + (o.x + o.w / 2) + '" cy="' + (o.y + o.h / 2) + '" rx="' + o.w / 2 + '" ry="' + o.h / 2 + '" ' + st + '/>';
        if (o.t === 'sticky') { const lines = wrapText(o.text, Math.max(6, Math.floor(o.w / 9))); return '<rect x="' + o.x + '" y="' + o.y + '" width="' + o.w + '" height="' + o.h + '" fill="' + (o.c || '#ffe66d') + '" stroke="rgba(0,0,0,.25)" stroke-width="1"/>' + lines.map((l, i) => '<text x="' + (o.x + 10) + '" y="' + (o.y + 24 + i * 19) + '" font-size="15" fill="#222" font-family="system-ui,sans-serif">' + esc(l) + '</text>').join(''); }
        if (o.t === 'text') { const fs = Math.max(12, o.s * 4); return String(o.text).split('\n').map((l, i) => '<text x="' + o.x + '" y="' + (o.y + fs + i * fs * 1.25) + '" font-size="' + fs + '" fill="' + c + '" font-family="system-ui,sans-serif">' + esc(l) + '</text>').join(''); }
        return '';
    }
    function toSVG(objs, bg, ink) {
        if (!objs.length) return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"></svg>'; let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; objs.forEach((o) => { const b = bounds(o); x0 = Math.min(x0, b.x0); y0 = Math.min(y0, b.y0); x1 = Math.max(x1, b.x1); y1 = Math.max(y1, b.y1); }); const pad = 30;
        return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="' + (x0 - pad) + ' ' + (y0 - pad) + ' ' + (x1 - x0 + pad * 2) + ' ' + (y1 - y0 + pad * 2) + '">' + (bg ? '<rect x="' + (x0 - pad) + '" y="' + (y0 - pad) + '" width="' + (x1 - x0 + pad * 2) + '" height="' + (y1 - y0 + pad * 2) + '" fill="' + bg + '"/>' : '') + objs.map((o) => markup(o, ink || '#222')).join('') + '</svg>';
    }
    root.BoardlyEngine = { uid, dist, simplify, smooth, bounds, hit, move, markup, toSVG, wrapText };
})(typeof window !== 'undefined' ? window : globalThis);
