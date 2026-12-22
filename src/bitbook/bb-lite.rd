# radix: js wrap
# =====================================================================
# BeepBox songs outside Bitbook (Omicron pages + exports)! The same chips
# Bitbook makes (data-bb-song / data-bb-z) play and stop when clicked,
# and BitLang's skill(skill="beepbox", ...) can build new ones!
# Bitbook has its own player, so this file steps aside there.
# =====================================================================
use strict
if typeof(window.bbToggleChip) == "function":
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
    def fn_resolve(resolve, reject):
        s = document.createElement("script")
        s.src = SRC
        def fn():
            if window.beepbox and window.beepbox.Synth:
                lib = window.beepbox
                resolve(lib)
            else:
                loading = None
                reject(new Error("synth missing"))
        s.onload = fn
        def fn_2():
            loading = None
            s.remove()
            reject(new Error("synth load failed"))
        s.onerror = fn_2
        document.head.appendChild(s)
    loading = new Promise(fn_resolve)
    return loading
# link / player link / bare data -> song data candidates (same rules as Bitbook)
def candidates(raw):
    s = String(raw or "").trim()
    if s.indexOf("#") == -1 and regex(r"%23", "i").test(s):
        try:
            s = decodeURIComponent(s)
        except Exception as e:
            pass
    h = s.indexOf("#")
    if h != -1:
        s = s.slice(h + 1)
    elif regex(r"^<?https?:\/\/", "i").test(s):
        return []
    s = s.replace(regex(r"[\r\n\t]+", "g"), "")
    if regex(r"^[a-z]+=", "").test(s):
        let song = ""
        def each_p(p):
            if p.indexOf("song=") == 0:
                song = p.slice(5)
        s.split(regex(r"&(?=[a-z]+=)", "g")).forEach(each_p)
        s = song
    trimmed = s.replace(regex("[\\s>)\\]\"'`]+$", ""), "")
    out = []
    def each_c(c):
        c = c.trim()
        def each_v(v):
            if v and out.indexOf(v) == -1:
                out.push(v)
        [c.replace(regex(r" ", "g"), "%20"), c.replace(regex(r" ", "g"), "")].forEach(each_v)
    [s, trimmed].forEach(each_c)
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
    def then_buf(buf):
        return new Uint8Array(buf)
    return new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer().then(then_buf)
def packSong(data):
    if typeof(CompressionStream) != "function":
        return Promise.resolve({"attr": "data-bb-song", "value": data})
    def then_z(z):
        b64 = bytesToB64(z)
        return {"attr": "data-bb-z", "value": b64} if b64.length < data.length else {"attr": "data-bb-song", "value": data}
    def on_error():
        return {"attr": "data-bb-song", "value": data}
    return pipe(new TextEncoder().encode(data), new CompressionStream("deflate-raw")).then(then_z).catch(on_error)
def chipData(chip):
    z = chip.getAttribute("data-bb-z")
    if not z:
        return Promise.resolve(chip.getAttribute("data-bb-song") or "")
    if typeof(DecompressionStream) != "function":
        return Promise.reject(new Error("no DecompressionStream"))
    def then_b(b):
        return new TextDecoder().decode(b)
    return pipe(b64ToBytes(z), new DecompressionStream("deflate-raw")).then(then_b)
def buildChip(packed, label):
    chip = document.createElement("span")
    chip.className = "bb-chip"
    chip.setAttribute("contenteditable", "false")
    chip.setAttribute(packed.attr, packed.value)
    chip.setAttribute("data-bb-id", "bb" + Date.now().toString(36) + Math.random().toString(36).slice(2, 6))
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
    my = (++token)
    owner = chip
    window.bbOwner = chip
    setState(chip, True)
    def then_d(d):
        if String(d).charAt(0) == "J":
            raise new Error("JukeBox songs only play in Bitbook")
        def then_bb(bb):
            return [bb, d]
        return loadSynth().then(then_bb)
    def then_both(both):
        if my != token:
            return
        bb = both[0]
        d = both[1]
        song = new bb.Song(d)
        if not song.channels or not song.channels.length:
            raise new Error("unreadable")
        if not synth:
            synth = new bb.Synth(d)
        else:
            synth.setSong(d)
        synth.snapToStart()
        synth.play()
    def on_error_2(err):
        if my == token:
            stop()
        raise err
    return Promise.resolve(dataP).then(then_d).then(then_both).catch(on_error_2)
def toggle(chip):
    if owner == chip:
        stop()
        return
    def on_error_3():
        try:
            chip.classList.add("bb-error")
            def later():
                chip.classList.remove("bb-error")
            setTimeout(later, 1200)
        except Exception as e:
            pass
    play(chipData(chip), chip).catch(on_error_3)
window.bbSongCandidates = candidates
window.bbPackSong = packSong
window.bbBuildChip = buildChip
window.bbToggleChip = toggle
window.bbStop = stop
window.bbOwner = None
if window.BitLang and not window.BitLang.host:
    def fn_name(name, sk):
        c = candidates(sk.get)
        if not c.length:
            return Promise.reject(new Error("No song data in that link (copy the full link with the # part)"))
        def then_packed(packed):
            return buildChip(packed, sk.label or "BeepBox Song").outerHTML
        return packSong(c[0]).then(then_packed)
    window.BitLang.host = {"skill": fn_name}
def on_mousedown(e):
    if e.target.closest and e.target.closest(".bb-chip"):
        e.preventDefault()
document.addEventListener("mousedown", on_mousedown)
def on_click(e):
    chip = e.target.closest and e.target.closest(".bb-chip")
    if not chip:
        return
    e.preventDefault()
    toggle(chip)
document.addEventListener("click", on_click)
