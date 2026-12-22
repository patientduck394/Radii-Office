# radix: js
# engines/mainkey.js — the build-time database engine! Plain JavaScript, Node runs it as-is!
# Substring filter, sort, numeric aggregation, search index and histograms!
# Deterministic lowercase text: id, then title, status, value!
export def rowText(rec):
    def map_v(v):
        return String(v)
    return [rec.id ?? "", rec.title ?? "", rec.status ?? "", rec.value ?? ""].map(map_v).join(" ").toLowerCase()
export def filterRecords(records, query):
    q = String(query).trim().toLowerCase()
    if not q:
        return [*records]
    def keep_r(r):
        return rowText(r).includes(q)
    return records.filter(keep_r)
export def sortRecords(records, field):
    def compare_a(a, b):
        x = String(a[field] ?? "")
        y = String(b[field] ?? "")
        return -1 if x < y else (1 if x > y else 0)
    return [*records].sort(compare_a)
export def aggregateNumeric(records, field):
    vals = []
    for r in records:
        raw = r[field]
        v = NaN if raw == undefined or raw is null or raw == "" else Number(raw)
        if not isNaN(v):
            vals.push(v)
    if vals.length == 0:
        return {"count": 0, "sum": 0, "avg": 0, "min": 0, "max": 0}
    def reduce_a(a, b):
        return a + b
    sum = vals.reduce(reduce_a, 0)
    return {"count": vals.length, "sum": sum, "avg": sum / vals.length, "min": Math.min(*vals), "max": Math.max(*vals)}
export def buildIndex(records, fields):
    def map_f(f):
        return f.id
    fieldIds = fields.map(map_f)
    def map_r(r, i):
        return {"id": r.id ?? i + 1, "text": rowText(r)}
    searchIndex = records.map(map_r)
    histograms = {}
    for f in fields:
        counts = {}
        for r in records:
            key = String(r[f.id] ?? "")
            counts[key] = (counts[key] or 0) + 1
        histograms[f.id] = counts
    return {"app": "Radii Base", "version": "1.0", "record_count": records.length, "field_ids": fieldIds, "search_index": searchIndex, "histograms": histograms, "value_stats": aggregateNumeric(records, "value")}
