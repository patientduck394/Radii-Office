/* Radii Office logo choice (Unlicense / CC0): the new bubbly logo, or the classic one.
   The choice is remembered for the whole browser: a cookie on .radii-office.com (so every Radii Office site and subdomain sees it) plus localStorage as a backup.
   It swaps the wordmark in the page header, the little R in the docs, and the browser tab icon, and adds a small "Logo" switch at the bottom of the page. */
(function () {
    'use strict';
    var KEY = 'radii_logo', SWAP = [[/\/logo-radii\.png/, '/logo-radii.svg'], [/\/logo-office\.png/, '/logo-office.svg'], [/\/logo-letter\.png/, '/logo-radii-letter.svg'], [/\/favicon\.png/, '/favicon-classic.png']];
    var shared = /(^|\.)radii-office\.com$/.test(location.hostname);
    function cookie() { var m = /(?:^|; )radii_logo=([^;]*)/.exec(document.cookie || ''); return m ? decodeURIComponent(m[1]) : ''; }
    function get() { var c = cookie(); if (c) return c === 'classic' ? 'classic' : 'new'; try { return localStorage.getItem(KEY) === 'classic' ? 'classic' : 'new'; } catch (e) { return 'new'; } }
    function save(v) {
        try { localStorage.setItem(KEY, v); } catch (e) { /* private mode */ }
        document.cookie = KEY + '=' + v + '; max-age=31536000; path=/; SameSite=Lax' + (shared ? '; domain=.radii-office.com' : '');
    }
    var css = document.createElement('style'); css.id = 'logo-pref-css';
    css.textContent = 'html.logo-classic .brand-logo img.logo-radii { height: 46px; } html.logo-classic .brand-logo img.logo-office { height: 36px; margin-top: 4px; } html.logo-classic img.logo-letter { height: 42px; width: 42px; }' +
        '.logo-pref { display: inline-flex; align-items: center; gap: 8px; font: 600 12px/1 system-ui, sans-serif; color: inherit; opacity: .85; margin: 6px 10px; } .logo-pref button { font: inherit; border: 1px solid currentColor; background: transparent; color: inherit; border-radius: 999px; padding: 4px 10px; cursor: pointer; opacity: .9; } .logo-pref button:hover { opacity: 1; } .logo-pref button[aria-pressed="true"] { background: rgba(120, 120, 120, .25); }' +
        '.logo-pref.floating { position: fixed; left: 8px; bottom: 8px; z-index: 50; background: rgba(8, 20, 30, .78); color: #e8f1f7; border-radius: 999px; padding: 4px 8px; margin: 0; backdrop-filter: blur(4px); }';
    document.head.appendChild(css);
    function swapAttr(el, attr, toClassic) {
        var v = el.getAttribute(attr); if (!v) return;
        if (toClassic) { for (var i = 0; i < SWAP.length; i++) if (SWAP[i][0].test(v) && !el.getAttribute('data-logo-new')) { el.setAttribute('data-logo-new', v); el.setAttribute(attr, v.replace(SWAP[i][0], SWAP[i][1])); break; } }
        else if (el.getAttribute('data-logo-new')) { el.setAttribute(attr, el.getAttribute('data-logo-new')); el.removeAttribute('data-logo-new'); }
    }
    function apply() {
        var classic = get() === 'classic'; document.documentElement.classList.toggle('logo-classic', classic);
        [].forEach.call(document.querySelectorAll('img.logo-radii, img.logo-office, img.logo-letter'), function (i) { swapAttr(i, 'src', classic); if (classic) { if (i.hasAttribute('width') && !i.getAttribute('data-w0')) { i.setAttribute('data-w0', i.getAttribute('width')); } i.removeAttribute('width'); } else if (i.getAttribute('data-w0')) { i.setAttribute('width', i.getAttribute('data-w0')); i.removeAttribute('data-w0'); } });
        [].forEach.call(document.querySelectorAll('link[rel~="icon"]'), function (l) { swapAttr(l, 'href', classic); });
        [].forEach.call(document.querySelectorAll('.logo-pref [data-v]'), function (b) { b.setAttribute('aria-pressed', String((b.getAttribute('data-v') === 'classic') === classic)); });
    }
    function ui() {
        if (document.querySelector('.logo-pref')) return;
        var box = document.createElement('div'); box.className = 'logo-pref'; box.innerHTML = '<span>Logo</span><button type="button" data-v="new">New</button><button type="button" data-v="classic">Classic</button>';
        box.addEventListener('click', function (e) { var b = e.target.closest('[data-v]'); if (b) { RadiiLogo.set(b.getAttribute('data-v')); } });
        var foot = document.querySelector('footer'); if (foot) foot.appendChild(box); else { box.classList.add('floating'); document.body.appendChild(box); }
    }
    var RadiiLogo = window.RadiiLogo = { get: get, set: function (v) { save(v === 'classic' ? 'classic' : 'new'); apply(); } };
    var queued = false, mo = new MutationObserver(function () { if (queued) return; queued = true; setTimeout(function () { queued = false; ui(); apply(); }, 60); });
    function start() { ui(); apply(); mo.observe(document.body, { childList: true, subtree: true }); }
    if (get() === 'classic') document.documentElement.classList.add('logo-classic');
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start); else start();
    window.addEventListener('storage', function (e) { if (e.key === KEY) apply(); });
})();
