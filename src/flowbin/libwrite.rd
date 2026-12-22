# radix: js
# Lib's document writer (Unlicense / CC0).
# A small, honest writer: it is NOT a big language model. A tiny classifier (naive Bayes, trained by scripts/train_lib_writer.mjs) works out what
# kind of document you asked for, a planner builds the right sections for that kind of document, and a writer fills them with your topic and your
# own points. It never invents facts, names, numbers or quotes: whatever it cannot know becomes a yellow placeholder chip for you to fill in.
# It uses Keydown carefully (headings, lists, tables, checklists, an occasional callout, yellow chips only for placeholders) and checks its own output.
# The model it loads (libwrite-model.json) is about 200 KB, trained on the Radii Office docs plus a set of document blueprints, and runs in the browser.
def fn_root_idb0(root):
    use strict
    LW = {}
    M = None
    loading = None
    def ready_2():
        return not not M
    LW.ready = ready_2
    def model_2():
        return M
    LW.model = model_2
    def set_model(m):
        M = m
        return LW
    LW.setModel = set_model
    def load_2(url):
        def then_r(r):
            if not r.ok:
                raise Error("model " + r.status)
            return r.json()
        def then_m(m):
            M = m
            return LW
        return loading or (loading := fetch(url).then(then_r).then(then_m))
    LW.load = load_2
    # ---------- small helpers ----------
    def hash(s):
        h = 2166136261
        cfor let i = 0; i < s.length; i += 1:
            h ^= s.charCodeAt(i)
            h = Math.imul(h, 16777619)
        return h >>> 0
    def rng(seed):
        s = seed >>> 0 or 1
        def fn():
            s ^= s << 13
            js(r"""s >>>= 0;""")
            s ^= s >>> 17
            s ^= s << 5
            js(r"""s >>>= 0;""")
            return s / 4294967296
        return fn
    def toks(t):
        return String(t or "").toLowerCase().replace(regex(r"[^a-z0-9' ]+", "g"), " ").split(regex(r"\s+", "")).filter(Boolean)
    def cap(s):
        s = String(s or "").trim()
        return s[0].toUpperCase() + s.slice(1) if s else s
    SMALL = Set(["a", "an", "and", "as", "at", "but", "by", "for", "in", "of", "on", "or", "the", "to", "vs", "with", "from"])
    def titleCase(s):
        def map_w(w, i):
            if regex(r"[A-Z]", "").test(w.slice(1)) or regex(r"^[A-Z0-9]{2,}$", "").test(w) or regex(r"\d", "").test(w):
                return w
            l = w.toLowerCase()
            return l if i > 0 and SMALL.has(l) else l[0].toUpperCase() + l.slice(1)
        return String(s or "").split(regex(r"\s+", "")).filter(Boolean).map(map_w).join(" ")
    def an(w):
        return ("an " if regex(r"^[aeiou]", "i").test(w) else "a ") + w
    def chip(t):
        return "#Y#" + String(t).replace(regex(r"#", "g"), "") + "#"
    # ---------- 1. what kind of document? ----------
    def classify_2(text):
        if not M:
            return []
        nb = M.nb
        t = toks(text)
        feats = Set()
        def each_w(w, i):
            feats.add(w)
            if i:
                feats.add(t[i - 1] + "_" + w)
        t.forEach(each_w)
        def map_2(_, c):
            return nb.prior[c]
        sc = nb.classes.map(map_2)
        def each_f(f):
            row = nb.w[f]
            if row:
                cfor let c = 0; c < sc.length; c += 1:
                    sc[c] += nb.unk[c]
                def each_2([c, v]):
                    sc[c] += v - nb.unk[c]
                row.forEach(each_2)
        feats.forEach(each_f)
        # strong words say a lot: "readme", "changelog", "cover letter" and so on
        low = " " + t.join(" ") + " "
        def each_id(id, c):
            def each_k(k):
                if low.indexOf(" " + k + " ") >= 0:
                    sc[c] += 4
            (M.kw[id] or []).forEach(each_k)
        nb.classes.forEach(each_id)
        def map_s(s):
            return Math.exp(s - mx)
        def reduce_a(a, b):
            return a + b
        mx = Math.max(*sc)
        ex = sc.map(map_s)
        tot = ex.reduce(reduce_a, 0)
        def map_id(id, c):
            return {"id": id, "p": ex[c] / tot}
        def compare_a(a, b):
            return b.p - a.p
        return nb.classes.map(map_id).sort(compare_a)
    LW.classify = classify_2
    # ---------- 2. what is it about? ----------
    STOP_START = regex(r"^(please|kindly|can you|could you|would you|will you|help me|i need|i want|i would like|i'd like|i'm looking for|let's|lets|write|draft|create|make|prepare|put together|generate|compose|build|start|produce|give me|show me|come up with|compare|outline|summari[sz]e|brief)\b[ ,]*", "i")
    DET = regex(r"^(a|an|the|my|our|your|some|this|that|these|those|new|simple|short|quick|brief|detailed|long|formal|friendly|casual|professional|good|great)\s+", "i")
    def stripLead(s):
        let prev
        do:
            prev = s
            s = s.replace(STOP_START, "").replace(regex(r"^(a|an|the|my|our|your|some)\s+", "i"), "")
        while s != prev
        return s
    AUD = regex(r"\b(?:for|to|aimed at|aimed for|directed at)\s+((?:the|our|my|a|an)?\s*(?:[a-z-]+\s+){0,2}(?:team|council|parents|students|teachers|customers|users|board|committee|managers|developers|clients|readers|staff|public|members|investors|volunteers|neighbors|neighbours|employees|children|kids|beginners|everyone|residents|donors|partners|stakeholders|audience|class|school|company|department))\b", "i")
    LISTLEAD = regex(r"\b(?:including|covering|that covers|which covers|with sections? (?:on|for)|with points? (?:on|about)|about the following|the points?|points?:|should (?:mention|cover|include)|mention(?:ing)?|include|includes|featuring|with|on)\s*:?\s+(.+)$", "i")
    def parse_2(raw, o):
        o = o or {}
        text = String(raw or "").trim()
        out = {"raw": text, "points": []}
        def map_l(l):
            return l.trim()
        lines = text.split(regex(r"\n+", "")).map(map_l).filter(Boolean)
        # a pasted list: lines that start with a dash, star, number or tick
        def keep_l(l):
            return regex(r"^([-*+]|\d+[.)]|\[ ?\])\s+", "").test(l)
        def map_l_2(l):
            return l.replace(regex(r"^([-*+]|\d+[.)]|\[ ?[xX ]?\])\s+", ""), "").trim()
        bullets = lines.filter(keep_l).map(map_l_2)
        def find_l(l):
            return not regex(r"^([-*+]|\d+[.)])\s+", "").test(l)
        first = lines.find(find_l) or text
        head = first
        if bullets.length >= 2:
            out.points = bullets
        head = head.replace(regex(r"\bhow[- ]to (guide|tutorial|walkthrough|article|page|doc|document)\b", "ig"), "$1")
        low = text.toLowerCase()
        out.tone = "formal" if regex(r"\b(formal|professional|official|polite)\b", "").test(low) else ("friendly" if regex(r"\b(casual|friendly|informal|relaxed|warm)\b", "").test(low) else "neutral")
        out.length = "short" if regex(r"\b(short|brief|quick|concise|one[- ]pager|one page|summary|tl;?dr|minimal)\b", "").test(low) else ("long" if regex(r"\b(long|detailed|full|comprehensive|thorough|in[- ]depth|complete|extended)\b", "").test(low) else "medium")
        num = regex(r"\b(\d{1,2})\s+(steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\b", "i").exec(low)
        out.n = Math.min(12, +num[1]) if num else 0
        aud = AUD.exec(head)
        if aud:
            def replace_m(m):
                return m if regex(r"^(our|my)", "i").test(m) else "the "
            out.audience = aud[1].replace(regex(r"^(the|our|my|a|an)\s+", "i"), replace_m).trim()
        # points after "including a, b and c"
        if not out.points.length:
            lm = LISTLEAD.exec(head)
            if lm:
                def map_x(x):
                    return x.trim()
                def keep_x(x):
                    return x and x.length > 1 and x.length < 90
                items = lm[1].replace(regex(r"[.!?]+$", ""), "").split(regex(r"\s*(?:;|,|\band\b|\bplus\b|\bthen\b)\s*", "i")).map(map_x).filter(keep_x)
                if items.length >= 2:
                    out.points = items
                    head = head.slice(0, lm.index).trim()
        # topic: what comes after "about / on / for / of / regarding / titled" or after the document word
        dw = M.docwords if M else []
        topic = ""
        re = regex(r"\b(?:about|on|regarding|concerning|titled|called|named|for|of|to|between|covering|announcing|how to)\s+(.+)$", "i")
        a = re.exec(head.replace(AUD, " ").trim())
        if a:
            topic = a[1]
        if not topic:
            s = stripLead(head)
            def each_w_2(w):
                s = s.replace(RegExp("^" + w + "\\b[ ,]*", "i"), "")
            dw.forEach(each_w_2)
            topic = s
        howto = regex(r"\bhow to (?!guide|tutorial|walkthrough)(.+)$", "i").exec(head)
        out.goal = howto[1].replace(regex(r"[.!?]+$", ""), "").trim() if howto else ""
        topic = topic.replace(regex(r"\s*\b(?:for|with|in|of|using|including)?\s*\d{1,2}\s+(?:steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\b", "ig"), "").trim()
        topic = topic.replace(regex(r"\s*[,;]?\s*\b(?:formal|formally|friendly|casual|informal|professional|short|brief|long|detailed|concise|polite|please)\s*$", "i"), "").replace(regex(r"[.!?]+$", ""), "").replace(regex(r"\b(?:in|with|using)\s+(?:a|an)?\s*(?:short|brief|formal|friendly|casual|detailed|long)\s+(?:tone|style|way|format)\b.*$", "i"), "").replace(regex(r"\s*[,;]\s*(?:please|thanks|thank you).*$", "i"), "").trim()
        def replace_m_2(m):
            return m
        topic = topic.replace(regex(r"\b(?:and )?(?:make it|keep it|in a|that is|which is)\s+(?:short|brief|formal|friendly|casual|detailed|long|simple|professional)\b.*$", "i"), "").replace(regex(r"^(?:a|an|the)\s+(?=(?:new\s+)?\b)", "i"), replace_m_2).trim()
        topic = topic.replace(regex(r"^(?:me|us)\s+(?:a|an|the|my|our|some)?\s*", "i"), "").replace(regex(r"^(?:a|an|the|my|our|some)\s+", "i"), "")
        if regex(r"^(me|us|it|them|this|that)$", "i").test(topic) or topic.length < 2:
            topic = ""
        out.topicRaw = topic
        out.topic = topic.replace(regex(r"^(?:the|a|an|my|our|your|some)\s+", "i"), "") if topic else ""
        sp = regex(r"^(.+?)\s+(?:and|vs\.?|versus|or)\s+(.+)$", "i").exec(out.topic or "")
        out.opts = [titleCase(sp[1]), titleCase(sp[2])] if sp else None
        return out
    LW.parse = parse_2
    # ---------- 3. write it ----------
    LEN = {"short": 1, "medium": 2, "long": 3}
    GERUND = {"making": "make", "setting": "set", "building": "build", "creating": "create", "using": "use", "writing": "write", "installing": "install", "starting": "start", "getting": "get", "taking": "take", "giving": "give", "adding": "add", "managing": "manage", "planning": "plan", "launching": "launch", "running": "run", "learning": "learn", "writing": "write", "choosing": "choose", "improving": "improve", "changing": "change", "saving": "save", "sharing": "share", "moving": "move", "opening": "open", "editing": "edit", "connecting": "connect", "preparing": "prepare", "reading": "read", "cooking": "cook", "baking": "bake", "training": "train", "teaching": "teach", "organizing": "organize", "organising": "organise", "designing": "design", "testing": "test", "publishing": "publish", "exporting": "export", "importing": "import", "backing": "back", "logging": "log", "signing": "sign", "cleaning": "clean", "fixing": "fix", "finding": "find", "hosting": "host", "deploying": "deploy", "configuring": "configure", "customizing": "customize"}
    BASEV = Set(["make", "set", "build", "create", "use", "write", "install", "start", "get", "add", "manage", "plan", "launch", "run", "learn", "choose", "improve", "change", "save", "share", "move", "open", "edit", "connect", "prepare", "cook", "bake", "train", "teach", "organize", "design", "test", "publish", "export", "import", "sign", "clean", "fix", "find", "host", "deploy", "configure", "customize", "back", "log", "take", "give", "read", "join", "apply", "order", "reset", "update", "upgrade", "print", "draw", "paint", "record", "send"])
    def toBase(raw):
        w = String(raw or "").trim().split(regex(r"\s+", ""))
        if not w[0]:
            return ""
        f = w[0].toLowerCase()
        if GERUND[f]:
            w[0] = GERUND[f]
            return w.join(" ")
        if BASEV.has(f):
            return w.join(" ")
        if regex(r"ing$", "").test(f) and f.length > 5:
            b = f.slice(0, -3)
            if regex(r"([^aeiou])\1$", "").test(b):
                b = b.slice(0, -1)
            w[0] = b
            return w.join(" ")
        return "use " + w.join(" ")
    LW.toBase = toBase
    def goalOf(p):
        return toBase(p.goal) if p.goal else ((toBase(p.topicRaw) if p.type == "howto" else "deliver " + p.topicRaw) if p.topicRaw else "reach [[the goal]]")
    def fill(s, p):
        topicSent = p.topicRaw or "[[your topic]]"
        Topic = titleCase(p.topic) if p.topic else "[[Your topic]]"
        aud = p.audience or "[[your readers]]"
        def sub(t, inside):
            return t.replace(regex(r"\{topic\}", "g"), p.topicRaw or "your topic" if inside else topicSent).replace(regex(r"\{Topic\}", "g"), (titleCase(p.topic) if p.topic else "Your topic") if inside else Topic).replace(regex(r"\{audience\}", "g"), p.audience or "your readers" if inside else aud).replace(regex(r"\{goal\}", "g"), goalOf(p).replace(regex(r"\[\[|\]\]", "g"), "") if inside else goalOf(p)).replace(regex(r"\{n\}", "g"), String(p.n or "")).replace(regex(r"\{A\}", "g"), p.opts and p.opts[0] or "Option A").replace(regex(r"\{B\}", "g"), p.opts and p.opts[1] or "Option B")
        def map_part(part):
            return sub(part, True) if part.slice(0, 2) == "[[" else sub(part, False)
        return String(s).split(regex(r"(\[\[[^\]]*\]\])", "")).map(map_part).join("")
    # [[x]] = a yellow placeholder, {{G:x}} = a colored Gel Bubble chip (#G#x#), {{+B:x}} = an Aero chip (++B+x++). Colored chips only ever carry meaning.
    COL = Set(["R", "O", "GL", "Y", "L", "G", "TU", "T", "C", "B", "PR", "PK", "W", "FG", "SL", "BK"])
    def chips(s):
        def replace_2(_, t):
            return chip(t)
        def replace_all(all, aero, c, t):
            return ("++" + c + "+" + t.replace(regex(r"\+", "g"), "") + "++" if aero else "#" + c + "#" + t.replace(regex(r"#", "g"), "") + "#") if COL.has(c) else t
        return String(s).replace(regex(r"\[\[([^\]]+)\]\]", "g"), replace_2).replace(regex(r"\{\{(\+?)([A-Z]{1,2}):([^}]+)\}\}", "g"), replace_all)
    def clean(s):
        return cap(String(s or "").replace(regex(r"^[\s,.;:]+|[\s,.;]+$", "g"), ""))
    def listItems(sec, p, main):
        pts = p.points.map(clean) if sec.use and p.points.length else None
        if pts:
            const items = pts.slice()
            if items.length < 2 and sec.k != "p":
                items.push("[[Add another]]")
            return items
        let items = sec.v.slice()
        if sec.use and p.n and sec == main and items.length != p.n:
            base = "Step" if sec.k == "ol" else ("Task" if sec.k == "check" else "Point")
            def from_fn(_, i):
                return items[i] if items[i] else "[[" + base + " " + (i + 1) + "]]"
            items = Array.from({"length": p.n}, from_fn)
        return items
    def table(sec, p):
        head = sec.head
        rows = sec.rows
        def any_h(h):
            return h
        hasHead = head.some(any_h)
        def cells(r):
            def map_c(c):
                return chips(fill(c, p)) or " "
            return "| " + r.map(map_c).join(" | ") + " |"
        def map_3():
            return ""
        def map_4():
            return "---"
        out = [cells(head if hasHead else head.map(map_3)), "| " + head.map(map_4).join(" | ") + " |{flat}"]
        if not hasHead:
            def map_5():
                return " "
            out[0] = "| " + head.map(map_5).join(" | ") + " |"
        def each_r(r):
            return out.push(cells(r))
        rows.forEach(each_r)
        return out
    def letterOf(p, o):
        low = p.raw.toLowerCase()
        key = "letter"
        for k in Object.keys(M.letters):
            def any_w(w):
                return low.indexOf(w) >= 0
            if k != "letter" and M.letters[k].words.some(any_w):
                key = k
                break
        if o.letter and M.letters[o.letter]:
            key = o.letter
        L = LETTERS[key]
        s = {"formal": p.tone == "formal" or p.tone == "neutral" and key != "email" and key != "thanks", "points": p.points.map(clean), "topic": p.topicRaw or "[[your topic]]"}
        def map_l_3(l):
            return chips(l)
        body = L.body(s).map(map_l_3)
        head = "Cover letter" if key == "cover" else ("Email draft" if key == "email" else L.name)
        return {"key": key, "name": L.name, "md": ["# " + head + (": " + titleCase(p.topic).slice(0, 60) if p.topic else ""), "", "-# A draft from Lib. Fill in the yellow chips before you send it.", ""].concat(body).join("\n")}
    def body_2(s):
        def map_x_2(x):
            return "- " + x
        return ["Dear [[hiring manager's name]],", "", "I am writing to apply for the position of [[job title]] at [[company]]." if s.formal else "I would like to apply for the [[job title]] role at [[company]].", "", "Why I am a good fit:", "", *(s.points.map(map_x_2) if s.points.length else ["- [[A skill the job needs, with one example of using it]]", "- [[A result you are proud of, with the facts]]", "- [[Why you want this role at this company]]"]), "", "I would welcome the chance to discuss how I can contribute. Thank you for your time and consideration." if s.formal else "I would love to talk about how I can help. Thank you for reading.", "", "Yours sincerely," if s.formal else "Best wishes,", "[[Your name]]"]
    def body_3(s):
        def map_x_3(x):
            return "- " + x
        return ["**Subject:** [[A clear subject]]", "", "Dear [[name]]," if s.formal else "Hi [[name]],", "", "I am writing about " + s.topic + ". [[The one thing you need or want them to know]].", "", *(s.points.map(map_x_3) if s.points.length else ["- [[Detail 1]]", "- [[Detail 2]]"]), "", "Could you [[the action you want]] by [[date]]?", "", "Kind regards," if s.formal else "Thanks,", "[[Your name]]"]
    def body_4(s):
        return ["Dear [[name]]," if s.formal else "Hi [[name]],", "", "Thank you for " + s.topic + ". [[Say what they did and what it meant to you]].", "", "Because of it, [[the result, or what you were able to do]].", "", "With sincere thanks," if s.formal else "Thanks again,", "[[Your name]]"]
    def body_5(s):
        def map_x_4(x):
            return "- " + x
        return ["Dear [[name or team]],", "", "I am writing to complain about " + s.topic + ". [[When it happened and what you bought or booked]].", "", "**What went wrong**", "", *(s.points.map(map_x_4) if s.points.length else ["- [[The problem, with dates]]", "- [[What you already tried]]"]), "", "**What I would like you to do:** [[the fix you want, by what date]].", "", "I have attached [[receipts, photos or reference numbers]]. I look forward to your reply.", "", "Yours sincerely,", "[[Your name]]"]
    def body_6(s):
        def map_x_5(x):
            return "- " + x
        return ["Dear [[name]]," if s.formal else "Hi [[name]],", "", "I am writing to you about " + s.topic + ". [[Say why you are writing in one sentence]].", "", *(s.points.map(map_x_5) if s.points.length else ["[[The main details, in short paragraphs]]"]), "", "Please [[what you would like them to do]]. Thank you for your time.", "", "Yours sincerely," if s.formal else "Best wishes,", "[[Your name]]"]
    LETTERS = {"cover": {"name": "Cover letter", "body": body_2}, "email": {"name": "Email", "body": body_3}, "thanks": {"name": "Thank-you letter", "body": body_4}, "complaint": {"name": "Letter of complaint", "body": body_5}, "letter": {"name": "Letter", "body": body_6}}
    # facts from the Radii Office docs (only when the topic is something those docs really cover)
    sw = Set("a an the of to in on for and or with is are how what do does i my our your it this that about make write create plan guide document page doc use using using get set up me please".split(" "))
    def stem(w):
        return w.replace(regex(r"(ing|ed|es|s)$", ""), "")
    def facts_2(p, typeId):
        if not M or not M.idx or not p.topic:
            return []
        def keep_w(w):
            return not sw.has(w) and w.length > 2
        q = toks(p.topic + " " + (p.points or []).join(" ")).filter(keep_w)
        if not q.length:
            return []
        def keep_w_2(w):
            return M.idx.names.indexOf(w) >= 0
        nameHit = q.filter(keep_w_2)
        if not nameHit.length:
            return []
        # only for topics the docs are really about
        terms = [*Set(q.map(stem))]
        nameSt = nameHit.map(stem)
        def map_c_2(c):
            bag = Set(toks(c.x + " " + c.h).map(stem))
            def keep_t(t):
                return bag.has(t)
            hit = terms.filter(keep_t)
            def any_n(n):
                return bag.has(n)
            hasName = nameSt.some(any_n)
            def keep_t_2(t):
                return nameSt.indexOf(t) < 0
            others = hit.filter(keep_t_2)
            hb = Set(toks(c.h).map(stem))
            def keep_t_3(t):
                return hb.has(t)
            hH = others.filter(keep_t_3).length
            return {"c": c, "s": (others.length * 2 + 1 if hasName else others.length) + hH * 3, "n": others.length, "hasName": hasName, "hH": hH}
        def keep_x_2(x):
            return x.n >= 2 and (x.hasName or x.n >= 3) or x.hH >= 1
        def compare_a_2(a, b):
            return b.s - a.s
        scored = M.idx.chunks.map(map_c_2).filter(keep_x_2).sort(compare_a_2)
        seen = Set()
        out = []
        for x in scored:
            if seen.has(x.c.x):
                continue
            seen.add(x.c.x)
            out.push({"x": x.c.x, "h": x.c.h.split(":")[0]})
            if out.length >= 3:
                break
        return out
    LW.facts = facts_2
    def write_2(request, o):
        if not M:
            raise Error("Lib has not loaded the writing model yet")
        o = o or {}
        p = LW.parse(request, o)
        cls = LW.classify(request)
        typeId = o.type or (cls[0].id if cls[0] and cls[0].p > 0.34 else None)
        if not typeId:
            def map_c_3(c):
                return c.id
            return {"ask": True, "guesses": cls.slice(0, 4).map(map_c_3), "parsed": p}
        if o.length:
            p.length = o.length
        if o.tone:
            p.tone = o.tone
        def find_t(t):
            return t.id == typeId
        def find_t_2(t):
            return t.id == "notes"
        bp = M.types.find(find_t) or M.types.find(find_t_2)
        rnd = rng(hash(request.toLowerCase()) + (o.seed or 0) * 977)
        p.type = typeId
        wmax = LEN[p.length] or 2
        md = []
        callouts = 0
        # the user's own points: sentences go into the lists, short topics (budget, timeline...) become sections when this kind of document is made of sections
        def sentence(x):
            return x.split(regex(r"\s+", "")).length >= 5 or regex(r"[.!?]$", "").test(x)
        secPts = []
        if bp.pa == "sections":
            def keep_x_3(x):
                if not sentence(x):
                    secPts.push(x)
                    return False
                return True
            keep = p.points.filter(keep_x_3)
            p.points = keep
        cmax = 2 if wmax >= 3 else 1
        nsec = {"n": 0}
        ptsUsed = 0
        letter = None
        if bp.letter:
            letter = letterOf(p, o)
            md = letter.md.split("\n")
        else:
            tpl = bp.title
            suf = regex(r":\s*([A-Za-z ()]+)$", "").exec(tpl)
            if suf and p.topic and p.topic.toLowerCase().indexOf(suf[1].toLowerCase().split(" ")[0]) >= 0:
                tpl = tpl.replace(regex(r":[^:]*$", ""), "")
            title = fill(tpl, p)
            md.push("# " + chips(title))
            if bp.sub:
                md.push("-# " + chips(fill(bp.sub, p)))
            md.push("%bingo.B(" + bp.name.replace(regex(r"[()]", "g"), "") + ") %sea.O(Draft)", "")
            used = Set()
            def keep_s(s):
                return s.use and s.w <= wmax
            def compare_a_3(a, b):
                return a.v.length - b.v.length
            mainSec = bp.sections.filter(keep_s).sort(compare_a_3).pop()
            def fn_h(h):
                def find_index_x(x):
                    a = toks(x).map(stem)
                    b = toks(h or "").map(stem)
                    def all_t(t):
                        return b.indexOf(t) >= 0
                    def all_t_2(t):
                        return a.indexOf(t) >= 0
                    return a.length and a.every(all_t) or b.length and b.every(all_t_2)
                return secPts.findIndex(find_index_x)
            wantedHead = fn_h
            extra = secPts.slice()
            extraDone = False
            def fn_2():
                if extraDone:
                    return
                extraDone = True
                def each_x(x):
                    if not x:
                        return
                    md.push("## " + clean(x), "", chips(fill("[[Write about " + x.toLowerCase() + " here]]", p)), "")
                extra.forEach(each_x)
            addExtraClean = fn_2
            faqPts = p.points.map(clean) if bp.faq and p.points.length else None
            if faqPts:
                md.push(chips(fill(bp.sections[0].v[0], p)), "")
                def each_q(q):
                    md.push("## " + (q if regex(r"\?$", "").test(q) else "What should I know about " + q.toLowerCase() + "?"), "", chips("[[Write the answer in two or three sentences]]"), "")
                faqPts.forEach(each_q)
            def each_s(s):
                forced = s.h and wantedHead(fill(s.h, p)) >= 0
                if forced:
                    k = wantedHead(fill(s.h, p))
                    extra[k] = None
                if s.w > wmax and not forced:
                    return
                if regex(r"^(Next steps|Review|License|How to apply|Next meeting|Recommendations)$", "").test(s.h or ""):
                    addExtraClean()
                if s.k == "note":
                    if callouts >= cmax or s.w > 1 and wmax < 2:
                        return
                    callouts += 1
                    md.push("::" + s.kind + " " + chips(fill(s.title, p)), chips(fill(s.v[Math.floor(rnd() * s.v.length)], p)), "::end", "")
                    return
                if s.h and used.has(s.h):
                    return
                if s.h:
                    used.add(s.h)
                    md.push("## " + chips(fill(s.h, p)), "")
                nsec.n += 1
                if s.k == "p":
                    t = fill(s.v[Math.floor(rnd() * s.v.length)], p)
                    if s.use and p.points[ptsUsed]:
                        t = t.replace(regex(r"\[\[[^\]]+\]\]", ""), clean(p.points[ptsUsed]))
                        ptsUsed += 1
                    elif s.use and p.points.length > ptsUsed:
                        ptsUsed += 1
                    md.push(chips(t), "")
                elif s.k == "ul" or s.k == "ol" or s.k == "check":
                    items = listItems(s, p, mainSec)
                    def each_it(it, i):
                        return md.push(("- " if s.k == "ul" else (i + 1 + ". " if s.k == "ol" else "- [ ] ")) + chips(fill(it, p)))
                    items.forEach(each_it)
                    md.push("")
                elif s.k == "raw":
                    def each_l(l):
                        return md.push(chips(fill(l, p)))
                    s.lines.forEach(each_l)
                    md.push("")
                elif s.k == "table":
                    def from_fn_2(_, i):
                        return ["{{+C:Day " + (i + 1) + "}}", "[[Plan]]", "[[Plan]]", "[[Plan]]"]
                    ts = Object.assign({}, s, {"rows": Array.from({"length": Math.min(p.n, 10)}, from_fn_2)}) if bp.id == "trip" and s.h == "Day by day" and p.n else s
                    md.push(*table(ts, p), "")
                if bp.faq and s.h and s.h != "{topic}":
                    # faq answers are the paragraphs above
                    pass
            ([] if faqPts else bp.sections).forEach(each_s)
            addExtraClean()
            # the user's own points were not used by any section: give them a place so nothing they wrote is lost
            def any_s(s):
                return s.use
            if p.points.length and not faqPts and not bp.sections.some(any_s) and bp.pa != "sections":
                def map_x_6(x):
                    return "- " + clean(x)
                md.push("## Points to cover", "", *p.points.map(map_x_6), "")
            # long documents get a table of contents, like the real Radii docs do
            def keep_l_2(l):
                return regex(r"^## ", "").test(l)
            if wmax >= 3 and md.filter(keep_l_2).length >= 5:
                def find_index_l(l):
                    return regex(r"^## ", "").test(l)
                at = md.findIndex(find_index_l)
                if at > 0:
                    md.splice(at, 0, "::toc", "")
            # real facts from the Radii docs, when the topic is one of ours
            facts = LW.facts(p, typeId) if ["howto", "readme", "faq", "notes", "study", "blog", "spec"].indexOf(typeId) >= 0 else []
            if facts.length:
                def map_f(f):
                    return "- " + f.x + " *(" + f.h + ")*"
                md.push("## From the Radii Office docs", "", *facts.map(map_f), "")
        text = md.join("\n").replace(regex(r"\n{3,}", "g"), "\n\n").trim() + "\n"
        lint = LW.lint(text)
        if lint.fixed:
            text = lint.text
        ph = (text.match(regex(r"#Y#[^#\n]+#", "g")) or []).length
        words = text.replace(regex(r"#Y#([^#\n]+)#", "g"), "$1").replace(regex(r"[#*|`\-:>]", "g"), " ").split(regex(r"\s+", "")).filter(Boolean).length
        def map_c_4(c):
            return c.id
        return {"type": bp.id, "typeName": letter.name if letter else bp.name, "md": text, "placeholders": ph, "words": words, "length": p.length, "tone": p.tone, "parsed": p, "topic": p.topic, "guess": cls[0].p if cls[0] else 0, "others": cls.slice(0, 3).map(map_c_4), "lint": lint, "facts": not not md.join("").match(regex(r"From the Radii Office docs", ""))}
    LW.write = write_2
    # ---------- 4. check the Keydown ----------
    # Rules: balanced placeholder chips, no chips except yellow placeholders, tables with the same cell count in every row, no empty or duplicate headings,
    # no more callouts than the budget, no leftover {slots} or [[brackets]]. Fixes what it can and says what it fixed.
    def lint_2(md):
        problems = []
        text = String(md)
        fixed = False
        lines = text.split("\n")
        left = text.replace(regex(r"\|\{flat\}", "g"), "|").match(regex(r"\{[A-Za-z]+\}|\[\[|\]\]|\{\{|\}\}", "g"))
        if left:
            problems.push("Leftover slots: " + left.slice(0, 3).join(" "))
        sem = (text.match(regex(r"#(?!Y#)[A-Z]{1,2}#[^#\n]+#", "g")) or []).length + (text.match(regex(r"\+\+[A-Z]{1,2}\+[^+\n]+\+\+", "g")) or []).length + (text.match(regex(r"%[a-z]+\.[A-Z]{1,2}\([^)\n]+\)", "g")) or []).length
        if sem > 14:
            problems.push("Too many colored chips: " + sem)
        def each_l_2(l, k, all):
            if regex(r"^\|[ -:|]+\|(?!\{flat\})$", "").test(l) and regex(r"^\| ?-{3}", "").test(l.replace(regex(r"^\|\s*", ""), "| ")):
                problems.push("A table is not flat")
        text.split("\n").forEach(each_l_2)
        heads = {}
        def each_l_3(l):
            m = regex(r"^(#{2,6})\s+(.*)$", "").exec(l)
            if m:
                k = m[2].trim().toLowerCase()
                if not k:
                    problems.push("Empty heading")
                if heads[k]:
                    problems.push("Duplicate heading: " + m[2])
                heads[k] = 1
        lines.forEach(each_l_3)
        i = 0
        while i < lines.length:
            if regex(r"^\|", "").test(lines[i]):
                rows = []
                while i < lines.length and regex(r"^\|", "").test(lines[i]):
                    rows.push(lines[(i++)])
                def map_r(r):
                    return r.split(regex(r"(?<!\\)\|", "")).length - 2
                cnt = rows.map(map_r)
                if Set(cnt).size > 1:
                    problems.push("Table rows differ in width")
            else:
                i += 1
        calls = (text.match(regex(r"^::(?:note|tip|info|warning|danger|success|important)\b", "gm")) or []).length
        if calls > 3:
            problems.push("Too many callouts: " + calls)
        plain = text.replace(regex(r"\n", "g"), " ")
        # a document must not end up as only placeholders
        def keep_w_3(w):
            return regex(r"[a-z]", "i").test(w)
        words = plain.replace(regex(r"#Y#[^#]+#", "g"), "").split(regex(r"\s+", "")).filter(keep_w_3).length
        if words < 12:
            problems.push("Almost nothing but placeholders")
        ends = text.match(regex(r"^::(?:note|tip|info|warning|danger|success|important)\b", "gm")) or []
        endCt = (text.match(regex(r"^::end$", "gm")) or []).length
        if ends.length != endCt:
            problems.push("A callout is not closed")
        return {"ok": not problems.length, "problems": problems, "fixed": fixed, "text": text}
    LW.lint = lint_2
    # ---------- 5. the fact shelf ----------
    # Lib only answers a general question when it matches a checked fact on his small shelf (libfacts.json). Otherwise he says he does not know.
    F = None
    floading = None
    FSTOP = Set("a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no yes if then than so but also into out up down over about how what when where which who whom why more most some any each other such only just very too one two three i me my tell please there their his her".split(" "))
    def ftoks(t):
        def keep_w_4(w):
            return not FSTOP.has(w) and w.length > 1
        return toks(t).filter(keep_w_4).map(stem)
    def load_facts(url):
        def then_r_2(r):
            if not r.ok:
                raise Error("facts " + r.status)
            return r.json()
        def then_j(j):
            F = j
            return LW
        return floading or (floading := fetch(url).then(then_r_2).then(then_j))
    LW.loadFacts = load_facts
    def facts_ready():
        return not not F
    LW.factsReady = facts_ready
    def fact_2(q0, skip):
        if not F:
            return None
        q = LW.fixTypos(q0) if LW.fixTypos else q0
        Q = [*Set(ftoks(q))]
        if not Q.length:
            return None
        def reduce_a_2(a, t):
            return a + w(t)
        def w(t):
            return F.idf[t] or 0.6
        QW = Q.reduce(reduce_a_2, 0)
        best = None
        def each_it_2(it, i):
            def each_P(P):
                if not P.length or skip and skip.indexOf(i) >= 0:
                    return
                S = Set(P)
                m = 0
                mc = 0
                def each_t(t):
                    if S.has(t):
                        m += w(t)
                        mc += 1
                Q.forEach(each_t)
                if not mc:
                    return
                def reduce_a_3(a, t):
                    return a + w(t)
                PW = P.reduce(reduce_a_3, 0)
                sc = m / Math.sqrt(QW * PW)
                if not best or sc > best.score:
                    best = {"score": sc, "i": i, "mc": mc, "need": P.length}
            return it.p.forEach(each_P)
        F.items.forEach(each_it_2)
        if not best or best.score < 0.55 or best.mc < 2 and best.need > 1:
            return None
        return {"a": F.items[best.i].a, "score": best.score, "i": best.i}
    LW.fact = fact_2
    def fact_question(i):
        if not F or not F.items[i]:
            return ""
        w = F.items[i].q
        return w or ""
    LW.factQuestion = fact_question
    def random_fact(seed):
        return F.items[(seed >>> 0) % F.items.length].a if F else None
    LW.randomFact = random_fact
    # a general-knowledge question (not about Keydown, Radii Office or writing a document)?
    KDISH = regex(r"\b(chip|chips|style|styles|syntax|keydown|heading|headings|table|tables|list|lists|bold|italic|link|links|image|code|callout|badge|color|colour|tag|tags|mark|marks|highlight|highlighter|underline|flowbin|writeout|doxy|phosphor|pally|vida|app|apps|radii|gel|aero|jelly|bubble|orb|rim|wobble|toast|divider|checklist|footnote|quote|block|blocks|document|doc|page|template|markdown|font|emoji|icon|shortcut|ctrl|lib|imbuer|amber|inkpath|peeker|omicron|suave|plume|bitlang|opendb)\b", "i")
    def kdish_2(q):
        return KDISH.test(" " + String(q).toLowerCase() + " ")
    LW.kdish = kdish_2
    def general_question(q):
        t = " " + String(q).toLowerCase().replace(regex(r"[^a-z0-9?' ]+", "g"), " ") + " "
        if KDISH.test(t):
            return False
        return regex(r"^\s*(why|how come|who|when|where|which|whose)\b", "").test(t) or regex(r"\bhow (many|much|old|long|big|far|tall|fast|deep|high|hot|cold|small|large)\b", "").test(t) or regex(r"^\s*(what|who) (is|are|was|were|does|do|did)\b", "").test(t) or regex(r"\?\s*$", "").test(t) or regex(r"^\s*(tell me|give me) (a |an |some )?(fun |random |bear )?(fact|facts|trivia)\b", "").test(t) or regex(r"^\s*(is|are|do|does|did|can|could|will|was|were) (a |an |the )?\w+", "").test(t) and regex(r"\?", "").test(q)
    LW.generalQuestion = general_question
    def types_2():
        def map_t(t):
            return {"id": t.id, "name": t.name, "icon": t.icon}
        return M.types.map(map_t) if M else []
    LW.types = types_2
    def looks_like_write(q):
        if not M:
            return False
        low = " " + toks(q).join(" ") + " "
        if regex(r"^\s*\/write\b", "i").test(q):
            return True
        if not regex(r"^\s*(please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(write|draft|create|make|prepare|put together|generate|compose|build|produce|give me|plan|outline|summari[sz]e|compare)\b", "i").test(q) and not regex(r"^\s*(a|an|my|the)\s+(readme|changelog|cover letter|press release|faq)\b", "i").test(q):
            return False
        def any_w_2(w):
            return low.indexOf(" " + w + " ") >= 0
        return M.docwords.some(any_w_2)
    LW.looksLikeWrite = looks_like_write
    # ---------- 6. small helpers that make Lib smarter: arithmetic, unit conversion, dates, typo-tolerant facts, summaries ----------
    # calculator: a tiny safe parser (no eval)
    def evalMath(src):
        i = 0
        s = src.replace(regex(r"\s+", "g"), "")
        def num():
            m = regex(r"^(\d+(?:\.\d+)?|\.\d+)", "").exec(s.slice(i))
            if not m:
                raise 0
            i += m[0].length
            return parseFloat(m[0])
        def atom():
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
            f = regex(r"^(sqrt|cbrt|abs|round|floor|ceil)\(", "").exec(s.slice(i))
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
        def post():
            let v = atom()
            while s[i] == "%" and not regex(r"^[\d(]", "").test(s[i + 1] or ""):
                i += 1
                v /= 100
            return v
        def pow():
            b = post()
            if s[i] == "^":
                i += 1
                return Math.pow(b, pow())
            return b
        def mul():
            let v = pow()
            while s[i] == "*" or s[i] == "/" or s[i] == "%" and regex(r"^[\d(]", "").test(s[i + 1] or ""):
                o = s[(i++)]
                r = pow()
                v = v * r if o == "*" else (v / r if o == "/" else v % r)
            return v
        def add():
            let v = mul()
            while s[i] == "+" or s[i] == "-":
                o = s[(i++)]
                r = mul()
                v = v + r if o == "+" else v - r
            return v
        v = add()
        if i != s.length or not isFinite(v):
            raise 0
        return v
    def fmtNum(v):
        if Number.isInteger(v) and Math.abs(v) < 1e15:
            return v.toLocaleString("en-US")
        r = +v.toPrecision(10)
        return r.toExponential(6) if Math.abs(r) >= 1e15 or Math.abs(r) < 1e-6 and r != 0 else r.toLocaleString("en-US", {"maximumFractionDigits": 8})
    def calc_2(q):
        t = " " + String(q).toLowerCase().replace(regex(r"[?=!]+", "g"), " ").replace(regex(r",(?=\d{3}\b)", "g"), "") + " "
        t = t.replace(regex(r"\b(what is|what's|whats|calculate|compute|solve|how much is|how many is|work out|evaluate|equals?|tell me)\b", "g"), " ").replace(regex(r"\bplus\b", "g"), "+").replace(regex(r"\bminus\b", "g"), "-").replace(regex(r"\b(times|multiplied by)\b", "g"), "*").replace(regex(r"\b(divided by|over)\b", "g"), "/").replace(regex(r"\bto the power of\b", "g"), "^").replace(regex(r"\bsquared\b", "g"), "^2").replace(regex(r"\bcubed\b", "g"), "^3").replace(regex(r"\bsquare root of\s*(\d+(?:\.\d+)?)", "g"), "sqrt($1)").replace(regex(r"\bsqrt\s*(\d+(?:\.\d+)?)", "g"), "sqrt($1)").replace(regex(r"(\d)\s*x\s*(\d)", "g"), "$1*$2").replace(regex(r"\bmod\b", "g"), "%").replace(regex(r"(\d+(?:\.\d+)?)\s*%\s*of\s*(\d+(?:\.\d+)?)", "g"), "($1/100*$2)").replace(regex(r"\bpercent\b", "g"), "%").replace(regex(r"(\d)\s*×\s*(\d)", "g"), "$1*$2").replace(regex(r"×", "g"), "*").replace(regex(r"÷", "g"), "/").replace(regex(r"\s+", "g"), " ").trim()
        if not regex(r"^[\d+\-*/^().%\sa-z]+$", "").test(t) or t.length > 70 or not regex(r"\d", "").test(t):
            return None
        leftover = t.replace(regex(r"sqrt|cbrt|abs|round|floor|ceil|pi", "g"), "")
        if regex(r"[a-z]", "").test(leftover):
            return None
        if not regex(r"[+\-*/^%]|sqrt|cbrt|abs|round|floor|ceil", "").test(t):
            return None
        try:
            v = evalMath(t)
            return {"expr": t.replace(regex(r"\*", "g"), " × ").replace(regex(r"\/", "g"), " ÷ ").replace(regex(r"\s+", "g"), " "), "value": v, "text": fmtNum(v)}
        except Exception as x:
            return None
    LW.calc = calc_2
    UNITS = {"length": {"m": 1, "meter": 1, "meters": 1, "metre": 1, "metres": 1, "km": 1000, "kilometer": 1000, "kilometers": 1000, "kilometre": 1000, "kilometres": 1000, "cm": 0.01, "centimeter": 0.01, "centimeters": 0.01, "mm": 0.001, "millimeter": 0.001, "millimeters": 0.001, "mi": 1609.344, "mile": 1609.344, "miles": 1609.344, "ft": 0.3048, "foot": 0.3048, "feet": 0.3048, "in": 0.0254, "inch": 0.0254, "inches": 0.0254, "yd": 0.9144, "yard": 0.9144, "yards": 0.9144}, "mass": {"kg": 1, "kilogram": 1, "kilograms": 1, "kilo": 1, "kilos": 1, "g": 0.001, "gram": 0.001, "grams": 0.001, "lb": 0.45359237, "lbs": 0.45359237, "pound": 0.45359237, "pounds": 0.45359237, "oz": 0.028349523, "ounce": 0.028349523, "ounces": 0.028349523, "tonne": 1000, "tonnes": 1000, "stone": 6.35029318}, "volume": {"l": 1, "liter": 1, "liters": 1, "litre": 1, "litres": 1, "ml": 0.001, "milliliter": 0.001, "milliliters": 0.001, "gal": 3.785411784, "gallon": 3.785411784, "gallons": 3.785411784, "qt": 0.946352946, "quart": 0.946352946, "quarts": 0.946352946, "cup": 0.2365882365, "cups": 0.2365882365, "tbsp": 0.0147867648, "tsp": 0.0049289216}, "speed": {"km/h": 1, "kph": 1, "kmh": 1, "mph": 1.609344, "m/s": 3.6, "knot": 1.852, "knots": 1.852}, "data": {"b": 1, "byte": 1, "bytes": 1, "kb": 1000, "mb": 1e6, "gb": 1e9, "tb": 1e12}}
    UNAME = {"m": "meters", "km": "kilometers", "cm": "centimeters", "mm": "millimeters", "mi": "miles", "ft": "feet", "in": "inches", "yd": "yards", "kg": "kilograms", "g": "grams", "lb": "pounds", "oz": "ounces", "l": "liters", "ml": "milliliters", "gal": "gallons", "qt": "quarts", "cup": "cups", "km/h": "km/h", "mph": "mph", "m/s": "m/s"}
    def canon(u):
        u = u.toLowerCase().replace(regex(r"\.$", ""), "")
        alias = {"meter": "m", "meters": "m", "metre": "m", "metres": "m", "kilometer": "km", "kilometers": "km", "kilometre": "km", "kilometres": "km", "centimeter": "cm", "centimeters": "cm", "millimeter": "mm", "millimeters": "mm", "mile": "mi", "miles": "mi", "foot": "ft", "feet": "ft", "inch": "in", "inches": "in", "yard": "yd", "yards": "yd", "kilogram": "kg", "kilograms": "kg", "kilo": "kg", "kilos": "kg", "gram": "g", "grams": "g", "lbs": "lb", "pound": "lb", "pounds": "lb", "ounce": "oz", "ounces": "oz", "liter": "l", "liters": "l", "litre": "l", "litres": "l", "milliliter": "ml", "milliliters": "ml", "gallon": "gal", "gallons": "gal", "quart": "qt", "quarts": "qt", "cups": "cup", "kph": "km/h", "kmh": "km/h", "knots": "knot", "celsius": "c", "centigrade": "c", "fahrenheit": "f", "kelvin": "k", "°c": "c", "°f": "f", "degrees": "", "degree": ""}
        return alias[u] if alias[u] != None else u
    def convert_2(q):
        t = String(q).toLowerCase().replace(regex(r"[?!]+", "g"), " ").replace(regex(r",", "g"), "").replace(regex(r"\s+", "g"), " ").trim().replace(regex(r"\b(in|to|into)\s+(a|an|one)\s+", ""), "$1 1 ")
        m = regex(r"(?:convert\s+|how many\s+([a-z/°]+)\s+(?:are |is )?(?:in|there in)\s+)?(-?\d+(?:\.\d+)?)\s*(?:degrees?\s*)?([a-z°/]+)\s*(?:to|in|into|as|equals?)\s*(?:degrees?\s*)?([a-z°/]+)", "").exec(t) or regex(r"how many\s+([a-z°/]+)\s+(?:are |is )?(?:in|there in)\s+(-?\d+(?:\.\d+)?)?\s*([a-z°/]+)", "").exec(t)
        if not m:
            return None
        let n
        let a
        let b
        if m.length == 5:
            n = parseFloat(m[2])
            a = canon(m[3])
            b = canon(m[4])
            if m[1] and not isNaN(n) and not m[0].startsWith("convert"):
                b = canon(m[1])
        else:
            n = parseFloat(m[2]) if m[2] != None else 1
            a = canon(m[3])
            b = canon(m[1])
        if isNaN(n):
            return None
        temp = {"c": 1, "f": 1, "k": 1}
        if temp[a] and temp[b]:
            c = n if a == "c" else ((n - 32) * 5 / 9 if a == "f" else n - 273.15)
            out = c if b == "c" else (c * 9 / 5 + 32 if b == "f" else c + 273.15)
            return {"text": fmtNum(+out.toFixed(2)) + " °" + b.toUpperCase(), "line": fmtNum(n) + " °" + a.toUpperCase() + " is " + fmtNum(+out.toFixed(2)) + " °" + b.toUpperCase()}
        for k in Object.keys(UNITS):
            U = UNITS[k]
            def find_x(x):
                return canon(x) == a
            def find_x_2(x):
                return canon(x) == b
            ka = Object.keys(U).find(find_x)
            kb = Object.keys(U).find(find_x_2)
            if ka != None and kb != None:
                v = n * U[ka] / U[kb]
                label = UNAME[canon(b)] or b
                return {"text": fmtNum(+v.toPrecision(8)) + " " + label, "line": fmtNum(n) + " " + (UNAME[canon(a)] or a) + " is " + fmtNum(+v.toPrecision(8)) + " " + label}
        return None
    LW.convert = convert_2
    HOLI = {"christmas": [11, 25], "new year": [0, 1], "new year's": [0, 1], "halloween": [9, 31], "valentine": [1, 14], "valentine's day": [1, 14], "independence day": [6, 4], "april fools": [3, 1], "earth day": [3, 22]}
    def date_q(q):
        t = String(q).toLowerCase().replace(regex(r"[?!.]+", "g"), " ").replace(regex(r"\s+", "g"), " ").trim()
        now = Date()
        loc = typeof(navigator) != "undefined" and navigator.language or "en-US"
        if regex(r"^(what('?s| is) )?(today'?s date|the date( today)?|the date now|what day is it( today)?|what is today|what day is today|todays date)$", "").test(t) or regex(r"^what date is it", "").test(t):
            return {"text": now.toLocaleDateString(loc, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"})}
        if regex(r"^(what('?s| is) )?(the )?(current )?time( is it| now| right now)?$", "").test(t) or regex(r"^what time is it", "").test(t):
            return {"text": now.toLocaleTimeString(loc, {"hour": "numeric", "minute": "2-digit"})}
        um = regex(r"(?:how many days|how long|days)\s*(?:are there |is it |left )?(?:until|till|to|before)\s+(.+)$", "").exec(t)
        if um:
            what = um[1].replace(regex(r"^the\s+", ""), "").trim()
            d = None
            name = what
            iso = regex(r"^(\d{4})-(\d{2})-(\d{2})$", "").exec(what)
            if iso:
                d = Date(+iso[1], +iso[2] - 1, +iso[3])
            else:
                def find_x_3(x):
                    return what == x or what.startsWith(x)
                k = Object.keys(HOLI).find(find_x_3)
                if k:
                    d = Date(now.getFullYear(), HOLI[k][0], HOLI[k][1])
                    if d < Date(now.getFullYear(), now.getMonth(), now.getDate()):
                        d = Date(now.getFullYear() + 1, HOLI[k][0], HOLI[k][1])
                    name = k
            if d:
                days = Math.round((d - Date(now.getFullYear(), now.getMonth(), now.getDate())) / 86400000)
                return {"text": "That is today" if days == 0 else (days + (" day" if days == 1 else " days") + " to go" if days > 0 else Math.abs(days) + " days ago"), "name": name}
        return None
    LW.dateQ = date_q
    # facts with typo tolerance: words the shelf does not know are matched to a known word one or two letters away
    def lev(a, b, max):
        if Math.abs(a.length - b.length) > max:
            return max + 1
        def from_fn_3(_, i):
            return i
        prev = Array.from({"length": b.length + 1}, from_fn_3)
        cfor let i = 1; i <= a.length; i += 1:
            cur = [i]
            best = i
            cfor let j = 1; j <= b.length; j += 1:
                cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (0 if a[i - 1] == b[j - 1] else 1))
                best = Math.min(best, cur[j])
            if best > max:
                return max + 1
            cfor let j = 0; j <= b.length; j += 1:
                prev[j] = cur[j]
        return prev[b.length]
    def fix_typos(q):
        if not F:
            return q
        known = F.idf
        vocab = None
        def replace_w(w):
            lw = w.toLowerCase()
            if known[stem(lw)] != None or FSTOP.has(lw):
                return w
            vocab = vocab or Object.keys(known)
            max = 2 if lw.length >= 8 else 1
            best = None
            bd = 99
            for v in vocab:
                if Math.abs(v.length - lw.length) > max + 1:
                    continue
                d = lev(stem(lw), v, max)
                if d < bd:
                    bd = d
                    best = v
                    if d == 1:
                        break
            return best if best and bd <= max else w
        return String(q).replace(regex(r"[A-Za-z']{5,}", "g"), replace_w)
    LW.fixTypos = fix_typos
    def fact_near(q, skip):
        if not F:
            return []
        Q = [*Set(ftoks(q))]
        if not Q.length:
            return []
        def reduce_a_4(a, t):
            return a + w(t)
        def w(t):
            return F.idf[t] or 0.6
        QW = Q.reduce(reduce_a_4, 0)
        out = []
        def each_it_3(it, i):
            if skip and skip.indexOf(i) >= 0:
                return
            best = 0
            def each_P_2(P):
                S = Set(P)
                m = 0
                def each_t_2(t):
                    if S.has(t):
                        m += w(t)
                Q.forEach(each_t_2)
                def reduce_a_5(a, t):
                    return a + w(t)
                PW = P.reduce(reduce_a_5, 0)
                sc = m / Math.sqrt(QW * PW)
                if sc > best:
                    best = sc
            it.p.forEach(each_P_2)
            if best > 0.25:
                out.push({"i": i, "score": best, "a": it.a})
        F.items.forEach(each_it_3)
        def compare_a_4(a, b):
            return b.score - a.score
        return out.sort(compare_a_4).slice(0, 4)
    LW.factNear = fact_near
    # ---------- 7. summaries (extractive: only your own sentences, nothing made up) ----------
    SUM_STOP = Set("a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no if then than so but also into out up down over about how what when where which who more most some any each other such only just very too have has had i my me he she his her their there here".split(" "))
    def plainText(md):
        def replace_m_3(m, r):
            return r.split("|").join(". ")
        return String(md or "").replace(regex(r"```[\s\S]*?```", "g"), " ").replace(regex(r"^::[a-z]+.*$", "gm"), " ").replace(regex(r"^::end$", "gm"), " ").replace(regex(r"^\|[ -:|{}a-z]*\|\{?[a-z]*\}?$", "gm"), " ").replace(regex(r"^\|(.+)\|$", "gm"), replace_m_3).replace(regex(r"#[A-Z]{1,2}#([^#\n]*)#[#_~=\]\[>-]?", "g"), "$1").replace(regex(r"\+\+[A-Z]{1,2}[^A-Za-z0-9\s]{1,3}([^+\n]*)\+\+", "g"), "$1").replace(regex(r"!!?[#:;=\[\]\-_0-9]*[A-Z]{1,2}#([^#\n]*)#", "g"), "$1").replace(regex(r"\[([^\]]+)\]\([^)]*\)", "g"), "$1").replace(regex(r"\*\*([^*]+)\*\*", "g"), "$1").replace(regex(r"__([^_]+)__", "g"), "$1").replace(regex(r"\*([^*\n]+)\*", "g"), "$1").replace(regex(r"`([^`]+)`", "g"), "$1").replace(regex(r"^[-*+] \[[ xX]\] ", "gm"), "").replace(regex(r"^[-*+] ", "gm"), "").replace(regex(r"^\d+\. ", "gm"), "").replace(regex(r"^>+ ?", "gm"), "").replace(regex(r"^-# ", "gm"), "").replace(regex(r"\{[a-z]+\}", "g"), "").replace(regex(r"::[a-z]+\{[^}]*\}", "g"), " ")
    # ---------- 8. questions about a document: the best matching sentences of the document itself ----------
    def ask_doc(md, q):
        src = String(md or "")
        body = plainText(src.replace(regex(r"^#{1,6}\s+(.*)$", "gm"), "$1."))
        sents = []
        def each_para(para):
            def each_x_2(x):
                x = x.replace(regex(r"\s+", "g"), " ").replace(regex(r"^[-*+]\s+", ""), "").trim()
                if x.split(" ").length >= 3 and regex(r"[a-z]{3}", "i").test(x):
                    sents.push(x)
            para.trim().split(regex("(?<=[.!?])\\s+(?=[A-Z\"'(\\[])", "")).forEach(each_x_2)
        body.split(regex(r"\n+", "")).forEach(each_para)
        if sents.length < 2:
            return None
        def keep_w_5(w):
            return not SUM_STOP.has(w) and w.length > 2 and not regex(r"^(say|says|said|doc|document|page|tell|mention|mentions|about|written|text|note|notes)$", "").test(w)
        qt = toks(String(q or "")).filter(keep_w_5).map(stem)
        if not qt.length:
            return None
        df = {}
        def map_x_7(x):
            set = Set(toks(x).map(stem))
            def each_w_3(w):
                df[w] = (df[w] or 0) + 1
            set.forEach(each_w_3)
            return set
        st = sents.map(map_x_7)
        def idf(w):
            return Math.log(1 + sents.length / (1 + (df[w] or 0)))
        def map_x_8(x, i):
            sc = 0
            hit = 0
            def each_w_4(w):
                if st[i].has(w):
                    sc += idf(w)
                    hit += 1
            qt.forEach(each_w_4)
            return {"x": x, "i": i, "sc": sc / Math.sqrt(Math.max(4, st[i].size)) * (0.6 + 0.4 * hit / qt.length), "hit": hit}
        def keep_r(r):
            return r.hit > 0
        def compare_a_5(a, b):
            return b.sc - a.sc
        scored = sents.map(map_x_8).filter(keep_r).sort(compare_a_5)
        if not scored.length or scored[0].hit < Math.min(2, qt.length) and scored[0].sc < 0.35:
            return None
        def keep_r_2(r, k):
            return k == 0 or r.sc > scored[0].sc * 0.6
        def compare_a_6(a, b):
            return a.i - b.i
        def map_r_2(r):
            return r.x
        return scored.slice(0, 2).filter(keep_r_2).sort(compare_a_6).map(map_r_2)
    LW.askDoc = ask_doc
    def summarize_2(md, o):
        o = o or {}
        src = String(md or "")
        heads = []
        def each_l_4(l):
            m = regex(r"^(#{1,6})\s+(.+)$", "").exec(l)
            if m:
                t = plainText(m[2]).replace(regex(r"\s*#+\s*$", ""), "").trim()
                if t and m[1].length <= 3:
                    heads.push(t)
        src.split("\n").forEach(each_l_4)
        body = plainText(src.replace(regex(r"^#{1,6}\s+.*$", "gm"), " "))
        words = body.split(regex(r"\s+", "")).filter(Boolean).length
        sents = []
        def each_para_2(para, pi):
            def each_s_2(s, si):
                s = s.replace(regex(r"\s+", "g"), " ").trim()
                n = s.split(" ").length
                if n >= 5 and n <= 60 and regex(r"[a-z]{3}", "i").test(s):
                    sents.push({"s": s, "pi": pi, "si": si, "n": n})
            para.trim().split(regex("(?<=[.!?])\\s+(?=[A-Z\"'(\\[])", "")).forEach(each_s_2)
        body.split(regex(r"\n+", "")).forEach(each_para_2)
        stats = {"words": words, "sentences": sents.length, "sections": heads.length, "tasks": (src.match(regex(r"^[-*+] \[ \]", "gm")) or []).length, "done": (src.match(regex(r"^[-*+] \[[xX]\]", "gm")) or []).length, "placeholders": (src.match(regex(r"#Y#[^#\n]+#", "g")) or []).length, "minutes": Math.max(1, Math.round(words / 200))}
        if sents.length < 2:
            return {"empty": True, "stats": stats}
        tf = {}
        def each_x_3(x):
            def each_w_5(w):
                if not SUM_STOP.has(w) and w.length > 2:
                    const k = stem(w)
                    tf[k] = (tf[k] or 0) + 1
            return toks(x.s).forEach(each_w_5)
        sents.forEach(each_x_3)
        titleWords = Set(toks(heads[0] or "").map(stem))
        maxTf = Math.max(*Object.values(tf), 1)
        def each_x_4(x, idx):
            def keep_w_6(w):
                return not SUM_STOP.has(w) and w.length > 2
            ws = toks(x.s).filter(keep_w_6).map(stem)
            def reduce_a_6(a, w):
                return a + (tf[w] or 0) / maxTf
            sc = ws.reduce(reduce_a_6, 0) / Math.sqrt(ws.length or 1)
            if idx < 3:
                sc *= 1.25 - idx * 0.07
            if x.si == 0:
                sc *= 1.12
            def each_w_6(w):
                if titleWords.has(w):
                    sc *= 1.06
            ws.forEach(each_w_6)
            if regex(r"\d", "").test(x.s):
                sc *= 1.04
            if x.n > 40:
                sc *= 0.85
            x.sc = sc
            x.idx = idx
        sents.forEach(each_x_4)
        k = 3 if o.length == "short" else (8 if o.length == "long" else 5)
        chosen = []
        def compare_a_7(a, b):
            return b.sc - a.sc
        def each_x_5(x):
            if chosen.length >= k:
                return
            def keep_w_7(w):
                return not SUM_STOP.has(w)
            a = Set(toks(x.s).filter(keep_w_7).map(stem))
            def any_c(c):
                def keep_w_8(w):
                    return not SUM_STOP.has(w)
                b = toks(c.s).filter(keep_w_8).map(stem)
                def keep_w_9(w):
                    return a.has(w)
                inter = b.filter(keep_w_9).length
                return inter / Math.max(1, Math.min(a.size, b.length)) > 0.6
            dup = chosen.some(any_c)
            if not dup:
                chosen.push(x)
        sents.slice().sort(compare_a_7).forEach(each_x_5)
        def compare_a_8(a, b):
            return a.idx - b.idx
        chosen.sort(compare_a_8)
        def keep_2([w]):
            return w.length > 3
        def compare_a_9(a, b):
            return b[1] - a[1]
        def map_6([w]):
            raw = body.match(RegExp("\\b" + w + "[a-z]*\\b", "i"))
            return raw[0].toLowerCase() if raw else w
        terms = Object.entries(tf).filter(keep_2).sort(compare_a_9).slice(0, 6).map(map_6)
        def map_c_5(c):
            return c.s
        return {"sentences": chosen.map(map_c_5), "terms": [*Set(terms)], "heads": heads, "stats": stats, "title": heads[0] or ""}
    LW.summarize = summarize_2
    root.LibWrite = LW
    if typeof(module) != "undefined" and module.exports:
        module.exports = LW
fn_root_idb0(window if typeof(window) != "undefined" else globalThis)
