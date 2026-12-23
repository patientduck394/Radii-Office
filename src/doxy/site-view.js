/* Doxy site view (Unlicense / CC0): the document is the site preview.
   The page you are editing sits inside the real site layout (header with search, sidebar of pages, on-page table of contents).
   One page is shown at a time (a ::pagebreak ends a page) and Page Source shows the Keydown text of just that page. */
(function (root) {
    'use strict';
    const D = root.DoxySite, ed = document.getElementById('wysiwyg-canvas');
    if (!D || !ed) return;
    const LS = 'doxy_site_view', body = document.body;
    const slugify = (s) => String(s || '').toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 60) || 'page';
    const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    const toast = (t) => { try { root.OfficeShell.toast(t); } catch (e) { /* no shell */ } };
    const HEAD = 'h1,h2,h3,.header-1,.header-2,.header-3';
    let on = false, cur = 0, groups = [], srcOn = false, oldPages = null, dark = null, ui = null, timer = 0, srcTimer = 0, building = false;

    // ---------- pages, found in the document ----------
    function scan() {
        const gs = [{ els: [], brk: null }];
        Array.from(ed.children).forEach((k) => { if (k.classList && k.classList.contains('kd-pagebreak')) { gs[gs.length - 1].brk = k; gs.push({ els: [], brk: null }); } else gs[gs.length - 1].els.push(k); });
        const used = new Set(), cfg = D.config();
        gs.forEach((g, i) => {
            const h = g.els.find((e) => e.matches && e.matches(HEAD)) || null; g.head = h;
            const t = h ? h.textContent.replace(/\s+/g, ' ').trim() : '';
            g.title = t || 'Page ' + (i + 1);
            let slug = i === 0 ? 'index' : slugify(g.title); while (used.has(slug)) slug += '-' + (i + 1); used.add(slug); g.slug = slug;
            g.section = cfg.nav[slug] || ''; g.hidden = !!cfg.hidden[slug]; g.empty = !g.els.some((e) => (e.textContent || '').trim() || (e.querySelector && e.querySelector('img,svg,canvas,table')));
        });
        return gs;
    }
    function mark() {
        groups.forEach((g, i) => { g.els.forEach((e) => e.classList.toggle('dx-hide', i !== cur)); if (g.brk) g.brk.classList.add('dx-hide'); });
    }
    function unmark() { ed.querySelectorAll('.dx-hide').forEach((e) => e.classList.remove('dx-hide')); }

    // ---------- the chrome around the page ----------
    function build() {
        if (ui) return ui;
        const mk = (tag, id, cls, html) => { const e = document.createElement(tag); if (id) e.id = id; if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; };
        ui = {
            top: mk('header', 'dx-top', '', '<a class="dx-brand" id="dx-brand" href="#"></a><div class="dx-grow"></div><div class="dx-search"><input id="dx-q" type="search" placeholder="Search the site" aria-label="Search the site" autocomplete="off"><div id="dx-res" class="dx-res"></div></div><button class="dx-btn" id="dx-srcbtn" type="button" title="The Keydown text of just this page">Page source</button><button class="dx-btn" id="dx-theme" type="button" title="Preview the dark theme">Dark</button><button class="dx-btn" id="dx-set" type="button" title="Name, logo and colors">Settings</button>'),
            nav: mk('nav', 'dx-nav', '', ''), toc: mk('aside', 'dx-toc', '', ''), src: mk('section', 'dx-src', '', '<div class="dx-srchead"><b id="dx-srct"></b><small>Keydown text of this page only</small></div><textarea id="dx-srcta" spellcheck="false" aria-label="Page source"></textarea>')
        };
        [ui.top, ui.nav, ui.toc, ui.src].forEach((e) => body.appendChild(e));
        ui.top.querySelector('#dx-srcbtn').addEventListener('click', () => toggleSource());
        ui.top.querySelector('#dx-theme').addEventListener('click', () => { dark = !isDark(); paint(); });
        ui.top.querySelector('#dx-set').addEventListener('click', () => D.openSettings());
        ui.top.querySelector('#dx-brand').addEventListener('click', (e) => { e.preventDefault(); go(0); });
        const q = ui.top.querySelector('#dx-q'), res = ui.top.querySelector('#dx-res');
        q.addEventListener('input', () => {
            const words = q.value.trim().toLowerCase().split(/\s+/).filter(Boolean); if (!words.length) { res.classList.remove('on'); return; }
            const hits = []; groups.forEach((g, i) => { const text = g.els.map((e) => e.textContent).join(' ').replace(/\s+/g, ' '), low = (g.title + ' ' + text).toLowerCase(); if (words.every((w) => low.includes(w))) { const at = Math.max(0, low.indexOf(words[0]) - g.title.length - 1); hits.push([i, text.slice(at, at + 90)]); } });
            res.innerHTML = hits.length ? hits.slice(0, 8).map((h) => '<a href="#" data-i="' + h[0] + '"><b>' + esc(groups[h[0]].title) + '</b><small>' + esc(h[1]) + '</small></a>').join('') : '<p>Nothing found</p>'; res.classList.add('on');
        });
        res.addEventListener('click', (e) => { const a = e.target.closest('a[data-i]'); if (!a) return; e.preventDefault(); res.classList.remove('on'); q.value = ''; go(+a.dataset.i); });
        document.addEventListener('pointerdown', (e) => { if (!e.target.closest('.dx-search')) res.classList.remove('on'); });
        ui.nav.addEventListener('click', (e) => {
            const a = e.target.closest('[data-i]'), del = e.target.closest('[data-del]'), add = e.target.closest('[data-add]'), mv = e.target.closest('[data-mv]');
            if (add) { newPage(); return; }
            if (del) { e.preventDefault(); e.stopPropagation(); removePage(+del.dataset.del); return; }
            if (mv) { e.preventDefault(); e.stopPropagation(); movePage(+mv.dataset.i, +mv.dataset.mv); return; }
            if (a) { e.preventDefault(); go(+a.dataset.i); }
        });
        ui.toc.addEventListener('click', (e) => { const a = e.target.closest('a[data-k]'); if (!a) return; e.preventDefault(); const g = groups[cur], h = g && g.tocs && g.tocs[+a.dataset.k]; if (h) h.scrollIntoView({ block: 'start', behavior: 'smooth' }); });
        const ta = ui.src.querySelector('#dx-srcta');
        ta.addEventListener('input', () => { clearTimeout(srcTimer); srcTimer = setTimeout(applySource, 550); });
        ta.addEventListener('blur', () => { clearTimeout(srcTimer); applySource(); });
        ta.addEventListener('keydown', (e) => { if (e.key === 'Tab' && !e.shiftKey) { e.preventDefault(); const s = ta.selectionStart; ta.setRangeText('    ', s, ta.selectionEnd, 'end'); ta.dispatchEvent(new Event('input')); } });
        return ui;
    }
    const isDark = () => (dark == null ? (D.config().theme === 'dark' || (D.config().theme === 'auto' && matchMedia('(prefers-color-scheme: dark)').matches)) : dark);
    let darkCss = null;
    async function loadDark() {
        if (darkCss !== null) return; darkCss = '';
        try { const t = await (await fetch('doxy-dark.css')).text(); const css = t.replace(/\/\*[\s\S]*?\*\//g, '').replace(/([^{}]+)\{/g, (all, sel) => sel.split(',').map((s) => 'body.dx-dark ' + s.trim()).join(', ') + '{'); const st = document.createElement('style'); st.id = 'dx-darkcss'; st.textContent = css; document.head.appendChild(st); } catch (e) { /* the page just stays light */ }
    }
    function paint() {
        if (!on) return; const c = D.config(), d = isDark(); loadDark();
        body.classList.toggle('dx-dark', d); body.style.setProperty('--dx-ac', c.accent || '#0f766e');
        ui.top.querySelector('#dx-theme').textContent = d ? 'Light' : 'Dark';
        ui.top.querySelector('#dx-brand').innerHTML = (c.logo ? '<img src="' + esc(c.logo) + '" alt="">' : '') + '<span>' + esc(c.name) + '</span><small>' + esc(c.tagline || '') + '</small>';
        ui.top.querySelector('#dx-srcbtn').classList.toggle('on', srcOn);
    }
    function drawNav() {
        const secs = new Map(); groups.forEach((g, i) => { const k = g.section || ''; if (!secs.has(k)) secs.set(k, []); secs.get(k).push(i); });
        let h = ''; secs.forEach((list, k) => { h += (k ? '<h4>' + esc(k) + '</h4>' : '') + list.map((i) => { const g = groups[i]; return '<div class="dx-it' + (i === cur ? ' on' : '') + (g.hidden ? ' dim' : '') + '"><a href="#" data-i="' + i + '">' + esc(g.title) + (g.hidden ? '<em>hidden</em>' : '') + '</a><span class="dx-acts"><button type="button" data-i="' + i + '" data-mv="-1" title="Move up" aria-label="Move up">&uarr;</button><button type="button" data-i="' + i + '" data-mv="1" title="Move down" aria-label="Move down">&darr;</button><button type="button" data-del="' + i + '" title="Delete this page" aria-label="Delete this page">&times;</button></span></div>'; }).join(''); });
        ui.nav.innerHTML = '<div class="dx-navlist">' + h + '</div><button type="button" class="dx-add" data-add="1">+ New page</button>';
    }
    function drawToc() {
        const g = groups[cur]; if (!g) { ui.toc.innerHTML = ''; return; }
        g.tocs = g.els.filter((e) => e.matches && e.matches('h2,h3,.header-2,.header-3') && e !== g.head);
        ui.toc.innerHTML = g.tocs.length ? '<h4>On this page</h4>' + g.tocs.map((h, k) => '<a href="#" data-k="' + k + '" class="l' + (/3/.test(h.tagName + h.className) ? 3 : 2) + '">' + esc(h.textContent.trim()) + '</a>').join('') : '';
    }
    function refresh() {
        if (!on || building) return; groups = scan(); if (cur >= groups.length) cur = groups.length - 1; if (cur < 0) cur = 0;
        mark(); drawNav(); drawToc(); paint(); if (srcOn) ui.src.querySelector('#dx-srct').textContent = groups[cur] ? groups[cur].title : '';
    }
    const later = () => { clearTimeout(timer); timer = setTimeout(refresh, 250); };
    function go(i, keepSrc) {
        if (i < 0 || i >= groups.length) return; if (srcOn) applySourceNow(); cur = i; mark(); drawNav(); drawToc();
        if (srcOn) fillSource(); const sb = ed.closest('.canvas-scrollbox'); if (sb) sb.scrollTop = 0;
        if (!srcOn) { const g = groups[cur]; const t = g.els[g.els.length - 1] || g.els[0]; if (t && g.empty) { try { const r = document.createRange(); r.selectNodeContents(t); r.collapse(true); const s = getSelection(); s.removeAllRanges(); s.addRange(r); ed.focus({ preventScroll: true }); } catch (e) { /* focus is optional */ } } }
    }

    // ---------- adding, deleting and moving pages ----------
    const touch = () => { ed.dispatchEvent(new Event('input', { bubbles: true })); try { if (root.DoxyView) DoxyView.paginate(); } catch (e) { /* none */ } };
    async function htmlNodes(text) { const html = await kdDoc.toEditorHtml(text), d = document.createElement('div'); d.innerHTML = html && html.trim() ? html : '<div><br></div>'; const out = Array.from(d.children); if (ed.getAttribute('contenteditable') === 'false') out.forEach((c) => { if (!c.hasAttribute('contenteditable')) c.setAttribute('contenteditable', 'true'); }); return out; }
    async function newPage() {
        if (srcOn) applySourceNow(); const nodes = await htmlNodes('::pagebreak\n# New page\n\nWrite this page here!'); building = true; nodes.forEach((n) => ed.appendChild(n)); building = false;
        touch(); groups = scan(); cur = groups.length - 1; mark(); drawNav(); drawToc(); if (srcOn) fillSource();
        const h = groups[cur].head; if (h) { try { const r = document.createRange(); r.selectNodeContents(h); const s = getSelection(); s.removeAllRanges(); s.addRange(r); ed.focus({ preventScroll: true }); } catch (e) { /* ok */ } } toast('New page added!');
    }
    function removePage(i) {
        const g = groups[i]; if (!g) return;
        const doIt = () => { building = true; g.els.forEach((e) => e.remove()); if (g.brk) g.brk.remove(); else if (groups[i - 1] && groups[i - 1].brk) groups[i - 1].brk.remove(); building = false; if (!ed.children.length) ed.innerHTML = '<div><br></div>'; touch(); cur = Math.max(0, Math.min(cur >= i ? cur - 1 : cur, groups.length - 2)); refresh(); if (srcOn) fillSource(); toast('Page deleted!'); };
        if (groups.length === 1 && g.empty) return;
        try { OfficeShell.dialog('Delete this page?', (() => { const p = document.createElement('p'); p.textContent = '"' + g.title + '" and everything on it will be removed from the site.'; return p; })(), [{ label: 'Cancel', value: false }, { label: 'Delete page', primary: true, value: () => { doIt(); return true; } }]); } catch (e) { if (confirm('Delete "' + g.title + '"?')) doIt(); }
    }
    function movePage(i, d) {
        const j = i + d; if (j < 0 || j >= groups.length) return; if (srcOn) applySourceNow();
        const a = Math.min(i, j), b = Math.max(i, j), A = groups[a], B = groups[b]; building = true;
        // rebuild the order: everything of B, a break, everything of A (the break after the last page does not exist)
        const frag = []; const lastIsB = b === groups.length - 1;
        const mkBrk = () => { const n = (A.brk || B.brk || groups.map((g) => g.brk).find(Boolean)); return n ? n.cloneNode(true) : null; };
        const first = A.els[0] || A.brk, anchor = first ? first.previousSibling : null, parent = ed;
        [...A.els, ...(A.brk ? [A.brk] : []), ...B.els, ...(B.brk ? [B.brk] : [])].forEach((n) => n.remove());
        const brkAB = A.brk || mkBrk(), brkBA = B.brk || (lastIsB ? null : mkBrk());
        const seq = [...B.els, ...(brkAB ? [brkAB] : []), ...A.els, ...(brkBA ? [brkBA] : [])]; const ref = anchor ? anchor.nextSibling : parent.firstChild;
        seq.forEach((n) => parent.insertBefore(n, ref)); building = false; touch(); cur = j; refresh();
    }

    // ---------- the source of one page ----------
    const BRK = /\n?^[ \t]*::pagebreak[ \t]*$\n?/m;
    function sourceParts() {
        const text = String(KdModes.sourceText ? KdModes.sourceText() : kdDoc.sourceOf(ed) || ''), hm = /^(?:\{\{[^}\n]*\}\}[ \t]*\n)+/.exec(text), header = hm ? hm[0] : '', rest = text.slice(header.length);
        return { header, segs: rest.split(BRK) };
    }
    function fillSource() { const p = sourceParts(); const ta = ui.src.querySelector('#dx-srcta'); ta.value = (p.segs.length === groups.length ? p.segs[cur] : '') || ''; ta.dataset.base = ta.value; ui.src.querySelector('#dx-srct').textContent = groups[cur] ? groups[cur].title : ''; }
    function applySourceNow() { clearTimeout(srcTimer); applySource(); }
    async function applySource() {
        if (!srcOn) return; const ta = ui.src.querySelector('#dx-srcta'); if (ta.value === ta.dataset.base) return;
        const p = sourceParts(); if (p.segs.length !== groups.length) { toast('The pages changed, close and open Page Source again!'); return; }
        p.segs[cur] = ta.value.replace(/^\s*::pagebreak\s*$/gm, ''); ta.dataset.base = ta.value;
        const html = await kdDoc.toEditorHtml(p.header + p.segs.join('\n::pagebreak\n')); building = true;
        ed.innerHTML = html && html.trim() ? html : '<div><br></div>'; if (ed.getAttribute('contenteditable') === 'false') Array.from(ed.children).forEach((c) => { if (!c.hasAttribute('contenteditable') && !c.hidden) c.setAttribute('contenteditable', 'true'); });
        try { if (typeof kdHydrateInteractions === 'function') kdHydrateInteractions(); } catch (e) { /* ok */ } try { if (root.BitLang && BitLang.hydrate) BitLang.hydrate(ed); } catch (e) { /* ok */ }
        building = false; touch(); groups = scan(); mark(); drawNav(); drawToc(); ui.src.querySelector('#dx-srct').textContent = groups[cur] ? groups[cur].title : '';
    }
    function toggleSource(force) {
        if (!on) { D.toggleView(true); }
        const want = force == null ? !srcOn : !!force; if (want === srcOn) return;
        if (want) { srcOn = true; fillSource(); body.classList.add('dx-src-on'); setTimeout(() => ui.src.querySelector('#dx-srcta').focus(), 30); }
        else { applySourceNow(); srcOn = false; body.classList.remove('dx-src-on'); refresh(); }
        paint();
    }

    // ---------- turning it on and off ----------
    function enable() {
        if (on) return; if (body.classList.contains('os-phone') || innerWidth < 900) { toast('The site view needs a wider window!'); return; }
        build(); on = true; body.classList.add('dx-live');
        if (root.DoxyView && DoxyView.isPages()) { oldPages = true; DoxyView.setPages(false); } else oldPages = false;
        refresh(); try { localStorage.setItem(LS, '1'); } catch (e) { /* ok */ }
    }
    function disable() {
        if (!on) return; if (srcOn) toggleSource(false); on = false; body.classList.remove('dx-live', 'dx-dark', 'dx-src-on'); unmark();
        if (oldPages && root.DoxyView) DoxyView.setPages(true); try { localStorage.setItem(LS, '0'); } catch (e) { /* ok */ }
    }
    D.viewOn = () => on;
    D.toggleView = (force) => { const want = force == null ? !on : !!force; want ? enable() : disable(); };
    D.togglePageSource = () => toggleSource();
    D.refreshView = () => { paint(); refresh(); };
    const save0 = D.saveConfig; D.saveConfig = (c) => { save0(c); setTimeout(() => D.refreshView(), 0); };

    // keep it in step with the document
    new MutationObserver(() => { if (on && !building) later(); }).observe(ed, { childList: true });
    ed.addEventListener('input', () => { if (on && !building) later(); });
    document.addEventListener('selectionchange', () => {
        if (!on || srcOn || building) return; const s = getSelection(); if (!s || !s.anchorNode || !ed.contains(s.anchorNode)) return;
        let n = s.anchorNode; while (n && n.parentNode !== ed) n = n.parentNode; if (!n) return;
        const i = groups.findIndex((g) => g.els.includes(n)); if (i >= 0 && i !== cur) { cur = i; mark(); drawNav(); drawToc(); }
    });
    // Select All only takes the page you see, so a delete can not wipe the pages that are out of sight
    ed.addEventListener('keydown', (e) => {
        if (!on || !(e.ctrlKey || e.metaKey) || e.key.toLowerCase() !== 'a') return; const g = groups[cur]; if (!g || !g.els.length) return;
        e.preventDefault(); const r = document.createRange(); r.setStartBefore(g.els[0]); r.setEndAfter(g.els[g.els.length - 1]); const s = getSelection(); s.removeAllRanges(); s.addRange(r);
    }, true);
    // a brand new Doxy document starts as a small, real documentation site (like docs.radii-office.com): home, getting started, guides, reference, FAQ
    const STARTER = [
        '# Welcome', '', 'This is your documentation site. Every **page** of this document is a page of the site: a page break starts the next page. The sidebar, search, dark mode and the table of contents are made for you!', '',
        '::tip New here?', 'Click any page in the sidebar to edit it. Use **Page source** to see the Keydown text of just that page, and **Export Site** in the Site tab to get a ZIP you can host anywhere.', '::end', '',
        '## What you get', '', '- A sidebar that groups your pages into sections', '- Search that finds words on every page', '- Light and dark themes (dark is the default)', '- Keydown styles: chips, callouts, tables, code and more', '',
        '::pagebreak', '',
        '# Getting started', '', 'Follow these steps to publish your first documentation site.', '', '## Write your pages', '', '1. Add a page with **+ New page** in the sidebar', '2. Start it with a heading, that heading becomes the page title', '3. Write in Keydown, try a table or a callout', '',
        '## Publish it', '', '1. Open the **Site** tab and choose **Export Site (ZIP)**', '2. Unzip the file and upload the folder to GitHub Pages, Netlify or Cloudflare Pages', '3. Share the link', '',
        '::pagebreak', '',
        '# Guides', '', 'Short guides for common tasks.', '', '## Group pages into sections', '', 'Open **Navigation** in the Site tab and give pages the same section name to group them in the sidebar.', '',
        '## Style your site', '', 'Use **Site Settings** to set the name, tagline, logo and accent color.', '', '| Setting | What it does |', '| --- | --- |{flat}', '| Site name | Shown in the top bar |', '| Accent color | Links, the active page and highlights |', '| Theme | Dark, light or follow the visitor |', '',
        '::pagebreak', '',
        '# Reference', '', 'Look-up information goes here: options, commands, keyboard shortcuts.', '', '## Keyboard shortcuts', '', '| Shortcut | Action |', '| --- | --- |{flat}', '| `/` | Focus the search box |', '| `Ctrl K` | Focus the search box |', '',
        '```', 'npm install my-project', '```', '',
        '::pagebreak', '',
        '# FAQ', '', '## Can I host the site anywhere?', '', 'Yes. The export is plain HTML, CSS and JavaScript, so any static host works.', '', '## Does it work offline?', '', 'Open the exported index.html, the whole site works from the files.', '',
    ].join('\n');
    async function maybeStarter() {
        try { if (localStorage.getItem('doxy_starter_done')) return; } catch (e) { return; }
        const t = (ed.textContent || '').trim(); if (t.length > 0 || ed.querySelector('img,table,.kd-pagebreak')) { try { localStorage.setItem('doxy_starter_done', '1'); } catch (e) { /* ok */ } return; }
        const nodes = await htmlNodes(STARTER); building = true; ed.innerHTML = ''; nodes.forEach((n) => ed.appendChild(n)); building = false; touch(); try { localStorage.setItem('doxy_starter_done', '1'); } catch (e) { /* ok */ }
    }
    // after opening a document that has no page break the whole text is one page
    setTimeout(async () => { await maybeStarter(); let want = true; try { want = localStorage.getItem(LS) !== '0'; } catch (e) { /* on */ } if (want) enable(); }, 900);
    addEventListener('resize', () => { if (on && innerWidth < 900) disable(); });
})(typeof window !== 'undefined' ? window : globalThis);
