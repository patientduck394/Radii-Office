# radix: js
# OpenDB! A free, open-access database of articles, media and papers, all public domain (CC0).
# The site is static: data/index.json is built from data/entries/*.md (scripts/build_opendb.mjs),
# and new entries are saved on your device right away, then proposed to the public repository.
def fn_s7ci():
    use strict
    REPO = "patientduck394/Radii-Office"
    BRANCH = "main"
    REPO_DIR = "src/opendb/data"
    TYPES = {"article": "Article", "media": "Media", "paper": "Paper", "lite": "Lite"}
    PLURAL = {"article": "Articles", "media": "Media", "paper": "Papers", "lite": "Lites"}
    ADD_ONE = {"article": "an article", "media": "a file", "paper": "a paper", "lite": "a lite"}
    def $(id):
        return document.getElementById(id)
    view = $("view")
    def esc(s):
        def replace_c(c):
            return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
        return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
    # ``` code blocks: ```lang{style lines|Title} ... ``` (style = terminal mac dark paper blueprint neon ember gel diff)
    CODE_STYLES = ["terminal", "mac", "dark", "paper", "blueprint", "neon", "ember", "gel", "diff"]
    def codeFence(info, body):
        m = regex(r"^\s*([A-Za-z0-9_+#.-]*)\s*(?:\{([^{}]*)\})?\s*$", "").exec(info or "")
        raw = body.join("\n")
        if not m or not m[1] and not m[2]:
            return "<pre><code>" + esc(raw) + "</code></pre>"
        parts = (m[2] or "").split("|")
        words = parts[0].split(regex(r"\s+", "")).filter(Boolean)
        def keep_w(w):
            return CODE_STYLES.indexOf(w) != -1
        style = words.filter(keep_w)[0] or ""
        lines = words.indexOf("lines") != -1
        title = parts.slice(1).join("|").trim()
        diff = style == "diff"
        def map_l(l):
            return "<span class=\"kd-ln" + ((" kd-ln-add" if regex(r"^\+", "").test(l) else (" kd-ln-del" if regex(r"^-", "").test(l) else "")) if diff else "") + "\">" + esc(l) + "</span>"
        rows = body.map(map_l).join("\n")
        return "<pre class=\"kd-cb" + (" kd-cb-" + style if style else "") + (" kd-cb-lines" if lines else "") + "\" data-kd-info=\"" + esc(info.trim()) + "\"" + (" data-title=\"" + esc(title) + "\"" if title else "") + (" data-lang=\"" + esc(m[1]) + "\"" if m[1] else "") + "><code>" + rows + "</code></pre>"
    def today():
        d = Date()
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0")
    # ---------- Data: the shared index + entries kept on this device ----------
    shared = []
    local_ = []
    byId = Map()
    backlinks = Map()
    loadError = None
    LOCAL_KEY = "opendb_local_v1"
    def loadLocal():
        try:
            v = JSON.parse(localStorage.getItem(LOCAL_KEY) or "[]")
            local_ = v if Array.isArray(v) else []
        except Exception as e:
            local_ = []
    def saveLocal():
        try:
            localStorage.setItem(LOCAL_KEY, JSON.stringify(local_))
            return True
        except Exception as e:
            toast("Your browser storage is full! Remove some device entries first!")
            return False
    def reindex():
        byId = Map()
        def each_e(e):
            return byId.set(e.id, e)
        shared.forEach(each_e)
        def each_e_2(e):
            return byId.set(e.id, Object.assign({}, e, {"local": True}))
        local_.forEach(each_e_2)
        backlinks = Map()
        def each_e_3(e):
            def each_to(to):
                if to == e.id:
                    return
                if not backlinks.has(to):
                    backlinks.set(to, Set())
                backlinks.get(to).add(e.id)
            linksIn(e).forEach(each_to)
        byId.forEach(each_e_3)
    def all():
        return Array.from(byId.values())
    def linksIn(e):
        out = Set()
        text = (liteSplit(e.body).desc if e.type == "lite" else e.body or "") + "\n" + (e.abstract or "")
        let m
        re = regex(r"\[\[([a-z0-9-]+)(?:\|[^\]]*)?\]\]|\]\(media:([a-z0-9-]+)\)", "g")
        while (m := re.exec(text)):
            out.add(m[1] or m[2])
        return out
    def mediaSrc(e):
        if not e:
            return ""
        if e.dataUrl:
            return e.dataUrl
        return "data/" + e.file
    # Media can be pictures, music (MP3, OGG, WAV) or videos (MP4, MOV, MKV)!
    MEDIA_EXT = {"image/png": ".png", "image/jpeg": ".jpg", "image/svg+xml": ".svg", "image/webp": ".webp", "image/gif": ".gif", "audio/mpeg": ".mp3", "audio/mp3": ".mp3", "audio/ogg": ".ogg", "audio/wav": ".wav", "audio/x-wav": ".wav", "audio/wave": ".wav", "video/mp4": ".mp4", "video/quicktime": ".mov", "video/x-matroska": ".mkv", "video/matroska": ".mkv", "video/mkv": ".mkv", "audio/x-matroska": ".mkv"}
    EXT_MIME = {"mp3": "audio/mpeg", "ogg": "audio/ogg", "oga": "audio/ogg", "wav": "audio/wav", "mp4": "video/mp4", "m4v": "video/mp4", "mov": "video/quicktime", "mkv": "video/x-matroska"}
    def mediaKind(e):
        m = String(e and e.mime or "")
        f = String(e and e.file or "")
        if regex(r"^audio\/", "").test(m) or regex(r"\.(mp3|ogg|oga|wav)$", "i").test(f):
            return "audio"
        if regex(r"^video\/", "").test(m) or regex(r"\.(mp4|m4v|mov|mkv)$", "i").test(f):
            return "video"
        return "image"
    def clock(sec):
        sec = Math.round(Number(sec) or 0)
        return Math.floor(sec / 60) + ":" + String(sec % 60).padStart(2, "0")
    # The right player for a media entry: a picture, an audio player or a video player
    def mediaTag(e, src, alt, lazy):
        k = mediaKind(e)
        if k == "audio" or k == "video":
            return playerTag(k, e, src, alt)
        return "<img src=\"" + esc(src) + "\" alt=\"" + esc(alt) + "\"" + (" loading=\"lazy\"" if lazy else "") + ">"
    # OpenDB's own music and video player: play, seek, time, volume, speed, download (and fullscreen for videos)
    RP_ICON = {"play": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M8 5.5v13l11-6.5z\" fill=\"currentColor\"/></svg>", "pause": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><rect x=\"6.5\" y=\"5\" width=\"4\" height=\"14\" rx=\"1.2\" fill=\"currentColor\"/><rect x=\"13.5\" y=\"5\" width=\"4\" height=\"14\" rx=\"1.2\" fill=\"currentColor\"/></svg>", "vol": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9.5h3.5L12 5.5v13l-4.5-4H4z\" fill=\"currentColor\"/><path d=\"M15.5 9a4.5 4.5 0 0 1 0 6M18 6.5a8 8 0 0 1 0 11\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"/></svg>", "mute": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9.5h3.5L12 5.5v13l-4.5-4H4z\" fill=\"currentColor\"/><path d=\"M16 9.5l5 5M21 9.5l-5 5\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"/></svg>", "dl": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M12 4v11m0 0l-4.5-4.5M12 15l4.5-4.5M5 19.5h14\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>", "full": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"}
    def playerTag(kind, e, src, alt):
        # the entry's own name, or (for a file linked from elsewhere) the file's name
        fromUrl = decodeURIComponent(String(src).split(regex(r"[?#]", ""))[0].split("/").pop() or "") if regex(r"^https?:", "").test(src) else ""
        name = e.id + extOf(e) if e.id else fromUrl or "media" + extOf(e)
        media = "<video class=\"rp-media\" playsinline preload=\"metadata\" src=\"" + esc(src) + "\" aria-label=\"" + esc(alt) + "\"></video>" if kind == "video" else "<audio class=\"rp-media\" preload=\"metadata\" src=\"" + esc(src) + "\" aria-label=\"" + esc(alt) + "\"></audio>"
        return "<div class=\"rp rp-" + kind + "\" data-rp>" + media + "<div class=\"rp-bar\">" + "<button type=\"button\" class=\"rp-play\" aria-label=\"Play\" title=\"Play (Space)\">" + RP_ICON.play + "</button>" + "<span class=\"rp-time\">0:00</span>" + "<input type=\"range\" class=\"rp-seek\" min=\"0\" max=\"1000\" step=\"1\" value=\"0\" aria-label=\"Seek\">" + "<span class=\"rp-dur\">" + (clock(e.duration) if e.duration else "0:00") + "</span>" + "<button type=\"button\" class=\"rp-mute\" aria-label=\"Mute\" title=\"Mute\">" + RP_ICON.vol + "</button>" + "<input type=\"range\" class=\"rp-vol\" min=\"0\" max=\"1\" step=\"0.05\" value=\"1\" aria-label=\"Volume\">" + "<button type=\"button\" class=\"rp-speed\" aria-label=\"Playback speed\" title=\"Playback speed\">1×</button>" + ("<button type=\"button\" class=\"rp-full\" aria-label=\"Fullscreen\" title=\"Fullscreen\">" + RP_ICON.full + "</button>" if kind == "video" else "") + "<a class=\"rp-dl\" href=\"" + esc(src) + "\" download=\"" + esc(name) + "\" aria-label=\"Download " + esc(name) + "\" title=\"Download " + esc(name) + "\">" + RP_ICON.dl + "<span>Download</span></a>" + "</div></div>"
    # one set of listeners runs every player on the page (players come and go with each page drawn)
    js(r"""(function wirePlayers() {
        const SPEEDS = [1, 1.25, 1.5, 2, 0.75];
        const parts = (el) => { const box = el.closest && el.closest('[data-rp]'); return box && { box, m: box.querySelector('.rp-media') }; };
        const paint = (box, m) => {
            const play = box.querySelector('.rp-play');
            play.innerHTML = m.paused ? RP_ICON.play : RP_ICON.pause;
            play.setAttribute('aria-label', m.paused ? 'Play' : 'Pause');
            box.classList.toggle('rp-on', !m.paused);
            const d = isFinite(m.duration) ? m.duration : 0;
            box.querySelector('.rp-time').textContent = clock(m.currentTime);
            if (d) box.querySelector('.rp-dur').textContent = clock(d);
            const seek = box.querySelector('.rp-seek');
            if (!box.dragging) seek.value = d ? Math.round(m.currentTime / d * 1000) : 0;
            seek.style.setProperty('--rp-p', (d ? m.currentTime / d * 100 : 0) + '%');
            const vol = box.querySelector('.rp-vol');
            vol.value = m.muted ? 0 : m.volume;
            vol.style.setProperty('--rp-p', (m.muted ? 0 : m.volume * 100) + '%');
            box.querySelector('.rp-mute').innerHTML = m.muted || !m.volume ? RP_ICON.mute : RP_ICON.vol;
        };
        const toggle = (m) => { if (m.paused) { document.querySelectorAll('[data-rp] .rp-media').forEach((o) => { if (o !== m) o.pause(); }); m.play().catch(() => {}); } else m.pause(); };
        document.addEventListener('click', (ev) => {
            const t = ev.target.closest && ev.target.closest('.rp-play, .rp-mute, .rp-speed, .rp-full, video.rp-media');
            const p = t && parts(t);
            if (!p) return;
            const { box, m } = p;
            if (t.matches('.rp-play, video.rp-media')) toggle(m);
            else if (t.matches('.rp-mute')) { m.muted = !m.muted; if (!m.muted && !m.volume) m.volume = 1; }
            else if (t.matches('.rp-speed')) { const n = SPEEDS[(SPEEDS.indexOf(m.playbackRate) + 1) % SPEEDS.length] || 1; m.playbackRate = n; t.textContent = n + '×'; }
            else if (t.matches('.rp-full')) { const f = box.requestFullscreen || box.webkitRequestFullscreen; if (document.fullscreenElement) document.exitFullscreen(); else if (f) f.call(box); }
            paint(box, m);
        });
        // Some hosts send a file only whole (no byte ranges), so the browser cannot jump past what has downloaded:
        // then the whole file is fetched once and played from memory, where every spot can be reached
        const reachable = (m, at) => { const r = m.seekable; for (let i = 0; i < r.length; i++) if (at >= r.start(i) && at <= r.end(i)) return true; return false; };
        function seekTo(box, m, at) {
            if (reachable(m, at) || m.src.startsWith('blob:') || m.src.startsWith('data:')) { m.currentTime = at; return; }
            box.pendingSeek = at;
            if (box.loadingWhole) return;
            box.loadingWhole = true;
            box.querySelector('.rp-time').textContent = '…';
            const wasPlaying = !m.paused;
            fetch(m.currentSrc || m.src).then((r) => { if (!r.ok) throw new Error(r.status); return r.blob(); }).then((blob) => {
                m.addEventListener('loadedmetadata', () => { m.currentTime = box.pendingSeek; if (wasPlaying) m.play().catch(() => {}); box.loadingWhole = false; }, { once: true });
                m.src = URL.createObjectURL(blob);
            }).catch(() => { box.loadingWhole = false; m.currentTime = at; });
        }
        document.addEventListener('input', (ev) => {
            const t = ev.target, p = t.classList && (t.classList.contains('rp-seek') || t.classList.contains('rp-vol')) && parts(t);
            if (!p) return;
            if (t.classList.contains('rp-seek')) { if (isFinite(p.m.duration)) seekTo(p.box, p.m, t.value / 1000 * p.m.duration); }
            else { p.m.volume = +t.value; p.m.muted = +t.value === 0; }
            paint(p.box, p.m);
        });
        // media events do not bubble, so they are caught on the way down
        ['timeupdate', 'loadedmetadata', 'play', 'pause', 'ended', 'volumechange', 'durationchange'].forEach((type) =>
            document.addEventListener(type, (ev) => { const m = ev.target; if (m.classList && m.classList.contains('rp-media')) paint(m.closest('[data-rp]'), m); }, true));
        // Space plays or pauses the player you last used (unless you are typing)
        document.addEventListener('keydown', (ev) => {
            if (ev.key !== ' ' || /^(INPUT|TEXTAREA|SELECT)$/.test(ev.target.tagName) || ev.target.isContentEditable) return;
            const p = ev.target.closest && ev.target.closest('[data-rp]');
            if (!p || ev.target.matches('a, input')) return;
            ev.preventDefault();
            toggle(p.querySelector('.rp-media'));
        });
    })();""")
    # Small previews for lists and the media grid: a still from a video, a note for music
    def mediaThumb(e, cls):
        k = mediaKind(e)
        if k == "audio":
            return "<span class=\"" + cls + " audio-thumb\" aria-hidden=\"true\">🎵" + ("<small>" + clock(e.duration) + "</small>" if e.duration else "") + "</span>"
        if k == "video":
            return "<span class=\"" + cls + " video-thumb\"><video muted preload=\"metadata\" src=\"" + esc(mediaSrc(e)) + "#t=0.5\" aria-hidden=\"true\"></video><span class=\"play\">▶</span>" + ("<small>" + clock(e.duration) + "</small>" if e.duration else "") + "</span>"
        return "<img class=\"" + cls + "\" src=\"" + esc(mediaSrc(e)) + "\" alt=\"" + esc("" if cls == "thumb" else e.title) + "\" loading=\"lazy\">"
    # ---------- Lites: code and files to share, like Gists! ----------
    # A lite is an entry whose body is a Keydown description followed by its files, each one fenced like this
    # (the fence is always longer than any run of ~ that starts a line inside the file):
    #   ~~~ file: hello.js
    #   console.log('Hi!');
    #   ~~~
    LITE_RE = regex(r"^(~{3,})[ \t]*file:[ \t]*([^\n]+?)[ \t]*\n([\s\S]*?)\n\1[ \t]*$", "gm")
    def liteSplit(body):
        files = []
        def replace_2(_, f, name, code):
            files.push({"name": name.trim(), "code": code})
            return ""
        desc = String(body or "").replace(regex(r"\r", "g"), "").replace(LITE_RE, replace_2).trim()
        return {"desc": desc, "files": files}
    def liteJoin(desc, files):
        def map_f(f):
            code = String(f.code or "").replace(regex(r"\r", "g"), "").replace(regex(r"\n+$", ""), "")
            def map_x(x):
                return x.length + 1
            runs = (code.match(regex(r"^~+", "gm")) or []).map(map_x)
            fence = "~".repeat(Math.max(3, *runs))
            return fence + " file: " + String(f.name).trim() + "\n" + code + "\n" + fence
        return [String(desc or "").trim()].concat((files or []).map(map_f)).filter(Boolean).join("\n\n")
    def liteExt(name):
        return ((regex(r"\.([a-z0-9]+)$", "i").exec(name or "") or [])[1] or "").toLowerCase()
    LITE_LANGS = {"js": "JavaScript", "mjs": "JavaScript", "cjs": "JavaScript", "jsx": "JavaScript", "ts": "TypeScript", "tsx": "TypeScript", "py": "Python", "jl": "Julia", "html": "HTML", "htm": "HTML", "css": "CSS", "json": "JSON", "kd": "Keydown", "kn": "Keydown", "md": "Markdown", "gdshader": "Godot Shader", "gd": "GDScript", "glsl": "GLSL", "frag": "GLSL", "vert": "GLSL", "rs": "Rust", "go": "Go", "c": "C", "h": "C", "cpp": "C++", "cs": "C#", "java": "Java", "kt": "Kotlin", "swift": "Swift", "rb": "Ruby", "lua": "Lua", "php": "PHP", "sh": "Shell", "bash": "Shell", "zsh": "Shell", "sql": "SQL", "svelte": "Svelte", "vue": "Vue", "elm": "Elm", "toml": "TOML", "yaml": "YAML", "yml": "YAML", "xml": "XML", "svg": "SVG", "zr": "Zonerider scene", "kv": "Inkpath drawing", "csv": "CSV", "txt": "Text", "bl": "BitLang", "r": "R", "pas": "Pascal"}
    def liteLang(name):
        return LITE_LANGS[liteExt(name)] or (liteExt(name).toUpperCase() if liteExt(name) else "Text")
    # A small highlighter for any language: comments, strings, numbers, keywords and (in markup) tags
    LITE_KW = Set(("and as async await bool break case catch class const continue def default defer del do elif else elseif end enum export extends false final finally float fn for from func function " + "global if impl import in int interface is lambda let local match mut new nil none None not null or package pass pub raise return self shader_type render_mode static struct super switch then this " + "throw true True False try type uniform use var varying vec2 vec3 vec4 mat4 sampler2D void where while with yield").split(" "))
    def liteHighlight(code, name):
        ext = liteExt(name)
        if regex(r"^(txt|md|kd|kn|csv)$", "").test(ext) or not ext:
            return esc(code)
        hash = regex(r"^(py|sh|bash|zsh|rb|jl|yaml|yml|toml|r|pl|conf|ini|gd)$", "").test(ext)
        markup = regex(r"^(html|htm|xml|svg|svelte|vue)$", "").test(ext)
        comments = ["<!--[\\s\\S]*?-->" if markup else "", "#[^\\n]*" if hash else "/\\*[\\s\\S]*?\\*/|//[^\\n]*", "--[^\\n]*" if regex(r"^(sql|lua|elm)$", "").test(ext) else ""].filter(Boolean).join("|")
        re = RegExp(["(" + comments + ")", "(\"(?:\\\\.|[^\"\\\\\\n])*\"|'(?:\\\\.|[^'\\\\\\n])*'|`(?:\\\\.|[^`\\\\])*`)", "(" + ("</?[A-Za-z][\\w:-]*|/?>" if markup else "(?!)") + ")", "(\\b(?:0x[0-9a-fA-F]+|\\d+(?:\\.\\d+)?(?:[eE][+-]?\\d+)?)\\b)", "([A-Za-z_$][\\w$]*)"].join("|"), "g")
        out = ""
        last = 0
        let m
        while (m := re.exec(code)):
            if not m[0]:
                re.lastIndex += 1
                continue
            out += esc(code.slice(last, m.index))
            t = esc(m[0])
            if m[1]:
                out += "<span class=\"lt-c\">" + t + "</span>"
            elif m[2]:
                out += "<span class=\"lt-s\">" + t + "</span>"
            elif m[3]:
                out += "<span class=\"lt-t\">" + t + "</span>"
            elif m[4]:
                out += "<span class=\"lt-n\">" + t + "</span>"
            elif m[5] and LITE_KW.has(m[5]):
                out += "<span class=\"lt-k\">" + t + "</span>"
            else:
                out += t
            last = re.lastIndex
        return out + esc(code.slice(last))
    def liteSize(code):
        b = Blob([code]).size
        return (b / 1024).toFixed(1) + " KB" if b > 1024 else b + " bytes"
    LITE_ICON = "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M6 3.5h8l4.5 4.5v12.5H6z\" fill=\"#fff\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linejoin=\"round\"/><path d=\"M14 3.5V8h4.5M9.5 13l-2 2 2 2M14.5 13l2 2-2 2\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"
    def liteFilesHtml(files, editable):
        if not files.length:
            return "<div class=\"empty\">No files yet!</div>"
        def map_f_2(f, i):
            n = f.code.split("\n").length
            def from_fn(_, k):
                return k + 1
            return "<section class=\"lite-file\" id=\"lite-file-" + i + "\"><header class=\"lite-head\"><span class=\"lite-name\">" + LITE_ICON + esc(f.name) + "</span><span class=\"lite-lang\">" + esc(liteLang(f.name)) + "</span><span class=\"lite-size\">" + n + " line" + ("" if n == 1 else "s") + " · " + liteSize(f.code) + "</span>" + ("" if editable else "<span class=\"lite-btns\"><button type=\"button\" class=\"gel small plain\" data-lite=\"copy\" data-i=\"" + i + "\">Copy</button><button type=\"button\" class=\"gel small plain\" data-lite=\"raw\" data-i=\"" + i + "\">Raw</button><button type=\"button\" class=\"gel small plain\" data-lite=\"dl\" data-i=\"" + i + "\">Download</button></span>") + "</header><div class=\"lite-code\"><pre class=\"lite-nums\" aria-hidden=\"true\">" + Array.from({"length": n}, from_fn).join("\n") + "</pre><pre class=\"lite-src\"><code>" + liteHighlight(f.code, f.name) + "</code></pre></div></section>"
        return "<div class=\"lite-files\">" + files.map(map_f_2).join("") + "</div>"
    # A .zip of every file (stored as they are: small code files gain little from squeezing)
    def fn_2():
        t = Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            c = n
            cfor let k = 0; k < 8; k += 1:
                c = 0xedb88320 ^ c >>> 1 if c & 1 else c >>> 1
            t[n] = c >>> 0
        return t
    CRC_T = fn_2()
    def crc32(b):
        c = 0xffffffff
        cfor let i = 0; i < b.length; i += 1:
            c = CRC_T[(c ^ b[i]) & 0xff] ^ c >>> 8
        return (c ^ 0xffffffff) >>> 0
    def zipFiles(files):
        enc = TextEncoder()
        parts = []
        dir = []
        def put(dv, list):
            def each_2([o, v, w]):
                return dv.setUint32(o, v >>> 0, True) if w == 4 else dv.setUint16(o, v, True)
            return list.forEach(each_2)
        off = 0
        dirSize = 0
        def each_f(f):
            name = enc.encode(f.name)
            data = enc.encode(f.code)
            crc = crc32(data)
            head = DataView(ArrayBuffer(30))
            put(head, [[0, 0x04034b50, 4], [4, 20, 2], [6, 0x0800, 2], [8, 0, 2], [10, 0, 2], [12, 0x21, 2], [14, crc, 4], [18, data.length, 4], [22, data.length, 4], [26, name.length, 2], [28, 0, 2]])
            cen = DataView(ArrayBuffer(46))
            put(cen, [[0, 0x02014b50, 4], [4, 20, 2], [6, 20, 2], [8, 0x0800, 2], [10, 0, 2], [12, 0, 2], [14, 0x21, 2], [16, crc, 4], [20, data.length, 4], [24, data.length, 4], [28, name.length, 2], [30, 0, 2], [32, 0, 2], [34, 0, 2], [36, 0, 2], [38, 0, 4], [42, off, 4]])
            parts.push(head.buffer, name, data)
            dir.push(cen.buffer, name)
            off += 30 + name.length + data.length
            dirSize += 46 + name.length
        files.forEach(each_f)
        end = DataView(ArrayBuffer(22))
        put(end, [[0, 0x06054b50, 4], [8, files.length, 2], [10, files.length, 2], [12, dirSize, 4], [16, off, 4]])
        return Blob(parts.concat(dir, [end.buffer]), {"type": "application/zip"})
    # the preview panel (opendb/lite-preview.js): the lite's choice (preview: header), or the best one its files allow
    PREVIEW_CHOICES = [["auto", "Automatic (the best one the files allow)"], ["html", "Web page (.html, with its .css and .js)"], ["css", "CSS on a sample page"], ["svelte", "Svelte components (App.svelte)"], ["python", "Python terminal (main.py)"], ["zonerider", "Zonerider scene (.zr or .gltf)"], ["godot", "Godot shader on a 3D shape (.gdshader)"], ["keydown", "Keydown (.kd, .kn or .md)"], ["none", "No preview"]]
    def litePreview(box, files, chosen):
        if not box:
            return
        k = window.LitePreview.auto(files, chosen) if window.LitePreview else None
        if not k:
            box.remove()
            return
        window.LitePreview.mount(box, files, k)
    def wireLiteButtons(root, files):
        def each_b(b):
            def onclick_2():
                f = files[+b.dataset.i]
                if not f:
                    return
                if b.dataset.lite == "copy":
                    copy(f.code)
                elif b.dataset.lite == "dl":
                    download(f.name, f.code, "text/plain")
                else:
                    window.open(URL.createObjectURL(Blob([f.code], {"type": "text/plain;charset=utf-8"})), "_blank", "noopener")
            b.onclick = onclick_2
        root.querySelectorAll("[data-lite]").forEach(each_b)
    # ---------- Keydown (the Radii Office formatting language) + LaTeX + OpenDB links ----------
    # LaTeX: $inline$ and $$display$$ math, drawn by KaTeX (or shown as source until it loads)
    def tex(src, display):
        if window.katex:
            try:
                return window.katex.renderToString(src, {"displayMode": display, "throwOnError": False, "output": "htmlAndMathml"})
            except Exception as e:
                # fall through to the source
                pass
        return "<code class=\"tex-raw\">" + esc("$$" + src + "$$" if display else "$" + src + "$") + "</code>"
    # One line of Keydown: OpenDB's extras are set aside first, so Keydown never touches them
    def inline(text, notes):
        store = []
        def stash(html):
            store.push(html)
            return "\u0001" + (store.length - 1) + "\u0001"
        s = String(text)
        def replace_3(_, t, st):
            return stash("<code class=\"kd-cb" + (" kd-ic kd-ic-" + st if st else "") + "\">" + esc(t) + "</code>")
        s = s.replace(regex(r"`([^`\n]+)`(?:\{(terminal|dark|paper|blueprint|neon|ember|gel|key)\})?", "g"), replace_3)
        # {{templates}} and {{live values}} first, so a "$" inside them is never read as math
        def replace_4(_, raw):
            return stash(tplInline(raw))
        s = s.replace(regex(r"\{\{([^{}]+)\}\}", "g"), replace_4)
        def replace_5():
            return stash("$")
        s = s.replace(regex(r"\\\$", "g"), replace_5)
        def replace_6(_, t):
            return stash(tex(t.trim(), True))
        s = s.replace(regex(r"\$\$([\s\S]+?)\$\$", "g"), replace_6)
        def replace_7(_, pre, t):
            return pre + stash(tex(t, False))
        s = s.replace(regex(r"(^|[^\w$])\$(?=\S)([^$\n]*?\S)\$(?![\w$])", "g"), replace_7)
        def replace_8(_, id, label):
            e = byId.get(id)
            const text = esc(label or (e.title if e else id))
            return stash("<a href=\"#/e/" + id + "\">" + text + "</a>" if e else "<a class=\"missing\" href=\"#/new/article?id=" + id + "\" title=\"No entry yet: write it!\">" + text + "</a>")
        s = s.replace(regex(r"\[\[([a-z0-9-]+)(?:\|([^\]]+))?\]\]", "g"), replace_8)
        def replace_9(_, t, u):
            return stash("<a href=\"" + esc(u) + "\"" + ("" if u[0] == "#" else " target=\"_blank\" rel=\"noopener noreferrer\"") + ">" + esc(t) + "</a>")
        s = s.replace(regex(r"\[([^\]]+)\]\(((?:https?:\/\/|mailto:|#)[^)\s]+)\)", "g"), replace_9)
        def replace_10(_, pre, u):
            return pre + stash("<a href=\"" + esc(u) + "\" target=\"_blank\" rel=\"noopener noreferrer\">" + esc(u) + "</a>")
        s = s.replace(regex(r"(^|[\s(])(https?:\/\/[^\s<)\u0001]+)", "g"), replace_10)
        def replace_11(_, n):
            if not notes.order.includes(n):
                notes.order.push(n)
            k = notes.order.indexOf(n) + 1
            return stash("<sup id=\"ref-" + esc(n) + "\"><a href=\"#fn-" + esc(n) + "\" data-scroll>[" + k + "]</a></sup>")
        s = s.replace(regex(r"\[\^([\w-]+)\]", "g"), replace_11)
        # Writeout's toolbar formatting as Keydown: [words]{color=#dc2626 bg=#fde047 font="Georgia" size=24px weight=600}
        if window.kdDoc and kdDoc.styleCss:
            cfor let again = 0, before; again < 8; again += 1:
                # styled words can hold styled words, so repeat (innermost first)
                before = s
                def replace_m(m, body, attrs):
                    css = kdDoc.styleCss(attrs)
                    return stash("<span style=\"" + css + "\">" + inline(body, notes) + "</span>") if css else m
                s = s.replace(regex(r'\[([^[\]\n]+)\]\{((?:\s*(?:color|bg|font|size|weight)=(?:"[^"\n]*"|[^\s}"]+))+\s*)\}', "g"), replace_m)
                if s == before:
                    break
        html = window.kdRender(s) if typeof(window.kdRender) == "function" else esc(s)
        def replace_12(_, i):
            return store[+i]
        return html.replace(regex(r"\u0001(\d+)\u0001", "g"), replace_12)
    # "> " lines: a quote (a last "— Name" line says who said it), or a callout box when the first line is [!NOTE], [!TIP],
    # [!IMPORTANT], [!WARNING], [!CAUTION] or OpenDB's own [!FACT] ("Did you know?")
    # (an icon written as a name, like 'info', is a glossy picture from icons/)
    CALLOUTS = {"NOTE": ["info", "Note"], "TIP": ["tip", "Tip"], "IMPORTANT": ["❗", "Important"], "WARNING": ["⚠️", "Warning"], "CAUTION": ["🛑", "Caution"], "FACT": ["✨", "Did you know?"]}
    def quoteBlock(body, notes):
        m = regex(r"^\[!([A-Za-z]+)\]\s*(.*)$", "").exec(body[0] or "")
        kind = m[1].toUpperCase() if m and CALLOUTS[m[1].toUpperCase()] else None
        if not kind:
            by = ""
            if body.length > 1 and regex(r"^(—|--)\s*\S", "").test(body[body.length - 1]):
                by = body.pop().replace(regex(r"^(—|--)\s*", ""), "")
            def keep_l(l):
                return l.trim() != ""
            const text = body.filter(keep_l)
            def map_l_2(l):
                return inline(l, notes)
            return "<blockquote class=\"odb-quote\">" + text.map(map_l_2).join("<br>") + ("<cite>— " + inline(by, notes) + "</cite>" if by else "") + "</blockquote>"
        def keep_l_2(l):
            return l.trim() != ""
        const text = [m[2]].concat(body.slice(1)).filter(keep_l_2)
        def map_l_3(l):
            return inline(l, notes)
        return "<div class=\"odb-callout odb-callout-" + kind.toLowerCase() + "\" role=\"note\"><div class=\"odb-callout-title\">" + (tplIcon(CALLOUTS[kind][0], "odb-callout-icon") if regex(r"^[a-z]+$", "").test(CALLOUTS[kind][0]) else "<span aria-hidden=\"true\">" + CALLOUTS[kind][0] + "</span>") + " " + CALLOUTS[kind][1] + "</div>" + ("<div class=\"odb-callout-body\">" + text.map(map_l_3).join("<br>") + "</div>" if text.length else "") + "</div>"
    def renderKd(src, entry):
        return renderKdHtml(src, entry)
    def renderKdHtml(src, entry):
        tplCtx = entry or None
        lines = String(src or "").replace(regex(r"\r", "g"), "").split("\n")
        notes = {"order": [], "defs": {}}
        out = []
        para = []
        def flush():
            if para.length:
                def map_l_4(l):
                    return inline(l, notes)
                out.push("<p>" + para.map(map_l_4).join("<br>") + "</p>")
                para.length = 0
        cfor let i = 0; i < lines.length; i += 1:
            t = lines[i].trim()
            let m
            # ;;pk{ Poolside Keydown } over one or several lines is read as ONE block (Keydown Next draws it live afterwards)
            if t.startsWith(";;pk{") and window.PK and window.kdDoc and kdDoc.textToHtml:
                acc = ""
                end = -1
                j = i
                cfor ; j < lines.length and j - i < 150; j += 1:
                    acc += ("\n" if j > i else "") + (lines[j].replace(regex(r"^\s+", ""), "") if j == i else lines[j])
                    depth = 0
                    cfor let k = 4; k < acc.length; k += 1:
                        c = acc[k]
                        if c == "{":
                            depth += 1
                        elif c == "}":
                            depth -= 1
                            if not depth:
                                end = k
                                break
                    if end >= 0:
                        break
                if end >= 0 and not acc.slice(end + 1).trim():
                    flush()
                    srcText = acc.slice(0, end + 1)
                    inner = srcText.slice(srcText.indexOf("{") + 1, srcText.lastIndexOf("}")).replace(regex(r"^\n", ""), "").replace(regex(r"\n$", ""), "")
                    let body
                    try:
                        body = kdDoc.textToHtml(window.PK.toKD(inner), {"notes": {}})
                    except Exception as e:
                        body = esc(srcText)
                    if body.indexOf("us-chip") != -1:
                        try:
                            if typeof(kdEnsureUniqueStyles) == "function":
                                kdEnsureUniqueStyles()
                        except Exception as e:
                            pass
                    # (Poolside styles from Poolside Style Lookup need the Unique Styles sheet)
                    out.push("<div class=\"kdx kdx-block kdx-pk kd-pk\" contenteditable=\"false\" data-kd-src=\"" + esc(srcText) + "\">" + body + "</div>")
                    i = j
                    continue
            if regex(r"^```", "").test(t):
                flush()
                const body = []
                cfor i += 1; i < lines.length and not regex(r"^```", "").test(lines[i].trim()); i += 1:
                    body.push(lines[i])
                out.push(codeFence(t.slice(3), body))
                continue
            if not t:
                flush()
                continue
            # @@table=[a1h:'Name',b1:'Score',a2:'Ann'...]{style}: a table, cell by cell (drawn by keydown-doc.js)
            if t.startsWith("@@table=[") and window.kdDoc and kdDoc.atTableHtml:
                h = kdDoc.atTableHtml(t)
                if h:
                    flush()
                    try:
                        if window.RadiiTable:
                            window.RadiiTable.injectCss()
                    except Exception as e:
                        pass
                    out.push("<div class=\"odb-table\">" + h + "</div>")
                    continue
            # {align=center} at the start of a line (Writeout's align buttons, saved as Keydown)
            if (m := regex(r"^\{align=(left|center|right|justify)\}\s*(.*)$", "").exec(t)):
                flush()
                out.push("<p style=\"text-align: " + m[1] + "\">" + inline(m[2], notes) + "</p>")
                continue
            # styled quotes: !> ?> >> %> *> +> -> => ~> $> #> ^> @> &>
            subs = regex(r"^-#\s+(\S.*)$", "").exec(t)
            if subs:
                flush()
                out.push("<div class=\"kd-subtext\">" + inline(subs[1], notes) + "</div>")
                continue
            bqs = regex(r"^(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>)\s+(\S.*)$", "").exec(t)
            if bqs:
                flush()
                out.push("<blockquote class=\"blockquote-list kd-bq kd-bq-" + {"!>": "neon", "?>": "glass", ">>": "pull", "%>": "gradient", "*>": "marker", "+>": "green", "->": "red", "=>": "dashed", "~>": "whisper", "$>": "paper", "#>": "terminal", "^>": "ribbon", "@>": "bubble", "&>": "card"}[bqs[1]] + "\">" + inline(bqs[2], notes) + "</blockquote>")
                continue
            if regex(r"^>", "").test(t):
                flush()
                const body = []
                cfor ; i < lines.length and regex(r"^>", "").test(lines[i].trim()); i += 1:
                    body.push(lines[i].trim().replace(regex(r"^>\s?", ""), ""))
                i -= 1
                out.push(quoteBlock(body, notes))
                continue
            # a line indented with tabs (Writeout and Bitbook's Indent saves it that way) stays indented
            tabs = (regex(r"^\t+", "").exec(lines[i]) or [""])[0].length
            if tabs and not regex(r"^(#{1,4}|[*+\-.~=])\s", "").test(t):
                flush()
                out.push("<p class=\"odb-indent\" style=\"margin-left: " + Math.min(8, tabs) * 2.5 + "rem\">" + inline(t, notes) + "</p>")
                continue
            # a template alone on its line: a notice box, a hatnote or the stub note
            if (m := regex(r"^\{\{([^{}]+)\}\}$", "").exec(t)) and findTpl(m[1]) and findTpl(m[1]).kind != "inline":
                flush()
                out.push(tplBlock(m[1]))
                continue
            # Line shortcuts: "# " "## " "### " headings, "#### " the mega header, "* " a bullet!
            # (the text inside is drawn like any other line, so **bold**, links and math work in it too)
            ls = regex(r"^(#{1,4}|[*+\-.~=])\s+(\S.*)$", "").exec(t)
            if ls:
                flush()
                cls = "bulleted-list" + ({"-": " kd-bl-dash", "+": " kd-bl-plus", ".": " kd-bl-ring", "~": " kd-bl-diamond", "=": " kd-bl-arrow"}[ls[1]] or "") if ls[1].charAt(0) != "#" else ["header-1", "header-2", "header-3", "mega-header"][ls[1].length - 1]
                const anchor = "" if ls[1].charAt(0) != "#" else " id=\"s-" + ls[2].toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "") + "\""
                out.push("<div class=\"kd-line\"" + anchor + "><span class=\"" + cls + "\">" + inline(ls[2], notes) + "</span></div>")
                continue
            if (m := regex(r"^\[\^([\w-]+)\]:\s*(.*)$", "").exec(t)):
                flush()
                notes.defs[m[1]] = m[2]
                continue
            if (m := regex(r"^!\[([^\]]*)\]\(([^)\s]+)\)$", "").exec(t)):
                flush()
                alt = m[1]
                target = m[2]
                let src = None
                link = None
                ent = {"file": target}
                if target.startsWith("media:"):
                    const e = byId.get(target.slice(6))
                    if e and e.type == "media":
                        src = mediaSrc(e)
                        link = "#/e/" + e.id
                        ent = e
                elif regex(r"^https:\/\/", "").test(target):
                    src = target
                # pictures link to their page; players stay clickable, so the caption links instead
                still = mediaKind(ent) == "image"
                cap = inline(alt, notes) if alt else ""
                out.push("<figure>" + ("<a href=\"" + link + "\">" if link and still else "") + mediaTag(ent, src, alt, True) + ("</a>" if link and still else "") + ("<figcaption>" + ("<a href=\"" + link + "\">" + (cap or "About this file") + "</a>" if link and not still else cap) + "</figcaption>" if cap or link and not still else "") + "</figure>" if src else "<p class=\"muted\">[missing media: " + esc(target) + "]</p>")
                continue
            if regex(r"^\$\$[\s\S]*\$\$$", "").test(t):
                flush()
                out.push("<div class=\"tex-block\">" + inline(t, notes) + "</div>")
                continue
            # whole-line Keydown pieces stand on their own: ::blocks, headings and list items
            hm = regex(r"^~(MH|H1|H2|H3)~(.*)~\1~$", "").exec(t)
            if regex(r"^::[a-z]+(\{[^}]*\})?$", "").test(t) or hm or regex(r"^~(BUL|BQ)~.*~\1~$", "").test(t):
                flush()
                const anchor = " id=\"s-" + hm[2].toLowerCase().replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-|-$", "g"), "") + "\"" if hm else ""
                out.push("<div class=\"kd-line\"" + anchor + ">" + inline(t, notes) + "</div>")
                continue
            para.push(t)
        flush()
        # footnotes become a numbered list where they were cited from
        def keep_n(n):
            return notes.defs[n] != undefined
        used = notes.order.filter(keep_n)
        if used.length:
            def map_n(n):
                return "<li id=\"fn-" + esc(n) + "\">" + inline(notes.defs[n], {"order": []}) + " <a href=\"#ref-" + esc(n) + "\" data-scroll title=\"Back to the text\">↩</a></li>"
            out.push("<ol class=\"refs\">" + used.map(map_n).join("") + "</ol>")
        return out.join("")
    # The editor's Keydown guide starts with OpenDB's own extras: quotes, callout boxes and indents, each with a live preview
    def EXTRAS_GUIDE():
        rows = [["> A quote\n> — Who said it", "A quote"], ["> [!NOTE] Something worth knowing", "Note"], ["> [!TIP] A helpful hint", "Tip"], ["> [!IMPORTANT] Do not miss this", "Important"], ["> [!WARNING] Be careful here", "Warning"], ["> [!CAUTION] This can go wrong", "Caution"], ["> [!FACT] A fun fact", "Did you know?"], ["\tA line indented with a tab", "Indented line"]]
        def map_r(r):
            return "<div class=\"kd-guide-row\"><code>" + esc(r[0]).replace(regex(r"\n", "g"), "<br>").replace(regex(r"\t", "g"), "⇥ ") + "</code><span>" + renderKd(r[0]) + "</span></div>"
        return "<div class=\"kd-guide-group\"><div class=\"kd-guide-title\">OpenDB extras: quotes, callout boxes and indents (" + rows.length + ")</div>" + rows.map(map_r).join("") + "<div class=\"kd-guide-row\"><span>Several \"&gt; \" lines in a row make one box; \"&gt; [!FACT]\" is OpenDB's own!</span></div></div>"
    # The Highlight button's styles, straight from Keydown's own lists (so new styles show up by themselves)
    HL_COLOR_NAMES = {"R": "Red", "O": "Orange", "GL": "Gold", "Y": "Yellow", "L": "Lime", "G": "Green", "TU": "Turquoise", "T": "Teal", "C": "Cyan", "B": "Blue", "PR": "Purple", "PK": "Pink", "W": "White", "FG": "Fog", "SL": "Slate", "BK": "Black"}
    def hlColor(d):
        m = regex(r"([A-Z]{1,2})[#%^+:;]$", "").exec(d.o)
        return m and HL_COLOR_NAMES[m[1]] or d.o
    def hlPreview(d):
        return window.kdRender(d.o + hlColor(d) + d.c) if typeof(window.kdRender) == "function" else esc(d.o + hlColor(d) + d.c)
    SERIES_NAMES = ["Bevels", "Stripes", "Halos", "Dots", "Shelves", "Corners", "Rings", "Frames", "Bands", "Stitches", "Pebbles", "Rulers", "Waves", "Checks", "Bookends", "Sparkles", "Grids", "Insets", "Glows", "Beads"]
    def hlGroups():
        # global KD_HL, KD_CORE
        hl = KD_HL if typeof(KD_HL) != "undefined" else []
        core = KD_CORE if typeof(KD_CORE) != "undefined" else []
        def ends(c):
            def keep_d(d):
                return d.c == c
            return hl.filter(keep_d)
        def cls(re):
            def keep_d_2(d):
                return re.test(d.cls or "") and d.o != "!#A#"
            return core.filter(keep_d_2)
        def cats(list):
            def map_2([name, items]):
                return {"name": name, "items": items}
            def keep_c(c):
                return c.items.length
            return list.map(map_2).filter(keep_c)
        def keep_d_3(d):
            return regex(r"^#[A-Z]+\($", "").test(d.o)
        def map_n_2(n, i):
            return [i + 1 + ". Gel " + n, cls(RegExp("^gel-sx-chip gel-sx-" + (i + 1) + " "))]
        return [{"name": "Annotate styles", "cats": cats([["Gel Highlights  #color#text##", ends("##")], ["Gel Underlines  #color#text#_", ends("#_")], ["Gel Strikes  #color#text#~", ends("#~")], ["Gel Boxes  #color#text#=", ends("#=")], ["Corner Brackets  #color#text#]", ends("#]")], ["Gel Selects  #color#text#-", ends("#-")], ["Color Inks  #color(text)", hl.filter(keep_d_3)]])}, {"name": "Annotate styles by name", "cats": cats([["#color.name(text)", KD_AN_GUIDE if typeof(KD_AN_GUIDE) != "undefined" else []]])}, {"name": "Gel Orb cousins", "cats": cats([["Gel Beacons  =+color+=text=+color+=", cls(regex(r"^gel-beacon-chip ", ""))]])}, {"name": "Bubble Chip cousins", "cats": cats([["Bubble Chips  #color#text#", cls(regex(r"^gel-bubble-chip ", ""))], ["Gloss Pills  %color%text%", cls(regex(r"^gel-pill-chip ", ""))], ["Gel Flags  #%.color%.text%.", cls(regex(r"^gel-flag-chip ", ""))], ["Gel Tabs  #&.color&.text&.", cls(regex(r"^gel-tab-chip ", ""))], ["Gel Drops  #+color+text+", cls(regex(r"^gel-drop-chip ", ""))], ["Gel Splits  #:color:text:", cls(regex(r"^gel-split-chip ", ""))], ["Gel Lenses  #;color;text;", cls(regex(r"^gel-lens-chip ", ""))], ["Jelly Chips  #/color/text/", cls(regex(r"^jelly-chip ", ""))], ["Jelly Bean Chips  #/color=text=", cls(regex(r"^gel-jbean-chip ", ""))], ["Gummy Chips  #/color~text~", cls(regex(r"^gel-gummy-chip ", ""))], ["Layered Jelly Chips  #/color+text+", cls(regex(r"^gel-jlayer-chip ", ""))], ["Jelly Cube Chips  #/color^text^", cls(regex(r"^gel-jcube-chip ", ""))], ["Fruit Jelly Chips  #/color%text%", cls(regex(r"^gel-jfruit-chip ", ""))], ["Jelly Drop Chips  #/color!text!", cls(regex(r"^gel-jdrop-chip ", ""))], ["Swirl Jelly Chips  #/color?text?", cls(regex(r"^gel-jswirl-chip ", ""))], ["Jelly Tart Chips  #/color#text#", cls(regex(r"^gel-jtart-chip ", ""))], ["Wobble Ring Chips  #/color-text-", cls(regex(r"^gel-jwobble-chip ", ""))], ["Glitter Jelly Chips  #/color.text.", cls(regex(r"^gel-jglit-chip ", ""))], ["Star Jelly Chips  #/color*text*", cls(regex(r"^gel-jstar-chip ", ""))], ["Jelly Egg Chips  #/color@text@", cls(regex(r"^gel-jegg-chip ", ""))], ["Jelly Worm Chips  #/color&text&", cls(regex(r"^gel-jworm-chip ", ""))], ["Citrus Jelly Chips  #/color$text$", cls(regex(r"^gel-jcitrus-chip ", ""))], ["Stripe Jelly Chips  #/color|text|", cls(regex(r"^gel-jstripe-chip ", ""))], ["Heart Jelly Chips  #/color<text<", cls(regex(r"^gel-jheart-chip ", ""))], ["Jelly Capsule Chips  #/color>text>", cls(regex(r"^gel-jpill-chip ", ""))], ["Boba Jelly Chips  #/color_text_", cls(regex(r"^gel-jboba-chip ", ""))], ["Molded Jelly Chips  #/color[text[", cls(regex(r"^gel-jmold-chip ", ""))], ["Jelly Splat Chips  #/color]text]", cls(regex(r"^gel-jsplat-chip ", ""))], ["Frosted Jelly Chips  #/color{text{", cls(regex(r"^gel-jfrost-chip ", ""))], ["Ice Jelly Chips  #/color}text}", cls(regex(r"^gel-jice-chip ", ""))], ["Glow Jelly Chips  #/color(text(", cls(regex(r"^gel-jglow-chip ", ""))], ["Marbled Jelly Chips  #/color)text)", cls(regex(r"^gel-jmarble-chip ", ""))], ["Dusk Jelly Chips  #/color\"text\"", cls(regex(r"^gel-jdusk-chip ", ""))], ["Double Wobble Chips  #/color1text1", cls(regex(r"^gel-jdring-chip ", ""))], ["Dashed Wobble Chips  #/color2text2", cls(regex(r"^gel-jdash-chip ", ""))], ["Drippy Wobble Chips  #/color3text3", cls(regex(r"^gel-jdrip-chip ", ""))], ["Beaded Wobble Chips  #/color4text4", cls(regex(r"^gel-jbead-chip ", ""))], ["Gel Labels  #&color&text&", cls(regex(r"^gel-label-chip ", ""))], ["Gel Aqua  #@color@text@", cls(regex(r"^gel-aqua-chip ", ""))], ["Gel Glacier Chips  -#color#text#", cls(regex(r"^gel-glacier-chip ", ""))], ["Aero Prism Capsule Chips  %prism.N(text)", cls(regex(r"^prism-cap ", ""))], ["Aero Jelly Bubble Chips  %jelly.CODE(text)", cls(regex(r"^jelly-bub ", ""))], ["Milky Gel Lozenge Chips  %milk.COLOR(text)", cls(regex(r"^milk-gel ", ""))], ["Liquid Pool Chips  %floor.COLOR(text)", cls(regex(r"^gel-floor-chip ", ""))], ["Dual-Edge Glass Lens Chips  %edge.COLOR(text)", cls(regex(r"^gel-dual-chip ", ""))], ["Gel Bingo Chips  %bingo.COLOR(text)", cls(regex(r"^gel-bingo-chip ", ""))], ["Gel Game Chips  %game.COLOR(text)", cls(regex(r"^gel-game-chip ", ""))], ["Sea-Glass Pebble Chips  %sea.COLOR(text)", cls(regex(r"^sea-glass-chip ", ""))], ["Gel Cling Chips  %cling.COLOR(text)", cls(regex(r"^gel-cling-chip ", ""))], ["Gel Sweep Chips  #];color];text];", cls(regex(r"^gel-sweep-chip ", ""))], ["Gel Stripey Chips  #,;color,;text,;", cls(regex(r"^gel-stripey-chip ", ""))], ["Gel Dotty Chips  #_;color_;text_;", cls(regex(r"^gel-dotty-chip ", ""))], ["Gel Cushion Chips  #>;color>;text>;", cls(regex(r"^gel-cushion-chip ", ""))], ["Gel Aurora Chips  #-;color-;text-;", cls(regex(r"^gel-aurora-chip ", ""))], ["Gel Sorbet Chips  #?;color?;text?;", cls(regex(r"^gel-sorbet-chip ", ""))], ["Gel Marble Chips  #.;color.;text.;", cls(regex(r"^gel-marble-chip ", ""))], ["Gel Pop Chips  #(;color(;text(;", cls(regex(r"^gel-pop-chip ", ""))], ["Gel Keyline Chips  #/;color/;text/;", cls(regex(r"^gel-keyline-chip ", ""))], ["Gel Leaf Chips  #<;color<;text<;", cls(regex(r"^gel-leaf-chip ", ""))], ["Gel Sachet Chips  #@;color@;text@;", cls(regex(r"^gel-sachet-chip ", ""))], ["Gel Satin Chips  #:,color:,text:,", cls(regex(r"^gel-satin-chip ", ""))], ["Gel Mist Chips  #;,color;,text;,", cls(regex(r"^gel-gmist-chip ", ""))], ["Gel Lens Chips  #?,color?,text?,", cls(regex(r"^gel-glens-chip ", ""))], ["Gel Glass Chips  #|,color|,text|,", cls(regex(r"^gel-gglass-chip ", ""))], ["Gel Pearl Chips  #$,color$,text(,", cls(regex(r"^gel-gpearl-chip ", ""))], ["Gel Pool Chips  #/,color/,text/,", cls(regex(r"^gel-gpool-chip ", ""))], ["Gel Wave Chips  #_,color_,text_,", cls(regex(r"^gel-gwave-chip ", ""))], ["Gel Frost Chips  #<,color<,text<,", cls(regex(r"^gel-gfrost-chip ", ""))], ["Gel Halo Chips  #>,color>,text>,", cls(regex(r"^gel-halo-chip ", ""))], ["Gel Cell Chips  #-,color-,text-,", cls(regex(r"^gel-cell-chip ", ""))], ["Gel Flow Chips  #.,color.,text.,", cls(regex(r"^gel-flow-chip ", ""))], ["Gel Dewdrop Chips  #=,color=,text=,", cls(regex(r"^gel-gdew-chip ", ""))], ["Gel Air Chips  #~,color~,text~,", cls(regex(r"^gel-gair-chip ", ""))], ["Pearl Chips  #%,color%,text%,", cls(regex(r"^gel-pearl-chip ", ""))], ["Peppermint Chips  #&,color&,text&,", cls(regex(r"^gel-peppermint-chip ", ""))], ["Neon Chips  #^,color^,text^,", cls(regex(r"^gel-neon-chip ", ""))], ["Facet Chips  #+,color+,text+,", cls(regex(r"^gel-facet-chip ", ""))], ["Lumen Chips  #!,color!,text!,", cls(regex(r"^gel-lumen-chip ", ""))], ["Sunray Chips  #*,color*,text*,", cls(regex(r"^gel-sunray-chip ", ""))], ["Gleam Chips  #^;color^;text^;", cls(regex(r"^gel-gleam-chip ", ""))], ["Crescent Chips  #&;color&;text&;", cls(regex(r"^gel-crescent-chip ", ""))], ["Cabochon Chips  #%;color%;text%;", cls(regex(r"^gel-cabochon-chip ", ""))], ["Glassbar Chips  #+;color+;text+;", cls(regex(r"^gel-glassbar-chip ", ""))], ["Glimmer Chips  #!;color!;text!;", cls(regex(r"^gel-glimmer-chip ", ""))], ["Visor Chips  #:;color:;text:;", cls(regex(r"^gel-visor-chip ", ""))], ["Dewdrop Chips  #||color||text||", cls(regex(r"^gel-dewdrop-chip ", ""))], ["Chrome Chips  #==color==text==", cls(regex(r"^gel-chrome-chip ", ""))], ["Gem Chips  #<<color<<text<<", cls(regex(r"^gel-gem-chip ", ""))], ["Ember Chips  #>>color>>text>>", cls(regex(r"^gel-ember-chip ", ""))], ["Syrup Chips  #~~color~~text~~", cls(regex(r"^gel-syrup-chip ", ""))], ["Enamel Chips  #!!color!!text!!", cls(regex(r"^gel-enamel-chip ", ""))], ["Soda Chips  #::color::text::", cls(regex(r"^gel-soda-chip ", ""))], ["Ripple Chips  #^^color^^text^^", cls(regex(r"^gel-ripple-chip ", ""))], ["Peel Chips  #&&color&&text&&", cls(regex(r"^gel-peel-chip ", ""))], ["Opal Chips  #++color++text++", cls(regex(r"^gel-opal-chip ", ""))], ["Quilt Chips  #((color((text((", cls(regex(r"^gel-quilt-chip ", ""))], ["Polka Chips  #))color))text))", cls(regex(r"^gel-polka-chip ", ""))], ["Silk Chips  #%%color%%text%%", cls(regex(r"^gel-silk-chip ", ""))], ["Vignette Chips  #|;color|;text|;", cls(regex(r"^gel-vignette-chip ", ""))], ["Pane Chips  #=;color=;text=;", cls(regex(r"^gel-pane-chip ", ""))], ["Flare Chips  #}}color}}text}}", cls(regex(r"^gel-flare-chip ", ""))], ["Cap Chips  #~;color~;text~;", cls(regex(r"^gel-cap-chip ", ""))], ["Rain Chips  #,,color,,text,,", cls(regex(r"^gel-rain-chip ", ""))], ["Slide Chips  #--color--text--", cls(regex(r"^gel-slide-chip ", ""))], ["Bokeh Chips  #]]color]]text]]", cls(regex(r"^gel-bokeh-chip ", ""))], ["Glint Chips  #|color|text|", cls(regex(r"^gel-glint-chip ", ""))], ["Backlit Chips  #=color=text=", cls(regex(r"^gel-backlit-chip ", ""))], ["Ring Chips  #<color<text<", cls(regex(r"^gel-ring-chip ", ""))], ["Obsidian Chips  #_color_text_", cls(regex(r"^gel-obsidian-chip ", ""))], ["Prism Chips  #$color$text$", cls(regex(r"^gel-prism-chip ", ""))], ["Tide Chips  #!color!text!", cls(regex(r"^gel-tide-chip ", ""))], ["Well Chips  #~color~text~", cls(regex(r"^gel-well-chip ", ""))], ["Satin Chips  #!color!text!", cls(regex(r"^gel-satin-chip ", ""))], ["Gel Satin  #?color?text?", cls(regex(r"^gel-glaze-chip ", ""))], ["Gel Speech  ^^color^text^^", cls(regex(r"^gel-speech-chip ", ""))], ["Gel Tickets  !!color!text!!", cls(regex(r"^gel-ticket-chip ", ""))], ["Gel Arrows  ??color?text??", cls(regex(r"^gel-arrow-chip ", ""))], ["Gel Dogears  ,,color,text,,", cls(regex(r"^gel-dogear-chip ", ""))], ["Gel Keycaps  __color_text__", cls(regex(r"^gel-keycap-chip ", ""))], ["Aero Chips  ++color+text++", cls(regex(r"^gel-aero-chip ", ""))], ["Aero Glass Chips  ++color=text++", cls(regex(r"^gel-aeroglass-chip ", ""))], ["Aero Orb Chips  ++color*text++", cls(regex(r"^gel-aeroorb-chip ", ""))], ["Aero Glow Chips  ++color^text++", cls(regex(r"^gel-aeroglow-chip ", ""))], ["Aero Ring Chips  ++color:text++", cls(regex(r"^gel-aeroring-chip ", ""))], ["Aero Bubble Chips  ++color!text++", cls(regex(r"^gel-aerobubble-chip ", ""))], ["Aero Toast Chips  ++color~text++", cls(regex(r"^gel-aerotoast-chip ", ""))], ["Aero Notice Chips  ++color%text++", cls(regex(r"^gel-aeronotice-chip ", ""))], ["Aero Mark Chips  ++color?text++", cls(regex(r"^gel-aeromark-chip ", ""))], ["Check Mark Chips  ++color$text++", cls(regex(r"^gel-amcheck-chip ", ""))], ["Pushpin Mark Chips  ++color'text++", cls(regex(r"^gel-ampin-chip ", ""))], ["Ruler Mark Chips  ++color|text++", cls(regex(r"^gel-amruler-chip ", ""))], ["Price Tag Mark Chips  ++color<text++", cls(regex(r"^gel-amtag-chip ", ""))], ["Arrow Mark Chips  ++color>text++", cls(regex(r"^gel-amarrow-chip ", ""))], ["Bookmark Mark Chips  ++color(text++", cls(regex(r"^gel-ambook-chip ", ""))], ["Dog-ear Mark Chips  ++color)text++", cls(regex(r"^gel-amdog-chip ", ""))], ["Bracket Mark Chips  ++color[text++", cls(regex(r"^gel-ambrack-chip ", ""))], ["Crop Mark Chips  ++color]text++", cls(regex(r"^gel-amcrop-chip ", ""))], ["Stamp Mark Chips  ++color{text++", cls(regex(r"^gel-amstamp-chip ", ""))], ["Squiggle Mark Chips  ++color}text++", cls(regex(r"^gel-amsquig-chip ", ""))], ["Quote Mark Chips  ++color\"text++", cls(regex(r"^gel-amquote-chip ", ""))], ["Star Mark Chips  ++color1text++", cls(regex(r"^gel-amstar-chip ", ""))], ["Circled Mark Chips  ++color2text++", cls(regex(r"^gel-amcircle-chip ", ""))], ["Ticket Punch Mark Chips  ++color3text++", cls(regex(r"^gel-ampunch-chip ", ""))], ["Marker Band Chips  ++color4text++", cls(regex(r"^gel-hlband-chip ", ""))], ["Double Rule Chips  ++color5text++", cls(regex(r"^gel-hlrule-chip ", ""))], ["Brush Wash Chips  ++color6text++", cls(regex(r"^gel-hlbrush-chip ", ""))], ["Neon Marker Chips  ++color7text++", cls(regex(r"^gel-hlneon-chip ", ""))], ["Pencil Shade Chips  ++color8text++", cls(regex(r"^gel-hlpencil-chip ", ""))], ["Torn Strip Chips  ++color9text++", cls(regex(r"^gel-hltorn-chip ", ""))], ["Spotlight Chips  ++color0text++", cls(regex(r"^gel-hlspot-chip ", ""))], ["Selection Bar Chips  ++color==text++", cls(regex(r"^gel-hlsel-chip ", ""))], ["Strike Marker Chips  ++color~~text++", cls(regex(r"^gel-hlstrike-chip ", ""))], ["Halftone Dots Chips  ++color^^text++", cls(regex(r"^gel-hldots-chip ", ""))], ["Fade Swipe Chips  ++color!!text++", cls(regex(r"^gel-hlfade-chip ", ""))], ["Chalk Smudge Chips  ++color%%text++", cls(regex(r"^gel-hlchalk-chip ", ""))], ["Scribble Fill Chips  ++color??text++", cls(regex(r"^gel-hxscrib-chip ", ""))], ["Double Marker Chips  ++color##text++", cls(regex(r"^gel-hxdouble-chip ", ""))], ["Ink Bleed Chips  ++color..text++", cls(regex(r"^gel-hxbleed-chip ", ""))], ["Dot Pill Chips  ++color--text++", cls(regex(r"^gel-hxdot-chip ", ""))], ["Corner Frame Chips  ++color,,text++", cls(regex(r"^gel-hxcorner-chip ", ""))], ["Wave Glow Chips  ++color||text++", cls(regex(r"^gel-hxwave-chip ", ""))], ["Ribbon Banner Chips  ++color<<text++", cls(regex(r"^gel-hxribbon-chip ", ""))], ["Hand Box Chips  ++color>>text++", cls(regex(r"^gel-hxbox-chip ", ""))], ["Dotted Pen Chips  ++color((text++", cls(regex(r"^gel-hxdotted-chip ", ""))], ["Sunrise Wash Chips  ++color))text++", cls(regex(r"^gel-hxsunrise-chip ", ""))], ["Magnifier Chips  ++color\"\"text++", cls(regex(r"^gel-hxlens-chip ", ""))], ["Crayon Chips  ++color''text++", cls(regex(r"^gel-hxcrayon-chip ", ""))], ["Felt Dashes Chips  ++color]]text++", cls(regex(r"^gel-hxfelt-chip ", ""))], ["Blueprint Grid Chips  ++color}}text++", cls(regex(r"^gel-hxgrid-chip ", ""))], ["Paint Roller Chips  ++color::text++", cls(regex(r"^gel-hxroller-chip ", ""))], ["Pixel Blocks Chips  ++color//text++", cls(regex(r"^gel-hxpixel-chip ", ""))], ["Sticky Tint Chips  ++color;;text++", cls(regex(r"^gel-hxsticky-chip ", ""))], ["Spray Glow Chips  ++color**text++", cls(regex(r"^gel-hxspray-chip ", ""))], ["Ink Blot Chips  ++color__text++", cls(regex(r"^gel-hxblot-chip ", ""))], ["Foil Bar Chips  ++color&&text++", cls(regex(r"^gel-hxfoil-chip ", ""))], ["Neon Tube Underline Chips  ++color@@text++", cls(regex(r"^gel-hyneon-chip ", ""))], ["Watercolor Chips  ++color=]text++", cls(regex(r"^gel-hycolor-chip ", ""))], ["Pointer Marker Chips  ++color~]text++", cls(regex(r"^gel-hyarrow-chip ", ""))], ["Fluorescent Tape Chips  ++color^]text++", cls(regex(r"^gel-hytape-chip ", ""))], ["Lasso Loop Chips  ++color!]text++", cls(regex(r"^gel-hylasso-chip ", ""))], ["Glitter Chips  ++color%]text++", cls(regex(r"^gel-hyglit-chip ", ""))], ["Stained Glass Chips  ++color?]text++", cls(regex(r"^gel-hyglass-chip ", ""))], ["Frosted Label Chips  ++color*]text++", cls(regex(r"^gel-hyfrost-chip ", ""))], ["Ruled Line Chips  ++color#]text++", cls(regex(r"^gel-hyruled-chip ", ""))], ["Ink Splatter Chips  ++color-]text++", cls(regex(r"^gel-hysplat-chip ", ""))], ["Rubber Stamp Chips  ++color/]text++", cls(regex(r"^gel-hystamp-chip ", ""))], ["Gradient Marker Chips  ++color:]text++", cls(regex(r"^gel-hyrain-chip ", ""))], ["Paper Cut-out Chips  ++color.]text++", cls(regex(r"^gel-hycut-chip ", ""))], ["Letterpress Chips  ++color,]text++", cls(regex(r"^gel-hyemboss-chip ", ""))], ["Scanner Beam Chips  ++color;]text++", cls(regex(r"^gel-hyscan-chip ", ""))], ["Bubble Highlight Chips  ++color<]text++", cls(regex(r"^gel-hzbub-chip ", ""))], ["Two-Tone Split Chips  ++color>]text++", cls(regex(r"^gel-hzsplit-chip ", ""))], ["Span Arrow Chips  ++color|]text++", cls(regex(r"^gel-hzarrow-chip ", ""))], ["Cloud Chips  ++color_]text++", cls(regex(r"^gel-hzcloud-chip ", ""))], ["Caution Stripes Chips  ++color+]text++", cls(regex(r"^gel-hzzebra-chip ", ""))], ["Droplets Chips  ++color$]text++", cls(regex(r"^gel-hzdrops-chip ", ""))], ["Offset Shadow Bar Chips  ++color)]text++", cls(regex(r"^gel-hzoffset-chip ", ""))], ["Chevron Wipe Chips  ++color}]text++", cls(regex(r"^gel-hzchev-chip ", ""))], ["Stitched Patch Chips  ++color@]text++", cls(regex(r"^gel-hzpatch-chip ", ""))], ["Aurora Mesh Chips  ++color(]text++", cls(regex(r"^gel-hzmesh-chip ", ""))], ["Shine Wash Chips  ++color&]text++", cls(regex(r"^gel-hwshine-chip ", ""))], ["Lower Wash Chips  ++color\"]text++", cls(regex(r"^gel-hwlow-chip ", ""))], ["Rim Light Chips  ++color']text++", cls(regex(r"^gel-hwrim-chip ", ""))], ["Glass Tab Chips  ++color{]text++", cls(regex(r"^gel-hwtab-chip ", ""))], ["Split Capsule Chips  ++color1]text++", cls(regex(r"^gel-hwsplit-chip ", ""))], ["Specular Bead Chips  ++color2]text++", cls(regex(r"^gel-hwbead-chip ", ""))], ["Light Sweep Chips  ++color3]text++", cls(regex(r"^gel-hwsweep-chip ", ""))], ["Mirror Floor Chips  ++color4]text++", cls(regex(r"^gel-hwmirror-chip ", ""))], ["Pearl Chips  ++color5]text++", cls(regex(r"^gel-hwpearl-chip ", ""))], ["Aqua Pinstripe Chips  ++color6]text++", cls(regex(r"^gel-hwpin-chip ", ""))], ["Round Cap Chips  ++color7]text++", cls(regex(r"^gel-hwcap-chip ", ""))], ["Water Level Chips  ++color8]text++", cls(regex(r"^gel-hwtide-chip ", ""))], ["Frost Glow Chips  ++color9]text++", cls(regex(r"^gel-hwfrost-chip ", ""))], ["Spotlight Chips  ++color0]text++", cls(regex(r"^gel-hwspot-chip ", ""))], ["Ribbed Gloss Chips  ++color[]text++", cls(regex(r"^gel-hwrib-chip ", ""))], ["Split Gel Bar Chips  ++color=)text++", cls(regex(r"^gel-hvbar-chip ", ""))], ["Dome Shine Chips  ++color~)text++", cls(regex(r"^gel-hvdome-chip ", ""))], ["Inner Ring Chips  ++color^)text++", cls(regex(r"^gel-hvring-chip ", ""))], ["Corner Glints Chips  ++color!)text++", cls(regex(r"^gel-hvglint-chip ", ""))], ["Bevel Button Chips  ++color%)text++", cls(regex(r"^gel-hvbevel-chip ", ""))], ["Glossy Underline Chips  ++color?)text++", cls(regex(r"^gel-hvunder-chip ", ""))], ["Halo Chips  ++color*)text++", cls(regex(r"^gel-hvhalo-chip ", ""))], ["Speech Pill Chips  ++color#)text++", cls(regex(r"^gel-hvbubble-chip ", ""))], ["Swallowtail Flag Chips  ++color-)text++", cls(regex(r"^gel-hvflag-chip ", ""))], ["Gloss Card Chips  ++color/)text++", cls(regex(r"^gel-hvcard-chip ", ""))], ["Dotted Gloss Chips  ++color:)text++", cls(regex(r"^gel-hvdots-chip ", ""))], ["Fading Gloss Chips  ++color.)text++", cls(regex(r"^gel-hvfade-chip ", ""))], ["Sparkle Pill Chips  ++color,)text++", cls(regex(r"^gel-hvspark-chip ", ""))], ["Lens Chips  ++color;)text++", cls(regex(r"^gel-hvlens-chip ", ""))], ["Cut Gem Chips  ++color&)text++", cls(regex(r"^gel-hvgem-chip ", ""))], ["Double Stroke Chips  ++color=}text++", cls(regex(r"^gel-mkdouble-chip ", ""))], ["Chisel Tip Chips  ++color~}text++", cls(regex(r"^gel-mkchisel-chip ", ""))], ["Brush Ends Chips  ++color^}text++", cls(regex(r"^gel-mkbrush-chip ", ""))], ["Torn Ends Chips  ++color!}text++", cls(regex(r"^gel-mktorn-chip ", ""))], ["Pencil Underline Chips  ++color%}text++", cls(regex(r"^gel-mkpencil-chip ", ""))], ["Dashed Marker Chips  ++color?}text++", cls(regex(r"^gel-mkdash-chip ", ""))], ["Neon Marker Chips  ++color*}text++", cls(regex(r"^gel-mkneon-chip ", ""))], ["Soft Wash Chips  ++color#}text++", cls(regex(r"^gel-mkwash-chip ", ""))], ["Crossed Out Chips  ++color-}text++", cls(regex(r"^gel-mkcross-chip ", ""))], ["Dog Ear Chips  ++color/}text++", cls(regex(r"^gel-mkdog-chip ", ""))], ["Pinned Chips  ++color.}text++", cls(regex(r"^gel-mkpin-chip ", ""))], ["Stamp Mark Chips  ++color,}text++", cls(regex(r"^gel-mkstamp-chip ", ""))], ["Triple Underline Chips  ++color;}text++", cls(regex(r"^gel-mktriple-chip ", ""))], ["Bracket Edges Chips  ++color&}text++", cls(regex(r"^gel-mkbracket-chip ", ""))], ["Ink Blot Chips  ++color+}text++", cls(regex(r"^gel-mkblot-chip ", ""))], ["Sweep Out Chips  ++color$}text++", cls(regex(r"^gel-mksweep-chip ", ""))], ["Sweep In Chips  ++color@}text++", cls(regex(r"^gel-mksweepr-chip ", ""))], ["Candy Stripe Chips  ++color_}text++", cls(regex(r"^gel-mkcandy-chip ", ""))], ["Ruled Paper Chips  ++color1}text++", cls(regex(r"^gel-mkruled-chip ", ""))], ["Graph Paper Chips  ++color2}text++", cls(regex(r"^gel-mkgrid-chip ", ""))], ["Dot Marker Chips  ++color3}text++", cls(regex(r"^gel-mkdots-chip ", ""))], ["Zigzag Under Chips  ++color4}text++", cls(regex(r"^gel-mkzig-chip ", ""))], ["Wavy Under Chips  ++color5}text++", cls(regex(r"^gel-mkwave-chip ", ""))], ["Wavy Over Chips  ++color6}text++", cls(regex(r"^gel-mkwaveup-chip ", ""))], ["Measure Ticks Chips  ++color7}text++", cls(regex(r"^gel-mktick-chip ", ""))], ["Arrow Right Chips  ++color=:text++", cls(regex(r"^gel-mkarrow-chip ", ""))], ["Arrow Left Chips  ++color~:text++", cls(regex(r"^gel-mkarrowl-chip ", ""))], ["Hexagon Ends Chips  ++color^:text++", cls(regex(r"^gel-mkhex-chip ", ""))], ["Round Tab Chips  ++color!:text++", cls(regex(r"^gel-mktab-chip ", ""))], ["Folder Tab Chips  ++color%:text++", cls(regex(r"^gel-mkfolder-chip ", ""))], ["Ribbon Notch Chips  ++color?:text++", cls(regex(r"^gel-mknotch-chip ", ""))], ["Ticket Ends Chips  ++color*:text++", cls(regex(r"^gel-mkticket-chip ", ""))], ["Pill Outline Chips  ++color#:text++", cls(regex(r"^gel-mkoutline-chip ", ""))], ["Offset Shadow Chips  ++color-:text++", cls(regex(r"^gel-mkoffset-chip ", ""))], ["Misprint Chips  ++color/:text++", cls(regex(r"^gel-mkmisprint-chip ", ""))], ["Inset Frame Chips  ++color.:text++", cls(regex(r"^gel-mkframe-chip ", ""))], ["Glow Underline Chips  ++color,:text++", cls(regex(r"^gel-mkglowline-chip ", ""))], ["Heavy Base Chips  ++color;:text++", cls(regex(r"^gel-mkblock-chip ", ""))], ["Top Half Chips  ++color&:text++", cls(regex(r"^gel-mkhalf-chip ", ""))], ["Spot Corner Chips  ++color+:text++", cls(regex(r"^gel-mkspot-chip ", ""))], ["Glass Marker Chips  ++color$:text++", cls(regex(r"^gel-mkglass-chip ", ""))], ["Pen Dot Chips  ++color@:text++", cls(regex(r"^gel-mkpen-chip ", ""))], ["Quote Bar Chips  ++color_:text++", cls(regex(r"^gel-mkquote-chip ", ""))], ["Star Glint Chips  ++color1:text++", cls(regex(r"^gel-mkstar-chip ", ""))], ["Rough Hand Chips  ++color2:text++", cls(regex(r"^gel-mkrough-chip ", ""))], ["Hatch Band Chips  ++color3:text++", cls(regex(r"^gel-mkhatch-chip ", ""))], ["Faded Ends Chips  ++color4:text++", cls(regex(r"^gel-mkfade-chip ", ""))], ["Capsule Bar Chips  ++color5:text++", cls(regex(r"^gel-mkcapsule-chip ", ""))], ["Ribbon Bar Chips  ++color6:text++", cls(regex(r"^gel-mkribbon-chip ", ""))], ["Sticker Mark Chips  ++color7:text++", cls(regex(r"^gel-mksticker-chip ", ""))], ["Zipper Chips  ++color:(text++", cls(regex(r"^gel-eozipper-chip ", ""))], ["Battery Cell Chips  ++color.(text++", cls(regex(r"^gel-eobattery-chip ", ""))], ["Wave Crest Chips  ++color=(text++", cls(regex(r"^gel-wtwave-chip ", ""))], ["Clownfish Chips  ++color~(text++", cls(regex(r"^gel-wtclown-chip ", ""))], ["Grass Road Chips  ++color^(text++", cls(regex(r"^gel-wtroad-chip ", ""))], ["Title Bar Chips  ++color!(text++", cls(regex(r"^gel-wttitle-chip ", ""))], ["Droplets Chips  ++color%(text++", cls(regex(r"^gel-wtdrops-chip ", ""))], ["Seashell Chips  ++color?(text++", cls(regex(r"^gel-wtshell-chip ", ""))], ["Coral Reef Chips  ++color*(text++", cls(regex(r"^gel-wtcoral-chip ", ""))], ["Lily Pad Chips  ++color#(text++", cls(regex(r"^gel-wtlily-chip ", ""))], ["Sun Glint Chips  ++color-(text++", cls(regex(r"^gel-wtsun-chip ", ""))], ["Pebble Shore Chips  ++color/(text++", cls(regex(r"^gel-wtpebble-chip ", ""))], ["Sparkle Water Chips  ++color5(text++", cls(regex(r"^gel-wtsparkle-chip ", ""))], ["City Skyline Chips  ++color6(text++", cls(regex(r"^gel-wtskyline-chip ", ""))], ["Ripple Pool Chips  ++color7(text++", cls(regex(r"^gel-wtripple-chip ", ""))], ["Glass Arch Chips  ++color8(text++", cls(regex(r"^gel-wtarch-chip ", ""))], ["Seaweed Chips  ++color9(text++", cls(regex(r"^gel-wtweed-chip ", ""))], ["Goldfish Chips  ++color0(text++", cls(regex(r"^gel-wtfish-chip ", ""))], ["Menu Arrow Chips  ++color+(text++", cls(regex(r"^gel-wtmenu-chip ", ""))], ["Film Road Chips  ++color$(text++", cls(regex(r"^gel-wtfilm-chip ", ""))], ["Cloud Sky Chips  ++color@(text++", cls(regex(r"^gel-wtcloud-chip ", ""))], ["Sunbeam Chips  ++color_(text++", cls(regex(r"^gel-wtbeam-chip ", ""))], ["Terrarium Chips  ++color1(text++", cls(regex(r"^gel-wtterra-chip ", ""))], ["Bubble Water Chips  ++color2(text++", cls(regex(r"^gel-wtbubble-chip ", ""))], ["Gel Pad Chips  ++color3(text++", cls(regex(r"^gel-wtpad-chip ", ""))], ["Folder Tab Chips  ++color4(text++", cls(regex(r"^gel-wtfolder-chip ", ""))], ["Cloud Wash Chips  ++color+)text++", cls(regex(r"^gel-mqcloud-chip ", ""))], ["Scroll Ends Chips  ++color$)text++", cls(regex(r"^gel-mqscroll-chip ", ""))], ["Cut Corners Chips  ++color@)text++", cls(regex(r"^gel-mqcut-chip ", ""))], ["Brick Wall Chips  ++color_)text++", cls(regex(r"^gel-mqbrick-chip ", ""))], ["Slant Slab Chips  ++color1)text++", cls(regex(r"^gel-mqslant-chip ", ""))], ["Band Under Chips  ++color2)text++", cls(regex(r"^gel-mqband-chip ", ""))], ["Glint Sweep Chips  ++color3)text++", cls(regex(r"^gel-mqglint-chip ", ""))], ["Foam Ends Chips  ++color4)text++", cls(regex(r"^gel-mqfoam-chip ", ""))], ["Notebook Page Chips  ++color5)text++", cls(regex(r"^gel-mqnote-chip ", ""))], ["Punch Card Chips  ++color6)text++", cls(regex(r"^gel-mqpunch-chip ", ""))], ["Checker Base Chips  ++color7)text++", cls(regex(r"^gel-mqcheck-chip ", ""))], ["Scan Lines Chips  ++color8)text++", cls(regex(r"^gel-mqscan-chip ", ""))], ["Paint Roller Chips  ++color9)text++", cls(regex(r"^gel-mqroller-chip ", ""))], ["Tide Line Chips  ++color0)text++", cls(regex(r"^gel-mqtide-chip ", ""))], ["Page Curl Chips  ++color8}text++", cls(regex(r"^gel-mqcurl-chip ", ""))], ["Seal Stamp Chips  ++color9}text++", cls(regex(r"^gel-mqseal-chip ", ""))], ["Halo Glow Chips  ++color0}text++", cls(regex(r"^gel-mqhalo-chip ", ""))], ["Pebble Chips  ++color8:text++", cls(regex(r"^gel-mqpebble-chip ", ""))], ["Laser Line Chips  ++color9:text++", cls(regex(r"^gel-mqlaser-chip ", ""))], ["Dusk Fade Chips  ++color0:text++", cls(regex(r"^gel-mqdusk-chip ", ""))], ["Gloss Chips  %%color%text%%", cls(regex(r"^gel-gloss-chip ", ""))], ["Gloss Tube Chips  %%color+text%%", cls(regex(r"^gel-glosstube-chip ", ""))], ["Gloss Dew Chips  %%color=text%%", cls(regex(r"^gel-glossdew-chip ", ""))], ["Aero Pane Chips  ++color#text++", cls(regex(r"^gel-aeropane-chip ", ""))], ["Aero Window Chips  ++color&text++", cls(regex(r"^gel-aerowindow-chip ", ""))], ["Aero Tab Chips  ++color.text++", cls(regex(r"^gel-aerotab-chip ", ""))], ["Aero Meter Chips  ++color,text++", cls(regex(r"^gel-aerometer-chip ", ""))], ["Aero Bevel Chips  ++color_text++", cls(regex(r"^gel-aerobevel-chip ", ""))], ["Aero Swipe Chips  ++color/text++", cls(regex(r"^gel-aeroswipe-chip ", ""))], ["Aero Tape Chips  ++color-text++", cls(regex(r"^gel-aerotape-chip ", ""))], ["Aero Tail Chips  ++color@text++", cls(regex(r"^gel-aerotail-chip ", ""))], ["Aero Stack Chips  ++color;text++", cls(regex(r"^gel-aerostack-chip ", ""))], ["Rim Chips  !!#color#text#", cls(regex(r"^gel-rim-chip ", ""))], ["Rim Liquid Chips  !!^color#text#", cls(regex(r"^gel-rimliquid-chip ", ""))], ["Rim Stripe Chips  !!~color#text#", cls(regex(r"^gel-rimstripe-chip ", ""))], ["Accent Rim Chips  !!=color#text#", cls(regex(r"^gel-rimaccent-chip ", ""))], ["Rim Neon Chips  !!+color#text#", cls(regex(r"^gel-rimneon-chip ", ""))], ["Rim Frost Chips  !!%color#text#", cls(regex(r"^gel-rimfrost-chip ", ""))], ["Rim Double Chips  !!:color#text#", cls(regex(r"^gel-rimdouble-chip ", ""))], ["Rim Dots Chips  !!;color#text#", cls(regex(r"^gel-rimdots-chip ", ""))], ["Rim Pearl Chips  !!-color#text#", cls(regex(r"^gel-rimpearl-chip ", ""))], ["Rim Steel Chips  !!?color#text#", cls(regex(r"^gel-rimsteel-chip ", ""))], ["Rim Aurora Chips  !!/color#text#", cls(regex(r"^gel-rimaurora-chip ", ""))], ["Rim Jelly Chips  !!*color#text#", cls(regex(r"^gel-rimjelly-chip ", ""))], ["Rim Hail Chips  !!@color#text#", cls(regex(r"^gel-rimhail-chip ", ""))], ["Rim Marker Wash Chips  !!&color#text#", cls(regex(r"^gel-rhwash-chip ", ""))], ["Rim Neon Tube Chips  !!<color#text#", cls(regex(r"^gel-rhneon-chip ", ""))], ["Rim Pencil Shade Chips  !!>color#text#", cls(regex(r"^gel-rhpencil-chip ", ""))], ["Rim Brush Stroke Chips  !!(color#text#", cls(regex(r"^gel-rhbrush-chip ", ""))], ["Rim Torn Tape Chips  !!)color#text#", cls(regex(r"^gel-rhtape-chip ", ""))], ["Rim Double Bars Chips  !![color#text#", cls(regex(r"^gel-rhbars-chip ", ""))], ["Rim Dotted Pen Chips  !!]color#text#", cls(regex(r"^gel-rhdots-chip ", ""))], ["Rim Selection Chips  !!{color#text#", cls(regex(r"^gel-rhsel-chip ", ""))], ["Rim Spotlight Chips  !!}color#text#", cls(regex(r"^gel-rhspot-chip ", ""))], ["Rim Chalk Chips  !!|color#text#", cls(regex(r"^gel-rhchalk-chip ", ""))], ["Rim Crayon Chips  !!_color#text#", cls(regex(r"^gel-rhcrayon-chip ", ""))], ["Rim Glitter Marker Chips  !!,color#text#", cls(regex(r"^gel-rhglit-chip ", ""))], ["Rim Watercolor Chips  !!.color#text#", cls(regex(r"^gel-rhwater-chip ", ""))], ["Rim Scribble Chips  !!\"color#text#", cls(regex(r"^gel-rhscrib-chip ", ""))], ["Rim Sticky Tint Chips  !!'color#text#", cls(regex(r"^gel-rhsticky-chip ", ""))], ["Rim Fluorescent Chips  !!1color#text#", cls(regex(r"^gel-rhglow-chip ", ""))], ["Rim Sunrise Chips  !!2color#text#", cls(regex(r"^gel-rhsun-chip ", ""))], ["Rim Ink Bleed Chips  !!3color#text#", cls(regex(r"^gel-rhbleed-chip ", ""))], ["Rim Paper Cut-out Chips  !!4color#text#", cls(regex(r"^gel-rhcut-chip ", ""))], ["Rim Scanner Beam Chips  !!5color#text#", cls(regex(r"^gel-rhscan-chip ", ""))], ["Rim Arrow Tip Chips  !!6color#text#", cls(regex(r"^gel-rharrow-chip ", ""))], ["Rim Graph Paper Chips  !!7color#text#", cls(regex(r"^gel-rhgrid-chip ", ""))], ["Rim Halftone Chips  !!8color#text#", cls(regex(r"^gel-rhhalf-chip ", ""))], ["Rim Wavy Pen Chips  !!9color#text#", cls(regex(r"^gel-rhwavy-chip ", ""))], ["Rim Corner Brackets Chips  !!0color#text#", cls(regex(r"^gel-rhbrack-chip ", ""))], ["Rim Ribbon Chips  !!<]color#text#", cls(regex(r"^gel-rhribbon-chip ", ""))], ["Rim Comic Burst Chips  !!>]color#text#", cls(regex(r"^gel-rhburst-chip ", ""))], ["Rim Foil Chips  !!|]color#text#", cls(regex(r"^gel-rhfoil-chip ", ""))], ["Rim Stamp Ink Chips  !!_]color#text#", cls(regex(r"^gel-rhstamp-chip ", ""))], ["Rim Lens Chips  !!,]color#text#", cls(regex(r"^gel-rhlens-chip ", ""))], ["Rim Badge Chips  !!!color#text#", cls(regex(r"^gel-rimbadge-chip ", ""))], ["Tape Chips  ==color^text==", cls(regex(r"^gel-tape-chip ", ""))], ["Wax Seal Chips  ~~color~text~~", cls(regex(r"^gel-wax-chip ", ""))], ["Pixel Chips  ~~color=text~~", cls(regex(r"^gel-pixel-chip ", ""))], ["Candy Cane Chips  ~~color.text~~", cls(regex(r"^gel-candy-chip ", ""))], ["Neon Tube Chips  ==color=text==", cls(regex(r"^gel-tube-chip ", ""))], ["Marquee Chips  ==color~text==", cls(regex(r"^gel-marquee-chip ", ""))], ["Crystal Chips  ==color.text==", cls(regex(r"^gel-crystal-chip ", ""))], ["Washi Tape Chips  //color/text//", cls(regex(r"^gel-washi-chip ", ""))], ["Sticker Chips  //color~text//", cls(regex(r"^gel-sticker-chip ", ""))], ["Holo Foil Chips  //color.text//", cls(regex(r"^gel-foil-chip ", ""))], ["Blueprint Chips  ((color(text))", cls(regex(r"^gel-blueprint-chip ", ""))], ["Pebble Chips  ((color=text))", cls(regex(r"^gel-pebble-chip ", ""))], ["Ticket Stub Chips  ((color.text))", cls(regex(r"^gel-stub-chip ", ""))], ["Logo Chips  ;;color;text;;", cls(regex(r"^gel-logo-chip ", ""))], ["Logo Glass Chips  ;;color:text;;", cls(regex(r"^gel-logoglass-chip ", ""))], ["Logo Ribbon Chips  ;;color~text;;", cls(regex(r"^gel-logoribbon-chip ", ""))], ["Tag Chips  !#color#text#", cls(regex(r"^aero-tag-chip ", ""))]])}, {"name": "Gel Series  %number%color%text%##", "cats": cats(SERIES_NAMES.map(map_n_2))}]
    # Plain text for search: Keydown triggers, math markers and link syntax are dropped
    def plain(src):
        return String(src or "").replace(regex(r"```[\s\S]*?```", "g"), " ").replace(regex(r"!\[[^\]]*\]\([^)]*\)", "g"), " ").replace(regex(r"\[\[([a-z0-9-]+)\|([^\]]+)\]\]", "g"), "$2").replace(regex(r"\[\[([a-z0-9-]+)\]\]", "g"), "$1").replace(regex(r"\[([^\]]+)\]\([^)]*\)", "g"), "$1").replace(regex(r"\[\^[\w-]+\]:?", "g"), "").replace(regex(r"\{\{[^{}]*\}\}", "g"), " ").replace(regex(r"^\s*>\s*(\[![A-Za-z]+\])?", "gm"), " ").replace(regex(r"::[a-z]+", "g"), " ").replace(regex(r"@[a-z0-9]+(?:-[1-5])?@", "g"), " ").replace(regex(r"~[A-Z0-9-]+~|=[A-Z]+=|!?#[A-Z]+#|#[%^+:;][A-Z]+[%^+:;]|%\d{1,2}%[A-Z]+%|%[A-Z]+%|\^\^[A-Z]+\^|\^\^|%##|##|#_|#~|&&", "g"), " ").replace(regex(r"[*`$\\]", "g"), "").replace(regex(r"\s+", "g"), " ")
    # ---------- Templates: little Wikipedia-style notices, written {{name}} or {{name|detail}} ----------
    # Boxes and hatnotes go on a line of their own; tags like {{citation needed}} sit inside a sentence.
    # c is what a template knows: the entry's noun ("article", "file", "paper"), its edit link and the details.
    def text_2(c):
        return "This " + c.noun + " is a <b>stub</b>. You can help OpenDB by " + c.edit("expanding it") + "!"
    def text_3(c):
        return "This " + c.noun + " <b>needs more sources</b>. Please help by " + c.edit("adding footnotes") + " that point to reliable sources! Claims without a source may be challenged and removed." + c.reason()
    def text_4(c):
        return "This " + c.noun + " <b>does not cite any sources</b>. Please help by " + c.edit("adding footnotes") + " that point to reliable sources!"
    def text_5(c):
        return "This " + ("file" if c.type == "media" else c.noun + "’s image") + " <b>could be improved</b>" + (": " + c.argHtml if c.arg else "") + "! If you can make a better version (sharper, larger, cleaner, or as an SVG), please " + c.edit("upload it") + "!"
    def text_6(c):
        return "This " + c.noun + " <b>needs images</b>" + (": " + c.argHtml if c.arg else "") + "! If you can draw, photograph or find a public domain picture, please <a href=\"#/new/media\">upload it</a> and " + c.edit("add it here") + "!"
    def text_7(c):
        return "This " + c.noun + " <b>may need cleanup</b> to meet OpenDB’s standards." + c.reason() + " You can help by " + c.edit("improving it") + "!"
    def text_8(c):
        return "This " + c.noun + " <b>may need copy editing</b> for grammar, style, clarity or spelling. You can help by " + c.edit("editing it") + "!"
    def text_9(c):
        return "This " + c.noun + " <b>may be too technical</b> for most readers. Please help " + c.edit("make it easier to understand") + ", without removing the details!"
    def text_10(c):
        return "Parts of this " + c.noun + " <b>may be out of date</b>" + (" (as of " + esc(c.named.date) + ")" if c.named.date else "") + ". Please help " + c.edit("update it") + " with newer information!"
    def text_11(c):
        return "The <b>accuracy of this " + c.noun + " is disputed</b>." + c.reason() + " Check its sources, and " + c.edit("fix any mistakes") + " you can prove!"
    def text_12(c):
        return "This section <b>needs more detail</b>. You can help by " + c.edit("adding to it") + "!"
    def text_13(c):
        return "<b>No other entries link to this " + c.noun + "</b>. Please add [[links]] to it from related entries!" + (" <i>(" + c.linkedFrom + " now link here, so this notice can be removed!)</i>" if c.linkedFrom else "")
    def text_14(c):
        return "This " + c.noun + " is <b>being written right now</b>, so it may change a lot soon. Please be patient!"
    def text_15(c):
        return "It has been suggested that this " + c.noun + " be <b>merged</b> with " + (c.links() if c.args.length else "another entry") + "."
    def text_16(c):
        return "Main " + ("entries" if c.args.length > 1 else "entry") + ": " + c.links()
    def text_17(c):
        return "See also: " + c.links()
    def text_18(c):
        return "Further information: " + c.links()
    def text_19(c):
        return "Not to be confused with " + c.links() + "."
    def text_20(c):
        return "This " + c.noun + " is about " + (esc(c.args[0]) if c.args[0] else "its title") + "." + (" For " + esc(c.args[1] or "other uses") + ", see " + c.links(c.args.slice(2)) + "." if c.args[2] else "")
    def text_21(c):
        return "<b>This work is in the public domain!</b> Its copyright has expired, never applied, or was given up, so no one owns it. Copy, change, translate and use it for anything, even commercially, with no credit needed!" + c.reason().replace("Reason:", "Why:")
    TEMPLATES = [{"name": "stub", "kind": "stub", "group": "Maintenance", "icon": "stub", "where": "end", "hint": "A short entry that should grow. Put it at the very bottom!", "text": text_2}, {"name": "more citations", "aliases": ["citations needed", "refimprove", "more sources"], "kind": "content", "group": "Maintenance", "icon": "question", "hint": "Some claims have no source yet.", "text": text_3}, {"name": "unreferenced", "aliases": ["no sources"], "kind": "content", "group": "Maintenance", "icon": "question", "hint": "Nothing in the entry has a source.", "text": text_4}, {"name": "file improvement", "aliases": ["image improvement", "improve file"], "kind": "file", "group": "Maintenance", "icon": "image", "example": "{{file improvement|the text is blurry}}", "hint": "A media file that someone could redraw, sharpen or replace. Add what is wrong after a |!", "text": text_5}, {"name": "images needed", "aliases": ["image needed", "image requested", "needs images", "needs image"], "kind": "file", "group": "Maintenance", "icon": "photo", "example": "{{images needed|a photo of a leaf}}", "hint": "An entry that would be clearer with a picture. Say what would help after a |!", "text": text_6}, {"name": "cleanup", "kind": "style", "group": "Maintenance", "icon": "tip", "example": "{{cleanup|the sections repeat each other}}", "hint": "The entry needs tidying. Add the reason after a |!", "text": text_7}, {"name": "copy edit", "aliases": ["copyedit"], "kind": "style", "group": "Maintenance", "icon": "tip", "hint": "Grammar, spelling or wording need a pass.", "text": text_8}, {"name": "too technical", "aliases": ["technical"], "kind": "style", "group": "Maintenance", "icon": "tip", "hint": "Hard to follow for someone new to the topic.", "text": text_9}, {"name": "outdated", "aliases": ["update"], "kind": "content", "group": "Maintenance", "icon": "exclamation", "example": "{{outdated|date=2026}}", "hint": "Facts that may have changed. Add date=… for when it was last right!", "text": text_10}, {"name": "disputed", "aliases": ["dubious entry"], "kind": "content", "group": "Maintenance", "icon": "exclamation", "hint": "Someone thinks a fact here is wrong.", "text": text_11}, {"name": "expand", "aliases": ["expand section"], "kind": "notice", "group": "Maintenance", "icon": "stub", "hint": "Put it under a heading that is empty or too thin.", "text": text_12}, {"name": "orphan", "kind": "notice", "group": "Maintenance", "icon": "info", "hint": "No other entry links here yet.", "text": text_13}, {"name": "in use", "aliases": ["under construction", "in progress"], "kind": "notice", "group": "Maintenance", "icon": "info", "hint": "Someone is writing it right now.", "text": text_14}, {"name": "merge", "aliases": ["merge with"], "kind": "move", "group": "Maintenance", "icon": "info", "example": "{{merge|other-entry}}", "hint": "Two entries cover the same thing. Name the other one after a |!", "text": text_15}, {"name": "main", "aliases": ["main article"], "kind": "hatnote", "group": "Hatnotes", "example": "{{main|public-domain}}", "hint": "Put it under a heading that summarizes a bigger entry.", "text": text_16}, {"name": "see also", "kind": "hatnote", "group": "Hatnotes", "example": "{{see also|cc0|public-domain}}", "hint": "Related entries, separated by |.", "text": text_17}, {"name": "further", "aliases": ["further information"], "kind": "hatnote", "group": "Hatnotes", "example": "{{further|opendb}}", "hint": "Where to read more.", "text": text_18}, {"name": "distinguish", "kind": "hatnote", "group": "Hatnotes", "example": "{{distinguish|creative-commons}}", "hint": "An entry people often mix this one up with.", "text": text_19}, {"name": "about", "kind": "hatnote", "group": "Hatnotes", "example": "{{about|the license|the idea|public-domain}}", "hint": "What this entry is about, then another use and where to find it.", "text": text_20}, {"name": "public domain", "aliases": ["publicdomain", "pd", "public-domain"], "kind": "rights", "group": "Rights", "example": "{{public domain|its copyright ran out in 1996}}", "hint": "This work is in the public domain (not a CC0 dedication). It changes the license note in the sidebar! Add why after a |.", "text": text_21}, {"name": "citation needed", "aliases": ["cn", "fact"], "kind": "inline", "group": "Inline tags", "tag": "citation needed", "hint": "Right after a claim that needs a source."}, {"name": "clarify", "kind": "inline", "group": "Inline tags", "tag": "clarification needed", "hint": "After a sentence that is hard to understand."}, {"name": "dubious", "kind": "inline", "group": "Inline tags", "tag": "dubious", "hint": "After a claim that looks wrong."}, {"name": "vague", "kind": "inline", "group": "Inline tags", "tag": "vague", "hint": "After wording that is too fuzzy to check."}, {"name": "when", "kind": "inline", "group": "Inline tags", "tag": "when?", "hint": "A time is missing."}, {"name": "who", "kind": "inline", "group": "Inline tags", "tag": "who?", "hint": "A person or group is missing."}, {"name": "which", "kind": "inline", "group": "Inline tags", "tag": "which?", "hint": "Something is too unspecific."}, {"name": "page needed", "kind": "inline", "group": "Inline tags", "tag": "page needed", "hint": "A source is cited without a page number."}]
    def tplSlug(name):
        return name.replace(regex(r"\s+", "g"), "-")
    # a template's icon is a glossy picture from icons/ (question, exclamation, photo, image, info, tip or stub)
    def tplIcon(name, cls):
        return "<img class=\"" + (cls or "tpl-icon") + "\" src=\"icons/" + name + ".png\" alt=\"\" aria-hidden=\"true\">"
    def tplKey(s):
        return String(s).trim().toLowerCase().replace(regex(r"[\s_-]+", "g"), " ")
    TPL_BY = Map()
    def each_t(t):
        def each_n(n):
            return TPL_BY.set(tplKey(n), t)
        return [t.name].concat(t.aliases or []).forEach(each_n)
    TEMPLATES.forEach(each_t)
    def findTpl(raw):
        return TPL_BY.get(tplKey(String(raw).split("|")[0])) or None
    tplCtx = None
    # the entry being drawn, so notices can say "file" or "paper" and link to its editor
    def tplContext(raw):
        def map_s(s):
            return s.trim()
        parts = String(raw).split("|").slice(1).map(map_s)
        named = {}
        args = []
        def each_p(p):
            m = regex(r"^([a-z]+)\s*=\s*(.*)$", "i").exec(p)
            if m:
                named[m[1].toLowerCase()] = m[2]
            elif p:
                args.push(p)
        parts.forEach(each_p)
        e = tplCtx or {}
        n = (backlinks.get(e.id) or Set()).size if e.id else 0
        arg = named.reason or args[0] or ""
        def edit_2(text):
            return "<a href=\"#/edit/" + esc(e.id) + "\">" + text + "</a>" if e.id else text
        def reason_2():
            return " <i>Reason: " + esc(arg) + "</i>" if arg else ""
        def links_2(list):
            def map_a(a):
                id = a if byId.has(a) else slug(a)
                return inline("[[" + id + ("" if byId.has(id) or id == a else "|" + a) + "]]", {"order": []})
            return (list or args).map(map_a).join(", ")
        return {"type": e.type, "noun": {"article": "article", "media": "file", "paper": "paper", "lite": "lite"}[e.type] or "entry", "args": args, "named": named, "arg": arg, "argHtml": esc(arg), "edit": edit_2, "reason": reason_2, "links": links_2, "linkedFrom": n + " entr" + ("y" if n == 1 else "ies") if n else ""}
    # A template on its own line: a message box, a hatnote or the stub note
    def tplBlock(raw):
        t = findTpl(raw)
        c = tplContext(raw)
        more = " <a class=\"tpl-more\" href=\"#/template/" + tplSlug(t.name) + "\" title=\"About this notice, and every entry that has it\" aria-label=\"About this notice\">" + tplIcon("info", "tpl-more-icon") + "</a>"
        if t.kind == "rights":
            return ""
        # it shows in the sidebar, not in the text
        if t.kind == "hatnote":
            return "<div class=\"tpl-hatnote\" role=\"note\">" + t.text(c) + "</div>"
        if t.kind == "stub":
            return "<p class=\"tpl-stub\" role=\"note\">" + tplIcon(t.icon) + " <i>" + t.text(c) + "</i>" + more + "</p>"
        return "<div class=\"tpl tpl-" + t.kind + "\" role=\"note\">" + tplIcon(t.icon) + "<div>" + t.text(c) + more + "</div></div>"
    # A template inside a sentence: a [tag], or a little chip for a box that was put mid-line
    def tplInline(raw):
        t = findTpl(raw)
        if not t:
            return "<span class=\"tpl-unknown\" title=\"There is no template with this name!\">{{" + esc(raw) + "}}</span>"
        if t.kind == "inline":
            return "<sup class=\"tpl-tag\">[<a href=\"#/template/" + tplSlug(t.name) + "\">" + esc(t.tag) + "</a>]</sup>"
        return "<a class=\"tpl-chip\" href=\"#/template/" + tplSlug(t.name) + "\">" + (tplIcon(t.icon, "tpl-chip-icon") if t.icon else "↪") + " " + esc(t.name) + "</a>"
    # The license note in the sidebar: "No rights reserved" (CC0) unless the entry says {{public domain}}
    def publicDomainOf(e):
        re = regex(r"\{\{([^{}]+)\}\}", "g")
        let m
        while (m := re.exec(e.body or "")):
            t = findTpl(m[1])
            if t and t.name == "public domain":
                return tplContext(m[1])
        return tplContext("public domain") if regex(r"^(public[ -]?domain|pd)$", "i").test(String(e.license or "").trim()) else None
    def pdBox(c):
        return "<div class=\"side-box pd-box\"><p><a class=\"pdbadge\" href=\"#/e/public-domain\">Public domain</a>" + findTpl("public domain").text(c) + "</p></div>"
    cc0Box = "<div class=\"side-box cc0-box\"><p><a class=\"cc0\" href=\"https://creativecommons.org/publicdomain/zero/1.0/\" target=\"_blank\" rel=\"noopener noreferrer\">CC0</a><b>No rights reserved!</b> Copy, change, translate and use this for anything, even commercially, with no credit needed!</p></div>"
    # Which templates an entry uses (aliases count as their template)
    def templatesIn(e):
        out = Set()
        re = regex(r"\{\{([^{}]+)\}\}", "g")
        let m
        while (m := re.exec(e.body or "")):
            t = findTpl(m[1])
            if t:
                out.add(t)
        return out
    # ---------- Search ----------
    def search(q):
        def keep_w_2(w):
            return w.length > 1
        words = q.toLowerCase().split(regex(r"\s+", "")).filter(keep_w_2)
        if not words.length:
            return []
        def map_e(e):
            title = e.title.toLowerCase()
            tags = (e.tags or []).join(" ").toLowerCase()
            sum = (e.summary or "").toLowerCase()
            def fn_3():
                L = liteSplit(e.body)
                def map_f_3(f):
                    return f.name + " " + f.code.slice(0, 4000)
                return plain(L.desc) + " " + L.files.map(map_f_3).join(" ")
            body = (fn_3() if e.type == "lite" else plain(e.body) + " " + (e.abstract or "")).toLowerCase()
            score = 0
            for w in words:
                hit = False
                if title == w:
                    score += 30
                    hit = True
                if title.includes(w):
                    score += 12
                    hit = True
                if tags.includes(w):
                    score += 6
                    hit = True
                if sum.includes(w):
                    score += 4
                    hit = True
                n = body.split(w).length - 1
                if n:
                    score += Math.min(6, n)
                    hit = True
                if not hit:
                    return None
                # every word must appear somewhere
            return {"e": e, "score": score}
        def compare_a(a, b):
            return b.score - a.score or a.e.title.localeCompare(b.e.title)
        return all().map(map_e).filter(Boolean).sort(compare_a)
    def snippet(e, q):
        text = plain(liteSplit(e.body).desc if e.type == "lite" else e.body) or e.summary or ""
        def find_x(x):
            return x.length > 1 and text.toLowerCase().includes(x)
        w = q.toLowerCase().split(regex(r"\s+", "")).find(find_x)
        if not w:
            return esc(e.summary or text.slice(0, 180))
        at = text.toLowerCase().indexOf(w)
        a = Math.max(0, at - 70)
        b = Math.min(text.length, at + w.length + 110)
        piece = text.slice(a, b)
        def keep_x(x):
            return x.length > 1
        def map_x_2(x):
            return x.replace(regex(r"[.*+?^${}()|[\]\\]", "g"), "\\$&")
        re = RegExp("(" + q.split(regex(r"\s+", "")).filter(keep_x).map(map_x_2).join("|") + ")", "gi")
        return ("…" if a else "") + esc(piece).replace(re, "<mark>$1</mark>") + ("…" if b < text.length else "")
    # ---------- Little pieces ----------
    def badge(e):
        return "<span class=\"badge " + e.type + "\">" + TYPES[e.type] + "</span>" + ("<span class=\"badge local\" title=\"Saved on this device only, not published yet\">On this device</span>" if e.local else "")
    def tagLinks(tags):
        def map_t(t):
            return "<a class=\"tag\" href=\"#/tag/" + encodeURIComponent(t) + "\">" + esc(t) + "</a>"
        return "<div class=\"tags\">" + (tags or []).map(map_t).join("") + "</div>"
    def itemRow(e, q):
        thumb = mediaThumb(e, "thumb") if e.type == "media" else ""
        def fn_4():
            fl = liteSplit(e.body).files
            def map_f_4(f):
                return f.name
            return fl.length + " file" + ("" if fl.length == 1 else "s") + ": " + esc(fl.slice(0, 4).map(map_f_4).join(", ") + ("…" if fl.length > 4 else "")) + " · "
        return "<a class=\"item\" href=\"#/e/" + e.id + "\">" + thumb + "<div><span class=\"item-title\">" + esc(e.title) + "</span>" + badge(e) + "<p>" + (snippet(e, q) if q else esc(e.summary)) + "</p><div class=\"meta\">" + (fn_4() if e.type == "lite" else "") + (esc((e.authors or []).join(", ")) + " · " + esc((e.categories or []).join(", ")) + " · " if e.type == "paper" else "") + "Updated " + esc(e.updated or e.created) + "</div></div></a>"
    def tile(e):
        return "<a class=\"tile\" href=\"#/e/" + e.id + "\">" + mediaThumb(e, "tile-media") + "<b>" + esc(e.title) + "</b>" + (badge(e) if e.local else "") + "</a>"
    def byUpdated(a, b):
        return String(b.updated or b.created).localeCompare(String(a.updated or a.created)) or a.title.localeCompare(b.title)
    # ---------- Pages ----------
    def pageHome():
        list = all()
        counts = {"article": 0, "media": 0, "paper": 0, "lite": 0}
        def each_e_4(e):
            counts[e.type] += 1
        list.forEach(each_e_4)
        def keep_e(e):
            return e.type == "article"
        articles = list.filter(keep_e)
        day = Math.floor(Date.now() / 86400000)
        def compare_a_2(a, b):
            return a.id.localeCompare(b.id)
        featured = articles.slice().sort(compare_a_2)[day % articles.length] if articles.length else None
        tagCount = Map()
        def each_e_5(e):
            def each_t_2(t):
                return tagCount.set(t, (tagCount.get(t) or 0) + 1)
            return (e.tags or []).forEach(each_t_2)
        list.forEach(each_e_5)
        def compare_a_3(a, b):
            return b[1] - a[1] or a[0].localeCompare(b[0])
        def map_x_3(x):
            return x[0]
        topTags = Array.from(tagCount.entries()).sort(compare_a_3).slice(0, 24).map(map_x_3)
        def section(type, icon):
            def keep_e_2(e):
                return e.type == type
            items = list.filter(keep_e_2).sort(byUpdated).slice(0, 4)
            def map_e_2(e):
                return itemRow(e)
            return "<div class=\"card collection\"><h2>" + icon + " <a href=\"#/browse/" + type + "\">" + PLURAL[type] + "</a></h2><p class=\"muted\">" + {"article": "Encyclopedia entries that explain a topic!", "media": "Pictures, music and videos that are free to reuse!", "paper": "Research papers and preprints, ready to cite!", "lite": "Code and files to share, like Gists!"}[type] + "</p><div class=\"list\">" + (items.map(map_e_2).join("") if items.length else "<div class=\"empty\">Nothing here yet!</div>") + "</div><a href=\"#/browse/" + type + "\">See all " + counts[type] + " →</a></div>"
        view.innerHTML = "<section class=\"hero\"><h1>Knowledge with no strings attached!</h1><p>OpenDB is a free database of articles, media, papers and lites (shared code). Every entry is in the public domain under CC0, so you can copy, change and reuse anything, for anything!</p>" + "<div class=\"stats\"><span class=\"stat\">" + counts.article + " articles</span><span class=\"stat\">" + counts.media + " media files</span><span class=\"stat\">" + counts.paper + " papers</span><span class=\"stat\">" + counts.lite + " lites</span><span class=\"stat\">100% CC0</span></div></section>" + "<div class=\"grid3\">" + section("article", "📖") + section("media", "🖼️") + section("paper", "📄") + section("lite", "🧩") + "</div>" + "<div class=\"home-row\"><div class=\"card featured\"><h2>Featured article</h2>" + ("<h3><a href=\"#/e/" + featured.id + "\">" + esc(featured.title) + "</a></h3><p class=\"lead\">" + esc(featured.summary) + "</p><a class=\"gel small\" href=\"#/e/" + featured.id + "\">Read it!</a>" if featured else "<p>No articles yet!</p>") + "</div>" + "<div class=\"card side-box\"><h2>Explore by topic</h2>" + tagLinks(topTags) + "<p class=\"hint\" style=\"margin-top:12px\">Know something worth sharing? <a href=\"#/new/article\">Write an entry</a> and give it to everyone!</p></div></div>"
    def pageBrowse(type, params):
        sort = params.get("sort") or ("title" if type == "media" else "title")
        def keep_e_3(e):
            return e.type == type
        list = all().filter(keep_e_3)
        def fn_a(a, b):
            return a.title.localeCompare(b.title)
        list.sort(byUpdated if sort == "updated" else (fn_a))
        head = "<h1 class=\"page\">" + PLURAL[type] + "</h1><p class=\"muted\">" + list.length + " " + ("files" if type == "media" else PLURAL[type].toLowerCase()) + ", all public domain!" + (" A lite is code or text files shared together, like a Gist: copy them, download them, or fork one to make it your own!" if type == "lite" else "") + "</p>" + "<div class=\"filters\"><label>Sort by <select id=\"sort\"><option value=\"title\"" + (" selected" if sort == "title" else "") + ">Title</option><option value=\"updated\"" + (" selected" if sort == "updated" else "") + ">Recently updated</option></select></label><a class=\"gel small green\" href=\"#/new/" + type + "\">＋ Add " + ADD_ONE[type] + "</a></div>"
        def map_e_3(e):
            return itemRow(e)
        body = "<div class=\"media-grid\">" + list.map(tile).join("") + "</div>" if type == "media" else "<div class=\"list\">" + list.map(map_e_3).join("") + "</div>"
        view.innerHTML = "<div class=\"card\">" + head + (body if list.length else "<div class=\"empty\">Nothing here yet! Be the first to add one!</div>") + "</div>"
        def onchange_2(ev):
            location.hash = "#/browse/" + type + "?sort=" + ev.target.value
        $("sort").onchange = onchange_2
    def pageTag(tag):
        def keep_e_4(e):
            return (e.tags or []).includes(tag)
        def compare_a_4(a, b):
            return a.title.localeCompare(b.title)
        list = all().filter(keep_e_4).sort(compare_a_4)
        def map_e_4(e):
            return itemRow(e)
        view.innerHTML = "<div class=\"card\"><h1 class=\"page\">Tagged “" + esc(tag) + "”</h1><p class=\"muted\">" + list.length + " entr" + ("y" if list.length == 1 else "ies") + "!</p><div class=\"list\">" + list.map(map_e_4).join("") + "</div></div>"
    def pageSearch(q):
        $("q").value = q
        results = search(q)
        exact = byId.get(q.toLowerCase().trim().replace(regex(r"\s+", "g"), "-"))
        def map_r_2(r):
            return itemRow(r.e, q)
        view.innerHTML = "<div class=\"card\"><h1 class=\"page\">Search</h1><p class=\"muted\">" + (results.length + " result" + ("" if results.length == 1 else "s") + " for “" + esc(q) + "”!" if results.length else "No results for “" + esc(q) + "”!") + (" You could <a href=\"#/new/article?title=" + encodeURIComponent(q.trim()) + "\">write an article about it</a>!" if not exact and q.trim() else "") + "</p><div class=\"list\">" + results.map(map_r_2).join("") + "</div></div>"
    def pageEntry(id):
        e = byId.get(id)
        if not e:
            view.innerHTML = "<div class=\"card empty\"><h1 class=\"page\">No entry called “" + esc(id) + "” yet!</h1><p>Would you like to <a href=\"#/new/article?id=" + encodeURIComponent(id) + "\">write it</a>?</p></div>"
            return
        document.title = e.title + " - OpenDB"
        lite = liteSplit(e.body) if e.type == "lite" else None
        top = "<div class=\"crumbs\"><a href=\"#/browse/" + e.type + "\">" + PLURAL[e.type] + "</a> › " + esc(e.title) + "</div>" + "<h1 class=\"page\">" + esc(e.title) + badge(e) + "</h1>"
        head = ""
        if e.type == "paper":
            head = "<p class=\"authors\">" + esc((e.authors or []).join(", ")) + " · <span class=\"muted\">" + esc((e.categories or []).join(", ")) + " · " + esc(e.created) + "</span></p>" + "<div class=\"abstract\"><b>Abstract</b>" + esc(e.abstract) + "</div>"
        else:
            head = "<p class=\"lead\">" + esc(e.summary) + "</p>" + ("<p class=\"hint lite-forked\">Forked from " + inline("[[" + e.fork + "]]", {"order": []}) + "!</p>" if e.fork else "")
            if e.type == "media":
                still = mediaKind(e) == "image"
                head += "<figure class=\"figure\">" + ("<a href=\"" + esc(mediaSrc(e)) + "\" target=\"_blank\" rel=\"noopener\">" if still else "") + mediaTag(e, mediaSrc(e), e.title) + ("</a>" if still else "") + "<figcaption>" + esc(e.mime or "") + (" · " + e.width + " × " + e.height if e.width else "") + (" · " + clock(e.duration) if e.duration else "") + (" · click to open full size" if still else "") + "</figcaption></figure>"
        def map_3([k, v]):
            return "<tr><th>" + esc(k) + "</th><td>" + inline(v, {"order": []}) + "</td></tr>"
        info = "<div class=\"side-box infobox\"><h2>" + esc(e.title) + "</h2><table>" + Object.entries(e.infobox).map(map_3).join("") + "</table></div>" if e.infobox and Object.keys(e.infobox).length else ""
        def map_x_4(x):
            return byId.get(x)
        links = Array.from(backlinks.get(id) or []).map(map_x_4).filter(Boolean)
        def map_f_5(f, i):
            return "<li><a href=\"#lite-file-" + i + "\" data-scroll>" + esc(f.name) + "</a></li>"
        def map_l_5(l):
            return "<li><a href=\"#/e/" + l.id + "\">" + esc(l.title) + "</a></li>"
        side = info + (pdBox(publicDomainOf(e)) if publicDomainOf(e) else cc0Box) + "<div class=\"side-box\"><div class=\"actions\">" + ("<a class=\"gel small\" href=\"" + esc(mediaSrc(e)) + "\" download=\"" + esc(e.id + extOf(e)) + "\">⬇ Download file</a>" if e.type == "media" else "") + ("<button class=\"gel small\" id=\"lite-zip\">⬇ Download ZIP</button><a class=\"gel small green\" href=\"#/new/lite?fork=" + e.id + "\" title=\"Make your own copy to change!\">⑂ Fork</a><button class=\"gel small plain\" id=\"lite-embed\">&lt;/&gt; Embed</button>" if lite else "") + "<button class=\"gel small plain\" id=\"cite\">❝ Cite</button><button class=\"gel small plain\" id=\"dl-md\">⬇ .kd</button><button class=\"gel small plain\" id=\"dl-json\">⬇ JSON</button><a class=\"gel small plain\" href=\"#/edit/" + e.id + "\">✎ Edit</a>" + ("<button class=\"gel small plain\" id=\"del-local\">🗑 Remove</button>" if e.local else "<a class=\"gel small plain\" href=\"https://github.com/" + REPO + "/commits/" + BRANCH + "/" + REPO_DIR + "/entries/" + e.id + ".kd\" target=\"_blank\" rel=\"noopener noreferrer\">🕘 History</a>") + "</div></div>" + ("<div class=\"side-box\"><h2>Files</h2><ul class=\"lite-toc\">" + lite.files.map(map_f_5).join("") + "</ul></div>" if lite and lite.files.length > 1 else "") + "<div class=\"side-box\"><h2>Tags</h2>" + tagLinks(e.tags) + "<p class=\"hint\" style=\"margin-top:10px\">Created " + esc(e.created) + (" · updated " + esc(e.updated) if e.updated and e.updated != e.created else "") + ("<br>By " + esc(e.authors.join(", ")) if e.authors and e.type != "paper" else "") + "</p></div>" + ("<div class=\"side-box\"><h2>What links here</h2><ul>" + links.map(map_l_5).join("") + "</ul></div>" if links.length else "")
        view.innerHTML = "<div class=\"entry\"><article class=\"card entry-main\">" + top + head + "<div class=\"kd-doc\">" + renderKd(lite.desc if lite else e.body, e) + "</div>" + ("<div id=\"lite-preview\" class=\"lite-preview\"></div>" + liteFilesHtml(lite.files) if lite else "") + "</article><aside class=\"side\">" + side + "</aside></div>"
        next(view.querySelector(".entry-main .kd-doc"))
        if lite:
            wireLiteButtons(view, lite.files)
            litePreview($("lite-preview"), lite.files, e.preview)
            def onclick_3():
                return downloadUrl(e.id + ".zip", URL.createObjectURL(zipFiles(lite.files)), True)
            $("lite-zip").onclick = onclick_3
            def onclick_4():
                url = location.href.split("#")[0] + "#/embed/" + e.id
                code = "<iframe src=\"" + url + "\" title=\"" + esc(e.title) + "\" width=\"100%\" height=\"420\" style=\"border:0;border-radius:12px\"></iframe>"
                modal("Embed “" + e.title + "”", "<p class=\"hint\">Paste this into any web page to show the files there!</p><pre id=\"embed-code\">" + esc(code) + "</pre><button class=\"gel small plain\" data-copy=\"embed-code\">Copy code</button><p class=\"hint\">Or share the link: <a href=\"" + esc(url) + "\" target=\"_blank\" rel=\"noopener\">" + esc(url) + "</a></p>")
            $("lite-embed").onclick = onclick_4
        def onclick_5():
            return showCite(e)
        $("cite").onclick = onclick_5
        def onclick_6():
            return download(e.id + ".kd", toKdFile(e), "text/plain")
        $("dl-md").onclick = onclick_6
        def onclick_7():
            return download(e.id + ".json", JSON.stringify(clean(e), None, 2), "application/json")
        $("dl-json").onclick = onclick_7
        if $("del-local"):
            def onclick_8():
                if not confirm("Remove \"" + e.title + "\" from this device?"):
                    return
                def keep_x_2(x):
                    return x.id != e.id
                local_ = local_.filter(keep_x_2)
                saveLocal()
                reindex()
                toast("Removed from this device!")
                location.hash = "#/mine"
            $("del-local").onclick = onclick_8
    # #/embed/<id>: just a lite's files (or an entry's text), for an <iframe> on another site
    def pageEmbed(id):
        e = byId.get(id)
        document.body.classList.add("odb-embed")
        if not e:
            view.innerHTML = "<div class=\"card empty\">No entry called “" + esc(id) + "”!</div>"
            return
        lite = liteSplit(e.body) if e.type == "lite" else None
        full = location.href.split("#")[0] + "#/e/" + e.id
        view.innerHTML = "<div class=\"card lite-embed\"><div class=\"lite-embed-top\"><b>" + esc(e.title) + "</b><a href=\"" + esc(full) + "\" target=\"_blank\" rel=\"noopener\">Open in OpenDB ↗</a></div>" + ("<div id=\"lite-preview\" class=\"lite-preview\"></div>" + liteFilesHtml(lite.files) if lite else "<div class=\"kd-doc\">" + renderKd(e.body, e) + "</div>") + "<p class=\"hint\">Public domain (CC0) on OpenDB!</p></div>"
        if lite:
            wireLiteButtons(view, lite.files)
            litePreview($("lite-preview"), lite.files, e.preview)
    # Keydown Next (writeout/keydown-next.js): custom @style tags, {{live values}} and ::chart / ::poll / ::quiz / ::timer / ::map / ::scene blocks
    def next(el):
        try:
            if el and window.KeydownNext:
                window.KeydownNext.apply(el, {"editing": False})
        except Exception as e:
            console.warn("[KeydownNext]", e)
    def extOf(e):
        m = regex(r"\.([a-z0-9]+)$", "i").exec(e.file or "")
        return "." + m[1] if m else ("." + e.ext if e.ext else MEDIA_EXT[e.mime] or "")
    def clean(e):
        o = Object.assign({}, e)
        del o.local
        del o.dataUrl
        return o
    def showCite(e):
        year = String(e.created or today()).slice(0, 4)
        url = location.href.split("#")[0] + "#/e/" + e.id
        authors = e.authors if e.authors and e.authors.length else ["OpenDB contributors"]
        bib = "@" + ("misc" if e.type == "paper" else "misc") + "{opendb_" + e.id.replace(regex(r"-", "g"), "_") + ",\n  title = {" + e.title + "},\n  author = {" + authors.join(" and ") + "},\n  year = {" + year + "},\n  howpublished = {OpenDB},\n  url = {" + url + "},\n  note = {Public domain (CC0 1.0)" + (", " + (e.categories or []).join(", ") if e.type == "paper" else "") + "}\n}"
        apa = authors.join(", ") + " (" + year + "). " + e.title + (" [Preprint]" if e.type == "paper" else (" [" + (e.mime or "File") + "]" if e.type == "media" else "")) + ". OpenDB. " + url
        modal("Cite “" + e.title + "”", "<p class=\"hint\">Citing is a kindness, not a rule: CC0 means no credit is required!</p><b>BibTeX</b><pre id=\"bib\">" + esc(bib) + "</pre><button class=\"gel small plain\" data-copy=\"bib\">Copy BibTeX</button><b>APA style</b><pre id=\"apa\">" + esc(apa) + "</pre><button class=\"gel small plain\" data-copy=\"apa\">Copy APA</button>")
    # Every template, like Wikipedia's template pages, with how many entries use each one
    TPL_GROUPS = ["Maintenance", "Hatnotes", "Rights", "Inline tags"]
    def tplUsers(t):
        def keep_e_5(e):
            return templatesIn(e).has(t)
        def compare_a_5(a, b):
            return a.title.localeCompare(b.title)
        return all().filter(keep_e_5).sort(compare_a_5)
    def tplUsage(t):
        return t.example or "{{" + t.name + "}}"
    def pageTemplates():
        document.title = "Templates - OpenDB"
        def map_g(g):
            def keep_t(t):
                return t.group == g
            def map_t_2(t):
                n = tplUsers(t).length
                return "<a class=\"tpl-row\" href=\"#/template/" + tplSlug(t.name) + "\"><code>" + esc(tplUsage(t)) + "</code><span>" + esc(t.hint) + "</span><small>" + n + " entr" + ("y" if n == 1 else "ies") + "</small></a>"
            return "<h2 class=\"tpl-group\">" + g + "</h2><div class=\"tpl-list\">" + TEMPLATES.filter(keep_t).map(map_t_2).join("") + "</div>"
        view.innerHTML = "<div class=\"card\"><h1 class=\"page\">Templates</h1><p class=\"muted\">Little notices you can add to any entry, like on Wikipedia! Write the name in double curly braces on a line of its own, like <code>{{stub}}</code>, or right after a sentence for the inline tags! Click one to see every entry that has it!</p>" + TPL_GROUPS.map(map_g).join("") + "</div>"
    def pageTemplate(name):
        t = findTpl(name)
        if not t:
            view.innerHTML = "<div class=\"card empty\"><h1 class=\"page\">No template called “" + esc(name) + "”!</h1><p><a href=\"#/templates\">See every template</a>!</p></div>"
            return
        document.title = "{{" + t.name + "}} - OpenDB"
        users = tplUsers(t)
        demo = "The library holds over a million books." + tplUsage(t) if t.kind == "inline" else tplUsage(t)
        demoHtml = "<p class=\"hint\">It puts this note in the sidebar, in place of the CC0 one:</p><div class=\"tpl-side-demo\">" + pdBox(tplContext(tplUsage(t).replace(regex(r"^\{\{|\}\}$", "g"), ""))) + "</div>" if t.kind == "rights" else renderKd(demo, {"type": "article"})
        def map_a_2(a):
            return "<code>{{" + esc(a) + "}}</code>"
        def map_e_5(e):
            return itemRow(e)
        view.innerHTML = "<div class=\"card\"><div class=\"crumbs\"><a href=\"#/templates\">Templates</a> › " + esc(t.name) + "</div>" + "<h1 class=\"page\">{{" + esc(t.name) + "}}</h1><p class=\"lead\">" + esc(t.hint) + "</p>" + "<h2 class=\"tpl-group\">How to use it</h2><pre class=\"tpl-code\"><code>" + esc(tplUsage(t)) + "</code></pre>" + ("<p class=\"hint\">These names work too: " + t.aliases.map(map_a_2).join(" ") + "</p>" if t.aliases else "") + "<h2 class=\"tpl-group\">What it looks like</h2><div class=\"kd-doc tpl-demo\">" + demoHtml + "</div>" + "<h2 class=\"tpl-group\">Entries with this template (" + users.length + ")</h2>" + ("<div class=\"list\">" + users.map(map_e_5).join("") + "</div>" if users.length else "<div class=\"empty\">No entries have it right now!</div>") + "</div>"
    def pageMine():
        list = local_.slice().sort(byUpdated)
        def map_e_6(e):
            return itemRow(Object.assign({}, e, {"local": True}))
        view.innerHTML = "<div class=\"card\"><h1 class=\"page\">On this device</h1><p class=\"muted\">Entries you saved here but have not published yet! They show up in OpenDB for you right away, and nobody else can see them until they are published!</p>" + ("<div class=\"filters\"><button class=\"gel small plain\" id=\"del-all\">🗑 Delete All</button></div><div class=\"list\">" + list.map(map_e_6).join("") + "</div>" if list.length else "<div class=\"empty\">Nothing saved on this device! <a href=\"#/new/article\">Write something</a>!</div>") + "</div>"
        if $("del-all"):
            def onclick_9():
                if not confirm("Delete all " + list.length + " entr" + ("y" if list.length == 1 else "ies") + " saved on this device? Published entries are not affected, but this cannot be undone!"):
                    return
                local_ = []
                saveLocal()
                reindex()
                toast("Everything on this device was deleted!")
                pageMine()
            $("del-all").onclick = onclick_9
    # ---------- Contributing ----------
    def slug(s):
        return String(s or "").toLowerCase().normalize("NFKD").replace(regex(r"[̀-ͯ]", "g"), "").replace(regex(r"[^a-z0-9]+", "g"), "-").replace(regex(r"^-+|-+$", "g"), "").slice(0, 60)
    def yamlStr(v):
        s = String(v)
        return "\"" + s.replace(regex(r'"', "g"), "\\\"") + "\"" if regex(r'^[\[\]"#]|:\s|^\s|\s$', "").test(s) or s == "" else s
    def yamlList(a):
        def map_x_5(x):
            return String(x).replace(regex(r"[,\[\]]", "g"), " ").replace(regex(r"\s+", "g"), " ").trim()
        return "[" + (a or []).map(map_x_5).filter(Boolean).join(", ") + "]"
    def toKdFile(e):
        # format: keydown-text tells Writeout and Bitbook this body is Keydown text (their own files hold HTML)!
        h = ["---", "format: keydown-text", "id: " + e.id, "type: " + e.type, "title: " + yamlStr(e.title), "summary: " + yamlStr(e.summary)]
        if e.type == "paper":
            h.push("abstract: " + yamlStr(String(e.abstract or "").replace(regex(r"\s*\n\s*", "g"), " ")))
        h.push("tags: " + yamlList(e.tags))
        if e.type == "paper":
            h.push("categories: " + yamlList(e.categories))
        if e.fork:
            h.push("fork: " + e.fork)
        if e.preview and e.preview != "auto":
            h.push("preview: " + e.preview)
        h.push("created: " + e.created, "updated: " + (e.updated or e.created), "authors: " + yamlList(e.authors), "license: " + ("Public Domain" if publicDomainOf(e) else "CC0-1.0"))
        if e.type == "media":
            h.push("file: " + (e.file if e.file and not e.dataUrl else "media/" + e.id + extOf(e)), "mime: " + (e.mime or ""))
            if e.width:
                h.push("width: " + e.width, "height: " + e.height)
            if e.duration:
                h.push("duration: " + Math.round(e.duration * 10) / 10)
        def each_3([k, v]):
            return h.push("infobox." + String(k).replace(regex(r"[:\n]", "g"), " ").trim() + ": " + yamlStr(String(v).replace(regex(r"\n", "g"), " ")))
        Object.entries(e.infobox or {}).forEach(each_3)
        h.push("---")
        return h.join("\n") + "\n" + String(e.body or "").trim() + "\n"
    def pageEditor(type, params, editId):
        base = byId.get(editId) if editId else None
        if editId and not base:
            location.hash = "#/new/article?id=" + editId
            return
        type = base.type if base else (type if TYPES[type] else "article")
        def replace_c_2(c):
            return c.toUpperCase()
        d = JSON.parse(JSON.stringify(base)) if base else {"id": params.get("id") or slug(params.get("title") or ""), "type": type, "title": params.get("title") or (params.get("id").replace(regex(r"-", "g"), " ").replace(regex(r"^.", ""), replace_c_2) if params.get("id") else ""), "summary": "", "body": "", "tags": [], "authors": [], "categories": [], "abstract": "", "infobox": {}, "created": today()}
        # ⑂ Fork: a copy of someone's lite to change and share again (it remembers where it came from)
        forkOf = byId.get(params.get("fork")) if not base and params.get("fork") else None
        if forkOf and forkOf.type == "lite":
            type = "lite"
            n = forkOf.id + "-fork"
            k = 2
            while byId.has(n):
                n = forkOf.id + "-fork-" + (k++)
            Object.assign(d, {"id": n, "type": "lite", "title": forkOf.title + " (fork)", "summary": forkOf.summary or "", "body": forkOf.body or "", "tags": (forkOf.tags or []).slice(), "fork": forkOf.id})
        liteFiles = []
        if type == "lite":
            sp = liteSplit(d.body)
            d.body = sp.desc
            liteFiles = sp.files
        if not liteFiles.length:
            liteFiles = [{"name": "", "code": ""}]
        idTouched = not not (base or params.get("id") or forkOf)
        def map_4([k, v]):
            return k + ": " + v
        infoboxText = Object.entries(d.infobox or {}).map(map_4).join("\n")
        def map_t_3(t):
            return "<button type=\"button\" data-type=\"" + t + "\" class=\"" + ("on" if t == type else "") + "\">" + TYPES[t] + "</button>"
        def map_c(c):
            return "<option value=\"" + c[0] + "\"" + (" selected" if (d.preview or "auto") == c[0] else "") + ">" + c[1] + "</option>"
        view.innerHTML = "<div class=\"editor\"><div class=\"card form\" id=\"form\">" + "<h1 class=\"page\">" + ("Edit “" + esc(base.title) + "”" if base else "Contribute") + "</h1>" + ("<p class=\"hint lite-forked\">You are forking <a href=\"#/e/" + forkOf.id + "\">" + esc(forkOf.title) + "</a>: change anything, then save or publish it as your own lite!</p>" if forkOf else "") + ("" if base else "<div class=\"seg\" id=\"types\">" + Object.keys(TYPES).map(map_t_3).join("") + "</div>") + "<label class=\"field\">Title<input id=\"f-title\" maxlength=\"140\" value=\"" + esc(d.title) + "\"></label>" + "<label class=\"field\">Address <small>(lowercase letters, numbers and dashes; this becomes the link #/e/…)</small><input id=\"f-id\" maxlength=\"60\" value=\"" + esc(d.id) + "\"" + (" disabled" if base else "") + "></label>" + "<label class=\"field\">One-sentence summary<input id=\"f-summary\" maxlength=\"300\" value=\"" + esc(d.summary) + "\"></label>" + "<div id=\"media-fields\" hidden><label class=\"field\">File <small>(pictures: PNG, JPEG, SVG, WebP or GIF up to 2 MB; music: MP3, OGG or WAV; videos: MP4, MOV or MKV, up to 20 MB)</small><input id=\"f-file\" type=\"file\" accept=\"image/*,audio/*,video/*,.mp3,.ogg,.wav,.mp4,.mov,.mkv\"></label><p class=\"hint\" id=\"file-info\"></p></div>" + "<div id=\"paper-fields\" hidden><label class=\"field\">Abstract<textarea id=\"f-abstract\">" + esc(d.abstract) + "</textarea></label>" + "<label class=\"field\">Categories <small>(comma separated, arXiv style like cs.PL, math.NT, q-bio.PE)</small><input id=\"f-categories\" value=\"" + esc((d.categories or []).join(", ")) + "\"></label></div>" + "<label class=\"field\">" + ("Full text" if type == "paper" else ("Description" if type == "media" or type == "lite" else "Article")) + " <small>(<a href=\"#\" id=\"kd-guide\">Keydown</a>: # Heading, ## Subheading, **bold**, *italic*, * list item, #G#chip#, =B=orb=B=, $math$, $$display math$$, [[other-entry]] links, [text](https://example.com) web links, ![caption](media:file-id), footnotes [^1], <a href=\"#/templates\" target=\"_blank\">templates</a> like {{stub}})</small><textarea id=\"f-body\" class=\"body\">" + esc(d.body) + "</textarea></label>" + "<div class=\"actions\"><button type=\"button\" class=\"gel small plain\" id=\"add-math\" title=\"Build an equation with buttons, no LaTeX needed!\">Σ Insert math</button><span class=\"hl-wrap\"><button type=\"button\" class=\"gel small plain\" id=\"add-hl\" aria-haspopup=\"true\" aria-expanded=\"false\" title=\"Highlights and the Bubble Chip cousins, with a preview of every color!\">🖍 Highlight</button></span><button type=\"button\" class=\"gel small plain\" id=\"add-tpl\" title=\"Stub notices, citation needed, file improvement and more!\">⚑ Add a template</button><button type=\"button\" class=\"gel small plain\" id=\"open-file\" title=\"An OpenDB entry, a Writeout document or a Bitbook note!\">📂 Open .kd / .kn</button><input type=\"file\" id=\"f-open\" accept=\".kd,.kn,.md,.txt\" hidden></div>" + "<div id=\"lite-fields\" hidden><p class=\"field-title\">Files <small>(code or any text: give each one a name with its ending, like hello.js, style.css or water.gdshader)</small></p><div id=\"lite-list\" class=\"lite-edit-list\"></div>" + "<label class=\"field\">Preview <small>(what runs on the lite’s page: a web page, CSS, Svelte, a Python terminal, a Zonerider scene, a Godot shader or Keydown)</small><select id=\"f-preview\">" + PREVIEW_CHOICES.map(map_c).join("") + "</select></label>" + "<div class=\"actions\"><button type=\"button\" class=\"gel small plain\" id=\"lite-add\">＋ Add a file</button><button type=\"button\" class=\"gel small plain\" id=\"lite-open\">📂 Add files from this device</button><input type=\"file\" id=\"lite-pick\" multiple hidden></div></div>" + "<label class=\"field\">Tags <small>(comma separated)</small><input id=\"f-tags\" value=\"" + esc((d.tags or []).join(", ")) + "\"></label>" + "<label class=\"field\">Authors <small>(comma separated; any name you like, or leave it empty)</small><input id=\"f-authors\" value=\"" + esc((d.authors or []).join(", ")) + "\"></label>" + "<label class=\"field\">Infobox <small>(optional, one “Label: value” per line)</small><textarea id=\"f-infobox\" style=\"min-height:70px\">" + esc(infoboxText) + "</textarea></label>" + "<label class=\"check\"><input type=\"checkbox\" id=\"f-cc0\"><span>I dedicate this " + ("change" if base else "entry") + " to the public domain under <a href=\"https://creativecommons.org/publicdomain/zero/1.0/\" target=\"_blank\" rel=\"noopener noreferrer\">CC0 1.0</a>, and I made it myself or it is already in the public domain!</span></label>" + "<ul class=\"problems\" id=\"problems\"></ul>" + "<div class=\"actions\"><button class=\"gel green\" id=\"save-local\">💾 Save on this device</button><button class=\"gel\" id=\"publish\">🌐 Publish for everyone</button><button class=\"gel plain\" id=\"dl-file\">⬇ Download file</button></div>" + "<p class=\"hint\">Saving keeps it on this device and shows it in OpenDB for you right away! Publishing proposes it to the public repository, where a maintainer reviews it before everyone can see it!</p>" + "</div><div class=\"card preview-card\"><p class=\"muted\" style=\"margin-bottom:8px\">Live preview</p><div id=\"preview\"></div><div id=\"lite-live\" class=\"lite-preview\"></div></div></div>"
        def get(id):
            return $(id).value
        def list(id):
            def map_s_2(s):
                return s.trim()
            return get(id).split(",").map(map_s_2).filter(Boolean)
        file = {"dataUrl": base.dataUrl or None, "mime": base.mime, "width": base.width, "height": base.height, "duration": base.duration, "ext": base.ext, "file": base.file} if base and base.type == "media" else None
        def current():
            info = {}
            def each_l(l):
                m = regex(r"^\s*([^:]+):\s*(.+)$", "").exec(l)
                if m:
                    info[m[1].trim()] = m[2].trim()
            get("f-infobox").split("\n").forEach(each_l)
            e = {"id": get("f-id").trim(), "type": type, "title": get("f-title").trim(), "summary": get("f-summary").trim(), "body": get("f-body"), "tags": list("f-tags"), "authors": list("f-authors"), "infobox": info, "created": d.created or today(), "updated": today(), "license": "Public Domain" if regex(r"\{\{\s*(public[ -]?domain|pd)\s*(\|[^{}]*)?\}\}", "i").test(get("f-body")) else "CC0-1.0"}
            if type == "paper":
                e.abstract = get("f-abstract").trim()
                e.categories = list("f-categories")
            if type == "lite":
                e.body = liteJoin(get("f-body"), liteUsed())
                if d.fork:
                    e.fork = d.fork
                if get("f-preview") != "auto":
                    e.preview = get("f-preview")
            if type == "media" and file:
                Object.assign(e, {"mime": file.mime, "width": file.width, "height": file.height}, {"duration": file.duration} if file.duration else {}, {"ext": file.ext} if file.ext else {}, {"dataUrl": file.dataUrl} if file.dataUrl else {}, {"file": file.file} if file.file else {})
            return e
        def problems(e, publishing):
            p = []
            if not e.title:
                p.push("Add a title!")
            if not regex(r"^[a-z0-9]+(-[a-z0-9]+)*$", "").test(e.id):
                p.push("The address can only use lowercase letters, numbers and single dashes!")
            elif not base and byId.has(e.id):
                p.push("Another entry already uses the address “" + e.id + "”!")
            if not e.summary:
                p.push("Add a one-sentence summary!")
            if type == "paper" and not e.abstract:
                p.push("Papers need an abstract!")
            if type == "media" and not (e.dataUrl or e.file):
                p.push("Choose a file to share!")
            if type == "article" and e.body.trim().length < 40:
                p.push("Write a little more of the article (at least a couple of sentences)!")
            if type == "lite":
                fl = liteUsed()
                names = Set()
                if not fl.length:
                    p.push("Add at least one file!")
                def each_f_2(f):
                    const n = f.name.trim()
                    if not n:
                        p.push("Every file needs a name, like hello.js!")
                    elif not regex(r'^[^\/\\:*?"<>|]+$', "").test(n):
                        p.push("The file name “" + n + "” has a character that file names cannot use!")
                    elif names.has(n.toLowerCase()):
                        p.push("Two files are called “" + n + "”!")
                    names.add(n.toLowerCase())
                    if not f.code.trim():
                        p.push("“" + (n or "A file") + "” is empty!")
                fl.forEach(each_f_2)
            if not $("f-cc0").checked:
                p.push("Tick the public domain (CC0) box: everything in OpenDB is free for everyone!")
            # an entry that is already on GitHub keeps its file when only the words change, so there is nothing to choose again! A brand new entry (or one only saved here) still needs its file included
            if publishing and type == "media" and not e.dataUrl and not (base and not base.local and e.file):
                p.push("Choose the file again so it can be included!")
            return p
        def preview():
            e = current()
            fake = Object.assign({}, e, {"local": True})
            img = "<figure class=\"figure\">" + mediaTag(e, e.dataUrl or mediaSrc(e), e.title or "") + "</figure>" if type == "media" and (e.dataUrl or e.file) else ""
            head = "<p class=\"authors\">" + esc(e.authors.join(", ")) + "</p>" + ("<div class=\"abstract\"><b>Abstract</b>" + esc(e.abstract) + "</div>" if e.abstract else "") if type == "paper" else "<p class=\"lead\">" + esc(e.summary) + "</p>"
            $("preview").innerHTML = "<h1 class=\"page\">" + esc(e.title or "Untitled") + badge(fake) + "</h1>" + head + img + "<div class=\"kd-doc\">" + renderKd(get("f-body") if type == "lite" else e.body, e) + "</div>" + (liteFilesHtml(liteUsed(), True) if type == "lite" else "")
            next($("preview").querySelector(".kd-doc"))
            livePreview()
        def syncType():
            $("media-fields").hidden = type != "media"
            $("paper-fields").hidden = type != "paper"
            $("lite-fields").hidden = type != "lite"
            if type == "lite":
                drawLite()
            preview()
        # the lite's preview, rebuilt a moment after the files (or the Preview choice) stop changing
        let liveT = 0
        liveKey = ""
        def livePreview():
            clearTimeout(liveT)
            def later():
                box = $("lite-live")
                if not box:
                    return
                def keep_f(f):
                    return f.name
                files = liteUsed().filter(keep_f) if type == "lite" else []
                choice = get("f-preview") if $("f-preview") else "auto"
                key = JSON.stringify([files, choice])
                if key == liveKey:
                    return
                liveKey = key
                const k = window.LitePreview.auto(files, choice) if window.LitePreview and files.length else None
                if not k:
                    box.innerHTML = ""
                    return
                window.LitePreview.mount(box, files, k)
            liveT = setTimeout(later, 700)
        # Lite files: a name and a box of text each, as many as you like
        def liteUsed():
            def keep_f_2(f):
                return f.name.trim() or f.code.trim()
            def map_f_6(f):
                return {"name": f.name.trim(), "code": f.code}
            return liteFiles.filter(keep_f_2).map(map_f_6)
        def drawLite():
            def map_f_7(f, i):
                return "<div class=\"lite-edit\" data-i=\"" + i + "\"><div class=\"lite-edit-head\"><input class=\"lite-fname\" placeholder=\"name.ext (like hello.js)\" maxlength=\"80\" value=\"" + esc(f.name) + "\" aria-label=\"File " + (i + 1) + " name\">" + "<span class=\"lite-lang\">" + esc(liteLang(f.name)) + "</span><button type=\"button\" class=\"gel small plain lite-del\"" + (" disabled" if liteFiles.length < 2 else "") + " aria-label=\"Remove file " + (i + 1) + "\">Remove</button></div>" + "<textarea class=\"lite-fcode\" spellcheck=\"false\" aria-label=\"File " + (i + 1) + " contents\" placeholder=\"Paste or type the file here!\">" + esc(f.code) + "</textarea></div>"
            $("lite-list").innerHTML = liteFiles.map(map_f_7).join("")
        def on_input(ev):
            row = ev.target.closest(".lite-edit")
            if not row:
                return
            f = liteFiles[+row.dataset.i]
            if ev.target.classList.contains("lite-fname"):
                f.name = ev.target.value
                row.querySelector(".lite-lang").textContent = liteLang(f.name)
            elif ev.target.classList.contains("lite-fcode"):
                f.code = ev.target.value
        $("lite-list").addEventListener("input", on_input)
        # Tab types a tab in a file (Escape first, then Tab, moves on like everywhere else)
        liteEsc = False
        def on_keydown(ev):
            if not ev.target.classList.contains("lite-fcode"):
                return
            if ev.key == "Escape":
                liteEsc = True
                return
            if ev.key == "Tab" and not ev.shiftKey and not liteEsc:
                ev.preventDefault()
                ev.target.setRangeText("\t", ev.target.selectionStart, ev.target.selectionEnd, "end")
                ev.target.dispatchEvent(Event("input", {"bubbles": True}))
            liteEsc = False
        $("lite-list").addEventListener("keydown", on_keydown)
        def on_click(ev):
            b = ev.target.closest(".lite-del")
            if not b or liteFiles.length < 2:
                return
            liteFiles.splice(+b.closest(".lite-edit").dataset.i, 1)
            drawLite()
            preview()
        $("lite-list").addEventListener("click", on_click)
        def onclick_10():
            liteFiles.push({"name": "", "code": ""})
            drawLite()
            const all = $("lite-list").querySelectorAll(".lite-fname")
            all[all.length - 1].focus()
        $("lite-add").onclick = onclick_10
        def onclick_11():
            return $("lite-pick").click()
        $("lite-open").onclick = onclick_11
        def onchange_3(ev):
            picked = Array.from(ev.target.files or [])
            ev.target.value = ""
            def keep_f_3(f):
                return f.size > 512 * 1024
            big = picked.filter(keep_f_3)
            if big.length:
                def map_f_8(f):
                    return f.name
                toast(big.map(map_f_8).join(", ") + " is over 512 KB, so it was left out!")
            def keep_f_4(f):
                return f.size <= 512 * 1024
            def map_f_9(f):
                def then_code(code):
                    return {"name": f.name, "code": code}
                return f.text().then(then_code)
            def then_got(got):
                if not got.length:
                    return
                if liteFiles.length == 1 and not liteFiles[0].name and not liteFiles[0].code:
                    liteFiles = []
                liteFiles = liteFiles.concat(got)
                if not get("f-title"):
                    $("f-title").value = got[0].name.replace(regex(r"\.[^.]+$", ""), "").replace(regex(r"[-_]+", "g"), " ")
                    if not idTouched:
                        $("f-id").value = slug(get("f-title"))
                drawLite()
                preview()
                toast("Added " + got.length + " file" + ("" if got.length == 1 else "s") + "!")
            Promise.all(picked.filter(keep_f_4).map(map_f_9)).then(then_got)
        $("lite-pick").onchange = onchange_3
        def on_input_2(ev):
            if ev.target.id == "f-title" and not idTouched:
                $("f-id").value = slug(get("f-title"))
            if ev.target.id == "f-id":
                idTouched = True
            $("problems").innerHTML = ""
            preview()
        $("form").addEventListener("input", on_input_2)
        if $("types"):
            def onclick_12(ev):
                b = ev.target.closest("[data-type]")
                if not b:
                    return
                type = b.dataset.type
                history.replaceState(None, "", "#/new/" + type)
                def each_x(x):
                    return x.classList.toggle("on", x == b)
                $("types").querySelectorAll("button").forEach(each_x)
                $("form").querySelector("#f-body").closest("label").firstChild.textContent = ("Full text" if type == "paper" else ("Description" if type == "media" or type == "lite" else "Article")) + " "
                syncType()
            $("types").onclick = onclick_12
        def onchange_4(ev):
            f = ev.target.files[0]
            if not f:
                return
            ext = (regex(r"\.([a-z0-9]+)$", "i").exec(f.name) or [])[1] or ""
            mime = f.type or EXT_MIME[ext.toLowerCase()] or "application/octet-stream"
            kind = mediaKind({"mime": mime, "file": f.name})
            if kind == "image" and not regex(r"^image\/", "").test(mime):
                toast("Pick a picture, a song (MP3, OGG, WAV) or a video (MP4, MOV, MKV)!")
                ev.target.value = ""
                return
            limit = 2 if kind == "image" else 20
            if f.size > limit * 1024 * 1024:
                toast("That file is over " + limit + " MB! Try a smaller one!")
                ev.target.value = ""
                return
            def done(extra, info):
                file = Object.assign({"dataUrl": playable(r.result), "mime": mime, "ext": ext.toLowerCase() or undefined}, extra)
                $("file-info").textContent = f.name + " · " + ((f.size / 1048576).toFixed(1) + " MB" if f.size > 1024 * 1024 else Math.round(f.size / 1024) + " KB") + (" · " + info if info else "")
                if not get("f-title"):
                    $("f-title").value = f.name.replace(regex(r"\.[^.]+$", ""), "").replace(regex(r"[-_]+", "g"), " ")
                    if not idTouched:
                        $("f-id").value = slug(get("f-title"))
                preview()
            # a .mov is usually MP4 inside: Chrome only plays it when it is called MP4 (the file keeps its .mov name)
            def playable(url):
                return url.replace(regex(r"^data:video\/quicktime", ""), "data:video/mp4") if mime == "video/quicktime" else url
            r = FileReader()
            def onload_2():
                if kind == "image":
                    img = Image()
                    def onload_3():
                        return done({"width": img.naturalWidth, "height": img.naturalHeight}, img.naturalWidth + " × " + img.naturalHeight)
                    img.onload = onload_3
                    def onerror_2():
                        toast("That file could not be read as an image!")
                    img.onerror = onerror_2
                    img.src = r.result
                    return
                # music and videos: read the length (and a video's size) from the file itself
                el = document.createElement(kind)
                el.preload = "metadata"
                def onloadedmetadata_2():
                    extra = {"duration": Math.round(el.duration * 10) / 10 if isFinite(el.duration) else undefined}
                    if kind == "video" and el.videoWidth:
                        extra.width = el.videoWidth
                        extra.height = el.videoHeight
                    done(extra, (clock(extra.duration) if extra.duration else "") + (" · " + extra.width + " × " + extra.height if extra.width else ""))
                el.onloadedmetadata = onloadedmetadata_2
                # some browsers cannot play every format (Safari and MKV, for example): it is still shared, just without its length
                def onerror_3():
                    done({}, "this browser cannot play it, but it can still be shared")
                el.onerror = onerror_3
                el.src = playable(r.result)
            r.onload = onload_2
            r.readAsDataURL(f)
        $("f-file").onchange = onchange_4
        def showProblems(p):
            def map_x_6(x):
                return "<li>" + esc(x) + "</li>"
            $("problems").innerHTML = p.map(map_x_6).join("")
            if p.length:
                $("problems").scrollIntoView({"block": "center", "behavior": "smooth"})
            return not p.length
        def onclick_13():
            if typeof(window.kdMathBox) != "function":
                toast("The equation box could not load!")
                return
            box = $("f-body")
            s0 = box.selectionStart
            s1 = box.selectionEnd
            def on_done(tex, display):
                piece = "\n$$" + tex + "$$\n" if display else "$" + tex + "$"
                box.setRangeText(piece, s0, s1, "end")
                box.focus()
                preview()
            window.kdMathBox({"display": False, "onDone": on_done})
        $("add-math").onclick = onclick_13
        # Open any .kd or .kn file: OpenDB entries, Writeout documents and Bitbook notes all fill the form!
        def onclick_14():
            return $("f-open").click()
        $("open-file").onclick = onclick_14
        def onchange_5(ev):
            f = ev.target.files[0]
            ev.target.value = ""
            if not f:
                return
            if not window.kdDoc:
                toast("The file reader could not load!")
                return
            def then_text(text):
                x = window.kdDoc.toEntry(text)
                if not base and TYPES[x.type] and x.type != type and $("types"):
                    $("types").querySelector("[data-type=\"" + x.type + "\"]").click()
                def set(id, v):
                    if v != undefined and v is not null and v != "":
                        $(id).value = v.join(", ") if Array.isArray(v) else String(v)
                set("f-title", x.title)
                if not base and regex(r"^[a-z0-9]+(-[a-z0-9]+)*$", "").test(String(x.id or "")):
                    $("f-id").value = x.id
                    idTouched = True
                elif not base and not idTouched and x.title:
                    $("f-id").value = slug(x.title)
                set("f-summary", x.summary)
                set("f-body", x.body)
                set("f-tags", x.tags)
                set("f-authors", x.authors)
                if type == "paper":
                    set("f-abstract", x.abstract)
                    set("f-categories", x.categories)
                if x.infobox and Object.keys(x.infobox).length:
                    def map_5([k, v]):
                        return k + ": " + v
                    $("f-infobox").value = Object.entries(x.infobox).map(map_5).join("\n")
                $("problems").innerHTML = ""
                preview()
                toast("Opened " + f.name + "!")
            def then_2():
                return toast("That file could not be read!")
            f.text().then(then_text, then_2)
        $("f-open").onchange = onchange_5
        # Highlight: every Annotate style that Keydown can write, and the Bubble Chip cousins, each in a dropdown of its colors
        def onclick_15(ev):
            ev.stopPropagation()
            old = document.getElementById("hl-pop")
            if old:
                closeHl()
                return
            box = $("f-body")
            s0 = box.selectionStart
            s1 = box.selectionEnd
            pop = document.createElement("div")
            pop.id = "hl-pop"
            pop.className = "hl-pop"
            pop.setAttribute("role", "dialog")
            pop.setAttribute("aria-label", "Highlights and chips")
            groups = hlGroups()
            def map_g_2(g):
                def map_c_2(c, ci):
                    def map_d(d):
                        return "<button type=\"button\" class=\"hl-color\" data-o=\"" + esc(d.o) + "\" data-c=\"" + esc(d.c) + "\" title=\"" + esc(c.name + ": " + hlColor(d)) + "\">" + hlPreview(d) + "</button>"
                    return "<details class=\"hl-cat\"><summary><span class=\"hl-cat-name\">" + esc(c.name) + "</span><span class=\"hl-cat-peek\" aria-hidden=\"true\">" + hlPreview(c.items[Math.min(c.items.length - 1, 9)]) + "</span></summary>" + "<div class=\"hl-colors\">" + c.items.map(map_d).join("") + "</div></details>"
                return "<div class=\"hl-group\"><b>" + esc(g.name) + "</b>" + g.cats.map(map_c_2).join("") + "</div>"
            pop.innerHTML = "<p class=\"hint\">Pick a style, then a color! It wraps the text you selected (or adds a sample to change)!</p>" + groups.map(map_g_2).join("")
            $("add-hl").parentElement.appendChild(pop)
            $("add-hl").setAttribute("aria-expanded", "true")
            def onclick_16(e):
                e.stopPropagation()
                b = e.target.closest(".hl-color")
                if not b:
                    return
                picked = box.value.slice(s0, s1)
                inner = picked or hlColor({"o": b.dataset.o})
                box.setRangeText(b.dataset.o + inner + b.dataset.c, s0, s1, "end")
                box.focus()
                box.setSelectionRange(s0 + b.dataset.o.length, s0 + b.dataset.o.length + inner.length)
                closeHl()
                preview()
            pop.onclick = onclick_16
        $("add-hl").onclick = onclick_15
        def closeHl():
            pop = document.getElementById("hl-pop")
            if pop:
                pop.remove()
            if $("add-hl"):
                $("add-hl").setAttribute("aria-expanded", "false")
        def on_click_2(e):
            if not e.target.closest or not e.target.closest("#hl-pop"):
                closeHl()
        document.addEventListener("click", on_click_2)
        def on_keydown_2(e):
            if e.key == "Escape" and document.getElementById("hl-pop"):
                closeHl()
                $("add-hl").focus()
        document.addEventListener("keydown", on_keydown_2)
        # Templates: maintenance boxes go at the top, the stub note at the bottom, the rest where the cursor is
        def onclick_17():
            box = $("f-body")
            s0 = box.selectionStart
            s1 = box.selectionEnd
            def map_g_3(g):
                def keep_t_2(t):
                    return t.group == g
                def map_t_4(t):
                    return "<button type=\"button\" class=\"tpl-pick\" data-tpl=\"" + esc(t.name) + "\"><code>" + esc(tplUsage(t)) + "</code><span>" + esc(t.hint) + "</span></button>"
                return "<b class=\"tpl-pick-group\">" + g + "</b><div class=\"tpl-picks\">" + TEMPLATES.filter(keep_t_2).map(map_t_4).join("") + "</div>"
            modal("Add a template", "<p class=\"hint\">Pick a notice to add to this " + {"article": "article", "media": "file", "paper": "paper", "lite": "lite"}[type] + "! Things after a <code>|</code> are details you can change!</p>" + TPL_GROUPS.map(map_g_3).join(""))
            def onclick_18(ev):
                b = ev.target.closest("[data-tpl]")
                if not b:
                    return
                t = findTpl(b.dataset.tpl)
                text = tplUsage(t)
                v = box.value
                if t.kind == "inline":
                    box.setRangeText(text, s0, s1, "end")
                elif t.where == "end":
                    box.value = v.replace(regex(r"\s+$", ""), "") + ("\n\n" if v.trim() else "") + text + "\n"
                elif t.kind == "hatnote" or t.name == "expand":
                    before = v.slice(0, s0)
                    after = v.slice(s1)
                    box.setRangeText(("\n" if before and not before.endsWith("\n") else "") + text + ("" if after.startsWith("\n") else "\n"), s0, s1, "end")
                else:
                    box.value = text + "\n" + ("\n" if v and not regex(r"^\{\{", "").test(v) else "") + v
                $("modal").hidden = True
                box.focus()
                preview()
            $("modal-body").onclick = onclick_18
        $("add-tpl").onclick = onclick_17
        def onclick_19(ev):
            ev.preventDefault()
            modal("Keydown guide", "<p class=\"hint\">Keydown is the formatting language of Radii Office! Wrap text in a trigger to style it! OpenDB adds $LaTeX$ math, [[wiki links]], media and footnotes on top!</p><div class=\"kd-doc\">" + EXTRAS_GUIDE() + window.kdBuildGuideHTML() + "</div>" if typeof(window.kdBuildGuideHTML) == "function" else "The Keydown guide could not load!")
        $("kd-guide").onclick = onclick_19
        def onclick_20():
            e = current()
            if not showProblems(problems(e, False)):
                return
            if e.dataUrl and e.dataUrl.length > 3500000:
                toast("That file is too big to keep on this device! Publish it or download it instead!")
                return
            def keep_x_3(x):
                return x.id != e.id
            local_ = local_.filter(keep_x_3).concat([e])
            if not saveLocal():
                return
            reindex()
            toast("Saved on this device!")
            location.hash = "#/e/" + e.id
        $("save-local").onclick = onclick_20
        def onclick_21():
            e = current()
            if not showProblems(problems(e, False)):
                return
            download(e.id + ".kd", toKdFile(e), "text/plain")
            if e.dataUrl:
                downloadUrl(e.id + extOf(e), e.dataUrl)
        $("dl-file").onclick = onclick_21
        def onclick_22():
            e = current()
            if not showProblems(problems(e, True)):
                return
            publish(e, not not base and not base.local)
        $("publish").onclick = onclick_22
        syncType()
    # Publishing: GitHub opens with the new file filled in, ready to propose as a change!
    def publish(e, existing):
        md = toKdFile(e)
        entriesUrl = "https://github.com/" + REPO + "/new/" + BRANCH + "/" + REPO_DIR + "/entries?filename=" + encodeURIComponent(e.id + ".kd") + "&value=" + encodeURIComponent(md)
        editUrl = "https://github.com/" + REPO + "/edit/" + BRANCH + "/" + REPO_DIR + "/entries/" + e.id + ".kd"
        uploadMedia = "https://github.com/" + REPO + "/upload/" + BRANCH + "/" + REPO_DIR + "/media"
        uploadEntries = "https://github.com/" + REPO + "/upload/" + BRANCH + "/" + REPO_DIR + "/entries"
        short = entriesUrl.length < 7500
        let steps
        if existing:
            steps = "<ol><li>Your new version is copied below (and to your clipboard)!</li><li><a href=\"" + editUrl + "\" target=\"_blank\" rel=\"noopener noreferrer\">Open the entry on GitHub</a>, select everything in the editor and paste!</li><li>Choose “Propose changes”. A maintainer reviews it, and then it is live for everyone!</li></ol>"
            if e.type == "media" and e.dataUrl:
                downloadUrl(e.id + extOf(e), e.dataUrl)
                steps = steps.replace("</ol>", "<li>You chose a new file, so <b>" + esc(e.id + extOf(e)) + "</b> was downloaded too: <a href=\"" + uploadMedia + "\" target=\"_blank\" rel=\"noopener noreferrer\">upload it to the media folder</a> (it replaces the old one)!</li></ol>")
            copy(md)
        elif e.type == "media":
            download(e.id + ".kd", md, "text/plain")
            downloadUrl(e.id + extOf(e), e.dataUrl)
            steps = "<ol><li>Two files were downloaded: <b>" + esc(e.id + extOf(e)) + "</b> (the file) and <b>" + esc(e.id) + ".kd</b> (its description)!</li><li><a href=\"" + uploadMedia + "\" target=\"_blank\" rel=\"noopener noreferrer\">Upload " + esc(e.id + extOf(e)) + " to the media folder</a> and choose “Propose changes”!</li><li>Then <a href=\"" + uploadEntries + "\" target=\"_blank\" rel=\"noopener noreferrer\">upload " + esc(e.id) + ".kd to the entries folder</a> the same way!</li></ol>"
        elif short:
            window.open(entriesUrl, "_blank", "noopener")
            steps = "<ol><li>GitHub opened in a new tab with your entry already filled in! (<a href=\"" + entriesUrl + "\" target=\"_blank\" rel=\"noopener noreferrer\">Open it again</a>)</li><li>Sign in if asked, then choose “Propose changes”!</li><li>A maintainer reviews it, and then it is live for everyone!</li></ol>"
        else:
            download(e.id + ".kd", md, "text/plain")
            steps = "<ol><li>Your entry is long, so it was downloaded as <b>" + esc(e.id) + ".kd</b>!</li><li><a href=\"" + uploadEntries + "\" target=\"_blank\" rel=\"noopener noreferrer\">Upload it to the entries folder on GitHub</a> and choose “Propose changes”!</li></ol>"
        def keep_x_4(x):
            return x.id != e.id
        local_ = local_.filter(keep_x_4).concat([e])
        saveLocal()
        reindex()
        modal("Publish “" + e.title + "”", "<p>Thank you for giving this to everyone!</p>" + steps + "<p class=\"hint\">It is also saved on this device, so you can see it right away! You need a free GitHub account to propose changes!</p><b>The entry file</b><pre id=\"md-out\">" + esc(md) + "</pre><button class=\"gel small plain\" data-copy=\"md-out\">Copy file</button>")
    # ---------- Helpers ----------
    def download(name, text, type):
        downloadUrl(name, URL.createObjectURL(Blob([text], {"type": type + ";charset=utf-8"})), True)
    def downloadUrl(name, url, revoke):
        a = document.createElement("a")
        a.href = url
        a.download = name
        document.body.appendChild(a)
        a.click()
        a.remove()
        if revoke:
            def later_2():
                return URL.revokeObjectURL(url)
            setTimeout(later_2, 4000)
    def copy(text):
        try:
            def then_3():
                return toast("Copied!")
            def then_4():
                pass
            navigator.clipboard.writeText(text).then(then_3, then_4)
        except Exception as e:
            # the text is shown to copy by hand
            pass
    def modal(title, html):
        $("modal-title").textContent = title
        $("modal-body").innerHTML = html
        $("modal").hidden = False
    def onclick_23():
        $("modal").hidden = True
    $("modal-x").onclick = onclick_23
    def onclick_24(ev):
        if ev.target.id == "modal":
            $("modal").hidden = True
        c = ev.target.closest("[data-copy]")
        if c:
            copy($(c.dataset.copy).textContent)
    $("modal").onclick = onclick_24
    def on_keydown_3(ev):
        if ev.key == "Escape":
            $("modal").hidden = True
    document.addEventListener("keydown", on_keydown_3)
    toastT = None
    def toast(msg):
        t = $("toast")
        t.textContent = msg
        t.classList.add("show")
        clearTimeout(toastT)
        def later_3():
            return t.classList.remove("show")
        toastT = setTimeout(later_3, 2400)
    # ---------- Router ----------
    def route():
        raw = location.hash.replace(regex(r"^#\/?", ""), "")
        pathPart, query = raw.split("?")
        parts = pathPart.split("/").map(decodeURIComponent)
        params = URLSearchParams(query or "")
        document.title = "OpenDB - Radii Office"
        def each_a(a):
            return a.classList.toggle("on", a.getAttribute("href") == "#/" + parts.slice(0, 2).join("/"))
        document.querySelectorAll(".nav a").forEach(each_a)
        if loadError and not all().length:
            view.innerHTML = "<div class=\"card empty\"><h1 class=\"page\">OpenDB could not load its data!</h1><p>" + esc(loadError) + "</p></div>"
            return
        if parts[0] != "embed":
            document.body.classList.remove("odb-embed")
        switch parts[0]:
            case "":
                pageHome()
                break
            case "embed":
                pageEmbed(parts[1] or "")
                return
            case "browse":
                pageBrowse(parts[1], params) if TYPES[parts[1]] else pageHome()
                break
            case "e":
                pageEntry(parts[1] or "")
                break
            case "tag":
                pageTag(parts[1] or "")
                break
            case "search":
                pageSearch(parts.slice(1).join("/"))
                break
            case "new":
                pageEditor(parts[1], params, None)
                break
            case "edit":
                pageEditor(None, params, parts[1])
                break
            case "mine":
                pageMine()
                break
            case "templates":
                pageTemplates()
                break
            case "template":
                pageTemplate(parts[1] or "")
                break
            case "random":
                block:
                    list = all()
                    if list.length:
                        location.replace("#/e/" + list[Math.floor(Math.random() * list.length)].id)
                    return
            default:
                pageEntry(parts[0])
        if parts[0] != "search":
            $("q").value = ""
        window.scrollTo(0, 0)
    # footnote links jump inside the page without changing the route
    def on_click_3(ev):
        a = ev.target.closest("a[data-scroll]")
        if not a:
            return
        ev.preventDefault()
        t = document.getElementById(a.getAttribute("href").slice(1))
        if t:
            t.scrollIntoView({"behavior": "smooth", "block": "center"})
    view.addEventListener("click", on_click_3)
    def on_submit(ev):
        ev.preventDefault()
        q = $("q").value.trim()
        if q:
            location.hash = "#/search/" + encodeURIComponent(q)
    $("search-form").addEventListener("submit", on_submit)
    liveT = None
    def on_input_3():
        clearTimeout(liveT)
        def later_4():
            q = $("q").value.trim()
            if q.length > 1:
                js(r"""history.replaceState(null, '', '#/search/' + encodeURIComponent(q)), pageSearch(q);""")
        liveT = setTimeout(later_4, 180)
    $("q").addEventListener("input", on_input_3)
    window.addEventListener("hashchange", route)
    # ---------- Start ----------
    loadLocal()
    def then_r(r):
        if not r.ok:
            raise Error("data/index.json answered " + r.status)
        return r.json()
    def then_data(data):
        shared = data.entries if Array.isArray(data.entries) else []
    def on_error(e):
        loadError = ("Browsers block reading files on file:// pages, so open OpenDB through a web server! " if location.protocol == "file:" else "") + e.message
    def then_5():
        reindex()
        route()
    fetch("data/index.json", {"cache": "no-cache"}).then(then_r).then(then_data).catch(on_error).then(then_5)
    def search_2(q):
        def map_r_3(r):
            return r.e.id
        return search(q).map(map_r_3)
    def entries_2():
        return all()
    window.OpenDB = {"search": search_2, "entries": entries_2, "toKdFile": toKdFile, "renderKd": renderKd}
fn_s7ci()
# Dark Keydown for OpenDB: on a dark layout (Twilight, Graphite, Nova dark) the Keydown style sheets are swapped for dark ones, where every see-through
# fade is white (the same rewrite the documentation's Dark Keydown does; scripts/build_dark_css.mjs makes opendb/dark/*.css ahead of time, so nothing slow runs here).
def fn_s7ci_2():
    use strict
    NAMES = regex(r"^(?:\.\.\/(?:phosphor|writeout)\/)(keydown\.css|poolside-embed\.css|annotate-hl\.css|keydown-packs\.css)(\?.*)?$", "")
    def isDark():
        c = document.body.classList
        return c.contains("tw-twilight") or c.contains("tw-graphite") or c.contains("nv-dark")
    last = None
    def apply():
        dark = isDark()
        if dark == last:
            return
        last = dark
        def each_l_2(l):
            orig = l.dataset.dkOrig or l.getAttribute("href") or ""
            m = NAMES.exec(orig)
            if not m:
                return
            l.dataset.dkOrig = orig
            want = "dark/" + m[1] + (m[2] or "") if dark else orig
            if l.getAttribute("href") != want:
                l.setAttribute("href", want)
        document.querySelectorAll("link[rel=\"stylesheet\"]").forEach(each_l_2)
    def boot():
        apply()
        try:
            MutationObserver(apply).observe(document.body, {"attributes": True, "attributeFilter": ["class"]})
        except Exception as e:
            pass
        def on_os_layout():
            setTimeout(apply, 50)
        window.addEventListener("os-layout", on_os_layout)
    if document.body:
        boot()
    else:
        document.addEventListener("DOMContentLoaded", boot)
fn_s7ci_2()
