/* Flowbin extras (Unlicense / CC0): page history, tags, outline, link graph, template gallery, import and export (ZIP),
   task reminders, a focus timer, keyboard help and sharing a page to the web. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico; const E = FB.entities;
    const C = () => FB.cloud;

    // ============ page history (kept on this device) ============
    const H = FB.hist = (() => {
        const key = () => 'flowbin_hist_' + (FB.cloud && FB.cloud.wid ? FB.cloud.wid : 'local'); let timers = {};
        const load = () => { try { return JSON.parse(localStorage.getItem(key()) || '{}'); } catch (e) { return {}; } };
        const save = (m) => { let s = JSON.stringify(m); while (s.length > 1500000) { const ids = Object.keys(m).sort((a, b) => (m[a][m[a].length - 1] || { at: 0 }).at - (m[b][m[b].length - 1] || { at: 0 }).at); if (!ids.length) break; delete m[ids[0]]; s = JSON.stringify(m); } try { localStorage.setItem(key(), s); } catch (e) { /* full */ } };
        function snap(id, force) {
            const p = FB.get(id); if (!p || p.type !== 'page') return; const m = load(); const arr = m[id] || []; const last = arr[arr.length - 1];
            if (last && last.body === p.body && last.title === p.title) return; if (!force && !p.body && !last) return;
            arr.push({ at: Date.now(), title: p.title, body: p.body || '', by: FB.actor ? FB.actor.name : (C().user ? C().user.display : 'You') });
            while (arr.length > 30) { const i = arr.findIndex((v, k) => k > 0 && k < arr.length - 8); arr.splice(i < 0 ? 1 : i, 1); }   // keep the first, the recent ones, and thin out the middle
            m[id] = arr; save(m);
        }
        function touch(id) { clearTimeout(timers[id]); timers[id] = setTimeout(() => snap(id), 20000); }
        return { snap, touch, list: (id) => (load()[id] || []).slice().reverse() };
    })();
    FB.subscribe((k, id) => { if (k === 'page-edit' && id) H.touch(id); });
    root.addEventListener('pagehide', () => { try { const r = FB.pageRoute && FB.pageRoute(); if (r) H.snap(r); } catch (e) { /* fine */ } });

    function lineDiff(a, b) {
        const A = a.split('\n'), B = b.split('\n'); const pairs = E.lcs(A, B); if (!pairs) return [{ t: '-', x: '(too large to compare)' }];
        const out = []; let i = 0, j = 0; for (const [pi, pj] of pairs) { while (i < pi) out.push({ t: '-', x: A[i++] }); while (j < pj) out.push({ t: '+', x: B[j++] }); out.push({ t: ' ', x: A[i] }); i++; j++; }
        while (i < A.length) out.push({ t: '-', x: A[i++] }); while (j < B.length) out.push({ t: '+', x: B[j++] }); return out;
    }
    UI.historyDialog = function (pageId, onRestore) {
        const p = FB.get(pageId); H.snap(pageId, true); const versions = H.list(pageId); const view = h('div', { class: 'diffbox' }); let cur = null;
        const list = h('div', { class: 'vlist' });
        const show = (v) => {
            cur = v; list.querySelectorAll('.vitem').forEach((x) => x.classList.toggle('on', x._v === v)); view.textContent = '';
            const d = lineDiff(v.body, FB.get(pageId).body || ''); const changes = d.filter((x) => x.t !== ' ').length;
            view.append(h('p', { class: 'muted sm', text: changes ? 'Compared with now: red lines were in this version, green lines are in the page today.' : 'This version is the same as the page today.' }), h('pre', { class: 'diff' }, d.slice(0, 400).map((x) => h('div', { class: 'dl ' + (x.t === '+' ? 'add' : x.t === '-' ? 'del' : ''), text: (x.t === ' ' ? '  ' : x.t + ' ') + x.x }))));
        };
        if (!versions.length) list.append(h('p', { class: 'muted sm pad', text: 'No saved versions yet. Versions are saved a little after you stop typing.' }));
        for (const v of versions) { const it = h('button', { class: 'vitem', onclick: () => show(v) }, h('b', { text: new Date(v.at).toLocaleString(undefined, { month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' }) }), h('small', { text: (v.by || '') + ' · ' + v.body.split(/\s+/).filter(Boolean).length + ' words' })); it._v = v; list.append(it); }
        UI.modal('Version history of "' + p.title + '"', h('div', { class: 'histwrap' }, list, view), { wide: true, footer: (close) => [h('span', { class: 'muted sm grow', text: 'Versions are stored on this device only.' }), h('button', { class: 'btn', text: 'Close', onclick: close }), h('button', { class: 'btn pri', text: 'Restore this version', onclick: () => { if (!cur) return UI.toast('Pick a version first.', { bad: true }); H.snap(pageId, true); FB.updatePage(pageId, { body: cur.body, title: cur.title }); UI.toast('Restored.'); close(); onRestore && onRestore(); } })] });
        if (versions[0]) show(versions[0]);
    };

    // ============ tags and the outline ============
    UI.tagBar = function (p) {
        const box = h('div', { class: 'tagbar' }); const ro = C().readOnly();
        const draw = () => {
            box.textContent = ''; const cur = FB.get(p.id); const tags = (cur && cur.tags) || [];
            for (const t of tags) box.append(h('a', { class: 'tagpill', href: '#/tag/' + encodeURIComponent(t) }, '#' + t, ro ? null : h('button', { class: 'tx', title: 'Remove tag', 'aria-label': 'Remove tag ' + t, onclick: (e) => { e.preventDefault(); e.stopPropagation(); FB.updatePage(p.id, { tags: tags.filter((x) => x !== t) }); draw(); } }, '×')));
            if (!ro) box.append(h('button', { class: 'tagadd', onclick: async () => { const all = FB.allTags(); const t = await UI.ask('Add a tag', all.length ? 'Tag (existing: ' + all.slice(0, 6).map((x) => x[0]).join(', ') + ')' : 'Tag name', '', 'Add'); const name = (t || '').trim().replace(/^#/, '').toLowerCase().replace(/[^a-z0-9_-]+/g, '-'); if (!name) return; if (!tags.includes(name)) FB.updatePage(p.id, { tags: tags.concat(name) }); draw(); } }, ico('plus'), tags.length ? '' : 'Add tag'));
        };
        draw(); return box;
    };
    FB.allTags = () => { const m = {}; for (const p of Object.values(FB.pages())) if (!p.trashed) for (const t of p.tags || []) m[t] = (m[t] || 0) + 1; return Object.entries(m).sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0])); };
    UI.tagView = function (tag) {
        const el = h('div', { class: 'screen' }); const pages = Object.values(FB.pages()).filter((p) => !p.trashed && (p.tags || []).includes(tag)).sort((a, b) => b.updated - a.updated);
        el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: '#' + tag }), h('p', { class: 'muted', text: pages.length + (pages.length === 1 ? ' page' : ' pages') + ' with this tag' }))));
        if (!pages.length) el.append(h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text: 'No pages have this tag.' })));
        else el.append(h('div', { class: 'ftable' }, pages.map((p) => h('div', { class: 'frow' }, h('a', { class: 'fname', href: '#/p/' + p.id }, UI.pageIcon(p), h('span', { text: p.title })), h('span', { class: 'muted sm', text: p.type }), h('span', { class: 'muted sm', text: UI.ago(p.updated) }), h('span'), h('span'), h('span')))));
        return el;
    };
    UI.outline = function (p, bodyEl) {
        const heads = []; (p.body || '').split('\n').forEach((l) => { const m = /^(#{1,6})\s+(.*)$/.exec(l); if (m) heads.push({ lvl: m[1].length, text: m[2].replace(/[*_`=]/g, '').trim() }); });
        const box = h('nav', { class: 'outline', 'aria-label': 'Outline' }, h('b', { text: 'Outline' }));
        if (!heads.length) box.append(h('p', { class: 'muted sm', text: 'Add headings with # to build an outline.' }));
        heads.forEach((hd) => box.append(h('button', { class: 'olitem l' + hd.lvl, onclick: () => { const els = [...bodyEl.querySelectorAll('h1, h2, h3, h4, h5, h6')]; const t = els.find((e) => e.textContent.replace(/[*_`=]/g, '').trim().startsWith(hd.text.slice(0, 30))); if (t) t.scrollIntoView({ behavior: 'smooth', block: 'start' }); } }, hd.text)));
        return box;
    };
    FB.pageStats = (p) => { const words = (p.body || '').replace(/[#*_`=>|\-]/g, ' ').split(/\s+/).filter(Boolean).length; return { words, minutes: Math.max(1, Math.round(words / 220)) }; };

    // extra items for a page's "..." menu
    UI.extraPageMenu = function (p, redraw) {
        const v = p.view || {}; const setView = (patch) => { FB.updatePage(p.id, { view: Object.assign({}, p.view || {}, patch) }); redraw(); }; const ro = C().readOnly(); const items = [];
        if (!ro) items.push({ sep: true }, { label: p.cover ? 'Change cover' : 'Add cover', icon: 'image', onclick: () => UI.coverDialog(p, redraw) }, { label: 'Move to...', icon: 'folder', onclick: () => UI.moveDialog(p) }, { label: 'Save as template', icon: 'layout-grid', onclick: () => FB.saveAsTemplate(p) });
        if (p.type === 'page') {
            items.push({ label: v.outline ? 'Hide outline' : 'Show outline', icon: 'list', onclick: () => setView({ outline: !v.outline }) }, { label: v.wide ? 'Normal width' : 'Full width', icon: 'expand', onclick: () => setView({ wide: !v.wide }) },
                { label: 'Font: ' + (v.font === 'serif' ? 'Serif' : v.font === 'mono' ? 'Mono' : 'Sans') + ' (change)', icon: 'type', onclick: () => setView({ font: v.font === 'serif' ? 'mono' : v.font === 'mono' ? '' : 'serif' }) });
            if (!ro) items.push({ label: p.locked ? 'Unlock page' : 'Lock page', icon: 'lock', onclick: () => { FB.updatePage(p.id, { locked: !p.locked }); redraw(); } });
            items.push({ label: 'Version history', icon: 'clock', onclick: () => UI.historyDialog(p.id, redraw) });
        }
        if (p.type === 'page') items.push({ label: 'Present as slides', icon: 'play', onclick: () => UI.present(p) }, { label: 'Copy as Markdown', icon: 'copy', onclick: () => { try { navigator.clipboard.writeText('# ' + p.title + '\n\n' + (p.body || '')); UI.toast('Copied the page as Markdown.'); } catch (e) { UI.toast('Could not copy.', { bad: true }); } } });
        items.push({ label: 'Print or save as PDF', icon: 'download', onclick: () => root.print() });
        if (C().mode === 'cloud' && !ro && p.type === 'page') items.push({ label: 'Share to the web', icon: 'globe', onclick: () => UI.shareDialog(p) });
        return items;
    };


    // ============ page covers ============
    const GRADS = [['Froggy', 'linear-gradient(135deg, #6fd42f 0%, #1f5d00 100%)'], ['Night', 'linear-gradient(135deg, #1a1a1a 0%, #050505 100%)'], ['Mist', 'linear-gradient(135deg, #f4f4f4 0%, #c4c4c4 100%)'], ['Lime glow', 'radial-gradient(circle at 20% 20%, #8be84e, #0a0a0a 70%)'], ['Steel', 'linear-gradient(135deg, #8c8c8c 0%, #262626 100%)'], ['Sun', 'linear-gradient(135deg, #e0b340 0%, #6fd42f 100%)']];
    FB.coverStyle = (c) => (!c ? '' : c.kind === 'image' ? 'background-image:url("' + String(c.value).replace(/"/g, '%22') + '");background-size:cover;background-position:center' : 'background:' + c.value);
    UI.coverDialog = function (p, redraw) {
        const url = h('input', { class: 'inp', placeholder: 'Paste a picture address (https://...)', 'aria-label': 'Picture address' });
        const sw = h('div', { class: 'coverpick' }, GRADS.map(([n, g]) => h('button', { class: 'coversw', title: n, 'aria-label': n, style: 'background:' + g, onclick: () => { FB.updatePage(p.id, { cover: { kind: 'gradient', value: g } }); m.close(); redraw(); } })));
        const m = UI.modal('Page cover', h('div', { class: 'form' }, sw, url), { footer: (close) => [p.cover ? h('button', { class: 'btn danger', text: 'Remove cover', onclick: () => { FB.updatePage(p.id, { cover: null }); close(); redraw(); } }) : null, h('span', { class: 'grow' }), h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Use picture', onclick: () => { const u = url.value.trim(); if (!/^https:\/\//i.test(u)) return UI.toast('Use an https:// picture address.', { bad: true }); FB.updatePage(p.id, { cover: { kind: 'image', value: u } }); close(); redraw(); } })] });
    };
    // ============ move a page ============
    UI.moveDialog = function (p) {
        const bad = new Set([p.id].concat(FB.descendants(p.id))); const q = h('input', { class: 'inp', placeholder: 'Search pages', 'aria-label': 'Search pages' }); const list = h('div', { class: 'vlist movelist' });
        const m = UI.modal('Move "' + p.title + '"', h('div', {}, q, list));
        const draw = () => { list.textContent = ''; const s = q.value.trim().toLowerCase(); const items = [{ id: null, title: 'Top level', type: 'root' }].concat(Object.values(FB.pages()).filter((x) => !x.trashed && !bad.has(x.id) && x.type === 'page' && (!s || x.title.toLowerCase().includes(s))).slice(0, 80)); items.forEach((x) => list.append(h('button', { class: 'vitem', onclick: () => { try { FB.movePage(p.id, x.id); UI.toast('Moved.'); m.close(); } catch (e) { UI.toast(e.message, { bad: true }); } } }, h('b', { text: x.title }), h('small', { text: x.id ? FB.pathOf(x.id).map((y) => y.title).join(' / ') : 'No parent' })))); }; q.addEventListener('input', draw); draw();
    };
    // ============ your own templates ============
    FB.customTemplates = () => (FB.ws().settings.templates || []);
    FB.saveAsTemplate = async function (p) {
        const name = await UI.ask('Save as template', 'Template name', p.title, 'Save'); if (!name || !name.trim()) return; const t = { id: FB.uid('t'), name: name.trim().slice(0, 60), type: p.type, icon: p.icon || '', created: Date.now() };
        if (p.type === 'page') t.body = p.body || ''; else { t.props = p.props.filter((x) => x.type !== 'relation' && x.type !== 'rollup').map((x) => ({ name: x.name, type: x.type, options: x.options, expr: x.expr })); t.rows = p.rows.slice(0, 20).map((r) => Object.fromEntries(p.props.filter((x) => !['formula', 'rollup', 'relation'].includes(x.type)).map((x) => [x.name, r.cells[x.id]]))); t.views = p.views.map((v) => ({ name: v.name, type: v.type })); }
        FB.ws().settings.templates = FB.customTemplates().concat(t); FB.changed('settings'); UI.toast('Saved. Find it under My templates.');
    };
    FB.makeFromCustom = (t, parent) => {
        if (t.type === 'page') return FB.createPage({ parent, title: t.name, icon: t.icon, body: t.body });
        const props = (t.props || []).filter((x, i) => i > 0 || x.type !== 'title'); const first = (t.props || [])[0]; const d = FB.createDatabase({ parent, title: t.name, icon: t.icon, properties: [{ name: first ? first.name : 'Name', type: 'title' }].concat(props), rows: t.rows || [] });
        const have = new Set(d.views.map((v) => v.type)); for (const v of t.views || []) if (!have.has(v.type) && ['list', 'gallery', 'chart'].includes(v.type)) d.views.push({ id: FB.uid('v'), name: v.name, type: v.type, sorts: [], filters: [] });
        return d;
    };

    // ============ the link graph ============
    UI.graphView = function () {
        const el = h('div', { class: 'screen graph' }); const cv = h('canvas', { class: 'gcanvas', role: 'img', 'aria-label': 'Graph of your pages and how they link' });
        el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Graph' }), h('p', { class: 'muted', text: 'Your pages and how they connect through links, sub-pages and embedded databases. Drag to move things, scroll to zoom, click a page to open it.' }))), h('div', { class: 'gwrap' }, cv));
        const pages = Object.values(FB.pages()).filter((p) => !p.trashed); const idx = new Map(pages.map((p, i) => [p.id, i])); const byTitle = new Map(pages.map((p) => [p.title.toLowerCase(), p.id]));
        const edges = []; for (const p of pages) { if (p.parent && idx.has(p.parent)) edges.push([idx.get(p.id), idx.get(p.parent), 'p']); for (const m of (p.body || '').matchAll(/\[\[([^\]\n]+)\]\]/g)) { const t = byTitle.get(m[1].trim().toLowerCase()); if (t && t !== p.id) edges.push([idx.get(p.id), idx.get(t), 'l']); } for (const m of (p.body || '').matchAll(/::flowbin-db\{([^}|]+)/g)) if (idx.has(m[1].trim())) edges.push([idx.get(p.id), idx.get(m[1].trim()), 'e']); }
        const deg = new Array(pages.length).fill(0); edges.forEach(([a, b]) => { deg[a]++; deg[b]++; });
        const nodes = pages.map((p, i) => ({ p, x: (Math.random() - .5) * 400, y: (Math.random() - .5) * 300, vx: 0, vy: 0, r: 6 + Math.min(14, deg[i] * 2) }));
        let W = 800, H = 520, scale = 1, ox = 0, oy = 0, hover = -1, drag = -1, pan = null, ticks = 0, raf = 0;
        const fit = () => { const r = cv.parentElement.getBoundingClientRect(); const dpr = root.devicePixelRatio || 1; W = Math.max(300, r.width); H = Math.max(360, Math.min(640, innerHeight - 220)); cv.width = W * dpr; cv.height = H * dpr; cv.style.width = W + 'px'; cv.style.height = H + 'px'; cv.getContext('2d').setTransform(dpr, 0, 0, dpr, 0, 0); };
        const css = (n) => getComputedStyle(document.documentElement).getPropertyValue(n).trim();
        const step = () => {
            const k = Math.max(0.02, 1 - ticks / 400);
            for (let i = 0; i < nodes.length; i++) { const a = nodes[i]; for (let j = i + 1; j < nodes.length; j++) { const b = nodes[j]; let dx = a.x - b.x, dy = a.y - b.y; let d2 = dx * dx + dy * dy + 0.01; if (d2 > 90000) continue; const f = 1800 / d2; const d = Math.sqrt(d2); dx /= d; dy /= d; a.vx += dx * f * k; a.vy += dy * f * k; b.vx -= dx * f * k; b.vy -= dy * f * k; } a.vx -= a.x * 0.004; a.vy -= a.y * 0.004; }
            for (const [i, j] of edges) { const a = nodes[i], b = nodes[j]; const dx = b.x - a.x, dy = b.y - a.y; const d = Math.sqrt(dx * dx + dy * dy) + 0.01; const f = (d - 90) * 0.02 * k; a.vx += dx / d * f; a.vy += dy / d * f; b.vx -= dx / d * f; b.vy -= dy / d * f; }
            nodes.forEach((n, i) => { if (i === drag) { n.vx = n.vy = 0; return; } n.vx *= 0.8; n.vy *= 0.8; n.x += n.vx; n.y += n.vy; }); ticks++;
        };
        const draw = () => {
            const g = cv.getContext('2d'); g.clearRect(0, 0, W, H); g.save(); g.translate(W / 2 + ox, H / 2 + oy); g.scale(scale, scale);
            const accent = css('--accent') || '#6fd42f', text = css('--text') || '#fff', muted = css('--muted') || '#888', line = css('--line') || '#333';
            for (const [i, j, t] of edges) { const a = nodes[i], b = nodes[j]; g.strokeStyle = hover >= 0 && (i === hover || j === hover) ? accent : line; g.lineWidth = (hover >= 0 && (i === hover || j === hover) ? 2 : 1) / scale; g.setLineDash(t === 'e' ? [4 / scale, 4 / scale] : []); g.beginPath(); g.moveTo(a.x, a.y); g.lineTo(b.x, b.y); g.stroke(); } g.setLineDash([]);
            nodes.forEach((n, i) => { g.beginPath(); g.arc(n.x, n.y, n.r, 0, 7); g.fillStyle = n.p.type === 'database' ? accent : n.p.favorite ? '#e0b340' : text; g.globalAlpha = hover >= 0 && i !== hover && !edges.some(([a, b]) => (a === hover && b === i) || (b === hover && a === i)) ? 0.35 : 1; g.fill(); g.globalAlpha = 1; });
            g.font = (12 / Math.max(.6, scale)) + 'px ' + (getComputedStyle(document.body).fontFamily); g.textAlign = 'center'; nodes.forEach((n, i) => { if (scale < 0.5 && i !== hover && deg[i] < 3) return; g.fillStyle = i === hover ? accent : muted; g.fillText(n.p.title.slice(0, 26), n.x, n.y + n.r + 14 / scale); });
            g.restore();
        };
        const loop = () => { if (!el.isConnected) return; if (ticks < 600 || drag >= 0) step(); draw(); raf = requestAnimationFrame(loop); };
        const pos = (e) => { const r = cv.getBoundingClientRect(); return [(e.clientX - r.left - W / 2 - ox) / scale, (e.clientY - r.top - H / 2 - oy) / scale]; };
        const at = (e) => { const [x, y] = pos(e); for (let i = nodes.length - 1; i >= 0; i--) { const n = nodes[i]; if ((n.x - x) ** 2 + (n.y - y) ** 2 <= (n.r + 4) ** 2) return i; } return -1; };
        let downAt = null;
        cv.addEventListener('pointerdown', (e) => { cv.setPointerCapture(e.pointerId); downAt = [e.clientX, e.clientY]; const i = at(e); if (i >= 0) { drag = i; ticks = Math.min(ticks, 300); } else pan = [e.clientX - ox, e.clientY - oy]; });
        cv.addEventListener('pointermove', (e) => { if (drag >= 0) { const [x, y] = pos(e); nodes[drag].x = x; nodes[drag].y = y; } else if (pan) { ox = e.clientX - pan[0]; oy = e.clientY - pan[1]; } else { hover = at(e); cv.style.cursor = hover >= 0 ? 'pointer' : 'grab'; } });
        cv.addEventListener('pointerup', (e) => { const click = downAt && Math.abs(e.clientX - downAt[0]) < 4 && Math.abs(e.clientY - downAt[1]) < 4; if (click && drag >= 0) UI.go('#/p/' + nodes[drag].p.id); drag = -1; pan = null; });
        cv.addEventListener('wheel', (e) => { e.preventDefault(); const f = e.deltaY < 0 ? 1.12 : 0.89; scale = Math.max(0.2, Math.min(3, scale * f)); }, { passive: false });
        const ro = new ResizeObserver(() => fit()); setTimeout(() => { if (el.isConnected) { ro.observe(cv.parentElement); fit(); loop(); } }, 0);
        if (!pages.length) el.append(h('p', { class: 'muted', text: 'No pages yet.' }));
        return el;
    };

    // ============ templates ============
    const day = (n) => FB.parseDate((n >= 0 ? '+' : '') + n + 'd');
    const T = (id, cat, name, icon, desc, make) => ({ id, cat, name, icon, desc, make });
    const more = [
        T('prd', 'Product', 'Product requirements', 'target', 'Problem, goals, scope, user stories and launch checklist', (par) => FB.createPage({ parent: par, title: 'PRD: New feature', icon: 'target', body: '::banner Product requirements | Draft | blue\n\n## Problem\n\nWho has it, how often, and what does it cost them?\n\n## Goals and success metrics\n\n- Goal: \n- Metric: \n\n## Scope\n\n::columns 2\n**In scope**\n- \n|||\n**Out of scope**\n- \n::end\n\n## User stories\n\n- As a ..., I want ..., so that ...\n\n## Launch checklist\n\n- [ ] Design reviewed\n- [ ] Engineering estimate\n- [ ] Docs and support ready\n- [ ] Announcement written\n' })),
        T('okr', 'Product', 'OKRs', 'flag', 'Objectives with key results and progress', (par) => { const d = FB.createDatabase({ parent: par, title: 'OKRs', icon: 'flag', properties: [{ name: 'Objective', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Not started', color: 'gray' }, { name: 'On track', color: 'green' }, { name: 'At risk', color: 'orange' }, { name: 'Done', color: 'blue' }] }, { name: 'Key result', type: 'text' }, { name: 'Target', type: 'number' }, { name: 'Current', type: 'number' }, { name: 'Progress', type: 'formula', expr: 'if({Target} == 0, "", round({Current} / {Target} * 100) + "%")' }, { name: 'Owner', type: 'text' }], rows: [{ Objective: 'Grow active teams', 'Key result': 'Weekly active teams', Target: 200, Current: 120, Status: 'On track' }, { Objective: 'Improve onboarding', 'Key result': 'Day-7 retention %', Target: 60, Current: 41, Status: 'At risk' }] }); return d; }),
        T('sprint', 'Product', 'Sprint board', 'kanban', 'A kanban board with assignees and story points', (par) => FB.createDatabase({ parent: par, title: 'Sprint board', icon: 'kanban', properties: [{ name: 'Task', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Backlog', color: 'gray' }, { name: 'In progress', color: 'blue' }, { name: 'In review', color: 'orange' }, { name: 'Done', color: 'green' }] }, { name: 'Assignee', type: 'select' }, { name: 'Points', type: 'number' }, { name: 'Due', type: 'date' }], rows: [{ Task: 'Set up project', Status: 'Done', Points: 2, Due: day(-2) }, { Task: 'Build the first screen', Status: 'In progress', Points: 5, Due: day(3) }, { Task: 'Write tests', Status: 'Backlog', Points: 3, Due: day(6) }] })),
        T('bugs', 'Product', 'Bug tracker', 'alert-triangle', 'Severity, status and reproduction notes', (par) => FB.createDatabase({ parent: par, title: 'Bug tracker', icon: 'alert-triangle', properties: [{ name: 'Bug', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Open', color: 'red' }, { name: 'Investigating', color: 'orange' }, { name: 'Fixed', color: 'green' }, { name: 'Won\'t fix', color: 'gray' }] }, { name: 'Severity', type: 'select', options: [{ name: 'Critical', color: 'red' }, { name: 'High', color: 'orange' }, { name: 'Medium', color: 'blue' }, { name: 'Low', color: 'gray' }] }, { name: 'Reported', type: 'date' }, { name: 'Assignee', type: 'select' }], rows: [{ Bug: 'Login fails on Safari', Status: 'Investigating', Severity: 'High', Reported: day(-1) }] })),
        T('roadmap', 'Product', 'Roadmap', 'rocket', 'A timeline of initiatives', (par) => FB.createDatabase({ parent: par, title: 'Roadmap', icon: 'rocket', properties: [{ name: 'Initiative', type: 'title' }, { name: 'Status', type: 'status' }, { name: 'Start', type: 'date' }, { name: 'End', type: 'date' }, { name: 'Owner', type: 'text' }], rows: [{ Initiative: 'Beta launch', Status: 'Doing', Start: day(0), End: day(14) }, { Initiative: 'Public launch', Status: 'To do', Start: day(15), End: day(30) }] })),
        T('content', 'Marketing', 'Content calendar', 'calendar-days', 'Posts by channel and publish date', (par) => FB.createDatabase({ parent: par, title: 'Content calendar', icon: 'calendar-days', properties: [{ name: 'Post', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Idea', color: 'gray' }, { name: 'Drafting', color: 'blue' }, { name: 'Scheduled', color: 'orange' }, { name: 'Published', color: 'green' }] }, { name: 'Channel', type: 'multi', options: ['Blog', 'Newsletter', 'Social'] }, { name: 'Publish', type: 'date' }], rows: [{ Post: 'Launch announcement', Status: 'Drafting', Channel: 'Blog,Social', Publish: day(5) }] })),
        T('crm2', 'Sales', 'Deal pipeline', 'users', 'Deals by stage with value and a weighted forecast', (par) => FB.createDatabase({ parent: par, title: 'Deal pipeline', icon: 'users', properties: [{ name: 'Deal', type: 'title' }, { name: 'Stage', type: 'status', options: [{ name: 'Lead', color: 'gray' }, { name: 'Qualified', color: 'blue' }, { name: 'Proposal', color: 'orange' }, { name: 'Won', color: 'green' }, { name: 'Lost', color: 'red' }] }, { name: 'Value', type: 'number' }, { name: 'Probability %', type: 'number' }, { name: 'Weighted', type: 'formula', expr: '{Value} * {Probability %} / 100' }, { name: 'Close date', type: 'date' }], rows: [{ Deal: 'Acme renewal', Stage: 'Proposal', Value: 12000, 'Probability %': 60, 'Close date': day(20) }, { Deal: 'Globex pilot', Stage: 'Qualified', Value: 5000, 'Probability %': 30, 'Close date': day(40) }] })),
        T('oneone', 'Team', '1:1 notes', 'users', 'Agenda, feedback, goals and follow-ups', (par) => FB.createPage({ parent: par, title: '1:1: ' + FB.today(), icon: 'users', body: '## Check-in\n\nHow are things going?\n\n## Agenda\n\n- \n\n## Feedback\n\n- Going well: \n- To improve: \n\n## Goals\n\n- \n\n## Follow-ups\n\n- [ ] \n' })),
        T('retro', 'Team', 'Retrospective', 'history', 'What went well, what did not, what to try', (par) => FB.createPage({ parent: par, title: 'Retro: ' + FB.today(), icon: 'history', body: '::columns 3\n::tip Went well\n- \n::end\n|||\n::warning Did not go well\n- \n::end\n|||\n::info Try next\n- \n::end\n::end\n\n## Actions\n\n- [ ] \n' })),
        T('decisions', 'Team', 'Decision log', 'check', 'Decisions, context and owners', (par) => FB.createDatabase({ parent: par, title: 'Decision log', icon: 'check', properties: [{ name: 'Decision', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Proposed', color: 'gray' }, { name: 'Accepted', color: 'green' }, { name: 'Rejected', color: 'red' }] }, { name: 'Decided', type: 'date' }, { name: 'Owner', type: 'text' }, { name: 'Why', type: 'text' }] })),
        T('onboard', 'Team', 'Onboarding plan', 'graduation-cap', 'A first-30-days checklist for a new hire', (par) => FB.createPage({ parent: par, title: 'Onboarding plan', icon: 'graduation-cap', body: '## Week 1\n\n- [ ] Accounts and equipment\n- [ ] Meet the team\n- [ ] Read the handbook\n\n## Weeks 2 and 3\n\n- [ ] First small project\n- [ ] Shadow a customer call\n\n## Week 4\n\n- [ ] Feedback conversation\n- [ ] Set goals for the quarter\n' })),
        T('study', 'Personal', 'Study notes', 'book-open', 'Cornell-style notes with cues and a summary', (par) => FB.createPage({ parent: par, title: 'Study notes', icon: 'book-open', body: '## Topic\n\n::columns 2\n**Cues**\n- \n|||\n**Notes**\n- \n::end\n\n## Summary\n\n' })),
        T('travel', 'Personal', 'Trip planner', 'globe', 'Itinerary, packing list and budget', (par) => FB.createPage({ parent: par, title: 'Trip plan', icon: 'globe', body: '## Itinerary\n\n::agenda\n- 09:00 Depart (60 min)\n::end\n\n## Packing\n\n- [ ] Passport\n- [ ] Chargers\n\n## Budget\n\n| Item | Cost |\n|---|---|\n| Flights |  |\n| Hotel |  |\n' })),
        T('finance', 'Personal', 'Expense tracker', 'shopping-cart', 'Expenses by category with a running total', (par) => FB.createDatabase({ parent: par, title: 'Expenses', icon: 'shopping-cart', properties: [{ name: 'Expense', type: 'title' }, { name: 'Amount', type: 'number' }, { name: 'Category', type: 'select', options: ['Food', 'Transport', 'Home', 'Fun', 'Other'] }, { name: 'Date', type: 'date' }], rows: [{ Expense: 'Groceries', Amount: 54.2, Category: 'Food', Date: day(0) }] }))
    ];
    FB.TEMPLATES = FB.TEMPLATES.map((t) => Object.assign({ cat: 'Basics' }, t)).concat(more);
    UI.templateGallery = function (parent) {
        let q = '', cat = 'All'; const mine = () => FB.customTemplates().map((t) => ({ id: t.id, cat: 'My templates', name: t.name, icon: t.type === 'database' ? 'table' : 'file', desc: t.type === 'database' ? 'Your database template' : 'Your page template', make: (par) => FB.makeFromCustom(t, par), custom: t })); const all = () => FB.TEMPLATES.concat(mine()); const cats = () => ['All'].concat([...new Set(all().map((t) => t.cat))]);
        const grid = h('div', { class: 'tgrid' }); const search = h('input', { class: 'inp', placeholder: 'Search templates', 'aria-label': 'Search templates' });
        const m = UI.modal('Start from a template', h('div', {}, search, h('div', { class: 'tcats' }), grid), { wide: true });
        const draw = () => {
            const cc = m.box.querySelector('.tcats'); cc.textContent = ''; cats().forEach((c) => cc.append(h('button', { class: 'vtab' + (c === cat ? ' on' : ''), onclick: () => { cat = c; draw(); }, text: c })));
            grid.textContent = ''; all().filter((t) => (cat === 'All' || t.cat === cat) && (!q || (t.name + ' ' + t.desc).toLowerCase().includes(q))).forEach((t) => grid.append(h('button', { class: 'tcard2', onclick: () => { m.close(); const p = t.make(parent || null); if (p.type === 'page') FB.setEditing(p.id, true); UI.go('#/p/' + p.id); } }, h('span', { class: 'ti' }, ico(t.icon)), h('b', { text: t.name }), h('small', { text: t.desc }), t.custom ? h('span', { class: 'tdel', title: 'Delete this template', onclick: (e) => { e.stopPropagation(); FB.ws().settings.templates = FB.customTemplates().filter((x) => x.id !== t.custom.id); FB.changed('settings'); draw(); } }, ico('trash')) : null)));
        };
        search.addEventListener('input', () => { q = search.value.trim().toLowerCase(); draw(); }); draw();
    };

    // ============ import and export ============
    const crcT = (() => { const t = new Uint32Array(256); for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
    const crc32 = (b) => { let c = 0xffffffff; for (let i = 0; i < b.length; i++) c = crcT[(c ^ b[i]) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
    FB.zip = function (files) {   // files: [{ name, text }] -> Blob (a plain ZIP without compression)
        const enc = new TextEncoder(); const parts = [], central = []; let offset = 0; const dt = new Date(); const time = (dt.getHours() << 11) | (dt.getMinutes() << 5) | (dt.getSeconds() >> 1), date = ((dt.getFullYear() - 1980) << 9) | ((dt.getMonth() + 1) << 5) | dt.getDate();
        for (const f of files) {
            const name = enc.encode(f.name), data = enc.encode(f.text), crc = crc32(data); const lh = new DataView(new ArrayBuffer(30));
            lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true); lh.setUint16(8, 0, true); lh.setUint16(10, time, true); lh.setUint16(12, date, true); lh.setUint32(14, crc, true); lh.setUint32(18, data.length, true); lh.setUint32(22, data.length, true); lh.setUint16(26, name.length, true); lh.setUint16(28, 0, true);
            parts.push(lh.buffer, name, data);
            const ch = new DataView(new ArrayBuffer(46)); ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true); ch.setUint16(10, 0, true); ch.setUint16(12, time, true); ch.setUint16(14, date, true); ch.setUint32(16, crc, true); ch.setUint32(20, data.length, true); ch.setUint32(24, data.length, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
            central.push(ch.buffer, name); offset += 30 + name.length + data.length;
        }
        let csize = 0; for (const c of central) csize += c.byteLength; const end = new DataView(new ArrayBuffer(22)); end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true); end.setUint32(12, csize, true); end.setUint32(16, offset, true);
        return new Blob(parts.concat(central, [end.buffer]), { type: 'application/zip' });
    };
    UI.exportZip = function () {
        const safe = (s) => String(s || 'Untitled').replace(/[\\/:*?"<>|]+/g, '-').trim().slice(0, 80) || 'Untitled'; const pages = Object.values(FB.pages()).filter((p) => !p.trashed);
        const pathOf = (p) => FB.pathOf(p.id).map((x) => safe(x.title)); const files = [];
        files.push({ name: 'README.md', text: '# Flowbin export\n\nExported ' + new Date().toLocaleString() + '.\n\n- Pages are `.kd` files (Keydown text), in folders that follow your page tree.\n- Databases are `.csv` files.\n- `Files/` holds the files from the Files area.\n- `workspace.fbin` is the full backup that Flowbin can import again.\n' });
        const seen = new Set(); for (const p of pages) { const parts = pathOf(p); let name = parts.join('/'); const hasKids = pages.some((x) => x.parent === p.id); const ext = p.type === 'database' ? '.csv' : '.kd'; let full = hasKids ? name + '/' + safe(p.title) + ext : name + ext; while (seen.has(full)) full = full.replace(/(\.\w+)$/, '-2$1'); seen.add(full); files.push({ name: 'Pages/' + full, text: p.type === 'database' ? FB.toCSV(p) : '# ' + p.title + '\n\n' + (p.body || '') + '\n' }); }
        for (const f of FB.listFiles()) files.push({ name: 'Files/' + f.name, text: f.content });
        files.push({ name: 'workspace.fbin', text: FB.exportWorkspace() });
        const blob = FB.zip(files); const a = h('a', { href: URL.createObjectURL(blob), download: 'flowbin-export-' + FB.today() + '.zip' }); document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 800); UI.toast('Exported ' + pages.length + ' pages and ' + FB.listFiles().length + ' files.');
    };
    // turns files from your computer into pages (md, kd, txt, html), databases (csv) or a workspace (flowbin)
    const htmlToText = (html) => { const d = new DOMParser().parseFromString(html, 'text/html'); const out = []; const walk = (n) => { for (const c of n.childNodes) { if (c.nodeType === 3) { out.push(c.textContent.replace(/\s+/g, ' ')); continue; } if (c.nodeType !== 1) continue; const t = c.tagName.toLowerCase(); if (['script', 'style', 'noscript'].includes(t)) continue; if (/^h[1-6]$/.test(t)) { out.push('\n\n' + '#'.repeat(+t[1]) + ' '); walk(c); out.push('\n\n'); } else if (t === 'li') { out.push('\n- '); walk(c); } else if (['p', 'div', 'br', 'tr'].includes(t)) { walk(c); out.push('\n'); } else if (t === 'a') { out.push('['); walk(c); out.push('](' + (c.getAttribute('href') || '') + ')'); } else if (['b', 'strong'].includes(t)) { out.push('**'); walk(c); out.push('**'); } else if (['i', 'em'].includes(t)) { out.push('*'); walk(c); out.push('*'); } else walk(c); } }; walk(d.body); return out.join('').replace(/\n{3,}/g, '\n\n').trim(); };
    UI.importFiles = async function (fileList, parent) {
        let pages = 0, dbs = 0, last = null;
        for (const f of fileList) {
            try {
                const name = f.name; const ext = FB.extOf(name); const base = name.replace(/\.[^.]+$/, ''); const text = await f.text();
                if (ext === 'fbin' || ext === 'flowbin') { FB.importWorkspace(text, true); UI.toast('Imported the workspace.'); continue; }
                if (ext === 'csv') { last = FB.fromCSV(base, text, parent || null); dbs++; }
                else if (ext === 'html' || ext === 'htm') { last = FB.createPage({ title: base, body: htmlToText(text), parent: parent || null }); pages++; }
                else if (['md', 'kd', 'txt', 'markdown'].includes(ext)) { let body = text; let title = base; const m = /^#\s+(.+)\n+/.exec(body); if (m && ext !== 'txt') { title = m[1].trim(); body = body.slice(m[0].length); } last = FB.createPage({ title, body, parent: parent || null }); pages++; }
                else { FB.writeFile(name, text); UI.toast(name + ' was saved in Files.'); }
            } catch (e) { UI.toast('Could not import ' + f.name + ': ' + e.message, { bad: true }); }
        }
        if (pages + dbs) UI.toast('Imported ' + pages + ' pages and ' + dbs + ' databases.'); if (last) UI.go('#/p/' + last.id);
    };
    UI.importDialog = function (parent) { const inp = h('input', { type: 'file', multiple: true, accept: '.md,.markdown,.kd,.txt,.html,.htm,.csv,.fbin,.flowbin', style: 'display:none' }); document.body.append(inp); inp.addEventListener('change', () => { UI.importFiles([...inp.files], parent); inp.remove(); }); inp.click(); };
    // drop files anywhere on the page to import them
    document.addEventListener('dragover', (e) => { if (e.dataTransfer && [...(e.dataTransfer.types || [])].includes('Files')) e.preventDefault(); });
    document.addEventListener('drop', (e) => { if (e.dataTransfer && e.dataTransfer.files && e.dataTransfer.files.length && !(e.target.closest && e.target.closest('.modal'))) { e.preventDefault(); UI.importFiles([...e.dataTransfer.files], null); } });

    // ============ reminders for tasks ============
    const R = FB.reminders = {
        start() {
            const check = () => {
                try {
                    const db = FB.ws() && Object.values(FB.pages()).find((p) => p.kind === 'tasks' && !p.trashed); if (!db) return; const now = new Date(); if (now.getHours() < 9) return;
                    const st = FB.propBy(db, 'Status'), due = FB.propBy(db, 'Due'); if (!st || !due) return; const t = FB.today(); const key = 'flowbin_remind_' + t; let done = []; try { done = JSON.parse(localStorage.getItem(key) || '[]'); } catch (e) { /* fresh */ }
                    const due0 = db.rows.filter((r) => r.cells[st.id] !== 'Done' && r.cells[due.id] && r.cells[due.id] <= t && !done.includes(r.id)); if (!due0.length) return;
                    due0.forEach((r) => done.push(r.id)); localStorage.setItem(key, JSON.stringify(done)); for (const k of Object.keys(localStorage)) if (/^flowbin_remind_/.test(k) && k !== key) localStorage.removeItem(k);
                    const late = due0.filter((r) => r.cells[due.id] < t).length; const msg = due0.length === 1 ? 'Due today: ' + FB.rowTitle(db, due0[0]) : due0.length + ' tasks need attention' + (late ? ' (' + late + ' overdue)' : '') + '.';
                    UI.toast(msg, { ms: 7000, action: ['Open', () => UI.go('#/p/' + db.id)] }); if (root.Notification && Notification.permission === 'granted') new Notification('Flowbin tasks', { body: msg });
                } catch (e) { /* fine */ }
            };
            setTimeout(check, 4000); setInterval(check, 60000);
        },
        ask: async () => { if (!root.Notification) return UI.toast('This browser has no notifications.', { bad: true }); const r = await Notification.requestPermission(); UI.toast(r === 'granted' ? 'Notifications are on.' : 'Notifications were not allowed.', { bad: r !== 'granted' }); }
    };

    // ============ focus timer ============
    UI.focusTimer = function (anchor) {
        let t = FB.timer; const open = () => {
            const disp = h('div', { class: 'timerbig', 'aria-live': 'off' }); const mode = h('div', { class: 'muted sm center' });
            const upd = () => { const s = FB.timer && FB.timer.end ? Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) : (FB.timer ? FB.timer.left : 25 * 60); disp.textContent = String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0'); mode.textContent = FB.timer ? (FB.timer.kind === 'break' ? 'Break' : 'Focus') + (FB.timer.end ? '' : ' (paused)') : 'Ready to focus'; };
            const body = h('div', { class: 'timerbox' }, mode, disp, h('div', { class: 'row gap center' }, [['Focus 25', 25, 'focus'], ['Break 5', 5, 'break'], ['Long 15', 15, 'break']].map(([l, m, k]) => h('button', { class: 'btn sm', onclick: () => { start(k, m * 60); upd(); } }, l)), h('button', { class: 'btn sm', onclick: () => { if (FB.timer && FB.timer.end) { FB.timer.left = Math.round((FB.timer.end - Date.now()) / 1000); FB.timer.end = 0; } else if (FB.timer) FB.timer.end = Date.now() + FB.timer.left * 1000; upd(); } }, 'Pause or resume'), h('button', { class: 'btn sm danger', onclick: () => { FB.timer = null; upd(); paintPill(); } }, 'Stop')));
            const m = UI.modal('Focus timer', body, { footer: (close) => [h('button', { class: 'btn pri', text: 'Close', onclick: close })], onclose: () => clearInterval(iv) }); const iv = setInterval(() => { if (!body.isConnected) { clearInterval(iv); return; } upd(); }, 500); upd();
        };
        const start = (kind, secs) => { FB.timer = { kind, left: secs, end: Date.now() + secs * 1000 }; paintPill(); };
        const paintPill = () => { for (const b of document.querySelectorAll('.timerpill')) { const s = FB.timer && FB.timer.end ? Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) : 0; b.textContent = ''; b.append(ico('clock'), h('span', { text: FB.timer ? String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0') : 'Focus' })); } };
        open();
    };
    setInterval(() => { if (FB.timer && FB.timer.end && Date.now() >= FB.timer.end) { const k = FB.timer.kind; FB.timer = null; UI.toast(k === 'focus' ? 'Focus session finished. Take a break.' : 'Break is over.', { ms: 8000 }); if (root.Notification && Notification.permission === 'granted') new Notification('Flowbin', { body: k === 'focus' ? 'Focus session finished.' : 'Break is over.' }); } for (const b of document.querySelectorAll('.timerpill')) { const s = FB.timer && FB.timer.end ? Math.max(0, Math.round((FB.timer.end - Date.now()) / 1000)) : 0; const sp = b.querySelector('span'); if (sp) sp.textContent = FB.timer ? String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0') : 'Focus'; } }, 1000);
    UI.timerPill = () => h('button', { class: 'syncpill timerpill', title: 'Focus timer', onclick: (e) => UI.focusTimer(e.currentTarget) }, ico('clock'), h('span', { text: 'Focus' }));


    // ============ present a page as slides ============
    UI.present = function (p0) {
        const p = FB.get(p0.id); let text = p.body || ''; let slides;
        if (/^\s*---\s*$/m.test(text)) slides = text.split(/^\s*---\s*$/m); else { slides = []; let cur = ''; text.split('\n').forEach((l) => { if (/^##?\s/.test(l) && cur.trim()) { slides.push(cur); cur = ''; } cur += l + '\n'; }); if (cur.trim()) slides.push(cur); }
        slides = slides.map((s) => s.trim()).filter(Boolean); slides.unshift('# ' + p.title + '\n\n' + (p.tags && p.tags.length ? p.tags.map((t) => '#' + t).join('  ') : ''));
        let i = 0; const stage = h('div', { class: 'slidebox' }); const count = h('div', { class: 'slidecount' }); const bar = h('div', { class: 'slidebar' }, h('i'));
        const draw = () => {
            stage.textContent = ''; const body = h('div', { class: 'slide kdseg' }); const parts = []; const re = /^[ \t]*::flowbin-db\{([^}|]+)(?:\|([^}]*))?\}[ \t]*$/gm; let last = 0, m; const src = slides[i]; while ((m = re.exec(src))) { if (m.index > last) parts.push({ t: src.slice(last, m.index) }); parts.push({ db: m[1].trim(), view: m[2] }); last = m.index + m[0].length; } if (last < src.length) parts.push({ t: src.slice(last) });
            for (const part of parts) { if (part.t != null) { if (!part.t.trim()) continue; const seg = h('div'); UI.kd(seg, part.t); body.append(seg); } else if (FB.get(part.db)) body.append(UI.dbView(part.db, { embedded: true, viewId: part.view })); }
            stage.append(body); count.textContent = (i + 1) + ' / ' + slides.length; bar.firstChild.style.width = ((i + 1) / slides.length * 100) + '%';
        };
        const go = (d) => { i = Math.max(0, Math.min(slides.length - 1, i + d)); draw(); };
        const root2 = h('div', { class: 'pres', role: 'dialog', 'aria-label': 'Slides' }, bar, stage, h('button', { class: 'ibtn presx', title: 'Exit (Esc)', 'aria-label': 'Exit slides', onclick: () => close() }, ico('x')), count, h('button', { class: 'pnav prev', 'aria-label': 'Previous slide', onclick: () => go(-1) }, ico('arrow-left')), h('button', { class: 'pnav next', 'aria-label': 'Next slide', onclick: () => go(1) }, ico('arrow-right')));
        const key = (e) => { if (e.key === 'Escape') { e.preventDefault(); close(); } else if (['ArrowRight', 'ArrowDown', 'PageDown', ' '].includes(e.key)) { e.preventDefault(); go(1); } else if (['ArrowLeft', 'ArrowUp', 'PageUp'].includes(e.key)) { e.preventDefault(); go(-1); } else if (e.key === 'Home') { i = 0; draw(); } else if (e.key === 'End') { i = slides.length - 1; draw(); } else if (e.key.toLowerCase() === 'f') { if (document.fullscreenElement) document.exitFullscreen(); else root2.requestFullscreen && root2.requestFullscreen(); } };
        const close = () => { document.removeEventListener('keydown', key, true); if (document.fullscreenElement) document.exitFullscreen(); root2.remove(); };
        document.addEventListener('keydown', key, true); document.body.append(root2); draw();
    };
    // ============ embed one view of a database in a page ============
    UI.embedDialog = function (done) {
        const dbs = Object.values(FB.pages()).filter((x) => x.type === 'database' && !x.trashed); if (!dbs.length) return UI.toast('There are no databases yet.', { bad: true });
        const sel = h('select', { class: 'sel', 'aria-label': 'Database' }, dbs.map((d) => h('option', { value: d.id, text: d.title }))); const view = h('select', { class: 'sel', 'aria-label': 'View' });
        const fill = () => { const d = FB.get(sel.value); view.textContent = ''; view.append(h('option', { value: '', text: 'The first view' })); d.views.forEach((v) => view.append(h('option', { value: v.id, text: v.name + ' (' + v.type + ')' }))); }; sel.addEventListener('change', fill); fill();
        UI.modal('Embed a database view', h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'Show a live table, board, chart or calendar right inside the page.' }), sel, view), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Embed', onclick: () => { close(); done('\n::flowbin-db{' + sel.value + (view.value ? '|' + view.value : '') + '}\n'); } })] });
    };
    // ============ focus mode ============
    UI.focusMode = function (on) { document.body.classList.toggle('focusmode', on == null ? !document.body.classList.contains('focusmode') : on); };
    document.addEventListener('keydown', (e) => { const mod = e.ctrlKey || e.metaKey; if (mod && e.key === '\\') { e.preventDefault(); document.body.classList.toggle('sidehid'); } else if (mod && e.shiftKey && e.key.toLowerCase() === 'f') { e.preventDefault(); UI.focusMode(); } });

    // ============ keyboard help ============
    UI.shortcuts = function () {
        const rows = [['Ctrl K', 'Search and commands'], ['Ctrl E', 'Edit or finish editing a page'], ['Ctrl Alt N', 'New page'], ['Ctrl Shift T', 'Quick add a task'], ['Ctrl B / I', 'Bold or italic while writing'], ['Ctrl \\', 'Show or hide the sidebar'], ['Ctrl Shift F', 'Focus mode: just the page'], ['/', 'Block menu while writing'], ['[[', 'Link to a page (type the title in double brackets)'], ['@', 'Mention a person or agent in a comment'], ['Ctrl Enter', 'Send a comment'], ['?', 'This list']];
        UI.modal('Keyboard shortcuts', h('dl', { class: 'keys wide' }, rows.map(([k, d]) => [h('dt', {}, h('kbd', { text: k })), h('dd', { text: d })])));
    };
    document.addEventListener('keydown', (e) => { if (e.key === '?' && !e.ctrlKey && !e.metaKey && !/INPUT|TEXTAREA|SELECT/.test((e.target.tagName || '')) && !e.target.isContentEditable && !document.querySelector('.modal')) { e.preventDefault(); UI.shortcuts(); } });

    // ============ share a page to the web (Flowbin Cloud) ============
    UI.shareDialog = async function (p) {
        const c = C(); let info; try { info = await c.api('/api/w/' + c.wid + '/shares'); } catch (e) { return UI.toast(e.message, { bad: true }); }
        const cur = info.shares.find((s) => s.page === p.id); const link = (tok) => location.origin + '/s/' + tok;
        const body = h('div', { class: 'form' }); const draw = (s) => { body.textContent = ''; if (s) { body.append(h('p', { class: 'mtext', text: 'Anyone with this link can read this page (and the databases shown on it), without signing in. They cannot change anything.' }), h('div', { class: 'recbox sm', text: link(s.token) })); } else body.append(h('p', { class: 'mtext', text: 'Publish a read-only copy of this page, and the databases embedded in it, at a link anyone can open. You can stop sharing at any time.' })); };
        let share = cur; draw(share);
        const m = UI.modal('Share to the web', body, { footer: (close) => { const btn = h('button', { class: 'btn pri' }); const copyB = h('button', { class: 'btn', text: 'Copy link', onclick: () => { try { navigator.clipboard.writeText(link(share.token)); UI.toast('Copied.'); } catch (e) { /* fine */ } } }); const paint = () => { btn.textContent = share ? 'Stop sharing' : 'Publish page'; btn.className = 'btn ' + (share ? 'danger' : 'pri'); copyB.style.display = share ? '' : 'none'; };
            btn.onclick = async () => { try { if (share) { await c.api('/api/w/' + c.wid + '/share', 'POST', { page: p.id, on: false }); share = null; } else { const r = await c.api('/api/w/' + c.wid + '/share', 'POST', { page: p.id, on: true }); share = { token: r.token, page: p.id }; } draw(share); paint(); } catch (e) { UI.toast(e.message, { bad: true }); } };
            paint(); return [copyB, btn, h('button', { class: 'btn', text: 'Close', onclick: close })]; } });
    };
})(typeof window !== 'undefined' ? window : globalThis);
