/* Vida games, part 6: Don't Get Splashed. A playground seen from above. Sprinklers sweep their jets around, kids with water guns aim at you, splash pads burst out of the ground and water balloons come down
   where the ring shows. Get to the slide and go down it to beat the level. Every level is generated from a seed, and it always has a way through. */
(function () {
  'use strict';
  const W = 960, H = 540, CELL = 40, COLS = 24, ROWS = 13, PR = 13, OY = 10;
  const mulberry = (a) => () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const START = { x: 70, y: H - 70 };

  // ---------- level types: each one looks different, has its own equipment and its own kind of danger ----------
  const THEMES = [
    { id: 'playground', name: 'Playground', tip: 'Sprinklers, water guns, splash pads and balloons!', bg: '#f4fcfe', tile: 'rgba(6,182,212,.06)', grid: 'rgba(6,182,212,.12)', types: ['bench', 'crate', 'fence', 'sand', 'swing'], drop: { skin: 'balloon', from: 3, rate: 1 } },
    { id: 'pool', name: 'Pool deck', tip: 'The wet floor is slippery, and cannonballs splash down!', bg: '#dff3fb', tile: 'rgba(14,165,233,.12)', grid: 'rgba(255,255,255,.9)', types: ['lounger', 'parasol', 'towels', 'cooler'], slippery: true, drop: { skin: 'cannon', from: 1, rate: 1.1 } },
    { id: 'garden', name: 'Garden', tip: 'Mud slows you down, and gardeners spray as they patrol!', bg: '#e6f6d9', tile: 'rgba(34,197,94,.10)', grid: 'rgba(22,101,52,.08)', types: ['hedge', 'flowers', 'shed', 'wheelbarrow'], mud: true, patrol: true },
    { id: 'beach', name: 'Beach', tip: 'Big waves roll across, and beach balls bounce around!', bg: '#fdf0cf', tile: 'rgba(249,115,22,.06)', grid: 'rgba(249,115,22,.07)', types: ['castle', 'rock', 'driftwood', 'boat'], waves: true, balls: true },
    { id: 'waterpark', name: 'Water park', tip: 'Lazy river currents push you, and rubber ducks drift by!', bg: '#d2f4f6', tile: 'rgba(8,145,178,.10)', grid: 'rgba(255,255,255,.85)', types: ['tube', 'cabana', 'palm', 'raft'], current: true, ducks: true },
    { id: 'rain', name: 'Rainy day', tip: 'Raindrops and lightning strike all over!', bg: '#dbe4ec', tile: 'rgba(71,85,105,.08)', grid: 'rgba(71,85,105,.14)', types: ['bin', 'shelter', 'lamp', 'cart'], rain: true, drop: { skin: 'rain', from: 1, rate: 0.45 } },
  ];
  const themeCache = {};
  function themeIdx(n) {
    if (n <= 1) return 0; if (themeCache[n] != null) return themeCache[n];
    let i = Math.floor(mulberry(n * 104729 + 7)() * THEMES.length); if (i === themeIdx(n - 1)) i = (i + 1) % THEMES.length;
    return (themeCache[n] = i);
  }
  const themeFor = (n) => THEMES[themeIdx(n)];

  // ---------- generating a level: equipment first (never blocking the way), then the water ----------
  function reachable(grid, sx, sy, tx, ty) {
    const seen = new Uint8Array(COLS * ROWS), q = [[sx, sy]]; seen[sy * COLS + sx] = 1;
    while (q.length) { const [x, y] = q.pop(); if (x === tx && y === ty) return true; [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(([dx, dy]) => { const nx = x + dx, ny = y + dy; if (nx >= 0 && ny >= 0 && nx < COLS && ny < ROWS && !grid[ny * COLS + nx] && !seen[ny * COLS + nx]) { seen[ny * COLS + nx] = 1; q.push([nx, ny]); } }); }
    return false;
  }
  function makeLevel(n) {
    const R = mulberry(n * 7919 + 13), rnd = (a, b) => a + R() * (b - a), L = { n, obst: [], spr: [], kids: [], pads: [], balloons: [], proj: [], balT: 3, slide: null, th: themeFor(n), zones: [], wave: null, walkers: [], balls: [], ducks: [] };
    const grid = new Uint8Array(COLS * ROWS), sc = { x: Math.floor(START.x / CELL), y: Math.floor((START.y - OY) / CELL) };
    // the slide goes far from the start, on the top right side
    L.slide = { x: 640 + Math.floor(R() * 5) * 44 + 30, y: 90 + Math.floor(R() * 4) * 56 };
    const gs = { x: Math.floor(L.slide.x / CELL), y: Math.floor((L.slide.y - OY) / CELL) };
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) { grid[(gs.y + dy) * COLS + gs.x + dx] = 2; }
    const th = L.th, types = th.types, want = 6 + Math.min(6, Math.floor(n / 2)) + Math.floor(R() * 3);
    for (let tries = 0, got = 0; got < want && tries < 120; tries++) {
      const w = 1 + Math.floor(R() * 3), h = 1 + Math.floor(R() * 2), cx = 2 + Math.floor(R() * (COLS - 2 - w)), cy = Math.floor(R() * (ROWS - h)), near = (cx - sc.x) < 4 && (cy + h > sc.y - 3);
      if (near) continue; let clash = false; for (let x = cx - 1; x <= cx + w; x++) for (let y = cy - 1; y <= cy + h; y++) if (x >= 0 && y >= 0 && x < COLS && y < ROWS && grid[y * COLS + x]) clash = true; if (clash) continue;
      const test = grid.slice(); for (let x = cx; x < cx + w; x++) for (let y = cy; y < cy + h; y++) test[y * COLS + x] = 1; for (let x = gs.x - 1; x <= gs.x + 1; x++) for (let y = gs.y - 1; y <= gs.y + 1; y++) test[y * COLS + x] = 0;
      if (!reachable(test, sc.x, sc.y, gs.x, gs.y)) continue; for (let x = cx; x < cx + w; x++) for (let y = cy; y < cy + h; y++) grid[y * COLS + x] = 1; L.obst.push({ x: cx * CELL, y: cy * CELL + OY, w: w * CELL, h: h * CELL, type: types[Math.floor(R() * types.length)] }); got++;
    }
    const free = (px, py, r) => !L.obst.some((o) => px > o.x - r && px < o.x + o.w + r && py > o.y - r && py < o.y + o.h + r) && Math.hypot(px - START.x, py - START.y) > 150 && Math.hypot(px - L.slide.x, py - L.slide.y) > 120;
    const spot = (r) => { for (let i = 0; i < 60; i++) { const px = rnd(60, W - 60), py = rnd(60, H - 40); if (free(px, py, r)) return { x: px, y: py }; } return { x: W / 2, y: 100 }; };
    const pg = th.id === 'playground', nS = pg ? Math.min(5, 1 + Math.floor(n / 2)) : 0, nK = pg ? Math.min(4, Math.floor((n + 1) / 3) + (n > 1 ? 1 : 0)) : 0, nP = pg ? Math.min(7, 2 + Math.floor(n / 2)) : 0;
    for (let i = 0; i < nS; i++) { const s = spot(30); L.spr.push({ x: s.x, y: s.y, a: R() * 6.28, sp: (0.9 + R() * 0.9 + n * 0.06) * (R() < 0.5 ? 1 : -1), len: 150 + R() * 90, on: 0, per: 2.8 + R() * 2 }); }
    for (let i = 0; i < nK; i++) { const s = spot(30); L.kids.push({ x: s.x, y: s.y, t: 1 + R() * 2, aim: 0, tele: 0, skin: ['#fb923c', '#22d3ee', '#fcd34d'][i % 3] }); }
    for (let i = 0; i < nP; i++) { const s = spot(40); L.pads.push({ x: s.x, y: s.y, t: R() * 3, ph: 0, r: 38 + R() * 10 }); }
    // the special ground of this level type: mud that slows you, or a lazy river that pushes you
    const zoneOk = (x, y, w, h) => Math.hypot(x + w / 2 - START.x, y + h / 2 - START.y) > 110 && Math.hypot(x + w / 2 - L.slide.x, y + h / 2 - L.slide.y) > 120;
    if (th.mud) for (let i = 0, want2 = 3 + Math.min(3, Math.floor(n / 3)); i < 40 && L.zones.length < want2; i++) { const w = rnd(90, 170), h = rnd(70, 130), x = rnd(30, W - w - 30), y = rnd(50, H - h - 20); if (zoneOk(x, y, w, h)) L.zones.push({ kind: 'mud', x, y, w, h, seed: R() * 99 }); }
    if (th.current) for (let i = 0, want2 = 2 + (n > 4 ? 1 : 0); i < 40 && L.zones.length < want2; i++) { const horiz = R() < 0.6, w = horiz ? rnd(260, 420) : 80, h = horiz ? 80 : rnd(200, 300), x = rnd(30, W - w - 30), y = rnd(50, H - h - 20); if (zoneOk(x, y, w, h)) L.zones.push({ kind: 'current', x, y, w, h, dx: horiz ? (R() < 0.5 ? 1 : -1) : 0, dy: horiz ? 0 : (R() < 0.5 ? 1 : -1) }); }
    if (th.waves) L.wave = { st: 0, t: 3.2, axis: 'x', dir: 1, pos: 0 };
    // the dangers that belong to one level type: patrolling gardeners, bouncing beach balls, drifting ducks
    if (th.patrol) for (let i = 0, want2 = Math.min(3, 1 + Math.floor(n / 3)); i < want2; i++) for (let tr = 0; tr < 40; tr++) { const a = spot(30), horiz = R() < 0.5, len = rnd(170, 300) * (R() < 0.5 ? 1 : -1), b = { x: clamp(a.x + (horiz ? len : 0), 40, W - 40), y: clamp(a.y + (horiz ? 0 : len), 60, H - 40) }; if (Math.hypot(b.x - a.x, b.y - a.y) < 140 || blocked(L, a.x, a.y, b.x, b.y) || !free(b.x, b.y, 26)) continue; L.walkers.push({ x: a.x, y: a.y, ax: a.x, ay: a.y, bx: b.x, by: b.y, k: R(), dir: 1, sp: 62 + n * 4, face: 1 }); break; }
    if (th.balls) for (let i = 0, want2 = Math.min(5, 2 + Math.floor(n / 3)); i < want2; i++) { const s0 = spot(26), a = R() * 6.28, v = 135 + n * 6; L.balls.push({ x: s0.x, y: s0.y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, r: 17, rot: 0, col: ['#f97316', '#22d3ee', '#fde047'][i % 3] }); }
    if (th.ducks) for (let i = 0, want2 = Math.min(7, 3 + Math.floor(n / 2)); i < want2; i++) { const s0 = spot(22), dir = R() < 0.5 ? 1 : -1; L.ducks.push({ x: s0.x, y: s0.y, vx: dir * (80 + R() * 70), r: 15, ph: R() * 6 }); }
    return L;
  }
  const hitsRect = (L, x, y, r) => L.obst.some((o) => x > o.x - r && x < o.x + o.w + r && y > o.y - r && y < o.y + o.h + r);
  function blocked(L, x1, y1, x2, y2) { for (let i = 1; i < 18; i++) { const x = x1 + (x2 - x1) * i / 18, y = y1 + (y2 - y1) * i / 18; if (L.obst.some((o) => x > o.x && x < o.x + o.w && y > o.y && y < o.y + o.h)) return true; } return false; }
  function ouch(g, why) { const S = g.S, p = S.p; if (p.inv > 0 || S.sliding) return; S.lives--; p.inv = 1.8; p.wet = 1; g.shake = 0.25; g.tone(200, 0.35, 'sawtooth', 0.06); g.burst(p.x, p.y, 20, ['#ffffff', '#22d3ee', '#a5f3fc'], 320); g.say(S.lives > 0 ? 'Splashed!' : 'Soaked!', 1); if (S.lives <= 0) g.over('You got soaked on level ' + S.L.n + '! Levels beaten: ' + g.score); }

  // ---------- how each level type looks ----------
  const hash = (i) => { const x = Math.sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
  function groundArt(c, th, t) {
    c.save();
    if (th.id === 'pool' || th.id === 'waterpark') { c.strokeStyle = 'rgba(255,255,255,.65)'; c.lineWidth = 2; for (let k = 0; k < 7; k++) { c.beginPath(); for (let x = 0; x <= W; x += 24) { const y = 40 + k * 78 + Math.sin(x * 0.02 + t * 1.3 + k) * 7; x ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); } }
    else if (th.id === 'garden') { for (let i = 0; i < 160; i++) { const x = hash(i) * W, y = hash(i + 500) * H; c.strokeStyle = i % 3 ? 'rgba(22,163,74,.35)' : 'rgba(250,204,21,.5)'; c.lineWidth = 2; c.beginPath(); c.moveTo(x, y); c.lineTo(x + 3, y - 8); c.stroke(); } for (let k = 0; k < 6; k++) { c.fillStyle = 'rgba(21,128,61,.05)'; c.fillRect(0, k * 90 + 20, W, 45); } }
    else if (th.id === 'beach') { for (let i = 0; i < 230; i++) { c.fillStyle = i % 4 ? 'rgba(180,120,40,.22)' : 'rgba(255,255,255,.55)'; c.beginPath(); c.arc(hash(i) * W, hash(i + 900) * H, 1.5 + hash(i + 40) * 1.5, 0, 7); c.fill(); } for (let k = 0; k < 5; k++) { c.fillStyle = 'rgba(244,114,182,.5)'; c.beginPath(); c.arc(70 + hash(k + 70) * (W - 140), 80 + hash(k + 90) * (H - 160), 5, 0, 7); c.fill(); } }
    else if (th.id === 'rain') { for (let i = 0; i < 9; i++) { const x = 60 + hash(i + 3) * (W - 120), y = 60 + hash(i + 33) * (H - 120), r = 22 + hash(i + 8) * 34; c.fillStyle = 'rgba(100,116,139,.18)'; c.beginPath(); c.ellipse(x, y, r * 1.5, r, 0, 0, 7); c.fill(); c.strokeStyle = 'rgba(255,255,255,.45)'; c.lineWidth = 2; const k = (t * 0.8 + i * 0.37) % 1; c.beginPath(); c.ellipse(x, y, r * 1.5 * k, r * k, 0, 0, 7); c.stroke(); } }
    c.restore();
  }
  function zoneArt(c, z, t) {
    c.save();
    if (z.kind === 'mud') { c.fillStyle = 'rgba(120,72,30,.75)'; g2(c, z.x, z.y, z.w, z.h, 34); c.fill(); c.fillStyle = 'rgba(90,50,20,.5)'; for (let i = 0; i < 6; i++) { c.beginPath(); c.ellipse(z.x + 14 + hash(z.seed + i) * (z.w - 28), z.y + 12 + hash(z.seed + i + 9) * (z.h - 24), 10, 6, 0, 0, 7); c.fill(); } c.fillStyle = 'rgba(255,255,255,.35)'; for (let i = 0; i < 3; i++) { const k = (t * 0.5 + i / 3) % 1; c.beginPath(); c.arc(z.x + 20 + hash(z.seed + i + 4) * (z.w - 40), z.y + z.h - k * z.h * 0.8, 3 + k * 3, 0, 7); c.fill(); } }
    else { c.fillStyle = 'rgba(34,211,238,.38)'; g2(c, z.x, z.y, z.w, z.h, 30); c.fill(); c.strokeStyle = 'rgba(255,255,255,.85)'; c.lineWidth = 4; g2(c, z.x, z.y, z.w, z.h, 30); c.stroke(); c.save(); g2(c, z.x, z.y, z.w, z.h, 30); c.clip(); c.strokeStyle = 'rgba(255,255,255,.9)'; c.lineWidth = 4; c.lineCap = 'round'; const sp = 46, off = (t * 70) % sp; if (z.dx) for (let x = z.x - sp + (z.dx > 0 ? off : sp - off); x < z.x + z.w + sp; x += sp) { const cx = x, cy = z.y + z.h / 2; c.beginPath(); c.moveTo(cx - z.dx * 8, cy - 14); c.lineTo(cx + z.dx * 8, cy); c.lineTo(cx - z.dx * 8, cy + 14); c.stroke(); } else for (let y = z.y - sp + (z.dy > 0 ? off : sp - off); y < z.y + z.h + sp; y += sp) { const cx = z.x + z.w / 2; c.beginPath(); c.moveTo(cx - 14, y - z.dy * 8); c.lineTo(cx, y + z.dy * 8); c.lineTo(cx + 14, y - z.dy * 8); c.stroke(); } c.restore(); }
    c.restore();
  }
  function g2(c, x, y, w, h, r) { r = Math.min(r, w / 2, h / 2); c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); }
  function obstArt(c, o, t) {
    const cx = o.x + o.w / 2, cy = o.y + o.h / 2; c.save();
    switch (o.type) {
      case 'lounger': c.fillStyle = '#38bdf8'; g2(c, o.x + 6, o.y + 6, o.w - 12, o.h - 12, 8); c.fill(); c.fillStyle = '#fff'; g2(c, o.x + 8, o.y + 8, Math.min(26, o.w - 16), o.h - 16, 6); c.fill(); break;
      case 'parasol': { const r = Math.min(o.w, o.h) / 2 - 5; c.fillStyle = '#0891b2'; for (let k = 0; k < 4; k++) { c.fillStyle = k % 2 ? '#ffffff' : '#0ea5e9'; c.beginPath(); c.moveTo(cx, cy); c.lineTo(cx + Math.cos(k * 1.5708 - 0.785) * r * 1.3, cy + Math.sin(k * 1.5708 - 0.785) * r * 1.3); c.lineTo(cx + Math.cos((k + 1) * 1.5708 - 0.785) * r * 1.3, cy + Math.sin((k + 1) * 1.5708 - 0.785) * r * 1.3); c.closePath(); c.fill(); } c.fillStyle = '#083344'; c.beginPath(); c.arc(cx, cy, 4, 0, 7); c.fill(); break; }
      case 'driftwood': c.fillStyle = '#78350f'; for (let k = 0; k < 3; k++) { g2(c, o.x + 6, o.y + 8 + k * (o.h - 16) / 3, o.w - 12, (o.h - 16) / 3 - 3, 8); c.fill(); } c.strokeStyle = '#fcd34d'; c.lineWidth = 2; for (let k = 0; k < 3; k++) { c.beginPath(); c.moveTo(o.x + 14, o.y + 14 + k * (o.h - 16) / 3); c.lineTo(o.x + o.w - 20, o.y + 14 + k * (o.h - 16) / 3); c.stroke(); } break;
      case 'wheelbarrow': c.fillStyle = '#fca5a5'; g2(c, o.x + 8, o.y + 8, o.w - 16, o.h - 16, 10); c.fill(); c.fillStyle = '#92400e'; for (let k = 0; k < 5; k++) { c.beginPath(); c.arc(o.x + 16 + hash(o.x + k) * (o.w - 32), o.y + 16 + hash(o.y + k + 5) * (o.h - 32), 5, 0, 7); c.fill(); } c.strokeStyle = '#7f1d1d'; c.lineWidth = 4; c.beginPath(); c.moveTo(o.x + o.w - 6, o.y + 12); c.lineTo(o.x + o.w + 10, o.y + 4); c.moveTo(o.x + o.w - 6, o.y + o.h - 12); c.lineTo(o.x + o.w + 10, o.y + o.h - 4); c.stroke(); break;
      case 'raft': c.strokeStyle = '#f59e0b'; c.lineWidth = 7; g2(c, o.x + 7, o.y + 7, o.w - 14, o.h - 14, 12); c.stroke(); c.fillStyle = '#7dd3fc'; g2(c, o.x + 15, o.y + 15, o.w - 30, o.h - 30, 8); c.fill(); c.fillStyle = '#fff'; c.beginPath(); c.arc(cx, cy, 5, 0, 7); c.fill(); break;
      case 'shelter': c.fillStyle = 'rgba(255,255,255,.55)'; g2(c, o.x + 5, o.y + 5, o.w - 10, o.h - 10, 6); c.fill(); c.strokeStyle = '#0369a1'; c.lineWidth = 3; for (let x = o.x + 5; x <= o.x + o.w - 4; x += Math.max(24, (o.w - 10) / 3)) { c.beginPath(); c.moveTo(x, o.y + 5); c.lineTo(x, o.y + o.h - 5); c.stroke(); } c.fillStyle = '#0369a1'; c.fillRect(o.x + 8, o.y + o.h - 14, o.w - 16, 6); break;
      case 'lamp': c.fillStyle = 'rgba(253,224,71,.4)'; c.beginPath(); c.arc(cx, cy, Math.min(o.w, o.h) / 2 - 3, 0, 7); c.fill(); c.fillStyle = '#334155'; c.beginPath(); c.arc(cx, cy, 9, 0, 7); c.fill(); c.fillStyle = '#fde047'; c.beginPath(); c.arc(cx, cy, 4, 0, 7); c.fill(); break;
      case 'cart': for (let k = 0; k < 6; k++) { c.fillStyle = k % 2 ? '#fff' : '#dc2626'; c.fillRect(o.x + 4 + k * (o.w - 8) / 6, o.y + 4, (o.w - 8) / 6, o.h * 0.55); } c.fillStyle = '#334155'; c.beginPath(); c.arc(o.x + 14, o.y + o.h - 10, 6, 0, 7); c.arc(o.x + o.w - 14, o.y + o.h - 10, 6, 0, 7); c.fill(); break;
      case 'towels': for (let k = 0; k < 4; k++) { c.fillStyle = k % 2 ? '#ffffff' : '#f97316'; c.fillRect(o.x + 6, o.y + 6 + k * (o.h - 12) / 4, o.w - 12, (o.h - 12) / 4); } break;
      case 'cooler': c.fillStyle = '#fff'; g2(c, o.x + 5, o.y + 5, o.w - 10, o.h * 0.42, 6); c.fill(); c.fillStyle = '#fca5a5'; c.fillRect(cx - 4, cy - 2, 8, 8); break;
      case 'hedge': c.fillStyle = '#16a34a'; for (let i = 0; i < Math.max(4, Math.floor(o.w * o.h / 300)); i++) { c.beginPath(); c.arc(o.x + 8 + hash(o.x + i) * (o.w - 16), o.y + 8 + hash(o.y + i + 3) * (o.h - 16), 7, 0, 7); c.fill(); } break;
      case 'flowers': for (let i = 0; i < Math.max(5, Math.floor(o.w * o.h / 260)); i++) { c.fillStyle = ['#f472b6', '#fde047', '#ffffff', '#fb923c'][i % 4]; c.beginPath(); c.arc(o.x + 8 + hash(o.x + i + 1) * (o.w - 16), o.y + 8 + hash(o.y + i + 7) * (o.h - 16), 4.5, 0, 7); c.fill(); } break;
      case 'shed': c.fillStyle = '#92400e'; c.fillRect(o.x + 4, o.y + 4, o.w - 8, 10); c.strokeStyle = 'rgba(255,255,255,.6)'; c.lineWidth = 2; for (let x = o.x + 14; x < o.x + o.w - 6; x += 16) { c.beginPath(); c.moveTo(x, o.y + 16); c.lineTo(x, o.y + o.h - 6); c.stroke(); } break;
      case 'bin': c.fillStyle = '#64748b'; c.beginPath(); c.arc(cx, cy, Math.min(o.w, o.h) / 2 - 6, 0, 7); c.fill(); c.fillStyle = '#cbd5e1'; c.beginPath(); c.arc(cx, cy, Math.min(o.w, o.h) / 2 - 12, 0, 7); c.fill(); break;
      case 'castle': c.fillStyle = '#e8b865'; for (const [dx, dy] of [[0.2, 0.25], [0.8, 0.25], [0.2, 0.75], [0.8, 0.75]]) { c.beginPath(); c.arc(o.x + o.w * dx, o.y + o.h * dy, 9, 0, 7); c.fill(); } c.fillStyle = '#ef4444'; c.beginPath(); c.moveTo(cx, cy - 12); c.lineTo(cx + 12, cy - 4); c.lineTo(cx, cy + 2); c.fill(); break;
      case 'rock': c.fillStyle = '#6b7280'; c.beginPath(); c.moveTo(o.x + 10, o.y + o.h - 8); c.lineTo(o.x + o.w * 0.35, o.y + 8); c.lineTo(o.x + o.w * 0.75, o.y + 14); c.lineTo(o.x + o.w - 8, o.y + o.h - 12); c.closePath(); c.fill(); break;
      case 'boat': c.fillStyle = '#ffffff'; g2(c, o.x + 6, o.y + o.h / 2 - 7, o.w - 12, 14, 7); c.fill(); c.fillStyle = '#f97316'; c.fillRect(o.x + 16, o.y + o.h / 2 - 3, o.w - 32, 6); break;
      case 'tube': c.strokeStyle = '#fff'; c.lineWidth = 8; c.beginPath(); c.arc(cx, cy, Math.min(o.w, o.h) / 2 - 12, 0, 7); c.stroke(); c.strokeStyle = '#f97316'; c.setLineDash([12, 12]); c.beginPath(); c.arc(cx, cy, Math.min(o.w, o.h) / 2 - 12, 0, 7); c.stroke(); break;
      case 'cabana': for (let k = 0; k < 6; k++) { c.fillStyle = k % 2 ? '#fff' : '#f97316'; c.fillRect(o.x + 4 + k * (o.w - 8) / 6, o.y + 4, (o.w - 8) / 6, o.h - 8); } break;
      case 'palm': c.fillStyle = '#15803d'; for (let k = 0; k < 7; k++) { const a = k * 0.9 + t * 0.2; c.beginPath(); c.ellipse(cx + Math.cos(a) * 11, cy + Math.sin(a) * 11, 13, 5, a, 0, 7); c.fill(); } c.fillStyle = '#92400e'; c.beginPath(); c.arc(cx, cy, 4, 0, 7); c.fill(); break;
      default: break;
    }
    c.restore();
  }
  function waveArt(c, L, t) {
    const w = L.wave; if (!w || w.st === 0) return; c.save();
    const len = w.axis === 'x' ? H : W, edge = w.dir > 0 ? 0 : (w.axis === 'x' ? W : H);
    if (w.st === 1) { c.strokeStyle = 'rgba(249,115,22,' + (0.5 + Math.sin(t * 24) * 0.35) + ')'; c.lineWidth = 8; c.setLineDash([16, 10]); c.beginPath(); if (w.axis === 'x') { c.moveTo(edge === 0 ? 16 : W - 16, 0); c.lineTo(edge === 0 ? 16 : W - 16, H); } else { c.moveTo(0, edge === 0 ? 16 : H - 16); c.lineTo(W, edge === 0 ? 16 : H - 16); } c.stroke(); c.setLineDash([]); c.fillStyle = '#f97316'; c.font = '700 30px sans-serif'; c.textAlign = 'center'; c.fillText(w.axis === 'x' ? (w.dir > 0 ? '»' : '«') : (w.dir > 0 ? '⌄' : '⌃'), w.axis === 'x' ? (edge === 0 ? 44 : W - 44) : W / 2, w.axis === 'x' ? H / 2 : (edge === 0 ? 48 : H - 30)); }
    else { const g = w.axis === 'x' ? c.createLinearGradient(w.pos - 45, 0, w.pos + 45, 0) : c.createLinearGradient(0, w.pos - 45, 0, w.pos + 45); const lead = w.dir > 0 ? 1 : 0; g.addColorStop(0, w.dir > 0 ? 'rgba(34,211,238,0)' : 'rgba(255,255,255,.95)'); g.addColorStop(w.dir > 0 ? 0.6 : 0.4, 'rgba(34,211,238,.85)'); g.addColorStop(1, w.dir > 0 ? 'rgba(255,255,255,.95)' : 'rgba(34,211,238,0)'); void lead; c.fillStyle = g; if (w.axis === 'x') c.fillRect(w.pos - 45, 0, 90, H); else c.fillRect(0, w.pos - 45, W, 90); c.fillStyle = '#fff'; for (let i = 0; i < 18; i++) { const k = i / 18 * len + ((t * 60) % 30); c.beginPath(); if (w.axis === 'x') c.arc(w.pos + w.dir * 38, k % H, 6 + (i % 3) * 2, 0, 7); else c.arc(k % W, w.pos + w.dir * 38, 6 + (i % 3) * 2, 0, 7); c.fill(); } }
    c.restore();
  }
  function rainArt(c, t) {
    c.save(); c.fillStyle = 'rgba(51,65,85,.10)'; c.fillRect(0, 0, W, H); c.strokeStyle = 'rgba(255,255,255,.55)'; c.lineWidth = 1.6;
    for (let i = 0; i < 90; i++) { const x = (hash(i) * (W + 120) + t * 140) % (W + 120) - 40, y = (hash(i + 77) * H + t * 520 + i * 13) % H; c.beginPath(); c.moveTo(x, y); c.lineTo(x - 7, y + 20); c.stroke(); }
    c.restore();
  }

  function dropArt(c, b, t) {
    const R = b.r || 46, col = b.skin === 'bolt' ? '250,204,21' : b.skin === 'rain' ? '14,165,233' : b.skin === 'cannon' ? '8,47,73' : '249,115,22';
    if (b.t < 1.2) {
      const k = b.t / 1.2; c.strokeStyle = 'rgba(' + col + ',' + (0.3 + k * 0.6) + ')'; c.lineWidth = 3; c.beginPath(); c.arc(b.x, b.y, R, 0, 7); c.stroke(); c.fillStyle = 'rgba(' + col + ',' + k * 0.18 + ')'; c.beginPath(); c.arc(b.x, b.y, R * k, 0, 7); c.fill(); const by = b.y - (1 - k) * 260;
      if (b.skin === 'balloon') { c.fillStyle = '#f97316'; c.beginPath(); c.ellipse(b.x, by, 11, 13, 0, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(b.x - 3, by - 4, 3, 4, 0, 0, 7); c.fill(); }
      else if (b.skin === 'cannon') { c.fillStyle = '#0f172a'; c.beginPath(); c.arc(b.x, by, 13, 0, 7); c.fill(); c.fillStyle = '#38bdf8'; c.beginPath(); c.arc(b.x - 4, by - 4, 4, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.8)'; for (let i = 0; i < 3; i++) { c.beginPath(); c.arc(b.x - 14 + i * 14, by - 22 - i * 4, 3, 0, 7); c.fill(); } }
      else if (b.skin === 'rain') { c.fillStyle = '#38bdf8'; c.beginPath(); c.moveTo(b.x, by - 16); c.quadraticCurveTo(b.x + 11, by + 2, b.x, by + 10); c.quadraticCurveTo(b.x - 11, by + 2, b.x, by - 16); c.fill(); }
      else { c.strokeStyle = '#fde047'; c.lineWidth = 5; c.lineJoin = 'round'; c.beginPath(); c.moveTo(b.x + 8, by - 30); c.lineTo(b.x - 6, by - 4); c.lineTo(b.x + 5, by - 4); c.lineTo(b.x - 9, by + 24); c.stroke(); }
    } else if (b.t < 1.55) { c.fillStyle = b.skin === 'bolt' ? 'rgba(254,240,138,.7)' : 'rgba(103,232,249,.5)'; c.beginPath(); c.arc(b.x, b.y, R, 0, 7); c.fill(); }
  }
  function moversArt(c, L, t) {
    L.walkers.forEach((w) => { c.save(); c.translate(w.x, w.y); c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(3, 9, 20, 15, 0, 0, 7); c.fill(); c.fillStyle = 'rgba(103,232,249,.55)'; for (let i = 1; i <= 4; i++) { c.beginPath(); c.arc(w.face * (20 + i * 9), Math.sin(t * 8 + i) * 4, 5 + i, 0, 7); c.fill(); } c.fillStyle = '#16a34a'; c.beginPath(); c.arc(0, 0, 19, 0, 7); c.fill(); c.fillStyle = '#fde68a'; c.beginPath(); c.ellipse(0, -2, 24, 8, 0, 0, 7); c.fill(); c.fillStyle = '#fcd34d'; c.beginPath(); c.arc(0, -3, 10, 0, 7); c.fill(); c.fillStyle = '#0891b2'; g2(c, w.face * 12 - 8, 4, 16, 11, 4); c.fill(); c.strokeStyle = '#0891b2'; c.lineWidth = 3; c.beginPath(); c.moveTo(w.face * 20, 8); c.lineTo(w.face * 30, 2); c.stroke(); c.restore(); });
    L.balls.forEach((b) => { c.save(); c.translate(b.x, b.y); c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(3, 8, b.r, b.r * 0.7, 0, 0, 7); c.fill(); c.rotate(b.rot); for (let k = 0; k < 6; k++) { c.fillStyle = k % 2 ? '#ffffff' : b.col; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, b.r, k * 1.0472, (k + 1) * 1.0472); c.closePath(); c.fill(); } c.fillStyle = '#ffffff'; c.beginPath(); c.arc(0, 0, 3.5, 0, 7); c.fill(); c.restore(); });
    L.ducks.forEach((d) => { c.save(); c.translate(d.x, d.y + Math.sin(d.ph) * 2); const f = d.vx > 0 ? 1 : -1; c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(2, 9, 17, 11, 0, 0, 7); c.fill(); c.fillStyle = '#fde047'; c.beginPath(); c.ellipse(0, 2, 17, 12, 0, 0, 7); c.fill(); c.beginPath(); c.arc(f * 9, -6, 8, 0, 7); c.fill(); c.fillStyle = '#fb923c'; c.beginPath(); c.moveTo(f * 16, -6); c.lineTo(f * 25, -4); c.lineTo(f * 16, -1); c.fill(); c.fillStyle = '#0f172a'; c.beginPath(); c.arc(f * 11, -8, 1.8, 0, 7); c.fill(); c.fillStyle = '#facc15'; c.beginPath(); c.ellipse(-f * 4, 4, 8, 5, 0, 0, 7); c.fill(); c.restore(); });
  }

  function loadLevel(g, n) { const S = g.S; S.L = makeLevel(n); S.p = { x: START.x, y: START.y, vx: 0, vy: 0, inv: 1.2, wet: 0, face: 1, step: 0 }; S.sliding = 0; S.bannerT = 2.2; }
  window.GameKit.splashJump = (g, n) => { loadLevel(g, n); g.S.p.inv = 5; };   // for testing: go straight to a level
  window.GameKit.splash = (onClose) => window.GameKit.run({
    title: ["Don't Get", 'Splashed'], sub: 'Cross the playground and go down the slide, without getting splashed!', bestKey: 'vida_splash_best', unit: ' levels', onClose,
    help: ['Walk with the arrow keys or WASD (or hold the mouse down and walk toward it)', 'Dodge sprinklers, water guns, splash pads and balloons  ·  Reach the slide ladder to win the level'],
    start(g) { g.S = { lives: 3, mouseDown: false }; loadLevel(g, 1); g.say('Reach the slide!', 1.6); },
    down(g) { g.S.mouseDown = true; }, up(g) { g.S.mouseDown = false; },
    update(g, dt) {
      const S = g.S, L = S.L, p = S.p, m = g.mouse; S.bannerT = Math.max(0, S.bannerT - dt); p.inv = Math.max(0, p.inv - dt); p.wet = Math.max(0, p.wet - dt * 0.5);
      if (S.sliding) { S.sliding += dt; if (S.sliding > 1.25) { g.score = L.n; g.say('Level ' + L.n + ' beaten!', 1.2); g.tone(880, 0.3, 'sine', 0.08); g.burst(L.slide.x, L.slide.y, 30, ['#f97316', '#22d3ee', '#ffffff'], 380); loadLevel(g, L.n + 1); } return; }
      // walking
      let ax = 0, ay = 0; if (g.keys.ArrowLeft || g.keys.a) ax -= 1; if (g.keys.ArrowRight || g.keys.d) ax += 1; if (g.keys.ArrowUp || g.keys.w) ay -= 1; if (g.keys.ArrowDown || g.keys.s) ay += 1;
      if (!ax && !ay && S.mouseDown && m) { const dx = m.x - p.x, dy = m.y - p.y, d = Math.hypot(dx, dy); if (d > 12) { ax = dx / d; ay = dy / d; } }
      const l = Math.hypot(ax, ay) || 1; let sp = 225; const inZ = (k) => L.zones.find((z) => z.kind === k && p.x > z.x && p.x < z.x + z.w && p.y > z.y && p.y < z.y + z.h); if (inZ('mud')) sp *= 0.5; ax = ax / l * sp; ay = ay / l * sp;
      if (L.th.slippery) { p.vx += (ax - p.vx) * Math.min(1, dt * 3.4); p.vy += (ay - p.vy) * Math.min(1, dt * 3.4); ax = p.vx; ay = p.vy; }
      const cur = inZ('current'); if (cur) { ax += cur.dx * 120; ay += cur.dy * 120; }
      ax *= dt; ay *= dt; p.step += (Math.abs(ax) + Math.abs(ay)) * 0.09; if (ax) p.face = ax > 0 ? 1 : -1;
      if (!hitsRect(L, p.x + ax, p.y, PR)) p.x = clamp(p.x + ax, PR, W - PR); else p.vx = 0; if (!hitsRect(L, p.x, p.y + ay, PR)) p.y = clamp(p.y + ay, PR + 4, H - PR); else p.vy = 0;
      if (Math.hypot(p.x - L.slide.x, p.y - L.slide.y) < 36) { S.sliding = 0.001; g.tone(500, 0.5, 'triangle', 0.06); return; }
      // sprinklers: a jet that sweeps around, on for a while, then off
      L.spr.forEach((s) => { s.a += s.sp * dt; s.on = (s.on + dt) % s.per; s.jet = s.on < s.per - 0.9; if (s.jet) { for (let k = 1; k <= 6; k++) { const d = s.len * k / 6, jx = s.x + Math.cos(s.a) * d, jy = s.y + Math.sin(s.a) * d; if (Math.hypot(p.x - jx, p.y - jy) < PR + 9) ouch(g); } } });
      // kids with water guns: they aim, you see a warning line, then the water flies
      L.kids.forEach((k) => { k.t -= dt; const d = Math.hypot(p.x - k.x, p.y - k.y), see = d < 470 && !blocked(L, k.x, k.y, p.x, p.y); if (k.tele > 0) { k.tele -= dt; if (k.tele <= 0) { for (let j = -1; j <= 1; j += 1) { const a = k.aim + j * 0.07; L.proj.push({ x: k.x, y: k.y, vx: Math.cos(a) * 285, vy: Math.sin(a) * 285, life: 2.2 }); } g.tone(380, 0.1, 'triangle', 0.04); } } else if (k.t <= 0 && see) { k.aim = Math.atan2(p.y - k.y, p.x - k.x); k.tele = 0.75; k.t = Math.max(1.5, 3.2 - L.n * 0.1) + Math.random(); } });
      for (let i = L.proj.length - 1; i >= 0; i--) { const q = L.proj[i]; q.x += q.vx * dt; q.y += q.vy * dt; q.life -= dt; if (q.life <= 0 || q.x < 0 || q.x > W || q.y < 0 || q.y > H || L.obst.some((o) => q.x > o.x && q.x < o.x + o.w && q.y > o.y && q.y < o.y + o.h)) { g.burst(q.x, q.y, 3, ['#a5f3fc', '#fff'], 90); L.proj.splice(i, 1); continue; } if (Math.hypot(p.x - q.x, p.y - q.y) < PR + 6) { ouch(g); L.proj.splice(i, 1); } }
      // splash pads: quiet, then a ring warns you, then a burst
      L.pads.forEach((d) => { d.t += dt; const cyc = 3.4; const ph = d.t % cyc; d.ph = ph < 1.6 ? 0 : ph < 2.5 ? 1 : 2; d.k = d.ph === 1 ? (ph - 1.6) / 0.9 : d.ph === 2 ? (ph - 2.5) / 0.9 : 0; if (d.ph === 2 && d.k < 0.8 && Math.hypot(p.x - d.x, p.y - d.y) < d.r + PR - 6) ouch(g); });
      // movers that belong to one level type
      L.walkers.forEach((w) => { const len = Math.hypot(w.bx - w.ax, w.by - w.ay); w.k += w.dir * w.sp * dt / len; if (w.k >= 1) { w.k = 1; w.dir = -1; } else if (w.k <= 0) { w.k = 0; w.dir = 1; } const nx = w.ax + (w.bx - w.ax) * w.k; if (Math.abs(nx - w.x) > 0.01) w.face = nx > w.x ? 1 : -1; w.x = nx; w.y = w.ay + (w.by - w.ay) * w.k; if (Math.hypot(p.x - w.x, p.y - w.y) < 24 + PR - 4) ouch(g); });
      L.balls.forEach((b) => { b.rot += dt * 4; let nx = b.x + b.vx * dt, ny = b.y + b.vy * dt; if (nx < b.r || nx > W - b.r || hitsRect(L, nx, b.y, b.r)) { b.vx = -b.vx; nx = b.x; } if (ny < b.r + 4 || ny > H - b.r || hitsRect(L, b.x, ny, b.r)) { b.vy = -b.vy; ny = b.y; } b.x = nx; b.y = ny; if (Math.hypot(p.x - b.x, p.y - b.y) < b.r + PR - 3) ouch(g); });
      L.ducks.forEach((d) => { d.x += d.vx * dt; d.ph += dt * 3; if (d.vx > 0 && d.x > W + 30) d.x = -30; if (d.vx < 0 && d.x < -30) d.x = W + 30; if (Math.hypot(p.x - d.x, p.y - d.y) < d.r + PR - 3) ouch(g); });
      // beach waves: a warning at one edge, then a wall of water sweeps across
      if (L.wave) { const w = L.wave; w.t -= dt;
        if (w.st === 0 && w.t <= 0) { w.st = 1; w.t = 1.5; w.axis = Math.random() < 0.55 ? 'x' : 'y'; w.dir = Math.random() < 0.5 ? 1 : -1; g.tone(300, 0.4, 'sine', 0.04); }
        else if (w.st === 1 && w.t <= 0) { w.st = 2; w.pos = w.dir > 0 ? -60 : (w.axis === 'x' ? W : H) + 60; g.tone(160, 0.6, 'sawtooth', 0.04); }
        else if (w.st === 2) { w.pos += w.dir * 430 * dt; const d = w.axis === 'x' ? p.x : p.y; if (Math.abs(d - w.pos) < 45 + PR - 6) ouch(g); if (w.dir > 0 ? w.pos > (w.axis === 'x' ? W : H) + 70 : w.pos < -70) { w.st = 0; w.t = Math.max(2.2, 5.2 - L.n * 0.2) + Math.random() * 1.2; } } }
      // balloons (and raindrops on a rainy day)
      const dr = L.th.drop; if (dr && L.n >= dr.from) { L.balT -= dt; if (L.balT <= 0) { L.balT = Math.max(dr.skin === 'rain' ? 0.8 : 1.4, 3.8 - L.n * 0.18) * dr.rate * (0.7 + Math.random() * 0.6); const tx = Math.random() < 0.6 ? clamp(p.x + (Math.random() - 0.5) * 160, 40, W - 40) : 80 + Math.random() * (W - 160), ty = Math.random() < 0.6 ? clamp(p.y + (Math.random() - 0.5) * 160, 40, H - 40) : 60 + Math.random() * (H - 120); const bolt = dr.skin === 'rain' && Math.random() < 0.16; L.balloons.push({ x: tx, y: ty, t: 0, skin: bolt ? 'bolt' : dr.skin, r: bolt ? 72 : 46 }); } }
      for (let i = L.balloons.length - 1; i >= 0; i--) { const b = L.balloons[i]; b.t += dt; if (b.t > 1.2 && b.t < 1.55 && !b.hit && Math.hypot(p.x - b.x, p.y - b.y) < (b.r || 46) + PR - 8) { b.hit = 1; ouch(g); } if (b.t > 1.2 && !b.burst) { b.burst = 1; g.burst(b.x, b.y, 22, ['#f97316', '#fff', '#22d3ee'], 300); g.tone(240, 0.2, 'sawtooth', 0.04); } if (b.t > 1.8) L.balloons.splice(i, 1); }
    },
    draw(g) {
      const c = g.c, S = g.S, t = g.t; const L = S.L || (S.L = makeLevel(1)), p = S.p || (S.p = { x: START.x, y: START.y, inv: 0, wet: 0, face: 1, step: 0 });
      // the ground: pale tiles
      const th = L.th; c.fillStyle = th.bg; c.fillRect(0, 0, W, H); for (let x = 0; x < COLS; x++) for (let y = 0; y < ROWS; y++) { if ((x + y) % 2) { c.fillStyle = th.tile; c.fillRect(x * CELL, y * CELL + OY, CELL, CELL); } }
      c.strokeStyle = th.grid; c.lineWidth = 1; for (let x = 0; x <= COLS; x++) { c.beginPath(); c.moveTo(x * CELL, 0); c.lineTo(x * CELL, H); c.stroke(); }
      groundArt(c, th, t); L.zones.forEach((z) => zoneArt(c, z, t));
      // start mat and the slide
      c.fillStyle = '#22d3ee'; g.rr(START.x - 46, START.y - 36, 92, 72, 14); c.fill(); c.fillStyle = '#ffffff'; c.font = g.font(700, 14); c.textAlign = 'center'; c.fillText('START', START.x, START.y + 5);
      const sl = L.slide; c.save(); c.translate(sl.x, sl.y); c.fillStyle = 'rgba(8,80,110,.18)'; c.beginPath(); c.ellipse(6, 10, 62, 56, 0, 0, 7); c.fill();
      for (let k = 0; k < 14; k++) { const a = k / 14 * 6.2832 + 0.2; c.strokeStyle = k % 2 ? '#fb923c' : '#f97316'; c.lineWidth = 22; c.lineCap = 'butt'; c.beginPath(); c.arc(0, 0, 44, a, a + 0.5); c.stroke(); } c.strokeStyle = 'rgba(255,255,255,.55)'; c.lineWidth = 4; c.beginPath(); c.arc(0, 0, 50, 0.3, 5.5); c.stroke();
      c.fillStyle = '#22d3ee'; g.rr(-22, -22, 44, 44, 10); c.fill(); c.strokeStyle = '#ffffff'; c.lineWidth = 3; for (let k = -1; k <= 1; k++) { c.beginPath(); c.moveTo(-14, k * 11); c.lineTo(14, k * 11); c.stroke(); } c.fillStyle = '#0c2f3f'; c.font = g.font(700, 10); c.fillText('SLIDE', 0, 36); c.restore();
      // splash pads
      L.pads.forEach((d) => { c.fillStyle = 'rgba(34,211,238,.25)'; c.beginPath(); c.arc(d.x, d.y, 18, 0, 7); c.fill(); c.strokeStyle = '#22d3ee'; c.lineWidth = 3; c.beginPath(); c.arc(d.x, d.y, 18, 0, 7); c.stroke(); for (let k = 0; k < 6; k++) { c.fillStyle = '#fff'; c.beginPath(); c.arc(d.x + Math.cos(k) * 9, d.y + Math.sin(k) * 9, 2.5, 0, 7); c.fill(); }
        if (d.ph === 1) { c.strokeStyle = 'rgba(249,115,22,' + (0.35 + d.k * 0.5) + ')'; c.lineWidth = 4; c.setLineDash([8, 6]); c.beginPath(); c.arc(d.x, d.y, d.r, 0, 7); c.stroke(); c.setLineDash([]); c.fillStyle = 'rgba(249,115,22,' + d.k * 0.25 + ')'; c.beginPath(); c.arc(d.x, d.y, d.r * d.k, 0, 7); c.fill(); }
        if (d.ph === 2 && d.k < 0.85) { c.fillStyle = 'rgba(103,232,249,.5)'; c.beginPath(); c.arc(d.x, d.y, d.r, 0, 7); c.fill(); c.fillStyle = '#ffffff'; for (let k = 0; k < 12; k++) { const a = k * 0.52 + t * 3, rr = d.r * (0.3 + 0.7 * ((k * 37) % 10) / 10); c.beginPath(); c.arc(d.x + Math.cos(a) * rr, d.y + Math.sin(a) * rr - d.k * 14, 3.5, 0, 7); c.fill(); } } });
      // balloon landing rings
      L.balloons.forEach((b) => dropArt(c, b, t));
      // equipment
      L.obst.forEach((o) => { c.fillStyle = 'rgba(8,80,110,.18)'; g.rr(o.x + 4, o.y + 7, o.w, o.h, 8); c.fill(); const col = { bench: '#22d3ee', crate: '#f97316', fence: '#ffffff', sand: '#fde7c2', swing: '#7dd3fc', lounger: '#ffffff', parasol: '#fde047', towels: '#7dd3fc', cooler: '#ef4444', hedge: '#4ade80', flowers: '#86efac', shed: '#c08457', wheelbarrow: '#dc2626', bin: '#94a3b8', shelter: '#bae6fd', lamp: '#e2e8f0', cart: '#f87171', driftwood: '#b45309', raft: '#fde68a', castle: '#f5d08a', rock: '#9ca3af', boat: '#38bdf8', tube: '#fb923c', cabana: '#22d3ee', palm: '#86efac' }[o.type]; c.fillStyle = col; g.rr(o.x, o.y, o.w, o.h, 8); c.fill(); c.strokeStyle = o.type === 'fence' ? '#22d3ee' : 'rgba(255,255,255,.7)'; c.lineWidth = 3; g.rr(o.x + 3, o.y + 3, o.w - 6, o.h - 6, 6); c.stroke();
        if (o.type === 'fence') { c.strokeStyle = '#f97316'; c.lineWidth = 3; for (let x = o.x + 10; x < o.x + o.w - 4; x += 14) { c.beginPath(); c.moveTo(x, o.y + 6); c.lineTo(x, o.y + o.h - 6); c.stroke(); } } else if (o.type === 'crate') { c.strokeStyle = 'rgba(255,255,255,.75)'; c.lineWidth = 3; c.beginPath(); c.moveTo(o.x + 8, o.y + 8); c.lineTo(o.x + o.w - 8, o.y + o.h - 8); c.moveTo(o.x + o.w - 8, o.y + 8); c.lineTo(o.x + 8, o.y + o.h - 8); c.stroke(); } else if (o.type === 'sand') { c.fillStyle = 'rgba(249,115,22,.25)'; for (let k = 0; k < 8; k++) { c.beginPath(); c.arc(o.x + 12 + (k * 23) % Math.max(20, o.w - 20), o.y + 12 + (k * 17) % Math.max(14, o.h - 20), 4, 0, 7); c.fill(); } } });
      L.obst.forEach((o) => obstArt(c, o, t));
      // sprinklers and their jets
      L.spr.forEach((s) => { c.fillStyle = '#0891b2'; c.beginPath(); c.arc(s.x, s.y, 15, 0, 7); c.fill(); c.fillStyle = '#ffffff'; c.beginPath(); c.arc(s.x, s.y, 6, 0, 7); c.fill(); c.strokeStyle = '#f97316'; c.lineWidth = 4; c.beginPath(); c.arc(s.x, s.y, 15, 0, 7); c.stroke();
        const warn = !s.jet; if (s.jet) { for (let k = 1; k <= 26; k++) { const d = s.len * k / 26, jx = s.x + Math.cos(s.a) * d, jy = s.y + Math.sin(s.a) * d, r = 3 + (k / 26) * 7; c.fillStyle = k % 2 ? 'rgba(103,232,249,.85)' : 'rgba(255,255,255,.9)'; c.beginPath(); c.arc(jx + Math.sin(t * 9 + k) * 2, jy + Math.cos(t * 9 + k) * 2, r, 0, 7); c.fill(); } } else { c.strokeStyle = 'rgba(103,232,249,.5)'; c.lineWidth = 2; c.setLineDash([4, 6]); c.beginPath(); c.arc(s.x, s.y, 20, 0, 7); c.stroke(); c.setLineDash([]); } });
      // kids
      L.kids.forEach((k) => { if (k.tele > 0) { c.strokeStyle = 'rgba(249,115,22,' + (0.35 + Math.sin(t * 30) * 0.3) + ')'; c.lineWidth = 3; c.setLineDash([10, 8]); c.beginPath(); c.moveTo(k.x, k.y); c.lineTo(k.x + Math.cos(k.aim) * 520, k.y + Math.sin(k.aim) * 520); c.stroke(); c.setLineDash([]); }
        c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(k.x + 3, k.y + 8, 20, 16, 0, 0, 7); c.fill(); c.fillStyle = k.skin; c.beginPath(); c.arc(k.x, k.y, 18, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.5)'; c.beginPath(); c.ellipse(k.x - 5, k.y - 7, 6, 3.5, -0.5, 0, 7); c.fill(); const a = k.tele > 0 ? k.aim : Math.atan2(p.y - k.y, p.x - k.x); c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineCap = 'round'; c.beginPath(); c.moveTo(k.x, k.y); c.lineTo(k.x + Math.cos(a) * 28, k.y + Math.sin(a) * 28); c.stroke(); c.fillStyle = '#f97316'; c.beginPath(); c.arc(k.x + Math.cos(a) * 30, k.y + Math.sin(a) * 30, 5, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(k.x + Math.cos(a) * 7 - Math.sin(a) * 6, k.y + Math.sin(a) * 7 + Math.cos(a) * 6, 2.2, 0, 7); c.arc(k.x + Math.cos(a) * 7 + Math.sin(a) * 6, k.y + Math.sin(a) * 7 - Math.cos(a) * 6, 2.2, 0, 7); c.fill(); });
      L.proj.forEach((q) => { c.fillStyle = '#67e8f9'; c.beginPath(); c.arc(q.x, q.y, 7, 0, 7); c.fill(); c.fillStyle = '#fff'; c.beginPath(); c.arc(q.x - 2, q.y - 2, 2.5, 0, 7); c.fill(); });
      moversArt(c, L, t);
      // you
      if (!S.sliding || S.sliding < 1.2) { let px = p.x, py = p.y, sc = 1; if (S.sliding) { const k = Math.min(1, S.sliding / 1.2), a = 0.5 + k * 9; px = L.slide.x + Math.cos(a) * 44 * (1 - k * 0.6); py = L.slide.y + Math.sin(a) * 44 * (1 - k * 0.6); sc = 1 - k * 0.5; }
        c.save(); c.translate(px, py); c.scale(sc, sc); c.globalAlpha = p.inv > 0 && Math.floor(t * 14) % 2 ? 0.45 : 1; c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(3, 9, 16, 12, 0, 0, 7); c.fill(); const bob = Math.sin(p.step) * 2.5; c.fillStyle = '#f97316'; c.beginPath(); c.ellipse(-7, 10 + bob, 5, 7, 0, 0, 7); c.ellipse(7, 10 - bob, 5, 7, 0, 0, 7); c.fill(); c.fillStyle = p.wet > 0 ? '#0891b2' : '#22d3ee'; c.beginPath(); c.arc(0, 0, 16, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-5, -7, 6, 3.5, -0.5, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-5 + p.face * 2, 1, 2.4, 0, 7); c.arc(5 + p.face * 2, 1, 2.4, 0, 7); c.fill(); if (p.wet > 0) { c.fillStyle = '#a5f3fc'; for (let k = 0; k < 4; k++) { c.beginPath(); c.arc(Math.cos(k * 1.7 + t * 5) * 14, 16 + Math.sin(k + t * 7) * 4 + k * 2, 2.4, 0, 7); c.fill(); } } c.restore(); }
      waveArt(c, L, t); if (th.rain) rainArt(c, t);
      // HUD
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('LEVEL', 110, 36); c.font = g.font(700, 34); c.fillText(String(L.n), 110, 70); c.font = g.font(700, 13); c.fillStyle = '#f97316'; c.fillText(th.name.toUpperCase(), 110, 90); c.fillStyle = '#0c2f3f'; c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('SPLASH-PROOF', W - 24, 36);
      for (let i = 0; i < 3; i++) { const x = W - 36 - i * 32, on = i < (S.lives == null ? 3 : S.lives); c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.4)'; c.beginPath(); c.moveTo(x, 44); c.bezierCurveTo(x + 13, 60, x + 11, 74, x, 74); c.bezierCurveTo(x - 11, 74, x - 13, 60, x, 44); c.fill(); }
      if (S.bannerT > 0 && g.mode === 'play' && !S.sliding) { c.globalAlpha = Math.min(1, S.bannerT); c.textAlign = 'center'; c.font = g.font(700, 40); c.fillStyle = '#fff'; c.strokeStyle = '#f97316'; c.lineWidth = 8; c.lineJoin = 'round'; c.strokeText('Level ' + L.n, W / 2, 210); c.fillText('Level ' + L.n, W / 2, 210); c.font = g.font(700, 24); c.lineWidth = 6; c.strokeText(th.name, W / 2, 248); c.fillText(th.name, W / 2, 248); c.font = g.font(700, 17); c.lineWidth = 5; c.strokeText(th.tip, W / 2, 280); c.fillText(th.tip, W / 2, 280); c.globalAlpha = 1; }
    }
  });
})();
