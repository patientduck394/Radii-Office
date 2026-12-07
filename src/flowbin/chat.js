/* Flowbin AI dock (Unlicense / CC0): the chat panel where you talk to the assistant and watch it work. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const SUGGEST = [
        ['rocket', 'Set up a workspace for a new project', 'Set up a workspace for a new project: ask me nothing, pick a sensible example project called "My project" with a project page (goal, milestones, risks), tasks with due dates in the Tasks database, and a notes page.'],
        ['list-checks', 'Plan my week from my tasks', 'Look at my open tasks and create a page "Week of ' + '{{date}}' + '" with a day-by-day plan and the top 3 priorities. Reschedule overdue tasks sensibly.'],
        ['workflow', 'Build a daily workflow', 'Create a workflow that runs every weekday at 09:00 and makes a "Daily check-in" page with today\'s date, my open tasks due today and a short checklist.'],
        ['file', 'Write a document as a file', 'Write a one-page README for a small web app as a .md file in Files, and also save it as a Flowbin page.'],
        ['table', 'Make a database', 'Create a "Reading list" database with 8 example books (status, author, rating) and a board view.']
    ];
    const state = { open: false, chat: null, busy: false, ctrl: null, nodes: {}, includePage: true };
    let dock, list, input, sendBtn, bar;

    const chats = () => FB.ws().chats;
    function newChat() { const c = { id: FB.uid('c'), title: 'New chat', messages: [], created: Date.now(), updated: Date.now() }; chats().unshift(c); state.chat = c; return c; }
    function persist() { const cs = chats(); let total = 0; for (let i = 0; i < cs.length; i++) { total += JSON.stringify(cs[i].messages).length; if (i > 0 && (total > 400000 || i > 24)) { cs.length = i; break; } } FB.changed('quiet'); }
    const isToolResultMsg = (m) => m.role === 'user' && Array.isArray(m.content) && m.content.some((b) => b.type === 'tool_result');

    function userBubble(text) { return h('div', { class: 'msg me' }, h('div', { class: 'bub', text })); }
    function aiBubble(text) { const b = h('div', { class: 'bub kdout' }); UI.kd(b, text); return h('div', { class: 'msg ai' }, h('span', { class: 'avai' }, ico('sparkles')), b); }
    function toolCard(u, out) {
        const d = FB.tools.describe(u.name, u.input, out || {}); const open = out && out.id ? out.id : null;
        const card = h('div', { class: 'tcard' + (out && out.error ? ' bad' : out ? ' done' : ' run') }, h('span', { class: 'tci' }, ico(out && out.error ? 'alert-triangle' : d[0])), h('span', { class: 'tct', text: out && out.error ? d[1] + ' (failed: ' + out.error + ')' : d[1] }));
        if (d[2] && FB.get(d[2])) card.append(h('a', { class: 'tcl', href: '#/p/' + d[2] }, 'Open'));
        else if (u.name === 'write_file' && out && out.file) card.append(h('a', { class: 'tcl', href: '#/files' }, 'Files'));
        else if (u.name === 'create_workflow' && out && out.id) card.append(h('a', { class: 'tcl', href: '#/workflows' }, 'View'));
        return card;
    }
    // draws a stored chat
    function drawChat() {
        list.textContent = ''; const c = state.chat;
        if (!c || !c.messages.length) { list.append(emptyState()); return; }
        const results = {};
        for (const m of c.messages) if (isToolResultMsg(m)) for (const b of m.content) if (b.type === 'tool_result') { try { results[b.tool_use_id] = JSON.parse(b.content); } catch (e) { results[b.tool_use_id] = {}; } }
        for (const m of c.messages) {
            if (m.role === 'user') { if (typeof m.content === 'string') list.append(userBubble(m.content.replace(/^\[context\][\s\S]*?\[\/context\]\n?/, ''))); continue; }
            for (const b of m.content) { if (b.type === 'text' && b.text.trim()) list.append(aiBubble(b.text)); else if (b.type === 'tool_use') list.append(toolCard(b, results[b.id])); }
        }
        list.scrollTop = list.scrollHeight;
    }
    function emptyState() {
        const ai = FB.agent;
        if (!ai.hasKey()) return keyCard();
        return h('div', { class: 'aiempty' }, h('div', { class: 'aihero' }, ico('sparkles', 'big'), h('h3', { text: 'What should we organize?' }), h('p', { class: 'muted', text: 'I can read, write and reorganize your pages, databases, tasks and workflows, and write files.' })),
            h('div', { class: 'sugg' }, SUGGEST.map(([i, t, p]) => h('button', { class: 'sug', onclick: () => { input.value = p.replace('{{date}}', FB.today()); send(); } }, ico(i), t))));
    }
    function keyCard() {
        const k = h('input', { class: 'inp', type: 'password', placeholder: 'sk-ant-...', 'aria-label': 'Claude API key', autocomplete: 'off' });
        const status = h('p', { class: 'muted sm' });
        const go = async () => { const key = k.value.trim(); if (!key) return; FB.agent.set({ key }); status.textContent = 'Checking the key...'; try { await FB.agent.test(); UI.toast('Connected. Say hello to your assistant.'); drawChat(); updateHead(); } catch (e) { FB.agent.set({ key: '' }); status.textContent = e.message; status.classList.add('bad'); } };
        k.addEventListener('keydown', (e) => { if (e.key === 'Enter') go(); });
        return h('div', { class: 'aiempty' }, h('div', { class: 'aihero' }, ico('sparkles', 'big'), h('h3', { text: 'Meet Flowbin AI' }), h('p', { class: 'muted', text: 'Add your Claude API key once and the assistant can manage your workspace and write files for you.' })),
            h('div', { class: 'keycard' }, k, h('button', { class: 'btn pri', text: 'Connect', onclick: go }), status, h('p', { class: 'muted sm' }, 'Get a key at ', h('a', { href: 'https://console.anthropic.com/settings/keys', target: '_blank', rel: 'noopener', text: 'console.anthropic.com' }), '. It stays in this browser and is sent only to Anthropic.')));
    }
    function updateHead() {
        const m = FB.agent.MODELS.find((x) => x.id === FB.agent.cfg().model); dock.querySelector('.modelchip').textContent = m ? m.name.replace('Claude ', '') : FB.agent.cfg().model;
        bar.style.display = FB.hasSnapshot() ? '' : 'none';
    }
    function context() {
        if (!state.includePage || !state.page) return '';
        const p = FB.get(state.page); if (!p) return '';
        return 'The person is looking at the ' + p.type + ' "' + p.title + '" (id ' + p.id + '). When they say "this page", "this", or "here", they mean it.';
    }
    UI.setChatPage = (id) => { state.page = id || null; const chipEl = dock && dock.querySelector('.ctxchip'); if (chipEl) { const p = id && FB.get(id); chipEl.style.display = p ? '' : 'none'; if (p) { chipEl.querySelector('span').textContent = p.title; chipEl.classList.toggle('off', !state.includePage); } } };

    async function send() {
        const text = input.value.trim(); if (!text || state.busy) return;
        if (!FB.agent.hasKey()) { drawChat(); return; }
        if (FB.cloud.readOnly()) { UI.toast('You have view-only access to this workspace.', { bad: true }); return; }
        if (!state.chat) newChat();
        const c = state.chat; input.value = ''; autosize();
        if (!c.messages.length) { c.title = text.slice(0, 48); }
        const ctx = context();
        c.messages.push({ role: 'user', content: text });
        drawChat(); setBusy(true);
        if (FB.cloud.mode === 'cloud') { await FB.cloud.flushNow(); }   // what people typed so far is saved as theirs; the AI's changes are saved as the AI's
        FB.snapshot(); updateHead(); FB.actor = { kind: 'agent', name: 'Flowbin AI' }; FB.cloud.setAgentBusy(true);
        const think = h('div', { class: 'msg ai thinking' }, h('span', { class: 'avai' }, ico('sparkles')), h('div', { class: 'bub dots' }, h('i'), h('i'), h('i'))); list.append(think); list.scrollTop = list.scrollHeight;
        const cards = {}; state.ctrl = new AbortController(); const before = c.messages.length;
        try {
            await FB.agent.converse(c.messages, {
                ctx: { text: ctx }, signal: state.ctrl.signal,
                onText: (t) => { think.before(aiBubble(t)); list.scrollTop = list.scrollHeight; },
                onTool: (u) => { const cd = toolCard(u, null); cards[u.id] = cd; think.before(cd); list.scrollTop = list.scrollHeight; },
                onResult: (id, out, u) => { const nc = toolCard(u, out); if (cards[id]) cards[id].replaceWith(nc); cards[id] = nc; },
                confirm: (name, input2) => new Promise((res) => { const d = FB.tools.describe(name, input2, {}); const box = h('div', { class: 'confirmc' }, ico('alert-triangle'), h('span', { text: 'Allow: ' + d[1] + '?' }), h('button', { class: 'btn sm danger', text: 'Allow', onclick: () => { box.remove(); res(true); } }), h('button', { class: 'btn sm', text: 'No', onclick: () => { box.remove(); res(false); } })); think.before(box); list.scrollTop = list.scrollHeight; })
            });
        } catch (e) {
            if (e.name !== 'AbortError') { think.before(h('div', { class: 'msg ai' }, h('span', { class: 'avai bad' }, ico('alert-triangle')), h('div', { class: 'bub errb', text: e.message }))); c.messages.length = Math.min(c.messages.length, before); if (c.messages[c.messages.length - 1] && c.messages[c.messages.length - 1].role === 'user') { /* keep the question so it can be tried again */ } }
        }
        think.remove(); setBusy(false); state.ctrl = null; c.updated = Date.now();
        if (FB.cloud.mode === 'cloud') { try { await FB.cloud.flushNow(); } catch (e) { /* retried later */ } }
        FB.actor = null; FB.cloud.setAgentBusy(false);
        // an interrupted tool turn leaves a tool_use without its result: close it so the chat can go on
        const last = c.messages[c.messages.length - 1]; if (last && last.role === 'assistant' && last.content.some((b) => b.type === 'tool_use')) c.messages.pop();
        persist(); updateHead(); if (FB.hasSnapshot()) UI.toast('Done. You can undo what the AI changed from the chat panel.', { ms: 2600 });
    }
    function setBusy(b) { state.busy = b; sendBtn.replaceChildren(ico(b ? 'square' : 'arrow-up')); sendBtn.title = b ? 'Stop' : 'Send'; sendBtn.setAttribute('aria-label', b ? 'Stop' : 'Send'); dock.classList.toggle('busy', b); }
    const autosize = () => { input.style.height = 'auto'; input.style.height = Math.min(160, input.scrollHeight) + 'px'; };

    function historyMenu(anchor) {
        const items = chats().slice(0, 12).map((c) => ({ label: c.title, icon: 'message-square', onclick: () => { state.chat = c; drawChat(); } }));
        UI.menu(anchor, items.length ? items.concat([{ sep: true }, { label: 'Clear all chats', icon: 'trash', danger: true, onclick: () => { FB.ws().chats = []; state.chat = null; drawChat(); FB.changed('quiet'); } }]) : [{ label: 'No chats yet', disabled: true }], { right: true });
    }
    UI.buildChat = function () {
        dock = h('aside', { id: 'ai', class: 'dock', 'aria-label': 'AI assistant' });
        list = h('div', { class: 'chatlist', 'aria-live': 'polite' });
        input = h('textarea', { class: 'chatin', rows: 1, placeholder: 'Ask Flowbin AI to do something...', 'aria-label': 'Message' });
        input.addEventListener('input', autosize);
        input.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !e.shiftKey && !e.isComposing) { e.preventDefault(); send(); } });
        sendBtn = h('button', { class: 'sendb', title: 'Send', 'aria-label': 'Send', onclick: () => { if (state.busy) { state.ctrl && state.ctrl.abort(); } else send(); } }, ico('arrow-up'));
        bar = h('div', { class: 'undobar', style: 'display:none' }, ico('undo'), h('span', { text: 'The AI changed your workspace.' }), h('button', { class: 'tlink', text: 'Undo AI changes', onclick: async () => { if (await UI.confirm('Undo the AI\'s changes?', 'Your workspace goes back to how it was before your last request to the AI. Anything you edited yourself since then is undone too.', 'Undo changes', true)) { FB.restoreSnapshot(); updateHead(); UI.toast('Back to how it was.'); } } }), h('button', { class: 'ibtn', title: 'Keep the changes', 'aria-label': 'Dismiss', onclick: () => { FB.snapshot = FB.snapshot; bar.style.display = 'none'; } }, ico('x')));
        const ctxChip = h('button', { class: 'ctxchip', style: 'display:none', title: 'Tell the AI which page you are looking at', onclick: (e) => { state.includePage = !state.includePage; e.currentTarget.classList.toggle('off', !state.includePage); } }, ico('file'), h('span'));
        dock.append(
            h('div', { class: 'dockhd' }, ico('sparkles'), h('b', { text: 'Flowbin AI' }), h('button', { class: 'modelchip', title: 'Choose the AI model', onclick: (e) => UI.menu(e.currentTarget, FB.agent.MODELS.map((m) => ({ label: m.name, sub: m.note, checked: m.id === FB.agent.cfg().model, onclick: () => { FB.agent.set({ model: m.id }); updateHead(); } }))) }), h('span', { class: 'grow' }),
                h('button', { class: 'ibtn', title: 'Chat history', 'aria-label': 'Chat history', onclick: (e) => historyMenu(e.currentTarget) }, ico('history')), h('button', { class: 'ibtn', title: 'New chat', 'aria-label': 'New chat', onclick: () => { state.chat = null; drawChat(); input.focus(); } }, ico('plus')), h('button', { class: 'ibtn', title: 'Close (Ctrl+J)', 'aria-label': 'Close the assistant', onclick: () => UI.toggleChat(false) }, ico('x'))),
            list, bar, h('div', { class: 'composer' }, ctxChip, h('div', { class: 'cbox' }, input, sendBtn), h('p', { class: 'muted sm hint', text: 'Enter to send, Shift+Enter for a new line. The AI can make mistakes: check important changes.' })));
        state.chat = chats()[0] && chats()[0].messages.length < 2 ? chats()[0] : null; drawChat(); updateHead();
        FB.subscribe((k) => { if (k === 'restore') { state.chat = null; drawChat(); updateHead(); } });
        return dock;
    };
    UI.toggleChat = (on) => { state.open = on == null ? !state.open : on; document.body.classList.toggle('aiopen', state.open); try { localStorage.setItem('flowbin_ai_open', state.open ? '1' : ''); } catch (e) { /* fine */ } if (state.open) setTimeout(() => input.focus(), 60); };
    UI.chatOpen = () => state.open;
    FB.ui.openChat = (prefill, noSend) => { UI.toggleChat(true); if (prefill) { input.value = prefill; autosize(); if (!noSend) send(); else { input.focus(); input.setSelectionRange(input.value.length, input.value.length); } } };
    UI.refreshChat = () => { if (dock) { drawChat(); updateHead(); } };
})(typeof window !== 'undefined' ? window : globalThis);
