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
    def topicOf(code):
        return f"{h.root}/rtc/{code}"
    call = None
    # { code, stream, peers: Map(id -> peer), video, screen, muted, camOff }
    seen = Map()
    # code -> Map(id -> {name, at, video}) people in a call (also when I am not in it)
    pingTimer = None
    def send(code, obj):
        try:
            h.publish(topicOf(code), JSON.stringify(Object.assign({"v": 1, "from": h.me().clientId, "name": h.me().name, "at": Date.now()}, obj)))
        except Exception as e:
            pass
    def roster(code):
        if not seen.has(code):
            seen.set(code, Map())
        return seen.get(code)
    def sweep():
        now = Date.now()
        def each_m(m):
            def each_p(p, id):
                if now - p.at > GONE_MS:
                    m.delete(id)
            return m.forEach(each_p)
        seen.forEach(each_m)
        if call:
            def each_p_2(p, id):
                if now - p.at > GONE_MS:
                    dropPeer(id)
            call.peers.forEach(each_p_2)
        h.onChange()
    # ---------- Watching a Space for calls (to show "call in progress") ----------
    watching = None
    def watch(code):
        if watching == code:
            return
        if watching and (not call or call.code != watching):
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
        peer = {"id": id, "name": name or "Someone", "pc": pc, "stream": MediaStream(), "at": Date.now(), "state": "connecting", "talking": False}
        call.peers.set(id, peer)
        def each_t(t):
            return pc.addTrack(t, call.stream)
        call.stream.getTracks().forEach(each_t)
        def onicecandidate_2(e):
            if e.candidate:
                send(call.code, {"t": "ice", "to": id, "c": e.candidate.toJSON()})
        pc.onicecandidate = onicecandidate_2
        def ontrack_2(e):
            def each_t_2(t):
                if not peer.stream.getTracks().includes(t):
                    peer.stream.addTrack(t)
            e.streams[0].getTracks().forEach(each_t_2) if e.streams[0] else peer.stream.addTrack(e.track)
            watchLevel(peer, peer.stream)
            h.onChange()
        pc.ontrack = ontrack_2
        def onconnectionstatechange_2():
            peer.state = pc.connectionState
            if pc.connectionState == "failed":
                h.toast("Could not reach " + peer.name + " directly (some networks block calls)!")
            h.onChange()
        pc.onconnectionstatechange = onconnectionstatechange_2
        return peer
    async def offerTo(peer):
        try:
            o = await peer.pc.createOffer()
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
    def iOffer(id):
        return h.me().clientId < id
    # ---------- Signals from the relay ----------
    async def onSignal(code, payload):
        let m
        try:
            m = JSON.parse(payload)
        except Exception as e:
            return
        if not m or not m.from or m.from == h.me().clientId:
            return
        if m.t == "bye":
            roster(code).delete(m.from)
            if call and call.code == code:
                dropPeer(m.from)
            h.onChange()
            return
        if m.t == "who":
            if call and call.code == code:
                send(code, {"t": "ping", "video": not not call.video})
            return
        if m.t == "hello" or m.t == "ping" or m.t == "here":
            r = roster(code)
            isNew = not r.has(m.from)
            r.set(m.from, {"name": String(m.name or "Someone").slice(0, 24), "at": Date.now(), "video": not not m.video})
            if call and call.code == code:
                known = call.peers.get(m.from)
                if known:
                    known.at = Date.now()
                if m.t == "hello":
                    send(code, {"t": "here", "to": m.from, "video": not not call.video})
                if not known and (m.t != "here" or m.to == h.me().clientId or isNew):
                    const peer = makePeer(m.from, m.name)
                    if iOffer(m.from):
                        offerTo(peer)
                    h.sound and h.sound("join")
            h.onChange()
            return
        if not call or call.code != code or m.to != h.me().clientId:
            return
        if m.t == "offer":
            const peer = makePeer(m.from, m.name)
            peer.at = Date.now()
            try:
                await peer.pc.setRemoteDescription({"type": "offer", "sdp": String(m.sdp)})
                a = await peer.pc.createAnswer()
                await peer.pc.setLocalDescription(a)
                send(code, {"t": "answer", "to": m.from, "sdp": peer.pc.localDescription.sdp})
                def each_c(c):
                    def on_error():
                        pass
                    return peer.pc.addIceCandidate(c).catch(on_error)
                (peer.pending or []).forEach(each_c)
                peer.pending = []
            except Exception as e:
                console.error(e)
        elif m.t == "answer":
            const peer = call.peers.get(m.from)
            if not peer:
                return
            try:
                await peer.pc.setRemoteDescription({"type": "answer", "sdp": String(m.sdp)})
                def each_c_2(c):
                    def on_error_2():
                        pass
                    return peer.pc.addIceCandidate(c).catch(on_error_2)
                (peer.pending or []).forEach(each_c_2)
                peer.pending = []
            except Exception as e:
                console.error(e)
        elif m.t == "ice" and m.c:
            const peer = call.peers.get(m.from) or makePeer(m.from, m.name)
            if peer.pc.remoteDescription:
                def on_error_3():
                    pass
                peer.pc.addIceCandidate(m.c).catch(on_error_3)
            else:
                (peer.pending := peer.pending or []).push(m.c)
    # ---------- Who is talking (a little level meter per person) ----------
    actx = None
    def watchLevel(who, stream):
        if who.meter or not stream.getAudioTracks().length:
            return
        try:
            actx = actx or new (window.AudioContext or window.webkitAudioContext)()
            src = actx.createMediaStreamSource(stream)
            an = actx.createAnalyser()
            an.fftSize = 512
            src.connect(an)
            buf = Uint8Array(an.fftSize)
            def every():
                an.getByteTimeDomainData(buf)
                peak = 0
                cfor let i = 0; i < buf.length; i += 1:
                    peak = Math.max(peak, Math.abs(buf[i] - 128))
                talking = peak > 12
                if talking != who.talking:
                    who.talking = talking
                    h.onChange()
            t = setInterval(every, 160)
            def stop_2():
                clearInterval(t)
                try:
                    src.disconnect()
                except Exception as e:
                    pass
            who.meter = {"stop": stop_2}
        except Exception as e:
            pass
    # ---------- Joining, leaving and the buttons ----------
    async def join(code, withVideo):
        if not code:
            return
        if call and call.code == code:
            if withVideo and not call.video:
                await setCamera(True)
            return
        if call:
            leave(True)
        if not navigator.mediaDevices or not window.RTCPeerConnection:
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
        call = {"code": code, "stream": stream, "peers": Map(), "video": not not withVideo, "screen": None, "muted": False, "camOff": False, "me": {"talking": False}}
        watchLevel(call.me, stream)
        h.subscribe(topicOf(code))
        watching = code
        send(code, {"t": "hello", "video": call.video})
        clearInterval(pingTimer)
        def every_2():
            if call:
                send(call.code, {"t": "ping", "video": not not call.video})
            sweep()
        pingTimer = setInterval(every_2, PING_MS)
        h.sound and h.sound("join")
        h.toast(("Video" if withVideo else "Voice") + " call joined in " + h.spaceName(code) + "!")
        h.onChange()
    def leave(quiet):
        if not call:
            return
        send(call.code, {"t": "bye"})
        def each_p_3(p):
            try:
                p.pc.close()
            except Exception as e:
                pass
            if p.meter:
                p.meter.stop()
        call.peers.forEach(each_p_3)
        def each_t_3(t):
            return t.stop()
        call.stream.getTracks().forEach(each_t_3)
        if call.screen:
            def each_t_4(t):
                return t.stop()
            call.screen.getTracks().forEach(each_t_4)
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
        def each_t_5(t):
            t.enabled = not call.muted
        call.stream.getAudioTracks().forEach(each_t_5)
        h.onChange()
    def senders(kind):
        out = []
        def each_p_4(p):
            def each_s(s):
                if s.track and s.track.kind == kind:
                    out.push(s)
            return p.pc.getSenders().forEach(each_s)
        call.peers.forEach(each_p_4)
        return out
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
            s = await navigator.mediaDevices.getUserMedia({"video": {"width": {"ideal": 640}, "height": {"ideal": 360}}})
            t = s.getVideoTracks()[0]
            call.stream.addTrack(t)
            call.video = True
            call.camOff = False
            def each_p_5(p):
                p.pc.addTrack(t, call.stream)
                offerTo(p)
            call.peers.forEach(each_p_5)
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
            s = await navigator.mediaDevices.getDisplayMedia({"video": True, "audio": False})
            t = s.getVideoTracks()[0]
            call.screen = s
            cams = senders("video")
            if cams.length:
                def each_snd(snd):
                    return snd.replaceTrack(t)
                cams.forEach(each_snd)
            else:
                def each_p_6(p):
                    p.pc.addTrack(t, s)
                    offerTo(p)
                call.peers.forEach(each_p_6)
            t.onended = stopScreen
            h.toast("Sharing your screen!")
            h.onChange()
        except Exception as e:
            # (they cancelled the picker)
            pass
    def stopScreen():
        if not call or not call.screen:
            return
        cam = call.stream.getVideoTracks()[0] or None
        def each_snd_2(snd):
            if call.screen.getTracks().includes(snd.track):
                snd.replaceTrack(cam)
        senders("video").forEach(each_snd_2)
        def each_t_6(t):
            return t.stop()
        call.screen.getTracks().forEach(each_t_6)
        call.screen = None
        h.onChange()
    setInterval(sweep, 5000)
    def on_beforeunload():
        if call:
            send(call.code, {"t": "bye"})
    window.addEventListener("beforeunload", on_beforeunload)
    def state_2():
        return call
    def in_call_here(code):
        def map_2([id, p]):
            return Object.assign({"id": id}, p)
        return [*roster(code).entries()].map(map_2)
    def is_in(code):
        return not not call and call.code == code
    return {"watch": watch, "onSignal": onSignal, "join": join, "leave": leave, "toggleMute": toggleMute, "setCamera": setCamera, "toggleScreen": toggleScreen, "state": state_2, "inCallHere": in_call_here, "isIn": is_in}
