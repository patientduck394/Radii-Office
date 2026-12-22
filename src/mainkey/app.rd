# radix: js strict
# app.js — Mainkey itself! Plain JavaScript, browsers run it as-is!
fields = [{"id": "title", "name": "Title", "type": "text"}, {"id": "status", "name": "Status", "type": "tag"}, {"id": "value", "name": "Value", "type": "number"}]
records = [{"id": 1, "title": "Project Alpha", "status": "In Progress", "value": 1200}, {"id": 2, "title": "Radii Game Asset", "status": "Completed", "value": 450}]
editingRecordId = None
currentView = "table"
sortField = None
sortDir = 1
STORAGE_KEY = "mainkey-base-v1"
def escapeHtml(s):
    return String("" if s == undefined or s is null else s).replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;").replace(regex(r'"', "g"), "&quot;").replace(regex(r"'", "g"), "&#39;")
def persist():
    try:
        if typeof(localStorage) == "undefined":
            return
        localStorage.setItem(STORAGE_KEY, JSON.stringify({"fields": fields, "records": records}))
    except Exception as e:
        pass
def restore():
    try:
        if typeof(localStorage) == "undefined":
            return
        raw = localStorage.getItem(STORAGE_KEY)
        if not raw:
            return
        doc = JSON.parse(raw)
        if doc and Array.isArray(doc.fields) and Array.isArray(doc.records):
            if doc.fields.length > 0:
                fields = doc.fields
            records = doc.records
    except Exception as e:
        pass
def setViewMode(mode):
    currentView = mode
    document.getElementById("table-view").style.display = "block" if mode == "table" else "none"
    document.getElementById("cards-view").style.display = "block" if mode == "cards" else "none"
    render()
def getFilteredSorted():
    query = document.getElementById("search-input").value.toLowerCase()
    def keep_r(r):
        def any_val(val):
            return String(val).toLowerCase().includes(query)
        return Object.values(r).some(any_val)
    filtered = records.filter(keep_r)
    if sortField:
        sortKey = sortField
        def find_f(f):
            return f.id == sortKey
        numeric = fields.find(find_f)?.type == "number"
        def compare_a(a, b):
            av = a[sortKey]
            bv = b[sortKey]
            if av == undefined:
                return 1
            if bv == undefined:
                return -1
            if numeric:
                return (Number(av) - Number(bv)) * sortDir
            return String(av).localeCompare(String(bv)) * sortDir
        filtered = [*filtered].sort(compare_a)
    return filtered
def sortBy(fieldId):
    if sortField == fieldId:
        sortDir = -1 if sortDir == 1 else 1
    else:
        sortField = fieldId
        sortDir = 1
    render()
def render():
    filtered = getFilteredSorted()
    document.getElementById("record-count").innerText = f"{filtered.length} Records"
    if currentView == "table":
        renderTable(filtered)
    else:
        renderCards(filtered)
    renderStatsBar(filtered)
    renderExistingFields()
def renderStatsBar(data):
    bar = document.getElementById("stats-bar")
    if not bar:
        return
    def keep_f(f):
        return f.type == "number"
    numericFields = fields.filter(keep_f)
    if data.length == 0:
        bar.innerText = "No records to summarize! Add one to get started!"
        return
    parts = [f"{data.length} shown"]
    def each_f(f):
        def map_r(r):
            return Number(r[f.id])
        def keep_v(v):
            return not isNaN(v)
        vals = data.map(map_r).filter(keep_v)
        if vals.length == 0:
            return
        def reduce_a(a, b):
            return a + b
        sum = vals.reduce(reduce_a, 0)
        avg = sum / vals.length
        parts.push(f"{f.name}: sum {sum} / avg {Math.round(avg * 100) / 100}")
    numericFields.forEach(each_f)
    statuses = {}
    def each_r(r):
        s = String(r.status or "General")
        statuses[s] = (statuses[s] or 0) + 1
    data.forEach(each_r)
    def compare_a_2(a, b):
        return b[1] - a[1]
    topStatus = Object.entries(statuses).sort(compare_a_2)[0]
    if topStatus:
        parts.push(f"top status: {topStatus[0]} ({topStatus[1]})")
    bar.innerText = parts.join("  •  ")
    renderStatsMedians(bar, data, numericFields)
# Per-field medians!
# Field names only ever enter via textContent, so custom names stay safe!
def renderStatsMedians(bar, data, numericFields):
    if typeof(RadiiStats) == "undefined":
        return
    def map_f(f):
        def map_r_2(r):
            return Number(r[f.id])
        def keep_v_2(v):
            return not isNaN(v)
        return {"name": f.name, "vals": data.map(map_r_2).filter(keep_v_2)}
    def keep_j(j):
        return j.vals.length > 0
    jobs = numericFields.map(map_f).filter(keep_j)
    if jobs.length == 0:
        return
    bar.innerHTML += "  •  <span id=\"stats-meds\"></span>"
    el = document.getElementById("stats-meds")
    if el:
        def map_j(j):
            return f"{j.name} {Math.round(RadiiStats.summary(j.vals).median * 100) / 100}"
        el.textContent = "medians: " + jobs.map(map_j).join(" / ")
def renderTable(data):
    headerRow = document.getElementById("table-header-row")
    tbody = document.getElementById("table-body")
    def map_f_2(f):
        arrow = (" ▲" if sortDir == 1 else " ▼") if sortField == f.id else ""
        return f"<th class=\"sortable-th\" onclick=\"sortBy('{escapeHtml(f.id)}')\" title=\"Click to sort!\">{escapeHtml(f.name)}{arrow}</th>"
    headerRow.innerHTML = fields.map(map_f_2).join("") + "<th>Actions</th>"
    if data.length == 0:
        tbody.innerHTML = f"<tr><td colspan=\"{fields.length + 1}\" style=\"text-align:center; padding:20px; color:#64748b;\">No matching records! Try a different search!</td></tr>"
        return
    def map_rec(rec):
        def map_f_3(f):
            return ("<td>" + String(escapeHtml(rec[f.id] if rec[f.id] != undefined else "")) + "</td>")
        return ("\n        <tr>\n            " + String(fields.map(map_f_3).join("")) + "\n            <td class=\"row-actions\">\n                <button onclick=\"editRecord(" + String(rec.id) + ")\" title=\"Edit!\" style=\"cursor:pointer; background:none; border:none;\">✏️</button>\n                <button onclick=\"duplicateRecord(" + String(rec.id) + ")\" title=\"Duplicate!\" style=\"cursor:pointer; background:none; border:none;\">📋</button>\n                <button onclick=\"deleteRecord(" + String(rec.id) + ")\" title=\"Delete!\" style=\"cursor:pointer; background:none; border:none;\">🗑️</button>\n            </td>\n        </tr>\n    ")
    tbody.innerHTML = data.map(map_rec).join("")
def renderCards(data):
    container = document.getElementById("cards-container")
    if data.length == 0:
        container.innerHTML = "<div style=\"padding:20px; color:#64748b;\">No matching records! Try a different search!</div>"
        return
    def map_rec_2(rec):
        def keep_f_2(f):
            return f.id != "title" and f.id != "status"
        def map_f_4(f):
            return ("\n                <div style=\"font-size:11px; color:#64748b;\">\n                    <strong>" + String(escapeHtml(f.name)) + ":</strong> " + String(escapeHtml(rec[f.id] if rec[f.id] != undefined else "")) + "\n                </div>\n            ")
        return ("\n        <div class=\"aero-card\" onclick=\"editRecord(" + String(rec.id) + ")\">\n            <span class=\"status-badge\">" + String(escapeHtml(rec.status or "General")) + "</span>\n            <div style=\"font-size:14px; font-weight:bold;\">" + String(escapeHtml(rec.title or "Untitled")) + "</div>\n            " + String(fields.filter(keep_f_2).map(map_f_4).join("")) + "\n            <div class=\"card-actions\" onclick=\"event.stopPropagation()\">\n                <button onclick=\"duplicateRecord(" + String(rec.id) + ")\" title=\"Duplicate!\">📋 Duplicate</button>\n                <button onclick=\"deleteRecord(" + String(rec.id) + ")\" title=\"Delete!\">🗑️ Delete</button>\n            </div>\n        </div>\n    ")
    container.innerHTML = data.map(map_rec_2).join("")
def openRecordModal(rec=None):
    editingRecordId = rec.id if rec else None
    document.getElementById("modal-title-text").innerText = "Edit Record" if rec else "Add Record"
    form = document.getElementById("record-form-fields")
    def map_f_5(f):
        return ("\n        <div class=\"control-group\">\n            <label>" + String(escapeHtml(f.name)) + "</label>\n            <input type=\"" + String("number" if f.type == "number" else "text") + "\" id=\"field-input-" + String(escapeHtml(f.id)) + "\" value=\"" + String(escapeHtml(rec[f.id] if rec and rec[f.id] != undefined else "")) + "\">\n        </div>\n    ")
    form.innerHTML = fields.map(map_f_5).join("")
    document.getElementById("record-modal").style.display = "flex"
def closeRecordModal():
    document.getElementById("record-modal").style.display = "none"
def saveRecord():
    def find_r(r):
        return r.id == editingRecordId
    rec = records.find(find_r) if editingRecordId else {"id": Date.now()}
    def each_f_2(f):
        val = document.getElementById(f"field-input-{f.id}").value
        rec[f.id] = Number(val) if f.type == "number" else val
    fields.forEach(each_f_2)
    if not editingRecordId:
        records.push(rec)
    closeRecordModal()
    persist()
    render()
def editRecord(id):
    def find_r_2(r):
        return r.id == id
    rec = records.find(find_r_2)
    if rec:
        openRecordModal(rec)
def duplicateRecord(id):
    def find_r_3(r):
        return r.id == id
    rec = records.find(find_r_3)
    if not rec:
        return
    copy = {**rec, "id": Date.now()}
    if copy.title:
        copy.title = f"{copy.title} (copy)"
    records.push(copy)
    persist()
    render()
def deleteRecord(id):
    def keep_r_2(r):
        return r.id != id
    records = records.filter(keep_r_2)
    persist()
    render()
def openFieldModal():
    renderExistingFields()
    document.getElementById("field-modal").style.display = "flex"
def closeFieldModal():
    document.getElementById("field-modal").style.display = "none"
def renderExistingFields():
    box = document.getElementById("existing-fields")
    if not box:
        return
    def map_f_6(f):
        return f"\n        <div class=\"field-row\">\n            <span>{escapeHtml(f.name)} <small>({escapeHtml(f.type)})</small></span>\n            <button onclick=\"deleteField('{escapeHtml(f.id)}')\" title=\"Delete field!\">🗑️</button>\n        </div>\n    "
    box.innerHTML = fields.map(map_f_6).join("")
def createField():
    name = document.getElementById("new-field-name").value.trim()
    type = document.getElementById("new-field-type").value
    if not name:
        return
    id = name.toLowerCase().replace(regex(r"\s+", "g"), "_").replace(regex(r"[^a-z0-9_]", "g"), "")
    if not id:
        return
    suffix = 2
    base = id
    def any_f(f):
        return f.id == id
    while fields.some(any_f):
        id = f"{base}_{(suffix++)}"
    fields.push({"id": id, "name": name, "type": type})
    document.getElementById("new-field-name").value = ""
    persist()
    closeFieldModal()
    render()
def deleteField(id):
    if fields.length <= 1:
        alert("Keep at least one field!")
        return
    def keep_f_3(f):
        return f.id != id
    fields = fields.filter(keep_f_3)
    def each_r_2(r):
        del r[id]
    records.forEach(each_r_2)
    if sortField == id:
        sortField = None
    persist()
    render()
def clearDatabase():
    if not confirm("Clear all records? Fields are kept!"):
        return
    records = []
    persist()
    render()
def resetDemo():
    try:
        if typeof(localStorage) != "undefined":
            localStorage.removeItem(STORAGE_KEY)
    except Exception as e:
        pass
    location.reload()
def csvCell(v):
    s = String("" if v == undefined or v is null else v)
    return ("\"" + String(s.replace(regex(r'"', "g"), "\"\"")) + "\"") if regex(r'[",\n]', "").test(s) else s
def exportCSV():
    def map_f_7(f):
        return csvCell(f.name)
    header = fields.map(map_f_7).join(",")
    def map_rec_3(rec):
        def map_f_8(f):
            return csvCell(rec[f.id])
        return fields.map(map_f_8).join(",")
    lines = records.map(map_rec_3)
    downloadFile(Blob([[header, *lines].join("\n")], {"type": "text/csv"}), "database.csv")
def exportKB():
    kbStr = jsyaml.dump({"app": "Radii Base", "version": "1.0", "fields": fields, "records": records})
    downloadFile(Blob([kbStr], {"type": "text/yaml"}), "database.kb")
def importKB(evt):
    file = evt.target.files[0]
    if not file:
        return
    reader = FileReader()
    def onload_2(e):
        doc = jsyaml.load(e.target.result)
        if doc and doc.records and doc.fields:
            fields = doc.fields
            records = doc.records
            sortField = None
            persist()
            render()
    reader.onload = onload_2
    reader.readAsText(file)
def downloadFile(blob, filename):
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = filename
    a.click()
# ---------- Website Kit: ship the database to any site! ----------
LIBRARY_URL = "live/mainkey-live.js"
def openKitModal():
    setKitStatus("")
    document.getElementById("kit-modal").style.display = "flex"
def closeKitModal():
    document.getElementById("kit-modal").style.display = "none"
def setKitStatus(msg):
    el = document.getElementById("kit-status")
    if el:
        el.textContent = msg
def fetchLibrary():
    def then_res(res):
        if not res.ok:
            raise Error(f"HTTP {res.status}")
        return res.text()
    return fetch(LIBRARY_URL, {"cache": "no-cache"}).then(then_res)
def downloadLibrary():
    def then_code(code):
        downloadFile(Blob([code], {"type": "text/javascript"}), "mainkey-live.js")
    def on_error():
        return setKitStatus("Could not load the library! Check your connection and try again!")
    fetchLibrary().then(then_code).catch(on_error)
# One self-contained page: library + data inline, so it even works from file://!
def buildLivePage(code):
    data = JSON.stringify({"app": "Radii Base", "version": "1.0", "fields": fields, "records": records}).replace(regex(r"<", "g"), "\\u003c")
    lib = code.replace(regex(r"<\/script", "gi"), "<\\/script")
    return f"<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"UTF-8\">\n<meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n<title>Database</title>\n<style>body{{margin:0;padding:24px 16px;background:#f5f3ff;font-family:system-ui,sans-serif}}main{{max-width:960px;margin:0 auto}}</style>\n</head>\n<body>\n<main>\n<div data-mainkey=\"#mainkey-data\" data-mainkey-key=\"database-html\" data-mainkey-title=\"Database\"></div>\n</main>\n<script type=\"application/json\" id=\"mainkey-data\">{data}</script>\n<script>\n{lib}\n</script>\n</body>\n</html>\n"
def downloadLivePage():
    def then_code_2(code):
        downloadFile(Blob([buildLivePage(code)], {"type": "text/html"}), "database.html")
    def on_error_2():
        return setKitStatus("Could not load the library! Check your connection and try again!")
    fetchLibrary().then(then_code_2).catch(on_error_2)
def copyKitSnippet():
    text = document.getElementById("kit-snippet").textContent or ""
    def done():
        return setKitStatus("Copied!")
    def fail():
        return setKitStatus("Select the snippet and copy it by hand!")
    try:
        navigator.clipboard.writeText(text).then(done, fail)
    except Exception as e:
        fail()
restore()
render()
# Export pure helpers for build-time testing in Node!
if typeof(module) != "undefined" and module.exports:
    module.exports = {"escapeHtml": escapeHtml, "csvCell": csvCell, "getFilteredSorted": getFilteredSorted, "sortBy": sortBy, "duplicateRecord": duplicateRecord, "deleteField": deleteField, "createField": createField, "buildLivePage": buildLivePage}
if typeof(globalThis) != "undefined":
    Object.assign(globalThis, {"setViewMode": setViewMode, "render": render, "renderTable": renderTable, "renderCards": renderCards, "openRecordModal": openRecordModal, "closeRecordModal": closeRecordModal, "saveRecord": saveRecord, "editRecord": editRecord, "duplicateRecord": duplicateRecord, "deleteRecord": deleteRecord, "openFieldModal": openFieldModal, "closeFieldModal": closeFieldModal, "createField": createField, "deleteField": deleteField, "clearDatabase": clearDatabase, "resetDemo": resetDemo, "exportCSV": exportCSV, "exportKB": exportKB, "importKB": importKB, "sortBy": sortBy, "openKitModal": openKitModal, "closeKitModal": closeKitModal, "downloadLibrary": downloadLibrary, "downloadLivePage": downloadLivePage, "copyKitSnippet": copyKitSnippet})
