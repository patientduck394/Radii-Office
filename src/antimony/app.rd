# radix: js
# Antimony BOARDS! Zero-setup broadcast boards: moderators post, everyone looks!
# Posts travel WebRTC only (browser to browser); the public relays carry just the handshake notes + directory cards!
# Open the page, pick a name, create or join a Space with a code. That's it!
from "./mqtt.js" import MiniMqtt
from "./nets.js?v=20261219p" import createNets, NETS
ROOT = "radii-antimony/v1"
# ONE central meeting-point relay + automatic backups! Everyone prefers the
# first entry, so near + far devices overlap by default! The rest only serve
# while central is unreachable (hot standby)! Note: plain ws:// is useless
# here (browsers block it on https pages), so every entry must be wss://!
BROKERS = ["wss://mqtt.eclipseprojects.io:443/mqtt", "wss://broker.emqx.io:8084/mqtt", "wss://broker.hivemq.com:8884/mqtt", "wss://test.mosquitto.org:8081/mqtt"]
CENTRALIZED = True
# single-path traffic via the preferred relay!
HEARTBEAT_MS = 20000
PRESENCE_TTL = 50000
HIST_MAX = 100
MAX_FILE_BYTES = (8 * 1024) * 1024
# big files ride chunked streams!
MAX_SINGLE_BYTES = (2 * 1024) * 1024
# instant single-shot ceiling (relay permitting)!
CHUNK_RAW = 32 * 1024
# raw bytes per chunk (base64 inflates it)!
CHUNK_PER_TICK = 8
# chunks fired per pump tick!
PUMP_MS = 60
# sender pacing, keeps the UI breathing!
RETRY_WAIT_MS = 15000
# receiver patience before asking for gaps!
MAX_RETRIES = 3
# then the transfer is marked failed!
SEND_CACHE_MS = 120000
# senders keep chunks this long for retries!
MAX_ZIP_FILES = 500
# folder sanity cap!
MAX_BLOB_BYTES = (24 * 1024) * 1024
# in-memory completed downloads cap!
MAX_FILE_DATA_CHARS = (3 * 1024) * 1024
# single-message inbound abuse guard!
KEPT_FILE_PAYLOADS = 3
# only newest single-file contents persist locally!
me = None
# {clientId, name}
spaces = []
# [{code, name, desc, mine}]
activeCode = None
members = new Map()
# clientId -> {name, at}
seenIds = new Set()
activeBrokerUrl = None
# first live relay (conn tooltip)!
heartbeatTimer = None
sweepTimer = None
dirNudgeTimer = None
relays = []
# [{url, host, mqtt, retryTimer}] — one link per relay!
wantedSubs = new Set()
# every topic we want, on every live relay!
meshWon = False
def esc(s):
    return String(s ?? "").replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
def storeGet(key, fallback):
    try:
        const raw = localStorage.getItem(key)
        return JSON.parse(raw) if raw else fallback
    except Exception as e:
        return fallback
def storeSet(key, val):
    try:
        localStorage.setItem(key, JSON.stringify(val))
    except Exception as e:
        pass
def uiSound(name):
    try:
        if ((typeof(window)) != "undefined") and ((typeof(window.playUiSound)) == "function"):
            window.playUiSound(name)
    except Exception as e:
        pass
# ---------- Theme (light / dark toggle for the chat menu!) ----------
def getTheme():
    saved = storeGet("antimony_theme", None)
    if (saved == "light") or (saved == "dark"):
        return saved
    return "dark"
def applyTheme(theme):
    mode = "light" if (theme == "light") else "dark"
    try:
        document.documentElement.setAttribute("data-theme", mode)
        document.body.classList.toggle("light-theme", mode == "light")
    except Exception as e:
        pass
    try:
        @arrow
        def _cbxvd7_1(btn):
            btn.title = "Switch to dark mode!" if (mode == "light") else "Switch to light mode!"
            btn.setAttribute("aria-label", "Switch to dark mode!" if (mode == "light") else "Switch to light mode!")
        document.querySelectorAll(".theme-toggle").forEach(_cbxvd7_1)
    except Exception as e:
        pass
def toggleTheme():
    next = "dark" if (getTheme() == "light") else "light"
    storeSet("antimony_theme", next)
    applyTheme(next)
    uiSound("theme")
    return False
def initTheme():
    applyTheme(getTheme())
# ---------- Mentions (@ context menu + chips + red space badges!) ----------
stagedMentions = new Map()
# lowerName -> {name, id}
mentionCandidates = []
# [{name, id}] currently shown in the menu!
mentionMenuIndex = 0
mentionBadges = {}
# code -> count!
mentionBadgesEnabled = True
def loadMentionBadges():
    saved = storeGet("antimony_mentions", {})
    mentionBadges = saved if ((saved and ((typeof(saved)) == "object")) and (not Array.isArray(saved))) else {}
    for k in Object.keys(mentionBadges):
        mentionBadges[k] = Math.max(0, parseInt(mentionBadges[k], 10) or 0)
        if not mentionBadges[k]:
            del mentionBadges[k]
def saveMentionBadges():
    storeSet("antimony_mentions", mentionBadges)
def loadMentionPref():
    try:
        const raw = localStorage.getItem("antimony_mention_badges")
        mentionBadgesEnabled = raw != "0"
    except Exception as e:
        mentionBadgesEnabled = True
    try:
        document.body.classList.toggle("badges-off", not mentionBadgesEnabled)
    except Exception as e:
        pass
BELL_SVG = "<svg class=\"btn-icon\" xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" d=\"M15.34 17.726H8.659m6.683 0c0 5.699-6.683 5.699-6.683 0m6.683 0c1.801 0 8.053.263 4.674-3.15C15.32 10.986 21 2 11.999 2s-3.318 8.986-8.013 12.576c-3.38 3.412 2.869 3.15 4.672 3.15\" /></svg>"
ONLINE_SVG = "<svg class=\"btn-icon\" xmlns=\"http://www.w3.org/2000/svg\" width=\"1em\" height=\"1em\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><g fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\"><path d=\"M2 9.483c5.603-5.31 14.397-5.31 20 0\" /><path d=\"M19 12.9c-3.866-3.867-10.134-3.867-14 0m11 3.257a5.657 5.657 0 0 0-8 0m4 3.093v-.5\" /></g></svg>"
def updateMentionToggle():
    try:
        const btn = document.getElementById("mention-toggle")
        if btn:
            btn.innerHTML = ((BELL_SVG + "<span>Mentions: ") + ("On!" if mentionBadgesEnabled else "Off!")) + "</span>"
            btn.classList.toggle("off", not mentionBadgesEnabled)
    except Exception as e:
        pass
def toggleMentionBadges():
    mentionBadgesEnabled = not mentionBadgesEnabled
    try:
        localStorage.setItem("antimony_mention_badges", "1" if mentionBadgesEnabled else "0")
    except Exception as e:
        pass
    try:
        document.body.classList.toggle("badges-off", not mentionBadgesEnabled)
    except Exception as e:
        pass
    if not mentionBadgesEnabled:
        mentionBadges = {}
        saveMentionBadges()
    updateMentionToggle()
    renderSpaces()
    uiSound("toggle")
    return False
def clearMentionBadge(code):
    if (not code) or (not mentionBadges[code]):
        return
    del mentionBadges[code]
    saveMentionBadges()
    renderSpaces()
def bumpMentionBadge(code):
    if (not mentionBadgesEnabled) or (not code):
        return
    mentionBadges[code] = (parseInt(mentionBadges[code], 10) or 0) + 1
    saveMentionBadges()
    renderSpaces()
knownUsers = []
# global directory of everyone ever seen {name, id, at}!
def loadKnownUsers():
    saved = storeGet("antimony_known_users", [])
    knownUsers = saved.filter(lambda u: u and u.name) if Array.isArray(saved) else []
def saveKnownUsers():
    storeSet("antimony_known_users", knownUsers.slice(-200))
def rememberUser(name, id):
    clean = String(name or "").trim().slice(0, 24)
    if clean.length < 2:
        return
    if (me and id) and (id == me.clientId):
        return
    key = clean.toLowerCase()
    existing = knownUsers.find(lambda u: String(u.name).toLowerCase() == key)
    if existing:
        existing.name = clean
        if id:
            existing.id = id
        existing.at = Date.now()
    else:
        knownUsers.push({"name": clean, "id": id or None, "at": Date.now()})
        if knownUsers.length > 200:
            knownUsers = knownUsers.slice(-200)
    saveKnownUsers()
def getKnownUsers(opts):
    includeHidden = not (not (opts and opts.includeHidden))
    byLower = new Map()
    @arrow
    def _cbxvd7_2(name, id, online):
        clean = String(name or "").trim().slice(0, 24)
        if clean.length < 2:
            return
        key = clean.toLowerCase()
        cur = byLower.get(key)
        if not cur:
            byLower.set(key, {"name": clean, "id": id or None, "online": not (not online)})
        else:
            if online:
                cur.online = True
            if id and (not cur.id):
                cur.id = id
    add = _cbxvd7_2
    # Folks in this Space right now come first!
    try:
        for id, m in members:
            add(m.name, id, True)
    except Exception as e:
        pass
    if me:
        add(me.name, me.clientId, True)
    # History from EVERY Space, so offline folks elsewhere stay mentionable!
    try:
        for s in spaces:
            try:
                for h in loadHist(s.code):
                    add(h.name, h.from, False)
            except Exception as e:
                pass
    except Exception as e:
        pass
    # Persistent directory, so they survive even cleared history!
    try:
        for u in knownUsers:
            add(u.name, u.id, False)
    except Exception as e:
        pass
    list = [*byLower.values()]
    # Hidden trolls stay out of suggestions (moderation still sees them)!
    if not includeHidden:
        try:
            const hidden = new Set(hiddenUsers.map(lambda u: u.key))
            if hidden.size:
                list = list.filter(lambda u: not hidden.has(u.name.toLowerCase()))
        except Exception as e:
            pass
    return list.sort(lambda a, b: (b.online - a.online) or a.name.localeCompare(b.name))
def extractMentionNames(text):
    out = []
    seen = new Set()
    re = regex("@([A-Za-z0-9_.\\-]{2,24})", "g")
    let m
    js(r"""while ((m = re.exec(String(text ?? '')))) {
        const key = m[1].toLowerCase();
        if (!seen.has(key)) { seen.add(key); out.push(m[1]); }
    }""")
    return out
def resolveMention(name):
    key = String(name or "").toLowerCase()
    known = getKnownUsers().find(lambda u: u.name.toLowerCase() == key)
    if known:
        return known
    return {"name": String(name).slice(0, 24), "id": None}
def findUnstagedMentionMatch(text):
    for name in extractMentionNames(text):
        const key = name.toLowerCase()
        if stagedMentions.has(key):
            continue
        const known = getKnownUsers().find(lambda u: u.name.toLowerCase() == key)
        if known:
            return known
    return None
def stageMention(name, id):
    clean = String(name or "").trim().slice(0, 24)
    if clean.length < 2:
        return
    stagedMentions.set(clean.toLowerCase(), {"name": clean, "id": id or None})
    renderMentionChips()
def unstageMention(name):
    stagedMentions.delete(String(name or "").toLowerCase())
    renderMentionChips()
def renderMentionChips():
    tray = document.getElementById("mention-chips")
    if not tray:
        return
    tray.innerHTML = ""
    if not stagedMentions.size:
        tray.style.display = "none"
        return
    tray.style.display = "flex"
    js(r"""for (const { name } of stagedMentions.values()) {
        const chip = document.createElement('span');
        chip.className = 'mention-chip';
        chip.textContent = '@' + name + ' ';
        const x = document.createElement('button');
        x.type = 'button';
        x.innerText = '✖';
        x.title = 'Remove @' + name + '!';
        x.onclick = (e) => { e.stopPropagation(); unstageMention(name); };
        chip.appendChild(x);
        tray.appendChild(chip);
    }""")
def resetMentionComposer():
    stagedMentions = new Map()
    mentionCandidates = []
    mentionMenuIndex = 0
    try:
        renderMentionChips()
    except Exception as e:
        pass
    try:
        closeMentionMenu()
    except Exception as e:
        pass
def isMentionMenuOpen():
    try:
        const menu = document.getElementById("mention-menu")
        return (not (not menu)) and (menu.style.display != "none")
    except Exception as e:
        return False
def closeMentionMenu():
    menu = document.getElementById("mention-menu")
    if menu:
        menu.innerHTML = ""
        menu.style.display = "none"
    mentionCandidates = []
    mentionMenuIndex = 0
def openMentionMenu(cands, query):
    menu = document.getElementById("mention-menu")
    input = document.getElementById("send-input")
    if (not menu) or (not input):
        return
    mentionCandidates = cands
    mentionMenuIndex = 0
    menu.innerHTML = ""
    @arrow
    def _cbxvd7_3(u, i):
        b = document.createElement("button")
        b.type = "button"
        b.className = "mention-item" + (" active" if (i == 0) else "")
        av = document.createElement("span")
        av.className = "mention-avatar"
        av.innerText = u.name.slice(0, 1).toUpperCase()
        label = document.createElement("span")
        label.innerText = "@" + u.name
        dot = document.createElement("span")
        dot.className = "mention-status" + (" on" if u.online else "")
        dot.title = "In this Space now!" if u.online else "Away or in another Space — still mentionable!"
        hide = document.createElement("button")
        hide.type = "button"
        hide.className = "mention-hide"
        hide.innerText = "✖"
        hide.title = ("Hide @" + u.name) + " from suggestions!"
        @arrow
        def _cbxvd7_4(e):
            e.preventDefault()
            e.stopPropagation()
            hideUser(u.name)
        hide.onmousedown = _cbxvd7_4
        b.appendChild(av)
        b.appendChild(label)
        b.appendChild(dot)
        b.appendChild(hide)
        @arrow
        def _cbxvd7_5(e):
            e.preventDefault()
            pickMention(i)
        b.onmousedown = _cbxvd7_5
        menu.appendChild(b)
    cands.forEach(_cbxvd7_3)
    menu.style.display = "flex"
def highlightMentionMenu():
    menu = document.getElementById("mention-menu")
    if not menu:
        return
    [*menu.children].forEach(lambda el, i: el.classList.toggle("active", i == mentionMenuIndex))
def getMentionQuery():
    input = document.getElementById("send-input")
    if not input:
        return None
    caret = input.selectionStart if ((typeof(input.selectionStart)) == "number") else input.value.length
    before = input.value.slice(0, caret)
    m = regex("@([A-Za-z0-9_.\\-]{0,24})$", "").exec(before)
    if not m:
        return None
    return {"query": m[1], "start": caret - m[0].length}
def refreshMentionMenu():
    q = getMentionQuery()
    if not q:
        closeMentionMenu()
        return
    users = getKnownUsers()
    ql = q.query.toLowerCase()
    cands = users.filter(lambda u: u.name.toLowerCase().startsWith(ql)).slice(0, 8)
    if not cands.length:
        closeMentionMenu()
        return
    openMentionMenu(cands, q.query)
def pickMention(i):
    input = document.getElementById("send-input")
    u = mentionCandidates[i ?? mentionMenuIndex]
    q = getMentionQuery()
    if ((not u) or (not input)) or (not q):
        closeMentionMenu()
        return False
    caret = input.selectionStart if ((typeof(input.selectionStart)) == "number") else input.value.length
    after = input.value.slice(caret)
    input.value = (((input.value.slice(0, q.start) + "@") + u.name) + " ") + after
    stageMention(u.name, u.id)
    closeMentionMenu()
    try:
        const pos = (q.start + u.name.length) + 2
        input.focus()
        input.setSelectionRange(pos, pos)
    except Exception as e:
        pass
    updateKdTypingIcon()
    uiSound("click")
    return False
def wireMentionSystem():
    input = document.getElementById("send-input")
    if (not input) or (input.dataset.mentionWired == "1"):
        return
    input.dataset.mentionWired = "1"
    input.addEventListener("input", refreshMentionMenu)
    input.addEventListener("click", refreshMentionMenu)
    input.addEventListener("blur", lambda: setTimeout(closeMentionMenu, 150))
    @arrow
    def _cbxvd7_6(e):
        if not isMentionMenuOpen():
            return
        if e.key == "ArrowDown":
            e.preventDefault()
            mentionMenuIndex = (mentionMenuIndex + 1) % mentionCandidates.length
            highlightMentionMenu()
        elif e.key == "ArrowUp":
            e.preventDefault()
            mentionMenuIndex = ((mentionMenuIndex - 1) + mentionCandidates.length) % mentionCandidates.length
            highlightMentionMenu()
        elif (e.key == "Enter") or (e.key == "Tab"):
            e.preventDefault()
            e.stopPropagation()
            pickMention(mentionMenuIndex)
        elif e.key == "Escape":
            e.preventDefault()
            closeMentionMenu()
    input.addEventListener("keydown", _cbxvd7_6, True)
    @arrow
    def _cbxvd7_7(e):
        menu = document.getElementById("mention-menu")
        if (menu and (menu.style.display != "none")) and (not e.target.closest(".composer-anchor")):
            closeMentionMenu()
    document.addEventListener("click", _cbxvd7_7)
def highlightMentionsInHtml(html, msg):
    try:
        const names = []
        if msg and Array.isArray(msg.mentions):
            for m in msg.mentions:
                if m and m.name:
                    names.push(String(m.name))
        for n in extractMentionNames(msg and msg.body):
            if not names.some(lambda x: x.toLowerCase() == n.toLowerCase()):
                names.push(n)
        if not names.length:
            return html
        const escRe = lambda t: t.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")
        const parts = String(html).split(regex("(<[^>]*>)", "g"))
        cfor let i = 0; i < parts.length; i += 1:
            if parts[i].startsWith("<"):
                continue
            for name in names:
                const isMe = me and (name.toLowerCase() == me.name.toLowerCase())
                parts[i] = parts[i].replace(new RegExp(("@" + escRe(name)) + "\\b", "g"), ("<span class=\"mention-chip" + String(" mention-me" if isMe else "") + "\">@" + String(esc(name)) + "</span>"))
        return parts.join("")
    except Exception as e:
        return html
def isMentioned(msg):
    if ((not me) or (not msg)) or (msg.from == me.clientId):
        return False
    try:
        if Array.isArray(msg.mentions):
            for m in msg.mentions:
                if not m:
                    continue
                if m.id and (m.id == me.clientId):
                    return True
                if m.name and (String(m.name).toLowerCase() == me.name.toLowerCase()):
                    return True
    except Exception as e:
        pass
    return extractMentionNames(msg.body).some(lambda n: n.toLowerCase() == me.name.toLowerCase())
def buildMentionsForSend(text):
    out = []
    seen = new Set()
    @arrow
    def _cbxvd7_8(name, id):
        key = String(name).toLowerCase()
        if seen.has(key):
            return
        seen.add(key)
        out.push({"name": String(name).slice(0, 24), "id": id or None})
    push = _cbxvd7_8
    js(r"""for (const { name, id } of stagedMentions.values()) push(name, id);""")
    for n in extractMentionNames(text):
        if seen.has(n.toLowerCase()):
            continue
        push(resolveMention(n).name, resolveMention(n).id)
    return out
def initMentions():
    loadMentionBadges()
    loadMentionPref()
    loadKnownUsers()
    updateMentionToggle()
    wireMentionSystem()
    renderMentionChips()
# ---------- Moderation (/kick, /ban, /unban, /warn — Space owner only!) ----------
# Cooperative by necessity: relays are public with no accounts, so every
# client enforces what it can verify. Only the Space creator's clientId
# (published in the directory entry) may issue mod actions, targets obey
# on their own client, and warns stay invisible to everyone but the target!
bans = {}
# code -> {at, by} — Spaces I am banned from!
def loadBans():
    saved = storeGet("antimony_bans", {})
    bans = saved if ((saved and ((typeof(saved)) == "object")) and (not Array.isArray(saved))) else {}
def saveBans():
    storeSet("antimony_bans", bans)
def isBanned(code):
    return not (not ((code and bans) and bans[code]))
def setBan(code, by):
    bans[code] = {"at": Date.now(), "by": String(by or "").slice(0, 24)}
    saveBans()
def clearBan(code):
    if code and bans[code]:
        del bans[code]
        saveBans()
def isSpaceOwner(code):
    s = spaces.find(lambda x: x.code == code)
    if (not s) or (not me):
        return False
    if s.owner:
        return s.owner == me.clientId
    return not (not s.mine)
def isSenderOwner(code, senderId):
    s = spaces.find(lambda x: x.code == code)
    if ((not s) or (not senderId)) or (not s.owner):
        return False
    return senderId == s.owner
# ---------- Staff (owner + admins) and blocked words! ----------
# The owner names admins with /admin @name and takes it back with /demote @name! Admins moderate like the
# owner (kick, ban, unban, warn, delete, blocked words) but can't touch the owner or each other! Over WebRTC
# every message comes from the browser that sent it, so a forged admin action never gets through!
# Blocked words (/blockword AGPL, /unblockword MIT) stop anyone but staff from posting them!
pendingStaff = {}
# code -> [{from, st}] frames that arrived before the Space knew its owner!
def staffOf(code):
    s = spaces.find(lambda x: x.code == code) or {}
    return {"admins": s.admins if Array.isArray(s.admins) else [], "adminsAt": Number(s.adminsAt) or 0, "words": s.blockwords if Array.isArray(s.blockwords) else [], "wordsAt": Number(s.wordsAt) or 0}
def isAdminId(code, id):
    return (not (not id)) and staffOf(code).admins.some(lambda a: a.id == id)
def isStaffId(code, id):
    return isSenderOwner(code, id) or isAdminId(code, id)
def canModerate(code):
    return (not (not code)) and (isSpaceOwner(code) or ((not (not me)) and isAdminId(code, me.clientId)))
def cleanAdmins(list):
    return (list if Array.isArray(list) else []).filter(lambda a: (a and ((typeof(a.id)) == "string")) and a.id).slice(0, 50).map(lambda a: {"id": a.id.slice(0, 64), "name": String(a.name or "?").slice(0, 24)})
def cleanWords(list):
    seen = new Set()
    @arrow
    def _cbxvd7_9(w):
        k = w.toLowerCase()
        if (not w) or seen.has(k):
            return False
        seen.add(k)
        return True
    return (list if Array.isArray(list) else []).map(lambda w: String(w or "").trim().slice(0, 40)).filter(_cbxvd7_9).slice(0, 200)
# Save new admins and/or blocked words, then tell everyone linked right now!
def setStaff(code, patch):
    s = spaces.find(lambda x: x.code == code)
    if not s:
        return
    if patch.admins:
        s.admins = cleanAdmins(patch.admins)
        s.adminsAt = Math.max((Number(s.adminsAt) or 0) + 1, Number(patch.at) or 0)
    if patch.words:
        s.blockwords = cleanWords(patch.words)
        s.wordsAt = Math.max((Number(s.wordsAt) or 0) + 1, Number(patch.at) or 0)
    saveSpaces()
    try:
        nets.pushStaff(code)
    except Exception as e:
        pass
    if code == activeCode:
        try:
            updateMembersPanel()
        except Exception as e:
            pass
# A linked browser shared the Space's staff list: the owner decides admins, staff decide blocked words!
def onStaffFrame(code, from_, st):
    if not spaces.some(lambda x: x.code == code):
        return
    s = spaces.find(lambda x: x.code == code)
    if not s.owner:
        js(r"""const list = (pendingStaff[code] = pendingStaff[code] || []).filter(p => p.from !== from_);""")
        declare list
        list.push({"from": from_, "st": st})
        pendingStaff[code] = list.slice(-10)
        return
    cur = staffOf(code)
    changed = False
    if isSenderOwner(code, from_) and (Number(st.adminsAt) > cur.adminsAt):
        s.admins = cleanAdmins(st.admins)
        s.adminsAt = Number(st.adminsAt)
        changed = True
    if isStaffId(code, from_) and (Number(st.wordsAt) > cur.wordsAt):
        s.blockwords = cleanWords(st.words)
        s.wordsAt = Number(st.wordsAt)
        changed = True
    if not changed:
        return
    saveSpaces()
    if code == activeCode:
        try:
            updateMembersPanel()
        except Exception as e:
            pass
# The directory card just told us the owner: look at staff lists that arrived too early!
def replayPendingStaff(code):
    list = pendingStaff[code]
    if not list:
        return
    del pendingStaff[code]
    list.forEach(lambda p: onStaffFrame(code, p.from, p.st))
def blockedWordIn(code, text):
    t = String(text or "")
    if not t:
        return None
    for w in staffOf(code).words:
        const re = new RegExp(("(^|[^\\p{L}\\p{N}])" + w.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\function splitTarget(rest) {")) + "(?=$|[^\\p{L}\\p{N}])", "iu")
        if re.test(t):
            return w
    return None
# Staff may always post; everyone else's messages with a blocked word never show up!
def blockedMessage(code, m):
    if (not m) or isStaffId(code, m.from):
        return False
    fileName = (" " + m.file.name) if (m.file and m.file.name) else ""
    return not (not blockedWordIn(code, ((String(m.body or "") + " ") + String(m.subject or "")) + fileName))
def splitTarget(rest):
    r = String(rest or "").trim().replace(regex("^@", ""), "")
    if not r:
        return None
    users = getKnownUsers({"includeHidden": True})
    best = None
    for u in users:
        if (r.length >= u.name.length) and (r.slice(0, u.name.length).toLowerCase() == u.name.toLowerCase()):
            const after = r.slice(u.name.length)
            if (after == "") or regex("^[\\s\"']", "").test(after):
                if (not best) or (u.name.length > best.name.length):
                    best = {"name": u.name, "rest": after.trim()}
    if best:
        return best
    tok = r.split(regex("\\s+", ""))[0]
    return {"name": tok, "rest": r.slice(tok.length).trim()}
def resolveTarget(name):
    key = String(name or "").trim().toLowerCase().replace(regex("^@", ""), "")
    if not key:
        return None
    hit = getKnownUsers({"includeHidden": True}).find(lambda u: u.name.toLowerCase() == key)
    if hit:
        return {"id": hit.id or None, "name": hit.name}
    return None
def modFallback(action, targetName, ownerName):
    if action == "warn":
        return ("🔒 Private notice for @" + targetName) + " — update Antimony to view!"
    if action == "admin":
        return ((("🛡 " + ownerName) + " made @") + targetName) + " an admin!"
    if action == "demote":
        return ((("🛡 " + ownerName) + " demoted @") + targetName) + "!"
    if (action == "blockword") or (action == "unblockword"):
        return ("🚫 " + ownerName) + " changed the blocked words!"
    if action == "kick":
        return ((("🔨 " + ownerName) + " kicked @") + targetName) + "!"
    if action == "ban":
        return ((("🔨 " + ownerName) + " banned @") + targetName) + "!"
    return ((("🔓 " + ownerName) + " unbanned @") + targetName) + "!"
def sendMod(code, action, target, text):
    msg = {"v": 1, "id": genMsgId(), "from": me.clientId, "name": me.name, "body": modFallback(action, target.name, me.name), "kind": "mod", "mod": {"action": action, "target": {"id": target.id or None, "name": target.name}, "text": String(text or "").slice(0, 2000)}, "at": Date.now()}
    seenIds.add(msg.id)
    try:
        mesh.publish(topicMsg(code), JSON.stringify(msg), False)
    except Exception as e:
        alert("Send failed!")
        uiSound("error")
        return None
    return msg
def buildSysNotice(text):
    div = document.createElement("div")
    div.className = "msg sys"
    div.textContent = String(text or "")
    return div
def showLocalNotice(text):
    try:
        const box = document.getElementById("messages")
        if not box:
            return
        const nearBottom = ((box.scrollHeight - box.scrollTop) - box.clientHeight) < 120
        box.appendChild(buildSysNotice(text))
        if nearBottom:
            box.scrollTop = box.scrollHeight
    except Exception as e:
        pass
def addSysNotice(code, text, id):
    entry = {"id": id or genMsgId(), "from": "", "name": "", "body": "", "at": Date.now(), "kind": "sys", "text": String(text or "").slice(0, 500)}
    try:
        if code == activeCode:
            const box = document.getElementById("messages")
            if box:
                const nearBottom = ((box.scrollHeight - box.scrollTop) - box.clientHeight) < 120
                const div = buildSysNotice(entry.text)
                try:
                    div.dataset.mid = String(entry.id)
                except Exception as e:
                    pass
                box.appendChild(div)
                if nearBottom:
                    box.scrollTop = box.scrollHeight
                try:
                    renumberMessages()
                except Exception as e:
                    pass
    except Exception as e:
        pass
    try:
        const hist = loadHist(code)
        hist.push(entry)
        saveHist(code, hist)
    except Exception as e:
        pass
def onModMessage(code, m):
    mod = m.mod if (m.mod and ((typeof(m.mod)) == "object")) else None
    if not mod:
        return
    action = String(mod.action or "")
    if not ["kick", "ban", "unban", "warn", "delete", "admin", "demote", "blockword", "unblockword"].includes(action):
        return
    # Only staff moderate, only the owner hands out or takes back admin, and admins can't touch the owner or each other!
    byOwner = isSenderOwner(code, m.from)
    if (not byOwner) and (not isAdminId(code, m.from)):
        return
    # forged or unverifiable: ignore!
    if (not byOwner) and ((action == "admin") or (action == "demote")):
        return
    space = spaces.find(lambda s: s.code == code)
    sname = (space and space.name) or code
    ownerName = ((space and space.ownerName) or m.name) if byOwner else String(m.name or "An admin").slice(0, 24)
    target = mod.target or {}
    tname = String(target.name or "?").slice(0, 24)
    if ((not byOwner) and target.id) and isStaffId(code, target.id):
        return
    if (action == "blockword") or (action == "unblockword"):
        const word = String(mod.text or "").trim().slice(0, 40)
        if not word:
            return
        const words = staffOf(code).words.filter(lambda w: w.toLowerCase() != word.toLowerCase())
        if action == "blockword":
            words.push(word)
        setStaff(code, {"words": words, "at": m.at})
        addSysNotice(code, ((ownerName + (" blocked the word “" if (action == "blockword") else " unblocked the word “")) + word) + "”!", m.id)
        return
    if (action == "admin") or (action == "demote"):
        if not target.id:
            return
        const admins = staffOf(code).admins.filter(lambda a: a.id != target.id)
        if action == "admin":
            admins.push({"id": target.id, "name": tname})
        setStaff(code, {"admins": admins, "at": m.at})
        const isMeT = me and (target.id == me.clientId)
        addSysNotice(code, ((ownerName + " made you an admin! You can now /kick, /ban, /warn, /delete and /blockword!") if isMeT else (((ownerName + " made @") + tname) + " an admin!")) if (action == "admin") else ((ownerName + " removed your admin powers!") if isMeT else (((ownerName + " demoted @") + tname) + "!")), m.id)
        if code == activeCode:
            try:
                refreshStaffUi()
            except Exception as e:
                pass
        return
    isMe = ((target.id and me) and (target.id == me.clientId)) or (((not target.id) and me) and (tname.toLowerCase() == me.name.toLowerCase()))
    reason = String(mod.text or "").trim().slice(0, 200)
    if action == "warn":
        if not isMe:
            return
        # private: only the target ever sees it!
        const entry = {"id": m.id, "from": m.from, "name": m.name, "body": String(mod.text or "").slice(0, 2000), "at": m.at or Date.now(), "kind": "warn", "warnFrom": ownerName}
        if code == activeCode:
            showMessage(entry, True)
        try:
            const hist = loadHist(code)
            hist.push(entry)
            saveHist(code, hist)
        except Exception as e:
            pass
        uiSound("mention")
        return
    if action == "delete":
        const ids = target.ids.map(String).slice(0, 200) if (target and Array.isArray(target.ids)) else []
        if not ids.length:
            return
        const removed = deleteLocalMessages(code, ids)
        if removed:
            addSysNotice(code, ((ownerName + " deleted ") + removed) + " message(s)!", m.id)
        return
    if action == "unban":
        if isMe:
            clearBan(code)
            renderSpaces()
            showLocalNotice(("You were unbanned from #" + sname) + "! Open it to rejoin the chat!")
            uiSound("success")
        else:
            addSysNotice(code, ((ownerName + " unbanned @") + tname) + "!", m.id)
        return
    notice = (((ownerName + (" kicked @" if (action == "kick") else " banned @")) + tname) + "!") + ((" " + reason) if reason else "")
    if isMe:
        if action == "kick":
            leaveSpace(code)
            alert((((("You were kicked from #" + sname) + " by ") + ownerName) + "!") + ((" Reason: " + reason) if reason else ""))
        else:
            setBan(code, ownerName)
            try:
                mesh.publish(topicPresence(code, me.clientId), JSON.stringify({"online": False}), True)
                mesh.unsubscribe([((ROOT + "/presence/") + code) + "/+"])
            except Exception as e:
                pass
            if activeCode == code:
                activeCode = None
                members = new Map()
                document.getElementById("empty-chat").style.display = "block"
                document.getElementById("chat-view").style.display = "none"
            renderSpaces()
            uiSound("leave")
            alert((((("You were banned from #" + sname) + " by ") + ownerName) + "!") + ((" Reason: " + reason) if reason else ""))
        return
    addSysNotice(code, notice, m.id)
def checkModTarget(target, splitName):
    if not target:
        showLocalNotice(("Could not find @" + splitName) + "! They need to have visited this Space!")
        uiSound("error")
        return False
    if me and ((target.id and (target.id == me.clientId)) or (target.name.toLowerCase() == me.name.toLowerCase())):
        showLocalNotice("You cannot target yourself!")
        uiSound("error")
        return False
    space = spaces.find(lambda s: s.code == activeCode)
    if ((space and space.owner) and target.id) and (target.id == space.owner):
        showLocalNotice("That is the Space owner — untouchable!")
        uiSound("error")
        return False
    if ((space and space.ownerName) and (not target.id)) and (target.name.toLowerCase() == String(space.ownerName).toLowerCase()):
        showLocalNotice("That is the Space owner — untouchable!")
        uiSound("error")
        return False
    if ((not isSpaceOwner(activeCode)) and target.id) and isAdminId(activeCode, target.id):
        showLocalNotice(("@" + target.name) + " is an admin too! Only the owner can moderate admins!")
        uiSound("error")
        return False
    return True
# ---------- /admin, /demote, /blockword, /unblockword ----------
def refreshStaffUi():
    try:
        refreshComposer()
        updateMeta()
    except Exception as e:
        pass
def doAdminCmd(cmd, rest):
    st = staffOf(activeCode)
    if not rest:
        showLocalNotice((("Admins: " + st.admins.map(lambda a: "@" + a.name).join(", ")) + "!") if st.admins.length else "No admins yet! The owner can add one with /admin @name!")
        return True
    if not isSpaceOwner(activeCode):
        showLocalNotice(("Only the Space owner and admins can use /" + cmd) + "!")
        uiSound("error")
        return True
    split = splitTarget(rest)
    if not split:
        showLocalNotice(("Who? Try /" + cmd) + " @name!")
        uiSound("error")
        return True
    target = resolveTarget(split.name)
    if not checkModTarget(target, split.name):
        return True
    if not target.id:
        showLocalNotice(("Could not tell who @" + target.name) + " is! They need to post or be online here first!")
        uiSound("error")
        return True
    already = isAdminId(activeCode, target.id)
    if (cmd == "admin") and already:
        showLocalNotice(("@" + target.name) + " is already an admin!")
        return True
    if (cmd == "demote") and (not already):
        showLocalNotice(("@" + target.name) + " is not an admin!")
        return True
    msg = sendMod(activeCode, cmd, target, "")
    if not msg:
        return True
    admins = st.admins.filter(lambda a: a.id != target.id)
    if cmd == "admin":
        admins.push({"id": target.id, "name": target.name})
    setStaff(activeCode, {"admins": admins, "at": msg.at})
    addSysNotice(activeCode, (("You made @" + target.name) + " an admin!") if (cmd == "admin") else (("You demoted @" + target.name) + "!"), msg.id)
    uiSound("send")
    return True
def doBlockwordCmd(cmd, rest):
    st = staffOf(activeCode)
    word = String(rest or "").trim()
    if ((word.length >= 2) and regex("^[\"'“]", "").test(word)) and regex("[\"'”]$", "").test(word):
        word = word.slice(1, -1).trim()
    if not word:
        showLocalNotice((("Blocked words: " + st.words.join(", ")) + "!") if st.words.length else "No blocked words yet! Try /blockword AGPL!")
        return True
    if not canModerate(activeCode):
        showLocalNotice(("Only the Space owner and admins can use /" + cmd) + "!")
        uiSound("error")
        return True
    word = word.slice(0, 40)
    has = st.words.some(lambda w: w.toLowerCase() == word.toLowerCase())
    if (cmd == "blockword") and has:
        showLocalNotice(("“" + word) + "” is already blocked!")
        return True
    if (cmd == "unblockword") and (not has):
        showLocalNotice(("“" + word) + "” is not blocked!")
        return True
    msg = sendMod(activeCode, cmd, {"id": None, "name": ""}, word)
    if not msg:
        return True
    words = st.words.filter(lambda w: w.toLowerCase() != word.toLowerCase())
    if cmd == "blockword":
        words.push(word)
    setStaff(activeCode, {"words": words, "at": msg.at})
    addSysNotice(activeCode, (("You blocked the word “" if (cmd == "blockword") else "You unblocked the word “") + word) + "”!", msg.id)
    uiSound("send")
    return True
def doKickBan(cmd, rest):
    if not canModerate(activeCode):
        showLocalNotice(("Only the Space owner and admins can use /" + cmd) + "!")
        uiSound("error")
        return True
    split = splitTarget(rest)
    if not split:
        showLocalNotice(("Who? Try /" + cmd) + " @name!")
        uiSound("error")
        return True
    target = resolveTarget(split.name)
    if not checkModTarget(target, split.name):
        return True
    msg = sendMod(activeCode, cmd, target, split.rest)
    if not msg:
        return True
    addSysNotice(activeCode, (((me.name + (" kicked @" if (cmd == "kick") else " banned @")) + target.name) + "!") + ((" " + split.rest.slice(0, 200)) if split.rest else ""), msg.id)
    uiSound("send")
    return True
def doWarnCmd(rest):
    if not canModerate(activeCode):
        showLocalNotice("Only the Space owner and admins can use /warn!")
        uiSound("error")
        return True
    split = splitTarget(rest)
    if not split:
        showLocalNotice("Who? Try /warn @name \"message\"!")
        uiSound("error")
        return True
    text = split.rest
    if ((text.length >= 2) and text.startsWith("\"")) and text.endsWith("\""):
        text = text.slice(1, -1)
    text = text.trim().slice(0, 500)
    if not text:
        showLocalNotice("Give them a message! Try /warn @name \"message\"!")
        uiSound("error")
        return True
    target = resolveTarget(split.name)
    if not checkModTarget(target, split.name):
        return True
    msg = sendMod(activeCode, "warn", target, text)
    if not msg:
        return True
    showLocalNotice(("Warned @" + target.name) + " — only they can see it!")
    uiSound("send")
    return True
def doUnbanCmd(rest):
    if not canModerate(activeCode):
        showLocalNotice("Only the Space owner and admins can use /unban!")
        uiSound("error")
        return True
    split = splitTarget(rest)
    if not split:
        showLocalNotice("Who? Try /unban @name!")
        uiSound("error")
        return True
    target = resolveTarget(split.name)
    if not checkModTarget(target, split.name):
        return True
    msg = sendMod(activeCode, "unban", target, "")
    if not msg:
        return True
    addSysNotice(activeCode, ((me.name + " unbanned @") + target.name) + "!", msg.id)
    uiSound("send")
    return True
# ---------- Delete (/delete 1-3&5 — owner wipes messages by number!) ----------
# Numbers are positions in history: top message is 1! Dashes delete ranges,
# ampersands delete multiples, combined like 1-10&7-3&6-8! Positions resolve
# to internal IDs here, so every device deletes the SAME messages even when
# histories differ! Enforcement is cooperative like the other mod commands!
def parseDeleteSpec(rest, total):
    s = String(rest or "").trim()
    if not s:
        return {"nums": [], "error": "Give message numbers! Try /delete 1-3&5!"}
    parts = s.split("&").map(lambda x: x.trim()).filter(lambda x: x.length)
    if not parts.length:
        return {"nums": [], "error": "Give message numbers! Try /delete 1-3&5!"}
    set = new Set()
    for part in parts:
        const m = regex("^(\\d+)(?:\\s*-\\s*(\\d+))?$", "").exec(part)
        if not m:
            return {"nums": [], "error": ("Bad bit \"" + part.slice(0, 20)) + "\"! Use numbers and ranges like 1-3&5!"}
        const a = parseInt(m[1], 10)
        const b = a if (m[2] == undefined) else parseInt(m[2], 10)
        if (not (a >= 1)) or (not (b >= 1)):
            return {"nums": [], "error": ("Numbers start at 1! Bad bit \"" + part.slice(0, 20)) + "\"!"}
        const lo = Math.min(a, b)
        const hi = Math.max(a, b)
        if lo > total:
            return {"nums": [], "error": ((("Only " + total) + " message(s) here! #") + lo) + " is out of range!"}
        const top = Math.min(hi, total)
        cfor let n = lo; n <= top; n += 1:
            set.add(n)
    if not set.size:
        return {"nums": [], "error": "Nothing to delete!"}
    return {"nums": [*set].sort(lambda x, y: x - y), "error": None}
def compactRanges(nums):
    sorted = [*new Set(nums)].map(Number).filter(lambda n: n >= 1).sort(lambda x, y: x - y)
    if not sorted.length:
        return ""
    out = []
    start = sorted[0]
    prev = sorted[0]
    cfor let i = 1; i <= sorted.length; i += 1:
        const cur = sorted[i]
        if cur == (prev + 1):
            prev = cur
            continue
        out.push(String(start) if (start == prev) else ((start + "-") + prev))
        start = cur
        prev = cur
    return out.join("&")
def sendDelete(code, ids, nums):
    msg = {"v": 1, "id": genMsgId(), "from": me.clientId, "name": me.name, "body": ((((("🗑️ " + me.name) + " deleted ") + ids.length) + " message(s)! (") + compactRanges(nums)) + ")", "kind": "mod", "mod": {"action": "delete", "target": {"ids": ids.slice(0, 200)}, "text": compactRanges(nums).slice(0, 200)}, "at": Date.now()}
    seenIds.add(msg.id)
    try:
        mesh.publish(topicMsg(code), JSON.stringify(msg), False)
    except Exception as e:
        alert("Send failed!")
        uiSound("error")
        return None
    return msg
def deleteLocalMessages(code, ids):
    wanted = new Set((ids or []).map(String))
    if not wanted.size:
        return 0
    removed = 0
    try:
        const hist = loadHist(code)
        @arrow
        def _cbxvd7_10(m):
            const id = String(m.id) if (m and m.id) else ""
            if id and wanted.has(id):
                removed += 1
                return False
            return True
        const kept = hist.filter(_cbxvd7_10)
        if removed:
            saveHist(code, kept)
            # Drop in-flight file transfers for removed messages!
            try:
                for id in wanted:
                    const t = fileTransfers.get(id)
                    if t:
                        try:
                            clearInterval(t.sendTimer)
                        except Exception as e:
                            pass
                        try:
                            clearTimeout(t.retryTimer)
                        except Exception as e:
                            pass
                        try:
                            if t.transferId:
                                transferByTid.delete(t.transferId)
                        except Exception as e:
                            pass
                        fileTransfers.delete(id)
            except Exception as e:
                pass
    except Exception as e:
        return 0
    if removed and (code == activeCode):
        try:
            renderHistory()
        except Exception as e:
            pass
    return removed
def doDeleteCmd(rest):
    if not canModerate(activeCode):
        showLocalNotice("Only the Space owner and admins can use /delete!")
        uiSound("error")
        return True
    hist = loadHist(activeCode)
    if not hist.length:
        showLocalNotice("No messages to delete!")
        uiSound("error")
        return True
    parsed = parseDeleteSpec(rest, hist.length)
    if parsed.error:
        showLocalNotice(parsed.error)
        uiSound("error")
        return True
    ids = []
    for n in parsed.nums:
        const m = hist[n - 1]
        if m and m.id:
            ids.push(String(m.id))
    if not ids.length:
        showLocalNotice("Nothing to delete!")
        uiSound("error")
        return True
    msg = sendDelete(activeCode, ids, parsed.nums)
    if not msg:
        return True
    removed = deleteLocalMessages(activeCode, ids)
    showLocalNotice(((("Deleted " + removed) + " message(s)! (") + compactRanges(parsed.nums)) + ")")
    uiSound("send")
    return True
def handleSlashCommand(raw):
    m = regex("^\\/(\\w+)\\s*([\\s\\S]*)$", "").exec(String(raw or "").trim())
    if not m:
        return True
    cmd = m[1].toLowerCase()
    rest = (m[2] or "").trim()
    if not ["kick", "ban", "unban", "warn", "delete", "admin", "demote", "admins", "blockword", "unblockword", "blockwords"].includes(cmd):
        showLocalNotice("Unknown command! Try /kick, /ban, /unban, /warn, /delete, /admin, /demote, /blockword or /unblockword!")
        uiSound("error")
        return True
    if not activeCode:
        return True
    try:
        closeMentionMenu()
    except Exception as e:
        pass
    if cmd == "admins":
        return doAdminCmd("admin", "")
    if cmd == "blockwords":
        return doBlockwordCmd("blockword", "")
    if (cmd == "admin") or (cmd == "demote"):
        return doAdminCmd(cmd, rest)
    if (cmd == "blockword") or (cmd == "unblockword"):
        return doBlockwordCmd(cmd, rest)
    if cmd == "warn":
        return doWarnCmd(rest)
    if cmd == "unban":
        return doUnbanCmd(rest)
    if cmd == "delete":
        return doDeleteCmd(rest)
    return doKickBan(cmd, rest)
# ---------- Mention filter (hide trolls from @ suggestions, clear the index!) ----------
# Hiding only affects suggestions: typed-out mentions still notify, and mod
# commands can still target hidden users. The index itself (everyone ever
# seen) can be wiped; current Spaces + history keep suggesting as usual!
hiddenUsers = []
# [{name, key}] — filtered out of @ suggestions!
def loadHiddenUsers():
    saved = storeGet("antimony_hidden_users", [])
    hiddenUsers = saved.filter(lambda u: u and u.key).map(lambda u: {"name": String(u.name or u.key).slice(0, 24), "key": String(u.key).toLowerCase().slice(0, 24)}) if Array.isArray(saved) else []
def saveHiddenUsers():
    storeSet("antimony_hidden_users", hiddenUsers.slice(-200))
def hideUser(name):
    clean = String(name or "").trim().slice(0, 24)
    if clean.length < 2:
        return False
    key = clean.toLowerCase()
    if not hiddenUsers.some(lambda u: u.key == key):
        hiddenUsers.push({"name": clean, "key": key})
        if hiddenUsers.length > 200:
            hiddenUsers = hiddenUsers.slice(-200)
        saveHiddenUsers()
    updateFilterButton()
    renderHiddenList()
    try:
        refreshMentionMenu()
    except Exception as e:
        pass
    uiSound("click")
    return False
def unhideUser(name):
    key = String(name or "").trim().toLowerCase()
    if not key:
        return False
    hiddenUsers = hiddenUsers.filter(lambda u: u.key != key)
    saveHiddenUsers()
    updateFilterButton()
    renderHiddenList()
    try:
        refreshMentionMenu()
    except Exception as e:
        pass
    uiSound("click")
    return False
def unhideAllUsers():
    hiddenUsers = []
    saveHiddenUsers()
    updateFilterButton()
    renderHiddenList()
    try:
        refreshMentionMenu()
    except Exception as e:
        pass
    uiSound("toggle")
    return False
def clearKnownUsers():
    knownUsers = []
    saveKnownUsers()
    updateFilterButton()
    renderHiddenList()
    try:
        refreshMentionMenu()
    except Exception as e:
        pass
    uiSound("toggle")
    return False
def updateFilterButton():
    try:
        const btn = document.getElementById("filter-open-btn")
        if btn:
            btn.innerText = (("Mention filter (" + hiddenUsers.length) + ")!") if hiddenUsers.length else "Mention filter!"
    except Exception as e:
        pass
def renderHiddenList():
    try:
        const count = document.getElementById("hidden-count")
        if count:
            count.innerText = String(hiddenUsers.length)
        const indexed = document.getElementById("indexed-count")
        if indexed:
            indexed.innerText = String(knownUsers.length)
        const all = document.getElementById("unhide-all-btn")
        if all:
            all.style.display = "inline-block" if hiddenUsers.length else "none"
        const list = document.getElementById("hidden-list")
        if not list:
            return
        list.innerHTML = ""
        if not hiddenUsers.length:
            const empty = document.createElement("div")
            empty.className = "modal-note"
            empty.innerText = "Nobody hidden! Everyone shows up in @ suggestions!"
            list.appendChild(empty)
            return
        for u in hiddenUsers.slice().sort(lambda a, b: a.name.localeCompare(b.name)):
            const row = document.createElement("div")
            row.className = "hidden-row"
            const label = document.createElement("span")
            label.innerText = "@" + u.name
            const btn = document.createElement("button")
            btn.type = "button"
            btn.className = "mini-btn"
            btn.innerText = "Unhide"
            btn.title = ("Suggest @" + u.name) + " again!"
            btn.onclick = lambda: unhideUser(u.key)
            row.appendChild(label)
            row.appendChild(btn)
            list.appendChild(row)
    except Exception as e:
        pass
def openFilterModal():
    renderHiddenList()
    updateFilterButton()
    document.getElementById("filter-modal").style.display = "flex"
    uiSound("open")
    return False
def initFilter():
    loadHiddenUsers()
    updateFilterButton()
    renderHiddenList()
    try:
        const all = document.getElementById("unhide-all-btn")
        if all and (not all.dataset.wired):
            all.dataset.wired = "1"
            all.onclick = lambda: unhideAllUsers()
    except Exception as e:
        pass
# ---------- Identity (your "account" lives in this browser!) ----------
def loadIdentity():
    me = storeGet("antimony_identity", None)
    if (me and me.clientId) and me.name:
        return True
    me = None
    return False
def enterName(e):
    e.preventDefault()
    name = document.getElementById("auth-name").value.trim().slice(0, 24)
    if name.length < 2:
        const err = document.getElementById("auth-error")
        err.innerText = "Pick a name (2+ chars)!"
        err.style.display = "block"
        return False
    me = {"clientId": "ph_" + Math.random().toString(36).slice(2, 14), "name": name}
    storeSet("antimony_identity", me)
    uiSound("success")
    enterApp()
    return False
def switchName():
    uiSound("close")
    leaveView()
    me = None
    try:
        localStorage.removeItem("antimony_identity")
    except Exception as e:
        pass
    document.getElementById("app-view").style.display = "none"
    document.getElementById("auth-view").style.display = "flex"
    document.getElementById("auth-name").value = ""
# ---------- Spaces ----------
def loadSpaces():
    spaces = storeGet("antimony_spaces", [])
    if not Array.isArray(spaces):
        spaces = []
    # WebRTC only: boards from the shared-relay days move over!
    @arrow
    def _cbxvd7_11(s):
        s.net = "webrtc"
    spaces.forEach(_cbxvd7_11)
def saveSpaces():
    storeSet("antimony_spaces", spaces)
    try:
        nets.sync(spaces)
    except Exception as e:
        pass
def newCode():
    chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    code = ""
    bytes = new Uint8Array(8)
    crypto.getRandomValues(bytes)
    for b in bytes:
        code += chars[b % chars.length]
    return code
def renderSpaces():
    list = document.getElementById("space-list")
    list.innerHTML = ""
    @arrow
    def _cbxvd7_12(s):
        row = document.createElement("div")
        row.className = "space-row"
        b = document.createElement("button")
        b.className = ("action-btn space-btn" + (" active" if (s.code == activeCode) else "")) + (" banned" if isBanned(s.code) else "")
        b.innerHTML = f"<span># {esc(s.name)}<small>{esc(s.code)}</small></span>"
        if isBanned(s.code):
            b.title = ("Banned from " + s.name) + "!"
        badgeCount = (parseInt(mentionBadges[s.code], 10) or 0) if mentionBadgesEnabled else 0
        if badgeCount > 0:
            const badge = document.createElement("span")
            badge.className = "mention-badge"
            badge.innerText = "99+" if (badgeCount > 99) else String(badgeCount)
            badge.title = ((badgeCount + " mention") + ("" if (badgeCount == 1) else "s")) + "!"
            b.appendChild(badge)
        b.onclick = lambda: openSpace(s.code)
        x = document.createElement("button")
        x.className = "leave-btn"
        x.innerText = "✖"
        x.title = ("Leave " + s.name) + "!"
        @arrow
        def _cbxvd7_13(e):
            e.stopPropagation()
            askLeaveSpace(s.code)
        x.onclick = _cbxvd7_13
        row.appendChild(b)
        row.appendChild(x)
        list.appendChild(row)
    spaces.forEach(_cbxvd7_12)
def askLeaveSpace(code):
    s = spaces.find(lambda x: x.code == code)
    if s and confirm(f"Leave {s.name}? Its local history goes too!"):
        leaveSpace(code)
def leaveSpace(code):
    if mesh.connected and me:
        try:
            mesh.publish(topicPresence(code, me.clientId), JSON.stringify({"name": me.name, "at": Date.now(), "online": False}), True)
            mesh.unsubscribe([topicMsg(code), topicDir(code), ((ROOT + "/presence/") + code) + "/+"])
        except Exception as e:
            pass
    spaces = spaces.filter(lambda s: s.code != code)
    saveSpaces()
    try:
        localStorage.removeItem(histKey(code))
    except Exception as e:
        pass
    try:
        localStorage.removeItem("antimony_hist_" + code)
    except Exception as e:
        pass
    if mentionBadges[code]:
        del mentionBadges[code]
        saveMentionBadges()
    uiSound("leave")
    renderSpaces()
    if activeCode == code:
        activeCode = None
        members = new Map()
        document.getElementById("empty-chat").style.display = "block"
        document.getElementById("chat-view").style.display = "none"
def openSpaceModal():
    uiSound("open")
    document.getElementById("new-space-name").value = ""
    document.getElementById("new-space-desc").value = ""
    document.getElementById("space-modal").style.display = "flex"
def openJoinModal():
    uiSound("open")
    document.getElementById("join-code").value = ""
    document.getElementById("join-modal").style.display = "flex"
def closeModals():
    uiSound("close")
    document.getElementById("space-modal").style.display = "none"
    document.getElementById("join-modal").style.display = "none"
    document.getElementById("filter-modal").style.display = "none"
# ---------- Broadcast board (moderators post, everyone looks!) ----------
# A Space owner IS the moderator! Viewers get a read-only board: composer
# hides, files hide, sending refuses — only the owner publishes posts!
def refreshComposer():
    try:
        const mod = (not (not activeCode)) and canModerate(activeCode)
        const anchor = document.getElementById("composer-anchor")
        if anchor:
            anchor.style.display = "" if mod else "none"
        const note = document.getElementById("read-only-note")
        if note:
            note.style.display = "block" if (activeCode and (not mod)) else "none"
        const postBtn = document.getElementById("post-open-btn")
        if postBtn:
            postBtn.style.display = "" if mod else "none"
        syncPostFab()
    except Exception as e:
        pass
# ---------- Posting dock (bottom-right composer card!) ----------
# Subject + attach strip + Keydown toolbar + live preview + Publish!
# Drafts persist per Space, tones tint the card, scheduling delays Publish!
POST_TONES = [{"id": "white", "label": "White", "dot": "⚪"}, {"id": "teal", "label": "Teal", "dot": "🟢"}, {"id": "amber", "label": "Amber", "dot": "🟡"}, {"id": "crimson", "label": "Crimson", "dot": "🔴"}]
postTone = "white"
postTimer = None
def dockEl(id):
    try:
        return document.getElementById(id)
    except Exception as e:
        return None
def isDockOpen():
    d = dockEl("post-dock")
    return (not (not d)) and (d.style.display != "none")
def syncPostFab():
    try:
        const fab = dockEl("post-fab")
        if not fab:
            return
        const mod = (not (not activeCode)) and canModerate(activeCode)
        fab.style.display = "" if (mod and (not isDockOpen())) else "none"
    except Exception as e:
        pass
def draftKey():
    return ("antimony_draft_" + activeCode) if activeCode else None
def saveDraft():
    try:
        const key = draftKey()
        if not key:
            return
        const body = dockEl("post-body")
        const subj = dockEl("post-subject")
        if not body:
            return
        if (not body.value.trim()) and (not (subj and subj.value.trim())):
            try:
                localStorage.removeItem(key)
            except Exception as e:
                pass
            return
        storeSet(key, {"subject": subj.value.slice(0, 120) if subj else "", "body": body.value.slice(0, 2000), "tone": postTone})
    except Exception as e:
        pass
def loadDraft():
    try:
        const key = draftKey()
        if not key:
            return
        const d = storeGet(key, None)
        const body = dockEl("post-body")
        const subj = dockEl("post-subject")
        if (d and ((typeof(d)) == "object")) and body:
            body.value = String(d.body or "").slice(0, 2000)
            if subj:
                subj.value = String(d.subject or "").slice(0, 120)
            if d.tone:
                setPostTone(String(d.tone))
    except Exception as e:
        pass
def clearDraft():
    try:
        const key = draftKey()
        if key:
            localStorage.removeItem(key)
    except Exception as e:
        pass
def openPostModal():
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    uiSound("open")
    loadDraft()
    attachCount = 0
    attachLit = ""
    try:
        paintAttach()
    except Exception as e:
        pass
    updatePostPreview()
    updatePublishState()
    dock = dockEl("post-dock")
    if dock:
        dock.style.display = "flex"
        dock.classList.remove("minimized")
    syncPostFab()
    @arrow
    def _cbxvd7_14():
        try:
            dockEl("post-body").focus()
        except Exception as e:
            pass
    setTimeout(_cbxvd7_14, 50)
    return False
def closePostModal():
    uiSound("close")
    dock = dockEl("post-dock")
    if dock:
        dock.style.display = "none"
        dock.classList.remove("expanded")
    try:
        closeToolsMenu()
    except Exception as e:
        pass
    try:
        clearTimeout(postTimer)
        postTimer = None
    except Exception as e:
        pass
    clearDraft()
    body = dockEl("post-body")
    subj = dockEl("post-subject")
    if body:
        body.value = ""
    if subj:
        subj.value = ""
    setPostTone("white")
    updatePostPreview()
    syncPostFab()
    return False
def minimizePostModal():
    uiSound("close")
    saveDraft()
    dock = dockEl("post-dock")
    if dock:
        dock.style.display = "none"
    try:
        closeToolsMenu()
    except Exception as e:
        pass
    syncPostFab()
    return False
def expandPostModal():
    dock = dockEl("post-dock")
    if not dock:
        return False
    dock.classList.toggle("expanded")
    uiSound("click")
    return False
# ---------- Attach-strip highlights (action colors!) ----------
# Each tool glows in its own color (Upload goes purple!), the caption names
# it, and the counter tracks dock attachments this session (^N)!
ATTACH_ACTS = {"upload": {"label": "Upload", "color": "#a78bfa"}, "photo": {"label": "Photo", "color": "#38bdf8"}, "format": {"label": "Format", "color": "#fbbf24"}, "link": {"label": "Link", "color": "#34d399"}, "mention": {"label": "Mention", "color": "#f472b6"}, "location": {"label": "Location", "color": "#fb923c"}, "tools": {"label": "All tools", "color": "#9ca3af"}}
ATTACH_DEFAULT_CAP = "Add an image, video, audio, link, or file."
lastAttachAct = "upload"
attachLit = ""
attachCount = 0
def paintAttach():
    try:
        const cells = document.querySelectorAll(".post-attach-cell")
        @arrow
        def _cbxvd7_15(c):
            try:
                c.classList.toggle("lit", (not (not c.dataset)) and (c.dataset.act == attachLit))
            except Exception as e:
                pass
        cells.forEach(_cbxvd7_15)
        const label = dockEl("post-attach-label")
        if label:
            if attachLit and ATTACH_ACTS[attachLit]:
                label.innerText = "❚ " + ATTACH_ACTS[attachLit].label
                label.style.color = ATTACH_ACTS[attachLit].color
            else:
                label.innerText = ATTACH_DEFAULT_CAP
                label.style.color = ""
        const count = dockEl("post-attach-count")
        if count:
            if attachCount > 0:
                const a = ATTACH_ACTS[lastAttachAct] or ATTACH_ACTS.upload
                count.innerText = "^" + attachCount
                count.style.color = a.color
            else:
                count.innerText = ""
                count.style.color = ""
    except Exception as e:
        pass
def highlightAttach(act):
    if not ATTACH_ACTS[act]:
        return False
    attachLit = act
    paintAttach()
    return False
def unhighlightAttach():
    syncAttachLit()
    return False
def syncAttachLit():
    try:
        if isToolsMenuOpen():
            attachLit = "tools"
        else:
            const t2 = dockEl("post-tools-2")
            const t1 = dockEl("post-tools-1")
            if t2 and (t2.style.display != "none"):
                attachLit = "tools"
            elif t1 and (t1.style.display != "none"):
                attachLit = "format"
            else:
                attachLit = ""
        paintAttach()
    except Exception as e:
        pass
    return False
# ---------- All-tools menu (compact grid, only real options!) ----------
# Search bar: paste a URL to insert it, or type words to web-search them!
# Cards: Upload + Photo (real pickers), Link (URL insert), Mention (@user),
# Location (📍 text), Blocks (Keydown ::block row)!
def isToolsMenuOpen():
    m = dockEl("tools-menu")
    return (not (not m)) and (m.style.display != "none")
def toggleToolsMenu():
    m = dockEl("tools-menu")
    if not m:
        return False
    open = m.style.display == "none"
    m.style.display = "block" if open else "none"
    if open:
        highlightAttach("tools")
        @arrow
        def _cbxvd7_16():
            try:
                dockEl("tools-search").focus()
            except Exception as e:
                pass
        setTimeout(_cbxvd7_16, 50)
    else:
        syncAttachLit()
    uiSound("click")
    return False
def closeToolsMenu():
    m = dockEl("tools-menu")
    if m:
        m.style.display = "none"
    try:
        syncAttachLit()
    except Exception as e:
        pass
    return False
def toolsMenuGo():
    inp = dockEl("tools-search")
    q = inp.value.trim().slice(0, 500) if inp else ""
    if not q:
        return False
    url = q
    if (not regex("^https?:\\/\\/", "i").test(q)) and regex("^[\\w-]+(\\.[\\w-]+)+", "").test(q):
        url = "https://" + q
    if regex("^https?:\\/\\/", "i").test(url):
        insertPostText((" " + url) + " ")
        highlightAttach("link")
    else:
        const link = "https://duckduckgo.com/?q=" + encodeURIComponent(q)
        try:
            window.open(link, "_blank", "noopener")
        except Exception as e:
            pass
        insertPostText((((" " + q) + " — ") + link) + " ")
        highlightAttach("link")
    if inp:
        inp.value = ""
    closeToolsMenu()
    uiSound("click")
    return False
def toolsMenuPick(which):
    if which == "upload":
        closeToolsMenu()
        return pickAttach("upload", "file-input")
    if which == "photo":
        closeToolsMenu()
        return pickAttach("photo", "photo-input")
    if which == "link":
        const inp = dockEl("tools-search")
        if inp and (not isToolsMenuOpen()):
            toggleToolsMenu()
        if inp:
            if not inp.value.trim():
                inp.value = "https://"
            try:
                inp.focus()
            except Exception as e:
                pass
        return False
    if which == "mention":
        closeToolsMenu()
        return insertPostMention()
    if which == "location":
        closeToolsMenu()
        let place = ""
        try:
            place = String(prompt("Where? (e.g. Reef Cafe)", "") or "").trim().slice(0, 120)
        except Exception as e:
            pass
        if not place:
            return False
        highlightAttach("location")
        insertPostText(("📍 " + place) + " ")
        uiSound("click")
        return False
    if which == "blocks":
        closeToolsMenu()
        const el = dockEl("post-tools-2")
        if el and (el.style.display == "none"):
            return togglePostTools("post-tools-2")
        return False
    return False
# Momentary tool buttons route through here so the counter knows the color!
def pickAttach(act, inputId):
    if ATTACH_ACTS[act]:
        lastAttachAct = act
    highlightAttach(act)
    uiSound("click")
    try:
        document.getElementById(inputId).click()
    except Exception as e:
        pass
    return False
def bumpAttachCount():
    try:
        attachCount += 1
        attachLit = lastAttachAct
        paintAttach()
    except Exception as e:
        pass
def togglePostTools(id):
    el = dockEl(id)
    if not el:
        return False
    el.style.display = "flex" if (el.style.display == "none") else "none"
    uiSound("click")
    syncAttachLit()
    return False
def togglePostSubject():
    row = dockEl("post-subject-row")
    if not row:
        return False
    row.style.display = "" if (row.style.display == "none") else "none"
    uiSound("click")
    return False
def setPostTone(id):
    postTone = id if POST_TONES.some(lambda t: t.id == id) else "white"
    btn = dockEl("post-tone-btn")
    if btn:
        const t = POST_TONES.find(lambda x: x.id == postTone)
        btn.innerText = (t.dot + " ") + t.label
    prev = dockEl("post-preview")
    if prev:
        prev.classList.remove("tone-teal", "tone-amber", "tone-crimson")
        if postTone != "white":
            prev.classList.add("tone-" + postTone)
def cyclePostTone():
    i = POST_TONES.findIndex(lambda t: t.id == postTone)
    setPostTone(POST_TONES[(i + 1) % POST_TONES.length].id)
    uiSound("click")
    return False
def insertPostText(text):
    ta = dockEl("post-body")
    if not ta:
        return False
    s = ta.selectionStart if ((typeof(ta.selectionStart)) == "number") else ta.value.length
    e = ta.selectionEnd if ((typeof(ta.selectionEnd)) == "number") else ta.value.length
    ta.value = (ta.value.slice(0, s) + text) + ta.value.slice(e)
    ta.focus()
    try:
        ta.setSelectionRange(s + text.length, s + text.length)
    except Exception as err:
        pass
    updatePostPreview()
    return False
def insertPostLink():
    url = ""
    try:
        url = String(prompt("Link URL (https://…)?", "https://") or "").trim().slice(0, 500)
    except Exception as e:
        pass
    if not url:
        return False
    if not regex("^https?:\\/\\/", "i").test(url):
        url = "https://" + url
    highlightAttach("link")
    insertPostText((" " + url) + " ")
    uiSound("click")
    return False
def insertPostMention():
    name = ""
    try:
        name = String(prompt("Who to mention? (name, no @)", "") or "").trim().slice(0, 24)
    except Exception as e:
        pass
    if not name:
        return False
    highlightAttach("mention")
    insertPostText(("@" + name.replace(regex("\\s+", "g"), "")) + " ")
    uiSound("click")
    return False
def schedulePost():
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    ta = dockEl("post-body")
    body = ta.value.trim() if ta else ""
    if not body:
        alert("Write something first!")
        uiSound("error")
        return False
    mins = 0
    try:
        mins = Math.max(1, Math.min(180, parseInt(prompt("Publish in how many minutes? (1-180)", "10") or "0", 10) or 0))
    except Exception as e:
        pass
    if not mins:
        return False
    try:
        clearTimeout(postTimer)
    except Exception as e:
        pass
    code = activeCode
    subj = dockEl("post-subject")
    subject = subj.value.trim().slice(0, 120) if subj else ""
    tone = postTone
    @arrow
    def _cbxvd7_17():
        postTimer = None
        if ((not me) or (activeCode != code)) or (not canModerate(code)):
            return
        try:
            resetMentionComposer()
        except Exception as e:
            pass
        ok = deliverChatBody(body, {"subject": subject, "tone": tone})
        if not ok:
            try:
                queueMessage(code, body, buildMentionsForSend(body), {"subject": subject, "tone": tone})
                showLocalNotice("Scheduled post queued — sends when live!")
            except Exception as e:
                pass
    postTimer = setTimeout(_cbxvd7_17, mins * 60000)
    saveDraft()
    minimizePostModal()
    showLocalNotice(("Scheduled! Publishing in " + mins) + " min!")
    uiSound("send")
    return False
def updatePublishState():
    try:
        const ta = dockEl("post-body")
        const btn = dockEl("post-publish-btn")
        if (not ta) or (not btn):
            return
        saveDraft()
        const ready = not (not ta.value.trim())
        btn.disabled = not ready
        btn.classList.toggle("ready", ready)
    except Exception as e:
        pass
def wrapPost(open, close):
    ta = dockEl("post-body")
    if not ta:
        return False
    s = ta.selectionStart if ((typeof(ta.selectionStart)) == "number") else ta.value.length
    e = ta.selectionEnd if ((typeof(ta.selectionEnd)) == "number") else ta.value.length
    sel = ta.value.slice(s, e) or "text"
    ta.value = (((ta.value.slice(0, s) + open) + sel) + close) + ta.value.slice(e)
    ta.focus()
    try:
        ta.setSelectionRange(s + open.length, (s + open.length) + sel.length)
    except Exception as err:
        pass
    updatePostPreview()
    uiSound("click")
    return False
def insertPostBlock(block):
    ta = dockEl("post-body")
    if not ta:
        return False
    cur = ta.value.trim()
    ta.value = ((cur + "\n") if cur else "") + block
    ta.focus()
    updatePostPreview()
    uiSound("click")
    return False
def updatePostPreview():
    try:
        updatePublishState()
    except Exception as e:
        pass
    try:
        const ta = dockEl("post-body")
        const prev = dockEl("post-preview")
        if (not ta) or (not prev):
            return
        const raw = ta.value.trim()
        if not raw:
            prev.innerHTML = "<span class=\"modal-note\">Nothing yet — type above and watch it glow!</span>"
            return
        let html = ""
        try:
            html = kdRender(raw) if ((typeof(kdRender)) == "function") else esc(raw)
        except Exception as e:
            html = esc(raw)
        prev.innerHTML = html
    except Exception as e:
        pass
def publishPost():
    ta = dockEl("post-body")
    subj = dockEl("post-subject")
    body = ta.value.trim() if ta else ""
    subject = subj.value.trim().slice(0, 120) if subj else ""
    if not body:
        alert("Write something first!")
        uiSound("error")
        return False
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    try:
        clearTimeout(postTimer)
        postTimer = None
    except Exception as e:
        pass
    dock = dockEl("post-dock")
    if dock:
        dock.style.display = "none"
    syncPostFab()
    try:
        resetMentionComposer()
    except Exception as e:
        pass
    if (not mesh.connected) and activeCode:
        queueMessage(activeCode, body, buildMentionsForSend(body), {"subject": subject, "tone": postTone})
        try:
            reconnectNow()
        except Exception as e:
            pass
        showLocalNotice(("Offline! Queued — sends automatically when live! (" + outboxCount(activeCode)) + " queued!)")
        uiSound("click")
        if ta:
            ta.value = ""
        if subj:
            subj.value = ""
        setPostTone("white")
        clearDraft()
        updatePostPreview()
        return False
    ok = deliverChatBody(body, {"subject": subject, "tone": postTone})
    if ok:
        if ta:
            ta.value = ""
        if subj:
            subj.value = ""
        setPostTone("white")
        clearDraft()
        updatePostPreview()
    return False
def createSpace():
    name = document.getElementById("new-space-name").value.trim().slice(0, 40)
    if name.length < 2:
        alert("Name your Space (2+ chars)!")
        uiSound("error")
        return
    description = document.getElementById("new-space-desc").value.trim().slice(0, 200)
    code = newCode()
    spaces.push({"code": code, "name": name, "description": description, "mine": True, "owner": me.clientId, "ownerName": me.name})
    saveSpaces()
    publishDir(code, name, description)
    closeModals()
    renderSpaces()
    openSpace(code)
# ---------- Invites (click the Invite link -> invite page -> click to join!) ----------
def inviteUrl(code):
    try:
        const u = new URL("invite.html", location.href)
        u.searchParams.set("code", code)
        return u.toString()
    except Exception as e:
        return "invite.html?code=" + encodeURIComponent(code)
def getInviteCodeFromUrl():
    try:
        const q = new URLSearchParams(location.search)
        const c = String(((q.get("code") or q.get("invite")) or q.get("space")) or "").trim().toUpperCase().replace(regex("[^A-Z0-9]", "g"), "")
        if c.length >= 4:
            return c
    except Exception as e:
        pass
    try:
        const h = String(location.hash or "").replace(regex("^#", ""), "").replace(regex("^code=", "i"), "").trim().toUpperCase().replace(regex("[^A-Z0-9]", "g"), "")
        if h.length >= 4:
            return h
    except Exception as e:
        pass
    return ""
def clearInviteCodeFromUrl():
    try:
        const u = new URL(location.href)
        u.searchParams.delete("code")
        u.searchParams.delete("invite")
        u.searchParams.delete("space")
        u.hash = ""
        history.replaceState(None, "", u.toString())
    except Exception as e:
        pass
def joinSpace():
    code = document.getElementById("join-code").value.trim().toUpperCase().replace(regex("[^A-Z0-9]", "g"), "")
    joinSpaceByCode(code)
# A WebRTC peer handed over its recent history: merge what we missed!
def mergeSyncedHistory(code, items):
    if not spaces.some(lambda s: s.code == code):
        return
    hist = loadHist(code)
    have = new Set(hist.map(lambda m: m.id))
    added = 0
    for it in items:
        if ((((not it) or ((typeof(it.id)) != "string")) or have.has(it.id)) or ((typeof(it.body)) != "string")) or ((typeof(it.from)) != "string"):
            continue
        if (((not it.body) or (not it.from)) or (it.kind == "sys")) or (it.kind == "warn"):
            continue
        # system notes + private warnings stay with their owner!
        const clean = {"id": it.id.slice(0, 64), "from": it.from.slice(0, 64), "name": String(it.name or "?").slice(0, 24), "body": it.body.slice(0, 2000), "subject": String(it.subject or "").slice(0, 120), "tone": cleanTone(it.tone), "at": Number(it.at) or Date.now(), "mentions": it.mentions.slice(0, 20) if Array.isArray(it.mentions) else []}
        if blockedMessage(code, Object.assign({"file": it.file}, clean)):
            continue
        if ((it.kind == "file") and it.file) and ((typeof(it.file)) == "object"):
            const f = it.file
            clean.kind = "file"
            clean.file = {"name": String(f.name or "file").slice(0, 120), "size": f.size, "type": String(f.type or "").slice(0, 80)}
            if (((typeof(f.data)) == "string") and f.data.startsWith("data:")) and (f.data.length <= MAX_FILE_DATA_CHARS):
                clean.file.data = f.data
            else:
                clean.file.expired = True
        hist.push(clean)
        have.add(clean.id)
        added += 1
    if not added:
        return
    hist.sort(lambda a, b: (a.at or 0) - (b.at or 0))
    saveHist(code, hist)
    if code == activeCode:
        renderHistory()
def joinSpaceByCode(rawCode):
    code = String(rawCode or "").trim().toUpperCase().replace(regex("[^A-Z0-9]", "g"), "")
    if code.length < 4:
        alert("That code looks too short!")
        uiSound("error")
        return False
    if isBanned(code):
        alert("You are banned from this Space! Ask the owner for /unban!")
        uiSound("error")
        return False
    if not spaces.some(lambda s: s.code == code):
        spaces.push({"code": code, "name": code, "description": "Resolving…", "mine": False})
        saveSpaces()
    closeModals()
    renderSpaces()
    openSpace(code)
    # Ask the network who lives here!
    mesh.subscribe((ROOT + "/dir/") + code)
    return True
def consumePendingInvite():
    code = getInviteCodeFromUrl()
    if not code:
        return
    if isBanned(code):
        alert("You are banned from this Space!")
        clearInviteCodeFromUrl()
        return
    if joinSpaceByCode(code):
        clearInviteCodeFromUrl()
    else:
        try:
            document.getElementById("join-code").value = code
            openJoinModal()
        except Exception as e:
            pass
def publishDir(code, name, description):
    if (not mesh.connected) or (not me):
        return
    mesh.publish((ROOT + "/dir/") + code, JSON.stringify({"name": name, "description": description, "at": Date.now(), "owner": me.clientId, "ownerName": me.name}), True)
# ---------- Chat ----------
def topicMsg(code):
    return f"{ROOT}/msg/{code}"
def topicDir(code):
    return f"{ROOT}/dir/{code}"
def topicPresence(code, id):
    return f"{ROOT}/presence/{code}/{id}"
def spaceMsgTopics():
    return spaces.map(lambda s: topicMsg(s.code))
def subscribeAllSpaceMsgs():
    try:
        const topics = spaceMsgTopics()
        if topics.length:
            mesh.subscribe(topics)
    except Exception as e:
        pass
def openSpace(code):
    if isBanned(code):
        alert("You are banned from this Space!")
        uiSound("error")
        return
    uiSound("open")
    leaveView(False)
    activeCode = code
    members = new Map()
    seenIds = new Set()
    clearMentionBadge(code)
    resetMentionComposer()
    renderSpaces()
    space = spaces.find(lambda s: s.code == code) or {"code": code, "name": code, "description": ""}
    document.getElementById("empty-chat").style.display = "none"
    document.getElementById("chat-view").style.display = "flex"
    document.getElementById("chat-name").innerText = "# " + space.name
    updateMeta()
    invite = document.getElementById("invite-code")
    invite.innerText = "Invite: " + code
    invite.title = "Copy invite link! Share it, friends click Join on the invite page!"
    @arrow
    def _cbxvd7_18():
        link = inviteUrl(code)
        try:
            if navigator.clipboard:
                @arrow
                def _cbxvd7_19():
                    pass
                navigator.clipboard.writeText(link).catch(_cbxvd7_19)
        except Exception as e:
            pass
        invite.innerText = "Copied!"
        @arrow
        def _cbxvd7_20():
            invite.innerText = "Invite: " + code
        setTimeout(_cbxvd7_20, 1200)
    invite.onclick = _cbxvd7_18
    renderHistory()
    subscribeAllSpaceMsgs()
    mesh.subscribe([topicDir(code), ((ROOT + "/presence/") + code) + "/+"])
    heartbeat()
    refreshComposer()
    # Blind joins show "Resolving…" until the retained directory lands!
    # The global nudger keeps re-asking while it stays unresolved!
    nudgeUnresolvedDir()
    watchResolving(code)
def leaveView(clearActive=True):
    if (mesh.connected and activeCode) and me:
        try:
            mesh.publish(topicPresence(activeCode, me.clientId), JSON.stringify({"online": False}), True)
            mesh.unsubscribe([topicMsg(activeCode), topicDir(activeCode), ((ROOT + "/presence/") + activeCode) + "/+"])
        except Exception as e:
            pass
    if clearActive:
        activeCode = None
        renderSpaces()
        document.getElementById("empty-chat").style.display = "block"
        document.getElementById("chat-view").style.display = "none"
def isUnresolved(code):
    s = spaces.find(lambda x: x.code == code)
    return not (not ((s and (not s.mine)) and (s.name == s.code)))
def updateMeta():
    online = [*members.values()].filter(lambda m: m.online).length
    space = spaces.find(lambda s: s.code == activeCode)
    js(r"""const names = [...members.entries()].filter(([, m]) => m.online).map(([id, m]) => m.name + (isSenderOwner(activeCode, id) ? ' 👑' : isAdminId(activeCode, id) ? ' 🛡' : '')).slice(0, 12).join(', ');""")
    declare names
    metaEl = document.getElementById("chat-meta")
    if (space and (space.name == space.code)) and (not space.mine):
        const live = relaysConnected().length
        const total = relays.length or BROKERS.length
        if not mesh.connected:
            metaEl.innerText = ("Still resolving… No relays yet! Wi-Fi may block chat ports! Click to retry! · " + online) + " online!"
        else:
            metaEl.innerText = ((((("Still resolving… Waiting for host! (" + live) + "/") + total) + " relays)! Click to retry! · ") + online) + " online!"
        metaEl.style.cursor = "pointer"
        metaEl.title = "Retry resolving this Space!"
        metaEl.onclick = lambda: retryResolving()
    else:
        metaEl.innerText = ((space and space.description) or "No description!") + f" · {online} online!"
        metaEl.style.cursor = ""
        metaEl.title = ""
        metaEl.onclick = None
    bar = document.getElementById("members-bar")
    if names:
        bar.style.display = "flex"
        bar.innerHTML = ((ONLINE_SVG + "<span>") + esc(names)) + "</span>"
        try:
            bar.title = ("My relays: " + myRelayHosts().join(", ")) + "!"
        except Exception as e:
            pass
    else:
        bar.style.display = "none"
    try:
        if isMentionMenuOpen():
            refreshMentionMenu()
    except Exception as e:
        pass
def histKey(code):
    return "antimony_hist_" + code
def loadHist(code):
    h = storeGet(histKey(code), [])
    return h if Array.isArray(h) else []
def saveHist(code, list):
    trimmed = list.slice(-HIST_MAX)
    trimFilePayloads(trimmed)
    if trySaveHist(code, trimmed):
        return
    # Storage quota hit (huge file payloads!): drop ALL file contents, retry!
    for m in trimmed:
        if ((m and (m.kind == "file")) and m.file) and m.file.data:
            m.file = {"name": m.file.name, "size": m.file.size, "type": m.file.type, "expired": True}
    if trySaveHist(code, trimmed):
        return
    # Still failing: keep last text messages only!
    trySaveHist(code, trimmed.filter(lambda m: not (m and (m.kind == "file"))).slice(-30))
def trySaveHist(code, list):
    try:
        localStorage.setItem(histKey(code), JSON.stringify(list))
        return True
    except Exception as e:
        return False
def trimFilePayloads(trimmed):
    # File contents are heavy: keep only the newest few, older ones stay as stubs!
    kept = 0
    cfor let i = trimmed.length - 1; i >= 0; i -= 1:
        const m = trimmed[i]
        if ((m and (m.kind == "file")) and m.file) and m.file.data:
            kept += 1
            if kept > KEPT_FILE_PAYLOADS:
                m.file = {"name": m.file.name, "size": m.file.size, "type": m.file.type, "expired": True}
def fmtSize(n):
    n = Math.max(0, parseInt(n, 10) or 0)
    if n < 1024:
        return n + " B"
    if n < (1024 * 1024):
        return (n / 1024).toFixed(1 if (n < 10240) else 0) + " KB"
    return (n / 1048576).toFixed(1) + " MB"
def renderFileCard(m):
    f = effectiveFile(m)
    card = document.createElement("div")
    card.className = "file-card"
    hasData = not (not (((f.data and (not f.expired)) and ((typeof(f.data)) == "string")) and f.data.startsWith("data:")))
    if hasData and regex("^data:image\\/", "").test(f.data):
        const thumb = document.createElement("img")
        thumb.className = "file-thumb"
        thumb.src = f.data
        thumb.alt = String(f.name or "image")
        card.appendChild(thumb)
    info = document.createElement("div")
    info.className = "file-info"
    nm = document.createElement("div")
    nm.className = "file-name"
    nm.textContent = String(f.name or "file")
    info.appendChild(nm)
    sz = document.createElement("div")
    sz.className = "file-size"
    sz.textContent = fmtSize(f.size) + ((" · " + String(f.type).slice(0, 80)) if f.type else "")
    info.appendChild(sz)
    card.appendChild(info)
    if hasData:
        const a = document.createElement("a")
        a.className = "file-dl"
        a.href = f.data
        a.download = String(f.name or "download")
        a.textContent = "Download!"
        a.title = ("Download " + String(f.name or "file")) + "!"
        card.appendChild(a)
    else:
        const exp = document.createElement("div")
        exp.className = "file-expired"
        exp.textContent = "No longer stored here — ask the sender to resend!"
        card.appendChild(exp)
    return card
def genMsgId():
    return Date.now().toString(36) + Math.random().toString(36).slice(2, 10)
def shareFile(el):
    f = (el and el.files) and el.files[0]
    if el:
        el.value = ""
    if not f:
        return False
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    if ((not me) or (not activeCode)) or (not mesh.connected):
        alert("Join a Space and wait for Live first!")
        uiSound("error")
        return False
    if (f.size > MAX_FILE_BYTES) or (f.size <= 0):
        alert("That file is too big! Keep it under 8 MB!" if (f.size > MAX_FILE_BYTES) else "That file looks empty!")
        uiSound("error")
        return False
    code = activeCode
    reader = new FileReader()
    @arrow
    def _cbxvd7_21():
        dataUrl = String(reader.result or "")
        if not dataUrl.startsWith("data:"):
            alert("Could not package that file!")
            uiSound("error")
            return
        if (not me) or (activeCode != code):
            alert("You switched Spaces — pick the file again!")
            uiSound("error")
            return
        deliverFile({"name": String(f.name).slice(0, 120), "type": String(f.type or "").slice(0, 80), "size": f.size, "dataUrl": dataUrl}, code)
    reader.onload = _cbxvd7_21
    @arrow
    def _cbxvd7_22():
        alert("Could not read that file!")
        uiSound("error")
    reader.onerror = _cbxvd7_22
    try:
        reader.readAsDataURL(f)
    except Exception as e:
        alert("Could not read that file!")
        uiSound("error")
    return False
def shareFolder(el):
    files = [*el.files] if (el and el.files) else []
    if el:
        el.value = ""
    if not files.length:
        return False
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    if ((not me) or (not activeCode)) or (not mesh.connected):
        alert("Join a Space and wait for Live first!")
        uiSound("error")
        return False
    if files.length > MAX_ZIP_FILES:
        alert(("That folder has too many files! Keep it under " + MAX_ZIP_FILES) + "!")
        uiSound("error")
        return False
    total = 0
    for f in files:
        total += f.size or 0
    if (total > MAX_FILE_BYTES) or (total <= 0):
        alert("That folder is too big! Keep it under 8 MB!" if (total > MAX_FILE_BYTES) else "That folder looks empty!")
        uiSound("error")
        return False
    code = activeCode
    uiSound("open")
    @arrow
    def _cbxvd7_23(items):
        if (not me) or (activeCode != code):
            alert("You switched Spaces — pick the folder again!")
            uiSound("error")
            return
        entries = []
        js(r"""for (const { f, buf } of items) {
                const p = cleanZipPath(f.webkitRelativePath || f.name);
                if (!p) continue;
                entries.push({ path: p, data: new Uint8Array(buf), time: f.lastModified });
            }""")
        if not entries.length:
            alert("That folder is empty!")
            uiSound("error")
            return
        let zip
        try:
            zip = buildStoredZip(entries)
        except Exception as e:
            alert("Could not zip that folder!")
            uiSound("error")
            return
        root = String(((files[0].webkitRelativePath or files[0].name) or "folder").split("/")[0] or "folder").slice(0, 80)
        deliverFile({"name": root + ".zip", "type": "application/zip", "size": zip.length, "dataUrl": "data:application/zip;base64," + b64encodeBytes(zip)}, code)
    @arrow
    def _cbxvd7_24():
        alert("Could not read that folder!")
        uiSound("error")
    Promise.all(files.map(lambda f: f.arrayBuffer().then(lambda buf: {"f": f, "buf": buf}))).then(_cbxvd7_23).catch(_cbxvd7_24)
    return False
def singleFileLimit():
    # Respect the TRAFFIC relay: EMQX drops packets over ~1 MB!
    try:
        const p = preferredRelay()
        if not p:
            return 512 * 1024
        if regex("emqx\\.io", "i").test(p.url or ""):
            return 512 * 1024
        return MAX_SINGLE_BYTES
    except Exception as e:
        return 512 * 1024
def deliverFile(p, code):
    if ((not me) or (not mesh.connected)) or (activeCode != code):
        alert("Join a Space and wait for Live first!")
        uiSound("error")
        return False
    try:
        bumpAttachCount()
    except Exception as e:
        pass
    if (p.size <= singleFileLimit()) and (p.dataUrl.length <= MAX_FILE_DATA_CHARS):
        const msg = {"v": 1, "id": genMsgId(), "from": me.clientId, "name": me.name, "body": ((("📎 " + p.name) + " (") + fmtSize(p.size)) + ")", "kind": "file", "file": {"name": p.name, "size": p.size, "type": p.type, "data": p.dataUrl}, "at": Date.now()}
        seenIds.add(msg.id)
        try:
            mesh.publish(topicMsg(code), JSON.stringify(msg), False)
        except Exception as e:
            alert("Send failed!")
            uiSound("error")
            return False
        if code == activeCode:
            showMessage(msg, True)
        uiSound("send")
        const hist = loadHist(code)
        hist.push({"id": msg.id, "from": msg.from, "name": msg.name, "body": msg.body, "at": msg.at, "kind": "file", "file": msg.file})
        saveHist(code, hist)
        return True
    return startChunkedTransfer(p, code)
# ---------- Chunked big-file transfers (progress + retries, all over MQTT!) ----------
fileTransfers = new Map()
# msgId -> transfer (both directions)!
transferByTid = new Map()
# transferId -> transfer!
orphanChunks = new Map()
# transferId -> {at, map} chunks before file-start!
sentChunkCache = new Map()
# transferId -> {chunks} kept briefly for retries!
fileBlobs = new Map()
# msgId -> dataUrl of completed downloads!
fileBlobBytes = 0
def stashFileBlob(msgId, dataUrl):
    try:
        if fileBlobs.has(msgId):
            fileBlobBytes -= (fileBlobs.get(msgId) or "").length
            fileBlobs.delete(msgId)
        fileBlobs.set(msgId, dataUrl)
        fileBlobBytes += dataUrl.length
        while (fileBlobBytes > MAX_BLOB_BYTES) and (fileBlobs.size > 1):
            const oldest = fileBlobs.keys().next().value
            if oldest == msgId:
                break
            fileBlobBytes -= (fileBlobs.get(oldest) or "").length
            fileBlobs.delete(oldest)
    except Exception as e:
        pass
def pruneTransferMaps():
    if transferByTid.size <= 120:
        return
    for tid, t in transferByTid:
        if (t.done or t.failed) and (transferByTid.size > 120):
            transferByTid.delete(tid)
def startChunkedTransfer(p, code):
    comma = p.dataUrl.indexOf(",")
    raw = p.dataUrl.slice(comma + 1) if (comma >= 0) else ""
    if not raw:
        alert("Could not package that file!")
        uiSound("error")
        return False
    chunks = []
    cfor let i = 0; i < raw.length; i += CHUNK_RAW:
        chunks.push(raw.slice(i, i + CHUNK_RAW))
    if (not chunks.length) or (chunks.length > 400):
        alert("That file is too big! Keep it under 8 MB!")
        uiSound("error")
        return False
    try:
        bumpAttachCount()
    except Exception as e:
        pass
    transferId = genMsgId()
    msg = {"v": 1, "id": genMsgId(), "from": me.clientId, "name": me.name, "body": ((("📎 " + p.name) + " (") + fmtSize(p.size)) + ") — streaming…", "kind": "file", "mentions": [], "file": {"name": p.name, "size": p.size, "type": p.type, "transferId": transferId, "chunks": chunks.length, "chunked": True}, "at": Date.now()}
    t = {"msgId": msg.id, "code": code, "transferId": transferId, "name": p.name, "size": p.size, "type": p.type, "total": chunks.length, "chunks": chunks, "sent": 0, "received": None, "count": 0, "isSender": True, "fromId": me.clientId, "done": False, "failed": False, "retries": 0, "lastActivity": Date.now(), "sendTimer": None, "retryTimer": None, "msg": msg}
    fileTransfers.set(msg.id, t)
    transferByTid.set(transferId, t)
    pruneTransferMaps()
    seenIds.add(msg.id)
    try:
        mesh.publish(topicMsg(code), JSON.stringify(msg), False)
    except Exception as e:
        fileTransfers.delete(msg.id)
        transferByTid.delete(transferId)
        alert("Send failed!")
        uiSound("error")
        return False
    if code == activeCode:
        showMessage(msg, True)
    uiSound("send")
    hist = loadHist(code)
    hist.push({"id": msg.id, "from": msg.from, "name": msg.name, "body": msg.body, "at": msg.at, "mentions": [], "kind": "file", "file": {"name": p.name, "size": p.size, "type": p.type, "transferId": transferId, "chunks": chunks.length, "chunked": True}})
    saveHist(code, hist)
    stashFileBlob(msg.id, p.dataUrl)
    pumpSendQueue(t)
    return True
def pumpSendQueue(t):
    if t.sendTimer:
        return
    @arrow
    def _cbxvd7_25():
        try:
            if not mesh.connected:
                return
            if not spaces.some(lambda s: s.code == t.code):
                clearInterval(t.sendTimer)
                t.sendTimer = None
                t.failed = True
                refreshFileSlot(t.msgId)
                uiSound("error")
                return
            let n = 0
            while (n < CHUNK_PER_TICK) and (t.sent < t.total):
                const i = t.sent
                mesh.publish(topicMsg(t.code), JSON.stringify({"v": 1, "id": (t.transferId + ":") + i, "from": me.clientId, "name": me.name, "kind": "file-chunk", "chunk": {"t": t.transferId, "i": i, "d": t.chunks[i]}}), False)
                t.sent += 1
                n += 1
            t.lastActivity = Date.now()
            refreshFileSlot(t.msgId)
            if t.sent >= t.total:
                clearInterval(t.sendTimer)
                t.sendTimer = None
                t.done = True
                sentChunkCache.set(t.transferId, {"chunks": t.chunks, "at": Date.now()})
                if sentChunkCache.size > 5:
                    sentChunkCache.delete(sentChunkCache.keys().next().value)
                @arrow
                def _cbxvd7_26():
                    sentChunkCache.delete(t.transferId)
                setTimeout(_cbxvd7_26, SEND_CACHE_MS)
                t.chunks = None
                refreshFileSlot(t.msgId)
                uiSound("success")
        except Exception as e:
            clearInterval(t.sendTimer)
            t.sendTimer = None
            t.failed = True
            refreshFileSlot(t.msgId)
            uiSound("error")
    t.sendTimer = setInterval(_cbxvd7_25, PUMP_MS)
def registerIncomingTransfer(code, m):
    f = m.file or {}
    if fileTransfers.has(m.id):
        return
    total = parseInt(f.chunks, 10) or 0
    size = Math.max(0, parseInt(f.size, 10) or 0)
    tid = String(f.transferId or "")
    if (((not tid) or (total < 1)) or (total > 400)) or (size > MAX_FILE_BYTES):
        m.file = {"name": f.name, "size": f.size, "type": f.type, "expired": True}
        return
    t = {"msgId": m.id, "code": code, "transferId": tid, "name": String(f.name or "file").slice(0, 120), "size": size, "type": String(f.type or "").slice(0, 80), "total": total, "chunks": None, "sent": 0, "received": new Array(total).fill(None), "count": 0, "isSender": False, "fromId": m.from, "done": False, "failed": False, "retries": 0, "lastActivity": Date.now(), "sendTimer": None, "retryTimer": None, "msg": m}
    fileTransfers.set(m.id, t)
    transferByTid.set(tid, t)
    pruneTransferMaps()
    orph = orphanChunks.get(tid)
    if orph:
        try:
            for i, d in orph.map:
                if (((i >= 0) and (i < total)) and ((typeof(d)) == "string")) and (not t.received[i]):
                    t.received[i] = d
                    t.count += 1
        except Exception as e:
            pass
        orphanChunks.delete(tid)
    if t.count >= t.total:
        completeTransfer(t)
    else:
        scheduleRetryCheck(t)
def onFileChunk(code, m):
    c = m.chunk if (m.chunk and ((typeof(m.chunk)) == "object")) else None
    if (not c) or ((typeof(c.d)) != "string"):
        return
    tid = String(c.t or "").slice(0, 64)
    idx = parseInt(c.i, 10)
    if (not tid) or (not (idx >= 0)):
        return
    if me and (m.from == me.clientId):
        return
    t = transferByTid.get(tid)
    if not t:
        let o = orphanChunks.get(tid)
        if not o:
            if orphanChunks.size > 20:
                orphanChunks.delete(orphanChunks.keys().next().value)
            o = {"at": Date.now(), "map": new Map()}
            orphanChunks.set(tid, o)
        if idx < 2000:
            o.map.set(idx, c.d)
        return
    if (((t.done or t.failed) or t.isSender) or (t.code != code)) or (m.from != t.fromId):
        return
    if (idx >= t.total) or t.received[idx]:
        return
    t.received[idx] = c.d
    t.count += 1
    t.lastActivity = Date.now()
    refreshFileSlot(t.msgId)
    if t.count >= t.total:
        completeTransfer(t)
def onFileRetry(code, m):
    r = m.retry if (m.retry and ((typeof(m.retry)) == "object")) else None
    if not r:
        return
    cache = sentChunkCache.get(String(r.t or ""))
    if ((not cache) or (not mesh.connected)) or (not me):
        return
    missing = (r.missing if Array.isArray(r.missing) else []).filter(lambda i: (Number.isInteger(i) and (i >= 0)) and (i < cache.chunks.length)).slice(0, 500)
    for i in missing:
        try:
            mesh.publish(topicMsg(code), JSON.stringify({"v": 1, "id": (r.t + ":") + i, "from": me.clientId, "name": me.name, "kind": "file-chunk", "chunk": {"t": r.t, "i": i, "d": cache.chunks[i]}}), False)
        except Exception as e:
            break
def scheduleRetryCheck(t):
    try:
        clearTimeout(t.retryTimer)
    except Exception as e:
        pass
    t.retryTimer = setTimeout(lambda: checkTransfer(t), RETRY_WAIT_MS)
def checkTransfer(t):
    if ((not t) or t.done) or t.failed:
        return
    missing = []
    cfor let i = 0; i < t.total; i += 1:
        if not t.received[i]:
            missing.push(i)
    if not missing.length:
        return
    if t.retries >= MAX_RETRIES:
        t.failed = True
        transferByTid.delete(t.transferId)
        refreshFileSlot(t.msgId)
        uiSound("error")
        return
    t.retries += 1
    try:
        if mesh.connected and me:
            mesh.publish(topicMsg(t.code), JSON.stringify({"v": 1, "id": "r" + genMsgId(), "from": me.clientId, "name": me.name, "kind": "file-retry", "retry": {"t": t.transferId, "missing": missing.slice(0, 500)}}), False)
    except Exception as e:
        pass
    scheduleRetryCheck(t)
def completeTransfer(t):
    if t.done:
        return
    try:
        stashFileBlob(t.msgId, (("data:" + (t.type or "application/octet-stream")) + ";base64,") + t.received.join(""))
    except Exception as e:
        t.failed = True
        refreshFileSlot(t.msgId)
        return
    t.done = True
    t.received = None
    t.lastActivity = Date.now()
    try:
        clearTimeout(t.retryTimer)
    except Exception as e:
        pass
    transferByTid.delete(t.transferId)
    pruneTransferMaps()
    refreshFileSlot(t.msgId)
    uiSound("success")
def effectiveFile(m):
    base = (m and m.file) or {}
    try:
        if (m and m.id) and fileBlobs.has(m.id):
            const d = fileBlobs.get(m.id)
            fileBlobs.delete(m.id)
            fileBlobs.set(m.id, d)
            return {"name": base.name, "size": base.size, "type": base.type, "data": d}
    except Exception as e:
        pass
    return base
def buildFileContent(m):
    t = (m and m.id) and fileTransfers.get(m.id)
    if (t and (not t.done)) and (not t.failed):
        return buildFileProgress(t)
    if t and t.failed:
        return buildFileProgress(t)
    return renderFileCard(m)
def buildFileProgress(t):
    card = document.createElement("div")
    card.className = "file-card file-progress"
    info = document.createElement("div")
    info.className = "file-info"
    nm = document.createElement("div")
    nm.className = "file-name"
    nm.textContent = String(t.name or "file")
    info.appendChild(nm)
    pct = Math.round(((t.sent if t.isSender else t.count) / t.total) * 100) if (t.total > 0) else 0
    label = document.createElement("div")
    label.className = "file-progress-label"
    label.textContent = "Transfer failed — ask the sender to resend!" if t.failed else ((("Sending… " if t.isSender else "Receiving… ") + pct) + "%")
    info.appendChild(label)
    track = document.createElement("div")
    track.className = "file-progress-track"
    fill = document.createElement("div")
    fill.className = "file-progress-fill" + (" failed" if t.failed else "")
    fill.style.width = (100 if t.failed else pct) + "%"
    track.appendChild(fill)
    info.appendChild(track)
    card.appendChild(info)
    return card
def refreshFileSlot(msgId):
    try:
        const t = fileTransfers.get(msgId)
        if (not t) or (not t.msg):
            return
        const box = document.getElementById("messages")
        if not box:
            return
        const slot = box.querySelector(("[data-fslot=\"" + msgId) + "\"]")
        if not slot:
            return
        const nearBottom = ((box.scrollHeight - box.scrollTop) - box.clientHeight) < 120
        slot.replaceChildren(buildFileContent(t.msg))
        if nearBottom:
            box.scrollTop = box.scrollHeight
    except Exception as e:
        pass
# ---------- Tiny stored (uncompressed) ZIP writer for folder uploads! ----------
@arrow
def _cbxvd7_27():
    tab = new Uint32Array(256)
    cfor let n = 0; n < 256; n += 1:
        let c = n
        cfor let k = 0; k < 8; k += 1:
            js(r"""c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);""")
        js(r"""tab[n] = c >>> 0;""")
    return tab
_zipCrcTable = _cbxvd7_27()
def zipCrc32(bytes):
    c = 0xFFFFFFFF
    cfor let i = 0; i < bytes.length; i += 1:
        js(r"""c = _zipCrcTable[(c ^ bytes[i]) & 0xFF] ^ (c >>> 8);""")
    js(r"""return (c ^ 0xFFFFFFFF) >>> 0;""")
def cleanZipPath(p):
    return String(p or "").split("/").filter(lambda seg: (seg and (seg != ".")) and (seg != "..")).join("/").slice(0, 500)
def b64encodeBytes(bytes):
    s = ""
    STEP = 0x8000
    cfor let i = 0; i < bytes.length; i += STEP:
        s += String.fromCharCode.apply(None, bytes.subarray(i, i + STEP))
    return btoa(s)
def buildStoredZip(entries):
    enc = new TextEncoder()
    @arrow
    def _cbxvd7_28(v):
        b = new Uint8Array(2)
        new DataView(b.buffer).setUint16(0, v, True)
        return b
    w16 = _cbxvd7_28
    @arrow
    def _cbxvd7_29(v):
        b = new Uint8Array(4)
        js(r"""new DataView(b.buffer).setUint32(0, v >>> 0, true);""")
        return b
    w32 = _cbxvd7_29
    locals = []
    centrals = []
    offset = 0
    for e in entries:
        const nameB = enc.encode(e.path)
        const data = e.data
        const crc = zipCrc32(data)
        const d = new Date(e.time or Date.now())
        const time = (((d.getHours() << 11) | (d.getMinutes() << 5)) | (d.getSeconds() >> 1)) & 0xFFFF
        const date = ((((d.getFullYear() - 1980) << 9) | ((d.getMonth() + 1) << 5)) | d.getDate()) & 0xFFFF
        const lh = [w32(0x04034b50), w16(20), w16(0x0800), w16(0), w16(time), w16(date), w32(crc), w32(data.length), w32(data.length), w16(nameB.length), w16(0), nameB, data]
        const lhSize = lh.reduce(lambda n, p: n + p.length, 0)
        locals.push(*lh)
        centrals.push([w32(0x02014b50), w16(20), w16(20), w16(0x0800), w16(0), w16(time), w16(date), w32(crc), w32(data.length), w32(data.length), w16(nameB.length), w16(0), w16(0), w16(0), w16(0), w32(0), w32(offset), nameB])
        offset += lhSize
    centralParts = []
    for parts in centrals:
        centralParts.push(*parts)
    cdSize = centralParts.reduce(lambda n, p: n + p.length, 0)
    end = [w32(0x06054b50), w16(0), w16(0), w16(centrals.length), w16(centrals.length), w32(cdSize), w32(offset), w16(0)]
    all = [*locals, *centralParts, *end]
    total = all.reduce(lambda n, p: n + p.length, 0)
    out = new Uint8Array(total)
    o = 0
    for p in all:
        out.set(p, o)
        o += p.length
    return out
def renderHistory():
    box = document.getElementById("messages")
    box.innerHTML = ""
    for m in loadHist(activeCode):
        box.appendChild(renderMessage(m))
    box.scrollTop = box.scrollHeight
    box.onscroll = None
    try:
        renumberMessages()
    except Exception as e:
        pass
# Number badges! Every history-backed bubble shows its position (top = 1),
# so /delete numbers match exactly what you see! Local-only notes stay blank!
def renumberMessages():
    try:
        const box = document.getElementById("messages")
        if not box:
            return
        let n = 0
        for el in box.children:
            try:
                if (not el.dataset) or (not el.dataset.mid):
                    continue
                n += 1
                let badge = None
                try:
                    badge = el.querySelector(":scope > .msg-num")
                except Exception as e:
                    badge = None
                if not badge:
                    badge = document.createElement("span")
                    badge.className = "msg-num"
                    el.prepend(badge)
                badge.textContent = "#" + n
                badge.title = ((("Message " + n) + "! Try /delete ") + n) + "!"
            except Exception as e:
                pass
    except Exception as e:
        pass
def fmtTime(ts):
    d = new Date(ts)
    now = new Date()
    sameDay = d.toDateString() == now.toDateString()
    hh = String(d.getHours()).padStart(2, "0")
    mm = String(d.getMinutes()).padStart(2, "0")
    return f"{hh}:{mm}" if sameDay else f"{d.getMonth() + 1}/{d.getDate()} {hh}:{mm}"
def kdBody(raw):
    text = String(raw ?? "")
    try:
        if (typeof(kdRender)) == "function":
            return kdRender(text)
    except Exception as e:
        pass
    return esc(text)
def renderMessage(m):
    div = document.createElement("div")
    try:
        if m and m.id:
            div.dataset.mid = String(m.id)
    except Exception as e:
        pass
    if m.kind == "sys":
        div.className = "msg sys"
        div.textContent = String((m.text or m.body) or "")
        return div
    if m.kind == "warn":
        div.className = "msg warn"
        const head = document.createElement("div")
        head.className = "warn-head"
        head.textContent = ("⚠️ Warning from " + (m.warnFrom or m.name)) + " — only you can see this!"
        const bodyEl = document.createElement("div")
        bodyEl.className = "warn-body"
        bodyEl.innerHTML = highlightMentionsInHtml(kdBody(m.body), m)
        div.appendChild(head)
        div.appendChild(bodyEl)
        return div
    div.className = "msg" + (" me" if (me and (m.from == me.clientId)) else "")
    if (m.tone and (m.tone != "white")) and ["teal", "amber", "crimson"].includes(m.tone):
        div.classList.add("tone-" + m.tone)
    if isMentioned(m):
        div.classList.add("mentions-me")
    div.innerHTML = f"<span class=\"who\">{esc(m.name)}</span>" + f"<span class=\"when\">{fmtTime(m.at)}</span>"
    if m.subject:
        div.innerHTML += f"<br><span class=\"post-subject\">{esc(String(m.subject).slice(0, 120))}</span>"
    if (m.kind == "file") and m.file:
        div.appendChild(document.createElement("br"))
        const slot = document.createElement("div")
        slot.className = "file-slot"
        try:
            slot.dataset.fslot = m.id or ""
        except Exception as e:
            pass
        slot.appendChild(buildFileContent(m))
        div.appendChild(slot)
    else:
        div.innerHTML += f"<br><span class=\"msg-body\">{highlightMentionsInHtml(kdBody(m.body), m)}</span>"
    return div
def showMessage(m, forceScroll):
    box = document.getElementById("messages")
    nearBottom = ((box.scrollHeight - box.scrollTop) - box.clientHeight) < 120
    box.appendChild(renderMessage(m))
    if forceScroll or nearBottom:
        box.scrollTop = box.scrollHeight
    try:
        renumberMessages()
    except Exception as e:
        pass
def onChatMessage(code, payload):
    m = None
    try:
        m = JSON.parse(payload)
    except Exception as e:
        return
    if (((not m) or (m.v != 1)) or (not m.id)) or (not m.from):
        return
    if m.kind == "file-chunk":
        onFileChunk(code, m)
        return
    if m.kind == "file-retry":
        onFileRetry(code, m)
        return
    if not m.body:
        return
    if seenIds.has(m.id):
        return
    seenIds.add(m.id)
    if seenIds.size > 500:
        seenIds = new Set([*seenIds].slice(-300))
    if m.kind == "mod":
        onModMessage(code, m)
        return
    m.body = String(m.body).slice(0, 2000)
    # Boards: only the owner and admins post (once we know who the owner is)!
    js(r"""{ const sp = spaces.find(x => x.code === code); if (sp && sp.owner && !isStaffId(code, m.from)) return; }""")
    if blockedMessage(code, m):
        return
    # a blocked word: it never shows up!
    if not Array.isArray(m.mentions):
        m.mentions = []
    if m.kind == "file":
        const f = m.file if (m.file and ((typeof(m.file)) == "object")) else None
        if not f:
            return
        if f.chunked:
            m.file = {"name": String(f.name or "file").slice(0, 120), "size": f.size, "type": String(f.type or "").slice(0, 80), "transferId": String(f.transferId or "").slice(0, 64), "chunks": parseInt(f.chunks, 10) or 0, "chunked": True}
        elif (((typeof(f.data)) != "string") or (not f.data.startsWith("data:"))) or (f.data.length > MAX_FILE_DATA_CHARS):
            m.file = {"name": String(f.name or "file").slice(0, 120), "size": f.size, "type": String(f.type or "").slice(0, 80), "expired": True}
        else:
            m.file = {"name": String(f.name or "file").slice(0, 120), "size": f.size, "type": String(f.type or "").slice(0, 80), "data": f.data}
    rememberUser(m.name, m.from)
    if ((((m.kind == "file") and m.file) and m.file.chunked) and me) and (m.from != me.clientId):
        registerIncomingTransfer(code, m)
    mentioned = isMentioned(m)
    viewing = code == activeCode
    bannedHere = isBanned(code)
    if viewing:
        showMessage(m)
        if (not me) or (m.from != me.clientId):
            uiSound("mention" if mentioned else "receive")
    elif mentioned and (not bannedHere):
        bumpMentionBadge(code)
        uiSound("mention")
    hist = loadHist(code)
    hist.push({"id": m.id, "from": m.from, "name": m.name, "body": m.body, "subject": String(m.subject or "").slice(0, 120), "tone": cleanTone(m.tone), "at": m.at, "mentions": m.mentions.slice(0, 20), "kind": m.kind, "file": m.file})
    saveHist(code, hist)
def onDirMessage(code, payload):
    d = None
    try:
        d = JSON.parse(payload)
    except Exception as e:
        return
    if (not d) or (not d.name):
        return
    s = spaces.find(lambda x: x.code == code)
    if s and (not s.mine):
        s.name = String(d.name).slice(0, 40)
        s.description = String(d.description or "").slice(0, 200)
        if d.owner:
            s.owner = String(d.owner).slice(0, 32)
            s.ownerName = String(d.ownerName or "").slice(0, 24)
        saveSpaces()
        replayPendingStaff(code)
        if code == activeCode:
            try:
                refreshComposer()
            except Exception as e:
                pass
        renderSpaces()
        if code == activeCode:
            document.getElementById("chat-name").innerText = "# " + s.name
            updateMeta()
            refreshComposer()
def onPresenceMessage(clientId, payload):
    p = None
    try:
        p = JSON.parse(payload)
    except Exception as e:
        return
    if not p:
        return
    peerRelays = p.relays.map(lambda r: String(r).slice(0, 40)).slice(0, 6) if Array.isArray(p.relays) else []
    if me and (clientId == me.clientId):
        if p.online == False:
            members.delete(clientId)
        else:
            members.set(clientId, {"name": String(p.name or "?").slice(0, 24), "at": p.at or Date.now(), "online": True, "relays": peerRelays})
        updateMeta()
        return
    if p.online == False:
        if members.has(clientId):
            uiSound("leave")
        members.delete(clientId)
    else:
        if not members.has(clientId):
            uiSound("join")
        members.set(clientId, {"name": String(p.name or "?").slice(0, 24), "at": p.at or Date.now(), "online": True, "relays": peerRelays})
        rememberUser(p.name, clientId)
    updateMeta()
def sweepPresence():
    now = Date.now()
    changed = False
    for id, m in members:
        if (now - m.at) > PRESENCE_TTL:
            members.delete(id)
            changed = True
    if changed:
        updateMeta()
def myRelayHosts():
    try:
        const p = preferredRelay()
        return [String(p.host).slice(0, 40)] if p else []
    except Exception as e:
        return []
def heartbeat():
    if ((not mesh.connected) or (not activeCode)) or (not me):
        return
    mesh.publish(topicPresence(activeCode, me.clientId), JSON.stringify({"v": 1, "id": genMsgId(), "name": me.name, "at": Date.now(), "online": True, "relays": myRelayHosts()}), True)
    try:
        flushOutbox()
    except Exception as e:
        pass
# Offline outbox! Messages typed with zero relays queue locally (persisted!)
# and flush in order on reconnect, so flaky Wi-Fi never eats a message!
OUTBOX_MAX = 20
def loadOutbox():
    o = storeGet("antimony_outbox", {})
    return o if ((o and ((typeof(o)) == "object")) and (not Array.isArray(o))) else {}
def saveOutbox(o):
    storeSet("antimony_outbox", o)
def outboxCount(code):
    try:
        const o = loadOutbox()
        return o[code].length if (o and Array.isArray(o[code])) else 0
    except Exception as e:
        return 0
def queueMessage(code, body, mentions, extra):
    o = loadOutbox()
    if not Array.isArray(o[code]):
        o[code] = []
    o[code].push({"body": String(body).slice(0, 2000), "mentions": (mentions or []).slice(0, 20), "subject": String(extra.subject).slice(0, 120) if (extra and extra.subject) else "", "tone": cleanTone(extra.tone) if (extra and extra.tone) else "white", "at": Date.now()})
    while o[code].length > OUTBOX_MAX:
        o[code].shift()
    saveOutbox(o)
def flushOutbox():
    if (not me) or (not mesh.connected):
        return False
    o = loadOutbox()
    codes = Object.keys(o)
    if not codes.length:
        return False
    sent = 0
    for code in codes:
        const list = o[code]
        if (not Array.isArray(list)) or (not list.length):
            del o[code]
            continue
        if isBanned(code) or (not spaces.some(lambda s: s.code == code)):
            del o[code]
            continue
        if not canModerate(code):
            del o[code]
            continue
        # viewers never publish!
        while list.length:
            const entry = list[0]
            const msg = {"v": 1, "id": genMsgId(), "from": me.clientId, "name": me.name, "body": String(entry.body).slice(0, 2000), "subject": String(entry.subject or "").slice(0, 120), "tone": cleanTone(entry.tone), "mentions": entry.mentions.slice(0, 20) if Array.isArray(entry.mentions) else [], "at": Date.now()}
            try:
                mesh.publish(topicMsg(code), JSON.stringify(msg), False)
            except Exception as e:
                break
            list.shift()
            seenIds.add(msg.id)
            if code == activeCode:
                showMessage(msg, True)
            uiSound("send")
            try:
                const hist = loadHist(code)
                hist.push({"id": msg.id, "from": msg.from, "name": msg.name, "body": msg.body, "subject": msg.subject, "tone": msg.tone, "at": msg.at, "mentions": msg.mentions})
                saveHist(code, hist)
            except Exception as e:
                pass
            sent += 1
        if not list.length:
            del o[code]
    saveOutbox(o)
    if sent and activeCode:
        updateMeta()
    return sent > 0
# ---------- Connection ----------
# Centralized relay with hot-standby backups! EVERYONE prefers BROKERS[0],
# so near + far devices meet on the same broker by default! The other relays
# stay connected in the background purely for instant failover: if central
# drops, traffic moves as one path and moves back when central returns!
# Duplicates still collapse via the idempotent handlers + seenIds!
def setConn(on, label):
    dot = document.getElementById("conn-dot")
    if dot:
        dot.classList.toggle("on", not (not on))
        dot.style.cursor = "pointer"
        dot.title = "Connection! Click to retry!"
        dot.onclick = lambda: reconnectNow()
    lab = document.getElementById("conn-label")
    if lab:
        lab.innerText = label or ("Live!" if on else "Connecting…")
        lab.style.cursor = "pointer"
        lab.title = "Click to reconnect!"
        lab.onclick = lambda: reconnectNow()
def relayHost(url):
    try:
        return new URL(url).hostname.replace(regex("^broker\\.", ""), "")
    except Exception as e:
        return url
def relaysConnected():
    return relays.filter(lambda r: r.mqtt and r.mqtt.connected)
# Centralized traffic! ONE preferred relay (first connected in BROKERS
# order = central when reachable) carries everything, so all devices meet
# on the same broker! Other live relays are hot standby for instant failover!
def preferredRelay():
    for url in BROKERS:
        const e = relays.find(lambda r: r.url == url)
        if (e and e.mqtt) and e.mqtt.connected:
            return e
    return None
# Board posts + presence go over WebRTC, the rest (handshakes, directory cards) rides the relay!
def splitRoutes(topics, op):
    rest = []
    for t in topics if Array.isArray(topics) else [topics]:
        const own = nets.route(t)
        if own:
            own[op]([t])
        else:
            rest.push(t)
    return rest
js(r"""const mesh = {
    get connected() { return !!preferredRelay(); },
    get via() { const p = preferredRelay(); return p ? p.host : null; },
    publish(topic, payload, retain) {
        // Posts + presence go browser to browser!
        const own = nets.route(topic);
        if (own) { own.publish(topic, payload, retain); return; }
        const p = preferredRelay();
        if (!p) throw new Error('No relay!');
        p.mqtt.publish(topic, payload, retain);
    },
    subscribe(topics) {
        const list = splitRoutes(topics, 'subscribe');
        for (const t of list) wantedSubs.add(t);
        const p = preferredRelay();
        if (p) {
            try { p.mqtt.subscribe(list); } catch (e) {}
        }
    },
    unsubscribe(topics) {
        const list = splitRoutes(topics, 'unsubscribe');
        for (const t of list) wantedSubs.delete(t);
        const p = preferredRelay();
        if (p) {
            try { p.mqtt.unsubscribe(list); } catch (e) {}
        }
    },
};""")
declare mesh
# (Re)subscribe the single traffic path! Called whenever the preferred
# relay changes, so failover never leaves us deaf!
def syncSubscription():
    p = preferredRelay()
    if (not p) or (not wantedSubs.size):
        return
    try:
        p.mqtt.subscribe([*wantedSubs])
    except Exception as e:
        pass
def meshRoute(topic, payload, fromEntry):
    if topic.startsWith(ROOT + "/p2p/"):
        nets.onSignal(topic.slice((ROOT + "/p2p/").length), payload)
        return
    if topic.startsWith(ROOT + "/msg/"):
        onChatMessage(topic.slice((ROOT + "/msg/").length), payload)
        bridgePacket(topic, payload, fromEntry, False)
        return
    # Directory first, so background Spaces resolve even with nothing open!
    if topic.startsWith(ROOT + "/dir/"):
        onDirMessage(topic.slice((ROOT + "/dir/").length), payload)
        bridgePacket(topic, payload, fromEntry, True)
        return
    # Presence from any Space gets bridged (member lists track chat!),
    # but only the open Space feeds the members bar!
    if topic.startsWith(ROOT + "/presence/"):
        bridgePacket(topic, payload, fromEntry, True)
    if not activeCode:
        return
    if topic == topicDir(activeCode):
        onDirMessage(activeCode, payload)
    elif topic.startsWith(((ROOT + "/presence/") + activeCode) + "/"):
        onPresenceMessage(topic.split("/").pop(), payload)
# One-hop bridge across relays (legacy mesh mode)! Disabled while CENTRALIZED:
# single-path traffic means nobody listens on the other relays, so bridging
# would only burn data! Kept for fallback if multi-path ever returns!
bridgedIds = new Set()
bridgedDirAt = {}
# code -> last bridged time (dirs carry no id)!
def bridgePacket(topic, payload, fromEntry, retain):
    try:
        if CENTRALIZED:
            return
        if relaysConnected().length < 2:
            return
        let m = None
        try:
            m = JSON.parse(payload)
        except Exception as e:
            return
        if ((not m) or ((typeof(m)) != "object")) or m.b:
            return
        # Heavy streaming chunks stay on their home relay! Chunked file
        # headers would strand receivers (chunks never follow), so skip those!
        if (m.kind == "file-chunk") or (m.kind == "file-retry"):
            return
        if m.file and m.file.chunked:
            return
        const isDir = topic.startsWith(ROOT + "/dir/")
        if isDir:
            const code = topic.slice((ROOT + "/dir/").length)
            const now = Date.now()
            if bridgedDirAt[code] and ((now - bridgedDirAt[code]) < 5000):
                return
            bridgedDirAt[code] = now
            if not m.name:
                return
        else:
            if (not m.id) or (m.v != 1):
                return
            if bridgedIds.has(m.id):
                return
            bridgedIds.add(m.id)
            if bridgedIds.size > 1000:
                bridgedIds = new Set([*bridgedIds].slice(-600))
        m.b = 1
        const out = JSON.stringify(m)
        for r in relaysConnected():
            if fromEntry and (r == fromEntry):
                continue
            try:
                r.mqtt.publish(topic, out, not (not retain))
            except Exception as e:
                pass
    except Exception as e:
        pass
lastPreferredUrl = None
def refreshConn():
    p = preferredRelay()
    live = relaysConnected()
    if p:
        const central = p.url == BROKERS[0]
        setConn(True, ("Live! via " + p.host) + (" (central)!" if central else " (backup)!"))
        try:
            const lab = document.getElementById("conn-label")
            if lab:
                lab.title = (("Relay: " + p.host) + (" (central meeting point)!" if central else " (backup — central unreachable)!")) + " Click to reconnect!"
            const dot = document.getElementById("conn-dot")
            if dot:
                dot.title = ("Connected via " + p.host) + "! Click to reconnect!"
        except Exception as e:
            pass
    elif ((typeof(navigator)) != "undefined") and (not navigator.onLine):
        setConn(False, "Offline! Check Wi-Fi!")
    else:
        setConn(False, "Retrying… Tap to retry!" if meshWon else "Connecting…")
    # Preferred relay changed? Move the single traffic path with it!
    cur = p.url if p else None
    if cur != lastPreferredUrl:
        const was = lastPreferredUrl
        lastPreferredUrl = cur
        if was and cur:
            try:
                const old = relays.find(lambda r: r.url == was)
                if (old and old.mqtt) and old.mqtt.connected:
                    old.mqtt.unsubscribe([*wantedSubs])
            except Exception as e:
                pass
        if p:
            try:
                syncSubscription()
            except Exception as e:
                pass
            try:
                publishAllMyDirs()
            except Exception as e:
                pass
            try:
                heartbeat()
            except Exception as e:
                pass
            try:
                flushOutbox()
            except Exception as e:
                pass
            if ((activeCode and was) and cur) and (was != cur):
                const central = BROKERS[0]
                if (was == central) and (cur != central):
                    showLocalNotice("Central relay lost! On backup — far-away users may not see you until it returns!")
                elif (was != central) and (cur == central):
                    showLocalNotice("Back on the central relay! Everyone can reach you again!")
    try:
        if activeCode:
            updateMeta()
    except Exception as e:
        pass
def publishAllMyDirs():
    if not me:
        return
    for s in spaces:
        if (((not s) or (not s.mine)) or (not s.name)) or (s.name == s.code):
            continue
        try:
            mesh.publish((ROOT + "/dir/") + s.code, JSON.stringify({"name": s.name, "description": s.description or "", "at": Date.now(), "owner": me.clientId, "ownerName": me.name}), True)
        except Exception as e:
            pass
    gossipKnownDirs()
gossipAt = 0
def gossipKnownDirs():
    # Gossip: re-share resolved Space cards so newcomers on a different
    # relay can resolve even when the owner is offline!
    if (not me) or (not mesh.connected):
        return
    now = Date.now()
    if (now - gossipAt) < 30000:
        return
    gossipAt = now
    for s in spaces:
        if ((not s) or (not s.name)) or (s.name == s.code):
            continue
        try:
            const payload = {"name": s.name, "description": s.description or "", "at": Date.now()}
            if s.owner:
                payload.owner = String(s.owner).slice(0, 32)
                payload.ownerName = String(s.ownerName or "").slice(0, 24)
            elif s.mine:
                payload.owner = me.clientId
                payload.ownerName = me.name
            else:
                continue
            mesh.publish((ROOT + "/dir/") + s.code, JSON.stringify(payload), True)
        except Exception as e:
            pass
def nudgeUnresolvedDir():
    try:
        if (not me) or (not activeCode):
            return
        const s = spaces.find(lambda x: x.code == activeCode)
        if (not s) or (s.name != s.code):
            return
        if mesh.connected:
            mesh.subscribe(topicDir(activeCode))
        gossipKnownDirs()
        if activeCode:
            updateMeta()
    except Exception as e:
        pass
resolveTimer = None
def watchResolving(code):
    try:
        clearTimeout(resolveTimer)
    except Exception as e:
        pass
    @arrow
    def _cbxvd7_30():
        try:
            if (activeCode != code) or (not isUnresolved(code)):
                return
            if not mesh.connected:
                showLocalNotice("Still resolving… No relays connected! This Wi-Fi may block chat ports (only 443 gets through)! Waiting + retrying automatically — click the status above to retry now!")
            else:
                const live = relaysConnected().length
                const total = relays.length or BROKERS.length
                showLocalNotice(((("Still resolving… Connected (" + live) + "/") + total) + " relays) but no host card yet! Wrong code, or owner offline on a different relay! Retrying automatically — click the status above to retry now!")
                mesh.subscribe(topicDir(code))
            uiSound("error")
        except Exception as e:
            pass
    resolveTimer = setTimeout(_cbxvd7_30, 8000)
def retryResolving():
    try:
        uiSound("click")
        if not activeCode:
            return False
        refreshConn()
        nudgeUnresolvedDir()
        heartbeat()
        showLocalNotice("Retrying… Re-asking all live relays for this Space!")
        watchResolving(activeCode)
    except Exception as e:
        pass
    return False
def relayBackoffMs(entry):
    fails = Math.max(0, entry.failCount or 0)
    base = Math.min(30000, 2500 * Math.pow(2, Math.min(fails, 4)))
    return Math.round(base + (Math.random() * 1000))
def scheduleRelayRetry(entry):
    try:
        clearTimeout(entry.retryTimer)
    except Exception as e:
        pass
    if not me:
        return
    entry.failCount = (entry.failCount or 0) + 1
    wait = relayBackoffMs(entry)
    entry.nextRetryAt = Date.now() + wait
    @arrow
    def _cbxvd7_31():
        if me:
            dialRelay(entry)
    entry.retryTimer = setTimeout(_cbxvd7_31, wait)
    refreshConn()
def reconnectNow():
    try:
        uiSound("click")
        if not me:
            return False
        if ((typeof(navigator)) != "undefined") and (not navigator.onLine):
            showLocalNotice("You look offline! Check Wi-Fi, then click to retry!")
            return False
        let redialed = 0
        for entry in relays:
            const live = entry.mqtt and entry.mqtt.connected
            if not live:
                try:
                    clearTimeout(entry.retryTimer)
                except Exception as e:
                    pass
                entry.failCount = 0
                dialRelay(entry)
                redialed += 1
        refreshConn()
        try:
            nudgeUnresolvedDir()
        except Exception as e:
            pass
        try:
            heartbeat()
        except Exception as e:
            pass
        try:
            flushOutbox()
        except Exception as e:
            pass
        if activeCode:
            showLocalNotice((("Reconnecting " + redialed) + " relay(s)! Hang tight!") if redialed else "Already live! Re-asking for updates!")
        elif redialed:
            showLocalNotice(("Reconnecting " + redialed) + " relay(s)! Hang tight!")
    except Exception as e:
        pass
    return False
netListenersWired = False
def wireNetListeners():
    if netListenersWired:
        return
    netListenersWired = True
    try:
        @arrow
        def _cbxvd7_32():
            try:
                showLocalNotice("Back online! Reconnecting!")
                reconnectNow()
            except Exception as e:
                pass
        window.addEventListener("online", _cbxvd7_32)
        @arrow
        def _cbxvd7_33():
            try:
                setConn(False, "Offline! Check Wi-Fi!")
                if activeCode:
                    showLocalNotice("You went offline! Messages queue until Wi-Fi returns!")
            except Exception as e:
                pass
        window.addEventListener("offline", _cbxvd7_33)
        @arrow
        def _cbxvd7_34():
            try:
                if (document.visibilityState != "visible") or (not me):
                    return
                heartbeat()
                nudgeUnresolvedDir()
                let dead = 0
                for entry in relays:
                    if not (entry.mqtt and entry.mqtt.connected):
                        dead += 1
                if dead:
                    reconnectNow()
                else:
                    refreshConn()
            except Exception as e:
                pass
        document.addEventListener("visibilitychange", _cbxvd7_34)
    except Exception as e:
        pass
def dialRelay(entry):
    try:
        clearTimeout(entry.retryTimer)
    except Exception as e:
        pass
    if not me:
        return
    try:
        if entry.mqtt:
            entry.mqtt.close()
    except Exception as e:
        pass
    entry.mqtt = None
    clientId = "ph_x"
    try:
        clientId = (me.clientId + "_") + Date.now().toString(36)
    except Exception as e:
        pass
    m = None
    try:
        m = new MiniMqtt(entry.url, {"clientId": clientId, "keepalive": 60})
    except Exception as e:
        scheduleRelayRetry(entry)
        return
    entry.mqtt = m
    done = False
    @arrow
    def _cbxvd7_35():
        if done:
            return
        done = True
        try:
            m.close()
        except Exception as e:
            pass
        if entry.mqtt == m:
            entry.mqtt = None
        scheduleRelayRetry(entry)
        refreshConn()
    failTimer = setTimeout(_cbxvd7_35, 7000)
    @arrow
    def _cbxvd7_36():
        if (done or (entry.mqtt != m)) or (not me):
            return
        done = True
        clearTimeout(failTimer)
        entry.failCount = 0
        entry.nextRetryAt = 0
        first = not meshWon
        meshWon = True
        if not activeBrokerUrl:
            try:
                activeBrokerUrl = entry.url
            except Exception as e:
                pass
        m.onmessage = lambda t, p: meshRoute(t, p, entry)
        @arrow
        def _cbxvd7_37():
            if entry.mqtt != m:
                return
            entry.mqtt = None
            refreshConn()
            scheduleRelayRetry(entry)
        m.onclose = _cbxvd7_37
        @arrow
        def _cbxvd7_38():
            pass
        m.onerror = _cbxvd7_38
        try:
            const subs = [*wantedSubs]
            if subs.length:
                m.subscribe(subs)
        except Exception as e:
            pass
        publishAllMyDirs()
        try:
            nets.sync(spaces)
            nets.rehello()
        except Exception as e:
            pass
        if first:
            uiSound("connect")
        refreshConn()
        renderSpaces()
        try:
            nudgeUnresolvedDir()
        except Exception as e:
            pass
        heartbeat()
        try:
            flushOutbox()
        except Exception as e:
            pass
    m.onopen = _cbxvd7_36
    @arrow
    def _cbxvd7_39():
        if done or (entry.mqtt != m):
            return
        done = True
        clearTimeout(failTimer)
        entry.mqtt = None
        refreshConn()
        scheduleRelayRetry(entry)
    m.onclose = _cbxvd7_39
    @arrow
    def _cbxvd7_40():
        # Blocked ports fire error before close: fail fast, don't wait out the timer!
        if (done or (entry.mqtt != m)) or m.connected:
            return
        done = True
        try:
            clearTimeout(failTimer)
        except Exception as e:
            pass
        try:
            m.close()
        except Exception as e:
            pass
        entry.mqtt = None
        scheduleRelayRetry(entry)
        refreshConn()
    m.onerror = _cbxvd7_40
    try:
        m.connect()
    except Exception as e:
        if not done:
            done = True
            clearTimeout(failTimer)
        if entry.mqtt == m:
            entry.mqtt = None
        scheduleRelayRetry(entry)
        refreshConn()
def connect():
    if not me:
        return
    closeMqtt()
    wireNetListeners()
    meshWon = False
    if ((typeof(navigator)) != "undefined") and (not navigator.onLine):
        setConn(False, "Offline! Check Wi-Fi!")
    else:
        setConn(False, "Connecting…")
    relays = BROKERS.map(lambda url: {"url": url, "host": relayHost(url), "mqtt": None, "retryTimer": None, "failCount": 0, "nextRetryAt": 0})
    # Stagger dials so one slow relay can't hog the burst + first win lands fast!
    @arrow
    def _cbxvd7_41(entry, i):
        if i == 0:
            dialRelay(entry)
        else:
            @arrow
            def _cbxvd7_42():
                if (me and relays.includes(entry)) and (not (entry.mqtt and entry.mqtt.connected)):
                    dialRelay(entry)
            setTimeout(_cbxvd7_42, i * 400)
    relays.forEach(_cbxvd7_41)
    refreshConn()
    clearInterval(heartbeatTimer)
    heartbeatTimer = setInterval(heartbeat, HEARTBEAT_MS)
    clearInterval(sweepTimer)
    sweepTimer = setInterval(sweepPresence, 10000)
    clearInterval(dirNudgeTimer)
    dirNudgeTimer = setInterval(nudgeUnresolvedDir, 5000)
def closeMqtt():
    for entry in relays:
        try:
            clearTimeout(entry.retryTimer)
        except Exception as e:
            pass
        try:
            if entry.mqtt:
                entry.mqtt.close()
        except Exception as e:
            pass
        entry.mqtt = None
    relays = []
    clearInterval(heartbeatTimer)
    clearInterval(sweepTimer)
    clearInterval(dirNudgeTimer)
def sendMessage(e):
    e.preventDefault()
    input = document.getElementById("send-input")
    body = input.value.trim()
    if not body:
        return False
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    if isBanned(activeCode):
        alert("You are banned from this Space!")
        uiSound("error")
        return False
    if body.startsWith("/"):
        handleSlashCommand(body)
        input.value = ""
        resetMentionComposer()
        updateKdTypingIcon()
        return False
    # Mention flow: picking from the @ menu never sends, it stages a chip!
    if isMentionMenuOpen():
        pickMention(mentionMenuIndex)
        return False
    unstaged = findUnstagedMentionMatch(body)
    if unstaged:
        stageMention(unstaged.name, unstaged.id)
        closeMentionMenu()
        uiSound("click")
        return False
    if (not mesh.connected) or (not activeCode):
        if not activeCode:
            return False
        # Offline? Queue it instead of dropping it! Flushes on reconnect!
        const mentions = buildMentionsForSend(body)
        queueMessage(activeCode, body, mentions)
        try:
            reconnectNow()
        except Exception as e:
            pass
        showLocalNotice(("Offline! Queued — sends automatically when live! (" + outboxCount(activeCode)) + " queued!)")
        uiSound("click")
        input.value = ""
        resetMentionComposer()
        updateKdTypingIcon()
        return False
    deliverChatBody(body)
    input.value = ""
    resetMentionComposer()
    updateKdTypingIcon()
    return False
# Shared publish tail! The quick bar AND the Padlet posting menu both land here!
def cleanTone(t):
    return t if ["white", "teal", "amber", "crimson"].includes(t) else "white"
def deliverChatBody(rawBody, extra):
    body = String(rawBody or "").trim().slice(0, 2000)
    if not body:
        return False
    if not canModerate(activeCode):
        showLocalNotice("Only moderators can post here! Enjoy the board!")
        uiSound("error")
        return False
    if (not mesh.connected) or (not activeCode):
        return False
    try:
        flushOutbox()
    except Exception as e:
        pass
    subject = String(extra.subject).slice(0, 120) if (extra and extra.subject) else ""
    tone = cleanTone(extra.tone) if (extra and extra.tone) else "white"
    mentions = buildMentionsForSend(body)
    msg = {"v": 1, "id": Date.now().toString(36) + Math.random().toString(36).slice(2, 10), "from": me.clientId, "name": me.name, "body": body, "subject": subject, "tone": tone, "mentions": mentions.slice(0, 20), "at": Date.now()}
    seenIds.add(msg.id)
    mesh.publish(topicMsg(activeCode), JSON.stringify(msg), False)
    showMessage(msg, True)
    uiSound("send")
    hist = loadHist(activeCode)
    hist.push({"id": msg.id, "from": msg.from, "name": msg.name, "body": msg.body, "subject": msg.subject, "tone": msg.tone, "at": msg.at, "mentions": msg.mentions, "kind": msg.kind, "file": msg.file})
    saveHist(activeCode, hist)
    return True
def isKeydownDetected(text):
    s = String(text ?? "")
    if not s.trim():
        return False
    # Primary check: does the full Keydown renderer produce rich output?!
    try:
        if (typeof(kdRender)) == "function":
            const html = kdRender(s)
            if regex("<(span|code|strong|em|div)[\\s>]", "i").test(html):
                return True
    except Exception as e:
        pass
    # Fallback: quick trigger scan (covers core + style packs + ::blocks)!
    if regex("::(glass|bubble|alert|media|aqua|code|emerald|amber|crimson|amethyst|gsky|gemerald|gamber|gcrimson|foldout|divider|console|diff|horizon|waypoint|entry|draw)\\s*$", "i").test(s.trim()):
        return True
    return regex("(\\*\\*.+?\\*\\*|\\*.+?\\*|`[^`]+`|&&.+?&&|~[A-Z0-9]+~.+?~[A-Z0-9]+~|=[A-Z]+=.+?=[A-Z]+=|!#[A-Z]+#.+?#)", "s").test(s)
def updateKdTypingIcon():
    input = document.getElementById("send-input")
    icon = document.getElementById("kd-typing-icon")
    if (not input) or (not icon):
        return
    if isKeydownDetected(input.value):
        icon.classList.add("show")
    else:
        icon.classList.remove("show")
def wireKdTypingIcon():
    input = document.getElementById("send-input")
    if (not input) or (input.dataset.kdWired == "1"):
        return
    input.dataset.kdWired = "1"
    # Keydown while typing: re-check on every keystroke + paste + cut!
    input.addEventListener("keydown", lambda: requestAnimationFrame(updateKdTypingIcon))
    input.addEventListener("input", updateKdTypingIcon)
    input.addEventListener("paste", lambda: requestAnimationFrame(updateKdTypingIcon))
    input.addEventListener("cut", lambda: requestAnimationFrame(updateKdTypingIcon))
    updateKdTypingIcon()
def enterApp():
    document.getElementById("auth-view").style.display = "none"
    document.getElementById("app-view").style.display = "flex"
    document.getElementById("me-name").innerText = me.name
    loadSpaces()
    renderSpaces()
    connect()
    wireKdTypingIcon()
    initMentions()
    initFilter()
    loadBans()
    try:
        consumePendingInvite()
    except Exception as e:
        pass
# ---------- Board network (WebRTC only!) ----------
@arrow
def _cbxvd7_43(c):
    st = staffOf(c)
    return {"admins": st.admins, "adminsAt": st.adminsAt, "words": st.words, "wordsAt": st.wordsAt}
@arrow
def _cbxvd7_44():
    pass
nets = createNets({"root": ROOT, "label": "antimony", "me": lambda: me, "spaceOf": lambda c: spaces.find(lambda s: s.code == c), "staff": _cbxvd7_43, "onStaff": lambda c, from_, st: onStaffFrame(c, from_, st), "deliver": lambda t, p: meshRoute(t, p, None), "sig": {"publish": lambda t, p: mesh.publish(t, p, False), "subscribe": lambda t: mesh.subscribe(t), "unsubscribe": lambda t: mesh.unsubscribe(t)}, "history": lambda c: loadHist(c), "onSync": lambda c, items: mergeSyncedHistory(c, items), "toast": lambda m: showLocalNotice(m), "onChange": _cbxvd7_44})
# Inline handlers (the page uses onclick)!
Object.assign(window, {"enterName": enterName, "switchName": switchName, "openSpaceModal": openSpaceModal, "openJoinModal": openJoinModal, "closeModals": closeModals, "createSpace": createSpace, "joinSpace": joinSpace, "joinSpaceByCode": joinSpaceByCode, "inviteUrl": inviteUrl, "getInviteCodeFromUrl": getInviteCodeFromUrl, "retryResolving": retryResolving, "reconnectNow": reconnectNow, "sendMessage": sendMessage, "shareFile": shareFile, "shareFolder": shareFolder, "askLeaveSpace": askLeaveSpace, "leaveSpace": leaveSpace, "toggleTheme": toggleTheme, "toggleMentionBadges": toggleMentionBadges, "pickMention": pickMention, "unstageMention": unstageMention, "openFilterModal": openFilterModal, "clearKnownUsers": clearKnownUsers, "openPostModal": openPostModal, "closePostModal": closePostModal, "minimizePostModal": minimizePostModal, "expandPostModal": expandPostModal, "wrapPost": wrapPost, "insertPostBlock": insertPostBlock, "insertPostText": insertPostText, "insertPostLink": insertPostLink, "insertPostMention": insertPostMention, "togglePostTools": togglePostTools, "togglePostSubject": togglePostSubject, "setPostTone": setPostTone, "cyclePostTone": cyclePostTone, "updatePostPreview": updatePostPreview, "updatePublishState": updatePublishState, "publishPost": publishPost, "schedulePost": schedulePost, "highlightAttach": highlightAttach, "unhighlightAttach": unhighlightAttach, "syncAttachLit": syncAttachLit, "pickAttach": pickAttach, "bumpAttachCount": bumpAttachCount, "toggleToolsMenu": toggleToolsMenu, "closeToolsMenu": closeToolsMenu, "isToolsMenuOpen": isToolsMenuOpen, "toolsMenuGo": toolsMenuGo, "toolsMenuPick": toolsMenuPick, "refreshComposer": refreshComposer})
# ---------- Boot ----------
initTheme()
initMentions()
initFilter()
loadBans()
if loadIdentity():
    enterApp()
else:
    document.getElementById("auth-view").style.display = "flex"
wireKdTypingIcon()
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", wireKdTypingIcon)
