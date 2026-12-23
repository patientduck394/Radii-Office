/* My Cheatsheet (Uncopyright /c): your favorite Keydown styles, kept in one notebook for every Radii app.
   The notebook lives in the storage of radii-office.com. Apps on their own address (Phosphor, Flowbin Cloud...) reach it
   through the small hidden page lib/sheet.html, which runs this same file. Nothing is sent to a server. */
(function (root) {
    'use strict';
    const KEY = 'radii_lib_cheatsheet', HOME = 'https://radii-office.com', MAX = 500;
    const APPS = /^https:\/\/(www\.|phosphor\.|flowbin\.|onehub\.|tiv\.|pally\.)?radii-office\.com$/;
    const cut = (s, n) => String(s == null ? '' : s).slice(0, n);
    const read = () => { try { const v = JSON.parse(localStorage.getItem(KEY) || '[]'); return Array.isArray(v) ? v : []; } catch (e) { return []; } };
    const write = (l) => { localStorage.setItem(KEY, JSON.stringify(l)); return l; };
    // one change to the notebook, always applied to the newest copy of it
    function apply(op) {
        let list = read(); const o = op || {};
        if (o.do === 'add') {
            const code = cut(o.item && o.item.code, 2000).trim(); if (!code) return list;
            if (!list.some((x) => x.code === code)) { list.unshift({ id: Date.now().toString(36) + Math.random().toString(36).slice(2, 6), code, name: cut(o.item.name, 80), note: cut(o.item.note, 300), added: Date.now() }); list = write(list.slice(0, MAX)); }
        } else if (o.do === 'remove') list = write(list.filter((x) => x.id !== o.id && x.code !== o.id));
        else if (o.do === 'update') { list.forEach((x) => { if (x.id === o.id) { if (o.name != null) x.name = cut(o.name, 80); if (o.note != null) x.note = cut(o.note, 300); } }); write(list); }
        return list;
    }

    // ---------- the hidden page's side ----------
    if (root.__LIBSHEET_HOME) {
        let parent = '';
        addEventListener('message', (e) => {
            const d = e.data; if (!APPS.test(e.origin) || e.source !== root.parent || !d || d.libsheet !== 1) return; parent = e.origin;
            let list = null, error = ''; try { list = apply(d.op); } catch (x) { error = 'Could not save: the storage is full or switched off!'; }
            e.source.postMessage({ libsheet: 1, id: d.id, list, error }, e.origin);
        });
        addEventListener('storage', (e) => { if (e.key === KEY && parent) root.parent.postMessage({ libsheet: 1, changed: read() }, parent); });
        if (root.parent !== root) root.parent.postMessage({ libsheet: 1, ready: true }, '*');
        return;
    }

    // ---------- the app's side ----------
    const remote = location.origin !== HOME && APPS.test(location.origin);
    const subs = new Set(); const tell = (l) => subs.forEach((f) => { try { f(l); } catch (e) { /* a closed view */ } });
    let frame = null, ready = null, seq = 0; const waiting = new Map();
    function connect() {
        if (ready) return ready;
        ready = new Promise((ok, no) => {
            frame = document.createElement('iframe'); frame.src = HOME + '/lib/sheet'; frame.title = 'My Cheatsheet storage'; frame.setAttribute('aria-hidden', 'true'); frame.tabIndex = -1; frame.style.cssText = 'position:absolute;width:0;height:0;border:0;visibility:hidden';
            const timer = setTimeout(() => { frame.remove(); ready = null; no(new Error('I could not reach your notebook just now. Check your connection and try again!')); }, 8000);
            addEventListener('message', (e) => {
                const d = e.data; if (e.origin !== HOME || e.source !== frame.contentWindow || !d || d.libsheet !== 1) return;
                if (d.ready) { clearTimeout(timer); ok(); } else if (d.changed) tell(d.changed);
                else if (waiting.has(d.id)) { const w = waiting.get(d.id); waiting.delete(d.id); if (d.error) w.no(new Error(d.error)); else w.ok(d.list); }
            });
            document.body.appendChild(frame);
        });
        return ready;
    }
    async function run(op) {
        if (!remote) { const l = apply(op); if (op && op.do) tell(l); return l; }
        await connect(); const id = ++seq;
        const l = await new Promise((ok, no) => { waiting.set(id, { ok, no }); frame.contentWindow.postMessage({ libsheet: 1, id, op }, HOME); setTimeout(() => { if (waiting.delete(id)) no(new Error('Your notebook did not answer. Try again!')); }, 8000); });
        if (op && op.do) tell(l); return l;
    }
    if (!remote) addEventListener('storage', (e) => { if (e.key === KEY) tell(read()); });
    root.LibSheet = { list: () => run(null), add: (item) => run({ do: 'add', item }), remove: (id) => run({ do: 'remove', id }), update: (id, patch) => run(Object.assign({ do: 'update', id }, patch)), watch: (f) => { subs.add(f); return () => subs.delete(f); } };
})(typeof window !== 'undefined' ? window : globalThis);
