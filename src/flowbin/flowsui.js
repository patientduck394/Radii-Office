/* Flowbin workflow screens (Unlicense / CC0): the list, the editor and the run history. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico; const WA = () => FB.workflowsApi;
    const STEP_INFO = {
        create_page: ['file-plus', 'Create a page', [['title', 'Title', 'text'], ['body', 'Body (Keydown)', 'area'], ['parent', 'Inside page (optional)', 'text'], ['icon', 'Icon (optional)', 'text']]],
        add_row: ['plus', 'Add a database row', [['db', 'Database', 'db'], ['cells', 'Values, one per line like Status: Doing', 'lines']]],
        update_rows: ['pencil', 'Update database rows', [['db', 'Database', 'db'], ['filters', 'Rows where, one per line like Status = Doing (= != > < :)', 'filters'], ['set', 'Set, one per line like Status: Done', 'lines']]],
        create_task: ['list-checks', 'Create a task', [['title', 'Task', 'text'], ['due', 'Due (today, +3d, friday, 2026-12-25)', 'text'], ['priority', 'Priority (Low, Medium, High)', 'text'], ['project', 'Project', 'text']]],
        append_to_page: ['pencil', 'Add to a page', [['page', 'Page (title or id)', 'text'], ['text', 'Text to add', 'area']]],
        write_file: ['file', 'Write a file', [['name', 'File name (like notes/today.md)', 'text'], ['content', 'Content', 'area'], ['append', 'Add to the end if it exists', 'bool']]],
        notify: ['bell', 'Show a notification', [['text', 'Message', 'text']]],
        http: ['globe', 'Call a web address', [['url', 'Address (https://...)', 'text'], ['method', 'Method (GET or POST)', 'text'], ['headers', 'Headers, one per line like Authorization: Bearer x', 'area'], ['body', 'Body (for POST)', 'area']]],
        condition: ['filter', 'Only continue if', [['left', 'Value (for example {{prev}})', 'text'], ['op', 'Condition (contains, equals, not_equals, empty, not_empty, gt, lt)', 'text'], ['right', 'Compare with', 'text']]],
        wait: ['clock', 'Wait', [['seconds', 'Seconds (up to 20)', 'text']]],
    };
    const OPMAP = { '=': 'is', '!=': 'is_not', '>': 'gt', '<': 'lt', ':': 'contains' };
    const OPBACK = { is: '=', is_not: '!=', gt: '>', lt: '<', contains: ':' };
    const toLines = (o) => Object.entries(o || {}).map(([k, v]) => k + ': ' + v).join('\n');
    const fromLines = (t) => { const o = {}; String(t || '').split('\n').forEach((l) => { const i = l.indexOf(':'); if (i > 0) o[l.slice(0, i).trim()] = l.slice(i + 1).trim(); }); return o; };
    const filtersToLines = (f) => (f || []).map((x) => x.prop + ' ' + (OPBACK[x.op] || '=') + ' ' + (x.value == null ? '' : x.value)).join('\n');
    const linesToFilters = (t) => String(t || '').split('\n').map((l) => /^(.+?)\s*(!=|=|>|<|:)\s*(.*)$/.exec(l.trim())).filter(Boolean).map((m) => ({ prop: m[1].trim(), op: OPMAP[m[2]], value: m[3].trim() }));

    function stepSummary(s) {
        const i = STEP_INFO[s.type] || ['zap', s.type];
        const main = s.title || s.text || s.name || s.prompt || (s.db ? (FB.findDb(s.db) || {}).title : '') || s.page || '';
        return i[1] + (main ? ': ' + String(main).slice(0, 60) : '');
    }

    function editor(w) {
        const isNew = !w; w = w ? FB.clone(w) : { name: 'New workflow', description: '', enabled: true, trigger: { type: 'manual' }, steps: [{ type: 'create_task', title: 'Something to do', due: 'today' }] };
        const dbs = () => Object.values(FB.pages()).filter((p) => p.type === 'database' && !p.trashed);
        const name = h('input', { class: 'inp', value: w.name, 'aria-label': 'Workflow name' });
        const desc = h('input', { class: 'inp', value: w.description || '', placeholder: 'What does it do? (optional)', 'aria-label': 'Description' });
        const trig = h('div', { class: 'trigbox' }); const steps = h('div', { class: 'steps' });
        const drawTrig = () => {
            const t = w.trigger; trig.textContent = '';
            const type = h('select', { class: 'sel', 'aria-label': 'Trigger', onchange: (e) => { w.trigger = { type: e.target.value }; if (e.target.value === 'schedule') w.trigger = { type: 'schedule', every: 'day', time: '09:00' }; if (/row_/.test(e.target.value)) w.trigger.db = (dbs()[0] || {}).id; drawTrig(); } },
                [['manual', 'I run it myself'], ['schedule', 'On a schedule'], ['row_added', 'When a database row is added'], ['row_changed', 'When a database row changes'], ['page_created', 'When a page is created']].map(([k, n]) => h('option', { value: k, selected: t.type === k, text: n })));
            trig.append(type);
            if (t.type === 'schedule') {
                const every = h('select', { class: 'sel', 'aria-label': 'How often', onchange: (e) => { t.every = e.target.value; if (t.every === 'week' && !t.day) t.day = 'monday'; if (t.every === 'month' && !t.date) t.date = 1; drawTrig(); } }, [['hour', 'Every hour'], ['day', 'Every day'], ['weekday', 'Every weekday'], ['week', 'Every week'], ['month', 'Every month']].map(([k, n]) => h('option', { value: k, selected: t.every === k, text: n })));
                trig.append(every);
                if (t.every === 'week') trig.append(h('select', { class: 'sel', 'aria-label': 'Day', onchange: (e) => { t.day = e.target.value; } }, WA().DAYS.slice(1).concat(WA().DAYS[0]).map((d) => h('option', { value: d, selected: t.day === d, text: d[0].toUpperCase() + d.slice(1) }))));
                if (t.every === 'month') trig.append(h('input', { class: 'inp sm', type: 'number', min: 1, max: 28, value: t.date || 1, 'aria-label': 'Day of the month', onchange: (e) => { t.date = +e.target.value; } }));
                if (t.every !== 'hour') trig.append(h('input', { class: 'inp sm', type: 'time', value: t.time || '09:00', 'aria-label': 'Time', onchange: (e) => { t.time = e.target.value; } }));
                trig.append(h('p', { class: 'muted sm', text: 'Schedules run while Flowbin is open. If you were away, it runs once when you come back.' }));
            }
            if (/row_/.test(t.type)) trig.append(h('select', { class: 'sel', 'aria-label': 'Database', onchange: (e) => { t.db = e.target.value; } }, dbs().map((d) => h('option', { value: d.id, selected: t.db === d.id, text: d.title }))));
            if (t.type !== 'manual' && t.type !== 'schedule') trig.append(h('p', { class: 'muted sm', text: 'In steps you can use {{trigger.Name}}, {{trigger.Status}} and so on for the row or page that started it.' }));
        };
        const field = (s, [key, label, kind]) => {
            const lab = h('label', { class: 'flab' }, h('span', { text: label }));
            if (kind === 'text') { lab.append(h('input', { class: 'inp', value: s[key] || '', oninput: (e) => { s[key] = e.target.value; } })); }
            else if (kind === 'area') { lab.append(h('textarea', { class: 'inp area', rows: 3, oninput: (e) => { s[key] = e.target.value; } }, s[key] || '')); lab.querySelector('textarea').value = s[key] || ''; }
            else if (kind === 'bool') { const c = h('input', { type: 'checkbox', onchange: (e) => { s[key] = e.target.checked; } }); c.checked = !!s[key]; lab.classList.add('inline'); lab.prepend(c); }
            else if (kind === 'db') lab.append(h('select', { class: 'sel', onchange: (e) => { s[key] = e.target.value; } }, [h('option', { value: '', text: 'Choose...' })].concat(dbs().map((d) => h('option', { value: d.id, selected: s[key] === d.id || (FB.findDb(s[key]) || {}).id === d.id, text: d.title })))));
            else if (kind === 'lines') { const t = h('textarea', { class: 'inp area', rows: 3, oninput: (e) => { s[key] = fromLines(e.target.value); } }); t.value = toLines(s[key]); lab.append(t); }
            else if (kind === 'filters') { const t = h('textarea', { class: 'inp area', rows: 2, oninput: (e) => { s[key] = linesToFilters(e.target.value); } }); t.value = filtersToLines(s[key]); lab.append(t); }
            return lab;
        };
        const drawSteps = () => {
            steps.textContent = '';
            w.steps.forEach((s, i) => {
                const info = STEP_INFO[s.type] || ['zap', s.type, []];
                steps.append(h('div', { class: 'stepc' }, h('div', { class: 'steph' }, h('span', { class: 'stepn', text: i + 1 }), ico(info[0]), h('b', { text: info[1] }), h('span', { class: 'grow' }),
                    h('button', { class: 'ibtn', title: 'Move up', 'aria-label': 'Move up', disabled: i === 0, onclick: () => { w.steps.splice(i - 1, 0, w.steps.splice(i, 1)[0]); drawSteps(); } }, ico('arrow-up')),
                    h('button', { class: 'ibtn', title: 'Move down', 'aria-label': 'Move down', disabled: i === w.steps.length - 1, onclick: () => { w.steps.splice(i + 1, 0, w.steps.splice(i, 1)[0]); drawSteps(); } }, ico('arrow-down')),
                    h('button', { class: 'ibtn', title: 'Remove step', 'aria-label': 'Remove step', onclick: () => { w.steps.splice(i, 1); drawSteps(); } }, ico('trash'))), info[2].map((f) => field(s, f))));
            });
            steps.append(h('button', { class: 'btn', onclick: (e) => UI.menu(e.currentTarget, Object.entries(STEP_INFO).map(([k, v]) => ({ label: v[1], icon: v[0], onclick: () => { w.steps.push({ type: k }); drawSteps(); } }))) }, ico('plus'), 'Add a step'));
        };
        drawTrig(); drawSteps();
        const body = h('div', { class: 'form' }, name, desc, h('h4', { text: 'When' }), trig, h('h4', { text: 'Then do' }), h('p', { class: 'muted sm', text: 'Use {{date}}, {{time}}, {{weekday}} and {{prev}} (the result of the step before) anywhere in a step.' }), steps);
        UI.modal(isNew ? 'New workflow' : 'Edit workflow', body, { wide: true, footer: (close) => [h('button', { class: 'btn', text: 'Cancel', onclick: close }), h('button', { class: 'btn pri', text: 'Save workflow', onclick: () => { try { w.name = name.value.trim() || 'Workflow'; w.description = desc.value; w.trigger = WA().cleanTrigger(w.trigger); w.steps = WA().cleanSteps(w.steps); if (w.trigger.type === 'schedule') w.nextRun = WA().nextRun(w); FB.saveWorkflow(w); close(); UI.toast('Workflow saved.'); } catch (e) { UI.toast(e.message, { bad: true }); } } })] });
    }

    function logView(w) {
        const runs = w.runs || [];
        UI.modal('Runs of ' + w.name, runs.length ? h('div', { class: 'runs' }, runs.map((r) => h('div', { class: 'run ' + (r.ok ? 'ok' : 'bad') }, h('div', { class: 'runh' }, ico(r.ok ? 'check' : 'alert-triangle'), h('b', { text: new Date(r.at).toLocaleString() }), h('small', { text: r.by })), r.log.map((l) => h('div', { class: 'logl' + (l.ok ? '' : ' bad') }, h('span', { class: 'stepn', text: l.step }), h('span', { text: (STEP_INFO[l.type] || [0, l.type])[1] + ': ' + l.text })))))) : h('p', { class: 'muted', text: 'This workflow has not run yet.' }), { wide: true });
    }

    const EXAMPLES = [
        ['Overdue digest', 'Every weekday at 9:00 a note listing what is overdue.', { type: 'schedule', every: 'weekday', time: '09:00' }, [{ type: 'notify', text: 'Check the Overdue view in Tasks: tasks past their due date need a new plan.' }]],
        ['Sprint kickoff page', 'Every second Monday a planning page with goal, scope and risks.', { type: 'schedule', every: 'week', day: 'monday', time: '09:30' }, [{ type: 'create_page', title: 'Sprint planning {{date}}', body: '## Goal\n\n## Scope\n\n- [ ] \n\n## Risks\n\n- \n' }, { type: 'notify', text: 'Sprint planning page created' }]],
        ['Stand-up reminder', 'Every weekday at 10:00 a reminder with the stand-up questions.', { type: 'schedule', every: 'weekday', time: '10:00' }, [{ type: 'create_task', title: 'Stand-up: what I did, what I will do, what blocks me', due: 'today', priority: 'Normal' }]],
        ['Log finished work', 'Whenever a row changes, keep a line in a file (turn it on for your task list).', { type: 'row_changed' }, [{ type: 'write_file', name: 'activity.log', content: '{{date}} {{time}} {{trigger.title}} is now {{trigger.Status}}\n', append: true }]],
        ['Daily check-in page', 'Every weekday at 9:00 a page for today with your open tasks.', { type: 'schedule', every: 'weekday', time: '09:00' }, [{ type: 'create_page', title: 'Check-in {{date}}', body: '## Today ({{weekday}})\n\n- [ ] Top priority\n- [ ] Second priority\n\n## Notes\n\n' }, { type: 'notify', text: 'Your check-in page for {{date}} is ready' }]],
        ['Weekly review', 'Every Friday at 16:00 a review page and a task to plan next week.', { type: 'schedule', every: 'week', day: 'friday', time: '16:00' }, [{ type: 'create_page', title: 'Weekly review {{date}}', body: '## Wins\n\n- \n\n## Misses\n\n- \n\n## Next week\n\n- [ ] ' }, { type: 'create_task', title: 'Plan next week', due: 'today', priority: 'Medium' }]],
        ['Welcome new rows', 'When a row is added to a database, add a follow-up task.', { type: 'row_added' }, [{ type: 'create_task', title: 'Follow up: {{trigger.title}}', due: '+2d' }]],
        ['Log new pages', 'Keep a running list of new pages in a file.', { type: 'page_created' }, [{ type: 'write_file', name: 'new-pages.md', content: '- {{date}} {{time}}: {{trigger.title}}\n', append: true }]],
        ['Ping a web address', 'Call a URL every hour and keep the answer in a file (only continue if it answered).', { type: 'schedule', every: 'hour', time: '09:00' }, [{ type: 'http', url: 'https://example.com', method: 'GET' }, { type: 'condition', left: '{{prev}}', op: 'not_empty', right: '' }, { type: 'write_file', name: 'ping.log', content: '{{date}} {{time}} ok\n', append: true }]]
    ];
    function gallery() {
        UI.modal('Workflow examples', h('div', { class: 'tgrid' }, EXAMPLES.map((e) => h('button', { class: 'tcard2', onclick: () => { try { const dbs = Object.values(FB.pages()).filter((p) => p.type === 'database' && !p.trashed); const trig = Object.assign({}, e[2]); if (/^row_/.test(trig.type)) { trig.db = (dbs[0] || {}).id; if (!trig.db) return UI.toast('Create a database first, then pick this example.', { bad: true }); } const w = FB.saveWorkflow({ name: e[0], description: e[1], enabled: false, trigger: WA().cleanTrigger(trig), steps: WA().cleanSteps(JSON.parse(JSON.stringify(e[3]))) }); document.querySelectorAll('.backdrop').forEach((x) => x.remove()); UI.toast('Added "' + e[0] + '". It is off until you turn it on.'); editor(w); } catch (err) { UI.toast(err.message, { bad: true }); } } }, h('span', { class: 'ti' }, ico('workflow')), h('b', { text: e[0] }), h('small', { text: e[1] })))), { wide: true });
    }
    UI.workflowsView = function () {
        const el = h('div', { class: 'screen wfs' });
        const draw = () => {
            el.textContent = '';
            const list = FB.workflows();
            el.append(h('div', { class: 'scrhead' }, h('div', {}, h('h1', { text: 'Workflows' }), h('p', { class: 'muted', text: 'Automations that run on a schedule or when something changes.' })), h('div', { class: 'row gap' },
                h('button', { class: 'btn', onclick: () => gallery() }, ico('layout-grid'), 'Browse examples'), h('button', { class: 'btn pri', onclick: () => editor() }, ico('plus'), 'New workflow'))));
            if (!list.length) el.append(h('div', { class: 'empty' }, h('img', { class: 'bunmark', src: 'brand/assets/bun-orange.svg', width: 84, height: 69, alt: 'Bun' }), h('p', { text: 'No workflows yet.' }), h('p', { class: 'muted', text: 'Try: every weekday at 9 create a task to check email, or when a row is added to People, make a follow-up task.' })));
            el.append(h('div', { class: 'wfgrid' }, list.map((w) => {
                const on = w.enabled !== false;
                const sw = h('button', { class: 'switch' + (on ? ' on' : ''), role: 'switch', 'aria-checked': String(on), 'aria-label': 'Enabled', title: on ? 'Turn off' : 'Turn on', onclick: () => { w.enabled = !on; FB.saveWorkflow(w); } }, h('i'));
                const last = w.runs && w.runs[0];
                return h('div', { class: 'wfc' + (on ? '' : ' off') },
                    h('div', { class: 'wfh' }, ico('workflow'), h('b', { text: w.name }), h('span', { class: 'grow' }), sw),
                    w.description ? h('p', { class: 'muted', text: w.description }) : null,
                    h('div', { class: 'wft' }, ico(w.trigger.type === 'schedule' ? 'clock' : w.trigger.type === 'manual' ? 'hand' : 'zap'), WA().triggerText(w.trigger), w.trigger.type === 'schedule' && on && w.nextRun ? h('small', { text: ' · next ' + new Date(w.nextRun).toLocaleString(undefined, { weekday: 'short', hour: '2-digit', minute: '2-digit' }) }) : null),
                    h('ol', { class: 'wfsteps' }, w.steps.map((s) => h('li', { text: stepSummary(s) }))),
                    last ? h('button', { class: 'wflast ' + (last.ok ? 'ok' : 'bad'), onclick: () => logView(w) }, ico(last.ok ? 'check' : 'alert-triangle'), 'Last run ' + UI.ago(last.at) + (last.ok ? '' : ' failed')) : h('span', { class: 'muted sm', text: 'Never run' }),
                    h('div', { class: 'row gap end' }, h('button', { class: 'btn sm', onclick: async (e) => { e.currentTarget.disabled = true; const r = await WA().run(w, { by: 'manual' }); UI.toast(r.ok ? 'Ran "' + w.name + '"!' : 'A step failed: ' + (r.log.find((l) => !l.ok) || {}).text, { bad: !r.ok }); } }, ico('play'), 'Run now'), h('button', { class: 'btn sm', onclick: () => editor(w) }, ico('pencil'), 'Edit'), h('button', { class: 'btn sm danger', onclick: async () => { if (await UI.confirm('Delete "' + w.name + '"?', 'This workflow will be removed.', 'Delete', true)) FB.deleteWorkflow(w.id); } }, ico('trash'))));
            })));
        };
        draw();
        const off = FB.subscribe((k) => { if (!el.isConnected) { if (el._seen) off(); return; } el._seen = true; if (k === 'workflow' || k === 'restore') draw(); });
        return el;
    };
})(typeof window !== 'undefined' ? window : globalThis);
