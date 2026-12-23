/* Vida games, part 9: Splash Beats, a rhythm game (hit each drop on the line in time with the beat). */
(function () {
  'use strict';
  const W = 960, H = 540, rnd = (a, b) => a + Math.random() * (b - a), clamp = (v, a, b) => Math.max(a, Math.min(b, v)), TAU = Math.PI * 2;
  function dots(g) { const c = g.c; c.fillStyle = 'rgba(6,182,212,.13)'; for (let x = 20; x < W; x += 34) for (let y = 14; y < H; y += 34) { c.beginPath(); c.arc(x, y, 2, 0, 7); c.fill(); } }
  function stat(g, label, val, x, y, right) { const c = g.c; c.textAlign = right ? 'right' : 'left'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText(label, x, y); c.fillStyle = '#0c2f3f'; c.font = g.font(700, 30); c.fillText(String(val), x, y + 32); }
  function drops(g, n, y) { const c = g.c; c.textAlign = 'right'; c.fillStyle = '#0891b2'; c.font = g.font(700, 14); c.fillText('DROPS', W - 24, y); for (let i = 0; i < 3; i++) { const x = W - 36 - i * 30, on = i < n; c.fillStyle = on ? '#22d3ee' : 'rgba(148,163,184,.45)'; c.beginPath(); c.moveTo(x, y + 8); c.bezierCurveTo(x + 12, y + 22, x + 10, y + 34, x, y + 34); c.bezierCurveTo(x - 10, y + 34, x - 12, y + 22, x, y + 8); c.fill(); } }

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
})();
