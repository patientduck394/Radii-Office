# radix: js wrap
# Phosphor UI sounds! Tiny dependency-free Web Audio synthesizer, no audio files!
ctx = None
master = None
muted = False
try:
    muted = localStorage.getItem("phosphor_muted") == "1"
except Exception as e:
    pass
def ensureCtx():
    try:
        if ctx:
            if ctx.state == "suspended":
                def _cb1925_1():
                    pass
                ctx.resume().catch(_cb1925_1)
            return ctx
        var AC = window.AudioContext or window.webkitAudioContext
        if not AC:
            return None
        ctx = new AC()
        master = ctx.createGain()
        master.gain.value = 0.5
        master.connect(ctx.destination)
        if ctx.state == "suspended":
            def _cb1925_2():
                pass
            ctx.resume().catch(_cb1925_2)
        return ctx
    except Exception as e:
        return None
def blip(freq, dur, type, vol, delay):
    if muted:
        return
    ac = ensureCtx()
    if (not ac) or (not master):
        return
    try:
        var t0 = ac.currentTime + (delay or 0)
        var osc = ac.createOscillator()
        var g = ac.createGain()
        osc.type = type or "sine"
        osc.frequency.setValueAtTime(Math.max(30, freq or 600), t0)
        g.gain.setValueAtTime(0.0001, t0)
        g.gain.exponentialRampToValueAtTime(Math.max(0.001, vol or 0.15), t0 + 0.012)
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + (dur or 0.08))
        osc.connect(g)
        g.connect(master)
        osc.start(t0)
        osc.stop((t0 + (dur or 0.08)) + 0.05)
    except Exception as e:
        pass
def sweep(from_, to, dur, type, vol, delay):
    if muted:
        return
    ac = ensureCtx()
    if (not ac) or (not master):
        return
    try:
        var t0 = ac.currentTime + (delay or 0)
        var osc = ac.createOscillator()
        var g = ac.createGain()
        osc.type = type or "sine"
        osc.frequency.setValueAtTime(Math.max(30, from_), t0)
        osc.frequency.exponentialRampToValueAtTime(Math.max(30, to), t0 + dur)
        g.gain.setValueAtTime(0.0001, t0)
        g.gain.exponentialRampToValueAtTime(Math.max(0.001, vol or 0.15), t0 + 0.012)
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur)
        osc.connect(g)
        g.connect(master)
        osc.start(t0)
        osc.stop((t0 + dur) + 0.05)
    except Exception as e:
        pass
# Compatibility hook for keydown.js applets! They call playAeroClickSound(freq, dur)!
def playAeroClickSound(freq, dur):
    blip(freq or 700, dur or 0.06, "triangle", 0.12, 0)
SOUND_ON_SVG = "<svg class=\"btn-icon\" xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M18.778 19.778c4.295-4.296 4.295-11.26 0-15.556m-2.333 12.222c2.42-2.42 2.42-6.468 0-8.888M13.111 22V2C9.222 2 9.384 5.773 6.333 7.006C4.713 7.66 2 7.666 2 7.666v8.667s2.715-.08 4.333.578C9.4 18.157 9.223 22 13.111 22\" /></svg>"
SOUND_OFF_SVG = "<svg class=\"btn-icon\" xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M13.111 22V2C9.222 2 9.384 5.773 6.333 7.006C4.713 7.66 2 7.666 2 7.666v8.667s2.715-.08 4.333.578C9.4 18.157 9.223 22 13.111 22M17 9.5l2.5 2.5m0 0l2.5 2.5M19.5 12L22 9.5M19.5 12L17 14.5\" /></svg>"
def _cb1925_3():
    blip(700, 0.05, "triangle", 0.12, 0)
def _cb1925_4():
    sweep(500, 750, 0.09, "sine", 0.14, 0)
def _cb1925_5():
    sweep(650, 420, 0.09, "sine", 0.12, 0)
def _cb1925_6():
    blip(520, 0.07, "sine", 0.16, 0)
    blip(780, 0.09, "sine", 0.16, 0.07)
def _cb1925_7():
    blip(880, 0.07, "triangle", 0.12, 0)
    blip(660, 0.09, "triangle", 0.12, 0.07)
def _cb1925_8():
    blip(523, 0.08, "sine", 0.14, 0)
    blip(659, 0.08, "sine", 0.14, 0.08)
    blip(784, 0.1, "sine", 0.14, 0.16)
def _cb1925_9():
    sweep(420, 240, 0.14, "sine", 0.12, 0)
def _cb1925_10():
    blip(660, 0.08, "sine", 0.15, 0)
    blip(880, 0.12, "sine", 0.15, 0.08)
def _cb1925_11():
    blip(200, 0.18, "sawtooth", 0.1, 0)
def _cb1925_12():
    sweep(500, 800, 0.08, "triangle", 0.12, 0)
def _cb1925_13():
    sweep(600, 950, 0.12, "sine", 0.13, 0)
def _cb1925_14():
    blip(988, 0.09, "sine", 0.16, 0)
    blip(1319, 0.12, "sine", 0.16, 0.09)
def _cb1925_15():
    blip(740, 0.08, "sine", 0.13, 0)
    blip(988, 0.1, "sine", 0.13, 0.08)
PRESETS = {"click": _cb1925_3, "open": _cb1925_4, "close": _cb1925_5, "send": _cb1925_6, "receive": _cb1925_7, "join": _cb1925_8, "leave": _cb1925_9, "success": _cb1925_10, "error": _cb1925_11, "toggle": _cb1925_12, "theme": _cb1925_13, "mention": _cb1925_14, "connect": _cb1925_15}
def playUiSound(name):
    try:
        var fn = PRESETS[String(name or "click")]
        if fn:
            fn()
        else:
            blip(700, 0.05, "triangle", 0.12, 0)
    except Exception as e:
        pass
def updateSoundButtons():
    try:
        def _cb1925_16(btn):
            btn.innerHTML = SOUND_OFF_SVG if muted else SOUND_ON_SVG
            btn.title = "Unmute sounds!" if muted else "Mute sounds!"
            btn.setAttribute("aria-label", "Unmute sounds!" if muted else "Mute sounds!")
            btn.classList.toggle("muted", muted)
        document.querySelectorAll(".sound-toggle").forEach(_cb1925_16)
    except Exception as e:
        pass
def toggleSound():
    muted = not muted
    try:
        localStorage.setItem("phosphor_muted", "1" if muted else "0")
    except Exception as e:
        pass
    updateSoundButtons()
    if not muted:
        playUiSound("toggle")
    return False
def unlock():
    ensureCtx()
    updateSoundButtons()
# Unlock audio on the first user gesture (browsers require it)!
try:
    window.addEventListener("pointerdown", unlock, {"once": True})
    window.addEventListener("keydown", unlock, {"once": True})
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", updateSoundButtons)
    else:
        updateSoundButtons()
except Exception as e:
    pass
window.playAeroClickSound = playAeroClickSound
window.playUiSound = playUiSound
window.toggleSound = toggleSound
def _cb1925_17():
    return muted
window.isMuted = _cb1925_17
