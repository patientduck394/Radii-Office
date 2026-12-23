/* Coda engine (Unlicense / CC0). A coding toolbox, not a language model: everything here is deterministic and checkable.
   tokenize -> lint -> explain -> complexity -> errors -> tests -> run. */
(function (root) {
    'use strict';
    // =============================================================== tokenizer (JavaScript)
    const KW = new Set('break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof let new return super switch this throw try typeof var void while with yield async await of static get set'.split(' '));
    function tokenize(src) {
        const out = []; let i = 0, line = 1; const n = src.length; let prev = null;
        const push = (t, v, l) => { const k = { t, v, line: l == null ? line : l }; out.push(k); if (t !== 'com') prev = k; };
        const regexOk = () => !prev || (prev.t === 'punc' && !/^[)\]}]$/.test(prev.v)) || (prev.t === 'kw' && /^(return|typeof|case|in|of|delete|void|throw|new|else|do|yield|await)$/.test(prev.v));
        while (i < n) {
            const c = src[i];
            if (c === '\n') { line++; i++; continue; }
            if (/\s/.test(c)) { i++; continue; }
            if (c === '/' && src[i + 1] === '/') { let j = i; while (j < n && src[j] !== '\n') j++; push('com', src.slice(i, j)); i = j; continue; }
            if (c === '/' && src[i + 1] === '*') { let j = src.indexOf('*/', i + 2); j = j < 0 ? n : j + 2; const l0 = line; push('com', src.slice(i, j), l0); line += (src.slice(i, j).match(/\n/g) || []).length; i = j; continue; }
            if (c === '"' || c === "'") { let j = i + 1; while (j < n && src[j] !== c && src[j] !== '\n') { if (src[j] === '\\') j++; j++; } push('str', src.slice(i, j + 1)); i = j + 1; continue; }
            if (c === '`') { let j = i + 1, d = 0; const l0 = line; while (j < n) { if (src[j] === '\\') { j += 2; continue; } if (src[j] === '\n') line++; if (src[j] === '$' && src[j + 1] === '{') { d++; j += 2; continue; } if (src[j] === '}' && d) { d--; j++; continue; } if (src[j] === '`' && !d) break; j++; } push('tpl', src.slice(i, j + 1), l0); i = j + 1; continue; }
            if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1] || ''))) { let j = i; while (j < n && /[0-9a-fA-FxXoObBeE_.n]/.test(src[j])) { if ((src[j] === 'e' || src[j] === 'E') && /[+-]/.test(src[j + 1] || '')) j++; j++; } push('num', src.slice(i, j)); i = j; continue; }
            if (/[A-Za-z_$]/.test(c)) { let j = i; while (j < n && /[\w$]/.test(src[j])) j++; const w = src.slice(i, j); push(KW.has(w) ? 'kw' : 'id', w); i = j; continue; }
            if (c === '/' && regexOk()) { let j = i + 1, cls = false; while (j < n && src[j] !== '\n') { if (src[j] === '\\') { j += 2; continue; } if (src[j] === '[') cls = true; else if (src[j] === ']') cls = false; else if (src[j] === '/' && !cls) break; j++; } if (src[j] === '/') { j++; while (/[a-z]/i.test(src[j] || '')) j++; push('re', src.slice(i, j)); i = j; continue; } }
            const P3 = ['===', '!==', '**=', '...', '>>>', '<<=', '>>=', '&&=', '||=', '??='], P2 = ['=>', '==', '!=', '<=', '>=', '&&', '||', '??', '?.', '++', '--', '+=', '-=', '*=', '/=', '%=', '**', '<<', '>>', '&=', '|=', '^='];
            const s3 = src.substr(i, 3), s2 = src.substr(i, 2);
            if (P3.indexOf(s3) >= 0) { push('punc', s3); i += 3; } else if (P2.indexOf(s2) >= 0) { push('punc', s2); i += 2; } else { push('punc', c); i++; }
        }
        return out;
    }
    const sig = (toks) => toks.filter((t) => t.t !== 'com');

    // =============================================================== declarations and scopes (good enough, not a full parser)
    const GLOBALS = new Set(('true false null undefined NaN Infinity globalThis window document console Math JSON Date Array Object String Number Boolean Symbol BigInt Map Set WeakMap WeakSet Promise Proxy Reflect RegExp Error TypeError RangeError SyntaxError EvalError ReferenceError URIError parseInt parseFloat isNaN isFinite setTimeout setInterval clearTimeout clearInterval requestAnimationFrame cancelAnimationFrame fetch localStorage sessionStorage navigator location history alert confirm prompt performance structuredClone queueMicrotask atob btoa Intl URL URLSearchParams FormData Headers Request Response AbortController Blob File FileReader Worker WebSocket Event CustomEvent MutationObserver IntersectionObserver ResizeObserver Image Audio Uint8Array Int8Array Uint16Array Int16Array Uint32Array Int32Array Float32Array Float64Array ArrayBuffer DataView TextEncoder TextDecoder crypto require module exports process Buffer __dirname __filename arguments encodeURIComponent decodeURIComponent encodeURI decodeURI escape unescape eval HTMLElement Node Element self top parent frames screen getComputedStyle matchMedia innerWidth innerHeight scrollTo open close print postMessage AudioContext Notification indexedDB caches isNaN').split(' '));
    function declared(tk) {
        const d = new Map(); // name -> {line, kind, uses}
        const add = (name, line, kind) => { if (!d.has(name)) d.set(name, { line, kind }); };
        for (let i = 0; i < tk.length; i++) {
            const t = tk[i];
            if (t.t === 'kw' && (t.v === 'const' || t.v === 'let' || t.v === 'var')) {
                let j = i + 1, depth = 0;
                for (; j < tk.length; j++) { const x = tk[j]; if (x.v === '{' || x.v === '[' || x.v === '(') depth++; else if (x.v === '}' || x.v === ']' || x.v === ')') { depth--; if (depth < 0) break; } if (depth === 0 && (x.v === '=' || x.v === ';' || x.v === 'of' || x.v === 'in')) break; if (x.t === 'id' && !(tk[j - 1] && (tk[j - 1].v === '.' )) && !(tk[j + 1] && tk[j + 1].v === ':' && depth > 0 && tk[j - 1].v !== '=' )) add(x.v, x.line, t.v); if (depth === 0 && x.v === ',') { /* next declarator */ } }
                // later declarators: const a = 1, b = 2
                let dd = 0;
                for (let k = j; k < tk.length; k++) { const x = tk[k]; if ('([{'.indexOf(x.v) >= 0 && x.t === 'punc') dd++; else if (')]}'.indexOf(x.v) >= 0 && x.t === 'punc') { dd--; if (dd < 0) break; } else if (dd === 0 && x.v === ';') break; else if (dd === 0 && x.v === ',' && tk[k + 1] && tk[k + 1].t === 'id' && tk[k + 2] && (tk[k + 2].v === '=' || tk[k + 2].v === ',' || tk[k + 2].v === ';')) add(tk[k + 1].v, tk[k + 1].line, t.v); else if (dd === 0 && x.t === 'kw' && /^(function|return|if|for|while)$/.test(x.v)) break; }
            } else if (t.t === 'kw' && (t.v === 'function' || t.v === 'class')) {
                let j = i + 1; if (tk[j] && tk[j].v === '*') j++;
                if (tk[j] && tk[j].t === 'id') add(tk[j].v, tk[j].line, t.v);
                if (t.v === 'function') { const o = tk.findIndex((x, k) => k >= j && x.v === '('); if (o >= 0) params(tk, o, add); }
            } else if (t.v === '=>') {
                const b = tk[i - 1];
                if (b && b.t === 'id') add(b.v, b.line, 'param');
                else if (b && b.v === ')') { let k = i - 1, dep = 0; for (; k >= 0; k--) { if (tk[k].v === ')') dep++; else if (tk[k].v === '(') { dep--; if (!dep) break; } } if (k >= 0) params(tk, k, add); }
            } else if (t.t === 'kw' && t.v === 'catch' && tk[i + 1] && tk[i + 1].v === '(' && tk[i + 2] && tk[i + 2].t === 'id') add(tk[i + 2].v, tk[i + 2].line, 'catch');
            else if (t.t === 'kw' && t.v === 'import') { for (let j = i + 1; j < tk.length && tk[j].v !== ';' && tk[j].t !== 'str'; j++) if (tk[j].t === 'id' && tk[j].v !== 'from' && tk[j].v !== 'as') add(tk[j].v, tk[j].line, 'import'); }
            else if (t.t === 'id' && tk[i + 1] && tk[i + 1].v === '(' && tk[i - 1] && ['{', '}', ';', ',', 'static', 'async', 'get', 'set', '*'].indexOf(tk[i - 1].v) >= 0 || (t.t === 'id' && tk[i + 1] && tk[i + 1].v === '(' && tk[i - 1] && tk[i - 1].t === 'id' && (tk[i - 1].v === 'static' || tk[i - 1].v === 'async' || tk[i - 1].v === 'get' || tk[i - 1].v === 'set'))) {
                // method shorthand: name(args) {  -> its params
                let dep = 0, k = i + 1; for (; k < tk.length; k++) { if (tk[k].v === '(') dep++; else if (tk[k].v === ')') { dep--; if (!dep) break; } }
                if (tk[k + 1] && tk[k + 1].v === '{') params(tk, i + 1, add);
            }
        }
        return d;
    }
    function params(tk, open, add) { let dep = 0; for (let k = open; k < tk.length; k++) { const x = tk[k]; if (x.v === '(' || x.v === '[' || x.v === '{') dep++; else if (x.v === ')' || x.v === ']' || x.v === '}') { dep--; if (dep === 0) break; } else if (x.t === 'id' && !(tk[k - 1] && tk[k - 1].v === '=' ) && !(tk[k + 1] && tk[k + 1].v === ':' && dep > 1)) add(x.v, x.line, 'param'); } }

    // =============================================================== lint (JavaScript)
    function lintJS(src) {
        const all = tokenize(src), tk = sig(all), issues = [];
        const lines = src.split('\n');
        const I = (line, sev, rule, msg, fix) => issues.push({ line, sev, rule, msg, fix: fix || null });
        const decl = declared(tk);
        const uses = new Map();
        tk.forEach((t, i) => { if (t.t === 'id') { const prev = tk[i - 1]; if (prev && (prev.v === '.' || prev.v === '?.')) return; uses.set(t.v, (uses.get(t.v) || 0) + 1); } });
        // unused variables
        decl.forEach((info, name) => { if (!/^(const|let|var)$/.test(info.kind) || name.startsWith('_')) return; const di = tk.findIndex((x, k) => x.v === name && x.line === info.line && tk[k + 1] && tk[k + 1].v === '='); if (di >= 0) { let q = di + 2; if (tk[q] && tk[q].v === 'async') q++; const t0 = tk[q]; if (t0 && (t0.v === 'function' || (t0.t === 'id' && tk[q + 1] && tk[q + 1].v === '=>'))) return; if (t0 && t0.v === '(') { let d = 0, e = q; for (; e < tk.length; e++) { if (tk[e].v === '(') d++; else if (tk[e].v === ')') { d--; if (!d) break; } } if (tk[e + 1] && tk[e + 1].v === '=>') return; } } if ((uses.get(name) || 0) <= 1) I(info.line, 'warn', 'unused', '"' + name + '" is declared but never used', null); });
        // possibly undefined names
        const seenUndef = new Set();
        tk.forEach((t, i) => {
            if (t.t !== 'id' || decl.has(t.v) || GLOBALS.has(t.v) || seenUndef.has(t.v)) return;
            const pv = tk[i - 1], nx = tk[i + 1];
            if (pv && (pv.v === '.' || pv.v === '?.')) return;
            if (nx && nx.v === ':') return; // object key or label
            if (pv && (pv.t === 'kw' && /^(function|class|get|set|static|async|of)$/.test(pv.v) && nx && nx.v !== '(')) return;
            if (nx && nx.v === '(' && pv && (pv.v === '{' || pv.v === ',' || pv.v === '}' || pv.v === ';' || (pv.t === 'kw' && /^(async|get|set|static)$/.test(pv.v)))) { /* maybe a method definition */ let dep = 0, k = i + 1; for (; k < tk.length; k++) { if (tk[k].v === '(') dep++; else if (tk[k].v === ')') { dep--; if (!dep) break; } } if (tk[k + 1] && tk[k + 1].v === '{') return; }
            if (nx && nx.v === '=' && pv && (pv.v === '{' || pv.v === ',')) return; // shorthand default in a pattern
            if (pv && pv.v === '{' && nx && (nx.v === ',' || nx.v === '}')) return; // shorthand property (could also be a destructure): not sure
            seenUndef.add(t.v); I(t.line, 'warn', 'undefined', '"' + t.v + '" is used but I cannot find where it is defined (a typo?)', null);
        });
        tk.forEach((t, i) => {
            const nx = tk[i + 1], pv = tk[i - 1];
            if (t.v === '==' || t.v === '!=') { if (!(nx && nx.v === 'null') && !(pv && pv.v === 'null')) I(t.line, 'warn', 'eqeq', 'Use ' + t.v + '= instead of ' + t.v + ', it does not convert types behind your back', { kind: 'replace', line: t.line, from: t.v, to: t.v + '=' }); }
            if (t.t === 'kw' && t.v === 'var') I(t.line, 'info', 'var', 'Prefer let or const over var (var ignores block scopes)', { kind: 'replace', line: t.line, from: 'var ', to: 'let ' });
            if (t.v === 'parseInt' && nx && nx.v === '(') { let dep = 0, commas = 0; for (let k = i + 1; k < tk.length; k++) { if (tk[k].v === '(') dep++; else if (tk[k].v === ')') { dep--; if (!dep) break; } else if (dep === 1 && tk[k].v === ',') commas++; } if (!commas) I(t.line, 'info', 'radix', 'parseInt works better with a radix: parseInt(x, 10)', null); }
            if (t.t === 'id' && t.v === 'eval' && nx && nx.v === '(') I(t.line, 'error', 'eval', 'eval runs any text as code. It is slow and unsafe, use JSON.parse or a function instead', null);
            if (t.v === 'innerHTML' && nx && nx.v === '=' && tk[i + 2] && tk[i + 2].t !== 'str') I(t.line, 'warn', 'xss', 'Setting innerHTML from a variable can run attacker code (XSS). Use textContent, or clean the text first', null);
            if (t.v === 'console' && nx && nx.v === '.' && tk[i + 2] && /^(log|debug)$/.test(tk[i + 2].v)) I(t.line, 'info', 'console', 'console.' + tk[i + 2].v + ' left in the code', { kind: 'dropline', line: t.line });
            if ((t.v === '===' || t.v === '==' || t.v === '!==' || t.v === '!=') && ((nx && nx.v === 'NaN') || (pv && pv.v === 'NaN'))) I(t.line, 'error', 'nan', 'Nothing equals NaN, not even NaN. Use Number.isNaN(x)', null);
            if (t.t === 'kw' && (t.v === 'if' || t.v === 'while') && nx && nx.v === '(') { let dep = 0; for (let k = i + 1; k < tk.length; k++) { if (tk[k].v === '(') dep++; else if (tk[k].v === ')') { dep--; if (!dep) break; } else if (dep === 1 && tk[k].v === '=' ) { I(t.line, 'error', 'assign', 'A single = inside ' + t.v + ' (...) assigns a value. Did you mean === ?', null); break; } } }
            if (t.t === 'kw' && t.v === 'catch') { const o = tk.findIndex((x, k) => k > i && x.v === '{'); if (o >= 0 && tk[o + 1] && tk[o + 1].v === '}') I(t.line, 'warn', 'emptycatch', 'An empty catch hides errors. At least log them', null); }
            if (t.v === '.' && nx && nx.v === 'forEach' && tk[i + 2] && tk[i + 2].v === '(' && tk[i + 3] && tk[i + 3].v === 'async') I(t.line, 'warn', 'asyncforeach', 'forEach does not wait for async callbacks. Use for...of with await, or Promise.all(list.map(...))', null);
            if (t.t === 'kw' && t.v === 'for' && nx && nx.v === '(') { let dep = 0, hdr = []; for (let k = i + 1; k < tk.length; k++) { if (tk[k].v === '(') dep++; else if (tk[k].v === ')') { dep--; if (!dep) break; } hdr.push(tk[k].v); } const h = hdr.join(' '); if (/<=\s*\w+\s*\.\s*length/.test(h)) I(t.line, 'error', 'offbyone', 'i <= list.length runs one step too far (indexes stop at length - 1). Use <', { kind: 'replace', line: t.line, from: '<=', to: '<' }); }
            if (t.t === 'kw' && t.v === 'while' && nx && nx.v === '(' && tk[i + 2] && tk[i + 2].v === 'true' && tk[i + 3] && tk[i + 3].v === ')') { let o = i + 4, dep = 0, found = false; if (tk[o] && tk[o].v === '{') { for (let k = o; k < tk.length; k++) { if (tk[k].v === '{') dep++; else if (tk[k].v === '}') { dep--; if (!dep) break; } else if (tk[k].t === 'kw' && /^(break|return|throw)$/.test(tk[k].v)) found = true; } if (!found) I(t.line, 'error', 'infinite', 'while (true) with no break or return inside will never stop', null); } }
            if (t.t === 'kw' && (t.v === 'return' || t.v === 'throw' || t.v === 'break' || t.v === 'continue')) { let k = i + 1, dep = 0; for (; k < tk.length; k++) { if ('([{'.indexOf(tk[k].v) >= 0 && tk[k].t === 'punc') dep++; else if (')]}'.indexOf(tk[k].v) >= 0 && tk[k].t === 'punc') { dep--; if (dep < 0) break; } else if (dep === 0 && tk[k].v === ';') break; else if (dep === 0 && tk[k].line > t.line && !/^[.+\-*/&|?:,]/.test(tk[k].v) && tk[k - 1].v !== ',' && !/^[.+\-*/&|?:=]/.test(tk[k - 1].v)) { k--; break; } } const after = tk[k + 1]; if (after && after.v !== '}' && !(after.t === 'kw' && /^(case|default|else|catch|finally)$/.test(after.v)) && after.line > t.line) I(after.line, 'warn', 'unreachable', 'This code can never run, it comes after ' + t.v, null); }
            if (t.t === 'id' && /^(fetch|readFile|writeFile|sleep|delay)$/.test(t.v) && nx && nx.v === '(' && !(pv && (pv.v === 'await' || pv.v === 'return' || pv.v === '.' || pv.v === '=>'))) {
                // inside an async function and not awaited/returned/chained?
                let k = i; while (k >= 0 && !(tk[k].t === 'kw' && tk[k].v === 'async')) { if (tk[k].t === 'kw' && tk[k].v === 'function' && !(tk[k - 1] && tk[k - 1].v === 'async')) break; k--; }
                if (k >= 0 && tk[k].v === 'async') { let dep = 0, e = i + 1; for (; e < tk.length; e++) { if (tk[e].v === '(') dep++; else if (tk[e].v === ')') { dep--; if (!dep) break; } } const after2 = tk[e + 1]; if (!(after2 && after2.v === '.') && !(pv && (pv.v === '=' || pv.v === '(' || pv.v === ','))) I(t.line, 'warn', 'noawait', t.v + '(...) returns a promise. Put await in front of it or the next line runs too early', null); else if (pv && pv.v === '=' ) I(t.line, 'warn', 'noawait', t.v + '(...) returns a promise, so this variable holds a promise, not the data. Add await', null); }
            }
            if (t.t === 'kw' && t.v === 'new' && nx && nx.v === 'Array' && tk[i + 2] && tk[i + 2].v === '(' && tk[i + 4] && tk[i + 4].v === ')' && tk[i + 5] && tk[i + 5].v === '.' && tk[i + 6] && /^(map|forEach|filter)$/.test(tk[i + 6].v)) I(t.line, 'warn', 'emptyarr', 'new Array(n).' + tk[i + 6].v + ' skips the empty slots. Use Array.from({ length: n }, ...) or fill(0) first', null);
        });
        // brackets balance
        const stack = []; const pairs = { ')': '(', ']': '[', '}': '{' };
        for (const t of tk) { if (t.t !== 'punc') continue; if ('([{'.indexOf(t.v) >= 0) stack.push(t); else if (pairs[t.v]) { const o = stack.pop(); if (!o || o.v !== pairs[t.v]) { I(t.line, 'error', 'brackets', 'This ' + t.v + ' does not match an opening bracket', null); break; } } }
        if (stack.length) { const o = stack[stack.length - 1]; I(o.line, 'error', 'brackets', 'This ' + o.v + ' is never closed', null); }
        // long lines / TODO
        lines.forEach((l, i) => { if (/\b(TODO|FIXME|XXX)\b/.test(l)) I(i + 1, 'info', 'todo', 'A TODO is left here', null); });
        issues.sort((a, b) => a.line - b.line);
        return issues;
    }
    function lintPy(src) {
        const lines = src.split('\n'), issues = []; const I = (line, sev, rule, msg, fix) => issues.push({ line, sev, rule, msg, fix: fix || null });
        const tabs = lines.some((l) => /^\t/.test(l)), spaces = lines.some((l) => /^ +\S/.test(l)); if (tabs && spaces) I(1, 'error', 'indent', 'Tabs and spaces are mixed for indentation. Python will complain, pick one');
        const defined = new Set(); lines.forEach((l) => { let m; if ((m = /^\s*def\s+(\w+)/.exec(l))) defined.add(m[1]); if ((m = /^\s*class\s+(\w+)/.exec(l))) defined.add(m[1]); if ((m = /^\s*(\w+)\s*=/.exec(l))) defined.add(m[1]); if ((m = /^\s*(?:import|from)\s+.*?(\w+)\s*$/.exec(l))) defined.add(m[1]); });
        lines.forEach((l, i) => {
            const n = i + 1;
            if (/def\s+\w+\(.*(=\s*\[\]|=\s*\{\}|=\s*dict\(\)|=\s*list\(\))/.test(l)) I(n, 'error', 'mutabledefault', 'A mutable default argument ([] or {}) is shared between calls. Use None and create it inside', null);
            if (/^\s*except\s*:/.test(l)) I(n, 'warn', 'bareexcept', 'A bare except catches everything, even Ctrl+C. Name the error: except ValueError:', { kind: 'replace', line: n, from: 'except:', to: 'except Exception:' });
            if (/[=!]=\s*None\b/.test(l)) I(n, 'warn', 'none', 'Compare with None using is / is not', { kind: 'replace', line: n, from: l.match(/==\s*None/) ? '== None' : '!= None', to: l.match(/==\s*None/) ? 'is None' : 'is not None' });
            if (/^\s*print\s+[^(\s=]/.test(l)) I(n, 'error', 'print2', 'print needs parentheses in Python 3: print(...)', null);
            if (/^\s*(if|elif|while|for|def|class|else|try|except|finally|with)\b[^#]*[^:\s#]\s*(#.*)?$/.test(l) && !/[:\\,(\[{]\s*(#.*)?$/.test(l) && !/^\s*(\)|\]|\})/.test(l)) I(n, 'error', 'colon', 'This line probably needs a colon at the end', null);
            if (/\bfor\s+\w+\s+in\s+range\(\s*len\(/.test(l)) I(n, 'info', 'rangelen', 'for i in range(len(x)) can usually be for item in x (or enumerate(x))', null);
            if (/\bopen\([^)]*\)/.test(l) && !/with\s+open/.test(l) && !/^\s*#/.test(l)) I(n, 'info', 'withopen', 'Use "with open(...) as f:" so the file is always closed', null);
            if (/\bis\s+(['"\d])/.test(l)) I(n, 'warn', 'isliteral', 'Do not use "is" with strings or numbers, use ==', null);
            if (/^\s*import\s+\*|from\s+\S+\s+import\s+\*/.test(l)) I(n, 'info', 'star', 'import * makes it unclear where names come from', null);
            if (/\bpass\b\s*$/.test(l) && /except/.test(lines[i - 1] || '')) I(n, 'warn', 'emptyexcept', 'except: pass hides errors', null);
        });
        return issues.sort((a, b) => a.line - b.line);
    }
    const guessLang = (s) => (/^\s*(def |class \w+(\(.*\))?:|import \w+\s*$|from \w+ import|print\()/m.test(s) && !/[;{}]\s*$/m.test(s.split('\n').slice(0, 12).join('\n')) ? 'py' : /^\s*(SELECT|INSERT|UPDATE|DELETE|CREATE|WITH)\b/im.test(s) ? 'sql' : /<\/?[a-z][\s\S]*>/i.test(s) && /<(div|p|html|body|button|span|style|script|h1|ul|a)\b/i.test(s) ? 'html' : /^\s*#!/.test(s) || /^\s*(echo|cd|ls|grep|sudo|npm|node)\s/m.test(s) ? 'sh' : 'js');
    function lint(src, lang) { lang = lang || guessLang(src); return { lang, issues: lang === 'py' ? lintPy(src) : lang === 'js' ? lintJS(src) : [] }; }
    function autofix(src, issues) {
        const L = src.split('\n'); const drops = new Set(); let n = 0;
        issues.filter((x) => x.fix).forEach((x) => { const f = x.fix, i = f.line - 1; if (f.kind === 'replace' && L[i] != null && L[i].indexOf(f.from) >= 0) { L[i] = L[i].replace(f.from, f.to); n++; } else if (f.kind === 'dropline' && L[i] != null && /^\s*console\.(log|debug)\(.*\);?\s*$/.test(L[i])) { drops.add(i); n++; } });
        return { code: L.filter((_, i) => !drops.has(i)).join('\n'), count: n };
    }

    // =============================================================== explain
    function explainJS(src) {
        const lines = src.split('\n'), out = [];
        const R = [
            [/^\s*\/\/\s?(.*)$/, (m) => 'A note for people: "' + m[1] + '"'],
            [/^\s*(?:export\s+)?(?:async\s+)?function\s*\*?\s*(\w+)\s*\(([^)]*)\)/, (m) => 'Defines the function ' + m[1] + (m[2].trim() ? ' that takes ' + m[2].split(',').map((x) => x.trim().replace(/=.*/, '')).filter(Boolean).join(', ') : ' (no inputs)') + (/async/.test(m[0]) ? ' (it is async, so it can use await)' : '')],
            [/^\s*(?:export\s+)?(const|let|var)\s+(\w+)\s*=\s*(?:async\s*)?\(([^)]*)\)\s*=>/, (m) => 'Defines ' + m[2] + ', an arrow function taking ' + (m[3].trim() || 'nothing')],
            [/^\s*(?:export\s+)?(const|let|var)\s+(\w+)\s*=\s*(?:async\s*)?(\w+)\s*=>/, (m) => 'Defines ' + m[2] + ', an arrow function taking ' + m[3]],
            [/^\s*(const|let|var)\s+\{([^}]*)\}\s*=\s*(.*?);?\s*$/, (m) => 'Pulls ' + m[2].trim() + ' out of ' + m[3] + ' into their own variables'],
            [/^\s*(const|let|var)\s+\[([^\]]*)\]\s*=\s*(.*?);?\s*$/, (m) => 'Splits the list ' + m[3] + ' into the variables ' + m[2].trim()],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*await\s+(.*?);?\s*$/, (m) => 'Waits for ' + m[3] + ' to finish and keeps the result in ' + m[2]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*new\s+(\w+)/, (m) => 'Makes a new ' + m[3] + ' called ' + m[2]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.map\(/, (m) => 'Makes ' + m[2] + ' by changing every item of ' + m[3]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.filter\(/, (m) => 'Makes ' + m[2] + ' by keeping only some items of ' + m[3]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.reduce\(/, (m) => 'Folds every item of ' + m[3] + ' into one value, ' + m[2]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?)\.sort\(/, (m) => 'Sorts ' + m[3] + ' into ' + m[2] + ' (note: sort changes the original list too)'],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*\[\s*\]/, (m) => 'Starts an empty list called ' + m[2]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*\{\s*\}/, (m) => 'Starts an empty object called ' + m[2]],
            [/^\s*(const|let|var)\s+(\w+)\s*=\s*(.+?);?\s*$/, (m) => (m[1] === 'const' ? 'Sets ' + m[2] + ' to ' + m[3] + ' (it cannot be reassigned)' : 'Sets ' + m[2] + ' to ' + m[3])],
            [/^\s*for\s*\(\s*(?:const|let|var)\s+(\w+)\s+of\s+(.+?)\)/, (m) => 'Loops over each ' + m[1] + ' in ' + m[2]],
            [/^\s*for\s*\(\s*(?:const|let|var)\s+(\w+)\s+in\s+(.+?)\)/, (m) => 'Loops over each key ' + m[1] + ' of ' + m[2]],
            [/^\s*for\s*\(\s*(?:let|var)?\s*(\w+)\s*=\s*([^;]+);\s*([^;]+);/, (m) => 'Counts with ' + m[1] + ' starting at ' + m[2].trim() + ' while ' + m[3].trim()],
            [/^\s*while\s*\((.*)\)/, (m) => 'Repeats while ' + m[1]],
            [/^\s*\}?\s*else\s+if\s*\((.*)\)/, (m) => 'Otherwise, if ' + m[1]],
            [/^\s*if\s*\((.*)\)\s*(\{|return|throw|break|continue)?/, (m) => 'If ' + m[1] + (m[2] && m[2] !== '{' ? ', then ' + m[2] : ', do this')],
            [/^\s*\}?\s*else\b/, () => 'Otherwise'],
            [/^\s*switch\s*\((.*)\)/, (m) => 'Picks a branch depending on ' + m[1]],
            [/^\s*case\s+(.+):/, (m) => 'When it is ' + m[1]],
            [/^\s*try\s*\{?/, () => 'Tries something that might fail'],
            [/^\s*\}?\s*catch\s*(?:\((\w+)\))?/, (m) => 'If it failed, handles the error' + (m[1] ? ' (named ' + m[1] + ')' : '')],
            [/^\s*\}?\s*finally\b/, () => 'Runs no matter what happened'],
            [/^\s*return\s+(.*?);?\s*$/, (m) => m[1] ? 'Gives back ' + m[1] : 'Stops the function'],
            [/^\s*throw\s+(.*?);?\s*$/, (m) => 'Raises the error ' + m[1]],
            [/^\s*await\s+(.*?);?\s*$/, (m) => 'Waits for ' + m[1] + ' to finish'],
            [/^\s*console\.(log|error|warn)\((.*)\);?\s*$/, (m) => 'Prints ' + m[2] + ' to the console'],
            [/^\s*(\w+(?:\.\w+)*)\.push\((.*)\);?\s*$/, (m) => 'Adds ' + m[2] + ' to the end of ' + m[1]],
            [/^\s*(\w+(?:\.\w+)*)\.addEventListener\(\s*['"](\w+)['"]/, (m) => 'When ' + m[1] + ' gets a "' + m[2] + '" event, runs the function below'],
            [/^\s*document\.querySelector(All)?\((.*?)\)/, (m) => 'Finds ' + (m[1] ? 'all elements' : 'the first element') + ' matching ' + m[2] + ' on the page'],
            [/^\s*(\w+(?:\.\w+)*)\s*(\+\+|--);?\s*$/, (m) => (m[2] === '++' ? 'Adds 1 to ' : 'Subtracts 1 from ') + m[1]],
            [/^\s*(\w+(?:\.\w+)*)\s*([+\-*\/%]|\|\||&&|\?\?)=\s*(.*?);?\s*$/, (m) => 'Updates ' + m[1] + ' using ' + m[2] + ' with ' + m[3]],
            [/^\s*(\w+(?:\.\w+|\[[^\]]+\])*)\s*=\s*(.*?);?\s*$/, (m) => 'Sets ' + m[1] + ' to ' + m[2]],
            [/^\s*import\s+(.*?)\s+from\s+['"](.*?)['"]/, (m) => 'Brings in ' + m[1] + ' from ' + m[2]],
            [/^\s*(?:module\.exports|export\s+default)\b/, () => 'Makes this available to other files'],
            [/^\s*class\s+(\w+)(?:\s+extends\s+(\w+))?/, (m) => 'Defines the class ' + m[1] + (m[2] ? ', built on ' + m[2] : '')],
            [/^\s*constructor\s*\(([^)]*)\)/, (m) => 'Runs when a new object is made' + (m[1].trim() ? ', taking ' + m[1].trim() : '')],
            [/^\s*(?:async\s+)?(\w+)\s*\(([^)]*)\)\s*\{\s*$/, (m) => /^(if|for|while|switch|catch|function)$/.test(m[1]) ? null : 'A method called ' + m[1] + (m[2].trim() ? ' taking ' + m[2].trim() : '')],
            [/^\s*(\w+(?:\.\w+)*)\((.*)\);?\s*$/, (m) => 'Calls ' + m[1] + ' with ' + (m[2].trim() || 'nothing')],
        ];
        lines.forEach((l, i) => { if (!l.trim() || /^\s*[{}()\];,]+\s*$/.test(l)) return; for (const [rx, f] of R) { const m = rx.exec(l); if (m) { const t = f(m); if (t) { out.push({ line: i + 1, code: l.trim(), text: t }); } break; } } });
        return out;
    }
    function explainPy(src) {
        const lines = src.split('\n'), out = [];
        const R = [
            [/^\s*#\s?(.*)$/, (m) => 'A note for people: "' + m[1] + '"'], [/^\s*def\s+(\w+)\s*\(([^)]*)\)/, (m) => 'Defines the function ' + m[1] + (m[2].trim() ? ' that takes ' + m[2].trim() : ' (no inputs)')], [/^\s*class\s+(\w+)/, (m) => 'Defines the class ' + m[1]],
            [/^\s*for\s+(\w+)\s+in\s+(.*):/, (m) => 'Loops over each ' + m[1] + ' in ' + m[2]], [/^\s*while\s+(.*):/, (m) => 'Repeats while ' + m[1]], [/^\s*elif\s+(.*):/, (m) => 'Otherwise, if ' + m[1]], [/^\s*if\s+(.*):/, (m) => 'If ' + m[1]], [/^\s*else\s*:/, () => 'Otherwise'],
            [/^\s*try\s*:/, () => 'Tries something that might fail'], [/^\s*except\s*(.*):/, (m) => 'If it fails' + (m[1] ? ' with ' + m[1] : '')], [/^\s*finally\s*:/, () => 'Runs no matter what'], [/^\s*with\s+(.*?)\s+as\s+(\w+)\s*:/, (m) => 'Uses ' + m[1] + ' as ' + m[2] + ' and cleans up after'],
            [/^\s*return\s*(.*)$/, (m) => m[1] ? 'Gives back ' + m[1] : 'Stops the function'], [/^\s*raise\s+(.*)$/, (m) => 'Raises the error ' + m[1]], [/^\s*print\((.*)\)\s*$/, (m) => 'Prints ' + m[1]], [/^\s*import\s+(.*)$/, (m) => 'Brings in ' + m[1]], [/^\s*from\s+(\S+)\s+import\s+(.*)$/, (m) => 'Brings in ' + m[2] + ' from ' + m[1]],
            [/^\s*(\w+)\s*=\s*\[(.*)\s+for\s+(\w+)\s+in\s+(.*?)(?:\s+if\s+(.*))?\]\s*$/, (m) => 'Builds the list ' + m[1] + ' from every ' + m[3] + ' in ' + m[4] + (m[5] ? ' where ' + m[5] : '')],
            [/^\s*(\w+)\s*=\s*(.*)$/, (m) => 'Sets ' + m[1] + ' to ' + m[2]], [/^\s*(\w+(?:\.\w+)*)\s*([+\-*\/]=)\s*(.*)$/, (m) => 'Updates ' + m[1] + ' with ' + m[2] + ' ' + m[3]], [/^\s*(\w+(?:\.\w+)*)\((.*)\)\s*$/, (m) => 'Calls ' + m[1] + ' with ' + (m[2].trim() || 'nothing')], [/^\s*@(\w+)/, (m) => 'A decorator: wraps the function below with ' + m[1]],
        ];
        lines.forEach((l, i) => { if (!l.trim()) return; for (const [rx, f] of R) { const m = rx.exec(l); if (m) { out.push({ line: i + 1, code: l.trim(), text: f(m) }); break; } } });
        return out;
    }
    const explain = (src, lang) => ((lang || guessLang(src)) === 'py' ? explainPy(src) : explainJS(src));

    // =============================================================== complexity (an honest estimate from the code's shape)
    function complexity(src) {
        const tk = sig(tokenize(src)); const loopKw = /^(for|while|do)$/, iter = /^(forEach|map|filter|reduce|some|every|find|findIndex|flatMap|includes|indexOf|sort)$/;
        const fns = []; // function name + body range
        for (let i = 0; i < tk.length; i++) {
            let name = null, open = -1;
            if (tk[i].v === 'function' && tk[i + 1] && (tk[i + 1].t === 'id' || tk[i + 1].v === '(')) { name = tk[i + 1].t === 'id' ? tk[i + 1].v : '(anonymous)'; open = tk.findIndex((x, k) => k > i && x.v === '{'); }
            else if (tk[i].v === '=>' && tk[i - 1]) {
                const b = tk[i + 1]; let k = i - 1; while (k > 0 && tk[k].v !== '=' && tk[k].v !== ',' && !(tk[k].v === '(' && tk[k - 1] && tk[k - 1].v !== '=')) { if (tk[k].v === ')' && false) break; k--; }
                const nm = () => { let p = i - 1; if (tk[p].v === ')') { let d = 0; for (; p >= 0; p--) { if (tk[p].v === ')') d++; else if (tk[p].v === '(') { d--; if (!d) break; } } p -= 1; } else p -= 1; if (tk[p] && tk[p].v === 'async') p--; return tk[p] && tk[p].v === '=' && tk[p - 1] && tk[p - 1].t === 'id' ? tk[p - 1].v : '(anonymous)'; };
                name = nm();
                if (b && b.v === '{') open = i + 1;
                else if (b) { let d = 0, e = i + 1; for (; e < tk.length; e++) { const x = tk[e].v; if (tk[e].t === 'punc' && '([{'.indexOf(x) >= 0) d++; else if (tk[e].t === 'punc' && ')]}'.indexOf(x) >= 0) { d--; if (d < 0) break; } else if (d === 0 && (x === ';' || (x === ',' && false))) break; else if (d === 0 && tk[e].line > tk[i].line && !/^[?:.+\-*\/&|=<>%]/.test(x) && !/^[?:.+\-*\/&|=<>%,(]$/.test(tk[e - 1].v)) break; } fns.push({ name, from: i + 1, to: Math.max(i + 1, e - 1) }); continue; }
            }
            if (open >= 0) { let dep = 0, end = open; for (; end < tk.length; end++) { if (tk[end].v === '{') dep++; else if (tk[end].v === '}') { dep--; if (!dep) break; } } fns.push({ name, from: open, to: end }); }
        }
        const results = [];
        fns.filter((f) => f.name !== '(anonymous)').forEach((f) => {
            let depth = 0, max = 0, sorts = 0, selfCalls = 0; const stack = [];
            for (let i = f.from; i <= f.to; i++) {
                const t = tk[i];
                if (t.t === 'kw' && loopKw.test(t.v)) { let k = i + 1; while (k < tk.length && tk[k].v !== '{' && !(tk[k].v === ';' && false)) { if (tk[k].v === '(') { let d = 0; for (; k < tk.length; k++) { if (tk[k].v === '(') d++; else if (tk[k].v === ')') { d--; if (!d) break; } } } k++; if (tk[k] && tk[k].v === '{') break; if (k - i > 60) break; } stack.push({ at: k, kind: 'loop' }); depth++; max = Math.max(max, depth); }
                else if (t.t === 'id' && iter.test(t.v) && tk[i - 1] && tk[i - 1].v === '.' && tk[i + 1] && tk[i + 1].v === '(') { if (t.v === 'sort') sorts++; else { let k = i + 1, d = 0; for (; k < tk.length; k++) { if (tk[k].v === '(') d++; else if (tk[k].v === ')') { d--; if (!d) break; } } stack.push({ at: k, kind: 'iter' }); depth++; max = Math.max(max, depth); } }
                if (t.t === 'id' && t.v === f.name && tk[i + 1] && tk[i + 1].v === '(' && !(tk[i - 1] && (tk[i - 1].v === 'function' || tk[i - 1].v === '.'))) selfCalls++;
                // a loop ends at its closing brace
                if (t.v === '}' ) { /* handled by position below */ }
                while (stack.length) { const s = stack[stack.length - 1]; if (s.kind === 'iter' && i >= s.at) { stack.pop(); depth--; continue; } if (s.kind === 'loop') { const b = s.at; if (i > b) { let d = 0, e = b; for (; e < tk.length; e++) { if (tk[e].v === '{') d++; else if (tk[e].v === '}') { d--; if (!d) break; } } if (i >= e) { stack.pop(); depth--; continue; } } } break; }
            }
            let big, why;
            if (selfCalls >= 2) { big = 'O(2^n) or worse'; why = 'calls itself ' + selfCalls + ' times per run, so the work can double at every level (like naive Fibonacci). Memoizing usually fixes this'; }
            else if (selfCalls === 1) { big = max ? 'O(n^' + (max + 1) + ') or O(n * depth)' : 'O(n) (recursion)'; why = 'calls itself once' + (max ? ' and also loops' : '') + '. Watch the recursion depth: very deep inputs overflow the stack'; }
            else if (max >= 1) { big = max === 1 ? (sorts ? 'O(n log n)' : 'O(n)') : 'O(n^' + max + ')'; why = max === 1 ? 'one pass over the data' + (sorts ? ' plus a sort' : '') : 'loops nested ' + max + ' deep, so the work multiplies. With 10,000 items that is about ' + Math.pow(10000, max).toExponential(0).replace('e+', ' x 10^') + ' steps'; }
            else if (sorts) { big = 'O(n log n)'; why = 'dominated by the sort'; }
            else { big = 'O(1)'; why = 'no loops or recursion, it takes about the same time for any input'; }
            results.push({ name: f.name, big, why });
        });
        return results;
    }

    // =============================================================== error decoder
    const ERRORS = [
        [/Cannot read propert(?:y|ies) of (undefined|null)(?: \(reading '(.+?)'\))?/i, (m) => ({ t: 'Reading a property of ' + m[1], why: 'You asked for ' + (m[2] ? '".' + m[2] + '" ' : 'a property ') + 'of something that is ' + m[1] + ' at that moment, so there is nothing to read from.', fix: ['Print the thing right before this line to see why it is ' + m[1] + ' (a typo, data that has not loaded yet, or a function that returned nothing).', 'Guard it: `value?.' + (m[2] || 'property') + '` (optional chaining), or `if (value) { ... }`.', 'If it comes from an async call, make sure you used `await`.'] })],
        [/(\w[\w.]*) is not a function/i, (m) => ({ t: m[1] + ' is not a function', why: 'You tried to call ' + m[1] + '(...) but it holds something else (undefined, a number, an object) instead of a function.', fix: ['Check the spelling and capital letters of ' + m[1] + '.', 'Make sure the file or library that defines it loaded before this line runs.', 'You may have overwritten it with a variable of the same name.'] })],
        [/(\w+) is not defined/i, (m) => ({ t: m[1] + ' is not defined', why: 'The name ' + m[1] + ' was used but never created in a place this code can see.', fix: ['Check for a typo in the name.', 'Declare it first: `const ' + m[1] + ' = ...`.', 'If it lives in another file, import it or load that script first.'] })],
        [/Assignment to constant variable/i, () => ({ t: 'Assignment to a constant', why: 'A variable made with const cannot be given a new value.', fix: ['Change const to let if the value really must change.', 'Or change what is inside it (list.push, obj.key = ...), which is allowed for const objects.'] })],
        [/Unexpected token ['"]?<|Unexpected token '<'|JSON\.parse.*(<|Unexpected token)/i, () => ({ t: 'Got HTML where JSON was expected', why: 'The server answered with a web page (often an error page or a login page), and the code tried to read it as JSON.', fix: ['Open the URL in the browser and look at what it really returns.', 'Check the address and that you are logged in.', 'Look at `response.status` before calling `.json()`.'] })],
        [/Unexpected token|Unexpected end of (?:JSON )?input|SyntaxError: Invalid or unexpected token|missing \) after argument list/i, () => ({ t: 'A syntax error', why: 'The code is not written in a shape JavaScript understands: usually a missing or extra bracket, quote, comma or parenthesis.', fix: ['Look at the line named in the message and the line just above it.', 'Check that every ( [ { and quote has its partner (paste the code into Review and I will check the brackets).', 'A trailing comma, a missing comma between items, or a stray character is the usual cause.'] })],
        [/Maximum call stack size exceeded|RecursionError/i, () => ({ t: 'Too much recursion', why: 'A function kept calling itself and never stopped, until the computer ran out of room for the calls.', fix: ['Make sure there is a base case that returns without calling itself again.', 'Check that every call moves toward the base case (a smaller number, a shorter list).', 'For very deep problems use a loop with your own stack.'] })],
        [/Failed to fetch|NetworkError|net::ERR|CORS|Access-Control-Allow-Origin/i, () => ({ t: 'The request was blocked or failed', why: 'The browser could not reach the address, or the server did not allow your page to read the answer (CORS).', fix: ['Check the address and your connection.', 'For CORS, the server must send an Access-Control-Allow-Origin header; you cannot fix that from the page. Use a server of your own as a go-between.', 'Mixing http and https pages can also be blocked.'] })],
        [/(?:Uncaught )?\(in promise\)|Unhandled(?:Promise)?Rejection/i, () => ({ t: 'A promise failed and nobody caught it', why: 'An async call threw an error, and no .catch or try/catch handled it.', fix: ['Wrap the await in try/catch, or add `.catch(err => ...)`.', 'Read the message under it, it names the real problem.'] })],
        [/Invalid array length|Array buffer allocation failed/i, () => ({ t: 'Impossible array size', why: 'Something asked for an array with a negative, fractional or gigantic length.', fix: ['Print the number you pass to `new Array(...)` or `Array.from({ length })`.'] })],
        [/NaN/, () => ({ t: 'NaN (not a number)', why: 'A calculation got something that is not a number, like text, undefined, or empty input.', fix: ['Print each value before the math.', 'Convert on purpose: `Number(text)`, and check with `Number.isNaN(x)`.'] })],
        [/IndentationError|unexpected indent|expected an indented block/i, () => ({ t: 'Python indentation error', why: 'Python uses the spaces at the start of lines to know what belongs together. They do not line up here.', fix: ['Use 4 spaces for each level and never mix tabs and spaces.', 'After a line ending with a colon (:) the next line must be indented.'] })],
        [/NameError: name '(\w+)' is not defined/i, (m) => ({ t: m[1] + ' is not defined', why: 'Python has no variable or function called ' + m[1] + ' at that point.', fix: ['Check the spelling.', 'Create it before using it, or import it: `import ' + m[1] + '`.'] })],
        [/KeyError: ['"]?(.+?)['"]?$/im, (m) => ({ t: 'Missing key ' + m[1], why: 'You looked up the key ' + m[1] + ' in a dictionary that does not have it.', fix: ['Use `d.get(' + m[1] + ', default)` to avoid the error.', 'Or check first: `if ' + m[1] + ' in d:`.'] })],
        [/IndexError: (?:list|string|tuple) index out of range/i, () => ({ t: 'Index out of range', why: 'You asked for a position that is past the end of the list.', fix: ['Remember lists start at 0, so the last position is len(x) - 1.', 'Check `len(x)` before indexing, or loop with `for item in x`.'] })],
        [/ModuleNotFoundError: No module named ['"](.+?)['"]/i, (m) => ({ t: 'Missing module ' + m[1], why: 'Python cannot find ' + m[1] + ': it is not installed, or you are in a different environment.', fix: ['Install it: `pip install ' + m[1].split('.')[0] + '`.', 'Check you are using the same Python where you installed it.', 'If it is your own file, it must be in the same folder.'] })],
        [/TypeError: unsupported operand type\(s\) for (.+?): '(\w+)' and '(\w+)'/i, (m) => ({ t: 'Mixing ' + m[2] + ' and ' + m[3], why: 'The ' + m[1] + ' operator cannot combine a ' + m[2] + ' with a ' + m[3] + '.', fix: ['Convert one side: `int(text)`, `str(number)`.', 'Print `type(x)` for each value to see what they really are.'] })],
        [/can only concatenate str \(not "(\w+)"\) to str/i, (m) => ({ t: 'Text plus ' + m[1], why: 'You joined text with a ' + m[1] + ' using +.', fix: ['Use an f-string: `f"Total: {value}"`, or `str(value)`.'] })],
        [/ZeroDivisionError/i, () => ({ t: 'Division by zero', why: 'Something was divided by 0.', fix: ['Check the divisor before dividing: `if b != 0:`.'] })],
        [/AttributeError: 'NoneType' object has no attribute '(\w+)'/i, (m) => ({ t: "None has no ." + m[1], why: 'A variable you expected to hold an object holds None (often a function that forgot to return, or a search that found nothing).', fix: ['Print the variable first.', 'Make sure the function returns the value, and check for None before using it.'] })],
        [/SyntaxError: (?:invalid syntax|expected ':'|Missing parentheses)/i, () => ({ t: 'Python syntax error', why: 'A line is not written the way Python needs, often a missing colon, bracket or quote on the line before the one it points to.', fix: ['Look at the named line and the one above it.', 'Lines starting if, for, while, def, class and else must end with a colon.', 'print needs parentheses: print("hi").'] })],
        [/UnboundLocalError/i, () => ({ t: 'Used before it was set', why: 'Inside a function you assigned to a variable that also exists outside, so Python treats it as local and it has no value yet.', fix: ['Pass it in as a parameter, or declare `global name` / `nonlocal name` if you really mean the outer one.'] })],
        [/ReferenceError: Cannot access ['"]?(\w+)['"]? before initialization/i, (m) => ({ t: m[1] + ' used too early', why: 'A let or const variable was used before the line that creates it ran.', fix: ['Move the declaration above where you use it.'] })],
        [/no such column: (\w+)|Unknown column ['"](\w+)['"]/i, (m) => ({ t: 'Unknown column ' + (m[1] || m[2]), why: 'The query names a column that the table does not have.', fix: ['Check the spelling with `PRAGMA table_info(table);` or `DESCRIBE table;`.', 'If you gave the table an alias, use it: `t.' + (m[1] || m[2]) + '`.'] })],
        [/syntax error at or near ['"]?(\w+)|near ['"](\w+)['"]: syntax error/i, (m) => ({ t: 'SQL syntax error', why: 'The query broke the grammar near "' + (m[1] || m[2]) + '".', fix: ['Check commas between columns (and none after the last one), quotes, and keyword spelling.', 'Look at the word just BEFORE the one named.'] })],
        [/EADDRINUSE/i, () => ({ t: 'Port already in use', why: 'Another program (maybe an old copy of this one) is already listening on that port.', fix: ['Stop the other process, or choose another port.'] })],
        [/ENOENT|No such file or directory|FileNotFoundError/i, () => ({ t: 'File not found', why: 'The path points to a file or folder that is not there.', fix: ['Check the spelling and the folder you run the program from.', 'Print the full path you are using.'] })],
        [/Permission denied|EACCES/i, () => ({ t: 'Permission denied', why: 'This user is not allowed to read, write or run that.', fix: ['Check the file permissions and the folder you are writing to.'] })],
        [/Module not found|Cannot find module ['"](.+?)['"]/i, (m) => ({ t: 'Cannot find module ' + (m[1] || ''), why: 'Node cannot find that package or file.', fix: ['Run `npm install` in the project folder.', 'For your own files, the path must start with ./ and be correct.'] })],
    ];
    function decodeError(text) { for (const [rx, f] of ERRORS) { const m = rx.exec(text); if (m) return f(m); } return null; }

    // =============================================================== find functions to test
    function findFunctions(src) {
        const tk = sig(tokenize(src)), fns = [], seen = new Set();
        for (let i = 0; i < tk.length; i++) {
            let name = null, p = null, async = false;
            if (tk[i].v === 'function' && tk[i + 1] && tk[i + 1].t === 'id' && tk[i + 2] && tk[i + 2].v === '(') { name = tk[i + 1].v; p = i + 2; async = !!(tk[i - 1] && tk[i - 1].v === 'async'); }
            else if ((tk[i].v === 'const' || tk[i].v === 'let') && tk[i + 1] && tk[i + 1].t === 'id' && tk[i + 2] && tk[i + 2].v === '=') { let j = i + 3; if (tk[j] && tk[j].v === 'async') { async = true; j++; } if (tk[j] && tk[j].v === 'function') { name = tk[i + 1].v; p = tk[j + 1] && tk[j + 1].v === '(' ? j + 1 : j + 2; } else if (tk[j] && tk[j].v === '(') { let d = 0, k = j; for (; k < tk.length; k++) { if (tk[k].v === '(') d++; else if (tk[k].v === ')') { d--; if (!d) break; } } if (tk[k + 1] && tk[k + 1].v === '=>') { name = tk[i + 1].v; p = j; } } else if (tk[j] && tk[j].t === 'id' && tk[j + 1] && tk[j + 1].v === '=>') { name = tk[i + 1].v; fns.push({ name, params: [tk[j].v], async }); seen.add(name); continue; } }
            if (name && p != null && !seen.has(name)) { const ps = []; let d = 0, cur = []; for (let k = p; k < tk.length; k++) { if (tk[k].v === '(' || tk[k].v === '[' || tk[k].v === '{') d++; else if (tk[k].v === ')' || tk[k].v === ']' || tk[k].v === '}') { d--; if (d === 0) break; } else if (d === 1 && tk[k].v === ',') { ps.push(cur); cur = []; continue; } if (d >= 1 && k > p) cur.push(tk[k]); } if (cur.length) ps.push(cur); fns.push({ name, params: ps.map((x) => (x[0] && x[0].t === 'id' ? x[0].v : x[0] && x[0].v === '...' && x[1] ? x[1].v : 'arg')), async }); seen.add(name); }
        }
        return fns;
    }
    const PROBE = { num: [0, 1, 2, 5, -3, 10, 2.5], str: ['', 'a', 'hello', 'Hello, World!', 'racecar', '  spaced  '], arr: [[], [1], [3, 1, 2], [1, 2, 2, 3], ['b', 'a'], [5, 5, 5]], obj: [{}, { a: 1 }, { a: 1, b: { c: 2 } }], bool: [true, false] };
    function probesFor(name, count) {
        const n = name.toLowerCase();
        if (/^(s|str|string|text|word|name|line|input|sentence|title|msg|message|path|url|query|email|char)$/.test(n) || /(str|text|word|name)$/.test(n)) return PROBE.str;
        if (/^(arr|array|list|items|nums|numbers|values|xs|data|rows|arr1|arr2)$/.test(n) || /(list|arr|items|nums|s)$/.test(n) && !/^(is|has)/.test(n) && n.length > 2 && !/(class|pass|status|address|process|alias)$/.test(n)) return PROBE.arr;
        if (/^(o|obj|object|options|opts|config|map|dict|record|item|user)$/.test(n)) return PROBE.obj;
        if (/^(flag|is\w*|has\w*|enabled|on|ok|reverse|desc)$/.test(n)) return PROBE.bool;
        return PROBE.num;
    }
    function buildProbeCalls(fn, cap) {
        const sets = fn.params.length ? fn.params.map((p) => probesFor(p)) : [[undefined]];
        const calls = []; const pick = (set, k) => set[k % set.length];
        const total = Math.min(cap || 10, Math.max(sets.reduce((m, s) => Math.max(m, s.length), 1), 1) + (sets.length > 1 ? 4 : 0));
        for (let k = 0; k < total; k++) calls.push(fn.params.length ? sets.map((s, i) => pick(s, k + i * (i % 2 ? 2 : 0))) : []);
        // drop duplicates
        const seen = new Set(); return calls.filter((c) => { const key = JSON.stringify(c); if (seen.has(key)) return false; seen.add(key); return true; });
    }
    const WORKER_SRC = `
const out = [];
const fmt = (v) => { try { if (v === undefined) return 'undefined'; if (typeof v === 'function') return '[function]'; if (typeof v === 'bigint') return v + 'n'; if (typeof v === 'number' && !isFinite(v)) return String(v); if (typeof v === 'string') return JSON.stringify(v); return JSON.stringify(v, (k, x) => (typeof x === 'bigint' ? x + 'n' : x === undefined ? '__undef' : x)).replace(/"__undef"/g, 'undefined'); } catch (e) { return String(v); } };
const console = { log: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), error: (...a) => out.push({ k: 'err', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), warn: (...a) => out.push({ k: 'warn', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), info: (...a) => out.push({ k: 'log', t: a.map((x) => (typeof x === 'string' ? x : fmt(x))).join(' ') }), table: (x) => out.push({ k: 'log', t: fmt(x) }) };
onmessage = async (e) => {
  const { mode, code, calls } = e.data;
  try {
    if (mode === 'run') {
      const AsyncFn = Object.getPrototypeOf(async function () {}).constructor;
      const f = new AsyncFn('console', code);
      const r = await f(console);
      postMessage({ ok: true, out, result: r === undefined ? null : fmt(r) });
    } else {
      const names = calls.map((c) => c.name);
      const f = new Function('console', code + '\\n;return {' + names.join(',') + '};');
      const fns = f(console); const rows = [];
      for (const c of calls) {
        for (const args of c.args) {
          const row = { name: c.name, args: fmt(args).slice(1, -1) };
          try { let r = fns[c.name](...args); if (r && typeof r.then === 'function') r = await r; row.res = fmt(r); try { let r2 = fns[c.name](...args); if (r2 && typeof r2.then === 'function') r2 = await r2; row.same = fmt(r2) === row.res; } catch (e2) { row.same = false; } } catch (err) { row.err = (err && err.name ? err.name : 'Error') + ': ' + (err && err.message); }
          rows.push(row);
        }
      }
      postMessage({ ok: true, out, rows });
    }
  } catch (err) { postMessage({ ok: false, out, error: (err && err.name ? err.name : 'Error') + ': ' + (err && err.message), stack: err && err.stack ? String(err.stack).split('\\n').slice(0, 3).join('\\n') : '' }); }
};`;
    function sandbox(payload, ms) {
        return new Promise((resolve) => {
            let w; try { w = new Worker(URL.createObjectURL(new Blob([WORKER_SRC], { type: 'text/javascript' }))); } catch (e) { resolve({ ok: false, error: 'This browser cannot run the sandbox (Web Workers are blocked)', out: [] }); return; }
            const t = setTimeout(() => { w.terminate(); resolve({ ok: false, error: 'Stopped after ' + (ms || 3000) / 1000 + ' seconds: the code is still running (an endless loop, or very slow work)', out: [], timeout: true }); }, ms || 3000);
            w.onmessage = (e) => { clearTimeout(t); w.terminate(); resolve(e.data); };
            w.onerror = (e) => { clearTimeout(t); w.terminate(); resolve({ ok: false, error: 'SyntaxError: ' + (e.message || 'the code could not be read'), out: [] }); e.preventDefault && e.preventDefault(); };
            w.postMessage(payload);
        });
    }
    const run = (code, ms) => sandbox({ mode: 'run', code }, ms);
    async function makeTests(src) {
        const fns = findFunctions(src); if (!fns.length) return { fns, rows: [], none: true };
        const calls = fns.map((f) => ({ name: f.name, args: buildProbeCalls(f, 9) }));
        const r = await sandbox({ mode: 'tests', code: src, calls }, 5000);
        if (!r.ok) return { fns, rows: [], error: r.error };
        // assert block from stable, non-throwing rows
        const asserts = r.rows.filter((x) => !x.err && x.same && x.res !== undefined).map((x) => 'assert.deepStrictEqual(' + x.name + '(' + x.args + '), ' + x.res + ');');
        return { fns, rows: r.rows, asserts };
    }

    root.Coda = { tokenize, lint, autofix, explain, complexity, decodeError, findFunctions, makeTests, run, guessLang, sandbox };
})(typeof window !== 'undefined' ? window : globalThis);
