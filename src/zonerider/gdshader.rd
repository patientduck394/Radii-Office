# radix: js
# =====================================================================
# Godot shaders (.gdshader) in Zonerider!
# shader_type spatial;      an object's material: vertex() moves vertices, fragment() sets ALBEDO, ALPHA,
# ROUGHNESS, METALLIC, EMISSION and NORMAL, and Zonerider's lights still light it
# (render_mode unshaded skips the lighting; cull_disabled, blend_add also work)
# shader_type canvas_item;  a SCREEN effect: fragment() reads the picture (screen_texture with
# hint_screen_texture, or TEXTURE) at SCREEN_UV and writes COLOR
# Godot's shading language is close to GLSL, so the code is translated, not rewritten: uniforms (with their
# hints and defaults) become controls, TIME / UV / VERTEX / NORMAL / VIEW / SCREEN_UV / ... are provided,
# varyings, constants and your own functions come along. sky, particles and fog shaders aren't supported.
# =====================================================================
import "three" as THREE
# the live uniforms of each material / screen pass (kept out of userData, so saving never touches them)
export const LIVE = WeakMap()
# shared by every shader: the clock and the screen size (Zonerider updates them every frame)
export const gdTime = {"value": 0}
export const gdRes = {"value": new THREE.Vector2(1, 1)}
def fn_2():
    t = new THREE.DataTexture(Uint8Array([255, 255, 255, 255]), 1, 1)
    t.needsUpdate = True
    return t
WHITE = fn_2()
# ---------- reading a .gdshader ----------
def stripComments(src):
    return String(src or "").replace(regex(r"\/\*[\s\S]*?\*\/", "g"), " ").replace(regex(r"\/\/[^\n]*", "g"), "")
export def parseGd(src):
    s = stripComments(src)
    out = {"type": "", "modes": [], "uniforms": [], "globals": [], "funcs": [], "vertex": "", "fragment": "", "light": ""}
    i = 0
    while i < s.length:
        # one top-level piece: a statement (up to ;) or a function (up to its matching })
        j = i
        depth = 0
        piece = ""
        cfor ; j < s.length; j += 1:
            ch = s[j]
            if ch == "{":
                depth += 1
            elif ch == "}":
                depth -= 1
                if depth == 0:
                    j += 1
                    break
            elif ch == ";" and depth == 0:
                j += 1
                break
        piece = s.slice(i, j).trim()
        i = j
        if not piece:
            continue
        let m
        if (m := regex(r"^shader_type\s+(\w+)\s*;$", "").exec(piece)):
            out.type = m[1]
            continue
        if (m := regex(r"^render_mode\s+([\s\S]+);$", "").exec(piece)):
            def map_x(x):
                return x.trim()
            out.modes = m[1].split(",").map(map_x).filter(Boolean)
            continue
        if regex(r"^group_uniforms\b", "").test(piece) or regex(r"^#", "").test(piece):
            continue
        if (m := regex(r"^(?:global\s+|instance\s+)?uniform\s+(?:(?:lowp|mediump|highp)\s+)?(\w+)\s+(\w+)\s*(?::\s*([\s\S]+?))?\s*(?:=\s*([\s\S]+?))?\s*;$", "").exec(piece)):
            out.uniforms.push(uniformInfo(m[1], m[2], m[3] or "", m[4]))
            continue
        if (m := regex(r"^(\w+)\s+(\w+)\s*\(([^)]*)\)\s*\{([\s\S]*)\}$", "").exec(piece)):
            name = m[2]
            body = m[4]
            if m[1] == "void" and (name == "vertex" or name == "fragment" or name == "light") and not m[3].trim():
                out[name] = body
                continue
            out.funcs.push(piece)
            continue
        out.globals.push(piece)
        # varyings, constants, structs...
    if not out.type:
        raise Error("A .gdshader starts with \"shader_type spatial;\" (an object) or \"shader_type canvas_item;\" (the screen)!")
    if out.type != "spatial" and out.type != "canvas_item":
        raise Error("Zonerider runs spatial and canvas_item shaders (not " + out.type + " yet)!")
    return out
# the numbers in a value, with type names (vec4, ivec2...) taken out first so their digits never count
def nums(t):
    return (String(t or "").replace(regex(r"(?<![\d.])[A-Za-z_]\w*", "g"), " ").match(regex(r"-?\d*\.?\d+(?:e[-+]?\d+)?", "gi")) or []).map(Number)
def uniformInfo(type, name, hints, def_):
    u = {"type": type, "name": name, "hints": hints, "color": regex(r"source_color|hint_color", "").test(hints), "screen": regex(r"hint_screen_texture", "").test(hints)}
    r = regex(r"hint_range\s*\(([^)]*)\)", "").exec(hints)
    if r:
        const n = nums(r[1])
        u.min = n[0]
        u.max = n[1]
        u.step = n[2]
    size = {"vec2": 2, "vec3": 3, "vec4": 4, "ivec2": 2, "ivec3": 3, "ivec4": 4}[type]
    if type == "bool":
        u.def = regex(r"true", "").test(def_ or "")
    elif size:
        let n = nums(def_)
        if n.length == 1:
            n = Array(size).fill(n[0])
        while n.length < size:
            n.push(1 if size == 4 and n.length == 3 else 0)
        u.def = n.slice(0, size)
    elif type == "float" or type == "int" or type == "uint":
        u.def = nums(def_)[0] or 0 if def_ != None else (u.min if u.min != None else 0)
    else:
        u.def = None
    return u
# ---------- uniform values: what the panel edits (plain JSON) -> what the GPU gets ----------
def lin(v):
    return new THREE.Color(v[0], v[1], v[2]).convertSRGBToLinear()
export def uniformValue(u, saved):
    v = saved if saved != undefined else u.def
    if u.type == "sampler2D":
        if typeof(v) == "string" and v.startsWith("data:"):
            t = new THREE.TextureLoader().load(v)
            t.colorSpace = THREE.SRGBColorSpace if u.color else THREE.NoColorSpace
            t.wrapS = t.wrapT = THREE.RepeatWrapping
            return t
        return WHITE
    if u.type == "bool":
        return not not v
    if Array.isArray(v):
        if u.color:
            c = lin(v)
            return new THREE.Vector4(c.r, c.g, c.b, v[3]) if v.length == 4 else new THREE.Vector3(c.r, c.g, c.b)
        return new THREE.Vector2(v[0], v[1]) if v.length == 2 else (new THREE.Vector3(v[0], v[1], v[2]) if v.length == 3 else new THREE.Vector4(v[0], v[1], v[2], v[3]))
    return v if typeof(v) == "number" else 0
# ---------- the GLSL pieces ----------
COMMON = ["#ifndef PI", "#define PI 3.141592653589793", "#endif", "#ifndef TAU", "#define TAU 6.283185307179586", "#endif", "#ifndef E", "#define E 2.718281828459045", "#endif", "#define TIME zrTime", "#define VIEW_MATRIX viewMatrix", "#define INV_VIEW_MATRIX inverse(viewMatrix)", "#define CAMERA_POSITION_WORLD cameraPosition", "uniform float zrTime;", "uniform vec2 zrRes;"].join("\n")
def decls(p, skip):
    def keep_u(u):
        return not (skip and skip(u))
    def map_u(u):
        return "uniform " + u.type + " " + u.g + ";"
    return p.uniforms.filter(keep_u).map(map_u).join("\n")
# Godot names can clash with names three.js already uses (roughness, color, rand...): every uniform becomes gdu_<name>
# and every helper function gdf_<name> in the translated code (a screen texture simply becomes the picture, tDiffuse)
def prepare(p):
    q = Object.assign({}, p)
    ren = []
    def map_u_2(u):
        g = "tDiffuse" if u.screen else "gdu_" + u.name
        ren.push([u.name, g, False])
        return Object.assign({}, u, {"g": g})
    q.uniforms = p.uniforms.map(map_u_2)
    def each_f(f):
        m = regex(r"^\w+\s+(\w+)\s*\(", "").exec(f)
        if m:
            ren.push([m[1], "gdf_" + m[1], True])
    p.funcs.forEach(each_f)
    def fix(t):
        def reduce_acc(acc, [from_, to, fn]):
            return acc.replace(RegExp("(?<![.\\w])" + from_ + ("(?=\\s*\\()" if fn else "\\b"), "g"), to)
        return ren.reduce(reduce_acc, t)
    q.vertex = fix(p.vertex)
    q.fragment = fix(p.fragment)
    q.funcs = p.funcs.map(fix)
    q.globals = p.globals.map(fix)
    return q
# ---------- spatial: Godot code inside one of Zonerider's own materials ----------
# mat: a MeshPhysicalMaterial (lit) or MeshBasicMaterial (unshaded). values: saved uniform values by name.
export def applySpatial(mat, src, values):
    p = prepare(src)
    uniforms = {"zrTime": gdTime, "zrRes": gdRes}
    def each_u(u):
        uniforms[u.g] = {"value": uniformValue(u, values and values[u.name])}
    p.uniforms.forEach(each_u)
    unshaded = p.modes.includes("unshaded")
    mat.side = THREE.DoubleSide if p.modes.includes("cull_disabled") else (THREE.BackSide if p.modes.includes("cull_front") else THREE.FrontSide)
    mat.blending = THREE.AdditiveBlending if p.modes.includes("blend_add") else (THREE.MultiplyBlending if p.modes.includes("blend_mul") else THREE.NormalBlending)
    mat.transparent = regex(r"\bALPHA\s*=", "").test(p.fragment) or p.modes.includes("blend_add")
    mat.depthWrite = not p.modes.includes("depth_draw_never") and not p.modes.includes("blend_add")
    top = [COMMON, decls(p), "varying vec2 zrUv;", "varying vec3 zrViewPos;", "varying vec3 zrViewNormal;", p.globals.join("\n"), p.funcs.join("\n")].join("\n")
    vertexBlock = ["vec3 transformed = vec3(position);", "vec3 zr_n = normal;", "{", "#define MODEL_MATRIX modelMatrix", "#define PROJECTION_MATRIX projectionMatrix", "  vec3 VERTEX = transformed; vec3 NORMAL = normal; vec2 UV = uv; vec4 COLOR = vec4(1.0);", p.vertex, "  transformed = VERTEX; zr_n = NORMAL;", "#undef MODEL_MATRIX", "#undef PROJECTION_MATRIX", "}"].join("\n")
    fragOpen = ["{", "  vec3 ALBEDO = diffuseColor.rgb; float ALPHA = diffuseColor.a; vec3 EMISSION = vec3(0.0);", "  float SPECULAR = 0.5; float RIM = 0.0; float RIM_TINT = 0.5; float CLEARCOAT = 0.0; float AO = 1.0;", "  vec2 UV = zrUv; vec3 VERTEX = zrViewPos; vec3 VIEW = normalize(-zrViewPos); vec4 FRAGCOORD = gl_FragCoord;", "  vec2 SCREEN_UV = gl_FragCoord.xy / zrRes; bool FRONT_FACING = gl_FrontFacing;"].join("\n")
    def on_before_compile(sh):
        Object.assign(sh.uniforms, uniforms)
        sh.vertexShader = sh.vertexShader.replace("#include <common>", "#include <common>\n" + top).replace("#include <begin_vertex>", vertexBlock).replace("#include <project_vertex>", "#include <project_vertex>\nzrUv = uv; zrViewPos = mvPosition.xyz; zrViewNormal = normalize(normalMatrix * zr_n);")
        if unshaded:
            sh.fragmentShader = sh.fragmentShader.replace("#include <common>", "#include <common>\n" + top).replace("#include <alphahash_fragment>", "#include <alphahash_fragment>\n" + fragOpen + "\n  float ROUGHNESS = 1.0; float METALLIC = 0.0; vec3 NORMAL = normalize(zrViewNormal) * (gl_FrontFacing ? 1.0 : -1.0);\n" + p.fragment + "\n  diffuseColor = vec4(ALBEDO + EMISSION, ALPHA);\n}")
        else:
            sh.fragmentShader = sh.fragmentShader.replace("#include <common>", "#include <common>\n" + top).replace("#include <normal_fragment_maps>", "#include <normal_fragment_maps>\n" + fragOpen + "\n  float ROUGHNESS = roughnessFactor; float METALLIC = metalnessFactor; vec3 NORMAL = normal;\n" + p.fragment + "\n  diffuseColor = vec4(ALBEDO, ALPHA); roughnessFactor = clamp(ROUGHNESS, 0.04, 1.0); metalnessFactor = clamp(METALLIC, 0.0, 1.0);" + "\n  normal = normalize(NORMAL); totalEmissiveRadiance += EMISSION;\n}")
        LIVE.set(mat, uniforms)
    mat.onBeforeCompile = on_before_compile
    def map_u_3(u):
        return u.type + u.name
    key = hash(JSON.stringify([p.modes, p.uniforms.map(map_u_3), p.globals, p.funcs, p.vertex, p.fragment]))
    def custom_program_cache_key():
        return "gd" + key
    mat.customProgramCacheKey = custom_program_cache_key
    LIVE.set(mat, uniforms)
    mat.needsUpdate = True
    return uniforms
# ---------- canvas_item: a full-screen effect (a ShaderPass material) ----------
export def screenMaterial(src, values):
    p = prepare(src)
    uniforms = {"tDiffuse": {"value": None}, "zrTime": gdTime, "zrRes": gdRes}
    def each_u_2(u):
        if not u.screen:
            uniforms[u.g] = {"value": uniformValue(u, values and values[u.name])}
    p.uniforms.forEach(each_u_2)
    screenNames = ""
    def decls_fn_u(u):
        return u.screen
    frag = ["uniform sampler2D tDiffuse;", COMMON, "varying vec2 vUv;", "#define SCREEN_UV vUv", "#define SCREEN_PIXEL_SIZE (1.0 / zrRes)", "#define TEXTURE_PIXEL_SIZE (1.0 / zrRes)", "#define TEXTURE tDiffuse", "#define SCREEN_TEXTURE tDiffuse", screenNames, decls(p, decls_fn_u), p.globals.join("\n"), p.funcs.join("\n"), "void main() {", "  vec2 UV = vUv; vec4 FRAGCOORD = gl_FragCoord; vec4 COLOR = texture(tDiffuse, vUv);", "  {", p.fragment, "  }", "  gl_FragColor = COLOR;", "}"].join("\n")
    m = new THREE.ShaderMaterial({"uniforms": uniforms, "name": "gdshader-screen", "vertexShader": "varying vec2 vUv; void main() { vUv = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }", "fragmentShader": frag, "depthTest": False, "depthWrite": False})
    LIVE.set(m, uniforms)
    return m
# a uniform's GPU name (for live updates from the panel)
def fn_u(u):
    return "tDiffuse" if u.screen else "gdu_" + u.name
export const gpuName = fn_u
def hash(s):
    h = 2166136261
    for i in range(s.length):
        h ^= s.charCodeAt(i)
        h = Math.imul(h, 16777619)
    return (h >>> 0).toString(36)
# ---------- examples to start from (Godot 4 syntax, so they work in Godot too) ----------
NOISE = "float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n\tvec2 i = floor(p), f = fract(p);\n\tf = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);\n}"
export const EXAMPLES = {"spatial": [["Hologram", "shader_type spatial;\nrender_mode unshaded, cull_disabled, blend_add;\n\nuniform vec4 tint : source_color = vec4(0.2, 0.9, 1.0, 1.0);\nuniform float lines : hint_range(10.0, 200.0) = 80.0;\nuniform float speed : hint_range(0.0, 5.0) = 1.5;\n\nvoid fragment() {\n\tfloat scan = 0.5 + 0.5 * sin((UV.y + TIME * speed * 0.05) * lines);\n\tfloat edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0);\n\tALBEDO = tint.rgb * (0.25 + scan * 0.5) + tint.rgb * edge;\n\tALPHA = 0.3 + edge * 0.7;\n}\n"], ["Lava", f"shader_type spatial;\n\nuniform vec4 hot : source_color = vec4(1.0, 0.85, 0.2, 1.0);\nuniform vec4 cool : source_color = vec4(0.45, 0.04, 0.0, 1.0);\nuniform float speed : hint_range(0.0, 3.0) = 0.6;\n\n{NOISE}\n\nvoid fragment() {{\n\tvec2 p = UV * 6.0 + vec2(TIME * speed, TIME * speed * 0.7);\n\tfloat n = noise(p) * 0.6 + noise(p * 2.3) * 0.3 + noise(p * 5.1) * 0.1;\n\tvec3 c = mix(cool.rgb, hot.rgb, smoothstep(0.35, 0.75, n));\n\tALBEDO = c * 0.4;\n\tEMISSION = c * smoothstep(0.45, 0.8, n) * 2.5;\n\tROUGHNESS = 0.8;\n}}\n"], ["Wobble", "shader_type spatial;\n\nuniform float amount : hint_range(0.0, 0.5) = 0.12;\nuniform float speed : hint_range(0.0, 10.0) = 3.0;\nuniform vec4 color : source_color = vec4(0.77, 1.0, 0.07, 1.0);\n\nvoid vertex() {\n\tVERTEX += NORMAL * sin(VERTEX.y * 6.0 + TIME * speed) * amount;\n}\n\nvoid fragment() {\n\tALBEDO = color.rgb;\n\tROUGHNESS = 0.2;\n}\n"], ["Toon", "shader_type spatial;\nrender_mode unshaded;\n\nuniform vec4 color : source_color = vec4(0.2, 0.6, 1.0, 1.0);\nuniform int steps : hint_range(2, 8) = 3;\nuniform vec3 light_direction = vec3(0.5, 0.8, 0.4);\n\nvoid fragment() {\n\tvec3 l = normalize((VIEW_MATRIX * vec4(normalize(light_direction), 0.0)).xyz);\n\tfloat d = max(dot(NORMAL, l), 0.0);\n\tfloat t = floor(d * float(steps)) / float(steps);\n\tfloat edge = step(0.25, abs(dot(NORMAL, VIEW)));\n\tALBEDO = color.rgb * (0.35 + 0.65 * t) * edge;\n}\n"], ["Rainbow", "shader_type spatial;\n\nuniform float speed : hint_range(0.0, 3.0) = 0.5;\nuniform float roughness : hint_range(0.0, 1.0) = 0.15;\n\nvoid fragment() {\n\tfloat h = fract(UV.x + UV.y * 0.5 + TIME * speed);\n\tALBEDO = clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);\n\tROUGHNESS = roughness;\n}\n"], ["Dissolve", f"shader_type spatial;\nrender_mode cull_disabled;\n\nuniform float progress : hint_range(0.0, 1.0) = 0.4;\nuniform vec4 color : source_color = vec4(0.8, 0.8, 0.85, 1.0);\nuniform vec4 edge : source_color = vec4(1.0, 0.5, 0.1, 1.0);\n\n{NOISE}\n\nvoid fragment() {{\n\tfloat n = noise(UV * 12.0);\n\tif (n < progress) {{\n\t\tdiscard;\n\t}}\n\tALBEDO = color.rgb;\n\tEMISSION = edge.rgb * smoothstep(progress + 0.06, progress, n) * 4.0;\n}}\n"]], "canvas_item": [["CRT", "shader_type canvas_item;\n\nuniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;\nuniform float lines : hint_range(100.0, 1200.0) = 480.0;\nuniform float curve : hint_range(0.0, 0.3) = 0.08;\n\nvoid fragment() {\n\tvec2 uv = SCREEN_UV * 2.0 - 1.0;\n\tuv *= 1.0 + curve * dot(uv, uv);\n\tuv = uv * 0.5 + 0.5;\n\tvec3 c = texture(screen_texture, uv).rgb;\n\tc *= 0.85 + 0.15 * sin(uv.y * lines * PI);\n\tif (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {\n\t\tc = vec3(0.0);\n\t}\n\tCOLOR = vec4(c, 1.0);\n}\n"], ["Pixelate", "shader_type canvas_item;\n\nuniform sampler2D screen_texture : hint_screen_texture, filter_nearest;\nuniform float size : hint_range(1.0, 32.0) = 6.0;\n\nvoid fragment() {\n\tvec2 px = size * SCREEN_PIXEL_SIZE;\n\tvec2 uv = floor(SCREEN_UV / px) * px + px * 0.5;\n\tCOLOR = texture(screen_texture, uv);\n}\n"], ["Chromatic", "shader_type canvas_item;\n\nuniform sampler2D screen_texture : hint_screen_texture;\nuniform float amount : hint_range(0.0, 0.02) = 0.004;\n\nvoid fragment() {\n\tvec2 d = (SCREEN_UV - 0.5) * amount;\n\tCOLOR = vec4(texture(screen_texture, SCREEN_UV + d).r, texture(screen_texture, SCREEN_UV).g, texture(screen_texture, SCREEN_UV - d).b, 1.0);\n}\n"], ["Sepia", "shader_type canvas_item;\n\nuniform sampler2D screen_texture : hint_screen_texture;\nuniform float amount : hint_range(0.0, 1.0) = 0.8;\n\nvoid fragment() {\n\tvec3 c = texture(screen_texture, SCREEN_UV).rgb;\n\tfloat g = dot(c, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(mix(c, vec3(g) * vec3(1.07, 0.74, 0.43) * 1.2, amount), 1.0);\n}\n"], ["Underwater", "shader_type canvas_item;\n\nuniform sampler2D screen_texture : hint_screen_texture;\nuniform float strength : hint_range(0.0, 0.03) = 0.008;\nuniform vec4 water : source_color = vec4(0.7, 0.95, 1.0, 1.0);\n\nvoid fragment() {\n\tvec2 uv = SCREEN_UV + vec2(sin(SCREEN_UV.y * 30.0 + TIME * 2.0), cos(SCREEN_UV.x * 30.0 + TIME * 1.7)) * strength;\n\tCOLOR = vec4(texture(screen_texture, uv).rgb * water.rgb, 1.0);\n}\n"]]}
