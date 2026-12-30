/* Flowbin entities (Unlicense / CC0): a workspace is a set of small items (a page, a database row, a file, a workflow, a comment...) so that
   people and agents can change DIFFERENT items at the same time without ever colliding, and the same item can be merged field by field.
   This file is shared by the app and by the Flowbin Cloud server (which lets outside agents use the same tools). */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    const E = FB.entities = {};

    // stable text for comparing and hashing (keys sorted)
    const stable = (v) => JSON.stringify(v, (k, x) => (x && typeof x === 'object' && !Array.isArray(x) ? Object.keys(x).sort().reduce((o, key) => { o[key] = x[key]; return o; }, {}) : x));
    E.stable = stable;
    E.hash = (s) => { let a = 0xdeadbeef, b = 0x41c6ce57; for (let i = 0; i < s.length; i++) { const c = s.charCodeAt(i); a = Math.imul(a ^ c, 2654435761); b = Math.imul(b ^ c, 1597334677); } a = Math.imul(a ^ (a >>> 16), 2246822507) ^ Math.imul(b ^ (b >>> 13), 3266489909); b = Math.imul(b ^ (b >>> 16), 2246822507) ^ Math.imul(a ^ (a >>> 13), 3266489909); return (4294967296 * (2097151 & b) + (a >>> 0)).toString(36); };

    // ws -> Map(key -> { kind, json })  (json is a stable string)
    E.explode = function (ws) {
        const out = new Map();
        for (const p of Object.values(ws.pages || {})) {
            const { rows, ...rest } = p;
            out.set('p:' + p.id, { kind: 'p', json: stable(rest) });
            if (p.type === 'database') (rows || []).forEach((r, i) => out.set('r:' + p.id + ':' + r.id, { kind: 'r', json: stable(Object.assign({}, r, { db: p.id, pos: i })) }));
        }
        for (const f of Object.values(ws.files || {})) out.set('f:' + f.id, { kind: 'f', json: stable(f) });
        for (const w of Object.values(ws.workflows || {})) { const { runs, nextRun, lastRun, ...rest } = w; out.set('w:' + w.id, { kind: 'w', json: stable(rest) }); }
        for (const c of Object.values(ws.comments || {})) out.set('c:' + c.id, { kind: 'c', json: stable(c) });
        for (const m of Object.values(ws.messages || {})) out.set('m:' + m.id, { kind: 'm', json: stable(m) });   // team chat messages
        for (const o of Object.values(ws.shapes || {})) out.set('o:' + o.id, { kind: 'o', json: stable(o) });      // whiteboard objects, one item each so people draw together
        out.set('s:settings', { kind: 's', json: stable(ws.settings || {}) });
        return out;
    };
    // entities -> ws (the other direction); entities: iterable of { key, kind, data }
    E.implode = function (ents, keep) {
        const ws = { v: 1, pages: {}, files: {}, workflows: {}, comments: {}, messages: {}, shapes: {}, chats: (keep && keep.chats) || [], settings: {}, created: Date.now() }; const rows = [];
        for (const e of ents) {
            if (e.data == null) continue; const d = typeof e.data === 'string' ? JSON.parse(e.data) : e.data;
            if (e.kind === 'p') { ws.pages[d.id] = d; if (d.type === 'database') d.rows = d.rows || []; }
            else if (e.kind === 'r') rows.push(d); else if (e.kind === 'f') ws.files[d.id] = d; else if (e.kind === 'w') { d.runs = (keep && keep.runs && keep.runs[d.id]) || []; ws.workflows[d.id] = d; } else if (e.kind === 'c') ws.comments[d.id] = d; else if (e.kind === 'm') ws.messages[d.id] = d; else if (e.kind === 'o') ws.shapes[d.id] = d; else if (e.kind === 's') ws.settings = d;
        }
        rows.sort((a, b) => (a.pos || 0) - (b.pos || 0));
        for (const r of rows) { const db = ws.pages[r.db]; if (db) { const { db: _d, pos: _p, ...row } = r; db.rows.push(row); } }
        return ws;
    };
    // puts ONE entity into a live workspace (null data = remove it)
    E.applyOne = function (ws, key, kind, data) {
        const d = data == null ? null : (typeof data === 'string' ? JSON.parse(data) : data); const id = key.split(':')[1];
        if (kind === 'p') { if (!d) { delete ws.pages[id]; return; } const old = ws.pages[id]; if (d.type === 'database') d.rows = old && old.rows ? old.rows : []; ws.pages[id] = d; }
        else if (kind === 'r') {
            const [, dbId, rowId] = key.split(':'); const db = ws.pages[dbId]; if (!db) return; db.rows = db.rows || [];
            const i = db.rows.findIndex((r) => r.id === rowId);
            if (!d) { if (i >= 0) db.rows.splice(i, 1); return; }
            const { db: _d, pos, ...row } = d; if (i >= 0) db.rows[i] = row; else db.rows.splice(Math.min(pos == null ? db.rows.length : pos, db.rows.length), 0, row);
        }
        else if (kind === 'f') { if (d) ws.files[id] = d; else delete ws.files[id]; }
        else if (kind === 'w') { if (!d) { delete ws.workflows[id]; return; } d.runs = (ws.workflows[id] && ws.workflows[id].runs) || []; ws.workflows[id] = d; }
        else if (kind === 'c') { ws.comments = ws.comments || {}; if (d) ws.comments[id] = d; else delete ws.comments[id]; }
        else if (kind === 'm') { ws.messages = ws.messages || {}; if (d) ws.messages[id] = d; else delete ws.messages[id]; }
        else if (kind === 'o') { ws.shapes = ws.shapes || {}; if (d) ws.shapes[id] = d; else delete ws.shapes[id]; }
        else if (kind === 's') { ws.settings = d || {}; }
    };

    // ---------- merging ----------
    // line based three-way merge: edits to different lines both survive; the same line edited both ways keeps BOTH versions
    function lcs(a, b) {   // indices of matching lines, as pairs
        const n = a.length, m = b.length; if (n * m > 2.5e6) return null;
        const dp = Array.from({ length: n + 1 }, () => new Uint16Array(m + 1));
        for (let i = n - 1; i >= 0; i--) for (let j = m - 1; j >= 0; j--) dp[i][j] = a[i] === b[j] ? dp[i + 1][j + 1] + 1 : Math.max(dp[i + 1][j], dp[i][j + 1]);
        const pairs = []; let i = 0, j = 0; while (i < n && j < m) { if (a[i] === b[j]) { pairs.push([i, j]); i++; j++; } else if (dp[i + 1][j] >= dp[i][j + 1]) i++; else j++; }
        return pairs;
    }
    E.lcs = lcs;
    E.merge3 = function (base, mine, theirs) {
        if (mine === theirs) return mine; if (base === mine) return theirs; if (base === theirs) return mine;
        const B = String(base || '').split('\n'), M = mine.split('\n'), T = theirs.split('\n');
        const pm = lcs(B, M), pt = lcs(B, T); if (!pm || !pt) return theirs + '\n\n' + mine;
        const mapM = new Map(pm.map(([i, j]) => [i, j])), mapT = new Map(pt.map(([i, j]) => [i, j]));
        // anchors: base lines that survived unchanged on both sides
        const anchors = []; for (let i = 0; i < B.length; i++) if (mapM.has(i) && mapT.has(i)) anchors.push([i, mapM.get(i), mapT.get(i)]);
        const out = []; let bi = 0, mi = 0, ti = 0;
        const chunk = (b0, b1, m0, m1, t0, t1) => {   // one stretch between anchors
            const bs = B.slice(b0, b1).join('\n'), ms = M.slice(m0, m1).join('\n'), ts = T.slice(t0, t1).join('\n');
            if (ms === ts) out.push(...M.slice(m0, m1)); else if (bs === ms) out.push(...T.slice(t0, t1)); else if (bs === ts) out.push(...M.slice(m0, m1));
            else { out.push(...T.slice(t0, t1)); out.push(...M.slice(m0, m1)); }   // both changed the same lines: keep both
        };
        for (const [ab, am, at] of anchors) { chunk(bi, ab, mi, am, ti, at); out.push(B[ab]); bi = ab + 1; mi = am + 1; ti = at + 1; }
        chunk(bi, B.length, mi, M.length, ti, T.length);
        return out.join('\n');
    };
    const same = (a, b) => stable(a) === stable(b);
    // merges two versions of one item, given what both started from (base may be null). Returns the merged item (or null when it should be gone).
    E.mergeItem = function (kind, base, mine, theirs) {
        if (mine == null && theirs == null) return null;
        if (theirs == null) return mine;            // they deleted it but I changed it: it stays
        if (mine == null) return theirs;            // I deleted it but they changed it: keep their version
        const out = {}; const keys = new Set([...Object.keys(mine), ...Object.keys(theirs)]); const b = base || {};
        for (const k of keys) {
            const m = mine[k], t = theirs[k], o = b[k];
            if (same(m, t)) { out[k] = m; continue; }
            if (base && same(m, o)) { out[k] = t; continue; }       // only they changed it
            if (base && same(t, o)) { out[k] = m; continue; }       // only I changed it
            if (typeof m === 'string' && typeof t === 'string' && (k === 'body' || k === 'content' || k === 'text')) { out[k] = E.merge3(typeof o === 'string' ? o : '', m, t); continue; }
            if (k === 'cells' && m && t) { out.cells = {}; for (const c of new Set([...Object.keys(m), ...Object.keys(t)])) { const mc = m[c], tc = t[c], oc = (o || {})[c]; out.cells[c] = same(mc, tc) ? mc : (base && same(mc, oc)) ? tc : (base && same(tc, oc)) ? mc : mc; } continue; }
            if (k === 'updated') { out[k] = Math.max(m || 0, t || 0); continue; }
            out[k] = m === undefined ? t : m;                        // both changed the same thing: the person pushing wins
        }
        return out;
    };
})(typeof window !== 'undefined' ? window : globalThis);
