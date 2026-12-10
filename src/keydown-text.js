/* Keydown text for canvas apps (Pally and Vida) (Unlicense).
   Loads the real Keydown engine the first time a text uses it (it is big, so nothing loads until then), turns Keydown into HTML,
   and draws that HTML into a picture so canvases and exports can use it.
     KDText.ready()                       -> a promise; the engine is loaded when it resolves
     KDText.html(text)                    -> Keydown as HTML (after ready)
     KDText.raster(text, opts)            -> a promise of { canvas, w, h }; opts: { w (0 = as wide as the text needs), size, color, font, bold, italic, align, lh, scale }
     KDText.cached(text, opts)            -> the picture if it is already made (and starts making it if not) */
(function () {
  'use strict';
  var KT = window.KDText = { ENGINE: (/^(radii-office\.com|www\.radii-office\.com|radii-office\.pages\.dev|localhost|127\.0\.0\.1)$/.test(location.hostname) ? '' : 'https://radii-office.com') + '/waterflow/keydown-engine.js' }, loading = null, cache = new Map(), pending = new Map(), subs = [];
  KT.onReady = function (fn) { subs.push(fn); };
  KT.ready = function () {
    if (window.Keydown && window.Keydown.render) return Promise.resolve();
    if (!loading) loading = new Promise(function (ok, no) { var s = document.createElement('script'); s.src = KT.ENGINE; s.onload = function () { try { if (window.Keydown.injectStyles) window.Keydown.injectStyles(); } catch (e) { } ok(); }; s.onerror = function () { loading = null; no(new Error('Keydown could not be loaded')); }; document.head.appendChild(s); });
    return loading;
  };
  KT.html = function (text) { try { return window.Keydown.render(String(text == null ? '' : text)); } catch (e) { return String(text).replace(/[&<>]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]; }); } };
  function styleOf(o) {
    var col = typeof o.color === 'object' && o.color ? o.color.c1 : o.color;
    return 'margin:0;padding:0;box-sizing:border-box;' + (o.w ? 'width:' + o.w + 'px;' : 'width:max-content;max-width:1400px;') + 'font:' + (o.italic ? 'italic ' : '') + (o.bold ? '700 ' : '400 ') + o.size + 'px/' + (o.lh || 1.2) + ' ' + (o.font || 'sans-serif') + ';color:' + (col || '#000') + ';text-align:' + (o.align || 'left') + ';white-space:pre-wrap;overflow-wrap:break-word;';
  }
  function css() { var s = document.getElementById('keydown-js-styles'); return s ? s.textContent : ''; }
  KT.key = function (text, o) { return JSON.stringify([text, o.w || 0, o.size, typeof o.color === 'object' ? o.color && o.color.c1 : o.color, o.font, !!o.bold, !!o.italic, o.align, o.lh || 1.2]); };
  KT.raster = function (text, o) {
    var key = KT.key(text, o); if (cache.has(key)) return Promise.resolve(cache.get(key)); if (pending.has(key)) return pending.get(key);
    var p = KT.ready().then(function () {
      var html = KT.html(text), host = document.createElement('div'); host.style.cssText = 'position:fixed;left:-99999px;top:0;visibility:hidden;' + styleOf(o); host.innerHTML = html; document.body.appendChild(host);
      var w = Math.max(10, Math.ceil(host.getBoundingClientRect().width)), h = Math.max(10, Math.ceil(host.scrollHeight)); host.remove();
      var sc = Math.min(o.scale || 2, 4000 / Math.max(w, h)), svg = '<svg xmlns="http://www.w3.org/2000/svg" width="' + w + '" height="' + h + '"><foreignObject x="0" y="0" width="' + w + '" height="' + h + '"><div xmlns="http://www.w3.org/1999/xhtml" style="' + styleOf(Object.assign({}, o, { w: w })).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;') + '"><style>' + css().replace(/<\/style/gi, '<\\/style') + '</style>' + html.replace(/&nbsp;/g, '&#160;') + '</div></foreignObject></svg>';
      return new Promise(function (ok, no) {
        var img = new Image(); img.onload = function () { var c = document.createElement('canvas'); c.width = Math.ceil(w * sc); c.height = Math.ceil(h * sc); c.getContext('2d').drawImage(img, 0, 0, c.width, c.height); var r = { canvas: c, w: w, h: h }; cache.set(key, r); if (cache.size > 80) cache.delete(cache.keys().next().value); ok(r); };
        img.onerror = function () { no(new Error('Keydown text could not be drawn')); }; img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
      });
    }).finally(function () { pending.delete(key); });
    pending.set(key, p); return p;
  };
  KT.cached = function (text, o) { var key = KT.key(text, o), r = cache.get(key); if (r) return r; if (!pending.has(key)) KT.raster(text, o).then(function () { subs.forEach(function (f) { try { f(); } catch (e) { } }); }, function (e) { if (window.console) console.warn('Keydown text:', e && e.message); }); return null; };
})();
