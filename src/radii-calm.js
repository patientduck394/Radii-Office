/* =====================================================================
   Twilight, Graphite and Dawn for the apps that have their own Nova (Imbuer, Inkpath, Peeker, Zonerider, Antimony)!
   Their Theme button used to flip between light and dark. Now it opens a small menu: Light, Dark, Twilight, Graphite, Dawn, and your own themes.
   A palette is applied through each app's own color values (desk, card, ink, dim, line and the accent), so nothing else in the app has to change.
   One identical file at the site root, loaded after the app's own Nova script!
   ===================================================================== */
(function () {
    'use strict';
    var APPS = {
        imbuer: { p: '--nvi', dark: ['body', 'dark'], acc: ['--nvi', '--nvi-d'] },
        inkpath: { p: '--ik', dark: ['body', 'ik-dark'], acc: [] },
        peeker: { p: '--pn', dark: ['body', 'pn-dark'], acc: ['--pn-primary', '--pn-primary-d'] },
        zonerider: { p: '--nv', dark: ['body', 'nv-dark'], acc: ['--nv-primary', '--nv-primary-d'] },
        antimony: { p: '--an', dark: ['html', 'data-theme'], acc: ['--an-primary', '--an-primary-d'] }
    };
    var app = (location.pathname.split('/').filter(Boolean).filter(function (s) { return APPS[s]; })[0]) || '';
    if (!app) return;
    var cfg = APPS[app];
    var PAL = {
        twilight: { n: 'Twilight', dark: 1, desk: '#151824', card: '#1d2132', ink: '#dfe3f0', dim: '#99a1b8', line: '#2c3248', ac: '#8aa4ff', acd: '#6f89ea' },
        graphite: { n: 'Graphite', dark: 1, desk: '#141516', card: '#1d1e20', ink: '#e4e5e7', dim: '#9a9ca1', line: '#2d2e31', ac: '#d6a35c', acd: '#b98840' },
        dawn: { n: 'Dawn', dark: 0, desk: '#efebe4', card: '#fffdf9', ink: '#2b2a28', dim: '#77736b', line: '#e3ded4', ac: '#3f7d8c', acd: '#326a78' }
    };
    var KEY = 'radii_calm_' + app;
    var VARS = ['desk', 'card', 'ink', 'dim', 'line'];
    var current = '';
    var bypass = false;

    function store(v) { try { if (v === undefined) return localStorage.getItem(KEY) || ''; localStorage.setItem(KEY, v); } catch (e) {} return ''; }
    function isDark() {
        if (cfg.dark[0] === 'html') return document.documentElement.getAttribute('data-theme') !== 'light';
        return document.body.classList.contains(cfg.dark[1]);
    }
    function setDark(d) {
        if (cfg.dark[0] === 'html') document.documentElement.setAttribute('data-theme', d ? 'dark' : 'light');
        else document.body.classList.toggle(cfg.dark[1], !!d);
    }
    function clearVars() {
        var s = document.body.style;
        VARS.forEach(function (v) { s.removeProperty(cfg.p + '-' + v); });
        cfg.acc.forEach(function (v) { s.removeProperty(v); });
    }
    /* your own themes: five colors and light or dark, kept in this browser */
    var MINE = 'radii_calm_themes_' + app;
    function mine() { try { return (JSON.parse(localStorage.getItem(MINE) || '[]') || []).map(clean).filter(Boolean); } catch (e) { return []; } }
    function keep(list) { try { localStorage.setItem(MINE, JSON.stringify(list)); } catch (e) {} }
    function mix(a, b, k) { var x = parseInt(a.slice(1), 16), y = parseInt(b.slice(1), 16), o = 0; [16, 8, 0].forEach(function (s) { o |= Math.round((x >> s & 255) * (1 - k) + (y >> s & 255) * k) << s; }); return '#' + (16777216 + o).toString(16).slice(1); }
    function clean(t) {
        if (!t || typeof t !== 'object') return null; var hex = /^#[0-9a-f]{6}$/i;
        if (!['desk', 'card', 'ink', 'line', 'ac'].every(function (k) { return hex.test(t[k]); })) return null;
        return { id: String(t.id || '').replace(/[^a-z0-9]/gi, '') || Math.random().toString(36).slice(2, 8), n: String(t.n || 'My theme').slice(0, 30), dark: t.dark ? 1 : 0, desk: t.desk, card: t.card, ink: t.ink, line: t.line, ac: t.ac };
    }
    function palette(id) {
        if (PAL[id]) return PAL[id];
        if (id.indexOf('my:') !== 0) return null;
        var t = mine().filter(function (x) { return 'my:' + x.id === id; })[0]; if (!t) return null;
        return Object.assign({ dim: mix(t.ink, t.card, 0.38), acd: mix(t.ac, '#000000', 0.18) }, t);
    }
    /* Imbuer's grid and headers follow the theme too */
    var GRID = ['--grid-bg', '--cell-bg', '--cell-text', '--grid-line', '--hdr-bg', '--hdr-line', '--hdr-text', '--field-bg', '--field-line', '--menu-bg', '--menu-line', '--ui-bg', '--ui-text', '--ui-dim', '--ribbon-bg', '--ribbon-line', '--accent', '--accent-d', '--sel-line', '--sel-fill', '--hdr-on-bg', '--hdr-on-text', '--hdr-full-bg'];
    function paintGrid(p) {
        if (app !== 'imbuer') return; var s = document.body.style;
        GRID.forEach(function (v) { s.removeProperty(v); });
        if (!p) return;
        var v = [p.card, p.card, p.ink, p.line, mix(p.card, p.desk, 0.6), p.line, p.dim, p.desk, p.line, p.card, p.line, p.desk, p.ink, p.dim, p.card, p.line, p.ac, p.acd, p.ac, mix(p.card, p.ac, 0.16), mix(p.card, p.ac, 0.22), p.ink, mix(p.card, p.ac, 0.34)];
        GRID.forEach(function (name, i) { s.setProperty(name, v[i]); });
    }
    function applyPalette(id) {
        var pal = palette(id);
        clearVars();
        paintGrid(pal);
        if (!pal) return;
        var s = document.body.style;
        VARS.forEach(function (v) { s.setProperty(cfg.p + '-' + v, pal[v]); });
        if (cfg.acc[0]) s.setProperty(cfg.acc[0], pal.ac);
        if (cfg.acc[1]) s.setProperty(cfg.acc[1], pal.acd);
        setDark(!!pal.dark);
    }
    function choose(id) {
        current = id;
        store(id);
        if (palette(id)) { applyPalette(id); return; }
        // Light or Dark: back to the app's own colors, then its own toggle if the brightness is not what was asked
        clearVars();
        paintGrid(null);
        var wantDark = id === 'dark';
        if (isDark() !== wantDark) {
            var b = document.querySelector('button[title="Light or dark"], button[title="Light or dark Nova"], #an-theme');
            if (b) { bypass = true; b.click(); bypass = false; } else setDark(wantDark);
        }
    }

    /* ---------- the menu ---------- */
    var menu = null;
    function closeMenu() { if (menu) { menu.remove(); menu = null; } }
    function openMenu(anchor) {
        closeMenu();
        var items = [['light', 'Light'], ['dark', 'Dark'], ['twilight', 'Twilight'], ['graphite', 'Graphite'], ['dawn', 'Dawn']].concat(mine().map(function (t) { return ['my:' + t.id, t.n]; }));
        var cur = current || (isDark() ? 'dark' : 'light');
        menu = document.createElement('div');
        menu.id = 'radii-calm-menu';
        menu.setAttribute('role', 'menu');
        menu.innerHTML = '<div class="rc-h">Theme</div>' + items.map(function (i) { return '<button type="button" role="menuitem" data-t="' + i[0] + '"' + (i[0] === cur ? ' class="on"' : '') + '><i></i><span></span></button>'; }).join('') + '<div class="rc-h">My themes</div><button type="button" data-new="1"><i></i><span>New theme...</span></button>' + (cur.indexOf('my:') === 0 ? '<button type="button" data-edit="1"><i></i><span>Edit this theme...</span></button>' : '');
        items.forEach(function (i, n) { menu.querySelectorAll('[data-t] span')[n].textContent = i[1]; });
        document.body.appendChild(menu);
        var r = anchor.getBoundingClientRect();
        var w = menu.offsetWidth, h = menu.offsetHeight;
        var left = r.right + 8; if (left + w > innerWidth - 8) left = Math.max(8, r.left - w - 8);
        var top = Math.min(Math.max(8, r.top), innerHeight - h - 8);
        menu.style.left = left + 'px'; menu.style.top = top + 'px';
        menu.addEventListener('click', function (e) {
            var b = e.target.closest('button'); if (!b) return;
            if (b.dataset.new) { closeMenu(); editor(null); return; }
            if (b.dataset.edit) { var id = current; closeMenu(); editor(mine().filter(function (x) { return 'my:' + x.id === id; })[0]); return; }
            choose(b.dataset.t); closeMenu();
        });
    }
    function editor(old) {
        var before = current, base = old || palette(current) || PAL.twilight;
        var t = { id: old ? old.id : Math.random().toString(36).slice(2, 8), n: old ? old.n : 'My theme', dark: base.dark, desk: base.desk, card: base.card, ink: base.ink, line: base.line, ac: base.ac };
        var box = document.createElement('div'); box.id = 'radii-theme-edit';
        box.innerHTML = '<b>' + (old ? 'Edit theme' : 'New theme') + '</b><input type="text" maxlength="30" aria-label="Theme name">' + [['desk', 'Background'], ['card', 'Panels'], ['ink', 'Text'], ['line', 'Lines'], ['ac', 'Accent']].map(function (f) { return '<label>' + f[1] + '<input type="color" data-k="' + f[0] + '" value="' + t[f[0]] + '"></label>'; }).join('') +
            '<label>Dark theme<input type="checkbox" data-k="dark"' + (t.dark ? ' checked' : '') + '></label><div class="rt-row"><button type="button" data-a="save">Save</button><button type="button" data-a="cancel">Cancel</button>' + (old ? '<button type="button" data-a="delete">Delete</button>' : '') + '</div>';
        box.querySelector('input[type=text]').value = t.n;
        document.body.appendChild(box);
        var preview = function () { var p = Object.assign({ dim: mix(t.ink, t.card, 0.38), acd: mix(t.ac, '#000000', 0.18) }, t), s = document.body.style; clearVars(); paintGrid(p); VARS.forEach(function (v) { s.setProperty(cfg.p + '-' + v, p[v]); }); if (cfg.acc[0]) s.setProperty(cfg.acc[0], p.ac); if (cfg.acc[1]) s.setProperty(cfg.acc[1], p.acd); setDark(!!p.dark); };
        box.addEventListener('input', function (e) { var k = e.target.dataset.k; if (!k) { t.n = e.target.value; return; } t[k] = k === 'dark' ? (e.target.checked ? 1 : 0) : e.target.value; preview(); });
        box.addEventListener('click', function (e) {
            var a = e.target.dataset && e.target.dataset.a; if (!a) return;
            var list = mine().filter(function (x) { return x.id !== t.id; });
            if (a === 'save') { list.push(clean(t)); keep(list); choose('my:' + t.id); }
            else if (a === 'delete') { keep(list); choose('twilight'); }
            else choose(before || (isDark() ? 'dark' : 'light'));
            box.remove();
        });
        preview();
    }
    document.addEventListener('click', function (e) {
        if (bypass) return;
        var b = e.target.closest && e.target.closest('button[title="Light or dark"], button[title="Light or dark Nova"], #an-theme');
        if (b) { e.preventDefault(); e.stopImmediatePropagation(); if (menu) closeMenu(); else openMenu(b); return; }
        if (menu && !e.target.closest('#radii-calm-menu')) closeMenu();
    }, true);
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeMenu(); });

    var css = document.createElement('style');
    css.textContent = '#radii-calm-menu{position:fixed;z-index:2147483000;min-width:170px;padding:6px;border-radius:14px;background:#1d2132;color:#dfe3f0;border:1px solid #2c3248;box-shadow:0 16px 40px rgba(0,0,0,.35);font:600 13px system-ui,-apple-system,"Segoe UI",sans-serif}' +
        '#radii-calm-menu .rc-h{padding:6px 10px 4px;font-size:10.5px;letter-spacing:.08em;text-transform:uppercase;color:#99a1b8}' +
        '#radii-calm-menu button{display:flex;align-items:center;gap:10px;width:100%;border:0;background:transparent;color:inherit;font:inherit;padding:8px 10px;border-radius:9px;cursor:pointer;text-align:left}' +
        '#radii-calm-menu button:hover{background:rgba(138,164,255,.14)}' +
        '#radii-calm-menu button i{width:8px;height:8px;border-radius:50%;background:transparent;box-shadow:inset 0 0 0 1.5px #99a1b8}' +
        '#radii-calm-menu button.on i{background:#8aa4ff;box-shadow:none}' +
        '#radii-theme-edit{position:fixed;right:16px;top:70px;z-index:2147483001;width:230px;display:grid;gap:9px;padding:14px;border-radius:16px;background:#1d2132;color:#dfe3f0;border:1px solid #2c3248;box-shadow:0 18px 44px rgba(0,0,0,.4);font:600 13px system-ui,-apple-system,"Segoe UI",sans-serif}' +
        '#radii-theme-edit label{display:flex;justify-content:space-between;align-items:center}#radii-theme-edit input[type=text]{padding:7px 9px;border-radius:8px;border:1px solid #3a4160;background:#151824;color:inherit;font:inherit}' +
        '#radii-theme-edit input[type=color]{width:44px;height:26px;border:0;padding:0;background:none;cursor:pointer}#radii-theme-edit .rt-row{display:flex;gap:6px}#radii-theme-edit button{flex:1;padding:8px;border-radius:9px;border:1px solid #3a4160;background:#262b40;color:inherit;font:inherit;cursor:pointer}';
    document.head.appendChild(css);

    // the saved choice comes back after the app has set up its own colors
    // Twilight is the starting look (an app left in its Classic layout keeps its own colors); a choice from the Theme menu always wins
    function classicHere() { try { for (var i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); if (/layout/i.test(k) && k.toLowerCase().indexOf(app) >= 0 && localStorage.getItem(k) === 'classic') return true; } } catch (e) {} return false; }
    function restore() { var s = store(); if (!s) { if (classicHere()) return; s = 'twilight'; } current = s; if (palette(s)) applyPalette(s); }
    function boot() { restore(); setTimeout(restore, 900); setTimeout(restore, 2500); }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})();
