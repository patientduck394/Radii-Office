# radix: js
# Onehub start: load the saved copy, draw the tablet, connect the Radii apps (the bridge), Phosphor and the watchers that make notifications.
async def fn_07u1():
    use strict
    OH = window.OH
    await OH.loadMirror()
    OH.start()
    def bgPause():
        if window.VidaBg:
            VidaBg.paused = OH.state.theme.wall != "pool" or not not OH.state.theme.custom
    bgPause()
    OH.on("state", bgPause)
    OH.sync.connect()
    OH.phos.start()
    OH.watchStart()
    p = URLSearchParams(location.search)
    if p.get("app"):
        def later():
            return OH.open(p.get("app"), {"file": p.get("file")})
        setTimeout(later, 300)
    if not OH.state.welcomed:
        OH.state.welcomed = True
        OH.save()
        def later_2():
            return OH.notify({"app": "system", "title": "Welcome to Onehub", "body": "All your Radii apps, documents and notifications are here.", "key": "welcome"})
        setTimeout(later_2, 1200)
    if "serviceWorker" in navigator and OH.isHub:
        try:
            navigator.serviceWorker.register("sw.js")
        except Exception as e:
            # no offline support
            pass
fn_07u1()
