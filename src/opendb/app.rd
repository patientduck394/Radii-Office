# radix: js
# OpenDB! A free, open-access database of articles, media and papers, all public domain (CC0).
# The site is static: data/index.json is built from data/entries/*.md (scripts/build_opendb.mjs),
# and new entries are saved on your device right away, then proposed to the public repository.
def _cbs7ci_1():
    js("'use strict'")
    REPO = "patientduck394/Radii-Office"
    BRANCH = "main"
    REPO_DIR = "src/opendb/data"
    TYPES = {"article": "Article", "media": "Media", "paper": "Paper", "lite": "Lite"}
    PLURAL = {"article": "Articles", "media": "Media", "paper": "Papers", "lite": "Lites"}
    ADD_ONE = {"article": "an article", "media": "a file", "paper": "a paper", "lite": "a lite"}
    $ = lambda id: document.getElementById(id)
    view = $("view")
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c])
    # ``` code blocks: ```lang{style lines|Title} ... ``` (style = terminal mac dark paper blueprint neon ember gel diff)
    CODE_STYLES = ["terminal", "mac", "dark", "paper", "blueprint", "neon", "ember", "gel", "diff"]
    def codeFence(info, body):
        m = regex("^\\s*([A-Za-z0-9_+#.-]*)\\s*(?:\\{([^{}]*)\\})?\\s*$", "").exec(info or "")
        raw = body.join("\n")
        if (not m) or ((not m[1]) and (not m[2])):
            return ("<pre><code>" + esc(raw)) + "</code></pre>"
        parts = (m[2] or "").split("|")
        words = parts[0].split(regex("\\s+", "")).filter(Boolean)
        style = words.filter(lambda w: CODE_STYLES.indexOf(w) != (-1))[0] or ""
        lines = words.indexOf("lines") != (-1)
        title = parts.slice(1).join("|").trim()
        diff = style == "diff"
        rows = body.map(lambda l: ((("<span class=\"kd-ln" + ((" kd-ln-add" if regex("^\\+", "").test(l) else (" kd-ln-del" if regex("^-", "").test(l) else "")) if diff else "")) + "\">") + esc(l)) + "</span>").join("\n")
        return ((((((((("<pre class=\"kd-cb" + ((" kd-cb-" + style) if style else "")) + (" kd-cb-lines" if lines else "")) + "\" data-kd-info=\"") + esc(info.trim())) + "\"") + (((" data-title=\"" + esc(title)) + "\"") if title else "")) + (((" data-lang=\"" + esc(m[1])) + "\"") if m[1] else "")) + "><code>") + rows) + "</code></pre>"
    @arrow
    def _cbs7ci_2():
        d = new Date()
        return (((d.getFullYear() + "-") + String(d.getMonth() + 1).padStart(2, "0")) + "-") + String(d.getDate()).padStart(2, "0")
    today = _cbs7ci_2
    # ---------- Data: the shared index + entries kept on this device ----------
    shared = []
    local_ = []
    byId = new Map()
    backlinks = new Map()
    loadError = None
    LOCAL_KEY = "opendb_local_v1"
    def loadLocal():
        try:
            const v = JSON.parse(localStorage.getItem(LOCAL_KEY) or "[]")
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
        byId = new Map()
        shared.forEach(lambda e: byId.set(e.id, e))
        local_.forEach(lambda e: byId.set(e.id, Object.assign({}, e, {"local": True})))
        backlinks = new Map()
        @arrow
        def _cbs7ci_3(e):
            @arrow
            def _cbs7ci_4(to):
                if to == e.id:
                    return
                if not backlinks.has(to):
                    backlinks.set(to, new Set())
                backlinks.get(to).add(e.id)
            linksIn(e).forEach(_cbs7ci_4)
        byId.forEach(_cbs7ci_3)
    def all():
        return Array.from(byId.values())
    def linksIn(e):
        out = new Set()
        text = ((liteSplit(e.body).desc if (e.type == "lite") else (e.body or "")) + "\n") + (e.abstract or "")
        let m
        re = regex("\\[\\[([a-z0-9-]+)(?:\\|[^\\]]*)?\\]\\]|\\]\\(media:([a-z0-9-]+)\\)", "g")
        js(r"""while ((m = re.exec(text))) out.add(m[1] || m[2]);""")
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
        m = String((e and e.mime) or "")
        f = String((e and e.file) or "")
        if regex("^audio\\/", "").test(m) or regex("\\.(mp3|ogg|oga|wav)$", "i").test(f):
            return "audio"
        if regex("^video\\/", "").test(m) or regex("\\.(mp4|m4v|mov|mkv)$", "i").test(f):
            return "video"
        return "image"
    @arrow
    def _cbs7ci_5(sec):
        sec = Math.round(Number(sec) or 0)
        return (Math.floor(sec / 60) + ":") + String(sec % 60).padStart(2, "0")
    clock = _cbs7ci_5
    # The right player for a media entry: a picture, an audio player or a video player
    def mediaTag(e, src, alt, lazy):
        k = mediaKind(e)
        if (k == "audio") or (k == "video"):
            return playerTag(k, e, src, alt)
        return ((((("<img src=\"" + esc(src)) + "\" alt=\"") + esc(alt)) + "\"") + (" loading=\"lazy\"" if lazy else "")) + ">"
    # OpenDB's own music and video player: play, seek, time, volume, speed, download (and fullscreen for videos)
    RP_ICON = {"play": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M8 5.5v13l11-6.5z\" fill=\"currentColor\"/></svg>", "pause": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><rect x=\"6.5\" y=\"5\" width=\"4\" height=\"14\" rx=\"1.2\" fill=\"currentColor\"/><rect x=\"13.5\" y=\"5\" width=\"4\" height=\"14\" rx=\"1.2\" fill=\"currentColor\"/></svg>", "vol": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9.5h3.5L12 5.5v13l-4.5-4H4z\" fill=\"currentColor\"/><path d=\"M15.5 9a4.5 4.5 0 0 1 0 6M18 6.5a8 8 0 0 1 0 11\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"/></svg>", "mute": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9.5h3.5L12 5.5v13l-4.5-4H4z\" fill=\"currentColor\"/><path d=\"M16 9.5l5 5M21 9.5l-5 5\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.8\" stroke-linecap=\"round\"/></svg>", "dl": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M12 4v11m0 0l-4.5-4.5M12 15l4.5-4.5M5 19.5h14\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>", "full": "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"}
    def playerTag(kind, e, src, alt):
        # the entry's own name, or (for a file linked from elsewhere) the file's name
        fromUrl = decodeURIComponent(String(src).split(regex("[?#]", ""))[0].split("/").pop() or "") if regex("^https?:", "").test(src) else ""
        name = (e.id + extOf(e)) if e.id else (fromUrl or ("media" + extOf(e)))
        media = (((("<video class=\"rp-media\" playsinline preload=\"metadata\" src=\"" + esc(src)) + "\" aria-label=\"") + esc(alt)) + "\"></video>") if (kind == "video") else (((("<audio class=\"rp-media\" preload=\"metadata\" src=\"" + esc(src)) + "\" aria-label=\"") + esc(alt)) + "\"></audio>")
        return ((((((((((((((((((((((((((((("<div class=\"rp rp-" + kind) + "\" data-rp>") + media) + "<div class=\"rp-bar\">") + "<button type=\"button\" class=\"rp-play\" aria-label=\"Play\" title=\"Play (Space)\">") + RP_ICON.play) + "</button>") + "<span class=\"rp-time\">0:00</span>") + "<input type=\"range\" class=\"rp-seek\" min=\"0\" max=\"1000\" step=\"1\" value=\"0\" aria-label=\"Seek\">") + "<span class=\"rp-dur\">") + (clock(e.duration) if e.duration else "0:00")) + "</span>") + "<button type=\"button\" class=\"rp-mute\" aria-label=\"Mute\" title=\"Mute\">") + RP_ICON.vol) + "</button>") + "<input type=\"range\" class=\"rp-vol\" min=\"0\" max=\"1\" step=\"0.05\" value=\"1\" aria-label=\"Volume\">") + "<button type=\"button\" class=\"rp-speed\" aria-label=\"Playback speed\" title=\"Playback speed\">1×</button>") + ((("<button type=\"button\" class=\"rp-full\" aria-label=\"Fullscreen\" title=\"Fullscreen\">" + RP_ICON.full) + "</button>") if (kind == "video") else "")) + "<a class=\"rp-dl\" href=\"") + esc(src)) + "\" download=\"") + esc(name)) + "\" aria-label=\"Download ") + esc(name)) + "\" title=\"Download ") + esc(name)) + "\">") + RP_ICON.dl) + "<span>Download</span></a>") + "</div></div>"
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
            return ((("<span class=\"" + cls) + " audio-thumb\" aria-hidden=\"true\">🎵") + ((("<small>" + clock(e.duration)) + "</small>") if e.duration else "")) + "</span>"
        if k == "video":
            return ((((("<span class=\"" + cls) + " video-thumb\"><video muted preload=\"metadata\" src=\"") + esc(mediaSrc(e))) + "#t=0.5\" aria-hidden=\"true\"></video><span class=\"play\">▶</span>") + ((("<small>" + clock(e.duration)) + "</small>") if e.duration else "")) + "</span>"
        return ((((("<img class=\"" + cls) + "\" src=\"") + esc(mediaSrc(e))) + "\" alt=\"") + esc("" if (cls == "thumb") else e.title)) + "\" loading=\"lazy\">"
    # ---------- Lites: code and files to share, like Gists! ----------
    # A lite is an entry whose body is a Keydown description followed by its files, each one fenced like this
    # (the fence is always longer than any run of ~ that starts a line inside the file):
    #   ~~~ file: hello.js
    #   console.log('Hi!');
    #   ~~~
    LITE_RE = regex("^(~{3,})[ \\t]*file:[ \\t]*([^\\n]+?)[ \\t]*\\n([\\s\\S]*?)\\n\\1[ \\t]*$", "gm")
    def liteSplit(body):
        files = []
        @arrow
        def _cbs7ci_6(_, f, name, code):
            files.push({"name": name.trim(), "code": code})
            return ""
        desc = String(body or "").replace(regex("\\r", "g"), "").replace(LITE_RE, _cbs7ci_6).trim()
        return {"desc": desc, "files": files}
    def liteJoin(desc, files):
        @arrow
        def _cbs7ci_7(f):
            code = String(f.code or "").replace(regex("\\r", "g"), "").replace(regex("\\n+$", ""), "")
            runs = (code.match(regex("^~+", "gm")) or []).map(lambda x: x.length + 1)
            fence = "~".repeat(Math.max(3, *runs))
            return (((((fence + " file: ") + String(f.name).trim()) + "\n") + code) + "\n") + fence
        return [String(desc or "").trim()].concat((files or []).map(_cbs7ci_7)).filter(Boolean).join("\n\n")
    liteExt = lambda name: ((regex("\\.([a-z0-9]+)$", "i").exec(name or "") or [])[1] or "").toLowerCase()
    LITE_LANGS = {"js": "JavaScript", "mjs": "JavaScript", "cjs": "JavaScript", "jsx": "JavaScript", "ts": "TypeScript", "tsx": "TypeScript", "py": "Python", "jl": "Julia", "html": "HTML", "htm": "HTML", "css": "CSS", "json": "JSON", "kd": "Keydown", "kn": "Keydown", "md": "Markdown", "gdshader": "Godot Shader", "gd": "GDScript", "glsl": "GLSL", "frag": "GLSL", "vert": "GLSL", "rs": "Rust", "go": "Go", "c": "C", "h": "C", "cpp": "C++", "cs": "C#", "java": "Java", "kt": "Kotlin", "swift": "Swift", "rb": "Ruby", "lua": "Lua", "php": "PHP", "sh": "Shell", "bash": "Shell", "zsh": "Shell", "sql": "SQL", "svelte": "Svelte", "vue": "Vue", "elm": "Elm", "toml": "TOML", "yaml": "YAML", "yml": "YAML", "xml": "XML", "svg": "SVG", "zr": "Zonerider scene", "kv": "Inkpath drawing", "csv": "CSV", "txt": "Text", "bl": "BitLang", "r": "R", "pas": "Pascal"}
    liteLang = lambda name: LITE_LANGS[liteExt(name)] or (liteExt(name).toUpperCase() if liteExt(name) else "Text")
    # A small highlighter for any language: comments, strings, numbers, keywords and (in markup) tags
    LITE_KW = new Set((("and as async await bool break case catch class const continue def default defer del do elif else elseif end enum export extends false final finally float fn for from func function " + "global if impl import in int interface is lambda let local match mut new nil none None not null or package pass pub raise return self shader_type render_mode static struct super switch then this ") + "throw true True False try type uniform use var varying vec2 vec3 vec4 mat4 sampler2D void where while with yield").split(" "))
    def liteHighlight(code, name):
        ext = liteExt(name)
        if regex("^(txt|md|kd|kn|csv)$", "").test(ext) or (not ext):
            return esc(code)
        hash = regex("^(py|sh|bash|zsh|rb|jl|yaml|yml|toml|r|pl|conf|ini|gd)$", "").test(ext)
        markup = regex("^(html|htm|xml|svg|svelte|vue)$", "").test(ext)
        comments = ["<!--[\\s\\S]*?-->" if markup else "", "#[^\\n]*" if hash else "/\\*[\\s\\S]*?\\*/|//[^\\n]*", "--[^\\n]*" if regex("^(sql|lua|elm)$", "").test(ext) else ""].filter(Boolean).join("|")
        re = new RegExp([("(" + comments) + ")", "(\"(?:\\\\.|[^\"\\\\\\n])*\"|'(?:\\\\.|[^'\\\\\\n])*'|`(?:\\\\.|[^`\\\\])*`)", ("(" + ("</?[A-Za-z][\\w:-]*|/?>" if markup else "(?!)")) + ")", "(\\b(?:0x[0-9a-fA-F]+|\\d+(?:\\.\\d+)?(?:[eE][+-]?\\d+)?)\\b)", "([A-Za-z_$][\\w$]*)"].join("|"), "g")
        out = ""
        last = 0
        let m
        js(r"""while ((m = re.exec(code))) {
            if (!m[0]) { re.lastIndex++; continue; }
            out += esc(code.slice(last, m.index));
            const t = esc(m[0]);
            if (m[1]) out += '<span class="lt-c">' + t + '</span>';
            else if (m[2]) out += '<span class="lt-s">' + t + '</span>';
            else if (m[3]) out += '<span class="lt-t">' + t + '</span>';
            else if (m[4]) out += '<span class="lt-n">' + t + '</span>';
            else if (m[5] && LITE_KW.has(m[5])) out += '<span class="lt-k">' + t + '</span>';
            else out += t;
            last = re.lastIndex;
        }""")
        return out + esc(code.slice(last))
    @arrow
    def _cbs7ci_8(code):
        b = new Blob([code]).size
        return ((b / 1024).toFixed(1) + " KB") if (b > 1024) else (b + " bytes")
    liteSize = _cbs7ci_8
    LITE_ICON = "<svg viewBox=\"0 0 24 24\" aria-hidden=\"true\"><path d=\"M6 3.5h8l4.5 4.5v12.5H6z\" fill=\"#fff\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linejoin=\"round\"/><path d=\"M14 3.5V8h4.5M9.5 13l-2 2 2 2M14.5 13l2 2-2 2\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/></svg>"
    def liteFilesHtml(files, editable):
        if not files.length:
            return "<div class=\"empty\">No files yet!</div>"
        @arrow
        def _cbs7ci_9(f, i):
            n = f.code.split("\n").length
            return (((((((((((((((((("<section class=\"lite-file\" id=\"lite-file-" + i) + "\"><header class=\"lite-head\"><span class=\"lite-name\">") + LITE_ICON) + esc(f.name)) + "</span><span class=\"lite-lang\">") + esc(liteLang(f.name))) + "</span><span class=\"lite-size\">") + n) + " line") + ("" if (n == 1) else "s")) + " · ") + liteSize(f.code)) + "</span>") + ("" if editable else (((((("<span class=\"lite-btns\"><button type=\"button\" class=\"gel small plain\" data-lite=\"copy\" data-i=\"" + i) + "\">Copy</button><button type=\"button\" class=\"gel small plain\" data-lite=\"raw\" data-i=\"") + i) + "\">Raw</button><button type=\"button\" class=\"gel small plain\" data-lite=\"dl\" data-i=\"") + i) + "\">Download</button></span>"))) + "</header><div class=\"lite-code\"><pre class=\"lite-nums\" aria-hidden=\"true\">") + Array.from({"length": n}, lambda _, k: k + 1).join("\n")) + "</pre><pre class=\"lite-src\"><code>") + liteHighlight(f.code, f.name)) + "</code></pre></div></section>"
        return ("<div class=\"lite-files\">" + files.map(_cbs7ci_9).join("")) + "</div>"
    # A .zip of every file (stored as they are: small code files gain little from squeezing)
    @arrow
    def _cbs7ci_10():
        t = new Uint32Array(256)
        cfor let n = 0; n < 256; n += 1:
            let c = n
            cfor let k = 0; k < 8; k += 1:
                js(r"""c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;""")
            js(r"""t[n] = c >>> 0;""")
        return t
    CRC_T = _cbs7ci_10()
    def crc32(b):
        c = 0xffffffff
        cfor let i = 0; i < b.length; i += 1:
            js(r"""c = CRC_T[(c ^ b[i]) & 0xff] ^ (c >>> 8);""")
        js(r"""return (c ^ 0xffffffff) >>> 0;""")
    def zipFiles(files):
        enc = new TextEncoder()
        parts = []
        dir = []
        js(r"""const put = (dv, list) => list.forEach(([o, v, w]) => (w === 4 ? dv.setUint32(o, v >>> 0, true) : dv.setUint16(o, v, true)));""")
        declare put
        off = 0
        dirSize = 0
        @arrow
        def _cbs7ci_11(f):
            name = enc.encode(f.name)
            data = enc.encode(f.code)
            crc = crc32(data)
            head = new DataView(new ArrayBuffer(30))
            put(head, [[0, 0x04034b50, 4], [4, 20, 2], [6, 0x0800, 2], [8, 0, 2], [10, 0, 2], [12, 0x21, 2], [14, crc, 4], [18, data.length, 4], [22, data.length, 4], [26, name.length, 2], [28, 0, 2]])
            cen = new DataView(new ArrayBuffer(46))
            put(cen, [[0, 0x02014b50, 4], [4, 20, 2], [6, 20, 2], [8, 0x0800, 2], [10, 0, 2], [12, 0, 2], [14, 0x21, 2], [16, crc, 4], [20, data.length, 4], [24, data.length, 4], [28, name.length, 2], [30, 0, 2], [32, 0, 2], [34, 0, 2], [36, 0, 2], [38, 0, 4], [42, off, 4]])
            parts.push(head.buffer, name, data)
            dir.push(cen.buffer, name)
            off += (30 + name.length) + data.length
            dirSize += 46 + name.length
        files.forEach(_cbs7ci_11)
        end = new DataView(new ArrayBuffer(22))
        put(end, [[0, 0x06054b50, 4], [8, files.length, 2], [10, files.length, 2], [12, dirSize, 4], [16, off, 4]])
        return new Blob(parts.concat(dir, [end.buffer]), {"type": "application/zip"})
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
        @arrow
        def _cbs7ci_12(b):
            @arrow
            def _cbs7ci_13():
                f = files[+b.dataset.i]
                if not f:
                    return
                if b.dataset.lite == "copy":
                    copy(f.code)
                elif b.dataset.lite == "dl":
                    download(f.name, f.code, "text/plain")
                else:
                    window.open(URL.createObjectURL(new Blob([f.code], {"type": "text/plain;charset=utf-8"})), "_blank", "noopener")
            b.onclick = _cbs7ci_13
        root.querySelectorAll("[data-lite]").forEach(_cbs7ci_12)
    # ---------- Keydown (the Radii Office formatting language) + LaTeX + OpenDB links ----------
    # LaTeX: $inline$ and $$display$$ math, drawn by KaTeX (or shown as source until it loads)
    def tex(src, display):
        if window.katex:
            try:
                return window.katex.renderToString(src, {"displayMode": display, "throwOnError": False, "output": "htmlAndMathml"})
            except Exception as e:
                # fall through to the source
                pass
        return ("<code class=\"tex-raw\">" + esc((("$$" + src) + "$$") if display else (("$" + src) + "$"))) + "</code>"
    # One line of Keydown: OpenDB's extras are set aside first, so Keydown never touches them
    def inline(text, notes):
        store = []
        @arrow
        def _cbs7ci_14(html):
            store.push(html)
            return ("\u0001" + (store.length - 1)) + "\u0001"
        stash = _cbs7ci_14
        s = String(text)
        s = s.replace(regex("`([^`\\n]+)`(?:\\{(terminal|dark|paper|blueprint|neon|ember|gel|key)\\})?", "g"), lambda _, t, st: stash(((("<code class=\"kd-cb" + ((" kd-ic kd-ic-" + st) if st else "")) + "\">") + esc(t)) + "</code>"))
        # {{templates}} and {{live values}} first, so a "$" inside them is never read as math
        s = s.replace(regex("\\{\\{([^{}]+)\\}\\}", "g"), lambda _, raw: stash(tplInline(raw)))
        s = s.replace(regex("\\\\\\$", "g"), lambda: stash("$"))
        s = s.replace(regex("\\$\\$([\\s\\S]+?)\\$\\$", "g"), lambda _, t: stash(tex(t.trim(), True)))
        s = s.replace(regex("(^|[^\\w$])\\$(?=\\S)([^$\\n]*?\\S)\\$(?![\\w$])", "g"), lambda _, pre, t: pre + stash(tex(t, False)))
        @arrow
        def _cbs7ci_15(_, id, label):
            e = byId.get(id)
            const text = esc(label or (e.title if e else id))
            return stash((((("<a href=\"#/e/" + id) + "\">") + text) + "</a>") if e else (((("<a class=\"missing\" href=\"#/new/article?id=" + id) + "\" title=\"No entry yet: write it!\">") + text) + "</a>"))
        s = s.replace(regex("\\[\\[([a-z0-9-]+)(?:\\|([^\\]]+))?\\]\\]", "g"), _cbs7ci_15)
        s = s.replace(regex("\\[([^\\]]+)\\]\\(((?:https?:\\/\\/|mailto:|#)[^)\\s]+)\\)", "g"), lambda _, t, u: stash(((((("<a href=\"" + esc(u)) + "\"") + ("" if (u[0] == "#") else " target=\"_blank\" rel=\"noopener noreferrer\"")) + ">") + esc(t)) + "</a>"))
        s = s.replace(regex("(^|[\\s(])(https?:\\/\\/[^\\s<)\\u0001]+)", "g"), lambda _, pre, u: pre + stash(((("<a href=\"" + esc(u)) + "\" target=\"_blank\" rel=\"noopener noreferrer\">") + esc(u)) + "</a>"))
        @arrow
        def _cbs7ci_16(_, n):
            if not notes.order.includes(n):
                notes.order.push(n)
            k = notes.order.indexOf(n) + 1
            return stash(((((("<sup id=\"ref-" + esc(n)) + "\"><a href=\"#fn-") + esc(n)) + "\" data-scroll>[") + k) + "]</a></sup>")
        s = s.replace(regex("\\[\\^([\\w-]+)\\]", "g"), _cbs7ci_16)
        # Writeout's toolbar formatting as Keydown: [words]{color=#dc2626 bg=#fde047 font="Georgia" size=24px weight=600}
        if window.kdDoc and kdDoc.styleCss:
            cfor let again = 0, before; again < 8; again += 1:
                # styled words can hold styled words, so repeat (innermost first)
                before = s
                @arrow
                def _cbs7ci_17(m, body, attrs):
                    css = kdDoc.styleCss(attrs)
                    return stash(((("<span style=\"" + css) + "\">") + inline(body, notes)) + "</span>") if css else m
                s = s.replace(regex("\\[([^[\\]\\n]+)\\]\\{((?:\\s*(?:color|bg|font|size|weight)=(?:\"[^\"\\n]*\"|[^\\s}\"]+))+\\s*)\\}", "g"), _cbs7ci_17)
                if s == before:
                    break
        html = window.kdRender(s) if ((typeof(window.kdRender)) == "function") else esc(s)
        return html.replace(regex("\\u0001(\\d+)\\u0001", "g"), lambda _, i: store[+i])
    # "> " lines: a quote (a last "— Name" line says who said it), or a callout box when the first line is [!NOTE], [!TIP],
    # [!IMPORTANT], [!WARNING], [!CAUTION] or OpenDB's own [!FACT] ("Did you know?")
    # (an icon written as a name, like 'info', is a glossy picture from icons/)
    CALLOUTS = {"NOTE": ["info", "Note"], "TIP": ["tip", "Tip"], "IMPORTANT": ["❗", "Important"], "WARNING": ["⚠️", "Warning"], "CAUTION": ["🛑", "Caution"], "FACT": ["✨", "Did you know?"]}
    def quoteBlock(body, notes):
        m = regex("^\\[!([A-Za-z]+)\\]\\s*(.*)$", "").exec(body[0] or "")
        kind = m[1].toUpperCase() if (m and CALLOUTS[m[1].toUpperCase()]) else None
        if not kind:
            let by = ""
            if (body.length > 1) and regex("^(—|--)\\s*\\S", "").test(body[body.length - 1]):
                by = body.pop().replace(regex("^(—|--)\\s*", ""), "")
            const text = body.filter(lambda l: l.trim() != "")
            return (("<blockquote class=\"odb-quote\">" + text.map(lambda l: inline(l, notes)).join("<br>")) + ((("<cite>— " + inline(by, notes)) + "</cite>") if by else "")) + "</blockquote>"
        const text = [m[2]].concat(body.slice(1)).filter(lambda l: l.trim() != "")
        return ((((((("<div class=\"odb-callout odb-callout-" + kind.toLowerCase()) + "\" role=\"note\"><div class=\"odb-callout-title\">") + (tplIcon(CALLOUTS[kind][0], "odb-callout-icon") if regex("^[a-z]+$", "").test(CALLOUTS[kind][0]) else (("<span aria-hidden=\"true\">" + CALLOUTS[kind][0]) + "</span>"))) + " ") + CALLOUTS[kind][1]) + "</div>") + ((("<div class=\"odb-callout-body\">" + text.map(lambda l: inline(l, notes)).join("<br>")) + "</div>") if text.length else "")) + "</div>"
    def renderKd(src, entry):
        return renderKdHtml(src, entry)
    def renderKdHtml(src, entry):
        tplCtx = entry or None
        lines = String(src or "").replace(regex("\\r", "g"), "").split("\n")
        notes = {"order": [], "defs": {}}
        out = []
        para = []
        @arrow
        def _cbs7ci_18():
            if para.length:
                out.push(("<p>" + para.map(lambda l: inline(l, notes)).join("<br>")) + "</p>")
                para.length = 0
        flush = _cbs7ci_18
        cfor let i = 0; i < lines.length; i += 1:
            let t = lines[i].trim()
            let m
            # ;;pk{ Poolside Keydown } over one or several lines is read as ONE block (Keydown Next draws it live afterwards)
            if ((t.startsWith(";;pk{") and window.PK) and window.kdDoc) and kdDoc.textToHtml:
                let acc = ""
                let end = -1
                let j = i
                cfor ; (j < lines.length) and ((j - i) < 150); j += 1:
                    acc += ("\n" if (j > i) else "") + (lines[j].replace(regex("^\\s+", ""), "") if (j == i) else lines[j])
                    let depth = 0
                    cfor let k = 4; k < acc.length; k += 1:
                        const c = acc[k]
                        if c == "{":
                            depth += 1
                        elif c == "}":
                            depth -= 1
                            if not depth:
                                end = k
                                break
                    if end >= 0:
                        break
                if (end >= 0) and (not acc.slice(end + 1).trim()):
                    flush()
                    const srcText = acc.slice(0, end + 1)
                    const inner = srcText.slice(srcText.indexOf("{") + 1, srcText.lastIndexOf("}")).replace(regex("^\\n", ""), "").replace(regex("\\n$", ""), "")
                    let body
                    try:
                        body = kdDoc.textToHtml(window.PK.toKD(inner), {"notes": {}})
                    except Exception as e:
                        body = esc(srcText)
                    if body.indexOf("us-chip") != (-1):
                        try:
                            if (typeof(kdEnsureUniqueStyles)) == "function":
                                kdEnsureUniqueStyles()
                        except Exception as e:
                            pass
                    # (Poolside styles from Poolside Style Lookup need the Unique Styles sheet)
                    out.push(((("<div class=\"kdx kdx-block kdx-pk kd-pk\" contenteditable=\"false\" data-kd-src=\"" + esc(srcText)) + "\">") + body) + "</div>")
                    i = j
                    continue
            if regex("^```", "").test(t):
                flush()
                const body = []
                cfor i += 1; (i < lines.length) and (not regex("^```", "").test(lines[i].trim())); i += 1:
                    body.push(lines[i])
                out.push(codeFence(t.slice(3), body))
                continue
            if not t:
                flush()
                continue
            # @@table=[a1h:'Name',b1:'Score',a2:'Ann'...]{style}: a table, cell by cell (drawn by keydown-doc.js)
            if (t.startsWith("@@table=[") and window.kdDoc) and kdDoc.atTableHtml:
                const h = kdDoc.atTableHtml(t)
                if h:
                    flush()
                    try:
                        if window.RadiiTable:
                            window.RadiiTable.injectCss()
                    except Exception as e:
                        pass
                    out.push(("<div class=\"odb-table\">" + h) + "</div>")
                    continue
            # {align=center} at the start of a line (Writeout's align buttons, saved as Keydown)
            js(r"""if ((m = /^\{align=(left|center|right|justify)\}\s*(.*)$/.exec(t))) { flush(); out.push('<p style="text-align: ' + m[1] + '">' + inline(m[2], notes) + '</p>'); continue; }""")
            # styled quotes: !> ?> >> %> *> +> -> => ~> $> #> ^> @> &>
            const subs = regex("^-#\\s+(\\S.*)$", "").exec(t)
            if subs:
                flush()
                out.push(("<div class=\"kd-subtext\">" + inline(subs[1], notes)) + "</div>")
                continue
            const bqs = regex("^(!>|\\?>|>>|%>|\\*>|\\+>|->|=>|~>|\\$>|#>|\\^>|@>|&>)\\s+(\\S.*)$", "").exec(t)
            if bqs:
                flush()
                out.push(((("<blockquote class=\"blockquote-list kd-bq kd-bq-" + {"!>": "neon", "?>": "glass", ">>": "pull", "%>": "gradient", "*>": "marker", "+>": "green", "->": "red", "=>": "dashed", "~>": "whisper", "$>": "paper", "#>": "terminal", "^>": "ribbon", "@>": "bubble", "&>": "card"}[bqs[1]]) + "\">") + inline(bqs[2], notes)) + "</blockquote>")
                continue
            if regex("^>", "").test(t):
                flush()
                const body = []
                cfor ; (i < lines.length) and regex("^>", "").test(lines[i].trim()); i += 1:
                    body.push(lines[i].trim().replace(regex("^>\\s?", ""), ""))
                i -= 1
                out.push(quoteBlock(body, notes))
                continue
            # a line indented with tabs (Writeout and Bitbook's Indent saves it that way) stays indented
            const tabs = (regex("^\\t+", "").exec(lines[i]) or [""])[0].length
            if tabs and (not regex("^(#{1,4}|[*+\\-.~=])\\s", "").test(t)):
                flush()
                out.push(((("<p class=\"odb-indent\" style=\"margin-left: " + (Math.min(8, tabs) * 2.5)) + "rem\">") + inline(t, notes)) + "</p>")
                continue
            # a template alone on its line: a notice box, a hatnote or the stub note
            js(r"""if ((m = /^\{\{([^{}]+)\}\}$/.exec(t)) && findTpl(m[1]) && findTpl(m[1]).kind !== 'inline') { flush(); out.push(tplBlock(m[1])); continue; }""")
            # Line shortcuts: "# " "## " "### " headings, "#### " the mega header, "* " a bullet!
            # (the text inside is drawn like any other line, so **bold**, links and math work in it too)
            const ls = regex("^(#{1,4}|[*+\\-.~=])\\s+(\\S.*)$", "").exec(t)
            if ls:
                flush()
                const cls = ("bulleted-list" + ({"-": " kd-bl-dash", "+": " kd-bl-plus", ".": " kd-bl-ring", "~": " kd-bl-diamond", "=": " kd-bl-arrow"}[ls[1]] or "")) if (ls[1].charAt(0) != "#") else ["header-1", "header-2", "header-3", "mega-header"][ls[1].length - 1]
                const anchor = "" if (ls[1].charAt(0) != "#") else ((" id=\"s-" + ls[2].toLowerCase().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-|-$", "g"), "")) + "\"")
                out.push(((((("<div class=\"kd-line\"" + anchor) + "><span class=\"") + cls) + "\">") + inline(ls[2], notes)) + "</span></div>")
                continue
            js(r"""if ((m = /^\[\^([\w-]+)\]:\s*(.*)$/.exec(t))) { flush(); notes.defs[m[1]] = m[2]; continue; }""")
            js(r"""if ((m = /^!\[([^\]]*)\]\(([^)\s]+)\)$/.exec(t))) {
                flush();
                const alt = m[1], target = m[2];
                let src = null, link = null, ent = { file: target };
                if (target.startsWith('media:')) { const e = byId.get(target.slice(6)); if (e && e.type === 'media') { src = mediaSrc(e); link = '#/e/' + e.id; ent = e; } }
                else if (/^https:\/\//.test(target)) src = target;
                // pictures link to their page; players stay clickable, so the caption links instead
                const still = mediaKind(ent) === 'image';
                const cap = alt ? inline(alt, notes) : '';
                out.push(src ? '<figure>' + (link && still ? '<a href="' + link + '">' : '') + mediaTag(ent, src, alt, true) + (link && still ? '</a>' : '') +
                    (cap || (link && !still) ? '<figcaption>' + (link && !still ? '<a href="' + link + '">' + (cap || 'About this file') + '</a>' : cap) + '</figcaption>' : '') + '</figure>' : '<p class="muted">[missing media: ' + esc(target) + ']</p>');
                continue;
            }""")
            if regex("^\\$\\$[\\s\\S]*\\$\\$$", "").test(t):
                flush()
                out.push(("<div class=\"tex-block\">" + inline(t, notes)) + "</div>")
                continue
            # whole-line Keydown pieces stand on their own: ::blocks, headings and list items
            const hm = regex("^~(MH|H1|H2|H3)~(.*)~\\1~$", "").exec(t)
            if (regex("^::[a-z]+(\\{[^}]*\\})?$", "").test(t) or hm) or regex("^~(BUL|BQ)~.*~\\1~$", "").test(t):
                flush()
                const anchor = ((" id=\"s-" + hm[2].toLowerCase().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-|-$", "g"), "")) + "\"") if hm else ""
                out.push(((("<div class=\"kd-line\"" + anchor) + ">") + inline(t, notes)) + "</div>")
                continue
            para.push(t)
        flush()
        # footnotes become a numbered list where they were cited from
        used = notes.order.filter(lambda n: notes.defs[n] != undefined)
        if used.length:
            out.push(("<ol class=\"refs\">" + used.map(lambda n: ((((("<li id=\"fn-" + esc(n)) + "\">") + inline(notes.defs[n], {"order": []})) + " <a href=\"#ref-") + esc(n)) + "\" data-scroll title=\"Back to the text\">↩</a></li>").join("")) + "</ol>")
        return out.join("")
    # The editor's Keydown guide starts with OpenDB's own extras: quotes, callout boxes and indents, each with a live preview
    def EXTRAS_GUIDE():
        rows = [["> A quote\n> — Who said it", "A quote"], ["> [!NOTE] Something worth knowing", "Note"], ["> [!TIP] A helpful hint", "Tip"], ["> [!IMPORTANT] Do not miss this", "Important"], ["> [!WARNING] Be careful here", "Warning"], ["> [!CAUTION] This can go wrong", "Caution"], ["> [!FACT] A fun fact", "Did you know?"], ["\tA line indented with a tab", "Indented line"]]
        return ((("<div class=\"kd-guide-group\"><div class=\"kd-guide-title\">OpenDB extras: quotes, callout boxes and indents (" + rows.length) + ")</div>") + rows.map(lambda r: ((("<div class=\"kd-guide-row\"><code>" + esc(r[0]).replace(regex("\\n", "g"), "<br>").replace(regex("\\t", "g"), "⇥ ")) + "</code><span>") + renderKd(r[0])) + "</span></div>").join("")) + "<div class=\"kd-guide-row\"><span>Several \"&gt; \" lines in a row make one box; \"&gt; [!FACT]\" is OpenDB's own!</span></div></div>"
    # The Highlight button's styles, straight from Keydown's own lists (so new styles show up by themselves)
    HL_COLOR_NAMES = {"R": "Red", "O": "Orange", "GL": "Gold", "Y": "Yellow", "L": "Lime", "G": "Green", "TU": "Turquoise", "T": "Teal", "C": "Cyan", "B": "Blue", "PR": "Purple", "PK": "Pink", "W": "White", "FG": "Fog", "SL": "Slate", "BK": "Black"}
    @arrow
    def _cbs7ci_19(d):
        m = regex("([A-Z]{1,2})[#%^+:;]$", "").exec(d.o)
        return (m and HL_COLOR_NAMES[m[1]]) or d.o
    hlColor = _cbs7ci_19
    hlPreview = lambda d: window.kdRender((d.o + hlColor(d)) + d.c) if ((typeof(window.kdRender)) == "function") else esc((d.o + hlColor(d)) + d.c)
    SERIES_NAMES = ["Bevels", "Stripes", "Halos", "Dots", "Shelves", "Corners", "Rings", "Frames", "Bands", "Stitches", "Pebbles", "Rulers", "Waves", "Checks", "Bookends", "Sparkles", "Grids", "Insets", "Glows", "Beads"]
    def hlGroups():
        # global KD_HL, KD_CORE
        hl = KD_HL if ((typeof(KD_HL)) != "undefined") else []
        core = KD_CORE if ((typeof(KD_CORE)) != "undefined") else []
        ends = lambda c: hl.filter(lambda d: d.c == c)
        cls = lambda re: core.filter(lambda d: re.test(d.cls or "") and (d.o != "!#A#"))
        js(r"""const cats = (list) => list.map(([name, items]) => ({ name, items })).filter((c) => c.items.length);""")
        declare cats
        return [{"name": "Annotate styles", "cats": cats([["Gel Highlights  #color#text##", ends("##")], ["Gel Underlines  #color#text#_", ends("#_")], ["Gel Strikes  #color#text#~", ends("#~")], ["Gel Boxes  #color#text#=", ends("#=")], ["Corner Brackets  #color#text#]", ends("#]")], ["Gel Selects  #color#text#-", ends("#-")], ["Color Inks  #color(text)", hl.filter(lambda d: regex("^#[A-Z]+\\($", "").test(d.o))]])}, {"name": "Annotate styles by name", "cats": cats([["#color.name(text)", KD_AN_GUIDE if ((typeof(KD_AN_GUIDE)) != "undefined") else []]])}, {"name": "Gel Orb cousins", "cats": cats([["Gel Beacons  =+color+=text=+color+=", cls(regex("^gel-beacon-chip ", ""))]])}, {"name": "Bubble Chip cousins", "cats": cats([["Bubble Chips  #color#text#", cls(regex("^gel-bubble-chip ", ""))], ["Gloss Pills  %color%text%", cls(regex("^gel-pill-chip ", ""))], ["Gel Flags  #%.color%.text%.", cls(regex("^gel-flag-chip ", ""))], ["Gel Tabs  #&.color&.text&.", cls(regex("^gel-tab-chip ", ""))], ["Gel Drops  #+color+text+", cls(regex("^gel-drop-chip ", ""))], ["Gel Splits  #:color:text:", cls(regex("^gel-split-chip ", ""))], ["Gel Lenses  #;color;text;", cls(regex("^gel-lens-chip ", ""))], ["Jelly Chips  #/color/text/", cls(regex("^jelly-chip ", ""))], ["Jelly Bean Chips  #/color=text=", cls(regex("^gel-jbean-chip ", ""))], ["Gummy Chips  #/color~text~", cls(regex("^gel-gummy-chip ", ""))], ["Layered Jelly Chips  #/color+text+", cls(regex("^gel-jlayer-chip ", ""))], ["Jelly Cube Chips  #/color^text^", cls(regex("^gel-jcube-chip ", ""))], ["Fruit Jelly Chips  #/color%text%", cls(regex("^gel-jfruit-chip ", ""))], ["Jelly Drop Chips  #/color!text!", cls(regex("^gel-jdrop-chip ", ""))], ["Swirl Jelly Chips  #/color?text?", cls(regex("^gel-jswirl-chip ", ""))], ["Jelly Tart Chips  #/color#text#", cls(regex("^gel-jtart-chip ", ""))], ["Wobble Ring Chips  #/color-text-", cls(regex("^gel-jwobble-chip ", ""))], ["Glitter Jelly Chips  #/color.text.", cls(regex("^gel-jglit-chip ", ""))], ["Star Jelly Chips  #/color*text*", cls(regex("^gel-jstar-chip ", ""))], ["Jelly Egg Chips  #/color@text@", cls(regex("^gel-jegg-chip ", ""))], ["Jelly Worm Chips  #/color&text&", cls(regex("^gel-jworm-chip ", ""))], ["Citrus Jelly Chips  #/color$text$", cls(regex("^gel-jcitrus-chip ", ""))], ["Stripe Jelly Chips  #/color|text|", cls(regex("^gel-jstripe-chip ", ""))], ["Heart Jelly Chips  #/color<text<", cls(regex("^gel-jheart-chip ", ""))], ["Jelly Capsule Chips  #/color>text>", cls(regex("^gel-jpill-chip ", ""))], ["Boba Jelly Chips  #/color_text_", cls(regex("^gel-jboba-chip ", ""))], ["Molded Jelly Chips  #/color[text[", cls(regex("^gel-jmold-chip ", ""))], ["Jelly Splat Chips  #/color]text]", cls(regex("^gel-jsplat-chip ", ""))], ["Frosted Jelly Chips  #/color{text{", cls(regex("^gel-jfrost-chip ", ""))], ["Ice Jelly Chips  #/color}text}", cls(regex("^gel-jice-chip ", ""))], ["Glow Jelly Chips  #/color(text(", cls(regex("^gel-jglow-chip ", ""))], ["Marbled Jelly Chips  #/color)text)", cls(regex("^gel-jmarble-chip ", ""))], ["Dusk Jelly Chips  #/color\"text\"", cls(regex("^gel-jdusk-chip ", ""))], ["Double Wobble Chips  #/color1text1", cls(regex("^gel-jdring-chip ", ""))], ["Dashed Wobble Chips  #/color2text2", cls(regex("^gel-jdash-chip ", ""))], ["Drippy Wobble Chips  #/color3text3", cls(regex("^gel-jdrip-chip ", ""))], ["Beaded Wobble Chips  #/color4text4", cls(regex("^gel-jbead-chip ", ""))], ["Gel Labels  #&color&text&", cls(regex("^gel-label-chip ", ""))], ["Gel Aqua  #@color@text@", cls(regex("^gel-aqua-chip ", ""))], ["Gel Glacier Chips  -#color#text#", cls(regex("^gel-glacier-chip ", ""))], ["Aero Prism Capsule Chips  %prism.N(text)", cls(regex("^prism-cap ", ""))], ["Aero Jelly Bubble Chips  %jelly.CODE(text)", cls(regex("^jelly-bub ", ""))], ["Milky Gel Lozenge Chips  %milk.COLOR(text)", cls(regex("^milk-gel ", ""))], ["Liquid Pool Chips  %floor.COLOR(text)", cls(regex("^gel-floor-chip ", ""))], ["Dual-Edge Glass Lens Chips  %edge.COLOR(text)", cls(regex("^gel-dual-chip ", ""))], ["Gel Bingo Chips  %bingo.COLOR(text)", cls(regex("^gel-bingo-chip ", ""))], ["Gel Game Chips  %game.COLOR(text)", cls(regex("^gel-game-chip ", ""))], ["Sea-Glass Pebble Chips  %sea.COLOR(text)", cls(regex("^sea-glass-chip ", ""))], ["Gel Cling Chips  %cling.COLOR(text)", cls(regex("^gel-cling-chip ", ""))], ["Gel Sweep Chips  #];color];text];", cls(regex("^gel-sweep-chip ", ""))], ["Gel Stripey Chips  #,;color,;text,;", cls(regex("^gel-stripey-chip ", ""))], ["Gel Dotty Chips  #_;color_;text_;", cls(regex("^gel-dotty-chip ", ""))], ["Gel Cushion Chips  #>;color>;text>;", cls(regex("^gel-cushion-chip ", ""))], ["Gel Aurora Chips  #-;color-;text-;", cls(regex("^gel-aurora-chip ", ""))], ["Gel Sorbet Chips  #?;color?;text?;", cls(regex("^gel-sorbet-chip ", ""))], ["Gel Marble Chips  #.;color.;text.;", cls(regex("^gel-marble-chip ", ""))], ["Gel Pop Chips  #(;color(;text(;", cls(regex("^gel-pop-chip ", ""))], ["Gel Keyline Chips  #/;color/;text/;", cls(regex("^gel-keyline-chip ", ""))], ["Gel Leaf Chips  #<;color<;text<;", cls(regex("^gel-leaf-chip ", ""))], ["Gel Sachet Chips  #@;color@;text@;", cls(regex("^gel-sachet-chip ", ""))], ["Gel Satin Chips  #:,color:,text:,", cls(regex("^gel-satin-chip ", ""))], ["Gel Mist Chips  #;,color;,text;,", cls(regex("^gel-gmist-chip ", ""))], ["Gel Lens Chips  #?,color?,text?,", cls(regex("^gel-glens-chip ", ""))], ["Gel Glass Chips  #|,color|,text|,", cls(regex("^gel-gglass-chip ", ""))], ["Gel Pearl Chips  #$,color$,text(,", cls(regex("^gel-gpearl-chip ", ""))], ["Gel Pool Chips  #/,color/,text/,", cls(regex("^gel-gpool-chip ", ""))], ["Gel Wave Chips  #_,color_,text_,", cls(regex("^gel-gwave-chip ", ""))], ["Gel Frost Chips  #<,color<,text<,", cls(regex("^gel-gfrost-chip ", ""))], ["Gel Halo Chips  #>,color>,text>,", cls(regex("^gel-halo-chip ", ""))], ["Gel Cell Chips  #-,color-,text-,", cls(regex("^gel-cell-chip ", ""))], ["Gel Flow Chips  #.,color.,text.,", cls(regex("^gel-flow-chip ", ""))], ["Gel Dewdrop Chips  #=,color=,text=,", cls(regex("^gel-gdew-chip ", ""))], ["Gel Air Chips  #~,color~,text~,", cls(regex("^gel-gair-chip ", ""))], ["Pearl Chips  #%,color%,text%,", cls(regex("^gel-pearl-chip ", ""))], ["Peppermint Chips  #&,color&,text&,", cls(regex("^gel-peppermint-chip ", ""))], ["Neon Chips  #^,color^,text^,", cls(regex("^gel-neon-chip ", ""))], ["Facet Chips  #+,color+,text+,", cls(regex("^gel-facet-chip ", ""))], ["Lumen Chips  #!,color!,text!,", cls(regex("^gel-lumen-chip ", ""))], ["Sunray Chips  #*,color*,text*,", cls(regex("^gel-sunray-chip ", ""))], ["Gleam Chips  #^;color^;text^;", cls(regex("^gel-gleam-chip ", ""))], ["Crescent Chips  #&;color&;text&;", cls(regex("^gel-crescent-chip ", ""))], ["Cabochon Chips  #%;color%;text%;", cls(regex("^gel-cabochon-chip ", ""))], ["Glassbar Chips  #+;color+;text+;", cls(regex("^gel-glassbar-chip ", ""))], ["Glimmer Chips  #!;color!;text!;", cls(regex("^gel-glimmer-chip ", ""))], ["Visor Chips  #:;color:;text:;", cls(regex("^gel-visor-chip ", ""))], ["Dewdrop Chips  #||color||text||", cls(regex("^gel-dewdrop-chip ", ""))], ["Chrome Chips  #==color==text==", cls(regex("^gel-chrome-chip ", ""))], ["Gem Chips  #<<color<<text<<", cls(regex("^gel-gem-chip ", ""))], ["Ember Chips  #>>color>>text>>", cls(regex("^gel-ember-chip ", ""))], ["Syrup Chips  #~~color~~text~~", cls(regex("^gel-syrup-chip ", ""))], ["Enamel Chips  #!!color!!text!!", cls(regex("^gel-enamel-chip ", ""))], ["Soda Chips  #::color::text::", cls(regex("^gel-soda-chip ", ""))], ["Ripple Chips  #^^color^^text^^", cls(regex("^gel-ripple-chip ", ""))], ["Peel Chips  #&&color&&text&&", cls(regex("^gel-peel-chip ", ""))], ["Opal Chips  #++color++text++", cls(regex("^gel-opal-chip ", ""))], ["Quilt Chips  #((color((text((", cls(regex("^gel-quilt-chip ", ""))], ["Polka Chips  #))color))text))", cls(regex("^gel-polka-chip ", ""))], ["Silk Chips  #%%color%%text%%", cls(regex("^gel-silk-chip ", ""))], ["Vignette Chips  #|;color|;text|;", cls(regex("^gel-vignette-chip ", ""))], ["Pane Chips  #=;color=;text=;", cls(regex("^gel-pane-chip ", ""))], ["Flare Chips  #}}color}}text}}", cls(regex("^gel-flare-chip ", ""))], ["Cap Chips  #~;color~;text~;", cls(regex("^gel-cap-chip ", ""))], ["Rain Chips  #,,color,,text,,", cls(regex("^gel-rain-chip ", ""))], ["Slide Chips  #--color--text--", cls(regex("^gel-slide-chip ", ""))], ["Bokeh Chips  #]]color]]text]]", cls(regex("^gel-bokeh-chip ", ""))], ["Glint Chips  #|color|text|", cls(regex("^gel-glint-chip ", ""))], ["Backlit Chips  #=color=text=", cls(regex("^gel-backlit-chip ", ""))], ["Ring Chips  #<color<text<", cls(regex("^gel-ring-chip ", ""))], ["Obsidian Chips  #_color_text_", cls(regex("^gel-obsidian-chip ", ""))], ["Prism Chips  #$color$text$", cls(regex("^gel-prism-chip ", ""))], ["Tide Chips  #!color!text!", cls(regex("^gel-tide-chip ", ""))], ["Well Chips  #~color~text~", cls(regex("^gel-well-chip ", ""))], ["Satin Chips  #!color!text!", cls(regex("^gel-satin-chip ", ""))], ["Gel Satin  #?color?text?", cls(regex("^gel-glaze-chip ", ""))], ["Gel Speech  ^^color^text^^", cls(regex("^gel-speech-chip ", ""))], ["Gel Tickets  !!color!text!!", cls(regex("^gel-ticket-chip ", ""))], ["Gel Arrows  ??color?text??", cls(regex("^gel-arrow-chip ", ""))], ["Gel Dogears  ,,color,text,,", cls(regex("^gel-dogear-chip ", ""))], ["Gel Keycaps  __color_text__", cls(regex("^gel-keycap-chip ", ""))], ["Aero Chips  ++color+text++", cls(regex("^gel-aero-chip ", ""))], ["Aero Glass Chips  ++color=text++", cls(regex("^gel-aeroglass-chip ", ""))], ["Aero Orb Chips  ++color*text++", cls(regex("^gel-aeroorb-chip ", ""))], ["Aero Glow Chips  ++color^text++", cls(regex("^gel-aeroglow-chip ", ""))], ["Aero Ring Chips  ++color:text++", cls(regex("^gel-aeroring-chip ", ""))], ["Aero Bubble Chips  ++color!text++", cls(regex("^gel-aerobubble-chip ", ""))], ["Aero Toast Chips  ++color~text++", cls(regex("^gel-aerotoast-chip ", ""))], ["Aero Notice Chips  ++color%text++", cls(regex("^gel-aeronotice-chip ", ""))], ["Aero Mark Chips  ++color?text++", cls(regex("^gel-aeromark-chip ", ""))], ["Check Mark Chips  ++color$text++", cls(regex("^gel-amcheck-chip ", ""))], ["Pushpin Mark Chips  ++color'text++", cls(regex("^gel-ampin-chip ", ""))], ["Ruler Mark Chips  ++color|text++", cls(regex("^gel-amruler-chip ", ""))], ["Price Tag Mark Chips  ++color<text++", cls(regex("^gel-amtag-chip ", ""))], ["Arrow Mark Chips  ++color>text++", cls(regex("^gel-amarrow-chip ", ""))], ["Bookmark Mark Chips  ++color(text++", cls(regex("^gel-ambook-chip ", ""))], ["Dog-ear Mark Chips  ++color)text++", cls(regex("^gel-amdog-chip ", ""))], ["Bracket Mark Chips  ++color[text++", cls(regex("^gel-ambrack-chip ", ""))], ["Crop Mark Chips  ++color]text++", cls(regex("^gel-amcrop-chip ", ""))], ["Stamp Mark Chips  ++color{text++", cls(regex("^gel-amstamp-chip ", ""))], ["Squiggle Mark Chips  ++color}text++", cls(regex("^gel-amsquig-chip ", ""))], ["Quote Mark Chips  ++color\"text++", cls(regex("^gel-amquote-chip ", ""))], ["Star Mark Chips  ++color1text++", cls(regex("^gel-amstar-chip ", ""))], ["Circled Mark Chips  ++color2text++", cls(regex("^gel-amcircle-chip ", ""))], ["Ticket Punch Mark Chips  ++color3text++", cls(regex("^gel-ampunch-chip ", ""))], ["Marker Band Chips  ++color4text++", cls(regex("^gel-hlband-chip ", ""))], ["Double Rule Chips  ++color5text++", cls(regex("^gel-hlrule-chip ", ""))], ["Brush Wash Chips  ++color6text++", cls(regex("^gel-hlbrush-chip ", ""))], ["Neon Marker Chips  ++color7text++", cls(regex("^gel-hlneon-chip ", ""))], ["Pencil Shade Chips  ++color8text++", cls(regex("^gel-hlpencil-chip ", ""))], ["Torn Strip Chips  ++color9text++", cls(regex("^gel-hltorn-chip ", ""))], ["Spotlight Chips  ++color0text++", cls(regex("^gel-hlspot-chip ", ""))], ["Selection Bar Chips  ++color==text++", cls(regex("^gel-hlsel-chip ", ""))], ["Strike Marker Chips  ++color~~text++", cls(regex("^gel-hlstrike-chip ", ""))], ["Halftone Dots Chips  ++color^^text++", cls(regex("^gel-hldots-chip ", ""))], ["Fade Swipe Chips  ++color!!text++", cls(regex("^gel-hlfade-chip ", ""))], ["Chalk Smudge Chips  ++color%%text++", cls(regex("^gel-hlchalk-chip ", ""))], ["Scribble Fill Chips  ++color??text++", cls(regex("^gel-hxscrib-chip ", ""))], ["Double Marker Chips  ++color##text++", cls(regex("^gel-hxdouble-chip ", ""))], ["Ink Bleed Chips  ++color..text++", cls(regex("^gel-hxbleed-chip ", ""))], ["Dot Pill Chips  ++color--text++", cls(regex("^gel-hxdot-chip ", ""))], ["Corner Frame Chips  ++color,,text++", cls(regex("^gel-hxcorner-chip ", ""))], ["Wave Glow Chips  ++color||text++", cls(regex("^gel-hxwave-chip ", ""))], ["Ribbon Banner Chips  ++color<<text++", cls(regex("^gel-hxribbon-chip ", ""))], ["Hand Box Chips  ++color>>text++", cls(regex("^gel-hxbox-chip ", ""))], ["Dotted Pen Chips  ++color((text++", cls(regex("^gel-hxdotted-chip ", ""))], ["Sunrise Wash Chips  ++color))text++", cls(regex("^gel-hxsunrise-chip ", ""))], ["Magnifier Chips  ++color\"\"text++", cls(regex("^gel-hxlens-chip ", ""))], ["Crayon Chips  ++color''text++", cls(regex("^gel-hxcrayon-chip ", ""))], ["Felt Dashes Chips  ++color]]text++", cls(regex("^gel-hxfelt-chip ", ""))], ["Blueprint Grid Chips  ++color}}text++", cls(regex("^gel-hxgrid-chip ", ""))], ["Paint Roller Chips  ++color::text++", cls(regex("^gel-hxroller-chip ", ""))], ["Pixel Blocks Chips  ++color//text++", cls(regex("^gel-hxpixel-chip ", ""))], ["Sticky Tint Chips  ++color;;text++", cls(regex("^gel-hxsticky-chip ", ""))], ["Spray Glow Chips  ++color**text++", cls(regex("^gel-hxspray-chip ", ""))], ["Ink Blot Chips  ++color__text++", cls(regex("^gel-hxblot-chip ", ""))], ["Foil Bar Chips  ++color&&text++", cls(regex("^gel-hxfoil-chip ", ""))], ["Neon Tube Underline Chips  ++color@@text++", cls(regex("^gel-hyneon-chip ", ""))], ["Watercolor Chips  ++color=]text++", cls(regex("^gel-hycolor-chip ", ""))], ["Pointer Marker Chips  ++color~]text++", cls(regex("^gel-hyarrow-chip ", ""))], ["Fluorescent Tape Chips  ++color^]text++", cls(regex("^gel-hytape-chip ", ""))], ["Lasso Loop Chips  ++color!]text++", cls(regex("^gel-hylasso-chip ", ""))], ["Glitter Chips  ++color%]text++", cls(regex("^gel-hyglit-chip ", ""))], ["Stained Glass Chips  ++color?]text++", cls(regex("^gel-hyglass-chip ", ""))], ["Frosted Label Chips  ++color*]text++", cls(regex("^gel-hyfrost-chip ", ""))], ["Ruled Line Chips  ++color#]text++", cls(regex("^gel-hyruled-chip ", ""))], ["Ink Splatter Chips  ++color-]text++", cls(regex("^gel-hysplat-chip ", ""))], ["Rubber Stamp Chips  ++color/]text++", cls(regex("^gel-hystamp-chip ", ""))], ["Gradient Marker Chips  ++color:]text++", cls(regex("^gel-hyrain-chip ", ""))], ["Paper Cut-out Chips  ++color.]text++", cls(regex("^gel-hycut-chip ", ""))], ["Letterpress Chips  ++color,]text++", cls(regex("^gel-hyemboss-chip ", ""))], ["Scanner Beam Chips  ++color;]text++", cls(regex("^gel-hyscan-chip ", ""))], ["Bubble Highlight Chips  ++color<]text++", cls(regex("^gel-hzbub-chip ", ""))], ["Two-Tone Split Chips  ++color>]text++", cls(regex("^gel-hzsplit-chip ", ""))], ["Span Arrow Chips  ++color|]text++", cls(regex("^gel-hzarrow-chip ", ""))], ["Cloud Chips  ++color_]text++", cls(regex("^gel-hzcloud-chip ", ""))], ["Caution Stripes Chips  ++color+]text++", cls(regex("^gel-hzzebra-chip ", ""))], ["Droplets Chips  ++color$]text++", cls(regex("^gel-hzdrops-chip ", ""))], ["Offset Shadow Bar Chips  ++color)]text++", cls(regex("^gel-hzoffset-chip ", ""))], ["Chevron Wipe Chips  ++color}]text++", cls(regex("^gel-hzchev-chip ", ""))], ["Stitched Patch Chips  ++color@]text++", cls(regex("^gel-hzpatch-chip ", ""))], ["Aurora Mesh Chips  ++color(]text++", cls(regex("^gel-hzmesh-chip ", ""))], ["Shine Wash Chips  ++color&]text++", cls(regex("^gel-hwshine-chip ", ""))], ["Lower Wash Chips  ++color\"]text++", cls(regex("^gel-hwlow-chip ", ""))], ["Rim Light Chips  ++color']text++", cls(regex("^gel-hwrim-chip ", ""))], ["Glass Tab Chips  ++color{]text++", cls(regex("^gel-hwtab-chip ", ""))], ["Split Capsule Chips  ++color1]text++", cls(regex("^gel-hwsplit-chip ", ""))], ["Specular Bead Chips  ++color2]text++", cls(regex("^gel-hwbead-chip ", ""))], ["Light Sweep Chips  ++color3]text++", cls(regex("^gel-hwsweep-chip ", ""))], ["Mirror Floor Chips  ++color4]text++", cls(regex("^gel-hwmirror-chip ", ""))], ["Pearl Chips  ++color5]text++", cls(regex("^gel-hwpearl-chip ", ""))], ["Aqua Pinstripe Chips  ++color6]text++", cls(regex("^gel-hwpin-chip ", ""))], ["Round Cap Chips  ++color7]text++", cls(regex("^gel-hwcap-chip ", ""))], ["Water Level Chips  ++color8]text++", cls(regex("^gel-hwtide-chip ", ""))], ["Frost Glow Chips  ++color9]text++", cls(regex("^gel-hwfrost-chip ", ""))], ["Spotlight Chips  ++color0]text++", cls(regex("^gel-hwspot-chip ", ""))], ["Ribbed Gloss Chips  ++color[]text++", cls(regex("^gel-hwrib-chip ", ""))], ["Split Gel Bar Chips  ++color=)text++", cls(regex("^gel-hvbar-chip ", ""))], ["Dome Shine Chips  ++color~)text++", cls(regex("^gel-hvdome-chip ", ""))], ["Inner Ring Chips  ++color^)text++", cls(regex("^gel-hvring-chip ", ""))], ["Corner Glints Chips  ++color!)text++", cls(regex("^gel-hvglint-chip ", ""))], ["Bevel Button Chips  ++color%)text++", cls(regex("^gel-hvbevel-chip ", ""))], ["Glossy Underline Chips  ++color?)text++", cls(regex("^gel-hvunder-chip ", ""))], ["Halo Chips  ++color*)text++", cls(regex("^gel-hvhalo-chip ", ""))], ["Speech Pill Chips  ++color#)text++", cls(regex("^gel-hvbubble-chip ", ""))], ["Swallowtail Flag Chips  ++color-)text++", cls(regex("^gel-hvflag-chip ", ""))], ["Gloss Card Chips  ++color/)text++", cls(regex("^gel-hvcard-chip ", ""))], ["Dotted Gloss Chips  ++color:)text++", cls(regex("^gel-hvdots-chip ", ""))], ["Fading Gloss Chips  ++color.)text++", cls(regex("^gel-hvfade-chip ", ""))], ["Sparkle Pill Chips  ++color,)text++", cls(regex("^gel-hvspark-chip ", ""))], ["Lens Chips  ++color;)text++", cls(regex("^gel-hvlens-chip ", ""))], ["Cut Gem Chips  ++color&)text++", cls(regex("^gel-hvgem-chip ", ""))], ["Double Stroke Chips  ++color=}text++", cls(regex("^gel-mkdouble-chip ", ""))], ["Chisel Tip Chips  ++color~}text++", cls(regex("^gel-mkchisel-chip ", ""))], ["Brush Ends Chips  ++color^}text++", cls(regex("^gel-mkbrush-chip ", ""))], ["Torn Ends Chips  ++color!}text++", cls(regex("^gel-mktorn-chip ", ""))], ["Pencil Underline Chips  ++color%}text++", cls(regex("^gel-mkpencil-chip ", ""))], ["Dashed Marker Chips  ++color?}text++", cls(regex("^gel-mkdash-chip ", ""))], ["Neon Marker Chips  ++color*}text++", cls(regex("^gel-mkneon-chip ", ""))], ["Soft Wash Chips  ++color#}text++", cls(regex("^gel-mkwash-chip ", ""))], ["Crossed Out Chips  ++color-}text++", cls(regex("^gel-mkcross-chip ", ""))], ["Dog Ear Chips  ++color/}text++", cls(regex("^gel-mkdog-chip ", ""))], ["Pinned Chips  ++color.}text++", cls(regex("^gel-mkpin-chip ", ""))], ["Stamp Mark Chips  ++color,}text++", cls(regex("^gel-mkstamp-chip ", ""))], ["Triple Underline Chips  ++color;}text++", cls(regex("^gel-mktriple-chip ", ""))], ["Bracket Edges Chips  ++color&}text++", cls(regex("^gel-mkbracket-chip ", ""))], ["Ink Blot Chips  ++color+}text++", cls(regex("^gel-mkblot-chip ", ""))], ["Sweep Out Chips  ++color$}text++", cls(regex("^gel-mksweep-chip ", ""))], ["Sweep In Chips  ++color@}text++", cls(regex("^gel-mksweepr-chip ", ""))], ["Candy Stripe Chips  ++color_}text++", cls(regex("^gel-mkcandy-chip ", ""))], ["Ruled Paper Chips  ++color1}text++", cls(regex("^gel-mkruled-chip ", ""))], ["Graph Paper Chips  ++color2}text++", cls(regex("^gel-mkgrid-chip ", ""))], ["Dot Marker Chips  ++color3}text++", cls(regex("^gel-mkdots-chip ", ""))], ["Zigzag Under Chips  ++color4}text++", cls(regex("^gel-mkzig-chip ", ""))], ["Wavy Under Chips  ++color5}text++", cls(regex("^gel-mkwave-chip ", ""))], ["Wavy Over Chips  ++color6}text++", cls(regex("^gel-mkwaveup-chip ", ""))], ["Measure Ticks Chips  ++color7}text++", cls(regex("^gel-mktick-chip ", ""))], ["Arrow Right Chips  ++color=:text++", cls(regex("^gel-mkarrow-chip ", ""))], ["Arrow Left Chips  ++color~:text++", cls(regex("^gel-mkarrowl-chip ", ""))], ["Hexagon Ends Chips  ++color^:text++", cls(regex("^gel-mkhex-chip ", ""))], ["Round Tab Chips  ++color!:text++", cls(regex("^gel-mktab-chip ", ""))], ["Folder Tab Chips  ++color%:text++", cls(regex("^gel-mkfolder-chip ", ""))], ["Ribbon Notch Chips  ++color?:text++", cls(regex("^gel-mknotch-chip ", ""))], ["Ticket Ends Chips  ++color*:text++", cls(regex("^gel-mkticket-chip ", ""))], ["Pill Outline Chips  ++color#:text++", cls(regex("^gel-mkoutline-chip ", ""))], ["Offset Shadow Chips  ++color-:text++", cls(regex("^gel-mkoffset-chip ", ""))], ["Misprint Chips  ++color/:text++", cls(regex("^gel-mkmisprint-chip ", ""))], ["Inset Frame Chips  ++color.:text++", cls(regex("^gel-mkframe-chip ", ""))], ["Glow Underline Chips  ++color,:text++", cls(regex("^gel-mkglowline-chip ", ""))], ["Heavy Base Chips  ++color;:text++", cls(regex("^gel-mkblock-chip ", ""))], ["Top Half Chips  ++color&:text++", cls(regex("^gel-mkhalf-chip ", ""))], ["Spot Corner Chips  ++color+:text++", cls(regex("^gel-mkspot-chip ", ""))], ["Glass Marker Chips  ++color$:text++", cls(regex("^gel-mkglass-chip ", ""))], ["Pen Dot Chips  ++color@:text++", cls(regex("^gel-mkpen-chip ", ""))], ["Quote Bar Chips  ++color_:text++", cls(regex("^gel-mkquote-chip ", ""))], ["Star Glint Chips  ++color1:text++", cls(regex("^gel-mkstar-chip ", ""))], ["Rough Hand Chips  ++color2:text++", cls(regex("^gel-mkrough-chip ", ""))], ["Hatch Band Chips  ++color3:text++", cls(regex("^gel-mkhatch-chip ", ""))], ["Faded Ends Chips  ++color4:text++", cls(regex("^gel-mkfade-chip ", ""))], ["Capsule Bar Chips  ++color5:text++", cls(regex("^gel-mkcapsule-chip ", ""))], ["Ribbon Bar Chips  ++color6:text++", cls(regex("^gel-mkribbon-chip ", ""))], ["Sticker Mark Chips  ++color7:text++", cls(regex("^gel-mksticker-chip ", ""))], ["Zipper Chips  ++color:(text++", cls(regex("^gel-eozipper-chip ", ""))], ["Battery Cell Chips  ++color.(text++", cls(regex("^gel-eobattery-chip ", ""))], ["Wave Crest Chips  ++color=(text++", cls(regex("^gel-wtwave-chip ", ""))], ["Clownfish Chips  ++color~(text++", cls(regex("^gel-wtclown-chip ", ""))], ["Grass Road Chips  ++color^(text++", cls(regex("^gel-wtroad-chip ", ""))], ["Title Bar Chips  ++color!(text++", cls(regex("^gel-wttitle-chip ", ""))], ["Droplets Chips  ++color%(text++", cls(regex("^gel-wtdrops-chip ", ""))], ["Seashell Chips  ++color?(text++", cls(regex("^gel-wtshell-chip ", ""))], ["Coral Reef Chips  ++color*(text++", cls(regex("^gel-wtcoral-chip ", ""))], ["Lily Pad Chips  ++color#(text++", cls(regex("^gel-wtlily-chip ", ""))], ["Sun Glint Chips  ++color-(text++", cls(regex("^gel-wtsun-chip ", ""))], ["Pebble Shore Chips  ++color/(text++", cls(regex("^gel-wtpebble-chip ", ""))], ["Sparkle Water Chips  ++color5(text++", cls(regex("^gel-wtsparkle-chip ", ""))], ["City Skyline Chips  ++color6(text++", cls(regex("^gel-wtskyline-chip ", ""))], ["Ripple Pool Chips  ++color7(text++", cls(regex("^gel-wtripple-chip ", ""))], ["Glass Arch Chips  ++color8(text++", cls(regex("^gel-wtarch-chip ", ""))], ["Seaweed Chips  ++color9(text++", cls(regex("^gel-wtweed-chip ", ""))], ["Goldfish Chips  ++color0(text++", cls(regex("^gel-wtfish-chip ", ""))], ["Menu Arrow Chips  ++color+(text++", cls(regex("^gel-wtmenu-chip ", ""))], ["Film Road Chips  ++color$(text++", cls(regex("^gel-wtfilm-chip ", ""))], ["Cloud Sky Chips  ++color@(text++", cls(regex("^gel-wtcloud-chip ", ""))], ["Sunbeam Chips  ++color_(text++", cls(regex("^gel-wtbeam-chip ", ""))], ["Terrarium Chips  ++color1(text++", cls(regex("^gel-wtterra-chip ", ""))], ["Bubble Water Chips  ++color2(text++", cls(regex("^gel-wtbubble-chip ", ""))], ["Gel Pad Chips  ++color3(text++", cls(regex("^gel-wtpad-chip ", ""))], ["Folder Tab Chips  ++color4(text++", cls(regex("^gel-wtfolder-chip ", ""))], ["Cloud Wash Chips  ++color+)text++", cls(regex("^gel-mqcloud-chip ", ""))], ["Scroll Ends Chips  ++color$)text++", cls(regex("^gel-mqscroll-chip ", ""))], ["Cut Corners Chips  ++color@)text++", cls(regex("^gel-mqcut-chip ", ""))], ["Brick Wall Chips  ++color_)text++", cls(regex("^gel-mqbrick-chip ", ""))], ["Slant Slab Chips  ++color1)text++", cls(regex("^gel-mqslant-chip ", ""))], ["Band Under Chips  ++color2)text++", cls(regex("^gel-mqband-chip ", ""))], ["Glint Sweep Chips  ++color3)text++", cls(regex("^gel-mqglint-chip ", ""))], ["Foam Ends Chips  ++color4)text++", cls(regex("^gel-mqfoam-chip ", ""))], ["Notebook Page Chips  ++color5)text++", cls(regex("^gel-mqnote-chip ", ""))], ["Punch Card Chips  ++color6)text++", cls(regex("^gel-mqpunch-chip ", ""))], ["Checker Base Chips  ++color7)text++", cls(regex("^gel-mqcheck-chip ", ""))], ["Scan Lines Chips  ++color8)text++", cls(regex("^gel-mqscan-chip ", ""))], ["Paint Roller Chips  ++color9)text++", cls(regex("^gel-mqroller-chip ", ""))], ["Tide Line Chips  ++color0)text++", cls(regex("^gel-mqtide-chip ", ""))], ["Page Curl Chips  ++color8}text++", cls(regex("^gel-mqcurl-chip ", ""))], ["Seal Stamp Chips  ++color9}text++", cls(regex("^gel-mqseal-chip ", ""))], ["Halo Glow Chips  ++color0}text++", cls(regex("^gel-mqhalo-chip ", ""))], ["Pebble Chips  ++color8:text++", cls(regex("^gel-mqpebble-chip ", ""))], ["Laser Line Chips  ++color9:text++", cls(regex("^gel-mqlaser-chip ", ""))], ["Dusk Fade Chips  ++color0:text++", cls(regex("^gel-mqdusk-chip ", ""))], ["Gloss Chips  %%color%text%%", cls(regex("^gel-gloss-chip ", ""))], ["Gloss Tube Chips  %%color+text%%", cls(regex("^gel-glosstube-chip ", ""))], ["Gloss Dew Chips  %%color=text%%", cls(regex("^gel-glossdew-chip ", ""))], ["Aero Pane Chips  ++color#text++", cls(regex("^gel-aeropane-chip ", ""))], ["Aero Window Chips  ++color&text++", cls(regex("^gel-aerowindow-chip ", ""))], ["Aero Tab Chips  ++color.text++", cls(regex("^gel-aerotab-chip ", ""))], ["Aero Meter Chips  ++color,text++", cls(regex("^gel-aerometer-chip ", ""))], ["Aero Bevel Chips  ++color_text++", cls(regex("^gel-aerobevel-chip ", ""))], ["Aero Swipe Chips  ++color/text++", cls(regex("^gel-aeroswipe-chip ", ""))], ["Aero Tape Chips  ++color-text++", cls(regex("^gel-aerotape-chip ", ""))], ["Aero Tail Chips  ++color@text++", cls(regex("^gel-aerotail-chip ", ""))], ["Aero Stack Chips  ++color;text++", cls(regex("^gel-aerostack-chip ", ""))], ["Rim Chips  !!#color#text#", cls(regex("^gel-rim-chip ", ""))], ["Rim Liquid Chips  !!^color#text#", cls(regex("^gel-rimliquid-chip ", ""))], ["Rim Stripe Chips  !!~color#text#", cls(regex("^gel-rimstripe-chip ", ""))], ["Accent Rim Chips  !!=color#text#", cls(regex("^gel-rimaccent-chip ", ""))], ["Rim Neon Chips  !!+color#text#", cls(regex("^gel-rimneon-chip ", ""))], ["Rim Frost Chips  !!%color#text#", cls(regex("^gel-rimfrost-chip ", ""))], ["Rim Double Chips  !!:color#text#", cls(regex("^gel-rimdouble-chip ", ""))], ["Rim Dots Chips  !!;color#text#", cls(regex("^gel-rimdots-chip ", ""))], ["Rim Pearl Chips  !!-color#text#", cls(regex("^gel-rimpearl-chip ", ""))], ["Rim Steel Chips  !!?color#text#", cls(regex("^gel-rimsteel-chip ", ""))], ["Rim Aurora Chips  !!/color#text#", cls(regex("^gel-rimaurora-chip ", ""))], ["Rim Jelly Chips  !!*color#text#", cls(regex("^gel-rimjelly-chip ", ""))], ["Rim Hail Chips  !!@color#text#", cls(regex("^gel-rimhail-chip ", ""))], ["Rim Marker Wash Chips  !!&color#text#", cls(regex("^gel-rhwash-chip ", ""))], ["Rim Neon Tube Chips  !!<color#text#", cls(regex("^gel-rhneon-chip ", ""))], ["Rim Pencil Shade Chips  !!>color#text#", cls(regex("^gel-rhpencil-chip ", ""))], ["Rim Brush Stroke Chips  !!(color#text#", cls(regex("^gel-rhbrush-chip ", ""))], ["Rim Torn Tape Chips  !!)color#text#", cls(regex("^gel-rhtape-chip ", ""))], ["Rim Double Bars Chips  !![color#text#", cls(regex("^gel-rhbars-chip ", ""))], ["Rim Dotted Pen Chips  !!]color#text#", cls(regex("^gel-rhdots-chip ", ""))], ["Rim Selection Chips  !!{color#text#", cls(regex("^gel-rhsel-chip ", ""))], ["Rim Spotlight Chips  !!}color#text#", cls(regex("^gel-rhspot-chip ", ""))], ["Rim Chalk Chips  !!|color#text#", cls(regex("^gel-rhchalk-chip ", ""))], ["Rim Crayon Chips  !!_color#text#", cls(regex("^gel-rhcrayon-chip ", ""))], ["Rim Glitter Marker Chips  !!,color#text#", cls(regex("^gel-rhglit-chip ", ""))], ["Rim Watercolor Chips  !!.color#text#", cls(regex("^gel-rhwater-chip ", ""))], ["Rim Scribble Chips  !!\"color#text#", cls(regex("^gel-rhscrib-chip ", ""))], ["Rim Sticky Tint Chips  !!'color#text#", cls(regex("^gel-rhsticky-chip ", ""))], ["Rim Fluorescent Chips  !!1color#text#", cls(regex("^gel-rhglow-chip ", ""))], ["Rim Sunrise Chips  !!2color#text#", cls(regex("^gel-rhsun-chip ", ""))], ["Rim Ink Bleed Chips  !!3color#text#", cls(regex("^gel-rhbleed-chip ", ""))], ["Rim Paper Cut-out Chips  !!4color#text#", cls(regex("^gel-rhcut-chip ", ""))], ["Rim Scanner Beam Chips  !!5color#text#", cls(regex("^gel-rhscan-chip ", ""))], ["Rim Arrow Tip Chips  !!6color#text#", cls(regex("^gel-rharrow-chip ", ""))], ["Rim Graph Paper Chips  !!7color#text#", cls(regex("^gel-rhgrid-chip ", ""))], ["Rim Halftone Chips  !!8color#text#", cls(regex("^gel-rhhalf-chip ", ""))], ["Rim Wavy Pen Chips  !!9color#text#", cls(regex("^gel-rhwavy-chip ", ""))], ["Rim Corner Brackets Chips  !!0color#text#", cls(regex("^gel-rhbrack-chip ", ""))], ["Rim Ribbon Chips  !!<]color#text#", cls(regex("^gel-rhribbon-chip ", ""))], ["Rim Comic Burst Chips  !!>]color#text#", cls(regex("^gel-rhburst-chip ", ""))], ["Rim Foil Chips  !!|]color#text#", cls(regex("^gel-rhfoil-chip ", ""))], ["Rim Stamp Ink Chips  !!_]color#text#", cls(regex("^gel-rhstamp-chip ", ""))], ["Rim Lens Chips  !!,]color#text#", cls(regex("^gel-rhlens-chip ", ""))], ["Rim Badge Chips  !!!color#text#", cls(regex("^gel-rimbadge-chip ", ""))], ["Tape Chips  ==color^text==", cls(regex("^gel-tape-chip ", ""))], ["Wax Seal Chips  ~~color~text~~", cls(regex("^gel-wax-chip ", ""))], ["Pixel Chips  ~~color=text~~", cls(regex("^gel-pixel-chip ", ""))], ["Candy Cane Chips  ~~color.text~~", cls(regex("^gel-candy-chip ", ""))], ["Neon Tube Chips  ==color=text==", cls(regex("^gel-tube-chip ", ""))], ["Marquee Chips  ==color~text==", cls(regex("^gel-marquee-chip ", ""))], ["Crystal Chips  ==color.text==", cls(regex("^gel-crystal-chip ", ""))], ["Washi Tape Chips  //color/text//", cls(regex("^gel-washi-chip ", ""))], ["Sticker Chips  //color~text//", cls(regex("^gel-sticker-chip ", ""))], ["Holo Foil Chips  //color.text//", cls(regex("^gel-foil-chip ", ""))], ["Blueprint Chips  ((color(text))", cls(regex("^gel-blueprint-chip ", ""))], ["Pebble Chips  ((color=text))", cls(regex("^gel-pebble-chip ", ""))], ["Ticket Stub Chips  ((color.text))", cls(regex("^gel-stub-chip ", ""))], ["Logo Chips  ;;color;text;;", cls(regex("^gel-logo-chip ", ""))], ["Logo Glass Chips  ;;color:text;;", cls(regex("^gel-logoglass-chip ", ""))], ["Logo Ribbon Chips  ;;color~text;;", cls(regex("^gel-logoribbon-chip ", ""))], ["Tag Chips  !#color#text#", cls(regex("^aero-tag-chip ", ""))]])}, {"name": "Gel Series  %number%color%text%##", "cats": cats(SERIES_NAMES.map(lambda n, i: [((i + 1) + ". Gel ") + n, cls(new RegExp(("^gel-sx-chip gel-sx-" + (i + 1)) + " "))]))}]
    # Plain text for search: Keydown triggers, math markers and link syntax are dropped
    def plain(src):
        return String(src or "").replace(regex("```[\\s\\S]*?```", "g"), " ").replace(regex("!\\[[^\\]]*\\]\\([^)]*\\)", "g"), " ").replace(regex("\\[\\[([a-z0-9-]+)\\|([^\\]]+)\\]\\]", "g"), "$2").replace(regex("\\[\\[([a-z0-9-]+)\\]\\]", "g"), "$1").replace(regex("\\[([^\\]]+)\\]\\([^)]*\\)", "g"), "$1").replace(regex("\\[\\^[\\w-]+\\]:?", "g"), "").replace(regex("\\{\\{[^{}]*\\}\\}", "g"), " ").replace(regex("^\\s*>\\s*(\\[![A-Za-z]+\\])?", "gm"), " ").replace(regex("::[a-z]+", "g"), " ").replace(regex("@[a-z0-9]+(?:-[1-5])?@", "g"), " ").replace(regex("~[A-Z0-9-]+~|=[A-Z]+=|!?#[A-Z]+#|#[%^+:;][A-Z]+[%^+:;]|%\\d{1,2}%[A-Z]+%|%[A-Z]+%|\\^\\^[A-Z]+\\^|\\^\\^|%##|##|#_|#~|&&", "g"), " ").replace(regex("[*`$\\\\]", "g"), "").replace(regex("\\s+", "g"), " ")
    # ---------- Templates: little Wikipedia-style notices, written {{name}} or {{name|detail}} ----------
    # Boxes and hatnotes go on a line of their own; tags like {{citation needed}} sit inside a sentence.
    # c is what a template knows: the entry's noun ("article", "file", "paper"), its edit link and the details.
    TEMPLATES = [{"name": "stub", "kind": "stub", "group": "Maintenance", "icon": "stub", "where": "end", "hint": "A short entry that should grow. Put it at the very bottom!", "text": lambda c: ((("This " + c.noun) + " is a <b>stub</b>. You can help OpenDB by ") + c.edit("expanding it")) + "!"}, {"name": "more citations", "aliases": ["citations needed", "refimprove", "more sources"], "kind": "content", "group": "Maintenance", "icon": "question", "hint": "Some claims have no source yet.", "text": lambda c: (((("This " + c.noun) + " <b>needs more sources</b>. Please help by ") + c.edit("adding footnotes")) + " that point to reliable sources! Claims without a source may be challenged and removed.") + c.reason()}, {"name": "unreferenced", "aliases": ["no sources"], "kind": "content", "group": "Maintenance", "icon": "question", "hint": "Nothing in the entry has a source.", "text": lambda c: ((("This " + c.noun) + " <b>does not cite any sources</b>. Please help by ") + c.edit("adding footnotes")) + " that point to reliable sources!"}, {"name": "file improvement", "aliases": ["image improvement", "improve file"], "kind": "file", "group": "Maintenance", "icon": "image", "example": "{{file improvement|the text is blurry}}", "hint": "A media file that someone could redraw, sharpen or replace. Add what is wrong after a |!", "text": lambda c: ((((("This " + ("file" if (c.type == "media") else (c.noun + "’s image"))) + " <b>could be improved</b>") + ((": " + c.argHtml) if c.arg else "")) + "! If you can make a better version (sharper, larger, cleaner, or as an SVG), please ") + c.edit("upload it")) + "!"}, {"name": "images needed", "aliases": ["image needed", "image requested", "needs images", "needs image"], "kind": "file", "group": "Maintenance", "icon": "photo", "example": "{{images needed|a photo of a leaf}}", "hint": "An entry that would be clearer with a picture. Say what would help after a |!", "text": lambda c: ((((("This " + c.noun) + " <b>needs images</b>") + ((": " + c.argHtml) if c.arg else "")) + "! If you can draw, photograph or find a public domain picture, please <a href=\"#/new/media\">upload it</a> and ") + c.edit("add it here")) + "!"}, {"name": "cleanup", "kind": "style", "group": "Maintenance", "icon": "tip", "example": "{{cleanup|the sections repeat each other}}", "hint": "The entry needs tidying. Add the reason after a |!", "text": lambda c: ((((("This " + c.noun) + " <b>may need cleanup</b> to meet OpenDB’s standards.") + c.reason()) + " You can help by ") + c.edit("improving it")) + "!"}, {"name": "copy edit", "aliases": ["copyedit"], "kind": "style", "group": "Maintenance", "icon": "tip", "hint": "Grammar, spelling or wording need a pass.", "text": lambda c: ((("This " + c.noun) + " <b>may need copy editing</b> for grammar, style, clarity or spelling. You can help by ") + c.edit("editing it")) + "!"}, {"name": "too technical", "aliases": ["technical"], "kind": "style", "group": "Maintenance", "icon": "tip", "hint": "Hard to follow for someone new to the topic.", "text": lambda c: ((("This " + c.noun) + " <b>may be too technical</b> for most readers. Please help ") + c.edit("make it easier to understand")) + ", without removing the details!"}, {"name": "outdated", "aliases": ["update"], "kind": "content", "group": "Maintenance", "icon": "exclamation", "example": "{{outdated|date=2026}}", "hint": "Facts that may have changed. Add date=… for when it was last right!", "text": lambda c: ((((("Parts of this " + c.noun) + " <b>may be out of date</b>") + (((" (as of " + esc(c.named.date)) + ")") if c.named.date else "")) + ". Please help ") + c.edit("update it")) + " with newer information!"}, {"name": "disputed", "aliases": ["dubious entry"], "kind": "content", "group": "Maintenance", "icon": "exclamation", "hint": "Someone thinks a fact here is wrong.", "text": lambda c: ((((("The <b>accuracy of this " + c.noun) + " is disputed</b>.") + c.reason()) + " Check its sources, and ") + c.edit("fix any mistakes")) + " you can prove!"}, {"name": "expand", "aliases": ["expand section"], "kind": "notice", "group": "Maintenance", "icon": "stub", "hint": "Put it under a heading that is empty or too thin.", "text": lambda c: ("This section <b>needs more detail</b>. You can help by " + c.edit("adding to it")) + "!"}, {"name": "orphan", "kind": "notice", "group": "Maintenance", "icon": "info", "hint": "No other entry links here yet.", "text": lambda c: (("<b>No other entries link to this " + c.noun) + "</b>. Please add [[links]] to it from related entries!") + (((" <i>(" + c.linkedFrom) + " now link here, so this notice can be removed!)</i>") if c.linkedFrom else "")}, {"name": "in use", "aliases": ["under construction", "in progress"], "kind": "notice", "group": "Maintenance", "icon": "info", "hint": "Someone is writing it right now.", "text": lambda c: ("This " + c.noun) + " is <b>being written right now</b>, so it may change a lot soon. Please be patient!"}, {"name": "merge", "aliases": ["merge with"], "kind": "move", "group": "Maintenance", "icon": "info", "example": "{{merge|other-entry}}", "hint": "Two entries cover the same thing. Name the other one after a |!", "text": lambda c: ((("It has been suggested that this " + c.noun) + " be <b>merged</b> with ") + (c.links() if c.args.length else "another entry")) + "."}, {"name": "main", "aliases": ["main article"], "kind": "hatnote", "group": "Hatnotes", "example": "{{main|public-domain}}", "hint": "Put it under a heading that summarizes a bigger entry.", "text": lambda c: (("Main " + ("entries" if (c.args.length > 1) else "entry")) + ": ") + c.links()}, {"name": "see also", "kind": "hatnote", "group": "Hatnotes", "example": "{{see also|cc0|public-domain}}", "hint": "Related entries, separated by |.", "text": lambda c: "See also: " + c.links()}, {"name": "further", "aliases": ["further information"], "kind": "hatnote", "group": "Hatnotes", "example": "{{further|opendb}}", "hint": "Where to read more.", "text": lambda c: "Further information: " + c.links()}, {"name": "distinguish", "kind": "hatnote", "group": "Hatnotes", "example": "{{distinguish|creative-commons}}", "hint": "An entry people often mix this one up with.", "text": lambda c: ("Not to be confused with " + c.links()) + "."}, {"name": "about", "kind": "hatnote", "group": "Hatnotes", "example": "{{about|the license|the idea|public-domain}}", "hint": "What this entry is about, then another use and where to find it.", "text": lambda c: (((("This " + c.noun) + " is about ") + (esc(c.args[0]) if c.args[0] else "its title")) + ".") + (((((" For " + esc(c.args[1] or "other uses")) + ", see ") + c.links(c.args.slice(2))) + ".") if c.args[2] else "")}, {"name": "public domain", "aliases": ["publicdomain", "pd", "public-domain"], "kind": "rights", "group": "Rights", "example": "{{public domain|its copyright ran out in 1996}}", "hint": "This work is in the public domain (not a CC0 dedication). It changes the license note in the sidebar! Add why after a |.", "text": lambda c: "<b>This work is in the public domain!</b> Its copyright has expired, never applied, or was given up, so no one owns it. Copy, change, translate and use it for anything, even commercially, with no credit needed!" + c.reason().replace("Reason:", "Why:")}, {"name": "citation needed", "aliases": ["cn", "fact"], "kind": "inline", "group": "Inline tags", "tag": "citation needed", "hint": "Right after a claim that needs a source."}, {"name": "clarify", "kind": "inline", "group": "Inline tags", "tag": "clarification needed", "hint": "After a sentence that is hard to understand."}, {"name": "dubious", "kind": "inline", "group": "Inline tags", "tag": "dubious", "hint": "After a claim that looks wrong."}, {"name": "vague", "kind": "inline", "group": "Inline tags", "tag": "vague", "hint": "After wording that is too fuzzy to check."}, {"name": "when", "kind": "inline", "group": "Inline tags", "tag": "when?", "hint": "A time is missing."}, {"name": "who", "kind": "inline", "group": "Inline tags", "tag": "who?", "hint": "A person or group is missing."}, {"name": "which", "kind": "inline", "group": "Inline tags", "tag": "which?", "hint": "Something is too unspecific."}, {"name": "page needed", "kind": "inline", "group": "Inline tags", "tag": "page needed", "hint": "A source is cited without a page number."}]
    tplSlug = lambda name: name.replace(regex("\\s+", "g"), "-")
    # a template's icon is a glossy picture from icons/ (question, exclamation, photo, image, info, tip or stub)
    tplIcon = lambda name, cls: ((("<img class=\"" + (cls or "tpl-icon")) + "\" src=\"icons/") + name) + ".png\" alt=\"\" aria-hidden=\"true\">"
    tplKey = lambda s: String(s).trim().toLowerCase().replace(regex("[\\s_-]+", "g"), " ")
    TPL_BY = new Map()
    TEMPLATES.forEach(lambda t: [t.name].concat(t.aliases or []).forEach(lambda n: TPL_BY.set(tplKey(n), t)))
    findTpl = lambda raw: TPL_BY.get(tplKey(String(raw).split("|")[0])) or None
    tplCtx = None
    # the entry being drawn, so notices can say "file" or "paper" and link to its editor
    def tplContext(raw):
        parts = String(raw).split("|").slice(1).map(lambda s: s.trim())
        named = {}
        args = []
        @arrow
        def _cbs7ci_20(p):
            m = regex("^([a-z]+)\\s*=\\s*(.*)$", "i").exec(p)
            if m:
                named[m[1].toLowerCase()] = m[2]
            elif p:
                args.push(p)
        parts.forEach(_cbs7ci_20)
        e = tplCtx or {}
        n = (backlinks.get(e.id) or new Set()).size if e.id else 0
        arg = (named.reason or args[0]) or ""
        @arrow
        def _cbs7ci_22(list):
            @arrow
            def _cbs7ci_23(a):
                id = a if byId.has(a) else slug(a)
                return inline((("[[" + id) + ("" if (byId.has(id) or (id == a)) else ("|" + a))) + "]]", {"order": []})
            return (list or args).map(_cbs7ci_23).join(", ")
        return {"type": e.type, "noun": {"article": "article", "media": "file", "paper": "paper", "lite": "lite"}[e.type] or "entry", "args": args, "named": named, "arg": arg, "argHtml": esc(arg), "edit": lambda text: (((("<a href=\"#/edit/" + esc(e.id)) + "\">") + text) + "</a>") if e.id else text, "reason": lambda: ((" <i>Reason: " + esc(arg)) + "</i>") if arg else "", "links": _cbs7ci_22, "linkedFrom": ((n + " entr") + ("y" if (n == 1) else "ies")) if n else ""}
    # A template on its own line: a message box, a hatnote or the stub note
    def tplBlock(raw):
        t = findTpl(raw)
        c = tplContext(raw)
        more = (((" <a class=\"tpl-more\" href=\"#/template/" + tplSlug(t.name)) + "\" title=\"About this notice, and every entry that has it\" aria-label=\"About this notice\">") + tplIcon("info", "tpl-more-icon")) + "</a>"
        if t.kind == "rights":
            return ""
        # it shows in the sidebar, not in the text
        if t.kind == "hatnote":
            return ("<div class=\"tpl-hatnote\" role=\"note\">" + t.text(c)) + "</div>"
        if t.kind == "stub":
            return ((((("<p class=\"tpl-stub\" role=\"note\">" + tplIcon(t.icon)) + " <i>") + t.text(c)) + "</i>") + more) + "</p>"
        return (((((("<div class=\"tpl tpl-" + t.kind) + "\" role=\"note\">") + tplIcon(t.icon)) + "<div>") + t.text(c)) + more) + "</div></div>"
    # A template inside a sentence: a [tag], or a little chip for a box that was put mid-line
    def tplInline(raw):
        t = findTpl(raw)
        if not t:
            return ("<span class=\"tpl-unknown\" title=\"There is no template with this name!\">{{" + esc(raw)) + "}}</span>"
        if t.kind == "inline":
            return ((("<sup class=\"tpl-tag\">[<a href=\"#/template/" + tplSlug(t.name)) + "\">") + esc(t.tag)) + "</a>]</sup>"
        return ((((("<a class=\"tpl-chip\" href=\"#/template/" + tplSlug(t.name)) + "\">") + (tplIcon(t.icon, "tpl-chip-icon") if t.icon else "↪")) + " ") + esc(t.name)) + "</a>"
    # The license note in the sidebar: "No rights reserved" (CC0) unless the entry says {{public domain}}
    def publicDomainOf(e):
        re = regex("\\{\\{([^{}]+)\\}\\}", "g")
        let m
        js(r"""while ((m = re.exec(e.body || ''))) { const t = findTpl(m[1]); if (t && t.name === 'public domain') return tplContext(m[1]); }""")
        return tplContext("public domain") if regex("^(public[ -]?domain|pd)$", "i").test(String(e.license or "").trim()) else None
    pdBox = lambda c: ("<div class=\"side-box pd-box\"><p><a class=\"pdbadge\" href=\"#/e/public-domain\">Public domain</a>" + findTpl("public domain").text(c)) + "</p></div>"
    cc0Box = "<div class=\"side-box cc0-box\"><p><a class=\"cc0\" href=\"https://creativecommons.org/publicdomain/zero/1.0/\" target=\"_blank\" rel=\"noopener noreferrer\">CC0</a><b>No rights reserved!</b> Copy, change, translate and use this for anything, even commercially, with no credit needed!</p></div>"
    # Which templates an entry uses (aliases count as their template)
    def templatesIn(e):
        out = new Set()
        re = regex("\\{\\{([^{}]+)\\}\\}", "g")
        let m
        js(r"""while ((m = re.exec(e.body || ''))) { const t = findTpl(m[1]); if (t) out.add(t); }""")
        return out
    # ---------- Search ----------
    def search(q):
        words = q.toLowerCase().split(regex("\\s+", "")).filter(lambda w: w.length > 1)
        if not words.length:
            return []
        @arrow
        def _cbs7ci_24(e):
            title = e.title.toLowerCase()
            tags = (e.tags or []).join(" ").toLowerCase()
            sum = (e.summary or "").toLowerCase()
            @arrow
            def _cbs7ci_25():
                L = liteSplit(e.body)
                return (plain(L.desc) + " ") + L.files.map(lambda f: (f.name + " ") + f.code.slice(0, 4000)).join(" ")
            @arrow
            def _cbs7ci_26():
                L = liteSplit(e.body)
                return (plain(L.desc) + " ") + L.files.map(lambda f: (f.name + " ") + f.code.slice(0, 4000)).join(" ")
            body = (_cbs7ci_26() if (e.type == "lite") else ((plain(e.body) + " ") + (e.abstract or ""))).toLowerCase()
            score = 0
            for w in words:
                let hit = False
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
                const n = body.split(w).length - 1
                if n:
                    score += Math.min(6, n)
                    hit = True
                if not hit:
                    return None
                # every word must appear somewhere
            return {"e": e, "score": score}
        return all().map(_cbs7ci_24).filter(Boolean).sort(lambda a, b: (b.score - a.score) or a.e.title.localeCompare(b.e.title))
    def snippet(e, q):
        text = (plain(liteSplit(e.body).desc if (e.type == "lite") else e.body) or e.summary) or ""
        w = q.toLowerCase().split(regex("\\s+", "")).find(lambda x: (x.length > 1) and text.toLowerCase().includes(x))
        if not w:
            return esc(e.summary or text.slice(0, 180))
        at = text.toLowerCase().indexOf(w)
        a = Math.max(0, at - 70)
        b = Math.min(text.length, (at + w.length) + 110)
        piece = text.slice(a, b)
        re = new RegExp(("(" + q.split(regex("\\s+", "")).filter(lambda x: x.length > 1).map(lambda x: x.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")).join("|")) + ")", "gi")
        return (("…" if a else "") + esc(piece).replace(re, "<mark>$1</mark>")) + ("…" if (b < text.length) else "")
    # ---------- Little pieces ----------
    badge = lambda e: (((("<span class=\"badge " + e.type) + "\">") + TYPES[e.type]) + "</span>") + ("<span class=\"badge local\" title=\"Saved on this device only, not published yet\">On this device</span>" if e.local else "")
    tagLinks = lambda tags: ("<div class=\"tags\">" + (tags or []).map(lambda t: ((("<a class=\"tag\" href=\"#/tag/" + encodeURIComponent(t)) + "\">") + esc(t)) + "</a>").join("")) + "</div>"
    def itemRow(e, q):
        thumb = mediaThumb(e, "thumb") if (e.type == "media") else ""
        @arrow
        def _cbs7ci_27():
            fl = liteSplit(e.body).files
            return ((((fl.length + " file") + ("" if (fl.length == 1) else "s")) + ": ") + esc(fl.slice(0, 4).map(lambda f: f.name).join(", ") + ("…" if (fl.length > 4) else ""))) + " · "
        @arrow
        def _cbs7ci_28():
            fl = liteSplit(e.body).files
            return ((((fl.length + " file") + ("" if (fl.length == 1) else "s")) + ": ") + esc(fl.slice(0, 4).map(lambda f: f.name).join(", ") + ("…" if (fl.length > 4) else ""))) + " · "
        return (((((((((((((("<a class=\"item\" href=\"#/e/" + e.id) + "\">") + thumb) + "<div><span class=\"item-title\">") + esc(e.title)) + "</span>") + badge(e)) + "<p>") + (snippet(e, q) if q else esc(e.summary))) + "</p><div class=\"meta\">") + (_cbs7ci_28() if (e.type == "lite") else "")) + ((((esc((e.authors or []).join(", ")) + " · ") + esc((e.categories or []).join(", "))) + " · ") if (e.type == "paper") else "")) + "Updated ") + esc(e.updated or e.created)) + "</div></div></a>"
    def tile(e):
        return ((((((("<a class=\"tile\" href=\"#/e/" + e.id) + "\">") + mediaThumb(e, "tile-media")) + "<b>") + esc(e.title)) + "</b>") + (badge(e) if e.local else "")) + "</a>"
    byUpdated = lambda a, b: String(b.updated or b.created).localeCompare(String(a.updated or a.created)) or a.title.localeCompare(b.title)
    # ---------- Pages ----------
    def pageHome():
        list = all()
        counts = {"article": 0, "media": 0, "paper": 0, "lite": 0}
        @arrow
        def _cbs7ci_29(e):
            counts[e.type] += 1
        list.forEach(_cbs7ci_29)
        articles = list.filter(lambda e: e.type == "article")
        day = Math.floor(Date.now() / 86400000)
        featured = articles.slice().sort(lambda a, b: a.id.localeCompare(b.id))[day % articles.length] if articles.length else None
        tagCount = new Map()
        list.forEach(lambda e: (e.tags or []).forEach(lambda t: tagCount.set(t, (tagCount.get(t) or 0) + 1)))
        topTags = Array.from(tagCount.entries()).sort(lambda a, b: (b[1] - a[1]) or a[0].localeCompare(b[0])).slice(0, 24).map(lambda x: x[0])
        @arrow
        def _cbs7ci_30(type, icon):
            items = list.filter(lambda e: e.type == type).sort(byUpdated).slice(0, 4)
            return ((((((((((((("<div class=\"card collection\"><h2>" + icon) + " <a href=\"#/browse/") + type) + "\">") + PLURAL[type]) + "</a></h2><p class=\"muted\">") + {"article": "Encyclopedia entries that explain a topic!", "media": "Pictures, music and videos that are free to reuse!", "paper": "Research papers and preprints, ready to cite!", "lite": "Code and files to share, like Gists!"}[type]) + "</p><div class=\"list\">") + (items.map(lambda e: itemRow(e)).join("") if items.length else "<div class=\"empty\">Nothing here yet!</div>")) + "</div><a href=\"#/browse/") + type) + "\">See all ") + counts[type]) + " →</a></div>"
        section = _cbs7ci_30
        view.innerHTML = (((((((((((((((((((("<section class=\"hero\"><h1>Knowledge with no strings attached!</h1><p>OpenDB is a free database of articles, media, papers and lites (shared code). Every entry is in the public domain under CC0, so you can copy, change and reuse anything, for anything!</p>" + "<div class=\"stats\"><span class=\"stat\">") + counts.article) + " articles</span><span class=\"stat\">") + counts.media) + " media files</span><span class=\"stat\">") + counts.paper) + " papers</span><span class=\"stat\">") + counts.lite) + " lites</span><span class=\"stat\">100% CC0</span></div></section>") + "<div class=\"grid3\">") + section("article", "📖")) + section("media", "🖼️")) + section("paper", "📄")) + section("lite", "🧩")) + "</div>") + "<div class=\"home-row\"><div class=\"card featured\"><h2>Featured article</h2>") + ((((((((("<h3><a href=\"#/e/" + featured.id) + "\">") + esc(featured.title)) + "</a></h3><p class=\"lead\">") + esc(featured.summary)) + "</p><a class=\"gel small\" href=\"#/e/") + featured.id) + "\">Read it!</a>") if featured else "<p>No articles yet!</p>")) + "</div>") + "<div class=\"card side-box\"><h2>Explore by topic</h2>") + tagLinks(topTags)) + "<p class=\"hint\" style=\"margin-top:12px\">Know something worth sharing? <a href=\"#/new/article\">Write an entry</a> and give it to everyone!</p></div></div>"
    def pageBrowse(type, params):
        sort = params.get("sort") or ("title" if (type == "media") else "title")
        list = all().filter(lambda e: e.type == type)
        list.sort(byUpdated if (sort == "updated") else (lambda a, b: a.title.localeCompare(b.title)))
        head = (((((((((((((((("<h1 class=\"page\">" + PLURAL[type]) + "</h1><p class=\"muted\">") + list.length) + " ") + ("files" if (type == "media") else PLURAL[type].toLowerCase())) + ", all public domain!") + (" A lite is code or text files shared together, like a Gist: copy them, download them, or fork one to make it your own!" if (type == "lite") else "")) + "</p>") + "<div class=\"filters\"><label>Sort by <select id=\"sort\"><option value=\"title\"") + (" selected" if (sort == "title") else "")) + ">Title</option><option value=\"updated\"") + (" selected" if (sort == "updated") else "")) + ">Recently updated</option></select></label><a class=\"gel small green\" href=\"#/new/") + type) + "\">＋ Add ") + ADD_ONE[type]) + "</a></div>"
        body = (("<div class=\"media-grid\">" + list.map(tile).join("")) + "</div>") if (type == "media") else (("<div class=\"list\">" + list.map(lambda e: itemRow(e)).join("")) + "</div>")
        view.innerHTML = (("<div class=\"card\">" + head) + (body if list.length else "<div class=\"empty\">Nothing here yet! Be the first to add one!</div>")) + "</div>"
        @arrow
        def _cbs7ci_31(ev):
            location.hash = (("#/browse/" + type) + "?sort=") + ev.target.value
        $("sort").onchange = _cbs7ci_31
    def pageTag(tag):
        list = all().filter(lambda e: (e.tags or []).includes(tag)).sort(lambda a, b: a.title.localeCompare(b.title))
        view.innerHTML = ((((((("<div class=\"card\"><h1 class=\"page\">Tagged “" + esc(tag)) + "”</h1><p class=\"muted\">") + list.length) + " entr") + ("y" if (list.length == 1) else "ies")) + "!</p><div class=\"list\">") + list.map(lambda e: itemRow(e)).join("")) + "</div></div>"
    def pageSearch(q):
        $("q").value = q
        results = search(q)
        exact = byId.get(q.toLowerCase().trim().replace(regex("\\s+", "g"), "-"))
        view.innerHTML = (((("<div class=\"card\"><h1 class=\"page\">Search</h1><p class=\"muted\">" + ((((((results.length + " result") + ("" if (results.length == 1) else "s")) + " for “") + esc(q)) + "”!") if results.length else (("No results for “" + esc(q)) + "”!"))) + (((" You could <a href=\"#/new/article?title=" + encodeURIComponent(q.trim())) + "\">write an article about it</a>!") if ((not exact) and q.trim()) else "")) + "</p><div class=\"list\">") + results.map(lambda r: itemRow(r.e, q)).join("")) + "</div></div>"
    def pageEntry(id):
        e = byId.get(id)
        if not e:
            view.innerHTML = ((("<div class=\"card empty\"><h1 class=\"page\">No entry called “" + esc(id)) + "” yet!</h1><p>Would you like to <a href=\"#/new/article?id=") + encodeURIComponent(id)) + "\">write it</a>?</p></div>"
            return
        document.title = e.title + " - OpenDB"
        lite = liteSplit(e.body) if (e.type == "lite") else None
        top = ((((((((("<div class=\"crumbs\"><a href=\"#/browse/" + e.type) + "\">") + PLURAL[e.type]) + "</a> › ") + esc(e.title)) + "</div>") + "<h1 class=\"page\">") + esc(e.title)) + badge(e)) + "</h1>"
        head = ""
        if e.type == "paper":
            head = (((((((("<p class=\"authors\">" + esc((e.authors or []).join(", "))) + " · <span class=\"muted\">") + esc((e.categories or []).join(", "))) + " · ") + esc(e.created)) + "</span></p>") + "<div class=\"abstract\"><b>Abstract</b>") + esc(e.abstract)) + "</div>"
        else:
            head = (("<p class=\"lead\">" + esc(e.summary)) + "</p>") + ((("<p class=\"hint lite-forked\">Forked from " + inline(("[[" + e.fork) + "]]", {"order": []})) + "!</p>") if e.fork else "")
            if e.type == "media":
                const still = mediaKind(e) == "image"
                head += (((((((("<figure class=\"figure\">" + ((("<a href=\"" + esc(mediaSrc(e))) + "\" target=\"_blank\" rel=\"noopener\">") if still else "")) + mediaTag(e, mediaSrc(e), e.title)) + ("</a>" if still else "")) + "<figcaption>") + esc(e.mime or "")) + ((((" · " + e.width) + " × ") + e.height) if e.width else "")) + ((" · " + clock(e.duration)) if e.duration else "")) + (" · click to open full size" if still else "")) + "</figcaption></figure>"
        js(r"""const info = e.infobox && Object.keys(e.infobox).length ? '<div class="side-box infobox"><h2>' + esc(e.title) + '</h2><table>' + Object.entries(e.infobox).map(([k, v]) => '<tr><th>' + esc(k) + '</th><td>' + inline(v, { order: [] }) + '</td></tr>').join('') + '</table></div>' : '';""")
        declare info
        links = Array.from(backlinks.get(id) or []).map(lambda x: byId.get(x)).filter(Boolean)
        side = (((((((((((((((((info + (pdBox(publicDomainOf(e)) if publicDomainOf(e) else cc0Box)) + "<div class=\"side-box\"><div class=\"actions\">") + ((((("<a class=\"gel small\" href=\"" + esc(mediaSrc(e))) + "\" download=\"") + esc(e.id + extOf(e))) + "\">⬇ Download file</a>") if (e.type == "media") else "")) + ((("<button class=\"gel small\" id=\"lite-zip\">⬇ Download ZIP</button><a class=\"gel small green\" href=\"#/new/lite?fork=" + e.id) + "\" title=\"Make your own copy to change!\">⑂ Fork</a><button class=\"gel small plain\" id=\"lite-embed\">&lt;/&gt; Embed</button>") if lite else "")) + "<button class=\"gel small plain\" id=\"cite\">❝ Cite</button><button class=\"gel small plain\" id=\"dl-md\">⬇ .kd</button><button class=\"gel small plain\" id=\"dl-json\">⬇ JSON</button><a class=\"gel small plain\" href=\"#/edit/") + e.id) + "\">✎ Edit</a>") + ("<button class=\"gel small plain\" id=\"del-local\">🗑 Remove</button>" if e.local else (((((((("<a class=\"gel small plain\" href=\"https://github.com/" + REPO) + "/commits/") + BRANCH) + "/") + REPO_DIR) + "/entries/") + e.id) + ".kd\" target=\"_blank\" rel=\"noopener noreferrer\">🕘 History</a>"))) + "</div></div>") + ((("<div class=\"side-box\"><h2>Files</h2><ul class=\"lite-toc\">" + lite.files.map(lambda f, i: ((("<li><a href=\"#lite-file-" + i) + "\" data-scroll>") + esc(f.name)) + "</a></li>").join("")) + "</ul></div>") if (lite and (lite.files.length > 1)) else "")) + "<div class=\"side-box\"><h2>Tags</h2>") + tagLinks(e.tags)) + "<p class=\"hint\" style=\"margin-top:10px\">Created ") + esc(e.created)) + ((" · updated " + esc(e.updated)) if (e.updated and (e.updated != e.created)) else "")) + (("<br>By " + esc(e.authors.join(", "))) if (e.authors and (e.type != "paper")) else "")) + "</p></div>") + ((("<div class=\"side-box\"><h2>What links here</h2><ul>" + links.map(lambda l: ((("<li><a href=\"#/e/" + l.id) + "\">") + esc(l.title)) + "</a></li>").join("")) + "</ul></div>") if links.length else "")
        view.innerHTML = (((((((("<div class=\"entry\"><article class=\"card entry-main\">" + top) + head) + "<div class=\"kd-doc\">") + renderKd(lite.desc if lite else e.body, e)) + "</div>") + (("<div id=\"lite-preview\" class=\"lite-preview\"></div>" + liteFilesHtml(lite.files)) if lite else "")) + "</article><aside class=\"side\">") + side) + "</aside></div>"
        next(view.querySelector(".entry-main .kd-doc"))
        if lite:
            wireLiteButtons(view, lite.files)
            litePreview($("lite-preview"), lite.files, e.preview)
            $("lite-zip").onclick = lambda: downloadUrl(e.id + ".zip", URL.createObjectURL(zipFiles(lite.files)), True)
            @arrow
            def _cbs7ci_32():
                url = (location.href.split("#")[0] + "#/embed/") + e.id
                code = ((("<iframe src=\"" + url) + "\" title=\"") + esc(e.title)) + "\" width=\"100%\" height=\"420\" style=\"border:0;border-radius:12px\"></iframe>"
                modal(("Embed “" + e.title) + "”", ((((("<p class=\"hint\">Paste this into any web page to show the files there!</p><pre id=\"embed-code\">" + esc(code)) + "</pre><button class=\"gel small plain\" data-copy=\"embed-code\">Copy code</button><p class=\"hint\">Or share the link: <a href=\"") + esc(url)) + "\" target=\"_blank\" rel=\"noopener\">") + esc(url)) + "</a></p>")
            $("lite-embed").onclick = _cbs7ci_32
        $("cite").onclick = lambda: showCite(e)
        $("dl-md").onclick = lambda: download(e.id + ".kd", toKdFile(e), "text/plain")
        $("dl-json").onclick = lambda: download(e.id + ".json", JSON.stringify(clean(e), None, 2), "application/json")
        if $("del-local"):
            @arrow
            def _cbs7ci_33():
                if not confirm(("Remove \"" + e.title) + "\" from this device?"):
                    return
                local_ = local_.filter(lambda x: x.id != e.id)
                saveLocal()
                reindex()
                toast("Removed from this device!")
                location.hash = "#/mine"
            $("del-local").onclick = _cbs7ci_33
    # #/embed/<id>: just a lite's files (or an entry's text), for an <iframe> on another site
    def pageEmbed(id):
        e = byId.get(id)
        document.body.classList.add("odb-embed")
        if not e:
            view.innerHTML = ("<div class=\"card empty\">No entry called “" + esc(id)) + "”!</div>"
            return
        lite = liteSplit(e.body) if (e.type == "lite") else None
        full = (location.href.split("#")[0] + "#/e/") + e.id
        view.innerHTML = ((((("<div class=\"card lite-embed\"><div class=\"lite-embed-top\"><b>" + esc(e.title)) + "</b><a href=\"") + esc(full)) + "\" target=\"_blank\" rel=\"noopener\">Open in OpenDB ↗</a></div>") + (("<div id=\"lite-preview\" class=\"lite-preview\"></div>" + liteFilesHtml(lite.files)) if lite else (("<div class=\"kd-doc\">" + renderKd(e.body, e)) + "</div>"))) + "<p class=\"hint\">Public domain (CC0) on OpenDB!</p></div>"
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
        m = regex("\\.([a-z0-9]+)$", "i").exec(e.file or "")
        return ("." + m[1]) if m else (("." + e.ext) if e.ext else (MEDIA_EXT[e.mime] or ""))
    def clean(e):
        o = Object.assign({}, e)
        del o.local
        del o.dataUrl
        return o
    def showCite(e):
        year = String(e.created or today()).slice(0, 4)
        url = (location.href.split("#")[0] + "#/e/") + e.id
        authors = e.authors if (e.authors and e.authors.length) else ["OpenDB contributors"]
        bib = ((((((((((((("@" + ("misc" if (e.type == "paper") else "misc")) + "{opendb_") + e.id.replace(regex("-", "g"), "_")) + ",\n  title = {") + e.title) + "},\n  author = {") + authors.join(" and ")) + "},\n  year = {") + year) + "},\n  howpublished = {OpenDB},\n  url = {") + url) + "},\n  note = {Public domain (CC0 1.0)") + ((", " + (e.categories or []).join(", ")) if (e.type == "paper") else "")) + "}\n}"
        apa = ((((((authors.join(", ") + " (") + year) + "). ") + e.title) + (" [Preprint]" if (e.type == "paper") else (((" [" + (e.mime or "File")) + "]") if (e.type == "media") else ""))) + ". OpenDB. ") + url
        modal(("Cite “" + e.title) + "”", ((("<p class=\"hint\">Citing is a kindness, not a rule: CC0 means no credit is required!</p><b>BibTeX</b><pre id=\"bib\">" + esc(bib)) + "</pre><button class=\"gel small plain\" data-copy=\"bib\">Copy BibTeX</button><b>APA style</b><pre id=\"apa\">") + esc(apa)) + "</pre><button class=\"gel small plain\" data-copy=\"apa\">Copy APA</button>")
    # Every template, like Wikipedia's template pages, with how many entries use each one
    TPL_GROUPS = ["Maintenance", "Hatnotes", "Rights", "Inline tags"]
    tplUsers = lambda t: all().filter(lambda e: templatesIn(e).has(t)).sort(lambda a, b: a.title.localeCompare(b.title))
    tplUsage = lambda t: t.example or (("{{" + t.name) + "}}")
    def pageTemplates():
        document.title = "Templates - OpenDB"
        @arrow
        def _cbs7ci_35(g):
            @arrow
            def _cbs7ci_36(t):
                n = tplUsers(t).length
                return ((((((((("<a class=\"tpl-row\" href=\"#/template/" + tplSlug(t.name)) + "\"><code>") + esc(tplUsage(t))) + "</code><span>") + esc(t.hint)) + "</span><small>") + n) + " entr") + ("y" if (n == 1) else "ies")) + "</small></a>"
            return ((("<h2 class=\"tpl-group\">" + g) + "</h2><div class=\"tpl-list\">") + TEMPLATES.filter(lambda t: t.group == g).map(_cbs7ci_36).join("")) + "</div>"
        view.innerHTML = ("<div class=\"card\"><h1 class=\"page\">Templates</h1><p class=\"muted\">Little notices you can add to any entry, like on Wikipedia! Write the name in double curly braces on a line of its own, like <code>{{stub}}</code>, or right after a sentence for the inline tags! Click one to see every entry that has it!</p>" + TPL_GROUPS.map(_cbs7ci_35).join("")) + "</div>"
    def pageTemplate(name):
        t = findTpl(name)
        if not t:
            view.innerHTML = ("<div class=\"card empty\"><h1 class=\"page\">No template called “" + esc(name)) + "”!</h1><p><a href=\"#/templates\">See every template</a>!</p></div>"
            return
        document.title = ("{{" + t.name) + "}} - OpenDB"
        users = tplUsers(t)
        demo = ("The library holds over a million books." + tplUsage(t)) if (t.kind == "inline") else tplUsage(t)
        demoHtml = (("<p class=\"hint\">It puts this note in the sidebar, in place of the CC0 one:</p><div class=\"tpl-side-demo\">" + pdBox(tplContext(tplUsage(t).replace(regex("^\\{\\{|\\}\\}$", "g"), "")))) + "</div>") if (t.kind == "rights") else renderKd(demo, {"type": "article"})
        view.innerHTML = (((((((((((((((((("<div class=\"card\"><div class=\"crumbs\"><a href=\"#/templates\">Templates</a> › " + esc(t.name)) + "</div>") + "<h1 class=\"page\">{{") + esc(t.name)) + "}}</h1><p class=\"lead\">") + esc(t.hint)) + "</p>") + "<h2 class=\"tpl-group\">How to use it</h2><pre class=\"tpl-code\"><code>") + esc(tplUsage(t))) + "</code></pre>") + ((("<p class=\"hint\">These names work too: " + t.aliases.map(lambda a: ("<code>{{" + esc(a)) + "}}</code>").join(" ")) + "</p>") if t.aliases else "")) + "<h2 class=\"tpl-group\">What it looks like</h2><div class=\"kd-doc tpl-demo\">") + demoHtml) + "</div>") + "<h2 class=\"tpl-group\">Entries with this template (") + users.length) + ")</h2>") + ((("<div class=\"list\">" + users.map(lambda e: itemRow(e)).join("")) + "</div>") if users.length else "<div class=\"empty\">No entries have it right now!</div>")) + "</div>"
    def pageMine():
        list = local_.slice().sort(byUpdated)
        view.innerHTML = ("<div class=\"card\"><h1 class=\"page\">On this device</h1><p class=\"muted\">Entries you saved here but have not published yet! They show up in OpenDB for you right away, and nobody else can see them until they are published!</p>" + ((("<div class=\"filters\"><button class=\"gel small plain\" id=\"del-all\">🗑 Delete All</button></div><div class=\"list\">" + list.map(lambda e: itemRow(Object.assign({}, e, {"local": True}))).join("")) + "</div>") if list.length else "<div class=\"empty\">Nothing saved on this device! <a href=\"#/new/article\">Write something</a>!</div>")) + "</div>"
        if $("del-all"):
            @arrow
            def _cbs7ci_37():
                if not confirm(((("Delete all " + list.length) + " entr") + ("y" if (list.length == 1) else "ies")) + " saved on this device? Published entries are not affected, but this cannot be undone!"):
                    return
                local_ = []
                saveLocal()
                reindex()
                toast("Everything on this device was deleted!")
                pageMine()
            $("del-all").onclick = _cbs7ci_37
    # ---------- Contributing ----------
    def slug(s):
        return String(s or "").toLowerCase().normalize("NFKD").replace(regex("[̀-ͯ]", "g"), "").replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "").slice(0, 60)
    def yamlStr(v):
        s = String(v)
        return (("\"" + s.replace(regex("\"", "g"), "\\\"")) + "\"") if (regex("^[\\[\\]\"#]|:\\s|^\\s|\\s$", "").test(s) or (s == "")) else s
    def yamlList(a):
        return ("[" + (a or []).map(lambda x: String(x).replace(regex("[,\\[\\]]", "g"), " ").replace(regex("\\s+", "g"), " ").trim()).filter(Boolean).join(", ")) + "]"
    def toKdFile(e):
        # format: keydown-text tells Writeout and Bitbook this body is Keydown text (their own files hold HTML)!
        h = ["---", "format: keydown-text", "id: " + e.id, "type: " + e.type, "title: " + yamlStr(e.title), "summary: " + yamlStr(e.summary)]
        if e.type == "paper":
            h.push("abstract: " + yamlStr(String(e.abstract or "").replace(regex("\\s*\\n\\s*", "g"), " ")))
        h.push("tags: " + yamlList(e.tags))
        if e.type == "paper":
            h.push("categories: " + yamlList(e.categories))
        if e.fork:
            h.push("fork: " + e.fork)
        if e.preview and (e.preview != "auto"):
            h.push("preview: " + e.preview)
        h.push("created: " + e.created, "updated: " + (e.updated or e.created), "authors: " + yamlList(e.authors), "license: " + ("Public Domain" if publicDomainOf(e) else "CC0-1.0"))
        if e.type == "media":
            h.push("file: " + (e.file if (e.file and (not e.dataUrl)) else (("media/" + e.id) + extOf(e))), "mime: " + (e.mime or ""))
            if e.width:
                h.push("width: " + e.width, "height: " + e.height)
            if e.duration:
                h.push("duration: " + (Math.round(e.duration * 10) / 10))
        js(r"""Object.entries(e.infobox || {}).forEach(([k, v]) => h.push('infobox.' + String(k).replace(/[:\n]/g, ' ').trim() + ': ' + yamlStr(String(v).replace(/\n/g, ' '))));""")
        h.push("---")
        return ((h.join("\n") + "\n") + String(e.body or "").trim()) + "\n"
    def pageEditor(type, params, editId):
        base = byId.get(editId) if editId else None
        if editId and (not base):
            location.hash = "#/new/article?id=" + editId
            return
        type = base.type if base else (type if TYPES[type] else "article")
        d = JSON.parse(JSON.stringify(base)) if base else {"id": params.get("id") or slug(params.get("title") or ""), "type": type, "title": params.get("title") or (params.get("id").replace(regex("-", "g"), " ").replace(regex("^.", ""), lambda c: c.toUpperCase()) if params.get("id") else ""), "summary": "", "body": "", "tags": [], "authors": [], "categories": [], "abstract": "", "infobox": {}, "created": today()}
        # ⑂ Fork: a copy of someone's lite to change and share again (it remembers where it came from)
        forkOf = byId.get(params.get("fork")) if ((not base) and params.get("fork")) else None
        if forkOf and (forkOf.type == "lite"):
            type = "lite"
            let n = forkOf.id + "-fork"
            let k = 2
            while byId.has(n):
                js(r"""n = forkOf.id + '-fork-' + k++;""")
            Object.assign(d, {"id": n, "type": "lite", "title": forkOf.title + " (fork)", "summary": forkOf.summary or "", "body": forkOf.body or "", "tags": (forkOf.tags or []).slice(), "fork": forkOf.id})
        liteFiles = []
        if type == "lite":
            const sp = liteSplit(d.body)
            d.body = sp.desc
            liteFiles = sp.files
        if not liteFiles.length:
            liteFiles = [{"name": "", "code": ""}]
        idTouched = not (not ((base or params.get("id")) or forkOf))
        js(r"""const infoboxText = Object.entries(d.infobox || {}).map(([k, v]) => k + ': ' + v).join('\n');""")
        declare infoboxText
        view.innerHTML = ((((((((((((((((((((((((((((((((((((((((((((((((("<div class=\"editor\"><div class=\"card form\" id=\"form\">" + "<h1 class=\"page\">") + ((("Edit “" + esc(base.title)) + "”") if base else "Contribute")) + "</h1>") + ((((("<p class=\"hint lite-forked\">You are forking <a href=\"#/e/" + forkOf.id) + "\">") + esc(forkOf.title)) + "</a>: change anything, then save or publish it as your own lite!</p>") if forkOf else "")) + ("" if base else (("<div class=\"seg\" id=\"types\">" + Object.keys(TYPES).map(lambda t: ((((("<button type=\"button\" data-type=\"" + t) + "\" class=\"") + ("on" if (t == type) else "")) + "\">") + TYPES[t]) + "</button>").join("")) + "</div>"))) + "<label class=\"field\">Title<input id=\"f-title\" maxlength=\"140\" value=\"") + esc(d.title)) + "\"></label>") + "<label class=\"field\">Address <small>(lowercase letters, numbers and dashes; this becomes the link #/e/…)</small><input id=\"f-id\" maxlength=\"60\" value=\"") + esc(d.id)) + "\"") + (" disabled" if base else "")) + "></label>") + "<label class=\"field\">One-sentence summary<input id=\"f-summary\" maxlength=\"300\" value=\"") + esc(d.summary)) + "\"></label>") + "<div id=\"media-fields\" hidden><label class=\"field\">File <small>(pictures: PNG, JPEG, SVG, WebP or GIF up to 2 MB; music: MP3, OGG or WAV; videos: MP4, MOV or MKV, up to 20 MB)</small><input id=\"f-file\" type=\"file\" accept=\"image/*,audio/*,video/*,.mp3,.ogg,.wav,.mp4,.mov,.mkv\"></label><p class=\"hint\" id=\"file-info\"></p></div>") + "<div id=\"paper-fields\" hidden><label class=\"field\">Abstract<textarea id=\"f-abstract\">") + esc(d.abstract)) + "</textarea></label>") + "<label class=\"field\">Categories <small>(comma separated, arXiv style like cs.PL, math.NT, q-bio.PE)</small><input id=\"f-categories\" value=\"") + esc((d.categories or []).join(", "))) + "\"></label></div>") + "<label class=\"field\">") + ("Full text" if (type == "paper") else ("Description" if ((type == "media") or (type == "lite")) else "Article"))) + " <small>(<a href=\"#\" id=\"kd-guide\">Keydown</a>: # Heading, ## Subheading, **bold**, *italic*, * list item, #G#chip#, =B=orb=B=, $math$, $$display math$$, [[other-entry]] links, [text](https://example.com) web links, ![caption](media:file-id), footnotes [^1], <a href=\"#/templates\" target=\"_blank\">templates</a> like {{stub}})</small><textarea id=\"f-body\" class=\"body\">") + esc(d.body)) + "</textarea></label>") + "<div class=\"actions\"><button type=\"button\" class=\"gel small plain\" id=\"add-math\" title=\"Build an equation with buttons, no LaTeX needed!\">Σ Insert math</button><span class=\"hl-wrap\"><button type=\"button\" class=\"gel small plain\" id=\"add-hl\" aria-haspopup=\"true\" aria-expanded=\"false\" title=\"Highlights and the Bubble Chip cousins, with a preview of every color!\">🖍 Highlight</button></span><button type=\"button\" class=\"gel small plain\" id=\"add-tpl\" title=\"Stub notices, citation needed, file improvement and more!\">⚑ Add a template</button><button type=\"button\" class=\"gel small plain\" id=\"open-file\" title=\"An OpenDB entry, a Writeout document or a Bitbook note!\">📂 Open .kd / .kn</button><input type=\"file\" id=\"f-open\" accept=\".kd,.kn,.md,.txt\" hidden></div>") + "<div id=\"lite-fields\" hidden><p class=\"field-title\">Files <small>(code or any text: give each one a name with its ending, like hello.js, style.css or water.gdshader)</small></p><div id=\"lite-list\" class=\"lite-edit-list\"></div>") + "<label class=\"field\">Preview <small>(what runs on the lite’s page: a web page, CSS, Svelte, a Python terminal, a Zonerider scene, a Godot shader or Keydown)</small><select id=\"f-preview\">") + PREVIEW_CHOICES.map(lambda c: ((((("<option value=\"" + c[0]) + "\"") + (" selected" if ((d.preview or "auto") == c[0]) else "")) + ">") + c[1]) + "</option>").join("")) + "</select></label>") + "<div class=\"actions\"><button type=\"button\" class=\"gel small plain\" id=\"lite-add\">＋ Add a file</button><button type=\"button\" class=\"gel small plain\" id=\"lite-open\">📂 Add files from this device</button><input type=\"file\" id=\"lite-pick\" multiple hidden></div></div>") + "<label class=\"field\">Tags <small>(comma separated)</small><input id=\"f-tags\" value=\"") + esc((d.tags or []).join(", "))) + "\"></label>") + "<label class=\"field\">Authors <small>(comma separated; any name you like, or leave it empty)</small><input id=\"f-authors\" value=\"") + esc((d.authors or []).join(", "))) + "\"></label>") + "<label class=\"field\">Infobox <small>(optional, one “Label: value” per line)</small><textarea id=\"f-infobox\" style=\"min-height:70px\">") + esc(infoboxText)) + "</textarea></label>") + "<label class=\"check\"><input type=\"checkbox\" id=\"f-cc0\"><span>I dedicate this ") + ("change" if base else "entry")) + " to the public domain under <a href=\"https://creativecommons.org/publicdomain/zero/1.0/\" target=\"_blank\" rel=\"noopener noreferrer\">CC0 1.0</a>, and I made it myself or it is already in the public domain!</span></label>") + "<ul class=\"problems\" id=\"problems\"></ul>") + "<div class=\"actions\"><button class=\"gel green\" id=\"save-local\">💾 Save on this device</button><button class=\"gel\" id=\"publish\">🌐 Publish for everyone</button><button class=\"gel plain\" id=\"dl-file\">⬇ Download file</button></div>") + "<p class=\"hint\">Saving keeps it on this device and shows it in OpenDB for you right away! Publishing proposes it to the public repository, where a maintainer reviews it before everyone can see it!</p>") + "</div><div class=\"card preview-card\"><p class=\"muted\" style=\"margin-bottom:8px\">Live preview</p><div id=\"preview\"></div><div id=\"lite-live\" class=\"lite-preview\"></div></div></div>"
        get = lambda id: $(id).value
        list = lambda id: get(id).split(",").map(lambda s: s.trim()).filter(Boolean)
        file = {"dataUrl": base.dataUrl or None, "mime": base.mime, "width": base.width, "height": base.height, "duration": base.duration, "ext": base.ext, "file": base.file} if (base and (base.type == "media")) else None
        def current():
            info = {}
            @arrow
            def _cbs7ci_38(l):
                m = regex("^\\s*([^:]+):\\s*(.+)$", "").exec(l)
                if m:
                    info[m[1].trim()] = m[2].trim()
            get("f-infobox").split("\n").forEach(_cbs7ci_38)
            e = {"id": get("f-id").trim(), "type": type, "title": get("f-title").trim(), "summary": get("f-summary").trim(), "body": get("f-body"), "tags": list("f-tags"), "authors": list("f-authors"), "infobox": info, "created": d.created or today(), "updated": today(), "license": "Public Domain" if regex("\\{\\{\\s*(public[ -]?domain|pd)\\s*(\\|[^{}]*)?\\}\\}", "i").test(get("f-body")) else "CC0-1.0"}
            if type == "paper":
                e.abstract = get("f-abstract").trim()
                e.categories = list("f-categories")
            if type == "lite":
                e.body = liteJoin(get("f-body"), liteUsed())
                if d.fork:
                    e.fork = d.fork
                if get("f-preview") != "auto":
                    e.preview = get("f-preview")
            if (type == "media") and file:
                Object.assign(e, {"mime": file.mime, "width": file.width, "height": file.height}, {"duration": file.duration} if file.duration else {}, {"ext": file.ext} if file.ext else {}, {"dataUrl": file.dataUrl} if file.dataUrl else {}, {"file": file.file} if file.file else {})
            return e
        def problems(e, publishing):
            p = []
            if not e.title:
                p.push("Add a title!")
            if not regex("^[a-z0-9]+(-[a-z0-9]+)*$", "").test(e.id):
                p.push("The address can only use lowercase letters, numbers and single dashes!")
            elif (not base) and byId.has(e.id):
                p.push(("Another entry already uses the address “" + e.id) + "”!")
            if not e.summary:
                p.push("Add a one-sentence summary!")
            if (type == "paper") and (not e.abstract):
                p.push("Papers need an abstract!")
            if (type == "media") and (not (e.dataUrl or e.file)):
                p.push("Choose a file to share!")
            if (type == "article") and (e.body.trim().length < 40):
                p.push("Write a little more of the article (at least a couple of sentences)!")
            if type == "lite":
                const fl = liteUsed()
                const names = new Set()
                if not fl.length:
                    p.push("Add at least one file!")
                @arrow
                def _cbs7ci_39(f):
                    const n = f.name.trim()
                    if not n:
                        p.push("Every file needs a name, like hello.js!")
                    elif not regex("^[^\\/\\\\:*?\"<>|]+$", "").test(n):
                        p.push(("The file name “" + n) + "” has a character that file names cannot use!")
                    elif names.has(n.toLowerCase()):
                        p.push(("Two files are called “" + n) + "”!")
                    names.add(n.toLowerCase())
                    if not f.code.trim():
                        p.push(("“" + (n or "A file")) + "” is empty!")
                fl.forEach(_cbs7ci_39)
            if not $("f-cc0").checked:
                p.push("Tick the public domain (CC0) box: everything in OpenDB is free for everyone!")
            # an entry that is already on GitHub keeps its file when only the words change, so there is nothing to choose again! A brand new entry (or one only saved here) still needs its file included
            if ((publishing and (type == "media")) and (not e.dataUrl)) and (not ((base and (not base.local)) and e.file)):
                p.push("Choose the file again so it can be included!")
            return p
        def preview():
            e = current()
            fake = Object.assign({}, e, {"local": True})
            img = (("<figure class=\"figure\">" + mediaTag(e, e.dataUrl or mediaSrc(e), e.title or "")) + "</figure>") if ((type == "media") and (e.dataUrl or e.file)) else ""
            head = ((("<p class=\"authors\">" + esc(e.authors.join(", "))) + "</p>") + ((("<div class=\"abstract\"><b>Abstract</b>" + esc(e.abstract)) + "</div>") if e.abstract else "")) if (type == "paper") else (("<p class=\"lead\">" + esc(e.summary)) + "</p>")
            $("preview").innerHTML = (((((((("<h1 class=\"page\">" + esc(e.title or "Untitled")) + badge(fake)) + "</h1>") + head) + img) + "<div class=\"kd-doc\">") + renderKd(get("f-body") if (type == "lite") else e.body, e)) + "</div>") + (liteFilesHtml(liteUsed(), True) if (type == "lite") else "")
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
            @arrow
            def _cbs7ci_40():
                box = $("lite-live")
                if not box:
                    return
                files = liteUsed().filter(lambda f: f.name) if (type == "lite") else []
                choice = get("f-preview") if $("f-preview") else "auto"
                key = JSON.stringify([files, choice])
                if key == liveKey:
                    return
                liveKey = key
                const k = window.LitePreview.auto(files, choice) if (window.LitePreview and files.length) else None
                if not k:
                    box.innerHTML = ""
                    return
                window.LitePreview.mount(box, files, k)
            liveT = setTimeout(_cbs7ci_40, 700)
        # Lite files: a name and a box of text each, as many as you like
        def liteUsed():
            return liteFiles.filter(lambda f: f.name.trim() or f.code.trim()).map(lambda f: {"name": f.name.trim(), "code": f.code})
        def drawLite():
            $("lite-list").innerHTML = liteFiles.map(lambda f, i: ((((((((((((((((("<div class=\"lite-edit\" data-i=\"" + i) + "\"><div class=\"lite-edit-head\"><input class=\"lite-fname\" placeholder=\"name.ext (like hello.js)\" maxlength=\"80\" value=\"") + esc(f.name)) + "\" aria-label=\"File ") + (i + 1)) + " name\">") + "<span class=\"lite-lang\">") + esc(liteLang(f.name))) + "</span><button type=\"button\" class=\"gel small plain lite-del\"") + (" disabled" if (liteFiles.length < 2) else "")) + " aria-label=\"Remove file ") + (i + 1)) + "\">Remove</button></div>") + "<textarea class=\"lite-fcode\" spellcheck=\"false\" aria-label=\"File ") + (i + 1)) + " contents\" placeholder=\"Paste or type the file here!\">") + esc(f.code)) + "</textarea></div>").join("")
        @arrow
        def _cbs7ci_41(ev):
            row = ev.target.closest(".lite-edit")
            if not row:
                return
            f = liteFiles[+row.dataset.i]
            if ev.target.classList.contains("lite-fname"):
                f.name = ev.target.value
                row.querySelector(".lite-lang").textContent = liteLang(f.name)
            elif ev.target.classList.contains("lite-fcode"):
                f.code = ev.target.value
        $("lite-list").addEventListener("input", _cbs7ci_41)
        # Tab types a tab in a file (Escape first, then Tab, moves on like everywhere else)
        liteEsc = False
        @arrow
        def _cbs7ci_42(ev):
            if not ev.target.classList.contains("lite-fcode"):
                return
            if ev.key == "Escape":
                liteEsc = True
                return
            if ((ev.key == "Tab") and (not ev.shiftKey)) and (not liteEsc):
                ev.preventDefault()
                ev.target.setRangeText("\t", ev.target.selectionStart, ev.target.selectionEnd, "end")
                ev.target.dispatchEvent(new Event("input", {"bubbles": True}))
            liteEsc = False
        $("lite-list").addEventListener("keydown", _cbs7ci_42)
        @arrow
        def _cbs7ci_43(ev):
            b = ev.target.closest(".lite-del")
            if (not b) or (liteFiles.length < 2):
                return
            liteFiles.splice(+b.closest(".lite-edit").dataset.i, 1)
            drawLite()
            preview()
        $("lite-list").addEventListener("click", _cbs7ci_43)
        @arrow
        def _cbs7ci_44():
            liteFiles.push({"name": "", "code": ""})
            drawLite()
            const all = $("lite-list").querySelectorAll(".lite-fname")
            all[all.length - 1].focus()
        $("lite-add").onclick = _cbs7ci_44
        $("lite-open").onclick = lambda: $("lite-pick").click()
        @arrow
        def _cbs7ci_45(ev):
            picked = Array.from(ev.target.files or [])
            ev.target.value = ""
            big = picked.filter(lambda f: f.size > (512 * 1024))
            if big.length:
                toast(big.map(lambda f: f.name).join(", ") + " is over 512 KB, so it was left out!")
            @arrow
            def _cbs7ci_46(got):
                if not got.length:
                    return
                if ((liteFiles.length == 1) and (not liteFiles[0].name)) and (not liteFiles[0].code):
                    liteFiles = []
                liteFiles = liteFiles.concat(got)
                if not get("f-title"):
                    $("f-title").value = got[0].name.replace(regex("\\.[^.]+$", ""), "").replace(regex("[-_]+", "g"), " ")
                    if not idTouched:
                        $("f-id").value = slug(get("f-title"))
                drawLite()
                preview()
                toast(((("Added " + got.length) + " file") + ("" if (got.length == 1) else "s")) + "!")
            Promise.all(picked.filter(lambda f: f.size <= (512 * 1024)).map(lambda f: f.text().then(lambda code: {"name": f.name, "code": code}))).then(_cbs7ci_46)
        $("lite-pick").onchange = _cbs7ci_45
        @arrow
        def _cbs7ci_47(ev):
            if (ev.target.id == "f-title") and (not idTouched):
                $("f-id").value = slug(get("f-title"))
            if ev.target.id == "f-id":
                idTouched = True
            $("problems").innerHTML = ""
            preview()
        $("form").addEventListener("input", _cbs7ci_47)
        if $("types"):
            @arrow
            def _cbs7ci_48(ev):
                b = ev.target.closest("[data-type]")
                if not b:
                    return
                type = b.dataset.type
                history.replaceState(None, "", "#/new/" + type)
                $("types").querySelectorAll("button").forEach(lambda x: x.classList.toggle("on", x == b))
                $("form").querySelector("#f-body").closest("label").firstChild.textContent = ("Full text" if (type == "paper") else ("Description" if ((type == "media") or (type == "lite")) else "Article")) + " "
                syncType()
            $("types").onclick = _cbs7ci_48
        @arrow
        def _cbs7ci_49(ev):
            f = ev.target.files[0]
            if not f:
                return
            ext = (regex("\\.([a-z0-9]+)$", "i").exec(f.name) or [])[1] or ""
            mime = (f.type or EXT_MIME[ext.toLowerCase()]) or "application/octet-stream"
            kind = mediaKind({"mime": mime, "file": f.name})
            if (kind == "image") and (not regex("^image\\/", "").test(mime)):
                toast("Pick a picture, a song (MP3, OGG, WAV) or a video (MP4, MOV, MKV)!")
                ev.target.value = ""
                return
            limit = 2 if (kind == "image") else 20
            if f.size > ((limit * 1024) * 1024):
                toast(("That file is over " + limit) + " MB! Try a smaller one!")
                ev.target.value = ""
                return
            @arrow
            def _cbs7ci_50(extra, info):
                file = Object.assign({"dataUrl": playable(r.result), "mime": mime, "ext": ext.toLowerCase() or undefined}, extra)
                $("file-info").textContent = ((f.name + " · ") + (((f.size / 1048576).toFixed(1) + " MB") if (f.size > (1024 * 1024)) else (Math.round(f.size / 1024) + " KB"))) + ((" · " + info) if info else "")
                if not get("f-title"):
                    $("f-title").value = f.name.replace(regex("\\.[^.]+$", ""), "").replace(regex("[-_]+", "g"), " ")
                    if not idTouched:
                        $("f-id").value = slug(get("f-title"))
                preview()
            done = _cbs7ci_50
            # a .mov is usually MP4 inside: Chrome only plays it when it is called MP4 (the file keeps its .mov name)
            playable = lambda url: url.replace(regex("^data:video\\/quicktime", ""), "data:video/mp4") if (mime == "video/quicktime") else url
            r = new FileReader()
            @arrow
            def _cbs7ci_51():
                if kind == "image":
                    const img = new Image()
                    img.onload = lambda: done({"width": img.naturalWidth, "height": img.naturalHeight}, (img.naturalWidth + " × ") + img.naturalHeight)
                    @arrow
                    def _cbs7ci_52():
                        toast("That file could not be read as an image!")
                    img.onerror = _cbs7ci_52
                    img.src = r.result
                    return
                # music and videos: read the length (and a video's size) from the file itself
                el = document.createElement(kind)
                el.preload = "metadata"
                @arrow
                def _cbs7ci_53():
                    extra = {"duration": (Math.round(el.duration * 10) / 10) if isFinite(el.duration) else undefined}
                    if (kind == "video") and el.videoWidth:
                        extra.width = el.videoWidth
                        extra.height = el.videoHeight
                    done(extra, (clock(extra.duration) if extra.duration else "") + ((((" · " + extra.width) + " × ") + extra.height) if extra.width else ""))
                el.onloadedmetadata = _cbs7ci_53
                # some browsers cannot play every format (Safari and MKV, for example): it is still shared, just without its length
                @arrow
                def _cbs7ci_54():
                    done({}, "this browser cannot play it, but it can still be shared")
                el.onerror = _cbs7ci_54
                el.src = playable(r.result)
            r.onload = _cbs7ci_51
            r.readAsDataURL(f)
        $("f-file").onchange = _cbs7ci_49
        def showProblems(p):
            $("problems").innerHTML = p.map(lambda x: ("<li>" + esc(x)) + "</li>").join("")
            if p.length:
                $("problems").scrollIntoView({"block": "center", "behavior": "smooth"})
            return not p.length
        @arrow
        def _cbs7ci_55():
            if (typeof(window.kdMathBox)) != "function":
                toast("The equation box could not load!")
                return
            box = $("f-body")
            s0 = box.selectionStart
            s1 = box.selectionEnd
            @arrow
            def _cbs7ci_56(tex, display):
                piece = (("\n$$" + tex) + "$$\n") if display else (("$" + tex) + "$")
                box.setRangeText(piece, s0, s1, "end")
                box.focus()
                preview()
            window.kdMathBox({"display": False, "onDone": _cbs7ci_56})
        $("add-math").onclick = _cbs7ci_55
        # Open any .kd or .kn file: OpenDB entries, Writeout documents and Bitbook notes all fill the form!
        $("open-file").onclick = lambda: $("f-open").click()
        @arrow
        def _cbs7ci_57(ev):
            f = ev.target.files[0]
            ev.target.value = ""
            if not f:
                return
            if not window.kdDoc:
                toast("The file reader could not load!")
                return
            @arrow
            def _cbs7ci_58(text):
                x = window.kdDoc.toEntry(text)
                if (((not base) and TYPES[x.type]) and (x.type != type)) and $("types"):
                    $("types").querySelector(("[data-type=\"" + x.type) + "\"]").click()
                @arrow
                def _cbs7ci_59(id, v):
                    if ((v != undefined) and (v is not null)) and (v != ""):
                        $(id).value = v.join(", ") if Array.isArray(v) else String(v)
                set = _cbs7ci_59
                set("f-title", x.title)
                if (not base) and regex("^[a-z0-9]+(-[a-z0-9]+)*$", "").test(String(x.id or "")):
                    $("f-id").value = x.id
                    idTouched = True
                elif ((not base) and (not idTouched)) and x.title:
                    $("f-id").value = slug(x.title)
                set("f-summary", x.summary)
                set("f-body", x.body)
                set("f-tags", x.tags)
                set("f-authors", x.authors)
                if type == "paper":
                    set("f-abstract", x.abstract)
                    set("f-categories", x.categories)
                if x.infobox and Object.keys(x.infobox).length:
                    js(r"""$('f-infobox').value = Object.entries(x.infobox).map(([k, v]) => k + ': ' + v).join('\n');""")
                $("problems").innerHTML = ""
                preview()
                toast(("Opened " + f.name) + "!")
            f.text().then(_cbs7ci_58, lambda: toast("That file could not be read!"))
        $("f-open").onchange = _cbs7ci_57
        # Highlight: every Annotate style that Keydown can write, and the Bubble Chip cousins, each in a dropdown of its colors
        @arrow
        def _cbs7ci_60(ev):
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
            pop.innerHTML = "<p class=\"hint\">Pick a style, then a color! It wraps the text you selected (or adds a sample to change)!</p>" + groups.map(lambda g: ((("<div class=\"hl-group\"><b>" + esc(g.name)) + "</b>") + g.cats.map(lambda c, ci: (((((("<details class=\"hl-cat\"><summary><span class=\"hl-cat-name\">" + esc(c.name)) + "</span><span class=\"hl-cat-peek\" aria-hidden=\"true\">") + hlPreview(c.items[Math.min(c.items.length - 1, 9)])) + "</span></summary>") + "<div class=\"hl-colors\">") + c.items.map(lambda d: ((((((("<button type=\"button\" class=\"hl-color\" data-o=\"" + esc(d.o)) + "\" data-c=\"") + esc(d.c)) + "\" title=\"") + esc((c.name + ": ") + hlColor(d))) + "\">") + hlPreview(d)) + "</button>").join("")) + "</div></details>").join("")) + "</div>").join("")
            $("add-hl").parentElement.appendChild(pop)
            $("add-hl").setAttribute("aria-expanded", "true")
            @arrow
            def _cbs7ci_61(e):
                e.stopPropagation()
                b = e.target.closest(".hl-color")
                if not b:
                    return
                picked = box.value.slice(s0, s1)
                inner = picked or hlColor({"o": b.dataset.o})
                box.setRangeText((b.dataset.o + inner) + b.dataset.c, s0, s1, "end")
                box.focus()
                box.setSelectionRange(s0 + b.dataset.o.length, (s0 + b.dataset.o.length) + inner.length)
                closeHl()
                preview()
            pop.onclick = _cbs7ci_61
        $("add-hl").onclick = _cbs7ci_60
        def closeHl():
            pop = document.getElementById("hl-pop")
            if pop:
                pop.remove()
            if $("add-hl"):
                $("add-hl").setAttribute("aria-expanded", "false")
        @arrow
        def _cbs7ci_62(e):
            if (not e.target.closest) or (not e.target.closest("#hl-pop")):
                closeHl()
        document.addEventListener("click", _cbs7ci_62)
        @arrow
        def _cbs7ci_63(e):
            if (e.key == "Escape") and document.getElementById("hl-pop"):
                closeHl()
                $("add-hl").focus()
        document.addEventListener("keydown", _cbs7ci_63)
        # Templates: maintenance boxes go at the top, the stub note at the bottom, the rest where the cursor is
        @arrow
        def _cbs7ci_64():
            box = $("f-body")
            s0 = box.selectionStart
            s1 = box.selectionEnd
            modal("Add a template", (("<p class=\"hint\">Pick a notice to add to this " + {"article": "article", "media": "file", "paper": "paper", "lite": "lite"}[type]) + "! Things after a <code>|</code> are details you can change!</p>") + TPL_GROUPS.map(lambda g: ((("<b class=\"tpl-pick-group\">" + g) + "</b><div class=\"tpl-picks\">") + TEMPLATES.filter(lambda t: t.group == g).map(lambda t: ((((("<button type=\"button\" class=\"tpl-pick\" data-tpl=\"" + esc(t.name)) + "\"><code>") + esc(tplUsage(t))) + "</code><span>") + esc(t.hint)) + "</span></button>").join("")) + "</div>").join(""))
            @arrow
            def _cbs7ci_65(ev):
                b = ev.target.closest("[data-tpl]")
                if not b:
                    return
                t = findTpl(b.dataset.tpl)
                text = tplUsage(t)
                v = box.value
                if t.kind == "inline":
                    box.setRangeText(text, s0, s1, "end")
                elif t.where == "end":
                    box.value = ((v.replace(regex("\\s+$", ""), "") + ("\n\n" if v.trim() else "")) + text) + "\n"
                elif (t.kind == "hatnote") or (t.name == "expand"):
                    const before = v.slice(0, s0)
                    const after = v.slice(s1)
                    box.setRangeText((("\n" if (before and (not before.endsWith("\n"))) else "") + text) + ("" if after.startsWith("\n") else "\n"), s0, s1, "end")
                else:
                    box.value = ((text + "\n") + ("\n" if (v and (not regex("^\\{\\{", "").test(v))) else "")) + v
                $("modal").hidden = True
                box.focus()
                preview()
            $("modal-body").onclick = _cbs7ci_65
        $("add-tpl").onclick = _cbs7ci_64
        @arrow
        def _cbs7ci_66(ev):
            ev.preventDefault()
            modal("Keydown guide", ((("<p class=\"hint\">Keydown is the formatting language of Radii Office! Wrap text in a trigger to style it! OpenDB adds $LaTeX$ math, [[wiki links]], media and footnotes on top!</p><div class=\"kd-doc\">" + EXTRAS_GUIDE()) + window.kdBuildGuideHTML()) + "</div>") if ((typeof(window.kdBuildGuideHTML)) == "function") else "The Keydown guide could not load!")
        $("kd-guide").onclick = _cbs7ci_66
        @arrow
        def _cbs7ci_67():
            e = current()
            if not showProblems(problems(e, False)):
                return
            if e.dataUrl and (e.dataUrl.length > 3500000):
                toast("That file is too big to keep on this device! Publish it or download it instead!")
                return
            local_ = local_.filter(lambda x: x.id != e.id).concat([e])
            if not saveLocal():
                return
            reindex()
            toast("Saved on this device!")
            location.hash = "#/e/" + e.id
        $("save-local").onclick = _cbs7ci_67
        @arrow
        def _cbs7ci_68():
            e = current()
            if not showProblems(problems(e, False)):
                return
            download(e.id + ".kd", toKdFile(e), "text/plain")
            if e.dataUrl:
                downloadUrl(e.id + extOf(e), e.dataUrl)
        $("dl-file").onclick = _cbs7ci_68
        @arrow
        def _cbs7ci_69():
            e = current()
            if not showProblems(problems(e, True)):
                return
            publish(e, (not (not base)) and (not base.local))
        $("publish").onclick = _cbs7ci_69
        syncType()
    # Publishing: GitHub opens with the new file filled in, ready to propose as a change!
    def publish(e, existing):
        md = toKdFile(e)
        entriesUrl = (((((((("https://github.com/" + REPO) + "/new/") + BRANCH) + "/") + REPO_DIR) + "/entries?filename=") + encodeURIComponent(e.id + ".kd")) + "&value=") + encodeURIComponent(md)
        editUrl = ((((((("https://github.com/" + REPO) + "/edit/") + BRANCH) + "/") + REPO_DIR) + "/entries/") + e.id) + ".kd"
        uploadMedia = ((((("https://github.com/" + REPO) + "/upload/") + BRANCH) + "/") + REPO_DIR) + "/media"
        uploadEntries = ((((("https://github.com/" + REPO) + "/upload/") + BRANCH) + "/") + REPO_DIR) + "/entries"
        short = entriesUrl.length < 7500
        let steps
        if existing:
            steps = ("<ol><li>Your new version is copied below (and to your clipboard)!</li><li><a href=\"" + editUrl) + "\" target=\"_blank\" rel=\"noopener noreferrer\">Open the entry on GitHub</a>, select everything in the editor and paste!</li><li>Choose “Propose changes”. A maintainer reviews it, and then it is live for everyone!</li></ol>"
            if (e.type == "media") and e.dataUrl:
                downloadUrl(e.id + extOf(e), e.dataUrl)
                steps = steps.replace("</ol>", ((("<li>You chose a new file, so <b>" + esc(e.id + extOf(e))) + "</b> was downloaded too: <a href=\"") + uploadMedia) + "\" target=\"_blank\" rel=\"noopener noreferrer\">upload it to the media folder</a> (it replaces the old one)!</li></ol>")
            copy(md)
        elif e.type == "media":
            download(e.id + ".kd", md, "text/plain")
            downloadUrl(e.id + extOf(e), e.dataUrl)
            steps = ((((((((((("<ol><li>Two files were downloaded: <b>" + esc(e.id + extOf(e))) + "</b> (the file) and <b>") + esc(e.id)) + ".kd</b> (its description)!</li><li><a href=\"") + uploadMedia) + "\" target=\"_blank\" rel=\"noopener noreferrer\">Upload ") + esc(e.id + extOf(e))) + " to the media folder</a> and choose “Propose changes”!</li><li>Then <a href=\"") + uploadEntries) + "\" target=\"_blank\" rel=\"noopener noreferrer\">upload ") + esc(e.id)) + ".kd to the entries folder</a> the same way!</li></ol>"
        elif short:
            window.open(entriesUrl, "_blank", "noopener")
            steps = ("<ol><li>GitHub opened in a new tab with your entry already filled in! (<a href=\"" + entriesUrl) + "\" target=\"_blank\" rel=\"noopener noreferrer\">Open it again</a>)</li><li>Sign in if asked, then choose “Propose changes”!</li><li>A maintainer reviews it, and then it is live for everyone!</li></ol>"
        else:
            download(e.id + ".kd", md, "text/plain")
            steps = ((("<ol><li>Your entry is long, so it was downloaded as <b>" + esc(e.id)) + ".kd</b>!</li><li><a href=\"") + uploadEntries) + "\" target=\"_blank\" rel=\"noopener noreferrer\">Upload it to the entries folder on GitHub</a> and choose “Propose changes”!</li></ol>"
        local_ = local_.filter(lambda x: x.id != e.id).concat([e])
        saveLocal()
        reindex()
        modal(("Publish “" + e.title) + "”", ((("<p>Thank you for giving this to everyone!</p>" + steps) + "<p class=\"hint\">It is also saved on this device, so you can see it right away! You need a free GitHub account to propose changes!</p><b>The entry file</b><pre id=\"md-out\">") + esc(md)) + "</pre><button class=\"gel small plain\" data-copy=\"md-out\">Copy file</button>")
    # ---------- Helpers ----------
    def download(name, text, type):
        downloadUrl(name, URL.createObjectURL(new Blob([text], {"type": type + ";charset=utf-8"})), True)
    def downloadUrl(name, url, revoke):
        a = document.createElement("a")
        a.href = url
        a.download = name
        document.body.appendChild(a)
        a.click()
        a.remove()
        if revoke:
            setTimeout(lambda: URL.revokeObjectURL(url), 4000)
    def copy(text):
        try:
            @arrow
            def _cbs7ci_70():
                pass
            navigator.clipboard.writeText(text).then(lambda: toast("Copied!"), _cbs7ci_70)
        except Exception as e:
            # the text is shown to copy by hand
            pass
    def modal(title, html):
        $("modal-title").textContent = title
        $("modal-body").innerHTML = html
        $("modal").hidden = False
    @arrow
    def _cbs7ci_71():
        $("modal").hidden = True
    $("modal-x").onclick = _cbs7ci_71
    @arrow
    def _cbs7ci_72(ev):
        if ev.target.id == "modal":
            $("modal").hidden = True
        c = ev.target.closest("[data-copy]")
        if c:
            copy($(c.dataset.copy).textContent)
    $("modal").onclick = _cbs7ci_72
    @arrow
    def _cbs7ci_73(ev):
        if ev.key == "Escape":
            $("modal").hidden = True
    document.addEventListener("keydown", _cbs7ci_73)
    toastT = None
    def toast(msg):
        t = $("toast")
        t.textContent = msg
        t.classList.add("show")
        clearTimeout(toastT)
        toastT = setTimeout(lambda: t.classList.remove("show"), 2400)
    # ---------- Router ----------
    def route():
        raw = location.hash.replace(regex("^#\\/?", ""), "")
        pathPart, query = raw.split("?")
        parts = pathPart.split("/").map(decodeURIComponent)
        params = new URLSearchParams(query or "")
        document.title = "OpenDB - Radii Office"
        document.querySelectorAll(".nav a").forEach(lambda a: a.classList.toggle("on", a.getAttribute("href") == ("#/" + parts.slice(0, 2).join("/"))))
        if loadError and (not all().length):
            view.innerHTML = ("<div class=\"card empty\"><h1 class=\"page\">OpenDB could not load its data!</h1><p>" + esc(loadError)) + "</p></div>"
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
                js(r"""{
                const list = all();
                if (list.length) location.replace('#/e/' + list[Math.floor(Math.random() * list.length)].id);
                return;
            }""")
            default:
                pageEntry(parts[0])
        if parts[0] != "search":
            $("q").value = ""
        window.scrollTo(0, 0)
    # footnote links jump inside the page without changing the route
    @arrow
    def _cbs7ci_74(ev):
        a = ev.target.closest("a[data-scroll]")
        if not a:
            return
        ev.preventDefault()
        t = document.getElementById(a.getAttribute("href").slice(1))
        if t:
            t.scrollIntoView({"behavior": "smooth", "block": "center"})
    view.addEventListener("click", _cbs7ci_74)
    @arrow
    def _cbs7ci_75(ev):
        ev.preventDefault()
        q = $("q").value.trim()
        if q:
            location.hash = "#/search/" + encodeURIComponent(q)
    $("search-form").addEventListener("submit", _cbs7ci_75)
    liveT = None
    @arrow
    def _cbs7ci_76():
        clearTimeout(liveT)
        @arrow
        def _cbs7ci_77():
            q = $("q").value.trim()
            if q.length > 1:
                js(r"""history.replaceState(null, '', '#/search/' + encodeURIComponent(q)), pageSearch(q);""")
        liveT = setTimeout(_cbs7ci_77, 180)
    $("q").addEventListener("input", _cbs7ci_76)
    window.addEventListener("hashchange", route)
    # ---------- Start ----------
    loadLocal()
    @arrow
    def _cbs7ci_78(r):
        if not r.ok:
            raise new Error("data/index.json answered " + r.status)
        return r.json()
    @arrow
    def _cbs7ci_79(data):
        shared = data.entries if Array.isArray(data.entries) else []
    @arrow
    def _cbs7ci_80(e):
        loadError = ("Browsers block reading files on file:// pages, so open OpenDB through a web server! " if (location.protocol == "file:") else "") + e.message
    @arrow
    def _cbs7ci_81():
        reindex()
        route()
    fetch("data/index.json", {"cache": "no-cache"}).then(_cbs7ci_78).then(_cbs7ci_79).catch(_cbs7ci_80).then(_cbs7ci_81)
    window.OpenDB = {"search": lambda q: search(q).map(lambda r: r.e.id), "entries": lambda: all(), "toKdFile": toKdFile, "renderKd": renderKd}
_cbs7ci_1()
# Dark Keydown for OpenDB: on a dark layout (Twilight, Graphite, Nova dark) the Keydown style sheets are swapped for dark ones, where every see-through
# fade is white (the same rewrite the documentation's Dark Keydown does; scripts/build_dark_css.mjs makes opendb/dark/*.css ahead of time, so nothing slow runs here).
def _cbs7ci_82():
    js("'use strict'")
    NAMES = regex("^(?:\\.\\.\\/(?:phosphor|writeout)\\/)(keydown\\.css|poolside-embed\\.css|annotate-hl\\.css|keydown-packs\\.css)(\\?.*)?$", "")
    @arrow
    def _cbs7ci_83():
        c = document.body.classList
        return (c.contains("tw-twilight") or c.contains("tw-graphite")) or c.contains("nv-dark")
    isDark = _cbs7ci_83
    last = None
    def apply():
        dark = isDark()
        if dark == last:
            return
        last = dark
        def _cbs7ci_84(l):
            orig = (l.dataset.dkOrig or l.getAttribute("href")) or ""
            m = NAMES.exec(orig)
            if not m:
                return
            l.dataset.dkOrig = orig
            want = (("dark/" + m[1]) + (m[2] or "")) if dark else orig
            if l.getAttribute("href") != want:
                l.setAttribute("href", want)
        document.querySelectorAll("link[rel=\"stylesheet\"]").forEach(_cbs7ci_84)
    def boot():
        apply()
        try:
            new MutationObserver(apply).observe(document.body, {"attributes": True, "attributeFilter": ["class"]})
        except Exception as e:
            pass
        def _cbs7ci_85():
            setTimeout(apply, 50)
        window.addEventListener("os-layout", _cbs7ci_85)
    if document.body:
        boot()
    else:
        document.addEventListener("DOMContentLoaded", boot)
_cbs7ci_82()
