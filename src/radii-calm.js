/* =====================================================================
   Twilight, Graphite and Dawn for the apps that have their own Nova (Imbuer, Inkpath, Peeker, Zonerider, Antimony)!
   Their Theme button used to flip between light and dark. Now it opens a small menu: Light, Dark, Twilight, Graphite, Dawn.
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
    function applyPalette(id) {
        var pal = PAL[id];
        clearVars();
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
        if (PAL[id]) { applyPalette(id); return; }
        // Light or Dark: back to the app's own colors, then its own toggle if the brightness is not what was asked
        clearVars();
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
        var items = [['light', 'Light'], ['dark', 'Dark'], ['twilight', 'Twilight'], ['graphite', 'Graphite'], ['dawn', 'Dawn']];
        var cur = current || (isDark() ? 'dark' : 'light');
        menu = document.createElement('div');
        menu.id = 'radii-calm-menu';
        menu.setAttribute('role', 'menu');
        menu.innerHTML = '<div class="rc-h">Theme</div>' + items.map(function (i) { return '<button type="button" role="menuitem" data-t="' + i[0] + '"' + (i[0] === cur ? ' class="on"' : '') + '><i></i>' + i[1] + '</button>'; }).join('');
        document.body.appendChild(menu);
        var r = anchor.getBoundingClientRect();
        var w = menu.offsetWidth, h = menu.offsetHeight;
        var left = r.right + 8; if (left + w > innerWidth - 8) left = Math.max(8, r.left - w - 8);
        var top = Math.min(Math.max(8, r.top), innerHeight - h - 8);
        menu.style.left = left + 'px'; menu.style.top = top + 'px';
        menu.addEventListener('click', function (e) { var b = e.target.closest('[data-t]'); if (!b) return; choose(b.dataset.t); closeMenu(); });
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
        '#radii-calm-menu button.on i{background:#8aa4ff;box-shadow:none}';
    document.head.appendChild(css);

    // the saved choice comes back after the app has set up its own colors
    // Twilight is the starting look (an app left in its Classic layout keeps its own colors); a choice from the Theme menu always wins
    function classicHere() { try { for (var i = 0; i < localStorage.length; i++) { var k = localStorage.key(i); if (/layout/i.test(k) && k.toLowerCase().indexOf(app) >= 0 && localStorage.getItem(k) === 'classic') return true; } } catch (e) {} return false; }
    function restore() { var s = store(); if (!s) { if (classicHere()) return; s = 'twilight'; } current = s; if (PAL[s]) applyPalette(s); }
    function boot() { restore(); setTimeout(restore, 900); setTimeout(restore, 2500); }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})();
