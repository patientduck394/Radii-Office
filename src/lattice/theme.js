// Lattice themes: five colors each (desk, paper, ink, accent, second accent). Every other color is worked out from them here.
(function () {
  'use strict';
  var T = window.AppTheme = {};
  T.list = [
    { id: 'cyanturtle', n: 'Cyan Turtle', c: ['#061110', '#0b1c20', '#dceced', '#22eeea', '#22eeea'] },
    { id: 'greenturtle', n: 'Green Turtle', c: ['#0a1409', '#102310', '#e0ecde', '#1aff00', '#1aff00'] },
    { id: 'redturtle', n: 'Red Turtle', c: ['#120b0b', '#281212', '#ece0e0', '#ff2200', '#ff2200'] },
    { id: 'electrify', n: 'Electrify', c: ['#000000', '#111111', '#f3f1d4', '#ffee00', '#ffee00'] },
    { id: 'light', n: 'Light', c: ['#eef0f3', '#ffffff', '#2a2d34', '#b8480a', '#ff9b3d'] },
  ];
  function parts(h) { return [1, 3, 5].map(function (i) { return parseInt(h.substr(i, 2), 16); }); }
  function light(h) { var p = parts(h).map(function (v) { v /= 255; return v < 0.04 ? v / 12.9 : Math.pow((v + 0.055) / 1.055, 2.4); }); return 0.2126 * p[0] + 0.7152 * p[1] + 0.0722 * p[2]; }
  function blend(a, b, k) { var x = parts(a), y = parts(b); return 'rgb(' + x.map(function (v, i) { return Math.round(v * (1 - k) + y[i] * k); }).join(',') + ')'; }
  T.get = function (id) { for (var i = 0; i < T.list.length; i++) if (T.list[i].id === id) return T.list[i]; return T.list[0]; };
  T.current = function () { var id = ''; try { id = localStorage.getItem('lattice-theme'); } catch (e) { /* default */ } return T.get(id); };
  T.apply = function (t) {
    var desk = t.c[0], paper = t.c[1], ink = t.c[2], hi = t.c[3], night = light(desk) < 0.4, root = document.documentElement;
    var v = {
      '--desk': desk, '--paper': paper, '--sunk': night ? blend(desk, '#000000', 0.3) : blend(desk, '#000000', 0.05), '--ink': ink, '--mute': blend(desk, ink, 0.6),
      '--rule': blend(desk, ink, night ? 0.18 : 0.16), '--hi': hi, '--hi2': t.c[4], '--on-hi': light(hi) > 0.4 ? '#0b0b00' : '#ffffff', '--hi-rgb': parts(hi).join(','),
      '--wash': night ? 'rgba(255,255,255,.07)' : 'rgba(0,0,0,.055)', '--pick': night ? 'rgba(255,255,255,.11)' : 'rgba(0,0,0,.08)', '--field': night ? blend(desk, '#000000', 0.45) : blend(paper, desk, 0.4),
      '--pop': night ? blend(paper, '#000000', 0.15) : paper, '--warn': night ? '#ff7a7a' : '#c4262b', '--lift': night ? '0 14px 40px rgba(0,0,0,.6)' : '0 12px 32px rgba(20,24,40,.18)',
    };
    Object.keys(v).forEach(function (k) { root.style.setProperty(k, v[k]); });
    root.setAttribute('data-theme', t.id); root.style.colorScheme = night ? 'dark' : 'light';
    var m = document.querySelector('meta[name="theme-color"]'); if (m) m.setAttribute('content', desk);
  };
  T.set = function (id) { try { localStorage.setItem('lattice-theme', id); } catch (e) { /* ok */ } T.apply(T.get(id)); };
  T.apply(T.current());
})();
