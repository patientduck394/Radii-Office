/* Tidepool extensions: extra block sets you add from the Extension menu (Arrays, Objects, Heaps, Bricks, Tuples, Vectors).
   Values are plain text so they work with variables, speech bubbles and saving: arrays and objects are JSON text, tuples look like (1, 2), vectors like <3, 4>. */
(function (global) {
    'use strict';
    const BL = global.TidepoolBlocks, R = global.TidepoolRuntime, U = R.util, num = U.num, str = U.str, bool = U.bool, B = BL.B;
    const W = R.W, H = R.H;
    const add = (id, name, desc, glyph, color, dark, icon, group, blocks) => {
        BL.CATS[id] = { name, color: dark, icon, ext: true }; BL.PALETTE[id] = blocks;
        BL.EXTS.push({ id, name, desc, glyph, color, dark, icon, group });
    };
    // ---- helpers
    const J = (v) => { try { return JSON.parse(String(v)); } catch (e) { return undefined; } };
    const arr = (v) => { if (Array.isArray(v)) return v; const x = J(v); return Array.isArray(x) ? x : []; };
    const obj = (v) => { const x = J(v); return x && typeof x === 'object' && !Array.isArray(x) ? x : {}; };
    const lit = (v) => { if (typeof v !== 'string') return v; const t = v.trim(); if (/^[\[{]/.test(t)) { const x = J(t); if (x !== undefined) return x; } return U.isNumLike(v) ? num(v) : v; }; // text typed in a slot becomes a number, array or object when it looks like one
    const out = (x) => (x !== null && typeof x === 'object' ? JSON.stringify(x) : x === undefined ? '' : x);
    const at = (i, len) => { if (i === 'last') return len; if (i === 'random') return Math.floor(Math.random() * len) + 1; return Math.floor(num(i)); };
    const same = (a, b) => JSON.stringify(lit(a)) === JSON.stringify(lit(b));
    const getV = (rt, th, n) => rt.getVar(th.t, str(n)), setV = (rt, th, n, v) => rt.setVar(th.t, str(n), v);

    /* ---------- Arrays ---------- */
    const ARR = ['array_empty', 'array_of', 'array_split', '--', 'array_item', 'array_length', 'array_index', 'array_has', '--', 'array_add', 'array_set', 'array_del', 'array_insert', '--', 'array_join', 'array_rev', 'array_sort', 'array_slice', '--', 'array_push_var', 'array_set_var'];
    B('array_empty', 'arrays', 'rep', 'empty array', () => '[]');
    B('array_of', 'arrays', 'rep', 'array {a|s|1} {b|s|2} {c|s|3}', function (th, a) { return JSON.stringify([a('a'), a('b'), a('c')].map(lit)); });
    B('array_split', 'arrays', 'rep', 'split {s|s|a b c} into an array by {sep|s| }', function (th, a) { return JSON.stringify(str(a('s')).split(str(a('sep'))).map(lit)); });
    B('array_item', 'arrays', 'rep', 'item {i|n|1} of array {arr|s|[1,2,3]}', function (th, a) { const l = arr(a('arr')); return out(l[at(a('i'), l.length) - 1]); });
    B('array_length', 'arrays', 'rep', 'length of array {arr|s|[1,2,3]}', function (th, a) { return arr(a('arr')).length; });
    B('array_index', 'arrays', 'rep', 'position of {x|s|2} in array {arr|s|[1,2,3]}', function (th, a) { const x = a('x'); return arr(a('arr')).findIndex((y) => same(y, x)) + 1; });
    B('array_has', 'arrays', 'bool', 'array {arr|s|[1,2,3]} contains {x|s|2}?', function (th, a) { const x = a('x'); return arr(a('arr')).some((y) => same(y, x)); });
    B('array_add', 'arrays', 'rep', 'array {arr|s|[1,2,3]} with {x|s|4} added', function (th, a) { return JSON.stringify(arr(a('arr')).concat([lit(a('x'))])); });
    B('array_set', 'arrays', 'rep', 'array {arr|s|[1,2,3]} with item {i|n|1} set to {x|s|9}', function (th, a) { const l = arr(a('arr')), i = at(a('i'), l.length) - 1; if (i >= 0 && i < l.length) l[i] = lit(a('x')); return JSON.stringify(l); });
    B('array_del', 'arrays', 'rep', 'array {arr|s|[1,2,3]} without item {i|n|1}', function (th, a) { const l = arr(a('arr')), i = at(a('i'), l.length) - 1; if (i >= 0 && i < l.length) l.splice(i, 1); return JSON.stringify(l); });
    B('array_insert', 'arrays', 'rep', 'array {arr|s|[1,2,3]} with {x|s|9} inserted at {i|n|1}', function (th, a) { const l = arr(a('arr')), i = clampI(at(a('i'), l.length + 1) - 1, 0, l.length); l.splice(i, 0, lit(a('x'))); return JSON.stringify(l); });
    B('array_join', 'arrays', 'rep', 'join array {arr|s|[1,2,3]} with {sep|s|, }', function (th, a) { return arr(a('arr')).map((x) => str(out(x))).join(str(a('sep'))); });
    B('array_rev', 'arrays', 'rep', 'reversed {arr|s|[1,2,3]}', function (th, a) { return JSON.stringify(arr(a('arr')).reverse()); });
    B('array_sort', 'arrays', 'rep', 'sorted {arr|s|[3,1,2]}', function (th, a) { return JSON.stringify(arr(a('arr')).sort((x, y) => (typeof x === 'number' && typeof y === 'number') ? x - y : str(out(x)).localeCompare(str(out(y))))); });
    B('array_slice', 'arrays', 'rep', 'items {from|n|1} to {to|n|2} of {arr|s|[1,2,3]}', function (th, a) { const l = arr(a('arr')); return JSON.stringify(l.slice(Math.max(0, num(a('from')) - 1), Math.max(0, num(a('to'))))); });
    B('array_push_var', 'arrays', 'stack', 'add {x|s|thing} to the array in {var|v}', function (th, a) { const l = arr(getV(this, th, a('var'))); l.push(lit(a('x'))); setV(this, th, a('var'), JSON.stringify(l)); });
    B('array_set_var', 'arrays', 'stack', 'set item {i|n|1} of the array in {var|v} to {x|s|9}', function (th, a) { const l = arr(getV(this, th, a('var'))), i = at(a('i'), l.length) - 1; if (i >= 0 && i < l.length) l[i] = lit(a('x')); setV(this, th, a('var'), JSON.stringify(l)); });
    const clampI = (v, lo, hi) => Math.max(lo, Math.min(hi, v));

    /* ---------- Objects ---------- */
    const OBJ = ['obj_empty', 'obj_of', '--', 'obj_get', 'obj_has', 'obj_keys', 'obj_values', 'obj_size', '--', 'obj_set', 'obj_del', 'obj_merge', '--', 'obj_set_var'];
    B('obj_empty', 'objects', 'rep', 'empty object', () => '{}');
    B('obj_of', 'objects', 'rep', 'object {k|s|name} : {v|s|Tide}', function (th, a) { return JSON.stringify({ [str(a('k'))]: lit(a('v')) }); });
    B('obj_get', 'objects', 'rep', 'value of {key|s|name} in {o|s|}', function (th, a) { return out(obj(a('o'))[str(a('key'))]); });
    B('obj_has', 'objects', 'bool', 'object {o|s|} has {key|s|name}?', function (th, a) { return Object.prototype.hasOwnProperty.call(obj(a('o')), str(a('key'))); });
    B('obj_keys', 'objects', 'rep', 'keys of {o|s|}', function (th, a) { return JSON.stringify(Object.keys(obj(a('o')))); });
    B('obj_values', 'objects', 'rep', 'values of {o|s|}', function (th, a) { return JSON.stringify(Object.values(obj(a('o')))); });
    B('obj_size', 'objects', 'rep', 'size of {o|s|}', function (th, a) { return Object.keys(obj(a('o'))).length; });
    B('obj_set', 'objects', 'rep', 'object {o|s|} with {key|s|name} set to {v|s|Tide}', function (th, a) { const o = obj(a('o')); o[str(a('key'))] = lit(a('v')); return JSON.stringify(o); });
    B('obj_del', 'objects', 'rep', 'object {o|s|} without {key|s|name}', function (th, a) { const o = obj(a('o')); delete o[str(a('key'))]; return JSON.stringify(o); });
    B('obj_merge', 'objects', 'rep', 'merge {a|s|} and {b|s|}', function (th, a) { return JSON.stringify(Object.assign({}, obj(a('a')), obj(a('b')))); });
    B('obj_set_var', 'objects', 'stack', 'set {key|s|name} of the object in {var|v} to {v|s|Tide}', function (th, a) { const o = obj(getV(this, th, a('var'))); o[str(a('key'))] = lit(a('v')); setV(this, th, a('var'), JSON.stringify(o)); });

    /* ---------- Heaps: the smallest priority comes out first; a heap lives in a variable ---------- */
    const HEAP = ['heap_new', 'heap_push', 'heap_pop', '--', 'heap_top', 'heap_top_pri', 'heap_size', 'heap_empty'];
    const hp = (rt, th, n) => arr(getV(rt, th, n)).filter((e) => Array.isArray(e) && e.length === 2);
    const hsave = (rt, th, n, h) => setV(rt, th, n, JSON.stringify(h));
    B('heap_new', 'heaps', 'stack', 'make {var|v} an empty heap', function (th, a) { hsave(this, th, a('var'), []); });
    B('heap_push', 'heaps', 'stack', 'push {x|s|thing} with priority {p|n|1} onto the heap in {var|v}', function (th, a) {
        const h = hp(this, th, a('var')); h.push([num(a('p')), lit(a('x'))]); let i = h.length - 1;
        while (i > 0) { const p = (i - 1) >> 1; if (h[p][0] <= h[i][0]) break; [h[p], h[i]] = [h[i], h[p]]; i = p; } hsave(this, th, a('var'), h);
    });
    B('heap_pop', 'heaps', 'rep', 'pop smallest from the heap in {var|v}', function (th, a) {
        const h = hp(this, th, a('var')); if (!h.length) return ''; const top = h[0], last = h.pop();
        if (h.length) { h[0] = last; let i = 0; for (;;) { const l = 2 * i + 1, r = l + 1; let m = i; if (l < h.length && h[l][0] < h[m][0]) m = l; if (r < h.length && h[r][0] < h[m][0]) m = r; if (m === i) break; [h[m], h[i]] = [h[i], h[m]]; i = m; } }
        hsave(this, th, a('var'), h); return out(top[1]);
    });
    B('heap_top', 'heaps', 'rep', 'smallest in the heap in {var|v}', function (th, a) { const h = hp(this, th, a('var')); return h.length ? out(h[0][1]) : ''; });
    B('heap_top_pri', 'heaps', 'rep', 'smallest priority in the heap in {var|v}', function (th, a) { const h = hp(this, th, a('var')); return h.length ? h[0][0] : ''; });
    B('heap_size', 'heaps', 'rep', 'size of the heap in {var|v}', function (th, a) { return hp(this, th, a('var')).length; });
    B('heap_empty', 'heaps', 'bool', 'heap in {var|v} is empty?', function (th, a) { return hp(this, th, a('var')).length === 0; });

    /* ---------- Bricks: a grid of colored squares drawn on the stage (they share the pen layer) ---------- */
    const BR = ['brick_size', 'brick_place', 'brick_remove', 'brick_clear', '--', 'brick_has', 'brick_color', 'brick_on', '--', 'brick_col', 'brick_row', 'brick_x', 'brick_y'];
    const bs = (rt) => (rt._bsize || (rt._bsize = 24));
    const bm = (rt) => (rt._bricks || (rt._bricks = new Map()));
    const paintBrick = (rt, c, r, color) => { const s = bs(rt), x = W / 2 + c * s, y = H / 2 - (r + 1) * s; rt.pen.clearRect(x, y, s, s); if (color) { rt.pen.fillStyle = color; rt.pen.fillRect(x, y, s, s); rt.pen.strokeStyle = 'rgba(0,0,0,.25)'; rt.pen.lineWidth = 1; rt.pen.strokeRect(x + .5, y + .5, s - 1, s - 1); } rt._redraw = true; };
    const hex = (v) => { const t = str(v).trim(); return /^#[0-9a-f]{6}$/i.test(t) ? t.toLowerCase() : /^#[0-9a-f]{3}$/i.test(t) ? '#' + t.slice(1).split('').map((c) => c + c).join('').toLowerCase() : '#c0392b'; };
    B('brick_size', 'bricks', 'stack', 'set brick size to {n|n|24}', function (th, a) { this._bsize = Math.max(4, Math.min(240, num(a('n')))); bm(this).clear(); });
    B('brick_place', 'bricks', 'stack', 'place a {color|c|#c0392b} brick at column {c|n|0} row {r|n|0}', function (th, a) { const c = Math.floor(num(a('c'))), r = Math.floor(num(a('r'))), col = hex(a('color')); bm(this).set(c + ',' + r, col); paintBrick(this, c, r, col); });
    B('brick_remove', 'bricks', 'stack', 'remove the brick at column {c|n|0} row {r|n|0}', function (th, a) { const c = Math.floor(num(a('c'))), r = Math.floor(num(a('r'))); if (bm(this).delete(c + ',' + r)) paintBrick(this, c, r, null); });
    B('brick_clear', 'bricks', 'stack', 'remove all bricks', function () { for (const k of [...bm(this).keys()]) { const [c, r] = k.split(',').map(Number); paintBrick(this, c, r, null); } bm(this).clear(); });
    B('brick_has', 'bricks', 'bool', 'brick at column {c|n|0} row {r|n|0}?', function (th, a) { return bm(this).has(Math.floor(num(a('c'))) + ',' + Math.floor(num(a('r')))); });
    B('brick_color', 'bricks', 'rep', 'color of brick at column {c|n|0} row {r|n|0}', function (th, a) { return bm(this).get(Math.floor(num(a('c'))) + ',' + Math.floor(num(a('r')))) || ''; });
    B('brick_on', 'bricks', 'bool', 'this sprite is on a brick?', function (th) { return bm(this).has(Math.floor(th.t.x / bs(this)) + ',' + Math.floor(th.t.y / bs(this))); });
    B('brick_col', 'bricks', 'rep', 'column at x {x|n|0}', function (th, a) { return Math.floor(num(a('x')) / bs(this)); });
    B('brick_row', 'bricks', 'rep', 'row at y {y|n|0}', function (th, a) { return Math.floor(num(a('y')) / bs(this)); });
    B('brick_x', 'bricks', 'rep', 'x of the middle of column {c|n|0}', function (th, a) { return (num(a('c')) + .5) * bs(this); });
    B('brick_y', 'bricks', 'rep', 'y of the middle of row {r|n|0}', function (th, a) { return (num(a('r')) + .5) * bs(this); });
    const oldClear = R.prototype.clearPen; R.prototype.clearPen = function () { if (this._bricks) this._bricks.clear(); return oldClear.call(this); };

    /* ---------- Tuples: a fixed group of values written like (1, 2) ---------- */
    const TUP = ['tup_two', 'tup_three', '--', 'tup_item', 'tup_first', 'tup_second', 'tup_length', '--', 'tup_swap', 'tup_with', 'tup_eq', 'tup_to_array', 'tup_from_array'];
    const tp = (v) => { const s = str(v).trim(); if (s[0] !== '(' || s[s.length - 1] !== ')') return []; const x = J('[' + s.slice(1, -1) + ']'); return Array.isArray(x) ? x : []; };
    const tstr = (items) => '(' + items.map((x) => JSON.stringify(x)).join(', ') + ')';
    const tl = (v) => (typeof v === 'string' && !/^[\[{]/.test(v.trim())) ? (U.isNumLike(v) ? num(v) : v) : lit(v);
    B('tup_two', 'tuples', 'rep', 'tuple {a|s|1} , {b|s|2}', function (th, a) { return tstr([tl(a('a')), tl(a('b'))]); });
    B('tup_three', 'tuples', 'rep', 'tuple {a|s|1} , {b|s|2} , {c|s|3}', function (th, a) { return tstr([tl(a('a')), tl(a('b')), tl(a('c'))]); });
    B('tup_item', 'tuples', 'rep', 'item {i|n|1} of tuple {t|s|(1, 2)}', function (th, a) { const t = tp(a('t')); return out(t[at(a('i'), t.length) - 1]); });
    B('tup_first', 'tuples', 'rep', 'first of tuple {t|s|(1, 2)}', function (th, a) { return out(tp(a('t'))[0]); });
    B('tup_second', 'tuples', 'rep', 'second of tuple {t|s|(1, 2)}', function (th, a) { return out(tp(a('t'))[1]); });
    B('tup_length', 'tuples', 'rep', 'length of tuple {t|s|(1, 2)}', function (th, a) { return tp(a('t')).length; });
    B('tup_swap', 'tuples', 'rep', 'swap {t|s|(1, 2)}', function (th, a) { return tstr(tp(a('t')).reverse()); });
    B('tup_with', 'tuples', 'rep', 'tuple {t|s|(1, 2)} with item {i|n|1} replaced by {x|s|9}', function (th, a) { const t = tp(a('t')), i = at(a('i'), t.length) - 1; if (i >= 0 && i < t.length) t[i] = tl(a('x')); return tstr(t); });
    B('tup_eq', 'tuples', 'bool', '{a|s|(1, 2)} is the same tuple as {b|s|(1, 2)}?', function (th, a) { return JSON.stringify(tp(a('a'))) === JSON.stringify(tp(a('b'))); });
    B('tup_to_array', 'tuples', 'rep', 'tuple {t|s|(1, 2)} as an array', function (th, a) { return JSON.stringify(tp(a('t'))); });
    B('tup_from_array', 'tuples', 'rep', 'array {arr|s|[1,2]} as a tuple', function (th, a) { return tstr(arr(a('arr'))); });

    /* ---------- Vectors: a pair of numbers written like <3, 4> ---------- */
    const VEC = ['vec_new', 'vec_x', 'vec_y', '--', 'vec_add', 'vec_sub', 'vec_scale', 'vec_dot', '--', 'vec_len', 'vec_norm', 'vec_dir', 'vec_rot', 'vec_dist', '--', 'vec_pos', 'vec_goto', 'vec_move'];
    const rn = (n) => Math.round(n * 1e6) / 1e6;
    const vp = (v) => { const m = /^\s*<\s*(-?[\d.]+(?:e[+-]?\d+)?)\s*,\s*(-?[\d.]+(?:e[+-]?\d+)?)\s*>\s*$/i.exec(str(v)); return m ? [Number(m[1]), Number(m[2])] : [0, 0]; };
    const vs = (x, y) => '<' + rn(x) + ', ' + rn(y) + '>';
    B('vec_new', 'vectors', 'rep', 'vector x: {x|n|3} y: {y|n|4}', function (th, a) { return vs(num(a('x')), num(a('y'))); });
    B('vec_x', 'vectors', 'rep', 'x of {v|s|<3, 4>}', function (th, a) { return vp(a('v'))[0]; });
    B('vec_y', 'vectors', 'rep', 'y of {v|s|<3, 4>}', function (th, a) { return vp(a('v'))[1]; });
    B('vec_add', 'vectors', 'rep', '{a|s|<3, 4>} + {b|s|<1, 1>}', function (th, a) { const p = vp(a('a')), q = vp(a('b')); return vs(p[0] + q[0], p[1] + q[1]); });
    B('vec_sub', 'vectors', 'rep', '{a|s|<3, 4>} - {b|s|<1, 1>}', function (th, a) { const p = vp(a('a')), q = vp(a('b')); return vs(p[0] - q[0], p[1] - q[1]); });
    B('vec_scale', 'vectors', 'rep', '{v|s|<3, 4>} times {k|n|2}', function (th, a) { const p = vp(a('v')), k = num(a('k')); return vs(p[0] * k, p[1] * k); });
    B('vec_dot', 'vectors', 'rep', 'dot product of {a|s|<3, 4>} and {b|s|<1, 1>}', function (th, a) { const p = vp(a('a')), q = vp(a('b')); return rn(p[0] * q[0] + p[1] * q[1]); });
    B('vec_len', 'vectors', 'rep', 'length of {v|s|<3, 4>}', function (th, a) { const p = vp(a('v')); return rn(Math.hypot(p[0], p[1])); });
    B('vec_norm', 'vectors', 'rep', 'unit vector of {v|s|<3, 4>}', function (th, a) { const p = vp(a('v')), l = Math.hypot(p[0], p[1]) || 1; return vs(p[0] / l, p[1] / l); });
    B('vec_dir', 'vectors', 'rep', 'direction of {v|s|<3, 4>}', function (th, a) { const p = vp(a('v')); return rn(U.wrapDir(90 - Math.atan2(p[1], p[0]) * 180 / Math.PI)); });
    B('vec_rot', 'vectors', 'rep', 'rotate {v|s|<3, 4>} by {deg|n|90} degrees', function (th, a) { const p = vp(a('v')), r = -num(a('deg')) * Math.PI / 180, c = Math.cos(r), s = Math.sin(r); return vs(p[0] * c - p[1] * s, p[0] * s + p[1] * c); });
    B('vec_dist', 'vectors', 'rep', 'distance from {a|s|<0, 0>} to {b|s|<3, 4>}', function (th, a) { const p = vp(a('a')), q = vp(a('b')); return rn(Math.hypot(p[0] - q[0], p[1] - q[1])); });
    B('vec_pos', 'vectors', 'rep', 'position of this sprite', function (th) { return vs(th.t.x, th.t.y); });
    B('vec_goto', 'vectors', 'stack', 'go to {v|s|<0, 0>}', function (th, a) { const p = vp(a('v')); this.moveTo(th.t, p[0], p[1]); });
    B('vec_move', 'vectors', 'stack', 'move by {v|s|<10, 0>}', function (th, a) { const p = vp(a('v')); this.moveTo(th.t, th.t.x + p[0], th.t.y + p[1]); });

    // ---- register the six sets (colors follow the picker cards: bright tile, darker band)
    add('arrays', 'Arrays', 'Blocks for managing arrays.', '[ ]', '#e70000', '#cc0000', 'brackets', 'Data', ARR);
    add('objects', 'Objects', 'Blocks for managing objects.', '{ }', '#e79900', '#d08700', 'braces', 'Data', OBJ);
    add('heaps', 'Heaps', 'Blocks for managing heaps.', '+ +', '#e7e400', '#cfcc00', 'pyramid', 'Data', HEAP);
    add('bricks', 'Bricks', 'Blocks for building with bricks.', '< >', '#1ce700', '#17c400', 'blocks', 'Graphics', BR);
    add('tuples', 'Tuples', 'Blocks for managing tuples.', '( )', '#00eff3', '#00c4cc', 'parentheses', 'Data', TUP);
    add('vectors', 'Vectors', 'Blocks for working with vectors.', 'x y', '#00a2e7', '#008ed0', 'angle', 'Math', VEC);
    const BAND = { arrays: '#9f0000', objects: '#9f5f00', heaps: '#9f9a00', bricks: '#009f02', tuples: '#00aebb', vectors: '#005d9f' }; BL.EXTS.forEach((e) => { e.band = BAND[e.id]; });
    for (const k in BL.OPS) { if (!BL.OPS[k].parts) BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec); }
    for (const e of BL.EXTS) for (const op of BL.PALETTE[e.id]) if (BL.OPS[op]) BL.OPS[op].ext = e.id;
    BL.H = { add, J, arr, obj, lit, out, at, same, getV, setV, vp, vs, tp, tstr, rn };
})(typeof window !== 'undefined' ? window : globalThis);
