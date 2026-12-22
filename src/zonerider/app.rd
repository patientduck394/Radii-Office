# radix: js
# =====================================================================
# Zonerider: Radii Office's 3D editor, in the browser (and as a desktop app)!
# Kind of like Blender: an outliner, a 3D viewport with a transform gizmo, a properties panel and a timeline.
# Objects   cube, UV sphere, ico sphere, cylinder, cone, torus, torus knot, plane, capsule; point, sun and
# spot lights; cameras; empties; anything imported (glTF / GLB, OBJ, STL)
# Edit Mode Tab: pick vertices (click, Shift+click, A) and move, rotate or scale them, or merge them
# Shading   Wire, Solid, Material Preview and Rendered (your lights, with shadows)
# Animate   keyframes (I) for location, rotation and scale, a timeline and playback
# Render    a still image (F12) or the animation as a video, from the scene camera
# Files     .zr scenes (autosaved in this browser too), export glTF / GLB, OBJ and STL
# Three.js r170 lives in ./vendor (MIT), so everything works offline.
# =====================================================================
import "three" as THREE
from "three/addons/controls/OrbitControls.js" import OrbitControls
from "three/addons/controls/TransformControls.js" import TransformControls
from "three/addons/exporters/GLTFExporter.js" import GLTFExporter
from "three/addons/exporters/OBJExporter.js" import OBJExporter
from "three/addons/exporters/STLExporter.js" import STLExporter
from "three/addons/loaders/GLTFLoader.js" import GLTFLoader
from "three/addons/loaders/OBJLoader.js" import OBJLoader
from "three/addons/loaders/STLLoader.js" import STLLoader
from "three/addons/environments/RoomEnvironment.js" import RoomEnvironment
from "three/addons/utils/BufferGeometryUtils.js" import mergeVertices
from "three/addons/postprocessing/EffectComposer.js" import EffectComposer
from "three/addons/postprocessing/RenderPass.js" import RenderPass
from "three/addons/postprocessing/UnrealBloomPass.js" import UnrealBloomPass
from "three/addons/postprocessing/OutputPass.js" import OutputPass
from "three/addons/postprocessing/ShaderPass.js" import ShaderPass
from "./effects.js" import COLLECTIONS, FX_DEFAULTS, GradeShader
from "./collab.js" import installCollab
from "./gdshader.js" import parseGd, applySpatial, screenMaterial, uniformValue, gdTime, gdRes, EXAMPLES, gpuName, LIVE
def $(id):
    return document.getElementById(id)
def esc(s):
    def replace_c(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if s == None else s).replace(regex("[&<>\"']", "g"), replace_c)
DEG = Math.PI / 180
STORE = "zonerider_scene_v1"
PREFS = "zonerider_prefs_v1"
# ?embed=1 in a frame: Writeout and Bitbook's 3D Scene block (it never touches the scene saved in this browser)
EMBED = URLSearchParams(location.search).has("embed") and window.parent != window
LIME = 0xc5ff11
ORANGE = 0xffa63d
def round(v, d=3):
    return Math.round(v * 10 ** d) / 10 ** d
# The icons: small line drawings (SVG paths on a 24 x 24 grid; parts starting with "F:" are filled), the same on every system
ICONS = {"move": "M12 3v18M3 12h18M12 3 9.5 5.5M12 3l2.5 2.5M12 21l-2.5-2.5M12 21l2.5-2.5M3 12l2.5-2.5M3 12l2.5 2.5M21 12l-2.5-2.5M21 12l-2.5 2.5", "rotate": "M20 12a8 8 0 1 1-2.34-5.66M20 4v5h-5", "scale": "M4 14v6h6M4 20l7-7M20 10V4h-6M20 4l-7 7", "magnet": "M6 4v8a6 6 0 0 0 12 0V4h-4v8a2 2 0 0 1-4 0V4zM6 8h4M14 8h4", "wire": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 3c-2.5 2.5-3.5 5.5-3.5 9s1 6.5 3.5 9M12 3c2.5 2.5 3.5 5.5 3.5 9s-1 6.5-3.5 9M3 12h18", "solid": "F:M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z", "material": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z|F:M12 3a9 9 0 0 1 0 18z", "sun": "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2.5M12 19.5V22M2 12h2.5M19.5 12H22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M4.9 19.1l1.8-1.8M17.3 6.7l1.8-1.8", "object": "M4 4h16v16H4zM9 9h6v6H9z", "shape": "M12 3l9 9-9 9-9-9z", "ball": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM9 7.5a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3z", "bulb": "M9 18h6M10 21h4M12 3a6 6 0 0 0-3.5 10.9V16h7v-2.1A6 6 0 0 0 12 3z", "globe": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12h18M12 3c3 3 3.5 15 0 18M12 3c-3 3-3.5 15 0 18", "camera": "M3 8h4l2-3h6l2 3h4v12H3zM12 10a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7z", "video": "M3 7h12v10H3zM15 10.5l6-3.5v10l-6-3.5", "film": "M4 4h16v16H4zM4 9h16M4 15h16M8 4v5M16 4v5M8 15v5M16 15v5", "first": "M6 5v14|F:M19 5l-10 7 10 7z", "last": "M18 5v14|F:M5 5l10 7-10 7z", "play": "F:M7 4l13 8-13 8z", "pause": "M8 4v16M16 4v16", "key": "F:M12 4l8 8-8 8-8-8z", "unkey": "M12 4l8 8-8 8-8-8z", "chevRight": "M9 6l6 6-6 6", "chevDown": "M6 9l6 6 6-6", "eye": "M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12zM12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z", "eyeOff": "M3 3l18 18M10.6 5.1A10 10 0 0 1 12 5c6 0 10 7 10 7a17 17 0 0 1-3 3.6M6.6 6.6C3.9 8.4 2 12 2 12s4 7 10 7a9.7 9.7 0 0 0 5.4-1.6M9.9 9.9a3 3 0 0 0 4.2 4.2", "cube": "M12 3l8 4.5v9L12 21l-8-4.5v-9zM12 12l8-4.5M12 12v9M12 12L4 7.5", "sphere": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM3 12c0 2 4 3.5 9 3.5s9-1.5 9-3.5", "icosphere": "M12 3l8 4.5v9L12 21l-8-4.5v-9zM12 3l-4 9h8zM8 12l-4 4.5M16 12l4 4.5M8 12l4 9 4-9", "cylinder": "M5 6c0 1.7 3.1 3 7 3s7-1.3 7-3-3.1-3-7-3-7 1.3-7 3v12c0 1.7 3.1 3 7 3s7-1.3 7-3V6", "cone": "M12 3L5 18c0 1.7 3.1 3 7 3s7-1.3 7-3z", "torus": "M12 4a9 8 0 1 0 0 16 9 8 0 0 0 0-16zM12 9.5a3.5 2.5 0 1 0 0 5 3.5 2.5 0 0 0 0-5z", "torusknot": "M4.5 12c0-3 2-5 4-5 4.5 0 2.5 10 7 10 2 0 4-2 4-5s-2-5-4-5c-4.5 0-2.5 10-7 10-2 0-4-2-4-5z", "plane": "M3 15l9-5 9 5-9 5z", "capsule": "M8 7a4 4 0 0 1 8 0v10a4 4 0 0 1-8 0z", "spot": "M8 3h8l3 9H5zM7 16l-2 4M12 16v5M17 16l2 4", "empty": "M12 4v16M4 12h16M12 4l-2 2M12 4l2 2", "mesh": "M12 4l9 16H3z", "group": "M3 7h11v11H3zM10 3h11v11", "plus": "M12 5v14M5 12h14", "folder": "M3 6h6l2 2h10v11H3z", "save": "M5 3h11l3 3v15H5zM8 3v5h8M8 21v-7h8v7", "import": "M12 3v12M7 10l5 5 5-5M4 21h16", "export": "M12 15V3M7 8l5-5 5 5M4 21h16", "newtab": "M3 5h18v14H3zM3 9h18M12 12v5M9.5 14.5h5", "undo": "M9 7L4 12l5 5M4 12h11a5 5 0 0 1 0 10h-3", "redo": "M15 7l5 5-5 5M20 12H9a5 5 0 0 0 0 10h3", "duplicate": "M8 8h12v12H8zM16 8V4H4v12h4", "trash": "M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13M10 11v6M14 11v6", "edit": "M12 3l9 9-9 9-9-9zM12 3v18M3 12h18", "merge": "M6 4l6 6 6-6M12 10v11", "smooth": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z", "flat": "M12 3l8 5v8l-8 5-8-5V8z", "check": "M5 12l5 5 9-11", "origin": "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v4M12 18v4M2 12h4M18 12h4", "floor": "M4 21h16M12 3v13M8 12l4 4 4-4", "parent": "M6 20v-9a4 4 0 0 1 4-4h9M15 3l4 4-4 4", "unparent": "M18 20v-9a4 4 0 0 0-4-4H5M9 3L5 7l4 4", "gear": "M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1", "keyboard": "M2 6h20v12H2zM6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10", "info": "M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 11v6M12 7.5v.01", "home": "M3 11l9-8 9 8M5 9.5V21h14V9.5", "x": "M6 6l12 12M18 6L6 18", "people": "M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21v-1a6 6 0 0 1 12 0v1M16 3.5a4 4 0 0 1 0 7.5M22 21v-1a6 6 0 0 0-4-5.6", "sparkle": "M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8zM19 15l.8 2.2L22 18l-2.2.8L19 21l-.8-2.2L16 18l2.2-.8z"}
def ico(name, cls):
    d = ICONS[name]
    if not d:
        return ""
    def map_p(p):
        return "<path d=\"" + p.slice(2) + "\" fill=\"currentColor\" stroke=\"none\"/>" if p.startsWith("F:") else "<path d=\"" + p + "\"/>"
    parts = d.split("|").map(map_p).join("")
    return "<svg class=\"zi" + (" " + cls if cls else "") + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">" + parts + "</svg>"
# buttons in the page ask for an icon with data-icon="name"
def each_el(el):
    el.insertAdjacentHTML("afterbegin", ico(el.dataset.icon))
document.querySelectorAll("[data-icon]").forEach(each_el)
# ==================================================================
# RENDERER, SCENE, CAMERAS
# ==================================================================
canvas = $("zr-canvas")
viewEl = $("zr-view")
renderer = new THREE.WebGLRenderer({"canvas": canvas, "antialias": True, "preserveDrawingBuffer": True})
renderer.setPixelRatio(Math.min(2, window.devicePixelRatio or 1))
renderer.outputColorSpace = THREE.SRGBColorSpace
renderer.toneMapping = THREE.ACESFilmicToneMapping
renderer.shadowMap.type = THREE.PCFSoftShadowMap
gdError = ""
def on_shader_error(gl, program, vs, fs):
    log = [gl.getShaderInfoLog(vs), gl.getShaderInfoLog(fs), gl.getProgramInfoLog(program)].filter(Boolean).join("\n")
    def keep_l(l):
        return regex(r"error", "i").test(l)
    def map_l(l):
        return l.replace(regex(r"^ERROR:\s*\d+:\d+:\s*", "i"), "")
    gdError = log.split("\n").filter(keep_l).map(map_l).slice(0, 6).join("\n") or "The shader could not be compiled!"
renderer.debug.onShaderError = on_shader_error
scene = new THREE.Scene()
world = new THREE.Group()
# everything you make (this is what gets saved and exported)
world.name = "Scene"
scene.add(world)
helpers = new THREE.Group()
# grid, light and camera icons, selection boxes, vertices
scene.add(helpers)
persp = new THREE.PerspectiveCamera(50, 1, 0.01, 5000)
persp.position.set(7.5, 5.5, 9)
ortho = new THREE.OrthographicCamera(-5, 5, 5, -5, -5000, 5000)
cam = persp
orbit = new OrbitControls(cam, canvas)
orbit.enableDamping = True
orbit.dampingFactor = 0.14
orbit.mouseButtons = {"LEFT": THREE.MOUSE.ROTATE, "MIDDLE": THREE.MOUSE.PAN, "RIGHT": THREE.MOUSE.PAN}
orbit.screenSpacePanning = True
# the viewport's own light (Solid and Material Preview modes)
headlight = new THREE.DirectionalLight(0xffffff, 1.7)
hemi = new THREE.HemisphereLight(0xffffff, 0x3a3a3a, 1.1)
scene.add(headlight, headlight.target, hemi)
pmrem = new THREE.PMREMGenerator(renderer)
studioEnv = pmrem.fromScene(new RoomEnvironment(), 0.04).texture
# the floor grid and the axis lines (X red, Z blue; Y points up)
grid = new THREE.GridHelper(40, 40, 0x5d5d5d, 0x4b4b4b)
grid.material.transparent = True
grid.material.opacity = 0.75
helpers.add(grid)
def axisLine(a, b, color):
    g = new THREE.BufferGeometry().setFromPoints([a, b])
    return new THREE.Line(g, new THREE.LineBasicMaterial({"color": color, "transparent": True, "opacity": 0.85}))
helpers.add(axisLine(new THREE.Vector3(-20, 0.001, 0), new THREE.Vector3(20, 0.001, 0), 0xff4d5e))
helpers.add(axisLine(new THREE.Vector3(0, 0.001, -20), new THREE.Vector3(0, 0.001, 20), 0x3f8cff))
# ==================================================================
# STATE
# ==================================================================
state = {"mode": "object", "tool": "translate", "space": "world", "snap": False, "shading": "solid", "tab": "object", "selected": [], "active": None, "frame": 1, "end": 120, "fps": 24, "playing": False, "sceneCamera": None, "worldSet": {"bg": "#3a3a3a", "bg2": "", "env": True, "envStrength": 1, "ambient": 0.25, "fog": False, "fogColor": "#3a3a3a", "fogDensity": 0.02}, "fxSet": Object.assign({}, FX_DEFAULTS), "screenShader": None, "fxCollection": "aero", "fxApplyMat": True, "fxApplyScene": True, "renderSet": {"w": 1920, "h": 1080, "shadows": True, "transparent": False}, "edit": None}
dirty = {"outliner": True, "props": True}
lastDrag = 0
# ==================================================================
# PRIMITIVES
# ==================================================================
def make_2(p):
    return new THREE.BoxGeometry(p.width, p.height, p.depth, p.widthSegments, p.heightSegments, p.depthSegments)
def make_3(p):
    return new THREE.SphereGeometry(p.radius, p.widthSegments, p.heightSegments)
def make_4(p):
    return new THREE.IcosahedronGeometry(p.radius, p.detail)
def make_5(p):
    return new THREE.CylinderGeometry(p.radiusTop, p.radiusBottom, p.height, p.radialSegments, p.heightSegments)
def make_6(p):
    return new THREE.ConeGeometry(p.radius, p.height, p.radialSegments)
def make_7(p):
    return new THREE.TorusGeometry(p.radius, p.tube, p.radialSegments, p.tubularSegments)
def make_8(p):
    return new THREE.TorusKnotGeometry(p.radius, p.tube, p.tubularSegments, p.radialSegments, p.p, p.q)
def make_9(p):
    return new THREE.PlaneGeometry(p.width, p.depth, p.widthSegments, p.depthSegments).rotateX(-Math.PI / 2)
def make_10(p):
    return new THREE.CapsuleGeometry(p.radius, p.length, p.capSegments, p.radialSegments)
PRIMS = {"cube": {"label": "Cube", "icon": "cube", "params": {"width": 2, "height": 2, "depth": 2, "widthSegments": 1, "heightSegments": 1, "depthSegments": 1}, "make": make_2}, "sphere": {"label": "UV Sphere", "icon": "sphere", "params": {"radius": 1, "widthSegments": 32, "heightSegments": 16}, "make": make_3}, "icosphere": {"label": "Ico Sphere", "icon": "icosphere", "params": {"radius": 1, "detail": 2}, "make": make_4}, "cylinder": {"label": "Cylinder", "icon": "cylinder", "params": {"radiusTop": 1, "radiusBottom": 1, "height": 2, "radialSegments": 32, "heightSegments": 1}, "make": make_5}, "cone": {"label": "Cone", "icon": "cone", "params": {"radius": 1, "height": 2, "radialSegments": 32}, "make": make_6}, "torus": {"label": "Torus", "icon": "torus", "params": {"radius": 1, "tube": 0.3, "radialSegments": 16, "tubularSegments": 48}, "make": make_7}, "torusknot": {"label": "Torus Knot", "icon": "torusknot", "params": {"radius": 1, "tube": 0.3, "tubularSegments": 128, "radialSegments": 16, "p": 2, "q": 3}, "make": make_8}, "plane": {"label": "Plane", "icon": "plane", "params": {"width": 2, "depth": 2, "widthSegments": 1, "depthSegments": 1}, "make": make_9}, "capsule": {"label": "Capsule", "icon": "capsule", "params": {"radius": 0.6, "length": 1.2, "capSegments": 8, "radialSegments": 24}, "make": make_10}}
def cleanParam(k, v):
    v = Number(v)
    if not isFinite(v):
        return None
    if regex(r"Segments$", "").test(k):
        return Math.max(1, Math.min(256, Math.round(v)))
    if k == "detail":
        return Math.max(0, Math.min(6, Math.round(v)))
    if k == "p" or k == "q":
        return Math.max(1, Math.min(20, Math.round(v)))
    return Math.max(0.001, Math.min(1000, v))
# geometry from the parameters (a plain BufferGeometry, so a saved file never depends on three.js's own types)
def primGeometry(type, params):
    g = PRIMS[type].make(params)
    plain = new THREE.BufferGeometry()
    for k in Object.keys(g.attributes):
        plain.setAttribute(k, g.attributes[k])
    if g.index:
        plain.setIndex(g.index)
    plain.computeBoundingSphere()
    g.dispose()
    return plain
def newMaterial(color):
    return new THREE.MeshPhysicalMaterial({"color": color or 0xcccccc, "metalness": 0, "roughness": 0.5, "clearcoat": 0, "clearcoatRoughness": 0.1})
def uniqueName(base):
    names = Set()
    def traverse_fn_o(o):
        return names.add(o.name)
    world.traverse(traverse_fn_o)
    if not names.has(base):
        return base
    cfor let i = 1; ; i += 1:
        n = base + "." + String(i).padStart(3, "0")
        if not names.has(n):
            return n
def at3D():
    # new things appear at the orbit target, on the floor grid if it's close to it (like Blender's 3D cursor)
    t = orbit.target.clone()
    if state.snap:
        t.set(Math.round(t.x * 4) / 4, Math.round(t.y * 4) / 4, Math.round(t.z * 4) / 4)
    return t
def addPrim(type, opts={}):
    const p = Object.assign({}, PRIMS[type].params, opts.params or {})
    mesh = new THREE.Mesh(primGeometry(type, p), newMaterial(opts.color))
    mesh.name = uniqueName(PRIMS[type].label.replace(regex(r"\s", "g"), ""))
    mesh.castShadow = True
    mesh.receiveShadow = True
    mesh.userData.zr = {"kind": "mesh", "prim": type, "params": p}
    mesh.position.copy(opts.at or at3D())
    if type != "plane" and not opts.at:
        mesh.position.y = Math.max(mesh.position.y, 0)
    return addObject(mesh)
def addLight(type):
    let l
    if type == "point":
        l = new THREE.PointLight(0xffffff, 60, 0, 2)
        l.name = "Light"
    elif type == "sun":
        l = new THREE.DirectionalLight(0xffffff, 3)
        l.name = "Sun"
    else:
        l = new THREE.SpotLight(0xffffff, 120, 0, 30 * DEG, 0.25, 2)
        l.name = "Spot"
    l.name = uniqueName(l.name)
    l.castShadow = True
    l.shadow.mapSize.set(2048, 2048)
    l.shadow.bias = -0.0005
    if l.isDirectionalLight:
        l.shadow.camera.left = l.shadow.camera.bottom = -12
        l.shadow.camera.right = l.shadow.camera.top = 12
    l.userData.zr = {"kind": "light", "light": type}
    l.userData.zrIntensity = l.intensity
    l.position.set(4, 6, 3).add(new THREE.Vector3() if type == "sun" else at3D().setY(0))
    attachTarget(l)
    l.lookAt(new THREE.Vector3() if type == "sun" else at3D())
    return addObject(l)
# a sun or spot shines along its own -Z axis: its target rides along as a hidden child
def attachTarget(l):
    if not (l.isDirectionalLight or l.isSpotLight):
        return
    def find_c(c):
        return c.name == "__target"
    t = l.children.find(find_c)
    if not t:
        t = new THREE.Object3D()
        t.name = "__target"
        t.position.set(0, 0, -1)
        l.add(t)
    l.target = t
def addCamera():
    c = new THREE.PerspectiveCamera(40, 16 / 9, 0.05, 1000)
    c.name = uniqueName("Camera")
    c.userData.zr = {"kind": "camera"}
    c.position.set(9, 6, 9)
    c.lookAt(0, 0.8, 0)
    addObject(c)
    if not state.sceneCamera:
        state.sceneCamera = c.uuid
    return c
def addEmpty():
    const e = new THREE.Object3D()
    e.name = uniqueName("Empty")
    e.userData.zr = {"kind": "empty"}
    e.position.copy(at3D())
    return addObject(e)
def addObject(o, parent):
    commit()
    (parent or world).add(o)
    select([o])
    changed()
    return o
# ==================================================================
# HELPERS (icons for lights, cameras and empties; selection boxes)
# ==================================================================
helperOf = Map()
# uuid -> { group, proxy, obj, helper }
pickProxies = []
def lineIcon(points, color):
    g = new THREE.BufferGeometry().setFromPoints(points)
    return new THREE.LineSegments(g, new THREE.LineBasicMaterial({"color": color, "depthTest": False, "transparent": True}))
def iconFor(o):
    def V(x, y, z):
        return new THREE.Vector3(x, y, z)
    pts = []
    def circle(r, z=0, n=20):
        cfor let i = 0; i < n; i += 1:
            const a = i / n * Math.PI * 2
            const b = (i + 1) / n * Math.PI * 2
            pts.push(V(Math.cos(a) * r, Math.sin(a) * r, z), V(Math.cos(b) * r, Math.sin(b) * r, z))
    kind = o.userData.zr.kind if o.userData.zr else ""
    if o.isPointLight:
        circle(0.22)
        cfor let i = 0; i < 8; i += 1:
            const a = i / 8 * Math.PI * 2
            pts.push(V(Math.cos(a) * 0.32, Math.sin(a) * 0.32, 0), V(Math.cos(a) * 0.5, Math.sin(a) * 0.5, 0))
    elif o.isDirectionalLight:
        circle(0.25)
        cfor let i = 0; i < 8; i += 1:
            const a = i / 8 * Math.PI * 2
            pts.push(V(Math.cos(a) * 0.35, Math.sin(a) * 0.35, 0), V(Math.cos(a) * 0.5, Math.sin(a) * 0.5, 0))
        pts.push(V(0, 0, 0), V(0, 0, -3))
    elif o.isSpotLight:
        circle(0.18)
        r = Math.tan(o.angle) * 1.6
        circle(r, -1.6, 28)
        def each([x, y]):
            return pts.push(V(0, 0, 0), V(x * r, y * r, -1.6))
        [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(each)
    elif o.isCamera:
        w = 0.6
        h = 0.34
        d = -0.9
        c = [V(-w, -h, d), V(w, -h, d), V(w, h, d), V(-w, h, d)]
        def each_p(p, i):
            pts.push(V(0, 0, 0), p, p, c[(i + 1) % 4])
        c.forEach(each_p)
        pts.push(V(-0.2, h + 0.05, d), V(0, h + 0.3, d), V(0, h + 0.3, d), V(0.2, h + 0.05, d), V(0.2, h + 0.05, d), V(-0.2, h + 0.05, d))
    elif kind == "empty" or not o.isMesh and not o.isLight and not o.isCamera:
        pts.push(V(-0.6, 0, 0), V(0.6, 0, 0), V(0, -0.6, 0), V(0, 0.6, 0), V(0, 0, -0.6), V(0, 0, 0.6))
    else:
        return None
    return lineIcon(pts, 0xffe066 if o.isLight else (0xdedede if o.isCamera else 0xbbbbbb))
def syncHelpers():
    alive = Set()
    def traverse_fn_o_2(o):
        if o == world or o.name == "__target" or o.isMesh:
            return
        if o.isLight or o.isCamera or o.userData.zr and o.userData.zr.kind == "empty" or o.children.length == 0 and not o.isMesh:
            alive.add(o.uuid)
            let h = helperOf.get(o.uuid)
            if h and h.obj != o:
                helpers.remove(h.group)
                helperOf.delete(o.uuid)
                h = None
            if not h:
                group = new THREE.Group()
                group.matrixAutoUpdate = False
                icon = iconFor(o)
                if icon:
                    group.add(icon)
                proxy = new THREE.Mesh(new THREE.SphereGeometry(0.4, 8, 6), new THREE.MeshBasicMaterial({"visible": False}))
                proxy.userData.ref = o
                group.add(proxy)
                helpers.add(group)
                h = {"group": group, "proxy": proxy, "obj": o, "icon": icon}
                helperOf.set(o.uuid, h)
    world.traverse(traverse_fn_o_2)
    for id, h in helperOf:
        if not alive.has(id):
            helpers.remove(h.group)
            helperOf.delete(id)
    pickProxies.length = 0
    for h in helperOf.values():
        pickProxies.push(h.proxy)
boxes = []
def syncBoxes():
    def each_b(b):
        return helpers.remove(b)
    boxes.forEach(each_b)
    boxes.length = 0
    def each_o(o):
        def any_c(c):
            return c.isMesh
        if not o.isMesh and not o.children.some(any_c):
            return
        const b = new THREE.BoxHelper(o, LIME if o == state.active else ORANGE)
        b.material.depthTest = False
        b.material.transparent = True
        b.material.opacity = 0.9
        b.userData.of = o
        helpers.add(b)
        boxes.push(b)
    state.selected.forEach(each_o)
def tintIcons():
    for h in helperOf.values():
        if not h.icon:
            continue
        sel = state.selected.includes(h.obj)
        h.icon.material.color.set(LIME if h.obj == state.active else (ORANGE if sel else (0xffe066 if h.obj.isLight else (0xdedede if h.obj.isCamera else 0xbbbbbb))))
# ==================================================================
# SELECTION + GIZMO
# ==================================================================
gizmo = new TransformControls(cam, canvas)
gizmo.setSize(0.9)
gizmoHelper = gizmo.getHelper() if gizmo.getHelper else gizmo
scene.add(gizmoHelper)
def on_dragging_changed(e):
    orbit.enabled = not e.value
    if e.value:
        commit()
        if state.mode == "edit":
            editDragStart()
    else:
        lastDrag = performance.now()
        if state.mode == "edit":
            editDragEnd()
        changed()
gizmo.addEventListener("dragging-changed", on_dragging_changed)
def on_objectchange():
    if state.mode == "edit":
        editDragMove()
    else:
        tellRoom(True)
    dirty.propValues = True
gizmo.addEventListener("objectChange", on_objectchange)
def applySnap():
    gizmo.setTranslationSnap(0.25 if state.snap else None)
    gizmo.setRotationSnap(15 * DEG if state.snap else None)
    gizmo.setScaleSnap(0.1 if state.snap else None)
def select(list, active):
    state.selected = list.filter(Boolean)
    state.active = active or state.selected[state.selected.length - 1] or None
    if state.mode == "object":
        if state.active and not state.active.userData.zrLocked:
            gizmo.attach(state.active)
        else:
            gizmo.detach()
    syncBoxes()
    tintIcons()
    dirty.outliner = dirty.props = True
    status()
    drawKeys()
    try:
        if window.RadiiCollab and collab:
            RadiiCollab.cursorMoved()
    except Exception as e:
        pass
def setTool(t):
    state.tool = t
    gizmo.setMode(t)
    def each_b_2(b):
        return b.setAttribute("aria-pressed", String(b.dataset.tool == t))
    document.querySelectorAll("#zr-tools [data-tool]").forEach(each_b_2)
def setSpace(s):
    state.space = s
    gizmo.setSpace(s)
    def each_b_3(b):
        return b.setAttribute("aria-pressed", String(b.dataset.space == s))
    document.querySelectorAll("#zr-space [data-space]").forEach(each_b_3)
# clicking: a short click picks (Shift adds or removes), a drag orbits the view
ray = new THREE.Raycaster()
ndc = new THREE.Vector2()
downAt = None
def on_pointerdown(e):
    downAt = {"x": e.clientX, "y": e.clientY, "b": e.button}
    canvas.focus()
canvas.addEventListener("pointerdown", on_pointerdown)
def on_pointerup(e):
    if not downAt or e.button != 0 or downAt.b != 0:
        downAt = None
        return
    moved = Math.hypot(e.clientX - downAt.x, e.clientY - downAt.y)
    downAt = None
    if moved > 5 or gizmo.dragging or performance.now() - lastDrag < 150:
        return
    r = canvas.getBoundingClientRect()
    ndc.set((e.clientX - r.left) / r.width * 2 - 1, -((e.clientY - r.top) / r.height) * 2 + 1)
    ray.setFromCamera(ndc, cam)
    if state.mode == "edit":
        editPick(e.shiftKey)
        return
    meshes = []
    def traverse_visible_fn_o(o):
        if o.isMesh:
            meshes.push(o)
    world.traverseVisible(traverse_visible_fn_o)
    def keep_p(p):
        return p.userData.ref.visible
    hits = ray.intersectObjects(meshes.concat(pickProxies.filter(keep_p)), False)
    hit = hits[0].object.userData.ref or hits[0].object if hits[0] else None
    if not hit:
        if not e.shiftKey:
            select([])
        return
    if e.shiftKey:
        if state.selected.includes(hit) and state.active == hit:
            def keep_o(o):
                return o != hit
            select(state.selected.filter(keep_o))
        else:
            def keep_o_2(o):
                return o != hit
            select(state.selected.filter(keep_o_2).concat(hit), hit)
    else:
        select([hit])
canvas.addEventListener("pointerup", on_pointerup)
def on_dblclick():
    if state.mode == "object" and state.active and state.active.isMesh:
        setMode("edit")
canvas.addEventListener("dblclick", on_dblclick)
# ==================================================================
# EDIT MODE: vertices
# ==================================================================
pivot = new THREE.Object3D()
scene.add(pivot)
def weldedGeometry(g):
    pos = new THREE.BufferGeometry()
    pos.setAttribute("position", g.attributes.position.clone())
    if g.index:
        pos.setIndex(g.index.clone())
    merged = mergeVertices(pos, 1e-5)
    plain = new THREE.BufferGeometry()
    plain.setAttribute("position", merged.attributes.position)
    if merged.index:
        plain.setIndex(merged.index)
    plain.computeVertexNormals()
    plain.computeBoundingSphere()
    return plain
def setMode(m):
    if m == state.mode:
        return
    if m == "edit":
        mesh = state.active
        if not mesh or not mesh.isMesh:
            toast("Pick a mesh first, then press Tab!")
            return
        commit()
        # a shape becomes freely editable vertices (its shape settings no longer apply)
        if not mesh.userData.zr or mesh.userData.zr.prim != "custom" or not mesh.userData.zr.welded:
            old = mesh.geometry
            mesh.geometry = weldedGeometry(old)
            old.dispose()
            mesh.userData.zr = Object.assign({}, mesh.userData.zr or {"kind": "mesh"}, {"prim": "custom", "welded": True})
        pm = new THREE.PointsMaterial({"size": 7, "sizeAttenuation": False, "color": 0x111111, "depthTest": True})
        points = new THREE.Points(mesh.geometry, pm)
        points.matrixAutoUpdate = False
        points.renderOrder = 5
        picked = new THREE.Points(new THREE.BufferGeometry(), new THREE.PointsMaterial({"size": 9, "sizeAttenuation": False, "color": LIME, "depthTest": False}))
        picked.matrixAutoUpdate = False
        picked.renderOrder = 6
        helpers.add(points, picked)
        state.edit = {"mesh": mesh, "points": points, "pickedPts": picked, "picked": Set(), "wire": None}
        wire = new THREE.LineSegments(new THREE.WireframeGeometry(mesh.geometry), new THREE.LineBasicMaterial({"color": 0x111111, "transparent": True, "opacity": 0.45}))
        wire.matrixAutoUpdate = False
        helpers.add(wire)
        state.edit.wire = wire
        gizmo.detach()
        state.mode = "edit"
        hint("Edit Mode: click vertices (Shift adds), Ctrl+A selects all, then drag the gizmo. M merges them. Tab goes back!")
    else:
        ed = state.edit
        if ed:
            helpers.remove(ed.points, ed.pickedPts, ed.wire)
            ed.pickedPts.geometry.dispose()
            ed.wire.geometry.dispose()
            ed.mesh.geometry.computeVertexNormals()
            ed.mesh.geometry.computeBoundingSphere()
            ed.mesh.geometry.computeBoundingBox()
        state.edit = None
        state.mode = "object"
        hint("")
        select(state.selected, state.active)
        changed()
    def each_b_4(b):
        return b.setAttribute("aria-pressed", String(b.dataset.mode == state.mode))
    document.querySelectorAll("#zr-mode [data-mode]").forEach(each_b_4)
    dirty.props = True
    status()
def editPick(add):
    ed = state.edit
    r = canvas.clientHeight or 600
    ray.params.Points.threshold = Math.max(0.02, (cam.top - cam.bottom) / r * 8 if cam.isOrthographicCamera else cam.position.distanceTo(orbit.target) / r * 9)
    ed.points.updateMatrixWorld(True)
    hits = ray.intersectObject(ed.points, False)
    if not hits.length:
        if not add:
            ed.picked.clear()
    else:
        # the hit closest to the ray (not just the nearest one along it)
        def compare_a(a, b):
            return a.distanceToRay - b.distanceToRay
        hits.sort(compare_a)
        i = hits[0].index
        if add:
            if ed.picked.has(i):
                ed.picked.delete(i)
            else:
                ed.picked.add(i)
        else:
            ed.picked.clear()
            ed.picked.add(i)
    editRefresh()
def editSelectAll(on):
    ed = state.edit
    if not ed:
        return
    ed.picked.clear()
    if on:
        cfor let i = 0; i < ed.mesh.geometry.attributes.position.count; i += 1:
            ed.picked.add(i)
    editRefresh()
def editRefresh():
    ed = state.edit
    pos = ed.mesh.geometry.attributes.position
    arr = Float32Array(ed.picked.size * 3)
    k = 0
    c = new THREE.Vector3()
    v = new THREE.Vector3()
    for i in ed.picked:
        v.fromBufferAttribute(pos, i)
        arr.set([v.x, v.y, v.z], k * 3)
        c.add(v)
        k += 1
    ed.pickedPts.geometry.dispose()
    ed.pickedPts.geometry = new THREE.BufferGeometry()
    ed.pickedPts.geometry.setAttribute("position", new THREE.BufferAttribute(arr, 3))
    if ed.picked.size:
        c.multiplyScalar(1 / ed.picked.size).applyMatrix4(ed.mesh.matrixWorld)
        pivot.position.copy(c)
        pivot.quaternion.copy(ed.mesh.getWorldQuaternion(new THREE.Quaternion()) if state.space == "local" else new THREE.Quaternion())
        pivot.scale.set(1, 1, 1)
        pivot.updateMatrixWorld(True)
        gizmo.attach(pivot)
    else:
        gizmo.detach()
    status()
editStart = None
def editDragStart():
    ed = state.edit
    pos = ed.mesh.geometry.attributes.position
    world0 = Map()
    for i in ed.picked:
        world0.set(i, new THREE.Vector3().fromBufferAttribute(pos, i).applyMatrix4(ed.mesh.matrixWorld))
    pivot.updateMatrixWorld(True)
    editStart = {"world0": world0, "inv": pivot.matrixWorld.clone().invert()}
def editDragMove():
    if not editStart:
        return
    ed = state.edit
    pivot.updateMatrixWorld(True)
    m = new THREE.Matrix4().multiplyMatrices(pivot.matrixWorld, editStart.inv)
    toLocal = ed.mesh.matrixWorld.clone().invert()
    pos = ed.mesh.geometry.attributes.position
    v = new THREE.Vector3()
    for i, w0 in editStart.world0:
        v.copy(w0).applyMatrix4(m).applyMatrix4(toLocal)
        pos.setXYZ(i, v.x, v.y, v.z)
    pos.needsUpdate = True
    ed.mesh.geometry.computeVertexNormals()
    ed.mesh.geometry.computeBoundingSphere()
    ed.wire.geometry.dispose()
    ed.wire.geometry = new THREE.WireframeGeometry(ed.mesh.geometry)
    arr = ed.pickedPts.geometry.attributes.position
    k = 0
    for i in ed.picked:
        arr.setXYZ((k++), pos.getX(i), pos.getY(i), pos.getZ(i))
    arr.needsUpdate = True
def editDragEnd():
    editStart = None
    # (a new geometry version, so the room sends the moved vertices)
    z = state.edit and state.edit.mesh.userData.zr
    if z:
        z.gv = (z.gv or 0) + 1
    editRefresh()
def editMerge():
    ed = state.edit
    if not ed or ed.picked.size < 2:
        toast("Pick two or more vertices to merge!")
        return
    commit()
    pos = ed.mesh.geometry.attributes.position
    c = new THREE.Vector3()
    v = new THREE.Vector3()
    for i in ed.picked:
        c.add(v.fromBufferAttribute(pos, i))
    c.multiplyScalar(1 / ed.picked.size)
    for i in ed.picked:
        pos.setXYZ(i, c.x, c.y, c.z)
    mesh = ed.mesh
    setMode("object")
    g = weldedGeometry(mesh.geometry)
    mesh.geometry.dispose()
    mesh.geometry = g
    select([mesh])
    setMode("edit")
    toast("Merged into one vertex!")
# ==================================================================
# SHADING (Z)
# ==================================================================
wireMat = new THREE.MeshBasicMaterial({"color": 0x1a1a1a, "wireframe": True})
solidMat = new THREE.MeshStandardMaterial({"color": 0xbdbdbd, "roughness": 0.75, "metalness": 0})
def setShading(s):
    state.shading = s
    def each_b_5(b):
        return b.setAttribute("aria-pressed", String(b.dataset.shade == s))
    document.querySelectorAll("#zr-shading [data-shade]").forEach(each_b_5)
    applyWorld()
    savePrefs()
def applyWorld(forRender):
    W = state.worldSet
    s = "rendered" if forRender else state.shading
    scene.overrideMaterial = wireMat if s == "wire" else (solidMat if s == "solid" else None)
    own = s == "rendered"
    headlight.visible = hemi.visible = not own
    hemi.intensity = 0.35 if s == "material" else 1.1
    headlight.intensity = 0.6 if s == "material" else 1.7
    scene.environment = studioEnv if s == "material" else (studioEnv if own and W.env else None)
    scene.environmentIntensity = W.envStrength if own else 1
    scene.background = skyTexture(W.bg, W.bg2) if own and W.bg2 else new THREE.Color(W.bg if own else ("#2e2e2e" if s == "wire" else "#3a3a3a"))
    renderer.toneMappingExposure = state.fxSet.exposure or 1 if own else 1
    scene.fog = new THREE.FogExp2(W.fogColor, W.fogDensity) if own and W.fog else None
    renderer.shadowMap.enabled = own and state.renderSet.shadows
    ambient.intensity = W.ambient if own else 0
    renderer.toneMapping = THREE.NoToneMapping if s == "wire" or s == "solid" else THREE.ACESFilmicToneMapping
    # the lights you place only light the Rendered view (Solid and Material use the studio light)
    def traverse_fn_o_3(o):
        if o.isLight:
            o.intensity = (o.userData.zrIntensity if own or s == "material" else 0) if o.userData.zrIntensity != None else o.intensity
    world.traverse(traverse_fn_o_3)
ambient = new THREE.AmbientLight(0xffffff, 0)
# ---------- screen effects: glow (bloom), then tone mapping, then color grading and vignette ----------
def makeComposer(r):
    c = new EffectComposer(r)
    rp = new RenderPass(scene, persp)
    bloom = new UnrealBloomPass(new THREE.Vector2(256, 256), 0.6, 0.4, 0.8)
    grade = new ShaderPass(GradeShader)
    grade.uniforms.tint.value = new THREE.Color("#ffffff")
    c.addPass(rp)
    c.addPass(bloom)
    c.addPass(new OutputPass())
    c.addPass(grade)
    return {"c": c, "rp": rp, "bloom": bloom, "grade": grade}
def fxActive():
    F = state.fxSet
    return not not (state.screenShader or F.bloom or F.saturation != 1 or F.contrast != 1 or F.tintAmount > 0 or F.vignette > 0)
def syncFx(k, camera):
    F = state.fxSet
    k.rp.camera = camera
    k.bloom.enabled = not not F.bloom
    # (the presets' numbers are friendly ones: half strength and a tight radius keep the glow around bright things, not the whole screen)
    k.bloom.strength = F.bloomStrength * 0.5
    k.bloom.threshold = Math.max(0.5, F.bloomThreshold)
    k.bloom.radius = 0.12
    k.grade.uniforms.saturation.value = F.saturation
    k.grade.uniforms.contrast.value = F.contrast
    k.grade.uniforms.tint.value.set(F.tint or "#ffffff")
    k.grade.uniforms.tintAmount.value = F.tintAmount
    k.grade.uniforms.vignette.value = F.vignette
    # the Godot screen shader: rebuilt when its code changes, its values follow the panel
    S = state.screenShader
    key = S.src if S else ""
    if k.gdKey != key:
        if k.gd:
            k.c.removePass(k.gd)
            k.gd.material.dispose()
            k.gd = None
        if S:
            try:
                k.gd = new ShaderPass(screenMaterial(parseGd(S.src), S.values))
                k.c.insertPass(k.gd, 3)
            except Exception as e:
                k.gd = None
        k.gdKey = key
    if k.gd and S:
        try:
            const p = parseGd(S.src)
            live = LIVE.get(k.gd.material)
            def each_u(u):
                if not u.screen and live[gpuName(u)] and S.values and u.name in S.values:
                    live[gpuName(u)].value = uniformValue(u, S.values[u.name])
            p.uniforms.forEach(each_u)
        except Exception as e:
            pass
viewFx = makeComposer(renderer)
# a two-color sky (top to bottom), drawn once per pair of colors
skyCache = Map()
def skyTexture(top, bottom):
    key = top + bottom
    if skyCache.has(key):
        return skyCache.get(key)
    cv = document.createElement("canvas")
    cv.width = 4
    cv.height = 256
    g = cv.getContext("2d")
    gr = g.createLinearGradient(0, 0, 0, 256)
    gr.addColorStop(0, top)
    gr.addColorStop(1, bottom)
    g.fillStyle = gr
    g.fillRect(0, 0, 4, 256)
    t = new THREE.CanvasTexture(cv)
    t.colorSpace = THREE.SRGBColorSpace
    if skyCache.size > 40:
        skyCache.clear()
    skyCache.set(key, t)
    return t
scene.add(ambient)
def lightPower(l, v):
    if v == undefined:
        return l.userData.zrIntensity if l.userData.zrIntensity != None else l.intensity
    l.userData.zrIntensity = v
    l.intensity = v if state.shading == "rendered" or state.shading == "material" else 0
def rememberLights():
    def traverse_fn_o_4(o):
        if o.isLight and o.userData.zrIntensity == None:
            o.userData.zrIntensity = o.intensity
    world.traverse(traverse_fn_o_4)
# ==================================================================
# VIEWS
# ==================================================================
def setCamera(c):
    if c == cam:
        return
    t = orbit.target.clone()
    if c.isOrthographicCamera:
        d = cam.position.distanceTo(t)
        h = d * Math.tan(persp.fov * DEG / 2)
        c.userData.h = h
    c.position.copy(cam.position)
    c.quaternion.copy(cam.quaternion)
    cam = c
    orbit.object = c
    gizmo.camera = c
    resize()
    orbit.update()
def viewFrom(dir):
    t = orbit.target.clone()
    d = Math.max(2, cam.position.distanceTo(t))
    cam.position.copy(t).add(dir.clone().normalize().multiplyScalar(d))
    cam.lookAt(t)
    orbit.update()
    info()
VIEWS = {"front": [new THREE.Vector3(0, 0, 1)], "back": [new THREE.Vector3(0, 0, -1)], "right": [new THREE.Vector3(1, 0, 0)], "left": [new THREE.Vector3(-1, 0, 0)], "top": [new THREE.Vector3(0, 1, 0.0001)], "bottom": [new THREE.Vector3(0, -1, 0.0001)]}
viewName = "User"
def view(name):
    viewName = name[0].toUpperCase() + name.slice(1)
    if name != "user" and cam == persp:
        setCamera(ortho)
    viewFrom(VIEWS[name][0])
def toggleOrtho():
    setCamera(ortho if cam == persp else persp)
    viewName = "User"
    info()
def frameObjects(list):
    const box = new THREE.Box3()
    def each_o_2(o):
        box.expandByObject(o)
        o.updateMatrixWorld(True)
        def traverse_fn_x(x):
            if not x.isMesh and x.name != "__target":
                box.expandByPoint(x.getWorldPosition(new THREE.Vector3()))
        o.traverse(traverse_fn_x)
    (list if list.length else world.children).forEach(each_o_2)
    if box.isEmpty():
        box.set(new THREE.Vector3(-1, -1, -1), new THREE.Vector3(1, 1, 1))
    c = box.getCenter(new THREE.Vector3())
    r = Math.max(0.5, box.getSize(new THREE.Vector3()).length() / 2)
    dir = cam.position.clone().sub(orbit.target).normalize()
    orbit.target.copy(c)
    cam.position.copy(c).add(dir.multiplyScalar(r / Math.sin(persp.fov * DEG / 2) * 1.05))
    if cam.isOrthographicCamera:
        cam.userData.h = r * 1.15
    resize()
    orbit.update()
def lookThroughSceneCamera():
    c = sceneCameraObj()
    if not c:
        toast("Add a camera first (Add, Camera)!")
        return
    if cam != persp:
        setCamera(persp)
    c.updateMatrixWorld(True)
    persp.position.setFromMatrixPosition(c.matrixWorld)
    persp.quaternion.setFromRotationMatrix(c.matrixWorld)
    persp.fov = c.fov
    persp.updateProjectionMatrix()
    fwd = new THREE.Vector3(0, 0, -1).applyQuaternion(persp.quaternion)
    orbit.target.copy(persp.position).add(fwd.multiplyScalar(5))
    viewName = "Camera"
    info()
def sceneCameraObj():
    c = None
    def traverse_fn_o_5(o):
        if o.isCamera and (not c or o.uuid == state.sceneCamera):
            c = o
    world.traverse(traverse_fn_o_5)
    return c
def info():
    $("zr-view-info").textContent = ("User " if viewName == "User" else viewName + " ") + ("Orthographic" if cam.isOrthographicCamera else "Perspective") + ("  ·  Edit Mode" if state.mode == "edit" else "")
def on_start():
    if viewName != "User":
        viewName = "User"
        info()
    persp.fov = 50 if persp.fov == 50 else persp.fov
orbit.addEventListener("start", on_start)
# the little axis gizmo in the corner
gz = $("zr-gizmo")
gctx = gz.getContext("2d")
def drawGizmo():
    w = gz.width
    h = gz.height
    c = w / 2
    r = w * 0.36
    gctx.clearRect(0, 0, w, h)
    q = cam.quaternion.clone().invert()
    def flat_map([n, v, col]):
        return [[n, v.clone().applyQuaternion(q), col, True], ["-" + n, v.clone().negate().applyQuaternion(q), col, False]]
    def compare_a_2(a, b):
        return a[1].z - b[1].z
    axes = [["X", new THREE.Vector3(1, 0, 0), "#ff4d5e"], ["Y", new THREE.Vector3(0, 1, 0), "#8bdc1a"], ["Z", new THREE.Vector3(0, 0, 1), "#3f8cff"]].flatMap(flat_map).sort(compare_a_2)
    gz._axes = []
    def each_2([n, v, col, pos]):
        x = c + v.x * r
        y = c - v.y * r
        if pos:
            gctx.strokeStyle = col
            gctx.lineWidth = 3
            gctx.beginPath()
            gctx.moveTo(c, c)
            gctx.lineTo(x, y)
            gctx.stroke()
        gctx.fillStyle = col if pos else "rgba(0,0,0,.35)"
        gctx.strokeStyle = col
        gctx.lineWidth = 2
        gctx.beginPath()
        gctx.arc(x, y, 11 if pos else 8, 0, Math.PI * 2)
        gctx.fill()
        gctx.stroke()
        if pos:
            gctx.fillStyle = "#111"
            gctx.font = "bold 12px system-ui"
            gctx.textAlign = "center"
            gctx.textBaseline = "middle"
            gctx.fillText(n, x, y + 0.5)
        gz._axes.push({"n": n, "x": x, "y": y})
    axes.forEach(each_2)
def on_click(e):
    r = gz.getBoundingClientRect()
    sx = gz.width / r.width
    x = (e.clientX - r.left) * sx
    y = (e.clientY - r.top) * sx
    best = None
    bd = 18
    def each_a(a):
        d = Math.hypot(a.x - x, a.y - y)
        if d < bd:
            bd = d
            best = a
    (gz._axes or []).forEach(each_a)
    if not best:
        return
    js(r"""({ X: () => view('right'), '-X': () => view('left'), Y: () => view('top'), '-Y': () => view('bottom'), Z: () => view('front'), '-Z': () => view('back') })[best.n]();""")
gz.addEventListener("click", on_click)
# ==================================================================
# UNDO / REDO, SAVE / LOAD
# ==================================================================
undoStack = []
redoStack = []
def snapshot():
    return JSON.stringify(serialize())
def commit():
    try:
        undoStack.push(snapshot())
        if undoStack.length > 60:
            undoStack.shift()
        redoStack.length = 0
    except Exception as e:
        pass
def undo():
    if state.mode == "edit":
        setMode("object")
    if not undoStack.length:
        toast("Nothing to undo!")
        return
    redoStack.push(snapshot())
    restore(JSON.parse(undoStack.pop()), True)
def redo():
    if state.mode == "edit":
        setMode("object")
    if not redoStack.length:
        toast("Nothing to redo!")
        return
    undoStack.push(snapshot())
    restore(JSON.parse(redoStack.pop()), True)
def serialize():
    rememberLights()
    # lights save at full power whatever the viewport shows
    const saved = []
    def traverse_fn_o_6(o):
        if o.isLight and o.userData.zrIntensity != None:
            saved.push([o, o.intensity])
            o.intensity = o.userData.zrIntensity
    world.traverse(traverse_fn_o_6)
    # built-in shapes are rebuilt from their settings when a scene opens, so their vertices stay out of the file
    swaps = []
    def traverse_fn_o_7(o):
        z = o.userData.zr
        if o.isMesh and z and z.prim and PRIMS[z.prim]:
            swaps.push([o, o.geometry])
            o.geometry = EMPTY_GEOMETRY
    world.traverse(traverse_fn_o_7)
    let json
    try:
        json = world.toJSON()
    finally:
        def each_3([o, g]):
            o.geometry = g
        swaps.forEach(each_3)
    def each_4([o, i]):
        o.intensity = i
    saved.forEach(each_4)
    def map_o(o):
        return o.uuid
    return {"format": "zonerider", "version": 1, "scene": json, "settings": {"world": state.worldSet, "render": state.renderSet, "fx": state.fxSet, "screenShader": state.screenShader, "comments": state.comments or [], "frame": state.frame, "end": state.end, "fps": state.fps, "sceneCamera": state.sceneCamera}, "selected": state.selected.map(map_o), "active": state.active.uuid if state.active else None}
objLoader = new THREE.ObjectLoader()
EMPTY_GEOMETRY = new THREE.BufferGeometry()
def restore(data, keepView):
    if not data or data.format != "zonerider" or not data.scene:
        raise Error("This is not a Zonerider scene!")
    loaded = objLoader.parse(data.scene)
    if state.mode == "edit":
        setMode("object")
    gizmo.detach()
    while world.children.length:
        world.remove(world.children[0])
    def each_c(c):
        return world.add(c)
    loaded.children.slice().forEach(each_c)
    def traverse_fn_o_8(o):
        z = o.userData.zr
        if o.isLight:
            attachTarget(o)
            if o.userData.zrIntensity != None:
                o.intensity = o.userData.zrIntensity
            if o.shadow:
                o.shadow.mapSize.set(2048, 2048)
        if o.isMesh and z and z.prim and PRIMS[z.prim]:
            o.geometry.dispose()
            o.geometry = primGeometry(z.prim, Object.assign({}, PRIMS[z.prim].params, z.params or {}))
    world.traverse(traverse_fn_o_8)
    hydrateAll()
    s = data.settings or {}
    Object.assign(state.worldSet, s.world or {})
    Object.assign(state.renderSet, s.render or {})
    state.fxSet = Object.assign({}, FX_DEFAULTS, s.fx or {})
    state.comments = s.comments or []
    state.screenShader = s.screenShader or None
    if not s.world or s.world.bg2 == undefined:
        state.worldSet.bg2 = ""
    state.end = s.end or state.end
    state.fps = s.fps or state.fps
    state.sceneCamera = s.sceneCamera or None
    setFrameRange()
    byId = Map()
    def traverse_fn_o_9(o):
        return byId.set(o.uuid, o)
    world.traverse(traverse_fn_o_9)
    syncHelpers()
    def map_u(u):
        return byId.get(u)
    select((data.selected or []).map(map_u).filter(Boolean), byId.get(data.active))
    applyWorld()
    goFrame(s.frame or state.frame, True)
    changed(True)
    if not keepView:
        frameObjects([])
saveTimer = 0
def changed(quiet):
    syncHelpers()
    syncBoxes()
    tintIcons()
    dirty.outliner = dirty.props = True
    status()
    drawKeys()
    rememberLights()
    applyWorld()
    tellRoom()
    clearTimeout(saveTimer)
    saveTimer = setTimeout(autosave, 600)
# live collaboration: every local change goes to the room (Radii Collab compares and sends only what changed)
collab = None
roomT = 0
def tellRoom(soon):
    RC = window.RadiiCollab
    if not collab or not RC or not RC.isLive or not RC.isLive() or RC.isApplying():
        return
    if soon:
        now = performance.now()
        if now - roomT < 90:
            return
        roomT = now
    RC.changed()
# after someone else's change: redraw everything that depends on the scene (but no undo step, and no echo)
def afterRemote():
    syncHelpers()
    def inWorld(o):
        cfor let p = o; p; p = p.parent:
            if p == world:
                return True
        return False
    keep = state.selected.filter(inWorld)
    select(keep, state.active if keep.includes(state.active) else keep[keep.length - 1])
    rememberLights()
    applyWorld()
    setFrameRange()
    dirty.outliner = dirty.props = True
    status()
    drawKeys()
    clearTimeout(saveTimer)
    saveTimer = setTimeout(autosave, 600)
def autosave():
    if EMBED:
        return
    try:
        localStorage.setItem(STORE, snapshot())
    except Exception as e:
        toast("This scene is too big to keep in the browser: use File, Save to keep it!")
def savePrefs():
    try:
        localStorage.setItem(PREFS, JSON.stringify({"fxCollection": state.fxCollection, "fxApplyMat": state.fxApplyMat, "fxApplyScene": state.fxApplyScene, "shading": state.shading, "snap": state.snap, "tool": state.tool, "space": state.space, "left": not $("zr-app").classList.contains("zr-no-left"), "right": not $("zr-app").classList.contains("zr-no-right")}))
    except Exception as e:
        pass
def download(name, data, type):
    blob = data if isinstance(data, Blob) else Blob([data], {"type": type or "application/octet-stream"})
    a = document.createElement("a")
    a.href = URL.createObjectURL(blob)
    a.download = name
    document.body.appendChild(a)
    a.click()
    a.remove()
    def later():
        return URL.revokeObjectURL(a.href)
    setTimeout(later, 4000)
def saveFile():
    download("scene.zr", JSON.stringify(serialize()), "application/json")
    toast("Saved scene.zr!")
def newScene(ask=True):
    def go():
        if window.RadiiDocs:
            RadiiDocs.archive()
        commit()
        if state.mode == "edit":
            setMode("object")
        while world.children.length:
            world.remove(world.children[0])
        state.sceneCamera = None
        addPrim("cube", {"at": new THREE.Vector3(0, 1, 0)})
        l = addLight("point")
        l.position.set(4, 5, 2)
        addCamera()
        select([world.children[0]])
        goFrame(1, True)
        orbit.target.set(0, 0.8, 0)
        persp.position.set(7.5, 5.5, 9)
        orbit.update()
        changed()
    if not ask:
        go()
        return
    def then_ok(ok):
        if ok:
            go()
    confirmDlg("New scene", "Start a new scene? The one you have now is kept in File > Documents (and you can still Undo)!", "New Scene").then(then_ok)
# ==================================================================
# IMPORT / EXPORT
# ==================================================================
def readFile(file):
    name = file.name.toLowerCase()
    reader = FileReader()
    asText = regex(r"\.(zr|json|obj|gltf|gdshader)$", "").test(name)
    def onload_2():
        try:
            if regex(r"\.(zr|json)$", "").test(name):
                commit()
                restore(JSON.parse(reader.result))
                toast("Opened " + file.name + "!")
                return
            if regex(r"\.gdshader$", "").test(name):
                openGdText(reader.result, file.name)
                return
            if regex(r"\.(glb|gltf)$", "").test(name):
                def parse_fn_gltf(gltf):
                    importGroup(gltf.scene, file.name)
                def parse_fn_err(err):
                    return toast("Could not read that glTF: " + (err and err.message or err))
                new GLTFLoader().parse(reader.result, "", parse_fn_gltf, parse_fn_err)
                return
            if regex(r"\.obj$", "").test(name):
                importGroup(new OBJLoader().parse(reader.result), file.name)
                return
            if regex(r"\.stl$", "").test(name):
                g = new STLLoader().parse(reader.result)
                g.computeVertexNormals()
                m = new THREE.Mesh(g, newMaterial())
                importGroup(m, file.name)
                return
            toast("Zonerider opens .zr, .glb, .gltf, .obj and .stl files!")
        except Exception as e:
            toast("Could not open " + file.name + ": " + e.message)
    reader.onload = onload_2
    if asText:
        reader.readAsText(file)
    else:
        reader.readAsArrayBuffer(file)
def importGroup(obj, fileName):
    obj.name = obj.name or fileName.replace(regex(r"\.[^.]+$", ""), "")
    def traverse_fn_o_10(o):
        if o.isMesh:
            o.castShadow = o.receiveShadow = True
            o.userData.zr = {"kind": "mesh", "prim": "custom"}
            if not o.material or Array.isArray(o.material):
                return
            if not o.material.isMeshStandardMaterial:
                c = o.material.color.getHex() if o.material.color else 0xcccccc
                o.material = newMaterial(c)
        elif o != obj and not o.userData.zr:
            o.userData.zr = {"kind": "empty"}
        if o.isLight:
            o.userData.zr = {"kind": "light", "light": "spot" if o.isSpotLight else ("sun" if o.isDirectionalLight else "point")}
            attachTarget(o)
    obj.traverse(traverse_fn_o_10)
    if not obj.userData.zr:
        obj.userData.zr = {"kind": "mesh" if obj.isMesh else "empty", "prim": "custom" if obj.isMesh else undefined}
    obj.name = uniqueName(obj.name)
    addObject(obj)
    frameObjects([obj])
    toast("Brought in " + fileName + "!")
def animationClips():
    tracks = []
    def traverse_fn_o_11(o):
        keys = o.userData.zr and o.userData.zr.keys
        if not keys or keys.length < 2:
            return
        def map_k(k):
            return (k.f - 1) / state.fps
        t = keys.map(map_k)
        def flat_map_k(k):
            return k.p
        tracks.push(new THREE.VectorKeyframeTrack(o.uuid + ".position", t, keys.flatMap(flat_map_k)))
        def flat_map_k_2(k):
            return k.q
        tracks.push(new THREE.QuaternionKeyframeTrack(o.uuid + ".quaternion", t, keys.flatMap(flat_map_k_2)))
        def flat_map_k_3(k):
            return k.s
        tracks.push(new THREE.VectorKeyframeTrack(o.uuid + ".scale", t, keys.flatMap(flat_map_k_3)))
    world.traverse(traverse_fn_o_11)
    return [new THREE.AnimationClip("Zonerider", -1, tracks)] if tracks.length else []
# While exporting: lights at their full power (the Solid view dims them) and without their hidden aim helpers
# (a glTF light shines down its own -Z, just like Zonerider's, so Godot, Blender and others aim it the same way)
def exportReady():
    rememberLights()
    undoList = []
    def traverse_fn_o_12(o):
        if not o.isLight:
            return
        if o.userData.zrIntensity != None:
            was = o.intensity
            o.intensity = o.userData.zrIntensity
            def push_fn():
                o.intensity = was
            undoList.push(push_fn)
        def find_c_2(c):
            return c.name == "__target"
        t = o.children.find(find_c_2)
        if t:
            o.remove(t)
            def push_fn_2():
                o.add(t)
                o.target = t
            undoList.push(push_fn_2)
    world.traverse(traverse_fn_o_12)
    def fn_2():
        def each_f(f):
            return f()
        return undoList.reverse().forEach(each_f)
    return fn_2
async def exportAs(kind):
    if state.mode == "edit":
        setMode("object")
    only = state.selected if state.selected.length else None
    done = exportReady()
    try:
        def fn_3():
            g = new THREE.Group()
            g.name = "Selection"
            def each_o_3(o):
                return g.add(o.clone())
            only.forEach(each_o_3)
            return g
        target = fn_3() if only else world
        if kind == "glb" or kind == "gltf":
            res = await new GLTFExporter().parseAsync(target, {"binary": kind == "glb", "animations": [] if only else animationClips(), "onlyVisible": True})
            if kind == "glb":
                download("scene.glb", res, "model/gltf-binary")
            else:
                download("scene.gltf", JSON.stringify(res, None, 1), "model/gltf+json")
            toast("Exported scene." + kind + (" (just the selection)" if only else "") + "!")
        elif kind == "obj":
            download("scene.obj", new OBJExporter().parse(target), "text/plain")
            toast("Exported scene.obj!")
        elif kind == "stl":
            download("scene.stl", new STLExporter().parse(target, {"binary": True}), "model/stl")
            toast("Exported scene.stl!")
    except Exception as e:
        toast("Export failed: " + (e and e.message or e))
    finally:
        done()
        applyWorld()
def on_change(e):
    f = e.target.files[0]
    if f:
        readFile(f)
    e.target.value = ""
$("zr-file").addEventListener("change", on_change)
def pickFile(accept):
    i = $("zr-file")
    i.accept = accept or ".zr,.json,.glb,.gltf,.obj,.stl,.gdshader"
    i.click()
def on_dragover(e):
    e.preventDefault()
    $("zr-drop").classList.add("on")
viewEl.addEventListener("dragover", on_dragover)
def on_dragleave(e):
    if not viewEl.contains(e.relatedTarget):
        $("zr-drop").classList.remove("on")
viewEl.addEventListener("dragleave", on_dragleave)
def on_drop(e):
    e.preventDefault()
    $("zr-drop").classList.remove("on")
    f = e.dataTransfer.files[0]
    if f:
        readFile(f)
viewEl.addEventListener("drop", on_drop)
# ==================================================================
# OBJECT OPERATIONS
# ==================================================================
def del_():
    if state.mode == "edit":
        toast("Deleting vertices is not here yet: merge them with M instead!")
        return
    if not state.selected.length:
        return
    commit()
    def each_o_4(o):
        if o.parent:
            o.parent.remove(o)
        if o.uuid == state.sceneCamera:
            state.sceneCamera = None
    state.selected.forEach(each_o_4)
    select([])
    changed()
def duplicate():
    if not state.selected.length:
        return
    commit()
    def map_o_2(o):
        c = o.clone()
        def traverse_fn_x_2(x):
            x.userData = JSON.parse(JSON.stringify(x.userData or {}))
            if x.isMesh:
                x.geometry = x.geometry.clone()
                def map_m(m):
                    return m.clone()
                x.material = x.material.map(map_m) if Array.isArray(x.material) else x.material.clone()
            if x.isLight:
                attachTarget(x)
        c.traverse(traverse_fn_x_2)
        c.name = uniqueName(o.name.replace(regex(r"\.\d{3}$", ""), ""))
        c.position.x += 0.5
        c.position.z += 0.5
        hydrateAll(c)
        (o.parent or world).add(c)
        return c
    copies = state.selected.map(map_o_2)
    select(copies)
    changed()
    setTool("translate")
    toast("Duplicated! Drag the arrows to place the copy!")
def hideSel(on):
    commit()
    if on == False:
        def traverse_fn_o_13(o):
            if o.userData.zrHidden:
                o.visible = True
                del o.userData.zrHidden
        world.traverse(traverse_fn_o_13)
    else:
        def each_o_5(o):
            o.visible = False
            o.userData.zrHidden = True
        state.selected.forEach(each_o_5)
        select([])
    changed()
def parentSel():
    if state.selected.length < 2 or not state.active:
        toast("Select the children, then the parent last (Shift+click), then Ctrl+P!")
        return
    commit()
    def keep_o_3(o):
        return o != state.active
    def each_o_6(o):
        return state.active.attach(o)
    state.selected.filter(keep_o_3).forEach(each_o_6)
    changed()
    toast("Parented to " + state.active.name + "!")
def clearParent():
    commit()
    def each_o_7(o):
        return world.attach(o)
    state.selected.forEach(each_o_7)
    changed()
def applyTransform():
    # bakes position, rotation and scale into the vertices, like Blender's Ctrl+A
    def keep_o_4(o):
        return o.isMesh
    meshes = state.selected.filter(keep_o_4)
    if not meshes.length:
        toast("Select a mesh first!")
        return
    commit()
    def each_m(m):
        m.updateMatrix()
        g = m.geometry.clone()
        g.applyMatrix4(m.matrix)
        m.geometry.dispose()
        m.geometry = g
        m.position.set(0, 0, 0)
        m.rotation.set(0, 0, 0)
        m.scale.set(1, 1, 1)
        m.userData.zr = Object.assign({}, m.userData.zr, {"prim": "custom", "welded": False})
    meshes.forEach(each_m)
    changed()
    toast("Transforms applied to the vertices!")
def originToGeometry():
    def keep_o_5(o):
        return o.isMesh
    meshes = state.selected.filter(keep_o_5)
    if not meshes.length:
        return
    commit()
    def each_m_2(m):
        m.geometry.computeBoundingBox()
        c = m.geometry.boundingBox.getCenter(new THREE.Vector3())
        g = m.geometry.clone()
        g.translate(-c.x, -c.y, -c.z)
        m.geometry.dispose()
        m.geometry = g
        m.position.add(c.applyQuaternion(m.quaternion).multiply(m.scale))
        m.userData.zr = Object.assign({}, m.userData.zr, {"prim": "custom", "welded": False})
    meshes.forEach(each_m_2)
    changed()
def setShade(smooth):
    commit()
    def keep_o_6(o):
        return o.isMesh
    def each_m_3(m):
        m.material.flatShading = not smooth
        m.material.needsUpdate = True
    state.selected.filter(keep_o_6).forEach(each_m_3)
    changed()
def snapToFloor():
    commit()
    def each_o_8(o):
        const b = new THREE.Box3().setFromObject(o)
        if not b.isEmpty():
            o.position.y -= b.min.y
    state.selected.forEach(each_o_8)
    changed()
# ==================================================================
# ANIMATION
# ==================================================================
def setFrameRange():
    $("zr-frame").max = state.end
    $("zr-end").value = state.end
    $("zr-fps").value = state.fps
def insertKey():
    list = state.selected if state.selected.length else []
    if not list.length:
        toast("Select something to keyframe!")
        return
    commit()
    def each_o_9(o):
        z = (o.userData.zr := o.userData.zr or {"kind": "empty"})
        def keep_k(k):
            return k.f != state.frame
        keys = (z.keys or []).filter(keep_k)
        keys.push({"f": state.frame, "p": o.position.toArray(), "q": o.quaternion.toArray(), "s": o.scale.toArray()})
        def compare_a_3(a, b):
            return a.f - b.f
        keys.sort(compare_a_3)
        z.keys = keys
    list.forEach(each_o_9)
    changed()
    toast("Keyframe at frame " + state.frame + "!")
def removeKey():
    n = 0
    commit()
    def each_o_10(o):
        z = o.userData.zr
        if z and z.keys:
            const b = z.keys.length
            def keep_k_2(k):
                return k.f != state.frame
            z.keys = z.keys.filter(keep_k_2)
            n += b - z.keys.length
    state.selected.forEach(each_o_10)
    changed()
    toast("Keyframe removed!" if n else "No keyframe on this frame!")
qa = new THREE.Quaternion()
qb = new THREE.Quaternion()
def poseAt(o, f):
    keys = o.userData.zr and o.userData.zr.keys
    if not keys or not keys.length:
        return
    a = keys[0]
    let b = keys[keys.length - 1]
    if f <= a.f:
        b = a
    elif f >= b.f:
        a = b
    else:
        cfor let i = 0; i < keys.length - 1; i += 1:
            if keys[i].f <= f and keys[i + 1].f >= f:
                a = keys[i]
                b = keys[i + 1]
                break
    t = 0 if a == b else (f - a.f) / (b.f - a.f)
    o.position.fromArray(a.p).lerp(new THREE.Vector3().fromArray(b.p), t)
    qa.fromArray(a.q)
    qb.fromArray(b.q)
    o.quaternion.slerpQuaternions(qa, qb, t)
    o.scale.fromArray(a.s).lerp(new THREE.Vector3().fromArray(b.s), t)
def goFrame(f, quiet):
    state.frame = Math.max(1, Math.min(state.end, Math.round(f)))
    $("zr-frame").value = state.frame
    $("zr-frame-n").value = state.frame
    def traverse_fn_o_14(o):
        return poseAt(o, state.frame)
    world.traverse(traverse_fn_o_14)
    dirty.propValues = True
    if not quiet:
        status()
playT = 0
playAcc = 0
def play(on):
    state.playing = not state.playing if on == undefined else on
    $("zr-play").innerHTML = ico("pause" if state.playing else "play")
    playT = performance.now()
    playAcc = 0
def drawKeys():
    set = Set()
    list = state.selected if state.selected.length else []
    def fn_4():
        a = []
        def traverse_fn_o_15(o):
            return a.push(o)
        world.traverse(traverse_fn_o_15)
        return a
    src = list if list.length else fn_4()
    def each_o_11(o):
        k = o.userData.zr and o.userData.zr.keys
        if k:
            def each_x(x):
                return set.add(x.f)
            k.forEach(each_x)
    src.forEach(each_o_11)
    def map_f(f):
        return "<i style=\"left:" + (f - 1) / Math.max(1, state.end - 1) * 100 + "%\" title=\"Keyframe " + f + "\"></i>"
    $("zr-keys").innerHTML = [*set].map(map_f).join("")
# ==================================================================
# RENDER (F12) AND RENDER ANIMATION
# ==================================================================
def renderCamera(w, h):
    c = sceneCameraObj()
    if c:
        const k = c.clone()
        c.updateMatrixWorld(True)
        k.matrixAutoUpdate = False
        k.matrix.copy(c.matrixWorld)
        k.matrixWorld.copy(c.matrixWorld)
        k.aspect = w / h
        k.updateProjectionMatrix()
        return k
    const k = persp.clone()
    k.position.copy(cam.position)
    k.quaternion.copy(cam.quaternion)
    k.aspect = w / h
    k.updateProjectionMatrix()
    return k
def withRenderSetup(fn):
    hv = helpers.visible
    gv = gizmoHelper.visible
    sh = state.shading
    helpers.visible = False
    gizmoHelper.visible = False
    state.shading = "rendered"
    applyWorld(True)
    def traverse_fn_o_16(o):
        if o.isLight and o.userData.zrIntensity != None:
            o.intensity = o.userData.zrIntensity
    world.traverse(traverse_fn_o_16)
    try:
        return fn()
    finally:
        helpers.visible = hv
        gizmoHelper.visible = gv
        state.shading = sh
        applyWorld()
def offRenderer(w, h):
    r = new THREE.WebGLRenderer({"antialias": True, "preserveDrawingBuffer": True, "alpha": not not state.renderSet.transparent})
    r.setPixelRatio(1)
    r.setSize(w, h, False)
    r.outputColorSpace = THREE.SRGBColorSpace
    r.toneMapping = THREE.ACESFilmicToneMapping
    r.toneMappingExposure = state.fxSet.exposure or 1
    # (screen effects ride along, except on a see-through background)
    if fxActive() and not state.renderSet.transparent:
        r.zrFx = makeComposer(r)
        r.zrFx.c.setSize(w, h)
    r.shadowMap.enabled = not not state.renderSet.shadows
    r.shadowMap.type = THREE.PCFSoftShadowMap
    return r
def renderImage():
    w = Math.max(16, Math.min(8192, state.renderSet.w | 0))
    h = Math.max(16, Math.min(8192, state.renderSet.h | 0))
    def with_render_setup_fn():
        r = offRenderer(w, h)
        bg = scene.background
        if state.renderSet.transparent:
            scene.background = None
        rc = renderCamera(w, h)
        if r.zrFx:
            syncFx(r.zrFx, rc)
            r.zrFx.c.render()
        else:
            r.render(scene, rc)
        scene.background = bg
        u = r.domElement.toDataURL("image/png")
        r.dispose()
        return u
    url = withRenderSetup(with_render_setup_fn)
    def run_2():
        return download("render.png", dataURLBlob(url))
    dialog("Render", "<img src=\"" + url + "\" alt=\"Rendered image\"><p class=\"zr-note\">" + w + " × " + h + (", from " + esc(sceneCameraObj().name) if sceneCameraObj() else ", from the viewport (add a camera to frame it yourself)") + "!</p>", [{"label": "Download PNG", "primary": True, "run": run_2}, {"label": "Close"}])
def dataURLBlob(u):
    const b = atob(u.split(",")[1])
    a = Uint8Array(b.length)
    cfor let i = 0; i < b.length; i += 1:
        a[i] = b.charCodeAt(i)
    return Blob([a], {"type": "image/png"})
async def renderAnimation():
    if not window.MediaRecorder:
        toast("This browser cannot record video!")
        return
    w = Math.max(16, Math.min(3840, state.renderSet.w | 0))
    h = Math.max(16, Math.min(2160, state.renderSet.h | 0))
    r = offRenderer(w, h)
    types = ["video/webm;codecs=vp9", "video/webm", "video/mp4"]
    def find_t(t):
        return MediaRecorder.isTypeSupported(t)
    type = types.find(find_t) or ""
    stream = r.domElement.captureStream(0)
    track = stream.getVideoTracks()[0]
    rec = MediaRecorder(stream, {"mimeType": type, "videoBitsPerSecond": 12e6} if type else {})
    chunks = []
    def ondataavailable_2(e):
        if e.data.size:
            chunks.push(e.data)
    rec.ondataavailable = ondataavailable_2
    def fn_res(res):
        rec.onstop = res
    done = Promise(fn_res)
    rec.start()
    keep = state.frame
    hint("Rendering the animation… " + state.end + " frames!")
    cfor let f = 1; f <= state.end; f += 1:
        goFrame(f, True)
        def with_render_setup_fn_2():
            rc = renderCamera(w, h)
            if r.zrFx:
                syncFx(r.zrFx, rc)
                r.zrFx.c.render()
            else:
                r.render(scene, rc)
        withRenderSetup(with_render_setup_fn_2)
        if track.requestFrame:
            track.requestFrame()
        def fn_res_2(res):
            return setTimeout(res, 1000 / state.fps)
        await Promise(fn_res_2)
        if f % 10 == 0:
            hint("Rendering the animation… frame " + f + " of " + state.end + "!")
    rec.stop()
    await done
    r.dispose()
    hint("")
    goFrame(keep)
    ext = "mp4" if regex(r"mp4", "").test(rec.mimeType or type) else "webm"
    download("animation." + ext, Blob(chunks, {"type": rec.mimeType or type or "video/webm"}))
    toast("Animation rendered: animation." + ext + "!")
# ==================================================================
# UI: toast, hint, dialogs, menus
# ==================================================================
toastT = 0
def toast(m):
    t = $("zr-toast")
    t.textContent = m
    t.classList.add("on")
    clearTimeout(toastT)
    def later_2():
        return t.classList.remove("on")
    toastT = setTimeout(later_2, 2600)
def hint(m):
    h = $("zr-view-hint")
    h.textContent = m
    h.classList.toggle("on", not not m)
    info()
def dialog(title, html, buttons):
    back = document.createElement("div")
    back.className = "zr-dlg-back"
    back.innerHTML = "<div class=\"zr-dlg\" role=\"dialog\" aria-label=\"" + esc(title) + "\"><header><span>" + esc(title) + "</span><button type=\"button\" class=\"zr-mini\" data-x aria-label=\"Close\">" + ico("x") + "</button></header><div class=\"body\">" + html + "</div><div class=\"foot\"></div></div>"
    foot = back.querySelector(".foot")
    def fn_resolve(resolve):
        def close(v):
            back.remove()
            document.removeEventListener("keydown", onKey, True)
            resolve(v)
        def each_b_6(b):
            el = document.createElement("button")
            el.type = "button"
            el.className = "zr-btn" + (" primary" if b.primary else "")
            el.textContent = b.label
            def on_click_2():
                keep = b.run(back) if b.run else undefined
                if not b.stay:
                    close(b.value if b.value != undefined else keep)
            el.addEventListener("click", on_click_2)
            foot.appendChild(el)
        (buttons or [{"label": "OK", "primary": True}]).forEach(each_b_6)
        def on_click_3():
            return close(None)
        back.querySelector("[data-x]").addEventListener("click", on_click_3)
        def on_mousedown(e):
            if e.target == back:
                close(None)
        back.addEventListener("mousedown", on_mousedown)
        def onKey(e):
            if e.key == "Escape":
                e.stopPropagation()
                close(None)
        document.addEventListener("keydown", onKey, True)
        document.body.appendChild(back)
    return Promise(fn_resolve)
def confirmDlg(title, text, ok):
    return dialog(title, "<p>" + esc(text) + "</p>", [{"label": "Cancel", "value": False}, {"label": ok or "OK", "primary": True, "value": True}])
def file_2():
    def fn_5():
        return newScene()
    def fn_6():
        if window.RadiiDocs:
            RadiiDocs.openDialog()
    def fn_7():
        return pickFile(".zr,.json")
    def fn_8():
        return pickFile(".glb,.gltf")
    def fn_9():
        return pickFile(".obj")
    def fn_10():
        return pickFile(".stl")
    def fn_11():
        return pickFile(".gdshader")
    def fn_12():
        return exportAs("glb")
    def fn_13():
        return exportAs("gltf")
    def fn_14():
        return exportAs("obj")
    def fn_15():
        return exportAs("stl")
    def fn_16():
        def find_x(x):
            return x.material.userData.gdshader
        m = selectedMeshes().find(find_x)
        if m:
            download((m.name or "material") + ".gdshader", m.material.userData.gdshader, "text/plain")
        elif state.screenShader:
            download("screen.gdshader", state.screenShader.src, "text/plain")
        else:
            toast("Select an object with a shader first!")
    def fn_17():
        if window.RadiiCollab:
            RadiiCollab.toggle("people")
    def fn_18():
        if window.RadiiFile:
            RadiiFile.open()
    return [["New Scene", "Ctrl N", fn_5, "plus"], ["Documents…", "", fn_6, "folder"], ["Open…", "Ctrl O", fn_7, "folder"], ["Save (.zr)", "Ctrl S", saveFile, "save"], "-", ["Import glTF / GLB…", "", fn_8, "import"], ["Import OBJ…", "", fn_9, "import"], ["Import STL…", "", fn_10, "import"], ["Open .gdshader (Godot shader)…", "", fn_11, "sparkle"], "-", ["Export GLB", "", fn_12, "export"], ["Export glTF", "", fn_13, "export"], ["Export OBJ", "", fn_14, "export"], ["Export STL (3D printing)", "", fn_15, "export"], ["Export shader (.gdshader)", "", fn_16, "export"], "-", ["Share and collaborate…", "", fn_17, "people"], ["New file in a new tab", "", fn_18, "newtab"]]
def edit_2():
    def fn_19():
        return selectAll(True)
    def fn_20():
        return selectAll(False)
    return [["Undo", "Ctrl Z", undo, "undo"], ["Redo", "Ctrl Shift Z", redo, "redo"], "-", ["Select All", "Ctrl A", fn_19, ""], ["Select None", "Alt A", fn_20, ""], "-", ["Duplicate", "Shift D", duplicate, "duplicate"], ["Delete", "X", del_, "trash"]]
def add_2():
    def map_k_2(k):
        def fn_21():
            return addPrim(k)
        return [PRIMS[k].label, "", fn_21, PRIMS[k].icon]
    def fn_22():
        return addLight("point")
    def fn_23():
        return addLight("sun")
    def fn_24():
        return addLight("spot")
    return [["#Mesh"]].concat(Object.keys(PRIMS).map(map_k_2)).concat(["-", ["#Light"], ["Point Light", "", fn_22, "bulb"], ["Sun", "", fn_23, "sun"], ["Spot Light", "", fn_24, "spot"], "-", ["Camera", "", addCamera, "video"], ["Empty", "", addEmpty, "empty"]])
def object_2():
    def fn_25():
        return setTool("translate")
    def fn_26():
        return setTool("rotate")
    def fn_27():
        return setTool("scale")
    def fn_28():
        return setMode("object" if state.mode == "edit" else "edit")
    def fn_29():
        return setShade(True)
    def fn_30():
        return setShade(False)
    def fn_31():
        return hideSel(True)
    def fn_32():
        return hideSel(False)
    def fn_33():
        if state.active and state.active.isCamera:
            state.sceneCamera = state.active.uuid
            changed()
            toast(state.active.name + " is the scene camera!")
        else:
            toast("Select a camera first!")
    return [["Move", "G", fn_25, "move"], ["Rotate", "R", fn_26, "rotate"], ["Scale", "Shift S", fn_27, "scale"], "-", ["Edit Mode (vertices)", "Tab", fn_28, "edit"], ["Merge Vertices", "M", editMerge, "merge"], "-", ["Shade Smooth", "", fn_29, "smooth"], ["Shade Flat", "", fn_30, "flat"], ["Apply Transform", "Ctrl Shift A", applyTransform, "check"], ["Origin to Geometry", "", originToGeometry, "origin"], ["Drop to Floor", "", snapToFloor, "floor"], "-", ["Parent (to active)", "Ctrl P", parentSel, "parent"], ["Clear Parent", "Alt P", clearParent, "unparent"], "-", ["Hide", "H", fn_31, "eyeOff"], ["Show Hidden", "Alt H", fn_32, "eye"], "-", ["Insert Keyframe", "I", insertKey, "key"], ["Delete Keyframe", "Alt I", removeKey, "unkey"], "-", ["Set as Scene Camera", "", fn_33, "video"]]
def view_2():
    def fn_34():
        return view("front")
    def fn_35():
        return view("right")
    def fn_36():
        return view("top")
    def fn_37():
        return view("back")
    def fn_38():
        return view("left")
    def fn_39():
        return view("bottom")
    def fn_40():
        return frameObjects(state.selected)
    def fn_41():
        return frameObjects([])
    def fn_42():
        return togglePanel("left")
    def fn_43():
        return togglePanel("right")
    def fn_44():
        return setShading("wire")
    def fn_45():
        return setShading("solid")
    def fn_46():
        return setShading("material")
    def fn_47():
        return setShading("rendered")
    return [["Front", "1", fn_34], ["Right", "3", fn_35], ["Top", "7", fn_36], ["Back", "Ctrl 1", fn_37], ["Left", "Ctrl 3", fn_38], ["Bottom", "Ctrl 7", fn_39], "-", ["Perspective / Orthographic", "5", toggleOrtho], ["Look Through Scene Camera", "0", lookThroughSceneCamera], ["Frame Selected", "F", fn_40], ["Frame All", "Home", fn_41], "-", ["Outliner", "T", fn_42], ["Properties", "N", fn_43], "-", ["Wireframe", "Z", fn_44], ["Solid", "", fn_45], ["Material Preview", "", fn_46], ["Rendered", "", fn_47]]
def render_2():
    def fn_48():
        setTab("render")
        togglePanel("right", True)
    return [["Render Image", "F12", renderImage, "camera"], ["Render Animation (video)", "Ctrl F12", renderAnimation, "film"], "-", ["Render Settings…", "", fn_48, "gear"]]
def help_2():
    def fn_49():
        location.href = "/"
    return [["Keyboard Shortcuts", "?", shortcuts, "keyboard"], ["About Zonerider", "", about, "info"], ["Radii Office Home", "", fn_49, "home"]]
MENUS = {"file": file_2, "edit": edit_2, "add": add_2, "object": object_2, "view": view_2, "render": render_2, "help": help_2}
menuEl = $("zr-menu")
menuFor = None
def openMenu(name, anchor):
    closeMenu()
    items = MENUS[name]()
    menuEl.innerHTML = ""
    def each_it(it):
        if it == "-":
            menuEl.appendChild(document.createElement("hr"))
            return
        if it[0][0] == "#":
            h = document.createElement("div")
            h.className = "h"
            h.textContent = it[0].slice(1)
            menuEl.appendChild(h)
            return
        const b = document.createElement("button")
        b.type = "button"
        b.setAttribute("role", "menuitem")
        b.innerHTML = "<span class=\"i\">" + ico(it[3]) + "</span><span>" + esc(it[0]) + "</span>" + ("<span class=\"k\">" + esc(it[1]) + "</span>" if it[1] else "")
        def on_click_4():
            closeMenu()
            it[2]()
        b.addEventListener("click", on_click_4)
        menuEl.appendChild(b)
    items.forEach(each_it)
    menuEl.hidden = False
    r = anchor.getBoundingClientRect() if anchor.getBoundingClientRect else {"left": anchor.x, "bottom": anchor.y}
    menuEl.style.left = Math.min(r.left, innerWidth - menuEl.offsetWidth - 8) + "px"
    menuEl.style.top = Math.min(r.bottom + 4, innerHeight - menuEl.offsetHeight - 8) + "px"
    menuFor = anchor
    if anchor.setAttribute:
        anchor.setAttribute("aria-expanded", "true")
def closeMenu():
    menuEl.hidden = True
    if menuFor and menuFor.setAttribute:
        menuFor.setAttribute("aria-expanded", "false")
    menuFor = None
def on_mousedown_2(e):
    if not menuEl.hidden and not menuEl.contains(e.target) and not (e.target.closest and e.target.closest("#zr-menus")):
        closeMenu()
document.addEventListener("mousedown", on_mousedown_2)
def on_click_5(e):
    const b = e.target.closest("[data-menu]")
    if not b:
        return
    if menuFor == b:
        closeMenu()
    else:
        openMenu(b.dataset.menu, b)
$("zr-menus").addEventListener("click", on_click_5)
def on_mouseover(e):
    const b = e.target.closest("[data-menu]")
    if b and menuFor and menuFor != b and menuFor.closest and menuFor.closest("#zr-menus"):
        openMenu(b.dataset.menu, b)
$("zr-menus").addEventListener("mouseover", on_mouseover)
lastMouse = {"x": 200, "y": 200}
def on_pointermove(e):
    lastMouse = {"x": e.clientX, "y": e.clientY}
canvas.addEventListener("pointermove", on_pointermove)
def shortcuts():
    rows = [["Click / Shift+click", "Select / add to the selection"], ["Drag (left)", "Orbit the view"], ["Right or middle drag", "Pan"], ["Wheel / pinch", "Zoom"], ["W A S D  (and Q / E)", "Fly the view: forward, left, back, right (down / up)"], ["G  R  Shift S", "Move, rotate, scale"], ["Shift A", "Add menu"], ["X  or  Delete", "Delete"], ["Shift D", "Duplicate"], ["Ctrl A  /  Alt A", "Select all / none"], ["H  /  Alt H", "Hide / show hidden"], ["Tab", "Edit Mode (vertices) on and off"], ["M", "Merge the picked vertices"], ["Z", "Next viewport shading"], ["1  3  7  (Ctrl for the opposite)", "Front, right, top view"], ["5", "Perspective / orthographic"], ["0", "Look through the scene camera"], ["F  or  .", "Frame the selection"], ["Home", "Frame everything"], ["I  /  Alt I", "Insert / delete a keyframe"], ["Space", "Play / pause"], ["← →", "Previous / next frame"], ["Ctrl Shift A", "Apply transform"], ["Ctrl P  /  Alt P", "Parent / clear parent"], ["F12", "Render image"], ["Ctrl Z  /  Ctrl Shift Z", "Undo / redo"], ["Ctrl S  /  Ctrl O", "Save / open a .zr scene"], ["T  /  N", "Outliner / properties"], ["Ctrl (while dragging)", "Snap once"]]
    def map_r(r):
        return "<tr><td>" + esc(r[0]) + "</td><td>" + esc(r[1]) + "</td></tr>"
    dialog("Keyboard shortcuts", "<table>" + rows.map(map_r).join("") + "</table>")
def about():
    dialog("About Zonerider", "<p><b>Zonerider</b> is Radii Office's 3D editor, a little like Blender, right in your browser (and as a desktop app)! Model with shapes and vertices, light your scene, animate with keyframes, render images and videos, and trade models with other apps as glTF, OBJ and STL!</p><p class=\"zr-note\">Built on three.js (MIT license), included with the app so it works offline. Your scene is kept in this browser automatically; use File, Save to keep a .zr file.</p>")
def togglePanel(which, force):
    app = $("zr-app")
    cls = "zr-no-" + which
    hide = not app.classList.contains(cls) if force == undefined else not force
    app.classList.toggle(cls, hide)
    savePrefs()
    setTimeout(resize, 0)
def selectAll(on):
    if state.mode == "edit":
        editSelectAll(on)
        return
    if not on:
        select([])
        return
    all = []
    def traverse_fn_o_17(o):
        if o != world and o.parent == world and o.visible:
            all.push(o)
    world.traverse(traverse_fn_o_17)
    select(all)
# ==================================================================
# OUTLINER
# ==================================================================
collapsed = Set()
def ICON(o):
    return "mesh" if o.isMesh else ("bulb" if o.isPointLight else ("sun" if o.isDirectionalLight else ("spot" if o.isSpotLight else ("video" if o.isCamera else ("group" if o.isGroup or o.children.length else "empty")))))
def renderOutliner():
    const box = $("zr-outliner")
    rows = []
    def walk(o, depth):
        def each_c_2(c):
            if c.name == "__target":
                return
            def keep_k_3(k):
                return k.name != "__target"
            kids = c.children.filter(keep_k_3)
            sel = state.selected.includes(c)
            act = state.active == c
            const cam = c.isCamera and c.uuid == state.sceneCamera
            rows.push("<div class=\"zr-row" + (" sel" if sel else "") + (" active" if act else "") + "\" role=\"treeitem\" data-id=\"" + c.uuid + "\" style=\"padding-left:" + (6 + depth * 14) + "px\">" + "<span class=\"tw\" data-tw>" + (ico("chevRight" if collapsed.has(c.uuid) else "chevDown") if kids.length else "") + "</span><span class=\"ic\">" + ico(ICON(c)) + "</span><span class=\"nm\" title=\"Double-click to rename\">" + esc(c.name or "(unnamed)") + (" " + ico("camera", "zi-cam") if cam else "") + "</span>" + "<button type=\"button\" class=\"eye" + ("" if c.visible else " off") + "\" data-eye title=\"Show / hide\">" + ico("eye" if c.visible else "eyeOff") + "</button></div>")
            if kids.length and not collapsed.has(c.uuid):
                walk(c, depth + 1)
        o.children.forEach(each_c_2)
    walk(world, 0)
    box.innerHTML = rows.join("") or "<div class=\"zr-note\" style=\"padding:8px 10px\">The scene is empty! Add something with Shift+A or the buttons below!</div>"
def byUuid(id):
    f = None
    def traverse_fn_o_18(o):
        if o.uuid == id:
            f = o
    world.traverse(traverse_fn_o_18)
    return f
def on_click_6(e):
    row = e.target.closest(".zr-row")
    if not row:
        return
    o = byUuid(row.dataset.id)
    if not o:
        return
    if e.target.closest("[data-eye]"):
        commit()
        o.visible = not o.visible
        if o.visible:
            del o.userData.zrHidden
        changed()
        return
    if e.target.closest("[data-tw]"):
        if collapsed.has(o.uuid):
            collapsed.delete(o.uuid)
        else:
            collapsed.add(o.uuid)
        dirty.outliner = True
        return
    if state.mode == "edit":
        setMode("object")
    if e.shiftKey or e.metaKey or e.ctrlKey:
        def keep_x(x):
            return x != o
        select(state.selected.filter(keep_x) if state.selected.includes(o) else state.selected.concat(o), o)
    else:
        select([o])
$("zr-outliner").addEventListener("click", on_click_6)
def on_dblclick_2(e):
    row = e.target.closest(".zr-row")
    if not row or e.target.closest("[data-eye]"):
        return
    o = byUuid(row.dataset.id)
    if not o:
        return
    nm = row.querySelector(".nm")
    nm.innerHTML = "<input type=\"text\" value=\"" + esc(o.name) + "\">"
    inp = nm.querySelector("input")
    inp.focus()
    inp.select()
    def done(ok):
        if ok and inp.value.trim() and inp.value.trim() != o.name:
            commit()
            o.name = inp.value.trim()
            changed()
        dirty.outliner = True
    def on_keydown(k):
        if k.key == "Enter":
            done(True)
        if k.key == "Escape":
            done(False)
        k.stopPropagation()
    inp.addEventListener("keydown", on_keydown)
    def on_blur():
        return done(True)
    inp.addEventListener("blur", on_blur)
$("zr-outliner").addEventListener("dblclick", on_dblclick_2)
def on_click_7():
    def traverse_fn_o_19(o):
        if o != world and o.children.length:
            collapsed.add(o.uuid)
    world.traverse(traverse_fn_o_19)
    dirty.outliner = True
$("zr-collapse-all").addEventListener("click", on_click_7)
def map_k_3(k):
    return "<button type=\"button\" data-add=\"" + k + "\" title=\"Add a " + PRIMS[k].label + "\"><span>" + ico(PRIMS[k].icon) + "</span>" + PRIMS[k].label + "</button>"
$("zr-quick").innerHTML = Object.keys(PRIMS).map(map_k_3).join("") + "<button type=\"button\" data-add=\"point\" title=\"Add a point light\"><span>" + ico("bulb") + "</span>Light</button><button type=\"button\" data-add=\"sun\" title=\"Add a sun\"><span>" + ico("sun") + "</span>Sun</button><button type=\"button\" data-add=\"camera\" title=\"Add a camera\"><span>" + ico("video") + "</span>Camera</button>"
def on_click_8(e):
    const b = e.target.closest("[data-add]")
    if not b:
        return
    if state.mode == "edit":
        setMode("object")
    k = b.dataset.add
    if PRIMS[k]:
        addPrim(k)
    elif k == "camera":
        addCamera()
    else:
        addLight(k)
$("zr-quick").addEventListener("click", on_click_8)
# ==================================================================
# PROPERTIES
# ==================================================================
SWATCHES = ["#c5ff11", "#ff4d5e", "#ff9f1c", "#ffe066", "#3ddc84", "#22d3ee", "#3f8cff", "#a855f7", "#ff6ec7", "#ffffff", "#cccccc", "#8a8f98", "#4b5059", "#1d1f23", "#8b5a2b", "#e9c46a"]
PRESETS = {"Lime gel": {"color": "#c5ff11", "metalness": 0.05, "roughness": 0.12, "clearcoat": 1}, "Chrome": {"color": "#e8e8e8", "metalness": 1, "roughness": 0.05, "clearcoat": 0}, "Gold": {"color": "#ffc94d", "metalness": 1, "roughness": 0.22, "clearcoat": 0}, "Plastic": {"color": "#3f8cff", "metalness": 0, "roughness": 0.35, "clearcoat": 0.6}, "Rubber": {"color": "#26292e", "metalness": 0, "roughness": 0.95, "clearcoat": 0}, "Clay": {"color": "#c9a27e", "metalness": 0, "roughness": 1, "clearcoat": 0}, "Glass": {"color": "#bfefff", "metalness": 0, "roughness": 0.04, "clearcoat": 1, "opacity": 0.35}, "Glow": {"color": "#ffffff", "metalness": 0, "roughness": 0.5, "clearcoat": 0, "emissive": "#c5ff11", "emissiveIntensity": 2}}
def hex(c):
    return "#" + c.getHexString()
def num(v, step):
    return "<input type=\"number\" step=\"" + (step or 0.1) + "\" value=\"" + v + "\">"
def vecRow(label, bind, v, step):
    def map_x(x):
        return "<input type=\"number\" step=\"" + (step or 0.1) + "\" value=\"" + round(x) + "\">"
    return "<div class=\"zr-field\"><span>" + label + "</span><div class=\"zr-vec\" data-vec=\"" + bind + "\">" + v.map(map_x).join("") + "</div></div>"
def field(label, inner):
    return "<div class=\"zr-field\"><span>" + label + "</span>" + inner + "</div>"
def rangeRow(label, bind, v, min, max, step):
    return field(label, "<input type=\"range\" data-bind=\"" + bind + "\" min=\"" + min + "\" max=\"" + max + "\" step=\"" + step + "\" value=\"" + v + "\" title=\"" + v + "\">")
def colorRow(label, bind, value):
    def map_s(s):
        return "<button type=\"button\" style=\"background:" + s + "\" data-c=\"" + s + "\" class=\"" + ("on" if s == value else "") + "\" title=\"" + s + "\"></button>"
    return "<div class=\"zr-field\"><span>" + label + "</span><div class=\"zr-colorrow\"><span class=\"zr-chip\" style=\"background:" + value + "\"></span><input type=\"text\" data-bind=\"" + bind + "\" value=\"" + value + "\" spellcheck=\"false\"></div></div>" + "<div class=\"zr-swatches\" data-swatch=\"" + bind + "\">" + SWATCHES.map(map_s).join("") + "</div>"
def setTab(t):
    state.tab = t
    def each_b_7(b):
        return b.setAttribute("aria-selected", String(b.dataset.tab == t))
    document.querySelectorAll("#zr-tabs [data-tab]").forEach(each_b_7)
    dirty.props = True
def renderProps():
    o = state.active
    el = $("zr-props")
    none = "<p class=\"zr-empty\">Select something to see its settings!</p>"
    h = ""
    if state.tab == "object":
        if not o:
            h = none
        else:
            r = o.rotation
            h = "<h3>" + ico(ICON(o)) + " " + esc(o.name) + "</h3>" + field("Name", "<input type=\"text\" data-bind=\"name\" value=\"" + esc(o.name) + "\">") + vecRow("Location", "position", o.position.toArray()) + vecRow("Rotation °", "rotation", [r.x / DEG, r.y / DEG, r.z / DEG], 5) + vecRow("Scale", "scale", o.scale.toArray()) + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"visible\"" + (" checked" if o.visible else "") + "> Visible</label>" + ("<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"castShadow\"" + (" checked" if o.castShadow else "") + "> Casts shadows</label><label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"receiveShadow\"" + (" checked" if o.receiveShadow else "") + "> Receives shadows</label>" if o.isMesh else "") + ("<h3>Camera</h3>" + rangeRow("Field of view", "fov", o.fov, 10, 120, 1) + "<div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"scenecam\">" + (ico("check") + " Scene camera" if o.uuid == state.sceneCamera else "Make scene camera") + "</button><button type=\"button\" class=\"zr-btn\" data-act=\"lookthrough\">Look through (0)</button></div>" if o.isCamera else "") + "<h3>Animation</h3><div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"key\">" + ico("key") + " Insert keyframe (I)</button><button type=\"button\" class=\"zr-btn\" data-act=\"clearkeys\">Clear all keys</button></div>" + "<p class=\"zr-note\">" + (o.userData.zr and o.userData.zr.keys or []).length + " keyframe(s)" + (", parent: " + esc(o.parent.name) if o.parent and o.parent != world else "") + "!</p>"
    elif state.tab == "shape":
        z = o and o.userData.zr
        if not o or not o.isMesh:
            h = none.replace("something", "a mesh")
        elif z and z.prim and PRIMS[z.prim]:
            def map_k_4(k):
                def replace_c_2(c):
                    return c.toUpperCase()
                return field(k.replace(regex(r"([A-Z])", "g"), " $1").replace(regex(r"^.", ""), replace_c_2), "<input type=\"number\" data-param=\"" + k + "\" step=\"" + (1 if regex(r"Segments|detail|^[pq]$", "").test(k) else 0.1) + "\" value=\"" + (z.params[k] if z.params[k] != None else PRIMS[z.prim].params[k]) + "\">")
            h = "<h3>" + PRIMS[z.prim].label + "</h3>" + Object.keys(PRIMS[z.prim].params).map(map_k_4).join("") + "<p class=\"zr-note\">Change the numbers to reshape it, like Blender's Adjust Last Operation! Editing its vertices (Tab) turns it into a free mesh!</p>"
        else:
            g = o.geometry
            v = g.attributes.position.count if g.attributes.position else 0
            f = g.index.count / 3 if g.index else v / 3
            h = "<h3>Mesh</h3><p class=\"zr-note\">" + v.toLocaleString() + " vertices, " + Math.round(f).toLocaleString() + " triangles! It's a free mesh: edit its vertices with Tab!</p>"
        if o and o.isMesh:
            h += "<h3>Tools</h3><div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"smooth\">Shade smooth</button><button type=\"button\" class=\"zr-btn\" data-act=\"flat\">Shade flat</button><button type=\"button\" class=\"zr-btn\" data-act=\"apply\">Apply transform</button><button type=\"button\" class=\"zr-btn\" data-act=\"origin\">Origin to geometry</button><button type=\"button\" class=\"zr-btn\" data-act=\"floor\">Drop to floor</button></div>"
    elif state.tab == "material":
        m = o.material if o and o.isMesh and not Array.isArray(o.material) else None
        if not m:
            h = none.replace("something", "a mesh")
        else:
            def map_p_2(p):
                return "<button type=\"button\" class=\"zr-btn\" data-preset=\"" + p + "\">" + p + "</button>"
            def map_e(e, i):
                return "<button type=\"button\" class=\"zr-btn\" data-gdquick=\"obj:" + i + "\">" + esc(e[0]) + "</button>"
            h = "<h3>Material</h3><div class=\"zr-btnrow\">" + Object.keys(PRESETS).map(map_p_2).join("") + "</div>" + colorRow("Color", "m.color", hex(m.color)) + rangeRow("Metallic", "m.metalness", m.metalness, 0, 1, 0.01) + rangeRow("Roughness", "m.roughness", m.roughness, 0, 1, 0.01) + (rangeRow("Clearcoat", "m.clearcoat", m.clearcoat, 0, 1, 0.01) + rangeRow("Glass (see-through)", "m.transmission", m.transmission, 0, 1, 0.01) + rangeRow("Glass thickness", "m.thickness", m.thickness, 0, 4, 0.05) + rangeRow("Bubble shimmer", "m.iridescence", m.iridescence, 0, 1, 0.01) + rangeRow("Velvet sheen", "m.sheen", m.sheen, 0, 1, 0.01) if m.isMeshPhysicalMaterial else "") + rangeRow("Opacity", "m.opacity", m.opacity, 0, 1, 0.01) + colorRow("Glow color", "m.emissive", hex(m.emissive)) + rangeRow("Glow strength", "m.emissiveIntensity", m.emissiveIntensity, 0, 10, 0.1) + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"m.wireframe\"" + (" checked" if m.wireframe else "") + "> Wireframe</label><label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"m.flatShading\"" + (" checked" if m.flatShading else "") + "> Flat shading</label><label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"m.doubleSide\"" + (" checked" if m.side == THREE.DoubleSide else "") + "> Both sides</label>" + "<p class=\"zr-note\">Materials show in Material Preview and Rendered (Z)!</p>" + "<h3>Godot shader (.gdshader)</h3>" + ("<p class=\"zr-note\">" + esc((regex(r"shader_type\s+\w+;[\s\S]*?(?:render_mode[^;]*;)?", "").exec(m.userData.gdshader) or [""])[0].replace(regex(r"\s+", "g"), " ").slice(0, 90)) + "</p>" + gdControls(m.userData.gdshader, m.userData.gdu, "obj") + "<div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"gdedit\">Edit code…</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdsave\">Download .gdshader</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdremove\">Remove shader</button></div>" if m.userData.gdshader else "<p class=\"zr-note\">Give it special effects with a Godot spatial shader: write one, open a .gdshader file, or start from an example!</p><div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn primary\" data-act=\"gdnew\">Write a shader…</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdopen\">Open .gdshader…</button></div>" + "<div class=\"zr-btnrow\">" + EXAMPLES.spatial.map(map_e).join("") + "</div>")
    elif state.tab == "light":
        l = o if o and o.isLight else None
        if not l:
            h = none.replace("something", "a light")
        else:
            h = "<h3>" + esc(l.name) + "</h3>" + colorRow("Color", "l.color", hex(l.color)) + rangeRow("Power", "l.power", lightPower(l), 0, 20 if l.isDirectionalLight else 500, 0.1 if l.isDirectionalLight else 1) + (rangeRow("Cone angle °", "l.angle", round(l.angle / DEG, 1), 1, 89, 1) + rangeRow("Soft edge", "l.penumbra", l.penumbra, 0, 1, 0.01) if l.isSpotLight else "") + (rangeRow("Range (0 = no limit)", "l.distance", l.distance, 0, 200, 0.5) if l.isPointLight or l.isSpotLight else "") + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"l.castShadow\"" + (" checked" if l.castShadow else "") + "> Casts shadows</label><p class=\"zr-note\">Lights you add light the Rendered view (Z)! Material Preview adds a soft studio light!</p>"
    elif state.tab == "world":
        W = state.worldSet
        F = state.fxSet
        def map_e_2(e, i):
            return "<button type=\"button\" class=\"zr-btn\" data-gdquick=\"screen:" + i + "\">" + esc(e[0]) + "</button>"
        h = "<h3>World</h3>" + colorRow("Sky (top)", "w.bg", W.bg) + colorRow("Sky (bottom)", "w.bg2", W.bg2 or W.bg) + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"w.gradient\"" + (" checked" if W.bg2 else "") + "> Two-color sky</label>" + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"w.env\"" + (" checked" if W.env else "") + "> Studio reflections</label>" + rangeRow("Reflection strength", "w.envStrength", W.envStrength, 0, 3, 0.05) + rangeRow("Ambient light", "w.ambient", W.ambient, 0, 3, 0.05) + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"w.fog\"" + (" checked" if W.fog else "") + "> Mist (fog)</label>" + colorRow("Mist color", "w.fogColor", W.fogColor) + rangeRow("Mist density", "w.fogDensity", W.fogDensity, 0, 0.2, 0.002) + "<h3>Screen effects</h3><label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"f.bloom\"" + (" checked" if F.bloom else "") + "> Glow (bloom)</label>" + rangeRow("Glow strength", "f.bloomStrength", F.bloomStrength, 0, 3, 0.05) + rangeRow("Glow from brightness", "f.bloomThreshold", F.bloomThreshold, 0, 1, 0.01) + rangeRow("Exposure", "f.exposure", F.exposure, 0.2, 3, 0.05) + rangeRow("Saturation", "f.saturation", F.saturation, 0, 2, 0.01) + rangeRow("Contrast", "f.contrast", F.contrast, 0.5, 1.6, 0.01) + colorRow("Tint", "f.tint", F.tint) + rangeRow("Tint amount", "f.tintAmount", F.tintAmount, 0, 1, 0.01) + rangeRow("Dark corners", "f.vignette", F.vignette, 0, 1, 0.01) + "<div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"fxreset\">Reset effects</button></div>" + "<h3>Screen shader (.gdshader)</h3>" + (gdControls(state.screenShader.src, state.screenShader.values, "screen") + "<div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"gdsedit\">Edit code…</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdssave\">Download .gdshader</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdsremove\">Remove</button></div>" if state.screenShader else "<p class=\"zr-note\">A Godot canvas_item shader that changes the whole picture: CRT, pixels, color shifts, water...</p><div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn\" data-act=\"gdsnew\">Write one…</button><button type=\"button\" class=\"zr-btn\" data-act=\"gdopen\">Open .gdshader…</button></div>" + "<div class=\"zr-btnrow\">" + EXAMPLES.canvas_item.map(map_e_2).join("") + "</div>") + "<p class=\"zr-note\">The world and screen effects show in the Rendered view (Z) and in renders!</p>"
    elif state.tab == "effects":
        def find_c_3(c):
            return c.id == state.fxCollection
        col = COLLECTIONS.find(find_c_3) or COLLECTIONS[0]
        def map_c(c):
            return "<button type=\"button\" class=\"zr-coll" + (" on" if c == col else "") + "\" data-coll=\"" + c.id + "\">" + esc(c.name) + "</button>"
        def map_p_3(p, i):
            return "<button type=\"button\" class=\"zr-preset\" data-preset-fx=\"" + i + "\" title=\"" + esc(p.name) + "\"><img alt=\"\" src=\"" + presetThumb(col.id, i) + "\"><span>" + esc(p.name) + "</span>" + ("<i class=\"zr-ptag\">shader</i>" if p.shader else "") + "</button>"
        def any_o(o):
            return o.isMesh or o.children.length
        h = "<h3>" + ico("sparkle") + " Effect presets</h3><div class=\"zr-colls\">" + COLLECTIONS.map(map_c).join("") + "</div>" + "<div class=\"zr-presets\">" + col.presets.map(map_p_3).join("") + "</div>" + "<p class=\"zr-note\">" + ("Click a look to give the selected objects its material!" if state.selected.some(any_o) else "Select an object, then click a look to give it that material!") + " Your sky, lights and screen effects stay as they are (the World tab has those). Ctrl+Z undoes it!</p>"
    elif state.tab == "render":
        R = state.renderSet
        c = sceneCameraObj()
        def map_p_4(p):
            return "<button type=\"button\" class=\"zr-btn\" data-res=\"" + p[1] + "x" + p[2] + "\">" + p[0] + "</button>"
        h = "<h3>Output</h3>" + field("Width", "<input type=\"number\" data-bind=\"r.w\" min=\"16\" max=\"8192\" value=\"" + R.w + "\">") + field("Height", "<input type=\"number\" data-bind=\"r.h\" min=\"16\" max=\"8192\" value=\"" + R.h + "\">") + "<div class=\"zr-btnrow\">" + [["HD", 1280, 720], ["Full HD", 1920, 1080], ["4K", 3840, 2160], ["Square", 1080, 1080], ["Phone", 1080, 1920]].map(map_p_4).join("") + "</div>" + "<label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"r.shadows\"" + (" checked" if R.shadows else "") + "> Shadows</label><label class=\"zr-check\"><input type=\"checkbox\" data-bind=\"r.transparent\"" + (" checked" if R.transparent else "") + "> Transparent background (PNG)</label>" + "<p class=\"zr-note\">Camera: " + (esc(c.name) if c else "none, so the viewport is used") + "!</p><div class=\"zr-btnrow\"><button type=\"button\" class=\"zr-btn primary\" data-act=\"render\">" + ico("camera") + " Render Image (F12)</button><button type=\"button\" class=\"zr-btn\" data-act=\"renderanim\">" + ico("film") + " Render Animation</button></div>"
    el.innerHTML = h
def updatePropValues():
    o = state.active
    if not o or state.tab != "object":
        return
    def set(bind, vals):
        const box = document.querySelector("#zr-props [data-vec=\"" + bind + "\"]")
        if not box:
            return
        def each_inp(inp, i):
            if document.activeElement != inp:
                inp.value = round(vals[i])
        box.querySelectorAll("input").forEach(each_inp)
    set("position", o.position.toArray())
    set("rotation", [o.rotation.x / DEG, o.rotation.y / DEG, o.rotation.z / DEG])
    set("scale", o.scale.toArray())
propCommitted = False
def beginPropEdit():
    if not propCommitted:
        commit()
        propCommitted = True
props = $("zr-props")
def on_focusin():
    propCommitted = False
props.addEventListener("focusin", on_focusin)
def on_input(e):
    return applyProp(e.target, False)
props.addEventListener("input", on_input)
def on_change_2(e):
    applyProp(e.target, True)
    propCommitted = False
props.addEventListener("change", on_change_2)
def applyProp(t, final):
    o = state.active
    # a Godot shader's uniform
    gdb = t.dataset.bind.split(":") if t.dataset.bind and regex(r"^gd[ar]?:", "").test(t.dataset.bind) else None
    if gdb:
        const [kind, where, name] = gdb
        store = state.screenShader and state.screenShader.values if where == "screen" else ((selectedMeshes()[0] or {}).material or {"userData": {}}).userData.gdu
        src = state.screenShader and state.screenShader.src if where == "screen" else (selectedMeshes()[0] or {"material": {"userData": {}}}).material.userData.gdshader
        u = None
        try:
            def find_x_2(x):
                return x.name == name
            u = parseGd(src).uniforms.find(find_x_2)
        except Exception as e:
            pass
        if not u:
            return
        cur = store[name] if store and name in store else u.def
        let v
        if kind == "gd":
            if not regex(r"^#[0-9a-f]{6}$", "i").test(String(t.value).trim()):
                return
            c = new THREE.Color(String(t.value).trim())
            v = [c.r, c.g, c.b].concat([cur[3]] if Array.isArray(cur) and cur.length == 4 else [])
            const chip = t.closest(".zr-field") and t.closest(".zr-field").querySelector(".zr-chip")
            if chip:
                chip.style.background = t.value
        elif kind == "gda":
            v = cur.slice() if Array.isArray(cur) else [1, 1, 1, 1]
            v[3] = Number(t.value)
            t.title = t.value
        else:
            v = Number(t.value)
            if u.type == "int" or u.type == "uint":
                v = Math.round(v)
            t.title = t.value
        if not propCommitted:
            commit()
            propCommitted = True
        setGdValue(where, name, v, final)
        return
    if t.dataset.gdu:
        const where = t.dataset.gdw
        const name = t.dataset.gdu
        if not propCommitted:
            commit()
            propCommitted = True
        if t.type == "checkbox":
            setGdValue(where, name, t.checked, final)
        elif t.type == "number":
            setGdValue(where, name, Number(t.value) or 0, final)
        return
    gv = t.closest("[data-gdvec]")
    if gv:
        if not propCommitted:
            commit()
            propCommitted = True
        def map_i(i):
            return Number(i.value) or 0
        setGdValue(gv.dataset.gdw, gv.dataset.gdu, Array.from(gv.querySelectorAll("input")).map(map_i), final)
        return
    vec = t.closest("[data-vec]")
    if vec and o:
        beginPropEdit()
        def map_i_2(i):
            return Number(i.value) or 0
        const v = Array.from(vec.querySelectorAll("input")).map(map_i_2)
        if vec.dataset.vec == "rotation":
            o.rotation.set(v[0] * DEG, v[1] * DEG, v[2] * DEG)
        else:
            o[vec.dataset.vec].set(v[0], v[1], v[2])
        if final:
            changed()
        return
    if t.dataset.param and o and o.userData.zr and PRIMS[o.userData.zr.prim]:
        const v = cleanParam(t.dataset.param, t.value)
        if v == None:
            return
        beginPropEdit()
        o.userData.zr.params = Object.assign({}, PRIMS[o.userData.zr.prim].params, o.userData.zr.params, {[t.dataset.param]: v})
        o.geometry.dispose()
        o.geometry = primGeometry(o.userData.zr.prim, o.userData.zr.params)
        if final:
            changed()
        else:
            syncBoxes()
        return
    const b = t.dataset.bind
    if not b:
        return
    val = t.checked if t.type == "checkbox" else (Number(t.value) if t.type == "range" or t.type == "number" else t.value)
    if t.type == "range":
        t.title = t.value
    isColor = regex(r"^(m\.color|m\.emissive|l\.color|w\.bg|w\.bg2|w\.fogColor|f\.tint)$", "").test(b)
    if isColor and not regex(r"^#[0-9a-f]{6}$", "i").test(String(val).trim()):
        return
    beginPropEdit()
    ns, key = b.split(".") if b.indexOf(".") > 0 else ["o", b]
    if ns == "o" and o:
        if key == "name":
            if final and val.trim():
                o.name = val.trim()
        elif key == "fov":
            o.fov = val
            o.updateProjectionMatrix()
        else:
            o[key] = val
    elif ns == "m" and o and o.isMesh:
        m = o.material
        if key == "color" or key == "emissive":
            m[key].set(val.trim())
        elif key == "doubleSide":
            m.side = THREE.DoubleSide if val else THREE.FrontSide
        elif key == "opacity":
            m.opacity = val
            m.transparent = val < 1
        else:
            m[key] = val
        if key == "flatShading" or key == "wireframe" or key == "doubleSide":
            m.needsUpdate = True
    elif ns == "l" and o and o.isLight:
        if key == "color":
            o.color.set(val.trim())
        elif key == "power":
            lightPower(o, val)
        elif key == "angle":
            o.angle = val * DEG
            syncIcon(o)
        else:
            o[key] = val
    elif ns == "w":
        if key == "gradient":
            state.worldSet.bg2 = state.worldSet.bg2 or "#ffffff" if val else ""
        elif key == "bg2":
            state.worldSet.bg2 = val.trim()
        else:
            state.worldSet[key] = val.trim() if isColor else val
        applyWorld()
        if key == "gradient":
            dirty.props = True
    elif ns == "f":
        state.fxSet[key] = val.trim() if isColor else val
        applyWorld()
    elif ns == "r":
        state.renderSet[key] = val
        applyWorld()
    elif ns == "x":
        state[key] = val
        savePrefs()
    if isColor:
        row = t.closest(".zr-field")
        const chip = row and row.querySelector(".zr-chip")
        if chip:
            chip.style.background = val
    if final:
        changed()
def syncIcon(o):
    h = helperOf.get(o.uuid)
    if h:
        helpers.remove(h.group)
        helperOf.delete(o.uuid)
        syncHelpers()
        tintIcons()
def on_click_9(e):
    o = state.active
    sw = e.target.closest("[data-swatch] [data-c]")
    if sw:
        const inp = props.querySelector("[data-bind=\"" + sw.closest("[data-swatch]").dataset.swatch + "\"]")
        if inp:
            inp.value = sw.dataset.c
            propCommitted = False
            applyProp(inp, True)
            dirty.props = True
        return
    pr = e.target.closest("[data-preset]")
    if pr and o and o.isMesh:
        commit()
        const p = PRESETS[pr.dataset.preset]
        const m = o.material
        m.color.set(p.color)
        m.metalness = p.metalness
        m.roughness = p.roughness
        if m.isMeshPhysicalMaterial:
            m.clearcoat = p.clearcoat or 0
        m.opacity = p.opacity if p.opacity != None else 1
        m.transparent = m.opacity < 1
        m.emissive.set(p.emissive or "#000000")
        m.emissiveIntensity = p.emissiveIntensity or 1
        if state.shading == "solid" or state.shading == "wire":
            setShading("material")
        changed()
        toast(pr.dataset.preset + "!")
        return
    gq = e.target.closest("[data-gdquick]")
    if gq:
        const [where, i] = gq.dataset.gdquick.split(":")
        ex = EXAMPLES["canvas_item" if where == "screen" else "spatial"][+i]
        try:
            if where == "screen":
                applyScreenShader(ex[1])
            else:
                const m = selectedMeshes()
                if not m.length:
                    toast("Select an object first!")
                    return
                applyObjectShader(ex[1], m)
            toast(ex[0] + " shader on!")
        except Exception as err:
            shaderEditor("canvas_item" if where == "screen" else "spatial", ex[1], err.message)
        return
    gimg = e.target.closest("[data-gdimg]")
    if gimg:
        const inp = document.createElement("input")
        inp.type = "file"
        inp.accept = "image/*"
        def onchange_2():
            f = inp.files[0]
            if not f:
                return
            r = FileReader()
            def onload_3():
                commit()
                setGdValue(gimg.dataset.gdw, gimg.dataset.gdu, r.result, True)
                hydrateAll()
                dirty.props = True
            r.onload = onload_3
            r.readAsDataURL(f)
        inp.onchange = onchange_2
        inp.click()
        return
    coll = e.target.closest("[data-coll]")
    if coll:
        state.fxCollection = coll.dataset.coll
        dirty.props = True
        savePrefs()
        return
    pf = e.target.closest("[data-preset-fx]")
    if pf:
        applyPreset(state.fxCollection, Number(pf.dataset.presetFx))
        return
    res = e.target.closest("[data-res]")
    if res:
        const [w, h] = res.dataset.res.split("x").map(Number)
        state.renderSet.w = w
        state.renderSet.h = h
        changed()
        return
    a = e.target.closest("[data-act]")
    if not a:
        return
    js(r"""({
        key: insertKey, clearkeys: () => { commit(); state.selected.forEach((x) => { if (x.userData.zr) delete x.userData.zr.keys; }); changed(); },
        scenecam: () => { state.sceneCamera = o.uuid; changed(); }, lookthrough: lookThroughSceneCamera,
        smooth: () => setShade(true), flat: () => setShade(false), apply: applyTransform, origin: originToGeometry, floor: snapToFloor,
        render: renderImage, renderanim: renderAnimation,
        fxreset: () => { commit(); state.fxSet = Object.assign({}, FX_DEFAULTS); applyWorld(); changed(); },
        gdnew: () => shaderEditor('spatial', ''), gdopen: () => pickFile('.gdshader'),
        gdedit: () => shaderEditor('spatial', o.material.userData.gdshader), gdsave: () => download((o.name || 'material') + '.gdshader', o.material.userData.gdshader, 'text/plain'),
        gdremove: () => { selectedMeshes().filter((x) => x.material.userData.gdshader).forEach(removeObjectShader); },
        gdsnew: () => shaderEditor('canvas_item', ''), gdsedit: () => shaderEditor('canvas_item', state.screenShader.src),
        gdssave: () => download('screen.gdshader', state.screenShader.src, 'text/plain'),
        gdsremove: () => { commit(); state.screenShader = null; changed(); }
    })[a.dataset.act]();""")
props.addEventListener("click", on_click_9)
def on_click_10(e):
    const b = e.target.closest("[data-tab]")
    if b:
        setTab(b.dataset.tab)
$("zr-tabs").addEventListener("click", on_click_10)
# ---------- Godot shaders on objects ----------
# (re)attaches a material's saved .gdshader (after opening a file, undo, duplicate or a collaborator's change)
def hydrateGd(m):
    if not m or not m.userData or not m.userData.gdshader:
        return
    try:
        const p = parseGd(m.userData.gdshader)
        if p.type == "spatial":
            applySpatial(m, p, m.userData.gdu or {})
    except Exception as e:
        console.warn("[Zonerider] shader", e)
def hydrateAll(root):
    def traverse_fn_o_20(o):
        if o.isMesh:
            (o.material if Array.isArray(o.material) else [o.material]).forEach(hydrateGd)
    (root or world).traverse(traverse_fn_o_20)
# renders a tiny test so a mistake comes back as a message instead of an invisible object
gdProbe = {"rt": new THREE.WebGLRenderTarget(4, 4), "scene": new THREE.Scene(), "cam": new THREE.PerspectiveCamera()}
gdProbe.scene.add(new THREE.DirectionalLight(0xffffff, 1))
def gdCheck(material, screen):
    gdError = ""
    mesh = new THREE.Mesh(new THREE.PlaneGeometry(2, 2) if screen else new THREE.SphereGeometry(1, 8, 6), material)
    gdProbe.scene.add(mesh)
    was = renderer.getRenderTarget()
    try:
        renderer.setRenderTarget(gdProbe.rt)
        renderer.render(gdProbe.scene, gdProbe.cam)
    except Exception as e:
        gdError = gdError or String(e.message or e)
    finally:
        renderer.setRenderTarget(was)
        gdProbe.scene.remove(mesh)
        mesh.geometry.dispose()
    return gdError
# a spatial shader goes on the selected meshes (unshaded ones get a light-free material underneath)
def applyObjectShader(src, targets):
    const p = parseGd(src)
    if p.type != "spatial":
        raise Error("That is a screen shader (canvas_item): it goes in the World tab!")
    unshaded = p.modes.includes("unshaded")
    def make(old):
        m = new THREE.MeshBasicMaterial() if unshaded else (old.clone() if old and old.isMeshPhysicalMaterial else newMaterial())
        if old and old.color and m.color:
            m.color.copy(old.color)
        m.userData = Object.assign({}, JSON.parse(JSON.stringify(old.userData)) if old and old.userData else {}, {"gdshader": src, "gdu": old and old.userData and old.userData.gdshader == src and old.userData.gdu or {}})
        applySpatial(m, p, m.userData.gdu)
        return m
    test = make(targets[0] and targets[0].material)
    err = gdCheck(test)
    if err:
        raise Error(err)
    commit()
    def each_o_12(o, i):
        o.material = test if i == 0 else make(o.material)
    targets.forEach(each_o_12)
    if state.shading == "solid" or state.shading == "wire":
        setShading("material")
    changed()
def removeObjectShader(o):
    old = o.material
    commit()
    m = newMaterial(old.color.getHex() if old and old.color else 0xcccccc)
    o.material = m
    changed()
def applyScreenShader(src):
    const p = parseGd(src)
    if p.type != "canvas_item":
        raise Error("That is an object shader (spatial): select objects and use the Material tab!")
    err = gdCheck(screenMaterial(p, {}), True)
    if err:
        raise Error(err)
    commit()
    old = state.screenShader
    state.screenShader = {"src": src, "values": old.values if old and old.src == src else {}}
    if state.shading != "rendered":
        setShading("rendered")
    changed()
# a .gdshader file: objects or the screen, depending on its shader_type
def openGdText(text, name):
    let p
    try:
        p = parseGd(text)
    except Exception as e:
        toast(e.message)
        return
    try:
        if p.type == "canvas_item":
            applyScreenShader(text)
            toast((name or "The shader") + " is on the screen now (Rendered view)!")
            return
        meshes = selectedMeshes()
        if not meshes.length:
            toast("Select the objects for " + (name or "this shader") + " first, then open it again!")
            return
        applyObjectShader(text, meshes)
        toast((name or "The shader") + " is on " + meshes.length + " object" + ("" if meshes.length == 1 else "s") + "!")
    except Exception as e:
        shaderEditor(p.type, text, e.message)
def selectedMeshes():
    out = []
    def each_o_13(o):
        def traverse_fn_x_3(x):
            if x.isMesh and not Array.isArray(x.material):
                out.push(x)
        return o.traverse(traverse_fn_x_3)
    state.selected.forEach(each_o_13)
    return out
# the code editor: write or fix a .gdshader, with the compiler's message when something is wrong
def shaderEditor(kind, src, error):
    isScreen = kind == "canvas_item"
    ex = EXAMPLES["canvas_item" if isScreen else "spatial"]
    def map_e_3(e, i):
        return "<button type=\"button\" class=\"zr-btn\" data-gdex=\"" + i + "\">" + esc(e[0]) + "</button>"
    html = "<p class=\"zr-note\">" + ("A <b>canvas_item</b> shader changes the whole picture (it shows in the Rendered view and in renders)!" if isScreen else "A <b>spatial</b> shader goes on the selected objects! Zonerider's lights still shine on it unless it says render_mode unshaded!") + " It is Godot 4's shading language, so the same file works in Godot!</p>" + "<div class=\"zr-btnrow\">" + ex.map(map_e_3).join("") + "</div>" + "<textarea class=\"zr-code\" spellcheck=\"false\" aria-label=\"Shader code\">" + esc(src or ex[0][1]) + "</textarea>" + "<pre class=\"zr-gderr\"" + ("" if error else " hidden") + ">" + esc(error or "") + "</pre>"
    def run_3(b):
        return download(("screen" if isScreen else "material") + ".gdshader", b.querySelector(".zr-code").value, "text/plain")
    def run_4(b):
        code = b.querySelector(".zr-code").value
        err = b.querySelector(".zr-gderr")
        try:
            if isScreen:
                applyScreenShader(code)
            else:
                m = selectedMeshes()
                if not m.length:
                    raise Error("Select an object first!")
                applyObjectShader(code, m)
            err.hidden = True
            b.remove()
            toast("Shader applied!")
        except Exception as e:
            err.hidden = False
            err.textContent = e.message
    dialog("Screen shader (.gdshader)" if isScreen else "Object shader (.gdshader)", html, [{"label": "Cancel", "value": None}, {"label": "Download .gdshader", "stay": True, "run": run_3}, {"label": "Apply", "primary": True, "stay": True, "run": run_4}])
    def later_3():
        back = document.querySelector(".zr-dlg-back:last-of-type")
        if not back:
            return
        back.querySelector(".zr-dlg").classList.add("zr-dlg-wide")
        def on_click_11(e):
            const b = e.target.closest("[data-gdex]")
            if b:
                back.querySelector(".zr-code").value = ex[+b.dataset.gdex][1]
        back.addEventListener("click", on_click_11)
        def on_keydown_2(e):
            e.stopPropagation()
            if e.key == "Tab":
                e.preventDefault()
                t = e.target
                a = t.selectionStart
                t.setRangeText("\t", a, t.selectionEnd, "end")
        back.querySelector(".zr-code").addEventListener("keydown", on_keydown_2)
    setTimeout(later_3, 0)
# the controls for a shader's uniforms (sliders for hint_range, colors for source_color, numbers, checkboxes, images)
def gdControls(src, values, where):
    let p
    try:
        p = parseGd(src)
    except Exception as e:
        return "<p class=\"zr-note\">" + esc(e.message) + "</p>"
    def keep_u(u):
        return not u.screen
    list = p.uniforms.filter(keep_u)
    if not list.length:
        return "<p class=\"zr-note\">This shader has no uniforms to adjust!</p>"
    def val(u):
        return values[u.name] if values and u.name in values else u.def
    attr = "data-gdw=\"" + where + "\" data-gdu=\""
    def map_u_2(u):
        v = val(u)
        label = u.name.replace(regex(r"_", "g"), " ")
        if u.type == "bool":
            return "<label class=\"zr-check\"><input type=\"checkbox\" " + attr + esc(u.name) + "\"" + (" checked" if v else "") + "> " + esc(label) + "</label>"
        if u.type == "sampler2D":
            return field(esc(label), "<button type=\"button\" class=\"zr-btn\" " + attr + esc(u.name) + "\" data-gdimg=\"1\">" + ("Change image…" if typeof(v) == "string" and v.startsWith("data:") else "Choose image…") + "</button>")
        if Array.isArray(v) and u.color:
            hexv = "#" + new THREE.Color(v[0], v[1], v[2]).getHexString()
            return colorRow(esc(label), "gd:" + where + ":" + u.name, hexv) + (rangeRow(esc(label) + " alpha", "gda:" + where + ":" + u.name, v[3], 0, 1, 0.01) if v.length == 4 else "")
        if Array.isArray(v):
            def map_x_2(x):
                return "<input type=\"number\" step=\"0.1\" value=\"" + round(x) + "\">"
            return field(esc(label), "<div class=\"zr-vec\" " + attr + esc(u.name) + "\" data-gdvec=\"1\" style=\"grid-template-columns:repeat(" + v.length + ",minmax(0,1fr))\">" + v.map(map_x_2).join("") + "</div>")
        isInt = u.type == "int" or u.type == "uint"
        if u.min != None and u.max != None:
            return rangeRow(esc(label), "gdr:" + where + ":" + u.name, v, u.min, u.max, u.step or (1 if isInt else (u.max - u.min) / 200))
        return field(esc(label), "<input type=\"number\" " + attr + esc(u.name) + "\" step=\"" + (1 if isInt else 0.1) + "\" value=\"" + v + "\">")
    return list.map(map_u_2).join("")
# a uniform changed in the panel: saved with the material (or the scene), and sent to the GPU right away
def setGdValue(where, name, value, final):
    if where == "screen":
        if not state.screenShader:
            return
        state.screenShader.values = Object.assign({}, state.screenShader.values, {[name]: value})
    else:
        p0 = selectedMeshes()
        def each_o_14(o):
            m = o.material
            if not m.userData.gdshader:
                return
            m.userData.gdu = Object.assign({}, m.userData.gdu, {[name]: value})
            try:
                def find_x_3(x):
                    return x.name == name
                const p = parseGd(m.userData.gdshader)
                u = p.uniforms.find(find_x_3)
                live = LIVE.get(m)
                if u and live and live[gpuName(u)]:
                    live[gpuName(u)].value = uniformValue(u, value)
            except Exception as e:
                pass
        p0.forEach(each_o_14)
    if final:
        changed()
# ---------- applying a preset, and its little preview ----------
def setMaterial(m, P):
    m.color.set(P.color)
    m.metalness = P.metalness
    m.roughness = P.roughness
    m.opacity = P.opacity
    m.transparent = P.opacity < 1
    m.emissive.set(P.emissive)
    m.emissiveIntensity = P.emissiveIntensity
    if m.isMeshPhysicalMaterial:
        m.clearcoat = P.clearcoat
        m.transmission = P.transmission
        m.thickness = P.thickness
        m.ior = P.ior
        m.iridescence = P.iridescence
        m.sheen = P.sheen
        m.sheenColor.set(P.color)
    m.needsUpdate = True
# A preset gives the selected objects its MATERIAL only: your sky, mist, lights and screen effects stay as they are
# (the preview still shows the look in its own little scene)
def applyPreset(colId, i):
    def find_c_4(c):
        return c.id == colId
    col = COLLECTIONS.find(find_c_4)
    const p = col and col.presets[i]
    if not p:
        return
    meshes = []
    def each_o_15(o):
        def traverse_fn_x_4(x):
            if x.isMesh and not Array.isArray(x.material):
                meshes.push(x)
        return o.traverse(traverse_fn_x_4)
    state.selected.forEach(each_o_15)
    if not meshes.length:
        toast("Select an object first, then pick a look for it!")
        return
    commit()
    def each_x_3(x):
        # a look without a shader replaces any shader the object had
        if not x.material.isMeshPhysicalMaterial or not p.shader and x.material.userData.gdshader:
            x.material = newMaterial()
        setMaterial(x.material, p.mat)
    meshes.forEach(each_x_3)
    # a look that is a Godot shader: the material underneath, then the shader on top (its sliders appear in the Material tab)
    if p.shader:
        try:
            applyObjectShader(p.shader, meshes)
        except Exception as e:
            toast("That look's shader could not run here: " + e.message.split("\n")[0])
    # (Solid and Wire hide materials, so the viewport switches to Material Preview to show it)
    if state.shading == "solid" or state.shading == "wire":
        setShading("material")
    changed()
    toast(p.name + (" (a Godot shader)" if p.shader else "") + " on " + meshes.length + " object" + ("" if meshes.length == 1 else "s") + "!")
thumbCache = Map()
thumbKit = None
def presetThumb(colId, i):
    key = colId + ":" + i
    if thumbCache.has(key):
        return thumbCache.get(key)
    def find_c_5(c):
        return c.id == colId
    const p = COLLECTIONS.find(find_c_5).presets[i]
    try:
        if not thumbKit:
            r = new THREE.WebGLRenderer({"antialias": True, "preserveDrawingBuffer": True})
            r.setPixelRatio(1)
            r.setSize(112, 112, False)
            r.outputColorSpace = THREE.SRGBColorSpace
            r.toneMapping = THREE.ACESFilmicToneMapping
            sc = new THREE.Scene()
            env = new THREE.PMREMGenerator(r).fromScene(new RoomEnvironment(), 0.04).texture
            ball = new THREE.Mesh(new THREE.SphereGeometry(1, 48, 32), new THREE.MeshPhysicalMaterial())
            knot = new THREE.Mesh(new THREE.TorusGeometry(0.62, 0.16, 16, 48), ball.material)
            knot.position.set(0, 0, 0.55)
            knot.rotation.x = 1.1
            sun = new THREE.DirectionalLight(0xffffff, 2.2)
            sun.position.set(2, 3, 3)
            amb = new THREE.AmbientLight(0xffffff, 0.3)
            sc.add(ball, sun, amb)
            c = new THREE.PerspectiveCamera(32, 1, 0.1, 50)
            c.position.set(0, 0.4, 4.2)
            c.lookAt(0, 0, 0)
            thumbKit = {"r": r, "sc": sc, "env": env, "ball": ball, "sun": sun, "amb": amb, "c": c}
        k = thumbKit
        Wd = p.world
        if not k.phys:
            k.phys = k.ball.material
        mat = k.phys
        if p.shader:
            sp = parseGd(p.shader)
            mat = new THREE.MeshBasicMaterial() if sp.modes.includes("unshaded") else new THREE.MeshPhysicalMaterial()
            if mat.isMeshPhysicalMaterial:
                setMaterial(mat, p.mat)
            applySpatial(mat, sp, {})
        else:
            setMaterial(mat, p.mat)
        k.ball.material = mat
        k.sc.environment = k.env if Wd.env else None
        k.sc.environmentIntensity = Wd.envStrength
        def fn_50():
            cv = document.createElement("canvas")
            cv.width = 4
            cv.height = 64
            g = cv.getContext("2d")
            gr = g.createLinearGradient(0, 0, 0, 64)
            gr.addColorStop(0, Wd.bg)
            gr.addColorStop(1, Wd.bg2)
            g.fillStyle = gr
            g.fillRect(0, 0, 4, 64)
            t = new THREE.CanvasTexture(cv)
            t.colorSpace = THREE.SRGBColorSpace
            return t
        k.sc.background = fn_50() if Wd.bg2 else new THREE.Color(Wd.bg)
        k.sun.color.set(p.light or "#ffffff")
        k.amb.intensity = Wd.ambient + 0.15
        k.r.toneMappingExposure = p.fx.exposure or 1
        k.r.render(k.sc, k.c)
        url = k.r.domElement.toDataURL("image/png")
        thumbCache.set(key, url)
        return url
    except Exception as e:
        return ""
# ==================================================================
# STATUS BAR
# ==================================================================
def status():
    objs = 0
    verts = 0
    tris = 0
    def traverse_fn_o_21(o):
        if o == world or o.name == "__target":
            return
        objs += 1
        if o.isMesh and o.geometry.attributes.position:
            verts += o.geometry.attributes.position.count
            tris += (o.geometry.index.count if o.geometry.index else o.geometry.attributes.position.count) / 3
    world.traverse(traverse_fn_o_21)
    a = state.active
    $("zr-status").innerHTML = "<span><b>" + ("Edit Mode" if state.mode == "edit" else "Object Mode") + "</b></span><span>Objects <b>" + objs + "</b></span><span>Vertices <b>" + verts.toLocaleString() + "</b></span><span>Triangles <b>" + Math.round(tris).toLocaleString() + "</b></span>" + ("<span>Picked vertices <b>" + state.edit.picked.size + "</b></span>" if state.edit else "") + "<span>Selected <b>" + (esc(a.name) if a else "nothing") + (" +" + (state.selected.length - 1) if state.selected.length > 1 else "") + "</b></span><span>Frame <b>" + state.frame + "</b> / " + state.end + "</span>"
# ==================================================================
# KEYBOARD (Blender-style)
# ==================================================================
# ---------- WASD: fly the view (what you look through, not a camera object) ----------
# W / S forward and back, A / D left and right, Q / E down and up, for as long as the keys are held.
# The speed follows how far you are from what you look at, so it feels the same up close and far away.
FLY_KEYS = {"KeyW": 1, "KeyA": 1, "KeyS": 1, "KeyD": 1, "KeyQ": 1, "KeyE": 1}
flying = Set()
flyT = 0
def typingIn(t):
    return t and (t.tagName == "INPUT" or t.tagName == "TEXTAREA" or t.tagName == "SELECT" or t.isContentEditable)
def on_keydown_3(e):
    if not FLY_KEYS[e.code] or e.metaKey or e.ctrlKey or e.altKey or e.shiftKey or typingIn(e.target) or document.querySelector(".zr-dlg-back"):
        return
    e.preventDefault()
    e.stopImmediatePropagation()
    if not flying.size:
        flyT = performance.now()
    flying.add(e.code)
    if viewName != "User":
        viewName = "User"
        info()
document.addEventListener("keydown", on_keydown_3, True)
def on_keyup(e):
    flying.delete(e.code)
document.addEventListener("keyup", on_keyup)
def on_blur_2():
    return flying.clear()
window.addEventListener("blur", on_blur_2)
flyV = new THREE.Vector3()
flyF = new THREE.Vector3()
flyR = new THREE.Vector3()
def flyStep(now):
    if not flying.size:
        return
    dt = Math.min(0.1, (now - flyT) / 1000)
    flyT = now
    dist = Math.max(0.5, cam.position.distanceTo(orbit.target))
    speed = dist * 0.9 + 0.5
    cam.getWorldDirection(flyF)
    flyR.crossVectors(flyF, cam.up).normalize()
    flyV.set(0, 0, 0)
    if flying.has("KeyW"):
        flyV.add(flyF)
    if flying.has("KeyS"):
        flyV.sub(flyF)
    if flying.has("KeyD"):
        flyV.add(flyR)
    if flying.has("KeyA"):
        flyV.sub(flyR)
    if flying.has("KeyE"):
        flyV.y += 1
    if flying.has("KeyQ"):
        flyV.y -= 1
    if not flyV.lengthSq():
        return
    flyV.normalize().multiplyScalar(speed * dt)
    cam.position.add(flyV)
    orbit.target.add(flyV)
def on_keydown_4(e):
    t = e.target
    if t and (t.tagName == "INPUT" or t.tagName == "TEXTAREA" or t.tagName == "SELECT" or t.isContentEditable):
        return
    if document.querySelector(".zr-dlg-back"):
        return
    k = e.key
    mod = e.metaKey or e.ctrlKey
    def go(fn):
        e.preventDefault()
        fn()
    if mod and not e.shiftKey and k.toLowerCase() == "z":
        return go(undo)
    if mod and (k.toLowerCase() == "y" or e.shiftKey and k.toLowerCase() == "z"):
        return go(redo)
    if mod and k.toLowerCase() == "s":
        return go(saveFile)
    if mod and k.toLowerCase() == "o":
        def go_fn():
            return pickFile(".zr,.json")
        return go(go_fn)
    if mod and k.toLowerCase() == "n":
        def go_fn_2():
            return newScene()
        return go(go_fn_2)
    if mod and e.shiftKey and k.toLowerCase() == "a":
        return go(applyTransform)
    if mod and k.toLowerCase() == "a":
        def go_fn_3():
            return selectAll(True)
        return go(go_fn_3)
    if mod and k.toLowerCase() == "p":
        return go(parentSel)
    if k == "F12":
        return go(renderAnimation if mod else renderImage)
    if mod and k == "1":
        def go_fn_4():
            return view("back")
        return go(go_fn_4)
    if mod and k == "3":
        def go_fn_5():
            return view("left")
        return go(go_fn_5)
    if mod and k == "7":
        def go_fn_6():
            return view("bottom")
        return go(go_fn_6)
    if mod:
        return
    if e.altKey:
        if e.code == "KeyA":
            def go_fn_7():
                return selectAll(False)
            return go(go_fn_7)
        if e.code == "KeyH":
            def go_fn_8():
                return hideSel(False)
            return go(go_fn_8)
        if e.code == "KeyP":
            return go(clearParent)
        if e.code == "KeyI":
            return go(removeKey)
        return
    if e.shiftKey:
        if k == "A" or k == "a":
            def go_fn_9():
                return openMenu("add", lastMouse)
            return go(go_fn_9)
        if k == "D" or k == "d":
            return go(duplicate)
        if k == "S" or k == "s":
            def go_fn_10():
                return setTool("scale")
            return go(go_fn_10)
        if k == "ArrowLeft":
            def go_fn_11():
                return goFrame(1)
            return go(go_fn_11)
        if k == "ArrowRight":
            def go_fn_12():
                return goFrame(state.end)
            return go(go_fn_12)
        return
    switch k:
        case "g", "G":
            def go_fn_13():
                return setTool("translate")
            return go(go_fn_13)
        case "r", "R":
            def go_fn_14():
                return setTool("rotate")
            return go(go_fn_14)
        case "x", "X", "Delete", "Backspace":
            return go(del_)
        case "h", "H":
            def go_fn_15():
                return hideSel(True)
            return go(go_fn_15)
        case "Tab":
            def go_fn_16():
                return setMode("object" if state.mode == "edit" else "edit")
            return go(go_fn_16)
        case "m", "M":
            return go(editMerge)
        case "z", "Z":
            def go_fn_17():
                return setShading({"wire": "solid", "solid": "material", "material": "rendered", "rendered": "wire"}[state.shading])
            return go(go_fn_17)
        case "1":
            def go_fn_18():
                return view("front")
            return go(go_fn_18)
        case "3":
            def go_fn_19():
                return view("right")
            return go(go_fn_19)
        case "7":
            def go_fn_20():
                return view("top")
            return go(go_fn_20)
        case "5":
            return go(toggleOrtho)
        case "0":
            return go(lookThroughSceneCamera)
        case "f", "F", ".":
            def go_fn_21():
                return frameObjects(state.selected)
            return go(go_fn_21)
        case "Home":
            def go_fn_22():
                return frameObjects([])
            return go(go_fn_22)
        case "i", "I":
            return go(insertKey)
        case " ":
            def go_fn_23():
                return play()
            return go(go_fn_23)
        case "ArrowLeft":
            def go_fn_24():
                return goFrame(state.frame - 1)
            return go(go_fn_24)
        case "ArrowRight":
            def go_fn_25():
                return goFrame(state.frame + 1)
            return go(go_fn_25)
        case "t", "T":
            def go_fn_26():
                return togglePanel("left")
            return go(go_fn_26)
        case "n", "N":
            def go_fn_27():
                return togglePanel("right")
            return go(go_fn_27)
        case "?":
            return go(shortcuts)
        case "Escape":
            if not menuEl.hidden:
                return go(closeMenu)
            if state.mode == "edit":
                def go_fn_28():
                    return setMode("object")
                return go(go_fn_28)
            return
document.addEventListener("keydown", on_keydown_4)
# hold Ctrl (or Cmd) while dragging to snap just this once
def on_keydown_5(e):
    if (e.key == "Control" or e.key == "Meta") and gizmo.dragging and not state.snap:
        state.snap = True
        applySnap()
        state._tmpSnap = True
document.addEventListener("keydown", on_keydown_5)
def on_keyup_2(e):
    if (e.key == "Control" or e.key == "Meta") and state._tmpSnap:
        state.snap = False
        state._tmpSnap = False
        applySnap()
document.addEventListener("keyup", on_keyup_2)
# ==================================================================
# TOOLBAR WIRING
# ==================================================================
def on_click_12(e):
    const b = e.target.closest("[data-tool]")
    if b:
        setTool(b.dataset.tool)
        savePrefs()
$("zr-tools").addEventListener("click", on_click_12)
def on_click_13(e):
    const b = e.target.closest("[data-space]")
    if b:
        setSpace(b.dataset.space)
        savePrefs()
        if state.edit:
            editRefresh()
$("zr-space").addEventListener("click", on_click_13)
def on_click_14(e):
    const b = e.target.closest("[data-mode]")
    if b:
        setMode(b.dataset.mode)
$("zr-mode").addEventListener("click", on_click_14)
def on_click_15(e):
    const b = e.target.closest("[data-shade]")
    if b:
        setShading(b.dataset.shade)
$("zr-shading").addEventListener("click", on_click_15)
def on_click_16():
    state.snap = not state.snap
    $("zr-snap").setAttribute("aria-pressed", String(state.snap))
    applySnap()
    savePrefs()
$("zr-snap").addEventListener("click", on_click_16)
def on_input_2(e):
    return goFrame(Number(e.target.value))
$("zr-frame").addEventListener("input", on_input_2)
def on_change_3(e):
    return goFrame(Number(e.target.value))
$("zr-frame-n").addEventListener("change", on_change_3)
def on_change_4(e):
    state.end = Math.max(2, Math.min(100000, Number(e.target.value) or 120))
    setFrameRange()
    goFrame(state.frame)
    drawKeys()
    changed()
$("zr-end").addEventListener("change", on_change_4)
def on_change_5(e):
    state.fps = Math.max(1, Math.min(120, Number(e.target.value) or 24))
    changed()
$("zr-fps").addEventListener("change", on_change_5)
def on_click_17():
    return play()
$("zr-play").addEventListener("click", on_click_17)
def on_click_18():
    return goFrame(1)
$("zr-first").addEventListener("click", on_click_18)
def on_click_19():
    return goFrame(state.end)
$("zr-last").addEventListener("click", on_click_19)
$("zr-key").addEventListener("click", insertKey)
$("zr-unkey").addEventListener("click", removeKey)
# ==================================================================
# LOOP
# ==================================================================
def resize():
    w = viewEl.clientWidth or 1
    h = viewEl.clientHeight or 1
    renderer.setSize(w, h, False)
    viewFx.c.setPixelRatio(renderer.getPixelRatio())
    viewFx.c.setSize(w, h)
    renderer.getDrawingBufferSize(gdRes.value)
    persp.aspect = w / h
    persp.updateProjectionMatrix()
    hh = ortho.userData.h or cam.position.distanceTo(orbit.target) * Math.tan(persp.fov * DEG / 2)
    ortho.top = hh
    ortho.bottom = -hh
    ortho.left = -hh * w / h
    ortho.right = hh * w / h
    ortho.updateProjectionMatrix()
ResizeObserver(resize).observe(viewEl)
lastOrthoDist = 0
def frame(now):
    requestAnimationFrame(frame)
    gdTime.value = now / 1000
    if state.playing:
        playAcc += now - playT
        playT = now
        step = 1000 / state.fps
        if playAcc >= step:
            n = Math.floor(playAcc / step)
            playAcc -= n * step
            goFrame(1 if state.frame + n > state.end else state.frame + n, True)
            status()
    flyStep(now)
    orbit.update()
    # orthographic zoom follows the wheel (OrbitControls dollies the camera; we turn that distance into a size)
    if cam.isOrthographicCamera:
        d = cam.position.distanceTo(orbit.target)
        if Math.abs(d - lastOrthoDist) > 1e-4:
            lastOrthoDist = d
            ortho.userData.h = d * Math.tan(persp.fov * DEG / 2)
            resize()
    headlight.position.copy(cam.position)
    headlight.target.position.copy(orbit.target)
    world.updateMatrixWorld(True)
    for h in helperOf.values():
        h.group.matrix.copy(h.obj.matrixWorld)
        h.group.visible = h.obj.visible and isShown(h.obj)
        h.group.matrixWorldNeedsUpdate = True
    def each_b_8(b):
        return b.update()
    boxes.forEach(each_b_8)
    if state.edit:
        m = state.edit.mesh.matrixWorld
        def each_x_4(x):
            x.matrix.copy(m)
            x.matrixWorldNeedsUpdate = True
        [state.edit.points, state.edit.pickedPts, state.edit.wire].forEach(each_x_4)
    if dirty.outliner:
        dirty.outliner = False
        renderOutliner()
    if dirty.props:
        dirty.props = False
        renderProps()
    if dirty.propValues:
        dirty.propValues = False
        updatePropValues()
    grid.visible = state.shading != "rendered"
    # pass 1: your objects (Solid and Wire swap in their own material); pass 2: grid, icons, boxes and the gizmo,
    # which keep their own look but still hide behind your objects
    renderer.autoClear = False
    renderer.clear()
    ov = scene.overrideMaterial
    bg = scene.background
    hv = helpers.visible
    gv = gizmoHelper.visible
    helpers.visible = False
    gizmoHelper.visible = False
    if state.shading == "rendered" and fxActive():
        syncFx(viewFx, cam)
        viewFx.c.render()
    else:
        renderer.render(scene, cam)
    scene.overrideMaterial = None
    scene.background = None
    world.visible = False
    helpers.visible = hv
    gizmoHelper.visible = gv
    renderer.render(scene, cam)
    world.visible = True
    scene.background = bg
    scene.overrideMaterial = ov
    if collab:
        collab.frame(cam, viewEl.clientWidth, viewEl.clientHeight)
    drawGizmo()
def isShown(o):
    cfor let p = o; p; p = p.parent:
        if not p.visible:
            return False
    return True
# ==================================================================
# START
# ==================================================================
try:
    p = JSON.parse(localStorage.getItem(PREFS) or "{}")
    if p.shading:
        state.shading = p.shading
    if p.fxCollection:
        state.fxCollection = p.fxCollection
    if p.fxApplyMat == False:
        state.fxApplyMat = False
    if p.fxApplyScene == False:
        state.fxApplyScene = False
    if p.snap:
        state.snap = True
        $("zr-snap").setAttribute("aria-pressed", "true")
    if p.tool:
        setTool(p.tool)
    if p.space:
        setSpace(p.space)
    if p.left == False:
        $("zr-app").classList.add("zr-no-left")
    if p.right == False:
        $("zr-app").classList.add("zr-no-right")
except Exception as e:
    pass
applySnap()
setShading(state.shading)
resize()
started = False
try:
    saved = None if EMBED else localStorage.getItem(STORE)
    if saved:
        restore(JSON.parse(saved), False)
        started = True
except Exception as e:
    console.warn("[Zonerider] could not reopen the saved scene", e)
if not started:
    newScene(False)
    undoStack.length = 0
setFrameRange()
info()
def frame_t(t):
    playT = t
    frame(t)
requestAnimationFrame(frame_t)
def gizmo_dragging():
    return gizmo.dragging
collab = None if EMBED else installCollab({"hydrateGd": hydrateGd, "THREE": THREE, "world": world, "state": state, "helpers": helpers, "PRIMS": PRIMS, "primGeometry": primGeometry, "attachTarget": attachTarget, "rememberLights": rememberLights, "byUuid": byUuid, "select": select, "setMode": setMode, "frameObjects": frameObjects, "serialize": serialize, "restore": restore, "changed": changed, "afterRemote": afterRemote, "FX_DEFAULTS": FX_DEFAULTS, "gizmoDragging": gizmo_dragging})
if collab:
    b = collab.button({"cls": "zr-share"})
    shade = $("zr-shading")
    shade.parentNode.insertBefore(b, shade)
# ==================================================================
# EMBED: Writeout and Bitbook open Zonerider in a frame to make a 3D Scene block!
# The page sends { zr: 'load', scene } (scene null = a fresh one), and Done sends back
# { zr: 'done', scene, png } (the .zr scene and a picture of it), Cancel sends { zr: 'cancel' }.
# ==================================================================
def embedPicture():
    v = $("zr-view").getBoundingClientRect()
    w = 960
    h = Math.max(360, Math.min(720, Math.round(w * (v.height / Math.max(1, v.width)) or 540)))
    def with_render_setup_fn_3():
        r = offRenderer(w, h)
        rc = renderCamera(w, h)
        if r.zrFx:
            syncFx(r.zrFx, rc)
            r.zrFx.c.render()
        else:
            r.render(scene, rc)
        u = r.domElement.toDataURL("image/jpeg", 0.88)
        r.dispose()
        return u
    return withRenderSetup(with_render_setup_fn_3)
if EMBED:
    document.body.classList.add("zr-embedded")
    brand = document.querySelector(".zr-brand")
    if brand:
        brand.target = "_blank"
        brand.rel = "noopener"
    box = document.createElement("div")
    box.className = "zr-embed-btns"
    box.innerHTML = "<button type=\"button\" class=\"zr-btn\" id=\"zr-embed-cancel\">Cancel</button><button type=\"button\" class=\"zr-btn primary\" id=\"zr-embed-done\" title=\"Put this scene in your document!\">Done</button>"
    document.querySelector(".zr-top").appendChild(box)
    # (every message carries the page's token from #t=..., so only the page that opened this frame listens)
    token = (regex(r"[#&]t=([\w-]+)", "").exec(location.hash) or [])[1] or ""
    def fn_msg(msg):
        return window.parent.postMessage(Object.assign({"t": token}, msg), location.origin)
    tell = fn_msg
    def onclick_2():
        return tell({"zr": "cancel"})
    $("zr-embed-cancel").onclick = onclick_2
    def onclick_3():
        if state.mode == "edit":
            setMode("object")
        png = ""
        try:
            png = embedPicture()
        except Exception as e:
            console.warn("[Zonerider] the picture failed", e)
        tell({"zr": "done", "scene": serialize(), "png": png})
    $("zr-embed-done").onclick = onclick_3
    def on_message(ev):
        if ev.origin != location.origin or not ev.data or ev.data.zr != "load" or ev.data.t != token:
            return
        try:
            if ev.data.scene:
                restore(ev.data.scene, False)
            else:
                newScene(False)
        except Exception as e:
            toast("That scene could not be opened: " + e.message)
            newScene(False)
        undoStack.length = 0
        redoStack.length = 0
    window.addEventListener("message", on_message)
    tell({"zr": "ready"})
# The file "Keep a file on this computer" writes and reads: a .zr scene, the same as File > Save
def make_11():
    return JSON.stringify(serialize())
def load_2(text):
    restore(JSON.parse(text), True)
window.radiiFileFormat = {"ext": ".zr", "mime": "application/json", "make": make_11, "load": load_2}
def error_2():
    return gdError
def collab_2():
    return collab
def view_cam():
    return cam
def view_target():
    return orbit.target
window.Zonerider = {"gd": {"parseGd": parseGd, "openGdText": openGdText, "applyObjectShader": applyObjectShader, "applyScreenShader": applyScreenShader, "gdCheck": gdCheck, "EXAMPLES": EXAMPLES, "error": error_2}, "collab": collab_2, "viewCam": view_cam, "viewTarget": view_target, "THREE": THREE, "scene": scene, "world": world, "state": state, "addPrim": addPrim, "addLight": addLight, "addCamera": addCamera, "addEmpty": addEmpty, "select": select, "setMode": setMode, "setShading": setShading, "setTool": setTool, "view": view, "insertKey": insertKey, "goFrame": goFrame, "serialize": serialize, "restore": restore, "exportAs": exportAs, "renderImage": renderImage, "undo": undo, "redo": redo, "editSelectAll": editSelectAll, "editMerge": editMerge, "del": del_, "duplicate": duplicate, "frameObjects": frameObjects, "menus": MENUS, "ico": ico, "toast": toast, "togglePanel": togglePanel, "setTab": setTab, "PRIMS": PRIMS}
