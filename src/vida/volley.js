/* Pool Volleyball: a top-down rally game for when you need a break. You swim around the bottom half of a pool seen from above, bump the ball over the net,
   and your pool buddy on the other side bumps it back. The ball has a height (it grows as it rises and its shadow stays on the water), every bump adds to the rally.
   Move with the mouse or the arrow keys (or WASD), bump with a click, Space or E. Let the ball splash on your side and you lose a float. */
(function () {
  'use strict';
  const W = 960, H = 540, POOL = { x: 160, y: 26, w: 640, h: 488 }, NETY = POOL.y + POOL.h / 2, BR = 21, GZ = 1250, NET_H = 62, LIVES = 3, REACH = 74;
  let root, cv, c, raf = 0, last = 0, openFlag = false, audio = null, muted = false, K = 1, ro = null;
  const keys = {}; let mouse = null;
  const S = { mode: 'title', lives: LIVES, points: 0, rally: 0, best: 0, ball: null, me: null, ai: null, parts: [], msg: '', msgT: 0, wait: 0, t: 0, shake: 0 };
  try { S.best = +localStorage.getItem('vida_volley_best') || 0; } catch (e) { }
  const rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const L = POOL.x + 44, R = POOL.x + POOL.w - 44, TOP = POOL.y + 40, BOT = POOL.y + POOL.h - 40;
  function tone(f, d, type, v) { if (muted) return; try { const A = window.AudioContext || window.webkitAudioContext; audio = audio || new A(); const o = audio.createOscillator(), g = audio.createGain(); o.type = type || 'sine'; o.frequency.value = f; g.gain.value = v || 0.07; o.connect(g); g.connect(audio.destination); o.start(); g.gain.exponentialRampToValueAtTime(0.0001, audio.currentTime + d); o.stop(audio.currentTime + d); } catch (e) { } }

  function reset() { S.lives = LIVES; S.points = 0; S.rally = 0; S.parts = []; S.me = { x: (L + R) / 2, y: BOT - 60, swing: 0, cool: 0 }; S.ai = { x: (L + R) / 2, y: TOP + 70, swing: 0, cool: 0 }; serve(); }
  function serve() { S.ball = { x: S.me.x, y: S.me.y - 70, z: 150, vx: 0, vy: 0, vz: 0, a: 0, spin: 0 }; S.mode = 'serve'; S.rally = 0; say('Ready? Press Space or click to serve', 600); }
  function burst(x, y, n, cols, sp) { for (let i = 0; i < n; i++) { const a = rnd(0, Math.PI * 2), v = rnd(40, sp || 280); S.parts.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v * 0.7 - rnd(40, 160), life: rnd(0.5, 1), c: cols[i % cols.length], r: rnd(2.2, 5.5) }); } }
  function say(t, s) { S.msg = t; S.msgT = s || 1.1; }

  // a bump sends the ball up and toward the other half of the pool
  function bumpBall(who) {
    const b = S.ball, p = who === 'me' ? S.me : S.ai, serving = S.mode === 'serve', vz = serving ? rnd(720, 780) : rnd(560, 640), t = 2 * vz / GZ; let tx, ty;
    if (who === 'me') { tx = clamp(S.ai.x + rnd(-90, 90) + (b.x - p.x) * 1.6, L, R); ty = clamp(S.ai.y + rnd(-70, 60), TOP, NETY - 60); }
    else { tx = clamp(S.me.x + rnd(-110, 110), L, R); ty = clamp(S.me.y + rnd(-90, 70), NETY + 60, BOT); const miss = Math.min(0.34, 0.03 + S.rally * 0.012); if (Math.random() < miss) { tx = clamp(S.me.x + (Math.random() < 0.5 ? -1 : 1) * rnd(190, 280), L, R); } }
    b.vz = vz; b.vx = (tx - b.x) / t; b.vy = (ty - b.y) / t; b.spin = b.vx / 50; p.swing = 0.3; p.cool = 0.25; S.rally++; S.shake = 0.05;
    tone(who === 'me' ? 520 + Math.min(S.rally, 20) * 18 : 400, 0.14, 'triangle'); burst(b.x, b.y - b.z * 0.7, 6, ['#ffffff', '#22d3ee', '#f97316'], 160);
    if (S.rally && S.rally % 10 === 0) { say(['Nice rally!', 'Splashtastic!', 'On fire!', 'Poolside legend!'][Math.min(3, S.rally / 10 - 1)], 1.6); tone(880, 0.3, 'sine', 0.08); burst(W / 2, H / 2, 34, ['#22d3ee', '#f97316', '#ffffff'], 380); }
    if (S.mode === 'serve') { S.mode = 'play'; S.msgT = 0; }
  }
  function point(mineSide) {
    const b = S.ball; burst(b.x, b.y, 26, ['#a5f3fc', '#ffffff', '#22d3ee'], 360); tone(180, 0.35, 'sawtooth', 0.05); S.shake = 0.16;
    if (mineSide) { S.lives--; say(S.lives > 0 ? 'Splash! One float less' : 'All floats popped', 1.4); } else { S.points++; say('Point for you! +1', 1.3); tone(760, 0.2, 'sine', 0.08); burst(S.ai.x, S.ai.y, 20, ['#f97316', '#ffffff', '#22d3ee'], 340); }
    b.vx = b.vy = b.vz = 0; b.z = 0; S.wait = 1.2; S.mode = 'down';
  }

  function step(dt) {
    S.t += dt; S.msgT = Math.max(0, S.msgT - dt); S.shake = Math.max(0, S.shake - dt);
    const me = S.me, ai = S.ai, b = S.ball;
    let tx = me.x, ty = me.y; if (mouse) { tx = mouse.x; ty = mouse.y; }
    if (keys.ArrowLeft || keys.a) { tx = me.x - 500 * dt * 4; mouse = null; } if (keys.ArrowRight || keys.d) { tx = me.x + 500 * dt * 4; mouse = null; } if (keys.ArrowUp || keys.w) { ty = me.y - 500 * dt * 4; mouse = null; } if (keys.ArrowDown || keys.s) { ty = me.y + 500 * dt * 4; mouse = null; }
    tx = clamp(tx, L, R); ty = clamp(ty, NETY + 46, BOT); const dx = tx - me.x, dy = ty - me.y, d = Math.hypot(dx, dy) || 1, sp = Math.min(d, 640 * dt); me.x += dx / d * sp; me.y += dy / d * sp;
    [me, ai].forEach((p) => { p.swing = Math.max(0, p.swing - dt); p.cool = Math.max(0, p.cool - dt); });
    if (S.mode === 'down') { S.wait -= dt; if (S.wait <= 0) { if (S.lives <= 0) { S.mode = 'over'; if (S.points > S.best) { S.best = S.points; try { localStorage.setItem('vida_volley_best', S.best); } catch (e) { } } } else serve(); } }
    if (S.mode === 'play' || S.mode === 'serve') {
      if (S.mode === 'serve') { b.x = me.x; b.y = me.y - 34; b.z = 105 + Math.sin(S.t * 4) * 5; b.vx = b.vy = b.vz = 0; b.a += dt; }
      else { b.vz -= GZ * dt; b.x += b.vx * dt; b.y += b.vy * dt; b.z += b.vz * dt; b.a += b.spin * dt; }
      if (b.x < POOL.x + BR) { b.x = POOL.x + BR; b.vx = Math.abs(b.vx) * 0.7; } if (b.x > POOL.x + POOL.w - BR) { b.x = POOL.x + POOL.w - BR; b.vx = -Math.abs(b.vx) * 0.7; }
      if (b.y < POOL.y + BR) { b.y = POOL.y + BR; b.vy = Math.abs(b.vy) * 0.7; } if (b.y > POOL.y + POOL.h - BR) { b.y = POOL.y + POOL.h - BR; b.vy = -Math.abs(b.vy) * 0.7; }
      // the net is a rope across the middle: low balls hit it and fall back
      if (b.z < NET_H && Math.abs(b.y - NETY) < 14 && b.vy !== 0) { const side = Math.sign(b.vy); b.y = NETY - side * 15; b.vy = -b.vy * 0.35; b.vx *= 0.5; tone(300, 0.08, 'square', 0.04); }
      // your bump: close enough in the pool and the ball not too high
      if (S.mode !== 'down' && keys.bump && me.cool <= 0) { keys.bump = false; me.swing = 0.3; me.cool = 0.22; if (Math.hypot(b.x - me.x, b.y - me.y) < REACH && b.z < 150 && b.y > NETY - 10) bumpBall('me'); }
      if (S.mode === 'play') {
        // the buddy runs to where the ball will come down and bumps it back
        let lx = b.x, ly = b.y; if (b.y < NETY + 30) { const a = -0.5 * GZ, bb = b.vz, cc = b.z - 18, disc = bb * bb - 4 * a * cc; if (disc >= 0) { const tt = (-bb - Math.sqrt(disc)) / (2 * a); if (tt > 0) { lx = b.x + b.vx * tt; ly = b.y + b.vy * tt; } } }
        const gx = b.y < NETY + 40 ? clamp(lx, L, R) : (L + R) / 2, gy = b.y < NETY + 40 ? clamp(ly, TOP, NETY - 50) : TOP + 80, sp2 = Math.min(500, 300 + S.rally * 9), ex = gx - ai.x, ey = gy - ai.y, ed = Math.hypot(ex, ey) || 1, es = Math.min(ed, sp2 * dt);
        ai.x += ex / ed * es; ai.y += ey / ed * es;
        if (b.vz < 60 && ai.cool <= 0 && b.y < NETY - 6 && Math.hypot(b.x - ai.x, b.y - ai.y) < 64 && b.z < 140) bumpBall('ai');
      }
      if (b.z <= 0 && S.mode !== 'down') { b.z = 0; if (S.mode === 'serve' && b.vz === 0) { } point(b.y > NETY); }
    }
    for (let i = S.parts.length - 1; i >= 0; i--) { const p = S.parts[i]; p.life -= dt; p.vy += 500 * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.life <= 0) S.parts.splice(i, 1); }
  }

  // ---------- drawing (everything is drawn in a 960 x 540 space that is scaled up to the real pixels, so it stays sharp) ----------
  const font = (w, s) => w + ' ' + s + 'px "Space Grotesk", Inter, system-ui, sans-serif';
  function deck() {
    c.fillStyle = '#ffffff'; c.fillRect(0, 0, W, H); c.strokeStyle = 'rgba(6,182,212,.1)'; c.lineWidth = 1; for (let x = 0; x < W; x += 40) { c.beginPath(); c.moveTo(x + .5, 0); c.lineTo(x + .5, H); c.stroke(); } for (let y = 0; y < H; y += 40) { c.beginPath(); c.moveTo(0, y + .5); c.lineTo(W, y + .5); c.stroke(); }
    [[76, 238, 48], [884, 446, 56]].forEach(([x, y, r]) => { c.fillStyle = 'rgba(15,23,42,.1)'; c.beginPath(); c.ellipse(x + 10, y + 12, r, r * 0.92, 0, 0, 7); c.fill(); for (let i = 0; i < 8; i++) { c.fillStyle = i % 2 ? '#ffffff' : '#f97316'; c.beginPath(); c.moveTo(x, y); c.arc(x, y, r, i * Math.PI / 4, (i + 1) * Math.PI / 4); c.closePath(); c.fill(); } c.fillStyle = '#0891b2'; c.beginPath(); c.arc(x, y, 6, 0, 7); c.fill(); });
    c.fillStyle = '#22d3ee'; c.fillRect(48, 352, 76, 120); c.fillStyle = '#ffffff'; for (let i = 0; i < 6; i++) c.fillRect(48, 362 + i * 20, 76, 7); c.fillStyle = 'rgba(15,23,42,.08)'; c.fillRect(124, 356, 6, 120);
  }
  function pool() {
    const { x, y, w, h } = POOL; c.fillStyle = 'rgba(15,23,42,.12)'; rr(x - 4, y + 8, w + 8, h + 6, 26); c.fill();
    c.fillStyle = '#ffffff'; rr(x - 16, y - 16, w + 32, h + 32, 30); c.fill(); c.strokeStyle = '#cdeef5'; c.lineWidth = 2; rr(x - 16, y - 16, w + 32, h + 32, 30); c.stroke();
    const wg = c.createRadialGradient(x + w / 2, y + h / 2, 40, x + w / 2, y + h / 2, h * 0.8); wg.addColorStop(0, '#4be0f4'); wg.addColorStop(1, '#0fb4d4'); c.fillStyle = wg; rr(x, y, w, h, 18); c.fill();
    c.save(); rr(x, y, w, h, 18); c.clip(); c.strokeStyle = 'rgba(255,255,255,.2)'; c.lineWidth = 2; for (let k = 0; k < 9; k++) { c.beginPath(); for (let i = 0; i <= w; i += 14) { const yy = y + 30 + k * 56 + Math.sin(S.t * 1.3 + i * 0.03 + k * 1.7) * 7; i ? c.lineTo(x + i, yy) : c.moveTo(x + i, yy); } c.stroke(); }
    c.fillStyle = 'rgba(255,255,255,.1)'; for (let k = 0; k < 26; k++) { const px = x + (k * 97 % w), py = y + (k * 61 % h); c.beginPath(); c.arc(px + Math.sin(S.t + k) * 8, py + Math.cos(S.t * 0.8 + k) * 8, 14 + (k % 4) * 6, 0, 7); c.fill(); }
    // lane ropes down both sides
    [x + 26, x + w - 26].forEach((lx) => { for (let yy = y + 6; yy < y + h - 6; yy += 14) { c.fillStyle = (Math.floor(yy / 14) % 3 === 0) ? '#f97316' : '#ffffff'; c.beginPath(); c.arc(lx, yy, 5, 0, 7); c.fill(); } });
    // the court's middle line and the net
    c.restore();
  }
  function rr(x, y, w, h, r) { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); }
  function net() {
    const x0 = POOL.x + 6, x1 = POOL.x + POOL.w - 6; c.fillStyle = 'rgba(8,80,110,.25)'; c.fillRect(x0, NETY + 3, x1 - x0, 9);
    c.strokeStyle = 'rgba(255,255,255,.95)'; c.lineWidth = 1.2; for (let x = x0; x <= x1; x += 10) { c.beginPath(); c.moveTo(x, NETY - 6); c.lineTo(x, NETY + 6); c.stroke(); } c.beginPath(); c.moveTo(x0, NETY - 6); c.lineTo(x1, NETY - 6); c.moveTo(x0, NETY + 6); c.lineTo(x1, NETY + 6); c.moveTo(x0, NETY); c.lineTo(x1, NETY); c.stroke();
    c.fillStyle = '#f97316'; c.lineWidth = 3; c.strokeStyle = '#fff'; [x0, x1].forEach((px) => { c.beginPath(); c.arc(px, NETY, 11, 0, 7); c.fill(); c.stroke(); c.fillStyle = '#fff'; c.beginPath(); c.arc(px, NETY, 4, 0, 7); c.fill(); c.fillStyle = '#f97316'; });
  }
  // a swimmer seen from above: a float ring, a head in the middle and two hands that reach toward the net
  function swimmer(p, mine) {
    const bob = Math.sin(S.t * 2.4 + p.x * 0.02) * 1.5, dirY = mine ? -1 : 1; c.save(); c.translate(p.x, p.y + bob);
    c.fillStyle = 'rgba(8,80,110,.28)'; c.beginPath(); c.ellipse(5, 8, 50, 44, 0, 0, 7); c.fill();
    for (let i = 0; i < 10; i++) { c.fillStyle = i % 2 ? '#ffffff' : '#f97316'; c.beginPath(); c.moveTo(0, 0); c.arc(0, 0, 44, i * Math.PI / 5 - Math.PI / 2, (i + 1) * Math.PI / 5 - Math.PI / 2); c.closePath(); c.fill(); }
    c.fillStyle = '#12c4e3'; c.beginPath(); c.arc(0, 0, 25, 0, 7); c.fill(); c.strokeStyle = 'rgba(255,255,255,.6)'; c.lineWidth = 2; c.beginPath(); c.arc(0, 0, 44, 0, 7); c.stroke();
    const reach = p.swing > 0 ? 58 : 34; c.fillStyle = mine ? '#0891b2' : '#ea580c'; [-1, 1].forEach((s) => { c.beginPath(); c.arc(s * 17, dirY * reach, p.swing > 0 ? 9 : 7.5, 0, 7); c.fill(); c.strokeStyle = mine ? '#0891b2' : '#ea580c'; c.lineWidth = 6; c.lineCap = 'round'; c.beginPath(); c.moveTo(s * 11, dirY * 8); c.lineTo(s * 17, dirY * reach); c.stroke(); });
    c.fillStyle = mine ? '#22d3ee' : '#fb923c'; c.beginPath(); c.arc(0, 0, 19, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-6, -7, 8, 5, -0.5, 0, 7); c.fill();
    c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-7, dirY * -9, 2.8, 0, 7); c.arc(7, dirY * -9, 2.8, 0, 7); c.fill(); c.strokeStyle = '#0c2f3f'; c.lineWidth = 2.4; c.beginPath(); c.arc(0, dirY * -3, 6, dirY < 0 ? 0.2 * Math.PI : -0.8 * Math.PI, dirY < 0 ? 0.8 * Math.PI : -0.2 * Math.PI); c.stroke();
    c.restore();
  }
  function ball(b) {
    const sx = b.x, sy = b.y - b.z * 0.62, sc = 1 + b.z / 520, sh = clamp(1 - b.z / 360, 0.35, 1);
    c.fillStyle = 'rgba(6,80,110,' + (0.34 * sh) + ')'; c.beginPath(); c.ellipse(b.x + b.z * 0.08, b.y + 4, BR * 1.05 * sh, BR * 0.8 * sh, 0, 0, 7); c.fill();
    c.save(); c.translate(sx, sy); c.scale(sc, sc); c.rotate(b.a); c.beginPath(); c.arc(0, 0, BR, 0, 7); c.clip(); c.fillStyle = '#fff'; c.fillRect(-BR, -BR, 2 * BR, 2 * BR);
    c.lineWidth = 7; c.strokeStyle = '#22d3ee'; c.beginPath(); c.arc(-BR * 1.2, 0, BR * 1.3, -1.1, 1.1); c.stroke(); c.strokeStyle = '#f97316'; c.beginPath(); c.arc(BR * 1.2, 0, BR * 1.3, Math.PI - 1.1, Math.PI + 1.1); c.stroke();
    c.strokeStyle = '#06b6d4'; c.lineWidth = 6; c.beginPath(); c.moveTo(-BR, -BR * 0.9); c.quadraticCurveTo(0, -BR * 0.2, BR, -BR * 0.9); c.stroke(); c.strokeStyle = '#fb923c'; c.beginPath(); c.moveTo(-BR, BR * 0.9); c.quadraticCurveTo(0, BR * 0.2, BR, BR * 0.9); c.stroke(); c.restore();
    c.save(); c.translate(sx, sy); c.scale(sc, sc); c.strokeStyle = 'rgba(15,23,42,.35)'; c.lineWidth = 1.4; c.beginPath(); c.arc(0, 0, BR, 0, 7); c.stroke(); c.fillStyle = 'rgba(255,255,255,.75)'; c.beginPath(); c.ellipse(-7, -9, 6, 3.5, -0.6, 0, 7); c.fill(); c.restore();
  }
  function draw() {
    c.setTransform(K, 0, 0, K, 0, 0); c.clearRect(0, 0, W, H); c.save(); if (S.shake > 0) c.translate(rnd(-2.5, 2.5), rnd(-2.5, 2.5));
    deck(); pool(); net();
    swimmer(S.ai, false); swimmer(S.me, true); if (S.ball && S.mode !== 'title') ball(S.ball);
    S.parts.forEach((p) => { c.globalAlpha = clamp(p.life * 2, 0, 1); c.fillStyle = p.c; c.beginPath(); c.arc(p.x, p.y, p.r, 0, 7); c.fill(); }); c.globalAlpha = 1; c.restore();
    // HUD
    c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = font(700, 14); c.fillText('POINTS', 78, 52); c.font = font(700, 34); c.fillText(String(S.points), 78, 86);
    c.textAlign = 'center'; c.fillStyle = '#0891b2'; c.font = font(700, 14); c.fillText('RALLY', W - 80, 52); c.fillStyle = '#f97316'; c.font = font(700, 40); c.fillText(String(S.rally), W - 80, 90);
    c.textAlign = 'center'; c.fillStyle = '#334155'; c.font = font(700, 14); c.fillText('BEST ' + S.best, W - 80, 118);
    for (let i = 0; i < LIVES; i++) { const x = 90 + i * 30, on = i < S.lives; c.fillStyle = on ? '#f97316' : 'rgba(148,163,184,.4)'; c.beginPath(); c.arc(x, 112, 10, 0, 7); c.fill(); c.fillStyle = on ? '#fff' : 'rgba(255,255,255,.6)'; c.beginPath(); c.arc(x, 112, 4, 0, 7); c.fill(); }
    if (S.msgT > 0 && S.mode !== 'title' && S.mode !== 'over') { c.globalAlpha = clamp(S.msgT * 2, 0, 1); c.textAlign = 'center'; c.font = font(700, 30); c.fillStyle = '#ffffff'; c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineJoin = 'round'; c.strokeText(S.msg, W / 2, NETY - 40); c.fillText(S.msg, W / 2, NETY - 40); c.globalAlpha = 1; }
    if (S.mode === 'title' || S.mode === 'over') {
      c.fillStyle = 'rgba(255,255,255,.8)'; c.fillRect(0, 0, W, H); c.textAlign = 'left'; c.font = font(700, 62);
      const a = 'Pool ', b2 = 'Volleyball', wa = c.measureText(a).width, wb = c.measureText(b2).width, x0 = W / 2 - (wa + wb) / 2;      // measured, so the two words never overlap
      c.fillStyle = '#06b6d4'; c.fillText(a, x0, 190); c.fillStyle = '#f97316'; c.fillText(b2, x0 + wa, 190);
      c.textAlign = 'center'; c.fillStyle = '#334155'; c.font = '500 18px Inter, system-ui, sans-serif';
      if (S.mode === 'over') { c.font = font(700, 27); c.fillStyle = '#0c2f3f'; c.fillText('Your floats popped! Points: ' + S.points + (S.points && S.points >= S.best ? '  (a new best!)' : ''), W / 2, 244); c.font = '500 18px Inter, system-ui, sans-serif'; c.fillStyle = '#334155'; }
      else c.fillText('Keep the volleyball up with your pool buddy. Every bump adds to the rally!', W / 2, 244);
      c.fillText('Swim with the mouse or the arrow keys  ·  Bump with a click, Space or E  ·  Esc closes', W / 2, 278);
      const bx = W / 2 - 120, by = 318, g = c.createLinearGradient(bx, by, bx + 240, by); g.addColorStop(0, '#f97316'); g.addColorStop(1, '#ea580c'); c.fillStyle = g; rr(bx, by, 240, 58, 18); c.fill(); c.fillStyle = '#fff'; c.font = font(700, 22); c.fillText(S.mode === 'over' ? 'Play again' : 'Play', W / 2, by + 37);
      c.fillStyle = '#64748b'; c.font = '600 15px Inter, system-ui, sans-serif'; c.fillText('Best: ' + S.best, W / 2, 410);
    }
  }
  function loop(now) { raf = requestAnimationFrame(loop); const dt = Math.min(0.033, (now - last) / 1000 || 0.016); last = now; if (S.mode !== 'title' && S.mode !== 'over') step(dt); else { S.t += dt; for (let i = S.parts.length - 1; i >= 0; i--) { const p = S.parts[i]; p.life -= dt; p.vy += 500 * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.life <= 0) S.parts.splice(i, 1); } } draw(); }

  // ---------- sharp on any screen: the canvas has as many pixels as the screen shows ----------
  function resize() { if (!cv) return; const r = cv.getBoundingClientRect(), dpr = Math.min(3, window.devicePixelRatio || 1), w = Math.max(320, Math.round(r.width * dpr)); if (cv.width !== w) { cv.width = w; cv.height = Math.round(w * 9 / 16); } K = cv.width / W; }
  function start() { reset(); }
  function onKey(e) {
    if (!openFlag) return; e.stopImmediatePropagation(); const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
    if (e.type === 'keydown') { if (k === 'Escape') { close(); return; } if (S.mode === 'title' || S.mode === 'over') { if (k === ' ' || k === 'Enter') { start(); e.preventDefault(); } return; } if (k === ' ' || k === 'e') { keys.bump = true; e.preventDefault(); } if (/^(ArrowLeft|ArrowRight|ArrowUp|ArrowDown|a|d|w|s)$/.test(k)) { keys[k] = true; e.preventDefault(); } if (k === 'm') muted = !muted; } else { keys[k] = false; }
  }
  function pos(e) { const r = cv.getBoundingClientRect(), p = e.touches ? e.touches[0] : e; return { x: (p.clientX - r.left) / r.width * W, y: (p.clientY - r.top) / r.height * H }; }
  function open() {
    if (openFlag) return; openFlag = true;
    root = document.createElement('div'); root.id = 'volley'; root.innerHTML = '<div class="vwrap"><canvas id="vcv"></canvas><button class="ib vclose" title="Close (Esc)" aria-label="Close">' + window.Vida.icon('x') + '</button><button class="ib vmute" title="Sound on or off (M)" aria-label="Sound">' + window.Vida.icon('vol') + '</button></div>'; document.body.appendChild(root); cv = root.querySelector('#vcv'); c = cv.getContext('2d');
    root.querySelector('.vclose').onclick = close; root.querySelector('.vmute').onclick = () => { muted = !muted; root.querySelector('.vmute').innerHTML = window.Vida.icon(muted ? 'mute' : 'vol'); }; root.addEventListener('pointerdown', (e) => { if (e.target === root) close(); });
    cv.addEventListener('pointermove', (e) => { mouse = pos(e); });
    cv.addEventListener('pointerdown', (e) => { const p = pos(e); if (S.mode === 'title' || S.mode === 'over') { if (p.x > W / 2 - 130 && p.x < W / 2 + 130 && p.y > 310 && p.y < 390) start(); return; } mouse = p; keys.bump = true; });
    document.addEventListener('keydown', onKey, true); document.addEventListener('keyup', onKey, true); window.addEventListener('resize', resize); if (window.ResizeObserver) { ro = new ResizeObserver(resize); ro.observe(cv); } resize();
    if (window.VidaBg) VidaBg.paused = true; reset(); S.mode = 'title'; S.msgT = 0; last = performance.now(); raf = requestAnimationFrame(loop);
  }
  function close() { if (!openFlag) return; openFlag = false; cancelAnimationFrame(raf); document.removeEventListener('keydown', onKey, true); document.removeEventListener('keyup', onKey, true); window.removeEventListener('resize', resize); if (ro) { ro.disconnect(); ro = null; } root.remove(); Object.keys(keys).forEach((k) => { keys[k] = false; }); mouse = null; if (window.VidaBg) VidaBg.paused = false; if (window.VidaGames) VidaGames.back(); }
  window.VidaVolley = { open, close, state: S, get isOpen() { return openFlag; } };
})();
