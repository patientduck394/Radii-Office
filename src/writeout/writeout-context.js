/* Writeout right-click menu: a menu in the layout's own colors for the page text. Cut, Copy and Paste, bold, italic and the other marks, links, "Copy as Keydown",
   and Quick Highlights: small gel circles, one for each of your highlighters (Utensils tab), that paint their Keydown style on the selected words with the tool
   animation. Hold Shift while you right-click to get the browser's own menu. */
(function () {
    'use strict';
    var ed = document.getElementById('wysiwyg-canvas');
    if (!ed) return;
    var OS = window.OfficeShell || null, menu = null, saved = null;
    var MAC = /Mac|iPhone|iPad/.test(navigator.platform), MOD = MAC ? '⌘' : 'Ctrl+';
    var el = function (t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; };
    var esc = function (s) { return String(s == null ? '' : s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); };
    var svg = function (d) { return '<svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' + d + '</svg>'; };
    var IC = {
        cut: svg('<circle cx="6" cy="18" r="2.6"/><circle cx="18" cy="18" r="2.6"/><path d="M7.6 16 18 4M16.4 16 6 4"/>'),
        copy: svg('<rect x="9" y="9" width="11" height="11" rx="3"/><path d="M5 15V7a3 3 0 0 1 3-3h8"/>'),
        paste: svg('<rect x="5" y="5" width="14" height="16" rx="3"/><path d="M9 5.5V4h6v1.5"/>'),
        plain: svg('<path d="M5 6h14M5 12h14M5 18h9"/>'),
        all: svg('<rect x="4" y="4" width="16" height="16" rx="4" stroke-dasharray="3 2.6"/>'),
        link: svg('<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>'),
        clear: svg('<path d="M5 19l6-6M13 5l6 6-8 8H8l-3-3z"/>'),
        kd: svg('<path d="m8.5 7.5-4.5 4.5 4.5 4.5M15.5 7.5l4.5 4.5-4.5 4.5"/>'),
        pen: svg('<path d="m4 20 1-4 11-11 3 3L8 19z"/>'),
        x: svg('<path d="M6 6l12 12M18 6 6 18"/>'),
        b: '<b>B</b>', i: '<i>I</i>', u: '<u>U</u>', s: '<s>S</s>'
    };
    function selection() { var s = window.getSelection(); return s && s.rangeCount && ed.contains(s.anchorNode) ? s : null; }
    function restore() { var s = window.getSelection(); if (saved) { s.removeAllRanges(); s.addRange(saved); } ed.focus(); }
    function close() { if (!menu) return; var m = menu; menu = null; document.removeEventListener('mousedown', m._out, true); document.removeEventListener('keydown', m._esc, true); window.removeEventListener('scroll', m._sc, true); window.removeEventListener('resize', close); m.classList.add('out'); setTimeout(function () { m.remove(); }, 130); }
    function toast(t) { try { if (OS) OS.toast(t); } catch (e) { } }
    function after() { try { if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); } catch (e) { } }
    var DO = {
        cut: function () { restore(); document.execCommand('cut'); after(); },
        copy: function () { restore(); document.execCommand('copy'); },
        paste: function () {
            restore();
            if (navigator.clipboard && navigator.clipboard.readText) navigator.clipboard.readText().then(function (t) { restore(); document.execCommand('insertText', false, t); after(); }).catch(function () { toast('The browser did not allow pasting from this menu, press ' + MOD + 'V instead!'); });
            else toast('Press ' + MOD + 'V to paste!');
        },
        plain: function () { DO.paste(); },
        all: function () { ed.focus(); document.execCommand('selectAll'); },
        clear: function () { restore(); document.execCommand('removeFormat'); after(); },
        link: function () {
            restore(); var r = saved ? saved.cloneRange() : null;
            if (OS && OS.prompt) OS.prompt('Link', 'Web address', 'https://', 'Add link').then(function (v) { if (!v) return; var s = window.getSelection(); if (r) { s.removeAllRanges(); s.addRange(r); } ed.focus(); if (s.isCollapsed) document.execCommand('insertHTML', false, '<a href="' + esc(v) + '">' + esc(v) + '</a>'); else document.execCommand('createLink', false, v); after(); });
        },
        kd: function () {
            var s = window.getSelection(); if (!s.rangeCount || s.isCollapsed) return toast('Select some words first!');
            var d = document.createElement('div'); d.appendChild(s.getRangeAt(0).cloneContents());
            var t = ''; try { t = window.kdDoc.htmlToText(d.innerHTML); } catch (e) { t = d.textContent; }
            (navigator.clipboard && navigator.clipboard.writeText ? navigator.clipboard.writeText(t) : Promise.reject()).then(function () { toast('Copied as Keydown!'); }).catch(function () { toast('The browser did not allow copying here!'); });
        },
        utensils: function () { try { if (OS && OS.showTab) OS.showTab('utensils'); } catch (e) { } var t = document.querySelector('.tw-tab[data-tab="utensils"], .tw-tab'); var all = document.querySelectorAll('.tw-tab'); for (var i = 0; i < all.length; i++) if (/Utensils/.test(all[i].textContent)) { all[i].click(); break; } }
    };
    function mark(cmd) { return function () { restore(); document.execCommand(cmd); after(); }; }
    // which circle a highlighter gets, from the class of its Keydown style
    var KINDS = [[/gel-drop-chip|gel-dewdrop/, 'drop'], [/gel-split-chip/, 'split'], [/gel-rim-chip/, 'rim'], [/gel-aerobubble/, 'orb'], [/gel-aerotoast|gel-enamel/, 'toast'], [/gel-amcircle/, 'circled'], [/gel-aeromark/, 'mark'],
        [/gel-jwobble|gel-ring-chip/, 'wobble'], [/mkt-cp|gel-obsidian|gel-ember|gel-visor/, 'dark'], [/gel-aqua/, 'aqua'], [/gel-tide/, 'tide'], [/gel-well/, 'well'], [/gel-glint|gel-pane|gel-chrome/, 'glint'], [/gel-backlit/, 'backlit'], [/gel-prism/, 'prism'],
        [/gel-aero-chip|gel-gem|gel-syrup|gel-slide|gel-gleam|gel-glassbar|gel-glimmer/, 'aero'], [/gel-crescent|gel-cabochon|gel-pearl|gel-sunray/, 'orb'], [/gel-visor|gel-neon|gel-lumen/, 'dark'], [/gel-peppermint|gel-facet/, 'aero'], [/an-hl/, 'select'], [/gel-bubble|gel-chip-/, 'bubble']];
    function circleKind(h) { var c = (h.s && (h.s.cls || '')) || ''; for (var i = 0; i < KINDS.length; i++) if (KINDS[i][0].test(c)) return KINDS[i][1]; return 'bubble'; }
    function open(x, y) {
        close();
        var sel = selection(), hasSel = !!sel && !sel.isCollapsed;
        saved = sel && sel.rangeCount ? sel.getRangeAt(0).cloneRange() : null;
        var m = el('div', 'wc-ctx'); menu = m; m.setAttribute('role', 'menu');
        var WU = window.WriteoutUtensils, hls = WU && WU.list ? WU.list() : [];
        // quick highlights: circles that look like their Keydown style (gel color to white, darker rim) and paint it on the selected words
        if (hasSel && WU && hls.length) {
            var q = el('div', 'wc-q'); q.appendChild(el('span', 'wc-q-h', 'Quick highlights'));
            var row = el('div', 'wc-q-row');
            hls.slice(0, 18).forEach(function (h) {
                var b = el('button', 'wc-dot'); b.type = 'button'; b.title = h.name + '  ' + h.s.syn; b.style.setProperty('--c', h.tint || '#3b82f6');
                // the circle is drawn like its Keydown style: Bubble, Drop, Split, Rim, Aero, Orb, Toast, Dark... (CSS .wc-dot[data-k=...]); the old gel ball is the fallback
                b.setAttribute('data-k', circleKind(h)); b.innerHTML = '<i></i>';
                b.addEventListener('mousedown', function (e) { e.preventDefault(); });
                b.addEventListener('click', function () { var id = h.id; close(); restore(); setTimeout(function () { WU.applyWith(id); }, 30); });
                row.appendChild(b);
            });
            var er = el('button', 'wc-dot er'); er.type = 'button'; er.title = 'Take highlights off'; er.innerHTML = IC.x; er.addEventListener('mousedown', function (e) { e.preventDefault(); });
            er.addEventListener('click', function () { close(); restore(); setTimeout(function () { WU.applyWith('eraser'); }, 30); }); row.appendChild(er);
            q.appendChild(row); m.appendChild(q); m.appendChild(el('div', 'wc-sep'));
        }
        function item(icon, label, key, fn, off) {
            var b = el('button', 'wc-i' + (off ? ' off' : ''), '<span class="wc-ic">' + icon + '</span><span class="wc-l">' + label + '</span>' + (key ? '<kbd>' + key + '</kbd>' : '')); b.type = 'button'; b.disabled = !!off;
            b.addEventListener('mousedown', function (e) { e.preventDefault(); }); b.addEventListener('click', function () { close(); fn(); }); m.appendChild(b); return b;
        }
        item(IC.cut, 'Cut', MOD + 'X', DO.cut, !hasSel); item(IC.copy, 'Copy', MOD + 'C', DO.copy, !hasSel); item(IC.paste, 'Paste', MOD + 'V', DO.paste); item(IC.plain, 'Paste as plain text', MOD + '⇧V', DO.plain);
        m.appendChild(el('div', 'wc-sep'));
        var fr = el('div', 'wc-fmt');
        [['b', 'Bold', 'bold'], ['i', 'Italic', 'italic'], ['u', 'Underline', 'underline'], ['s', 'Strikethrough', 'strikeThrough']].forEach(function (f) {
            var b = el('button', 'wc-f', IC[f[0]]); b.type = 'button'; b.title = f[1]; b.addEventListener('mousedown', function (e) { e.preventDefault(); }); b.addEventListener('click', function () { close(); mark(f[2])(); }); fr.appendChild(b);
        });
        m.appendChild(fr); m.appendChild(el('div', 'wc-sep'));
        item(IC.link, 'Add a link...', '', DO.link); item(IC.clear, 'Clear formatting', '', DO.clear, !hasSel); item(IC.kd, 'Copy as Keydown', '', DO.kd, !hasSel); item(IC.all, 'Select all', MOD + 'A', DO.all);
        item(IC.pen, 'Utensils...', '', DO.utensils);
        document.body.appendChild(m);
        var r = m.getBoundingClientRect();
        m.style.left = Math.max(8, Math.min(x, innerWidth - r.width - 8)) + 'px'; m.style.top = Math.max(8, Math.min(y, innerHeight - r.height - 8)) + 'px';
        m._out = function (e) { if (!m.contains(e.target)) close(); }; m._esc = function (e) { if (e.key === 'Escape') { e.stopPropagation(); close(); } }; m._sc = function (e) { if (!m.contains(e.target)) close(); };
        document.addEventListener('mousedown', m._out, true); document.addEventListener('keydown', m._esc, true); window.addEventListener('scroll', m._sc, true); window.addEventListener('resize', close);
    }
    document.addEventListener('contextmenu', function (e) {
        if (e.shiftKey || !ed.contains(e.target)) return;
        if (e.target.closest && e.target.closest('textarea, input, .wo-fn-ref')) return;
        if (document.querySelector('textarea[aria-label="Page source (Keydown text)"]') && document.querySelector('textarea[aria-label="Page source (Keydown text)"]').offsetParent) return;
        e.preventDefault(); open(e.clientX, e.clientY);
    });
    window.WriteoutContext = { open: open, close: close };
})();
