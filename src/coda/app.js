// Coda: the chat, the workbench and the brain that picks the right tool. Everything runs in this browser.
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const C = window.Coda, LS = window.LibSkills;
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const log = $('#log'), code = $('#code'), out = $('#out'), gut = $('#gut'), q = $('#q');
  const LANGS = { js: 'JavaScript', py: 'Python', html: 'HTML', css: 'CSS', sql: 'SQL', sh: 'Shell' };
  function toast(m) { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2200); }

  // ---------- syntax colors ----------
  function hl(src, lang) {
    if (lang === 'js') {
      const toks = C.tokenize(src); let o = '', at = 0, lines = src.split('\n'), pos = [0]; lines.forEach((l) => pos.push(pos[pos.length - 1] + l.length + 1));
      // rebuild by scanning the source again for each token (tokens carry only text and line)
      let i = 0; const cls = { kw: 'k', str: 's', tpl: 's', num: 'n', com: 'c', re: 'r' };
      for (const t of toks) { const j = src.indexOf(t.v, i); if (j < 0) continue; o += esc(src.slice(i, j)); o += cls[t.t] ? '<span class="' + cls[t.t] + '">' + esc(t.v) + '</span>' : esc(t.v); i = j + t.v.length; }
      return o + esc(src.slice(i));
    }
    const kws = { py: 'def class return if elif else for while in not and or is import from as with try except finally raise yield lambda pass break continue None True False async await global', sql: 'SELECT FROM WHERE JOIN LEFT RIGHT INNER ON GROUP BY ORDER HAVING LIMIT OFFSET INSERT INTO VALUES UPDATE SET DELETE CREATE TABLE WITH AS UNION ALL AND OR NOT NULL IN OVER PARTITION CONFLICT DO RECURSIVE', sh: 'if then else fi for do done while in echo cd ls grep find sed xargs mv rm mkdir', css: '', html: '' }[lang] || '';
    const rx = new RegExp('(\\/\\/.*|#.*|--.*|\\/\\*[\\s\\S]*?\\*\\/)|("(?:\\\\.|[^"\\\\\\n])*"|\'(?:\\\\.|[^\'\\\\\\n])*\')|(\\b\\d+(?:\\.\\d+)?\\b)|(\\b(?:' + (kws ? kws.split(' ').join('|') : '(?!)') + ')\\b)', 'gi');
    return esc(src).replace(/&quot;/g, '"').replace(rx, (m, c, s, n, k) => (c ? '<span class="c">' + c + '</span>' : s ? '<span class="s">' + s + '</span>' : n ? '<span class="n">' + n + '</span>' : '<span class="k">' + k + '</span>'));
  }
  function codeBlock(src, lang) {
    const box = document.createElement('div'); box.className = 'code';
    const nm = LANGS[lang] || lang || 'code';
    box.innerHTML = '<div class="ch"><span>' + esc(nm) + '</span><button data-a="copy">Copy</button><button data-a="open">Open in editor</button>' + (lang === 'js' ? '<button data-a="run">Run</button>' : '') + (lang === 'html' ? '<button data-a="preview">Preview</button>' : '') + '</div><pre>' + hl(src, lang) + '</pre>';
    box.addEventListener('click', (e) => {
      const b = e.target.closest('[data-a]'); if (!b) return; const a = b.dataset.a;
      if (a === 'copy') { try { navigator.clipboard.writeText(src); toast('Copied!'); } catch (er) { toast('Could not copy'); } }
      else if (a === 'open') { setCode(src, lang); toast('Opened in the editor'); }
      else if (a === 'run') { setCode(src, 'js'); runCode(); }
      else if (a === 'preview') { let f = box.querySelector('iframe'); if (f) { f.remove(); return; } f = document.createElement('iframe'); f.className = 'pv'; f.setAttribute('sandbox', 'allow-scripts'); f.srcdoc = '<!doctype html><meta charset="utf-8"><body style="margin:12px;font-family:system-ui">' + src + '</body>'; box.append(f); }
    });
    return box;
  }
  // a small renderer for the words in a message: code fences, `code`, **bold**, lists
  function render(md) {
    const wrap = document.createElement('div'); wrap.style.cssText = 'display:flex;flex-direction:column;gap:8px';
    const parts = String(md).split(/(```[\w+-]*\n[\s\S]*?```)/g);
    parts.forEach((p) => {
      const f = /^```([\w+-]*)\n([\s\S]*?)```$/.exec(p);
      if (f) { wrap.append(codeBlock(f[2].replace(/\n$/, ''), f[1] || 'js')); return; }
      if (!p.trim()) return;
      const lines = p.trim().split('\n'); let list = null;
      const inline = (t) => esc(t).replace(/`([^`]+)`/g, '<code class="i">$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>');
      lines.forEach((l) => {
        if (/^\s*[-*]\s+/.test(l)) { if (!list) { list = document.createElement('ul'); wrap.append(list); } const li = document.createElement('li'); li.innerHTML = inline(l.replace(/^\s*[-*]\s+/, '')); list.append(li); }
        else { list = null; if (l.trim()) { const pp = document.createElement('p'); pp.innerHTML = inline(l); wrap.append(pp); } }
      });
    });
    return wrap;
  }

  // ---------- chat plumbing ----------
  function addMe(t) { const d = document.createElement('div'); d.className = 'msg me'; d.textContent = t; log.append(d); log.scrollTop = log.scrollHeight; }
  function addBot(r) {
    const d = document.createElement('div'); d.className = 'msg bot'; d.append(render(r.md || ''));
    if (r.node) { try { d.append(r.node()); } catch (e) { /* skip */ } }
    if (r.actions && r.actions.length) { const a = document.createElement('div'); a.className = 'acts'; r.actions.forEach((x) => { const b = document.createElement('button'); b.className = 'chip'; b.textContent = x.label; b.addEventListener('click', () => { if (x.ask) send(x.ask); else if (x.fn) x.fn(); }); a.append(b); }); d.append(a); }
    log.append(d); log.scrollTop = log.scrollHeight; return d;
  }

  // ---------- the editor ----------
  const curLang = () => { const v = $('#lang').value; return v === 'auto' ? C.guessLang(code.value) : v; };
  function setCode(src, lang) { code.value = src; if (lang === 'js' || lang === 'py') $('#lang').value = lang; else $('#lang').value = 'auto'; gutter(); }
  function gutter(marks) { const n = code.value.split('\n').length; let h = ''; for (let i = 1; i <= n; i++) h += '<i' + (marks && marks[i] ? ' class="' + marks[i] + '"' : '') + '>' + i + '</i>'; gut.innerHTML = h; gut.scrollTop = code.scrollTop; }
  code.addEventListener('input', () => gutter());
  code.addEventListener('scroll', () => { gut.scrollTop = code.scrollTop; });
  code.addEventListener('keydown', (e) => {
    if (e.key === 'Tab') { e.preventDefault(); code.setRangeText('  ', code.selectionStart, code.selectionEnd, 'end'); gutter(); }
    if ((e.metaKey || e.ctrlKey) && e.key === 'Enter') { e.preventDefault(); runCode(); }
  });
  const goLine = (n) => { const ls = code.value.split('\n'); let pos = 0; for (let i = 0; i < n - 1; i++) pos += ls[i].length + 1; code.focus(); code.setSelectionRange(pos, pos + (ls[n - 1] || '').length); code.scrollTop = Math.max(0, (n - 4) * 20.8); };

  // ---------- the tools (each fills the output panel and tells the chat) ----------
  const setOut = (html) => { out.innerHTML = html; out.scrollTop = 0; };
  const consoleHtml = (lines) => lines.length ? '<div class="cons">' + lines.map((l) => '<div class="' + (l.k === 'err' ? 'e' : l.k === 'warn' ? 'w' : '') + '">' + esc(l.t) + '</div>').join('') + '</div>' : '';
  async function runCode() {
    const src = code.value; if (!src.trim()) { toast('Write or paste some code first'); return { ok: false, empty: true }; }
    const lang = curLang();
    if (lang === 'py') { setOut('<h4>Run</h4><div class="hint">I can run JavaScript inside your browser, safely. Python needs a Python on your computer, so for Python I can review, explain, find mistakes and write code, but not run it.</div>'); return { ok: false, py: true }; }
    if (lang === 'html') { setOut('<h4>Preview</h4><iframe class="pv" sandbox="allow-scripts"></iframe>'); out.querySelector('iframe').srcdoc = '<!doctype html><meta charset="utf-8"><body style="margin:12px;font-family:system-ui">' + src + '</body>'; return { ok: true }; }
    setOut('<h4>Run</h4><div class="hint">Running...</div>');
    const r = await C.run(src, 3000);
    let h = '<h4>Run</h4>' + consoleHtml(r.out || []);
    if (r.ok) h += (r.result != null ? '<div class="cons"><span class="ok">returned</span> ' + esc(r.result) + '</div>' : '') + (!(r.out || []).length && r.result == null ? '<div class="hint">It ran and finished with nothing to show. Use console.log(...) to print.</div>' : '');
    else { h += '<div class="cons"><div class="e">' + esc(r.error) + '</div>' + (r.stack ? '<div style="opacity:.7">' + esc(r.stack) + '</div>' : '') + '</div>'; const d = C.decodeError(r.error); if (d) h += '<div class="hint"><b>' + esc(d.t) + '.</b> ' + esc(d.why) + '</div>'; }
    setOut(h); return r;
  }
  function review() {
    const src = code.value; if (!src.trim()) { toast('Write or paste some code first'); return null; }
    const { lang, issues } = C.lint(src, curLang()); const marks = {}; issues.forEach((x) => { const m = x.sev === 'error' ? 'err' : x.sev; if (!marks[x.line] || m === 'err') marks[x.line] = m; }); gutter(marks);
    const cnt = (s) => issues.filter((x) => x.sev === s).length;
    let h = '<h4>Review (' + (LANGS[lang] || lang) + ')</h4>';
    if (lang !== 'js' && lang !== 'py') h += '<div class="hint">I only check JavaScript and Python so far.</div>';
    else if (!issues.length) h += '<div class="ok">Nothing found! No obvious mistakes, unused names or risky patterns.</div>';
    else { h += '<div style="margin-bottom:6px">' + cnt('error') + ' errors, ' + cnt('warn') + ' warnings, ' + cnt('info') + ' hints</div>' + issues.map((x) => '<div class="iss"><span class="sev ' + x.sev + '">' + x.sev + '</span><div>' + esc(x.msg) + ' <a data-l="' + x.line + '">line ' + x.line + '</a></div></div>').join(''); }
    setOut(h); return { lang, issues };
  }
  function fix() {
    const src = code.value; const { issues } = C.lint(src, curLang()); const r = C.autofix(src, issues);
    if (!r.count) { setOut('<h4>Fix</h4><div class="hint">There is nothing I can fix automatically. Press Review to see what to look at by hand.</div>'); return { n: 0 }; }
    code.value = r.code; gutter(); review();
    out.insertAdjacentHTML('afterbegin', '<div class="ok" style="margin-bottom:8px">Fixed ' + r.count + ' thing' + (r.count === 1 ? '' : 's') + ' in the editor (== to ===, var to let, console.log lines removed, and so on). The rest needs your judgment.</div>'); return { n: r.count };
  }
  function explainIt() {
    const src = code.value; if (!src.trim()) { toast('Write or paste some code first'); return null; }
    const r = C.explain(src, curLang()); setOut('<h4>Explain, line by line</h4>' + (r.length ? '<table class="t">' + r.map((x) => '<tr><td><a data-l="' + x.line + '" style="color:var(--hi);cursor:pointer">' + x.line + '</a></td><td>' + esc(x.code.length > 60 ? x.code.slice(0, 58) + '...' : x.code) + '</td><td style="font-family:var(--ui)">' + esc(x.text) + '</td></tr>').join('') + '</table>' : '<div class="hint">I could not read that code. Is it JavaScript or Python?</div>')); return r;
  }
  function big() {
    const src = code.value; if (!src.trim()) { toast('Write or paste some code first'); return null; }
    if (curLang() !== 'js') { setOut('<h4>Big-O</h4><div class="hint">I can estimate speed for JavaScript functions so far.</div>'); return []; }
    const r = C.complexity(src); setOut('<h4>How fast does it grow?</h4>' + (r.length ? '<table class="t">' + r.map((x) => '<tr><td><b>' + esc(x.name) + '</b></td><td>' + esc(x.big) + '</td><td style="font-family:var(--ui)">' + esc(x.why) + '</td></tr>').join('') + '</table><div class="hint">An estimate from the shape of the code (loops, recursion, sorts). It does not know how big your data is.</div>' : '<div class="hint">I found no named functions to look at.</div>')); return r;
  }
  async function tests() {
    const src = code.value; if (!src.trim()) { toast('Write or paste some code first'); return null; }
    if (curLang() !== 'js') { setOut('<h4>Tests</h4><div class="hint">I can write tests by running JavaScript functions. For Python, paste it into a JavaScript-free test file by hand, or ask me for the pattern.</div>'); return null; }
    setOut('<h4>Tests</h4><div class="hint">Trying your functions with different inputs...</div>');
    const r = await C.makeTests(src);
    if (r.none) { setOut('<h4>Tests</h4><div class="hint">I found no functions to test. Write a function like <code class="i">function add(a, b) { ... }</code> first.</div>'); return r; }
    if (r.error) { setOut('<h4>Tests</h4><div class="cons"><div class="e">' + esc(r.error) + '</div></div>'); return r; }
    let h = '<h4>What your functions really do</h4><table class="t"><tr><th>Call</th><th>Result</th></tr>' + r.rows.map((x) => '<tr><td>' + esc(x.name + '(' + x.args + ')') + '</td><td class="' + (x.err ? 'bad' : x.same === false ? 'warn' : '') + '">' + esc(x.err ? 'throws ' + x.err : x.res) + (x.same === false && !x.err ? ' (a different answer the second time!)' : '') + '</td></tr>').join('') + '</table>';
    const odd = r.rows.filter((x) => x.err || x.res === 'undefined' || x.res === 'null' || /NaN/.test(x.res || '')); if (odd.length) h += '<div style="margin-bottom:8px"><b>Look at these:</b> ' + odd.length + ' call' + (odd.length === 1 ? '' : 's') + ' threw an error or gave undefined, null or NaN. Is that what you want for those inputs?</div>';
    if (r.asserts.length) h += '<h4>Test code (these pass right now, so they will catch changes)</h4><div class="cons">' + esc('import assert from "node:assert";\n' + r.asserts.join('\n')) + '</div>';
    setOut(h); return r;
  }
  out.addEventListener('click', (e) => { const a = e.target.closest('[data-l]'); if (a) goLine(+a.dataset.l); });
  document.querySelectorAll('.bar .b').forEach((b) => b.addEventListener('click', () => { const t = b.dataset.t; if (t === 'lm') { completeLM().catch((e) => setOut('<h4>Language model</h4><div class="hint">' + esc(e.message) + '</div>')); return; } ({ run: runCode, review, fix, explain: explainIt, tests, big })[t](); }));


  // ---------- the language model (a small byte-level transformer, trained on Colab, running right here) ----------
  let lmModel = null, lmTried = false, lmBusy = false;
  async function loadLM() {
    if (lmModel) return lmModel;
    if (!window.CodaLM) throw new Error('lm.js did not load');
    setOut('<h4>Language model</h4><div class="hint">Loading the model...</div>');
    try { lmModel = await window.CodaLM.load('/coda/lm/'); }
    catch (e) { lmTried = true; throw new Error('The language model is not installed yet. Train it with coda/lm/coda_lm_colab.ipynb on Google Colab, then put coda-lm.json and coda-lm.bin in coda/lm/.'); }
    if (lmModel.selfcheck && !lmModel.selfcheck.ok) { const g = lmModel.selfcheck; lmModel = null; throw new Error('The model files do not agree with the browser engine (self check failed), so I will not use them.'); }
    return lmModel;
  }
  const extFor = (l) => ({ js: 'js', py: 'py', html: 'html', css: 'css', sql: 'sql', sh: 'sh' }[l] || 'js');
  async function completeLM(promptText) {
    if (lmBusy) { toast('The model is still thinking'); return null; }
    lmBusy = true;
    try {
      const m = await loadLM();
      const lang = curLang(); const body = promptText != null ? promptText : code.value.slice(0, code.selectionStart != null && document.activeElement === code ? code.selectionStart : code.value.length);
      const prompt = '### snippet.' + extFor(lang) + '\n' + body;
      const N = 3, cands = [];
      for (let i = 0; i < N; i++) {
        setOut('<h4>Language model</h4><div class="hint">Writing option ' + (i + 1) + ' of ' + N + '...</div>' + (cands.length ? '<div class="cons">' + esc(cands[cands.length - 1].text.slice(0, 200)) + '</div>' : ''));
        const text = await window.CodaLM.generate(m, prompt, { max: 220, temp: i === 0 ? 0.5 : 0.8, topK: 40, topP: 0.95, stop: ['\n### ', '\n\n\n'] });
        const full = body + text; let score = 0, notes = [];
        if (lang === 'js') { const r = C.lint(full, 'js'); const e = r.issues.filter((x) => x.sev === 'error').length, w = r.issues.filter((x) => x.sev === 'warn' && x.rule !== 'unused').length; score = e * 5 + w; if (e) notes.push(e + ' error' + (e === 1 ? '' : 's')); if (w) notes.push(w + ' warning' + (w === 1 ? '' : 's')); }
        else if (lang === 'py') { const r = C.lint(full, 'py'); const e = r.issues.filter((x) => x.sev === 'error').length; score = e * 5; if (e) notes.push(e + ' problem' + (e === 1 ? '' : 's')); }
        if (!text.trim()) score += 50;
        cands.push({ text, score, notes });
      }
      cands.sort((a, b) => a.score - b.score);
      let h = '<h4>Language model options (best first)</h4><div class="hint" style="margin-bottom:8px">I wrote ' + N + ' versions and ranked them with my own checks. A small model makes mistakes, so read before you keep.</div>';
      h += cands.map((c, i) => '<div class="code" style="margin-bottom:10px"><div class="ch"><span>Option ' + (i + 1) + (c.notes.length ? ' (' + esc(c.notes.join(', ')) + ')' : lang === 'js' || lang === 'py' ? ' (my checks found nothing)' : '') + '</span><button data-ins="' + i + '">Insert</button></div><pre>' + hl(c.text, lang) + '</pre></div>').join('');
      setOut(h); out.querySelectorAll('[data-ins]').forEach((b) => b.addEventListener('click', () => { const t = cands[+b.dataset.ins].text; const at = document.activeElement === code ? code.selectionStart : code.value.length; code.setRangeText(t, at, at, 'end'); gutter(); toast('Inserted'); }));
      return cands;
    } finally { lmBusy = false; }
  }

  // ---------- the brain ----------
  const STOP = new Set('a an the to of in on for and or with how do i can you me my is it that this write make create show give need want please code function using use of from as be what some'.split(' '));
  const stem = (w) => w.replace(/(ing|ed|es|s)$/, (m, x, off) => (off > 3 ? '' : m));
  const words = (t) => t.toLowerCase().replace(/[^a-z0-9+#' ]+/g, ' ').split(/\s+/).filter(Boolean);
  function find(text) {
    const qw = words(text).map(stem), qs = new Set(qw), content = qw.filter((w) => !STOP.has(w));
    const has = (w) => qs.has(w) || qw.some((x) => x.length > 3 && w.length > 3 && (x.startsWith(w) || w.startsWith(x)));
    const res = LS.shelf.map((p) => {
      let sc = 0;
      p.kw.forEach((k) => { let kw = words(k).map(stem); const real = kw.filter((w) => !STOP.has(w)); if (real.length) kw = real; const m = kw.filter(has).length; if (m === kw.length) { sc += 4 * kw.length; if (content[0] && kw.indexOf(content[0]) >= 0) sc += 1.5; } else if (kw.length > 1 && m > 0) sc += m; });
      words(p.title).map(stem).forEach((w) => { if (w.length > 3 && !STOP.has(w) && has(w)) sc += 1; });
      if (content.indexOf(stem(p.id)) >= 0) sc += 3;
      return { p, sc };
    }).filter((x) => x.sc > 0).sort((a, b) => b.sc - a.sc);
    return res;
  }
  const wantLang = (t) => { const l = t.toLowerCase(); return /\b(python|py)\b/.test(l) ? 'py' : /\b(javascript|js|node)\b/.test(l) ? 'js' : /\bsql\b/.test(l) ? 'sql' : /\b(bash|shell|terminal|command line)\b/.test(l) ? 'sh' : /\bcss\b/.test(l) ? 'css' : /\bhtml\b/.test(l) ? 'html' : null; };
  const looksLikeCode = (t) => /```/.test(t) || (t.split('\n').length > 2 && /[{};=()]|^\s*(def|class|import|for|if|return)\b/m.test(t)) || (/\b(function|const|let|var|def|class|console\.log|print\()\b/.test(t) && /[(){};=]/.test(t) && t.length > 28);
  const extractCode = (t) => { const f = /```[\w+-]*\n?([\s\S]*?)```/.exec(t); return f ? f[1].replace(/\n$/, '') : null; };
  let lastGen = null;
  function answerGen(text, forceLang) {
    const found = find(text);
    if (!found.length || found[0].sc < 4) return null;
    const top = found[0].p; let lang = forceLang || wantLang(text);
    const have = ['js', 'py', 'html', 'css', 'sql', 'sh'].filter((l) => top[l]);
    if (!lang || !top[lang]) lang = top.js ? 'js' : have[0];
    let src = top[lang];
    const missing = forceLang && !top[forceLang] ? forceLang : (wantLang(text) && !top[wantLang(text)] ? wantLang(text) : null);
    const nm = /\b(?:called|named|name it)\s+([a-zA-Z_]\w*)/.exec(text); const fn = /(?:function|def)\s+([A-Za-z_]\w*)|const\s+([A-Za-z_]\w*)\s*=/.exec(src);
    if (nm && fn) { const old = fn[1] || fn[2]; src = src.split(new RegExp('\\b' + old + '\\b', 'g')).join(nm[1]); }
    lastGen = { p: top, lang };
    const others = found.slice(1, 4).filter((x) => x.sc >= Math.max(4, found[0].sc * 0.5));
    const acts = have.filter((l) => l !== lang).map((l) => ({ label: 'In ' + LANGS[l], ask: 'now in ' + ({ js: 'javascript', py: 'python', html: 'html', css: 'css', sql: 'sql', sh: 'bash' })[l] })).concat(others.map((x) => ({ label: x.p.title, ask: 'write ' + x.p.title.toLowerCase() })));
    return { md: (missing ? 'I do not have a ' + LANGS[missing] + ' version of this one yet, so here is the ' + LANGS[lang] + ' one.\n\n' : '') + '**' + top.title + '** in ' + LANGS[lang] + '. ' + top.note + '\n\n```' + lang + '\n' + src + '\n```', actions: acts };
  }
  const CAPS = { md: 'I am **Coda**, a coding assistant that shows its work. Here is what I do:\n\n- **Write code** from a shelf of about 100 patterns in JavaScript, Python, HTML, CSS, SQL and the shell (ask "write a debounce function", "binary search in python", "sql window function")\n- **Review** code and find real mistakes: undefined names, unused variables, == instead of ===, missing await, endless loops, off-by-one loops, unreachable code (JavaScript and Python)\n- **Fix** the safe ones automatically\n- **Explain** code line by line\n- **Run** JavaScript safely in your browser, with a time limit\n- **Write tests** by actually running your functions with many inputs and checking the answers stay the same\n- **Estimate speed** (Big-O) from the shape of your code\n- **Decode error messages** from JavaScript, Python, SQL and Node: paste the error\n\nI am not a language model. I can only write code that is on my shelf, and I say so when it is not, instead of guessing!', actions: [{ label: 'Write a debounce function', ask: 'Write a debounce function' }, { label: 'Binary search in Python', ask: 'binary search in python' }, { label: 'Explain an error', ask: "TypeError: Cannot read properties of undefined (reading 'name')" }] };
  async function brain(text) {
    const t = text.trim(), low = t.toLowerCase();
    // 1. code in the message or in the editor, plus a verb
    const pasted = extractCode(t) || (looksLikeCode(t) ? t : null);
    const verb = /\b(review|lint|check|bugs?|problems?|issues?|wrong|mistakes?|errors?)\b/.test(low) ? 'review' : /\b(fix|repair|clean ?up|autofix|tidy)\b/.test(low) ? 'fix' : /\b(explain|what does|how does|walk me through|understand|describe)\b/.test(low) ? 'explain' : /\b(run|execute|output|try it|what does it print|what does it return)\b/.test(low) ? 'run' : /\b(tests?|unit tests?)\b/.test(low) ? 'tests' : /\b(big ?o|complexity|how fast|performance|speed|slow|optimi[sz]e|efficient)\b/.test(low) ? 'big' : null;
    const refersEditor = /\b(my code|the code|this code|the editor|my function|it)\b/.test(low) || /^(review|fix|explain|run|test|check)\b/.test(low);
    if (pasted && !/^(write|make|create|give|show)\b/.test(low)) {
      const lang = C.guessLang(pasted); setCode(pasted, lang);
      const v = verb || (decodeLike(t) ? null : 'review');
      if (v) return toolReply(v);
    }
    if (verb && (refersEditor || !find(t).length || find(t)[0].sc < 4) && code.value.trim() && !/\b(write|make|create|give|show)\b.*\b(function|code|script)\b/.test(low)) return toolReply(verb);
    if (/^\s*(hi|hello|hey|yo|sup|good (morning|evening|afternoon))\b/.test(low)) return { md: 'Hi! I am Coda. Ask me for code, paste code to review, or paste an error message. Say "what can you do?" for the full list!', actions: [{ label: 'What can you do?', ask: 'What can you do?' }] };
    if (/\b(what can you do|help|abilities|capabilities|who are you|what are you|are you (an? )?(ai|llm|model|chatgpt)|how do you work)\b/.test(low) && t.length < 70) return CAPS;
    if (/\b(thanks|thank you|thx|cheers)\b/.test(low) && t.length < 40) return { md: 'You are welcome! Happy coding!', actions: [] };
    // 2. language switch for the last answer
    const sw = /^\s*(?:now |and |also |what about |show it |do it |same |write it |try it )?(?:in |with |using |as )?(python|py|javascript|js|html|css|sql|bash|shell)(?: too| please| instead)?\s*[?!.]*$/i.exec(t);
    if (sw && lastGen) { const l = wantLang(sw[1]); const r = answerGen(lastGen.p.title + ' ' + lastGen.p.kw[0], l); if (r) return r; }
    // 3. an error message
    const d = C.decodeError(t); if (d && (t.length < 400) && /error|exception|traceback|undefined|not defined|cannot|failed|unexpected|invalid|denied|ENOENT|EADDR|NaN|no such|syntax/i.test(t)) return { md: '**' + d.t + '**\n\n' + d.why + '\n\n**Try this:**\n' + d.fix.map((x) => '- ' + x).join('\n'), actions: [{ label: 'Open the editor', fn: () => code.focus() }] };
    // 4. generate
    const g = answerGen(t); if (g) return g;
    if (d) return { md: '**' + d.t + '**\n\n' + d.why + '\n\n**Try this:**\n' + d.fix.map((x) => '- ' + x).join('\n'), actions: [] };
    if (/\b(continue|complete|finish|autocomplete)\b.*\b(code|this|it|function)\b|^\/lm\b|\b(language model|lm)\b/.test(low) && code.value.trim()) { try { const c = await completeLM(); return { md: 'I let the language model continue your code and wrote **3 options**. They are in the panel on the right, ranked by my own checks. Read them before you keep one!', actions: [] }; } catch (e) { return { md: e.message }; } }
    // 5. honest fallback
    const near = find(t).slice(0, 4).map((x) => x.p);
    const lmAct = { label: 'Let the language model try', fn: () => { const lang = curLang() === 'py' ? 'py' : 'js'; const cm = lang === 'py' ? '# ' : '// '; setCode(cm + t.replace(/\n/g, ' ') + '\n', lang); code.focus(); completeLM(cm + t.replace(/\n/g, ' ') + '\n').catch((e) => setOut('<h4>Language model</h4><div class="hint">' + esc(e.message) + '</div>')); } };
    const sample = LS.shelf.slice().sort(() => Math.random() - 0.5).slice(0, 5);
    return { md: "I do not have a pattern for that yet, and I would rather tell you than make something up! I write from a shelf of **" + LS.shelf.length + " patterns**" + (near.length ? ', and the closest ones I have are:' : '. A few I know:'), actions: (near.length ? near : sample).map((p) => ({ label: p.title, ask: 'write ' + p.title.toLowerCase() })).concat([lmAct, { label: 'What can you do?', ask: 'What can you do?' }]) };
  }
  const decodeLike = (t) => !!C.decodeError(t) && t.length < 300 && !/\n.*\n/.test(t);
  async function toolReply(v) {
    if (!code.value.trim()) return { md: 'Paste some code into the editor (or into the chat) first, then I can ' + v + ' it!', actions: [] };
    const lang = curLang();
    if (v === 'review') { const r = review(); if (!r) return { md: 'Nothing to review yet!' }; const e = r.issues.filter((x) => x.sev === 'error').length, w = r.issues.filter((x) => x.sev === 'warn').length; return { md: r.issues.length ? 'I looked through your ' + (LANGS[lang] || lang) + ' code and found **' + e + ' error' + (e === 1 ? '' : 's') + '**, **' + w + ' warning' + (w === 1 ? '' : 's') + '** and ' + (r.issues.length - e - w) + ' hint' + (r.issues.length - e - w === 1 ? '' : 's') + '. The list is in the Review panel, and the problem lines are marked in the editor margin!' + (r.issues[0] ? '\n\nFirst up, line ' + r.issues[0].line + ': ' + r.issues[0].msg + '.' : '') : 'I looked through your code and found nothing wrong. It is clean as far as my checks go (they catch common mistakes, not every bug)!', actions: [{ label: 'Fix what you can', ask: 'fix it' }, { label: 'Explain it', ask: 'explain it' }, { label: 'Run it', ask: 'run it' }] }; }
    if (v === 'fix') { const r = fix(); return { md: r.n ? 'Done! I fixed **' + r.n + '** thing' + (r.n === 1 ? '' : 's') + ' and put the new code in the editor. What is left needs a human decision, and it is listed in the panel.' : 'There is nothing I can safely fix on my own. The Review panel lists what to look at by hand!', actions: [{ label: 'Run it', ask: 'run it' }] }; }
    if (v === 'explain') { const r = explainIt(); return { md: r && r.length ? 'Here is your code explained line by line, in the panel on the right (click a line number to jump to it)!' : 'I could not read that as JavaScript or Python.', actions: [{ label: 'Review it', ask: 'review it' }] }; }
    if (v === 'run') { const r = await runCode(); if (r.py) return { md: 'I can only run JavaScript and HTML in the browser. For Python I can review it, explain it and find mistakes!', actions: [{ label: 'Review it', ask: 'review it' }] }; return { md: r.ok ? 'It ran! The output is in the panel on the right.' : r.empty ? 'The editor is empty.' : 'It stopped with an error: **' + (r.error || 'unknown') + '**. The panel explains what it means.', actions: [{ label: 'Review it', ask: 'review it' }, { label: 'Make tests', ask: 'write tests' }] }; }
    if (v === 'tests') { const r = await tests(); return { md: !r ? '' : r.none ? 'I found no functions to test.' : r.error ? 'The code stopped with an error while I tried it: **' + r.error + '**.' : 'I called your ' + r.fns.length + ' function' + (r.fns.length === 1 ? '' : 's') + ' with **' + r.rows.length + '** different inputs and wrote down what they really do. The panel has the table and a test file you can paste into your project!', actions: [{ label: 'Estimate its speed', ask: 'big o' }] }; }
    if (v === 'big') { const r = big(); return { md: r && r.length ? r.map((x) => '**' + x.name + '**: ' + x.big + ', ' + x.why + '.').join('\n\n') : 'I found no named functions to look at.', actions: [] }; }
    return null;
  }
  async function send(text) {
    text = String(text || q.value).trim(); if (!text) return; q.value = ''; q.style.height = ''; $('#sug').style.display = 'none';
    addMe(text);
    const wait = document.createElement('div'); wait.className = 'msg bot'; wait.innerHTML = '<p style="opacity:.6">Thinking...</p>'; log.append(wait); log.scrollTop = log.scrollHeight;
    let r; try { r = await brain(text); } catch (e) { r = { md: 'Something went wrong inside me: ' + e.message }; }
    wait.remove(); if (r && r.md) addBot(r);
  }
  $('#form').addEventListener('submit', (e) => { e.preventDefault(); send(); });
  q.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); } });
  q.addEventListener('input', () => { q.style.height = 'auto'; q.style.height = Math.min(160, q.scrollHeight) + 'px'; });
  ['Write a debounce function', 'Binary search in Python', 'Make a click counter in HTML', 'SQL window function', "TypeError: Cannot read properties of undefined (reading 'x')", 'What can you do?'].forEach((s) => { const b = document.createElement('button'); b.className = 'chip'; b.textContent = s.length > 38 ? s.slice(0, 36) + '...' : s; b.addEventListener('click', () => send(s)); $('#sug').append(b); });
  $('#themebtn').addEventListener('click', (e) => {
    document.querySelectorAll('.pop').forEach((p) => p.remove()); const p = document.createElement('div'); p.className = 'pop'; const r = e.currentTarget.getBoundingClientRect(); p.style.cssText = 'top:' + (r.bottom + 6) + 'px;right:12px';
    window.CodaTheme.list.forEach((x) => { const b = document.createElement('button'); b.textContent = x.n; b.addEventListener('click', () => { window.CodaTheme.set(x.id); p.remove(); }); p.append(b); }); document.body.append(p);
    setTimeout(() => document.addEventListener('click', () => p.remove(), { once: true }), 0);
  });
  addBot({ md: 'Hi, I am **Coda**! I write code from a shelf of ' + LS.shelf.length + ' patterns, and I review, explain, run, test and speed-check code you paste in. I am not a language model: when I do not know something I say so. Try one of the buttons below, or paste some code!', actions: [{ label: 'What can you do?', ask: 'What can you do?' }] });
  gutter();
  window.CodaApp = { brain, find, run: runCode };
})();
