/* Doxy (Unlicense / CC0): turns the pages of a Writeout-style document into a documentation site.
   Every page of the document (a page break starts a new one) becomes a page of the site: sidebar with sections, search, dark mode,
   on-page table of contents and previous/next links. Export gives a ZIP of plain HTML files you can host anywhere (GitHub Pages, Netlify, Cloudflare Pages...).
   Only the CSS that the pages really use is copied from Keydown, so the site stays small. */
(function (root) {
    'use strict';
    const Doxy = root.DoxySite = {};
    const esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    const slugify = (s) => String(s || '').toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 60) || 'page';
    const KEY = () => 'doxy_site_cfg_' + ((root.RadiiFile && root.RadiiFile.id) || 'main');
    const DEFAULTS = { name: 'My Docs', tagline: 'Documentation made with Doxy', accent: '#00b8d9', theme: 'dark', logo: '', footer: '', nav: {}, hidden: {} };
    Doxy.config = () => { let c = {}; try { c = JSON.parse(localStorage.getItem(KEY()) || '{}'); } catch (e) { c = {}; } return Object.assign({}, DEFAULTS, c, { nav: Object.assign({}, c.nav || {}), hidden: Object.assign({}, c.hidden || {}) }); };
    Doxy.saveConfig = (c) => { try { localStorage.setItem(KEY(), JSON.stringify(c)); } catch (e) { /* storage full */ } };
    const toast = (t) => { try { root.OfficeShell.toast(t); } catch (e) { /* no shell */ } };

    // ---------- reading the document ----------
    const docText = () => { try { if (root.KdModes && KdModes.sourceText) return KdModes.sourceText(); } catch (e) { /* fall through */ } try { return kdDoc.sourceOf(document.getElementById('wysiwyg-canvas')); } catch (e) { return ''; } };
    Doxy.pages = () => {
        const text = String(docText() || '').replace(/^(?:\{\{[^}\n]*\}\}[ \t]*\n)+/, '');
        const parts = text.split(/^[ \t]*::pagebreak[ \t]*$/m).map((p) => p.trim()).filter(Boolean); const used = new Set(); const cfg = Doxy.config();
        return parts.map((src, i) => {
            const m = /^#{1,3}[ \t]+(.+)$/m.exec(src); const title = (m ? m[1] : 'Page ' + (i + 1)).replace(/\{[^}]*\}|[*_`]/g, '').replace(/[#=]+\s*$/, '').trim() || 'Page ' + (i + 1);
            let slug = i === 0 ? 'index' : slugify(title); while (used.has(slug)) slug += '-' + (i + 1); used.add(slug);
            return { src, title, slug, section: cfg.nav[slug] || '', hidden: !!cfg.hidden[slug] };
        });
    };

    // ---------- turning Keydown into plain HTML ----------
    async function renderPage(p) {
        let html = '';
        try { html = await kdDoc.toEditorHtml(p.src); } catch (e) { html = ''; }
        if (!html || typeof html !== 'string') html = '<p>' + esc(p.src) + '</p>';
        const d = document.createElement('div'); d.innerHTML = html;
        try { if (window.KeydownNext && KeydownNext.apply) KeydownNext.apply(d, { editing: false }); } catch (e) { /* the blocks stay as text */ }   // callouts, cards, tabs and the other document blocks
        d.querySelectorAll('script, style, link, iframe, object, embed').forEach((n) => n.remove());
        d.querySelectorAll('*').forEach((n) => { n.removeAttribute('contenteditable'); n.removeAttribute('spellcheck'); [...n.attributes].forEach((a) => { if (/^on/i.test(a.name)) n.removeAttribute(a.name); }); });
        const heads = []; const ids = new Set();
        d.querySelectorAll('h1, h2, h3, .header-1, .header-2, .header-3').forEach((h) => { const lvl = /h([123])|header-([123])/.exec(h.tagName.toLowerCase() + ' ' + h.className); const level = lvl ? parseInt(lvl[1] || lvl[2], 10) : 2; const t = h.textContent.trim(); if (!t) return; let id = slugify(t); while (ids.has(id)) id += '-2'; ids.add(id); h.id = id; heads.push({ level, id, text: t }); });
        const classes = new Set(); d.querySelectorAll('[class]').forEach((n) => String(n.getAttribute('class')).split(/\s+/).forEach((c) => c && classes.add(c)));
        const first = d.querySelector('h1, .header-1'); if (first && first.textContent.trim() === p.title) first.remove();   // the page title is drawn by the site itself
        return { html: d.innerHTML, heads: heads.filter((h) => h.text !== p.title), classes, text: d.textContent.replace(/\s+/g, ' ').trim() };
    }
    // only the Keydown rules that these pages use (plus the keyframes they point at)
    // top-level comma split for selectors (a comma inside :not(a, b) does not split)
    const splitSel = (sel) => { const out = []; let d = 0, cur = ''; for (const ch of sel) { if (ch === '(' || ch === '[') d++; if (ch === ')' || ch === ']') d--; if (ch === ',' && d === 0) { out.push(cur.trim()); cur = ''; } else cur += ch; } if (cur.trim()) out.push(cur.trim()); return out; };
    // only the Keydown rules that these pages use (plus the keyframes they point at). prefix 'html.dk ' turns a Dark Keydown sheet into the dark-theme layer.
    function usedFrom(sheets, classes, prefix) {
        const names = [...classes]; if (!names.length) return '';
        const re = new RegExp('\\.(?:' + names.map((c) => c.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|') + ')(?![\\w-])'); const out = []; const frames = new Set();
        const walk = (rules) => { for (const r of rules) {
            if (r.type === 1) { if (re.test(r.selectorText) || (!prefix && r.selectorText === ':root')) { const t = prefix ? splitSel(r.selectorText).map((x) => prefix + x).join(', ') + ' { ' + r.style.cssText + ' }' : r.cssText; out.push(t); const m = /animation(?:-name)?:\s*([^;}]*)/g; let a; while ((a = m.exec(r.style.cssText))) a[1].split(/[\s,]+/).forEach((w) => w && frames.add(w)); } }
            else if (r.type === 4 || r.type === 12) { const before = out.length; walk(r.cssRules); const added = out.splice(before); if (added.length) out.push((r.type === 4 ? '@media ' + r.conditionText : '@supports ' + r.conditionText) + '{' + added.join('\n') + '}'); }
        } };
        for (const sh of sheets) { let rules; try { rules = sh.cssRules; } catch (e) { continue; } if (!rules) continue; const href = sh.href || ''; if (href && !/keydown|unique-styles|annotate|packs|style\.css/.test(href)) continue; walk(rules); }
        for (const sh of sheets) { let rules; try { rules = sh.cssRules; } catch (e) { continue; } if (!rules) continue; for (const r of rules) if (r.type === 7 && frames.has(r.name)) out.push(r.cssText); }
        return out.join('\n');
    }
    const usedCss = (classes) => usedFrom([...document.styleSheets], classes, '');
    // Dark Keydown: the same styles from the dark sheets (their fades go to white instead of see-through), used on the dark theme
    async function darkSheets() {
        const out = []; for (const f of ['dark/keydown.css', 'dark/annotate-hl.css']) { try { const t = await (await fetch(f)).text(); const sh = new CSSStyleSheet(); sh.replaceSync(t); out.push(sh); } catch (e) { /* that sheet is skipped */ } } return out;
    }

    // ---------- the site itself ----------
    const SITE_CSS = (accent) => `
:root{--ac:${accent};--ac2:#ff9b3d;--bg:#f1fafc;--panel:#ffffff;--panel2:#e6f5f8;--text:#12353f;--muted:#52808c;--head:#062a33;--line:#cfe6ec;--code:#eef6f8;--soft:color-mix(in srgb,var(--ac) 12%,transparent);--side:290px;--toc:240px;--top:60px;color-scheme:light}
html.dk{--bg:#04282f;--panel:#073a47;--panel2:#0a4959;--text:#d6f4fa;--muted:#8cc3d0;--head:#eefcff;--line:rgba(111,231,255,.22);--code:#032229;color-scheme:dark}
*{box-sizing:border-box}html{scroll-behavior:smooth;scroll-padding-top:calc(var(--top) + 18px)}body{margin:0;background:var(--bg);color:var(--text);font:16px/1.65 'Inter','Segoe UI',system-ui,-apple-system,Roboto,sans-serif}
a{color:var(--ac);text-decoration:none}a:hover{text-decoration:underline}:focus-visible{outline:2px solid var(--ac);outline-offset:2px}
.dx-top{position:fixed;inset:0 0 auto 0;height:var(--top);z-index:50;display:flex;align-items:center;gap:14px;padding:0 22px;background:color-mix(in srgb,var(--panel) 90%,transparent);backdrop-filter:blur(10px);border-bottom:2px solid var(--ac2)}
.dx-brand{display:flex;align-items:center;gap:10px;font-weight:800;font-size:1.1rem;letter-spacing:-.01em;color:var(--head);text-decoration:none}.dx-brand img{height:34px;width:auto;display:block}.dx-brand small{font-weight:600;color:var(--muted);font-size:.8rem;border-left:1px solid var(--line);padding-left:10px}
.dx-grow{flex:1}.dx-btn{display:grid;place-items:center;min-width:38px;height:38px;padding:0 11px;border-radius:11px;border:1px solid var(--line);background:var(--panel);color:var(--muted);font:600 14px inherit;cursor:pointer}.dx-btn:hover{color:var(--text);border-color:var(--ac)}
.dx-search{position:relative}.dx-search input{width:min(280px,38vw);height:38px;border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:12px;padding:0 14px;font:inherit;font-size:14px}.dx-search input::placeholder{color:var(--muted)}.dx-search input:focus{outline:0;border-color:var(--ac)}
.dx-res{position:absolute;right:0;top:calc(100% + 8px);width:min(400px,92vw);max-height:60vh;overflow:auto;background:var(--panel);border:1px solid var(--line);border-radius:14px;box-shadow:0 14px 40px rgba(0,0,0,.35);display:none;padding:6px}.dx-res.on{display:block}.dx-res a{display:block;padding:8px 10px;border-radius:10px;color:var(--text)}.dx-res a:hover{background:var(--soft);text-decoration:none}.dx-res small{display:block;color:var(--muted);font-size:12px}.dx-res p{margin:8px;color:var(--muted)}
.dx-wrap{display:grid;grid-template-columns:var(--side) minmax(0,1fr) var(--toc);max-width:1560px;margin:0 auto;padding-top:var(--top);min-height:100vh}
.dx-nav{position:sticky;top:var(--top);height:calc(100vh - var(--top));overflow-y:auto;padding:22px 14px 40px 22px;border-right:1px solid var(--line);scrollbar-width:thin;align-self:start}.dx-nav h4{margin:20px 0 6px 10px;font-size:.72rem;letter-spacing:.09em;text-transform:uppercase;color:var(--muted);font-weight:800}.dx-nav h4:first-child{margin-top:0}
.dx-nav a{display:block;padding:6px 10px;margin:1px 0;border-radius:10px;color:var(--text);font-size:.93rem;line-height:1.35}.dx-nav a:hover{background:var(--soft);text-decoration:none}.dx-nav a[aria-current],.dx-nav a.on{background:var(--soft);color:var(--ac);font-weight:700;box-shadow:inset 3px 0 var(--ac)}
.dx-main{min-width:0;padding:34px clamp(18px,4vw,56px) 80px}.dx-card{max-width:820px;margin:0 auto}.dx-card>h1.dx-title{margin:0 0 18px;font-size:2.1rem;line-height:1.2;letter-spacing:-.02em;color:var(--head);padding-bottom:14px;border-bottom:1px solid var(--line)}.dx-card img{max-width:100%}
.dx-card h1,.dx-card h2,.dx-card h3,.dx-card h4,.dx-card [class^=header-]{color:var(--head)!important;border-image:none}.dx-card h2{margin-top:2em;padding-bottom:6px;border-bottom:1px solid var(--line)}.dx-card pre,.dx-card code{background:var(--code);border-radius:8px}.dx-card code{padding:1px 6px;font-size:.92em}.dx-card pre{padding:14px 16px;overflow:auto}.dx-card pre code{padding:0;background:none}
.dx-card table{border-collapse:collapse;max-width:100%;display:block;overflow:auto}html.dk .rt-table{--rt-line:rgba(111,231,255,.32);--rt-ink:#d6f4fa;--rt-head:#0b5568;--rt-head-ink:#eefcff;--rt-row:#073a47;--rt-alt:#0a4556}.dx-card code{color:inherit}.dx-card th,.dx-card td{border:1px solid var(--line);padding:7px 12px}.dx-card blockquote{border-left:3px solid var(--ac);margin:1em 0;padding:.2em 1em;color:var(--muted)}
.dx-toc{position:sticky;top:var(--top);height:calc(100vh - var(--top));overflow-y:auto;padding:34px 18px 40px 6px;font-size:.86rem;scrollbar-width:thin;align-self:start}.dx-toc h4{margin:0 0 8px;font-size:.72rem;letter-spacing:.09em;text-transform:uppercase;color:var(--muted)}.dx-toc a{display:block;padding:3px 0 3px 10px;color:var(--muted);border-left:2px solid var(--line);line-height:1.35}.dx-toc a:hover{color:var(--text);text-decoration:none}.dx-toc a.on{color:var(--ac);border-color:var(--ac)}.dx-toc a.l3{padding-left:22px;font-size:.82rem}
.dx-pn{display:flex;gap:12px;justify-content:space-between;max-width:820px;margin:38px auto 0}.dx-pn a{flex:1;border:1px solid var(--line);background:var(--panel);border-radius:14px;padding:12px 16px;color:var(--text);text-decoration:none}.dx-pn a:hover{border-color:var(--ac)}.dx-pn small{display:block;color:var(--muted);font-size:.78rem}.dx-pn a.nx{text-align:right}
.dx-foot{text-align:center;color:var(--muted);font-size:14px;padding:26px 18px 40px;border-top:1px solid var(--line)}.dx-menu{display:none}
@media(max-width:1100px){.dx-wrap{grid-template-columns:var(--side) minmax(0,1fr)}.dx-toc{display:none}}
@media(max-width:820px){.dx-wrap{grid-template-columns:minmax(0,1fr)}.dx-menu{display:grid}.dx-nav{position:fixed;left:0;top:var(--top);bottom:0;width:290px;z-index:40;background:var(--bg);transform:translateX(-102%);transition:transform .2s}.dx-nav.nv{transform:none}}
@media print{.dx-top,.dx-nav,.dx-toc,.dx-pn,.dx-foot{display:none}.dx-wrap{display:block;padding:0}.dx-main{padding:0}}
`;
    const SITE_JS = `
(function(){var d=document,h=d.documentElement,K='doxy-theme';function ap(t){var dark=t==='dark'||(t!=='light'&&matchMedia('(prefers-color-scheme: dark)').matches);h.classList.toggle('dk',dark)}
var t=null;try{t=localStorage.getItem(K)}catch(e){}t=t||(window.DOXY_THEME||'auto');ap(t);
d.addEventListener('click',function(e){var b=e.target.closest('[data-dx]');if(!b)return;if(b.dataset.dx==='theme'){var cur=h.classList.contains('dk')?'dark':'light';var nx=cur==='dark'?'light':'dark';try{localStorage.setItem(K,nx)}catch(x){}ap(nx)}if(b.dataset.dx==='menu')h.classList.toggle('nv')});
var inp=d.getElementById('dx-q'),box=d.getElementById('dx-res');if(inp&&box&&window.DOXY_SEARCH){var run=function(){var q=inp.value.trim().toLowerCase();if(!q){box.classList.remove('on');return}var words=q.split(/\\s+/);var hits=[];DOXY_SEARCH.forEach(function(p){var s=0,tl=p.t.toLowerCase(),xl=p.x.toLowerCase();words.forEach(function(w){if(tl.indexOf(w)>-1)s+=5;if(xl.indexOf(w)>-1)s+=1});if(s)hits.push([s,p])});hits.sort(function(a,b){return b[0]-a[0]});box.innerHTML=hits.length?hits.slice(0,8).map(function(x){var p=x[1],i=p.x.toLowerCase().indexOf(words[0]);var sn=i>-1?p.x.slice(Math.max(0,i-40),i+90):p.x.slice(0,110);return '<a href="'+p.u+'"><b>'+p.t.replace(/</g,'&lt;')+'</b><small>'+sn.replace(/</g,'&lt;')+'</small></a>'}).join(''):'<a><small>No pages match.</small></a>';box.classList.add('on')};inp.addEventListener('input',run);inp.addEventListener('focus',run);d.addEventListener('click',function(e){if(!e.target.closest('.dx-search'))box.classList.remove('on')});d.addEventListener('keydown',function(e){if(e.key==='/'&&d.activeElement!==inp&&!/INPUT|TEXTAREA/.test((d.activeElement||{}).tagName||'')){e.preventDefault();inp.focus()}if(e.key==='Escape'){box.classList.remove('on');inp.blur()}})}
var spa=window.DOXY_SPA;if(spa){var show=function(){var id=(location.hash||'#index').slice(1)||'index';var cur=d.getElementById('p-'+id)||d.getElementById('p-index');d.querySelectorAll('.dx-page').forEach(function(s){s.hidden=s!==cur});d.querySelectorAll('.dx-nav a').forEach(function(a){if(a.getAttribute('href')==='#'+cur.id.slice(2))a.setAttribute('aria-current','page');else a.removeAttribute('aria-current')});h.classList.remove('nv');d.title=cur.getAttribute('data-title')+' | '+(window.DOXY_NAME||'Docs');scrollTo(0,0)};addEventListener('hashchange',show);show()}
})();
`;
    function shell(cfg, pages, current, mode, rendered) {
        const href = (p) => (mode === 'spa' ? '#' + p.slug : (p.slug === 'index' ? 'index.html' : p.slug + '.html'));
        const secs = new Map(); pages.forEach((p) => { const k = p.section || ''; if (!secs.has(k)) secs.set(k, []); secs.get(k).push(p); });
        const nav = [...secs.entries()].map(([k, l]) => (k ? '<h4>' + esc(k) + '</h4>' : '') + l.map((p) => '<a href="' + href(p) + '"' + (p === current && mode !== 'spa' ? ' aria-current="page"' : '') + '>' + esc(p.title) + '</a>').join('')).join('');
        const brand = '<a class="dx-brand" href="' + href(pages[0]) + '">' + (cfg.logo ? '<img src="' + esc(cfg.logo) + '" alt="">' : '') + '<span>' + esc(cfg.name) + '</span></a>';
        const top = '<header class="dx-top"><button class="dx-btn dx-menu" data-dx="menu" aria-label="Menu">Menu</button>' + brand + '<span class="dx-grow"></span><div class="dx-search"><input id="dx-q" type="search" placeholder="Search ( / )" aria-label="Search the docs" autocomplete="off"><div class="dx-res" id="dx-res"></div></div><button class="dx-btn" data-dx="theme" aria-label="Switch light and dark">Light / Dark</button></header>';
        const one = (p) => {
            const r = rendered.get(p); const i = pages.indexOf(p); const prev = pages[i - 1], next = pages[i + 1];
            const toc = r.heads.length ? '<aside class="dx-toc"><h4>On this page</h4>' + r.heads.map((h) => '<a class="l' + h.level + '" href="#' + (mode === 'spa' ? '' : '') + h.id + '" data-h="' + h.id + '">' + esc(h.text) + '</a>').join('') + '</aside>' : '<aside class="dx-toc"></aside>';
            const pn = '<div class="dx-pn">' + (prev ? '<a href="' + href(prev) + '"><small>Previous</small>' + esc(prev.title) + '</a>' : '<span></span>') + (next ? '<a class="nx" href="' + href(next) + '"><small>Next</small>' + esc(next.title) + '</a>' : '<span></span>') + '</div>';
            return { main: '<main class="dx-main"><article class="dx-card"><h1 class="dx-title">' + esc(p.title) + '</h1>' + r.html + '</article>' + pn + '</main>', toc };
        };
        const foot = '<footer class="dx-foot">' + esc(cfg.footer || cfg.tagline || '') + '<br><small>Made with Doxy</small></footer>';
        const head = (title) => '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>' + esc(title) + '</title><meta name="description" content="' + esc(cfg.tagline) + '"><meta name="theme-color" content="' + esc(cfg.accent) + '">';
        if (mode === 'spa') {
            const body = pages.map((p) => { const o = one(p); return '<section class="dx-page" id="p-' + p.slug + '" data-title="' + esc(p.title) + '" hidden><div class="dx-wrap"><nav class="dx-nav" aria-label="Pages">' + nav + '</nav>' + o.main + o.toc + '</div></section>'; }).join('');
            return head(cfg.name) + '<style>' + (rendered.css || '') + '</style><script>window.DOXY_SPA=1;window.DOXY_NAME=' + JSON.stringify(cfg.name) + ';window.DOXY_THEME=' + JSON.stringify(cfg.theme) + ';window.DOXY_SEARCH=' + JSON.stringify(rendered.search).replace(/</g, '\\u003c') + ';</script></head><body>' + top + body + foot + '<script>' + SITE_JS + '</script></body></html>';
        }
        const o = one(current);
        return head(current === pages[0] ? cfg.name : current.title + ' | ' + cfg.name) + '<link rel="stylesheet" href="doxy.css"><script>window.DOXY_THEME=' + JSON.stringify(cfg.theme) + ';</script><script src="search.js"></script></head><body>' + top + '<div class="dx-wrap"><nav class="dx-nav" aria-label="Pages">' + nav + '</nav>' + o.main + o.toc + '</div>' + foot + '<script src="doxy.js"></script></body></html>';
    }
    // the dark rules for Keydown's document blocks (cards, callouts...) are prefixed so they only apply to the dark theme
    async function darkBlocks() {
        try { const t = await (await fetch('doxy-dark.css')).text(); return t.replace(/\/\*[\s\S]*?\*\//g, '').replace(/([^{}]+)\{/g, (all, sel) => sel.split(',').map((s) => 'html.dk ' + s.trim()).join(', ') + '{'); } catch (e) { return ''; }
    }
    Doxy.build = async (mode) => {
        const cfg = Doxy.config(); const all = Doxy.pages(); const pages = all.filter((p) => !p.hidden); if (!pages.length) throw new Error('Write at least one page first!');
        const rendered = new Map(); const classes = new Set(); const search = [];
        for (const p of pages) { const r = await renderPage(p); rendered.set(p, r); r.classes.forEach((c) => classes.add(c)); search.push({ t: p.title, u: mode === 'spa' ? '#' + p.slug : (p.slug === 'index' ? 'index.html' : p.slug + '.html'), x: r.text.slice(0, 1800) }); }
        const css = SITE_CSS(cfg.accent) + '\n/* Keydown styles used by these pages */\n' + usedCss(classes) + '\n/* Dark Keydown for the dark theme */\n' + usedFrom(await darkSheets(), classes, 'html.dk ') + '\n' + (await darkBlocks());
        rendered.css = css; rendered.search = search;
        if (mode === 'spa') return { 'index.html': shell(cfg, pages, pages[0], 'spa', rendered) };
        const files = { 'doxy.css': css, 'doxy.js': SITE_JS, 'search.js': 'window.DOXY_SEARCH=' + JSON.stringify(search) + ';', '.nojekyll': '', 'README.txt': 'This documentation site was made with Doxy (radii-office.com/doxy).\nIt is plain HTML, CSS and JavaScript: upload this whole folder to GitHub Pages, Netlify, Cloudflare Pages or any web host.\nOpen index.html to see it locally.\n' };
        pages.forEach((p) => { files[p.slug === 'index' ? 'index.html' : p.slug + '.html'] = shell(cfg, pages, p, 'multi', rendered); });
        files['404.html'] = shell(cfg, pages, pages[0], 'multi', rendered).replace('<main class="dx-main">', '<main class="dx-main"><article class="dx-card"><h1 class="dx-title">Page not found</h1><p>That page does not exist. Try the menu or the search box.</p></article></main><main class="dx-main" hidden>');
        return files;
    };

    // ---------- a small ZIP writer (stored, no compression) ----------
    const CRC = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
    const crc32 = (b) => { let c = 0xffffffff; for (let i = 0; i < b.length; i++) c = CRC[(c ^ b[i]) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
    Doxy.zip = (files) => {
        const enc = new TextEncoder(); const parts = []; const cen = []; let off = 0; const d = new Date(); const dt = ((d.getFullYear() - 1980) << 9 | (d.getMonth() + 1) << 5 | d.getDate()) & 0xffff, tm = (d.getHours() << 11 | d.getMinutes() << 5 | d.getSeconds() >> 1) & 0xffff;
        const u16 = (n) => [n & 255, n >> 8 & 255], u32 = (n) => [n & 255, n >> 8 & 255, n >> 16 & 255, n >>> 24 & 255];
        for (const [name, content] of Object.entries(files)) {
            const nb = enc.encode(name), data = enc.encode(content), crc = crc32(data);
            const lh = new Uint8Array([0x50, 0x4b, 3, 4, 20, 0, 0, 8, 0, 0, ...u16(tm), ...u16(dt), ...u32(crc), ...u32(data.length), ...u32(data.length), ...u16(nb.length), 0, 0]); parts.push(lh, nb, data);
            cen.push(new Uint8Array([0x50, 0x4b, 1, 2, 20, 0, 20, 0, 0, 8, 0, 0, ...u16(tm), ...u16(dt), ...u32(crc), ...u32(data.length), ...u32(data.length), ...u16(nb.length), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, ...u32(off)]), nb);
            off += lh.length + nb.length + data.length;
        }
        const cl = cen.reduce((s, x) => s + x.length, 0); const end = new Uint8Array([0x50, 0x4b, 5, 6, 0, 0, 0, 0, ...u16(Object.keys(files).length), ...u16(Object.keys(files).length), ...u32(cl), ...u32(off), 0, 0]);
        return new Blob([...parts, ...cen, end], { type: 'application/zip' });
    };
    const download = (name, blob) => { const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 800); };

    // ---------- the dialogs ----------
    const el = (tag, attrs, ...kids) => { const e = document.createElement(tag); Object.entries(attrs || {}).forEach(([k, v]) => { if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else if (k === 'style') e.style.cssText = v; else if (k.startsWith('on')) e.addEventListener(k.slice(2), v); else e.setAttribute(k, v); }); kids.flat().forEach((c) => c != null && e.append(c.nodeType ? c : document.createTextNode(String(c)))); return e; };
    const field = (label, input, hint) => el('label', { class: 'dx-f', style: 'display:grid;gap:4px;margin:0 0 12px' }, el('span', { text: label, style: 'font-weight:700;font-size:13px' }), input, hint ? el('small', { text: hint, style: 'opacity:.7' }) : null);
    const inputCss = 'width:100%;padding:8px 10px;border:1px solid rgba(2,132,199,.35);border-radius:10px;font:inherit;background:#fff;color:#0c4a6e';
    Doxy.openSettings = () => {
        const c = Doxy.config(); const name = el('input', { value: c.name, style: inputCss }), tag = el('input', { value: c.tagline, style: inputCss }), logo = el('input', { value: c.logo, placeholder: 'https://... (optional)', style: inputCss }), foot = el('input', { value: c.footer, placeholder: 'For example: Copyright 2026 My Team', style: inputCss });
        const acc = el('input', { type: 'color', value: c.accent, style: 'width:64px;height:36px;border:0;padding:0;background:none' });
        const theme = el('select', { style: inputCss }, ['auto', 'light', 'dark'].map((t) => { const o = el('option', { value: t, text: { auto: 'Follow the visitor\'s system', light: 'Always light', dark: 'Always dark' }[t] }); if (t === c.theme) o.selected = true; return o; }));
        const box = el('div', {}, field('Site name', name), field('Tagline (also the search description)', tag), field('Logo address', logo), field('Accent color', acc), field('Theme', theme), field('Footer text', foot));
        OfficeShell.dialog('Doxy Site Settings', box, [{ label: 'Cancel', value: false }, { label: 'Save', primary: true, value: function () { const n = Doxy.config(); Object.assign(n, { name: name.value.trim() || 'My Docs', tagline: tag.value.trim(), logo: logo.value.trim(), footer: foot.value.trim(), accent: acc.value, theme: theme.value }); Doxy.saveConfig(n); toast('Site settings saved!'); return true; } }]);
    };
    Doxy.openNavigation = () => {
        const pages = Doxy.pages(); const c = Doxy.config(); const rows = [];
        const tbl = el('div', { style: 'display:grid;gap:8px;max-height:52vh;overflow:auto' }, pages.length ? pages.map((p) => { const sec = el('input', { value: p.section, placeholder: 'Section (optional)', style: inputCss + ';max-width:220px' }); const hid = el('input', { type: 'checkbox' }); hid.checked = p.hidden; rows.push([p, sec, hid]); return el('div', { style: 'display:grid;grid-template-columns:1fr 220px auto;gap:10px;align-items:center' }, el('div', {}, el('b', { text: p.title }), el('small', { text: '  /' + (p.slug === 'index' ? '' : p.slug + '.html'), style: 'opacity:.6' })), sec, el('label', { style: 'font-size:13px;display:flex;gap:5px;align-items:center' }, hid, 'Hide')); }) : [el('p', { text: 'Your document has no pages yet. Write something, and press New Page (Insert or Home) to start the next page!' })]);
        const intro = el('p', { text: 'Every page of your document is a page of the site, in the same order. Give pages the same section name to group them in the sidebar. The first page is the home page!', style: 'margin:0 0 12px' });
        OfficeShell.dialog('Doxy Navigation', el('div', {}, intro, tbl), [{ label: 'Cancel', value: false }, { label: 'Save', primary: true, value: function () { const n = Doxy.config(); rows.forEach(([p, sec, hid]) => { if (sec.value.trim()) n.nav[p.slug] = sec.value.trim(); else delete n.nav[p.slug]; if (hid.checked) n.hidden[p.slug] = true; else delete n.hidden[p.slug]; }); Doxy.saveConfig(n); toast('Navigation saved!'); return true; } }]);
    };
    Doxy.preview = async () => {
        toast('Building the preview...');
        try { const f = await Doxy.build('spa'); const fr = el('iframe', { style: 'width:min(1040px,80vw);height:68vh;border:1px solid rgba(2,132,199,.35);border-radius:12px;background:#fff', title: 'Site preview' }); fr.srcdoc = f['index.html']; OfficeShell.dialog('Doxy Preview', fr, [{ label: 'Close', primary: true, value: true }]); } catch (e) { toast(e.message || 'Could not build the preview!'); }
    };
    Doxy.exportZip = async () => {
        toast('Building your site...');
        try { const f = await Doxy.build('multi'); const c = Doxy.config(); download(slugify(c.name) + '-site.zip', Doxy.zip(f)); toast('Your site is ready: ' + Object.keys(f).filter((k) => /\.html$/.test(k)).length + ' pages in a ZIP!'); } catch (e) { toast(e.message || 'Could not build the site!'); }
    };
    Doxy.exportSingle = async () => {
        try { const f = await Doxy.build('spa'); download(slugify(Doxy.config().name) + '.html', new Blob([f['index.html']], { type: 'text/html' })); toast('Saved the whole site as one HTML file!'); } catch (e) { toast(e.message || 'Could not build the site!'); }
    };
    Doxy.howTo = () => {
        const b = el('div', { style: 'line-height:1.6' }, el('p', { text: 'Export gives you a ZIP of plain files. Unzip it and upload the folder anywhere that hosts static websites:' }), el('ul', {}, el('li', { text: 'GitHub Pages: put the files in a repository and turn on Pages.' }), el('li', { text: 'Netlify or Cloudflare Pages: drag the folder onto the dashboard.' }), el('li', { text: 'Your own server: copy the files into the public folder.' })), el('p', { text: 'Open index.html to look at it on your computer first. Search, dark mode and the sidebar all work without a server!' }));
        OfficeShell.dialog('How to Publish a Doxy Site', b, [{ label: 'Got it', primary: true, value: true }]);
    };
})(typeof window !== 'undefined' ? window : globalThis);
