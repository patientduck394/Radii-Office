/* Lattice engine (Unlicense / CC0): the maths of diagrams. No page code here.
   A diagram is { nodes: [{id, kind, x, y, w, h, text, color}], edges: [{id, from, to, text, route, arrow}] }.
   kinds: box, round, diamond, ellipse, para (parallelogram), cylinder, note, text. */
(function (root) {
    'use strict';
    const uid = (p) => (p || 'n') + Date.now().toString(36).slice(-4) + Math.random().toString(36).slice(2, 5);
    const SIZE = { box: [140, 60], round: [140, 60], diamond: [150, 90], ellipse: [140, 70], para: [150, 60], cylinder: [120, 80], note: [150, 90], text: [120, 34] };
    const node = (o) => { const k = SIZE[o.kind] ? o.kind : 'box', s = SIZE[k]; return { id: o.id || uid('n'), kind: k, x: o.x || 0, y: o.y || 0, w: o.w || s[0], h: o.h || s[1], text: o.text == null ? '' : String(o.text), color: o.color || '' }; };
    const edge = (o) => ({ id: o.id || uid('e'), from: o.from, to: o.to, text: o.text || '', route: o.route || 'ortho', arrow: o.arrow !== false });
    const center = (n) => ({ x: n.x + n.w / 2, y: n.y + n.h / 2 });
    // where the line from the middle of a shape toward (tx, ty) leaves the shape's outline
    function edgePoint(n, tx, ty) {
        const c = center(n), dx = tx - c.x, dy = ty - c.y; if (!dx && !dy) return { x: c.x, y: c.y };
        const hw = n.w / 2, hh = n.h / 2;
        if (n.kind === 'ellipse' || n.kind === 'cylinder') { const k = 1 / Math.sqrt((dx * dx) / (hw * hw) + (dy * dy) / (hh * hh)); return { x: c.x + dx * k, y: c.y + dy * k }; }
        if (n.kind === 'diamond') { const k = 1 / (Math.abs(dx) / hw + Math.abs(dy) / hh); return { x: c.x + dx * k, y: c.y + dy * k }; }
        const k = Math.min(hw / Math.abs(dx || 1e-9), hh / Math.abs(dy || 1e-9)); return { x: c.x + dx * k, y: c.y + dy * k };
    }
    // the four side midpoints, used for tidy right-angle lines
    const sides = (n) => ({ t: { x: n.x + n.w / 2, y: n.y }, b: { x: n.x + n.w / 2, y: n.y + n.h }, l: { x: n.x, y: n.y + n.h / 2 }, r: { x: n.x + n.w, y: n.y + n.h / 2 } });
    function route(a, b, kind) {
        const ca = center(a), cb = center(b);
        if (kind === 'straight') { const p = edgePoint(a, cb.x, cb.y), q = edgePoint(b, ca.x, ca.y); return { pts: [p, q], d: 'M' + p.x + ' ' + p.y + 'L' + q.x + ' ' + q.y, label: { x: (p.x + q.x) / 2, y: (p.y + q.y) / 2 } }; }
        const A = sides(a), B = sides(b), dx = cb.x - ca.x, dy = cb.y - ca.y;
        const horizontal = Math.abs(dx) * (a.h + b.h) >= Math.abs(dy) * (a.w + b.w) * 0.6 && Math.abs(dx) > (a.w + b.w) / 2 - 10;
        let p, q, pts;
        if (horizontal) { p = dx > 0 ? A.r : A.l; q = dx > 0 ? B.l : B.r; const mx = (p.x + q.x) / 2; pts = [p, { x: mx, y: p.y }, { x: mx, y: q.y }, q]; }
        else { p = dy > 0 ? A.b : A.t; q = dy > 0 ? B.t : B.b; const my = (p.y + q.y) / 2; pts = [p, { x: p.x, y: my }, { x: q.x, y: my }, q]; }
        if (kind === 'curve') { const h = horizontal; const c1 = h ? { x: (p.x + q.x) / 2, y: p.y } : { x: p.x, y: (p.y + q.y) / 2 }, c2 = h ? { x: (p.x + q.x) / 2, y: q.y } : { x: q.x, y: (p.y + q.y) / 2 }; return { pts: [p, q], d: 'M' + p.x + ' ' + p.y + 'C' + c1.x + ' ' + c1.y + ',' + c2.x + ' ' + c2.y + ',' + q.x + ' ' + q.y, label: { x: (p.x + q.x) / 2, y: (p.y + q.y) / 2 } }; }
        // drop pointless middle points when the shapes line up
        const clean = pts.filter((pt, i) => i === 0 || i === pts.length - 1 || !(Math.abs(pts[i - 1].x - pt.x) < 0.5 && Math.abs(pts[i - 1].y - pt.y) < 0.5));
        const mid = clean[Math.floor((clean.length - 1) / 2)], nxt = clean[Math.floor((clean.length - 1) / 2) + 1] || mid;
        return { pts: clean, d: clean.map((pt, i) => (i ? 'L' : 'M') + pt.x + ' ' + pt.y).join(''), label: { x: (mid.x + nxt.x) / 2, y: (mid.y + nxt.y) / 2 } };
    }
    // arrow head at the end of a polyline: three points
    function arrowHead(pts, size) { size = size || 10; const e = pts[pts.length - 1], s = pts[pts.length - 2] || e; const a = Math.atan2(e.y - s.y, e.x - s.x); return [e, { x: e.x - size * Math.cos(a - 0.45), y: e.y - size * Math.sin(a - 0.45) }, { x: e.x - size * Math.cos(a + 0.45), y: e.y - size * Math.sin(a + 0.45) }]; }
    // layered layout: each node sits one column (or row) after its furthest parent; cycles are cut at the first back edge
    function layout(d, dir) {
        dir = dir || 'down'; const ids = d.nodes.map((n) => n.id), level = {}, kids = {}, parents = {}; ids.forEach((i) => { kids[i] = []; parents[i] = []; });
        d.edges.forEach((e) => { if (kids[e.from] && kids[e.to] && e.from !== e.to) { kids[e.from].push(e.to); parents[e.to].push(e.from); } });
        const state = {}; const dfs = (i) => { state[i] = 1; kids[i].slice().forEach((k) => { if (state[k] === 1) { kids[i] = kids[i].filter((x) => x !== k); parents[k] = parents[k].filter((x) => x !== i); } else if (!state[k]) dfs(k); }); state[i] = 2; };
        ids.filter((i) => !parents[i].length).concat(ids).forEach((i) => { if (!state[i]) dfs(i); });
        const lv = (i) => { if (level[i] != null) return level[i]; level[i] = 0; level[i] = parents[i].length ? 1 + Math.max(...parents[i].map(lv)) : 0; return level[i]; };
        ids.forEach(lv);
        const byLevel = {}; ids.forEach((i) => { (byLevel[level[i]] = byLevel[level[i]] || []).push(i); });
        const nodes = Object.fromEntries(d.nodes.map((n) => [n.id, n])), gapA = 70, gapB = 40; let off = 0; const maxW = Math.max(...Object.values(byLevel).map((l) => l.reduce((s, i) => s + (dir === 'down' ? nodes[i].w : nodes[i].h) + gapB, -gapB)), 0);
        Object.keys(byLevel).map(Number).sort((a, b) => a - b).forEach((L) => {
            const row = byLevel[L]; // keep children near their parents: order by the average position of the parents already placed
            row.sort((a, b) => { const avg = (i) => (parents[i].length ? parents[i].reduce((s, p) => s + (dir === 'down' ? nodes[p].x : nodes[p].y), 0) / parents[i].length : 0); return avg(a) - avg(b); });
            const total = row.reduce((s, i) => s + (dir === 'down' ? nodes[i].w : nodes[i].h) + gapB, -gapB); let pos = (maxW - total) / 2; const thick = Math.max(...row.map((i) => (dir === 'down' ? nodes[i].h : nodes[i].w)));
            row.forEach((i) => { const n = nodes[i]; if (dir === 'down') { n.x = pos; n.y = off; pos += n.w + gapB; } else { n.x = off; n.y = pos; pos += n.h + gapB; } });
            off += thick + gapA;
        });
        return d;
    }
    // Text to diagram. One idea per line:
    //   Start -> Check mail -> Done          a chain
    //   Check mail -> Reply: yes             a label after the colon
    //   (Rounded) [Box] {Diamond?} ((Ellipse)) <Note>   shapes by brackets; a name without brackets is a box
    //   A -- B                               a line without an arrow
    function fromText(text) {
        const nodes = [], edges = [], byName = {};
        const shapeOf = (s) => { s = s.trim(); let m; if ((m = /^\(\((.*)\)\)$/.exec(s))) return ['ellipse', m[1]]; if ((m = /^\((.*)\)$/.exec(s))) return ['round', m[1]]; if ((m = /^\{(.*)\}$/.exec(s))) return ['diamond', m[1]]; if ((m = /^\[\((.*)\)\]$/.exec(s))) return ['cylinder', m[1]]; if ((m = /^\[(.*)\]$/.exec(s))) return ['box', m[1]]; if ((m = /^<(.*)>$/.exec(s))) return ['note', m[1]]; if ((m = /^\/(.*)\/$/.exec(s))) return ['para', m[1]]; return ['box', s]; };
        const get = (raw) => { const [kind, name] = shapeOf(raw); const key = name.replace(/\?$/, '').trim().toLowerCase(); if (!key) return null; if (!byName[key]) { byName[key] = node({ kind: /\?$/.test(name) && kind === 'box' ? 'diamond' : kind, text: name.replace(/\?$/, '?').trim() }); nodes.push(byName[key]); } else if (kind !== 'box' && byName[key].kind === 'box') byName[key].kind = kind; return byName[key]; };
        String(text).split('\n').forEach((line) => {
            line = line.replace(/#.*$/, '').trim(); if (!line) return; let label = ''; const lm = /^(.*?)\s*:\s*([^:>\])}]*)$/.exec(line); if (lm && /-/.test(lm[1])) { line = lm[1]; label = lm[2].trim(); }
            const parts = line.split(/\s*(-->|->|--)\s*/); if (parts.length === 1) { get(parts[0]); return; }
            for (let i = 0; i + 2 < parts.length + 1 && i + 2 <= parts.length - 1 + 1; i += 2) { const a = get(parts[i]), b = get(parts[i + 2]); if (a && b) edges.push(edge({ from: a.id, to: b.id, text: i + 2 === parts.length - 1 ? label : '', arrow: parts[i + 1] !== '--' })); }
        });
        return layout({ nodes, edges }, 'down');
    }
    const shape = (n, theme) => { let o = ''; const fill = n.color || theme.fill, st = 'fill="' + fill + '" stroke="' + theme.line + '" stroke-width="2"'; if (n.kind === 'ellipse') o += '<ellipse cx="' + (n.x + n.w / 2) + '" cy="' + (n.y + n.h / 2) + '" rx="' + n.w / 2 + '" ry="' + n.h / 2 + '" ' + st + '/>'; else if (n.kind === 'diamond') o += '<polygon points="' + [n.x + n.w / 2, n.y, n.x + n.w, n.y + n.h / 2, n.x + n.w / 2, n.y + n.h, n.x, n.y + n.h / 2].reduce((s, v, i) => s + (i % 2 ? ',' : ' ') + v, '').trim() + '" ' + st + '/>'; else if (n.kind === 'round') o += '<rect x="' + n.x + '" y="' + n.y + '" width="' + n.w + '" height="' + n.h + '" rx="' + n.h / 2 + '" ' + st + '/>'; else if (n.kind === 'para') o += '<polygon points="' + (n.x + 20) + ',' + n.y + ' ' + (n.x + n.w) + ',' + n.y + ' ' + (n.x + n.w - 20) + ',' + (n.y + n.h) + ' ' + n.x + ',' + (n.y + n.h) + '" ' + st + '/>'; else if (n.kind === 'cylinder') o += '<path d="M' + n.x + ' ' + (n.y + 12) + 'a' + n.w / 2 + ' 12 0 0 1 ' + n.w + ' 0v' + (n.h - 24) + 'a' + n.w / 2 + ' 12 0 0 1 -' + n.w + ' 0z" ' + st + '/><path d="M' + n.x + ' ' + (n.y + 12) + 'a' + n.w / 2 + ' 12 0 0 0 ' + n.w + ' 0" fill="none" stroke="' + theme.line + '" stroke-width="2"/>'; else if (n.kind === 'note') o += '<path d="M' + n.x + ' ' + n.y + 'h' + (n.w - 18) + 'l18 18v' + (n.h - 18) + 'h-' + n.w + 'z" fill="' + (n.color || '#fff4a8') + '" stroke="' + theme.line + '" stroke-width="2"/>'; else if (n.kind !== 'text') o += '<rect x="' + n.x + '" y="' + n.y + '" width="' + n.w + '" height="' + n.h + '" rx="6" ' + st + '/>'; return o; };
    const toSVG = (d, theme) => {
        theme = theme || { ink: '#1a1a1a', fill: '#ffffff', line: '#444' }; const idx = Object.fromEntries(d.nodes.map((n) => [n.id, n]));
        let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; d.nodes.forEach((n) => { x0 = Math.min(x0, n.x); y0 = Math.min(y0, n.y); x1 = Math.max(x1, n.x + n.w); y1 = Math.max(y1, n.y + n.h); }); if (!d.nodes.length) { x0 = y0 = 0; x1 = y1 = 100; } const pad = 30;
        const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
        let o = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="' + (x0 - pad) + ' ' + (y0 - pad) + ' ' + (x1 - x0 + pad * 2) + ' ' + (y1 - y0 + pad * 2) + '" font-family="system-ui,sans-serif" font-size="14">';
        d.edges.forEach((e) => { const a = idx[e.from], b = idx[e.to]; if (!a || !b) return; const r = route(a, b, e.route); o += '<path d="' + r.d + '" fill="none" stroke="' + theme.line + '" stroke-width="2"/>'; if (e.arrow) { const h = arrowHead(r.pts); o += '<polygon points="' + h.map((p) => p.x + ',' + p.y).join(' ') + '" fill="' + theme.line + '"/>'; } if (e.text) o += '<text x="' + r.label.x + '" y="' + (r.label.y - 5) + '" text-anchor="middle" fill="' + theme.ink + '">' + esc(e.text) + '</text>'; });
        d.nodes.forEach((n) => { o += shape(n, theme); const lines = String(n.text).split('\n'); lines.forEach((t, i) => { o += '<text x="' + (n.x + n.w / 2) + '" y="' + (n.y + n.h / 2 + (i - (lines.length - 1) / 2) * 17 + 5) + '" text-anchor="middle" fill="' + (n.kind === 'note' ? '#222' : theme.ink) + '">' + esc(t) + '</text>'; }); });
        return o + '</svg>';
    };
    root.LatticeEngine = { shape, SIZE, uid, node, edge, center, edgePoint, route, arrowHead, layout, fromText, toSVG };
})(typeof window !== 'undefined' ? window : globalThis);
