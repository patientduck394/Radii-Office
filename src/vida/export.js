/* Vida, part 9: fast export. Frames are drawn one by one at their exact times and handed to the browser's video encoder (WebCodecs), the sound is mixed
   ahead of time, and everything is packed into a WebM file by the small writer below (written for Vida, no outside code). Nothing is recorded from the
   clock, so a slow moment on the computer cannot make the video stutter, and it runs as fast as the computer can draw and encode. */
(() => {
  'use strict';
  const V = window.Vida, clamp = V.clamp;
  const RATE = 48000;

  // ---------- a tiny WebM (Matroska) writer ----------
  const cat = (parts) => { let n = 0; parts.forEach((p) => { n += p.length; }); const o = new Uint8Array(n); let at = 0; parts.forEach((p) => { o.set(p, at); at += p.length; }); return o; };
  const idB = (id) => { const b = []; let x = id; while (x > 0) { b.unshift(x % 256); x = Math.floor(x / 256); } return Uint8Array.from(b); };
  const sizeB = (n) => { for (let len = 1; len <= 8; len++) { if (n <= Math.pow(2, 7 * len) - 2) { const o = new Uint8Array(len); let v = n; for (let i = len - 1; i >= 0; i--) { o[i] = v % 256; v = Math.floor(v / 256); } o[0] |= 1 << (8 - len); return o; } } throw new Error('too big'); };
  const el = (id, ...parts) => { const body = cat(parts); return cat([idB(id), sizeB(body.length), body]); };
  const uint = (n) => { if (n === 0) return Uint8Array.of(0); const b = []; let x = n; while (x > 0) { b.unshift(x % 256); x = Math.floor(x / 256); } return Uint8Array.from(b); };
  const uintFix = (n, len) => { const o = new Uint8Array(len); let v = n; for (let i = len - 1; i >= 0; i--) { o[i] = v % 256; v = Math.floor(v / 256); } return o; };
  const f64 = (x) => { const o = new Uint8Array(8); new DataView(o.buffer).setFloat64(0, x); return o; };
  const f32 = (x) => { const o = new Uint8Array(4); new DataView(o.buffer).setFloat32(0, x); return o; };
  const str = (s) => Uint8Array.from(s.split('').map((c) => c.charCodeAt(0) & 127));

  // packets: { track: 1 (video) | 2 (audio), ts (ms), key, data (Uint8Array) }
  function writeWebm(o) {
    const pk = o.packets.slice().sort((a, b) => a.ts - b.ts || a.track - b.track);
    const info = el(0x1549A966, el(0x2AD7B1, uint(1000000)), el(0x4489, f64(o.duration)), el(0x4D80, str('Vida')), el(0x5741, str('Vida')));
    const vtrack = el(0xAE, el(0xD7, uint(1)), el(0x73C5, uint(1)), el(0x83, uint(1)), el(0x9C, uint(0)), el(0x86, str('V_VP9')), el(0x23E383, uint(Math.round(1e9 / o.fps))), el(0xE0, el(0xB0, uint(o.width)), el(0xBA, uint(o.height))));
    const atrack = o.audio ? el(0xAE, el(0xD7, uint(2)), el(0x73C5, uint(2)), el(0x83, uint(2)), el(0x9C, uint(0)), el(0x86, str('A_OPUS')), el(0x63A2, o.opusHead), el(0x56AA, uint(Math.round(o.preSkip * 1e9 / RATE))), el(0x56BB, uint(80000000)), el(0xE1, el(0xB5, f32(RATE)), el(0x9F, uint(2)), el(0x6264, uint(32)))) : new Uint8Array(0);
    const tracks = el(0x1654AE6B, vtrack, atrack);
    // clusters: a new one at each video key frame after a second, or before the 16-bit time offset runs out
    const clusters = [], cues = []; let cur = null, start = 0, blocks = [];
    const flush = () => { if (!cur) return; clusters.push({ start, key: cur.key, bytes: el(0x1F43B675, el(0xE7, uint(Math.round(start))), ...blocks) }); cur = null; blocks = []; };
    pk.forEach((p) => {
      const t = Math.round(p.ts);
      if (!cur || (p.track === 1 && p.key && t - start >= 1000) || t - start > 30000) { flush(); cur = { key: p.track === 1 && p.key }; start = t; }
      const rel = t - start, head = Uint8Array.of(0x80 | p.track, (rel >> 8) & 255, rel & 255, p.key ? 0x80 : 0);
      blocks.push(el(0xA3, head, p.data));
    });
    flush();
    const seekFor = (id, pos) => el(0x4DBB, el(0x53AB, idB(id)), el(0x53AC, uintFix(pos, 4)));
    const seekLen = (pos) => el(0x114D9B74, seekFor(0x1549A966, pos), seekFor(0x1654AE6B, pos), seekFor(0x1C53BB6B, pos)).length;
    const shLen = seekLen(0), infoPos = shLen, tracksPos = infoPos + info.length; let at = tracksPos + tracks.length; const pos = [];
    clusters.forEach((c) => { pos.push(at); if (c.key) cues.push(el(0xBB, el(0xB3, uint(Math.round(c.start))), el(0xB7, el(0xF7, uint(1)), el(0xF1, uint(at))))); at += c.bytes.length; });
    const cuesEl = el(0x1C53BB6B, ...cues), cuesPos = at;
    const seekHead = el(0x114D9B74, seekFor(0x1549A966, infoPos), seekFor(0x1654AE6B, tracksPos), seekFor(0x1C53BB6B, cuesPos));
    const ebml = el(0x1A45DFA3, el(0x4286, uint(1)), el(0x42F7, uint(1)), el(0x42F2, uint(4)), el(0x42F3, uint(8)), el(0x4282, str('webm')), el(0x4287, uint(4)), el(0x4285, uint(2)));
    const segBody = [seekHead, info, tracks].concat(clusters.map((c) => c.bytes), [cuesEl]);
    let n = 0; segBody.forEach((p) => { n += p.length; });
    return new Blob([ebml, idB(0x18538067), sizeB(n)].concat(segBody), { type: 'video/webm' });
  }

  // ---------- the sound, mixed ahead of time ----------
  // returns an AudioBuffer (stereo, 48 kHz) with every sound and video clip placed, with its speed, volume, fades and filters, or null when nothing makes a sound
  V.mixSound = async (end, cancelled) => {
    const P = V.proj, list = P.clips.filter((c) => (c.type === 'audio' || c.type === 'video') && V.assets[c.asset] && V.assets[c.asset].blob);
    if (!list.length || !window.OfflineAudioContext) return null;
    const ctx = new OfflineAudioContext(2, Math.max(1, Math.ceil(end * RATE)), RATE), decoded = {}; let any = false;
    for (const c of list) {
      if (cancelled && cancelled()) return null;
      const tr = P.tracks[c.track]; if (tr && (tr.muted || (c.type === 'video' && tr.hidden))) continue;
      const a = V.assets[c.asset];
      if (decoded[a.id] === undefined) { try { decoded[a.id] = await ctx.decodeAudioData(await a.blob.arrayBuffer()); } catch (e) { decoded[a.id] = null; } }   // a picture-only video has no sound to decode
      const buf = decoded[a.id]; if (!buf) continue;
      const src = ctx.createBufferSource(), g = ctx.createGain(), hp = ctx.createBiquadFilter(), lp = ctx.createBiquadFilter(), top = Math.min(22000, RATE / 2);
      src.buffer = buf; hp.type = 'highpass'; lp.type = 'lowpass'; hp.Q.value = 0.707; lp.Q.value = 0.707; src.connect(g); g.connect(hp); hp.connect(lp); lp.connect(ctx.destination);
      const STEP = 0.02, n = Math.ceil(c.dur / STEP); let last = null;
      for (let i = 0; i <= n; i++) {
        const tl = Math.min(c.dur, i * STEP), at = c.start + tl, sp = V.speedAt(c, tl), hv = V.valueAt(c, 'hp', tl), lv = V.valueAt(c, 'lp', tl);
        const fade = Math.min(c.fadeIn > 0 ? clamp(tl / c.fadeIn, 0, 1) : 1, c.fadeOut > 0 ? clamp((c.dur - tl) / c.fadeOut, 0, 1) : 1);
        const vol = sp < 0.0625 ? 0 : clamp(V.valueAt(c, 'vol', tl), 0, 2) * fade, rate = Math.max(0.0625, sp), h = hv > V.FILTER_MIN ? Math.min(hv, top) : 10, l = lv > 0 && lv < V.FILTER_MAX ? Math.min(Math.max(lv, 10), top) : top;
        const key = vol + '|' + rate + '|' + h + '|' + l; if (key === last && i < n) continue; last = key;
        g.gain.setValueAtTime(vol, at); src.playbackRate.setValueAtTime(rate, at); hp.frequency.setValueAtTime(h, at); lp.frequency.setValueAtTime(l, at);
      }
      const off = Math.max(0, V.srcTime(c, 0)); if (off >= buf.duration) continue;
      src.start(c.start, off); src.stop(c.start + c.dur); any = true;
    }
    return any ? ctx.startRendering() : null;
  };

  // ---------- the export itself ----------
  V.fastExportOk = async (w, h, fps, bits) => {
    if (typeof VideoEncoder === 'undefined' || typeof VideoFrame === 'undefined' || (w % 2) || (h % 2)) return false;
    try { const r = await VideoEncoder.isConfigSupported({ codec: 'vp09.00.51.08', width: w, height: h, bitrate: bits, framerate: fps }); return !!(r && r.supported); } catch (e) { return false; }
  };
  const later = (() => { const ch = new MessageChannel(); const q = []; ch.port1.onmessage = () => { const f = q.shift(); if (f) f(); }; return () => new Promise((r) => { q.push(r); ch.port2.postMessage(0); }); })();   // gives the page a breather without the one-second delay hidden tabs put on timers
  // o: { canvas, width, height, fps, end, bits, draw(T) (async: put the frame at T on the canvas), onProgress(0..1, text), cancelled() }  ->  Blob, or null when cancelled
  V.fastExport = async (o) => {
    const fps = o.fps, N = Math.max(1, Math.ceil(o.end * fps)), packets = []; let failed = null;
    const enc = new VideoEncoder({ output: (chunk) => { const d = new Uint8Array(chunk.byteLength); chunk.copyTo(d); packets.push({ track: 1, ts: chunk.timestamp / 1000, key: chunk.type === 'key', data: d }); }, error: (e) => { failed = e; } });
    enc.configure({ codec: 'vp09.00.51.08', width: o.width, height: o.height, bitrate: o.bits, framerate: fps, latencyMode: 'realtime', bitrateMode: 'variable' });
    o.onProgress(0, 'Mixing the sound...');
    const mix = await V.mixSound(o.end, o.cancelled); if (o.cancelled()) { try { enc.close(); } catch (e) { /* closed */ } return null; }
    const began = performance.now();
    for (let i = 0; i < N; i++) {
      if (o.cancelled()) { try { enc.close(); } catch (e) { /* closed */ } return null; }
      if (failed) throw failed;
      await o.draw(Math.min(i / fps, o.end));
      const frame = new VideoFrame(o.canvas, { timestamp: Math.round(i * 1e6 / fps), duration: Math.round(1e6 / fps) });
      enc.encode(frame, { keyFrame: i % (fps * 2) === 0 }); frame.close();
      while (enc.encodeQueueSize > 6) await later();
      if (i % 6 === 0) { const f = (i + 1) / N, el2 = (performance.now() - began) / 1000, eta = f > 0.03 ? Math.max(0, el2 / f - el2) : 0; o.onProgress(f * 0.97, 'Frame ' + (i + 1) + ' of ' + N + (eta ? ' (about ' + Math.ceil(eta) + ' s left)' : '')); await later(); }
    }
    await enc.flush(); enc.close(); if (failed) throw failed;
    // sound
    let audio = false, opusHead = null, preSkip = 312;
    if (mix) {
      o.onProgress(0.98, 'Packing the sound...');
      const out = [], ae = new AudioEncoder({ output: (chunk, meta) => { const d = new Uint8Array(chunk.byteLength); chunk.copyTo(d); out.push({ track: 2, ts: chunk.timestamp / 1000, key: true, data: d }); if (meta && meta.decoderConfig && meta.decoderConfig.description && !opusHead) opusHead = new Uint8Array(meta.decoderConfig.description instanceof ArrayBuffer ? meta.decoderConfig.description : meta.decoderConfig.description.buffer.slice(meta.decoderConfig.description.byteOffset, meta.decoderConfig.description.byteOffset + meta.decoderConfig.description.byteLength)); }, error: (e) => { failed = e; } });
      ae.configure({ codec: 'opus', sampleRate: RATE, numberOfChannels: 2, bitrate: 160000 });
      const L = mix.getChannelData(0), R = mix.getChannelData(1), CH = 4800;
      for (let s = 0; s < mix.length; s += CH) { const n = Math.min(CH, mix.length - s), d = new Float32Array(n * 2); d.set(L.subarray(s, s + n), 0); d.set(R.subarray(s, s + n), n); const ad = new AudioData({ format: 'f32-planar', sampleRate: RATE, numberOfFrames: n, numberOfChannels: 2, timestamp: Math.round(s * 1e6 / RATE), data: d }); ae.encode(ad); ad.close(); }
      await ae.flush(); ae.close();
      if (!failed && out.length) { out.forEach((p) => packets.push(p)); audio = true; }
    }
    if (failed) throw failed;
    if (!opusHead) { opusHead = new Uint8Array(19); opusHead.set(str('OpusHead')); opusHead[8] = 1; opusHead[9] = 2; opusHead[10] = preSkip & 255; opusHead[11] = preSkip >> 8; new DataView(opusHead.buffer).setUint32(12, RATE, true); }
    else preSkip = opusHead.length >= 12 ? opusHead[10] | (opusHead[11] << 8) : preSkip;
    o.onProgress(1, 'Finishing...');
    return writeWebm({ packets, duration: N * 1000 / fps, fps, width: o.width, height: o.height, audio, opusHead, preSkip });
  };
})();
