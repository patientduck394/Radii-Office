/* =====================================================================
   Nova: a layout for every Radii Office app (made in Writeout first)! A slim tool dock on the left, floating tool panels, a format capsule that hovers
   over the page, a jump-to-anything palette and a status pill. It is its own interface (nothing here reuses the Office
   ribbon, menus or tiles) and it shares only the commands, so every tool works the same in every layout.

   Look: "flat soft" buttons. A button's border is its main color and its fill is a lighter tint of that color.
   Icons: Vadivam first, then Gravity UI Icons, then Lucide (see nova-icons.js and ATTRIBUTIONS.md).
   ===================================================================== */
(function () {
    'use strict';
    const OS = window.OfficeShell;
    if (!OS) return;
    const ICONS = window.NovaIcons || {};
    const esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); };
    function el(tag, cls, html) { const e = document.createElement(tag); if (cls) e.className = cls; if (html != null) e.innerHTML = html; return e; }

    /* ---------- icons ---------- */
    function ic(name, cls) {
        const d = ICONS[name];
        if (!d) return OS.ico(name, 'nv-ic' + (cls ? ' ' + cls : ''));   // a name Nova has no icon for: the shell's own icon
        if (d[0] === 'g') return '<svg class="nv-ic nv-g' + (cls ? ' ' + cls : '') + '" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">' + d[1] + '</svg>';
        return '<svg class="nv-ic' + (cls ? ' ' + cls : '') + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + d[1] + '</svg>';
    }

    /* ---------- the sections of the dock: one color each ---------- */
    // Writeout and Bitbook name their sections by what you do; every other app uses its own tab names
    const SECT_ICON = { home: 'pen', insert: 'plus', layout: 'layout', references: 'book', review: 'review', view: 'eye', help: 'help', share: 'share', skills: 'sparkle', keydown: 'sparkle', design: 'palette', transitions: 'wand', animations: 'wand', show: 'play', graph: 'lines', latex: 'sigma', calc: 'grid', boards: 'grid', data: 'table', code: 'code', tools: 'gear' };
    const SECT_NAME = { home: 'Write', layout: 'Page', references: 'Cite' };
    const meta = function (tab) {
        const doc = cfg && (cfg.key === 'writeout' || cfg.key === 'bitbook');
        const nm = doc && SECT_NAME[tab.id] ? SECT_NAME[tab.id] : (tab.id === 'home' && !doc ? 'Home' : tab.label);
        return { name: nm, icon: (!doc && tab.id === 'home') ? 'home' : (SECT_ICON[tab.id] || 'sparkle'), c: 'var(--nv-primary)' };
    };

    /* ---------- interface sounds (on by default, like Phosphor): small synthesized blips, no sound files. Settings > "Interface sounds" turns them off ---------- */
    const SFX_KEY = 'radii_sounds';
    const SFX = {
        tick: [[1400, 0, .025, 'triangle', .1, 900]],
        open: [[420, 0, .09, 'sine', .14, 760]],
        close: [[700, 0, .08, 'sine', .12, 380]],
        on: [[600, 0, .06, 'sine', .15], [900, .06, .09, 'sine', .15]],
        off: [[900, 0, .06, 'sine', .15], [600, .06, .09, 'sine', .15]],
        ok: [[660, 0, .09, 'sine', .16], [990, .08, .14, 'sine', .16]]
    };
    let sfxCtx = null, sfxLast = 0;
    function sfxOn() { try { return localStorage.getItem(SFX_KEY) !== '0'; } catch (e) { return true; } }
    function sfxPlay(name) {
        const d = SFX[name];
        if (!d || !sfxOn()) return;
        try {
            sfxCtx = sfxCtx || new (window.AudioContext || window.webkitAudioContext)();
            if (sfxCtx.state === 'suspended') sfxCtx.resume();
            const t0 = sfxCtx.currentTime + 0.01;
            d.forEach(function (n) {
                const o = sfxCtx.createOscillator(), g = sfxCtx.createGain();
                o.type = n[3];
                o.frequency.setValueAtTime(n[0], t0 + n[1]);
                if (n[5]) o.frequency.exponentialRampToValueAtTime(n[5], t0 + n[1] + n[2]);
                g.gain.setValueAtTime(0.0001, t0 + n[1]);
                g.gain.exponentialRampToValueAtTime(n[4] * 0.5, t0 + n[1] + 0.008);
                g.gain.exponentialRampToValueAtTime(0.0001, t0 + n[1] + n[2] + 0.05);
                o.connect(g); g.connect(sfxCtx.destination);
                o.start(t0 + n[1]); o.stop(t0 + n[1] + n[2] + 0.08);
            });
        } catch (e) { /* no sound */ }
    }
    // the apps' older single click beep (playAeroClickSound) is replaced by these sounds, so the one Settings switch controls all of it
    function silenceOldBeep() { try { window.playAeroClickSound = function () {}; } catch (e) {} }
    silenceOldBeep(); setTimeout(silenceOldBeep, 0); setTimeout(silenceOldBeep, 1500);
    window.RadiiSfx = { play: sfxPlay, enabled: sfxOn, set: function (v) { try { localStorage.setItem(SFX_KEY, v ? '1' : '0'); } catch (e) {} if (v) sfxPlay('on'); } };
    // every tab, dock button, menu and tool gives a soft tick; openers and closers swoosh; switches chirp
    document.addEventListener('click', function (e) {
        if (!sfxOn()) return;
        const t = e.target.closest && e.target.closest('button, [role=button], .os-tab, select');
        if (!t || t.disabled || t.closest('#radii-calm-menu')) return;
        const now = Date.now();
        if (now - sfxLast < 60) return;
        sfxLast = now;
        if (t.matches('.tw-tab, .nv-d, .os-tab')) sfxPlay(t.classList.contains('on') ? 'close' : 'open');
        else if (t.matches('.tw-morebtn, .nv-arrow, .tw-find, .tw-more')) sfxPlay('open');
        else sfxPlay('tick');
    }, true);
    document.addEventListener('change', function (e) { if (sfxOn() && e.target.matches && e.target.matches('input[type=checkbox]')) sfxPlay(e.target.checked ? 'on' : 'off'); }, true);
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && sfxOn() && (document.querySelector('#tw-tray:not([hidden]), .nv-pop, .tw-pop'))) sfxPlay('close'); }, true);

    let on = false, cfg = null;
    let controls = [];          // every live control (capsule and the open panel), for syncing
    let panelControls = [];
    let panelTab = null, pinned = false, popEl = null, popAnchor = null, palEl = null, syncQueued = false, timer = 0;
    const nodes = {};           // the pieces of Nova on the page
    const keyOf = function (k) { return ((cfg && cfg.key) || 'writeout') + '_nova_' + k; };

    const itemLabel = function (it) { return typeof it.label === 'function' ? it.label() : (it.label || ''); };
    const flat = function (items, out) {
        out = out || [];
        (items || []).forEach(function (it) {
            if (!it) return;
            if (it.stack) flat(it.stack, out);
            else if (it.rows) it.rows.forEach(function (r) { flat(r, out); });
            else out.push(it);
        });
        return out;
    };
    function allItems() { const out = []; cfg.tabs.forEach(function (t) { t.groups.forEach(function (g) { flat(g.items, out); }); }); return out; }
    function run(it, e) { OS.run(it, e); queueSync(); }

    /* ---------- popovers (menus, color grids) ---------- */
    function closePop() {
        if (!popEl) return;
        const p = popEl; popEl = null;
        if (popAnchor) popAnchor.classList.remove('nv-open');
        popAnchor = null;
        p.classList.add('nv-out');
        setTimeout(function () { p.remove(); }, 110);
    }
    function openPop(anchor, items, opts) {
        opts = opts || {};
        if (popEl && popAnchor === anchor) { closePop(); return; }
        closePop();
        if (!items) return;
        const m = el('div', 'nv nv-pop' + (opts.cls ? ' ' + opts.cls : ''));
        m.setAttribute('role', 'menu');
        m.style.setProperty('--nv-c', (anchor && anchor.closest('[data-nvc]') ? anchor.closest('[data-nvc]').dataset.nvc : '') || opts.color || 'var(--nv-primary)');
        items.forEach(function (mi) {
            if (!mi) return;
            if (mi.sep) { m.appendChild(el('hr', 'nv-pop-sep')); return; }
            if (mi.header) { m.appendChild(el('div', 'nv-pop-h', esc(mi.header))); return; }
            if (mi.node) { m.appendChild(mi.node); return; }
            if (mi.swatches) {
                const g = el('div', 'nv-sw' + (mi.cls ? ' ' + mi.cls : ''));
                if (mi.cols) g.style.gridTemplateColumns = 'repeat(' + mi.cols + ', 1fr)';
                mi.swatches.forEach(function (sw) {
                    const b = el('button', 'nv-swb' + (sw.cls ? ' ' + sw.cls : ''), sw.html || '');
                    b.type = 'button'; b.title = sw.title || '';
                    if (sw.color) b.style.background = sw.color;
                    b.addEventListener('click', function (e) { closePop(); run(sw, e); });
                    g.appendChild(b);
                });
                m.appendChild(g);
                return;
            }
            const b = el('button', 'nv-pi' + (mi.checked ? ' on' : '') + (mi.cls ? ' ' + mi.cls : ''));
            b.type = 'button'; b.setAttribute('role', 'menuitem');
            b.innerHTML = '<span class="nv-pi-i">' + (mi.checked ? ic('check') : mi.icon ? ic(mi.icon) : mi.dot ? '<i class="nv-dot" style="background:' + esc(mi.dot) + '"></i>' : '') + '</span>' +
                '<span class="nv-pi-l"' + (mi.style ? ' style="' + esc(mi.style) + '"' : '') + '>' + esc(mi.label) + (mi.hint ? '<small>' + esc(mi.hint) + '</small>' : '') + '</span>' + (mi.kbd ? '<kbd>' + esc(mi.kbd) + '</kbd>' : '');
            if (mi.disabled) b.disabled = true;
            b.addEventListener('click', function (e) { closePop(); run(mi, e); });
            m.appendChild(b);
        });
        document.body.appendChild(m);
        // place it beside or under the thing that opened it, inside the window
        const r = anchor ? anchor.getBoundingClientRect() : { left: 100, bottom: 100, top: 100, right: 100 };
        const mw = m.offsetWidth, mh = m.offsetHeight;
        let x, y;
        if (opts.side === 'right') { x = r.right + 8; y = r.top; } else { x = r.left; y = r.bottom + 6; }
        if (x + mw > window.innerWidth - 8) x = Math.max(8, window.innerWidth - mw - 8);
        if (y + mh > window.innerHeight - 8) y = Math.max(8, (opts.side === 'right' ? window.innerHeight - mh - 8 : r.top - mh - 6));
        m.style.left = x + 'px'; m.style.top = y + 'px';
        popEl = m; popAnchor = anchor || null;
        if (anchor) anchor.classList.add('nv-open');
        return m;
    }

    /* ---------- controls: the same commands the ribbon has, drawn the Nova way ---------- */
    // B / I / U / ab are drawn as icons in Nova
    const GLYPH_ICON = { B: 'bold', I: 'italic', U: 'underline', ab: 'strike' };
    ICONS.underlineWavy = ['v', '<path d="M5 2v8.616C5 14.448 8.004 18 12 18s7-3.553 7-7.385V2M3 21.5c1.5-1.8 3-1.8 4.5 0s3 1.8 4.5 0 3-1.8 4.5 0 3 1.8 4.5 0"/>'];

    function buildButton(it, into) {
        const size = it.big ? 'big' : it.sm ? 'sm' : 'ic';
        const b = el('button', 'nv-t nv-' + size + (it.cls ? ' ' + it.cls : ''));
        b.type = 'button';
        b.title = (it.title || itemLabel(it)) + (it.kbd ? ' (' + it.kbd + ')' : '');
        const gi = it.glyph ? (it.glyphCls === 'uw' ? 'underlineWavy' : GLYPH_ICON[it.glyph]) : null;
        const glyph = gi ? ic(gi) : it.glyph ? '<b class="nv-glyph ' + (it.glyphCls || '') + '">' + it.glyph + '</b>' : ic(it.icon);
        const lab = (it.big || it.sm) ? '<span class="nv-lab">' + esc(itemLabel(it)).replace(/\n/g, '<br>') + '</span>' : '';
        const car = it.menu && !it.run && (it.big || it.sm) ? '<i class="nv-car">' + ic('chevDown') + '</i>' : '';
        b.innerHTML = glyph + lab + car + (it.bar ? '<i class="nv-cbar"></i>' : '');
        const menuOf = function (a) { return typeof it.menu === 'function' ? it.menu(a) : it.menu; };
        if (it.menu && !it.run) {
            b.addEventListener('click', function (e) { openPop(b, menuOf(b)); e.stopPropagation(); });
        } else {
            b.addEventListener('click', function (e) { run(it, e); if (into && into.autoClose && !it.keepOpen && !e.shiftKey) closePanel(); });
        }
        if (it.menu && it.run) {
            const wrap = el('span', 'nv-split nv-sp-' + size);
            const arrow = el('button', 'nv-t nv-arrow', ic('chevDown'));
            arrow.type = 'button';
            arrow.title = (it.title || itemLabel(it)) + ' options';
            arrow.addEventListener('click', function (e) { openPop(arrow, menuOf(arrow)); e.stopPropagation(); });
            wrap.appendChild(b); wrap.appendChild(arrow);
            (into.list || controls).push({ it: it, el: b, wrap: wrap });
            return wrap;
        }
        (into.list || controls).push({ it: it, el: b });
        return b;
    }
    function buildSelect(it, into) {
        const wrap = el('label', 'nv-field nv-select' + (it.cls ? ' ' + it.cls : ''));
        wrap.title = it.title || itemLabel(it);
        const s = el('select', 'nv-sel');
        if (it.width) s.style.width = Math.max(64, it.width) + 'px';
        (typeof it.options === 'function' ? it.options() : it.options).forEach(function (o) {
            const v = Array.isArray(o) ? o[0] : o, t = Array.isArray(o) ? o[1] : o;
            const op = el('option'); op.value = v; op.textContent = t;
            if (it.fontPreview) op.style.fontFamily = v;
            s.appendChild(op);
        });
        s.addEventListener('change', function () {
            if (cfg.keepSelection && it.sel !== false) OS.restoreSelection();
            try { it.set(s.value); } catch (e) { console.error(e); }
            queueSync();
        });
        wrap.appendChild(s);
        (into.list || controls).push({ it: it, el: s, kind: 'select' });
        return wrap;
    }
    function buildNumber(it, into) {
        const wrap = el('label', 'nv-field nv-number');
        wrap.title = it.title || itemLabel(it);
        const minus = el('button', 'nv-step', ic('minus')), plus = el('button', 'nv-step', ic('plus'));
        minus.type = plus.type = 'button';
        const inp = el('input', 'nv-num');
        inp.type = 'text'; inp.inputMode = 'decimal'; inp.autocomplete = 'off'; inp.spellcheck = false;
        const st = it.step || 1;
        const clamp = function (v) { if (it.min != null) v = Math.max(it.min, v); if (it.max != null) v = Math.min(it.max, v); return Math.round(v * 100) / 100; };
        const commit = function (v) {
            if (!isFinite(v)) { queueSync(); return; }
            v = clamp(v); inp.value = String(v);
            if (cfg.keepSelection && it.sel !== false) OS.restoreSelection();
            try { it.set(v); } catch (e) { console.error(e); }
            queueSync();
        };
        const bump = function (d) { const cur = parseFloat(inp.value); commit((isFinite(cur) ? cur : (it.get ? Number(it.get()) || 0 : 0)) + d * st); };
        minus.addEventListener('click', function () { bump(-1); }); plus.addEventListener('click', function () { bump(1); });
        inp.addEventListener('change', function () { commit(parseFloat(inp.value.replace(',', '.'))); });
        inp.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); commit(parseFloat(inp.value.replace(',', '.'))); inp.blur(); OS.restoreSelection(); }
            else if (e.key === 'ArrowUp' || e.key === 'ArrowDown') { e.preventDefault(); bump(e.key === 'ArrowUp' ? 1 : -1); }
        });
        if (it.width) inp.style.width = Math.max(34, Math.min(70, it.width)) + 'px';
        if (it.label) wrap.appendChild(el('span', 'nv-flab', esc(itemLabel(it))));
        wrap.appendChild(minus); wrap.appendChild(inp); wrap.appendChild(plus);
        (into.list || controls).push({ it: it, el: inp, kind: 'number', wrap: wrap });
        return wrap;
    }
    function buildCheck(it, into) {
        const lab = el('label', 'nv-check');
        lab.title = it.title || itemLabel(it);
        const cb = el('input'); cb.type = 'checkbox';
        cb.addEventListener('change', function () { try { it.set(cb.checked); } catch (e) { console.error(e); } queueSync(); });
        lab.appendChild(cb); lab.appendChild(el('i', 'nv-switch')); lab.appendChild(el('span', null, esc(itemLabel(it))));
        (into.list || controls).push({ it: it, el: cb, kind: 'check' });
        return lab;
    }
    function buildGallery(it, into) {
        const g = el('div', 'nv-gallery' + (it.cls ? ' ' + it.cls : ''));
        const list = el('div', 'nv-gal-list');
        g.appendChild(list);
        const render = function () {
            list.innerHTML = '';
            (typeof it.items === 'function' ? it.items() : it.items).forEach(function (gi) {
                const b = el('button', 'nv-gi' + (gi.cls ? ' ' + gi.cls : ''), (gi.preview || '') + '<span>' + esc(gi.label) + '</span>');
                b.type = 'button'; b.title = gi.title || gi.label; b._gi = gi;
                b.addEventListener('click', function (e) { run(gi, e); if (into && into.autoClose && !e.shiftKey) closePanel(); });
                list.appendChild(b);
            });
        };
        render();
        if (it.menu) {
            const more = el('button', 'nv-t nv-ic', ic('more')); more.type = 'button'; more.title = 'More';
            more.addEventListener('click', function (e) { openPop(more, typeof it.menu === 'function' ? it.menu(more) : it.menu); e.stopPropagation(); });
            g.appendChild(more);
        }
        (into.list || controls).push({ it: it, el: g, kind: 'gallery', render: render, list: list });
        return g;
    }
    function buildItem(it, into) {
        if (!it || it.sep) return null;
        if (it.stack) { const f = document.createDocumentFragment(); it.stack.forEach(function (x) { const n = buildItem(x, into); if (n) f.appendChild(n); }); return f; }
        if (it.rows) { const f = document.createDocumentFragment(); it.rows.forEach(function (r) { r.forEach(function (x) { const n = buildItem(x, into); if (n) f.appendChild(n); }); }); return f; }
        if (it.select) return buildSelect(it, into);
        if (it.number) return buildNumber(it, into);
        if (it.check) return buildCheck(it, into);
        if (it.gallery) return buildGallery(it, into);
        if (it.custom) {
            const c = el('div', 'nv-custom');
            try { it.custom(c); } catch (e) { console.error(e); }
            if (it.sync) (into.list || controls).push({ it: it, el: c, kind: 'custom' });
            return c;
        }
        return buildButton(it, into);
    }

    /* ---------- keeping every control up to date ---------- */
    function queueSync() { if (syncQueued || (!on && !twOn)) return; syncQueued = true; requestAnimationFrame(function () { syncQueued = false; sync(); }); }
    function syncControls(list) {
        list.forEach(function (c) {
            const it = c.it;
            try {
                if (it.disabled) { const d = !!it.disabled(); if (c.el.disabled !== d) c.el.disabled = d; }
                if (c.kind === 'select') {
                    if (document.activeElement !== c.el && it.get) {
                        const v = it.get();
                        if (v != null && c.el.value !== String(v)) {
                            if (![].some.call(c.el.options, function (o) { return o.value === String(v); })) { const op = el('option'); op.value = v; op.textContent = v; c.el.appendChild(op); }
                            c.el.value = v;
                        }
                    }
                } else if (c.kind === 'number') {
                    if (document.activeElement !== c.el && it.get) { const v = it.get(); const t = v == null ? '' : String(Math.round(Number(v) * 100) / 100); if (c.el.value !== t) c.el.value = t; }
                } else if (c.kind === 'check') {
                    if (it.get) c.el.checked = !!it.get();
                } else if (c.kind === 'gallery') {
                    if (it.refresh && it.refresh()) c.render();
                    [].forEach.call(c.list.children, function (b) { b.classList.toggle('on', !!(b._gi && b._gi.active && b._gi.active())); });
                } else if (c.kind === 'custom') {
                    it.sync(c.el);
                } else {
                    if (it.checked) c.el.classList.toggle('on', !!it.checked());
                    if (it.bar) { const col = it.bar(); const bar = c.el.querySelector('.nv-cbar'); if (bar) bar.style.background = col || 'transparent'; }
                    if (typeof it.label === 'function' && (it.big || it.sm)) { const sp = c.el.querySelector('.nv-lab'); const want = esc(itemLabel(it)).replace(/\n/g, '<br>'); if (sp && sp.innerHTML !== want) sp.innerHTML = want; }
                }
            } catch (e) {}
        });
    }
    function sync() {
        if (twOn && cfg) { syncControls(twControls); twFoot(); return; }
        if (!on || !cfg) return;
        syncControls(controls);
        syncControls(panelControls);
        // contextual tabs (like table tools) show up in the dock only while they apply
        cfg.tabs.forEach(function (t) {
            const b = nodes.dockBtns && nodes.dockBtns[t.id];
            if (b && t.contextual) { const vis = t.visible ? !!t.visible() : true; if (b.hidden === vis) { b.hidden = !vis; if (!vis && panelTab === t.id) closePanel(); } }
        });
        // title, saved chip, status pill, views and zoom
        const dn = nodes.docname;
        if (dn && document.activeElement !== dn) { const t = OS.title() || 'Untitled'; if (dn.value !== t) dn.value = t; dn.size = Math.max(6, Math.min(34, t.length + 1)); }
        let parts = [];
        try { parts = cfg.status ? (cfg.status() || []) : []; } catch (e) {}
        const html = parts.map(function (p, i) { return '<span class="nv-st' + (i === 0 ? ' first' : '') + '">' + p + '</span>'; }).join('');
        if (nodes.statusL._h !== html) { nodes.statusL._h = html; nodes.statusL.innerHTML = html; }
        (cfg.views || []).forEach(function (v, i) { const b = nodes.views && nodes.views[i]; if (b && v.active) b.classList.toggle('on', !!v.active()); });
        if (cfg.zoom && nodes.zoomLab) nodes.zoomLab.textContent = Math.round(cfg.zoom.get() * 100) + '%';
        const pb = nodes.paneBtn; if (pb && pb._it && pb._it.checked) pb.classList.toggle('on', !!pb._it.checked());
        const nb = nodes.navBtn, nv0 = (cfg.views || []).find(function (v) { return v.icon === 'navPane'; }); if (nb && nv0 && nv0.active) nb.classList.toggle('on', !!nv0.active());
    }

    /* ---------- the tool panel (opens from the dock) ---------- */
    function closePanel(force) {
        if (!nodes.panel) return;
        if (pinned && !force) return;
        closePop();
        panelControls = [];
        nodes.panel.hidden = true;
        document.body.classList.remove('nv-panel-open');
        if (panelTab && nodes.dockBtns[panelTab]) nodes.dockBtns[panelTab].classList.remove('on');
        panelTab = null;
    }
    function openPanel(tabId) {
        const tab = cfg.tabs.find(function (t) { return t.id === tabId; });
        if (!tab) return;
        if (panelTab === tabId) { closePanel(true); return; }
        closePop();
        if (panelTab && nodes.dockBtns[panelTab]) nodes.dockBtns[panelTab].classList.remove('on');
        panelTab = tabId;
        const sec = meta(tab);
        const p = nodes.panel;
        p.dataset.nvc = sec.c;
        p.style.setProperty('--nv-c', sec.c);
        p.hidden = false;
        document.body.classList.add('nv-panel-open');
        if (nodes.dockBtns[tabId]) nodes.dockBtns[tabId].classList.add('on');
        panelControls = [];
        const body = p.querySelector('.nv-panel-body');
        body.innerHTML = '';
        p.querySelector('.nv-panel-title').innerHTML = ic(sec.icon) + '<span>' + esc(sec.name) + '</span><small>' + esc(tab.label) + '</small>';
        const into = { list: panelControls, autoClose: true };
        tab.groups.forEach(function (g) {
            const card = el('section', 'nv-card');
            card.appendChild(el('h3', null, esc(g.label || '')));
            const grid = el('div', 'nv-grid');
            g.items.forEach(function (it) { const n = buildItem(it, into); if (n) grid.appendChild(n); });
            card.appendChild(grid);
            body.appendChild(card);
        });
        body.scrollTop = 0;
        p.classList.remove('nv-in'); void p.offsetWidth; p.classList.add('nv-in');
        queueSync();
    }
    function setPinned(v) {
        pinned = !!v;
        try { localStorage.setItem(keyOf('pin'), pinned ? '1' : '0'); } catch (e) {}
        document.body.classList.toggle('nv-pinned', pinned);
        if (nodes.pinBtn) nodes.pinBtn.classList.toggle('on', pinned);
    }

    /* ---------- the command palette ---------- */
    function commandIndex() {
        const out = [];
        cfg.tabs.forEach(function (t) {
            const sec = meta(t);
            flat(t.groups.reduce(function (a, g) { return a.concat(g.items); }, [])).forEach(function (it) {
                if (it.run && (it.label || it.title)) out.push({ label: it.title || itemLabel(it), icon: it.icon || 'sparkle', where: sec.name, it: it, c: sec.c });
                else if (it.menu && (it.label || it.title) && typeof it.menu === 'function') out.push({ label: it.title || itemLabel(it), icon: it.icon || 'sparkle', where: sec.name, open: it, c: sec.c });
                if (it.gallery && !it.noIndex) (typeof it.items === 'function' ? it.items() : it.items).forEach(function (gi) { if (gi.run) out.push({ label: gi.title || gi.label, icon: it.icon || 'sparkle', where: sec.name, it: gi, c: sec.c }); });
            });
        });
        layoutChoices().forEach(function (l) {
            if (l.id !== 'nova') out.push({ label: l.label, icon: 'layout', where: 'Layout', it: { run: function () { OS.setLayout(l.id); } }, c: 'var(--nv-primary)' });
        });
        return out;
    }
    function closePalette() { if (!palEl) return; palEl.remove(); palEl = null; OS.restoreSelection(); }
    function openPalette() {
        if (palEl) { palEl.querySelector('input').focus(); return; }
        closePop(); if (!pinned) closePanel(true);
        const index = commandIndex();
        const back = el('div', 'nv nv-pal-back');
        const box = el('div', 'nv-pal');
        box.innerHTML = '<div class="nv-pal-in">' + ic('search') + '<input type="text" placeholder="Jump to anything: a tool, a page, a setting..." spellcheck="false" autocomplete="off" aria-label="Search"><kbd>esc</kbd></div><div class="nv-pal-res" role="listbox"></div>';
        back.appendChild(box);
        document.body.appendChild(back);
        palEl = back;
        const inp = box.querySelector('input'), res = box.querySelector('.nv-pal-res');
        let hits = [], idx = 0;
        const draw = function () {
            res.innerHTML = '';
            if (!hits.length) { res.appendChild(el('div', 'nv-pal-empty', 'Nothing matches that. Try another word!')); return; }
            hits.forEach(function (h, i) {
                const b = el('button', 'nv-pal-item' + (i === idx ? ' kb' : ''), '<span class="nv-pal-ic" style="--nv-c:' + (h.c || 'var(--nv-primary)') + '">' + ic(h.icon || 'sparkle') + '</span><span class="nv-pal-l">' + esc(h.label) + '</span><em>' + esc(h.where || '') + '</em>');
                b.type = 'button'; b.dataset.i = i;
                res.appendChild(b);
            });
        };
        const search = function () {
            const q = inp.value.trim().toLowerCase();
            let list = index;
            if (q) {
                const terms = q.split(/\s+/);
                list = index.map(function (c) {
                    const l = c.label.toLowerCase();
                    if (!terms.every(function (t) { return l.indexOf(t) !== -1 || (c.where || '').toLowerCase().indexOf(t) !== -1; })) return null;
                    return { c: c, s: (l.indexOf(q) === 0 ? 0 : l.indexOf(q) !== -1 ? 1 : 2) };
                }).filter(Boolean).sort(function (a, b) { return a.s - b.s; }).map(function (x) { return x.c; });
                try { if (cfg.searchExtra) list = (cfg.searchExtra(q) || []).concat(list); } catch (e) {}
            }
            hits = list.slice(0, 40); idx = 0; draw();
        };
        const go = function (i) {
            const h = hits[i]; if (!h) return;
            closePalette();
            if (h.open) { const sec = cfg.tabs.find(function (t) { return meta(t).name === h.where; }); if (sec) openPanel(sec.id); return; }
            if (h.it) setTimeout(function () { run(h.it); }, 30);
        };
        inp.addEventListener('input', search);
        inp.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') { e.preventDefault(); closePalette(); }
            else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); if (!hits.length) return; idx = (idx + (e.key === 'ArrowDown' ? 1 : -1) + hits.length) % hits.length; draw(); const k = res.querySelector('.kb'); if (k) k.scrollIntoView({ block: 'nearest' }); }
            else if (e.key === 'Enter') { e.preventDefault(); go(idx); }
        });
        res.addEventListener('mousedown', function (e) { e.preventDefault(); });
        res.addEventListener('click', function (e) { const b = e.target.closest('[data-i]'); if (b) go(+b.dataset.i); });
        back.addEventListener('mousedown', function (e) { if (e.target === back) closePalette(); });
        search();
        inp.focus();
    }

    /* ---------- the format capsule: the tools you reach for while writing ---------- */
    function buildCapsule() {
        const items = flat(((cfg.tabs.find(function (t) { return t.id === 'home'; }) || { groups: [] }).groups).reduce(function (a, g) { return a.concat(g.items); }, []));
        const by = function (fn) { return items.find(fn); };
        const picks = [
            by(function (i) { return i.select && i.fontPreview; }),
            by(function (i) { return i.number && /Font Size/.test(i.title || ''); }),
            null,
            by(function (i) { return i.glyph === 'B' && /^Bold/.test(i.title || ''); }),
            by(function (i) { return i.glyph === 'I' && /^Italic/.test(i.title || ''); }),
            by(function (i) { return i.glyph === 'U' && /^Underline/.test(i.title || ''); }),
            by(function (i) { return /^Strikethrough/.test(i.title || ''); }),
            by(function (i) { return i.icon === 'fontColor'; }),
            by(function (i) { return /Highlight/.test(i.title || '') && !!i.run; }),
            null,
            by(function (i) { return i.icon === 'aLeft'; }), by(function (i) { return i.icon === 'aCenter'; }), by(function (i) { return i.icon === 'aRight'; }), by(function (i) { return i.icon === 'aJustify'; }),
            null,
            by(function (i) { return i.icon === 'bullets'; }), by(function (i) { return i.icon === 'numbers'; }), by(function (i) { return i.icon === 'outdent'; }), by(function (i) { return i.icon === 'indent'; })
        ];
        const cap = nodes.capsule;
        cap.innerHTML = '';
        const inner = el('div', 'nv-capsule-in');
        const into = { list: controls };
        picks.forEach(function (it) {
            if (it === null) { if (inner.lastChild && inner.lastChild.className !== 'nv-csep') inner.appendChild(el('i', 'nv-csep')); return; }
            if (!it) return;
            const copy = Object.assign({}, it, { big: false, sm: false });
            const n = buildItem(copy, into);
            if (n) inner.appendChild(n);
        });
        const more = el('button', 'nv-t nv-ic nv-more', ic('sparkle'));
        more.type = 'button'; more.title = 'All the writing tools';
        more.addEventListener('click', function () { openPanel('home'); });
        const found = picks.filter(Boolean).length;
        document.body.classList.toggle('nv-hascap', found > 0);
        if (!found) { cap.innerHTML = ''; return; }
        if (inner.lastChild && inner.lastChild.className !== 'nv-csep') inner.appendChild(el('i', 'nv-csep'));
        inner.appendChild(more);
        cap.appendChild(inner);
    }

    /* ---------- building and removing Nova ---------- */
    function dockButton(cls, iconName, label, title) {
        const b = el('button', 'nv-d ' + cls + (String(label).length > 8 && String(label).indexOf(' ') < 0 ? ' nv-long' : ''), ic(iconName) + '<span>' + esc(label) + '</span>');
        b.type = 'button'; b.title = title || label;
        return b;
    }
    function build() {
        nodes.dockBtns = {};
        // dock
        const dock = el('nav', 'nv nv-dock'); dock.id = 'nv-dock'; dock.setAttribute('aria-label', 'Tools');
        const logo = el('button', 'nv-logo', '<img src="' + esc(cfg.icon) + '" alt="">'); logo.type = 'button'; logo.title = 'Jump to anything (' + (/Mac/.test(navigator.platform) ? '⌘' : 'Ctrl+') + 'K)';
        logo.addEventListener('click', openPalette);
        dock.appendChild(logo);
        const main = el('div', 'nv-dock-main');
        cfg.tabs.forEach(function (t) {
            const sec = meta(t);
            const b = dockButton('', sec.icon, sec.name, sec.name + ': ' + t.label + ' tools');
            b.dataset.nvc = sec.c; b.style.setProperty('--nv-c', sec.c);
            if (t.contextual) b.hidden = !(t.visible ? t.visible() : true);
            b.addEventListener('click', function () { openPanel(t.id); });
            nodes.dockBtns[t.id] = b;
            main.appendChild(b);
        });
        dock.appendChild(main);
        const end = el('div', 'nv-dock-end');
        const file = dockButton('', 'doc', 'File', 'File: new, open, save, print and export'); file.style.setProperty('--nv-c', 'var(--nv-primary)'); file.addEventListener('click', function () { OS.openBackstage(); });
        const lay = dockButton('', 'layout', 'Layout', 'Switch layout'); lay.style.setProperty('--nv-c', 'var(--nv-primary)');
        lay.addEventListener('click', function (e) {
            const cur = OS.layout();
            openPop(lay, [
                { header: 'Layout' },
                ...layoutChoices().map(function (l) { return { label: l.name, icon: l.id === 'nova' ? 'sparkle' : l.id === 'classic' ? 'pen' : 'layout', checked: cur === l.id, run: function () { OS.setLayout(l.id); } }; })
            ], { side: 'right' });
            e.stopPropagation();
        });
        const theme = dockButton('', document.body.classList.contains('nv-dark') ? 'sun' : 'moon', 'Theme', 'Choose a theme'); theme.style.setProperty('--nv-c', 'var(--nv-primary)'); theme.classList.add('nv-theme-btn');
        theme.addEventListener('click', function (e) {
            openPop(theme, [{ header: 'Theme' }].concat(THEMES.map(function (t) {
                return { label: t[1], icon: t[2], checked: themeNow() === t[0], run: function () { setTheme(t[0]); theme.querySelector('svg').outerHTML = ic(document.body.classList.contains('nv-dark') ? 'sun' : 'moon'); } };
            })), { side: 'right' });
            e.stopPropagation();
        });
        const set = dockButton('', 'gear', 'More', 'Settings'); set.style.setProperty('--nv-c', '#64748b'); set.addEventListener('click', function () { OS.openBackstage('settings'); });
        [file, lay, theme, set].forEach(function (b) { end.appendChild(b); });
        dock.appendChild(end);
        nodes.dock = dock;
        // top bar
        const bar = el('header', 'nv nv-bar'); bar.id = 'nv-bar';
        const dn = el('input', 'nv-docname'); dn.spellcheck = false; dn.setAttribute('aria-label', 'Name'); nodes.docname = dn;
        dn.addEventListener('change', function () { if (cfg.rename) { try { cfg.rename(dn.value.trim() || 'Untitled'); } catch (e) { console.error(e); } } queueSync(); });
        dn.addEventListener('keydown', function (e) { if (e.key === 'Enter' || e.key === 'Escape') { if (e.key === 'Escape') dn.value = OS.title(); dn.blur(); OS.restoreSelection(); } });
        if (!cfg.rename) dn.readOnly = true;
        const saved = el('span', 'nv-saved', ic('cloud') + '<span>Saved</span>'); nodes.saved = saved;
        const left = el('div', 'nv-bar-l'); left.appendChild(dn); left.appendChild(saved);
        const search = el('button', 'nv-search', ic('search') + '<span>Jump to anything</span><kbd>' + (/Mac/.test(navigator.platform) ? '⌘K' : 'Ctrl K') + '</kbd>'); search.type = 'button';
        search.addEventListener('click', openPalette);
        const right = el('div', 'nv-bar-r');
        const mkBar = function (iconName, title, fn, label) { const b = el('button', 'nv-t nv-barbtn' + (label ? ' nv-withlab' : ''), ic(iconName) + (label ? '<span>' + esc(label) + '</span>' : '')); b.type = 'button'; b.title = title; b.addEventListener('click', fn); return b; };
        (cfg.qat || []).forEach(function (q) { const b = mkBar(q.icon, q.title || q.label, function (e) { run(q, e); }); b.dataset.nvc = 'var(--nv-primary)'; controls.push({ it: q, el: b }); right.appendChild(b); });
        const share = mkBar('share', 'Share and chat live', function () { if (window.RadiiCollab && window.RadiiCollab.open) window.RadiiCollab.open('people'); else OS.toast('Sharing is not ready yet!'); }, 'Share'); share.classList.add('nv-primary');
        right.appendChild(share);
        const paneItem = allItems().find(function (i) { return /Format Pane/i.test(i.title || itemLabel(i) || '') && !!i.run; });
        if (paneItem) { const pb = mkBar('brush', 'Format pane', function (e) { run(paneItem, e); }); pb._it = paneItem; nodes.paneBtn = pb; right.appendChild(pb); }
        const navView = (cfg.views || []).find(function (v) { return v.icon === 'navPane'; });
        if (navView) { const nb = mkBar('panelRight', navView.title || 'Navigation', function (e) { run(navView, e); }); nodes.navBtn = nb; right.appendChild(nb); }
        bar.appendChild(left); bar.appendChild(search); bar.appendChild(right);
        nodes.bar = bar;
        // capsule
        const cap = el('div', 'nv nv-capsule'); cap.id = 'nv-capsule'; nodes.capsule = cap;
        // panel
        const panel = el('aside', 'nv nv-panel'); panel.id = 'nv-panel'; panel.hidden = true;
        panel.innerHTML = '<header class="nv-panel-h"><div class="nv-panel-title"></div><button type="button" class="nv-t nv-ic nv-pin" title="Keep this panel open">' + ic('pin') + '</button><button type="button" class="nv-t nv-ic nv-x" title="Close">' + ic('close') + '</button></header><div class="nv-panel-body"></div>';
        nodes.panel = panel; nodes.pinBtn = panel.querySelector('.nv-pin');
        nodes.pinBtn.addEventListener('click', function () { setPinned(!pinned); });
        panel.querySelector('.nv-x').addEventListener('click', function () { closePanel(true); });
        // status pill
        const st = el('footer', 'nv nv-status'); st.id = 'nv-status';
        st.innerHTML = '<div class="nv-pill"><div class="nv-status-l"></div>' + ((cfg.views || []).length ? '<i class="nv-csep"></i><div class="nv-views"></div>' : '<div class="nv-views" hidden></div>') + (cfg.zoom ? '<i class="nv-csep"></i><div class="nv-zoom"></div>' : '<div class="nv-zoom" hidden></div>') + '</div>';
        nodes.status = st; nodes.statusL = st.querySelector('.nv-status-l');
        nodes.views = [];
        const vbox = st.querySelector('.nv-views');
        const viewIcons = { navPane: 'panelRight', focus: 'focus', pages: 'pages', web: 'web' };
        (cfg.views || []).forEach(function (v) {
            const b = el('button', 'nv-t nv-ic nv-vb', ic(viewIcons[v.icon] || v.icon)); b.type = 'button'; b.title = v.title;
            b.addEventListener('click', function (e) { run(v, e); }); vbox.appendChild(b); nodes.views.push(b);
        });
        if (cfg.zoom) {
            const z = cfg.zoom, zb = st.querySelector('.nv-zoom');
            const mk = function (t, d, title) { const b = el('button', 'nv-t nv-ic nv-zb', ic(d)); b.type = 'button'; b.title = title; b.addEventListener('click', function () { const cur = Math.round(z.get() * 100); z.set(t === '-' ? Math.max(z.min || 50, cur - 10) / 100 : t === '+' ? Math.min(z.max || 200, cur + 10) / 100 : 1); queueSync(); }); return b; };
            const lab = el('button', 'nv-zlab', '100%'); lab.type = 'button'; lab.title = 'Back to 100%'; lab.addEventListener('click', function () { z.set(1); queueSync(); });
            nodes.zoomLab = lab;
            zb.appendChild(mk('-', 'minus', 'Zoom out')); zb.appendChild(lab); zb.appendChild(mk('+', 'plus', 'Zoom in'));
        }
        [dock, bar, cap, panel, st].forEach(function (n) { document.body.appendChild(n); });
        buildCapsule();
        // clicks on Nova buttons never steal the page's text selection
        [dock, bar, cap, panel, st].forEach(function (root) {
            root.addEventListener('mousedown', function (e) { if (e.target.closest('input, select, textarea, label.nv-check')) return; if (e.target.closest('button')) e.preventDefault(); });
        });
        setPinned(pinned);
    }
    // Themes: Light and Dark, plus three calm ones (neutral surfaces, quiet outlines, one accent): Twilight, Graphite and Dawn
    const THEMES = [['light', 'Light', 'sun'], ['dark', 'Dark', 'moon'], ['poolside', 'Poolside', 'moon']];   // the dock's Theme menu (Twilight, Graphite and Dawn are layouts)
    const CALM = ['twilight', 'graphite', 'dawn'];
    const NAMED = ['poolside'].concat(CALM);   // every theme that has its own class
    function themeNow() {
        const c = document.body.classList;
        for (let i = 0; i < NAMED.length; i++) if (c.contains('nv-th-' + NAMED[i])) return NAMED[i];
        return c.contains('nv-dark') ? 'dark' : 'light';
    }
    function setTheme(id, quiet) {
        const b = document.body;
        NAMED.forEach(function (t) { b.classList.toggle('nv-th-' + t, t === id); });
        b.classList.toggle('nv-calm', CALM.indexOf(id) >= 0);
        b.classList.toggle('nv-dark', id === 'dark' || id === 'poolside' || id === 'twilight' || id === 'graphite');
        if (quiet) return;
        try { localStorage.setItem(keyOf('theme'), id); localStorage.setItem(keyOf('dark'), b.classList.contains('nv-dark') ? '1' : '0'); } catch (e) {}
    }
    function setDark(v) {
        document.body.classList.toggle('nv-dark', !!v);
        try { localStorage.setItem(keyOf('dark'), v ? '1' : '0'); } catch (e) {}
    }
    // View / Visual / Source: icons instead of emoji, while Nova is on
    const MODE_ICON = { view: ['eye', 'View'], visual: ['pen', 'Visual'], source: ['code', 'Source'] };
    function paintModes(restore) {
        document.querySelectorAll('.kd-modes [data-m]').forEach(function (b) {
            if (restore) { if (b.dataset.orig) { b.innerHTML = b.dataset.orig; delete b.dataset.orig; } return; }
            const m = MODE_ICON[b.dataset.m]; if (!m || b.dataset.orig) return;
            b.dataset.orig = b.innerHTML;
            b.innerHTML = ic(m[0], 'nv-mic') + '<span>' + m[1] + '</span>';
        });
    }
    // the layouts this app has: Poolside only where the shell carries it (Writeout and Bitbook)
    function layoutChoices() {
        const out = [{ id: 'office', name: cfg.officeName || 'Office', label: 'Switch to the ' + (cfg.officeName || 'Office') + ' layout' }];
        if (cfg.key === 'writeout' || cfg.key === 'bitbook') out.push({ id: 'pool', name: 'Poolside', label: 'Switch to the Poolside layout' });
        out.push({ id: 'nova', name: 'Nova', label: 'Switch to the Nova layout' });
        CALM.forEach(function (c) { out.push({ id: c, name: c.charAt(0).toUpperCase() + c.slice(1), label: 'Switch to the ' + c.charAt(0).toUpperCase() + c.slice(1) + ' layout' }); });
        out.push({ id: 'classic', name: cfg.app + ' Classic', label: 'Switch to ' + cfg.app + ' Classic' });
        return out;
    }
    function enter() {
        if (on) return;
        cfg = OS.config();
        if (!cfg) return;
        on = true;
        const th = cfg.theme || {};
        document.body.style.setProperty('--nv-primary', th.accent || '#0284c7');
        document.body.style.setProperty('--nv-primary-d', th['accent-d'] || 'color-mix(in srgb, ' + (th.accent || '#0284c7') + ' 78%, #000)');
        document.body.style.setProperty('--nv-primary-l', th['accent-l'] || 'color-mix(in srgb, ' + (th.accent || '#0284c7') + ' 14%, #fff)');
        // Writeout draws Nova on its own page grid; every other app keeps its grid and Nova floats around it
        document.body.classList.toggle('nv-flow', cfg.key !== 'writeout');
        try { pinned = localStorage.getItem(keyOf('pin')) === '1'; } catch (e) { pinned = false; }
        controls = []; panelControls = []; panelTab = null;
        paintModes(); setTimeout(paintModes, 500); setTimeout(paintModes, 1500);
        let dark = null; try { dark = localStorage.getItem(keyOf('dark')); } catch (e) {}
        document.body.classList.toggle('nv-dark', dark === '1' || (dark === null && window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches));
        let savedTheme = null; try { savedTheme = localStorage.getItem(keyOf('theme')); } catch (e) {}
        if (savedTheme && THEMES.some(function (t) { return t[0] === savedTheme; })) setTheme(savedTheme, true);
        document.body.classList.add('nv-on');
        build();
        sync();
        timer = setInterval(function () { if (!document.hidden) sync(); }, 1200);
    }
    function leave() {
        if (!on) return;
        on = false;
        clearInterval(timer);
        closePop(); closePalette(); paintModes(true);
        document.querySelectorAll('.nv').forEach(function (n) { n.remove(); });
        document.body.classList.remove('nv-on', 'nv-panel-open', 'nv-pinned', 'nv-dark', 'nv-flow', 'nv-hascap', 'nv-calm', 'nv-th-poolside', 'nv-th-twilight', 'nv-th-graphite', 'nv-th-dawn');
        ['--nv-primary', '--nv-primary-d', '--nv-primary-l'].forEach(function (v) { document.body.style.removeProperty(v); });
        controls = []; panelControls = []; panelTab = null;
        Object.keys(nodes).forEach(function (k) { delete nodes[k]; });
    }


    /* =====================================================================
       Twilight, Graphite and Dawn: a layout of their own. Nothing here is borrowed from the Office ribbon, Poolside, Classic or Nova's dock:
       the tabs live in one floating pill at the top, a tool tray slides down under it when you pick a tab (and tucks away), and the page
       fills the whole window. Status sits in two quiet corner chips. Three palettes: Twilight (dark blue), Graphite (dark gray), Dawn (light).
       ===================================================================== */
    let twOn = false, twTab = null, twControls = [], twTimer = 0;
    const tw = {};
    const TW_NAMES = { home: 'Write', layout: 'Page', references: 'Cite' };
    function twLabel(t) { const doc = cfg && (cfg.key === 'writeout' || cfg.key === 'bitbook'); return doc && TW_NAMES[t.id] ? TW_NAMES[t.id] : (t.id === 'home' && !doc ? 'Home' : t.label); }
    function twCloseTray() { twCloseHost(); if (!tw.tray) return; closePop(); twControls = []; tw.tray.hidden = true; document.body.classList.remove('tw-open'); if (tw.tabs && twTab && tw.tabs[twTab]) tw.tabs[twTab].classList.remove('on'); twTab = null; }
    // a tool, keeping the shape the app gave it: a "stack" is a column of tools, "rows" are lines of tools (Nova flattens them, which put small buttons next to big ones out of line)
    function twItem(it, into) {
        if (!it || it.sep) return null;
        if (it.stack) { const d = el('div', 'tw-stack'); it.stack.forEach(function (x) { const n = twItem(x, into); if (n) d.appendChild(n); }); return d; }
        if (it.rows) { const d = el('div', 'tw-rows'); it.rows.forEach(function (r) { const row = el('div', 'tw-row'); r.forEach(function (x) { const n = twItem(x, into); if (n) row.appendChild(n); }); d.appendChild(row); }); return d; }
        return buildItem(it, into);
    }
    // the "More" menu: the real tools (not copies) move into a small menu under the button, and move back when it closes. Its own dropdown arrows still work, because this menu is not part of Nova's single-popup bookkeeping
    let twHost = null;
    function twCloseHost() {
        if (!twHost) return;
        const h = twHost; twHost = null;
        if (h._restore) h._restore();
        h._anchor.classList.remove('nv-open');
        h.remove();
    }
    function twOpenHost(anchor, extras) {
        twCloseHost(); closePop();
        const m = el('div', 'nv nv-pop tw-pop'); m.setAttribute('role', 'menu');
        m.appendChild(el('div', 'nv-pop-h', 'More tools'));
        const grid = el('div', 'tw-pop-grid'); m.appendChild(grid);
        const spots = extras.map(function (e) { return { e: e, parent: e.parentNode, next: e.nextSibling }; });
        extras.forEach(function (e) { grid.appendChild(e); });
        m._restore = function () { spots.slice().reverse().forEach(function (s) { s.parent.insertBefore(s.e, s.next && s.next.parentNode === s.parent ? s.next : null); }); };
        m._anchor = anchor;
        document.body.appendChild(m);
        const r = anchor.getBoundingClientRect();
        const w = m.offsetWidth, h = m.offsetHeight;
        m.style.left = Math.max(8, Math.min(r.left, innerWidth - w - 8)) + 'px';
        m.style.top = Math.max(8, Math.min(r.bottom + 6, innerHeight - h - 8)) + 'px';
        anchor.classList.add('nv-open');
        twHost = m;
        queueSync();
    }
    // a group with a lot of tools (like Font) shows the essentials and folds the rest behind a "More" button
    const TW_ESSENTIAL = /bold|italic|underline|strike|colou?r|highlight|link|bullet|numbered|align|paste|\bcut\b|copy|undo|redo|find|replace|image|table|clear|format/i;
    function twFold(items) {
        if (items.querySelector('.nv-gi, .nv-gallery, .nv-custom')) return;   // style galleries and custom pickers are not folded
        const leaves = Array.prototype.filter.call(items.querySelectorAll('.nv-t, .nv-sel, .nv-number, .nv-split, .nv-check'), function (e) { return !e.parentElement.closest('.nv-split, .nv-number, .nv-sel'); });
        if (leaves.length <= 10) return;
        const label = function (e) { return e.title || e.getAttribute('aria-label') || (e.querySelector('[title]') ? e.querySelector('[title]').title : '') || e.textContent || ''; };
        let keep = leaves.filter(function (e) { return e.matches('.nv-sel, .nv-number') || TW_ESSENTIAL.test(label(e)); });
        if (keep.length > 12) keep = keep.slice(0, 12);
        if (keep.length < 4) keep = leaves.slice(0, 8);
        const extra = leaves.filter(function (e) { return keep.indexOf(e) < 0; });
        if (!extra.length) return;
        extra.forEach(function (e) { e.classList.add('tw-extra'); });
        Array.prototype.slice.call(items.querySelectorAll('.tw-row, .tw-stack, .tw-rows')).reverse().forEach(function (c) {
            if (!Array.prototype.some.call(c.children, function (ch) { return !ch.classList.contains('tw-extra'); })) c.classList.add('tw-extra');
        });
        const more = el('button', 'tw-morebtn', ic('more') + '<span>More (' + extra.length + ')</span>');
        more.type = 'button'; more.title = 'Show the other ' + extra.length + ' tools';
        more.addEventListener('click', function (e) { e.stopPropagation(); if (twHost && twHost._anchor === more) { twCloseHost(); return; } twOpenHost(more, extra); });
        items.appendChild(more);
    }
    function twOpenTray(id) {
        const tab = cfg.tabs.find(function (t) { return t.id === id; });
        if (!tab) return;
        if (twTab === id) { twCloseTray(); return; }
        closePop(); twCloseHost();
        if (twTab && tw.tabs[twTab]) tw.tabs[twTab].classList.remove('on');
        twTab = id; twControls = [];
        tw.tabs[id].classList.add('on');
        const row = tw.tray.querySelector('.tw-groups');
        row.innerHTML = '';
        const into = { list: twControls, autoClose: true };
        tab.groups.forEach(function (g) {
            const sec = el('section', 'tw-group');
            sec.appendChild(el('h4', null, esc(g.label || '')));
            const items = el('div', 'tw-items');
            g.items.forEach(function (it) { const n = twItem(it, into); if (n) items.appendChild(n); });
            twFold(items);
            sec.appendChild(items);
            row.appendChild(sec);
        });
        row.querySelectorAll('.nv-lab').forEach(function (l) { l.innerHTML = l.innerHTML.replace(/<br\s*\/?>/g, ' '); });   // one line per tool
        tw.tray.hidden = false;
        document.body.classList.add('tw-open');
        tw.tray.classList.remove('tw-in'); void tw.tray.offsetWidth; tw.tray.classList.add('tw-in');
        queueSync();
    }
    function twFoot() {
        let parts = [];
        try { parts = cfg.status ? (cfg.status() || []) : []; } catch (e) {}
        const html = parts.map(function (p) { return '<span>' + p + '</span>'; }).join('');
        if (tw.foot && tw.foot._h !== html) { tw.foot._h = html; tw.foot.innerHTML = html; }
        const t = OS.title() || 'Untitled';
        if (tw.name && tw.name.textContent !== t) tw.name.textContent = t;
    }
    // the body classes of the layout: every app except Writeout keeps its own grid (Nova's "flow" mode), so the app's own panes are skinned and offset the same way
    function twClasses(id) {
        const b = document.body;
        if (cfg.key !== 'writeout') b.classList.add('os-nova', 'nv-flow');
        b.classList.toggle('nv-dark', id === 'twilight' || id === 'graphite');
    }
    function enterTw(id) {
        if (twOn) { twClasses(id); return; }
        cfg = OS.config();
        if (!cfg) return;
        twOn = true;
        twClasses(id);
        const pill = el('nav', 'tw tw-pill'); pill.id = 'tw-pill'; pill.setAttribute('aria-label', 'Tools');
        const logo = el('button', 'tw-logo', '<img src="' + esc(cfg.icon) + '" alt="">'); logo.type = 'button'; logo.title = 'File: new, open, save, print and export';
        logo.addEventListener('click', function () { OS.openBackstage(); });
        pill.appendChild(logo);
        tw.name = el('span', 'tw-name'); pill.appendChild(tw.name);
        const tabs = el('div', 'tw-tabs'); tw.tabs = {};
        cfg.tabs.forEach(function (t) {
            const b = el('button', 'tw-tab', esc(twLabel(t))); b.type = 'button'; b.title = t.label + ' tools';
            if (t.contextual) b.hidden = !(t.visible ? t.visible() : true);
            b.addEventListener('click', function (e) { twOpenTray(t.id); e.stopPropagation(); });
            tw.tabs[t.id] = b; tabs.appendChild(b);
        });
        pill.appendChild(tabs);
        const find = el('button', 'tw-find', ic('search')); find.type = 'button'; find.title = 'Jump to anything (' + (/Mac/.test(navigator.platform) ? '⌘' : 'Ctrl+') + 'K)'; find.addEventListener('click', openPalette);
        const more = el('button', 'tw-more', ic('more')); more.type = 'button'; more.title = 'Layouts and settings';
        more.addEventListener('click', function (e) {
            const cur = OS.layout();
            openPop(more, [{ header: 'Layout' }].concat(layoutChoices().map(function (l) { return { label: l.name, icon: l.id === 'nova' ? 'sparkle' : l.id === 'classic' ? 'pen' : 'layout', checked: cur === l.id, run: function () { OS.setLayout(l.id); } }; })).concat([{ sep: true }, { label: 'Settings', icon: 'gear', run: function () { OS.openBackstage('settings'); } }]), { side: 'bottom' });
            e.stopPropagation();
        });
        pill.appendChild(find); pill.appendChild(more);
        tw.pill = pill;
        tw.tray = el('div', 'tw tw-tray'); tw.tray.id = 'tw-tray'; tw.tray.hidden = true; tw.tray.appendChild(el('div', 'tw-groups'));
        tw.foot = el('div', 'tw tw-foot'); tw.foot.id = 'tw-foot';
        document.body.appendChild(pill); document.body.appendChild(tw.tray); document.body.appendChild(tw.foot);
        tw.outside = function (e) { if (!twTab && !twHost) return; if (e.target.closest('#tw-tray, #tw-pill, .nv-pop')) return; twCloseTray(); };
        tw.esc = function (e) { if (e.key === 'Escape') { if (twHost) twCloseHost(); else if (twTab) twCloseTray(); } };
        document.addEventListener('mousedown', tw.outside, true);
        document.addEventListener('keydown', tw.esc);
        document.body.classList.add('tw-on');
        paintModes(); setTimeout(paintModes, 500); setTimeout(paintModes, 1500);   // the Visual | Source switch gets icons too
        twFoot();
        tw.foot.classList.add('tw-in'); setTimeout(function () { if (tw.foot) tw.foot.classList.remove('tw-in'); }, 900);   // the chips pop in once, not every time they refresh (e.g. on a mode switch)
        twTimer = setInterval(function () { if (!document.hidden) sync(); }, 1200);
    }
    function leaveTw(next) {
        if (!twOn) return;
        twOn = false;
        if (next !== 'nova') document.body.classList.remove('os-nova', 'nv-flow', 'nv-dark');
        twCloseTray();
        clearInterval(twTimer);
        document.removeEventListener('mousedown', tw.outside, true);
        document.removeEventListener('keydown', tw.esc);
        ['pill', 'tray', 'foot'].forEach(function (k) { if (tw[k]) { tw[k].remove(); tw[k] = null; } });
        document.body.classList.remove('tw-on', 'tw-open');
        paintModes(true);
    }

    // the old calm-theme helper below is no longer used by the layouts (they have their own structure now)
    function applyNovaTheme(layoutId) {
        if (CALM.indexOf(layoutId) >= 0) { setTheme(layoutId, true); return; }
        let t = null; try { t = localStorage.getItem(keyOf('theme')); } catch (e) {}
        setTheme(t === 'dark' || t === 'poolside' ? t : 'light', true);
    }
    window.addEventListener('os-layout', function (e) {
        if (window.__radiiLayoutSeen) sfxPlay('ok'); window.__radiiLayoutSeen = true;   // (the first one is the page loading)
        if (e.detail === 'nova') { leaveTw('nova'); enter(); if (on) applyNovaTheme('nova'); }
        else if (CALM.indexOf(e.detail) >= 0) { leave(); enterTw(e.detail); }
        else { leave(); leaveTw(e.detail); }
    });
    document.addEventListener('mousedown', function (e) {
        if (popEl && !popEl.contains(e.target) && !(popAnchor && popAnchor.contains(e.target))) closePop();
        if (on && panelTab && !pinned && nodes.panel && !nodes.panel.contains(e.target) && !(nodes.dock && nodes.dock.contains(e.target)) && !(popEl && popEl.contains(e.target)) && !e.target.closest('.os-dlg-back, .nv-pal-back')) closePanel(true);
    }, true);
    document.addEventListener('keydown', function (e) {
        if (!on) return;
        if (e.key === 'Escape') { if (palEl) return; if (popEl) { closePop(); e.stopPropagation(); return; } if (panelTab && !document.querySelector('.os-dlg-back')) { closePanel(true); OS.restoreSelection(); } }
    }, true);
    document.addEventListener('selectionchange', queueSync);
    document.addEventListener('input', function (e) { if (on && !e.target.closest('.nv')) queueSync(); }, true);
    // the "Saved" chip follows the shell's own flash
    const origFlash = OS.flashSaved;
    OS.flashSaved = function (t) { try { origFlash.apply(this, arguments); } catch (e) {} if (on && nodes.saved) { nodes.saved.querySelector('span').textContent = t || 'Saved'; nodes.saved.classList.remove('blip'); void nodes.saved.offsetWidth; nodes.saved.classList.add('blip'); } };
    const origSync = OS.sync;
    OS.sync = function () { try { origSync.apply(this, arguments); } catch (e) {} queueSync(); };
    window.addEventListener('resize', function () { closePop(); });
    window.WriteoutNova = { openPalette: openPalette, enter: enter, leave: leave, open: openPanel, isOn: function () { return on; } };
    // if Nova was already the saved layout when this file loaded
    if (document.readyState !== 'loading') setTimeout(function () { if (OS.isNova && OS.isNova() && !document.body.classList.contains('os-tw')) enter(); }, 0);
    else document.addEventListener('DOMContentLoaded', function () { setTimeout(function () { if (OS.isNova && OS.isNova() && !document.body.classList.contains('os-tw')) enter(); }, 0); });
})();
