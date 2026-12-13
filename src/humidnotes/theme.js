// Humidnotes themes: Cyan Turtle, Green Turtle, Red Turtle, Electrify and Light. A theme is five colors; every other color is worked out from them.
(function () {
  'use strict';
  var T = window.HNTheme = {};
  T.list = [
    { id: 'cyanturtle', n: 'Cyan Turtle', c: ['#061110', '#0b1c20', '#dceced', '#22eeea', '#22eeea'] },
    { id: 'greenturtle', n: 'Green Turtle', c: ['#0a1409', '#102310', '#e0ecde', '#1aff00', '#1aff00'] },
    { id: 'redturtle', n: 'Red Turtle', c: ['#120b0b', '#281212', '#ece0e0', '#ff2200', '#ff2200'] },
    { id: 'electrify', n: 'Electrify', c: ['#000000', '#111111', '#f3f1d4', '#ffee00', '#ffee00'] },
    { id: 'light', n: 'Light', c: ['#f2f3f5', '#ffffff', '#313338', '#c2570c', '#ff9b3d'] },
  ];
  var rgb = function (h) { return [1, 3, 5].map(function (i) { return parseInt(h.slice(i, i + 2), 16); }); };
  var lum = function (h) { var r = rgb(h).map(function (v) { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }); return 0.2126 * r[0] + 0.7152 * r[1] + 0.0722 * r[2]; };
  var mix = function (a, b, t) { var x = rgb(a), y = rgb(b); return '#' + x.map(function (v, i) { return Math.round(v + (y[i] - v) * t).toString(16).padStart(2, '0'); }).join(''); };
  T.get = function (id) { return T.list.filter(function (x) { return x.id === id; })[0] || T.list[0]; };
  T.current = function () { var id = ''; try { id = localStorage.getItem('hn-theme'); } catch (e) { /* default */ } return T.get(id); };
  T.apply = function (t) {
    var bg = t.c[0], panel = t.c[1], text = t.c[2], acc = t.c[3], dark = lum(bg) < 0.4, root = document.documentElement;
    var v = {
      '--bg': bg, '--bg2': dark ? mix(bg, '#000000', 0.35) : mix(bg, '#000000', 0.06), '--bg3': dark ? mix(bg, text, 0.09) : mix(bg, '#000000', 0.03), '--panel': panel, '--panel2': dark ? mix(panel, text, 0.08) : mix(panel, '#000000', 0.03),
      '--text': text, '--dim': mix(bg, text, 0.62), '--line': dark ? mix(bg, text, 0.16) : mix(bg, text, 0.14), '--accent': acc, '--accent2': t.c[4], '--accent-t': lum(acc) > 0.45 ? '#0a0a00' : '#ffffff', '--cy': acc,
      '--hover': dark ? 'rgba(255,255,255,.08)' : 'rgba(0,0,0,.06)', '--input': dark ? mix(bg, '#000000', 0.4) : mix(bg, '#ffffff', 0.5), '--popbg': dark ? mix(panel, '#000000', 0.2) : panel,
      '--danger': dark ? '#ff6b6b' : '#da373c', '--shadow': dark ? '0 18px 44px rgba(0,0,0,.55)' : '0 12px 30px rgba(0,0,0,.16)', '--sel': dark ? 'rgba(255,255,255,.12)' : 'rgba(0,0,0,.08)',
      '--accent-rgb': rgb(acc).join(','), '--cy-rgb': rgb(acc).join(','), '--cy2-rgb': rgb(text).join(','),
    };
    Object.keys(v).forEach(function (k) { root.style.setProperty(k, v[k]); });
    root.setAttribute('data-theme', t.id); root.style.colorScheme = dark ? 'dark' : 'light';
    var m = document.querySelector('meta[name="theme-color"]'); if (m) m.setAttribute('content', bg);
  };
  T.set = function (id) { try { localStorage.setItem('hn-theme', id); } catch (e) { /* ok */ } T.apply(T.get(id)); };
  T.apply(T.current());
})();
