# radix: js
# The call stage: video tiles, talking rings and the call buttons! Drawn from calls.state().
export def mountCallUI(calls, h):
    # h: { me(), activeCode(), esc(s) }
    head = document.querySelector(".chat-head-right")
    chat = document.getElementById("chat-view")
    if (not head) or (not chat):
        @arrow
        def _cbfqg1_1():
            pass
        return _cbfqg1_1
    btns = document.createElement("div")
    btns.className = "call-btns"
    btns.innerHTML = "<button type=\"button\" class=\"call-btn\" data-call=\"voice\" title=\"Start or join a voice call in this Space!\">🎙<span>Voice</span></button>" + "<button type=\"button\" class=\"call-btn\" data-call=\"video\" title=\"Start or join a video call in this Space!\">🎥<span>Video</span></button>"
    head.insertBefore(btns, head.firstChild)
    banner = document.createElement("div")
    banner.id = "call-banner"
    banner.className = "call-banner"
    banner.hidden = True
    stage = document.createElement("section")
    stage.id = "call-stage"
    stage.className = "call-stage"
    stage.hidden = True
    stage.innerHTML = ((("<div class=\"call-grid\"></div><div class=\"call-controls\">" + "<button type=\"button\" class=\"ctl\" data-ctl=\"mute\" title=\"Mute or unmute your microphone\">🎙<span>Mute</span></button>") + "<button type=\"button\" class=\"ctl\" data-ctl=\"cam\" title=\"Turn your camera on or off\">🎥<span>Camera</span></button>") + "<button type=\"button\" class=\"ctl\" data-ctl=\"screen\" title=\"Share your screen\">🖥<span>Share screen</span></button>") + "<button type=\"button\" class=\"ctl leave\" data-ctl=\"leave\" title=\"Leave the call\">✆<span>Leave</span></button></div>"
    anchor = document.getElementById("members-bar") or document.getElementById("messages")
    chat.insertBefore(banner, anchor)
    chat.insertBefore(stage, anchor)
    @arrow
    def _cbfqg1_2(e):
        b = e.target.closest("[data-call]")
        if b:
            calls.join(h.activeCode(), b.getAttribute("data-call") == "video")
    btns.addEventListener("click", _cbfqg1_2)
    @arrow
    def _cbfqg1_3(e):
        b = e.target.closest("[data-join]")
        if b:
            calls.join(h.activeCode(), b.getAttribute("data-join") == "video")
    banner.addEventListener("click", _cbfqg1_3)
    @arrow
    def _cbfqg1_4(e):
        b = e.target.closest("[data-ctl]")
        if not b:
            return
        c = calls.state()
        act = b.getAttribute("data-ctl")
        if act == "mute":
            calls.toggleMute()
        elif act == "cam":
            calls.setCamera(not ((c and c.video) and (not c.camOff)))
        elif act == "screen":
            calls.toggleScreen()
        elif act == "leave":
            calls.leave()
    stage.addEventListener("click", _cbfqg1_4)
    tiles = new Map()
    # id -> {el, video}
    initial = lambda n: (String(n or "?").trim().charAt(0) or "?").toUpperCase()
    @arrow
    def _cbfqg1_5(s):
        x = 0
        for ch in String(s):
            x = ((x * 31) + ch.charCodeAt(0)) % 360
        return x
    hue = _cbfqg1_5
    def tile(id, name, stream, isMe):
        t = tiles.get(id)
        if not t:
            const el = document.createElement("div")
            el.className = "call-tile" + (" me" if isMe else "")
            el.innerHTML = ("<video playsinline autoplay" + (" muted" if isMe else "")) + "></video><div class=\"call-avatar\"></div><div class=\"call-name\"></div>"
            t = {"el": el, "video": el.querySelector("video")}
            tiles.set(id, t)
        if t.video.srcObject != stream:
            t.video.srcObject = stream
            @arrow
            def _cbfqg1_6():
                pass
            t.video.play().catch(_cbfqg1_6)
        av = t.el.querySelector(".call-avatar")
        av.textContent = initial(name)
        av.style.background = ("hsl(" + hue(id)) + " 70% 45%)"
        return t
    def render():
        code = h.activeCode()
        c = calls.state()
        here = calls.inCallHere(code).filter(lambda p: p.id != h.me().clientId) if code else []
        inThis = (not (not c)) and (c.code == code)
        btns.hidden = not code
        btns.querySelectorAll("[data-call]").forEach(lambda b: b.classList.toggle("on", inThis and ((not (not c.video)) if (b.getAttribute("data-call") == "video") else True)))
        # somebody is talking in this Space and I am not in it: a banner to jump in
        if (not inThis) and here.length:
            banner.hidden = False
            banner.innerHTML = (((("<span class=\"pulse\"></span><b>" + here.length) + (" person is" if (here.length == 1) else " people are")) + " in a call</b> <span class=\"who\">") + h.esc(here.map(lambda p: p.name).join(", "))) + "</span><button type=\"button\" data-join=\"voice\">Join voice</button><button type=\"button\" data-join=\"video\">Join video</button>"
        else:
            banner.hidden = True
        stage.hidden = not inThis
        document.body.classList.toggle("in-call", inThis)
        grid = stage.querySelector(".call-grid")
        if not inThis:
            @arrow
            def _cbfqg1_7(t):
                t.video.srcObject = None
            tiles.forEach(_cbfqg1_7)
            tiles.clear()
            grid.innerHTML = ""
            return
        want = new Set(["me"])
        meTile = tile("me", h.me().name + " (you)", c.screen or c.stream, True)
        meHasVideo = not (not (c.screen or ((c.video and (not c.camOff)) and c.stream.getVideoTracks().some(lambda t: t.enabled))))
        meTile.el.classList.toggle("has-video", meHasVideo)
        meTile.el.classList.toggle("talking", (not (not c.me.talking)) and (not c.muted))
        meTile.el.classList.toggle("muted", not (not c.muted))
        meTile.el.querySelector(".call-name").textContent = ((h.me().name + " (you)") + (" · muted" if c.muted else "")) + (" · sharing" if c.screen else "")
        if meTile.el.parentNode != grid:
            grid.appendChild(meTile.el)
        @arrow
        def _cbfqg1_8(p):
            want.add(p.id)
            t = tile(p.id, p.name, p.stream, False)
            vt = p.stream.getVideoTracks()
            t.el.classList.toggle("has-video", (vt.length > 0) and vt.some(lambda x: (x.readyState == "live") and (not x.muted)))
            t.el.classList.toggle("talking", not (not p.talking))
            t.el.classList.toggle("connecting", p.state != "connected")
            t.el.querySelector(".call-name").textContent = p.name + ("" if (p.state == "connected") else (" · " + ("could not connect" if (p.state == "failed") else "connecting…")))
            if t.el.parentNode != grid:
                grid.appendChild(t.el)
            @arrow
            def _cbfqg1_9(x):
                if not x._watched:
                    x._watched = True
                    x.onmute = x.onunmute = render
            vt.forEach(_cbfqg1_9)
        c.peers.forEach(_cbfqg1_8)
        @arrow
        def _cbfqg1_10(t, id):
            if not want.has(id):
                t.video.srcObject = None
                t.el.remove()
                tiles.delete(id)
        tiles.forEach(_cbfqg1_10)
        grid.dataset.count = String(want.size)
        @arrow
        def _cbfqg1_11(sel, on, label):
            b = stage.querySelector(sel)
            b.classList.toggle("off", not on)
            b.querySelector("span").textContent = label
        set = _cbfqg1_11
        set("[data-ctl=\"mute\"]", not c.muted, "Unmute" if c.muted else "Mute")
        set("[data-ctl=\"cam\"]", c.video and (not c.camOff), "Camera off" if (c.video and (not c.camOff)) else "Camera on")
        set("[data-ctl=\"screen\"]", not (not c.screen), "Stop sharing" if c.screen else "Share screen")
    return render
