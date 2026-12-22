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
    def clone(o):
        return JSON.parse(JSON.stringify(o))
    def kindOf(o):
        return "Mesh" if o.isMesh else ("PointLight" if o.isPointLight else ("DirectionalLight" if o.isDirectionalLight else ("SpotLight" if o.isSpotLight else ("PerspectiveCamera" if o.isPerspectiveCamera else ("Group" if o.isGroup else "Object3D")))))
    def kids(p):
        def keep_c(c):
            return c.name != "__target"
        return p.children.filter(keep_c)
    geoCache = Map()
    # geometry unit key -> its JSON (built once)
    seen = WeakMap()
    # object -> { mk: material json, gk: geometry key } it was last built from
    matLoader = new THREE.MaterialLoader()
    geoLoader = new THREE.BufferGeometryLoader()
    def geoKey(o):
        z = o.userData.zr or {}
        if z.prim and Z.PRIMS[z.prim]:
            return None
        return "geo:" + o.geometry.uuid + "." + (z.gv or 0)
    def matJson(m):
        def pick(x):
            j = x.toJSON()
            del j.metadata
            return j
        return m.map(pick) if Array.isArray(m) else pick(m)
    # ---------- Snapshot: the scene as units ----------
    def snapshot():
        out = {"settings": {"world": state.worldSet, "render": state.renderSet, "fx": state.fxSet, "screenShader": state.screenShader or None, "end": state.end, "fps": state.fps, "sceneCamera": state.sceneCamera, "comments": state.comments or []}}
        Z.rememberLights()
        def traverse_fn_o(o):
            if o == world or o.name == "__target":
                return
            o.updateMatrix()
            ud = clone(o.userData or {})
            u = {"p": "" if o.parent == world else o.parent.uuid, "i": kids(o.parent).indexOf(o), "k": kindOf(o), "n": o.name, "m": o.matrix.toArray(), "v": o.visible, "ud": ud, "sh": [not not o.castShadow, not not o.receiveShadow]}
            if o.isMesh:
                u.mat = matJson(o.material)
                gk = geoKey(o)
                u.g = gk
                if gk:
                    if not geoCache.has(gk):
                        j = o.geometry.toJSON()
                        del j.metadata
                        geoCache.set(gk, j)
                    out[gk] = geoCache.get(gk)
            if o.isLight:
                u.l = {"c": "#" + o.color.getHexString(), "i": o.userData.zrIntensity if o.userData.zrIntensity != None else o.intensity, "d": o.distance or 0, "a": o.angle or 0, "pe": o.penumbra or 0, "de": o.decay if o.decay != None else 2, "cs": not not o.castShadow}
            if o.isPerspectiveCamera:
                u.c = {"fov": o.fov, "near": o.near, "far": o.far, "aspect": o.aspect}
            out["ob:" + o.uuid] = u
        world.traverse(traverse_fn_o)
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
        o.castShadow = not not (v.sh and v.sh[0])
        o.receiveShadow = not not (v.sh and v.sh[1])
        was = seen.get(o) or {}
        if o.isMesh:
            z = o.userData.zr or {}
            gk = v.g or "prim:" + (z.prim or "") + JSON.stringify(z.params or {})
            if gk != was.gk:
                if v.g:
                    j = changed[v.g] or RC.unit(v.g)
                    if not j:
                        return False
                    o.geometry.dispose()
                    o.geometry = geoLoader.parse(j)
                elif z.prim and Z.PRIMS[z.prim]:
                    o.geometry.dispose()
                    o.geometry = Z.primGeometry(z.prim, Object.assign({}, Z.PRIMS[z.prim].params, z.params or {}))
                was.gk = gk
            mk = JSON.stringify(v.mat)
            if mk != was.mk:
                def map_m(m):
                    return matLoader.parse(m)
                mm = v.mat.map(map_m) if Array.isArray(v.mat) else matLoader.parse(v.mat)
                def each_x(x):
                    return Z.hydrateGd(x)
                (mm if Array.isArray(mm) else [mm]).forEach(each_x)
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
        if Z.gizmoDragging() and (state.selected.includes(o) or state.active == o):
            return True
        if state.edit and state.edit.mesh == o:
            return True
        return False
    def apply(changed, full):
        again = []
        if full:
            while world.children.length:
                world.remove(world.children[0])
        if changed.settings:
            s = changed.settings
            Object.assign(state.worldSet, s.world or {})
            Object.assign(state.renderSet, s.render or {})
            state.fxSet = Object.assign({}, Z.FX_DEFAULTS, s.fx or {})
            state.end = s.end or state.end
            state.fps = s.fps or state.fps
            state.sceneCamera = s.sceneCamera or None
            state.comments = s.comments or []
            state.screenShader = s.screenShader or None
        def keep_k(k):
            return k.indexOf("ob:") == 0
        keys = Object.keys(changed).filter(keep_k)
        placed = []
        def each_k(k):
            uuid = k.slice(3)
            v = changed[k]
            o = Z.byUuid(uuid)
            if v is null:
                if o and o.parent:
                    if state.edit and state.edit.mesh == o:
                        Z.setMode("object")
                    o.parent.remove(o)
                return
            if o and busy(o):
                again.push(k)
                return
            if not o or kindOf(o) != v.k:
                fresh = build(v, uuid)
                if o:
                    def each_c(c):
                        return fresh.add(c)
                    kids(o).forEach(each_c)
                    if o.parent:
                        o.parent.remove(o)
                o = fresh
            if not update(o, v, changed):
                again.push(k)
                if not o.parent:
                    world.add(o)
            placed.push([o, v])
        keys.forEach(each_k)
        # the tree: each object under its parent, in its place
        def each_2([o, v]):
            parent = Z.byUuid(v.p) if v.p else world
            if not parent:
                if not o.parent:
                    world.add(o)
                again.push("ob:" + o.uuid)
                return
            if o.parent != parent:
                parent.add(o)
        placed.forEach(each_2)
        # ...in its place among its brothers and sisters (the outliner's order)
        def each_3([o, v]):
            p = o.parent
            if not p:
                return
            list = kids(p)
            at = list.indexOf(o)
            want = Math.min(Math.max(0, v.i | 0), list.length - 1)
            if at < 0 or at == want:
                return
            p.children.splice(p.children.indexOf(o), 1)
            rest = kids(p)
            before = rest[want]
            if before:
                p.children.splice(p.children.indexOf(before), 0, o)
            else:
                p.children.push(o)
        placed.forEach(each_3)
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
            return not not localStorage.getItem(BACKUP)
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
        if not cur or not cur.s:
            return "Looking around"
        o = Z.byUuid(cur.s)
        return ("Editing the vertices of " if cur.e else "Working on ") + o.name if o else "Looking around"
    marks = Map()
    # peer id -> { box, tag }
    def drawCursors(peers):
        live = Set()
        def each_p(p):
            o = Z.byUuid(p.cur.s) if p.cur and p.cur.s else None
            if not o:
                return
            live.add(p.id)
            let m = marks.get(p.id)
            if not m or m.obj != o:
                if m:
                    Z.helpers.remove(m.box)
                    m.tag.remove()
                box = new THREE.BoxHelper(o, new THREE.Color(p.color))
                box.material.depthTest = False
                box.material.transparent = True
                box.material.opacity = 0.95
                Z.helpers.add(box)
                tag = document.createElement("div")
                tag.className = "zr-peer"
                document.getElementById("zr-view").appendChild(tag)
                m = {"box": box, "tag": tag, "obj": o}
                marks.set(p.id, m)
            m.box.material.color.set(p.color)
            m.tag.style.background = p.color
            m.tag.textContent = (p.name or "Someone") + (" (vertices)" if p.cur.e else "")
        peers.forEach(each_p)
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
            b = new THREE.Box3().setFromObject(m.obj)
            if b.isEmpty():
                b.setFromCenterAndSize(m.obj.getWorldPosition(v3.clone()), new THREE.Vector3(0.5, 0.5, 0.5))
            v3.set((b.min.x + b.max.x) / 2, b.max.y, (b.min.z + b.max.z) / 2).project(camera)
            off = v3.z > 1 or v3.z < -1
            m.tag.style.display = "none" if off else ""
            m.tag.style.left = (v3.x + 1) / 2 * w + "px"
            m.tag.style.top = (1 - v3.y) / 2 * h + "px"
    def follow(cur):
        o = Z.byUuid(cur.s) if cur and cur.s else None
        if not o:
            return
        if state.mode == "edit":
            Z.setMode("object")
        Z.select([o])
        Z.frameObjects([o])
    # ---------- Comments, pinned to objects (or the whole scene) ----------
    def list_2():
        def map_c(c):
            o = Z.byUuid(c.obj) if c.obj else None
            return {"id": c.id, "where": o.name if o else "The scene", "items": c.items}
        return (state.comments or []).map(map_c)
    def add_2(text, me):
        state.comments = state.comments or []
        state.comments.push({"id": "c" + RC.uid(8), "obj": state.active.uuid if state.active else None, "items": [{"by": me.id, "name": me.name, "text": text, "at": Date.now()}]})
        Z.changed()
        return True
    def reply_2(id, text, me):
        def find_x(x):
            return x.id == id
        c = (state.comments or []).find(find_x)
        if c:
            c.items.push({"by": me.id, "name": me.name, "text": text, "at": Date.now()})
            Z.changed()
    def resolve_2(id):
        def keep_x(x):
            return x.id != id
        state.comments = (state.comments or []).filter(keep_x)
        Z.changed()
    def jump_2(id):
        def find_x_2(x):
            return x.id == id
        c = (state.comments or []).find(find_x_2)
        o = Z.byUuid(c.obj) if c and c.obj else None
        if o:
            Z.select([o])
            Z.frameObjects([o])
    comments = {"hint": "Comment on the selected object (or the scene)", "list": list_2, "add": add_2, "reply": reply_2, "resolve": resolve_2, "jump": jump_2}
    def mergeable_2():
        return False
    RC.init({"app": "zonerider", "appName": "Zonerider", "docName": "scene", "adapter": {"snapshot": snapshot, "apply": apply, "mergeable": mergeable_2, "begin": begin, "backup": backup, "hasBackup": hasBackup, "restore": restoreBackup, "cursor": cursor, "where": where, "drawCursors": drawCursors, "follow": follow, "comments": comments}})
    def share_2():
        return RC.toggle and RC.toggle()
    def button_2(o):
        return RC.shareButton(o)
    return {"frame": frame, "share": share_2, "button": button_2}
