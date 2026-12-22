# radix: js strict wrap
# iKD Notebook: text cells in Keydown and JavaScript cells that run in a shared session.
def $(s, r=document):
    return r.querySelector(s)
K = window.iKD
KEY = "ikd-notebook"
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def toast(m):
    t = document.createElement("div")
    t.className = "toast"
    t.textContent = m
    document.body.append(t)
    def later():
        return t.remove()
    setTimeout(later, 2200)
WELCOME = "{import ikd}\n\n# Welcome to iKD notebooks\n\nAn **iKD** notebook is one plain-text file that mixes Keydown writing with code you can run. Click this text to edit it, and press **Shift+Enter** in a code cell to run it.\n\n```js {run}\nconst prices = { apple: 1.2, pear: 0.8, plum: 2.5 }\nObject.entries(prices).map(([name, price]) => ({ name, price, withTax: +(price * 1.2).toFixed(2) }))\n```\n\nVariables stay alive from one cell to the next, so this cell can use `prices`:\n\n```js {run}\nconst total = Object.values(prices).reduce((a, b) => a + b, 0)\nconsole.log(\"Total:\", total)\ntotal * 2\n```\n\n%milk.G(Tip) Use `display(html, \"html\")` to show your own markup.\n"
let nb
session = new K.Session()
sel = 0
saveT = 0
ids = 0
def load():
    try:
        t = localStorage.getItem(KEY)
        if t:
            return JSON.parse(t)
    except Exception as e:
        # new
        pass
    return {"name": "", "text": WELCOME}
st = load()
nb = K.parse(st.text)
$("#name").value = st.name or K.title(nb)
def save():
    clearTimeout(saveT)
    def later_2():
        try:
            localStorage.setItem(KEY, JSON.stringify({"name": $("#name").value, "text": K.serialize(nb)}))
        except Exception as e:
            toast("Could not save: the browser is full")
    saveT = setTimeout(later_2, 400)
def grow(ta):
    ta.style.height = "auto"
    ta.style.height = ta.scrollHeight + "px"
def outHtml(o):
    if o.k == "table":
        try:
            def flat_map_r(r):
                return Object.keys(r)
            rows = JSON.parse(o.t)
            cols = [*Set(rows.flatMap(flat_map_r))]
            def map_c(c):
                return "<th>" + esc(c) + "</th>"
            def map_r(r):
                def map_c_2(c):
                    return "<td>" + esc("" if r[c] == undefined else (JSON.stringify(r[c]) if typeof(r[c]) == "object" else r[c])) + "</td>"
                return "<tr>" + cols.map(map_c_2).join("") + "</tr>"
            return "<table><tr>" + cols.map(map_c).join("") + "</tr>" + rows.map(map_r).join("") + "</table>"
        except Exception as e:
            return "<div>" + esc(o.t) + "</div>"
    if o.k == "html":
        return "<iframe sandbox=\"allow-scripts\" srcdoc=\"" + esc("<!doctype html><meta charset=\"utf-8\"><body style=\"margin:8px;font-family:system-ui\">" + o.t) + "\"></iframe>"
    return "<div class=\"" + ("err" if o.k == "err" else ("val" if o.k == "val" else "")) + "\">" + esc(o.t) + "</div>"
def draw():
    box = $("#nb")
    box.innerHTML = ""
    def each_c(c, i):
        el = document.createElement("section")
        el.className = "cell" + (" sel" if i == sel else "")
        el.dataset.i = i
        ctl = "<button data-a=\"up\" title=\"Move up\">Up</button><button data-a=\"down\" title=\"Move down\">Down</button><button data-a=\"del\" title=\"Delete cell\">Delete</button>"
        if c.type == "text":
            el.innerHTML = "<div class=\"ch\"><span>Text</span><span class=\"grow\"></span>" + ctl + "</div><div class=\"view\" tabindex=\"0\"></div>"
            v = $(".view", el)
            def fn():
                if not c.src.trim():
                    v.className = "view empty"
                    v.textContent = "Click to write Keydown..."
                    return
                v.className = "view"
                def then_o(o):
                    return v.replaceChildren(o)
                def on_error():
                    v.textContent = c.src
                window.HNKeydown.render(c.src).then(then_o).catch(on_error)
            paint = fn
            paint()
            def fn_2():
                if $("textarea", el):
                    return
                const ta = document.createElement("textarea")
                ta.value = c.src
                ta.rows = 2
                v.replaceWith(ta)
                grow(ta)
                ta.focus()
                def on_input():
                    c.src = ta.value
                    grow(ta)
                    save()
                ta.addEventListener("input", on_input)
                def on_blur():
                    nv = document.createElement("div")
                    nv.className = "view"
                    nv.tabIndex = 0
                    ta.replaceWith(nv)
                    nv.addEventListener("click", edit)
                    keep = nv
                    el.querySelector(".view")
                    def fn_3():
                        if not c.src.trim():
                            nv.className = "view empty"
                            nv.textContent = "Click to write Keydown..."
                        else:
                            def then_o_2(o):
                                return nv.replaceChildren(o)
                            window.HNKeydown.render(c.src).then(then_o_2)
                    fn_3()
                ta.addEventListener("blur", on_blur)
            edit = fn_2
            v.addEventListener("click", edit)
            def on_keydown(e):
                if e.key == "Enter":
                    edit()
            v.addEventListener("keydown", on_keydown)
        else:
            el.innerHTML = "<div class=\"ch\"><span>" + esc(c.lang) + " " + ("(code hidden)" if c.flags.hide else "") + "</span><span class=\"grow\"></span>" + ("<button class=\"run\" data-a=\"run\">Run</button>" if c.lang == "js" else "") + "<select data-a=\"lang\" aria-label=\"Language\"><option>js</option><option>py</option><option>sql</option><option>sh</option><option>html</option></select>" + ctl + "</div>" + ("" if c.flags.hide else "<textarea class=\"code\" spellcheck=\"false\" rows=\"1\"></textarea>") + "<div class=\"out\"" + ("" if c.out.length else " hidden") + ">" + c.out.map(outHtml).join("") + "</div>"
            $("select", el).value = c.lang
            ta = $("textarea", el)
            if ta:
                ta.value = c.src
                def later_3():
                    return grow(ta)
                setTimeout(later_3, 0)
                def on_input_2():
                    c.src = ta.value
                    grow(ta)
                    save()
                ta.addEventListener("input", on_input_2)
                def on_keydown_2(e):
                    if e.key == "Enter" and e.shiftKey:
                        e.preventDefault()
                        def then_2():
                            if nb.cells[i + 1]:
                                sel = i + 1
                                nx = box.querySelectorAll(".cell")[i + 1]
                                if nx:
                                    t = nx.querySelector("textarea,.view")
                                    t and t.focus()
                        runCell(i).then(then_2)
                    elif e.key == "Tab":
                        e.preventDefault()
                        ta.setRangeText("  ", ta.selectionStart, ta.selectionEnd, "end")
                ta.addEventListener("keydown", on_keydown_2)
                def on_focus():
                    sel = i
                ta.addEventListener("focus", on_focus)
        box.append(el)
    nb.cells.forEach(each_c)
async def runCell(i):
    c = nb.cells[i]
    if not c or c.type != "code":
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
        c = nb.cells[i]
        if c.type == "code" and c.lang == "js" and not c.flags.manual:
            await runCell(i)
    toast("Ran all cells")
def on_click(e):
    b = e.target.closest("[data-a]")
    if not b or b.tagName == "SELECT":
        return
    i = +b.closest(".cell").dataset.i
    a = b.dataset.a
    if a == "run":
        runCell(i)
    elif a == "del":
        nb.cells.splice(i, 1)
        draw()
        save()
    elif a == "up" and i > 0:
        js(r"""[nb.cells[i - 1], nb.cells[i]] = [nb.cells[i], nb.cells[i - 1]];""")
        draw()
        save()
    elif a == "down" and i < nb.cells.length - 1:
        js(r"""[nb.cells[i + 1], nb.cells[i]] = [nb.cells[i], nb.cells[i + 1]];""")
        draw()
        save()
$("#nb").addEventListener("click", on_click)
def on_change(e):
    s = e.target.closest("select[data-a=lang]")
    if s:
        nb.cells[+s.closest(".cell").dataset.i].lang = s.value
        save()
        draw()
$("#nb").addEventListener("change", on_change)
def onclick_2():
    nb.cells.push({"type": "text", "src": ""})
    sel = nb.cells.length - 1
    draw()
    save()
    v = $("#nb").lastChild.querySelector(".view")
    v and v.click()
$("#addtext").onclick = onclick_2
def onclick_3():
    nb.cells.push({"type": "code", "lang": "js", "flags": {"run": True}, "src": "", "out": []})
    sel = nb.cells.length - 1
    draw()
    save()
    t = $("#nb").lastChild.querySelector("textarea")
    t and t.focus()
$("#addcode").onclick = onclick_3
$("#runall").onclick = runAll
def onclick_4():
    session.restart()
    toast("Session restarted: variables are gone")
$("#restart").onclick = onclick_4
def onclick_5():
    a = document.createElement("a")
    a.href = URL.createObjectURL(Blob([K.serialize(nb)], {"type": "text/plain"}))
    a.download = ($("#name").value.trim().replace(regex(r"[^\w\- ]+", "g"), "").replace(regex(r"\s+", "g"), "-") or "notebook") + ".ikd"
    document.body.append(a)
    a.click()
    def later_4():
        URL.revokeObjectURL(a.href)
        a.remove()
    setTimeout(later_4, 400)
$("#export").onclick = onclick_5
def onclick_6():
    i = document.createElement("input")
    i.type = "file"
    i.accept = ".ikd,.kd,.txt,.md"
    def onchange_2():
        f = i.files[0]
        if not f:
            return
        r = FileReader()
        def onload_2():
            nb = K.parse(String(r.result))
            $("#name").value = K.title(nb)
            session.restart()
            sel = 0
            draw()
            save()
            toast("Imported " + f.name)
        r.onload = onload_2
        r.readAsText(f)
    i.onchange = onchange_2
    i.click()
$("#import").onclick = onclick_6
def onclick_7():
    if not confirm("Start a new notebook? The current one stays saved only if you exported it."):
        return
    nb = {"imports": ["{import ikd}"], "cells": [{"type": "text", "src": "# New notebook"}]}
    $("#name").value = ""
    session.restart()
    draw()
    save()
$("#newnb").onclick = onclick_7
$("#name").addEventListener("input", save)
def on_click_2(e):
    def each_p(p):
        return p.remove()
    document.querySelectorAll(".pop").forEach(each_p)
    p = document.createElement("div")
    p.className = "pop"
    r = e.currentTarget.getBoundingClientRect()
    p.style.cssText = "top:" + (r.bottom + 6) + "px;right:12px"
    def each_x(x):
        b = document.createElement("button")
        b.textContent = x.n
        def onclick_8():
            window.AppTheme.set(x.id)
            p.remove()
        b.onclick = onclick_8
        p.append(b)
    window.AppTheme.list.forEach(each_x)
    document.body.append(p)
    def later_5():
        def on_click_3():
            return p.remove()
        return document.addEventListener("click", on_click_3, {"once": True})
    setTimeout(later_5, 0)
$("#themebtn").addEventListener("click", on_click_2)
draw()
def nb_2():
    return nb
window.IkdApp = {"nb": nb_2, "draw": draw, "runAll": runAll}
