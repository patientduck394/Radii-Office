# radix: js wrap
# =====================================================================
# Bitbook's Programs skill! Skills > Programs drops a BitLang program
# chip into the note: ✎ edits the code, and clicking the chip plays it over
# the whole document (canvas, rich-text lines, buttons and BeepBox songs)!
# =====================================================================
js("'use strict'")
BL = window.BitLang
if not BL:
    return
def ed():
    return document.getElementById("wysiwyg-canvas")
# skill(skill="beepbox", get=link, content=inherit): the song comes from the link itself!
def _cb7wdg_1(name, sk):
    if ((typeof(bbSongCandidates)) != "function") or ((typeof(bbPackSong)) != "function"):
        return Promise.reject(new Error("BeepBox songs are not available here"))
    cands = bbSongCandidates(sk.get)
    if not cands.length:
        return Promise.reject(new Error("No song data in that link (copy the full link with the # part)"))
    def _cb7wdg_2(packed):
        chip = bbBuildChip(packed, sk.label or "BeepBox Song", bbChipStyle if ((typeof(bbChipStyle)) == "string") else "cartridge")
        return chip.outerHTML
    return bbPackSong(cands[0]).then(_cb7wdg_2)
BL.host = {"skill": _cb7wdg_1}
def insertProgram():
    try:
        if (typeof(closeSkillsMenu)) == "function":
            closeSkillsMenu()
    except Exception as e:
        pass
    canvasEl = ed()
    if not canvasEl:
        return
    holder = document.createElement("div")
    holder.innerHTML = ("<div contenteditable=\"true\">" + BL.blockHTML()) + "&nbsp;</div>"
    w = holder.firstElementChild
    sel = window.getSelection()
    box = None
    if (sel.rangeCount and canvasEl.contains(sel.anchorNode)) and window.KdBlockEditor:
        box = window.KdBlockEditor.blockOf(sel.anchorNode)
    if box:
        (box.parentNode if (box.tagName == "LI") else box).after(w)
    else:
        canvasEl.appendChild(w)
    if not w.nextElementSibling:
        const d = document.createElement("div")
        d.setAttribute("contenteditable", "true")
        d.innerHTML = "<br>"
        w.after(d)
    BL.hydrate(w)
    canvasEl.dispatchEvent(new Event("input", {"bubbles": True}))
    try:
        w.scrollIntoView({"block": "center", "behavior": "smooth"})
    except Exception as e:
        pass
    try:
        if (typeof(playAeroClickSound)) == "function":
            playAeroClickSound(800, 0.08)
    except Exception as e:
        pass
    try:
        if window.OfficeShell:
            window.OfficeShell.toast("Program added! Click the chip to play it, or ✎ to edit the code!")
    except Exception as e:
        pass
def _cb7wdg_3(item):
    item.addEventListener("click", insertProgram)
document.querySelectorAll("#skills-menu-popup [data-skill=\"programs\"]").forEach(_cb7wdg_3)
window.bitbookInsertProgram = insertProgram
# Programs in notes (opened, switched to, imported) come alive when they appear!
queued = 0
def wake():
    clearTimeout(queued)
    def _cb7wdg_4():
        c = ed()
        if c:
            BL.hydrate(c)
    queued = setTimeout(_cb7wdg_4, 60)
c0 = ed()
if c0:
    new MutationObserver(wake).observe(c0, {"childList": True, "subtree": True})
wake()
# The Help Deck gets a guide button too!
deck = document.getElementById("help-deck-dialog")
if deck:
    const b = document.createElement("button")
    b.type = "button"
    b.className = "style-bar-btn"
    b.style.cssText = "padding:6px 16px;margin-right:8px;cursor:pointer"
    b.textContent = "▶ BitLang Guide"
    def _cb7wdg_5():
        try:
            deck.close()
        except Exception as e:
            pass
        BL.openDocs()
    b.addEventListener("click", _cb7wdg_5)
    const got = deck.querySelector("button[onclick*=\"close()\"]:last-of-type")
    if got and got.parentNode:
        got.parentNode.insertBefore(b, got)
    else:
        deck.appendChild(b)
