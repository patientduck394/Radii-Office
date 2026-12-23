/* Vida games, part 4: Lap Splash, a swimming race seen from above. Four lanes, three rivals. Swim by tapping Left and Right (or A and D, or click) in rhythm: each stroke pushes you forward and the water slows you down
   again. Change lanes with Up and Down (or the mouse) to dodge floaties and pick up the orange speed rings. First to the wall wins. */
(function () {
  'use strict';
  const TRACK = 5200, LANES = 4, LY = (i) => 150 + i * 100, TOPY = 100, BOTY = 500;
  const rr = (n, a, b) => Math.max(a, Math.min(b, n)), rnd = (a, b) => a + Math.random() * (b - a);
  const CAPS = ['#22d3ee', '#f97316', '#ffffff', '#5eead4'];

  function build() {
    const obs = [], toks = []; let x = 780; while (x < TRACK - 420) { const free = Math.floor(Math.random() * LANES), n = Math.random() < 0.55 ? 1 : 2; const used = []; for (let k = 0; k < n; k++) { let ln; do ln = Math.floor(Math.random() * LANES); while (ln === free || used.includes(ln)); used.push(ln); obs.push({ x: x + rnd(-20, 20), lane: ln, type: Math.random() < 0.6 ? 'ring' : 'ball', hit: 0 }); } if (Math.random() < 0.7) toks.push({ x: x + rnd(90, 150), lane: free, taken: false }); x += rnd(190, 280); }
    return { obs, toks };
  }

  window.GameKit.swim = (onClose) => window.GameKit.run({
    title: ['Lap', 'Splash'], sub: 'Swim to the wall before your rivals!', bestKey: 'vida_swim_best', unit: ' points', onClose,
    help: ['Tap Left and Right (or A and D, or click) in rhythm to swim', 'Up and Down (or the mouse) change lanes  ·  dodge floaties, grab the orange rings'],
    start(g) {
      const w = build(); g.S = { obs: w.obs, toks: w.toks, t: 0, cd: 3.4, tokens: 0, done: false, finishT: 0, order: [], useMouse: false, side: 0, lastTap: -9,
        sw: [{ me: true, x: 0, y: LY(1), lane: 1, v: 0, cap: CAPS[0], ph: 0, fin: 0 }, ...[0, 2, 3].map((ln, i) => ({ me: false, x: 0, y: LY(ln), lane: ln, v: 0, cap: CAPS[i + 1], ph: Math.random() * 6, fin: 0, base: 285 + i * 14 + rnd(-10, 10), burst: Math.random() * 6 }))] };
    },
    key(g, k, down) { const S = g.S; if (!down || S.cd > 0) return; const me = S.sw[0]; if (k === 'ArrowUp' || k === 'w') { me.lane = rr(me.lane - 1, 0, 3); S.useMouse = false; } else if (k === 'ArrowDown' || k === 's') { me.lane = rr(me.lane + 1, 0, 3); S.useMouse = false; } else if (k === 'ArrowLeft' || k === 'a') stroke(g, -1); else if (k === 'ArrowRight' || k === 'd') stroke(g, 1); },
    down(g) { const S = g.S; if (S.cd > 0) return; stroke(g, -S.side || 1); },
    move(g, p) { const S = g.S; if (!S) return; S.useMouse = true; S.mouseLane = rr(Math.floor((p.y - TOPY) / 100), 0, 3); },
    update(g, dt) {
      const S = g.S, me = S.sw[0]; if (S.cd > 0) { const before = Math.ceil(S.cd); S.cd -= dt; if (Math.ceil(S.cd) !== before && S.cd > 0) g.tone(520, 0.12, 'triangle', 0.06); if (S.cd <= 0) { g.say('GO!', 0.8); g.tone(880, 0.3, 'sine', 0.08); } } else if (!S.done) S.t += dt;
      if (S.useMouse && S.mouseLane != null) me.lane = S.mouseLane;
      S.sw.forEach((s, i) => {
        if (s.fin) { s.v *= Math.pow(0.4, dt); s.x += s.v * dt; return; }
        if (!s.me && S.cd <= 0) { s.burst -= dt; const tgt = s.base + Math.sin(S.t * 0.9 + i * 2) * 36 + (s.burst < 0 ? 50 : 0); if (s.burst < -0.7) s.burst = rnd(2, 5); s.v += (tgt - s.v) * Math.min(1, dt * 2.4);
          const near = S.obs.find((o) => o.lane === s.lane && o.x - s.x > 30 && o.x - s.x < 200); if (near && Math.random() < dt * 3) { const opts = [s.lane - 1, s.lane + 1].filter((l) => l >= 0 && l < LANES && !S.obs.some((o) => o.lane === l && Math.abs(o.x - near.x) < 120)); if (opts.length) s.lane = opts[Math.floor(Math.random() * opts.length)]; } }
        s.y += (LY(s.lane) - s.y) * Math.min(1, dt * 9); if (s.me) s.v *= Math.exp(-1.75 * dt); s.v = rr(s.v, 0, 470); s.x += s.v * dt; s.ph += s.v * dt * 0.045;
        S.obs.forEach((o) => { if (o.lane === s.lane && Math.abs(o.x - s.x) < 40 && Math.abs(s.y - LY(o.lane)) < 40 && !(o.hitBy && o.hitBy.includes(s))) { (o.hitBy = o.hitBy || []).push(s); s.v *= 0.3; o.hit = 0.4; if (s.me) { g.shake = 0.2; g.tone(170, 0.25, 'sawtooth', 0.05); g.say('Splash! Slowed down', 0.8); } } });
        if (s.me) S.toks.forEach((tk) => { if (!tk.taken && tk.lane === s.lane && Math.abs(tk.x - s.x) < 34) { tk.taken = true; s.v = Math.min(470, s.v + 120); S.tokens++; g.tone(900, 0.12, 'sine', 0.07); g.burst(640, s.y, 12, ['#f97316', '#fff'], 220); } });
        if (s.x >= TRACK && !s.fin) { s.fin = S.t; S.order.push(s); if (s.me) { const place = S.order.length, pts = Math.max(0, Math.round(1200 - S.t * 45 + S.tokens * 20 + (4 - place) * 120)); g.score = pts; S.done = true; setTimeout(() => { if (g.mode === 'play') g.over(['1st', '2nd', '3rd', '4th'][place - 1] + ' place in ' + S.t.toFixed(1) + 's  ·  ' + pts + ' points'); }, 900); } }
      });
      S.obs.forEach((o) => { o.hit = Math.max(0, o.hit - dt); });
    },
    draw(g) {
      const c = g.c, S = g.S, W = g.W, H = g.H, tm = g.t; if (!S.sw) { S.sw = [{ me: true, x: 0, y: LY(1), lane: 1, v: 0, cap: CAPS[0], ph: 0, fin: 0 }]; S.obs = []; S.toks = []; S.cd = 0; S.t = 0; S.tokens = 0; S.order = []; }
      const me = S.sw[0], cx = rr(me.x - 250, 0, TRACK - W + 160);
      c.fillStyle = '#ffffff'; c.fillRect(0, 0, W, H); c.fillStyle = 'rgba(6,182,212,.12)'; for (let x = 20; x < W; x += 34) for (let y = 14; y < 84; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); }
      const wg = c.createLinearGradient(0, TOPY, 0, BOTY); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; c.fillRect(0, TOPY, W, BOTY - TOPY);
      c.save(); c.beginPath(); c.rect(0, TOPY, W, BOTY - TOPY); c.clip();
      c.strokeStyle = 'rgba(255,255,255,.2)'; c.lineWidth = 2; for (let k = 0; k < 6; k++) { c.beginPath(); for (let i = 0; i <= W; i += 14) { const yy = TOPY + 30 + k * 70 + Math.sin(tm * 1.4 + (i + cx) * 0.03 + k * 1.7) * 6; i ? c.lineTo(i, yy) : c.moveTo(i, yy); } c.stroke(); }
      c.strokeStyle = 'rgba(8,80,110,.25)'; c.lineWidth = 6; for (let i = 0; i < LANES; i++) { const y = LY(i); for (let x = -((cx % 160)); x < W; x += 160) { c.beginPath(); c.moveTo(x, y); c.lineTo(x + 70, y); c.stroke(); } }
      // lane ropes
      for (let i = 0; i <= LANES; i++) { const y = TOPY + i * 100; for (let x = -((cx) % 14); x < W; x += 14) { c.fillStyle = (Math.floor((x + cx) / 14) % 3 === 0) ? '#f97316' : '#ffffff'; c.beginPath(); c.arc(x, y, i === 0 || i === LANES ? 5 : 4, 0, 7); c.fill(); } }
      // start wall and the finish
      if (cx < 80) { c.fillStyle = '#ffffff'; c.fillRect(0, TOPY, 70 - cx, BOTY - TOPY); }
      const fx = TRACK - cx; if (fx < W + 60) { for (let k = 0; k < 20; k++) { c.fillStyle = k % 2 ? '#0c2f3f' : '#ffffff'; c.fillRect(fx, TOPY + k * 20, 14, 20); c.fillStyle = k % 2 ? '#ffffff' : '#0c2f3f'; c.fillRect(fx + 14, TOPY + k * 20, 14, 20); } c.fillStyle = '#fff'; c.fillRect(fx + 28, TOPY, W, BOTY - TOPY); }
      // obstacles and rings
      S.toks.forEach((tk) => { if (tk.taken) return; const x = tk.x - cx, y = LY(tk.lane); if (x < -40 || x > W + 40) return; c.strokeStyle = '#f97316'; c.lineWidth = 7; c.beginPath(); c.arc(x, y, 15 + Math.sin(tm * 6 + tk.x) * 1.5, 0, 7); c.stroke(); c.strokeStyle = '#fff'; c.lineWidth = 2.5; c.beginPath(); c.arc(x, y, 15, 0.3, 1.8); c.stroke(); });
      S.obs.forEach((o) => { const x = o.x - cx, y = LY(o.lane) + Math.sin(tm * 2 + o.x) * 3; if (x < -60 || x > W + 60) return; c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(x + 4, y + 6, 30, 26, 0, 0, 7); c.fill(); if (o.type === 'ring') { for (let k = 0; k < 8; k++) { c.fillStyle = k % 2 ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(x, y); c.arc(x, y, 28 + o.hit * 8, k * Math.PI / 4, (k + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#17b8d8'; c.beginPath(); c.arc(x, y, 14, 0, 7); c.fill(); } else { c.save(); c.translate(x, y); c.rotate(o.x); c.beginPath(); c.arc(0, 0, 24 + o.hit * 8, 0, 7); c.clip(); c.fillStyle = '#fff'; c.fillRect(-30, -30, 60, 60); c.strokeStyle = '#22d3ee'; c.lineWidth = 8; c.beginPath(); c.arc(-26, 0, 26, -1.1, 1.1); c.stroke(); c.strokeStyle = '#f97316'; c.beginPath(); c.arc(26, 0, 26, Math.PI - 1.1, Math.PI + 1.1); c.stroke(); c.restore(); } });
      // swimmers
      S.sw.slice().sort((a, b) => a.y - b.y).forEach((s) => { const x = s.x - cx, y = s.y; if (x < -80 || x > W + 80) return; const sw = Math.sin(s.ph * 3.2) * 0.9; c.save(); c.translate(x, y); c.fillStyle = 'rgba(8,80,110,.25)'; c.beginPath(); c.ellipse(4, 6, 38, 15, 0, 0, 7); c.fill();
        c.strokeStyle = '#ffd7b8'; c.lineWidth = 7; c.lineCap = 'round'; c.beginPath(); c.moveTo(14, -8); c.lineTo(14 + 22 * Math.cos(sw), -8 - 16 * Math.sin(sw) - 8); c.moveTo(14, 8); c.lineTo(14 + 22 * Math.cos(-sw), 8 + 16 * Math.sin(-sw) + 8); c.stroke();
        c.fillStyle = s.me ? '#0891b2' : '#334155'; g.rr(-32, -10, 50, 20, 10); c.fill(); c.fillStyle = s.cap; c.beginPath(); c.arc(24, 0, 12, 0, 7); c.fill(); c.strokeStyle = 'rgba(8,80,110,.4)'; c.lineWidth = 2; c.stroke(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(21, -4, 5, 3, 0, 0, 7); c.fill();
        c.fillStyle = 'rgba(255,255,255,.7)'; for (let k = 0; k < 3; k++) { c.beginPath(); c.arc(-40 - k * 11 - (s.ph * 7) % 9, Math.sin(s.ph + k) * 4, 3 - k * 0.6, 0, 7); c.fill(); } if (s.me) { c.fillStyle = '#f97316'; c.beginPath(); c.moveTo(-6, -22); c.lineTo(6, -22); c.lineTo(0, -14); c.closePath(); c.fill(); } c.restore(); });
      c.restore();
      c.fillStyle = '#fff'; c.fillRect(0, BOTY + 4, W, H - BOTY);
      // HUD: a little map of the race, the speed and the clock
      c.fillStyle = 'rgba(15,23,42,.12)'; g.rr(40, 36, W - 80, 10, 5); c.fill(); S.sw.forEach((s) => { c.fillStyle = s.cap; c.strokeStyle = '#0891b2'; c.lineWidth = 2; c.beginPath(); c.arc(40 + (W - 80) * Math.min(1, s.x / TRACK), 41, s.me ? 9 : 7, 0, 7); c.fill(); c.stroke(); });
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('TIME', 40, 78); c.font = g.font(700, 26); c.fillText((S.t || 0).toFixed(1) + 's', 92, 80);
      c.textAlign = 'center'; c.fillStyle = '#0891b2'; c.font = g.font(700, 13); c.fillText('SPEED', W / 2 - 80, 78); c.fillStyle = 'rgba(15,23,42,.12)'; g.rr(W / 2 - 40, 66, 160, 12, 6); c.fill(); const sp = rr(me.v / 470, 0, 1); c.fillStyle = sp > 0.7 ? '#f97316' : '#22d3ee'; g.rr(W / 2 - 40, 66, Math.max(10, 160 * sp), 12, 6); c.fill();
      c.textAlign = 'right'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('RINGS ' + (S.tokens || 0), W - 40, 78);
      c.textAlign = 'center'; c.fillStyle = '#64748b'; c.font = '600 14px Inter, system-ui, sans-serif'; c.fillText('Tap Left and Right in rhythm  ·  Up and Down change lanes', W / 2, H - 14);
      if (S.cd > 0) { c.fillStyle = '#ffffff'; c.strokeStyle = '#0891b2'; c.lineWidth = 9; c.lineJoin = 'round'; c.font = g.font(700, 96); const n = String(Math.ceil(S.cd)); c.strokeText(S.cd > 3 ? 'Ready' : n, W / 2, 330); c.fillText(S.cd > 3 ? 'Ready' : n, W / 2, 330); }
    }
  });
  function stroke(g, side) {
    const S = g.S, me = S.sw[0]; if (S.cd > 0 || me.fin) return; const now = S.t, gap = now - S.lastTap, alt = side !== S.side;
    let imp = alt ? 118 : 34; if (alt && gap > 0.14 && gap < 0.36) imp *= 1.22; me.v += imp; me.ph += 0.9; S.side = side; S.lastTap = now; g.tone(300 + (alt ? 60 : 0), 0.06, 'triangle', 0.03);
  }
})();
