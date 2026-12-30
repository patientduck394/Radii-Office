/* Flowbin tools (Unlicense / CC0): every action the AI can take, described for Claude's tool calling AND runnable by workflows.
   run(name, input) always returns a plain object; { error } when something is wrong, so the AI can read the problem and try again. */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    const clip = (s, n) => { s = String(s == null ? '' : s); return s.length > n ? s.slice(0, n) + '\n... (cut, ' + (s.length - n) + ' more characters; read again with a smaller part if you need it)' : s; };
    const pageInfo = (p) => ({ id: p.id, title: p.title, type: p.type, icon: p.icon || undefined, parent: p.parent || undefined, rows: p.type === 'database' ? p.rows.length : undefined, updated: new Date(p.updated).toISOString() });
    const tree = (parent, depth) => FB.children(parent).map((p) => Object.assign(pageInfo(p), depth > 1 ? { children: tree(p.id, depth - 1) } : {}));
    const need = (v, what) => { if (v == null || v === '') throw new Error('Missing ' + what); return v; };
    const dbFor = (ref) => { const d = FB.findDb(need(ref, 'database')); if (!d) throw new Error('No database found for "' + ref + '". Use list_pages or search to find its id.'); return d; };
    const pageFor = (ref) => { const p = FB.findPage(need(ref, 'page')); if (!p) throw new Error('No page found for "' + ref + '". Use list_pages or search to find its id.'); return p; };
    const roomFor = (ref) => { const p = FB.findPage(need(ref, 'room')); if (!p || p.type !== 'chat') throw new Error('No chat room found for "' + ref + '". Use list_chats to see the rooms.'); return p; };
    const rowsOut = (db, rows, limit) => ({ database: db.title, id: db.id, total: rows.length, properties: db.props.map((p) => p.name), rows: rows.slice(0, limit || 50).map((r) => FB.rowToObject(db, r)) });

    const PROP = { type: 'object', properties: { name: { type: 'string' }, type: { type: 'string', enum: FB.PROP_TYPES.filter((t) => t !== 'title') }, options: { type: 'array', items: { type: 'string' }, description: 'For select, multi and status properties' }, expr: { type: 'string', description: 'For formula properties: for example {Value} * 2 or if({Stage} == "Done", "Shipped", "Open")' }, relation_db: { type: 'string', description: 'For relation properties: the database (title or id) the rows link to' }, rollup: { type: 'object', description: 'For rollup properties: { relation: name of a relation column, target: column of the linked database, fn: count|sum|avg|min|max|list|percent }' } }, required: ['name', 'type'] };
    const FILTER = { type: 'object', properties: { prop: { type: 'string', description: 'Property name' }, op: { type: 'string', enum: ['contains', 'not_contains', 'is', 'is_not', 'gt', 'lt', 'gte', 'lte', 'before', 'after', 'on', 'empty', 'not_empty', 'checked', 'unchecked'] }, value: { description: 'Value to compare (dates can be 2026-12-25, today, tomorrow, +3d)' } }, required: ['prop', 'op'] };
    const SORT = { type: 'object', properties: { prop: { type: 'string' }, dir: { type: 'string', enum: ['asc', 'desc'] } }, required: ['prop'] };

    const DEFS = [
        { name: 'get_overview', description: 'Start here when you do not know the workspace. Returns today\'s date, the page tree (two levels), every database with its properties, the files, the workflows and the open tasks.', input_schema: { type: 'object', properties: {} } },
        { name: 'search', description: 'Search page titles and text, database rows and files. Returns the best matches with ids.', input_schema: { type: 'object', properties: { query: { type: 'string' }, limit: { type: 'integer' } }, required: ['query'] } },
        { name: 'list_pages', description: 'List the pages under a parent (or the top level). Set depth to 2 or 3 to see nested pages.', input_schema: { type: 'object', properties: { parent: { type: 'string', description: 'Page id or title; leave out for the top level' }, depth: { type: 'integer' } } } },
        { name: 'read_page', description: 'Read a page (its Keydown text and child pages) or a database (properties, views and rows). Pass an id or a title.', input_schema: { type: 'object', properties: { page: { type: 'string' }, max_chars: { type: 'integer', description: 'Default 12000' } }, required: ['page'] } },
        { name: 'create_page', description: 'Create a page. The body is Keydown text (headings with #, **bold**, - lists, - [ ] checklists, ::callout blocks, | tables |, [[Page title]] links to other pages). Returns the new id.', input_schema: { type: 'object', properties: { title: { type: 'string' }, body: { type: 'string' }, parent: { type: 'string', description: 'Parent page id or title' }, icon: { type: 'string', description: 'A Vadivam icon name like file, star, rocket, calendar-days, target' } }, required: ['title'] } },
        { name: 'update_page', description: 'Change a page\'s title, icon or whole body (the body is REPLACED; to add to the end use append_to_page, to edit one passage use replace_in_page).', input_schema: { type: 'object', properties: { page: { type: 'string' }, title: { type: 'string' }, body: { type: 'string' }, icon: { type: 'string' }, favorite: { type: 'boolean' }, tags: { type: 'array', items: { type: 'string' }, description: 'Lowercase tags for the page' } }, required: ['page'] } },
        { name: 'append_to_page', description: 'Add Keydown text to the end of a page (or to the start with position "start").', input_schema: { type: 'object', properties: { page: { type: 'string' }, text: { type: 'string' }, position: { type: 'string', enum: ['end', 'start'] } }, required: ['page', 'text'] } },
        { name: 'replace_in_page', description: 'Replace an exact passage of text in a page body with new text. Fails (and says so) when the passage is not found exactly once, unless all is true.', input_schema: { type: 'object', properties: { page: { type: 'string' }, find: { type: 'string' }, replace: { type: 'string' }, all: { type: 'boolean' } }, required: ['page', 'find', 'replace'] } },
        { name: 'move_page', description: 'Move a page (or database) under another page, or to the top level when parent is empty.', input_schema: { type: 'object', properties: { page: { type: 'string' }, parent: { type: 'string' } }, required: ['page'] } },
        { name: 'delete_page', description: 'Move a page (and its child pages) to the Trash. It can be restored from the Trash.', input_schema: { type: 'object', properties: { page: { type: 'string' } }, required: ['page'] } },
        { name: 'create_database', description: 'Create a database (a table that can also show as a board, list or calendar). The first column "Name" always exists. Optionally add rows right away as objects keyed by property name.', input_schema: { type: 'object', properties: { title: { type: 'string' }, parent: { type: 'string' }, icon: { type: 'string' }, properties: { type: 'array', items: PROP }, rows: { type: 'array', items: { type: 'object' } } }, required: ['title'] } },
        { name: 'add_property', description: 'Add a column to a database. A formula column computes a value from the other columns (give expr).', input_schema: { type: 'object', properties: { database: { type: 'string' }, name: { type: 'string' }, type: PROP.properties.type, options: PROP.properties.options, expr: PROP.properties.expr, relation_db: PROP.properties.relation_db, rollup: PROP.properties.rollup }, required: ['database', 'name', 'type'] } },
        { name: 'add_rows', description: 'Add rows to a database. Each row is an object keyed by property name ("Name" is the title). Select values that do not exist yet are created. A row can have "_body" (Keydown text for its own page).', input_schema: { type: 'object', properties: { database: { type: 'string' }, rows: { type: 'array', items: { type: 'object' } } }, required: ['database', 'rows'] } },
        { name: 'query_database', description: 'Read rows of a database with optional filters and sorting.', input_schema: { type: 'object', properties: { database: { type: 'string' }, filters: { type: 'array', items: FILTER }, sorts: { type: 'array', items: SORT }, search: { type: 'string' }, limit: { type: 'integer' } }, required: ['database'] } },
        { name: 'update_rows', description: 'Change rows. Give row ids (from query_database) OR filters to pick the rows; "set" is an object keyed by property name.', input_schema: { type: 'object', properties: { database: { type: 'string' }, rows: { type: 'array', items: { type: 'string' } }, filters: { type: 'array', items: FILTER }, set: { type: 'object' } }, required: ['database', 'set'] } },
        { name: 'delete_rows', description: 'Delete rows from a database by row id.', input_schema: { type: 'object', properties: { database: { type: 'string' }, rows: { type: 'array', items: { type: 'string' } } }, required: ['database', 'rows'] } },
        { name: 'create_task', description: 'Add a task to the built-in Tasks database (due can be 2026-12-25, today, tomorrow, +3d, friday).', input_schema: { type: 'object', properties: { title: { type: 'string' }, due: { type: 'string' }, priority: { type: 'string', enum: ['Low', 'Medium', 'High'] }, project: { type: 'string' }, notes: { type: 'string' } }, required: ['title'] } },
        { name: 'list_tasks', description: 'List tasks from the Tasks database. status: open (default), done or all; due: overdue, today, week or all.', input_schema: { type: 'object', properties: { status: { type: 'string', enum: ['open', 'done', 'all'] }, due: { type: 'string', enum: ['overdue', 'today', 'week', 'all'] } } } },
        { name: 'complete_task', description: 'Mark a task done by its row id or by (part of) its title.', input_schema: { type: 'object', properties: { task: { type: 'string' } }, required: ['task'] } },
        { name: 'write_file', description: 'Create or overwrite a file in the workspace Files area (the person can download it or save it to their computer). Use the right extension: .kd (Keydown), .md, .txt, .csv, .json, .html, .css, .js, .svg. Folders are written like notes/ideas.md. append:true adds to the end instead.', input_schema: { type: 'object', properties: { name: { type: 'string' }, content: { type: 'string' }, append: { type: 'boolean' } }, required: ['name', 'content'] } },
        { name: 'read_file', description: 'Read a file from the Files area by name or id.', input_schema: { type: 'object', properties: { name: { type: 'string' }, max_chars: { type: 'integer' } }, required: ['name'] } },
        { name: 'list_files', description: 'List the files in the Files area.', input_schema: { type: 'object', properties: {} } },
        { name: 'delete_file', description: 'Delete a file from the Files area.', input_schema: { type: 'object', properties: { name: { type: 'string' } }, required: ['name'] } },
        { name: 'import_file_as_page', description: 'Turn a .kd/.md/.txt file into a page, or a .csv file into a database.', input_schema: { type: 'object', properties: { name: { type: 'string' }, parent: { type: 'string' } }, required: ['name'] } },
        { name: 'export_page_to_file', description: 'Save a page as a .kd file, or a database as a .csv file, in the Files area.', input_schema: { type: 'object', properties: { page: { type: 'string' }, name: { type: 'string' } }, required: ['page'] } },
        { name: 'add_comment', description: 'Add a comment to a page for the team. Mention people or agents with @username.', input_schema: { type: 'object', properties: { page: { type: 'string' }, text: { type: 'string' } }, required: ['page', 'text'] } },
        { name: 'list_comments', description: 'List the comments on a page.', input_schema: { type: 'object', properties: { page: { type: 'string' } }, required: ['page'] } },
        { name: 'list_chats', description: 'List the team chat rooms with how many messages each has.', input_schema: { type: 'object', properties: {} } },
        { name: 'create_chat_room', description: 'Create a team chat room (a page of type chat).', input_schema: { type: 'object', properties: { title: { type: 'string' }, parent: { type: 'string' } }, required: ['title'] } },
        { name: 'post_message', description: 'Post a message in a team chat room. Mention people or agents with @username.', input_schema: { type: 'object', properties: { room: { type: 'string', description: 'Room id or title' }, text: { type: 'string' } }, required: ['room', 'text'] } },
        { name: 'read_messages', description: 'Read the latest messages of a team chat room (oldest first).', input_schema: { type: 'object', properties: { room: { type: 'string' }, limit: { type: 'number' } }, required: ['room'] } },
        { name: 'list_workflows', description: 'List the workflows (automations) with their triggers, steps and last run.', input_schema: { type: 'object', properties: {} } },
        { name: 'create_workflow', description: 'Create (or, with an id, replace) a workflow. trigger.type: manual | schedule (needs every: hour/day/weekday/week/month and time "09:00", and for week a day like "monday") | row_added | row_changed (need db) | page_created. Steps run in order and can use {{date}} {{time}} {{weekday}} {{prev}} {{trigger.title}} {{trigger.<Property>}}. Step types: create_page{title,body,parent,icon} add_row{db,cells} update_rows{db,filters,set} create_task{title,due,priority,project} append_to_page{page,text} write_file{name,content,append} notify{text} http{url,method,headers,body} (an https request, the answer becomes {{prev}}) condition{left,op,right} (op: contains, equals, not_equals, empty, not_empty, gt, lt; when false the workflow stops) wait{seconds up to 20}.', input_schema: { type: 'object', properties: { id: { type: 'string' }, name: { type: 'string' }, description: { type: 'string' }, enabled: { type: 'boolean' }, trigger: { type: 'object' }, steps: { type: 'array', items: { type: 'object' } } }, required: ['name', 'trigger', 'steps'] } },
        { name: 'run_workflow', description: 'Run a workflow now (by id or name).', input_schema: { type: 'object', properties: { workflow: { type: 'string' } }, required: ['workflow'] } },
        { name: 'delete_workflow', description: 'Delete a workflow.', input_schema: { type: 'object', properties: { workflow: { type: 'string' } }, required: ['workflow'] } }
    ];
    const DESTRUCTIVE = new Set(['delete_page', 'delete_rows', 'delete_file', 'delete_workflow']);

    const IMPL = {
        get_overview() {
            const dbs = Object.values(FB.pages()).filter((p) => p.type === 'database' && !p.trashed);
            const open = FB.ensureTasks().rows.filter((r) => r.cells[FB.ensureTasks().props.find((p) => p.name === 'Status').id] !== 'Done');
            return { today: FB.today(), weekday: new Date().toLocaleDateString('en-US', { weekday: 'long' }), pages: tree(null, 2), databases: dbs.map((d) => ({ id: d.id, title: d.title, rows: d.rows.length, properties: d.props.map((p) => p.name + ' (' + p.type + (p.options ? ': ' + p.options.map((o) => o.name).join('/') : '') + ')') })), files: FB.listFiles().map((f) => f.name), workflows: FB.workflows().map((w) => ({ id: w.id, name: w.name, enabled: w.enabled !== false, trigger: w.trigger.type })), open_tasks: open.length };
        },
        search(i) { return { results: FB.search(need(i.query, 'query'), i.limit || 15) }; },
        list_pages(i) { const p = i.parent ? pageFor(i.parent) : null; return { parent: p ? p.title : 'top level', pages: tree(p ? p.id : null, i.depth || 1) }; },
        read_page(i) {
            const p = pageFor(i.page); const max = i.max_chars || 12000;
            if (p.type === 'database') return { id: p.id, title: p.title, type: 'database', properties: p.props.map((x) => ({ name: x.name, type: x.type, options: x.options ? x.options.map((o) => o.name) : undefined })), views: p.views.map((v) => v.name + ' (' + v.type + ')'), body: clip(p.body, 2000), row_count: p.rows.length, rows: p.rows.slice(0, 60).map((r) => FB.rowToObject(p, r)) };
            return { id: p.id, title: p.title, type: 'page', icon: p.icon || undefined, parent: p.parent ? FB.get(p.parent).title : undefined, body: clip(p.body, max), children: FB.children(p.id).map(pageInfo), backlinks: FB.backlinks(p.id).map((b) => b.title) };
        },
        create_page(i) { const par = i.parent ? pageFor(i.parent) : null; const p = FB.createPage({ title: need(i.title, 'title'), body: i.body, parent: par && par.id, icon: i.icon, by: 'ai' }); return { id: p.id, title: p.title, created: true }; },
        update_page(i) {
            const p = pageFor(i.page); const patch = {}; for (const k of ['title', 'body', 'icon', 'favorite', 'tags']) if (i[k] !== undefined) patch[k] = i[k];
            if (!Object.keys(patch).length) throw new Error('Nothing to change: give title, body, icon or favorite');
            FB.updatePage(p.id, patch); return { id: p.id, title: FB.get(p.id).title, updated: Object.keys(patch) };
        },
        append_to_page(i) { const p = pageFor(i.page); const t = String(need(i.text, 'text')); FB.updatePage(p.id, { body: i.position === 'start' ? t + (p.body ? '\n\n' + p.body : '') : (p.body ? p.body.replace(/\s+$/, '') + '\n\n' : '') + t }); return { id: p.id, title: p.title, appended: t.length }; },
        replace_in_page(i) {
            const p = pageFor(i.page); const f = String(need(i.find, 'find')); const n = p.body.split(f).length - 1;
            if (!n) throw new Error('That passage was not found in "' + p.title + '". Read the page again and copy the text exactly.');
            if (n > 1 && !i.all) throw new Error('That passage appears ' + n + ' times; make it longer so it is unique, or set all: true.');
            FB.updatePage(p.id, { body: p.body.split(f).join(String(i.replace == null ? '' : i.replace)) }); return { id: p.id, replaced: n };
        },
        move_page(i) { const p = pageFor(i.page); const par = i.parent ? pageFor(i.parent) : null; FB.movePage(p.id, par && par.id); return { id: p.id, moved_to: par ? par.title : 'top level' }; },
        delete_page(i) { const p = pageFor(i.page); FB.trashPage(p.id); return { trashed: p.title, note: 'It is in the Trash and can be restored.' }; },
        create_database(i) { const par = i.parent ? pageFor(i.parent) : null; const d = FB.createDatabase({ title: need(i.title, 'title'), parent: par && par.id, icon: i.icon, properties: i.properties, rows: i.rows, by: 'ai' }); return { id: d.id, title: d.title, properties: d.props.map((p) => p.name), rows: d.rows.length, views: d.views.map((v) => v.name) }; },
        add_property(i) { const d = dbFor(i.database); const spec = { name: i.name, type: i.type, options: i.options, expr: i.expr }; if (i.type === 'relation') { const td = dbFor(i.relation_db); spec.db = td.id; } if (i.type === 'rollup' && i.rollup) { const rel = FB.propBy(d, i.rollup.relation); if (!rel || rel.type !== 'relation') throw new Error('rollup.relation must name a relation column of this database'); const td = FB.get(rel.db); const tp = td && FB.propBy(td, i.rollup.target); spec.rel = rel.id; spec.target = tp ? tp.id : ''; spec.fn = i.rollup.fn; } const p = FB.addProp(d.id, spec); return { added: p.name, type: p.type }; },
        add_rows(i) { const d = dbFor(i.database); const rows = FB.addRows(d.id, need(i.rows, 'rows')); return { database: d.title, added: rows.length, ids: rows.map((r) => r.id) }; },
        query_database(i) { const d = dbFor(i.database); return rowsOut(d, FB.query(d.id, { filters: i.filters, sorts: i.sorts, search: i.search }), i.limit || 50); },
        update_rows(i) {
            const d = dbFor(i.database); let rows;
            if (i.rows && i.rows.length) rows = d.rows.filter((r) => i.rows.includes(r.id)); else if (i.filters && i.filters.length) rows = FB.query(d.id, { filters: i.filters }); else throw new Error('Give row ids or filters to choose the rows');
            rows.forEach((r) => FB.updateRow(d.id, r.id, i.set, true)); FB.changed('db-rows', d.id); return { database: d.title, updated: rows.length };
        },
        delete_rows(i) { const d = dbFor(i.database); return { deleted: FB.deleteRows(d.id, i.rows || []) }; },
        create_task(i) {
            const d = FB.ensureTasks(); const cells = { Name: need(i.title, 'title') };
            if (i.due) cells.Due = i.due; if (i.priority) cells.Priority = i.priority; if (i.project) cells.Project = i.project;
            const r = FB.addRows(d.id, [Object.assign(cells, i.notes ? { _body: i.notes } : {})])[0]; return { task: i.title, id: r.id, due: r.cells[d.props.find((p) => p.name === 'Due').id] || undefined };
        },
        list_tasks(i) {
            const d = FB.ensureTasks(); const st = i.status || 'open'; const filters = [];
            if (st === 'open') filters.push({ prop: 'Status', op: 'is_not', value: 'Done' }); else if (st === 'done') filters.push({ prop: 'Status', op: 'is', value: 'Done' });
            const t = FB.today(); const wk = FB.parseDate('+7d');
            if (i.due === 'overdue') filters.push({ prop: 'Due', op: 'before', value: t }); else if (i.due === 'today') filters.push({ prop: 'Due', op: 'on', value: t }); else if (i.due === 'week') { filters.push({ prop: 'Due', op: 'gte', value: t }); filters.push({ prop: 'Due', op: 'lte', value: wk }); }
            return rowsOut(d, FB.query(d.id, { filters, sorts: [{ prop: 'Due', dir: 'asc' }] }), 100);
        },
        complete_task(i) {
            const d = FB.ensureTasks(); const q = String(need(i.task, 'task')).toLowerCase();
            const r = d.rows.find((x) => x.id === i.task) || d.rows.find((x) => String(x.cells.title).toLowerCase() === q) || d.rows.find((x) => String(x.cells.title).toLowerCase().includes(q));
            if (!r) throw new Error('No task matches "' + i.task + '"'); FB.updateRow(d.id, r.id, { Status: 'Done' }); return { done: r.cells.title };
        },
        write_file(i) { const r = FB.writeFile(need(i.name, 'name'), i.content == null ? '' : i.content, { append: i.append, by: 'ai' }); return { file: r.file.name, id: r.file.id, created: r.created, size: r.file.content.length }; },
        read_file(i) { const f = FB.findFile(need(i.name, 'name')); if (!f) throw new Error('No file named ' + i.name); return { name: f.name, content: clip(f.content, i.max_chars || 12000) }; },
        list_files() { return { files: FB.listFiles().map((f) => ({ name: f.name, size: f.content.length, updated: new Date(f.updated).toISOString() })) }; },
        delete_file(i) { return { deleted: FB.deleteFile(need(i.name, 'name')) }; },
        import_file_as_page(i) {
            const f = FB.findFile(need(i.name, 'name')); if (!f) throw new Error('No file named ' + i.name); const par = i.parent ? pageFor(i.parent) : null; const base = f.name.replace(/^.*\//, '').replace(/\.[^.]+$/, '');
            if (FB.extOf(f.name) === 'csv') { const d = FB.fromCSV(base, f.content, par && par.id); return { id: d.id, type: 'database', rows: d.rows.length }; }
            const p = FB.createPage({ title: base, body: f.content, parent: par && par.id, by: 'ai' }); return { id: p.id, type: 'page' };
        },
        export_page_to_file(i) {
            const p = pageFor(i.page); const isDb = p.type === 'database'; const name = i.name || p.title.replace(/[^\w .-]+/g, '').trim() + (isDb ? '.csv' : '.kd');
            const r = FB.writeFile(name, isDb ? FB.toCSV(p) : '# ' + p.title + '\n\n' + p.body, { by: 'ai' }); return { file: r.file.name };
        },
        add_comment(i) { const p = pageFor(i.page); const c = FB.addComment({ page: p.id, text: need(i.text, 'text') }); return { id: c.id, page: p.title, mentions: c.mentions }; },
        list_chats() { return { rooms: Object.values(FB.pages()).filter((p) => p.type === 'chat' && !p.trashed).map((p) => ({ id: p.id, title: p.title, messages: FB.messagesOf(p.id).length })) }; },
        create_chat_room(i) { const p = FB.createPage({ type: 'chat', title: need(i.title, 'title'), parent: i.parent ? pageFor(i.parent).id : null, icon: 'message-square' }); return { id: p.id, title: p.title }; },
        post_message(i) { const room = roomFor(i.room); const m = FB.sendMessage({ page: room.id, text: need(i.text, 'text') }); return { id: m.id, room: room.title, mentions: m.mentions }; },
        read_messages(i) { const room = roomFor(i.room); const all = FB.messagesOf(room.id); return { room: room.title, messages: all.slice(-Math.max(1, Math.min(200, Number(i.limit) || 40))).map((m) => ({ id: m.id, by: m.by.n, text: m.text, at: new Date(m.at).toISOString() })) }; },
        list_comments(i) { const p = pageFor(i.page); return { page: p.title, comments: FB.commentsOf(p.id).map((c) => ({ id: c.id, by: c.by.n, text: c.text, resolved: c.resolved, at: new Date(c.at).toISOString() })) }; },
        list_workflows() { return { workflows: FB.workflows().map((w) => ({ id: w.id, name: w.name, description: w.description, enabled: w.enabled !== false, trigger: w.trigger, steps: w.steps.map((s) => s.type), last_run: w.runs && w.runs[0] ? new Date(w.runs[0].at).toISOString() + (w.runs[0].ok ? ' ok' : ' failed') : 'never' })) }; },
        create_workflow(i) {
            const old = i.id && FB.ws().workflows[i.id];
            const w = FB.saveWorkflow(Object.assign(old || {}, { id: old ? old.id : undefined, name: need(i.name, 'name'), description: i.description || '', enabled: i.enabled !== false, trigger: FB.workflowsApi.cleanTrigger(i.trigger), steps: FB.workflowsApi.cleanSteps(i.steps), by: 'ai' }));
            return { id: w.id, name: w.name, trigger: w.trigger, steps: w.steps.length };
        },
        async run_workflow(i) { const w = FB.workflowsApi.find(i.workflow); if (!w) throw new Error('No workflow "' + i.workflow + '"'); const r = await FB.workflowsApi.run(w, { by: 'ai-run', depth: (i._depth || 0) + 1 }); return { workflow: w.name, ok: r.ok, log: r.log }; },
        delete_workflow(i) { const w = FB.workflowsApi.find(i.workflow); if (!w) throw new Error('No workflow "' + i.workflow + '"'); FB.deleteWorkflow(w.id); return { deleted: w.name }; }
    };

    // what each call looks like on a card in the chat: [icon, one line, id of a page to open]
    function describe(name, i, out) {
        i = i || {}; out = out || {};
        const o = out.id && FB.get(out.id) ? out.id : null;
        const m = {
            get_overview: ['compass', 'Looked around the workspace'], search: ['search', 'Searched for "' + (i.query || '') + '"'], list_pages: ['layout-list', 'Listed pages'], read_page: ['book-open', 'Read ' + (out.title || i.page || 'a page')],
            create_page: ['file-plus', 'Created page "' + (out.title || i.title) + '"', o], update_page: ['pencil', 'Edited "' + (out.title || i.page) + '"', o], append_to_page: ['pencil', 'Added to "' + (out.title || i.page) + '"', o], replace_in_page: ['pencil', 'Changed text in "' + (i.page || '') + '"', o],
            move_page: ['folder', 'Moved "' + (i.page || '') + '"'], delete_page: ['trash', 'Moved "' + (out.trashed || i.page) + '" to the Trash'], create_database: ['database', 'Created database "' + (out.title || i.title) + '" with ' + (out.rows || 0) + ' rows', o], add_property: ['plus', 'Added column "' + (i.name || '') + '"'],
            add_rows: ['plus', 'Added ' + (out.added || 0) + ' rows to "' + (out.database || i.database) + '"'], query_database: ['table', 'Read ' + (out.total != null ? out.total : '') + ' rows from "' + (out.database || i.database) + '"'], update_rows: ['pencil', 'Updated ' + (out.updated || 0) + ' rows'], delete_rows: ['trash', 'Deleted ' + (out.deleted || 0) + ' rows'],
            create_task: ['list-checks', 'Added task "' + (i.title || '') + '"' + (out.due ? ' (due ' + out.due + ')' : '')], list_tasks: ['list-checks', 'Looked at tasks'], complete_task: ['check', 'Finished task "' + (out.done || i.task) + '"'],
            write_file: ['file', (out.created ? 'Wrote file ' : 'Updated file ') + (out.file || i.name)], read_file: ['file', 'Read file ' + (i.name || '')], list_files: ['folder', 'Listed files'], delete_file: ['trash', 'Deleted file ' + (i.name || '')], import_file_as_page: ['file-plus', 'Imported ' + (i.name || ''), o], export_page_to_file: ['download', 'Exported to ' + (out.file || '')],
            list_chats: ['message-square', 'Listed chat rooms'], create_chat_room: ['message-square', 'Created chat room "' + (i.title || '') + '"'], post_message: ['message-square', 'Posted in "' + (out.room || i.room) + '"'], read_messages: ['message-square', 'Read chat'],
            add_comment: ['message-square', 'Commented on "' + (out.page || i.page) + '"'], list_comments: ['message-square', 'Read comments'],
            list_workflows: ['workflow', 'Looked at workflows'], create_workflow: ['workflow', 'Saved workflow "' + (out.name || i.name) + '"'], run_workflow: ['play', 'Ran workflow "' + (out.workflow || i.workflow) + '"'], delete_workflow: ['trash', 'Deleted workflow "' + (out.deleted || i.workflow) + '"']
        };
        return m[name] || ['zap', name];
    }

    async function run(name, input) {
        const f = IMPL[name];
        if (!f) return { error: 'Unknown tool ' + name };
        try { return await f(input || {}); } catch (e) { return { error: e.message || String(e) }; }
    }
    FB.tools = { defs: DEFS, run, describe, DESTRUCTIVE, clip };
})(typeof window !== 'undefined' ? window : globalThis);
