/* TGMS: Transformable Gamut Messaging Syndication (Unlicense / CC0).
   A message is written once, in Keydown. A feed is a list of messages in plain JSON ("tgms": 1). The gamut is the set of ROUTES: each route says
   where a message goes (a webhook, a Humidnotes note, a file, the clipboard, an email draft), in which format (keydown, markdown, html, plain, short),
   through which filters (tags, words) and with which template. Routes are transformable: the publisher can suggest a gamut in the feed, and every
   subscriber edits, replaces or adds routes on their own side, so the same news can land somewhere different for each reader.
   This file has no page code: it makes ids, converts formats, filters, plans deliveries, and reads and writes feeds (TGMS JSON, JSON Feed, RSS, Atom). */
(function (root) {
    'use strict';
    const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
    const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
    const KINDS = { webhook: 'Send to a web address', humidnotes: 'Save as a Humidnotes note', download: 'Download as a file', clipboard: 'Copy to the clipboard', mailto: 'Open an email draft', feed: 'Add to my own feed' };
    const FORMATS = { keydown: 'Keydown', markdown: 'Markdown', html: 'HTML', plain: 'Plain text', short: 'Short (280 characters)' };
    function message(o) { o = o || {}; return { id: o.id || uid(), title: String(o.title || '').trim(), body: String(o.body || ''), tags: (o.tags || []).map((t) => String(t).trim().toLowerCase()).filter(Boolean), time: o.time || new Date().toISOString(), author: o.author || '', link: o.link || '' }; }
    function route(o) { o = o || {}; return { id: o.id || uid(), name: o.name || 'New route', kind: KINDS[o.kind] ? o.kind : 'clipboard', url: o.url || '', format: FORMATS[o.format] ? o.format : 'plain', template: o.template || '', include: (o.include || []).filter(Boolean), exclude: (o.exclude || []).filter(Boolean), words: (o.words || []).filter(Boolean), enabled: o.enabled !== false }; }

    // ---------- formats ----------
    const CHIP = /%[a-z]+\.[A-Za-z0-9]+\(([^)]*)\)/g, PEN = /#[A-Z]{1,2}\.[a-z]+\(([^)]*)\)/g, TAG = /#[A-Z]{1,2}#([^#\n]*)#[#_~=\]\-]?/g;
    function stripKeydown(t) { return String(t).replace(/\{import\s+[^}]*\}\s*/g, '').replace(/::\w+[^\n]*\n?/g, '').replace(CHIP, '$1').replace(PEN, '$1').replace(TAG, '$1').replace(/\{\/?[a-z]+[^}]*\}/gi, '').replace(/^#{1,6}=?\s+/gm, '').replace(/^-#\s+/gm, '').replace(/^>\s?/gm, '').replace(/\*\*([^*]+)\*\*/g, '$1').replace(/\*([^*\n]+)\*/g, '$1').replace(/`([^`]+)`/g, '$1').replace(/^[*+]\s+/gm, '- ').replace(/\n{3,}/g, '\n\n').trim(); }
    function toMarkdown(t) { return String(t).replace(/\{import\s+[^}]*\}\s*/g, '').replace(CHIP, '**$1**').replace(PEN, '**$1**').replace(TAG, '**$1**').replace(/^-#\s+/gm, '_').replace(/\{\/?[a-z]+[^}]*\}/gi, '').replace(/^[*]\s+/gm, '- ').trim(); }
    function toHtml(t) {
        const lines = stripKeydown(toMarkdown(t).replace(/\*\*([^*]+)\*\*/g, '\u0001$1\u0002')).split('\n'); let out = '', list = false;
        const inl = (s) => esc(s).replace(/\u0001([^\u0002]*)\u0002/g, '<strong>$1</strong>');
        lines.forEach((l) => { if (/^- /.test(l)) { if (!list) { out += '<ul>'; list = true; } out += '<li>' + inl(l.slice(2)) + '</li>'; } else { if (list) { out += '</ul>'; list = false; } if (l.trim()) out += '<p>' + inl(l) + '</p>'; } });
        return out + (list ? '</ul>' : '');
    }
    const short = (m, max) => { max = max || 280; const link = m.link ? ' ' + m.link : ''; const head = m.title ? m.title + ': ' : ''; let body = stripKeydown(m.body).replace(/\s+/g, ' '); const room = max - head.length - link.length; if (body.length > room) body = body.slice(0, Math.max(0, room - 1)).replace(/\s+\S*$/, '') + '…'; return (head + body + link).slice(0, max); };
    function render(m, r) {
        let body; const f = r.format;
        if (f === 'keydown') body = m.body; else if (f === 'markdown') body = toMarkdown(m.body); else if (f === 'html') body = toHtml(m.body); else if (f === 'short') return short(m); else body = stripKeydown(m.body);
        const date = new Date(m.time).toISOString().slice(0, 10);
        if (!r.template) return f === 'html' ? (m.title ? '<h2>' + esc(m.title) + '</h2>' : '') + body : (m.title ? (f === 'keydown' || f === 'markdown' ? '# ' + m.title + '\n\n' : m.title + '\n\n') : '') + body + (m.link ? '\n\n' + m.link : '');
        return r.template.replace(/\{(title|body|link|tags|author|date)\}/g, (x, k) => ({ title: m.title, body, link: m.link, tags: m.tags.join(', '), author: m.author, date }[k] || ''));
    }
    // ---------- filters and planning ----------
    function matches(m, r) {
        if (!r.enabled) return false;
        if (r.include.length && !r.include.some((t) => m.tags.indexOf(t.toLowerCase()) >= 0)) return false;
        if (r.exclude.some((t) => m.tags.indexOf(t.toLowerCase()) >= 0)) return false;
        if (r.words.length) { const hay = (m.title + ' ' + stripKeydown(m.body)).toLowerCase(); if (!r.words.some((w) => hay.indexOf(w.toLowerCase()) >= 0)) return false; }
        return true;
    }
    // what would be delivered where, with every transformation already applied
    function plan(m, routes) { return routes.map(route).filter((r) => matches(m, r)).map((r) => ({ route: r, text: render(m, r), message: m })); }
    // ---------- feeds ----------
    function feed(o) { o = o || {}; return { tgms: 1, title: o.title || 'My feed', description: o.description || '', link: o.link || '', author: o.author || '', updated: new Date().toISOString(), routes: (o.routes || []).map(route), messages: (o.messages || []).map(message) }; }
    const toJSON = (f) => JSON.stringify(f, null, 1);
    function toJSONFeed(f) { return JSON.stringify({ version: 'https://jsonfeed.org/version/1.1', title: f.title, description: f.description, home_page_url: f.link || undefined, items: f.messages.map((m) => ({ id: m.id, title: m.title, content_html: toHtml(m.body), content_text: stripKeydown(m.body), url: m.link || undefined, date_published: m.time, tags: m.tags, authors: m.author ? [{ name: m.author }] : undefined })) }, null, 1); }
    function toRSS(f) { return '<?xml version="1.0" encoding="UTF-8"?>\n<rss version="2.0"><channel>\n<title>' + esc(f.title) + '</title>\n<link>' + esc(f.link || '') + '</link>\n<description>' + esc(f.description || f.title) + '</description>\n' + f.messages.slice().reverse().map((m) => '<item><title>' + esc(m.title || short(m, 60)) + '</title>' + (m.link ? '<link>' + esc(m.link) + '</link>' : '') + '<guid isPermaLink="false">' + esc(m.id) + '</guid><pubDate>' + new Date(m.time).toUTCString() + '</pubDate>' + m.tags.map((t) => '<category>' + esc(t) + '</category>').join('') + '<description><![CDATA[' + toHtml(m.body).replace(/\]\]>/g, ']]&gt;') + ']]></description></item>').join('\n') + '\n</channel></rss>\n'; }
    function parseFeed(text, DOMParserCtor) {
        const t = String(text).trim();
        if (t[0] === '{') { const j = JSON.parse(t); if (j.tgms) return feed(j); if (j.version && /jsonfeed/.test(j.version)) return feed({ title: j.title, description: j.description, link: j.home_page_url, messages: (j.items || []).map((i) => ({ id: i.id, title: i.title, body: i.content_text || String(i.content_html || '').replace(/<[^>]+>/g, ''), tags: i.tags, time: i.date_published, link: i.url, author: i.authors && i.authors[0] && i.authors[0].name })) }); throw new Error('That JSON is not a TGMS or JSON Feed file'); }
        const P = DOMParserCtor || (typeof DOMParser !== 'undefined' ? DOMParser : null); if (!P) throw new Error('No XML reader here');
        const x = new P().parseFromString(t, 'text/xml'), txt = (el, n) => { const e = el.getElementsByTagName(n)[0]; return e ? e.textContent.trim() : ''; };
        const items = Array.from(x.getElementsByTagName('item')).concat(Array.from(x.getElementsByTagName('entry')));
        if (!items.length && !x.getElementsByTagName('channel').length && !x.getElementsByTagName('feed').length) throw new Error('That does not look like a feed');
        return feed({ title: txt(x.documentElement, 'title'), messages: items.map((i) => { const l = i.getElementsByTagName('link')[0]; return { id: txt(i, 'guid') || txt(i, 'id') || undefined, title: txt(i, 'title'), body: (txt(i, 'description') || txt(i, 'summary') || txt(i, 'content')).replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim(), time: new Date(txt(i, 'pubDate') || txt(i, 'updated') || txt(i, 'published') || Date.now()).toISOString(), link: l ? (l.getAttribute('href') || l.textContent.trim()) : '', tags: Array.from(i.getElementsByTagName('category')).map((c) => c.textContent) }; }) });
    }
    // merge fetched messages into what we already have, newest first, no repeats
    function merge(have, incoming) { const seen = new Set(have.map((m) => m.id)); const fresh = incoming.filter((m) => !seen.has(m.id)); return { all: have.concat(fresh).sort((a, b) => new Date(b.time) - new Date(a.time)), fresh }; }
    root.TGMS = { KINDS, FORMATS, message, route, feed, plan, render, matches, stripKeydown, toMarkdown, toHtml, short, toJSON, toJSONFeed, toRSS, parseFeed, merge, uid };
})(typeof window !== 'undefined' ? window : globalThis);
