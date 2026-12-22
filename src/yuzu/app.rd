# radix: js strict wrap
# Yuzu! Real email in your browser: sign in with Google or Microsoft, read your inbox, and send mail for real, with Keydown in
# every message you write (bold, gel orbs, highlights, links...) and a .YZ file for backing up your drafts and local messages!
# The mail itself lives at Gmail or Outlook: Yuzu loads it into this page and never keeps a copy of other people's messages on this device.
def $(id):
    return document.getElementById(id)
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
def uid(p):
    return p + "-" + Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 7)
STORAGE_KEY = "yuzu_mail_v1"
FOLDERS = {"inbox": "Inbox", "starred": "Starred", "sent": "Sent", "drafts": "Drafts", "trash": "Trash"}
# line icons (SVG, they take the text colour), one set for the whole app
PATHS = {"inbox": "<path d=\"M22 12h-6l-2 3h-4l-2-3H2\"/><path d=\"M5.5 5.1 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.5-6.9A2 2 0 0 0 16.7 4H7.3a2 2 0 0 0-1.8 1.1z\"/>", "starred": "<path d=\"M12 2l3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z\"/>", "star": "<path d=\"M12 2l3.1 6.3 6.9 1-5 4.9 1.2 6.8L12 17.8 5.8 21l1.2-6.8-5-4.9 6.9-1z\"/>", "sent": "<path d=\"M22 2 11 13\"/><path d=\"M22 2l-7 20-4-9-9-4z\"/>", "drafts": "<path d=\"M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z\"/><path d=\"M14 2v6h6M8 13h8M8 17h5\"/>", "trash": "<path d=\"M3 6h18M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6M10 11v6M14 11v6\"/>", "reply": "<path d=\"M9 14 4 9l5-5\"/><path d=\"M20 20v-7a4 4 0 0 0-4-4H4\"/>", "forward": "<path d=\"m15 14 5-5-5-5\"/><path d=\"M4 20v-7a4 4 0 0 1 4-4h12\"/>", "download": "<path d=\"M12 3v12M7 10l5 5 5-5M4 21h16\"/>", "upload": "<path d=\"M12 15V3M7 8l5-5 5 5M4 21h16\"/>", "sync": "<path d=\"M21 12a9 9 0 0 1-15.5 6.2L3 16\"/><path d=\"M3 21v-5h5\"/><path d=\"M3 12A9 9 0 0 1 18.5 5.8L21 8\"/><path d=\"M21 3v5h-5\"/>", "layout": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"2\"/><path d=\"M3 9h18M9 21V9\"/>", "close": "<path d=\"M18 6 6 18M6 6l12 12\"/>", "restore": "<path d=\"M3 7v6h6\"/><path d=\"M21 17a9 9 0 0 0-9-9 9 9 0 0 0-6 2.3L3 13\"/>", "check": "<path d=\"M20 6 9 17l-5-5\"/>", "mail": "<rect x=\"2\" y=\"4\" width=\"20\" height=\"16\" rx=\"2\"/><path d=\"m22 7-10 6L2 7\"/>", "compose": "<path d=\"M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7\"/><path d=\"M18.5 2.5a2.1 2.1 0 0 1 3 3L12 15l-4 1 1-4z\"/>", "edit": "<path d=\"M12 20h9\"/><path d=\"M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4z\"/>"}
def ico(n, fill):
    return "<svg class=\"yz-ico\" viewBox=\"0 0 24 24\" fill=\"" + ("currentColor" if fill else "none") + "\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + (PATHS[n] or "") + "</svg>"
PROVIDERS = {"yuzu": "Yuzu", "google": "Google", "microsoft": "Microsoft"}
DOMAIN = (window.YUZU_CONFIG or {}).domain or "radii-office.com"
LOGO = {"yuzu": "<img src=\"favicon.svg\" alt=\"\" width=\"20\" height=\"20\">", "google": "<svg viewBox=\"0 0 48 48\" aria-hidden=\"true\"><path fill=\"#EA4335\" d=\"M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z\"/><path fill=\"#4285F4\" d=\"M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z\"/><path fill=\"#FBBC05\" d=\"M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z\"/><path fill=\"#34A853\" d=\"M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z\"/></svg>", "microsoft": "<svg viewBox=\"0 0 23 23\" aria-hidden=\"true\"><path fill=\"#f35325\" d=\"M1 1h10v10H1z\"/><path fill=\"#81bc06\" d=\"M12 1h10v10H12z\"/><path fill=\"#05a6f0\" d=\"M1 12h10v10H1z\"/><path fill=\"#ffba08\" d=\"M12 12h10v10H12z\"/></svg>"}
# ---------- state + storage ----------
# emails: what is on screen (in local mode it is the same list as local; signed in, it is the loaded mail plus local drafts)
# local: messages kept on this device (drafts, and anything written before signing in), the only mail saved to storage
state = {"folder": "inbox", "emails": [], "local": [], "activeId": None, "query": "", "compose": None, "view": "list", "account": None, "loading": False, "error": "", "sending": False}
remote = {}
# folder -> loaded messages (memory only)
# Yuzu used to start with ten demo messages: a one-time cleanup removes exactly those (matched by sender and subject), never anything you wrote
DEMO = ["Marina Costa <marina@dolphins.swim>|Pool party this Saturday!", "Kai Lindqvist <kai@sharks.swim>|Lane 4 is booked for tomorrow", "Radii Office <team@radii-office.com>|Welcome to Yuzu!", "Ana Ruiz <ana@otters.swim>|Re: Saturday swim meet results", "Pool Maintenance <noreply@pool.local>|Diving pool closed for repairs", "Tomás Reyes <tomas@dolphins.swim>|Relay team for next month?", "Zoe Park <zoe@seals.swim>|Thanks for the lesson tips!", "you@yuzu.mail|Re: Lane 4 is booked for tomorrow", "you@yuzu.mail|Great meet today!", "you@yuzu.mail|Question about the winter schedule"]
def isDemo(m):
    return DEMO.includes(m.from + "|" + m.subject)
def load():
    try:
        raw = localStorage.getItem(STORAGE_KEY)
        if raw:
            data = JSON.parse(raw)
            if Array.isArray(data.emails):
                def keep_m(m):
                    return not isDemo(m)
                state.local = data.emails if data.demoRemoved else data.emails.filter(keep_m)
                if data.account and data.account.email and data.account.provider:
                    state.account = data.account
                if not data.demoRemoved:
                    save()
    except Exception as e:
        # ignore and start empty
        pass
    rebuild()
saveTimer = 0
def save():
    clearTimeout(saveTimer)
    def later():
        try:
            localStorage.setItem(STORAGE_KEY, JSON.stringify({"emails": state.local, "demoRemoved": True, "account": state.account}))
        except Exception as e:
            toast("This browser's storage is full, so the newest changes could not be saved!")
    saveTimer = setTimeout(later, 150)
def online():
    return not not state.account and not not window.YuzuMail and YuzuMail.hasSession(state.account.provider)
def rebuild():
    if not state.account:
        state.emails = state.local
        return
    map = Map()
    def each_f(f):
        def each_m(m):
            if not map.has(m.id):
                map.set(m.id, m)
        return (remote[f] or []).forEach(each_m)
    Object.keys(remote).forEach(each_f)
    def keep_m_2(m):
        return m.folder == "drafts"
    state.emails = Array.from(map.values()).concat(state.local.filter(keep_m_2))
# ---------- little helpers the ribbon (office.js) also needs ----------
renderHooks = []
def render():
    def each_fn(fn):
        try:
            fn()
        except Exception as e:
            console.error(e)
    renderHooks.forEach(each_fn)
def toast(msg):
    try:
        if window.OfficeShell:
            window.OfficeShell.toast(msg)
            return
    except Exception as e:
        pass
    t = $("yz-toast")
    if not t:
        alert(msg)
        return
    t.textContent = msg
    t.classList.add("on")
    clearTimeout(toast._t)
    def later_2():
        return t.classList.remove("on")
    toast._t = setTimeout(later_2, 2600)
def emails():
    return state.emails
def byId(id):
    def find_m(m):
        return m.id == id
    return state.emails.find(find_m)
def inFolder(f):
    def keep_m_3(m):
        return m.folder == f
    return state.emails.filter(keep_m_3)
def unreadCount(f):
    def keep_m_4(m):
        return not m.read
    return inFolder(f).filter(keep_m_4).length
def myEmail():
    return state.account.email if state.account else ""
def dateStr(iso):
    d = Date(iso)
    now = Date()
    sameDay = d.toDateString() == now.toDateString()
    return d.toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"}) if sameDay else d.toLocaleDateString(undefined, {"month": "short", "day": "numeric"})
def nameOf(addr):
    return String(addr or "").replace(regex(r"\s*<[^>]*>\s*$", ""), "").replace(regex(r'^"|"$', "g"), "").trim() or addr
def initials(addr):
    n = nameOf(addr)
    parts = n.split(regex(r"\s+", "")).filter(Boolean)
    return (parts[0][0] if parts[0] else "?").toUpperCase() + (parts[1][0].toUpperCase() if parts[1] else "")
def plain(kd):
    d = document.createElement("div")
    d.innerHTML = kdHtml(kd)
    return (d.textContent or "").trim()
def kdHtml(kd):
    def fn_2():
        try:
            return kdDoc.textToHtml(kd, {"notes": {}})
        except Exception as e:
            return "<p>" + esc(kd).replace(regex(r"\n", "g"), "<br>") + "</p>"
    return fn_2() if window.kdDoc and kdDoc.textToHtml else (window.kdRender(kd) if typeof(window.kdRender) == "function" else "<p>" + esc(kd).replace(regex(r"\n", "g"), "<br>") + "</p>")
# mail from other people is shown as plain text (links clickable), never run through Keydown
def plainHtml(t):
    return esc(t).replace(regex(r"(https?:\/\/[^\s<]+[^\s<.,;:!?)&])", "g"), "<a href=\"$1\" target=\"_blank\" rel=\"noopener noreferrer\">$1</a>")
# the "> quoted" lines of a reply fold away (the earlier messages are right above it in the conversation)
def foldQuotes(text):
    lines = String(text or "").split("\n")
    out = []
    cfor let i = 0; i < lines.length; i += 1:
        if regex(r"^\s*>", "").test(lines[i]):
            block = []
            while i < lines.length and regex(r"^\s*>", "").test(lines[i]):
                block.push(lines[(i++)].replace(regex(r"^\s*>\s?", ""), ""))
            i -= 1
            if out.length and regex(r"wrote:\s*$", "").test(out[out.length - 1]):
                block.unshift(out.pop())
            out.push("\u0001" + block.join("\n") + "\u0002")
        else:
            out.push(lines[i])
    return plainHtml(out.join("\n").replace(regex(r"\n*(\u0001[\s\S]*?\u0002)\n*", "g"), "$1")).replace(regex(r"\u0001([\s\S]*?)\u0002", "g"), "<details class=\"yz-quote\"><summary>Show earlier messages</summary>$1</details>")
# Yuzu-to-Yuzu mail holds Keydown (and the Sent folder is always your own Keydown); mail from anywhere else is plain text
def isKd(m):
    return not m.remote or state.account and state.account.provider == "yuzu" and (m.folder == "sent" or regex(r"@radii-office\.com>?\s*$", "i").test(String(m.from or "")))
def bodyText(m):
    return plain(m.body) if isKd(m) else m.body
# ---------- the mail account ----------
def showError(e):
    msg = e.message if e and e.message else String(e)
    if e and YuzuMail and isinstance(e, YuzuMail.Expired):
        state.error = msg
        render()
    toast(msg)
async def connect(provider, creds):
    if not window.YuzuMail:
        return False
    if not YuzuMail.configured(provider):
        openSetup(provider)
        return False
    if provider == "yuzu" and not creds:
        openYuzu()
        return False
    try:
        acct = await YuzuMail.connect(provider, creds)
        state.account = acct
        state.error = ""
        def each_k(k):
            return js("delete remote[k]")
        Object.keys(remote).forEach(each_k)
        save()
        rebuild()
        closeModal()
        render()
        toast("Signed in as " + acct.email + "!")
        sync(True)
        return True
    except Exception as e:
        showError(e)
        return False
def disconnect():
    if window.YuzuMail:
        YuzuMail.disconnect()
    state.account = None
    state.error = ""
    state.activeId = None
    def each_k_2(k):
        return js("delete remote[k]")
    Object.keys(remote).forEach(each_k_2)
    save()
    rebuild()
    closeModal()
    render()
    toast("Signed out! Nothing from your mailbox is kept on this device!")
async def loadFolder(f):
    if not online() or f == "drafts":
        rebuild()
        render()
        return
    state.loading = True
    state.error = ""
    render()
    try:
        remote[f] = await YuzuMail.list(state.account.provider, f)
    except Exception as e:
        state.error = e.message or String(e)
    state.loading = False
    rebuild()
    render()
# load this folder (and, the first time, the Inbox too) from Gmail or Outlook
async def sync(first):
    if not state.account:
        toast("Sign in first!")
        return
    if not online():
        state.error = "Sign in again to load your mail!"
        render()
        return
    await loadFolder(state.folder)
    if first:
        ensureThread()
    if not first and not state.error:
        toast("Up to date!")
# ---------- conversations: a message and every reply to it, in order ----------
def normSubject(s):
    return String(s or "").replace(regex(r"^\s*((re|fwd?|aw|sv)\s*:\s*)+", "i"), "").replace(regex(r"\s+", "g"), " ").trim().toLowerCase()
def threadKey(m):
    if m.threadId:
        return m.provider + ":" + m.threadId
    n = normSubject(m.subject)
    return "id:" + m.id if not n or n == "(no subject)" else "s:" + n
# every message of the same conversation (drafts and Trash stay out, unless you opened a Trash message)
def threadOf(m):
    if not m or m.folder == "trash" or m.folder == "drafts":
        return [m] if m else []
    k = threadKey(m)
    def keep_x(x):
        return x.folder != "trash" and x.folder != "drafts" and threadKey(x) == k
    def compare_a(a, b):
        return Date(a.date) - Date(b.date)
    return state.emails.filter(keep_x).sort(compare_a)
# replies live in Sent as well as the Inbox, so load both quietly when a conversation opens
def ensureThread():
    if not online():
        return
    def keep_f(f):
        return not remote[f]
    def each_f_2(f):
        def then_l(l):
            remote[f] = l
            rebuild()
            render()
        def on_error():
            pass
        return YuzuMail.list(state.account.provider, f).then(then_l).catch(on_error)
    ["inbox", "sent"].filter(keep_f).forEach(each_f_2)
# ---------- reading and managing mail ----------
def setFolder(f):
    state.folder = f
    state.activeId = None
    state.query = ""
    render()
    if state.account and f != "drafts":
        loadFolder(f)
def setQuery(q):
    state.query = q
    render()
def visibleEmails():
    def keep_m_5(m):
        return m.starred and m.folder != "trash"
    list = state.emails.filter(keep_m_5) if state.folder == "starred" else inFolder(state.folder)
    q = state.query.trim().toLowerCase()
    if q:
        def keep_m_6(m):
            return m.folder != "trash"
        def keep_m_7(m):
            return (m.subject + " " + m.from + " " + m.to + " " + bodyText(m)).toLowerCase().includes(q)
        list = state.emails.filter(keep_m_6).filter(keep_m_7)
    def compare_a_2(a, b):
        return Date(b.date) - Date(a.date)
    return list.slice().sort(compare_a_2)
def remoteDo(m, fn):
    return fn() if online() else Promise.reject(new YuzuMail.Expired("Sign in again to do that!"))
def openEmail(id):
    state.activeId = id
    m = byId(id)
    ensureThread()
    if m and not m.read:
        m.read = True
        if m.remote:
            def remote_do_fn():
                return YuzuMail.setRead(state.account.provider, m, True)
            remoteDo(m, remote_do_fn).catch(showError)
        else:
            save()
    render()
def toggleStar(id):
    m = byId(id)
    if not m:
        return
    m.starred = not m.starred
    if m.remote:
        def remote_do_fn_2():
            return YuzuMail.setStar(state.account.provider, m, m.starred)
        def on_error_2(e):
            m.starred = not m.starred
            render()
            showError(e)
        remoteDo(m, remote_do_fn_2).catch(on_error_2)
    else:
        save()
    render()
def dropLocal(id):
    def keep_x_2(x):
        return x.id != id
    state.local = state.local.filter(keep_x_2)
    if not state.account:
        state.emails = state.local
    else:
        rebuild()
def deleteEmail(id):
    m = byId(id)
    if not m:
        return
    if state.activeId == id:
        state.activeId = None
    if m.remote:
        prov = state.account.provider
        wasTrash = m.folder == "trash"
        def remote_do_fn_3():
            return YuzuMail.remove(prov, m) if wasTrash else YuzuMail.trash(prov, m)
        def then_2():
            def each_k_3(k):
                def keep_x_3(x):
                    return x.id != m.id
                remote[k] = (remote[k] or []).filter(keep_x_3)
            Object.keys(remote).forEach(each_k_3)
            if not wasTrash:
                m.folder = "trash"
                (remote.trash := remote.trash or []).unshift(m)
            rebuild()
            render()
            toast("Deleted for good!" if wasTrash else "Moved to Trash!")
        remoteDo(m, remote_do_fn_3).then(then_2).catch(showError)
        return
    if m.folder == "trash" or m.folder == "drafts":
        dropLocal(id)
        toast("Deleted for good!")
    else:
        m.folder = "trash"
        toast("Moved to Trash!")
    save()
    render()
def restoreEmail(id):
    m = byId(id)
    if not m:
        return
    if m.remote:
        def remote_do_fn_4():
            return YuzuMail.untrash(state.account.provider, m)
        def then_3():
            m.folder = "inbox"
            state.activeId = None
            loadFolder("trash")
            toast("Restored to your Inbox!")
        remoteDo(m, remote_do_fn_4).then(then_3).catch(showError)
        return
    m.folder = "inbox"
    save()
    render()
    toast("Restored!")
def emptyTrash():
    if state.account:
        list = (remote.trash or []).slice()
        if not list.length:
            toast("Trash is already empty!")
            return
        def map_m(m):
            def remote_do_fn_5():
                return YuzuMail.remove(state.account.provider, m)
            def on_error_3():
                return None
            return remoteDo(m, remote_do_fn_5).catch(on_error_3)
        def then_4():
            remote.trash = []
            rebuild()
            render()
            toast("Trash emptied!")
        Promise.all(list.map(map_m)).then(then_4)
        return
    def keep_m_8(m):
        return m.folder != "trash"
    state.local = state.local.filter(keep_m_8)
    state.emails = state.local
    state.activeId = None
    save()
    render()
    toast("Trash emptied!")
# ---------- compose ----------
def openCompose(opts):
    opts = opts or {}
    state.compose = {"id": opts.draftId or None, "to": opts.to or "", "subject": opts.subject or "", "body": opts.body or "", "reply": opts.reply or None}
    state.view = "compose"
    render()
    def later_3():
        el = $("yz-compose-to")
        if el:
            el.focus()
    setTimeout(later_3, 30)
def closeCompose():
    state.compose = None
    state.view = "list"
    render()
def readComposeForm():
    c = state.compose
    if not c:
        return
    c.to = $("yz-compose-to").value if $("yz-compose-to") else c.to
    c.subject = $("yz-compose-subject").value if $("yz-compose-subject") else c.subject
    c.body = $("yz-compose-body").value if $("yz-compose-body") else c.body
def saveDraft(silent):
    readComposeForm()
    c = state.compose
    if not c:
        return
    def find_x(x):
        return x.id == c.id
    m = state.local.find(find_x) if c.id else None
    if not m:
        m = {"id": uid("m"), "folder": "drafts", "read": True, "starred": False}
        state.local.unshift(m)
        c.id = m.id
    m.from = myEmail()
    m.to = c.to
    m.subject = c.subject
    m.body = c.body
    m.date = Date().toISOString()
    m.folder = "drafts"
    if state.account:
        rebuild()
    else:
        state.emails = state.local
    save()
    if not silent:
        toast("Draft saved on this device!")
        render()
async def send():
    readComposeForm()
    c = state.compose
    if not c or state.sending:
        return
    if not state.account:
        saveDraft(True)
        toast("Sign in with Google or Microsoft to send real email!")
        openAccounts()
        return
    if not online():
        toast("Your sign-in ran out, so please sign in again to send!")
        openAccounts()
        return
    to = YuzuMail.addrList(c.to)
    if not to.length:
        toast("Add someone to send it to first!")
        return
    def find_a(a):
        return not regex(r"^[^\s@<>]+@[^\s@<>]+\.[^\s@<>]+$", "").test(a.email)
    bad = to.find(find_a)
    if bad:
        toast("\"" + bad.email + "\" does not look like an email address!")
        return
    parts = YuzuMail.fromKeydown(c.body)
    # between name@radii-office.com addresses the message travels as Keydown itself (Yuzu draws it when it arrives); other mail apps get the plain and simple HTML versions
    def all_a(a):
        return regex(r"@radii-office\.com$", "i").test(a.email)
    if state.account.provider == "yuzu" and to.every(all_a):
        parts.text = String(c.body or "")
    state.sending = True
    btn = $("yz-compose-send")
    if btn:
        btn.disabled = True
        btn.textContent = "Sending…"
    try:
        await YuzuMail.send(state.account.provider, {"from": {"name": "" if state.account.name == state.account.email else state.account.name, "email": state.account.email}, "to": to, "subject": c.subject.trim() or "(No subject)", "text": parts.text, "html": parts.html, "threadId": c.reply and c.reply.threadId, "inReplyTo": c.reply and c.reply.msgId})
        if c.id:
            dropLocal(c.id)
        state.sending = False
        closeCompose()
        def map_a(a):
            return a.email
        toast("Sent to " + to.map(map_a).join(", ") + "!")
        if state.folder == "sent":
            loadFolder("sent")
        else:
            del remote.sent
        save()
    except Exception as e:
        state.sending = False
        b2 = $("yz-compose-send")
        if b2:
            b2.disabled = False
            b2.textContent = "Send"
        showError(Error("That could not be sent: " + (e.message or e)))
def reply(id):
    m = byId(id)
    if not m:
        return
    who = m.to if m.folder == "sent" else m.from
    def map_l(l):
        return "> " + l
    quoted = bodyText(m).split("\n").map(map_l).join("\n")
    openCompose({"to": who, "subject": m.subject if regex(r"^Re:", "i").test(m.subject) else "Re: " + m.subject, "body": "\n\n" + nameOf(who) + " wrote:\n" + quoted, "reply": {"threadId": m.threadId, "msgId": m.msgId} if m.remote else None})
def forward(id):
    m = byId(id)
    if not m:
        return
    def map_l_2(l):
        return "> " + l
    quoted = bodyText(m).split("\n").map(map_l_2).join("\n")
    openCompose({"to": "", "subject": m.subject if regex(r"^Fwd:", "i").test(m.subject) else "Fwd: " + m.subject, "body": "\n\n---- Forwarded message ----\nFrom: " + m.from + "\nSubject: " + m.subject + "\n\n" + quoted})
def editDraft(id):
    m = byId(id)
    if m:
        openCompose({"draftId": m.id, "to": m.to, "subject": m.subject, "body": m.body})
# ---------- export / import (messages kept on this device) ----------
def download(name, text, type):
    a = document.createElement("a")
    a.href = URL.createObjectURL(Blob([text], {"type": (type or "text/plain") + ";charset=utf-8"}))
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    def later_4():
        return URL.revokeObjectURL(a.href)
    setTimeout(later_4, 4000)
def exportYZ():
    download("yuzu-drafts.yz", JSON.stringify({"format": "yuzu", "version": 1, "emails": state.local}, None, 2), "application/json")
    toast("Saved yuzu-drafts.yz (the messages kept on this device)!")
def importYZ(ev):
    f = ev.target.files and ev.target.files[0]
    ev.target.value = ""
    if not f:
        return
    def then_t(t):
        let data
        try:
            data = JSON.parse(t)
        except Exception as e:
            toast("That .yz file could not be read!")
            return
        if not data or not Array.isArray(data.emails):
            toast("That does not look like a Yuzu file!")
            return
        def map_m_2(m):
            return Object.assign({}, m, {"id": uid("m"), "remote": False})
        state.local = state.local.concat(data.emails.map(map_m_2))
        rebuild()
        save()
        render()
        toast("Imported " + data.emails.length + " message" + ("" if data.emails.length == 1 else "s") + "!")
    f.text().then(then_t)
def exportEML(id):
    m = byId(id)
    if not m:
        return
    eml = ["From: " + m.from, "To: " + m.to, "Subject: " + m.subject, "Date: " + Date(m.date).toUTCString(), "Content-Type: text/plain; charset=utf-8", "", bodyText(m)].join("\r\n")
    download((m.subject or "message").replace(regex(r"[^\w -]+", "g"), "").slice(0, 60).trim() + ".eml", eml, "message/rfc822")
    toast("Saved as .eml!")
# ---------- pop-up windows (accounts and sign-in setup) ----------
def closeModal():
    m = $("yz-modal")
    if m:
        m.remove()
def modal(title, html, wide):
    closeModal()
    back = document.createElement("div")
    back.id = "yz-modal"
    back.className = "yz-modal-back"
    back.setAttribute("role", "dialog")
    back.setAttribute("aria-modal", "true")
    back.setAttribute("aria-label", title)
    back.innerHTML = "<div class=\"yz-modal-card" + (" wide" if wide else "") + "\"><div class=\"yz-modal-head\"><h2>" + esc(title) + "</h2><button type=\"button\" class=\"yz-btn\" data-x aria-label=\"Close\">" + ico("close") + "</button></div><div class=\"yz-modal-body\">" + html + "</div></div>"
    def on_click(e):
        if e.target == back or e.target.closest("[data-x]"):
            closeModal()
    back.addEventListener("click", on_click)
    document.body.appendChild(back)
    first = back.querySelector("input, button:not([data-x])")
    if first:
        first.focus()
    return back
def on_keydown(e):
    if e.key == "Escape":
        closeModal()
document.addEventListener("keydown", on_keydown)
def yuzuButtons():
    return "<button type=\"button\" class=\"yz-signin yz-signin-yuzu\" data-yuzu=\"create\">" + LOGO.yuzu + "<span>Get your @" + esc(DOMAIN) + " address</span></button>" + "<button type=\"button\" class=\"yz-signin\" data-yuzu=\"login\">" + LOGO.yuzu + "<span>Sign in with a Yuzu address</span></button>"
def signInButtons():
    def map_p(p):
        return "<button type=\"button\" class=\"yz-signin\" data-signin=\"" + p + "\">" + LOGO[p] + "<span>Sign in with " + PROVIDERS[p] + "</span></button>"
    return yuzuButtons() + ["google", "microsoft"].map(map_p).join("")
def openAccounts():
    a = state.account
    m = modal("Your mail account", ("<div class=\"yz-acct-card\"><span class=\"yz-avatar\" style=\"background:#0065ff\">" + esc(initials(a.name or a.email)) + "</span><div><b>" + esc(a.name or a.email) + "</b><span class=\"yz-read-addr\">" + esc(a.email) + " · " + PROVIDERS[a.provider] + "</span></div></div>" + "<p class=\"yz-note\">" + ("Connected! Your mail is loaded straight from " + PROVIDERS[a.provider] + " and is not kept on this device." if online() else "Your connection ran out (it only lasts while this tab is open), so sign in again to load your mail!") + "</p>" + "<div class=\"yz-modal-actions\">" + ("" if online() else "<button type=\"button\" class=\"yz-signin\" data-signin=\"" + a.provider + "\">" + LOGO[a.provider] + "<span>Sign in again</span></button>") + "<button type=\"button\" class=\"yz-btn\" data-out>Sign out</button></div>" if a else "<p class=\"yz-note\">Sign in with your own account to read and send real email! Yuzu never sees your password: Google or Microsoft asks you in their own window.</p><div class=\"yz-modal-actions col\">" + signInButtons() + "</div>") + "<p class=\"yz-note small\"><button type=\"button\" class=\"yz-link\" data-setup>Set up sign-in</button> (the one-time settings that let this copy of Yuzu talk to Google and Microsoft)</p>")
    def on_click_2(e):
        s = e.target.closest("[data-signin]")
        if s:
            connect(s.dataset.signin)
        y = e.target.closest("[data-yuzu]")
        if y:
            if YuzuMail.configured("yuzu"):
                openYuzu("login" if y.dataset.yuzu == "login" else "create")
            else:
                openSetup("yuzu")
        if e.target.closest("[data-out]"):
            disconnect()
        if e.target.closest("[data-setup]"):
            openSetup()
    m.addEventListener("click", on_click_2)
def openYuzu(mode):
    mode = "login" if mode == "login" else "create"
    create = mode == "create"
    m = modal("Get your Yuzu address" if create else "Sign in with your Yuzu address", "<p class=\"yz-note\">" + ("Pick a name and a password and you get your own <b>name@" + esc(DOMAIN) + "</b> address, free, to send and receive real email!" if create else "Use the name and password you made for your Yuzu address.") + "</p>" + "<form id=\"yz-yuzu-form\" autocomplete=\"on\">" + ("<label class=\"yz-field\"><span>Your name <small>(shown to the people you write to)</small></span><input id=\"yz-yz-name\" type=\"text\" autocomplete=\"name\" maxlength=\"60\"></label>" if create else "") + "<label class=\"yz-field\"><span>Address</span><span class=\"yz-addr\"><input id=\"yz-yz-user\" type=\"text\" autocomplete=\"username\" spellcheck=\"false\" autocapitalize=\"none\" maxlength=\"60\" placeholder=\"example\"><b>@" + esc(DOMAIN) + "</b></span></label>" + ("<p class=\"yz-note small\" id=\"yz-yz-avail\" aria-live=\"polite\">&nbsp;</p>" if create else "") + "<label class=\"yz-field\"><span>Password" + (" <small>(at least 8 characters)</small>" if create else "") + "</span><input id=\"yz-yz-pass\" type=\"password\" autocomplete=\"" + ("new-password" if create else "current-password") + "\" maxlength=\"200\"></label>" + "<p class=\"yz-note yz-error\" id=\"yz-yz-err\" role=\"alert\" hidden></p>" + "<div class=\"yz-modal-actions\"><button type=\"submit\" class=\"yz-btn yz-primary\" id=\"yz-yz-go\">" + ("Create my address" if create else "Sign in") + "</button><button type=\"button\" class=\"yz-btn\" data-switch>" + ("I already have one" if create else "Make a new address") + "</button></div></form>")
    err = m.querySelector("#yz-yz-err")
    go = m.querySelector("#yz-yz-go")
    user = m.querySelector("#yz-yz-user")
    def userName():
        return user.value.trim().toLowerCase().replace(RegExp("@" + DOMAIN.replace(regex(r"\.", "g"), "\\.") + "$"), "")
    t = 0
    if create:
        def on_input():
            clearTimeout(t)
            av = m.querySelector("#yz-yz-avail")
            u = userName()
            if u.length < 3:
                av.className = "yz-note small"
                av.textContent = " "
                return
            av.className = "yz-note small"
            av.textContent = "Checking…"
            def later_5():
                def then_r(r):
                    if userName() != u:
                        return
                    av.className = "yz-note small " + ("yz-ok" if r.available else "yz-error")
                    av.innerHTML = ico("check") + " " + esc(r.email) + " is free!" if r.available else esc(r.reason)
                def on_error_4():
                    av.textContent = " "
                return YuzuMail.yuzuAvailable(u).then(then_r).catch(on_error_4)
            t = setTimeout(later_5, 350)
        user.addEventListener("input", on_input)
    def on_click_3(e):
        if e.target.closest("[data-switch]"):
            openYuzu("login" if create else "create")
    m.addEventListener("click", on_click_3)
    async def on_submit(e):
        e.preventDefault()
        err.hidden = True
        go.disabled = True
        label = go.textContent
        go.textContent = "One moment…"
        try:
            acct = await YuzuMail.connect("yuzu", {"create": create, "username": userName(), "password": m.querySelector("#yz-yz-pass").value, "name": m.querySelector("#yz-yz-name").value if create else ""})
            state.account = acct
            state.error = ""
            def each_k_4(k):
                return js("delete remote[k]")
            Object.keys(remote).forEach(each_k_4)
            save()
            rebuild()
            closeModal()
            render()
            toast(("Welcome! Your address is " if create else "Signed in as ") + acct.email + "!")
            sync(True)
        except Exception as ex:
            err.textContent = ex.message or String(ex)
            err.hidden = False
            go.disabled = False
            go.textContent = label
    m.querySelector("#yz-yuzu-form").addEventListener("submit", on_submit)
def openSetup(want):
    ids = YuzuMail.ids()
    origin = YuzuMail.origin()
    redirect = YuzuMail.redirectUri()
    m = modal("Set up sign-in", "<p class=\"yz-note\">" + ("<b>" + ("The Yuzu mail server is" if want == "yuzu" else PROVIDERS[want] + " sign-in is") + " not set up yet.</b> " if want else "") + "Yuzu addresses need the Yuzu mail server (below), and Google and Microsoft each need a free \"app\" registration for Yuzu, done once by whoever hosts it. You get a <b>client ID</b> (it is public, not a secret): paste it below. It is kept only in this browser. (The site owner can also put it in <code>yuzu/config.js</code> so everyone gets it.)</p>" + "<details" + (" open" if want == "yuzu" else "") + "><summary>Yuzu addresses (name@" + esc(DOMAIN) + ")</summary><ol class=\"yz-steps\"><li>In <code>yuzu/worker/</code> (included with Yuzu) follow <b>README.md</b>: make the database, turn on Email Routing and Email Sending for <b>" + esc(DOMAIN) + "</b>, set the <b>SECRET</b> and deploy the Worker.</li><li>Copy the address the deploy prints (like <code>https://yuzu-mail.you.workers.dev</code>) here:</li></ol><input id=\"yz-id-api\" type=\"text\" spellcheck=\"false\" placeholder=\"https://yuzu-mail.example.workers.dev\" value=\"" + esc(ids.api) + "\"></details>" + "<details" + (" open" if want == "google" else "") + "><summary>Google (Gmail)</summary><ol class=\"yz-steps\"><li>Open <b>console.cloud.google.com</b>, make a project, and turn on the <b>Gmail API</b>.</li><li>In <b>OAuth consent screen</b>, choose External and add your own address as a <b>test user</b> (needed until Google verifies the app).</li><li>In <b>Credentials</b>, create an <b>OAuth client ID</b> of type <b>Web application</b>.</li><li>Under <b>Authorized JavaScript origins</b> add <code>" + esc(origin) + "</code>.</li><li>Copy the <b>Client ID</b> here:</li></ol><input id=\"yz-id-google\" type=\"text\" spellcheck=\"false\" placeholder=\"1234567890-abc.apps.googleusercontent.com\" value=\"" + esc(ids.google) + "\"></details>" + "<details" + (" open" if want == "microsoft" else "") + "><summary>Microsoft (Outlook, Hotmail, Microsoft 365)</summary><ol class=\"yz-steps\"><li>Open <b>portal.azure.com</b> → <b>App registrations</b> → <b>New registration</b>.</li><li>Pick <b>Accounts in any organizational directory and personal Microsoft accounts</b>.</li><li>Set the redirect: platform <b>Single-page application</b>, address <code>" + esc(redirect) + "</code>.</li><li>In <b>API permissions</b> add <b>Microsoft Graph</b> → <b>Delegated</b>: <code>Mail.ReadWrite</code>, <code>Mail.Send</code>, <code>User.Read</code>.</li><li>Copy the <b>Application (client) ID</b> here:</li></ol><input id=\"yz-id-microsoft\" type=\"text\" spellcheck=\"false\" placeholder=\"00000000-0000-0000-0000-000000000000\" value=\"" + esc(ids.microsoft) + "\"></details>" + "<div class=\"yz-modal-actions\"><button type=\"button\" class=\"yz-btn yz-primary\" data-save>Save</button><button type=\"button\" class=\"yz-btn\" data-x>Cancel</button></div>", True)
    def on_click_4(e):
        if not e.target.closest("[data-save]"):
            return
        YuzuMail.setClientIds($("yz-id-google").value, $("yz-id-microsoft").value, $("yz-id-api").value)
        closeModal()
        render()
        toast("Saved! Now press Sign in!")
        if want and YuzuMail.configured(want):
            openAccounts()
    m.addEventListener("click", on_click_4)
# ---------- drawing the sidebar, list and reading pane (shared by both looks: the ribbon layout just re-skins it with CSS) ----------
def folderIcon(f):
    return ico(f)
def renderAccount():
    el = $("yz-account")
    if not el:
        return
    a = state.account
    el.innerHTML = "<button type=\"button\" class=\"yz-acct\" data-open-accounts><span class=\"yz-avatar\" style=\"background:#0065ff\">" + esc(initials(a.name or a.email)) + "</span><span class=\"yz-acct-text\"><b>" + esc(a.name or a.email) + "</b><small>" + esc(a.email) + ("" if online() else " · signed out") + "</small></span></button>" if a else "<button type=\"button\" class=\"yz-acct\" data-open-accounts><span class=\"yz-acct-text\"><b>Not signed in</b><small>Sign in to send and read real mail</small></span></button>"
def renderSidebar():
    renderAccount()
    el = $("yz-folders")
    if not el:
        return
    def map_f(f):
        def keep_m_9(m):
            return m.starred and m.folder != "trash"
        n = state.emails.filter(keep_m_9).length if f == "starred" else (unreadCount(f) if f == "inbox" or f == "drafts" else 0)
        return "<button type=\"button\" class=\"yz-folder" + (" on" if state.folder == f and not state.query else "") + "\" data-folder=\"" + f + "\">" + "<span class=\"yz-folder-icon\" aria-hidden=\"true\">" + folderIcon(f) + "</span><span class=\"yz-folder-name\">" + FOLDERS[f] + "</span>" + ("<span class=\"yz-folder-count\">" + n + "</span>" if n else "") + "</button>"
    el.innerHTML = Object.keys(FOLDERS).map(map_f).join("")
def avatarColor(addr):
    h = 0
    s = String(addr or "")
    for i in range(s.length):
        h = h * 31 + s.charCodeAt(i) >>> 0
    return ["#0065ff", "#0ea5e9", "#f97316", "#22c55e", "#a855f7", "#ec4899", "#14b8a6", "#eab308"][h % 8]
def renderList():
    el = $("yz-list")
    if not el:
        return
    list = visibleEmails()
    $("yz-list-title").textContent = "Search results" if state.query else FOLDERS[state.folder]
    $("yz-list-count").textContent = "Loading…" if state.loading else list.length + (" message" if list.length == 1 else " messages")
    if state.error and not list.length:
        el.innerHTML = "<div class=\"yz-empty yz-error\">" + esc(state.error) + (" <button type=\"button\" class=\"yz-link\" data-open-accounts>Sign in</button>" if state.account and not online() else "") + "</div>"
        return
    if not list.length:
        el.innerHTML = "<div class=\"yz-empty\">" + ("Loading your mail…" if state.loading else "Nothing here!" + ("" if state.folder == "trash" else " <button type=\"button\" class=\"yz-link\" id=\"yz-empty-compose\">Write something?</button>")) + "</div>"
        b = $("yz-empty-compose")
        if b:
            def onclick_2():
                return openCompose()
            b.onclick = onclick_2
        return
    def map_m_3(m):
        who = m.to if m.folder == "sent" else m.from
        return "<button type=\"button\" class=\"yz-row" + (" unread" if not m.read else "") + (" on" if m.id == state.activeId else "") + "\" data-id=\"" + esc(m.id) + "\">" + "<span class=\"yz-avatar\" style=\"background:" + avatarColor(who) + "\">" + esc(initials(who)) + "</span>" + "<span class=\"yz-row-mid\"><span class=\"yz-row-top\"><span class=\"yz-row-from\">" + esc(nameOf(who) or "(no recipient)") + "</span><span class=\"yz-row-date\">" + dateStr(m.date) + "</span></span>" + "<span class=\"yz-row-subject\">" + esc(m.subject or "(No subject)") + (" <span class=\"yz-thread-count\" title=\"Messages in this conversation\">" + threadOf(m).length + "</span>" if threadOf(m).length > 1 else "") + "</span><span class=\"yz-row-snip\">" + esc(bodyText(m).replace(regex(r"\s+", "g"), " ").slice(0, 90)) + "</span></span>" + "<span role=\"button\" tabindex=\"0\" class=\"yz-star" + (" on" if m.starred else "") + "\" data-star=\"" + esc(m.id) + "\" aria-label=\"" + ("Remove star" if m.starred else "Star this message") + "\" aria-pressed=\"" + m.starred + "\">" + ico("star", m.starred) + "</span>" + "</button>"
    el.innerHTML = list.map(map_m_3).join("")
# ---------- real email content: a message that came with a formatted (HTML) version is shown as it was sent ----------
# (inside a sandboxed frame that cannot run anything, with its own rules for what it may load: pictures from the internet stay blocked until you press Load images)
htmlPrefs = {}
# message id -> { plain, images }
def hasFormatted(x):
    return not not (x.remote and (x.html or x.hasHtml))
def showsHtml(x):
    return hasFormatted(x) and not (htmlPrefs[x.id] and htmlPrefs[x.id].plain)
def htmlCard(x):
    pref = htmlPrefs[x.id] or {}
    return "<div class=\"yz-html-wrap\" data-hid=\"" + esc(x.id) + "\"><div class=\"yz-html-bar\"><span>" + ("Showing the email as it was sent" if pref.images else "Pictures from the internet are blocked, so nobody can see that you opened this") + "</span>" + ("" if pref.images else "<button type=\"button\" class=\"yz-link\" data-images=\"" + esc(x.id) + "\">Load pictures</button>") + "<button type=\"button\" class=\"yz-link\" data-plain=\"" + esc(x.id) + "\">Plain text</button></div>" + ("<iframe class=\"yz-html\" title=\"Email content\" sandbox=\"allow-same-origin allow-popups allow-popups-to-escape-sandbox\" referrerpolicy=\"no-referrer\"></iframe>" if x.html else "<div class=\"yz-empty\">Loading the message…</div>") + "</div>"
# the email's own HTML, cleaned once more here (the frame and its rules already stop anything from running)
def emailDoc(html, images):
    doc = DOMParser().parseFromString(String(html), "text/html")
    def each_n(n):
        return n.remove()
    doc.querySelectorAll("script,iframe,frame,frameset,object,embed,applet,form,link,base,meta,noscript").forEach(each_n)
    def each_n_2(n):
        def each_a(a):
            nm = a.name.toLowerCase()
            if nm.indexOf("on") == 0:
                n.removeAttribute(a.name)
            elif regex(r"^(href|src|action|background|xlink:href|formaction)$", "").test(nm) and regex(r"^\s*(javascript|vbscript|data:text\/html)", "i").test(a.value):
                n.removeAttribute(a.name)
        Array.from(n.attributes).forEach(each_a)
        if n.tagName == "A":
            n.setAttribute("target", "_blank")
            n.setAttribute("rel", "noopener noreferrer nofollow")
    doc.querySelectorAll("*").forEach(each_n_2)
    csp = "default-src 'none'; img-src data:" + (" https: http:" if images else "") + "; style-src 'unsafe-inline'; font-src data:; base-uri 'none'; form-action 'none'"
    def map_n(n):
        return n.outerHTML
    styles = Array.from(doc.head.querySelectorAll("style")).map(map_n).join("")
    bs = doc.body.getAttribute("style")
    bg = doc.body.getAttribute("bgcolor")
    return "<!doctype html><html><head><meta charset=\"utf-8\"><meta http-equiv=\"Content-Security-Policy\" content=\"" + csp + "\"><base target=\"_blank\">" + "<style>html{color-scheme:light}body{margin:0;padding:14px;background:#fff;color:#1f2937;font:14px/1.5 -apple-system,\"Segoe UI\",Roboto,sans-serif;overflow-wrap:anywhere}img{max-width:100%;height:auto}table{max-width:100%}</style>" + styles + "</head><body><div" + (" style=\"" + esc(bs) + "\"" if bs else "") + (" bgcolor=\"" + esc(bg) + "\"" if bg else "") + ">" + doc.body.innerHTML + "</div></body></html>"
def fitFrame(fr):
    try:
        d = fr.contentDocument
        if not d or not d.documentElement:
            return
        fr.style.height = Math.min(Math.max(d.documentElement.scrollHeight, d.body.scrollHeight if d.body else 0, 80), 30000) + "px"
    except Exception as e:
        # the frame is gone
        pass
def mountHtml(el, x):
    def find_w(w):
        return w.dataset.hid == x.id
    wrap = Array.from(el.querySelectorAll(".yz-html-wrap")).find(find_w)
    if not wrap:
        return
    if not x.html:
        if state.account and x.hasHtml:
            def then_5():
                if byId(state.activeId):
                    renderReading()
            def on_error_5():
                (htmlPrefs[x.id] := htmlPrefs[x.id] or {}).plain = True
                renderReading()
            YuzuMail.loadHtml(state.account.provider, x).then(then_5).catch(on_error_5)
        return
    fr = wrap.querySelector("iframe")
    if not fr:
        return
    def on_load():
        fitFrame(fr)
        try:
            d = fr.contentDocument
            def each_im(im):
                if not im.complete:
                    def on_load_2():
                        return fitFrame(fr)
                    im.addEventListener("load", on_load_2, {"once": True})
            Array.from(d.images).forEach(each_im)
            if window.ResizeObserver:
                def fn_3():
                    return fitFrame(fr)
                ResizeObserver(fn_3).observe(d.documentElement)
        except Exception as e:
            # fine
            pass
    fr.addEventListener("load", on_load)
    fr.srcdoc = emailDoc(x.html, not not (htmlPrefs[x.id] and htmlPrefs[x.id].images))
def renderReading():
    el = $("yz-reading")
    if not el:
        return
    if state.view == "compose":
        renderComposeInto(el)
        return
    m = byId(state.activeId)
    if not m:
        el.innerHTML = "<div class=\"yz-placeholder\"><span class=\"yz-placeholder-icon\" aria-hidden=\"true\">" + ico("mail") + "</span><p>Pick a message to read it, or write a new one!</p>" + ("<button type=\"button\" class=\"yz-signin\" data-open-accounts>Sign in again</button>" if not online() else "") + "</div>" if state.account else "<div class=\"yz-welcome\"><img src=\"favicon.svg\" alt=\"\" width=\"72\" height=\"72\"><h2>Welcome to Yuzu!</h2><p>Get your own free @" + esc(DOMAIN) + " address, or sign in with Google or Microsoft, to read your inbox and send real email, with Keydown in every message you write!</p><div class=\"yz-modal-actions col\">" + signInButtons() + "</div><p class=\"yz-note small\">Mail is loaded into this page and is not kept on this device, and Google and Microsoft sign-ins never show Yuzu your password. <button type=\"button\" class=\"yz-link\" data-setup>Set up sign-in</button></p></div>"
        return
    isDraft = m.folder == "drafts"
    thread = threadOf(m)
    def btn(act, icon, label, cls):
        return "<button type=\"button\" class=\"yz-btn" + (" " + cls if cls else "") + "\" data-act=\"" + act + "\">" + ico(icon) + "<span>" + label + "</span></button>"
    def card(x):
        who = x.to if x.folder == "sent" else x.from
        open = x.id == m.id
        return "<article class=\"yz-msg" + (" on" if open else "") + "\" data-msg=\"" + esc(x.id) + "\">" + "<div class=\"yz-read-meta\"><span class=\"yz-avatar\" style=\"background:" + avatarColor(who) + "\">" + esc(initials(who)) + "</span>" + "<div><b>" + esc("You" if x.folder == "sent" else nameOf(who) or "(no recipient)") + "</b><span class=\"yz-read-addr\">" + ("to " + esc(x.to) if x.folder == "sent" else esc(who)) + "</span></div>" + "<span class=\"yz-read-date\">" + Date(x.date).toLocaleString() + "</span></div>" + ((htmlCard(x) if showsHtml(x) else ("<div class=\"yz-html-bar\"><span>Showing the plain text</span><button type=\"button\" class=\"yz-link\" data-formatted=\"" + esc(x.id) + "\">Show formatted</button></div>" if hasFormatted(x) else "") + "<div class=\"yz-read-body yz-plain\">" + foldQuotes(x.body) + "</div>") if not isKd(x) else "<div class=\"yz-read-body keydown-doc\">" + kdHtml(x.body) + "</div>") + "</article>"
    el.innerHTML = "<div class=\"yz-read-top\">" + "<h2 class=\"yz-read-subject\">" + esc(m.subject or "(No subject)") + (" <span class=\"yz-thread-count\" title=\"Messages in this conversation\">" + thread.length + "</span>" if thread.length > 1 else "") + "</h2>" + "<div class=\"yz-read-actions\">" + (btn("edit", "edit", "Edit draft") if isDraft else (btn("restore", "restore", "Restore") if m.folder == "trash" else btn("reply", "reply", "Reply") + btn("forward", "forward", "Forward"))) + ("" if isDraft else btn("star", "star", "Starred" if m.starred else "Star", "yz-on" if m.starred else "").replace("<svg class=\"yz-ico\"", "<svg class=\"yz-ico yz-fill\"" if m.starred else "<svg class=\"yz-ico\"")) + btn("eml", "download", ".eml") + btn("delete", "trash", "Delete forever" if m.folder == "trash" else "Delete", "yz-danger") + "</div></div>" + "<div class=\"yz-thread\">" + thread.map(card).join("") + "</div>"
    def on(a, fn):
        b = el.querySelector("[data-act=\"" + a + "\"]")
        if b:
            b.addEventListener("click", fn)
    def on_fn():
        return reply(m.id)
    on("reply", on_fn)
    def on_fn_2():
        return forward(m.id)
    on("forward", on_fn_2)
    def on_fn_3():
        return toggleStar(m.id)
    on("star", on_fn_3)
    def on_fn_4():
        return exportEML(m.id)
    on("eml", on_fn_4)
    def on_fn_5():
        return deleteEmail(m.id)
    on("delete", on_fn_5)
    def on_fn_6():
        return restoreEmail(m.id)
    on("restore", on_fn_6)
    def on_fn_7():
        return editDraft(m.id)
    on("edit", on_fn_7)
    # clicking another message of the conversation makes it the one Reply, Star and Delete work on
    def each_c(c):
        def on_click_5():
            return openEmail(c.dataset.msg)
        return c.addEventListener("click", on_click_5)
    el.querySelectorAll(".yz-msg:not(.on)").forEach(each_c)
    def each_x(x):
        return mountHtml(el, x)
    thread.forEach(each_x)
    def each_b(b):
        def on_click_6(e):
            e.stopPropagation()
            (htmlPrefs[b.dataset.plain] := htmlPrefs[b.dataset.plain] or {}).plain = True
            renderReading()
        return b.addEventListener("click", on_click_6)
    el.querySelectorAll("[data-plain]").forEach(each_b)
    def each_b_2(b):
        def on_click_7(e):
            e.stopPropagation()
            (htmlPrefs[b.dataset.formatted] := htmlPrefs[b.dataset.formatted] or {}).plain = False
            renderReading()
        return b.addEventListener("click", on_click_7)
    el.querySelectorAll("[data-formatted]").forEach(each_b_2)
    def each_b_3(b):
        def on_click_8(e):
            e.stopPropagation()
            (htmlPrefs[b.dataset.images] := htmlPrefs[b.dataset.images] or {}).images = True
            renderReading()
        return b.addEventListener("click", on_click_8)
    el.querySelectorAll("[data-images]").forEach(each_b_3)
    here = el.querySelector(".yz-msg.on")
    if here and thread.length > 1 and here != el.querySelector(".yz-msg"):
        try:
            here.scrollIntoView({"block": "nearest"})
        except Exception as e:
            pass
def renderComposeInto(el):
    c = state.compose or {"to": "", "subject": "", "body": ""}
    a = state.account
    el.innerHTML = "<div class=\"yz-compose\">" + "<div class=\"yz-compose-top\"><h2>New message</h2><button type=\"button\" class=\"yz-btn\" id=\"yz-compose-close\" aria-label=\"Close\">" + ico("close") + "</button></div>" + "<div class=\"yz-from\">From <b>" + (esc(a.email) if a else "not signed in") + "</b>" + ("" if a else " <button type=\"button\" class=\"yz-link\" data-open-accounts>Sign in to send</button>") + "</div>" + "<label class=\"yz-field\"><span>To <small>(separate several addresses with commas)</small></span><input id=\"yz-compose-to\" type=\"text\" placeholder=\"name@example.com\" value=\"" + esc(c.to) + "\"></label>" + "<label class=\"yz-field\"><span>Subject</span><input id=\"yz-compose-subject\" type=\"text\" placeholder=\"Subject\" value=\"" + esc(c.subject) + "\"></label>" + "<label class=\"yz-field yz-field-body\"><span>Message <small>(Keydown works here: **bold**, =B=gel orbs=B=, #R(color ink)... it is sent as formatted text)</small></span><textarea id=\"yz-compose-body\" spellcheck=\"true\" placeholder=\"Write your message!\">" + esc(c.body) + "</textarea></label>" + "<div class=\"yz-compose-preview keydown-doc\" id=\"yz-compose-preview\">" + kdHtml(c.body) + "</div>" + "<div class=\"yz-compose-actions\"><button type=\"button\" class=\"yz-btn yz-primary\" id=\"yz-compose-send\">Send</button><button type=\"button\" class=\"yz-btn\" id=\"yz-compose-save\">Save draft</button><button type=\"button\" class=\"yz-btn\" id=\"yz-compose-cancel\">Cancel</button></div>" + "</div>"
    $("yz-compose-close").addEventListener("click", closeCompose)
    $("yz-compose-cancel").addEventListener("click", closeCompose)
    $("yz-compose-send").addEventListener("click", send)
    def on_click_9():
        return saveDraft(False)
    $("yz-compose-save").addEventListener("click", on_click_9)
    def on_input_2():
        $("yz-compose-preview").innerHTML = kdHtml($("yz-compose-body").value)
    $("yz-compose-body").addEventListener("input", on_input_2)
# the buttons written in index.html get their SVG icons here
def fixStatic():
    def set(id, icon, label):
        b = $(id)
        if b:
            b.innerHTML = ico(icon) + "<span>" + label + "</span>"
    set("yz-compose-btn", "compose", "Compose")
    set("yz-sync-btn", "sync", "Sync mail")
    set("yz-export-btn", "download", "Export .YZ")
    set("yz-import-btn", "upload", "Import .YZ")
def wire():
    fixStatic()
    def on_click_10(e):
        if e.target.closest("#yz-modal"):
            return
        so = e.target.closest("[data-signin]")
        if so:
            connect(so.dataset.signin)
            return
        yz = e.target.closest("[data-yuzu]")
        if yz:
            if YuzuMail.configured("yuzu"):
                openYuzu("login" if yz.dataset.yuzu == "login" else "create")
            else:
                openSetup("yuzu")
            return
        if e.target.closest("[data-setup]"):
            openSetup()
            return
        if e.target.closest("[data-open-accounts]"):
            openAccounts()
            return
        folderBtn = e.target.closest("[data-folder]")
        if folderBtn:
            setFolder(folderBtn.dataset.folder)
            return
        star = e.target.closest("[data-star]")
        if star:
            e.stopPropagation()
            toggleStar(star.dataset.star)
            return
        row = e.target.closest(".yz-row")
        if row:
            state.view = "list"
            openEmail(row.dataset.id)
            return
    document.addEventListener("click", on_click_10)
    def on_keydown_2(e):
        st = e.target.closest and e.target.closest("[data-star]")
        if st and (e.key == "Enter" or e.key == " "):
            e.preventDefault()
            toggleStar(st.dataset.star)
    document.addEventListener("keydown", on_keydown_2)
    search = $("yz-search")
    if search:
        def on_input_3():
            return setQuery(search.value)
        search.addEventListener("input", on_input_3)
    composeBtn = $("yz-compose-btn")
    if composeBtn:
        def on_click_11():
            return openCompose()
        composeBtn.addEventListener("click", on_click_11)
    importInput = $("yz-import-input")
    if importInput:
        importInput.addEventListener("change", importYZ)
    exportBtn = $("yz-export-btn")
    if exportBtn:
        exportBtn.addEventListener("click", exportYZ)
    importBtn = $("yz-import-btn")
    if importBtn and importInput:
        def on_click_12():
            return importInput.click()
        importBtn.addEventListener("click", on_click_12)
    syncBtn = $("yz-sync-btn")
    if syncBtn:
        def on_click_13():
            return sync()
        syncBtn.addEventListener("click", on_click_13)
    # fresh mail every couple of minutes while the tab is open and showing
    def every_2():
        if online() and not document.hidden and state.view != "compose" and not state.loading and state.folder != "drafts":
            f = state.folder
            def then_l_2(l):
                remote[f] = l
                rebuild()
                render()
            def on_error_6():
                pass
            YuzuMail.list(state.account.provider, f).then(then_l_2).catch(on_error_6)
    setInterval(every_2, 120000)
def renderAll():
    renderSidebar()
    renderList()
    renderReading()
renderHooks.push(renderAll)
def on_domcontentloaded():
    load()
    wire()
    render()
    if state.account:
        if online():
            sync(True)
        else:
            state.error = "Sign in again to load your mail!"
            render()
document.addEventListener("DOMContentLoaded", on_domcontentloaded)
window.Yuzu = {"$": $, "state": state, "FOLDERS": FOLDERS, "PROVIDERS": PROVIDERS, "renderHooks": renderHooks, "render": render, "online": online, "emails": emails, "byId": byId, "inFolder": inFolder, "unreadCount": unreadCount, "visibleEmails": visibleEmails, "setFolder": setFolder, "setQuery": setQuery, "openEmail": openEmail, "toggleStar": toggleStar, "deleteEmail": deleteEmail, "restoreEmail": restoreEmail, "emptyTrash": emptyTrash, "sync": sync, "openCompose": openCompose, "closeCompose": closeCompose, "saveDraft": saveDraft, "send": send, "reply": reply, "forward": forward, "editDraft": editDraft, "connect": connect, "disconnect": disconnect, "openAccounts": openAccounts, "openSetup": openSetup, "openYuzu": openYuzu, "myEmail": myEmail, "ico": ico, "PATHS": PATHS, "threadOf": threadOf, "exportYZ": exportYZ, "importYZ": importYZ, "exportEML": exportEML, "toast": toast, "plain": plain, "kdHtml": kdHtml, "dateStr": dateStr, "nameOf": nameOf}
