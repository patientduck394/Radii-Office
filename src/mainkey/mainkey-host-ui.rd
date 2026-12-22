# radix: js wrap
# Mainkey Host: this browser tab becomes the database "server" for every visitor of your site!
# It uses mainkey-live.js's Mainkey.host(): visitors reach this tab through public relays,
# and every message is sealed with a key that only your page snippet knows.
js("'use strict'")
ROOM_KEY = "mainkey-host-room"
EDIT_KEY = "mainkey-host-edit"
ON_KEY = "mainkey-host-on"
# (hosting starts again by itself when Mainkey opens)
hostObj = None
merged = ""
$ = lambda id: document.getElementById(id)
@arrow
def _cbfw9l_1(k):
    try:
        return localStorage.getItem(k)
    except Exception as e:
        return None
lsGet = _cbfw9l_1
@arrow
def _cbfw9l_2(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
lsSet = _cbfw9l_2
# the room stays the same every time, so the snippet on your site keeps working!
def room():
    r = lsGet(ROOM_KEY)
    if not r:
        r = window.Mainkey.makeRoom()
        lsSet(ROOM_KEY, r)
    return r
def snippet():
    return ("<div data-mainkey=\"database.kb\" data-mainkey-host=\"" + room()) + "\"></div>\n<script src=\"mainkey-live.js\"></script>"
def setStatus(text):
    el = $("host-status")
    if el:
        el.textContent = text
def paint(info):
    btn = $("btn-host")
    if not hostObj:
        if btn:
            btn.textContent = "📡 Host"
        setStatus("Not hosting. Click Start hosting! Your site keeps working even after you close this tab!")
    else:
        const v = info.visitors if info else 0
        const r = info.relays if info else 0
        if btn:
            btn.textContent = ("📡 Hosting · " + v) + (" visitor" if (v == 1) else " visitors")
        setStatus(info.error if (info and info.error) else (merged + ((((((((("Hosting live through " + r) + (" relay" if (r == 1) else " relays")) + "! ") + v) + (" visitor" if (v == 1) else " visitors")) + " connected") + (" (read-only)" if (info and info.readOnly) else "")) + "!") if r else "Connecting to the relays…")))
    start = $("host-start")
    stopB = $("host-stop")
    if start:
        start.hidden = not (not hostObj)
    if stopB:
        stopB.hidden = not hostObj
    sn = $("host-snippet")
    if sn:
        sn.textContent = snippet()
def _cbfw9l_3():
    edit = $("host-edit")
    if edit:
        edit.checked = lsGet(EDIT_KEY) != "0"
    paint(hostObj.info() if hostObj else None)
    $("host-modal").style.display = "flex"
window.openHostModal = _cbfw9l_3
def _cbfw9l_4():
    $("host-modal").style.display = "none"
window.closeHostModal = _cbfw9l_4
def _cbfw9l_5():
    if hostObj:
        return
    if (not window.Mainkey) or (not window.Mainkey.host):
        setStatus("The hosting library did not load!")
        return
    try:
        @arrow
        def _cbfw9l_6(doc):
            global fields, records
            # a visitor changed something: take the new data, save it here, and redraw
            fields = doc.fields
            records = doc.records
            savePlain()
            render()
        @arrow
        def _cbfw9l_7():
            # visitors kept using the site while this tab was closed: their changes are merged in!
            merged = "Merged in the changes visitors made while you were away! "
            paint(hostObj.info() if hostObj else None)
        hostObj = window.Mainkey.host({"getDoc": lambda: {"app": "Radii Base", "version": "1.0", "fields": fields, "records": records}, "setDoc": _cbfw9l_6}, {"room": room(), "readOnly": not ($("host-edit").checked if $("host-edit") else True), "onStatus": paint, "onMerge": _cbfw9l_7})
    except Exception as e:
        setStatus(e.message)
        return
    lsSet(ON_KEY, "1")
    paint(hostObj.info())
window.startHosting = _cbfw9l_5
def _cbfw9l_8():
    if hostObj:
        hostObj.stop()
        hostObj = None
    lsSet(ON_KEY, "0")
    paint(None)
window.stopHosting = _cbfw9l_8
def _cbfw9l_9():
    on = $("host-edit").checked
    lsSet(EDIT_KEY, "1" if on else "0")
    if hostObj:
        hostObj.setReadOnly(not on)
window.hostEditToggle = _cbfw9l_9
def _cbfw9l_10():
    if hostObj:
        window.stopHosting()
    lsSet(ROOM_KEY, window.Mainkey.makeRoom())
    paint(None)
    setStatus("New room made! Update the snippet on your site (the old one stops working)!")
window.hostNewRoom = _cbfw9l_10
def _cbfw9l_11():
    t = snippet()
    ok = lambda: setStatus("Snippet copied! Paste it into your page, next to database.kb and mainkey-live.js!")
    try:
        navigator.clipboard.writeText(t).then(ok, lambda: setStatus("Select the snippet and copy it yourself!"))
    except Exception as e:
        setStatus("Select the snippet and copy it yourself!")
window.copyHostSnippet = _cbfw9l_11
# your own edits here go out to every visitor too!
savePlain = window.persist
def _cbfw9l_12():
    savePlain()
    if hostObj:
        hostObj.changed()
window.persist = _cbfw9l_12
@arrow
def _cbfw9l_13():
    if hostObj:
        hostObj.stop()
window.addEventListener("beforeunload", _cbfw9l_13)
# it was hosting when Mainkey was closed: carry on (and take in what visitors changed meanwhile)!
if lsGet(ON_KEY) == "1":
    @arrow
    def _cbfw9l_14():
        try:
            window.startHosting()
        except Exception as e:
            pass
    const resume = _cbfw9l_14
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", resume)
    else:
        setTimeout(resume, 0)
