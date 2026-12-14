// iKD Notebook: text cells in Keydown and JavaScript cells that run in a shared session.
(() => {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const K = window.iKD, KEY = 'ikd-notebook';
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const toast = (m) => { const t = document.createElement('div'); t.className = 'toast'; t.textContent = m; document.body.append(t); setTimeout(() => t.remove(), 2200); };
  const WELCOME = `{import ikd}

# Welcome to iKD notebooks

An **iKD** notebook is one plain-text file that mixes Keydown writing with code you can run. Click this text to edit it, and press **Shift+Enter** in a code cell to run it.

\`\`\`js {run}
const prices = { apple: 1.2, pear: 0.8, plum: 2.5 }
Object.entries(prices).map(([name, price]) => ({ name, price, withTax: +(price * 1.2).toFixed(2) }))
\`\`\`

Variables stay alive from one cell to the next, so this cell can use \`prices\`:

\`\`\`js {run}
const total = Object.values(prices).reduce((a, b) => a + b, 0)
console.log("Total:", total)
total * 2
\`\`\`

%milk.G(Tip) Use \`display(html, "html")\` to show your own markup.
`;
  let nb, session = new K.Session(), sel = 0, saveT = 0, ids = 0;
  const load = () => { try { const t = localStorage.getItem(KEY); if (t) return JSON.parse(t); } catch (e) { /* new */ } return { name: '', text: WELCOME }; };
  const st = load(); nb = K.parse(st.text); $('#name').value = st.name || K.title(nb);
  const save = () => { clearTimeout(saveT); saveT = setTimeout(() => { try { localStorage.setItem(KEY, JSON.stringify({ name: $('#name').value, text: K.serialize(nb) })); } catch (e) { toast('Could not save: the browser is full'); } }, 400); };
  const grow = (ta) => { ta.style.height = 'auto'; ta.style.height = ta.scrollHeight + 'px'; };

  function outHtml(o) {
    if (o.k === 'table') { try { const rows = JSON.parse(o.t), cols = [...new Set(rows.flatMap((r) => Object.keys(r)))]; return '<table><tr>' + cols.map((c) => '<th>' + esc(c) + '</th>').join('') + '</tr>' + rows.map((r) => '<tr>' + cols.map((c) => '<td>' + esc(r[c] === undefined ? '' : typeof r[c] === 'object' ? JSON.stringify(r[c]) : r[c]) + '</td>').join('') + '</tr>').join('') + '</table>'; } catch (e) { return '<div>' + esc(o.t) + '</div>'; } }
    if (o.k === 'html') return '<iframe sandbox="allow-scripts" srcdoc="' + esc('<!doctype html><meta charset="utf-8"><body style="margin:8px;font-family:system-ui">' + o.t) + '"></iframe>';
    return '<div class="' + (o.k === 'err' ? 'err' : o.k === 'val' ? 'val' : '') + '">' + esc(o.t) + '</div>';
  }
  function draw() {
    const box = $('#nb'); box.innerHTML = '';
    nb.cells.forEach((c, i) => {
      const el = document.createElement('section'); el.className = 'cell' + (i === sel ? ' sel' : ''); el.dataset.i = i;
      const ctl = '<button data-a="up" title="Move up">Up</button><button data-a="down" title="Move down">Down</button><button data-a="del" title="Delete cell">Delete</button>';
      if (c.type === 'text') {
        el.innerHTML = '<div class="ch"><span>Text</span><span class="grow"></span>' + ctl + '</div><div class="view" tabindex="0"></div>';
        const v = $('.view', el); const paint = () => { if (!c.src.trim()) { v.className = 'view empty'; v.textContent = 'Click to write Keydown...'; return; } v.className = 'view'; window.HNKeydown.render(c.src).then((o) => v.replaceChildren(o)).catch(() => { v.textContent = c.src; }); };
        paint();
        const edit = () => { if ($('textarea', el)) return; const ta = document.createElement('textarea'); ta.value = c.src; ta.rows = 2; v.replaceWith(ta); grow(ta); ta.focus(); ta.addEventListener('input', () => { c.src = ta.value; grow(ta); save(); }); ta.addEventListener('blur', () => { const nv = document.createElement('div'); nv.className = 'view'; nv.tabIndex = 0; ta.replaceWith(nv); nv.addEventListener('click', edit); const keep = nv; el.querySelector('.view'); (function () { if (!c.src.trim()) { nv.className = 'view empty'; nv.textContent = 'Click to write Keydown...'; } else window.HNKeydown.render(c.src).then((o) => nv.replaceChildren(o)); })(); }); };
        v.addEventListener('click', edit); v.addEventListener('keydown', (e) => { if (e.key === 'Enter') edit(); });
      } else {
        el.innerHTML = '<div class="ch"><span>' + esc(c.lang) + ' ' + (c.flags.hide ? '(code hidden)' : '') + '</span><span class="grow"></span>' + (c.lang === 'js' ? '<button class="run" data-a="run">Run</button>' : '') + '<select data-a="lang" aria-label="Language"><option>js</option><option>py</option><option>sql</option><option>sh</option><option>html</option></select>' + ctl + '</div>' + (c.flags.hide ? '' : '<textarea class="code" spellcheck="false" rows="1"></textarea>') + '<div class="out"' + (c.out.length ? '' : ' hidden') + '>' + c.out.map(outHtml).join('') + '</div>';
        $('select', el).value = c.lang; const ta = $('textarea', el);
        if (ta) { ta.value = c.src; setTimeout(() => grow(ta), 0); ta.addEventListener('input', () => { c.src = ta.value; grow(ta); save(); }); ta.addEventListener('keydown', (e) => { if (e.key === 'Enter' && e.shiftKey) { e.preventDefault(); runCell(i).then(() => { if (nb.cells[i + 1]) { sel = i + 1; const nx = box.querySelectorAll('.cell')[i + 1]; if (nx) { const t = nx.querySelector('textarea,.view'); t && t.focus(); } } }); } else if (e.key === 'Tab') { e.preventDefault(); ta.setRangeText('  ', ta.selectionStart, ta.selectionEnd, 'end'); } }); ta.addEventListener('focus', () => { sel = i; }); }
      }
      box.append(el);
    });
  }
  async function runCell(i) {
    const c = nb.cells[i]; if (!c || c.type !== 'code') return;
    const el = $('#nb').children[i], out = $('.out', el); out.hidden = false; out.innerHTML = '<div class="busy">Running...</div>';
    if (c.lang !== 'js') { c.out = [{ k: 'err', t: 'Only JavaScript cells can run so far. Other languages are shown as code.' }]; out.innerHTML = c.out.map(outHtml).join(''); return; }
    const r = await session.run(c.src, 10000); c.out = r.out; out.hidden = !c.out.length; out.innerHTML = c.out.map(outHtml).join(''); save();
  }
  async function runAll() { for (let i = 0; i < nb.cells.length; i++) { const c = nb.cells[i]; if (c.type === 'code' && c.lang === 'js' && !c.flags.manual) await runCell(i); } toast('Ran all cells'); }
  $('#nb').addEventListener('click', (e) => {
    const b = e.target.closest('[data-a]'); if (!b || b.tagName === 'SELECT') return; const i = +b.closest('.cell').dataset.i, a = b.dataset.a;
    if (a === 'run') runCell(i); else if (a === 'del') { nb.cells.splice(i, 1); draw(); save(); } else if (a === 'up' && i > 0) { [nb.cells[i - 1], nb.cells[i]] = [nb.cells[i], nb.cells[i - 1]]; draw(); save(); } else if (a === 'down' && i < nb.cells.length - 1) { [nb.cells[i + 1], nb.cells[i]] = [nb.cells[i], nb.cells[i + 1]]; draw(); save(); }
  });
  $('#nb').addEventListener('change', (e) => { const s = e.target.closest('select[data-a=lang]'); if (s) { nb.cells[+s.closest('.cell').dataset.i].lang = s.value; save(); draw(); } });
  $('#addtext').onclick = () => { nb.cells.push({ type: 'text', src: '' }); sel = nb.cells.length - 1; draw(); save(); const v = $('#nb').lastChild.querySelector('.view'); v && v.click(); };
  $('#addcode').onclick = () => { nb.cells.push({ type: 'code', lang: 'js', flags: { run: true }, src: '', out: [] }); sel = nb.cells.length - 1; draw(); save(); const t = $('#nb').lastChild.querySelector('textarea'); t && t.focus(); };
  $('#runall').onclick = runAll;
  $('#restart').onclick = () => { session.restart(); toast('Session restarted: variables are gone'); };
  $('#export').onclick = () => { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([K.serialize(nb)], { type: 'text/plain' })); a.download = ($('#name').value.trim().replace(/[^\w\- ]+/g, '').replace(/\s+/g, '-') || 'notebook') + '.ikd'; document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 400); };
  $('#import').onclick = () => { const i = document.createElement('input'); i.type = 'file'; i.accept = '.ikd,.kd,.txt,.md'; i.onchange = () => { const f = i.files[0]; if (!f) return; const r = new FileReader(); r.onload = () => { nb = K.parse(String(r.result)); $('#name').value = K.title(nb); session.restart(); sel = 0; draw(); save(); toast('Imported ' + f.name); }; r.readAsText(f); }; i.click(); };
  $('#newnb').onclick = () => { if (!confirm('Start a new notebook? The current one stays saved only if you exported it.')) return; nb = { imports: ['{import ikd}'], cells: [{ type: 'text', src: '# New notebook' }] }; $('#name').value = ''; session.restart(); draw(); save(); };
  $('#name').addEventListener('input', save);
  $('#themebtn').addEventListener('click', (e) => { document.querySelectorAll('.pop').forEach((p) => p.remove()); const p = document.createElement('div'); p.className = 'pop'; const r = e.currentTarget.getBoundingClientRect(); p.style.cssText = 'top:' + (r.bottom + 6) + 'px;right:12px'; window.AppTheme.list.forEach((x) => { const b = document.createElement('button'); b.textContent = x.n; b.onclick = () => { window.AppTheme.set(x.id); p.remove(); }; p.append(b); }); document.body.append(p); setTimeout(() => document.addEventListener('click', () => p.remove(), { once: true }), 0); });
  draw();
  window.IkdApp = { nb: () => nb, draw, runAll };
})();
