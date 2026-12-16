/* Tidepool extensions, part two: Scope, Strings, Math+, Colors, Sets, Queues, Dates, Matrices, Random, Easing, Storage and Types.
   Like the first set, values are plain text: arrays/sets/matrices are JSON text, colors are #rrggbb, dates are 2026-12-16T09:30:00. */
(function (global) {
    'use strict';
    const BL = global.TidepoolBlocks, R = global.TidepoolRuntime, U = R.util, num = U.num, str = U.str, bool = U.bool, B = BL.B, H = BL.H;
    const { add, J, arr, obj, lit, out, at, same, getV, setV, vp, vs, tp, rn } = H;
    const pairs = (a) => a.map((x) => (Array.isArray(x) ? x : [x, x]));
    const menu = (k, a) => { BL.MENUS[k] = () => pairs(a); };
    const clampN = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
    const A = (v) => JSON.stringify(v);

    /* ================= Scope: block-scoped variables ================= */
    const sc = (th) => th._scopes || (th._scopes = [new Map()]);
    const sfind = (th, n) => { const s = sc(th); for (let i = s.length - 1; i >= 0; i--) if (s[i].has(n)) return s[i]; return null; };
    const g0 = R.prototype._gen; R.prototype._gen = function (th, block) { th._scopes = null; return g0.call(this, th, block); }; // a script starts again with a clean slate
    B('scope_block', 'scope', 'c', 'scope', function* (th, a, b) { const s = sc(th); s.push(new Map()); try { yield* this.chain(b.subs && b.subs.sub, th); } finally { s.pop(); } });
    B('scope_let', 'scope', 'stack', 'let {name|s|x} be {v|s|0} in this scope', function (th, a) { sc(th)[sc(th).length - 1].set(str(a('name')), a('v')); });
    B('scope_set', 'scope', 'stack', 'set {name|s|x} to {v|s|0}', function (th, a) { const n = str(a('name')), m = sfind(th, n) || sc(th)[sc(th).length - 1]; m.set(n, a('v')); });
    B('scope_change', 'scope', 'stack', 'change {name|s|x} by {n|n|1}', function (th, a) { const n = str(a('name')), m = sfind(th, n) || sc(th)[sc(th).length - 1]; m.set(n, num(m.get(n)) + num(a('n'))); });
    B('scope_forget', 'scope', 'stack', 'forget {name|s|x}', function (th, a) { const m = sfind(th, str(a('name'))); if (m) m.delete(str(a('name'))); });
    B('scope_get', 'scope', 'rep', 'get {name|s|x}', function (th, a) { const n = str(a('name')), m = sfind(th, n); return m ? out(m.get(n)) : ''; });
    B('scope_get_or', 'scope', 'rep', 'get {name|s|x} or {d|s|0} if missing', function (th, a) { const n = str(a('name')), m = sfind(th, n); return m ? out(m.get(n)) : a('d'); });
    B('scope_has', 'scope', 'bool', '{name|s|x} is defined?', function (th, a) { return !!sfind(th, str(a('name'))); });
    B('scope_depth', 'scope', 'rep', 'scope depth', function (th) { return sc(th).length - 1; });
    B('scope_names', 'scope', 'rep', 'names in this scope', function (th) { return A([...sc(th)[sc(th).length - 1].keys()]); });
    B('scope_all', 'scope', 'rep', 'all names you can see', function (th) { return A([...new Set(sc(th).flatMap((m) => [...m.keys()]))]); });
    const SCOPE = ['scope_block', '--', 'scope_let', 'scope_set', 'scope_change', 'scope_forget', '--', 'scope_get', 'scope_get_or', 'scope_has', '--', 'scope_depth', 'scope_names', 'scope_all'];

    /* ================= Strings ================= */
    menu('strcase', [['upper', 'UPPERCASE'], ['lower', 'lowercase'], ['title', 'Title Case'], ['sentence', 'Sentence case'], ['snake', 'snake_case'], ['kebab', 'kebab-case'], ['camel', 'camelCase']]);
    menu('padside', ['left', 'right']);
    const words = (s) => s.replace(/([a-z0-9])([A-Z])/g, '$1 $2').split(/[^A-Za-z0-9]+/).filter(Boolean);
    const rx = (p, f) => { try { return new RegExp(str(p), f || ''); } catch (e) { return null; } };
    B('str_len', 'strings', 'rep', 'length of {s|s|hello}', (th, a) => [...str(a('s'))].length);
    B('str_case', 'strings', 'rep', '{s|s|hello world} as {how|m|upper|strcase}', function (th, a) { const s = str(a('s')), w = words(s).map((x) => x.toLowerCase()); switch (a('how')) { case 'upper': return s.toUpperCase(); case 'lower': return s.toLowerCase(); case 'title': return s.toLowerCase().replace(/(^|\s)\S/g, (m) => m.toUpperCase()); case 'sentence': return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase(); case 'snake': return w.join('_'); case 'kebab': return w.join('-'); default: return w.map((x, i) => (i ? x.charAt(0).toUpperCase() + x.slice(1) : x)).join(''); } });
    B('str_trim', 'strings', 'rep', 'trim spaces from {s|s|  hi  }', (th, a) => str(a('s')).trim());
    B('str_repeat', 'strings', 'rep', 'repeat {s|s|ab} {n|n|3} times', (th, a) => str(a('s')).repeat(clampN(Math.floor(num(a('n'))), 0, 1000)));
    B('str_rev', 'strings', 'rep', 'reverse {s|s|hello}', (th, a) => [...str(a('s'))].reverse().join(''));
    B('str_starts', 'strings', 'bool', '{s|s|hello} starts with {p|s|he}?', (th, a) => str(a('s')).startsWith(str(a('p'))));
    B('str_ends', 'strings', 'bool', '{s|s|hello} ends with {p|s|lo}?', (th, a) => str(a('s')).endsWith(str(a('p'))));
    B('str_find', 'strings', 'rep', 'position of {p|s|l} in {s|s|hello}', (th, a) => str(a('s')).indexOf(str(a('p'))) + 1);
    B('str_sub', 'strings', 'rep', 'letters {from|n|2} to {to|n|4} of {s|s|hello}', (th, a) => [...str(a('s'))].slice(Math.max(0, num(a('from')) - 1), Math.max(0, num(a('to')))).join(''));
    B('str_replace', 'strings', 'rep', 'in {s|s|banana} replace every {a|s|a} with {b|s|o}', (th, a) => str(a('s')).split(str(a('a'))).join(str(a('b'))));
    B('str_pad', 'strings', 'rep', 'pad {s|s|7} on the {side|m|left|padside} to {n|n|3} letters with {c|s|0}', function (th, a) { const s = str(a('s')), n = clampN(num(a('n')), 0, 1000), c = str(a('c')) || ' '; return a('side') === 'right' ? s.padEnd(n, c) : s.padStart(n, c); });
    B('str_count', 'strings', 'rep', 'how many times {p|s|a} is in {s|s|banana}', (th, a) => { const p = str(a('p')); return p ? str(a('s')).split(p).length - 1 : 0; });
    B('str_palin', 'strings', 'bool', '{s|s|Level} is a palindrome?', (th, a) => { const t = str(a('s')).toLowerCase().replace(/[^a-z0-9]/g, ''); return !!t && t === [...t].reverse().join(''); });
    B('str_code', 'strings', 'rep', 'code of the first letter of {s|s|A}', (th, a) => str(a('s')).codePointAt(0) || 0);
    B('str_from', 'strings', 'rep', 'letter with code {n|n|65}', (th, a) => { try { return String.fromCodePoint(clampN(Math.floor(num(a('n'))), 0, 0x10ffff)); } catch (e) { return ''; } });
    B('str_words', 'strings', 'rep', 'number of words in {s|s|one two three}', (th, a) => str(a('s')).split(/\s+/).filter(Boolean).length);
    B('str_slug', 'strings', 'rep', 'make {s|s|Hello World!} safe for a link', (th, a) => str(a('s')).toLowerCase().normalize('NFKD').replace(/[^\w\s-]/g, '').trim().replace(/[\s_-]+/g, '-'));
    B('str_fmt', 'strings', 'rep', 'show {n|n|3.14159} with {d|n|2} decimals', (th, a) => num(a('n')).toFixed(clampN(Math.floor(num(a('d'))), 0, 20)));
    B('str_commas', 'strings', 'rep', 'show {n|n|1234567} with commas', (th, a) => num(a('n')).toLocaleString('en-US'));
    B('str_blank', 'strings', 'bool', '{s|s|} is blank?', (th, a) => !str(a('s')).trim());
    B('str_match', 'strings', 'bool', '{s|s|abc123} matches pattern {p|s|[0-9]+}?', (th, a) => { const r = rx(a('p')); return !!r && r.test(str(a('s'))); });
    B('str_extract', 'strings', 'rep', 'first part of {s|s|abc123} matching {p|s|[0-9]+}', (th, a) => { const r = rx(a('p')), m = r && r.exec(str(a('s'))); return m ? m[0] : ''; });
    B('str_rxrep', 'strings', 'rep', 'in {s|s|a1b22} replace pattern {p|s|[0-9]+} with {b|s|#}', (th, a) => { const r = rx(a('p'), 'g'); return r ? str(a('s')).replace(r, str(a('b'))) : str(a('s')); });
    B('str_all', 'strings', 'rep', 'all parts of {s|s|a1b22} matching {p|s|[0-9]+}', (th, a) => { const r = rx(a('p'), 'g'); return A(r ? (str(a('s')).match(r) || []).map(lit) : []); });
    const STR = ['str_len', 'str_case', 'str_trim', 'str_repeat', 'str_rev', 'str_pad', '--', 'str_starts', 'str_ends', 'str_find', 'str_sub', 'str_count', 'str_words', '--', 'str_replace', 'str_blank', 'str_palin', '--', 'str_code', 'str_from', 'str_slug', 'str_fmt', 'str_commas', '--', 'str_match', 'str_extract', 'str_all', 'str_rxrep'];

    /* ================= Math+ ================= */
    menu('aggop', ['sum', 'average', 'median', 'smallest', 'largest', 'product', 'spread']);
    menu('mconst', [['pi', 'π'], ['tau', 'τ (2π)'], ['e', 'e'], ['phi', 'φ (golden ratio)'], ['sqrt2', '√2']]);
    menu('bitop', ['and', 'or', 'xor', 'shift left', 'shift right']);
    const nums = (v) => arr(v).map(num);
    B('mx_clamp', 'mathx', 'rep', 'keep {v|n|15} between {lo|n|0} and {hi|n|10}', (th, a) => clampN(num(a('v')), Math.min(num(a('lo')), num(a('hi'))), Math.max(num(a('lo')), num(a('hi')))));
    B('mx_lerp', 'mathx', 'rep', 'blend {a|n|0} to {b|n|100} at {t|n|0.25}', (th, a) => num(a('a')) + (num(a('b')) - num(a('a'))) * num(a('t')));
    B('mx_remap', 'mathx', 'rep', 'map {v|n|5} from {a|n|0} - {b|n|10} to {c|n|0} - {d|n|100}', (th, a) => { const d = num(a('b')) - num(a('a')); return d ? num(a('c')) + (num(a('v')) - num(a('a'))) / d * (num(a('d')) - num(a('c'))) : num(a('c')); });
    B('mx_wrap', 'mathx', 'rep', 'wrap {v|n|370} into {lo|n|0} to {hi|n|360}', (th, a) => { const lo = num(a('lo')), w = num(a('hi')) - lo; return w ? lo + ((((num(a('v')) - lo) % w) + w) % w) : lo; });
    B('mx_smooth', 'mathx', 'rep', 'smoothstep of {t|n|0.5}', (th, a) => { const t = clampN(num(a('t')), 0, 1); return t * t * (3 - 2 * t); });
    B('mx_sign', 'mathx', 'rep', 'sign of {n|n|-5}', (th, a) => Math.sign(num(a('n'))));
    B('mx_round', 'mathx', 'rep', 'round {n|n|3.14159} to {d|n|2} decimals', (th, a) => { const k = Math.pow(10, clampN(Math.floor(num(a('d'))), 0, 15)); return Math.round(num(a('n')) * k) / k; });
    B('mx_log', 'mathx', 'rep', 'log base {b|n|2} of {n|n|8}', (th, a) => rn(Math.log(num(a('n'))) / Math.log(num(a('b')))));
    B('mx_hypot', 'mathx', 'rep', 'distance from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}', (th, a) => rn(Math.hypot(num(a('x2')) - num(a('x1')), num(a('y2')) - num(a('y1')))));
    B('mx_angle', 'mathx', 'rep', 'direction from x: {x1|n|0} y: {y1|n|0} to x: {x2|n|3} y: {y2|n|4}', (th, a) => rn(U.wrapDir(90 - Math.atan2(num(a('y2')) - num(a('y1')), num(a('x2')) - num(a('x1'))) * 180 / Math.PI)));
    B('mx_const', 'mathx', 'rep', '{c|m|pi|mconst}', (th, a) => ({ pi: Math.PI, tau: Math.PI * 2, e: Math.E, phi: (1 + Math.sqrt(5)) / 2, sqrt2: Math.SQRT2 })[a('c')] || 0);
    B('mx_gcd', 'mathx', 'rep', 'greatest common divisor of {a|n|12} and {b|n|18}', (th, a) => { let x = Math.abs(Math.floor(num(a('a')))), y = Math.abs(Math.floor(num(a('b')))); while (y) [x, y] = [y, x % y]; return x; });
    B('mx_lcm', 'mathx', 'rep', 'least common multiple of {a|n|4} and {b|n|6}', (th, a) => { let x = Math.abs(Math.floor(num(a('a')))), y = Math.abs(Math.floor(num(a('b')))); const p = x * y; while (y) [x, y] = [y, x % y]; return x ? p / x : 0; });
    B('mx_fact', 'mathx', 'rep', '{n|n|5} factorial', (th, a) => { const n = Math.floor(num(a('n'))); if (n < 0) return 0; let r = 1; for (let i = 2; i <= Math.min(n, 170); i++) r *= i; return n > 170 ? Infinity : r; });
    B('mx_fib', 'mathx', 'rep', 'fibonacci number {n|n|10}', (th, a) => { const n = clampN(Math.floor(num(a('n'))), 0, 1400); let x = 0, y = 1; for (let i = 0; i < n; i++) [x, y] = [y, x + y]; return x; });
    B('mx_prime', 'mathx', 'bool', '{n|n|17} is prime?', (th, a) => { const n = Math.floor(num(a('n'))); if (n < 2) return false; for (let i = 2; i * i <= n; i++) if (n % i === 0) return false; return true; });
    B('mx_even', 'mathx', 'bool', '{n|n|4} is even?', (th, a) => Math.floor(num(a('n'))) % 2 === 0);
    B('mx_digits', 'mathx', 'rep', 'sum of the digits of {n|n|1234}', (th, a) => [...String(Math.abs(Math.floor(num(a('n')))))].reduce((s, d) => s + Number(d), 0));
    B('mx_choose', 'mathx', 'rep', '{n|n|5} choose {k|n|2}', (th, a) => { const n = Math.floor(num(a('n'))), k = Math.floor(num(a('k'))); if (k < 0 || k > n) return 0; let r = 1; for (let i = 1; i <= Math.min(k, n - k); i++) r = r * (n - i + 1) / i; return Math.round(r); });
    B('mx_agg', 'mathx', 'rep', '{op|m|sum|aggop} of the numbers in {arr|s|[1,2,3,4]}', function (th, a) { const l = nums(a('arr')); if (!l.length) return 0; switch (a('op')) { case 'sum': return l.reduce((s, x) => s + x, 0); case 'average': return rn(l.reduce((s, x) => s + x, 0) / l.length); case 'median': { const s = l.slice().sort((x, y) => x - y), m = s.length >> 1; return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2; } case 'smallest': return Math.min(...l); case 'largest': return Math.max(...l); case 'product': return l.reduce((s, x) => s * x, 1); default: return Math.max(...l) - Math.min(...l); } });
    B('mx_base', 'mathx', 'rep', 'write {n|n|255} in base {b|n|2}', (th, a) => Math.floor(num(a('n'))).toString(clampN(Math.floor(num(a('b'))), 2, 36)));
    B('mx_frombase', 'mathx', 'rep', 'read {s|s|ff} in base {b|n|16}', (th, a) => { const v = parseInt(str(a('s')), clampN(Math.floor(num(a('b'))), 2, 36)); return v !== v ? 0 : v; });
    B('mx_bit', 'mathx', 'rep', '{a|n|12} {op|m|and|bitop} {b|n|10}', (th, a) => { const x = Math.floor(num(a('a'))) | 0, y = Math.floor(num(a('b'))) | 0; switch (a('op')) { case 'and': return x & y; case 'or': return x | y; case 'xor': return x ^ y; case 'shift left': return x << (y & 31); default: return x >> (y & 31); } });
    B('mx_pct', 'mathx', 'rep', '{a|n|25} is what percent of {b|n|200}', (th, a) => (num(a('b')) ? rn(num(a('a')) / num(a('b')) * 100) : 0));
    const MATHX = ['mx_const', '--', 'mx_clamp', 'mx_lerp', 'mx_remap', 'mx_wrap', 'mx_smooth', 'mx_sign', 'mx_round', 'mx_pct', '--', 'mx_log', 'mx_hypot', 'mx_angle', '--', 'mx_gcd', 'mx_lcm', 'mx_fact', 'mx_fib', 'mx_choose', 'mx_prime', 'mx_even', 'mx_digits', '--', 'mx_agg', '--', 'mx_base', 'mx_frombase', 'mx_bit'];

    /* ================= Colors ================= */
    const NAMED = { red: '#e53935', orange: '#fb8c00', yellow: '#fdd835', lime: '#7cb342', green: '#43a047', teal: '#00897b', cyan: '#00acc1', blue: '#1e88e5', navy: '#283593', purple: '#8e24aa', pink: '#ec407a', brown: '#6d4c41', white: '#ffffff', gray: '#9e9e9e', black: '#000000' };
    menu('colname', Object.keys(NAMED)); menu('cpart', ['red', 'green', 'blue', 'hue', 'saturation', 'lightness', 'brightness']); menu('cshade', ['lightened', 'darkened', 'more vivid', 'less vivid']);
    const rgbOf = (v) => { let t = str(v).trim().toLowerCase(); if (NAMED[t]) t = NAMED[t]; const m = /^#?([0-9a-f]{6}|[0-9a-f]{3})(?![0-9a-f])/.exec(t); if (!m) return [0, 0, 0]; let h = m[1]; if (h.length === 3) h = h.replace(/./g, '$&$&'); const n = parseInt(h, 16); return [n >> 16 & 255, n >> 8 & 255, n & 255]; };
    const hexOf = (r, g, b) => '#' + [r, g, b].map((x) => clampN(Math.round(x), 0, 255).toString(16).padStart(2, '0')).join('');
    const toHsl = (r, g, b) => { r /= 255; g /= 255; b /= 255; const mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, d = mx - mn; let h = 0, s = 0; if (d) { s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); h = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; } return [h, s * 100, l * 100]; };
    const fromHsl = (h, s, l) => { h = ((h % 360) + 360) % 360; s = clampN(s, 0, 100) / 100; l = clampN(l, 0, 100) / 100; const k = (n) => (n + h / 30) % 12, f = (n) => l - s * Math.min(l, 1 - l) * Math.max(-1, Math.min(k(n) - 3, 9 - k(n), 1)); return hexOf(f(0) * 255, f(8) * 255, f(4) * 255); };
    const lumOf = (c) => (0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]) / 255;
    B('col_rgb', 'colors', 'rep', 'color red {r|n|255} green {g|n|120} blue {b|n|0}', (th, a) => hexOf(num(a('r')), num(a('g')), num(a('b'))));
    B('col_hsl', 'colors', 'rep', 'color hue {h|n|200} saturation {s|n|80} lightness {l|n|50}', (th, a) => fromHsl(num(a('h')), num(a('s')), num(a('l'))));
    B('col_named', 'colors', 'rep', '{n|m|red|colname} color', (th, a) => NAMED[a('n')] || '#000000');
    B('col_part', 'colors', 'rep', '{p|m|red|cpart} of {c|c|#ff7a45}', (th, a) => { const c = rgbOf(a('c')), h = toHsl(c[0], c[1], c[2]); switch (a('p')) { case 'red': return c[0]; case 'green': return c[1]; case 'blue': return c[2]; case 'hue': return Math.round(h[0]); case 'saturation': return Math.round(h[1]); case 'lightness': return Math.round(h[2]); default: return Math.round(Math.max(...c) / 2.55); } });
    B('col_mix', 'colors', 'rep', 'mix {a|c|#ff0000} with {b|c|#0000ff} {t|n|50} % toward the second', (th, a) => { const x = rgbOf(a('a')), y = rgbOf(a('b')), t = clampN(num(a('t')) / 100, 0, 1); return hexOf(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t); });
    B('col_shade', 'colors', 'rep', '{c|c|#1e88e5} {how|m|lightened|cshade} by {n|n|20} %', (th, a) => { const c = rgbOf(a('c')), h = toHsl(c[0], c[1], c[2]), n = num(a('n')); switch (a('how')) { case 'lightened': return fromHsl(h[0], h[1], h[2] + n); case 'darkened': return fromHsl(h[0], h[1], h[2] - n); case 'more vivid': return fromHsl(h[0], h[1] + n, h[2]); default: return fromHsl(h[0], h[1] - n, h[2]); } });
    B('col_inv', 'colors', 'rep', 'invert {c|c|#1e88e5}', (th, a) => { const c = rgbOf(a('c')); return hexOf(255 - c[0], 255 - c[1], 255 - c[2]); });
    B('col_comp', 'colors', 'rep', 'opposite of {c|c|#1e88e5} on the color wheel', (th, a) => { const c = rgbOf(a('c')), h = toHsl(c[0], c[1], c[2]); return fromHsl(h[0] + 180, h[1], h[2]); });
    B('col_gray', 'colors', 'rep', 'gray version of {c|c|#1e88e5}', (th, a) => { const c = rgbOf(a('c')), y = lumOf(c) * 255; return hexOf(y, y, y); });
    B('col_text', 'colors', 'rep', 'readable text color for {c|c|#1e88e5}', (th, a) => (lumOf(rgbOf(a('c'))) > 0.55 ? '#000000' : '#ffffff'));
    B('col_dark', 'colors', 'bool', '{c|c|#1e88e5} is dark?', (th, a) => lumOf(rgbOf(a('c'))) < 0.5);
    B('col_dist', 'colors', 'rep', 'difference between {a|c|#ff0000} and {b|c|#ff8800}', (th, a) => { const x = rgbOf(a('a')), y = rgbOf(a('b')); return Math.round(Math.hypot(x[0] - y[0], x[1] - y[1], x[2] - y[2]) / 4.42); });
    B('col_rand', 'colors', 'rep', 'random color', function () { return fromHsl(Math.random() * 360, 60 + Math.random() * 30, 45 + Math.random() * 15); });
    B('col_ramp', 'colors', 'rep', 'color {i|n|2} of {n|n|5} from {a|c|#ff0000} to {b|c|#0000ff}', (th, a) => { const x = rgbOf(a('a')), y = rgbOf(a('b')), n = Math.max(2, Math.floor(num(a('n')))), t = clampN((num(a('i')) - 1) / (n - 1), 0, 1); return hexOf(x[0] + (y[0] - x[0]) * t, x[1] + (y[1] - x[1]) * t, x[2] + (y[2] - x[2]) * t); });
    B('col_bg', 'colors', 'stack', 'paint the whole stage {c|c|#e0f7ff} (on the pen layer)', function (th, a) { const p = this.pen; p.save(); p.fillStyle = hexOf(...rgbOf(a('c'))); p.fillRect(0, 0, R.W, R.H); p.restore(); this._redraw = true; });
    const COLORS = ['col_named', 'col_rgb', 'col_hsl', 'col_rand', 'col_ramp', '--', 'col_part', 'col_mix', 'col_shade', 'col_inv', 'col_comp', 'col_gray', '--', 'col_text', 'col_dark', 'col_dist', '--', 'col_bg'];

    /* ================= Sets ================= */
    const uniq = (l) => { const seen = new Set(), o = []; l.forEach((x) => { const k = JSON.stringify(x); if (!seen.has(k)) { seen.add(k); o.push(x); } }); return o; };
    const sset = (v) => uniq(arr(v));
    const has = (l, x) => l.some((y) => JSON.stringify(y) === JSON.stringify(x));
    B('set_empty', 'sets', 'rep', 'empty set', () => '[]');
    B('set_of', 'sets', 'rep', 'set from the array {arr|s|[1,2,2,3]}', (th, a) => A(sset(a('arr'))));
    B('set_add', 'sets', 'rep', '{s|s|[1,2]} with {x|s|3} added', (th, a) => A(uniq(sset(a('s')).concat([lit(a('x'))]))));
    B('set_del', 'sets', 'rep', '{s|s|[1,2]} without {x|s|2}', (th, a) => { const x = lit(a('x')); return A(sset(a('s')).filter((y) => JSON.stringify(y) !== JSON.stringify(x))); });
    B('set_has', 'sets', 'bool', '{s|s|[1,2]} has {x|s|2}?', (th, a) => has(sset(a('s')), lit(a('x'))));
    B('set_size', 'sets', 'rep', 'size of set {s|s|[1,2]}', (th, a) => sset(a('s')).length);
    B('set_union', 'sets', 'rep', '{a|s|[1,2]} union {b|s|[2,3]}', (th, a) => A(uniq(sset(a('a')).concat(sset(a('b'))))));
    B('set_inter', 'sets', 'rep', '{a|s|[1,2]} intersect {b|s|[2,3]}', (th, a) => { const y = sset(a('b')); return A(sset(a('a')).filter((x) => has(y, x))); });
    B('set_diff', 'sets', 'rep', '{a|s|[1,2]} minus {b|s|[2,3]}', (th, a) => { const y = sset(a('b')); return A(sset(a('a')).filter((x) => !has(y, x))); });
    B('set_xor', 'sets', 'rep', 'in only one of {a|s|[1,2]} and {b|s|[2,3]}', (th, a) => { const x = sset(a('a')), y = sset(a('b')); return A(x.filter((v) => !has(y, v)).concat(y.filter((v) => !has(x, v)))); });
    B('set_sub', 'sets', 'bool', '{a|s|[1]} is inside {b|s|[1,2]}?', (th, a) => { const y = sset(a('b')); return sset(a('a')).every((x) => has(y, x)); });
    B('set_eq', 'sets', 'bool', '{a|s|[1,2]} has the same items as {b|s|[2,1]}?', (th, a) => { const x = sset(a('a')), y = sset(a('b')); return x.length === y.length && x.every((v) => has(y, v)); });
    B('set_add_var', 'sets', 'stack', 'add {x|s|3} to the set in {var|v}', function (th, a) { setV(this, th, a('var'), A(uniq(sset(getV(this, th, a('var'))).concat([lit(a('x'))])))); });
    B('set_del_var', 'sets', 'stack', 'remove {x|s|3} from the set in {var|v}', function (th, a) { const x = lit(a('x')); setV(this, th, a('var'), A(sset(getV(this, th, a('var'))).filter((y) => JSON.stringify(y) !== JSON.stringify(x)))); });
    const SETS = ['set_empty', 'set_of', '--', 'set_add', 'set_del', 'set_has', 'set_size', '--', 'set_union', 'set_inter', 'set_diff', 'set_xor', 'set_sub', 'set_eq', '--', 'set_add_var', 'set_del_var'];

    /* ================= Queues and stacks (they live in variables) ================= */
    const qv = (rt, th, n) => arr(getV(rt, th, n)), qs = (rt, th, n, l) => setV(rt, th, n, A(l));
    B('q_new', 'queues', 'stack', 'make {var|v} an empty line', function (th, a) { qs(this, th, a('var'), []); });
    B('q_in', 'queues', 'stack', 'add {x|s|thing} to the back of the line in {var|v}', function (th, a) { const l = qv(this, th, a('var')); l.push(lit(a('x'))); qs(this, th, a('var'), l); });
    B('q_cut', 'queues', 'stack', 'add {x|s|thing} to the front of the line in {var|v}', function (th, a) { const l = qv(this, th, a('var')); l.unshift(lit(a('x'))); qs(this, th, a('var'), l); });
    B('q_out', 'queues', 'rep', 'take from the front of the line in {var|v}', function (th, a) { const l = qv(this, th, a('var')); if (!l.length) return ''; const x = l.shift(); qs(this, th, a('var'), l); return out(x); });
    B('q_back', 'queues', 'rep', 'take from the back of the line in {var|v}', function (th, a) { const l = qv(this, th, a('var')); if (!l.length) return ''; const x = l.pop(); qs(this, th, a('var'), l); return out(x); });
    B('q_peek', 'queues', 'rep', 'who is at the front of the line in {var|v}', function (th, a) { const l = qv(this, th, a('var')); return l.length ? out(l[0]) : ''; });
    B('q_rot', 'queues', 'stack', 'send the front of the line in {var|v} to the back', function (th, a) { const l = qv(this, th, a('var')); if (l.length) l.push(l.shift()); qs(this, th, a('var'), l); });
    B('q_size', 'queues', 'rep', 'length of the line in {var|v}', function (th, a) { return qv(this, th, a('var')).length; });
    B('q_empty', 'queues', 'bool', 'line in {var|v} is empty?', function (th, a) { return qv(this, th, a('var')).length === 0; });
    B('stk_push', 'queues', 'stack', 'push {x|s|thing} onto the pile in {var|v}', function (th, a) { const l = qv(this, th, a('var')); l.push(lit(a('x'))); qs(this, th, a('var'), l); });
    B('stk_pop', 'queues', 'rep', 'pop the top of the pile in {var|v}', function (th, a) { const l = qv(this, th, a('var')); if (!l.length) return ''; const x = l.pop(); qs(this, th, a('var'), l); return out(x); });
    B('stk_top', 'queues', 'rep', 'top of the pile in {var|v}', function (th, a) { const l = qv(this, th, a('var')); return l.length ? out(l[l.length - 1]) : ''; });
    const QUEUES = ['q_new', 'q_in', 'q_cut', 'q_out', 'q_back', 'q_peek', 'q_rot', 'q_size', 'q_empty', '--', 'stk_push', 'stk_pop', 'stk_top'];

    /* ================= Dates (local time, written 2026-12-16T09:30:00) ================= */
    menu('dunit', ['seconds', 'minutes', 'hours', 'days', 'weeks', 'months', 'years']); menu('dpart', ['year', 'month', 'day', 'hour', 'minute', 'second', 'weekday', 'day of the year']);
    const p2 = (n) => String(n).padStart(2, '0');
    const dstr = (d) => d.getFullYear() + '-' + p2(d.getMonth() + 1) + '-' + p2(d.getDate()) + 'T' + p2(d.getHours()) + ':' + p2(d.getMinutes()) + ':' + p2(d.getSeconds());
    const dget = (v) => { const s = str(v).trim(); const d = new Date(/^\d{4}-\d{2}-\d{2}$/.test(s) ? s + 'T00:00:00' : s); return isNaN(d) ? null : d; };
    const DAYS = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'], MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    B('dt_now', 'dates', 'rep', 'right now', () => dstr(new Date()));
    B('dt_new', 'dates', 'rep', 'date year {y|n|2026} month {m|n|12} day {d|n|16}', (th, a) => dstr(new Date(num(a('y')), num(a('m')) - 1, num(a('d')))));
    B('dt_part', 'dates', 'rep', '{p|m|year|dpart} of {d|s|2026-12-16T09:30:00}', (th, a) => { const d = dget(a('d')); if (!d) return ''; switch (a('p')) { case 'year': return d.getFullYear(); case 'month': return d.getMonth() + 1; case 'day': return d.getDate(); case 'hour': return d.getHours(); case 'minute': return d.getMinutes(); case 'second': return d.getSeconds(); case 'weekday': return DAYS[d.getDay()]; default: return Math.round((d - new Date(d.getFullYear(), 0, 0)) / 864e5); } });
    B('dt_month_name', 'dates', 'rep', 'name of month {m|n|12}', (th, a) => MONTHS[((Math.floor(num(a('m'))) - 1) % 12 + 12) % 12]);
    B('dt_add', 'dates', 'rep', 'add {n|n|1} {u|m|days|dunit} to {d|s|2026-12-16T09:30:00}', (th, a) => { const d = dget(a('d')); if (!d) return ''; const n = Math.floor(num(a('n'))); switch (a('u')) { case 'seconds': d.setSeconds(d.getSeconds() + n); break; case 'minutes': d.setMinutes(d.getMinutes() + n); break; case 'hours': d.setHours(d.getHours() + n); break; case 'days': d.setDate(d.getDate() + n); break; case 'weeks': d.setDate(d.getDate() + 7 * n); break; case 'months': d.setMonth(d.getMonth() + n); break; default: d.setFullYear(d.getFullYear() + n); } return dstr(d); });
    B('dt_between', 'dates', 'rep', '{u|m|days|dunit} from {a|s|2026-12-16} to {b|s|2026-12-25}', (th, a) => { const x = dget(a('a')), y = dget(a('b')); if (!x || !y) return 0; const ms = y - x, k = { seconds: 1e3, minutes: 6e4, hours: 36e5, days: 864e5, weeks: 6048e5, months: 2629800000, years: 31557600000 }[a('u')] || 864e5; return Math.trunc(ms / k); });
    B('dt_fmt', 'dates', 'rep', 'write {d|s|2026-12-16T09:30:00} as {f|s|DD/MM/YYYY HH:mm}', (th, a) => { const d = dget(a('d')); if (!d) return ''; return str(a('f')).replace(/YYYY|MMMM|MMM|MM|DDDD|DDD|DD|HH|mm|ss/g, (t) => ({ YYYY: d.getFullYear(), MMMM: MONTHS[d.getMonth()], MMM: MONTHS[d.getMonth()].slice(0, 3), MM: p2(d.getMonth() + 1), DDDD: DAYS[d.getDay()], DDD: DAYS[d.getDay()].slice(0, 3), DD: p2(d.getDate()), HH: p2(d.getHours()), mm: p2(d.getMinutes()), ss: p2(d.getSeconds()) })[t]); });
    B('dt_ts', 'dates', 'rep', 'seconds since 1970 for {d|s|2026-12-16T09:30:00}', (th, a) => { const d = dget(a('d')); return d ? Math.floor(d / 1000) : 0; });
    B('dt_from_ts', 'dates', 'rep', 'date for {n|n|1800000000} seconds since 1970', (th, a) => dstr(new Date(num(a('n')) * 1000)));
    B('dt_leap', 'dates', 'bool', '{y|n|2028} is a leap year?', (th, a) => { const y = Math.floor(num(a('y'))); return (y % 4 === 0 && y % 100 !== 0) || y % 400 === 0; });
    B('dt_dim', 'dates', 'rep', 'days in month {m|n|2} of {y|n|2028}', (th, a) => new Date(Math.floor(num(a('y'))), Math.floor(num(a('m'))), 0).getDate());
    B('dt_before', 'dates', 'bool', '{a|s|2026-12-16} is before {b|s|2026-12-25}?', (th, a) => { const x = dget(a('a')), y = dget(a('b')); return !!x && !!y && x < y; });
    B('dt_valid', 'dates', 'bool', '{d|s|2026-12-16} is a real date?', (th, a) => !!dget(a('d')));
    const DATES = ['dt_now', 'dt_new', 'dt_part', 'dt_month_name', '--', 'dt_add', 'dt_between', 'dt_before', '--', 'dt_fmt', 'dt_ts', 'dt_from_ts', '--', 'dt_leap', 'dt_dim', 'dt_valid'];

    /* ================= Matrices (JSON rows, like [[1,2],[3,4]]) ================= */
    const mat = (v) => { const m = arr(v); return m.every(Array.isArray) ? m.map((r) => r.map(num)) : []; };
    const dims = (m) => [m.length, m.length ? m[0].length : 0];
    const mmul = (x, y) => (dims(x)[1] === dims(y)[0] ? x.map((r) => y[0].map((_, j) => rn(r.reduce((s, v, k) => s + v * y[k][j], 0)))) : []);
    function det(m) { const n = m.length; if (!n || m.some((r) => r.length !== n)) return 0; const a = m.map((r) => r.slice()); let d = 1; for (let i = 0; i < n; i++) { let p = i; for (let r = i + 1; r < n; r++) if (Math.abs(a[r][i]) > Math.abs(a[p][i])) p = r; if (Math.abs(a[p][i]) < 1e-12) return 0; if (p !== i) { [a[p], a[i]] = [a[i], a[p]]; d = -d; } d *= a[i][i]; for (let r = i + 1; r < n; r++) { const f = a[r][i] / a[i][i]; for (let c = i; c < n; c++) a[r][c] -= f * a[i][c]; } } return rn(d); }
    function inverse(m) { const n = m.length; if (!n || m.some((r) => r.length !== n)) return []; const a = m.map((r, i) => r.concat(Array.from({ length: n }, (_, j) => (i === j ? 1 : 0)))); for (let i = 0; i < n; i++) { let p = i; for (let r = i + 1; r < n; r++) if (Math.abs(a[r][i]) > Math.abs(a[p][i])) p = r; if (Math.abs(a[p][i]) < 1e-12) return []; [a[p], a[i]] = [a[i], a[p]]; const d = a[i][i]; for (let c = 0; c < 2 * n; c++) a[i][c] /= d; for (let r = 0; r < n; r++) if (r !== i) { const f = a[r][i]; for (let c = 0; c < 2 * n; c++) a[r][c] -= f * a[i][c]; } } return a.map((r) => r.slice(n).map(rn)); }
    B('mt_id', 'matrices', 'rep', 'identity matrix of size {n|n|3}', (th, a) => { const n = clampN(Math.floor(num(a('n'))), 1, 60); return A(Array.from({ length: n }, (_, i) => Array.from({ length: n }, (_, j) => (i === j ? 1 : 0)))); });
    B('mt_fill', 'matrices', 'rep', 'matrix with {r|n|2} rows and {c|n|3} columns of {v|n|0}', (th, a) => A(Array.from({ length: clampN(Math.floor(num(a('r'))), 1, 60) }, () => Array(clampN(Math.floor(num(a('c'))), 1, 60)).fill(num(a('v'))))));
    B('mt_size', 'matrices', 'rep', '{k|m|rows|mtdim} of {m|s|[[1,2],[3,4]]}', (th, a) => dims(mat(a('m')))[a('k') === 'rows' ? 0 : 1]);
    menu('mtdim', ['rows', 'columns']);
    B('mt_get', 'matrices', 'rep', 'entry at row {r|n|1} column {c|n|2} of {m|s|[[1,2],[3,4]]}', (th, a) => { const m = mat(a('m')), r = m[Math.floor(num(a('r'))) - 1]; return r && r[Math.floor(num(a('c'))) - 1] !== undefined ? r[Math.floor(num(a('c'))) - 1] : ''; });
    B('mt_set', 'matrices', 'rep', '{m|s|[[1,2],[3,4]]} with row {r|n|1} column {c|n|1} set to {v|n|9}', (th, a) => { const m = mat(a('m')), r = Math.floor(num(a('r'))) - 1, c = Math.floor(num(a('c'))) - 1; if (m[r] && c >= 0 && c < m[r].length) m[r][c] = num(a('v')); return A(m); });
    B('mt_row', 'matrices', 'rep', 'row {r|n|1} of {m|s|[[1,2],[3,4]]}', (th, a) => A(mat(a('m'))[Math.floor(num(a('r'))) - 1] || []));
    B('mt_col', 'matrices', 'rep', 'column {c|n|1} of {m|s|[[1,2],[3,4]]}', (th, a) => A(mat(a('m')).map((r) => r[Math.floor(num(a('c'))) - 1]).filter((x) => x !== undefined)));
    B('mt_t', 'matrices', 'rep', 'transpose of {m|s|[[1,2],[3,4]]}', (th, a) => { const m = mat(a('m')); return A(m.length ? m[0].map((_, j) => m.map((r) => r[j])) : []); });
    B('mt_add', 'matrices', 'rep', '{a|s|[[1,2],[3,4]]} + {b|s|[[1,1],[1,1]]}', (th, a) => { const x = mat(a('a')), y = mat(a('b')); return A(x.length === y.length && x.every((r, i) => r.length === y[i].length) ? x.map((r, i) => r.map((v, j) => rn(v + y[i][j]))) : []); });
    B('mt_mul', 'matrices', 'rep', '{a|s|[[1,2],[3,4]]} × {b|s|[[1,0],[0,1]]}', (th, a) => A(mmul(mat(a('a')), mat(a('b')))));
    B('mt_scale', 'matrices', 'rep', '{m|s|[[1,2],[3,4]]} times {k|n|2}', (th, a) => A(mat(a('m')).map((r) => r.map((v) => rn(v * num(a('k')))))));
    B('mt_det', 'matrices', 'rep', 'determinant of {m|s|[[1,2],[3,4]]}', (th, a) => det(mat(a('m'))));
    B('mt_inv', 'matrices', 'rep', 'inverse of {m|s|[[1,2],[3,4]]}', (th, a) => A(inverse(mat(a('m')))));
    B('mt_rot', 'matrices', 'rep', 'rotation matrix for {deg|n|90} degrees', (th, a) => { const r = num(a('deg')) * Math.PI / 180; return A([[rn(Math.cos(r)), rn(-Math.sin(r))], [rn(Math.sin(r)), rn(Math.cos(r))]]); });
    B('mt_apply', 'matrices', 'rep', 'apply {m|s|[[0,-1],[1,0]]} to the vector {v|s|<1, 0>}', (th, a) => { const m = mat(a('m')), p = vp(a('v')); if (m.length < 2 || m[0].length < 2) return vs(0, 0); return vs(m[0][0] * p[0] + m[0][1] * p[1], m[1][0] * p[0] + m[1][1] * p[1]); });
    const MATRICES = ['mt_id', 'mt_fill', 'mt_rot', '--', 'mt_size', 'mt_get', 'mt_set', 'mt_row', 'mt_col', '--', 'mt_t', 'mt_add', 'mt_mul', 'mt_scale', 'mt_det', 'mt_inv', 'mt_apply'];

    /* ================= Random (can be repeated with a seed) ================= */
    const rnd = (rt) => (rt._rng ? rt._rng() : Math.random());
    const mulberry = (seed) => { let a = seed >>> 0; return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ t >>> 15, t | 1); t ^= t + Math.imul(t ^ t >>> 7, t | 61); return ((t ^ t >>> 14) >>> 0) / 4294967296; }; };
    B('rn_seed', 'random', 'stack', 'set the random seed to {n|n|42}', function (th, a) { this._rng = mulberry(Math.floor(num(a('n')))); });
    B('rn_unseed', 'random', 'stack', 'use unpredictable random numbers again', function () { this._rng = null; });
    B('rn_f', 'random', 'rep', 'random fraction', function () { return rnd(this); });
    B('rn_int', 'random', 'rep', 'random whole number from {a|n|1} to {b|n|6}', function (th, a) { const x = Math.ceil(Math.min(num(a('a')), num(a('b')))), y = Math.floor(Math.max(num(a('a')), num(a('b')))); return x + Math.floor(rnd(this) * (y - x + 1)); });
    B('rn_gauss', 'random', 'rep', 'bell-curve random with average {m|n|0} spread {s|n|1}', function (th, a) { const u = 1 - rnd(this), v = rnd(this); return rn(num(a('m')) + num(a('s')) * Math.sqrt(-2 * Math.log(u)) * Math.cos(2 * Math.PI * v)); });
    B('rn_pick', 'random', 'rep', 'random item of {arr|s|[1,2,3]}', function (th, a) { const l = arr(a('arr')); return l.length ? out(l[Math.floor(rnd(this) * l.length)]) : ''; });
    B('rn_shuffle', 'random', 'rep', 'shuffled {arr|s|[1,2,3,4]}', function (th, a) { const l = arr(a('arr')); for (let i = l.length - 1; i > 0; i--) { const j = Math.floor(rnd(this) * (i + 1)); [l[i], l[j]] = [l[j], l[i]]; } return A(l); });
    B('rn_chance', 'random', 'bool', '{p|n|25} % chance', function (th, a) { return rnd(this) * 100 < num(a('p')); });
    B('rn_weighted', 'random', 'rep', 'pick from {items|s|["a","b"]} with weights {w|s|[1,3]}', function (th, a) { const it = arr(a('items')), w = nums(a('w')); const tot = it.reduce((s, _, i) => s + Math.max(0, w[i] || 0), 0); if (!it.length || !tot) return ''; let r = rnd(this) * tot; for (let i = 0; i < it.length; i++) { r -= Math.max(0, w[i] || 0); if (r < 0) return out(it[i]); } return out(it[it.length - 1]); });
    B('rn_dice', 'random', 'rep', 'roll {n|n|2} dice with {s|n|6} sides', function (th, a) { let t = 0; for (let i = 0; i < clampN(Math.floor(num(a('n'))), 0, 1000); i++) t += 1 + Math.floor(rnd(this) * Math.max(1, Math.floor(num(a('s'))))); return t; });
    B('rn_id', 'random', 'rep', 'random id with {n|n|8} letters and digits', function (th, a) { const cs = 'abcdefghijklmnopqrstuvwxyz0123456789'; let s = ''; for (let i = 0; i < clampN(Math.floor(num(a('n'))), 0, 200); i++) s += cs[Math.floor(rnd(this) * cs.length)]; return s; });
    const RANDOM = ['rn_seed', 'rn_unseed', '--', 'rn_f', 'rn_int', 'rn_gauss', 'rn_dice', '--', 'rn_chance', 'rn_pick', 'rn_weighted', 'rn_shuffle', 'rn_id'];

    /* ================= Easing: smooth movement and in-between values ================= */
    const EASE = { linear: (t) => t, 'ease in': (t) => t * t, 'ease out': (t) => 1 - (1 - t) * (1 - t), 'ease in out': (t) => (t < .5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2), 'cubic in': (t) => t * t * t, 'cubic out': (t) => 1 - Math.pow(1 - t, 3), 'sine in out': (t) => -(Math.cos(Math.PI * t) - 1) / 2, 'expo out': (t) => (t === 1 ? 1 : 1 - Math.pow(2, -10 * t)), 'back out': (t) => { const c = 1.70158; return 1 + (c + 1) * Math.pow(t - 1, 3) + c * Math.pow(t - 1, 2); }, bounce: (t) => { const n = 7.5625, d = 2.75; if (t < 1 / d) return n * t * t; if (t < 2 / d) return n * (t -= 1.5 / d) * t + .75; if (t < 2.5 / d) return n * (t -= 2.25 / d) * t + .9375; return n * (t -= 2.625 / d) * t + .984375; }, elastic: (t) => (t === 0 || t === 1 ? t : Math.pow(2, -10 * t) * Math.sin((t * 10 - .75) * (2 * Math.PI) / 3) + 1) };
    menu('ease', Object.keys(EASE));
    const ez = (n, t) => (EASE[n] || EASE.linear)(clampN(t, 0, 1));
    function* tween(rt, th, secs, fn) { const t0 = performance.now(), ms = Math.max(0, secs) * 1000; if (ms < 1) { fn(1); return; } for (;;) { const k = Math.min(1, (performance.now() - t0) / ms); fn(k); if (k >= 1) return; yield* rt.tickYield(th); if (th.dead) return; } }
    B('ez_val', 'easing', 'rep', 'ease {t|n|0.5} (0 to 1) with {f|m|ease in|ease}', (th, a) => rn(ez(a('f'), num(a('t')))));
    B('ez_between', 'easing', 'rep', 'value from {a|n|0} to {b|n|100} at {t|n|0.5} with {f|m|ease out|ease}', (th, a) => rn(num(a('a')) + (num(a('b')) - num(a('a'))) * ez(a('f'), num(a('t')))));
    B('ez_glide', 'easing', 'stack', 'glide to x: {x|n|0} y: {y|n|0} in {s|n|1} secs with {f|m|ease in out|ease}', function* (th, a) { const t = th.t, x0 = t.x, y0 = t.y, x = num(a('x')), y = num(a('y')), f = a('f'); yield* tween(this, th, num(a('s')), (k) => { const e = ez(f, k); this.moveTo(t, x0 + (x - x0) * e, y0 + (y - y0) * e); }); });
    B('ez_size', 'easing', 'stack', 'grow to {n|n|150} % in {s|n|1} secs with {f|m|back out|ease}', function* (th, a) { const t = th.t, s0 = t.size, n = clampN(num(a('n')), 5, 540), f = a('f'); yield* tween(this, th, num(a('s')), (k) => { t.size = s0 + (n - s0) * ez(f, k); this._redraw = true; }); });
    B('ez_turn', 'easing', 'stack', 'turn to direction {d|n|180} in {s|n|1} secs with {f|m|ease in out|ease}', function* (th, a) { const t = th.t, d0 = t.dir, delta = ((num(a('d')) - d0 + 540) % 360) - 180, f = a('f'); yield* tween(this, th, num(a('s')), (k) => { t.dir = U.wrapDir(d0 + delta * ez(f, k)); this._redraw = true; }); });
    B('ez_fade', 'easing', 'stack', 'fade to {n|n|0} % visible in {s|n|1} secs with {f|m|linear|ease}', function* (th, a) { const t = th.t; t._fx = t._fx || {}; const g0 = num(t._fx.ghost), g1 = 100 - clampN(num(a('n')), 0, 100), f = a('f'); yield* tween(this, th, num(a('s')), (k) => { t._fx.ghost = g0 + (g1 - g0) * ez(f, k); this._redraw = true; }); });
    const EASING = ['ez_val', 'ez_between', '--', 'ez_glide', 'ez_size', 'ez_turn', 'ez_fade'];

    /* ================= Storage: keep values between visits (saved in this browser) ================= */
    const sk = (rt, k) => 'tidepool_data:' + (rt.proj && rt.proj.name || '') + ':' + str(k);
    const ls = { get: (k) => { try { return localStorage.getItem(k); } catch (e) { return null; } }, set: (k, v) => { try { localStorage.setItem(k, v); } catch (e) { } }, del: (k) => { try { localStorage.removeItem(k); } catch (e) { } } };
    const mine = (rt) => { const p = 'tidepool_data:' + (rt.proj && rt.proj.name || '') + ':', o = []; try { for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (k.startsWith(p)) o.push(k.slice(p.length)); } } catch (e) { } return o; };
    B('sv_save', 'storage', 'stack', 'save {v|s|hello} as {k|s|greeting}', function (th, a) { ls.set(sk(this, a('k')), str(out(a('v')))); });
    B('sv_load', 'storage', 'rep', 'saved value of {k|s|greeting}', function (th, a) { const v = ls.get(sk(this, a('k'))); return v == null ? '' : v; });
    B('sv_load_or', 'storage', 'rep', 'saved value of {k|s|greeting} or {d|s|none}', function (th, a) { const v = ls.get(sk(this, a('k'))); return v == null ? a('d') : v; });
    B('sv_has', 'storage', 'bool', '{k|s|greeting} is saved?', function (th, a) { return ls.get(sk(this, a('k'))) != null; });
    B('sv_del', 'storage', 'stack', 'forget the saved {k|s|greeting}', function (th, a) { ls.del(sk(this, a('k'))); });
    B('sv_keys', 'storage', 'rep', 'all saved names', function () { return A(mine(this)); });
    B('sv_clear', 'storage', 'stack', 'forget everything saved by this project', function () { mine(this).forEach((k) => ls.del(sk(this, k))); });
    const STORAGE = ['sv_save', 'sv_load', 'sv_load_or', 'sv_has', 'sv_del', '--', 'sv_keys', 'sv_clear'];

    /* ================= Types: what kind of value is this, and conversions ================= */
    menu('totype', ['number', 'text', 'true or false', 'array', 'object']);
    const kindOf = (v) => { if (typeof v === 'number') return 'number'; if (typeof v === 'boolean') return 'true or false'; const s = str(v).trim(); if (!s) return 'empty'; if (/^<[^>]*>$/.test(s) && /^<\s*-?[\d.]+\s*,\s*-?[\d.]+\s*>$/.test(s)) return 'vector'; if (/^\(.*\)$/.test(s) && Array.isArray(J('[' + s.slice(1, -1) + ']'))) return 'tuple'; if (/^#[0-9a-f]{6}$/i.test(s)) return 'color'; if (s[0] === '[' || s[0] === '{') { const x = J(s); if (Array.isArray(x)) return 'array'; if (x && typeof x === 'object') return 'object'; } if (/^(true|false)$/i.test(s)) return 'true or false'; if (U.isNumLike(s)) return 'number'; return 'text'; };
    const path = (root, p) => { let cur = root; for (const k of str(p).split('.').filter((x) => x !== '')) { if (cur == null || typeof cur !== 'object') return undefined; cur = Array.isArray(cur) ? cur[Number(k) - 1] : cur[k]; } return cur; };
    B('ty_of', 'types', 'rep', 'kind of value {v|s|42}', (th, a) => kindOf(a('v')));
    B('ty_is', 'types', 'bool', '{v|s|[1,2]} is a(n) {t|m|array|totype}?', (th, a) => { const k = kindOf(a('v')); return k === a('t') || (a('t') === 'text' && k === 'empty'); });
    B('ty_conv', 'types', 'rep', 'turn {v|s|42} into {t|m|text|totype}', (th, a) => { const v = a('v'); switch (a('t')) { case 'number': return num(v); case 'text': return str(out(v)); case 'true or false': return bool(v); case 'array': { const x = J(str(v)); return Array.isArray(x) ? A(x) : A([lit(v)]); } default: { const x = J(str(v)); return x && typeof x === 'object' && !Array.isArray(x) ? A(x) : '{}'; } } });
    B('ty_valid', 'types', 'bool', '{v|s|[1,2]} is valid JSON?', (th, a) => J(str(a('v'))) !== undefined);
    B('ty_pretty', 'types', 'rep', 'tidy up the JSON {v|s|[1,2]}', (th, a) => { const x = J(str(a('v'))); return x === undefined ? str(a('v')) : JSON.stringify(x, null, 2); });
    B('ty_path', 'types', 'rep', 'in {v|s|[1,2]} find {p|s|1} (items are numbered from 1)', (th, a) => { const x = J(str(a('v'))); return x === undefined ? '' : out(path(x, a('p'))); });
    B('ty_default', 'types', 'rep', '{v|s|} or {d|s|0} if empty', (th, a) => (str(a('v')).trim() === '' ? a('d') : a('v')));
    B('ty_same', 'types', 'bool', '{a|s|[1,2]} equals {b|s|[1, 2]} (same contents)?', (th, a) => same(a('a'), a('b')));
    const TYPES = ['ty_of', 'ty_is', 'ty_conv', 'ty_default', '--', 'ty_valid', 'ty_pretty', 'ty_path', 'ty_same'];

    // ---- register: bright tile, a darker band, and a middle color for the blocks
    add('scope', 'Scope', 'Block-scoped variables.', 'let', '#9b5de5', '#7f43c9', 'frame', 'Programming', SCOPE);
    add('strings', 'Strings', 'Blocks for text and patterns.', 'Aa', '#ff5d8f', '#e63d73', 'letters', 'Text', STR);
    add('mathx', 'Math+', 'More math blocks and statistics.', '%', '#1fd1c0', '#12a99b', 'pi', 'Math', MATHX);
    add('colors', 'Colors', 'Make, mix and measure colors.', '#', '#ff8a3d', '#e86f1f', 'palette', 'Graphics', COLORS);
    add('sets', 'Sets', 'Blocks for sets with no repeats.', '{,}', '#a3e635', '#86c71d', 'combine', 'Data', SETS);
    add('queues', 'Queues', 'Lines and piles that live in variables.', '>>', '#5b7bff', '#3f5fe0', 'list', 'Data', QUEUES);
    add('dates', 'Dates', 'Dates, times and calendars.', '31', '#e8b923', '#c79a0c', 'calendar', 'Time', DATES);
    add('matrices', 'Matrices', 'Grids of numbers with matrix math.', '[#]', '#b0bcc9', '#8e9cab', 'table', 'Math', MATRICES);
    add('random', 'Random', 'Seeded random numbers.', '?', '#e855f5', '#c83ad8', 'dices', 'Math', RANDOM);
    add('easing', 'Easing', 'Smooth glides, growth and fades.', '~', '#46b6f5', '#2a9be0', 'trending-up', 'Graphics', EASING);
    add('storage', 'Storage', 'Keep values between visits.', '[=]', '#8394a8', '#64768b', 'database', 'Programming', STORAGE);
    add('types', 'Types', 'Find out what a value is and convert it.', 'T?', '#d9a066', '#bf8444', 'binary', 'Programming', TYPES);
    const BAND = { scope: '#5b2a9f', strings: '#a01f52', mathx: '#0b7a70', colors: '#a3430f', sets: '#4d7c0f', queues: '#2a3d9f', dates: '#7a5c00', matrices: '#56626f', random: '#86198f', easing: '#1b6aa0', storage: '#3f4d5e', types: '#7a4f24' };
    BL.EXTS.forEach((e) => { if (BAND[e.id]) e.band = BAND[e.id]; });
    for (const k in BL.OPS) { if (!BL.OPS[k].parts) BL.OPS[k].parts = BL.parseSpec(BL.OPS[k].spec); }
    for (const e of BL.EXTS) for (const op of BL.PALETTE[e.id]) if (BL.OPS[op]) BL.OPS[op].ext = e.id;
})(typeof window !== 'undefined' ? window : globalThis);
