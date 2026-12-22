# radix: js
# Tiny MQTT 3.1.1 client over WebSockets! No dependencies, no signup brokers!
# Enough protocol to CONNECT (with a Will!), SUBSCRIBE, PUBLISH, and PING!
# Works in browsers (WebSocket) and imports cleanly in Node for tests!
def encodeString(str):
    bytes = new TextEncoder().encode(str)
    out = new Uint8Array(2 + bytes.length)
    out[0] = bytes.length >> 8
    out[1] = bytes.length & 0xff
    out.set(bytes, 2)
    return out
def encodeRemaining(len):
    out = []
    do:
        let b = len % 128
        len = Math.floor(len / 128)
        if len > 0:
            b |= 0x80
        out.push(b)
    while len > 0
    return new Uint8Array(out)
def concat(parts):
    n = 0
    for p in parts:
        n += p.length
    out = new Uint8Array(n)
    o = 0
    for p in parts:
        out.set(p, o)
        o += p.length
    return out
export def buildConnect(opts):
    header = [0x00, 0x04, 0x4d, 0x51, 0x54, 0x54, 0x04]
    flags = 0x02
    # clean session!
    if opts.will:
        flags |= 0x04 | (0x20 if opts.will.retain else 0)
    # Logins (RabbitMQ wants one!): a password is only allowed with a username!
    if opts.username:
        flags |= 0x80 | (0x40 if opts.password else 0)
    keep = new Uint8Array([(opts.keepalive or 60) >> 8, (opts.keepalive or 60) & 0xff])
    parts = [new Uint8Array(header.concat([flags])), keep, encodeString(opts.clientId)]
    if opts.will:
        parts.push(encodeString(opts.will.topic))
        parts.push(encodeString(opts.will.message))
    if opts.username:
        parts.push(encodeString(opts.username))
        if opts.password:
            parts.push(encodeString(opts.password))
    body = concat(parts)
    return concat([new Uint8Array([0x10]), encodeRemaining(body.length), body])
export def buildSubscribe(packetId, topics):
    parts = [new Uint8Array([(packetId >> 8) & 0xff, packetId & 0xff])]
    for t in topics:
        parts.push(encodeString(t))
        parts.push(new Uint8Array([0]))
    body = concat(parts)
    return concat([new Uint8Array([0x82]), encodeRemaining(body.length), body])
export def buildPublish(topic, payloadStr, retain):
    topicBytes = encodeString(topic)
    payload = new TextEncoder().encode(payloadStr)
    body = concat([topicBytes, payload])
    return concat([new Uint8Array([0x30 | (0x01 if retain else 0)]), encodeRemaining(body.length), body])
export def buildPing():
    return new Uint8Array([0xc0, 0x00])
export def buildUnsubscribe(packetId, topics):
    parts = [new Uint8Array([(packetId >> 8) & 0xff, packetId & 0xff])]
    for t in topics:
        parts.push(encodeString(t))
    body = concat(parts)
    return concat([new Uint8Array([0xa2]), encodeRemaining(body.length), body])
# Parses ONE packet stream chunk into complete packets! Returns {packets, rest}!
export def parsePackets(buf):
    packets = []
    o = 0
    while o < buf.length:
        if (o + 2) > buf.length:
            break
        const header = buf[o]
        let mult = 1
        let len = 0
        let i = 1
        let b = 0
        do:
            if (o + i) >= buf.length:
                return {"packets": packets, "rest": buf.slice(o)}
            b = buf[o + i]
            len += (b & 127) * mult
            mult *= 128
            i += 1
            if i > 5:
                return {"packets": packets, "rest": buf.slice(o)}
        while (b & 128) != 0
        if ((o + i) + len) > buf.length:
            return {"packets": packets, "rest": buf.slice(o)}
        packets.push({"header": header, "body": buf.slice(o + i, (o + i) + len)})
        o = (o + i) + len
    return {"packets": packets, "rest": buf.slice(o)}
export def parsePublish(packet):
    body = packet.body
    qos = (packet.header >> 1) & 0x03
    if body.length < 2:
        return None
    tlen = (body[0] << 8) | body[1]
    if body.length < (2 + tlen):
        return None
    topic = new TextDecoder().decode(body.slice(2, 2 + tlen))
    o = 2 + tlen
    if qos > 0:
        o += 2
    payload = new TextDecoder().decode(body.slice(o))
    return {"topic": topic, "payload": payload, "qos": qos}
export class MiniMqtt:
    def constructor(url, opts):
        this.url = url
        this.opts = opts or {}
        this.ws = None
        this.buf = new Uint8Array(0)
        this.packetId = 1
        this.connected = False
        this.pingTimer = None
        this.onmessage = None
        this.onopen = None
        this.onclose = None
        this.onerror = None
    def connect():
        WS = WebSocket if ((typeof(WebSocket)) != "undefined") else None
        if not WS:
            raise new Error("No WebSocket here!")
        # Brokers REQUIRE the mqtt subprotocol or they drop the handshake!
        this.ws = new WS(this.url, "mqtt")
        this.ws.binaryType = "arraybuffer"
        @arrow
        def _cbc4g6_1():
            this.ws.send(buildConnect({"clientId": this.opts.clientId or ("mini_" + Math.random().toString(36).slice(2, 14)), "keepalive": this.opts.keepalive or 60, "will": this.opts.will, "username": this.opts.username, "password": this.opts.password}))
        this.ws.onopen = _cbc4g6_1
        @arrow
        def _cbc4g6_2(e):
            chunk = new Uint8Array(e.data)
            joined = new Uint8Array(this.buf.length + chunk.length)
            joined.set(this.buf, 0)
            joined.set(chunk, this.buf.length)
            js(r"""const { packets, rest } = parsePackets(joined);""")
            declare packets, rest
            this.buf = rest
            for p in packets:
                this.handle(p)
        this.ws.onmessage = _cbc4g6_2
        @arrow
        def _cbc4g6_3(e):
            this.connected = False
            clearInterval(this.pingTimer)
            if this.onclose:
                this.onclose(e)
        this.ws.onclose = _cbc4g6_3
        @arrow
        def _cbc4g6_4(e):
            if this.onerror:
                this.onerror(e)
        this.ws.onerror = _cbc4g6_4
    def handle(p):
        type = p.header >> 4
        if type == 2:
            # CONNACK!
            const ok = (p.body.length >= 2) and (p.body[1] == 0)
            if ok:
                this.connected = True
                clearInterval(this.pingTimer)
                @arrow
                def _cbc4g6_5():
                    try:
                        this.ws.send(buildPing())
                    except Exception as e:
                        pass
                this.pingTimer = setInterval(_cbc4g6_5, 25000)
                if this.onopen:
                    this.onopen()
            elif this.onerror:
                this.onerror(new Error("Connect refused!"))
        elif type == 3:
            # PUBLISH!
            const msg = parsePublish(p)
            if msg and this.onmessage:
                this.onmessage(msg.topic, msg.payload)
    def subscribe(topics):
        js(r"""const id = (this.packetId++ % 60000) + 1;""")
        declare id
        this.ws.send(buildSubscribe(id, topics if Array.isArray(topics) else [topics]))
    def unsubscribe(topics):
        js(r"""const id = (this.packetId++ % 60000) + 1;""")
        declare id
        this.ws.send(buildUnsubscribe(id, topics if Array.isArray(topics) else [topics]))
    def publish(topic, payload, retain):
        this.ws.send(buildPublish(topic, payload, not (not retain)))
    def close():
        clearInterval(this.pingTimer)
        try:
            this.ws.send(new Uint8Array([0xe0, 0x00]))
        except Exception as e:
            pass
        try:
            this.ws.close()
        except Exception as e:
            pass
