/* Pally Pro: the Figma-style tools. Auto layout, same size, components with instances, color styles, an Inspect panel with copy-able CSS, and Send to Flowbin.
   It sits on top of window.Palette (the data is plain: doc.pages[doc.cur].els). Uncopyright. */
(function () {
  'use strict';
  var P = window.Palette; if (!P) return;
  var $ = function (id) { return document.getElementById(id); };
  function el(t, c, h) { var e = document.createElement(t); if (c) e.className = c; if (h != null) e.innerHTML = h; return e; }
  function uid() { return 'f' + Math.random().toString(36).slice(2, 9); }
  function doc() { return P.doc(); }
  function pg() { var d = doc(); return d.pages[d.cur]; }
  function sels() { var ids = P.sel(); return pg().els.filter(function (e) { return ids.indexOf(e.id) >= 0; }); }
  function toast(m) { var t = el('div', 'toast', m); document.body.appendChild(t); setTimeout(function () { t.remove(); }, 2400); }
  function done() { P.drawPage(); P.select(sels().map(function (e) { return e.id; })); P.commit(); }
  function bbox(l) { var x1 = 1e9, y1 = 1e9, x2 = -1e9, y2 = -1e9; l.forEach(function (e) { x1 = Math.min(x1, e.x); y1 = Math.min(y1, e.y); x2 = Math.max(x2, e.x + e.w); y2 = Math.max(y2, e.y + e.h); }); return { x: x1, y: y1, w: x2 - x1, h: y2 - y1 }; }

  /* ---------- Auto layout: stack the picked things in a row or a column ---------- */
  function autoLayout(dir, gap, align) {
    var l = sels(); if (l.length < 2) { toast('Pick two or more things for Auto layout!'); return; }
    var b = bbox(l), pos = b[dir === 'row' ? 'x' : 'y'];
    l.sort(function (a, c) { return dir === 'row' ? a.x - c.x : a.y - c.y; });
    l.forEach(function (e) {
      if (dir === 'row') { e.x = Math.round(pos); pos += e.w + gap; if (align === 'start') e.y = b.y; else if (align === 'end') e.y = b.y + b.h - e.h; else e.y = Math.round(b.y + (b.h - e.h) / 2); }
      else { e.y = Math.round(pos); pos += e.h + gap; if (align === 'start') e.x = b.x; else if (align === 'end') e.x = b.x + b.w - e.w; else e.x = Math.round(b.x + (b.w - e.w) / 2); }
    });
    done(); toast('Laid out in a ' + dir + '!');
  }
  function same(what) {
    var l = sels(); if (l.length < 2) { toast('Pick two or more things!'); return; }
    var f = l[0]; l.forEach(function (e) { if (what !== 'h') e.w = f.w; if (what !== 'w') e.h = f.h; }); done();
  }
  function tidy() {
    var l = sels(); if (l.length < 3) { toast('Pick three or more things to tidy up!'); return; }
    var b = bbox(l), wide = b.w >= b.h; autoLayout(wide ? 'row' : 'column', Math.round(Math.max(0, ((wide ? b.w : b.h) - l.reduce(function (s, e) { return s + (wide ? e.w : e.h); }, 0)) / (l.length - 1))), 'center');
  }

  /* ---------- Components: one main copy, many instances that follow it ---------- */
  function comps() { var d = doc(); d.components = d.components || {}; return d.components; }
  function copyOf(e) { return JSON.parse(JSON.stringify(e)); }
  function makeComponent() {
    var l = sels(); if (!l.length) { toast('Pick something to turn into a component!'); return; }
    var b = bbox(l), id = uid(), name = 'Component ' + (Object.keys(comps()).length + 1), g = uid();
    comps()[id] = { name: name, w: b.w, h: b.h, els: l.map(function (e) { var c = copyOf(e); c.x -= b.x; c.y -= b.y; delete c.id; delete c.g; return c; }) };
    l.forEach(function (e) { e.cmp = id; e.cmpMain = 1; e.g = g; }); done(); toast(name + ' is a component now! Add copies from the Components list!');
  }
  function place(id, at) {
    var c = comps()[id]; if (!c) return; var g = uid(), made = [];
    c.els.forEach(function (s) { var e = copyOf(s); e.id = 'e' + uid(); e.x += at.x; e.y += at.y; e.cmp = id; e.g = g; pg().els.push(e); made.push(e.id); });
    P.drawPage(); P.select(made); P.commit();
  }
  function updateInstances() {
    var l = sels().filter(function (e) { return e.cmpMain; }); if (!l.length) { toast('Pick the main component first!'); return; }
    var id = l[0].cmp, b = bbox(pg().els.filter(function (e) { return e.cmp === id && e.cmpMain; })), c = comps()[id];
    c.w = b.w; c.h = b.h; c.els = pg().els.filter(function (e) { return e.cmp === id && e.cmpMain; }).map(function (e) { var k = copyOf(e); k.x -= b.x; k.y -= b.y; delete k.id; delete k.g; delete k.cmpMain; return k; });
    // every instance: find its group, move to the origin of its first thing, rebuild
    var groups = {}; pg().els.forEach(function (e) { if (e.cmp === id && !e.cmpMain && e.g) (groups[e.g] = groups[e.g] || []).push(e); });
    var n = 0; Object.keys(groups).forEach(function (g) { var o = bbox(groups[g]); pg().els = pg().els.filter(function (e) { return e.g !== g; }); c.els.forEach(function (s) { var e = copyOf(s); e.id = 'e' + uid(); e.x += o.x; e.y += o.y; e.cmp = id; e.g = g; pg().els.push(e); }); n++; });
    P.drawPage(); P.commit(); toast('Updated ' + n + ' ' + (n === 1 ? 'copy' : 'copies') + '!');
  }

  /* ---------- Color styles ---------- */
  function styles() { var d = doc(); d.colorStyles = d.colorStyles || []; return d.colorStyles; }
  function applyStyle(c) { sels().forEach(function (e) { if (e.type === 'text') e.color = c; else if (e.type === 'shape') e.fill = c; }); done(); }
  function addStyleFromSel() { var e = sels()[0]; var c = e && (e.type === 'text' ? e.color : e.fill); if (typeof c !== 'string') { toast('Pick something with one plain color first!'); return false; } if (styles().indexOf(c) < 0) styles().push(c); return true; }

  /* ---------- Inspect (Dev mode): the picked thing as CSS ---------- */
  function cssOf(e) {
    var o = ['width: ' + Math.round(e.w) + 'px;', 'height: ' + Math.round(e.h) + 'px;', 'left: ' + Math.round(e.x) + 'px;', 'top: ' + Math.round(e.y) + 'px;'];
    if (e.rot) o.push('transform: rotate(' + Math.round(e.rot) + 'deg);'); if (e.opacity != null && e.opacity !== 1) o.push('opacity: ' + e.opacity + ';'); if (e.radius) o.push('border-radius: ' + e.radius + 'px;');
    var f = e.type === 'text' ? e.color : e.fill;
    if (typeof f === 'string') o.push((e.type === 'text' ? 'color: ' : 'background: ') + f + ';'); else if (f && f.c1) o.push('background: ' + PL.cssGrad(f, e.w, e.h) + ';');
    if (e.type === 'text') { o.push('font-family: ' + (e.font || 'Inter') + ';'); o.push('font-size: ' + Math.round(e.size || 16) + 'px;'); if (e.bold) o.push('font-weight: 700;'); if (e.align) o.push('text-align: ' + e.align + ';'); }
    if (e.sw && e.stroke) o.push('border: ' + e.sw + 'px solid ' + e.stroke + ';');
    return o.join('\n');
  }

  /* ---------- Send to Flowbin: a picture of the page goes into a new Flowbin page ---------- */
  function toFlowbin(all) {
    var d = doc(), scale = 1, imgs = [], idxs = all ? d.pages.map(function (_, i) { return i; }) : [d.cur];
    var chain = Promise.resolve();
    idxs.forEach(function (i) { chain = chain.then(function () { return window.PL.renderPage(d.pages[i], scale, function (k) { return P.IMG()[k]; }); }).then(function (cv) { var c2 = document.createElement('canvas'); var k = Math.min(1, 1100 / cv.width); c2.width = Math.round(cv.width * k); c2.height = Math.round(cv.height * k); c2.getContext('2d').drawImage(cv, 0, 0, c2.width, c2.height); imgs.push(c2.toDataURL('image/webp', 0.86)); }); });
    chain.then(function () {
      var body = '# ' + (d.name || 'Pally design') + '\n\nMade in Pally.\n\n' + imgs.map(function (u, i) { return '![' + (d.name || 'design') + (imgs.length > 1 ? ' ' + (i + 1) : '') + '](' + u + ')'; }).join('\n\n') + '\n';
      var item = { title: d.name || 'Pally design', body: body, at: Date.now() };
      if (location.hostname === 'pally.radii-office.com') {   // another address: hand it over with a message once Flowbin says it is ready
        var w = window.open('https://flowbin.radii-office.com/app.html?from=pally', '_blank'); if (!w) { toast('Allow pop-ups to open Flowbin!'); return; }
        var h = function (ev) { if (ev.origin !== 'https://flowbin.radii-office.com' || !ev.data || ev.data.t !== 'flowbin-ready') return; window.removeEventListener('message', h); w.postMessage({ t: 'pally-design', item: item }, 'https://flowbin.radii-office.com'); toast('Sent to Flowbin!'); };
        window.addEventListener('message', h); setTimeout(function () { window.removeEventListener('message', h); }, 60000); return;
      }
      try { var q = JSON.parse(localStorage.getItem('pally_to_flowbin') || '[]'); q.push(item); localStorage.setItem('pally_to_flowbin', JSON.stringify(q.slice(-5))); } catch (e) { toast('The browser would not hold the picture!'); return; }
      toast('Sent! Opening Flowbin...'); setTimeout(function () { window.open('../flowbin/app.html?from=pally', '_blank'); }, 500);
    });
  }

  /* ---------- the dock ---------- */
  var dock = el('div', 'pro-dock'); dock.setAttribute('role', 'toolbar'); var reg = [];
  var ICO = {
    auto: '<path d="M4 6h16M4 12h10M4 18h16"/>', comp: '<path d="M12 3l4 4-4 4-4-4zM12 13l4 4-4 4-4-4zM3 12l4-4M21 12l-4-4"/>', style: '<circle cx="12" cy="12" r="8"/><path d="M12 4v16"/>', code: '<path d="M8 8l-4 4 4 4M16 8l4 4-4 4M13 6l-2 12"/>', flow: '<path d="M4 5h16v14H4zM8 9h8M8 13h5"/>'
  };
  function btn(ic, label, fn) { var b = el('button', 'pro-b', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">' + ICO[ic] + '</svg><span>' + label + '</span>'); b.type = 'button'; b.title = label; b.setAttribute('aria-label', label); b.addEventListener('click', function (e) { e.stopPropagation(); fn(b); }); dock.appendChild(b); reg.push({ label: label, fn: fn }); return b; }
  var pop = null;
  function closePop() { if (pop) { var p = pop; pop = null; p.classList.add('out'); setTimeout(function () { p.remove(); }, 160); } }
  function open(anchor, html, wire) {
    closePop(); var p = el('div', 'pro-pop', html); document.body.appendChild(p); var r = anchor.getBoundingClientRect(), pr = p.getBoundingClientRect();
    if (anchor.closest && anchor.closest('#rail')) { p.style.left = (r.right + 12) + 'px'; p.style.transformOrigin = 'left center'; pop = p; if (wire) wire(p);
      /* the popup is placed after its content is in (and again whenever the content grows), so it always sits fully on the screen */
      var fit = function () { if (!p.isConnected) return; var h = p.offsetHeight; p.style.top = Math.max(10, Math.min(innerHeight - h - 10, r.top - 6)) + 'px'; }; fit(); if (window.ResizeObserver) { var ro = new ResizeObserver(fit); ro.observe(p); } setTimeout(function () { document.addEventListener('pointerdown', function h(e) { if (pop && !pop.contains(e.target) && !(e.target.closest && e.target.closest('#rail'))) { closePop(); } if (!pop) document.removeEventListener('pointerdown', h, true); }, true); }, 0); return; }
    p.style.left = Math.max(10, Math.min(innerWidth - pr.width - 10, r.left + r.width / 2 - pr.width / 2)) + 'px'; if (r.top > innerHeight * 0.55) { p.style.top = Math.max(10, r.top - pr.height - 12) + 'px'; p.style.transformOrigin = 'bottom center'; } else p.style.top = (r.bottom + 10) + 'px'; pop = p; if (wire) wire(p);
    setTimeout(function () { document.addEventListener('pointerdown', function h(e) { if (pop && !pop.contains(e.target) && !dock.contains(e.target)) { closePop(); } if (!pop) document.removeEventListener('pointerdown', h, true); }, true); }, 0);
  }
  btn('auto', 'Auto layout', function (a) {
    open(a, '<h5>Auto layout</h5><div class="pro-seg" data-k="dir"><button class="on" data-v="row">Row</button><button data-v="column">Column</button></div><label>Gap <input type="number" value="16" min="0" id="pg"></label><div class="pro-seg" data-k="al"><button data-v="start">Start</button><button class="on" data-v="center">Center</button><button data-v="end">End</button></div><button class="pro-go" id="pgo">Apply</button><div class="pro-row"><button id="psw">Same width</button><button id="psh">Same height</button><button id="ptd">Tidy up</button></div>', function (p) {
      p.querySelectorAll('.pro-seg').forEach(function (s) { s.addEventListener('click', function (e) { var b = e.target.closest('button'); if (!b) return; s.querySelectorAll('button').forEach(function (x) { x.classList.toggle('on', x === b); }); }); });
      var v = function (k) { return p.querySelector('[data-k=' + k + '] .on').dataset.v; };
      p.querySelector('#pgo').onclick = function () { autoLayout(v('dir'), +p.querySelector('#pg').value || 0, v('al')); closePop(); }; p.querySelector('#psw').onclick = function () { same('w'); }; p.querySelector('#psh').onclick = function () { same('h'); }; p.querySelector('#ptd').onclick = function () { tidy(); closePop(); };
    });
  });
  btn('comp', 'Components', function (a) {
    var c = comps(), ks = Object.keys(c);
    open(a, '<h5>Components</h5><div class="pro-row"><button id="pmk" class="pro-go">Create from selection</button><button id="pup">Update copies</button></div>' + (ks.length ? '<div class="pro-list">' + ks.map(function (k) { return '<button data-c="' + k + '"><i></i>' + c[k].name.replace(/</g, '&lt;') + '<small>' + Math.round(c[k].w) + ' x ' + Math.round(c[k].h) + '</small></button>'; }).join('') + '</div>' : '<p class="pro-none">Pick things, then press Create. Every copy you add follows the main one when you press Update copies!</p>'), function (p) {
      p.querySelector('#pmk').onclick = function () { makeComponent(); closePop(); }; p.querySelector('#pup').onclick = function () { updateInstances(); closePop(); };
      p.querySelectorAll('[data-c]').forEach(function (b) { b.onclick = function () { var d = doc(), pgz = pg(); place(b.dataset.c, { x: Math.round(pgz.w / 2 - comps()[b.dataset.c].w / 2), y: Math.round(pgz.h / 2 - comps()[b.dataset.c].h / 2) }); closePop(); }; });
    });
  });
  btn('style', 'Styles', function (a) {
    function draw(p) { p.innerHTML = '<h5>Color styles</h5><div class="pro-sw">' + styles().map(function (c, i) { return '<button data-i="' + i + '" title="' + c + '" style="--c:' + c + '"></button>'; }).join('') + '<button class="add" title="Save the picked color">+</button></div><p class="pro-none">Press a swatch to paint the picked things. Right-click a swatch to remove it!</p>'; p.querySelector('.add').onclick = function () { if (addStyleFromSel()) draw(p); }; p.querySelectorAll('[data-i]').forEach(function (b) { b.onclick = function () { applyStyle(styles()[+b.dataset.i]); }; b.oncontextmenu = function (e) { e.preventDefault(); styles().splice(+b.dataset.i, 1); P.commit(); draw(p); }; }); }
    open(a, '', draw);
  });
  btn('code', 'Inspect', function (a) {
    var e = sels()[0]; if (!e) { toast('Pick something to inspect!'); return; }
    var css = cssOf(e);
    open(a, '<h5>Inspect <small>' + e.type + '</small></h5><pre>' + css.replace(/</g, '&lt;') + '</pre><button class="pro-go" id="pcp">Copy CSS</button>', function (p) { p.querySelector('#pcp').onclick = function () { (navigator.clipboard ? navigator.clipboard.writeText(css) : Promise.reject()).then(function () { toast('Copied the CSS!'); }, function () { toast('The browser did not allow copying!'); }); }; });
  });
  btn('flow', 'Flowbin', function (a) {
    open(a, '<h5>Flowbin</h5><p class="pro-none">Put a picture of your design on a new Flowbin page, ready for notes, tasks and sharing!</p><div class="pro-row"><button class="pro-go" id="pf1">This page</button><button id="pf2">All pages</button></div>', function (p) { p.querySelector('#pf1').onclick = function () { closePop(); toFlowbin(false); }; p.querySelector('#pf2').onclick = function () { closePop(); toFlowbin(true); }; });
  });
  var host = $('work'); if (host) host.appendChild(dock);
  document.addEventListener('keydown', function (e) { var t = e.target; if (t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable)) return; if ((e.ctrlKey || e.metaKey) && e.altKey && e.key.toLowerCase() === 'k') { e.preventDefault(); makeComponent(); } if ((e.ctrlKey || e.metaKey) && e.shiftKey && e.key.toLowerCase() === 'a') { e.preventDefault(); autoLayout('row', 16, 'center'); } });
  window.PallyPro = { place: place, comps: comps, reg: reg, btn: btn, open: open, closePop: closePop, sels: sels, done: done, toast: toast, el: el, uid: uid, bbox: bbox, autoLayout: autoLayout, makeComponent: makeComponent, cssOf: cssOf, toFlowbin: toFlowbin };
})();
