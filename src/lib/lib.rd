# radix: js
# Ask Lib, standalone (Unlicense / CC0). Built by scripts/build_lib_standalone.mjs: window.RadiiLib.open() opens the Ask Lib panel (apps give it a button; Ctrl J is the Recall menu).
def fn_root_o5if(root):
    use strict
    if root.__libStandalone:
        return
    root.__libStandalone = True
    root.__LIBBASE = (document.currentScript.src if document.currentScript and document.currentScript.src else "").replace(regex(r"[^/]*$", ""), "")
    # where libwrite-model.json lives
    FB = (root.Flowbin := root.Flowbin or {})
    FB.libStandalone = True
    UI = (FB.ui := FB.ui or {})
    js(r"""UI.h = function h(tag, attrs) {
        const el = document.createElement(tag);
        for (const [k, v] of Object.entries(attrs || {})) { if (v == null || v === false) continue; if (k === 'class') el.className = v; else if (k === 'text') el.textContent = v; else if (k === 'html') el.innerHTML = v; else if (k === 'style') el.style.cssText = v; else if (k.startsWith('on')) el.addEventListener(k.slice(2), v); else if (v === true) el.setAttribute(k, ''); else el.setAttribute(k, v); }
        const add = (c) => { if (Array.isArray(c)) c.forEach(add); else if (c != null && c !== false) el.append(c.nodeType ? c : document.createTextNode(String(c))); };
        Array.prototype.slice.call(arguments, 2).forEach(add); return el;
    };""")
    P = {"back": "<path d=\"M15 5l-7 7 7 7\"/>", "book": "<path d=\"M18 18c0 2.4.352 4-1.598 4H5.75c-.413 0-.75-.373-.75-.833V5.556C5 3 5.7 2 8.2 2h9.2c1.236 0 1.6.486 1.6 1.778V16.3c0 1.106-.282 1.584-1 1.7H7.25C5.925 18 5 19.25 5 20.5\"/>", "star": "<path d=\"M8.765 7.836a1.22 1.22 0 0 1-1.136.826c-1.59.042-3.175.2-4.741.473-.86.15-1.184 1.132-.573 1.73a34.5 34.5 0 0 0 3.79 3.216c.407.299.575.811.42 1.28a30 30 0 0 0-1.267 5.48c-.112.839.786 1.431 1.566 1.031a32 32 0 0 0 4.422-2.749c.438-.32 1.07-.32 1.507 0a31.7 31.7 0 0 0 4.422 2.749c.78.4 1.678-.192 1.567-1.032a30.3 30.3 0 0 0-1.267-5.478 1.14 1.14 0 0 1 .42-1.281 35 35 0 0 0 3.79-3.216c.61-.598.288-1.58-.573-1.73a32 32 0 0 0-4.741-.473 1.25 1.25 0 0 1-1.137-.826A30 30 0 0 0 12.95 2.54c-.4-.712-1.49-.73-1.898 0a30.3 30.3 0 0 0-2.286 5.295\"/>", "trash": "<path d=\"M4 6h16M8.923 6c0-5.313 6.154-5.313 6.154 0M13.6 10.367a26.8 26.8 0 0 1 0 6.537m-3.2-6.536a26.8 26.8 0 0 0 0 6.536M5.6 8.706s-.252 6.219.445 9.227C6.73 20.89 7.8 22 10.741 22h2.518c2.941 0 4.012-1.11 4.697-4.067.697-3.008.444-9.227.444-9.227\"/>", "send": "<path d=\"M22 2L11 13\"/><path d=\"M22 2l-7 20-4-9-9-4z\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "copy": "<rect x=\"9\" y=\"9\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M5 15V5a2 2 0 0 1 2-2h8\"/>", "sparkles": "<path d=\"M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z\"/>", "lightbulb": "<path d=\"M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.5 1 2.5h6c0-1 .3-1.8 1-2.5A6 6 0 0 0 12 3z\"/>", "x": "<path d=\"M6 6l12 12M18 6L6 18\"/>", "check": "<path d=\"M5 12l5 5 9-11\"/>"}
    def ico_2(name, cls):
        s = document.createElementNS("http://www.w3.org/2000/svg", "svg")
        s.setAttribute("viewBox", "0 0 24 24")
        s.setAttribute("class", "ic" + (" " + cls if cls else ""))
        s.innerHTML = P[name] or "<circle cx=\"12\" cy=\"12\" r=\"2\"/>"
        return s
    UI.ico = ico_2
    tt = 0
    def toast_2(text):
        def each_x(x):
            return x.remove()
        document.querySelectorAll(".libuptoast").forEach(each_x)
        t = UI.h("div", {"class": "libuptoast", "text": text})
        document.body.append(t)
        clearTimeout(tt)
        def later_2():
            return t.remove()
        tt = setTimeout(later_2, 2200)
    UI.toast = toast_2
    def kd_2(el, text):
        try:
            el.innerHTML = root.Keydown.render(String(text or ""))
            if root.KeydownNext and root.KeydownNext.apply:
                try:
                    root.KeydownNext.apply(el, {"editing": False})
                except Exception as e:
                    # plain
                    pass
        except Exception as e:
            el.textContent = text
            el.style.whiteSpace = "pre-wrap"
        return el
    UI.kd = kd_2
    def modal_2(title, body):
        box = UI.h("div", {"class": "libquick in", "style": "position:fixed;right:20px;bottom:20px;"}, body)
        document.body.append(box)
        def close_2():
            return box.remove()
        return {"close": close_2, "box": box}
    UI.modal = modal_2
    # Keydown draws Lib's answers: load it once when Lib is first opened (it is cached by the browser)
    # the panel is dark, so it gets Dark Keydown too (lib-dark.css, every rule scoped to .libquick, loaded once)
    def ensureDark():
        if document.getElementById("lib-dark-kd"):
            return
        l = document.createElement("link")
        l.id = "lib-dark-kd"
        l.rel = "stylesheet"
        l.href = (root.__LIBBASE or "https://radii-office.com/lib/") + "lib-dark.css?v=20261219p"
        document.head.appendChild(l)
    def lib_ensure_keydown(go):
        ensureDark()
        if root.Keydown and root.Keydown.render:
            return go()
        s = document.createElement("script")
        s.src = ("/" if regex(r"^(www\.)?radii-office\.com$|^radii-office\.pages\.dev$", "").test(location.hostname) else "https://radii-office.com/") + "Keydown.js"
        s.onload = go
        def onerror_2():
            return UI.toast("Lib could not load Keydown!")
        s.onerror = onerror_2
        document.head.append(s)
    UI.libEnsureKeydown = lib_ensure_keydown
    st = document.createElement("style")
    st.id = "lib-standalone-css"
    st.textContent = "\n.libquick, .libchat { --panel: #10181c; --line: #25343b; --text: #e4f0f4; --muted: #8aa1ab; --accent: #22d3ee; --hover: rgba(255,255,255,.06); font: 14px/1.5 system-ui, -apple-system, 'Segoe UI', sans-serif; color: var(--text); box-sizing: border-box; text-align: left; }\n.libquick *, .libquick *::before, .libquick *::after { box-sizing: border-box; }\n.libquick .ic { width: 16px; height: 16px; fill: none; stroke: currentColor; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; flex: none; }\n.libquick .btn { display: inline-flex; align-items: center; gap: 6px; border: 1px solid var(--line); background: rgba(255,255,255,.04); color: var(--text); border-radius: 999px; padding: 8px 15px; font: inherit; font-weight: 600; cursor: pointer; } .libquick .btn:hover { background: rgba(255,255,255,.1); } .libquick .btn.sm { padding: 4px 11px; font-size: 13px; }\n.libquick .inp { width: 100%; padding: 8px 13px; border: 1px solid var(--line); border-radius: 999px; background: #0b1215; color: var(--text); font: inherit; } .libquick .inp:focus { outline: 2px solid rgba(34,211,238,.55); border-color: #22d3ee; }\n.libquick .ibtn { display: inline-grid; place-items: center; width: 30px; height: 30px; border: 0; border-radius: 50%; background: none; color: var(--text); cursor: pointer; } .libquick .ibtn:hover { background: rgba(255,255,255,.1); }\n.libquick .grow { flex: 1; } .libquick .muted { color: var(--muted); } .libquick .gbar { height: 8px; border-radius: 999px; background: rgba(255,255,255,.1); overflow: hidden; } .libquick .gbar i { display: block; height: 100%; width: 0; border-radius: 999px; background: #22d3ee; transition: width .15s; }\n.libquick p { margin: 0 0 8px; } .libquick ul { padding-left: 20px; margin: 0 0 8px; } .libquick h1, .libquick h2, .libquick h3 { margin: 8px 0; }\n@keyframes cpcPop { from { opacity: 0; transform: scale(.2) rotate(-40deg); } to { opacity: 1; transform: none; } }\ndiv.libquick { z-index: 2147483640; }\n.libuptoast { position: fixed; left: 50%; bottom: 28px; transform: translateX(-50%); z-index: 2147483001; background: #04222a; color: #e6fbff; border: 1px solid #22d3ee; border-radius: 999px; padding: 8px 16px; font: 600 13px system-ui, sans-serif; box-shadow: 0 8px 24px rgba(0,0,0,.45); }\n\n/* Ask Lib */\n.libbtn { border-color: #22d3ee; } .libmini, .libnav { display: block; height: auto; } .nav .libnav { width: 20px; margin: 0 2px; }\n.libchat { display: grid; grid-template-rows: minmax(0, 1fr) auto auto; gap: 10px; height: min(560px, 70vh); } .libscreen .libchat { height: calc(100vh - 220px); min-height: 420px; max-width: 820px; }\n.liblog { overflow: auto; display: grid; gap: 14px; align-content: start; padding: 4px 4px 12px; } .libb { display: flex; gap: 10px; align-items: flex-start; max-width: 100%; } .libb.me { justify-content: flex-end; }\n.libav { flex: none; margin-top: 2px; display: grid; place-items: center; width: 50px; height: 40px; border-radius: 50%; background: #04222a; border: 1px solid #22d3ee; } .libav img { width: 31px; height: auto; display: block; }\n.libmsg { padding: 11px 15px; border-radius: 20px; background: var(--panel); border: 1px solid var(--line); max-width: min(620px, 100%); line-height: 1.55; } .libb.me .libmsg { background: color-mix(in srgb, #22d3ee 16%, transparent); border-color: color-mix(in srgb, #22d3ee 45%, transparent); border-bottom-right-radius: 6px; } .libb.lib .libmsg { border-top-left-radius: 6px; }\n.libb.lib { animation: libIn .3s cubic-bezier(.2, .9, .3, 1.2); } @keyframes libIn { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: none; } }\n.libcol { display: grid; gap: 8px; min-width: 0; } .libmsg p { margin: 0 0 8px; } .libmsg > :last-child { margin-bottom: 0; } .libmsg code { background: color-mix(in srgb, #22d3ee 14%, transparent); border-radius: 6px; padding: 1px 6px; } .libmsg pre { overflow: auto; } .libact { display: flex; gap: 6px; flex-wrap: wrap; }\n.libdots { display: flex; gap: 5px; padding: 14px 16px; border-radius: 20px; background: var(--panel); border: 1px solid var(--line); } .libdots i { width: 8px; height: 8px; border-radius: 50%; background: #22d3ee; animation: libDot 1s infinite ease-in-out; } .libdots i:nth-child(2) { animation-delay: .15s; } .libdots i:nth-child(3) { animation-delay: .3s; } @keyframes libDot { 0%, 80%, 100% { transform: scale(.5); opacity: .4; } 40% { transform: scale(1); opacity: 1; } }\n.libsug { display: flex; flex-wrap: wrap; gap: 6px; } .libchip { border: 1px solid color-mix(in srgb, #22d3ee 55%, transparent); background: color-mix(in srgb, #22d3ee 8%, transparent); color: var(--text); border-radius: 999px; padding: 6px 13px; font-size: 13px; } .libchip:hover { background: color-mix(in srgb, #22d3ee 20%, transparent); }\n.libin { display: flex; gap: 8px; } .libin .inp { flex: 1; } .libstudy { display: grid; gap: 8px; padding: 12px 16px; border-radius: 20px; background: var(--panel); border: 1px solid var(--line); min-width: 260px; } .libstudy .gbar i { background: #22d3ee; }\n.libmodal .mbd { padding-top: 6px; }\n@media (prefers-reduced-motion: reduce) { .libb.lib, .libdots i { animation: none; } }\n/* Lib in cyan: the chat tint and accent, the Ctrl J panel and the /guide browser */\n.libchat.cy .libgo { background: #22d3ee; border-color: #22d3ee; color: #04222a; } .libchat.cy .libgo:hover { filter: brightness(1.08); } .libchat.cy .inp:focus { outline-color: color-mix(in srgb, #22d3ee 60%, transparent); border-color: #22d3ee; }\n.libchat.cy .liblog { background: rgba(34, 211, 238, .05); border-radius: 18px; }\n.libquick { position: fixed; right: 20px; bottom: 20px; width: min(460px, calc(100vw - 24px)); height: min(640px, calc(100vh - 40px)); z-index: 130; display: grid; grid-template-rows: auto minmax(0, 1fr); gap: 8px; padding: 12px 14px 14px; border-radius: 28px; border: 1px solid rgba(34, 211, 238, .55); background: color-mix(in srgb, #22d3ee 7%, var(--panel)); box-shadow: 0 22px 60px rgba(0, 0, 0, .55); opacity: 0; transform: translateY(16px) scale(.97); transition: opacity .16s, transform .22s cubic-bezier(.2, .9, .3, 1.2); } .libquick.in { opacity: 1; transform: none; }\n.libqh { display: flex; align-items: center; gap: 8px; padding: 0 2px 8px; border-bottom: 1px solid rgba(34, 211, 238, .28); } .libqh b { color: #22d3ee; } .libqh small { color: var(--muted); border: 1px solid var(--line); border-radius: 8px; padding: 0 7px; } .libquick .libchat { height: 100%; min-height: 0; }\n.libguide { margin-top: 10px; display: grid; gap: 10px; } .libg-tabs { display: flex; flex-wrap: wrap; gap: 5px; } .libg-tab { border: 1px solid color-mix(in srgb, #22d3ee 40%, transparent); background: none; color: var(--text); border-radius: 999px; padding: 4px 11px; font-size: 12.5px; display: inline-flex; gap: 6px; } .libg-tab small { color: var(--muted); } .libg-tab:hover { background: color-mix(in srgb, #22d3ee 12%, transparent); } .libg-tab.on { background: #22d3ee; border-color: #22d3ee; color: #04222a; } .libg-tab.on small { color: #04222a; opacity: .7; }\n.libg-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(86px, 1fr)); gap: 10px 6px; max-height: 300px; overflow: auto; padding: 4px 2px; } .libg-item { display: grid; justify-items: center; gap: 5px; background: none; border: 1px solid transparent; border-radius: 14px; padding: 8px 4px; color: var(--text); animation: cpcPop .35s cubic-bezier(.34, 1.7, .5, 1) both; animation-delay: calc(var(--i, 0) * 12ms); } .libg-item:hover { border-color: color-mix(in srgb, #22d3ee 55%, transparent); background: color-mix(in srgb, #22d3ee 9%, transparent); } .libg-s { min-height: 26px; display: grid; place-items: center; pointer-events: none; } .libg-s > div { margin: 0; } .libg-item small { font-size: 11px; color: var(--muted); max-width: 84px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }\n.libg-more { display: flex; justify-content: center; }\n@media (prefers-reduced-motion: reduce) { .libquick, .libg-item { transition: none; animation: none; } }\n\n/* Lib's study bar: stripes that slide, like Vida's loading bar */\n.libstudy .gbar { height: 12px; background: rgba(34, 211, 238, .14); } .libstudy .gbar i { background: repeating-linear-gradient(135deg, rgba(255, 255, 255, .34) 0 8px, rgba(255, 255, 255, 0) 8px 16px), linear-gradient(180deg, #67e8f9, #22d3ee 60%, #0891b2); background-size: 22.6px 22.6px, 100% 100%; animation: libStripes .7s linear infinite; box-shadow: inset 0 1px 0 rgba(255, 255, 255, .5); transition: width .18s ease-out; }\n@keyframes libStripes { to { background-position: 22.6px 0, 0 0; } }\n@media (prefers-reduced-motion: reduce) { .libstudy .gbar i { animation: none; } }\n\n/* Ask Lib in the sidebar is cyan (active, and on hover when you are somewhere else), and its page is all about Lib */\n:root:not([data-theme=\"light\"]) .nav.lib.on, :root:not([data-theme=\"light\"]) .nav.lib:not(.on):hover, :root:not([data-theme=\"light\"]) .nav.lib.on:hover { background: rgba(34, 211, 238, .14); color: #22d3ee; } :root:not([data-theme=\"light\"]) .nav.lib:hover { color: #22d3ee; } :root:not([data-theme=\"light\"]) .nav.lib.on .ic, :root:not([data-theme=\"light\"]) .nav.lib:hover .ic { color: #22d3ee; } .nav.lib.on::before, .nav.lib.on::after { background: #22d3ee !important; border-color: #22d3ee !important; } .nav.lib span { transition: color .15s; }\n:root[data-theme=\"light\"] .nav.lib.on, :root[data-theme=\"light\"] .nav.lib:hover { background: rgba(8, 145, 178, .12); color: #0e7490; }\n.libscreen { display: grid; place-items: center; height: 100%; max-width: none !important; padding: 24px; box-sizing: border-box; }\n.libcard { width: min(880px, 100%); height: min(880px, calc(100vh - 48px)); display: grid; grid-template-rows: auto minmax(0, 1fr); gap: 10px; padding: 16px 20px 18px; border-radius: 32px; border: 1px solid rgba(34, 211, 238, .5); background: color-mix(in srgb, #22d3ee 7%, var(--panel)); box-shadow: 0 24px 70px rgba(0, 0, 0, .4); } .libcard .libchat { height: 100% !important; min-height: 0; max-width: none; }\n.libhero { gap: 14px; padding-bottom: 10px; } .libhero b { display: block; color: #22d3ee; font-size: 22px; line-height: 1.1; } .libhero small { color: var(--muted); border: 0; padding: 0; font-size: 14px; } .libav.big { width: 64px; height: 52px; } .libav.big img { width: 40px; }\n@media (max-width: 700px) { .libscreen { padding: 10px; } .libcard { border-radius: 22px; padding: 12px; } }\n\n/* Lib writes documents: the draft shows in a card inside the chat */\n.libdoc { border: 1px solid color-mix(in srgb, #22d3ee 45%, transparent); border-radius: 18px; background: color-mix(in srgb, #22d3ee 4%, var(--panel)); padding: 0 0 10px; max-width: min(660px, 100%); overflow: hidden; }\n.libdoc-h { display: flex; align-items: baseline; gap: 10px; padding: 10px 16px; border-bottom: 1px solid color-mix(in srgb, #22d3ee 30%, transparent); } .libdoc-h b { color: #22d3ee; } .libdoc-h small { color: var(--muted); }\n.libdoc-b { max-height: 380px; overflow: auto; padding: 4px 18px 8px; font-size: 14px; } .libdoc-b h1 { font-size: 1.35em; margin: .6em 0 .3em; } .libdoc-b h2 { font-size: 1.1em; margin: .9em 0 .3em; } .libdoc-b table { border-collapse: collapse; width: 100%; margin: 6px 0; font-size: .95em; } .libdoc-b th, .libdoc-b td { border: 1px solid var(--line); padding: 4px 8px; text-align: left; }\n.libdoc-act { padding: 8px 14px 0; } .libtype { border: 1px solid color-mix(in srgb, #22d3ee 55%, transparent); background: var(--panel); color: var(--text); border-radius: 999px; padding: 5px 10px; font: inherit; font-size: 13px; }\n.libdoc-b > * { margin-top: 0 !important; } .libdoc-b h1, .libdoc-b h2, .libdoc-b h3 { margin: 12px 0 2px !important; padding: 0 !important; line-height: 1.25; } .libdoc-b p, .libdoc-b ul, .libdoc-b ol, .libdoc-b table { margin: 0 0 6px !important; } .libdoc-b li { margin: 1px 0; }\n\n/* teamwork: teams, reviews, reactions */\n.tw-team { display: flex; align-items: center; gap: 10px; margin-top: 12px; } .tw-dot { width: 12px; height: 12px; border-radius: 50%; display: inline-block; flex: none; }\n.tw-members { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; margin: 6px 0 4px 22px; }\n.tw-chip { display: inline-flex; align-items: center; gap: 6px; padding: 3px 10px 3px 4px; border-radius: 999px; border: 1px solid var(--line, #3a3a3a); font-size: 13px; }\n.tw-chip.st-approved { border-color: #4ade80; } .tw-chip.st-changes { border-color: #f87171; } .tw-chip .ico, .tw-chip svg { width: 14px; height: 14px; }\n.tw-x { border: 0; background: none; color: inherit; cursor: pointer; padding: 0 2px; opacity: .6; display: inline-flex; } .tw-x:hover { opacity: 1; }\n.tw-reacts { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 6px; }\n.tw-react { display: inline-flex; align-items: center; gap: 4px; padding: 2px 8px; border-radius: 999px; border: 1px solid var(--line, #3a3a3a); background: none; color: inherit; cursor: pointer; font-size: 12px; }\n.tw-react svg { width: 14px; height: 14px; } .tw-react.empty { opacity: .45; } .tw-react.empty:hover { opacity: 1; } .tw-react.on { border-color: #4ade80; background: rgba(74, 222, 128, .15); } .tw-react:disabled { cursor: default; }\n.tw-review { border: 1px solid var(--line, #3a3a3a); border-left: 4px solid #facc15; border-radius: 16px; padding: 12px 16px; margin-bottom: 14px; } .tw-review.st-approved { border-left-color: #4ade80; } .tw-review.st-changes { border-left-color: #f87171; }\n.tw-rh { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; } .tw-note { margin: 8px 0 0; opacity: .85; } .tw-who { display: flex; flex-wrap: wrap; gap: 6px; margin: 10px 0; } .tw-warn { margin: 4px 0 10px; color: #facc15; font-size: 13px; }\n.tw-pick { max-height: 240px; overflow: auto; display: flex; flex-direction: column; gap: 2px; margin: 10px 0; } .tw-opt { display: flex; align-items: center; gap: 8px; padding: 6px 4px; cursor: pointer; border-radius: 8px; } .tw-opt:hover { background: rgba(127, 127, 127, .12); }\n.tw-rrow { text-decoration: none; color: inherit; }\n\n/* a live Pally design inside a page */\n.dz { display: flex; flex-direction: column; gap: 10px; } .dzbar { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; } .dzbar svg { width: 18px; height: 18px; }\n.dzf { width: 100%; height: calc(100vh - 250px); min-height: 520px; border: 1px solid var(--line, #3a3a3a); border-radius: 16px; background: #1d1d22; }\n\n/* Lib skills: wide code never pushes the bubble past the panel */\n.libchat .libcol, .libquick .libcol { min-width: 0; max-width: 100%; } .libchat .libmsg pre, .libquick .libmsg pre { overflow-x: auto; max-width: 100%; } .libchat .libmsg, .libquick .libmsg { min-width: 0; max-width: 100%; overflow-wrap: anywhere; } .libstyleprev span { transition: transform .2s; } .libstyleprev span:hover { transform: scale(1.06); }\n\n/* My Cheatsheet */\n.libsheetbtn { padding: 8px 11px; flex: none; }\n.libg-cell { position: relative; display: grid; min-width: 0; } .libg-star { position: absolute; top: 3px; right: 3px; width: 22px; height: 22px; display: grid; place-items: center; border: 0; border-radius: 50%; background: rgba(34,211,238,.16); color: inherit; cursor: pointer; opacity: 0; transition: opacity .12s; } .libg-cell:hover .libg-star, .libg-star:focus-visible { opacity: 1; } .libg-star .ic { width: 13px; height: 13px; }\n@media (hover: none) { .libg-star { opacity: .8; } }\n/* My Cheatsheet is its own menu, laid over the chat: soft, roomy and it moves smoothly */\n.libchat { position: relative; }\n.libsheet-menu { position: absolute; inset: 0; z-index: 6; display: flex; flex-direction: column; border-radius: 16px; background: var(--panel, #10181c); animation: libsIn .38s cubic-bezier(.22, 1, .36, 1) both; transition: opacity .2s ease, transform .2s ease; }\n.libsheet-menu.out { opacity: 0; transform: translateY(14px) scale(.985); pointer-events: none; }\n@keyframes libsIn { from { opacity: 0; transform: translateY(18px) scale(.98); } to { opacity: 1; transform: none; } }\n@keyframes libsRow { from { opacity: 0; transform: translateY(12px); } to { opacity: 1; transform: none; } }\n.libsheet-menu .libsheet { display: flex; flex-direction: column; gap: 10px; flex: 1; min-height: 0; min-width: 0; padding: 6px 4px 4px; }\n.libsheet [hidden] { display: none !important; }\n.libsheet .libs-head { display: flex; align-items: center; gap: 10px; min-width: 0; } .libsheet .libs-head b { flex: 1; min-width: 0; font-size: 16px; } .libsheet .libs-note { opacity: .55; font-size: 12px; white-space: nowrap; padding-right: 4px; }\n.libsheet input.libs-find, .libsheet input.libs-own, .libsheet input.libs-name, .libsheet input.libs-memo { -webkit-appearance: none; appearance: none; width: 100%; min-width: 0; height: auto !important; min-height: 0 !important; margin: 0 !important; border: 0 !important; box-shadow: none !important; outline: none; color: inherit; font-family: inherit; }\n.libsheet input.libs-find, .libsheet input.libs-own { padding: 10px 16px !important; border-radius: 999px !important; background: rgba(255,255,255,.06) !important; font-size: 14px; transition: background .2s ease; }\n.libsheet input.libs-find:focus, .libsheet input.libs-own:focus { background: rgba(34,211,238,.13) !important; }\n.libsheet input.libs-name, .libsheet input.libs-memo { padding: 2px 8px !important; border-radius: 9px !important; background: transparent !important; transition: background .2s ease; }\n.libsheet input.libs-name { flex: 1 1 90px; width: 0; font-size: 15px; font-weight: 700; } .libsheet input.libs-memo { font-size: 12.5px; opacity: .8; }\n.libsheet input.libs-name:hover, .libsheet input.libs-memo:hover { background: rgba(255,255,255,.05) !important; }\n.libsheet input.libs-name:focus, .libsheet input.libs-memo:focus { background: rgba(34,211,238,.12) !important; opacity: 1; }\n.libs-scroll { flex: 1; min-height: 0; overflow: auto; display: flex; flex-direction: column; gap: 8px; scroll-behavior: smooth; margin: 0 -2px; padding: 0 2px; }\n.libs-list { display: flex; flex-direction: column; gap: 8px; }\n.libs-row { display: flex; flex-direction: column; align-items: stretch; gap: 4px; flex: none; padding: 12px 10px 10px; border-radius: 18px; background: rgba(255,255,255,.04); animation: libsRow .42s cubic-bezier(.22, 1, .36, 1) both; animation-delay: calc(var(--i, 0) * 45ms); transition: background .25s ease, opacity .19s ease, transform .19s ease; }\n.libs-row:hover, .libs-row:focus-within { background: rgba(255,255,255,.07); }\n.libs-row.out { opacity: 0; transform: translateX(36px); }\n.libs-top { display: flex; align-items: center; gap: 4px; min-width: 0; }\n.libs-pv { flex: none; max-width: 45%; overflow: hidden; padding: 2px 2px 2px 4px; white-space: nowrap; } .libs-pv p { margin: 0 !important; }\n.libs-btns { display: flex; flex: none; gap: 2px; margin-left: auto; }\n.libsheet button.libs-tool { display: inline-grid; place-items: center; flex: none; width: 32px; height: 32px; min-height: 0; margin: 0; padding: 0; border: 0; border-radius: 50%; background: transparent; box-shadow: none; color: #67e8f9; cursor: pointer; transition: background .2s ease, transform .2s cubic-bezier(.22, 1, .36, 1), color .2s ease; }\n.libsheet button.libs-tool:hover { background: rgba(34,211,238,.16); } .libsheet button.libs-tool:active { transform: scale(.86); } .libsheet button.libs-tool.del:hover { background: rgba(248,113,113,.16); color: #fca5a5; }\n.libsheet button.libs-tool.go { width: 40px; height: 40px; background: #22d3ee; color: #04222a; } .libsheet button.libs-tool.go:hover { transform: rotate(90deg); }\n.libsheet button.libs-code { align-self: flex-start; max-width: 100%; margin: 0 0 0 4px; padding: 2px 9px; border: 0; border-radius: 8px; background: rgba(0,0,0,.28); box-shadow: none; color: #a5f3fc; font: 12px/1.6 ui-monospace, Menlo, monospace; text-align: left; white-space: pre-wrap; overflow-wrap: anywhere; cursor: pointer; transition: background .2s ease; }\n.libsheet button.libs-code:hover { background: rgba(34,211,238,.18); }\n.libs-empty { padding: 34px 18px; text-align: center; opacity: .65; animation: libsRow .42s ease both; }\n.libs-foot { display: flex; flex-wrap: wrap; justify-content: center; gap: 4px; padding-top: 4px; }\n.libsheet button.libs-link { display: inline-flex; align-items: center; gap: 6px; margin: 0; padding: 7px 12px; border: 0; border-radius: 999px; background: transparent; box-shadow: none; color: inherit; opacity: .7; font: inherit; font-size: 13px; cursor: pointer; transition: opacity .2s ease, background .2s ease; }\n.libsheet button.libs-link:hover { opacity: 1; background: rgba(255,255,255,.07); }\n.libs-add { display: flex; align-items: center; gap: 8px; } .libsheet .libs-add input { flex: 1; }\n@media (prefers-reduced-motion: reduce) { .libsheet-menu, .libs-row, .libs-empty { animation: none; transition: none; } .libsheet button.libs-tool.go:hover { transform: none; } }\n"
    document.head.append(st)
    root.__LIBIMG = "data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjE4LjQ0IDY1LjggMTczLjA0IDEyMy4yMiIgcm9sZT0iaW1nIiBhcmlhLWxhYmVsPSJMaWIsIHRoZSBGbG93YmluIG1hc2NvdCI+PHRpdGxlPkxpYiwgdGhlIEZsb3diaW4gbWFzY290PC90aXRsZT48cGF0aCBmaWxsPSIjMjJkM2VlIiBkPSJtIDUyLjgzMjAzMSw2NS44MzIwMzEgYyAtNi41MTQzODUsMC4yMDU5ODUgLTEzLjE5NDE2NiwyLjY3NzI1OSAtMTcuNTMxODk3LDcuNjg3Nzk1IC00LjMwMTE2OSw0LjkxMTk4NCAtNi4wODQ3OTMsMTEuNTExNjA5IC02LjQ3MTYzNywxNy45MTA5NzcgLTAuMTYwNzYyLDIuNTQ1NjQ4IC0wLjA2MzExLDUuMTA4MjYyIDAuMjk2NTAzLDcuNjMzNjUgLTguMzE0ODQ1LDEwLjgxMTY3NyAtMTIuMTk0MTE2LDI1LjAxNTE5NyAtMTAuMTM3OTcsMzguNTM1Mzk3IDEuMzE0MTc5LDguODc4MTQgNC43ODY2NDcsMTcuNDU1MDQgMTAuMTAxNjUxLDI0LjY5MzAxIDUuNjkzNjk3LDcuNzA5MTIgMTMuNTgxNjMsMTMuNjM4OTkgMjIuMjkzOTEyLDE3LjU0NTYxIDExLjI1NTU2NSw1LjEyODM3IDIzLjU3OTg3OCw3LjQxMzE1IDM1LjgzNjIyMSw4LjQ3OTc0IDEwLjM2MjY3NywwLjg2ODMxIDIwLjc4OTUxNiwwLjg4ODkzIDMxLjE2ODgwNiwwLjMxMzQyIDEzLjM0MDgyLC0wLjgyMTk1IDI2Ljc5MzMsLTIuOTgwNTggMzkuMTI4NzIsLTguMzIxMTkgOC44MTgxNCwtMy44NDk4IDE2LjkzOTE2LC05LjYwODE1IDIyLjc4NDg4LC0xNy4zMTkyIDYuNjM4OTYsLTguNjk2NjYgMTAuNTM2MjIsLTE5LjQ0MjE5IDExLjEyODQ0LC0zMC4zNTg3NCAwLjU1MzM4LC0xMS45NzYyNCAtMy4zMzIzNiwtMjQuMDc0NTkgLTEwLjYyODg4LC0zMy41NzE5NTMgMC44OTY5MywtNi42OTk4MjggMC4xNjk4NSwtMTMuNzAyMDE2IC0yLjU1NDc3LC0xOS45MTg4MzkgLTIuMjYxODYsLTQuOTcxMjM2IC02LjM0MDY1LC05LjE1NDMyNCAtMTEuNDM2NjYsLTExLjIwOTE0OCAtNS42OTU3NywtMi4zOTUxMyAtMTIuMjEyMDYsLTIuNzUzNzY5IC0xOC4xNjMwMywtMS4xMzA2ODEgLTYuNzk1MjEsMS45NDMzODIgLTEyLjUwMjQyLDYuOTM2NTE0IC0xNS43OTcyLDEzLjEzNTYzOSAtMS40OTc5OCwyLjczNjQwNyAtMi42MTQ4OSw1LjY3MTcyMiAtMy40MTc0OCw4LjY4MzU3NiAtNC44MzQ2LC0xLjAwMjU0MyAtOS43Nzg0OSwtMS4zMjc0MDQgLTE0LjY5NDgxLC0xLjY2NTU4NCAtMy4yMzI0MSwtMC4xOTMzMzkgLTYuNDY4NjgsLTAuMzEwNzg1IC05LjcwNTU4LC0wLjM5NjkxNiAtMC4yODkwNSwwLjEyMzIzNiAtMS4xMDEyOCwtMC4wNTQzOCAtMS42Mzc1OCwwLjA0NjE0IC03LjU4NDg4MywwLjI0ODMzMiAtMTUuMjAzNTgxLDAuNTkyNDQgLTIyLjY4MzE4MiwxLjk0ODEyOCAtMC40ODU5OTIsMC4xNDA2MDEgLTAuMzMxNjMsLTAuODgwMzk5IC0wLjU3MTgxNiwtMS4yMDMyNTQgQyA3OC4xOTM2OTUsODAuNzkyMzM1IDc0LjUzNTYyNSw3NC41MTYwOTEgNjguODgwNzYxLDcwLjUwMzU3OCA2NC4yNzU5MDcsNjcuMTY1ODgxIDU4LjQ5NjQzMSw2NS41NjI2ODkgNTIuODMyMDMxLDY1LjgzMjAzMSBaIG0gMS42NTgyMDMsOS41NzIyNjYgYyA0LjAwNjc5MywtMC4wNDYyNSA4LjEzOTM4NSwxLjM5NjI5NSAxMC44Mzk4NDQsNC40NDMzNTkgMi45MDE3NjcsMy4xMDM0MjYgNC42OTUzMTEsNy4wODg4MjkgNS44NTkzNzUsMTEuMTc1NzgyIDAuNDc3MjY5LDEuNjMwNzQ0IDAuNjczNTI5LDMuNDQ4OTIzIDEuMTE3OTk0LDUuMTMwNDE4IDAuODM3OTEsMi40MzA3NzIgMy44NTgyOTQsMy44MjAwMjcgNi4yMzE2MTUsMi43NzE5MjUgMi43NDI2MDQsLTAuOTA4MjA0IDUuNjMxNTI3LC0xLjE5NTEwNSA4LjQ0NzI2NiwtMS42MDc0MjIgNi4wNTgxMzQsLTAuNzM1NDM5IDEyLjE0MDk5NiwtMC45ODU3MTcgMTguMjYwNzgyLC0xLjEzMDkyNyA4LjI0Mzc4LDAuMjY0NzM2IDE2LjQ3NzIxLDAuNTY5MjcgMjQuNTgxMDEsMi4yNjc2NDYgMS40Mjk3NywwLjM2NzI2NCAyLjg2MjAzLDEuMTU1MTg1IDQuMzcxMjgsMC42OTIxMzEgMS45NTIyNywtMC40Mjc5NjcgMy40OTMwNiwtMi4xNTI2MDcgMy42OTUxMywtNC4xNDMzMDMgMC40MTgxOSwtMi42NzE5IDEuMTA3ODcsLTUuMjU2MjMxIDIuMDk2OTQsLTcuNjg0MTUxIDEuNDkxOTQsLTMuNjEzNTkxIDMuNjI5MzcsLTcuMTQxNDM2IDYuODU4NTksLTkuNDQ3Njk0IDIuODQ3NjcsLTEuOTc1NDUgNi4zOTgzMywtMi42MzU1OTEgOS44MTIyMSwtMi40MzczMzkgMy44NjI3LDAuMTI0Njg5IDcuOTU5MDQsMS4yNjU3MTQgMTAuNTg5MjMsNC4yNjM0OTEgMy4yNzUxOCwzLjczNjI3MyA0LjE4MDQzLDguOTQ4MTggNC4yNTA4MywxMy43MjMyMjMgMC4wOTgxLDIuNDQ2MzY2IC0wLjMxNTA3LDQuODcxMjc5IC0wLjQ3ODg5LDcuMzAxMjI0IDAuMDc4OCwyLjA1OTEzIDEuNzkxMzcsMy40MjIxIDIuODQ3NCw1LjAxNzYgMy43OTA1NSw1LjMyMzU5IDYuMzg3OTMsMTEuNjg4NDYgNy40NDM2OCwxOC4xMzY2IDEuMTM5Nyw2Ljg4NTU5IDAuMzcwMTcsMTQuMDE0MDEgLTEuOTA2OTQsMjAuNTkzMTYgLTEuODg3NDYsNS41NjU1NyAtNC43NzMzMywxMC44Mjg4NCAtOC43NjA2MywxNS4yMDY4MiAtNi40NDAxMyw3LjE0OTQ2IC0xNS4yNTU2NCwxMS43MDc5MSAtMjQuMzQxMjcsMTQuNTQ1NiAtMTAuMjU1MjEsMy4xOTU5MSAtMjAuOTY0NzMsNC40NzQyNyAtMzEuNjM2MTcsNC45NzY1OCAtOC41MjMxOCwwLjM0OTI2IC0xNy4wNzg0MzQsMC4yNjM0NSAtMjUuNTczOTUxLC0wLjM4MDA4IC0xMC44NjUwMzYsLTAuODc4MjcgLTIxLjgyMzA2OCwtMi43NDUzNSAtMzEuOTUyOTgxLC02Ljk1MzcxIC03LjY4OTkyMywtMy4yMTM5NCAtMTQuODIzMzA2LC03Ljk4ODQ4IC0xOS45MTY0NCwtMTQuNjQwMDUgLTQuNzc4NzU4LC02LjI4MDQ4IC03Ljc0MDM2NywtMTMuODc4MTMgLTguODEwNDksLTIxLjY3NzM3IC0xLjQ5NjgzMywtMTEuNDQyMiAyLjE3NjIxNywtMjMuMzQ0NzcgOS40ODgyNywtMzIuMjE2NDcgMS4yMDAxNjEsLTEuMzk1MTIgMS4wNzYwMDQsLTMuMzU4NzY1IDAuNzY2ODEyLC01LjA0OTQyNCAtMC41NDM4NjcsLTUuMTY5MDkxIC0wLjMzMjk0MSwtMTAuNjIyMTY5IDEuODg4NDg4LC0xNS40MDUwODQgMS40NDY5NTksLTMuMDY2MDY3IDQuMTE3MDY4LC01LjU3NzgzNyA3LjM5NjY4MywtNi41NDk0MjggMi4xMTM0NTksLTAuNjg4NTExIDQuMzU2NDUzLC0wLjkxNTkxNyA2LjUzNDMzMywtMC45MjMxMDcgeiIvPjxwYXRoIGZpbGw9IiMyMmQzZWUiIGQ9Im0gODEuMDE1NjI1LDExMi4zMjAzMSBjIC0yLjY1ODQ1NSwwLjAxMTYgLTQuODYwODA1LDIuNTc2NjEgLTQuNjM2ODA0LDUuMTkyMTkgMC4wMTk4NCw2LjE1NzU1IC0wLjA1Nzk2LDEyLjMxODQyIDAuMDUzODcsMTguNDczODMgMC4yNjQxMTcsMi43NTUzIDMuMjcyMDY2LDQuODE3NTUgNS45MzkzODQsNC4wNDA4OCAyLjMzOTM1MSwtMC41MzcwNiAzLjg5MzIxNSwtMi45OTkzMyAzLjYyNDIyOCwtNS4zNDM2MiAtMC4wMTk1NCwtNi4wNTc1NSAwLjA1NzIyLC0xMi4xMTg0MSAtMC4wNTQsLTE4LjE3MzgzIC0wLjI0MzczNCwtMi4zODM2MSAtMi41MzczMSwtNC4zMjQyNCAtNC45MjY2OCwtNC4xODk0NSB6IG0gNDcuNjI0OTk1LDAgYyAtMi42NTg0NSwwLjAxMTYgLTQuODYwOCwyLjU3NjYxIC00LjYzNjgsNS4xOTIxOSAwLjAxOTgsNi4xNTc1NSAtMC4wNTgsMTIuMzE4NDIgMC4wNTM5LDE4LjQ3MzgzIDAuMjY0MTEsMi43NTUzIDMuMjcyMDYsNC44MTc1NSA1LjkzOTM4LDQuMDQwODggMi4zMzkzNSwtMC41MzcwNiAzLjg5MzIxLC0yLjk5OTMzIDMuNjI0MjMsLTUuMzQzNjIgLTAuMDE5NSwtNi4wNTc1NSAwLjA1NzIsLTEyLjExODQxIC0wLjA1NCwtMTguMTczODMgLTAuMjQzNzMsLTIuMzgzNjEgLTIuNTM3MzEsLTQuMzI0MjQgLTQuOTI2NjgsLTQuMTg5NDUgeiIvPjwvc3ZnPgo="
fn_root_o5if(window if typeof(window) != "undefined" else globalThis)
# Lib's document writer (Unlicense / CC0).
# A small, honest writer: it is NOT a big language model. A tiny classifier (naive Bayes, trained by scripts/train_lib_writer.mjs) works out what
# kind of document you asked for, a planner builds the right sections for that kind of document, and a writer fills them with your topic and your
# own points. It never invents facts, names, numbers or quotes: whatever it cannot know becomes a yellow placeholder chip for you to fill in.
# It uses Keydown carefully (headings, lists, tables, checklists, an occasional callout, yellow chips only for placeholders) and checks its own output.
# The model it loads (libwrite-model.json) is about 200 KB, trained on the Radii Office docs plus a set of document blueprints, and runs in the browser.
def fn_root_o5if_2(root):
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
        def fn_2():
            s ^= s << 13
            js(r"""s >>>= 0;""")
            s ^= s >>> 17
            s ^= s << 5
            js(r"""s >>>= 0;""")
            return s / 4294967296
        return fn_2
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
            def fn_3():
                if extraDone:
                    return
                extraDone = True
                def each_x_2(x):
                    if not x:
                        return
                    md.push("## " + clean(x), "", chips(fill("[[Write about " + x.toLowerCase() + " here]]", p)), "")
                extra.forEach(each_x_2)
            addExtraClean = fn_3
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
            def each_x_3(x):
                x = x.replace(regex(r"\s+", "g"), " ").replace(regex(r"^[-*+]\s+", ""), "").trim()
                if x.split(" ").length >= 3 and regex(r"[a-z]{3}", "i").test(x):
                    sents.push(x)
            para.trim().split(regex("(?<=[.!?])\\s+(?=[A-Z\"'(\\[])", "")).forEach(each_x_3)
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
        def each_x_4(x):
            def each_w_5(w):
                if not SUM_STOP.has(w) and w.length > 2:
                    const k = stem(w)
                    tf[k] = (tf[k] or 0) + 1
            return toks(x.s).forEach(each_w_5)
        sents.forEach(each_x_4)
        titleWords = Set(toks(heads[0] or "").map(stem))
        maxTf = Math.max(*Object.values(tf), 1)
        def each_x_5(x, idx):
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
        sents.forEach(each_x_5)
        k = 3 if o.length == "short" else (8 if o.length == "long" else 5)
        chosen = []
        def compare_a_7(a, b):
            return b.sc - a.sc
        def each_x_6(x):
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
        sents.slice().sort(compare_a_7).forEach(each_x_6)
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
fn_root_o5if_2(window if typeof(window) != "undefined" else globalThis)
# LibSkills: three small, honest engines for Lib (Unlicense / CC0). No neural network and no guessing:
# (1) a Keydown style maker that turns "a glossy red pill" into a real @style definition,
# (2) a code helper that writes from a shelf of patterns it knows well (JavaScript, Python, HTML),
# (3) a chat brain with memory (name, notes), jokes, riddles, dice, choices and a few opinions.
# Everything returns plain data, so Lib's chat window draws it.
def fn_root_o5if_3(root):
    use strict
    def fn_4():
        try:
            return root.localStorage
        except Exception as e:
            return None
    LS = fn_4()
    def get_2(k, d):
        try:
            v = LS and LS.getItem("lib-" + k)
            return d if v == None else JSON.parse(v)
        except Exception as e:
            return d
    def set_2(k, v):
        try:
            LS and LS.setItem("lib-" + k, JSON.stringify(v))
        except Exception as e:
            # no storage
            pass
    mem = {"get": get_2, "set": set_2}
    def hash(s):
        h = 7
        cfor let i = 0; i < s.length; i += 1:
            h = h * 31 + s.charCodeAt(i) >>> 0
        return h
    def pick(a, seed):
        return a[Math.abs(seed | 0) % a.length]
    def rnd(n):
        return Math.floor(Math.random() * n)
    def words(t):
        return t.toLowerCase().replace(regex(r"[^a-z0-9#' ]+", "g"), " ").split(regex(r"\s+", "")).filter(Boolean)
    # =========================================================== colors
    NAMES = {"red": "#ef4444", "crimson": "#dc143c", "scarlet": "#ff2400", "orange": "#f97316", "amber": "#f59e0b", "gold": "#e6b422", "golden": "#e6b422", "yellow": "#facc15", "lemon": "#f5e642", "lime": "#84cc16", "green": "#22c55e", "emerald": "#10b981", "mint": "#5eead4", "teal": "#14b8a6", "turquoise": "#2dd4bf", "cyan": "#06b6d4", "aqua": "#22d3ee", "sky": "#38bdf8", "blue": "#3b82f6", "navy": "#1e3a8a", "indigo": "#6366f1", "violet": "#8b5cf6", "purple": "#a855f7", "lavender": "#c4b5fd", "magenta": "#d946ef", "pink": "#ec4899", "rose": "#f43f5e", "coral": "#fb7185", "peach": "#fdba74", "brown": "#92400e", "chocolate": "#7b3f00", "gray": "#6b7280", "grey": "#6b7280", "slate": "#64748b", "silver": "#c0c7d1", "black": "#111827", "white": "#f8fafc", "cream": "#fff7e0"}
    def hex2(h):
        h = h.replace("#", "")
        if h.length == 3:
            def replace_c(c):
                return c + c
            h = h.replace(regex(r".", "g"), replace_c)
        def map_i(i):
            return parseInt(h.substr(i, 2), 16)
        return [0, 2, 4].map(map_i)
    def toHex(a):
        def map_v(v):
            return Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, "0")
        return "#" + a.map(map_v).join("")
    def mix(a, b, k):
        x = hex2(a)
        y = hex2(b)
        def map_v_2(v, i):
            return v * (1 - k) + y[i] * k
        return toHex(x.map(map_v_2))
    def light(c, k):
        return mix(c, "#ffffff", k)
    def dark(c, k):
        return mix(c, "#000000", k)
    def lum(c):
        def map_v_3(v):
            v /= 255
            return v / 12.9 if v < 0.04 else Math.pow((v + 0.055) / 1.055, 2.4)
        f = hex2(c).map(map_v_3)
        return 0.2126 * f[0] + 0.7152 * f[1] + 0.0722 * f[2]
    def ink(bg):
        return dark(bg, 0.78) if lum(bg) > 0.42 else "#ffffff"
    def rgba(c, a):
        x = hex2(c)
        return "rgba(" + x[0] + "," + x[1] + "," + x[2] + "," + a + ")"
    # =========================================================== 1. the style maker
    FINISH = [["gel", regex(r"\b(gel|gloss\w*|shiny|shine|bubble|jelly|wet|lacquer\w*)\b", "")], ["neon", regex(r"\b(neon|glow\w*|cyber|electric|laser)\b", "")], ["glass", regex(r"\b(glass\w*|frost\w*|translucent|see.?through|crystal)\b", "")], ["outline", regex(r"\b(outline\w*|hollow|ring|empty|wire\w*)\b", "")], ["raised", regex(r"\b(3d|raised|button|chunky|pressable|keycap)\b", "")], ["sunken", regex(r"\b(sunken|inset|pressed|engraved|carved)\b", "")], ["striped", regex(r"\b(strip\w*|candy|barber|hazard|diagonal)\b", "")], ["dotted", regex(r"\b(dott\w*|polka|speckle\w*|spotted|dots?)\b", "")], ["rainbow", regex(r"\b(rainbow|spectrum|prism\w*|holographic|iridescent)\b", "")], ["gradient", regex(r"\b(gradient|fade|fading|sunset|ombre|two.?tone)\b", "")], ["paper", regex(r"\b(paper|sticker|label|note|sticky|tape|vintage|retro)\b", "")], ["flat", regex(r"\b(flat|solid|simple|plain|minimal\w*|clean|basic|material)\b", "")]]
    SHAPES = [["pill", regex(r"\b(pill|capsule|bubble|round(ed)?|lozenge|oval)\b", ""), "999px"], ["square", regex(r"\b(square|boxy|sharp|rect\w*|block)\b", ""), "3px"], ["soft", regex(r"\b(soft|rounded square|squircle|smooth)\b", ""), "10px"], ["leaf", regex(r"\b(leaf|petal|tag|ticket|flag)\b", ""), "0 16px 0 16px"], ["blob", regex(r"\b(blob|organic|pebble|stone)\b", ""), "60% 40% 55% 45% / 50% 55% 45% 50%"]]
    def parseStyle(t, base):
        low = t.toLowerCase()
        p = Object.assign({"hasColor": False, "c1": "#3b82f6", "c2": None, "finish": "gel", "shape": "pill", "border": None, "bw": None, "shadow": "normal", "size": "m", "bold": True, "caps": False, "italic": False, "mono": False, "name": ""}, base or {})
        found = []
        re = RegExp("\\b(" + Object.keys(NAMES).join("|") + ")\\b|(#[0-9a-f]{6}|#[0-9a-f]{3})\\b", "gi")
        let m
        while (m := re.exec(low)):
            found.push(m[2] if m[2] else NAMES[m[1]])
        if found.length:
            p.hasColor = True
            p.c1 = found[0]
            p.c2 = found[1] or base and base.c2 or None
            if found.length == 1 and base:
                p.c2 = base.c2
        def each_3([n, rx]):
            if rx.test(low):
                p.finish = n
        FINISH.forEach(each_3)
        def each_4([n, rx]):
            if rx.test(low):
                p.shape = n
        SHAPES.forEach(each_4)
        if regex(r"\b(thick|heavy|fat|bold border|wide border)\b", "").test(low):
            p.bw = 3
        elif regex(r"\b(thin|slim|hairline|delicate)\b", "").test(low):
            p.bw = 1
        if regex(r"\bdashed\b", "").test(low):
            p.border = "dashed"
        elif regex(r"\bdotted border\b", "").test(low):
            p.border = "dotted"
        elif regex(r"\bdouble( border)?\b", "").test(low):
            p.border = "double"
        elif regex(r"\b(no border|borderless|without (a )?border)\b", "").test(low):
            p.border = "none"
        if regex(r"\b(no shadow|without (a )?shadow|shadowless)\b", "").test(low):
            p.shadow = "none"
        elif regex(r"\b(big|large|deep|heavy|dramatic) shadow|floating|floaty\b", "").test(low):
            p.shadow = "big"
        elif regex(r"\bsoft shadow\b", "").test(low):
            p.shadow = "soft"
        if regex(r"\b(big|large|huge|bigger|larger)\b", "").test(low):
            p.size = "l"
        elif regex(r"\b(small|tiny|little|smaller|compact)\b", "").test(low):
            p.size = "s"
        if regex(r"\b(uppercase|caps|all caps|capital letters|shouty)\b", "").test(low):
            p.caps = True
        if regex(r"\bitalic\b", "").test(low):
            p.italic = True
        if regex(r"\b(mono|monospace|code font|typewriter)\b", "").test(low):
            p.mono = True
        if regex(r"\b(light weight|thin text|not bold|regular weight)\b", "").test(low):
            p.bold = False
        nm = regex("\\b(?:called|named|name it|call it)\\s+[\"']?([a-z0-9][a-z0-9 -]{0,22}?)[\"']?(?:\\s+(?:with|that|in|and|using|style)\\b|[.,!?]|$)", "i").exec(t)
        if nm:
            p.name = nm[1].trim().toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "")
        # tweaks on the last style
        if base:
            if regex(r"\b(rounder|more round\w*|pill)\b", "").test(low):
                p.shape = "pill"
            if regex(r"\b(squarer|less round\w*|sharper)\b", "").test(low):
                p.shape = "square"
            if regex(r"\b(bigger|larger)\b", "").test(low):
                p.size = "m" if p.size == "s" else "l"
            if regex(r"\bsmaller\b", "").test(low):
                p.size = "m" if p.size == "l" else "s"
            if regex(r"\bdarker\b", "").test(low):
                p.c1 = dark(p.c1, 0.22)
            if regex(r"\blighter|brighter|paler\b", "").test(low):
                p.c1 = light(p.c1, 0.22)
            if regex(r"\b(more glow|glowier|glowing)\b", "").test(low):
                p.finish = "neon"
            if regex(r"\bglossier|shinier\b", "").test(low):
                p.finish = "gel"
            if regex(r"\bflatter\b", "").test(low):
                p.finish = "flat"
            if regex(r"\b(add|with) (a )?border\b", "").test(low) and not p.border:
                p.bw = 2
            if regex(r"\bremove (the )?border\b", "").test(low):
                p.border = "none"
        return p
    def buildStyle(p):
        def find_s(s):
            return s[0] == p.shape
        c = p.c1
        c2 = p.c2 or light(c, 0.35)
        def D(k):
            return dark(c, k)
        def L(k):
            return light(c, k)
        radius = (SHAPES.find(find_s) or SHAPES[0])[2]
        pad = {"s": "1px 8px", "m": "2px 11px", "l": "4px 16px"}[p.size]
        fs = {"s": ".82em", "m": ".95em", "l": "1.2em"}[p.size]
        d = []
        bw = (p.bw or 2) + "px"
        bs = p.border if p.border and p.border != "none" else "solid"
        let bg
        color = ink(c)
        border = ""
        shadow = ""
        extra = []
        switch p.finish:
            case "flat":
                bg = c
                border = bs + " " + bw + " " + D(0.18)
                shadow = ""
                break
            case "outline":
                bg = "transparent"
                color = D(0.45) if lum(c) > 0.7 else c
                border = bs + " " + bw + " " + c
                break
            case "glass":
                bg = rgba(c, 0.22)
                color = D(0.5)
                border = bs + " 1px " + rgba(c, 0.6)
                shadow = "inset 0 1px 0 rgba(255,255,255,.5), 0 2px 8px " + rgba(c, 0.25)
                extra.push("backdrop-filter: blur(6px)")
                break
            case "neon":
                bg = "#0b0f17"
                color = L(0.55)
                border = bs + " " + bw + " " + c
                shadow = "0 0 8px " + c + ", inset 0 0 8px " + rgba(c, 0.45)
                extra.push("text-shadow: 0 0 6px " + c)
                break
            case "raised":
                bg = c
                border = bs + " 1px " + D(0.15)
                extra.push("border-bottom: 4px " + bs + " " + D(0.3))
                shadow = "0 2px 4px rgba(0,0,0,.25)"
                break
            case "sunken":
                bg = D(0.12)
                color = ink(D(0.12))
                border = bs + " 1px " + D(0.35)
                shadow = "inset 0 2px 5px rgba(0,0,0,.45), 0 1px 0 rgba(255,255,255,.25)"
                break
            case "striped":
                bg = "repeating-linear-gradient(135deg, " + c + " 0 8px, " + L(0.3) + " 8px 16px)"
                color = D(0.7) if lum(c) > 0.55 else "#ffffff"
                border = bs + " " + bw + " " + D(0.2)
                extra.push("text-shadow: 0 1px 2px rgba(0,0,0,.45)")
                break
            case "dotted":
                bg = "radial-gradient(circle, " + L(0.5) + " 1.6px, transparent 2.2px) 0 0 / 9px 9px, " + c
                border = bs + " " + bw + " " + D(0.2)
                break
            case "rainbow":
                bg = "linear-gradient(90deg, #ff5f6d, #ffc371, #f9f871, #7bed9f, #5aa9ff, #b388ff)"
                color = "#1a1a2e"
                border = bs + " " + bw + " rgba(255,255,255,.7)"
                shadow = "0 2px 6px rgba(0,0,0,.2)"
                break
            case "gradient":
                bg = "linear-gradient(90deg, " + c + ", " + c2 + ")"
                color = ink(mix(c, c2, 0.5))
                border = bs + " " + bw + " " + rgba("#ffffff", 0.5)
                shadow = "0 2px 6px rgba(0,0,0,.2)"
                break
            case "paper":
                bg = "#fffbe8"
                color = "#3b3326"
                border = (p.border or "dashed") + " " + bw + " " + c
                shadow = "1px 2px 0 rgba(0,0,0,.18)"
                break
            default:
                bg = "linear-gradient(180deg, " + L(0.42) + " 0%, " + c + " 52%, " + D(0.14) + " 100%)"
                border = bs + " " + bw + " " + D(0.22)
                shadow = "inset 0 1px 1px rgba(255,255,255,.75), 0 2px 5px rgba(0,0,0,.2)"
                extra.push("text-shadow: 0 1px 0 " + ("rgba(255,255,255,.45)" if lum(c) > 0.42 else "rgba(0,0,0,.35)"))
        if p.border == "none":
            border = "none"
        if p.shadow == "none":
            def keep_x_4(x):
                return regex(r"inset", "").test(x)
            shadow = shadow.split(regex(r",(?![^(]*\))", "")).filter(keep_x_4).join(",")
        elif p.shadow == "big":
            shadow = (shadow + ", " if shadow else "") + "0 10px 22px rgba(0,0,0,.32)"
        elif p.shadow == "soft":
            shadow = (shadow + ", " if shadow else "") + "0 6px 16px rgba(0,0,0,.14)"
        d.push("background: " + bg, "color: " + color)
        if border:
            d.push("border: " + border)
        d.push("border-radius: " + radius, "padding: " + pad, "font-size: " + fs, "font-weight: " + (800 if p.bold else 500))
        if shadow:
            d.push("box-shadow: " + shadow)
        def each_x_7(x):
            return d.push(x)
        extra.forEach(each_x_7)
        if p.caps:
            d.push("text-transform: uppercase", "letter-spacing: .06em")
        if p.italic:
            d.push("font-style: italic")
        if p.mono:
            d.push("font-family: ui-monospace, Menlo, Consolas, monospace")
        d.push("margin: 0 2px", "white-space: nowrap")
        return d
    def slugName(p):
        def find_k(k):
            return NAMES[k] == p.c1
        colorName = Object.keys(NAMES).find(find_k) or "custom" if p.hasColor else ""
        return p.name or (("glossy" if p.finish == "gel" else p.finish) + ("-" + colorName if colorName else "") + "-" + p.shape).replace(regex(r"[^a-z0-9-]", "g"), "")
    STYLE_RE = regex(r"^\s*(\/style\b|(?:please |can you |could you |help me |i want |i need |let's |lets )?(?:create|make|design|build|invent|generate|craft|come up with|give me|new)\b.{0,40}\b(?:keydown\s+)?(?:style|chip|badge|highlight(?:er)?|label|pill|tag style)\b)", "i")
    STYLE_TWEAK = regex(r"\b(bigger|larger|smaller|rounder|squarer|darker|lighter|brighter|more glow|glowier|glossier|flatter|add (a )?border|remove (the )?border|make it|change it|now (in|with|make)|another color|different color)\b", "i")
    lastStyle = None
    def style(text, opts):
        opts = opts or {}
        tweak = lastStyle and STYLE_TWEAK.test(text) and not STYLE_RE.test(text)
        body = text.replace(regex(r"^\s*\/style\s*", "i"), "")
        p = parseStyle(body, lastStyle if tweak else None)
        if not tweak and not regex(r"\S", "").test(body.replace(regex(r"\b(create|make|design|build|a|an|the|me|keydown|style|chip|badge)\b", "gi"), "")) and not opts.force:
            return {"ask": True}
        if opts.recolor or regex(r"\b(another|different) colou?r\b", "i").test(text):
            def find_index_k(k):
                return NAMES[k] == p.c1
            ks = Object.keys(NAMES)
            i = ks.findIndex(find_index_k)
            p.c1 = NAMES[ks[(i + 5 + rnd(5)) % ks.length]]
            p.hasColor = True
        lastStyle = p
        name = slugName(p)
        decls = buildStyle(p)
        def_ = "@style {!" + name + "} {/" + name + "} { " + decls.join("; ") + "; }"
        css = "." + name + " {\n  " + decls.join(";\n  ") + ";\n}"
        return {"name": name, "decls": decls, "def": def_, "css": css, "use": "{!" + name + "}Your words{/" + name + "}", "params": p}
    # =========================================================== 2. the code helper
    # each pattern: id, words that must appear (any group scores), title, lines per language, notes
    CODE = []
    def add(id, kw, title, note, js_, py, html):
        return CODE.push({"id": id, "kw": kw, "title": title, "note": note, "js": js_, "py": py, "html": html})
    add("debounce", ["debounce", "delay input", "wait until stops typing"], "Debounce a function", "It waits until calls stop for `ms` milliseconds, then runs once. Great for search boxes!", "function debounce(fn, ms = 300) {\n  let timer;\n  return (...args) => {\n    clearTimeout(timer);\n    timer = setTimeout(() => fn(...args), ms);\n  };\n}\n\nconst onType = debounce((text) => console.log(\"search:\", text), 400);")
    add("throttle", ["throttle", "rate limit", "at most once"], "Throttle a function", "It runs at most once every `ms` milliseconds, useful for scroll and resize events!", "function throttle(fn, ms = 200) {\n  let last = 0;\n  return (...args) => {\n    const now = Date.now();\n    if (now - last >= ms) { last = now; fn(...args); }\n  };\n}")
    add("fetchjson", ["fetch", "json", "api", "request", "http", "get data"], "Fetch JSON with error handling", "It checks `response.ok`, so a 404 does not slip through as data!", "async function getJson(url) {\n  const res = await fetch(url);\n  if (!res.ok) throw new Error(\"Request failed: \" + res.status);\n  return res.json();\n}\n\ngetJson(\"https://example.com/data.json\")\n  .then((data) => console.log(data))\n  .catch((err) => console.error(err));", "import json\nfrom urllib.request import urlopen\n\ndef get_json(url):\n    with urlopen(url) as res:\n        return json.load(res)\n\nprint(get_json(\"https://example.com/data.json\"))")
    add("sort", ["sort", "order", "arrange", "sorted"], "Sort a list of objects by a key", "It copies the array first, so the original stays untouched!", "const sortBy = (list, key, dir = 1) =>\n  [...list].sort((a, b) => (a[key] > b[key] ? 1 : a[key] < b[key] ? -1 : 0) * dir);\n\nconsole.log(sortBy([{ n: \"b\" }, { n: \"a\" }], \"n\"));", "def sort_by(items, key, reverse=False):\n    return sorted(items, key=lambda x: x[key], reverse=reverse)\n\nprint(sort_by([{\"n\": \"b\"}, {\"n\": \"a\"}], \"n\"))")
    add("dedupe", ["duplicate", "duplicates", "unique", "dedupe", "remove duplicates"], "Remove duplicates from a list", "A `Set` only keeps each value once!", "const unique = (list) => [...new Set(list)];\n\nconsole.log(unique([1, 2, 2, 3, 1])); // [1, 2, 3]", "def unique(items):\n    return list(dict.fromkeys(items))   # keeps the order\n\nprint(unique([1, 2, 2, 3, 1]))")
    add("fizzbuzz", ["fizzbuzz", "fizz buzz"], "FizzBuzz", "The classic warm-up!", "for (let i = 1; i <= 100; i++) {\n  let out = \"\";\n  if (i % 3 === 0) out += \"Fizz\";\n  if (i % 5 === 0) out += \"Buzz\";\n  console.log(out || i);\n}", "for i in range(1, 101):\n    out = \"\"\n    if i % 3 == 0: out += \"Fizz\"\n    if i % 5 == 0: out += \"Buzz\"\n    print(out or i)")
    add("reverse", ["reverse", "backwards"], "Reverse a string", "Split into characters, reverse them, join them back!", "const reverse = (s) => [...s].reverse().join(\"\");\n\nconsole.log(reverse(\"Humidnotes\")); // \"setondimuH\"", "def reverse(s):\n    return s[::-1]\n\nprint(reverse(\"Humidnotes\"))")
    add("palindrome", ["palindrome"], "Check for a palindrome", "It ignores case and anything that is not a letter or number!", "function isPalindrome(text) {\n  const s = text.toLowerCase().replace(/[^a-z0-9]/g, \"\");\n  return s === [...s].reverse().join(\"\");\n}\n\nconsole.log(isPalindrome(\"A man, a plan, a canal: Panama\")); // true", "def is_palindrome(text):\n    s = \"\".join(c.lower() for c in text if c.isalnum())\n    return s == s[::-1]\n\nprint(is_palindrome(\"A man, a plan, a canal: Panama\"))")
    add("factorial", ["factorial"], "Factorial", "A loop avoids deep recursion, so big numbers will not crash!", "function factorial(n) {\n  let result = 1n;                 // BigInt: no overflow\n  for (let i = 2n; i <= BigInt(n); i++) result *= i;\n  return result;\n}\n\nconsole.log(factorial(20).toString());", "def factorial(n):\n    result = 1\n    for i in range(2, n + 1):\n        result *= i\n    return result\n\nprint(factorial(20))")
    add("fibonacci", ["fibonacci", "fib"], "Fibonacci numbers", "It builds the list step by step, which is fast!", "function fibonacci(count) {\n  const out = [0, 1];\n  while (out.length < count) out.push(out.at(-1) + out.at(-2));\n  return out.slice(0, count);\n}\n\nconsole.log(fibonacci(10));", "def fibonacci(count):\n    out = [0, 1]\n    while len(out) < count:\n        out.append(out[-1] + out[-2])\n    return out[:count]\n\nprint(fibonacci(10))")
    add("prime", ["prime", "primes"], "Check for a prime number", "Only numbers up to the square root need checking!", "function isPrime(n) {\n  if (n < 2) return false;\n  for (let i = 2; i * i <= n; i++) if (n % i === 0) return false;\n  return true;\n}\n\nconsole.log([...Array(30).keys()].filter(isPrime));", "def is_prime(n):\n    if n < 2: return False\n    i = 2\n    while i * i <= n:\n        if n % i == 0: return False\n        i += 1\n    return True\n\nprint([n for n in range(30) if is_prime(n)])")
    add("binarysearch", ["binary search", "binarysearch"], "Binary search", "The list must already be sorted. Each step halves the search area!", "function binarySearch(list, target) {\n  let lo = 0, hi = list.length - 1;\n  while (lo <= hi) {\n    const mid = (lo + hi) >> 1;\n    if (list[mid] === target) return mid;\n    if (list[mid] < target) lo = mid + 1; else hi = mid - 1;\n  }\n  return -1;\n}", "def binary_search(items, target):\n    lo, hi = 0, len(items) - 1\n    while lo <= hi:\n        mid = (lo + hi) // 2\n        if items[mid] == target: return mid\n        if items[mid] < target: lo = mid + 1\n        else: hi = mid - 1\n    return -1")
    add("bubble", ["bubble sort", "bubblesort", "sorting algorithm", "quick sort", "quicksort"], "Quicksort", "A short recursive version: pick a pivot, split, repeat!", "function quicksort(list) {\n  if (list.length < 2) return list;\n  const [pivot, ...rest] = list;\n  return [\n    ...quicksort(rest.filter((x) => x < pivot)),\n    pivot,\n    ...quicksort(rest.filter((x) => x >= pivot)),\n  ];\n}", "def quicksort(items):\n    if len(items) < 2: return items\n    pivot, rest = items[0], items[1:]\n    return quicksort([x for x in rest if x < pivot]) + [pivot] + quicksort([x for x in rest if x >= pivot])")
    add("groupby", ["group by", "groupby", "group items", "group array"], "Group items by a key", "It builds an object whose keys are the group names!", "const groupBy = (list, key) =>\n  list.reduce((acc, item) => {\n    (acc[item[key]] ||= []).push(item);\n    return acc;\n  }, {});\n\nconsole.log(groupBy([{ t: \"a\" }, { t: \"b\" }, { t: \"a\" }], \"t\"));", "from collections import defaultdict\n\ndef group_by(items, key):\n    groups = defaultdict(list)\n    for item in items:\n        groups[item[key]].append(item)\n    return dict(groups)")
    add("chunk", ["chunk", "split array", "split list", "batches"], "Split a list into chunks", "Handy for pages and batches!", "const chunk = (list, size) =>\n  Array.from({ length: Math.ceil(list.length / size) }, (_, i) => list.slice(i * size, i * size + size));\n\nconsole.log(chunk([1, 2, 3, 4, 5], 2)); // [[1,2],[3,4],[5]]", "def chunk(items, size):\n    return [items[i:i + size] for i in range(0, len(items), size)]\n\nprint(chunk([1, 2, 3, 4, 5], 2))")
    add("flatten", ["flatten", "nested array", "nested list"], "Flatten a nested list", "`Infinity` flattens every level!", "const flat = (list) => list.flat(Infinity);\n\nconsole.log(flat([1, [2, [3, [4]]]])); // [1, 2, 3, 4]", "def flatten(items):\n    for x in items:\n        if isinstance(x, list): yield from flatten(x)\n        else: yield x\n\nprint(list(flatten([1, [2, [3, [4]]]])))")
    add("clone", ["deep clone", "deep copy", "clone object", "copy object"], "Deep copy an object", "`structuredClone` is built into modern browsers and Node!", "const copy = structuredClone({ a: 1, list: [1, 2, { b: 2 }] });", "import copy\n\noriginal = {\"a\": 1, \"list\": [1, 2, {\"b\": 2}]}\nclone = copy.deepcopy(original)")
    add("sleep", ["sleep", "wait", "pause", "delay"], "Wait for a moment (sleep)", "A promise that resolves after the delay, so you can `await` it!", "const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));\n\nasync function demo() {\n  console.log(\"one\");\n  await sleep(1000);\n  console.log(\"two, a second later\");\n}\ndemo();", "import time\n\nprint(\"one\")\ntime.sleep(1)\nprint(\"two, a second later\")")
    add("emailregex", ["email", "validate email", "regex email"], "Check an email address", "A sensible pattern, not a perfect one: the only real test is sending a message!", "const isEmail = (s) => /^[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}$/.test(s);\n\nconsole.log(isEmail(\"hello@example.com\")); // true", "import re\n\ndef is_email(s):\n    return re.fullmatch(r\"[^\\s@]+@[^\\s@]+\\.[^\\s@]{2,}\", s) is not None")
    add("capitalize", ["capitalize", "title case", "uppercase first"], "Capitalize words", "Each word gets a capital first letter!", "const titleCase = (s) => s.replace(/\\b\\w/g, (c) => c.toUpperCase());\n\nconsole.log(titleCase(\"keydown is fun\")); // \"Keydown Is Fun\"", "print(\"keydown is fun\".title())")
    add("wordcount", ["count words", "word count", "wordcount"], "Count words", "Split on whitespace and ignore empty pieces!", "const countWords = (s) => s.trim().split(/\\s+/).filter(Boolean).length;\n\nconsole.log(countWords(\"Notes are fun\")); // 3", "def count_words(s):\n    return len(s.split())\n\nprint(count_words(\"Notes are fun\"))")
    add("sum", ["sum", "total", "add up", "average", "mean"], "Sum and average of a list", "`reduce` folds the list into one number!", "const sum = (list) => list.reduce((a, b) => a + b, 0);\nconst average = (list) => sum(list) / list.length;\n\nconsole.log(sum([1, 2, 3]), average([1, 2, 3]));", "numbers = [1, 2, 3]\nprint(sum(numbers), sum(numbers) / len(numbers))")
    add("random", ["random number", "random integer", "dice", "random between"], "Random whole number in a range", "Both ends are included!", "const randomInt = (min, max) => Math.floor(Math.random() * (max - min + 1)) + min;\n\nconsole.log(randomInt(1, 6));", "import random\n\nprint(random.randint(1, 6))")
    add("class", ["class", "object oriented", "constructor"], "A small class", "A class bundles data and the functions that work on it!", "class Counter {\n  #count = 0;                 // private field\n  increment() { this.#count++; return this; }\n  get value() { return this.#count; }\n}\n\nconst c = new Counter().increment().increment();\nconsole.log(c.value); // 2", "class Counter:\n    def __init__(self):\n        self._count = 0\n\n    def increment(self):\n        self._count += 1\n        return self\n\n    @property\n    def value(self):\n        return self._count\n\nprint(Counter().increment().increment().value)")
    add("readfile", ["read file", "read a file", "open file", "write file", "save file"], "Read and write a text file", "This is for Node.js and Python, not the browser!", "import { readFile, writeFile } from \"node:fs/promises\";\n\nconst text = await readFile(\"notes.txt\", \"utf8\");\nawait writeFile(\"copy.txt\", text.toUpperCase());", "with open(\"notes.txt\", encoding=\"utf-8\") as f:\n    text = f.read()\n\nwith open(\"copy.txt\", \"w\", encoding=\"utf-8\") as f:\n    f.write(text.upper())")
    add("localstorage", ["localstorage", "local storage", "save in browser", "remember settings", "save data"], "Save and load in the browser", "It survives a page refresh. Wrap it in try/catch, because storage can be blocked!", "function save(key, value) {\n  try { localStorage.setItem(key, JSON.stringify(value)); } catch (e) { /* blocked or full */ }\n}\nfunction load(key, fallback) {\n  try { return JSON.parse(localStorage.getItem(key)) ?? fallback; } catch (e) { return fallback; }\n}\n\nsave(\"theme\", \"dark\");\nconsole.log(load(\"theme\", \"light\"));")
    add("clipboard", ["clipboard", "copy text", "copy to clipboard"], "Copy text to the clipboard", "It needs a click or key press, and a secure (https) page!", "async function copyText(text) {\n  try { await navigator.clipboard.writeText(text); return true; }\n  catch (e) { return false; }\n}")
    add("delegate", ["event delegation", "delegation", "click on dynamic", "many buttons"], "Event delegation", "One listener on the parent handles every child, even ones added later!", "document.querySelector(\"#list\").addEventListener(\"click\", (e) => {\n  const item = e.target.closest(\"li\");\n  if (item) console.log(\"clicked\", item.textContent);\n});")
    add("dateformat", ["format date", "date format", "format a date", "format time"], "Format a date", "`Intl` formats for any language without a library!", "const nice = new Intl.DateTimeFormat(\"en\", { dateStyle: \"long\", timeStyle: \"short\" }).format(new Date());\nconsole.log(nice); // December 13, 2026 at 2:30 PM", "from datetime import datetime\n\nprint(datetime.now().strftime(\"%B %d, %Y at %I:%M %p\"))")
    add("timer", ["countdown", "timer", "stopwatch"], "A countdown timer", "It stores the end time, so the countdown stays right even if the tab sleeps!", "function countdown(seconds, onTick, onDone) {\n  const end = Date.now() + seconds * 1000;\n  const id = setInterval(() => {\n    const left = Math.max(0, Math.ceil((end - Date.now()) / 1000));\n    onTick(left);\n    if (left === 0) { clearInterval(id); onDone(); }\n  }, 250);\n}\n\ncountdown(5, (s) => console.log(s), () => console.log(\"Done!\"));")
    # HTML / CSS pages (these can run right in the chat)
    add("counterbtn", ["counter", "click counter", "button counter", "count clicks"], "A click counter button", "A button that counts how many times you press it!", None, None, "<button id=\"b\" style=\"font:700 18px system-ui;padding:12px 22px;border-radius:12px;border:0;background:#3b82f6;color:#fff;cursor:pointer\">Clicked 0 times</button>\n<script>\n  let n = 0;\n  const b = document.getElementById(\"b\");\n  b.addEventListener(\"click\", () => { n++; b.textContent = \"Clicked \" + n + \" times\"; });\n</script>")
    add("center", ["center", "centre", "flexbox", "vertically"], "Center something (flexbox)", "Two lines of flexbox center anything, both ways!", None, None, "<style>\n  .box { display: grid; place-items: center; height: 160px; background: #e0f2fe; border-radius: 12px; font: 700 20px system-ui; }\n</style>\n<div class=\"box\">Centered!</div>")
    add("cardgrid", ["grid", "cards", "card layout", "responsive layout", "responsive grid"], "A responsive card grid", "The columns wrap on their own, with no media queries!", None, None, "<style>\n  .grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 12px; font-family: system-ui; }\n  .card { padding: 18px; border-radius: 12px; background: #f1f5f9; box-shadow: 0 2px 6px rgba(0,0,0,.1); }\n</style>\n<div class=\"grid\">\n  <div class=\"card\">One</div><div class=\"card\">Two</div><div class=\"card\">Three</div><div class=\"card\">Four</div>\n</div>")
    add("darkmode", ["dark mode", "darkmode", "theme toggle", "light and dark", "toggle theme"], "A dark mode toggle", "It flips a class and CSS variables do the rest!", None, None, "<style>\n  :root { --bg: #ffffff; --fg: #111827; }\n  .dark { --bg: #0b1215; --fg: #e5f2f6; }\n  body { background: var(--bg); color: var(--fg); font-family: system-ui; transition: .3s; padding: 20px; }\n</style>\n<button onclick=\"document.body.classList.toggle('dark')\">Toggle dark mode</button>\n<p>Hello there!</p>")
    add("modal", ["modal", "popup", "dialog"], "A popup dialog", "The built-in `<dialog>` element handles focus and the Escape key for you!", None, None, "<button onclick=\"d.showModal()\">Open</button>\n<dialog id=\"d\" style=\"border-radius:14px;border:0;padding:20px;font-family:system-ui\">\n  <p>Hello from a dialog!</p>\n  <button onclick=\"d.close()\">Close</button>\n</dialog>")
    add("tabs", ["tabs", "tab bar", "tabbed"], "Simple tabs", "Buttons show one panel and hide the others!", None, None, "<style>.on{font-weight:800;border-bottom:3px solid #3b82f6}button{border:0;background:none;padding:8px 14px;font:inherit;cursor:pointer}body{font-family:system-ui}</style>\n<div id=\"t\"><button class=\"on\" data-p=\"a\">One</button><button data-p=\"b\">Two</button></div>\n<p id=\"a\">Panel one</p><p id=\"b\" hidden>Panel two</p>\n<script>\n  document.getElementById(\"t\").addEventListener(\"click\", (e) => {\n    const id = e.target.dataset.p; if (!id) return;\n    for (const b of e.currentTarget.children) b.classList.toggle(\"on\", b === e.target);\n    for (const p of [\"a\", \"b\"]) document.getElementById(p).hidden = p !== id;\n  });\n</script>")
    add("todo", ["todo", "to do list", "to-do", "task list"], "A to-do list", "Type a task, press Enter, click a task to cross it out!", None, None, "<style>body{font-family:system-ui}li{cursor:pointer;padding:4px 0}.x{text-decoration:line-through;opacity:.5}</style>\n<input id=\"i\" placeholder=\"New task\" style=\"padding:8px;border-radius:8px;border:1px solid #cbd5e1\">\n<ul id=\"l\"></ul>\n<script>\n  i.addEventListener(\"keydown\", (e) => {\n    if (e.key !== \"Enter\" || !i.value.trim()) return;\n    const li = document.createElement(\"li\"); li.textContent = i.value.trim();\n    li.onclick = () => li.classList.toggle(\"x\"); l.append(li); i.value = \"\";\n  });\n</script>")
    add("formvalid", ["form validation", "validate form", "validate input", "required field"], "Form validation", "The browser checks for you. You only pick the message!", None, None, "<form onsubmit=\"event.preventDefault(); alert('Sent!')\" style=\"font-family:system-ui;display:grid;gap:8px;max-width:260px\">\n  <input type=\"email\" required placeholder=\"Email\">\n  <input type=\"password\" required minlength=\"8\" placeholder=\"Password (8+)\">\n  <button>Sign up</button>\n</form>")
    add("animate", ["animation", "animate", "bounce", "keyframes", "pulse"], "A CSS animation", "`@keyframes` describes the motion, `animation` plays it!", None, None, "<style>\n  .dot { width: 40px; height: 40px; border-radius: 50%; background: #06b6d4; margin: 30px; animation: bounce .8s ease-in-out infinite alternate; }\n  @keyframes bounce { to { transform: translateY(-24px); background: #f97316; } }\n</style>\n<div class=\"dot\"></div>")
    add("loops", ["for loop", "loop", "loops", "while loop", "repeat", "iterate"], "Loops (for, while, over a list)", "Three loops you will use every day!", "// count to 5\nfor (let i = 1; i <= 5; i++) console.log(i);\n\n// over a list\nfor (const fruit of [\"apple\", \"pear\"]) console.log(fruit);\n\n// until something is true\nlet n = 3;\nwhile (n > 0) { console.log(n); n--; }", "# count to 5\nfor i in range(1, 6):\n    print(i)\n\n# over a list\nfor fruit in [\"apple\", \"pear\"]:\n    print(fruit)\n\n# until something is true\nn = 3\nwhile n > 0:\n    print(n)\n    n -= 1")
    add("mapfilter", ["map", "filter", "reduce", "map filter", "transform list", "filter list", "filter array"], "Map, filter and reduce", "Three tools that replace most loops!", "const nums = [1, 2, 3, 4, 5];\nconst doubled = nums.map((n) => n * 2);          // [2, 4, 6, 8, 10]\nconst evens = nums.filter((n) => n % 2 === 0);   // [2, 4]\nconst total = nums.reduce((a, b) => a + b, 0);   // 15", "nums = [1, 2, 3, 4, 5]\ndoubled = [n * 2 for n in nums]\nevens = [n for n in nums if n % 2 == 0]\ntotal = sum(nums)")
    add("trycatch", ["try catch", "error handling", "handle errors", "exception", "exceptions"], "Handle errors (try / catch)", "Catch what can fail, and always clean up in `finally`!", "try {\n  const data = JSON.parse(text);\n  console.log(data);\n} catch (err) {\n  console.error(\"Bad JSON:\", err.message);\n} finally {\n  console.log(\"always runs\");\n}", "import json\n\ntry:\n    data = json.loads(text)\n    print(data)\nexcept json.JSONDecodeError as err:\n    print(\"Bad JSON:\", err)\nfinally:\n    print(\"always runs\")")
    add("hello", ["hello world", "first program", "print hello"], "Hello, world", "Where everybody starts!", "console.log(\"Hello, world!\");", "print(\"Hello, world!\")", "<h1 style=\"font-family:system-ui\">Hello, world!</h1>")
    add("asyncawait", ["async await", "asynchronous", "promise", "promises", "async"], "Async / await with several requests", "`Promise.all` runs them at the same time!", "async function loadAll(urls) {\n  const responses = await Promise.all(urls.map((u) => fetch(u)));\n  return Promise.all(responses.map((r) => r.json()));\n}")
    add("sqlselect", ["sql", "select query", "database query"], "A SQL query with join and group", "Count orders per customer, biggest first!", "-- (SQL)\nSELECT c.name, COUNT(o.id) AS orders, SUM(o.total) AS spent\nFROM customers c\nJOIN orders o ON o.customer_id = c.id\nGROUP BY c.id\nORDER BY spent DESC\nLIMIT 10;")
    def codeMatch(text):
        low = " " + text.toLowerCase().replace(regex(r"[^a-z0-9+#' -]+", "g"), " ").replace(regex(r"\s+", "g"), " ") + " "
        best = None
        bs = 0
        def each_c(c):
            s = 0
            def each_k_2(k):
                if low.indexOf(" " + k + " ") >= 0 or low.indexOf(" " + k + "s ") >= 0:
                    s += 3 if k.indexOf(" ") > 0 else 2
                elif k.length > 5 and low.indexOf(" " + k.slice(0, -1)) >= 0:
                    s += 1
            c.kw.forEach(each_k_2)
            if s > bs:
                bs = s
                best = c
        CODE.forEach(each_c)
        return best if bs >= 2 else None
    CODE_RE = regex(r"(?:\b(javascript|python|js|html|css|sql|typescript)\b.{0,60}\b(write|make|create|show|give|how|example|build)\b|\b(write|make|create|show|give|how|build)\b.{0,60}\b(javascript|python|js|html|css|sql|typescript)\b|\b(code|coding|function|script|snippet|program|algorithm|regex|javascript|js|python|html|css|sql|programming|class|method|loop|array|button|webpage|web page|layout|animation|dark mode)\b.{0,60}\b(write|make|create|show|give|how|example|need|want|build)\b|\b(write|make|create|show|give|build|code)\b.{0,50}\b(function|code|script|snippet|program|algorithm|regex|html|css|javascript|python|loop|array|counter|timer|modal|tabs|todo|to-?do|grid|layout|animation|form)\b|\bhow (do|can|to|would) (i|you|we)?\s*\w*\s*(in|with|using)?\s*(javascript|python|js|html|css)\b|^\s*\/code\b|\b(debounce|throttle|fizz ?buzz|palindrome|fibonacci|quick ?sort|binary search|deep (clone|copy)|event delegation)\b)", "i")
    lastCode = None
    def langOf(text, fallback):
        l = text.toLowerCase()
        if regex(r"\b(python|py)\b", "").test(l):
            return "py"
        if regex(r"\b(javascript|js|node|typescript|ts)\b", "").test(l):
            return "js"
        if regex(r"\b(html|css|webpage|web page)\b", "").test(l):
            return "html"
        return fallback or None
    def code(text):
        again = lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)( too| please| instead)?\s*[?!.]*$", "i").test(text)
        c = lastCode.c if again else codeMatch(text)
        if not c:
            return None
        lang = langOf(text, None if again else None) or ("js" if c.js else ("py" if c.py else "html"))
        if not c[lang]:
            alt = "js" if c.js else ("py" if c.py else "html")
            lang = alt
        src = c[lang]
        nm = regex(r"\b(?:called|named|name it)\s+([a-zA-Z_]\w*)", "").exec(text)
        fn = regex(r"function\s+([A-Za-z_]\w*)|def\s+([A-Za-z_]\w*)|const\s+([A-Za-z_]\w*)\s*=", "").exec(src)
        if nm and fn:
            old = fn[1] or fn[2] or fn[3]
            src = src.split(RegExp("\\b" + old + "\\b", "g")).join(nm[1])
        other = (regex(r"(?:^|[\s(])(c\+\+|c#|java|rust|golang|php|ruby|swift|kotlin|typescript|perl|lua)(?=$|[\s?!.,)])", "i").exec(text) or [])[1] or ""
        lastCode = {"c": c, "lang": lang}
        def keep_l_3(l):
            return c[l] and l != lang
        langs = ["js", "py", "html"].filter(keep_l_3)
        return {"id": c.id, "title": c.title, "note": c.note, "lang": lang, "src": src, "langs": langs, "other": other}
    # =========================================================== 3. chat with memory
    JOKES = ["Why do programmers prefer dark mode? Because light attracts bugs!", "There are 10 kinds of people: those who understand binary and those who do not!", "A SQL query walks into a bar, sees two tables and asks: \"Can I join you?\"", "Why did the developer go broke? He used up all his cache!", "I would tell you a UDP joke, but you might not get it!", "How many programmers does it take to change a light bulb? None, that is a hardware problem!", "Why was the JavaScript developer sad? He did not know how to null his feelings!", "What is a bear's favorite editor? Vim, because it has such a deep growl curve!", "I asked my notes app for a joke. It said: \"Untitled\"!", "Why do Keydown chips never get lonely? They always come in a bubble!", "A programmer's partner says: \"Go to the store and get a loaf of bread. If they have eggs, get a dozen.\" He came home with 12 loaves!", "Why did the array break up with the loop? It felt like they were going in circles!", "Debugging: being the detective in a crime movie where you are also the murderer!", "Why did the function stay calm? It always returned!", "What did the CSS say to the HTML? \"Looking good today!\""]
    RIDDLES = [["What has keys but cannot open locks?", "A keyboard!"], ["What gets bigger the more you take away from it?", "A hole!"], ["What can you catch but not throw?", "A cold!"], ["I speak without a mouth and hear without ears. What am I?", "An echo!"], ["What has a head and a tail but no body?", "A coin!"], ["The more you have of me, the less you see. What am I?", "Darkness!"], ["What goes up but never comes down?", "Your age!"], ["What has many teeth but cannot bite?", "A comb!"]]
    QUOTES = ["Small steps, taken every day, build the tallest towers!", "A first draft only has to exist, you can make it good afterwards!", "Done is a wonderful feature!", "Every expert once wrote a terrible first note!", "Take a breath, drink some water, then write the next sentence!", "You do not need to see the whole staircase, just the next step!", "Curiosity is the best tool in the toolbox!"]
    PICKS = {"color": ["cyan", "sunset orange", "forest green", "a deep ocean blue"], "food": ["honey, naturally!", "berries and a very large salmon!"], "language": ["JavaScript, because it runs everywhere a chip does!", "Python, because it reads like a friendly note!"]}
    lastJoke = -1
    riddle = None
    lastChat = None
    CHAT_RE = {"name": regex(r"\b(?:my name is|call me|i am called|people call me)\s+([a-z][a-z' -]{0,20})", "i"), "whoami": regex(r"^\s*(what(?:'s| is) my name|who am i|do you know my name|do you remember my name)\b", "i"), "remember": regex(r"^\s*(?:please )?(?:remember|keep in mind|don't forget|dont forget)(?: that)?\s+(.{3,160})$", "i"), "recall": regex(r"\b(what do you remember|what did i (?:tell|say to) you|what have i told you|list my notes about me|what do you know about me)\b", "i"), "forget": regex(r"\b(forget (?:everything|all|what i said|my name)|clear (?:your )?memory|delete (?:your )?memory)\b", "i"), "joke": regex(r"\b(joke|jokes|make me laugh|something funny)\b", "i"), "riddle": regex(r"\b(riddle|brain ?teaser|puzzle me)\b", "i"), "giveup": regex(r"^\s*(i give up|answer|what'?s the answer|tell me the answer|what is it|idk|no idea)\b", "i"), "coin": regex(r"\b(flip|toss) (a |the )?coin\b|\bheads or tails\b", "i"), "dice": regex(r"\b(roll|throw) (a |the |some )?(die|dice|d(\d+))\b", "i"), "random": regex(r"\brandom number( between (\d+) and (\d+))?\b", "i"), "choose": regex(r"^\s*(?:pick|choose|decide|help me choose)(?: between| from)?[:\s]+(.+\bor\b.+)$", "i"), "quote": regex(r"\b(motivate me|inspire me|inspiration|cheer me up|encourage me|motivation|(?:an? )?(?:inspirational|motivational) quote|quote of the day)\b", "i"), "feel": regex(r"\b(?:i am|i'm|im|feeling|i feel)\s+(?:so |really |very |a bit |kinda |super )?(bored|sad|tired|stressed|anxious|happy|excited|lonely|angry|sleepy|nervous|proud|overwhelmed)\b", "i"), "fav": regex(r"\b(?:what(?:'s| is) your|your) (?:favou?rite|fav) (color|colour|food|language|animal|style|chip|number|season)\b", "i"), "can": regex(r"\b(what can you do|what do you do|what are you good at|your skills|what are your abilities|can you code|can you program|can you chat|can you make styles|what can i ask)\b", "i"), "how": regex(r"\b(how do you work|how (?:are|were) you (?:made|built|trained)|are you (?:an? )?(?:ai|llm|chatgpt|neural|language model|real)|what (?:model|are you built on)|are you smart|are you alive|do you have feelings|can you learn)\b", "i")}
    AGAIN = {"joke": "tell me a joke", "riddle": "give me a riddle", "coin": "flip a coin", "dice": "roll a die", "quote": "inspire me"}
    def chat(text):
        t = text.trim()
        let m
        if lastChat and AGAIN[lastChat] and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b[\s!?.]*$", "i").test(t):
            t = AGAIN[lastChat]
        if (m := CHAT_RE.name.exec(t)) and not regex(r"\b(is|are)\b.*\?", "").test(t):
            def replace_c_2(c):
                return c.toUpperCase()
            const n = m[1].trim().replace(regex(r"\b(and|but|i|so)\b.*$", "i"), "").trim().replace(regex(r"\b\w", "g"), replace_c_2)
            if n:
                mem.set("name", n)
                return {"md": "Nice to meet you, ++C}" + n + "++! I will remember your name on this device. You can ask me \"what is my name?\" any time!", "actions": [{"kind": "ask", "label": "What can you do?", "icon": "help", "text": "What can you do?"}]}
        if CHAT_RE.whoami.test(t):
            const n = mem.get("name", "")
            return {"md": "You are ++C}" + n + "++, of course! I remembered it!" if n else "I do not know yet! Tell me with \"my name is ...\" and I will remember!", "actions": []}
        if CHAT_RE.forget.test(t):
            mem.set("name", "")
            mem.set("notes", [])
            return {"md": "Done, I forgot everything you told me! Fresh start!", "actions": []}
        if (m := CHAT_RE.remember.exec(t)) and not regex(r"^(that|how|what|why|to)\b", "i").test(m[1]) or (m := CHAT_RE.remember.exec(t)):
            const notes = mem.get("notes", [])
            notes.push(m[1].replace(regex(r"[.!?]+$", ""), ""))
            mem.set("notes", notes.slice(-30))
            return {"md": "Got it, I will remember that #C#" + m[1].replace(regex(r"[#`]", "g"), "").replace(regex(r"[.!?]+$", ""), "") + "#! Ask \"what do you remember?\" whenever you like!", "actions": []}
        if CHAT_RE.recall.test(t):
            const n = mem.get("name", "")
            const notes = mem.get("notes", [])
            if not n and not notes.length:
                return {"md": "I do not know anything about you yet! Tell me your name (\"my name is ...\") or say \"remember that ...\" and I will keep it on this device!", "actions": []}
            def map_x_9(x):
                return "- " + x
            return {"md": "Here is what I remember" + (" about ++C}" + n + "++" if n else "") + ":\n\n" + (notes.map(map_x_9).join("\n") if notes.length else "- nothing else yet") + "\n\n-# Only stored on this device. Say \"forget everything\" to clear it!", "actions": [{"kind": "ask", "label": "Forget everything", "icon": "trash", "text": "Forget everything"}]}
        if riddle and CHAT_RE.giveup.test(t):
            const a = riddle[1]
            riddle = None
            return {"md": "The answer is ++Y##" + a.replace(regex(r"!$", ""), "") + "++! Did you get it?", "actions": [{"kind": "ask", "label": "Another riddle", "icon": "sparkle", "text": "Give me a riddle"}]}
        if CHAT_RE.riddle.test(t) or lastChat == "riddle" and regex(r"^\s*(another|again|one more|more|next)\b", "i").test(t):
            riddle = RIDDLES[rnd(RIDDLES.length)]
            lastChat = "riddle"
            return {"md": "Riddle time! #C#" + riddle[0] + "#", "actions": [{"kind": "ask", "label": "I give up", "icon": "help", "text": "I give up"}, {"kind": "ask", "label": "Another riddle", "icon": "sparkle", "text": "Give me a riddle"}]}
        if CHAT_RE.joke.test(t) or lastChat == "joke" and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b", "i").test(t):
            let i
            do:
                i = rnd(JOKES.length)
            while i == lastJoke and JOKES.length > 1
            lastJoke = i
            lastChat = "joke"
            return {"md": JOKES[i], "actions": [{"kind": "ask", "label": "Another joke", "icon": "sparkle", "text": "Another joke"}, {"kind": "ask", "label": "A riddle", "icon": "help", "text": "Give me a riddle"}]}
        if CHAT_RE.coin.test(t):
            lastChat = "coin"
            return {"md": "I flipped it... ++Y##" + ("Heads" if Math.random() < 0.5 else "Tails") + "++!", "actions": [{"kind": "ask", "label": "Flip again", "icon": "sparkle", "text": "Flip a coin"}]}
        if (m := CHAT_RE.dice.exec(t)):
            const n = Math.min(1000, +m[4]) if m[4] else 6
            lastChat = "dice"
            return {"md": "I rolled a d" + n + "... ++Y##" + (1 + rnd(n)) + "++!", "actions": [{"kind": "ask", "label": "Roll again", "icon": "sparkle", "text": "Roll a die"}]}
        if (m := CHAT_RE.random.exec(t)):
            const a = +m[2] if m[2] else 1
            b = +m[3] if m[3] else 100
            lo = Math.min(a, b)
            hi = Math.max(a, b)
            return {"md": "Your random number is ++Y##" + (lo + rnd(hi - lo + 1)) + "++ (from " + lo + " to " + hi + ")!", "actions": []}
        if (m := CHAT_RE.choose.exec(t)):
            def map_x_10(x):
                return x.replace(regex(r"[?!.]+$", ""), "").trim()
            opts = m[1].split(regex(r"\s*(?:,|\bor\b)\s*", "i")).map(map_x_10).filter(Boolean)
            if opts.length > 1:
                return {"md": "I pick ++Y##" + opts[rnd(opts.length)] + "++! Trust the bear!", "actions": [{"kind": "ask", "label": "Pick again", "icon": "sparkle", "text": t}]}
        if CHAT_RE.quote.test(t):
            lastChat = "quote"
            return {"md": "#C#" + QUOTES[rnd(QUOTES.length)] + "#", "actions": [{"kind": "ask", "label": "Another one", "icon": "sparkle", "text": "Inspire me"}]}
        if (m := CHAT_RE.feel.exec(t)):
            f = m[1].toLowerCase()
            who = mem.get("name", "")
            nm = ", " + who if who else ""
            R = {"bored": ["Bored" + nm + "? Let us fix that! I can tell you a joke, give you a riddle, or you can invent a brand new Keydown style with me!", ["Tell me a joke", "Give me a riddle", "Create a neon pink pill style"]], "sad": ["I am sorry you feel sad" + nm + ". I am only a small bear program, but I am here! Maybe a tiny win helps: write one sentence in a note, or hear something kind?", ["Inspire me", "Tell me a joke"]], "tired": ["Tired" + nm + "? Rest is productive too! If you must write, I can draft a document for you so you only have to edit it!", ["Write a to-do list", "Inspire me"]], "stressed": ["Take one slow breath" + nm + ". Then let us shrink the problem: write down the three things on your mind and I will help you order them!", ["Write a checklist", "Inspire me"]], "anxious": ["That sounds hard" + nm + ". One thing at a time: want me to turn what is on your mind into a small checklist?", ["Write a checklist"]], "happy": ["That is wonderful" + nm + "! Let us use the good mood: shall we make something fun, like a new style?", ["Create a rainbow pill style", "Tell me a joke"]], "excited": ["Ooh, I love that energy" + nm + "! What are we making?", ["Create a glossy gold style", "Write a project plan"]], "lonely": ["You are not alone" + nm + ", I am right here! I am a small program, but I enjoy the company. Want to chat, or play a riddle?", ["Give me a riddle", "Tell me a joke"]], "angry": ["That sounds frustrating" + nm + ". Let it out, then try this: write what annoyed you in a note, and delete it afterwards!", ["Inspire me"]], "sleepy": ["Sleepy" + nm + "? A short walk and a glass of water work wonders!", ["Inspire me"]], "nervous": ["Nerves mean it matters" + nm + "! Do you want help preparing? I can write a checklist or a plan!", ["Write a checklist"]], "proud": ["You should be proud" + nm + "! Tell me what you did!", []], "overwhelmed": ["Overwhelmed" + nm + "? Let us make the pile smaller: I can turn it into a checklist or a plan with small steps!", ["Write a checklist", "Write a plan"]]}
            r = R[f]
            def map_x_11(x):
                return {"kind": "ask", "label": x, "icon": "sparkle", "text": x}
            return {"md": r[0], "actions": r[1].map(map_x_11)}
        if (m := CHAT_RE.fav.exec(t)):
            w = m[1].toLowerCase().replace("colour", "color")
            L = {"color": "My favorite color is ++C}cyan++, obviously! It is the color of my fur-trimmed scarf!", "food": "Salmon and honey, in that order! What is yours?", "language": "I like JavaScript, because it runs right in the chat, and Python, because it reads like a friendly note!", "animal": "Bears, naturally! Second place goes to otters!", "style": "The Gel Bubble chip `#C#text#`! It is where I started, and it looks great on every page!", "chip": "Gel Bubble! #C#Bubble# is a classic!", "number": "Seven! It always feels lucky!", "season": "Autumn! Cozy notes, warm drinks and falling leaves!"}
            return {"md": L[w] or "I do not have a favorite there yet!", "actions": []}
        if CHAT_RE.can.test(t):
            return {"md": "Here is what I can do:\n\n- ++C}Write documents++: plans, notes, letters, guides and 40+ more kinds\n- ++C}Make Keydown styles++: describe one (\"a glossy red pill\") and I build a real `@style` for you with a live preview\n- ++C}Write code++: JavaScript, Python, HTML and CSS from a shelf of patterns I know well, some you can run right here\n- ++C}Answer questions++ about Keydown and the Radii Office apps, plus a checked shelf of facts\n- ++C}Summarize++ your page or a pasted text\n- ++C}Chat++: jokes, riddles, dice, quotes, and I remember your name if you tell me\n\n-# I am a small program, not a giant neural network: when I do not know something I say so instead of guessing!", "actions": [{"kind": "ask", "label": "Make me a style", "icon": "sparkle", "text": "Create a glossy red pill style"}, {"kind": "ask", "label": "Write some code", "icon": "file", "text": "Write a debounce function"}, {"kind": "ask", "label": "Tell me a joke", "icon": "sparkle", "text": "Tell me a joke"}]}
        if CHAT_RE.how.test(t):
            return {"md": "Good question, and I will be honest! I am a ++Y##small program++, not a giant AI model. I have three tiny trained helpers (one picks the kind of document you want, one searches my facts, one searches the docs), plus rules and shelves of patterns that people wrote for me. I cannot learn from our chat, I only remember a name and notes if you ask me to, on this device. That is why I never make facts up!", "actions": [{"kind": "ask", "label": "What can you do?", "icon": "help", "text": "What can you do?"}]}
        return None
    # =========================================================== router
    def intent(text):
        t = String(text or "").trim()
        if not t:
            return None
        # the built-in newer styles are answered from the shelf, not designed from scratch
        if regex(r"\b(bingo|liquid pool|dual.?edge|lens chips?|game chips?|sea.?glass|gel cling|milky|milk gel|lacquer|papercut|prism capsule|jelly bubble)\b", "i").test(t) and not regex(r"\b(called|custom|my own|own style)\b", "i").test(t):
            return None
        asking = regex(r"^\s*(how|what|where|why|which|who|does|is|are|do|can i|could i|should i)\b", "i").test(t) and not regex(r"\b(new|custom|my own|own style)\b", "i").test(t)
        docWord = regex(r"\b(document|essay|letter|report|plan|readme|article|blog|guide|notes|summary|proposal|resume|email|newsletter)\b", "i").test(t) and not regex(r"\b(function|script|snippet|program|algorithm|regex|code)\b", "i").test(t)
        kdTalk = docWord or regex(r"\b(keydown|gel|highlighter|syntax|chip styles?)\b", "i").test(t) and not regex(r"\b(css|javascript|python|html|js)\b", "i").test(t)
        if regex(r"^\/style\b", "i").test(t) or STYLE_RE.test(t) and not asking or lastStyle and STYLE_TWEAK.test(t) and t.split(regex(r"\s+", "")).length < 9 and regex(r"\b(it|style|chip|pill|that|this|color|border|glow|shadow)\b", "i").test(t) and not CODE_RE.test(t):
            return "style"
        if regex(r"^\/code\b", "i").test(t) or CODE_RE.test(t) and not kdTalk or not kdTalk and codeMatch(t) and regex(r"\b(write|make|create|show|give|build|how|example|code)\b", "i").test(t) or lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)( too| please| instead)?\s*[?!.]*$", "i").test(t):
            if codeMatch(t) or lastCode and regex(r"^\s*(now |and |also |what about |show it |do it |same |write it |try it )?(in |with |using |as )?(python|py|javascript|js|html)", "i").test(t):
                return "code"
            return "code" if regex(r"\b(function|code|script|snippet|program|algorithm|regex|loop|javascript|python|js|html|css|sql|array|class)\b", "i").test(t) else None
        forin k in CHAT_RE:
            if CHAT_RE[k].test(t):
                if k == "name" and regex(r"\?\s*$", "").test(t):
                    continue
                if k == "riddle" and regex(r"\bpuzzle\b", "").test(t) and regex(r"\b(jigsaw|sudoku|crossword)\b", "").test(t):
                    continue
                return "chat"
        if lastChat and regex(r"^\s*(another|again|one more|more|next|haha|lol)\b[\s!?.]*$", "i").test(t):
            return "chat"
        return None
    def codeTitles():
        def map_c_6(c):
            return c.title
        return CODE.map(map_c_6)
    def add_pattern(o):
        return CODE.push(o)
    def code_count():
        return CODE.length
    def remember_2():
        return {"name": mem.get("name", ""), "notes": mem.get("notes", [])}
    root.LibSkills = {"shelf": CODE, "addPattern": add_pattern, "codeTitles": codeTitles, "intent": intent, "style": style, "code": code, "chat": chat, "parseStyle": parseStyle, "buildStyle": buildStyle, "codeCount": code_count, "remember": remember_2}
fn_root_o5if_3(window if typeof(window) != "undefined" else globalThis)
# My Cheatsheet (Uncopyright /c): your favorite Keydown styles, kept in one notebook for every Radii app.
# The notebook lives in the storage of radii-office.com. Apps on their own address (Phosphor, Flowbin Cloud...) reach it
# through the small hidden page lib/sheet.html, which runs this same file. Nothing is sent to a server.
def fn_root_o5if_4(root):
    use strict
    KEY = "radii_lib_cheatsheet"
    HOME = "https://radii-office.com"
    MAX = 500
    APPS = regex(r"^https:\/\/(www\.|phosphor\.|flowbin\.|onehub\.|tiv\.|pally\.)?radii-office\.com$", "")
    def cut(s, n):
        return String("" if s == None else s).slice(0, n)
    def read():
        try:
            v = JSON.parse(localStorage.getItem(KEY) or "[]")
            return v if Array.isArray(v) else []
        except Exception as e:
            return []
    def write(l):
        localStorage.setItem(KEY, JSON.stringify(l))
        return l
    # one change to the notebook, always applied to the newest copy of it
    def apply(op):
        list = read()
        o = op or {}
        if o.do == "add":
            code = cut(o.item and o.item.code, 2000).trim()
            if not code:
                return list
            def any_x(x):
                return x.code == code
            if not list.some(any_x):
                list.unshift({"id": Date.now().toString(36) + Math.random().toString(36).slice(2, 6), "code": code, "name": cut(o.item.name, 80), "note": cut(o.item.note, 300), "added": Date.now()})
                list = write(list.slice(0, MAX))
        elif o.do == "remove":
            def keep_x_5(x):
                return x.id != o.id and x.code != o.id
            list = write(list.filter(keep_x_5))
        elif o.do == "update":
            def each_x_8(x):
                if x.id == o.id:
                    if o.name != None:
                        x.name = cut(o.name, 80)
                    if o.note != None:
                        x.note = cut(o.note, 300)
            list.forEach(each_x_8)
            write(list)
        return list
    # ---------- the hidden page's side ----------
    if root.__LIBSHEET_HOME:
        parent = ""
        def on_message(e):
            d = e.data
            if not APPS.test(e.origin) or e.source != root.parent or not d or d.libsheet != 1:
                return
            parent = e.origin
            list = None
            error = ""
            try:
                list = apply(d.op)
            except Exception as x:
                error = "Could not save: the storage is full or switched off!"
            e.source.postMessage({"libsheet": 1, "id": d.id, "list": list, "error": error}, e.origin)
        addEventListener("message", on_message)
        def on_storage(e):
            if e.key == KEY and parent:
                root.parent.postMessage({"libsheet": 1, "changed": read()}, parent)
        addEventListener("storage", on_storage)
        if root.parent != root:
            root.parent.postMessage({"libsheet": 1, "ready": True}, "*")
        return
    # ---------- the app's side ----------
    remote = location.origin != HOME and APPS.test(location.origin)
    subs = Set()
    def tell(l):
        def each_f_2(f):
            try:
                f(l)
            except Exception as e:
                # a closed view
                pass
        return subs.forEach(each_f_2)
    frame = None
    ready = None
    seq = 0
    waiting = Map()
    def connect():
        if ready:
            return ready
        def fn_ok(ok, no):
            frame = document.createElement("iframe")
            frame.src = HOME + "/lib/sheet"
            frame.title = "My Cheatsheet storage"
            frame.setAttribute("aria-hidden", "true")
            frame.tabIndex = -1
            frame.style.cssText = "position:absolute;width:0;height:0;border:0;visibility:hidden"
            def later_3():
                frame.remove()
                ready = None
                no(Error("I could not reach your notebook just now. Check your connection and try again!"))
            timer = setTimeout(later_3, 8000)
            def on_message_2(e):
                d = e.data
                if e.origin != HOME or e.source != frame.contentWindow or not d or d.libsheet != 1:
                    return
                if d.ready:
                    clearTimeout(timer)
                    ok()
                elif d.changed:
                    tell(d.changed)
                elif waiting.has(d.id):
                    w = waiting.get(d.id)
                    waiting.delete(d.id)
                    if d.error:
                        w.no(Error(d.error))
                    else:
                        w.ok(d.list)
            addEventListener("message", on_message_2)
            document.body.appendChild(frame)
        ready = Promise(fn_ok)
        return ready
    async def run(op):
        if not remote:
            const l = apply(op)
            if op and op.do:
                tell(l)
            return l
        await connect()
        id = (++seq)
        def fn_ok_2(ok, no):
            waiting.set(id, {"ok": ok, "no": no})
            frame.contentWindow.postMessage({"libsheet": 1, "id": id, "op": op}, HOME)
            def later_4():
                if waiting.delete(id):
                    no(Error("Your notebook did not answer. Try again!"))
            setTimeout(later_4, 8000)
        const l = await Promise(fn_ok_2)
        if op and op.do:
            tell(l)
        return l
    if not remote:
        def on_storage_2(e):
            if e.key == KEY:
                tell(read())
        addEventListener("storage", on_storage_2)
    def list_2():
        return run(None)
    def add_2(item):
        return run({"do": "add", "item": item})
    def remove_2(id):
        return run({"do": "remove", "id": id})
    def update_2(id, patch):
        return run(Object.assign({"do": "update", "id": id}, patch))
    def watch_2(f):
        subs.add(f)
        def fn_5():
            return subs.delete(f)
        return fn_5
    root.LibSheet = {"list": list_2, "add": add_2, "remove": remove_2, "update": update_2, "watch": watch_2}
fn_root_o5if_4(window if typeof(window) != "undefined" else globalThis)
# Flowbin Keydown chip catalog (Unlicense / CC0): [style name, category, one code per color variation]. Made by scripts/build_flowbin_kdcatalog.mjs from Keydown.guide().
window.FBKDCAT = [["Gel Highlights", "Annotate pens", ["#R#text##", "#O#text##", "#GL#text##", "#Y#text##", "#L#text##", "#G#text##", "#TU#text##", "#T#text##", "#C#text##", "#B#text##", "#PR#text##", "#PK#text##", "#SL#text##"]], ["Gel Underlines", "Annotate pens", ["#R#text#_", "#O#text#_", "#GL#text#_", "#Y#text#_", "#L#text#_", "#G#text#_", "#TU#text#_", "#T#text#_", "#C#text#_", "#B#text#_", "#PR#text#_", "#PK#text#_", "#SL#text#_"]], ["Gel Strikes", "Annotate pens", ["#R#text#~", "#O#text#~", "#GL#text#~", "#Y#text#~", "#L#text#~", "#G#text#~", "#TU#text#~", "#T#text#~", "#C#text#~", "#B#text#~", "#PR#text#~", "#PK#text#~", "#SL#text#~"]], ["Gel Boxes", "Annotate pens", ["#R#text#=", "#O#text#=", "#GL#text#=", "#Y#text#=", "#L#text#=", "#G#text#=", "#TU#text#=", "#T#text#=", "#C#text#=", "#B#text#=", "#PR#text#=", "#PK#text#=", "#SL#text#="]], ["Corner Brackets", "Annotate pens", ["#R#text#]", "#O#text#]", "#GL#text#]", "#Y#text#]", "#L#text#]", "#G#text#]", "#TU#text#]", "#T#text#]", "#C#text#]", "#B#text#]", "#PR#text#]", "#PK#text#]", "#SL#text#]"]], ["Gel Selects", "Annotate pens", ["#R#text#-", "#O#text#-", "#GL#text#-", "#Y#text#-", "#L#text#-", "#G#text#-", "#TU#text#-", "#T#text#-", "#C#text#-", "#B#text#-", "#PR#text#-", "#PK#text#-", "#SL#text#-"]], ["Color Inks", "Annotate pens", ["#R(text)", "#O(text)", "#GL(text)", "#Y(text)", "#L(text)", "#G(text)", "#TU(text)", "#T(text)", "#C(text)", "#B(text)", "#PR(text)", "#PK(text)", "#SL(text)"]], ["Gel Orbs", "Orbs and bubbles", ["=Y=text", "=R=text", "=G=text", "=C=text", "=B=text", "=V=text", "=P=text", "=O=text", "=MG=text", "=LM=text", "=AQ=text", "=SL=text"]], ["Gel Stones", "Orbs and bubbles", [";RU;text", ";CN;text", ";AM;text", ";CT;text", ";PD;text", ";EM;text", ";JD;text", ";TQ;text", ";TZ;text", ";SP;text", ";LP;text", ";AT;text", ";RQ;text", ";OX;text"]], ["Bubble Chips", "Orbs and bubbles", ["#C#text#", "#O#text#", "#G#text#", "#R#text#", "#PR#text#", "#PK#text#", "#Y#text#", "#B#text#", "#L#text#", "#T#text#", "#GL#text#", "#SL#text#", "#W#text#", "#BK#text#", "#FG#text#", "#TU#text#"]], ["neontube", "Unique styles", ["@neontube-1@text@", "@neontube-2@text@", "@neontube-3@text@", "@neontube-4@text@", "@neontube-5@text@", "@neontube-6@text@", "@neontube-7@text@", "@neontube-8@text@", "@neontube-9@text@", "@neontube-10@text@", "@neontube-11@text@", "@neontube-12@text@"]], ["lava", "Unique styles", ["@lava-1@text@", "@lava-2@text@", "@lava-3@text@", "@lava-4@text@", "@lava-5@text@", "@lava-6@text@", "@lava-7@text@", "@lava-8@text@", "@lava-9@text@", "@lava-10@text@", "@lava-11@text@", "@lava-12@text@"]], ["faaqua", "Unique styles", ["@faaqua-1@text@", "@faaqua-2@text@", "@faaqua-3@text@", "@faaqua-4@text@", "@faaqua-5@text@", "@faaqua-6@text@", "@faaqua-7@text@", "@faaqua-8@text@", "@faaqua-9@text@", "@faaqua-10@text@", "@faaqua-11@text@", "@faaqua-12@text@"]], ["fabubble", "Unique styles", ["@fabubble-1@text@", "@fabubble-2@text@", "@fabubble-3@text@", "@fabubble-4@text@", "@fabubble-5@text@", "@fabubble-6@text@", "@fabubble-7@text@", "@fabubble-8@text@", "@fabubble-9@text@", "@fabubble-10@text@", "@fabubble-11@text@", "@fabubble-12@text@"]], ["fbcapsule", "Unique styles", ["@fbcapsule-1@text@", "@fbcapsule-2@text@", "@fbcapsule-3@text@", "@fbcapsule-4@text@", "@fbcapsule-5@text@", "@fbcapsule-6@text@", "@fbcapsule-7@text@", "@fbcapsule-8@text@", "@fbcapsule-9@text@", "@fbcapsule-10@text@", "@fbcapsule-11@text@", "@fbcapsule-12@text@"]], ["fbwand", "Unique styles", ["@fbwand-1@text@", "@fbwand-2@text@", "@fbwand-3@text@", "@fbwand-4@text@", "@fbwand-5@text@", "@fbwand-6@text@", "@fbwand-7@text@", "@fbwand-8@text@", "@fbwand-9@text@", "@fbwand-10@text@", "@fbwand-11@text@", "@fbwand-12@text@"]], ["fckeycap", "Unique styles", ["@fckeycap-1@text@", "@fckeycap-2@text@", "@fckeycap-3@text@", "@fckeycap-4@text@", "@fckeycap-5@text@", "@fckeycap-6@text@", "@fckeycap-7@text@", "@fckeycap-8@text@", "@fckeycap-9@text@", "@fckeycap-10@text@", "@fckeycap-11@text@", "@fckeycap-12@text@"]], ["fctwinbubble", "Unique styles", ["@fctwinbubble-1@text@", "@fctwinbubble-2@text@", "@fctwinbubble-3@text@", "@fctwinbubble-4@text@", "@fctwinbubble-5@text@", "@fctwinbubble-6@text@", "@fctwinbubble-7@text@", "@fctwinbubble-8@text@", "@fctwinbubble-9@text@", "@fctwinbubble-10@text@", "@fctwinbubble-11@text@", "@fctwinbubble-12@text@"]], ["plripple", "Unique styles", ["@plripple-1@text@", "@plripple-2@text@", "@plripple-3@text@", "@plripple-4@text@", "@plripple-5@text@", "@plripple-6@text@", "@plripple-7@text@", "@plripple-8@text@", "@plripple-9@text@", "@plripple-10@text@", "@plripple-11@text@", "@plripple-12@text@"]], ["plcaustic", "Unique styles", ["@plcaustic-1@text@", "@plcaustic-2@text@", "@plcaustic-3@text@", "@plcaustic-4@text@", "@plcaustic-5@text@", "@plcaustic-6@text@", "@plcaustic-7@text@", "@plcaustic-8@text@", "@plcaustic-9@text@", "@plcaustic-10@text@", "@plcaustic-11@text@", "@plcaustic-12@text@"]], ["pwcrest", "Unique styles", ["@pwcrest-1@text@", "@pwcrest-2@text@", "@pwcrest-3@text@", "@pwcrest-4@text@", "@pwcrest-5@text@", "@pwcrest-6@text@", "@pwcrest-7@text@", "@pwcrest-8@text@", "@pwcrest-9@text@", "@pwcrest-10@text@", "@pwcrest-11@text@", "@pwcrest-12@text@"]], ["pwrefract", "Unique styles", ["@pwrefract-1@text@", "@pwrefract-2@text@", "@pwrefract-3@text@", "@pwrefract-4@text@", "@pwrefract-5@text@", "@pwrefract-6@text@", "@pwrefract-7@text@", "@pwrefract-8@text@", "@pwrefract-9@text@", "@pwrefract-10@text@", "@pwrefract-11@text@", "@pwrefract-12@text@"]], ["ptglitter", "Unique styles", ["@ptglitter-1@text@", "@ptglitter-2@text@", "@ptglitter-3@text@", "@ptglitter-4@text@", "@ptglitter-5@text@", "@ptglitter-6@text@", "@ptglitter-7@text@", "@ptglitter-8@text@", "@ptglitter-9@text@", "@ptglitter-10@text@", "@ptglitter-11@text@", "@ptglitter-12@text@"]], ["ptdapple", "Unique styles", ["@ptdapple-1@text@", "@ptdapple-2@text@", "@ptdapple-3@text@", "@ptdapple-4@text@", "@ptdapple-5@text@", "@ptdapple-6@text@", "@ptdapple-7@text@", "@ptdapple-8@text@", "@ptdapple-9@text@", "@ptdapple-10@text@", "@ptdapple-11@text@", "@ptdapple-12@text@"]], ["Gel Flags", "Gel shapes", ["#%R%text%", "#%O%text%", "#%GL%text%", "#%Y%text%", "#%L%text%", "#%G%text%", "#%TU%text%", "#%T%text%", "#%C%text%", "#%B%text%", "#%PR%text%", "#%PK%text%", "#%W%text%", "#%FG%text%", "#%SL%text%", "#%BK%text%"]], ["Gel Tabs", "Gel shapes", ["#^R^text^", "#^O^text^", "#^GL^text^", "#^Y^text^", "#^L^text^", "#^G^text^", "#^TU^text^", "#^T^text^", "#^C^text^", "#^B^text^", "#^PR^text^", "#^PK^text^", "#^W^text^", "#^FG^text^", "#^SL^text^", "#^BK^text^"]], ["Gel Drops", "Gel shapes", ["#+R+text+", "#+O+text+", "#+GL+text+", "#+Y+text+", "#+L+text+", "#+G+text+", "#+TU+text+", "#+T+text+", "#+C+text+", "#+B+text+", "#+PR+text+", "#+PK+text+", "#+W+text+", "#+FG+text+", "#+SL+text+", "#+BK+text+"]], ["Gel Splits", "Gel shapes", ["#:R:text:", "#:O:text:", "#:GL:text:", "#:Y:text:", "#:L:text:", "#:G:text:", "#:TU:text:", "#:T:text:", "#:C:text:", "#:B:text:", "#:PR:text:", "#:PK:text:", "#:W:text:", "#:FG:text:", "#:SL:text:", "#:BK:text:"]], ["Gel Lenses", "Gel shapes", ["#;R;text;", "#;O;text;", "#;GL;text;", "#;Y;text;", "#;L;text;", "#;G;text;", "#;TU;text;", "#;T;text;", "#;C;text;", "#;B;text;", "#;PR;text;", "#;PK;text;", "#;W;text;", "#;FG;text;", "#;SL;text;", "#;BK;text;"]], ["Jelly Chips", "Jelly", ["#/R/text/", "#/O/text/", "#/GL/text/", "#/Y/text/", "#/L/text/", "#/G/text/", "#/TU/text/", "#/T/text/", "#/C/text/", "#/B/text/", "#/PR/text/", "#/PK/text/", "#/W/text/", "#/FG/text/", "#/SL/text/", "#/BK/text/"]], ["Jelly Bean Chips", "Jelly", ["#/R=text=", "#/O=text=", "#/GL=text=", "#/Y=text=", "#/L=text=", "#/G=text=", "#/TU=text=", "#/T=text=", "#/C=text=", "#/B=text=", "#/PR=text=", "#/PK=text=", "#/W=text=", "#/FG=text=", "#/SL=text=", "#/BK=text="]], ["Gummy Chips", "Jelly", ["#/R~text~", "#/O~text~", "#/GL~text~", "#/Y~text~", "#/L~text~", "#/G~text~", "#/TU~text~", "#/T~text~", "#/C~text~", "#/B~text~", "#/PR~text~", "#/PK~text~", "#/W~text~", "#/FG~text~", "#/SL~text~", "#/BK~text~"]], ["Layered Jelly Chips", "Jelly", ["#/R+text+", "#/O+text+", "#/GL+text+", "#/Y+text+", "#/L+text+", "#/G+text+", "#/TU+text+", "#/T+text+", "#/C+text+", "#/B+text+", "#/PR+text+", "#/PK+text+", "#/W+text+", "#/FG+text+", "#/SL+text+", "#/BK+text+"]], ["Jelly Cube Chips", "Jelly", ["#/R^text^", "#/O^text^", "#/GL^text^", "#/Y^text^", "#/L^text^", "#/G^text^", "#/TU^text^", "#/T^text^", "#/C^text^", "#/B^text^", "#/PR^text^", "#/PK^text^", "#/W^text^", "#/FG^text^", "#/SL^text^", "#/BK^text^"]], ["Fruit Jelly Chips", "Jelly", ["#/R%text%", "#/O%text%", "#/GL%text%", "#/Y%text%", "#/L%text%", "#/G%text%", "#/TU%text%", "#/T%text%", "#/C%text%", "#/B%text%", "#/PR%text%", "#/PK%text%", "#/W%text%", "#/FG%text%", "#/SL%text%", "#/BK%text%"]], ["Jelly Drop Chips", "Jelly", ["#/R!text!", "#/O!text!", "#/GL!text!", "#/Y!text!", "#/L!text!", "#/G!text!", "#/TU!text!", "#/T!text!", "#/C!text!", "#/B!text!", "#/PR!text!", "#/PK!text!", "#/W!text!", "#/FG!text!", "#/SL!text!", "#/BK!text!"]], ["Swirl Jelly Chips", "Jelly", ["#/R?text?", "#/O?text?", "#/GL?text?", "#/Y?text?", "#/L?text?", "#/G?text?", "#/TU?text?", "#/T?text?", "#/C?text?", "#/B?text?", "#/PR?text?", "#/PK?text?", "#/W?text?", "#/FG?text?", "#/SL?text?", "#/BK?text?"]], ["Jelly Tart Chips", "Jelly", ["#/R#text#", "#/O#text#", "#/GL#text#", "#/Y#text#", "#/L#text#", "#/G#text#", "#/TU#text#", "#/T#text#", "#/C#text#", "#/B#text#", "#/PR#text#", "#/PK#text#", "#/W#text#", "#/FG#text#", "#/SL#text#", "#/BK#text#"]], ["Wobble Ring Chips", "Jelly", ["#/R-text-", "#/O-text-", "#/GL-text-", "#/Y-text-", "#/L-text-", "#/G-text-", "#/TU-text-", "#/T-text-", "#/C-text-", "#/B-text-", "#/PR-text-", "#/PK-text-", "#/W-text-", "#/FG-text-", "#/SL-text-", "#/BK-text-"]], ["Glitter Jelly Chips", "Jelly", ["#/R.text.", "#/O.text.", "#/GL.text.", "#/Y.text.", "#/L.text.", "#/G.text.", "#/TU.text.", "#/T.text.", "#/C.text.", "#/B.text.", "#/PR.text.", "#/PK.text.", "#/W.text.", "#/FG.text.", "#/SL.text.", "#/BK.text."]], ["Star Jelly Chips", "Jelly", ["#/R*text*", "#/O*text*", "#/GL*text*", "#/Y*text*", "#/L*text*", "#/G*text*", "#/TU*text*", "#/T*text*", "#/C*text*", "#/B*text*", "#/PR*text*", "#/PK*text*", "#/W*text*", "#/FG*text*", "#/SL*text*", "#/BK*text*"]], ["Jelly Egg Chips", "Jelly", ["#/R@text@", "#/O@text@", "#/GL@text@", "#/Y@text@", "#/L@text@", "#/G@text@", "#/TU@text@", "#/T@text@", "#/C@text@", "#/B@text@", "#/PR@text@", "#/PK@text@", "#/W@text@", "#/FG@text@", "#/SL@text@", "#/BK@text@"]], ["Jelly Worm Chips", "Jelly", ["#/R&text&", "#/O&text&", "#/GL&text&", "#/Y&text&", "#/L&text&", "#/G&text&", "#/TU&text&", "#/T&text&", "#/C&text&", "#/B&text&", "#/PR&text&", "#/PK&text&", "#/W&text&", "#/FG&text&", "#/SL&text&", "#/BK&text&"]], ["Citrus Jelly Chips", "Jelly", ["#/R$text$", "#/O$text$", "#/GL$text$", "#/Y$text$", "#/L$text$", "#/G$text$", "#/TU$text$", "#/T$text$", "#/C$text$", "#/B$text$", "#/PR$text$", "#/PK$text$", "#/W$text$", "#/FG$text$", "#/SL$text$", "#/BK$text$"]], ["Stripe Jelly Chips", "Jelly", ["#/R|text|", "#/O|text|", "#/GL|text|", "#/Y|text|", "#/L|text|", "#/G|text|", "#/TU|text|", "#/T|text|", "#/C|text|", "#/B|text|", "#/PR|text|", "#/PK|text|", "#/W|text|", "#/FG|text|", "#/SL|text|", "#/BK|text|"]], ["Heart Jelly Chips", "Jelly", ["#/R<text<", "#/O<text<", "#/GL<text<", "#/Y<text<", "#/L<text<", "#/G<text<", "#/TU<text<", "#/T<text<", "#/C<text<", "#/B<text<", "#/PR<text<", "#/PK<text<", "#/W<text<", "#/FG<text<", "#/SL<text<", "#/BK<text<"]], ["Jelly Capsule Chips", "Jelly", ["#/R>text>", "#/O>text>", "#/GL>text>", "#/Y>text>", "#/L>text>", "#/G>text>", "#/TU>text>", "#/T>text>", "#/C>text>", "#/B>text>", "#/PR>text>", "#/PK>text>", "#/W>text>", "#/FG>text>", "#/SL>text>", "#/BK>text>"]], ["Boba Jelly Chips", "Jelly", ["#/R_text_", "#/O_text_", "#/GL_text_", "#/Y_text_", "#/L_text_", "#/G_text_", "#/TU_text_", "#/T_text_", "#/C_text_", "#/B_text_", "#/PR_text_", "#/PK_text_", "#/W_text_", "#/FG_text_", "#/SL_text_", "#/BK_text_"]], ["Molded Jelly Chips", "Jelly", ["#/R[text[", "#/O[text[", "#/GL[text[", "#/Y[text[", "#/L[text[", "#/G[text[", "#/TU[text[", "#/T[text[", "#/C[text[", "#/B[text[", "#/PR[text[", "#/PK[text[", "#/W[text[", "#/FG[text[", "#/SL[text[", "#/BK[text["]], ["Jelly Splat Chips", "Jelly", ["#/R]text]", "#/O]text]", "#/GL]text]", "#/Y]text]", "#/L]text]", "#/G]text]", "#/TU]text]", "#/T]text]", "#/C]text]", "#/B]text]", "#/PR]text]", "#/PK]text]", "#/W]text]", "#/FG]text]", "#/SL]text]", "#/BK]text]"]], ["Frosted Jelly Chips", "Jelly", ["#/R{text{", "#/O{text{", "#/GL{text{", "#/Y{text{", "#/L{text{", "#/G{text{", "#/TU{text{", "#/T{text{", "#/C{text{", "#/B{text{", "#/PR{text{", "#/PK{text{", "#/W{text{", "#/FG{text{", "#/SL{text{", "#/BK{text{"]], ["Ice Jelly Chips", "Jelly", ["#/R}text}", "#/O}text}", "#/GL}text}", "#/Y}text}", "#/L}text}", "#/G}text}", "#/TU}text}", "#/T}text}", "#/C}text}", "#/B}text}", "#/PR}text}", "#/PK}text}", "#/W}text}", "#/FG}text}", "#/SL}text}", "#/BK}text}"]], ["Glow Jelly Chips", "Jelly", ["#/R(text(", "#/O(text(", "#/GL(text(", "#/Y(text(", "#/L(text(", "#/G(text(", "#/TU(text(", "#/T(text(", "#/C(text(", "#/B(text(", "#/PR(text(", "#/PK(text(", "#/W(text(", "#/FG(text(", "#/SL(text(", "#/BK(text("]], ["Marbled Jelly Chips", "Jelly", ["#/R)text)", "#/O)text)", "#/GL)text)", "#/Y)text)", "#/L)text)", "#/G)text)", "#/TU)text)", "#/T)text)", "#/C)text)", "#/B)text)", "#/PR)text)", "#/PK)text)", "#/W)text)", "#/FG)text)", "#/SL)text)", "#/BK)text)"]], ["Dusk Jelly Chips", "Jelly", ["#/R\"text\"", "#/O\"text\"", "#/GL\"text\"", "#/Y\"text\"", "#/L\"text\"", "#/G\"text\"", "#/TU\"text\"", "#/T\"text\"", "#/C\"text\"", "#/B\"text\"", "#/PR\"text\"", "#/PK\"text\"", "#/W\"text\"", "#/FG\"text\"", "#/SL\"text\"", "#/BK\"text\""]], ["Double Wobble Chips", "Jelly", ["#/R1text1", "#/O1text1", "#/GL1text1", "#/Y1text1", "#/L1text1", "#/G1text1", "#/TU1text1", "#/T1text1", "#/C1text1", "#/B1text1", "#/PR1text1", "#/PK1text1", "#/W1text1", "#/FG1text1", "#/SL1text1", "#/BK1text1"]], ["Dashed Wobble Chips", "Jelly", ["#/R2text2", "#/O2text2", "#/GL2text2", "#/Y2text2", "#/L2text2", "#/G2text2", "#/TU2text2", "#/T2text2", "#/C2text2", "#/B2text2", "#/PR2text2", "#/PK2text2", "#/W2text2", "#/FG2text2", "#/SL2text2", "#/BK2text2"]], ["Drippy Wobble Chips", "Jelly", ["#/R3text3", "#/O3text3", "#/GL3text3", "#/Y3text3", "#/L3text3", "#/G3text3", "#/TU3text3", "#/T3text3", "#/C3text3", "#/B3text3", "#/PR3text3", "#/PK3text3", "#/W3text3", "#/FG3text3", "#/SL3text3", "#/BK3text3"]], ["Beaded Wobble Chips", "Jelly", ["#/R4text4", "#/O4text4", "#/GL4text4", "#/Y4text4", "#/L4text4", "#/G4text4", "#/TU4text4", "#/T4text4", "#/C4text4", "#/B4text4", "#/PR4text4", "#/PK4text4", "#/W4text4", "#/FG4text4", "#/SL4text4", "#/BK4text4"]], ["Gel Labels", "Gel shapes", ["#&R&text&", "#&O&text&", "#&GL&text&", "#&Y&text&", "#&L&text&", "#&G&text&", "#&TU&text&", "#&T&text&", "#&C&text&", "#&B&text&", "#&PR&text&", "#&PK&text&", "#&W&text&", "#&FG&text&", "#&SL&text&", "#&BK&text&"]], ["Gel Aqua", "Gel shapes", ["#@R@text@", "#@O@text@", "#@GL@text@", "#@Y@text@", "#@L@text@", "#@G@text@", "#@TU@text@", "#@T@text@", "#@C@text@", "#@B@text@", "#@PR@text@", "#@PK@text@", "#@W@text@", "#@FG@text@", "#@SL@text@", "#@BK@text@"]], ["Aero Prism Capsule", "More chips", ["%prism.1(text)", "%prism.2(text)", "%prism.3(text)", "%prism.4(text)", "%prism.5(text)", "%prism.6(text)", "%prism.7(text)", "%prism.8(text)", "%prism.9(text)", "%prism.10(text)", "%prism.11(text)", "%prism.12(text)", "%prism.13(text)", "%prism.14(text)", "%prism.15(text)", "%prism.16(text)", "%prism.17(text)", "%prism.18(text)", "%prism.19(text)", "%prism.20(text)"]], ["Aero Jelly Bubble", "Jelly", ["%jelly.R(text)", "%jelly.CR(text)", "%jelly.CO(text)", "%jelly.O(text)", "%jelly.AM(text)", "%jelly.Y(text)", "%jelly.V(text)", "%jelly.LM(text)", "%jelly.M(text)", "%jelly.EM(text)", "%jelly.T(text)", "%jelly.AQ(text)", "%jelly.S(text)", "%jelly.B(text)", "%jelly.IN(text)", "%jelly.PU(text)", "%jelly.MG(text)", "%jelly.P(text)", "%jelly.SL(text)", "%jelly.IC(text)"]], ["Gel Sweep", "Gel finishes", ["#];R];text];", "#];O];text];", "#];GL];text];", "#];Y];text];", "#];L];text];", "#];G];text];", "#];TU];text];", "#];T];text];", "#];C];text];", "#];B];text];", "#];PR];text];", "#];PK];text];", "#];W];text];", "#];FG];text];", "#];SL];text];", "#];BK];text];"]], ["Gel Stripey", "Gel finishes", ["#,;R,;text,;", "#,;O,;text,;", "#,;GL,;text,;", "#,;Y,;text,;", "#,;L,;text,;", "#,;G,;text,;", "#,;TU,;text,;", "#,;T,;text,;", "#,;C,;text,;", "#,;B,;text,;", "#,;PR,;text,;", "#,;PK,;text,;", "#,;W,;text,;", "#,;FG,;text,;", "#,;SL,;text,;", "#,;BK,;text,;"]], ["Gel Dotty", "Gel finishes", ["#_;R_;text_;", "#_;O_;text_;", "#_;GL_;text_;", "#_;Y_;text_;", "#_;L_;text_;", "#_;G_;text_;", "#_;TU_;text_;", "#_;T_;text_;", "#_;C_;text_;", "#_;B_;text_;", "#_;PR_;text_;", "#_;PK_;text_;", "#_;W_;text_;", "#_;FG_;text_;", "#_;SL_;text_;", "#_;BK_;text_;"]], ["Gel Cushion", "Gel finishes", ["#>;R>;text>;", "#>;O>;text>;", "#>;GL>;text>;", "#>;Y>;text>;", "#>;L>;text>;", "#>;G>;text>;", "#>;TU>;text>;", "#>;T>;text>;", "#>;C>;text>;", "#>;B>;text>;", "#>;PR>;text>;", "#>;PK>;text>;", "#>;W>;text>;", "#>;FG>;text>;", "#>;SL>;text>;", "#>;BK>;text>;"]], ["Gel Aurora", "Gel finishes", ["#-;R-;text-;", "#-;O-;text-;", "#-;GL-;text-;", "#-;Y-;text-;", "#-;L-;text-;", "#-;G-;text-;", "#-;TU-;text-;", "#-;T-;text-;", "#-;C-;text-;", "#-;B-;text-;", "#-;PR-;text-;", "#-;PK-;text-;", "#-;W-;text-;", "#-;FG-;text-;", "#-;SL-;text-;", "#-;BK-;text-;"]], ["Gel Sorbet", "Gel finishes", ["#?;R?;text?;", "#?;O?;text?;", "#?;GL?;text?;", "#?;Y?;text?;", "#?;L?;text?;", "#?;G?;text?;", "#?;TU?;text?;", "#?;T?;text?;", "#?;C?;text?;", "#?;B?;text?;", "#?;PR?;text?;", "#?;PK?;text?;", "#?;W?;text?;", "#?;FG?;text?;", "#?;SL?;text?;", "#?;BK?;text?;"]], ["Gel Marble", "Gel finishes", ["#.;R.;text.;", "#.;O.;text.;", "#.;GL.;text.;", "#.;Y.;text.;", "#.;L.;text.;", "#.;G.;text.;", "#.;TU.;text.;", "#.;T.;text.;", "#.;C.;text.;", "#.;B.;text.;", "#.;PR.;text.;", "#.;PK.;text.;", "#.;W.;text.;", "#.;FG.;text.;", "#.;SL.;text.;", "#.;BK.;text.;"]], ["Gel Pop", "Gel finishes", ["#(;R(;text(;", "#(;O(;text(;", "#(;GL(;text(;", "#(;Y(;text(;", "#(;L(;text(;", "#(;G(;text(;", "#(;TU(;text(;", "#(;T(;text(;", "#(;C(;text(;", "#(;B(;text(;", "#(;PR(;text(;", "#(;PK(;text(;", "#(;W(;text(;", "#(;FG(;text(;", "#(;SL(;text(;", "#(;BK(;text(;"]], ["Gel Keyline", "Jelly", ["#/;R/;text/;", "#/;O/;text/;", "#/;GL/;text/;", "#/;Y/;text/;", "#/;L/;text/;", "#/;G/;text/;", "#/;TU/;text/;", "#/;T/;text/;", "#/;C/;text/;", "#/;B/;text/;", "#/;PR/;text/;", "#/;PK/;text/;", "#/;W/;text/;", "#/;FG/;text/;", "#/;SL/;text/;", "#/;BK/;text/;"]], ["Gel Leaf", "Gel finishes", ["#<;R<;text<;", "#<;O<;text<;", "#<;GL<;text<;", "#<;Y<;text<;", "#<;L<;text<;", "#<;G<;text<;", "#<;TU<;text<;", "#<;T<;text<;", "#<;C<;text<;", "#<;B<;text<;", "#<;PR<;text<;", "#<;PK<;text<;", "#<;W<;text<;", "#<;FG<;text<;", "#<;SL<;text<;", "#<;BK<;text<;"]], ["Gel Sachet", "Gel finishes", ["#@;R@;text@;", "#@;O@;text@;", "#@;GL@;text@;", "#@;Y@;text@;", "#@;L@;text@;", "#@;G@;text@;", "#@;TU@;text@;", "#@;T@;text@;", "#@;C@;text@;", "#@;B@;text@;", "#@;PR@;text@;", "#@;PK@;text@;", "#@;W@;text@;", "#@;FG@;text@;", "#@;SL@;text@;", "#@;BK@;text@;"]], ["Gel Satin", "Gel finishes", ["#:,R:,text:,", "#:,O:,text:,", "#:,GL:,text:,", "#:,Y:,text:,", "#:,L:,text:,", "#:,G:,text:,", "#:,TU:,text:,", "#:,T:,text:,", "#:,C:,text:,", "#:,B:,text:,", "#:,PR:,text:,", "#:,PK:,text:,", "#:,W:,text:,", "#:,FG:,text:,", "#:,SL:,text:,", "#:,BK:,text:,", "#!R!text!", "#!O!text!", "#!GL!text!", "#!Y!text!", "#!L!text!", "#!G!text!", "#!TU!text!", "#!T!text!", "#!C!text!", "#!B!text!", "#!PR!text!", "#!PK!text!", "#!W!text!", "#!FG!text!", "#!SL!text!", "#!BK!text!"]], ["Gel Mist", "Gel finishes", ["#;,R;,text;,", "#;,O;,text;,", "#;,GL;,text;,", "#;,Y;,text;,", "#;,L;,text;,", "#;,G;,text;,", "#;,TU;,text;,", "#;,T;,text;,", "#;,C;,text;,", "#;,B;,text;,", "#;,PR;,text;,", "#;,PK;,text;,", "#;,W;,text;,", "#;,FG;,text;,", "#;,SL;,text;,", "#;,BK;,text;,"]], ["Gel Lens", "Gel finishes", ["#?,R?,text?,", "#?,O?,text?,", "#?,GL?,text?,", "#?,Y?,text?,", "#?,L?,text?,", "#?,G?,text?,", "#?,TU?,text?,", "#?,T?,text?,", "#?,C?,text?,", "#?,B?,text?,", "#?,PR?,text?,", "#?,PK?,text?,", "#?,W?,text?,", "#?,FG?,text?,", "#?,SL?,text?,", "#?,BK?,text?,"]], ["Gel Glass", "Gel finishes", ["#|,R|,text|,", "#|,O|,text|,", "#|,GL|,text|,", "#|,Y|,text|,", "#|,L|,text|,", "#|,G|,text|,", "#|,TU|,text|,", "#|,T|,text|,", "#|,C|,text|,", "#|,B|,text|,", "#|,PR|,text|,", "#|,PK|,text|,", "#|,W|,text|,", "#|,FG|,text|,", "#|,SL|,text|,", "#|,BK|,text|,"]], ["Gel Pearl", "Gel finishes", ["#(,R(,text(,", "#(,O(,text(,", "#(,GL(,text(,", "#(,Y(,text(,", "#(,L(,text(,", "#(,G(,text(,", "#(,TU(,text(,", "#(,T(,text(,", "#(,C(,text(,", "#(,B(,text(,", "#(,PR(,text(,", "#(,PK(,text(,", "#(,W(,text(,", "#(,FG(,text(,", "#(,SL(,text(,", "#(,BK(,text(,"]], ["Gel Pool", "Jelly", ["#/,R/,text/,", "#/,O/,text/,", "#/,GL/,text/,", "#/,Y/,text/,", "#/,L/,text/,", "#/,G/,text/,", "#/,TU/,text/,", "#/,T/,text/,", "#/,C/,text/,", "#/,B/,text/,", "#/,PR/,text/,", "#/,PK/,text/,", "#/,W/,text/,", "#/,FG/,text/,", "#/,SL/,text/,", "#/,BK/,text/,"]], ["Gel Wave", "Gel finishes", ["#_,R_,text_,", "#_,O_,text_,", "#_,GL_,text_,", "#_,Y_,text_,", "#_,L_,text_,", "#_,G_,text_,", "#_,TU_,text_,", "#_,T_,text_,", "#_,C_,text_,", "#_,B_,text_,", "#_,PR_,text_,", "#_,PK_,text_,", "#_,W_,text_,", "#_,FG_,text_,", "#_,SL_,text_,", "#_,BK_,text_,"]], ["Gel Frost", "Gel finishes", ["#<,R<,text<,", "#<,O<,text<,", "#<,GL<,text<,", "#<,Y<,text<,", "#<,L<,text<,", "#<,G<,text<,", "#<,TU<,text<,", "#<,T<,text<,", "#<,C<,text<,", "#<,B<,text<,", "#<,PR<,text<,", "#<,PK<,text<,", "#<,W<,text<,", "#<,FG<,text<,", "#<,SL<,text<,", "#<,BK<,text<,"]], ["Gel Halo", "Gel finishes", ["#>,R>,text>,", "#>,O>,text>,", "#>,GL>,text>,", "#>,Y>,text>,", "#>,L>,text>,", "#>,G>,text>,", "#>,TU>,text>,", "#>,T>,text>,", "#>,C>,text>,", "#>,B>,text>,", "#>,PR>,text>,", "#>,PK>,text>,", "#>,W>,text>,", "#>,FG>,text>,", "#>,SL>,text>,", "#>,BK>,text>,"]], ["Gel Cell", "Gel finishes", ["#-,R-,text-,", "#-,O-,text-,", "#-,GL-,text-,", "#-,Y-,text-,", "#-,L-,text-,", "#-,G-,text-,", "#-,TU-,text-,", "#-,T-,text-,", "#-,C-,text-,", "#-,B-,text-,", "#-,PR-,text-,", "#-,PK-,text-,", "#-,W-,text-,", "#-,FG-,text-,", "#-,SL-,text-,", "#-,BK-,text-,"]], ["Gel Flow", "Gel finishes", ["#.,R.,text.,", "#.,O.,text.,", "#.,GL.,text.,", "#.,Y.,text.,", "#.,L.,text.,", "#.,G.,text.,", "#.,TU.,text.,", "#.,T.,text.,", "#.,C.,text.,", "#.,B.,text.,", "#.,PR.,text.,", "#.,PK.,text.,", "#.,W.,text.,", "#.,FG.,text.,", "#.,SL.,text.,", "#.,BK.,text.,"]], ["Gel Dewdrop", "Gel finishes", ["#=,R=,text=,", "#=,O=,text=,", "#=,GL=,text=,", "#=,Y=,text=,", "#=,L=,text=,", "#=,G=,text=,", "#=,TU=,text=,", "#=,T=,text=,", "#=,C=,text=,", "#=,B=,text=,", "#=,PR=,text=,", "#=,PK=,text=,", "#=,W=,text=,", "#=,FG=,text=,", "#=,SL=,text=,", "#=,BK=,text=,"]], ["Gel Air", "Gel finishes", ["#~,R~,text~,", "#~,O~,text~,", "#~,GL~,text~,", "#~,Y~,text~,", "#~,L~,text~,", "#~,G~,text~,", "#~,TU~,text~,", "#~,T~,text~,", "#~,C~,text~,", "#~,B~,text~,", "#~,PR~,text~,", "#~,PK~,text~,", "#~,W~,text~,", "#~,FG~,text~,", "#~,SL~,text~,", "#~,BK~,text~,"]], ["Pearl", "Gel finishes", ["#%,R%,text%,", "#%,O%,text%,", "#%,GL%,text%,", "#%,Y%,text%,", "#%,L%,text%,", "#%,G%,text%,", "#%,TU%,text%,", "#%,T%,text%,", "#%,C%,text%,", "#%,B%,text%,", "#%,PR%,text%,", "#%,PK%,text%,", "#%,W%,text%,", "#%,FG%,text%,", "#%,SL%,text%,", "#%,BK%,text%,"]], ["Peppermint", "Gel finishes", ["#&,R&,text&,", "#&,O&,text&,", "#&,GL&,text&,", "#&,Y&,text&,", "#&,L&,text&,", "#&,G&,text&,", "#&,TU&,text&,", "#&,T&,text&,", "#&,C&,text&,", "#&,B&,text&,", "#&,PR&,text&,", "#&,PK&,text&,", "#&,W&,text&,", "#&,FG&,text&,", "#&,SL&,text&,", "#&,BK&,text&,"]], ["Neon", "Gel finishes", ["#^,R^,text^,", "#^,O^,text^,", "#^,GL^,text^,", "#^,Y^,text^,", "#^,L^,text^,", "#^,G^,text^,", "#^,TU^,text^,", "#^,T^,text^,", "#^,C^,text^,", "#^,B^,text^,", "#^,PR^,text^,", "#^,PK^,text^,", "#^,W^,text^,", "#^,FG^,text^,", "#^,SL^,text^,", "#^,BK^,text^,"]], ["Facet", "Gel finishes", ["#+,R+,text+,", "#+,O+,text+,", "#+,GL+,text+,", "#+,Y+,text+,", "#+,L+,text+,", "#+,G+,text+,", "#+,TU+,text+,", "#+,T+,text+,", "#+,C+,text+,", "#+,B+,text+,", "#+,PR+,text+,", "#+,PK+,text+,", "#+,W+,text+,", "#+,FG+,text+,", "#+,SL+,text+,", "#+,BK+,text+,"]], ["Lumen", "Gel finishes", ["#!,R!,text!,", "#!,O!,text!,", "#!,GL!,text!,", "#!,Y!,text!,", "#!,L!,text!,", "#!,G!,text!,", "#!,TU!,text!,", "#!,T!,text!,", "#!,C!,text!,", "#!,B!,text!,", "#!,PR!,text!,", "#!,PK!,text!,", "#!,W!,text!,", "#!,FG!,text!,", "#!,SL!,text!,", "#!,BK!,text!,"]], ["Sunray", "Gel finishes", ["#*,R*,text*,", "#*,O*,text*,", "#*,GL*,text*,", "#*,Y*,text*,", "#*,L*,text*,", "#*,G*,text*,", "#*,TU*,text*,", "#*,T*,text*,", "#*,C*,text*,", "#*,B*,text*,", "#*,PR*,text*,", "#*,PK*,text*,", "#*,W*,text*,", "#*,FG*,text*,", "#*,SL*,text*,", "#*,BK*,text*,"]], ["Gleam", "Gel finishes", ["#^;R^;text^;", "#^;O^;text^;", "#^;GL^;text^;", "#^;Y^;text^;", "#^;L^;text^;", "#^;G^;text^;", "#^;TU^;text^;", "#^;T^;text^;", "#^;C^;text^;", "#^;B^;text^;", "#^;PR^;text^;", "#^;PK^;text^;", "#^;W^;text^;", "#^;FG^;text^;", "#^;SL^;text^;", "#^;BK^;text^;"]], ["Crescent", "Gel finishes", ["#&;R&;text&;", "#&;O&;text&;", "#&;GL&;text&;", "#&;Y&;text&;", "#&;L&;text&;", "#&;G&;text&;", "#&;TU&;text&;", "#&;T&;text&;", "#&;C&;text&;", "#&;B&;text&;", "#&;PR&;text&;", "#&;PK&;text&;", "#&;W&;text&;", "#&;FG&;text&;", "#&;SL&;text&;", "#&;BK&;text&;"]], ["Cabochon", "Gel finishes", ["#%;R%;text%;", "#%;O%;text%;", "#%;GL%;text%;", "#%;Y%;text%;", "#%;L%;text%;", "#%;G%;text%;", "#%;TU%;text%;", "#%;T%;text%;", "#%;C%;text%;", "#%;B%;text%;", "#%;PR%;text%;", "#%;PK%;text%;", "#%;W%;text%;", "#%;FG%;text%;", "#%;SL%;text%;", "#%;BK%;text%;"]], ["Glassbar", "Gel finishes", ["#+;R+;text+;", "#+;O+;text+;", "#+;GL+;text+;", "#+;Y+;text+;", "#+;L+;text+;", "#+;G+;text+;", "#+;TU+;text+;", "#+;T+;text+;", "#+;C+;text+;", "#+;B+;text+;", "#+;PR+;text+;", "#+;PK+;text+;", "#+;W+;text+;", "#+;FG+;text+;", "#+;SL+;text+;", "#+;BK+;text+;"]], ["Glimmer", "Gel finishes", ["#!;R!;text!;", "#!;O!;text!;", "#!;GL!;text!;", "#!;Y!;text!;", "#!;L!;text!;", "#!;G!;text!;", "#!;TU!;text!;", "#!;T!;text!;", "#!;C!;text!;", "#!;B!;text!;", "#!;PR!;text!;", "#!;PK!;text!;", "#!;W!;text!;", "#!;FG!;text!;", "#!;SL!;text!;", "#!;BK!;text!;"]], ["Visor", "Gel finishes", ["#:;R:;text:;", "#:;O:;text:;", "#:;GL:;text:;", "#:;Y:;text:;", "#:;L:;text:;", "#:;G:;text:;", "#:;TU:;text:;", "#:;T:;text:;", "#:;C:;text:;", "#:;B:;text:;", "#:;PR:;text:;", "#:;PK:;text:;", "#:;W:;text:;", "#:;FG:;text:;", "#:;SL:;text:;", "#:;BK:;text:;"]], ["Dewdrop", "Gel and glass", ["#||R||text||", "#||O||text||", "#||GL||text||", "#||Y||text||", "#||L||text||", "#||G||text||", "#||TU||text||", "#||T||text||", "#||C||text||", "#||B||text||", "#||PR||text||", "#||PK||text||", "#||W||text||", "#||FG||text||", "#||SL||text||", "#||BK||text||"]], ["Chrome", "Gel and glass", ["#==R==text==", "#==O==text==", "#==GL==text==", "#==Y==text==", "#==L==text==", "#==G==text==", "#==TU==text==", "#==T==text==", "#==C==text==", "#==B==text==", "#==PR==text==", "#==PK==text==", "#==W==text==", "#==FG==text==", "#==SL==text==", "#==BK==text=="]], ["Gem", "Gel and glass", ["#<<R<<text<<", "#<<O<<text<<", "#<<GL<<text<<", "#<<Y<<text<<", "#<<L<<text<<", "#<<G<<text<<", "#<<TU<<text<<", "#<<T<<text<<", "#<<C<<text<<", "#<<B<<text<<", "#<<PR<<text<<", "#<<PK<<text<<", "#<<W<<text<<", "#<<FG<<text<<", "#<<SL<<text<<", "#<<BK<<text<<"]], ["Ember", "Gel and glass", ["#>>R>>text>>", "#>>O>>text>>", "#>>GL>>text>>", "#>>Y>>text>>", "#>>L>>text>>", "#>>G>>text>>", "#>>TU>>text>>", "#>>T>>text>>", "#>>C>>text>>", "#>>B>>text>>", "#>>PR>>text>>", "#>>PK>>text>>", "#>>W>>text>>", "#>>FG>>text>>", "#>>SL>>text>>", "#>>BK>>text>>"]], ["Syrup", "Gel and glass", ["#~~R~~text~~", "#~~O~~text~~", "#~~GL~~text~~", "#~~Y~~text~~", "#~~L~~text~~", "#~~G~~text~~", "#~~TU~~text~~", "#~~T~~text~~", "#~~C~~text~~", "#~~B~~text~~", "#~~PR~~text~~", "#~~PK~~text~~", "#~~W~~text~~", "#~~FG~~text~~", "#~~SL~~text~~", "#~~BK~~text~~"]], ["Enamel", "Gel and glass", ["#!!R!!text!!", "#!!O!!text!!", "#!!GL!!text!!", "#!!Y!!text!!", "#!!L!!text!!", "#!!G!!text!!", "#!!TU!!text!!", "#!!T!!text!!", "#!!C!!text!!", "#!!B!!text!!", "#!!PR!!text!!", "#!!PK!!text!!", "#!!W!!text!!", "#!!FG!!text!!", "#!!SL!!text!!", "#!!BK!!text!!"]], ["Soda", "Gel and glass", ["#::R::text::", "#::O::text::", "#::GL::text::", "#::Y::text::", "#::L::text::", "#::G::text::", "#::TU::text::", "#::T::text::", "#::C::text::", "#::B::text::", "#::PR::text::", "#::PK::text::", "#::W::text::", "#::FG::text::", "#::SL::text::", "#::BK::text::"]], ["Ripple", "Gel and glass", ["#^^R^^text^^", "#^^O^^text^^", "#^^GL^^text^^", "#^^Y^^text^^", "#^^L^^text^^", "#^^G^^text^^", "#^^TU^^text^^", "#^^T^^text^^", "#^^C^^text^^", "#^^B^^text^^", "#^^PR^^text^^", "#^^PK^^text^^", "#^^W^^text^^", "#^^FG^^text^^", "#^^SL^^text^^", "#^^BK^^text^^"]], ["Peel", "Gel and glass", ["#&&R&&text&&", "#&&O&&text&&", "#&&GL&&text&&", "#&&Y&&text&&", "#&&L&&text&&", "#&&G&&text&&", "#&&TU&&text&&", "#&&T&&text&&", "#&&C&&text&&", "#&&B&&text&&", "#&&PR&&text&&", "#&&PK&&text&&", "#&&W&&text&&", "#&&FG&&text&&", "#&&SL&&text&&", "#&&BK&&text&&"]], ["Opal", "Gel and glass", ["#++R++text++", "#++O++text++", "#++GL++text++", "#++Y++text++", "#++L++text++", "#++G++text++", "#++TU++text++", "#++T++text++", "#++C++text++", "#++B++text++", "#++PR++text++", "#++PK++text++", "#++W++text++", "#++FG++text++", "#++SL++text++", "#++BK++text++"]], ["Quilt", "Gel and glass", ["#((R((text((", "#((O((text((", "#((GL((text((", "#((Y((text((", "#((L((text((", "#((G((text((", "#((TU((text((", "#((T((text((", "#((C((text((", "#((B((text((", "#((PR((text((", "#((PK((text((", "#((W((text((", "#((FG((text((", "#((SL((text((", "#((BK((text(("]], ["Polka", "Gel and glass", ["#))R))text))", "#))O))text))", "#))GL))text))", "#))Y))text))", "#))L))text))", "#))G))text))", "#))TU))text))", "#))T))text))", "#))C))text))", "#))B))text))", "#))PR))text))", "#))PK))text))", "#))W))text))", "#))FG))text))", "#))SL))text))", "#))BK))text))"]], ["Silk", "Gel and glass", ["#%%R%%text%%", "#%%O%%text%%", "#%%GL%%text%%", "#%%Y%%text%%", "#%%L%%text%%", "#%%G%%text%%", "#%%TU%%text%%", "#%%T%%text%%", "#%%C%%text%%", "#%%B%%text%%", "#%%PR%%text%%", "#%%PK%%text%%", "#%%W%%text%%", "#%%FG%%text%%", "#%%SL%%text%%", "#%%BK%%text%%"]], ["Vignette", "Gel finishes", ["#|;R|;text|;", "#|;O|;text|;", "#|;GL|;text|;", "#|;Y|;text|;", "#|;L|;text|;", "#|;G|;text|;", "#|;TU|;text|;", "#|;T|;text|;", "#|;C|;text|;", "#|;B|;text|;", "#|;PR|;text|;", "#|;PK|;text|;", "#|;W|;text|;", "#|;FG|;text|;", "#|;SL|;text|;", "#|;BK|;text|;"]], ["Pane", "Gel finishes", ["#=;R=;text=;", "#=;O=;text=;", "#=;GL=;text=;", "#=;Y=;text=;", "#=;L=;text=;", "#=;G=;text=;", "#=;TU=;text=;", "#=;T=;text=;", "#=;C=;text=;", "#=;B=;text=;", "#=;PR=;text=;", "#=;PK=;text=;", "#=;W=;text=;", "#=;FG=;text=;", "#=;SL=;text=;", "#=;BK=;text=;"]], ["Flare", "Gel and glass", ["#}}R}}text}}", "#}}O}}text}}", "#}}GL}}text}}", "#}}Y}}text}}", "#}}L}}text}}", "#}}G}}text}}", "#}}TU}}text}}", "#}}T}}text}}", "#}}C}}text}}", "#}}B}}text}}", "#}}PR}}text}}", "#}}PK}}text}}", "#}}W}}text}}", "#}}FG}}text}}", "#}}SL}}text}}", "#}}BK}}text}}"]], ["Cap", "Gel finishes", ["#~;R~;text~;", "#~;O~;text~;", "#~;GL~;text~;", "#~;Y~;text~;", "#~;L~;text~;", "#~;G~;text~;", "#~;TU~;text~;", "#~;T~;text~;", "#~;C~;text~;", "#~;B~;text~;", "#~;PR~;text~;", "#~;PK~;text~;", "#~;W~;text~;", "#~;FG~;text~;", "#~;SL~;text~;", "#~;BK~;text~;"]], ["Rain", "Gel finishes", ["#,,R,,text,,", "#,,O,,text,,", "#,,GL,,text,,", "#,,Y,,text,,", "#,,L,,text,,", "#,,G,,text,,", "#,,TU,,text,,", "#,,T,,text,,", "#,,C,,text,,", "#,,B,,text,,", "#,,PR,,text,,", "#,,PK,,text,,", "#,,W,,text,,", "#,,FG,,text,,", "#,,SL,,text,,", "#,,BK,,text,,"]], ["Slide", "Gel and glass", ["#--R--text--", "#--O--text--", "#--GL--text--", "#--Y--text--", "#--L--text--", "#--G--text--", "#--TU--text--", "#--T--text--", "#--C--text--", "#--B--text--", "#--PR--text--", "#--PK--text--", "#--W--text--", "#--FG--text--", "#--SL--text--", "#--BK--text--"]], ["Bokeh", "Gel and glass", ["#]]R]]text]]", "#]]O]]text]]", "#]]GL]]text]]", "#]]Y]]text]]", "#]]L]]text]]", "#]]G]]text]]", "#]]TU]]text]]", "#]]T]]text]]", "#]]C]]text]]", "#]]B]]text]]", "#]]PR]]text]]", "#]]PK]]text]]", "#]]W]]text]]", "#]]FG]]text]]", "#]]SL]]text]]", "#]]BK]]text]]"]], ["Glint", "Gel and glass", ["#|R|text|", "#|O|text|", "#|GL|text|", "#|Y|text|", "#|L|text|", "#|G|text|", "#|TU|text|", "#|T|text|", "#|C|text|", "#|B|text|", "#|PR|text|", "#|PK|text|", "#|W|text|", "#|FG|text|", "#|SL|text|", "#|BK|text|"]], ["Backlit", "Gel and glass", ["#=R=text=", "#=O=text=", "#=GL=text=", "#=Y=text=", "#=L=text=", "#=G=text=", "#=TU=text=", "#=T=text=", "#=C=text=", "#=B=text=", "#=PR=text=", "#=PK=text=", "#=W=text=", "#=FG=text=", "#=SL=text=", "#=BK=text="]], ["Ring", "Gel and glass", ["#<R<text<", "#<O<text<", "#<GL<text<", "#<Y<text<", "#<L<text<", "#<G<text<", "#<TU<text<", "#<T<text<", "#<C<text<", "#<B<text<", "#<PR<text<", "#<PK<text<", "#<W<text<", "#<FG<text<", "#<SL<text<", "#<BK<text<"]], ["Obsidian", "Gel and glass", ["#_R_text_", "#_O_text_", "#_GL_text_", "#_Y_text_", "#_L_text_", "#_G_text_", "#_TU_text_", "#_T_text_", "#_C_text_", "#_B_text_", "#_PR_text_", "#_PK_text_", "#_W_text_", "#_FG_text_", "#_SL_text_", "#_BK_text_"]], ["Prism", "Gel and glass", ["#$R$text$", "#$O$text$", "#$GL$text$", "#$Y$text$", "#$L$text$", "#$G$text$", "#$TU$text$", "#$T$text$", "#$C$text$", "#$B$text$", "#$PR$text$", "#$PK$text$", "#$W$text$", "#$FG$text$", "#$SL$text$", "#$BK$text$"]], ["Tide", "Gel and glass", ["#!R!text!", "#!O!text!", "#!GL!text!", "#!Y!text!", "#!L!text!", "#!G!text!", "#!TU!text!", "#!T!text!", "#!C!text!", "#!B!text!", "#!PR!text!", "#!PK!text!", "#!W!text!", "#!FG!text!", "#!SL!text!", "#!BK!text!"]], ["Well", "Gel and glass", ["#~R~text~", "#~O~text~", "#~GL~text~", "#~Y~text~", "#~L~text~", "#~G~text~", "#~TU~text~", "#~T~text~", "#~C~text~", "#~B~text~", "#~PR~text~", "#~PK~text~", "#~W~text~", "#~FG~text~", "#~SL~text~", "#~BK~text~"]], ["Satin", "Gel finishes", ["#:,R:,text:,", "#:,O:,text:,", "#:,GL:,text:,", "#:,Y:,text:,", "#:,L:,text:,", "#:,G:,text:,", "#:,TU:,text:,", "#:,T:,text:,", "#:,C:,text:,", "#:,B:,text:,", "#:,PR:,text:,", "#:,PK:,text:,", "#:,W:,text:,", "#:,FG:,text:,", "#:,SL:,text:,", "#:,BK:,text:,", "#!R!text!", "#!O!text!", "#!GL!text!", "#!Y!text!", "#!L!text!", "#!G!text!", "#!TU!text!", "#!T!text!", "#!C!text!", "#!B!text!", "#!PR!text!", "#!PK!text!", "#!W!text!", "#!FG!text!", "#!SL!text!", "#!BK!text!"]], ["Gel Satin", "Gel and glass", ["#?R?text?", "#?O?text?", "#?GL?text?", "#?Y?text?", "#?L?text?", "#?G?text?", "#?TU?text?", "#?T?text?", "#?C?text?", "#?B?text?", "#?PR?text?", "#?PK?text?", "#?W?text?", "#?FG?text?", "#?SL?text?", "#?BK?text?"]], ["Gel Series", "Tickets, tags and keys", ["%1%B%text%##", "%2%B%text%##", "%3%B%text%##", "%4%B%text%##", "%5%B%text%##", "%6%B%text%##", "%7%B%text%##", "%8%B%text%##", "%9%B%text%##", "%10%B%text%##", "%11%B%text%##", "%12%B%text%##", "%13%B%text%##", "%14%B%text%##", "%15%B%text%##", "%16%B%text%##", "%17%B%text%##", "%18%B%text%##", "%19%B%text%##", "%20%B%text%##"]], ["Gel Speech", "Tickets, tags and keys", ["^^R^text^^", "^^O^text^^", "^^GL^text^^", "^^Y^text^^", "^^L^text^^", "^^G^text^^", "^^TU^text^^", "^^T^text^^", "^^C^text^^", "^^B^text^^", "^^PR^text^^", "^^PK^text^^", "^^W^text^^", "^^FG^text^^", "^^SL^text^^", "^^BK^text^^"]], ["Gel Beacons", "Tickets, tags and keys", ["=+Y+=text", "=+R+=text", "=+G+=text", "=+C+=text", "=+B+=text", "=+V+=text", "=+P+=text", "=+O+=text", "=+MG+=text", "=+LM+=text", "=+AQ+=text", "=+SL+=text"]], ["Gel Tickets", "Tickets, tags and keys", ["!!R!text!!", "!!O!text!!", "!!GL!text!!", "!!Y!text!!", "!!L!text!!", "!!G!text!!", "!!TU!text!!", "!!T!text!!", "!!C!text!!", "!!B!text!!", "!!PR!text!!", "!!PK!text!!", "!!W!text!!", "!!FG!text!!", "!!SL!text!!", "!!BK!text!!"]], ["Gel Arrows", "Tickets, tags and keys", ["??R?text??", "??O?text??", "??GL?text??", "??Y?text??", "??L?text??", "??G?text??", "??TU?text??", "??T?text??", "??C?text??", "??B?text??", "??PR?text??", "??PK?text??", "??W?text??", "??FG?text??", "??SL?text??", "??BK?text??"]], ["Gel Dogears", "Tickets, tags and keys", [",,R,text,,", ",,O,text,,", ",,GL,text,,", ",,Y,text,,", ",,L,text,,", ",,G,text,,", ",,TU,text,,", ",,T,text,,", ",,C,text,,", ",,B,text,,", ",,PR,text,,", ",,PK,text,,", ",,W,text,,", ",,FG,text,,", ",,SL,text,,", ",,BK,text,,"]], ["Gel Keycaps", "Tickets, tags and keys", ["__R_text__", "__O_text__", "__GL_text__", "__Y_text__", "__L_text__", "__G_text__", "__TU_text__", "__T_text__", "__C_text__", "__B_text__", "__PR_text__", "__PK_text__", "__W_text__", "__FG_text__", "__SL_text__", "__BK_text__"]], ["Aero Chips", "Aero chips", ["++R+text++", "++O+text++", "++GL+text++", "++Y+text++", "++L+text++", "++G+text++", "++TU+text++", "++T+text++", "++C+text++", "++B+text++", "++PR+text++", "++PK+text++", "++SL+text++", "++W+text++", "++FG+text++", "++BK+text++"]], ["Aero Glass Chips", "Aero chips", ["++R=text++", "++O=text++", "++GL=text++", "++Y=text++", "++L=text++", "++G=text++", "++TU=text++", "++T=text++", "++C=text++", "++B=text++", "++PR=text++", "++PK=text++", "++SL=text++", "++W=text++", "++FG=text++", "++BK=text++"]], ["Aero Orb Chips", "Aero chips", ["++R*text++", "++O*text++", "++GL*text++", "++Y*text++", "++L*text++", "++G*text++", "++TU*text++", "++T*text++", "++C*text++", "++B*text++", "++PR*text++", "++PK*text++", "++SL*text++", "++W*text++", "++FG*text++", "++BK*text++"]], ["Aero Glow Chips", "Aero chips", ["++R^text++", "++O^text++", "++GL^text++", "++Y^text++", "++L^text++", "++G^text++", "++TU^text++", "++T^text++", "++C^text++", "++B^text++", "++PR^text++", "++PK^text++", "++SL^text++", "++W^text++", "++FG^text++", "++BK^text++"]], ["Aero Ring Chips", "Aero chips", ["++R:text++", "++O:text++", "++GL:text++", "++Y:text++", "++L:text++", "++G:text++", "++TU:text++", "++T:text++", "++C:text++", "++B:text++", "++PR:text++", "++PK:text++", "++SL:text++", "++W:text++", "++FG:text++", "++BK:text++"]], ["Aero Bubble Chips", "Aero chips", ["++R!text++", "++O!text++", "++GL!text++", "++Y!text++", "++L!text++", "++G!text++", "++TU!text++", "++T!text++", "++C!text++", "++B!text++", "++PR!text++", "++PK!text++", "++SL!text++", "++W!text++", "++FG!text++", "++BK!text++"]], ["Aero Toast Chips", "Aero chips", ["++R~text++", "++O~text++", "++GL~text++", "++Y~text++", "++L~text++", "++G~text++", "++TU~text++", "++T~text++", "++C~text++", "++B~text++", "++PR~text++", "++PK~text++", "++SL~text++", "++W~text++", "++FG~text++", "++BK~text++"]], ["Aero Notice Chips", "Aero chips", ["++R%text++", "++O%text++", "++GL%text++", "++Y%text++", "++L%text++", "++G%text++", "++TU%text++", "++T%text++", "++C%text++", "++B%text++", "++PR%text++", "++PK%text++", "++SL%text++", "++W%text++", "++FG%text++", "++BK%text++"]], ["Aero Mark Chips", "Aero marks", ["++R?text++", "++O?text++", "++GL?text++", "++Y?text++", "++L?text++", "++G?text++", "++TU?text++", "++T?text++", "++C?text++", "++B?text++", "++PR?text++", "++PK?text++", "++SL?text++", "++W?text++", "++FG?text++", "++BK?text++"]], ["Check Mark Chips", "Aero marks", ["++R$text++", "++O$text++", "++GL$text++", "++Y$text++", "++L$text++", "++G$text++", "++TU$text++", "++T$text++", "++C$text++", "++B$text++", "++PR$text++", "++PK$text++", "++W$text++", "++FG$text++", "++SL$text++", "++BK$text++"]], ["Pushpin Mark Chips", "Aero marks", ["++R'text++", "++O'text++", "++GL'text++", "++Y'text++", "++L'text++", "++G'text++", "++TU'text++", "++T'text++", "++C'text++", "++B'text++", "++PR'text++", "++PK'text++", "++W'text++", "++FG'text++", "++SL'text++", "++BK'text++"]], ["Ruler Mark Chips", "Aero marks", ["++R|text++", "++O|text++", "++GL|text++", "++Y|text++", "++L|text++", "++G|text++", "++TU|text++", "++T|text++", "++C|text++", "++B|text++", "++PR|text++", "++PK|text++", "++W|text++", "++FG|text++", "++SL|text++", "++BK|text++"]], ["Price Tag Mark Chips", "Aero marks", ["++R<text++", "++O<text++", "++GL<text++", "++Y<text++", "++L<text++", "++G<text++", "++TU<text++", "++T<text++", "++C<text++", "++B<text++", "++PR<text++", "++PK<text++", "++W<text++", "++FG<text++", "++SL<text++", "++BK<text++"]], ["Arrow Mark Chips", "Aero marks", ["++R>text++", "++O>text++", "++GL>text++", "++Y>text++", "++L>text++", "++G>text++", "++TU>text++", "++T>text++", "++C>text++", "++B>text++", "++PR>text++", "++PK>text++", "++W>text++", "++FG>text++", "++SL>text++", "++BK>text++"]], ["Bookmark Mark Chips", "Aero marks", ["++R(text++", "++O(text++", "++GL(text++", "++Y(text++", "++L(text++", "++G(text++", "++TU(text++", "++T(text++", "++C(text++", "++B(text++", "++PR(text++", "++PK(text++", "++W(text++", "++FG(text++", "++SL(text++", "++BK(text++"]], ["Dog-ear Mark Chips", "Aero marks", ["++R)text++", "++O)text++", "++GL)text++", "++Y)text++", "++L)text++", "++G)text++", "++TU)text++", "++T)text++", "++C)text++", "++B)text++", "++PR)text++", "++PK)text++", "++W)text++", "++FG)text++", "++SL)text++", "++BK)text++"]], ["Bracket Mark Chips", "Aero marks", ["++R[text++", "++O[text++", "++GL[text++", "++Y[text++", "++L[text++", "++G[text++", "++TU[text++", "++T[text++", "++C[text++", "++B[text++", "++PR[text++", "++PK[text++", "++W[text++", "++FG[text++", "++SL[text++", "++BK[text++"]], ["Crop Mark Chips", "Aero marks", ["++R]text++", "++O]text++", "++GL]text++", "++Y]text++", "++L]text++", "++G]text++", "++TU]text++", "++T]text++", "++C]text++", "++B]text++", "++PR]text++", "++PK]text++", "++W]text++", "++FG]text++", "++SL]text++", "++BK]text++"]], ["Stamp Mark Chips", "Aero marks", ["++R{text++", "++O{text++", "++GL{text++", "++Y{text++", "++L{text++", "++G{text++", "++TU{text++", "++T{text++", "++C{text++", "++B{text++", "++PR{text++", "++PK{text++", "++W{text++", "++FG{text++", "++SL{text++", "++BK{text++"]], ["Squiggle Mark Chips", "Aero marks", ["++R}text++", "++O}text++", "++GL}text++", "++Y}text++", "++L}text++", "++G}text++", "++TU}text++", "++T}text++", "++C}text++", "++B}text++", "++PR}text++", "++PK}text++", "++W}text++", "++FG}text++", "++SL}text++", "++BK}text++"]], ["Quote Mark Chips", "Aero marks", ["++R\"text++", "++O\"text++", "++GL\"text++", "++Y\"text++", "++L\"text++", "++G\"text++", "++TU\"text++", "++T\"text++", "++C\"text++", "++B\"text++", "++PR\"text++", "++PK\"text++", "++W\"text++", "++FG\"text++", "++SL\"text++", "++BK\"text++"]], ["Star Mark Chips", "Aero marks", ["++R1text++", "++O1text++", "++GL1text++", "++Y1text++", "++L1text++", "++G1text++", "++TU1text++", "++T1text++", "++C1text++", "++B1text++", "++PR1text++", "++PK1text++", "++W1text++", "++FG1text++", "++SL1text++", "++BK1text++"]], ["Circled Mark Chips", "Aero marks", ["++R2text++", "++O2text++", "++GL2text++", "++Y2text++", "++L2text++", "++G2text++", "++TU2text++", "++T2text++", "++C2text++", "++B2text++", "++PR2text++", "++PK2text++", "++W2text++", "++FG2text++", "++SL2text++", "++BK2text++"]], ["Ticket Punch Mark Chips", "Aero marks", ["++R3text++", "++O3text++", "++GL3text++", "++Y3text++", "++L3text++", "++G3text++", "++TU3text++", "++T3text++", "++C3text++", "++B3text++", "++PR3text++", "++PK3text++", "++W3text++", "++FG3text++", "++SL3text++", "++BK3text++"]], ["Marker Band Chips", "Aero marks", ["++R4text++", "++O4text++", "++GL4text++", "++Y4text++", "++L4text++", "++G4text++", "++TU4text++", "++T4text++", "++C4text++", "++B4text++", "++PR4text++", "++PK4text++", "++W4text++", "++FG4text++", "++SL4text++", "++BK4text++"]], ["Double Rule Chips", "Aero chips", ["++R5text++", "++O5text++", "++GL5text++", "++Y5text++", "++L5text++", "++G5text++", "++TU5text++", "++T5text++", "++C5text++", "++B5text++", "++PR5text++", "++PK5text++", "++W5text++", "++FG5text++", "++SL5text++", "++BK5text++"]], ["Brush Wash Chips", "Aero chips", ["++R6text++", "++O6text++", "++GL6text++", "++Y6text++", "++L6text++", "++G6text++", "++TU6text++", "++T6text++", "++C6text++", "++B6text++", "++PR6text++", "++PK6text++", "++W6text++", "++FG6text++", "++SL6text++", "++BK6text++"]], ["Neon Marker Chips", "Aero marks", ["++R7text++", "++O7text++", "++GL7text++", "++Y7text++", "++L7text++", "++G7text++", "++TU7text++", "++T7text++", "++C7text++", "++B7text++", "++PR7text++", "++PK7text++", "++W7text++", "++FG7text++", "++SL7text++", "++BK7text++"]], ["Pencil Shade Chips", "Aero chips", ["++R8text++", "++O8text++", "++GL8text++", "++Y8text++", "++L8text++", "++G8text++", "++TU8text++", "++T8text++", "++C8text++", "++B8text++", "++PR8text++", "++PK8text++", "++W8text++", "++FG8text++", "++SL8text++", "++BK8text++"]], ["Torn Strip Chips", "Aero chips", ["++R9text++", "++O9text++", "++GL9text++", "++Y9text++", "++L9text++", "++G9text++", "++TU9text++", "++T9text++", "++C9text++", "++B9text++", "++PR9text++", "++PK9text++", "++W9text++", "++FG9text++", "++SL9text++", "++BK9text++"]], ["Spotlight Chips", "Aero chips", ["++R0text++", "++O0text++", "++GL0text++", "++Y0text++", "++L0text++", "++G0text++", "++TU0text++", "++T0text++", "++C0text++", "++B0text++", "++PR0text++", "++PK0text++", "++W0text++", "++FG0text++", "++SL0text++", "++BK0text++"]], ["Selection Bar Chips", "Aero chips", ["++R==text++", "++O==text++", "++GL==text++", "++Y==text++", "++L==text++", "++G==text++", "++TU==text++", "++T==text++", "++C==text++", "++B==text++", "++PR==text++", "++PK==text++", "++W==text++", "++FG==text++", "++SL==text++", "++BK==text++"]], ["Strike Marker Chips", "Aero marks", ["++R~~text++", "++O~~text++", "++GL~~text++", "++Y~~text++", "++L~~text++", "++G~~text++", "++TU~~text++", "++T~~text++", "++C~~text++", "++B~~text++", "++PR~~text++", "++PK~~text++", "++W~~text++", "++FG~~text++", "++SL~~text++", "++BK~~text++"]], ["Halftone Dots Chips", "Aero chips", ["++R^^text++", "++O^^text++", "++GL^^text++", "++Y^^text++", "++L^^text++", "++G^^text++", "++TU^^text++", "++T^^text++", "++C^^text++", "++B^^text++", "++PR^^text++", "++PK^^text++", "++W^^text++", "++FG^^text++", "++SL^^text++", "++BK^^text++"]], ["Fade Swipe Chips", "Aero chips", ["++R!!text++", "++O!!text++", "++GL!!text++", "++Y!!text++", "++L!!text++", "++G!!text++", "++TU!!text++", "++T!!text++", "++C!!text++", "++B!!text++", "++PR!!text++", "++PK!!text++", "++W!!text++", "++FG!!text++", "++SL!!text++", "++BK!!text++"]], ["Chalk Smudge Chips", "Aero chips", ["++R%%text++", "++O%%text++", "++GL%%text++", "++Y%%text++", "++L%%text++", "++G%%text++", "++TU%%text++", "++T%%text++", "++C%%text++", "++B%%text++", "++PR%%text++", "++PK%%text++", "++W%%text++", "++FG%%text++", "++SL%%text++", "++BK%%text++"]], ["Scribble Fill Chips", "Aero chips", ["++R??text++", "++O??text++", "++GL??text++", "++Y??text++", "++L??text++", "++G??text++", "++TU??text++", "++T??text++", "++C??text++", "++B??text++", "++PR??text++", "++PK??text++", "++W??text++", "++FG??text++", "++SL??text++", "++BK??text++"]], ["Double Marker Chips", "Aero marks", ["++R##text++", "++O##text++", "++GL##text++", "++Y##text++", "++L##text++", "++G##text++", "++TU##text++", "++T##text++", "++C##text++", "++B##text++", "++PR##text++", "++PK##text++", "++W##text++", "++FG##text++", "++SL##text++", "++BK##text++"]], ["Ink Bleed Chips", "Aero chips", ["++R..text++", "++O..text++", "++GL..text++", "++Y..text++", "++L..text++", "++G..text++", "++TU..text++", "++T..text++", "++C..text++", "++B..text++", "++PR..text++", "++PK..text++", "++W..text++", "++FG..text++", "++SL..text++", "++BK..text++"]], ["Dot Pill Chips", "Aero chips", ["++R--text++", "++O--text++", "++GL--text++", "++Y--text++", "++L--text++", "++G--text++", "++TU--text++", "++T--text++", "++C--text++", "++B--text++", "++PR--text++", "++PK--text++", "++W--text++", "++FG--text++", "++SL--text++", "++BK--text++"]], ["Corner Frame Chips", "Aero chips", ["++R,,text++", "++O,,text++", "++GL,,text++", "++Y,,text++", "++L,,text++", "++G,,text++", "++TU,,text++", "++T,,text++", "++C,,text++", "++B,,text++", "++PR,,text++", "++PK,,text++", "++W,,text++", "++FG,,text++", "++SL,,text++", "++BK,,text++"]], ["Wave Glow Chips", "Aero chips", ["++R||text++", "++O||text++", "++GL||text++", "++Y||text++", "++L||text++", "++G||text++", "++TU||text++", "++T||text++", "++C||text++", "++B||text++", "++PR||text++", "++PK||text++", "++W||text++", "++FG||text++", "++SL||text++", "++BK||text++"]], ["Ribbon Banner Chips", "Aero chips", ["++R<<text++", "++O<<text++", "++GL<<text++", "++Y<<text++", "++L<<text++", "++G<<text++", "++TU<<text++", "++T<<text++", "++C<<text++", "++B<<text++", "++PR<<text++", "++PK<<text++", "++W<<text++", "++FG<<text++", "++SL<<text++", "++BK<<text++"]], ["Hand Box Chips", "Aero chips", ["++R>>text++", "++O>>text++", "++GL>>text++", "++Y>>text++", "++L>>text++", "++G>>text++", "++TU>>text++", "++T>>text++", "++C>>text++", "++B>>text++", "++PR>>text++", "++PK>>text++", "++W>>text++", "++FG>>text++", "++SL>>text++", "++BK>>text++"]], ["Dotted Pen Chips", "Aero chips", ["++R((text++", "++O((text++", "++GL((text++", "++Y((text++", "++L((text++", "++G((text++", "++TU((text++", "++T((text++", "++C((text++", "++B((text++", "++PR((text++", "++PK((text++", "++W((text++", "++FG((text++", "++SL((text++", "++BK((text++"]], ["Sunrise Wash Chips", "Aero chips", ["++R))text++", "++O))text++", "++GL))text++", "++Y))text++", "++L))text++", "++G))text++", "++TU))text++", "++T))text++", "++C))text++", "++B))text++", "++PR))text++", "++PK))text++", "++W))text++", "++FG))text++", "++SL))text++", "++BK))text++"]], ["Magnifier Chips", "Aero chips", ["++R\"\"text++", "++O\"\"text++", "++GL\"\"text++", "++Y\"\"text++", "++L\"\"text++", "++G\"\"text++", "++TU\"\"text++", "++T\"\"text++", "++C\"\"text++", "++B\"\"text++", "++PR\"\"text++", "++PK\"\"text++", "++W\"\"text++", "++FG\"\"text++", "++SL\"\"text++", "++BK\"\"text++"]], ["Crayon Chips", "Aero chips", ["++R''text++", "++O''text++", "++GL''text++", "++Y''text++", "++L''text++", "++G''text++", "++TU''text++", "++T''text++", "++C''text++", "++B''text++", "++PR''text++", "++PK''text++", "++W''text++", "++FG''text++", "++SL''text++", "++BK''text++"]], ["Felt Dashes Chips", "Aero chips", ["++R]]text++", "++O]]text++", "++GL]]text++", "++Y]]text++", "++L]]text++", "++G]]text++", "++TU]]text++", "++T]]text++", "++C]]text++", "++B]]text++", "++PR]]text++", "++PK]]text++", "++W]]text++", "++FG]]text++", "++SL]]text++", "++BK]]text++"]], ["Blueprint Grid Chips", "Aero chips", ["++R}}text++", "++O}}text++", "++GL}}text++", "++Y}}text++", "++L}}text++", "++G}}text++", "++TU}}text++", "++T}}text++", "++C}}text++", "++B}}text++", "++PR}}text++", "++PK}}text++", "++W}}text++", "++FG}}text++", "++SL}}text++", "++BK}}text++"]], ["Paint Roller Chips", "Aero chips", ["++R::text++", "++O::text++", "++GL::text++", "++Y::text++", "++L::text++", "++G::text++", "++TU::text++", "++T::text++", "++C::text++", "++B::text++", "++PR::text++", "++PK::text++", "++W::text++", "++FG::text++", "++SL::text++", "++BK::text++"]], ["Pixel Blocks Chips", "Aero chips", ["++R//text++", "++O//text++", "++GL//text++", "++Y//text++", "++L//text++", "++G//text++", "++TU//text++", "++T//text++", "++C//text++", "++B//text++", "++PR//text++", "++PK//text++", "++W//text++", "++FG//text++", "++SL//text++", "++BK//text++"]], ["Sticky Tint Chips", "Aero chips", ["++R;;text++", "++O;;text++", "++GL;;text++", "++Y;;text++", "++L;;text++", "++G;;text++", "++TU;;text++", "++T;;text++", "++C;;text++", "++B;;text++", "++PR;;text++", "++PK;;text++", "++W;;text++", "++FG;;text++", "++SL;;text++", "++BK;;text++"]], ["Spray Glow Chips", "Aero chips", ["++R**text++", "++O**text++", "++GL**text++", "++Y**text++", "++L**text++", "++G**text++", "++TU**text++", "++T**text++", "++C**text++", "++B**text++", "++PR**text++", "++PK**text++", "++W**text++", "++FG**text++", "++SL**text++", "++BK**text++"]], ["Ink Blot Chips", "Aero chips", ["++R__text++", "++O__text++", "++GL__text++", "++Y__text++", "++L__text++", "++G__text++", "++TU__text++", "++T__text++", "++C__text++", "++B__text++", "++PR__text++", "++PK__text++", "++W__text++", "++FG__text++", "++SL__text++", "++BK__text++"]], ["Foil Bar Chips", "Aero chips", ["++R&&text++", "++O&&text++", "++GL&&text++", "++Y&&text++", "++L&&text++", "++G&&text++", "++TU&&text++", "++T&&text++", "++C&&text++", "++B&&text++", "++PR&&text++", "++PK&&text++", "++W&&text++", "++FG&&text++", "++SL&&text++", "++BK&&text++"]], ["Neon Tube Underline Chips", "Aero chips", ["++R@@text++", "++O@@text++", "++GL@@text++", "++Y@@text++", "++L@@text++", "++G@@text++", "++TU@@text++", "++T@@text++", "++C@@text++", "++B@@text++", "++PR@@text++", "++PK@@text++", "++W@@text++", "++FG@@text++", "++SL@@text++", "++BK@@text++"]], ["Watercolor Chips", "Aero chips", ["++R=]text++", "++O=]text++", "++GL=]text++", "++Y=]text++", "++L=]text++", "++G=]text++", "++TU=]text++", "++T=]text++", "++C=]text++", "++B=]text++", "++PR=]text++", "++PK=]text++", "++W=]text++", "++FG=]text++", "++SL=]text++", "++BK=]text++"]], ["Pointer Marker Chips", "Aero marks", ["++R~]text++", "++O~]text++", "++GL~]text++", "++Y~]text++", "++L~]text++", "++G~]text++", "++TU~]text++", "++T~]text++", "++C~]text++", "++B~]text++", "++PR~]text++", "++PK~]text++", "++W~]text++", "++FG~]text++", "++SL~]text++", "++BK~]text++"]], ["Fluorescent Tape Chips", "Aero chips", ["++R^]text++", "++O^]text++", "++GL^]text++", "++Y^]text++", "++L^]text++", "++G^]text++", "++TU^]text++", "++T^]text++", "++C^]text++", "++B^]text++", "++PR^]text++", "++PK^]text++", "++W^]text++", "++FG^]text++", "++SL^]text++", "++BK^]text++"]], ["Lasso Loop Chips", "Aero chips", ["++R!]text++", "++O!]text++", "++GL!]text++", "++Y!]text++", "++L!]text++", "++G!]text++", "++TU!]text++", "++T!]text++", "++C!]text++", "++B!]text++", "++PR!]text++", "++PK!]text++", "++W!]text++", "++FG!]text++", "++SL!]text++", "++BK!]text++"]], ["Glitter Chips", "Aero chips", ["++R%]text++", "++O%]text++", "++GL%]text++", "++Y%]text++", "++L%]text++", "++G%]text++", "++TU%]text++", "++T%]text++", "++C%]text++", "++B%]text++", "++PR%]text++", "++PK%]text++", "++W%]text++", "++FG%]text++", "++SL%]text++", "++BK%]text++"]], ["Stained Glass Chips", "Aero chips", ["++R?]text++", "++O?]text++", "++GL?]text++", "++Y?]text++", "++L?]text++", "++G?]text++", "++TU?]text++", "++T?]text++", "++C?]text++", "++B?]text++", "++PR?]text++", "++PK?]text++", "++W?]text++", "++FG?]text++", "++SL?]text++", "++BK?]text++"]], ["Frosted Label Chips", "Aero chips", ["++R*]text++", "++O*]text++", "++GL*]text++", "++Y*]text++", "++L*]text++", "++G*]text++", "++TU*]text++", "++T*]text++", "++C*]text++", "++B*]text++", "++PR*]text++", "++PK*]text++", "++W*]text++", "++FG*]text++", "++SL*]text++", "++BK*]text++"]], ["Ruled Line Chips", "Aero chips", ["++R#]text++", "++O#]text++", "++GL#]text++", "++Y#]text++", "++L#]text++", "++G#]text++", "++TU#]text++", "++T#]text++", "++C#]text++", "++B#]text++", "++PR#]text++", "++PK#]text++", "++W#]text++", "++FG#]text++", "++SL#]text++", "++BK#]text++"]], ["Ink Splatter Chips", "Aero chips", ["++R-]text++", "++O-]text++", "++GL-]text++", "++Y-]text++", "++L-]text++", "++G-]text++", "++TU-]text++", "++T-]text++", "++C-]text++", "++B-]text++", "++PR-]text++", "++PK-]text++", "++W-]text++", "++FG-]text++", "++SL-]text++", "++BK-]text++"]], ["Rubber Stamp Chips", "Aero marks", ["++R/]text++", "++O/]text++", "++GL/]text++", "++Y/]text++", "++L/]text++", "++G/]text++", "++TU/]text++", "++T/]text++", "++C/]text++", "++B/]text++", "++PR/]text++", "++PK/]text++", "++W/]text++", "++FG/]text++", "++SL/]text++", "++BK/]text++"]], ["Gradient Marker Chips", "Aero marks", ["++R:]text++", "++O:]text++", "++GL:]text++", "++Y:]text++", "++L:]text++", "++G:]text++", "++TU:]text++", "++T:]text++", "++C:]text++", "++B:]text++", "++PR:]text++", "++PK:]text++", "++W:]text++", "++FG:]text++", "++SL:]text++", "++BK:]text++"]], ["Paper Cut-out Chips", "Aero chips", ["++R.]text++", "++O.]text++", "++GL.]text++", "++Y.]text++", "++L.]text++", "++G.]text++", "++TU.]text++", "++T.]text++", "++C.]text++", "++B.]text++", "++PR.]text++", "++PK.]text++", "++W.]text++", "++FG.]text++", "++SL.]text++", "++BK.]text++"]], ["Letterpress Chips", "Aero chips", ["++R,]text++", "++O,]text++", "++GL,]text++", "++Y,]text++", "++L,]text++", "++G,]text++", "++TU,]text++", "++T,]text++", "++C,]text++", "++B,]text++", "++PR,]text++", "++PK,]text++", "++W,]text++", "++FG,]text++", "++SL,]text++", "++BK,]text++"]], ["Scanner Beam Chips", "Aero chips", ["++R;]text++", "++O;]text++", "++GL;]text++", "++Y;]text++", "++L;]text++", "++G;]text++", "++TU;]text++", "++T;]text++", "++C;]text++", "++B;]text++", "++PR;]text++", "++PK;]text++", "++W;]text++", "++FG;]text++", "++SL;]text++", "++BK;]text++"]], ["Bubble Highlight Chips", "Aero chips", ["++R<]text++", "++O<]text++", "++GL<]text++", "++Y<]text++", "++L<]text++", "++G<]text++", "++TU<]text++", "++T<]text++", "++C<]text++", "++B<]text++", "++PR<]text++", "++PK<]text++", "++W<]text++", "++FG<]text++", "++SL<]text++", "++BK<]text++"]], ["Two-Tone Split Chips", "Aero chips", ["++R>]text++", "++O>]text++", "++GL>]text++", "++Y>]text++", "++L>]text++", "++G>]text++", "++TU>]text++", "++T>]text++", "++C>]text++", "++B>]text++", "++PR>]text++", "++PK>]text++", "++W>]text++", "++FG>]text++", "++SL>]text++", "++BK>]text++"]], ["Span Arrow Chips", "Aero chips", ["++R|]text++", "++O|]text++", "++GL|]text++", "++Y|]text++", "++L|]text++", "++G|]text++", "++TU|]text++", "++T|]text++", "++C|]text++", "++B|]text++", "++PR|]text++", "++PK|]text++", "++W|]text++", "++FG|]text++", "++SL|]text++", "++BK|]text++"]], ["Cloud Chips", "Aero chips", ["++R_]text++", "++O_]text++", "++GL_]text++", "++Y_]text++", "++L_]text++", "++G_]text++", "++TU_]text++", "++T_]text++", "++C_]text++", "++B_]text++", "++PR_]text++", "++PK_]text++", "++W_]text++", "++FG_]text++", "++SL_]text++", "++BK_]text++"]], ["Caution Stripes Chips", "Aero chips", ["++R+]text++", "++O+]text++", "++GL+]text++", "++Y+]text++", "++L+]text++", "++G+]text++", "++TU+]text++", "++T+]text++", "++C+]text++", "++B+]text++", "++PR+]text++", "++PK+]text++", "++W+]text++", "++FG+]text++", "++SL+]text++", "++BK+]text++"]], ["Droplets Chips", "Aero chips", ["++R$]text++", "++O$]text++", "++GL$]text++", "++Y$]text++", "++L$]text++", "++G$]text++", "++TU$]text++", "++T$]text++", "++C$]text++", "++B$]text++", "++PR$]text++", "++PK$]text++", "++W$]text++", "++FG$]text++", "++SL$]text++", "++BK$]text++"]], ["Offset Shadow Bar Chips", "Aero chips", ["++R)]text++", "++O)]text++", "++GL)]text++", "++Y)]text++", "++L)]text++", "++G)]text++", "++TU)]text++", "++T)]text++", "++C)]text++", "++B)]text++", "++PR)]text++", "++PK)]text++", "++W)]text++", "++FG)]text++", "++SL)]text++", "++BK)]text++"]], ["Chevron Wipe Chips", "Aero chips", ["++R}]text++", "++O}]text++", "++GL}]text++", "++Y}]text++", "++L}]text++", "++G}]text++", "++TU}]text++", "++T}]text++", "++C}]text++", "++B}]text++", "++PR}]text++", "++PK}]text++", "++W}]text++", "++FG}]text++", "++SL}]text++", "++BK}]text++"]], ["Stitched Patch Chips", "Aero chips", ["++R@]text++", "++O@]text++", "++GL@]text++", "++Y@]text++", "++L@]text++", "++G@]text++", "++TU@]text++", "++T@]text++", "++C@]text++", "++B@]text++", "++PR@]text++", "++PK@]text++", "++W@]text++", "++FG@]text++", "++SL@]text++", "++BK@]text++"]], ["Aurora Mesh Chips", "Aero chips", ["++R(]text++", "++O(]text++", "++GL(]text++", "++Y(]text++", "++L(]text++", "++G(]text++", "++TU(]text++", "++T(]text++", "++C(]text++", "++B(]text++", "++PR(]text++", "++PK(]text++", "++W(]text++", "++FG(]text++", "++SL(]text++", "++BK(]text++"]], ["Shine Wash Chips", "Aero chips", ["++R&]text++", "++O&]text++", "++GL&]text++", "++Y&]text++", "++L&]text++", "++G&]text++", "++TU&]text++", "++T&]text++", "++C&]text++", "++B&]text++", "++PR&]text++", "++PK&]text++", "++W&]text++", "++FG&]text++", "++SL&]text++", "++BK&]text++"]], ["Lower Wash Chips", "Aero chips", ["++R\"]text++", "++O\"]text++", "++GL\"]text++", "++Y\"]text++", "++L\"]text++", "++G\"]text++", "++TU\"]text++", "++T\"]text++", "++C\"]text++", "++B\"]text++", "++PR\"]text++", "++PK\"]text++", "++W\"]text++", "++FG\"]text++", "++SL\"]text++", "++BK\"]text++"]], ["Rim Light Chips", "Aero chips", ["++R']text++", "++O']text++", "++GL']text++", "++Y']text++", "++L']text++", "++G']text++", "++TU']text++", "++T']text++", "++C']text++", "++B']text++", "++PR']text++", "++PK']text++", "++W']text++", "++FG']text++", "++SL']text++", "++BK']text++"]], ["Glass Tab Chips", "Aero chips", ["++R{]text++", "++O{]text++", "++GL{]text++", "++Y{]text++", "++L{]text++", "++G{]text++", "++TU{]text++", "++T{]text++", "++C{]text++", "++B{]text++", "++PR{]text++", "++PK{]text++", "++W{]text++", "++FG{]text++", "++SL{]text++", "++BK{]text++"]], ["Split Capsule Chips", "Aero chips", ["++R1]text++", "++O1]text++", "++GL1]text++", "++Y1]text++", "++L1]text++", "++G1]text++", "++TU1]text++", "++T1]text++", "++C1]text++", "++B1]text++", "++PR1]text++", "++PK1]text++", "++W1]text++", "++FG1]text++", "++SL1]text++", "++BK1]text++"]], ["Specular Bead Chips", "Aero chips", ["++R2]text++", "++O2]text++", "++GL2]text++", "++Y2]text++", "++L2]text++", "++G2]text++", "++TU2]text++", "++T2]text++", "++C2]text++", "++B2]text++", "++PR2]text++", "++PK2]text++", "++W2]text++", "++FG2]text++", "++SL2]text++", "++BK2]text++"]], ["Light Sweep Chips", "Aero chips", ["++R3]text++", "++O3]text++", "++GL3]text++", "++Y3]text++", "++L3]text++", "++G3]text++", "++TU3]text++", "++T3]text++", "++C3]text++", "++B3]text++", "++PR3]text++", "++PK3]text++", "++W3]text++", "++FG3]text++", "++SL3]text++", "++BK3]text++"]], ["Mirror Floor Chips", "Aero chips", ["++R4]text++", "++O4]text++", "++GL4]text++", "++Y4]text++", "++L4]text++", "++G4]text++", "++TU4]text++", "++T4]text++", "++C4]text++", "++B4]text++", "++PR4]text++", "++PK4]text++", "++W4]text++", "++FG4]text++", "++SL4]text++", "++BK4]text++"]], ["Pearl Chips", "Aero chips", ["++R5]text++", "++O5]text++", "++GL5]text++", "++Y5]text++", "++L5]text++", "++G5]text++", "++TU5]text++", "++T5]text++", "++C5]text++", "++B5]text++", "++PR5]text++", "++PK5]text++", "++W5]text++", "++FG5]text++", "++SL5]text++", "++BK5]text++"]], ["Aqua Pinstripe Chips", "Aero chips", ["++R6]text++", "++O6]text++", "++GL6]text++", "++Y6]text++", "++L6]text++", "++G6]text++", "++TU6]text++", "++T6]text++", "++C6]text++", "++B6]text++", "++PR6]text++", "++PK6]text++", "++W6]text++", "++FG6]text++", "++SL6]text++", "++BK6]text++"]], ["Round Cap Chips", "Aero chips", ["++R7]text++", "++O7]text++", "++GL7]text++", "++Y7]text++", "++L7]text++", "++G7]text++", "++TU7]text++", "++T7]text++", "++C7]text++", "++B7]text++", "++PR7]text++", "++PK7]text++", "++W7]text++", "++FG7]text++", "++SL7]text++", "++BK7]text++"]], ["Water Level Chips", "Aero chips", ["++R8]text++", "++O8]text++", "++GL8]text++", "++Y8]text++", "++L8]text++", "++G8]text++", "++TU8]text++", "++T8]text++", "++C8]text++", "++B8]text++", "++PR8]text++", "++PK8]text++", "++W8]text++", "++FG8]text++", "++SL8]text++", "++BK8]text++"]], ["Frost Glow Chips", "Aero chips", ["++R9]text++", "++O9]text++", "++GL9]text++", "++Y9]text++", "++L9]text++", "++G9]text++", "++TU9]text++", "++T9]text++", "++C9]text++", "++B9]text++", "++PR9]text++", "++PK9]text++", "++W9]text++", "++FG9]text++", "++SL9]text++", "++BK9]text++"]], ["Spotlight Chips", "Aero chips", ["++R0]text++", "++O0]text++", "++GL0]text++", "++Y0]text++", "++L0]text++", "++G0]text++", "++TU0]text++", "++T0]text++", "++C0]text++", "++B0]text++", "++PR0]text++", "++PK0]text++", "++W0]text++", "++FG0]text++", "++SL0]text++", "++BK0]text++"]], ["Ribbed Gloss Chips", "Aero chips", ["++R[]text++", "++O[]text++", "++GL[]text++", "++Y[]text++", "++L[]text++", "++G[]text++", "++TU[]text++", "++T[]text++", "++C[]text++", "++B[]text++", "++PR[]text++", "++PK[]text++", "++W[]text++", "++FG[]text++", "++SL[]text++", "++BK[]text++"]], ["Split Gel Bar Chips", "Aero chips", ["++R=)text++", "++O=)text++", "++GL=)text++", "++Y=)text++", "++L=)text++", "++G=)text++", "++TU=)text++", "++T=)text++", "++C=)text++", "++B=)text++", "++PR=)text++", "++PK=)text++", "++W=)text++", "++FG=)text++", "++SL=)text++", "++BK=)text++"]], ["Dome Shine Chips", "Aero chips", ["++R~)text++", "++O~)text++", "++GL~)text++", "++Y~)text++", "++L~)text++", "++G~)text++", "++TU~)text++", "++T~)text++", "++C~)text++", "++B~)text++", "++PR~)text++", "++PK~)text++", "++W~)text++", "++FG~)text++", "++SL~)text++", "++BK~)text++"]], ["Inner Ring Chips", "Aero chips", ["++R^)text++", "++O^)text++", "++GL^)text++", "++Y^)text++", "++L^)text++", "++G^)text++", "++TU^)text++", "++T^)text++", "++C^)text++", "++B^)text++", "++PR^)text++", "++PK^)text++", "++W^)text++", "++FG^)text++", "++SL^)text++", "++BK^)text++"]], ["Corner Glints Chips", "Aero chips", ["++R!)text++", "++O!)text++", "++GL!)text++", "++Y!)text++", "++L!)text++", "++G!)text++", "++TU!)text++", "++T!)text++", "++C!)text++", "++B!)text++", "++PR!)text++", "++PK!)text++", "++W!)text++", "++FG!)text++", "++SL!)text++", "++BK!)text++"]], ["Bevel Button Chips", "Aero chips", ["++R%)text++", "++O%)text++", "++GL%)text++", "++Y%)text++", "++L%)text++", "++G%)text++", "++TU%)text++", "++T%)text++", "++C%)text++", "++B%)text++", "++PR%)text++", "++PK%)text++", "++W%)text++", "++FG%)text++", "++SL%)text++", "++BK%)text++"]], ["Glossy Underline Chips", "Aero chips", ["++R?)text++", "++O?)text++", "++GL?)text++", "++Y?)text++", "++L?)text++", "++G?)text++", "++TU?)text++", "++T?)text++", "++C?)text++", "++B?)text++", "++PR?)text++", "++PK?)text++", "++W?)text++", "++FG?)text++", "++SL?)text++", "++BK?)text++"]], ["Halo Chips", "Aero chips", ["++R*)text++", "++O*)text++", "++GL*)text++", "++Y*)text++", "++L*)text++", "++G*)text++", "++TU*)text++", "++T*)text++", "++C*)text++", "++B*)text++", "++PR*)text++", "++PK*)text++", "++W*)text++", "++FG*)text++", "++SL*)text++", "++BK*)text++"]], ["Speech Pill Chips", "Aero chips", ["++R#)text++", "++O#)text++", "++GL#)text++", "++Y#)text++", "++L#)text++", "++G#)text++", "++TU#)text++", "++T#)text++", "++C#)text++", "++B#)text++", "++PR#)text++", "++PK#)text++", "++W#)text++", "++FG#)text++", "++SL#)text++", "++BK#)text++"]], ["Swallowtail Flag Chips", "Aero chips", ["++R-)text++", "++O-)text++", "++GL-)text++", "++Y-)text++", "++L-)text++", "++G-)text++", "++TU-)text++", "++T-)text++", "++C-)text++", "++B-)text++", "++PR-)text++", "++PK-)text++", "++W-)text++", "++FG-)text++", "++SL-)text++", "++BK-)text++"]], ["Gloss Card Chips", "Aero chips", ["++R/)text++", "++O/)text++", "++GL/)text++", "++Y/)text++", "++L/)text++", "++G/)text++", "++TU/)text++", "++T/)text++", "++C/)text++", "++B/)text++", "++PR/)text++", "++PK/)text++", "++W/)text++", "++FG/)text++", "++SL/)text++", "++BK/)text++"]], ["Dotted Gloss Chips", "Aero chips", ["++R:)text++", "++O:)text++", "++GL:)text++", "++Y:)text++", "++L:)text++", "++G:)text++", "++TU:)text++", "++T:)text++", "++C:)text++", "++B:)text++", "++PR:)text++", "++PK:)text++", "++W:)text++", "++FG:)text++", "++SL:)text++", "++BK:)text++"]], ["Fading Gloss Chips", "Aero chips", ["++R.)text++", "++O.)text++", "++GL.)text++", "++Y.)text++", "++L.)text++", "++G.)text++", "++TU.)text++", "++T.)text++", "++C.)text++", "++B.)text++", "++PR.)text++", "++PK.)text++", "++W.)text++", "++FG.)text++", "++SL.)text++", "++BK.)text++"]], ["Sparkle Pill Chips", "Aero chips", ["++R,)text++", "++O,)text++", "++GL,)text++", "++Y,)text++", "++L,)text++", "++G,)text++", "++TU,)text++", "++T,)text++", "++C,)text++", "++B,)text++", "++PR,)text++", "++PK,)text++", "++W,)text++", "++FG,)text++", "++SL,)text++", "++BK,)text++"]], ["Lens Chips", "Aero chips", ["++R;)text++", "++O;)text++", "++GL;)text++", "++Y;)text++", "++L;)text++", "++G;)text++", "++TU;)text++", "++T;)text++", "++C;)text++", "++B;)text++", "++PR;)text++", "++PK;)text++", "++W;)text++", "++FG;)text++", "++SL;)text++", "++BK;)text++"]], ["Cut Gem Chips", "Aero chips", ["++R&)text++", "++O&)text++", "++GL&)text++", "++Y&)text++", "++L&)text++", "++G&)text++", "++TU&)text++", "++T&)text++", "++C&)text++", "++B&)text++", "++PR&)text++", "++PK&)text++", "++W&)text++", "++FG&)text++", "++SL&)text++", "++BK&)text++"]], ["Double Stroke Chips", "Aero chips", ["++R=}text++", "++O=}text++", "++GL=}text++", "++Y=}text++", "++L=}text++", "++G=}text++", "++TU=}text++", "++T=}text++", "++C=}text++", "++B=}text++", "++PR=}text++", "++PK=}text++", "++W=}text++", "++FG=}text++", "++SL=}text++", "++BK=}text++"]], ["Chisel Tip Chips", "Aero chips", ["++R~}text++", "++O~}text++", "++GL~}text++", "++Y~}text++", "++L~}text++", "++G~}text++", "++TU~}text++", "++T~}text++", "++C~}text++", "++B~}text++", "++PR~}text++", "++PK~}text++", "++W~}text++", "++FG~}text++", "++SL~}text++", "++BK~}text++"]], ["Brush Ends Chips", "Aero chips", ["++R^}text++", "++O^}text++", "++GL^}text++", "++Y^}text++", "++L^}text++", "++G^}text++", "++TU^}text++", "++T^}text++", "++C^}text++", "++B^}text++", "++PR^}text++", "++PK^}text++", "++W^}text++", "++FG^}text++", "++SL^}text++", "++BK^}text++"]], ["Torn Ends Chips", "Aero chips", ["++R!}text++", "++O!}text++", "++GL!}text++", "++Y!}text++", "++L!}text++", "++G!}text++", "++TU!}text++", "++T!}text++", "++C!}text++", "++B!}text++", "++PR!}text++", "++PK!}text++", "++W!}text++", "++FG!}text++", "++SL!}text++", "++BK!}text++"]], ["Pencil Underline Chips", "Aero chips", ["++R%}text++", "++O%}text++", "++GL%}text++", "++Y%}text++", "++L%}text++", "++G%}text++", "++TU%}text++", "++T%}text++", "++C%}text++", "++B%}text++", "++PR%}text++", "++PK%}text++", "++W%}text++", "++FG%}text++", "++SL%}text++", "++BK%}text++"]], ["Dashed Marker Chips", "Aero marks", ["++R?}text++", "++O?}text++", "++GL?}text++", "++Y?}text++", "++L?}text++", "++G?}text++", "++TU?}text++", "++T?}text++", "++C?}text++", "++B?}text++", "++PR?}text++", "++PK?}text++", "++W?}text++", "++FG?}text++", "++SL?}text++", "++BK?}text++"]], ["Neon Marker Chips", "Aero marks", ["++R*}text++", "++O*}text++", "++GL*}text++", "++Y*}text++", "++L*}text++", "++G*}text++", "++TU*}text++", "++T*}text++", "++C*}text++", "++B*}text++", "++PR*}text++", "++PK*}text++", "++W*}text++", "++FG*}text++", "++SL*}text++", "++BK*}text++"]], ["Soft Wash Chips", "Aero chips", ["++R#}text++", "++O#}text++", "++GL#}text++", "++Y#}text++", "++L#}text++", "++G#}text++", "++TU#}text++", "++T#}text++", "++C#}text++", "++B#}text++", "++PR#}text++", "++PK#}text++", "++W#}text++", "++FG#}text++", "++SL#}text++", "++BK#}text++"]], ["Crossed Out Chips", "Aero chips", ["++R-}text++", "++O-}text++", "++GL-}text++", "++Y-}text++", "++L-}text++", "++G-}text++", "++TU-}text++", "++T-}text++", "++C-}text++", "++B-}text++", "++PR-}text++", "++PK-}text++", "++W-}text++", "++FG-}text++", "++SL-}text++", "++BK-}text++"]], ["Dog Ear Chips", "Aero chips", ["++R/}text++", "++O/}text++", "++GL/}text++", "++Y/}text++", "++L/}text++", "++G/}text++", "++TU/}text++", "++T/}text++", "++C/}text++", "++B/}text++", "++PR/}text++", "++PK/}text++", "++W/}text++", "++FG/}text++", "++SL/}text++", "++BK/}text++"]], ["Pinned Chips", "Aero chips", ["++R.}text++", "++O.}text++", "++GL.}text++", "++Y.}text++", "++L.}text++", "++G.}text++", "++TU.}text++", "++T.}text++", "++C.}text++", "++B.}text++", "++PR.}text++", "++PK.}text++", "++W.}text++", "++FG.}text++", "++SL.}text++", "++BK.}text++"]], ["Stamp Mark Chips", "Aero marks", ["++R,}text++", "++O,}text++", "++GL,}text++", "++Y,}text++", "++L,}text++", "++G,}text++", "++TU,}text++", "++T,}text++", "++C,}text++", "++B,}text++", "++PR,}text++", "++PK,}text++", "++W,}text++", "++FG,}text++", "++SL,}text++", "++BK,}text++"]], ["Triple Underline Chips", "Aero chips", ["++R;}text++", "++O;}text++", "++GL;}text++", "++Y;}text++", "++L;}text++", "++G;}text++", "++TU;}text++", "++T;}text++", "++C;}text++", "++B;}text++", "++PR;}text++", "++PK;}text++", "++W;}text++", "++FG;}text++", "++SL;}text++", "++BK;}text++"]], ["Bracket Edges Chips", "Aero chips", ["++R&}text++", "++O&}text++", "++GL&}text++", "++Y&}text++", "++L&}text++", "++G&}text++", "++TU&}text++", "++T&}text++", "++C&}text++", "++B&}text++", "++PR&}text++", "++PK&}text++", "++W&}text++", "++FG&}text++", "++SL&}text++", "++BK&}text++"]], ["Ink Blot Chips", "Aero chips", ["++R+}text++", "++O+}text++", "++GL+}text++", "++Y+}text++", "++L+}text++", "++G+}text++", "++TU+}text++", "++T+}text++", "++C+}text++", "++B+}text++", "++PR+}text++", "++PK+}text++", "++W+}text++", "++FG+}text++", "++SL+}text++", "++BK+}text++"]], ["Sweep Out Chips", "Aero chips", ["++R$}text++", "++O$}text++", "++GL$}text++", "++Y$}text++", "++L$}text++", "++G$}text++", "++TU$}text++", "++T$}text++", "++C$}text++", "++B$}text++", "++PR$}text++", "++PK$}text++", "++W$}text++", "++FG$}text++", "++SL$}text++", "++BK$}text++"]], ["Sweep In Chips", "Aero chips", ["++R@}text++", "++O@}text++", "++GL@}text++", "++Y@}text++", "++L@}text++", "++G@}text++", "++TU@}text++", "++T@}text++", "++C@}text++", "++B@}text++", "++PR@}text++", "++PK@}text++", "++W@}text++", "++FG@}text++", "++SL@}text++", "++BK@}text++"]], ["Candy Stripe Chips", "Aero chips", ["++R_}text++", "++O_}text++", "++GL_}text++", "++Y_}text++", "++L_}text++", "++G_}text++", "++TU_}text++", "++T_}text++", "++C_}text++", "++B_}text++", "++PR_}text++", "++PK_}text++", "++W_}text++", "++FG_}text++", "++SL_}text++", "++BK_}text++"]], ["Ruled Paper Chips", "Aero chips", ["++R1}text++", "++O1}text++", "++GL1}text++", "++Y1}text++", "++L1}text++", "++G1}text++", "++TU1}text++", "++T1}text++", "++C1}text++", "++B1}text++", "++PR1}text++", "++PK1}text++", "++W1}text++", "++FG1}text++", "++SL1}text++", "++BK1}text++"]], ["Graph Paper Chips", "Aero chips", ["++R2}text++", "++O2}text++", "++GL2}text++", "++Y2}text++", "++L2}text++", "++G2}text++", "++TU2}text++", "++T2}text++", "++C2}text++", "++B2}text++", "++PR2}text++", "++PK2}text++", "++W2}text++", "++FG2}text++", "++SL2}text++", "++BK2}text++"]], ["Dot Marker Chips", "Aero marks", ["++R3}text++", "++O3}text++", "++GL3}text++", "++Y3}text++", "++L3}text++", "++G3}text++", "++TU3}text++", "++T3}text++", "++C3}text++", "++B3}text++", "++PR3}text++", "++PK3}text++", "++W3}text++", "++FG3}text++", "++SL3}text++", "++BK3}text++"]], ["Zigzag Under Chips", "Aero chips", ["++R4}text++", "++O4}text++", "++GL4}text++", "++Y4}text++", "++L4}text++", "++G4}text++", "++TU4}text++", "++T4}text++", "++C4}text++", "++B4}text++", "++PR4}text++", "++PK4}text++", "++W4}text++", "++FG4}text++", "++SL4}text++", "++BK4}text++"]], ["Wavy Under Chips", "Aero chips", ["++R5}text++", "++O5}text++", "++GL5}text++", "++Y5}text++", "++L5}text++", "++G5}text++", "++TU5}text++", "++T5}text++", "++C5}text++", "++B5}text++", "++PR5}text++", "++PK5}text++", "++W5}text++", "++FG5}text++", "++SL5}text++", "++BK5}text++"]], ["Wavy Over Chips", "Aero chips", ["++R6}text++", "++O6}text++", "++GL6}text++", "++Y6}text++", "++L6}text++", "++G6}text++", "++TU6}text++", "++T6}text++", "++C6}text++", "++B6}text++", "++PR6}text++", "++PK6}text++", "++W6}text++", "++FG6}text++", "++SL6}text++", "++BK6}text++"]], ["Measure Ticks Chips", "Aero chips", ["++R7}text++", "++O7}text++", "++GL7}text++", "++Y7}text++", "++L7}text++", "++G7}text++", "++TU7}text++", "++T7}text++", "++C7}text++", "++B7}text++", "++PR7}text++", "++PK7}text++", "++W7}text++", "++FG7}text++", "++SL7}text++", "++BK7}text++"]], ["Arrow Right Chips", "Aero chips", ["++R=:text++", "++O=:text++", "++GL=:text++", "++Y=:text++", "++L=:text++", "++G=:text++", "++TU=:text++", "++T=:text++", "++C=:text++", "++B=:text++", "++PR=:text++", "++PK=:text++", "++W=:text++", "++FG=:text++", "++SL=:text++", "++BK=:text++"]], ["Arrow Left Chips", "Aero chips", ["++R~:text++", "++O~:text++", "++GL~:text++", "++Y~:text++", "++L~:text++", "++G~:text++", "++TU~:text++", "++T~:text++", "++C~:text++", "++B~:text++", "++PR~:text++", "++PK~:text++", "++W~:text++", "++FG~:text++", "++SL~:text++", "++BK~:text++"]], ["Hexagon Ends Chips", "Aero chips", ["++R^:text++", "++O^:text++", "++GL^:text++", "++Y^:text++", "++L^:text++", "++G^:text++", "++TU^:text++", "++T^:text++", "++C^:text++", "++B^:text++", "++PR^:text++", "++PK^:text++", "++W^:text++", "++FG^:text++", "++SL^:text++", "++BK^:text++"]], ["Round Tab Chips", "Aero chips", ["++R!:text++", "++O!:text++", "++GL!:text++", "++Y!:text++", "++L!:text++", "++G!:text++", "++TU!:text++", "++T!:text++", "++C!:text++", "++B!:text++", "++PR!:text++", "++PK!:text++", "++W!:text++", "++FG!:text++", "++SL!:text++", "++BK!:text++"]], ["Folder Tab Chips", "Aero chips", ["++R%:text++", "++O%:text++", "++GL%:text++", "++Y%:text++", "++L%:text++", "++G%:text++", "++TU%:text++", "++T%:text++", "++C%:text++", "++B%:text++", "++PR%:text++", "++PK%:text++", "++W%:text++", "++FG%:text++", "++SL%:text++", "++BK%:text++"]], ["Ribbon Notch Chips", "Aero chips", ["++R?:text++", "++O?:text++", "++GL?:text++", "++Y?:text++", "++L?:text++", "++G?:text++", "++TU?:text++", "++T?:text++", "++C?:text++", "++B?:text++", "++PR?:text++", "++PK?:text++", "++W?:text++", "++FG?:text++", "++SL?:text++", "++BK?:text++"]], ["Ticket Ends Chips", "Aero chips", ["++R*:text++", "++O*:text++", "++GL*:text++", "++Y*:text++", "++L*:text++", "++G*:text++", "++TU*:text++", "++T*:text++", "++C*:text++", "++B*:text++", "++PR*:text++", "++PK*:text++", "++W*:text++", "++FG*:text++", "++SL*:text++", "++BK*:text++"]], ["Pill Outline Chips", "Aero chips", ["++R#:text++", "++O#:text++", "++GL#:text++", "++Y#:text++", "++L#:text++", "++G#:text++", "++TU#:text++", "++T#:text++", "++C#:text++", "++B#:text++", "++PR#:text++", "++PK#:text++", "++W#:text++", "++FG#:text++", "++SL#:text++", "++BK#:text++"]], ["Offset Shadow Chips", "Aero chips", ["++R-:text++", "++O-:text++", "++GL-:text++", "++Y-:text++", "++L-:text++", "++G-:text++", "++TU-:text++", "++T-:text++", "++C-:text++", "++B-:text++", "++PR-:text++", "++PK-:text++", "++W-:text++", "++FG-:text++", "++SL-:text++", "++BK-:text++"]], ["Misprint Chips", "Aero chips", ["++R/:text++", "++O/:text++", "++GL/:text++", "++Y/:text++", "++L/:text++", "++G/:text++", "++TU/:text++", "++T/:text++", "++C/:text++", "++B/:text++", "++PR/:text++", "++PK/:text++", "++W/:text++", "++FG/:text++", "++SL/:text++", "++BK/:text++"]], ["Inset Frame Chips", "Aero chips", ["++R.:text++", "++O.:text++", "++GL.:text++", "++Y.:text++", "++L.:text++", "++G.:text++", "++TU.:text++", "++T.:text++", "++C.:text++", "++B.:text++", "++PR.:text++", "++PK.:text++", "++W.:text++", "++FG.:text++", "++SL.:text++", "++BK.:text++"]], ["Glow Underline Chips", "Aero chips", ["++R,:text++", "++O,:text++", "++GL,:text++", "++Y,:text++", "++L,:text++", "++G,:text++", "++TU,:text++", "++T,:text++", "++C,:text++", "++B,:text++", "++PR,:text++", "++PK,:text++", "++W,:text++", "++FG,:text++", "++SL,:text++", "++BK,:text++"]], ["Heavy Base Chips", "Aero chips", ["++R;:text++", "++O;:text++", "++GL;:text++", "++Y;:text++", "++L;:text++", "++G;:text++", "++TU;:text++", "++T;:text++", "++C;:text++", "++B;:text++", "++PR;:text++", "++PK;:text++", "++W;:text++", "++FG;:text++", "++SL;:text++", "++BK;:text++"]], ["Top Half Chips", "Aero chips", ["++R&:text++", "++O&:text++", "++GL&:text++", "++Y&:text++", "++L&:text++", "++G&:text++", "++TU&:text++", "++T&:text++", "++C&:text++", "++B&:text++", "++PR&:text++", "++PK&:text++", "++W&:text++", "++FG&:text++", "++SL&:text++", "++BK&:text++"]], ["Spot Corner Chips", "Aero chips", ["++R+:text++", "++O+:text++", "++GL+:text++", "++Y+:text++", "++L+:text++", "++G+:text++", "++TU+:text++", "++T+:text++", "++C+:text++", "++B+:text++", "++PR+:text++", "++PK+:text++", "++W+:text++", "++FG+:text++", "++SL+:text++", "++BK+:text++"]], ["Glass Marker Chips", "Aero marks", ["++R$:text++", "++O$:text++", "++GL$:text++", "++Y$:text++", "++L$:text++", "++G$:text++", "++TU$:text++", "++T$:text++", "++C$:text++", "++B$:text++", "++PR$:text++", "++PK$:text++", "++W$:text++", "++FG$:text++", "++SL$:text++", "++BK$:text++"]], ["Pen Dot Chips", "Aero chips", ["++R@:text++", "++O@:text++", "++GL@:text++", "++Y@:text++", "++L@:text++", "++G@:text++", "++TU@:text++", "++T@:text++", "++C@:text++", "++B@:text++", "++PR@:text++", "++PK@:text++", "++W@:text++", "++FG@:text++", "++SL@:text++", "++BK@:text++"]], ["Quote Bar Chips", "Aero chips", ["++R_:text++", "++O_:text++", "++GL_:text++", "++Y_:text++", "++L_:text++", "++G_:text++", "++TU_:text++", "++T_:text++", "++C_:text++", "++B_:text++", "++PR_:text++", "++PK_:text++", "++W_:text++", "++FG_:text++", "++SL_:text++", "++BK_:text++"]], ["Star Glint Chips", "Aero chips", ["++R1:text++", "++O1:text++", "++GL1:text++", "++Y1:text++", "++L1:text++", "++G1:text++", "++TU1:text++", "++T1:text++", "++C1:text++", "++B1:text++", "++PR1:text++", "++PK1:text++", "++W1:text++", "++FG1:text++", "++SL1:text++", "++BK1:text++"]], ["Rough Hand Chips", "Aero chips", ["++R2:text++", "++O2:text++", "++GL2:text++", "++Y2:text++", "++L2:text++", "++G2:text++", "++TU2:text++", "++T2:text++", "++C2:text++", "++B2:text++", "++PR2:text++", "++PK2:text++", "++W2:text++", "++FG2:text++", "++SL2:text++", "++BK2:text++"]], ["Hatch Band Chips", "Aero chips", ["++R3:text++", "++O3:text++", "++GL3:text++", "++Y3:text++", "++L3:text++", "++G3:text++", "++TU3:text++", "++T3:text++", "++C3:text++", "++B3:text++", "++PR3:text++", "++PK3:text++", "++W3:text++", "++FG3:text++", "++SL3:text++", "++BK3:text++"]], ["Faded Ends Chips", "Aero chips", ["++R4:text++", "++O4:text++", "++GL4:text++", "++Y4:text++", "++L4:text++", "++G4:text++", "++TU4:text++", "++T4:text++", "++C4:text++", "++B4:text++", "++PR4:text++", "++PK4:text++", "++W4:text++", "++FG4:text++", "++SL4:text++", "++BK4:text++"]], ["Capsule Bar Chips", "Aero chips", ["++R5:text++", "++O5:text++", "++GL5:text++", "++Y5:text++", "++L5:text++", "++G5:text++", "++TU5:text++", "++T5:text++", "++C5:text++", "++B5:text++", "++PR5:text++", "++PK5:text++", "++W5:text++", "++FG5:text++", "++SL5:text++", "++BK5:text++"]], ["Ribbon Bar Chips", "Aero chips", ["++R6:text++", "++O6:text++", "++GL6:text++", "++Y6:text++", "++L6:text++", "++G6:text++", "++TU6:text++", "++T6:text++", "++C6:text++", "++B6:text++", "++PR6:text++", "++PK6:text++", "++W6:text++", "++FG6:text++", "++SL6:text++", "++BK6:text++"]], ["Sticker Mark Chips", "Aero marks", ["++R7:text++", "++O7:text++", "++GL7:text++", "++Y7:text++", "++L7:text++", "++G7:text++", "++TU7:text++", "++T7:text++", "++C7:text++", "++B7:text++", "++PR7:text++", "++PK7:text++", "++W7:text++", "++FG7:text++", "++SL7:text++", "++BK7:text++"]], ["Zipper Chips", "Aero chips", ["++R:(text++", "++O:(text++", "++GL:(text++", "++Y:(text++", "++L:(text++", "++G:(text++", "++TU:(text++", "++T:(text++", "++C:(text++", "++B:(text++", "++PR:(text++", "++PK:(text++", "++W:(text++", "++FG:(text++", "++SL:(text++", "++BK:(text++"]], ["Battery Cell Chips", "Aero chips", ["++R.(text++", "++O.(text++", "++GL.(text++", "++Y.(text++", "++L.(text++", "++G.(text++", "++TU.(text++", "++T.(text++", "++C.(text++", "++B.(text++", "++PR.(text++", "++PK.(text++", "++W.(text++", "++FG.(text++", "++SL.(text++", "++BK.(text++"]], ["Wave Crest Chips", "Aero chips", ["++R=(text++", "++O=(text++", "++GL=(text++", "++Y=(text++", "++L=(text++", "++G=(text++", "++TU=(text++", "++T=(text++", "++C=(text++", "++B=(text++", "++PR=(text++", "++PK=(text++", "++W=(text++", "++FG=(text++", "++SL=(text++", "++BK=(text++"]], ["Clownfish Chips", "Aero chips", ["++R~(text++", "++O~(text++", "++GL~(text++", "++Y~(text++", "++L~(text++", "++G~(text++", "++TU~(text++", "++T~(text++", "++C~(text++", "++B~(text++", "++PR~(text++", "++PK~(text++", "++W~(text++", "++FG~(text++", "++SL~(text++", "++BK~(text++"]], ["Grass Road Chips", "Aero chips", ["++R^(text++", "++O^(text++", "++GL^(text++", "++Y^(text++", "++L^(text++", "++G^(text++", "++TU^(text++", "++T^(text++", "++C^(text++", "++B^(text++", "++PR^(text++", "++PK^(text++", "++W^(text++", "++FG^(text++", "++SL^(text++", "++BK^(text++"]], ["Title Bar Chips", "Aero chips", ["++R!(text++", "++O!(text++", "++GL!(text++", "++Y!(text++", "++L!(text++", "++G!(text++", "++TU!(text++", "++T!(text++", "++C!(text++", "++B!(text++", "++PR!(text++", "++PK!(text++", "++W!(text++", "++FG!(text++", "++SL!(text++", "++BK!(text++"]], ["Droplets Chips", "Aero chips", ["++R%(text++", "++O%(text++", "++GL%(text++", "++Y%(text++", "++L%(text++", "++G%(text++", "++TU%(text++", "++T%(text++", "++C%(text++", "++B%(text++", "++PR%(text++", "++PK%(text++", "++W%(text++", "++FG%(text++", "++SL%(text++", "++BK%(text++"]], ["Seashell Chips", "Aero chips", ["++R?(text++", "++O?(text++", "++GL?(text++", "++Y?(text++", "++L?(text++", "++G?(text++", "++TU?(text++", "++T?(text++", "++C?(text++", "++B?(text++", "++PR?(text++", "++PK?(text++", "++W?(text++", "++FG?(text++", "++SL?(text++", "++BK?(text++"]], ["Coral Reef Chips", "Aero chips", ["++R*(text++", "++O*(text++", "++GL*(text++", "++Y*(text++", "++L*(text++", "++G*(text++", "++TU*(text++", "++T*(text++", "++C*(text++", "++B*(text++", "++PR*(text++", "++PK*(text++", "++W*(text++", "++FG*(text++", "++SL*(text++", "++BK*(text++"]], ["Lily Pad Chips", "Aero chips", ["++R#(text++", "++O#(text++", "++GL#(text++", "++Y#(text++", "++L#(text++", "++G#(text++", "++TU#(text++", "++T#(text++", "++C#(text++", "++B#(text++", "++PR#(text++", "++PK#(text++", "++W#(text++", "++FG#(text++", "++SL#(text++", "++BK#(text++"]], ["Sun Glint Chips", "Aero chips", ["++R-(text++", "++O-(text++", "++GL-(text++", "++Y-(text++", "++L-(text++", "++G-(text++", "++TU-(text++", "++T-(text++", "++C-(text++", "++B-(text++", "++PR-(text++", "++PK-(text++", "++W-(text++", "++FG-(text++", "++SL-(text++", "++BK-(text++"]], ["Pebble Shore Chips", "Aero chips", ["++R/(text++", "++O/(text++", "++GL/(text++", "++Y/(text++", "++L/(text++", "++G/(text++", "++TU/(text++", "++T/(text++", "++C/(text++", "++B/(text++", "++PR/(text++", "++PK/(text++", "++W/(text++", "++FG/(text++", "++SL/(text++", "++BK/(text++"]], ["Sparkle Water Chips", "Aero chips", ["++R5(text++", "++O5(text++", "++GL5(text++", "++Y5(text++", "++L5(text++", "++G5(text++", "++TU5(text++", "++T5(text++", "++C5(text++", "++B5(text++", "++PR5(text++", "++PK5(text++", "++W5(text++", "++FG5(text++", "++SL5(text++", "++BK5(text++"]], ["City Skyline Chips", "Aero chips", ["++R6(text++", "++O6(text++", "++GL6(text++", "++Y6(text++", "++L6(text++", "++G6(text++", "++TU6(text++", "++T6(text++", "++C6(text++", "++B6(text++", "++PR6(text++", "++PK6(text++", "++W6(text++", "++FG6(text++", "++SL6(text++", "++BK6(text++"]], ["Ripple Pool Chips", "Aero chips", ["++R7(text++", "++O7(text++", "++GL7(text++", "++Y7(text++", "++L7(text++", "++G7(text++", "++TU7(text++", "++T7(text++", "++C7(text++", "++B7(text++", "++PR7(text++", "++PK7(text++", "++W7(text++", "++FG7(text++", "++SL7(text++", "++BK7(text++"]], ["Glass Arch Chips", "Aero chips", ["++R8(text++", "++O8(text++", "++GL8(text++", "++Y8(text++", "++L8(text++", "++G8(text++", "++TU8(text++", "++T8(text++", "++C8(text++", "++B8(text++", "++PR8(text++", "++PK8(text++", "++W8(text++", "++FG8(text++", "++SL8(text++", "++BK8(text++"]], ["Seaweed Chips", "Aero chips", ["++R9(text++", "++O9(text++", "++GL9(text++", "++Y9(text++", "++L9(text++", "++G9(text++", "++TU9(text++", "++T9(text++", "++C9(text++", "++B9(text++", "++PR9(text++", "++PK9(text++", "++W9(text++", "++FG9(text++", "++SL9(text++", "++BK9(text++"]], ["Goldfish Chips", "Aero chips", ["++R0(text++", "++O0(text++", "++GL0(text++", "++Y0(text++", "++L0(text++", "++G0(text++", "++TU0(text++", "++T0(text++", "++C0(text++", "++B0(text++", "++PR0(text++", "++PK0(text++", "++W0(text++", "++FG0(text++", "++SL0(text++", "++BK0(text++"]], ["Menu Arrow Chips", "Aero chips", ["++R+(text++", "++O+(text++", "++GL+(text++", "++Y+(text++", "++L+(text++", "++G+(text++", "++TU+(text++", "++T+(text++", "++C+(text++", "++B+(text++", "++PR+(text++", "++PK+(text++", "++W+(text++", "++FG+(text++", "++SL+(text++", "++BK+(text++"]], ["Film Road Chips", "Aero chips", ["++R$(text++", "++O$(text++", "++GL$(text++", "++Y$(text++", "++L$(text++", "++G$(text++", "++TU$(text++", "++T$(text++", "++C$(text++", "++B$(text++", "++PR$(text++", "++PK$(text++", "++W$(text++", "++FG$(text++", "++SL$(text++", "++BK$(text++"]], ["Cloud Sky Chips", "Aero chips", ["++R@(text++", "++O@(text++", "++GL@(text++", "++Y@(text++", "++L@(text++", "++G@(text++", "++TU@(text++", "++T@(text++", "++C@(text++", "++B@(text++", "++PR@(text++", "++PK@(text++", "++W@(text++", "++FG@(text++", "++SL@(text++", "++BK@(text++"]], ["Sunbeam Chips", "Aero chips", ["++R_(text++", "++O_(text++", "++GL_(text++", "++Y_(text++", "++L_(text++", "++G_(text++", "++TU_(text++", "++T_(text++", "++C_(text++", "++B_(text++", "++PR_(text++", "++PK_(text++", "++W_(text++", "++FG_(text++", "++SL_(text++", "++BK_(text++"]], ["Terrarium Chips", "Aero chips", ["++R1(text++", "++O1(text++", "++GL1(text++", "++Y1(text++", "++L1(text++", "++G1(text++", "++TU1(text++", "++T1(text++", "++C1(text++", "++B1(text++", "++PR1(text++", "++PK1(text++", "++W1(text++", "++FG1(text++", "++SL1(text++", "++BK1(text++"]], ["Bubble Water Chips", "Aero chips", ["++R2(text++", "++O2(text++", "++GL2(text++", "++Y2(text++", "++L2(text++", "++G2(text++", "++TU2(text++", "++T2(text++", "++C2(text++", "++B2(text++", "++PR2(text++", "++PK2(text++", "++W2(text++", "++FG2(text++", "++SL2(text++", "++BK2(text++"]], ["Gel Pad Chips", "Aero chips", ["++R3(text++", "++O3(text++", "++GL3(text++", "++Y3(text++", "++L3(text++", "++G3(text++", "++TU3(text++", "++T3(text++", "++C3(text++", "++B3(text++", "++PR3(text++", "++PK3(text++", "++W3(text++", "++FG3(text++", "++SL3(text++", "++BK3(text++"]], ["Folder Tab Chips", "Aero chips", ["++R4(text++", "++O4(text++", "++GL4(text++", "++Y4(text++", "++L4(text++", "++G4(text++", "++TU4(text++", "++T4(text++", "++C4(text++", "++B4(text++", "++PR4(text++", "++PK4(text++", "++W4(text++", "++FG4(text++", "++SL4(text++", "++BK4(text++"]], ["Cloud Wash Chips", "Aero chips", ["++R+)text++", "++O+)text++", "++GL+)text++", "++Y+)text++", "++L+)text++", "++G+)text++", "++TU+)text++", "++T+)text++", "++C+)text++", "++B+)text++", "++PR+)text++", "++PK+)text++", "++W+)text++", "++FG+)text++", "++SL+)text++", "++BK+)text++"]], ["Scroll Ends Chips", "Aero chips", ["++R$)text++", "++O$)text++", "++GL$)text++", "++Y$)text++", "++L$)text++", "++G$)text++", "++TU$)text++", "++T$)text++", "++C$)text++", "++B$)text++", "++PR$)text++", "++PK$)text++", "++W$)text++", "++FG$)text++", "++SL$)text++", "++BK$)text++"]], ["Cut Corners Chips", "Aero chips", ["++R@)text++", "++O@)text++", "++GL@)text++", "++Y@)text++", "++L@)text++", "++G@)text++", "++TU@)text++", "++T@)text++", "++C@)text++", "++B@)text++", "++PR@)text++", "++PK@)text++", "++W@)text++", "++FG@)text++", "++SL@)text++", "++BK@)text++"]], ["Brick Wall Chips", "Aero chips", ["++R_)text++", "++O_)text++", "++GL_)text++", "++Y_)text++", "++L_)text++", "++G_)text++", "++TU_)text++", "++T_)text++", "++C_)text++", "++B_)text++", "++PR_)text++", "++PK_)text++", "++W_)text++", "++FG_)text++", "++SL_)text++", "++BK_)text++"]], ["Slant Slab Chips", "Aero chips", ["++R1)text++", "++O1)text++", "++GL1)text++", "++Y1)text++", "++L1)text++", "++G1)text++", "++TU1)text++", "++T1)text++", "++C1)text++", "++B1)text++", "++PR1)text++", "++PK1)text++", "++W1)text++", "++FG1)text++", "++SL1)text++", "++BK1)text++"]], ["Band Under Chips", "Aero chips", ["++R2)text++", "++O2)text++", "++GL2)text++", "++Y2)text++", "++L2)text++", "++G2)text++", "++TU2)text++", "++T2)text++", "++C2)text++", "++B2)text++", "++PR2)text++", "++PK2)text++", "++W2)text++", "++FG2)text++", "++SL2)text++", "++BK2)text++"]], ["Glint Sweep Chips", "Aero chips", ["++R3)text++", "++O3)text++", "++GL3)text++", "++Y3)text++", "++L3)text++", "++G3)text++", "++TU3)text++", "++T3)text++", "++C3)text++", "++B3)text++", "++PR3)text++", "++PK3)text++", "++W3)text++", "++FG3)text++", "++SL3)text++", "++BK3)text++"]], ["Foam Ends Chips", "Aero chips", ["++R4)text++", "++O4)text++", "++GL4)text++", "++Y4)text++", "++L4)text++", "++G4)text++", "++TU4)text++", "++T4)text++", "++C4)text++", "++B4)text++", "++PR4)text++", "++PK4)text++", "++W4)text++", "++FG4)text++", "++SL4)text++", "++BK4)text++"]], ["Notebook Page Chips", "Aero chips", ["++R5)text++", "++O5)text++", "++GL5)text++", "++Y5)text++", "++L5)text++", "++G5)text++", "++TU5)text++", "++T5)text++", "++C5)text++", "++B5)text++", "++PR5)text++", "++PK5)text++", "++W5)text++", "++FG5)text++", "++SL5)text++", "++BK5)text++"]], ["Punch Card Chips", "Aero chips", ["++R6)text++", "++O6)text++", "++GL6)text++", "++Y6)text++", "++L6)text++", "++G6)text++", "++TU6)text++", "++T6)text++", "++C6)text++", "++B6)text++", "++PR6)text++", "++PK6)text++", "++W6)text++", "++FG6)text++", "++SL6)text++", "++BK6)text++"]], ["Checker Base Chips", "Aero chips", ["++R7)text++", "++O7)text++", "++GL7)text++", "++Y7)text++", "++L7)text++", "++G7)text++", "++TU7)text++", "++T7)text++", "++C7)text++", "++B7)text++", "++PR7)text++", "++PK7)text++", "++W7)text++", "++FG7)text++", "++SL7)text++", "++BK7)text++"]], ["Scan Lines Chips", "Aero chips", ["++R8)text++", "++O8)text++", "++GL8)text++", "++Y8)text++", "++L8)text++", "++G8)text++", "++TU8)text++", "++T8)text++", "++C8)text++", "++B8)text++", "++PR8)text++", "++PK8)text++", "++W8)text++", "++FG8)text++", "++SL8)text++", "++BK8)text++"]], ["Paint Roller Chips", "Aero chips", ["++R9)text++", "++O9)text++", "++GL9)text++", "++Y9)text++", "++L9)text++", "++G9)text++", "++TU9)text++", "++T9)text++", "++C9)text++", "++B9)text++", "++PR9)text++", "++PK9)text++", "++W9)text++", "++FG9)text++", "++SL9)text++", "++BK9)text++"]], ["Tide Line Chips", "Aero chips", ["++R0)text++", "++O0)text++", "++GL0)text++", "++Y0)text++", "++L0)text++", "++G0)text++", "++TU0)text++", "++T0)text++", "++C0)text++", "++B0)text++", "++PR0)text++", "++PK0)text++", "++W0)text++", "++FG0)text++", "++SL0)text++", "++BK0)text++"]], ["Page Curl Chips", "Aero chips", ["++R8}text++", "++O8}text++", "++GL8}text++", "++Y8}text++", "++L8}text++", "++G8}text++", "++TU8}text++", "++T8}text++", "++C8}text++", "++B8}text++", "++PR8}text++", "++PK8}text++", "++W8}text++", "++FG8}text++", "++SL8}text++", "++BK8}text++"]], ["Seal Stamp Chips", "Aero marks", ["++R9}text++", "++O9}text++", "++GL9}text++", "++Y9}text++", "++L9}text++", "++G9}text++", "++TU9}text++", "++T9}text++", "++C9}text++", "++B9}text++", "++PR9}text++", "++PK9}text++", "++W9}text++", "++FG9}text++", "++SL9}text++", "++BK9}text++"]], ["Halo Glow Chips", "Aero chips", ["++R0}text++", "++O0}text++", "++GL0}text++", "++Y0}text++", "++L0}text++", "++G0}text++", "++TU0}text++", "++T0}text++", "++C0}text++", "++B0}text++", "++PR0}text++", "++PK0}text++", "++W0}text++", "++FG0}text++", "++SL0}text++", "++BK0}text++"]], ["Pebble Chips", "Aero chips", ["++R8:text++", "++O8:text++", "++GL8:text++", "++Y8:text++", "++L8:text++", "++G8:text++", "++TU8:text++", "++T8:text++", "++C8:text++", "++B8:text++", "++PR8:text++", "++PK8:text++", "++W8:text++", "++FG8:text++", "++SL8:text++", "++BK8:text++"]], ["Laser Line Chips", "Aero chips", ["++R9:text++", "++O9:text++", "++GL9:text++", "++Y9:text++", "++L9:text++", "++G9:text++", "++TU9:text++", "++T9:text++", "++C9:text++", "++B9:text++", "++PR9:text++", "++PK9:text++", "++W9:text++", "++FG9:text++", "++SL9:text++", "++BK9:text++"]], ["Dusk Fade Chips", "Aero chips", ["++R0:text++", "++O0:text++", "++GL0:text++", "++Y0:text++", "++L0:text++", "++G0:text++", "++TU0:text++", "++T0:text++", "++C0:text++", "++B0:text++", "++PR0:text++", "++PK0:text++", "++W0:text++", "++FG0:text++", "++SL0:text++", "++BK0:text++"]], ["Gloss Chips", "More chips", ["%%R%text%%", "%%O%text%%", "%%GL%text%%", "%%Y%text%%", "%%L%text%%", "%%G%text%%", "%%TU%text%%", "%%T%text%%", "%%C%text%%", "%%B%text%%", "%%PR%text%%", "%%PK%text%%", "%%SL%text%%", "%%W%text%%", "%%FG%text%%", "%%BK%text%%"]], ["Gloss Tube Chips", "More chips", ["%%R+text%%", "%%O+text%%", "%%GL+text%%", "%%Y+text%%", "%%L+text%%", "%%G+text%%", "%%TU+text%%", "%%T+text%%", "%%C+text%%", "%%B+text%%", "%%PR+text%%", "%%PK+text%%", "%%SL+text%%", "%%W+text%%", "%%FG+text%%", "%%BK+text%%"]], ["Gloss Dew Chips", "More chips", ["%%R=text%%", "%%O=text%%", "%%GL=text%%", "%%Y=text%%", "%%L=text%%", "%%G=text%%", "%%TU=text%%", "%%T=text%%", "%%C=text%%", "%%B=text%%", "%%PR=text%%", "%%PK=text%%", "%%SL=text%%", "%%W=text%%", "%%FG=text%%", "%%BK=text%%"]], ["Aero Pane Chips", "Aero chips", ["++R#text++", "++O#text++", "++GL#text++", "++Y#text++", "++L#text++", "++G#text++", "++TU#text++", "++T#text++", "++C#text++", "++B#text++", "++PR#text++", "++PK#text++", "++SL#text++", "++W#text++", "++FG#text++", "++BK#text++"]], ["Aero Window Chips", "Aero chips", ["++R&text++", "++O&text++", "++GL&text++", "++Y&text++", "++L&text++", "++G&text++", "++TU&text++", "++T&text++", "++C&text++", "++B&text++", "++PR&text++", "++PK&text++", "++SL&text++", "++W&text++", "++FG&text++", "++BK&text++"]], ["Aero Tab Chips", "Aero chips", ["++R.text++", "++O.text++", "++GL.text++", "++Y.text++", "++L.text++", "++G.text++", "++TU.text++", "++T.text++", "++C.text++", "++B.text++", "++PR.text++", "++PK.text++", "++SL.text++", "++W.text++", "++FG.text++", "++BK.text++"]], ["Aero Meter Chips", "Aero chips", ["++R,text++", "++O,text++", "++GL,text++", "++Y,text++", "++L,text++", "++G,text++", "++TU,text++", "++T,text++", "++C,text++", "++B,text++", "++PR,text++", "++PK,text++", "++SL,text++", "++W,text++", "++FG,text++", "++BK,text++"]], ["Aero Bevel Chips", "Aero chips", ["++R_text++", "++O_text++", "++GL_text++", "++Y_text++", "++L_text++", "++G_text++", "++TU_text++", "++T_text++", "++C_text++", "++B_text++", "++PR_text++", "++PK_text++", "++SL_text++", "++W_text++", "++FG_text++", "++BK_text++"]], ["Aero Swipe Chips", "Aero chips", ["++R/text++", "++O/text++", "++GL/text++", "++Y/text++", "++L/text++", "++G/text++", "++TU/text++", "++T/text++", "++C/text++", "++B/text++", "++PR/text++", "++PK/text++", "++SL/text++", "++W/text++", "++FG/text++", "++BK/text++"]], ["Aero Tape Chips", "Aero chips", ["++R-text++", "++O-text++", "++GL-text++", "++Y-text++", "++L-text++", "++G-text++", "++TU-text++", "++T-text++", "++C-text++", "++B-text++", "++PR-text++", "++PK-text++", "++SL-text++", "++W-text++", "++FG-text++", "++BK-text++"]], ["Aero Tail Chips", "Aero chips", ["++R@text++", "++O@text++", "++GL@text++", "++Y@text++", "++L@text++", "++G@text++", "++TU@text++", "++T@text++", "++C@text++", "++B@text++", "++PR@text++", "++PK@text++", "++SL@text++", "++W@text++", "++FG@text++", "++BK@text++"]], ["Aero Stack Chips", "Aero chips", ["++R;text++", "++O;text++", "++GL;text++", "++Y;text++", "++L;text++", "++G;text++", "++TU;text++", "++T;text++", "++C;text++", "++B;text++", "++PR;text++", "++PK;text++", "++SL;text++", "++W;text++", "++FG;text++", "++BK;text++"]], ["Rim Chips", "More chips", ["!!#R#text#", "!!#O#text#", "!!#GL#text#", "!!#Y#text#", "!!#L#text#", "!!#G#text#", "!!#TU#text#", "!!#T#text#", "!!#C#text#", "!!#B#text#", "!!#PR#text#", "!!#PK#text#", "!!#SL#text#", "!!#W#text#", "!!#FG#text#", "!!#BK#text#"]], ["Rim Liquid Chips", "More chips", ["!!^R#text#", "!!^O#text#", "!!^GL#text#", "!!^Y#text#", "!!^L#text#", "!!^G#text#", "!!^TU#text#", "!!^T#text#", "!!^C#text#", "!!^B#text#", "!!^PR#text#", "!!^PK#text#", "!!^SL#text#", "!!^W#text#", "!!^FG#text#", "!!^BK#text#"]], ["Rim Stripe Chips", "More chips", ["!!~R#text#", "!!~O#text#", "!!~GL#text#", "!!~Y#text#", "!!~L#text#", "!!~G#text#", "!!~TU#text#", "!!~T#text#", "!!~C#text#", "!!~B#text#", "!!~PR#text#", "!!~PK#text#", "!!~SL#text#", "!!~W#text#", "!!~FG#text#", "!!~BK#text#"]], ["Accent Rim Chips", "More chips", ["!!=R#text#", "!!=O#text#", "!!=GL#text#", "!!=Y#text#", "!!=L#text#", "!!=G#text#", "!!=TU#text#", "!!=T#text#", "!!=C#text#", "!!=B#text#", "!!=PR#text#", "!!=PK#text#", "!!=SL#text#", "!!=W#text#", "!!=FG#text#", "!!=BK#text#"]], ["Rim Neon Chips", "More chips", ["!!+R#text#", "!!+O#text#", "!!+GL#text#", "!!+Y#text#", "!!+L#text#", "!!+G#text#", "!!+TU#text#", "!!+T#text#", "!!+C#text#", "!!+B#text#", "!!+PR#text#", "!!+PK#text#", "!!+SL#text#", "!!+W#text#", "!!+FG#text#", "!!+BK#text#"]], ["Rim Frost Chips", "More chips", ["!!%R#text#", "!!%O#text#", "!!%GL#text#", "!!%Y#text#", "!!%L#text#", "!!%G#text#", "!!%TU#text#", "!!%T#text#", "!!%C#text#", "!!%B#text#", "!!%PR#text#", "!!%PK#text#", "!!%SL#text#", "!!%W#text#", "!!%FG#text#", "!!%BK#text#"]], ["Rim Double Chips", "More chips", ["!!:R#text#", "!!:O#text#", "!!:GL#text#", "!!:Y#text#", "!!:L#text#", "!!:G#text#", "!!:TU#text#", "!!:T#text#", "!!:C#text#", "!!:B#text#", "!!:PR#text#", "!!:PK#text#", "!!:SL#text#", "!!:W#text#", "!!:FG#text#", "!!:BK#text#"]], ["Rim Dots Chips", "More chips", ["!!;R#text#", "!!;O#text#", "!!;GL#text#", "!!;Y#text#", "!!;L#text#", "!!;G#text#", "!!;TU#text#", "!!;T#text#", "!!;C#text#", "!!;B#text#", "!!;PR#text#", "!!;PK#text#", "!!;SL#text#", "!!;W#text#", "!!;FG#text#", "!!;BK#text#"]], ["Rim Pearl Chips", "More chips", ["!!-R#text#", "!!-O#text#", "!!-GL#text#", "!!-Y#text#", "!!-L#text#", "!!-G#text#", "!!-TU#text#", "!!-T#text#", "!!-C#text#", "!!-B#text#", "!!-PR#text#", "!!-PK#text#", "!!-SL#text#", "!!-W#text#", "!!-FG#text#", "!!-BK#text#"]], ["Rim Steel Chips", "More chips", ["!!?R#text#", "!!?O#text#", "!!?GL#text#", "!!?Y#text#", "!!?L#text#", "!!?G#text#", "!!?TU#text#", "!!?T#text#", "!!?C#text#", "!!?B#text#", "!!?PR#text#", "!!?PK#text#", "!!?SL#text#", "!!?W#text#", "!!?FG#text#", "!!?BK#text#"]], ["Rim Aurora Chips", "More chips", ["!!/R#text#", "!!/O#text#", "!!/GL#text#", "!!/Y#text#", "!!/L#text#", "!!/G#text#", "!!/TU#text#", "!!/T#text#", "!!/C#text#", "!!/B#text#", "!!/PR#text#", "!!/PK#text#", "!!/SL#text#", "!!/W#text#", "!!/FG#text#", "!!/BK#text#"]], ["Rim Jelly Chips", "Jelly", ["!!*R#text#", "!!*O#text#", "!!*GL#text#", "!!*Y#text#", "!!*L#text#", "!!*G#text#", "!!*TU#text#", "!!*T#text#", "!!*C#text#", "!!*B#text#", "!!*PR#text#", "!!*PK#text#", "!!*SL#text#", "!!*W#text#", "!!*FG#text#", "!!*BK#text#"]], ["Rim Hail Chips", "More chips", ["!!@R#text#", "!!@O#text#", "!!@GL#text#", "!!@Y#text#", "!!@L#text#", "!!@G#text#", "!!@TU#text#", "!!@T#text#", "!!@C#text#", "!!@B#text#", "!!@PR#text#", "!!@PK#text#", "!!@SL#text#", "!!@W#text#", "!!@FG#text#", "!!@BK#text#"]], ["Rim Marker Wash Chips", "Aero marks", ["!!&R#text#", "!!&O#text#", "!!&GL#text#", "!!&Y#text#", "!!&L#text#", "!!&G#text#", "!!&TU#text#", "!!&T#text#", "!!&C#text#", "!!&B#text#", "!!&PR#text#", "!!&PK#text#", "!!&W#text#", "!!&FG#text#", "!!&SL#text#", "!!&BK#text#"]], ["Rim Neon Tube Chips", "More chips", ["!!<R#text#", "!!<O#text#", "!!<GL#text#", "!!<Y#text#", "!!<L#text#", "!!<G#text#", "!!<TU#text#", "!!<T#text#", "!!<C#text#", "!!<B#text#", "!!<PR#text#", "!!<PK#text#", "!!<W#text#", "!!<FG#text#", "!!<SL#text#", "!!<BK#text#"]], ["Rim Pencil Shade Chips", "More chips", ["!!>R#text#", "!!>O#text#", "!!>GL#text#", "!!>Y#text#", "!!>L#text#", "!!>G#text#", "!!>TU#text#", "!!>T#text#", "!!>C#text#", "!!>B#text#", "!!>PR#text#", "!!>PK#text#", "!!>W#text#", "!!>FG#text#", "!!>SL#text#", "!!>BK#text#"]], ["Rim Brush Stroke Chips", "More chips", ["!!(R#text#", "!!(O#text#", "!!(GL#text#", "!!(Y#text#", "!!(L#text#", "!!(G#text#", "!!(TU#text#", "!!(T#text#", "!!(C#text#", "!!(B#text#", "!!(PR#text#", "!!(PK#text#", "!!(W#text#", "!!(FG#text#", "!!(SL#text#", "!!(BK#text#"]], ["Rim Torn Tape Chips", "More chips", ["!!)R#text#", "!!)O#text#", "!!)GL#text#", "!!)Y#text#", "!!)L#text#", "!!)G#text#", "!!)TU#text#", "!!)T#text#", "!!)C#text#", "!!)B#text#", "!!)PR#text#", "!!)PK#text#", "!!)W#text#", "!!)FG#text#", "!!)SL#text#", "!!)BK#text#"]], ["Rim Double Bars Chips", "More chips", ["!![R#text#", "!![O#text#", "!![GL#text#", "!![Y#text#", "!![L#text#", "!![G#text#", "!![TU#text#", "!![T#text#", "!![C#text#", "!![B#text#", "!![PR#text#", "!![PK#text#", "!![W#text#", "!![FG#text#", "!![SL#text#", "!![BK#text#"]], ["Rim Dotted Pen Chips", "More chips", ["!!]R#text#", "!!]O#text#", "!!]GL#text#", "!!]Y#text#", "!!]L#text#", "!!]G#text#", "!!]TU#text#", "!!]T#text#", "!!]C#text#", "!!]B#text#", "!!]PR#text#", "!!]PK#text#", "!!]W#text#", "!!]FG#text#", "!!]SL#text#", "!!]BK#text#"]], ["Rim Selection Chips", "More chips", ["!!{R#text#", "!!{O#text#", "!!{GL#text#", "!!{Y#text#", "!!{L#text#", "!!{G#text#", "!!{TU#text#", "!!{T#text#", "!!{C#text#", "!!{B#text#", "!!{PR#text#", "!!{PK#text#", "!!{W#text#", "!!{FG#text#", "!!{SL#text#", "!!{BK#text#"]], ["Rim Spotlight Chips", "More chips", ["!!}R#text#", "!!}O#text#", "!!}GL#text#", "!!}Y#text#", "!!}L#text#", "!!}G#text#", "!!}TU#text#", "!!}T#text#", "!!}C#text#", "!!}B#text#", "!!}PR#text#", "!!}PK#text#", "!!}W#text#", "!!}FG#text#", "!!}SL#text#", "!!}BK#text#"]], ["Rim Chalk Chips", "More chips", ["!!|R#text#", "!!|O#text#", "!!|GL#text#", "!!|Y#text#", "!!|L#text#", "!!|G#text#", "!!|TU#text#", "!!|T#text#", "!!|C#text#", "!!|B#text#", "!!|PR#text#", "!!|PK#text#", "!!|W#text#", "!!|FG#text#", "!!|SL#text#", "!!|BK#text#"]], ["Rim Crayon Chips", "More chips", ["!!_R#text#", "!!_O#text#", "!!_GL#text#", "!!_Y#text#", "!!_L#text#", "!!_G#text#", "!!_TU#text#", "!!_T#text#", "!!_C#text#", "!!_B#text#", "!!_PR#text#", "!!_PK#text#", "!!_W#text#", "!!_FG#text#", "!!_SL#text#", "!!_BK#text#"]], ["Rim Glitter Marker Chips", "Aero marks", ["!!,R#text#", "!!,O#text#", "!!,GL#text#", "!!,Y#text#", "!!,L#text#", "!!,G#text#", "!!,TU#text#", "!!,T#text#", "!!,C#text#", "!!,B#text#", "!!,PR#text#", "!!,PK#text#", "!!,W#text#", "!!,FG#text#", "!!,SL#text#", "!!,BK#text#"]], ["Rim Watercolor Chips", "More chips", ["!!.R#text#", "!!.O#text#", "!!.GL#text#", "!!.Y#text#", "!!.L#text#", "!!.G#text#", "!!.TU#text#", "!!.T#text#", "!!.C#text#", "!!.B#text#", "!!.PR#text#", "!!.PK#text#", "!!.W#text#", "!!.FG#text#", "!!.SL#text#", "!!.BK#text#"]], ["Rim Scribble Chips", "More chips", ["!!\"R#text#", "!!\"O#text#", "!!\"GL#text#", "!!\"Y#text#", "!!\"L#text#", "!!\"G#text#", "!!\"TU#text#", "!!\"T#text#", "!!\"C#text#", "!!\"B#text#", "!!\"PR#text#", "!!\"PK#text#", "!!\"W#text#", "!!\"FG#text#", "!!\"SL#text#", "!!\"BK#text#"]], ["Rim Sticky Tint Chips", "More chips", ["!!'R#text#", "!!'O#text#", "!!'GL#text#", "!!'Y#text#", "!!'L#text#", "!!'G#text#", "!!'TU#text#", "!!'T#text#", "!!'C#text#", "!!'B#text#", "!!'PR#text#", "!!'PK#text#", "!!'W#text#", "!!'FG#text#", "!!'SL#text#", "!!'BK#text#"]], ["Rim Fluorescent Chips", "More chips", ["!!1R#text#", "!!1O#text#", "!!1GL#text#", "!!1Y#text#", "!!1L#text#", "!!1G#text#", "!!1TU#text#", "!!1T#text#", "!!1C#text#", "!!1B#text#", "!!1PR#text#", "!!1PK#text#", "!!1W#text#", "!!1FG#text#", "!!1SL#text#", "!!1BK#text#"]], ["Rim Sunrise Chips", "More chips", ["!!2R#text#", "!!2O#text#", "!!2GL#text#", "!!2Y#text#", "!!2L#text#", "!!2G#text#", "!!2TU#text#", "!!2T#text#", "!!2C#text#", "!!2B#text#", "!!2PR#text#", "!!2PK#text#", "!!2W#text#", "!!2FG#text#", "!!2SL#text#", "!!2BK#text#"]], ["Rim Ink Bleed Chips", "More chips", ["!!3R#text#", "!!3O#text#", "!!3GL#text#", "!!3Y#text#", "!!3L#text#", "!!3G#text#", "!!3TU#text#", "!!3T#text#", "!!3C#text#", "!!3B#text#", "!!3PR#text#", "!!3PK#text#", "!!3W#text#", "!!3FG#text#", "!!3SL#text#", "!!3BK#text#"]], ["Rim Paper Cut-out Chips", "More chips", ["!!4R#text#", "!!4O#text#", "!!4GL#text#", "!!4Y#text#", "!!4L#text#", "!!4G#text#", "!!4TU#text#", "!!4T#text#", "!!4C#text#", "!!4B#text#", "!!4PR#text#", "!!4PK#text#", "!!4W#text#", "!!4FG#text#", "!!4SL#text#", "!!4BK#text#"]], ["Rim Scanner Beam Chips", "More chips", ["!!5R#text#", "!!5O#text#", "!!5GL#text#", "!!5Y#text#", "!!5L#text#", "!!5G#text#", "!!5TU#text#", "!!5T#text#", "!!5C#text#", "!!5B#text#", "!!5PR#text#", "!!5PK#text#", "!!5W#text#", "!!5FG#text#", "!!5SL#text#", "!!5BK#text#"]], ["Rim Arrow Tip Chips", "More chips", ["!!6R#text#", "!!6O#text#", "!!6GL#text#", "!!6Y#text#", "!!6L#text#", "!!6G#text#", "!!6TU#text#", "!!6T#text#", "!!6C#text#", "!!6B#text#", "!!6PR#text#", "!!6PK#text#", "!!6W#text#", "!!6FG#text#", "!!6SL#text#", "!!6BK#text#"]], ["Rim Graph Paper Chips", "More chips", ["!!7R#text#", "!!7O#text#", "!!7GL#text#", "!!7Y#text#", "!!7L#text#", "!!7G#text#", "!!7TU#text#", "!!7T#text#", "!!7C#text#", "!!7B#text#", "!!7PR#text#", "!!7PK#text#", "!!7W#text#", "!!7FG#text#", "!!7SL#text#", "!!7BK#text#"]], ["Rim Halftone Chips", "More chips", ["!!8R#text#", "!!8O#text#", "!!8GL#text#", "!!8Y#text#", "!!8L#text#", "!!8G#text#", "!!8TU#text#", "!!8T#text#", "!!8C#text#", "!!8B#text#", "!!8PR#text#", "!!8PK#text#", "!!8W#text#", "!!8FG#text#", "!!8SL#text#", "!!8BK#text#"]], ["Rim Wavy Pen Chips", "More chips", ["!!9R#text#", "!!9O#text#", "!!9GL#text#", "!!9Y#text#", "!!9L#text#", "!!9G#text#", "!!9TU#text#", "!!9T#text#", "!!9C#text#", "!!9B#text#", "!!9PR#text#", "!!9PK#text#", "!!9W#text#", "!!9FG#text#", "!!9SL#text#", "!!9BK#text#"]], ["Rim Corner Brackets Chips", "More chips", ["!!0R#text#", "!!0O#text#", "!!0GL#text#", "!!0Y#text#", "!!0L#text#", "!!0G#text#", "!!0TU#text#", "!!0T#text#", "!!0C#text#", "!!0B#text#", "!!0PR#text#", "!!0PK#text#", "!!0W#text#", "!!0FG#text#", "!!0SL#text#", "!!0BK#text#"]], ["Rim Ribbon Chips", "More chips", ["!!<]R#text#", "!!<]O#text#", "!!<]GL#text#", "!!<]Y#text#", "!!<]L#text#", "!!<]G#text#", "!!<]TU#text#", "!!<]T#text#", "!!<]C#text#", "!!<]B#text#", "!!<]PR#text#", "!!<]PK#text#", "!!<]W#text#", "!!<]FG#text#", "!!<]SL#text#", "!!<]BK#text#"]], ["Rim Comic Burst Chips", "More chips", ["!!>]R#text#", "!!>]O#text#", "!!>]GL#text#", "!!>]Y#text#", "!!>]L#text#", "!!>]G#text#", "!!>]TU#text#", "!!>]T#text#", "!!>]C#text#", "!!>]B#text#", "!!>]PR#text#", "!!>]PK#text#", "!!>]W#text#", "!!>]FG#text#", "!!>]SL#text#", "!!>]BK#text#"]], ["Rim Foil Chips", "More chips", ["!!|]R#text#", "!!|]O#text#", "!!|]GL#text#", "!!|]Y#text#", "!!|]L#text#", "!!|]G#text#", "!!|]TU#text#", "!!|]T#text#", "!!|]C#text#", "!!|]B#text#", "!!|]PR#text#", "!!|]PK#text#", "!!|]W#text#", "!!|]FG#text#", "!!|]SL#text#", "!!|]BK#text#"]], ["Rim Stamp Ink Chips", "Aero marks", ["!!_]R#text#", "!!_]O#text#", "!!_]GL#text#", "!!_]Y#text#", "!!_]L#text#", "!!_]G#text#", "!!_]TU#text#", "!!_]T#text#", "!!_]C#text#", "!!_]B#text#", "!!_]PR#text#", "!!_]PK#text#", "!!_]W#text#", "!!_]FG#text#", "!!_]SL#text#", "!!_]BK#text#"]], ["Rim Lens Chips", "More chips", ["!!,]R#text#", "!!,]O#text#", "!!,]GL#text#", "!!,]Y#text#", "!!,]L#text#", "!!,]G#text#", "!!,]TU#text#", "!!,]T#text#", "!!,]C#text#", "!!,]B#text#", "!!,]PR#text#", "!!,]PK#text#", "!!,]W#text#", "!!,]FG#text#", "!!,]SL#text#", "!!,]BK#text#"]], ["Rim Badge Chips", "More chips", ["!!!R#text#", "!!!O#text#", "!!!GL#text#", "!!!Y#text#", "!!!L#text#", "!!!G#text#", "!!!TU#text#", "!!!T#text#", "!!!C#text#", "!!!B#text#", "!!!PR#text#", "!!!PK#text#", "!!!SL#text#", "!!!W#text#", "!!!FG#text#", "!!!BK#text#"]], ["Tape Chips", "More chips", ["==R^text==", "==O^text==", "==GL^text==", "==Y^text==", "==L^text==", "==G^text==", "==TU^text==", "==T^text==", "==C^text==", "==B^text==", "==PR^text==", "==PK^text==", "==SL^text==", "==W^text==", "==FG^text==", "==BK^text=="]], ["Wax Seal Chips", "More chips", ["~~R~text~~", "~~O~text~~", "~~GL~text~~", "~~Y~text~~", "~~L~text~~", "~~G~text~~", "~~TU~text~~", "~~T~text~~", "~~C~text~~", "~~B~text~~", "~~PR~text~~", "~~PK~text~~", "~~SL~text~~", "~~W~text~~", "~~FG~text~~", "~~BK~text~~"]], ["Pixel Chips", "More chips", ["~~R=text~~", "~~O=text~~", "~~GL=text~~", "~~Y=text~~", "~~L=text~~", "~~G=text~~", "~~TU=text~~", "~~T=text~~", "~~C=text~~", "~~B=text~~", "~~PR=text~~", "~~PK=text~~", "~~SL=text~~", "~~W=text~~", "~~FG=text~~", "~~BK=text~~"]], ["Candy Cane Chips", "More chips", ["~~R.text~~", "~~O.text~~", "~~GL.text~~", "~~Y.text~~", "~~L.text~~", "~~G.text~~", "~~TU.text~~", "~~T.text~~", "~~C.text~~", "~~B.text~~", "~~PR.text~~", "~~PK.text~~", "~~SL.text~~", "~~W.text~~", "~~FG.text~~", "~~BK.text~~"]], ["Neon Tube Chips", "More chips", ["==R=text==", "==O=text==", "==GL=text==", "==Y=text==", "==L=text==", "==G=text==", "==TU=text==", "==T=text==", "==C=text==", "==B=text==", "==PR=text==", "==PK=text==", "==SL=text==", "==W=text==", "==FG=text==", "==BK=text=="]], ["Marquee Chips", "More chips", ["==R~text==", "==O~text==", "==GL~text==", "==Y~text==", "==L~text==", "==G~text==", "==TU~text==", "==T~text==", "==C~text==", "==B~text==", "==PR~text==", "==PK~text==", "==SL~text==", "==W~text==", "==FG~text==", "==BK~text=="]], ["Crystal Chips", "More chips", ["==R.text==", "==O.text==", "==GL.text==", "==Y.text==", "==L.text==", "==G.text==", "==TU.text==", "==T.text==", "==C.text==", "==B.text==", "==PR.text==", "==PK.text==", "==SL.text==", "==W.text==", "==FG.text==", "==BK.text=="]], ["Washi Tape Chips", "More chips", ["//R/text//", "//O/text//", "//GL/text//", "//Y/text//", "//L/text//", "//G/text//", "//TU/text//", "//T/text//", "//C/text//", "//B/text//", "//PR/text//", "//PK/text//", "//SL/text//", "//W/text//", "//FG/text//", "//BK/text//"]], ["Sticker Chips", "More chips", ["//R~text//", "//O~text//", "//GL~text//", "//Y~text//", "//L~text//", "//G~text//", "//TU~text//", "//T~text//", "//C~text//", "//B~text//", "//PR~text//", "//PK~text//", "//SL~text//", "//W~text//", "//FG~text//", "//BK~text//"]], ["Holo Foil Chips", "More chips", ["//R.text//", "//O.text//", "//GL.text//", "//Y.text//", "//L.text//", "//G.text//", "//TU.text//", "//T.text//", "//C.text//", "//B.text//", "//PR.text//", "//PK.text//", "//SL.text//", "//W.text//", "//FG.text//", "//BK.text//"]], ["Blueprint Chips", "More chips", ["((R(text))", "((O(text))", "((GL(text))", "((Y(text))", "((L(text))", "((G(text))", "((TU(text))", "((T(text))", "((C(text))", "((B(text))", "((PR(text))", "((PK(text))", "((SL(text))", "((W(text))", "((FG(text))", "((BK(text))"]], ["Pebble Chips", "More chips", ["((R=text))", "((O=text))", "((GL=text))", "((Y=text))", "((L=text))", "((G=text))", "((TU=text))", "((T=text))", "((C=text))", "((B=text))", "((PR=text))", "((PK=text))", "((SL=text))", "((W=text))", "((FG=text))", "((BK=text))"]], ["Ticket Stub Chips", "More chips", ["((R.text))", "((O.text))", "((GL.text))", "((Y.text))", "((L.text))", "((G.text))", "((TU.text))", "((T.text))", "((C.text))", "((B.text))", "((PR.text))", "((PK.text))", "((SL.text))", "((W.text))", "((FG.text))", "((BK.text))"]], ["Logo Chips", "More chips", [";;R;text;;", ";;O;text;;", ";;GL;text;;", ";;Y;text;;", ";;L;text;;", ";;G;text;;", ";;TU;text;;", ";;T;text;;", ";;C;text;;", ";;B;text;;", ";;PR;text;;", ";;PK;text;;", ";;SL;text;;", ";;W;text;;", ";;FG;text;;", ";;BK;text;;"]], ["Logo Glass Chips", "More chips", [";;R:text;;", ";;O:text;;", ";;GL:text;;", ";;Y:text;;", ";;L:text;;", ";;G:text;;", ";;TU:text;;", ";;T:text;;", ";;C:text;;", ";;B:text;;", ";;PR:text;;", ";;PK:text;;", ";;SL:text;;", ";;W:text;;", ";;FG:text;;", ";;BK:text;;"]], ["Logo Ribbon Chips", "More chips", [";;R~text;;", ";;O~text;;", ";;GL~text;;", ";;Y~text;;", ";;L~text;;", ";;G~text;;", ";;TU~text;;", ";;T~text;;", ";;C~text;;", ";;B~text;;", ";;PR~text;;", ";;PK~text;;", ";;SL~text;;", ";;W~text;;", ";;FG~text;;", ";;BK~text;;"]], ["Gloss Pills", "More chips", ["%C%text%", "%O%text%", "%G%text%", "%R%text%", "%PR%text%", "%PK%text%", "%Y%text%", "%B%text%", "%L%text%", "%T%text%", "%GL%text%", "%SL%text%", "%W%text%", "%BK%text%", "%FG%text%", "%TU%text%"]], ["Tag Chips", "More chips", ["!#R#text#", "!#O#text#", "!#GL#text#", "!#Y#text#", "!#L#text#", "!#G#text#", "!#TU#text#", "!#T#text#", "!#C#text#", "!#B#text#", "!#PR#text#", "!#PK#text#", "!#W#text#", "!#FG#text#", "!#SL#text#", "!#BK#text#"]], ["~G~", "Text effects", ["~G~text"]], ["~U~", "Text effects", ["~U~text"]], ["~B~", "Text effects", ["~B~text"]], ["~S~", "Text effects", ["~S~text"]], ["~L~", "Text effects", ["~L~text"]], ["~M~", "Text effects", ["~M~text"]], ["~E~", "Text effects", ["~E~text"]], ["~W~", "Text effects", ["~W~text"]], ["~FN~", "Applets", ["~FN~text"]], ["~TS~", "Applets", ["~TS~text"]], ["~SM~", "Applets", ["~SM~text"]], ["~TB~", "Applets", ["~TB~text"]], ["~VD~", "Applets", ["~VD~text"]], ["~BC~", "Applets", ["~BC~text"]], ["~CD~", "Applets", ["~CD~text"]], ["~SR~", "Applets", ["~SR~text"]], ["~CC~", "Applets", ["~CC~text"]], ["~LK~", "Applets", ["~LK~text"]], ["~PR~", "Applets", ["~PR~text"]], ["~CR~", "Applets", ["~CR~text"]], ["~SI~", "Applets", ["~SI~text"]], ["~ORB~", "Applets", ["~ORB~text"]], ["~SLS~", "Applets", ["~SLS~text"]], ["~VM~", "Applets", ["~VM~text"]], ["~MT~", "Applets", ["~MT~text"]], ["~IC~", "Applets", ["~IC~text"]], ["~NO~", "Applets", ["~NO~text"]], ["~LS~", "Applets", ["~LS~text"]], ["~TIM~", "Applets", ["~TIM~text"]], ["~WD~", "Text effects", ["~WD~text"]], ["~SF~", "Text effects", ["~SF~text"]], ["~AW~", "Text effects", ["~AW~text"]], ["~MP~", "Text effects", ["~MP~text"]], ["~PG~", "Text effects", ["~PG~text"]], ["~CB~", "Text effects", ["~CB~text"]], ["~SR~", "Text effects", ["~SR~text"]], ["~OA~", "Text effects", ["~OA~text"]], ["~MM~", "Text effects", ["~MM~text"]], ["~FE~", "Text effects", ["~FE~text"]], ["~MR~", "Text effects", ["~MR~text"]], ["~PO~", "Text effects", ["~PO~text"]], ["~LF~", "Text effects", ["~LF~text"]], ["~DS~", "Text effects", ["~DS~text"]], ["~GL~", "Text effects", ["~GL~text"]], ["~HB~", "Text effects", ["~HB~text"]], ["~IS~", "Text effects", ["~IS~text"]], ["~GC~", "Text effects", ["~GC~text"]], ["~KO~", "Text effects", ["~KO~text"]], ["~XG~", "Text effects", ["~XG~text"]], ["~WL~", "Text effects", ["~WL~text"]], ["~PM~", "Text effects", ["~PM~text"]], ["~WB~", "Text effects", ["~WB~text"]], ["~GLO~", "Text effects", ["~GLO~text"]], ["~ST~", "Text effects", ["~ST~text"]], ["~WD-Y~", "Text effects", ["~WD-Y~text~"]], ["~WD-R~", "Text effects", ["~WD-R~text~"]], ["~WD-PK~", "Text effects", ["~WD-PK~text~"]], ["~WD-PR~", "Text effects", ["~WD-PR~text~"]], ["~WD-O~", "Text effects", ["~WD-O~text~"]], ["~WD-SL~", "Text effects", ["~WD-SL~text~"]], ["~PP-C~", "Text effects", ["~PP-C~text~"]], ["~PP-O~", "Text effects", ["~PP-O~text~"]], ["~PP-R~", "Text effects", ["~PP-R~text~"]], ["~PP-L~", "Text effects", ["~PP-L~text~"]], ["~GB-B~", "Text effects", ["~GB-B~text~"]], ["~GB-PR~", "Text effects", ["~GB-PR~text~"]], ["~GB-PK~", "Text effects", ["~GB-PK~text~"]], ["~GB-Y~", "Text effects", ["~GB-Y~text~"]], ["~CN-SL~", "Text effects", ["~CN-SL~text~"]], ["~CN-T~", "Text effects", ["~CN-T~text~"]], ["~CN-GL~", "Text effects", ["~CN-GL~text~"]], ["~CN-R~", "Text effects", ["~CN-R~text~"]], ["~B-B~", "Text effects", ["~B-B~text~"]], ["~B-G~", "Text effects", ["~B-G~text~"]], ["~B-O~", "Text effects", ["~B-O~text~"]], ["~B-R~", "Text effects", ["~B-R~text~"]], ["~B-PR~", "Text effects", ["~B-PR~text~"]], ["~B-Y~", "Text effects", ["~B-Y~text~"]], ["~TL~", "Text effects", ["~TL~text"]], ["~SL~", "Text effects", ["~SL~text"]], ["~BG~", "Text effects", ["~BG~text"]], ["~WR~", "Text effects", ["~WR~text"]], ["~DH-B~", "Text effects", ["~DH-B~text~"]], ["~DH-G~", "Text effects", ["~DH-G~text~"]], ["~DH-O~", "Text effects", ["~DH-O~text~"]], ["~DH-PR~", "Text effects", ["~DH-PR~text~"]], ["~SH-B~", "Text effects", ["~SH-B~text~"]], ["~SH-G~", "Text effects", ["~SH-G~text~"]], ["~SH-O~", "Text effects", ["~SH-O~text~"]], ["~SH-PR~", "Text effects", ["~SH-PR~text~"]], ["~PH-B~", "Text effects", ["~PH-B~text~"]], ["~PH-G~", "Text effects", ["~PH-G~text~"]], ["~PH-O~", "Text effects", ["~PH-O~text~"]], ["~PH-PR~", "Text effects", ["~PH-PR~text~"]], ["~PC-Y~", "Text effects", ["~PC-Y~text~"]], ["~PC-B~", "Text effects", ["~PC-B~text~"]], ["~PC-G~", "Text effects", ["~PC-G~text~"]], ["~PC-PK~", "Text effects", ["~PC-PK~text~"]], ["~PC-PR~", "Text effects", ["~PC-PR~text~"]], ["~PC-O~", "Text effects", ["~PC-O~text~"]], ["~DR-O~", "Text effects", ["~DR-O~text~"]], ["~DR-Y~", "Text effects", ["~DR-Y~text~"]], ["~DR-G~", "Text effects", ["~DR-G~text~"]], ["~DR-B~", "Text effects", ["~DR-B~text~"]], ["~DR-PR~", "Text effects", ["~DR-PR~text~"]], ["~DR-PK~", "Text effects", ["~DR-PK~text~"]], ["~DR-R~", "Text effects", ["~DR-R~text~"]], ["~DR-SL~", "Text effects", ["~DR-SL~text~"]], ["~FUNC~", "Dev and journal", ["~FUNC~text"]], ["~VAR~", "Dev and journal", ["~VAR~text"]], ["~HEX~", "Dev and journal", ["~HEX~text"]], ["~STR~", "Dev and journal", ["~STR~text"]], ["~RS~", "Dev and journal", ["~RS~text"]], ["~HD~", "Dev and journal", ["~HD~text"]], ["~AL~", "Dev and journal", ["~AL~text"]], ["~SG~", "Dev and journal", ["~SG~text"]], ["~DR~", "Dev and journal", ["~DR~text"]], ["~MD~", "Dev and journal", ["~MD~text"]], ["~VO~", "Dev and journal", ["~VO~text"]], ["~WX~", "Dev and journal", ["~WX~text"]], ["~WS~", "Dev and journal", ["~WS~text"]], ["~FT~", "Dev and journal", ["~FT~text"]], ["~PT~", "Dev and journal", ["~PT~text"]], ["~MC~", "Dev and journal", ["~MC~text"]], ["~RD~", "Dev and journal", ["~RD~text"]], ["~LL~", "Dev and journal", ["~LL~text~ST~"]], ["__blocks", "Blocks", ["::glass", "::bubble", "::alert", "::media", "::aqua", "::code", "::emerald", "::amber", "::crimson", "::amethyst", "::gsky", "::gemerald", "::gamber", "::gcrimson", "::foldout", "::divider", "::pagebreak", "::console", "::diff", "::horizon", "::waypoint", "::entry", "::draw"]], ["~AU10~", "Style packs", ["~AU10~text"]], ["~AU1~", "Style packs", ["~AU1~text"]], ["~AU2~", "Style packs", ["~AU2~text"]], ["~AU3~", "Style packs", ["~AU3~text"]], ["~AU4~", "Style packs", ["~AU4~text"]], ["~AU5~", "Style packs", ["~AU5~text"]], ["~AU6~", "Style packs", ["~AU6~text"]], ["~AU7~", "Style packs", ["~AU7~text"]], ["~AU8~", "Style packs", ["~AU8~text"]], ["~AU9~", "Style packs", ["~AU9~text"]], ["~BB10~", "Style packs", ["~BB10~text"]], ["~BB11~", "Style packs", ["~BB11~text"]], ["~BB12~", "Style packs", ["~BB12~text"]], ["~BB13~", "Style packs", ["~BB13~text"]], ["~BB14~", "Style packs", ["~BB14~text"]], ["~BB15~", "Style packs", ["~BB15~text"]], ["~BB16~", "Style packs", ["~BB16~text"]], ["~BB17~", "Style packs", ["~BB17~text"]], ["~BB18~", "Style packs", ["~BB18~text"]], ["~BB19~", "Style packs", ["~BB19~text"]], ["~BB1~", "Style packs", ["~BB1~text"]], ["~BB20~", "Style packs", ["~BB20~text"]], ["~BB21~", "Style packs", ["~BB21~text"]], ["~BB22~", "Style packs", ["~BB22~text"]], ["~BB23~", "Style packs", ["~BB23~text"]], ["~BB24~", "Style packs", ["~BB24~text"]], ["~BB25~", "Style packs", ["~BB25~text"]], ["~BB26~", "Style packs", ["~BB26~text"]], ["~BB27~", "Style packs", ["~BB27~text"]], ["~BB28~", "Style packs", ["~BB28~text"]], ["~BB29~", "Style packs", ["~BB29~text"]], ["~BB2~", "Style packs", ["~BB2~text"]], ["~BB30~", "Style packs", ["~BB30~text"]], ["~BB3~", "Style packs", ["~BB3~text"]], ["~BB4~", "Style packs", ["~BB4~text"]], ["~BB5~", "Style packs", ["~BB5~text"]], ["~BB6~", "Style packs", ["~BB6~text"]], ["~BB7~", "Style packs", ["~BB7~text"]], ["~BB8~", "Style packs", ["~BB8~text"]], ["~BB9~", "Style packs", ["~BB9~text"]], ["~BL10~", "Style packs", ["~BL10~text"]], ["~BL11~", "Style packs", ["~BL11~text"]], ["~BL12~", "Style packs", ["~BL12~text"]], ["~BL13~", "Style packs", ["~BL13~text"]], ["~BL14~", "Style packs", ["~BL14~text"]], ["~BL15~", "Style packs", ["~BL15~text"]], ["~BL16~", "Style packs", ["~BL16~text"]], ["~BL17~", "Style packs", ["~BL17~text"]], ["~BL18~", "Style packs", ["~BL18~text"]], ["~BL19~", "Style packs", ["~BL19~text"]], ["~BL1~", "Style packs", ["~BL1~text"]], ["~BL20~", "Style packs", ["~BL20~text"]], ["~BL21~", "Style packs", ["~BL21~text"]], ["~BL22~", "Style packs", ["~BL22~text"]], ["~BL23~", "Style packs", ["~BL23~text"]], ["~BL24~", "Style packs", ["~BL24~text"]], ["~BL25~", "Style packs", ["~BL25~text"]], ["~BL26~", "Style packs", ["~BL26~text"]], ["~BL27~", "Style packs", ["~BL27~text"]], ["~BL28~", "Style packs", ["~BL28~text"]], ["~BL29~", "Style packs", ["~BL29~text"]], ["~BL2~", "Style packs", ["~BL2~text"]], ["~BL30~", "Style packs", ["~BL30~text"]], ["~BL31~", "Style packs", ["~BL31~text"]], ["~BL32~", "Style packs", ["~BL32~text"]], ["~BL33~", "Style packs", ["~BL33~text"]], ["~BL34~", "Style packs", ["~BL34~text"]], ["~BL35~", "Style packs", ["~BL35~text"]], ["~BL36~", "Style packs", ["~BL36~text"]], ["~BL37~", "Style packs", ["~BL37~text"]], ["~BL38~", "Style packs", ["~BL38~text"]], ["~BL39~", "Style packs", ["~BL39~text"]], ["~BL3~", "Style packs", ["~BL3~text"]], ["~BL40~", "Style packs", ["~BL40~text"]], ["~BL41~", "Style packs", ["~BL41~text"]], ["~BL42~", "Style packs", ["~BL42~text"]], ["~BL43~", "Style packs", ["~BL43~text"]], ["~BL44~", "Style packs", ["~BL44~text"]], ["~BL45~", "Style packs", ["~BL45~text"]], ["~BL46~", "Style packs", ["~BL46~text"]], ["~BL47~", "Style packs", ["~BL47~text"]], ["~BL48~", "Style packs", ["~BL48~text"]], ["~BL49~", "Style packs", ["~BL49~text"]], ["~BL4~", "Style packs", ["~BL4~text"]], ["~BL50~", "Style packs", ["~BL50~text"]], ["~BL5~", "Style packs", ["~BL5~text"]], ["~BL6~", "Style packs", ["~BL6~text"]], ["~BL7~", "Style packs", ["~BL7~text"]], ["~BL8~", "Style packs", ["~BL8~text"]], ["~BL9~", "Style packs", ["~BL9~text"]], ["~BP10~", "Style packs", ["~BP10~text"]], ["~BP1~", "Style packs", ["~BP1~text"]], ["~BP2~", "Style packs", ["~BP2~text"]], ["~BP3~", "Style packs", ["~BP3~text"]], ["~BP4~", "Style packs", ["~BP4~text"]], ["~BP5~", "Style packs", ["~BP5~text"]], ["~BP6~", "Style packs", ["~BP6~text"]], ["~BP7~", "Style packs", ["~BP7~text"]], ["~BP8~", "Style packs", ["~BP8~text"]], ["~BP9~", "Style packs", ["~BP9~text"]], ["~CANDY~", "Style packs", ["~CANDY~text"]], ["~CHROME~", "Style packs", ["~CHROME~text"]], ["~CPA~", "Style packs", ["~CPA~text"]], ["~CPB~", "Style packs", ["~CPB~text"]], ["~CPC~", "Style packs", ["~CPC~text"]], ["~CPE~", "Style packs", ["~CPE~text"]], ["~CPF~", "Style packs", ["~CPF~text"]], ["~CPG~", "Style packs", ["~CPG~text"]], ["~CPI~", "Style packs", ["~CPI~text"]], ["~CPL~", "Style packs", ["~CPL~text"]], ["~CPO~", "Style packs", ["~CPO~text"]], ["~CPP~", "Style packs", ["~CPP~text"]], ["~CPQ~", "Style packs", ["~CPQ~text"]], ["~CPR~", "Style packs", ["~CPR~text"]], ["~CPS~", "Style packs", ["~CPS~text"]], ["~CPT~", "Style packs", ["~CPT~text"]], ["~CPV~", "Style packs", ["~CPV~text"]], ["~CPY~", "Style packs", ["~CPY~text"]], ["~DW10~", "Style packs", ["~DW10~text"]], ["~DW11~", "Style packs", ["~DW11~text"]], ["~DW12~", "Style packs", ["~DW12~text"]], ["~DW13~", "Style packs", ["~DW13~text"]], ["~DW14~", "Style packs", ["~DW14~text"]], ["~DW15~", "Style packs", ["~DW15~text"]], ["~DW16~", "Style packs", ["~DW16~text"]], ["~DW1~", "Style packs", ["~DW1~text"]], ["~DW2~", "Style packs", ["~DW2~text"]], ["~DW3~", "Style packs", ["~DW3~text"]], ["~DW4~", "Style packs", ["~DW4~text"]], ["~DW5~", "Style packs", ["~DW5~text"]], ["~DW6~", "Style packs", ["~DW6~text"]], ["~DW7~", "Style packs", ["~DW7~text"]], ["~DW8~", "Style packs", ["~DW8~text"]], ["~DW9~", "Style packs", ["~DW9~text"]], ["~FOAM~", "Style packs", ["~FOAM~text"]], ["~FR10~", "Style packs", ["~FR10~text"]], ["~FR11~", "Style packs", ["~FR11~text"]], ["~FR12~", "Style packs", ["~FR12~text"]], ["~FR13~", "Style packs", ["~FR13~text"]], ["~FR14~", "Style packs", ["~FR14~text"]], ["~FR15~", "Style packs", ["~FR15~text"]], ["~FR16~", "Style packs", ["~FR16~text"]], ["~FR17~", "Style packs", ["~FR17~text"]], ["~FR18~", "Style packs", ["~FR18~text"]], ["~FR19~", "Style packs", ["~FR19~text"]], ["~FR1~", "Style packs", ["~FR1~text"]], ["~FR20~", "Style packs", ["~FR20~text"]], ["~FR2~", "Style packs", ["~FR2~text"]], ["~FR3~", "Style packs", ["~FR3~text"]], ["~FR4~", "Style packs", ["~FR4~text"]], ["~FR5~", "Style packs", ["~FR5~text"]], ["~FR6~", "Style packs", ["~FR6~text"]], ["~FR7~", "Style packs", ["~FR7~text"]], ["~FR8~", "Style packs", ["~FR8~text"]], ["~FR9~", "Style packs", ["~FR9~text"]], ["~FROST~", "Style packs", ["~FROST~text"]], ["~GOLD~", "Style packs", ["~GOLD~text"]], ["~GR10~", "Style packs", ["~GR10~text"]], ["~GR11~", "Style packs", ["~GR11~text"]], ["~GR12~", "Style packs", ["~GR12~text"]], ["~GR13~", "Style packs", ["~GR13~text"]], ["~GR14~", "Style packs", ["~GR14~text"]], ["~GR15~", "Style packs", ["~GR15~text"]], ["~GR16~", "Style packs", ["~GR16~text"]], ["~GR17~", "Style packs", ["~GR17~text"]], ["~GR18~", "Style packs", ["~GR18~text"]], ["~GR19~", "Style packs", ["~GR19~text"]], ["~GR1~", "Style packs", ["~GR1~text"]], ["~GR20~", "Style packs", ["~GR20~text"]], ["~GR21~", "Style packs", ["~GR21~text"]], ["~GR22~", "Style packs", ["~GR22~text"]], ["~GR23~", "Style packs", ["~GR23~text"]], ["~GR24~", "Style packs", ["~GR24~text"]], ["~GR25~", "Style packs", ["~GR25~text"]], ["~GR26~", "Style packs", ["~GR26~text"]], ["~GR27~", "Style packs", ["~GR27~text"]], ["~GR28~", "Style packs", ["~GR28~text"]], ["~GR29~", "Style packs", ["~GR29~text"]], ["~GR2~", "Style packs", ["~GR2~text"]], ["~GR30~", "Style packs", ["~GR30~text"]], ["~GR31~", "Style packs", ["~GR31~text"]], ["~GR32~", "Style packs", ["~GR32~text"]], ["~GR33~", "Style packs", ["~GR33~text"]], ["~GR34~", "Style packs", ["~GR34~text"]], ["~GR35~", "Style packs", ["~GR35~text"]], ["~GR36~", "Style packs", ["~GR36~text"]], ["~GR37~", "Style packs", ["~GR37~text"]], ["~GR38~", "Style packs", ["~GR38~text"]], ["~GR39~", "Style packs", ["~GR39~text"]], ["~GR3~", "Style packs", ["~GR3~text"]], ["~GR40~", "Style packs", ["~GR40~text"]], ["~GR41~", "Style packs", ["~GR41~text"]], ["~GR42~", "Style packs", ["~GR42~text"]], ["~GR43~", "Style packs", ["~GR43~text"]], ["~GR44~", "Style packs", ["~GR44~text"]], ["~GR45~", "Style packs", ["~GR45~text"]], ["~GR46~", "Style packs", ["~GR46~text"]], ["~GR47~", "Style packs", ["~GR47~text"]], ["~GR48~", "Style packs", ["~GR48~text"]], ["~GR49~", "Style packs", ["~GR49~text"]], ["~GR4~", "Style packs", ["~GR4~text"]], ["~GR50~", "Style packs", ["~GR50~text"]], ["~GR5~", "Style packs", ["~GR5~text"]], ["~GR6~", "Style packs", ["~GR6~text"]], ["~GR7~", "Style packs", ["~GR7~text"]], ["~GR8~", "Style packs", ["~GR8~text"]], ["~GR9~", "Style packs", ["~GR9~text"]], ["~GRAPE~", "Style packs", ["~GRAPE~text"]], ["~GUM~", "Style packs", ["~GUM~text"]], ["~HK10~", "Style packs", ["~HK10~text"]], ["~HK11~", "Style packs", ["~HK11~text"]], ["~HK12~", "Style packs", ["~HK12~text"]], ["~HK13~", "Style packs", ["~HK13~text"]], ["~HK14~", "Style packs", ["~HK14~text"]], ["~HK15~", "Style packs", ["~HK15~text"]], ["~HK16~", "Style packs", ["~HK16~text"]], ["~HK17~", "Style packs", ["~HK17~text"]], ["~HK18~", "Style packs", ["~HK18~text"]], ["~HK19~", "Style packs", ["~HK19~text"]], ["~HK1~", "Style packs", ["~HK1~text"]], ["~HK20~", "Style packs", ["~HK20~text"]], ["~HK21~", "Style packs", ["~HK21~text"]], ["~HK22~", "Style packs", ["~HK22~text"]], ["~HK23~", "Style packs", ["~HK23~text"]], ["~HK24~", "Style packs", ["~HK24~text"]], ["~HK25~", "Style packs", ["~HK25~text"]], ["~HK26~", "Style packs", ["~HK26~text"]], ["~HK27~", "Style packs", ["~HK27~text"]], ["~HK28~", "Style packs", ["~HK28~text"]], ["~HK29~", "Style packs", ["~HK29~text"]], ["~HK2~", "Style packs", ["~HK2~text"]], ["~HK30~", "Style packs", ["~HK30~text"]], ["~HK3~", "Style packs", ["~HK3~text"]], ["~HK4~", "Style packs", ["~HK4~text"]], ["~HK5~", "Style packs", ["~HK5~text"]], ["~HK6~", "Style packs", ["~HK6~text"]], ["~HK7~", "Style packs", ["~HK7~text"]], ["~HK8~", "Style packs", ["~HK8~text"]], ["~HK9~", "Style packs", ["~HK9~text"]], ["~HOLO~", "Style packs", ["~HOLO~text"]], ["~KEY~", "Style packs", ["~KEY~text"]], ["~LAVA~", "Style packs", ["~LAVA~text"]], ["~LEMON~", "Style packs", ["~LEMON~text"]], ["~MATCHA~", "Style packs", ["~MATCHA~text"]], ["~MG10~", "Style packs", ["~MG10~text"]], ["~MG11~", "Style packs", ["~MG11~text"]], ["~MG12~", "Style packs", ["~MG12~text"]], ["~MG13~", "Style packs", ["~MG13~text"]], ["~MG14~", "Style packs", ["~MG14~text"]], ["~MG15~", "Style packs", ["~MG15~text"]], ["~MG16~", "Style packs", ["~MG16~text"]], ["~MG1~", "Style packs", ["~MG1~text"]], ["~MG2~", "Style packs", ["~MG2~text"]], ["~MG3~", "Style packs", ["~MG3~text"]], ["~MG4~", "Style packs", ["~MG4~text"]], ["~MG5~", "Style packs", ["~MG5~text"]], ["~MG6~", "Style packs", ["~MG6~text"]], ["~MG7~", "Style packs", ["~MG7~text"]], ["~MG8~", "Style packs", ["~MG8~text"]], ["~MG9~", "Style packs", ["~MG9~text"]], ["~MINT~", "Style packs", ["~MINT~text"]], ["~NE~", "Style packs", ["~NE~text"]], ["~NIGHT~", "Style packs", ["~NIGHT~text"]], ["~OLA~", "Style packs", ["~OLA~text"]], ["~OLE~", "Style packs", ["~OLE~text"]], ["~OLM~", "Style packs", ["~OLM~text"]], ["~OLR~", "Style packs", ["~OLR~text"]], ["~OLV~", "Style packs", ["~OLV~text"]], ["~OL~", "Style packs", ["~OL~text"]], ["~OR10~", "Style packs", ["~OR10~text"]], ["~OR11~", "Style packs", ["~OR11~text"]], ["~OR12~", "Style packs", ["~OR12~text"]], ["~OR13~", "Style packs", ["~OR13~text"]], ["~OR14~", "Style packs", ["~OR14~text"]], ["~OR15~", "Style packs", ["~OR15~text"]], ["~OR16~", "Style packs", ["~OR16~text"]], ["~OR17~", "Style packs", ["~OR17~text"]], ["~OR18~", "Style packs", ["~OR18~text"]], ["~OR19~", "Style packs", ["~OR19~text"]], ["~OR1~", "Style packs", ["~OR1~text"]], ["~OR20~", "Style packs", ["~OR20~text"]], ["~OR21~", "Style packs", ["~OR21~text"]], ["~OR22~", "Style packs", ["~OR22~text"]], ["~OR23~", "Style packs", ["~OR23~text"]], ["~OR24~", "Style packs", ["~OR24~text"]], ["~OR25~", "Style packs", ["~OR25~text"]], ["~OR26~", "Style packs", ["~OR26~text"]], ["~OR27~", "Style packs", ["~OR27~text"]], ["~OR28~", "Style packs", ["~OR28~text"]], ["~OR29~", "Style packs", ["~OR29~text"]], ["~OR2~", "Style packs", ["~OR2~text"]], ["~OR30~", "Style packs", ["~OR30~text"]], ["~OR31~", "Style packs", ["~OR31~text"]], ["~OR32~", "Style packs", ["~OR32~text"]], ["~OR33~", "Style packs", ["~OR33~text"]], ["~OR34~", "Style packs", ["~OR34~text"]], ["~OR35~", "Style packs", ["~OR35~text"]], ["~OR36~", "Style packs", ["~OR36~text"]], ["~OR37~", "Style packs", ["~OR37~text"]], ["~OR38~", "Style packs", ["~OR38~text"]], ["~OR39~", "Style packs", ["~OR39~text"]], ["~OR3~", "Style packs", ["~OR3~text"]], ["~OR40~", "Style packs", ["~OR40~text"]], ["~OR41~", "Style packs", ["~OR41~text"]], ["~OR42~", "Style packs", ["~OR42~text"]], ["~OR43~", "Style packs", ["~OR43~text"]], ["~OR44~", "Style packs", ["~OR44~text"]], ["~OR45~", "Style packs", ["~OR45~text"]], ["~OR46~", "Style packs", ["~OR46~text"]], ["~OR47~", "Style packs", ["~OR47~text"]], ["~OR48~", "Style packs", ["~OR48~text"]], ["~OR49~", "Style packs", ["~OR49~text"]], ["~OR4~", "Style packs", ["~OR4~text"]], ["~OR50~", "Style packs", ["~OR50~text"]], ["~OR5~", "Style packs", ["~OR5~text"]], ["~OR6~", "Style packs", ["~OR6~text"]], ["~OR7~", "Style packs", ["~OR7~text"]], ["~OR8~", "Style packs", ["~OR8~text"]], ["~OR9~", "Style packs", ["~OR9~text"]], ["~PASTEL~", "Style packs", ["~PASTEL~text"]], ["~PL10~", "Style packs", ["~PL10~text"]], ["~PL11~", "Style packs", ["~PL11~text"]], ["~PL12~", "Style packs", ["~PL12~text"]], ["~PL13~", "Style packs", ["~PL13~text"]], ["~PL14~", "Style packs", ["~PL14~text"]], ["~PL15~", "Style packs", ["~PL15~text"]], ["~PL16~", "Style packs", ["~PL16~text"]], ["~PL1~", "Style packs", ["~PL1~text"]], ["~PL2~", "Style packs", ["~PL2~text"]], ["~PL3~", "Style packs", ["~PL3~text"]], ["~PL4~", "Style packs", ["~PL4~text"]], ["~PL5~", "Style packs", ["~PL5~text"]], ["~PL6~", "Style packs", ["~PL6~text"]], ["~PL7~", "Style packs", ["~PL7~text"]], ["~PL8~", "Style packs", ["~PL8~text"]], ["~PL9~", "Style packs", ["~PL9~text"]], ["~PS10~", "Style packs", ["~PS10~text"]], ["~PS1~", "Style packs", ["~PS1~text"]], ["~PS2~", "Style packs", ["~PS2~text"]], ["~PS3~", "Style packs", ["~PS3~text"]], ["~PS4~", "Style packs", ["~PS4~text"]], ["~PS5~", "Style packs", ["~PS5~text"]], ["~PS6~", "Style packs", ["~PS6~text"]], ["~PS7~", "Style packs", ["~PS7~text"]], ["~PS8~", "Style packs", ["~PS8~text"]], ["~PS9~", "Style packs", ["~PS9~text"]], ["~PU10~", "Style packs", ["~PU10~text"]], ["~PU11~", "Style packs", ["~PU11~text"]], ["~PU12~", "Style packs", ["~PU12~text"]], ["~PU13~", "Style packs", ["~PU13~text"]], ["~PU14~", "Style packs", ["~PU14~text"]], ["~PU15~", "Style packs", ["~PU15~text"]], ["~PU16~", "Style packs", ["~PU16~text"]], ["~PU17~", "Style packs", ["~PU17~text"]], ["~PU18~", "Style packs", ["~PU18~text"]], ["~PU19~", "Style packs", ["~PU19~text"]], ["~PU1~", "Style packs", ["~PU1~text"]], ["~PU20~", "Style packs", ["~PU20~text"]], ["~PU21~", "Style packs", ["~PU21~text"]], ["~PU22~", "Style packs", ["~PU22~text"]], ["~PU23~", "Style packs", ["~PU23~text"]], ["~PU24~", "Style packs", ["~PU24~text"]], ["~PU25~", "Style packs", ["~PU25~text"]], ["~PU26~", "Style packs", ["~PU26~text"]], ["~PU27~", "Style packs", ["~PU27~text"]], ["~PU28~", "Style packs", ["~PU28~text"]], ["~PU29~", "Style packs", ["~PU29~text"]], ["~PU2~", "Style packs", ["~PU2~text"]], ["~PU30~", "Style packs", ["~PU30~text"]], ["~PU31~", "Style packs", ["~PU31~text"]], ["~PU32~", "Style packs", ["~PU32~text"]], ["~PU33~", "Style packs", ["~PU33~text"]], ["~PU34~", "Style packs", ["~PU34~text"]], ["~PU35~", "Style packs", ["~PU35~text"]], ["~PU36~", "Style packs", ["~PU36~text"]], ["~PU37~", "Style packs", ["~PU37~text"]], ["~PU38~", "Style packs", ["~PU38~text"]], ["~PU39~", "Style packs", ["~PU39~text"]], ["~PU3~", "Style packs", ["~PU3~text"]], ["~PU40~", "Style packs", ["~PU40~text"]], ["~PU41~", "Style packs", ["~PU41~text"]], ["~PU42~", "Style packs", ["~PU42~text"]], ["~PU43~", "Style packs", ["~PU43~text"]], ["~PU44~", "Style packs", ["~PU44~text"]], ["~PU45~", "Style packs", ["~PU45~text"]], ["~PU46~", "Style packs", ["~PU46~text"]], ["~PU47~", "Style packs", ["~PU47~text"]], ["~PU48~", "Style packs", ["~PU48~text"]], ["~PU49~", "Style packs", ["~PU49~text"]], ["~PU4~", "Style packs", ["~PU4~text"]], ["~PU50~", "Style packs", ["~PU50~text"]], ["~PU5~", "Style packs", ["~PU5~text"]], ["~PU6~", "Style packs", ["~PU6~text"]], ["~PU7~", "Style packs", ["~PU7~text"]], ["~PU8~", "Style packs", ["~PU8~text"]], ["~PU9~", "Style packs", ["~PU9~text"]], ["~SEAL~", "Style packs", ["~SEAL~text"]], ["~SHM~", "Style packs", ["~SHM~text"]], ["~SKY~", "Style packs", ["~SKY~text"]], ["~STICK~", "Style packs", ["~STICK~text"]], ["~SUN~", "Style packs", ["~SUN~text"]], ["~UV~", "Style packs", ["~UV~text"]], ["~WN10~", "Style packs", ["~WN10~text"]], ["~WN1~", "Style packs", ["~WN1~text"]], ["~WN2~", "Style packs", ["~WN2~text"]], ["~WN3~", "Style packs", ["~WN3~text"]], ["~WN4~", "Style packs", ["~WN4~text"]], ["~WN5~", "Style packs", ["~WN5~text"]], ["~WN6~", "Style packs", ["~WN6~text"]], ["~WN7~", "Style packs", ["~WN7~text"]], ["~WN8~", "Style packs", ["~WN8~text"]], ["~WN9~", "Style packs", ["~WN9~text"]], ["Gel Bingo Chips", "Orbs and bubbles", ["%bingo.R(text)", "%bingo.O(text)", "%bingo.GL(text)", "%bingo.Y(text)", "%bingo.L(text)", "%bingo.G(text)", "%bingo.TU(text)", "%bingo.T(text)", "%bingo.C(text)", "%bingo.B(text)", "%bingo.PR(text)", "%bingo.PK(text)", "%bingo.W(text)", "%bingo.FG(text)", "%bingo.SL(text)", "%bingo.BK(text)"]], ["Gel Game Chips", "Orbs and bubbles", ["%game.R(text)", "%game.O(text)", "%game.GL(text)", "%game.L(text)", "%game.TU(text)", "%game.B(text)", "%game.PR(text)", "%game.PK(text)"]], ["Milky Gel Lozenge Chips", "Gel and glass", ["%milk.R(text)", "%milk.CR(text)", "%milk.CO(text)", "%milk.O(text)", "%milk.GL(text)", "%milk.Y(text)", "%milk.V(text)", "%milk.L(text)", "%milk.M(text)", "%milk.G(text)", "%milk.TU(text)", "%milk.C(text)", "%milk.S(text)", "%milk.B(text)", "%milk.IN(text)", "%milk.PR(text)", "%milk.MG(text)", "%milk.PK(text)", "%milk.W(text)", "%milk.SL(text)"]], ["Liquid Pool Chips", "Gel and glass", ["%floor.R(text)", "%floor.O(text)", "%floor.GL(text)", "%floor.L(text)", "%floor.TU(text)", "%floor.B(text)", "%floor.PR(text)", "%floor.PK(text)"]], ["Dual-Edge Glass Lens Chips", "Gel and glass", ["%edge.R(text)", "%edge.O(text)", "%edge.GL(text)", "%edge.L(text)", "%edge.TU(text)", "%edge.B(text)", "%edge.PR(text)", "%edge.PK(text)"]], ["Sea-Glass Pebble Chips", "Gel and glass", ["%sea.R(text)", "%sea.O(text)", "%sea.GL(text)", "%sea.Y(text)", "%sea.L(text)", "%sea.G(text)", "%sea.TU(text)", "%sea.T(text)", "%sea.C(text)", "%sea.B(text)", "%sea.PR(text)", "%sea.PK(text)", "%sea.W(text)", "%sea.FG(text)", "%sea.SL(text)"]], ["Gel Cling Chips", "Gel and glass", ["%cling.R(text)", "%cling.O(text)", "%cling.GL(text)", "%cling.L(text)", "%cling.TU(text)", "%cling.B(text)", "%cling.PR(text)", "%cling.PK(text)"]], ["Lacquer Highlights", "Annotate pens", ["#R.lacquer(text)", "#O.lacquer(text)", "#GL.lacquer(text)", "#Y.lacquer(text)", "#L.lacquer(text)", "#G.lacquer(text)", "#TU.lacquer(text)", "#T.lacquer(text)", "#C.lacquer(text)", "#B.lacquer(text)", "#PR.lacquer(text)", "#PK.lacquer(text)", "#SL.lacquer(text)"]], ["Papercut Highlights", "Annotate pens", ["#R.papercut(text)", "#O.papercut(text)", "#GL.papercut(text)", "#Y.papercut(text)", "#L.papercut(text)", "#G.papercut(text)", "#TU.papercut(text)", "#T.papercut(text)", "#C.papercut(text)", "#B.papercut(text)", "#PR.papercut(text)", "#PK.papercut(text)", "#SL.papercut(text)"]]]
def fn_root_o5if_5(root):
    use strict
    FB = root.Flowbin
    K = (FB.kdUI := FB.kdUI or {})
    # rainbow order for the color variations of one style
    RAINBOW = {"R": 0, "RD": 0, "O": 1, "OR": 1, "GL": 2, "AM": 2, "Y": 3, "L": 4, "LM": 4, "G": 5, "TU": 6, "T": 7, "AQ": 7.5, "C": 8, "SK": 8.5, "B": 9, "I": 10, "V": 10.5, "P": 11, "PR": 11, "K": 12, "PK": 12, "M": 13, "MG": 13, "W": 20, "SL": 21, "S": 21, "F": 22, "FG": 22, "D": 23, "BK": 24}
    BADGE_RAINBOW = ["red", "orange", "yellow", "lime", "green", "teal", "sky", "blue", "indigo", "purple", "pink", "gray"]
    def colorRank(code):
        m = regex(r"[A-Z]{1,2}", "").exec(code.replace(regex(r"text", ""), ""))
        return RAINBOW[m[0]] if m and RAINBOW[m[0]] != None else None
    def rainbow(codes):
        if codes.length < 6:
            return codes
        def map_c_7(c):
            return colorRank(c)
        r = codes.map(map_c_7)
        def keep_x_6(x):
            return x != None
        if r.filter(keep_x_6).length < codes.length * 0.6:
            return codes
        def map_c_8(c, i):
            return [c, 99 if r[i] == None else r[i], i]
        def compare_a_10(a, b):
            return a[1] - b[1] or a[2] - b[2]
        def map_x_12(x):
            return x[0]
        return codes.map(map_c_8).sort(compare_a_10).map(map_x_12)
    BADGE_COLORS = ["blue", "sky", "teal", "green", "lime", "yellow", "orange", "red", "pink", "purple", "indigo", "gray"]
    BADGE_STYLES = ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"]
    cats = None
    CORE = ["Bubble Chips", "Aero Chips", "Gel Orbs", "Gel Highlights", "Gel Boxes", "Jelly Chips", "Gel Flags", "Gel Tabs", "Gel Drops", "Gel Labels", "Gel Tickets", "Gel Speech", "Gel Keycaps", "Gel Dogears", "Gel Underlines", "Gel Strikes", "Corner Brackets", "Gel Selects", "Color Inks", "Double Marker Chips", "Gel Flow", "Squiggle Mark Chips"]
    CORE_NAMES = {"Bubble Chips": "Bubble chip", "Aero Chips": "Aero chip", "Gel Orbs": "Gel orb", "Gel Highlights": "Gel highlight", "Gel Boxes": "Gel box", "Jelly Chips": "Jelly chip", "Gel Flags": "Gel flag", "Gel Tabs": "Gel tab", "Gel Drops": "Gel drop", "Gel Labels": "Gel label", "Gel Tickets": "Gel ticket", "Gel Speech": "Gel speech", "Gel Keycaps": "Gel keycap", "Gel Dogears": "Gel dog-ear", "Gel Underlines": "Gel underline", "Gel Strikes": "Gel strike", "Corner Brackets": "Corner brackets", "Gel Selects": "Gel select", "Color Inks": "Color ink", "Double Marker Chips": "Double marker", "Gel Flow": "Gel flow", "Squiggle Mark Chips": "Squiggle mark"}
    def catalog():
        if cats:
            return cats
        out = Map()
        def add(cat, st):
            if not out.has(cat):
                out.set(cat, [])
            out.get(cat).push(st)
        def fix(name, codes):
            def map_c_9(c):
                return c.replace(regex(r"^=([A-Z]+)=text$", ""), "=$1=text=$1=")
            def map_c_10(c):
                return c.replace(regex(r"^;([A-Z]+);text$", ""), ";$1;text;$1;")
            return codes.map(map_c_9) if name == "Gel Orbs" else (codes.map(map_c_10) if name == "Gel Stones" else codes)
        def each_5([name, cat, codes]):
            if cat == "Blocks":
                return
            codes = fix(name, codes)
            codes = rainbow(codes)
            add(cat, {"name": name, "codes": codes})
            if CORE.includes(name):
                add("Core", {"name": CORE_NAMES[name] or name, "codes": codes})
        (root.FBKDCAT or []).forEach(each_5)
        core = out.get("Core") or []
        def compare_a_11(a, b):
            def find_index_n(n):
                return (CORE_NAMES[n] or n) == a.name
            def find_index_n_2(n):
                return (CORE_NAMES[n] or n) == b.name
            return CORE.findIndex(find_index_n) - CORE.findIndex(find_index_n_2)
        core.sort(compare_a_11)
        def each_s_3(s):
            def map_c_11(c):
                return "{badge text | " + c + " | " + s + "}"
            return add("Badges", {"name": s + " badge", "codes": BADGE_RAINBOW.map(map_c_11), "names": BADGE_RAINBOW})
        BADGE_STYLES.forEach(each_s_3)
        order = ["Core", "Annotate pens", "Orbs and bubbles", "Gel and glass", "Gel shapes", "Gel finishes", "Jelly", "Aero chips", "Aero marks", "Tickets, tags and keys", "More chips", "Unique styles", "Text effects", "Applets", "Dev and journal", "Style packs", "Badges"]
        cats = []
        SIZE = 60
        def keep_c(c):
            return out.has(c)
        def each_c_2(c):
            l = out.get(c)
            if l.length <= SIZE + 10:
                cats.push({"name": c, "styles": l})
            else:
                n = Math.ceil(l.length / SIZE)
                cfor let i = 0; i < n; i += 1:
                    cats.push({"name": c + " " + (i + 1), "group": c, "styles": l.slice(i * SIZE, (i + 1) * SIZE)})
        order.filter(keep_c).forEach(each_c_2)
        return cats
    K.catalog = catalog
    K.CORE = CORE
    K.CORE_NAMES = CORE_NAMES
fn_root_o5if_5(window if typeof(window) != "undefined" else globalThis)
# Ask Lib (Unlicense / CC0): Lib, the nerdy bear, answers questions about Keydown.
# Lib "trains" on Keydown when you first open him: he reads the chip catalog (kdcatalog.js, made from Keydown.guide()) and a set of hand-written Keydown topics,
# builds a small search index, and then answers by name ("Gel Bubble Chip"), by syntax (#C#text# or ++R+text++) or by topic ("how do I make a heading").
# Every answer is written in Keydown and drawn with the real Keydown engine, so the examples are live chips. Nothing leaves your browser.
def fn_root_o5if_6(root):
    use strict
    FB = root.Flowbin
    UI = FB.ui
    h = UI.h
    ico = UI.ico
    Lib = (FB.lib := {})
    # ---------- what Lib knows by heart ----------
    def T(name, keys, text, sample):
        return {"name": name, "keys": keys, "text": text, "sample": sample}
    TOPICS = [T("Headings", "heading headings title h1 h2 h3 header mega big subtext small dim", "Start a line with `#` marks. One `#` is the biggest heading, six `######` the smallest.\n\n```\n# Heading 1\n## Heading 2\n### Heading 3\n#= Mega header\n-# A small dim line\n```\n\nIn Flowbin headings are always plain: they keep their size and weight but have no color or decoration. `#=` makes a mega header and `-#` a small dim line.", "## Heading 2\n"), T("Bold and italic", "bold italic emphasis strong slant", "Wrap words in `**double stars**` for **bold** and `*single stars*` for *italic*. Press Ctrl B or Ctrl I in the editor to wrap the selection.", "**bold** and *italic*"), T("Underline, strike and wavy", "underline strike strikethrough through wavy squiggle line under", "Three line styles that are Keydown only:\n\n- `__underlined__` gives __underlined__\n- `-_struck through_-` gives -_struck through_-\n- `~_wavy_~` gives ~_wavy_~", "__underlined__ -_struck_- ~_wavy_~"), T("Highlights and pens", "highlight highlighter pen marker annotate ink select box bracket brackets underline strike pens", "The Gel pens mark words in 13 colors. Put the color letter between `#` marks:\n\n- `#Y#highlight##` is a gel highlight\n- `#R#underline#_` underlines, `#R#strike#~` strikes through\n- `#B#box#=` draws a box, `#G#text#]` adds corner brackets, `#P#select#-` selects\n- `#R(ink)` writes in colored ink\n\nColors: R red, O orange, Y yellow, G green, C cyan, B blue, P purple, K pink and more.", "#Y#highlight## #R#box#= #B(ink)"), T("Chips", "chip chips pill label tag colorful gel aero jelly families", "Chips are small colored labels around your words, and Keydown has hundreds of families: Bubble `#C#text#`, Aero `++C+text++`, Gel orb `=Y=text=Y=`, Jelly `#/C/text/` and many more. Each family comes in about 16 colors. The color is a letter like `R` red, `O` orange, `Y` yellow, `G` green, `C` cyan, `B` blue, `P` purple.\n\nPress the **Chips** button in the editor to browse every style, hover a circle for its name and click it to see the same style in other colors.", "#C#bubble# ++O+aero++ #/G/jelly/"), T("Lists and bullets", "list lists bullet bullets numbered checklist todo task indent", "Lists start with a mark:\n\n```\n- a bullet\n+ another style\n. and another\n1. a numbered step\n- [ ] a checklist item\n- [x] a finished one\n|one indent step\n```\n\nThe bullet marks `- + . ~ =` each have their own look.", "- one\n- two\n- [ ] tick me"), T("Quotes and callouts", "quote quotes blockquote callout note tip warning alert box aside", "Start a line with `>` for a quote. Other marks give styled quotes: `!>` warning, `?>` question, `>>` aside, `%>` success, and more (the Quote menu in the editor lists all 15).\n\nFor bigger boxes use blocks:\n\n```\n::note Heads up\nSome text.\n::end\n```\n\n`::tip` and `::warning` work the same way.", "> A quote\n!> A warning"), T("Code", "code fence monospace snippet terminal inline", "Use backticks for `inline code`. For a block, fence it with three backticks and add a language and optionally a style and a title: ` ```js{terminal|app.js} `. Fenced blocks keep every character exactly as you typed it.", "`inline code`"), T("Tables", "table tables rows columns grid csv", "Write rows between pipes and add a separator row under the header:\n\n```\n| Name | Role |\n|---|---|\n| Ann | Lead |\n```\n\nIn a Flowbin database you can also publish rows as a form or JSON.", "| A | B |\n|---|---|\n| 1 | 2 |"), T("Math", "math latex equation formula $ formulae", "Put LaTeX between dollar signs: `$x^2 + y^2 = z^2$` for inline math and `$$ ... $$` for a display equation.", "$x^2 + y^2 = z^2$"), T("Links and page links", "link links url page wiki backlink reference", "Link to a page in your workspace with double brackets: `[[Page title]]`. Link to the web with `[words](https://example.com)`. Flowbin keeps a Backlinks list for every page.", "[[Welcome to Flowbin]]"), T("Blocks", "block blocks columns accordion agenda toc contents date divider page break pagebreak foldout", "Blocks start with `::`. Some one-liners: `::toc 3 Contents`, `::date`, `::pagebreak`, `::divider{gel|Section}`. Some wrap text until `::end`: `::columns 2` (split with `|||`), `::accordion` (with `@item Question`), `::agenda`, `::note`, `::tip`, `::warning`. The Blocks menu in the editor inserts them for you.", "::date"), T("Newest chips and highlights", "new newest newer latest recent bingo game milk milky pool floor lens edge sea glass cling prism jelly lacquer papercut percent family", "The newest chips are written `%family.color(text)`: a percent sign, the family, a dot, a color letter and your words in brackets.\n\n- `%bingo.C(text)` Gel Bingo: %bingo.C(Aa)\n- `%game.G(text)` Gel Game: %game.G(Aa)\n- `%milk.R(text)` Milky Gel: %milk.R(Aa)\n- `%floor.B(text)` Liquid Pool: %floor.B(Aa)\n- `%edge.O(text)` Glass Lens: %edge.O(Aa)\n- `%sea.C(text)` Sea-Glass: %sea.C(Aa)\n- `%cling.P(text)` Gel Cling: %cling.P(Aa)\n- `%prism.1(text)` Prism Capsule: %prism.1(Aa)\n- `%jelly.R(text)` Jelly Bubble: %jelly.R(Aa)\n\nThere are also two new highlights: `#C.lacquer(text)` gives #C.lacquer(Lacquer) and `#Y.papercut(text)` gives #Y.papercut(Papercut).", "%bingo.C(Bingo) %game.G(Game) %milk.R(Milk) %sea.C(Sea) #Y.papercut(Papercut)"), T("Badges", "badge badges status label icon", "A badge is a little pill with an optional icon: `{badge Words | color | style | icon}`. There are 12 colors (blue, sky, teal, green, lime, yellow, orange, red, pink, purple, indigo, gray) and 11 styles (soft, solid, outline, dashed, pill, square, tag, glow, gradient, glass, dot).", "{badge Ready | green | soft}"), T("Spoilers", "spoiler hidden secret reveal", "Hide words until they are clicked with `*sp(secret words)`.", "*sp(the butler did it)"), T("Small text tags", "tag tags sub sup subscript superscript kbd keyboard mono monospace spaced upper lower drop cap boxed mark", "Wrap words in a tag and its closing twin: `{sub}2{/sub}` subscript, `{sup}2{/sup}` superscript, `{kbd}Ctrl{/kbd}` key, `{mono}`, `{mark}`, `{boxed}`, `{spaced}`, `{upper}`, `{lower}` and `{drop}` for a drop cap.", "H{sub}2{/sub}O"), T("Footnotes", "footnote footnotes citation cite abbreviation abbr", "Mark a note with `[^1]` and define it anywhere with `[^1]: the text`. Abbreviations: `*[HTML]: HyperText Markup Language`.", ""), T(".kd files", "kd file files header directive settings plainheaders orientation size page", "A `.kd` file is plain Keydown text. Settings go in `{{key=value}}` lines at the very top, for example `{{size=A4}}`, `{{orientation=landscape}}` and `{{plainheaders=true}}`. Flowbin always draws plain headers.", ""), T("Unique styles", "unique families family numbered styles neon lava", "There are over 4,000 unique styles written as `@family-N@text@`, for example `@neontube-1@glow@`. The Chips picker has a Unique styles page with the families.", "@neontube-1@neon@"), T("Page shortcuts in Flowbin", "shortcut shortcuts keys editor edit slash menu ctrl", "Press Ctrl E to edit a page, `/` for the block menu while writing, Ctrl B and Ctrl I for bold and italic, and Ctrl K for search. The toolbar has menus for text styles, headings, quotes, lists, chips and blocks.", ""), T("Who is Lib", "lib who you bear mascot nerd name yourself", "I am Lib, a bear who reads Keydown for fun. Froggy and Bun are my friends. I know every chip, tag and block by heart, and everything I say is written in Keydown too.", "")]
    # ---------- training: build the index ----------
    STOP = Set("a an the is are was be to of in on for and or what whats how do does did i you me my can could would should make use using show tell about with it its this that please give want need like style styles chip chips syntax code".split(" "))
    def words(s):
        return String(s or "").toLowerCase().replace(regex(r"[^a-z0-9 ]+", "g"), " ").split(regex(r"\s+", "")).filter(Boolean)
    def keyWords(s):
        def keep_w_10(w):
            return not STOP.has(w)
        return words(s).filter(keep_w_10)
    def esc(s):
        return String(s).replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&")
    index = None
    training = None
    CATINFO = {"Core": "the everyday favorites", "Annotate pens": "pens that mark words like a highlighter", "Orbs and bubbles": "round glossy chips", "Gel and glass": "glossy gel chips", "Gel shapes": "gel chips in different shapes", "Gel finishes": "gel chips with special finishes", "Jelly": "wobbly, glossy jelly chips", "Aero chips": "glassy Frutiger Aero chips", "Aero marks": "Aero chips with a little mark on them", "Tickets, tags and keys": "tickets, tags and keycaps", "More chips": "more chip families", "Unique styles": "numbered unique styles", "Text effects": "tags that change how words look", "Applets": "clickable mini apps", "Dev and journal": "developer and journal tags", "Style packs": "big packs of styles", "Badges": "pills with icons"}
    def colorToken(code):
        m = regex(r"[A-Z]{1,2}", "").exec(code.replace(regex(r"text", ""), ""))
        return m[0] if m else ""
    def patternOf(code):
        i = code.indexOf("text")
        if i < 0:
            return None
        pre = code.slice(0, i)
        suf = code.slice(i + 4)
        tok = colorToken(code)
        if not tok:
            return None
        def part(s, first):
            out = ""
            used = first
            rx = RegExp(esc(tok), "g")
            last = 0
            let m
            while (m := rx.exec(s)):
                out += s.slice(last, m.index).split("").map(esc).join("") + ("\\1" if used else "([A-Z]{1,2})")
                used = True
                last = m.index + tok.length
            return {"re": out + s.slice(last).split("").map(esc).join(""), "used": used}
        a = part(pre, False)
        b = part(suf, a.used)
        shape = pre.split(tok).join("C") + "text" + suf.split(tok).join("C")
        return {"re": RegExp("^" + a.re + "(.+?)" + b.re + "$"), "pre": pre, "suf": suf, "shape": shape, "tok": tok, "fixed": pre.split(tok).join("").length + suf.split(tok).join("").length}
    # tags like ~G~text~G~: a name between tildes, your words, and the same name again (the closer is optional for some)
    def tagPattern(n):
        return {"re": RegExp("^~" + esc(n) + "~(.+?)(?:~" + esc(n) + "~)?$"), "pre": "~" + n + "~", "suf": "", "shape": "~" + n + "~text~" + n + "~", "tok": "", "fixed": n.length * 2 + 2 + 99}
    def tagForm(e):
        if e._form:
            return e._form
        n = e.tag
        def bad(c):
            d = document.createElement("div")
            try:
                UI.kd(d, c)
            except Exception as x:
                return True
            return d.innerHTML.includes("~")
        e._form = ["~" + n + "~text~" + n + "~"] if not bad("~" + n + "~hello~" + n + "~") else (["~" + n + "~text"] if not bad("~" + n + "~hello") else ["~" + n + "~text~" + n + "~"])
        return e._form
    async def train_2(onStep):
        if index:
            return index
        if training:
            return training
        async def fn_6():
            async def say(t, n):
                onStep and onStep(t, n)
                def fn_r(r):
                    return setTimeout(r, 70)
                await Promise(fn_r)
            entries = []
            cats = Map()
            await say("Reading the Keydown topics", TOPICS.length)
            def each_t_3(t):
                return entries.push({"kind": "topic", "name": t.name, "keys": Set(keyWords(t.name + " " + t.keys)), "topic": t})
            TOPICS.forEach(each_t_3)
            cat = FB.kdUI.catalog() if typeof(FB.kdUI) != "undefined" and FB.kdUI.catalog else []
            n = 0
            seen = Set()
            for c in cat:
                if c.name == "Badges" or c.name == "Core":
                    continue
                await say("Memorizing " + (c.group or c.name), c.styles.length)
                for s in c.styles:
                    home = c.group or c.name
                    key = s.name + "|" + s.codes[0]
                    if seen.has(key):
                        continue
                    seen.add(key)
                    tm = regex(r"^~([A-Z0-9-]+)~text$", "").exec(s.codes[0])
                    pat = tagPattern(tm[1]) if tm else patternOf(s.codes[0])
                    nice = (FB.kdUI.CORE_NAMES or {})[s.name]
                    const e = {"kind": "style", "name": "The " + s.name + " tag" if tm else nice or s.name, "cat": home, "codes": s.codes, "pat": pat, "tag": tm[1] if tm else "", "core": not not nice, "keys": Set(keyWords(s.name + " " + (nice or "") + " " + home + (" core" if nice else "")))}
                    entries.push(e)
                    n += 1
                    if not cats.has(home):
                        cats.set(home, [])
                    cats.get(home).push(e)
            await say("Learning the badges", 11)
            def each_s_4(s):
                return entries.push({"kind": "style", "name": s + " badge", "cat": "Badges", "codes": ["{badge text | blue | " + s + "}"], "pat": None, "keys": Set(["badge", "badges", s])})
            ["soft", "solid", "outline", "dashed", "pill", "square", "tag", "glow", "gradient", "glass", "dot"].forEach(each_s_4)
            # document frequency for weighting
            df = Map()
            def each_e(e):
                def each_k_3(k):
                    return df.set(k, (df.get(k) or 0) + 1)
                return e.keys.forEach(each_k_3)
            entries.forEach(each_e)
            index = {"entries": entries, "cats": cats, "df": df, "styles": n, "topics": TOPICS.length}
            await say("All done", 0)
            return index
        training = fn_6()
        return training
    Lib.train = train_2
    # ---------- finding the answer ----------
    def hash(s):
        x = 0
        cfor let i = 0; i < s.length; i += 1:
            x = x * 31 + s.charCodeAt(i) >>> 0
        return x
    def pick(arr, seed):
        return arr[seed % arr.length]
    def bySyntax(q):
        m = regex(r"`([^`]+)`", "").exec(q)
        raw = (m[1] if m else q).trim()
        if not regex(r"[^A-Za-z0-9 ]", "").test(raw) or regex(r"\s{2,}", "").test(raw):
            return None
        if not regex("[#+=~^!%?*@_\\-/:.,;&|<>(){}[\\]\"'$]", "").test(raw):
            return None
        best = None
        for e in index.entries:
            if e.kind != "style" or not e.pat:
                continue
            mm = e.pat.re.exec(raw)
            if mm:
                const sc = e.pat.fixed
                if not best or sc > best.sc:
                    best = {"e": e, "sc": sc, "color": "" if e.tag else mm[1], "text": mm[1] if e.tag else mm[2]}
            elif e.tag:
                if raw == e.pat.pre and (not best or e.pat.fixed - 2 > best.sc):
                    best = {"e": e, "sc": e.pat.fixed - 2, "color": "", "text": ""}
            else:
                # just the opening part, for example #C#
                op = e.pat.pre.replace(e.pat.tok, "\u0001")
                if op.length > 1 and raw.length >= 2:
                    def map_c_12(c):
                        return "([A-Z]{1,2})" if c == "\u0001" else esc(c)
                    r2 = RegExp("^" + op.split("").map(map_c_12).join("") + "$")
                    m2 = r2.exec(raw)
                    if m2:
                        const sc = e.pat.fixed - 2
                        if not best or sc > best.sc:
                            best = {"e": e, "sc": sc, "color": m2[1], "text": ""}
        if best:
            return best
        # the closest syntax by shape (swap color letters for C and your words for text)
        shapeQ = raw.replace(regex(r"[A-Z]{1,2}", "g"), "C").replace(regex(r"[A-Za-z]{3,}", "g"), "text")
        near = None
        for e in index.entries:
            if e.kind != "style" or not e.pat:
                continue
            s = e.pat.shape.replace(regex(r"[A-Za-z]{3,}", "g"), "text")
            d = sim(shapeQ, s)
            if not near or d > near.d:
                near = {"e": e, "d": d}
        return {"e": near.e, "sc": 0, "near": True} if near and near.d > 0.72 else None
    def sim(a, b):
        if a == b:
            return 1
        n = Math.max(a.length, b.length)
        same = 0
        cfor let i = 0; i < Math.min(a.length, b.length); i += 1:
            if a[i] == b[i]:
                same += 1
        return same / n
    def search(q):
        toks = keyWords(q)
        if not toks.length:
            return []
        N = index.entries.length
        joined = " " + words(q).join(" ") + " "
        def map_e(e):
            sc = 0
            def each_t_4(t):
                if e.keys.has(t):
                    sc += Math.log(1 + N / (index.df.get(t) or 1))
                else:
                    for k in e.keys:
                        if k.length > 3 and t.length > 3 and (k.startsWith(t) or t.startsWith(k)):
                            sc += 0.6 * Math.log(1 + N / (index.df.get(k) or 1))
                            break
            toks.forEach(each_t_4)
            nm = " " + words(e.name).join(" ") + " "
            if joined.includes(nm.replace(regex(r" chips? $", ""), " ")) and words(e.name).length > 1:
                sc += 6
            if joined.includes(nm):
                sc += 3
            return {"e": e, "sc": sc}
        def keep_x_7(x):
            return x.sc > 0
        def compare_a_12(a, b):
            return b.sc - a.sc
        res = index.entries.map(map_e).filter(keep_x_7).sort(compare_a_12)
        return res
    # the first eight colors of the style, in rainbow order (red, orange, gold, yellow, lime, green, turquoise, teal)
    def chipLine(e, n):
        def map_c_13(c):
            return c.replace(regex(r"text", ""), "Aa")
        return e.codes.slice(0, n or 8).map(map_c_13).join(" ")
    def letters(e):
        def map_c_14(c):
            return colorToken(c)
        return e.codes.map(map_c_14).filter(Boolean)
    def fmtSyntax(e):
        return e.pat.shape if e.pat else e.codes[0]
    # ---------- writing the answer (in Keydown) ----------
    def styleAnswer(hit, q, seed):
        e = hit.e
        intro = pick(["Ooh, good pick!", "Great question!", "Ah, a classic!", "Let me pull that book off my shelf...", "I love this one!", "Fun one!"], seed)
        codes = tagForm(e) if e.tag else e.codes
        syn = codes[0] if e.tag else fmtSyntax(e)
        cl = [] if e.tag else letters(e)
        md = intro + " **" + e.name + "** lives in my *" + e.cat + "* shelf: " + (CATINFO[e.cat] or "a family of styles") + (", and it is one of the **Core** favorites" if e.core else "") + ".\n\n"
        md += "**Syntax:** `" + syn + "`\n"
        if e.tag:
            md += "\n(Put your words where `text` is. This one is a tag, not a color.)\n"
        elif e.pat and e.pat.shape != e.codes[0]:
            md += "\n(Swap `C` for a color letter and `text` for your words.)\n"
        md += "\n**Try it:** " + (codes[0].replace(regex(r"text", ""), "Aa") if e.tag else chipLine(e, 8)) + "\n"
        if cl.length > 1:
            def map_c_15(c):
                return "`" + c + "`"
            md += "\n**Colors (" + cl.length + "):** " + cl.map(map_c_15).join(" ") + " in rainbow order.\n"
        if hit.text:
            raw = codes[0].replace(regex(r"text", ""), hit.text) if e.tag else e.codes[0].split(colorToken(e.codes[0])).join(hit.color or colorToken(e.codes[0])).replace(regex(r"text", ""), hit.text)
            md += "\n**Your version:** `" + raw + "`\n\n**Live:** " + raw + "\n"
        fact = "Core styles are the ones I would use first." if e.cat == "Core" else ("Each unique family has dozens of numbered looks." if e.cat == "Unique styles" else "You can find every style in the **Chips** button, hover a circle to read its name.")
        md += "\n-# " + pick(["Fun fact: ", "Nerd note: ", "Pro tip: "], seed + 1) + fact
        return {"md": md, "actions": [{"label": "Insert", "icon": "plus", "kind": "insert", "text": codes[Math.floor(codes.length / 3)] or codes[0]}, {"label": "Open in Chips", "icon": "sparkles", "kind": "chips", "style": e.name}, {"label": "Copy syntax", "icon": "copy", "kind": "copy", "text": codes[0]}, {"label": "Save to Cheatsheet", "icon": "star", "kind": "save", "text": codes[Math.floor(codes.length / 3)] or codes[0], "name": e.name.replace(regex(r" Chips?$", ""), "")}]}
    def topicAnswer(t, seed):
        intro = pick(["Happy to explain!", "Here is the cheat sheet:", "Let me show you!", "Easy one, take a look:", "Time for some Keydown!"], seed)
        md = intro + " **" + t.name + "**\n\n" + t.text
        if t.sample:
            md += "\n\n**You get:** " + t.sample
        return {"md": md, "actions": [{"label": "Insert example", "icon": "plus", "kind": "insert", "text": t.sample}, {"label": "Copy", "icon": "copy", "kind": "copy", "text": t.sample}] if t.sample else []}
    def overview():
        lines = []
        def each_l_5(l, c):
            return lines.push("- **" + c + "** (" + l.length + "): " + (CATINFO[c] or ""))
        index.cats.forEach(each_l_5)
        return {"md": "I have studied **" + index.styles + " chip styles** in " + index.cats.size + " shelves and **" + index.topics + " Keydown topics**. Ask me about any of them!\n\n" + lines.join("\n") + "\n\nTry: *what is a Gel Bubble Chip*, `#C#text#`, *how do I make a table* or *surprise me*.", "actions": []}
    def surprise(seed):
        def keep_e(e):
            return e.kind == "style" and e.cat != "Style packs" and e.cat != "Badges"
        pool = index.entries.filter(keep_e)
        e = pool[(seed + Date.now()) % pool.length]
        r = styleAnswer({"e": e}, "", seed)
        r.md = "Here is a surprise from the shelf!\n\n" + r.md.replace(regex(r"^[^]*?\n\n", ""), "")
        r.md = "Surprise! Meet **" + e.name + "**.\n\n" + r.md.split("\n\n").slice(1).join("\n\n")
        return r
    # small talk: compliments, insults, how are you, who are you, goodbye, sorry
    def social(q, seed):
        t = q.toLowerCase().replace(regex(r"[^a-z0-9' ]+", "g"), " ").replace(regex(r"\s+", "g"), " ").trim()
        if not t or t.split(" ").length > 14:
            return None
        aboutLib = regex(r"\b(you|youre|you're|ur|u|lib|bear|bot)\b", "").test(t) or t.split(" ").length <= 3
        def R(list, acts):
            return {"md": pick(list, seed), "actions": acts or []}
        MORE = [{"kind": "ask", "label": "What do you know?", "icon": "help", "text": "What can you do?"}]
        if aboutLib and regex(r"\b(stupid|dumb|idiot|useless|trash|garbage|suck|sucks|terrible|awful|worst|hate you|shut up|annoying|bad bot|ugly|moron|loser|bad|wrong|rubbish|pathetic|lame|boring)\b", "").test(t) and not regex(r"\b(not|isnt|isn't|never)\s+(stupid|bad|useless)\b", "").test(t):
            return R(["Ouch, that ++O}stung a little++! I am a small bear with a big book, and I do not know everything. Tell me what went wrong and I will ++Y##try again++!", "That is fair, I am #C#still learning#! Tell me what you were looking for and I will dig through my shelves again!", "I hear you! Bad day or bad answer, I am here either way. Ask me again, a bit differently, and I will ++Y##do my best++!", "Okay, okay, I will go back to my ++C}books++! What were you trying to find or write?"], MORE)
        if regex(r"\b(you are|youre|you're|ur|u r|u are)\b.*\b(best|great|awesome|amazing|smart|cool|nice|helpful|good|brilliant|genius|cute|funny|wonderful|fantastic|goat|clever|sweet|kind|perfect|lovely|adorable|the man|a legend|legend)\b|\b(good (bot|bear|boy|job|work|lib)|great (job|work|bear|bot)|nice (job|work|one)|well done|love you|i love lib|i like you|you rock|you rule|you are the best|best (bot|bear|helper)|thank you so much|many thanks|big thanks)\b|^(best|awesome|amazing|brilliant|wow|nice|great|perfect|legend)\b.{0,12}$", "").test(t):
            return R(["Aww, thank you! That made my ++Y##whole day++. Nerding out about ++C}Keydown++ with you is my #O#favorite thing#!", "You are too kind! My ears are turning #PK#pink# under all this fur. Want me to ++Y##write something for you++ or show you a fun style?", "Thank you! I study hard so I can be #G#useful#. Ask me for a ++C}surprise chip++ if you want to celebrate!", "That is so nice of you to say! Back at you, you ask ++Y##great questions++!", "Hehe, thanks! A compliment is worth at least ++O}three honey cakes++ to a bear!"], [{"kind": "ask", "label": "Surprise me", "icon": "sparkle", "text": "Surprise me"}, {"kind": "ask", "label": "Write me a document", "icon": "file", "text": "/write"}])
        if regex(r"^(how are you|how are you doing|how r u|how are u|hows it going|how is it going|whats up|what's up|sup|how do you do|are you ok|you ok|you okay)\b", "").test(t):
            return R(["I am doing #Y.papercut(great), thanks for asking! I just finished reading about ++C}tables++, so I am in a good mood. How about you?", "Wonderful! My shelves are %sea.C(tidy) and my tea is ++O}warm++. What can I help you with today?", "Doing well! A little sleepy, but a good chip question wakes me ++Y##right up++!"], MORE)
        if regex(r"^(who are you|what are you|who is lib|are you (a |an )?(bear|bot|ai|robot|real|human)|what is your name|whats your name|your name)\b", "").test(t):
            return R(["I am %bingo.C(Lib), a nerdy bear who has read all of ++C}Keydown++! I know every chip style, I can explain the syntax, and I can #C.lacquer(write documents) like plans, notes, guides and letters. I am a ++O}small helper++ that runs right here in your browser, not a giant AI!", "%bingo.C(Lib) the bear, at your service! I live in your browser, I have studied Keydown from top to bottom, and I never invent facts when I write a document. I leave a ++Y##yellow chip++ instead!"], MORE)
        if regex(r"^(bye|goodbye|good bye|see you|see ya|cya|good night|goodnight|gtg|later|take care)\b", "").test(t):
            return R(["See you #C.lacquer(soon)! I will be here with my books whenever you need me!", "Goodbye for now! Come back any time, I do not mind being asked the ++C}same thing twice++!", "Take care! Press #C#Ctrl J# when you want me again!"])
        if regex(r"^(sorry|my bad|oops|whoops|excuse me|pardon)\b", "").test(t):
            return R(["No worries at all! Ask me anything, there are #C.lacquer(no bad questions) on my shelves!", "Nothing to be sorry about! Shall we ++C}try again++?"])
        if regex(r"^(lol|haha|hehe|lmao|rofl|funny)\b", "").test(t):
            return R(["Hehe! Bears are funny, it is the ++O}fur++!", "Glad that made you ++Y##smile++!"])
        if regex(r"^(ok|okay|k|alright|sure|yes|yeah|yep|no|nope|nah)$", "").test(t):
            return R(["Alright! Ask me whenever you are ready, I will be right here!", "Okay! Tell me a chip, a syntax or a document to write and I will get going!"], MORE)
        return None
    def reply(qRaw):
        q = String(qRaw or "").trim()
        seed = hash(q.toLowerCase())
        lq = " " + words(q).join(" ") + " "
        if not q:
            return {"md": "Ask me anything about Keydown!", "actions": []}
        if q[0] == "/":
            m = regex(r"^\/(\w+)\s*(.*)$", "").exec(q)
            cmd = m[1].toLowerCase() if m else ""
            arg = m[2].trim() if m else ""
            if cmd == "guide" or cmd == "browse" or cmd == "styles":
                return {"md": "Here is my guide! Pick a shelf, then tap a style to hear all about it.", "guide": arg or "", "actions": []}
            if cmd == "surprise" or cmd == "random":
                return surprise(seed)
            if cmd == "cheatsheet" or cmd == "sheet" or cmd == "favorites":
                return sheetReply()
            if cmd == "save":
                return saveReply(arg)
            if cmd == "help" or cmd == "commands":
                return {"md": "**My commands:**\n\n- `/guide` browse every style by category\n- `/guide jelly` jump to one category\n- `/surprise` a random style\n- `/cheatsheet` open **My Cheatsheet**, your notebook of favorite styles\n- `/save` keep something in it, like `/save %bingo.C(text)`\n- `/summarize` a short summary of your page, your selected text or text you paste\n- `/write` write a document (try *write a project plan for a school garden*)\n- `/help` this list\n\nOr just ask: *what is a Gel Bubble Chip*, `#C#text#` or *how do I make a table*!", "actions": []}
            return {"md": "I do not know the command `/" + cmd + "`! Try `/guide`, `/surprise` or `/help`!", "actions": []}
        if regex(r"^(hi|hello|hey|yo|hiya|good (morning|afternoon|evening))\b", "i").test(q) and q.length < 30:
            return {"md": pick(["Hello there! I am %bingo.C(Lib), the bear who reads ++C}Keydown++ for fun. Ask me about a chip, a syntax like `#C#text#`, or ask me to ++Y##write a document++!", "Hi! %bingo.C(Lib) here, ready to talk ++C}Keydown++. Try *what is a Jelly chip* or paste a syntax!"], seed), "actions": []}
        soc = social(q, seed)
        if soc:
            return soc
        sm = smart(q)
        if sm:
            return sm
        if regex(r"^(thanks|thank you|thx|cool|nice|great|awesome)\b", "i").test(q):
            return {"md": pick(["Anytime! Nerding out about ++C}Keydown++ is my #Y.papercut(favorite hobby)!", "You are welcome! Ask me another one whenever you like, I #C#love# it!"], seed), "actions": []}
        if regex(r"\b(surprise|random|anything)\b", "").test(lq):
            return surprise(seed)
        if regex(r"\b(what (can|do) you|help|categories|shelves|list (all|everything)|everything you know|topics)\b", "").test(lq):
            return overview()
        syn = bySyntax(q)
        if syn and not syn.near:
            return styleAnswer(syn, q, seed)
        res = search(q)
        top = res[0]
        if top and top.sc >= 2:
            main = topicAnswer(top.e.topic, seed) if top.e.kind == "topic" else styleAnswer({"e": top.e}, q, seed)
            def keep_r_3(r):
                return r.sc >= top.sc * 0.62 and r.e != top.e and r.e.kind == "style"
            more = res.slice(1, 6).filter(keep_r_3)
            if more.length:
                def map_r_3(r):
                    return "- " + r.e.codes[0].replace(regex(r"text", ""), "Aa") + " " + r.e.name + " `" + fmtSyntax(r.e) + "`"
                main.md += "\n\n**You might also like:**\n" + more.slice(0, 4).map(map_r_3).join("\n")
            return main
        if syn and syn.near:
            r = styleAnswer({"e": syn.e}, q, seed)
            r.md = "I do not know that exact syntax, but this is the closest one I have studied:\n\n" + r.md
            return r
        def map_r_4(r):
            return "- " + r.e.name
        close = res.slice(0, 4).map(map_r_4).join("\n")
        return {"md": pick(["Hmm, my shelves are quiet on that one!", "I could not find that in ++C}Keydown++!", "That one ++Y##stumped this bear++!"], seed) + " Try the name of a chip (like *Aero chip*), a syntax (like `++R+text++`) or a topic (like *tables*)." + ("\n\nMaybe:\n" + close if close else ""), "actions": [{"label": "What do you know?", "icon": "lightbulb", "kind": "ask", "text": "what can you do"}]}
    Lib.reply = reply
    Lib.SUGGEST = ["What can you do?", "Create a glossy red pill style", "Write a debounce function", "Write a project plan for a school garden", "What is a Gel Bubble Chip?", "Tell me a joke", "/guide", "Can I train my own AI?"]
    # ---------- writing documents ----------
    # A small trained model (libwrite-model.json, ~240 KB) picks the kind of document, plans it and fills it with what you said, using Keydown carefully.
    # It never invents facts: whatever it cannot know is a yellow placeholder chip. See flowbin/libwrite.js and scripts/train_lib_writer.mjs.
    def MODEL_URL():
        return root.__LIBBASE + "libwrite-model.json" if root.__LIBBASE else "libwrite-model.json?v=20261214b"
    PRE_WRITE = regex(r"^\s*(\/write\b|(?:please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(?:write|draft|create|make|prepare|compose|generate|put together|build|produce|give me|plan|outline|summari[sz]e|compare)\b|(?:a|an|my|the)\s+(?:readme|changelog|cover letter|press release|faq)\b)", "i")
    AGAIN = regex(r"^\s*(?:make it |try |do it |write it |give me )?(shorter|longer|more formal|formal|friendlier|more casual|casual|another|again|a different|different|redo|rewrite)\b", "i")
    lastWrite = None
    def ensure_writer():
        return root.LibWrite.load(MODEL_URL()) if root.LibWrite else Promise.reject(Error("The writer is not here."))
    Lib.ensureWriter = ensure_writer
    # ---------- small helpers: arithmetic, unit conversion, dates ----------
    def smart(q):
        LW = root.LibWrite
        if not LW or not LW.calc:
            return None
        seed = hash(q.toLowerCase())
        c = LW.calc(q)
        if c:
            return {"md": pick(["The answer is ++Y##" + c.text + "++!", "That works out to ++Y##" + c.text + "++!", "Easy! " + c.expr + " = ++Y##" + c.text + "++!"], seed) + "\n\n-# " + c.expr + " = " + c.text, "actions": [{"kind": "copy", "label": "Copy answer", "icon": "copy", "text": c.text}]}
        v = LW.convert(q)
        if v:
            return {"md": "Converting! " + v.line.replace(regex(r" is (.+)$", ""), " is ++Y##$1++") + "!", "actions": [{"kind": "copy", "label": "Copy answer", "icon": "copy", "text": v.text}]}
        d = LW.dateQ(q)
        if d:
            def replace_x(x):
                return x.toUpperCase()
            return {"md": "#C#" + d.name.replace(regex(r"^.", ""), replace_x) + "#: ++Y##" + d.text + "++!" if d.name else "It is ++Y##" + d.text + "++!", "actions": []}
        return None
    # ---------- summaries of your document (only your own sentences are used) ----------
    lastSelText = ""
    def on_selectionchange():
        s = getSelection()
        if not s or s.isCollapsed:
            return
        n = s.anchorNode
        if n and n.parentElement and n.parentElement.closest and n.parentElement.closest(".libquick, .libchat"):
            return
        t = String(s)
        if t.length >= 60:
            lastSelText = t
    document.addEventListener("selectionchange", on_selectionchange)
    SUM_RE = regex(r"^\s*(\/summari[sz]e\b|(?:please |can you |could you |kindly )?(?:summari[sz]e|sum up|give me (?:a |the )?(?:summary|tl;?dr)|tl;?dr|shorten)\b|what(?:'s| is) (?:this|the|my) (?:document|page|doc|note|text|file) about)", "i")
    def wants_summary(q):
        return SUM_RE.test(q)
    Lib.wantsSummary = wants_summary
    def currentDocText(inline):
        if inline and inline.length >= 160:
            return {"text": inline, "from": "what you pasted"}
        if lastSelText and lastSelText.length >= 60:
            return {"text": lastSelText, "from": "your selected text"}
        try:
            m = regex(r"^#\/p\/([\w-]+)", "").exec(location.hash or "")
            if m and FB.get:
                p = FB.get(m[1])
                if p and p.body:
                    return {"text": p.body, "from": "the page \"" + (p.title or "Untitled") + "\""}
        except Exception as e:
            # no page
            pass
        try:
            if root.KdModes and root.KdModes.sourceText:
                const t = root.KdModes.sourceText()
                if t and t.trim().length > 20:
                    return {"text": t, "from": "your document"}
        except Exception as e:
            # no doc
            pass
        try:
            c = document.getElementById("wysiwyg-canvas")
            if c and root.kdDoc and root.kdDoc.sourceOf:
                const t = root.kdDoc.sourceOf(c)
                if t and t.trim().length > 20:
                    return {"text": t, "from": "your document"}
        except Exception as e:
            # no doc
            pass
        ta = document.querySelector("textarea.editor, textarea.filein, #composer textarea")
        if ta and ta.value and ta.value.length > 40:
            return {"text": ta.value, "from": "the text you are writing"}
        return None
    lastSum = None
    def summary_flow(text, opts):
        LW = root.LibWrite
        if not LW or not LW.summarize:
            return None
        opts = Object.assign({}, opts or {})
        low = text.toLowerCase()
        if not opts.length:
            opts.length = "short" if regex(r"\b(short|brief|quick|one line|tiny|tl;?dr)\b", "").test(low) else ("long" if regex(r"\b(long|detailed|full|thorough)\b", "").test(low) else "medium")
        inline = text.replace(SUM_RE, "").replace(regex(r"^[\s:,-]+", ""), "").trim()
        src = opts.source or currentDocText(inline)
        if not src:
            return {"md": "I would love to, but I need a document to read! Open a page, ++Y##select some text++ or paste it after " + "`/summarize`" + " and I will pick out the key sentences!", "actions": []}
        r = LW.summarize(src.text, opts)
        if r.empty:
            return {"md": "That is a bit short to summarize, there are not enough full sentences yet! Write a little more and ask me again!", "actions": []}
        lastSum = {"source": src, "opts": opts}
        st = r.stats
        lines = ["Here is a " + "#C#" + opts.length + "# summary of " + src.from + (" (++C}" + r.title.replace(regex(r"[+#]", "g"), "") + "++)" if r.title and src.from.indexOf(r.title) < 0 else "") + "! I only used ++Y##your own sentences++, so nothing in it is made up.", ""]
        lines.push("**In short:** " + r.sentences[0], "")
        def each_x_9(x):
            return lines.push("- " + x)
        r.sentences.slice(1).forEach(each_x_9)
        if r.terms.length:
            def map_t_2(t):
                return "++C}" + t + "++"
            lines.push("", "**Key terms:** " + r.terms.map(map_t_2).join(" "))
        if r.heads.length > 1:
            lines.push("", "**Sections:** " + r.heads.slice(1, 9).join(", "))
        lines.push("", "-# " + st.words + " words, about " + st.minutes + " min to read, " + st.sections + " section" + ("" if st.sections == 1 else "s") + (", " + st.tasks + " open task" + ("" if st.tasks == 1 else "s") if st.tasks else "") + (", " + st.placeholders + " yellow chip" + ("" if st.placeholders == 1 else "s") + " still to fill in" if st.placeholders else ""))
        def map_x_13(x):
            return "- " + x
        plain = "## Summary\n\n" + r.sentences.map(map_x_13).join("\n") + ("\n\nKey terms: " + r.terms.join(", ") if r.terms.length else "") + "\n"
        return {"md": lines.join("\n"), "actions": [{"kind": "insert", "label": "Insert", "icon": "plus", "text": plain}, {"kind": "copy", "label": "Copy", "icon": "copy", "text": plain}, {"kind": "sum", "label": "Shorter", "icon": "minus", "len": "short"}, {"kind": "sum", "label": "Longer", "icon": "plus", "len": "long"}]}
    Lib.summaryFlow = summary_flow
    # ---------- general facts: only from his small checked shelf, otherwise he says he does not know ----------
    def FACTS_URL():
        return root.__LIBBASE + "libfacts.json" if root.__LIBBASE else "libfacts.json?v=20261214b"
    def ensure_facts():
        return root.LibWrite.loadFacts(FACTS_URL()) if root.LibWrite else Promise.reject(Error("no writer"))
    Lib.ensureFacts = ensure_facts
    def is_social(q):
        return not not social(q, 0)
    Lib.isSocial = is_social
    lastFact = None
    def doc_flow(text):
        LW = root.LibWrite
        if not LW or not LW.askDoc:
            return None
        src = currentDocText("")
        if not src or src.text.length < 60:
            return None
        r = LW.askDoc(src.text, text)
        if not r or not r.length:
            return None
        seed = hash(text.toLowerCase())
        def map_x_14(x):
            return "> " + x
        return {"md": pick(["Here is what I found in ", "From ", "Looking through "], seed) + "#C#" + src.from + "#" + (", the closest sentences:" if r.length > 1 else ", the closest sentence:") + "\n\n" + r.map(map_x_14).join("\n\n") + "\n\nI only quote your own words, so nothing is made up!", "actions": [{"kind": "ask", "label": "Summarize it", "icon": "sparkle", "text": "summarize this"}]}
    Lib.docFlow = doc_flow
    def fact_flow(text):
        LW = root.LibWrite
        if not LW or not LW.factsReady():
            return None
        seed = hash(text.toLowerCase())
        more = regex(r"^\s*(tell me more|more( please)?|what else|anything else|another one|go on|and\??|another)\s*[?!.]*$", "i").test(text)
        if more and lastFact:
            n = LW.factNear(lastFact.q, lastFact.shown)[0]
            if n:
                lastFact.shown.push(n.i)
                return {"md": pick(["Here is something close to that! %bingo.C(Fact) ", "There is more! %bingo.C(Fact) ", "Related, from my shelf: %bingo.C(Fact) "], seed) + n.a, "actions": [{"kind": "ask", "label": "Tell me more", "icon": "sparkle", "text": "tell me more"}]}
            return {"md": "That is everything I know about that one! Try another question, or ask for a ++Y##fun fact++!", "actions": [{"kind": "ask", "label": "A fun fact", "icon": "sparkle", "text": "Tell me a fun fact"}]}
        if LW.kdish(text):
            return None
        if regex(r"^\s*(tell me|give me|got|do you have|share)\s+(a |an |some |another )?(fun |random |cool |interesting )?(bear |animal |science |space )?(fact|facts|trivia)\b|^\s*(another|one more) fact\b|^\s*fun fact", "i").test(text):
            bear = regex(r"bear", "i").test(text)
            a = LW.randomFact(seed % 20 if bear else seed + Date.now() % 1000)
            return {"md": "Here is a #C#fun fact#! " + a, "actions": [{"kind": "ask", "label": "Another fact", "icon": "sparkle", "text": "Tell me a fun fact"}, {"kind": "ask", "label": "A bear fact", "icon": "sparkle", "text": "Tell me a bear fact"}]}
        f = LW.fact(text)
        if f:
            lastFact = {"q": text, "shown": [f.i]}
            return {"md": pick(["Good question! %bingo.C(Fact) ", "Ooh, I know this one! %bingo.C(Fact) ", "Let me check my shelf... %bingo.C(Fact) "], seed) + f.a, "actions": [{"kind": "ask", "label": "Tell me more", "icon": "sparkle", "text": "tell me more"}]}
        if LW.generalQuestion(text):
            def keep_x_8(x):
                return x.score >= 0.34
            near = LW.factNear(LW.fixTypos(text)).filter(keep_x_8).slice(0, 2)
            if near.length:
                def map_x_15(x):
                    return {"kind": "ask", "label": LW.factQuestion(x.i) if LW.factQuestion else "This one", "icon": "help", "text": LW.factQuestion(x.i) if LW.factQuestion else text}
                return {"md": "I am not sure I understood that one! " + "Did you mean one of these?", "actions": near.map(map_x_15)}
            return {"md": pick(["Hmm, that one is not on my shelves!", "I do not know that one, and I would rather say so than guess!"], seed) + " I mostly know ++C}Keydown++, the Radii Office apps and ++Y##writing documents++, plus a shelf of facts about bears, animals, space, the body, science, history and computers. I can also ++Y##calculate++, ++Y##convert units++ and ++Y##summarize your document++. For anything else, a search engine will do better than a small bear!", "actions": [{"kind": "ask", "label": "What do you know?", "icon": "help", "text": "What can you do?"}, {"kind": "ask", "label": "A bear fact", "icon": "sparkle", "text": "Tell me a bear fact"}]}
        return None
    Lib.factFlow = fact_flow
    # ---------- skills: the style maker, the code helper and the chatty side (see libskills.js) ----------
    def esc2(t):
        def replace_c_3(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String(t).replace(regex(r'[&<>"]', "g"), replace_c_3)
    def skill_flow(text, kind):
        SK = root.LibSkills
        if not SK:
            return None
        seed = hash(text.toLowerCase())
        if kind == "style":
            const r = SK.style(text)
            if r.ask:
                def map_t_3(t):
                    return {"kind": "ask", "label": t.replace(regex(r"^(Create|Make|Design) an? ", ""), ""), "icon": "sparkle", "text": t}
                return {"md": "I would love to design a style with you! Describe it in your own words, with a ++C}color++, a ++C}finish++ (glossy, flat, glass, neon, outline, striped, dotted, rainbow, gradient, paper, 3D, sunken) and a ++C}shape++ (pill, square, leaf, blob). For example:", "actions": ["Create a glossy red pill style", "Make a neon cyan chip called night owl", "Design a striped orange badge", "Create a frosted glass lavender label", "Make a paper sticker style in yellow"].map(map_t_3)}
            const md = pick(["Ooh, fun! Here is your new style: ", "Done! Meet your new style: ", "I designed it for you! "], seed) + "++C}" + r.name.replace(regex(r"-", "g"), " ") + "++\n\n" + "This is a real Keydown `@style` definition. Put the line below **once** on a page, then wrap your words in `{!" + r.name + "}` and `{/" + r.name + "}` anywhere on that page:\n\n```\n" + r.def + "\n```\n\n**Use it:** `" + r.use + "`\n\n-# Tweak it by saying \"bigger\", \"rounder\", \"darker\", \"more glow\", \"another color\" or \"flatter\"!"
            full = r.def + "\n\n" + r.use.replace("Your words", "Your words here") + "\n"
            def node_2():
                wrap = h("div", {"class": "libstyleprev"})
                def each_6([bg, fg]):
                    box = h("div", {"style": "flex:1;padding:14px 10px;border-radius:10px;text-align:center;background:" + bg + ";color:" + fg})
                    box.append(h("span", {"style": r.decls.join(";") + ";display:inline-block;margin:2px"}, "Your words"), h("span", {"style": r.decls.join(";") + ";display:inline-block;margin:2px;font-size:.8em"}, "small one"))
                    wrap.append(box)
                [["#f4f7f9", "#1c2733"], ["#0f1a1f", "#e6f1f4"]].forEach(each_6)
                wrap.style.cssText = "display:flex;gap:8px;margin:8px 0"
                return wrap
            def map_t_4(t):
                return {"kind": "ask", "label": t, "icon": "sparkle", "text": t}
            return {"md": md, "node": node_2, "actions": [{"kind": "insert", "label": "Insert", "icon": "plus", "text": full}, {"kind": "copy", "label": "Copy definition", "icon": "copy", "text": r.def}, {"kind": "copy", "label": "Copy as CSS", "icon": "copy", "text": r.css}].concat(["Make it bigger", "Make it rounder", "More glow", "Flatter", "Another color"].map(map_t_4))}
        if kind == "code":
            const r = SK.code(text)
            if not r:
                def compare_2():
                    return Math.random() - 0.5
                ts = SK.codeTitles().sort(compare_2).slice(0, 8)
                def map_t_5(t):
                    return {"kind": "ask", "label": t, "icon": "file", "text": "Write " + t.toLowerCase()}
                return {"md": "I write code from a shelf of **" + SK.codeCount() + " patterns** that I know well (JavaScript, Python, HTML and CSS), and that one is not on it yet! I would rather say so than write something broken. Here are a few I can do:", "actions": ts.map(map_t_5)}
            fl = {"js": "javascript", "py": "python", "html": "html"}[r.lang]
            nice = {"js": "JavaScript", "py": "Python", "html": "HTML"}[r.lang]
            let md = pick(["Here you go! ", "Easy one! ", "Coming right up! "], seed) + "**" + r.title + "** in " + nice + ". " + r.note + ("\n\n-# I only write JavaScript, Python and HTML, so here is the " + nice + " version of the same idea!" if r.other else "") + "\n\n```" + fl + "\n" + r.src + "\n```"
            def map_l2(l2):
                return {"kind": "ask", "label": "In " + {"js": "JavaScript", "py": "Python", "html": "HTML"}[l2], "icon": "file", "text": "now in " + {"js": "javascript", "py": "python", "html": "html"}[l2]}
            acts = [{"kind": "copy", "label": "Copy code", "icon": "copy", "text": r.src}, {"kind": "insert", "label": "Insert", "icon": "plus", "text": "```" + fl + "\n" + r.src + "\n```\n"}].concat(r.langs.map(map_l2))
            out = {"md": md, "actions": acts}
            if r.lang == "html":
                def node_3():
                    f = h("iframe", {"sandbox": "allow-scripts", "style": "width:100%;height:170px;border:1px solid var(--line,#25343b);border-radius:10px;background:#fff;margin:6px 0"})
                    f.srcdoc = "<!doctype html><meta charset=\"utf-8\"><body style=\"margin:12px\">" + r.src + "</body>"
                    return f
                out.node = node_3
            return out
        if kind == "chat":
            const r = SK.chat(text)
            return r or None
        return None
    Lib.skillFlow = skill_flow
    def wants_write(q):
        return PRE_WRITE.test(q) or lastWrite and AGAIN.test(q)
    Lib.wantsWrite = wants_write
    def writeDoc(request, opts):
        LW = root.LibWrite
        opts = Object.assign({}, opts or {})
        if regex(r"^\s*\/write\b", "i").test(request) and not regex(r"^\s*\/write\s+\S", "i").test(request):
            return typePicker("", "I can write many kinds of documents. Which one do you want?")
        req = request.replace(regex(r"^\s*\/write\s*", "i"), "write ")
        r = LW.write(req, opts)
        if r.ask:
            return typePicker(r.parsed.topicRaw, "I am not sure which kind of document you want. Pick one and I will write it!", r.guesses)
        lastWrite = {"request": req, "opts": Object.assign({}, opts)}
        topic = " about **" + r.topic + "**" if r.topic else ""
        md = "Here is a #C#" + r.typeName + "# draft" + (" about ++C}" + r.topic + "++" if r.topic else "") + "! I used everything you told me. Wherever I would have had to guess a fact, a name or a number, I left a ++Y##yellow chip++ for you to fill in."
        if r.facts:
            md += " I also pulled ++Y##real facts++ from the Radii Office docs!"
        if not r.lint.ok:
            md += "\n\n*Heads up: my own check found something odd (" + r.lint.problems.join(", ") + ").*"
        doc = {"md": r.md, "type": r.type, "typeName": r.typeName, "words": r.words, "placeholders": r.placeholders, "request": req, "opts": Object.assign({}, opts, {"type": r.type}), "title": regex(r"^#\s+(.+)$", "m").exec(r.md)[1].replace(regex(r"#Y#([^#]*)#", "g"), "$1") if (regex(r"^#\s+(.+)$", "m").exec(r.md) or [])[1] else "Untitled"}
        return {"md": md, "doc": doc, "actions": []}
    def typePicker(topic, msg, guesses):
        list = root.LibWrite.types()
        g = guesses or []
        def map_id_2(id):
            def find_t_3(t):
                return t.id == id
            return list.find(find_t_3)
        def keep_t_4(t):
            return g.indexOf(t.id) < 0
        sorted = g.map(map_id_2).filter(Boolean).concat(list.filter(keep_t_4))
        def map_t_6(t):
            return {"kind": "write", "label": t.name, "icon": "file", "request": "write " + ("about " + topic if topic else "a document"), "opts": {"type": t.id}}
        return {"md": msg, "actions": sorted.slice(0, 12).map(map_t_6)}
    def write_flow(text, extra):
        LW = root.LibWrite
        if not LW or not LW.ready():
            return None
        m = AGAIN.exec(text)
        if lastWrite and m and not (LW.looksLikeWrite(text) and not regex(r"^\s*(another|again|redo|rewrite|different|a different)\b", "i").test(text)):
            w = m[1].toLowerCase()
            o = Object.assign({}, lastWrite.opts, {"seed": (lastWrite.opts.seed or 0) + 1})
            if w == "shorter":
                o.length = "short"
            elif w == "longer":
                o.length = "long"
            elif regex(r"formal", "").test(w) and not regex(r"in", "").test(w):
                o.tone = "formal"
            elif regex(r"friendlier|casual", "").test(w):
                o.tone = "friendly"
            return writeDoc(lastWrite.request, o)
        if LW.looksLikeWrite(text):
            return writeDoc(text, extra)
        return None
    Lib.writeFlow = write_flow
    # ---------- My Cheatsheet: favorite styles in a notebook ----------
    def sheetReply(md):
        return {"md": md or "I opened **My Cheatsheet** for you!", "sheet": True, "actions": [{"kind": "sheet", "label": "Open it again", "icon": "book"}]}
    def saveReply(arg):
        code = String(arg or "").replace(regex(r"^`+|`+$", "g"), "").trim()
        if not code:
            return {"md": "Tell me what to save, like `/save %bingo.C(text)`! You can also press **Save to Cheatsheet** under any style I show you.", "actions": [{"kind": "sheet", "label": "Open My Cheatsheet", "icon": "book"}]}
        return {"md": "Saving `" + code.replace(regex(r"`", "g"), "") + "` to **My Cheatsheet**!", "save": {"code": code, "name": ""}, "actions": [{"kind": "sheet", "label": "Open My Cheatsheet", "icon": "book"}]}
    SHEET_ASK = regex(r"^\s*(show|open|see|view)?\s*(me\s+)?(my\s+)?cheat\s?sheet\s*[?!.]*$|^\s*(show|open|see|view)\s+(me\s+)?my\s+(favorites|saved styles)\s*[?!.]*$", "i")
    def shown(code):
        return code.replace(regex(r"\btext\b", ""), "Aa")
    def sheetEl(act, close):
        box = h("div", {"class": "libsheet"})
        list = h("div", {"class": "libs-list"})
        note = h("small", {"class": "libs-note", "text": "Opening your notebook..."})
        empty = h("div", {"class": "libs-empty"})
        find = h("input", {"class": "libs-find", "type": "search", "placeholder": "Search...", "aria-label": "Search My Cheatsheet"})
        own = h("input", {"class": "libs-own", "placeholder": "Add your own, like %bingo.C(text)", "aria-label": "Add to My Cheatsheet"})
        items = []
        stop = None
        first = True
        rows = Map()
        # id -> row. Rows are kept and updated, so typing is never interrupted and nothing flashes
        def fail(e):
            note.textContent = e.message or "That did not work!"
        def tool(icon, label, onclick, cls):
            return h("button", {"class": "libs-tool" + (" " + cls if cls else ""), "type": "button", "title": label, "aria-label": label, "onclick": onclick}, ico(icon))
        def make(x):
            pv = h("div", {"class": "libs-pv kd-doc"})
            UI.kd(pv, shown(x.code))
            nm = h("input", {"class": "libs-name", "placeholder": "Name it", "aria-label": "Name"})
            def on_change():
                return root.LibSheet.update(x.id, {"name": nm.value}).catch(fail)
            nm.addEventListener("change", on_change)
            nt = h("input", {"class": "libs-memo", "placeholder": "Add a note...", "aria-label": "Note"})
            def on_change_2():
                return root.LibSheet.update(x.id, {"note": nt.value}).catch(fail)
            nt.addEventListener("change", on_change_2)
            def tool_fn():
                return act({"kind": "insert", "text": x.code})
            def tool_fn_2():
                return act({"kind": "copy", "text": x.code})
            def tool_fn_3():
                el.classList.add("out")
                def later_5():
                    def on_error(e):
                        el.classList.remove("out")
                        fail(e)
                    return root.LibSheet.remove(x.id).catch(on_error)
                setTimeout(later_5, 190)
            def onclick_2():
                return act({"kind": "copy", "text": x.code})
            el = h("div", {"class": "libs-row"}, h("div", {"class": "libs-top"}, pv, nm, h("div", {"class": "libs-btns"}, tool("plus", "Insert", tool_fn), tool("copy", "Copy", tool_fn_2), tool("trash", "Remove", tool_fn_3, "del"))), h("button", {"class": "libs-code", "type": "button", "title": "Copy", "onclick": onclick_2}, x.code), nt)
            return {"el": el, "nm": nm, "nt": nt}
        def draw():
            q = find.value.trim().toLowerCase()
            shownCount = 0
            at = 0
            note.textContent = items.length + " saved" if items.length else ""
            def map_x_16(x):
                return x.id
            ids = Set(items.map(map_x_16))
            def each_r_2(r, id):
                if not ids.has(id):
                    r.el.remove()
                    rows.delete(id)
            rows.forEach(each_r_2)
            def each_x_10(x):
                r = rows.get(x.id)
                if not r:
                    r = make(x)
                    rows.set(x.id, r)
                    r.el.style.setProperty("--i", Math.min(at, 8) if first else 0)
                if document.activeElement != r.nm:
                    r.nm.value = x.name or ""
                if document.activeElement != r.nt:
                    r.nt.value = x.note or ""
                if list.children[at] != r.el:
                    list.insertBefore(r.el, list.children[at] or None)
                at += 1
                hit = not q or (x.name + " " + x.code + " " + x.note).toLowerCase().includes(q)
                r.el.hidden = not hit
                if hit:
                    shownCount += 1
            items.forEach(each_x_10)
            empty.textContent = "Nothing saved yet! Press Save to Cheatsheet under a style, or tap the stars in /guide." if not items.length else ("Nothing matches that!" if not shownCount else "")
            empty.hidden = not empty.textContent
            find.hidden = items.length < 2 and not q
            foot.hidden = not items.length
            if items.length:
                first = False
        def addOwn():
            code = own.value.trim()
            if not code:
                return
            own.value = ""
            root.LibSheet.add({"code": code, "name": ""}).catch(fail)
        def on_keydown(e):
            if e.key == "Enter":
                e.preventDefault()
                addOwn()
        own.addEventListener("keydown", on_keydown)
        find.addEventListener("input", draw)
        def page():
            def map_x_17(x):
                return "- " + ("**" + x.name.replace(regex(r"\*", "g"), "") + "** " if x.name else "") + shown(x.code) + " `" + x.code.replace(regex(r"`", "g"), "") + "`" + (" " + x.note if x.note else "")
            return "# My Cheatsheet\n\n" + items.map(map_x_17).join("\n")
        def onclick_3():
            return act({"kind": "copy", "text": page()})
        def onclick_4():
            return act({"kind": "insert", "text": page()})
        foot = h("div", {"class": "libs-foot"}, h("button", {"class": "libs-link", "type": "button", "onclick": onclick_3}, ico("copy"), "Copy as a page"), h("button", {"class": "libs-link", "type": "button", "onclick": onclick_4}, ico("plus"), "Insert as a page"))
        foot.hidden = True
        find.hidden = True
        empty.hidden = True
        box.append(h("div", {"class": "libs-head"}, tool("back", "Back to Lib", close, "libs-back") if close else None, h("b", {}, "My Cheatsheet"), note), find, h("div", {"class": "libs-scroll"}, list, empty, foot), h("div", {"class": "libs-add"}, own, tool("plus", "Add", addOwn, "go")))
        def show(l):
            if stop and not box.isConnected:
                stop()
                return
            items = l
            draw()
        stop = root.LibSheet.watch(show)
        def then_l(l):
            items = l
            draw()
        root.LibSheet.list().then(then_l).catch(fail)
        return box
    def keep(code, name):
        def then_2():
            return UI.toast("Saved to My Cheatsheet!")
        def on_error_2(e):
            return UI.toast(e.message or "That did not save!", {"bad": True})
        return root.LibSheet.add({"code": code, "name": name or ""}).then(then_2).catch(on_error_2)
    # ---------- /guide: browse the styles by category ----------
    guideCache = Map()
    def sample(code):
        k = code
        if guideCache.has(k):
            return guideCache.get(k)
        el = h("span")
        try:
            UI.kd(el, code.replace(regex(r"text", ""), "Aa"))
        except Exception as e:
            el.textContent = "Aa"
        guideCache.set(k, el.innerHTML)
        return el.innerHTML
    def guideEl(ask, start):
        def keep_e_2(e):
            return e.kind == "style" and e.core
        cats = [["Core", index.entries.filter(keep_e_2)]].concat([*index.cats.entries()])
        box = h("div", {"class": "libguide"})
        tabs = h("div", {"class": "libg-tabs"})
        grid = h("div", {"class": "libg-grid"})
        more = h("div", {"class": "libg-more"})
        def find_index([n]):
            return start and n.toLowerCase().includes(String(start).toLowerCase())
        cur = Math.max(0, cats.findIndex(find_index))
        limit = 48
        def draw():
            tabs.textContent = ""
            def each_7([n, l], i):
                def onclick_5():
                    cur = i
                    limit = 48
                    draw()
                return tabs.append(h("button", {"class": "libg-tab" + (" on" if i == cur else ""), "onclick": onclick_5}, n, h("small", {"text": String(l.length)})))
            cats.forEach(each_7)
            grid.textContent = ""
            more.textContent = ""
            name, list = cats[cur]
            box.dataset.cat = name
            def each_e_2(e, i):
                def onclick_6():
                    return ask(e.name)
                b = h("button", {"class": "libg-item", "title": e.name + "  " + (tagForm(e)[0] if e.tag else fmtSyntax(e)), "style": "--i:" + i % 24, "onclick": onclick_6})
                s = h("span", {"class": "libg-s"})
                s.innerHTML = sample(tagForm(e)[0] if e.tag else e.codes[0])
                b.append(s, h("small", {"text": e.name.replace(regex(r" Chips?$", ""), "")}))
                code = tagForm(e)[0] if e.tag else e.codes[0]
                def onclick_7():
                    return keep(code, e.name.replace(regex(r" Chips?$", ""), ""))
                star = h("button", {"class": "libg-star", "type": "button", "title": "Save " + e.name + " to My Cheatsheet", "aria-label": "Save to My Cheatsheet", "onclick": onclick_7}, ico("star"))
                grid.append(h("div", {"class": "libg-cell"}, b, star))
            list.slice(0, limit).forEach(each_e_2)
            if list.length > limit:
                def onclick_8():
                    limit += 60
                    draw()
                more.append(h("button", {"class": "btn sm", "onclick": onclick_8}, "Show more (" + (list.length - limit) + " left)"))
        box.append(tabs, grid, more)
        draw()
        return box
    # ---------- the chat window ----------
    def lib_chat(o):
        o = o or {}
        el = h("div", {"class": "libchat cy"})
        log = h("div", {"class": "liblog", "aria-live": "polite"})
        sug = h("div", {"class": "libsug"})
        inp = h("input", {"class": "inp", "placeholder": "Ask Lib about Keydown, or type /guide...", "aria-label": "Ask Lib", "autocomplete": "off"})
        def avatar():
            return h("span", {"class": "libav"}, h("img", {"src": root.__LIBIMG, "alt": "Lib"}))
        def add(who, node):
            b = h("div", {"class": "libb " + who}, avatar() if who == "lib" else None, node)
            log.append(b)
            log.scrollTop = log.scrollHeight
            return b
        def act(a):
            if a.kind == "copy":
                try:
                    navigator.clipboard.writeText(a.text)
                    UI.toast("Copied!")
                except Exception as e:
                    UI.toast("Could not copy.", {"bad": True})
            elif a.kind == "insert":
                if o.insert:
                    o.insert(a.text)
                    UI.toast("Inserted!")
                else:
                    try:
                        navigator.clipboard.writeText(a.text)
                        UI.toast("Copied! Paste it in a page.")
                    except Exception as e:
                        # no clipboard
                        pass
            elif a.kind == "chips":
                if o.chips:
                    o.chips(a.style)
                else:
                    UI.toast("Open a page in edit mode and press Chips.")
            elif a.kind == "ask":
                send(a.text)
            elif a.kind == "save":
                keep(a.text, a.name)
            elif a.kind == "sheet":
                openSheet()
            elif a.kind == "sum":
                if not lastSum:
                    return
                add("me", h("div", {"class": "libmsg", "text": a.label}))
                say(Lib.summaryFlow("summarize", Object.assign({}, lastSum.opts, {"length": a.len, "source": lastSum.source})))
            elif a.kind == "write":
                add("me", h("div", {"class": "libmsg", "text": a.label}))
                say(writeDoc(a.request, a.opts))
            elif a.kind == "page":
                if not FB.createPage:
                    UI.toast("Open Flowbin to make a page.")
                    return
                p = FB.createPage({"title": a.title, "body": a.text})
                UI.toast("Made a page!")
                if UI.go:
                    UI.go("#/p/" + p.id)
        menu = None
        def closeSheet():
            if not menu:
                return
            m = menu
            menu = None
            m.classList.add("out")
            def later_6():
                m.remove()
                inp.focus()
            setTimeout(later_6, 200)
        def openSheet():
            if menu:
                return
            menu = h("div", {"class": "libsheet-menu", "role": "dialog", "aria-label": "My Cheatsheet"}, sheetEl(act, closeSheet))
            def on_keydown_2(e):
                if e.key == "Escape":
                    e.stopPropagation()
                    e.preventDefault()
                    closeSheet()
            menu.addEventListener("keydown", on_keydown_2)
            el.append(menu)
        def docCard(d):
            prev = h("div", {"class": "libdoc-b kd-doc"})
            UI.kd(prev, d.md)
            refine = [["Shorter", {"length": "short"}], ["Longer", {"length": "long"}], ["More formal", {"tone": "formal"}], ["Friendlier", {"tone": "friendly"}], ["Another take", {"seed": (d.opts.seed or 0) + 1}]]
            def map_t_7(t):
                return h("option", {"value": t.id}, t.name)
            types = h("select", {"class": "libtype", "aria-label": "Change the kind of document", "title": "Change the kind of document"}, h("option", {"value": ""}, "Change type..."), root.LibWrite.types().map(map_t_7))
            def on_change_3():
                if types.value:
                    id = types.value
                    def find_t_4(t):
                        return t.id == id
                    nm = root.LibWrite.types().find(find_t_4).name
                    add("me", h("div", {"class": "libmsg", "text": "As a " + nm.toLowerCase()}))
                    say(writeDoc(d.request, Object.assign({}, d.opts, {"type": id})))
            types.addEventListener("change", on_change_3)
            def onclick_9():
                return act({"kind": "insert", "text": d.md})
            def onclick_10():
                return act({"kind": "copy", "text": d.md})
            def onclick_11():
                return act({"kind": "page", "title": d.title, "text": d.md})
            bar = h("div", {"class": "libact libdoc-act"}, h("button", {"class": "btn sm", "onclick": onclick_9}, ico("plus"), "Insert"), h("button", {"class": "btn sm", "onclick": onclick_10}, ico("copy"), "Copy Keydown"), h("button", {"class": "btn sm", "onclick": onclick_11}, ico("file-plus"), "Make a page") if FB.createPage else None)
            def map_7([l, ex]):
                def onclick_12():
                    add("me", h("div", {"class": "libmsg", "text": l}))
                    say(writeDoc(d.request, Object.assign({}, d.opts, ex, {} if ex.seed else {"seed": (d.opts.seed or 0) + 1})))
                return h("button", {"class": "libchip", "onclick": onclick_12}, l)
            bar2 = h("div", {"class": "libact libdoc-act"}, refine.map(map_7), types)
            return h("div", {"class": "libdoc"}, h("div", {"class": "libdoc-h"}, h("b", {"text": d.typeName}), h("small", {"text": d.words + " words, " + d.placeholders + " yellow chips to fill in"})), prev, bar, bar2)
        def say(r):
            body = h("div", {"class": "libmsg kd-doc"})
            UI.kd(body, r.md)
            if r.node:
                try:
                    body.append(r.node())
                except Exception as e:
                    # preview not available
                    pass
            if r.guide != None:
                def guide_el_fn_n(n):
                    return send(n)
                body.append(guideEl(guide_el_fn_n, r.guide))
            if r.sheet:
                openSheet()
            if r.save:
                keep(r.save.code, r.save.name)
            def keep_a(a):
                return a.kind != "chips" or o.chips
            def map_a(a):
                def onclick_13():
                    return act(a)
                return h("button", {"class": "btn sm", "onclick": onclick_13}, ico(a.icon or "check"), a.label)
            acts = h("div", {"class": "libact"}, r.actions.filter(keep_a).map(map_a)) if r.actions and r.actions.length else None
            card = docCard(r.doc) if r.doc else None
            bub = add("lib", h("div", {"class": "libcol"}, body, card, acts))
            bub.classList.add("in")
            if r.guide != None:
                def later_7():
                    log.scrollTop = bub.offsetTop - 6
                setTimeout(later_7, 30)
        async def send(text):
            text = String(text or inp.value).trim()
            if not text:
                return
            inp.value = ""
            add("me", h("div", {"class": "libmsg", "text": text}))
            sug.style.display = "none"
            dots = add("lib", h("div", {"class": "libdots", "aria-label": "Lib is thinking"}, h("i"), h("i"), h("i")))
            await Lib.train()
            wr = sheetReply() if SHEET_ASK.test(text) else None
            sheetAsk = not not wr
            skill = root.LibSkills and root.LibSkills.intent(text) if not sheetAsk and root.LibSkills and text[0] != "/" or regex(r"^\/(style|code)\b", "i").test(text) else None
            if skill:
                wr = Lib.skillFlow(text, skill)
            if wr:
                # the skills or the cheatsheet answered
                pass
            elif Lib.wantsSummary(text):
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # the summarizer lives in the same file
                    pass
                wr = Lib.summaryFlow(text)
            elif Lib.wantsWrite(text):
                try:
                    await Lib.ensureWriter()
                    wr = Lib.writeFlow(text)
                except Exception as e:
                    wr = {"md": "I could not load my writing model just now (" + (e and e.message or e) + "). Check your connection and try again!", "actions": []}
            if not wr and regex(r"\b(train|create|build|make|teach|code)\b.{0,30}\b(ai|model|llm|chatbot|language model)\b|\b(the |your )?lab\b\s*[?!.]*$", "i").test(text):
                wr = {"md": "Yes, you can build your own small AI! Open the #C#Lab# ([Open the Lab](lab.html)), paste or add text, pick a size and press Train. It learns in a background worker, so your browser stays smooth, and the model is saved on your computer. You can write with it, ask it about your text, and download it!", "actions": []}
            if not wr and text[0] != "/" and not Lib.isSocial(text):
                wr = smart(text)
            docQ = regex(r"\b(this|my|the|that)\s+(doc|document|page|note|notes|text|file)\b|\b(does|did)\s+(it|this|the (doc|page|document))\s+(say|mention|talk)|according to (this|my|the)|in (this|my|the) (doc|page|document|note)", "i").test(text)
            if not wr and docQ and not Lib.wantsSummary(text) and text[0] != "/":
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # the document search lives in the same file
                    pass
                wr = Lib.docFlow(text)
            if not wr and text.length > 3 and text[0] != "/" and not Lib.isSocial(text):
                try:
                    await Lib.ensureFacts()
                    wr = Lib.factFlow(text)
                except Exception as e:
                    wr = None
            if not wr and text.length > 6 and text[0] != "/" and not Lib.isSocial(text) and regex(r"\?\s*$|^(what|why|how|when|where|who|which|does|is|are|can|did)\b", "i").test(text):
                try:
                    await Lib.ensureWriter()
                except Exception as e:
                    # ok
                    pass
                wr = Lib.docFlow(text)
            def fn_r_2(r):
                return setTimeout(r, 380 + Math.min(500, text.length * 8))
            await Promise(fn_r_2)
            dots.remove()
            say(wr or reply(text))
        def on_keydown_3(e):
            if e.key == "Enter":
                send()
        inp.addEventListener("keydown", on_keydown_3)
        def onclick_14():
            return openSheet()
        def onclick_15():
            return send()
        form = h("div", {"class": "libin"}, h("button", {"class": "btn libsheetbtn", "type": "button", "title": "My Cheatsheet", "aria-label": "My Cheatsheet", "onclick": onclick_14}, ico("book")), inp, h("button", {"class": "btn libgo", "onclick": onclick_15}, ico("send"), "Ask"))
        def each_s_5(s):
            def onclick_16():
                return send(s)
            return sug.append(h("button", {"class": "libchip", "onclick": onclick_16}, s))
        Lib.SUGGEST.forEach(each_s_5)
        el.append(log, sug, form)
        # first time: Lib studies Keydown, then says hello
        study = h("div", {"class": "libstudy"}, h("b", {"text": "Lib is studying Keydown..."}), h("div", {"class": "gbar"}, h("i")), h("small", {"class": "muted", "text": "Reading the guide"}))
        if not index:
            sug.style.display = "none"
            add("lib", study)
            done = 0
            total = 22
            def train_fn_t(t):
                done += 1
                study.querySelector("i").style.width = Math.min(100, Math.round(done / total * 100)) + "%"
                study.lastChild.textContent = t
            def then_3():
                study.closest(".libb").remove()
                greet()
            Lib.train(train_fn_t).then(then_3)
        else:
            greet()
        def greet():
            say({"md": "Hi, I am %bingo.C(Lib)! I have studied ++C}" + index.styles + " chip styles++ and ++C}" + index.topics + " Keydown topics++. Ask me by name (*Gel Bubble Chip*), by syntax (`#C#text#`) or by topic (*how do I make a heading*). I can also ++Y##write documents++, ++Y##design new styles++ with you, ++Y##write code++ and ++Y##chat++! Ask me *what can you do*!", "actions": []})
            sug.style.display = ""
            def later_8():
                return inp.focus()
            setTimeout(later_8, 50)
        el.send = send
        return el
    UI.libChat = lib_chat
    def ask_lib(o):
        chat = UI.libChat(o)
        m = UI.modal("Ask Lib", chat, {"wide": True, "nofocus": True})
        m.box.classList.add("libmodal")
        return m
    UI.askLib = ask_lib
    # Ctrl J (or Cmd J) opens Lib in a floating cyan panel anywhere in Flowbin; Esc or Ctrl J closes it, and the chat is kept
    quick = None
    def activeEditor():
        t = document.querySelector("textarea.editor, textarea.filein")
        return t if t and t.isConnected else None
    # where the last text box (or editable page) was, so Insert can write there even after the panel took focus
    lastEd = None
    lastRange = None
    def editable(e):
        return e and (e.tagName == "TEXTAREA" or e.tagName == "INPUT" and regex(r"^(text|search|)$", "").test(e.type) or e.isContentEditable)
    def on_focusin(e):
        if editable(e.target) and not e.target.closest(".libquick, .libchat"):
            lastEd = e.target
    document.addEventListener("focusin", on_focusin, True)
    def on_selectionchange_2():
        s = getSelection()
        if s and s.rangeCount and lastEd and lastEd.isContentEditable and lastEd.contains(s.anchorNode):
            lastRange = s.getRangeAt(0).cloneRange()
    document.addEventListener("selectionchange", on_selectionchange_2)
    def genericInsert(text):
        ta = activeEditor()
        if ta:
            ta.focus()
            ta.setRangeText(text, ta.selectionStart, ta.selectionEnd, "end")
            ta.dispatchEvent(Event("input"))
            return True
        e = lastEd if lastEd and lastEd.isConnected else None
        if not e:
            return False
        e.focus()
        chosen = (lastRange.toString() if lastRange else "") if e.isContentEditable else (e.value or "").slice(e.selectionStart, e.selectionEnd)
        if chosen and regex(r"text", "").test(text):
            text = text.replace(regex(r"text", ""), chosen)
        # wrap the words you had selected
        if e.isContentEditable:
            if lastRange:
                s = getSelection()
                s.removeAllRanges()
                s.addRange(lastRange)
            # in a visual Keydown document the chip is drawn right away (typing the same text would be converted live, but pasted text is not)
            # a whole document (several lines): the visual editor draws it the way a .kd file opens
            if regex(r"\n", "").test(text) and root.kdDoc and root.kdDoc.toEditorHtml:
                rg = lastRange.cloneRange() if lastRange else None
                def then_doc(doc):
                    e.focus()
                    if rg:
                        sel = getSelection()
                        sel.removeAllRanges()
                        sel.addRange(rg)
                    document.execCommand("insertHTML", False, doc)
                    e.dispatchEvent(Event("input", {"bubbles": True}))
                root.kdDoc.toEditorHtml(text).then(then_doc)
                return True
            html = ""
            try:
                if root.kdDoc and root.kdDoc.inlineHtml and not regex(r"\n", "").test(text):
                    html = root.kdDoc.inlineHtml(text)
            except Exception as x:
                html = ""
            if html and regex(r"^<", "").test(html) and html != text:
                document.execCommand("insertHTML", False, html + "​")
            else:
                document.execCommand("insertText", False, text)
            return True
        e.setRangeText(text, e.selectionStart, e.selectionEnd, "end")
        e.dispatchEvent(Event("input", {"bubbles": True}))
        return True
    def lib_quick():
        if quick and quick.el.isConnected:
            quick.close()
            return
        if not quick:
            def insert_2(text):
                if not genericInsert(text):
                    try:
                        navigator.clipboard.writeText(text)
                        UI.toast("Copied! Paste it where you want it!")
                    except Exception as e:
                        # no clipboard
                        pass
            def fn_n(n):
                ta = activeEditor()
                if ta:
                    FB.kdUI.chipPicker(document.body, ta, n)
                else:
                    UI.toast("Open a page in edit mode and press Chips!")
            quick = {"chat": UI.libChat({"insert": insert_2, "chips": (fn_n) if FB.kdUI and FB.kdUI.chipPicker else None})}
        def onclick_17():
            return quick.close()
        el = h("div", {"class": "libquick", "role": "dialog", "aria-label": "Ask Lib"}, h("div", {"class": "libqh"}, h("img", {"class": "libmini", "src": root.__LIBIMG, "width": 28, "height": 20, "alt": ""}), h("b", {"text": "Ask Lib"}), h("small", {"text": "Ctrl J"}), h("span", {"class": "grow"}), h("button", {"class": "ibtn", "title": "Close", "aria-label": "Close", "onclick": onclick_17}, ico("x"))), quick.chat)
        quick.el = el
        document.body.append(el)
        def frame_2():
            return el.classList.add("in")
        requestAnimationFrame(frame_2)
        def later_9():
            i = quick.chat.querySelector(".libin input")
            i and i.focus()
        setTimeout(later_9, 60)
        def fn_e(e):
            if e.key == "Escape":
                e.stopPropagation()
                quick.close()
        const esc = fn_e
        document.addEventListener("keydown", esc, True)
        def close_3():
            document.removeEventListener("keydown", esc, True)
            el.classList.remove("in")
            def later_10():
                return el.remove()
            setTimeout(later_10, 160)
        quick.close = close_3
    UI.libQuick = lib_quick
    def lib_view():
        el = h("div", {"class": "screen libscreen"})
        card = h("div", {"class": "libcard"}, h("div", {"class": "libqh libhero"}, h("span", {"class": "libav big"}, h("img", {"src": root.__LIBIMG, "alt": "Lib"})), h("div", {}, h("b", {"text": "Ask Lib"}), h("small", {"text": "The nerdy bear who has studied Keydown"}))), UI.libChat({}))
        el.append(card)
        return el
    UI.libView = lib_view
    UI.extraRoutes = Object.assign(UI.extraRoutes or {}, {"lib": UI.libView})
    UI.extraTitles = Object.assign(UI.extraTitles or {}, {"lib": "Ask Lib"})
fn_root_o5if_6(window if typeof(window) != "undefined" else globalThis)
def fn_root_o5if_7(root):
    UI = root.Flowbin.ui
    open = UI.libQuick
    def lib_quick_2():
        if document.querySelector(".libquick"):
            return open()
        def lib_ensure_keydown_fn():
            return open()
        UI.libEnsureKeydown(lib_ensure_keydown_fn)
    UI.libQuick = lib_quick_2
    def open_2():
        return UI.libQuick()
    root.RadiiLib = {"open": open_2}
fn_root_o5if_7(window if typeof(window) != "undefined" else globalThis)
