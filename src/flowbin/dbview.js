/* Flowbin database views (Unlicense / CC0): table, board, list and calendar over the same rows, with filters, sorting and a row page. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const TYPE_ICON = { formula: 'zap', title: 'type', text: 'align-left', number: 'hash', select: 'circle-dot', multi: 'tags', status: 'circle-dot', date: 'calendar', checkbox: 'check-square', url: 'link', email: 'mail' };
    const OPS = {
        text: [['contains', 'contains'], ['not_contains', 'does not contain'], ['is', 'is'], ['empty', 'is empty'], ['not_empty', 'is not empty']],
        number: [['is', '='], ['gt', '>'], ['lt', '<'], ['gte', '>='], ['lte', '<='], ['empty', 'is empty'], ['not_empty', 'is not empty']],
        select: [['is', 'is'], ['is_not', 'is not'], ['empty', 'is empty'], ['not_empty', 'is not empty']],
        date: [['on', 'is'], ['before', 'is before'], ['after', 'is after'], ['empty', 'is empty'], ['not_empty', 'is not empty']],
        checkbox: [['checked', 'is checked'], ['unchecked', 'is not checked']]
    };
    const opsFor = (t) => (t === 'select' || t === 'status' || t === 'multi' ? OPS.select : OPS[t] || OPS.text);
    const NOVAL = new Set(['empty', 'not_empty', 'checked', 'unchecked']);
    const optColor = (prop, name) => { const o = (prop.options || []).find((x) => x.name === name); return o ? o.color : 'gray'; };
    const chip = (prop, name, onx) => h('span', { class: 'tagc c-' + optColor(prop, name) }, name, onx ? h('button', { class: 'tx', title: 'Remove', 'aria-label': 'Remove ' + name, onclick: (e) => { e.stopPropagation(); onx(); } }, '×') : null);

    // ---------- one editable cell ----------
    function cell(db, prop, row, o) {
        o = o || {}; const v = row.cells[prop.id];
        if (prop.type === 'formula') { const r = FB.formula.evaluate(db, prop, row); return h('span', { class: 'cfx' + (r.error ? ' err' : ''), title: r.error || prop.expr, text: r.error ? 'Error' : (typeof r.value === 'boolean' ? (r.value ? 'Yes' : 'No') : String(r.value == null ? '' : r.value)) }); } const set = (val) => { FB.updateRow(db.id, row.id, { [prop.id]: val }); };
        const commit = (inp) => { const val = inp.value; if (prop.type === 'number') { const n = val === '' ? null : Number(val); if (n !== v) set(n); } else if (val !== (v || '')) set(val); };
        switch (prop.type) {
            case 'title': case 'text': case 'url': case 'email': {
                const i = h('input', { class: 'cin' + (prop.type === 'title' ? ' ctitle' : ''), value: v || '', placeholder: prop.type === 'title' ? 'Untitled' : '', 'aria-label': prop.name, type: prop.type === 'email' ? 'email' : 'text' });
                i.addEventListener('change', () => commit(i)); i.addEventListener('keydown', (e) => { if (e.key === 'Enter') i.blur(); }); return i;
            }
            case 'number': { const i = h('input', { class: 'cin num', type: 'number', value: v == null ? '' : v, 'aria-label': prop.name }); i.addEventListener('change', () => commit(i)); return i; }
            case 'date': { const i = h('input', { class: 'cin', type: 'date', value: v || '', 'aria-label': prop.name }); i.addEventListener('change', () => set(i.value)); return i; }
            case 'checkbox': { const i = h('input', { type: 'checkbox', class: 'ccheck', 'aria-label': prop.name }); i.checked = !!v; i.addEventListener('change', () => set(i.checked)); return i; }
            case 'select': case 'status': {
                const b = h('button', { class: 'cpick', 'aria-label': prop.name, onclick: () => pickOne(b, db, prop, v, set) }, v ? chip(prop, v) : h('span', { class: 'cph', text: o.compact ? '' : 'Empty' }));
                return b;
            }
            case 'multi': {
                const b = h('button', { class: 'cpick', 'aria-label': prop.name, onclick: () => pickMany(b, db, prop, v || [], set) }, (v || []).length ? (v || []).map((x) => chip(prop, x)) : h('span', { class: 'cph', text: o.compact ? '' : 'Empty' }));
                return b;
            }
        }
        return h('span', { text: String(v == null ? '' : v) });
    }
    function newOption(db, prop, after) {
        UI.ask('New option', 'Option name', '', 'Add').then((name) => { if (!name || !name.trim()) return; if (!prop.options.some((o) => o.name.toLowerCase() === name.trim().toLowerCase())) { prop.options.push({ name: name.trim(), color: FB.COLORS[(prop.options.length + 1) % FB.COLORS.length] }); FB.changed('db-edit', db.id); } after(name.trim()); });
    }
    function pickOne(anchor, db, prop, cur, set) {
        if (prop.name === 'Assignee' && FB.cloud && FB.cloud.mode === 'cloud') { for (const p of FB.cloud.members.people) if (!prop.options.some((o) => o.name === p.username)) prop.options.push({ name: p.username, color: 'green' }); for (const a of FB.cloud.members.agents) if (!prop.options.some((o) => o.name === a.slug)) prop.options.push({ name: a.slug, color: 'gray' }); }
        UI.menu(anchor, prop.options.map((o) => ({ label: o.name, checked: o.name === cur, onclick: () => set(o.name) })).concat([{ sep: true }, { label: 'New option...', icon: 'plus', onclick: () => newOption(db, prop, set) }]).concat(cur ? [{ label: 'Clear', icon: 'x', onclick: () => set('') }] : []));
    }
    function pickMany(anchor, db, prop, cur, set) {
        UI.menu(anchor, prop.options.map((o) => ({ label: o.name, checked: cur.includes(o.name), onclick: () => set(cur.includes(o.name) ? cur.filter((x) => x !== o.name) : cur.concat(o.name)) })).concat([{ sep: true }, { label: 'New option...', icon: 'plus', onclick: () => newOption(db, prop, (n) => set(cur.concat(n))) }]));
    }

    // ---------- a row's own page ----------
    function peek(db, rowId) {
        const row = db.rows.find((r) => r.id === rowId); if (!row) return;
        const props = h('div', { class: 'peekprops' });
        const title = h('input', { class: 'peektitle', value: row.cells.title || '', placeholder: 'Untitled', 'aria-label': 'Title' });
        title.addEventListener('change', () => FB.updateRow(db.id, row.id, { title: title.value }, true) && FB.changed('db-rows', db.id));
        for (const p of db.props) if (p.type !== 'title') props.append(h('div', { class: 'peekrow' }, h('label', {}, ico(TYPE_ICON[p.type] || 'dot'), p.name), h('div', { class: 'peekval' }, cell(db, p, row))));
        const ta = h('textarea', { class: 'peekbody', placeholder: 'Write notes for this row (Keydown works here)...', 'aria-label': 'Notes', rows: 10 }); ta.value = row.body || '';
        ta.addEventListener('input', () => { row.body = ta.value; row.updated = Date.now(); FB.changed('quiet'); });
        UI.modal(db.title, [title, props, ta], { wide: true, footer: (close) => [h('button', { class: 'btn danger', onclick: async () => { if (await UI.confirm('Delete this row?', 'It will be removed from ' + db.title + '.', 'Delete', true)) { FB.deleteRows(db.id, [row.id]); close(); } } }, ico('trash'), 'Delete'), h('button', { class: 'btn pri', text: 'Done', onclick: close })] });
    }

    // ---------- filter + sort editor ----------
    function ruleEditor(db, view, anchor, kind) {
        const list = view[kind] = view[kind] || [];
        const box = h('div', { class: 'rules' });
        const draw = () => {
            box.textContent = '';
            list.forEach((r, i) => {
                const p = FB.propBy(db, r.prop) || db.props[0];
                const sel = h('select', { class: 'sel', 'aria-label': 'Property', onchange: (e) => { r.prop = e.target.value; if (kind === 'filters') { r.op = opsFor(FB.propBy(db, r.prop).type)[0][0]; r.value = ''; } save(); draw(); } }, db.props.map((x) => h('option', { value: x.name, selected: x.name === p.name, text: x.name })));
                const row = h('div', { class: 'rule' }, sel);
                if (kind === 'filters') {
                    row.append(h('select', { class: 'sel', 'aria-label': 'Condition', onchange: (e) => { r.op = e.target.value; save(); draw(); } }, opsFor(p.type).map(([k, t]) => h('option', { value: k, selected: k === r.op, text: t }))));
                    if (!NOVAL.has(r.op)) {
                        if (p.type === 'select' || p.type === 'status' || p.type === 'multi') row.append(h('select', { class: 'sel', 'aria-label': 'Value', onchange: (e) => { r.value = e.target.value; save(); } }, [h('option', { value: '', text: '...' })].concat(p.options.map((o) => h('option', { value: o.name, selected: o.name === r.value, text: o.name })))));
                        else row.append(h('input', { class: 'inp sm', type: p.type === 'date' ? 'date' : 'text', value: r.value == null ? '' : r.value, placeholder: 'value', 'aria-label': 'Value', onchange: (e) => { r.value = e.target.value; save(); } }));
                    }
                } else row.append(h('select', { class: 'sel', 'aria-label': 'Direction', onchange: (e) => { r.dir = e.target.value; save(); } }, [['asc', 'Ascending'], ['desc', 'Descending']].map(([k, t]) => h('option', { value: k, selected: (r.dir || 'asc') === k, text: t }))));
                row.append(h('button', { class: 'ibtn', title: 'Remove', 'aria-label': 'Remove rule', onclick: () => { list.splice(i, 1); save(); draw(); } }, ico('x')));
                box.append(row);
            });
            if (!list.length) box.append(h('p', { class: 'muted sm', text: kind === 'filters' ? 'No filters yet: show only rows that match.' : 'No sorting yet.' }));
            box.append(h('button', { class: 'btn sm', onclick: () => { list.push(kind === 'filters' ? { prop: db.props[0].name, op: 'contains', value: '' } : { prop: db.props[0].name, dir: 'asc' }); save(); draw(); } }, ico('plus'), kind === 'filters' ? 'Add filter' : 'Add sort'));
        };
        const save = () => { FB.changed('db-edit', db.id); };
        draw();
        const m = h('div', { class: 'menu wide' }, box); document.body.append(m); UI.place(m, anchor);
        setTimeout(() => document.addEventListener('pointerdown', function off(e) { if (!m.contains(e.target) && !(e.target.closest && e.target.closest('.modal, .menu'))) { m.remove(); document.removeEventListener('pointerdown', off, true); } }, true), 0);
    }

    // ---------- the four views ----------
    const visibleProps = (db, view) => db.props.filter((p) => p.type !== 'title' && !(view.hidden || []).includes(p.id));

    const SUMS = [['', 'None'], ['count', 'Count all'], ['filled', 'Count filled'], ['empty', 'Count empty'], ['sum', 'Sum'], ['avg', 'Average'], ['min', 'Min'], ['max', 'Max'], ['percent', 'Percent filled'], ['done', 'Percent checked']];
    function summaryOf(db, p, rows, kind) {
        if (!kind) return ''; const vals = rows.map((r) => FB.cellVal(db, p, r)); const filled = vals.filter((v) => v !== '' && v != null && !(Array.isArray(v) && !v.length) && v !== false);
        const nums = vals.map((v) => (v === '' || v == null ? NaN : Number(v))).filter((n) => !isNaN(n)); const f = (n) => (isFinite(n) ? String(Math.round(n * 100) / 100) : '');
        switch (kind) { case 'count': return String(rows.length); case 'filled': return String(filled.length); case 'empty': return String(rows.length - filled.length); case 'sum': return f(nums.reduce((s, x) => s + x, 0)); case 'avg': return nums.length ? f(nums.reduce((s, x) => s + x, 0) / nums.length) : ''; case 'min': return nums.length ? f(Math.min(...nums)) : ''; case 'max': return nums.length ? f(Math.max(...nums)) : ''; case 'percent': return rows.length ? Math.round(filled.length / rows.length * 100) + '%' : ''; case 'done': return rows.length ? Math.round(vals.filter(Boolean).length / rows.length * 100) + '%' : ''; }
        return '';
    }
    function tableView(db, view, rows, embedded, ctx) {
        const props = visibleProps(db, view); const sel = ctx.sel; view.summaries = view.summaries || {};
        const allOn = rows.length && rows.every((r) => sel.has(r.id));
        const head = h('tr', {}, h('th', { class: 'thsel' }, h('input', { type: 'checkbox', class: 'ccheck', 'aria-label': 'Select all rows', checked: allOn ? true : null, onchange: (e) => { if (e.target.checked) rows.forEach((r) => sel.add(r.id)); else sel.clear(); ctx.redraw(); } })), h('th', { class: 'th0' }, h('span', { class: 'thn' }, ico('type'), db.props[0].name)), props.map((p) => h('th', {}, h('button', { class: 'thn', onclick: (e) => propMenu(e.currentTarget, db, view, p) }, ico(TYPE_ICON[p.type] || 'dot'), p.name))), h('th', { class: 'thadd' }, h('button', { class: 'ibtn', title: 'Add a property', 'aria-label': 'Add a property', onclick: () => addPropDialog(db) }, ico('plus'))));
        const body = rows.map((r) => h('tr', { 'data-row': r.id, class: sel.has(r.id) ? 'sel' : '' }, h('td', { class: 'tdsel' }, h('input', { type: 'checkbox', class: 'ccheck', 'aria-label': 'Select row', checked: sel.has(r.id) ? true : null, onchange: (e) => { if (e.target.checked) sel.add(r.id); else sel.delete(r.id); ctx.redraw(); } })), h('td', { class: 'td0' }, h('div', { class: 'tdt' }, cell(db, db.props[0], r), h('button', { class: 'open', title: 'Open', onclick: () => peek(db, r.id) }, ico('maximize-2')))), props.map((p) => h('td', {}, cell(db, p, r))), h('td', { class: 'tdx' }, h('button', { class: 'ibtn', title: 'Delete row', 'aria-label': 'Delete row', onclick: () => FB.deleteRows(db.id, [r.id]) }, ico('trash')))));
        const hasSum = props.some((p) => view.summaries[p.id]);
        const sums = h('tr', { class: 'tsum' + (hasSum ? '' : ' none') }, h('td', {}), h('td', { class: 'td0' }, h('button', { class: 'sumb', onclick: (e) => sumMenu(e.currentTarget, db, view, db.props[0]) }, view.summaries.title ? summaryOf(db, db.props[0], rows, view.summaries.title) + ' ' + (SUMS.find((x) => x[0] === view.summaries.title) || [0, ''])[1].toLowerCase() : 'Calculate')), props.map((p) => h('td', {}, h('button', { class: 'sumb', onclick: (e) => sumMenu(e.currentTarget, db, view, p) }, view.summaries[p.id] ? summaryOf(db, p, rows, view.summaries[p.id]) : 'Calculate'))), h('td', {}));
        const foot = h('tr', { class: 'tfoot' }, h('td', { colspan: props.length + 3 }, h('button', { class: 'addrow', onclick: () => addRow(db, view) }, ico('plus'), 'New'), h('span', { class: 'cnt', text: rows.length + (rows.length === 1 ? ' row' : ' rows') })));
        return h('div', { class: 'tablewrap' }, h('table', { class: 'dbt' }, h('thead', {}, head), h('tbody', {}, body, sums, foot)));
    }
    function sumMenu(anchor, db, view, p) { UI.menu(anchor, SUMS.map(([k, n]) => ({ label: n, checked: (view.summaries[p.id] || '') === k, onclick: () => { if (k) view.summaries[p.id] = k; else delete view.summaries[p.id]; FB.changed('db-edit', db.id); } }))); }
    // the bar that appears when rows are ticked
    function bulkBar(db, view, sel, redraw) {
        if (!sel.size) return null; const ids = [...sel];
        const setBtn = h('button', { class: 'btn sm', onclick: (e) => { const cand = db.props.filter((p) => p.type !== 'title' && p.type !== 'formula'); UI.menu(e.currentTarget, cand.map((p) => ({ label: 'Set ' + p.name + '...', icon: TYPE_ICON[p.type] || 'dot', onclick: async () => {
            let val; if (p.type === 'select' || p.type === 'status') { await new Promise((res) => UI.menu(e.currentTarget, p.options.map((o) => ({ label: o.name, onclick: () => { val = o.name; res(); } })).concat([{ label: 'Clear', onclick: () => { val = ''; res(); } }]))); } else if (p.type === 'checkbox') { val = await UI.confirm('Set ' + p.name, 'Tick or untick this box on ' + ids.length + ' rows?', 'Tick them'); } else if (p.type === 'multi') { val = await UI.ask('Set ' + p.name, 'Values, separated by commas', ''); if (val == null) return; } else { val = await UI.ask('Set ' + p.name, p.type === 'date' ? 'A date like 2026-12-25, tomorrow or +3d' : 'Value', ''); if (val == null) return; }
            if (val === undefined) return; ids.forEach((id) => FB.updateRow(db.id, id, { [p.name]: val }, true)); FB.changed('db-rows', db.id); UI.toast('Updated ' + ids.length + ' rows.'); } }))); } }, ico('pencil'), 'Set a value');
        return h('div', { class: 'bulk' }, h('b', { text: ids.length + ' selected' }), setBtn, h('button', { class: 'btn sm', onclick: () => { const r = FB.ws(); const out = ids.map((id) => { const row = db.rows.find((x) => x.id === id); return row ? FB.rowToObject(db, row) : null; }).filter(Boolean); UI.saveToDisk(db.title.replace(/[^\w .-]+/g, '') + '-selection.json', JSON.stringify(out, null, 2), 'application/json'); } }, ico('download'), 'Export'), h('button', { class: 'btn sm danger', onclick: async () => { if (await UI.confirm('Delete ' + ids.length + ' rows?', 'They will be removed from ' + db.title + '.', 'Delete', true)) { FB.deleteRows(db.id, ids); sel.clear(); redraw(); } } }, ico('trash'), 'Delete'), h('button', { class: 'btn sm', onclick: () => { sel.clear(); redraw(); } }, 'Clear'));
    }
    function addRow(db, view, preset) {
        const cells = Object.assign({}, preset || {});
        for (const f of view.filters || []) { if (f.op === 'is' && f.value && !(f.prop in cells)) cells[f.prop] = f.value; }
        const r = FB.addRows(db.id, [cells])[0]; return r;
    }
    function propMenu(anchor, db, view, p) {
        UI.menu(anchor, [
            { label: 'Rename', icon: 'pencil', onclick: async () => { const n = await UI.ask('Rename property', 'Name', p.name); if (n && n.trim()) { p.name = n.trim(); FB.changed('db-edit', db.id); } } },
            { label: 'Sort ascending', icon: 'arrow-up', onclick: () => { view.sorts = [{ prop: p.name, dir: 'asc' }]; FB.changed('db-edit', db.id); } },
            { label: 'Sort descending', icon: 'arrow-down', onclick: () => { view.sorts = [{ prop: p.name, dir: 'desc' }]; FB.changed('db-edit', db.id); } },
            { label: 'Calculate', icon: 'hash', onclick: () => sumMenu(anchor, db, view, p) },
            p.type === 'formula' ? { label: 'Edit formula', icon: 'zap', onclick: async () => { const x = await UI.ask('Formula for ' + p.name, 'For example {Value} * 2', p.expr || '', 'Save'); if (x != null) { p.expr = x; FB.changed('db-edit', db.id); } } } : { sep: true },
            { label: 'Hide in this view', icon: 'eye-off', onclick: () => { view.hidden = (view.hidden || []).concat(p.id); FB.changed('db-edit', db.id); } },
            { sep: true }, { label: 'Delete property', icon: 'trash', danger: true, onclick: async () => { if (await UI.confirm('Delete "' + p.name + '"?', 'Its values in every row will be lost.', 'Delete', true)) FB.removeProp(db.id, p.id); } }
        ]);
    }
    function addPropDialog(db) {
        const name = h('input', { class: 'inp', placeholder: 'Property name', 'aria-label': 'Property name' });
        const type = h('select', { class: 'sel', 'aria-label': 'Type' }, FB.PROP_TYPES.filter((t) => t !== 'title').map((t) => h('option', { value: t, text: t === 'multi' ? 'multi-select' : t })));
        const opts = h('input', { class: 'inp', placeholder: 'Options, separated by commas', 'aria-label': 'Options' });
        const expr = h('input', { class: 'inp', placeholder: 'Formula, for example {Value} * 2', 'aria-label': 'Formula' }); const fd = h('div', { style: 'display:none' }, expr, h('p', { class: 'muted sm', text: 'Use {Column name} for other columns. Functions: if, concat, round, sum, daysUntil, upper, lower, len, today and more.' }));
        const od = h('div', { style: 'display:none' }, opts); type.addEventListener('change', () => { od.style.display = ['select', 'multi', 'status'].includes(type.value) ? '' : 'none'; fd.style.display = type.value === 'formula' ? '' : 'none'; });
        UI.modal('New property', h('div', { class: 'form' }, name, type, od, fd), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Add', onclick: () => { try { FB.addProp(db.id, { name: name.value || 'Property', type: type.value, expr: expr.value, options: opts.value.split(',').map((s) => s.trim()).filter(Boolean) }); close(); } catch (e) { UI.toast(e.message, { bad: true }); } } })] });
    }

    function boardView(db, view, rows) {
        const gp = FB.propBy(db, view.group) || db.props.find((p) => p.type === 'status' || p.type === 'select');
        if (!gp) return h('p', { class: 'muted pad', text: 'Boards need a select or status property. Add one to group by.' });
        const cols = gp.options.map((o) => o.name).concat(['']);
        const props = visibleProps(db, view).filter((p) => p.id !== gp.id).slice(0, 3);
        return h('div', { class: 'board' }, cols.map((name) => {
            const items = rows.filter((r) => (r.cells[gp.id] || '') === name);
            if (!name && !items.length) return null;
            const col = h('div', { class: 'bcol', 'data-col': name }, h('div', { class: 'bhead' }, name ? chip(gp, name) : h('span', { class: 'muted', text: 'No ' + gp.name.toLowerCase() }), h('span', { class: 'cnt', text: items.length })),
                items.map((r) => {
                    const card = h('div', { class: 'bcard', draggable: 'true', 'data-row': r.id, onclick: (e) => { if (!e.target.closest('input,button')) peek(db, r.id); } },
                        h('div', { class: 'bct', text: FB.rowTitle(db, r) }), props.map((p) => { const v = r.cells[p.id]; if (v == null || v === '' || (Array.isArray(v) && !v.length) || v === false) return null; return h('div', { class: 'bprop' }, p.type === 'select' || p.type === 'status' ? chip(p, v) : p.type === 'multi' ? v.map((x) => chip(p, x)) : p.type === 'date' ? h('span', { class: 'dchip' + (v < FB.today() ? ' late' : ''), text: UI.fmtDate(v) }) : h('span', { text: FB.show(db, p, v) })); }));
                    card.addEventListener('dragstart', (e) => { e.dataTransfer.setData('text/flowbin-row', r.id); e.dataTransfer.effectAllowed = 'move'; card.classList.add('drag'); });
                    card.addEventListener('dragend', () => card.classList.remove('drag'));
                    return card;
                }), h('button', { class: 'addrow', onclick: () => addRow(db, view, { [gp.name]: name }) }, ico('plus'), 'New'));
            col.addEventListener('dragover', (e) => { e.preventDefault(); col.classList.add('over'); });
            col.addEventListener('dragleave', () => col.classList.remove('over'));
            col.addEventListener('drop', (e) => { e.preventDefault(); col.classList.remove('over'); const id = e.dataTransfer.getData('text/flowbin-row'); if (id) FB.updateRow(db.id, id, { [gp.name]: name }); });
            return col;
        }));
    }
    function galleryView(db, view, rows) {
        const props = visibleProps(db, view).slice(0, 3);
        const cover = (r) => { const m = /!\[[^\]]*\]\(([^)\s]+)\)/.exec(r.body || ''); if (m) return m[1]; for (const p of db.props) if (p.type === 'url' && /\.(png|jpe?g|gif|webp|svg)(\?|$)/i.test(r.cells[p.id] || '')) return r.cells[p.id]; return ''; };
        const propLine = (r, p) => {
            const v = FB.cellVal(db, p, r); if (v == null || v === '' || (Array.isArray(v) && !v.length) || v === false) return null;
            let inner; if (p.type === 'select' || p.type === 'status') inner = chip(p, v); else if (p.type === 'multi') inner = v.map((x) => chip(p, x)); else if (p.type === 'date') inner = h('span', { class: 'dchip', text: UI.fmtDate(v) }); else inner = h('span', { text: FB.show(db, p, v) });
            return h('div', { class: 'bprop' }, inner);
        };
        const cards = rows.map((r) => {
            const c = cover(r);
            return h('div', { class: 'gcard', onclick: () => peek(db, r.id) }, c ? h('img', { class: 'gcov', src: c, alt: '', loading: 'lazy' }) : h('div', { class: 'gcov ph' }, ico('image')), h('div', { class: 'gb' }, h('b', { text: FB.rowTitle(db, r) }), props.map((p) => propLine(r, p))));
        });
        cards.push(h('button', { class: 'gcard gnew', onclick: () => addRow(db, view) }, ico('plus'), 'New'));
        return h('div', { class: 'gallery' }, cards);
    }
    // a timeline: bars across days; drag a bar to move it
    function timelineView(db, view, rows, redraw) {
        const sp = FB.propBy(db, view.date) || db.props.find((p) => p.type === 'date'); const ep = view.end ? FB.propBy(db, view.end) : null;
        if (!sp) return h('p', { class: 'muted pad', text: 'Timelines need a date property. Add one.' });
        const DAY = 86400000, PX = 30; const dayOf = (iso) => { const [y, m, dd] = iso.split('-').map(Number); return Math.round(Date.UTC(y, m - 1, dd) / DAY); };
        const items = rows.map((r) => { const s = r.cells[sp.id]; const e = (ep && r.cells[ep.id]) || s; return s ? { r, s: dayOf(s), e: Math.max(dayOf(e), dayOf(s)) } : null; }).filter(Boolean).sort((a, b) => a.s - b.s);
        const none = rows.length - items.length;
        const today = dayOf(FB.today()); const min = Math.min(today - 3, ...(items.length ? [items[0].s - 2] : [today])), max = Math.max(today + 24, ...items.map((i) => i.e + 3)); const span = max - min + 1;
        const ticks = []; for (let i = 0; i < span; i++) { const dt = new Date((min + i) * DAY); ticks.push(h('div', { class: 'tl-day' + (min + i === today ? ' today' : '') + (dt.getUTCDay() === 0 || dt.getUTCDay() === 6 ? ' we' : ''), style: 'left:' + i * PX + 'px;width:' + PX + 'px' }, h('small', { text: dt.getUTCDate() === 1 || i === 0 ? dt.toLocaleDateString(undefined, { month: 'short', timeZone: 'UTC' }) : '' }), h('span', { text: dt.getUTCDate() }))); }
        const iso = (day) => new Date(day * DAY).toISOString().slice(0, 10);
        const rowsEl = items.map((it, i) => { const bar = h('div', { class: 'tl-bar', style: 'left:' + (it.s - min) * PX + 'px;width:' + Math.max(PX - 4, (it.e - it.s + 1) * PX - 4) + 'px', title: FB.rowTitle(db, it.r) }, h('span', { text: FB.rowTitle(db, it.r) }));
            bar.addEventListener('pointerdown', (ev) => { const x0 = ev.clientX; let moved = 0, dragged = false; bar.setPointerCapture(ev.pointerId); const mv = (e2) => { moved = Math.round((e2.clientX - x0) / PX); if (Math.abs(e2.clientX - x0) > 4) dragged = true; bar.style.transform = 'translateX(' + moved * PX + 'px)'; }; const up = () => { bar.removeEventListener('pointermove', mv); bar.removeEventListener('pointerup', up); if (!dragged) { peek(db, it.r.id); return; } if (moved) { const set = { [sp.name]: iso(it.s + moved) }; if (ep && it.r.cells[ep.id]) set[ep.name] = iso(it.e + moved); FB.updateRow(db.id, it.r.id, set); } else redraw(); }; bar.addEventListener('pointermove', mv); bar.addEventListener('pointerup', up); });
            return h('div', { class: 'tl-row', style: 'width:' + span * PX + 'px' }, bar); });
        const dprops = db.props.filter((p) => p.type === 'date');
        const pick = (label, cur, key, allowNone) => h('select', { class: 'sel sm', 'aria-label': label, onchange: (e) => { if (e.target.value) view[key] = e.target.value; else delete view[key]; FB.changed('db-edit', db.id); } }, (allowNone ? [h('option', { value: '', text: label + ': none' })] : []).concat(dprops.map((p) => h('option', { value: p.id, selected: cur && cur.id === p.id, text: label + ': ' + p.name }))));
        return h('div', { class: 'timeline' }, h('div', { class: 'tl-tools' }, pick('Start', sp, 'date', false), pick('End', ep, 'end', true), none ? h('span', { class: 'muted sm', text: none + ' rows have no date' }) : null),
            h('div', { class: 'tl-scroll' }, h('div', { class: 'tl-grid', style: 'width:' + span * PX + 'px' }, h('div', { class: 'tl-head' }, ticks), h('div', { class: 'tl-today', style: 'left:' + (today - min) * PX + 'px;width:' + PX + 'px' }), rowsEl)));
    }
    function listView(db, view, rows) {
        const props = visibleProps(db, view).slice(0, 4); const done = db.props.find((p) => p.type === 'checkbox'); const st = db.props.find((p) => p.type === 'status');
        return h('div', { class: 'list' }, rows.map((r) => h('div', { class: 'lrow', 'data-row': r.id },
            done ? h('span', {}, cell(db, done, r)) : st ? h('button', { class: 'lcheck' + (r.cells[st.id] === st.options[st.options.length - 1].name ? ' on' : ''), title: 'Mark done', 'aria-label': 'Toggle done', onclick: () => FB.updateRow(db.id, r.id, { [st.name]: r.cells[st.id] === st.options[st.options.length - 1].name ? st.options[0].name : st.options[st.options.length - 1].name }) }, ico('check')) : null,
            h('button', { class: 'ltitle', onclick: () => peek(db, r.id), text: FB.rowTitle(db, r) }),
            h('span', { class: 'lprops' }, props.filter((p) => p.id !== (done && done.id)).map((p) => { const v = r.cells[p.id]; if (v == null || v === '' || (Array.isArray(v) && !v.length) || v === false) return null; return p.type === 'select' || p.type === 'status' ? chip(p, v) : p.type === 'multi' ? v.map((x) => chip(p, x)) : p.type === 'date' ? h('span', { class: 'dchip' + (v < FB.today() && !(st && v && r.cells[st.id] === 'Done') ? ' late' : ''), text: UI.fmtDate(v) }) : h('span', { class: 'lp', text: FB.show(db, p, v) }); })),
            h('button', { class: 'ibtn', title: 'Delete row', 'aria-label': 'Delete row', onclick: () => FB.deleteRows(db.id, [r.id]) }, ico('trash')))).concat(h('button', { class: 'addrow', onclick: () => addRow(db, view) }, ico('plus'), 'New')));
    }
    function calendarView(db, view, rows, redraw) {
        const dp = FB.propBy(db, view.date) || db.props.find((p) => p.type === 'date');
        if (!dp) return h('p', { class: 'muted pad', text: 'Calendars need a date property. Add one.' });
        const cur = view._m ? new Date(view._m) : new Date(); cur.setDate(1); cur.setHours(12);
        const y = cur.getFullYear(), m = cur.getMonth(); const first = new Date(y, m, 1, 12); const start = new Date(first); start.setDate(1 - first.getDay());
        const nav = (d) => { const n = new Date(y, m + d, 1, 12); view._m = n.getTime(); redraw(); };
        const days = []; for (let i = 0; i < 42; i++) { const d = new Date(start); d.setDate(start.getDate() + i); days.push(d); }
        return h('div', { class: 'cal' }, h('div', { class: 'calnav' }, h('button', { class: 'ibtn', title: 'Previous month', 'aria-label': 'Previous month', onclick: () => nav(-1) }, ico('arrow-left')), h('b', { text: first.toLocaleDateString(undefined, { month: 'long', year: 'numeric' }) }), h('button', { class: 'ibtn', title: 'Next month', 'aria-label': 'Next month', onclick: () => nav(1) }, ico('arrow-right')), h('button', { class: 'btn sm', text: 'Today', onclick: () => { delete view._m; redraw(); } })),
            h('div', { class: 'calgrid' }, ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((d) => h('div', { class: 'calh', text: d })), days.map((d) => {
                const iso = FB.iso(d); const items = rows.filter((r) => r.cells[dp.id] === iso);
                const c = h('div', { class: 'cald' + (d.getMonth() !== m ? ' out' : '') + (iso === FB.today() ? ' today' : '') }, h('span', { class: 'dn', text: d.getDate() }), items.slice(0, 4).map((r) => h('button', { class: 'calc', onclick: () => peek(db, r.id), text: FB.rowTitle(db, r) })), items.length > 4 ? h('small', { class: 'muted', text: '+' + (items.length - 4) + ' more' }) : null, h('button', { class: 'caladd', title: 'Add on ' + iso, 'aria-label': 'Add on ' + iso, onclick: () => { addRow(db, view, { [dp.name]: iso }); } }, ico('plus')));
                c.addEventListener('dragover', (e) => e.preventDefault());
                return c;
            })));
    }


    // ---------- CSV in, AI fill ----------
    function importCsvRows(db) {
        const inp = h('input', { type: 'file', accept: '.csv,text/csv', style: 'display:none' }); document.body.append(inp);
        inp.addEventListener('change', async () => { try { const t = await inp.files[0].text(); const rows = FB.parseCSV(t); if (rows.length < 2) throw new Error('That file has no rows.'); const head = rows[0]; const out = rows.slice(1).map((r) => { const o = {}; head.forEach((hd, i) => { if (r[i] != null && r[i] !== '') o[hd] = r[i]; }); return o; }); const added = FB.addRows(db.id, out).length; UI.toast('Imported ' + added + ' rows. Columns are matched by name.'); } catch (e) { UI.toast(e.message, { bad: true }); } inp.remove(); });
        inp.click();
    }
    async function aiFill(db, view) {
        if (!FB.agent || !FB.agent.hasKey()) return UI.toast('Add your Claude API key in Settings first.', { bad: true });
        const cand = db.props.filter((p) => p.type !== 'formula'); const sel = h('select', { class: 'sel', 'aria-label': 'Column' }, cand.map((p) => h('option', { value: p.id, text: p.name + ' (' + p.type + ')' })));
        const ins = h('textarea', { class: 'inp area', rows: 3, placeholder: 'What should the AI put in this column? For example: A one line summary of the row, or Priority from 1 to 5.', 'aria-label': 'Instruction' });
        const only = h('input', { type: 'checkbox', id: 'aifonly' }); only.checked = true;
        UI.modal('Fill a column with AI', h('div', { class: 'form' }, sel, ins, h('label', { class: 'flab inline' }, only, h('span', { text: 'Only rows where this column is empty' }))), { footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Fill column', onclick: async (e) => {
            const p = db.props.find((x) => x.id === sel.value); const rows = FB.query(db.id, { filters: view.filters, sorts: view.sorts }).filter((r) => !only.checked || FB.cellVal(db, p, r) === '' || FB.cellVal(db, p, r) == null || (Array.isArray(FB.cellVal(db, p, r)) && !FB.cellVal(db, p, r).length)).slice(0, 40);
            if (!rows.length) { UI.toast('Nothing to fill.'); return close(); } if (!ins.value.trim()) return UI.toast('Say what to fill in.', { bad: true });
            e.currentTarget.disabled = true; e.currentTarget.textContent = 'Working...';
            try {
                const data = rows.map((r) => Object.assign({ id: r.id }, FB.rowToObject(db, r))); const opts = p.options ? ' Allowed values: ' + p.options.map((o) => o.name).join(', ') + '.' : '';
                const out = await FB.agent.complete('You fill one column of a database. Reply with ONLY a JSON object mapping each row id to the value for the column "' + p.name + '" (type ' + p.type + ').' + opts + ' No prose, no code fence.', 'Instruction: ' + ins.value + '\n\nRows:\n' + JSON.stringify(data), 3000);
                const m = /\{[\s\S]*\}/.exec(out); const map = JSON.parse(m ? m[0] : out); let n = 0;
                for (const r of rows) if (map[r.id] !== undefined) { FB.updateRow(db.id, r.id, { [p.name]: map[r.id] }, true); n++; }
                FB.changed('db-rows', db.id); UI.toast('Filled ' + n + ' rows.'); close();
            } catch (err) { UI.toast(err.message || 'The AI answer could not be used.', { bad: true }); e.currentTarget.disabled = false; e.currentTarget.textContent = 'Fill column'; }
        } })] });
    }

    // ---------- the whole database block ----------
    UI.dbView = function (dbId, o) {
        o = o || {};
        const wrap = h('div', { class: 'dbblock' + (o.embedded ? ' embedded' : '') });
        let search = '', viewId = o.viewId; const sel = new Set();
        const draw = () => {
            const db = FB.get(dbId); if (!db || db.type !== 'database') { wrap.textContent = ''; wrap.append(h('p', { class: 'muted pad', text: 'This database is gone.' })); return; }
            const view = db.views.find((v) => v.id === viewId) || db.views[0]; viewId = view.id;
            const rows = FB.query(db.id, { filters: view.filters, sorts: view.sorts, search });
            const tabs = h('div', { class: 'vtabs', role: 'tablist' }, db.views.map((v) => h('button', { class: 'vtab' + (v.id === view.id ? ' on' : ''), role: 'tab', 'aria-selected': v.id === view.id ? 'true' : 'false', onclick: () => { viewId = v.id; draw(); }, oncontextmenu: (e) => { e.preventDefault(); viewMenu(e.currentTarget, v); } }, ico({ table: 'table', board: 'columns-3', list: 'list', calendar: 'calendar', gallery: 'image', timeline: 'clock' }[v.type] || 'table'), v.name)), h('button', { class: 'ibtn', title: 'Add a view', 'aria-label': 'Add a view', onclick: (e) => addView(e.currentTarget) }, ico('plus')));
            const tools = h('div', { class: 'dbtools' }, tabs, h('span', { class: 'grow' }),
                view.type === 'board' ? h('select', { class: 'sel sm', 'aria-label': 'Group by', onchange: (e) => { view.group = e.target.value; FB.changed('db-edit', db.id); } }, db.props.filter((p) => p.type === 'select' || p.type === 'status').map((p) => h('option', { value: p.id, selected: p.id === view.group, text: 'Group: ' + p.name }))) : null,
                h('input', { class: 'inp sm srch', placeholder: 'Search...', value: search, 'aria-label': 'Search rows', oninput: (e) => { search = e.target.value; const pos = e.target.selectionStart; draw(); const n = wrap.querySelector('.srch'); n.focus(); n.setSelectionRange(pos, pos); } }),
                h('button', { class: 'btn sm' + ((view.filters || []).length ? ' on' : ''), onclick: (e) => ruleEditor(db, view, e.currentTarget, 'filters') }, ico('filter'), 'Filter' + ((view.filters || []).length ? ' (' + view.filters.length + ')' : '')),
                h('button', { class: 'btn sm' + ((view.sorts || []).length ? ' on' : ''), onclick: (e) => ruleEditor(db, view, e.currentTarget, 'sorts') }, ico('arrow-up-down'), 'Sort'),
                h('button', { class: 'ibtn', title: 'Database options', 'aria-label': 'Database options', onclick: (e) => dbMenu(e.currentTarget, db, view) }, ico('ellipsis')),
                h('button', { class: 'btn sm pri', onclick: () => { const r = addRow(db, view); if (view.type !== 'table') peek(db, r.id); } }, ico('plus'), 'New'));
            for (const id of [...sel]) if (!db.rows.some((r) => r.id === id)) sel.delete(id);
            const content = view.type === 'board' ? boardView(db, view, rows) : view.type === 'list' ? listView(db, view, rows) : view.type === 'calendar' ? calendarView(db, view, rows, draw) : view.type === 'gallery' ? galleryView(db, view, rows) : view.type === 'timeline' ? timelineView(db, view, rows, draw) : tableView(db, view, rows, o.embedded, { sel, redraw: draw });
            const keep = wrap.querySelector('.dbbody'); const sl = keep ? [keep.scrollLeft, keep.scrollTop] : [0, 0];
            wrap.textContent = ''; if (o.embedded) wrap.append(h('div', { class: 'dbtitle' }, UI.pageIcon(db), h('a', { href: '#/p/' + db.id, text: db.title }))); wrap.append(tools, (view.type === 'table' && bulkBar(db, view, sel, draw)) || document.createComment(''), h('div', { class: 'dbbody' }, content));
            const nb = wrap.querySelector('.dbbody'); nb.scrollLeft = sl[0]; nb.scrollTop = sl[1];
        };
        const addView = (anchor) => UI.menu(anchor, [['table', 'Table', 'table'], ['board', 'Board', 'columns-3'], ['list', 'List', 'list'], ['calendar', 'Calendar', 'calendar'], ['gallery', 'Gallery', 'image'], ['timeline', 'Timeline', 'clock']].map(([t, n, i]) => ({ label: n, icon: i, onclick: () => { const db = FB.get(dbId); const v = { id: FB.uid('v'), name: n, type: t, sorts: [], filters: [] }; if (t === 'board') { const g = db.props.find((p) => p.type === 'status' || p.type === 'select'); if (!g) return UI.toast('Add a select or status property first.', { bad: true }); v.group = g.id; } if (t === 'calendar' || t === 'timeline') { const d = db.props.find((p) => p.type === 'date'); if (!d) return UI.toast('Add a date property first.', { bad: true }); v.date = d.id; } db.views.push(v); viewId = v.id; FB.changed('db-edit', db.id); } })));
        const viewMenu = (anchor, v) => UI.menu(anchor, [{ label: 'Rename view', icon: 'pencil', onclick: async () => { const n = await UI.ask('Rename view', 'Name', v.name); if (n && n.trim()) { v.name = n.trim(); FB.changed('db-edit', dbId); } } }, { label: 'Delete view', icon: 'trash', danger: true, disabled: FB.get(dbId).views.length < 2, onclick: () => { const db = FB.get(dbId); db.views = db.views.filter((x) => x.id !== v.id); viewId = db.views[0].id; FB.changed('db-edit', dbId); } }]);
        const dbMenu = (anchor, db, view) => UI.menu(anchor, [
            { label: 'Add property', icon: 'plus', onclick: () => addPropDialog(db) },
            { label: 'Import rows from CSV', icon: 'upload', onclick: () => importCsvRows(db) },
            { label: 'Fill a column with AI', icon: 'sparkles', onclick: () => aiFill(db, view) },
            { label: 'Show hidden properties', icon: 'eye', disabled: !(view.hidden || []).length, onclick: () => { view.hidden = []; FB.changed('db-edit', db.id); } },
            { sep: true }, { label: 'Export as CSV', icon: 'download', onclick: () => UI.saveToDisk(db.title.replace(/[^\w .-]+/g, '') + '.csv', FB.toCSV(db), 'text/csv') },
            { label: 'Save CSV in Files', icon: 'file', onclick: () => { FB.writeFile(db.title.replace(/[^\w .-]+/g, '') + '.csv', FB.toCSV(db)); UI.toast('Saved in Files.'); } }
        ]);
        draw();
        const off = FB.subscribe((k, info) => { if (!wrap.isConnected) { if (wrap._seen) off(); return; } wrap._seen = true; if (k === 'quiet') return; if (document.activeElement && wrap.contains(document.activeElement) && /INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName) && k === 'db-rows' && wrap.contains(document.activeElement) && document.activeElement.type !== 'checkbox' && document.activeElement.type !== 'date') { /* keep typing */ } if (['db-rows', 'db-edit', 'restore', 'page-edit', 'page-trash'].includes(k) && (info === dbId || k === 'restore' || !info)) { const a = document.activeElement; if (a && wrap.contains(a) && a.matches('input[type=text],input:not([type]),input[type=number],input[type=email]') && k === 'db-rows') return; draw(); } });
        return wrap;
    };
})(typeof window !== 'undefined' ? window : globalThis);
