/* Ask Lib (Unlicense / CC0): Lib, the nerdy bear, answers questions about Keydown.
   Lib "trains" on Keydown when you first open him: he reads the chip catalog (kdcatalog.js, made from Keydown.guide()) and a set of hand-written Keydown topics,
   builds a small search index, and then answers by name ("Gel Bubble Chip"), by syntax (#C#text# or ++R+text++) or by topic ("how do I make a heading").
   Every answer is written in Keydown and drawn with the real Keydown engine, so the examples are live chips. Nothing leaves your browser. */
(function (root) {
    'use strict';
    const FB = root.Flowbin; const UI = FB.ui; const h = UI.h, ico = UI.ico;
    const Lib = FB.lib = {};

    // ---------- what Lib knows by heart ----------
    const T = (name, keys, text, sample) => ({ name, keys, text, sample });
    const TOPICS = [
        T('Headings', 'heading headings title h1 h2 h3 header mega big subtext small dim', 'Start a line with `#` marks. One `#` is the biggest heading, six `######` the smallest.\n\n```\n# Heading 1\n## Heading 2\n### Heading 3\n#= Mega header\n-# A small dim line\n```\n\nIn Flowbin headings are always plain: they keep their size and weight but have no color or decoration. `#=` makes a mega header and `-#` a small dim line.', '## Heading 2\n'),
        T('Bold and italic', 'bold italic emphasis strong slant', 'Wrap words in `**double stars**` for **bold** and `*single stars*` for *italic*. Press Ctrl B or Ctrl I in the editor to wrap the selection.', '**bold** and *italic*'),
        T('Underline, strike and wavy', 'underline strike strikethrough through wavy squiggle line under', 'Three line styles that are Keydown only:\n\n- `__underlined__` gives __underlined__\n- `-_struck through_-` gives -_struck through_-\n- `~_wavy_~` gives ~_wavy_~', '__underlined__ -_struck_- ~_wavy_~'),
        T('Highlights and pens', 'highlight highlighter pen marker annotate ink select box bracket brackets underline strike pens', 'The Gel pens mark words in 13 colors. Put the color letter between `#` marks:\n\n- `#Y#highlight##` is a gel highlight\n- `#R#underline#_` underlines, `#R#strike#~` strikes through\n- `#B#box#=` draws a box, `#G#text#]` adds corner brackets, `#P#select#-` selects\n- `#R(ink)` writes in colored ink\n\nColors: R red, O orange, Y yellow, G green, C cyan, B blue, P purple, K pink and more.', '#Y#highlight## #R#box#= #B(ink)'),
        T('Chips', 'chip chips pill label tag colorful gel aero jelly families', 'Chips are small colored labels around your words, and Keydown has hundreds of families: Bubble `#C#text#`, Aero `++C+text++`, Gel orb `=Y=text=Y=`, Jelly `#/C/text/` and many more. Each family comes in about 16 colors. The color is a letter like `R` red, `O` orange, `Y` yellow, `G` green, `C` cyan, `B` blue, `P` purple.\n\nPress the **Chips** button in the editor to browse every style, hover a circle for its name and click it to see the same style in other colors.', '#C#bubble# ++O+aero++ #/G/jelly/'),
        T('Lists and bullets', 'list lists bullet bullets numbered checklist todo task indent', 'Lists start with a mark:\n\n```\n- a bullet\n+ another style\n. and another\n1. a numbered step\n- [ ] a checklist item\n- [x] a finished one\n|one indent step\n```\n\nThe bullet marks `- + . ~ =` each have their own look.', '- one\n- two\n- [ ] tick me'),
        T('Quotes and callouts', 'quote quotes blockquote callout note tip warning alert box aside', 'Start a line with `>` for a quote. Other marks give styled quotes: `!>` warning, `?>` question, `>>` aside, `%>` success, and more (the Quote menu in the editor lists all 15).\n\nFor bigger boxes use blocks:\n\n```\n::note Heads up\nSome text.\n::end\n```\n\n`::tip` and `::warning` work the same way.', '> A quote\n!> A warning'),
        T('Code', 'code fence monospace snippet terminal inline', 'Use backticks for `inline code`. For a block, fence it with three backticks and add a language and optionally a style and a title: ` ```js{terminal|app.js} `. Fenced blocks keep every character exactly as you typed it.', '`inline code`'),
        T('Tables', 'table tables rows columns grid csv', 'Write rows between pipes and add a separator row under the header:\n\n```\n| Name | Role |\n|---|---|\n| Ann | Lead |\n```\n\nIn a Flowbin database you can also publish rows as a form or JSON.', '| A | B |\n|---|---|\n| 1 | 2 |'),
        T('Math', 'math latex equation formula $ formulae', 'Put LaTeX between dollar signs: `$x^2 + y^2 = z^2$` for inline math and `$$ ... $$` for a display equation.', '$x^2 + y^2 = z^2$'),
        T('Links and page links', 'link links url page wiki backlink reference', 'Link to a page in your workspace with double brackets: `[[Page title]]`. Link to the web with `[words](https://example.com)`. Flowbin keeps a Backlinks list for every page.', '[[Welcome to Flowbin]]'),
        T('Blocks', 'block blocks columns accordion agenda toc contents date divider page break pagebreak foldout', 'Blocks start with `::`. Some one-liners: `::toc 3 Contents`, `::date`, `::pagebreak`, `::divider{gel|Section}`. Some wrap text until `::end`: `::columns 2` (split with `|||`), `::accordion` (with `@item Question`), `::agenda`, `::note`, `::tip`, `::warning`. The Blocks menu in the editor inserts them for you.', '::date'),
        T('Newest chips and highlights', 'new newest newer latest recent bingo game milk milky pool floor lens edge sea glass cling prism jelly lacquer papercut percent family', 'The newest chips are written `%family.color(text)`: a percent sign, the family, a dot, a color letter and your words in brackets.\n\n- `%bingo.C(text)` Gel Bingo: %bingo.C(Aa)\n- `%game.G(text)` Gel Game: %game.G(Aa)\n- `%milk.R(text)` Milky Gel: %milk.R(Aa)\n- `%floor.B(text)` Liquid Pool: %floor.B(Aa)\n- `%edge.O(text)` Glass Lens: %edge.O(Aa)\n- `%sea.C(text)` Sea-Glass: %sea.C(Aa)\n- `%cling.P(text)` Gel Cling: %cling.P(Aa)\n- `%prism.1(text)` Prism Capsule: %prism.1(Aa)\n- `%jelly.R(text)` Jelly Bubble: %jelly.R(Aa)\n\nThere are also two new highlights: `#C.lacquer(text)` gives #C.lacquer(Lacquer) and `#Y.papercut(text)` gives #Y.papercut(Papercut).', '%bingo.C(Bingo) %game.G(Game) %milk.R(Milk) %sea.C(Sea) #Y.papercut(Papercut)'),
        T('Badges', 'badge badges status label icon', 'A badge is a little pill with an optional icon: `{badge Words | color | style | icon}`. There are 12 colors (blue, sky, teal, green, lime, yellow, orange, red, pink, purple, indigo, gray) and 11 styles (soft, solid, outline, dashed, pill, square, tag, glow, gradient, glass, dot).', '{badge Ready | green | soft}'),
        T('Spoilers', 'spoiler hidden secret reveal', 'Hide words until they are clicked with `*sp(secret words)`.', '*sp(the butler did it)'),
        T('Small text tags', 'tag tags sub sup subscript superscript kbd keyboard mono monospace spaced upper lower drop cap boxed mark', 'Wrap words in a tag and its closing twin: `{sub}2{/sub}` subscript, `{sup}2{/sup}` superscript, `{kbd}Ctrl{/kbd}` key, `{mono}`, `{mark}`, `{boxed}`, `{spaced}`, `{upper}`, `{lower}` and `{drop}` for a drop cap.', 'H{sub}2{/sub}O'),
        T('Footnotes', 'footnote footnotes citation cite abbreviation abbr', 'Mark a note with `[^1]` and define it anywhere with `[^1]: the text`. Abbreviations: `*[HTML]: HyperText Markup Language`.', ''),
        T('.kd files', 'kd file files header directive settings plainheaders orientation size page', 'A `.kd` file is plain Keydown text. Settings go in `{{key=value}}` lines at the very top, for example `{{size=A4}}`, `{{orientation=landscape}}` and `{{plainheaders=true}}`. Flowbin always draws plain headers.', ''),
        T('Unique styles', 'unique families family numbered styles neon lava', 'There are over 4,000 unique styles written as `@family-N@text@`, for example `@neontube-1@glow@`. The Chips picker has a Unique styles page with the families.', '@neontube-1@neon@'),
        T('Page shortcuts in Flowbin', 'shortcut shortcuts keys editor edit slash menu ctrl', 'Press Ctrl E to edit a page, `/` for the block menu while writing, Ctrl B and Ctrl I for bold and italic, and Ctrl K for search. The toolbar has menus for text styles, headings, quotes, lists, chips and blocks.', ''),
        T('Who is Lib', 'lib who you bear mascot nerd name yourself', 'I am Lib, a bear who reads Keydown for fun. Froggy and Bun are my friends. I know every chip, tag and block by heart, and everything I say is written in Keydown too.', '')
    ];

    // ---------- training: build the index ----------
    const STOP = new Set('a an the is are was be to of in on for and or what whats how do does did i you me my can could would should make use using show tell about with it its this that please give want need like style styles chip chips syntax code'.split(' '));
    const words = (s) => String(s || '').toLowerCase().replace(/[^a-z0-9 ]+/g, ' ').split(/\s+/).filter(Boolean);
    const keyWords = (s) => words(s).filter((w) => !STOP.has(w));
    const esc = (s) => String(s).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    let index = null, training = null;
    const CATINFO = { 'Core': 'the everyday favorites', 'Annotate pens': 'pens that mark words like a highlighter', 'Orbs and bubbles': 'round glossy chips', 'Gel and glass': 'glossy gel chips', 'Gel shapes': 'gel chips in different shapes', 'Gel finishes': 'gel chips with special finishes', 'Jelly': 'wobbly, glossy jelly chips', 'Aero chips': 'glassy Frutiger Aero chips', 'Aero marks': 'Aero chips with a little mark on them', 'Tickets, tags and keys': 'tickets, tags and keycaps', 'More chips': 'more chip families', 'Unique styles': 'numbered unique styles', 'Text effects': 'tags that change how words look', 'Applets': 'clickable mini apps', 'Dev and journal': 'developer and journal tags', 'Style packs': 'big packs of styles', 'Badges': 'pills with icons' };
    const colorToken = (code) => { const m = /[A-Z]{1,2}/.exec(code.replace(/text/, '')); return m ? m[0] : ''; };
    function patternOf(code) {
        const i = code.indexOf('text'); if (i < 0) return null; const pre = code.slice(0, i), suf = code.slice(i + 4); const tok = colorToken(code); if (!tok) return null;
        const part = (s, first) => { let out = '', used = first; const rx = new RegExp(esc(tok), 'g'); let last = 0, m; while ((m = rx.exec(s))) { out += s.slice(last, m.index).split('').map(esc).join('') + (used ? '\\1' : '([A-Z]{1,2})'); used = true; last = m.index + tok.length; } return { re: out + s.slice(last).split('').map(esc).join(''), used }; };
        const a = part(pre, false), b = part(suf, a.used);
        const shape = pre.split(tok).join('C') + 'text' + suf.split(tok).join('C');
        return { re: new RegExp('^' + a.re + '(.+?)' + b.re + '$'), pre, suf, shape, tok, fixed: pre.split(tok).join('').length + suf.split(tok).join('').length };
    }
    // tags like ~G~text~G~: a name between tildes, your words, and the same name again (the closer is optional for some)
    function tagPattern(n) { return { re: new RegExp('^~' + esc(n) + '~(.+?)(?:~' + esc(n) + '~)?$'), pre: '~' + n + '~', suf: '', shape: '~' + n + '~text~' + n + '~', tok: '', fixed: n.length * 2 + 2 + 99 }; }
    function tagForm(e) {
        if (e._form) return e._form; const n = e.tag; const bad = (c) => { const d = document.createElement('div'); try { UI.kd(d, c); } catch (x) { return true; } return d.innerHTML.includes('~'); };
        e._form = !bad('~' + n + '~hello~' + n + '~') ? ['~' + n + '~text~' + n + '~'] : !bad('~' + n + '~hello') ? ['~' + n + '~text'] : ['~' + n + '~text~' + n + '~']; return e._form;
    }
    Lib.train = async (onStep) => {
        if (index) return index; if (training) return training;
        training = (async () => {
            const say = async (t, n) => { onStep && onStep(t, n); await new Promise((r) => setTimeout(r, 70)); };
            const entries = []; const cats = new Map();
            await say('Reading the Keydown topics', TOPICS.length);
            TOPICS.forEach((t) => entries.push({ kind: 'topic', name: t.name, keys: new Set(keyWords(t.name + ' ' + t.keys)), topic: t }));
            const cat = typeof FB.kdUI !== 'undefined' && FB.kdUI.catalog ? FB.kdUI.catalog() : [];
            let n = 0; const seen = new Set();
            for (const c of cat) { if (c.name === 'Badges' || c.name === 'Core') continue; await say('Memorizing ' + (c.group || c.name), c.styles.length);
                for (const s of c.styles) { const home = c.group || c.name; const key = s.name + '|' + s.codes[0]; if (seen.has(key)) continue; seen.add(key); const tm = /^~([A-Z0-9-]+)~text$/.exec(s.codes[0]); const pat = tm ? tagPattern(tm[1]) : patternOf(s.codes[0]); const nice = (FB.kdUI.CORE_NAMES || {})[s.name]; const e = { kind: 'style', name: tm ? 'The ' + s.name + ' tag' : (nice || s.name), cat: home, codes: s.codes, pat, tag: tm ? tm[1] : '', core: !!nice, keys: new Set(keyWords(s.name + ' ' + (nice || '') + ' ' + home + (nice ? ' core' : ''))) }; entries.push(e); n++; if (!cats.has(home)) cats.set(home, []); cats.get(home).push(e); } }
            await say('Learning the badges', 11);
            ['soft', 'solid', 'outline', 'dashed', 'pill', 'square', 'tag', 'glow', 'gradient', 'glass', 'dot'].forEach((s) => entries.push({ kind: 'style', name: s + ' badge', cat: 'Badges', codes: ['{badge text | blue | ' + s + '}'], pat: null, keys: new Set(['badge', 'badges', s]) }));
            // document frequency for weighting
            const df = new Map(); entries.forEach((e) => e.keys.forEach((k) => df.set(k, (df.get(k) || 0) + 1)));
            index = { entries, cats, df, styles: n, topics: TOPICS.length }; await say('All done', 0); return index;
        })(); return training;
    };

    // ---------- finding the answer ----------
    const hash = (s) => { let x = 0; for (let i = 0; i < s.length; i++) x = (x * 31 + s.charCodeAt(i)) >>> 0; return x; };
    const pick = (arr, seed) => arr[seed % arr.length];
    function bySyntax(q) {
        const m = /`([^`]+)`/.exec(q); const raw = (m ? m[1] : q).trim(); if (!/[^A-Za-z0-9 ]/.test(raw) || /\s{2,}/.test(raw)) return null; if (!/[#+=~^!%?*@_\-/:.,;&|<>(){}[\]"'$]/.test(raw)) return null;
        let best = null; for (const e of index.entries) { if (e.kind !== 'style' || !e.pat) continue; const mm = e.pat.re.exec(raw); if (mm) { const sc = e.pat.fixed; if (!best || sc > best.sc) best = { e, sc, color: e.tag ? '' : mm[1], text: e.tag ? mm[1] : mm[2] }; } else if (e.tag) { if (raw === e.pat.pre && (!best || e.pat.fixed - 2 > best.sc)) best = { e, sc: e.pat.fixed - 2, color: '', text: '' }; } else {   // just the opening part, for example #C#
                const op = e.pat.pre.replace(e.pat.tok, '\u0001'); if (op.length > 1 && raw.length >= 2) { const r2 = new RegExp('^' + op.split('').map((c) => (c === '\u0001' ? '([A-Z]{1,2})' : esc(c))).join('') + '$'); const m2 = r2.exec(raw); if (m2) { const sc = e.pat.fixed - 2; if (!best || sc > best.sc) best = { e, sc, color: m2[1], text: '' }; } } } }
        if (best) return best;
        // the closest syntax by shape (swap color letters for C and your words for text)
        const shapeQ = raw.replace(/[A-Z]{1,2}/g, 'C').replace(/[A-Za-z]{3,}/g, 'text'); let near = null; for (const e of index.entries) { if (e.kind !== 'style' || !e.pat) continue; const s = e.pat.shape.replace(/[A-Za-z]{3,}/g, 'text'); const d = sim(shapeQ, s); if (!near || d > near.d) near = { e, d }; } return near && near.d > 0.72 ? { e: near.e, sc: 0, near: true } : null;
    }
    const sim = (a, b) => { if (a === b) return 1; const n = Math.max(a.length, b.length); let same = 0; for (let i = 0; i < Math.min(a.length, b.length); i++) if (a[i] === b[i]) same++; return same / n; };
    function search(q) {
        const toks = keyWords(q); if (!toks.length) return [];
        const N = index.entries.length; const joined = ' ' + words(q).join(' ') + ' ';
        const res = index.entries.map((e) => {
            let sc = 0; toks.forEach((t) => { if (e.keys.has(t)) sc += Math.log(1 + N / (index.df.get(t) || 1)); else for (const k of e.keys) { if (k.length > 3 && t.length > 3 && (k.startsWith(t) || t.startsWith(k))) { sc += 0.6 * Math.log(1 + N / (index.df.get(k) || 1)); break; } } });
            const nm = ' ' + words(e.name).join(' ') + ' '; if (joined.includes(nm.replace(/ chips? $/, ' ')) && words(e.name).length > 1) sc += 6; if (joined.includes(nm)) sc += 3; return { e, sc };
        }).filter((x) => x.sc > 0).sort((a, b) => b.sc - a.sc); return res;
    }
    // the first eight colors of the style, in rainbow order (red, orange, gold, yellow, lime, green, turquoise, teal)
    const chipLine = (e, n) => e.codes.slice(0, n || 8).map((c) => c.replace(/text/, 'Aa')).join(' ');
    const letters = (e) => e.codes.map((c) => colorToken(c)).filter(Boolean);
    const fmtSyntax = (e) => (e.pat ? e.pat.shape : e.codes[0]);

    // ---------- writing the answer (in Keydown) ----------
    function styleAnswer(hit, q, seed) {
        const e = hit.e; const intro = pick(['Ooh, good pick!', 'Great question!', 'Ah, a classic!', 'Let me pull that book off my shelf...', 'I love this one!', 'Fun one!'], seed);
        const codes = e.tag ? tagForm(e) : e.codes; const syn = e.tag ? codes[0] : fmtSyntax(e); const cl = e.tag ? [] : letters(e);
        let md = intro + ' **' + e.name + '** lives in my *' + e.cat + '* shelf: ' + (CATINFO[e.cat] || 'a family of styles') + (e.core ? ', and it is one of the **Core** favorites' : '') + '.\n\n';
        md += '**Syntax:** `' + syn + '`\n';
        if (e.tag) md += '\n(Put your words where `text` is. This one is a tag, not a color.)\n';
        else if (e.pat && e.pat.shape !== e.codes[0]) md += '\n(Swap `C` for a color letter and `text` for your words.)\n';
        md += '\n**Try it:** ' + (e.tag ? codes[0].replace(/text/, 'Aa') : chipLine(e, 8)) + '\n';
        if (cl.length > 1) md += '\n**Colors (' + cl.length + '):** ' + cl.map((c) => '`' + c + '`').join(' ') + ' in rainbow order.\n';
        if (hit.text) { const raw = e.tag ? codes[0].replace(/text/, hit.text) : e.codes[0].split(colorToken(e.codes[0])).join(hit.color || colorToken(e.codes[0])).replace(/text/, hit.text); md += '\n**Your version:** `' + raw + '`\n\n**Live:** ' + raw + '\n'; }
        const fact = e.cat === 'Core' ? 'Core styles are the ones I would use first.' : e.cat === 'Unique styles' ? 'Each unique family has dozens of numbered looks.' : 'You can find every style in the **Chips** button, hover a circle to read its name.';
        md += '\n-# ' + pick(['Fun fact: ', 'Nerd note: ', 'Pro tip: '], seed + 1) + fact;
        return { md, actions: [{ label: 'Insert', icon: 'plus', kind: 'insert', text: codes[Math.floor(codes.length / 3)] || codes[0] }, { label: 'Open in Chips', icon: 'sparkles', kind: 'chips', style: e.name }, { label: 'Copy syntax', icon: 'copy', kind: 'copy', text: codes[0] }, { label: 'Save to Cheatsheet', icon: 'star', kind: 'save', text: codes[Math.floor(codes.length / 3)] || codes[0], name: e.name.replace(/ Chips?$/, '') }] };
    }
    function topicAnswer(t, seed) {
        const intro = pick(['Happy to explain!', 'Here is the cheat sheet:', 'Let me show you!', 'Easy one, take a look:', 'Time for some Keydown!'], seed);
        let md = intro + ' **' + t.name + '**\n\n' + t.text; if (t.sample) md += '\n\n**You get:** ' + t.sample;
        return { md, actions: t.sample ? [{ label: 'Insert example', icon: 'plus', kind: 'insert', text: t.sample }, { label: 'Copy', icon: 'copy', kind: 'copy', text: t.sample }] : [] };
    }
    function overview() {
        const lines = []; index.cats.forEach((l, c) => lines.push('- **' + c + '** (' + l.length + '): ' + (CATINFO[c] || ''))); return { md: 'I have studied **' + index.styles + ' chip styles** in ' + index.cats.size + ' shelves and **' + index.topics + ' Keydown topics**. Ask me about any of them!\n\n' + lines.join('\n') + '\n\nTry: *what is a Gel Bubble Chip*, `#C#text#`, *how do I make a table* or *surprise me*.', actions: [] };
    }
    function surprise(seed) {
        const pool = index.entries.filter((e) => e.kind === 'style' && e.cat !== 'Style packs' && e.cat !== 'Badges'); const e = pool[(seed + Date.now()) % pool.length]; const r = styleAnswer({ e }, '', seed); r.md = 'Here is a surprise from the shelf!\n\n' + r.md.replace(/^[^]*?\n\n/, ''); r.md = 'Surprise! Meet **' + e.name + '**.\n\n' + r.md.split('\n\n').slice(1).join('\n\n'); return r;
    }
    // small talk: compliments, insults, how are you, who are you, goodbye, sorry
    function social(q, seed) {
        const t = q.toLowerCase().replace(/[^a-z0-9' ]+/g, ' ').replace(/\s+/g, ' ').trim(); if (!t || t.split(' ').length > 14) return null;
        const aboutLib = /\b(you|youre|you're|ur|u|lib|bear|bot)\b/.test(t) || t.split(' ').length <= 3;
        const R = (list, acts) => ({ md: pick(list, seed), actions: acts || [] });
        const MORE = [{ kind: 'ask', label: 'What do you know?', icon: 'help', text: 'What can you do?' }];
        if (aboutLib && /\b(stupid|dumb|idiot|useless|trash|garbage|suck|sucks|terrible|awful|worst|hate you|shut up|annoying|bad bot|ugly|moron|loser|bad|wrong|rubbish|pathetic|lame|boring)\b/.test(t) && !/\b(not|isnt|isn't|never)\s+(stupid|bad|useless)\b/.test(t)) return R(['Ouch, that ++O}stung a little++! I am a small bear with a big book, and I do not know everything. Tell me what went wrong and I will ++Y##try again++!', 'That is fair, I am #C#still learning#! Tell me what you were looking for and I will dig through my shelves again!', 'I hear you! Bad day or bad answer, I am here either way. Ask me again, a bit differently, and I will ++Y##do my best++!', 'Okay, okay, I will go back to my ++C}books++! What were you trying to find or write?'], MORE);
        if (/\b(you are|youre|you're|ur|u r|u are)\b.*\b(best|great|awesome|amazing|smart|cool|nice|helpful|good|brilliant|genius|cute|funny|wonderful|fantastic|goat|clever|sweet|kind|perfect|lovely|adorable|the man|a legend|legend)\b|\b(good (bot|bear|boy|job|work|lib)|great (job|work|bear|bot)|nice (job|work|one)|well done|love you|i love lib|i like you|you rock|you rule|you are the best|best (bot|bear|helper)|thank you so much|many thanks|big thanks)\b|^(best|awesome|amazing|brilliant|wow|nice|great|perfect|legend)\b.{0,12}$/.test(t)) return R(['Aww, thank you! That made my ++Y##whole day++. Nerding out about ++C}Keydown++ with you is my #O#favorite thing#!', 'You are too kind! My ears are turning #PK#pink# under all this fur. Want me to ++Y##write something for you++ or show you a fun style?', 'Thank you! I study hard so I can be #G#useful#. Ask me for a ++C}surprise chip++ if you want to celebrate!', 'That is so nice of you to say! Back at you, you ask ++Y##great questions++!', 'Hehe, thanks! A compliment is worth at least ++O}three honey cakes++ to a bear!'], [{ kind: 'ask', label: 'Surprise me', icon: 'sparkle', text: 'Surprise me' }, { kind: 'ask', label: 'Write me a document', icon: 'file', text: '/write' }]);
        if (/^(how are you|how are you doing|how r u|how are u|hows it going|how is it going|whats up|what's up|sup|how do you do|are you ok|you ok|you okay)\b/.test(t)) return R(['I am doing #Y.papercut(great), thanks for asking! I just finished reading about ++C}tables++, so I am in a good mood. How about you?', 'Wonderful! My shelves are %sea.C(tidy) and my tea is ++O}warm++. What can I help you with today?', 'Doing well! A little sleepy, but a good chip question wakes me ++Y##right up++!'], MORE);
        if (/^(who are you|what are you|who is lib|are you (a |an )?(bear|bot|ai|robot|real|human)|what is your name|whats your name|your name)\b/.test(t)) return R(['I am %bingo.C(Lib), a nerdy bear who has read all of ++C}Keydown++! I know every chip style, I can explain the syntax, and I can #C.lacquer(write documents) like plans, notes, guides and letters. I am a ++O}small helper++ that runs right here in your browser, not a giant AI!', '%bingo.C(Lib) the bear, at your service! I live in your browser, I have studied Keydown from top to bottom, and I never invent facts when I write a document. I leave a ++Y##yellow chip++ instead!'], MORE);
        if (/^(bye|goodbye|good bye|see you|see ya|cya|good night|goodnight|gtg|later|take care)\b/.test(t)) return R(['See you #C.lacquer(soon)! I will be here with my books whenever you need me!', 'Goodbye for now! Come back any time, I do not mind being asked the ++C}same thing twice++!', 'Take care! Press #C#Ctrl J# when you want me again!']);
        if (/^(sorry|my bad|oops|whoops|excuse me|pardon)\b/.test(t)) return R(['No worries at all! Ask me anything, there are #C.lacquer(no bad questions) on my shelves!', 'Nothing to be sorry about! Shall we ++C}try again++?']);
        if (/^(lol|haha|hehe|lmao|rofl|funny)\b/.test(t)) return R(['Hehe! Bears are funny, it is the ++O}fur++!', 'Glad that made you ++Y##smile++!']);
        if (/^(ok|okay|k|alright|sure|yes|yeah|yep|no|nope|nah)$/.test(t)) return R(['Alright! Ask me whenever you are ready, I will be right here!', 'Okay! Tell me a chip, a syntax or a document to write and I will get going!'], MORE);
        return null;
    }
    function reply(qRaw) {
        const q = String(qRaw || '').trim(); const seed = hash(q.toLowerCase()); const lq = ' ' + words(q).join(' ') + ' ';
        if (!q) return { md: 'Ask me anything about Keydown!', actions: [] };
        if (q[0] === '/') {
            const m = /^\/(\w+)\s*(.*)$/.exec(q); const cmd = m ? m[1].toLowerCase() : ''; const arg = m ? m[2].trim() : '';
            if (cmd === 'guide' || cmd === 'browse' || cmd === 'styles') return { md: 'Here is my guide! Pick a shelf, then tap a style to hear all about it.', guide: arg || '', actions: [] };
            if (cmd === 'surprise' || cmd === 'random') return surprise(seed);
            if (cmd === 'cheatsheet' || cmd === 'sheet' || cmd === 'favorites') return sheetReply();
            if (cmd === 'save') return saveReply(arg);
            if (cmd === 'help' || cmd === 'commands') return { md: '**My commands:**\n\n- `/guide` browse every style by category\n- `/guide jelly` jump to one category\n- `/surprise` a random style\n- `/cheatsheet` open **My Cheatsheet**, your notebook of favorite styles\n- `/save` keep something in it, like `/save %bingo.C(text)`\n- `/summarize` a short summary of your page, your selected text or text you paste\n- `/write` write a document (try *write a project plan for a school garden*)\n- `/help` this list\n\nOr just ask: *what is a Gel Bubble Chip*, `#C#text#` or *how do I make a table*!', actions: [] };
            return { md: 'I do not know the command `/' + cmd + '`! Try `/guide`, `/surprise` or `/help`!', actions: [] };
        }
        if (/^(hi|hello|hey|yo|hiya|good (morning|afternoon|evening))\b/i.test(q) && q.length < 30) return { md: pick(['Hello there! I am %bingo.C(Lib), the bear who reads ++C}Keydown++ for fun. Ask me about a chip, a syntax like `#C#text#`, or ask me to ++Y##write a document++!', 'Hi! %bingo.C(Lib) here, ready to talk ++C}Keydown++. Try *what is a Jelly chip* or paste a syntax!'], seed), actions: [] };
        const soc = social(q, seed); if (soc) return soc;
        const sm = smart(q); if (sm) return sm;
        if (/^(thanks|thank you|thx|cool|nice|great|awesome)\b/i.test(q)) return { md: pick(['Anytime! Nerding out about ++C}Keydown++ is my #Y.papercut(favorite hobby)!', 'You are welcome! Ask me another one whenever you like, I #C#love# it!'], seed), actions: [] };
        if (/\b(surprise|random|anything)\b/.test(lq)) return surprise(seed);
        if (/\b(what (can|do) you|help|categories|shelves|list (all|everything)|everything you know|topics)\b/.test(lq)) return overview();
        const syn = bySyntax(q); if (syn && !syn.near) return styleAnswer(syn, q, seed);
        const res = search(q); const top = res[0];
        if (top && top.sc >= 2) {
            const main = top.e.kind === 'topic' ? topicAnswer(top.e.topic, seed) : styleAnswer({ e: top.e }, q, seed);
            const more = res.slice(1, 6).filter((r) => r.sc >= top.sc * 0.62 && r.e !== top.e && r.e.kind === 'style'); if (more.length) main.md += '\n\n**You might also like:**\n' + more.slice(0, 4).map((r) => '- ' + r.e.codes[0].replace(/text/, 'Aa') + ' ' + r.e.name + ' `' + fmtSyntax(r.e) + '`').join('\n');
            return main;
        }
        if (syn && syn.near) { const r = styleAnswer({ e: syn.e }, q, seed); r.md = 'I do not know that exact syntax, but this is the closest one I have studied:\n\n' + r.md; return r; }
        const close = res.slice(0, 4).map((r) => '- ' + r.e.name).join('\n');
        return { md: pick(['Hmm, my shelves are quiet on that one!', 'I could not find that in ++C}Keydown++!', 'That one ++Y##stumped this bear++!'], seed) + ' Try the name of a chip (like *Aero chip*), a syntax (like `++R+text++`) or a topic (like *tables*).' + (close ? '\n\nMaybe:\n' + close : ''), actions: [{ label: 'What do you know?', icon: 'lightbulb', kind: 'ask', text: 'what can you do' }] };
    }
    Lib.reply = reply;
    Lib.SUGGEST = ['What can you do?', 'Create a glossy red pill style', 'Write a debounce function', 'Write a project plan for a school garden', 'What is a Gel Bubble Chip?', 'Tell me a joke', '/guide', 'Can I train my own AI?'];

    // ---------- writing documents ----------
    // A small trained model (libwrite-model.json, ~240 KB) picks the kind of document, plans it and fills it with what you said, using Keydown carefully.
    // It never invents facts: whatever it cannot know is a yellow placeholder chip. See flowbin/libwrite.js and scripts/train_lib_writer.mjs.
    const MODEL_URL = () => (root.__LIBBASE ? root.__LIBBASE + 'libwrite-model.json' : 'libwrite-model.json?v=20261214b');
    const PRE_WRITE = /^\s*(\/write\b|(?:please |kindly |can you |could you |would you |help me |i need |i want |i would like |i'd like |let's |lets )?(?:write|draft|create|make|prepare|compose|generate|put together|build|produce|give me|plan|outline|summari[sz]e|compare)\b|(?:a|an|my|the)\s+(?:readme|changelog|cover letter|press release|faq)\b)/i;
    const AGAIN = /^\s*(?:make it |try |do it |write it |give me )?(shorter|longer|more formal|formal|friendlier|more casual|casual|another|again|a different|different|redo|rewrite)\b/i;
    let lastWrite = null;
    Lib.ensureWriter = () => (root.LibWrite ? root.LibWrite.load(MODEL_URL()) : Promise.reject(new Error('The writer is not here.')));
    // ---------- small helpers: arithmetic, unit conversion, dates ----------
    function smart(q) {
        const LW = root.LibWrite; if (!LW || !LW.calc) return null; const seed = hash(q.toLowerCase());
        const c = LW.calc(q); if (c) return { md: pick(['The answer is ++Y##' + c.text + '++!', 'That works out to ++Y##' + c.text + '++!', 'Easy! ' + c.expr + ' = ++Y##' + c.text + '++!'], seed) + '\n\n-# ' + c.expr + ' = ' + c.text, actions: [{ kind: 'copy', label: 'Copy answer', icon: 'copy', text: c.text }] };
        const v = LW.convert(q); if (v) return { md: 'Converting! ' + v.line.replace(/ is (.+)$/, ' is ++Y##$1++') + '!', actions: [{ kind: 'copy', label: 'Copy answer', icon: 'copy', text: v.text }] };
        const d = LW.dateQ(q); if (d) return { md: d.name ? '#C#' + d.name.replace(/^./, (x) => x.toUpperCase()) + '#: ++Y##' + d.text + '++!' : 'It is ++Y##' + d.text + '++!', actions: [] };
        return null;
    }
    // ---------- summaries of your document (only your own sentences are used) ----------
    let lastSelText = '';
    document.addEventListener('selectionchange', () => { const s = getSelection(); if (!s || s.isCollapsed) return; const n = s.anchorNode; if (n && n.parentElement && n.parentElement.closest && n.parentElement.closest('.libquick, .libchat')) return; const t = String(s); if (t.length >= 60) lastSelText = t; });
    const SUM_RE = /^\s*(\/summari[sz]e\b|(?:please |can you |could you |kindly )?(?:summari[sz]e|sum up|give me (?:a |the )?(?:summary|tl;?dr)|tl;?dr|shorten)\b|what(?:'s| is) (?:this|the|my) (?:document|page|doc|note|text|file) about)/i;
    Lib.wantsSummary = (q) => SUM_RE.test(q);
    function currentDocText(inline) {
        if (inline && inline.length >= 160) return { text: inline, from: 'what you pasted' };
        if (lastSelText && lastSelText.length >= 60) return { text: lastSelText, from: 'your selected text' };
        try { const m = /^#\/p\/([\w-]+)/.exec(location.hash || ''); if (m && FB.get) { const p = FB.get(m[1]); if (p && p.body) return { text: p.body, from: 'the page "' + (p.title || 'Untitled') + '"' }; } } catch (e) { /* no page */ }
        try { if (root.KdModes && root.KdModes.sourceText) { const t = root.KdModes.sourceText(); if (t && t.trim().length > 20) return { text: t, from: 'your document' }; } } catch (e) { /* no doc */ }
        try { const c = document.getElementById('wysiwyg-canvas'); if (c && root.kdDoc && root.kdDoc.sourceOf) { const t = root.kdDoc.sourceOf(c); if (t && t.trim().length > 20) return { text: t, from: 'your document' }; } } catch (e) { /* no doc */ }
        const ta = document.querySelector('textarea.editor, textarea.filein, #composer textarea'); if (ta && ta.value && ta.value.length > 40) return { text: ta.value, from: 'the text you are writing' };
        return null;
    }
    let lastSum = null;
    Lib.summaryFlow = (text, opts) => {
        const LW = root.LibWrite; if (!LW || !LW.summarize) return null; opts = Object.assign({}, opts || {});
        const low = text.toLowerCase(); if (!opts.length) opts.length = /\b(short|brief|quick|one line|tiny|tl;?dr)\b/.test(low) ? 'short' : /\b(long|detailed|full|thorough)\b/.test(low) ? 'long' : 'medium';
        const inline = text.replace(SUM_RE, '').replace(/^[\s:,-]+/, '').trim(); const src = opts.source || currentDocText(inline);
        if (!src) return { md: 'I would love to, but I need a document to read! Open a page, ++Y##select some text++ or paste it after ' + '`/summarize`' + ' and I will pick out the key sentences!', actions: [] };
        const r = LW.summarize(src.text, opts);
        if (r.empty) return { md: 'That is a bit short to summarize, there are not enough full sentences yet! Write a little more and ask me again!', actions: [] };
        lastSum = { source: src, opts };
        const st = r.stats; const lines = ['Here is a ' + '#C#' + opts.length + '# summary of ' + src.from + (r.title && src.from.indexOf(r.title) < 0 ? ' (++C}' + r.title.replace(/[+#]/g, '') + '++)' : '') + '! I only used ++Y##your own sentences++, so nothing in it is made up.', ''];
        lines.push('**In short:** ' + r.sentences[0], '');
        r.sentences.slice(1).forEach((x) => lines.push('- ' + x));
        if (r.terms.length) lines.push('', '**Key terms:** ' + r.terms.map((t) => '++C}' + t + '++').join(' '));
        if (r.heads.length > 1) lines.push('', '**Sections:** ' + r.heads.slice(1, 9).join(', '));
        lines.push('', '-# ' + st.words + ' words, about ' + st.minutes + ' min to read, ' + st.sections + ' section' + (st.sections === 1 ? '' : 's') + (st.tasks ? ', ' + st.tasks + ' open task' + (st.tasks === 1 ? '' : 's') : '') + (st.placeholders ? ', ' + st.placeholders + ' yellow chip' + (st.placeholders === 1 ? '' : 's') + ' still to fill in' : ''));
        const plain = '## Summary\n\n' + r.sentences.map((x) => '- ' + x).join('\n') + (r.terms.length ? '\n\nKey terms: ' + r.terms.join(', ') : '') + '\n';
        return { md: lines.join('\n'), actions: [{ kind: 'insert', label: 'Insert', icon: 'plus', text: plain }, { kind: 'copy', label: 'Copy', icon: 'copy', text: plain }, { kind: 'sum', label: 'Shorter', icon: 'minus', len: 'short' }, { kind: 'sum', label: 'Longer', icon: 'plus', len: 'long' }] };
    };

    // ---------- general facts: only from his small checked shelf, otherwise he says he does not know ----------
    const FACTS_URL = () => (root.__LIBBASE ? root.__LIBBASE + 'libfacts.json' : 'libfacts.json?v=20261214b');
    Lib.ensureFacts = () => (root.LibWrite ? root.LibWrite.loadFacts(FACTS_URL()) : Promise.reject(new Error('no writer')));
    Lib.isSocial = (q) => !!social(q, 0);
    let lastFact = null;
    Lib.docFlow = (text) => {
        const LW = root.LibWrite; if (!LW || !LW.askDoc) return null; const src = currentDocText(''); if (!src || src.text.length < 60) return null;
        const r = LW.askDoc(src.text, text); if (!r || !r.length) return null; const seed = hash(text.toLowerCase());
        return { md: pick(['Here is what I found in ', 'From ', 'Looking through '], seed) + '#C#' + src.from + '#' + (r.length > 1 ? ', the closest sentences:' : ', the closest sentence:') + '\n\n' + r.map((x) => '> ' + x).join('\n\n') + '\n\nI only quote your own words, so nothing is made up!', actions: [{ kind: 'ask', label: 'Summarize it', icon: 'sparkle', text: 'summarize this' }] };
    };
    Lib.factFlow = (text) => {
        const LW = root.LibWrite; if (!LW || !LW.factsReady()) return null; const seed = hash(text.toLowerCase());
        const more = /^\s*(tell me more|more( please)?|what else|anything else|another one|go on|and\??|another)\s*[?!.]*$/i.test(text);
        if (more && lastFact) { const n = LW.factNear(lastFact.q, lastFact.shown)[0]; if (n) { lastFact.shown.push(n.i); return { md: pick(['Here is something close to that! %bingo.C(Fact) ', 'There is more! %bingo.C(Fact) ', 'Related, from my shelf: %bingo.C(Fact) '], seed) + n.a, actions: [{ kind: 'ask', label: 'Tell me more', icon: 'sparkle', text: 'tell me more' }] }; } return { md: 'That is everything I know about that one! Try another question, or ask for a ++Y##fun fact++!', actions: [{ kind: 'ask', label: 'A fun fact', icon: 'sparkle', text: 'Tell me a fun fact' }] }; }
        if (LW.kdish(text)) return null;
        if (/^\s*(tell me|give me|got|do you have|share)\s+(a |an |some |another )?(fun |random |cool |interesting )?(bear |animal |science |space )?(fact|facts|trivia)\b|^\s*(another|one more) fact\b|^\s*fun fact/i.test(text)) {
            const bear = /bear/i.test(text); const a = LW.randomFact(bear ? seed % 20 : seed + Date.now() % 1000);
            return { md: 'Here is a #C#fun fact#! ' + a, actions: [{ kind: 'ask', label: 'Another fact', icon: 'sparkle', text: 'Tell me a fun fact' }, { kind: 'ask', label: 'A bear fact', icon: 'sparkle', text: 'Tell me a bear fact' }] };
        }
        const f = LW.fact(text);
        if (f) { lastFact = { q: text, shown: [f.i] }; return { md: pick(['Good question! %bingo.C(Fact) ', 'Ooh, I know this one! %bingo.C(Fact) ', 'Let me check my shelf... %bingo.C(Fact) '], seed) + f.a, actions: [{ kind: 'ask', label: 'Tell me more', icon: 'sparkle', text: 'tell me more' }] }; }
        if (LW.generalQuestion(text)) {
            const near = LW.factNear(LW.fixTypos(text)).filter((x) => x.score >= 0.34).slice(0, 2);
            if (near.length) return { md: 'I am not sure I understood that one! ' + 'Did you mean one of these?', actions: near.map((x) => ({ kind: 'ask', label: LW.factQuestion ? LW.factQuestion(x.i) : 'This one', icon: 'help', text: LW.factQuestion ? LW.factQuestion(x.i) : text })) };
            return { md: pick(['Hmm, that one is not on my shelves!', 'I do not know that one, and I would rather say so than guess!'], seed) + ' I mostly know ++C}Keydown++, the Radii Office apps and ++Y##writing documents++, plus a shelf of facts about bears, animals, space, the body, science, history and computers. I can also ++Y##calculate++, ++Y##convert units++ and ++Y##summarize your document++. For anything else, a search engine will do better than a small bear!', actions: [{ kind: 'ask', label: 'What do you know?', icon: 'help', text: 'What can you do?' }, { kind: 'ask', label: 'A bear fact', icon: 'sparkle', text: 'Tell me a bear fact' }] };
        }
        return null;
    };

    // ---------- skills: the style maker, the code helper and the chatty side (see libskills.js) ----------
    const esc2 = (t) => String(t).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    Lib.skillFlow = (text, kind) => {
        const SK = root.LibSkills; if (!SK) return null; const seed = hash(text.toLowerCase());
        if (kind === 'style') {
            const r = SK.style(text);
            if (r.ask) return { md: 'I would love to design a style with you! Describe it in your own words, with a ++C}color++, a ++C}finish++ (glossy, flat, glass, neon, outline, striped, dotted, rainbow, gradient, paper, 3D, sunken) and a ++C}shape++ (pill, square, leaf, blob). For example:', actions: ['Create a glossy red pill style', 'Make a neon cyan chip called night owl', 'Design a striped orange badge', 'Create a frosted glass lavender label', 'Make a paper sticker style in yellow'].map((t) => ({ kind: 'ask', label: t.replace(/^(Create|Make|Design) an? /, ''), icon: 'sparkle', text: t })) };
            const md = pick(['Ooh, fun! Here is your new style: ', 'Done! Meet your new style: ', 'I designed it for you! '], seed) + '++C}' + r.name.replace(/-/g, ' ') + '++\n\n' + 'This is a real Keydown `@style` definition. Put the line below **once** on a page, then wrap your words in `{!' + r.name + '}` and `{/' + r.name + '}` anywhere on that page:\n\n```\n' + r.def + '\n```\n\n**Use it:** `' + r.use + '`\n\n-# Tweak it by saying "bigger", "rounder", "darker", "more glow", "another color" or "flatter"!';
            const full = r.def + '\n\n' + r.use.replace('Your words', 'Your words here') + '\n';
            return { md, node: () => { const wrap = h('div', { class: 'libstyleprev' }); [['#f4f7f9', '#1c2733'], ['#0f1a1f', '#e6f1f4']].forEach(([bg, fg]) => { const box = h('div', { style: 'flex:1;padding:14px 10px;border-radius:10px;text-align:center;background:' + bg + ';color:' + fg }); box.append(h('span', { style: r.decls.join(';') + ';display:inline-block;margin:2px' }, 'Your words'), h('span', { style: r.decls.join(';') + ';display:inline-block;margin:2px;font-size:.8em' }, 'small one')); wrap.append(box); }); wrap.style.cssText = 'display:flex;gap:8px;margin:8px 0'; return wrap; },
                actions: [{ kind: 'insert', label: 'Insert', icon: 'plus', text: full }, { kind: 'copy', label: 'Copy definition', icon: 'copy', text: r.def }, { kind: 'copy', label: 'Copy as CSS', icon: 'copy', text: r.css }].concat(['Make it bigger', 'Make it rounder', 'More glow', 'Flatter', 'Another color'].map((t) => ({ kind: 'ask', label: t, icon: 'sparkle', text: t }))) };
        }
        if (kind === 'code') {
            const r = SK.code(text);
            if (!r) { const ts = SK.codeTitles().sort(() => Math.random() - 0.5).slice(0, 8); return { md: 'I write code from a shelf of **' + SK.codeCount() + ' patterns** that I know well (JavaScript, Python, HTML and CSS), and that one is not on it yet! I would rather say so than write something broken. Here are a few I can do:', actions: ts.map((t) => ({ kind: 'ask', label: t, icon: 'file', text: 'Write ' + t.toLowerCase() })) }; }
            const fl = { js: 'javascript', py: 'python', html: 'html' }[r.lang], nice = { js: 'JavaScript', py: 'Python', html: 'HTML' }[r.lang];
            let md = pick(['Here you go! ', 'Easy one! ', 'Coming right up! '], seed) + '**' + r.title + '** in ' + nice + '. ' + r.note + (r.other ? '\n\n-# I only write JavaScript, Python and HTML, so here is the ' + nice + ' version of the same idea!' : '') + '\n\n```' + fl + '\n' + r.src + '\n```';
            const acts = [{ kind: 'copy', label: 'Copy code', icon: 'copy', text: r.src }, { kind: 'insert', label: 'Insert', icon: 'plus', text: '```' + fl + '\n' + r.src + '\n```\n' }].concat(r.langs.map((l2) => ({ kind: 'ask', label: 'In ' + { js: 'JavaScript', py: 'Python', html: 'HTML' }[l2], icon: 'file', text: 'now in ' + { js: 'javascript', py: 'python', html: 'html' }[l2] })));
            const out = { md, actions: acts };
            if (r.lang === 'html') out.node = () => { const f = h('iframe', { sandbox: 'allow-scripts', style: 'width:100%;height:170px;border:1px solid var(--line,#25343b);border-radius:10px;background:#fff;margin:6px 0' }); f.srcdoc = '<!doctype html><meta charset="utf-8"><body style="margin:12px">' + r.src + '</body>'; return f; };
            return out;
        }
        if (kind === 'chat') { const r = SK.chat(text); return r || null; }
        return null;
    };
    Lib.wantsWrite = (q) => PRE_WRITE.test(q) || (lastWrite && AGAIN.test(q));
    function writeDoc(request, opts) {
        const LW = root.LibWrite; opts = Object.assign({}, opts || {});
        if (/^\s*\/write\b/i.test(request) && !/^\s*\/write\s+\S/i.test(request)) return typePicker('', 'I can write many kinds of documents. Which one do you want?');
        const req = request.replace(/^\s*\/write\s*/i, 'write ');
        const r = LW.write(req, opts);
        if (r.ask) return typePicker(r.parsed.topicRaw, 'I am not sure which kind of document you want. Pick one and I will write it!', r.guesses);
        lastWrite = { request: req, opts: Object.assign({}, opts) };
        const topic = r.topic ? ' about **' + r.topic + '**' : '';
        let md = 'Here is a #C#' + r.typeName + '# draft' + (r.topic ? ' about ++C}' + r.topic + '++' : '') + '! I used everything you told me. Wherever I would have had to guess a fact, a name or a number, I left a ++Y##yellow chip++ for you to fill in.';
        if (r.facts) md += ' I also pulled ++Y##real facts++ from the Radii Office docs!';
        if (!r.lint.ok) md += '\n\n*Heads up: my own check found something odd (' + r.lint.problems.join(', ') + ').*';
        const doc = { md: r.md, type: r.type, typeName: r.typeName, words: r.words, placeholders: r.placeholders, request: req, opts: Object.assign({}, opts, { type: r.type }), title: (/^#\s+(.+)$/m.exec(r.md) || [])[1] ? (/^#\s+(.+)$/m.exec(r.md)[1]).replace(/#Y#([^#]*)#/g, '$1') : 'Untitled' };
        return { md, doc, actions: [] };
    }
    function typePicker(topic, msg, guesses) {
        const list = root.LibWrite.types(); const g = guesses || []; const sorted = g.map((id) => list.find((t) => t.id === id)).filter(Boolean).concat(list.filter((t) => g.indexOf(t.id) < 0));
        return { md: msg, actions: sorted.slice(0, 12).map((t) => ({ kind: 'write', label: t.name, icon: 'file', request: 'write ' + (topic ? 'about ' + topic : 'a document'), opts: { type: t.id } })) };
    }
    Lib.writeFlow = (text, extra) => {
        const LW = root.LibWrite; if (!LW || !LW.ready()) return null;
        let m = AGAIN.exec(text); if (lastWrite && m && !(LW.looksLikeWrite(text) && !/^\s*(another|again|redo|rewrite|different|a different)\b/i.test(text))) {
            const w = m[1].toLowerCase(), o = Object.assign({}, lastWrite.opts, { seed: ((lastWrite.opts.seed || 0) + 1) });
            if (w === 'shorter') o.length = 'short'; else if (w === 'longer') o.length = 'long'; else if (/formal/.test(w) && !/in/.test(w)) o.tone = 'formal'; else if (/friendlier|casual/.test(w)) o.tone = 'friendly';
            return writeDoc(lastWrite.request, o);
        }
        if (LW.looksLikeWrite(text)) return writeDoc(text, extra);
        return null;
    };

    // ---------- My Cheatsheet: favorite styles in a notebook ----------
    const sheetReply = (md) => ({ md: md || 'I opened **My Cheatsheet** for you!', sheet: true, actions: [{ kind: 'sheet', label: 'Open it again', icon: 'book' }] });
    function saveReply(arg) {
        const code = String(arg || '').replace(/^`+|`+$/g, '').trim();
        if (!code) return { md: 'Tell me what to save, like `/save %bingo.C(text)`! You can also press **Save to Cheatsheet** under any style I show you.', actions: [{ kind: 'sheet', label: 'Open My Cheatsheet', icon: 'book' }] };
        return { md: 'Saving `' + code.replace(/`/g, '') + '` to **My Cheatsheet**!', save: { code, name: '' }, actions: [{ kind: 'sheet', label: 'Open My Cheatsheet', icon: 'book' }] };
    }
    const SHEET_ASK = /^\s*(show|open|see|view)?\s*(me\s+)?(my\s+)?cheat\s?sheet\s*[?!.]*$|^\s*(show|open|see|view)\s+(me\s+)?my\s+(favorites|saved styles)\s*[?!.]*$/i;
    const shown = (code) => code.replace(/\btext\b/, 'Aa');
    function sheetEl(act, close) {
        const box = h('div', { class: 'libsheet' }); const list = h('div', { class: 'libs-list' });
        const note = h('small', { class: 'libs-note', text: 'Opening your notebook...' });
        const empty = h('div', { class: 'libs-empty' });
        const find = h('input', { class: 'libs-find', type: 'search', placeholder: 'Search...', 'aria-label': 'Search My Cheatsheet' });
        const own = h('input', { class: 'libs-own', placeholder: 'Add your own, like %bingo.C(text)', 'aria-label': 'Add to My Cheatsheet' });
        let items = [], stop = null, first = true;
        const rows = new Map();   // id -> row. Rows are kept and updated, so typing is never interrupted and nothing flashes
        const fail = (e) => { note.textContent = e.message || 'That did not work!'; };
        const tool = (icon, label, onclick, cls) => h('button', { class: 'libs-tool' + (cls ? ' ' + cls : ''), type: 'button', title: label, 'aria-label': label, onclick }, ico(icon));
        const make = (x) => {
            const pv = h('div', { class: 'libs-pv kd-doc' }); UI.kd(pv, shown(x.code));
            const nm = h('input', { class: 'libs-name', placeholder: 'Name it', 'aria-label': 'Name' }); nm.addEventListener('change', () => root.LibSheet.update(x.id, { name: nm.value }).catch(fail));
            const nt = h('input', { class: 'libs-memo', placeholder: 'Add a note...', 'aria-label': 'Note' }); nt.addEventListener('change', () => root.LibSheet.update(x.id, { note: nt.value }).catch(fail));
            const el = h('div', { class: 'libs-row' },
                h('div', { class: 'libs-top' }, pv, nm, h('div', { class: 'libs-btns' },
                    tool('plus', 'Insert', () => act({ kind: 'insert', text: x.code })),
                    tool('copy', 'Copy', () => act({ kind: 'copy', text: x.code })),
                    tool('trash', 'Remove', () => { el.classList.add('out'); setTimeout(() => root.LibSheet.remove(x.id).catch((e) => { el.classList.remove('out'); fail(e); }), 190); }, 'del'))),
                h('button', { class: 'libs-code', type: 'button', title: 'Copy', onclick: () => act({ kind: 'copy', text: x.code }) }, x.code), nt);
            return { el, nm, nt };
        };
        const draw = () => {
            const q = find.value.trim().toLowerCase(); let shownCount = 0, at = 0;
            note.textContent = items.length ? items.length + ' saved' : '';
            const ids = new Set(items.map((x) => x.id));
            rows.forEach((r, id) => { if (!ids.has(id)) { r.el.remove(); rows.delete(id); } });
            items.forEach((x) => {
                let r = rows.get(x.id);
                if (!r) { r = make(x); rows.set(x.id, r); r.el.style.setProperty('--i', first ? Math.min(at, 8) : 0); }
                if (document.activeElement !== r.nm) r.nm.value = x.name || '';
                if (document.activeElement !== r.nt) r.nt.value = x.note || '';
                if (list.children[at] !== r.el) list.insertBefore(r.el, list.children[at] || null);
                at++;
                const hit = !q || (x.name + ' ' + x.code + ' ' + x.note).toLowerCase().includes(q);
                r.el.hidden = !hit; if (hit) shownCount++;
            });
            empty.textContent = !items.length ? 'Nothing saved yet! Press Save to Cheatsheet under a style, or tap the stars in /guide.' : !shownCount ? 'Nothing matches that!' : '';
            empty.hidden = !empty.textContent; find.hidden = items.length < 2 && !q; foot.hidden = !items.length;
            if (items.length) first = false;
        };
        const addOwn = () => { const code = own.value.trim(); if (!code) return; own.value = ''; root.LibSheet.add({ code, name: '' }).catch(fail); };
        own.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); addOwn(); } });
        find.addEventListener('input', draw);
        const page = () => '# My Cheatsheet\n\n' + items.map((x) => '- ' + (x.name ? '**' + x.name.replace(/\*/g, '') + '** ' : '') + shown(x.code) + ' `' + x.code.replace(/`/g, '') + '`' + (x.note ? ' ' + x.note : '')).join('\n');
        const foot = h('div', { class: 'libs-foot' },
            h('button', { class: 'libs-link', type: 'button', onclick: () => act({ kind: 'copy', text: page() }) }, ico('copy'), 'Copy as a page'),
            h('button', { class: 'libs-link', type: 'button', onclick: () => act({ kind: 'insert', text: page() }) }, ico('plus'), 'Insert as a page'));
        foot.hidden = true; find.hidden = true; empty.hidden = true;
        box.append(h('div', { class: 'libs-head' }, close ? tool('back', 'Back to Lib', close, 'libs-back') : null, h('b', {}, 'My Cheatsheet'), note), find,
            h('div', { class: 'libs-scroll' }, list, empty, foot),
            h('div', { class: 'libs-add' }, own, tool('plus', 'Add', addOwn, 'go')));
        const show = (l) => { if (stop && !box.isConnected) { stop(); return; } items = l; draw(); };
        stop = root.LibSheet.watch(show);
        root.LibSheet.list().then((l) => { items = l; draw(); }).catch(fail);
        return box;
    }
    const keep = (code, name) => root.LibSheet.add({ code, name: name || '' }).then(() => UI.toast('Saved to My Cheatsheet!')).catch((e) => UI.toast(e.message || 'That did not save!', { bad: true }));

    // ---------- /guide: browse the styles by category ----------
    const guideCache = new Map();
    const sample = (code) => { const k = code; if (guideCache.has(k)) return guideCache.get(k); const el = h('span'); try { UI.kd(el, code.replace(/text/, 'Aa')); } catch (e) { el.textContent = 'Aa'; } guideCache.set(k, el.innerHTML); return el.innerHTML; };
    function guideEl(ask, start) {
        const cats = [['Core', index.entries.filter((e) => e.kind === 'style' && e.core)]].concat([...index.cats.entries()]); const box = h('div', { class: 'libguide' }); const tabs = h('div', { class: 'libg-tabs' }), grid = h('div', { class: 'libg-grid' }), more = h('div', { class: 'libg-more' });
        let cur = Math.max(0, cats.findIndex(([n]) => start && n.toLowerCase().includes(String(start).toLowerCase()))); let limit = 48;
        const draw = () => {
            tabs.textContent = ''; cats.forEach(([n, l], i) => tabs.append(h('button', { class: 'libg-tab' + (i === cur ? ' on' : ''), onclick: () => { cur = i; limit = 48; draw(); } }, n, h('small', { text: String(l.length) }))));
            grid.textContent = ''; more.textContent = ''; const [name, list] = cats[cur]; box.dataset.cat = name;
            list.slice(0, limit).forEach((e, i) => { const b = h('button', { class: 'libg-item', title: e.name + '  ' + (e.tag ? tagForm(e)[0] : fmtSyntax(e)), style: '--i:' + (i % 24), onclick: () => ask(e.name) }); const s = h('span', { class: 'libg-s' }); s.innerHTML = sample(e.tag ? tagForm(e)[0] : e.codes[0]); b.append(s, h('small', { text: e.name.replace(/ Chips?$/, '') })); const code = e.tag ? tagForm(e)[0] : e.codes[0]; const star = h('button', { class: 'libg-star', type: 'button', title: 'Save ' + e.name + ' to My Cheatsheet', 'aria-label': 'Save to My Cheatsheet', onclick: () => keep(code, e.name.replace(/ Chips?$/, '')) }, ico('star')); grid.append(h('div', { class: 'libg-cell' }, b, star)); });
            if (list.length > limit) more.append(h('button', { class: 'btn sm', onclick: () => { limit += 60; draw(); } }, 'Show more (' + (list.length - limit) + ' left)'));
        };
        box.append(tabs, grid, more); draw(); return box;
    }
    // ---------- the chat window ----------
    UI.libChat = (o) => {
        o = o || {}; const el = h('div', { class: 'libchat cy' }); const log = h('div', { class: 'liblog', 'aria-live': 'polite' }); const sug = h('div', { class: 'libsug' });
        const inp = h('input', { class: 'inp', placeholder: 'Ask Lib about Keydown, or type /guide...', 'aria-label': 'Ask Lib', autocomplete: 'off' });
        const avatar = () => h('span', { class: 'libav' }, h('img', { src: 'brand/assets/lib-cyan.svg', alt: 'Lib' }));
        const add = (who, node) => { const b = h('div', { class: 'libb ' + who }, who === 'lib' ? avatar() : null, node); log.append(b); log.scrollTop = log.scrollHeight; return b; };
        const act = (a) => {
            if (a.kind === 'copy') { try { navigator.clipboard.writeText(a.text); UI.toast('Copied!'); } catch (e) { UI.toast('Could not copy.', { bad: true }); } }
            else if (a.kind === 'insert') { if (o.insert) { o.insert(a.text); UI.toast('Inserted!'); } else { try { navigator.clipboard.writeText(a.text); UI.toast('Copied! Paste it in a page.'); } catch (e) { /* no clipboard */ } } }
            else if (a.kind === 'chips') { if (o.chips) o.chips(a.style); else UI.toast('Open a page in edit mode and press Chips.'); }
            else if (a.kind === 'ask') send(a.text);
            else if (a.kind === 'save') keep(a.text, a.name);
            else if (a.kind === 'sheet') openSheet();
            else if (a.kind === 'sum') { if (!lastSum) return; add('me', h('div', { class: 'libmsg', text: a.label })); say(Lib.summaryFlow('summarize', Object.assign({}, lastSum.opts, { length: a.len, source: lastSum.source }))); }
            else if (a.kind === 'write') { add('me', h('div', { class: 'libmsg', text: a.label })); say(writeDoc(a.request, a.opts)); }
            else if (a.kind === 'page') { if (!FB.createPage) { UI.toast('Open Flowbin to make a page.'); return; } const p = FB.createPage({ title: a.title, body: a.text }); UI.toast('Made a page!'); if (UI.go) UI.go('#/p/' + p.id); }
        };
        let menu = null;
        const closeSheet = () => { if (!menu) return; const m = menu; menu = null; m.classList.add('out'); setTimeout(() => { m.remove(); inp.focus(); }, 200); };
        const openSheet = () => {
            if (menu) return;
            menu = h('div', { class: 'libsheet-menu', role: 'dialog', 'aria-label': 'My Cheatsheet' },
                sheetEl(act, closeSheet));
            menu.addEventListener('keydown', (e) => { if (e.key === 'Escape') { e.stopPropagation(); e.preventDefault(); closeSheet(); } });
            el.append(menu);
        };
        const docCard = (d) => {
            const prev = h('div', { class: 'libdoc-b kd-doc' }); UI.kd(prev, d.md);
            const refine = [['Shorter', { length: 'short' }], ['Longer', { length: 'long' }], ['More formal', { tone: 'formal' }], ['Friendlier', { tone: 'friendly' }], ['Another take', { seed: (d.opts.seed || 0) + 1 }]];
            const types = h('select', { class: 'libtype', 'aria-label': 'Change the kind of document', title: 'Change the kind of document' }, h('option', { value: '' }, 'Change type...'), root.LibWrite.types().map((t) => h('option', { value: t.id }, t.name)));
            types.addEventListener('change', () => { if (types.value) { const id = types.value; const nm = root.LibWrite.types().find((t) => t.id === id).name; add('me', h('div', { class: 'libmsg', text: 'As a ' + nm.toLowerCase() })); say(writeDoc(d.request, Object.assign({}, d.opts, { type: id }))); } });
            const bar = h('div', { class: 'libact libdoc-act' },
                h('button', { class: 'btn sm', onclick: () => act({ kind: 'insert', text: d.md }) }, ico('plus'), 'Insert'),
                h('button', { class: 'btn sm', onclick: () => act({ kind: 'copy', text: d.md }) }, ico('copy'), 'Copy Keydown'),
                FB.createPage ? h('button', { class: 'btn sm', onclick: () => act({ kind: 'page', title: d.title, text: d.md }) }, ico('file-plus'), 'Make a page') : null);
            const bar2 = h('div', { class: 'libact libdoc-act' }, refine.map(([l, ex]) => h('button', { class: 'libchip', onclick: () => { add('me', h('div', { class: 'libmsg', text: l })); say(writeDoc(d.request, Object.assign({}, d.opts, ex, ex.seed ? {} : { seed: (d.opts.seed || 0) + 1 }))); } }, l)), types);
            return h('div', { class: 'libdoc' }, h('div', { class: 'libdoc-h' }, h('b', { text: d.typeName }), h('small', { text: d.words + ' words, ' + d.placeholders + ' yellow chips to fill in' })), prev, bar, bar2);
        };
        const say = (r) => { const body = h('div', { class: 'libmsg kd-doc' }); UI.kd(body, r.md); if (r.node) { try { body.append(r.node()); } catch (e) { /* preview not available */ } } if (r.guide != null) body.append(guideEl((n) => send(n), r.guide)); if (r.sheet) openSheet(); if (r.save) keep(r.save.code, r.save.name); const acts = r.actions && r.actions.length ? h('div', { class: 'libact' }, r.actions.filter((a) => a.kind !== 'chips' || o.chips).map((a) => h('button', { class: 'btn sm', onclick: () => act(a) }, ico(a.icon || 'check'), a.label))) : null; const card = r.doc ? docCard(r.doc) : null; const bub = add('lib', h('div', { class: 'libcol' }, body, card, acts)); bub.classList.add('in'); if (r.guide != null) setTimeout(() => { log.scrollTop = bub.offsetTop - 6; }, 30); };
        const send = async (text) => {
            text = String(text || inp.value).trim(); if (!text) return; inp.value = ''; add('me', h('div', { class: 'libmsg', text })); sug.style.display = 'none';
            const dots = add('lib', h('div', { class: 'libdots', 'aria-label': 'Lib is thinking' }, h('i'), h('i'), h('i')));
            await Lib.train(); let wr = SHEET_ASK.test(text) ? sheetReply() : null; const sheetAsk = !!wr; const skill = !sheetAsk && root.LibSkills && text[0] !== '/' || /^\/(style|code)\b/i.test(text) ? (root.LibSkills && root.LibSkills.intent(text)) : null;
            if (skill) wr = Lib.skillFlow(text, skill);
            if (wr) { /* the skills or the cheatsheet answered */ }
            else if (Lib.wantsSummary(text)) { try { await Lib.ensureWriter(); } catch (e) { /* the summarizer lives in the same file */ } wr = Lib.summaryFlow(text); }
            else if (Lib.wantsWrite(text)) { try { await Lib.ensureWriter(); wr = Lib.writeFlow(text); } catch (e) { wr = { md: 'I could not load my writing model just now (' + (e && e.message || e) + '). Check your connection and try again!', actions: [] }; } }
            if (!wr && /\b(train|create|build|make|teach|code)\b.{0,30}\b(ai|model|llm|chatbot|language model)\b|\b(the |your )?lab\b\s*[?!.]*$/i.test(text)) wr = { md: 'Yes, you can build your own small AI! Open the #C#Lab# ([Open the Lab](lab.html)), paste or add text, pick a size and press Train. It learns in a background worker, so your browser stays smooth, and the model is saved on your computer. You can write with it, ask it about your text, and download it!', actions: [] };
            if (!wr && text[0] !== '/' && !Lib.isSocial(text)) wr = smart(text);
            const docQ = /\b(this|my|the|that)\s+(doc|document|page|note|notes|text|file)\b|\b(does|did)\s+(it|this|the (doc|page|document))\s+(say|mention|talk)|according to (this|my|the)|in (this|my|the) (doc|page|document|note)/i.test(text);
            if (!wr && docQ && !Lib.wantsSummary(text) && text[0] !== '/') { try { await Lib.ensureWriter(); } catch (e) { /* the document search lives in the same file */ } wr = Lib.docFlow(text); }
            if (!wr && text.length > 3 && text[0] !== '/' && !Lib.isSocial(text)) { try { await Lib.ensureFacts(); wr = Lib.factFlow(text); } catch (e) { wr = null; } }
            if (!wr && text.length > 6 && text[0] !== '/' && !Lib.isSocial(text) && /\?\s*$|^(what|why|how|when|where|who|which|does|is|are|can|did)\b/i.test(text)) { try { await Lib.ensureWriter(); } catch (e) { /* ok */ } wr = Lib.docFlow(text); }
            await new Promise((r) => setTimeout(r, 380 + Math.min(500, text.length * 8))); dots.remove(); say(wr || reply(text));
        };
        inp.addEventListener('keydown', (e) => { if (e.key === 'Enter') send(); });
        const form = h('div', { class: 'libin' }, h('button', { class: 'btn libsheetbtn', type: 'button', title: 'My Cheatsheet', 'aria-label': 'My Cheatsheet', onclick: () => openSheet() }, ico('book')), inp, h('button', { class: 'btn libgo', onclick: () => send() }, ico('send'), 'Ask'));
        Lib.SUGGEST.forEach((s) => sug.append(h('button', { class: 'libchip', onclick: () => send(s) }, s)));
        el.append(log, sug, form);
        // first time: Lib studies Keydown, then says hello
        const study = h('div', { class: 'libstudy' }, h('b', { text: 'Lib is studying Keydown...' }), h('div', { class: 'gbar' }, h('i')), h('small', { class: 'muted', text: 'Reading the guide' }));
        if (!index) { sug.style.display = 'none'; add('lib', study); let done = 0; const total = 22; Lib.train((t) => { done++; study.querySelector('i').style.width = Math.min(100, Math.round(done / total * 100)) + '%'; study.lastChild.textContent = t; }).then(() => { study.closest('.libb').remove(); greet(); }); } else greet();
        function greet() { say({ md: 'Hi, I am %bingo.C(Lib)! I have studied ++C}' + index.styles + ' chip styles++ and ++C}' + index.topics + ' Keydown topics++. Ask me by name (*Gel Bubble Chip*), by syntax (`#C#text#`) or by topic (*how do I make a heading*). I can also ++Y##write documents++, ++Y##design new styles++ with you, ++Y##write code++ and ++Y##chat++! Ask me *what can you do*!', actions: [] }); sug.style.display = ''; setTimeout(() => inp.focus(), 50); }
        el.send = send; return el;
    };
    UI.askLib = (o) => { const chat = UI.libChat(o); const m = UI.modal('Ask Lib', chat, { wide: true, nofocus: true }); m.box.classList.add('libmodal'); return m; };
    // Ctrl J (or Cmd J) opens Lib in a floating cyan panel anywhere in Flowbin; Esc or Ctrl J closes it, and the chat is kept
    let quick = null;
    const activeEditor = () => { const t = document.querySelector('textarea.editor, textarea.filein'); return t && t.isConnected ? t : null; };
    // where the last text box (or editable page) was, so Insert can write there even after the panel took focus
    let lastEd = null, lastRange = null;
    const editable = (e) => e && (e.tagName === 'TEXTAREA' || (e.tagName === 'INPUT' && /^(text|search|)$/.test(e.type)) || e.isContentEditable);
    document.addEventListener('focusin', (e) => { if (editable(e.target) && !e.target.closest('.libquick, .libchat')) lastEd = e.target; }, true);
    document.addEventListener('selectionchange', () => { const s = getSelection(); if (s && s.rangeCount && lastEd && lastEd.isContentEditable && lastEd.contains(s.anchorNode)) lastRange = s.getRangeAt(0).cloneRange(); });
    function genericInsert(text) {
        const ta = activeEditor(); if (ta) { ta.focus(); ta.setRangeText(text, ta.selectionStart, ta.selectionEnd, 'end'); ta.dispatchEvent(new Event('input')); return true; }
        const e = lastEd && lastEd.isConnected ? lastEd : null; if (!e) return false; e.focus();
        const chosen = e.isContentEditable ? (lastRange ? lastRange.toString() : '') : (e.value || '').slice(e.selectionStart, e.selectionEnd);
        if (chosen && /text/.test(text)) text = text.replace(/text/, chosen);   // wrap the words you had selected
        if (e.isContentEditable) {
            if (lastRange) { const s = getSelection(); s.removeAllRanges(); s.addRange(lastRange); }
            // in a visual Keydown document the chip is drawn right away (typing the same text would be converted live, but pasted text is not)
            // a whole document (several lines): the visual editor draws it the way a .kd file opens
            if (/\n/.test(text) && root.kdDoc && root.kdDoc.toEditorHtml) { const rg = lastRange ? lastRange.cloneRange() : null; root.kdDoc.toEditorHtml(text).then((doc) => { e.focus(); if (rg) { const sel = getSelection(); sel.removeAllRanges(); sel.addRange(rg); } document.execCommand('insertHTML', false, doc); e.dispatchEvent(new Event('input', { bubbles: true })); }); return true; }
            let html = ''; try { if (root.kdDoc && root.kdDoc.inlineHtml && !/\n/.test(text)) html = root.kdDoc.inlineHtml(text); } catch (x) { html = ''; }
            if (html && /^</.test(html) && html !== text) document.execCommand('insertHTML', false, html + '\u200b'); else document.execCommand('insertText', false, text);
            return true;
        }
        e.setRangeText(text, e.selectionStart, e.selectionEnd, 'end'); e.dispatchEvent(new Event('input', { bubbles: true })); return true;
    }
    UI.libQuick = () => {
        if (quick && quick.el.isConnected) { quick.close(); return; }
        if (!quick) quick = { chat: UI.libChat({ insert: (text) => { if (!genericInsert(text)) { try { navigator.clipboard.writeText(text); UI.toast('Copied! Paste it where you want it!'); } catch (e) { /* no clipboard */ } } }, chips: FB.kdUI && FB.kdUI.chipPicker ? (n) => { const ta = activeEditor(); if (ta) FB.kdUI.chipPicker(document.body, ta, n); else UI.toast('Open a page in edit mode and press Chips!'); } : null }) };
        const el = h('div', { class: 'libquick', role: 'dialog', 'aria-label': 'Ask Lib' }, h('div', { class: 'libqh' }, h('img', { class: 'libmini', src: 'brand/assets/lib-cyan.svg', width: 28, height: 20, alt: '' }), h('b', { text: 'Ask Lib' }), h('small', { text: 'Ctrl J' }), h('span', { class: 'grow' }), h('button', { class: 'ibtn', title: 'Close', 'aria-label': 'Close', onclick: () => quick.close() }, ico('x'))), quick.chat);
        quick.el = el; document.body.append(el); requestAnimationFrame(() => el.classList.add('in')); setTimeout(() => { const i = quick.chat.querySelector('.libin input'); i && i.focus(); }, 60);
        const esc = (e) => { if (e.key === 'Escape') { e.stopPropagation(); quick.close(); } }; document.addEventListener('keydown', esc, true);
        quick.close = () => { document.removeEventListener('keydown', esc, true); el.classList.remove('in'); setTimeout(() => el.remove(), 160); };
    };
    window.addEventListener('keydown', (e) => { if ((e.ctrlKey || e.metaKey) && !e.shiftKey && !e.altKey && String(e.key).toLowerCase() === 'j') { e.preventDefault(); e.stopImmediatePropagation(); UI.libQuick(); } }, true);
    UI.libView = () => { const el = h('div', { class: 'screen libscreen' }); const card = h('div', { class: 'libcard' }, h('div', { class: 'libqh libhero' }, h('span', { class: 'libav big' }, h('img', { src: 'brand/assets/lib-cyan.svg', alt: 'Lib' })), h('div', {}, h('b', { text: 'Ask Lib' }), h('small', { text: 'The nerdy bear who has studied Keydown' }))), UI.libChat({})); el.append(card); return el; };
    UI.extraRoutes = Object.assign(UI.extraRoutes || {}, { lib: UI.libView }); UI.extraTitles = Object.assign(UI.extraTitles || {}, { lib: 'Ask Lib' });
})(typeof window !== 'undefined' ? window : globalThis);
