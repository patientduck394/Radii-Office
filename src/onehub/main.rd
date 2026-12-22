# radix: js
# Onehub start: load the saved copy, draw the tablet, connect the Radii apps (the bridge), Phosphor and the watchers that make notifications.
async def _cb07u1_1():
    js("'use strict'")
    OH = window.OH
    await OH.loadMirror()
    OH.start()
    @arrow
    def _cb07u1_2():
        if window.VidaBg:
            VidaBg.paused = (OH.state.theme.wall != "pool") or (not (not OH.state.theme.custom))
    bgPause = _cb07u1_2
    bgPause()
    OH.on("state", bgPause)
    OH.sync.connect()
    OH.phos.start()
    OH.watchStart()
    p = new URLSearchParams(location.search)
    if p.get("app"):
        setTimeout(lambda: OH.open(p.get("app"), {"file": p.get("file")}), 300)
    if not OH.state.welcomed:
        OH.state.welcomed = True
        OH.save()
        setTimeout(lambda: OH.notify({"app": "system", "title": "Welcome to Onehub", "body": "All your Radii apps, documents and notifications are here.", "key": "welcome"}), 1200)
    if ("serviceWorker" in navigator) and OH.isHub:
        try:
            navigator.serviceWorker.register("sw.js")
        except Exception as e:
            # no offline support
            pass
_cb07u1_1()
