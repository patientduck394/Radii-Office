/* Vida games, part 7: Floatie Hopper (cross the pool by hopping from floatie to floatie), Cannonball Contest (set the angle, then the power, and splash into the target ring)
   and Balloon Catch (catch the balloons in your bucket, dodge the rocks). Each one is small on purpose: read a game's start, update and draw to see how it works. */
(function () {
  'use strict';
  const W = 960, H = 540, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));

  // ================= Floatie Hopper =================
  const RH = 60, CW = 60;
  function lanes(lv) { const out = []; for (let r = 1; r <= 7; r++) { const w = Math.round(rnd(90, 140)), gap = rnd(80, 140) + Math.min(40, lv * 4), P = w + gap, N = Math.ceil(W / P) + 2; out.push({ w, P, N, dir: (r % 2 ? 1 : -1) * (Math.random() < 0.2 ? -1 : 1), sp: rnd(45, 80) + lv * 7, o: rnd(0, P * N) }); } return out; }
  const edge = (L, i) => ((i * L.P + L.o) % (L.P * L.N)) - L.P;
  function support(L, px) { for (let i = 0; i < L.N; i++) { const x = edge(L, i); if (px > x - 4 && px < x + L.w + 4) return true; } return false; }
  window.GameKit.hop = (onClose) => window.GameKit.run({
    title: ['Floatie', 'Hopper'], sub: 'Hop across the pool from floatie to floatie to reach the far deck!', bestKey: 'vida_hop_best', unit: ' crossings', onClose,
    help: ['Hop with the arrow keys or WASD (one hop per press)', 'Stand on a floatie and it carries you  ·  fall in the water and you lose a drop'],
    start(g) { g.S = { lives: 3, lv: 1, lanes: lanes(1), px: W / 2, row: 8, hop: 0, dead: 0 }; },
    key(g, k, down) { if (!down) return; const S = g.S; let dr = 0, dx = 0; if (k === 'ArrowUp' || k === 'w') dr = -1; else if (k === 'ArrowDown' || k === 's') dr = 1; else if (k === 'ArrowLeft' || k === 'a') dx = -CW; else if (k === 'ArrowRight' || k === 'd') dx = CW; else return; S.q = S.q || []; if (S.q.length < 3) S.q.push({ dr, dx }); },
    update(g, dt) {
      const S = g.S; S.hop = Math.max(0, S.hop - dt); S.dead = Math.max(0, S.dead - dt); if (S.q && S.q.length && S.dead <= 0 && S.hop <= 0.02) { const m = S.q.shift(); S.row = clamp(S.row + m.dr, 0, 8); S.px = clamp(S.px + m.dx, 20, W - 20); S.hop = 0.12; g.tone(420 + (8 - S.row) * 25, 0.07, 'triangle', 0.04); } else if (S.dead > 0) S.q = []; S.lanes.forEach((L) => { L.o = (((L.o + L.dir * L.sp * dt) % (L.P * L.N)) + L.P * L.N) % (L.P * L.N); }); if (S.dead > 0) return;
      if (S.row >= 1 && S.row <= 7) { const L = S.lanes[S.row - 1]; if (S.hop <= 0) { if (!support(L, S.px)) return hurt(g); S.px += L.dir * L.sp * dt; if (S.px < 0 || S.px > W) return hurt(g); } }
      else if (S.row === 0 && S.hop <= 0) { g.score++; S.lv++; g.say('Made it! Crossing ' + g.score, 1.2); g.tone(880, 0.25, 'sine', 0.08); g.burst(S.px, 30, 20, ['#f97316', '#22d3ee', '#fff'], 300); S.lanes = lanes(S.lv); S.row = 8; S.px = W / 2; }
    },
    draw(g) {
      const c = g.c, S = g.S, t = g.t; if (!S.lanes) { S.lanes = lanes(1); S.px = W / 2; S.row = 8; S.hop = 0; S.dead = 0; }
      c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); const wg = c.createLinearGradient(0, RH, 0, RH * 8); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; c.fillRect(0, RH, W, RH * 7);
      c.strokeStyle = 'rgba(255,255,255,.22)'; c.lineWidth = 2; for (let r = 1; r <= 7; r++) { c.beginPath(); for (let x = 0; x <= W; x += 16) { const y = r * RH + 18 + Math.sin(t * 1.5 + x * 0.04 + r) * 4; x ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); }
      [0, 8].forEach((r) => { c.fillStyle = r ? '#ffe9d2' : '#d5f6fb'; c.fillRect(0, r * RH, W, RH); c.fillStyle = 'rgba(6,182,212,.13)'; for (let x = 0; x < W; x += 40) c.fillRect(x, r * RH + (x / 40 % 2 ? 0 : 30), 40, 30); });
      c.fillStyle = '#fff'; for (let x = 0; x < W; x += 12) { c.fillStyle = Math.floor(x / 12) % 3 ? '#fff' : '#f97316'; c.beginPath(); c.arc(x + 6, RH, 3.5, 0, 7); c.fill(); c.beginPath(); c.arc(x + 6, RH * 8, 3.5, 0, 7); c.fill(); }
      S.lanes.forEach((L, li) => { const y = (li + 1) * RH; for (let i = 0; i < L.N; i++) { const x = edge(L, i); if (x > W || x + L.w < 0) continue; c.fillStyle = 'rgba(8,80,110,.22)'; g.rr(x + 3, y + 12, L.w, RH - 18, 16); c.fill(); c.fillStyle = li % 2 ? '#f97316' : '#ffffff'; g.rr(x, y + 7, L.w, RH - 18, 16); c.fill(); c.strokeStyle = li % 2 ? '#fed7aa' : '#22d3ee'; c.lineWidth = 5; g.rr(x + 6, y + 13, L.w - 12, RH - 30, 11); c.stroke(); } });
      // the hopper
      const gy = S.row * RH + RH / 2, k = S.hop > 0 ? Math.sin(Math.PI * (1 - S.hop / 0.14)) : 0, sc = 1 + k * 0.3; if (S.dead <= 0 || Math.floor(t * 12) % 2) { c.save(); c.translate(S.px, gy - k * 8); c.scale(sc, sc); c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(2, 10 + k * 8, 14, 10, 0, 0, 7); c.fill(); c.fillStyle = '#f97316'; c.beginPath(); c.ellipse(-7, 9, 5, 6, 0, 0, 7); c.ellipse(7, 9, 5, 6, 0, 0, 7); c.fill(); c.fillStyle = '#22d3ee'; c.beginPath(); c.arc(0, 0, 15, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-4, -6, 6, 3.5, -0.5, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-5, -1, 2.3, 0, 7); c.arc(5, -1, 2.3, 0, 7); c.fill(); c.restore(); }
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('CROSSINGS', 110, 28); c.font = g.font(700, 28); c.fillText(String(g.score || 0), 110, 50); drops(g, S.lives);
    }
  });
  function hurt(g) { const S = g.S; S.lives--; g.shake = 0.25; g.tone(190, 0.35, 'sawtooth', 0.06); g.burst(S.px, S.row * RH + 30, 22, ['#fff', '#22d3ee', '#a5f3fc'], 320); g.say(S.lives > 0 ? 'Splash!' : 'Soaked!', 0.9); if (S.lives <= 0) { g.over('You fell in after ' + g.score + ' crossings!'); return; } S.dead = 0.8; S.row = 8; S.px = W / 2; }
  function drops(g, n) { const c = g.c; c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('DROPS', W - 24, 28); for (let i = 0; i < 3; i++) { const x = W - 36 - i * 30, on = i < n; c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.45)'; c.beginPath(); c.moveTo(x, 34); c.bezierCurveTo(x + 12, 48, x + 10, 60, x, 60); c.bezierCurveTo(x - 10, 60, x - 12, 48, x, 34); c.fill(); } }

  // ================= Cannonball Contest =================
  const BX = 150, BY = 200, WY = 420, G = 640, ROUNDS = 6;
  window.GameKit.cannon = (onClose) => window.GameKit.run({
    title: ['Cannonball', 'Contest'], sub: 'Jump off the board and splash down in the target ring!', bestKey: 'vida_cannon_best', unit: ' points', onClose,
    help: ['Press Space or click to lock the angle, then again to lock the power', 'Six jumps  ·  the closer to the middle of the ring, the more points'],
    start(g) { g.S = { phase: 0, ph0: 0, round: 0, total: 0, shot: null, wait: 0, tp: rnd(0, 6), ts: rnd(0.5, 0.9), res: '', ang: 45, pow: 0 }; },
    key(g, k, down) { if (down && (k === ' ' || k === 'Enter')) next(g); }, down(g) { next(g); },
    update(g, dt) {
      const S = g.S, T = g.t; S.tx = 600 + 230 * Math.sin(T * S.ts + S.tp); S.tw = Math.max(70, 150 - S.round * 13);
      if (S.phase === 0) S.ang = 22 + 56 * (0.5 + 0.5 * Math.sin((T - S.ph0) * 2.3 - 1.57)); else if (S.phase === 1) S.pow = 0.5 - 0.5 * Math.cos((T - S.ph0) * 3.1);
      else if (S.phase === 2) { const s = S.shot; s.vy += G * dt; s.x += s.vx * dt; s.y += s.vy * dt; s.trail.push([s.x, s.y]); if (s.trail.length > 60) s.trail.shift(); if (s.y >= WY) { S.phase = 3; S.wait = 1.6; const d = Math.abs(s.x - S.tx), r = S.tw / 2; let pts, msg; if (s.x < 360) { pts = 0; msg = 'Belly flop on the deck!'; g.tone(120, 0.3, 'sawtooth', 0.07); } else if (d < r * 0.25) { pts = 100; msg = 'Perfect splash!'; } else if (d < r * 0.6) { pts = 70; msg = 'Great splash!'; } else if (d < r) { pts = 40; msg = 'In the ring!'; } else { pts = 10; msg = 'Splash, but you missed the ring'; } S.total += pts; g.score = S.total; S.res = msg + (pts ? '  +' + pts : ''); S.sx = s.x; g.burst(s.x, WY, 8 + Math.round(pts / 4), ['#fff', '#22d3ee', '#a5f3fc'], 330); if (pts) g.tone(500 + pts * 3, 0.3, 'triangle', 0.07); g.shake = 0.15; } }
      else if (S.phase === 3) { S.wait -= dt; if (S.wait <= 0) { S.round++; if (S.round >= ROUNDS) { g.over('You scored ' + S.total + ' points!'); return; } S.phase = 0; S.ph0 = T; S.shot = null; } }
    },
    draw(g) {
      const c = g.c, S = g.S, T = g.t; if (S.tx == null) { S.tx = 600; S.tw = 150; S.ang = 45; S.pow = 0; S.phase = 0; S.round = 0; S.total = 0; S.ph0 = 0; }
      const sky = c.createLinearGradient(0, 0, 0, WY); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d9f7fc'); c.fillStyle = sky; c.fillRect(0, 0, W, H); c.fillStyle = 'rgba(6,182,212,.14)'; for (let x = 20; x < W; x += 34) for (let y = 14; y < 90; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); }
      c.fillStyle = '#ffe9d2'; c.fillRect(0, WY, 360, H - WY); const wg = c.createLinearGradient(0, WY, 0, H); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0a9cc0'); c.fillStyle = wg; c.fillRect(360, WY, W - 360, H - WY);
      c.strokeStyle = 'rgba(255,255,255,.3)'; c.lineWidth = 2; for (let k = 0; k < 3; k++) { c.beginPath(); for (let x = 360; x <= W; x += 14) { const y = WY + 22 + k * 30 + Math.sin(T * 1.6 + x * 0.04 + k) * 4; x > 360 ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); }
      c.fillStyle = '#ffd7b8'; c.fillRect(0, WY, 360, 16); c.fillStyle = '#0891b2'; c.fillRect(100, BY + 18, 12, WY - BY - 18); c.fillStyle = '#22d3ee'; g.rr(60, BY, 190, 18, 8); c.fill(); c.fillStyle = '#7ae8fb'; c.fillRect(70, BY + 3, 170, 4);
      // the target ring floats on the water
      const tx = S.tx, tw = S.tw; c.fillStyle = 'rgba(8,80,110,.2)'; c.beginPath(); c.ellipse(tx, WY + 8, tw / 2 + 6, 12, 0, 0, 7); c.fill(); for (let k = 0; k < 12; k++) { c.strokeStyle = k % 2 ? '#fff' : '#f97316'; c.lineWidth = 12; c.beginPath(); c.ellipse(tx, WY + 4, tw / 2, 12, 0, k * Math.PI / 6, (k + 1) * Math.PI / 6); c.stroke(); } c.fillStyle = 'rgba(255,255,255,.35)'; c.beginPath(); c.ellipse(tx, WY + 4, tw / 4, 6, 0, 0, 7); c.fill();
      // the diver and the aim
      const flying = S.phase >= 2 && S.shot; let dx = BX + 18, dy = BY - 18; if (flying) { dx = S.shot.x; dy = S.shot.y; if (S.phase === 3) dy = WY + 6; }
      if (S.phase < 2) { const a = S.ang * Math.PI / 180, len = 70 + (S.phase === 1 ? S.pow * 150 : 60); c.strokeStyle = '#f97316'; c.lineWidth = 4; c.setLineDash([8, 8]); c.beginPath(); c.moveTo(dx, dy); c.lineTo(dx + Math.cos(a) * len, dy - Math.sin(a) * len); c.stroke(); c.setLineDash([]); }
      if (flying) { c.strokeStyle = 'rgba(249,115,22,.55)'; c.lineWidth = 3; c.setLineDash([2, 9]); c.beginPath(); S.shot.trail.forEach((p, i) => { i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1]); }); c.stroke(); c.setLineDash([]); }
      if (S.phase !== 3) { c.save(); c.translate(dx, dy); c.rotate(flying ? T * 9 : 0); c.fillStyle = 'rgba(8,80,110,.2)'; c.beginPath(); c.ellipse(2, 3, 16, 14, 0, 0, 7); c.fill(); c.fillStyle = '#0891b2'; c.beginPath(); c.arc(0, 0, 17, 0, 7); c.fill(); c.fillStyle = '#22d3ee'; c.beginPath(); c.arc(0, -4, 12, 0, 7); c.fill(); c.fillStyle = '#ffd7b8'; c.beginPath(); c.arc(0, -15, 8, 0, 7); c.fill(); c.restore(); }
      // meters
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('JUMP ' + Math.min(ROUNDS, S.round + 1) + ' OF ' + ROUNDS, 110, 36); c.font = g.font(700, 30); c.fillText(String(S.total) + ' pts', 110, 68);
      c.fillStyle = 'rgba(15,23,42,.12)'; g.rr(40, 468, 260, 16, 8); c.fill(); const pw = S.phase === 0 ? 0 : S.pow; c.fillStyle = pw > 0.8 ? '#f97316' : '#22d3ee'; g.rr(40, 468, Math.max(14, 260 * pw), 16, 8); c.fill(); c.fillStyle = '#64748b'; c.font = '600 14px Inter, system-ui, sans-serif'; c.fillText(S.phase === 0 ? 'Press to lock the ANGLE: ' + Math.round(S.ang) + ' degrees' : S.phase === 1 ? 'Press to lock the POWER' : '', 40, 508);
      if (S.phase === 3) { c.textAlign = 'center'; c.font = g.font(700, 30); c.fillStyle = '#fff'; c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineJoin = 'round'; c.strokeText(S.res, W / 2, 140); c.fillText(S.res, W / 2, 140); }
    }
  });
  function next(g) { const S = g.S, T = g.t; if (S.phase === 0) { S.phase = 1; S.ph0 = T; g.tone(500, 0.08, 'triangle', 0.05); } else if (S.phase === 1) { const a = S.ang * Math.PI / 180, v = 250 + S.pow * 400; S.shot = { x: BX + 18, y: BY - 18, vx: Math.cos(a) * v, vy: -Math.sin(a) * v, trail: [] }; S.phase = 2; g.tone(300, 0.2, 'sawtooth', 0.04); } }

  // ================= Balloon Catch =================
  window.GameKit.balloon = (onClose) => window.GameKit.run({
    title: ['Balloon', 'Catch'], sub: 'Catch the falling water balloons in your bucket, and dodge the rocks!', bestKey: 'vida_balloon_best', unit: ' points', onClose,
    help: ['Move with the mouse or the arrow keys (A and D too)', 'Cyan balloon +1  ·  orange balloon +3  ·  a missed balloon or a caught rock costs a drop'],
    start(g) { g.S = { x: W / 2, items: [], tm: 0.6, lives: 3, el: 0 }; },
    move(g, p) { g.S.x = clamp(p.x, 60, W - 60); },
    update(g, dt) {
      const S = g.S; S.el += dt; const sp = 360 * dt; if (g.keys.ArrowLeft || g.keys.a) S.x = clamp(S.x - sp, 60, W - 60); if (g.keys.ArrowRight || g.keys.d) S.x = clamp(S.x + sp, 60, W - 60);
      S.tm -= dt; if (S.tm <= 0) { S.tm = Math.max(0.38, 1.05 - S.el * 0.012) * rnd(0.7, 1.2); const r = Math.random(); S.items.push({ x: rnd(50, W - 50), y: -30, v: rnd(150, 210) + S.el * 3.2, type: r < 0.2 ? 'rock' : r < 0.4 ? 'gold' : 'bal', rot: rnd(0, 6) }); }
      for (let i = S.items.length - 1; i >= 0; i--) { const o = S.items[i]; o.y += o.v * dt; o.rot += dt * 2;
        if (o.y > 452 && o.y < 500 && Math.abs(o.x - S.x) < 62) { S.items.splice(i, 1); if (o.type === 'rock') { loseDrop(g, 'Ouch, a rock!'); } else { g.score += o.type === 'gold' ? 3 : 1; g.tone(o.type === 'gold' ? 880 : 640, 0.1, 'sine', 0.06); g.burst(o.x, 470, 6, o.type === 'gold' ? ['#f97316', '#fff'] : ['#22d3ee', '#fff'], 200); } continue; }
        if (o.y > H + 20) { S.items.splice(i, 1); if (o.type !== 'rock') { g.burst(o.x, H - 20, 8, ['#fff', '#22d3ee'], 160); loseDrop(g, 'Missed one!'); } } }
    },
    draw(g) {
      const c = g.c, S = g.S; if (!S.items) { S.items = []; S.x = W / 2; S.lives = 3; }
      const sky = c.createLinearGradient(0, 0, 0, H); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d4f6fb'); c.fillStyle = sky; c.fillRect(0, 0, W, H); c.fillStyle = 'rgba(6,182,212,.13)'; for (let x = 20; x < W; x += 34) for (let y = 14; y < H; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); }
      c.fillStyle = '#ffe9d2'; c.fillRect(0, 500, W, 40); S.items.forEach((o) => { c.save(); c.translate(o.x, o.y); if (o.type === 'rock') { c.rotate(o.rot); c.fillStyle = '#64748b'; c.beginPath(); for (let k = 0; k < 7; k++) { const a = k / 7 * 6.283, r = k % 2 ? 17 : 23; c.lineTo(Math.cos(a) * r, Math.sin(a) * r); } c.closePath(); c.fill(); c.fillStyle = '#94a3b8'; c.beginPath(); c.arc(-5, -6, 6, 0, 7); c.fill(); } else { const col = o.type === 'gold' ? '#f97316' : '#22d3ee'; c.fillStyle = 'rgba(8,80,110,.15)'; c.beginPath(); c.ellipse(4, 6, 20, 24, 0, 0, 7); c.fill(); c.fillStyle = col; c.beginPath(); c.ellipse(0, 0, 19, 23, 0, 0, 7); c.fill(); c.beginPath(); c.moveTo(-5, 21); c.lineTo(5, 21); c.lineTo(0, 29); c.closePath(); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(-7, -8, 5, 8, -0.4, 0, 7); c.fill(); } c.restore(); });
      // the bucket
      c.save(); c.translate(S.x, 482); c.fillStyle = 'rgba(8,80,110,.2)'; c.beginPath(); c.ellipse(4, 20, 62, 8, 0, 0, 7); c.fill(); c.fillStyle = '#f97316'; c.beginPath(); c.moveTo(-58, -22); c.lineTo(58, -22); c.lineTo(44, 22); c.lineTo(-44, 22); c.closePath(); c.fill(); c.fillStyle = '#7ae8fb'; g.rr(-62, -28, 124, 12, 6); c.fill(); c.fillStyle = 'rgba(255,255,255,.4)'; c.fillRect(-36, -8, 10, 24); c.restore();
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('POINTS', 110, 36); c.font = g.font(700, 32); c.fillText(String(g.score || 0), 110, 70); drops(g, S.lives);
    }
  });
  function loseDrop(g, msg) { const S = g.S; S.lives--; g.shake = 0.2; g.tone(200, 0.3, 'sawtooth', 0.05); g.say(msg, 0.8); if (S.lives <= 0) g.over('You scored ' + g.score + ' points!'); }
})();
