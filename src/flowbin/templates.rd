# radix: js
# Flowbin starter workspace and templates (Unlicense / CC0).
def fn_root_jk9r(root):
    use strict
    FB = root.Flowbin
    def fn_t(t):
        try:
            console.log("[Flowbin]", t)
        except Exception as e:
            # fine
            pass
    FB.notify = FB.notify or (fn_t)
    def seed_2():
        tasks = FB.ensureTasks()
        welcome = FB.createPage({"title": "Welcome to Flowbin", "icon": "sparkles", "body": f"# Welcome to Flowbin!\n\nFlowbin is your workspace for notes, projects and plans, with **agents** (people's tools like Claude Code, over MCP) working beside you.\n\n::tip Start here\nPress **Ctrl+K** to search or run any command, type **/** while writing for blocks, and use the **+** next to Pages to start from one of 20+ templates.\n::end\n\n## What you can do here\n\n- **Pages** are written in Keydown, so every Radii chip, callout and block works. Type `/` for the block menu.\n- **Databases** show the same rows as a table, a board, a list or a calendar.\n- **Tasks** collect everything with a due date in Today.\n- **Workflows** repeat work for you, on a schedule or when something changes.\n- **Files** hold anything you or the AI write: .kd, .md, .csv, .json, .html and more.\n\n## Your tasks\n\n::flowbin-db{{{tasks.id}}}\n\n## Quick start\n\n**First steps**\n\n- [ ] Make a project from a template\n- [ ] Add a database and try the board view\n- [ ] Invite a teammate or connect an agent\n"})
        FB.addRows(tasks.id, [{"Name": "Say hello to Flowbin", "Due": "today", "Priority": "Low", "Project": "Getting started"}, {"Name": "Plan this week", "Due": "+1d", "Priority": "Medium", "Project": "Getting started"}])
        FB.updatePage(welcome.id, {"favorite": True})
        ws = FB.ws()
        ws.settings.welcome = welcome.id
        FB.saveWorkflow({"name": "Plan my week", "description": "Every Monday morning a planning page and a task to review the week.", "enabled": False, "trigger": {"type": "schedule", "every": "week", "day": "monday", "time": "08:30"}, "steps": [{"type": "create_page", "title": "Week of {{date}}", "body": "## Top 3 priorities\n\n1. \n2. \n3. \n\n## Plan\n\n- [ ] "}, {"type": "create_task", "title": "Review last week", "due": "today"}]})
    FB.seed = seed_2
    def T(id, name, icon, desc, make):
        return {"id": id, "name": name, "icon": icon, "desc": desc, "make": make}
    def t_fn_parent(parent):
        return FB.createPage({"parent": parent, "title": "Meeting notes: {{date}}".replace("{{date}}", FB.today()), "icon": "users", "body": "::banner Meeting notes | " + FB.today() + " | blue\n\n**Attendees:** \n\n## Agenda\n\n::agenda\n- 00:00 Check-in (5 min)\n- 00:05 Main topic (20 min)\n- 00:25 Next steps (5 min)\n::end\n\n## Notes\n\n- \n\n## Decisions\n\n- \n\n**Action items**\n\n- [ ] \n"})
    def t_fn_parent_2(parent):
        p = FB.createPage({"parent": parent, "title": "New project", "icon": "rocket", "body": "# New project\n\n::note Goal\nWhat does done look like?\n::end\n\n## Milestones\n\n- [ ] Kickoff\n- [ ] First draft\n- [ ] Review\n- [ ] Launch\n\n## Risks\n\n::proscons Risks and mitigations\n- Risk: \n+ Plan: \n::end\n\n## Tasks\n\n"})
        t = FB.ensureTasks()
        FB.updatePage(p.id, {"body": p.body + "::flowbin-db{" + t.id + "}\n"})
        return p
    def t_fn_parent_3(parent):
        return FB.createPage({"parent": parent, "title": "Week of " + FB.today(), "icon": "calendar-days", "body": "# Week of " + FB.today() + "\n\n::tip Top 3 priorities\n1. \n2. \n3. \n::end\n\n## Monday\n- \n\n## Tuesday\n- \n\n## Wednesday\n- \n\n## Thursday\n- \n\n## Friday\n- \n\n## Review\n\nWhat went well, what to change:\n"})
    def t_fn_parent_4(parent):
        return FB.createPage({"parent": parent, "title": "Journal: " + FB.today(), "icon": "notebook", "body": "# " + FB.today() + "\n\n**Mood:** \n\n## Highlights\n- \n\n## Grateful for\n- \n\n## Tomorrow\n- [ ] \n"})
    def t_fn_parent_5(parent):
        return FB.createPage({"parent": parent, "title": "Team wiki", "icon": "book-open", "body": "# Team wiki\n\nStart here. Link pages with [[double brackets]].\n\n::cards 3 Sections\n- Onboarding - Everything a new person needs\n- Processes - How we do things\n- Reference - Links, tools and accounts\n::end\n\n::toc 2 Contents\n"})
    def t_fn_parent_6(parent):
        return FB.createDatabase({"parent": parent, "title": "People", "icon": "users", "properties": [{"name": "Name", "type": "title"}, {"name": "Stage", "type": "status", "options": [{"name": "Lead", "color": "gray"}, {"name": "Talking", "color": "blue"}, {"name": "Customer", "color": "green"}, {"name": "Lost", "color": "red"}]}, {"name": "Company", "type": "text"}, {"name": "Email", "type": "email"}, {"name": "Last contact", "type": "date"}, {"name": "Notes", "type": "text"}]})
    def t_fn_parent_7(parent):
        return FB.createDatabase({"parent": parent, "title": "Reading list", "icon": "book-open", "properties": [{"name": "Title", "type": "title"}, {"name": "Status", "type": "status", "options": [{"name": "Want to read", "color": "gray"}, {"name": "Reading", "color": "blue"}, {"name": "Finished", "color": "green"}]}, {"name": "Author", "type": "text"}, {"name": "Rating", "type": "select", "options": ["1", "2", "3", "4", "5"]}, {"name": "Link", "type": "url"}]})
    def t_fn_parent_8(parent):
        return FB.createDatabase({"parent": parent, "title": "Habits", "icon": "check", "properties": [{"name": "Day", "type": "title"}, {"name": "Date", "type": "date"}, {"name": "Exercise", "type": "checkbox"}, {"name": "Read", "type": "checkbox"}, {"name": "Water", "type": "number"}, {"name": "Sleep hours", "type": "number"}], "rows": [{"Day": "Today", "Date": "today"}]})
    def t_fn_parent_9(parent):
        return FB.createPage({"parent": parent, "title": "Untitled"})
    FB.TEMPLATES = [T("meeting", "Meeting notes", "users", "Agenda, notes, decisions and action items", t_fn_parent), T("project", "Project plan", "rocket", "Goal, milestones, risks and a task board", t_fn_parent_2), T("weekly", "Weekly plan", "calendar-days", "Top priorities and a day-by-day outline", t_fn_parent_3), T("journal", "Daily journal", "notebook", "Gratitude, highlights and tomorrow", t_fn_parent_4), T("wiki", "Team wiki", "book-open", "A home page with links and a how-to section", t_fn_parent_5), T("crm", "People / CRM", "users", "A database of contacts with stages", t_fn_parent_6), T("reading", "Reading list", "book-open", "Books and articles with ratings", t_fn_parent_7), T("habits", "Habit tracker", "check", "A table of habits you tick off each day", t_fn_parent_8), T("blank", "Blank page", "file", "An empty page", t_fn_parent_9)]
fn_root_jk9r(window if typeof(window) != "undefined" else globalThis)
