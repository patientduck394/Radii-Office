# radix: js
# iKD: the interactive Keydown notebook format (Unlicense / CC0).
# An .ikd file is plain Keydown text, so it reads well in any editor and diffs well. Two kinds of cell:
#
# text cell:  ordinary Keydown lines (headings, chips, tables, anything)
# code cell:  a fenced block that says js (or py, sql, sh ... shown but not run), with optional flags in braces
#
# ```js {run}
# let x = 21 * 2
# x
# ```
# ::result
# val| 42
# ::end
#
# Flags: {run} runs with Run all, {hide} hides the code and shows only the result, {manual} is skipped by Run all.
# ::result holds the saved output, one line each: log| text   err| text   val| value   html| markup   table| json rows.
# The file may start with {import ikd} (the Keydown module line) and a front line  {{title = My notebook}} is not needed:
# the first heading is the title.
#
# This file: parse, serialize, and a Session that runs JavaScript cells one after another in a Web Worker, sharing variables.
def _cboyel_1(root):
    js("'use strict'")
    FENCE = regex("^```\\s*([\\w+-]*)\\s*(\\{[^}]*\\})?\\s*$", "")
    def flagsOf(s):
        f = {}
        @arrow
        def _cboyel_2(x):
            f[x.toLowerCase()] = True
        (s or "").replace(regex("[{}]", "g"), "").split(regex("[\\s,]+", "")).filter(Boolean).forEach(_cboyel_2)
        return f
    def parse(text):
        L = String(text or "").replace(regex("\\r", "g"), "").split("\n")
        cells = []
        buf = []
        imports = []
        @arrow
        def _cboyel_3():
            while buf.length and (not buf[buf.length - 1].trim()):
                buf.pop()
            while buf.length and (not buf[0].trim()):
                buf.shift()
            if buf.length:
                cells.push({"type": "text", "src": buf.join("\n")})
            buf = []
        flush = _cboyel_3
        cfor let i = 0; i < L.length; i += 1:
            const line = L[i]
            if ((not cells.length) and (not buf.length)) and regex("^\\{import\\s+[^}]*\\}\\s*$", "").test(line):
                imports.push(line.trim())
                continue
            const m = FENCE.exec(line)
            if m and m[1]:
                flush()
                let j = i + 1
                const body = []
                while (j < L.length) and (not regex("^```\\s*$", "").test(L[j])):
                    js(r"""body.push(L[j++]);""")
                const cell = {"type": "code", "lang": m[1].toLowerCase(), "flags": flagsOf(m[2]), "src": body.join("\n"), "out": []}
                let k = j + 1
                while (k < L.length) and (not L[k].trim()):
                    k += 1
                if (k < L.length) and regex("^::result\\s*$", "").test(L[k]):
                    k += 1
                    while (k < L.length) and (not regex("^::end\\s*$", "").test(L[k])):
                        const o = regex("^(log|err|val|html|table)\\| ?(.*)$", "").exec(L[k])
                        if o:
                            cell.out.push({"k": o[1], "t": o[2]})
                        k += 1
                    j = k
                cells.push(cell)
                i = j
                continue
            buf.push(line)
        flush()
        return {"imports": imports if imports.length else ["{import ikd}"], "cells": cells}
    def serialize(nb):
        parts = [(nb.imports if (nb.imports and nb.imports.length) else ["{import ikd}"]).join("\n")]
        @arrow
        def _cboyel_4(c):
            if c.type == "text":
                parts.push(c.src.replace(regex("\\s+$", ""), ""))
                return
            fl = Object.keys(c.flags or {}).filter(lambda k: c.flags[k])
            s = (((("```" + (c.lang or "js")) + (((" {" + fl.join(" ")) + "}") if fl.length else "")) + "\n") + c.src.replace(regex("\\n$", ""), "")) + "\n```"
            if c.out and c.out.length:
                s += ("\n::result\n" + c.out.map(lambda o: (o.k + "| ") + String(o.t).replace(regex("\\n", "g"), " ")).join("\n")) + "\n::end"
            parts.push(s)
        nb.cells.forEach(_cboyel_4)
        return parts.join("\n\n") + "\n"
    @arrow
    def _cboyel_5(nb):
        for c in nb.cells:
            if c.type == "text":
                const m = regex("^#{1,6}\\s+(.+)$", "m").exec(c.src)
                if m:
                    return m[1].replace(regex("[#*`]", "g"), "").trim()
        return "Untitled notebook"
    title = _cboyel_5
    # A cell's code becomes a function body whose top level variables stay alive for the next cell: let, const, var, function and class
    # at the start of a line turn into plain assignments to the worker's global scope; the last line, when it is an expression, is returned as the cell's value.
    def rewrite(code):
        src = code.replace(regex("\\r", "g"), "")
        src = src.replace(regex("^(?:export\\s+)?(?:const|let|var)\\s+(\\{[^}\\n]*\\})\\s*=\\s*(.*?);?\\s*$", "gm"), ";($1 = $2)").replace(regex("^(?:export\\s+)?(?:const|let|var)\\s+(\\[[^\\]\\n]*\\])\\s*=", "gm"), ";$1 =").replace(regex("^(?:export\\s+)?(?:const|let|var)\\s+", "gm"), "").replace(regex("^(?:export\\s+)?(async\\s+)?function(\\s*\\*?)\\s+([A-Za-z_$][\\w$]*)\\s*\\(", "gm"), lambda m, a, s, n: ((((((n + " = ") + (a or "")) + "function") + s) + " ") + n) + "(").replace(regex("^(?:export\\s+)?class\\s+([A-Za-z_$][\\w$]*)", "gm"), lambda m, n: (n + " = class ") + n)
        lines = src.split("\n")
        li = lines.length - 1
        while (li >= 0) and (not lines[li].trim()):
            li -= 1
        if li >= 0:
            const last = lines[li].trim().replace(regex(";$", ""), "")
            if (((regex("^[A-Za-z_$(\\[\\d\"'`!+-]", "").test(last) and (not regex("^(if|for|while|do|switch|try|return|throw|break|continue|import|await\\s+\\w+\\s*;?$|\\}|else|case|default)\\b", "").test(last))) and (not regex("[{,]$", "").test(last))) and (not regex("^[\\w$.]+\\s*(=|\\+=|-=|\\*=|\\/=)[^=]", "").test(last))) and (not regex("^[\\w$.]+\\s*(\\+\\+|--)$", "").test(last)):
                const body = lines.slice(0, li).join("\n")
                const cand = ((body + "\nreturn (") + last) + "\n);"
                try:
                    async def _cboyel_6():
                        pass
                    const AF = Object.getPrototypeOf(_cboyel_6).constructor
                    new AF("console", "display", cand)
                    return cand
                except Exception as e:
                    # the last line is not a lone expression
                    pass
        return src
    WORKER = "\nconst esc = (s) => String(s).replace(/[&<>]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));\nconst show = (v, d) => { d = d || 0; if (v === undefined) return 'undefined'; if (v === null) return 'null'; if (typeof v === 'function') return '[function ' + (v.name || '') + ']'; if (typeof v === 'bigint') return v + 'n'; if (typeof v === 'string') return d ? JSON.stringify(v) : v; if (typeof v !== 'object') return String(v); if (v instanceof Error) return v.name + ': ' + v.message; if (v instanceof Map) return 'Map(' + v.size + ') ' + show(Object.fromEntries(v), d + 1); if (v instanceof Set) return 'Set(' + v.size + ') ' + show([...v], d + 1); try { const s = JSON.stringify(v, (k, x) => (typeof x === 'bigint' ? x + 'n' : typeof x === 'function' ? '[function]' : x === undefined ? null : x)); return s.length > 4000 ? s.slice(0, 4000) + '...' : s; } catch (e) { return String(v); } };\nlet out = [];\nconst fmt = (a) => a.map((x) => show(x, 0)).join(' ');\nconst asTable = (v) => Array.isArray(v) && v.length && v.length <= 200 && v.every((r) => r && typeof r === 'object' && !Array.isArray(r)) ? v : null;\nconst display = (v, kind) => { if (kind === 'html') out.push({ k: 'html', t: String(v) }); else { const t = asTable(v); if (t) out.push({ k: 'table', t: JSON.stringify(t) }); else out.push({ k: 'val', t: show(v, 1) }); } };\nconst console2 = { log: (...a) => out.push({ k: 'log', t: fmt(a) }), info: (...a) => out.push({ k: 'log', t: fmt(a) }), warn: (...a) => out.push({ k: 'log', t: 'warning: ' + fmt(a) }), error: (...a) => out.push({ k: 'err', t: fmt(a) }), table: (v) => display(v) };\nconst AF = Object.getPrototypeOf(async function () {}).constructor;\nonmessage = async (e) => {\n  const { id, code } = e.data; out = [];\n  try { const fn = new AF('console', 'display', code); const r = await fn(console2, display); if (r !== undefined) display(r); postMessage({ id, ok: true, out }); }\n  catch (err) { out.push({ k: 'err', t: (err && err.name ? err.name : 'Error') + ': ' + (err && err.message) }); postMessage({ id, ok: false, out }); }\n};"
    class Session:
        def constructor():
            this.n = 0
            this.start()
        def start():
            this.w = new Worker(URL.createObjectURL(new Blob([WORKER], {"type": "text/javascript"})))
            this.pending = new Map()
            @arrow
            def _cboyel_7(e):
                p = this.pending.get(e.data.id)
                if p:
                    clearTimeout(p.t)
                    this.pending.delete(e.data.id)
                    p.ok(e.data)
            this.w.onmessage = _cboyel_7
        def restart():
            try:
                this.w.terminate()
            except Exception as e:
                # gone
                pass
            @arrow
            def _cboyel_8(p):
                clearTimeout(p.t)
                p.ok({"ok": False, "out": [{"k": "err", "t": "Stopped by a restart"}]})
            this.pending.forEach(_cboyel_8)
            this.start()
        def run(code, ms):
            js(r"""const id = ++this.n;""")
            declare id
            @arrow
            def _cboyel_9(ok):
                @arrow
                def _cboyel_10():
                    this.pending.delete(id)
                    this.restart()
                    ok({"ok": False, "out": [{"k": "err", "t": ("Stopped after " + ((ms or 10000) / 1000)) + " seconds. The session was restarted, so earlier variables are gone"}], "timeout": True})
                t = setTimeout(_cboyel_10, ms or 10000)
                this.pending.set(id, {"ok": ok, "t": t})
                this.w.postMessage({"id": id, "code": rewrite(code)})
            return new Promise(_cboyel_9)
        def close():
            try:
                this.w.terminate()
            except Exception as e:
                # gone
                pass
    root.iKD = {"parse": parse, "serialize": serialize, "title": title, "rewrite": rewrite, "Session": Session, "flagsOf": flagsOf}
_cboyel_1(window if ((typeof(window)) != "undefined") else globalThis)
