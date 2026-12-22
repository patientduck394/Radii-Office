# radix: js wrap
# Amber + radii-table.js: a table sits in a text box on the slide! Double-click it to type in the cells,
# and while you do, the bar above it adds or removes rows and columns.
use strict
if not window.RadiiTable:
    return
def fn():
    def fn_table(table):
        global activeElementId, editingElementId
        saveState()
        rows = table.rows.length
        cols = table.rows[0].cells.length if table.rows[0] else 1
        id = "el-" + Date.now().toString(36) + "-" + Math.random().toString(36).slice(2, 6)
        slides[activeSlideIndex].elements.push({"id": id, "type": "text", "content": table.outerHTML, "top": 90, "left": 40, "width": Math.min(640, Math.max(220, cols * 120)), "height": Math.min(300, rows * 34 + 6), "zIndex": slides[activeSlideIndex].elements.length + 1, "fontSize": "16px", "color": "#0c4a6e", "textAlign": "left"})
        activeElementId = id
        editingElementId = None
        renderThumbnails()
        renderActiveSlide()
        if typeof(amberQueueSave) == "function":
            amberQueueSave()
        try:
            if window.OfficeShell:
                OfficeShell.sync and OfficeShell.sync()
                OfficeShell.toast("Table added! Double-click it to type in the cells!")
        except Exception as e:
            pass
    RadiiTable.open({"onInsert": fn_table})
window.amberInsertTable = fn
# the toolbar shows while a table's text box is being edited
def start():
    c = document.getElementById("slide-canvas")
    if c:
        def fn_t(t):
            return not not t.closest(".slide-element.editing")
        def fn_2():
            try:
                renderThumbnails()
            except Exception as e:
                pass
        RadiiTable.attach(c, {"editable": fn_t, "onChange": fn_2})
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", start)
else:
    start()
