/* Vida, part 2: the compositor. drawFrame(ctx, T) paints every clip that is on at time T, bottom layer first: media, text, shapes, with keyframes,
   animation presets, fades, effects and blend modes. Also owns the hidden video/audio elements and the audio graph (the same graph feeds export). */
(function () {
  'use strict';
  const V = window.Vida, E = V.EASE, clamp = V.clamp;

  // ---------- media elements: one hidden <video>/<audio> per clip, so two clips of the same file can sit at different times ----------
  const els = {}, imgs = {};
  V.mediaEl = (clip) => {
    const a = V.assets[clip.asset]; if (!a) return null;
    if (clip.type === 'image') { if (!imgs[a.id]) { const im = new Image(); im.src = a.url; imgs[a.id] = im; } return imgs[a.id]; }
    if (!els[clip.id]) {
      const e = document.createElement(clip.type === 'audio' ? 'audio' : 'video'); e.src = a.url; e.preload = 'auto'; e.playsInline = true; e.crossOrigin = 'anonymous';
      e.addEventListener('seeked', () => { if (V.onSeeked) V.onSeeked(); }); els[clip.id] = e; if (V.actx) wire(clip, e);
    }
    return els[clip.id];
  };
  V.dropMedia = (id) => { const e = els[id]; if (e) { e.pause(); e.removeAttribute('src'); delete els[id]; } stopVoice(id); };
  V.pauseAll = () => { Object.keys(els).forEach((k) => els[k].pause()); Object.keys(voices).forEach(stopVoice); };

  // ---------- sound clips play from decoded audio, not from a hidden <audio> player ----------
  // A browser <audio> player can only guess where a time is inside an MP3 (most songs have no exact seek table), so after you jumped around the song
  // started from the wrong place and drifted out of step. A decoded AudioBuffer can start at an exact sample, so the sound stays exactly with the picture.
  const bufs = {}, voices = {};   // asset id -> AudioBuffer | 'loading' | 'failed'   clip id -> { node, at, off, speed }
  function stopVoice(id) { const v = voices[id]; if (!v) return; try { v.node.onended = null; v.node.stop(); } catch (e) { /* already stopped */ } try { v.node.disconnect(); } catch (e) { /* not connected */ } delete voices[id]; }
  function bufferOf(a) {
    const b = bufs[a.id]; if (b && typeof b === 'object') return b;
    if (!b && V.actx && a.blob) { bufs[a.id] = 'loading'; a.blob.arrayBuffer().then((ab) => V.actx.decodeAudioData(ab)).then((buf) => { bufs[a.id] = buf; if (V.onSeeked) V.onSeeked(); }).catch(() => { bufs[a.id] = 'failed'; }); }
    return null;
  }
  // every sound has a high-pass and a low-pass filter after its volume (clip.hp = lowest pitch let through, clip.lp = highest; no value = off)
  const filt = {};
  function chain(clip, g) {
    let f = filt[clip.id]; if (f) return f;
    const hp = V.actx.createBiquadFilter(), lp = V.actx.createBiquadFilter();
    hp.type = 'highpass'; lp.type = 'lowpass'; hp.Q.value = 0.707; lp.Q.value = 0.707; hp.frequency.value = 10; lp.frequency.value = Math.min(22000, V.actx.sampleRate / 2);
    g.connect(hp); hp.connect(lp); lp.connect(V.master); f = filt[clip.id] = { hp: hp, lp: lp };
    return f;
  }
  V.FILTER_MIN = 20; V.FILTER_MAX = 20000;
  function setFilter(clip, tl) {
    const f = filt[clip.id]; if (!f) return;
    const top = Math.min(22000, V.actx.sampleRate / 2), hv = V.valueAt(clip, 'hp', tl), lv = V.valueAt(clip, 'lp', tl), h = hv > V.FILTER_MIN ? Math.min(hv, top) : 10, l = lv > 0 && lv < V.FILTER_MAX ? Math.min(Math.max(lv, 10), top) : top, t = V.actx.currentTime;
    f.hp.frequency.setTargetAtTime(h, t, 0.01); f.lp.frequency.setTargetAtTime(l, t, 0.01);
  }
  // returns true when the sound is handled here (false = fall back to the <audio> player, for example when the file cannot be decoded)
  function syncSound(clip, a, on, playing, want, vol, speed, tl) {
    if (!V.actx || !a || !a.blob) return false;
    if (!on || !playing) { stopVoice(clip.id); return bufs[a.id] !== 'failed'; }
    if (speed < 0.0625) { stopVoice(clip.id); return true; }   // a frozen frame makes no sound
    const buf = bufferOf(a); if (!buf) return bufs[a.id] === 'loading';   // still decoding: quiet for a moment
    let g = gains[clip.id]; if (!g) { g = V.actx.createGain(); gains[clip.id] = g; }
    chain(clip, g); setFilter(clip, tl); g.gain.value = vol;
    let v = voices[clip.id];
    if (v && v.speed !== speed) { const now = V.actx.currentTime; v.off += (now - v.at) * v.speed; v.at = now; v.speed = speed; v.node.playbackRate.value = speed; }   // the speed changed: carry on at the new one
    if (v && Math.abs(v.off + (V.actx.currentTime - v.at) * v.speed - want) > 0.06) { stopVoice(clip.id); v = null; }   // you jumped
    if (!v) {
      if (want >= buf.duration) return true;
      const node = V.actx.createBufferSource(); node.buffer = buf; node.playbackRate.value = speed; node.connect(g); const off = Math.max(0, want);
      node.start(0, off); v = voices[clip.id] = { node: node, at: V.actx.currentTime, off: off, speed: speed };
      node.onended = () => { if (voices[clip.id] && voices[clip.id].node === node) delete voices[clip.id]; };
    }
    return true;
  }
  V.sound = { voices: voices, bufs: bufs };

  // ---------- audio graph: element -> gain -> master -> speakers and the export recorder ----------
  const gains = {};
  // the audio graph is made once (quietly, without needing a click) so sounds can be decoded ahead of time; playing or exporting then wakes it up
  function ensureCtx() {
    if (V.actx) return true;
    const AC = window.AudioContext || window.webkitAudioContext; if (!AC) return false;
    V.actx = new AC(); V.master = V.actx.createGain(); V.master.connect(V.actx.destination); V.recDest = V.actx.createMediaStreamDestination(); V.master.connect(V.recDest);
    V.proj.clips.forEach((c) => { const e = els[c.id]; if (e) wire(c, e); });
    return true;
  }
  V.initAudio = () => { if (!ensureCtx()) return; if (V.actx.state === 'suspended') V.actx.resume(); };
  V.prefetchSound = () => { V.proj.clips.forEach((c) => { if (c.type !== 'audio') return; const a = V.assets[c.asset]; if (a && a.blob && !bufs[a.id] && ensureCtx()) bufferOf(a); }); };
  function wire(clip, e) { if (gains[clip.id] || !V.actx) return; try { const s = V.actx.createMediaElementSource(e), g = V.actx.createGain(); s.connect(g); gains[clip.id] = g; chain(clip, g); } catch (x) { } }

  // ---------- animation presets (an "in" at the start of the clip, an "out" at the end) ----------
  V.ANIMS = [['none', 'None'], ['fade', 'Fade'], ['slideUp', 'Slide up'], ['slideDown', 'Slide down'], ['slideLeft', 'Slide from left'], ['slideRight', 'Slide from right'], ['pop', 'Pop'], ['zoomIn', 'Zoom in'], ['zoomOut', 'Zoom out'], ['spin', 'Spin'], ['blur', 'Blur'], ['drop', 'Drop and bounce'], ['typewriter', 'Typewriter']];
  V.LOOPS = [['none', 'None'], ['float', 'Float'], ['pulse', 'Pulse'], ['wiggle', 'Wiggle'], ['spinSlow', 'Slow spin']];
  // returns the extra offset/scale/etc. for an animation at progress p (0 = hidden, 1 = settled); out = true flips the direction
  function animMods(kind, p, W, H) {
    const m = { dx: 0, dy: 0, s: 1, o: 1, r: 0, b: 0, ch: 1 };
    if (kind === 'none' || p >= 1) return m;
    const e = E.easeOut(p);
    switch (kind) {
      case 'fade': m.o = p; break;
      case 'slideUp': m.dy = (1 - e) * H * 0.12; m.o = clamp(p * 2.2, 0, 1); break;
      case 'slideDown': m.dy = -(1 - e) * H * 0.12; m.o = clamp(p * 2.2, 0, 1); break;
      case 'slideLeft': m.dx = -(1 - e) * W * 0.18; m.o = clamp(p * 2.2, 0, 1); break;
      case 'slideRight': m.dx = (1 - e) * W * 0.18; m.o = clamp(p * 2.2, 0, 1); break;
      case 'pop': m.s = 0.2 + 0.8 * E.backOut(p); m.o = clamp(p * 4, 0, 1); break;
      case 'zoomIn': m.s = 0.6 + 0.4 * e; m.o = clamp(p * 2, 0, 1); break;
      case 'zoomOut': m.s = 1.5 - 0.5 * e; m.o = clamp(p * 2, 0, 1); break;
      case 'spin': m.r = -(1 - e) * 200; m.s = 0.2 + 0.8 * e; m.o = clamp(p * 2.5, 0, 1); break;
      case 'blur': m.b = (1 - e) * 22; m.o = clamp(p * 2, 0, 1); break;
      case 'drop': m.dy = -(1 - E.bounce(p)) * H * 0.3; m.o = clamp(p * 6, 0, 1); break;
      case 'typewriter': m.ch = p; break;
    }
    return m;
  }
  const mix = (a, b) => ({ dx: a.dx + b.dx, dy: a.dy + b.dy, s: a.s * b.s, o: a.o * b.o, r: a.r + b.r, b: a.b + b.b, ch: Math.min(a.ch, b.ch) });
  function loopMods(kind, tl) {
    const m = { dx: 0, dy: 0, s: 1, o: 1, r: 0, b: 0, ch: 1 };
    if (kind === 'float') m.dy = Math.sin(tl * 2.2) * 10; else if (kind === 'pulse') m.s = 1 + Math.sin(tl * 5) * 0.035; else if (kind === 'wiggle') m.r = Math.sin(tl * 9) * 3; else if (kind === 'spinSlow') m.r = tl * 40;
    return m;
  }

  // ---------- one clip's state at time T: keyframes + presets + fades ----------
  V.stateOf = (clip, T) => {
    const P = V.proj, tl = T - clip.start, d = clip.dur, ad = Math.min(clip.animDur || 0.6, d / 2);
    let m = loopMods(clip.loopAnim, tl);
    if (clip.animIn !== 'none' && ad > 0) m = mix(m, animMods(clip.animIn, clamp(tl / ad, 0, 1), P.w, P.h));
    if (clip.animOut !== 'none' && ad > 0) m = mix(m, animMods(clip.animOut, clamp((d - tl) / ad, 0, 1), P.w, P.h));
    let fade = 1; if (clip.fadeIn > 0) fade = Math.min(fade, clamp(tl / clip.fadeIn, 0, 1)); if (clip.fadeOut > 0) fade = Math.min(fade, clamp((d - tl) / clip.fadeOut, 0, 1));
    return { x: V.valueAt(clip, 'x', tl) + m.dx, y: V.valueAt(clip, 'y', tl) + m.dy, sc: V.valueAt(clip, 'sc', tl) * m.s, sx: V.valueAt(clip, 'sx', tl), sy: V.valueAt(clip, 'sy', tl), rot: V.valueAt(clip, 'rot', tl) + m.r, op: clamp(V.valueAt(clip, 'op', tl), 0, 1) * m.o * fade, w: clip.type === 'shape' ? V.valueAt(clip, 'w', tl) : 0, h: clip.type === 'shape' ? V.valueAt(clip, 'h', tl) : 0, blur: m.b, ch: m.ch, fade: fade, tl: tl };
  };

  // ---------- text and shapes ----------
  V.FONTS = [['Sans', 'system-ui, -apple-system, "Segoe UI", sans-serif'], ['Rounded', '"Trebuchet MS", "Arial Rounded MT Bold", sans-serif'], ['Serif', 'Georgia, "Times New Roman", serif'], ['Mono', 'ui-monospace, Menlo, Consolas, monospace'], ['Display', 'Impact, "Arial Narrow Bold", "Haettenschweiler", sans-serif'], ['Script', '"Brush Script MT", "Segoe Script", cursive']];
  if (window.RadiiFonts) { RadiiFonts.attach(V.FONTS); }
  const fontStack = (n) => (V.FONTS.find((f) => f[0] === n) || V.FONTS[0])[1];
  V.defaultText = () => ({ text: 'Your text', font: 'Sans', size: 96, color: '#ffffff', bold: true, italic: false, align: 'center', stroke: 0, strokeColor: '#000000', shadow: 0, bg: '', bgPad: 22, bgRadius: 14, spacing: 0, lineH: 1.2 });
  V.defaultShape = () => ({ kind: 'rect', w: 360, h: 220, fill: '#22d3ee', fill2: '', stroke: 0, strokeColor: '#ffffff', radius: 0 });
  const mctx = document.createElement('canvas').getContext('2d');
  // Keydown text: the real engine draws the text into a picture (made once, kept), and that picture is what the video shows
  V.kdPic = (clip) => { const t = clip.text; return t.kd && window.KDText ? KDText.cached(String(t.text), { w: 0, size: t.size, color: t.color, font: fontStack(t.font), bold: t.bold, italic: t.italic, align: t.align, lh: t.lineH || 1.2, scale: 2 }) : null; };
  V.measureText = (clip) => {
    const t = clip.text, c = mctx; const kd = V.kdPic(clip); if (kd) { const pad = t.bg ? t.bgPad * 2 : 0; return { w: Math.max(10, kd.w + pad), h: Math.max(10, kd.h + pad), lines: [], kd: kd }; } c.font = (t.italic ? 'italic ' : '') + (t.bold ? '800 ' : '500 ') + t.size + 'px ' + fontStack(t.font); try { c.letterSpacing = (t.spacing || 0) + 'px'; } catch (e) { }
    const lines = String(t.text).split('\n'); let w = 0; lines.forEach((l) => { w = Math.max(w, c.measureText(l).width); });
    return { w: Math.max(10, w + (t.bg ? t.bgPad * 2 : 0)), h: Math.max(10, lines.length * t.size * (t.lineH || 1.2) + (t.bg ? t.bgPad * 2 : 0)), lines: lines };
  };
  function rr(c, x, y, w, h, r) { r = Math.min(r, w / 2, h / 2); c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r); c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath(); }
  // ---------- gradients for text and shapes, with optional movement ----------
  // grad = { on, type: 'linear' | 'radial', angle (0 = left to right, 90 = top to bottom), stops: [[0 to 1, '#hex'], ...], anim: 'none' | 'flow' | 'sweep' | 'rotate' | 'hue' | 'pulse', speed (cycles per second) }
  V.GRAD_ANIMS = [['none', 'Still'], ['flow', 'Flow (scrolls forever)'], ['sweep', 'Sweep (back and forth)'], ['rotate', 'Spin'], ['hue', 'Rainbow shift'], ['pulse', 'Pulse (breathes)']];
  V.GRAD_PRESETS = [['Poolside', [[0, '#22d3ee'], [1, '#ff8a1f']]], ['Sunset', [[0, '#ff5f6d'], [0.55, '#ff9b3d'], [1, '#ffd93d']]], ['Ocean', [[0, '#0ea5e9'], [1, '#6366f1']]], ['Neon', [[0, '#f0abfc'], [0.5, '#22d3ee'], [1, '#a3e635']]], ['Aurora', [[0, '#34d399'], [0.5, '#22d3ee'], [1, '#a78bfa']]], ['Candy', [[0, '#f472b6'], [1, '#fbbf24']]], ['Rainbow', [[0, '#ef4444'], [0.2, '#f59e0b'], [0.4, '#84cc16'], [0.6, '#06b6d4'], [0.8, '#6366f1'], [1, '#ec4899']]], ['Steel', [[0, '#f1f5f9'], [0.5, '#94a3b8'], [1, '#475569']]]];
  V.defaultGrad = (a, b) => ({ on: true, type: 'linear', angle: 90, stops: [[0, a || '#22d3ee'], [1, b || '#ff8a1f']], anim: 'none', speed: 0.5 });
  const hexParts = (c) => { const m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(String(c || '')); if (!m) return [255, 255, 255, 1]; let h = m[1]; if (h.length === 3) h = h.replace(/(.)/g, '$1$1'); const n = parseInt(h.slice(0, 6), 16); return [n >> 16, (n >> 8) & 255, n & 255, h.length === 8 ? parseInt(h.slice(6), 16) / 255 : 1]; };
  // the same color with its hue turned by deg degrees (stays a #rrggbbaa so the canvas reads it everywhere)
  V.hueShift = (c, deg) => {
    const p = hexParts(c), r = p[0] / 255, g = p[1] / 255, b = p[2] / 255, mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn, l = (mx + mn) / 2; let h = 0, s = 0;
    if (d) { s = d / (1 - Math.abs(2 * l - 1)); h = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; h *= 60; }
    h = (((h + deg) % 360) + 360) % 360; const k = (n) => (n + h / 30) % 12, a = s * Math.min(l, 1 - l), f = (n) => l - a * Math.max(-1, Math.min(k(n) - 3, Math.min(9 - k(n), 1))), x = (v) => ('0' + Math.round(v * 255).toString(16)).slice(-2);
    return '#' + x(f(0)) + x(f(8)) + x(f(4)) + (p[3] < 1 ? x(p[3]) : '');
  };
  // a canvas gradient for a box of w by h centered on 0,0, at t seconds into the clip
  V.gradient = (c, g, w, h, t) => {
    const anim = g.anim || 'none', sp = g.speed == null ? 0.5 : g.speed; t = t || 0;
    let stops = (g.stops && g.stops.length ? g.stops : [[0, '#22d3ee'], [1, '#ff8a1f']]).map((q) => [clamp(+q[0] || 0, 0, 1), q[1]]).sort((a, b) => a[0] - b[0]);
    if (anim === 'hue') stops = stops.map((q) => [q[0], V.hueShift(q[1], t * sp * 360)]);
    let gr;
    if (g.type === 'radial') {
      const R = Math.hypot(w, h) / 2; let cx = 0, cy = 0, k = 1;
      if (anim === 'pulse' || anim === 'flow' || anim === 'sweep') k = 0.72 + 0.28 * Math.sin(t * sp * Math.PI * 2);
      else if (anim === 'rotate') { const a = t * sp * Math.PI * 2; cx = Math.cos(a) * w * 0.22; cy = Math.sin(a) * h * 0.22; }
      gr = c.createRadialGradient(cx, cy, 0, cx, cy, Math.max(1, R * k));
    } else {
      const ang = ((g.angle || 0) + (anim === 'rotate' ? t * sp * 360 : 0)) * Math.PI / 180, dx = Math.cos(ang), dy = Math.sin(ang), L = Math.max(1, Math.abs(w * dx) + Math.abs(h * dy));
      if (anim === 'flow') {
        // one period is the colors out and back, so the end meets the start and the scroll never jumps
        const ph = (t * sp) % 1, a0 = -L / 2 + (ph - 1) * L, a1 = a0 + 2 * L; gr = c.createLinearGradient(dx * a0, dy * a0, dx * a1, dy * a1);
        const per = stops.map((q) => [q[0] / 2, q[1]]).concat(stops.slice().reverse().map((q) => [1 - q[0] / 2, q[1]]));
        for (let k = 0; k < 2; k++) per.forEach((q) => gr.addColorStop(clamp((k + q[0]) / 2, 0, 1), q[1]));
        return gr;
      }
      let shift = 0; if (anim === 'sweep') { const u = (t * sp) % 1, tri = u < 0.5 ? u * 2 : 2 - u * 2; shift = (tri - 0.5) * L * 0.9; }
      gr = c.createLinearGradient(dx * (-L / 2 + shift), dy * (-L / 2 + shift), dx * (L / 2 + shift), dy * (L / 2 + shift));
    }
    stops.forEach((q) => gr.addColorStop(q[0], q[1]));
    return gr;
  };
  function drawText(c, clip, ch) {
    const t = clip.text, mm = V.measureText(clip); clip.p.w = mm.w; clip.p.h = mm.h;
    c.font = (t.italic ? 'italic ' : '') + (t.bold ? '800 ' : '500 ') + t.size + 'px ' + fontStack(t.font); try { c.letterSpacing = (t.spacing || 0) + 'px'; } catch (e) { }
    if (t.bg) { c.fillStyle = t.bg; rr(c, -mm.w / 2, -mm.h / 2, mm.w, mm.h, t.bgRadius); c.fill(); }
    if (mm.kd) { if (t.shadow) { c.shadowColor = 'rgba(0,0,0,.55)'; c.shadowBlur = t.shadow; c.shadowOffsetY = t.shadow / 3; } c.drawImage(mm.kd.canvas, -mm.kd.w / 2, -mm.kd.h / 2, mm.kd.w, mm.kd.h); c.shadowColor = 'transparent'; return; }
    c.textBaseline = 'middle'; c.textAlign = t.align; const lh = t.size * (t.lineH || 1.2), x0 = t.align === 'left' ? -mm.w / 2 + (t.bg ? t.bgPad : 0) : t.align === 'right' ? mm.w / 2 - (t.bg ? t.bgPad : 0) : 0;
    let left = Math.ceil(mm.lines.join('').length * ch);
    mm.lines.forEach((l, i) => {
      if (left <= 0) return; const s = l.slice(0, left); left -= l.length; const y = -mm.h / 2 + (t.bg ? t.bgPad : 0) + lh * (i + 0.5);
      if (t.shadow) { c.shadowColor = 'rgba(0,0,0,.55)'; c.shadowBlur = t.shadow; c.shadowOffsetY = t.shadow / 3; }
      if (t.stroke > 0) { c.lineWidth = t.stroke; c.strokeStyle = t.strokeColor; c.lineJoin = 'round'; c.strokeText(s, x0, y); }
      c.fillStyle = t.grad && t.grad.on ? V.gradient(c, t.grad, mm.w, mm.h, V._t) : t.color; c.fillText(s, x0, y); c.shadowColor = 'transparent';
    });
  }
  function shapePath(c, k, w, h, radius) {
    const x = -w / 2, y = -h / 2; c.beginPath();
    if (k === 'rect') { if (radius > 0) { rr(c, x, y, w, h, radius); return; } c.rect(x, y, w, h); }
    else if (k === 'circle') c.ellipse(0, 0, w / 2, h / 2, 0, 0, Math.PI * 2);
    else if (k === 'tri') { c.moveTo(0, y); c.lineTo(w / 2, h / 2); c.lineTo(-w / 2, h / 2); c.closePath(); }
    else if (k === 'star') { for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + i * Math.PI / 5, r = i % 2 ? 0.42 : 1; c[i ? 'lineTo' : 'moveTo'](Math.cos(a) * r * w / 2, Math.sin(a) * r * h / 2); } c.closePath(); }
    else if (k === 'heart') { c.moveTo(0, h * 0.5); c.bezierCurveTo(-w * 0.62, h * 0.05, -w * 0.4, -h * 0.55, 0, -h * 0.18); c.bezierCurveTo(w * 0.4, -h * 0.55, w * 0.62, h * 0.05, 0, h * 0.5); c.closePath(); }
    else if (k === 'arrow') { const hw = h * 0.5, sh = h * 0.18; c.moveTo(x, -sh); c.lineTo(w / 2 - hw, -sh); c.lineTo(w / 2 - hw, -hw); c.lineTo(w / 2, 0); c.lineTo(w / 2 - hw, hw); c.lineTo(w / 2 - hw, sh); c.lineTo(x, sh); c.closePath(); }
    else if (k === 'line') { c.moveTo(x, 0); c.lineTo(-x, 0); }
  }
  function drawShape(c, clip, sz) {
    const s = clip.shape, w = sz.w, h = sz.h; shapePath(c, s.kind, w, h, s.radius);
    if (s.kind !== 'line') { if (s.grad && s.grad.on) c.fillStyle = V.gradient(c, s.grad, w, h, V._t); else if (s.fill2) { const g = c.createLinearGradient(-w / 2, -h / 2, w / 2, h / 2); g.addColorStop(0, s.fill); g.addColorStop(1, s.fill2); c.fillStyle = g; } else c.fillStyle = s.fill; c.fill(); }
    if (s.stroke > 0 || s.kind === 'line') { c.lineWidth = Math.max(s.stroke, s.kind === 'line' ? 6 : 0); c.strokeStyle = s.kind === 'line' ? s.fill : s.strokeColor; c.lineCap = 'round'; c.lineJoin = 'round'; c.stroke(); }
  }
  const filterOf = (fx, extraBlur) => { const f = []; if (fx.brightness !== 1) f.push('brightness(' + fx.brightness + ')'); if (fx.contrast !== 1) f.push('contrast(' + fx.contrast + ')'); if (fx.saturate !== 1) f.push('saturate(' + fx.saturate + ')'); const bl = (fx.blur || 0) + (extraBlur || 0); if (bl > 0) f.push('blur(' + bl + 'px)'); if (fx.hue) f.push('hue-rotate(' + fx.hue + 'deg)'); if (fx.grayscale) f.push('grayscale(' + fx.grayscale + ')'); if (fx.sepia) f.push('sepia(' + fx.sepia + ')'); if (fx.invert) f.push('invert(' + fx.invert + ')'); return f.length ? f.join(' ') : 'none'; };

  // natural size of a clip's picture on the canvas (before scale)
  // the crop of a clip (fractions cut from each side), or null when it is not cropped
  V.cropOf = (clip) => { const k = clip.crop; if (!k || (clip.type !== 'image' && clip.type !== 'video')) return null; const l = clamp(k.l || 0, 0, 0.95), t = clamp(k.t || 0, 0, 0.95), rr_ = clamp(k.r || 0, 0, 0.95 - l), b = clamp(k.b || 0, 0, 0.95 - t); return (l || t || rr_ || b) ? { l: l, t: t, r: rr_, b: b } : null; };
  V.sizeOf = (clip) => {
    if (clip.type === 'text') { const m = V.measureText(clip); return { w: m.w, h: m.h }; }
    if (clip.type === 'shape') return { w: clip.shape.w, h: clip.shape.h };
    if (clip.type === 'solid') return { w: V.proj.w, h: V.proj.h };
    if (clip.type === 'keys' || clip.type === 'pop') return { w: V.KEYS_W || 920, h: V.KEYS_H || 440 };
    const a = V.assets[clip.asset]; if (!a || !a.w) return { w: V.proj.w, h: V.proj.h };
    const k = Math.min(V.proj.w / a.w, V.proj.h / a.h); return { w: a.w * k, h: a.h * k };
  };

  // ---------- the frame ----------
  V.drawFrame = (c, T, o) => {
    o = o || {}; const P = V.proj;
    const ox = V._ox || 0, oy = V._oy || 0;   // while the camera is moving the picture, the scene is drawn on a bigger canvas so what sits outside the frame can come into view
    c.setTransform(1, 0, 0, 1, ox, oy); c.globalAlpha = 1; c.globalCompositeOperation = 'source-over'; c.filter = 'none'; c.fillStyle = P.bg; c.fillRect(-ox, -oy, P.w + 2 * ox, P.h + 2 * oy);
    for (let ti = P.tracks.length - 1; ti >= 0; ti--) {
      const tr = P.tracks[ti]; if (tr.hidden) continue;
      for (const clip of P.clips) {
        if (clip.track !== ti || clip.type === 'audio' || T < clip.start || T >= clip.start + clip.dur) continue;
        const st = V.stateOf(clip, T); if (st.op <= 0.001) continue;
        const sz = clip.type === 'shape' ? { w: Math.max(2, st.w), h: Math.max(2, st.h) } : V.sizeOf(clip); clip._b = { x: st.x, y: st.y, w: sz.w, h: sz.h, sc: st.sc, sx: st.sx, sy: st.sy, rot: st.rot };
        const cp = V.cropOf(clip);   // a cropped picture: the box you grab is only the part that stays, still sitting where it was
        if (cp) { const ca = st.rot * Math.PI / 180, ox = (cp.l - cp.r) / 2 * sz.w * st.sc * st.sx, oy = (cp.t - cp.b) / 2 * sz.h * st.sc * st.sy; clip._b.x += ox * Math.cos(ca) - oy * Math.sin(ca); clip._b.y += ox * Math.sin(ca) + oy * Math.cos(ca); clip._b.w = sz.w * (1 - cp.l - cp.r); clip._b.h = sz.h * (1 - cp.t - cp.b); }
        c.save(); c.globalAlpha = st.op; c.globalCompositeOperation = clip.blend || 'source-over'; c.filter = filterOf(V.fxAt(clip, T - clip.start), st.blur);
        c.translate(st.x, st.y); c.rotate(st.rot * Math.PI / 180); c.scale(st.sc * st.sx, st.sc * st.sy);
        V._t = T - clip.start;
        const paint = (cc) => {
          if (clip.type === 'text') drawText(cc, clip, st.ch); else if (clip.type === 'shape') drawShape(cc, clip, sz);
          else if (clip.type === 'keys') { if (V.drawKeys) V.drawKeys(cc, clip, sz); }
          else if (clip.type === 'pop') { if (V.drawPop) V.drawPop(cc, clip, sz); }
          else if (clip.type === 'solid') { cc.fillStyle = clip.color || '#22d3ee'; cc.fillRect(-P.w / 2, -P.h / 2, P.w, P.h); }
          else { const e = pictureOf(clip), held = e && e.tagName === 'CANVAS'; if (e && (held || (((e.videoWidth || e.naturalWidth) > 0) && (clip.type === 'image' || e.readyState >= 2)))) { cc.save(); const cp = V.cropOf(clip), iw = held ? e.width : e.videoWidth || e.naturalWidth, ih = held ? e.height : e.videoHeight || e.naturalHeight, rad = Math.max(0, V.valueAt(clip, 'round', T - clip.start));
            if (cp) {
              const dx = -sz.w / 2 + cp.l * sz.w, dy = -sz.h / 2 + cp.t * sz.h, dw = sz.w * (1 - cp.l - cp.r), dh = sz.h * (1 - cp.t - cp.b);
              if (V.cropEdit === clip.id && !V.exporting) { cc.save(); cc.globalAlpha *= 0.3; cc.drawImage(e, -sz.w / 2, -sz.h / 2, sz.w, sz.h); cc.restore(); }   // while you crop, the cut-away part stays visible but faded
              if (rad > 0) { rr(cc, dx, dy, dw, dh, rad); cc.clip(); }
              cc.drawImage(e, cp.l * iw, cp.t * ih, iw * (1 - cp.l - cp.r), ih * (1 - cp.t - cp.b), dx, dy, dw, dh);
            } else { if (rad > 0) { rr(cc, -sz.w / 2, -sz.h / 2, sz.w, sz.h, rad); cc.clip(); } cc.drawImage(e, -sz.w / 2, -sz.h / 2, sz.w, sz.h); }
            cc.restore(); } else { cc.fillStyle = '#0b2330'; cc.fillRect(-sz.w / 2, -sz.h / 2, sz.w, sz.h); } }
        };
        const fxl = V.fxActive ? V.fxActive(clip) : []; if (fxl.length) V.fxDraw(c, clip, st, sz, paint, fxl); else paint(c);
        c.restore();
      }
    }
    if (P.watermark && P.watermark.on && !o.noWM) V.drawWatermark(c, P);
  };
  // the camera: the whole frame is drawn once, then placed (moved, zoomed, turned, filtered) onto the real canvas
  const rawFrame = V.drawFrame; let camTmp = null; V.camPreview = true;
  V.drawFrame = (c, T, o) => {
    o = o || {}; const live = V.camPreview !== false || V.exporting, lay = live && V.camLayersAt ? V.camLayersAt(T) : [], st = live ? (V.camAt(T) || (lay.length ? { x: 0, y: 0, z: 1, r: 0, b: 1, c: 1, s: 1, bl: 0, h: 0 } : null)) : null; if (!st) return rawFrame(c, T, o);
    const P = V.proj; if (!camTmp) camTmp = document.createElement('canvas');
    const big = Math.max(P.w, P.h), M = lay.length ? 0 : Math.min(big, Math.ceil((st.x || st.y ? Math.max(Math.abs(st.x), Math.abs(st.y)) / Math.min(1, st.z) : 0) + (st.z < 1 ? big * (1 / st.z - 1) / 2 : 0) + (st.r ? big * 0.5 : 0)));
    if (camTmp.width !== P.w + 2 * M || camTmp.height !== P.h + 2 * M) { camTmp.width = P.w + 2 * M; camTmp.height = P.h + 2 * M; }
    V._ox = V._oy = M; try { rawFrame(camTmp.getContext('2d'), T, Object.assign({}, o, { noWM: true })); } finally { V._ox = V._oy = 0; }
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalAlpha = 1; c.globalCompositeOperation = 'source-over'; c.filter = 'none'; c.fillStyle = P.bg; c.fillRect(0, 0, P.w, P.h);
    const f = []; if (st.b !== 1) f.push('brightness(' + st.b + ')'); if (st.c !== 1) f.push('contrast(' + st.c + ')'); if (st.s !== 1) f.push('saturate(' + st.s + ')'); if (st.h) f.push('hue-rotate(' + st.h + 'deg)'); if (st.bl > 0) f.push('blur(' + st.bl + 'px)');
    c.save(); c.filter = f.join(' ') || 'none'; c.translate(P.w / 2 + st.x, P.h / 2 + st.y); c.rotate(st.r * Math.PI / 180); c.scale(st.z, st.z); c.translate(-P.w / 2, -P.h / 2); c.drawImage(lay.length ? V.camFxRun(camTmp, T, lay) : camTmp, -M, -M); c.restore(); c.filter = 'none';
    // the boxes of the clips follow the camera, so the handles in the editor sit on the picture
    const ca = Math.cos(st.r * Math.PI / 180), sa = Math.sin(st.r * Math.PI / 180);
    P.clips.forEach((clip) => { const b = clip._b; if (!b || b._cam === T || T < clip.start || T >= clip.start + clip.dur) return; const dx = (b.x - P.w / 2) * st.z, dy = (b.y - P.h / 2) * st.z; b.x = P.w / 2 + st.x + dx * ca - dy * sa; b.y = P.h / 2 + st.y + dx * sa + dy * ca; b.sc *= st.z; b.rot += st.r; b._cam = T; });
    if (P.watermark && P.watermark.on && !o.noWM) V.drawWatermark(c, P);
  };
  // ---------- the optional Vida watermark: the Vida logo and its wordmark (Vi in cyan, da in orange) in a corner of the picture. Off unless the project turns it on (Canvas settings) ----------
  let wmImg = null;
  const wmLogo = () => { if (!wmImg) { wmImg = new Image(); wmImg.src = new URL('favicon.svg', document.baseURI).href; } return wmImg.complete && wmImg.naturalWidth > 0 ? wmImg : null; };
  wmLogo();   // start loading the logo now so it is ready the first time it is drawn
  V.drawWatermark = (c, P) => {
    const w = P.watermark, show = w.show || 'both', s = Math.max(8, P.h * (w.size || 7) / 100), m = Math.min(P.w, P.h) * 0.035, fs = s * 0.82, gap = s * 0.28, logo = show !== 'word' ? wmLogo() : null;
    c.save(); c.setTransform(1, 0, 0, 1, 0, 0); c.filter = 'none'; c.globalCompositeOperation = 'source-over'; c.globalAlpha = clamp(w.opacity == null ? 0.85 : w.opacity, 0.05, 1);
    c.font = '700 ' + fs + 'px "Space Grotesk", Inter, system-ui, sans-serif'; try { c.letterSpacing = (-0.03 * fs) + 'px'; } catch (e) { /* older browsers */ }
    const wVi = c.measureText('Vi').width, wDa = c.measureText('da').width, textW = show !== 'logo' ? wVi + wDa : 0, logoW = show !== 'word' ? s : 0, total = logoW + (logoW && textW ? gap : 0) + textW, pos = w.pos || 'br';
    const x0 = pos[1] === 'l' ? m : P.w - m - total, y0 = pos[0] === 't' ? m : P.h - m - s;
    const sh = w.shadow || { on: true, color: '#000000', blur: 18, dist: 5, angle: 90, opacity: 0.35 };   // shadow: how soft (% of the mark's height), how far, which way (90 = down), how strong
    if (sh.on !== false) { const ang = (sh.angle == null ? 90 : sh.angle) * Math.PI / 180, d = s * (sh.dist == null ? 5 : sh.dist) / 100, hx = (sh.color || '#000000').replace('#', ''), n = parseInt(hx.length === 3 ? hx.replace(/(.)/g, '$1$1') : hx.padEnd(6, '0').slice(0, 6), 16); c.shadowColor = 'rgba(' + ((n >> 16) & 255) + ',' + ((n >> 8) & 255) + ',' + (n & 255) + ',' + clamp(sh.opacity == null ? 0.35 : sh.opacity, 0, 1) + ')'; c.shadowBlur = s * (sh.blur == null ? 18 : sh.blur) / 100; c.shadowOffsetX = Math.cos(ang) * d; c.shadowOffsetY = Math.sin(ang) * d; }
    let x = x0;
    if (show !== 'word') { if (logo) c.drawImage(logo, x, y0, s, s); else { c.fillStyle = '#06b6d4'; rr(c, x, y0, s, s, s * 0.22); c.fill(); } x += s + (textW ? gap : 0); }
    if (show !== 'logo') { c.textBaseline = 'alphabetic'; c.fillStyle = '#06b6d4'; c.fillText('Vi', x, y0 + s * 0.78); c.fillStyle = '#f97316'; c.fillText('da', x + wVi, y0 + s * 0.78); }
    c.restore();
  };

  // ---------- keeping the hidden players in step with the playhead ----------
  // While a video jumps to another spot it has no picture for a moment, which showed as a dark flash (most with freeze frames). So the frame
  // on screen is copied just before every jump, and drawn until the new one has arrived
  const holds = {};   // clip id -> canvas; asset id -> the latest one, for a clip that has no frame of its own yet (just split off)
  function jump(clip, e, t) {
    if (clip.type === 'video' && !e.seeking && e.readyState >= 2 && e.videoWidth) {
      const h = holds[clip.id] || (holds[clip.id] = document.createElement('canvas'));
      if (h.width !== e.videoWidth || h.height !== e.videoHeight) { h.width = e.videoWidth; h.height = e.videoHeight; }
      h.getContext('2d').drawImage(e, 0, 0); holds[clip.asset] = h;
    }
    e.currentTime = t;
  }
  // what to draw for a picture or video clip right now
  function pictureOf(clip) {
    const e = V.mediaEl(clip); if (!e || clip.type !== 'video') return e;
    if (e.readyState >= 2 && !e.seeking) return e;
    return holds[clip.id] || holds[clip.asset] || e;
  }
  V.syncMedia = (T, playing) => {
    // a video that starts soon is loaded and waiting at its first frame, so a cut does not flash either
    V.proj.clips.forEach((clip) => {
      if (clip.type !== 'video' || !(clip.start > T && clip.start - T < 2)) return;
      const e = V.mediaEl(clip); if (e && !e.seeking && Math.abs((e.currentTime || 0) - clip.in) > 0.02) e.currentTime = clip.in;
    });
    V.proj.clips.forEach((clip) => {
      if (clip.type !== 'video' && clip.type !== 'audio') return;
      const on = T >= clip.start && T < clip.start + clip.dur && !(clip.type === 'video' && V.proj.tracks[clip.track] && V.proj.tracks[clip.track].hidden);
      const muted = V.proj.tracks[clip.track] && V.proj.tracks[clip.track].muted;
      if (clip.type === 'audio') {
        const t0 = T - clip.start, s0 = V.speedAt(clip, t0), w0 = on ? V.srcTime(clip, t0) : 0, vol0 = muted ? 0 : clamp(V.valueAt(clip, 'vol', t0), 0, 2) * Math.min(clip.fadeIn > 0 ? clamp((T - clip.start) / clip.fadeIn, 0, 1) : 1, clip.fadeOut > 0 ? clamp((clip.start + clip.dur - T) / clip.fadeOut, 0, 1) : 1);
        if (syncSound(clip, V.assets[clip.asset], on, playing, w0, vol0, s0, t0)) { const pe = els[clip.id]; if (pe && !pe.paused) pe.pause(); return; }
      }
      const e = on ? V.mediaEl(clip) : els[clip.id];
      if (!e) return;
      if (V.actx && !gains[clip.id]) wire(clip, e);
      if (!on) { if (!e.paused) e.pause(); return; }
      const tl = T - clip.start, want = V.srcTime(clip, tl), g = gains[clip.id], sp = V.speedAt(clip, tl);
      const vol = muted ? 0 : clamp(V.valueAt(clip, 'vol', tl), 0, 2) * Math.min(clip.fadeIn > 0 ? clamp((T - clip.start) / clip.fadeIn, 0, 1) : 1, clip.fadeOut > 0 ? clamp((clip.start + clip.dur - T) / clip.fadeOut, 0, 1) : 1);
      if (g) { g.gain.value = vol; chain(clip, g); setFilter(clip, tl); } else e.volume = clamp(vol, 0, 1);
      if (sp < 0.0625) {   // frozen (or too slow for the browser to play): hold the player and move it to the right frame by hand, without sound
        if (g) g.gain.value = 0; else e.volume = 0;
        if (!e.paused) e.pause(); if (Math.abs((e.currentTime || 0) - want) > 0.02 && !e.seeking) jump(clip, e, want); return;
      }
      if (Math.abs(e.playbackRate - sp) > 0.005) e.playbackRate = sp;
      if (playing) { if (Math.abs((e.currentTime || 0) - want) > 0.25) jump(clip, e, want); if (e.paused) e.play().catch(() => { }); }
      else { if (!e.paused) e.pause(); if (Math.abs((e.currentTime || 0) - want) > 0.02 && !e.seeking) jump(clip, e, want); }
    });
  };
})();
