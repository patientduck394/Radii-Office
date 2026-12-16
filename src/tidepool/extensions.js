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

    /* ---------- Old Bricks (colored squares on the pen layer): kept so older projects still run, no longer in the palette ---------- */
    const BR = ['bk_define', 'bk_forget_type', '--', 'bk_type_exists', 'bk_types', 'bk_type_fields', 'bk_type_field_kind', 'bk_type_parent', 'bk_type_sub', '--', 'bk_new', 'bk_get', 'bk_has', 'bk_set', 'bk_set_var', 'bk_change_var', 'bk_merge', '--', 'bk_fields', 'bk_type', 'bk_is', 'bk_valid', 'bk_same', '--', 'bk_add_kid', 'bk_add_kid_var', 'bk_remove_kid', 'bk_kids', 'bk_kid', 'bk_kid_count', 'bk_kids_of', 'bk_inside', 'bk_count_inside', 'bk_depth', '--', 'bk_to_tag', 'bk_from_tag'];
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
    /* ---------- Bricks: struct-like tags. A brick has a type name, typed fields and child bricks, and reads like a tag:
       <Player hp="10" name="Bo"><Item name="Key" /></Player>. Types can extend other types. A brick is plain JSON text:
       {"brick":"Player","fields":{"hp":10},"kids":[...]} ---------- */
    const A = (v) => JSON.stringify(v);
    const lit2 = (v) => (v === 'true' ? true : v === 'false' ? false : lit(v));
    const bt = (rt) => (rt._btypes || (rt._btypes = new Map()));
    const bkOf = (v) => { const x = typeof v === 'object' && v ? v : J(str(v)); return x && typeof x === 'object' && !Array.isArray(x) && typeof x.brick === 'string' ? { brick: x.brick, fields: x.fields && typeof x.fields === 'object' && !Array.isArray(x.fields) ? x.fields : {}, kids: Array.isArray(x.kids) ? x.kids : [] } : null; };
    const bkOut = (b) => JSON.stringify({ brick: b.brick, fields: b.fields, kids: b.kids });
    const KINDS = ['number', 'text', 'boolean', 'any'];
    const kindOk = (k, v) => (k === 'number' ? (typeof v === 'number' || (typeof v === 'string' && v.trim() !== '' && U.isNumLike(v))) : k === 'boolean' ? (typeof v === 'boolean' || v === 'true' || v === 'false') : k === 'text' ? (typeof v !== 'object' || v === null) : true);
    const kindFix = (k, v) => (k === 'number' ? num(v) : k === 'boolean' ? bool(v) : k === 'text' ? str(out(v)) : v);
    const parseDecl = (s) => { s = str(s).trim(); const o = {}; if (!s) return o; const j = J(s); if (j && typeof j === 'object' && !Array.isArray(j)) { for (const k in j) o[k] = { def: j[k], kind: 'any' }; return o; } for (const part of s.split(',')) { const m = /^\s*([\w-]+)\s*(?::\s*(\w+))?\s*(?:=(.*))?$/.exec(part); if (!m) continue; const kind = KINDS.includes(m[2]) ? m[2] : 'any'; o[m[1]] = { def: m[3] === undefined ? (kind === 'number' ? 0 : kind === 'boolean' ? false : '') : lit2(m[3].trim()), kind }; } return o; };
    const chain = (rt, name) => { const o = []; let n = name, g = 0; while (n && bt(rt).has(n) && g++ < 30) { o.unshift(n); n = bt(rt).get(n).parent; } return o; };
    const declOf = (rt, name) => { const d = {}; for (const t of chain(rt, name)) Object.assign(d, bt(rt).get(t).fields); return d; };
    const isA = (rt, name, t) => chain(rt, name).includes(t) || name === t;
    const mkBrick = (rt, type, over) => { const d = declOf(rt, type), f = {}; for (const k in d) f[k] = d[k].def; const known = bt(rt).has(type); const ov = parseDecl2(over); for (const k in ov) { if (known && !d[k]) continue; f[k] = known && d[k] ? kindFix(d[k].kind, ov[k]) : ov[k]; } return { brick: type, fields: f, kids: [] }; };
    const parseDecl2 = (s) => { s = str(s).trim(); const o = {}; if (!s) return o; const j = J(s); if (j && typeof j === 'object' && !Array.isArray(j)) return j; for (const part of s.split(',')) { const i = part.indexOf('='); if (i > 0) o[part.slice(0, i).trim()] = lit2(part.slice(i + 1).trim()); } return o; };
    const setField = (rt, b, k, v) => { k = str(k); const d = declOf(rt, b.brick); if (bt(rt).has(b.brick)) { if (!d[k] || !kindOk(d[k].kind, lit2(v))) return b; b.fields[k] = kindFix(d[k].kind, lit2(v)); } else b.fields[k] = lit2(v); return b; };
    const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;'), unesc = (s) => s.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
    const tagOf = (b, ind) => { const pad = '  '.repeat(ind), at = Object.keys(b.fields).map((k) => ' ' + k + '="' + esc(typeof b.fields[k] === 'string' ? b.fields[k] : JSON.stringify(b.fields[k])) + '"').join(''); const kids = b.kids.map(bkOf).filter(Boolean); if (!kids.length) return pad + '<' + b.brick + at + ' />'; return pad + '<' + b.brick + at + '>\n' + kids.map((k) => tagOf(k, ind + 1)).join('\n') + '\n' + pad + '</' + b.brick + '>'; };
    function parseTag(s) { let i = 0; const ws = () => { while (i < s.length && /\s/.test(s[i])) i++; }; const one = () => { ws(); if (s[i] !== '<') throw 0; i++; const nm = /^[A-Za-z_][\w.-]*/.exec(s.slice(i)); if (!nm) throw 0; i += nm[0].length; const b = { brick: nm[0], fields: {}, kids: [] }; for (;;) { ws(); const m = /^([\w-]+)\s*=\s*"([^"]*)"/.exec(s.slice(i)); if (!m) break; i += m[0].length; const raw = unesc(m[2]); b.fields[m[1]] = raw === 'true' ? true : raw === 'false' ? false : lit(raw); } if (s.startsWith('/>', i)) { i += 2; return b; } if (s[i] !== '>') throw 0; i++; for (;;) { ws(); if (s.startsWith('</', i)) { const end = s.indexOf('>', i); if (end < 0 || s.slice(i + 2, end).trim() !== b.brick) throw 0; i = end + 1; return b; } b.kids.push(one()); } }; try { const b = one(); return b; } catch (e) { return null; } }
    const allIn = (b) => b.kids.map(bkOf).filter(Boolean).flatMap((k) => [k].concat(allIn(k)));
    const depthOf = (b) => 1 + Math.max(0, ...b.kids.map(bkOf).filter(Boolean).map(depthOf));
    const needB = (v) => bkOf(v) || { brick: '', fields: {}, kids: [] };
    B('bk_define', 'bricks', 'stack', 'define brick type {name|s|Player} extending {parent|s|} with fields {f|s|hp:number=10, name:text=Bo}', function (th, a) { const n = str(a('name')).trim(); if (!/^[A-Za-z_][\w.-]*$/.test(n)) return; const p = str(a('parent')).trim(); bt(this).set(n, { parent: p && p !== n ? p : '', fields: parseDecl(a('f')) }); });
    B('bk_forget_type', 'bricks', 'stack', 'forget brick type {name|s|Player}', function (th, a) { bt(this).delete(str(a('name'))); });
    B('bk_type_exists', 'bricks', 'bool', 'brick type {name|s|Player} exists?', function (th, a) { return bt(this).has(str(a('name'))); });
    B('bk_types', 'bricks', 'rep', 'all brick types', function () { return A([...bt(this).keys()]); });
    B('bk_type_fields', 'bricks', 'rep', 'fields of brick type {name|s|Player}', function (th, a) { return A(Object.keys(declOf(this, str(a('name'))))); });
    B('bk_type_field_kind', 'bricks', 'rep', 'kind of field {f|s|hp} in brick type {name|s|Player}', function (th, a) { const d = declOf(this, str(a('name')))[str(a('f'))]; return d ? d.kind : ''; });
    B('bk_type_parent', 'bricks', 'rep', 'parent of brick type {name|s|Player}', function (th, a) { const t = bt(this).get(str(a('name'))); return t ? t.parent : ''; });
    B('bk_type_sub', 'bricks', 'bool', 'type {a|s|Boss} is a kind of {b|s|Player}?', function (th, a) { return isA(this, str(a('a')), str(a('b'))); });
    B('bk_new', 'bricks', 'rep', 'new {type|s|Player} brick with {f|s|name=Bo}', function (th, a) { return bkOut(mkBrick(this, str(a('type')), a('f'))); });
    B('bk_get', 'bricks', 'rep', '{f|s|hp} of brick {b|s|}', function (th, a) { const b = needB(a('b')), v = b.fields[str(a('f'))]; return v === undefined ? '' : out(v); });
    B('bk_has', 'bricks', 'bool', 'brick {b|s|} has field {f|s|hp}?', function (th, a) { return Object.prototype.hasOwnProperty.call(needB(a('b')).fields, str(a('f'))); });
    B('bk_set', 'bricks', 'rep', 'brick {b|s|} with {f|s|hp} set to {v|s|5}', function (th, a) { const b = bkOf(a('b')); return b ? bkOut(setField(this, b, a('f'), a('v'))) : str(a('b')); });
    B('bk_set_var', 'bricks', 'stack', 'set field {f|s|hp} of the brick in {var|v} to {v|s|5}', function (th, a) { const b = bkOf(getV(this, th, a('var'))); if (b) setV(this, th, a('var'), bkOut(setField(this, b, a('f'), a('v')))); });
    B('bk_change_var', 'bricks', 'stack', 'change field {f|s|hp} of the brick in {var|v} by {n|n|1}', function (th, a) { const b = bkOf(getV(this, th, a('var'))); if (b) setV(this, th, a('var'), bkOut(setField(this, b, a('f'), num(b.fields[str(a('f'))]) + num(a('n'))))); });
    B('bk_fields', 'bricks', 'rep', 'field names of brick {b|s|}', function (th, a) { return A(Object.keys(needB(a('b')).fields)); });
    B('bk_type', 'bricks', 'rep', 'type of brick {b|s|}', function (th, a) { return needB(a('b')).brick; });
    B('bk_is', 'bricks', 'bool', 'brick {b|s|} is a {t|s|Player}?', function (th, a) { const b = bkOf(a('b')); return !!b && isA(this, b.brick, str(a('t'))); });
    B('bk_valid', 'bricks', 'bool', 'brick {b|s|} fits its type?', function (th, a) { const b = bkOf(a('b')); if (!b || !bt(this).has(b.brick)) return false; const d = declOf(this, b.brick); return Object.keys(d).every((k) => k in b.fields && kindOk(d[k].kind, b.fields[k])) && Object.keys(b.fields).every((k) => k in d); });
    B('bk_add_kid', 'bricks', 'rep', 'brick {b|s|} with the child {k|s|} added', function (th, a) { const b = bkOf(a('b')), k = bkOf(a('k')); if (!b || !k) return str(a('b')); b.kids.push(k); return bkOut(b); });
    B('bk_add_kid_var', 'bricks', 'stack', 'add the child {k|s|} to the brick in {var|v}', function (th, a) { const b = bkOf(getV(this, th, a('var'))), k = bkOf(a('k')); if (b && k) { b.kids.push(k); setV(this, th, a('var'), bkOut(b)); } });
    B('bk_kids', 'bricks', 'rep', 'children of brick {b|s|}', function (th, a) { return A(needB(a('b')).kids); });
    B('bk_kid', 'bricks', 'rep', 'child {i|n|1} of brick {b|s|}', function (th, a) { const k = needB(a('b')).kids[Math.floor(num(a('i'))) - 1]; return k ? bkOut(bkOf(k) || needB('')) : ''; });
    B('bk_kid_count', 'bricks', 'rep', 'number of children of brick {b|s|}', function (th, a) { return needB(a('b')).kids.length; });
    B('bk_kids_of', 'bricks', 'rep', 'children of brick {b|s|} that are a {t|s|Item}', function (th, a) { const t = str(a('t')); return A(needB(a('b')).kids.filter((k) => { const x = bkOf(k); return x && isA(this, x.brick, t); })); });
    B('bk_inside', 'bricks', 'rep', 'every brick inside {b|s|} that is a {t|s|Item}', function (th, a) { const t = str(a('t')); return A(allIn(needB(a('b'))).filter((x) => isA(this, x.brick, t)).map((x) => JSON.parse(bkOut(x)))); });
    B('bk_count_inside', 'bricks', 'rep', 'how many bricks are inside {b|s|} (all levels)', function (th, a) { return allIn(needB(a('b'))).length; });
    B('bk_depth', 'bricks', 'rep', 'depth of brick {b|s|}', function (th, a) { const b = bkOf(a('b')); return b ? depthOf(b) : 0; });
    B('bk_remove_kid', 'bricks', 'rep', 'brick {b|s|} without child number {i|n|1}', function (th, a) { const b = bkOf(a('b')); if (!b) return str(a('b')); b.kids.splice(Math.floor(num(a('i'))) - 1, 1); return bkOut(b); });
    B('bk_to_tag', 'bricks', 'rep', 'show brick {b|s|} as a tag', function (th, a) { const b = bkOf(a('b')); return b ? tagOf(b, 0) : ''; });
    B('bk_from_tag', 'bricks', 'rep', 'brick from the tag {t|s|<Player hp="10" />}', function (th, a) { const b = parseTag(str(a('t'))); return b ? bkOut(b) : ''; });
    B('bk_same', 'bricks', 'bool', 'brick {a|s|} is the same as {b|s|}?', function (th, a) { const x = bkOf(a('a')), y = bkOf(a('b')); return !!x && !!y && bkOut(x) === bkOut(y); });
    B('bk_merge', 'bricks', 'rep', 'brick {b|s|} with fields from {c|s|} copied in', function (th, a) { const b = bkOf(a('b')), c = bkOf(a('c')); if (!b || !c) return str(a('b')); for (const k in c.fields) setField(this, b, k, c.fields[k]); return bkOut(b); });
    const oldLoad = R.prototype.load; R.prototype.load = function () { this._btypes = null; return oldLoad.apply(this, arguments); };
    add('arrays', 'Arrays', 'Blocks for managing arrays.', '[ ]', '#e70000', '#cc0000', 'brackets', 'Data', ARR);
    add('objects', 'Objects', 'Blocks for managing objects.', '{ }', '#e79900', '#d08700', 'braces', 'Data', OBJ);
    add('heaps', 'Heaps', 'Blocks for managing heaps.', '+ +', '#e7e400', '#cfcc00', 'pyramid', 'Data', HEAP);
    add('bricks', 'Bricks', 'Structs as typed tags with children.', '< >', '#1ce700', '#17c400', 'blocks', 'Data', BR);
    add('tuples', 'Tuples', 'Blocks for managing tuples.', '( )', '#00eff3', '#00c4cc', 'parentheses', 'Data', TUP);
    add('vectors', 'Vectors', 'Blocks for working with vectors.', 'x y', '#00a2e7', '#008ed0', 'angle', 'Math', VEC);
    const BAND = { arrays: '#9f0000', objects: '#9f5f00', heaps: '#9f9a00', bricks: '#009f02', tuples: '#00aebb', vectors: '#005d9f' }; BL.EXTS.forEach((e) => { e.band = BAND[e.id]; });
    for (const k in BL.OPS) { if (!BL.OPS[k].parts) BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec); }
    for (const e of BL.EXTS) for (const op of BL.PALETTE[e.id]) if (BL.OPS[op]) BL.OPS[op].ext = e.id;
    BL.H = { add, J, arr, obj, lit, out, at, same, getV, setV, vp, vs, tp, tstr, rn };
})(typeof window !== 'undefined' ? window : globalThis);
