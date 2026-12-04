/* Vida games, part 9: five games that are nothing like the others.
   Ink & Water (draw lines to steer falling water into the pool), Poolsweeper (find the hidden urchins), Splash Beats (a rhythm game), Float Stack (stack the slabs without slipping) and Code Splash (type the JavaScript words before the balloons land). */
(function () {
  'use strict';
  const W = 960, H = 540, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v)), TAU = Math.PI * 2;
  function dots(g) { const c = g.c; c.fillStyle = 'rgba(6,182,212,.13)'; for (let x = 20; x < W; x += 34) for (let y = 14; y < H; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); } }
  function stat(g, label, val, x, y, right) { const c = g.c; c.textAlign = right ? 'right' : 'left'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText(label, x, y); c.fillStyle = '#0c2f3f'; c.font = g.font(700, 30); c.fillText(String(val), x, y + 32); }
  function drops(g, n, y) { const c = g.c; c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('DROPS', W - 24, y); for (let i = 0; i < 3; i++) { const x = W - 36 - i * 30, on = i < n; c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.45)'; c.beginPath(); c.moveTo(x, y + 8); c.bezierCurveTo(x + 12, y + 22, x + 10, y + 34, x, y + 34); c.bezierCurveTo(x - 10, y + 34, x - 12, y + 22, x, y + 8); c.fill(); } }

  // ================= Ink & Water: draw lines, steer the water =================
  const PR = 5, CUPY = 470, CUPW = 70;
  function inkLevel(n) { const fx = rnd(130, 830); let cx = fx + (Math.random() < 0.5 ? -1 : 1) * rnd(230, 420); cx = clamp(cx, 120, 840); if (Math.abs(cx - fx) < 200) cx = fx < 480 ? fx + 300 : fx - 300; const bars = [], nb = Math.min(5, 1 + Math.floor(n / 2));
    for (let i = 0; i < nb; i++) { const bx = rnd(150, 810), by = rnd(190, 390), len = rnd(110, 200), a = rnd(-0.6, 0.6); bars.push([bx - Math.cos(a) * len / 2, by - Math.sin(a) * len / 2, bx + Math.cos(a) * len / 2, by + Math.sin(a) * len / 2]); } return { fx, cx, bars, ink: Math.max(520, 1000 - n * 40), total: Math.min(220, 130 + n * 10) }; }
  function inkStart(g, n) { const L = inkLevel(n); const S = g.S; S.L = L; S.n = n; S.strokes = []; S.segs = L.bars.slice(); S.parts = []; S.spawned = 0; S.flow = false; S.ink = L.ink; S.drawing = false; S.got = 0; S.lost = 0; S.sp = 0; S.after = 0; S.last = null; }
  function collide(p, segs) { for (let i = 0; i < segs.length; i++) { const s = segs[i], dx = s[2] - s[0], dy = s[3] - s[1], l2 = dx * dx + dy * dy || 1; let t = ((p.x - s[0]) * dx + (p.y - s[1]) * dy) / l2; t = clamp(t, 0, 1); const qx = s[0] + dx * t, qy = s[1] + dy * t; let ox = p.x - qx, oy = p.y - qy; const d = Math.hypot(ox, oy), rr = PR + 3.5; if (d < rr) { if (d < 1e-4) { ox = -dy; oy = dx; } const nl = Math.hypot(ox, oy) || 1; ox /= nl; oy /= nl; p.x = qx + ox * rr; p.y = qy + oy * rr; const vn = p.vx * ox + p.vy * oy; if (vn < 0) { p.vx -= 1.2 * vn * ox; p.vy -= 1.2 * vn * oy; const tx = -oy, ty = ox, vt = p.vx * tx + p.vy * ty; p.vx -= vt * 0.02 * tx; p.vy -= vt * 0.02 * ty; } } } }
  window.GameKit.ink = (onClose) => window.GameKit.run({
    title: ['Ink &', 'Water'], sub: 'Draw lines to steer the falling water into the pool!', bestKey: 'vida_ink_best', unit: ' levels', onClose,
    help: ['Press and drag to draw ink lines  ·  Space or the button lets the water flow  ·  Z undoes a line', 'At least half of the drops must reach the pool  ·  you only have a little ink'],
    start(g) { g.S = {}; inkStart(g, 1); },
    key(g, k, down) { const S = g.S; if (!down) return; if ((k === ' ' || k === 'Enter') && !S.flow) { S.flow = true; g.tone(420, 0.1, 'triangle', 0.05); } else if (k === 'z') { const st = S.strokes.pop(); if (st) { S.ink += st.len; S.segs = S.L.bars.concat(...S.strokes.map((q) => q.segs)); } } },
    down(g, p) { const S = g.S; if (p.y < 70 && p.x > W / 2 - 90 && p.x < W / 2 + 90 && !S.flow) { S.flow = true; return; } if (S.ink <= 0) return; S.drawing = true; S.cur = { pts: [[p.x, p.y]], segs: [], len: 0 }; S.strokes.push(S.cur); S.last = p; },
    move(g, p) { const S = g.S; if (!S.drawing || !S.cur || S.ink <= 0) return; const d = Math.hypot(p.x - S.last.x, p.y - S.last.y); if (d < 9) return; const use = Math.min(d, S.ink); const seg = [S.last.x, S.last.y, S.last.x + (p.x - S.last.x) * use / d, S.last.y + (p.y - S.last.y) * use / d]; S.cur.segs.push(seg); S.segs.push(seg); S.cur.len += use; S.ink -= use; S.last = { x: seg[2], y: seg[3] }; },
    up(g) { g.S.drawing = false; },
    update(g, dt) {
      const S = g.S, L = S.L; if (S.flow && S.spawned < L.total) { S.sp -= dt; while (S.sp <= 0 && S.spawned < L.total) { S.sp += 0.035; S.spawned++; S.parts.push({ x: L.fx + rnd(-6, 6), y: 52, vx: rnd(-12, 12), vy: 40 }); } }
      for (let sub = 0; sub < 2; sub++) { const h = dt / 2; for (let i = S.parts.length - 1; i >= 0; i--) { const p = S.parts[i]; p.vy += 900 * h; p.vx *= 0.999; p.x += p.vx * h; p.y += p.vy * h; if (p.x < PR) { p.x = PR; p.vx = Math.abs(p.vx) * 0.4; } if (p.x > W - PR) { p.x = W - PR; p.vx = -Math.abs(p.vx) * 0.4; } collide(p, S.segs); if (p.y > CUPY && Math.abs(p.x - L.cx) < CUPW) { S.got++; S.parts.splice(i, 1); g.tone(500 + S.got * 3, 0.04, 'sine', 0.02); continue; } if (p.y > H + 10) { S.lost++; S.parts.splice(i, 1); } } }
      if (S.flow && S.spawned >= L.total) { S.after += dt; if (S.parts.length === 0 || S.after > 14) { if (S.got >= L.total * 0.5) { g.score = S.n; g.say('Level ' + S.n + ' cleared!  ' + S.got + ' of ' + L.total, 1.4); g.tone(880, 0.3, 'sine', 0.08); g.burst(L.cx, CUPY, 24, ['#22d3ee', '#fff', '#f97316'], 340); inkStart(g, S.n + 1); } else g.over('Only ' + S.got + ' of ' + L.total + ' drops reached the pool'); } }
    },
    draw(g) {
      const c = g.c, S = g.S; if (!S.L) { S.L = inkLevel(1); S.segs = S.L.bars; S.strokes = []; S.parts = []; S.ink = S.L.ink; S.n = 1; S.got = 0; S.spawned = 0; } const L = S.L;
      c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); dots(g);
      // faucet and the pool
      c.fillStyle = '#0891b2'; g.rr(L.fx - 22, 26, 44, 30, 8); c.fill(); c.fillStyle = '#22d3ee'; g.rr(L.fx - 34, 18, 68, 14, 7); c.fill(); if (!S.flow) { c.fillStyle = '#f97316'; g.rr(W / 2 - 90, 20, 180, 44, 22); c.fill(); c.fillStyle = '#fff'; c.font = g.font(700, 17); c.textAlign = 'center'; c.fillText('Let the water flow', W / 2, 48); }
      c.fillStyle = 'rgba(8,80,110,.2)'; g.rr(L.cx - CUPW - 8, CUPY + 4, CUPW * 2 + 16, 56, 14); c.fill(); const wg = c.createLinearGradient(0, CUPY, 0, CUPY + 56); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; c.beginPath(); c.moveTo(L.cx - CUPW - 8, CUPY); c.lineTo(L.cx + CUPW + 8, CUPY); c.lineTo(L.cx + CUPW - 6, CUPY + 56); c.lineTo(L.cx - CUPW + 6, CUPY + 56); c.closePath(); c.fill(); c.fillStyle = '#f97316'; c.fillRect(L.cx - CUPW - 12, CUPY - 4, 8, 14); c.fillRect(L.cx + CUPW + 4, CUPY - 4, 8, 14);
      const fill = clamp(S.got / (L.total * 0.5), 0, 1); c.fillStyle = 'rgba(255,255,255,.7)'; g.rr(L.cx - CUPW + 4, CUPY + 44, (CUPW * 2 - 8) * fill, 8, 4); c.fill();
      c.lineCap = 'round'; c.lineWidth = 9; c.strokeStyle = '#0891b2'; L.bars.forEach((s) => { c.beginPath(); c.moveTo(s[0], s[1]); c.lineTo(s[2], s[3]); c.stroke(); }); c.strokeStyle = '#f97316'; c.lineWidth = 8; S.strokes.forEach((st) => { if (!st.segs.length) return; c.beginPath(); c.moveTo(st.segs[0][0], st.segs[0][1]); st.segs.forEach((s) => c.lineTo(s[2], s[3])); c.stroke(); });
      S.parts.forEach((p) => { c.fillStyle = '#22d3ee'; c.beginPath(); c.arc(p.x, p.y, PR, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.7)'; c.beginPath(); c.arc(p.x - 1.5, p.y - 1.5, 1.8, 0, 7); c.fill(); });
      stat(g, 'LEVEL', S.n, 110, 36); c.fillStyle = 'rgba(15,23,42,.12)'; g.rr(60, 110, 14, 220, 7); c.fill(); const ik = clamp(S.ink / L.ink, 0, 1); c.fillStyle = '#f97316'; g.rr(60, 110 + 220 * (1 - ik), 14, Math.max(8, 220 * ik), 7); c.fill(); c.fillStyle = '#64748b'; c.font = '600 12px Inter, system-ui, sans-serif'; c.textAlign = 'center'; c.fillText('INK', 67, 350); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('IN THE POOL', W - 24, 36); c.fillStyle = '#0c2f3f'; c.font = g.font(700, 30); c.fillText(S.got + ' / ' + Math.ceil(L.total * 0.5), W - 24, 68);
    }
  });

  // ================= Poolsweeper: find the urchins =================
  const SC = 16, SR = 9, SZ = 44, SX = (W - SC * SZ) / 2, SY = 108, MINES = 24, NCOL = ['', '#0891b2', '#f97316', '#0c2f3f', '#be185d', '#7c3aed', '#0f766e', '#475569', '#000'];
  function sweepNew() { const cells = []; for (let r = 0; r < SR; r++) { cells.push([]); for (let q = 0; q < SC; q++) cells[r].push({ m: false, n: 0, open: false, flag: false }); } return cells; }
  const nb = (r, q, f) => { for (let a = -1; a <= 1; a++) for (let b = -1; b <= 1; b++) if ((a || b) && r + a >= 0 && r + a < SR && q + b >= 0 && q + b < SC) f(r + a, q + b); };
  function sweepPlace(S, r0, q0) { let n = 0; while (n < MINES) { const r = Math.floor(Math.random() * SR), q = Math.floor(Math.random() * SC); if (S.cells[r][q].m || (Math.abs(r - r0) <= 1 && Math.abs(q - q0) <= 1)) continue; S.cells[r][q].m = true; n++; } for (let r = 0; r < SR; r++) for (let q = 0; q < SC; q++) { let k = 0; nb(r, q, (a, b) => { if (S.cells[a][b].m) k++; }); S.cells[r][q].n = k; } S.placed = true; }
  function sweepOpen(g, r, q) { const S = g.S, st = [[r, q]]; while (st.length) { const [a, b] = st.pop(), c = S.cells[a][b]; if (c.open || c.flag) continue; c.open = true; S.opened++; if (c.m) { S.dead = true; return; } if (c.n === 0) nb(a, b, (x, y) => st.push([x, y])); } }
  function sweepCheck(g) { const S = g.S; if (S.dead) { S.cells.forEach((row) => row.forEach((c) => { if (c.m) c.open = true; })); S.end = 1.6; g.tone(130, 0.5, 'sawtooth', 0.07); g.shake = 0.4; g.say('Ouch, an urchin!', 1.2); g.score = S.opened * 5; S.msg = 'You stepped on an urchin! '; } else if (S.opened >= SR * SC - MINES) { S.won = true; S.end = 1.4; g.score = 500 + S.opened * 5 + Math.max(0, 400 - Math.floor(S.t) * 2); S.msg = 'All the urchins found in ' + Math.floor(S.t) + 's! '; g.tone(880, 0.3, 'sine', 0.08); g.burst(W / 2, 300, 40, ['#22d3ee', '#f97316', '#fff'], 420); } }
  window.GameKit.sweep = (onClose) => window.GameKit.run({
    title: ['Pool', 'sweeper'], sub: 'Open every safe tile and mark where the urchins hide!', bestKey: 'vida_sweep_best', unit: ' points', onClose,
    help: ['Click to open a tile  ·  right click (or press F, then click) to mark an urchin', 'A number tells how many urchins touch that tile  ·  click a number to open around it'],
    start(g) { g.S = { cells: sweepNew(), placed: false, opened: 0, t: 0, flagMode: false, end: 0 }; },
    key(g, k, down) { if (down && k === 'f') g.S.flagMode = !g.S.flagMode; },
    down(g, p, e) { const S = g.S; if (S.end) return; const q = Math.floor((p.x - SX) / SZ), r = Math.floor((p.y - SY) / SZ); if (r < 0 || r >= SR || q < 0 || q >= SC) return; const c = S.cells[r][q];
      if ((e && e.button === 2) || S.flagMode) { if (!c.open) { c.flag = !c.flag; g.tone(c.flag ? 700 : 500, 0.06, 'triangle', 0.05); } return; } if (c.flag) return;
      if (!S.placed) sweepPlace(S, r, q); if (c.open) { let fl = 0; nb(r, q, (a, b) => { if (S.cells[a][b].flag) fl++; }); if (c.n > 0 && fl === c.n) { nb(r, q, (a, b) => { if (!S.cells[a][b].flag) sweepOpen(g, a, b); }); } } else { sweepOpen(g, r, q); g.tone(480 + c.n * 40, 0.05, 'triangle', 0.04); } sweepCheck(g); },
    update(g, dt) { const S = g.S; if (S.end) { S.end -= dt; if (S.end <= 0) g.over(S.msg + g.score + ' points'); } else S.t += dt; },
    draw(g) {
      const c = g.c, S = g.S; if (!S.cells) { S.cells = sweepNew(); S.t = 0; S.opened = 0; } c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); dots(g);
      for (let r = 0; r < SR; r++) for (let q = 0; q < SC; q++) { const cl = S.cells[r][q], x = SX + q * SZ, y = SY + r * SZ;
        if (!cl.open) { const gr = c.createLinearGradient(0, y, 0, y + SZ); gr.addColorStop(0, '#2ad8f3'); gr.addColorStop(1, '#0bb5d6'); c.fillStyle = gr; g.rr(x + 2, y + 2, SZ - 4, SZ - 4, 9); c.fill(); c.fillStyle = 'rgba(255,255,255,.4)'; g.rr(x + 6, y + 5, SZ - 12, 5, 3); c.fill(); if (cl.flag) { c.fillStyle = '#fff'; c.fillRect(x + 21, y + 10, 3, 24); c.fillStyle = '#f97316'; c.beginPath(); c.moveTo(x + 24, y + 10); c.lineTo(x + 38, y + 17); c.lineTo(x + 24, y + 24); c.closePath(); c.fill(); } }
        else { c.fillStyle = cl.m ? '#ffe4d0' : '#ffffff'; g.rr(x + 2, y + 2, SZ - 4, SZ - 4, 9); c.fill(); c.strokeStyle = '#d7f3f8'; c.lineWidth = 2; c.stroke(); if (cl.m) { c.fillStyle = '#334155'; c.beginPath(); c.arc(x + SZ / 2, y + SZ / 2, 9, 0, 7); c.fill(); c.strokeStyle = '#475569'; c.lineWidth = 3; c.lineCap = 'round'; for (let k = 0; k < 10; k++) { const a = k / 10 * TAU; c.beginPath(); c.moveTo(x + SZ / 2 + Math.cos(a) * 9, y + SZ / 2 + Math.sin(a) * 9); c.lineTo(x + SZ / 2 + Math.cos(a) * 16, y + SZ / 2 + Math.sin(a) * 16); c.stroke(); } } else if (cl.n) { c.fillStyle = NCOL[cl.n]; c.font = g.font(700, 24); c.textAlign = 'center'; c.fillText(String(cl.n), x + SZ / 2, y + SZ / 2 + 8); } } }
      let fl = 0; (S.cells || []).forEach((row) => row.forEach((x) => { if (x.flag) fl++; })); stat(g, 'URCHINS LEFT', MINES - fl, 110, 36); stat(g, 'TIME', Math.floor(S.t || 0), W - 24, 36, true); c.textAlign = 'center'; c.fillStyle = S.flagMode ? '#f97316' : '#64748b'; c.font = '600 15px Inter, system-ui, sans-serif'; c.fillText(S.flagMode ? 'Marking mode is ON (press F to turn it off)' : 'Press F for marking mode (for a trackpad or a phone)', W / 2, 520);
    }
  });

  // ================= Splash Beats: a rhythm game =================
  const BX0 = 280, BLW = 100, HITY = 430, FALL = 1.25, KEYSB = { d: 0, f: 1, j: 2, k: 3, ArrowLeft: 0, ArrowDown: 1, ArrowUp: 2, ArrowRight: 3 }, NOTES = [330, 392, 440, 523];
  function beatMap() { const out = [], bpm = 118, spb = 60 / bpm; let prev = 1; for (let b = 4; b < 68; b += 0.5) { const p = b % 1 === 0 ? 0.7 : 0.32; if (Math.random() < p) { prev = (prev + 1 + Math.floor(Math.random() * 3)) % 4; out.push({ t: 2.2 + b * spb, lane: prev, hit: 0, miss: false }); } } return { notes: out, spb }; }
  function beatHit(g, lane) { const S = g.S; if (S.cd > 0) return; const n = S.notes.find((q) => !q.hit && !q.miss && q.lane === lane && Math.abs(q.t - S.T) < 0.15); S.flash[lane] = 0.18; if (!n) return; const d = Math.abs(n.t - S.T); n.hit = d < 0.07 ? 2 : 1; S.combo++; S.best = Math.max(S.best, S.combo); g.score += (n.hit === 2 ? 300 : 100) + Math.min(S.combo, 20) * 5; S.j = [n.hit === 2 ? 'Perfect!' : 'Good', 0.5]; g.tone(NOTES[lane] * 1.0, 0.14, 'triangle', 0.08); g.burst(BX0 + lane * BLW + BLW / 2, HITY, n.hit === 2 ? 14 : 7, lane % 2 ? ['#f97316', '#fff'] : ['#22d3ee', '#fff'], 220); }
  window.GameKit.beats = (onClose) => window.GameKit.run({
    title: ['Splash', 'Beats'], sub: 'Hit each drop as it lands on the line, in time with the beat!', bestKey: 'vida_beats_best', unit: ' points', onClose,
    help: ['Press D F J K (or the arrow keys) when a drop reaches the line  ·  or click the lane', 'Perfect timing is worth the most  ·  keep the combo going for bonus points'],
    start(g) { const m = beatMap(); g.S = { notes: m.notes, spb: m.spb, T: -2, cd: 2, combo: 0, best: 0, flash: [0, 0, 0, 0], j: ['', 0], lastBeat: -1 }; },
    key(g, k, down) { if (down && KEYSB[k] != null) beatHit(g, KEYSB[k]); },
    down(g, p) { const l = Math.floor((p.x - BX0) / BLW); if (l >= 0 && l < 4) beatHit(g, l); },
    update(g, dt) {
      const S = g.S; S.T += dt; S.cd = Math.max(0, S.cd - dt); S.flash = S.flash.map((f) => Math.max(0, f - dt)); S.j[1] = Math.max(0, S.j[1] - dt); const bt = Math.floor((S.T - 2.2) / S.spb); if (S.T > 2.2 && bt !== S.lastBeat) { S.lastBeat = bt; g.tone(bt % 4 === 0 ? 180 : 140, 0.05, 'sine', 0.03); }
      S.notes.forEach((n) => { if (!n.hit && !n.miss && S.T - n.t > 0.15) { n.miss = true; S.combo = 0; S.j = ['Miss', 0.5]; } }); const last = S.notes[S.notes.length - 1]; if (S.T > last.t + 1.2) { const hits = S.notes.filter((n) => n.hit).length; g.over(Math.round(hits / S.notes.length * 100) + '% of the drops hit, best combo ' + S.best + '  ·  ' + g.score + ' points'); }
    },
    draw(g) {
      const c = g.c, S = g.S; if (!S.notes) { S.notes = []; S.T = 0; S.flash = [0, 0, 0, 0]; S.j = ['', 0]; S.combo = 0; S.cd = 0; } c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); dots(g);
      for (let l = 0; l < 4; l++) { const x = BX0 + l * BLW; const gr = c.createLinearGradient(0, 0, 0, H); gr.addColorStop(0, l % 2 ? 'rgba(249,115,22,.05)' : 'rgba(6,182,212,.05)'); gr.addColorStop(1, l % 2 ? 'rgba(249,115,22,.2)' : 'rgba(6,182,212,.22)'); c.fillStyle = gr; c.fillRect(x, 0, BLW, H); c.strokeStyle = 'rgba(6,182,212,.25)'; c.lineWidth = 2; c.strokeRect(x, 0, BLW, H); if (S.flash[l] > 0) { c.fillStyle = 'rgba(255,255,255,' + S.flash[l] * 3 + ')'; c.fillRect(x, HITY - 60, BLW, 120); } }
      c.fillStyle = '#0891b2'; c.fillRect(BX0, HITY - 3, BLW * 4, 6); for (let l = 0; l < 4; l++) { const x = BX0 + l * BLW + BLW / 2; c.strokeStyle = l % 2 ? '#f97316' : '#22d3ee'; c.lineWidth = 6; c.beginPath(); c.arc(x, HITY, 36, 0, 7); c.stroke(); c.fillStyle = '#64748b'; c.font = g.font(700, 20); c.textAlign = 'center'; c.fillText('DFJK'[l], x, HITY + 70); }
      const sp = (HITY + 40) / FALL; S.notes.forEach((n) => { if (n.hit) return; const y = HITY - (n.t - S.T) * sp; if (y < -40 || y > H + 40) return; const x = BX0 + n.lane * BLW + BLW / 2, col = n.lane % 2 ? '#f97316' : '#22d3ee'; c.globalAlpha = n.miss ? 0.3 : 1; c.fillStyle = col; c.beginPath(); c.moveTo(x, y - 34); c.bezierCurveTo(x + 32, y - 4, x + 28, y + 26, x, y + 26); c.bezierCurveTo(x - 28, y + 26, x - 32, y - 4, x, y - 34); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(x - 9, y - 2, 5, 10, 0.3, 0, 7); c.fill(); c.globalAlpha = 1; });
      stat(g, 'POINTS', g.score || 0, 110, 36); c.textAlign = 'right'; c.fillStyle = '#f97316'; c.font = g.font(700, 22); if (S.combo > 1) c.fillText('Combo x' + S.combo, W - 24, 60); if (S.j[1] > 0) { c.globalAlpha = clamp(S.j[1] * 3, 0, 1); c.textAlign = 'center'; c.font = g.font(700, 34); c.fillStyle = S.j[0] === 'Miss' ? '#94a3b8' : '#f97316'; c.fillText(S.j[0], W / 2, 250); c.globalAlpha = 1; }
      if (S.cd > 0) { c.textAlign = 'center'; c.font = g.font(700, 90); c.fillStyle = '#fff'; c.strokeStyle = '#0891b2'; c.lineWidth = 9; c.lineJoin = 'round'; c.strokeText(String(Math.ceil(S.cd)), W / 2, 300); c.fillText(String(Math.ceil(S.cd)), W / 2, 300); }
    }
  });

  // ================= Float Stack: stack the slabs =================
  const SLH = 36, BASEY = 470;
  window.GameKit.stack = (onClose) => window.GameKit.run({
    title: ['Float', 'Stack'], sub: 'Stack the floating slabs as high as you can!', bestKey: 'vida_stack_best', unit: ' slabs', onClose,
    help: ['Press Space, Enter or click to drop the sliding slab', 'Only the part that lands on the slab below stays  ·  a perfect drop keeps it all, and streaks make the slab grow back'],
    start(g) { g.S = { slabs: [{ x: W / 2 - 150, w: 300 }], cur: { x: 40, w: 300, dir: 1 }, cam: 0, streak: 0, shards: [], hue: 0 }; g.score = 0; },
    key(g, k, down) { if (down && (k === ' ' || k === 'Enter')) drop(g); }, down(g) { drop(g); },
    update(g, dt) {
      const S = g.S, n = S.slabs.length, sp = Math.min(640, 250 + n * 9); S.cur.x += S.cur.dir * sp * dt; if (S.cur.x < 30) { S.cur.x = 30; S.cur.dir = 1; } if (S.cur.x + S.cur.w > W - 30) { S.cur.x = W - 30 - S.cur.w; S.cur.dir = -1; }
      const tgt = Math.max(0, (n - 7) * SLH); S.cam += (tgt - S.cam) * Math.min(1, dt * 5); S.shards.forEach((s) => { s.vy += 900 * dt; s.y += s.vy * dt; s.x += s.vx * dt; s.a -= dt * 0.9; }); S.shards = S.shards.filter((s) => s.a > 0);
    },
    draw(g) {
      const c = g.c, S = g.S; if (!S.slabs) { S.slabs = [{ x: 330, w: 300 }]; S.cur = { x: 40, w: 300, dir: 1 }; S.cam = 0; S.shards = []; S.streak = 0; }
      const sky = c.createLinearGradient(0, 0, 0, H); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d4f6fb'); c.fillStyle = sky; c.fillRect(0, 0, W, H); dots(g);
      const wy = BASEY + SLH + S.cam; if (wy < H + 50) { const wg = c.createLinearGradient(0, wy, 0, H); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0a9cc0'); c.fillStyle = wg; c.fillRect(0, wy, W, H - wy); }
      const slab = (x, y, w, i) => { const col = ['#22d3ee', '#f97316'][i % 2]; c.fillStyle = 'rgba(8,80,110,.18)'; g.rr(x + 3, y + 6, w, SLH - 4, 10); c.fill(); c.fillStyle = col; g.rr(x, y, w, SLH - 4, 10); c.fill(); c.fillStyle = 'rgba(255,255,255,.45)'; g.rr(x + 6, y + 4, Math.max(2, w - 12), 6, 3); c.fill(); };
      S.slabs.forEach((s, i) => { const y = BASEY - i * SLH + S.cam; if (y > -SLH && y < H + SLH) slab(s.x, y, s.w, i); });
      const ty = BASEY - S.slabs.length * SLH + S.cam; slab(S.cur.x, ty, S.cur.w, S.slabs.length);
      S.shards.forEach((s) => { c.globalAlpha = clamp(s.a, 0, 1); c.fillStyle = s.col; g.rr(s.x, s.y, s.w, SLH - 4, 8); c.fill(); c.globalAlpha = 1; });
      stat(g, 'SLABS', S.slabs.length - 1, 110, 36); if (S.streak > 1) { c.textAlign = 'right'; c.fillStyle = '#f97316'; c.font = g.font(700, 20); c.fillText('Perfect x' + S.streak, W - 24, 50); }
    }
  });
  function drop(g) {
    const S = g.S, top = S.slabs[S.slabs.length - 1], cur = S.cur, ov = Math.min(cur.x + cur.w, top.x + top.w) - Math.max(cur.x, top.x);
    if (ov <= 0) { S.shards.push({ x: cur.x, y: BASEY - S.slabs.length * SLH + S.cam, w: cur.w, vx: 0, vy: 0, a: 1, col: '#f97316' }); g.over('The tower reached ' + (S.slabs.length - 1) + ' slabs!'); return; }
    let nx = Math.max(cur.x, top.x), nw = ov; const ty = BASEY - S.slabs.length * SLH + S.cam;
    if (Math.abs(cur.x - top.x) < 7) { nx = top.x; nw = top.w; S.streak++; g.say(S.streak > 1 ? 'Perfect x' + S.streak : 'Perfect!', 0.7); g.tone(700 + S.streak * 40, 0.12, 'sine', 0.07); if (S.streak >= 3) { nw = Math.min(300, nw + 12); nx = Math.max(30, nx - 6); } g.burst(nx + nw / 2, ty, 12, ['#f97316', '#fff'], 200); }
    else { S.streak = 0; g.tone(300, 0.08, 'triangle', 0.05); const cutL = cur.x < top.x ? top.x - cur.x : 0, cutR = cur.x + cur.w > top.x + top.w ? cur.x + cur.w - (top.x + top.w) : 0; if (cutL > 0) S.shards.push({ x: cur.x, y: ty, w: cutL, vx: -60, vy: 0, a: 1, col: S.slabs.length % 2 ? '#f97316' : '#22d3ee' }); if (cutR > 0) S.shards.push({ x: top.x + top.w, y: ty, w: cutR, vx: 60, vy: 0, a: 1, col: S.slabs.length % 2 ? '#f97316' : '#22d3ee' }); }
    S.slabs.push({ x: nx, w: nw }); g.score = S.slabs.length - 1; S.cur = { x: S.slabs.length % 2 ? 30 : W - 30 - nw, w: nw, dir: S.slabs.length % 2 ? 1 : -1 };
  }

  // ================= Code Splash: type the JavaScript words =================
  const WORDS = ['let', 'var', 'if', 'for', 'new', 'try', 'map', 'null', 'true', 'else', 'this', 'push', 'case', 'void', 'const', 'false', 'break', 'class', 'async', 'await', 'catch', 'while', 'yield', 'super', 'throw', 'filter', 'return', 'import', 'export', 'switch', 'typeof', 'static', 'delete', 'reduce', 'default', 'extends', 'finally', 'promise', 'forEach', 'function', 'continue', 'document', 'constructor', 'undefined'];
  function pick(S, pops) { const max = Math.min(12, 4 + Math.floor(pops / 4)), used = S.balls.map((b) => b.w[0]); for (let i = 0; i < 14; i++) { const w = WORDS[Math.floor(Math.random() * WORDS.length)]; if (w.length <= max && !used.includes(w[0])) return w; } return WORDS[Math.floor(Math.random() * 12)]; }
  window.GameKit.code = (onClose) => window.GameKit.run({
    title: ['Code', 'Splash'], sub: 'Type the JavaScript word on a balloon to pop it before it lands!', bestKey: 'vida_code_best', unit: ' points', onClose, typing: true,
    help: ['Type the letters of a word (start with its first letter)  ·  Backspace lets go of a word', 'Real JavaScript words, so you pick up the language while you play  ·  three landings and the game ends'],
    start(g) { g.S = { balls: [], tm: 0.4, lives: 3, tgt: null, typed: 0, pops: 0, combo: 0 }; },
    key(g, k, down) { const S = g.S; if (!down) return; if (k === 'Backspace') { S.tgt = null; S.typed = 0; return; } if (k.length !== 1 || !/[a-z]/i.test(k)) return; const ch = k.toLowerCase();
      if (!S.tgt) { const cand = S.balls.filter((b) => b.w[0].toLowerCase() === ch).sort((a, b) => b.y - a.y)[0]; if (!cand) { S.combo = 0; g.tone(160, 0.08, 'sawtooth', 0.04); return; } S.tgt = cand; S.typed = 1; g.tone(560, 0.05, 'triangle', 0.04); }
      else if (S.tgt.w[S.typed].toLowerCase() === ch) { S.typed++; g.tone(560 + S.typed * 25, 0.05, 'triangle', 0.04); } else { S.combo = 0; g.shake = 0.1; g.tone(160, 0.1, 'sawtooth', 0.05); return; }
      if (S.typed >= S.tgt.w.length) { const b = S.tgt; g.score += b.w.length * 10 + Math.min(S.combo, 10) * 5; S.combo++; S.pops++; g.burst(b.x, b.y, 16, ['#22d3ee', '#f97316', '#fff'], 300); g.tone(820, 0.15, 'sine', 0.07); S.balls.splice(S.balls.indexOf(b), 1); S.tgt = null; S.typed = 0; } },
    update(g, dt) {
      const S = g.S; S.tm -= dt; if (S.tm <= 0) { S.tm = Math.max(0.9, 2.3 - S.pops * 0.04) * rnd(0.8, 1.2); const w = pick(S, S.pops); g.c.font = g.font(700, 22); const tw = g.c.measureText(w).width + 34; S.balls.push({ w, x: rnd(40 + tw / 2, W - 40 - tw / 2), y: -30, v: Math.min(120, 38 + S.pops * 1.8), tw, col: Math.random() < 0.5 ? '#22d3ee' : '#f97316' }); }
      for (let i = S.balls.length - 1; i >= 0; i--) { const b = S.balls[i]; b.y += b.v * dt; if (b.y > 462) { S.balls.splice(i, 1); if (S.tgt === b) { S.tgt = null; S.typed = 0; } S.lives--; S.combo = 0; g.shake = 0.2; g.tone(190, 0.3, 'sawtooth', 0.06); g.burst(b.x, 480, 14, ['#fff', '#22d3ee'], 260); g.say('Splash!', 0.7); if (S.lives <= 0) { g.over('Too many balloons landed! ' + g.score + ' points'); return; } } }
    },
    draw(g) {
      const c = g.c, S = g.S; if (!S.balls) { S.balls = []; S.lives = 3; S.combo = 0; } const sky = c.createLinearGradient(0, 0, 0, H); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d4f6fb'); c.fillStyle = sky; c.fillRect(0, 0, W, H); dots(g);
      const wg = c.createLinearGradient(0, 470, 0, H); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0a9cc0'); c.fillStyle = wg; c.fillRect(0, 470, W, 70); c.strokeStyle = 'rgba(255,255,255,.4)'; c.lineWidth = 2; c.beginPath(); for (let x = 0; x <= W; x += 14) { const y = 482 + Math.sin(g.t * 2 + x * 0.05) * 4; x ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke();
      S.balls.forEach((b) => { const on = S.tgt === b; c.strokeStyle = 'rgba(100,116,139,.5)'; c.lineWidth = 2; c.beginPath(); c.moveTo(b.x, b.y + 22); c.lineTo(b.x + Math.sin(g.t * 3 + b.x) * 4, b.y + 54); c.stroke(); c.fillStyle = 'rgba(8,80,110,.15)'; g.rr(b.x - b.tw / 2 + 3, b.y - 17, b.tw, 40, 20); c.fill(); c.fillStyle = on ? '#ffffff' : b.col; g.rr(b.x - b.tw / 2, b.y - 20, b.tw, 40, 20); c.fill(); if (on) { c.strokeStyle = '#f97316'; c.lineWidth = 4; c.stroke(); }
        c.font = g.font(700, 22); const full = b.w, done = on ? full.slice(0, S.typed) : '', rest = full.slice(done.length), w1 = c.measureText(done).width, w2 = c.measureText(rest).width, x0 = b.x - (w1 + w2) / 2; c.textAlign = 'left'; c.fillStyle = '#f97316'; c.fillText(done, x0, b.y + 8); c.fillStyle = on ? '#0c2f3f' : '#ffffff'; c.fillText(rest, x0 + w1, b.y + 8); });
      stat(g, 'POINTS', g.score || 0, 110, 36); drops(g, S.lives, 36); if ((S.combo || 0) > 2) { c.textAlign = 'right'; c.fillStyle = '#f97316'; c.font = g.font(700, 18); c.fillText('Combo x' + S.combo, W - 24, 92); }
    }
  });
})();
