# radix: js wrap
# Vida Hub bridge: MangoTube shows this page in a hidden frame to list the videos in your Storage Hub. Only names, lengths and small pictures are sent, and only to Mango. Uncopyright.
js("'use strict'")
local_ = regex("^(localhost|127\\.0\\.0\\.1)$", "").test(location.hostname)
from_ = new URLSearchParams(location.search).get("from") or ""
if (window.parent == window) or (not ((from_ == "https://mango.radii-office.com") or (local_ and regex("^http:\\/\\/(localhost|127\\.0\\.0\\.1):\\d+$", "").test(from_)))):
    return
send = lambda m: window.parent.postMessage(Object.assign({"type": "vida-hub"}, m), from_)
r = indexedDB.open("vida-hub", 1)
@arrow
def _cb1zju_1():
    r.result.createObjectStore("videos", {"keyPath": "id"})
    r.result.createObjectStore("media", {"keyPath": "key"}).createIndex("vid", "vid")
r.onupgradeneeded = _cb1zju_1
r.onerror = lambda: send({"error": True, "videos": []})
@arrow
def _cb1zju_2():
    q = r.result.transaction("videos", "readonly").objectStore("videos").getAll()
    q.onerror = lambda: send({"error": True, "videos": []})
    q.onsuccess = lambda: send({"videos": q.result.sort(lambda a, b: b.saved - a.saved).map(lambda v: {"id": v.id, "name": v.name, "dur": v.dur, "w": v.w, "h": v.h, "thumb": v.thumb, "clips": v.clips})})
r.onsuccess = _cb1zju_2
