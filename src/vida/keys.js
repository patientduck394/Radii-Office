/* Vida keycaps: the "press U and O" animation (Like and Subscribe on MangoTube). A clip of type 'keys' is drawn live from its own time, so it never needs a file.
   Works in Vida and Vida Lite. Uncopyright, my own code. */
(function () {
  'use strict';
  const V = window.Vida;
  V.defaultKeys = () => ({ title: 'Press', a: 'U', b: 'O', la: 'Like', lb: 'Subscribe', da: 'Liked!', db: 'Subscribed!', ca: '#80ff00', cb: '#ff8000', t1: 1.3, t2: 2.1 });
  V.KEYS_W = 920; V.KEYS_H = 440;
  const clamp = (x, a, b) => Math.max(a, Math.min(b, x)), E = () => V.EASE || {};
  const back = (t) => { t = clamp(t, 0, 1); const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(t - 1, 3) + c1 * Math.pow(t - 1, 2); };
  const out3 = (t) => 1 - Math.pow(1 - clamp(t, 0, 1), 3);
  const rr = (c, x, y, w, h, r) => { c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); };
  const shade = (hex, k) => { const n = parseInt(/^#([0-9a-f]{6})$/i.test(hex) ? hex.slice(1) : '22d3ee', 16); const f = (v) => Math.round(clamp(k >= 0 ? v + (255 - v) * k : v * (1 + k), 0, 255)); return 'rgb(' + f(n >> 16) + ',' + f((n >> 8) & 255) + ',' + f(n & 255) + ')'; };
  // how far a key is pushed down (0 up, 1 down) around its press time
  const push = (t, at) => { const d = t - at; if (d < 0 || d > 0.5) return 0; return d < 0.09 ? d / 0.09 : d < 0.3 ? 1 : 1 - (d - 0.3) / 0.2; };

  // a damped wobble: starts at 1, swings around 0 and settles (like jelly)
  const jig = (x, f, d) => (x < 0 ? 0 : Math.exp(-d * x) * Math.cos(f * x));
  const heart = (c, r) => { c.beginPath(); c.moveTo(0, r * 0.9); c.bezierCurveTo(-r * 1.6, -r * 0.2, -r * 0.7, -r * 1.3, 0, -r * 0.45); c.bezierCurveTo(r * 0.7, -r * 1.3, r * 1.6, -r * 0.2, 0, r * 0.9); c.fill(); };
  const star = (c, r) => { c.beginPath(); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4, q = i % 2 ? r * 0.38 : r; c.lineTo(Math.sin(a) * q, -Math.cos(a) * q); } c.closePath(); c.fill(); };
  const FONT = '"Arial Rounded MT Bold", "Nunito", ui-rounded, "Hiragino Maru Gothic ProN", "Segoe UI", system-ui, sans-serif';

  // like the big round pop-ups in the MangoTube player (pause, skip): a glossy disc with a yellow highlight, a dark symbol, and a ring that spreads out and fades
  function key(c, x, y, letter, col, t, inT, at, label, done, side, shape, outAt) {
    const D = 190, lt0 = t - inT;
    if (lt0 < 0) return;
    const pressed = t >= at, age = t - at, enter = clamp(lt0 / 0.25, 0, 1);
    // pops in from 55% size with a little overshoot (the player's burst), then floats softly
    // the way out is a POP like a bubble: it swells for a moment, then bursts into a ring and droplets (nothing fades)
    const ex = clamp((t - outAt) / 0.4, 0, 1), popped = ex >= 0.6, pb = clamp((ex - 0.6) / 0.4, 0, 1), outS = ex <= 0 ? 1 : popped ? 0.0001 : 1 + 0.2 * out3(ex / 0.6) + Math.sin(ex * 40) * 0.015, outA = popped ? 0 : 1;
    const popIn = ex > 0 ? outS : 0.55 + 0.45 * back(enter);
    const p = push(t, at), squish = 1 - 0.13 * p + (pressed && age > 0.3 ? 0.06 * jig(age - 0.3, 15, 6) : 0);
    const sc = popIn * squish, bob = Math.sin(t * 2 + side * 2) * 5, glow = pressed ? clamp(1 - age / 1.4, 0, 1) : 0;
    c.save(); c.translate(x, y + bob); c.rotate(side * 0.03 + Math.sin(t * 1.5 + side) * 0.015); c.globalAlpha = clamp(lt0 / 0.15, 0, 1) * outA;
    // rings that spread out and fade (the player's box-shadow pulse, two of them)
    if (pressed) for (let i = 0; i < 2; i++) { const a = age - i * 0.16; if (a < 0 || a > 0.75) continue; const k = out3(a / 0.75); c.save(); c.globalAlpha *= (1 - k) * 0.85; c.strokeStyle = col; c.lineWidth = 16 * (1 - k) + 2; c.beginPath(); c.arc(0, 0, D / 2 + 6 + k * 92, 0, 7); c.stroke(); c.restore(); }
    if (glow > 0) { const g = c.createRadialGradient(0, 0, D / 3, 0, 0, D * 1.1); g.addColorStop(0, col + '88'); g.addColorStop(1, col + '00'); c.save(); c.globalAlpha *= glow * 0.7; c.fillStyle = g; c.fillRect(-D * 1.2, -D * 1.2, D * 2.4, D * 2.4); c.restore(); }
    c.save(); c.scale(sc, sc);
    c.shadowColor = 'rgba(0,0,0,.5)'; c.shadowBlur = 30; c.shadowOffsetY = 8;
    const gr = c.createRadialGradient(-D * 0.2, -D * 0.25, 4, 0, 0, D * 0.62); gr.addColorStop(0, '#ffff00'); gr.addColorStop(0.7, col); gr.addColorStop(1, shade(col, -0.15));
    c.fillStyle = gr; c.beginPath(); c.arc(0, 0, D / 2, 0, 7); c.fill(); c.shadowColor = 'transparent';
    c.lineWidth = 3; c.strokeStyle = 'rgba(255,255,255,.35)'; c.beginPath(); c.arc(0, 0, D / 2 - 5, 0, 7); c.stroke();
    c.fillStyle = shade(col, -0.82); c.font = '900 ' + (letter.length > 1 ? 80 : 118) + 'px ' + FONT; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(letter, 0, 6 + p * 3);
    c.restore();
    // little hearts (like) or stars (subscribe) rise from the disc
    if (pressed && age < 1.4) for (let i = 0; i < 8; i++) { const k = clamp((age - i * 0.04) / 1.1, 0, 1); if (k <= 0 || k >= 1) continue; const dx = (i - 3.5) * 28 + Math.sin(k * 6 + i) * 18, dy = -D * 0.4 - out3(k) * (85 + (i % 3) * 28), r = 11 + (i % 3) * 4;
      c.save(); c.globalAlpha = (1 - k * k) * 0.95; c.translate(dx, dy); c.rotate(Math.sin(k * 5 + i) * 0.5); const z = 0.4 + back(k * 2) * 0.6; c.scale(z, z); c.fillStyle = ['#ffff00', '#ffffff', col][i % 3]; if (shape === 'heart') heart(c, r); else star(c, r * 1.2); c.restore(); }
    // the label sits in a dark glass pill like the player's little messages, and lights up after the press
    const lt = pressed ? age - 0.05 : lt0 - 0.4;
    if (lt > 0) {
      const pop = clamp(back(lt / 0.4), 0, 1.3) * (1 + (pressed ? 0.12 * jig(lt, 14, 6) : 0)) * outS, txt = pressed ? done : label;
      c.save(); c.translate(0, D / 2 + 62); c.scale(pop, pop); c.font = '700 40px ' + FONT; const w = c.measureText(txt).width + 64;
      rr(c, -w / 2, -34, w, 68, 34); c.fillStyle = 'rgba(16,14,8,.8)'; c.fill(); c.lineWidth = 3; c.strokeStyle = pressed ? col : 'rgba(255,255,0,.35)'; c.stroke();
      c.fillStyle = pressed ? col : '#ffffff'; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(txt, 0, 3); c.restore();
    }
    if (popped && pb < 1) {   // the burst: a thin ring and little drops flying out, then gone
      c.globalAlpha = 1; c.strokeStyle = col; c.lineWidth = 12 * (1 - pb) + 1; c.beginPath(); c.arc(0, 0, D / 2 * 1.2 + out3(pb) * 70, 0, 7); c.stroke();
      for (let i = 0; i < 12; i++) { const an = i / 12 * 6.2832 + side, r = D / 2 * 1.2 + out3(pb) * (60 + (i % 3) * 34); c.fillStyle = ['#ffff00', '#ffffff', col][i % 3]; c.beginPath(); c.arc(Math.cos(an) * r, Math.sin(an) * r, 11 * (1 - pb) + 1.5, 0, 7); c.fill(); }
      const lp = pb; for (let i = 0; i < 6; i++) { const an = i / 6 * 6.2832 + 0.5, r = 70 + out3(lp) * 46; c.fillStyle = col; c.beginPath(); c.arc(Math.cos(an) * r * 1.3, D / 2 + 62 + Math.sin(an) * r * 0.5, 7 * (1 - lp) + 1, 0, 7); c.fill(); }
    }
    c.restore();
  }

  V._kh = { clamp, back, out3, rr, shade, push, jig, heart, star, FONT };

  // draws the whole thing centered on (0, 0), V.KEYS_W by V.KEYS_H big
  V.drawKeys = (c, clip, sz) => {
    const k = Object.assign(V.defaultKeys(), clip.keys || {}), t = Math.max(0, V._t || 0), end = Math.max(1, clip.dur);
    c.save(); c.translate(0, -30);
    // the title on top, in a dark glass pill: "Press  U  and  O"
    const tt = out3((t - 0.05) / 0.4);
    const tl = clamp((t - (end - 0.3)) / 0.3, 0, 1), tgone = tl >= 0.5;   // the title swells a little, then pops away
    c.save(); c.globalAlpha *= tgone ? 0 : tt; c.translate(0, -V.KEYS_H / 2 + 24 + (1 - tt) * -24); c.scale(1 + 0.12 * out3(tl / 0.5), 1 + 0.12 * out3(tl / 0.5)); c.textBaseline = 'middle'; c.font = '700 48px ' + FONT;
    const parts = [[k.title + '  ', '#ffffff'], [k.a, k.ca], ['  and  ', '#ffffff'], [k.b, k.cb]]; let tw = 0; parts.forEach((p) => { p[2] = c.measureText(p[0]).width; tw += p[2]; });
    rr(c, -tw / 2 - 36, -40, tw + 72, 80, 40); c.fillStyle = 'rgba(16,14,8,.8)'; c.fill(); c.lineWidth = 3; c.strokeStyle = 'rgba(255,255,0,.35)'; c.stroke();
    let x = -tw / 2; c.textAlign = 'left'; parts.forEach((p) => { c.fillStyle = p[1]; c.fillText(p[0], x, 3); x += p[2]; });
    c.restore();
    key(c, -170, 40, k.a, k.ca, t, 0.15, k.t1, k.la, k.da, -1, 'heart', end - 0.7);
    key(c, 170, 40, k.b, k.cb, t, 0.3, k.t2, k.lb, k.db, 1, 'star', end - 0.6);
    c.restore();
  };
})();
