# radix: js strict wrap
# Vida and MangoTube: send a finished video straight to MangoTube, pick a video from your Storage Hub inside MangoTube, or edit a MangoTube video here.
# It works with two windows talking through postMessage, and only with the real Mango address (and localhost while testing). Uncopyright, my own code.
V = window.Vida
A = window.VidaApp
def $(id):
    return document.getElementById(id)
local_ = regex(r"^(localhost|127\.0\.0\.1)$", "").test(location.hostname)
def okOrigin(o):
    return o == "https://mango.radii-office.com" or local_ and regex(r"^http:\/\/(localhost|127\.0\.0\.1):\d+$", "").test(o)
MANGO = localStorage.getItem("vida_mango_origin") if local_ and localStorage.getItem("vida_mango_origin") else "https://mango.radii-office.com"
q = URLSearchParams(location.search)
mode = q.get("mango")
from_ = q.get("from")
M = {"linked": False, "origin": None}
# opened by MangoTube? then answers go back to that window, and only if it really is Mango
if mode and window.opener and from_ and okOrigin(from_):
    M.linked = True
    M.origin = from_
window.VidaMango = M
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c]
    return String(s).replace(regex(r'[&<>"]', "g"), replace_c)
def pack(d):
    return {"type": "vida-video", "file": File([d.blob], (d.name or "My video").replace(regex(r"[^\w .-]+", "g"), "") + "." + d.ext, {"type": d.blob.type}), "name": d.name, "duration": d.duration, "w": d.w, "h": d.h, "thumb": d.thumb}
# Mango picked a Hub video: render it here, inside Mango's hidden frame, and hand the finished file back
if mode == "render" and window.parent != window and from_ and okOrigin(from_):
    def fn_d(d):
        return window.parent.postMessage(d, from_)
    const tell = fn_d
    async def on_load():
        try:
            H = window.VidaHub
            id = q.get("id")
            if not H:
                raise Error("no hub")
            H.id = None
            H.quiet = True
            async def keep_current():
                pass
            H.keepCurrent = keep_current
            if not await H.open(id):
                raise Error("missing")
            H.id = None
            # nothing is written back to the Hub
            if not V.endTime() > 0:
                raise Error("empty")
            def fn_r(r):
                return setTimeout(r, 1200)
            await Promise(fn_r)
            # let the pictures and clips load
            card = document.createElement("div")
            card.innerHTML = "<div id=\"exbar\"><i></i></div><p id=\"exmsg\"></p><button id=\"exg\"></button><button id=\"exm\"></button><button id=\"exf\"></button>"
            def deliver_2(d):
                return tell(pack(d))
            M.deliver = deliver_2
            # (M.deliver below is the two-window way; here the answer goes to the frame's parent)
            def every():
                return tell({"type": "vida-progress", "p": parseFloat(card.querySelector("i").style.width) or 0})
            tick = setInterval(every, 400)
            await A.runExport(8e6, card, True)
            clearInterval(tick)
        except Exception as e:
            tell({"type": "vida-failed", "why": String(e and e.message or e)})
    window.addEventListener("load", on_load)
    return
# Vida Lite: the same Vida, inside Mango, for remixing a video. Fewer buttons, plus a Music tab with songs from MangoTunes
if mode == "lite" and window.parent != window and from_ and okOrigin(from_):
    def fn_d_2(d):
        return window.parent.postMessage(d, from_)
    const tell = fn_d_2
    songs = []
    wanted = None
    loaded = False
    untouched = None
    fresh = False
    # fresh = a brand new video made from nothing
    # a remix has to change something. This is what the video looks and sounds like (names, ids and leftovers from just looking around do not count)
    def fn():
        def map_c(c):
            return c.track
        def compare_a(a, b):
            return a - b
        P = V.proj
        used = [*Set(P.clips.map(map_c))].sort(compare_a)
        cam = P.camera
        def tidy(k, v):
            return undefined if k[0] == "_" or k == "id" or k == "name" or k == "film" or k == "crop" and v and not v.l and not v.t and not v.r and not v.b or k == "kf" and v and not Object.keys(v).length else (undefined if k == "crop" and not v else v)
        def map_c_2(c):
            t = P.tracks[c.track] or {}
            return JSON.stringify(Object.assign({}, c, {"track": used.indexOf(c.track), "off": not not t.hidden, "quiet": not not t.muted}), tidy)
        return JSON.stringify([P.w, P.h, P.bg, not not (P.watermark and P.watermark.on), [cam.kf, cam.p, cam.layers] if cam and cam.on != False and (Object.keys(cam.kf or {}).length or Object.keys(cam.p or {}).length or (cam.layers or []).length) else 0, P.clips.map(map_c_2).sort()])
    shape = fn
    def fn_2():
        return not V.proj.clips.length if fresh else untouched is not null and shape() == untouched
    def fn_3():
        return A.toast("Add something first! Import a video or picture, add text or a song." if fresh else "Change something first! Trim it, add text, an effect or a song.")
    same = fn_2
    nudge = fn_3
    def on_click(e):
        if e.target.closest and e.target.closest("#export, #exm") and same():
            e.preventDefault()
            e.stopImmediatePropagation()
            nudge()
    document.addEventListener("click", on_click, True)
    M.lite = True
    document.documentElement.classList.add("lite")
    css = document.createElement("style")
    css.textContent = "html.lite #break,html.lite #hub,html.lite #open,html.lite #save,html.lite #graphbtn,html.lite #autokey,html.lite #kfpick,html.lite #ltabs [data-t=tpl],html.lite [class^=rc-],html.lite [id^=rc-]{display:none!important}.lsong{display:block;width:100%;text-align:left;margin:0 0 6px}.lsong small{display:block;opacity:.7}"
    document.head.appendChild(css)
    document.querySelector("#ltabs [data-t=music]").hidden = False
    brand = document.querySelector(".brand b")
    if brand:
        brand.insertAdjacentHTML("beforeend", " <small>Lite</small>")
    $("export").lastChild.textContent = "Make my remix"
    close = document.createElement("button")
    close.className = "btn"
    close.id = "lclose"
    close.textContent = "Close"
    def onclick_2():
        return tell({"type": "vida-close"})
    close.onclick = onclick_2
    $("export").after(close)
    def music_panel(body):
        note = document.createElement("p")
        note.className = "note"
        note.textContent = "CC0 songs from MangoTunes. Click one to add it at the playhead. Your own sound files go in Media." if songs.length else "No songs on MangoTunes yet. Add your own sound file in Media."
        body.appendChild(note)
        def each_x(x):
            b = document.createElement("button")
            b.className = "btn lsong"
            b.innerHTML = esc(x.title) + "<small>" + esc(x.artist) + "</small>"
            def onclick_3():
                wanted = x.id
                A.toast("Getting the song...")
                tell({"type": "vida-song", "id": x.id})
            b.onclick = onclick_3
            body.appendChild(b)
        songs.forEach(each_x)
    M.musicPanel = music_panel
    def dress_export(card):
        card.querySelector("h2").textContent = "Make my video" if fresh else "Make my remix"
        card.querySelector("#exg").hidden = True
        card.querySelector("#exf").hidden = True
        go = card.querySelector("#exm")
        go.textContent = "Make my video" if fresh else "Make my remix"
        go.classList.add("pri")
    M.dressExport = dress_export
    def deliver_3(d):
        return nudge() if same() else tell(Object.assign(pack(d), {"type": "vida-remix"}))
    M.deliver = deliver_3
    async def on_message(e):
        if e.origin != from_ or e.source != window.parent or not e.data:
            return
        d = e.data
        try:
            if d.type == "mango-new" and not loaded:
                loaded = True
                fresh = True
                songs = d.songs if Array.isArray(d.songs) else []
                V.proj.name = "My new video"
                $("title").value = V.proj.name
                if d.tall:
                    V.proj.w = 720
                    V.proj.h = 1280
                V.onChange()
                $("export").lastChild.textContent = "Make my video"
                tell({"type": "vida-loaded"})
            elif d.type == "mango-video" and isinstance(d.file, Blob) and not loaded:
                loaded = True
                songs = d.songs if Array.isArray(d.songs) else []
                const a = await A.importFile(d.file)
                if not a:
                    raise Error("bad file")
                if a.w and a.h:
                    k = Math.min(1, 1280 / Math.max(a.w, a.h))
                    V.proj.w = Math.round(a.w * k / 2) * 2
                    V.proj.h = Math.round(a.h * k / 2) * 2
                V.proj.name = String(d.name or "My remix").slice(0, 60)
                $("title").value = V.proj.name
                A.addAssetClip(a)
                A.seek(0)
                V.onChange()
                untouched = shape()
                tell({"type": "vida-loaded"})
            elif d.type == "mango-song" and isinstance(d.file, Blob) and d.id == wanted:
                wanted = None
                const a = await A.importFile(d.file)
                if a:
                    A.addAssetClip(a)
                    A.toast("The song is on the timeline!")
        except Exception as x:
            A.toast("That could not be opened")
    window.addEventListener("message", on_message)
    def fn_4():
        return tell({"type": "vida-ready", "mode": "lite"})
    const hello = fn_4
    if document.readyState == "complete":
        setTimeout(hello, 300)
    else:
        def on_load_2():
            return setTimeout(hello, 300)
        window.addEventListener("load", on_load_2)
    return
# the export is done: hand the video to MangoTube
def fn_d_3(d):
    if M.linked and window.opener and not window.opener.closed:
        window.opener.postMessage(pack(d), M.origin)
        A.toast("Sent to MangoTube!")
        const c = A.modal("<h2>Sent to MangoTube!</h2><p class=\"note\">Your video is waiting on the MangoTube upload page. Give it a title there and press Publish. You can close this window or keep editing.</p><div class=\"row\"><button class=\"btn\" id=\"mgk\">Keep editing</button><button class=\"btn pri\" id=\"mgc\">Close Vida</button></div>")
        def onclick_4():
            return A.closeModal()
        c.querySelector("#mgk").onclick = onclick_4
        def onclick_5():
            return window.close()
        c.querySelector("#mgc").onclick = onclick_5
        try:
            window.opener.focus()
        except Exception as e:
            # the browser decides
            pass
        return
    # Vida on its own: a click opens MangoTube, which says when it is ready
    mb = (d.blob.size / 1048576).toFixed(1)
    const c = A.modal("<h2>Ready for MangoTube</h2><p class=\"note\">Your video \"" + esc(d.name) + "\" is ready (" + esc(d.ext.toUpperCase()) + ", " + mb + " MB). MangoTube opens in a new window and the video goes there by itself. You need to be signed in to Mango (it is in private beta).</p><p class=\"note\" id=\"mgs\"></p><div class=\"row\"><button class=\"btn\" id=\"mgx\">Not now</button><button class=\"btn\" id=\"mgd\">Save it as a file instead</button><button class=\"btn pri\" id=\"mgo\">Open MangoTube and send</button></div>")
    def onclick_6():
        return A.closeModal()
    c.querySelector("#mgx").onclick = onclick_6
    def onclick_7():
        a = document.createElement("a")
        a.href = URL.createObjectURL(d.blob)
        a.download = (d.name or "video").replace(regex(r"[^\w .-]+", "g"), "") + "." + d.ext
        document.body.appendChild(a)
        a.click()
        def later():
            URL.revokeObjectURL(a.href)
            a.remove()
        setTimeout(later, 1500)
    c.querySelector("#mgd").onclick = onclick_7
    def onclick_8():
        st = c.querySelector("#mgs")
        w = window.open(MANGO + "/tube/upload?from=vida", "mango-upload")
        if not w:
            st.textContent = "The browser blocked the new window. Allow pop-ups for Vida and press the button again."
            return
        st.textContent = "Waiting for MangoTube to open..."
        def on(e):
            if e.origin != URL(MANGO).origin or e.source != w or not e.data or e.data.type != "mango-ready":
                return
            window.removeEventListener("message", on)
            clearTimeout(t)
            w.postMessage(pack(d), e.origin)
            st.textContent = "Sent! Finish on the MangoTube window."
        def later_2():
            window.removeEventListener("message", on)
            st.textContent = "MangoTube did not answer. If it asked you to sign in, sign in and press the button again."
        t = setTimeout(later_2, 45000)
        window.addEventListener("message", on)
    c.querySelector("#mgo").onclick = onclick_8
M.deliver = M.deliver or (fn_d_3)
# MangoTube asks to edit one of its videos: it arrives as a clip on the timeline
async def on_message_2(e):
    if not M.linked or e.origin != M.origin or e.source != window.opener or not e.data:
        return
    if e.data.type == "mango-video" and isinstance(e.data.file, Blob):
        try:
            f = e.data.file if isinstance(e.data.file, File) else File([e.data.file], (e.data.name or "MangoTube video") + ".webm", {"type": e.data.file.type})
            a = await A.importFile(f)
            if a:
                A.addAssetClip(a)
                A.toast("Your MangoTube video is on the timeline!")
        except Exception as x:
            A.toast("That video could not be opened")
window.addEventListener("message", on_message_2)
if M.linked:
    if window.VidaBg:
        VidaBg.paused = True
    # the dot background is hidden in the Mango look
    # tell MangoTube we are ready (it replies with the video if you chose "Edit in Vida")
    def fn_5():
        try:
            window.opener.postMessage({"type": "vida-ready", "mode": mode}, M.origin)
        except Exception as e:
            # no opener
            pass
    const hello = fn_5
    def on_load_3():
        return setTimeout(hello, 400)
    window.addEventListener("load", on_load_3)
    if document.readyState == "complete":
        setTimeout(hello, 400)
    # a small note at the top so it is clear this window sends to MangoTube
    bar = document.createElement("div")
    bar.className = "mgbar"
    bar.innerHTML = "<b>MangoTube</b><span>" + ("Pick a video from your Hub, then press Export and send to MangoTube." if mode == "pick" else ("Edit your video, then press Export and send to MangoTube." if mode == "edit" else "Make your video, then press Export and send to MangoTube.")) + "</span>" + ("<button class=\"btn\" id=\"mgh\">Open my Hub</button>" if mode == "pick" else "") + "<button class=\"btn\" id=\"mgq\" title=\"Back to MangoTube\">Back to MangoTube</button>"
    document.body.appendChild(bar)
    def onclick_9():
        try:
            window.opener.focus()
        except Exception as e:
            # the browser decides
            pass
    bar.querySelector("#mgq").onclick = onclick_9
    bh = bar.querySelector("#mgh")
    if bh:
        def onclick_10():
            if window.VidaHub:
                VidaHub.show()
        bh.onclick = onclick_10
    if mode == "pick":
        def later_3():
            if window.VidaHub:
                VidaHub.show()
        setTimeout(later_3, 700)
# in pick mode, opening a video from the Hub goes on to the export window
def on_click_2(e):
    if not (M.linked and mode == "pick"):
        return
    b = e.target.closest and e.target.closest("#hubwin .hubw-th")
    if not b:
        return
    def later_4():
        if not $("hubwin"):
            x = $("export")
            if x:
                x.click()
    setTimeout(later_4, 900)
document.addEventListener("click", on_click_2, True)
