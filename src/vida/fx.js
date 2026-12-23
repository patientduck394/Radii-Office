/* Vida Lite pop-up animations (the family of "press U and O"): keys, a like heart, a bell, a subscribe button, a countdown, a name tag and confetti.
   Every one is drawn live from its own time with the glossy MangoTube pop-up look, so none needs a file. Uncopyright, my own code. */
(function () {
  'use strict';
  const V = window.Vida, H = V._kh;
  if (!H) return;
  const { clamp, back, out3, rr, shade, push, jig, heart, star, FONT } = H;
  const LIME = '#80ff00', ORANGE = '#ff8000', YELLOW = '#ffff00';
  const R = (i, j) => { const s = Math.sin(i * 127.1 + j * 311.7) * 43758.5453; return s - Math.floor(s); };

  V.addIcons({
    heart: '<path d="M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.4 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10z"/>',
    bell: '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0"/>',
    sub: '<rect x="3" y="7" width="18" height="10" rx="5"/><path d="M9 12h6"/>',
    count: '<circle cx="12" cy="12" r="8.5"/><path d="M10 9.5 12.3 8v8"/>',
    nametag: '<rect x="3" y="8" width="18" height="9" rx="4.5"/><circle cx="8" cy="12.5" r="1.8"/><path d="M12.5 11.5h5M12.5 14h3"/>',
    confetti: '<path d="m4 20 4-11 7 7z"/><path d="M13 5v2M18 8l-1.4 1.2M19 13h2M10.5 3.5l.5 1.5"/>'
  });

  // ---- the shared pieces ----
  // the pop out: swells a little, then bursts. returns where it is.
  const outOf = (t, at) => { const ex = clamp((t - at) / 0.4, 0, 1), popped = ex >= 0.6; return { ex, popped, pb: clamp((ex - 0.6) / 0.4, 0, 1), s: ex <= 0 ? 1 : popped ? 0.0001 : 1 + 0.2 * out3(ex / 0.6) + Math.sin(ex * 40) * 0.015 }; };
  const burst = (c, rad, col, pb, seed, n) => {
    if (pb <= 0 || pb >= 1) return;
    c.save(); c.globalAlpha = 1; c.strokeStyle = col; c.lineWidth = 12 * (1 - pb) + 1; c.beginPath(); c.arc(0, 0, rad + out3(pb) * 70, 0, 7); c.stroke();
    for (let i = 0; i < (n || 12); i++) { const an = i / (n || 12) * 6.2832 + seed, r = rad + out3(pb) * (60 + (i % 3) * 34); c.fillStyle = [YELLOW, '#ffffff', col][i % 3]; c.beginPath(); c.arc(Math.cos(an) * r, Math.sin(an) * r, 11 * (1 - pb) + 1.5, 0, 7); c.fill(); }
    c.restore();
  };
  const glossDisc = (c, r, col) => {
    c.shadowColor = 'rgba(0,0,0,.5)'; c.shadowBlur = 30; c.shadowOffsetY = 8;
    const gr = c.createRadialGradient(-r * 0.2, -r * 0.25, 4, 0, 0, r * 1.24); gr.addColorStop(0, YELLOW); gr.addColorStop(0.7, col); gr.addColorStop(1, shade(col, -0.15));
    c.fillStyle = gr; c.beginPath(); c.arc(0, 0, r, 0, 7); c.fill(); c.shadowColor = 'transparent';
    c.lineWidth = 3; c.strokeStyle = 'rgba(255,255,255,.35)'; c.beginPath(); c.arc(0, 0, r - 5, 0, 7); c.stroke();
  };
  const glassPill = (c, txt, y, col, active, sc, fs) => {
    c.save(); c.translate(0, y); c.scale(sc, sc); c.font = '700 ' + fs + 'px ' + FONT; const w = c.measureText(txt).width + 64, h = fs * 1.7;
    rr(c, -w / 2, -h / 2, w, h, h / 2); c.fillStyle = 'rgba(16,14,8,.8)'; c.fill(); c.lineWidth = 3; c.strokeStyle = active ? col : 'rgba(255,255,0,.35)'; c.stroke();
    c.fillStyle = active ? col : '#ffffff'; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(txt, 0, 3); c.restore();
  };
  const titlePill = (c, t, end, parts) => {
    const tt = out3((t - 0.05) / 0.4), tl = clamp((t - (end - 0.3)) / 0.3, 0, 1);
    if (tl >= 0.5 || tt <= 0) return;
    c.save(); c.globalAlpha *= tt; c.translate(0, -V.KEYS_H / 2 + 24 - (1 - tt) * 24); c.scale(1 + 0.12 * out3(tl / 0.5), 1 + 0.12 * out3(tl / 0.5)); c.textBaseline = 'middle'; c.font = '700 48px ' + FONT;
    let tw = 0; parts.forEach((q) => { q[2] = c.measureText(q[0]).width; tw += q[2]; });
    rr(c, -tw / 2 - 36, -40, tw + 72, 80, 40); c.fillStyle = 'rgba(16,14,8,.8)'; c.fill(); c.lineWidth = 3; c.strokeStyle = 'rgba(255,255,0,.35)'; c.stroke();
    let x = -tw / 2; c.textAlign = 'left'; parts.forEach((q) => { c.fillStyle = q[1]; c.fillText(q[0], x, 3); x += q[2]; }); c.restore();
  };

  // ---- the icons that go inside a disc (dark, like the player's symbols) ----
  const bellPath = (c, s) => { c.beginPath(); c.moveTo(-s, s * 0.55); c.bezierCurveTo(-s * 0.9, s * 0.5, -s * 0.7, s * 0.1, -s * 0.7, -s * 0.2); c.bezierCurveTo(-s * 0.7, -s * 0.75, -s * 0.35, -s * 0.95, 0, -s * 0.95); c.bezierCurveTo(s * 0.35, -s * 0.95, s * 0.7, -s * 0.75, s * 0.7, -s * 0.2); c.bezierCurveTo(s * 0.7, s * 0.1, s * 0.9, s * 0.5, s, s * 0.55); c.closePath(); c.fill(); c.beginPath(); c.arc(0, s * 0.78, s * 0.22, 0, 7); c.fill(); c.beginPath(); c.arc(0, -s * 1.02, s * 0.12, 0, 7); c.fill(); };
  const ICON = {
    letter: (c, r, st, o) => { c.font = '900 ' + (o.text.length > 1 ? r * 0.84 : r * 1.24) + 'px ' + FONT; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(o.text, 0, r * 0.06 + st.p * 3); },
    heart: (c, r, st) => { const z = 1 + (st.pressed ? 0.28 * jig(st.age, 13, 5) : 0); c.save(); c.scale(z, z); c.translate(0, -r * 0.05); heart(c, r * 0.5); c.restore(); },
    bell: (c, r, st) => { c.save(); c.translate(0, -r * 0.5); c.rotate(st.pressed ? 0.55 * jig(st.age, 16, 3.2) : Math.sin(st.t * 2) * 0.04); c.translate(0, r * 0.5); c.translate(0, -r * 0.02); bellPath(c, r * 0.46); c.restore(); }
  };

  // a glossy round pop-up. o: x, y, r, col, t, inAt, pressAt, outAt, icon, text, label, done, side, shape, fs
  function bubble(c, o) {
    const t = o.t, lt0 = t - o.inAt; if (lt0 < 0) return;
    const at = o.pressAt == null ? 1e9 : o.pressAt, pressed = t >= at, age = t - at, od = outOf(t, o.outAt), r = o.r, side = o.side || 0;
    const enter = clamp(lt0 / 0.25, 0, 1), popIn = od.ex > 0 ? od.s : 0.55 + 0.45 * back(enter), p = push(t, at), squish = 1 - 0.13 * p + (pressed && age > 0.3 ? 0.06 * jig(age - 0.3, 15, 6) : 0);
    c.save(); c.translate(o.x, o.y + (od.popped ? 0 : Math.sin(t * 2 + side * 2) * 5)); c.rotate(side * 0.03 + Math.sin(t * 1.5 + side) * 0.015);
    if (!od.popped) {
      c.globalAlpha = clamp(lt0 / 0.15, 0, 1);
      if (pressed) for (let i = 0; i < 2; i++) { const a = age - i * 0.16; if (a < 0 || a > 0.75) continue; const k = out3(a / 0.75); c.save(); c.globalAlpha *= (1 - k) * 0.85; c.strokeStyle = o.col; c.lineWidth = 16 * (1 - k) + 2; c.beginPath(); c.arc(0, 0, r + 6 + k * 92, 0, 7); c.stroke(); c.restore(); }
      const glow = pressed ? clamp(1 - age / 1.4, 0, 1) : 0;
      if (glow > 0) { const g = c.createRadialGradient(0, 0, r / 1.5, 0, 0, r * 2.2); g.addColorStop(0, o.col + '88'); g.addColorStop(1, o.col + '00'); c.save(); c.globalAlpha *= glow * 0.7; c.fillStyle = g; c.fillRect(-r * 2.4, -r * 2.4, r * 4.8, r * 4.8); c.restore(); }
      c.save(); c.scale(popIn * squish, popIn * squish); glossDisc(c, r, o.col); c.fillStyle = shade(o.col, -0.82); o.icon(c, r, { p, age, pressed, t }, o); c.restore();
      if (o.shape && pressed && age < 1.4) for (let i = 0; i < 8; i++) { const k = clamp((age - i * 0.04) / 1.1, 0, 1); if (k <= 0 || k >= 1) continue; const dx = (i - 3.5) * 28 + Math.sin(k * 6 + i) * 18, dy = -r * 0.4 - out3(k) * (85 + (i % 3) * 28), q = 11 + (i % 3) * 4;
        c.save(); c.globalAlpha = (1 - k * k) * 0.95; c.translate(dx, dy); c.rotate(Math.sin(k * 5 + i) * 0.5); const z = 0.4 + back(k * 2) * 0.6; c.scale(z, z); c.fillStyle = [YELLOW, '#ffffff', o.col][i % 3]; if (o.shape === 'heart') heart(c, q); else star(c, q * 1.2); c.restore(); }
      const lt = o.label ? (pressed ? age - 0.05 : lt0 - 0.4) : -1;
      if (lt > 0) glassPill(c, pressed ? o.done : o.label, r + 62, o.col, pressed, clamp(back(lt / 0.4), 0, 1.3) * (1 + (pressed ? 0.12 * jig(lt, 14, 6) : 0)) * od.s, o.fs || 40);
    }
    burst(c, r * 1.2, o.col, od.pb, side, 12);
    c.restore();
  }

  const defs = {};
  const add = (id, name, dur, def, fields, draw) => { defs[id] = { name, dur, def, f: fields, draw }; };

  add('one', 'Press a key', 3.8, { title: 'Press', a: 'L', la: 'Like', da: 'Liked!', ca: LIME, t1: 1.3 },
    [['title', 'Top words'], ['a', 'Key'], ['la', 'Its label'], ['da', 'After the press'], ['ca', 'Its color', 'c'], ['t1', 'Pressed at (s)', 'n']],
    (c, k, t, end) => {
      titlePill(c, t, end, [[k.title + '  ', '#ffffff'], [k.a, k.ca]]);
      bubble(c, { x: 0, y: 40, r: 95, col: k.ca, t, inAt: 0.15, pressAt: k.t1, outAt: end - 0.7, icon: ICON.letter, text: k.a, label: k.la, done: k.da, side: -1, shape: 'heart' });
    });

  add('three', 'Press three keys', 5.4, { title: 'Press', a: 'U', b: 'I', c: 'O', la: 'Like', lb: 'Comment', lc: 'Subscribe', da: 'Liked!', db: 'Commented!', dc: 'Subscribed!', ca: LIME, cb: YELLOW, cc: ORANGE, t1: 1.3, t2: 2, t3: 2.7 },
    [['title', 'Top words'], ['a', 'First key'], ['la', 'Its label'], ['da', 'After the press'], ['ca', 'Its color', 'c'], ['t1', 'Pressed at (s)', 'n'], ['b', 'Second key'], ['lb', 'Its label'], ['db', 'After the press'], ['cb', 'Its color', 'c'], ['t2', 'Pressed at (s)', 'n'], ['c', 'Third key'], ['lc', 'Its label'], ['dc', 'After the press'], ['cc', 'Its color', 'c'], ['t3', 'Pressed at (s)', 'n']],
    (c, k, t, end) => {
      titlePill(c, t, end, [[k.title + '  ', '#ffffff'], [k.a, k.ca], [' ', '#ffffff'], [k.b, k.cb], [' ', '#ffffff'], [k.c, k.cc]]);
      [['a', -290, -1, 'heart', 0.15, 0.6], ['b', 0, 0, 'star', 0.3, 0.5], ['c', 290, 1, 'star', 0.45, 0.4]].forEach((q, i) => {
        const n = q[0], cap = n === 'a' ? 'ca' : n === 'b' ? 'cb' : 'cc', lab = 'l' + n, dn = 'd' + n, tm = 't' + (i + 1);
        bubble(c, { x: q[1], y: 40, r: 78, col: k[cap], t, inAt: q[4], pressAt: k[tm], outAt: end - q[5] - 0.1, icon: ICON.letter, text: k[n], label: k[lab], done: k[dn], side: q[2], shape: q[3], fs: 32 });
      });
    });

  add('heart', 'Like heart', 3.6, { label: 'Like', done: 'Liked!', ca: ORANGE, t1: 1.2 },
    [['label', 'Label'], ['done', 'After the press'], ['ca', 'Color', 'c'], ['t1', 'Pressed at (s)', 'n']],
    (c, k, t, end) => bubble(c, { x: 0, y: 10, r: 105, col: k.ca, t, inAt: 0.1, pressAt: k.t1, outAt: end - 0.7, icon: ICON.heart, label: k.label, done: k.done, shape: 'heart' }));

  add('bell', 'Notification bell', 3.8, { label: 'Turn on notifications', done: 'Notifications on!', ca: YELLOW, t1: 1.3 },
    [['label', 'Label'], ['done', 'After the press'], ['ca', 'Color', 'c'], ['t1', 'Pressed at (s)', 'n']],
    (c, k, t, end) => bubble(c, { x: 0, y: 10, r: 105, col: k.ca, t, inAt: 0.1, pressAt: k.t1, outAt: end - 0.7, icon: ICON.bell, label: k.label, done: k.done, shape: 'star', fs: 36 }));

  add('count', 'Countdown', 4.4, { a: '3', b: '2', c: '1', d: 'GO!', ca: ORANGE, cb: YELLOW, cc: LIME },
    [['a', 'First'], ['b', 'Second'], ['c', 'Third'], ['d', 'Last'], ['ca', 'First color', 'c'], ['cb', 'Second color', 'c'], ['cc', 'Third color', 'c']],
    (c, k, t, end) => {
      const cols = [k.ca, k.cb, k.cc, k.ca], txt = [k.a, k.b, k.c, k.d];
      for (let i = 0; i < 4; i++) { const inAt = 0.15 + i * 0.85, last = i === 3; bubble(c, { x: 0, y: 10, r: 120, col: cols[i], t, inAt, pressAt: last ? inAt + 0.4 : inAt + 0.1, outAt: last ? end - 0.7 : inAt + 0.45, icon: ICON.letter, text: txt[i], side: i % 2 ? 1 : -1, shape: last ? 'star' : null }); }
    });

  add('sub', 'Subscribe button', 4.2, { text: 'Subscribe', done: 'Subscribed', ca: ORANGE, cb: LIME, t1: 1.5 },
    [['text', 'Button words'], ['done', 'After the click'], ['ca', 'Button color', 'c'], ['cb', 'Color after', 'c'], ['t1', 'Clicked at (s)', 'n']],
    (c, k, t, end) => {
      const lt0 = t - 0.1; if (lt0 < 0) return;
      const od = outOf(t, end - 0.7), at = k.t1, clicked = t >= at, age = t - at, enter = clamp(lt0 / 0.3, 0, 1), col = clicked ? k.cb : k.ca;
      const W = 400, Hh = 112, sq = 1 - 0.1 * push(t, at) + (clicked && age > 0.3 ? 0.05 * jig(age - 0.3, 15, 6) : 0), sc = (od.ex > 0 ? od.s : 0.6 + 0.4 * back(enter)) * sq;
      c.save(); c.translate(0, 40 + (od.popped ? 0 : Math.sin(t * 2) * 5));
      if (!od.popped) {
        c.save(); c.globalAlpha = clamp(lt0 / 0.15, 0, 1);
        if (clicked) for (let i = 0; i < 2; i++) { const a = age - i * 0.16; if (a < 0 || a > 0.75) continue; const q = out3(a / 0.75); c.save(); c.globalAlpha *= (1 - q) * 0.85; c.strokeStyle = col; c.lineWidth = 14 * (1 - q) + 2; rr(c, -W / 2 - q * 60, -Hh / 2 - q * 60, W + q * 120, Hh + q * 120, Hh / 2 + q * 60); c.stroke(); c.restore(); }
        c.scale(sc, sc); c.shadowColor = 'rgba(0,0,0,.5)'; c.shadowBlur = 30; c.shadowOffsetY = 8;
        const g = c.createLinearGradient(0, -Hh / 2, 0, Hh / 2); g.addColorStop(0, YELLOW); g.addColorStop(0.45, col); g.addColorStop(1, shade(col, -0.15));
        rr(c, -W / 2, -Hh / 2, W, Hh, Hh / 2); c.fillStyle = g; c.fill(); c.shadowColor = 'transparent'; c.lineWidth = 3; c.strokeStyle = 'rgba(255,255,255,.4)'; rr(c, -W / 2 + 5, -Hh / 2 + 5, W - 10, Hh - 10, Hh / 2 - 5); c.stroke();
        c.fillStyle = shade(col, -0.82); c.font = '900 52px ' + FONT; c.textAlign = 'center'; c.textBaseline = 'middle';
        const word = clicked ? k.done : k.text, wd = c.measureText(word).width, off = clicked ? 24 : 0; c.fillText(word, off, 5);
        if (clicked) { const ck = clamp(age / 0.3, 0, 1) * (1 + 0.2 * jig(age - 0.3, 14, 6)); c.save(); c.translate(-wd / 2 - 8, 4); c.scale(ck, ck); c.lineWidth = 9; c.lineCap = 'round'; c.lineJoin = 'round'; c.strokeStyle = shade(col, -0.82); c.beginPath(); c.moveTo(-17, 2); c.lineTo(-5, 14); c.lineTo(17, -12); c.stroke(); c.restore(); }
        c.restore();
        // the pointer glides in and presses
        const m = out3(clamp((t - 0.5) / Math.max(0.2, at - 0.7), 0, 1)), px = 250 * (1 - m) + 70, py = 170 * (1 - m) + 22 + push(t, at) * 6, pa = clamp((t - 0.5) / 0.2, 0, 1) * (1 - clamp((t - at - 0.9) / 0.3, 0, 1));
        if (pa > 0 && od.ex === 0) { c.save(); c.globalAlpha = pa; c.translate(px, py); c.rotate(-0.1); c.scale(1 - 0.08 * push(t, at), 1 - 0.08 * push(t, at)); c.shadowColor = 'rgba(0,0,0,.45)'; c.shadowBlur = 10; c.shadowOffsetY = 4; c.beginPath(); c.moveTo(0, 0); c.lineTo(0, 54); c.lineTo(14, 41); c.lineTo(26, 66); c.lineTo(38, 60); c.lineTo(26, 36); c.lineTo(44, 34); c.closePath(); c.fillStyle = '#ffffff'; c.fill(); c.shadowColor = 'transparent'; c.lineWidth = 4; c.lineJoin = 'round'; c.strokeStyle = '#241000'; c.stroke(); c.restore(); }
        // little stars after the click
        if (clicked && age < 1.3) for (let i = 0; i < 7; i++) { const q = clamp((age - i * 0.04) / 1, 0, 1); if (q <= 0 || q >= 1) continue; c.save(); c.globalAlpha = (1 - q * q) * 0.95; c.translate((i - 3) * 52 + Math.sin(q * 6 + i) * 14, -Hh / 2 - 10 - out3(q) * (70 + (i % 3) * 26)); c.rotate(q * 3 + i); const z = 0.4 + back(q * 2) * 0.6; c.scale(z, z); c.fillStyle = [YELLOW, '#ffffff', col][i % 3]; star(c, 13); c.restore(); }
      }
      c.save(); c.scale(1, 1); burst(c, 210, col, od.pb, 0.4, 14); c.restore();
      c.restore();
    });

  add('name', 'Name tag', 4, { text: 'Your Name', sub: 'Your title or channel', ca: LIME, cb: ORANGE },
    [['text', 'Name'], ['sub', 'Small line'], ['ca', 'Disc color', 'c'], ['cb', 'Line color', 'c']],
    (c, k, t, end) => {
      const lt0 = t - 0.1; if (lt0 < 0) return;
      const od = outOf(t, end - 0.7), e = clamp(lt0 / 0.55, 0, 1), sl = back(e);
      c.save(); c.font = '900 50px ' + FONT; const nw = c.measureText(k.text).width; c.font = '700 28px ' + FONT; const sw = c.measureText(k.sub).width; const W = Math.max(nw, sw) + 170, Hh = 120; c.restore();
      c.save(); c.translate(0, 120);
      if (!od.popped) {
        c.save(); c.translate((1 - sl) * -520, 0); c.globalAlpha = clamp(lt0 / 0.2, 0, 1); c.scale(od.s, od.s);
        c.shadowColor = 'rgba(0,0,0,.5)'; c.shadowBlur = 28; c.shadowOffsetY = 8; rr(c, -W / 2, -Hh / 2, W, Hh, Hh / 2); c.fillStyle = 'rgba(16,14,8,.86)'; c.fill(); c.shadowColor = 'transparent'; c.lineWidth = 3; c.strokeStyle = k.ca; c.stroke();
        c.save(); c.translate(-W / 2 + Hh / 2, 0); c.scale(0.8, 0.8); glossDisc(c, 48, k.ca); c.fillStyle = shade(k.ca, -0.82); c.font = '900 56px ' + FONT; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText((k.text.trim()[0] || '?').toUpperCase(), 0, 4); c.restore();
        c.textAlign = 'left'; c.textBaseline = 'middle'; c.fillStyle = '#ffffff'; c.font = '900 50px ' + FONT; c.fillText(k.text, -W / 2 + Hh + 4, -16); c.fillStyle = k.cb; c.font = '700 28px ' + FONT; c.fillText(k.sub, -W / 2 + Hh + 4, 28);
        c.restore();
      }
      burst(c, Math.min(W / 2, 260), k.ca, od.pb, 0.8, 16);
      c.restore();
    });

  add('confetti', 'Confetti', 3.8, { text: 'Thank you!', ca: LIME, cb: ORANGE, t1: 0.6 },
    [['text', 'Words'], ['ca', 'Main color', 'c'], ['cb', 'Second color', 'c'], ['t1', 'Bursts at (s)', 'n']],
    (c, k, t, end) => {
      const cols = [k.ca, k.cb, YELLOW, '#ffffff'], tt = t - k.t1;
      if (tt > 0) for (let i = 0; i < 70; i++) {
        const life = 1.7 + R(i, 3) * 0.7; if (tt > life) continue;
        const an = -Math.PI / 2 + (R(i, 2) - 0.5) * 2.5, v = 380 + R(i, 1) * 560, x = Math.cos(an) * v * tt, y = 30 + Math.sin(an) * v * tt + 0.5 * 1500 * tt * tt, sc = clamp((life - tt) / 0.3, 0, 1) * Math.min(1, tt * 12);
        c.save(); c.translate(x, y); c.rotate(R(i, 4) * 6 + tt * (3 + R(i, 5) * 6)); c.scale(sc, sc * (0.4 + 0.6 * Math.abs(Math.cos(tt * 7 + i)))); c.fillStyle = cols[i % 4];
        const sh = i % 3; if (sh === 0) { c.fillRect(-9, -5, 18, 10); } else if (sh === 1) { c.beginPath(); c.arc(0, 0, 7, 0, 7); c.fill(); } else star(c, 11); c.restore();
      }
      const od = outOf(t, end - 0.7), lt = t - k.t1 + 0.1;
      c.save(); c.translate(0, 30);
      if (!od.popped && lt > 0) glassPill(c, k.text, 0, k.ca, true, clamp(back(lt / 0.4), 0, 1.3) * (1 + 0.1 * jig(lt, 14, 6)) * od.s, 64);
      burst(c, 200, k.ca, od.pb, 0.3, 14); c.restore();
    });

  V.POPS = defs;
  V.defaultPop = (kind) => Object.assign({ kind: kind }, JSON.parse(JSON.stringify((defs[kind] || defs.one).def)));
  V.drawPop = (c, clip, sz) => {
    const p = clip.pop || {}, d = defs[p.kind] || defs.one, k = Object.assign({}, d.def, p), t = Math.max(0, V._t || 0), end = Math.max(1, clip.dur);
    c.save(); c.translate(0, -30); d.draw(c, k, t, end); c.restore();
  };
})();
