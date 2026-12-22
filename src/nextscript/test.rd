# radix: js
# run: node test.js
globalThis.window = globalThis
fs = require("fs")
for f in ["lib/nwml.js", "lib/nwss.js", "lib/wy.js", "ns.js", "examples.js"]:
    js(r"""(0, eval)(fs.readFileSync(f, 'utf8'));""")
bad = 0
for n, s in Object.entries(NS_EXAMPLES):
    const r = NS.compile(s)
    const v = WY.verify(r.program.js) if r.ok else ""
    const ok = (r.ok and (not r.errors.length)) and (not v)
    if not ok:
        bad += 1
    console.log("PASS" if ok else "FAIL", n, r.errors.join(" | "), v)
for src, want in [["page:\n    buton \"x\"\n", regex("Line 2", "")], ["state a = 1\n", regex("page", "")], ["page:\n    input\n", regex("needs the name", "")]]:
    const r = NS.compile(src)
    const ok = (not r.ok) and want.test(r.errors.join())
    if not ok:
        bad += 1
    console.log("PASS" if ok else "FAIL", "error:", r.errors.join() or "(none)")
process.exit(1 if bad else 0)
