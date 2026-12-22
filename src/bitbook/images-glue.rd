# radix: js
# OpenDB Images for the document editor (Writeout + Bitbook)! Opens the
# Radii Images picker and drops the chosen OpenDB picture (and a source line,
# if you ask for one) at your caret. Works from the ribbon (Insert > OpenDB
# Images) and from the Classic Insert menu!
def _cb6btu_1():
    js("'use strict'")
    KEY = (window.RADII_COLLAB_APP and window.RADII_COLLAB_APP.key) or ("bitbook" if (location.pathname.indexOf("bitbook") != (-1)) else "writeout")
    THEME = {"accent": "#9333ea", "accent2": "#d946ef", "glow": "rgba(147,51,234,.3)"} if (KEY == "bitbook") else {"accent": "#0284c7", "accent2": "#38bdf8", "glow": "rgba(2,132,199,.3)"}
    def editor():
        return document.getElementById("wysiwyg-canvas")
    def open():
        ed = editor()
        if (not ed) or (not window.RadiiImages):
            return
        saved = None
        try:
            const s = window.getSelection()
            if s.rangeCount and ed.contains(s.anchorNode):
                saved = s.getRangeAt(0).cloneRange()
        except Exception as e:
            pass
        def _cb6btu_2(r):
            ed.focus()
            try:
                if saved:
                    const s = window.getSelection()
                    s.removeAllRanges()
                    s.addRange(saved)
            except Exception as e:
                pass
            if (typeof(fmtInsertImageDataURL)) != "function":
                return
            fmtInsertImageDataURL(r.loaded, r.alt)
            if r.withCredit and ((typeof(fmtInsertNodeAtCaret)) == "function"):
                const c = document.createElement("span")
                c.className = "img-credit"
                c.setAttribute("contenteditable", "false")
                c.setAttribute("style", "display:block;font-size:11px;line-height:1.4;color:#64748b;margin:2px 0 8px;font-weight:500;font-style:normal")
                c.innerHTML = r.creditHtml
                fmtInsertNodeAtCaret(c)
            ed.dispatchEvent(new Event("input", {"bubbles": True}))
            try:
                if window.OfficeShell:
                    window.OfficeShell.toast("Picture added" + (" with its source line!" if r.withCredit else "!"))
            except Exception as e:
                pass
        window.RadiiImages.open(Object.assign({"title": "OpenDB Images", "onPick": _cb6btu_2}, THEME))
    window.openOnlinePictures = open
    # Classic Insert menu: "OpenDB Image..." right under "Image..."!
    img = document.querySelector("#insert-menu-popup [data-insert=\"image\"]")
    if img:
        const b = img.cloneNode(True)
        b.setAttribute("data-insert", "onlineimage")
        js(r"""b.lastChild.nodeType === 3 && (b.lastChild.nodeValue = 'OpenDB Image...');""")
        img.after(b)
    orig = window.runInsertKind
    if (typeof(orig)) == "function":
        def _cb6btu_3(kind):
            if kind == "onlineimage":
                try:
                    if (typeof(closeInsertMenu)) == "function":
                        closeInsertMenu()
                except Exception as e:
                    pass
                open()
                return
            return orig.apply(this, arguments)
        window.runInsertKind = _cb6btu_3
_cb6btu_1()
