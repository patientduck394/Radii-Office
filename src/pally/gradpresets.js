/* Pally gradient presets: a named library (rainbow, gold, sunsets, neon and more) and the grid that shows it. Picking one changes only the colors: the kind of
   gradient (linear or radial), its angle and its place stay as they are. Used by the gradient popup in app.js and the page background. Unlicense. */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  // each line is a name and its colors; the colors are spread evenly unless one carries its own place, like #fff@40 (percent)
  var SETS = [
    ['Rainbow', [
      'Rainbow: #ff0000 #ff9a00 #ffe600 #1fd655 #00b3ff #4b3bff #c400ff', 'Soft rainbow: #ff9aa2 #ffd3a5 #fff6a9 #b5f2c0 #a9d8ff #c9b6ff #f6b6ea', 'Neon rainbow: #ff0055 #ff7a00 #f6ff00 #00ff85 #00e5ff #7a00ff #ff00c8',
      'Retro rainbow: #d1495b #edae49 #f4e285 #66a182 #2e6f95', 'Candy rainbow: #ff5fa2 #ffb35c #ffec5c #6ee7a8 #5cc8ff #a78bfa', 'Deep rainbow: #7f1d1d #9a5b0c #6b7a12 #0f6b3c #155e8a #3b2a8f #6b1d6b',
      'Full color wheel: #ff0000 #ffff00 #00ff00 #00ffff #0000ff #ff00ff #ff0000', 'Warm half: #ff0040 #ff5a00 #ffb300 #fff04d', 'Cool half: #12e08a #00c8ff #3a5bff #9b3bff']],
    ['Metal', [
      'Gold: #7a5210 #f5d478@22 #fff8d6@36 #d4a12c@52 #8f6212@68 #f2cb62@84 #fff1b8', 'Gold foil: #bf8a24 #fbe7a1@25 #c9942f@50 #fff4c2@75 #a9741a', 'Rose gold: #8f4f4a #f3c1b3@24 #fff0ea@38 #d5958a@54 #a2605a@70 #f0bcae@86 #ffe6de',
      'White gold: #a39a86 #f4efe0@25 #ffffff@38 #cfc6b0@55 #9b927d@70 #ece5d2', 'Silver: #6d747d #e3e7ec@22 #ffffff@36 #a9b0b9@52 #767d87@68 #d6dbe1@84 #f8fafc', 'Platinum: #8b919b #eef1f5@30 #b9bfc8@50 #ffffff@70 #9ea5af',
      'Steel: #2f3a46 #8797a8@28 #d8e1ea@42 #6b7c8e@58 #3b4856@74 #a3b2c1', 'Chrome: #e9f3fb #9cc0dc@30 #3c556b@49 #16212c@51 #7f93a5@68 #f4f8fb', 'Bronze: #4e2b10 #c98a4b@25 #f3cd9b@38 #a4642c@55 #633814@72 #d79a5c',
      'Copper: #5a210c #d9763f@25 #ffc8a0@38 #b5532a@55 #6e2a10@72 #e78d5a', 'Brass: #5c4a12 #cdb04b@26 #f6eaa4@40 #a38a2e@56 #6b5716@74 #dcc263', 'Iron: #1e2126 #5d646d@30 #8d959f@45 #3d434b@65 #24282e',
      'Titanium: #4a4750 #a9a3b0@28 #e5e0ea@42 #7d7785@60 #56515e', 'Blue steel: #12263f #4f7fb3@28 #c3dcf5@42 #2f5d90@60 #183354', 'Black gold: #0b0a07 #2b2410@35 #c79a32@55 #fbe08a@64 #3a2d0e@80 #0b0a07']],
    ['Sunset and sky', [
      'Sunset: #2b1055 #a12a7a #ff5e62 #ffb35c', 'Golden hour: #ff6a3d #ff9f45 #ffd56b #fff1b8', 'Beach sunset: #1f4e8c #8a5fa8 #f58ea0 #ffc27a #ffe7a0', 'Sunrise: #355c9c #c06c9e #f79a7a #ffd58a', 'Dusk: #141e3c #46437a #a3638f #f0a08a',
      'Twilight: #0b1030 #2a2f77 #6b4fb3 #c98ad6', 'Morning sky: #4aa8ff #a4d8ff #eaf7ff', 'Noon: #0068d6 #33a0ff #9bd8ff', 'Stormy: #1e2733 #43566b #7f93a8 #b9c6d2', 'Peach sky: #ffb199 #ffd3b6 #fff0dc', 'Aurora: #04122b #0b5a6b #1fd6a0 #9dffb0 #8a6bff', 'Cotton clouds: #a6c1ee #e3c8f2 #fbc2eb']],
    ['Water and ice', [
      'Ocean: #03254c #0b5fa5 #1bb0e0 #8fe9f5', 'Deep sea: #010a1a #052a4e #0a5577', 'Lagoon: #00b4a8 #34dcd0 #b5fff1', 'Pool: #0072ff #00c6ff #9bf1ff', 'Tropical: #0061a8 #00c2b8 #b9f56b', 'Ice: #7fc6ec #d6f1ff #ffffff #b4def5', 'Glacier: #3f7fa8 #9fd0e6 #effaff', 'Mist: #b8cdd6 #dfe9ed #f8fbfc', 'Wave: #00d4ff #1d4ed8', 'Seafoam: #a1ffce #faffd1']],
    ['Fire', [
      'Fire: #5a0500 #d21f00 #ff7a00 #ffd21f #fff6b0', 'Lava: #140303 #6e0b05 #e8340c #ffa41b', 'Ember: #2a0a0a #a3221a #ff6b35', 'Magma: #0b0221 #5a1470 #c9345f #ff8f4a #fff0a5', 'Blue flame: #03103d #0a4bff #25b8ff #dff8ff', 'Hot coals: #1a1a1d #4e1b1b #c3371f #ffb199', 'Mango: #ff7f11 #ffd23f', 'Tangerine: #f4511e #ff9a3c', 'Chili: #7a0019 #e0122f #ff5f57']],
    ['Nature', [
      'Forest: #0b2b18 #1f6b3a #6fb35a', 'Meadow: #3e8e2f #9bd34f #f3f59a', 'Spring: #7ed56f #c8ee8a #fff3b0', 'Moss: #2c3a16 #66792c #b3bf66', 'Jungle: #02291d #06735a #3fd69a', 'Autumn: #5b1f0e #b4451a #e8932e #f4d06f', 'Desert: #8a4b2a #d99a5b #f6ddb0',
      'Earth: #3b2618 #7c5a3a #b99a6b', 'Lime: #4d9a00 #a6e22e #eaffa0', 'Lavender field: #4b3f8f #9a86d8 #dcd0ff', 'Cherry blossom: #f78fb3 #ffc3d8 #fff0f5', 'Mint leaf: #0f9b75 #6fe3bd #e4fff5']],
    ['Neon', [
      'Vaporwave: #ff5fd2 #a06bff #35d6ff', 'Synthwave: #120033 #6a00a8 #ff2f92 #ffb347', 'Cyber: #00fff0 #0080ff #b400ff', 'Laser: #ff003c #ff00e6', 'Toxic: #0c2b00 #39d100 #e5ff00', 'Electric: #1a00ff #00b7ff #00ffd0', 'Hot pink: #ff0080 #ff79c6', 'Plasma: #2b00ff #c800ff #ff4d6d #ffd000', 'Ultraviolet: #1b0042 #6b00ff #d28bff', 'Arcade: #00f5a0 #00d9f5', 'Acid: #ff00a8 #ffe600 #00ffb7']],
    ['Pastel', [
      'Cotton candy: #ffb3e1 #c8c4ff #aee4ff', 'Peach: #ffd0b5 #ffe8d6', 'Lilac: #d9c7ff #f4ebff', 'Mint: #b9f3dc #effff8', 'Baby blue: #bcdcff #f0f8ff', 'Lemon: #fff3a3 #fffdea', 'Blush: #ff9a9e #fad0c4', 'Sherbet: #ffc3a0 #ffafbd #d9b8ff', 'Unicorn: #ffc8ec #d8ccff #c2f0ff #d9ffe3 #fff7c4', 'Macaron: #f8c8dc #fbe7c6 #b4e7ce', 'Cream: #fbf3e4 #ead9c0']],
    ['Candy', [
      'Bubblegum: #ff6ec4 #ffb6e6', 'Strawberry: #e5294b #ff7d92 #ffe0e4', 'Blueberry: #2c2f8f #5f74e6 #b9c9ff', 'Grape: #43106b #9340d1 #dca6ff', 'Watermelon: #ff4b6e #ff9aa8 #f3ffe9 #59c36a', 'Orange soda: #ff5a00 #ffa51f #ffe08a', 'Lollipop: #ff3d77 #ffd166 #2ad4c4', 'Chocolate: #2e1710 #6e402a #b57f58', 'Caramel: #8a4b12 #d98f34 #ffdc9c', 'Jelly: #ff4f81 #b24bff #3aa0ff', 'Honey: #c77800 #ffbe2e #fff0b3']],
    ['Space', [
      'Galaxy: #090418 #2c1068 #7a2fbf #e05fc4 #ffc7a8', 'Nebula: #0b0c2a #33307d #b0479f #ff8f8f', 'Cosmos: #020111 #1b1b4b #3a6ea5', 'Milky Way: #0a0a1f #3c3a6b #b7a5d9 #fbeeff #7b6aa8 #141430', 'Mars: #260a05 #8f3219 #e08552', 'Moonlight: #10141f #47526b #c7d0e0', 'Saturn: #6b5433 #d9bd86 #f8ecd0 #b2905a', 'Black hole: #000000 #12061f@45 #ff8a1f@72 #fff0c9@78 #2a0d00', 'Starlight: #0f1c4d #4f6fd9 #ffffff']],
    ['Jewels', [
      'Ruby: #4a0011 #c00a35 #ff7a95 #8f0526', 'Emerald: #00331f #0a9a5b #8ff5c0 #046b3e', 'Sapphire: #04103f #1546c9 #8fb6ff #0a2a8a', 'Amethyst: #2a0b4d #8a3fd6 #e1bcff #5a1f99', 'Topaz: #7a3c00 #ffa726 #fff0c2 #c76a00', 'Aquamarine: #0a5e6b #4fd8de #e6ffff #1f9aa6', 'Diamond: #b9d6ea #ffffff #d8ccf2 #ffffff #bfe8e6', 'Opal: #dff3f0 #f7d6ea #d9d6ff #d3f5ff #fff3d6', 'Obsidian: #050507 #2c2f3a #6d7387 #14151b']],
    ['Shimmer', [
      'Holographic: #ff9ee5 #a8c0ff #9dfff0 #f6ffa6 #ffb8d9 #b7a6ff', 'Pearl: #f4ece6 #fdf7ff #e2ecf7 #fff5ea #ece3ee', 'Oil slick: #0d1b2a #5b2a86 #0e8a8a #c6a72b #b0305c #1b1b3a', 'Soap bubble: #c7f0ff #ffd9f3 #e5ffd9 #d5d9ff #fff0cf', 'Mermaid: #0fb5ae #6fd6e8 #b08cf0 #f59ad6', 'Peacock: #042f4b #047a8a #12b886 #c9d64f #2b3fa0', 'Beetle: #06281b #128a4d #c8e04a #1c6fae #2b1a66', 'Silk: #e9d5c9 #fff6ef #dcc2b2 #fffaf5 #d8baa9']],
    ['Plain', [
      'Black to gray: #000000 #434343', 'Charcoal: #14161f #3c4252', 'Graphite: #1e1e21 #55555c', 'White to gray: #ffffff #c9ced6', 'Ink: #14161f #3b2a8f', 'Navy: #0a1a3a #1f4b99', 'Indigo: #667eea #764ba2', 'Violet sky: #7c5cff #00d4ff', 'Pally orange: #ff8a1f #ff5a1f', 'Orange to pink: #ff8a1f #ec4899', 'Green: #064e3b #10b981', 'Red: #7f1d1d #ef4444', 'Coffee: #2b1d14 #8a6a4f']]
  ];
  PL.GRADSETS = SETS.map(function (s) {
    return [s[0], s[1].map(function (line) {
      var i = line.indexOf(': '), cs = line.slice(i + 2).split(' ');
      return { name: line.slice(0, i), stops: cs.map(function (c, n) { var p = c.split('@'); return [p[1] ? +p[1] / 100 : +(n / (cs.length - 1)).toFixed(3), p[0]]; }) };
    })];
  });
  var css = function (stops, radial) { return (radial ? 'radial-gradient(circle,' : 'linear-gradient(90deg,') + stops.map(function (s) { return s[1] + ' ' + s[0] * 100 + '%'; }).join(',') + ')'; };
  var same = function (a, b) { return !!(a && b) && a.length === b.length && a.every(function (s, i) { return Math.abs(s[0] - b[i][0]) < 0.006 && String(s[1]).toLowerCase() === b[i][1]; }); };
  var lastTop = 0;
  // the grid: get() gives the gradient shown now, pick(stops) is called with fresh stops. Returns { node, mark } and mark() shows which preset is in use
  PL.gradPresets = function (get, pick) {
    var box = document.createElement('div'), head = document.createElement('div'), nm = document.createElement('span'), list = document.createElement('div'), all = [];
    box.className = 'gpre'; head.className = 'gpre-h'; head.innerHTML = '<b>Presets</b>'; head.appendChild(nm); list.className = 'gpre-l'; box.appendChild(head); box.appendChild(list);
    PL.GRADSETS.forEach(function (set) {
      var h = document.createElement('h6'), g = document.createElement('div'); h.textContent = set[0]; g.className = 'gpre-g'; list.appendChild(h); list.appendChild(g);
      set[1].forEach(function (p) {
        var b = document.createElement('button'); b.type = 'button'; b.title = p.name; b.setAttribute('aria-label', p.name);
        b.addEventListener('click', function () { pick(JSON.parse(JSON.stringify(p.stops))); mark(); });
        b.addEventListener('pointerenter', function () { nm.textContent = p.name; }); b.addEventListener('focus', function () { nm.textContent = p.name; }); g.appendChild(b); all.push([b, p]);
      });
    });
    list.addEventListener('pointerleave', function () { mark(); }); list.addEventListener('scroll', function () { lastTop = list.scrollTop; });
    function mark() {
      var g = get() || {}, st = PL.gradStops(g), rad = g.kind === 'radial', now = '';
      all.forEach(function (x) { var on = !now && same(st, x[1].stops); if (on) now = x[1].name; x[0].classList.toggle('on', on); x[0].setAttribute('aria-pressed', on); if (x[0]._r !== rad) { x[0]._r = rad; x[0].style.background = css(x[1].stops, rad); } }); nm.textContent = now;
    }
    mark(); requestAnimationFrame(function () { list.scrollTop = lastTop; });
    return { node: box, mark: mark };
  };
})();
