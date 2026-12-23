/* Flowbin Keydown editor kit (Unlicense / CC0): syntax highlighting under a textarea, a Keydown toolbar and the Chips picker.
   The Chips picker shows every Keydown chip style as a round chip with the letter A, grouped in many categories; clicking a circle shows the SAME style
   in other colors, and clicking a color writes the chip into the text. Styles come from kdcatalog.js (made from Keydown.guide()). */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const K = FB.kdUI = {};

    // ---------- syntax highlighting: a colored copy sits under a see-through textarea ----------
    K.highlight = function (ta, cls) {
        const wrap = h('div', { class: 'kdhlwrap' + (cls ? ' ' + cls : '') }); const pre = h('pre', { class: 'kdhl', 'aria-hidden': 'true' });
        let busy = false;
        const paint = () => { if (busy) return; busy = true; requestAnimationFrame(() => { busy = false; try { pre.innerHTML = (FB.kdhl ? FB.kdhl.highlight(ta.value) : String(ta.value).replace(/[&<>]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]))) + '\n'; } catch (e) { pre.textContent = ta.value + '\n'; } pre.style.height = ta.offsetHeight + 'px'; }); };
        const d = Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value');
        Object.defineProperty(ta, 'value', { get() { return d.get.call(ta); }, set(v) { d.set.call(ta, v); paint(); }, configurable: true });
        ta.classList.add('kdhlta'); ta.addEventListener('input', paint); new ResizeObserver(paint).observe(ta);
        wrap.append(pre, ta); paint(); wrap.repaint = paint; return wrap;
    };

    // ---------- the catalog of chip styles ----------
    // rainbow order for the color variations of one style
    const RAINBOW = { R: 0, RD: 0, O: 1, OR: 1, GL: 2, AM: 2, Y: 3, L: 4, LM: 4, G: 5, TU: 6, T: 7, AQ: 7.5, C: 8, SK: 8.5, B: 9, I: 10, V: 10.5, P: 11, PR: 11, K: 12, PK: 12, M: 13, MG: 13, W: 20, SL: 21, S: 21, F: 22, FG: 22, D: 23, BK: 24 };
    const BADGE_RAINBOW = ['red', 'orange', 'yellow', 'lime', 'green', 'teal', 'sky', 'blue', 'indigo', 'purple', 'pink', 'gray'];
    const colorRank = (code) => { const m = /[A-Z]{1,2}/.exec(code.replace(/text/, '')); return m && RAINBOW[m[0]] != null ? RAINBOW[m[0]] : null; };
    const rainbow = (codes) => { if (codes.length < 6) return codes; const r = codes.map((c) => colorRank(c)); if (r.filter((x) => x != null).length < codes.length * 0.6) return codes; return codes.map((c, i) => [c, r[i] == null ? 99 : r[i], i]).sort((a, b) => a[1] - b[1] || a[2] - b[2]).map((x) => x[0]); };
    const BADGE_COLORS = ['blue', 'sky', 'teal', 'green', 'lime', 'yellow', 'orange', 'red', 'pink', 'purple', 'indigo', 'gray'];
    const BADGE_STYLES = ['soft', 'solid', 'outline', 'dashed', 'pill', 'square', 'tag', 'glow', 'gradient', 'glass', 'dot'];
    let cats = null;
    const CORE = ['Bubble Chips', 'Aero Chips', 'Gel Orbs', 'Gel Highlights', 'Gel Boxes', 'Jelly Chips', 'Gel Flags', 'Gel Tabs', 'Gel Drops', 'Gel Labels', 'Gel Tickets', 'Gel Speech', 'Gel Keycaps', 'Gel Dogears', 'Gel Underlines', 'Gel Strikes', 'Corner Brackets', 'Gel Selects', 'Color Inks', 'Double Marker Chips', 'Gel Flow', 'Squiggle Mark Chips'];
    const CORE_NAMES = { 'Bubble Chips': 'Bubble chip', 'Aero Chips': 'Aero chip', 'Gel Orbs': 'Gel orb', 'Gel Highlights': 'Gel highlight', 'Gel Boxes': 'Gel box', 'Jelly Chips': 'Jelly chip', 'Gel Flags': 'Gel flag', 'Gel Tabs': 'Gel tab', 'Gel Drops': 'Gel drop', 'Gel Labels': 'Gel label', 'Gel Tickets': 'Gel ticket', 'Gel Speech': 'Gel speech', 'Gel Keycaps': 'Gel keycap', 'Gel Dogears': 'Gel dog-ear', 'Gel Underlines': 'Gel underline', 'Gel Strikes': 'Gel strike', 'Corner Brackets': 'Corner brackets', 'Gel Selects': 'Gel select', 'Color Inks': 'Color ink', 'Double Marker Chips': 'Double marker', 'Gel Flow': 'Gel flow', 'Squiggle Mark Chips': 'Squiggle mark' };
    function catalog() {
        if (cats) return cats;
        const out = new Map(); const add = (cat, st) => { if (!out.has(cat)) out.set(cat, []); out.get(cat).push(st); };
        const fix = (name, codes) => (name === 'Gel Orbs' ? codes.map((c) => c.replace(/^=([A-Z]+)=text$/, '=$1=text=$1=')) : name === 'Gel Stones' ? codes.map((c) => c.replace(/^;([A-Z]+);text$/, ';$1;text;$1;')) : codes);
        (root.FBKDCAT || []).forEach(([name, cat, codes]) => { if (cat === 'Blocks') return; codes = fix(name, codes); codes = rainbow(codes); add(cat, { name, codes }); if (CORE.includes(name)) add('Core', { name: CORE_NAMES[name] || name, codes }); });
        const core = out.get('Core') || []; core.sort((a, b) => CORE.findIndex((n) => (CORE_NAMES[n] || n) === a.name) - CORE.findIndex((n) => (CORE_NAMES[n] || n) === b.name));
        BADGE_STYLES.forEach((s) => add('Badges', { name: s + ' badge', codes: BADGE_RAINBOW.map((c) => '{badge text | ' + c + ' | ' + s + '}'), names: BADGE_RAINBOW }));
        const order = ['Core', 'Annotate pens', 'Orbs and bubbles', 'Gel and glass', 'Gel shapes', 'Gel finishes', 'Jelly', 'Aero chips', 'Aero marks', 'Tickets, tags and keys', 'More chips', 'Unique styles', 'Text effects', 'Applets', 'Dev and journal', 'Style packs', 'Badges'];
        cats = []; const SIZE = 60;
        order.filter((c) => out.has(c)).forEach((c) => { const l = out.get(c); if (l.length <= SIZE + 10) cats.push({ name: c, styles: l }); else { const n = Math.ceil(l.length / SIZE); for (let i = 0; i < n; i++) cats.push({ name: c + ' ' + (i + 1), group: c, styles: l.slice(i * SIZE, (i + 1) * SIZE) }); } });
        return cats;
    }
    K.catalog = catalog; K.CORE = CORE; K.CORE_NAMES = CORE_NAMES;
    const previewCache = new Map();
    function renderChip(code) {
        const key = code; if (previewCache.has(key)) return previewCache.get(key);
        const el = h('span', { class: 'cpc-kd' }); try { UI.kd(el, code.replace(/text/, 'A')); } catch (e) { el.textContent = 'A'; }
        previewCache.set(key, el.innerHTML); return el.innerHTML;
    }
    // the chip is drawn as a circle with an A inside
    const circle = (code, title, onclick, cls, i) => { const b = h('button', { class: 'cpc' + (cls ? ' ' + cls : ''), 'data-tip': title, 'data-code': code.replace(/text/, '...'), 'aria-label': title, style: '--i:' + (i || 0), onclick }); const inner = h('span', { class: 'cpc-in' }); inner.innerHTML = renderChip(code); b.append(inner); return b; };

    // ---------- the Chips picker ----------
    K.chipPicker = function (anchor, ta, focusName) {
        UI.closeMenu(); document.querySelector('.cpp') && document.querySelector('.cpp').remove();
        const s0 = ta.selectionStart, e0 = ta.selectionEnd; let selText = ta.value.slice(s0, e0);
        const list = catalog(); let cur = 0, style = null, q = '';
        const body = h('div', { class: 'cpp-body' }), rail = h('div', { class: 'cpp-rail' }), head = h('div', { class: 'cpp-head' });
        const panel = h('div', { class: 'cpp in', role: 'dialog', 'aria-label': 'Chips' }, h('div', { class: 'cpp-top' }, h('img', { class: 'libmark', src: 'brand/assets/lib-cyan.svg', width: 34, height: 24, alt: 'Lib' }), h('b', { text: 'Chips' }), h('input', { class: 'inp sm cpp-q', placeholder: 'Search styles...', 'aria-label': 'Search chip styles', oninput: (e) => { q = e.target.value.trim().toLowerCase(); style = null; draw(); } }), h('button', { class: 'ibtn', title: 'Close', 'aria-label': 'Close', onclick: () => close() }, ico('x'))), h('div', { class: 'cpp-main' }, rail, h('div', { class: 'cpp-right' }, head, body)));
        const close = () => { panel.remove(); document.removeEventListener('pointerdown', off, true); document.removeEventListener('keydown', esc, true); };
        const off = (e) => { if (!panel.contains(e.target) && !anchor.contains(e.target)) close(); }; const esc = (e) => { if (e.key === 'Escape') { e.stopPropagation(); if (style) { style = null; draw(); } else close(); } };
        const put = (code) => {
            const text = selText || 'text'; const out = code.replace(/text/, text);
            ta.focus(); ta.setRangeText(out, s0, e0, 'end'); if (!selText) { const at = s0 + out.indexOf(text); ta.setSelectionRange(at, at + text.length); } ta.dispatchEvent(new Event('input')); close();
        };
        function drawRail() {
            rail.textContent = '';
            list.forEach((c, i) => rail.append(h('button', { class: 'cpp-cat' + (i === cur && !q ? ' on' : ''), onclick: () => { cur = i; style = null; q = ''; panel.querySelector('.cpp-q').value = ''; draw(); } }, h('span', { text: c.name }), h('small', { text: String(c.styles.length) }))));
        }
        function draw() {
            drawRail(); body.textContent = ''; head.textContent = '';
            if (style) {   // the same style in other colors
                head.append(h('button', { class: 'btn sm', onclick: () => { style = null; draw(); } }, ico('arrow-left'), 'Back'), h('span', { class: 'cpp-title', text: style.name }), h('span', { class: 'muted', text: style.codes.length > 1 ? style.codes.length + ' colors: click one to add it' : 'Click it to add it' }));
                const g = h('div', { class: 'cpp-grid big' }); style.codes.forEach((c, i) => g.append(circle(c, (style.names ? style.names[i] : style.name + ' ' + (i + 1)), () => put(c), '', i))); body.append(g); return;
            }
            let items;
            if (q) { items = []; list.forEach((c) => c.styles.forEach((s) => { if ((s.name + ' ' + c.name + ' ' + s.codes[0]).toLowerCase().includes(q)) items.push(s); })); head.append(h('span', { class: 'cpp-title', text: items.length + ' styles match' })); items = items.slice(0, 120); if (!items.length) { body.append(h('div', { class: 'empty libempty' }, h('img', { class: 'libmark', src: 'brand/assets/lib-cyan.svg', width: 84, height: 59, alt: 'Lib' }), h('p', { text: 'Lib could not find that style.' }), h('p', { class: 'muted', text: 'Try a shorter word like jelly, glass or aero.' }))); return; } }
            else { const c = list[cur]; items = c.styles; head.append(h('span', { class: 'cpp-title', text: c.group || c.name }), h('span', { class: 'muted', text: c.styles.length + ' styles. Hover for the name, click for more colors.' })); }
            const g = h('div', { class: 'cpp-grid' });
            items.forEach((s, i) => g.append(h('div', { class: 'cpp-cell' }, circle(s.codes[0], s.name, () => { if (s.codes.length === 1) put(s.codes[0]); else { style = s; draw(); } }, '', i))));
            body.append(g);
        }
        const tip = h('div', { class: 'cpp-tip', role: 'tooltip' }, h('b'), h('code')); panel.append(tip);
        const showTip = (el) => { const r = el.getBoundingClientRect(), pr = panel.getBoundingClientRect(); tip.firstChild.textContent = el.dataset.tip; tip.lastChild.textContent = el.dataset.code; tip.classList.add('on'); const w = tip.offsetWidth; let x = r.left - pr.left + r.width / 2 - w / 2; x = Math.max(8, Math.min(pr.width - w - 8, x)); let y = r.top - pr.top - tip.offsetHeight - 10; if (y < 56) { y = r.bottom - pr.top + 10; tip.classList.add('below'); } else tip.classList.remove('below'); tip.style.left = x + 'px'; tip.style.top = y + 'px'; };
        panel.addEventListener('pointerover', (e) => { const c = e.target.closest('.cpc'); if (c) showTip(c); }); panel.addEventListener('pointerout', (e) => { if (e.target.closest('.cpc')) tip.classList.remove('on'); }); panel.addEventListener('focusin', (e) => { const c = e.target.closest('.cpc'); if (c) showTip(c); }); panel.addEventListener('focusout', () => tip.classList.remove('on'));
        document.body.append(panel); draw(); UI.place(panel, anchor, {});
        if (focusName) { const ci = list.findIndex((c) => c.styles.some((s) => s.name === focusName)); if (ci >= 0) { cur = ci; style = list[ci].styles.find((s) => s.name === focusName); draw(); } }
        setTimeout(() => { document.addEventListener('pointerdown', off, true); document.addEventListener('keydown', esc, true); }, 0);
    };

    // ---------- the Keydown toolbar ----------
    K.HEADINGS = [['Heading 1', '# '], ['Heading 2', '## '], ['Heading 3', '### '], ['Heading 4', '#### '], ['Heading 5', '##### '], ['Heading 6', '###### '], ['Mega header', '#= '], ['Small dim line', '-# ']];
    K.QUOTES = [['Quote', '> '], ['Warning', '!> '], ['Question', '?> '], ['Aside', '>> '], ['Success', '%> '], ['Star', '*> '], ['Plus', '+> '], ['Dash', '-> '], ['Arrow', '=> '], ['Wave', '~> '], ['Money', '$> '], ['Tag', '#> '], ['Caret', '^> '], ['At', '@> '], ['And', '&> ']];
    K.BULLETS = [['Bullet -', '- '], ['Bullet +', '+ '], ['Bullet .', '. '], ['Bullet ~', '~ '], ['Bullet =', '= '], ['Numbered', '1. '], ['Checklist', '- [ ] '], ['One indent step', '|']];
    K.TEXTSTYLES = [['Underline', '__', '__'], ['Strike through', '-_', '_-'], ['Wavy underline', '~_', '_~'], ['Spoiler', '*sp(', ')'], ['Highlight (yellow gel)', '#Y#', '##'], ['Color ink (red)', '#R(', ')'], ['Subscript', '{sub}', '{/sub}'], ['Superscript', '{sup}', '{/sup}'], ['Mark', '{mark}', '{/mark}'], ['Keyboard key', '{kbd}', '{/kbd}'], ['Monospace', '{mono}', '{/mono}'], ['Spaced letters', '{spaced}', '{/spaced}'], ['Uppercase', '{upper}', '{/upper}'], ['Lowercase', '{lower}', '{/lower}'], ['Drop cap', '{drop}', '{/drop}'], ['Boxed', '{boxed}', '{/boxed}'], ['Math', '$', '$']];
    K.BLOCKS = (root.FBKDCAT || []).filter((x) => x[1] === 'Blocks').reduce((a, x) => a.concat(x[2]), []);

    K.toolbar = function (ta, hooks) {
        hooks = hooks || {};
        const wrap = (a, b) => { const s = ta.selectionStart, e = ta.selectionEnd; const sel = ta.value.slice(s, e) || 'text'; ta.setRangeText(a + sel + b, s, e, 'select'); ta.dispatchEvent(new Event('input')); ta.focus(); };
        const insert = (txt) => { const s = ta.selectionStart; ta.setRangeText(txt, s, ta.selectionEnd, 'end'); ta.dispatchEvent(new Event('input')); ta.focus(); };
        const linePrefix = (pre) => { const s = ta.selectionStart; const ls = ta.value.lastIndexOf('\n', s - 1) + 1; const line = ta.value.slice(ls, ta.value.indexOf('\n', ls) < 0 ? ta.value.length : ta.value.indexOf('\n', ls)); const m = /^(#{1,6}|#=|-#|!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>|>)\s/.exec(line); ta.setRangeText(pre, ls, ls + (m ? m[0].length : 0), 'end'); ta.dispatchEvent(new Event('input')); ta.focus(); };
        const tb = (icon, title, fn, cls) => h('button', { class: 'ibtn' + (cls ? ' ' + cls : ''), title, 'aria-label': title, onmousedown: (e) => e.preventDefault(), onclick: fn }, icon[0] === '=' ? h('b', { class: 'tbt', text: icon.slice(1) }) : ico(icon));
        const dd = (label, icon, title, items) => h('button', { class: 'btn sm kdd', title, 'aria-label': title, onmousedown: (e) => e.preventDefault(), onclick: (e) => UI.menu(e.currentTarget, typeof items === 'function' ? items() : items) }, icon ? ico(icon) : null, label ? h('span', { text: label }) : null, h('i', { class: 'caret' }));
        const chipBtn = h('button', { class: 'btn sm chipbtn', title: 'Chips: pick a Keydown chip style', 'aria-label': 'Chips', onmousedown: (e) => e.preventDefault(), onclick: (e) => K.chipPicker(e.currentTarget, ta) }, h('span', { class: 'chipdot', text: 'A' }), h('span', { text: 'Chips' }));
        const tools = h('div', { class: 'etools kde-tools' },
            tb('=B', 'Bold  **text**', () => wrap('**', '**')), tb('italic', 'Italic  *text*', () => wrap('*', '*')), tb('highlighter', 'Highlight  #Y#text##', () => wrap('#Y#', '##')), tb('code', 'Code  `text`', () => wrap('`', '`')), dd('', 'type', 'More text styles', K.TEXTSTYLES.map((t) => ({ label: t[0], sub: t[1] + 'text' + t[2], onclick: () => wrap(t[1], t[2]) }))), h('i', { class: 'vsep' }),
            dd('Heading', 'h1', 'Headings and the small dim line', K.HEADINGS.map((t) => ({ label: t[0], sub: t[1].trim(), onclick: () => linePrefix(t[1]) }))), dd('Quote', 'quote', 'Quote styles', K.QUOTES.map((t) => ({ label: t[0], sub: t[1].trim(), onclick: () => linePrefix(t[1]) }))), dd('Lists', 'list', 'Bullet marks, numbers, checklist', K.BULLETS.map((t) => ({ label: t[0], sub: t[1].trim(), onclick: () => linePrefix(t[1]) }))), h('i', { class: 'vsep' }),
            chipBtn, h('button', { class: 'btn sm libbtn', title: 'Ask Lib about Keydown', 'aria-label': 'Ask Lib', onmousedown: (e) => e.preventDefault(), onclick: (e) => { const btn = e.currentTarget; UI.askLib({ insert, chips: (n) => K.chipPicker(btn, ta, n) }); } }, h('img', { class: 'libmini', src: 'brand/assets/lib-cyan.svg', width: 22, height: 16, alt: '' }), h('span', { text: 'Ask Lib' })), h('i', { class: 'vsep' }),
            dd('Blocks', 'layout-grid', 'Callouts, columns and other blocks', () => (hooks.blockItems ? hooks.blockItems(insert) : []).concat([{ sep: true }, { header: '::name blocks' }]).concat(K.BLOCKS.map((b) => ({ label: b, onclick: () => insert('\n' + b + '\n') })))),
            hooks.extra ? hooks.extra(insert, wrap) : null);
        return { tools, wrap, insert, linePrefix };
    };
})(typeof window !== 'undefined' ? window : globalThis);
