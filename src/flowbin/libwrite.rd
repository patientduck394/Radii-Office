# radix: js
# Lib's document writer (Unlicense / CC0).
# A small, honest writer: it is NOT a big language model. A tiny classifier (naive Bayes, trained by scripts/train_lib_writer.mjs) works out what
# kind of document you asked for, a planner builds the right sections for that kind of document, and a writer fills them with your topic and your
# own points. It never invents facts, names, numbers or quotes: whatever it cannot know becomes a yellow placeholder chip for you to fill in.
# It uses Keydown carefully (headings, lists, tables, checklists, an occasional callout, yellow chips only for placeholders) and checks its own output.
# The model it loads (libwrite-model.json) is about 200 KB, trained on the Radii Office docs plus a set of document blueprints, and runs in the browser.
def _cbidb0_1(root):
    js("'use strict'")
    LW = {}
    M = None
    loading = None
    LW.ready = lambda: not (not M)
    LW.model = lambda: M
    @arrow
    def _cbidb0_2(m):
        M = m
        return LW
    LW.setModel = _cbidb0_2
    js(r"""LW.load = (url) => loading || (loading = fetch(url).then((r) => { if (!r.ok) throw new Error('model ' + r.status); return r.json(); }).then((m) => { M = m; return LW; }));""")
    # ---------- small helpers ----------
    @arrow
    def _cbidb0_3(s):
        h = 2166136261
        cfor let i = 0; i < s.length; i += 1:
            h ^= s.charCodeAt(i)
            h = Math.imul(h, 16777619)
        js(r"""return h >>> 0;""")
    hash = _cbidb0_3
    @arrow
    def _cbidb0_4(seed):
        js(r"""let s = seed >>> 0 || 1;""")
        declare s
        @arrow
        def _cbidb0_5():
            s ^= s << 13
            js(r"""s >>>= 0;""")
            js(r"""s ^= s >>> 17;""")
            s ^= s << 5
            js(r"""s >>>= 0;""")
            return s / 4294967296
        return _cbidb0_5
    rng = _cbidb0_4
    toks = lambda t: String(t or "").toLowerCase().replace(regex("[^a-z0-9' ]+", "g"), " ").split(regex("\\s+", "")).filter(Boolean)
    @arrow
    def _cbidb0_6(s):
        s = String(s or "").trim()
        return (s[0].toUpperCase() + s.slice(1)) if s else s
    cap = _cbidb0_6
    SMALL = new Set(["a", "an", "and", "as", "at", "but", "by", "for", "in", "of", "on", "or", "the", "to", "vs", "with", "from"])
    @arrow
    def _cbidb0_8(s):
        @arrow
        def _cbidb0_9(w, i):
            if (regex("[A-Z]", "").test(w.slice(1)) or regex("^[A-Z0-9]{2,}$", "").test(w)) or regex("\\d", "").test(w):
                return w
            l = w.toLowerCase()
            return l if ((i > 0) and SMALL.has(l)) else (l[0].toUpperCase() + l.slice(1))
        return String(s or "").split(regex("\\s+", "")).filter(Boolean).map(_cbidb0_9).join(" ")
    titleCase = _cbidb0_8
    an = lambda w: ("an " if regex("^[aeiou]", "i").test(w) else "a ") + w
    chip = lambda t: ("#Y#" + String(t).replace(regex("#", "g"), "")) + "#"
    # ---------- 1. what kind of document? ----------
    @arrow
    def _cbidb0_10(text):
        if not M:
            return []
        nb = M.nb
        t = toks(text)
        feats = new Set()
        @arrow
        def _cbidb0_11(w, i):
            feats.add(w)
            if i:
                feats.add((t[i - 1] + "_") + w)
        t.forEach(_cbidb0_11)
        sc = nb.classes.map(lambda _, c: nb.prior[c])
        @arrow
        def _cbidb0_12(f):
            row = nb.w[f]
            if row:
                cfor let c = 0; c < sc.length; c += 1:
                    sc[c] += nb.unk[c]
                js(r"""row.forEach(([c, v]) => { sc[c] += v - nb.unk[c]; });""")
        feats.forEach(_cbidb0_12)
        # strong words say a lot: "readme", "changelog", "cover letter" and so on
        low = (" " + t.join(" ")) + " "
        @arrow
        def _cbidb0_13(id, c):
            @arrow
            def _cbidb0_14(k):
                if low.indexOf((" " + k) + " ") >= 0:
                    sc[c] += 4
            (M.kw[id] or []).forEach(_cbidb0_14)
        nb.classes.forEach(_cbidb0_13)
        mx = Math.max(*sc)
        ex = sc.map(lambda s: Math.exp(s - mx))
        tot = ex.reduce(lambda a, b: a + b, 0)
        return nb.classes.map(lambda id, c: {"id": id, "p": ex[c] / tot}).sort(lambda a, b: b.p - a.p)
    LW.classify = _cbidb0_10
    # ---------- 2. what is it about? ----------
    STOP_START = regex("^(please|kindly|can you|could you|would you|will you|help me|i need|i want|i would like|i'd like|i'm looking for|let's|lets|write|draft|create|make|prepare|put together|generate|compose|build|start|produce|give me|show me|come up with|compare|outline|summari[sz]e|brief)\\b[ ,]*", "i")
    DET = regex("^(a|an|the|my|our|your|some|this|that|these|those|new|simple|short|quick|brief|detailed|long|formal|friendly|casual|professional|good|great)\\s+", "i")
    def stripLead(s):
        let prev
        do:
            prev = s
            s = s.replace(STOP_START, "").replace(regex("^(a|an|the|my|our|your|some)\\s+", "i"), "")
        while s != prev
        return s
    AUD = regex("\\b(?:for|to|aimed at|aimed for|directed at)\\s+((?:the|our|my|a|an)?\\s*(?:[a-z-]+\\s+){0,2}(?:team|council|parents|students|teachers|customers|users|board|committee|managers|developers|clients|readers|staff|public|members|investors|volunteers|neighbors|neighbours|employees|children|kids|beginners|everyone|residents|donors|partners|stakeholders|audience|class|school|company|department))\\b", "i")
    LISTLEAD = regex("\\b(?:including|covering|that covers|which covers|with sections? (?:on|for)|with points? (?:on|about)|about the following|the points?|points?:|should (?:mention|cover|include)|mention(?:ing)?|include|includes|featuring|with|on)\\s*:?\\s+(.+)$", "i")
    @arrow
    def _cbidb0_15(raw, o):
        o = o or {}
        text = String(raw or "").trim()
        out = {"raw": text, "points": []}
        lines = text.split(regex("\\n+", "")).map(lambda l: l.trim()).filter(Boolean)
        # a pasted list: lines that start with a dash, star, number or tick
        bullets = lines.filter(lambda l: regex("^([-*+]|\\d+[.)]|\\[ ?\\])\\s+", "").test(l)).map(lambda l: l.replace(regex("^([-*+]|\\d+[.)]|\\[ ?[xX ]?\\])\\s+", ""), "").trim())
        first = lines.find(lambda l: not regex("^([-*+]|\\d+[.)])\\s+", "").test(l)) or text
        head = first
        if bullets.length >= 2:
            out.points = bullets
        head = head.replace(regex("\\bhow[- ]to (guide|tutorial|walkthrough|article|page|doc|document)\\b", "ig"), "$1")
        low = text.toLowerCase()
        out.tone = "formal" if regex("\\b(formal|professional|official|polite)\\b", "").test(low) else ("friendly" if regex("\\b(casual|friendly|informal|relaxed|warm)\\b", "").test(low) else "neutral")
        out.length = "short" if regex("\\b(short|brief|quick|concise|one[- ]pager|one page|summary|tl;?dr|minimal)\\b", "").test(low) else ("long" if regex("\\b(long|detailed|full|comprehensive|thorough|in[- ]depth|complete|extended)\\b", "").test(low) else "medium")
        num = regex("\\b(\\d{1,2})\\s+(steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\\b", "i").exec(low)
        out.n = Math.min(12, +num[1]) if num else 0
        aud = AUD.exec(head)
        if aud:
            out.audience = aud[1].replace(regex("^(the|our|my|a|an)\\s+", "i"), lambda m: m if regex("^(our|my)", "i").test(m) else "the ").trim()
        # points after "including a, b and c"
        if not out.points.length:
            const lm = LISTLEAD.exec(head)
            if lm:
                const items = lm[1].replace(regex("[.!?]+$", ""), "").split(regex("\\s*(?:;|,|\\band\\b|\\bplus\\b|\\bthen\\b)\\s*", "i")).map(lambda x: x.trim()).filter(lambda x: (x and (x.length > 1)) and (x.length < 90))
                if items.length >= 2:
                    out.points = items
                    head = head.slice(0, lm.index).trim()
        # topic: what comes after "about / on / for / of / regarding / titled" or after the document word
        dw = M.docwords if M else []
        topic = ""
        re = regex("\\b(?:about|on|regarding|concerning|titled|called|named|for|of|to|between|covering|announcing|how to)\\s+(.+)$", "i")
        a = re.exec(head.replace(AUD, " ").trim())
        if a:
            topic = a[1]
        if not topic:
            let s = stripLead(head)
            @arrow
            def _cbidb0_16(w):
                s = s.replace(new RegExp(("^" + w) + "\\b[ ,]*", "i"), "")
            dw.forEach(_cbidb0_16)
            topic = s
        howto = regex("\\bhow to (?!guide|tutorial|walkthrough)(.+)$", "i").exec(head)
        out.goal = howto[1].replace(regex("[.!?]+$", ""), "").trim() if howto else ""
        topic = topic.replace(regex("\\s*\\b(?:for|with|in|of|using|including)?\\s*\\d{1,2}\\s+(?:steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\\b", "ig"), "").trim()
        topic = topic.replace(regex("\\s*[,;]?\\s*\\b(?:formal|formally|friendly|casual|informal|professional|short|brief|long|detailed|concise|polite|please)\\s*$", "i"), "").replace(regex("[.!?]+$", ""), "").replace(regex("\\b(?:in|with|using)\\s+(?:a|an)?\\s*(?:short|brief|formal|friendly|casual|detailed|long)\\s+(?:tone|style|way|format)\\b.*$", "i"), "").replace(regex("\\s*[,;]\\s*(?:please|thanks|thank you).*$", "i"), "").trim()
        topic = topic.replace(regex("\\b(?:and )?(?:make it|keep it|in a|that is|which is)\\s+(?:short|brief|formal|friendly|casual|detailed|long|simple|professional)\\b.*$", "i"), "").replace(regex("^(?:a|an|the)\\s+(?=(?:new\\s+)?\\b)", "i"), lambda m: m).trim()
        topic = topic.replace(regex("^(?:me|us)\\s+(?:a|an|the|my|our|some)?\\s*", "i"), "").replace(regex("^(?:a|an|the|my|our|some)\\s+", "i"), "")
        if regex("^(me|us|it|them|this|that)$", "i").test(topic) or (topic.length < 2):
            topic = ""
        out.topicRaw = topic
        out.topic = topic.replace(regex("^(?:the|a|an|my|our|your|some)\\s+", "i"), "") if topic else ""
        sp = regex("^(.+?)\\s+(?:and|vs\\.?|versus|or)\\s+(.+)$", "i").exec(out.topic or "")
        out.opts = [titleCase(sp[1]), titleCase(sp[2])] if sp else None
        return out
    LW.parse = _cbidb0_15
    # ---------- 3. write it ----------
    LEN = {"short": 1, "medium": 2, "long": 3}
    GERUND = {"making": "make", "setting": "set", "building": "build", "creating": "create", "using": "use", "writing": "write", "installing": "install", "starting": "start", "getting": "get", "taking": "take", "giving": "give", "adding": "add", "managing": "manage", "planning": "plan", "launching": "launch", "running": "run", "learning": "learn", "writing": "write", "choosing": "choose", "improving": "improve", "changing": "change", "saving": "save", "sharing": "share", "moving": "move", "opening": "open", "editing": "edit", "connecting": "connect", "preparing": "prepare", "reading": "read", "cooking": "cook", "baking": "bake", "training": "train", "teaching": "teach", "organizing": "organize", "organising": "organise", "designing": "design", "testing": "test", "publishing": "publish", "exporting": "export", "importing": "import", "backing": "back", "logging": "log", "signing": "sign", "cleaning": "clean", "fixing": "fix", "finding": "find", "hosting": "host", "deploying": "deploy", "configuring": "configure", "customizing": "customize"}
    BASEV = new Set(["make", "set", "build", "create", "use", "write", "install", "start", "get", "add", "manage", "plan", "launch", "run", "learn", "choose", "improve", "change", "save", "share", "move", "open", "edit", "connect", "prepare", "cook", "bake", "train", "teach", "organize", "design", "test", "publish", "export", "import", "sign", "clean", "fix", "find", "host", "deploy", "configure", "customize", "back", "log", "take", "give", "read", "join", "apply", "order", "reset", "update", "upgrade", "print", "draw", "paint", "record", "send"])
    def toBase(raw):
        w = String(raw or "").trim().split(regex("\\s+", ""))
        if not w[0]:
            return ""
        f = w[0].toLowerCase()
        if GERUND[f]:
            w[0] = GERUND[f]
            return w.join(" ")
        if BASEV.has(f):
            return w.join(" ")
        if regex("ing$", "").test(f) and (f.length > 5):
            let b = f.slice(0, -3)
            if regex("([^aeiou])\\1$", "").test(b):
                b = b.slice(0, -1)
            w[0] = b
            return w.join(" ")
        return "use " + w.join(" ")
    LW.toBase = toBase
    goalOf = lambda p: toBase(p.goal) if p.goal else ((toBase(p.topicRaw) if (p.type == "howto") else ("deliver " + p.topicRaw)) if p.topicRaw else "reach [[the goal]]")
    def fill(s, p):
        topicSent = p.topicRaw or "[[your topic]]"
        Topic = titleCase(p.topic) if p.topic else "[[Your topic]]"
        aud = p.audience or "[[your readers]]"
        sub = lambda t, inside: t.replace(regex("\\{topic\\}", "g"), (p.topicRaw or "your topic") if inside else topicSent).replace(regex("\\{Topic\\}", "g"), (titleCase(p.topic) if p.topic else "Your topic") if inside else Topic).replace(regex("\\{audience\\}", "g"), (p.audience or "your readers") if inside else aud).replace(regex("\\{goal\\}", "g"), goalOf(p).replace(regex("\\[\\[|\\]\\]", "g"), "") if inside else goalOf(p)).replace(regex("\\{n\\}", "g"), String(p.n or "")).replace(regex("\\{A\\}", "g"), (p.opts and p.opts[0]) or "Option A").replace(regex("\\{B\\}", "g"), (p.opts and p.opts[1]) or "Option B")
        return String(s).split(regex("(\\[\\[[^\\]]*\\]\\])", "")).map(lambda part: sub(part, True) if (part.slice(0, 2) == "[[") else sub(part, False)).join("")
    # [[x]] = a yellow placeholder, {{G:x}} = a colored Gel Bubble chip (#G#x#), {{+B:x}} = an Aero chip (++B+x++). Colored chips only ever carry meaning.
    COL = new Set(["R", "O", "GL", "Y", "L", "G", "TU", "T", "C", "B", "PR", "PK", "W", "FG", "SL", "BK"])
    chips = lambda s: String(s).replace(regex("\\[\\[([^\\]]+)\\]\\]", "g"), lambda _, t: chip(t)).replace(regex("\\{\\{(\\+?)([A-Z]{1,2}):([^}]+)\\}\\}", "g"), lambda all, aero, c, t: ((((("++" + c) + "+") + t.replace(regex("\\+", "g"), "")) + "++") if aero else (((("#" + c) + "#") + t.replace(regex("#", "g"), "")) + "#")) if COL.has(c) else t)
    clean = lambda s: cap(String(s or "").replace(regex("^[\\s,.;:]+|[\\s,.;]+$", "g"), ""))
    def listItems(sec, p, main):
        pts = p.points.map(clean) if (sec.use and p.points.length) else None
        if pts:
            const items = pts.slice()
            if (items.length < 2) and (sec.k != "p"):
                items.push("[[Add another]]")
            return items
        let items = sec.v.slice()
        if ((sec.use and p.n) and (sec == main)) and (items.length != p.n):
            const base = "Step" if (sec.k == "ol") else ("Task" if (sec.k == "check") else "Point")
            items = Array.from({"length": p.n}, lambda _, i: items[i] if items[i] else (((("[[" + base) + " ") + (i + 1)) + "]]"))
        return items
    def table(sec, p):
        head = sec.head
        rows = sec.rows
        hasHead = head.some(lambda h: h)
        cells = lambda r: ("| " + r.map(lambda c: chips(fill(c, p)) or " ").join(" | ")) + " |"
        out = [cells(head if hasHead else head.map(lambda: "")), ("| " + head.map(lambda: "---").join(" | ")) + " |{flat}"]
        if not hasHead:
            out[0] = ("| " + head.map(lambda: " ").join(" | ")) + " |"
        rows.forEach(lambda r: out.push(cells(r)))
        return out
    def letterOf(p, o):
        low = p.raw.toLowerCase()
        key = "letter"
        for k in Object.keys(M.letters):
            if (k != "letter") and M.letters[k].words.some(lambda w: low.indexOf(w) >= 0):
                key = k
                break
        if o.letter and M.letters[o.letter]:
            key = o.letter
        L = LETTERS[key]
        s = {"formal": (p.tone == "formal") or (((p.tone == "neutral") and (key != "email")) and (key != "thanks")), "points": p.points.map(clean), "topic": p.topicRaw or "[[your topic]]"}
        body = L.body(s).map(lambda l: chips(l))
        head = "Cover letter" if (key == "cover") else ("Email draft" if (key == "email") else L.name)
        return {"key": key, "name": L.name, "md": [("# " + head) + ((": " + titleCase(p.topic).slice(0, 60)) if p.topic else ""), "", "-# A draft from Lib. Fill in the yellow chips before you send it.", ""].concat(body).join("\n")}
    LETTERS = {"cover": {"name": "Cover letter", "body": lambda s: ["Dear [[hiring manager's name]],", "", "I am writing to apply for the position of [[job title]] at [[company]]." if s.formal else "I would like to apply for the [[job title]] role at [[company]].", "", "Why I am a good fit:", "", *(s.points.map(lambda x: "- " + x) if s.points.length else ["- [[A skill the job needs, with one example of using it]]", "- [[A result you are proud of, with the facts]]", "- [[Why you want this role at this company]]"]), "", "I would welcome the chance to discuss how I can contribute. Thank you for your time and consideration." if s.formal else "I would love to talk about how I can help. Thank you for reading.", "", "Yours sincerely," if s.formal else "Best wishes,", "[[Your name]]"]}, "email": {"name": "Email", "body": lambda s: ["**Subject:** [[A clear subject]]", "", "Dear [[name]]," if s.formal else "Hi [[name]],", "", ("I am writing about " + s.topic) + ". [[The one thing you need or want them to know]].", "", *(s.points.map(lambda x: "- " + x) if s.points.length else ["- [[Detail 1]]", "- [[Detail 2]]"]), "", "Could you [[the action you want]] by [[date]]?", "", "Kind regards," if s.formal else "Thanks,", "[[Your name]]"]}, "thanks": {"name": "Thank-you letter", "body": lambda s: ["Dear [[name]]," if s.formal else "Hi [[name]],", "", ("Thank you for " + s.topic) + ". [[Say what they did and what it meant to you]].", "", "Because of it, [[the result, or what you were able to do]].", "", "With sincere thanks," if s.formal else "Thanks again,", "[[Your name]]"]}, "complaint": {"name": "Letter of complaint", "body": lambda s: ["Dear [[name or team]],", "", ("I am writing to complain about " + s.topic) + ". [[When it happened and what you bought or booked]].", "", "**What went wrong**", "", *(s.points.map(lambda x: "- " + x) if s.points.length else ["- [[The problem, with dates]]", "- [[What you already tried]]"]), "", "**What I would like you to do:** [[the fix you want, by what date]].", "", "I have attached [[receipts, photos or reference numbers]]. I look forward to your reply.", "", "Yours sincerely,", "[[Your name]]"]}, "letter": {"name": "Letter", "body": lambda s: ["Dear [[name]]," if s.formal else "Hi [[name]],", "", ("I am writing to you about " + s.topic) + ". [[Say why you are writing in one sentence]].", "", *(s.points.map(lambda x: "- " + x) if s.points.length else ["[[The main details, in short paragraphs]]"]), "", "Please [[what you would like them to do]]. Thank you for your time.", "", "Yours sincerely," if s.formal else "Best wishes,", "[[Your name]]"]}}
    # facts from the Radii Office docs (only when the topic is something those docs really cover)
    sw = new Set("a an the of to in on for and or with is are how what do does i my our your it this that about make write create plan guide document page doc use using using get set up me please".split(" "))
    stem = lambda w: w.replace(regex("(ing|ed|es|s)$", ""), "")
    @arrow
    def _cbidb0_17(p, typeId):
        if ((not M) or (not M.idx)) or (not p.topic):
            return []
        q = toks((p.topic + " ") + (p.points or []).join(" ")).filter(lambda w: (not sw.has(w)) and (w.length > 2))
        if not q.length:
            return []
        nameHit = q.filter(lambda w: M.idx.names.indexOf(w) >= 0)
        if not nameHit.length:
            return []
        # only for topics the docs are really about
        terms = [*new Set(q.map(stem))]
        nameSt = nameHit.map(stem)
        @arrow
        def _cbidb0_18(c):
            bag = new Set(toks((c.x + " ") + c.h).map(stem))
            hit = terms.filter(lambda t: bag.has(t))
            hasName = nameSt.some(lambda n: bag.has(n))
            others = hit.filter(lambda t: nameSt.indexOf(t) < 0)
            hb = new Set(toks(c.h).map(stem))
            hH = others.filter(lambda t: hb.has(t)).length
            return {"c": c, "s": (((others.length * 2) + 1) if hasName else others.length) + (hH * 3), "n": others.length, "hasName": hasName, "hH": hH}
        scored = M.idx.chunks.map(_cbidb0_18).filter(lambda x: ((x.n >= 2) and (x.hasName or (x.n >= 3))) or (x.hH >= 1)).sort(lambda a, b: b.s - a.s)
        seen = new Set()
        out = []
        for x in scored:
            if seen.has(x.c.x):
                continue
            seen.add(x.c.x)
            out.push({"x": x.c.x, "h": x.c.h.split(":")[0]})
            if out.length >= 3:
                break
        return out
    LW.facts = _cbidb0_17
    @arrow
    def _cbidb0_19(request, o):
        if not M:
            raise new Error("Lib has not loaded the writing model yet")
        o = o or {}
        p = LW.parse(request, o)
        cls = LW.classify(request)
        typeId = o.type or (cls[0].id if (cls[0] and (cls[0].p > 0.34)) else None)
        if not typeId:
            return {"ask": True, "guesses": cls.slice(0, 4).map(lambda c: c.id), "parsed": p}
        if o.length:
            p.length = o.length
        if o.tone:
            p.tone = o.tone
        bp = M.types.find(lambda t: t.id == typeId) or M.types.find(lambda t: t.id == "notes")
        rnd = rng(hash(request.toLowerCase()) + ((o.seed or 0) * 977))
        p.type = typeId
        wmax = LEN[p.length] or 2
        md = []
        callouts = 0
        # the user's own points: sentences go into the lists, short topics (budget, timeline...) become sections when this kind of document is made of sections
        sentence = lambda x: (x.split(regex("\\s+", "")).length >= 5) or regex("[.!?]$", "").test(x)
        secPts = []
        if bp.pa == "sections":
            @arrow
            def _cbidb0_20(x):
                if not sentence(x):
                    secPts.push(x)
                    return False
                return True
            const keep = p.points.filter(_cbidb0_20)
            p.points = keep
        cmax = 2 if (wmax >= 3) else 1
        nsec = {"n": 0}
        ptsUsed = 0
        letter = None
        if bp.letter:
            letter = letterOf(p, o)
            md = letter.md.split("\n")
        else:
            let tpl = bp.title
            const suf = regex(":\\s*([A-Za-z ()]+)$", "").exec(tpl)
            if (suf and p.topic) and (p.topic.toLowerCase().indexOf(suf[1].toLowerCase().split(" ")[0]) >= 0):
                tpl = tpl.replace(regex(":[^:]*$", ""), "")
            const title = fill(tpl, p)
            md.push("# " + chips(title))
            if bp.sub:
                md.push("-# " + chips(fill(bp.sub, p)))
            md.push(("%bingo.B(" + bp.name.replace(regex("[()]", "g"), "")) + ") %sea.O(Draft)", "")
            const used = new Set()
            const mainSec = bp.sections.filter(lambda s: s.use and (s.w <= wmax)).sort(lambda a, b: a.v.length - b.v.length).pop()
            @arrow
            def _cbidb0_22(h):
                @arrow
                def _cbidb0_23(x):
                    a = toks(x).map(stem)
                    b = toks(h or "").map(stem)
                    return (a.length and a.every(lambda t: b.indexOf(t) >= 0)) or (b.length and b.every(lambda t: a.indexOf(t) >= 0))
                return secPts.findIndex(_cbidb0_23)
            const wantedHead = _cbidb0_22
            const extra = secPts.slice()
            let extraDone = False
            @arrow
            def _cbidb0_24():
                if extraDone:
                    return
                extraDone = True
                @arrow
                def _cbidb0_25(x):
                    if not x:
                        return
                    md.push("## " + clean(x), "", chips(fill(("[[Write about " + x.toLowerCase()) + " here]]", p)), "")
                extra.forEach(_cbidb0_25)
            const addExtraClean = _cbidb0_24
            const faqPts = p.points.map(clean) if (bp.faq and p.points.length) else None
            if faqPts:
                md.push(chips(fill(bp.sections[0].v[0], p)), "")
                @arrow
                def _cbidb0_26(q):
                    md.push("## " + (q if regex("\\?$", "").test(q) else (("What should I know about " + q.toLowerCase()) + "?")), "", chips("[[Write the answer in two or three sentences]]"), "")
                faqPts.forEach(_cbidb0_26)
            @arrow
            def _cbidb0_27(s):
                forced = s.h and (wantedHead(fill(s.h, p)) >= 0)
                if forced:
                    const k = wantedHead(fill(s.h, p))
                    extra[k] = None
                if (s.w > wmax) and (not forced):
                    return
                if regex("^(Next steps|Review|License|How to apply|Next meeting|Recommendations)$", "").test(s.h or ""):
                    addExtraClean()
                if s.k == "note":
                    if (callouts >= cmax) or ((s.w > 1) and (wmax < 2)):
                        return
                    callouts += 1
                    md.push((("::" + s.kind) + " ") + chips(fill(s.title, p)), chips(fill(s.v[Math.floor(rnd() * s.v.length)], p)), "::end", "")
                    return
                if s.h and used.has(s.h):
                    return
                if s.h:
                    used.add(s.h)
                    md.push("## " + chips(fill(s.h, p)), "")
                nsec.n += 1
                if s.k == "p":
                    let t = fill(s.v[Math.floor(rnd() * s.v.length)], p)
                    if s.use and p.points[ptsUsed]:
                        t = t.replace(regex("\\[\\[[^\\]]+\\]\\]", ""), clean(p.points[ptsUsed]))
                        ptsUsed += 1
                    elif s.use and (p.points.length > ptsUsed):
                        ptsUsed += 1
                    md.push(chips(t), "")
                elif ((s.k == "ul") or (s.k == "ol")) or (s.k == "check"):
                    const items = listItems(s, p, mainSec)
                    items.forEach(lambda it, i: md.push(("- " if (s.k == "ul") else (((i + 1) + ". ") if (s.k == "ol") else "- [ ] ")) + chips(fill(it, p))))
                    md.push("")
                elif s.k == "raw":
                    s.lines.forEach(lambda l: md.push(chips(fill(l, p))))
                    md.push("")
                elif s.k == "table":
                    const ts = Object.assign({}, s, {"rows": Array.from({"length": Math.min(p.n, 10)}, lambda _, i: [("{{+C:Day " + (i + 1)) + "}}", "[[Plan]]", "[[Plan]]", "[[Plan]]"])}) if (((bp.id == "trip") and (s.h == "Day by day")) and p.n) else s
                    md.push(*table(ts, p), "")
                if (bp.faq and s.h) and (s.h != "{topic}"):
                    # faq answers are the paragraphs above
                    pass
            ([] if faqPts else bp.sections).forEach(_cbidb0_27)
            addExtraClean()
            # the user's own points were not used by any section: give them a place so nothing they wrote is lost
            if ((p.points.length and (not faqPts)) and (not bp.sections.some(lambda s: s.use))) and (bp.pa != "sections"):
                md.push("## Points to cover", "", *p.points.map(lambda x: "- " + clean(x)), "")
            # long documents get a table of contents, like the real Radii docs do
            if (wmax >= 3) and (md.filter(lambda l: regex("^## ", "").test(l)).length >= 5):
                const at = md.findIndex(lambda l: regex("^## ", "").test(l))
                if at > 0:
                    md.splice(at, 0, "::toc", "")
            # real facts from the Radii docs, when the topic is one of ours
            const facts = LW.facts(p, typeId) if (["howto", "readme", "faq", "notes", "study", "blog", "spec"].indexOf(typeId) >= 0) else []
            if facts.length:
                md.push("## From the Radii Office docs", "", *facts.map(lambda f: ((("- " + f.x) + " *(") + f.h) + ")*"), "")
        text = md.join("\n").replace(regex("\\n{3,}", "g"), "\n\n").trim() + "\n"
        lint = LW.lint(text)
        if lint.fixed:
            text = lint.text
        ph = (text.match(regex("#Y#[^#\\n]+#", "g")) or []).length
        words = text.replace(regex("#Y#([^#\\n]+)#", "g"), "$1").replace(regex("[#*|`\\-:>]", "g"), " ").split(regex("\\s+", "")).filter(Boolean).length
        return {"type": bp.id, "typeName": letter.name if letter else bp.name, "md": text, "placeholders": ph, "words": words, "length": p.length, "tone": p.tone, "parsed": p, "topic": p.topic, "guess": cls[0].p if cls[0] else 0, "others": cls.slice(0, 3).map(lambda c: c.id), "lint": lint, "facts": not (not md.join("").match(regex("From the Radii Office docs", "")))}
    LW.write = _cbidb0_19
    # ---------- 4. check the Keydown ----------
    # Rules: balanced placeholder chips, no chips except yellow placeholders, tables with the same cell count in every row, no empty or duplicate headings,
    # no more callouts than the budget, no leftover {slots} or [[brackets]]. Fixes what it can and says what it fixed.
    @arrow
    def _cbidb0_28(md):
        problems = []
        text = String(md)
        fixed = False
        lines = text.split("\n")
        left = text.replace(regex("\\|\\{flat\\}", "g"), "|").match(regex("\\{[A-Za-z]+\\}|\\[\\[|\\]\\]|\\{\\{|\\}\\}", "g"))
        if left:
            problems.push("Leftover slots: " + left.slice(0, 3).join(" "))
        sem = ((text.match(regex("#(?!Y#)[A-Z]{1,2}#[^#\\n]+#", "g")) or []).length + (text.match(regex("\\+\\+[A-Z]{1,2}\\+[^+\\n]+\\+\\+", "g")) or []).length) + (text.match(regex("%[a-z]+\\.[A-Z]{1,2}\\([^)\\n]+\\)", "g")) or []).length
        if sem > 14:
            problems.push("Too many colored chips: " + sem)
        @arrow
        def _cbidb0_29(l, k, all):
            if regex("^\\|[ -:|]+\\|(?!\\{flat\\})$", "").test(l) and regex("^\\| ?-{3}", "").test(l.replace(regex("^\\|\\s*", ""), "| ")):
                problems.push("A table is not flat")
        text.split("\n").forEach(_cbidb0_29)
        heads = {}
        @arrow
        def _cbidb0_30(l):
            m = regex("^(#{2,6})\\s+(.*)$", "").exec(l)
            if m:
                const k = m[2].trim().toLowerCase()
                if not k:
                    problems.push("Empty heading")
                if heads[k]:
                    problems.push("Duplicate heading: " + m[2])
                heads[k] = 1
        lines.forEach(_cbidb0_30)
        i = 0
        while i < lines.length:
            if regex("^\\|", "").test(lines[i]):
                const rows = []
                while (i < lines.length) and regex("^\\|", "").test(lines[i]):
                    js(r"""rows.push(lines[i++]);""")
                const cnt = rows.map(lambda r: r.split(regex("(?<!\\\\)\\|", "")).length - 2)
                if new Set(cnt).size > 1:
                    problems.push("Table rows differ in width")
            else:
                i += 1
        calls = (text.match(regex("^::(?:note|tip|info|warning|danger|success|important)\\b", "gm")) or []).length
        if calls > 3:
            problems.push("Too many callouts: " + calls)
        plain = text.replace(regex("\\n", "g"), " ")
        # a document must not end up as only placeholders
        words = plain.replace(regex("#Y#[^#]+#", "g"), "").split(regex("\\s+", "")).filter(lambda w: regex("[a-z]", "i").test(w)).length
        if words < 12:
            problems.push("Almost nothing but placeholders")
        ends = text.match(regex("^::(?:note|tip|info|warning|danger|success|important)\\b", "gm")) or []
        endCt = (text.match(regex("^::end$", "gm")) or []).length
        if ends.length != endCt:
            problems.push("A callout is not closed")
        return {"ok": not problems.length, "problems": problems, "fixed": fixed, "text": text}
    LW.lint = _cbidb0_28
    # ---------- 5. the fact shelf ----------
    # Lib only answers a general question when it matches a checked fact on his small shelf (libfacts.json). Otherwise he says he does not know.
    F = None
    floading = None
    FSTOP = new Set("a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no yes if then than so but also into out up down over about how what when where which who whom why more most some any each other such only just very too one two three i me my tell please there their his her".split(" "))
    ftoks = lambda t: toks(t).filter(lambda w: (not FSTOP.has(w)) and (w.length > 1)).map(stem)
    js(r"""LW.loadFacts = (url) => floading || (floading = fetch(url).then((r) => { if (!r.ok) throw new Error('facts ' + r.status); return r.json(); }).then((j) => { F = j; return LW; }));""")
    LW.factsReady = lambda: not (not F)
    @arrow
    def _cbidb0_31(q0, skip):
        if not F:
            return None
        q = LW.fixTypos(q0) if LW.fixTypos else q0
        Q = [*new Set(ftoks(q))]
        if not Q.length:
            return None
        w = lambda t: F.idf[t] or 0.6
        QW = Q.reduce(lambda a, t: a + w(t), 0)
        best = None
        @arrow
        def _cbidb0_34(it, i):
            @arrow
            def _cbidb0_35(P):
                if (not P.length) or (skip and (skip.indexOf(i) >= 0)):
                    return
                S = new Set(P)
                m = 0
                mc = 0
                @arrow
                def _cbidb0_36(t):
                    if S.has(t):
                        m += w(t)
                        mc += 1
                Q.forEach(_cbidb0_36)
                if not mc:
                    return
                PW = P.reduce(lambda a, t: a + w(t), 0)
                sc = m / Math.sqrt(QW * PW)
                if (not best) or (sc > best.score):
                    best = {"score": sc, "i": i, "mc": mc, "need": P.length}
            return it.p.forEach(_cbidb0_35)
        F.items.forEach(_cbidb0_34)
        if ((not best) or (best.score < 0.55)) or ((best.mc < 2) and (best.need > 1)):
            return None
        return {"a": F.items[best.i].a, "score": best.score, "i": best.i}
    LW.fact = _cbidb0_31
    @arrow
    def _cbidb0_37(i):
        if (not F) or (not F.items[i]):
            return ""
        w = F.items[i].q
        return w or ""
    LW.factQuestion = _cbidb0_37
    js(r"""LW.randomFact = (seed) => (F ? F.items[(seed >>> 0) % F.items.length].a : null);""")
    # a general-knowledge question (not about Keydown, Radii Office or writing a document)?
    KDISH = regex("\\b(chip|chips|style|styles|syntax|keydown|heading|headings|table|tables|list|lists|bold|italic|link|links|image|code|callout|badge|color|colour|tag|tags|mark|marks|highlight|highlighter|underline|flowbin|writeout|doxy|phosphor|pally|vida|app|apps|radii|gel|aero|jelly|bubble|orb|rim|wobble|toast|divider|checklist|footnote|quote|block|blocks|document|doc|page|template|markdown|font|emoji|icon|shortcut|ctrl|lib|imbuer|amber|inkpath|peeker|omicron|suave|plume|bitlang|opendb)\\b", "i")
    LW.kdish = lambda q: KDISH.test((" " + String(q).toLowerCase()) + " ")
    @arrow
    def _cbidb0_38(q):
        t = (" " + String(q).toLowerCase().replace(regex("[^a-z0-9?' ]+", "g"), " ")) + " "
        if KDISH.test(t):
            return False
        return ((((regex("^\\s*(why|how come|who|when|where|which|whose)\\b", "").test(t) or regex("\\bhow (many|much|old|long|big|far|tall|fast|deep|high|hot|cold|small|large)\\b", "").test(t)) or regex("^\\s*(what|who) (is|are|was|were|does|do|did)\\b", "").test(t)) or regex("\\?\\s*$", "").test(t)) or regex("^\\s*(tell me|give me) (a |an |some )?(fun |random |bear )?(fact|facts|trivia)\\b", "").test(t)) or (regex("^\\s*(is|are|do|does|did|can|could|will|was|were) (a |an |the )?\\w+", "").test(t) and regex("\\?", "").test(q))
    LW.generalQuestion = _cbidb0_38
    LW.types = lambda: M.types.map(lambda t: {"id": t.id, "name": t.name, "icon": t.icon}) if M else []
    @arrow
    def _cbidb0_39(q):
        if not M:
            return False
        low = (" " + toks(q).join(" ")) + " "
        if regex("^\\s*\\/write\\b", "i").test(q):
            return True
        if (not regex("^\\s*(please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(write|draft|create|make|prepare|put together|generate|compose|build|produce|give me|plan|outline|summari[sz]e|compare)\\b", "i").test(q)) and (not regex("^\\s*(a|an|my|the)\\s+(readme|changelog|cover letter|press release|faq)\\b", "i").test(q)):
            return False
        return M.docwords.some(lambda w: low.indexOf((" " + w) + " ") >= 0)
    LW.looksLikeWrite = _cbidb0_39
    # ---------- 6. small helpers that make Lib smarter: arithmetic, unit conversion, dates, typo-tolerant facts, summaries ----------
    # calculator: a tiny safe parser (no eval)
    def evalMath(src):
        i = 0
        s = src.replace(regex("\\s+", "g"), "")
        @arrow
        def _cbidb0_40():
            m = regex("^(\\d+(?:\\.\\d+)?|\\.\\d+)", "").exec(s.slice(i))
            if not m:
                raise 0
            i += m[0].length
            return parseFloat(m[0])
        num = _cbidb0_40
        @arrow
        def _cbidb0_41():
            if s[i] == "(":
                i += 1
                const v = add()
                if s[i] != ")":
                    raise 0
                i += 1
                return v
            if s[i] == "-":
                i += 1
                return -pow()
            if s[i] == "+":
                i += 1
                return pow()
            f = regex("^(sqrt|cbrt|abs|round|floor|ceil)\\(", "").exec(s.slice(i))
            if f:
                i += f[1].length + 1
                const v = add()
                if s[i] != ")":
                    raise 0
                i += 1
                return Math[f[1]](v)
            if s.slice(i, i + 2) == "pi":
                i += 2
                return Math.PI
            return num()
        atom = _cbidb0_41
        @arrow
        def _cbidb0_42():
            let v = atom()
            while (s[i] == "%") and (not regex("^[\\d(]", "").test(s[i + 1] or "")):
                i += 1
                v /= 100
            return v
        post = _cbidb0_42
        @arrow
        def _cbidb0_43():
            b = post()
            if s[i] == "^":
                i += 1
                return Math.pow(b, pow())
            return b
        pow = _cbidb0_43
        @arrow
        def _cbidb0_44():
            let v = pow()
            while ((s[i] == "*") or (s[i] == "/")) or ((s[i] == "%") and regex("^[\\d(]", "").test(s[i + 1] or "")):
                js(r"""const o = s[i++];""")
                declare o
                const r = pow()
                v = (v * r) if (o == "*") else ((v / r) if (o == "/") else (v % r))
            return v
        mul = _cbidb0_44
        @arrow
        def _cbidb0_45():
            let v = mul()
            while (s[i] == "+") or (s[i] == "-"):
                js(r"""const o = s[i++];""")
                declare o
                const r = mul()
                v = (v + r) if (o == "+") else (v - r)
            return v
        add = _cbidb0_45
        v = add()
        if (i != s.length) or (not isFinite(v)):
            raise 0
        return v
    @arrow
    def _cbidb0_46(v):
        if Number.isInteger(v) and (Math.abs(v) < 1e15):
            return v.toLocaleString("en-US")
        r = +v.toPrecision(10)
        return r.toExponential(6) if ((Math.abs(r) >= 1e15) or ((Math.abs(r) < 1e-6) and (r != 0))) else r.toLocaleString("en-US", {"maximumFractionDigits": 8})
    fmtNum = _cbidb0_46
    @arrow
    def _cbidb0_47(q):
        t = (" " + String(q).toLowerCase().replace(regex("[?=!]+", "g"), " ").replace(regex(",(?=\\d{3}\\b)", "g"), "")) + " "
        t = t.replace(regex("\\b(what is|what's|whats|calculate|compute|solve|how much is|how many is|work out|evaluate|equals?|tell me)\\b", "g"), " ").replace(regex("\\bplus\\b", "g"), "+").replace(regex("\\bminus\\b", "g"), "-").replace(regex("\\b(times|multiplied by)\\b", "g"), "*").replace(regex("\\b(divided by|over)\\b", "g"), "/").replace(regex("\\bto the power of\\b", "g"), "^").replace(regex("\\bsquared\\b", "g"), "^2").replace(regex("\\bcubed\\b", "g"), "^3").replace(regex("\\bsquare root of\\s*(\\d+(?:\\.\\d+)?)", "g"), "sqrt($1)").replace(regex("\\bsqrt\\s*(\\d+(?:\\.\\d+)?)", "g"), "sqrt($1)").replace(regex("(\\d)\\s*x\\s*(\\d)", "g"), "$1*$2").replace(regex("\\bmod\\b", "g"), "%").replace(regex("(\\d+(?:\\.\\d+)?)\\s*%\\s*of\\s*(\\d+(?:\\.\\d+)?)", "g"), "($1/100*$2)").replace(regex("\\bpercent\\b", "g"), "%").replace(regex("(\\d)\\s*×\\s*(\\d)", "g"), "$1*$2").replace(regex("×", "g"), "*").replace(regex("÷", "g"), "/").replace(regex("\\s+", "g"), " ").trim()
        if ((not regex("^[\\d+\\-*/^().%\\sa-z]+$", "").test(t)) or (t.length > 70)) or (not regex("\\d", "").test(t)):
            return None
        leftover = t.replace(regex("sqrt|cbrt|abs|round|floor|ceil|pi", "g"), "")
        if regex("[a-z]", "").test(leftover):
            return None
        if not regex("[+\\-*/^%]|sqrt|cbrt|abs|round|floor|ceil", "").test(t):
            return None
        try:
            const v = evalMath(t)
            return {"expr": t.replace(regex("\\*", "g"), " × ").replace(regex("\\/", "g"), " ÷ ").replace(regex("\\s+", "g"), " "), "value": v, "text": fmtNum(v)}
        except Exception as x:
            return None
    LW.calc = _cbidb0_47
    UNITS = {"length": {"m": 1, "meter": 1, "meters": 1, "metre": 1, "metres": 1, "km": 1000, "kilometer": 1000, "kilometers": 1000, "kilometre": 1000, "kilometres": 1000, "cm": 0.01, "centimeter": 0.01, "centimeters": 0.01, "mm": 0.001, "millimeter": 0.001, "millimeters": 0.001, "mi": 1609.344, "mile": 1609.344, "miles": 1609.344, "ft": 0.3048, "foot": 0.3048, "feet": 0.3048, "in": 0.0254, "inch": 0.0254, "inches": 0.0254, "yd": 0.9144, "yard": 0.9144, "yards": 0.9144}, "mass": {"kg": 1, "kilogram": 1, "kilograms": 1, "kilo": 1, "kilos": 1, "g": 0.001, "gram": 0.001, "grams": 0.001, "lb": 0.45359237, "lbs": 0.45359237, "pound": 0.45359237, "pounds": 0.45359237, "oz": 0.028349523, "ounce": 0.028349523, "ounces": 0.028349523, "tonne": 1000, "tonnes": 1000, "stone": 6.35029318}, "volume": {"l": 1, "liter": 1, "liters": 1, "litre": 1, "litres": 1, "ml": 0.001, "milliliter": 0.001, "milliliters": 0.001, "gal": 3.785411784, "gallon": 3.785411784, "gallons": 3.785411784, "qt": 0.946352946, "quart": 0.946352946, "quarts": 0.946352946, "cup": 0.2365882365, "cups": 0.2365882365, "tbsp": 0.0147867648, "tsp": 0.0049289216}, "speed": {"km/h": 1, "kph": 1, "kmh": 1, "mph": 1.609344, "m/s": 3.6, "knot": 1.852, "knots": 1.852}, "data": {"b": 1, "byte": 1, "bytes": 1, "kb": 1000, "mb": 1e6, "gb": 1e9, "tb": 1e12}}
    UNAME = {"m": "meters", "km": "kilometers", "cm": "centimeters", "mm": "millimeters", "mi": "miles", "ft": "feet", "in": "inches", "yd": "yards", "kg": "kilograms", "g": "grams", "lb": "pounds", "oz": "ounces", "l": "liters", "ml": "milliliters", "gal": "gallons", "qt": "quarts", "cup": "cups", "km/h": "km/h", "mph": "mph", "m/s": "m/s"}
    @arrow
    def _cbidb0_48(u):
        u = u.toLowerCase().replace(regex("\\.$", ""), "")
        alias = {"meter": "m", "meters": "m", "metre": "m", "metres": "m", "kilometer": "km", "kilometers": "km", "kilometre": "km", "kilometres": "km", "centimeter": "cm", "centimeters": "cm", "millimeter": "mm", "millimeters": "mm", "mile": "mi", "miles": "mi", "foot": "ft", "feet": "ft", "inch": "in", "inches": "in", "yard": "yd", "yards": "yd", "kilogram": "kg", "kilograms": "kg", "kilo": "kg", "kilos": "kg", "gram": "g", "grams": "g", "lbs": "lb", "pound": "lb", "pounds": "lb", "ounce": "oz", "ounces": "oz", "liter": "l", "liters": "l", "litre": "l", "litres": "l", "milliliter": "ml", "milliliters": "ml", "gallon": "gal", "gallons": "gal", "quart": "qt", "quarts": "qt", "cups": "cup", "kph": "km/h", "kmh": "km/h", "knots": "knot", "celsius": "c", "centigrade": "c", "fahrenheit": "f", "kelvin": "k", "°c": "c", "°f": "f", "degrees": "", "degree": ""}
        return alias[u] if (alias[u] != None) else u
    canon = _cbidb0_48
    @arrow
    def _cbidb0_49(q):
        t = String(q).toLowerCase().replace(regex("[?!]+", "g"), " ").replace(regex(",", "g"), "").replace(regex("\\s+", "g"), " ").trim().replace(regex("\\b(in|to|into)\\s+(a|an|one)\\s+", ""), "$1 1 ")
        m = regex("(?:convert\\s+|how many\\s+([a-z/°]+)\\s+(?:are |is )?(?:in|there in)\\s+)?(-?\\d+(?:\\.\\d+)?)\\s*(?:degrees?\\s*)?([a-z°/]+)\\s*(?:to|in|into|as|equals?)\\s*(?:degrees?\\s*)?([a-z°/]+)", "").exec(t) or regex("how many\\s+([a-z°/]+)\\s+(?:are |is )?(?:in|there in)\\s+(-?\\d+(?:\\.\\d+)?)?\\s*([a-z°/]+)", "").exec(t)
        if not m:
            return None
        let n
        let a
        let b
        if m.length == 5:
            n = parseFloat(m[2])
            a = canon(m[3])
            b = canon(m[4])
            if (m[1] and (not isNaN(n))) and (not m[0].startsWith("convert")):
                b = canon(m[1])
        else:
            n = parseFloat(m[2]) if (m[2] != None) else 1
            a = canon(m[3])
            b = canon(m[1])
        if isNaN(n):
            return None
        temp = {"c": 1, "f": 1, "k": 1}
        if temp[a] and temp[b]:
            const c = n if (a == "c") else ((((n - 32) * 5) / 9) if (a == "f") else (n - 273.15))
            const out = c if (b == "c") else ((((c * 9) / 5) + 32) if (b == "f") else (c + 273.15))
            return {"text": (fmtNum(+out.toFixed(2)) + " °") + b.toUpperCase(), "line": (((((fmtNum(n) + " °") + a.toUpperCase()) + " is ") + fmtNum(+out.toFixed(2))) + " °") + b.toUpperCase()}
        for k in Object.keys(UNITS):
            const U = UNITS[k]
            const ka = Object.keys(U).find(lambda x: canon(x) == a)
            const kb = Object.keys(U).find(lambda x: canon(x) == b)
            if (ka != None) and (kb != None):
                const v = (n * U[ka]) / U[kb]
                const label = UNAME[canon(b)] or b
                return {"text": (fmtNum(+v.toPrecision(8)) + " ") + label, "line": (((((fmtNum(n) + " ") + (UNAME[canon(a)] or a)) + " is ") + fmtNum(+v.toPrecision(8))) + " ") + label}
        return None
    LW.convert = _cbidb0_49
    HOLI = {"christmas": [11, 25], "new year": [0, 1], "new year's": [0, 1], "halloween": [9, 31], "valentine": [1, 14], "valentine's day": [1, 14], "independence day": [6, 4], "april fools": [3, 1], "earth day": [3, 22]}
    @arrow
    def _cbidb0_50(q):
        t = String(q).toLowerCase().replace(regex("[?!.]+", "g"), " ").replace(regex("\\s+", "g"), " ").trim()
        now = new Date()
        loc = (((typeof(navigator)) != "undefined") and navigator.language) or "en-US"
        if regex("^(what('?s| is) )?(today'?s date|the date( today)?|the date now|what day is it( today)?|what is today|what day is today|todays date)$", "").test(t) or regex("^what date is it", "").test(t):
            return {"text": now.toLocaleDateString(loc, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"})}
        if regex("^(what('?s| is) )?(the )?(current )?time( is it| now| right now)?$", "").test(t) or regex("^what time is it", "").test(t):
            return {"text": now.toLocaleTimeString(loc, {"hour": "numeric", "minute": "2-digit"})}
        um = regex("(?:how many days|how long|days)\\s*(?:are there |is it |left )?(?:until|till|to|before)\\s+(.+)$", "").exec(t)
        if um:
            const what = um[1].replace(regex("^the\\s+", ""), "").trim()
            let d = None
            let name = what
            const iso = regex("^(\\d{4})-(\\d{2})-(\\d{2})$", "").exec(what)
            if iso:
                d = new Date(+iso[1], (+iso[2]) - 1, +iso[3])
            else:
                const k = Object.keys(HOLI).find(lambda x: (what == x) or what.startsWith(x))
                if k:
                    d = new Date(now.getFullYear(), HOLI[k][0], HOLI[k][1])
                    if d < new Date(now.getFullYear(), now.getMonth(), now.getDate()):
                        d = new Date(now.getFullYear() + 1, HOLI[k][0], HOLI[k][1])
                    name = k
            if d:
                const days = Math.round((d - new Date(now.getFullYear(), now.getMonth(), now.getDate())) / 86400000)
                return {"text": "That is today" if (days == 0) else (((days + (" day" if (days == 1) else " days")) + " to go") if (days > 0) else (Math.abs(days) + " days ago")), "name": name}
        return None
    LW.dateQ = _cbidb0_50
    # facts with typo tolerance: words the shelf does not know are matched to a known word one or two letters away
    @arrow
    def _cbidb0_51(a, b, max):
        if Math.abs(a.length - b.length) > max:
            return max + 1
        prev = Array.from({"length": b.length + 1}, lambda _, i: i)
        cfor let i = 1; i <= a.length; i += 1:
            let cur = [i]
            let best = i
            cfor let j = 1; j <= b.length; j += 1:
                cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (0 if (a[i - 1] == b[j - 1]) else 1))
                best = Math.min(best, cur[j])
            if best > max:
                return max + 1
            cfor let j = 0; j <= b.length; j += 1:
                prev[j] = cur[j]
        return prev[b.length]
    lev = _cbidb0_51
    @arrow
    def _cbidb0_52(q):
        if not F:
            return q
        known = F.idf
        vocab = None
        @arrow
        def _cbidb0_53(w):
            lw = w.toLowerCase()
            if (known[stem(lw)] != None) or FSTOP.has(lw):
                return w
            vocab = vocab or Object.keys(known)
            max = 2 if (lw.length >= 8) else 1
            best = None
            bd = 99
            for v in vocab:
                if Math.abs(v.length - lw.length) > (max + 1):
                    continue
                const d = lev(stem(lw), v, max)
                if d < bd:
                    bd = d
                    best = v
                    if d == 1:
                        break
            return best if (best and (bd <= max)) else w
        return String(q).replace(regex("[A-Za-z']{5,}", "g"), _cbidb0_53)
    LW.fixTypos = _cbidb0_52
    @arrow
    def _cbidb0_54(q, skip):
        if not F:
            return []
        Q = [*new Set(ftoks(q))]
        if not Q.length:
            return []
        w = lambda t: F.idf[t] or 0.6
        QW = Q.reduce(lambda a, t: a + w(t), 0)
        out = []
        @arrow
        def _cbidb0_55(it, i):
            if skip and (skip.indexOf(i) >= 0):
                return
            best = 0
            @arrow
            def _cbidb0_56(P):
                S = new Set(P)
                m = 0
                @arrow
                def _cbidb0_57(t):
                    if S.has(t):
                        m += w(t)
                Q.forEach(_cbidb0_57)
                PW = P.reduce(lambda a, t: a + w(t), 0)
                sc = m / Math.sqrt(QW * PW)
                if sc > best:
                    best = sc
            it.p.forEach(_cbidb0_56)
            if best > 0.25:
                out.push({"i": i, "score": best, "a": it.a})
        F.items.forEach(_cbidb0_55)
        return out.sort(lambda a, b: b.score - a.score).slice(0, 4)
    LW.factNear = _cbidb0_54
    # ---------- 7. summaries (extractive: only your own sentences, nothing made up) ----------
    SUM_STOP = new Set("a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no if then than so but also into out up down over about how what when where which who more most some any each other such only just very too have has had i my me he she his her their there here".split(" "))
    def plainText(md):
        return String(md or "").replace(regex("```[\\s\\S]*?```", "g"), " ").replace(regex("^::[a-z]+.*$", "gm"), " ").replace(regex("^::end$", "gm"), " ").replace(regex("^\\|[ -:|{}a-z]*\\|\\{?[a-z]*\\}?$", "gm"), " ").replace(regex("^\\|(.+)\\|$", "gm"), lambda m, r: r.split("|").join(". ")).replace(regex("#[A-Z]{1,2}#([^#\\n]*)#[#_~=\\]\\[>-]?", "g"), "$1").replace(regex("\\+\\+[A-Z]{1,2}[^A-Za-z0-9\\s]{1,3}([^+\\n]*)\\+\\+", "g"), "$1").replace(regex("!!?[#:;=\\[\\]\\-_0-9]*[A-Z]{1,2}#([^#\\n]*)#", "g"), "$1").replace(regex("\\[([^\\]]+)\\]\\([^)]*\\)", "g"), "$1").replace(regex("\\*\\*([^*]+)\\*\\*", "g"), "$1").replace(regex("__([^_]+)__", "g"), "$1").replace(regex("\\*([^*\\n]+)\\*", "g"), "$1").replace(regex("`([^`]+)`", "g"), "$1").replace(regex("^[-*+] \\[[ xX]\\] ", "gm"), "").replace(regex("^[-*+] ", "gm"), "").replace(regex("^\\d+\\. ", "gm"), "").replace(regex("^>+ ?", "gm"), "").replace(regex("^-# ", "gm"), "").replace(regex("\\{[a-z]+\\}", "g"), "").replace(regex("::[a-z]+\\{[^}]*\\}", "g"), " ")
    # ---------- 8. questions about a document: the best matching sentences of the document itself ----------
    @arrow
    def _cbidb0_58(md, q):
        src = String(md or "")
        body = plainText(src.replace(regex("^#{1,6}\\s+(.*)$", "gm"), "$1."))
        sents = []
        @arrow
        def _cbidb0_59(para):
            @arrow
            def _cbidb0_60(x):
                x = x.replace(regex("\\s+", "g"), " ").replace(regex("^[-*+]\\s+", ""), "").trim()
                if (x.split(" ").length >= 3) and regex("[a-z]{3}", "i").test(x):
                    sents.push(x)
            para.trim().split(regex("(?<=[.!?])\\s+(?=[A-Z\"'(\\[])", "")).forEach(_cbidb0_60)
        body.split(regex("\\n+", "")).forEach(_cbidb0_59)
        if sents.length < 2:
            return None
        qt = toks(String(q or "")).filter(lambda w: ((not SUM_STOP.has(w)) and (w.length > 2)) and (not regex("^(say|says|said|doc|document|page|tell|mention|mentions|about|written|text|note|notes)$", "").test(w))).map(stem)
        if not qt.length:
            return None
        df = {}
        @arrow
        def _cbidb0_61(x):
            set = new Set(toks(x).map(stem))
            @arrow
            def _cbidb0_62(w):
                df[w] = (df[w] or 0) + 1
            set.forEach(_cbidb0_62)
            return set
        st = sents.map(_cbidb0_61)
        idf = lambda w: Math.log(1 + (sents.length / (1 + (df[w] or 0))))
        @arrow
        def _cbidb0_63(x, i):
            sc = 0
            hit = 0
            @arrow
            def _cbidb0_64(w):
                if st[i].has(w):
                    sc += idf(w)
                    hit += 1
            qt.forEach(_cbidb0_64)
            return {"x": x, "i": i, "sc": (sc / Math.sqrt(Math.max(4, st[i].size))) * (0.6 + ((0.4 * hit) / qt.length)), "hit": hit}
        scored = sents.map(_cbidb0_63).filter(lambda r: r.hit > 0).sort(lambda a, b: b.sc - a.sc)
        if (not scored.length) or ((scored[0].hit < Math.min(2, qt.length)) and (scored[0].sc < 0.35)):
            return None
        return scored.slice(0, 2).filter(lambda r, k: (k == 0) or (r.sc > (scored[0].sc * 0.6))).sort(lambda a, b: a.i - b.i).map(lambda r: r.x)
    LW.askDoc = _cbidb0_58
    @arrow
    def _cbidb0_65(md, o):
        o = o or {}
        src = String(md or "")
        heads = []
        @arrow
        def _cbidb0_66(l):
            m = regex("^(#{1,6})\\s+(.+)$", "").exec(l)
            if m:
                const t = plainText(m[2]).replace(regex("\\s*#+\\s*$", ""), "").trim()
                if t and (m[1].length <= 3):
                    heads.push(t)
        src.split("\n").forEach(_cbidb0_66)
        body = plainText(src.replace(regex("^#{1,6}\\s+.*$", "gm"), " "))
        words = body.split(regex("\\s+", "")).filter(Boolean).length
        sents = []
        @arrow
        def _cbidb0_67(para, pi):
            @arrow
            def _cbidb0_68(s, si):
                s = s.replace(regex("\\s+", "g"), " ").trim()
                n = s.split(" ").length
                if ((n >= 5) and (n <= 60)) and regex("[a-z]{3}", "i").test(s):
                    sents.push({"s": s, "pi": pi, "si": si, "n": n})
            para.trim().split(regex("(?<=[.!?])\\s+(?=[A-Z\"'(\\[])", "")).forEach(_cbidb0_68)
        body.split(regex("\\n+", "")).forEach(_cbidb0_67)
        stats = {"words": words, "sentences": sents.length, "sections": heads.length, "tasks": (src.match(regex("^[-*+] \\[ \\]", "gm")) or []).length, "done": (src.match(regex("^[-*+] \\[[xX]\\]", "gm")) or []).length, "placeholders": (src.match(regex("#Y#[^#\\n]+#", "g")) or []).length, "minutes": Math.max(1, Math.round(words / 200))}
        if sents.length < 2:
            return {"empty": True, "stats": stats}
        tf = {}
        @arrow
        def _cbidb0_70(x):
            @arrow
            def _cbidb0_71(w):
                if (not SUM_STOP.has(w)) and (w.length > 2):
                    const k = stem(w)
                    tf[k] = (tf[k] or 0) + 1
            return toks(x.s).forEach(_cbidb0_71)
        sents.forEach(_cbidb0_70)
        titleWords = new Set(toks(heads[0] or "").map(stem))
        maxTf = Math.max(*Object.values(tf), 1)
        @arrow
        def _cbidb0_72(x, idx):
            ws = toks(x.s).filter(lambda w: (not SUM_STOP.has(w)) and (w.length > 2)).map(stem)
            sc = ws.reduce(lambda a, w: a + ((tf[w] or 0) / maxTf), 0) / Math.sqrt(ws.length or 1)
            if idx < 3:
                sc *= 1.25 - (idx * 0.07)
            if x.si == 0:
                sc *= 1.12
            @arrow
            def _cbidb0_73(w):
                if titleWords.has(w):
                    sc *= 1.06
            ws.forEach(_cbidb0_73)
            if regex("\\d", "").test(x.s):
                sc *= 1.04
            if x.n > 40:
                sc *= 0.85
            x.sc = sc
            x.idx = idx
        sents.forEach(_cbidb0_72)
        k = 3 if (o.length == "short") else (8 if (o.length == "long") else 5)
        chosen = []
        @arrow
        def _cbidb0_74(x):
            if chosen.length >= k:
                return
            a = new Set(toks(x.s).filter(lambda w: not SUM_STOP.has(w)).map(stem))
            @arrow
            def _cbidb0_75(c):
                b = toks(c.s).filter(lambda w: not SUM_STOP.has(w)).map(stem)
                inter = b.filter(lambda w: a.has(w)).length
                return (inter / Math.max(1, Math.min(a.size, b.length))) > 0.6
            dup = chosen.some(_cbidb0_75)
            if not dup:
                chosen.push(x)
        sents.slice().sort(lambda a, b: b.sc - a.sc).forEach(_cbidb0_74)
        chosen.sort(lambda a, b: a.idx - b.idx)
        js(r"""const terms = Object.entries(tf).filter(([w]) => w.length > 3).sort((a, b) => b[1] - a[1]).slice(0, 6).map(([w]) => { const raw = body.match(new RegExp('\\b' + w + '[a-z]*\\b', 'i')); return raw ? raw[0].toLowerCase() : w; });""")
        declare terms
        return {"sentences": chosen.map(lambda c: c.s), "terms": [*new Set(terms)], "heads": heads, "stats": stats, "title": heads[0] or ""}
    LW.summarize = _cbidb0_65
    root.LibWrite = LW
    if ((typeof(module)) != "undefined") and module.exports:
        module.exports = LW
_cbidb0_1(window if ((typeof(window)) != "undefined") else globalThis)
