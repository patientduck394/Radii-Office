# radix: js
# mainkey-live.js — turn a Mainkey .kb file into a live database on any website!
#
# Zero setup: put database.kb and this file next to your page, then add
# <div data-mainkey="database.kb"></div>
# <script src="mainkey-live.js"></script>
# and you get a searchable, sortable, editable database!
#
# Or drive it from code with the API:
# const db = await Mainkey.load('database.kb');
# db.insert({ title: 'New thing', status: 'Todo', value: 5 });
# db.query({ search: 'alpha', sort: 'value', dir: 'desc' });
# db.subscribe(change => console.log(change.type));
#
# Edits are saved in each visitor's own browser (localStorage) and stay in
# sync across their open tabs! Publish a new .kb file and visitors pick it up
# automatically! Shared edits between different visitors need a server: use
# the `onChange` option or db.subscribe() to send changes to your backend!
#
# Reading YAML .kb files uses js-yaml (loaded from cdnjs on demand if it isn't
# on the page already). JSON .kb files need nothing extra!
def _cbxtlh_1(root):
    js("'use strict'")
    VERSION = "1.1.0"
    YAML_CDN = "https://cdnjs.cloudflare.com/ajax/libs/js-yaml/4.1.0/js-yaml.min.js"
    FIELD_TYPES = ["text", "number", "tag"]
    STORE_PREFIX = "mainkey-live:"
    hasDOM = (typeof(document)) != "undefined"
    registry = {}
    # storage key -> Promise<Database>, so widgets share one live db!
    yamlPromise = None
    # ---------- small helpers ----------
    def escapeHtml(s):
        return String("" if ((s == undefined) or (s is null)) else s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;").replace(regex("'", "g"), "&#39;")
    def clone(v):
        return JSON.parse(JSON.stringify(v))
    # FNV-1a hash: tells us when the site owner publishes a new .kb file!
    def hash(str):
        h = 0x811c9dc5
        cfor var i = 0; i < str.length; i += 1:
            h ^= str.charCodeAt(i)
            js(r"""h = Math.imul(h, 0x01000193) >>> 0;""")
        return h.toString(36)
    def storage():
        try:
            var ls = root.localStorage
            var probe = STORE_PREFIX + "probe"
            ls.setItem(probe, "1")
            ls.removeItem(probe)
            return ls
        except Exception as e:
            return None
    def csvCell(v):
        s = String("" if ((v == undefined) or (v is null)) else v)
        return (("\"" + s.replace(regex("\"", "g"), "\"\"")) + "\"") if regex("[\",\\n\\r]", "").test(s) else s
    def slug(name):
        return String(name).toLowerCase().replace(regex("\\s+", "g"), "_").replace(regex("[^a-z0-9_]", "g"), "")
    def isBlank(v):
        return ((v == undefined) or (v is null)) or (v == "")
    def loadYaml():
        if root.jsyaml:
            return Promise.resolve(root.jsyaml)
        if yamlPromise:
            return yamlPromise
        def _cbxtlh_2(resolve, reject):
            if not hasDOM:
                return reject(new Error("Mainkey: YAML .kb files need js-yaml (set globalThis.jsyaml) outside the browser!"))
            s = document.createElement("script")
            s.src = YAML_CDN
            def _cbxtlh_3():
                resolve(root.jsyaml) if root.jsyaml else reject(new Error("Mainkey: js-yaml loaded but jsyaml is missing!"))
            s.onload = _cbxtlh_3
            def _cbxtlh_4():
                yamlPromise = None
                reject(new Error("Mainkey: could not load js-yaml to read this YAML .kb file! Add js-yaml to the page, or export the file as JSON!"))
            s.onerror = _cbxtlh_4
            document.head.appendChild(s)
        yamlPromise = new Promise(_cbxtlh_2)
        return yamlPromise
    # ---------- parsing & normalizing ----------
    def parseKB(text):
        t = String(text).replace(regex("^\\uFEFF", ""), "").trim()
        if not t:
            return Promise.reject(new Error("Mainkey: the .kb file is empty!"))
        if t.charAt(0) == "{":
            try:
                return Promise.resolve(JSON.parse(t))
            except Exception as e:
                # not JSON, try YAML!
                pass
        def _cbxtlh_5(y):
            return y.load(t)
        return loadYaml().then(_cbxtlh_5)
    def normalize(doc):
        if (not doc) or ((typeof(doc)) != "object"):
            raise new Error("Mainkey: this is not a Mainkey database!")
        if (not Array.isArray(doc.fields)) or (not Array.isArray(doc.records)):
            raise new Error("Mainkey: a .kb file needs \"fields\" and \"records\" lists!")
        seen = {}
        fields = []
        def _cbxtlh_6(f):
            if (not f) or ((typeof(f)) != "object"):
                return
            id = String(slug(f.name or "") if isBlank(f.id) else f.id)
            if (not id) or seen[id]:
                return
            seen[id] = True
            fields.push({"id": id, "name": String(id if isBlank(f.name) else f.name), "type": f.type if (FIELD_TYPES.indexOf(f.type) >= 0) else "text"})
        doc.fields.forEach(_cbxtlh_6)
        if fields.length == 0:
            raise new Error("Mainkey: the database has no fields!")
        ids = {}
        records = []
        def _cbxtlh_7(r):
            if ((not r) or ((typeof(r)) != "object")) or Array.isArray(r):
                return
            rec = clone(r)
            if isBlank(rec.id) or ids[String(rec.id)]:
                rec.id = nextId(ids)
            ids[String(rec.id)] = True
            records.push(rec)
        doc.records.forEach(_cbxtlh_7)
        return {"app": doc.app or "Radii Base", "version": String(doc.version or "1.0"), "fields": fields, "records": records}
    idCounter = 0
    def nextId(taken):
        js(r"""var id = Date.now() * 100 + (idCounter++ % 100);""")
        declare id
        while taken[String(id)]:
            id += 1
        return id
    def readSource(source):
        if source and ((typeof(source)) == "object"):
            return Promise.resolve({"doc": source, "text": JSON.stringify(source)})
        src = String(source or "")
        if not src:
            return Promise.reject(new Error("Mainkey: no database source given!"))
        if src.charAt(0) == "#":
            # Inline data: <script type="application/json" id="my-db">…</script>
            var el = document.querySelector(src) if hasDOM else None
            if not el:
                return Promise.reject(new Error(("Mainkey: no element matches " + src) + "!"))
            var inline = el.textContent or ""
            def _cbxtlh_8(doc):
                return {"doc": doc, "text": inline}
            return parseKB(inline).then(_cbxtlh_8)
        if (typeof(fetch)) != "function":
            return Promise.reject(new Error("Mainkey: fetch() is not available here!"))
        def _cbxtlh_9(res):
            if not res.ok:
                raise new Error(((("Mainkey: could not load " + src) + " (HTTP ") + res.status) + ")!")
            return res.text()
        def _cbxtlh_10():
            local_ = (hasDOM and root.location) and (root.location.protocol == "file:")
            raise new Error((("Mainkey: could not load " + src) + "!") + (" Pages opened straight from your disk cannot fetch files, so serve the folder from a website (or use the one-file HTML export)!" if local_ else ""))
        def _cbxtlh_11(text):
            def _cbxtlh_12(doc):
                return {"doc": doc, "text": text}
            return parseKB(text).then(_cbxtlh_12)
        return fetch(src, {"cache": "no-cache"}).then(_cbxtlh_9, _cbxtlh_10).then(_cbxtlh_11)
    def storeKeyFor(source, options):
        if options.key:
            return STORE_PREFIX + options.key
        if source and ((typeof(source)) == "object"):
            return None
        # objects have no stable name!
        src = String(source)
        if (src.charAt(0) != "#") and hasDOM:
            try:
                src = new URL(src, document.baseURI).href
            except Exception as e:
                pass
        elif hasDOM and root.location:
            src = root.location.pathname + src
        return STORE_PREFIX + src
    # ---------- the Database ----------
    def Database(state, meta):
        this._fields = state.fields
        this._records = state.records
        this._app = state.app
        this._version = state.version
        this._original = meta.original
        # normalized copy of the published file!
        this._base = meta.base
        # hash of the published file!
        this._storeKey = meta.storeKey
        this._persist = meta.persist and (not (not meta.storeKey))
        this._listeners = []
        this._onChange = meta.onChange
        this.source = meta.source
        this.edited = not (not meta.edited)
        this._watchOtherTabs()
    js(r"""Database.prototype = {
        // --- reading ---

        get fields() { return clone(this._fields); },
        get count() { return this._records.length; },

        all: function () { return clone(this._records); },

        get: function (id) {
            var r = this._find(id);
            return r ? clone(r) : null;
        },

        field: function (id) {
            for (var i = 0; i < this._fields.length; i++) {
                if (this._fields[i].id === String(id)) return clone(this._fields[i]);
            }
            return null;
        },

        // query({ search, where, sort, dir, limit, offset })!
        // where: { status: 'Done' } (exact match), { value: v => v > 10 }, or a function(record)!
        query: function (opts) {
            opts = opts || {};
            var self = this;
            var out = this._records.slice();

            var q = String(opts.search || '').trim().toLowerCase();
            if (q) {
                out = out.filter(function (r) {
                    return self._fields.some(function (f) {
                        return !isBlank(r[f.id]) && String(r[f.id]).toLowerCase().indexOf(q) >= 0;
                    });
                });
            }

            var where = opts.where;
            if (typeof where === 'function') {
                out = out.filter(function (r) { return where(clone(r)); });
            } else if (where && typeof where === 'object') {
                Object.keys(where).forEach(function (k) {
                    var want = where[k];
                    out = out.filter(function (r) {
                        return typeof want === 'function' ? !!want(r[k], clone(r)) : String(r[k]) === String(want);
                    });
                });
            }

            if (opts.sort) {
                var key = String(opts.sort);
                var dir = opts.dir === 'desc' || opts.dir === -1 ? -1 : 1;
                var f = this.field(key);
                var numeric = f && f.type === 'number';
                out.sort(function (a, b) {
                    var av = a[key], bv = b[key];
                    if (isBlank(av) && isBlank(bv)) return 0;
                    if (isBlank(av)) return 1;
                    if (isBlank(bv)) return -1;
                    if (numeric) return (Number(av) - Number(bv)) * dir;
                    return String(av).localeCompare(String(bv), undefined, { numeric: true }) * dir;
                });
            }

            var start = Math.max(0, Number(opts.offset) || 0);
            var end = opts.limit === undefined ? undefined : start + Math.max(0, Number(opts.limit) || 0);
            return clone(out.slice(start, end));
        },

        // stats('value') → { count, sum, avg, min, max, median }!
        stats: function (fieldId, records) {
            var src = records || this._records;
            var vals = src.map(function (r) { return r[fieldId]; })
                .filter(function (v) { return !isBlank(v) && !isNaN(Number(v)); })
                .map(Number)
                .sort(function (a, b) { return a - b; });
            if (vals.length === 0) return { count: 0, sum: 0, avg: 0, min: 0, max: 0, median: 0 };
            var sum = vals.reduce(function (a, b) { return a + b; }, 0);
            var mid = Math.floor(vals.length / 2);
            return {
                count: vals.length,
                sum: sum,
                avg: sum / vals.length,
                min: vals[0],
                max: vals[vals.length - 1],
                median: vals.length % 2 ? vals[mid] : (vals[mid - 1] + vals[mid]) / 2
            };
        },

        // counts('status') → { 'In Progress': 2, Completed: 1 }!
        counts: function (fieldId, records) {
            var out = {};
            (records || this._records).forEach(function (r) {
                var k = isBlank(r[fieldId]) ? '' : String(r[fieldId]);
                out[k] = (out[k] || 0) + 1;
            });
            return out;
        },

        // --- writing ---

        insert: function (data) {
            var rec = this._coerce(data || {});
            var taken = this._idMap();
            rec.id = !isBlank(data && data.id) && !taken[String(data.id)] ? data.id : nextId(taken);
            this._records.push(rec);
            this._commit({ type: 'insert', id: rec.id, record: clone(rec) });
            return clone(rec);
        },

        update: function (id, patch) {
            var rec = this._find(id);
            if (!rec) return null;
            var clean = this._coerce(patch || {}, true);
            Object.keys(clean).forEach(function (k) { rec[k] = clean[k]; });
            this._commit({ type: 'update', id: rec.id, record: clone(rec) });
            return clone(rec);
        },

        remove: function (id) {
            var rec = this._find(id);
            if (!rec) return false;
            this._records = this._records.filter(function (r) { return r !== rec; });
            this._commit({ type: 'remove', id: rec.id, record: clone(rec) });
            return true;
        },

        duplicate: function (id) {
            var rec = this._find(id);
            if (!rec) return null;
            var copy = clone(rec);
            delete copy.id;
            if (!isBlank(copy.title)) copy.title = copy.title + ' (copy)';
            return this.insert(copy);
        },

        clear: function () {
            this._records = [];
            this._commit({ type: 'clear' });
        },

        addField: function (name, type) {
            var label = String(name || '').trim();
            var base = slug(label);
            if (!base) throw new Error('Mainkey: a field needs a name with letters or numbers!');
            var id = base, n = 2, self = this;
            while (this._fields.some(function (f) { return f.id === id; })) id = base + '_' + n++;
            var field = { id: id, name: label, type: FIELD_TYPES.indexOf(type) >= 0 ? type : 'text' };
            this._fields.push(field);
            this._commit({ type: 'addField', field: clone(field) });
            return clone(field);
        },

        removeField: function (id) {
            id = String(id);
            if (this._fields.length <= 1) throw new Error('Mainkey: keep at least one field!');
            var before = this._fields.length;
            this._fields = this._fields.filter(function (f) { return f.id !== id; });
            if (this._fields.length === before) return false;
            this._records.forEach(function (r) { delete r[id]; });
            this._commit({ type: 'removeField', field: { id: id } });
            return true;
        },

        // Throw away this visitor's edits and go back to the published file!
        revert: function () {
            var o = clone(this._original);
            this._fields = o.fields;
            this._records = o.records;
            this.edited = false;
            var ls = this._persist && storage();
            if (ls) { try { ls.removeItem(this._storeKey); } catch (e) {} }
            this._emit({ type: 'revert' }, false);
        },

        // Replace everything with another Mainkey document (object or .kb text)!
        replace: function (doc) {
            var self = this;
            var p = typeof doc === 'string' ? parseKB(doc) : Promise.resolve(doc);
            return p.then(function (d) {
                var n = normalize(d);
                self._fields = n.fields;
                self._records = n.records;
                self._commit({ type: 'replace' });
                return self;
            });
        },

        // --- events ---

        // subscribe(fn) → unsubscribe()! fn gets { type, id?, record?, field?, fromOtherTab? }!
        subscribe: function (fn) {
            var self = this;
            if (typeof fn !== 'function') throw new Error('Mainkey: subscribe() needs a function!');
            this._listeners.push(fn);
            return function () {
                self._listeners = self._listeners.filter(function (l) { return l !== fn; });
            };
        },

        on: function (event, fn) {
            if (event !== 'change') throw new Error('Mainkey: the only event is "change"!');
            return this.subscribe(fn);
        },

        // --- exporting ---

        toJSON: function () {
            return { app: this._app, version: this._version, fields: clone(this._fields), records: clone(this._records) };
        },

        // YAML when js-yaml is on the page, otherwise JSON (which is valid YAML too)!
        // Either way Mainkey's "Import .KB" button reads it!
        toKB: function () {
            var doc = this.toJSON();
            if (root.jsyaml && typeof root.jsyaml.dump === 'function') return root.jsyaml.dump(doc);
            return JSON.stringify(doc, null, 2);
        },

        toCSV: function () {
            var fs = this._fields;
            var lines = [fs.map(function (f) { return csvCell(f.name); }).join(',')];
            this._records.forEach(function (r) {
                lines.push(fs.map(function (f) { return csvCell(r[f.id]); }).join(','));
            });
            return lines.join('\n');
        },

        download: function (format, filename) {
            if (!hasDOM) throw new Error('Mainkey: download() needs a browser!');
            var csv = format === 'csv';
            var blob = new Blob([csv ? this.toCSV() : this.toKB()], { type: csv ? 'text/csv' : 'text/yaml' });
            var a = document.createElement('a');
            a.href = URL.createObjectURL(blob);
            a.download = filename || (csv ? 'database.csv' : 'database.kb');
            document.body.appendChild(a);
            a.click();
            setTimeout(function () { URL.revokeObjectURL(a.href); a.remove(); }, 1000);
        },

        // --- internals ---

        _find: function (id) {
            var key = String(id);
            for (var i = 0; i < this._records.length; i++) {
                if (String(this._records[i].id) === key) return this._records[i];
            }
            return null;
        },

        _idMap: function () {
            var m = {};
            this._records.forEach(function (r) { m[String(r.id)] = true; });
            return m;
        },

        // Numbers become numbers, empty number fields stay empty, unknown keys are kept!
        _coerce: function (data, partial) {
            var out = {};
            var types = {};
            this._fields.forEach(function (f) { types[f.id] = f.type; });
            Object.keys(data).forEach(function (k) {
                if (k === 'id') return;
                var v = data[k];
                if (types[k] === 'number') {
                    out[k] = isBlank(v) || isNaN(Number(v)) ? '' : Number(v);
                } else {
                    out[k] = v === undefined || v === null ? '' : (typeof v === 'object' ? v : String(v));
                }
            });
            if (!partial) {
                this._fields.forEach(function (f) { if (!(f.id in out)) out[f.id] = ''; });
            }
            return out;
        },

        _commit: function (change) {
            this.edited = true;
            this._save();
            this._emit(change, true);
        },

        _save: function () {
            var ls = this._persist && storage();
            if (!ls) return;
            try {
                ls.setItem(this._storeKey, JSON.stringify({
                    base: this._base, fields: this._fields, records: this._records
                }));
            } catch (e) { /* storage full: edits still live for this visit! */ }
        },

        _emit: function (change, notifyHook) {
            var self = this;
            this._listeners.slice().forEach(function (fn) {
                try { fn(change, self); } catch (e) { setTimeout(function () { throw e; }); }
            });
            if (notifyHook && typeof this._onChange === 'function') {
                try { this._onChange(change, this); } catch (e) { setTimeout(function () { throw e; }); }
            }
        },

        // Another tab edited the same database? Pick it up live!
        _watchOtherTabs: function () {
            var self = this;
            if (!this._persist || !hasDOM || !root.addEventListener) return;
            root.addEventListener('storage', function (e) {
                if (e.key !== self._storeKey) return;
                if (e.newValue === null) {
                    var o = clone(self._original);
                    self._fields = o.fields;
                    self._records = o.records;
                    self.edited = false;
                } else {
                    try {
                        var saved = JSON.parse(e.newValue);
                        if (saved.base !== self._base) return;
                        var n = normalize(saved);
                        self._fields = n.fields;
                        self._records = n.records;
                        self.edited = true;
                    } catch (err) { return; }
                }
                self._emit({ type: 'sync', fromOtherTab: true }, false);
            });
        }
    };""")
    # ---------- public loader ----------
    # load(source, options) → Promise<Database>!
    # source: a URL ('database.kb'), an inline element ('#my-db'), or a { fields, records } object!
    # options: { key, persist (default true), onChange(change, db) }
    def load(source, options):
        options = options or {}
        storeKey = storeKeyFor(source, options)
        persist = options.persist != False
        regKey = ((storeKey + ("" if persist else "#nopersist")) + (("#host=" + options.host) if options.host else "")) if storeKey else None
        if regKey and registry[regKey]:
            return registry[regKey]
        def _cbxtlh_13(got):
            original = normalize(got.doc)
            base = hash(JSON.stringify(original))
            state = clone(original)
            edited = False
            ls = (persist and storeKey) and storage()
            if ls:
                try:
                    var saved = JSON.parse(ls.getItem(storeKey) or "null")
                    if saved and (saved.base == base):
                        var n = normalize(saved)
                        state.fields = n.fields
                        state.records = n.records
                        edited = True
                    elif saved:
                        ls.removeItem(storeKey)
                        # the site published a new file, start fresh!
                except Exception as e:
                    pass
            db = new Database(state, {"original": original, "base": base, "storeKey": storeKey, "persist": persist, "onChange": options.onChange, "source": source if ((typeof(source)) == "string") else None, "edited": edited})
            if options.host:
                attachRemote(db, options.host)
            # (a hosted database: the host tab is the server!)
            return db
        p = readSource(source).then(_cbxtlh_13)
        if regKey:
            registry[regKey] = p
            def _cbxtlh_14():
                del registry[regKey]
            p.catch(_cbxtlh_14)
        return p
    # ---------- the widget ----------
    CSS = [".mk-live{--mk-accent:#a305ff;--mk-accent-2:#c45eff;--mk-ink:#1e293b;--mk-muted:#64748b;--mk-line:rgba(163,5,255,.18);", "font-family:\"JetBrains Mono\",ui-monospace,\"Segoe UI\",monospace;font-size:13px;color:var(--mk-ink);box-sizing:border-box;", "background:linear-gradient(180deg,#fff 0%,#f6e6ff 100%);border:1px solid var(--mk-line);border-radius:14px;", "box-shadow:0 10px 30px rgba(40,0,70,.15);padding:12px;display:flex;flex-direction:column;gap:10px;position:relative;text-align:left}", ".mk-live *,.mk-live *::before,.mk-live *::after{box-sizing:border-box}", ".mk-live [hidden]{display:none!important}", ".mk-live.mk-ro [data-act=\"add\"],.mk-live.mk-ro [data-act=\"edit\"],.mk-live.mk-ro [data-act=\"del\"],.mk-live.mk-ro [data-act=\"ask-del\"],.mk-live.mk-ro [data-act=\"dup\"],.mk-live.mk-ro [data-act=\"revert\"]{display:none!important}", ".mk-title{margin:0 2px;font-size:16px;font-weight:800;color:var(--mk-accent)}", ".mk-bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center}", ".mk-search{flex:1 1 180px;min-width:0;font:inherit;color:inherit;background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:7px 10px;outline:none}", ".mk-search:focus,.mk-input:focus{border-color:var(--mk-accent);box-shadow:0 0 0 3px rgba(163,5,255,.15)}", ".mk-count{font-size:11px;color:var(--mk-muted);white-space:nowrap}", ".mk-btn{font:inherit;font-size:12px;font-weight:700;color:var(--mk-ink);background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:6px 10px;cursor:pointer;white-space:nowrap}", ".mk-btn:hover{border-color:var(--mk-accent)}", ".mk-btn.mk-primary,.mk-btn[aria-pressed=\"true\"]{color:#fff;border-color:transparent;background:linear-gradient(180deg,var(--mk-accent-2),var(--mk-accent));box-shadow:0 3px 10px rgba(163,5,255,.35)}", ".mk-btn.mk-danger{color:#b91c1c;border-color:rgba(239,68,68,.4)}", ".mk-seg{display:inline-flex;gap:4px}", ".mk-menu-wrap{position:relative}", ".mk-menu{position:absolute;right:0;top:calc(100% + 4px);z-index:20;background:#fff;border:1px solid var(--mk-line);border-radius:10px;box-shadow:0 10px 25px rgba(40,0,70,.2);padding:4px;display:flex;flex-direction:column;min-width:190px}", ".mk-menu button{font:inherit;font-size:12px;text-align:left;background:none;border:0;border-radius:6px;padding:7px 10px;cursor:pointer;color:var(--mk-ink)}", ".mk-menu button:hover{background:rgba(163,5,255,.1)}", ".mk-body{overflow:auto;max-height:var(--mk-height,none);border-radius:10px}", ".mk-table{width:100%;border-collapse:collapse;background:#fff;border-radius:10px;overflow:hidden}", ".mk-table th{background:linear-gradient(180deg,var(--mk-accent-2),var(--mk-accent));color:#fff;font-size:12px;text-align:left;padding:8px 10px;white-space:nowrap}", ".mk-table th button{all:unset;cursor:pointer;display:block;width:100%}", ".mk-table th button:focus-visible{outline:2px solid #fff;outline-offset:2px}", ".mk-table td{padding:7px 10px;border-bottom:1px solid var(--mk-line);vertical-align:top;overflow-wrap:anywhere}", ".mk-table tr:last-child td{border-bottom:0}", ".mk-table td.mk-num{text-align:right;font-variant-numeric:tabular-nums}", ".mk-acts{white-space:nowrap;text-align:right;width:1%}", ".mk-icon{font:inherit;background:none;border:0;cursor:pointer;padding:2px 4px;border-radius:5px}", ".mk-icon:hover{background:rgba(163,5,255,.12)}", ".mk-cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:10px}", ".mk-card{background:#fff;border:1px solid var(--mk-line);border-radius:12px;padding:12px;display:flex;flex-direction:column;gap:5px;box-shadow:0 3px 10px rgba(40,0,70,.06)}", ".mk-card-title{font-weight:800;font-size:14px;overflow-wrap:anywhere}", ".mk-card-row{font-size:11px;color:var(--mk-muted);overflow-wrap:anywhere}", ".mk-card-row strong{color:var(--mk-ink)}", ".mk-card .mk-acts{text-align:left;margin-top:4px}", ".mk-tag{display:inline-block;white-space:nowrap;font-size:11px;font-weight:700;padding:2px 8px;border-radius:999px;color:hsl(var(--h),70%,30%);background:hsl(var(--h),85%,92%);border:1px solid hsl(var(--h),60%,80%)}", ".mk-empty{padding:22px;text-align:center;color:var(--mk-muted);background:#fff;border-radius:10px}", ".mk-stats{font-size:11px;color:var(--mk-muted)}", ".mk-error{padding:14px;border-radius:10px;background:#fff1f2;color:#9f1239;border:1px solid #fecdd3;font-size:13px}", ".mk-modal{position:fixed;inset:0;z-index:2147483000;background:rgba(15,0,30,.45);display:flex;align-items:center;justify-content:center;padding:16px}", ".mk-dialog{width:min(420px,100%);max-height:90vh;overflow:auto;background:linear-gradient(180deg,#fff,#f6e6ff);border-radius:14px;padding:16px;box-shadow:0 20px 50px rgba(0,0,0,.35);display:flex;flex-direction:column;gap:10px}", ".mk-dialog h3{margin:0;font-size:15px;color:var(--mk-accent)}", ".mk-label{display:flex;flex-direction:column;gap:4px;font-size:11px;font-weight:700;color:var(--mk-muted)}", ".mk-input{font:inherit;font-size:13px;color:var(--mk-ink);background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:7px 10px;outline:none}", ".mk-dialog-acts{display:flex;flex-wrap:wrap;gap:8px;justify-content:flex-end}", ".mk-dialog-acts .mk-danger{margin-right:auto}", ".mk-confirm{font-size:12px;color:#9f1239}"].join("\n")
    def injectCSS():
        if (not hasDOM) or document.getElementById("mainkey-live-css"):
            return
        s = document.createElement("style")
        s.id = "mainkey-live-css"
        s.textContent = CSS
        (document.head or document.documentElement).appendChild(s)
    def tagHue(v):
        h = 0
        s = String(v)
        cfor var i = 0; i < s.length; i += 1:
            h = ((h * 31) + s.charCodeAt(i)) % 360
        return h
    def round(n):
        return Math.round(n * 100) / 100
    def attrBool(v, dflt):
        if (v == undefined) or (v is null):
            return dflt
        return not regex("^(false|0|no|off)$", "i").test(String(v).trim())
    def Widget(el, db, opts):
        this.el = el
        this.db = db
        this.opts = opts
        this.view = "cards" if (opts.view == "cards") else "table"
        this.search = ""
        this.sort = None
        this.dir = "asc"
        this.editing = None
        # null = closed, '' = new record, otherwise a record id!
        this._build()
        self = this
        def _cbxtlh_15():
            self.render()
        this._unsub = db.subscribe(_cbxtlh_15)
        this.render()
    def _cbxtlh_16():
        o = this.opts
        el = this.el
        el.classList.add("mk-live")
        if o.accent:
            js(r"""el.style.setProperty('--mk-accent', o.accent), el.style.setProperty('--mk-accent-2', o.accent);""")
        if o.height:
            el.style.setProperty("--mk-height", (o.height + "px") if regex("^\\d+$", "").test(String(o.height)) else o.height)
        el.innerHTML = ((((((((((((((("<h2 class=\"mk-title\">" + escapeHtml(o.title)) + "</h2>") if o.title else "") + "<div class=\"mk-bar\">") + ("<input class=\"mk-search\" type=\"search\" placeholder=\"Search records!\" aria-label=\"Search records\">" if o.search else "")) + "<span class=\"mk-count\" aria-live=\"polite\"></span>") + "<span class=\"mk-seg\" role=\"group\" aria-label=\"View\">") + "<button type=\"button\" class=\"mk-btn\" data-act=\"view\" data-view=\"table\">Table</button>") + "<button type=\"button\" class=\"mk-btn\" data-act=\"view\" data-view=\"cards\">Cards</button>") + "</span>") + ("<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"add\">+ Add</button>" if o.editable else "")) + ((((("<span class=\"mk-menu-wrap\"><button type=\"button\" class=\"mk-btn\" data-act=\"menu\" aria-haspopup=\"true\" aria-expanded=\"false\" title=\"More\">⋯</button>" + "<div class=\"mk-menu\" hidden>") + ("<button type=\"button\" data-act=\"dl-kb\">Download .kb</button><button type=\"button\" data-act=\"dl-csv\">Download .csv</button>" if o.downloads else "")) + ("<button type=\"button\" data-act=\"revert\">Undo all my changes</button>" if o.editable else "")) + "</div></span>") if (o.downloads or o.editable) else "")) + "</div>") + "<div class=\"mk-body\"></div>") + "<div class=\"mk-stats\"></div>") + "<div class=\"mk-modal\" hidden></div>"
        def _cbxtlh_17(sel):
            return el.querySelector(sel)
        this.$ = _cbxtlh_17
        self = this
        def _cbxtlh_18(e):
            self._click(e)
        this._onClick = _cbxtlh_18
        def _cbxtlh_19(e):
            if e.target.classList.contains("mk-search"):
                self.search = e.target.value
                self.render()
        this._onInput = _cbxtlh_19
        def _cbxtlh_20(e):
            if e.key == "Escape":
                self._closeMenu()
                if self.editing is not null:
                    self._closeForm()
        this._onKey = _cbxtlh_20
        def _cbxtlh_21(e):
            if not el.contains(e.target):
                self._closeMenu()
        this._onDocClick = _cbxtlh_21
        def _cbxtlh_22(e):
            e.preventDefault()
            self._saveForm()
        this._onSubmit = _cbxtlh_22
        el.addEventListener("click", this._onClick)
        el.addEventListener("input", this._onInput)
        el.addEventListener("keydown", this._onKey)
        el.addEventListener("submit", this._onSubmit)
        document.addEventListener("click", this._onDocClick)
    def _cbxtlh_23():
        db = this.db
        rows = db.query({"search": this.search, "sort": this.sort, "dir": this.dir})
        fields = db.fields
        self = this
        def _cbxtlh_24(b):
            b.setAttribute("aria-pressed", String(b.getAttribute("data-view") == self.view))
        this.el.querySelectorAll("[data-act=\"view\"]").forEach(_cbxtlh_24)
        this.$(".mk-count").textContent = ((db.count + (" record" if (db.count == 1) else " records")) if (rows.length == db.count) else (((rows.length + " of ") + db.count) + " records")) + ((((" · " + ({"live": "● live (hosted)", "shared": "● live (shared)", "away": "host away: last shared copy", "waiting": "waiting for the host…", "offline": "offline: your changes are sent when you are back", "connecting": "connecting…"}[db.remote.state] or db.remote.state)) + (" · read-only" if db.remote.readOnly else "")) + ((" · " + db.remote.error) if db.remote.error else "")) if db.remote else "")
        this.el.classList.toggle("mk-ro", not (not (db.remote and db.remote.readOnly)))
        body = this.$(".mk-body")
        if rows.length == 0:
            body.innerHTML = ("<div class=\"mk-empty\">" + (("No records yet!" + (" Click + Add to make one!" if this.opts.editable else "")) if (db.count == 0) else "No matching records! Try a different search!")) + "</div>"
        else:
            body.innerHTML = this._cards(rows, fields) if (this.view == "cards") else this._table(rows, fields)
        this._stats(rows, fields)
        if (((this.editing is not null) and (this.editing != "")) and (this.editing != "__revert__")) and (not db.get(this.editing)):
            this._closeForm()
    def _cbxtlh_25(rec, f):
        v = rec[f.id]
        if isBlank(v):
            return ""
        if f.type == "tag":
            return ((("<span class=\"mk-tag\" style=\"--h:" + tagHue(v)) + "\">") + escapeHtml(v)) + "</span>"
        if (typeof(v)) == "object":
            return escapeHtml(JSON.stringify(v))
        return escapeHtml(v)
    def _cbxtlh_26(id):
        if not this.opts.editable:
            return ""
        i = escapeHtml(id)
        return ((((((((("<span class=\"mk-acts\">" + "<button type=\"button\" class=\"mk-icon\" data-act=\"edit\" data-id=\"") + i) + "\" title=\"Edit\" aria-label=\"Edit\">✏️</button>") + "<button type=\"button\" class=\"mk-icon\" data-act=\"dup\" data-id=\"") + i) + "\" title=\"Duplicate\" aria-label=\"Duplicate\">📋</button>") + "<button type=\"button\" class=\"mk-icon\" data-act=\"del\" data-id=\"") + i) + "\" title=\"Delete\" aria-label=\"Delete\">🗑️</button>") + "</span>"
    def _cbxtlh_27(rows, fields):
        self = this
        def _cbxtlh_28(f):
            arrow = (" ▲" if (self.dir == "asc") else " ▼") if (self.sort == f.id) else ""
            aria = ("ascending" if (self.dir == "asc") else "descending") if (self.sort == f.id) else "none"
            return (((((("<th aria-sort=\"" + aria) + "\"><button type=\"button\" data-act=\"sort\" data-field=\"") + escapeHtml(f.id)) + "\" title=\"Sort\">") + escapeHtml(f.name)) + arrow) + "</button></th>"
        head = fields.map(_cbxtlh_28).join("") + ("<th aria-label=\"Actions\"></th>" if this.opts.editable else "")
        def _cbxtlh_29(r):
            def _cbxtlh_30(f):
                return ((("<td" + (" class=\"mk-num\"" if (f.type == "number") else "")) + ">") + self._cell(r, f)) + "</td>"
            return (("<tr>" + fields.map(_cbxtlh_30).join("")) + ((("<td class=\"mk-acts\">" + self._actions(r.id)) + "</td>") if self.opts.editable else "")) + "</tr>"
        body = rows.map(_cbxtlh_29).join("")
        return ((("<table class=\"mk-table\"><thead><tr>" + head) + "</tr></thead><tbody>") + body) + "</tbody></table>"
    def _cbxtlh_31(rows, fields):
        self = this
        def _cbxtlh_32(f):
            return f.id == "title"
        def _cbxtlh_33(f):
            return f.type == "text"
        titleField = (fields.filter(_cbxtlh_32)[0] or fields.filter(_cbxtlh_33)[0]) or fields[0]
        def _cbxtlh_34(r):
            def _cbxtlh_35(f):
                return f != titleField
            rest = fields.filter(_cbxtlh_35)
            def _cbxtlh_36(f):
                if f.type == "tag":
                    return "" if isBlank(r[f.id]) else (("<div>" + self._cell(r, f)) + "</div>")
                return ((("<div class=\"mk-card-row\"><strong>" + escapeHtml(f.name)) + ":</strong> ") + self._cell(r, f)) + "</div>"
            return ((((("<div class=\"mk-card\">" + "<div class=\"mk-card-title\">") + (self._cell(r, titleField) or "Untitled")) + "</div>") + rest.map(_cbxtlh_36).join("")) + self._actions(r.id)) + "</div>"
        return ("<div class=\"mk-cards\">" + rows.map(_cbxtlh_34).join("")) + "</div>"
    def _cbxtlh_37(rows, fields):
        bar = this.$(".mk-stats")
        db = this.db
        if rows.length == 0:
            bar.textContent = ""
            return
        parts = []
        def _cbxtlh_38(f):
            if f.type != "number":
                return
            s = db.stats(f.id, rows)
            if s.count:
                parts.push((((((f.name + ": sum ") + round(s.sum)) + " / avg ") + round(s.avg)) + " / median ") + round(s.median))
        fields.forEach(_cbxtlh_38)
        def _cbxtlh_39(f):
            return f.type == "tag"
        tag = fields.filter(_cbxtlh_39)[0]
        if tag:
            var c = db.counts(tag.id, rows)
            del c[""]
            def _cbxtlh_40(a, b):
                return c[b] - c[a]
            var top = Object.keys(c).sort(_cbxtlh_40)[0]
            if top != undefined:
                parts.push(((((("top " + tag.name.toLowerCase()) + ": ") + top) + " (") + c[top]) + ")")
        bar.textContent = parts.join("  •  ")
    def _cbxtlh_41(e):
        t = e.target.closest("[data-act]")
        if (not t) or (not this.el.contains(t)):
            return
        act = t.getAttribute("data-act")
        id = t.getAttribute("data-id")
        db = this.db
        if act != "menu":
            this._closeMenu()
        switch act:
            case "view":
                this.view = t.getAttribute("data-view")
                this.render()
                break
            case "sort":
                js(r"""{
                    var f = t.getAttribute('data-field');
                    if (this.sort === f) this.dir = this.dir === 'asc' ? 'desc' : 'asc';
                    else { this.sort = f; this.dir = 'asc'; }
                    this.render();
                    var again = this.el.querySelector('[data-act="sort"][data-field="' + cssEscape(f) + '"]');
                    if (again) again.focus();
                    break;
                }""")
                declare f, again
            case "add":
                this._openForm("")
                break
            case "edit":
                this._openForm(id)
                break
            case "dup":
                db.duplicate(id)
                break
            case "del":
                this._openConfirm(id)
                break
            case "menu":
                this._toggleMenu(t)
                break
            case "dl-kb":
                db.download("kb")
                break
            case "dl-csv":
                db.download("csv")
                break
            case "revert":
                this._openRevert()
                break
            case "cancel":
                this._closeForm()
                break
            case "confirm-del":
                db.remove(this.editing)
                this._closeForm()
                break
            case "confirm-revert":
                db.revert()
                this._closeForm()
                break
            case "ask-del":
                this._openConfirm(this.editing)
                break
    def _cbxtlh_42(btn):
        m = this.$(".mk-menu")
        m.hidden = not m.hidden
        btn.setAttribute("aria-expanded", String(not m.hidden))
    def _cbxtlh_43():
        m = this.$(".mk-menu")
        if m and (not m.hidden):
            m.hidden = True
            this.$("[data-act=\"menu\"]").setAttribute("aria-expanded", "false")
    def _cbxtlh_44(html):
        m = this.$(".mk-modal")
        m.innerHTML = ("<div class=\"mk-dialog\" role=\"dialog\" aria-modal=\"true\">" + html) + "</div>"
        m.hidden = False
        this._lastFocus = document.activeElement
        first = m.querySelector("input, button.mk-primary, button")
        if first:
            first.focus()
    def _cbxtlh_45(id):
        rec = None if (id == "") else this.db.get(id)
        if (id != "") and (not rec):
            return
        this.editing = id
        def _cbxtlh_46(f, i):
            v = rec[f.id] if (rec and (not isBlank(rec[f.id]))) else ""
            if (typeof(v)) == "object":
                v = JSON.stringify(v)
            return ((((((((("<label class=\"mk-label\">" + escapeHtml(f.name)) + "<input class=\"mk-input\" name=\"f") + i) + "\" type=\"") + ("number" if (f.type == "number") else "text")) + "\"") + (" step=\"any\"" if (f.type == "number") else "")) + " value=\"") + escapeHtml(v)) + "\"></label>"
        inputs = this.db.fields.map(_cbxtlh_46).join("")
        this._modal(((((((((("<form><h3>" + ("Edit record" if rec else "Add record")) + "</h3>") + "<div style=\"display:flex;flex-direction:column;gap:8px;margin:10px 0\">") + inputs) + "</div>") + "<div class=\"mk-dialog-acts\">") + ("<button type=\"button\" class=\"mk-btn mk-danger\" data-act=\"ask-del\">Delete</button>" if rec else "")) + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Cancel</button>") + "<button type=\"submit\" class=\"mk-btn mk-primary\">Save</button>") + "</div></form>")
    def _cbxtlh_47():
        form = this.$(".mk-modal form")
        if not form:
            return
        data = {}
        def _cbxtlh_48(f, i):
            input = form.querySelector(("[name=\"f" + i) + "\"]")
            if input:
                data[f.id] = input.value
        this.db.fields.forEach(_cbxtlh_48)
        id = this.editing
        this._closeForm()
        if id == "":
            this.db.insert(data)
        else:
            this.db.update(id, data)
    def _cbxtlh_49(id):
        rec = this.db.get(id)
        if not rec:
            return
        this.editing = id
        fields = this.db.fields
        name = rec.title if (not isBlank(rec.title)) else rec[fields[0].id]
        this._modal((((((("<h3>Delete this record?</h3>" + "<div class=\"mk-confirm\">") + ("This record" if isBlank(name) else (("“" + escapeHtml(name)) + "”"))) + " will be removed!</div>") + "<div class=\"mk-dialog-acts\">") + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Keep it</button>") + "<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"confirm-del\">Delete</button>") + "</div>")
    def _cbxtlh_50():
        this.editing = "__revert__"
        this._modal((((("<h3>Undo all your changes?</h3>" + "<div class=\"mk-confirm\">This brings back the original published database!</div>") + "<div class=\"mk-dialog-acts\">") + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Keep my changes</button>") + "<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"confirm-revert\">Undo changes</button>") + "</div>")
    def _cbxtlh_51():
        m = this.$(".mk-modal")
        m.hidden = True
        m.innerHTML = ""
        this.editing = None
        if (this._lastFocus and this._lastFocus.focus) and document.contains(this._lastFocus):
            this._lastFocus.focus()
    def _cbxtlh_52():
        this._unsub()
        this.el.removeEventListener("click", this._onClick)
        this.el.removeEventListener("input", this._onInput)
        this.el.removeEventListener("keydown", this._onKey)
        this.el.removeEventListener("submit", this._onSubmit)
        document.removeEventListener("click", this._onDocClick)
        this.el.classList.remove("mk-live")
        this.el.innerHTML = ""
        del this.el.mainkey
    Widget.prototype = {"_build": _cbxtlh_16, "render": _cbxtlh_23, "_cell": _cbxtlh_25, "_actions": _cbxtlh_26, "_table": _cbxtlh_27, "_cards": _cbxtlh_31, "_stats": _cbxtlh_37, "_click": _cbxtlh_41, "_toggleMenu": _cbxtlh_42, "_closeMenu": _cbxtlh_43, "_modal": _cbxtlh_44, "_openForm": _cbxtlh_45, "_saveForm": _cbxtlh_47, "_openConfirm": _cbxtlh_49, "_openRevert": _cbxtlh_50, "_closeForm": _cbxtlh_51, "destroy": _cbxtlh_52}
    def cssEscape(s):
        return root.CSS.escape(s) if (root.CSS and root.CSS.escape) else String(s).replace(regex("[\"\\\\]", "g"), "\\$&")
    def widgetOptions(el, opts):
        d = el.dataset or {}
        opts = opts or {}
        return {"view": (opts.view or d.mainkeyView) or "table", "editable": (not (not opts.editable)) if (opts.editable != undefined) else attrBool(d.mainkeyEditable, True), "search": (not (not opts.search)) if (opts.search != undefined) else attrBool(d.mainkeySearch, True), "downloads": (not (not opts.downloads)) if (opts.downloads != undefined) else attrBool(d.mainkeyDownloads, True), "title": opts.title if (opts.title != undefined) else (d.mainkeyTitle or ""), "accent": (opts.accent or d.mainkeyAccent) or "", "height": (opts.height or d.mainkeyHeight) or "", "key": (opts.key or d.mainkeyKey) or undefined, "persist": opts.persist if (opts.persist != undefined) else attrBool(d.mainkeyPersist, True), "host": (opts.host or d.mainkeyHost) or "", "onChange": opts.onChange}
    # mount(target, source | db, options) → Promise<Widget>!
    def mount(target, source, opts):
        if not hasDOM:
            return Promise.reject(new Error("Mainkey: mount() needs a browser!"))
        el = document.querySelector(target) if ((typeof(target)) == "string") else target
        if not el:
            return Promise.reject(new Error(("Mainkey: no element matches " + target) + "!"))
        if el.mainkey and el.mainkey.widget:
            return Promise.resolve(el.mainkey.widget)
        injectCSS()
        o = widgetOptions(el, opts)
        src = source if ((source != undefined) and (source is not null)) else el.getAttribute("data-mainkey")
        dbp = Promise.resolve(src) if (src instanceof Database) else load(src, {"key": o.key, "persist": o.persist, "onChange": o.onChange, "host": o.host or undefined})
        pending = {"widget": None}
        el.mainkey = pending
        el.classList.add("mk-live")
        el.setAttribute("aria-busy", "true")
        if not el.innerHTML.trim():
            el.innerHTML = "<div class=\"mk-empty\">Loading database!</div>"
        def _cbxtlh_53(db):
            el.removeAttribute("aria-busy")
            w = new Widget(el, db, o)
            pending.widget = w
            pending.db = db
            return w
        def _cbxtlh_54(err):
            el.removeAttribute("aria-busy")
            el.innerHTML = ("<div class=\"mk-error\">" + escapeHtml(err.message if (err and err.message) else err)) + "</div>"
            del el.mainkey
            raise err
        return dbp.then(_cbxtlh_53, _cbxtlh_54)
    # Mount every [data-mainkey] element on the page that isn't live yet!
    def scan(rootEl):
        if not hasDOM:
            return []
        els = (rootEl or document).querySelectorAll("[data-mainkey]")
        def _cbxtlh_55(el):
            if el.mainkey:
                return Promise.resolve(el.mainkey.widget)
            def _cbxtlh_56(err):
                if root.console:
                    console.error(err)
                return None
            return mount(el).catch(_cbxtlh_56)
        return Array.prototype.map.call(els, _cbxtlh_55)
    # ---------- Hosting: a browser tab IS the database server (peer to peer, no cloud server of your own) ----------
    #
    # The owner opens the database in Mainkey and clicks Host. Every visitor of a static page with
    #     <div data-mainkey="database.kb" data-mainkey-host="ROOM"></div>
    # then reads and changes the SAME live data, through public relays (the same ones Radii's
    # collaboration uses). Everything sent is sealed with AES-GCM using the key inside ROOM, so the
    # relays only carry locked boxes. When the host tab is closed, the database keeps working: one visitor's
    # page stands in for the host (it makes everyone's changes and leaves the result on the relays), and when
    # the host tab comes back it merges in everything that changed while it was away.
    MK_BROKERS = ["wss://mqtt.eclipseprojects.io:443/mqtt", "wss://broker.emqx.io:8084/mqtt", "wss://broker.hivemq.com:8884/mqtt", "wss://test.mosquitto.org:8081/mqtt"]
    # ---------- Tiny MQTT 3.1.1 over WebSocket (a port of Phosphor's mqtt.js!) ----------
    mkEnc = new TextEncoder() if ((typeof(TextEncoder)) != "undefined") else None
    mkDec = new TextDecoder() if ((typeof(TextDecoder)) != "undefined") else None
    def mStr(s):
        b = mkEnc.encode(s)
        o = new Uint8Array(2 + b.length)
        o[0] = b.length >> 8
        o[1] = b.length & 255
        o.set(b, 2)
        return o
    def mLen(n):
        o = []
        do:
            let b = n % 128
            n = Math.floor(n / 128)
            if n > 0:
                b |= 128
            o.push(b)
        while n > 0
        return new Uint8Array(o)
    def cat(parts):
        n = 0
        def _cbxtlh_57(p):
            n += p.length
        parts.forEach(_cbxtlh_57)
        o = new Uint8Array(n)
        i = 0
        def _cbxtlh_58(p):
            o.set(p, i)
            i += p.length
        parts.forEach(_cbxtlh_58)
        return o
    def pkt(head, body):
        return cat([new Uint8Array([head]), mLen(body.length), body])
    def MkMqtt(url, clientId, will):
        this.url = url
        this.clientId = clientId
        this.will = will
        this.buf = new Uint8Array(0)
        this.pid = 1
        this.connected = False
    def _cbxtlh_59():
        self = this
        this.ws = new WebSocket(this.url, "mqtt")
        this.ws.binaryType = "arraybuffer"
        def _cbxtlh_60():
            flags = 0x02
            if self.will:
                flags |= 0x04 | (0x20 if self.will.retain else 0)
            parts = [new Uint8Array([0, 4, 77, 81, 84, 84, 4, flags, 0, 60]), mStr(self.clientId)]
            if self.will:
                parts.push(mStr(self.will.topic))
                parts.push(mStr(self.will.message))
            self.ws.send(pkt(0x10, cat(parts)))
        this.ws.onopen = _cbxtlh_60
        def _cbxtlh_61(e):
            chunk = new Uint8Array(e.data)
            j = new Uint8Array(self.buf.length + chunk.length)
            j.set(self.buf, 0)
            j.set(chunk, self.buf.length)
            o = 0
            while (o + 2) <= j.length:
                let mult = 1
                let len = 0
                let i = 1
                let b = 0
                do:
                    if (o + i) >= j.length:
                        len = -1
                        break
                    b = j[o + i]
                    len += (b & 127) * mult
                    mult *= 128
                    i += 1
                while b & 128
                if (len < 0) or (((o + i) + len) > j.length):
                    break
                self.handle(j[o], j.slice(o + i, (o + i) + len))
                o += i + len
            self.buf = j.slice(o)
        this.ws.onmessage = _cbxtlh_61
        def _cbxtlh_62():
            self.connected = False
            clearInterval(self.ping)
            if self.onclose:
                self.onclose()
        this.ws.onclose = _cbxtlh_62
        def _cbxtlh_63():
            if self.onerror:
                self.onerror()
        this.ws.onerror = _cbxtlh_63
    MkMqtt.prototype.connect = _cbxtlh_59
    def _cbxtlh_64(head, body):
        type = head >> 4
        if type == 2:
            if body[1] == 0:
                this.connected = True
                const self = this
                def _cbxtlh_65():
                    try:
                        self.ws.send(new Uint8Array([0xc0, 0]))
                    except Exception as e:
                        pass
                this.ping = setInterval(_cbxtlh_65, 25000)
                if this.onopen:
                    this.onopen()
            elif this.onerror:
                this.onerror()
        elif type == 3:
            const qos = (head >> 1) & 3
            const tl = (body[0] << 8) | body[1]
            const topic = mkDec.decode(body.slice(2, 2 + tl))
            const payload = mkDec.decode(body.slice((2 + tl) + (2 if qos else 0)))
            if this.onmessage:
                this.onmessage(topic, payload, not (not (head & 1)))
            # (the last flag: a copy the relay kept)
    MkMqtt.prototype.handle = _cbxtlh_64
    def _cbxtlh_66(topics):
        js(r"""const id = (this.pid++ % 60000) + 1;""")
        declare id
        parts = [new Uint8Array([id >> 8, id & 255])]
        def _cbxtlh_67(t):
            parts.push(mStr(t))
            parts.push(new Uint8Array([0]))
        topics.forEach(_cbxtlh_67)
        this.ws.send(pkt(0x82, cat(parts)))
    MkMqtt.prototype.subscribe = _cbxtlh_66
    def _cbxtlh_68(topics):
        js(r"""const id = (this.pid++ % 60000) + 1;""")
        declare id
        parts = [new Uint8Array([id >> 8, id & 255])]
        def _cbxtlh_69(t):
            parts.push(mStr(t))
        topics.forEach(_cbxtlh_69)
        this.ws.send(pkt(0xa2, cat(parts)))
    MkMqtt.prototype.unsubscribe = _cbxtlh_68
    def _cbxtlh_70(topic, payload, retain):
        this.ws.send(pkt(0x30 | (1 if retain else 0), cat([mStr(topic), mkEnc.encode(payload)])))
    MkMqtt.prototype.publish = _cbxtlh_70
    def _cbxtlh_71():
        clearInterval(this.ping)
        try:
            this.ws.send(new Uint8Array([0xe0, 0]))
        except Exception as e:
            pass
        try:
            this.ws.close()
        except Exception as e:
            pass
    MkMqtt.prototype.close = _cbxtlh_71
    # A link to every relay at once: messages go out on all live ones, and each copy is only used once!
    def MkRelay():
        this.links = []
        this.subs = {}
        this.handlers = []
        this.want = False
        this.seen = {}
        this.seenN = 0
    def _cbxtlh_72():
        if this.want:
            return
        this.want = True
        self = this
        def _cbxtlh_73(url):
            return {"url": url, "mq": None, "live": False, "tries": 0, "timer": None}
        this.links = MK_BROKERS.map(_cbxtlh_73)
        def _cbxtlh_74(L):
            self._open(L)
        this.links.forEach(_cbxtlh_74)
    def _cbxtlh_75(L):
        self = this
        clearTimeout(L.timer)
        if not this.want:
            return
        var mq
        try:
            mq = new MkMqtt(L.url, "mk_" + Math.random().toString(36).slice(2, 12), None)
            mq.connect()
        except Exception as e:
            this._retry(L)
            return
        L.mq = mq
        def _cbxtlh_76():
            if not mq.connected:
                try:
                    mq.close()
                except Exception as e:
                    pass
        giveUp = setTimeout(_cbxtlh_76, 9000)
        def _cbxtlh_77():
            clearTimeout(giveUp)
            L.live = True
            L.tries = 0
            t = Object.keys(self.subs)
            if t.length:
                mq.subscribe(t)
            def _cbxtlh_78(h):
                if h.open:
                    h.open()
            self.handlers.forEach(_cbxtlh_78)
        mq.onopen = _cbxtlh_77
        def _cbxtlh_79(topic, payload, retained):
            k = (topic + "|") + payload.slice(0, 48)
            if self.seen[k]:
                return
            self.seen[k] = 1
            js(r"""if (++self.seenN > 1500) { self.seen = {}; self.seenN = 0; }""")
            def _cbxtlh_80(h):
                if h.msg:
                    h.msg(topic, payload, retained)
            self.handlers.forEach(_cbxtlh_80)
        mq.onmessage = _cbxtlh_79
        def _cbxtlh_81():
            clearTimeout(giveUp)
            L.live = False
            if L.mq == mq:
                L.mq = None
                self._retry(L)
        mq.onclose = _cbxtlh_81
        def _cbxtlh_82():
            pass
        mq.onerror = _cbxtlh_82
    def _cbxtlh_83(L):
        if not this.want:
            return
        L.tries += 1
        self = this
        def _cbxtlh_84():
            self._open(L)
        L.timer = setTimeout(_cbxtlh_84, Math.min(30000, 1500 * L.tries))
    def _cbxtlh_85():
        this.want = False
        def _cbxtlh_86(L):
            clearTimeout(L.timer)
            if L.mq:
                var m = L.mq
                L.mq = None
                L.live = False
                try:
                    m.close()
                except Exception as e:
                    pass
        this.links.forEach(_cbxtlh_86)
    def _cbxtlh_87():
        def _cbxtlh_88(L):
            return (L.live and L.mq) and L.mq.connected
        return this.links.filter(_cbxtlh_88)
    def _cbxtlh_89(topics):
        self = this
        def _cbxtlh_90(t):
            self.subs[t] = 1
        topics.forEach(_cbxtlh_90)
        def _cbxtlh_91(L):
            try:
                L.mq.subscribe(topics)
            except Exception as e:
                pass
        this.live().forEach(_cbxtlh_91)
    def _cbxtlh_92(topic, payload, retain):
        ok = False
        def _cbxtlh_93(L):
            try:
                L.mq.publish(topic, payload, retain)
                ok = True
            except Exception as e:
                pass
        this.live().forEach(_cbxtlh_93)
        return ok
    MkRelay.prototype = {"start": _cbxtlh_72, "_open": _cbxtlh_75, "_retry": _cbxtlh_83, "stop": _cbxtlh_85, "live": _cbxtlh_87, "sub": _cbxtlh_89, "pub": _cbxtlh_92}
    def b64uEnc(bytes):
        s = ""
        cfor var i = 0; i < bytes.length; i += 0x8000:
            s += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
        return btoa(s).replace(regex("\\+", "g"), "-").replace(regex("\\/", "g"), "_").replace(regex("=+$", ""), "")
    def b64uDec(str):
        s = atob(String(str).replace(regex("-", "g"), "+").replace(regex("_", "g"), "/"))
        o = new Uint8Array(s.length)
        cfor var i = 0; i < s.length; i += 1:
            o[i] = s.charCodeAt(i)
        return o
    def mkGz(bytes, inflate):
        if (typeof(CompressionStream)) == "undefined":
            return Promise.resolve(None)
        stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip") if inflate else new CompressionStream("gzip"))
        def _cbxtlh_94(b):
            return new Uint8Array(b)
        return new Response(stream).arrayBuffer().then(_cbxtlh_94)
    # A room is "id.key": the id names the relay topic, the key (never sent anywhere) locks every message!
    def parseRoom(spec):
        m = regex("^([A-Za-z0-9_-]{6,40})\\.([A-Za-z0-9_-]{20,44})$", "").exec(String(spec or "").trim())
        if not m:
            raise new Error("Mainkey: that host room is not valid (it looks like abc123.XXXXXXXXXXXXXXXXXXXXXX)!")
        return {"id": m[1], "rawKey": b64uDec(m[2])}
    def makeRoom():
        id = b64uEnc(crypto.getRandomValues(new Uint8Array(9)))
        return (id + ".") + b64uEnc(crypto.getRandomValues(new Uint8Array(16)))
    def Sealer(room):
        this.keyP = crypto.subtle.importKey("raw", room.rawKey, "AES-GCM", False, ["encrypt", "decrypt"])
    def _cbxtlh_95(obj):
        data = mkEnc.encode(JSON.stringify(obj))
        zp = mkGz(data) if (data.length > 600) else Promise.resolve(None)
        keyP = this.keyP
        def _cbxtlh_96(z):
            flag = 0
            if z and (z.length < data.length):
                data = z
                flag = 1
            iv = crypto.getRandomValues(new Uint8Array(12))
            def _cbxtlh_97(key):
                return crypto.subtle.encrypt({"name": "AES-GCM", "iv": iv}, key, data)
            def _cbxtlh_98(ct):
                return (((flag + ".") + b64uEnc(iv)) + ".") + b64uEnc(new Uint8Array(ct))
            return keyP.then(_cbxtlh_97).then(_cbxtlh_98)
        return zp.then(_cbxtlh_96)
    Sealer.prototype.seal = _cbxtlh_95
    def _cbxtlh_99(str):
        p = String(str).split(".")
        if p.length != 3:
            return Promise.resolve(None)
        def _cbxtlh_100(key):
            return crypto.subtle.decrypt({"name": "AES-GCM", "iv": b64uDec(p[1])}, key, b64uDec(p[2]))
        def _cbxtlh_101(buf):
            data = new Uint8Array(buf)
            def _cbxtlh_102(d):
                return JSON.parse(mkDec.decode(d))
            return (mkGz(data, True) if (p[0] == "1") else Promise.resolve(data)).then(_cbxtlh_102)
        def _cbxtlh_103():
            return None
        return this.keyP.then(_cbxtlh_100).then(_cbxtlh_101).catch(_cbxtlh_103)
    Sealer.prototype.open = _cbxtlh_99
    def topics(room):
        b = ("rmk1/" + room.id) + "/"
        return {"state": b + "state", "op": b + "op", "beat": b + "beat", "ack": b + "ack"}
    # Cleans what a visitor asks for, so a page can never push junk into the host!
    def cleanValue(v):
        if (typeof(v)) == "number":
            return v if isFinite(v) else ""
        if (v is null) or (v == undefined):
            return ""
        if (typeof(v)) == "boolean":
            return "true" if v else "false"
        return String(v).slice(0, 4000)
    def cleanRecord(r, fieldsList, partial):
        out = {}
        if (not r) or ((typeof(r)) != "object"):
            return out
        def _cbxtlh_104(f):
            if not (f.id in r):
                if not partial:
                    out[f.id] = ""
                return
            v = cleanValue(r[f.id])
            if f.type == "number":
                v = "" if ((v == "") or isNaN(Number(v))) else Number(v)
            out[f.id] = v
        fieldsList.forEach(_cbxtlh_104)
        return out
    # Applies one visitor change to a document { fields, records } (returns an error message or null)!
    def applyOp(doc, op):
        if (not op) or ((typeof(op)) != "object"):
            return "That change was empty!"
        if (doc.records.length > 20000) and (op.type == "insert"):
            return "The database is full (20000 records)!"
        def _cbxtlh_105(id):
            cfor var i = 0; i < doc.records.length; i += 1:
                if String(doc.records[i].id) == String(id):
                    return i
            return -1
        find = _cbxtlh_105
        switch op.type:
            case "insert":
                js(r"""{
                var rec = cleanRecord(op.record, doc.fields, false);
                var taken = {}; doc.records.forEach(function (r) { taken[String(r.id)] = true; });
                rec.id = op.record && !isBlank(op.record.id) && !taken[String(op.record.id)] && String(op.record.id).length < 64 ? op.record.id : nextId(taken);
                doc.records.push(rec);
                return null;
            }""")
                declare rec, taken
            case "update":
                js(r"""{
                var i = find(op.id); if (i < 0) return 'That record is gone!';
                var patch = cleanRecord(op.patch, doc.fields, true);
                Object.keys(patch).forEach(function (k) { doc.records[i][k] = patch[k]; });
                return null;
            }""")
                declare i, patch
            case "remove":
                js(r"""{ var j = find(op.id); if (j < 0) return null; doc.records.splice(j, 1); return null; }""")
                declare j
            case "clear":
                doc.records = []
                return None
            case "addField":
                js(r"""{
                var label = String(op.name || '').trim().slice(0, 60), base = slug(label);
                if (!base) return 'A field needs a name!';
                if (doc.fields.length >= 60) return 'Too many fields!';
                var id = base, n = 2;
                while (doc.fields.some(function (f) { return f.id === id; })) id = base + '_' + n++;
                doc.fields.push({ id: id, name: label, type: FIELD_TYPES.indexOf(op.ftype) >= 0 ? op.ftype : 'text' });
                return null;
            }""")
                declare label, base, id, n
            case "removeField":
                js(r"""{
                if (doc.fields.length <= 1) return 'Keep at least one field!';
                var fid = String(op.id);
                doc.fields = doc.fields.filter(function (f) { return f.id !== fid; });
                doc.records.forEach(function (r) { delete r[fid]; });
                return null;
            }""")
                declare fid
        return "Unknown change!"
    # Remembers which visitor changes are already in the data, so a change that is sent twice is only made once!
    def doneList(list):
        d = {"list": list.slice(-300).map(String) if Array.isArray(list) else [], "set": {}}
        def _cbxtlh_106(k):
            d.set[k] = 1
        d.list.forEach(_cbxtlh_106)
        return d
    def doneAdd(d, k):
        if d.set[k]:
            return
        d.set[k] = 1
        d.list.push(k)
        if d.list.length > 300:
            del d.set[d.list.shift()]
    def canon(r):
        def _cbxtlh_107(k):
            return [k, r[k]]
        return JSON.stringify(Object.keys(r).sort().map(_cbxtlh_107))
    # Three-way merge: "base" is the copy both sides started from! For each record, whichever side changed it wins
    # (mine, if both did), records added on either side are kept, and fields the visitors added or removed follow along!
    def merge3(base, mine, theirs):
        if not base:
            return clone(theirs)
        def _cbxtlh_108(doc):
            m = {}
            def _cbxtlh_109(r):
                m[String(r.id)] = canon(r)
            (doc.records or []).forEach(_cbxtlh_109)
            return m
        map = _cbxtlh_108
        raw = {}
        def _cbxtlh_110(r):
            raw[(String(r.id) + "|") + canon(r)] = r
        mine.records.concat(theirs.records).forEach(_cbxtlh_110)
        B = map(base)
        M = map(mine)
        T = map(theirs)
        def _cbxtlh_111(list, id):
            def _cbxtlh_112(f):
                return f.id == id
            return list.some(_cbxtlh_112)
        has = _cbxtlh_111
        fields = clone(mine.fields)
        def _cbxtlh_113(f):
            if (not has(fields, f.id)) and (not has(base.fields, f.id)):
                fields.push(clone(f))
        theirs.fields.forEach(_cbxtlh_113)
        def _cbxtlh_114(f):
            return not (has(base.fields, f.id) and (not has(theirs.fields, f.id)))
        kept = fields.filter(_cbxtlh_114)
        if kept.length:
            fields = kept
        order = []
        seen = {}
        def _cbxtlh_115(r):
            k = String(r.id)
            if not seen[k]:
                seen[k] = 1
                order.push(k)
        mine.records.concat(theirs.records).forEach(_cbxtlh_115)
        records = []
        def _cbxtlh_116(k):
            pick = T[k] if (M[k] == B[k]) else (M[k] if (T[k] == B[k]) else (M[k] if (M[k] != undefined) else T[k]))
            if pick == undefined:
                return
            r = raw[(k + "|") + pick]
            out = {"id": r.id}
            def _cbxtlh_117(f):
                out[f.id] = r[f.id] if (f.id in r) else ""
            fields.forEach(_cbxtlh_117)
            records.push(out)
        order.forEach(_cbxtlh_116)
        return {"app": mine.app or "Radii Base", "version": mine.version or "1.0", "fields": fields, "records": records}
    # host(source, options) → Host! source is a Database, or { getDoc, setDoc } for apps with their own data!
    # options: { room: 'id.key' (or one is made), readOnly: false, onStatus(info), onChange(change), onMerge(info) }
    def host(source, options):
        options = options or {}
        if ((not hasDOM) or ((typeof(crypto)) == "undefined")) or (not crypto.subtle):
            raise new Error("Mainkey: hosting needs a modern browser (on https or localhost)!")
        spec = options.room or makeRoom()
        room = parseRoom(spec)
        T = topics(room)
        sealer = new Sealer(room)
        relay = new MkRelay()
        var getDoc
        var setDoc
        if source instanceof Database:
            def _cbxtlh_118():
                return source.toJSON()
            getDoc = _cbxtlh_118
            def _cbxtlh_119(doc):
                source._fields = doc.fields
                source._records = doc.records
                source._commit({"type": "replace", "fromVisitor": True})
            setDoc = _cbxtlh_119
        else:
            getDoc = source.getDoc
            setDoc = source.setDoc
        # The last copy this tab shared is kept, so changes made while it was closed can be merged in later!
        ls = storage()
        baseKey = "mainkey-host:" + room.id
        saved = None
        try:
            saved = JSON.parse((ls and ls.getItem(baseKey)) or "null")
        except Exception as e:
            pass
        version = (saved and saved.v) or 0
        done = doneList(saved and saved.done)
        base = saved.doc if (saved and saved.doc) else None
        visitors = {}
        timer = None
        beat = None
        stopped = False
        lastSent = ""
        ready = False
        settleTimer = None
        best = None
        def _cbxtlh_120():
            now = Date.now()
            def _cbxtlh_121(k):
                if (now - visitors[k]) > 70000:
                    del visitors[k]
            Object.keys(visitors).forEach(_cbxtlh_121)
            return {"room": spec, "relays": relay.live().length, "visitors": Object.keys(visitors).length, "readOnly": not (not h.readOnly), "version": version}
        info = _cbxtlh_120
        def _cbxtlh_122():
            if (typeof(options.onStatus)) == "function":
                try:
                    options.onStatus(info())
                except Exception as e:
                    pass
        status = _cbxtlh_122
        def _cbxtlh_123():
            d = getDoc()
            return {"app": d.app or "Radii Base", "version": d.version or "1.0", "fields": d.fields, "records": d.records}
        snapshot = _cbxtlh_123
        def _cbxtlh_124(doc):
            base = clone(doc)
            if ls:
                try:
                    ls.setItem(baseKey, JSON.stringify({"v": version, "doc": base, "done": done.list}))
                except Exception as e:
                    pass
        remember = _cbxtlh_124
        def _cbxtlh_125():
            if stopped or (not ready):
                return
            doc = clone(snapshot())
            body = {"t": "state", "v": version, "ro": not (not h.readOnly), "by": "host", "at": Date.now(), "done": done.list.slice(), "doc": doc}
            def _cbxtlh_126(sealed):
                if stopped:
                    return
                if sealed.length > 900000:
                    if options.onStatus:
                        options.onStatus(Object.assign(info(), {"error": "This database is too big to host (keep it under about 1 MB)!"}))
                    return
                lastSent = sealed
                relay.pub(T.state, sealed, True)
                # (kept by the relays, so the data is there even while this tab is closed)
                remember(doc)
            sealer.seal(body).then(_cbxtlh_126)
        broadcast = _cbxtlh_125
        # take in a copy that visitors changed while this tab was away
        def _cbxtlh_127(m):
            merged = merge3(base, snapshot(), normalize(m.doc))
            setDoc(merged)
            def _cbxtlh_128(k):
                doneAdd(done, String(k))
            (m.done or []).forEach(_cbxtlh_128)
            version = Math.max(version, m.v or 0)
            if (typeof(options.onMerge)) == "function":
                try:
                    options.onMerge({"version": m.v, "at": m.at, "records": merged.records.length})
                except Exception as e:
                    pass
        mergeIn = _cbxtlh_127
        # Before sending anything, look at the copy the relays kept: visitors may have changed it while this tab was closed!
        def _cbxtlh_129():
            if ready or stopped:
                return
            ready = True
            if best and (best.v > version):
                try:
                    mergeIn(best)
                except Exception as e:
                    pass
            version += 1
            broadcast()
            status()
        settle = _cbxtlh_129
        def _cbxtlh_130():
            # tell the host its data changed (call this after your own edits)!
            version += 1
            clearTimeout(timer)
            timer = setTimeout(broadcast, 120)
        def _cbxtlh_131(ro):
            h.readOnly = not (not ro)
            h.changed()
            status()
        def _cbxtlh_132():
            stopped = True
            clearInterval(beat)
            clearTimeout(settleTimer)
            relay.stop()
            status()
        def _cbxtlh_133(src):
            return ((("<div data-mainkey=\"" + escapeHtml(src or "database.kb")) + "\" data-mainkey-host=\"") + spec) + "\"></div>"
        h = {"room": spec, "readOnly": not (not options.readOnly), "changed": _cbxtlh_130, "setReadOnly": _cbxtlh_131, "info": info, "stop": _cbxtlh_132, "link": _cbxtlh_133}
        def _cbxtlh_134():
            def _cbxtlh_135(x):
                relay.pub(T.beat, x, False)
            sealer.seal({"t": "beat", "by": "host", "v": version, "ro": not (not h.readOnly), "at": Date.now()}).then(_cbxtlh_135)
        sendBeat = _cbxtlh_134
        def _cbxtlh_136():
            if not ready:
                if not settleTimer:
                    settleTimer = setTimeout(settle, 3000)
            else:
                broadcast()
            sendBeat()
            status()
        def _cbxtlh_137(topic, payload):
            if topic == T.state:
                def _cbxtlh_138(m):
                    if ((((not m) or stopped) or (m.t != "state")) or (not m.doc)) or (not (m.v > version)):
                        return
                    if not ready:
                        if (not best) or (m.v > best.v):
                            best = m
                        return
                    # a visitor stood in for a moment (say, while this tab was reconnecting): take their changes too
                    if m.by != "host":
                        try:
                            mergeIn(m)
                        except Exception as e:
                            return
                        version += 1
                        broadcast()
                sealer.open(payload).then(_cbxtlh_138)
                return
            if topic != T.op:
                return
            def _cbxtlh_139(m):
                if (not m) or stopped:
                    return
                if m.from:
                    visitors[String(m.from).slice(0, 40)] = Date.now()
                if m.t == "hello":
                    sendBeat()
                    if ready:
                        broadcast()
                    status()
                    return
                if (m.t != "op") or (not ready):
                    return
                # (not ready yet: the visitor sends it again in a moment)
                k = (String(m.from) + ":") + m.rid
                err = None
                if done.set[k]:
                    broadcast()
                else:
                    # (already made: send the data again so the visitor sees it)
                    err = "This database is read-only (the host only lets visitors look)!" if h.readOnly else None
                    if not err:
                        var doc = getDoc()
                        var work = {"fields": clone(doc.fields), "records": clone(doc.records), "app": doc.app, "version": doc.version}
                        err = applyOp(work, m.op)
                        if not err:
                            setDoc(work)
                            doneAdd(done, k)
                            version += 1
                            broadcast()
                            if (typeof(options.onChange)) == "function":
                                try:
                                    options.onChange(m.op)
                                except Exception as e:
                                    pass
                def _cbxtlh_140(x):
                    relay.pub(T.ack, x, False)
                sealer.seal({"t": "ack", "to": m.from, "rid": m.rid, "ok": not err, "err": err, "v": version, "nv": 1}).then(_cbxtlh_140)
                status()
            sealer.open(payload).then(_cbxtlh_139)
        relay.handlers.push({"open": _cbxtlh_136, "msg": _cbxtlh_137})
        relay.sub([T.op, T.state])
        relay.start()
        def _cbxtlh_141():
            sendBeat()
            status()
        beat = setInterval(_cbxtlh_141, 10000)
        return h
    # A visitor's Database follows the shared copy: reads come from it, changes go to the host!
    # When no host is around, the visitor with the smallest id stands in for it, so the database always works!
    def attachRemote(db, spec):
        room = parseRoom(spec)
        T = topics(room)
        sealer = new Sealer(room)
        relay = new MkRelay()
        me = "v" + Math.random().toString(36).slice(2, 10)
        rid = 0
        ls = storage()
        cacheKey = "mainkey-hosted:" + room.id
        cache = None
        try:
            cache = JSON.parse((ls and ls.getItem(cacheKey)) or "null")
        except Exception as e:
            pass
        # the shared copy ("auth"), plus this visitor's changes that are still on their way ("pending")
        auth = {"v": 0, "ro": False, "done": doneList(), "doc": {"fields": clone(db._fields), "records": clone(db._records)}}
        if cache and cache.doc:
            try:
                var c = normalize(cache.doc)
                auth = {"v": cache.v or 0, "ro": not (not cache.ro), "done": doneList(cache.done), "doc": {"fields": c.fields, "records": c.records}}
            except Exception as e:
                pass
        def _cbxtlh_142(p):
            return (p and p.k) and p.op
        pending = cache.pending.filter(_cbxtlh_142) if (cache and Array.isArray(cache.pending)) else []
        hostSeen = 0
        openedAt = 0
        peers = {}
        standIn = False
        lastVbeat = 0
        db._persist = False
        # (the shared copy is kept below, per room)
        db.remote = {"state": "connecting", "readOnly": auth.ro, "room": room.id, "error": "", "version": auth.v, "standIn": False}
        def _cbxtlh_143(st):
            if db.remote.state == st:
                return
            db.remote.state = st
            db._emit({"type": "remote", "state": st}, False)
        setState = _cbxtlh_143
        def _cbxtlh_144():
            if not ls:
                return
            try:
                ls.setItem(cacheKey, JSON.stringify({"v": auth.v, "ro": auth.ro, "done": auth.done.list, "doc": auth.doc, "pending": pending}))
            except Exception as e:
                pass
        saveCache = _cbxtlh_144
        def _cbxtlh_145(quiet):
            work = {"fields": clone(auth.doc.fields), "records": clone(auth.doc.records)}
            def _cbxtlh_146(p):
                applyOp(work, p.op)
            pending.forEach(_cbxtlh_146)
            db._fields = work.fields
            db._records = work.records
            db.remote.readOnly = auth.ro
            db.remote.version = auth.v
            if not quiet:
                db._emit({"type": "sync", "fromHost": True}, False)
        show = _cbxtlh_145
        # a change counts as made once it shows up in the shared copy
        def _cbxtlh_147():
            def _cbxtlh_148(p):
                return not auth.done.set[p.k]
            pending = pending.filter(_cbxtlh_148)
            saveCache()
            show()
        settled = _cbxtlh_147
        def _cbxtlh_149():
            return {"app": "Radii Base", "version": "1.0", "fields": auth.doc.fields, "records": auth.doc.records}
        docOut = _cbxtlh_149
        def _cbxtlh_150(retain):
            def _cbxtlh_151(x):
                if x.length <= 900000:
                    relay.pub(T.state, x, retain)
            sealer.seal({"t": "state", "v": auth.v, "ro": auth.ro, "by": me, "at": Date.now(), "done": auth.done.list.slice(), "doc": docOut()}).then(_cbxtlh_151)
        publishState = _cbxtlh_150
        def _cbxtlh_152(m):
            i = -1
            def _cbxtlh_153(p, j):
                if (p.from == m.to) and (p.rid == m.rid):
                    i = j
            pending.forEach(_cbxtlh_153)
            if i < 0:
                return
            if not m.ok:
                pending.splice(i, 1)
                db.remote.error = m.err or "The host said no!"
                settled()
            elif not m.nv:
                pending.splice(i, 1)
                settled()
        onAck = _cbxtlh_152
        # While no host is around, the stand-in makes everyone's changes and leaves the result on the relays!
        def _cbxtlh_154(m):
            k = (String(m.from) + ":") + m.rid
            err = None
            if auth.done.set[k]:
                publishState(False)
                return
            if auth.ro:
                err = "This database is read-only (the host only lets visitors look)!"
            else:
                var work = {"fields": clone(auth.doc.fields), "records": clone(auth.doc.records)}
                err = applyOp(work, m.op)
                if not err:
                    auth.doc = work
                    auth.v += 1
                    doneAdd(auth.done, k)
                    publishState(True)
            if err:
                var ack = {"t": "ack", "to": m.from, "rid": m.rid, "ok": False, "err": err, "nv": 1}
                if m.from == me:
                    onAck(ack)
                def _cbxtlh_155(x):
                    relay.pub(T.ack, x, False)
                sealer.seal(ack).then(_cbxtlh_155)
            settled()
        standOp = _cbxtlh_154
        def _cbxtlh_156(p):
            p.at = Date.now()
            if standIn:
                standOp(p)
                return
            def _cbxtlh_157(x):
                relay.pub(T.op, x, False)
            sealer.seal({"t": "op", "from": p.from, "rid": p.rid, "op": p.op}).then(_cbxtlh_157)
        sendOp = _cbxtlh_156
        def _cbxtlh_158(op):
            if db.remote.readOnly:
                db.remote.error = "This database is read-only!"
                db._emit({"type": "remote", "state": db.remote.state, "error": db.remote.error}, False)
                raise new Error("Mainkey: this hosted database is read-only!")
            js(r"""var p = { k: me + ':' + (++rid), from: me, rid: rid, op: op, at: 0 };""")
            declare p
            pending.push(p)
            saveCache()
            sendOp(p)
        send = _cbxtlh_158
        # every change is tried here first (so it shows at once), then sent; the shared copy replaces it
        def _cbxtlh_159(name, toOp):
            orig = db[name]
            def _cbxtlh_160():
                args = arguments
                if db.remote.readOnly:
                    send(None)
                # (throws: read-only)
                res = orig.apply(db, args)
                op = toOp.apply(None, [res].concat([].slice.call(args)))
                if op:
                    send(op)
                return res
            db[name] = _cbxtlh_160
        wrap = _cbxtlh_159
        def _cbxtlh_161(res):
            return {"type": "insert", "record": res}
        wrap("insert", _cbxtlh_161)
        def _cbxtlh_162(res, id, patch):
            return {"type": "update", "id": id, "patch": patch} if res else None
        wrap("update", _cbxtlh_162)
        def _cbxtlh_163(res, id):
            return {"type": "remove", "id": id} if res else None
        wrap("remove", _cbxtlh_163)
        def _cbxtlh_164():
            return {"type": "clear"}
        wrap("clear", _cbxtlh_164)
        def _cbxtlh_165(res, name, type):
            return {"type": "addField", "name": name, "ftype": type}
        wrap("addField", _cbxtlh_165)
        def _cbxtlh_166(res, id):
            return {"type": "removeField", "id": id} if res else None
        wrap("removeField", _cbxtlh_166)
        def _cbxtlh_167():
            def _cbxtlh_168(x):
                relay.pub(T.op, x, False)
            sealer.seal({"t": "hello", "from": me}).then(_cbxtlh_168)
        hello = _cbxtlh_167
        def _cbxtlh_169():
            lastVbeat = Date.now()
            def _cbxtlh_170(x):
                relay.pub(T.beat, x, False)
            sealer.seal({"t": "vbeat", "from": me}).then(_cbxtlh_170)
        vbeat = _cbxtlh_169
        def _cbxtlh_171():
            pending = []
            db.remote.error = ""
            saveCache()
            show()
            hello()
        db.revert = _cbxtlh_171
        def _cbxtlh_172():
            now = Date.now()
            def _cbxtlh_173(k):
                if (now - peers[k]) > 15000:
                    del peers[k]
            Object.keys(peers).forEach(_cbxtlh_173)
            hostHere = (now - hostSeen) < 25000
            connected = relay.live().length > 0
            settledIn = openedAt and ((now - openedAt) > 5000)
            was = standIn
            def _cbxtlh_174(id):
                return id > me
            def _cbxtlh_175(id):
                return id > me
            standIn = not (not (((connected and (not hostHere)) and settledIn) and Object.keys(peers).every(_cbxtlh_175)))
            db.remote.standIn = standIn
            if standIn and (not was):
                if not auth.v:
                    auth.v = 1
                publishState(True)
                # (refreshes the relays' copy, in case one of them forgot it)
                pending.slice().forEach(standOp)
            setState(("offline" if openedAt else "connecting") if (not connected) else ("live" if hostHere else ("shared" if settledIn else "connecting")))
            if (connected and (not hostHere)) and ((now - lastVbeat) > 4000):
                vbeat()
            # changes still on their way are sent again (a host or a stand-in may have just turned up)
            if (not standIn) and connected:
                def _cbxtlh_176(p):
                    if (now - (p.at or 0)) > 4000:
                        sendOp(p)
                pending.forEach(_cbxtlh_176)
        tick = _cbxtlh_172
        def _cbxtlh_177():
            if not openedAt:
                openedAt = Date.now()
            hello()
            vbeat()
        def _cbxtlh_178(topic, payload, retained):
            if (((topic != T.state) and (topic != T.beat)) and (topic != T.ack)) and (topic != T.op):
                return
            def _cbxtlh_179(m):
                if not m:
                    return
                if m.t == "beat":
                    hostSeen = Date.now()
                    if auth.ro != (not (not m.ro)):
                        auth.ro = not (not m.ro)
                        saveCache()
                        show()
                    setState("live")
                    return
                if m.t == "vbeat":
                    if m.from and (m.from != me):
                        peers[String(m.from).slice(0, 40)] = Date.now()
                    return
                if m.t == "hello":
                    if hostSeen and ((Date.now() - hostSeen) < 25000):
                        return
                    vbeat()
                    if standIn:
                        publishState(False)
                    return
                if m.t == "op":
                    if standIn:
                        standOp(m)
                    return
                if m.t == "ack":
                    onAck(m)
                    return
                if (m.t == "state") and m.doc:
                    var fromHost = (m.by == "host") or (not m.by)
                    if fromHost and (not retained):
                        hostSeen = Date.now()
                    if m.by == me:
                        return
                    if not (((m.v > auth.v) or ((m.v == auth.v) and m.by)) or ((not m.by) and (not retained))):
                        return
                    try:
                        var n = normalize(m.doc)
                        auth = {"v": m.v or 0, "ro": not (not m.ro), "done": doneList(m.done) if m.done else auth.done, "doc": {"fields": n.fields, "records": n.records}}
                        db.remote.error = ""
                        settled()
                    except Exception as e:
                        pass
            sealer.open(payload).then(_cbxtlh_179)
        relay.handlers.push({"open": _cbxtlh_177, "msg": _cbxtlh_178})
        if cache and cache.doc:
            show(True)
        # (the last shared copy shows at once, even with no internet)
        relay.sub([T.state, T.beat, T.ack, T.op])
        relay.start()
        setInterval(tick, 2000)
        return db
    def _cbxtlh_180():
        return makeRoom()
    def _cbxtlh_181(text):
        return parseKB(text).then(normalize)
    Mainkey = {"version": VERSION, "host": host, "makeRoom": _cbxtlh_180, "load": load, "mount": mount, "scan": scan, "parse": _cbxtlh_181, "Database": Database}
    root.Mainkey = Mainkey
    if ((typeof(module)) != "undefined") and module.exports:
        module.exports = Mainkey
    if hasDOM:
        if document.readyState == "loading":
            def _cbxtlh_182():
                scan()
            document.addEventListener("DOMContentLoaded", _cbxtlh_182)
        else:
            def _cbxtlh_183():
                scan()
            setTimeout(_cbxtlh_183, 0)
_cbxtlh_1(globalThis if ((typeof(globalThis)) != "undefined") else this)
