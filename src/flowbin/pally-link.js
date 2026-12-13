/* Flowbin + Pally (Unlicense / CC0): a "Design" page is a live Pally document inside a Flowbin page. Everyone who opens the page works in the same design
   at the same time (Pally's own live room does the syncing, with cursors and names), and the page remembers the link, so the design is always there.
   People who may edit the workspace get the edit link, everyone else (viewers and commenters) gets the view link. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; if (!FB || !FB.ui) return;
    const UI = FB.ui, h = UI.h, ico = UI.ico, C = () => FB.cloud;
    const PALLY = (root.location && /^(localhost|127\.0\.0\.1)$/.test(root.location.hostname)) ? 'http://localhost:8787' : 'https://pally.radii-office.com';
    UI.PALLY = PALLY;
    const SIZES = [['Presentation', 1920, 1080, 'sl'], ['Whiteboard (endless)', 20000, 20000, 'wb'], ['Social post', 1080, 1080], ['Poster', 1080, 1350], ['A4 document', 1240, 1754], ['Blank 1280 x 720', 1280, 720]];
    const rid = () => Math.random().toString(36).slice(2, 10);
    const docFor = (name, w, h, kind) => {
        const pg = { id: 'pg' + rid(), w, h, bg: kind === 'wb' ? { t: 'solid', c: '#1d1d22' } : { t: 'solid', c: '#ffffff' }, els: [] };
        if (kind === 'wb') pg.wb = true; if (kind === 'sl') pg.sl = true;
        return { name, cur: 0, pages: [pg] };
    };
    // a pasted link (https://pally.radii-office.com/app.html#/d/ID.KEY  or  #/v/ID.KEY) -> { id, edit, view }
    UI.parsePallyLink = (t) => { const m = /#\/([dv])\/([a-f0-9]{16})\.([a-f0-9]{32})/.exec(String(t || '')); if (!m) return null; return m[1] === 'd' ? { id: m[2], edit: m[3], view: null } : { id: m[2], edit: null, view: m[3] }; };
    const canEdit = () => !C() || C().mode !== 'cloud' || C().role === 'owner' || C().role === 'editor';
    const urlOf = (d, embed, edit) => PALLY + '/app.html' + (embed ? '?embed=1&name=' + encodeURIComponent(((C() && C().user && C().user.display) || 'Guest')) : '') + '#/' + (edit && d.edit ? 'd/' + d.id + '.' + d.edit : 'v/' + d.id + '.' + (d.view || d.edit));
    const copy = (t) => { try { navigator.clipboard.writeText(t); UI.toast('Copied.'); } catch (e) { UI.toast('Could not copy.', { bad: true }); } };

    // asks what kind of design, makes it in Pally (or reads a pasted link) and makes the page
    UI.newDesign = function (parent, go) {
        let size = 0; const sel = h('select', { class: 'sel', 'aria-label': 'Design size' }, SIZES.map((s, i) => h('option', { value: i, text: s[0] + (s[3] === 'wb' ? '' : '  (' + s[1] + ' x ' + s[2] + ')') })));
        const name = h('input', { class: 'inp', placeholder: 'Design name', value: 'Untitled design', 'aria-label': 'Design name', maxlength: 60 });
        const link = h('input', { class: 'inp', placeholder: 'Or paste a Pally link to a design that already exists', 'aria-label': 'Pally link' });
        const busy = h('p', { class: 'muted sm', text: '' });
        UI.modal('New Pally design', h('div', { class: 'form' }, h('p', { class: 'mtext', text: 'A live Pally design inside this page. Everyone in the workspace can open it and work on it together.' }), name, sel, link, busy), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Create', onclick: async (e) => {
            const btn = e.currentTarget; btn.disabled = true; busy.textContent = 'Making it...';
            try {
                let d = UI.parsePallyLink(link.value);
                if (!d && link.value.trim()) throw new Error('That does not look like a Pally link.');
                if (!d) { const s = SIZES[+sel.value]; const r = await fetch(PALLY + '/api/new', { method: 'POST', headers: { 'content-type': 'application/json', 'x-requested-with': 'pally' }, body: JSON.stringify({ doc: docFor(name.value.trim() || 'Untitled design', s[1], s[2], s[3]), IMG: {} }) }); const j = await r.json().catch(() => ({})); if (!r.ok || !j.id) throw new Error(j.error || 'Pally could not start the design.'); d = { id: j.id, edit: j.edit, view: j.view }; }
                const p = FB.createPage({ parent, title: name.value.trim() || 'Untitled design', icon: 'palette', type: 'design', design: d });
                close(); go && go('#/p/' + p.id);
            } catch (x) { busy.textContent = x.message || String(x); btn.disabled = false; }
        } })] });
    };

    // the page itself: a toolbar and the live design
    UI.designPage = function (p) {
        const d = p.design; const wrap = h('section', { class: 'dz' });
        if (!d || !d.id) { wrap.append(h('p', { class: 'muted pad', text: 'This design page has no Pally design yet.' })); return wrap; }
        const edit = canEdit() && !!d.edit;
        const frame = h('iframe', { class: 'dzf', title: p.title + ' (live Pally design)', src: urlOf(d, true, edit), allow: 'clipboard-read; clipboard-write; fullscreen', sandbox: 'allow-scripts allow-same-origin allow-forms allow-popups allow-popups-to-escape-sandbox allow-downloads allow-modals', referrerpolicy: 'no-referrer-when-downgrade' });
        const bar = h('div', { class: 'dzbar' }, ico('palette'), h('b', { text: 'Live Pally design' }), h('span', { class: 'tagc ' + (edit ? 'c-green' : 'c-gray'), text: edit ? 'You can edit' : 'View only' }), h('span', { class: 'grow' }),
            h('a', { class: 'btn sm', href: urlOf(d, false, edit), target: '_blank', rel: 'noopener' }, ico('globe'), 'Open in Pally'),
            h('button', { class: 'btn sm', onclick: () => copy(urlOf(d, false, false)) }, ico('link'), 'Copy view link'),
            edit ? h('button', { class: 'btn sm', onclick: () => copy(urlOf(d, false, true)) }, ico('link'), 'Copy edit link') : null);
        wrap.append(bar, frame, h('p', { class: 'muted sm', text: 'Changes are saved by Pally as you work, and everyone with this page open sees them live.' }));
        return wrap;
    };
})(typeof window !== 'undefined' ? window : globalThis);
