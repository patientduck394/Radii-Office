# radix: js wrap
# The NextScript playground. Uncopyright.
use strict
def fn_id(id):
    return document.getElementById(id)
$ = fn_id
code = $("code")
box = $("errors")
KEY = "nextscript:code"
def map_u(u):
    def then_r(r):
        if not r.ok:
            raise new Error(u)
        return r.text()
    return fetch(u).then(then_r)
def then_t(t):
    return {"wyruntime": t[0], "keydown": t[1], "run": t[2]}
libs = Promise.all(["lib/wyruntime.js", "lib/keydown-nw.js", "run.js"].map(map_u)).then(then_t)
def fn_t(t):
    box.textContent = t
    box.style.display = "block" if t else "none"
show = fn_t
def build():
    res = NS.compile(code.value)
    show(res.errors.join("\n"))
    if not res.ok:
        return Promise.resolve(None)
    def then_l(l):
        page = NS.page(res, l)
        if regex(r"(^|\n)[ \t]*(keydown(\.[\w-]+)*[ \t]*:|keydown[ .])", "").test(code.value):
            page = page.replace("<style>", "<link rel=\"stylesheet\" href=\"https://radii-office.com/keydown.css?v=20261222a\">\n<style>")
        return {"page": page, "title": res.title}
    def on_error():
        show("The playground could not load its files. Check your connection and reload.")
        return None
    return libs.then(then_l).catch(on_error)
def run():
    def then_b(b):
        if b:
            $("view").srcdoc = b.page
    build().then(then_b)
def download(name, text):
    a = document.createElement("a")
    a.href = URL.createObjectURL(new Blob([text], {"type": "text/plain"}))
    a.download = name
    a.click()
    def later():
        URL.revokeObjectURL(a.href)
    setTimeout(later, 4000)
def fn_t_2(t):
    return t.toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "") or "site"
slug = fn_t_2
def each_n(n):
    o = document.createElement("option")
    o.textContent = n
    $("pick").appendChild(o)
Object.keys(NS_EXAMPLES).forEach(each_n)
saved = None
try:
    saved = localStorage.getItem(KEY)
except Exception as e:
    # storage is off
    pass
code.value = saved or NS_EXAMPLES[Object.keys(NS_EXAMPLES)[0]]
def on_change():
    code.value = NS_EXAMPLES[$("pick").value]
    keep()
    run()
$("pick").addEventListener("change", on_change)
def fn():
    try:
        localStorage.setItem(KEY, code.value)
    except Exception as e:
        # storage is off
        pass
keep = fn
code.addEventListener("input", keep)
def on_keydown(e):
    if (e.ctrlKey or e.metaKey) and e.key == "Enter":
        e.preventDefault()
        run()
        return
    if e.key == "Tab" and not e.shiftKey:
        e.preventDefault()
        code.setRangeText("    ", code.selectionStart, code.selectionEnd, "end")
        keep()
    if e.key == "Enter" and not e.ctrlKey and not e.metaKey:
        var before = code.value.slice(0, code.selectionStart).split("\n").pop()
        e.preventDefault()
        code.setRangeText("\n" + regex(r"^ *", "").exec(before)[0] + ("    " if regex(r":\s*$", "").test(before) else ""), code.selectionStart, code.selectionEnd, "end")
        keep()
code.addEventListener("keydown", on_keydown)
$("run").addEventListener("click", run)
def on_click():
    def then_b_2(b):
        if b:
            download(slug(b.title) + ".html", b.page)
    build().then(then_b_2)
$("save").addEventListener("click", on_click)
def on_click_2():
    download("site.ns", code.value)
$("source").addEventListener("click", on_click_2)
def on_message(e):
    if e.source == $("view").contentWindow and e.data and e.data.ns == "error":
        show(e.data.text)
window.addEventListener("message", on_message)
run()
