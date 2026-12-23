/* Audy engine: every sound is made by Suave (std.sound), cached as an AudioBuffer, scheduled ahead of the clock, and mixed again offline for WAV export. */
(function () {
  'use strict';
  const RATE = 44100;
  const A = window.AudyEngine = { RATE };

  // ---------- the sounds ----------
  const I = (id, name, group, hint, o) => Object.assign({ id, name, group, hint, kind: 'suave', suave: id, home: 60 }, o || {});
  A.CATALOG = [
    I('flute', 'Flute', 'Suave instruments', 'Breathy, with a little vibrato'),
    I('electric_piano', 'Electric piano', 'Suave instruments', 'FM keys with a bright tink'),
    I('high_superchip', 'High superchip', 'Suave instruments', 'A thin chip lead'),
    I('scoot', 'Scoot', 'Suave instruments', 'Double saw through a closing filter', { home: 48 }),
    I('high_scoot', 'High scoot', 'Suave instruments', 'The spiky cousin of scoot'),
    I('tweet', 'Tweet', 'Suave instruments', 'A wobbling bird-like blip', { home: 72, max: 5000 }),
    I('pluck', 'Pluck', 'Suave instruments', 'A plucked string', { max: 8000 }),
    I('bell', 'Bell', 'Suave instruments', 'A struck bell', { home: 72 }),
    I('bass', 'Bass', 'Suave instruments', 'Round square bass', { home: 36 }),
    I('sub', 'Sub', 'Suave instruments', 'Deep sine sub', { home: 36 }),
    I('brass', 'Brass', 'Suave instruments', 'Warm saw brass', { home: 55 }),
    I('pad', 'Pad', 'Suave instruments', 'A slow, wide pad', { home: 55 }),
    I('strings', 'Strings', 'Suave instruments', 'Saw strings with tremolo', { home: 55 }),
    I('wobble', 'Wobble', 'Suave instruments', 'A wobbling saw bass', { home: 36 }),
    I('lead', 'Lead', 'Suave instruments', 'A thin pulse lead with echo', { home: 67 }),
    I('organ', 'Organ', 'Suave instruments', 'Drawbar organ'),
    I('whistle', 'Whistle', 'Suave instruments', 'A warbling sine whistle', { home: 72 }),
    I('lofi', 'Lo-fi', 'Suave instruments', 'Crushed, dusty triangle'),
    I('robot', 'Robot', 'Suave instruments', 'A ring-modulated saw'),
    I('kick', 'Kick', 'Suave drums', 'Pitch is where the kick starts', { home: 36 }),
    I('snare', 'Snare', 'Suave drums', 'Tone plus noise', { home: 55 }),
    I('hihat', 'Hi-hat', 'Suave drums', 'Metallic and short', { home: 84 }),
    I('clap', 'Clap', 'Suave drums', 'A burst clap', { home: 72 }),
    I('tom', 'Tom', 'Suave drums', 'A falling tom', { home: 48 }),
    I('cymbal', 'Cymbal', 'Suave drums', 'A long crash', { home: 84 }),
    ...['sine', 'square', 'triangle', 'saw', 'ramp', 'pulse', 'pwm', 'warm', 'mole', 'halfsine', 'stairs', 'parabola'].map((w) => I(w, w[0].toUpperCase() + w.slice(1), 'Suave waves', 'The ' + w + ' wave')),
    I('harmonics', 'Harmonics', 'Suave sound design', 'Add up harmonics (an organ-like set)', { opts: { h: 'organ' } }),
    I('fm', 'FM', 'Suave sound design', 'Four-operator FM'),
    I('superchip', 'Superchip', 'Suave sound design', 'Chip wave with vibrato and chorus'),
    I('chipnoise', 'Chip noise', 'Suave sound design', 'Retro noise', { home: 84 }),
    I('noise', 'Noise', 'Suave sound design', 'White noise (the pitch sets how dark it is)', { home: 72 }),
    { id: 'drumkit', name: 'Drum kit', group: 'Audy extras', hint: 'Kick, snare, hi-hat, clap, tom and cymbal on their own lanes', kind: 'drumkit', home: 0 },
    { id: 'sampler', name: 'Sampler', group: 'Audy extras', hint: 'Your own sound from a file or the microphone, played at any pitch', kind: 'sampler', home: 60 },
  ];
  A.byId = Object.fromEntries(A.CATALOG.map((c) => [c.id, c]));
  A.DRUMS = [
    { id: 'kick', label: 'Kick', freq: 55, secs: 0.4 }, { id: 'snare', label: 'Snare', freq: 190, secs: 0.25 }, { id: 'hihat', label: 'Hi-hat', freq: 8000, secs: 0.08 },
    { id: 'clap', label: 'Clap', freq: 1500, secs: 0.2 }, { id: 'tom', label: 'Tom', freq: 110, secs: 0.4 }, { id: 'cymbal', label: 'Cymbal', freq: 8000, secs: 1.2 },
  ];
  A.FX = [  // name, label, min, max, step, default (0 means off)
    ['reverb', 'Reverb', 0, 1, 0.01], ['echo', 'Echo', 0, 0.8, 0.01], ['chorus', 'Chorus', 0, 1, 0.01], ['tremolo', 'Tremolo', 0, 1, 0.01],
    ['distortion', 'Distortion', 0, 1, 0.01], ['bitcrush', 'Bit crush', 0, 12, 1], ['lowpass', 'Lowpass', 200, 20000, 50, 20000], ['attack', 'Attack', 0, 1, 0.005], ['release', 'Release', 0, 1.5, 0.01],
  ];
  const midiHz = (m) => 440 * Math.pow(2, (m - 69) / 12);
  A.midiHz = midiHz;
  A.NOTE_NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
  A.noteName = (m) => A.NOTE_NAMES[((m % 12) + 12) % 12] + (Math.floor(m / 12) - 1);

  // ---------- Suave ----------
  let SV = null, svLoading = null;
  A.loadSuave = () => svLoading || (svLoading = new Promise((ok, no) => {
    const s = document.createElement('script'); s.src = new URL('../omicron/apps/suave.js', document.currentScript ? document.currentScript.src : location.href).href;
    s.onload = async () => { try { const S = new window.Suave.Suave(); const r = S.run('use std.sound\n'); if (r && r.then) await r; SV = S; ok(S); } catch (e) { no(e); } };
    s.onerror = () => no(new Error('Could not load the Suave engine')); document.head.appendChild(s);
  }));
  const n4 = (x) => (Math.round(x * 10000) / 10000).toFixed(4);
  function f32(v) { const a = Array.isArray(v) ? v : v && v.items ? v.items : Array.from(v); const o = new Float32Array(a.length); for (let i = 0; i < a.length; i++) o[i] = +a[i] || 0; return o; }
  const fxOpts = (fx) => {
    fx = fx || {}; const o = [];
    if (fx.reverb > 0) o.push('reverb=' + n4(fx.reverb), 'room=0.7');
    if (fx.echo > 0) o.push('echo=' + n4(fx.echo), 'echo_time=0.22');
    if (fx.chorus > 0) o.push('chorus=' + n4(fx.chorus));
    if (fx.tremolo > 0) o.push('tremolo=' + n4(fx.tremolo), 'tremolo_rate=5.0');
    if (fx.distortion > 0) o.push('distortion=' + n4(fx.distortion));
    if (fx.bitcrush > 0) o.push('bitcrush=' + Math.round(fx.bitcrush), 'crush_rate=8000');
    if (fx.lowpass > 0 && fx.lowpass < 19999) o.push('lowpass=' + Math.round(fx.lowpass));
    if (fx.attack > 0) o.push('a=' + n4(fx.attack));
    if (fx.release > 0) o.push('r=' + n4(fx.release));
    return o;
  };
  // render one note with Suave and return its numbers (mono)
  function suaveSamples(kind, freq, secs, extra) {
    if (!SV) throw new Error('Suave is not loaded yet');
    const call = (f) => {
      const args = kind === 'noise' ? ['"noise"', n4(secs), '0.8'] : ['"' + kind + '"', n4(f), n4(secs), '0.8'];
      const src = 'sound.samples(' + args.concat(extra).join(', ') + ')'; return f32(SV.run(src));
    };
    let f = freq, last = null;
    for (let i = 0; i < 4; i++) { try { return call(f); } catch (e) { last = e; f = f / 2; if (f < 20) break; } }
    throw last;
  }

  // ---------- audio ----------
  let ctx = null, master = null, masterAn = null; const graph = new Map(); const cache = new Map();
  A.ctx = () => {
    if (ctx) { if (ctx.state === 'suspended') ctx.resume(); return ctx; }
    ctx = new (window.AudioContext || window.webkitAudioContext)({ sampleRate: RATE }); master = ctx.createGain(); master.gain.value = 0.9;
    const lim = ctx.createDynamicsCompressor(); lim.threshold.value = -4; lim.knee.value = 6; lim.ratio.value = 12; lim.attack.value = 0.003; lim.release.value = 0.12;
    masterAn = ctx.createAnalyser(); masterAn.fftSize = 512; masterAn.smoothingTimeConstant = 0.8; master.connect(lim); lim.connect(masterAn); masterAn.connect(ctx.destination); return ctx;
  };
  A.masterAnalyser = () => { A.ctx(); return masterAn; };
  A.setMaster = (v) => { A.ctx(); master.gain.value = v; };
  function node(t) {
    let g = graph.get(t.id); if (g) return g; A.ctx();
    g = { gain: ctx.createGain(), pan: ctx.createStereoPanner(), an: ctx.createAnalyser() }; g.an.fftSize = 256; g.an.smoothingTimeConstant = 0.7;
    g.gain.connect(g.pan); g.pan.connect(g.an); g.an.connect(master); graph.set(t.id, g); return g;
  }
  A.trackAnalyser = (t) => node(t).an;
  A.updateTracks = (tracks) => {
    const solo = tracks.some((t) => t.solo);
    for (const t of tracks) { const g = node(t); const on = !t.mute && (!solo || t.solo); g.gain.gain.setTargetAtTime(on ? t.vol : 0, ctx.currentTime, 0.015); g.pan.pan.setTargetAtTime(t.pan || 0, ctx.currentTime, 0.015); }
  };
  A.dropTrack = (t) => { const g = graph.get(t.id); if (g) { try { g.an.disconnect(); g.pan.disconnect(); g.gain.disconnect(); } catch (e) { /* gone */ } graph.delete(t.id); } };

  // samples the user loaded: id -> AudioBuffer
  A.assets = {};
  const fxKey = (fx) => fxOpts(fx).join(',');
  const roundSecs = (s) => Math.max(0.06, Math.round(s * 20) / 20);
  A.silent = (secs) => ctx.createBuffer(1, Math.max(1, Math.round(secs * RATE)), RATE);
  // what to play for one note: { buf, rate }  (buf is an AudioBuffer)
  A.noteBuffer = (t, midi, secs) => {
    const inst = A.byId[t.inst] || A.byId.sine; A.ctx();
    if (inst.kind === 'sampler') { const b = A.assets[t.asset]; return b ? { buf: b, rate: Math.pow(2, (midi - (t.root || 60)) / 12) } : null; }
    let kind, freq, secs2, extra;
    if (inst.kind === 'drumkit') { const d = A.DRUMS[midi] || A.DRUMS[0]; kind = d.id; freq = d.freq; secs2 = d.secs; extra = fxOpts(t.fx); }
    else { kind = inst.suave; freq = midiHz(midi); if (inst.max) freq = Math.min(freq, inst.max); secs2 = roundSecs(secs); extra = fxOpts(t.fx); if (inst.opts) for (const k in inst.opts) extra.push(k + '=' + (typeof inst.opts[k] === 'string' ? '"' + inst.opts[k] + '"' : inst.opts[k])); if (kind === 'noise') extra.push('lowpass=' + Math.round(Math.min(18000, freq * 4))); }
    const key = kind + '|' + (inst.kind === 'drumkit' ? midi : midi) + '|' + secs2 + '|' + extra.join(',') + '|' + (inst.opts ? 1 : 0);
    let b = cache.get(key);
    if (b) { cache.delete(key); cache.set(key, b); return { buf: b, rate: 1 }; }
    let data; try { data = suaveSamples(kind, freq, secs2, extra); } catch (e) { A.lastError = e; data = new Float32Array(Math.round(secs2 * RATE)); }
    if (!data.length) data = new Float32Array(100);
    b = ctx.createBuffer(1, data.length, RATE); b.getChannelData(0).set(data); cache.set(key, b);
    if (cache.size > 500) cache.delete(cache.keys().next().value);
    return { buf: b, rate: 1 };
  };
  A.hasNote = () => !!SV;
  A.fire = (t, midi, secs, vel, when, hold) => {   // start a note now (or at `when`); returns a stop function
    const nb = A.noteBuffer(t, midi, secs); if (!nb) return null; const g = node(t); const src = ctx.createBufferSource(); src.buffer = nb.buf; src.playbackRate.value = nb.rate;
    const v = ctx.createGain(); const at = when == null ? ctx.currentTime : when; v.gain.value = Math.max(0.02, vel); src.connect(v); v.connect(g.gain);
    let ends = at + nb.buf.duration / nb.rate; const inst = A.byId[t.inst];
    if (inst && inst.kind === 'sampler') { const stopAt = at + secs; const fade = 0.03; v.gain.setValueAtTime(vel, Math.max(at, stopAt - fade)); v.gain.linearRampToValueAtTime(0, stopAt); ends = Math.min(ends, stopAt); }
    src.start(at); src.stop(ends + 0.05);
    return (when2) => { const w = when2 == null ? ctx.currentTime : when2; try { v.gain.cancelScheduledValues(w); v.gain.setValueAtTime(v.gain.value, w); v.gain.linearRampToValueAtTime(0, w + 0.06); src.stop(w + 0.08); } catch (e) { /* already over */ } };
  };
  A.click = (when, accent) => { A.ctx(); const o = ctx.createOscillator(), g = ctx.createGain(); o.frequency.value = accent ? 1500 : 1000; g.gain.setValueAtTime(0.0001, when); g.gain.exponentialRampToValueAtTime(accent ? 0.5 : 0.32, when + 0.002); g.gain.exponentialRampToValueAtTime(0.0001, when + 0.05); o.connect(g); g.connect(master); o.start(when); o.stop(when + 0.06); };

  // ---------- the clock ----------
  const P = { playing: false, t0: 0, from: 0, sched: 0, timer: 0, proj: null, loop: true, metro: false, onStop: null };
  A.state = P; const spb = (p) => 60 / p.bpm; const lenBeats = (p) => p.bars * 4;
  A.beat = () => { if (!P.playing) return P.from; const len = lenBeats(P.proj), vb = (ctx.currentTime - P.t0) / spb(P.proj); return P.loop ? vb % len : Math.min(len, vb); };
  A.start = (proj, from, opts) => {
    A.stop(true); A.ctx(); P.proj = proj; P.loop = !!(opts && opts.loop); P.metro = !!(opts && opts.metro); P.onStop = opts && opts.onStop; P.from = from || 0; P.playing = true;
    P.t0 = ctx.currentTime + 0.08 - P.from * spb(proj); P.sched = P.from; A.updateTracks(proj.tracks); tick(); P.timer = setInterval(tick, 25);
  };
  A.retime = (oldBpm, newBpm) => { if (!P.playing) return; const vb = (ctx.currentTime - P.t0) / (60 / oldBpm); P.t0 = ctx.currentTime - vb * (60 / newBpm); };
  A.stop = (quiet) => {
    if (!P.playing) return; clearInterval(P.timer); const b = A.beat(); P.playing = false; P.from = P.loop || true ? b : b;
    for (const g of graph.values()) { g.gain.gain.cancelScheduledValues(ctx.currentTime); }
    live.forEach((f) => f()); live.clear(); if (!quiet && P.onStop) P.onStop();
  };
  const live = new Set();
  function tick() {
    const p = P.proj, s = spb(p), len = lenBeats(p), now = ctx.currentTime, to = (now + 0.14 - P.t0) / s;
    if (!P.loop && P.sched >= len) { if (now - P.t0 > (len * s) + 0.1) { A.stop(); } return; }
    const end = P.loop ? to : Math.min(to, len), from = P.sched; if (end <= from) return;
    for (let k = Math.floor(from / len); k * len < end; k++) {
      const base = k * len;
      if (P.metro) for (let b = Math.ceil(Math.max(0, from - base)); base + b < end && b < len; b++) if (base + b >= from) A.click(P.t0 + (base + b) * s, b % 4 === 0);
      for (const t of p.tracks) for (const n of t.notes) {
        const at = base + n.s; if (at < from || at >= end) continue; const stop = A.fire(t, n.p, n.l * s, n.v == null ? 0.8 : n.v, P.t0 + at * s); if (stop) { live.add(stop); }
      }
    }
    P.sched = end; if (live.size > 400) live.clear();
  }

  // ---------- WAV ----------
  A.wavBytes = (chs, rate) => {
    const n = chs[0].length, c = chs.length, buf = new ArrayBuffer(44 + n * c * 2), dv = new DataView(buf), w = (o, s) => { for (let i = 0; i < s.length; i++) dv.setUint8(o + i, s.charCodeAt(i)); };
    w(0, 'RIFF'); dv.setUint32(4, 36 + n * c * 2, true); w(8, 'WAVE'); w(12, 'fmt '); dv.setUint32(16, 16, true); dv.setUint16(20, 1, true); dv.setUint16(22, c, true); dv.setUint32(24, rate, true); dv.setUint32(28, rate * c * 2, true); dv.setUint16(32, c * 2, true); dv.setUint16(34, 16, true); w(36, 'data'); dv.setUint32(40, n * c * 2, true);
    let o = 44; for (let i = 0; i < n; i++) for (let j = 0; j < c; j++) { dv.setInt16(o, Math.round(Math.max(-1, Math.min(1, chs[j][i])) * 32767), true); o += 2; }
    return new Uint8Array(buf);
  };
  // mix the whole song offline (the same maths as playing): returns { left, right }
  A.mixdown = (proj, onProgress) => {
    A.ctx(); const s = spb(proj), secs = lenBeats(proj) * s + 2.5, N = Math.round(secs * RATE), L = new Float32Array(N), R = new Float32Array(N), solo = proj.tracks.some((t) => t.solo);
    let done = 0; const total = proj.tracks.reduce((a, t) => a + t.notes.length, 0) || 1;
    for (const t of proj.tracks) {
      const on = !t.mute && (!solo || t.solo); if (!on) { done += t.notes.length; continue; }
      const pan = Math.max(-1, Math.min(1, t.pan || 0)), gl = Math.cos((pan + 1) * Math.PI / 4) * t.vol, gr = Math.sin((pan + 1) * Math.PI / 4) * t.vol;
      for (const n of t.notes) {
        done++; const nb = A.noteBuffer(t, n.p, n.l * s); if (!nb) continue; const d = nb.buf.getChannelData(0), vel = n.v == null ? 0.8 : n.v, start = Math.round(n.s * s * RATE);
        const inst = A.byId[t.inst], cut = inst && inst.kind === 'sampler' ? Math.round(n.l * s * RATE) : Infinity, count = Math.min(Math.floor(d.length / nb.rate), cut);
        for (let i = 0; i < count && start + i < N; i++) {
          let x; if (nb.rate === 1) x = d[i]; else { const pos = i * nb.rate, i0 = Math.floor(pos), fr = pos - i0; x = d[i0] * (1 - fr) + (d[i0 + 1] || 0) * fr; }
          if (cut !== Infinity && count - i < 1300) x *= (count - i) / 1300; x *= vel; L[start + i] += x * gl * Math.SQRT2; R[start + i] += x * gr * Math.SQRT2;
        }
        if (onProgress && done % 8 === 0) onProgress(done / total);
      }
    }
    let pk = 0; for (let i = 0; i < N; i++) pk = Math.max(pk, Math.abs(L[i]), Math.abs(R[i])); const k = pk > 0.98 ? 0.98 / pk : 1;
    if (k !== 1) for (let i = 0; i < N; i++) { L[i] *= k; R[i] *= k; }
    let end = N; while (end > 1000 && Math.abs(L[end - 1]) < 0.0005 && Math.abs(R[end - 1]) < 0.0005) end--;
    return { left: L.subarray(0, end), right: R.subarray(0, end) };
  };
  A.bufferToB64Wav = (buf) => { const chs = []; for (let i = 0; i < buf.numberOfChannels; i++) chs.push(buf.getChannelData(i)); const bytes = A.wavBytes(chs, buf.sampleRate); let s = ''; for (let i = 0; i < bytes.length; i += 0x8000) s += String.fromCharCode.apply(null, bytes.subarray(i, i + 0x8000)); return btoa(s); };
  A.b64ToBuffer = async (b64) => { A.ctx(); const bin = atob(b64), u = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i); return ctx.decodeAudioData(u.buffer); };
  A.decode = async (arrayBuffer) => { A.ctx(); return ctx.decodeAudioData(arrayBuffer); };
  A.clearCache = () => cache.clear();
})();
