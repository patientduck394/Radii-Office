/* Writeout Customize: a side panel with a lot of ways to change how the editor and the interface look.
   Everything is saved in this browser (writeout_custom) and applied through one <style> tag built from the settings, so only what you changed is overridden.
   Open it with the sliders button in the bottom right corner or with Ctrl+Shift+, ; Zen mode (Ctrl+Shift+Z) hides all the chrome, and Esc brings it back. */
(function () {
    'use strict';
    var KEY = 'writeout_custom';
    var FONTS = {
        '': 'Default',
        'Georgia, "Times New Roman", serif': 'Georgia',
        '"Iowan Old Style", "Palatino Linotype", Palatino, serif': 'Palatino',
        '"Helvetica Neue", Helvetica, Arial, sans-serif': 'Helvetica',
        'Inter, system-ui, -apple-system, "Segoe UI", sans-serif': 'Inter',
        'ui-rounded, "SF Pro Rounded", "Arial Rounded MT Bold", Nunito, sans-serif': 'Rounded',
        '"Courier New", Courier, monospace': 'Courier',
        'ui-monospace, "JetBrains Mono", "SF Mono", Menlo, Consolas, monospace': 'Mono',
        '"Comic Sans MS", "Chalkboard SE", cursive': 'Handwritten',
        '"Times New Roman", Times, serif': 'Times'
    };
    var PATTERNS = { none: 'Plain', dots: 'Dots', grid: 'Grid', lines: 'Lines', paper: 'Graph paper' };
    var GRADS = {
        none: 'None',
        aurora: 'linear-gradient(135deg, #1b2a49 0%, #2a4d69 45%, #2e7d6b 100%)',
        sunset: 'linear-gradient(135deg, #3a1c71 0%, #d76d77 55%, #ffaf7b 100%)',
        ocean: 'linear-gradient(160deg, #0f2027 0%, #203a43 50%, #2c5364 100%)',
        peach: 'linear-gradient(135deg, #fbe3d4 0%, #f7c6c7 60%, #e8b4d4 100%)',
        mint: 'linear-gradient(135deg, #d4f1e4 0%, #c3e7f0 100%)',
        dusk: 'linear-gradient(160deg, #232526 0%, #414345 100%)'
    };
    var DEF = {
        // text
        font: '', size: 0, lh: 0, ls: 0, para: -1, ink: '', link: '', hfont: '', hcolor: '', hweight: 0, indent: 0, justify: false, hyphens: false, width: 0, caret: '', sel: '', spell: true, bold: '', mark: '',
        // page
        paper: '', shadow: 'default', pradius: -1, pborder: false, desk: '', pattern: 'none', grad: 'none', pagepad: 0, pagein: true,
        // interface
        accent: '', uiscale: 100, uiradius: -1, uiopacity: 100, uiblur: -1, frost: false, trSide: 100, trFoot: 100, trMenu: 100, uifont: '', chips: true, sidebar: true, scroll: true, motion: true, density: 'default', labels: true, pillpos: 'default'
    };
    var cfg = load();
    function load() { var o = {}; try { o = JSON.parse(localStorage.getItem(KEY) || '{}') || {}; } catch (e) { o = {}; } return Object.assign({}, DEF, clean(o)); }
    function clean(o) { var r = {}; Object.keys(DEF).forEach(function (k) { if (k in o && typeof o[k] === typeof DEF[k]) r[k] = o[k]; }); return r; }
    function save() { try { localStorage.setItem(KEY, JSON.stringify(diff())); } catch (e) { } }
    function diff() { var r = {}; Object.keys(DEF).forEach(function (k) { if (cfg[k] !== DEF[k]) r[k] = cfg[k]; }); return r; }
    var HEX = /^#[0-9a-f]{6}$/i;
    var c = function (v) { return HEX.test(v) ? v : ''; };

    // ---------- the style sheet built from the settings ----------
    var tag = document.createElement('style'); tag.id = 'wc-style'; document.head.appendChild(tag);
    function rgba(v) { var m = /rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+%?))?/.exec(v || ''); if (!m) { var h = /^\s*#([0-9a-f]{6})\s*$/i.exec(v || ''); return h ? [parseInt(h[1].slice(0, 2), 16), parseInt(h[1].slice(2, 4), 16), parseInt(h[1].slice(4, 6), 16), 1] : null; } var a = m[4] == null ? 1 : (/%$/.test(m[4]) ? parseFloat(m[4]) / 100 : parseFloat(m[4])); return [Math.round(m[1]), Math.round(m[2]), Math.round(m[3]), a]; }
    function css() {
        var s = [], C = '#wysiwyg-canvas', k = cfg;
        if (k.font) s.push(C + ',' + C + ' p,' + C + ' li,' + C + ' td{font-family:' + k.font.replace(/[{};<]/g, '') + ' !important}');
        if (k.size) s.push(C + '{font-size:' + (14 + k.size) + 'px !important}');
        if (k.lh) s.push(C + ',' + C + ' p,' + C + ' li{line-height:' + (k.lh / 10) + ' !important}');
        if (k.ls) s.push(C + '{letter-spacing:' + (k.ls / 100) + 'em}');
        if (k.para >= 0) s.push(C + ' p,' + C + ' div:not([class]){margin-top:0 !important;margin-bottom:' + (k.para / 10) + 'em !important}');
        if (c(k.ink)) s.push(C + ',' + C + ' p,' + C + ' li{color:' + k.ink + '}');
        if (c(k.link)) s.push(C + ' a{color:' + k.link + ' !important}');
        if (c(k.bold)) s.push(C + ' b,' + C + ' strong{color:' + k.bold + '}');
        if (c(k.mark)) s.push(C + ' mark{background:' + k.mark + ' !important;color:#1a1a1a}');
        if (k.hfont) s.push(C + ' :is(h1,h2,h3,h4,h5,h6){font-family:' + k.hfont.replace(/[{};<]/g, '') + ' !important}');
        if (c(k.hcolor)) s.push(C + ' :is(h1,h2,h3,h4,h5,h6){color:' + k.hcolor + ' !important}');
        if (k.hweight) s.push(C + ' :is(h1,h2,h3,h4,h5,h6){font-weight:' + k.hweight + ' !important}');
        if (k.indent) s.push(C + ' p{text-indent:' + (k.indent / 10) + 'em}');
        if (k.justify) s.push(C + ' p{text-align:justify}');
        if (k.hyphens) s.push(C + '{hyphens:auto;-webkit-hyphens:auto}');
        if (k.width) s.push('body:not(.wo-pages) ' + C + '{max-width:' + k.width + 'ch !important;margin-left:auto !important;margin-right:auto !important}');
        if (c(k.caret)) s.push(C + '{caret-color:' + k.caret + '}');
        if (c(k.sel)) s.push(C + ' ::selection,' + C + '::selection{background:' + k.sel + ' !important;color:#fff}');
        if (c(k.paper)) s.push('.wo-sheet{background:' + k.paper + ' !important}' + 'body:not(.wo-pages) ' + C + '{background:' + k.paper + ' !important}');
        if (k.shadow === 'none') s.push('.wo-sheet{box-shadow:none !important}');
        else if (k.shadow === 'soft') s.push('.wo-sheet{box-shadow:0 2px 10px rgba(0,0,0,.12) !important}');
        else if (k.shadow === 'strong') s.push('.wo-sheet{box-shadow:0 18px 60px rgba(0,0,0,.45),0 2px 6px rgba(0,0,0,.25) !important}');
        if (k.pradius >= 0) s.push('.wo-sheet{border-radius:' + k.pradius + 'px !important}');
        if (k.pborder) s.push('.wo-sheet{outline:1px solid rgba(128,128,128,.4)}');
        if (k.pagepad) s.push('body:not(.wo-pages) ' + C + '{padding:' + k.pagepad + 'px !important}');
        if (!k.pagein) s.push('#wo-zoomer{animation:none !important}');
        var bg = [];
        if (k.pattern === 'dots') bg.push('radial-gradient(rgba(128,128,128,.35) 1px, transparent 1.4px) 0 0/22px 22px');
        if (k.pattern === 'grid') bg.push('linear-gradient(rgba(128,128,128,.18) 1px, transparent 1px) 0 0/28px 28px', 'linear-gradient(90deg, rgba(128,128,128,.18) 1px, transparent 1px) 0 0/28px 28px');
        if (k.pattern === 'lines') bg.push('repeating-linear-gradient(0deg, rgba(128,128,128,.2) 0 1px, transparent 1px 30px)');
        if (k.pattern === 'paper') bg.push('linear-gradient(rgba(60,140,200,.22) 1px, transparent 1px) 0 0/20px 20px', 'linear-gradient(90deg, rgba(60,140,200,.22) 1px, transparent 1px) 0 0/20px 20px');
        if (k.grad !== 'none' && GRADS[k.grad]) bg.push(GRADS[k.grad]);
        if (bg.length || c(k.desk)) s.push('.canvas-scrollbox,#wo-stage{' + (c(k.desk) ? 'background-color:' + k.desk + ' !important;' : '') + (bg.length ? 'background-image:' + bg.join(',') + ' !important;background-attachment:local;' : '') + '}');
        if (c(k.accent)) s.push('body{--tw-accent:' + k.accent + ' !important;--nv-primary:' + k.accent + ' !important;--os-accent:' + k.accent + ' !important}');
        if (k.uiscale !== 100) s.push('#tw-pill,#tw-tray,#tw-foot{zoom:' + (k.uiscale / 100) + '}');
        if (k.uiradius >= 0) s.push('#tw-tray,#sidebar,#format-sidebar{border-radius:' + k.uiradius + 'px !important}#tw-pill{border-radius:' + Math.max(k.uiradius, 6) + 'px !important}');
        if (k.uiopacity !== 100) s.push('#tw-pill,#tw-tray{background:color-mix(in srgb,var(--tw-card,#222) ' + k.uiopacity + '%,transparent) !important}');
        if (k.uiblur >= 0) s.push('#tw-pill,#tw-tray{-webkit-backdrop-filter:blur(' + k.uiblur + 'px) !important;backdrop-filter:blur(' + k.uiblur + 'px) !important}');
        // ----- Frosted glass and see-through panels: each area keeps its own color (read from the page, so every layout and theme works) and gets only less of it -----
        var AREAS = { tool: '#tw-pill,#tw-tray', side: '#sidebar,#format-sidebar', foot: '#tw-foot .tw-chip,#tw-foot > *', menu: '.nv-pop,.wc-panel' };
        var FR = '#tw-pill,#tw-tray,#sidebar,#format-sidebar,.nv-pop,.wc-panel';
        var amount = { tool: k.uiopacity, side: k.trSide, foot: k.trFoot, menu: k.trMenu };
        if (k.frost || amount.side < 100 || amount.foot < 100 || amount.menu < 100) {
            tag.media = 'not all';   // look at the real colors first, without our own rules
            Object.keys(AREAS).forEach(function (a) {
                if (a === 'menu') { if (amount.menu < 100) s.push(AREAS.menu + '{background:color-mix(in srgb,var(--tw-card,#222) ' + amount.menu + '%,transparent) !important}'); return; }
                if (a === 'tool' && !k.frost) return;   // the toolbar opacity above already handles itself
                if (amount[a] >= 100 && !k.frost) return;
                var e = document.querySelector(AREAS[a].split(',')[0]) || document.querySelector(AREAS[a].split(',').pop()); if (!e) return;
                var cs = getComputedStyle(e), bg = rgba(cs.backgroundColor), line = rgba(cs.borderTopColor);
                if (a !== 'tool' && amount[a] < 100 && bg) s.push(AREAS[a] + '{background:rgba(' + bg[0] + ',' + bg[1] + ',' + bg[2] + ',' + (bg[3] * amount[a] / 100).toFixed(3) + ') !important}');
                if (k.frost && a !== 'foot') {   // an inner glow with no offset in the color of the panel's own outline (or the accent when it has none)
                    var lc = line && line[3] > 0.05 ? line : (rgba(getComputedStyle(document.body).getPropertyValue('--tw-accent')) || [120, 190, 255, 1]);
                    s.push(AREAS[a] + '{box-shadow:inset 0 0 16px 1px rgba(' + lc[0] + ',' + lc[1] + ',' + lc[2] + ',.55),inset 0 0 0 1px rgba(' + lc[0] + ',' + lc[1] + ',' + lc[2] + ',.35),0 8px 28px rgba(0,0,0,.22) !important}');
                }
            });
            tag.media = '';
            if (k.frost) s.push(FR + ',#tw-foot > *{-webkit-backdrop-filter:blur(' + (k.uiblur >= 0 ? k.uiblur : 14) + 'px) saturate(1.4) !important;backdrop-filter:blur(' + (k.uiblur >= 0 ? k.uiblur : 14) + 'px) saturate(1.4) !important}');
            if (k.frost && k.grad === 'none' && k.pattern === 'none' && !c(k.desk)) s.push('.canvas-scrollbox,#wo-stage{background-image:radial-gradient(60% 50% at 18% 12%,rgba(120,170,255,.22),transparent 70%),radial-gradient(55% 50% at 85% 85%,rgba(255,150,200,.18),transparent 70%) !important;background-attachment:local}');
        }
        if (k.uifont) s.push('body{--tw-font:' + k.uifont.replace(/[{};<]/g, '') + ' !important}#tw-pill,#tw-tray,#tw-foot,#sidebar{font-family:' + k.uifont.replace(/[{};<]/g, '') + ' !important}');
        if (!k.chips) s.push('#tw-foot{display:none !important}');
        if (!k.sidebar) s.push('#sidebar,#format-sidebar{display:none !important}');
        if (!k.scroll) s.push('*{scrollbar-width:none !important}*::-webkit-scrollbar{display:none !important}');
        if (!k.motion) s.push('*,*::before,*::after{animation-duration:.001s !important;animation-delay:0s !important;transition-duration:.001s !important;scroll-behavior:auto !important}');
        if (k.density === 'compact') s.push('#tw-tray{padding:8px 4px !important}#tw-tray .tw-group{padding:0 9px !important}#tw-pill .tw-tab{padding:6px 10px !important}');
        if (k.density === 'roomy') s.push('#tw-tray{padding:22px 14px !important}#tw-tray .tw-group{padding:0 22px !important}#tw-pill .tw-tab{padding:12px 18px !important}');
        if (!k.labels) s.push('#tw-tray .tw-group h4{display:none !important}');
        tag.textContent = s.join('\n');
        document.body.classList.toggle('wc-zen', !!zen);
        var ed = document.getElementById('wysiwyg-canvas'); if (ed) ed.spellcheck = !!k.spell;
    }
    var zen = false;
    function setZen(v) {
        zen = !!v; css();
        if (zen) { hint('Zen mode: press Esc to bring everything back'); closePanel(); }
    }
    function hint(t) {
        var h = document.createElement('div'); h.className = 'wc-hint'; h.textContent = t; document.body.appendChild(h);
        setTimeout(function () { h.classList.add('out'); setTimeout(function () { h.remove(); }, 400); }, 2400);
    }

    // ---------- the panel ----------
    var TABS = [['text', 'Text'], ['page', 'Page'], ['color', 'Colors'], ['ui', 'Interface'], ['focus', 'Focus'], ['presets', 'Presets']];
    var panel = null, btn = null, tabNow = 'text';
    function el(t, cl, h) { var e = document.createElement(t); if (cl) e.className = cl; if (h != null) e.innerHTML = h; return e; }
    function row(label, ctl, hintText) { var r = el('div', 'wc-row'); var l = el('label', null); l.textContent = label; if (hintText) l.title = hintText; r.append(l, ctl); return r; }
    function range(key, min, max, step, fmt, def) {
        var w = el('div', 'wc-range'), i = el('input'), o = el('output');
        i.type = 'range'; i.min = min; i.max = max; i.step = step; i.value = cfg[key] < min ? (def != null ? def : min) : cfg[key];
        var show = function () { o.textContent = cfg[key] === DEF[key] ? 'auto' : fmt(cfg[key]); };
        i.oninput = function () { cfg[key] = Number(i.value); show(); css(); save(); };
        o.title = 'Click to reset'; o.onclick = function () { cfg[key] = DEF[key]; i.value = DEF[key] < min ? (def != null ? def : min) : DEF[key]; show(); css(); save(); };
        show(); w.append(i, o); return w;
    }
    function select(key, map) {
        var s = el('select', 'wc-sel');
        Object.keys(map).forEach(function (v) { var o = el('option'); o.value = v; o.textContent = typeof map[v] === 'string' && !GRADS[v] ? map[v] : (v === 'none' ? 'None' : v[0].toUpperCase() + v.slice(1)); if (v === cfg[key]) o.selected = true; s.appendChild(o); });
        s.onchange = function () { cfg[key] = s.value; css(); save(); }; return s;
    }
    function colour(key) {
        var w = el('div', 'wc-color'), i = el('input'), b = el('button', null, 'Auto');
        i.type = 'color'; i.value = c(cfg[key]) || '#888888'; b.type = 'button'; b.title = 'Back to automatic';
        i.oninput = function () { cfg[key] = i.value; w.classList.add('set'); css(); save(); };
        b.onclick = function () { cfg[key] = ''; w.classList.remove('set'); css(); save(); };
        if (c(cfg[key])) w.classList.add('set'); w.append(i, b); return w;
    }
    function toggle(key) {
        var l = el('label', 'wc-sw'), i = el('input'); i.type = 'checkbox'; i.checked = !!cfg[key];
        i.onchange = function () { cfg[key] = i.checked; css(); save(); }; l.append(i, el('span')); return l;
    }
    function seg(key, opts) {
        var w = el('div', 'wc-seg');
        Object.keys(opts).forEach(function (v) { var b = el('button', cfg[key] === v ? 'on' : '', opts[v]); b.type = 'button'; b.onclick = function () { cfg[key] = v; [].forEach.call(w.children, function (x) { x.classList.remove('on'); }); b.classList.add('on'); css(); save(); }; w.appendChild(b); });
        return w;
    }
    var fontsHeading = FONTS;
    var BUILD = {
        text: function (p) {
            p.append(
                row('Font', select('font', FONTS)), row('Text size', range('size', -4, 14, 1, function (v) { return (14 + v) + ' px'; })),
                row('Line height', range('lh', 10, 30, 1, function (v) { return (v / 10).toFixed(1); }, 16)), row('Letter spacing', range('ls', -5, 20, 1, function (v) { return (v / 100).toFixed(2) + ' em'; }, 0)),
                row('Space after paragraphs', range('para', 0, 30, 1, function (v) { return (v / 10).toFixed(1) + ' em'; }, 6)), row('First line indent', range('indent', 0, 40, 1, function (v) { return (v / 10).toFixed(1) + ' em'; })),
                row('Justify text', toggle('justify')), row('Hyphenate words', toggle('hyphens')), row('Reading width', range('width', 30, 120, 1, function (v) { return v + ' chars'; }, 70), 'Only for the plain (no pages) view'),
                row('Spell check underlines', toggle('spell')),
                el('div', 'wc-h', 'Headings'), row('Heading font', select('hfont', fontsHeading)), row('Heading weight', range('hweight', 300, 900, 100, function (v) { return String(v); }, 700)), row('Heading color', colour('hcolor'))
            );
        },
        page: function (p) {
            p.append(
                row('Paper color', colour('paper')), row('Page shadow', seg('shadow', { none: 'None', soft: 'Soft', 'default': 'Normal', strong: 'Deep' })),
                row('Page corners', range('pradius', 0, 28, 1, function (v) { return v + ' px'; }, 0)), row('Page outline', toggle('pborder')),
                row('Padding (plain view)', range('pagepad', 0, 120, 4, function (v) { return v + ' px'; })), row('Page slide-in animation', toggle('pagein')),
                el('div', 'wc-h', 'Desk behind the page'), row('Desk color', colour('desk')), row('Pattern', select('pattern', PATTERNS)), row('Gradient', select('grad', GRADS))
            );
        },
        color: function (p) {
            p.append(
                row('Text color', colour('ink')), row('Bold text color', colour('bold')), row('Link color', colour('link')), row('Highlighter color', colour('mark')),
                row('Cursor color', colour('caret')), row('Selection color', colour('sel')), el('div', 'wc-h', 'Interface'), row('Accent color', colour('accent'))
            );
        },
        ui: function (p) {
            p.append(
                row('Interface size', range('uiscale', 75, 140, 5, function (v) { return v + '%'; })), row('Corner roundness', range('uiradius', 0, 36, 1, function (v) { return v + ' px'; }, 14)),
                el('div', 'wc-h', 'Frosted glass and see-through panels'), row('Frosted glass', toggle('frost'), 'A soft inner glow in the color of each panel outline, a blur behind the panels and a gentle glow on the desk'),
                row('Toolbar solidity', range('uiopacity', 30, 100, 5, function (v) { return v + '%'; }), '100% is solid, lower lets the page show through'), row('Side pane solidity', range('trSide', 20, 100, 5, function (v) { return v + '%'; })),
                row('Status chips solidity', range('trFoot', 20, 100, 5, function (v) { return v + '%'; })), row('Menus and windows solidity', range('trMenu', 40, 100, 5, function (v) { return v + '%'; })), row('Blur behind panels', range('uiblur', 0, 40, 1, function (v) { return v + ' px'; }, 14)), el('div', 'wc-h', 'Interface'),
                row('Interface font', select('uifont', FONTS)), row('Toolbar spacing', seg('density', { compact: 'Tight', 'default': 'Normal', roomy: 'Roomy' })),
                row('Group names in the toolbar', toggle('labels')), row('Status chips', toggle('chips')), row('Side pane', toggle('sidebar')), row('Scrollbars', toggle('scroll')), row('Animations', toggle('motion'))
            );
        },
        focus: function (p) {
            var z = el('button', 'wc-big', 'Start Zen mode'); z.type = 'button'; z.onclick = function () { setZen(true); };
            p.append(el('p', 'wc-note', 'Zen mode hides the toolbar, side pane and chips so only your writing is left. Press Esc to bring them back. Shortcut: Ctrl+Shift+Z.'), z);
            var t = el('button', 'wc-big alt', 'Typewriter column'); t.type = 'button'; t.title = 'Narrow centered column, big serif text, no side pane';
            t.onclick = function () { apply(PRESETS.typewriter); render(); };
            p.append(t, el('p', 'wc-note', 'The Typewriter column is a ready-made preset. More on the Presets tab!'));
        },
        presets: function (p) {
            var g = el('div', 'wc-presets');
            Object.keys(PRESETS).forEach(function (n) { var b = el('button', 'wc-preset', '<b>' + PRESETS[n].name + '</b><span>' + PRESETS[n].about + '</span>'); b.type = 'button'; b.onclick = function () { apply(PRESETS[n]); render(); hint(PRESETS[n].name + ' applied'); }; g.appendChild(b); });
            p.appendChild(g);
            var ex = el('textarea', 'wc-json'); ex.placeholder = 'Settings code: copy it to share, or paste one here and press Import'; ex.value = JSON.stringify(diff());
            var imp = el('button', 'wc-big alt', 'Import'); imp.type = 'button';
            imp.onclick = function () { try { var o = clean(JSON.parse(ex.value || '{}')); cfg = Object.assign({}, DEF, o); css(); save(); render(); hint('Imported'); } catch (e) { hint('That settings code is not valid'); } };
            var rs = el('button', 'wc-big dng', 'Reset everything'); rs.type = 'button'; rs.onclick = function () { cfg = Object.assign({}, DEF); css(); save(); render(); hint('Back to the defaults'); };
            p.append(ex, imp, rs);
        }
    };
    var PRESETS = {
        manuscript: { name: 'Manuscript', about: 'Serif, indented, justified', v: { font: 'Georgia, "Times New Roman", serif', size: 2, lh: 18, indent: 15, justify: true, hyphens: true, para: 0, paper: '#fbf7ee', ink: '#2a2118' } },
        midnight: { name: 'Midnight focus', about: 'Dark page, blue accent', v: { paper: '#161a26', ink: '#d9deef', desk: '#0d1018', hcolor: '#9db4ff', link: '#8aa4ff', caret: '#8aa4ff', sel: '#3a4b8f', accent: '#8aa4ff', shadow: 'strong' } },
        typewriter: { name: 'Typewriter', about: 'Mono, narrow column, calm', v: { font: '"Courier New", Courier, monospace', size: 3, lh: 19, width: 62, pattern: 'none', sidebar: false, chips: false, paper: '#f4efe3', ink: '#2b2b2b', caret: '#c0392b', shadow: 'none' } },
        softpaper: { name: 'Soft paper', about: 'Warm and gentle', v: { paper: '#fffaf0', ink: '#3d352b', desk: '#efe6d4', pattern: 'dots', pradius: 10, shadow: 'soft', accent: '#b9824a', hcolor: '#8a5a2c' } },
        contrast: { name: 'High contrast', about: 'Big, black on white', v: { size: 5, lh: 18, ink: '#000000', paper: '#ffffff', desk: '#d8d8d8', link: '#0033cc', hweight: 900, shadow: 'none', pborder: true, uiscale: 115 } },
        bigcalm: { name: 'Big and calm', about: 'Large text, no clutter', v: { size: 6, lh: 20, para: 10, width: 60, chips: false, sidebar: false, labels: false, motion: false } },
        sunset: { name: 'Sunset desk', about: 'Gradient desk, rounded', v: { grad: 'sunset', pradius: 14, shadow: 'strong', uiradius: 24, uiopacity: 70, uiblur: 24, accent: '#ff8a5c' } },
        frosted: { name: 'Frosted glass', about: 'See-through panels with a glowing edge', v: { frost: true, uiopacity: 60, trSide: 55, trFoot: 55, trMenu: 75, uiblur: 18, uiradius: 22, grad: 'aurora' } },
        graph: { name: 'Graph paper', about: 'Squared desk, tidy UI', v: { pattern: 'paper', desk: '#f3f7fb', paper: '#ffffff', shadow: 'soft', accent: '#3a86c8', uiradius: 8, density: 'compact' } }
    };
    function apply(p) { cfg = Object.assign({}, DEF, clean(p.v)); css(); save(); }
    function render() {
        if (!panel) return;
        var body = panel.querySelector('.wc-body'); body.innerHTML = '';
        [].forEach.call(panel.querySelectorAll('.wc-tab'), function (t) { t.classList.toggle('on', t.dataset.t === tabNow); });
        BUILD[tabNow](body);
    }
    function openPanel() {
        if (panel) return;
        panel = el('aside', 'wc-panel'); panel.setAttribute('role', 'dialog'); panel.setAttribute('aria-label', 'Customize Writeout');
        var head = el('div', 'wc-head'); head.appendChild(el('b', null, 'Customize'));
        var x = el('button', 'wc-x', '✕'); x.type = 'button'; x.title = 'Close'; x.onclick = closePanel; head.appendChild(x);
        var tabs = el('div', 'wc-tabs');
        TABS.forEach(function (t) { var b = el('button', 'wc-tab', t[1]); b.type = 'button'; b.dataset.t = t[0]; b.onclick = function () { tabNow = t[0]; render(); }; tabs.appendChild(b); });
        panel.append(head, tabs, el('div', 'wc-body'));
        document.body.appendChild(panel); render();
        if (btn) btn.classList.add('on');
    }
    function closePanel() {
        if (!panel) return; var p = panel; panel = null; p.classList.add('out'); setTimeout(function () { p.remove(); }, 200);
        if (btn) btn.classList.remove('on');
    }
    function makeButton() {
        btn = el('button', 'wc-btn', '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"><path d="M4 7h10M18 7h2M4 17h2M10 17h10"/><circle cx="16" cy="7" r="2.2"/><circle cx="8" cy="17" r="2.2"/></svg>');
        btn.id = 'wc-btn'; btn.type = 'button'; btn.title = 'Customize Writeout (Ctrl+Shift+,)'; btn.setAttribute('aria-label', 'Customize Writeout');
        btn.onclick = function () { panel ? closePanel() : openPanel(); };
        document.body.appendChild(btn);
    }
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && zen) { e.stopPropagation(); setZen(false); return; }
        if (e.key === 'Escape' && panel && !/^(INPUT|TEXTAREA|SELECT)$/.test((document.activeElement || {}).tagName || '')) { closePanel(); return; }
        if ((e.ctrlKey || e.metaKey) && e.shiftKey && (e.key === ',' || e.key === '<' || e.code === 'Comma')) { e.preventDefault(); panel ? closePanel() : openPanel(); }
        if ((e.ctrlKey || e.metaKey) && e.shiftKey && e.code === 'KeyZ' && !e.altKey) { e.preventDefault(); setZen(!zen); }
    }, true);
    function boot() { makeButton(); css(); setTimeout(css, 1500); var last = document.body.className; new MutationObserver(function () { if (document.body.className !== last) { last = document.body.className; if (cfg.frost || cfg.trSide < 100 || cfg.trFoot < 100 || cfg.trMenu < 100) setTimeout(css, 60); } }).observe(document.body, { attributes: true, attributeFilter: ['class'] }); }
    if (document.body) boot(); else document.addEventListener('DOMContentLoaded', boot);
    window.WriteoutCustom = { open: openPanel, close: closePanel, zen: setZen, get: function () { return Object.assign({}, cfg); } };
})();
