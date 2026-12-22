# radix: js strict wrap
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
def onerror_2():
    return send({"error": True, "videos": []})
r.onerror = onerror_2
def onsuccess_2():
    q = r.result.transaction("videos", "readonly").objectStore("videos").getAll()
    def onerror_3():
        return send({"error": True, "videos": []})
    q.onerror = onerror_3
    def onsuccess_3():
        def compare_a(a, b):
            return b.saved - a.saved
        def map_v(v):
            return {"id": v.id, "name": v.name, "dur": v.dur, "w": v.w, "h": v.h, "thumb": v.thumb, "clips": v.clips}
        return send({"videos": q.result.sort(compare_a).map(map_v)})
    q.onsuccess = onsuccess_3
r.onsuccess = onsuccess_2
