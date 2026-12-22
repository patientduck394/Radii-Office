# radix: js strict wrap
# Yuzu Mail! Real email through Google (Gmail) or Microsoft (Outlook.com, Hotmail, Microsoft 365).
# You sign in with your own account in a pop-up window from Google or Microsoft: Yuzu never sees your password.
# Mail is fetched and sent straight from your browser to Gmail's or Microsoft Graph's own servers (nothing goes through Radii Office),
# and the sign-in token lives only in this browser tab (sessionStorage), so closing the tab signs you out of the mail connection.
# window.YuzuMail = { clientId, setClientIds, configured, hasSession, connect, disconnect, list, setRead, setStar, trash, untrash, remove, send, fromKeydown }
# ---------- sign-in settings: an OAuth "client ID" per provider (public, not a secret), from config.js or pasted in Yuzu ----------
CFG_KEY = "yuzu_client_ids"
def ids():
    o = {}
    try:
        o = JSON.parse(localStorage.getItem(CFG_KEY) or "{}") or {}
    except Exception as e:
        o = {}
    d = window.YUZU_CONFIG or {}
    return {"google": String(o.google or d.google or "").trim(), "microsoft": String(o.microsoft or d.microsoft or "").trim(), "api": String(o.api or d.api or "").trim().replace(regex(r"\/+$", ""), "")}
def clientId(p):
    return ids()["api" if p == "yuzu" else p] or ""
def setClientIds(g, m, api):
    try:
        localStorage.setItem(CFG_KEY, JSON.stringify({"google": String(g or "").trim(), "microsoft": String(m or "").trim(), "api": String(api or "").trim().replace(regex(r"\/+$", ""), "")}))
    except Exception as e:
        pass
# ---------- the token, kept for this browser tab only ----------
SESSION_KEY = "yuzu_session"
session = None
try:
    session = JSON.parse(sessionStorage.getItem(SESSION_KEY) or "null")
except Exception as e:
    session = None
def setSession(s):
    session = s
    try:
        if s:
            sessionStorage.setItem(SESSION_KEY, JSON.stringify(s))
        else:
            sessionStorage.removeItem(SESSION_KEY)
    except Exception as e:
        pass
def hasSession(provider):
    return not not session and (not provider or session.provider == provider) and (session.expires > Date.now() + 30000 or not not session.refresh)
class Expired(Error):
    pass
async def token():
    if not session:
        raise Expired("Sign in first!")
    if session.expires > Date.now() + 60000:
        return session.token
    if session.provider == "microsoft" and session.refresh:
        await msRefresh()
        return session.token
    setSession(None)
    raise Expired("Your sign-in ran out, so please sign in again!")
def expired():
    setSession(None)
    return Expired("Your sign-in ran out, so please sign in again!")
# ---------- little helpers ----------
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
def utf8b64(s):
    return btoa(unescape(encodeURIComponent(s)))
def b64url(s):
    return utf8b64(s).replace(regex(r"\+", "g"), "-").replace(regex(r"\/", "g"), "_").replace(regex(r"=+$", ""), "")
def wrap76(s):
    return s.replace(regex(r"(.{76})", "g"), "$1\r\n")
def fromB64url(s):
    s = String(s or "").replace(regex(r"-", "g"), "+").replace(regex(r"_", "g"), "/")
    while s.length % 4:
        s += "="
    bin = atob(s)
    bytes = Uint8Array(bin.length)
    for i in range(bin.length):
        bytes[i] = bin.charCodeAt(i)
    return TextDecoder("utf-8").decode(bytes)
def htmlToText(h):
    return String(h or "").replace(regex(r"<(style|script)[\s\S]*?<\/\1>", "gi"), "").replace(regex(r"<br\s*\/?>", "gi"), "\n").replace(regex(r"<\/(p|div|tr|li|h[1-6])>", "gi"), "\n").replace(regex(r"<[^>]+>", "g"), "").replace(regex(r"&nbsp;", "g"), " ").replace(regex(r"&amp;", "g"), "&").replace(regex(r"&lt;", "g"), "<").replace(regex(r"&gt;", "g"), ">").replace(regex(r"&quot;", "g"), "\"").replace(regex(r"&#39;", "g"), "'").replace(regex(r"\n{3,}", "g"), "\n\n").trim()
def iso(d, fallback):
    t = Date(d)
    return Date(fallback or Date.now()).toISOString() if isNaN(t) else t.toISOString()
# ---------- what you write (Keydown) becomes a plain-text part and a simple HTML part, so every mail app shows it ----------
def stripKeydown(s):
    return String(s).replace(regex(r"!![#^~=+%:;\-?\/][A-Z]{1,2}#([^#\n]*?)#", "g"), "$1").replace(regex(r"\*sp\(([^()\n]*)\)", "g"), "$1").replace(regex(r"&&([^&\n]+)&&", "g"), "$1").replace(regex(r"(^|[^\w&])&(?=[^\s&])([^\s&](?:[^&\n]*[^\s&])?)&(?![\w&])", "g"), "$1$2").replace(regex(r"#[A-Z]{1,3}(?:\.[a-z]+)?\(([^)\n]*)\)", "g"), "$1").replace(regex(r"=\+?[A-Z]{1,3}\+?=([\s\S]*?)=\+?[A-Z]{1,3}\+?=", "g"), "$1").replace(regex(r"\+\+[A-Z]{1,3}[+=*^:!~%?]([\s\S]*?)\+\+", "g"), "$1").replace(regex(r"#[A-Z]{1,3}#([\s\S]*?)(?:##|#_|#~|#=|#\]|#-|#\[\[|#\[|#>|#)", "g"), "$1")
def inlineHtml(t):
    h = esc(t)
    # math ($x^2$) has no email-safe form, so it shows as its LaTeX in a code span, kept away from the bold and italic rules below
    keep = []
    def replace_m(m, pre, tex):
        keep.push("<code>" + tex + "</code>")
        return pre + "\u0001" + (keep.length - 1) + "\u0001"
    h = h.replace(regex(r"(^|[^\w$])\$(?=\S)([^$\n]*?\S)\$(?![\w$])", "g"), replace_m)
    h = h.replace(regex(r"`([^`\n]+)`", "g"), "<code>$1</code>")
    h = h.replace(regex(r"\*\*([^*\n]+)\*\*", "g"), "<strong>$1</strong>")
    h = h.replace(regex(r"(^|[^*])\*([^*\n]+)\*(?!\*)", "g"), "$1<em>$2</em>")
    h = h.replace(regex(r"(https?:\/\/[^\s<]+[^\s<.,;:!?)])", "g"), "<a href=\"$1\">$1</a>")
    def replace_m_2(m, n):
        return keep[+n]
    return h.replace(regex(r"\u0001(\d+)\u0001", "g"), replace_m_2)
def fromKeydown(kd):
    lines = stripKeydown(String(kd or "").replace(regex(r"\r", "g"), "")).split("\n")
    text = []
    html = []
    list = False
    quote = []
    def endList():
        if list:
            html.push("</ul>")
            list = False
    def endQuote():
        if quote.length:
            html.push("<blockquote style=\"margin:0 0 0 4px;padding-left:10px;border-left:3px solid #c8dcff;color:#44557a\">" + quote.join("<br>") + "</blockquote>")
            quote = []
    def each_l(l):
        let m
        # styled quotes (!> ?> >> %> ...) go out as plain quotes
        l = l.replace(regex(r"^(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>)\s+", ""), "> ")
        if (m := regex(r"^>\s?(.*)$", "").exec(l)):
            endList()
            quote.push(inlineHtml(m[1]))
            text.push("> " + m[1])
            return
        endQuote()
        if (m := regex(r"^(#{1,3})\s+(.*)$", "").exec(l)):
            endList()
            html.push("<h" + (m[1].length + 1) + " style=\"margin:.6em 0 .3em\">" + inlineHtml(m[2]) + "</h" + (m[1].length + 1) + ">")
            text.push(m[2])
            return
        if (m := regex(r"^[*+\-.~=]\s+(.*)$", "").exec(l)):
            if not list:
                html.push("<ul>")
                list = True
            html.push("<li>" + inlineHtml(m[1]) + "</li>")
            text.push("- " + m[1].replace(regex(r"\*\*", "g"), ""))
            return
        endList()
        # ::divider{style|Title} and ::pagebreak become a rule (with the title in the middle), a leading | is an indent step
        if (m := regex(r"^::(divider|pagebreak)(?:\{([^}]*)\})?\s*$", "").exec(l.trim())):
            title = String(m[2] or "").split("|")[1] or "" if m[1] == "divider" else ""
            html.push("<div style=\"text-align:center;color:#44557a;margin:8px 0;border-top:1px solid #c8dcff;line-height:0\"><span style=\"background:#fff;padding:0 10px;line-height:1\">" + esc(title.trim()) + "</span></div>" if title.trim() else "<hr style=\"border:0;border-top:1px solid #c8dcff;margin:10px 0\">")
            text.push("--- " + title.trim() + " ---" if title.trim() else "----------")
            return
        if (m := regex(r"^(\|+)\s*(.*)$", "").exec(l)):
            n = Math.min(8, m[1].length)
            html.push("<div>" + "&nbsp;".repeat(n * 4) + inlineHtml(m[2]) + "</div>")
            text.push("    ".repeat(n) + m[2])
            return
        html.push("<div>" + inlineHtml(l) + "</div>" if l.trim() else "<div><br></div>")
        text.push(l.replace(regex(r"\*\*([^*]+)\*\*", "g"), "$1").replace(regex(r"(^|[^*])\*([^*\n]+)\*", "g"), "$1$2").replace(regex(r"`([^`]+)`", "g"), "$1"))
    lines.forEach(each_l)
    endList()
    endQuote()
    return {"text": text.join("\n"), "html": "<div style=\"font:14px/1.5 -apple-system,Segoe UI,Helvetica,Arial,sans-serif\">" + html.join("") + "</div>"}
def parseAddr(s):
    s = String(s or "").trim()
    m = regex(r"^(.*?)\s*<([^>]+)>$", "").exec(s)
    return {"name": m[1].replace(regex(r'^"|"$', "g"), "").trim(), "email": m[2].trim()} if m else {"name": "", "email": s}
def addrList(s):
    def keep_a(a):
        return a.email
    return String(s or "").split(regex(r"[,;]", "")).map(parseAddr).filter(keep_a)
def hdrAddr(a):
    return "\"" + a.name.replace(regex(r'"', "g"), "") + "\" <" + a.email + ">" if a.name else a.email
def hdrText(s):
    return s if regex(r"^[\x20-\x7e]*$", "").test(s) else "=?UTF-8?B?" + utf8b64(s) + "?="
def buildMime(o):
    b = "yuzu_" + Math.random().toString(36).slice(2) + Date.now().toString(36)
    head = ["From: " + hdrAddr(o.from), "To: " + o.to.map(hdrAddr).join(", "), "Subject: " + hdrText(o.subject), "Date: " + Date().toUTCString(), "MIME-Version: 1.0"]
    if o.inReplyTo:
        head.push("In-Reply-To: " + o.inReplyTo, "References: " + o.inReplyTo)
    head.push("Content-Type: multipart/alternative; boundary=\"" + b + "\"")
    def part(type, body):
        return "--" + b + "\r\nContent-Type: " + type + "; charset=\"UTF-8\"\r\nContent-Transfer-Encoding: base64\r\n\r\n" + wrap76(utf8b64(body)) + "\r\n"
    return head.join("\r\n") + "\r\n\r\n" + part("text/plain", o.text) + part("text/html", o.html) + "--" + b + "--\r\n"
# ==================================================================
# GOOGLE (Gmail API, Google Identity Services)
# ==================================================================
GSCOPE = "openid email profile https://www.googleapis.com/auth/gmail.modify https://www.googleapis.com/auth/gmail.send"
def loadGsi():
    def fn_ok(ok, bad):
        if window.google and google.accounts and google.accounts.oauth2:
            ok()
            return
        s = document.createElement("script")
        s.src = "https://accounts.google.com/gsi/client"
        s.async = True
        def onload_2():
            return ok()
        s.onload = onload_2
        def onerror_2():
            return bad(Error("Google sign-in could not load! Check your internet connection!"))
        s.onerror = onerror_2
        document.head.appendChild(s)
    return Promise(fn_ok)
async def googleConnect():
    await loadGsi()
    def fn_ok_2(ok, bad):
        def callback_2(r):
            if r.error:
                bad(Error(r.error_description or r.error))
                return
            if not regex(r"gmail\.modify", "").test(r.scope or "") or not regex(r"gmail\.send", "").test(r.scope or ""):
                bad(Error("Yuzu needs permission to read and send mail, so please allow both when Google asks!"))
                return
            setSession({"provider": "google", "token": r.access_token, "expires": Date.now() + (+r.expires_in or 3600) * 1000})
            ok()
        def error_callback_2(e):
            return bad(Error("The sign-in window was closed!" if e and e.type == "popup_closed" else e and (e.message or e.type) or "Google sign-in failed!"))
        tc = google.accounts.oauth2.initTokenClient({"client_id": clientId("google"), "scope": GSCOPE, "callback": callback_2, "error_callback": error_callback_2})
        tc.requestAccessToken({"prompt": "select_account"})
    await Promise(fn_ok_2)
    r = await fetch("https://www.googleapis.com/oauth2/v3/userinfo", {"headers": {"Authorization": "Bearer " + await token()}})
    if not r.ok:
        raise Error("Google would not say who you are (" + r.status + ")!")
    u = await r.json()
    return {"provider": "google", "email": u.email, "name": u.name or u.email}
GAPI = "https://gmail.googleapis.com/gmail/v1/users/me"
async def gfetch(path, opt):
    t = await token()
    r = await fetch(GAPI + path, Object.assign({}, opt, {"headers": Object.assign({"Authorization": "Bearer " + t, "Content-Type": "application/json"}, opt and opt.headers or {})}))
    if r.status == 401:
        raise expired()
    if not r.ok:
        m = ""
        try:
            m = (await r.json()).error.message
        except Exception as e:
            pass
        raise Error(m or "Gmail answered " + r.status + "!")
    return None if r.status == 204 else r.json()
def gBody(payload):
    plain = ""
    html = ""
    js(r"""(function walk(p) {
            if (!p) return;
            const data = p.body && p.body.data;
            if (data && /^text\/plain/i.test(p.mimeType || '') && !plain) plain = fromB64url(data);
            else if (data && /^text\/html/i.test(p.mimeType || '') && !html) html = fromB64url(data);
            (p.parts || []).forEach(walk);
        })(payload);""")
    return (plain or htmlToText(html)).replace(regex(r"\r", "g"), "")
# the formatted (HTML) version of a Gmail message, when it has one
def gHtml(payload):
    html = ""
    js(r"""(function walk(p) {
            if (!p || html) return;
            const data = p.body && p.body.data;
            if (data && /^text\/html/i.test(p.mimeType || '')) { html = fromB64url(data); return; }
            (p.parts || []).forEach(walk);
        })(payload);""")
    return html
def gMessage(m, asFolder):
    h = {}
    def each_x(x):
        h[x.name.toLowerCase()] = x.value
    (m.payload and m.payload.headers or []).forEach(each_x)
    L = m.labelIds or []
    return {"id": m.id, "remote": True, "provider": "google", "threadId": m.threadId, "msgId": h["message-id"] or "", "folder": "trash" if L.includes("TRASH") else ("sent" if L.includes("SENT") else ("drafts" if L.includes("DRAFT") else ("inbox" if asFolder == "starred" else asFolder))), "from": h.from or "", "to": h.to or "", "subject": h.subject or "", "date": iso(h.date, +m.internalDate), "read": not L.includes("UNREAD"), "starred": L.includes("STARRED"), "body": gBody(m.payload) or m.snippet or "", "html": gHtml(m.payload)}
GLABEL = {"inbox": "INBOX", "starred": "STARRED", "sent": "SENT", "trash": "TRASH"}
async def googleList(folder):
    q = "?maxResults=30&labelIds=" + GLABEL[folder] + ("&includeSpamTrash=true" if folder == "trash" else "")
    res = await gfetch("/messages" + q)
    def map_x(x):
        def on_error():
            return None
        return gfetch("/messages/" + x.id + "?format=full").catch(on_error)
    full = await Promise.all((res.messages or []).map(map_x))
    def map_m(m):
        return gMessage(m, folder)
    return full.filter(Boolean).map(map_m)
def gModify(m, add, remove):
    return gfetch("/messages/" + m.id + "/modify", {"method": "POST", "body": JSON.stringify({"addLabelIds": add, "removeLabelIds": remove})})
# ==================================================================
# MICROSOFT (Microsoft Graph, OAuth code + PKCE in a pop-up)
# ==================================================================
MAUTH = "https://login.microsoftonline.com/common/oauth2/v2.0"
MSCOPE = "openid profile email offline_access User.Read Mail.ReadWrite Mail.Send"
def redirectUri():
    return URL("auth.html", document.baseURI).href
def rnd(n):
    a = Uint8Array(n)
    crypto.getRandomValues(a)
    def from_fn_x(x):
        return ("0" + x.toString(16)).slice(-2)
    return Array.from(a, from_fn_x).join("")
async def challenge(v):
    d = await crypto.subtle.digest("SHA-256", TextEncoder().encode(v))
    return btoa(String.fromCharCode.apply(None, Uint8Array(d))).replace(regex(r"\+", "g"), "-").replace(regex(r"\/", "g"), "_").replace(regex(r"=+$", ""), "")
async def msToken(params):
    r = await fetch(MAUTH + "/token", {"method": "POST", "headers": {"Content-Type": "application/x-www-form-urlencoded"}, "body": URLSearchParams(Object.assign({"client_id": clientId("microsoft"), "scope": MSCOPE}, params)).toString()})
    def on_error_2():
        return {}
    j = await r.json().catch(on_error_2)
    if not r.ok or not j.access_token:
        raise Error(j.error_description.split("\r")[0] if j.error_description else "Microsoft sign-in failed (" + r.status + ")!")
    setSession({"provider": "microsoft", "token": j.access_token, "expires": Date.now() + (+j.expires_in or 3600) * 1000, "refresh": j.refresh_token or session and session.refresh or ""})
async def msRefresh():
    try:
        await msToken({"grant_type": "refresh_token", "refresh_token": session.refresh})
    except Exception as e:
        setSession(None)
        raise Expired("Your sign-in ran out, so please sign in again!")
async def microsoftConnect():
    verifier = rnd(32)
    state = rnd(8)
    url = MAUTH + "/authorize?" + URLSearchParams({"client_id": clientId("microsoft"), "response_type": "code", "redirect_uri": redirectUri(), "response_mode": "query", "scope": MSCOPE, "state": state, "code_challenge": await challenge(verifier), "code_challenge_method": "S256", "prompt": "select_account"}).toString()
    w = window.open(url, "yuzu-sign-in", "width=520,height=700")
    if not w:
        raise Error("Your browser blocked the sign-in window! Allow pop-ups for this page and try again!")
    def fn_ok_3(ok, bad):
        def done():
            window.removeEventListener("message", on)
            clearInterval(poll)
        def on(e):
            if e.origin != location.origin or not e.data or e.data.type != "yuzu-auth":
                return
            done()
            if e.data.state != state:
                bad(Error("That sign-in did not match, so please try again!"))
                return
            if e.data.error:
                bad(Error(e.data.error_description or e.data.error))
                return
            ok(e.data.code)
        def every_2():
            if w.closed:
                done()
                bad(Error("The sign-in window was closed!"))
        poll = setInterval(every_2, 600)
        window.addEventListener("message", on)
    code = await Promise(fn_ok_3)
    await msToken({"grant_type": "authorization_code", "code": code, "redirect_uri": redirectUri(), "code_verifier": verifier})
    me = await mfetch("/me?$select=displayName,mail,userPrincipalName")
    return {"provider": "microsoft", "email": me.mail or me.userPrincipalName, "name": me.displayName or me.mail or me.userPrincipalName}
MAPI = "https://graph.microsoft.com/v1.0"
async def mfetch(path, opt):
    t = await token()
    r = await fetch(MAPI + path, Object.assign({}, opt, {"headers": Object.assign({"Authorization": "Bearer " + t, "Content-Type": "application/json", "Prefer": "outlook.body-content-type=\"text\""}, opt and opt.headers or {})}))
    if r.status == 401:
        raise expired()
    if not r.ok:
        m = ""
        try:
            m = (await r.json()).error.message
        except Exception as e:
            pass
        raise Error(m or "Microsoft answered " + r.status + "!")
    return None if r.status == 204 or r.status == 202 else r.json()
def mAddr(x):
    return (x.emailAddress.name + " <" + x.emailAddress.address + ">" if x.emailAddress.name else x.emailAddress.address) if x and x.emailAddress else ""
MFOLDER = {"inbox": "inbox", "sent": "sentitems", "trash": "deleteditems"}
def mMessage(m, folder):
    return {"id": m.id, "remote": True, "provider": "microsoft", "threadId": m.conversationId, "msgId": m.internetMessageId or "", "folder": "inbox" if folder == "starred" else folder, "from": mAddr(m.from), "to": (m.toRecipients or []).map(mAddr).join(", "), "subject": m.subject or "", "date": iso(m.receivedDateTime or m.sentDateTime), "read": m.isRead != False, "starred": not not (m.flag and m.flag.flagStatus == "flagged"), "body": (htmlToText(m.body.content) if m.body and m.body.contentType == "html" else m.body and m.body.content or m.bodyPreview or "").replace(regex(r"\r", "g"), ""), "html": m.body.content or "" if m.body and m.body.contentType == "html" else ""}
MSELECT = "$select=id,subject,from,toRecipients,receivedDateTime,sentDateTime,isRead,flag,body,bodyPreview,conversationId,internetMessageId"
async def microsoftList(folder):
    url = "/me/messages?$filter=flag/flagStatus eq 'flagged'&$top=30&" + MSELECT if folder == "starred" else "/me/mailFolders/" + MFOLDER[folder] + "/messages?$top=30&$orderby=" + ("sentDateTime" if folder == "sent" else "receivedDateTime") + " desc&" + MSELECT
    res = await mfetch(url.replace(regex(r" ", "g"), "%20"))
    def map_m_2(m):
        return mMessage(m, folder)
    return (res.value or []).map(map_m_2)
# ==================================================================
# the one set of calls Yuzu uses, for either provider
# ==================================================================
# ---------- a Yuzu address (name@radii-office.com): Radii Office's own mail server, signed in with a name and password ----------
async def yfetch(path, opt, noAuth):
    api = clientId("yuzu")
    if not api:
        raise Error("The Yuzu mail server is not set up yet!")
    headers = Object.assign({"Content-Type": "application/json"}, {} if noAuth else {"Authorization": "Bearer " + await token()})
    let r
    try:
        r = await fetch(api + path, Object.assign({}, opt, {"headers": headers}))
    except Exception as e:
        raise Error("Could not reach the Yuzu mail server, so check your connection!")
    j = None
    try:
        j = await r.json()
    except Exception as e:
        j = None
    if r.status == 401 and not noAuth:
        raise expired()
    if not r.ok:
        raise Error(j and j.error or "The Yuzu mail server said no (" + r.status + ")!")
    return j
async def yuzuConnect(c):
    c = c or {}
    j = await yfetch("/api/signup" if c.create else "/api/login", {"method": "POST", "body": JSON.stringify({"username": c.username, "password": c.password, "name": c.name})}, True)
    setSession({"provider": "yuzu", "token": j.token, "expires": j.expires})
    return {"provider": "yuzu", "email": j.email, "name": j.name or j.email}
async def yuzuList(folder):
    j = await yfetch("/api/messages?folder=" + encodeURIComponent(folder))
    def map_m_3(m):
        return Object.assign({}, m, {"remote": True, "provider": "yuzu", "threadId": ""})
    return (j.messages or []).map(map_m_3)
def yPatch(m, body):
    return yfetch("/api/messages/" + m.id, {"method": "PATCH", "body": JSON.stringify(body)})
def yuzuAvailable(u):
    return yfetch("/api/available?u=" + encodeURIComponent(u), None, True)
def set_read(m, v):
    return yPatch(m, {"read": not not v})
def set_star(m, v):
    return yPatch(m, {"starred": not not v})
def trash_2(m):
    return yPatch(m, {"folder": "trash"})
def untrash_2(m):
    return yPatch(m, {"folder": "restore"})
def remove_2(m):
    return yfetch("/api/messages/" + m.id, {"method": "DELETE"})
def send_2(o):
    return yfetch("/api/send", {"method": "POST", "body": JSON.stringify({"to": o.to, "subject": o.subject, "text": o.text, "html": o.html})})
def set_read_2(m, v):
    return gModify(m, [], ["UNREAD"]) if v else gModify(m, ["UNREAD"], [])
def set_star_2(m, v):
    return gModify(m, ["STARRED"], []) if v else gModify(m, [], ["STARRED"])
def trash_3(m):
    return gfetch("/messages/" + m.id + "/trash", {"method": "POST"})
def untrash_3(m):
    return gfetch("/messages/" + m.id + "/untrash", {"method": "POST"})
def remove_3(m):
    return gfetch("/messages/" + m.id, {"method": "DELETE"})
def send_3(o):
    return gfetch("/messages/send", {"method": "POST", "body": JSON.stringify(Object.assign({"raw": b64url(buildMime(o))}, {"threadId": o.threadId} if o.threadId else {}))})
def set_read_3(m, v):
    return mfetch("/me/messages/" + m.id, {"method": "PATCH", "body": JSON.stringify({"isRead": not not v})})
def set_star_3(m, v):
    return mfetch("/me/messages/" + m.id, {"method": "PATCH", "body": JSON.stringify({"flag": {"flagStatus": "flagged" if v else "notFlagged"}})})
def trash_4(m):
    return mfetch("/me/messages/" + m.id + "/move", {"method": "POST", "body": JSON.stringify({"destinationId": "deleteditems"})})
def untrash_4(m):
    return mfetch("/me/messages/" + m.id + "/move", {"method": "POST", "body": JSON.stringify({"destinationId": "inbox"})})
def remove_4(m):
    return mfetch("/me/messages/" + m.id, {"method": "DELETE"})
def send_4(o):
    def map_a(a):
        return {"emailAddress": {"address": a.email, "name": a.name or undefined}}
    return mfetch("/me/sendMail", {"method": "POST", "body": JSON.stringify({"message": {"subject": o.subject, "body": {"contentType": "HTML", "content": o.html}, "toRecipients": o.to.map(map_a)}, "saveToSentItems": True})})
P = {"yuzu": {"connect": yuzuConnect, "list": yuzuList, "setRead": set_read, "setStar": set_star, "trash": trash_2, "untrash": untrash_2, "remove": remove_2, "send": send_2}, "google": {"connect": googleConnect, "list": googleList, "setRead": set_read_2, "setStar": set_star_2, "trash": trash_3, "untrash": untrash_3, "remove": remove_3, "send": send_3}, "microsoft": {"connect": microsoftConnect, "list": microsoftList, "setRead": set_read_3, "setStar": set_star_3, "trash": trash_4, "untrash": untrash_4, "remove": remove_4, "send": send_4}}
def need(p):
    if not P[p]:
        raise Error("Unknown mail account type!")
    return P[p]
def configured_2(p):
    return not not clientId(p)
def origin_2():
    return location.origin
async def connect_2(p, creds):
    a = await need(p).connect(creds)
    return a
def disconnect_2():
    s = session
    setSession(None)
    try:
        if s and s.provider == "google" and window.google and google.accounts and google.accounts.oauth2:
            def revoke_fn():
                pass
            google.accounts.oauth2.revoke(s.token, revoke_fn)
    except Exception as e:
        pass
def list_2(p, f):
    return need(p).list(f)
def set_read_4(p, m, v):
    return need(p).setRead(m, v)
def set_star_4(p, m, v):
    return need(p).setStar(m, v)
def trash_5(p, m):
    return need(p).trash(m)
def untrash_5(p, m):
    return need(p).untrash(m)
def remove_5(p, m):
    return need(p).remove(m)
def send_5(p, o):
    return need(p).send(o)
async def load_html(p, m):
    # the formatted version of a Yuzu-server message is fetched only when it is opened (lists stay small); Gmail and Microsoft bring it with the message
    if m.html or not m.hasHtml or p != "yuzu":
        return m.html or ""
    j = await yfetch("/api/messages/" + m.id + "/html")
    m.html = j and j.html or ""
    return m.html
window.YuzuMail = {"clientId": clientId, "setClientIds": setClientIds, "configured": configured_2, "hasSession": hasSession, "ids": ids, "redirectUri": redirectUri, "origin": origin_2, "connect": connect_2, "yuzuAvailable": yuzuAvailable, "disconnect": disconnect_2, "list": list_2, "setRead": set_read_4, "setStar": set_star_4, "trash": trash_5, "untrash": untrash_5, "remove": remove_5, "send": send_5, "loadHtml": load_html, "fromKeydown": fromKeydown, "parseAddr": parseAddr, "addrList": addrList, "Expired": Expired, "htmlToText": htmlToText}
