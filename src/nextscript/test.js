// run: node test.js
globalThis.window = globalThis;
const fs = require('fs');
for (const f of ['lib/nwml.js', 'lib/nwss.js', 'lib/wy.js', 'ns.js', 'examples.js']) (0, eval)(fs.readFileSync(f, 'utf8'));
let bad = 0;
for (const [n, s] of Object.entries(NS_EXAMPLES)) {
  const r = NS.compile(s);
  const v = r.ok ? WY.verify(r.program.js) : '';
  const ok = r.ok && !r.errors.length && !v; if (!ok) bad++;
  console.log(ok ? 'PASS' : 'FAIL', n, r.errors.join(' | '), v);
}
for (const [src, want] of [['page:\n    buton "x"\n', /Line 2/], ['state a = 1\n', /page/], ['page:\n    input\n', /needs the name/]]) {
  const r = NS.compile(src), ok = !r.ok && want.test(r.errors.join()); if (!ok) bad++;
  console.log(ok ? 'PASS' : 'FAIL', 'error:', r.errors.join() || '(none)');
}
process.exit(bad ? 1 : 0);
