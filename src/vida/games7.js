/* Vida games, part 12: the retro arcade inside Poolfight's Resting Room. Five tiny pixel games drawn on a 192 x 108 screen (the page scales it up, crisp):
   Pixel Snake, Pixel Invaders (a Space Invaders style shooter), Pixel Breakout, Pixel Runner (a platformer) and Pixel Pong.
   window.PoolRetro.make(kind) gives { title, help, score, over, update(dt, held, pressed), draw(ctx), reward() }.
   held = { left, right, up, down, fire } for keys held now; pressed = the same, for keys that went down since the last update. */
(function () {
  'use strict';
  const W = 192, H = 108, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const FONT = (n) => 'bold ' + n + 'px "Courier New", monospace';
  const text = (c, s, x, y, col, size, align) => { c.fillStyle = col; c.font = FONT(size || 8); c.textAlign = align || 'left'; c.textBaseline = 'top'; c.fillText(s, x, y); };
  const sprite = (c, rows, x, y, col) => { c.fillStyle = col; for (let r = 0; r < rows.length; r++) for (let q = 0; q < rows[r].length; q++) if (rows[r][q] === 'X') c.fillRect(Math.round(x) + q, Math.round(y) + r, 1, 1); };
  const rect = (c, x, y, w, h, col) => { c.fillStyle = col; c.fillRect(Math.round(x), Math.round(y), w, h); };
  const overlay = (c, S, extra) => { c.fillStyle = 'rgba(2,6,23,.72)'; c.fillRect(0, 34, W, 40); text(c, 'GAME OVER', W / 2, 40, '#f97316', 12, 'center'); text(c, 'SCORE ' + S.score + (extra ? '  ' + extra : ''), W / 2, 56, '#fff', 8, 'center'); text(c, 'R: AGAIN    E: LEAVE', W / 2, 66, '#67e8f9', 7, 'center'); };

  // ---------- Pixel Snake ----------
  function snake() {
    const S = { title: 'PIXEL SNAKE', help: 'Steer with the arrows or WASD. Eat the apples, never touch a wall or yourself!', score: 0, over: false }, cols = 48, rows = 24, oy = 12;
    let body = [{ x: 10, y: 12 }, { x: 9, y: 12 }, { x: 8, y: 12 }], dir = { x: 1, y: 0 }, want = { x: 1, y: 0 }, t = 0, step = 0.11, apple = null, blink = 0;
    const place = () => { for (;;) { const a = { x: Math.floor(Math.random() * cols), y: Math.floor(Math.random() * rows) }; if (!body.some((b) => b.x === a.x && b.y === a.y)) return a; } };
    apple = place();
    S.update = (dt, h) => {
      blink += dt; if (S.over) return;
      if (h.left && dir.x !== 1) want = { x: -1, y: 0 }; else if (h.right && dir.x !== -1) want = { x: 1, y: 0 }; else if (h.up && dir.y !== 1) want = { x: 0, y: -1 }; else if (h.down && dir.y !== -1) want = { x: 0, y: 1 };
      t += dt; while (t >= step && !S.over) {
        t -= step; dir = want; const head = { x: body[0].x + dir.x, y: body[0].y + dir.y };
        if (head.x < 0 || head.y < 0 || head.x >= cols || head.y >= rows || body.some((b, i) => i < body.length - 1 && b.x === head.x && b.y === head.y)) { S.over = true; return; }
        body.unshift(head); if (head.x === apple.x && head.y === apple.y) { S.score++; apple = place(); step = Math.max(0.05, step - 0.0022); } else body.pop();
      }
    };
    S.draw = (c) => {
      rect(c, 0, 0, W, H, '#0b1020'); rect(c, 0, oy - 1, W, 1, '#334155'); text(c, 'SCORE ' + S.score, 3, 2, '#e2e8f0', 7);
      for (let y = 0; y < rows; y += 2) for (let x = (y / 2) % 2 ? 1 : 0; x < cols; x += 2) rect(c, x * 4, oy + y * 4, 4, 4, '#0f172a');
      rect(c, apple.x * 4 + 1, oy + apple.y * 4 + 1, 3, 3, '#ef4444'); rect(c, apple.x * 4 + 2, oy + apple.y * 4, 1, 1, '#22c55e'); rect(c, apple.x * 4 + 1, oy + apple.y * 4 + 1, 1, 1, '#fecaca');
      body.forEach((b, i) => { rect(c, b.x * 4, oy + b.y * 4, 4, 4, i === 0 ? '#bbf7d0' : i % 2 ? '#22c55e' : '#16a34a'); if (i === 0) { rect(c, b.x * 4 + (dir.x > 0 ? 2 : 0), oy + b.y * 4 + 1, 1, 1, '#0b1020'); rect(c, b.x * 4 + (dir.x > 0 ? 2 : 0), oy + b.y * 4 + 2, 1, 1, '#0b1020'); } });
      if (S.over) overlay(c, S);
    };
    S.reward = () => Math.min(30, S.score);
    return S;
  }

  // ---------- Pixel Invaders ----------
  const ALIEN = [['..X..X..', '...XX...', '..XXXX..', '.XXXXXX.', 'XX.XX.XX', 'XXXXXXXX', '.X....X.', 'X......X'], ['..X..X..', 'X..XX..X', 'X.XXXX.X', 'XXXXXXXX', '.XXXXXX.', '..XXXX..', '..X..X..', '.X....X.']];
  const SHIP = ['...XX...', '...XX...', '.XXXXXX.', 'XXXXXXXX', 'XXXXXXXX'];
  function invaders() {
    const S = { title: 'PIXEL INVADERS', help: 'Move with the arrows, fire with Space. Stop the aliens before they land!', score: 0, over: false };
    let ship = { x: 96 }, bullets = [], enemy = [], aliens = [], bunk = [], dir = 1, stepT = 0, frame = 0, lives = 3, wave = 1, cd = 0, edt = 1, hit = 0, boom = [];
    const spawn = () => { aliens = []; for (let r = 0; r < 4; r++) for (let q = 0; q < 8; q++) aliens.push({ x: 22 + q * 16, y: 14 + r * 11, r, alive: true }); dir = 1; stepT = 0; };
    const bunkers = () => { bunk = []; for (let b = 0; b < 4; b++) for (let y = 0; y < 3; y++) for (let x = 0; x < 8; x++) { if ((y === 2 && x > 2 && x < 5)) continue; bunk.push({ x: 18 + b * 46 + x * 2, y: 80 + y * 2 }); } };
    spawn(); bunkers();
    const colOf = ['#f472b6', '#fb923c', '#22d3ee', '#4ade80'];
    S.update = (dt, h, p) => {
      hit = Math.max(0, hit - dt); boom = boom.filter((b) => (b.t -= dt) > 0); if (S.over) return;
      ship.x = clamp(ship.x + ((h.right ? 1 : 0) - (h.left ? 1 : 0)) * 74 * dt, 8, W - 8); cd -= dt;
      if ((p.fire || h.fire) && cd <= 0 && bullets.length < 2) { bullets.push({ x: ship.x, y: 94 }); cd = 0.32; }
      bullets.forEach((b) => { b.y -= 150 * dt; }); bullets = bullets.filter((b) => b.y > 8);
      for (const b of bullets) { for (const a of aliens) if (a.alive && b.x > a.x - 1 && b.x < a.x + 9 && b.y > a.y && b.y < a.y + 8) { a.alive = false; b.y = -10; S.score += [30, 20, 10, 10][a.r]; boom.push({ x: a.x, y: a.y, t: 0.25 }); break; } }
      for (const b of bullets) { const i = bunk.findIndex((q) => Math.abs(q.x + 1 - b.x) < 2 && Math.abs(q.y + 1 - b.y) < 2.5); if (i >= 0) { bunk.splice(i, 1); b.y = -10; } }
      const alive = aliens.filter((a) => a.alive);
      if (!alive.length) { wave++; S.score += 100; spawn(); bunkers(); bullets = []; enemy = []; return; }
      stepT += dt; const interval = Math.max(0.06, 0.55 - (32 - alive.length) * 0.015 - wave * 0.03);
      if (stepT >= interval) { stepT = 0; frame ^= 1; let edge = false; alive.forEach((a) => { a.x += dir * 3; if (a.x < 3 || a.x > W - 11) edge = true; }); if (edge) { dir = -dir; alive.forEach((a) => { a.y += 5; a.x += dir * 3; }); } }
      if (alive.some((a) => a.y + 8 >= 92)) { S.over = true; return; }
      edt -= dt; if (edt <= 0) { edt = rnd(0.45, 1.1) / (1 + wave * 0.12); const low = {}; alive.forEach((a) => { if (!low[a.x] || a.y > low[a.x].y) low[a.x] = a; }); const keys = Object.keys(low); if (keys.length) { const a = low[keys[Math.floor(Math.random() * keys.length)]]; enemy.push({ x: a.x + 4, y: a.y + 8 }); } }
      enemy.forEach((e) => { e.y += (55 + wave * 4) * dt; }); enemy = enemy.filter((e) => e.y < H);
      for (const e of enemy) { const i = bunk.findIndex((q) => Math.abs(q.x + 1 - e.x) < 2 && Math.abs(q.y + 1 - e.y) < 2.5); if (i >= 0) { bunk.splice(i, 1); e.y = H + 5; continue; } if (e.y > 94 && Math.abs(e.x - ship.x) < 5 && hit <= 0) { lives--; hit = 1; e.y = H + 5; boom.push({ x: ship.x - 4, y: 93, t: 0.4 }); if (lives <= 0) S.over = true; } }
    };
    S.draw = (c) => {
      rect(c, 0, 0, W, H, '#050816'); for (let i = 0; i < 40; i++) rect(c, (i * 53) % W, (i * 31) % 90 + 10, 1, 1, i % 3 ? '#1e293b' : '#475569');
      text(c, 'SCORE ' + S.score, 3, 1, '#e2e8f0', 7); text(c, 'WAVE ' + wave, W / 2, 1, '#67e8f9', 7, 'center'); for (let i = 0; i < lives; i++) sprite(c, SHIP, W - 12 - i * 10, 2, '#22d3ee'); rect(c, 0, 10, W, 1, '#1e293b');
      aliens.forEach((a) => { if (a.alive) sprite(c, ALIEN[frame], a.x, a.y, colOf[a.r]); }); bunk.forEach((q) => rect(c, q.x, q.y, 2, 2, '#4ade80'));
      bullets.forEach((b) => rect(c, b.x, b.y, 1, 4, '#fde047')); enemy.forEach((e) => { rect(c, e.x, e.y, 1, 2, '#f43f5e'); rect(c, e.x - 1, e.y + 2, 3, 1, '#f43f5e'); rect(c, e.x, e.y + 3, 1, 2, '#fb7185'); });
      boom.forEach((b) => { rect(c, b.x + 2, b.y, 1, 8, '#fde047'); rect(c, b.x, b.y + 3, 8, 1, '#fb923c'); rect(c, b.x + 1, b.y + 1, 6, 6, 'rgba(251,146,60,.6)'); });
      if (!(hit > 0 && Math.floor(hit * 12) % 2)) sprite(c, SHIP, ship.x - 4, 95, '#22d3ee'); rect(c, 0, 103, W, 1, '#334155'); if (S.over) overlay(c, S, 'WAVE ' + wave);
    };
    S.reward = () => Math.min(30, Math.floor(S.score / 40));
    return S;
  }

  // ---------- Pixel Breakout ----------
  function breakout() {
    const S = { title: 'PIXEL BREAKOUT', help: 'Move the paddle with the arrows. Space launches the ball. Break every brick!', score: 0, over: false };
    let pad = { x: 96, w: 26 }, ball = { x: 96, y: 96, vx: 0, vy: 0, stuck: true }, bricks = [], lives = 3, level = 1;
    const cols = ['#f43f5e', '#fb923c', '#fde047', '#4ade80', '#22d3ee'];
    const build = () => { bricks = []; for (let r = 0; r < 5; r++) for (let q = 0; q < 12; q++) bricks.push({ x: 4 + q * 15.5, y: 16 + r * 6, alive: true, r }); ball = { x: pad.x, y: 96, vx: 0, vy: 0, stuck: true }; };
    build();
    S.update = (dt, h, p) => {
      if (S.over) return; pad.x = clamp(pad.x + ((h.right ? 1 : 0) - (h.left ? 1 : 0)) * 120 * dt, pad.w / 2, W - pad.w / 2);
      if (ball.stuck) { ball.x = pad.x; ball.y = 96; if (p.fire || p.up) { ball.stuck = false; const a = rnd(-0.5, 0.5); ball.vx = Math.sin(a) * 84; ball.vy = -Math.cos(a) * 84; } return; }
      const sp = Math.hypot(ball.vx, ball.vy), steps = Math.ceil(sp * dt / 1.5);
      for (let s = 0; s < steps; s++) {
        ball.x += ball.vx * dt / steps; ball.y += ball.vy * dt / steps;
        if (ball.x < 2) { ball.x = 2; ball.vx = Math.abs(ball.vx); } if (ball.x > W - 2) { ball.x = W - 2; ball.vx = -Math.abs(ball.vx); } if (ball.y < 12) { ball.y = 12; ball.vy = Math.abs(ball.vy); }
        if (ball.vy > 0 && ball.y > 96 && ball.y < 100 && Math.abs(ball.x - pad.x) < pad.w / 2 + 2) { const off = (ball.x - pad.x) / (pad.w / 2), a = off * 1.05, v = Math.min(150, sp + 2); ball.vx = Math.sin(a) * v; ball.vy = -Math.cos(a) * v; ball.y = 96; }
        for (const b of bricks) if (b.alive && ball.x > b.x - 1 && ball.x < b.x + 15 && ball.y > b.y - 1 && ball.y < b.y + 5) { b.alive = false; S.score += (5 - b.r) * 10; const cx = ball.x - (b.x + 7), cy = ball.y - (b.y + 2.5); if (Math.abs(cx) / 7.5 > Math.abs(cy) / 3) ball.vx = Math.abs(ball.vx) * (cx > 0 ? 1 : -1); else ball.vy = Math.abs(ball.vy) * (cy > 0 ? 1 : -1); break; }
      }
      if (ball.y > H + 4) { lives--; if (lives <= 0) S.over = true; else ball = { x: pad.x, y: 96, vx: 0, vy: 0, stuck: true }; }
      if (!bricks.some((b) => b.alive)) { level++; S.score += 50; build(); }
    };
    S.draw = (c) => {
      rect(c, 0, 0, W, H, '#0a0f24'); text(c, 'SCORE ' + S.score, 3, 1, '#e2e8f0', 7); text(c, 'LEVEL ' + level, W / 2, 1, '#67e8f9', 7, 'center'); for (let i = 0; i < lives; i++) rect(c, W - 8 - i * 7, 3, 5, 3, '#22d3ee'); rect(c, 0, 10, W, 1, '#334155');
      bricks.forEach((b) => { if (b.alive) { rect(c, b.x, b.y, 14, 5, cols[b.r]); rect(c, b.x, b.y, 14, 1, 'rgba(255,255,255,.4)'); } });
      rect(c, pad.x - pad.w / 2, 97, pad.w, 3, '#e2e8f0'); rect(c, pad.x - pad.w / 2, 99, pad.w, 1, '#22d3ee'); rect(c, ball.x - 1, ball.y - 1, 3, 3, '#fde047');
      if (ball.stuck && !S.over) text(c, 'PRESS SPACE', W / 2, 78, '#94a3b8', 7, 'center'); if (S.over) overlay(c, S);
    };
    S.reward = () => Math.min(30, Math.floor(S.score / 25));
    return S;
  }

  // ---------- Pixel Runner (a platformer) ----------
  function runner() {
    const S = { title: 'PIXEL RUNNER', help: 'Space or Up jumps (hold for a higher jump). Run, collect the coins, never fall!', score: 0, over: false };
    let cam = 0, speed = 46, px = 50, py = 60, vy = 0, ground = false, coyote = 0, coins = 0, plats = [{ x: 0, y: 80, w: 150 }], coinL = [], anim = 0, nextX = 150, clouds = [];
    for (let i = 0; i < 5; i++) clouds.push({ x: rnd(0, 300), y: rnd(10, 40), s: rnd(0.2, 0.5) });
    const gen = () => { while (nextX < cam + W + 80) { const last = plats[plats.length - 1], gap = rnd(14, 28 + (speed - 46) * 0.5), w = rnd(36, 96), y = clamp(last.y + rnd(-20, 14), 46, 92), x = last.x + last.w + gap; plats.push({ x, y, w }); for (let i = 0; i < Math.floor(w / 18); i++) if (Math.random() < 0.55) coinL.push({ x: x + 8 + i * 16, y: y - 12, got: false }); nextX = x + w; } plats = plats.filter((p) => p.x + p.w > cam - 20); coinL = coinL.filter((q) => q.x > cam - 20 && !q.got); };
    gen();
    S.update = (dt, h, p) => {
      anim += dt; if (S.over) return; cam += speed * dt; speed = Math.min(98, 46 + cam * 0.012); gen(); coyote = Math.max(0, coyote - dt);
      if ((p.up || p.fire) && (ground || coyote > 0)) { vy = -122; ground = false; coyote = 0; }
      if (!(h.up || h.fire) && vy < -38) vy = -38; const prev = py; vy += 330 * dt; py += vy * dt; ground = false;
      if (vy >= 0) for (const pl of plats) { const sx = pl.x - cam; if (px + 3 > sx && px - 3 < sx + pl.w && prev <= pl.y + 0.5 && py >= pl.y) { py = pl.y; vy = 0; ground = true; coyote = 0.08; break; } }
      if (!ground && coyote <= 0 && vy === 0) coyote = 0;
      for (const q of coinL) if (!q.got && Math.abs(q.x - cam - px) < 6 && Math.abs(q.y - (py - 4)) < 8) { q.got = true; coins++; }
      if (py > 120) S.over = true; S.score = Math.floor(cam / 6) + coins * 10;
    };
    S.draw = (c) => {
      const g = c.createLinearGradient(0, 0, 0, H); g.addColorStop(0, '#4cc9f0'); g.addColorStop(1, '#bde7f7'); c.fillStyle = g; c.fillRect(0, 0, W, H);
      clouds.forEach((q) => { const x = ((q.x - cam * q.s) % 300 + 300) % 300 - 40; rect(c, x, q.y, 22, 5, '#fff'); rect(c, x + 4, q.y - 3, 12, 4, '#fff'); });
      for (let i = 0; i < 6; i++) { const x = ((i * 70 - cam * 0.25) % 420 + 420) % 420 - 60; c.fillStyle = '#7bc47f'; c.beginPath(); c.moveTo(x, 108); c.lineTo(x + 30, 66); c.lineTo(x + 60, 108); c.fill(); }
      plats.forEach((pl) => { const sx = Math.round(pl.x - cam); rect(c, sx, pl.y, pl.w, 4, '#22c55e'); rect(c, sx, pl.y + 4, pl.w, 40, '#92400e'); for (let q = 4; q < pl.w - 4; q += 12) rect(c, sx + q, pl.y + 10 + (q % 3) * 6, 3, 2, '#78350f'); rect(c, sx, pl.y, pl.w, 1, '#86efac'); });
      coinL.forEach((q) => { if (!q.got) { const sx = q.x - cam, w = Math.abs(Math.sin(anim * 5 + q.x)) * 2 + 1; rect(c, sx - w / 2, q.y - 2, w, 5, '#fde047'); } });
      const run = Math.floor(anim * 10) % 2; rect(c, px - 3, py - 8, 6, 8, '#2563eb'); rect(c, px - 3, py - 8, 6, 2, '#ef4444'); rect(c, px - 4, py - 9, 7, 1, '#ef4444'); rect(c, px + (1), py - 6, 1, 1, '#0b1020'); if (ground) { rect(c, px - 3 + run * 3, py - 1, 2, 1, '#1e3a8a'); } else rect(c, px - 3, py - 2, 6, 1, '#1e3a8a');
      text(c, 'SCORE ' + S.score, 3, 2, '#0b1020', 7); text(c, 'COINS ' + coins, W - 3, 2, '#0b1020', 7, 'right'); if (S.over) overlay(c, S);
    };
    S.reward = () => Math.min(30, Math.floor(S.score / 30));
    return S;
  }

  // ---------- Pixel Pong ----------
  function pong() {
    const S = { title: 'PIXEL PONG', help: 'Up and Down (or W and S) move your paddle. First to 5 points wins!', score: 0, over: false };
    let me = 54, cpu = 54, ball = { x: 96, y: 54, vx: 70, vy: 24 }, pm = 0, pc = 0, wait = 0.7, won = false;
    const serve = (dir) => { ball = { x: 96, y: rnd(30, 78), vx: 70 * dir, vy: rnd(-34, 34) }; wait = 0.7; };
    S.update = (dt, h) => {
      if (S.over) return; me = clamp(me + ((h.down ? 1 : 0) - (h.up ? 1 : 0)) * 100 * dt, 10, H - 10);
      cpu = clamp(cpu + clamp(ball.y + Math.sin(performance.now() / 400) * 4 - cpu, -1, 1) * (52 + pm * 4) * dt, 10, H - 10);
      if (wait > 0) { wait -= dt; return; }
      ball.x += ball.vx * dt; ball.y += ball.vy * dt; if (ball.y < 3) { ball.y = 3; ball.vy = Math.abs(ball.vy); } if (ball.y > H - 3) { ball.y = H - 3; ball.vy = -Math.abs(ball.vy); }
      if (ball.vx < 0 && ball.x < 8 && ball.x > 3 && Math.abs(ball.y - me) < 11) { const o = (ball.y - me) / 11, v = Math.min(150, Math.abs(ball.vx) + 5); ball.vx = v; ball.vy = o * 70; ball.x = 8; }
      if (ball.vx > 0 && ball.x > W - 8 && ball.x < W - 3 && Math.abs(ball.y - cpu) < 11) { const o = (ball.y - cpu) / 11, v = Math.min(150, Math.abs(ball.vx) + 5); ball.vx = -v; ball.vy = o * 70; ball.x = W - 8; }
      if (ball.x < -4) { pc++; serve(1); } if (ball.x > W + 4) { pm++; serve(-1); }
      S.score = Math.max(0, pm * 10 - pc * 4); if (pm >= 5 || pc >= 5) { won = pm >= 5; S.over = true; }
    };
    S.draw = (c) => {
      rect(c, 0, 0, W, H, '#050816'); for (let y = 2; y < H; y += 8) rect(c, 95, y, 2, 4, '#334155'); text(c, String(pm), 70, 4, '#67e8f9', 14, 'center'); text(c, String(pc), 122, 4, '#f472b6', 14, 'center');
      rect(c, 4, me - 10, 3, 20, '#67e8f9'); rect(c, W - 7, cpu - 10, 3, 20, '#f472b6'); rect(c, ball.x - 1, ball.y - 1, 3, 3, '#fde047');
      if (S.over) { overlay(c, S, won ? 'YOU WIN!' : 'CPU WINS'); }
    };
    S.reward = () => (won ? 15 : Math.min(8, pm * 2));
    return S;
  }

  const MAKERS = { snake, invaders, breakout, runner, pong };
  window.PoolRetro = { kinds: Object.keys(MAKERS), make: (k) => MAKERS[k](), W, H };
})();
