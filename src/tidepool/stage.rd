# radix: js
# Tidepool stage: the canvas, variable and list monitors and the "ask and wait" box, shared by the editor and by exported players.
def fn_global_saln(global_):
    use strict
    R = global_.TidepoolRuntime
    U = R.util
    def esc(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
        return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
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
        def on_ask(req):
            askReq = req
            if not req:
                ask.hidden = True
                return
            askQ.textContent = req.q
            askIn.value = ""
            ask.hidden = False
            def later():
                return askIn.focus()
            setTimeout(later, 0)
        def on_change():
            if (++tick) % 3 == 0:
                drawMonitors()
        rt = new R(canvas, {"onError": opts.onError, "say": opts.say, "onAsk": on_ask, "onChange": on_change})
        def on_submit(e):
            e.preventDefault()
            if askReq:
                askReq.done(askIn.value)
        ask.addEventListener("submit", on_submit)
        def typing(e):
            t = e.target
            return t and (t.tagName == "INPUT" or t.tagName == "TEXTAREA" or t.tagName == "SELECT" or t.isContentEditable)
        def kd(e):
            if typing(e) or opts.keysWhen and not opts.keysWhen():
                return
            if e.key.startsWith("Arrow") or e.key == " ":
                if document.activeElement == canvas or opts.captureKeys:
                    e.preventDefault()
            rt.keyDown(e)
        def ku(e):
            if not typing(e):
                rt.keyUp(e)
        document.addEventListener("keydown", kd)
        document.addEventListener("keyup", ku)
        def fit():
            k = host.clientWidth / 480
            mons.style.transform = "scale(" + k + ")"
            ask.style.setProperty("--k", k)
        if window.ResizeObserver:
            ResizeObserver(fit).observe(host)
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
                    el.className = "tp-mon " + ("list" if m.kind == "l" else "var")
                    el.style.left = (m.x or 6) + "px"
                    el.style.top = (m.y or 6) + "px"
                    mons.appendChild(el)
                    if opts.dragMonitors != False:
                        let sx
                        let sy
                        let ox
                        let oy
                        def on_pointerdown(e):
                            sx = e.clientX
                            sy = e.clientY
                            ox = m.x or 6
                            oy = m.y or 6
                            el.setPointerCapture(e.pointerId)
                            el._drag = True
                            e.stopPropagation()
                        el.addEventListener("pointerdown", on_pointerdown)
                        def on_pointermove(e):
                            if not el._drag:
                                return
                            sc = canvas.getBoundingClientRect().width / 480
                            m.x = Math.max(0, ox + (e.clientX - sx) / sc)
                            m.y = Math.max(0, oy + (e.clientY - sy) / sc)
                            el.style.left = m.x + "px"
                            el.style.top = m.y + "px"
                        el.addEventListener("pointermove", on_pointermove)
                        def on_pointerup():
                            el._drag = False
                        el.addEventListener("pointerup", on_pointerup)
                def find_q(q):
                    return not q._clone and q.vars and m.name in (q.lists if m.kind == "l" else q.vars)
                t = rt.targets.find(find_q)
                local_ = t if t and not t.isStage else None
                if m.kind == "l":
                    list = rt.getList(local_ or rt.stage(), m.name)
                    def map_v(v, i):
                        return "<div><i>" + (i + 1) + "</i>" + esc(v) + "</div>"
                    const html = "<div class=\"tp-mon-h\">" + esc(m.name) + "</div><div class=\"tp-mon-items\">" + list.slice(0, 200).map(map_v).join("") + "</div><div class=\"tp-mon-f\">length " + list.length + "</div>"
                    if el._h != html:
                        el.innerHTML = html
                        el._h = html
                else:
                    const v = rt.getVar(local_ or rt.stage(), m.name)
                    const html = "<span class=\"n\">" + esc(m.name) + "</span><b>" + esc(U.str(v)) + "</b>"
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
        def destroy_2():
            document.removeEventListener("keydown", kd)
            document.removeEventListener("keyup", ku)
            rt.halt()
        return {"rt": rt, "canvas": canvas, "host": host, "drawMonitors": drawMonitors, "reset": reset, "destroy": destroy_2}
    global_.TidepoolStage = {"create": create}
fn_global_saln(window)
