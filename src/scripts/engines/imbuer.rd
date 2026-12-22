# radix: js
# engines/imbuer.js — the build-time spreadsheet engine! Plain JavaScript, Node runs it as-is!
# SUM, AVG, MIN, MAX, COUNT over ranges PLUS arithmetic: cell refs,
# +-*/ parentheses and unary minus (e.g. =A1*2, =(A1+A2)/2, =SUM(A1:A3)*2)!
export def colToIndex(col):
    # 0-based!
    idx = 0
    for ch in String(col).toUpperCase():
        idx = idx * 26 + (ch.charCodeAt(0) - 65 + 1)
    return idx - 1
export def indexToCol(idx):
    name = ""
    c = idx
    while c >= 0:
        name = String.fromCharCode(c % 26 + 65) + name
        c = Math.floor(c / 26) - 1
    return name
export def parseCellRef(ref):
    m = regex(r"^([A-Za-z]+)(\d+)$", "").exec(String(ref).trim())
    if not m:
        return None
    return {"col": colToIndex(m[1]), "row": parseInt(m[2], 10)}
export def cellId(col, row):
    return indexToCol(col) + String(row)
def numOrNull(v):
    n = parseFloat(String(v).trim())
    return None if isNaN(n) else n
export def getRangeValues(data, startRef, endRef):
    s = parseCellRef(startRef)
    e = parseCellRef(endRef)
    if not s or not e:
        return []
    vals = []
    cfor let r = Math.min(s.row, e.row); r <= Math.max(s.row, e.row); r += 1:
        cfor let c = Math.min(s.col, e.col); c <= Math.max(s.col, e.col); c += 1:
            # Missing cells count as 0!
            raw = "0" if data[cellId(c, r)] == undefined else data[cellId(c, r)]
            if String(raw).startsWith("="):
                continue
            # unresolved formula: skip!
            n = numOrNull(raw)
            if n is not null:
                vals.push(n)
    return vals
FNAMES = Set(["SUM", "AVG", "MIN", "MAX", "COUNT"])
class ArithParser:
    def constructor(text):
        this.text = text
        this.pos = 0
        this.refs = []
    def skipWs():
        while this.pos < this.text.length and regex(r"\s", "").test(this.text[this.pos]):
            this.pos += 1
    def parse():
        n = this.parseExpr()
        if not n:
            return None
        this.skipWs()
        return n if this.pos == this.text.length else None
    def parseExpr():
        l = this.parseTerm()
        if not l:
            return None
        cfor ; ; :
            this.skipWs()
            c = this.text[this.pos]
            if c != "+" and c != "-":
                return l
            this.pos += 1
            r = this.parseTerm()
            if not r:
                return None
            l = {"kind": "add", "l": l, "r": r} if c == "+" else {"kind": "sub", "l": l, "r": r}
    def parseTerm():
        l = this.parseFactor()
        if not l:
            return None
        cfor ; ; :
            this.skipWs()
            c = this.text[this.pos]
            if c != "*" and c != "/":
                return l
            this.pos += 1
            r = this.parseFactor()
            if not r:
                return None
            l = {"kind": "mul", "l": l, "r": r} if c == "*" else {"kind": "div", "l": l, "r": r}
    def parseFactor():
        this.skipWs()
        if this.pos >= this.text.length:
            return None
        c = this.text[this.pos]
        if c == "(":
            this.pos += 1
            n = this.parseExpr()
            if not n:
                return None
            this.skipWs()
            if this.text[this.pos] != ")":
                return None
            this.pos += 1
            return n
        if c == "-":
            this.pos += 1
            v = this.parseFactor()
            return {"kind": "neg", "v": v} if v else None
        num = regex(r"^[0-9]+(\.[0-9]+)?", "").exec(this.text.slice(this.pos))
        if num:
            this.pos += num[0].length
            return {"kind": "num", "value": parseFloat(num[0])}
        word = regex(r"^[A-Za-z]+", "").exec(this.text.slice(this.pos))
        if word:
            name = word[0].toUpperCase()
            j = this.pos + word[0].length
            while j < this.text.length and regex(r"\s", "").test(this.text[j]):
                j += 1
            if this.text[j] == "(":
                if not FNAMES.has(name):
                    return None
                this.pos = j + 1
                start = this.parseRef()
                if not start:
                    return None
                this.skipWs()
                if this.text[this.pos] != ":":
                    return None
                this.pos += 1
                end = this.parseRef()
                if not end:
                    return None
                this.skipWs()
                if this.text[this.pos] != ")":
                    return None
                this.pos += 1
                this.refs.push(*rangeCells(start, end))
                return {"kind": "call", "fn": name, "start": start, "end": end}
            ref = regex(r"^([A-Za-z]+\d+)", "").exec(this.text.slice(this.pos))
            if ref and parseCellRef(ref[1]):
                this.pos += ref[1].length
                this.refs.push(ref[1].toUpperCase())
                return {"kind": "ref", "cell": ref[1].toUpperCase()}
            return None
        return None
    def parseRef():
        this.skipWs()
        ref = regex(r"^([A-Za-z]+\d+)", "").exec(this.text.slice(this.pos))
        if not ref or not parseCellRef(ref[1]):
            return None
        this.pos += ref[1].length
        return ref[1].toUpperCase()
def rangeCells(startRef, endRef):
    s = parseCellRef(startRef)
    e = parseCellRef(endRef)
    if not s or not e:
        return []
    out = []
    cfor let r = Math.min(s.row, e.row); r <= Math.max(s.row, e.row); r += 1:
        cfor let c = Math.min(s.col, e.col); c <= Math.max(s.col, e.col); c += 1:
            out.push(cellId(c, r))
    return out
def parseArithmetic(inner):
    parser = ArithParser(inner.toUpperCase())
    node = parser.parse()
    if not node:
        return None
    return {"node": node, "refs": parser.refs}
def refValue(cell, data):
    raw = data[cell]
    if raw == undefined:
        return 0
    # missing counts as 0!
    if typeof(raw) == "number":
        return 0 if isNaN(raw) else raw
    s = String(raw).trim()
    if s.startsWith("="):
        return 0
    # unresolved formula counts as 0!
    n = parseFloat(s)
    return 0 if isNaN(n) else n
def evalNode(node, data):
    switch node.kind:
        case "num":
            return node.value
        case "ref":
            return refValue(node.cell, data)
        case "neg":
            return -evalNode(node.v, data)
        case "add":
            return evalNode(node.l, data) + evalNode(node.r, data)
        case "sub":
            return evalNode(node.l, data) - evalNode(node.r, data)
        case "mul":
            return evalNode(node.l, data) * evalNode(node.r, data)
        case "div":
            return evalNode(node.l, data) / evalNode(node.r, data)
        case "call":
            block:
                vals = getRangeValues(data, node.start, node.end)
                if node.fn == "SUM":
                    def reduce_a(a, b):
                        return a + b
                    return vals.reduce(reduce_a, 0)
                if node.fn == "COUNT":
                    return vals.length
                if node.fn == "MIN":
                    return 0 if vals.length == 0 else Math.min(*vals)
                if node.fn == "MAX":
                    return 0 if vals.length == 0 else Math.max(*vals)
                def reduce_a_2(a, b):
                    return a + b
                return 0 if vals.length == 0 else vals.reduce(reduce_a_2, 0) / vals.length
export def computeFormula(formula, data):
    s = String(formula)
    if not s.startsWith("="):
        return formula
    parsed = parseArithmetic(s.slice(1).trim())
    if not parsed:
        return "ERROR"
    result = evalNode(parsed.node, data or {})
    return result if isFinite(result) else "ERROR"
export def formulaDeps(formula):
    s = String(formula)
    if not s.startsWith("="):
        return []
    parsed = parseArithmetic(s.slice(1).trim())
    return parsed.refs if parsed else []
export def evaluateSheet(data):
    result = {}
    pending = {}
    for k in Object.keys(data or {}):
        if String(data[k]).startsWith("="):
            pending[k] = data[k]
        else:
            result[k] = data[k]
    maxIters = Object.keys(pending).length + 1
    for i in range(maxIters):
        if Object.keys(pending).length == 0:
            break
        progressed = False
        for k in Object.keys(pending):
            def any_d(d):
                return pending[d] != undefined
            if formulaDeps(pending[k]).some(any_d):
                continue
            view = {}
            for rk in Object.keys(result):
                view[rk] = String(result[rk])
            result[k] = computeFormula(pending[k], view)
            del pending[k]
            progressed = True
        if not progressed:
            for k in Object.keys(pending):
                result[k] = "ERROR:CYCLE"
            break
    return result
export def columnStats(values):
    if not values or values.length == 0:
        return {"count": 0, "sum": 0, "mean": 0, "min": 0, "max": 0}
    def reduce_a_3(a, b):
        return a + b
    sum = values.reduce(reduce_a_3, 0)
    return {"count": values.length, "sum": sum, "mean": sum / values.length, "min": Math.min(*values), "max": Math.max(*values)}
