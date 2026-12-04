/* Vida games, part 8: Pool Memory (match the pairs against the clock), Duck Pop (whack the ducks, spare the urchins) and Slide Runner (race down a water slide, dodge and grab rings). */
(function () {
  'use strict';
  const W = 960, H = 540, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v)), TAU = Math.PI * 2;
  function clock(g, s, x, y) { const c = g.c; c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('TIME', x, y); c.font = g.font(700, 32); c.fillStyle = s < 10 ? '#f97316' : '#0c2f3f'; c.fillText(Math.max(0, Math.ceil(s)) + 's', x, y + 34); }
  function bgDots(g, y1, y2, tint) { const c = g.c; c.fillStyle = tint || 'rgba(6,182,212,.13)'; for (let x = 20; x < W; x += 34) for (let y = y1; y < y2; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); } }

  // ================= Pool Memory =================
  const SYM = [
    (c, s) => { c.fillStyle = '#fff'; c.beginPath(); c.arc(0, 0, s, 0, 7); c.fill(); c.save(); c.beginPath(); c.arc(0, 0, s, 0, 7); c.clip(); c.strokeStyle = '#22d3ee'; c.lineWidth = s * 0.4; c.beginPath(); c.arc(-s * 1.1, 0, s * 1.1, -1, 1); c.stroke(); c.strokeStyle = '#f97316'; c.beginPath(); c.arc(s * 1.1, 0, s * 1.1, Math.PI - 1, Math.PI + 1); c.stroke(); c.restore(); c.strokeStyle = '#0891b2'; c.lineWidth = 3; c.beginPath(); c.arc(0, 0, s, 0, 7); c.stroke(); },
    (c, s) => { for (let k = 0; k < 8; k++) { c.fillStyle = k % 2 ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, s, k * Math.PI / 4, (k + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#e0f7fb'; c.beginPath(); c.arc(0, 0, s * 0.45, 0, 7); c.fill(); },
    (c, s) => { c.fillStyle = '#22d3ee'; c.beginPath(); c.moveTo(0, -s); c.bezierCurveTo(s * 0.9, -s * 0.1, s * 0.8, s, 0, s); c.bezierCurveTo(-s * 0.8, s, -s * 0.9, -s * 0.1, 0, -s); c.fill(); c.fillStyle = 'rgba(255,255,255,.6)'; c.beginPath(); c.ellipse(-s * 0.3, s * 0.1, s * 0.14, s * 0.3, 0.3, 0, 7); c.fill(); },
    (c, s) => { c.fillStyle = '#f97316'; c.beginPath(); for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + i * Math.PI / 5, r = i % 2 ? s * 0.45 : s; c[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r, Math.sin(a) * r); } c.closePath(); c.fill(); },
    (c, s) => { c.fillStyle = '#fcd34d'; c.beginPath(); c.arc(0, 0, s * 0.55, 0, 7); c.fill(); c.strokeStyle = '#f97316'; c.lineWidth = 4; c.lineCap = 'round'; for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; c.beginPath(); c.moveTo(Math.cos(a) * s * 0.72, Math.sin(a) * s * 0.72); c.lineTo(Math.cos(a) * s, Math.sin(a) * s); c.stroke(); } },
    (c, s) => { c.fillStyle = '#06b6d4'; c.beginPath(); c.ellipse(-s * 0.1, 0, s * 0.75, s * 0.45, 0, 0, 7); c.fill(); c.beginPath(); c.moveTo(s * 0.55, 0); c.lineTo(s, -s * 0.45); c.lineTo(s, s * 0.45); c.closePath(); c.fill(); c.fillStyle = '#fff'; c.beginPath(); c.arc(-s * 0.45, -s * 0.1, s * 0.12, 0, 7); c.fill(); },
    (c, s) => { c.fillStyle = '#fed7aa'; c.beginPath(); c.moveTo(0, s * 0.8); for (let k = 0; k <= 5; k++) { const a = Math.PI + k * Math.PI / 5; c.lineTo(Math.cos(a) * s, s * 0.8 + Math.sin(a) * s * 1.5); } c.closePath(); c.fill(); c.strokeStyle = '#f97316'; c.lineWidth = 3; for (let k = 1; k < 5; k++) { const a = Math.PI + k * Math.PI / 5; c.beginPath(); c.moveTo(0, s * 0.8); c.lineTo(Math.cos(a) * s, s * 0.8 + Math.sin(a) * s * 1.5); c.stroke(); } },
    (c, s) => { c.strokeStyle = '#22d3ee'; c.lineWidth = 7; c.lineCap = 'round'; for (let r = -1; r <= 1; r++) { c.beginPath(); for (let x = -s; x <= s; x += 6) { const y = r * s * 0.55 + Math.sin(x * 0.12 + r) * s * 0.18; x > -s ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); } }
  ];
  function board(level) { const pairs = Math.min(8, 5 + level), ids = []; for (let i = 0; i < pairs; i++) ids.push(i, i); for (let i = ids.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [ids[i], ids[j]] = [ids[j], ids[i]]; } const cols = 4, rows = Math.ceil(ids.length / cols), cw = 136, ch = 96, gx = 16, gy = 14, x0 = (W - (cols * cw + (cols - 1) * gx)) / 2, y0 = 118 + (4 - rows) * 36; return ids.map((s, i) => ({ s, x: x0 + (i % cols) * (cw + gx), y: y0 + Math.floor(i / cols) * (ch + gy), w: cw, h: ch, up: 0, face: false, done: false })); }
  window.GameKit.memory = (onClose) => window.GameKit.run({
    title: ['Pool', 'Memory'], sub: 'Match the pairs before the clock runs out!', bestKey: 'vida_memory_best', unit: ' points', onClose,
    help: ['Click two cards to flip them  ·  matching pairs stay open', 'Each pair is worth points, streaks are worth more, and a cleared board adds time'],
    start(g) { g.S = { level: 1, cards: board(1), first: null, lock: 0, streak: 0, time: 70 }; },
    down(g, p) { const S = g.S; if (S.lock > 0) return; const cd = S.cards.find((q) => !q.done && !q.face && p.x > q.x && p.x < q.x + q.w && p.y > q.y && p.y < q.y + q.h); if (!cd) return; cd.face = true; g.tone(520 + cd.s * 30, 0.08, 'triangle', 0.05); if (!S.first) { S.first = cd; return; }
      if (S.first.s === cd.s) { S.first.done = cd.done = true; S.streak++; g.score += 100 + Math.min(S.streak - 1, 4) * 25; g.burst(cd.x + cd.w / 2, cd.y + cd.h / 2, 14, ['#f97316', '#22d3ee', '#fff'], 260); g.tone(760 + S.streak * 60, 0.2, 'sine', 0.07); S.first = null; if (S.cards.every((q) => q.done)) { S.level++; S.time += 10; g.say('Board cleared! +10s', 1.2); S.lock = 0.9; S.next = true; } }
      else { S.streak = 0; S.lock = 0.8; S.pair = [S.first, cd]; S.first = null; g.tone(220, 0.2, 'sawtooth', 0.04); } },
    update(g, dt) {
      const S = g.S; S.time -= dt; if (S.time <= 0) { g.over('Time is up! ' + g.score + ' points'); return; }
      S.cards.forEach((q) => { const to = q.face || q.done ? 1 : 0; q.up += (to - q.up) * Math.min(1, dt * 14); });
      if (S.lock > 0) { S.lock -= dt; if (S.lock <= 0) { if (S.pair) { S.pair.forEach((q) => { q.face = false; }); S.pair = null; } if (S.next) { S.cards = board(S.level); S.next = false; } } }
    },
    draw(g) {
      const c = g.c, S = g.S; c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); bgDots(g, 14, H); if (!S.cards) { S.cards = board(1); S.time = 70; S.streak = 0; }
      (S.cards).forEach((q) => { const sx = Math.max(0.04, Math.abs(Math.cos(q.up * Math.PI))), face = q.up > 0.5; c.save(); c.translate(q.x + q.w / 2, q.y + q.h / 2); c.scale(sx, 1); c.fillStyle = 'rgba(8,80,110,.18)'; g.rr(-q.w / 2 + 3, -q.h / 2 + 6, q.w, q.h, 16); c.fill();
        if (face) { c.fillStyle = q.done ? '#e0fbff' : '#ffffff'; g.rr(-q.w / 2, -q.h / 2, q.w, q.h, 16); c.fill(); c.strokeStyle = q.done ? '#22d3ee' : '#fed7aa'; c.lineWidth = 4; c.stroke(); c.save(); SYM[q.s](c, 30); c.restore(); }
        else { const gr = c.createLinearGradient(0, -q.h / 2, 0, q.h / 2); gr.addColorStop(0, '#00d9f5'); gr.addColorStop(1, '#0bb5d6'); c.fillStyle = gr; g.rr(-q.w / 2, -q.h / 2, q.w, q.h, 16); c.fill(); c.strokeStyle = 'rgba(255,255,255,.7)'; c.lineWidth = 3; g.rr(-q.w / 2 + 8, -q.h / 2 + 8, q.w - 16, q.h - 16, 10); c.stroke(); c.fillStyle = '#f97316'; c.beginPath(); c.arc(0, 0, 14, 0, 7); c.fill(); c.fillStyle = '#fff'; c.beginPath(); c.arc(0, 0, 6, 0, 7); c.fill(); } c.restore(); });
      clock(g, S.time || 0, 110, 36); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('POINTS', W - 28, 36); c.fillStyle = '#0c2f3f'; c.font = g.font(700, 32); c.fillText(String(g.score || 0), W - 28, 70); if ((S.streak || 0) > 1) { c.fillStyle = '#f97316'; c.font = g.font(700, 16); c.fillText('Streak x' + S.streak, W - 28, 94); }
    }
  });

  // ================= Duck Pop =================
  const HOLES = []; for (let r = 0; r < 3; r++) for (let q = 0; q < 3; q++) HOLES.push({ x: 300 + q * 180, y: 200 + r * 120, up: 0, kind: '', life: 0, wait: rnd(0.2, 1.5), hit: 0 });
  const KEYS9 = ['q', 'w', 'e', 'a', 's', 'd', 'z', 'x', 'c'];
  function whack(g, i) { const S = g.S, h = S.holes[i]; if (!h || h.up < 0.45 || h.hit > 0) return; h.hit = 0.4; h.life = 0; h.popped = true; if (h.kind === 'urchin') { S.time = Math.max(0, S.time - 4); g.score = Math.max(0, g.score - 3); g.shake = 0.25; g.say('Ouch! -4 seconds', 0.8); g.tone(150, 0.3, 'sawtooth', 0.06); g.burst(h.x, h.y, 14, ['#475569', '#94a3b8'], 240); } else { const pts = h.kind === 'gold' ? 5 : 1; g.score += pts; S.combo++; g.tone(h.kind === 'gold' ? 900 : 620 + Math.min(8, S.combo) * 30, 0.1, 'triangle', 0.06); g.burst(h.x, h.y - 20, h.kind === 'gold' ? 18 : 8, h.kind === 'gold' ? ['#f97316', '#fff'] : ['#22d3ee', '#fff'], 240); } }
  window.GameKit.duck = (onClose) => window.GameKit.run({
    title: ['Duck', 'Pop'], sub: 'Pop the ducks as they bob up, and leave the urchins alone!', bestKey: 'vida_duck_best', unit: ' points', onClose,
    help: ['Click a duck (or press Q W E / A S D / Z X C, like the keys on the keyboard)', 'Yellow duck +1  ·  golden duck +5  ·  spiky urchin takes away 4 seconds'],
    start(g) { g.S = { time: 45, combo: 0, el: 0, holes: HOLES.map((h) => Object.assign({}, h, { up: 0, kind: '', life: 0, wait: rnd(0.2, 1.5), hit: 0 })) }; },
    key(g, k, down) { const i = KEYS9.indexOf(k); if (down && i >= 0) whack(g, i); },
    down(g, p) { const S = g.S; let best = -1, bd = 70; S.holes.forEach((h, i) => { const d = Math.hypot(p.x - h.x, p.y - (h.y - 26 * h.up)); if (d < bd) { bd = d; best = i; } }); if (best >= 0) whack(g, best); },
    update(g, dt) {
      const S = g.S; S.time -= dt; S.el += dt; if (S.time <= 0) { g.over('Time is up! ' + g.score + ' points'); return; } const speed = 1 + S.el / 40;
      S.holes.forEach((h) => { h.hit = Math.max(0, h.hit - dt); if (!h.kind) { h.wait -= dt; h.up = Math.max(0, h.up - dt * 6); if (h.wait <= 0 && S.holes.filter((q) => q.kind).length < 2 + Math.floor(S.el / 15)) { const r = Math.random(); h.kind = r < 0.14 ? 'urchin' : r < 0.28 ? 'gold' : 'duck'; h.life = Math.max(0.6, rnd(1.1, 1.8) / speed); h.up = 0; } else if (h.wait <= 0) h.wait = 0.2; return; }
        if (h.hit > 0) h.up = Math.max(0, h.up - dt * 5); else if (h.life > 0) { h.up = Math.min(1, h.up + dt * 7); h.life -= dt; } else h.up -= dt * 6;
        if (h.up <= 0 && h.life <= 0 && h.hit <= 0) { if (!h.popped && h.kind !== 'urchin') S.combo = 0; h.kind = ''; h.up = 0; h.popped = false; h.wait = rnd(0.25, 1.1) / speed; } });
    },
    draw(g) {
      const c = g.c, S = g.S, t = g.t; if (!S.holes) { S.holes = HOLES.map((h) => Object.assign({}, h, { up: 0, kind: '', life: 0, hit: 0 })); S.time = 45; S.combo = 0; }
      const sky = c.createLinearGradient(0, 0, 0, H); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d4f6fb'); c.fillStyle = sky; c.fillRect(0, 0, W, H); bgDots(g, 14, 120); const wg = c.createLinearGradient(0, 140, 0, H); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; g.rr(150, 130, 660, 400, 40); c.fill();
      c.strokeStyle = 'rgba(255,255,255,.25)'; c.lineWidth = 2; for (let k = 0; k < 6; k++) { c.beginPath(); for (let x = 170; x <= 790; x += 14) { const y = 160 + k * 62 + Math.sin(t * 1.5 + x * 0.04 + k) * 5; x > 170 ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); }
      S.holes.forEach((h, i) => { c.fillStyle = 'rgba(8,80,110,.28)'; c.beginPath(); c.ellipse(h.x, h.y + 18, 62, 22, 0, 0, 7); c.fill(); if (h.kind && h.up > 0) { c.save(); c.beginPath(); c.rect(h.x - 80, h.y - 120, 160, 138); c.clip(); const y = h.y + 26 - h.up * 62; c.translate(h.x, y);
          if (h.kind === 'urchin') { c.fillStyle = '#334155'; c.beginPath(); c.arc(0, 0, 26, 0, 7); c.fill(); c.strokeStyle = '#475569'; c.lineWidth = 4; c.lineCap = 'round'; for (let k = 0; k < 14; k++) { const a = k / 14 * TAU; c.beginPath(); c.moveTo(Math.cos(a) * 26, Math.sin(a) * 26); c.lineTo(Math.cos(a) * 38, Math.sin(a) * 38); c.stroke(); } c.fillStyle = '#fff'; c.beginPath(); c.arc(-8, -3, 4, 0, 7); c.arc(8, -3, 4, 0, 7); c.fill(); }
          else { const col = h.kind === 'gold' ? '#f97316' : '#fcd34d'; c.fillStyle = col; c.beginPath(); c.ellipse(0, 12, 34, 26, 0, 0, 7); c.fill(); c.beginPath(); c.arc(0, -16, 22, 0, 7); c.fill(); c.fillStyle = h.kind === 'gold' ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(14, -14); c.lineTo(34, -10); c.lineTo(14, -4); c.closePath(); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-6, -20, 3.2, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.5)'; c.beginPath(); c.ellipse(-14, 4, 10, 6, -0.4, 0, 7); c.fill(); if (h.kind === 'gold') { c.fillStyle = '#fff'; c.font = g.font(700, 12); c.textAlign = 'center'; c.fillText('x5', 0, 24); } }
          c.restore(); }
        c.strokeStyle = '#fff'; c.lineWidth = 6; c.beginPath(); c.ellipse(h.x, h.y + 18, 62, 22, 0, 0.1, Math.PI - 0.1); c.stroke(); c.fillStyle = 'rgba(15,23,42,.35)'; c.font = g.font(700, 13); c.textAlign = 'center'; c.fillText(KEYS9[i].toUpperCase(), h.x, h.y + 56); });
      clock(g, S.time || 0, 110, 36); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('POINTS', W - 28, 36); c.fillStyle = '#0c2f3f'; c.font = g.font(700, 32); c.fillText(String(g.score || 0), W - 28, 70); if ((S.combo || 0) > 2) { c.fillStyle = '#f97316'; c.font = g.font(700, 16); c.fillText('Combo x' + S.combo, W - 28, 94); }
    }
  });

  // ================= Slide Runner =================
  const SY = 430, LANE = 150, sway = (y, d) => 56 * Math.sin(d * 0.0026 + y * 0.0055), laneX = (i, y, d) => W / 2 + (i - 1) * LANE + sway(y, d);
  window.GameKit.slide = (onClose) => window.GameKit.run({
    title: ['Slide', 'Runner'], sub: 'Whoosh down the water slide, dodge the floaties and grab the rings!', bestKey: 'vida_slide_best', unit: ' points', onClose,
    help: ['Change lane with Left and Right (or A and D), or click the left or right side', 'Orange rings are worth points  ·  hit a floatie and you lose a drop  ·  the slide gets faster'],
    start(g) { g.S = { lane: 1, tx: 1, x: 1, d: 0, v: 330, items: [], nextY: -60, lives: 3, inv: 0, rings: 0 }; },
    key(g, k, down) { const S = g.S; if (!down) return; if (k === 'ArrowLeft' || k === 'a') S.lane = Math.max(0, S.lane - 1); else if (k === 'ArrowRight' || k === 'd') S.lane = Math.min(2, S.lane + 1); },
    down(g, p) { const S = g.S; S.lane = clamp(S.lane + (p.x < W / 2 ? -1 : 1), 0, 2); },
    update(g, dt) {
      const S = g.S; S.v = Math.min(760, 330 + S.d * 0.016); S.d += S.v * dt; S.inv = Math.max(0, S.inv - dt); g.score = Math.floor(S.d / 20) + S.rings * 25; S.x += (S.lane - S.x) * Math.min(1, dt * 14);
      S.items.forEach((o) => { o.y += S.v * dt; }); S.nextY += S.v * dt; while (S.nextY > 0) { S.nextY -= rnd(230, 330) - Math.min(90, S.d * 0.004); const free = Math.floor(Math.random() * 3), n = Math.random() < 0.35 + Math.min(0.3, S.d * 0.00005) ? 2 : 1, used = [free]; for (let k = 0; k < n; k++) { let ln; do ln = Math.floor(Math.random() * 3); while (used.includes(ln)); used.push(ln); S.items.push({ lane: ln, y: S.nextY - 80, type: 'float', rot: rnd(0, 6) }); } if (Math.random() < 0.7) S.items.push({ lane: free, y: S.nextY - 80 - rnd(0, 60), type: 'ring' }); }
      for (let i = S.items.length - 1; i >= 0; i--) { const o = S.items[i]; if (o.y > H + 60) { S.items.splice(i, 1); continue; } if (Math.abs(o.y - SY) < 38 && Math.abs(o.lane - S.x) < 0.45) { if (o.type === 'ring') { S.items.splice(i, 1); S.rings++; g.tone(900 + S.rings * 15, 0.1, 'sine', 0.06); g.burst(laneX(o.lane, SY, S.d), SY, 10, ['#f97316', '#fff'], 220); } else if (S.inv <= 0) { S.items.splice(i, 1); S.lives--; S.inv = 1.4; g.shake = 0.25; g.tone(170, 0.3, 'sawtooth', 0.06); g.burst(laneX(o.lane, SY, S.d), SY, 16, ['#fff', '#22d3ee'], 300); g.say(S.lives > 0 ? 'Bump!' : 'Wipeout!', 0.8); if (S.lives <= 0) { g.over('Wipeout! You scored ' + g.score + ' points'); return; } } } }
    },
    draw(g) {
      const c = g.c, S = g.S, t = g.t; if (S.d == null) { S.d = 0; S.x = 1; S.items = []; S.lives = 3; S.inv = 0; S.rings = 0; S.lane = 1; }
      c.fillStyle = '#f4fcfe'; c.fillRect(0, 0, W, H); const d = S.d;
      // the slide: a wide tube that sways; two bright rails and a stream of water
      for (let y = 0; y <= H; y += 6) { const cx = W / 2 + sway(y, d), half = LANE * 1.55; c.fillStyle = '#18c5e2'; c.fillRect(cx - half, y, half * 2, 7); }
      for (let y = 0; y <= H; y += 6) { const cx = W / 2 + sway(y, d), half = LANE * 1.55; c.fillStyle = 'rgba(255,255,255,.12)'; c.fillRect(cx - 18 - ((y * 3 + d * 0.5) % 90) * 0, y, 36, 7); const seg = Math.floor((y + d * 0.9) / 60) % 2; c.fillStyle = seg ? '#f97316' : '#ffffff'; c.fillRect(cx - half - 16, y, 16, 7); c.fillRect(cx + half, y, 16, 7); }
      c.strokeStyle = 'rgba(255,255,255,.35)'; c.lineWidth = 3; c.setLineDash([18, 26]); c.lineDashOffset = -d * 0.6; for (let k = -1; k <= 1; k += 2) { c.beginPath(); for (let y = 0; y <= H; y += 8) { const x = W / 2 + k * LANE * 0.5 + sway(y, d); y ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); } c.setLineDash([]);
      S.items.slice().sort((a, b) => a.y - b.y).forEach((o) => { const x = laneX(o.lane, o.y, d), y = o.y; if (o.type === 'ring') { c.strokeStyle = '#f97316'; c.lineWidth = 9; c.beginPath(); c.arc(x, y, 20 + Math.sin(t * 6 + o.y) * 1.5, 0, 7); c.stroke(); c.strokeStyle = '#fff'; c.lineWidth = 3; c.beginPath(); c.arc(x, y, 20, 0.4, 1.9); c.stroke(); } else { c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(x + 4, y + 8, 40, 30, 0, 0, 7); c.fill(); for (let k = 0; k < 8; k++) { c.fillStyle = k % 2 ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(x, y); c.arc(x, y, 38, k * Math.PI / 4 + o.rot, (k + 1) * Math.PI / 4 + o.rot); c.closePath(); c.fill(); } c.fillStyle = '#18c5e2'; c.beginPath(); c.arc(x, y, 17, 0, 7); c.fill(); } });
      // you, lying on a mat
      const px = W / 2 + (S.x - 1) * LANE + sway(SY, d); if (S.inv <= 0 || Math.floor(t * 14) % 2) { c.save(); c.translate(px, SY); c.rotate((S.lane - S.x) * -0.25 + sway(SY, d + 40) / 400); c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(4, 10, 30, 42, 0, 0, 7); c.fill(); c.fillStyle = '#f97316'; g.rr(-24, -36, 48, 74, 20); c.fill(); c.fillStyle = '#ffd7b8'; c.beginPath(); c.arc(0, -16, 12, 0, 7); c.fill(); c.fillStyle = '#22d3ee'; g.rr(-14, -6, 28, 34, 12); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-3, -20, 5, 3, 0, 0, 7); c.fill(); c.restore(); }
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('POINTS', 110, 36); c.font = g.font(700, 32); c.fillText(String(g.score || 0), 110, 70); c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('DROPS', W - 24, 36); for (let i = 0; i < 3; i++) { const x = W - 36 - i * 30, on = i < S.lives; c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.45)'; c.beginPath(); c.moveTo(x, 44); c.bezierCurveTo(x + 12, 58, x + 10, 70, x, 70); c.bezierCurveTo(x - 10, 70, x - 12, 58, x, 44); c.fill(); }
    }
  });
})();
