/* iKD: the interactive Keydown notebook format (Unlicense / CC0).
   An .ikd file is plain Keydown text, so it reads well in any editor and diffs well. Two kinds of cell:

     text cell:  ordinary Keydown lines (headings, chips, tables, anything)
     code cell:  a fenced block that says js (or py, sql, sh ... shown but not run), with optional flags in braces

         ```js {run}
         let x = 21 * 2
         x
         ```
         ::result
         val| 42
         ::end

   Flags: {run} runs with Run all, {hide} hides the code and shows only the result, {manual} is skipped by Run all.
   ::result holds the saved output, one line each: log| text   err| text   val| value   html| markup   table| json rows.
   The file may start with {import ikd} (the Keydown module line) and a front line  {{title = My notebook}} is not needed:
   the first heading is the title.

   This file: parse, serialize, and a Session that runs JavaScript cells one after another in a Web Worker, sharing variables. */
(function (root) {
    'use strict';
    const FENCE = /^```\s*([\w+-]*)\s*(\{[^}]*\})?\s*$/;
    function flagsOf(s) { const f = {}; (s || '').replace(/[{}]/g, '').split(/[\s,]+/).filter(Boolean).forEach((x) => { f[x.toLowerCase()] = true; }); return f; }
    function parse(text) {
        const L = String(text || '').replace(/\r/g, '').split('\n'), cells = []; let buf = [], imports = [];
        const flush = () => { while (buf.length && !buf[buf.length - 1].trim()) buf.pop(); while (buf.length && !buf[0].trim()) buf.shift(); if (buf.length) cells.push({ type: 'text', src: buf.join('\n') }); buf = []; };
        for (let i = 0; i < L.length; i++) {
            const line = L[i];
            if (!cells.length && !buf.length && /^\{import\s+[^}]*\}\s*$/.test(line)) { imports.push(line.trim()); continue; }
            const m = FENCE.exec(line);
            if (m && m[1]) {
                flush(); let j = i + 1; const body = []; while (j < L.length && !/^```\s*$/.test(L[j])) body.push(L[j++]);
                const cell = { type: 'code', lang: m[1].toLowerCase(), flags: flagsOf(m[2]), src: body.join('\n'), out: [] };
                let k = j + 1; while (k < L.length && !L[k].trim()) k++;
                if (k < L.length && /^::result\s*$/.test(L[k])) { k++; while (k < L.length && !/^::end\s*$/.test(L[k])) { const o = /^(log|err|val|html|table)\| ?(.*)$/.exec(L[k]); if (o) cell.out.push({ k: o[1], t: o[2] }); k++; } j = k; }
                cells.push(cell); i = j; continue;
            }
            buf.push(line);
        }
        flush();
        return { imports: imports.length ? imports : ['{import ikd}'], cells };
    }
    function serialize(nb) {
        const parts = [(nb.imports && nb.imports.length ? nb.imports : ['{import ikd}']).join('\n')];
        nb.cells.forEach((c) => {
            if (c.type === 'text') { parts.push(c.src.replace(/\s+$/, '')); return; }
            const fl = Object.keys(c.flags || {}).filter((k) => c.flags[k]); let s = '```' + (c.lang || 'js') + (fl.length ? ' {' + fl.join(' ') + '}' : '') + '\n' + c.src.replace(/\n$/, '') + '\n```';
            if (c.out && c.out.length) s += '\n::result\n' + c.out.map((o) => o.k + '| ' + String(o.t).replace(/\n/g, ' ')).join('\n') + '\n::end';
            parts.push(s);
        });
        return parts.join('\n\n') + '\n';
    }
    const title = (nb) => { for (const c of nb.cells) if (c.type === 'text') { const m = /^#{1,6}\s+(.+)$/m.exec(c.src); if (m) return m[1].replace(/[#*`]/g, '').trim(); } return 'Untitled notebook'; };

    // A cell's code becomes a function body whose top level variables stay alive for the next cell: let, const, var, function and class
    // at the start of a line turn into plain assignments to the worker's global scope; the last line, when it is an expression, is returned as the cell's value.
    function rewrite(code) {
        let src = code.replace(/\r/g, '');
        src = src.replace(/^(?:export\s+)?(?:const|let|var)\s+(\{[^}\n]*\})\s*=\s*(.*?);?\s*$/gm, ';($1 = $2)').replace(/^(?:export\s+)?(?:const|let|var)\s+(\[[^\]\n]*\])\s*=/gm, ';$1 =').replace(/^(?:export\s+)?(?:const|let|var)\s+/gm, '').replace(/^(?:export\s+)?(async\s+)?function(\s*\*?)\s+([A-Za-z_$][\w$]*)\s*\(/gm, (m, a, s, n) => n + ' = ' + (a || '') + 'function' + s + ' ' + n + '(').replace(/^(?:export\s+)?class\s+([A-Za-z_$][\w$]*)/gm, (m, n) => n + ' = class ' + n);
        const lines = src.split('\n'); let li = lines.length - 1; while (li >= 0 && !lines[li].trim()) li--;
        if (li >= 0) {
            const last = lines[li].trim().replace(/;$/, '');
            if (/^[A-Za-z_$(\[\d"'`!+-]/.test(last) && !/^(if|for|while|do|switch|try|return|throw|break|continue|import|await\s+\w+\s*;?$|\}|else|case|default)\b/.test(last) && !/[{,]$/.test(last) && !/^[\w$.]+\s*(=|\+=|-=|\*=|\/=)[^=]/.test(last) && !/^[\w$.]+\s*(\+\+|--)$/.test(last)) {
                const body = lines.slice(0, li).join('\n'); const cand = body + '\nreturn (' + last + '\n);';
                try { const AF = Object.getPrototypeOf(async function () {}).constructor; new AF('console', 'display', cand); return cand; } catch (e) { /* the last line is not a lone expression */ }
            }
        }
        return src;
    }
    const WORKER = `
const esc = (s) => String(s).replace(/[&<>]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
const show = (v, d) => { d = d || 0; if (v === undefined) return 'undefined'; if (v === null) return 'null'; if (typeof v === 'function') return '[function ' + (v.name || '') + ']'; if (typeof v === 'bigint') return v + 'n'; if (typeof v === 'string') return d ? JSON.stringify(v) : v; if (typeof v !== 'object') return String(v); if (v instanceof Error) return v.name + ': ' + v.message; if (v instanceof Map) return 'Map(' + v.size + ') ' + show(Object.fromEntries(v), d + 1); if (v instanceof Set) return 'Set(' + v.size + ') ' + show([...v], d + 1); try { const s = JSON.stringify(v, (k, x) => (typeof x === 'bigint' ? x + 'n' : typeof x === 'function' ? '[function]' : x === undefined ? null : x)); return s.length > 4000 ? s.slice(0, 4000) + '...' : s; } catch (e) { return String(v); } };
let out = [];
const fmt = (a) => a.map((x) => show(x, 0)).join(' ');
const asTable = (v) => Array.isArray(v) && v.length && v.length <= 200 && v.every((r) => r && typeof r === 'object' && !Array.isArray(r)) ? v : null;
const display = (v, kind) => { if (kind === 'html') out.push({ k: 'html', t: String(v) }); else { const t = asTable(v); if (t) out.push({ k: 'table', t: JSON.stringify(t) }); else out.push({ k: 'val', t: show(v, 1) }); } };
const console2 = { log: (...a) => out.push({ k: 'log', t: fmt(a) }), info: (...a) => out.push({ k: 'log', t: fmt(a) }), warn: (...a) => out.push({ k: 'log', t: 'warning: ' + fmt(a) }), error: (...a) => out.push({ k: 'err', t: fmt(a) }), table: (v) => display(v) };
const AF = Object.getPrototypeOf(async function () {}).constructor;
onmessage = async (e) => {
  const { id, code } = e.data; out = [];
  try { const fn = new AF('console', 'display', code); const r = await fn(console2, display); if (r !== undefined) display(r); postMessage({ id, ok: true, out }); }
  catch (err) { out.push({ k: 'err', t: (err && err.name ? err.name : 'Error') + ': ' + (err && err.message) }); postMessage({ id, ok: false, out }); }
};`;
    class Session {
        constructor() { this.n = 0; this.start(); }
        start() { this.w = new Worker(URL.createObjectURL(new Blob([WORKER], { type: 'text/javascript' }))); this.pending = new Map(); this.w.onmessage = (e) => { const p = this.pending.get(e.data.id); if (p) { clearTimeout(p.t); this.pending.delete(e.data.id); p.ok(e.data); } }; }
        restart() { try { this.w.terminate(); } catch (e) { /* gone */ } this.pending.forEach((p) => { clearTimeout(p.t); p.ok({ ok: false, out: [{ k: 'err', t: 'Stopped by a restart' }] }); }); this.start(); }
        run(code, ms) { const id = ++this.n; return new Promise((ok) => { const t = setTimeout(() => { this.pending.delete(id); this.restart(); ok({ ok: false, out: [{ k: 'err', t: 'Stopped after ' + (ms || 10000) / 1000 + ' seconds. The session was restarted, so earlier variables are gone' }], timeout: true }); }, ms || 10000); this.pending.set(id, { ok, t }); this.w.postMessage({ id, code: rewrite(code) }); }); }
        close() { try { this.w.terminate(); } catch (e) { /* gone */ } }
    }
    root.iKD = { parse, serialize, title, rewrite, Session, flagsOf };
})(typeof window !== 'undefined' ? window : globalThis);
