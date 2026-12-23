/* Vida keycaps: the "press U and O" animation (Like and Subscribe on MangoTube). A clip of type 'keys' is drawn live from its own time, so it never needs a file.
   Works in Vida and Vida Lite. Uncopyright, my own code. */
(function () {
  'use strict';
  const V = window.Vida;
  V.defaultKeys = () => ({ title: 'Press', a: 'U', b: 'O', la: 'Like', lb: 'Subscribe', da: 'Liked!', db: 'Subscribed!', ca: '#22d3ee', cb: '#ff8a1f', t1: 1.3, t2: 2.1 });
  V.KEYS_W = 920; V.KEYS_H = 440;
  const clamp = (x, a, b) => Math.max(a, Math.min(b, x)), E = () => V.EASE || {};
  const back = (t) => { t = clamp(t, 0, 1); const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2); };
  const out3 = (t) => 1 - Math.pow(1 - clamp(t, 0, 1), 3);
  const rr = (c, x, y, w, h, r) => { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); };
  const shade = (hex, k) => { const n = parseInt(/^#([0-9a-f]{6})$/i.test(hex) ? hex.slice(1) : '22d3ee', 16); const f = (v) => Math.round(clamp(k >= 0 ? v + (255 - v) * k : v * (1 + k), 0, 255)); return 'rgb(' + f(n >> 16) + ',' + f((n >> 8) & 255) + ',' + f(n & 255) + ')'; };
  // how far a key is pushed down (0 up, 1 down) around its press time
  const push = (t, at) => { const d = t - at; if (d < 0 || d > 0.5) return 0; return d < 0.09 ? d / 0.09 : d < 0.3 ? 1 : 1 - (d - 0.3) / 0.2; };

  function key(c, x, y, letter, col, t, inT, at, label, done, labelDone) {
    const S = 190, depth = 26, enter = back((t - inT) / 0.55), p = push(t, at), age = t - at, pressed = age >= 0;
    if (t < inT) return;
    const drop = (1 - enter) * -260, bob = Math.sin(t * 2.4 + x * 0.01) * (pressed ? 0 : 5), down = p * (depth - 6), glow = pressed ? clamp(1 - age / 1.6, 0, 1) : 0;
    c.save(); c.translate(x, y + drop + bob); c.globalAlpha = clamp(enter * 1.6, 0, 1);
    // a soft shadow on the "table"
    c.fillStyle = 'rgba(0,0,0,.28)'; c.beginPath(); c.ellipse(0, S / 2 + depth + 28, S * 0.62 - down, 16, 0, 0, 7); c.fill();
    // a glow that follows the press
    if (glow > 0) { const g = c.createRadialGradient(0, 0, 10, 0, 0, S * 1.2); g.addColorStop(0, col + 'aa'); g.addColorStop(1, col + '00'); c.globalAlpha *= glow * 0.8; c.fillStyle = g; c.fillRect(-S * 1.3, -S * 1.3, S * 2.6, S * 2.6); c.globalAlpha = clamp(enter * 1.6, 0, 1); }
    // the key's body (the part that does not move) and the cap on top (this moves down)
    rr(c, -S / 2 - 6, -S / 2 + 12, S + 12, S + depth - 6, 34); c.fillStyle = shade(col, -0.62); c.fill();
    c.save(); c.translate(0, down);
    rr(c, -S / 2, -S / 2, S, S + depth - down, 30); c.fillStyle = shade(col, -0.35); c.fill();
    rr(c, -S / 2, -S / 2, S, S, 30); const gr = c.createLinearGradient(0, -S / 2, 0, S / 2); gr.addColorStop(0, shade(col, 0.55)); gr.addColorStop(0.5, shade(col, 0.1)); gr.addColorStop(1, shade(col, -0.12)); c.fillStyle = gr; c.fill();
    rr(c, -S / 2 + 10, -S / 2 + 8, S - 20, S * 0.42, 22); const sh = c.createLinearGradient(0, -S / 2, 0, 0); sh.addColorStop(0, 'rgba(255,255,255,.55)'); sh.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = sh; c.fill();
    c.fillStyle = shade(col, -0.7); c.font = '900 ' + (letter.length > 1 ? 84 : 122) + 'px "Segoe UI", system-ui, sans-serif'; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(letter, 0, 6);
    c.restore();
    // rings and sparks when the key lands
    if (pressed && age < 0.9) {
      for (let i = 0; i < 2; i++) { const a = age - i * 0.14; if (a < 0) continue; const k = out3(a / 0.7); c.globalAlpha = (1 - k) * 0.8; c.strokeStyle = col; c.lineWidth = 8 * (1 - k) + 1; rr(c, -S / 2 - k * 90, -S / 2 - k * 90 + 14, S + k * 180, S + k * 180, 30 + k * 60); c.stroke(); }
      for (let i = 0; i < 10; i++) { const an = i / 10 * 6.2832 + 0.3, k = out3(age / 0.8), r = 120 + (i % 3) * 36; c.globalAlpha = (1 - k) * 0.9; c.fillStyle = i % 2 ? '#ffffff' : col; c.beginPath(); c.arc(Math.cos(an) * r * k * 1.4, Math.sin(an) * r * k * 1.4 + 10, 7 * (1 - k) + 1, 0, 7); c.fill(); }
    }
    c.globalAlpha = 1;
    // the label chip under the key: changes to "done" after the press
    const lt = pressed ? t - at - 0.05 : t - inT - 0.35;
    if (lt > 0) {
      const pop = back(lt / 0.4), txt = pressed ? done : label; c.save(); c.translate(0, S / 2 + depth + 78); c.scale(pop, pop);
      c.font = '800 44px "Segoe UI", system-ui, sans-serif'; const w = c.measureText(txt).width + 70;
      rr(c, -w / 2, -34, w, 68, 34); c.fillStyle = pressed ? col : 'rgba(255,255,255,.14)'; c.fill(); c.lineWidth = 3; c.strokeStyle = pressed ? shade(col, 0.4) : 'rgba(255,255,255,.35)'; c.stroke();
      c.fillStyle = pressed ? shade(col, -0.75) : '#ffffff'; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(txt, 0, 3); c.restore();
    }
    c.restore();
  }

  // draws the whole thing centered on (0, 0), V.KEYS_W by V.KEYS_H big
  V.drawKeys = (c, clip, sz) => {
    const k = Object.assign(V.defaultKeys(), clip.keys || {}), t = Math.max(0, V._t || 0), end = Math.max(1, clip.dur), leave = clamp((t - (end - 0.45)) / 0.45, 0, 1);
    c.save(); c.translate(0, -30); if (leave > 0) { const s = 1 - leave * 0.25; c.scale(s, s); c.globalAlpha *= 1 - leave; }
    // the title on top: "Press  U  and  O"
    const tt = out3((t - 0.05) / 0.5);
    c.save(); c.globalAlpha *= tt; c.translate(0, -V.KEYS_H / 2 + 20 + (1 - tt) * -30); c.textAlign = 'center'; c.textBaseline = 'middle';
    c.font = '800 54px "Segoe UI", system-ui, sans-serif'; c.lineJoin = 'round'; c.lineWidth = 10; c.strokeStyle = 'rgba(0,0,0,.55)';
    const parts = [[k.title + '  ', '#ffffff'], [k.a, k.ca], ['  and  ', '#ffffff'], [k.b, k.cb]]; let tw = 0; parts.forEach((p) => { p[2] = c.measureText(p[0]).width; tw += p[2]; });
    let x = -tw / 2; c.textAlign = 'left'; parts.forEach((p) => { c.strokeText(p[0], x, 0); c.fillStyle = p[1]; c.fillText(p[0], x, 0); x += p[2]; });
    c.restore();
    key(c, -170, 40, k.a, k.ca, t, 0.15, k.t1, k.la, k.da);
    key(c, 170, 40, k.b, k.cb, t, 0.3, k.t2, k.lb, k.db);
    c.restore();
  };
})();
