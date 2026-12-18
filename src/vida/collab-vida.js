/* =====================================================================
   Radii Collab adapter for Vida! Every CLIP is its own synced unit (plus
   the video settings, the track list and the stacking order), so two
   people moving different clips never collide! Everyone sees the other
   playheads and which clip each person has picked. Media files travel
   on request, straight from whoever has them. A "view link" joins
   without being able to change anything!
   ===================================================================== */
(function () {
    'use strict';
    const V = window.Vida, APP = window.VidaApp;
    if (!window.RadiiCollab || !V || !APP) return;
    const RC = window.RadiiCollab;
    const $ = (id) => document.getElementById(id);
    const root = document.documentElement.style;
    root.setProperty('--rc-a', '#67e8f9');
    root.setProperty('--rc-b', '#22d3ee');
    root.setProperty('--rc-rim', '#a5f3fc');
    root.setProperty('--rc-glow', 'rgba(34, 211, 238, 0.45)');

    const clone = (o) => JSON.parse(JSON.stringify(o));
    const MAX_SHARE = 50 * 1024 * 1024;   // a media file bigger than this is not sent live

    /* ---------- What is synced ---------- */
    const usedAssets = () => { const s = new Set(); V.proj.clips.forEach((c) => { if (c.asset) s.add(c.asset); }); return s; };
    function snapshot() {
        const P = V.proj;
        const out = { meta: { name: P.name, w: P.w, h: P.h, fps: P.fps, bg: P.bg }, tracks: P.tracks, corder: P.clips.map((c) => c.id) };
        P.clips.forEach((c) => { out['c:' + c.id] = c; });
        usedAssets().forEach((id) => { const a = V.assets[id]; if (a) out['a:' + id] = { id: a.id, name: a.name, type: a.type, w: a.w, h: a.h, dur: a.dur, size: a.blob ? a.blob.size : 0 }; });
        return out;
    }
    function insertMissing(out, list, exists) {
        let added = false;
        (list || []).forEach((id, i) => {
            if (out.indexOf(id) !== -1 || !exists(id)) return;
            let at = 0;
            for (let k = i - 1; k >= 0; k--) { const p = out.indexOf(list[k]); if (p !== -1) { at = p + 1; break; } }
            out.splice(at, 0, id);
            added = true;
        });
        return added;
    }
    let lastRemote = null;   // the project as the room last had it (a viewer snaps back to this)
    let pointerDown = false;
    document.addEventListener('pointerdown', () => { pointerDown = true; }, true);
    document.addEventListener('pointerup', () => { pointerDown = false; }, true);
    document.addEventListener('pointercancel', () => { pointerDown = false; }, true);
    const selId = () => { const n = document.querySelector('#tracks .clip.sel'); return n ? n.dataset.id : null; };

    function apply(changed, full, lost) {
        lost = lost || {};
        const again = [];
        const P = V.proj;
        const meta = RC.unit('meta') || {};
        const tracks = RC.unit('tracks') || P.tracks;
        const exists = (id) => RC.unit('c:' + id) != null;
        const order = (RC.unit('corder') || []).filter(exists);
        const a = insertMissing(order, lost.corder, exists);
        const b = full ? false : insertMissing(order, P.clips.map((c) => c.id), exists);
        if (a || b) again.push('corder');
        // the clip you are dragging right now keeps YOUR version until you let go
        const busy = pointerDown && !RC.isViewer() ? selId() : null;
        const byId = {}; P.clips.forEach((c) => { byId[c.id] = c; });
        const clips = order.map((id) => {
            const k = 'c:' + id;
            if (busy === id && byId[id]) { if (k in changed) again.push(k); return byId[id]; }
            if (byId[id] && (k in changed || full)) return clone(RC.unit(k));
            return byId[id] || clone(RC.unit(k));
        });
        V.proj = Object.assign({}, P, { name: meta.name != null ? meta.name : P.name, w: meta.w || P.w, h: meta.h || P.h, fps: meta.fps || P.fps, bg: meta.bg || P.bg, tracks: clone(tracks), clips: clips });
        lastRemote = JSON.stringify(V.proj);
        const t = $('title'); if (t && document.activeElement !== t) t.value = V.proj.name;
        try { V.snap(); V.onChange('collab'); } catch (e) { console.error(e); }
        wantAssets();
        drawSoon();
        return again;
    }

    /* ---------- Media files: asked for, then sent by whoever has them ---------- */
    const asked = {};      // asset id -> when we last asked
    const gotFrom = {};    // asset id -> true once somebody sent it
    function wantAssets() {
        RC.unitKeys('a:').forEach((k) => {
            const id = k.slice(2);
            if (V.assets[id] || gotFrom[id]) return;
            if (!usedAssets().has(id)) return;
            if (Date.now() - (asked[id] || 0) < 12000) return;
            asked[id] = Date.now();
            RC.sendApp({ k: 'need', id: id });
        });
    }
    setInterval(() => { if (RC.isLive()) wantAssets(); }, 6000);
    const readData = (blob) => new Promise((ok, no) => { const r = new FileReader(); r.onload = () => ok(r.result); r.onerror = no; r.readAsDataURL(blob); });
    const replied = {};
    function onApp(m, from) {
        if (!m || typeof m !== 'object') return;
        if (m.k === 'need') {
            const a = V.assets[m.id];
            if (!a || !a.blob) return;
            delete replied[m.id];
            // everybody who has the file waits a random moment, and only the first one answers
            setTimeout(async () => {
                if (replied[m.id]) return;
                replied[m.id] = true;
                if (a.blob.size > MAX_SHARE) { RC.sendApp({ k: 'big', id: m.id, name: a.name, size: a.blob.size }); return; }
                try { RC.sendApp({ k: 'asset', id: a.id, name: a.name, type: a.type, w: a.w, h: a.h, dur: a.dur, data: await readData(a.blob) }); } catch (e) { /* could not read it */ }
            }, 80 + Math.random() * 700);
        } else if (m.k === 'asset') {
            replied[m.id] = true;
            if (V.assets[m.id] || typeof m.data !== 'string' || m.data.indexOf('data:') !== 0) return;
            try {
                const blob = V.fromData(m.data);
                const x = { id: String(m.id), name: String(m.name || 'media').slice(0, 120), type: m.type === 'video' || m.type === 'audio' ? m.type : 'image', blob: blob, url: URL.createObjectURL(blob), w: +m.w || 0, h: +m.h || 0, dur: +m.dur || 0 };
                V.assets[x.id] = x; gotFrom[x.id] = true;
                V.store.saveAsset(x);
                V.onChange('collab');
            } catch (e) { console.error(e); }
        } else if (m.k === 'big') {
            replied[m.id] = true;
            if (!asked['big' + m.id]) { asked['big' + m.id] = 1; RC.toast(String(m.name || 'A media file') + ' is too big to send live (' + Math.round(m.size / 1048576) + ' MB)! Ask for the file and import it here!'); }
        }
    }

    /* ---------- Starting, joining, backups ---------- */
    const BACKUP = 'vida_collab_backup';
    function backup() { try { localStorage.setItem(BACKUP, JSON.stringify(V.proj)); return true; } catch (e) { return false; } }
    function hasBackup() { try { return !!localStorage.getItem(BACKUP); } catch (e) { return false; } }
    function restore() {
        try {
            const p = JSON.parse(localStorage.getItem(BACKUP) || 'null');
            if (!p || !Array.isArray(p.clips)) return;
            V.proj = p; V.hist = []; V.histI = -1; V.snap(); V.onChange('collab'); $('title').value = p.name;
            localStorage.removeItem(BACKUP);
        } catch (e) { /* nothing to restore */ }
    }
    function begin(mode) {
        if (mode === 'guest') { V.proj = V.newProject(); V.proj.tracks = []; V.proj.clips = []; V.hist = []; V.histI = -1; try { V.snap(); V.onChange('collab'); } catch (e) { /* ignore */ } }
        drawSoon();
    }

    /* ---------- View only ---------- */
    const style = document.createElement('style');
    style.textContent = [
        '.rc-viewer #left,.rc-viewer #right{pointer-events:none;opacity:.62}',
        '.rc-viewer #undo,.rc-viewer #redo,.rc-viewer #settings,.rc-viewer #open,.rc-viewer #hub,.rc-viewer #split,.rc-viewer #dup,.rc-viewer #copy,.rc-viewer #cut,.rc-viewer #paste,.rc-viewer #del,.rc-viewer #addtrack,.rc-viewer #autokey{pointer-events:none;opacity:.4}',
        '.rc-viewer #title{pointer-events:none}',
        '#rc-vbadge{white-space:nowrap;flex:none;display:none;align-items:center;gap:6px;padding:4px 10px;border-radius:999px;font-size:12px;font-weight:700;color:#06222a;background:linear-gradient(180deg,#a5f3fc,#22d3ee);margin-left:6px}',
        '.rc-viewer #rc-vbadge{display:inline-flex}',
        '#tlinner .rc-vlayer{position:absolute;left:0;top:0;bottom:0;right:0;pointer-events:none;z-index:40}',
        '.rc-vph{position:absolute;top:0;bottom:0;width:0;transition:left .12s linear}',
        '.rc-vph::before{content:"";position:absolute;left:-1px;top:0;bottom:0;width:2px;background:currentColor;opacity:.85}',
        '.rc-vph .rc-flag{position:absolute;left:3px;top:2px;white-space:nowrap}',
        '#tracks .clip.rc-rsel{outline:2px solid var(--rcc,#ff8a1f);outline-offset:1px}'
    ].join('\n');
    document.head.appendChild(style);
    const badge = document.createElement('span'); badge.id = 'rc-vbadge'; badge.textContent = 'View only';
    let reverting = false;
    function setViewer(on) {
        const t = $('title'); if (t) t.readOnly = !!on;
        if (on) lastRemote = JSON.stringify(V.proj);
    }
    // the clips are picked, not changed: a viewer can still look at everything and scrub the timeline
    const tracksEl = $('tracks');
    tracksEl.addEventListener('pointerdown', (e) => {
        if (!RC.isViewer()) return;
        const c = e.target.closest && e.target.closest('.clip');
        if (!c) return;
        e.stopPropagation(); e.preventDefault();
        APP.select(c.dataset.id);
    }, true);
    $('stagewrap').addEventListener('pointerdown', (e) => { if (RC.isViewer()) { e.stopPropagation(); e.preventDefault(); } }, true);
    document.addEventListener('keydown', (e) => {
        if (!RC.isViewer() || /^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName)) return;
        const mod = e.ctrlKey || e.metaKey, k = e.key.toLowerCase();
        if (k === 'delete' || k === 'backspace' || (mod && 'zyxvdc'.indexOf(k) >= 0) || k === 's') { e.stopPropagation(); e.preventDefault(); }
    }, true);
    // whatever still slips through is undone at once, so a viewer's copy always matches the room
    const origAutosave = V.autosave;
    let viewToast = 0;
    V.autosave = function () {
        if (RC.isViewer() && lastRemote && !reverting && JSON.stringify(V.proj) !== lastRemote) {
            reverting = true;
            try { V.proj = JSON.parse(lastRemote); V.onChange('collab'); } catch (e) { /* ignore */ }
            reverting = false;
            if (Date.now() - viewToast > 3000) { viewToast = Date.now(); RC.toast('You are only viewing this video, so it cannot be changed!'); }
            return;
        }
        const r = origAutosave.apply(this, arguments);
        if (!reverting) { RC.changed(); RC.cursorMoved(); }
        return r;
    };

    /* ---------- Presence: playheads and picked clips ---------- */
    const fmt = (t) => { t = Math.max(0, t || 0); const m = Math.floor(t / 60), s = Math.floor(t % 60); return m + ':' + String(s).padStart(2, '0'); };
    const clipName = (id) => { const c = V.proj.clips.find((x) => x.id === id); return c ? (c.type === 'text' ? String((c.text && c.text.text) || 'Text').split('\n')[0].slice(0, 24) : (c.name || c.type)) : ''; };
    function cursor() { return { sel: selId(), t: Math.round(APP.T * 20) / 20 }; }
    function where(cur) {
        if (!cur) return '';
        const n = cur.sel ? clipName(cur.sel) : '';
        return (n ? 'On "' + n + '"' : 'Watching') + ' at ' + fmt(cur.t);
    }
    function follow(cur) {
        if (!cur) return;
        if (cur.sel && V.clipOf(cur.sel)) APP.select(cur.sel);
        if (typeof cur.t === 'number') APP.seek(cur.t);
    }
    let layer = null, peersNow = [], drawQ = false;
    function drawSoon() { if (drawQ) return; drawQ = true; requestAnimationFrame(() => { drawQ = false; drawCursors(peersNow); }); }
    function drawCursors(peers) {
        peersNow = peers;
        const inner = $('tlinner');
        if (!inner) return;
        if (!layer || layer.parentNode !== inner) { layer = document.createElement('div'); layer.className = 'rc-vlayer'; inner.appendChild(layer); }
        const pps = parseFloat(inner.style.getPropertyValue('--sec')) || 80;
        const items = [];
        peers.forEach((pr) => {
            const c = pr.cur;
            if (!c || typeof c.t !== 'number') return;
            items.push({ key: pr.id, cls: 'rc-vph', style: 'left:' + (c.t * pps) + 'px;color:' + pr.color, html: '<span class="rc-flag" style="background:' + pr.color + '">' + RC.esc(pr.name) + '</span>' });
        });
        RC.keyed(layer, items);
        document.querySelectorAll('#tracks .clip.rc-rsel').forEach((n) => { n.classList.remove('rc-rsel'); n.style.removeProperty('--rcc'); });
        peers.forEach((pr) => {
            const c = pr.cur;
            if (!c || !c.sel) return;
            const n = document.querySelector('#tracks .clip[data-id="' + String(c.sel).replace(/[^\w-]/g, '') + '"]');
            if (n) { n.classList.add('rc-rsel'); n.style.setProperty('--rcc', pr.color); }
        });
    }
    // the timeline is rebuilt after every change, so the colored outlines are put back
    new MutationObserver(() => { if (peersNow.length) drawSoon(); }).observe(tracksEl, { childList: true });
    let lastCur = '';
    setInterval(() => { if (!RC.isLive()) return; const s = JSON.stringify(cursor()); if (s !== lastCur) { lastCur = s; RC.cursorMoved(); } }, 300);

    RC.init({
        app: 'vida',
        appName: 'Vida',
        docName: 'video',
        adapter: { snapshot: snapshot, apply: apply, mergeable: (k) => k === 'corder', begin: begin, backup: backup, hasBackup: hasBackup, restore: restore, cursor: cursor, where: where, follow: follow, drawCursors: drawCursors, setViewer: setViewer, onApp: onApp }
    });

    // a Share button in the header, right before Break
    const top = $('top'), brk = $('break');
    const share = RC.shareButton({ cls: 'rc-pad btn', label: 'Share' });
    if (top) { top.insertBefore(share, brk || $('settings')); top.insertBefore(badge, share); }
})();
