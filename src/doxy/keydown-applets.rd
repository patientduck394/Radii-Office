# radix: js wrap
# =====================================================================
# Keydown Applets! The little working chips of Keydown (~VD~volume~VD~ is a dial you click, ~BC~power~BC~ a battery
# that drains, ~SR~rate~SR~ stars that light up, clocks, switches, progress bars...).
#
# Keydown turns ~VD~volume~VD~ into a plain styled word, so this file finishes the job in Writeout and Bitbook:
# every applet chip that appears in the page (typed, loaded from a file, switched from Source to View...) gets its
# real insides (the knob, the battery cells, the stars...) and a click that works, with the same sounds and steps
# as the Keydown engine in Phosphor. The words stay the source: an applet saves back as ~VD~volume~VD~.
#
# window.KdApplets.hydrate(root)   makes every applet inside root (or root itself) work
# =====================================================================
use strict
# the first class of each applet chip says what it is
KIND = {"applet-foldout-tab": "foldout", "applet-aqua-switch": "toggle", "applet-state-button": "state", "applet-volume-dial": "volume", "applet-battery-cell": "battery", "applet-calendar-desk": "calendar", "applet-star-rating": "stars", "applet-counter-badge": "counter", "applet-security-latch": "latch", "applet-playback-ribbon": "playback", "applet-cpu-gauge": "cpu", "applet-stepper-mesh": "stepper", "applet-hydro-orb": "hydro", "applet-lock-slider": "lockslider", "applet-gadget-clock": "gadclock", "applet-metal-trigger": "metal", "applet-inset-check": "inset", "dev-chip-hex": "hex", "av-chip-signal": "signal", "megachip-circuit-node": "circuit", "jr-chip-voice-tag": "voice", "jr-chip-wax-stamp": "wax", "applet-neon-node": "neon", "applet-latch-toggle": "latchtoggle", "applet-gadget-system-clock": "sysclock", "jr-progress-capsule": "prog", "jr-dot-matrix": "dots", "jr-latch-lock": "latchlock"}
def map_c(c):
    return "." + c
SEL = Object.keys(KIND).map(map_c).join(",")
MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"]
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String("" if s == None else s).replace(regex(r'[&<>"]', "g"), replace_c)
def blip(f, d):
    try:
        if typeof(window.playAeroClickSound) == "function":
            window.playAeroClickSound(f, d)
    except Exception as e:
        pass
timers = new Set()
# what is inside each kind of applet (the label is the words you wrote)
def inner(kind, label, st):
    L = esc(label)
    switch kind:
        case "toggle":
            return "<span>" + L + "</span><div class=\"switch-pill\"></div>"
        case "state":
            return L
        case "volume":
            return "<span>" + L + ": " + (st.kdLevel or "0") + "%</span><div class=\"dial-knob\"" + (" style=\"transform:rotate(" + parseInt(st.kdLevel, 10) / 100 * 270 + "deg)\"" if st.kdLevel else "") + "></div>"
        case "battery":
            block:
                const cap = parseInt(st.kdCap or "3", 10)
                let cells = ""
                cfor let i = 0; i < 3; i += 1:
                    cells += "<div class=\"juice-block" + ("" if i < cap else " drain") + "\"></div>"
                return "<span>" + L + "</span><div class=\"battery-juice-grid\">" + cells + "</div>"
        case "calendar":
            block:
                const now = new Date()
                return "<div class=\"cal-deck-top\">" + MONTHS[now.getMonth()] + "</div><div class=\"cal-deck-body\">" + now.getDate() + "</div>"
        case "stars":
            block:
                const r = parseInt(st.kdRating or "0", 10)
                let out = "<span style=\"margin-right:6px;\">" + L + "</span>"
                cfor let i = 0; i < 3; i += 1:
                    out += "<span class=\"rating-star-node" + (" star-glow" if i < r else "") + "\">★</span>"
                return out
        case "counter":
            return "<span>" + L + "</span><div class=\"badge-count-orb\">" + (st.kdCount or "0") + "</div>"
        case "latch":
            block:
                const locked = st.kdLocked != "0"
                return "<span class=\"latch-icon-frame\">" + ("🔒" if locked else "🔓") + "</span> <span>" + L + ": " + ("LOCKED" if locked else "OPEN") + "</span>"
        case "playback":
            return "<span>" + L + "</span><div class=\"playback-track-bar\"><div class=\"playback-fill-fluid\" style=\"width:" + (st.kdPct or "0") + "%\"></div></div>"
        case "cpu":
            return "<div class=\"gauge-needle-vector\"></div>"
        case "stepper":
            return "<span>" + L + ": " + (st.kdVal or "1") + "</span><div class=\"stepper-arrow-box\">▲<br>▼</div>"
        case "hydro":
            return "<div class=\"hydro-sphere\"></div> <span>" + L + ": " + (st.kdHydro or "SAFE") + "</span>"
        case "lockslider":
            return "<span>" + L + "</span><div class=\"slider-chassis\"><div class=\"slider-handle-metal\"></div></div>"
        case "gadclock":
            return "<div class=\"clock-hand-vector\"></div>"
        case "sysclock":
            return "<div class=\"gadget-clock-hand\"></div>"
        case "metal":
            return "<span>" + ("■ " if st.kdPlaying == "1" else "▶ ") + L + "</span>"
        case "inset":
            return "<div class=\"check-cavity-box\"></div> <span>" + L + "</span>"
        case "hex":
            return "<div class=\"hex-color-orb\" style=\"background-color: " + L + ";\"></div> <span>" + L + "</span>"
        case "signal":
            return "<div class=\"signal-ping-orb\"></div> <span>" + L + ": " + ("CONNECTED" if st.kdOn != "0" else "DISCONNECT") + "</span>"
        case "circuit":
            return "<div class=\"node-dot\"></div> <span>" + L + "</span>"
        case "voice":
            return "<span>" + ("⏳ PLAYING: " if st.kdPlaying == "1" else "🔊 PLAY DICTATION: ") + L + "</span>"
        case "neon":
            return "<div class=\"neon-node-sphere\"></div> <span>" + L + ": " + (st.kdNeon or "INFO") + "</span>"
        case "latchtoggle":
            return "<span>" + L + "</span><div class=\"latch-track-chassis\"><div class=\"latch-slider-handle\"></div></div>"
        case "prog":
            return "<span>" + L + "</span><div class=\"capsule-fluid-bar\"><div class=\"capsule-fluid-fill\" style=\"width:" + (st.kdFill or "35") + "%\"></div></div>"
        case "dots":
            block:
                const r = parseInt(st.kdRating or "0", 10)
                let out = "<span style=\"margin-right:6px;\">" + L + "</span>"
                cfor let i = 0; i < 3; i += 1:
                    out += "<div class=\"matrix-bead" + (" bead-glow" if i < r else "") + "\"></div>"
                return out
        case "latchlock":
            return "<div class=\"latch-bolt\"></div> <span>" + L + "</span>"
        default:
            return L
def kindOf(el):
    for c in el.classList:
        if KIND[c]:
            return KIND[c]
    return ""
# one applet chip: its kind, its words, its insides. A chip that already has them is left alone
def make(el):
    if el.getAttribute("data-kd") or not el.isConnected:
        return
    kind = kindOf(el)
    if not kind:
        return
    # chips the old typing path built have their own click code: a fresh copy of the chip starts clean, so it never counts twice
    if el.children.length:
        const fresh = el.cloneNode(False)
        fresh.textContent = el.textContent
        el.replaceWith(fresh)
        el = fresh
    label = el.textContent.replace(regex(r"[​]", "g"), "").trim()
    el.setAttribute("data-kd", kind)
    el.setAttribute("data-label", label)
    el.setAttribute("data-kd-cls", el.className)
    # what it was made as (clicks change its classes, but it must still save as the same tag)
    el.setAttribute("contenteditable", "false")
    el.innerHTML = inner(kind, label, el.dataset)
def hydrate(root):
    root = root or document.body
    if not root or root.nodeType != 1:
        return
    if root.matches and root.matches(SEL):
        make(root)
    root.querySelectorAll(SEL).forEach(make)
# a click, the same steps as the engine in Phosphor
def click(el):
    kind = el.getAttribute("data-kd")
    label = el.getAttribute("data-label") or ""
    st = el.dataset
    switch kind:
        case "toggle":
            el.classList.toggle("turned-on")
            blip(650, 0.08)
            break
        case "foldout":
            blip(500, 0.15)
            break
        case "state":
            if el.classList.contains("state-green"):
                blip(400, 0.12)
                el.classList.remove("state-green")
                el.classList.add("state-red")
            else:
                blip(650, 0.08)
                el.classList.remove("state-red")
                el.classList.add("state-green")
            break
        case "volume":
            block:
                const lv = (parseInt(st.kdLevel or "0", 10) + 25) % 125
                st.kdLevel = String(lv)
                const knob = el.querySelector(".dial-knob")
                if knob:
                    knob.style.transform = "rotate(" + lv / 100 * 270 + "deg)"
                const sp = el.querySelector("span")
                if sp:
                    sp.textContent = label + ": " + lv + "%"
                blip(400 + lv * 2, 0.08)
                break
        case "battery":
            block:
                let cap = parseInt(st.kdCap or "3", 10)
                cap = 3 if cap == 0 else cap - 1
                st.kdCap = String(cap)
                blip(300 + cap * 100, 0.1)
                def each_b(b, i):
                    b.classList.toggle("drain", i >= cap)
                el.querySelectorAll(".juice-block").forEach(each_b)
                break
        case "calendar":
            blip(700, 0.05)
            break
        case "stars":
            block:
                const r = (parseInt(st.kdRating or "0", 10) + 1) % 4
                st.kdRating = String(r)
                blip(600 + r * 50, 0.06)
                def each_s(s, i):
                    s.classList.toggle("star-glow", i < r)
                el.querySelectorAll(".rating-star-node").forEach(each_s)
                break
        case "counter":
            block:
                const n = parseInt(st.kdCount or "0", 10) + 1
                st.kdCount = String(n)
                blip(800, 0.05)
                const orb = el.querySelector(".badge-count-orb")
                if orb:
                    orb.textContent = String(n)
                break
        case "latch":
            block:
                const locked = st.kdLocked != "0"
                st.kdLocked = "0" if locked else "1"
                blip(900 if locked else 350, 0.15 if locked else 0.12)
                el.classList.toggle("latch-unlocked", locked)
                el.innerHTML = inner("latch", label, st)
                break
        case "playback":
            block:
                if st.kdPlaying == "1":
                    st.kdPlaying = "0"
                    blip(400, 0.05)
                    if st.kdTimer:
                        clearInterval(parseInt(st.kdTimer, 10))
                        timers.delete(parseInt(st.kdTimer, 10))
                        del st.kdTimer
                else:
                    st.kdPlaying = "1"
                    blip(600, 0.05)
                    def every_2():
                        p = parseInt(st.kdPct or "0", 10)
                        p = 0 if p >= 100 else p + 2
                        st.kdPct = String(p)
                        const fill = el.querySelector(".playback-fill-fluid")
                        if fill and el.isConnected:
                            fill.style.width = p + "%"
                        else:
                            clearInterval(id)
                            timers.delete(id)
                    const id = setInterval(every_2, 100)
                    st.kdTimer = String(id)
                    timers.add(id)
                break
        case "cpu":
            block:
                const angles = [-90, -45, 0, 45, 90]
                const step = (parseInt(st.kdStep or "0", 10) + 1) % angles.length
                st.kdStep = String(step)
                blip(500 + step * 80, 0.06)
                const n = el.querySelector(".gauge-needle-vector")
                if n:
                    n.style.transform = "rotate(" + angles[step] + "deg)"
                break
        case "stepper":
            block:
                const v = parseInt(st.kdVal or "1", 10) + 1
                st.kdVal = String(v)
                blip(750, 0.04)
                const sp = el.querySelector("span")
                if sp:
                    sp.textContent = label + ": " + v
                break
        case "hydro":
            block:
                const order = ["SAFE", "WARN", "CRIT"]
                const i = (order.indexOf(st.kdHydro or "SAFE") + 1) % 3
                st.kdHydro = order[i]
                blip([700, 550, 350][i], 0.12 if i == 2 else 0.07)
                el.classList.remove("orb-blue", "orb-yellow", "orb-red")
                el.classList.add(["orb-blue", "orb-yellow", "orb-red"][i])
                const sp = el.querySelector("span")
                if sp:
                    sp.textContent = label + ": " + order[i]
                break
        case "lockslider":
            block:
                const open = st.kdOpen == "1"
                st.kdOpen = "0" if open else "1"
                blip(400 if open else 850, 0.08 if open else 0.1)
                el.classList.toggle("unlocked-state", not open)
                break
        case "gadclock", "sysclock":
            blip(700, 0.05)
            break
        case "metal":
            block:
                const playing = st.kdPlaying != "1"
                st.kdPlaying = "1" if playing else "0"
                blip(650 if playing else 450, 0.08)
                el.classList.toggle("trigger-playing", playing)
                el.innerHTML = inner("metal", label, st)
                break
        case "inset":
            el.classList.toggle("box-checked")
            blip(600, 0.05)
            break
        case "hex":
            el.classList.toggle("swatch-active")
            blip(750, 0.05)
            break
        case "signal":
            block:
                const on = st.kdOn != "0"
                st.kdOn = "0" if on else "1"
                blip(300 if on else 800, 0.12 if on else 0.05)
                el.classList.toggle("sig-disconnect", on)
                el.innerHTML = inner("signal", label, st)
                break
        case "circuit":
            blip(750, 0.05)
            break
        case "voice":
            block:
                const playing = st.kdPlaying != "1"
                st.kdPlaying = "1" if playing else "0"
                blip(500 if playing else 350, 0.2)
                el.innerHTML = inner("voice", label, st)
                break
        case "wax":
            blip(250, 0.15)
            break
        case "neon":
            block:
                const order = ["INFO", "WARN", "ALERT"]
                const i = (order.indexOf(st.kdNeon or "INFO") + 1) % 3
                st.kdNeon = order[i]
                blip([750, 550, 350][i], 0.12 if i == 2 else 0.07)
                el.classList.remove("node-cyan", "node-yellow", "node-pink")
                el.classList.add(["node-cyan", "node-yellow", "node-pink"][i])
                const sp = el.querySelector("span")
                if sp:
                    sp.textContent = label + ": " + order[i]
                break
        case "latchtoggle":
            block:
                const active = st.kdActive == "1"
                st.kdActive = "0" if active else "1"
                blip(400 if active else 800, 0.08)
                el.classList.toggle("latch-active-state", not active)
                break
        case "prog":
            block:
                let f = parseInt(st.kdFill or "35", 10)
                f = 15 if f >= 95 else f + 20
                st.kdFill = String(f)
                blip(550 + f, 0.05)
                const fill = el.querySelector(".capsule-fluid-fill")
                if fill:
                    fill.style.width = f + "%"
                break
        case "dots":
            block:
                const r = (parseInt(st.kdRating or "0", 10) + 1) % 4
                st.kdRating = String(r)
                blip(600, 0.05)
                def each_b_2(b, i):
                    b.classList.toggle("bead-glow", i < r)
                el.querySelectorAll(".matrix-bead").forEach(each_b_2)
                break
        case "latchlock":
            block:
                const secure = st.kdSecure == "1"
                st.kdSecure = "0" if secure else "1"
                blip(350 if secure else 850, 0.1)
                el.classList.toggle("latch-secure", not secure)
                break
        default:
            blip(700, 0.05)
def on_click(e):
    el = e.target.closest("[data-kd][data-kd-cls]") if e.target and e.target.closest else None
    if el:
        click(el)
document.addEventListener("click", on_click)
# the clocks tell the time (their hands turn once a minute)
def every_3():
    a = new Date().getSeconds() * 6
    def each_h(h):
        h.style.transform = "rotate(" + a + "deg)"
    document.querySelectorAll(".clock-hand-vector, .gadget-clock-hand").forEach(each_h)
setInterval(every_3, 1000)
# every applet that shows up later (typing, opening a file, View / Visual / Source) gets set up as it arrives
def watch():
    hydrate(document.body)
    def fn_list(list):
        def each_r(r):
            def each_n(n):
                if n.nodeType == 1:
                    hydrate(n)
            r.addedNodes.forEach(each_n)
        list.forEach(each_r)
    new MutationObserver(fn_list).observe(document.body, {"childList": True, "subtree": True})
if document.body:
    watch()
else:
    document.addEventListener("DOMContentLoaded", watch)
window.KdApplets = {"hydrate": hydrate}
