/* Flowbin starter workspace and templates (Unlicense / CC0). */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    FB.notify = FB.notify || ((t) => { try { console.log('[Flowbin]', t); } catch (e) { /* fine */ } });

    FB.seed = function () {
        const tasks = FB.ensureTasks();
        const welcome = FB.createPage({ title: 'Welcome to Flowbin', icon: 'sparkles', body:
`# Welcome to Flowbin!

Flowbin is your workspace for notes, projects and plans, with an **AI assistant** that can do the organizing for you.

::tip Try the assistant
Press **Ctrl+J** (or the sparkle button) and say something like: *"Set up a workspace for planning my product launch"* or *"Turn these meeting notes into tasks."*
::end

## What you can do here

- **Pages** are written in Keydown, so every Radii chip, callout and block works. Type \`/\` for the block menu.
- **Databases** show the same rows as a table, a board, a list or a calendar.
- **Tasks** collect everything with a due date in Today.
- **Workflows** repeat work for you, on a schedule or when something changes.
- **Files** hold anything you or the AI write: .kd, .md, .csv, .json, .html and more.

## Your tasks

::flowbin-db{${tasks.id}}

## Quick start

**First steps**

- [ ] Add your Claude API key in Settings > AI
- [ ] Ask the assistant to set up a project
- [ ] Make a workflow that plans your week every Monday
` });
        FB.addRows(tasks.id, [{ Name: 'Say hello to Flowbin', Due: 'today', Priority: 'Low', Project: 'Getting started' }, { Name: 'Plan this week', Due: '+1d', Priority: 'Medium', Project: 'Getting started' }]);
        FB.updatePage(welcome.id, { favorite: true });
        const ws = FB.ws(); ws.settings.welcome = welcome.id;
        FB.saveWorkflow({ name: 'Plan my week', description: 'Every Monday morning the AI looks at your open tasks and writes a plan page.', enabled: false, trigger: { type: 'schedule', every: 'week', day: 'monday', time: '08:30' }, steps: [{ type: 'ai', prompt: 'Look at my open tasks and projects. Create a page called "Week of {{date}}" with a short plan for the week: top 3 priorities, what is overdue, and a day-by-day outline. Link tasks with checklists.' }] });
    };

    const T = (id, name, icon, desc, make) => ({ id, name, icon, desc, make });
    FB.TEMPLATES = [
        T('meeting', 'Meeting notes', 'users', 'Agenda, notes, decisions and action items', (parent) => FB.createPage({ parent, title: 'Meeting notes: {{date}}'.replace('{{date}}', FB.today()), icon: 'users', body: '::banner Meeting notes | ' + FB.today() + ' | blue\n\n**Attendees:** \n\n## Agenda\n\n::agenda\n- 00:00 Check-in (5 min)\n- 00:05 Main topic (20 min)\n- 00:25 Next steps (5 min)\n::end\n\n## Notes\n\n- \n\n## Decisions\n\n- \n\n**Action items**\n\n- [ ] \n' })),
        T('project', 'Project plan', 'rocket', 'Goal, milestones, risks and a task board', (parent) => {
            const p = FB.createPage({ parent, title: 'New project', icon: 'rocket', body: '# New project\n\n::note Goal\nWhat does done look like?\n::end\n\n## Milestones\n\n- [ ] Kickoff\n- [ ] First draft\n- [ ] Review\n- [ ] Launch\n\n## Risks\n\n::proscons Risks and mitigations\n- Risk: \n+ Plan: \n::end\n\n## Tasks\n\n' });
            const t = FB.ensureTasks(); FB.updatePage(p.id, { body: p.body + '::flowbin-db{' + t.id + '}\n' }); return p;
        }),
        T('weekly', 'Weekly plan', 'calendar-days', 'Top priorities and a day-by-day outline', (parent) => FB.createPage({ parent, title: 'Week of ' + FB.today(), icon: 'calendar-days', body: '# Week of ' + FB.today() + '\n\n::tip Top 3 priorities\n1. \n2. \n3. \n::end\n\n## Monday\n- \n\n## Tuesday\n- \n\n## Wednesday\n- \n\n## Thursday\n- \n\n## Friday\n- \n\n## Review\n\nWhat went well, what to change:\n' })),
        T('journal', 'Daily journal', 'notebook', 'Gratitude, highlights and tomorrow', (parent) => FB.createPage({ parent, title: 'Journal: ' + FB.today(), icon: 'notebook', body: '# ' + FB.today() + '\n\n**Mood:** \n\n## Highlights\n- \n\n## Grateful for\n- \n\n## Tomorrow\n- [ ] \n' })),
        T('wiki', 'Team wiki', 'book-open', 'A home page with links and a how-to section', (parent) => FB.createPage({ parent, title: 'Team wiki', icon: 'book-open', body: '# Team wiki\n\nStart here. Link pages with [[double brackets]].\n\n::cards 3 Sections\n- Onboarding - Everything a new person needs\n- Processes - How we do things\n- Reference - Links, tools and accounts\n::end\n\n::toc 2 Contents\n' })),
        T('crm', 'People / CRM', 'users', 'A database of contacts with stages', (parent) => FB.createDatabase({ parent, title: 'People', icon: 'users', properties: [{ name: 'Name', type: 'title' }, { name: 'Stage', type: 'status', options: [{ name: 'Lead', color: 'gray' }, { name: 'Talking', color: 'blue' }, { name: 'Customer', color: 'green' }, { name: 'Lost', color: 'red' }] }, { name: 'Company', type: 'text' }, { name: 'Email', type: 'email' }, { name: 'Last contact', type: 'date' }, { name: 'Notes', type: 'text' }] })),
        T('reading', 'Reading list', 'book-open', 'Books and articles with ratings', (parent) => FB.createDatabase({ parent, title: 'Reading list', icon: 'book-open', properties: [{ name: 'Title', type: 'title' }, { name: 'Status', type: 'status', options: [{ name: 'Want to read', color: 'gray' }, { name: 'Reading', color: 'blue' }, { name: 'Finished', color: 'green' }] }, { name: 'Author', type: 'text' }, { name: 'Rating', type: 'select', options: ['1', '2', '3', '4', '5'] }, { name: 'Link', type: 'url' }] })),
        T('habits', 'Habit tracker', 'check', 'A table of habits you tick off each day', (parent) => FB.createDatabase({ parent, title: 'Habits', icon: 'check', properties: [{ name: 'Day', type: 'title' }, { name: 'Date', type: 'date' }, { name: 'Exercise', type: 'checkbox' }, { name: 'Read', type: 'checkbox' }, { name: 'Water', type: 'number' }, { name: 'Sleep hours', type: 'number' }], rows: [{ Day: 'Today', Date: 'today' }] })),
        T('blank', 'Blank page', 'file', 'An empty page', (parent) => FB.createPage({ parent, title: 'Untitled' }))
    ];
})(typeof window !== 'undefined' ? window : globalThis);
