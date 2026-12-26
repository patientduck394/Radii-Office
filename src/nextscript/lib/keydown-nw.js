/* Keydown in Nextweb. The real Keydown engine (Keydown.js, loaded only when a page first needs it, because it is big) turns Keydown text into
   formatted pages, and this file makes that safe and adds custom styles:

   NWKd.render(text, styles) -> a clean piece of page, or null while the engine is still loading
   NWKd.ready(fn)            -> runs fn when the engine has loaded
   NWKd.sanitize(html)       -> only known tags, attributes and styles survive: no scripts, no handlers, no outside loads

   Custom styles are a LIST of { opener, closer, cls }. Text between an opener and a closer gets the class "u-<cls>", which your NWSS styles with
   ".cls:". They are applied before Keydown reads the text (so they win over built-in tags), never inside code, and longer openers go first.
   Keydown's own "@style" tags keep working too, because they are just part of Keydown. Uncopyright. */
(function () {
  'use strict';
  var NWKd = window.NWKd = {};
  var state = 'idle', waiting = [];
  NWKd.available = function () { return !!(window.Keydown && window.Keydown.render); };
  NWKd.ready = function (cb) {
    if (NWKd.available()) { cb(); return true; }
    waiting.push(cb);
    if (state === 'idle') {
      state = 'loading'; var s = document.createElement('script'); s.src = 'https://radii-office.com/Keydown.js?v=20261226u'; s.async = true;
      s.onload = function () { state = NWKd.available() ? 'ready' : 'failed'; waiting.splice(0).forEach(function (f) { try { f(); } catch (e) { /* none */ } }); };
      s.onerror = function () { state = 'failed'; };
      document.head.appendChild(s);
    }
    return false;
  };
  NWKd.failed = function () { return state === 'failed'; };

  // ----- custom styles -----
  var CLS = /^[A-Za-z0-9_-]{1,30}$/;
  NWKd.cleanStyle = function (s) {   // one { opener, closer, cls }, checked, or null
    if (!s || typeof s !== 'object') return null;
    var open = String(s.opener == null ? '' : s.opener), close = String(s.closer == null || s.closer === '' ? open : s.closer), cls = String(s.cls == null ? s['class'] : s.cls);
    if (!open || open.length > 12 || close.length > 12 || /[\n\r-]/.test(open + close) || !/\S/.test(open) || !CLS.test(cls)) return null;
    return { opener: open, closer: close, cls: cls.toLowerCase() };
  };
  var rx = function (s) { return s.replace(/[.*+?^${}()|[\]\\\/-]/g, '\\$&'); };
  function applyCustom(text, styles) {
    var keep = [];
    var t = text.replace(/```[\s\S]*?```|`[^`\n]*`/g, function (m) { keep.push(m); return '' + (keep.length - 1) + ''; });
    styles.map(function (s, i) { return { s: s, i: i }; }).sort(function (a, b) { return b.s.opener.length - a.s.opener.length; }).forEach(function (x) {
      var re = new RegExp(rx(x.s.opener) + '([^\\n]+?)' + rx(x.s.closer), 'g');
      t = t.replace(re, function (m, inner) { return '' + x.i + '' + inner + ''; });
    });
    return t.replace(/(\d+)/g, function (m, i) { return keep[+i]; });
  }
  function marksToSpans(html, styles) {
    html = html.replace(/<[^>]*>/g, function (tag) { return tag.replace(/\d+|/g, ''); });   // never inside a tag
    return html.replace(/(\d+)/g, function (m, i) { return styles[+i] ? '<span class="u-' + styles[+i].cls + '">' : ''; }).replace(//g, '</span>');
  }

  // ----- the sanitizer -----
  var HTML = 'a abbr b blockquote br caption cite code col colgroup dd del details div dl dt em figcaption figure h1 h2 h3 h4 h5 h6 hr i img ins kbd li mark ol p pre q s samp small span strike strong sub summary sup table tbody td tfoot th thead time tr u ul var wbr'.split(' ');
  var SVG = 'svg g path circle ellipse line polyline polygon rect defs lineargradient radialgradient stop clippath mask text tspan title desc filter fegaussianblur feoffset feflood fecomposite femerge femergenode feblend fecolormatrix'.split(' ');
  var ALLOW = {}; HTML.concat(SVG).forEach(function (t) { ALLOW[t] = 1; });
  var DROP = { script: 1, style: 1, iframe: 1, frame: 1, object: 1, embed: 1, link: 1, meta: 1, base: 1, form: 1, input: 1, button: 1, textarea: 1, select: 1, option: 1, noscript: 1, template: 1, audio: 1, video: 1, source: 1, canvas: 1, applet: 1, foreignobject: 1, use: 1, image: 1, animate: 1, set: 1, animatetransform: 1 };
  var PLAIN = /^(class|title|lang|dir|alt|colspan|rowspan|align|open|start|datetime|role|spellcheck|width|height|viewbox|d|fill|stroke|stroke-width|stroke-linecap|stroke-linejoin|stroke-dasharray|opacity|fill-opacity|stroke-opacity|fill-rule|cx|cy|r|rx|ry|x|y|x1|y1|x2|y2|points|transform|offset|stop-color|stop-opacity|gradientunits|gradienttransform|clip-path|mask|filter|stddeviation|dx|dy|in|in2|result|mode|operator|flood-color|flood-opacity|values|type|font-size|font-weight|text-anchor|dominant-baseline|preserveaspectratio|xmlns|id)$/;
  function cleanStyle(v) {
    return String(v).split(';').filter(function (d) {
      d = d.toLowerCase(); if (!d.trim()) return false;
      if (/url\s*\(|expression|javascript:|behavior|binding|@import|\\/.test(d)) return false;
      if (/position\s*:\s*(fixed|sticky)/.test(d)) return false;
      var z = /z-index\s*:\s*(-?\d+)/.exec(d); if (z && Math.abs(+z[1]) > 100) return false;
      return true;
    }).join(';');
  }
  function walk(node) {
    Array.prototype.slice.call(node.childNodes).forEach(function (c) {
      if (c.nodeType === 3) return;
      if (c.nodeType !== 1) { node.removeChild(c); return; }
      var tag = c.localName.toLowerCase();
      if (DROP[tag]) { node.removeChild(c); return; }
      walk(c);
      if (!ALLOW[tag]) { while (c.firstChild) node.insertBefore(c.firstChild, c); node.removeChild(c); return; }
      Array.prototype.slice.call(c.attributes).forEach(function (a) {
        var n = a.name.toLowerCase(), v = a.value;
        if (n === 'style') { var st = cleanStyle(v); if (st) c.setAttribute('style', st); else c.removeAttribute('style'); return; }
        if (n === 'href' && tag === 'a') { if (!/^(https?:|mailto:|nextweb:|#)/i.test(v.trim())) c.removeAttribute('href'); return; }
        if (n === 'src' && tag === 'img') { if (!/^(https:\/\/|data:image\/(png|jpe?g|gif|webp);base64,)/i.test(v.trim())) c.removeAttribute('src'); return; }
        if (n === 'target' || n === 'rel') return;
        if (/^(data|aria)-[\w-]+$/.test(n)) return;
        if (PLAIN.test(n)) { if (/url\s*\(/i.test(v) && !/^url\(#[\w-]+\)$/.test(v.trim())) c.removeAttribute(a.name); if (/javascript:/i.test(v)) c.removeAttribute(a.name); return; }
        c.removeAttribute(a.name);
      });
      if (tag === 'a') { if (c.hasAttribute('href') && !/^(#|nextweb:)/i.test(c.getAttribute('href'))) { c.setAttribute('target', '_blank'); c.setAttribute('rel', 'noopener noreferrer'); } else { c.removeAttribute('target'); c.removeAttribute('rel'); } }
      if (tag === 'img') { c.setAttribute('loading', 'lazy'); c.setAttribute('referrerpolicy', 'no-referrer'); }
    });
  }
  NWKd.sanitize = function (html) {
    var doc = new DOMParser().parseFromString('<body>' + html, 'text/html'), frag = document.createDocumentFragment();
    walk(doc.body);
    while (doc.body.firstChild) frag.appendChild(document.importNode(doc.body.firstChild, true)) && doc.body.removeChild(doc.body.firstChild);
    return frag;
  };

  // ----- rendering (with a little cache, because pages are drawn again and again) -----
  var cache = {}, cacheN = 0;
  NWKd.render = function (text, styles) {
    if (!NWKd.available()) return null;
    text = String(text == null ? '' : text); styles = (styles || []).map(NWKd.cleanStyle).filter(Boolean);
    var key = text + '\u0000' + JSON.stringify(styles), hit = cache[key];
    if (!hit) {
      var html;
      try { html = window.Keydown.render(applyCustom(text, styles)); } catch (e) { html = null; }
      if (html == null) { hit = document.createDocumentFragment(); var pp = document.createElement('p'); pp.textContent = text; hit.appendChild(pp); }
      else hit = NWKd.sanitize(marksToSpans(String(html), styles));
      if (cacheN++ > 300) { cache = {}; cacheN = 0; }
      cache[key] = hit;
    }
    var out = hit.cloneNode(true);
    // {import int} at the start turns on Keydown modules (interactive text and blocks); the clone is given life after it is copied, because copies lose their click handlers
    if (window.KeydownNext && /\{import\s/.test(text)) {
      try {
        window.KeydownNext.strict = true;
        var box = document.createElement('div'); box.appendChild(out); window.KeydownNext.restore(box); window.KeydownNext.apply(box, { editing: false });
        out = document.createDocumentFragment(); while (box.firstChild) out.appendChild(box.firstChild);
      } catch (e) { /* the page stays as plain Keydown */ }
    }
    return out;
  };
})();
