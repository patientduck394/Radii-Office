/* Pool Volleyball: a little rally game for when you need a break. Bump the ball over the net, your pool buddy bumps it back, and every bump adds to the rally.
   Move with the mouse or the arrow keys (A and D), bump with a click, Space or the Up arrow. Let the ball splash on your side and you lose a float. */
(function () {
  'use strict';
  const W = 960, H = 540, WATER = 392, NET_X = 480, NET_TOP = 286, BR = 22, G = 1150, LIVES = 3;
  let root, cv, c, raf = 0, last = 0, openFlag = false, audio = null, muted = false;
  const keys = {}; let mouseX = null;
  const S = { mode: 'title', lives: LIVES, points: 0, rally: 0, best: 0, ball: null, me: null, ai: null, parts: [], msg: '', msgT: 0, wait: 0, t: 0, shake: 0 };
  try { S.best = +localStorage.getItem('vida_volley_best') || 0; } catch (e) { }
  const rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));

  function tone(f, d, type, v) { if (muted) return; try { const A = window.AudioContext || window.webkitAudioContext; audio = audio || new A(); const o = audio.createOscillator(), g = audio.createGain(); o.type = type || 'sine'; o.frequency.value = f; g.gain.value = v || 0.07; o.connect(g); g.connect(audio.destination); o.start(); g.gain.exponentialRampToValueAtTime(0.0001, audio.currentTime + d); o.stop(audio.currentTime + d); } catch (e) { } }

  function reset() { S.lives = LIVES; S.points = 0; S.rally = 0; S.parts = []; S.me = { x: 230, y: WATER + 4, tx: 230, swing: 0, cool: 0, face: 0 }; S.ai = { x: 730, y: WATER + 4, swing: 0, cool: 0, aim: 730, face: 0 }; serve(); }
  function serve() { S.ball = { x: 250, y: 130, vx: 0, vy: 0, a: 0, spin: 0 }; S.mode = 'serve'; S.rally = 0; S.msg = 'Bump the ball to start!'; S.msgT = 2.4; }
  function burst(x, y, n, cols, sp) { for (let i = 0; i < n; i++) { const a = rnd(-Math.PI, 0), v = rnd(60, sp || 330); S.parts.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, life: rnd(0.5, 1), c: cols[i % cols.length], r: rnd(2.5, 6) }); } }
  function say(t, s) { S.msg = t; S.msgT = s || 1.1; }

  function bumpBall(who) {
    const b = S.ball, p = who === 'me' ? S.me : S.ai, dir = who === 'me' ? 1 : -1, d = Math.hypot(b.x - p.x, b.y - (p.y - 34));
    const peak = rnd(690, 790), t = 2 * peak / G; let tx = who === 'me' ? S.ai.x + rnd(-70, 70) : S.me.x + rnd(-100, 100);
    if (who === 'ai') { const miss = Math.min(0.34, 0.03 + S.rally * 0.012); if (Math.random() < miss) tx = S.me.x + (Math.random() < 0.5 ? -1 : 1) * rnd(210, 300); tx = clamp(tx, 30, NET_X - 40); }
    else tx = clamp(tx + (b.x - p.x) * 2.2 * dir, NET_X + 50, W - 40);
    b.vy = -peak; b.vx = clamp((tx - b.x) / t, -560, 560); b.spin = b.vx / 55; p.swing = 0.28; p.cool = 0.22; S.rally++; S.shake = 0.06;
    tone(who === 'me' ? 520 + Math.min(S.rally, 20) * 18 : 400, 0.14, 'triangle'); burst(b.x, b.y, 6, ['#ffffff', '#22d3ee', '#f97316'], 180);
    if (S.rally && S.rally % 10 === 0) { say(['Nice rally!', 'Splashtastic!', 'On fire!', 'Poolside legend!'][Math.min(3, S.rally / 10 - 1)], 1.6); tone(880, 0.3, 'sine', 0.08); burst(W / 2, 90, 30, ['#22d3ee', '#f97316', '#ffffff'], 420); }
    if (S.mode === 'serve') S.mode = 'play';
  }
  function point(side) {
    const b = S.ball; burst(b.x, WATER, 26, ['#a5f3fc', '#ffffff', '#22d3ee'], 420); tone(180, 0.35, 'sawtooth', 0.05); S.shake = 0.18;
    if (side === 'me') { S.lives--; say(S.lives > 0 ? 'Splash! One float less' : 'All floats popped', 1.4); } else { S.points++; say('Point for you! +1', 1.3); tone(760, 0.2, 'sine', 0.08); burst(S.ai.x, WATER - 20, 20, ['#f97316', '#ffffff', '#22d3ee'], 380); }
    S.wait = 1.2; S.mode = 'down';
  }

  function step(dt) {
    S.t += dt; S.msgT = Math.max(0, S.msgT - dt); S.shake = Math.max(0, S.shake - dt);
    const me = S.me, ai = S.ai, b = S.ball;
    // you: mouse, keys; clamp to your side of the net
    let want = me.x; if (mouseX != null) want = mouseX; me.tx = clamp(want, 50, NET_X - 60);
    if (keys.ArrowLeft || keys.a) me.tx = me.x - 460 * dt; if (keys.ArrowRight || keys.d) me.tx = me.x + 460 * dt;
    me.tx = clamp(me.tx, 50, NET_X - 60); me.x += clamp(me.tx - me.x, -620 * dt, 620 * dt); me.swing = Math.max(0, me.swing - dt); me.cool = Math.max(0, me.cool - dt); ai.swing = Math.max(0, ai.swing - dt); ai.cool = Math.max(0, ai.cool - dt);
    if (S.mode === 'down') { S.wait -= dt; if (S.wait <= 0) { if (S.lives <= 0) { S.mode = 'over'; if (S.points > S.best) { S.best = S.points; try { localStorage.setItem('vida_volley_best', S.best); } catch (e) { } } } else serve(); } }
    if (S.mode === 'play' || S.mode === 'serve') {
      b.vy += G * dt; b.x += b.vx * dt; b.y += b.vy * dt; b.a += b.spin * dt;
      if (b.x < BR) { b.x = BR; b.vx = Math.abs(b.vx) * 0.8; } if (b.x > W - BR) { b.x = W - BR; b.vx = -Math.abs(b.vx) * 0.8; }
      if (b.y > NET_TOP - BR && Math.abs(b.x - NET_X) < BR + 4 && b.y < WATER) { b.x = b.x < NET_X ? NET_X - BR - 4 : NET_X + BR + 4; b.vx = -b.vx * 0.5; tone(300, 0.08, 'square', 0.04); }
      if (b.y - BR < 0) { b.y = BR; b.vy = Math.abs(b.vy) * 0.4; }
      // your bump
      if (S.mode !== 'down' && keys.bump && me.cool <= 0) { keys.bump = false; me.swing = 0.28; me.cool = 0.2; if (Math.hypot(b.x - me.x, b.y - (me.y - 40)) < 105 && b.x < NET_X + 20) bumpBall('me'); }
      // the buddy: runs under the ball and bumps it back
      if (S.mode === 'play') {
        let lx = b.x; if (b.vx !== 0 && b.x > NET_X - 60) { let tt = 0; const y0 = b.y, v = b.vy; const a = 0.5 * G, bb = v, cc = y0 - (ai.y - 40); const disc = bb * bb - 4 * a * cc; if (disc >= 0) tt = (-bb + Math.sqrt(disc)) / (2 * a); lx = b.x + b.vx * Math.max(0, tt); }
        const goal = b.x > NET_X - 30 ? clamp(lx, NET_X + 60, W - 50) : 730; ai.aim = goal; const sp = Math.min(470, 300 + S.rally * 9);
        ai.x += clamp(goal - ai.x, -sp * dt, sp * dt);
        if (b.vy > 0 && ai.cool <= 0 && b.x > NET_X + 4 && Math.hypot(b.x - ai.x, b.y - (ai.y - 40)) < 95) bumpBall('ai');
      } else ai.x += clamp(730 - ai.x, -200 * dt, 200 * dt);
      if (b.y + BR >= WATER + 2) point(b.x < NET_X ? 'me' : 'ai');
    }
    for (let i = S.parts.length - 1; i >= 0; i--) { const p = S.parts[i]; p.life -= dt; p.vy += 800 * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.life <= 0) S.parts.splice(i, 1); }
  }

  // ---------- drawing ----------
  function ring(x, y, face, swing, mine) {
    const bob = Math.sin(S.t * 2.2 + x) * 2.5, yy = y + bob;
    c.save(); c.translate(x, yy);
    c.fillStyle = 'rgba(6,182,212,.25)'; c.beginPath(); c.ellipse(0, 18, 58, 12, 0, 0, 7); c.fill();
    // the character: a smiling blob with two arms that swing up for a bump
    const arm = swing > 0 ? -1 : 0.35, ax = 26;
    c.strokeStyle = mine ? '#0891b2' : '#ea580c'; c.lineWidth = 12; c.lineCap = 'round'; [-1, 1].forEach((s) => { c.beginPath(); c.moveTo(s * 14, -22); c.lineTo(s * ax, -22 - 38 * (arm < 0 ? 1 : 0.2)); c.stroke(); });
    c.fillStyle = mine ? '#22d3ee' : '#fb923c'; c.beginPath(); c.arc(0, -26, 30, 0, 7); c.fill(); c.fillStyle = 'rgba(255,255,255,.55)'; c.beginPath(); c.ellipse(-9, -38, 12, 7, -0.5, 0, 7); c.fill();
    c.fillStyle = '#0c2f3f'; c.beginPath(); c.arc(-10, -28, 3.6, 0, 7); c.arc(10, -28, 3.6, 0, 7); c.fill(); c.strokeStyle = '#0c2f3f'; c.lineWidth = 3; c.beginPath(); c.arc(0, -20, 9, 0.15 * Math.PI, 0.85 * Math.PI); c.stroke();
    // the float ring
    const g = c.createLinearGradient(-50, 0, 50, 0); g.addColorStop(0, '#fff'); g.addColorStop(.2, '#fb923c'); g.addColorStop(.4, '#fff'); g.addColorStop(.6, '#fb923c'); g.addColorStop(.8, '#fff'); g.addColorStop(1, '#fb923c');
    c.fillStyle = g; c.beginPath(); c.ellipse(0, 6, 52, 17, 0, 0, 7); c.fill(); c.fillStyle = mine ? '#06b6d4' : '#0891b2'; c.beginPath(); c.ellipse(0, 3, 30, 8, 0, 0, 7); c.fill();
    c.restore();
  }
  function ball(b) {
    const sh = clamp(1 - (WATER - b.y) / 420, 0.25, 1); c.fillStyle = 'rgba(8,145,178,.3)'; c.beginPath(); c.ellipse(b.x, WATER + 14, BR * 1.4 * sh, 6 * sh, 0, 0, 7); c.fill();
    c.save(); c.translate(b.x, b.y); c.rotate(b.a); c.beginPath(); c.arc(0, 0, BR, 0, 7); c.clip(); c.fillStyle = '#fff'; c.fillRect(-BR, -BR, 2 * BR, 2 * BR);
    c.lineWidth = 7; c.strokeStyle = '#22d3ee'; c.beginPath(); c.arc(-BR * 1.2, 0, BR * 1.3, -1.1, 1.1); c.stroke(); c.strokeStyle = '#f97316'; c.beginPath(); c.arc(BR * 1.2, 0, BR * 1.3, Math.PI - 1.1, Math.PI + 1.1); c.stroke();
    c.strokeStyle = '#06b6d4'; c.lineWidth = 6; c.beginPath(); c.moveTo(-BR, -BR * 0.9); c.quadraticCurveTo(0, -BR * 0.2, BR, -BR * 0.9); c.stroke(); c.strokeStyle = '#fb923c'; c.beginPath(); c.moveTo(-BR, BR * 0.9); c.quadraticCurveTo(0, BR * 0.2, BR, BR * 0.9); c.stroke(); c.restore();
    c.strokeStyle = 'rgba(15,23,42,.35)'; c.lineWidth = 1.5; c.beginPath(); c.arc(b.x, b.y, BR, 0, 7); c.stroke(); c.fillStyle = 'rgba(255,255,255,.7)'; c.beginPath(); c.ellipse(b.x - 7, b.y - 9, 6, 3.5, -0.6, 0, 7); c.fill();
  }
  function draw() {
    c.save(); if (S.shake > 0) c.translate(rnd(-3, 3), rnd(-3, 3));
    const sky = c.createLinearGradient(0, 0, 0, WATER); sky.addColorStop(0, '#ffffff'); sky.addColorStop(1, '#d9f7fb'); c.fillStyle = sky; c.fillRect(0, 0, W, H);
    // dot matrix sky and a sun
    c.fillStyle = 'rgba(6,182,212,.22)'; for (let x = 20; x < W; x += 34) for (let y = 20; y < WATER - 20; y += 34) { const r = 2 + (Math.sin(S.t * 1.4 + x * 0.02 + y * 0.03) + 1) * 0.7; c.beginPath(); c.arc(x, y + Math.sin(S.t + x * 0.05) * 3, r, 0, 7); c.fill(); }
    const sun = c.createRadialGradient(830, 90, 8, 830, 90, 120); sun.addColorStop(0, 'rgba(249,115,22,.95)'); sun.addColorStop(.35, 'rgba(251,146,60,.5)'); sun.addColorStop(1, 'rgba(249,115,22,0)'); c.fillStyle = sun; c.fillRect(680, 0, 280, 250);
    // water
    const wg = c.createLinearGradient(0, WATER, 0, H); wg.addColorStop(0, '#22d3ee'); wg.addColorStop(1, '#0e7490'); c.fillStyle = wg; c.beginPath(); c.moveTo(0, H); for (let x = 0; x <= W; x += 12) c.lineTo(x, WATER + Math.sin(S.t * 2 + x * 0.03) * 4); c.lineTo(W, H); c.closePath(); c.fill();
    c.strokeStyle = 'rgba(255,255,255,.7)'; c.lineWidth = 3; c.beginPath(); for (let x = 0; x <= W; x += 12) { const y = WATER + Math.sin(S.t * 2 + x * 0.03) * 4; x ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke();
    c.strokeStyle = 'rgba(255,255,255,.18)'; c.lineWidth = 2; for (let k = 0; k < 4; k++) { c.beginPath(); for (let x = 0; x <= W; x += 14) { const y = WATER + 36 + k * 26 + Math.sin(S.t * 1.6 + x * 0.025 + k) * 4; x ? c.lineTo(x, y) : c.moveTo(x, y); } c.stroke(); }
    // the net
    c.fillStyle = '#f97316'; c.fillRect(NET_X - 5, NET_TOP - 10, 10, WATER - NET_TOP + 40); c.fillStyle = '#fb923c'; c.beginPath(); c.arc(NET_X, NET_TOP - 10, 8, 0, 7); c.fill();
    c.strokeStyle = 'rgba(255,255,255,.95)'; c.lineWidth = 1.5; for (let y = NET_TOP + 4; y < WATER; y += 14) { c.beginPath(); c.moveTo(NET_X - 4, y); c.lineTo(NET_X + 4, y); c.stroke(); } c.fillStyle = 'rgba(255,255,255,.55)'; c.fillRect(NET_X - 3, NET_TOP, 6, WATER - NET_TOP);
    ring(S.ai.x, S.ai.y, 0, S.ai.swing, false); ring(S.me.x, S.me.y, 0, S.me.swing, true);
    if (S.ball && S.mode !== 'title') ball(S.ball);
    S.parts.forEach((p) => { c.globalAlpha = clamp(p.life * 2, 0, 1); c.fillStyle = p.c; c.beginPath(); c.arc(p.x, p.y, p.r, 0, 7); c.fill(); }); c.globalAlpha = 1;
    c.restore();
    // HUD
    c.textAlign = 'left'; c.fillStyle = '#0c2f3f'; c.font = '700 15px "Space Grotesk", Inter, sans-serif'; c.fillText('POINTS', 100, 34); c.font = '700 34px "Space Grotesk", Inter, sans-serif'; c.fillText(String(S.points), 100, 68);
    c.textAlign = 'center'; c.fillStyle = '#0891b2'; c.font = '700 15px "Space Grotesk", Inter, sans-serif'; c.fillText('RALLY', W / 2, 34); c.fillStyle = '#f97316'; c.font = '700 42px "Space Grotesk", Inter, sans-serif'; c.fillText(String(S.rally), W / 2, 74);
    c.textAlign = 'right'; c.fillStyle = '#0c2f3f'; c.font = '700 15px "Space Grotesk", Inter, sans-serif'; c.fillText('BEST ' + S.best, W - 24, 34);
    for (let i = 0; i < LIVES; i++) { const x = W - 36 - i * 34, on = i < S.lives; c.fillStyle = on ? '#f97316' : 'rgba(148,163,184,.4)'; c.beginPath(); c.arc(x, 56, 11, 0, 7); c.fill(); c.fillStyle = on ? '#fff' : 'rgba(255,255,255,.6)'; c.beginPath(); c.arc(x, 56, 4.5, 0, 7); c.fill(); }
    if (S.msgT > 0 && S.mode !== 'title' && S.mode !== 'over') { c.globalAlpha = clamp(S.msgT * 2, 0, 1); c.textAlign = 'center'; c.font = '700 30px "Space Grotesk", Inter, sans-serif'; c.fillStyle = '#ffffff'; c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineJoin = 'round'; c.strokeText(S.msg, W / 2, 168); c.fillText(S.msg, W / 2, 168); c.globalAlpha = 1; }
    if (S.mode === 'title' || S.mode === 'over') {
      c.fillStyle = 'rgba(255,255,255,.72)'; c.fillRect(0, 0, W, H); c.textAlign = 'center'; c.font = '700 62px "Space Grotesk", Inter, sans-serif'; c.fillStyle = '#06b6d4'; c.fillText('Pool', W / 2 - 112, 210); c.fillStyle = '#f97316'; c.fillText('Volleyball', W / 2 + 70, 210);
      c.fillStyle = '#334155'; c.font = '500 19px Inter, sans-serif';
      if (S.mode === 'over') { c.font = '700 28px "Space Grotesk", Inter, sans-serif'; c.fillStyle = '#0c2f3f'; c.fillText('Your floats popped! Points: ' + S.points + (S.points && S.points >= S.best ? '  (a new best!)' : ''), W / 2, 262); c.font = '500 19px Inter, sans-serif'; c.fillStyle = '#334155'; }
      else c.fillText('Keep the volleyball up with your pool buddy. Every bump adds to the rally!', W / 2, 262);
      c.fillText('Move with the mouse or the arrow keys  ·  Bump with a click, Space or Up  ·  Esc closes', W / 2, 296);
      const bx = W / 2 - 120, by = 330; const g = c.createLinearGradient(bx, by, bx + 240, by); g.addColorStop(0, '#f97316'); g.addColorStop(1, '#ea580c'); c.fillStyle = g; c.beginPath(); c.roundRect ? c.roundRect(bx, by, 240, 58, 18) : c.rect(bx, by, 240, 58); c.fill(); c.fillStyle = '#fff'; c.font = '700 22px "Space Grotesk", Inter, sans-serif'; c.fillText(S.mode === 'over' ? 'Play again' : 'Play', W / 2, by + 37);
      c.fillStyle = '#64748b'; c.font = '600 15px Inter, sans-serif'; c.fillText('Best: ' + S.best, W / 2, 424);
    }
  }
  function loop(now) { raf = requestAnimationFrame(loop); const dt = Math.min(0.033, (now - last) / 1000 || 0.016); last = now; if (S.mode !== 'title' && S.mode !== 'over') step(dt); else { S.t += dt; for (let i = S.parts.length - 1; i >= 0; i--) { const p = S.parts[i]; p.life -= dt; p.vy += 800 * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.life <= 0) S.parts.splice(i, 1); } } draw(); }

  // ---------- opening, closing, input ----------
  function start() { reset(); }
  function onKey(e) {
    if (!openFlag) return; e.stopImmediatePropagation(); const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
    if (e.type === 'keydown') { if (k === 'Escape') { close(); return; } if (S.mode === 'title' || S.mode === 'over') { if (k === ' ' || k === 'Enter') { start(); e.preventDefault(); } return; } if (k === ' ' || k === 'ArrowUp' || k === 'w') { keys.bump = true; e.preventDefault(); } if (k === 'ArrowLeft' || k === 'ArrowRight' || k === 'a' || k === 'd') { keys[k] = true; mouseX = null; e.preventDefault(); } if (k === 'm') muted = !muted; } else { keys[k] = false; }
  }
  function pos(e) { const r = cv.getBoundingClientRect(), p = e.touches ? e.touches[0] : e; return { x: (p.clientX - r.left) / r.width * W, y: (p.clientY - r.top) / r.height * H }; }
  function open() {
    if (openFlag) return; openFlag = true;
    root = document.createElement('div'); root.id = 'volley'; root.innerHTML = '<div class="vwrap"><canvas id="vcv" width="960" height="540"></canvas><button class="ib vclose" title="Close (Esc)" aria-label="Close">' + window.Vida.icon('x') + '</button><button class="ib vmute" title="Sound on or off (M)" aria-label="Sound">' + window.Vida.icon('vol') + '</button></div>'; document.body.appendChild(root); cv = root.querySelector('#vcv'); c = cv.getContext('2d');
    root.querySelector('.vclose').onclick = close; root.querySelector('.vmute').onclick = () => { muted = !muted; root.querySelector('.vmute').innerHTML = window.Vida.icon(muted ? 'mute' : 'vol'); }; root.addEventListener('pointerdown', (e) => { if (e.target === root) close(); });
    cv.addEventListener('pointermove', (e) => { mouseX = pos(e).x; });
    cv.addEventListener('pointerdown', (e) => { const p = pos(e); if (S.mode === 'title' || S.mode === 'over') { if (p.x > W / 2 - 130 && p.x < W / 2 + 130 && p.y > 320 && p.y < 400) start(); return; } mouseX = p.x; keys.bump = true; });
    document.addEventListener('keydown', onKey, true); document.addEventListener('keyup', onKey, true);
    if (window.VidaBg) VidaBg.paused = true; S.mode = 'title'; S.me = { x: 230, y: WATER + 4, tx: 230, swing: 0, cool: 0 }; S.ai = { x: 730, y: WATER + 4, swing: 0, cool: 0, aim: 730 }; S.ball = { x: 480, y: 200, vx: 0, vy: 0, a: 0, spin: 0 }; S.parts = []; last = performance.now(); raf = requestAnimationFrame(loop);
  }
  function close() { if (!openFlag) return; openFlag = false; cancelAnimationFrame(raf); document.removeEventListener('keydown', onKey, true); document.removeEventListener('keyup', onKey, true); root.remove(); Object.keys(keys).forEach((k) => { keys[k] = false; }); if (window.VidaBg) VidaBg.paused = false; }
  window.VidaVolley = { open, close, state: S, get isOpen() { return openFlag; } };
})();
