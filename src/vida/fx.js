/* Vida, part 3: effects. A clip can carry a stack of effects (clip.fxs), applied in order to a picture of the clip, then drawn onto the frame.
   Raster effects change that picture (Chroma Key, Cutout, Glitch, Pixelate...). Two effects draw last: Shake moves the clip, and Explosion breaks it into pieces that fly out.
   fxDraw(c, clip, st, sz, paint, list) is called from the compositor (render.js) with the clip's own transform already on c. */
(() => {
  'use strict';
  const V = window.Vida, clamp = V.clamp;
  const hexRgb = (h) => { const n = parseInt(String(h).replace('#', '').padEnd(6, '0').slice(0, 6), 16); return [(n >> 16) & 255, (n >> 8) & 255, n & 255]; };
  const rand = (a, b) => { let t = (a * 374761393 + b * 668265263) | 0; t = Math.imul(t ^ (t >>> 13), 1274126177); return (((t ^ (t >>> 16)) >>> 0) % 100000) / 100000; };   // the same random number for the same two inputs

  // icons for the effect tiles (24 grid, stroked)
  Object.assign(V.ICONS, {
    fx_boom: '<path d="M12 3l1.6 4.4L18 5.5l-1.6 4.4L21 11l-4.2 1.8L19 17l-4.5-1.6L12 21l-1.5-5.6L6 17l2.2-4.2L3 11l4.6-1.1L6 5.5l4.4 1.9z"/>',
    fx_cut: '<path d="M4 8c3-5 12-5 16 0s0 11-8 11S1 13 4 8z" stroke-dasharray="3 2.4"/><circle cx="12" cy="12" r="2"/>',
    fx_key: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 14l5-5 6 7 3-3 4 4" />',
    fx_glitch: '<path d="M3 7h12M9 12h12M3 17h10"/><path d="M17 5v4M6 15v4"/>',
    fx_rgb: '<circle cx="9" cy="10" r="5"/><circle cx="15" cy="10" r="5"/><circle cx="12" cy="15" r="5"/>',
    fx_pix: '<rect x="4" y="4" width="7" height="7"/><rect x="13" y="4" width="7" height="7"/><rect x="4" y="13" width="7" height="7"/><rect x="13" y="13" width="7" height="7"/>',
    fx_glow: '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>',
    fx_vig: '<rect x="3" y="4" width="18" height="16" rx="8"/><rect x="8" y="9" width="8" height="6" rx="3"/>',
    fx_grain: '<circle cx="6" cy="7" r="1"/><circle cx="12" cy="5" r="1"/><circle cx="18" cy="8" r="1"/><circle cx="9" cy="12" r="1"/><circle cx="15" cy="13" r="1"/><circle cx="5" cy="17" r="1"/><circle cx="11" cy="18" r="1"/><circle cx="18" cy="18" r="1"/>',
    fx_shake: '<path d="M4 9l-2 3 2 3M20 9l2 3-2 3M8 6l-1 12M12 4v16M16 6l1 12"/>',
    fx_mirror: '<path d="M12 3v18" stroke-dasharray="2 2"/><path d="M9 6L3 12l6 6zM15 6l6 6-6 6z"/>',
    fx_duo: '<circle cx="9" cy="12" r="6"/><circle cx="15" cy="12" r="6"/>',
    fx_wave: '<path d="M2 9c3-4 5-4 8 0s5 4 8 0 3-3 4-2M2 16c3-4 5-4 8 0s5 4 8 0 3-3 4-2"/>',
    fx_flash: '<path d="M13 2L5 14h6l-1 8 9-13h-6z"/>',
    fx_shadow: '<rect x="4" y="4" width="11" height="11" rx="2"/><path d="M9 19h10a1 1 0 0 0 1-1V8"/>',
    fx_outline: '<rect x="5" y="5" width="14" height="14" rx="4"/><rect x="2.5" y="2.5" width="19" height="19" rx="6" stroke-dasharray="2 2.5"/>'
  });

  // ---------- the catalog: what each effect is called and which settings it has ----------
  // a setting: [key, label, min, max, step, default] for a number, or { k, label, kind: 'color' | 'bool' | 'choice', def, options }
  const N = (k, label, lo, hi, st, def) => ({ k, label, kind: 'num', min: lo, max: hi, step: st, def });
  const C = (k, label, def) => ({ k, label, kind: 'color', def });
  const B = (k, label, def) => ({ k, label, kind: 'bool', def });
  const S = (k, label, options, def) => ({ k, label, kind: 'choice', options, def });
  V.FX = {
    explosion: { name: 'Explosion', icon: 'fx_boom', group: 'Break', desc: 'The clip shatters into pieces that fly out, with a flash and a shock ring.', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 1), N('dur', 'Lasts (s)', 0.2, 6, 0.05, 1.4), N('cols', 'Pieces across', 4, 28, 1, 14), N('power', 'Power', 0.2, 3, 0.05, 1.2), N('spin', 'Spin', 0, 3, 0.05, 1), N('gravity', 'Gravity', 0, 2, 0.05, 0.6), B('flash', 'Flash', true), B('shock', 'Shock ring', true), S('mode', 'Direction', [['out', 'Blow apart'], ['in', 'Come together']], 'out')] },
    cutout: { name: 'Cutout', icon: 'fx_cut', group: 'Cut', desc: 'Trace around something on the picture and keep only that part.', ps: [N('feather', 'Soft edge', 0, 60, 1, 0), B('invert', 'Cut a hole instead', false), B('smooth', 'Smooth the outline', true)], pts: true },
    chroma: { name: 'Chroma Key', icon: 'fx_key', group: 'Cut', desc: 'Make one color see-through, like a green screen. Pick the color from the picture.', ps: [C('color', 'Key color', '#00ff00'), N('sim', 'Similarity', 0, 100, 1, 34), N('smooth', 'Smoothness', 0, 100, 1, 14), N('spill', 'Spill removal', 0, 100, 1, 45)], pick: true },
    glitch: { name: 'Glitch', icon: 'fx_glitch', group: 'Look', desc: 'Slices of the picture jump sideways with colored flickers.', ps: [N('amount', 'Amount', 0, 1, 0.01, 0.55), N('speed', 'Speed', 1, 30, 1, 10)] },
    rgbsplit: { name: 'RGB Split', icon: 'fx_rgb', group: 'Look', desc: 'The red and blue parts slide apart, like a bad signal.', ps: [N('amount', 'Distance (px)', 0, 80, 1, 12), N('angle', 'Angle', 0, 360, 1, 0), N('wobble', 'Wobble', 0, 40, 1, 0)] },
    pixelate: { name: 'Pixelate', icon: 'fx_pix', group: 'Look', desc: 'Big square pixels.', ps: [N('size', 'Pixel size', 2, 120, 1, 18)] },
    glow: { name: 'Glow', icon: 'fx_glow', group: 'Look', desc: 'A soft bloom around the bright parts.', ps: [N('radius', 'Spread', 2, 90, 1, 24), N('strength', 'Strength', 0, 2, 0.05, 1)] },
    vignette: { name: 'Vignette', icon: 'fx_vig', group: 'Look', desc: 'Dark corners.', ps: [N('amount', 'Darkness', 0, 1, 0.01, 0.6), N('size', 'Size', 0.2, 1, 0.01, 0.55)] },
    grain: { name: 'Film Grain', icon: 'fx_grain', group: 'Look', desc: 'Flickering film noise.', ps: [N('amount', 'Amount', 0, 1, 0.01, 0.4)] },
    duotone: { name: 'Duotone', icon: 'fx_duo', group: 'Look', desc: 'Two colors: dark parts and light parts.', ps: [C('dark', 'Dark color', '#0c2f4a'), C('light', 'Light color', '#ffb36b')] },
    mirror: { name: 'Mirror', icon: 'fx_mirror', group: 'Look', desc: 'The picture reflects across the middle.', ps: [S('mode', 'Kind', [['h', 'Left to right'], ['h2', 'Right to left'], ['v', 'Top to bottom'], ['quad', 'Four ways']], 'h')] },
    wave: { name: 'Wave', icon: 'fx_wave', group: 'Move', desc: 'The picture ripples like water.', ps: [N('amp', 'Height (px)', 0, 120, 1, 16), N('len', 'Wavelength (px)', 20, 600, 5, 140), N('speed', 'Speed', 0, 12, 0.1, 3)] },
    shake: { name: 'Shake', icon: 'fx_shake', group: 'Move', desc: 'The clip shakes like a rough camera.', ps: [N('amount', 'Strength (px)', 0, 120, 1, 14), N('speed', 'Speed', 1, 40, 1, 18)] },
    flash: { name: 'Flash', icon: 'fx_flash', group: 'Move', desc: 'A quick flash of color.', ps: [N('at', 'At (s)', 0, 60, 0.05, 0.5), N('dur', 'Lasts (s)', 0.05, 3, 0.05, 0.35), C('color', 'Color', '#ffffff')] },
    shadow: { name: 'Drop Shadow', icon: 'fx_shadow', group: 'Edge', desc: 'A soft shadow under the clip.', ps: [N('x', 'Across', -120, 120, 1, 14), N('y', 'Down', -120, 120, 1, 18), N('blur', 'Blur', 0, 80, 1, 18), C('color', 'Color', '#000000'), N('opacity', 'Opacity', 0, 1, 0.01, 0.55)] },
    outline: { name: 'Outline', icon: 'fx_outline', group: 'Edge', desc: 'A colored border around the shape of the clip.', ps: [N('width', 'Width (px)', 1, 40, 1, 6), C('color', 'Color', '#22d3ee')] }
  };
  V.FX_ORDER = ['explosion', 'cutout', 'chroma', 'glitch', 'rgbsplit', 'pixelate', 'glow', 'vignette', 'grain', 'duotone', 'mirror', 'wave', 'shake', 'flash', 'shadow', 'outline'];
  V.fxNew = (type, clip) => { const d = V.FX[type], f = { id: V.uid(), type: type, on: true }; d.ps.forEach((p) => { f[p.k] = p.def; }); if (d.pts) f.pts = []; if (type === 'explosion' && clip) f.at = Math.round(Math.min(1, Math.max(0.1, clip.dur * 0.4)) * 20) / 20; if (type === 'flash' && clip) f.at = Math.round(clip.dur * 0.3 * 20) / 20; return f; };
  V.fxActive = (clip) => (clip.fxs && clip.fxs.length ? clip.fxs.filter((f) => f.on !== false && !f._skip && V.FX[f.type]) : []);

  // ---------- canvases: a few scratch pictures shared by every clip (a clip's effects finish before the next clip starts) ----------
  const slots = [0, 1, 2].map(() => { const c = document.createElement('canvas'); c.getContext('2d', { willReadFrequently: true }); return c; });
  const ctxOf = (cv) => cv.getContext('2d', { willReadFrequently: true });
  let cw = 0, ch = 0;
  const sizeSlots = (w, h) => { if (w === cw && h === ch) return; cw = w; ch = h; slots.forEach((s) => { s.width = w; s.height = h; }); };
  const wipe = (cv) => { const x = ctxOf(cv); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.filter = 'none'; x.shadowColor = 'transparent'; x.clearRect(0, 0, cv.width, cv.height); return x; };
  const other = (src) => { const d = slots.find((s) => s !== src && s !== slots[2]) || slots[1]; return wipe(d), d; };
  const scratch = () => wipe(slots[2]) && slots[2];
  let noise = null;
  const noiseTile = () => { if (noise) return noise; noise = document.createElement('canvas'); noise.width = noise.height = 160; const x = noise.getContext('2d'), d = x.createImageData(160, 160); for (let i = 0; i < d.data.length; i += 4) { const v = Math.random() * 255; d.data[i] = d.data[i + 1] = d.data[i + 2] = v; d.data[i + 3] = 255; } x.putImageData(d, 0, 0); return noise; };

  // ---------- the raster effects: (picture, settings, env) -> picture ----------
  const RAS = {
    chroma(src, f) {
      const x = ctxOf(src), d = x.getImageData(0, 0, src.width, src.height), px = d.data, [kr, kg, kb] = hexRgb(f.color);
      const kcb = -0.169 * kr - 0.331 * kg + 0.5 * kb, kcr = 0.5 * kr - 0.419 * kg - 0.081 * kb, sim = f.sim * 1.3, sm = Math.max(1, f.smooth * 1.3), sp = f.spill / 100, keyHi = kg >= kr && kg >= kb ? 1 : kb >= kr && kb >= kg ? 2 : 0;
      for (let i = 0; i < px.length; i += 4) {
        const a = px[i + 3]; if (!a) continue;
        const r = px[i], g = px[i + 1], b = px[i + 2], cb = -0.169 * r - 0.331 * g + 0.5 * b, cr = 0.5 * r - 0.419 * g - 0.081 * b, dist = Math.sqrt((cb - kcb) * (cb - kcb) + (cr - kcr) * (cr - kcr)), t = clamp((dist - sim) / sm, 0, 1);
        px[i + 3] = a * t;
        if (sp > 0 && t > 0) {   // spill: the key color bleeding onto the edges is pulled back toward gray
          const near = 1 - clamp((dist - sim) / (sm + 70), 0, 1), w = sp * near;
          if (w > 0.01) { const c3 = [r, g, b], oth = keyHi === 1 ? Math.max(r, b) : keyHi === 2 ? Math.max(r, g) : Math.max(g, b); if (c3[keyHi] > oth) { const v = c3[keyHi] + (oth - c3[keyHi]) * w; px[i + keyHi] = v; } }
        }
      }
      x.putImageData(d, 0, 0); return src;
    },
    cutout(src, f, e) {
      const pts = f.pts; if (!pts || pts.length < 3 || f._tr) return src;
      const m = scratch(), mx = ctxOf(m), k = e.k; mx.setTransform(k, 0, 0, k, m.width / 2, m.height / 2); mx.fillStyle = '#fff'; if (f.feather > 0) mx.filter = 'blur(' + f.feather * k + 'px)';
      mx.beginPath(); const P = pts.map((p) => [p[0] * e.sz.w, p[1] * e.sz.h]);
      if (f.smooth !== false && P.length > 3) { mx.moveTo((P[0][0] + P[P.length - 1][0]) / 2, (P[0][1] + P[P.length - 1][1]) / 2); for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length]; mx.quadraticCurveTo(a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2); } } else { mx.moveTo(P[0][0], P[0][1]); for (let i = 1; i < P.length; i++) mx.lineTo(P[i][0], P[i][1]); }
      mx.closePath(); mx.fill(); mx.filter = 'none';
      const x = ctxOf(src); x.setTransform(1, 0, 0, 1, 0, 0); x.globalCompositeOperation = f.invert ? 'destination-out' : 'destination-in'; x.drawImage(m, 0, 0); x.globalCompositeOperation = 'source-over'; return src;
    },
    glitch(src, f, e) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, seed = Math.floor(e.tl * f.speed), n = 4 + Math.round(f.amount * 14);
      x.drawImage(src, 0, 0);
      for (let i = 0; i < n; i++) {
        if (rand(seed, i * 7 + 1) > 0.35 + f.amount * 0.5) continue;
        const y = rand(seed, i * 13 + 2) * h, sh = (0.01 + rand(seed, i * 17 + 3) * 0.12 * (0.4 + f.amount)) * h, dx = (rand(seed, i * 19 + 4) - 0.5) * 2 * f.amount * w * 0.16;
        x.clearRect(0, y, w, sh); x.drawImage(src, 0, y, w, sh, dx, y, w, sh);
        if (rand(seed, i * 23 + 5) < 0.45) { x.globalCompositeOperation = 'source-atop'; x.fillStyle = rand(seed, i * 29 + 6) < 0.5 ? 'rgba(34,211,238,.38)' : 'rgba(249,115,22,.38)'; x.fillRect(0, y, w, sh); x.globalCompositeOperation = 'source-over'; }
      }
      return d;
    },
    rgbsplit(src, f, e) {
      const x = ctxOf(src), w = src.width, h = src.height, id = x.getImageData(0, 0, w, h), s = id.data, o = x.createImageData(w, h), out = o.data;
      const wob = f.wobble ? Math.sin(e.tl * 9) * f.wobble : 0, dist = (f.amount + wob) * e.k, ang = f.angle * Math.PI / 180, dx = Math.round(Math.cos(ang) * dist), dy = Math.round(Math.sin(ang) * dist);
      for (let yy = 0; yy < h; yy++) {
        const yr = clamp(yy - dy, 0, h - 1), yb = clamp(yy + dy, 0, h - 1);
        for (let xx = 0; xx < w; xx++) {
          const i = (yy * w + xx) * 4, ir = (yr * w + clamp(xx - dx, 0, w - 1)) * 4, ib = (yb * w + clamp(xx + dx, 0, w - 1)) * 4;
          out[i] = s[ir]; out[i + 1] = s[i + 1]; out[i + 2] = s[ib + 2]; out[i + 3] = Math.max(s[ir + 3], s[i + 3], s[ib + 3]);
        }
      }
      x.putImageData(o, 0, 0); return src;
    },
    pixelate(src, f, e) {
      const sz = Math.max(2, f.size * e.k), sw = Math.max(1, Math.ceil(src.width / sz)), sh = Math.max(1, Math.ceil(src.height / sz)), d = other(src), dx = ctxOf(d); dx.imageSmoothingEnabled = true; dx.drawImage(src, 0, 0, src.width, src.height, 0, 0, sw, sh);
      const x = wipe(src); x.imageSmoothingEnabled = false; x.drawImage(d, 0, 0, sw, sh, 0, 0, sw * sz, sh * sz); return src;
    },
    glow(src, f, e) {
      const d = other(src), dx = ctxOf(d); dx.filter = 'blur(' + Math.max(1, f.radius * e.k) + 'px)'; dx.drawImage(src, 0, 0); dx.filter = 'none';
      const x = ctxOf(src); x.setTransform(1, 0, 0, 1, 0, 0); x.globalCompositeOperation = 'lighter'; x.globalAlpha = clamp(f.strength, 0, 1); x.drawImage(d, 0, 0); if (f.strength > 1) { x.globalAlpha = f.strength - 1; x.drawImage(d, 0, 0); } x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; return src;
    },
    vignette(src, f) {
      const x = ctxOf(src), w = src.width, h = src.height, r = Math.hypot(w, h) / 2, g = x.createRadialGradient(w / 2, h / 2, r * f.size * 0.55, w / 2, h / 2, r * (0.55 + f.size * 0.45)); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,' + f.amount + ')');
      x.globalCompositeOperation = 'source-atop'; x.fillStyle = g; x.fillRect(0, 0, w, h); x.globalCompositeOperation = 'source-over'; return src;
    },
    grain(src, f, e) {
      const x = ctxOf(src), nz = noiseTile(), pat = x.createPattern(nz, 'repeat'), s = Math.floor(e.tl * 24); x.save(); x.globalCompositeOperation = 'source-atop'; x.globalAlpha = f.amount * 0.5; x.translate(rand(s, 1) * 160, rand(s, 2) * 160); x.fillStyle = pat; x.fillRect(-160, -160, src.width + 320, src.height + 320); x.restore(); x.globalCompositeOperation = 'source-over'; x.globalAlpha = 1; return src;
    },
    duotone(src, f) {
      const x = ctxOf(src), d = x.getImageData(0, 0, src.width, src.height), px = d.data, [dr, dg, db] = hexRgb(f.dark), [lr, lg, lb] = hexRgb(f.light);
      for (let i = 0; i < px.length; i += 4) { if (!px[i + 3]) continue; const l = (px[i] * 0.299 + px[i + 1] * 0.587 + px[i + 2] * 0.114) / 255; px[i] = dr + (lr - dr) * l; px[i + 1] = dg + (lg - dg) * l; px[i + 2] = db + (lb - db) * l; }
      x.putImageData(d, 0, 0); return src;
    },
    mirror(src, f) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, half = (flipX, flipY, sx, sy, sw, sh, dx, dy) => { x.save(); x.translate(flipX ? dx + sw : dx, flipY ? dy + sh : dy); x.scale(flipX ? -1 : 1, flipY ? -1 : 1); x.drawImage(src, sx, sy, sw, sh, 0, 0, sw, sh); x.restore(); };
      if (f.mode === 'v') { x.drawImage(src, 0, 0, w, h / 2, 0, 0, w, h / 2); half(false, true, 0, 0, w, h / 2, 0, h / 2); }
      else if (f.mode === 'h2') { x.drawImage(src, w / 2, 0, w / 2, h, w / 2, 0, w / 2, h); half(true, false, w / 2, 0, w / 2, h, 0, 0); }
      else { x.drawImage(src, 0, 0, w / 2, h, 0, 0, w / 2, h); half(true, false, 0, 0, w / 2, h, w / 2, 0); }
      if (f.mode === 'quad') { const e2 = other(d), y2 = ctxOf(e2); y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2); y2.save(); y2.translate(0, h); y2.scale(1, -1); y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2); y2.restore(); return e2; }
      return d;
    },
    wave(src, f, e) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, k = e.k, step = Math.max(2, Math.round(2 * k));
      for (let y = 0; y < h; y += step) { const sh = Math.min(step, h - y), off = Math.sin(y / (f.len * k) * Math.PI * 2 + e.tl * f.speed) * f.amp * k; x.drawImage(src, 0, y, w, sh, off, y, w, sh); }
      return d;
    },
    flash(src, f, e) {
      const u = (e.tl - f.at) / f.dur; if (u < 0 || u > 1) return src;
      const x = ctxOf(src); x.globalCompositeOperation = 'source-atop'; x.globalAlpha = Math.pow(1 - u, 1.6); x.fillStyle = f.color; x.fillRect(0, 0, src.width, src.height); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; return src;
    },
    shadow(src, f, e) {
      const d = other(src), x = ctxOf(d), [r, g, b] = hexRgb(f.color); x.shadowColor = 'rgba(' + r + ',' + g + ',' + b + ',' + f.opacity + ')'; x.shadowBlur = f.blur * e.k; x.shadowOffsetX = f.x * e.k; x.shadowOffsetY = f.y * e.k; x.drawImage(src, 0, 0); x.shadowColor = 'transparent'; return d;
    },
    outline(src, f, e) {
      const d = other(src), x = ctxOf(d), r = f.width * e.k, n = 16;
      for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; x.drawImage(src, Math.cos(a) * r, Math.sin(a) * r); }
      x.globalCompositeOperation = 'source-in'; x.fillStyle = f.color; x.fillRect(0, 0, d.width, d.height); x.globalCompositeOperation = 'source-over'; x.drawImage(src, 0, 0); return d;
    }
  };
  // how far past the clip's own edge an effect can paint (so the picture has room for it)
  const room = (f) => f.type === 'glow' ? f.radius * 2 : f.type === 'shadow' ? Math.abs(f.x) + Math.abs(f.y) + f.blur * 2 : f.type === 'outline' ? f.width * 2 : f.type === 'rgbsplit' ? f.amount + (f.wobble || 0) + 4 : f.type === 'wave' ? f.amp + 4 : 0;

  // ---------- the two effects that draw last ----------
  const ease = (t) => 1 - Math.pow(1 - t, 3);
  function explode(c, pic, f, e) {
    const u = (e.tl - f.at) / f.dur, W = e.W, H = e.H, k = e.k, cols = Math.max(4, Math.round(f.cols)), rows = Math.max(2, Math.round(cols * H / W)), tw = pic.width / cols, th = pic.height / rows, inMode = f.mode === 'in';
    if (u <= 0 && !inMode) return 'whole';
    if (u >= 1) return inMode ? 'whole' : 'gone';   // done: pieces gone (blow apart) or the clip is whole again (come together)
    const p = inMode ? 1 - ease(u) : ease(u), ga = c.globalAlpha;
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
      const dx = ((i + 0.5) * tw - pic.width / 2) / k, dy = ((j + 0.5) * th - pic.height / 2) / k, len = Math.hypot(dx, dy) || 1, r1 = rand(i + 11, j + 5), r2 = rand(i + 31, j + 17), r3 = rand(i + 47, j + 61);
      const spd = f.power * Math.max(W, H) * (0.35 + r1 * 0.85), vx = dx / len * spd + (r2 - 0.5) * W * 0.3, vy = dy / len * spd + (r3 - 0.7) * H * 0.3;
      const x = dx + vx * p, y = dy + vy * p + f.gravity * H * 0.9 * p * p, rot = (r2 - 0.5) * 9 * f.spin * p, a = inMode ? clamp(u / 0.5, 0, 1) : 1 - clamp((u - 0.5) / 0.5, 0, 1), s = 1 - 0.55 * p * r3;
      c.save(); c.globalAlpha = ga * a; c.translate(x, y); c.rotate(rot); c.scale(s, s); c.drawImage(pic, i * tw, j * th, tw, th, -tw / 2 / k - 0.4, -th / 2 / k - 0.4, tw / k + 0.8, th / k + 0.8); c.restore();
    }
    c.globalAlpha = ga;
    const mid = inMode ? 1 - u : u;
    if (f.flash && mid < 0.28) { const a = (1 - mid / 0.28), g = c.createRadialGradient(0, 0, 0, 0, 0, Math.max(W, H) * 0.7); g.addColorStop(0, 'rgba(255,255,255,' + 0.95 * a + ')'); g.addColorStop(0.35, 'rgba(255,190,110,' + 0.6 * a + ')'); g.addColorStop(1, 'rgba(255,120,30,0)'); c.save(); c.globalCompositeOperation = 'lighter'; c.fillStyle = g; c.beginPath(); c.arc(0, 0, Math.max(W, H) * 0.7, 0, Math.PI * 2); c.fill(); c.restore(); }
    if (f.shock && mid < 0.6) { const q = mid / 0.6; c.save(); c.globalAlpha = ga * (1 - q); c.lineWidth = 3 + 16 * (1 - q); c.strokeStyle = '#ffffff'; c.beginPath(); c.arc(0, 0, ease(q) * Math.max(W, H) * 0.85, 0, Math.PI * 2); c.stroke(); c.lineWidth = 2; c.strokeStyle = '#22d3ee'; c.beginPath(); c.arc(0, 0, ease(q) * Math.max(W, H) * 0.75, 0, Math.PI * 2); c.stroke(); c.restore(); }
    return 'pieces';
  }

  // ---------- drawing a clip that has effects ----------
  V.fxDraw = (c, clip, st, sz, paint, list) => {
    const tl = st.tl, ex = list.filter((f) => f.type === 'explosion').pop(), sh = list.filter((f) => f.type === 'shake').pop();
    let pad = Math.max(30, Math.round(Math.max(sz.w, sz.h) * 0.08)); list.forEach((f) => { pad += room(f); }); pad = Math.min(pad, 500);
    const W = Math.ceil(sz.w + pad * 2), H = Math.ceil(sz.h + pad * 2), k = Math.min(1, 1600 / Math.max(W, H));
    sizeSlots(Math.ceil(W * k), Math.ceil(H * k));
    let pic = slots[0], x = wipe(pic); x.setTransform(k, 0, 0, k, pic.width / 2, pic.height / 2); paint(x); x.setTransform(1, 0, 0, 1, 0, 0);
    const env = { k, W, H, sz, tl, clip };
    for (const f of list) { if (f.type === 'explosion' || f.type === 'shake') continue; const fn = RAS[f.type]; if (fn) pic = fn(pic, f, env) || pic; }
    c.save();
    if (sh) { const s = Math.floor(tl * sh.speed), t = tl * sh.speed; c.translate((rand(s, 3) * (1 - (t - s)) + rand(s + 1, 3) * (t - s) - 0.5) * 2 * sh.amount, (rand(s, 9) * (1 - (t - s)) + rand(s + 1, 9) * (t - s) - 0.5) * 2 * sh.amount); }
    let whole = true; if (ex) whole = explode(c, pic, ex, env) === 'whole';
    if (whole) c.drawImage(pic, 0, 0, pic.width, pic.height, -W / 2, -H / 2, W, H);
    c.restore();
  };
})();
