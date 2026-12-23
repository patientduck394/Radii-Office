/* Audy (from Vida): the moving dot-matrix background (a white field of dots that drift, ripple, react to the mouse and turn orange while the video plays). */
(function () {
  'use strict';
  const cv = document.getElementById('bg-canvas'); if (!cv) return; const c = cv.getContext('2d');
  let W = 0, H = 0, dpr = Math.min(2, window.devicePixelRatio || 1);
  const col = { r: 6, g: 182, b: 212 }, target = { r: 6, g: 182, b: 212 }; let drift = 1, driftT = 1, t = 0, mouse = { x: -1000, y: -1000 }, waves = [], last = 0;
  const API = window.VidaBg = { paused: false,
    mode(m) { if (m === 'orange') { target.r = 249; target.g = 115; target.b = 22; driftT = -1; } else { target.r = 6; target.g = 182; target.b = 212; driftT = 1; } },
    pulse(x, y) { waves.push({ x: x == null ? W / 2 : x, y: y == null ? H / 2 : y, r: 10, a: 1 }); } };
  function size() { W = innerWidth; H = innerHeight; cv.width = W * dpr; cv.height = H * dpr; cv.style.width = W + 'px'; cv.style.height = H + 'px'; c.setTransform(dpr, 0, 0, dpr, 0, 0); }
  addEventListener('resize', size); size(); addEventListener('mousemove', (e) => { mouse.x = e.clientX; mouse.y = e.clientY; });
  function frame(now) {
    requestAnimationFrame(frame); if (API.paused || document.hidden || now - last < 33) return; last = now;
    c.fillStyle = '#ffffff'; c.fillRect(0, 0, W, H);
    col.r += (target.r - col.r) * 0.08; col.g += (target.g - col.g) * 0.08; col.b += (target.b - col.b) * 0.08; drift += (driftT - drift) * 0.06; t += 0.018 * 1.6;
    for (let i = waves.length - 1; i >= 0; i--) { waves[i].r += 22; waves[i].a -= 0.035; if (waves[i].a <= 0) waves.splice(i, 1); }
    const sp = W < 640 ? 28 : 34, cols = Math.ceil(W / sp) + 2, rows = Math.ceil(H / sp) + 2, sy = (t * 28 * -drift) % sp, sx = Math.sin(t * 0.5) * 10, R = Math.round(col.r), G = Math.round(col.g), B = Math.round(col.b);
    for (let i = -1; i < cols; i++) for (let j = -1; j < rows; j++) {
      let x = i * sp + sx + Math.sin(t + j * 0.35 + i * 0.15) * 4.5, y = j * sp + sy + Math.cos(t + i * 0.35 + j * 0.15) * 4.5, push = 0;
      for (const w of waves) { const dx = x - w.x, dy = y - w.y, d = Math.hypot(dx, dy), band = Math.abs(d - w.r); if (band < 60 && d > 1) { const imp = (1 - band / 60) * w.a * 12; x += dx / d * imp; y += dy / d * imp; push = Math.max(push, (1 - band / 60) * w.a); } }
      const mx = x - mouse.x, my = y - mouse.y, md = Math.hypot(mx, my); let er = push * 3.2, ea = push * 0.45;
      if (md < 130) { const f = 1 - md / 130; x += mx / (md || 1) * f * 10; y += my / (md || 1) * f * 10; er += f * 2.5; ea += f * 0.35; }
      const pulse = (Math.sin(t * 1.4 + i * 0.5 + j * 0.5) + 1) * 0.5; c.beginPath(); c.arc(x, y, 1.5 + pulse * 1.0 + er, 0, 6.2832); c.fillStyle = 'rgba(' + R + ',' + G + ',' + B + ',' + Math.min(0.9, 0.13 + pulse * 0.14 + ea) + ')'; c.fill();
    }
  }
  requestAnimationFrame(frame);
})();
