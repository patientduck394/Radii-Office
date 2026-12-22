# radix: js
# Tidepool stage: the canvas, variable and list monitors and the "ask and wait" box, shared by the editor and by exported players.
def _cbsaln_1(global_):
    js("'use strict'")
    R = global_.TidepoolRuntime
    U = R.util
    esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    def create(host, opts):
        opts = opts or {}
        host.classList.add("tp-stagebox")
        host.innerHTML = "<canvas class=\"tp-canvas\" tabindex=\"0\" aria-label=\"Stage\"></canvas><div class=\"tp-mons\"></div><form class=\"tp-ask\" hidden><div class=\"tp-ask-q\"></div><div class=\"tp-ask-row\"><input type=\"text\" autocomplete=\"off\"><button type=\"submit\" aria-label=\"Answer\">&#10003;</button></div></form>"
        canvas = host.querySelector("canvas")
        mons = host.querySelector(".tp-mons")
        ask = host.querySelector(".tp-ask")
        askIn = ask.querySelector("input")
        askQ = ask.querySelector(".tp-ask-q")
        askReq = None
        tick = 0
        @arrow
        def _cbsaln_2(req):
            askReq = req
            if not req:
                ask.hidden = True
                return
            askQ.textContent = req.q
            askIn.value = ""
            ask.hidden = False
            setTimeout(lambda: askIn.focus(), 0)
        @arrow
        def _cbsaln_3():
            js(r"""if (++tick % 3 === 0) drawMonitors();""")
        rt = new R(canvas, {"onError": opts.onError, "say": opts.say, "onAsk": _cbsaln_2, "onChange": _cbsaln_3})
        @arrow
        def _cbsaln_4(e):
            e.preventDefault()
            if askReq:
                askReq.done(askIn.value)
        ask.addEventListener("submit", _cbsaln_4)
        @arrow
        def _cbsaln_5(e):
            t = e.target
            return t and ((((t.tagName == "INPUT") or (t.tagName == "TEXTAREA")) or (t.tagName == "SELECT")) or t.isContentEditable)
        typing = _cbsaln_5
        @arrow
        def _cbsaln_6(e):
            if typing(e) or (opts.keysWhen and (not opts.keysWhen())):
                return
            if e.key.startsWith("Arrow") or (e.key == " "):
                if (document.activeElement == canvas) or opts.captureKeys:
                    e.preventDefault()
            rt.keyDown(e)
        kd = _cbsaln_6
        @arrow
        def _cbsaln_7(e):
            if not typing(e):
                rt.keyUp(e)
        ku = _cbsaln_7
        document.addEventListener("keydown", kd)
        document.addEventListener("keyup", ku)
        @arrow
        def _cbsaln_8():
            k = host.clientWidth / 480
            mons.style.transform = ("scale(" + k) + ")"
            ask.style.setProperty("--k", k)
        fit = _cbsaln_8
        if window.ResizeObserver:
            new ResizeObserver(fit).observe(host)
        fit()
        els = {}
        def drawMonitors():
            p = rt.proj
            if not p:
                return
            seen = {}
            forin k in p.monitors:
                const m = p.monitors[k]
                if not m.visible:
                    continue
                seen[k] = 1
                let el = els[k]
                if not el:
                    el = els[k] = document.createElement("div")
                    el.className = "tp-mon " + ("list" if (m.kind == "l") else "var")
                    el.style.left = (m.x or 6) + "px"
                    el.style.top = (m.y or 6) + "px"
                    mons.appendChild(el)
                    if opts.dragMonitors != False:
                        let sx
                        let sy
                        let ox
                        let oy
                        @arrow
                        def _cbsaln_9(e):
                            sx = e.clientX
                            sy = e.clientY
                            ox = m.x or 6
                            oy = m.y or 6
                            el.setPointerCapture(e.pointerId)
                            el._drag = True
                            e.stopPropagation()
                        el.addEventListener("pointerdown", _cbsaln_9)
                        @arrow
                        def _cbsaln_10(e):
                            if not el._drag:
                                return
                            sc = canvas.getBoundingClientRect().width / 480
                            m.x = Math.max(0, ox + ((e.clientX - sx) / sc))
                            m.y = Math.max(0, oy + ((e.clientY - sy) / sc))
                            el.style.left = m.x + "px"
                            el.style.top = m.y + "px"
                        el.addEventListener("pointermove", _cbsaln_10)
                        @arrow
                        def _cbsaln_11():
                            el._drag = False
                        el.addEventListener("pointerup", _cbsaln_11)
                const t = rt.targets.find(lambda q: ((not q._clone) and q.vars) and (m.name in (q.lists if (m.kind == "l") else q.vars)))
                const local_ = t if (t and (not t.isStage)) else None
                if m.kind == "l":
                    const list = rt.getList(local_ or rt.stage(), m.name)
                    const html = ((((("<div class=\"tp-mon-h\">" + esc(m.name)) + "</div><div class=\"tp-mon-items\">") + list.slice(0, 200).map(lambda v, i: ((("<div><i>" + (i + 1)) + "</i>") + esc(v)) + "</div>").join("")) + "</div><div class=\"tp-mon-f\">length ") + list.length) + "</div>"
                    if el._h != html:
                        el.innerHTML = html
                        el._h = html
                else:
                    const v = rt.getVar(local_ or rt.stage(), m.name)
                    const html = ((("<span class=\"n\">" + esc(m.name)) + "</span><b>") + esc(U.str(v))) + "</b>"
                    if el._h != html:
                        el.innerHTML = html
                        el._h = html
            forin k in els:
                if not seen[k]:
                    els[k].remove()
                    del els[k]
        def reset():
            forin k in els:
                els[k].remove()
                del els[k]
            drawMonitors()
        def _cbsaln_12():
            document.removeEventListener("keydown", kd)
            document.removeEventListener("keyup", ku)
            rt.halt()
        return {"rt": rt, "canvas": canvas, "host": host, "drawMonitors": drawMonitors, "reset": reset, "destroy": _cbsaln_12}
    global_.TidepoolStage = {"create": create}
_cbsaln_1(window)
