/* Vida games, part 1: a tiny kit the break games share. GameKit.run({...}) opens a full-screen overlay with a sharp canvas (a 960 x 540 drawing space scaled to the real screen pixels),
   captures the keyboard so editor shortcuts do not fire, keeps a title screen and a game-over screen, and runs the loop. A game only says what it starts, updates, draws and does with input. */
(function () {
  'use strict';
  const W = 960, H = 540;
  const rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  let audio = null, muted = false;
  function tone(f, d, type, v) { if (muted) return; try { const A = window.AudioContext || window.webkitAudioContext; audio = audio || new A(); const o = audio.createOscillator(), g = audio.createGain(); o.type = type || 'sine'; o.frequency.value = f; g.gain.value = v || 0.07; o.connect(g); g.connect(audio.destination); o.start(); g.gain.exponentialRampToValueAtTime(0.0001, audio.currentTime + d); o.stop(audio.currentTime + d); } catch (e) { } }
  const font = (w, s) => w + ' ' + s + 'px "Space Grotesk", Inter, system-ui, sans-serif';
  const best = { get: (k) => { try { return +localStorage.getItem(k) || 0; } catch (e) { return 0; } }, set: (k, v) => { try { localStorage.setItem(k, v); } catch (e) { } } };

  function run(def) {
    const g = { W, H, def, mode: 'title', t: 0, keys: {}, mouse: null, parts: [], K: 1, result: '', best: def.bestKey ? best.get(def.bestKey) : 0, S: {}, shake: 0, msg: '', msgT: 0 };
    const root = document.createElement('div'); root.className = 'gameov'; root.innerHTML = '<div class="vwrap"><canvas class="gcv"></canvas><button class="ib vclose" title="Back to the games (Esc)" aria-label="Back">' + window.Vida.icon('x') + '</button><button class="ib vmute" title="Sound on or off (M)" aria-label="Sound">' + window.Vida.icon('vol') + '</button></div>'; document.body.appendChild(root);
    const cv = root.querySelector('.gcv'), c = cv.getContext('2d'); g.cv = cv; g.c = c; g.root = root; let raf = 0, last = performance.now(), open = true, ro = null;
    g.tone = tone; g.font = font; g.rnd = rnd; g.clamp = clamp; g.store = best;
    g.rr = (x, y, w, h, r) => { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); };
    g.burst = (x, y, n, cols, sp) => { for (let i = 0; i < n; i++) { const a = rnd(0, Math.PI * 2), v = rnd(40, sp || 260); g.parts.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v * 0.8 - rnd(30, 150), life: rnd(0.5, 1), c: cols[i % cols.length], r: rnd(2.2, 5.5) }); } };
    g.say = (t, s) => { g.msg = t; g.msgT = s || 1.2; };
    g.over = (text) => { g.mode = 'over'; g.result = text; if (def.bestKey && g.score > g.best) { g.best = g.score; best.set(def.bestKey, g.best); g.newBest = true; } else g.newBest = false; };
    g.start = () => { g.mode = 'play'; g.parts = []; g.msgT = 0; g.newBest = false; g.keys = {}; g.score = 0; def.start(g); };
    g.close = () => { if (!open) return; open = false; cancelAnimationFrame(raf); document.removeEventListener('keydown', onKey, true); document.removeEventListener('keyup', onKey, true); window.removeEventListener('resize', resize); if (ro) ro.disconnect(); root.remove(); if (window.VidaBg) VidaBg.paused = false; if (def.onClose) def.onClose(); };
    function resize() { const r = cv.getBoundingClientRect(), dpr = Math.min(3, window.devicePixelRatio || 1), w = Math.max(320, Math.round(r.width * dpr)); if (cv.width !== w) { cv.width = w; cv.height = Math.round(w * 9 / 16); } g.K = cv.width / W; }
    function pos(e) { const r = cv.getBoundingClientRect(), p = e.touches ? e.touches[0] : e; return { x: (p.clientX - r.left) / r.width * W, y: (p.clientY - r.top) / r.height * H }; }
    const btn = { x: W / 2 - 120, y: 330, w: 240, h: 58 };
    function onKey(e) {
      if (!open) return; e.stopImmediatePropagation(); const k = e.key.length === 1 ? e.key.toLowerCase() : e.key, down = e.type === 'keydown';
      if (down) { if (k === 'Escape') { g.close(); return; } if (k === 'm' && !def.typing) { muted = !muted; root.querySelector('.vmute').innerHTML = window.Vida.icon(muted ? 'mute' : 'vol'); } if (g.mode !== 'play') { if (k === ' ' || k === 'Enter') { g.start(); e.preventDefault(); } return; } if (k === ' ' || k.startsWith('Arrow')) e.preventDefault(); if (!g.keys[k]) { g.keys[k] = true; if (def.key) def.key(g, k, true); } } else { g.keys[k] = false; if (def.key && g.mode === 'play') def.key(g, k, false); }
    }
    root.querySelector('.vclose').onclick = g.close; root.querySelector('.vmute').onclick = () => { muted = !muted; root.querySelector('.vmute').innerHTML = window.Vida.icon(muted ? 'mute' : 'vol'); };
    root.addEventListener('pointerdown', (e) => { if (e.target === root) g.close(); });
    cv.addEventListener('pointermove', (e) => { g.mouse = pos(e); if (g.mode === 'play' && def.move) def.move(g, g.mouse); });
    cv.addEventListener('pointerdown', (e) => { const p = pos(e); g.mouse = p; if (g.mode !== 'play') { if (p.x > btn.x && p.x < btn.x + btn.w && p.y > btn.y && p.y < btn.y + btn.h) g.start(); return; } if (def.down) def.down(g, p, e); });
    cv.addEventListener('contextmenu', (e) => e.preventDefault());
    cv.addEventListener('pointerup', (e) => { if (g.mode === 'play' && def.up) def.up(g, pos(e)); });
    document.addEventListener('keydown', onKey, true); document.addEventListener('keyup', onKey, true); window.addEventListener('resize', resize); if (window.ResizeObserver) { ro = new ResizeObserver(resize); ro.observe(cv); } resize();
    if (window.VidaBg) VidaBg.paused = true;
    function overlay() {
      c.fillStyle = 'rgba(255,255,255,.82)'; c.fillRect(0, 0, W, H); c.textAlign = 'left'; c.font = font(700, 58); const a = def.title[0] + ' ', b = def.title[1], wa = c.measureText(a).width, wb = c.measureText(b).width, x0 = W / 2 - (wa + wb) / 2;
      c.fillStyle = '#06b6d4'; c.fillText(a, x0, 172); c.fillStyle = '#f97316'; c.fillText(b, x0 + wa, 172); c.textAlign = 'center';
      if (g.mode === 'over') { c.font = font(700, 27); c.fillStyle = '#0c2f3f'; c.fillText(g.result + (g.newBest ? '  (a new best!)' : ''), W / 2, 232); }
      else { c.font = '500 18px Inter, system-ui, sans-serif'; c.fillStyle = '#334155'; c.fillText(def.sub, W / 2, 232); }
      c.font = '500 17px Inter, system-ui, sans-serif'; c.fillStyle = '#475569'; (def.help || []).forEach((l, i) => c.fillText(l, W / 2, 268 + i * 24));
      const gr = c.createLinearGradient(btn.x, btn.y, btn.x + btn.w, btn.y); gr.addColorStop(0, '#f97316'); gr.addColorStop(1, '#ea580c'); c.fillStyle = gr; g.rr(btn.x, btn.y, btn.w, btn.h, 18); c.fill(); c.fillStyle = '#fff'; c.font = font(700, 22); c.fillText(g.mode === 'over' ? 'Play again' : 'Play', W / 2, btn.y + 37);
      c.fillStyle = '#64748b'; c.font = '600 15px Inter, system-ui, sans-serif'; c.fillText('Best: ' + g.best + (def.unit || ''), W / 2, 424); c.fillText('Esc goes back to the games', W / 2, 450);
    }
    function loop(now) {
      raf = requestAnimationFrame(loop); const dt = Math.min(0.033, (now - last) / 1000 || 0.016); last = now; g.t += dt; g.msgT = Math.max(0, g.msgT - dt); g.shake = Math.max(0, g.shake - dt);
      if (g.mode === 'play') def.update(g, dt);
      for (let i = g.parts.length - 1; i >= 0; i--) { const p = g.parts[i]; p.life -= dt; p.vy += 500 * dt; p.x += p.vx * dt; p.y += p.vy * dt; if (p.life <= 0) g.parts.splice(i, 1); }
      c.setTransform(g.K, 0, 0, g.K, 0, 0); c.clearRect(0, 0, W, H); c.save(); if (g.shake > 0) c.translate(rnd(-2.5, 2.5), rnd(-2.5, 2.5)); def.draw(g); g.parts.forEach((p) => { c.globalAlpha = clamp(p.life * 2, 0, 1); c.fillStyle = p.c; c.beginPath(); c.arc(p.x, p.y, p.r, 0, 7); c.fill(); }); c.globalAlpha = 1; c.restore();
      if (g.msgT > 0 && g.mode === 'play') { c.globalAlpha = clamp(g.msgT * 2, 0, 1); c.textAlign = 'center'; c.font = font(700, 30); c.fillStyle = '#fff'; c.strokeStyle = '#0891b2'; c.lineWidth = 7; c.lineJoin = 'round'; c.strokeText(g.msg, W / 2, 150); c.fillText(g.msg, W / 2, 150); c.globalAlpha = 1; }
      if (g.mode !== 'play') overlay();
    }
    if (def.init) def.init(g); raf = requestAnimationFrame(loop); return g;
  }
  window.GameKit = { run, W, H, rnd, clamp, font, best, tone };
})();
