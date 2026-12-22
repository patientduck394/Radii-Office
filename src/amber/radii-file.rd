# radix: js strict wrap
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
if window.RadiiFile:
    return
m = regex(r"[?&]file=([^&#]*)", "").exec(location.search)
id = ""
try:
    id = decodeURIComponent(m[1]).replace(regex(r"[^A-Za-z0-9_-]", "g"), "").slice(0, 64) if m else ""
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
            return k + "@" + id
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
    P = Storage.prototype
    gi = P.getItem
    si = P.setItem
    ri = P.removeItem
    def get_item(k):
        return gi.call(this, mapKey(k) if this == ls else k)
    P.getItem = get_item
    def set_item(k, v):
        if this == ls and isScoped(k):
            if frozen:
                return
            touched = Date.now()
        return si.call(this, mapKey(k) if this == ls else k, v)
    P.setItem = set_item
    def remove_item(k):
        if frozen and this == ls and isScoped(k):
            return
        return ri.call(this, mapKey(k) if this == ls else k)
    P.removeItem = remove_item
except Exception as e:
    pass
# Raw access (no ?file= mapping), for the Documents library: every file's own keys, how big it is, copying and deleting it
def rawGet(k):
    return (gi or ls.getItem).call(ls, k)
def rawSet(k, v):
    return (si or ls.setItem).call(ls, k, v)
def rawDel(k):
    return (ri or ls.removeItem).call(ls, k)
SUF = regex(r"@([A-Za-z0-9_-]{1,64})$", "")
def keysOf(forId):
    out = []
    cfor let i = 0; i < ls.length; i += 1:
        k = ls.key(i)
        if forId:
            if k.length > forId.length + 1 and k.slice(-(forId.length + 1)) == "@" + forId and isScoped(k.slice(0, -(forId.length + 1))):
                out.push(k)
        elif isScoped(k) and not SUF.test(k):
            out.push(k)
    return out
def idsInStorage():
    seen = {}
    cfor let i = 0; i < ls.length; i += 1:
        k = ls.key(i)
        const m = SUF.exec(k)
        if m and isScoped(k.slice(0, -(m[1].length + 1))):
            seen[m[1]] = True
    return Object.keys(seen)
def newId():
    a = Uint8Array(9)
    (window.crypto or window.msCrypto).getRandomValues(a)
    def call_fn_b(b):
        return (b % 36).toString(36)
    return [].map.call(a, call_fn_b).join("")
def link(forId):
    u = URL(location.href)
    u.hash = ""
    u.search = ""
    v = id if forId == undefined else forId
    if v:
        u.searchParams.set("file", v)
    return u.toString()
def suffix_2():
    return "@" + id if id else ""
def scope_2(re):
    scopes.push(re)
def open_2(forId):
    window.open(link(forId or newId()), "_blank", "noopener")
def touched_2():
    # for the Documents library
    return touched
def size_2(forId):
    def reduce_n(n, k):
        return n + k.length + String(rawGet(k) or "").length
    return keysOf(forId or "").reduce(reduce_n, 0)
def copy_2(fromId, toId):
    off = fromId.length + 1 if fromId else 0
    def each_k(k):
        rawSet((k.slice(0, -off) if off else k) + "@" + toId, rawGet(k))
    keysOf(fromId or "").forEach(each_k)
def remove_2(forId):
    keysOf(forId or "").forEach(rawDel)
def snapshot_2(forId):
    # for Version history: everything a document holds ({ key: value }, keys without the @id), and putting it back
    f = id if forId == undefined else forId
    off = f.length + 1 if f else 0
    out = {}
    def each_k_2(k):
        v = rawGet(k)
        if v is not null:
            out[k.slice(0, -off) if off else k] = v
    keysOf(f).forEach(each_k_2)
    return out
def restore_2(data, forId):
    f = id if forId == undefined else forId
    sfx = "@" + f if f else ""
    # the open document stops saving, so the page's own save-on-close cannot undo the restore
    if f == id:
        frozen = True
    keysOf(f).forEach(rawDel)
    def each_k_3(k):
        rawSet(k + sfx, data[k])
    Object.keys(data).forEach(each_k_3)
window.RadiiFile = {"id": id, "suffix": suffix_2, "scope": scope_2, "newId": newId, "link": link, "open": open_2, "ids": idsInStorage, "touched": touched_2, "size": size_2, "copy": copy_2, "remove": remove_2, "snapshot": snapshot_2, "restore": restore_2}
