/* Vida games, part 6: Don't Get Splashed. A playground seen from above. Sprinklers sweep their jets around, kids with water guns aim at you, splash pads burst out of the ground and water balloons come down
   where the ring shows. Get to the slide and go down it to beat the level. Every level is generated from a seed, and it always has a way through. */
(function () {
  'use strict';
  const W = 960, H = 540, CELL = 40, COLS = 24, ROWS = 13, PR = 13, OY = 10;
  const mulberry = (a) => () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const START = { x: 70, y: H - 70 };

  // ---------- generating a level: equipment first (never blocking the way), then the water ----------
  function reachable(grid, sx, sy, tx, ty) {
    const seen = new Uint8Array(COLS * ROWS), q = [[sx, sy]]; seen[sy * COLS + sx] = 1;
    while (q.length) { const [x, y] = q.pop(); if (x === tx && y === ty) return true; [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(([dx, dy]) => { const nx = x + dx, ny = y + dy; if (nx >= 0 && ny >= 0 && nx < COLS && ny < ROWS && !grid[ny * COLS + nx] && !seen[ny * COLS + nx]) { seen[ny * COLS + nx] = 1; q.push([nx, ny]); } }); }
    return false;
  }
  function makeLevel(n) {
    const R = mulberry(n * 7919 + 13), rnd = (a, b) => a + R() * (b - a), L = { n, obst: [], spr: [], kids: [], pads: [], balloons: [], proj: [], balT: 3, slide: null };
    const grid = new Uint8Array(COLS * ROWS), sc = { x: Math.floor(START.x / CELL), y: Math.floor((START.y - OY) / CELL) };
    // the slide goes far from the start, on the top right side
    L.slide = { x: 640 + Math.floor(R() * 5) * 44 + 30, y: 90 + Math.floor(R() * 4) * 56 };
    const gs = { x: Math.floor(L.slide.x / CELL), y: Math.floor((L.slide.y - OY) / CELL) };
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) { grid[(gs.y + dy) * COLS + gs.x + dx] = 2; }
    const types = ['bench', 'crate', 'fence', 'sand', 'swing'], want = 6 + Math.min(6, Math.floor(n / 2)) + Math.floor(R() * 3);
    for (let tries = 0, got = 0; got < want && tries < 120; tries++) {
      const w = 1 + Math.floor(R() * 3), h = 1 + Math.floor(R() * 2), cx = 2 + Math.floor(R() * (COLS - 2 - w)), cy = Math.floor(R() * (ROWS - h)), near = (cx - sc.x) < 4 && (cy + h > sc.y - 3);
      if (near) continue; let clash = false; for (let x = cx - 1; x <= cx + w; x++) for (let y = cy - 1; y <= cy + h; y++) if (x >= 0 && y >= 0 && x < COLS && y < ROWS && grid[y * COLS + x]) clash = true; if (clash) continue;
      const test = grid.slice(); for (let x = cx; x < cx + w; x++) for (let y = cy; y < cy + h; y++) test[y * COLS + x] = 1; for (let x = gs.x - 1; x <= gs.x + 1; x++) for (let y = gs.y - 1; y <= gs.y + 1; y++) test[y * COLS + x] = 0;
      if (!reachable(test, sc.x, sc.y, gs.x, gs.y)) continue; for (let x = cx; x < cx + w; x++) for (let y = cy; y < cy + h; y++) grid[y * COLS + x] = 1; L.obst.push({ x: cx * CELL, y: cy * CELL + OY, w: w * CELL, h: h * CELL, type: types[Math.floor(R() * types.length)] }); got++;
    }
    const free = (px, py, r) => !L.obst.some((o) => px > o.x - r && px < o.x + o.w + r && py > o.y - r && py < o.y + o.h + r) && Math.hypot(px - START.x, py - START.y) > 150 && Math.hypot(px - L.slide.x, py - L.slide.y) > 120;
    const spot = (r) => { for (let i = 0; i < 60; i++) { const px = rnd(60, W - 60), py = rnd(60, H - 40); if (free(px, py, r)) return { x: px, y: py }; } return { x: W / 2, y: 100 }; };
    const nS = Math.min(5, 1 + Math.floor(n / 2)), nK = Math.min(4, Math.floor((n + 1) / 3) + (n > 1 ? 1 : 0)), nP = Math.min(7, 2 + Math.floor(n / 2));
    for (let i = 0; i < nS; i++) { const s = spot(30); L.spr.push({ x: s.x, y: s.y, a: R() * 6.28, sp: (0.9 + R() * 0.9 + n * 0.06) * (R() < 0.5 ? 1 : -1), len: 150 + R() * 90, on: 0, per: 2.8 + R() * 2 }); }
    for (let i = 0; i < nK; i++) { const s = spot(30); L.kids.push({ x: s.x, y: s.y, t: 1 + R() * 2, aim: 0, tele: 0, skin: ['#fb923c', '#22d3ee', '#fcd34d'][i % 3] }); }
    for (let i = 0; i < nP; i++) { const s = spot(40); L.pads.push({ x: s.x, y: s.y, t: R() * 3, ph: 0, r: 38 + R() * 10 }); }
    return L;
  }
  const hitsRect = (L, x, y, r) => L.obst.some((o) => x > o.x - r && x < o.x + o.w + r && y > o.y - r && y < o.y + o.h + r);
  function blocked(L, x1, y1, x2, y2) { for (let i = 1; i < 18; i++) { const x = x1 + (x2 - x1) * i / 18, y = y1 + (y2 - y1) * i / 18; if (L.obst.some((o) => x > o.x && x < o.x + o.w && y > o.y && y < o.y + o.h)) return true; } return false; }
  function ouch(g, why) { const S = g.S, p = S.p; if (p.inv > 0 || S.sliding) return; S.lives--; p.inv = 1.8; p.wet = 1; g.shake = 0.25; g.tone(200, 0.35, 'sawtooth', 0.06); g.burst(p.x, p.y, 20, ['#ffffff', '#22d3ee', '#a5f3fc'], 320); g.say(S.lives > 0 ? 'Splashed!' : 'Soaked!', 1); if (S.lives <= 0) g.over('You got soaked on level ' + S.L.n + '! Levels beaten: ' + g.score); }

  function loadLevel(g, n) { const S = g.S; S.L = makeLevel(n); S.p = { x: START.x, y: START.y, vx: 0, vy: 0, inv: 1.2, wet: 0, face: 1, step: 0 }; S.sliding = 0; S.bannerT = 2.2; }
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
      const l = Math.hypot(ax, ay) || 1, sp = 225; ax = ax / l * sp * dt; ay = ay / l * sp * dt; p.step += (Math.abs(ax) + Math.abs(ay)) * 0.09; if (ax) p.face = ax > 0 ? 1 : -1;
      if (!hitsRect(L, p.x + ax, p.y, PR)) p.x = clamp(p.x + ax, PR, W - PR); if (!hitsRect(L, p.x, p.y + ay, PR)) p.y = clamp(p.y + ay, PR + 4, H - PR);
      if (Math.hypot(p.x - L.slide.x, p.y - L.slide.y) < 36) { S.sliding = 0.001; g.tone(500, 0.5, 'triangle', 0.06); return; }
      // sprinklers: a jet that sweeps around, on for a while, then off
      L.spr.forEach((s) => { s.a += s.sp * dt; s.on = (s.on + dt) % s.per; s.jet = s.on < s.per - 0.9; if (s.jet) { for (let k = 1; k <= 6; k++) { const d = s.len * k / 6, jx = s.x + Math.cos(s.a) * d, jy = s.y + Math.sin(s.a) * d; if (Math.hypot(p.x - jx, p.y - jy) < PR + 9) ouch(g); } } });
      // kids with water guns: they aim, you see a warning line, then the water flies
      L.kids.forEach((k) => { k.t -= dt; const d = Math.hypot(p.x - k.x, p.y - k.y), see = d < 470 && !blocked(L, k.x, k.y, p.x, p.y); if (k.tele > 0) { k.tele -= dt; if (k.tele <= 0) { for (let j = -1; j <= 1; j += 1) { const a = k.aim + j * 0.07; L.proj.push({ x: k.x, y: k.y, vx: Math.cos(a) * 285, vy: Math.sin(a) * 285, life: 2.2 }); } g.tone(380, 0.1, 'triangle', 0.04); } } else if (k.t <= 0 && see) { k.aim = Math.atan2(p.y - k.y, p.x - k.x); k.tele = 0.75; k.t = Math.max(1.5, 3.2 - L.n * 0.1) + Math.random(); } });
      for (let i = L.proj.length - 1; i >= 0; i--) { const q = L.proj[i]; q.x += q.vx * dt; q.y += q.vy * dt; q.life -= dt; if (q.life <= 0 || q.x < 0 || q.x > W || q.y < 0 || q.y > H || L.obst.some((o) => q.x > o.x && q.x < o.x + o.w && q.y > o.y && q.y < o.y + o.h)) { g.burst(q.x, q.y, 3, ['#a5f3fc', '#fff'], 90); L.proj.splice(i, 1); continue; } if (Math.hypot(p.x - q.x, p.y - q.y) < PR + 6) { ouch(g); L.proj.splice(i, 1); } }
      // splash pads: quiet, then a ring warns you, then a burst
      L.pads.forEach((d) => { d.t += dt; const cyc = 3.4; const ph = d.t % cyc; d.ph = ph < 1.6 ? 0 : ph < 2.5 ? 1 : 2; d.k = d.ph === 1 ? (ph - 1.6) / 0.9 : d.ph === 2 ? (ph - 2.5) / 0.9 : 0; if (d.ph === 2 && d.k < 0.8 && Math.hypot(p.x - d.x, p.y - d.y) < d.r + PR - 6) ouch(g); });
      // balloons
      if (L.n >= 3) { L.balT -= dt; if (L.balT <= 0) { L.balT = Math.max(1.4, 3.8 - L.n * 0.18) * (0.7 + Math.random() * 0.6); const tx = Math.random() < 0.6 ? clamp(p.x + (Math.random() - 0.5) * 160, 40, W - 40) : 80 + Math.random() * (W - 160), ty = Math.random() < 0.6 ? clamp(p.y + (Math.random() - 0.5) * 160, 40, H - 40) : 60 + Math.random() * (H - 120); L.balloons.push({ x: tx, y: ty, t: 0 }); } }
      for (let i = L.balloons.length - 1; i >= 0; i--) { const b = L.balloons[i]; b.t += dt; if (b.t > 1.2 && b.t < 1.55 && !b.hit && Math.hypot(p.x - b.x, p.y - b.y) < 46 + PR - 8) { b.hit = 1; ouch(g); } if (b.t > 1.2 && !b.burst) { b.burst = 1; g.burst(b.x, b.y, 22, ['#f97316', '#fff', '#22d3ee'], 300); g.tone(240, 0.2, 'sawtooth', 0.04); } if (b.t > 1.8) L.balloons.splice(i, 1); }
    },
    draw(g) {
      const c = g.c, S = g.S, t = g.t; const L = S.L || (S.L = makeLevel(1)), p = S.p || (S.p = { x: START.x, y: START.y, inv: 0, wet: 0, face: 1, step: 0 });
      // the ground: pale tiles
      c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); for (let x = 0; x < COLS; x++) for (let y = 0; y < ROWS; y++) { if ((x + y) % 2) { c.fillStyle = 'rgba(6,182,212,.06)'; c.fillRect(x * CELL, y * CELL + OY, CELL, CELL); } }
      c.strokeStyle = 'rgba(6,182,212,.12)'; c.lineWidth = 1; for (let x = 0; x <= COLS; x++) { c.beginPath(); c.moveTo(x * CELL, 0); c.lineTo(x * CELL, H); c.stroke(); }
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
      L.balloons.forEach((b) => { if (b.t < 1.2) { const k = b.t / 1.2; c.strokeStyle = 'rgba(249,115,22,' + (0.3 + k * 0.6) + ')'; c.lineWidth = 3; c.beginPath(); c.arc(b.x, b.y, 46, 0, 7); c.stroke(); c.fillStyle = 'rgba(249,115,22,' + k * 0.18 + ')'; c.beginPath(); c.arc(b.x, b.y, 46 * k, 0, 7); c.fill(); const by = b.y - (1 - k) * 260; c.fillStyle = '#f97316'; c.beginPath(); c.ellipse(b.x, by, 11, 13, 0, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(b.x - 3, by - 4, 3, 4, 0, 0, 7); c.fill(); } else if (b.t < 1.55) { c.fillStyle = 'rgba(103,232,249,.5)'; c.beginPath(); c.arc(b.x, b.y, 46, 0, 7); c.fill(); } });
      // equipment
      L.obst.forEach((o) => { c.fillStyle = 'rgba(8,80,110,.18)'; g.rr(o.x + 4, o.y + 7, o.w, o.h, 8); c.fill(); const col = { bench: '#22d3ee', crate: '#f97316', fence: '#ffffff', sand: '#fde7c2', swing: '#7dd3fc' }[o.type]; c.fillStyle = col; g.rr(o.x, o.y, o.w, o.h, 8); c.fill(); c.strokeStyle = o.type === 'fence' ? '#22d3ee' : 'rgba(255,255,255,.7)'; c.lineWidth = 3; g.rr(o.x + 3, o.y + 3, o.w - 6, o.h - 6, 6); c.stroke();
        if (o.type === 'fence') { c.strokeStyle = '#f97316'; c.lineWidth = 3; for (let x = o.x + 10; x < o.x + o.w - 4; x += 14) { c.beginPath(); c.moveTo(x, o.y + 6); c.lineTo(x, o.y + o.h - 6); c.stroke(); } } else if (o.type === 'crate') { c.strokeStyle = 'rgba(255,255,255,.75)'; c.lineWidth = 3; c.beginPath(); c.moveTo(o.x + 8, o.y + 8); c.lineTo(o.x + o.w - 8, o.y + o.h - 8); c.moveTo(o.x + o.w - 8, o.y + 8); c.lineTo(o.x + 8, o.y + o.h - 8); c.stroke(); } else if (o.type === 'sand') { c.fillStyle = 'rgba(249,115,22,.25)'; for (let k = 0; k < 8; k++) { c.beginPath(); c.arc(o.x + 12 + (k * 23) % Math.max(20, o.w - 20), o.y + 12 + (k * 17) % Math.max(14, o.h - 20), 4, 0, 7); c.fill(); } } });
      // sprinklers and their jets
      L.spr.forEach((s) => { c.fillStyle = '#0891b2'; c.beginPath(); c.arc(s.x, s.y, 15, 0, 7); c.fill(); c.fillStyle = '#ffffff'; c.beginPath(); c.arc(s.x, s.y, 6, 0, 7); c.fill(); c.strokeStyle = '#f97316'; c.lineWidth = 4; c.beginPath(); c.arc(s.x, s.y, 15, 0, 7); c.stroke();
        const warn = !s.jet; if (s.jet) { for (let k = 1; k <= 26; k++) { const d = s.len * k / 26, jx = s.x + Math.cos(s.a) * d, jy = s.y + Math.sin(s.a) * d, r = 3 + (k / 26) * 7; c.fillStyle = k % 2 ? 'rgba(103,232,249,.85)' : 'rgba(255,255,255,.9)'; c.beginPath(); c.arc(jx + Math.sin(t * 9 + k) * 2, jy + Math.cos(t * 9 + k) * 2, r, 0, 7); c.fill(); } } else { c.strokeStyle = 'rgba(103,232,249,.5)'; c.lineWidth = 2; c.setLineDash([4, 6]); c.beginPath(); c.arc(s.x, s.y, 20, 0, 7); c.stroke(); c.setLineDash([]); } });
      // kids
      L.kids.forEach((k) => { if (k.tele > 0) { c.strokeStyle = 'rgba(249,115,22,' + (0.35 + Math.sin(t * 30) * 0.3) + ')'; c.lineWidth = 3; c.setLineDash([10, 8]); c.beginPath(); c.moveTo(k.x, k.y); c.lineTo(k.x + Math.cos(k.aim) * 520, k.y + Math.sin(k.aim) * 520); c.stroke(); c.setLineDash([]); }
        c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(k.x + 3, k.y + 8, 20, 16, 0, 0, 7); c.fill(); c.fillStyle = k.skin; c.beginPath(); c.arc(k.x, k.y, 18, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.5)'; c.beginPath(); c.ellipse(k.x - 5, k.y - 7, 6, 3.5, -0.5, 0, 7); c.fill(); const a = k.tele > 0 ? k.aim : Math.atan2(p.y - k.y, p.x - k.x); c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineCap = 'round'; c.beginPath(); c.moveTo(k.x, k.y); c.lineTo(k.x + Math.cos(a) * 28, k.y + Math.sin(a) * 28); c.stroke(); c.fillStyle = '#f97316'; c.beginPath(); c.arc(k.x + Math.cos(a) * 30, k.y + Math.sin(a) * 30, 5, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(k.x + Math.cos(a) * 7 - Math.sin(a) * 6, k.y + Math.sin(a) * 7 + Math.cos(a) * 6, 2.2, 0, 7); c.arc(k.x + Math.cos(a) * 7 + Math.sin(a) * 6, k.y + Math.sin(a) * 7 - Math.cos(a) * 6, 2.2, 0, 7); c.fill(); });
      L.proj.forEach((q) => { c.fillStyle = '#67e8f9'; c.beginPath(); c.arc(q.x, q.y, 7, 0, 7); c.fill(); c.fillStyle = '#fff'; c.beginPath(); c.arc(q.x - 2, q.y - 2, 2.5, 0, 7); c.fill(); });
      // you
      if (!S.sliding || S.sliding < 1.2) { let px = p.x, py = p.y, sc = 1; if (S.sliding) { const k = Math.min(1, S.sliding / 1.2), a = 0.5 + k * 9; px = L.slide.x + Math.cos(a) * 44 * (1 - k * 0.6); py = L.slide.y + Math.sin(a) * 44 * (1 - k * 0.6); sc = 1 - k * 0.5; }
        c.save(); c.translate(px, py); c.scale(sc, sc); c.globalAlpha = p.inv > 0 && Math.floor(t * 14) % 2 ? 0.45 : 1; c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(3, 9, 16, 12, 0, 0, 7); c.fill(); const bob = Math.sin(p.step) * 2.5; c.fillStyle = '#f97316'; c.beginPath(); c.ellipse(-7, 10 + bob, 5, 7, 0, 0, 7); c.ellipse(7, 10 - bob, 5, 7, 0, 0, 7); c.fill(); c.fillStyle = p.wet > 0 ? '#0891b2' : '#22d3ee'; c.beginPath(); c.arc(0, 0, 16, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-5, -7, 6, 3.5, -0.5, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-5 + p.face * 2, 1, 2.4, 0, 7); c.arc(5 + p.face * 2, 1, 2.4, 0, 7); c.fill(); if (p.wet > 0) { c.fillStyle = '#a5f3fc'; for (let k = 0; k < 4; k++) { c.beginPath(); c.arc(Math.cos(k * 1.7 + t * 5) * 14, 16 + Math.sin(k + t * 7) * 4 + k * 2, 2.4, 0, 7); c.fill(); } } c.restore(); }
      // HUD
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('LEVEL', 110, 36); c.font = g.font(700, 34); c.fillText(String(L.n), 110, 70); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('SPLASH-PROOF', W - 24, 36);
      for (let i = 0; i < 3; i++) { const x = W - 36 - i * 32, on = i < (S.lives == null ? 3 : S.lives); c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.4)'; c.beginPath(); c.moveTo(x, 44); c.bezierCurveTo(x + 13, 60, x + 11, 74, x, 74); c.bezierCurveTo(x - 11, 74, x - 13, 60, x, 44); c.fill(); }
      if (S.bannerT > 0 && g.mode === 'play' && !S.sliding) { c.globalAlpha = Math.min(1, S.bannerT); c.textAlign = 'center'; c.font = g.font(700, 40); c.fillStyle = '#fff'; c.strokeStyle = '#f97316'; c.lineWidth = 8; c.lineJoin = 'round'; c.strokeText('Level ' + L.n, W / 2, 210); c.fillText('Level ' + L.n, W / 2, 210); c.globalAlpha = 1; }
    }
  });
})();
