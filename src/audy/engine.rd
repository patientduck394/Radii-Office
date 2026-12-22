# radix: js strict wrap
# Audy engine: every sound is made by Suave (std.sound), cached as an AudioBuffer, scheduled ahead of the clock, and mixed again offline for WAV export.
RATE = 44100
A = (window.AudyEngine := {"RATE": RATE})
# ---------- the sounds ----------
def I(id, name, group, hint, o):
    return Object.assign({"id": id, "name": name, "group": group, "hint": hint, "kind": "suave", "suave": id, "home": 60}, o or {})
def map_w(w):
    return I(w, w[0].toUpperCase() + w.slice(1), "Suave waves", "The " + w + " wave")
A.CATALOG = [I("flute", "Flute", "Suave instruments", "Breathy, with a little vibrato"), I("electric_piano", "Electric piano", "Suave instruments", "FM keys with a bright tink"), I("high_superchip", "High superchip", "Suave instruments", "A thin chip lead"), I("scoot", "Scoot", "Suave instruments", "Double saw through a closing filter", {"home": 48}), I("high_scoot", "High scoot", "Suave instruments", "The spiky cousin of scoot"), I("tweet", "Tweet", "Suave instruments", "A wobbling bird-like blip", {"home": 72, "max": 5000}), I("pluck", "Pluck", "Suave instruments", "A plucked string", {"max": 8000}), I("bell", "Bell", "Suave instruments", "A struck bell", {"home": 72}), I("bass", "Bass", "Suave instruments", "Round square bass", {"home": 36}), I("sub", "Sub", "Suave instruments", "Deep sine sub", {"home": 36}), I("brass", "Brass", "Suave instruments", "Warm saw brass", {"home": 55}), I("pad", "Pad", "Suave instruments", "A slow, wide pad", {"home": 55}), I("strings", "Strings", "Suave instruments", "Saw strings with tremolo", {"home": 55}), I("wobble", "Wobble", "Suave instruments", "A wobbling saw bass", {"home": 36}), I("lead", "Lead", "Suave instruments", "A thin pulse lead with echo", {"home": 67}), I("organ", "Organ", "Suave instruments", "Drawbar organ"), I("whistle", "Whistle", "Suave instruments", "A warbling sine whistle", {"home": 72}), I("lofi", "Lo-fi", "Suave instruments", "Crushed, dusty triangle"), I("robot", "Robot", "Suave instruments", "A ring-modulated saw"), I("kick", "Kick", "Suave drums", "Pitch is where the kick starts", {"home": 36}), I("snare", "Snare", "Suave drums", "Tone plus noise", {"home": 55}), I("hihat", "Hi-hat", "Suave drums", "Metallic and short", {"home": 84}), I("clap", "Clap", "Suave drums", "A burst clap", {"home": 72}), I("tom", "Tom", "Suave drums", "A falling tom", {"home": 48}), I("cymbal", "Cymbal", "Suave drums", "A long crash", {"home": 84}), *["sine", "square", "triangle", "saw", "ramp", "pulse", "pwm", "warm", "mole", "halfsine", "stairs", "parabola"].map(map_w), I("harmonics", "Harmonics", "Suave sound design", "Add up harmonics (an organ-like set)", {"opts": {"h": "organ"}}), I("fm", "FM", "Suave sound design", "Four-operator FM"), I("superchip", "Superchip", "Suave sound design", "Chip wave with vibrato and chorus"), I("chipnoise", "Chip noise", "Suave sound design", "Retro noise", {"home": 84}), I("noise", "Noise", "Suave sound design", "White noise (the pitch sets how dark it is)", {"home": 72}), {"id": "drumkit", "name": "Drum kit", "group": "Audy extras", "hint": "Kick, snare, hi-hat, clap, tom and cymbal on their own lanes", "kind": "drumkit", "home": 0}, {"id": "sampler", "name": "Sampler", "group": "Audy extras", "hint": "Your own sound from a file or the microphone, played at any pitch", "kind": "sampler", "home": 60}]
def map_c(c):
    return [c.id, c]
A.byId = Object.fromEntries(A.CATALOG.map(map_c))
A.DRUMS = [{"id": "kick", "label": "Kick", "freq": 55, "secs": 0.4}, {"id": "snare", "label": "Snare", "freq": 190, "secs": 0.25}, {"id": "hihat", "label": "Hi-hat", "freq": 8000, "secs": 0.08}, {"id": "clap", "label": "Clap", "freq": 1500, "secs": 0.2}, {"id": "tom", "label": "Tom", "freq": 110, "secs": 0.4}, {"id": "cymbal", "label": "Cymbal", "freq": 8000, "secs": 1.2}]
A.FX = [["reverb", "Reverb", 0, 1, 0.01], ["echo", "Echo", 0, 0.8, 0.01], ["chorus", "Chorus", 0, 1, 0.01], ["tremolo", "Tremolo", 0, 1, 0.01], ["distortion", "Distortion", 0, 1, 0.01], ["bitcrush", "Bit crush", 0, 12, 1], ["lowpass", "Lowpass", 200, 20000, 50, 20000], ["attack", "Attack", 0, 1, 0.005], ["release", "Release", 0, 1.5, 0.01]]
def midiHz(m):
    return 440 * Math.pow(2, (m - 69) / 12)
A.midiHz = midiHz
A.NOTE_NAMES = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
def note_name(m):
    return A.NOTE_NAMES[(m % 12 + 12) % 12] + (Math.floor(m / 12) - 1)
A.noteName = note_name
# ---------- Suave ----------
SV = None
svLoading = None
def load_suave():
    def fn_ok(ok, no):
        s = document.createElement("script")
        s.src = URL("../omicron/apps/suave.js", document.currentScript.src if document.currentScript else location.href).href
        async def onload_2():
            try:
                S = new window.Suave.Suave()
                r = S.run("use std.sound\n")
                if r and r.then:
                    await r
                SV = S
                ok(S)
            except Exception as e:
                no(e)
        s.onload = onload_2
        def onerror_2():
            return no(Error("Could not load the Suave engine"))
        s.onerror = onerror_2
        document.head.appendChild(s)
    return svLoading or (svLoading := Promise(fn_ok))
A.loadSuave = load_suave
def n4(x):
    return (Math.round(x * 10000) / 10000).toFixed(4)
def f32(v):
    a = v if Array.isArray(v) else (v.items if v and v.items else Array.from(v))
    o = Float32Array(a.length)
    for i in range(a.length):
        o[i] = +a[i] or 0
    return o
def fxOpts(fx):
    fx = fx or {}
    o = []
    if fx.reverb > 0:
        o.push("reverb=" + n4(fx.reverb), "room=0.7")
    if fx.echo > 0:
        o.push("echo=" + n4(fx.echo), "echo_time=0.22")
    if fx.chorus > 0:
        o.push("chorus=" + n4(fx.chorus))
    if fx.tremolo > 0:
        o.push("tremolo=" + n4(fx.tremolo), "tremolo_rate=5.0")
    if fx.distortion > 0:
        o.push("distortion=" + n4(fx.distortion))
    if fx.bitcrush > 0:
        o.push("bitcrush=" + Math.round(fx.bitcrush), "crush_rate=8000")
    if fx.lowpass > 0 and fx.lowpass < 19999:
        o.push("lowpass=" + Math.round(fx.lowpass))
    if fx.attack > 0:
        o.push("a=" + n4(fx.attack))
    if fx.release > 0:
        o.push("r=" + n4(fx.release))
    return o
# render one note with Suave and return its numbers (mono)
def suaveSamples(kind, freq, secs, extra):
    if not SV:
        raise Error("Suave is not loaded yet")
    def call(f):
        args = ["\"noise\"", n4(secs), "0.8"] if kind == "noise" else ["\"" + kind + "\"", n4(f), n4(secs), "0.8"]
        src = "sound.samples(" + args.concat(extra).join(", ") + ")"
        return f32(SV.run(src))
    f = freq
    last = None
    for i in range(4):
        try:
            return call(f)
        except Exception as e:
            last = e
            f = f / 2
            if f < 20:
                break
    raise last
# ---------- audio ----------
ctx = None
master = None
masterAn = None
graph = Map()
cache = Map()
def ctx_2():
    if ctx:
        if ctx.state == "suspended":
            ctx.resume()
        return ctx
    ctx = new (window.AudioContext or window.webkitAudioContext)({"sampleRate": RATE})
    master = ctx.createGain()
    master.gain.value = 0.9
    lim = ctx.createDynamicsCompressor()
    lim.threshold.value = -4
    lim.knee.value = 6
    lim.ratio.value = 12
    lim.attack.value = 0.003
    lim.release.value = 0.12
    masterAn = ctx.createAnalyser()
    masterAn.fftSize = 512
    masterAn.smoothingTimeConstant = 0.8
    master.connect(lim)
    lim.connect(masterAn)
    masterAn.connect(ctx.destination)
    return ctx
A.ctx = ctx_2
def master_analyser():
    A.ctx()
    return masterAn
A.masterAnalyser = master_analyser
def set_master(v):
    A.ctx()
    master.gain.value = v
A.setMaster = set_master
def node(t):
    g = graph.get(t.id)
    if g:
        return g
    A.ctx()
    g = {"gain": ctx.createGain(), "pan": ctx.createStereoPanner(), "an": ctx.createAnalyser()}
    g.an.fftSize = 256
    g.an.smoothingTimeConstant = 0.7
    g.gain.connect(g.pan)
    g.pan.connect(g.an)
    g.an.connect(master)
    graph.set(t.id, g)
    return g
def track_analyser(t):
    return node(t).an
A.trackAnalyser = track_analyser
def update_tracks(tracks):
    def any_t(t):
        return t.solo
    solo = tracks.some(any_t)
    for t in tracks:
        g = node(t)
        on = not t.mute and (not solo or t.solo)
        g.gain.gain.setTargetAtTime(t.vol if on else 0, ctx.currentTime, 0.015)
        g.pan.pan.setTargetAtTime(t.pan or 0, ctx.currentTime, 0.015)
A.updateTracks = update_tracks
def drop_track(t):
    g = graph.get(t.id)
    if g:
        try:
            g.an.disconnect()
            g.pan.disconnect()
            g.gain.disconnect()
        except Exception as e:
            # gone
            pass
        graph.delete(t.id)
A.dropTrack = drop_track
# samples the user loaded: id -> AudioBuffer
A.assets = {}
def fxKey(fx):
    return fxOpts(fx).join(",")
def roundSecs(s):
    return Math.max(0.06, Math.round(s * 20) / 20)
def silent_2(secs):
    return ctx.createBuffer(1, Math.max(1, Math.round(secs * RATE)), RATE)
A.silent = silent_2
# what to play for one note: { buf, rate }  (buf is an AudioBuffer)
def note_buffer(t, midi, secs):
    inst = A.byId[t.inst] or A.byId.sine
    A.ctx()
    if inst.kind == "sampler":
        const b = A.assets[t.asset]
        return {"buf": b, "rate": Math.pow(2, (midi - (t.root or 60)) / 12)} if b else None
    let kind
    let freq
    let secs2
    let extra
    if inst.kind == "drumkit":
        d = A.DRUMS[midi] or A.DRUMS[0]
        kind = d.id
        freq = d.freq
        secs2 = d.secs
        extra = fxOpts(t.fx)
    else:
        kind = inst.suave
        freq = midiHz(midi)
        if inst.max:
            freq = Math.min(freq, inst.max)
        secs2 = roundSecs(secs)
        extra = fxOpts(t.fx)
        if inst.opts:
            forin k in inst.opts:
                extra.push(k + "=" + ("\"" + inst.opts[k] + "\"" if typeof(inst.opts[k]) == "string" else inst.opts[k]))
        if kind == "noise":
            extra.push("lowpass=" + Math.round(Math.min(18000, freq * 4)))
    key = kind + "|" + (midi if inst.kind == "drumkit" else midi) + "|" + secs2 + "|" + extra.join(",") + "|" + (1 if inst.opts else 0)
    let b = cache.get(key)
    if b:
        cache.delete(key)
        cache.set(key, b)
        return {"buf": b, "rate": 1}
    let data
    try:
        data = suaveSamples(kind, freq, secs2, extra)
    except Exception as e:
        A.lastError = e
        data = Float32Array(Math.round(secs2 * RATE))
    if not data.length:
        data = Float32Array(100)
    b = ctx.createBuffer(1, data.length, RATE)
    b.getChannelData(0).set(data)
    cache.set(key, b)
    if cache.size > 500:
        cache.delete(cache.keys().next().value)
    return {"buf": b, "rate": 1}
A.noteBuffer = note_buffer
def has_note():
    return not not SV
A.hasNote = has_note
def fire_2(t, midi, secs, vel, when, hold):
    # start a note now (or at `when`); returns a stop function
    nb = A.noteBuffer(t, midi, secs)
    if not nb:
        return None
    g = node(t)
    src = ctx.createBufferSource()
    src.buffer = nb.buf
    src.playbackRate.value = nb.rate
    v = ctx.createGain()
    at = ctx.currentTime if when == None else when
    v.gain.value = Math.max(0.02, vel)
    src.connect(v)
    v.connect(g.gain)
    ends = at + nb.buf.duration / nb.rate
    inst = A.byId[t.inst]
    if inst and inst.kind == "sampler":
        stopAt = at + secs
        fade = 0.03
        v.gain.setValueAtTime(vel, Math.max(at, stopAt - fade))
        v.gain.linearRampToValueAtTime(0, stopAt)
        ends = Math.min(ends, stopAt)
    src.start(at)
    src.stop(ends + 0.05)
    def fn_when2(when2):
        w = ctx.currentTime if when2 == None else when2
        try:
            v.gain.cancelScheduledValues(w)
            v.gain.setValueAtTime(v.gain.value, w)
            v.gain.linearRampToValueAtTime(0, w + 0.06)
            src.stop(w + 0.08)
        except Exception as e:
            # already over
            pass
    return fn_when2
A.fire = fire_2
def click_2(when, accent):
    A.ctx()
    o = ctx.createOscillator()
    g = ctx.createGain()
    o.frequency.value = 1500 if accent else 1000
    g.gain.setValueAtTime(0.0001, when)
    g.gain.exponentialRampToValueAtTime(0.5 if accent else 0.32, when + 0.002)
    g.gain.exponentialRampToValueAtTime(0.0001, when + 0.05)
    o.connect(g)
    g.connect(master)
    o.start(when)
    o.stop(when + 0.06)
A.click = click_2
# ---------- the clock ----------
P = {"playing": False, "t0": 0, "from": 0, "sched": 0, "timer": 0, "proj": None, "loop": True, "metro": False, "onStop": None}
A.state = P
def spb(p):
    return 60 / p.bpm
def lenBeats(p):
    return p.bars * 4
def beat_2():
    if not P.playing:
        return P.from
    len = lenBeats(P.proj)
    vb = (ctx.currentTime - P.t0) / spb(P.proj)
    return vb % len if P.loop else Math.min(len, vb)
A.beat = beat_2
def start_2(proj, from_, opts):
    A.stop(True)
    A.ctx()
    P.proj = proj
    P.loop = not not (opts and opts.loop)
    P.metro = not not (opts and opts.metro)
    P.onStop = opts and opts.onStop
    P.from = from_ or 0
    P.playing = True
    P.t0 = ctx.currentTime + 0.08 - P.from * spb(proj)
    P.sched = P.from
    A.updateTracks(proj.tracks)
    tick()
    P.timer = setInterval(tick, 25)
A.start = start_2
def retime_2(oldBpm, newBpm):
    if not P.playing:
        return
    vb = (ctx.currentTime - P.t0) / (60 / oldBpm)
    P.t0 = ctx.currentTime - vb * (60 / newBpm)
A.retime = retime_2
def stop_2(quiet):
    if not P.playing:
        return
    clearInterval(P.timer)
    b = A.beat()
    P.playing = False
    P.from = b if P.loop or True else b
    for g in graph.values():
        g.gain.gain.cancelScheduledValues(ctx.currentTime)
    def each_f(f):
        return f()
    live.forEach(each_f)
    live.clear()
    if not quiet and P.onStop:
        P.onStop()
A.stop = stop_2
live = Set()
def tick():
    p = P.proj
    s = spb(p)
    len = lenBeats(p)
    now = ctx.currentTime
    to = (now + 0.14 - P.t0) / s
    if not P.loop and P.sched >= len:
        if now - P.t0 > len * s + 0.1:
            A.stop()
        return
    end = to if P.loop else Math.min(to, len)
    from_ = P.sched
    if end <= from_:
        return
    cfor let k = Math.floor(from_ / len); k * len < end; k += 1:
        base = k * len
        if P.metro:
            cfor let b = Math.ceil(Math.max(0, from_ - base)); base + b < end and b < len; b += 1:
                if base + b >= from_:
                    A.click(P.t0 + (base + b) * s, b % 4 == 0)
        for t in p.tracks:
            for n in t.notes:
                at = base + n.s
                if at < from_ or at >= end:
                    continue
                stop = A.fire(t, n.p, n.l * s, 0.8 if n.v == None else n.v, P.t0 + at * s)
                if stop:
                    live.add(stop)
    P.sched = end
    if live.size > 400:
        live.clear()
# ---------- WAV ----------
def wav_bytes(chs, rate):
    n = chs[0].length
    c = chs.length
    buf = ArrayBuffer(44 + n * c * 2)
    dv = DataView(buf)
    def w(o, s):
        cfor let i = 0; i < s.length; i += 1:
            dv.setUint8(o + i, s.charCodeAt(i))
    w(0, "RIFF")
    dv.setUint32(4, 36 + n * c * 2, True)
    w(8, "WAVE")
    w(12, "fmt ")
    dv.setUint32(16, 16, True)
    dv.setUint16(20, 1, True)
    dv.setUint16(22, c, True)
    dv.setUint32(24, rate, True)
    dv.setUint32(28, rate * c * 2, True)
    dv.setUint16(32, c * 2, True)
    dv.setUint16(34, 16, True)
    w(36, "data")
    dv.setUint32(40, n * c * 2, True)
    o = 44
    for i in range(n):
        for j in range(c):
            dv.setInt16(o, Math.round(Math.max(-1, Math.min(1, chs[j][i])) * 32767), True)
            o += 2
    return Uint8Array(buf)
A.wavBytes = wav_bytes
# mix the whole song offline (the same maths as playing): returns { left, right }
def mixdown_2(proj, onProgress):
    A.ctx()
    def any_t_2(t):
        return t.solo
    s = spb(proj)
    secs = lenBeats(proj) * s + 2.5
    N = Math.round(secs * RATE)
    L = Float32Array(N)
    R = Float32Array(N)
    solo = proj.tracks.some(any_t_2)
    done = 0
    def reduce_a(a, t):
        return a + t.notes.length
    total = proj.tracks.reduce(reduce_a, 0) or 1
    for t in proj.tracks:
        on = not t.mute and (not solo or t.solo)
        if not on:
            done += t.notes.length
            continue
        pan = Math.max(-1, Math.min(1, t.pan or 0))
        gl = Math.cos((pan + 1) * Math.PI / 4) * t.vol
        gr = Math.sin((pan + 1) * Math.PI / 4) * t.vol
        for n in t.notes:
            done += 1
            nb = A.noteBuffer(t, n.p, n.l * s)
            if not nb:
                continue
            d = nb.buf.getChannelData(0)
            vel = 0.8 if n.v == None else n.v
            start = Math.round(n.s * s * RATE)
            inst = A.byId[t.inst]
            cut = Math.round(n.l * s * RATE) if inst and inst.kind == "sampler" else Infinity
            count = Math.min(Math.floor(d.length / nb.rate), cut)
            cfor let i = 0; i < count and start + i < N; i += 1:
                let x
                if nb.rate == 1:
                    x = d[i]
                else:
                    pos = i * nb.rate
                    i0 = Math.floor(pos)
                    fr = pos - i0
                    x = d[i0] * (1 - fr) + (d[i0 + 1] or 0) * fr
                if cut != Infinity and count - i < 1300:
                    x *= (count - i) / 1300
                x *= vel
                L[start + i] += x * gl * Math.SQRT2
                R[start + i] += x * gr * Math.SQRT2
            if onProgress and done % 8 == 0:
                onProgress(done / total)
    pk = 0
    for i in range(N):
        pk = Math.max(pk, Math.abs(L[i]), Math.abs(R[i]))
    k = 0.98 / pk if pk > 0.98 else 1
    if k != 1:
        for i in range(N):
            L[i] *= k
            R[i] *= k
    end = N
    while end > 1000 and Math.abs(L[end - 1]) < 0.0005 and Math.abs(R[end - 1]) < 0.0005:
        end -= 1
    return {"left": L.subarray(0, end), "right": R.subarray(0, end)}
A.mixdown = mixdown_2
def buffer_to_b64_wav(buf):
    chs = []
    cfor let i = 0; i < buf.numberOfChannels; i += 1:
        chs.push(buf.getChannelData(i))
    bytes = A.wavBytes(chs, buf.sampleRate)
    s = ""
    for i in range(0, bytes.length, 32768):
        s += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
    return btoa(s)
A.bufferToB64Wav = buffer_to_b64_wav
async def b64_to_buffer(b64):
    A.ctx()
    bin = atob(b64)
    u = Uint8Array(bin.length)
    for i in range(bin.length):
        u[i] = bin.charCodeAt(i)
    return ctx.decodeAudioData(u.buffer)
A.b64ToBuffer = b64_to_buffer
async def decode_2(arrayBuffer):
    A.ctx()
    return ctx.decodeAudioData(arrayBuffer)
A.decode = decode_2
def clear_cache():
    return cache.clear()
A.clearCache = clear_cache
