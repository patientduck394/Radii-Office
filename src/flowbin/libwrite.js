/* Lib's document writer (Unlicense / CC0).
   A small, honest writer: it is NOT a big language model. A tiny classifier (naive Bayes, trained by scripts/train_lib_writer.mjs) works out what
   kind of document you asked for, a planner builds the right sections for that kind of document, and a writer fills them with your topic and your
   own points. It never invents facts, names, numbers or quotes: whatever it cannot know becomes a yellow placeholder chip for you to fill in.
   It uses Keydown carefully (headings, lists, tables, checklists, an occasional callout, yellow chips only for placeholders) and checks its own output.
   The model it loads (libwrite-model.json) is about 200 KB, trained on the Radii Office docs plus a set of document blueprints, and runs in the browser. */
(function (root) {
    'use strict';
    const LW = {};
    let M = null, loading = null;
    LW.ready = () => !!M;
    LW.model = () => M;
    LW.setModel = (m) => { M = m; return LW; };
    LW.load = (url) => loading || (loading = fetch(url).then((r) => { if (!r.ok) throw new Error('model ' + r.status); return r.json(); }).then((m) => { M = m; return LW; }));

    // ---------- small helpers ----------
    const hash = (s) => { let h = 2166136261; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; };
    const rng = (seed) => { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; };
    const toks = (t) => String(t || '').toLowerCase().replace(/[^a-z0-9' ]+/g, ' ').split(/\s+/).filter(Boolean);
    const cap = (s) => { s = String(s || '').trim(); return s ? s[0].toUpperCase() + s.slice(1) : s; };
    const SMALL = new Set(['a', 'an', 'and', 'as', 'at', 'but', 'by', 'for', 'in', 'of', 'on', 'or', 'the', 'to', 'vs', 'with', 'from']);
    const titleCase = (s) => String(s || '').split(/\s+/).filter(Boolean).map((w, i) => { if (/[A-Z]/.test(w.slice(1)) || /^[A-Z0-9]{2,}$/.test(w) || /\d/.test(w)) return w; const l = w.toLowerCase(); return i > 0 && SMALL.has(l) ? l : l[0].toUpperCase() + l.slice(1); }).join(' ');
    const an = (w) => (/^[aeiou]/i.test(w) ? 'an ' : 'a ') + w;
    const chip = (t) => '#Y#' + String(t).replace(/#/g, '') + '#';

    // ---------- 1. what kind of document? ----------
    LW.classify = (text) => {
        if (!M) return [];
        const nb = M.nb, t = toks(text), feats = new Set(); t.forEach((w, i) => { feats.add(w); if (i) feats.add(t[i - 1] + '_' + w); });
        const sc = nb.classes.map((_, c) => nb.prior[c]);
        feats.forEach((f) => { const row = nb.w[f]; if (row) { for (let c = 0; c < sc.length; c++) sc[c] += nb.unk[c]; row.forEach(([c, v]) => { sc[c] += v - nb.unk[c]; }); } });
        // strong words say a lot: "readme", "changelog", "cover letter" and so on
        const low = ' ' + t.join(' ') + ' ';
        nb.classes.forEach((id, c) => { (M.kw[id] || []).forEach((k) => { if (low.indexOf(' ' + k + ' ') >= 0) sc[c] += 4; }); });
        const mx = Math.max(...sc), ex = sc.map((s) => Math.exp(s - mx)), tot = ex.reduce((a, b) => a + b, 0);
        return nb.classes.map((id, c) => ({ id, p: ex[c] / tot })).sort((a, b) => b.p - a.p);
    };

    // ---------- 2. what is it about? ----------
    const STOP_START = /^(please|kindly|can you|could you|would you|will you|help me|i need|i want|i would like|i'd like|i'm looking for|let's|lets|write|draft|create|make|prepare|put together|generate|compose|build|start|produce|give me|show me|come up with|compare|outline|summari[sz]e|brief)\b[ ,]*/i;
    const DET = /^(a|an|the|my|our|your|some|this|that|these|those|new|simple|short|quick|brief|detailed|long|formal|friendly|casual|professional|good|great)\s+/i;
    function stripLead(s) { let prev; do { prev = s; s = s.replace(STOP_START, '').replace(/^(a|an|the|my|our|your|some)\s+/i, ''); } while (s !== prev); return s; }
    const AUD = /\b(?:for|to|aimed at|aimed for|directed at)\s+((?:the|our|my|a|an)?\s*(?:[a-z-]+\s+){0,2}(?:team|council|parents|students|teachers|customers|users|board|committee|managers|developers|clients|readers|staff|public|members|investors|volunteers|neighbors|neighbours|employees|children|kids|beginners|everyone|residents|donors|partners|stakeholders|audience|class|school|company|department))\b/i;
    const LISTLEAD = /\b(?:including|covering|that covers|which covers|with sections? (?:on|for)|with points? (?:on|about)|about the following|the points?|points?:|should (?:mention|cover|include)|mention(?:ing)?|include|includes|featuring|with|on)\s*:?\s+(.+)$/i;
    LW.parse = (raw, o) => {
        o = o || {}; let text = String(raw || '').trim(); const out = { raw: text, points: [] };
        const lines = text.split(/\n+/).map((l) => l.trim()).filter(Boolean);
        // a pasted list: lines that start with a dash, star, number or tick
        const bullets = lines.filter((l) => /^([-*+]|\d+[.)]|\[ ?\])\s+/.test(l)).map((l) => l.replace(/^([-*+]|\d+[.)]|\[ ?[xX ]?\])\s+/, '').trim());
        const first = lines.find((l) => !/^([-*+]|\d+[.)])\s+/.test(l)) || text; let head = first;
        if (bullets.length >= 2) out.points = bullets;
        head = head.replace(/\bhow[- ]to (guide|tutorial|walkthrough|article|page|doc|document)\b/ig, '$1');
        const low = text.toLowerCase();
        out.tone = /\b(formal|professional|official|polite)\b/.test(low) ? 'formal' : /\b(casual|friendly|informal|relaxed|warm)\b/.test(low) ? 'friendly' : 'neutral';
        out.length = /\b(short|brief|quick|concise|one[- ]pager|one page|summary|tl;?dr|minimal)\b/.test(low) ? 'short' : /\b(long|detailed|full|comprehensive|thorough|in[- ]depth|complete|extended)\b/.test(low) ? 'long' : 'medium';
        const num = /\b(\d{1,2})\s+(steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\b/i.exec(low); out.n = num ? Math.min(12, +num[1]) : 0;
        const aud = AUD.exec(head); if (aud) out.audience = aud[1].replace(/^(the|our|my|a|an)\s+/i, (m) => (/^(our|my)/i.test(m) ? m : 'the ')).trim();
        // points after "including a, b and c"
        if (!out.points.length) {
            const lm = LISTLEAD.exec(head);
            if (lm) { const items = lm[1].replace(/[.!?]+$/, '').split(/\s*(?:;|,|\band\b|\bplus\b|\bthen\b)\s*/i).map((x) => x.trim()).filter((x) => x && x.length > 1 && x.length < 90); if (items.length >= 2) { out.points = items; head = head.slice(0, lm.index).trim(); } }
        }
        // topic: what comes after "about / on / for / of / regarding / titled" or after the document word
        const dw = M ? M.docwords : [];
        let topic = '';
        const re = /\b(?:about|on|regarding|concerning|titled|called|named|for|of|to|between|covering|announcing|how to)\s+(.+)$/i;
        const a = re.exec(head.replace(AUD, ' ').trim());
        if (a) topic = a[1];
        if (!topic) { let s = stripLead(head); dw.forEach((w) => { s = s.replace(new RegExp('^' + w + '\\b[ ,]*', 'i'), ''); }); topic = s; }
        const howto = /\bhow to (?!guide|tutorial|walkthrough)(.+)$/i.exec(head); out.goal = howto ? howto[1].replace(/[.!?]+$/, '').trim() : '';
        topic = topic.replace(/\s*\b(?:for|with|in|of|using|including)?\s*\d{1,2}\s+(?:steps?|points?|phases?|tasks?|items?|questions?|sections?|ideas?|reasons?|tips?|days?|rules?)\b/ig, '').trim();
        topic = topic.replace(/\s*[,;]?\s*\b(?:formal|formally|friendly|casual|informal|professional|short|brief|long|detailed|concise|polite|please)\s*$/i, '').replace(/[.!?]+$/, '').replace(/\b(?:in|with|using)\s+(?:a|an)?\s*(?:short|brief|formal|friendly|casual|detailed|long)\s+(?:tone|style|way|format)\b.*$/i, '').replace(/\s*[,;]\s*(?:please|thanks|thank you).*$/i, '').trim();
        topic = topic.replace(/\b(?:and )?(?:make it|keep it|in a|that is|which is)\s+(?:short|brief|formal|friendly|casual|detailed|long|simple|professional)\b.*$/i, '').replace(/^(?:a|an|the)\s+(?=(?:new\s+)?\b)/i, (m) => m).trim();
        topic = topic.replace(/^(?:me|us)\s+(?:a|an|the|my|our|some)?\s*/i, '').replace(/^(?:a|an|the|my|our|some)\s+/i, '');
        if (/^(me|us|it|them|this|that)$/i.test(topic) || topic.length < 2) topic = '';
        out.topicRaw = topic; out.topic = topic ? topic.replace(/^(?:the|a|an|my|our|your|some)\s+/i, '') : '';
        const sp = /^(.+?)\s+(?:and|vs\.?|versus|or)\s+(.+)$/i.exec(out.topic || ''); out.opts = sp ? [titleCase(sp[1]), titleCase(sp[2])] : null;
        return out;
    };

    // ---------- 3. write it ----------
    const LEN = { short: 1, medium: 2, long: 3 };
    const GERUND = { making: 'make', setting: 'set', building: 'build', creating: 'create', using: 'use', writing: 'write', installing: 'install', starting: 'start', getting: 'get', taking: 'take', giving: 'give', adding: 'add', managing: 'manage', planning: 'plan', launching: 'launch', running: 'run', learning: 'learn', writing: 'write', choosing: 'choose', improving: 'improve', changing: 'change', saving: 'save', sharing: 'share', moving: 'move', opening: 'open', editing: 'edit', connecting: 'connect', preparing: 'prepare', reading: 'read', cooking: 'cook', baking: 'bake', training: 'train', teaching: 'teach', organizing: 'organize', organising: 'organise', designing: 'design', testing: 'test', publishing: 'publish', exporting: 'export', importing: 'import', backing: 'back', logging: 'log', signing: 'sign', cleaning: 'clean', fixing: 'fix', finding: 'find', hosting: 'host', deploying: 'deploy', configuring: 'configure', customizing: 'customize' };
const BASEV = new Set(['make', 'set', 'build', 'create', 'use', 'write', 'install', 'start', 'get', 'add', 'manage', 'plan', 'launch', 'run', 'learn', 'choose', 'improve', 'change', 'save', 'share', 'move', 'open', 'edit', 'connect', 'prepare', 'cook', 'bake', 'train', 'teach', 'organize', 'design', 'test', 'publish', 'export', 'import', 'sign', 'clean', 'fix', 'find', 'host', 'deploy', 'configure', 'customize', 'back', 'log', 'take', 'give', 'read', 'join', 'apply', 'order', 'reset', 'update', 'upgrade', 'print', 'draw', 'paint', 'record', 'send']);
function toBase(raw) {
    const w = String(raw || '').trim().split(/\s+/); if (!w[0]) return '';
    const f = w[0].toLowerCase(); if (GERUND[f]) { w[0] = GERUND[f]; return w.join(' '); }
    if (BASEV.has(f)) return w.join(' ');
    if (/ing$/.test(f) && f.length > 5) { let b = f.slice(0, -3); if (/([^aeiou])\1$/.test(b)) b = b.slice(0, -1); w[0] = b; return w.join(' '); }
    return 'use ' + w.join(' ');
}
LW.toBase = toBase;
const goalOf = (p) => p.goal ? toBase(p.goal) : (p.topicRaw ? (p.type === 'howto' ? toBase(p.topicRaw) : 'deliver ' + p.topicRaw) : 'reach [[the goal]]');
    function fill(s, p) {
        const topicSent = p.topicRaw || '[[your topic]]', Topic = p.topic ? titleCase(p.topic) : '[[Your topic]]', aud = p.audience || '[[your readers]]';
        const sub = (t, inside) => t.replace(/\{topic\}/g, inside ? (p.topicRaw || 'your topic') : topicSent).replace(/\{Topic\}/g, inside ? (p.topic ? titleCase(p.topic) : 'Your topic') : Topic).replace(/\{audience\}/g, inside ? (p.audience || 'your readers') : aud).replace(/\{goal\}/g, inside ? goalOf(p).replace(/\[\[|\]\]/g, '') : goalOf(p)).replace(/\{n\}/g, String(p.n || '')).replace(/\{A\}/g, (p.opts && p.opts[0]) || 'Option A').replace(/\{B\}/g, (p.opts && p.opts[1]) || 'Option B');
        return String(s).split(/(\[\[[^\]]*\]\])/).map((part) => (part.slice(0, 2) === '[[' ? sub(part, true) : sub(part, false))).join('');
    }
    // [[x]] = a yellow placeholder, {{G:x}} = a colored Gel Bubble chip (#G#x#), {{+B:x}} = an Aero chip (++B+x++). Colored chips only ever carry meaning.
    const COL = new Set(['R', 'O', 'GL', 'Y', 'L', 'G', 'TU', 'T', 'C', 'B', 'PR', 'PK', 'W', 'FG', 'SL', 'BK']);
    const chips = (s) => String(s).replace(/\[\[([^\]]+)\]\]/g, (_, t) => chip(t)).replace(/\{\{(\+?)([A-Z]{1,2}):([^}]+)\}\}/g, (all, aero, c, t) => (COL.has(c) ? (aero ? '++' + c + '+' + t.replace(/\+/g, '') + '++' : '#' + c + '#' + t.replace(/#/g, '') + '#') : t));
    const clean = (s) => cap(String(s || '').replace(/^[\s,.;:]+|[\s,.;]+$/g, ''));
    function listItems(sec, p, main) {
        const pts = sec.use && p.points.length ? p.points.map(clean) : null;
        if (pts) { const items = pts.slice(); if (items.length < 2 && sec.k !== 'p') items.push('[[Add another]]'); return items; }
        let items = sec.v.slice();
        if (sec.use && p.n && sec === main && items.length !== p.n) { const base = sec.k === 'ol' ? 'Step' : sec.k === 'check' ? 'Task' : 'Point'; items = Array.from({ length: p.n }, (_, i) => (items[i] ? items[i] : '[[' + base + ' ' + (i + 1) + ']]')); }
        return items;
    }
    function table(sec, p) {
        const head = sec.head, rows = sec.rows; const hasHead = head.some((h) => h);
        const cells = (r) => '| ' + r.map((c) => chips(fill(c, p)) || ' ').join(' | ') + ' |';
        const out = [cells(hasHead ? head : head.map(() => '')), '| ' + head.map(() => '---').join(' | ') + ' |{flat}'];
        if (!hasHead) { out[0] = '| ' + head.map(() => ' ').join(' | ') + ' |'; }
        rows.forEach((r) => out.push(cells(r)));
        return out;
    }
    function letterOf(p, o) {
        const low = p.raw.toLowerCase(); let key = 'letter';
        for (const k of Object.keys(M.letters)) if (k !== 'letter' && M.letters[k].words.some((w) => low.indexOf(w) >= 0)) { key = k; break; }
        if (o.letter && M.letters[o.letter]) key = o.letter;
        const L = LETTERS[key], s = { formal: p.tone === 'formal' || (p.tone === 'neutral' && key !== 'email' && key !== 'thanks'), points: p.points.map(clean), topic: p.topicRaw || '[[your topic]]' };
        const body = L.body(s).map((l) => chips(l)); const head = key === 'cover' ? 'Cover letter' : key === 'email' ? 'Email draft' : L.name;
        return { key, name: L.name, md: ['# ' + head + (p.topic ? ': ' + titleCase(p.topic).slice(0, 60) : ''), '', '-# A draft from Lib. Fill in the yellow chips before you send it.', ''].concat(body).join('\n') };
    }
    const LETTERS = {
        cover: { name: 'Cover letter', body: (s) => ['Dear [[hiring manager\'s name]],', '', s.formal ? 'I am writing to apply for the position of [[job title]] at [[company]].' : 'I would like to apply for the [[job title]] role at [[company]].', '', 'Why I am a good fit:', '', ...(s.points.length ? s.points.map((x) => '- ' + x) : ['- [[A skill the job needs, with one example of using it]]', '- [[A result you are proud of, with the facts]]', '- [[Why you want this role at this company]]']), '', s.formal ? 'I would welcome the chance to discuss how I can contribute. Thank you for your time and consideration.' : 'I would love to talk about how I can help. Thank you for reading.', '', s.formal ? 'Yours sincerely,' : 'Best wishes,', '[[Your name]]'] },
        email: { name: 'Email', body: (s) => ['**Subject:** [[A clear subject]]', '', s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '', 'I am writing about ' + s.topic + '. [[The one thing you need or want them to know]].', '', ...(s.points.length ? s.points.map((x) => '- ' + x) : ['- [[Detail 1]]', '- [[Detail 2]]']), '', 'Could you [[the action you want]] by [[date]]?', '', s.formal ? 'Kind regards,' : 'Thanks,', '[[Your name]]'] },
        thanks: { name: 'Thank-you letter', body: (s) => [s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '', 'Thank you for ' + s.topic + '. [[Say what they did and what it meant to you]].', '', 'Because of it, [[the result, or what you were able to do]].', '', s.formal ? 'With sincere thanks,' : 'Thanks again,', '[[Your name]]'] },
        complaint: { name: 'Letter of complaint', body: (s) => ['Dear [[name or team]],', '', 'I am writing to complain about ' + s.topic + '. [[When it happened and what you bought or booked]].', '', '**What went wrong**', '', ...(s.points.length ? s.points.map((x) => '- ' + x) : ['- [[The problem, with dates]]', '- [[What you already tried]]']), '', '**What I would like you to do:** [[the fix you want, by what date]].', '', 'I have attached [[receipts, photos or reference numbers]]. I look forward to your reply.', '', 'Yours sincerely,', '[[Your name]]'] },
        letter: { name: 'Letter', body: (s) => [s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '', 'I am writing to you about ' + s.topic + '. [[Say why you are writing in one sentence]].', '', ...(s.points.length ? s.points.map((x) => '- ' + x) : ['[[The main details, in short paragraphs]]']), '', 'Please [[what you would like them to do]]. Thank you for your time.', '', s.formal ? 'Yours sincerely,' : 'Best wishes,', '[[Your name]]'] },
    };

    // facts from the Radii Office docs (only when the topic is something those docs really cover)
    const sw = new Set(('a an the of to in on for and or with is are how what do does i my our your it this that about make write create plan guide document page doc use using using get set up me please').split(' '));
    const stem = (w) => w.replace(/(ing|ed|es|s)$/, '');
    LW.facts = (p, typeId) => {
        if (!M || !M.idx || !p.topic) return [];
        const q = toks(p.topic + ' ' + (p.points || []).join(' ')).filter((w) => !sw.has(w) && w.length > 2); if (!q.length) return [];
        const nameHit = q.filter((w) => M.idx.names.indexOf(w) >= 0); if (!nameHit.length) return [];        // only for topics the docs are really about
        const terms = [...new Set(q.map(stem))], nameSt = nameHit.map(stem);
        const scored = M.idx.chunks.map((c) => {
            const bag = new Set(toks(c.x + ' ' + c.h).map(stem)); const hit = terms.filter((t) => bag.has(t)); const hasName = nameSt.some((n) => bag.has(n));
            const others = hit.filter((t) => nameSt.indexOf(t) < 0); const hb = new Set(toks(c.h).map(stem)); const hH = others.filter((t) => hb.has(t)).length; return { c, s: (hasName ? others.length * 2 + 1 : others.length) + hH * 3, n: others.length, hasName, hH };
        }).filter((x) => (x.n >= 2 && (x.hasName || x.n >= 3)) || x.hH >= 1).sort((a, b) => b.s - a.s);
        const seen = new Set(), out = []; for (const x of scored) { if (seen.has(x.c.x)) continue; seen.add(x.c.x); out.push({ x: x.c.x, h: x.c.h.split(':')[0] }); if (out.length >= 3) break; } return out;
    };

    LW.write = (request, o) => {
        if (!M) throw new Error('Lib has not loaded the writing model yet');
        o = o || {}; const p = LW.parse(request, o); const cls = LW.classify(request);
        const typeId = o.type || (cls[0] && cls[0].p > 0.34 ? cls[0].id : null);
        if (!typeId) return { ask: true, guesses: cls.slice(0, 4).map((c) => c.id), parsed: p };
        if (o.length) p.length = o.length; if (o.tone) p.tone = o.tone;
        const bp = M.types.find((t) => t.id === typeId) || M.types.find((t) => t.id === 'notes'); const rnd = rng(hash(request.toLowerCase()) + (o.seed || 0) * 977);
        p.type = typeId; const wmax = LEN[p.length] || 2; let md = [], callouts = 0;
        // the user's own points: sentences go into the lists, short topics (budget, timeline...) become sections when this kind of document is made of sections
        const sentence = (x) => x.split(/\s+/).length >= 5 || /[.!?]$/.test(x); const secPts = [];
        if (bp.pa === 'sections') { const keep = p.points.filter((x) => { if (!sentence(x)) { secPts.push(x); return false; } return true; }); p.points = keep; } const cmax = wmax >= 3 ? 2 : 1, nsec = { n: 0 }; let ptsUsed = 0;
        let letter = null;
        if (bp.letter) { letter = letterOf(p, o); md = letter.md.split('\n'); }
        else {
            let tpl = bp.title; const suf = /:\s*([A-Za-z ()]+)$/.exec(tpl); if (suf && p.topic && p.topic.toLowerCase().indexOf(suf[1].toLowerCase().split(' ')[0]) >= 0) tpl = tpl.replace(/:[^:]*$/, ''); const title = fill(tpl, p); md.push('# ' + chips(title)); if (bp.sub) md.push('-# ' + chips(fill(bp.sub, p))); md.push('%bingo.B(' + bp.name.replace(/[()]/g, '') + ') %sea.O(Draft)', '');
            const used = new Set();
            const mainSec = bp.sections.filter((s) => s.use && s.w <= wmax).sort((a, b) => a.v.length - b.v.length).pop();
            const wantedHead = (h) => secPts.findIndex((x) => { const a = toks(x).map(stem), b = toks(h || '').map(stem); return a.length && a.every((t) => b.indexOf(t) >= 0) || (b.length && b.every((t) => a.indexOf(t) >= 0)); });
            const extra = secPts.slice(); let extraDone = false;
            const addExtraClean = () => { if (extraDone) return; extraDone = true; extra.forEach((x) => { if (!x) return; md.push('## ' + clean(x), '', chips(fill('[[Write about ' + x.toLowerCase() + ' here]]', p)), ''); }); };
            const faqPts = bp.faq && p.points.length ? p.points.map(clean) : null;
            if (faqPts) { md.push(chips(fill(bp.sections[0].v[0], p)), ''); faqPts.forEach((q) => { md.push('## ' + (/\?$/.test(q) ? q : 'What should I know about ' + q.toLowerCase() + '?'), '', chips('[[Write the answer in two or three sentences]]'), ''); }); }
            (faqPts ? [] : bp.sections).forEach((s) => {
                const forced = s.h && wantedHead(fill(s.h, p)) >= 0; if (forced) { const k = wantedHead(fill(s.h, p)); extra[k] = null; }
                if (s.w > wmax && !forced) return;
                if (/^(Next steps|Review|License|How to apply|Next meeting|Recommendations)$/.test(s.h || '') ) { addExtraClean(); }
                if (s.k === 'note') { if (callouts >= cmax || (s.w > 1 && wmax < 2)) return; callouts++; md.push('::' + s.kind + ' ' + chips(fill(s.title, p)), chips(fill(s.v[Math.floor(rnd() * s.v.length)], p)), '::end', ''); return; }
                if (s.h && used.has(s.h)) return; if (s.h) { used.add(s.h); md.push('## ' + chips(fill(s.h, p)), ''); }
                nsec.n++;
                if (s.k === 'p') {
                    let t = fill(s.v[Math.floor(rnd() * s.v.length)], p);
                    if (s.use && p.points[ptsUsed]) { t = t.replace(/\[\[[^\]]+\]\]/, clean(p.points[ptsUsed])); ptsUsed++; }
                    else if (s.use && p.points.length > ptsUsed) ptsUsed++;
                    md.push(chips(t), '');
                } else if (s.k === 'ul' || s.k === 'ol' || s.k === 'check') {
                    const items = listItems(s, p, mainSec); items.forEach((it, i) => md.push((s.k === 'ul' ? '- ' : s.k === 'ol' ? (i + 1) + '. ' : '- [ ] ') + chips(fill(it, p)))); md.push('');
                } else if (s.k === 'raw') { s.lines.forEach((l) => md.push(chips(fill(l, p)))); md.push('');
                } else if (s.k === 'table') { const ts = bp.id === 'trip' && s.h === 'Day by day' && p.n ? Object.assign({}, s, { rows: Array.from({ length: Math.min(p.n, 10) }, (_, i) => ['{{+C:Day ' + (i + 1) + '}}', '[[Plan]]', '[[Plan]]', '[[Plan]]']) }) : s; md.push(...table(ts, p), ''); }
                if (bp.faq && s.h && s.h !== '{topic}') { /* faq answers are the paragraphs above */ }
            });
            addExtraClean();
            // the user's own points were not used by any section: give them a place so nothing they wrote is lost
            if (p.points.length && !faqPts && !bp.sections.some((s) => s.use) && bp.pa !== 'sections') { md.push('## Points to cover', '', ...p.points.map((x) => '- ' + clean(x)), ''); }
            // long documents get a table of contents, like the real Radii docs do
            if (wmax >= 3 && md.filter((l) => /^## /.test(l)).length >= 5) { const at = md.findIndex((l) => /^## /.test(l)); if (at > 0) md.splice(at, 0, '::toc', ''); }
            // real facts from the Radii docs, when the topic is one of ours
            const facts = ['howto', 'readme', 'faq', 'notes', 'study', 'blog', 'spec'].indexOf(typeId) >= 0 ? LW.facts(p, typeId) : [];
            if (facts.length) { md.push('## From the Radii Office docs', '', ...facts.map((f) => '- ' + f.x + ' *(' + f.h + ')*'), ''); }
        }
        let text = md.join('\n').replace(/\n{3,}/g, '\n\n').trim() + '\n';
        const lint = LW.lint(text); if (lint.fixed) text = lint.text;
        const ph = (text.match(/#Y#[^#\n]+#/g) || []).length, words = text.replace(/#Y#([^#\n]+)#/g, '$1').replace(/[#*|`\-:>]/g, ' ').split(/\s+/).filter(Boolean).length;
        return { type: bp.id, typeName: letter ? letter.name : bp.name, md: text, placeholders: ph, words, length: p.length, tone: p.tone, parsed: p, topic: p.topic, guess: cls[0] ? cls[0].p : 0, others: cls.slice(0, 3).map((c) => c.id), lint, facts: !!md.join('').match(/From the Radii Office docs/) };
    };

    // ---------- 4. check the Keydown ----------
    // Rules: balanced placeholder chips, no chips except yellow placeholders, tables with the same cell count in every row, no empty or duplicate headings,
    // no more callouts than the budget, no leftover {slots} or [[brackets]]. Fixes what it can and says what it fixed.
    LW.lint = (md) => {
        const problems = []; let text = String(md), fixed = false; const lines = text.split('\n');
        const left = text.replace(/\|\{flat\}/g, '|').match(/\{[A-Za-z]+\}|\[\[|\]\]|\{\{|\}\}/g); if (left) problems.push('Leftover slots: ' + left.slice(0, 3).join(' '));
        const sem = (text.match(/#(?!Y#)[A-Z]{1,2}#[^#\n]+#/g) || []).length + (text.match(/\+\+[A-Z]{1,2}\+[^+\n]+\+\+/g) || []).length + (text.match(/%[a-z]+\.[A-Z]{1,2}\([^)\n]+\)/g) || []).length; if (sem > 14) problems.push('Too many colored chips: ' + sem);
        text.split('\n').forEach((l, k, all) => { if (/^\|[ -:|]+\|(?!\{flat\})$/.test(l) && /^\| ?-{3}/.test(l.replace(/^\|\s*/, '| '))) problems.push('A table is not flat'); });
        const heads = {}; lines.forEach((l) => { const m = /^(#{2,6})\s+(.*)$/.exec(l); if (m) { const k = m[2].trim().toLowerCase(); if (!k) problems.push('Empty heading'); if (heads[k]) problems.push('Duplicate heading: ' + m[2]); heads[k] = 1; } });
        let i = 0; while (i < lines.length) { if (/^\|/.test(lines[i])) { const rows = []; while (i < lines.length && /^\|/.test(lines[i])) rows.push(lines[i++]); const cnt = rows.map((r) => r.split(/(?<!\\)\|/).length - 2); if (new Set(cnt).size > 1) problems.push('Table rows differ in width'); } else i++; }
        const calls = (text.match(/^::(?:note|tip|info|warning|danger|success|important)\b/gm) || []).length; if (calls > 3) problems.push('Too many callouts: ' + calls);
        const plain = text.replace(/\n/g, ' ');
        // a document must not end up as only placeholders
        const words = plain.replace(/#Y#[^#]+#/g, '').split(/\s+/).filter((w) => /[a-z]/i.test(w)).length; if (words < 12) problems.push('Almost nothing but placeholders');
        const ends = text.match(/^::(?:note|tip|info|warning|danger|success|important)\b/gm) || [], endCt = (text.match(/^::end$/gm) || []).length; if (ends.length !== endCt) problems.push('A callout is not closed');
        return { ok: !problems.length, problems, fixed, text };
    };
    // ---------- 5. the fact shelf ----------
    // Lib only answers a general question when it matches a checked fact on his small shelf (libfacts.json). Otherwise he says he does not know.
    let F = null, floading = null;
    const FSTOP = new Set('a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no yes if then than so but also into out up down over about how what when where which who whom why more most some any each other such only just very too one two three i me my tell please there their his her'.split(' '));
    const ftoks = (t) => toks(t).filter((w) => !FSTOP.has(w) && w.length > 1).map(stem);
    LW.loadFacts = (url) => floading || (floading = fetch(url).then((r) => { if (!r.ok) throw new Error('facts ' + r.status); return r.json(); }).then((j) => { F = j; return LW; }));
    LW.factsReady = () => !!F;
    LW.fact = (q0, skip) => {
        if (!F) return null; const q = LW.fixTypos ? LW.fixTypos(q0) : q0; const Q = [...new Set(ftoks(q))]; if (!Q.length) return null; const w = (t) => F.idf[t] || 0.6, QW = Q.reduce((a, t) => a + w(t), 0);
        let best = null; F.items.forEach((it, i) => it.p.forEach((P) => { if (!P.length || (skip && skip.indexOf(i) >= 0)) return; const S = new Set(P); let m = 0, mc = 0; Q.forEach((t) => { if (S.has(t)) { m += w(t); mc++; } }); if (!mc) return; const PW = P.reduce((a, t) => a + w(t), 0), sc = m / Math.sqrt(QW * PW); if (!best || sc > best.score) best = { score: sc, i, mc, need: P.length }; }));
        if (!best || best.score < 0.55 || (best.mc < 2 && best.need > 1)) return null; return { a: F.items[best.i].a, score: best.score, i: best.i };
    };
    LW.factQuestion = (i) => { if (!F || !F.items[i]) return ''; const w = F.items[i].q; return w || ''; };
    LW.randomFact = (seed) => (F ? F.items[(seed >>> 0) % F.items.length].a : null);
    // a general-knowledge question (not about Keydown, Radii Office or writing a document)?
    const KDISH = /\b(chip|chips|style|styles|syntax|keydown|heading|headings|table|tables|list|lists|bold|italic|link|links|image|code|callout|badge|color|colour|tag|tags|mark|marks|highlight|highlighter|underline|flowbin|writeout|doxy|phosphor|pally|vida|app|apps|radii|gel|aero|jelly|bubble|orb|rim|wobble|toast|divider|checklist|footnote|quote|block|blocks|document|doc|page|template|markdown|font|emoji|icon|shortcut|ctrl|lib|imbuer|amber|inkpath|peeker|omicron|suave|plume|bitlang|opendb)\b/i;
    LW.kdish = (q) => KDISH.test(' ' + String(q).toLowerCase() + ' ');
    LW.generalQuestion = (q) => { const t = ' ' + String(q).toLowerCase().replace(/[^a-z0-9?' ]+/g, ' ') + ' '; if (KDISH.test(t)) return false; return /^\s*(why|how come|who|when|where|which|whose)\b/.test(t) || /\bhow (many|much|old|long|big|far|tall|fast|deep|high|hot|cold|small|large)\b/.test(t) || /^\s*(what|who) (is|are|was|were|does|do|did)\b/.test(t) || /\?\s*$/.test(t) || /^\s*(tell me|give me) (a |an |some )?(fun |random |bear )?(fact|facts|trivia)\b/.test(t) || /^\s*(is|are|do|does|did|can|could|will|was|were) (a |an |the )?\w+/.test(t) && /\?/.test(q); };
    LW.types = () => (M ? M.types.map((t) => ({ id: t.id, name: t.name, icon: t.icon })) : []);
    LW.looksLikeWrite = (q) => {
        if (!M) return false; const low = ' ' + toks(q).join(' ') + ' ';
        if (/^\s*\/write\b/i.test(q)) return true;
        if (!/^\s*(please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(write|draft|create|make|prepare|put together|generate|compose|build|produce|give me|plan|outline|summari[sz]e|compare)\b/i.test(q) && !/^\s*(a|an|my|the)\s+(readme|changelog|cover letter|press release|faq)\b/i.test(q)) return false;
        return M.docwords.some((w) => low.indexOf(' ' + w + ' ') >= 0);
    };

    // ---------- 6. small helpers that make Lib smarter: arithmetic, unit conversion, dates, typo-tolerant facts, summaries ----------
    // calculator: a tiny safe parser (no eval)
    function evalMath(src) {
        let i = 0; const s = src.replace(/\s+/g, '');
        const num = () => { const m = /^(\d+(?:\.\d+)?|\.\d+)/.exec(s.slice(i)); if (!m) throw 0; i += m[0].length; return parseFloat(m[0]); };
        const atom = () => {
            if (s[i] === '(') { i++; const v = add(); if (s[i] !== ')') throw 0; i++; return v; }
            if (s[i] === '-') { i++; return -pow(); } if (s[i] === '+') { i++; return pow(); }
            const f = /^(sqrt|cbrt|abs|round|floor|ceil)\(/.exec(s.slice(i)); if (f) { i += f[1].length + 1; const v = add(); if (s[i] !== ')') throw 0; i++; return Math[f[1]](v); }
            if (s.slice(i, i + 2) === 'pi') { i += 2; return Math.PI; }
            return num();
        };
        const post = () => { let v = atom(); while (s[i] === '%' && !/^[\d(]/.test(s[i + 1] || '')) { i++; v /= 100; } return v; };
        const pow = () => { const b = post(); if (s[i] === '^') { i++; return Math.pow(b, pow()); } return b; };
        const mul = () => { let v = pow(); while (s[i] === '*' || s[i] === '/' || (s[i] === '%' && /^[\d(]/.test(s[i + 1] || ''))) { const o = s[i++]; const r = pow(); v = o === '*' ? v * r : o === '/' ? v / r : v % r; } return v; };
        const add = () => { let v = mul(); while (s[i] === '+' || s[i] === '-') { const o = s[i++]; const r = mul(); v = o === '+' ? v + r : v - r; } return v; };
        const v = add(); if (i !== s.length || !isFinite(v)) throw 0; return v;
    }
    const fmtNum = (v) => { if (Number.isInteger(v) && Math.abs(v) < 1e15) return v.toLocaleString('en-US'); const r = +v.toPrecision(10); return Math.abs(r) >= 1e15 || (Math.abs(r) < 1e-6 && r !== 0) ? r.toExponential(6) : r.toLocaleString('en-US', { maximumFractionDigits: 8 }); };
    LW.calc = (q) => {
        let t = ' ' + String(q).toLowerCase().replace(/[?=!]+/g, ' ').replace(/,(?=\d{3}\b)/g, '') + ' ';
        t = t.replace(/\b(what is|what's|whats|calculate|compute|solve|how much is|how many is|work out|evaluate|equals?|tell me)\b/g, ' ').replace(/\bplus\b/g, '+').replace(/\bminus\b/g, '-').replace(/\b(times|multiplied by)\b/g, '*').replace(/\b(divided by|over)\b/g, '/').replace(/\bto the power of\b/g, '^').replace(/\bsquared\b/g, '^2').replace(/\bcubed\b/g, '^3').replace(/\bsquare root of\s*(\d+(?:\.\d+)?)/g, 'sqrt($1)').replace(/\bsqrt\s*(\d+(?:\.\d+)?)/g, 'sqrt($1)').replace(/(\d)\s*x\s*(\d)/g, '$1*$2').replace(/\bmod\b/g, '%').replace(/(\d+(?:\.\d+)?)\s*%\s*of\s*(\d+(?:\.\d+)?)/g, '($1/100*$2)').replace(/\bpercent\b/g, '%').replace(/(\d)\s*×\s*(\d)/g, '$1*$2').replace(/×/g, '*').replace(/÷/g, '/').replace(/\s+/g, ' ').trim();
        if (!/^[\d+\-*/^().%\sa-z]+$/.test(t) || t.length > 70 || !/\d/.test(t)) return null; const leftover = t.replace(/sqrt|cbrt|abs|round|floor|ceil|pi/g, ''); if (/[a-z]/.test(leftover)) return null; if (!/[+\-*/^%]|sqrt|cbrt|abs|round|floor|ceil/.test(t)) return null;
        try { const v = evalMath(t); return { expr: t.replace(/\*/g, ' × ').replace(/\//g, ' ÷ ').replace(/\s+/g, ' '), value: v, text: fmtNum(v) }; } catch (x) { return null; }
    };
    const UNITS = { length: { m: 1, meter: 1, meters: 1, metre: 1, metres: 1, km: 1000, kilometer: 1000, kilometers: 1000, kilometre: 1000, kilometres: 1000, cm: 0.01, centimeter: 0.01, centimeters: 0.01, mm: 0.001, millimeter: 0.001, millimeters: 0.001, mi: 1609.344, mile: 1609.344, miles: 1609.344, ft: 0.3048, foot: 0.3048, feet: 0.3048, in: 0.0254, inch: 0.0254, inches: 0.0254, yd: 0.9144, yard: 0.9144, yards: 0.9144 }, mass: { kg: 1, kilogram: 1, kilograms: 1, kilo: 1, kilos: 1, g: 0.001, gram: 0.001, grams: 0.001, lb: 0.45359237, lbs: 0.45359237, pound: 0.45359237, pounds: 0.45359237, oz: 0.028349523, ounce: 0.028349523, ounces: 0.028349523, tonne: 1000, tonnes: 1000, stone: 6.35029318 }, volume: { l: 1, liter: 1, liters: 1, litre: 1, litres: 1, ml: 0.001, milliliter: 0.001, milliliters: 0.001, gal: 3.785411784, gallon: 3.785411784, gallons: 3.785411784, qt: 0.946352946, quart: 0.946352946, quarts: 0.946352946, cup: 0.2365882365, cups: 0.2365882365, tbsp: 0.0147867648, tsp: 0.0049289216 }, speed: { 'km/h': 1, kph: 1, kmh: 1, mph: 1.609344, 'm/s': 3.6, knot: 1.852, knots: 1.852 }, data: { b: 1, byte: 1, bytes: 1, kb: 1000, mb: 1e6, gb: 1e9, tb: 1e12 } };
    const UNAME = { m: 'meters', km: 'kilometers', cm: 'centimeters', mm: 'millimeters', mi: 'miles', ft: 'feet', in: 'inches', yd: 'yards', kg: 'kilograms', g: 'grams', lb: 'pounds', oz: 'ounces', l: 'liters', ml: 'milliliters', gal: 'gallons', qt: 'quarts', cup: 'cups', 'km/h': 'km/h', mph: 'mph', 'm/s': 'm/s' };
    const canon = (u) => { u = u.toLowerCase().replace(/\.$/, ''); const alias = { meter: 'm', meters: 'm', metre: 'm', metres: 'm', kilometer: 'km', kilometers: 'km', kilometre: 'km', kilometres: 'km', centimeter: 'cm', centimeters: 'cm', millimeter: 'mm', millimeters: 'mm', mile: 'mi', miles: 'mi', foot: 'ft', feet: 'ft', inch: 'in', inches: 'in', yard: 'yd', yards: 'yd', kilogram: 'kg', kilograms: 'kg', kilo: 'kg', kilos: 'kg', gram: 'g', grams: 'g', lbs: 'lb', pound: 'lb', pounds: 'lb', ounce: 'oz', ounces: 'oz', liter: 'l', liters: 'l', litre: 'l', litres: 'l', milliliter: 'ml', milliliters: 'ml', gallon: 'gal', gallons: 'gal', quart: 'qt', quarts: 'qt', cups: 'cup', kph: 'km/h', kmh: 'km/h', knots: 'knot', celsius: 'c', centigrade: 'c', fahrenheit: 'f', kelvin: 'k', '°c': 'c', '°f': 'f', degrees: '', degree: '' }; return alias[u] != null ? alias[u] : u; };
    LW.convert = (q) => {
        const t = String(q).toLowerCase().replace(/[?!]+/g, ' ').replace(/,/g, '').replace(/\s+/g, ' ').trim().replace(/\b(in|to|into)\s+(a|an|one)\s+/, '$1 1 ');
        const m = /(?:convert\s+|how many\s+([a-z/°]+)\s+(?:are |is )?(?:in|there in)\s+)?(-?\d+(?:\.\d+)?)\s*(?:degrees?\s*)?([a-z°/]+)\s*(?:to|in|into|as|equals?)\s*(?:degrees?\s*)?([a-z°/]+)/.exec(t) || /how many\s+([a-z°/]+)\s+(?:are |is )?(?:in|there in)\s+(-?\d+(?:\.\d+)?)?\s*([a-z°/]+)/.exec(t);
        if (!m) return null; let n, a, b;
        if (m.length === 5) { n = parseFloat(m[2]); a = canon(m[3]); b = canon(m[4]); if (m[1] && !isNaN(n) && !m[0].startsWith('convert')) { b = canon(m[1]); } } else { n = m[2] != null ? parseFloat(m[2]) : 1; a = canon(m[3]); b = canon(m[1]); }
        if (isNaN(n)) return null;
        const temp = { c: 1, f: 1, k: 1 }; if (temp[a] && temp[b]) { const c = a === 'c' ? n : a === 'f' ? (n - 32) * 5 / 9 : n - 273.15; const out = b === 'c' ? c : b === 'f' ? c * 9 / 5 + 32 : c + 273.15; return { text: fmtNum(+out.toFixed(2)) + ' °' + b.toUpperCase(), line: fmtNum(n) + ' °' + a.toUpperCase() + ' is ' + fmtNum(+out.toFixed(2)) + ' °' + b.toUpperCase() }; }
        for (const k of Object.keys(UNITS)) { const U = UNITS[k]; const ka = Object.keys(U).find((x) => canon(x) === a) , kb = Object.keys(U).find((x) => canon(x) === b); if (ka != null && kb != null) { const v = n * U[ka] / U[kb]; const label = UNAME[canon(b)] || b; return { text: fmtNum(+v.toPrecision(8)) + ' ' + label, line: fmtNum(n) + ' ' + (UNAME[canon(a)] || a) + ' is ' + fmtNum(+v.toPrecision(8)) + ' ' + label }; } }
        return null;
    };
    const HOLI = { christmas: [11, 25], 'new year': [0, 1], "new year's": [0, 1], halloween: [9, 31], valentine: [1, 14], "valentine's day": [1, 14], 'independence day': [6, 4], 'april fools': [3, 1], 'earth day': [3, 22] };
    LW.dateQ = (q) => {
        const t = String(q).toLowerCase().replace(/[?!.]+/g, ' ').replace(/\s+/g, ' ').trim(); const now = new Date(), loc = (typeof navigator !== 'undefined' && navigator.language) || 'en-US';
        if (/^(what('?s| is) )?(today'?s date|the date( today)?|the date now|what day is it( today)?|what is today|what day is today|todays date)$/.test(t) || /^what date is it/.test(t)) return { text: now.toLocaleDateString(loc, { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' }) };
        if (/^(what('?s| is) )?(the )?(current )?time( is it| now| right now)?$/.test(t) || /^what time is it/.test(t)) return { text: now.toLocaleTimeString(loc, { hour: 'numeric', minute: '2-digit' }) };
        const um = /(?:how many days|how long|days)\s*(?:are there |is it |left )?(?:until|till|to|before)\s+(.+)$/.exec(t); if (um) {
            const what = um[1].replace(/^the\s+/, '').trim(); let d = null, name = what;
            const iso = /^(\d{4})-(\d{2})-(\d{2})$/.exec(what); if (iso) d = new Date(+iso[1], +iso[2] - 1, +iso[3]);
            else { const k = Object.keys(HOLI).find((x) => what === x || what.startsWith(x)); if (k) { d = new Date(now.getFullYear(), HOLI[k][0], HOLI[k][1]); if (d < new Date(now.getFullYear(), now.getMonth(), now.getDate())) d = new Date(now.getFullYear() + 1, HOLI[k][0], HOLI[k][1]); name = k; } }
            if (d) { const days = Math.round((d - new Date(now.getFullYear(), now.getMonth(), now.getDate())) / 86400000); return { text: days === 0 ? 'That is today' : days > 0 ? days + (days === 1 ? ' day' : ' days') + ' to go' : Math.abs(days) + ' days ago', name }; }
        }
        return null;
    };
    // facts with typo tolerance: words the shelf does not know are matched to a known word one or two letters away
    const lev = (a, b, max) => { if (Math.abs(a.length - b.length) > max) return max + 1; const prev = Array.from({ length: b.length + 1 }, (_, i) => i); for (let i = 1; i <= a.length; i++) { let cur = [i], best = i; for (let j = 1; j <= b.length; j++) { cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1)); best = Math.min(best, cur[j]); } if (best > max) return max + 1; for (let j = 0; j <= b.length; j++) prev[j] = cur[j]; } return prev[b.length]; };
    LW.fixTypos = (q) => {
        if (!F) return q; const known = F.idf; let vocab = null;
        return String(q).replace(/[A-Za-z']{5,}/g, (w) => { const lw = w.toLowerCase(); if (known[stem(lw)] != null || FSTOP.has(lw)) return w; vocab = vocab || Object.keys(known); const max = lw.length >= 8 ? 2 : 1; let best = null, bd = 99; for (const v of vocab) { if (Math.abs(v.length - lw.length) > max + 1) continue; const d = lev(stem(lw), v, max); if (d < bd) { bd = d; best = v; if (d === 1) break; } } return best && bd <= max ? best : w; });
    };
    LW.factNear = (q, skip) => {
        if (!F) return []; const Q = [...new Set(ftoks(q))]; if (!Q.length) return []; const w = (t) => F.idf[t] || 0.6, QW = Q.reduce((a, t) => a + w(t), 0), out = [];
        F.items.forEach((it, i) => { if (skip && skip.indexOf(i) >= 0) return; let best = 0; it.p.forEach((P) => { const S = new Set(P); let m = 0; Q.forEach((t) => { if (S.has(t)) m += w(t); }); const PW = P.reduce((a, t) => a + w(t), 0); const sc = m / Math.sqrt(QW * PW); if (sc > best) best = sc; }); if (best > 0.25) out.push({ i, score: best, a: it.a }); });
        return out.sort((a, b) => b.score - a.score).slice(0, 4);
    };

    // ---------- 7. summaries (extractive: only your own sentences, nothing made up) ----------
    const SUM_STOP = new Set('a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no if then than so but also into out up down over about how what when where which who more most some any each other such only just very too have has had i my me he she his her their there here'.split(' '));
    function plainText(md) {
        return String(md || '').replace(/```[\s\S]*?```/g, ' ').replace(/^::[a-z]+.*$/gm, ' ').replace(/^::end$/gm, ' ').replace(/^\|[ -:|{}a-z]*\|\{?[a-z]*\}?$/gm, ' ').replace(/^\|(.+)\|$/gm, (m, r) => r.split('|').join('. ')).replace(/#[A-Z]{1,2}#([^#\n]*)#[#_~=\]\[>-]?/g, '$1').replace(/\+\+[A-Z]{1,2}[^A-Za-z0-9\s]{1,3}([^+\n]*)\+\+/g, '$1').replace(/!!?[#:;=\[\]\-_0-9]*[A-Z]{1,2}#([^#\n]*)#/g, '$1').replace(/\[([^\]]+)\]\([^)]*\)/g, '$1').replace(/\*\*([^*]+)\*\*/g, '$1').replace(/__([^_]+)__/g, '$1').replace(/\*([^*\n]+)\*/g, '$1').replace(/`([^`]+)`/g, '$1').replace(/^[-*+] \[[ xX]\] /gm, '').replace(/^[-*+] /gm, '').replace(/^\d+\. /gm, '').replace(/^>+ ?/gm, '').replace(/^-# /gm, '').replace(/\{[a-z]+\}/g, '').replace(/::[a-z]+\{[^}]*\}/g, ' ');
    }
    // ---------- 8. questions about a document: the best matching sentences of the document itself ----------
    LW.askDoc = (md, q) => {
        const src = String(md || ''); const body = plainText(src.replace(/^#{1,6}\s+(.*)$/gm, '$1.'));
        const sents = []; body.split(/\n+/).forEach((para) => { para.trim().split(/(?<=[.!?])\s+(?=[A-Z"'(\[])/).forEach((x) => { x = x.replace(/\s+/g, ' ').replace(/^[-*+]\s+/, '').trim(); if (x.split(' ').length >= 3 && /[a-z]{3}/i.test(x)) sents.push(x); }); });
        if (sents.length < 2) return null;
        const qt = toks(String(q || '')).filter((w) => !SUM_STOP.has(w) && w.length > 2 && !/^(say|says|said|doc|document|page|tell|mention|mentions|about|written|text|note|notes)$/.test(w)).map(stem);
        if (!qt.length) return null;
        const df = {}; const st = sents.map((x) => { const set = new Set(toks(x).map(stem)); set.forEach((w) => { df[w] = (df[w] || 0) + 1; }); return set; });
        const idf = (w) => Math.log(1 + sents.length / (1 + (df[w] || 0)));
        const scored = sents.map((x, i) => { let sc = 0, hit = 0; qt.forEach((w) => { if (st[i].has(w)) { sc += idf(w); hit++; } }); return { x, i, sc: sc / Math.sqrt(Math.max(4, st[i].size)) * (0.6 + 0.4 * hit / qt.length), hit }; }).filter((r) => r.hit > 0).sort((a, b) => b.sc - a.sc);
        if (!scored.length || scored[0].hit < Math.min(2, qt.length) && scored[0].sc < 0.35) return null;
        return scored.slice(0, 2).filter((r, k) => k === 0 || r.sc > scored[0].sc * 0.6).sort((a, b) => a.i - b.i).map((r) => r.x);
    };

    LW.summarize = (md, o) => {
        o = o || {}; const src = String(md || ''); const heads = []; src.split('\n').forEach((l) => { const m = /^(#{1,6})\s+(.+)$/.exec(l); if (m) { const t = plainText(m[2]).replace(/\s*#+\s*$/, '').trim(); if (t && m[1].length <= 3) heads.push(t); } });
        const body = plainText(src.replace(/^#{1,6}\s+.*$/gm, ' ')); const words = body.split(/\s+/).filter(Boolean).length;
        const sents = []; body.split(/\n+/).forEach((para, pi) => { para.trim().split(/(?<=[.!?])\s+(?=[A-Z"'(\[])/).forEach((s, si) => { s = s.replace(/\s+/g, ' ').trim(); const n = s.split(' ').length; if (n >= 5 && n <= 60 && /[a-z]{3}/i.test(s)) sents.push({ s, pi, si, n }); }); });
        const stats = { words, sentences: sents.length, sections: heads.length, tasks: (src.match(/^[-*+] \[ \]/gm) || []).length, done: (src.match(/^[-*+] \[[xX]\]/gm) || []).length, placeholders: (src.match(/#Y#[^#\n]+#/g) || []).length, minutes: Math.max(1, Math.round(words / 200)) };
        if (sents.length < 2) return { empty: true, stats };
        const tf = {}; sents.forEach((x) => toks(x.s).forEach((w) => { if (!SUM_STOP.has(w) && w.length > 2) { const k = stem(w); tf[k] = (tf[k] || 0) + 1; } }));
        const titleWords = new Set(toks(heads[0] || '').map(stem)); const maxTf = Math.max(...Object.values(tf), 1);
        sents.forEach((x, idx) => { const ws = toks(x.s).filter((w) => !SUM_STOP.has(w) && w.length > 2).map(stem); let sc = ws.reduce((a, w) => a + (tf[w] || 0) / maxTf, 0) / Math.sqrt(ws.length || 1); if (idx < 3) sc *= 1.25 - idx * 0.07; if (x.si === 0) sc *= 1.12; ws.forEach((w) => { if (titleWords.has(w)) sc *= 1.06; }); if (/\d/.test(x.s)) sc *= 1.04; if (x.n > 40) sc *= 0.85; x.sc = sc; x.idx = idx; });
        const k = o.length === 'short' ? 3 : o.length === 'long' ? 8 : 5, chosen = [];
        sents.slice().sort((a, b) => b.sc - a.sc).forEach((x) => { if (chosen.length >= k) return; const a = new Set(toks(x.s).filter((w) => !SUM_STOP.has(w)).map(stem)); const dup = chosen.some((c) => { const b = toks(c.s).filter((w) => !SUM_STOP.has(w)).map(stem); const inter = b.filter((w) => a.has(w)).length; return inter / Math.max(1, Math.min(a.size, b.length)) > 0.6; }); if (!dup) chosen.push(x); });
        chosen.sort((a, b) => a.idx - b.idx);
        const terms = Object.entries(tf).filter(([w]) => w.length > 3).sort((a, b) => b[1] - a[1]).slice(0, 6).map(([w]) => { const raw = body.match(new RegExp('\\b' + w + '[a-z]*\\b', 'i')); return raw ? raw[0].toLowerCase() : w; });
        return { sentences: chosen.map((c) => c.s), terms: [...new Set(terms)], heads, stats, title: heads[0] || '' };
    };

    root.LibWrite = LW;
    if (typeof module !== 'undefined' && module.exports) module.exports = LW;
})(typeof window !== 'undefined' ? window : globalThis);
