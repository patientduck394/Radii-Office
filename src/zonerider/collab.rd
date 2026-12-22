# radix: js
# =====================================================================
# Radii Collab adapter for Zonerider! Build a 3D scene together, live.
# Every object is its own synced unit ('ob:<uuid>': its place in the tree, transform, material, light or camera
# settings), so two people moving different objects never collide. A mesh's vertices ride in their own unit
# ('geo:<uuid>.<version>'), so dragging a big imported model doesn't resend its geometry, and built-in shapes
# send only their settings. The world, render settings, screen effects, animation range and comments are one
# more unit ('settings'). Other people's selections glow in their color with a name tag, and Follow jumps to
# what they're working on. Everything else (rooms, encryption, chat, invites) is Radii Collab itself.
# =====================================================================
export def installCollab(Z):
    RC = window.RadiiCollab
    if not RC:
        return None
    js(r"""const { THREE, world, state } = Z;""")
    declare THREE, world, state
    root = document.documentElement.style
    root.setProperty("--rc-a", "#a3e635")
    root.setProperty("--rc-b", "#4d7c0f")
    root.setProperty("--rc-rim", "#d9f99d")
    root.setProperty("--rc-glow", "rgba(132, 204, 22, 0.35)")
    clone = lambda o: JSON.parse(JSON.stringify(o))
    kindOf = lambda o: "Mesh" if o.isMesh else ("PointLight" if o.isPointLight else ("DirectionalLight" if o.isDirectionalLight else ("SpotLight" if o.isSpotLight else ("PerspectiveCamera" if o.isPerspectiveCamera else ("Group" if o.isGroup else "Object3D")))))
    kids = lambda p: p.children.filter(lambda c: c.name != "__target")
    geoCache = new Map()
    # geometry unit key -> its JSON (built once)
    seen = new WeakMap()
    # object -> { mk: material json, gk: geometry key } it was last built from
    matLoader = new THREE.MaterialLoader()
    geoLoader = new THREE.BufferGeometryLoader()
    def geoKey(o):
        z = o.userData.zr or {}
        if z.prim and Z.PRIMS[z.prim]:
            return None
        return (("geo:" + o.geometry.uuid) + ".") + (z.gv or 0)
    def matJson(m):
        @arrow
        def _cb8wke_1(x):
            j = x.toJSON()
            del j.metadata
            return j
        pick = _cb8wke_1
        return m.map(pick) if Array.isArray(m) else pick(m)
    # ---------- Snapshot: the scene as units ----------
    def snapshot():
        out = {"settings": {"world": state.worldSet, "render": state.renderSet, "fx": state.fxSet, "screenShader": state.screenShader or None, "end": state.end, "fps": state.fps, "sceneCamera": state.sceneCamera, "comments": state.comments or []}}
        Z.rememberLights()
        @arrow
        def _cb8wke_2(o):
            if (o == world) or (o.name == "__target"):
                return
            o.updateMatrix()
            ud = clone(o.userData or {})
            u = {"p": "" if (o.parent == world) else o.parent.uuid, "i": kids(o.parent).indexOf(o), "k": kindOf(o), "n": o.name, "m": o.matrix.toArray(), "v": o.visible, "ud": ud, "sh": [not (not o.castShadow), not (not o.receiveShadow)]}
            if o.isMesh:
                u.mat = matJson(o.material)
                const gk = geoKey(o)
                u.g = gk
                if gk:
                    if not geoCache.has(gk):
                        const j = o.geometry.toJSON()
                        del j.metadata
                        geoCache.set(gk, j)
                    out[gk] = geoCache.get(gk)
            if o.isLight:
                u.l = {"c": "#" + o.color.getHexString(), "i": o.userData.zrIntensity if (o.userData.zrIntensity != None) else o.intensity, "d": o.distance or 0, "a": o.angle or 0, "pe": o.penumbra or 0, "de": o.decay if (o.decay != None) else 2, "cs": not (not o.castShadow)}
            if o.isPerspectiveCamera:
                u.c = {"fov": o.fov, "near": o.near, "far": o.far, "aspect": o.aspect}
            out["ob:" + o.uuid] = u
        world.traverse(_cb8wke_2)
        return out
    # ---------- Apply: build or update objects in place ----------
    def build(v, uuid):
        let o
        if v.k == "Mesh":
            o = new THREE.Mesh(new THREE.BufferGeometry(), new THREE.MeshPhysicalMaterial())
        elif v.k == "PointLight":
            o = new THREE.PointLight()
        elif v.k == "DirectionalLight":
            o = new THREE.DirectionalLight()
        elif v.k == "SpotLight":
            o = new THREE.SpotLight()
        elif v.k == "PerspectiveCamera":
            o = new THREE.PerspectiveCamera()
        elif v.k == "Group":
            o = new THREE.Group()
        else:
            o = new THREE.Object3D()
        o.uuid = uuid
        return o
    # false: the geometry hasn't arrived yet (try again on the next change)
    def update(o, v, changed):
        o.name = v.n
        o.matrix.fromArray(v.m)
        o.matrix.decompose(o.position, o.quaternion, o.scale)
        o.visible = v.v
        o.userData = clone(v.ud or {})
        o.castShadow = not (not (v.sh and v.sh[0]))
        o.receiveShadow = not (not (v.sh and v.sh[1]))
        was = seen.get(o) or {}
        if o.isMesh:
            const z = o.userData.zr or {}
            const gk = v.g or (("prim:" + (z.prim or "")) + JSON.stringify(z.params or {}))
            if gk != was.gk:
                if v.g:
                    const j = changed[v.g] or RC.unit(v.g)
                    if not j:
                        return False
                    o.geometry.dispose()
                    o.geometry = geoLoader.parse(j)
                elif z.prim and Z.PRIMS[z.prim]:
                    o.geometry.dispose()
                    o.geometry = Z.primGeometry(z.prim, Object.assign({}, Z.PRIMS[z.prim].params, z.params or {}))
                was.gk = gk
            const mk = JSON.stringify(v.mat)
            if mk != was.mk:
                const mm = v.mat.map(lambda m: matLoader.parse(m)) if Array.isArray(v.mat) else matLoader.parse(v.mat)
                (mm if Array.isArray(mm) else [mm]).forEach(lambda x: Z.hydrateGd(x))
                o.material = mm
                was.mk = mk
        if o.isLight and v.l:
            o.color.set(v.l.c)
            o.userData.zrIntensity = v.l.i
            o.intensity = v.l.i
            if "distance" in o:
                o.distance = v.l.d
            if o.isSpotLight:
                o.angle = v.l.a
                o.penumbra = v.l.pe
            if "decay" in o:
                o.decay = v.l.de
            o.castShadow = v.l.cs
            if o.shadow:
                o.shadow.mapSize.set(2048, 2048)
                o.shadow.bias = -0.0005
            Z.attachTarget(o)
        if o.isPerspectiveCamera and v.c:
            o.fov = v.c.fov
            o.near = v.c.near
            o.far = v.c.far
            o.aspect = v.c.aspect or o.aspect
            o.updateProjectionMatrix()
        seen.set(o, was)
        return True
    # what I'm in the middle of keeps MY version (it syncs when I let go)
    def busy(o):
        if Z.gizmoDragging() and (state.selected.includes(o) or (state.active == o)):
            return True
        if state.edit and (state.edit.mesh == o):
            return True
        return False
    def apply(changed, full):
        again = []
        if full:
            while world.children.length:
                world.remove(world.children[0])
        if changed.settings:
            const s = changed.settings
            Object.assign(state.worldSet, s.world or {})
            Object.assign(state.renderSet, s.render or {})
            state.fxSet = Object.assign({}, Z.FX_DEFAULTS, s.fx or {})
            state.end = s.end or state.end
            state.fps = s.fps or state.fps
            state.sceneCamera = s.sceneCamera or None
            state.comments = s.comments or []
            state.screenShader = s.screenShader or None
        keys = Object.keys(changed).filter(lambda k: k.indexOf("ob:") == 0)
        placed = []
        @arrow
        def _cb8wke_3(k):
            uuid = k.slice(3)
            v = changed[k]
            o = Z.byUuid(uuid)
            if v is null:
                if o and o.parent:
                    if state.edit and (state.edit.mesh == o):
                        Z.setMode("object")
                    o.parent.remove(o)
                return
            if o and busy(o):
                again.push(k)
                return
            if (not o) or (kindOf(o) != v.k):
                const fresh = build(v, uuid)
                if o:
                    kids(o).forEach(lambda c: fresh.add(c))
                    if o.parent:
                        o.parent.remove(o)
                o = fresh
            if not update(o, v, changed):
                again.push(k)
                if not o.parent:
                    world.add(o)
            placed.push([o, v])
        keys.forEach(_cb8wke_3)
        # the tree: each object under its parent, in its place
        js(r"""placed.forEach(([o, v]) => {
            const parent = v.p ? Z.byUuid(v.p) : world;
            if (!parent) { if (!o.parent) world.add(o); again.push('ob:' + o.uuid); return; }
            if (o.parent !== parent) parent.add(o);
        });""")
        # ...in its place among its brothers and sisters (the outliner's order)
        js(r"""placed.forEach(([o, v]) => {
            const p = o.parent; if (!p) return;
            const list = kids(p), at = list.indexOf(o), want = Math.min(Math.max(0, v.i | 0), list.length - 1);
            if (at < 0 || at === want) return;
            p.children.splice(p.children.indexOf(o), 1);
            const rest = kids(p), before = rest[want];
            if (before) p.children.splice(p.children.indexOf(before), 0, o); else p.children.push(o);
        });""")
        Z.afterRemote()
        return again
    # ---------- Sessions + backups ----------
    BACKUP = "zonerider_collab_backup"
    def backup():
        try:
            localStorage.setItem(BACKUP, JSON.stringify(Z.serialize()))
            return True
        except Exception as e:
            return False
    def hasBackup():
        try:
            return not (not localStorage.getItem(BACKUP))
        except Exception as e:
            return False
    def restoreBackup():
        b = JSON.parse(localStorage.getItem(BACKUP) or "null")
        if not b:
            return
        Z.restore(b, True)
        try:
            localStorage.removeItem(BACKUP)
        except Exception as e:
            pass
    def begin(mode):
        if mode == "guest":
            while world.children.length:
                world.remove(world.children[0])
            Z.afterRemote()
    # ---------- Presence: who has what selected ----------
    def cursor():
        return {"s": state.active.uuid if state.active else None, "e": state.mode == "edit"}
    def where(cur):
        if (not cur) or (not cur.s):
            return "Looking around"
        o = Z.byUuid(cur.s)
        return (("Editing the vertices of " if cur.e else "Working on ") + o.name) if o else "Looking around"
    marks = new Map()
    # peer id -> { box, tag }
    def drawCursors(peers):
        live = new Set()
        @arrow
        def _cb8wke_4(p):
            o = Z.byUuid(p.cur.s) if (p.cur and p.cur.s) else None
            if not o:
                return
            live.add(p.id)
            let m = marks.get(p.id)
            if (not m) or (m.obj != o):
                if m:
                    Z.helpers.remove(m.box)
                    m.tag.remove()
                const box = new THREE.BoxHelper(o, new THREE.Color(p.color))
                box.material.depthTest = False
                box.material.transparent = True
                box.material.opacity = 0.95
                Z.helpers.add(box)
                const tag = document.createElement("div")
                tag.className = "zr-peer"
                document.getElementById("zr-view").appendChild(tag)
                m = {"box": box, "tag": tag, "obj": o}
                marks.set(p.id, m)
            m.box.material.color.set(p.color)
            m.tag.style.background = p.color
            m.tag.textContent = (p.name or "Someone") + (" (vertices)" if p.cur.e else "")
        peers.forEach(_cb8wke_4)
        for id, m in marks:
            if not live.has(id):
                Z.helpers.remove(m.box)
                m.tag.remove()
                marks.delete(id)
    # each frame: boxes follow their objects, name tags sit above them
    v3 = new THREE.Vector3()
    def frame(camera, w, h):
        for m in marks.values():
            if not m.obj.parent:
                m.tag.style.display = "none"
                continue
            m.box.update()
            const b = new THREE.Box3().setFromObject(m.obj)
            if b.isEmpty():
                b.setFromCenterAndSize(m.obj.getWorldPosition(v3.clone()), new THREE.Vector3(0.5, 0.5, 0.5))
            v3.set((b.min.x + b.max.x) / 2, b.max.y, (b.min.z + b.max.z) / 2).project(camera)
            const off = (v3.z > 1) or (v3.z < (-1))
            m.tag.style.display = "none" if off else ""
            m.tag.style.left = (((v3.x + 1) / 2) * w) + "px"
            m.tag.style.top = (((1 - v3.y) / 2) * h) + "px"
    def follow(cur):
        o = Z.byUuid(cur.s) if (cur and cur.s) else None
        if not o:
            return
        if state.mode == "edit":
            Z.setMode("object")
        Z.select([o])
        Z.frameObjects([o])
    # ---------- Comments, pinned to objects (or the whole scene) ----------
    @arrow
    def _cb8wke_6():
        @arrow
        def _cb8wke_7(c):
            o = Z.byUuid(c.obj) if c.obj else None
            return {"id": c.id, "where": o.name if o else "The scene", "items": c.items}
        return (state.comments or []).map(_cb8wke_7)
    @arrow
    def _cb8wke_8(text, me):
        state.comments = state.comments or []
        state.comments.push({"id": "c" + RC.uid(8), "obj": state.active.uuid if state.active else None, "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
        Z.changed()
        return True
    @arrow
    def _cb8wke_9(id, text, me):
        c = (state.comments or []).find(lambda x: x.id == id)
        if c:
            c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            Z.changed()
    @arrow
    def _cb8wke_10(id):
        state.comments = (state.comments or []).filter(lambda x: x.id != id)
        Z.changed()
    @arrow
    def _cb8wke_11(id):
        c = (state.comments or []).find(lambda x: x.id == id)
        o = Z.byUuid(c.obj) if (c and c.obj) else None
        if o:
            Z.select([o])
            Z.frameObjects([o])
    comments = {"hint": "Comment on the selected object (or the scene)", "list": _cb8wke_6, "add": _cb8wke_8, "reply": _cb8wke_9, "resolve": _cb8wke_10, "jump": _cb8wke_11}
    RC.init({"app": "zonerider", "appName": "Zonerider", "docName": "scene", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": lambda: False, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restoreBackup, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    return {"frame": frame, "share": lambda: RC.toggle and RC.toggle(), "button": lambda o: RC.shareButton(o)}
