# radix: js
# =====================================================================
# POOLSIDE STYLE LOOKUP (PSL)! Search every Poolside style (1,710 designs x 5 colorways = 8,550 styles) that used to live in the
# Style Gallery. Pick one to insert it; star the ones you love. Favorites are kept in ONE place for every Radii Office app on
# this address (Bitbook, Waterflow...), so a star in one shows up in the other right away!
# PSL.open({ insert(style) })   opens the lookup; insert gets { id, fam, famName, name, col, cls, kd, pk(words) }
# PSL.favs() / PSL.isFav(id) / PSL.toggle(id) / PSL.add(ids)   the shared favorites
# PSL.onChange(fn)              runs when favorites change here or in another app or tab
# Needs psl-data.js first. Written <id-N words> in Poolside Keydown, @id-N@words@ in Keydown.
# =====================================================================
def _cbk0pv_1(root):
    js("'use strict'")
    DATA = root.PSL_DATA
    if not DATA:
        return
    KEY = "radii_psl_favorites_v1"
    SCRIPT = (document.currentScript and document.currentScript.src) or ""
    STYLES = []
    @arrow
    def _cbk0pv_3(f):
        @arrow
        def _cbk0pv_4(pal, i):
            id = (f[0] + "-") + (i + 1)
            STYLES.push({"id": id, "fam": f[0], "famName": f[1], "name": pal, "col": f[3], "colName": DATA.cols[f[3]] or f[3], "n": i + 1, "cls": (("us-chip us-" + f[0]) + " us-") + id, "kd": ("@" + id) + "@Text@", "hay": ((((((f[1] + " ") + pal) + " ") + id) + " ") + (DATA.cols[f[3]] or "")).toLowerCase()})
        return f[2].forEach(_cbk0pv_4)
    DATA.fams.forEach(_cbk0pv_3)
    BY_ID = {}
    @arrow
    def _cbk0pv_5(s):
        BY_ID[s.id] = s
    STYLES.forEach(_cbk0pv_5)
    # ---------- favorites, shared by every app on this address ----------
    favs = []
    listeners = []
    def read():
        try:
            const a = JSON.parse(localStorage.getItem(KEY) or "[]")
            return a.filter(lambda id: ((typeof(id)) == "string") and BY_ID[id]) if Array.isArray(a) else []
        except Exception as e:
            return []
    def write():
        try:
            localStorage.setItem(KEY, JSON.stringify(favs))
        except Exception as e:
            pass
    def fire():
        @arrow
        def _cbk0pv_6(f):
            try:
                f(favs.slice())
            except Exception as e:
                pass
        listeners.forEach(_cbk0pv_6)
    favs = read()
    @arrow
    def _cbk0pv_7(ev):
        if (ev.key == KEY) or (ev.key is null):
            favs = read()
            fire()
            refresh()
    window.addEventListener("storage", _cbk0pv_7)
    def _cbk0pv_8(id):
        if not BY_ID[id]:
            return False
        favs = read()
        # (pick up a star made in another app a moment ago)
        i = favs.indexOf(id)
        if i == (-1):
            favs.push(id)
        else:
            favs.splice(i, 1)
        write()
        fire()
        refresh()
        return i == (-1)
    def _cbk0pv_9(ids):
        favs = read()
        changed = False
        @arrow
        def _cbk0pv_10(id):
            if BY_ID[id] and (favs.indexOf(id) == (-1)):
                favs.push(id)
                changed = True
        (ids or []).forEach(_cbk0pv_10)
        if changed:
            write()
            fire()
            refresh()
        return changed
    def _cbk0pv_11(fn):
        listeners.push(fn)
    api = {"styles": STYLES, "find": lambda id: BY_ID[id] or None, "favs": lambda: favs.slice(), "isFav": lambda id: favs.indexOf(id) != (-1), "toggle": _cbk0pv_8, "add": _cbk0pv_9, "onChange": _cbk0pv_11, "open": open, "close": close}
    root.PSL = api
    # ---------- the lookup window ----------
    box = None
    opts = None
    state = {"q": "", "col": "all", "shown": 72}
    PAGE = 72
    def ensureCss():
        if not document.getElementById("psl-us-css"):
            const l = document.createElement("link")
            l.id = "psl-us-css"
            l.rel = "stylesheet"
            const v = regex("[?&]v=([\\w]+)", "").exec(SCRIPT)
            l.href = SCRIPT.replace(regex("psl\\.js[^/]*$", ""), "unique-styles.css") + (("?v=" + v[1]) if v else "")
            document.head.appendChild(l)
        if not document.getElementById("psl-style"):
            const st = document.createElement("style")
            st.id = "psl-style"
            st.textContent = [".psl-back { position: fixed; inset: 0; z-index: 100000; display: grid; place-items: center; background: rgba(5, 40, 70, .45); padding: 14px; }", ".psl-box { width: min(860px, 100%); max-height: min(720px, 100%); display: flex; flex-direction: column; border-radius: 18px; border: 2px solid #36cdee; background: #f2fcff; color: #0b2a44; font: 14px/1.4 system-ui, -apple-system, \"Segoe UI\", sans-serif; box-shadow: 0 20px 60px rgba(0, 40, 80, .4); overflow: hidden; }", ".psl-head { display: flex; align-items: center; gap: 10px; padding: 12px 16px; background: #d2f7fc; border-bottom: 2px solid #36cdee; }", ".psl-head h3 { margin: 0; font-size: 17px; flex: 1; }", ".psl-x { width: 30px; height: 30px; border-radius: 50%; border: 2px solid #36cdee; background: #fff; color: #0a93b2; cursor: pointer; font-weight: 800; line-height: 1; }", ".psl-tools { display: flex; flex-wrap: wrap; gap: 8px; padding: 10px 16px 6px; }", ".psl-q { flex: 1 1 220px; min-width: 0; padding: 8px 14px; border-radius: 999px; border: 2px solid #36cdee; background: #fff; color: inherit; font: inherit; outline: none; }", ".psl-cols { display: flex; flex-wrap: wrap; gap: 6px; padding: 0 16px 8px; }", ".psl-col { padding: 4px 12px; border-radius: 999px; border: 2px solid #36cdee; background: #fff; color: #0a93b2; font: 700 12px system-ui, sans-serif; cursor: pointer; }", ".psl-col.on { background: #36cdee; color: #fff; }", ".psl-count { align-self: center; font-size: 12px; color: #4d6e89; margin-left: auto; }", ".psl-grid { flex: 1; min-height: 120px; overflow: auto; display: grid; grid-template-columns: repeat(auto-fill, minmax(190px, 1fr)); gap: 10px; padding: 8px 16px 14px; align-content: start; }", ".psl-card { position: relative; display: flex; flex-direction: column; gap: 6px; padding: 10px 10px 8px; border-radius: 12px; border: 2px solid #b9ecf7; background: #fff; text-align: left; cursor: pointer; font: inherit; color: inherit; }", ".psl-card:hover { border-color: #36cdee; background: #f2fcff; }", ".psl-stage { min-height: 38px; display: flex; align-items: center; font-size: 17px; overflow: hidden; }", ".psl-name { font-size: 12px; font-weight: 700; padding-right: 26px; }", ".psl-sub { font-size: 11px; color: #4d6e89; }", ".psl-star { position: absolute; right: 6px; bottom: 6px; width: 26px; height: 26px; display: grid; place-items: center; border: 0; background: none; color: #9bb7c6; cursor: pointer; border-radius: 50%; padding: 0; }", ".psl-star:hover { background: #d2f7fc; color: #ff8a1b; }", ".psl-star.on { color: #ff8a1b; }", ".psl-star svg { width: 18px; height: 18px; fill: none; stroke: currentColor; stroke-width: 2; stroke-linejoin: round; }", ".psl-star.on svg { fill: currentColor; }", ".psl-more, .psl-none { grid-column: 1 / -1; text-align: center; padding: 8px; }", ".psl-more button { padding: 7px 18px; border-radius: 999px; border: 2px solid #36cdee; background: #d2f7fc; color: #0a93b2; font: 700 13px system-ui, sans-serif; cursor: pointer; }", ".psl-foot { padding: 8px 16px 12px; font-size: 12px; color: #4d6e89; border-top: 1px solid #b9ecf7; }", "@media (prefers-color-scheme: dark) { body[data-theme=\"night\"] .psl-box { background: #0d2640; color: #e6f4ff; } }", "body[data-theme=\"night\"] .psl-box { background: #0d2640; color: #e6f4ff; border-color: #36cdee; } body[data-theme=\"night\"] .psl-head { background: #12395e; } body[data-theme=\"night\"] .psl-card, body[data-theme=\"night\"] .psl-q, body[data-theme=\"night\"] .psl-col:not(.on), body[data-theme=\"night\"] .psl-x { background: #12395e; color: #e6f4ff; border-color: #2b5f8f; } body[data-theme=\"night\"] .psl-sub, body[data-theme=\"night\"] .psl-foot, body[data-theme=\"night\"] .psl-count { color: #93b6d3; }"].join("\n")
            document.head.appendChild(st)
    STAR = "<svg viewBox=\"0 0 24 24\"><path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.3 1.1 6.1L12 16.9 6.6 19.8l1.1-6.1L3.2 9.4l6.1-.8z\"/></svg>"
    def matches():
        words = state.q.toLowerCase().split(regex("\\s+", "")).filter(Boolean)
        @arrow
        def _cbk0pv_12(s):
            if state.col == "fav":
                if favs.indexOf(s.id) == (-1):
                    return False
            elif (state.col != "all") and (s.col != state.col):
                return False
            return words.every(lambda w: s.hay.indexOf(w) != (-1))
        return STYLES.filter(_cbk0pv_12)
    def esc(t):
        return String(t).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    def refresh():
        if not box:
            return
        list = matches()
        cols = box.querySelector(".psl-cols")
        cols.innerHTML = ""
        @arrow
        def _cbk0pv_13(c):
            b = document.createElement("button")
            b.type = "button"
            b.className = "psl-col" + (" on" if (state.col == c[0]) else "")
            b.textContent = ("★ " if (c[0] == "fav") else "") + c[1]
            @arrow
            def _cbk0pv_14():
                state.col = c[0]
                state.shown = PAGE
                refresh()
            b.addEventListener("click", _cbk0pv_14)
            cols.appendChild(b)
        [["all", "All"], ["fav", ("Favorites (" + favs.length) + ")"]].concat(Object.keys(DATA.cols).map(lambda k: [k, DATA.cols[k]])).forEach(_cbk0pv_13)
        count = document.createElement("span")
        count.className = "psl-count"
        count.textContent = (list.length + " style") + ("" if (list.length == 1) else "s")
        cols.appendChild(count)
        grid = box.querySelector(".psl-grid")
        keepScroll = grid.scrollTop
        grid.innerHTML = ""
        @arrow
        def _cbk0pv_15(s):
            card = document.createElement("div")
            card.className = "psl-card"
            card.setAttribute("role", "button")
            card.tabIndex = 0
            card.title = ("Insert: <" + s.id) + " words>"
            card.innerHTML = (((((((((((((("<div class=\"psl-stage\"><span class=\"" + s.cls) + "\">Text</span></div><div class=\"psl-name\">") + esc(s.famName)) + "</div><div class=\"psl-sub\">") + esc(s.name)) + " · ") + esc(s.colName)) + "</div>") + "<button type=\"button\" class=\"psl-star") + (" on" if (favs.indexOf(s.id) != (-1)) else "")) + "\" title=\"") + ("Remove from favorites" if (favs.indexOf(s.id) != (-1)) else "Add to favorites")) + "\" aria-label=\"Favorite\">") + STAR) + "</button>"
            @arrow
            def _cbk0pv_16():
                close()
                if opts and opts.insert:
                    opts.insert(s)
            pick = _cbk0pv_16
            @arrow
            def _cbk0pv_17(ev):
                if ev.target.closest(".psl-star"):
                    api.toggle(s.id)
                    ev.stopPropagation()
                    return
                pick()
            card.addEventListener("click", _cbk0pv_17)
            @arrow
            def _cbk0pv_18(ev):
                if (ev.key == "Enter") and (not ev.target.closest(".psl-star")):
                    ev.preventDefault()
                    pick()
            card.addEventListener("keydown", _cbk0pv_18)
            grid.appendChild(card)
        list.slice(0, state.shown).forEach(_cbk0pv_15)
        if not list.length:
            const n = document.createElement("div")
            n.className = "psl-none"
            n.textContent = "No favorites yet! Press the star on a style to keep it here." if (state.col == "fav") else "No styles match that search!"
            grid.appendChild(n)
        elif list.length > state.shown:
            const m = document.createElement("div")
            m.className = "psl-more"
            m.innerHTML = ("<button type=\"button\">Show more (" + (list.length - state.shown)) + " left)</button>"
            @arrow
            def _cbk0pv_19():
                state.shown += PAGE * 2
                refresh()
            m.firstChild.addEventListener("click", _cbk0pv_19)
            grid.appendChild(m)
        grid.scrollTop = keepScroll
    def open(o):
        opts = o or {}
        ensureCss()
        if box:
            close()
        state = {"q": "", "col": "fav" if favs.length else "all", "shown": PAGE}
        box = document.createElement("div")
        box.className = "psl-back"
        box.innerHTML = (((("<div class=\"psl-box\" role=\"dialog\" aria-modal=\"true\" aria-label=\"Poolside Style Lookup\"><div class=\"psl-head\"><h3>Poolside Style Lookup</h3><button type=\"button\" class=\"psl-x\" aria-label=\"Close\">×</button></div>" + "<div class=\"psl-tools\"><input class=\"psl-q\" type=\"search\" placeholder=\"Search 8,550 Poolside styles (ripple, gold, tag, wave...)\" autocomplete=\"off\" spellcheck=\"false\" aria-label=\"Search Poolside styles\"></div>") + "<div class=\"psl-cols\"></div><div class=\"psl-grid\"></div>") + "<div class=\"psl-foot\">Click a style to ") + (opts.verb or "use it")) + ". Star the ones you love: favorites are shared by every Radii Office app! In Poolside Keydown a style is written <b>&lt;style-id words&gt;</b>.</div></div>"
        document.body.appendChild(box)
        q = box.querySelector(".psl-q")
        @arrow
        def _cbk0pv_20():
            state.q = q.value
            state.shown = PAGE
            refresh()
        q.addEventListener("input", _cbk0pv_20)
        box.querySelector(".psl-x").addEventListener("click", close)
        @arrow
        def _cbk0pv_21(ev):
            if ev.target == box:
                close()
        box.addEventListener("mousedown", _cbk0pv_21)
        @arrow
        def _cbk0pv_22(ev):
            if ev.key == "Escape":
                ev.stopPropagation()
                close()
        box.addEventListener("keydown", _cbk0pv_22)
        refresh()
        setTimeout(lambda: q.focus(), 30)
    def close():
        if box:
            box.remove()
            box = None
_cbk0pv_1(window)
