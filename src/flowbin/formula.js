/* Flowbin formulas (Unlicense / CC0): a "formula" column computes a value from the other columns of the same row.
   Example:  {Value} * 2   if({Stage} == "Done", "Shipped", concat("Due in ", daysUntil({Due}), " days"))
   A safe small interpreter (no eval): numbers, text in quotes, {Column} names, + - * / % ^, comparisons, and, or, not, and the functions below. */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    const num = (v) => { if (v === '' || v == null) return 0; const n = Number(v); return isNaN(n) ? 0 : n; };
    const str = (v) => (v == null ? '' : Array.isArray(v) ? v.join(', ') : typeof v === 'boolean' ? (v ? 'true' : 'false') : String(v));
    const days = (a, b) => Math.round((new Date(FB.parseDate(a) + 'T12:00:00') - new Date(FB.parseDate(b) + 'T12:00:00')) / 86400000);
    const FN = {
        if: (c, a, b) => (c ? a : b), and: (...a) => a.every(Boolean), or: (...a) => a.some(Boolean), not: (a) => !a,
        concat: (...a) => a.map(str).join(''), round: (a, d) => { const p = Math.pow(10, d || 0); return Math.round(num(a) * p) / p; }, floor: (a) => Math.floor(num(a)), ceil: (a) => Math.ceil(num(a)), abs: (a) => Math.abs(num(a)),
        min: (...a) => Math.min(...a.map(num)), max: (...a) => Math.max(...a.map(num)), sum: (...a) => a.reduce((s, x) => s + num(x), 0), avg: (...a) => (a.length ? a.reduce((s, x) => s + num(x), 0) / a.length : 0),
        len: (a) => str(a).length, upper: (a) => str(a).toUpperCase(), lower: (a) => str(a).toLowerCase(), trim: (a) => str(a).trim(), contains: (a, b) => str(a).toLowerCase().includes(str(b).toLowerCase()), replace: (a, b, c) => str(a).split(str(b)).join(str(c)),
        empty: (a) => a == null || a === '' || (Array.isArray(a) && !a.length) || a === false, today: () => FB.today(), daysUntil: (d) => (FB.parseDate(d) ? days(d, FB.today()) : ''), daysBetween: (a, b) => (FB.parseDate(a) && FB.parseDate(b) ? days(b, a) : ''),
        formatDate: (d) => { const x = FB.parseDate(d); return x ? new Date(x + 'T12:00:00').toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: 'numeric' }) : ''; }, number: (a) => num(a), text: (a) => str(a), clamp: (a, lo, hi) => Math.min(Math.max(num(a), num(lo)), num(hi)),
        year: (d) => (FB.parseDate(d) ? +FB.parseDate(d).slice(0, 4) : ''), month: (d) => (FB.parseDate(d) ? +FB.parseDate(d).slice(5, 7) : ''), pad: (a, n) => str(a).padStart(num(n), '0')
    };
    function tokenize(src) {
        const t = []; let i = 0;
        while (i < src.length) {
            const c = src[i];
            if (/\s/.test(c)) { i++; continue; }
            if (c === '{') { const j = src.indexOf('}', i); if (j < 0) throw new Error('Missing }'); t.push({ k: 'prop', v: src.slice(i + 1, j).trim() }); i = j + 1; continue; }
            if (c === '"' || c === "'") { let j = i + 1, s = ''; while (j < src.length && src[j] !== c) { if (src[j] === '\\') j++; s += src[j]; j++; } if (j >= src.length) throw new Error('Missing quote'); t.push({ k: 'str', v: s }); i = j + 1; continue; }
            const m = /^(\d+\.?\d*|\.\d+)/.exec(src.slice(i)); if (m) { t.push({ k: 'num', v: parseFloat(m[1]) }); i += m[1].length; continue; }
            const id = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i)); if (id) { t.push({ k: 'id', v: id[0] }); i += id[0].length; continue; }
            const op = /^(==|!=|<=|>=|&&|\|\||[+\-*\/%^<>(),!])/.exec(src.slice(i)); if (op) { t.push({ k: 'op', v: op[1] }); i += op[1].length; continue; }
            throw new Error('Unexpected "' + c + '"');
        }
        return t;
    }
    function parse(src) {
        const t = tokenize(src); let p = 0; const peek = () => t[p], eat = () => t[p++], isOp = (v) => t[p] && t[p].k === 'op' && t[p].v === v;
        const prim = () => {
            const x = eat(); if (!x) throw new Error('Incomplete formula');
            if (x.k === 'num') return { n: 'n', v: x.v }; if (x.k === 'str') return { n: 's', v: x.v }; if (x.k === 'prop') return { n: 'p', v: x.v };
            if (x.k === 'id') { if (isOp('(')) { eat(); const args = []; if (!isOp(')')) { do { args.push(expr()); } while (isOp(',') && eat()); } if (!isOp(')')) throw new Error('Missing )'); eat(); if (!FN[x.v]) throw new Error('Unknown function ' + x.v); return { n: 'f', v: x.v, a: args }; } if (x.v === 'true') return { n: 's', v: true }; if (x.v === 'false') return { n: 's', v: false }; if (x.v === 'prop') throw new Error('Use {Name} for columns'); throw new Error('Unknown word ' + x.v); }
            if (x.k === 'op' && x.v === '(') { const e = expr(); if (!isOp(')')) throw new Error('Missing )'); eat(); return e; }
            if (x.k === 'op' && (x.v === '-' || x.v === '!')) return { n: 'u', v: x.v, a: prim() };
            throw new Error('Unexpected ' + x.v);
        };
        const pow = () => { let a = prim(); while (isOp('^')) { eat(); a = { n: 'b', v: '^', a, b: prim() }; } return a; };
        const bin = (next, ops) => () => { let a = next(); while (peek() && peek().k === 'op' && ops.includes(peek().v)) { const o = eat().v; a = { n: 'b', v: o, a, b: next() }; } return a; };
        const mul = bin(pow, ['*', '/', '%']), add = bin(mul, ['+', '-']), cmp = bin(add, ['<', '>', '<=', '>=']), eq = bin(cmp, ['==', '!=']), and = bin(eq, ['&&']), or = bin(and, ['||']);
        const expr = or; const tree = expr(); if (p < t.length) throw new Error('Unexpected ' + t[p].v); return tree;
    }
    const cache = new Map();
    function run(n, get) {
        switch (n.n) {
            case 'n': case 's': return n.v; case 'p': return get(n.v);
            case 'u': return n.v === '-' ? -num(run(n.a, get)) : !run(n.a, get);
            case 'f': { if (n.v === 'if') return run(n.a[0], get) ? run(n.a[1] || { n: 's', v: '' }, get) : run(n.a[2] || { n: 's', v: '' }, get); return FN[n.v](...n.a.map((x) => run(x, get))); }
            case 'b': { const a = run(n.a, get); if (n.v === '&&') return a && run(n.b, get); if (n.v === '||') return a || run(n.b, get); const b = run(n.b, get);
                switch (n.v) { case '+': return typeof a === 'string' || typeof b === 'string' ? str(a) + str(b) : num(a) + num(b); case '-': return num(a) - num(b); case '*': return num(a) * num(b); case '/': return num(b) === 0 ? '' : num(a) / num(b); case '%': return num(b) === 0 ? '' : num(a) % num(b); case '^': return Math.pow(num(a), num(b));
                    case '==': return str(a).toLowerCase() === str(b).toLowerCase(); case '!=': return str(a).toLowerCase() !== str(b).toLowerCase(); case '<': return a < b || num(a) < num(b) && typeof a !== 'string'; case '>': return a > b || num(a) > num(b) && typeof a !== 'string'; case '<=': return a <= b; case '>=': return a >= b; } }
        }
        return '';
    }
    // the value of a formula column for one row ('' with an error text kept in .error)
    function evaluate(db, prop, row) {
        const src = String(prop.expr || '').trim(); if (!src) return { value: '' };
        try {
            let tree = cache.get(src); if (!tree) { tree = parse(src); if (cache.size > 300) cache.clear(); cache.set(src, tree); }
            const get = (name) => { const p = FB.propBy(db, name); if (!p) throw new Error('No column named ' + name); if (p.type === 'formula') return ''; const v = row.cells[p.id]; return p.type === 'title' ? (row.cells.title || '') : v; };
            let v = run(tree, get); if (typeof v === 'number' && !isFinite(v)) v = ''; if (typeof v === 'number') v = Math.round(v * 1e6) / 1e6;
            return { value: v };
        } catch (e) { return { value: '', error: e.message }; }
    }
    FB.formula = { evaluate, parse, FN: Object.keys(FN) };
    // the value of ANY cell as the app sees it (formula columns are computed)
    // links to rows of another database show as the titles of those rows; a rollup computes from the linked rows
    function linked(db, relProp, row) { const t = FB.get(relProp.db); if (!t || t.type !== 'database') return []; const ids = row.cells[relProp.id] || []; return ids.map((id) => t.rows.find((r) => r.id === id)).filter(Boolean); }
    function rollup(db, prop, row) {
        const rel = db.props.find((p) => p.id === prop.rel); if (!rel) return ''; const t = FB.get(rel.db); if (!t) return ''; const rows = linked(db, rel, row); const tp = t.props.find((p) => p.id === prop.target) || t.props[0];
        const vals = rows.map((r) => (tp.type === 'title' ? r.cells.title : FB.cellVal(t, tp, r))); const nums = vals.map((v) => (v === '' || v == null ? NaN : Number(v))).filter((n) => !isNaN(n)); const r2 = (n) => Math.round(n * 100) / 100;
        switch (prop.fn) { case 'count': return rows.length; case 'sum': return r2(nums.reduce((s, x) => s + x, 0)); case 'avg': return nums.length ? r2(nums.reduce((s, x) => s + x, 0) / nums.length) : ''; case 'min': return nums.length ? Math.min(...nums) : ''; case 'max': return nums.length ? Math.max(...nums) : ''; case 'percent': return rows.length ? Math.round(vals.filter(Boolean).length / rows.length * 100) + '%' : ''; case 'list': return vals.filter((v) => v !== '' && v != null).map((v) => (Array.isArray(v) ? v.join(', ') : String(v))); }
        return '';
    }
    FB.cellVal = (db, prop, row) => { if (prop.type === 'formula') return evaluate(db, prop, row).value; if (prop.type === 'relation') return linked(db, prop, row).map((r) => r.cells.title || 'Untitled'); if (prop.type === 'rollup') return rollup(db, prop, row); return row.cells[prop.id]; };
    FB.linkedRows = linked;
})(typeof window !== 'undefined' ? window : globalThis);
