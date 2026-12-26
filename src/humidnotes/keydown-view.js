// Humidnotes' own Keydown viewer: loads the Keydown engine, turns note text into safe page content, and puts a white layer behind see-through chip fades
// (Dark Keydown), so every chip reads well on every theme.
(function () {
  'use strict';
  var engine = null;
  var CLEAR = [/\btransparent\b/g, /rgba?\(\s*\d+[ ,]+\d+[ ,]+\d+\s*[ ,/]\s*0(?:\.0+)?%?\s*\)/g, /#[0-9a-fA-F]{6}00(?![0-9a-fA-F])/g, /#[0-9a-fA-F]{3}0(?![0-9a-fA-F])/g];
  function split(body) { var out = [], d = 0, cur = ''; for (var i = 0; i < body.length; i++) { var c = body[i]; if (c === '(') d++; if (c === ')') d--; if (c === ',' && d === 0) { out.push(cur); cur = ''; } else cur += c; } out.push(cur); return out; }
  function nearWhite(s) { var m = /^\s*(?:#([0-9a-f]{6})|rgba?\(\s*(\d+)[ ,]+(\d+)[ ,]+(\d+))/i.exec(s); if (!m) return false; var r, g, b; if (m[1]) { r = parseInt(m[1].substr(0, 2), 16); g = parseInt(m[1].substr(2, 2), 16); b = parseInt(m[1].substr(4, 2), 16); } else { r = +m[2]; g = +m[3]; b = +m[4]; } return r > 239 && g > 239 && b > 239; }
  function whiten(css) {
    var re = /(?:repeating-)?(?:linear|radial|conic)-gradient\(/g, out = '', last = 0, m;
    while ((m = re.exec(css))) {
      var start = re.lastIndex, i = start, d = 1;
      while (i < css.length && d) { if (css[i] === '(') d++; else if (css[i] === ')') d--; i++; }
      var body = css.slice(start, i - 1); re.lastIndex = i;
      var decl = css.slice(Math.max(css.lastIndexOf(';', m.index), css.lastIndexOf('{', m.index)), m.index);
      if (/mask/.test(decl)) continue;
      var ps = split(body), isClear = function (p) { return CLEAR.some(function (rx) { rx.lastIndex = 0; var t = p.trim().split(' ')[0]; var x = rx.exec(t); return x && x[0] === t; }); };
      var solid = ps.slice(1).filter(function (p) { return /^\s*(#|rgb)/i.test(p) && !isClear(p); });
      if (solid.length && solid.every(nearWhite)) continue;
      var changed = false;
      var next = ps.map(function (p) { if (/\d(?:px|em|rem)\b/.test(p)) return p; var r = p; CLEAR.forEach(function (rx) { r = r.replace(rx, function () { changed = true; return '#ffffff'; }); }); return r; });
      if (!changed) continue;
      out += css.slice(last, start) + next.join(',') + ')'; last = i;
    }
    return out + css.slice(last);
  }
  var seen = new WeakSet();
  function fixSheet(el) { if (!el || el.localName !== 'style' || seen.has(el)) return; seen.add(el); var t = el.textContent; if (t && t.length > 2000 && t.indexOf('gradient') > -1) { var w = whiten(t); if (w !== t) el.textContent = w; } }
  try { new MutationObserver(function (l) { l.forEach(function (r) { r.addedNodes.forEach(fixSheet); }); }).observe(document.head, { childList: true }); document.head.querySelectorAll('style').forEach(fixSheet); } catch (e) { /* none */ }
  function load() {
    if (window.Keydown) return Promise.resolve(window.Keydown);
    if (engine) return engine;
    engine = new Promise(function (ok, no) {
      window.__KeydownNoAuto = true;
      var s = document.createElement('script'); s.src = window.HN_ENGINE || '/Keydown.js?v=20261226u';
      s.onload = function () { window.Keydown ? ok(window.Keydown) : no(new Error('no engine')); };
      s.onerror = function () { engine = null; no(new Error('offline')); };
      document.head.appendChild(s);
    });
    return engine;
  }
  var BAD = { script: 1, iframe: 1, frame: 1, object: 1, embed: 1, link: 1, meta: 1, style: 1, base: 1, form: 1, template: 1, noscript: 1, audio: 1, video: 1, foreignobject: 1, portal: 1, applet: 1 };
  function safeUrl(v) { var t = String(v).replace(/[\u0000- ]+/g, ''); return !/^[a-z][a-z0-9+.-]*:/i.test(t) || /^(https?:|mailto:|data:image\/(png|jpe?g|gif|webp);base64,)/i.test(t); }
  function scrub(root) {
    Array.prototype.slice.call(root.querySelectorAll('*')).forEach(function (el) {
      if (BAD[el.localName.toLowerCase()] || (el.localName === 'input' && el.getAttribute('type') !== 'checkbox')) { el.remove(); return; }
      Array.prototype.slice.call(el.attributes).forEach(function (a) {
        var n = a.name.toLowerCase();
        if (n.indexOf('on') === 0 || (/^(href|src|xlink:href|action|formaction|poster|data|srcset)$/.test(n) && !safeUrl(a.value)) || (n === 'style' && /expression\(|javascript:|url\(/i.test(a.value))) el.removeAttribute(a.name);
      });
      if (el.localName === 'a') { el.setAttribute('target', '_blank'); el.setAttribute('rel', 'noopener noreferrer'); }
    });
  }

  // text on a pale highlight or chip stays dark, and text on a dark one stays light
  function toRgb(s) {
    s = s || '';
    var m = /color\(\s*srgb\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)(?:\s*\/\s*([\d.]+%?))?\s*\)/.exec(s), k = 1;
    if (m) k = 255; else m = /rgba?\(\s*([\d.]+)[ ,]+([\d.]+)[ ,]+([\d.]+)(?:[ ,/]+([\d.]+%?))?/.exec(s);
    if (!m) return null;
    var a = m[4] === undefined ? 1 : (m[4].slice(-1) === '%' ? parseFloat(m[4]) / 100 : +m[4]);
    return [+m[1] * k, +m[2] * k, +m[3] * k, a];
  }
  function lumOf(c) { var f = c.slice(0, 3).map(function (v) { v /= 255; return v < 0.04 ? v / 12.9 : Math.pow((v + 0.055) / 1.055, 2.4); }); return 0.2126 * f[0] + 0.7152 * f[1] + 0.0722 * f[2]; }
  function ratio(a, b) { var x = lumOf(a), y = lumOf(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); }
  function layerOf(cs) {
    var bc = toRgb(cs.backgroundColor), found = [], re = /(?:rgba?|color)\([^)]*\)/g, bi = cs.backgroundImage || '', m;
    while ((m = re.exec(bi))) { var c = toRgb(m[0]); if (c && c[3] > 0.3) found.push(c); }
    if (found.length) {
      var avg = [0, 1, 2].map(function (i) { return found.reduce(function (t, c) { return t + c[i]; }, 0) / found.length; });
      if (bc && bc[3] > 0.5) { var a = found.reduce(function (t, c) { return t + c[3]; }, 0) / found.length; avg = avg.map(function (v, i) { return v * a + bc[i] * (1 - a); }); }
      return avg.concat([1]);
    }
    return bc && bc[3] > 0.5 ? bc : null;
  }
  var LINES = /an-s-(ul|st|dl|du|dt|zz|sq|ub|ob|dn|dx|hc|ink|tc|ci|rg|sb|ls|br|db|cb|bs|gu)(\s|$)/;
  // chips painted with see-through colors get a white layer behind them, so they look the same on every theme
  var CHIPS = /(?:^|\s)(?:[a-z-]*chip[a-z-]*|milk-gel|jelly-bub|prism-cap)(?:\s|$)/;
  function whiteBehind(root) {
    Array.prototype.slice.call(root.querySelectorAll('*')).forEach(function (el) {
      var cn = typeof el.className === 'string' ? el.className : '';
      if (!CHIPS.test(cn) || /an-s-/.test(cn)) return;
      var cs = getComputedStyle(el), bc = toRgb(cs.backgroundColor);
      if ((cs.backgroundImage || '').indexOf('gradient') < 0 || (bc && bc[3] > 0.5)) return;
      el.style.setProperty('background-color', '#ffffff');
    });
  }
  function fix(root) {
    whiteBehind(root);
    var page = toRgb(getComputedStyle(document.body).backgroundColor) || [0, 0, 0, 1];
    var paper = toRgb(getComputedStyle(root.parentNode || document.body).backgroundColor);
    var base = paper && paper[3] > 0.5 ? paper : page;
    Array.prototype.slice.call(root.querySelectorAll('*')).forEach(function (el) {
      if (el.closest && el.closest('.kdx')) return; var own = false; for (var i = 0; i < el.childNodes.length; i++) if (el.childNodes[i].nodeType === 3 && el.childNodes[i].data.trim()) { own = true; break; }
      if (!own) return;
      el.style.removeProperty('color');
      var bg = null;
      for (var n = el; n && n !== root.parentNode; n = n.parentElement) { if (LINES.test(n.className || '')) continue; var l = layerOf(getComputedStyle(n)); if (l) { bg = l; break; } }
      bg = bg || base;
      var fg = toRgb(getComputedStyle(el).color); if (!fg) return;
      if (ratio(fg, bg) >= 4.2) return;
      var dark = [14, 24, 32, 1], lite = [246, 249, 250, 1], best = ratio(dark, bg) >= ratio(lite, bg) ? dark : lite;
      el.style.setProperty('color', 'rgb(' + best[0] + ',' + best[1] + ',' + best[2] + ')', 'important');
    });
  }
  window.HNKeydown = {
    fix: fix,
    engine: function () { return load(); },
    render: function (text) {
      return load().then(function (K) {
        var doc = new DOMParser().parseFromString('<!doctype html><body>' + K.render(String(text)), 'text/html');
        scrub(doc.body);
        var box = document.createElement('div'); box.className = 'kd-out';
        while (doc.body.firstChild) box.appendChild(doc.body.firstChild);
        // Keydown modules: {import int} at the top of a note turns on the interactive things (Humidnotes needs the import, there are no older notes to keep working)
        if (window.KeydownNext) { try { window.KeydownNext.strict = true; window.KeydownNext.restore(box); window.KeydownNext.apply(box, { editing: false }); } catch (e) { /* plain Keydown */ } }
        return box;
      });
    },
  };
})();
