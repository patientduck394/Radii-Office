/* Flowbin UI helpers (Unlicense / CC0): small building blocks the screens share. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui = {};
    const ICONS = root.PHV_ALL || {};
    UI.ICONS = ICONS;
    // names the app uses that Vadivam spells differently
    const ALIAS = { back: 'arrow-left', 'alert-triangle': 'triangle-exclamation-point', 'arrow-up-down': 'arrow-up', 'book-open': 'book', 'calendar-days': 'calendar', 'eye-off': 'eye', 'file-plus': 'file', 'filter': 'funnel', 'history': 'clock', 'home': 'house', 'layout-list': 'list', 'maximize-2': 'expand', 'panel-left': 'menu', 'align-left': 'scroll-text', 'circle-dot': 'circle', 'check-square': 'circle-check', 'columns-3': 'kanban', 'list-ordered': 'list', 'h1': 'type', 'h2': 'type', 'bold': 'type', 'music': 'image', 'chart-bar': 'layout-grid', 'database': 'database' };
    const has = (n) => !!(ICONS[n] || ICONS[ALIAS[n]]); UI.hasIcon = has;
    const iconSrc = (n) => ICONS[n] || ICONS[ALIAS[n]] || '<circle cx="12" cy="12" r="2"/>';

    // h('div', { class, onclick, style }, ...children): children can be strings, nodes, arrays, null
    UI.h = function h(tag, attrs) {
        const el = document.createElement(tag);
        for (const [k, v] of Object.entries(attrs || {})) {
            if (v == null || v === false) continue;
            if (k === 'class') el.className = v; else if (k === 'text') el.textContent = v; else if (k === 'html') el.innerHTML = v;
            else if (k === 'style') el.style.cssText = v; else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
            else if (v === true) el.setAttribute(k, ''); else el.setAttribute(k, v);
        }
        const add = (c) => { if (Array.isArray(c)) c.forEach(add); else if (c != null && c !== false) el.append(c.nodeType ? c : document.createTextNode(String(c))); };
        Array.prototype.slice.call(arguments, 2).forEach(add);
        return el;
    };
    const h = UI.h;
    // an inline Vadivam icon; unknown names fall back to a dot
    UI.ico = function (name, cls) {
        const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', 'ic' + (cls ? ' ' + cls : '')); s.setAttribute('aria-hidden', 'true');
        s.innerHTML = iconSrc(name);
        return s;
    };
    const ico = UI.ico;
    UI.chev = (open) => { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', 'ic chev' + (open ? ' open' : '')); s.innerHTML = '<path d="M9 6l6 6-6 6"/>'; return s; };
    UI.pageIcon = (p, size) => {
        const name = p.icon && has(p.icon) ? p.icon : p.type === 'database' ? 'table' : p.type === 'chat' ? 'message-square' : p.type === 'board' ? 'pen' : 'file';
        const e = h('span', { class: 'pico' + (size ? ' ' + size : '') }, p.icon && !has(p.icon) ? p.icon : ico(name));
        return e;
    };
    UI.esc = (s) => String(s == null ? '' : s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    UI.ago = (t) => { const s = Math.max(1, Math.round((Date.now() - t) / 1000)); if (s < 60) return 'just now'; if (s < 3600) return Math.round(s / 60) + ' min ago'; if (s < 86400) return Math.round(s / 3600) + ' h ago'; if (s < 604800) return Math.round(s / 86400) + ' d ago'; return new Date(t).toLocaleDateString(); };
    UI.fmtDate = (iso) => { if (!iso) return ''; const d = new Date(iso + 'T12:00:00'); const t = FB.today(); if (iso === t) return 'Today'; if (iso === FB.parseDate('tomorrow')) return 'Tomorrow'; if (iso === FB.parseDate('yesterday')) return 'Yesterday'; return d.toLocaleDateString(undefined, { month: 'short', day: 'numeric', year: d.getFullYear() === new Date().getFullYear() ? undefined : 'numeric' }); };

    // ---------- toasts ----------
    UI.toast = function (text, opts) {
        opts = opts || {}; let box = document.getElementById('toasts'); if (!box) { box = h('div', { id: 'toasts', role: 'status', 'aria-live': 'polite' }); document.body.append(box); }
        const t = h('div', { class: 'toast' + (opts.bad ? ' bad' : '') }, h('span', { text }), opts.action ? h('button', { class: 'tlink', text: opts.action[0], onclick: () => { opts.action[1](); t.remove(); } }) : null);
        box.append(t); requestAnimationFrame(() => t.classList.add('in'));
        setTimeout(() => { t.classList.remove('in'); setTimeout(() => t.remove(), 300); }, opts.ms || 3200);
    };
    FB.notify = (text) => { UI.toast(text); try { if (root.Notification && Notification.permission === 'granted' && document.hidden) new Notification('Flowbin', { body: text }); } catch (e) { /* fine */ } };

    // ---------- popover menus ----------
    let openMenu = null;
    UI.closeMenu = () => { if (openMenu) { openMenu.remove(); openMenu = null; } };
    // items: [{ label, icon, onclick, danger, sep, checked, disabled, sub }]
    UI.menu = function (anchor, items, o) {
        UI.closeMenu(); o = o || {};
        const m = h('div', { class: 'menu', role: 'menu' }, items.map((it) => {
            if (it.sep) return h('div', { class: 'msep' });
            if (it.header) return h('div', { class: 'mhead', text: it.header });
            return h('button', { class: 'mitem' + (it.danger ? ' danger' : '') + (it.checked ? ' on' : ''), role: 'menuitem', disabled: it.disabled, onclick: (e) => { e.stopPropagation(); UI.closeMenu(); it.onclick && it.onclick(e); } }, it.icon ? ico(it.icon) : h('i', { class: 'msp' }), h('span', { text: it.label }), it.checked ? ico('check', 'mck') : null, it.sub ? h('small', { text: it.sub }) : null);
        }));
        document.body.append(m); openMenu = m; UI.place(m, anchor, o);
        setTimeout(() => document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target)) { UI.closeMenu(); document.removeEventListener('pointerdown', off, true); } else document.addEventListener('pointerdown', off, { capture: true, once: true }); }, true), 0);
        return m;
    };
    UI.place = function (el, anchor, o) {
        o = o || {}; el.style.position = 'fixed'; el.style.visibility = 'hidden';
        requestAnimationFrame(() => {
            const r = anchor.getBoundingClientRect ? anchor.getBoundingClientRect() : { left: anchor.x, right: anchor.x, top: anchor.y, bottom: anchor.y, width: 0, height: 0 };
            const w = el.offsetWidth, hh = el.offsetHeight;
            let x = o.right ? r.right - w : r.left, y = r.bottom + 6;
            if (y + hh > innerHeight - 8) y = Math.max(8, r.top - hh - 6);
            x = Math.max(8, Math.min(innerWidth - w - 8, x)); el.style.left = x + 'px'; el.style.top = y + 'px'; el.style.visibility = '';
        });
    };

    // ---------- modals ----------
    UI.modal = function (title, body, o) {
        o = o || {};
        const close = () => { back.classList.remove('in'); setTimeout(() => back.remove(), 180); o.onclose && o.onclose(); document.removeEventListener('keydown', esc, true); };
        const esc = (e) => { if (e.key === 'Escape') { e.stopPropagation(); close(); } };
        const box = h('div', { class: 'modal' + (o.wide ? ' wide' : ''), role: 'dialog', 'aria-modal': 'true', 'aria-label': title }, h('div', { class: 'mhd' }, h('b', { text: title }), h('button', { class: 'ibtn', title: 'Close', 'aria-label': 'Close', onclick: close }, ico('x'))), h('div', { class: 'mbd' }, body), o.footer ? h('div', { class: 'mft' }, o.footer(close)) : null);
        const back = h('div', { class: 'backdrop', onpointerdown: (e) => { if (e.target === back) close(); } }, box);
        document.body.append(back); requestAnimationFrame(() => back.classList.add('in')); document.addEventListener('keydown', esc, true);
        const f = box.querySelector('input, textarea, select'); if (f && !o.nofocus) setTimeout(() => f.focus(), 40);
        return { close, box };
    };
    UI.confirm = (title, text, yes, danger) => new Promise((res) => {
        let done = false; const fin = (v, close) => { if (!done) { done = true; res(v); } close && close(); };
        UI.modal(title, h('p', { class: 'mtext', text }), { nofocus: true, onclose: () => fin(false), footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: () => fin(false, close) }), h('button', { class: 'btn ' + (danger ? 'danger' : 'pri'), text: yes || 'OK', onclick: () => fin(true, close) })] });
    });
    UI.ask = (title, label, value, ok) => new Promise((res) => {
        let done = false; const inp = h('input', { class: 'inp', value: value || '', placeholder: label, 'aria-label': label });
        const fin = (v, close) => { if (!done) { done = true; res(v); } close && close(); };
        const m = UI.modal(title, inp, { onclose: () => fin(null), footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: () => fin(null, close) }), h('button', { class: 'btn pri', text: ok || 'OK', onclick: () => fin(inp.value, close) })] });
        inp.addEventListener('keydown', (e) => { if (e.key === 'Enter') fin(inp.value, m.close); });
    });

    // ---------- Keydown ----------
    // draws Keydown text into an element; [[Page title]] becomes a link; unknown ::flowbin-db lines must be split out by the caller
    UI.wikify = (text) => String(text || '').replace(/\[\[([^\]\n]+)\]\]/g, (all, t) => { const p = FB.findPage(t.trim()); const exact = p && p.title.toLowerCase() === t.trim().toLowerCase(); return exact ? '[' + t.trim() + '](#/p/' + p.id + ')' : all; });
    UI.kd = function (el, text) {
        const src = UI.wikify(text);
        try {
            if (root.Keydown && Keydown.render) { el.innerHTML = Keydown.render(src); if (root.KeydownNext && KeydownNext.apply) { try { KeydownNext.apply(el, { editing: false }); } catch (e) { /* plain */ } } }
            else throw new Error('no engine');
        } catch (e) { el.textContent = src; el.style.whiteSpace = 'pre-wrap'; }
        for (const a of el.querySelectorAll('a[href^="#/"]')) a.removeAttribute('target');
        return el;
    };
    // Dark Keydown: on a dark theme the style sheet inside Keydown.js is swapped for keydown-dark.css (made once by scripts/build_flowbin_dark.mjs)
    UI.kdTheme = (dark) => {
        try {
            if (root.Keydown && Keydown.injectStyles) Keydown.injectStyles();
            const orig = document.getElementById('keydown-js-styles'); if (!orig) return;
            let link = document.getElementById('fb-kd-dark');
            if (dark) {
                if (!link) { link = document.createElement('link'); link.id = 'fb-kd-dark'; link.rel = 'stylesheet'; link.href = 'keydown-dark.css?v=20270101k'; link.onload = () => { if (!link.disabled) orig.disabled = true; }; orig.after(link); }
                else { link.disabled = false; orig.disabled = true; }
            } else { if (link) link.disabled = true; orig.disabled = false; }
        } catch (e) { /* the light sheet stays */ }
    };
    // the small set of icons a page can wear
    UI.PAGE_ICONS = ['file', 'notebook', 'book-open', 'star', 'rocket', 'target', 'calendar-days', 'list-checks', 'users', 'lightbulb', 'flag', 'heart', 'home', 'folder', 'database', 'table', 'chart-bar', 'bot', 'sparkles', 'zap', 'workflow', 'code', 'image', 'music', 'globe', 'briefcase', 'graduation-cap', 'shopping-cart', 'coffee', 'sun', 'moon', 'lock'].filter((n) => has(n));
    UI.download = (name, text, mime) => { const b = new Blob([text], { type: mime || 'text/plain' }); const a = h('a', { href: URL.createObjectURL(b), download: name.replace(/^.*\//, '') }); document.body.append(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 500); };
    // "Save to this computer": the browser's file picker when it has one, a download otherwise
    UI.saveToDisk = async (name, text, mime) => {
        try {
            if (root.showSaveFilePicker) { const ext = FB.extOf(name); const hd = await showSaveFilePicker({ suggestedName: name.replace(/^.*\//, ''), types: ext ? [{ description: ext.toUpperCase() + ' file', accept: { [mime || 'text/plain']: ['.' + ext] } }] : undefined }); const w = await hd.createWritable(); await w.write(text); await w.close(); UI.toast('Saved ' + hd.name + '!'); return; }
        } catch (e) { if (e.name === 'AbortError') return; }
        UI.download(name, text, mime); UI.toast('Downloaded ' + name.replace(/^.*\//, '') + '!');
    };
})(typeof window !== 'undefined' ? window : globalThis);
