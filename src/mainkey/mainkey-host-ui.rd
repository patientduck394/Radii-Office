# radix: js strict wrap
# Mainkey Host: this browser tab becomes the database "server" for every visitor of your site!
# It uses mainkey-live.js's Mainkey.host(): visitors reach this tab through public relays,
# and every message is sealed with a key that only your page snippet knows.
ROOM_KEY = "mainkey-host-room"
EDIT_KEY = "mainkey-host-edit"
ON_KEY = "mainkey-host-on"
# (hosting starts again by itself when Mainkey opens)
hostObj = None
merged = ""
def $(id):
    return document.getElementById(id)
def lsGet(k):
    try:
        return localStorage.getItem(k)
    except Exception as e:
        return None
def lsSet(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
# the room stays the same every time, so the snippet on your site keeps working!
def room():
    r = lsGet(ROOM_KEY)
    if not r:
        r = window.Mainkey.makeRoom()
        lsSet(ROOM_KEY, r)
    return r
def snippet():
    return "<div data-mainkey=\"database.kb\" data-mainkey-host=\"" + room() + "\"></div>\n<script src=\"mainkey-live.js\"></script>"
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
        v = info.visitors if info else 0
        r = info.relays if info else 0
        if btn:
            btn.textContent = "📡 Hosting · " + v + (" visitor" if v == 1 else " visitors")
        setStatus(info.error if info and info.error else merged + ("Hosting live through " + r + (" relay" if r == 1 else " relays") + "! " + v + (" visitor" if v == 1 else " visitors") + " connected" + (" (read-only)" if info and info.readOnly else "") + "!" if r else "Connecting to the relays…"))
    start = $("host-start")
    stopB = $("host-stop")
    if start:
        start.hidden = not not hostObj
    if stopB:
        stopB.hidden = not hostObj
    sn = $("host-snippet")
    if sn:
        sn.textContent = snippet()
def open_host_modal():
    edit = $("host-edit")
    if edit:
        edit.checked = lsGet(EDIT_KEY) != "0"
    paint(hostObj.info() if hostObj else None)
    $("host-modal").style.display = "flex"
window.openHostModal = open_host_modal
def close_host_modal():
    $("host-modal").style.display = "none"
window.closeHostModal = close_host_modal
def start_hosting():
    if hostObj:
        return
    if not window.Mainkey or not window.Mainkey.host:
        setStatus("The hosting library did not load!")
        return
    try:
        def get_doc():
            return {"app": "Radii Base", "version": "1.0", "fields": fields, "records": records}
        def set_doc(doc):
            global fields, records
            # a visitor changed something: take the new data, save it here, and redraw
            fields = doc.fields
            records = doc.records
            savePlain()
            render()
        def on_merge():
            # visitors kept using the site while this tab was closed: their changes are merged in!
            merged = "Merged in the changes visitors made while you were away! "
            paint(hostObj.info() if hostObj else None)
        hostObj = window.Mainkey.host({"getDoc": get_doc, "setDoc": set_doc}, {"room": room(), "readOnly": not ($("host-edit").checked if $("host-edit") else True), "onStatus": paint, "onMerge": on_merge})
    except Exception as e:
        setStatus(e.message)
        return
    lsSet(ON_KEY, "1")
    paint(hostObj.info())
window.startHosting = start_hosting
def stop_hosting():
    if hostObj:
        hostObj.stop()
        hostObj = None
    lsSet(ON_KEY, "0")
    paint(None)
window.stopHosting = stop_hosting
def host_edit_toggle():
    on = $("host-edit").checked
    lsSet(EDIT_KEY, "1" if on else "0")
    if hostObj:
        hostObj.setReadOnly(not on)
window.hostEditToggle = host_edit_toggle
def host_new_room():
    if hostObj:
        window.stopHosting()
    lsSet(ROOM_KEY, window.Mainkey.makeRoom())
    paint(None)
    setStatus("New room made! Update the snippet on your site (the old one stops working)!")
window.hostNewRoom = host_new_room
def copy_host_snippet():
    t = snippet()
    def ok():
        return setStatus("Snippet copied! Paste it into your page, next to database.kb and mainkey-live.js!")
    try:
        def then_2():
            return setStatus("Select the snippet and copy it yourself!")
        navigator.clipboard.writeText(t).then(ok, then_2)
    except Exception as e:
        setStatus("Select the snippet and copy it yourself!")
window.copyHostSnippet = copy_host_snippet
# your own edits here go out to every visitor too!
savePlain = window.persist
def persist_2():
    savePlain()
    if hostObj:
        hostObj.changed()
window.persist = persist_2
def on_beforeunload():
    if hostObj:
        hostObj.stop()
window.addEventListener("beforeunload", on_beforeunload)
# it was hosting when Mainkey was closed: carry on (and take in what visitors changed meanwhile)!
if lsGet(ON_KEY) == "1":
    def fn():
        try:
            window.startHosting()
        except Exception as e:
            pass
    resume = fn
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", resume)
    else:
        setTimeout(resume, 0)
