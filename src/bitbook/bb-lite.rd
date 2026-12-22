# radix: js wrap
# =====================================================================
# BeepBox songs outside Bitbook (Omicron pages + exports)! The same chips
# Bitbook makes (data-bb-song / data-bb-z) play and stop when clicked,
# and BitLang's skill(skill="beepbox", ...) can build new ones!
# Bitbook has its own player, so this file steps aside there.
# =====================================================================
js("'use strict'")
if (typeof(window.bbToggleChip)) == "function":
    return
SRC = window.BB_SYNTH_URL or "abyssbox_synth.min.js?v=20261219p"
lib = None
loading = None
synth = None
owner = None
token = 0
def loadSynth():
    if lib:
        return Promise.resolve(lib)
    if loading:
        return loading
    def _cbrwu8_1(resolve, reject):
        s = document.createElement("script")
        s.src = SRC
        def _cbrwu8_2():
            if window.beepbox and window.beepbox.Synth:
                lib = window.beepbox
                resolve(lib)
            else:
                loading = None
                reject(new Error("synth missing"))
        s.onload = _cbrwu8_2
        def _cbrwu8_3():
            loading = None
            s.remove()
            reject(new Error("synth load failed"))
        s.onerror = _cbrwu8_3
        document.head.appendChild(s)
    loading = new Promise(_cbrwu8_1)
    return loading
# link / player link / bare data -> song data candidates (same rules as Bitbook)
def candidates(raw):
    s = String(raw or "").trim()
    if (s.indexOf("#") == (-1)) and regex("%23", "i").test(s):
        try:
            s = decodeURIComponent(s)
        except Exception as e:
            pass
    h = s.indexOf("#")
    if h != (-1):
        s = s.slice(h + 1)
    elif regex("^<?https?:\\/\\/", "i").test(s):
        return []
    s = s.replace(regex("[\\r\\n\\t]+", "g"), "")
    if regex("^[a-z]+=", "").test(s):
        let song = ""
        def _cbrwu8_4(p):
            if p.indexOf("song=") == 0:
                song = p.slice(5)
        s.split(regex("&(?=[a-z]+=)", "g")).forEach(_cbrwu8_4)
        s = song
    trimmed = s.replace(regex("[\\s>)\\]\"'`]+$", ""), "")
    out = []
    def _cbrwu8_5(c):
        c = c.trim()
        def _cbrwu8_6(v):
            if v and (out.indexOf(v) == (-1)):
                out.push(v)
        [c.replace(regex(" ", "g"), "%20"), c.replace(regex(" ", "g"), "")].forEach(_cbrwu8_6)
    [s, trimmed].forEach(_cbrwu8_5)
    return out
def bytesToB64(bytes):
    bin = ""
    cfor let i = 0; i < bytes.length; i += 0x8000:
        bin += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
    return btoa(bin)
def b64ToBytes(b64):
    bin = atob(b64)
    b = new Uint8Array(bin.length)
    cfor let i = 0; i < bin.length; i += 1:
        b[i] = bin.charCodeAt(i)
    return b
def pipe(bytes, stream):
    def _cbrwu8_7(buf):
        return new Uint8Array(buf)
    return new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer().then(_cbrwu8_7)
def packSong(data):
    if (typeof(CompressionStream)) != "function":
        return Promise.resolve({"attr": "data-bb-song", "value": data})
    def _cbrwu8_8(z):
        b64 = bytesToB64(z)
        return {"attr": "data-bb-z", "value": b64} if (b64.length < data.length) else {"attr": "data-bb-song", "value": data}
    def _cbrwu8_9():
        return {"attr": "data-bb-song", "value": data}
    return pipe(new TextEncoder().encode(data), new CompressionStream("deflate-raw")).then(_cbrwu8_8).catch(_cbrwu8_9)
def chipData(chip):
    z = chip.getAttribute("data-bb-z")
    if not z:
        return Promise.resolve(chip.getAttribute("data-bb-song") or "")
    if (typeof(DecompressionStream)) != "function":
        return Promise.reject(new Error("no DecompressionStream"))
    def _cbrwu8_10(b):
        return new TextDecoder().decode(b)
    return pipe(b64ToBytes(z), new DecompressionStream("deflate-raw")).then(_cbrwu8_10)
def buildChip(packed, label):
    chip = document.createElement("span")
    chip.className = "bb-chip"
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute(packed.attr, packed.value)
    chip.setAttribute("data-bb-id", ("bb" + Date.now().toString(36)) + Math.random().toString(36).slice(2, 6))
    chip.title = "Click to play / stop"
    icon = document.createElement("span")
    icon.className = "bb-chip-icon"
    icon.setAttribute("aria-hidden", "true")
    text = document.createElement("span")
    text.className = "bb-chip-text"
    text.textContent = label or "BeepBox Song"
    chip.appendChild(icon)
    chip.appendChild(text)
    return chip
def setState(chip, on):
    try:
        if chip and chip.classList:
            chip.classList.toggle("bb-playing", on)
    except Exception as e:
        pass
def stop():
    token += 1
    try:
        if synth:
            synth.pause()
            synth.snapToStart()
    except Exception as e:
        pass
    was = owner
    owner = None
    window.bbOwner = None
    setState(was, False)
def play(dataP, chip):
    stop()
    js(r"""const my = ++token;""")
    declare my
    owner = chip
    window.bbOwner = chip
    setState(chip, True)
    def _cbrwu8_11(d):
        if String(d).charAt(0) == "J":
            raise new Error("JukeBox songs only play in Bitbook")
        def _cbrwu8_12(bb):
            return [bb, d]
        return loadSynth().then(_cbrwu8_12)
    def _cbrwu8_13(both):
        if my != token:
            return
        bb = both[0]
        d = both[1]
        song = new bb.Song(d)
        if (not song.channels) or (not song.channels.length):
            raise new Error("unreadable")
        if not synth:
            synth = new bb.Synth(d)
        else:
            synth.setSong(d)
        synth.snapToStart()
        synth.play()
    def _cbrwu8_14(err):
        if my == token:
            stop()
        raise err
    return Promise.resolve(dataP).then(_cbrwu8_11).then(_cbrwu8_13).catch(_cbrwu8_14)
def toggle(chip):
    if owner == chip:
        stop()
        return
    def _cbrwu8_15():
        try:
            chip.classList.add("bb-error")
            def _cbrwu8_16():
                chip.classList.remove("bb-error")
            setTimeout(_cbrwu8_16, 1200)
        except Exception as e:
            pass
    play(chipData(chip), chip).catch(_cbrwu8_15)
window.bbSongCandidates = candidates
window.bbPackSong = packSong
window.bbBuildChip = buildChip
window.bbToggleChip = toggle
window.bbStop = stop
window.bbOwner = None
if window.BitLang and (not window.BitLang.host):
    def _cbrwu8_17(name, sk):
        c = candidates(sk.get)
        if not c.length:
            return Promise.reject(new Error("No song data in that link (copy the full link with the # part)"))
        def _cbrwu8_18(packed):
            return buildChip(packed, sk.label or "BeepBox Song").outerHTML
        return packSong(c[0]).then(_cbrwu8_18)
    window.BitLang.host = {"skill": _cbrwu8_17}
def _cbrwu8_19(e):
    if e.target.closest and e.target.closest(".bb-chip"):
        e.preventDefault()
document.addEventListener("mousedown", _cbrwu8_19)
def _cbrwu8_20(e):
    chip = e.target.closest and e.target.closest(".bb-chip")
    if not chip:
        return
    e.preventDefault()
    toggle(chip)
document.addEventListener("click", _cbrwu8_20)
