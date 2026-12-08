// Dark Keydown for Flowbin: the same "see-through fades become white" rewrite the docs' Dark Keydown does at run time (docs/kd-dark.js), done once here,
// on the style sheet that Keydown.js carries inside itself (KEYDOWN_CSS), so Flowbin can swap it in on a dark page without any slow work in the browser.
// Run: node scripts/build_flowbin_dark.mjs   (writes flowbin/keydown-dark.css). Run it again whenever Keydown.js changes.
import fs from 'node:fs';
import vm from 'node:vm';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const js = fs.readFileSync(path.join(root, 'Keydown.js'), 'utf8');
const i = js.indexOf('const KEYDOWN_CSS = '); const j = js.indexOf('\n', i);
const css = JSON.parse(js.slice(i + 'const KEYDOWN_CSS = '.length, j).replace(/;\s*$/, ''));
const src = fs.readFileSync(path.join(root, 'docs/kd-dark.js'), 'utf8').replace('window.KdLite = {', 'window.KdLite = { whiten,');
const win = { addEventListener() {}, DOCS_KD_V: '1' };
const sandbox = { window: win, console, document: { head: { querySelectorAll: () => [], append() {} }, createElement: () => ({}), querySelectorAll: () => [] }, MutationObserver: class { observe() {} }, matchMedia: () => ({ addEventListener() {} }), getComputedStyle: () => ({}), DOMParser: class {}, WeakSet, Set, Map };
sandbox.self = sandbox.globalThis = sandbox; vm.createContext(sandbox); vm.runInContext(src, sandbox);
const whiten = win.KdLite && win.KdLite.whiten; if (typeof whiten !== 'function') throw new Error('Could not get whiten() from docs/kd-dark.js');
const INK = '\n' + fs.readFileSync(path.join(root, 'scripts/dark-ink.css'), 'utf8') + '\n' + fs.readFileSync(path.join(root, 'scripts/dark-kdx.css'), 'utf8');
const out = whiten(css) + INK;
fs.writeFileSync(path.join(root, 'flowbin/keydown-dark.css'), out);
console.log('flowbin/keydown-dark.css', css.length, '->', out.length, out === css + INK ? '(no change)' : '(whitened)');
