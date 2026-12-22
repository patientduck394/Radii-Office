# radix: js
# Doxy (Unlicense / CC0): turns the pages of a Writeout-style document into a documentation site.
# Every page of the document (a page break starts a new one) becomes a page of the site: sidebar with sections, search, dark mode,
# on-page table of contents and previous/next links. Export gives a ZIP of plain HTML files you can host anywhere (GitHub Pages, Netlify, Cloudflare Pages...).
# Only the CSS that the pages really use is copied from Keydown, so the site stays small.
def _cbc39j_1(root):
    js("'use strict'")
    js(r"""const Doxy = root.DoxySite = {};""")
    declare Doxy
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    slugify = lambda s: String(s or "").toLowerCase().normalize("NFKD").replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "").slice(0, 60) or "page"
    KEY = lambda: "doxy_site_cfg_" + ((root.RadiiFile and root.RadiiFile.id) or "main")
    DEFAULTS = {"name": "My Docs", "tagline": "Documentation made with Doxy", "accent": "#00b8d9", "theme": "dark", "logo": "", "footer": "", "nav": {}, "hidden": {}}
    @arrow
    def _cbc39j_2():
        c = {}
        try:
            c = JSON.parse(localStorage.getItem(KEY()) or "{}")
        except Exception as e:
            c = {}
        return Object.assign({}, DEFAULTS, c, {"nav": Object.assign({}, c.nav or {}), "hidden": Object.assign({}, c.hidden or {})})
    Doxy.config = _cbc39j_2
    @arrow
    def _cbc39j_3(c):
        try:
            localStorage.setItem(KEY(), JSON.stringify(c))
        except Exception as e:
            # storage full
            pass
    Doxy.saveConfig = _cbc39j_3
    @arrow
    def _cbc39j_4(t):
        try:
            root.OfficeShell.toast(t)
        except Exception as e:
            # no shell
            pass
    toast = _cbc39j_4
    # ---------- reading the document ----------
    @arrow
    def _cbc39j_5():
        try:
            if root.KdModes and KdModes.sourceText:
                return KdModes.sourceText()
        except Exception as e:
            # fall through
            pass
        try:
            return kdDoc.sourceOf(document.getElementById("wysiwyg-canvas"))
        except Exception as e:
            return ""
    docText = _cbc39j_5
    @arrow
    def _cbc39j_6():
        text = String(docText() or "").replace(regex("^(?:\\{\\{[^}\\n]*\\}\\}[ \\t]*\\n)+", ""), "")
        parts = text.split(regex("^[ \\t]*::pagebreak[ \\t]*$", "m")).map(lambda p: p.trim()).filter(Boolean)
        used = new Set()
        cfg = Doxy.config()
        @arrow
        def _cbc39j_7(src, i):
            m = regex("^#{1,3}[ \\t]+(.+)$", "m").exec(src)
            title = (m[1] if m else ("Page " + (i + 1))).replace(regex("\\{[^}]*\\}|[*_`]", "g"), "").replace(regex("[#=]+\\s*$", ""), "").trim() or ("Page " + (i + 1))
            slug = "index" if (i == 0) else slugify(title)
            while used.has(slug):
                slug += "-" + (i + 1)
            used.add(slug)
            return {"src": src, "title": title, "slug": slug, "section": cfg.nav[slug] or "", "hidden": not (not cfg.hidden[slug])}
        return parts.map(_cbc39j_7)
    Doxy.pages = _cbc39j_6
    # ---------- turning Keydown into plain HTML ----------
    async def renderPage(p):
        html = ""
        try:
            html = await kdDoc.toEditorHtml(p.src)
        except Exception as e:
            html = ""
        if (not html) or ((typeof(html)) != "string"):
            html = ("<p>" + esc(p.src)) + "</p>"
        d = document.createElement("div")
        d.innerHTML = html
        try:
            if window.KeydownNext and KeydownNext.apply:
                KeydownNext.apply(d, {"editing": False})
        except Exception as e:
            # the blocks stay as text
            pass
        # callouts, cards, tabs and the other document blocks
        d.querySelectorAll("script, style, link, iframe, object, embed").forEach(lambda n: n.remove())
        @arrow
        def _cbc39j_8(n):
            n.removeAttribute("contenteditable")
            n.removeAttribute("spellcheck")
            @arrow
            def _cbc39j_9(a):
                if regex("^on", "i").test(a.name):
                    n.removeAttribute(a.name)
            [*n.attributes].forEach(_cbc39j_9)
        d.querySelectorAll("*").forEach(_cbc39j_8)
        heads = []
        ids = new Set()
        @arrow
        def _cbc39j_10(h):
            lvl = regex("h([123])|header-([123])", "").exec((h.tagName.toLowerCase() + " ") + h.className)
            level = parseInt(lvl[1] or lvl[2], 10) if lvl else 2
            t = h.textContent.trim()
            if not t:
                return
            id = slugify(t)
            while ids.has(id):
                id += "-2"
            ids.add(id)
            h.id = id
            heads.push({"level": level, "id": id, "text": t})
        d.querySelectorAll("h1, h2, h3, .header-1, .header-2, .header-3").forEach(_cbc39j_10)
        classes = new Set()
        d.querySelectorAll("[class]").forEach(lambda n: String(n.getAttribute("class")).split(regex("\\s+", "")).forEach(lambda c: c and classes.add(c)))
        first = d.querySelector("h1, .header-1")
        if first and (first.textContent.trim() == p.title):
            first.remove()
        # the page title is drawn by the site itself
        return {"html": d.innerHTML, "heads": heads.filter(lambda h: h.text != p.title), "classes": classes, "text": d.textContent.replace(regex("\\s+", "g"), " ").trim()}
    # only the Keydown rules that these pages use (plus the keyframes they point at)
    # top-level comma split for selectors (a comma inside :not(a, b) does not split)
    @arrow
    def _cbc39j_11(sel):
        out = []
        d = 0
        cur = ""
        for ch in sel:
            if (ch == "(") or (ch == "["):
                d += 1
            if (ch == ")") or (ch == "]"):
                d -= 1
            if (ch == ",") and (d == 0):
                out.push(cur.trim())
                cur = ""
            else:
                cur += ch
        if cur.trim():
            out.push(cur.trim())
        return out
    splitSel = _cbc39j_11
    # only the Keydown rules that these pages use (plus the keyframes they point at). prefix 'html.dk ' turns a Dark Keydown sheet into the dark-theme layer.
    def usedFrom(sheets, classes, prefix):
        names = [*classes]
        if not names.length:
            return ""
        re = new RegExp(("\\.(?:" + names.map(lambda c: c.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")).join("|")) + ")(?![\\w-])")
        out = []
        frames = new Set()
        @arrow
        def _cbc39j_12(rules):
            for r in rules:
                if r.type == 1:
                    if re.test(r.selectorText) or ((not prefix) and (r.selectorText == ":root")):
                        const t = (((splitSel(r.selectorText).map(lambda x: prefix + x).join(", ") + " { ") + r.style.cssText) + " }") if prefix else r.cssText
                        out.push(t)
                        const m = regex("animation(?:-name)?:\\s*([^;}]*)", "g")
                        let a
                        js(r"""while ((a = m.exec(r.style.cssText))) a[1].split(/[\s,]+/).forEach((w) => w && frames.add(w));""")
                elif (r.type == 4) or (r.type == 12):
                    const before = out.length
                    walk(r.cssRules)
                    const added = out.splice(before)
                    if added.length:
                        out.push((((("@media " + r.conditionText) if (r.type == 4) else ("@supports " + r.conditionText)) + "{") + added.join("\n")) + "}")
        walk = _cbc39j_12
        for sh in sheets:
            let rules
            try:
                rules = sh.cssRules
            except Exception as e:
                continue
            if not rules:
                continue
            const href = sh.href or ""
            if href and (not regex("keydown|unique-styles|annotate|packs|style\\.css", "").test(href)):
                continue
            walk(rules)
        for sh in sheets:
            let rules
            try:
                rules = sh.cssRules
            except Exception as e:
                continue
            if not rules:
                continue
            for r in rules:
                if (r.type == 7) and frames.has(r.name):
                    out.push(r.cssText)
        return out.join("\n")
    usedCss = lambda classes: usedFrom([*document.styleSheets], classes, "")
    # Dark Keydown: the same styles from the dark sheets (their fades go to white instead of see-through), used on the dark theme
    async def darkSheets():
        out = []
        for f in ["dark/keydown.css", "dark/annotate-hl.css"]:
            try:
                const t = await (await fetch(f)).text()
                const sh = new CSSStyleSheet()
                sh.replaceSync(t)
                out.push(sh)
            except Exception as e:
                # that sheet is skipped
                pass
        return out
    # ---------- the site itself ----------
    SITE_CSS = lambda accent: f"\n:root{{--ac:{accent};--ac2:#ff9b3d;--bg:#f1fafc;--panel:#ffffff;--panel2:#e6f5f8;--text:#12353f;--muted:#52808c;--head:#062a33;--line:#cfe6ec;--code:#eef6f8;--soft:color-mix(in srgb,var(--ac) 12%,transparent);--side:290px;--toc:240px;--top:60px;color-scheme:light}}\nhtml.dk{{--bg:#04282f;--panel:#073a47;--panel2:#0a4959;--text:#d6f4fa;--muted:#8cc3d0;--head:#eefcff;--line:rgba(111,231,255,.22);--code:#032229;color-scheme:dark}}\n*{{box-sizing:border-box}}html{{scroll-behavior:smooth;scroll-padding-top:calc(var(--top) + 18px)}}body{{margin:0;background:var(--bg);color:var(--text);font:16px/1.65 'Inter','Segoe UI',system-ui,-apple-system,Roboto,sans-serif}}\na{{color:var(--ac);text-decoration:none}}a:hover{{text-decoration:underline}}:focus-visible{{outline:2px solid var(--ac);outline-offset:2px}}\n.dx-top{{position:fixed;inset:0 0 auto 0;height:var(--top);z-index:50;display:flex;align-items:center;gap:14px;padding:0 22px;background:color-mix(in srgb,var(--panel) 90%,transparent);backdrop-filter:blur(10px);border-bottom:2px solid var(--ac2)}}\n.dx-brand{{display:flex;align-items:center;gap:10px;font-weight:800;font-size:1.1rem;letter-spacing:-.01em;color:var(--head);text-decoration:none}}.dx-brand img{{height:34px;width:auto;display:block}}.dx-brand small{{font-weight:600;color:var(--muted);font-size:.8rem;border-left:1px solid var(--line);padding-left:10px}}\n.dx-grow{{flex:1}}.dx-btn{{display:grid;place-items:center;min-width:38px;height:38px;padding:0 11px;border-radius:11px;border:1px solid var(--line);background:var(--panel);color:var(--muted);font:600 14px inherit;cursor:pointer}}.dx-btn:hover{{color:var(--text);border-color:var(--ac)}}\n.dx-search{{position:relative}}.dx-search input{{width:min(280px,38vw);height:38px;border:1px solid var(--line);background:var(--panel);color:var(--text);border-radius:12px;padding:0 14px;font:inherit;font-size:14px}}.dx-search input::placeholder{{color:var(--muted)}}.dx-search input:focus{{outline:0;border-color:var(--ac)}}\n.dx-res{{position:absolute;right:0;top:calc(100% + 8px);width:min(400px,92vw);max-height:60vh;overflow:auto;background:var(--panel);border:1px solid var(--line);border-radius:14px;box-shadow:0 14px 40px rgba(0,0,0,.35);display:none;padding:6px}}.dx-res.on{{display:block}}.dx-res a{{display:block;padding:8px 10px;border-radius:10px;color:var(--text)}}.dx-res a:hover{{background:var(--soft);text-decoration:none}}.dx-res small{{display:block;color:var(--muted);font-size:12px}}.dx-res p{{margin:8px;color:var(--muted)}}\n.dx-wrap{{display:grid;grid-template-columns:var(--side) minmax(0,1fr) var(--toc);max-width:1560px;margin:0 auto;padding-top:var(--top);min-height:100vh}}\n.dx-nav{{position:sticky;top:var(--top);height:calc(100vh - var(--top));overflow-y:auto;padding:22px 14px 40px 22px;border-right:1px solid var(--line);scrollbar-width:thin;align-self:start}}.dx-nav h4{{margin:20px 0 6px 10px;font-size:.72rem;letter-spacing:.09em;text-transform:uppercase;color:var(--muted);font-weight:800}}.dx-nav h4:first-child{{margin-top:0}}\n.dx-nav a{{display:block;padding:6px 10px;margin:1px 0;border-radius:10px;color:var(--text);font-size:.93rem;line-height:1.35}}.dx-nav a:hover{{background:var(--soft);text-decoration:none}}.dx-nav a[aria-current],.dx-nav a.on{{background:var(--soft);color:var(--ac);font-weight:700;box-shadow:inset 3px 0 var(--ac)}}\n.dx-main{{min-width:0;padding:34px clamp(18px,4vw,56px) 80px}}.dx-card{{max-width:820px;margin:0 auto}}.dx-card>h1.dx-title{{margin:0 0 18px;font-size:2.1rem;line-height:1.2;letter-spacing:-.02em;color:var(--head);padding-bottom:14px;border-bottom:1px solid var(--line)}}.dx-card img{{max-width:100%}}\n.dx-card h1,.dx-card h2,.dx-card h3,.dx-card h4,.dx-card [class^=header-]{{color:var(--head)!important;border-image:none}}.dx-card h2{{margin-top:2em;padding-bottom:6px;border-bottom:1px solid var(--line)}}.dx-card pre,.dx-card code{{background:var(--code);border-radius:8px}}.dx-card code{{padding:1px 6px;font-size:.92em}}.dx-card pre{{padding:14px 16px;overflow:auto}}.dx-card pre code{{padding:0;background:none}}\n.dx-card table{{border-collapse:collapse;max-width:100%;display:block;overflow:auto}}html.dk .rt-table{{--rt-line:rgba(111,231,255,.32);--rt-ink:#d6f4fa;--rt-head:#0b5568;--rt-head-ink:#eefcff;--rt-row:#073a47;--rt-alt:#0a4556}}.dx-card code{{color:inherit}}.dx-card th,.dx-card td{{border:1px solid var(--line);padding:7px 12px}}.dx-card blockquote{{border-left:3px solid var(--ac);margin:1em 0;padding:.2em 1em;color:var(--muted)}}\n.dx-toc{{position:sticky;top:var(--top);height:calc(100vh - var(--top));overflow-y:auto;padding:34px 18px 40px 6px;font-size:.86rem;scrollbar-width:thin;align-self:start}}.dx-toc h4{{margin:0 0 8px;font-size:.72rem;letter-spacing:.09em;text-transform:uppercase;color:var(--muted)}}.dx-toc a{{display:block;padding:3px 0 3px 10px;color:var(--muted);border-left:2px solid var(--line);line-height:1.35}}.dx-toc a:hover{{color:var(--text);text-decoration:none}}.dx-toc a.on{{color:var(--ac);border-color:var(--ac)}}.dx-toc a.l3{{padding-left:22px;font-size:.82rem}}\n.dx-pn{{display:flex;gap:12px;justify-content:space-between;max-width:820px;margin:38px auto 0}}.dx-pn a{{flex:1;border:1px solid var(--line);background:var(--panel);border-radius:14px;padding:12px 16px;color:var(--text);text-decoration:none}}.dx-pn a:hover{{border-color:var(--ac)}}.dx-pn small{{display:block;color:var(--muted);font-size:.78rem}}.dx-pn a.nx{{text-align:right}}\n.dx-foot{{text-align:center;color:var(--muted);font-size:14px;padding:26px 18px 40px;border-top:1px solid var(--line)}}.dx-menu{{display:none}}\n@media(max-width:1100px){{.dx-wrap{{grid-template-columns:var(--side) minmax(0,1fr)}}.dx-toc{{display:none}}}}\n@media(max-width:820px){{.dx-wrap{{grid-template-columns:minmax(0,1fr)}}.dx-menu{{display:grid}}.dx-nav{{position:fixed;left:0;top:var(--top);bottom:0;width:290px;z-index:40;background:var(--bg);transform:translateX(-102%);transition:transform .2s}}.dx-nav.nv{{transform:none}}}}\n@media print{{.dx-top,.dx-nav,.dx-toc,.dx-pn,.dx-foot{{display:none}}.dx-wrap{{display:block;padding:0}}.dx-main{{padding:0}}}}\n"
    SITE_JS = "\n(function(){var d=document,h=d.documentElement,K='doxy-theme';function ap(t){var dark=t==='dark'||(t!=='light'&&matchMedia('(prefers-color-scheme: dark)').matches);h.classList.toggle('dk',dark)}\nvar t=null;try{t=localStorage.getItem(K)}catch(e){}t=t||(window.DOXY_THEME||'auto');ap(t);\nd.addEventListener('click',function(e){var b=e.target.closest('[data-dx]');if(!b)return;if(b.dataset.dx==='theme'){var cur=h.classList.contains('dk')?'dark':'light';var nx=cur==='dark'?'light':'dark';try{localStorage.setItem(K,nx)}catch(x){}ap(nx)}if(b.dataset.dx==='menu')h.classList.toggle('nv')});\nvar inp=d.getElementById('dx-q'),box=d.getElementById('dx-res');if(inp&&box&&window.DOXY_SEARCH){var run=function(){var q=inp.value.trim().toLowerCase();if(!q){box.classList.remove('on');return}var words=q.split(/\\s+/);var hits=[];DOXY_SEARCH.forEach(function(p){var s=0,tl=p.t.toLowerCase(),xl=p.x.toLowerCase();words.forEach(function(w){if(tl.indexOf(w)>-1)s+=5;if(xl.indexOf(w)>-1)s+=1});if(s)hits.push([s,p])});hits.sort(function(a,b){return b[0]-a[0]});box.innerHTML=hits.length?hits.slice(0,8).map(function(x){var p=x[1],i=p.x.toLowerCase().indexOf(words[0]);var sn=i>-1?p.x.slice(Math.max(0,i-40),i+90):p.x.slice(0,110);return '<a href=\"'+p.u+'\"><b>'+p.t.replace(/</g,'&lt;')+'</b><small>'+sn.replace(/</g,'&lt;')+'</small></a>'}).join(''):'<a><small>No pages match.</small></a>';box.classList.add('on')};inp.addEventListener('input',run);inp.addEventListener('focus',run);d.addEventListener('click',function(e){if(!e.target.closest('.dx-search'))box.classList.remove('on')});d.addEventListener('keydown',function(e){if(e.key==='/'&&d.activeElement!==inp&&!/INPUT|TEXTAREA/.test((d.activeElement||{}).tagName||'')){e.preventDefault();inp.focus()}if(e.key==='Escape'){box.classList.remove('on');inp.blur()}})}\nvar spa=window.DOXY_SPA;if(spa){var show=function(){var id=(location.hash||'#index').slice(1)||'index';var cur=d.getElementById('p-'+id)||d.getElementById('p-index');d.querySelectorAll('.dx-page').forEach(function(s){s.hidden=s!==cur});d.querySelectorAll('.dx-nav a').forEach(function(a){if(a.getAttribute('href')==='#'+cur.id.slice(2))a.setAttribute('aria-current','page');else a.removeAttribute('aria-current')});h.classList.remove('nv');d.title=cur.getAttribute('data-title')+' | '+(window.DOXY_NAME||'Docs');scrollTo(0,0)};addEventListener('hashchange',show);show()}\n})();\n"
    def shell(cfg, pages, current, mode, rendered):
        href = lambda p: ("#" + p.slug) if (mode == "spa") else ("index.html" if (p.slug == "index") else (p.slug + ".html"))
        secs = new Map()
        @arrow
        def _cbc39j_13(p):
            k = p.section or ""
            if not secs.has(k):
                secs.set(k, [])
            secs.get(k).push(p)
        pages.forEach(_cbc39j_13)
        js(r"""const nav = [...secs.entries()].map(([k, l]) => (k ? '<h4>' + esc(k) + '</h4>' : '') + l.map((p) => '<a href="' + href(p) + '"' + (p === current && mode !== 'spa' ? ' aria-current="page"' : '') + '>' + esc(p.title) + '</a>').join('')).join('');""")
        declare nav
        brand = ((((("<a class=\"dx-brand\" href=\"" + href(pages[0])) + "\">") + ((("<img src=\"" + esc(cfg.logo)) + "\" alt=\"\">") if cfg.logo else "")) + "<span>") + esc(cfg.name)) + "</span></a>"
        top = ("<header class=\"dx-top\"><button class=\"dx-btn dx-menu\" data-dx=\"menu\" aria-label=\"Menu\">Menu</button>" + brand) + "<span class=\"dx-grow\"></span><div class=\"dx-search\"><input id=\"dx-q\" type=\"search\" placeholder=\"Search ( / )\" aria-label=\"Search the docs\" autocomplete=\"off\"><div class=\"dx-res\" id=\"dx-res\"></div></div><button class=\"dx-btn\" data-dx=\"theme\" aria-label=\"Switch light and dark\">Light / Dark</button></header>"
        @arrow
        def _cbc39j_14(p):
            r = rendered.get(p)
            i = pages.indexOf(p)
            prev = pages[i - 1]
            next = pages[i + 1]
            toc = (("<aside class=\"dx-toc\"><h4>On this page</h4>" + r.heads.map(lambda h: (((((((("<a class=\"l" + h.level) + "\" href=\"#") + ("" if (mode == "spa") else "")) + h.id) + "\" data-h=\"") + h.id) + "\">") + esc(h.text)) + "</a>").join("")) + "</aside>") if r.heads.length else "<aside class=\"dx-toc\"></aside>"
            pn = (("<div class=\"dx-pn\">" + ((((("<a href=\"" + href(prev)) + "\"><small>Previous</small>") + esc(prev.title)) + "</a>") if prev else "<span></span>")) + ((((("<a class=\"nx\" href=\"" + href(next)) + "\"><small>Next</small>") + esc(next.title)) + "</a>") if next else "<span></span>")) + "</div>"
            return {"main": ((((("<main class=\"dx-main\"><article class=\"dx-card\"><h1 class=\"dx-title\">" + esc(p.title)) + "</h1>") + r.html) + "</article>") + pn) + "</main>", "toc": toc}
        one = _cbc39j_14
        foot = ("<footer class=\"dx-foot\">" + esc((cfg.footer or cfg.tagline) or "")) + "<br><small>Made with Doxy</small></footer>"
        head = lambda title: ((((("<!DOCTYPE html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>" + esc(title)) + "</title><meta name=\"description\" content=\"") + esc(cfg.tagline)) + "\"><meta name=\"theme-color\" content=\"") + esc(cfg.accent)) + "\">"
        if mode == "spa":
            @arrow
            def _cbc39j_15(p):
                const o = one(p)
                return (((((((("<section class=\"dx-page\" id=\"p-" + p.slug) + "\" data-title=\"") + esc(p.title)) + "\" hidden><div class=\"dx-wrap\"><nav class=\"dx-nav\" aria-label=\"Pages\">") + nav) + "</nav>") + o.main) + o.toc) + "</div></section>"
            const body = pages.map(_cbc39j_15).join("")
            return ((((((((((((((head(cfg.name) + "<style>") + (rendered.css or "")) + "</style><script>window.DOXY_SPA=1;window.DOXY_NAME=") + JSON.stringify(cfg.name)) + ";window.DOXY_THEME=") + JSON.stringify(cfg.theme)) + ";window.DOXY_SEARCH=") + JSON.stringify(rendered.search).replace(regex("<", "g"), "\\u003c")) + ";</script></head><body>") + top) + body) + foot) + "<script>") + SITE_JS) + "</script></body></html>"
        o = one(current)
        return (((((((((((head(cfg.name if (current == pages[0]) else ((current.title + " | ") + cfg.name)) + "<link rel=\"stylesheet\" href=\"doxy.css\"><script>window.DOXY_THEME=") + JSON.stringify(cfg.theme)) + ";</script><script src=\"search.js\"></script></head><body>") + top) + "<div class=\"dx-wrap\"><nav class=\"dx-nav\" aria-label=\"Pages\">") + nav) + "</nav>") + o.main) + o.toc) + "</div>") + foot) + "<script src=\"doxy.js\"></script></body></html>"
    # the dark rules for Keydown's document blocks (cards, callouts...) are prefixed so they only apply to the dark theme
    async def darkBlocks():
        try:
            const t = await (await fetch("doxy-dark.css")).text()
            return t.replace(regex("\\/\\*[\\s\\S]*?\\*\\/", "g"), "").replace(regex("([^{}]+)\\{", "g"), lambda all, sel: sel.split(",").map(lambda s: "html.dk " + s.trim()).join(", ") + "{")
        except Exception as e:
            return ""
    @arrow
    async def _cbc39j_16(mode):
        cfg = Doxy.config()
        all = Doxy.pages()
        pages = all.filter(lambda p: not p.hidden)
        if not pages.length:
            raise new Error("Write at least one page first!")
        rendered = new Map()
        classes = new Set()
        search = []
        for p in pages:
            const r = await renderPage(p)
            rendered.set(p, r)
            r.classes.forEach(lambda c: classes.add(c))
            search.push({"t": p.title, "u": ("#" + p.slug) if (mode == "spa") else ("index.html" if (p.slug == "index") else (p.slug + ".html")), "x": r.text.slice(0, 1800)})
        css = (((((SITE_CSS(cfg.accent) + "\n/* Keydown styles used by these pages */\n") + usedCss(classes)) + "\n/* Dark Keydown for the dark theme */\n") + usedFrom(await darkSheets(), classes, "html.dk ")) + "\n") + (await darkBlocks())
        rendered.css = css
        rendered.search = search
        if mode == "spa":
            return {"index.html": shell(cfg, pages, pages[0], "spa", rendered)}
        files = {"doxy.css": css, "doxy.js": SITE_JS, "search.js": ("window.DOXY_SEARCH=" + JSON.stringify(search)) + ";", ".nojekyll": "", "README.txt": "This documentation site was made with Doxy (radii-office.com/doxy).\nIt is plain HTML, CSS and JavaScript: upload this whole folder to GitHub Pages, Netlify, Cloudflare Pages or any web host.\nOpen index.html to see it locally.\n"}
        @arrow
        def _cbc39j_17(p):
            files["index.html" if (p.slug == "index") else (p.slug + ".html")] = shell(cfg, pages, p, "multi", rendered)
        pages.forEach(_cbc39j_17)
        files["404.html"] = shell(cfg, pages, pages[0], "multi", rendered).replace("<main class=\"dx-main\">", "<main class=\"dx-main\"><article class=\"dx-card\"><h1 class=\"dx-title\">Page not found</h1><p>That page does not exist. Try the menu or the search box.</p></article></main><main class=\"dx-main\" hidden>")
        return files
    Doxy.build = _cbc39j_16
    # ---------- a small ZIP writer (stored, no compression) ----------
    @arrow
    def _cbc39j_18():
        t = new Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            let c = n
            cfor let k = 0; k < 8; k += 1:
                js(r"""c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;""")
            js(r"""t[n] = c >>> 0;""")
        return t
    CRC = _cbc39j_18()
    @arrow
    def _cbc39j_19(b):
        c = 0xffffffff
        cfor let i = 0; i < b.length; i += 1:
            js(r"""c = CRC[(c ^ b[i]) & 255] ^ (c >>> 8);""")
        js(r"""return (c ^ 0xffffffff) >>> 0;""")
    crc32 = _cbc39j_19
    @arrow
    def _cbc39j_20(files):
        enc = new TextEncoder()
        parts = []
        cen = []
        off = 0
        d = new Date()
        dt = ((((d.getFullYear() - 1980) << 9) | ((d.getMonth() + 1) << 5)) | d.getDate()) & 0xffff
        tm = (((d.getHours() << 11) | (d.getMinutes() << 5)) | (d.getSeconds() >> 1)) & 0xffff
        js(r"""const u16 = (n) => [n & 255, n >> 8 & 255], u32 = (n) => [n & 255, n >> 8 & 255, n >> 16 & 255, n >>> 24 & 255];""")
        declare u16, u32
        for name, content in Object.entries(files):
            const nb = enc.encode(name)
            const data = enc.encode(content)
            const crc = crc32(data)
            const lh = new Uint8Array([0x50, 0x4b, 3, 4, 20, 0, 0, 8, 0, 0, *u16(tm), *u16(dt), *u32(crc), *u32(data.length), *u32(data.length), *u16(nb.length), 0, 0])
            parts.push(lh, nb, data)
            cen.push(new Uint8Array([0x50, 0x4b, 1, 2, 20, 0, 20, 0, 0, 8, 0, 0, *u16(tm), *u16(dt), *u32(crc), *u32(data.length), *u32(data.length), *u16(nb.length), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, *u32(off)]), nb)
            off += (lh.length + nb.length) + data.length
        cl = cen.reduce(lambda s, x: s + x.length, 0)
        end = new Uint8Array([0x50, 0x4b, 5, 6, 0, 0, 0, 0, *u16(Object.keys(files).length), *u16(Object.keys(files).length), *u32(cl), *u32(off), 0, 0])
        return new Blob([*parts, *cen, end], {"type": "application/zip"})
    Doxy.zip = _cbc39j_20
    @arrow
    def _cbc39j_21(name, blob):
        a = document.createElement("a")
        a.href = URL.createObjectURL(blob)
        a.download = name
        document.body.append(a)
        a.click()
        @arrow
        def _cbc39j_22():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(_cbc39j_22, 800)
    download = _cbc39j_21
    # ---------- the dialogs ----------
    @arrow
    def _cbc39j_23(tag, attrs, *kids):
        e = document.createElement(tag)
        js(r"""Object.entries(attrs || {}).forEach(([k, v]) => { if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else if (k === 'style') e.style.cssText = v; else if (k.startsWith('on')) e.addEventListener(k.slice(2), v); else e.setAttribute(k, v); });""")
        kids.flat().forEach(lambda c: (c != None) and e.append(c if c.nodeType else document.createTextNode(String(c))))
        return e
    el = _cbc39j_23
    field = lambda label, input, hint: el("label", {"class": "dx-f", "style": "display:grid;gap:4px;margin:0 0 12px"}, el("span", {"text": label, "style": "font-weight:700;font-size:13px"}), input, el("small", {"text": hint, "style": "opacity:.7"}) if hint else None)
    inputCss = "width:100%;padding:8px 10px;border:1px solid rgba(2,132,199,.35);border-radius:10px;font:inherit;background:#fff;color:#0c4a6e"
    @arrow
    def _cbc39j_24():
        c = Doxy.config()
        name = el("input", {"value": c.name, "style": inputCss})
        tag = el("input", {"value": c.tagline, "style": inputCss})
        logo = el("input", {"value": c.logo, "placeholder": "https://... (optional)", "style": inputCss})
        foot = el("input", {"value": c.footer, "placeholder": "For example: Copyright 2026 My Team", "style": inputCss})
        acc = el("input", {"type": "color", "value": c.accent, "style": "width:64px;height:36px;border:0;padding:0;background:none"})
        @arrow
        def _cbc39j_25(t):
            o = el("option", {"value": t, "text": {"auto": "Follow the visitor's system", "light": "Always light", "dark": "Always dark"}[t]})
            if t == c.theme:
                o.selected = True
            return o
        theme = el("select", {"style": inputCss}, ["auto", "light", "dark"].map(_cbc39j_25))
        box = el("div", {}, field("Site name", name), field("Tagline (also the search description)", tag), field("Logo address", logo), field("Accent color", acc), field("Theme", theme), field("Footer text", foot))
        def _cbc39j_26():
            n = Doxy.config()
            Object.assign(n, {"name": name.value.trim() or "My Docs", "tagline": tag.value.trim(), "logo": logo.value.trim(), "footer": foot.value.trim(), "accent": acc.value, "theme": theme.value})
            Doxy.saveConfig(n)
            toast("Site settings saved!")
            return True
        OfficeShell.dialog("Doxy Site Settings", box, [{"label": "Cancel", "value": False}, {"label": "Save", "primary": True, "value": _cbc39j_26}])
    Doxy.openSettings = _cbc39j_24
    @arrow
    def _cbc39j_27():
        pages = Doxy.pages()
        c = Doxy.config()
        rows = []
        @arrow
        def _cbc39j_28(p):
            sec = el("input", {"value": p.section, "placeholder": "Section (optional)", "style": inputCss + ";max-width:220px"})
            hid = el("input", {"type": "checkbox"})
            hid.checked = p.hidden
            rows.push([p, sec, hid])
            return el("div", {"style": "display:grid;grid-template-columns:1fr 220px auto;gap:10px;align-items:center"}, el("div", {}, el("b", {"text": p.title}), el("small", {"text": "  /" + ("" if (p.slug == "index") else (p.slug + ".html")), "style": "opacity:.6"})), sec, el("label", {"style": "font-size:13px;display:flex;gap:5px;align-items:center"}, hid, "Hide"))
        tbl = el("div", {"style": "display:grid;gap:8px;max-height:52vh;overflow:auto"}, pages.map(_cbc39j_28) if pages.length else [el("p", {"text": "Your document has no pages yet. Write something, and press New Page (Insert or Home) to start the next page!"})])
        intro = el("p", {"text": "Every page of your document is a page of the site, in the same order. Give pages the same section name to group them in the sidebar. The first page is the home page!", "style": "margin:0 0 12px"})
        def _cbc39j_29():
            n = Doxy.config()
            js(r"""rows.forEach(([p, sec, hid]) => { if (sec.value.trim()) n.nav[p.slug] = sec.value.trim(); else delete n.nav[p.slug]; if (hid.checked) n.hidden[p.slug] = true; else delete n.hidden[p.slug]; });""")
            Doxy.saveConfig(n)
            toast("Navigation saved!")
            return True
        OfficeShell.dialog("Doxy Navigation", el("div", {}, intro, tbl), [{"label": "Cancel", "value": False}, {"label": "Save", "primary": True, "value": _cbc39j_29}])
    Doxy.openNavigation = _cbc39j_27
    @arrow
    async def _cbc39j_30():
        toast("Building the preview...")
        try:
            const f = await Doxy.build("spa")
            const fr = el("iframe", {"style": "width:min(1040px,80vw);height:68vh;border:1px solid rgba(2,132,199,.35);border-radius:12px;background:#fff", "title": "Site preview"})
            fr.srcdoc = f["index.html"]
            OfficeShell.dialog("Doxy Preview", fr, [{"label": "Close", "primary": True, "value": True}])
        except Exception as e:
            toast(e.message or "Could not build the preview!")
    Doxy.preview = _cbc39j_30
    @arrow
    async def _cbc39j_31():
        toast("Building your site...")
        try:
            const f = await Doxy.build("multi")
            const c = Doxy.config()
            download(slugify(c.name) + "-site.zip", Doxy.zip(f))
            toast(("Your site is ready: " + Object.keys(f).filter(lambda k: regex("\\.html$", "").test(k)).length) + " pages in a ZIP!")
        except Exception as e:
            toast(e.message or "Could not build the site!")
    Doxy.exportZip = _cbc39j_31
    @arrow
    async def _cbc39j_32():
        try:
            const f = await Doxy.build("spa")
            download(slugify(Doxy.config().name) + ".html", new Blob([f["index.html"]], {"type": "text/html"}))
            toast("Saved the whole site as one HTML file!")
        except Exception as e:
            toast(e.message or "Could not build the site!")
    Doxy.exportSingle = _cbc39j_32
    @arrow
    def _cbc39j_33():
        b = el("div", {"style": "line-height:1.6"}, el("p", {"text": "Export gives you a ZIP of plain files. Unzip it and upload the folder anywhere that hosts static websites:"}), el("ul", {}, el("li", {"text": "GitHub Pages: put the files in a repository and turn on Pages."}), el("li", {"text": "Netlify or Cloudflare Pages: drag the folder onto the dashboard."}), el("li", {"text": "Your own server: copy the files into the public folder."})), el("p", {"text": "Open index.html to look at it on your computer first. Search, dark mode and the sidebar all work without a server!"}))
        OfficeShell.dialog("How to Publish a Doxy Site", b, [{"label": "Got it", "primary": True, "value": True}])
    Doxy.howTo = _cbc39j_33
_cbc39j_1(window if ((typeof(window)) != "undefined") else globalThis)
