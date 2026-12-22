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
def fn_root_xtlh(root):
    use strict
    VERSION = "1.1.0"
    YAML_CDN = "https://cdnjs.cloudflare.com/ajax/libs/js-yaml/4.1.0/js-yaml.min.js"
    FIELD_TYPES = ["text", "number", "tag"]
    STORE_PREFIX = "mainkey-live:"
    hasDOM = typeof(document) != "undefined"
    registry = {}
    # storage key -> Promise<Database>, so widgets share one live db!
    yamlPromise = None
    # ---------- small helpers ----------
    def escapeHtml(s):
        return String("" if s == undefined or s is null else s).replace(regex(r"&", "g"), "&amp;").replace(regex(r"<", "g"), "&lt;").replace(regex(r">", "g"), "&gt;").replace(regex(r'"', "g"), "&quot;").replace(regex(r"'", "g"), "&#39;")
    def clone(v):
        return JSON.parse(JSON.stringify(v))
    # FNV-1a hash: tells us when the site owner publishes a new .kb file!
    def hash(str):
        h = 0x811c9dc5
        cfor var i = 0; i < str.length; i += 1:
            h ^= str.charCodeAt(i)
            h = Math.imul(h, 0x01000193) >>> 0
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
        s = String("" if v == undefined or v is null else v)
        return "\"" + s.replace(regex(r'"', "g"), "\"\"") + "\"" if regex(r'[",\n\r]', "").test(s) else s
    def slug(name):
        return String(name).toLowerCase().replace(regex(r"\s+", "g"), "_").replace(regex(r"[^a-z0-9_]", "g"), "")
    def isBlank(v):
        return v == undefined or v is null or v == ""
    def loadYaml():
        if root.jsyaml:
            return Promise.resolve(root.jsyaml)
        if yamlPromise:
            return yamlPromise
        def fn_resolve(resolve, reject):
            if not hasDOM:
                return reject(Error("Mainkey: YAML .kb files need js-yaml (set globalThis.jsyaml) outside the browser!"))
            s = document.createElement("script")
            s.src = YAML_CDN
            def onload_2():
                resolve(root.jsyaml) if root.jsyaml else reject(Error("Mainkey: js-yaml loaded but jsyaml is missing!"))
            s.onload = onload_2
            def onerror_2():
                yamlPromise = None
                reject(Error("Mainkey: could not load js-yaml to read this YAML .kb file! Add js-yaml to the page, or export the file as JSON!"))
            s.onerror = onerror_2
            document.head.appendChild(s)
        yamlPromise = Promise(fn_resolve)
        return yamlPromise
    # ---------- parsing & normalizing ----------
    def parseKB(text):
        t = String(text).replace(regex(r"^\uFEFF", ""), "").trim()
        if not t:
            return Promise.reject(Error("Mainkey: the .kb file is empty!"))
        if t.charAt(0) == "{":
            try:
                return Promise.resolve(JSON.parse(t))
            except Exception as e:
                # not JSON, try YAML!
                pass
        def then_y(y):
            return y.load(t)
        return loadYaml().then(then_y)
    def normalize(doc):
        if not doc or typeof(doc) != "object":
            raise Error("Mainkey: this is not a Mainkey database!")
        if not Array.isArray(doc.fields) or not Array.isArray(doc.records):
            raise Error("Mainkey: a .kb file needs \"fields\" and \"records\" lists!")
        seen = {}
        fields = []
        def each_f(f):
            if not f or typeof(f) != "object":
                return
            id = String(slug(f.name or "") if isBlank(f.id) else f.id)
            if not id or seen[id]:
                return
            seen[id] = True
            fields.push({"id": id, "name": String(id if isBlank(f.name) else f.name), "type": f.type if FIELD_TYPES.indexOf(f.type) >= 0 else "text"})
        doc.fields.forEach(each_f)
        if fields.length == 0:
            raise Error("Mainkey: the database has no fields!")
        ids = {}
        records = []
        def each_r(r):
            if not r or typeof(r) != "object" or Array.isArray(r):
                return
            rec = clone(r)
            if isBlank(rec.id) or ids[String(rec.id)]:
                rec.id = nextId(ids)
            ids[String(rec.id)] = True
            records.push(rec)
        doc.records.forEach(each_r)
        return {"app": doc.app or "Radii Base", "version": String(doc.version or "1.0"), "fields": fields, "records": records}
    idCounter = 0
    def nextId(taken):
        id = Date.now() * 100 + (idCounter++) % 100
        while taken[String(id)]:
            id += 1
        return id
    def readSource(source):
        if source and typeof(source) == "object":
            return Promise.resolve({"doc": source, "text": JSON.stringify(source)})
        src = String(source or "")
        if not src:
            return Promise.reject(Error("Mainkey: no database source given!"))
        if src.charAt(0) == "#":
            # Inline data: <script type="application/json" id="my-db">…</script>
            var el = document.querySelector(src) if hasDOM else None
            if not el:
                return Promise.reject(Error("Mainkey: no element matches " + src + "!"))
            var inline = el.textContent or ""
            def then_doc(doc):
                return {"doc": doc, "text": inline}
            return parseKB(inline).then(then_doc)
        if typeof(fetch) != "function":
            return Promise.reject(Error("Mainkey: fetch() is not available here!"))
        def then_res(res):
            if not res.ok:
                raise Error("Mainkey: could not load " + src + " (HTTP " + res.status + ")!")
            return res.text()
        def then_2():
            local_ = hasDOM and root.location and root.location.protocol == "file:"
            raise Error("Mainkey: could not load " + src + "!" + (" Pages opened straight from your disk cannot fetch files, so serve the folder from a website (or use the one-file HTML export)!" if local_ else ""))
        def then_text(text):
            def then_doc_2(doc):
                return {"doc": doc, "text": text}
            return parseKB(text).then(then_doc_2)
        return fetch(src, {"cache": "no-cache"}).then(then_res, then_2).then(then_text)
    def storeKeyFor(source, options):
        if options.key:
            return STORE_PREFIX + options.key
        if source and typeof(source) == "object":
            return None
        # objects have no stable name!
        src = String(source)
        if src.charAt(0) != "#" and hasDOM:
            try:
                src = URL(src, document.baseURI).href
            except Exception as e:
                pass
        elif hasDOM and root.location:
            src = root.location.pathname + src
        return STORE_PREFIX + src
    # ---------- the Database ----------
    @function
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
        this._persist = meta.persist and not not meta.storeKey
        this._listeners = []
        this._onChange = meta.onChange
        this.source = meta.source
        this.edited = not not meta.edited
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
        regKey = storeKey + ("" if persist else "#nopersist") + ("#host=" + options.host if options.host else "") if storeKey else None
        if regKey and registry[regKey]:
            return registry[regKey]
        def then_got(got):
            original = normalize(got.doc)
            base = hash(JSON.stringify(original))
            state = clone(original)
            edited = False
            ls = persist and storeKey and storage()
            if ls:
                try:
                    var saved = JSON.parse(ls.getItem(storeKey) or "null")
                    if saved and saved.base == base:
                        var n = normalize(saved)
                        state.fields = n.fields
                        state.records = n.records
                        edited = True
                    elif saved:
                        ls.removeItem(storeKey)
                        # the site published a new file, start fresh!
                except Exception as e:
                    pass
            db = new Database(state, {"original": original, "base": base, "storeKey": storeKey, "persist": persist, "onChange": options.onChange, "source": source if typeof(source) == "string" else None, "edited": edited})
            if options.host:
                attachRemote(db, options.host)
            # (a hosted database: the host tab is the server!)
            return db
        p = readSource(source).then(then_got)
        if regKey:
            registry[regKey] = p
            def on_error():
                del registry[regKey]
            p.catch(on_error)
        return p
    # ---------- the widget ----------
    CSS = [".mk-live{--mk-accent:#a305ff;--mk-accent-2:#c45eff;--mk-ink:#1e293b;--mk-muted:#64748b;--mk-line:rgba(163,5,255,.18);", "font-family:\"JetBrains Mono\",ui-monospace,\"Segoe UI\",monospace;font-size:13px;color:var(--mk-ink);box-sizing:border-box;", "background:linear-gradient(180deg,#fff 0%,#f6e6ff 100%);border:1px solid var(--mk-line);border-radius:14px;", "box-shadow:0 10px 30px rgba(40,0,70,.15);padding:12px;display:flex;flex-direction:column;gap:10px;position:relative;text-align:left}", ".mk-live *,.mk-live *::before,.mk-live *::after{box-sizing:border-box}", ".mk-live [hidden]{display:none!important}", ".mk-live.mk-ro [data-act=\"add\"],.mk-live.mk-ro [data-act=\"edit\"],.mk-live.mk-ro [data-act=\"del\"],.mk-live.mk-ro [data-act=\"ask-del\"],.mk-live.mk-ro [data-act=\"dup\"],.mk-live.mk-ro [data-act=\"revert\"]{display:none!important}", ".mk-title{margin:0 2px;font-size:16px;font-weight:800;color:var(--mk-accent)}", ".mk-bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center}", ".mk-search{flex:1 1 180px;min-width:0;font:inherit;color:inherit;background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:7px 10px;outline:none}", ".mk-search:focus,.mk-input:focus{border-color:var(--mk-accent);box-shadow:0 0 0 3px rgba(163,5,255,.15)}", ".mk-count{font-size:11px;color:var(--mk-muted);white-space:nowrap}", ".mk-btn{font:inherit;font-size:12px;font-weight:700;color:var(--mk-ink);background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:6px 10px;cursor:pointer;white-space:nowrap}", ".mk-btn:hover{border-color:var(--mk-accent)}", ".mk-btn.mk-primary,.mk-btn[aria-pressed=\"true\"]{color:#fff;border-color:transparent;background:linear-gradient(180deg,var(--mk-accent-2),var(--mk-accent));box-shadow:0 3px 10px rgba(163,5,255,.35)}", ".mk-btn.mk-danger{color:#b91c1c;border-color:rgba(239,68,68,.4)}", ".mk-seg{display:inline-flex;gap:4px}", ".mk-menu-wrap{position:relative}", ".mk-menu{position:absolute;right:0;top:calc(100% + 4px);z-index:20;background:#fff;border:1px solid var(--mk-line);border-radius:10px;box-shadow:0 10px 25px rgba(40,0,70,.2);padding:4px;display:flex;flex-direction:column;min-width:190px}", ".mk-menu button{font:inherit;font-size:12px;text-align:left;background:none;border:0;border-radius:6px;padding:7px 10px;cursor:pointer;color:var(--mk-ink)}", ".mk-menu button:hover{background:rgba(163,5,255,.1)}", ".mk-body{overflow:auto;max-height:var(--mk-height,none);border-radius:10px}", ".mk-table{width:100%;border-collapse:collapse;background:#fff;border-radius:10px;overflow:hidden}", ".mk-table th{background:linear-gradient(180deg,var(--mk-accent-2),var(--mk-accent));color:#fff;font-size:12px;text-align:left;padding:8px 10px;white-space:nowrap}", ".mk-table th button{all:unset;cursor:pointer;display:block;width:100%}", ".mk-table th button:focus-visible{outline:2px solid #fff;outline-offset:2px}", ".mk-table td{padding:7px 10px;border-bottom:1px solid var(--mk-line);vertical-align:top;overflow-wrap:anywhere}", ".mk-table tr:last-child td{border-bottom:0}", ".mk-table td.mk-num{text-align:right;font-variant-numeric:tabular-nums}", ".mk-acts{white-space:nowrap;text-align:right;width:1%}", ".mk-icon{font:inherit;background:none;border:0;cursor:pointer;padding:2px 4px;border-radius:5px}", ".mk-icon:hover{background:rgba(163,5,255,.12)}", ".mk-cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:10px}", ".mk-card{background:#fff;border:1px solid var(--mk-line);border-radius:12px;padding:12px;display:flex;flex-direction:column;gap:5px;box-shadow:0 3px 10px rgba(40,0,70,.06)}", ".mk-card-title{font-weight:800;font-size:14px;overflow-wrap:anywhere}", ".mk-card-row{font-size:11px;color:var(--mk-muted);overflow-wrap:anywhere}", ".mk-card-row strong{color:var(--mk-ink)}", ".mk-card .mk-acts{text-align:left;margin-top:4px}", ".mk-tag{display:inline-block;white-space:nowrap;font-size:11px;font-weight:700;padding:2px 8px;border-radius:999px;color:hsl(var(--h),70%,30%);background:hsl(var(--h),85%,92%);border:1px solid hsl(var(--h),60%,80%)}", ".mk-empty{padding:22px;text-align:center;color:var(--mk-muted);background:#fff;border-radius:10px}", ".mk-stats{font-size:11px;color:var(--mk-muted)}", ".mk-error{padding:14px;border-radius:10px;background:#fff1f2;color:#9f1239;border:1px solid #fecdd3;font-size:13px}", ".mk-modal{position:fixed;inset:0;z-index:2147483000;background:rgba(15,0,30,.45);display:flex;align-items:center;justify-content:center;padding:16px}", ".mk-dialog{width:min(420px,100%);max-height:90vh;overflow:auto;background:linear-gradient(180deg,#fff,#f6e6ff);border-radius:14px;padding:16px;box-shadow:0 20px 50px rgba(0,0,0,.35);display:flex;flex-direction:column;gap:10px}", ".mk-dialog h3{margin:0;font-size:15px;color:var(--mk-accent)}", ".mk-label{display:flex;flex-direction:column;gap:4px;font-size:11px;font-weight:700;color:var(--mk-muted)}", ".mk-input{font:inherit;font-size:13px;color:var(--mk-ink);background:#fff;border:1px solid var(--mk-line);border-radius:8px;padding:7px 10px;outline:none}", ".mk-dialog-acts{display:flex;flex-wrap:wrap;gap:8px;justify-content:flex-end}", ".mk-dialog-acts .mk-danger{margin-right:auto}", ".mk-confirm{font-size:12px;color:#9f1239}"].join("\n")
    def injectCSS():
        if not hasDOM or document.getElementById("mainkey-live-css"):
            return
        s = document.createElement("style")
        s.id = "mainkey-live-css"
        s.textContent = CSS
        (document.head or document.documentElement).appendChild(s)
    def tagHue(v):
        h = 0
        s = String(v)
        cfor var i = 0; i < s.length; i += 1:
            h = (h * 31 + s.charCodeAt(i)) % 360
        return h
    def round(n):
        return Math.round(n * 100) / 100
    def attrBool(v, dflt):
        if v == undefined or v is null:
            return dflt
        return not regex(r"^(false|0|no|off)$", "i").test(String(v).trim())
    @function
    def Widget(el, db, opts):
        this.el = el
        this.db = db
        this.opts = opts
        this.view = "cards" if opts.view == "cards" else "table"
        this.search = ""
        this.sort = None
        this.dir = "asc"
        this.editing = None
        # null = closed, '' = new record, otherwise a record id!
        this._build()
        self = this
        def subscribe_fn():
            self.render()
        this._unsub = db.subscribe(subscribe_fn)
        this.render()
    @function
    def _build_2():
        o = this.opts
        el = this.el
        el.classList.add("mk-live")
        if o.accent:
            js(r"""el.style.setProperty('--mk-accent', o.accent), el.style.setProperty('--mk-accent-2', o.accent);""")
        if o.height:
            el.style.setProperty("--mk-height", o.height + "px" if regex(r"^\d+$", "").test(String(o.height)) else o.height)
        el.innerHTML = ("<h2 class=\"mk-title\">" + escapeHtml(o.title) + "</h2>" if o.title else "") + "<div class=\"mk-bar\">" + ("<input class=\"mk-search\" type=\"search\" placeholder=\"Search records!\" aria-label=\"Search records\">" if o.search else "") + "<span class=\"mk-count\" aria-live=\"polite\"></span>" + "<span class=\"mk-seg\" role=\"group\" aria-label=\"View\">" + "<button type=\"button\" class=\"mk-btn\" data-act=\"view\" data-view=\"table\">Table</button>" + "<button type=\"button\" class=\"mk-btn\" data-act=\"view\" data-view=\"cards\">Cards</button>" + "</span>" + ("<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"add\">+ Add</button>" if o.editable else "") + ("<span class=\"mk-menu-wrap\"><button type=\"button\" class=\"mk-btn\" data-act=\"menu\" aria-haspopup=\"true\" aria-expanded=\"false\" title=\"More\">⋯</button>" + "<div class=\"mk-menu\" hidden>" + ("<button type=\"button\" data-act=\"dl-kb\">Download .kb</button><button type=\"button\" data-act=\"dl-csv\">Download .csv</button>" if o.downloads else "") + ("<button type=\"button\" data-act=\"revert\">Undo all my changes</button>" if o.editable else "") + "</div></span>" if o.downloads or o.editable else "") + "</div>" + "<div class=\"mk-body\"></div>" + "<div class=\"mk-stats\"></div>" + "<div class=\"mk-modal\" hidden></div>"
        def __2(sel):
            return el.querySelector(sel)
        this.$ = __2
        self = this
        def _on_click(e):
            self._click(e)
        this._onClick = _on_click
        def _on_input(e):
            if e.target.classList.contains("mk-search"):
                self.search = e.target.value
                self.render()
        this._onInput = _on_input
        def _on_key(e):
            if e.key == "Escape":
                self._closeMenu()
                if self.editing is not null:
                    self._closeForm()
        this._onKey = _on_key
        def _on_doc_click(e):
            if not el.contains(e.target):
                self._closeMenu()
        this._onDocClick = _on_doc_click
        def _on_submit(e):
            e.preventDefault()
            self._saveForm()
        this._onSubmit = _on_submit
        el.addEventListener("click", this._onClick)
        el.addEventListener("input", this._onInput)
        el.addEventListener("keydown", this._onKey)
        el.addEventListener("submit", this._onSubmit)
        document.addEventListener("click", this._onDocClick)
    @function
    def render_2():
        db = this.db
        rows = db.query({"search": this.search, "sort": this.sort, "dir": this.dir})
        fields = db.fields
        self = this
        def each_b(b):
            b.setAttribute("aria-pressed", String(b.getAttribute("data-view") == self.view))
        this.el.querySelectorAll("[data-act=\"view\"]").forEach(each_b)
        this.$(".mk-count").textContent = (db.count + (" record" if db.count == 1 else " records") if rows.length == db.count else rows.length + " of " + db.count + " records") + (" · " + ({"live": "● live (hosted)", "shared": "● live (shared)", "away": "host away: last shared copy", "waiting": "waiting for the host…", "offline": "offline: your changes are sent when you are back", "connecting": "connecting…"}[db.remote.state] or db.remote.state) + (" · read-only" if db.remote.readOnly else "") + (" · " + db.remote.error if db.remote.error else "") if db.remote else "")
        this.el.classList.toggle("mk-ro", not not (db.remote and db.remote.readOnly))
        body = this.$(".mk-body")
        if rows.length == 0:
            body.innerHTML = "<div class=\"mk-empty\">" + ("No records yet!" + (" Click + Add to make one!" if this.opts.editable else "") if db.count == 0 else "No matching records! Try a different search!") + "</div>"
        else:
            body.innerHTML = this._cards(rows, fields) if this.view == "cards" else this._table(rows, fields)
        this._stats(rows, fields)
        if this.editing is not null and this.editing != "" and this.editing != "__revert__" and not db.get(this.editing):
            this._closeForm()
    def _cell_2(rec, f):
        v = rec[f.id]
        if isBlank(v):
            return ""
        if f.type == "tag":
            return "<span class=\"mk-tag\" style=\"--h:" + tagHue(v) + "\">" + escapeHtml(v) + "</span>"
        if typeof(v) == "object":
            return escapeHtml(JSON.stringify(v))
        return escapeHtml(v)
    @function
    def _actions_2(id):
        if not this.opts.editable:
            return ""
        i = escapeHtml(id)
        return "<span class=\"mk-acts\">" + "<button type=\"button\" class=\"mk-icon\" data-act=\"edit\" data-id=\"" + i + "\" title=\"Edit\" aria-label=\"Edit\">✏️</button>" + "<button type=\"button\" class=\"mk-icon\" data-act=\"dup\" data-id=\"" + i + "\" title=\"Duplicate\" aria-label=\"Duplicate\">📋</button>" + "<button type=\"button\" class=\"mk-icon\" data-act=\"del\" data-id=\"" + i + "\" title=\"Delete\" aria-label=\"Delete\">🗑️</button>" + "</span>"
    @function
    def _table_2(rows, fields):
        self = this
        def map_f(f):
            arrow = (" ▲" if self.dir == "asc" else " ▼") if self.sort == f.id else ""
            aria = ("ascending" if self.dir == "asc" else "descending") if self.sort == f.id else "none"
            return "<th aria-sort=\"" + aria + "\"><button type=\"button\" data-act=\"sort\" data-field=\"" + escapeHtml(f.id) + "\" title=\"Sort\">" + escapeHtml(f.name) + arrow + "</button></th>"
        head = fields.map(map_f).join("") + ("<th aria-label=\"Actions\"></th>" if this.opts.editable else "")
        def map_r(r):
            def map_f_2(f):
                return "<td" + (" class=\"mk-num\"" if f.type == "number" else "") + ">" + self._cell(r, f) + "</td>"
            return "<tr>" + fields.map(map_f_2).join("") + ("<td class=\"mk-acts\">" + self._actions(r.id) + "</td>" if self.opts.editable else "") + "</tr>"
        body = rows.map(map_r).join("")
        return "<table class=\"mk-table\"><thead><tr>" + head + "</tr></thead><tbody>" + body + "</tbody></table>"
    @function
    def _cards_2(rows, fields):
        self = this
        def keep_f(f):
            return f.id == "title"
        def keep_f_2(f):
            return f.type == "text"
        titleField = fields.filter(keep_f)[0] or fields.filter(keep_f_2)[0] or fields[0]
        def map_r_2(r):
            def keep_f_3(f):
                return f != titleField
            rest = fields.filter(keep_f_3)
            def map_f_3(f):
                if f.type == "tag":
                    return "" if isBlank(r[f.id]) else "<div>" + self._cell(r, f) + "</div>"
                return "<div class=\"mk-card-row\"><strong>" + escapeHtml(f.name) + ":</strong> " + self._cell(r, f) + "</div>"
            return "<div class=\"mk-card\">" + "<div class=\"mk-card-title\">" + (self._cell(r, titleField) or "Untitled") + "</div>" + rest.map(map_f_3).join("") + self._actions(r.id) + "</div>"
        return "<div class=\"mk-cards\">" + rows.map(map_r_2).join("") + "</div>"
    @function
    def _stats_2(rows, fields):
        bar = this.$(".mk-stats")
        db = this.db
        if rows.length == 0:
            bar.textContent = ""
            return
        parts = []
        def each_f_2(f):
            if f.type != "number":
                return
            s = db.stats(f.id, rows)
            if s.count:
                parts.push(f.name + ": sum " + round(s.sum) + " / avg " + round(s.avg) + " / median " + round(s.median))
        fields.forEach(each_f_2)
        def keep_f_4(f):
            return f.type == "tag"
        tag = fields.filter(keep_f_4)[0]
        if tag:
            var c = db.counts(tag.id, rows)
            del c[""]
            def compare_a(a, b):
                return c[b] - c[a]
            var top = Object.keys(c).sort(compare_a)[0]
            if top != undefined:
                parts.push("top " + tag.name.toLowerCase() + ": " + top + " (" + c[top] + ")")
        bar.textContent = parts.join("  •  ")
    @function
    def _click_2(e):
        t = e.target.closest("[data-act]")
        if not t or not this.el.contains(t):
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
                block:
                    var f = t.getAttribute("data-field")
                    if this.sort == f:
                        this.dir = "desc" if this.dir == "asc" else "asc"
                    else:
                        this.sort = f
                        this.dir = "asc"
                    this.render()
                    var again = this.el.querySelector("[data-act=\"sort\"][data-field=\"" + cssEscape(f) + "\"]")
                    if again:
                        again.focus()
                    break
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
    @function
    def _toggle_menu(btn):
        m = this.$(".mk-menu")
        m.hidden = not m.hidden
        btn.setAttribute("aria-expanded", String(not m.hidden))
    @function
    def _close_menu():
        m = this.$(".mk-menu")
        if m and not m.hidden:
            m.hidden = True
            this.$("[data-act=\"menu\"]").setAttribute("aria-expanded", "false")
    @function
    def _modal_2(html):
        m = this.$(".mk-modal")
        m.innerHTML = "<div class=\"mk-dialog\" role=\"dialog\" aria-modal=\"true\">" + html + "</div>"
        m.hidden = False
        this._lastFocus = document.activeElement
        first = m.querySelector("input, button.mk-primary, button")
        if first:
            first.focus()
    @function
    def _open_form(id):
        rec = None if id == "" else this.db.get(id)
        if id != "" and not rec:
            return
        this.editing = id
        def map_f_4(f, i):
            v = rec[f.id] if rec and not isBlank(rec[f.id]) else ""
            if typeof(v) == "object":
                v = JSON.stringify(v)
            return "<label class=\"mk-label\">" + escapeHtml(f.name) + "<input class=\"mk-input\" name=\"f" + i + "\" type=\"" + ("number" if f.type == "number" else "text") + "\"" + (" step=\"any\"" if f.type == "number" else "") + " value=\"" + escapeHtml(v) + "\"></label>"
        inputs = this.db.fields.map(map_f_4).join("")
        this._modal("<form><h3>" + ("Edit record" if rec else "Add record") + "</h3>" + "<div style=\"display:flex;flex-direction:column;gap:8px;margin:10px 0\">" + inputs + "</div>" + "<div class=\"mk-dialog-acts\">" + ("<button type=\"button\" class=\"mk-btn mk-danger\" data-act=\"ask-del\">Delete</button>" if rec else "") + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Cancel</button>" + "<button type=\"submit\" class=\"mk-btn mk-primary\">Save</button>" + "</div></form>")
    @function
    def _save_form():
        form = this.$(".mk-modal form")
        if not form:
            return
        data = {}
        def each_f_3(f, i):
            input = form.querySelector("[name=\"f" + i + "\"]")
            if input:
                data[f.id] = input.value
        this.db.fields.forEach(each_f_3)
        id = this.editing
        this._closeForm()
        if id == "":
            this.db.insert(data)
        else:
            this.db.update(id, data)
    @function
    def _open_confirm(id):
        rec = this.db.get(id)
        if not rec:
            return
        this.editing = id
        fields = this.db.fields
        name = rec.title if not isBlank(rec.title) else rec[fields[0].id]
        this._modal("<h3>Delete this record?</h3>" + "<div class=\"mk-confirm\">" + ("This record" if isBlank(name) else "“" + escapeHtml(name) + "”") + " will be removed!</div>" + "<div class=\"mk-dialog-acts\">" + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Keep it</button>" + "<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"confirm-del\">Delete</button>" + "</div>")
    @function
    def _open_revert():
        this.editing = "__revert__"
        this._modal("<h3>Undo all your changes?</h3>" + "<div class=\"mk-confirm\">This brings back the original published database!</div>" + "<div class=\"mk-dialog-acts\">" + "<button type=\"button\" class=\"mk-btn\" data-act=\"cancel\">Keep my changes</button>" + "<button type=\"button\" class=\"mk-btn mk-primary\" data-act=\"confirm-revert\">Undo changes</button>" + "</div>")
    @function
    def _close_form():
        m = this.$(".mk-modal")
        m.hidden = True
        m.innerHTML = ""
        this.editing = None
        if this._lastFocus and this._lastFocus.focus and document.contains(this._lastFocus):
            this._lastFocus.focus()
    @function
    def destroy_2():
        this._unsub()
        this.el.removeEventListener("click", this._onClick)
        this.el.removeEventListener("input", this._onInput)
        this.el.removeEventListener("keydown", this._onKey)
        this.el.removeEventListener("submit", this._onSubmit)
        document.removeEventListener("click", this._onDocClick)
        this.el.classList.remove("mk-live")
        this.el.innerHTML = ""
        del this.el.mainkey
    Widget.prototype = {"_build": _build_2, "render": render_2, "_cell": _cell_2, "_actions": _actions_2, "_table": _table_2, "_cards": _cards_2, "_stats": _stats_2, "_click": _click_2, "_toggleMenu": _toggle_menu, "_closeMenu": _close_menu, "_modal": _modal_2, "_openForm": _open_form, "_saveForm": _save_form, "_openConfirm": _open_confirm, "_openRevert": _open_revert, "_closeForm": _close_form, "destroy": destroy_2}
    def cssEscape(s):
        return root.CSS.escape(s) if root.CSS and root.CSS.escape else String(s).replace(regex(r'["\\]', "g"), "\\$&")
    def widgetOptions(el, opts):
        d = el.dataset or {}
        opts = opts or {}
        return {"view": opts.view or d.mainkeyView or "table", "editable": not not opts.editable if opts.editable != undefined else attrBool(d.mainkeyEditable, True), "search": not not opts.search if opts.search != undefined else attrBool(d.mainkeySearch, True), "downloads": not not opts.downloads if opts.downloads != undefined else attrBool(d.mainkeyDownloads, True), "title": opts.title if opts.title != undefined else d.mainkeyTitle or "", "accent": opts.accent or d.mainkeyAccent or "", "height": opts.height or d.mainkeyHeight or "", "key": opts.key or d.mainkeyKey or undefined, "persist": opts.persist if opts.persist != undefined else attrBool(d.mainkeyPersist, True), "host": opts.host or d.mainkeyHost or "", "onChange": opts.onChange}
    # mount(target, source | db, options) → Promise<Widget>!
    def mount(target, source, opts):
        if not hasDOM:
            return Promise.reject(Error("Mainkey: mount() needs a browser!"))
        el = document.querySelector(target) if typeof(target) == "string" else target
        if not el:
            return Promise.reject(Error("Mainkey: no element matches " + target + "!"))
        if el.mainkey and el.mainkey.widget:
            return Promise.resolve(el.mainkey.widget)
        injectCSS()
        o = widgetOptions(el, opts)
        src = source if source != undefined and source is not null else el.getAttribute("data-mainkey")
        dbp = Promise.resolve(src) if isinstance(src, Database) else load(src, {"key": o.key, "persist": o.persist, "onChange": o.onChange, "host": o.host or undefined})
        pending = {"widget": None}
        el.mainkey = pending
        el.classList.add("mk-live")
        el.setAttribute("aria-busy", "true")
        if not el.innerHTML.trim():
            el.innerHTML = "<div class=\"mk-empty\">Loading database!</div>"
        def then_db(db):
            el.removeAttribute("aria-busy")
            w = new Widget(el, db, o)
            pending.widget = w
            pending.db = db
            return w
        def then_err(err):
            el.removeAttribute("aria-busy")
            el.innerHTML = "<div class=\"mk-error\">" + escapeHtml(err.message if err and err.message else err) + "</div>"
            del el.mainkey
            raise err
        return dbp.then(then_db, then_err)
    # Mount every [data-mainkey] element on the page that isn't live yet!
    def scan(rootEl):
        if not hasDOM:
            return []
        els = (rootEl or document).querySelectorAll("[data-mainkey]")
        def call_fn_el(el):
            if el.mainkey:
                return Promise.resolve(el.mainkey.widget)
            def on_error_2(err):
                if root.console:
                    console.error(err)
                return None
            return mount(el).catch(on_error_2)
        return Array.prototype.map.call(els, call_fn_el)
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
    mkEnc = TextEncoder() if typeof(TextEncoder) != "undefined" else None
    mkDec = TextDecoder() if typeof(TextDecoder) != "undefined" else None
    def mStr(s):
        b = mkEnc.encode(s)
        o = Uint8Array(2 + b.length)
        o[0] = b.length >> 8
        o[1] = b.length & 255
        o.set(b, 2)
        return o
    def mLen(n):
        o = []
        do:
            b = n % 128
            n = Math.floor(n / 128)
            if n > 0:
                b |= 128
            o.push(b)
        while n > 0
        return Uint8Array(o)
    def cat(parts):
        n = 0
        def each_p(p):
            n += p.length
        parts.forEach(each_p)
        o = Uint8Array(n)
        i = 0
        def each_p_2(p):
            o.set(p, i)
            i += p.length
        parts.forEach(each_p_2)
        return o
    def pkt(head, body):
        return cat([Uint8Array([head]), mLen(body.length), body])
    @function
    def MkMqtt(url, clientId, will):
        this.url = url
        this.clientId = clientId
        this.will = will
        this.buf = Uint8Array(0)
        this.pid = 1
        this.connected = False
    @function
    def connect_2():
        self = this
        this.ws = WebSocket(this.url, "mqtt")
        this.ws.binaryType = "arraybuffer"
        def onopen_2():
            flags = 0x02
            if self.will:
                flags |= 0x04 | (0x20 if self.will.retain else 0)
            parts = [Uint8Array([0, 4, 77, 81, 84, 84, 4, flags, 0, 60]), mStr(self.clientId)]
            if self.will:
                parts.push(mStr(self.will.topic))
                parts.push(mStr(self.will.message))
            self.ws.send(pkt(0x10, cat(parts)))
        this.ws.onopen = onopen_2
        def onmessage_2(e):
            chunk = Uint8Array(e.data)
            j = Uint8Array(self.buf.length + chunk.length)
            j.set(self.buf, 0)
            j.set(chunk, self.buf.length)
            o = 0
            while o + 2 <= j.length:
                mult = 1
                len = 0
                i = 1
                b = 0
                do:
                    if o + i >= j.length:
                        len = -1
                        break
                    b = j[o + i]
                    len += (b & 127) * mult
                    mult *= 128
                    i += 1
                while b & 128
                if len < 0 or o + i + len > j.length:
                    break
                self.handle(j[o], j.slice(o + i, o + i + len))
                o += i + len
            self.buf = j.slice(o)
        this.ws.onmessage = onmessage_2
        def onclose_2():
            self.connected = False
            clearInterval(self.ping)
            if self.onclose:
                self.onclose()
        this.ws.onclose = onclose_2
        def onerror_3():
            if self.onerror:
                self.onerror()
        this.ws.onerror = onerror_3
    MkMqtt.prototype.connect = connect_2
    @function
    def handle_2(head, body):
        type = head >> 4
        if type == 2:
            if body[1] == 0:
                this.connected = True
                self = this
                def every_2():
                    try:
                        self.ws.send(Uint8Array([0xc0, 0]))
                    except Exception as e:
                        pass
                this.ping = setInterval(every_2, 25000)
                if this.onopen:
                    this.onopen()
            elif this.onerror:
                this.onerror()
        elif type == 3:
            qos = head >> 1 & 3
            tl = body[0] << 8 | body[1]
            topic = mkDec.decode(body.slice(2, 2 + tl))
            payload = mkDec.decode(body.slice(2 + tl + (2 if qos else 0)))
            if this.onmessage:
                this.onmessage(topic, payload, not not head & 1)
            # (the last flag: a copy the relay kept)
    MkMqtt.prototype.handle = handle_2
    @function
    def subscribe_2(topics):
        id = (this.pid++) % 60000 + 1
        parts = [Uint8Array([id >> 8, id & 255])]
        def each_t(t):
            parts.push(mStr(t))
            parts.push(Uint8Array([0]))
        topics.forEach(each_t)
        this.ws.send(pkt(0x82, cat(parts)))
    MkMqtt.prototype.subscribe = subscribe_2
    @function
    def unsubscribe_2(topics):
        id = (this.pid++) % 60000 + 1
        parts = [Uint8Array([id >> 8, id & 255])]
        def each_t_2(t):
            parts.push(mStr(t))
        topics.forEach(each_t_2)
        this.ws.send(pkt(0xa2, cat(parts)))
    MkMqtt.prototype.unsubscribe = unsubscribe_2
    @function
    def publish_2(topic, payload, retain):
        this.ws.send(pkt(0x30 | (1 if retain else 0), cat([mStr(topic), mkEnc.encode(payload)])))
    MkMqtt.prototype.publish = publish_2
    @function
    def close_2():
        clearInterval(this.ping)
        try:
            this.ws.send(Uint8Array([0xe0, 0]))
        except Exception as e:
            pass
        try:
            this.ws.close()
        except Exception as e:
            pass
    MkMqtt.prototype.close = close_2
    # A link to every relay at once: messages go out on all live ones, and each copy is only used once!
    @function
    def MkRelay():
        this.links = []
        this.subs = {}
        this.handlers = []
        this.want = False
        this.seen = {}
        this.seenN = 0
    @function
    def start_2():
        if this.want:
            return
        this.want = True
        self = this
        def map_url(url):
            return {"url": url, "mq": None, "live": False, "tries": 0, "timer": None}
        this.links = MK_BROKERS.map(map_url)
        def each_L(L):
            self._open(L)
        this.links.forEach(each_L)
    @function
    def _open_2(L):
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
        def later_2():
            if not mq.connected:
                try:
                    mq.close()
                except Exception as e:
                    pass
        giveUp = setTimeout(later_2, 9000)
        def onopen_3():
            clearTimeout(giveUp)
            L.live = True
            L.tries = 0
            t = Object.keys(self.subs)
            if t.length:
                mq.subscribe(t)
            def each_h(h):
                if h.open:
                    h.open()
            self.handlers.forEach(each_h)
        mq.onopen = onopen_3
        def onmessage_3(topic, payload, retained):
            k = topic + "|" + payload.slice(0, 48)
            if self.seen[k]:
                return
            self.seen[k] = 1
            if (++self.seenN) > 1500:
                self.seen = {}
                self.seenN = 0
            def each_h_2(h):
                if h.msg:
                    h.msg(topic, payload, retained)
            self.handlers.forEach(each_h_2)
        mq.onmessage = onmessage_3
        def onclose_3():
            clearTimeout(giveUp)
            L.live = False
            if L.mq == mq:
                L.mq = None
                self._retry(L)
        mq.onclose = onclose_3
        def onerror_4():
            pass
        mq.onerror = onerror_4
    @function
    def _retry_2(L):
        if not this.want:
            return
        L.tries += 1
        self = this
        def later_3():
            self._open(L)
        L.timer = setTimeout(later_3, Math.min(30000, 1500 * L.tries))
    @function
    def stop_2():
        this.want = False
        def each_L_2(L):
            clearTimeout(L.timer)
            if L.mq:
                var m = L.mq
                L.mq = None
                L.live = False
                try:
                    m.close()
                except Exception as e:
                    pass
        this.links.forEach(each_L_2)
    @function
    def live_2():
        def keep_L(L):
            return L.live and L.mq and L.mq.connected
        return this.links.filter(keep_L)
    @function
    def sub_2(topics):
        self = this
        def each_t_3(t):
            self.subs[t] = 1
        topics.forEach(each_t_3)
        def each_L_3(L):
            try:
                L.mq.subscribe(topics)
            except Exception as e:
                pass
        this.live().forEach(each_L_3)
    @function
    def pub_2(topic, payload, retain):
        ok = False
        def each_L_4(L):
            try:
                L.mq.publish(topic, payload, retain)
                ok = True
            except Exception as e:
                pass
        this.live().forEach(each_L_4)
        return ok
    MkRelay.prototype = {"start": start_2, "_open": _open_2, "_retry": _retry_2, "stop": stop_2, "live": live_2, "sub": sub_2, "pub": pub_2}
    def b64uEnc(bytes):
        s = ""
        cfor var i = 0; i < bytes.length; i += 0x8000:
            s += String.fromCharCode.apply(None, bytes.subarray(i, i + 0x8000))
        return btoa(s).replace(regex(r"\+", "g"), "-").replace(regex(r"\/", "g"), "_").replace(regex(r"=+$", ""), "")
    def b64uDec(str):
        s = atob(String(str).replace(regex(r"-", "g"), "+").replace(regex(r"_", "g"), "/"))
        o = Uint8Array(s.length)
        cfor var i = 0; i < s.length; i += 1:
            o[i] = s.charCodeAt(i)
        return o
    def mkGz(bytes, inflate):
        if typeof(CompressionStream) == "undefined":
            return Promise.resolve(None)
        stream = Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip") if inflate else new CompressionStream("gzip"))
        def then_b(b):
            return Uint8Array(b)
        return Response(stream).arrayBuffer().then(then_b)
    # A room is "id.key": the id names the relay topic, the key (never sent anywhere) locks every message!
    def parseRoom(spec):
        m = regex(r"^([A-Za-z0-9_-]{6,40})\.([A-Za-z0-9_-]{20,44})$", "").exec(String(spec or "").trim())
        if not m:
            raise Error("Mainkey: that host room is not valid (it looks like abc123.XXXXXXXXXXXXXXXXXXXXXX)!")
        return {"id": m[1], "rawKey": b64uDec(m[2])}
    def makeRoom():
        id = b64uEnc(crypto.getRandomValues(Uint8Array(9)))
        return id + "." + b64uEnc(crypto.getRandomValues(Uint8Array(16)))
    @function
    def Sealer(room):
        this.keyP = crypto.subtle.importKey("raw", room.rawKey, "AES-GCM", False, ["encrypt", "decrypt"])
    @function
    def seal_2(obj):
        data = mkEnc.encode(JSON.stringify(obj))
        zp = mkGz(data) if data.length > 600 else Promise.resolve(None)
        keyP = this.keyP
        def then_z(z):
            flag = 0
            if z and z.length < data.length:
                data = z
                flag = 1
            iv = crypto.getRandomValues(Uint8Array(12))
            def then_key(key):
                return crypto.subtle.encrypt({"name": "AES-GCM", "iv": iv}, key, data)
            def then_ct(ct):
                return flag + "." + b64uEnc(iv) + "." + b64uEnc(Uint8Array(ct))
            return keyP.then(then_key).then(then_ct)
        return zp.then(then_z)
    Sealer.prototype.seal = seal_2
    @function
    def open_2(str):
        p = String(str).split(".")
        if p.length != 3:
            return Promise.resolve(None)
        def then_key_2(key):
            return crypto.subtle.decrypt({"name": "AES-GCM", "iv": b64uDec(p[1])}, key, b64uDec(p[2]))
        def then_buf(buf):
            data = Uint8Array(buf)
            def then_d(d):
                return JSON.parse(mkDec.decode(d))
            return (mkGz(data, True) if p[0] == "1" else Promise.resolve(data)).then(then_d)
        def on_error_3():
            return None
        return this.keyP.then(then_key_2).then(then_buf).catch(on_error_3)
    Sealer.prototype.open = open_2
    def topics(room):
        b = "rmk1/" + room.id + "/"
        return {"state": b + "state", "op": b + "op", "beat": b + "beat", "ack": b + "ack"}
    # Cleans what a visitor asks for, so a page can never push junk into the host!
    def cleanValue(v):
        if typeof(v) == "number":
            return v if isFinite(v) else ""
        if v is null or v == undefined:
            return ""
        if typeof(v) == "boolean":
            return "true" if v else "false"
        return String(v).slice(0, 4000)
    def cleanRecord(r, fieldsList, partial):
        out = {}
        if not r or typeof(r) != "object":
            return out
        def each_f_4(f):
            if not f.id in r:
                if not partial:
                    out[f.id] = ""
                return
            v = cleanValue(r[f.id])
            if f.type == "number":
                v = "" if v == "" or isNaN(Number(v)) else Number(v)
            out[f.id] = v
        fieldsList.forEach(each_f_4)
        return out
    # Applies one visitor change to a document { fields, records } (returns an error message or null)!
    def applyOp(doc, op):
        if not op or typeof(op) != "object":
            return "That change was empty!"
        if doc.records.length > 20000 and op.type == "insert":
            return "The database is full (20000 records)!"
        def fn_id(id):
            cfor var i = 0; i < doc.records.length; i += 1:
                if String(doc.records[i].id) == String(id):
                    return i
            return -1
        find = fn_id
        switch op.type:
            case "insert":
                block:
                    var rec = cleanRecord(op.record, doc.fields, False)
                    var taken = {}
                    def each_r_2(r):
                        taken[String(r.id)] = True
                    doc.records.forEach(each_r_2)
                    rec.id = op.record.id if op.record and not isBlank(op.record.id) and not taken[String(op.record.id)] and String(op.record.id).length < 64 else nextId(taken)
                    doc.records.push(rec)
                    return None
            case "update":
                block:
                    var i = find(op.id)
                    if i < 0:
                        return "That record is gone!"
                    var patch = cleanRecord(op.patch, doc.fields, True)
                    def each_k(k):
                        doc.records[i][k] = patch[k]
                    Object.keys(patch).forEach(each_k)
                    return None
            case "remove":
                block:
                    var j = find(op.id)
                    if j < 0:
                        return None
                    doc.records.splice(j, 1)
                    return None
            case "clear":
                doc.records = []
                return None
            case "addField":
                block:
                    var label = String(op.name or "").trim().slice(0, 60)
                    var base = slug(label)
                    if not base:
                        return "A field needs a name!"
                    if doc.fields.length >= 60:
                        return "Too many fields!"
                    var id = base
                    var n = 2
                    def any_f(f):
                        return f.id == id
                    while doc.fields.some(any_f):
                        id = base + "_" + (n++)
                    doc.fields.push({"id": id, "name": label, "type": op.ftype if FIELD_TYPES.indexOf(op.ftype) >= 0 else "text"})
                    return None
            case "removeField":
                block:
                    if doc.fields.length <= 1:
                        return "Keep at least one field!"
                    var fid = String(op.id)
                    def keep_f_5(f):
                        return f.id != fid
                    doc.fields = doc.fields.filter(keep_f_5)
                    def each_r_3(r):
                        del r[fid]
                    doc.records.forEach(each_r_3)
                    return None
        return "Unknown change!"
    # Remembers which visitor changes are already in the data, so a change that is sent twice is only made once!
    def doneList(list):
        d = {"list": list.slice(-300).map(String) if Array.isArray(list) else [], "set": {}}
        def each_k_2(k):
            d.set[k] = 1
        d.list.forEach(each_k_2)
        return d
    def doneAdd(d, k):
        if d.set[k]:
            return
        d.set[k] = 1
        d.list.push(k)
        if d.list.length > 300:
            del d.set[d.list.shift()]
    def canon(r):
        def map_k(k):
            return [k, r[k]]
        return JSON.stringify(Object.keys(r).sort().map(map_k))
    # Three-way merge: "base" is the copy both sides started from! For each record, whichever side changed it wins
    # (mine, if both did), records added on either side are kept, and fields the visitors added or removed follow along!
    def merge3(base, mine, theirs):
        if not base:
            return clone(theirs)
        def fn_doc(doc):
            m = {}
            def each_r_4(r):
                m[String(r.id)] = canon(r)
            (doc.records or []).forEach(each_r_4)
            return m
        map = fn_doc
        raw = {}
        def each_r_5(r):
            raw[String(r.id) + "|" + canon(r)] = r
        mine.records.concat(theirs.records).forEach(each_r_5)
        B = map(base)
        M = map(mine)
        T = map(theirs)
        def fn_list(list, id):
            def any_f_2(f):
                return f.id == id
            return list.some(any_f_2)
        has = fn_list
        fields = clone(mine.fields)
        def each_f_5(f):
            if not has(fields, f.id) and not has(base.fields, f.id):
                fields.push(clone(f))
        theirs.fields.forEach(each_f_5)
        def keep_f_6(f):
            return not (has(base.fields, f.id) and not has(theirs.fields, f.id))
        kept = fields.filter(keep_f_6)
        if kept.length:
            fields = kept
        order = []
        seen = {}
        def each_r_6(r):
            k = String(r.id)
            if not seen[k]:
                seen[k] = 1
                order.push(k)
        mine.records.concat(theirs.records).forEach(each_r_6)
        records = []
        def each_k_3(k):
            pick = T[k] if M[k] == B[k] else (M[k] if T[k] == B[k] else (M[k] if M[k] != undefined else T[k]))
            if pick == undefined:
                return
            r = raw[k + "|" + pick]
            out = {"id": r.id}
            def each_f_6(f):
                out[f.id] = r[f.id] if f.id in r else ""
            fields.forEach(each_f_6)
            records.push(out)
        order.forEach(each_k_3)
        return {"app": mine.app or "Radii Base", "version": mine.version or "1.0", "fields": fields, "records": records}
    # host(source, options) → Host! source is a Database, or { getDoc, setDoc } for apps with their own data!
    # options: { room: 'id.key' (or one is made), readOnly: false, onStatus(info), onChange(change), onMerge(info) }
    def host(source, options):
        options = options or {}
        if not hasDOM or typeof(crypto) == "undefined" or not crypto.subtle:
            raise Error("Mainkey: hosting needs a modern browser (on https or localhost)!")
        spec = options.room or makeRoom()
        room = parseRoom(spec)
        T = topics(room)
        sealer = new Sealer(room)
        relay = new MkRelay()
        var getDoc
        var setDoc
        if isinstance(source, Database):
            def get_doc():
                return source.toJSON()
            getDoc = get_doc
            def set_doc(doc):
                source._fields = doc.fields
                source._records = doc.records
                source._commit({"type": "replace", "fromVisitor": True})
            setDoc = set_doc
        else:
            getDoc = source.getDoc
            setDoc = source.setDoc
        # The last copy this tab shared is kept, so changes made while it was closed can be merged in later!
        ls = storage()
        baseKey = "mainkey-host:" + room.id
        saved = None
        try:
            saved = JSON.parse(ls and ls.getItem(baseKey) or "null")
        except Exception as e:
            pass
        version = saved and saved.v or 0
        done = doneList(saved and saved.done)
        base = saved.doc if saved and saved.doc else None
        visitors = {}
        timer = None
        beat = None
        stopped = False
        lastSent = ""
        ready = False
        settleTimer = None
        best = None
        def fn_2():
            now = Date.now()
            def each_k_4(k):
                if now - visitors[k] > 70000:
                    del visitors[k]
            Object.keys(visitors).forEach(each_k_4)
            return {"room": spec, "relays": relay.live().length, "visitors": Object.keys(visitors).length, "readOnly": not not h.readOnly, "version": version}
        info = fn_2
        def fn_3():
            if typeof(options.onStatus) == "function":
                try:
                    options.onStatus(info())
                except Exception as e:
                    pass
        status = fn_3
        def fn_4():
            d = getDoc()
            return {"app": d.app or "Radii Base", "version": d.version or "1.0", "fields": d.fields, "records": d.records}
        snapshot = fn_4
        def fn_doc_2(doc):
            base = clone(doc)
            if ls:
                try:
                    ls.setItem(baseKey, JSON.stringify({"v": version, "doc": base, "done": done.list}))
                except Exception as e:
                    pass
        remember = fn_doc_2
        def fn_5():
            if stopped or not ready:
                return
            doc = clone(snapshot())
            body = {"t": "state", "v": version, "ro": not not h.readOnly, "by": "host", "at": Date.now(), "done": done.list.slice(), "doc": doc}
            def then_sealed(sealed):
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
            sealer.seal(body).then(then_sealed)
        broadcast = fn_5
        # take in a copy that visitors changed while this tab was away
        def fn_m(m):
            merged = merge3(base, snapshot(), normalize(m.doc))
            setDoc(merged)
            def each_k_5(k):
                doneAdd(done, String(k))
            (m.done or []).forEach(each_k_5)
            version = Math.max(version, m.v or 0)
            if typeof(options.onMerge) == "function":
                try:
                    options.onMerge({"version": m.v, "at": m.at, "records": merged.records.length})
                except Exception as e:
                    pass
        mergeIn = fn_m
        # Before sending anything, look at the copy the relays kept: visitors may have changed it while this tab was closed!
        def fn_6():
            if ready or stopped:
                return
            ready = True
            if best and best.v > version:
                try:
                    mergeIn(best)
                except Exception as e:
                    pass
            version += 1
            broadcast()
            status()
        settle = fn_6
        def changed_2():
            # tell the host its data changed (call this after your own edits)!
            version += 1
            clearTimeout(timer)
            timer = setTimeout(broadcast, 120)
        def set_read_only(ro):
            h.readOnly = not not ro
            h.changed()
            status()
        def stop_3():
            stopped = True
            clearInterval(beat)
            clearTimeout(settleTimer)
            relay.stop()
            status()
        def link_2(src):
            return "<div data-mainkey=\"" + escapeHtml(src or "database.kb") + "\" data-mainkey-host=\"" + spec + "\"></div>"
        h = {"room": spec, "readOnly": not not options.readOnly, "changed": changed_2, "setReadOnly": set_read_only, "info": info, "stop": stop_3, "link": link_2}
        def fn_7():
            def then_x(x):
                relay.pub(T.beat, x, False)
            sealer.seal({"t": "beat", "by": "host", "v": version, "ro": not not h.readOnly, "at": Date.now()}).then(then_x)
        sendBeat = fn_7
        def open_3():
            if not ready:
                if not settleTimer:
                    settleTimer = setTimeout(settle, 3000)
            else:
                broadcast()
            sendBeat()
            status()
        def msg_2(topic, payload):
            if topic == T.state:
                def then_m(m):
                    if not m or stopped or m.t != "state" or not m.doc or not m.v > version:
                        return
                    if not ready:
                        if not best or m.v > best.v:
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
                sealer.open(payload).then(then_m)
                return
            if topic != T.op:
                return
            def then_m_2(m):
                if not m or stopped:
                    return
                if m.from:
                    visitors[String(m.from).slice(0, 40)] = Date.now()
                if m.t == "hello":
                    sendBeat()
                    if ready:
                        broadcast()
                    status()
                    return
                if m.t != "op" or not ready:
                    return
                # (not ready yet: the visitor sends it again in a moment)
                k = String(m.from) + ":" + m.rid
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
                            if typeof(options.onChange) == "function":
                                try:
                                    options.onChange(m.op)
                                except Exception as e:
                                    pass
                def then_x_2(x):
                    relay.pub(T.ack, x, False)
                sealer.seal({"t": "ack", "to": m.from, "rid": m.rid, "ok": not err, "err": err, "v": version, "nv": 1}).then(then_x_2)
                status()
            sealer.open(payload).then(then_m_2)
        relay.handlers.push({"open": open_3, "msg": msg_2})
        relay.sub([T.op, T.state])
        relay.start()
        def every_3():
            sendBeat()
            status()
        beat = setInterval(every_3, 10000)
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
            cache = JSON.parse(ls and ls.getItem(cacheKey) or "null")
        except Exception as e:
            pass
        # the shared copy ("auth"), plus this visitor's changes that are still on their way ("pending")
        auth = {"v": 0, "ro": False, "done": doneList(), "doc": {"fields": clone(db._fields), "records": clone(db._records)}}
        if cache and cache.doc:
            try:
                var c = normalize(cache.doc)
                auth = {"v": cache.v or 0, "ro": not not cache.ro, "done": doneList(cache.done), "doc": {"fields": c.fields, "records": c.records}}
            except Exception as e:
                pass
        def keep_p(p):
            return p and p.k and p.op
        pending = cache.pending.filter(keep_p) if cache and Array.isArray(cache.pending) else []
        hostSeen = 0
        openedAt = 0
        peers = {}
        standIn = False
        lastVbeat = 0
        db._persist = False
        # (the shared copy is kept below, per room)
        db.remote = {"state": "connecting", "readOnly": auth.ro, "room": room.id, "error": "", "version": auth.v, "standIn": False}
        def fn_st(st):
            if db.remote.state == st:
                return
            db.remote.state = st
            db._emit({"type": "remote", "state": st}, False)
        setState = fn_st
        def fn_8():
            if not ls:
                return
            try:
                ls.setItem(cacheKey, JSON.stringify({"v": auth.v, "ro": auth.ro, "done": auth.done.list, "doc": auth.doc, "pending": pending}))
            except Exception as e:
                pass
        saveCache = fn_8
        def fn_quiet(quiet):
            work = {"fields": clone(auth.doc.fields), "records": clone(auth.doc.records)}
            def each_p_3(p):
                applyOp(work, p.op)
            pending.forEach(each_p_3)
            db._fields = work.fields
            db._records = work.records
            db.remote.readOnly = auth.ro
            db.remote.version = auth.v
            if not quiet:
                db._emit({"type": "sync", "fromHost": True}, False)
        show = fn_quiet
        # a change counts as made once it shows up in the shared copy
        def fn_9():
            def keep_p_2(p):
                return not auth.done.set[p.k]
            pending = pending.filter(keep_p_2)
            saveCache()
            show()
        settled = fn_9
        def fn_10():
            return {"app": "Radii Base", "version": "1.0", "fields": auth.doc.fields, "records": auth.doc.records}
        docOut = fn_10
        def fn_retain(retain):
            def then_x_3(x):
                if x.length <= 900000:
                    relay.pub(T.state, x, retain)
            sealer.seal({"t": "state", "v": auth.v, "ro": auth.ro, "by": me, "at": Date.now(), "done": auth.done.list.slice(), "doc": docOut()}).then(then_x_3)
        publishState = fn_retain
        def fn_m_2(m):
            i = -1
            def each_p_4(p, j):
                if p.from == m.to and p.rid == m.rid:
                    i = j
            pending.forEach(each_p_4)
            if i < 0:
                return
            if not m.ok:
                pending.splice(i, 1)
                db.remote.error = m.err or "The host said no!"
                settled()
            elif not m.nv:
                pending.splice(i, 1)
                settled()
        onAck = fn_m_2
        # While no host is around, the stand-in makes everyone's changes and leaves the result on the relays!
        def fn_m_3(m):
            k = String(m.from) + ":" + m.rid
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
                def then_x_4(x):
                    relay.pub(T.ack, x, False)
                sealer.seal(ack).then(then_x_4)
            settled()
        standOp = fn_m_3
        def fn_p(p):
            p.at = Date.now()
            if standIn:
                standOp(p)
                return
            def then_x_5(x):
                relay.pub(T.op, x, False)
            sealer.seal({"t": "op", "from": p.from, "rid": p.rid, "op": p.op}).then(then_x_5)
        sendOp = fn_p
        def fn_op(op):
            if db.remote.readOnly:
                db.remote.error = "This database is read-only!"
                db._emit({"type": "remote", "state": db.remote.state, "error": db.remote.error}, False)
                raise Error("Mainkey: this hosted database is read-only!")
            p = {"k": me + ":" + (++rid), "from": me, "rid": rid, "op": op, "at": 0}
            pending.push(p)
            saveCache()
            sendOp(p)
        send = fn_op
        # every change is tried here first (so it shows at once), then sent; the shared copy replaces it
        def fn_name(name, toOp):
            orig = db[name]
            @function
            def fn_11():
                args = arguments
                if db.remote.readOnly:
                    send(None)
                # (throws: read-only)
                res = orig.apply(db, args)
                op = toOp.apply(None, [res].concat([].slice.call(args)))
                if op:
                    send(op)
                return res
            db[name] = fn_11
        wrap = fn_name
        def wrap_fn_res(res):
            return {"type": "insert", "record": res}
        wrap("insert", wrap_fn_res)
        def wrap_fn_res_2(res, id, patch):
            return {"type": "update", "id": id, "patch": patch} if res else None
        wrap("update", wrap_fn_res_2)
        def wrap_fn_res_3(res, id):
            return {"type": "remove", "id": id} if res else None
        wrap("remove", wrap_fn_res_3)
        def wrap_fn():
            return {"type": "clear"}
        wrap("clear", wrap_fn)
        def wrap_fn_res_4(res, name, type):
            return {"type": "addField", "name": name, "ftype": type}
        wrap("addField", wrap_fn_res_4)
        def wrap_fn_res_5(res, id):
            return {"type": "removeField", "id": id} if res else None
        wrap("removeField", wrap_fn_res_5)
        def fn_12():
            def then_x_6(x):
                relay.pub(T.op, x, False)
            sealer.seal({"t": "hello", "from": me}).then(then_x_6)
        hello = fn_12
        def fn_13():
            lastVbeat = Date.now()
            def then_x_7(x):
                relay.pub(T.beat, x, False)
            sealer.seal({"t": "vbeat", "from": me}).then(then_x_7)
        vbeat = fn_13
        def revert_2():
            pending = []
            db.remote.error = ""
            saveCache()
            show()
            hello()
        db.revert = revert_2
        def fn_14():
            now = Date.now()
            def each_k_6(k):
                if now - peers[k] > 15000:
                    del peers[k]
            Object.keys(peers).forEach(each_k_6)
            hostHere = now - hostSeen < 25000
            connected = relay.live().length > 0
            settledIn = openedAt and now - openedAt > 5000
            was = standIn
            def all_id(id):
                return id > me
            standIn = not not (connected and not hostHere and settledIn and Object.keys(peers).every(all_id))
            db.remote.standIn = standIn
            if standIn and not was:
                if not auth.v:
                    auth.v = 1
                publishState(True)
                # (refreshes the relays' copy, in case one of them forgot it)
                pending.slice().forEach(standOp)
            setState(("offline" if openedAt else "connecting") if not connected else ("live" if hostHere else ("shared" if settledIn else "connecting")))
            if connected and not hostHere and now - lastVbeat > 4000:
                vbeat()
            # changes still on their way are sent again (a host or a stand-in may have just turned up)
            if not standIn and connected:
                def each_p_5(p):
                    if now - (p.at or 0) > 4000:
                        sendOp(p)
                pending.forEach(each_p_5)
        tick = fn_14
        def open_4():
            if not openedAt:
                openedAt = Date.now()
            hello()
            vbeat()
        def msg_3(topic, payload, retained):
            if topic != T.state and topic != T.beat and topic != T.ack and topic != T.op:
                return
            def then_m_3(m):
                if not m:
                    return
                if m.t == "beat":
                    hostSeen = Date.now()
                    if auth.ro != (not not m.ro):
                        auth.ro = not not m.ro
                        saveCache()
                        show()
                    setState("live")
                    return
                if m.t == "vbeat":
                    if m.from and m.from != me:
                        peers[String(m.from).slice(0, 40)] = Date.now()
                    return
                if m.t == "hello":
                    if hostSeen and Date.now() - hostSeen < 25000:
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
                if m.t == "state" and m.doc:
                    var fromHost = m.by == "host" or not m.by
                    if fromHost and not retained:
                        hostSeen = Date.now()
                    if m.by == me:
                        return
                    if not (m.v > auth.v or m.v == auth.v and m.by or not m.by and not retained):
                        return
                    try:
                        var n = normalize(m.doc)
                        auth = {"v": m.v or 0, "ro": not not m.ro, "done": doneList(m.done) if m.done else auth.done, "doc": {"fields": n.fields, "records": n.records}}
                        db.remote.error = ""
                        settled()
                    except Exception as e:
                        pass
            sealer.open(payload).then(then_m_3)
        relay.handlers.push({"open": open_4, "msg": msg_3})
        if cache and cache.doc:
            show(True)
        # (the last shared copy shows at once, even with no internet)
        relay.sub([T.state, T.beat, T.ack, T.op])
        relay.start()
        setInterval(tick, 2000)
        return db
    def make_room():
        return makeRoom()
    def parse_2(text):
        return parseKB(text).then(normalize)
    Mainkey = {"version": VERSION, "host": host, "makeRoom": make_room, "load": load, "mount": mount, "scan": scan, "parse": parse_2, "Database": Database}
    root.Mainkey = Mainkey
    if typeof(module) != "undefined" and module.exports:
        module.exports = Mainkey
    if hasDOM:
        if document.readyState == "loading":
            def on_domcontentloaded():
                scan()
            document.addEventListener("DOMContentLoaded", on_domcontentloaded)
        else:
            def later_4():
                scan()
            setTimeout(later_4, 0)
fn_root_xtlh(globalThis if typeof(globalThis) != "undefined" else this)
