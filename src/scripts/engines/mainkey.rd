# radix: js
# engines/mainkey.js — the build-time database engine! Plain JavaScript, Node runs it as-is!
# Substring filter, sort, numeric aggregation, search index and histograms!
# Deterministic lowercase text: id, then title, status, value!
export def rowText(rec):
    return [rec.id ?? "", rec.title ?? "", rec.status ?? "", rec.value ?? ""].map(lambda v: String(v)).join(" ").toLowerCase()
export def filterRecords(records, query):
    q = String(query).trim().toLowerCase()
    if not q:
        return [*records]
    return records.filter(lambda r: rowText(r).includes(q))
export def sortRecords(records, field):
    @arrow
    def _cb61tt_1(a, b):
        x = String(a[field] ?? "")
        y = String(b[field] ?? "")
        return (-1) if (x < y) else (1 if (x > y) else 0)
    return [*records].sort(_cb61tt_1)
export def aggregateNumeric(records, field):
    vals = []
    for r in records:
        const raw = r[field]
        const v = NaN if (((raw == undefined) or (raw is null)) or (raw == "")) else Number(raw)
        if not isNaN(v):
            vals.push(v)
    if vals.length == 0:
        return {"count": 0, "sum": 0, "avg": 0, "min": 0, "max": 0}
    sum = vals.reduce(lambda a, b: a + b, 0)
    return {"count": vals.length, "sum": sum, "avg": sum / vals.length, "min": Math.min(*vals), "max": Math.max(*vals)}
export def buildIndex(records, fields):
    fieldIds = fields.map(lambda f: f.id)
    searchIndex = records.map(lambda r, i: {"id": r.id ?? (i + 1), "text": rowText(r)})
    histograms = {}
    for f in fields:
        const counts = {}
        for r in records:
            const key = String(r[f.id] ?? "")
            counts[key] = (counts[key] or 0) + 1
        histograms[f.id] = counts
    return {"app": "Radii Base", "version": "1.0", "record_count": records.length, "field_ids": fieldIds, "search_index": searchIndex, "histograms": histograms, "value_stats": aggregateNumeric(records, "value")}
