# radix: js wrap
# ========================================================
# WRITEOUT SETTINGS — effects and restore options
# ========================================================
js("'use strict'")
# Floating background spheres on/off (persists bitbook_hide_ambient)!
AMBIENT_HIDE_KEY = "bitbook_hide_ambient"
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
            document.body.classList.toggle("hide-ambient", not (not on))
    except Exception as e:
        pass
    if not on:
        # Re-showing with zero spheres left: ask the app to respawn them!
        try:
            var dots = document.querySelectorAll(".ambient-droplet") if document.querySelectorAll else []
            if (not dots.length) and window.initializeAmbientDroplets:
                window.initializeAmbientDroplets()
        except Exception as e:
            pass
def renderAmbientToggle():
    box = document.getElementById("settings-hide-ambient")
    if not box:
        return
    box.checked = ambientHidden()
# Restore-on-start is ON by default (only '0' opts out)!
RESTORE_KEY = "bitbook_restore_notes"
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
# Note-info saving is ON by default (only '0' opts out)!
SAVE_INFO_KEY = "bitbook_save_note_info"
def saveNoteInfo():
    try:
        return localStorage.getItem(SAVE_INFO_KEY) != "0"
    except Exception as e:
        return True
def setSaveNoteInfo(on):
    try:
        localStorage.setItem(SAVE_INFO_KEY, "1" if on else "0")
    except Exception as e:
        pass
def renderSaveInfoToggle():
    box = document.getElementById("settings-save-note-info")
    if not box:
        return
    box.checked = saveNoteInfo()
# Info updates on file load are ON by default (only '0' opts out)!
LOAD_INFO_KEY = "bitbook_load_note_info"
def loadNoteInfo():
    try:
        return localStorage.getItem(LOAD_INFO_KEY) != "0"
    except Exception as e:
        return True
def setLoadNoteInfo(on):
    try:
        localStorage.setItem(LOAD_INFO_KEY, "1" if on else "0")
    except Exception as e:
        pass
def renderLoadInfoToggle():
    box = document.getElementById("settings-load-note-info")
    if not box:
        return
    box.checked = loadNoteInfo()
# Clearing info on refresh is OFF by default (only '1' opts in)!
CLEAR_INFO_KEY = "bitbook_clear_note_info"
def clearNoteInfo():
    try:
        return localStorage.getItem(CLEAR_INFO_KEY) == "1"
    except Exception as e:
        return False
def setClearNoteInfo(on):
    try:
        localStorage.setItem(CLEAR_INFO_KEY, "1" if on else "0")
    except Exception as e:
        pass
# Favorites sync between Find Styles and the Gallery: both ON by default (only '0' opts out)!
FAV_SEND_KEY = "bitbook_fav_send"
FAV_RECEIVE_KEY = "bitbook_fav_receive"
def favSync(key):
    try:
        return localStorage.getItem(key) != "0"
    except Exception as e:
        return True
def setFavSync(key, on):
    try:
        localStorage.setItem(key, "1" if on else "0")
    except Exception as e:
        pass
    # Turning Receive on brings in the Gallery stars you already have!
    if (on and (key == FAV_RECEIVE_KEY)) and ((typeof(window.csfOnFavSettings)) == "function"):
        try:
            window.csfOnFavSettings()
        except Exception as e:
            pass
def renderFavToggles():
    send = document.getElementById("settings-fav-send")
    if send:
        send.checked = favSync(FAV_SEND_KEY)
    recv = document.getElementById("settings-fav-receive")
    if recv:
        recv.checked = favSync(FAV_RECEIVE_KEY)
def renderClearInfoToggle():
    box = document.getElementById("settings-clear-note-info")
    if not box:
        return
    box.checked = clearNoteInfo()
# Frutiger Aero UI mode: restyles the app's controls like a Gallery style!
AERO_UI_KEY = "bitbook_aero_ui"
AERO_UI_MODES = [{"id": "", "name": "Off", "preview": ""}, {"id": "toolbar", "name": "Toolbar Gel", "preview": "us-chip us-fatoolbar us-fatoolbar-1"}]
def aeroUiMode():
    v = ""
    try:
        v = localStorage.getItem(AERO_UI_KEY) or ""
    except Exception as e:
        pass
    def _cbsigg_1(m):
        return m.id == v
    return v if AERO_UI_MODES.some(_cbsigg_1) else ""
def applyAeroUi(mode):
    b = document.body
    if not b:
        return
    def _cbsigg_2(id):
        b.classList.remove("aero-ui-" + id)
    ["chrome", "liquid", "pocket", "toolbar"].forEach(_cbsigg_2)
    b.classList.toggle("aero-ui", not (not mode))
    if mode:
        b.classList.add("aero-ui-" + mode)
    # Follow Bitbook's own UI color (the theme-color), so the skin matches the app!
    try:
        var tc = document.querySelector("meta[name=\"theme-color\"]")
        var c = tc and tc.getAttribute("content")
        if mode and c:
            b.style.setProperty("--aui", c)
        else:
            b.style.removeProperty("--aui")
    except Exception as e:
        pass
def setAeroUi(mode):
    try:
        localStorage.setItem(AERO_UI_KEY, mode or "")
    except Exception as e:
        pass
    applyAeroUi(mode)
    renderAeroUi()
def renderAeroUi():
    box = document.getElementById("settings-aero-ui")
    if not box:
        return
    cur = aeroUiMode()
    box.innerHTML = ""
    def _cbsigg_3(m):
        btn = document.createElement("button")
        btn.type = "button"
        btn.className = "settings-aero-opt" + (" active" if (m.id == cur) else "")
        btn.setAttribute("role", "radio")
        btn.setAttribute("aria-checked", "true" if (m.id == cur) else "false")
        btn.setAttribute("data-aero-ui", m.id)
        chip = document.createElement("span")
        chip.className = m.preview or "settings-aero-off"
        chip.textContent = "Aa" if m.id else "—"
        nm = document.createElement("span")
        nm.className = "settings-aero-name"
        nm.textContent = m.name
        btn.appendChild(chip)
        btn.appendChild(nm)
        def _cbsigg_4():
            setAeroUi(m.id)
        btn.addEventListener("click", _cbsigg_4)
        box.appendChild(btn)
    AERO_UI_MODES.forEach(_cbsigg_3)
# Apply right away (this script loads at the end of <body>), so there's no flash!
applyAeroUi(aeroUiMode())
def _cbsigg_5():
    renderAeroUi()
    renderAmbientToggle()
    renderRestoreToggle()
    renderSaveInfoToggle()
    renderLoadInfoToggle()
    renderClearInfoToggle()
    renderFavToggles()
    def _cbsigg_6(pair):
        fBox = document.getElementById(pair[0])
        if (not fBox) or fBox._bitbookFavWired:
            return
        fBox._bitbookFavWired = True
        def _cbsigg_7(e):
            setFavSync(pair[1], not (not (e.target.checked if (e and e.target) else fBox.checked)))
        fBox.addEventListener("change", _cbsigg_7)
    [["settings-fav-send", FAV_SEND_KEY], ["settings-fav-receive", FAV_RECEIVE_KEY]].forEach(_cbsigg_6)
    rBox = document.getElementById("settings-restore-docs")
    if rBox and (not rBox._writeoutRestoreWired):
        rBox._writeoutRestoreWired = True
        def _cbsigg_8(e):
            on = not (not (e.target.checked if (e and e.target) else rBox.checked))
            setRestoreDocs(on)
        rBox.addEventListener("change", _cbsigg_8)
    iBox = document.getElementById("settings-save-note-info")
    if iBox and (not iBox._bitbookInfoWired):
        iBox._bitbookInfoWired = True
        def _cbsigg_9(e):
            on = not (not (e.target.checked if (e and e.target) else iBox.checked))
            setSaveNoteInfo(on)
        iBox.addEventListener("change", _cbsigg_9)
    lBox = document.getElementById("settings-load-note-info")
    if lBox and (not lBox._bitbookLoadWired):
        lBox._bitbookLoadWired = True
        def _cbsigg_10(e):
            on = not (not (e.target.checked if (e and e.target) else lBox.checked))
            setLoadNoteInfo(on)
        lBox.addEventListener("change", _cbsigg_10)
    cBox = document.getElementById("settings-clear-note-info")
    if cBox and (not cBox._bitbookClearWired):
        cBox._bitbookClearWired = True
        def _cbsigg_11(e):
            on = not (not (e.target.checked if (e and e.target) else cBox.checked))
            setClearNoteInfo(on)
        cBox.addEventListener("change", _cbsigg_11)
    box = document.getElementById("settings-hide-ambient")
    if box and (not box._writeoutAmbientWired):
        box._writeoutAmbientWired = True
        def _cbsigg_12(e):
            on = not (not (e.target.checked if (e and e.target) else box.checked))
            setAmbientHidden(on)
        box.addEventListener("change", _cbsigg_12)
    # Re-render every open
    sBtn = document.getElementById("settings-trigger-btn")
    if sBtn:
        def _cbsigg_13():
            renderAeroUi()
            renderAmbientToggle()
            renderRestoreToggle()
            renderSaveInfoToggle()
            renderLoadInfoToggle()
            renderClearInfoToggle()
            renderFavToggles()
        sBtn.addEventListener("click", _cbsigg_13)
document.addEventListener("DOMContentLoaded", _cbsigg_5)
def _cbsigg_14():
    pass
window.WriteoutSettings = {"refresh": _cbsigg_14, "aeroUiMode": aeroUiMode, "setAeroUi": setAeroUi, "ambientHidden": ambientHidden, "setAmbientHidden": setAmbientHidden, "restoreDocs": restoreDocs, "setRestoreDocs": setRestoreDocs, "saveNoteInfo": saveNoteInfo, "setSaveNoteInfo": setSaveNoteInfo, "loadNoteInfo": loadNoteInfo, "setLoadNoteInfo": setLoadNoteInfo, "clearNoteInfo": clearNoteInfo, "setClearNoteInfo": setClearNoteInfo}
