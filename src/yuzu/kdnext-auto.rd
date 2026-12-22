# radix: js wrap
# Keydown Next for Yuzu: custom @style tags, live {{values}} and ::chart/::poll/::quiz/::timer/::map blocks come alive in message bodies and the compose preview!
js("'use strict'")
sel = ".yz-read-body.keydown-doc, #yz-compose-preview"
def run(el):
    if ((not window.KeydownNext) or (not el)) or (el.__kdnSig == el.innerHTML):
        return
    try:
        window.KeydownNext.apply(el)
    except Exception as e:
        pass
    el.__kdnSig = el.innerHTML
def scan():
    document.querySelectorAll(sel).forEach(run)
new MutationObserver(lambda: scan()).observe(document.body, {"childList": True, "subtree": True, "characterData": True})
scan()
