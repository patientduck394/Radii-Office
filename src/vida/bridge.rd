# radix: strict wrap
# Vida Hub bridge: MangoTube shows this page in a hidden frame to list the videos in your Storage Hub. Only names, lengths and small pictures are sent, and only to Mango. Uncopyright.
local_ = regex(r"^(localhost|127\.0\.0\.1)$", "").test(location.hostname)
from_ = URLSearchParams(location.search).get("from") or ""
if window.parent == window or not (from_ == "https://mango.radii-office.com" or local_ and regex(r"^http:\/\/(localhost|127\.0\.0\.1):\d+$", "").test(from_)):
    return
def send(m):
    return window.parent.postMessage(Object.assign({"type": "vida-hub"}, m), from_)
r = indexedDB.open("vida-hub", 1)
def onupgradeneeded_2():
    r.result.createObjectStore("videos", {"keyPath": "id"})
    r.result.createObjectStore("media", {"keyPath": "key"}).createIndex("vid", "vid")
r.onupgradeneeded = onupgradeneeded_2
r.onerror = lambda: send({"error": True, "videos": []})
def onsuccess_2():
    q = r.result.transaction("videos", "readonly").objectStore("videos").getAll()
    q.onerror = lambda: send({"error": True, "videos": []})
    q.onsuccess = lambda: send({"videos": q.result.sort(lambda a, b: b.saved - a.saved).map(lambda v: {"id": v.id, "name": v.name, "dur": v.dur, "w": v.w, "h": v.h, "thumb": v.thumb, "clips": v.clips})})
r.onsuccess = onsuccess_2
