/* Pally Camera (Unlicense / CC0): move around the workspace freely. Hold Space and drag (or drag with the middle button) to pan anywhere, scroll or use two fingers to pan,
   Ctrl or Command with the wheel zooms toward the pointer. Things can sit outside the page, and the page is clipped only in the picture you download. */
(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };
  var sc = $('scroll'); if (!sc) return;
  var space = false, pan = null;
  function typing(t) { return t && (/^(INPUT|TEXTAREA|SELECT)$/.test(t.tagName) || t.isContentEditable); }
  function cam() { var m = /translate\(([-\d.]+)px,\s*([-\d.]+)px\)\s*scale\(([-\d.]+)\)/.exec($('page').style.transform || ''); return m ? { pad: +m[1], z: +m[3] } : { pad: 2400, z: 1 }; }
  document.addEventListener('keydown', function (e) { if (e.code === 'Space' && !typing(e.target) && !e.repeat) { space = true; document.body.classList.add('spacepan'); e.preventDefault(); } });
  document.addEventListener('keyup', function (e) { if (e.code === 'Space') { space = false; document.body.classList.remove('spacepan'); } });
  window.addEventListener('blur', function () { space = false; document.body.classList.remove('spacepan'); });
  sc.addEventListener('pointerdown', function (e) {
    if (!(space || e.button === 1)) return; e.preventDefault(); e.stopPropagation(); pan = { x: e.clientX, y: e.clientY, l: sc.scrollLeft, t: sc.scrollTop }; sc.setPointerCapture(e.pointerId); document.body.classList.add('panning');
    sc.onpointermove = function (m) { if (pan) { sc.scrollLeft = pan.l - (m.clientX - pan.x); sc.scrollTop = pan.t - (m.clientY - pan.y); } };
    sc.onpointerup = function () { pan = null; sc.onpointermove = null; sc.onpointerup = null; document.body.classList.remove('panning'); };
  }, true);
  // zoom toward the pointer
  sc.addEventListener('wheel', function (e) {
    if (!(e.ctrlKey || e.metaKey)) return; e.preventDefault(); e.stopImmediatePropagation();
    var r = sc.getBoundingClientRect(), c = cam(), sx = e.clientX - r.left + sc.scrollLeft, sy = e.clientY - r.top + sc.scrollTop, px = (sx - c.pad) / c.z, py = (sy - c.pad) / c.z;
    var z = $('zoom'); if (!z) return; var fac = e.deltaY < 0 ? 1.08 : 1 / 1.08; if (window.Palette && Palette.setZoom) Palette.setZoom(c.z * fac); else { var next = Math.max(1, Math.min(400, Math.round(c.z * 100 * fac))); z.value = next; z.dispatchEvent(new Event('input', { bubbles: true })); }
    var c2 = cam(); sc.scrollLeft = c2.pad + px * c2.z - (e.clientX - r.left); sc.scrollTop = c2.pad + py * c2.z - (e.clientY - r.top);
  }, { capture: true, passive: false });
})();
