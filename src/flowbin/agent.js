/* Flowbin AI agent (Unlicense / CC0): talks to Claude through the Anthropic Messages API straight from this browser (your key stays in this
   browser and goes only to Anthropic), and lets Claude use every Flowbin tool in a loop until the job is done. */
(function (root) {
    'use strict';
    const FB = root.Flowbin;
    const SKEY = 'flowbin_ai_v1';
    const MODELS = [
        { id: 'claude-sonnet-5-5', name: 'Claude Sonnet 5.5', note: 'Fast and smart: the best everyday choice' },
        { id: 'claude-opus-5-5', name: 'Claude Opus 5.5', note: 'Deeper thinking for big planning jobs' },
        { id: 'claude-fable-5-2', name: 'Claude Fable 5.2', note: 'The most capable model' },
        { id: 'claude-haiku-5-5', name: 'Claude Haiku 5.5', note: 'Quickest and cheapest, for simple jobs' }
    ];
    const defaults = { key: '', model: 'claude-sonnet-5-5', base: 'https://api.anthropic.com', mode: 'ask-delete', maxSteps: 30 };
    let cfg = Object.assign({}, defaults);
    try { cfg = Object.assign(cfg, JSON.parse(localStorage.getItem(SKEY) || '{}')); } catch (e) { /* defaults */ }
    const saveCfg = () => { try { localStorage.setItem(SKEY, JSON.stringify(cfg)); } catch (e) { /* private mode */ } };

    const KEYDOWN_HELP = `Pages are written in Keydown. Use: # Heading, ## Subheading, **bold**, *italic*, ==highlight==, \`code\`, - bullet lists, 1. numbered lists, - [ ] checklist items (a plain list of lines like "- [ ] do this" and "- [x] done"; do NOT wrap them in a ::checklist block), > quotes, | tables | with a |---| row, --- dividers, [[Page title]] to link another page, and blocks that start with ::name and end with ::end: ::note, ::tip, ::warning, ::danger, ::success, ::info (callouts, e.g. "::tip Title"), ::columns 2, ::accordion with @item lines, ::agenda with "- 09:00 Topic (10 min)" lines, ::proscons with + and - lines. Single-line blocks: ::toc 3, ::date, ::wordcount, ::banner Title | Subtitle | blue. To show a database inside a page write ::flowbin-db{DATABASE_ID} on its own line. Keep pages tidy: a clear title, short sections, checklists for actions, tables for comparisons.`;

    function system(ctx) {
        const d = new Date();
        return [
            { type: 'text', text: `You are Flowbin AI, the built-in assistant of Radii Flowbin: a Notion-style workspace (pages, databases with table/board/list/calendar views, tasks, files, and workflows) from Radii Office. You manage the person's workspace for them using your tools, and you write files.

How to work:
- Look before you write. When the request touches existing content, use get_overview, search, list_pages or read_page first. Never create a duplicate page or database when one already exists: edit it instead.
- Do the work with tools, in as few steps as you sensibly can. After the tools are done, reply with a SHORT plain summary of what you changed (the person also sees a card for every tool call). Do not paste back content you already wrote into the workspace.
- Use real structure: databases for lists of things with properties (projects, contacts, reading lists, tasks), pages for writing, create_task for to-dos with due dates, workflows for anything that should repeat or react to changes.
- When you must choose, choose sensible defaults and say what you chose. Ask a question only when the request is truly ambiguous or risky.
- Be careful with deletion: pages go to the Trash, but still do not delete things that were not asked for.
- Files: use write_file for things the person wants to keep outside the workspace (.kd for Keydown documents, .md, .csv, .json, .html and so on), and export_page_to_file to save a page or database as a file.
- Dates: today is ${FB.today()} (${d.toLocaleDateString('en-US', { weekday: 'long' })}), local time ${d.toTimeString().slice(0, 5)}. Use yyyy-mm-dd for dates, or words like tomorrow, +3d, friday.

${KEYDOWN_HELP}` + (ctx && ctx.text ? '\n\nCurrent context: ' + ctx.text : '') }
        ];
    }

    function friendly(status, body) {
        const msg = (body && body.error && (body.error.message || body.error)) || '';
        if (status === 401) return 'The API key was not accepted. Check it in Settings > AI.';
        if (status === 403) return 'This key is not allowed to do that: ' + msg;
        if (status === 404) return 'That model was not found (' + msg + '). Pick another one in Settings > AI.';
        if (status === 429) return 'Too many requests right now (rate limit). Wait a moment and try again.';
        if (status === 413) return 'The conversation got too long. Start a new chat.';
        if (status >= 500 || status === 529) return 'Claude is busy right now (' + status + '). Try again in a moment.';
        return 'The AI said: ' + (msg || 'error ' + status);
    }
    const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

    async function call(messages, ctx, signal) {
        const tools = FB.tools.defs.map((t, i, a) => (i === a.length - 1 ? Object.assign({}, t, { cache_control: { type: 'ephemeral' } }) : t));
        const sys = system(ctx);
        const body = { model: cfg.model, max_tokens: 8000, system: sys, tools, messages };
        let last;
        for (let attempt = 0; attempt < 4; attempt++) {
            let res;
            try {
                res = await fetch(cfg.base.replace(/\/+$/, '') + '/v1/messages', { method: 'POST', signal, headers: { 'content-type': 'application/json', 'x-api-key': cfg.key, 'anthropic-version': '2023-06-01', 'anthropic-dangerous-direct-browser-access': 'true' }, body: JSON.stringify(body) });
            } catch (e) { if (e.name === 'AbortError') throw e; throw new Error('Could not reach the AI (' + cfg.base + '). Check your connection.'); }
            const data = await res.json().catch(() => ({}));
            if (res.ok) return data;
            last = new Error(friendly(res.status, data)); last.status = res.status;
            if (res.status === 429 || res.status >= 500) { await sleep(1200 * (attempt + 1) * (attempt + 1)); continue; }
            throw last;
        }
        throw last;
    }
    // old tool results are cut so long jobs do not run out of room
    function trim(messages) {
        let total = 0; for (const m of messages) total += JSON.stringify(m.content).length;
        if (total < 160000) return messages;
        const out = messages.map((m) => m); let i = 0;
        while (total > 120000 && i < out.length - 6) {
            const m = out[i];
            if (m.role === 'user' && Array.isArray(m.content)) {
                const c = m.content.map((b) => (b.type === 'tool_result' && String(b.content).length > 300 ? Object.assign({}, b, { content: '(old result cut to save room)' }) : b));
                total -= JSON.stringify(m.content).length - JSON.stringify(c).length; out[i] = { role: 'user', content: c };
            }
            i++;
        }
        return out;
    }

    /* Runs one conversation turn. messages is the chat history (Anthropic format) and is extended in place.
       hooks: onText(text) onTool({id,name,input}) onResult(id,out) confirm(name,input)->Promise<bool> signal ctx */
    async function converse(messages, hooks) {
        hooks = hooks || {}; let steps = 0;
        if (!cfg.key) throw new Error('Add your Claude API key in Settings > AI first.');
        for (;;) {
            if (++steps > cfg.maxSteps) { hooks.onText && hooks.onText('I stopped after ' + cfg.maxSteps + ' steps. Say "continue" if there is more to do.'); return; }
            const data = await call(trim(messages), hooks.ctx, hooks.signal);
            messages.push({ role: 'assistant', content: data.content });
            const texts = data.content.filter((b) => b.type === 'text' && b.text.trim()).map((b) => b.text);
            if (texts.length && hooks.onText) hooks.onText(texts.join('\n\n'));
            const uses = data.content.filter((b) => b.type === 'tool_use');
            if (data.stop_reason === 'max_tokens' && !uses.length) { hooks.onText && hooks.onText('(I ran out of room for that answer. Ask me to continue!)'); return; }
            if (!uses.length) return;
            const results = [];
            for (const u of uses) {
                hooks.onTool && hooks.onTool(u);
                let out;
                if (FB.tools.DESTRUCTIVE.has(u.name) && cfg.mode === 'ask-delete' && hooks.confirm) {
                    const yes = await hooks.confirm(u.name, u.input);
                    out = yes ? await FB.tools.run(u.name, u.input) : { error: 'The person said no. Do not delete that.' };
                } else out = await FB.tools.run(u.name, u.input);
                hooks.onResult && hooks.onResult(u.id, out, u);
                results.push({ type: 'tool_result', tool_use_id: u.id, content: FB.tools.clip(JSON.stringify(out), 14000), is_error: !!out.error });
            }
            messages.push({ role: 'user', content: results });
            if (hooks.signal && hooks.signal.aborted) return;
        }
    }
    // a one-shot job with no chat window (workflow AI steps): returns the final text
    async function runTask(prompt, o) {
        o = o || {}; const messages = [{ role: 'user', content: prompt }]; let text = '';
        await converse(messages, { ctx: { text: o.context || '' }, onText: (t) => { text = t; } });
        return text;
    }

    // one plain question, no tools: for writing help in pages and for filling database columns
    async function complete(system, user, maxTokens) {
        if (!cfg.key) throw new Error('Add your Claude API key in Settings first.');
        const body = { model: cfg.model, max_tokens: maxTokens || 2000, system, messages: [{ role: 'user', content: user }] };
        for (let attempt = 0; attempt < 3; attempt++) {
            let res; try { res = await fetch(cfg.base.replace(/\/+$/, '') + '/v1/messages', { method: 'POST', headers: { 'content-type': 'application/json', 'x-api-key': cfg.key, 'anthropic-version': '2023-06-01', 'anthropic-dangerous-direct-browser-access': 'true' }, body: JSON.stringify(body) }); } catch (e) { throw new Error('Could not reach the AI. Check your connection.'); }
            const data = await res.json().catch(() => ({})); if (res.ok) return (data.content || []).filter((b) => b.type === 'text').map((b) => b.text).join('\n').trim();
            if (res.status === 429 || res.status >= 500) { await sleep(1200 * (attempt + 1)); continue; } throw new Error(friendly(res.status, data));
        }
        throw new Error('Claude is busy right now. Try again in a moment.');
    }
    FB.agent = {
        MODELS, cfg: () => cfg, set(patch) { Object.assign(cfg, patch); saveCfg(); },
        hasKey: () => !!cfg.key, converse, runTask, call, friendly, complete,
        async test() { const r = await call([{ role: 'user', content: 'Reply with the single word: ready' }], { text: '' }); return (r.content.find((b) => b.type === 'text') || {}).text || 'ok'; }
    };
})(typeof window !== 'undefined' ? window : globalThis);
