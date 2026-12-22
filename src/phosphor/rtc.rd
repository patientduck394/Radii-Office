# radix: js
# Phosphor calls! Voice, video and screen sharing inside a Space, straight between browsers (WebRTC).
# The relays only carry the little "how do I reach you" notes (offers, answers, network hints);
# the sound and pictures go directly from browser to browser, encrypted by WebRTC itself (DTLS-SRTP).
# Everyone connects to everyone (a mesh), which works well for small calls (about 6 people).
ICE = [{"urls": "stun:stun.l.google.com:19302"}, {"urls": "stun:stun1.l.google.com:19302"}]
PING_MS = 8000
GONE_MS = 26000
export def createCalls(h):
    # h: { root, publish(topic, payload), subscribe(topics), unsubscribe(topics), me(), activeCode(), spaceName(code), toast(msg), sound(name), onChange() }
    topicOf = lambda code: f"{h.root}/rtc/{code}"
    call = None
    # { code, stream, peers: Map(id -> peer), video, screen, muted, camOff }
    seen = new Map()
    # code -> Map(id -> {name, at, video}) people in a call (also when I am not in it)
    pingTimer = None
    @arrow
    def _cbobj7_1(code, obj):
        try:
            h.publish(topicOf(code), JSON.stringify(Object.assign({"v": 1, "from": h.me().clientId, "name": h.me().name, "at": Date.now()}, obj)))
        except Exception as e:
            pass
    send = _cbobj7_1
    @arrow
    def _cbobj7_2(code):
        if not seen.has(code):
            seen.set(code, new Map())
        return seen.get(code)
    roster = _cbobj7_2
    @arrow
    def _cbobj7_3():
        now = Date.now()
        @arrow
        def _cbobj7_5(m):
            @arrow
            def _cbobj7_6(p, id):
                if (now - p.at) > GONE_MS:
                    m.delete(id)
            return m.forEach(_cbobj7_6)
        seen.forEach(_cbobj7_5)
        if call:
            @arrow
            def _cbobj7_7(p, id):
                if (now - p.at) > GONE_MS:
                    dropPeer(id)
            call.peers.forEach(_cbobj7_7)
        h.onChange()
    sweep = _cbobj7_3
    # ---------- Watching a Space for calls (to show "call in progress") ----------
    watching = None
    def watch(code):
        if watching == code:
            return
        if watching and ((not call) or (call.code != watching)):
            h.unsubscribe(topicOf(watching))
        watching = code
        if code:
            h.subscribe(topicOf(code))
        if code:
            send(code, {"t": "who"})
    # ---------- Peers ----------
    def makePeer(id, name):
        if call.peers.has(id):
            return call.peers.get(id)
        pc = new RTCPeerConnection({"iceServers": ICE})
        peer = {"id": id, "name": name or "Someone", "pc": pc, "stream": new MediaStream(), "at": Date.now(), "state": "connecting", "talking": False}
        call.peers.set(id, peer)
        call.stream.getTracks().forEach(lambda t: pc.addTrack(t, call.stream))
        @arrow
        def _cbobj7_8(e):
            if e.candidate:
                send(call.code, {"t": "ice", "to": id, "c": e.candidate.toJSON()})
        pc.onicecandidate = _cbobj7_8
        @arrow
        def _cbobj7_9(e):
            @arrow
            def _cbobj7_10(t):
                if not peer.stream.getTracks().includes(t):
                    peer.stream.addTrack(t)
            e.streams[0].getTracks().forEach(_cbobj7_10) if e.streams[0] else peer.stream.addTrack(e.track)
            watchLevel(peer, peer.stream)
            h.onChange()
        pc.ontrack = _cbobj7_9
        @arrow
        def _cbobj7_11():
            peer.state = pc.connectionState
            if pc.connectionState == "failed":
                h.toast(("Could not reach " + peer.name) + " directly (some networks block calls)!")
            h.onChange()
        pc.onconnectionstatechange = _cbobj7_11
        return peer
    async def offerTo(peer):
        try:
            const o = await peer.pc.createOffer()
            await peer.pc.setLocalDescription(o)
            send(call.code, {"t": "offer", "to": peer.id, "sdp": peer.pc.localDescription.sdp})
        except Exception as e:
            console.error(e)
    def dropPeer(id):
        p = call and call.peers.get(id)
        if not p:
            return
        try:
            p.pc.close()
        except Exception as e:
            pass
        if p.meter:
            p.meter.stop()
        call.peers.delete(id)
        h.sound and h.sound("leave")
        h.onChange()
    # the one with the smaller id makes the offer, so two people never offer to each other at once
    iOffer = lambda id: h.me().clientId < id
    # ---------- Signals from the relay ----------
    async def onSignal(code, payload):
        let m
        try:
            m = JSON.parse(payload)
        except Exception as e:
            return
        if ((not m) or (not m.from)) or (m.from == h.me().clientId):
            return
        if m.t == "bye":
            roster(code).delete(m.from)
            if call and (call.code == code):
                dropPeer(m.from)
            h.onChange()
            return
        if m.t == "who":
            if call and (call.code == code):
                send(code, {"t": "ping", "video": not (not call.video)})
            return
        if ((m.t == "hello") or (m.t == "ping")) or (m.t == "here"):
            const r = roster(code)
            const isNew = not r.has(m.from)
            r.set(m.from, {"name": String(m.name or "Someone").slice(0, 24), "at": Date.now(), "video": not (not m.video)})
            if call and (call.code == code):
                const known = call.peers.get(m.from)
                if known:
                    known.at = Date.now()
                if m.t == "hello":
                    send(code, {"t": "here", "to": m.from, "video": not (not call.video)})
                if (not known) and (((m.t != "here") or (m.to == h.me().clientId)) or isNew):
                    const peer = makePeer(m.from, m.name)
                    if iOffer(m.from):
                        offerTo(peer)
                    h.sound and h.sound("join")
            h.onChange()
            return
        if ((not call) or (call.code != code)) or (m.to != h.me().clientId):
            return
        if m.t == "offer":
            const peer = makePeer(m.from, m.name)
            peer.at = Date.now()
            try:
                await peer.pc.setRemoteDescription({"type": "offer", "sdp": String(m.sdp)})
                const a = await peer.pc.createAnswer()
                await peer.pc.setLocalDescription(a)
                send(code, {"t": "answer", "to": m.from, "sdp": peer.pc.localDescription.sdp})
                @arrow
                def _cbobj7_13(c):
                    @arrow
                    def _cbobj7_14():
                        pass
                    return peer.pc.addIceCandidate(c).catch(_cbobj7_14)
                (peer.pending or []).forEach(_cbobj7_13)
                peer.pending = []
            except Exception as e:
                console.error(e)
        elif m.t == "answer":
            const peer = call.peers.get(m.from)
            if not peer:
                return
            try:
                await peer.pc.setRemoteDescription({"type": "answer", "sdp": String(m.sdp)})
                @arrow
                def _cbobj7_16(c):
                    @arrow
                    def _cbobj7_17():
                        pass
                    return peer.pc.addIceCandidate(c).catch(_cbobj7_17)
                (peer.pending or []).forEach(_cbobj7_16)
                peer.pending = []
            except Exception as e:
                console.error(e)
        elif (m.t == "ice") and m.c:
            const peer = call.peers.get(m.from) or makePeer(m.from, m.name)
            if peer.pc.remoteDescription:
                @arrow
                def _cbobj7_18():
                    pass
                peer.pc.addIceCandidate(m.c).catch(_cbobj7_18)
            else:
                js(r"""(peer.pending = peer.pending || []).push(m.c);""")
    # ---------- Who is talking (a little level meter per person) ----------
    actx = None
    def watchLevel(who, stream):
        if who.meter or (not stream.getAudioTracks().length):
            return
        try:
            js(r"""actx = actx || new (window.AudioContext || window.webkitAudioContext)();""")
            const src = actx.createMediaStreamSource(stream)
            const an = actx.createAnalyser()
            an.fftSize = 512
            src.connect(an)
            const buf = new Uint8Array(an.fftSize)
            @arrow
            def _cbobj7_19():
                an.getByteTimeDomainData(buf)
                peak = 0
                cfor let i = 0; i < buf.length; i += 1:
                    peak = Math.max(peak, Math.abs(buf[i] - 128))
                talking = peak > 12
                if talking != who.talking:
                    who.talking = talking
                    h.onChange()
            const t = setInterval(_cbobj7_19, 160)
            @arrow
            def _cbobj7_20():
                clearInterval(t)
                try:
                    src.disconnect()
                except Exception as e:
                    pass
            who.meter = {"stop": _cbobj7_20}
        except Exception as e:
            pass
    # ---------- Joining, leaving and the buttons ----------
    async def join(code, withVideo):
        if not code:
            return
        if call and (call.code == code):
            if withVideo and (not call.video):
                await setCamera(True)
            return
        if call:
            leave(True)
        if (not navigator.mediaDevices) or (not window.RTCPeerConnection):
            h.toast("This browser cannot make calls!")
            return
        let stream
        try:
            stream = await navigator.mediaDevices.getUserMedia({"audio": {"echoCancellation": True, "noiseSuppression": True}, "video": {"width": {"ideal": 640}, "height": {"ideal": 360}} if withVideo else False})
        except Exception as e:
            if withVideo:
                try:
                    stream = await navigator.mediaDevices.getUserMedia({"audio": True})
                    h.toast("No camera allowed, so you joined with voice only!")
                    withVideo = False
                except Exception as e2:
                    h.toast("Phosphor needs your microphone for calls (allow it in the address bar)!")
                    return
            else:
                h.toast("Phosphor needs your microphone for calls (allow it in the address bar)!")
                return
        call = {"code": code, "stream": stream, "peers": new Map(), "video": not (not withVideo), "screen": None, "muted": False, "camOff": False, "me": {"talking": False}}
        watchLevel(call.me, stream)
        h.subscribe(topicOf(code))
        watching = code
        send(code, {"t": "hello", "video": call.video})
        clearInterval(pingTimer)
        @arrow
        def _cbobj7_21():
            if call:
                send(call.code, {"t": "ping", "video": not (not call.video)})
            sweep()
        pingTimer = setInterval(_cbobj7_21, PING_MS)
        h.sound and h.sound("join")
        h.toast(((("Video" if withVideo else "Voice") + " call joined in ") + h.spaceName(code)) + "!")
        h.onChange()
    def leave(quiet):
        if not call:
            return
        send(call.code, {"t": "bye"})
        @arrow
        def _cbobj7_22(p):
            try:
                p.pc.close()
            except Exception as e:
                pass
            if p.meter:
                p.meter.stop()
        call.peers.forEach(_cbobj7_22)
        call.stream.getTracks().forEach(lambda t: t.stop())
        if call.screen:
            call.screen.getTracks().forEach(lambda t: t.stop())
        if call.me.meter:
            call.me.meter.stop()
        code = call.code
        call = None
        clearInterval(pingTimer)
        roster(code).delete(h.me().clientId)
        if not quiet:
            h.sound and h.sound("leave")
            h.toast("You left the call!")
        h.onChange()
    def toggleMute():
        if not call:
            return
        call.muted = not call.muted
        @arrow
        def _cbobj7_23(t):
            t.enabled = not call.muted
        call.stream.getAudioTracks().forEach(_cbobj7_23)
        h.onChange()
    @arrow
    def _cbobj7_24(kind):
        out = []
        @arrow
        def _cbobj7_26(p):
            @arrow
            def _cbobj7_27(s):
                if s.track and (s.track.kind == kind):
                    out.push(s)
            return p.pc.getSenders().forEach(_cbobj7_27)
        call.peers.forEach(_cbobj7_26)
        return out
    senders = _cbobj7_24
    async def setCamera(on):
        if not call:
            return
        cam = call.stream.getVideoTracks()[0]
        if not on:
            if cam:
                cam.enabled = False
            call.camOff = True
            h.onChange()
            return
        if cam:
            cam.enabled = True
            call.camOff = False
            call.video = True
            h.onChange()
            return
        # turning a camera on in a voice call: add the track, then everyone renegotiates
        try:
            const s = await navigator.mediaDevices.getUserMedia({"video": {"width": {"ideal": 640}, "height": {"ideal": 360}}})
            const t = s.getVideoTracks()[0]
            call.stream.addTrack(t)
            call.video = True
            call.camOff = False
            @arrow
            def _cbobj7_28(p):
                p.pc.addTrack(t, call.stream)
                offerTo(p)
            call.peers.forEach(_cbobj7_28)
            h.onChange()
        except Exception as e:
            h.toast("No camera allowed!")
    async def toggleScreen():
        if not call:
            return
        if call.screen:
            stopScreen()
            return
        try:
            const s = await navigator.mediaDevices.getDisplayMedia({"video": True, "audio": False})
            const t = s.getVideoTracks()[0]
            call.screen = s
            const cams = senders("video")
            if cams.length:
                cams.forEach(lambda snd: snd.replaceTrack(t))
            else:
                @arrow
                def _cbobj7_29(p):
                    p.pc.addTrack(t, s)
                    offerTo(p)
                call.peers.forEach(_cbobj7_29)
            t.onended = stopScreen
            h.toast("Sharing your screen!")
            h.onChange()
        except Exception as e:
            # (they cancelled the picker)
            pass
    def stopScreen():
        if (not call) or (not call.screen):
            return
        cam = call.stream.getVideoTracks()[0] or None
        @arrow
        def _cbobj7_30(snd):
            if call.screen.getTracks().includes(snd.track):
                snd.replaceTrack(cam)
        senders("video").forEach(_cbobj7_30)
        call.screen.getTracks().forEach(lambda t: t.stop())
        call.screen = None
        h.onChange()
    setInterval(sweep, 5000)
    @arrow
    def _cbobj7_31():
        if call:
            send(call.code, {"t": "bye"})
    window.addEventListener("beforeunload", _cbobj7_31)
    js(r"""return {
        watch, onSignal, join, leave, toggleMute, setCamera, toggleScreen,
        state: () => call,
        inCallHere: (code) => [...roster(code).entries()].map(([id, p]) => Object.assign({ id }, p)),
        isIn: (code) => !!call && call.code === code,
    };""")
