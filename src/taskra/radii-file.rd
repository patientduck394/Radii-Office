# radix: js wrap
# =====================================================================
# Radii File IDs! Every app can open a named file straight from the link:
# https://radii-office.com/formly/?file=k7q2mz9p4x
# With no ?file= you get the app's main file, exactly as before. With one,
# the app works on its OWN separate file (saved in this browser under that
# ID), so bookmarks, new tabs and invites can each point at a different
# document! Load this BEFORE the app's own scripts (identical copy per app)!
#
# RadiiFile.scope(/^my_doc_key/)  keys of the app's document data
# RadiiFile.id                    the current ID ('' = the main file)
# RadiiFile.suffix()              '@id' (or '') for databases and the like
# RadiiFile.link(id)              the link for an ID (default: this file)
# RadiiFile.newId()               a fresh random ID
# RadiiFile.open(id)              open an ID in a new tab (default: new file)
# =====================================================================
js("'use strict'")
if window.RadiiFile:
    return
m = regex("[?&]file=([^&#]*)", "").exec(location.search)
id = ""
try:
    id = decodeURIComponent(m[1]).replace(regex("[^A-Za-z0-9_-]", "g"), "").slice(0, 64) if m else ""
except Exception as e:
    id = ""
scopes = []
ls = window.localStorage
def mapKey(k):
    k = String(k)
    if not id:
        return k
    cfor let i = 0; i < scopes.length; i += 1:
        if scopes[i].test(k):
            return (k + "@") + id
    return k
gi = None
si = None
ri = None
touched = 0
frozen = False
def isScoped(k):
    cfor let i = 0; i < scopes.length; i += 1:
        if scopes[i].test(String(k)):
            return True
    return False
try:
    const P = Storage.prototype
    gi = P.getItem
    si = P.setItem
    ri = P.removeItem
    def _cb09ri_1(k):
        return gi.call(this, mapKey(k) if (this == ls) else k)
    P.getItem = _cb09ri_1
    def _cb09ri_2(k, v):
        if (this == ls) and isScoped(k):
            if frozen:
                return
            touched = Date.now()
        return si.call(this, mapKey(k) if (this == ls) else k, v)
    P.setItem = _cb09ri_2
    def _cb09ri_3(k):
        if (frozen and (this == ls)) and isScoped(k):
            return
        return ri.call(this, mapKey(k) if (this == ls) else k)
    P.removeItem = _cb09ri_3
except Exception as e:
    pass
# Raw access (no ?file= mapping), for the Documents library: every file's own keys, how big it is, copying and deleting it
def _cb09ri_4(k):
    return (gi or ls.getItem).call(ls, k)
rawGet = _cb09ri_4
def _cb09ri_5(k, v):
    return (si or ls.setItem).call(ls, k, v)
rawSet = _cb09ri_5
def _cb09ri_6(k):
    return (ri or ls.removeItem).call(ls, k)
rawDel = _cb09ri_6
SUF = regex("@([A-Za-z0-9_-]{1,64})$", "")
def keysOf(forId):
    out = []
    cfor let i = 0; i < ls.length; i += 1:
        const k = ls.key(i)
        if forId:
            if ((k.length > (forId.length + 1)) and (k.slice(-(forId.length + 1)) == ("@" + forId))) and isScoped(k.slice(0, -(forId.length + 1))):
                out.push(k)
        elif isScoped(k) and (not SUF.test(k)):
            out.push(k)
    return out
def idsInStorage():
    seen = {}
    cfor let i = 0; i < ls.length; i += 1:
        const k = ls.key(i)
        const m = SUF.exec(k)
        if m and isScoped(k.slice(0, -(m[1].length + 1))):
            seen[m[1]] = True
    return Object.keys(seen)
def newId():
    a = new Uint8Array(9)
    (window.crypto or window.msCrypto).getRandomValues(a)
    def _cb09ri_7(b):
        return (b % 36).toString(36)
    return [].map.call(a, _cb09ri_7).join("")
def link(forId):
    u = new URL(location.href)
    u.hash = ""
    u.search = ""
    v = id if (forId == undefined) else forId
    if v:
        u.searchParams.set("file", v)
    return u.toString()
def _cb09ri_8():
    return ("@" + id) if id else ""
def _cb09ri_9(re):
    scopes.push(re)
def _cb09ri_10(forId):
    window.open(link(forId or newId()), "_blank", "noopener")
def _cb09ri_11():
    # for the Documents library
    return touched
def _cb09ri_12(forId):
    def _cb09ri_13(n, k):
        return (n + k.length) + String(rawGet(k) or "").length
    return keysOf(forId or "").reduce(_cb09ri_13, 0)
def _cb09ri_14(fromId, toId):
    off = (fromId.length + 1) if fromId else 0
    def _cb09ri_15(k):
        rawSet(((k.slice(0, -off) if off else k) + "@") + toId, rawGet(k))
    keysOf(fromId or "").forEach(_cb09ri_15)
def _cb09ri_16(forId):
    keysOf(forId or "").forEach(rawDel)
def _cb09ri_17(forId):
    # for Version history: everything a document holds ({ key: value }, keys without the @id), and putting it back
    f = id if (forId == undefined) else forId
    off = (f.length + 1) if f else 0
    out = {}
    def _cb09ri_18(k):
        v = rawGet(k)
        if v is not null:
            out[k.slice(0, -off) if off else k] = v
    keysOf(f).forEach(_cb09ri_18)
    return out
def _cb09ri_19(data, forId):
    f = id if (forId == undefined) else forId
    sfx = ("@" + f) if f else ""
    # the open document stops saving, so the page's own save-on-close cannot undo the restore
    if f == id:
        frozen = True
    keysOf(f).forEach(rawDel)
    def _cb09ri_20(k):
        rawSet(k + sfx, data[k])
    Object.keys(data).forEach(_cb09ri_20)
window.RadiiFile = {"id": id, "suffix": _cb09ri_8, "scope": _cb09ri_9, "newId": newId, "link": link, "open": _cb09ri_10, "ids": idsInStorage, "touched": _cb09ri_11, "size": _cb09ri_12, "copy": _cb09ri_14, "remove": _cb09ri_16, "snapshot": _cb09ri_17, "restore": _cb09ri_19}
