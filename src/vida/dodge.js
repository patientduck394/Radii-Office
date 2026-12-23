/* Vida games, part 3: Poolside Dodgeball. A pool seen from above. Three players on the far side throw floating dodgeballs at you. Swim out of the way (mouse or WASD or arrows), pick up balls that
   drift loose on your side by swimming over them, and throw them back with a click or Space to knock the other team out. Three hits and you are out. */
(function () {
  'use strict';
  const POOL = { x: 160, y: 26, w: 640, h: 488 }, MID = POOL.y + POOL.h / 2, L = POOL.x + 36, R = POOL.x + POOL.w - 36, BR = 17, PR = 26;
  const rr = (n, a, b) => Math.max(a, Math.min(b, n));
  function ballAt(S, x, y, vx, vy, hostile) { S.balls.push({ x, y, vx, vy, hostile, bounce: 0, a: Math.random() * 6, h: 0 }); }

  window.GameKit.dodge = (onClose) => window.GameKit.run({
    title: ['Poolside', 'Dodgeball'], sub: 'Dodge the throws, then throw the loose balls back!', bestKey: 'vida_dodge_best', unit: ' knockouts', onClose,
    help: ['Swim with the mouse or the arrow keys (or WASD)', 'Swim over a floating ball to grab it  ·  click or Space throws toward the mouse'],
    start(g) {
      g.S = { me: { x: (L + R) / 2, y: POOL.y + POOL.h - 90, hold: 1, inv: 0, lives: 3, face: -1 }, foes: [0, 1, 2].map((i) => ({ x: L + 80 + i * ((R - L - 160) / 2), y: POOL.y + 80, dir: i % 2 ? 1 : -1, sp: 70 + i * 20, throwT: 1.4 + i * 0.7, out: 0, hold: 1, wob: i * 2 })), balls: [], level: 1, hits: 0 };
      const S = g.S; ballAt(S, S.me.x + 90, S.me.y - 40, 0, 0, false); ballAt(S, S.me.x - 110, S.me.y - 70, 0, 0, false); g.say('Dodge! Grab loose balls and throw them back', 2.2);
    },
    down(g) { g.throwNow = true; }, key(g, k, down) { if (down && k === ' ') g.throwNow = true; },
    update(g, dt) {
      const S = g.S, me = S.me, m = g.mouse; S.level = 1 + Math.floor(S.hits / 4); me.inv = Math.max(0, me.inv - dt);
      // movement
      let tx = me.x, ty = me.y; if (m && !(g.keys.ArrowLeft || g.keys.ArrowRight || g.keys.ArrowUp || g.keys.ArrowDown || g.keys.a || g.keys.d || g.keys.w || g.keys.s)) { tx = m.x; ty = m.y; }
      if (g.keys.ArrowLeft || g.keys.a) tx = me.x - 400; if (g.keys.ArrowRight || g.keys.d) tx = me.x + 400; if (g.keys.ArrowUp || g.keys.w) ty = me.y - 400; if (g.keys.ArrowDown || g.keys.s) ty = me.y + 400;
      tx = rr(tx, L, R); ty = rr(ty, MID + 36, POOL.y + POOL.h - 34); const dx = tx - me.x, dy = ty - me.y, d = Math.hypot(dx, dy) || 1, sp = Math.min(d, 430 * dt); me.x += dx / d * sp; me.y += dy / d * sp; if (m) me.face = Math.atan2(m.y - me.y, m.x - me.x);
      // the other team drifts side to side and throws
      S.foes.forEach((f, i) => {
        f.wob += dt; if (f.out > 0) { f.out -= dt; if (f.out <= 0) { f.hold = 1; f.x = rr(f.x, L, R); } return; }
        f.x += f.dir * f.sp * dt * (1 + S.level * 0.08); if (f.x < L + 20) { f.x = L + 20; f.dir = 1; } if (f.x > R - 20) { f.x = R - 20; f.dir = -1; } f.y = POOL.y + 80 + Math.sin(f.wob * 1.3) * 34;
        f.throwT -= dt; if (f.throwT <= 0 && f.hold) { const lead = 0.25 + Math.random() * 0.2, ax = me.x + (me.x - (S.px || me.x)) * lead * 8, ay = me.y, ddx = ax - f.x, ddy = ay - f.y, dd = Math.hypot(ddx, ddy) || 1, spd = 330 + S.level * 24 + Math.random() * 40; ballAt(S, f.x, f.y + 20, ddx / dd * spd, ddy / dd * spd, true); f.hold = 0; f.throwT = rr(2.1 - S.level * 0.12, 0.8, 3) + Math.random() * 0.8; g.tone(300, 0.12, 'triangle', 0.04); setTimeout(() => { f.hold = 1; }, 450); }
      });
      S.px = me.x;
      // throwing
      if (g.throwNow) { g.throwNow = false; if (me.hold > 0 && m) { const ddx = m.x - me.x, ddy = m.y - me.y, dd = Math.hypot(ddx, ddy) || 1; ballAt(S, me.x + ddx / dd * 30, me.y + ddy / dd * 30, ddx / dd * 700, ddy / dd * 700, false); S.balls[S.balls.length - 1].mine = true; me.hold = 0; g.tone(520, 0.1, 'triangle', 0.06); } else g.tone(160, 0.08, 'square', 0.03); }
      // balls
      for (let i = S.balls.length - 1; i >= 0; i--) {
        const b = S.balls[i]; b.x += b.vx * dt; b.y += b.vy * dt; b.a += (b.vx + b.vy) * dt * 0.01; b.h += dt;
        if (b.x < POOL.x + BR) { b.x = POOL.x + BR; b.vx = Math.abs(b.vx) * 0.8; b.bounce++; } if (b.x > POOL.x + POOL.w - BR) { b.x = POOL.x + POOL.w - BR; b.vx = -Math.abs(b.vx) * 0.8; b.bounce++; }
        if (b.y < POOL.y + BR) { b.y = POOL.y + BR; b.vy = Math.abs(b.vy) * 0.8; b.bounce++; } if (b.y > POOL.y + POOL.h - BR) { b.y = POOL.y + POOL.h - BR; b.vy = -Math.abs(b.vy) * 0.8; b.bounce++; }
        const sp = Math.hypot(b.vx, b.vy); if (b.bounce >= 2 || sp < 90) { const f = Math.pow(0.35, dt); b.vx *= f; b.vy *= f; if (sp < 60) { b.hostile = false; b.mine = false; } }
        if (b.hostile && me.inv <= 0 && Math.hypot(b.x - me.x, b.y - me.y) < BR + PR - 4) { me.lives--; me.inv = 1.4; g.shake = 0.22; g.tone(170, 0.35, 'sawtooth', 0.06); g.burst(me.x, me.y, 18, ['#fff', '#22d3ee', '#f97316'], 300); b.hostile = false; b.vx *= 0.3; b.vy *= 0.3; g.say(me.lives > 0 ? 'Ouch!' : 'Out!', 1); if (me.lives <= 0) { g.over('You are out! Knockouts: ' + g.score); return; } }
        if (b.mine) S.foes.forEach((f) => { if (f.out <= 0 && Math.hypot(b.x - f.x, b.y - f.y) < BR + PR) { f.out = 2.6; f.hold = 0; g.score++; S.hits++; b.mine = false; b.vx *= 0.3; b.vy *= 0.3; g.burst(f.x, f.y, 22, ['#f97316', '#fff', '#22d3ee'], 340); g.tone(740, 0.2, 'sine', 0.07); g.say('Knocked out! +1', 0.9); } });
        if (!b.hostile && !b.mine && me.hold <= 0 && sp < 140 && Math.hypot(b.x - me.x, b.y - me.y) < BR + PR + 6 && b.y > MID - 10) { me.hold = 1; S.balls.splice(i, 1); g.tone(600, 0.08, 'triangle', 0.05); }
      }
      // keep some loose balls floating on your side
      const loose = S.balls.filter((b) => !b.hostile && !b.mine && b.y > MID).length + (me.hold > 0 ? 1 : 0);
      S.refill = (S.refill || 0) + dt; if (loose < 2 && S.refill > 3.5) { S.refill = 0; ballAt(S, rr(me.x + (Math.random() < 0.5 ? -1 : 1) * 160, L, R), POOL.y + POOL.h - 30, 0, -110, false); }
    },
    draw(g) {
      const c = g.c, S = g.S, W = g.W, H = g.H, t = g.t; if (!S.balls) { S.balls = []; S.foes = []; S.me = { x: 480, y: 440, hold: 1, inv: 0, lives: 3, face: -1 }; }
      c.fillStyle = '#ffffff'; c.fillRect(0, 0, W, H); c.strokeStyle = 'rgba(6,182,212,.1)'; c.lineWidth = 1; for (let x = 0; x < W; x += 40) { c.beginPath(); c.moveTo(x + .5, 0); c.lineTo(x + .5, H); c.stroke(); } for (let y = 0; y < H; y += 40) { c.beginPath(); c.moveTo(0, y + .5); c.lineTo(W, y + .5); c.stroke(); }
      const { x, y, w, h } = POOL; c.fillStyle = 'rgba(15,23,42,.12)'; g.rr(x - 4, y + 8, w + 8, h + 6, 26); c.fill(); c.fillStyle = '#fff'; g.rr(x - 16, y - 16, w + 32, h + 32, 30); c.fill(); c.strokeStyle = '#cdeef5'; c.lineWidth = 2; g.rr(x - 16, y - 16, w + 32, h + 32, 30); c.stroke();
      const wg = c.createRadialGradient(x + w / 2, y + h / 2, 40, x + w / 2, y + h / 2, h * 0.8); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; g.rr(x, y, w, h, 18); c.fill();
      c.save(); g.rr(x, y, w, h, 18); c.clip(); c.strokeStyle = 'rgba(255,255,255,.2)'; c.lineWidth = 2; for (let k = 0; k < 9; k++) { c.beginPath(); for (let i = 0; i <= w; i += 14) { const yy = y + 30 + k * 56 + Math.sin(t * 1.3 + i * 0.03 + k * 1.7) * 7; i ? c.lineTo(x + i, yy) : c.moveTo(x + i, yy); } c.stroke(); }
      for (let xx = x + 6; xx < x + w - 4; xx += 14) { c.fillStyle = (Math.floor(xx / 14) % 3 === 0) ? '#f97316' : '#fff'; c.beginPath(); c.arc(xx, MID, 5, 0, 7); c.fill(); } c.restore();
      // the other team, then the balls, then you
      S.foes.forEach((f) => { c.save(); c.translate(f.x, f.y); if (f.out > 0) c.rotate(t * 8); c.globalAlpha = f.out > 0 ? 0.55 : 1; c.fillStyle = 'rgba(8,80,110,.28)'; c.beginPath(); c.ellipse(4, 8, 40, 38, 0, 0, 7); c.fill(); for (let i = 0; i < 8; i++) { c.fillStyle = i % 2 ? '#fff' : '#0891b2'; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, 36, i * Math.PI / 4, (i + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#12c4e3'; c.beginPath(); c.arc(0, 0, 21, 0, 7); c.fill(); c.fillStyle = '#fb923c'; c.beginPath(); c.arc(0, 0, 16, 0, 7); c.fill(); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-6, 6, 2.6, 0, 7); c.arc(6, 6, 2.6, 0, 7); c.fill(); c.restore(); });
      S.balls.forEach((b) => { c.fillStyle = 'rgba(6,80,110,.25)'; c.beginPath(); c.ellipse(b.x + 3, b.y + 5, BR * 0.95, BR * 0.7, 0, 0, 7); c.fill(); c.save(); c.translate(b.x, b.y + Math.sin(b.h * 3) * (b.hostile ? 0 : 2)); c.rotate(b.a); c.fillStyle = b.hostile ? '#f97316' : '#22d3ee'; c.beginPath(); c.arc(0, 0, BR, 0, 7); c.fill(); c.strokeStyle = '#fff'; c.lineWidth = 3.5; c.beginPath(); c.arc(0, 0, BR - 5, 0.2, 2.6); c.stroke(); c.beginPath(); c.moveTo(-BR + 2, 0); c.lineTo(BR - 2, 0); c.stroke(); c.restore(); if (b.hostile) { c.strokeStyle = 'rgba(249,115,22,.5)'; c.lineWidth = 2; c.beginPath(); c.arc(b.x, b.y, BR + 6 + Math.sin(t * 14) * 2, 0, 7); c.stroke(); } });
      const me = S.me; c.save(); c.translate(me.x, me.y); c.globalAlpha = me.inv > 0 && Math.floor(t * 12) % 2 ? 0.45 : 1; c.fillStyle = 'rgba(8,80,110,.28)'; c.beginPath(); c.ellipse(4, 8, 44, 40, 0, 0, 7); c.fill(); for (let i = 0; i < 10; i++) { c.fillStyle = i % 2 ? '#fff' : '#f97316'; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, 40, i * Math.PI / 5, (i + 1) * Math.PI / 5); c.closePath(); c.fill(); } c.fillStyle = '#12c4e3'; c.beginPath(); c.arc(0, 0, 23, 0, 7); c.fill(); c.fillStyle = '#22d3ee'; c.beginPath(); c.arc(0, 0, 18, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-6, -7, 7, 4.5, -0.5, 0, 7); c.fill();
      const fx = Math.cos(me.face || -1.5), fy = Math.sin(me.face || -1.5); c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(fx * 8 - fy * 7, fy * 8 + fx * 7, 2.6, 0, 7); c.arc(fx * 8 + fy * 7, fy * 8 - fx * 7, 2.6, 0, 7); c.fill();
      if (me.hold > 0) { c.fillStyle = '#22d3ee'; c.beginPath(); c.arc(fx * 40, fy * 40, 14, 0, 7); c.fill(); c.strokeStyle = '#fff'; c.lineWidth = 3; c.beginPath(); c.arc(fx * 40, fy * 40, 9, 0.2, 2.6); c.stroke(); } c.restore();
      if (g.mouse && me.hold > 0) { c.strokeStyle = 'rgba(249,115,22,.5)'; c.lineWidth = 2; c.setLineDash([6, 8]); c.beginPath(); c.moveTo(me.x, me.y); c.lineTo(g.mouse.x, g.mouse.y); c.stroke(); c.setLineDash([]); c.beginPath(); c.arc(g.mouse.x, g.mouse.y, 10, 0, 7); c.stroke(); }
      c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = g.font(700, 14); c.fillText('KNOCKOUTS', 28, 52); c.font = g.font(700, 36); c.fillText(String(g.score || 0), 28, 90);
      c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('LEVEL ' + (S.level || 1), W - 28, 52); for (let i = 0; i < 3; i++) { const lx = W - 40 - i * 30, on = i < (me.lives == null ? 3 : me.lives); c.fillStyle = on ? '#f97316' : 'rgba(148,163,184,.4)'; c.beginPath(); c.arc(lx, 78, 10, 0, 7); c.fill(); c.fillStyle = on ? '#fff' : 'rgba(255,255,255,.6)'; c.beginPath(); c.arc(lx, 78, 4, 0, 7); c.fill(); }
    }
  });
})();
