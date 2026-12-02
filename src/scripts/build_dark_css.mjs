// Dark Keydown style sheets for OpenDB: the same "see-through fades become white" rewrite the documentation's Dark Keydown (docs/kd-dark.js) does at run time,
// done here once, so OpenDB can swap them in on a dark layout without any slow work in the browser.
// Run: node scripts/build_dark_css.mjs   (writes opendb/dark/*.css)
import fs from 'node:fs';
import vm from 'node:vm';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const src = fs.readFileSync(path.join(root, 'docs/kd-dark.js'), 'utf8').replace('window.KdLite = {', 'window.KdLite = { whiten,');
const win = { addEventListener() {}, DOCS_KD_V: '1' };
const sandbox = {
    window: win, console,
    document: { head: { querySelectorAll: () => [], append() {} }, createElement: () => ({}), querySelectorAll: () => [] },
    MutationObserver: class { observe() {} }, matchMedia: () => ({ addEventListener() {} }),
    getComputedStyle: () => ({}), DOMParser: class {}, WeakSet, Set, Map,
};
sandbox.self = sandbox.globalThis = sandbox;
vm.createContext(sandbox);
vm.runInContext(src, sandbox);
const whiten = win.KdLite && win.KdLite.whiten;
if (typeof whiten !== 'function') throw new Error('Could not get whiten() from docs/kd-dark.js');

// text colors for the styles that would be unreadable on a dark page (measured in Chrome, see scripts/dark-ink.css); added at the end of the dark keydown.css files
const INK = '\n' + fs.readFileSync(path.join(root, 'scripts/dark-ink.css'), 'utf8');
const FILES = ['phosphor/keydown.css', 'writeout/poolside-embed.css', 'writeout/annotate-hl.css', 'phosphor/keydown-packs.css'];
// Writeout's own copies of the Keydown sheets, for its Dark Document (it swaps them in while the page is dark): writeout/dark/*.css
const WRITEOUT_FILES = ['writeout/keydown.css', 'writeout/poolside-embed.css', 'writeout/annotate-hl.css'];
const outDir = path.join(root, 'opendb/dark');
fs.mkdirSync(outDir, { recursive: true });
for (const f of FILES) {
    const css = fs.readFileSync(path.join(root, f), 'utf8');
    const out = whiten(css);
    const name = path.basename(f);
    fs.writeFileSync(path.join(outDir, name), out + (name === 'keydown.css' ? INK : ''));
    console.log(name.padEnd(24), css.length, '->', out.length, out === css ? '(no change)' : '(whitened)');
}
const woDir = path.join(root, 'writeout/dark');
fs.mkdirSync(woDir, { recursive: true });
for (const f of WRITEOUT_FILES) {
    const css = fs.readFileSync(path.join(root, f), 'utf8');
    const out = whiten(css);
    fs.writeFileSync(path.join(woDir, path.basename(f)), out + (path.basename(f) === 'keydown.css' ? INK : ''));
    console.log('writeout/dark/' + path.basename(f).padEnd(14), css.length, '->', out.length, out === css ? '(no change)' : '(whitened)');
}
