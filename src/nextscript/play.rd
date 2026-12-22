# radix: js wrap
# The NextScript playground. Uncopyright.
js("'use strict'")
def _cb1u2l_1(id):
    return document.getElementById(id)
$ = _cb1u2l_1
code = $("code")
box = $("errors")
KEY = "nextscript:code"
def _cb1u2l_2(u):
    def _cb1u2l_3(r):
        if not r.ok:
            raise new Error(u)
        return r.text()
    return fetch(u).then(_cb1u2l_3)
def _cb1u2l_4(t):
    return {"wyruntime": t[0], "keydown": t[1], "run": t[2]}
libs = Promise.all(["lib/wyruntime.js", "lib/keydown-nw.js", "run.js"].map(_cb1u2l_2)).then(_cb1u2l_4)
def _cb1u2l_5(t):
    box.textContent = t
    box.style.display = "block" if t else "none"
show = _cb1u2l_5
def build():
    res = NS.compile(code.value)
    show(res.errors.join("\n"))
    if not res.ok:
        return Promise.resolve(None)
    def _cb1u2l_6(l):
        page = NS.page(res, l)
        if regex("(^|\\n)[ \\t]*(keydown(\\.[\\w-]+)*[ \\t]*:|keydown[ .])", "").test(code.value):
            page = page.replace("<style>", "<link rel=\"stylesheet\" href=\"https://radii-office.com/keydown.css?v=20261222a\">\n<style>")
        return {"page": page, "title": res.title}
    def _cb1u2l_7():
        show("The playground could not load its files. Check your connection and reload.")
        return None
    return libs.then(_cb1u2l_6).catch(_cb1u2l_7)
def run():
    def _cb1u2l_8(b):
        if b:
            $("view").srcdoc = b.page
    build().then(_cb1u2l_8)
def download(name, text):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([text], {"type": "text/plain"}))
    a.download = name
    a.click()
    def _cb1u2l_9():
        URL.revokeObjectURL(a.href)
    setTimeout(_cb1u2l_9, 4000)
def _cb1u2l_10(t):
    return t.toLowerCase().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-|-$", "g"), "") or "site"
slug = _cb1u2l_10
def _cb1u2l_11(n):
    o = document.createElement("option")
    o.textContent = n
    $("pick").appendChild(o)
Object.keys(NS_EXAMPLES).forEach(_cb1u2l_11)
saved = None
try:
    saved = localStorage.getItem(KEY)
except Exception as e:
    # storage is off
    pass
code.value = saved or NS_EXAMPLES[Object.keys(NS_EXAMPLES)[0]]
def _cb1u2l_12():
    code.value = NS_EXAMPLES[$("pick").value]
    keep()
    run()
$("pick").addEventListener("change", _cb1u2l_12)
def _cb1u2l_13():
    try:
        localStorage.setItem(KEY, code.value)
    except Exception as e:
        # storage is off
        pass
keep = _cb1u2l_13
code.addEventListener("input", keep)
def _cb1u2l_14(e):
    if (e.ctrlKey or e.metaKey) and (e.key == "Enter"):
        e.preventDefault()
        run()
        return
    if (e.key == "Tab") and (not e.shiftKey):
        e.preventDefault()
        code.setRangeText("    ", code.selectionStart, code.selectionEnd, "end")
        keep()
    if ((e.key == "Enter") and (not e.ctrlKey)) and (not e.metaKey):
        var before = code.value.slice(0, code.selectionStart).split("\n").pop()
        e.preventDefault()
        code.setRangeText(("\n" + regex("^ *", "").exec(before)[0]) + ("    " if regex(":\\s*$", "").test(before) else ""), code.selectionStart, code.selectionEnd, "end")
        keep()
code.addEventListener("keydown", _cb1u2l_14)
$("run").addEventListener("click", run)
def _cb1u2l_15():
    def _cb1u2l_16(b):
        if b:
            download(slug(b.title) + ".html", b.page)
    build().then(_cb1u2l_16)
$("save").addEventListener("click", _cb1u2l_15)
def _cb1u2l_17():
    download("site.ns", code.value)
$("source").addEventListener("click", _cb1u2l_17)
def _cb1u2l_18(e):
    if ((e.source == $("view").contentWindow) and e.data) and (e.data.ns == "error"):
        show(e.data.text)
window.addEventListener("message", _cb1u2l_18)
run()
