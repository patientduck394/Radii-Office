# radix: js wrap
# iKD Notebook: text cells in Keydown and JavaScript cells that run in a shared session.
js("'use strict'")
$ = lambda s, r=document: r.querySelector(s)
K = window.iKD
KEY = "ikd-notebook"
esc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
@arrow
def _cbam26_1(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    setTimeout(lambda: t.remove(), 2200)
toast = _cbam26_1
WELCOME = "{import ikd}\n\n# Welcome to iKD notebooks\n\nAn **iKD** notebook is one plain-text file that mixes Keydown writing with code you can run. Click this text to edit it, and press **Shift+Enter** in a code cell to run it.\n\n```js {run}\nconst prices = { apple: 1.2, pear: 0.8, plum: 2.5 }\nObject.entries(prices).map(([name, price]) => ({ name, price, withTax: +(price * 1.2).toFixed(2) }))\n```\n\nVariables stay alive from one cell to the next, so this cell can use `prices`:\n\n```js {run}\nconst total = Object.values(prices).reduce((a, b) => a + b, 0)\nconsole.log(\"Total:\", total)\ntotal * 2\n```\n\n%milk.G(Tip) Use `display(html, \"html\")` to show your own markup.\n"
let nb
session = new K.Session()
sel = 0
saveT = 0
ids = 0
@arrow
def _cbam26_2():
    try:
        const t = localStorage.getItem(KEY)
        if t:
            return JSON.parse(t)
    except Exception as e:
        # new
        pass
    return {"name": "", "text": WELCOME}
load = _cbam26_2
st = load()
nb = K.parse(st.text)
$("#name").value = st.name or K.title(nb)
@arrow
def _cbam26_3():
    clearTimeout(saveT)
    @arrow
    def _cbam26_4():
        try:
            localStorage.setItem(KEY, JSON.stringify({"name": $("#name").value, "text": K.serialize(nb)}))
        except Exception as e:
            toast("Could not save: the browser is full")
    saveT = setTimeout(_cbam26_4, 400)
save = _cbam26_3
@arrow
def _cbam26_5(ta):
    ta.style.height = "auto"
    ta.style.height = ta.scrollHeight + "px"
grow = _cbam26_5
def outHtml(o):
    if o.k == "table":
        try:
            const rows = JSON.parse(o.t)
            const cols = [*new Set(rows.flatMap(lambda r: Object.keys(r)))]
            return ((("<table><tr>" + cols.map(lambda c: ("<th>" + esc(c)) + "</th>").join("")) + "</tr>") + rows.map(lambda r: ("<tr>" + cols.map(lambda c: ("<td>" + esc("" if (r[c] == undefined) else (JSON.stringify(r[c]) if ((typeof(r[c])) == "object") else r[c]))) + "</td>").join("")) + "</tr>").join("")) + "</table>"
        except Exception as e:
            return ("<div>" + esc(o.t)) + "</div>"
    if o.k == "html":
        return ("<iframe sandbox=\"allow-scripts\" srcdoc=\"" + esc("<!doctype html><meta charset=\"utf-8\"><body style=\"margin:8px;font-family:system-ui\">" + o.t)) + "\"></iframe>"
    return ((("<div class=\"" + ("err" if (o.k == "err") else ("val" if (o.k == "val") else ""))) + "\">") + esc(o.t)) + "</div>"
def draw():
    box = $("#nb")
    box.innerHTML = ""
    @arrow
    def _cbam26_6(c, i):
        el = document.createElement("section")
        el.className = "cell" + (" sel" if (i == sel) else "")
        el.dataset.i = i
        ctl = "<button data-a=\"up\" title=\"Move up\">Up</button><button data-a=\"down\" title=\"Move down\">Down</button><button data-a=\"del\" title=\"Delete cell\">Delete</button>"
        if c.type == "text":
            el.innerHTML = ("<div class=\"ch\"><span>Text</span><span class=\"grow\"></span>" + ctl) + "</div><div class=\"view\" tabindex=\"0\"></div>"
            const v = $(".view", el)
            @arrow
            def _cbam26_7():
                if not c.src.trim():
                    v.className = "view empty"
                    v.textContent = "Click to write Keydown..."
                    return
                v.className = "view"
                @arrow
                def _cbam26_8():
                    v.textContent = c.src
                window.HNKeydown.render(c.src).then(lambda o: v.replaceChildren(o)).catch(_cbam26_8)
            const paint = _cbam26_7
            paint()
            @arrow
            def _cbam26_9():
                if $("textarea", el):
                    return
                const ta = document.createElement("textarea")
                ta.value = c.src
                ta.rows = 2
                v.replaceWith(ta)
                grow(ta)
                ta.focus()
                @arrow
                def _cbam26_10():
                    c.src = ta.value
                    grow(ta)
                    save()
                ta.addEventListener("input", _cbam26_10)
                @arrow
                def _cbam26_11():
                    nv = document.createElement("div")
                    nv.className = "view"
                    nv.tabIndex = 0
                    ta.replaceWith(nv)
                    nv.addEventListener("click", edit)
                    keep = nv
                    el.querySelector(".view")
                    def _cbam26_12():
                        if not c.src.trim():
                            nv.className = "view empty"
                            nv.textContent = "Click to write Keydown..."
                        else:
                            window.HNKeydown.render(c.src).then(lambda o: nv.replaceChildren(o))
                    _cbam26_12()
                ta.addEventListener("blur", _cbam26_11)
            const edit = _cbam26_9
            v.addEventListener("click", edit)
            @arrow
            def _cbam26_13(e):
                if e.key == "Enter":
                    edit()
            v.addEventListener("keydown", _cbam26_13)
        else:
            el.innerHTML = ((((((((((((("<div class=\"ch\"><span>" + esc(c.lang)) + " ") + ("(code hidden)" if c.flags.hide else "")) + "</span><span class=\"grow\"></span>") + ("<button class=\"run\" data-a=\"run\">Run</button>" if (c.lang == "js") else "")) + "<select data-a=\"lang\" aria-label=\"Language\"><option>js</option><option>py</option><option>sql</option><option>sh</option><option>html</option></select>") + ctl) + "</div>") + ("" if c.flags.hide else "<textarea class=\"code\" spellcheck=\"false\" rows=\"1\"></textarea>")) + "<div class=\"out\"") + ("" if c.out.length else " hidden")) + ">") + c.out.map(outHtml).join("")) + "</div>"
            $("select", el).value = c.lang
            const ta = $("textarea", el)
            if ta:
                ta.value = c.src
                setTimeout(lambda: grow(ta), 0)
                @arrow
                def _cbam26_14():
                    c.src = ta.value
                    grow(ta)
                    save()
                ta.addEventListener("input", _cbam26_14)
                @arrow
                def _cbam26_15(e):
                    if (e.key == "Enter") and e.shiftKey:
                        e.preventDefault()
                        @arrow
                        def _cbam26_16():
                            if nb.cells[i + 1]:
                                sel = i + 1
                                const nx = box.querySelectorAll(".cell")[i + 1]
                                if nx:
                                    const t = nx.querySelector("textarea,.view")
                                    t and t.focus()
                        runCell(i).then(_cbam26_16)
                    elif e.key == "Tab":
                        e.preventDefault()
                        ta.setRangeText("  ", ta.selectionStart, ta.selectionEnd, "end")
                ta.addEventListener("keydown", _cbam26_15)
                @arrow
                def _cbam26_17():
                    sel = i
                ta.addEventListener("focus", _cbam26_17)
        box.append(el)
    nb.cells.forEach(_cbam26_6)
async def runCell(i):
    c = nb.cells[i]
    if (not c) or (c.type != "code"):
        return
    el = $("#nb").children[i]
    out = $(".out", el)
    out.hidden = False
    out.innerHTML = "<div class=\"busy\">Running...</div>"
    if c.lang != "js":
        c.out = [{"k": "err", "t": "Only JavaScript cells can run so far. Other languages are shown as code."}]
        out.innerHTML = c.out.map(outHtml).join("")
        return
    r = await session.run(c.src, 10000)
    c.out = r.out
    out.hidden = not c.out.length
    out.innerHTML = c.out.map(outHtml).join("")
    save()
async def runAll():
    cfor let i = 0; i < nb.cells.length; i += 1:
        const c = nb.cells[i]
        if ((c.type == "code") and (c.lang == "js")) and (not c.flags.manual):
            await runCell(i)
    toast("Ran all cells")
@arrow
def _cbam26_18(e):
    b = e.target.closest("[data-a]")
    if (not b) or (b.tagName == "SELECT"):
        return
    i = +b.closest(".cell").dataset.i
    a = b.dataset.a
    if a == "run":
        runCell(i)
    elif a == "del":
        nb.cells.splice(i, 1)
        draw()
        save()
    elif (a == "up") and (i > 0):
        js(r"""[nb.cells[i - 1], nb.cells[i]] = [nb.cells[i], nb.cells[i - 1]];""")
        draw()
        save()
    elif (a == "down") and (i < (nb.cells.length - 1)):
        js(r"""[nb.cells[i + 1], nb.cells[i]] = [nb.cells[i], nb.cells[i + 1]];""")
        draw()
        save()
$("#nb").addEventListener("click", _cbam26_18)
@arrow
def _cbam26_19(e):
    s = e.target.closest("select[data-a=lang]")
    if s:
        nb.cells[+s.closest(".cell").dataset.i].lang = s.value
        save()
        draw()
$("#nb").addEventListener("change", _cbam26_19)
@arrow
def _cbam26_20():
    nb.cells.push({"type": "text", "src": ""})
    sel = nb.cells.length - 1
    draw()
    save()
    v = $("#nb").lastChild.querySelector(".view")
    v and v.click()
$("#addtext").onclick = _cbam26_20
@arrow
def _cbam26_21():
    nb.cells.push({"type": "code", "lang": "js", "flags": {"run": True}, "src": "", "out": []})
    sel = nb.cells.length - 1
    draw()
    save()
    t = $("#nb").lastChild.querySelector("textarea")
    t and t.focus()
$("#addcode").onclick = _cbam26_21
$("#runall").onclick = runAll
@arrow
def _cbam26_22():
    session.restart()
    toast("Session restarted: variables are gone")
$("#restart").onclick = _cbam26_22
@arrow
def _cbam26_23():
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([K.serialize(nb)], {"type": "text/plain"}))
    a.download = ($("#name").value.trim().replace(regex("[^\\w\\- ]+", "g"), "").replace(regex("\\s+", "g"), "-") or "notebook") + ".ikd"
    document.body.append(a)
    a.click()
    @arrow
    def _cbam26_24():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(_cbam26_24, 400)
$("#export").onclick = _cbam26_23
@arrow
def _cbam26_25():
    i = document.createElement("input")
    i.type = "file"
    i.accept = ".ikd,.kd,.txt,.md"
    @arrow
    def _cbam26_26():
        f = i.files[0]
        if not f:
            return
        r = new FileReader()
        @arrow
        def _cbam26_27():
            nb = K.parse(String(r.result))
            $("#name").value = K.title(nb)
            session.restart()
            sel = 0
            draw()
            save()
            toast("Imported " + f.name)
        r.onload = _cbam26_27
        r.readAsText(f)
    i.onchange = _cbam26_26
    i.click()
$("#import").onclick = _cbam26_25
@arrow
def _cbam26_28():
    if not confirm("Start a new notebook? The current one stays saved only if you exported it."):
        return
    nb = {"imports": ["{import ikd}"], "cells": [{"type": "text", "src": "# New notebook"}]}
    $("#name").value = ""
    session.restart()
    draw()
    save()
$("#newnb").onclick = _cbam26_28
$("#name").addEventListener("input", save)
@arrow
def _cbam26_29(e):
    document.querySelectorAll(".pop").forEach(lambda p: p.remove())
    p = document.createElement("div")
    p.className = "pop"
    r = e.currentTarget.getBoundingClientRect()
    p.style.cssText = ("top:" + (r.bottom + 6)) + "px;right:12px"
    @arrow
    def _cbam26_30(x):
        b = document.createElement("button")
        b.textContent = x.n
        @arrow
        def _cbam26_31():
            window.AppTheme.set(x.id)
            p.remove()
        b.onclick = _cbam26_31
        p.append(b)
    window.AppTheme.list.forEach(_cbam26_30)
    document.body.append(p)
    setTimeout(lambda: document.addEventListener("click", lambda: p.remove(), {"once": True}), 0)
$("#themebtn").addEventListener("click", _cbam26_29)
draw()
window.IkdApp = {"nb": lambda: nb, "draw": draw, "runAll": runAll}
