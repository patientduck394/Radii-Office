# radix: js strict wrap
# ========================================================
# WRITEOUT SETTINGS — effects and restore options
# ========================================================
# Floating background spheres on/off (persists writeout_hide_ambient)!
AMBIENT_HIDE_KEY = "writeout_hide_ambient"
def ambientHidden():
    try:
        return localStorage.getItem(AMBIENT_HIDE_KEY) == "1"
    except Exception as e:
        return False
def setAmbientHidden(on):
    try:
        localStorage.setItem(AMBIENT_HIDE_KEY, "1" if on else "0")
    except Exception as e:
        pass
    try:
        if document.body:
            document.body.classList.toggle("hide-ambient", not not on)
    except Exception as e:
        pass
    if not on:
        # Re-showing with zero spheres left: ask the app to respawn them!
        try:
            var dots = document.querySelectorAll(".ambient-droplet") if document.querySelectorAll else []
            if not dots.length and window.initializeAmbientDroplets:
                window.initializeAmbientDroplets()
        except Exception as e:
            pass
def renderAmbientToggle():
    box = document.getElementById("settings-hide-ambient")
    if not box:
        return
    box.checked = ambientHidden()
# Restore-on-start is ON by default (only '0' opts out)!
RESTORE_KEY = "writeout_restore_docs"
def restoreDocs():
    try:
        return localStorage.getItem(RESTORE_KEY) != "0"
    except Exception as e:
        return True
def setRestoreDocs(on):
    try:
        localStorage.setItem(RESTORE_KEY, "1" if on else "0")
    except Exception as e:
        pass
def renderRestoreToggle():
    box = document.getElementById("settings-restore-docs")
    if not box:
        return
    box.checked = restoreDocs()
def on_domcontentloaded():
    renderAmbientToggle()
    renderRestoreToggle()
    rBox = document.getElementById("settings-restore-docs")
    if rBox and not rBox._writeoutRestoreWired:
        rBox._writeoutRestoreWired = True
        def on_change(e):
            on = not not (e.target.checked if e and e.target else rBox.checked)
            setRestoreDocs(on)
        rBox.addEventListener("change", on_change)
    box = document.getElementById("settings-hide-ambient")
    if box and not box._writeoutAmbientWired:
        box._writeoutAmbientWired = True
        def on_change_2(e):
            on = not not (e.target.checked if e and e.target else box.checked)
            setAmbientHidden(on)
        box.addEventListener("change", on_change_2)
    # Re-render every open
    sBtn = document.getElementById("settings-trigger-btn")
    if sBtn:
        def on_click():
            renderAmbientToggle()
            renderRestoreToggle()
        sBtn.addEventListener("click", on_click)
document.addEventListener("DOMContentLoaded", on_domcontentloaded)
def refresh_2():
    pass
window.WriteoutSettings = {"refresh": refresh_2, "ambientHidden": ambientHidden, "setAmbientHidden": setAmbientHidden, "restoreDocs": restoreDocs, "setRestoreDocs": setRestoreDocs}
