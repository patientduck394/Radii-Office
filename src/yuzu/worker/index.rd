# radix: js
# Yuzu Mail server! One Cloudflare Worker that
#   1. receives mail sent to anything@radii-office.com (Cloudflare Email Routing hands it to email() below),
#   2. keeps each Yuzu address's messages in a D1 database, and
#   3. answers Yuzu's requests: create an address, sign in, list, read, star, trash, send.
# Mail between two Yuzu addresses is delivered straight into the other inbox; mail to anyone else goes out through Cloudflare Email Sending.
# Secrets: SECRET (a long random string that signs the sign-in tokens): npx wrangler secret put SECRET
from "postal-mime" import default as PostalMime
MAX_BODY = 200000
# characters kept per message
MAX_HTML = 400000
# characters of the formatted (HTML) version kept per message
MAX_RAW = (5 * 1024) * 1024
# bytes accepted per incoming message
DAILY_SENDS = 50
TOKEN_DAYS = 7
RESERVED = new Set(["admin", "administrator", "postmaster", "abuse", "hostmaster", "webmaster", "root", "support", "security", "noreply", "no-reply", "mailer-daemon", "info", "contact", "help", "team", "staff", "yuzu", "radii", "office", "billing", "privacy", "legal", "www", "ftp", "mail", "email"])
enc = new TextEncoder()
# ---------- the database grows by itself: the formatted (HTML) version of a message gets its own column ----------
schemaReady = False
async def ensureSchema(env):
    if schemaReady:
        return
    try:
        await env.DB.prepare("ALTER TABLE messages ADD COLUMN html TEXT").run()
    except Exception as e:
        # the column is already there
        pass
    schemaReady = True
# ---------- small helpers ----------
@arrow
def _cbfi5l_1(buf):
    s = ""
    js(r"""new Uint8Array(buf).forEach((b) => (s += String.fromCharCode(b)));""")
    return btoa(s)
b64 = _cbfi5l_1
unb64 = lambda s: Uint8Array.from(atob(s), lambda c: c.charCodeAt(0))
b64u = lambda s: s.replace(regex("\\+", "g"), "-").replace(regex("\\/", "g"), "_").replace(regex("=+$", ""), "")
@arrow
def _cbfi5l_2(s):
    s = s.replace(regex("-", "g"), "+").replace(regex("_", "g"), "/")
    while s.length % 4:
        s += "="
    return s
unb64u = _cbfi5l_2
newId = lambda: crypto.randomUUID().replace(regex("-", "g"), "")
clean = lambda s, n: String("" if (s == None) else s).replace(regex("\\u0000", "g"), "").slice(0, n)
htmlToText = lambda h: String(h or "").replace(regex("<(style|script)[\\s\\S]*?<\\/\\1>", "gi"), "").replace(regex("<br\\s*\\/?>", "gi"), "\n").replace(regex("<\\/(p|div|tr|li|h[1-6])>", "gi"), "\n").replace(regex("<[^>]+>", "g"), "").replace(regex("&nbsp;", "g"), " ").replace(regex("&lt;", "g"), "<").replace(regex("&gt;", "g"), ">").replace(regex("&quot;", "g"), "\"").replace(regex("&#39;", "g"), "'").replace(regex("&amp;", "g"), "&").replace(regex("\\n{3,}", "g"), "\n\n").trim()
addrOf = lambda x: ((((x.name.replace(regex("[<>\"]", "g"), "") + " <") + x.address) + ">") if x.name else x.address) if (x and x.address) else ""
@arrow
def _cbfi5l_3(s):
    m = regex("<([^>]+)>\\s*$", "").exec(String(s))
    return (m[1] if m else String(s)).trim().toLowerCase()
bareEmail = _cbfi5l_3
def corsHeaders(req, env):
    origin = req.headers.get("Origin") or ""
    ok = String(env.ORIGINS or "").split(",").map(lambda x: x.trim()).filter(Boolean)
    allowed = ok.includes(origin) or regex("^http:\\/\\/(localhost|127\\.0\\.0\\.1)(:\\d+)?$", "").test(origin)
    return {"Access-Control-Allow-Origin": origin if allowed else (ok[0] or ""), "Access-Control-Allow-Headers": "Authorization, Content-Type", "Access-Control-Allow-Methods": "GET, POST, PATCH, DELETE, OPTIONS", "Access-Control-Max-Age": "86400", "Vary": "Origin"}
json = lambda data, status, cors: new Response(JSON.stringify(data), {"status": status or 200, "headers": Object.assign({"Content-Type": "application/json", "Cache-Control": "no-store"}, cors)})
class Problem(Error):
    def constructor(msg, status):
        super(msg)
        this.status = status or 400
# ---------- passwords and sign-in tokens ----------
async def hashPassword(password, saltB64):
    salt = unb64(saltB64) if saltB64 else crypto.getRandomValues(new Uint8Array(16))
    key = await crypto.subtle.importKey("raw", enc.encode(password), "PBKDF2", False, ["deriveBits"])
    bits = await crypto.subtle.deriveBits({"name": "PBKDF2", "hash": "SHA-256", "salt": salt, "iterations": 100000}, key, 256)
    return {"salt": b64(salt), "hash": b64(bits)}
@arrow
def _cbfi5l_4(a, b):
    if a.length != b.length:
        return False
    d = 0
    cfor let i = 0; i < a.length; i += 1:
        d |= a.charCodeAt(i) ^ b.charCodeAt(i)
    return d == 0
same = _cbfi5l_4
async def hmacKey(env):
    if (not env.SECRET) or (env.SECRET.length < 16):
        raise new Problem("The mail server is not finished being set up (it needs its SECRET)!", 500)
    return crypto.subtle.importKey("raw", enc.encode(env.SECRET), {"name": "HMAC", "hash": "SHA-256"}, False, ["sign", "verify"])
async def makeToken(env, username):
    payload = b64u(btoa(JSON.stringify({"u": username, "exp": Date.now() + (TOKEN_DAYS * 864e5)})))
    sig = b64u(b64(await crypto.subtle.sign("HMAC", await hmacKey(env), enc.encode(payload))))
    return {"token": (payload + ".") + sig, "expires": Date.now() + (TOKEN_DAYS * 864e5)}
async def whoIs(req, env):
    m = regex("^Bearer (.+)$", "").exec(req.headers.get("Authorization") or "")
    if not m:
        raise new Problem("Sign in first!", 401)
    payload, sig = m[1].split(".")
    if (not payload) or (not sig):
        raise new Problem("Sign in again!", 401)
    ok = False
    p = None
    try:
        ok = await crypto.subtle.verify("HMAC", await hmacKey(env), unb64(unb64u(sig)), enc.encode(payload))
        p = JSON.parse(atob(unb64u(payload)))
    except Exception as e:
        if e instanceof Problem:
            raise e
        ok = False
    if (((not ok) or (not p)) or (not p.u)) or (p.exp < Date.now()):
        raise new Problem("Your sign-in ran out, so please sign in again!", 401)
    acct = await env.DB.prepare("SELECT username, name FROM accounts WHERE username = ?").bind(p.u).first()
    if not acct:
        raise new Problem("That address no longer exists!", 401)
    return acct
addressOf = lambda env, u: (u + "@") + env.DOMAIN
# ---------- accounts ----------
def checkUsername(u):
    u = String(u or "").trim().toLowerCase()
    if (u.length < 3) or (u.length > 30):
        raise new Problem("Pick a name with 3 to 30 characters!")
    if (not regex("^[a-z0-9][a-z0-9._-]*[a-z0-9]$", "").test(u)) or regex("[._-]{2}", "").test(u):
        raise new Problem("Use letters, numbers, dots, dashes and underscores, starting and ending with a letter or number, with no two symbols in a row!")
    if RESERVED.has(u) or regex("^(admin|postmaster|abuse|root|support|noreply)", "").test(u):
        raise new Problem("That name is kept for the team, so please pick another!")
    return u
async def signup(req, env, body):
    u = checkUsername(body.username)
    pw = String(body.password or "")
    if pw.length < 8:
        raise new Problem("Use a password with at least 8 characters!")
    if pw.length > 200:
        raise new Problem("That password is too long!")
    ip = req.headers.get("CF-Connecting-IP") or "unknown"
    day = Date.now() - 864e5
    n = await env.DB.prepare("SELECT COUNT(*) AS n FROM signups WHERE ip = ? AND ts > ?").bind(ip, day).first()
    if n and (n.n >= 5):
        raise new Problem("That is plenty of new addresses for today, so please try again tomorrow!", 429)
    if await env.DB.prepare("SELECT 1 AS x FROM accounts WHERE username = ?").bind(u).first():
        raise new Problem("That address is already taken, so please pick another!", 409)
    h = await hashPassword(pw)
    name = clean(body.name, 60).replace(regex("[<>\"\\r\\n]", "g"), "").trim() or u
    await env.DB.batch([env.DB.prepare("INSERT INTO accounts (username, name, salt, hash, created) VALUES (?, ?, ?, ?, ?)").bind(u, name, h.salt, h.hash, Date.now()), env.DB.prepare("INSERT INTO signups (ip, ts) VALUES (?, ?)").bind(ip, Date.now()), env.DB.prepare("DELETE FROM signups WHERE ts < ?").bind(day - 864e5), env.DB.prepare("INSERT INTO messages (id, username, folder, from_addr, to_addr, subject, body, date, is_read, starred) VALUES (?, ?, 'inbox', ?, ?, ?, ?, ?, 0, 0)").bind(newId(), u, ("Yuzu <welcome@" + env.DOMAIN) + ">", addressOf(env, u), "Welcome to Yuzu!", ("Your new address is " + addressOf(env, u)) + "!\n\nWrite messages with Keydown (**bold**, #R(color ink)...) and Yuzu sends them as formatted email. Anyone can write to you at this address, and messages to other Yuzu addresses arrive instantly.", Date.now())])
    return Object.assign({"email": addressOf(env, u), "name": name}, await makeToken(env, u))
async def login(env, body):
    u = String(body.username or "").trim().toLowerCase().replace(new RegExp(("@" + env.DOMAIN.replace(regex("\\.", "g"), "\\.")) + "$"), "")
    row = await env.DB.prepare("SELECT * FROM accounts WHERE username = ?").bind(u).first()
    bad = new Problem("That address or password is not right!", 401)
    if not row:
        await hashPassword("x".repeat(8))
        raise bad
    # same wait either way
    if row.locked_until > Date.now():
        raise new Problem("Too many wrong tries, so please wait a few minutes and try again!", 429)
    h = await hashPassword(String(body.password or ""), row.salt)
    if not same(h.hash, row.hash):
        const fails = row.fails + 1
        await env.DB.prepare("UPDATE accounts SET fails = ?, locked_until = ? WHERE username = ?").bind(0 if (fails >= 8) else fails, (Date.now() + (15 * 60000)) if (fails >= 8) else 0, u).run()
        raise bad
    if row.fails:
        await env.DB.prepare("UPDATE accounts SET fails = 0 WHERE username = ?").bind(u).run()
    return Object.assign({"email": addressOf(env, u), "name": row.name}, await makeToken(env, u))
# ---------- messages ----------
view = lambda r: {"id": r.id, "folder": r.folder, "from": r.from_addr, "to": r.to_addr, "subject": r.subject, "body": r.body, "hasHtml": not (not r.has_html), "date": new Date(r.date).toISOString(), "read": not (not r.is_read), "starred": not (not r.starred), "msgId": r.msgid or ""}
async def list(env, acct, folder):
    # (the formatted version can be big, so lists only say whether there is one; it is fetched when a message is opened)
    sel = "SELECT id, username, folder, prev, from_addr, to_addr, subject, body, date, is_read, starred, msgid, (html IS NOT NULL AND html != '') AS has_html FROM messages WHERE username = ? AND "
    q = env.DB.prepare(sel + "starred = 1 AND folder != 'trash' ORDER BY date DESC LIMIT 100").bind(acct.username) if (folder == "starred") else env.DB.prepare(sel + "folder = ? ORDER BY date DESC LIMIT 100").bind(acct.username, folder if ["inbox", "sent", "trash"].includes(folder) else "inbox")
    return (await q.all()).results.map(view)
async def change(env, acct, id, body):
    row = await env.DB.prepare("SELECT * FROM messages WHERE id = ? AND username = ?").bind(id, acct.username).first()
    if not row:
        raise new Problem("That message is gone!", 404)
    sets = []
    vals = []
    if (typeof(body.read)) == "boolean":
        sets.push("is_read = ?")
        vals.push(1 if body.read else 0)
    if (typeof(body.starred)) == "boolean":
        sets.push("starred = ?")
        vals.push(1 if body.starred else 0)
    if (body.folder == "trash") and (row.folder != "trash"):
        sets.push("folder = 'trash'", "prev = ?")
        vals.push(row.folder)
    if (body.folder == "restore") and (row.folder == "trash"):
        sets.push("folder = ?", "prev = NULL")
        vals.push(row.prev or "inbox")
    if sets.length:
        await env.DB.prepare(("UPDATE messages SET " + sets.join(", ")) + " WHERE id = ?").bind(*vals, id).run()
store = lambda env, m: env.DB.prepare("INSERT INTO messages (id, username, folder, from_addr, to_addr, subject, body, date, is_read, starred, msgid, html) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?)").bind(newId(), m.username, m.folder, clean(m.from, 300), clean(m.to, 1000), clean(m.subject or "(No subject)", 300), clean(m.body, MAX_BODY), Date.now(), 1 if m.read else 0, clean(m.msgid, 300) or None, clean(m.html, MAX_HTML) if m.html else None)
async def send(env, acct, body):
    const list = (body.to if Array.isArray(body.to) else []).map(lambda a: {"email": String((a and a.email) or "").trim().toLowerCase(), "name": clean(a and a.name, 80).replace(regex("[<>\"\\r\\n]", "g"), "")})
    if not list.length:
        raise new Problem("Add someone to send it to first!")
    if list.length > 20:
        raise new Problem("That is too many people for one message (the limit is 20)!")
    bad = list.find(lambda a: (not regex("^[^\\s@<>,;\"]+@[^\\s@<>,;\"]+\\.[^\\s@<>,;\"]+$", "").test(a.email)) or (a.email.length > 200))
    if bad:
        raise new Problem(("\"" + bad.email) + "\" does not look like an email address!")
    subject = clean(body.subject, 300).replace(regex("[\\r\\n]+", "g"), " ").trim() or "(No subject)"
    text = clean(body.text, MAX_BODY)
    html = clean(body.html, MAX_BODY * 2)
    used = await env.DB.prepare("SELECT COUNT(*) AS n FROM messages WHERE username = ? AND folder = 'sent' AND date > ?").bind(acct.username, Date.now() - 864e5).first()
    if used and (used.n >= DAILY_SENDS):
        raise new Problem(("That is the limit of " + DAILY_SENDS) + " messages in a day, so please try again tomorrow!", 429)
    from_ = addressOf(env, acct.username)
    fromFull = ((acct.name + " <") + from_) + ">"
    dom = "@" + env.DOMAIN
    inside = list.filter(lambda a: a.email.endsWith(dom))
    outside = list.filter(lambda a: not a.email.endsWith(dom))
    writes = []
    for a in inside:
        const u = a.email.slice(0, -dom.length)
        if await env.DB.prepare("SELECT 1 AS x FROM accounts WHERE username = ?").bind(u).first():
            writes.push(store(env, {"username": u, "folder": "inbox", "from": fromFull, "to": list.map(lambda x: x.email).join(", "), "subject": subject, "body": text}))
        else:
            raise new Problem(("Nobody has " + a.email) + " yet!")
    if outside.length:
        if not env.EMAIL:
            raise new Problem(("Sending to addresses outside " + env.DOMAIN) + " is not turned on yet!", 501)
        try:
            await env.EMAIL.send({"from": {"email": from_, "name": acct.name}, "to": outside.map(lambda a: {"email": a.email, "name": a.name} if a.name else a.email), "subject": subject, "text": text or htmlToText(html), "html": html or undefined, "replyTo": from_})
        except Exception as e:
            raise new Problem("That could not be sent: " + clean(e and e.message, 200), 502)
    writes.push(store(env, {"username": acct.username, "folder": "sent", "from": fromFull, "to": list.map(lambda a: (((a.name + " <") + a.email) + ">") if a.name else a.email).join(", "), "subject": subject, "body": text, "read": True}))
    await env.DB.batch(writes)
    return {"ok": True}
# ---------- the web API ----------
async def handle(req, env):
    url = new URL(req.url)
    path = url.pathname.replace(regex("\\/+$", ""), "") or "/"
    method = req.method
    body = {}
    if (method == "POST") or (method == "PATCH"):
        try:
            body = await req.json()
        except Exception as e:
            raise new Problem("That request was not understood!")
    if (path == "/api/available") and (method == "GET"):
        let u
        try:
            u = checkUsername(url.searchParams.get("u"))
        except Exception as e:
            return {"available": False, "reason": e.message}
        const taken = await env.DB.prepare("SELECT 1 AS x FROM accounts WHERE username = ?").bind(u).first()
        return {"available": not taken, "email": addressOf(env, u), "reason": "That address is already taken!" if taken else ""}
    if (path == "/api/signup") and (method == "POST"):
        return signup(req, env, body)
    if (path == "/api/login") and (method == "POST"):
        return login(env, body)
    acct = await whoIs(req, env)
    if (path == "/api/me") and (method == "GET"):
        return {"email": addressOf(env, acct.username), "name": acct.name}
    if (path == "/api/messages") and (method == "GET"):
        return {"messages": await list(env, acct, url.searchParams.get("folder") or "inbox")}
    if (path == "/api/send") and (method == "POST"):
        return send(env, acct, body)
    mh = regex("^\\/api\\/messages\\/([a-f0-9]{32})\\/html$", "").exec(path)
    if mh and (method == "GET"):
        const r = await env.DB.prepare("SELECT html FROM messages WHERE id = ? AND username = ?").bind(mh[1], acct.username).first()
        if not r:
            raise new Problem("That message is gone!", 404)
        return {"html": r.html or ""}
    m = regex("^\\/api\\/messages\\/([a-f0-9]{32})$", "").exec(path)
    if m and (method == "PATCH"):
        await change(env, acct, m[1], body)
        return {"ok": True}
    if m and (method == "DELETE"):
        await env.DB.prepare("DELETE FROM messages WHERE id = ? AND username = ?").bind(m[1], acct.username).run()
        return {"ok": True}
    raise new Problem("Not found!", 404)
# small pictures that travel inside the message (cid:...) are put into the HTML as data: pictures so they still show
def inlineImages(html, attachments):
    if not html:
        return ""
    budget = 150000
    for a in attachments:
        const id = String(a.contentId or "").replace(regex("^<|>$", "g"), "")
        if ((not id) or (not regex("^image\\/(png|jpe?g|gif|webp)$", "i").test(a.mimeType or ""))) or (not a.content):
            continue
        const bytes = new Uint8Array(a.content) if (a.content instanceof ArrayBuffer) else new Uint8Array(a.content.buffer or a.content)
        if (bytes.length > 40000) or (bytes.length > budget):
            continue
        budget -= bytes.length
        html = html.split("cid:" + id).join((("data:" + a.mimeType) + ";base64,") + b64(bytes))
    return html
async def _cbfi5l_5(req, env):
    cors = corsHeaders(req, env)
    if req.method == "OPTIONS":
        return new Response(None, {"status": 204, "headers": cors})
    await ensureSchema(env)
    try:
        return json(await handle(req, env), 200, cors)
    except Exception as e:
        return json({"error": e.message if (e instanceof Problem) else "Something went wrong on the mail server!"}, e.status if (e instanceof Problem) else 500, cors)
async def _cbfi5l_6(message, env):
    # mail arriving for anything@radii-office.com (Cloudflare Email Routing: a catch-all rule that sends to this Worker)
    to = String(message.to or "").toLowerCase()
    at = to.lastIndexOf("@")
    user = to.slice(0, at)
    dom = to.slice(at + 1)
    if dom != env.DOMAIN:
        message.setReject("This is not one of our addresses")
        return
    row = await env.DB.prepare("SELECT 1 AS x FROM accounts WHERE username = ?").bind(user).first()
    if not row:
        message.setReject("There is no Yuzu address like that")
        return
    if message.rawSize > MAX_RAW:
        message.setReject("That message is too big")
        return
    await ensureSchema(env)
    parsed = await PostalMime.parse(await new Response(message.raw).arrayBuffer())
    text = (parsed.text or htmlToText(parsed.html)) or ""
    html = inlineImages(parsed.html or "", parsed.attachments or [])
    await store(env, {"username": user, "folder": "inbox", "from": addrOf(parsed.from) or message.from, "to": (parsed.to or []).map(addrOf).join(", ") or to, "subject": parsed.subject, "body": text, "html": html, "msgid": parsed.messageId}).run()
export default {"fetch": _cbfi5l_5, "email": _cbfi5l_6}
