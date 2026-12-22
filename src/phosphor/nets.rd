# radix: js
# WebRTC only! Every Space's messages, presence, files and moderation travel straight between
# browsers over DataChannels! The shared relay only carries the "how do I reach you" notes
# (offers, answers, network hints), the Space's directory card and call setup, never a message!
# Peers may only speak for themselves: a message whose `from` is not the browser that sent it
# is dropped, so moderation (owner + admins) can actually be trusted!
# (Shared by Phosphor and Antimony: antimony/nets.js is a copy!)
export const NETS = {"webrtc": {"label": "WebRTC", "icon": "⇄", "blurb": "Browser to browser! Messages skip the servers!"}}
ICE = [{"urls": "stun:stun.l.google.com:19302"}, {"urls": "stun:stun1.l.google.com:19302"}]
FRAG = 48000
# DataChannel messages stay well under the 256 KB browser limit!
P2P_PING_MS = 10000
P2P_GONE_MS = 32000
export def createNets(h):
    # h: { root, label, me(), spaceOf(code), deliver(topic, payload), sig: {publish, subscribe, unsubscribe},
    #      history(code), onSync(code, items), staff(code), onStaff(code, fromId, state), onChange(), toast(msg) }
    R = h.root
    # Which Space a topic belongs to!
    def parse(topic):
        rest = topic.slice(R.length + 1) if topic.startsWith(R + "/") else ""
        kind, code, extra = rest.split("/")
        return {"kind": kind, "code": code, "extra": extra}
    # ---------- WebRTC DataChannel mesh ----------
    p2p = new Map()
    # code -> { peers: Map(id -> peer), retained: Map(topic -> payload), timer }
    sigTopic = lambda code: f"{R}/p2p/{code}"
    def room(code):
        r = p2p.get(code)
        if r:
            return r
        r = {"code": code, "peers": new Map(), "retained": new Map(), "timer": None}
        p2p.set(code, r)
        h.sig.subscribe([sigTopic(code)])
        @arrow
        def _cbn34c_1():
            signal(code, {"t": "ping"})
            sweep(r)
        ping = _cbn34c_1
        r.timer = setInterval(ping, P2P_PING_MS)
        signal(code, {"t": "hello"})
        return r
    def closeRoom(code):
        r = p2p.get(code)
        if not r:
            return
        signal(code, {"t": "bye"})
        clearInterval(r.timer)
        r.peers.forEach(lambda p: dropPeer(r, p.id, True))
        h.sig.unsubscribe([sigTopic(code)])
        p2p.delete(code)
    def signal(code, obj):
        me = h.me()
        if not me:
            return
        try:
            h.sig.publish(sigTopic(code), JSON.stringify(Object.assign({"v": 1, "from": me.clientId, "name": me.name, "at": Date.now()}, obj)))
        except Exception as e:
            pass
    def sweep(r):
        now = Date.now()
        @arrow
        def _cbn34c_2(p):
            if (now - p.at) > P2P_GONE_MS:
                dropPeer(r, p.id)
        r.peers.forEach(_cbn34c_2)
    def dropPeer(r, id, quiet):
        p = r.peers.get(id)
        if not p:
            return
        r.peers.delete(id)
        try:
            p.pc.close()
        except Exception as e:
            pass
        if (not quiet) and p.open:
            h.deliver(f"{R}/presence/{r.code}/{id}", JSON.stringify({"online": False}))
        h.onChange()
    def makePeer(r, id, name):
        if r.peers.has(id):
            return r.peers.get(id)
        pc = new RTCPeerConnection({"iceServers": ICE})
        peer = {"id": id, "name": name or "Someone", "pc": pc, "dc": None, "open": False, "at": Date.now(), "parts": new Map(), "pending": []}
        r.peers.set(id, peer)
        @arrow
        def _cbn34c_3(e):
            if e.candidate:
                signal(r.code, {"t": "ice", "to": id, "c": e.candidate.toJSON()})
        pc.onicecandidate = _cbn34c_3
        pc.ondatachannel = lambda e: wireChannel(r, peer, e.channel)
        @arrow
        def _cbn34c_4():
            if pc.connectionState == "failed":
                h.toast(("Could not reach " + peer.name) + " directly (some networks block WebRTC)!")
                dropPeer(r, id)
            elif pc.connectionState == "closed":
                dropPeer(r, id)
        pc.onconnectionstatechange = _cbn34c_4
        return peer
    def staffFrame(code):
        try:
            const s = h.staff and h.staff(code)
            return {"t": "staff", "s": s} if s else None
        except Exception as e:
            return None
    def wireChannel(r, peer, dc):
        peer.dc = dc
        @arrow
        def _cbn34c_5():
            peer.open = True
            # Late joiners get the Space's admins + blocked words, my presence and the recent history right away!
            st = staffFrame(r.code)
            if st:
                sendTo(peer, st)
            r.retained.forEach(lambda payload, topic: sendTo(peer, {"t": "pub", "topic": topic, "p": payload}))
            # (never system notes or private warnings: those belong to this browser alone!)
            items = (h.history(r.code) or []).filter(lambda m: ((m and (m.kind != "sys")) and (m.kind != "warn")) and (not (m.file and m.file.chunked))).slice(-60)
            if items.length:
                sendTo(peer, {"t": "sync", "items": items})
            h.onChange()
        dc.onopen = _cbn34c_5
        dc.onclose = lambda: dropPeer(r, peer.id)
        dc.onmessage = lambda e: onFrame(r, peer, e.data)
    def sendTo(peer, obj):
        if (not peer.dc) or (peer.dc.readyState != "open"):
            return
        s = JSON.stringify(obj)
        try:
            if s.length <= FRAG:
                peer.dc.send(s)
                return
            const id = Math.random().toString(36).slice(2, 10)
            const n = Math.ceil(s.length / FRAG)
            cfor let i = 0; i < n; i += 1:
                peer.dc.send(JSON.stringify({"t": "frag", "id": id, "i": i, "n": n, "d": s.slice(i * FRAG, (i + 1) * FRAG)}))
        except Exception as e:
            # buffer full: the next ping or retry fixes it
            pass
    def onFrame(r, peer, raw):
        let m
        try:
            m = JSON.parse(raw)
        except Exception as e:
            return
        if not m:
            return
        peer.at = Date.now()
        if m.t == "frag":
            let f = peer.parts.get(m.id)
            if not f:
                f = {"n": m.n, "got": 0, "d": []}
                peer.parts.set(m.id, f)
            if f.d[m.i] == undefined:
                f.d[m.i] = String(m.d)
                f.got += 1
            if f.got == f.n:
                peer.parts.delete(m.id)
                onFrame(r, peer, f.d.join(""))
            if peer.parts.size > 20:
                peer.parts.delete(peer.parts.keys().next().value)
            return
        if ((m.t == "pub") and ((typeof(m.topic)) == "string")) and ((typeof(m.p)) == "string"):
            # Peers may only speak for THIS Space, only post their own presence, and only send their own messages!
            const t = parse(m.topic)
            if t.code != r.code:
                return
            if (t.kind == "presence") and (t.extra != peer.id):
                return
            if (t.kind != "msg") and (t.kind != "presence"):
                return
            if t.kind == "msg":
                let body
                try:
                    body = JSON.parse(m.p)
                except Exception as e:
                    return
                if (not body) or (body.from != peer.id):
                    return
            h.deliver(m.topic, m.p)
        elif (m.t == "sync") and Array.isArray(m.items):
            h.onSync(r.code, m.items.slice(-60))
        elif ((m.t == "staff") and m.s) and ((typeof(m.s)) == "object"):
            try:
                if h.onStaff:
                    h.onStaff(r.code, peer.id, m.s)
            except Exception as e:
                pass
    async def onSignal(code, payload):
        r = p2p.get(code)
        me = h.me()
        if (not r) or (not me):
            return
        let m
        try:
            m = JSON.parse(payload)
        except Exception as e:
            return
        if ((not m) or (not m.from)) or (m.from == me.clientId):
            return
        if m.to and (m.to != me.clientId):
            return
        known = r.peers.get(m.from)
        if known:
            known.at = Date.now()
        if m.t == "bye":
            dropPeer(r, m.from)
            return
        if (m.t == "hello") or (m.t == "ping"):
            if m.t == "hello":
                signal(code, {"t": "ping", "to": m.from})
            const stale = (known and (not known.open)) and ((Date.now() - (known.born or 0)) > 15000)
            if stale:
                dropPeer(r, m.from, True)
            if ((not known) or stale) and (me.clientId < m.from):
                const peer = makePeer(r, m.from, m.name)
                peer.born = Date.now()
                wireChannel(r, peer, peer.pc.createDataChannel(h.label or "radii", {"ordered": True}))
                try:
                    await peer.pc.setLocalDescription(await peer.pc.createOffer())
                    signal(code, {"t": "offer", "to": m.from, "sdp": peer.pc.localDescription.sdp})
                except Exception as e:
                    console.error(e)
            return
        if m.t == "offer":
            if known:
                dropPeer(r, m.from, True)
            const peer = makePeer(r, m.from, m.name)
            peer.born = Date.now()
            try:
                await peer.pc.setRemoteDescription({"type": "offer", "sdp": String(m.sdp)})
                await peer.pc.setLocalDescription(await peer.pc.createAnswer())
                signal(code, {"t": "answer", "to": m.from, "sdp": peer.pc.localDescription.sdp})
                @arrow
                def _cbn34c_7(c):
                    @arrow
                    def _cbn34c_8():
                        pass
                    return peer.pc.addIceCandidate(c).catch(_cbn34c_8)
                peer.pending.splice(0).forEach(_cbn34c_7)
            except Exception as e:
                console.error(e)
        elif (m.t == "answer") and known:
            try:
                await known.pc.setRemoteDescription({"type": "answer", "sdp": String(m.sdp)})
                @arrow
                def _cbn34c_10(c):
                    @arrow
                    def _cbn34c_11():
                        pass
                    return known.pc.addIceCandidate(c).catch(_cbn34c_11)
                known.pending.splice(0).forEach(_cbn34c_10)
            except Exception as e:
                console.error(e)
        elif ((m.t == "ice") and m.c) and known:
            if known.pc.remoteDescription:
                @arrow
                def _cbn34c_12():
                    pass
                known.pc.addIceCandidate(m.c).catch(_cbn34c_12)
            else:
                known.pending.push(m.c)
    def p2pPublish(code, topic, payload, retain):
        r = room(code)
        if retain:
            r.retained.set(topic, payload)
        r.peers.forEach(lambda p: sendTo(p, {"t": "pub", "topic": topic, "p": payload}))
    # Admins or blocked words changed: tell everyone linked right now!
    def pushStaff(code):
        r = p2p.get(code)
        st = staffFrame(code)
        if r and st:
            r.peers.forEach(lambda p: sendTo(p, st))
    # ---------- The router the app's mesh object asks ----------
    # Returns null for the topics the relay still carries: handshakes, directory cards and call setup!
    def route(topic):
        t = parse(topic)
        if (not t.code) or (not h.spaceOf(t.code)):
            return None
        if (t.kind != "msg") and (t.kind != "presence"):
            return None
        @arrow
        def _cbn34c_13():
            room(t.code)
        @arrow
        def _cbn34c_14():
            pass
        return {"publish": lambda tp, p, r: p2pPublish(t.code, tp, p, r), "subscribe": _cbn34c_13, "unsubscribe": _cbn34c_14}
    # Keep rooms matching the Space list (call after spaces change)!
    def sync(spaces):
        want = new Set(spaces.map(lambda s: s.code))
        @arrow
        def _cbn34c_15(_, code):
            if not want.has(code):
                closeRoom(code)
        p2p.forEach(_cbn34c_15)
        if h.me():
            want.forEach(lambda code: room(code))
    # The relay came back: say hello again so rooms re-form!
    def rehello():
        p2p.forEach(lambda _, code: signal(code, {"t": "hello"}))
    def status(code):
        n = NETS.webrtc
        r = p2p.get(code)
        open = [*r.peers.values()].filter(lambda p: p.open).length if r else 0
        return {"net": "webrtc", "label": n.label, "ok": True, "peers": open, "detail": (((open + " direct ") + ("link" if (open == 1) else "links")) + "!") if open else "Waiting for someone to link with!"}
    def peers(code):
        r = p2p.get(code)
        return [*r.peers.values()].filter(lambda p: p.open).map(lambda p: p.id) if r else []
    @arrow
    def _cbn34c_16():
        [*p2p.keys()].forEach(closeRoom)
    return {"route": route, "onSignal": onSignal, "sync": sync, "rehello": rehello, "status": status, "peers": peers, "pushStaff": pushStaff, "closeAll": _cbn34c_16}
