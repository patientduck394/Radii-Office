// Trains Lib's document writer and writes flowbin/libwrite-model.json (copied to lib/libwrite-model.json for the standalone Lib).
// What gets "trained":
//   1. a naive Bayes classifier that tells what kind of document a request asks for (trained on thousands of generated requests, with a held-out test),
//   2. a small TF-IDF search index over the real Radii Office documentation (scripts/docs-src/*.kd), so documents about our own apps use real facts,
//   3. Keydown habits learned from those real documents (how often callouts, tables, lists and checklists really appear), which become Lib's budget.
// It is not a large language model. The finished model is a few hundred kilobytes and runs in the browser.
// Run: node scripts/train_lib_writer.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { TYPES, TOPICS, VERBS } from './libwrite-src/types.mjs';
import { FACTS } from './libwrite-src/facts.mjs';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
let seed = 20261208; const rnd = () => { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; };
const pick = (a) => a[Math.floor(rnd() * a.length)];
const toks = (t) => String(t || '').toLowerCase().replace(/[^a-z0-9' ]+/g, ' ').split(/\s+/).filter(Boolean);

// ---------- 1. the classifier ----------
const LETTER_WORDS = { cover: ['cover letter', 'application letter', 'job application'], email: ['email', 'e-mail'], thanks: ['thank you letter', 'thank you note', 'thank-you letter', 'letter of thanks'], complaint: ['complaint', 'complain'], letter: [] };
const KW = {
  readme: ['readme'], meeting: ['meeting', 'agenda', 'minutes', 'standup'], plan: ['project plan', 'roadmap', 'action plan'], proposal: ['proposal', 'pitch'], report: ['report', 'findings'], status: ['status update', 'progress update', 'weekly update', 'sprint update'],
  essay: ['essay', 'thesis'], blog: ['blog', 'blog post'], study: ['study guide', 'study notes', 'revision', 'cheat sheet', 'flashcard'], lesson: ['lesson plan', 'lesson', 'workshop'], howto: ['how to', 'tutorial', 'step by step', 'walkthrough', 'instructions'],
  faq: ['faq', 'frequently asked'], changelog: ['changelog', 'release notes', 'patch notes'], letter: ['letter', 'cover letter', 'email', 'resignation'], press: ['press release', 'media release', 'news release'], policy: ['policy', 'code of conduct', 'sop', 'standard operating'],
  spec: ['spec', 'prd', 'requirements', 'design doc'], checklist: ['checklist', 'to do list', 'todo list', 'packing list', 'task list'], trip: ['itinerary', 'trip', 'vacation', 'holiday', 'travel plan'], compare: ['compare', 'comparison', 'versus', 'vs', 'pros and cons', 'difference between'],
  job: ['job description', 'job posting', 'job ad', 'hiring'], routine: ['routine', 'daily routine', 'morning routine', 'evening routine', 'daily schedule'], workout: ['workout', 'workout plan', 'training plan', 'exercise plan', 'gym plan'], weekly: ['weekly planner', 'weekly plan', 'weekly schedule', 'timetable'], studyplan: ['study schedule', 'study plan', 'revision timetable', 'revision plan'], meal: ['meal plan', 'meal prep', 'weekly menu'], chores: ['chore chart', 'cleaning schedule', 'chores plan'], habit: ['habit tracker', 'habit plan', 'habit log', '30 day challenge'], goals: ['goals', 'okr', 'okrs', 'objectives and key results'], budget: ['budget'], event: ['event plan', 'party plan', 'run of show'], recipe: ['recipe'], resume: ['resume', 'cv', 'curriculum vitae'], newsletter: ['newsletter'], social: ['content calendar', 'social media plan', 'posting schedule'], sop: ['sop', 'standard operating procedure', 'runbook', 'process document'], bug: ['bug report', 'issue report', 'bug'], retro: ['retrospective', 'retro', 'post mortem', 'lessons learned'], onboarding: ['onboarding', 'onboarding plan', '30 60 90'], brief: ['project brief', 'creative brief', 'design brief'], swot: ['swot', 'swot analysis'], decision: ['decision record', 'adr', 'decision log'], interview: ['interview plan', 'interview questions', 'interview guide'], notes: ['one pager', 'overview'],
};
const DOCWORDS = ['readme', 'notes', 'agenda', 'minutes', 'plan', 'proposal', 'report', 'update', 'essay', 'outline', 'blog', 'post', 'article', 'guide', 'tutorial', 'lesson', 'faq', 'changelog', 'release notes', 'letter', 'email', 'cover letter', 'press release', 'policy', 'spec', 'prd', 'checklist', 'itinerary', 'trip', 'comparison', 'job description', 'document', 'doc', 'page', 'summary', 'overview', 'study guide', 'how to', 'pitch', 'brief', 'instructions', 'walkthrough', 'roadmap', 'strategy', 'standup', 'announcement', 'paper', 'list', 'one pager', 'handbook', 'manual', 'write up', 'job posting', 'rules', 'guidelines'];
const phrases = (t) => t.ex.slice();
const classes = TYPES.map((t) => t.id);
// the last quarter of each type's phrasings is held out to measure honestly
const train = [], test = [];
TYPES.forEach((t, c) => {
  const ex = phrases(t); const cut = Math.max(2, Math.floor(ex.length * 0.75));
  ex.forEach((p, i) => { const bucket = i < cut ? train : test; for (let k = 0; k < (i < cut ? 14 : 8); k++) { const hasVerb = /^(write|make|create|draft|plan|compare|prepare|generate|announce|propose|outline)\b/i.test(p); const body = (hasVerb ? '' : pick(VERBS) + ' ' + pick(['a', 'an', 'the', 'my', 'our', '']) + ' ') + p; bucket.push([(body + ' ' + pick(TOPICS)).replace(/\s+/g, ' ').trim(), c]); } });
  // short requests like "readme" or "a changelog"
  (KW[t.id] || []).forEach((w) => { for (let k = 0; k < 6; k++) train.push([pick(['write ', 'make ', 'create ', 'draft ', 'I need ', '']) + pick(['a ', 'an ', 'the ', 'my ', '']) + w + ' ' + pick(['for ', 'about ', 'on ', 'for ']) + pick(TOPICS), c]); });
});
const feats = (text) => { const t = toks(text), f = new Set(); t.forEach((w, i) => { f.add(w); if (i) f.add(t[i - 1] + '_' + w); }); return f; };
const count = classes.map(() => ({})), tot = classes.map(() => 0), docs = classes.map(() => 0); const vocab = new Set();
train.forEach(([text, c]) => { docs[c]++; feats(text).forEach((f) => { count[c][f] = (count[c][f] || 0) + 1; tot[c]++; vocab.add(f); }); });
const V = vocab.size, alpha = 0.5, N = train.length;
const unk = classes.map((_, c) => +Math.log(alpha / (tot[c] + alpha * V)).toFixed(3)); const prior = classes.map((_, c) => +Math.log(docs[c] / N).toFixed(3));
// only keep features that are informative (they change the odds between classes), the rest all share the "unseen" value
const w = {}; let kept = 0;
vocab.forEach((f) => {
  const row = classes.map((_, c) => Math.log(((count[c][f] || 0) + alpha) / (tot[c] + alpha * V))); const mx = Math.max(...row), mn = Math.min(...row); if (mx - mn < 0.9) return;
  const sparse = []; row.forEach((v, c) => { if ((count[c][f] || 0) > 0) sparse.push([c, +v.toFixed(2)]); }); if (sparse.length) { w[f] = sparse; kept++; }
});
const nb = { classes, prior, unk, w };
// evaluate (the same scoring the browser runs)
function classify(text) {
  const f = feats(text), sc = prior.slice(); f.forEach((k) => { const r = w[k]; if (r) { for (let c = 0; c < sc.length; c++) sc[c] += unk[c]; r.forEach(([c, v]) => { sc[c] += v - unk[c]; }); } });
  const low = ' ' + toks(text).join(' ') + ' '; classes.forEach((id, c) => { (KW[id] || []).forEach((k) => { if (low.indexOf(' ' + k + ' ') >= 0) sc[c] += 4; }); });
  let b = 0; sc.forEach((s, c) => { if (s > sc[b]) b = c; }); return b;
}
const acc = (set) => set.filter(([t, c]) => classify(t) === c).length / set.length;
const trainAcc = acc(train), testAcc = acc(test);
// a few real, hand-written requests the training data never saw
const REAL = [['write a readme for my weather app', 'readme'], ['draft agenda for tomorrow\'s team meeting', 'meeting'], ['I need a project plan for launching a bakery', 'plan'], ['write a proposal to fund our school library', 'proposal'], ['write a cover letter for a nursing job', 'letter'], ['make a checklist for moving house', 'checklist'], ['how to set up a home network, step by step', 'howto'], ['release notes for version 2.0', 'changelog'], ['compare React and Vue', 'compare'], ['an essay about the printing press', 'essay'], ['faq for my yoga studio', 'faq'], ['lesson plan about fractions for 5th graders', 'lesson'], ['plan a trip to Kyoto for 5 days', 'trip'], ['study guide for the French revolution', 'study'], ['press release for our new store opening', 'press'], ['job description for a barista', 'job'], ['weekly status update on the migration', 'status'], ['write up of the user interviews', 'notes'], ['blog post about learning guitar', 'blog'], ['code of conduct for our club', 'policy'], ['product spec for a dark mode feature', 'spec'], ['quarterly report on sales', 'report'],
  ['make me a morning routine for school days', 'routine'], ['I need a workout plan for building strength at home', 'workout'], ['plan my week for exams', 'weekly'], ['create a study schedule for my math final', 'studyplan'], ['a meal plan for a vegetarian family', 'meal'],
  ['make a chore chart for our house', 'chores'], ['I want a habit tracker for reading', 'habit'], ['write okrs for the marketing team', 'goals'], ['create a monthly budget for a student', 'budget'], ['plan an event for the school fundraiser', 'event'],
  ['write a recipe for banana bread', 'recipe'], ['write my resume for a design job', 'resume'], ['write a newsletter for our club', 'newsletter'], ['make a content calendar for instagram', 'social'], ['write a standard operating procedure for opening the shop', 'sop'],
  ['write a bug report about the login page', 'bug'], ['retrospective for the last sprint', 'retro'], ['onboarding plan for a new developer', 'onboarding'], ['creative brief for the logo project', 'brief'], ['swot analysis for my bakery', 'swot'],
  ['decision record for choosing a database', 'decision'], ['interview questions for a designer', 'interview'], ['my evening routine', 'routine'], ['daily schedule for working from home', 'routine'], ['gym plan for beginners', 'workout']];
const realAcc = REAL.filter(([t, id]) => classes[classify(t)] === id).length / REAL.length;
const missed = REAL.filter(([t, id]) => classes[classify(t)] !== id).map(([t, id]) => t + ' -> ' + classes[classify(t)] + ' (wanted ' + id + ')');

// ---------- 2. the docs index ----------
const STOP = new Set('a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no yes if then than so but also into out up down over about how what when where which who whom more most some any each other such only just very too one two three use used using get gets make makes made'.split(' '));
const strip = (s) => s.replace(/!!?[#=:;]?[A-Z]{1,2}#([^#]*)#/g, '$1').replace(/#[A-Z]{1,2}#([^#]*)#/g, '$1').replace(/\+\+[A-Z]{1,2}\+([^+]*)\+\+/g, '$1').replace(/\[([^\]]+)\]\([^)]*\)/g, '$1').replace(/\*\*([^*]+)\*\*/g, '$1').replace(/__([^_]+)__/g, '$1').replace(/\*([^*]+)\*/g, '$1').replace(/`([^`]+)`/g, '$1').replace(/^\s*[-*+]\s+/, '').replace(/\s+/g, ' ').trim();
const dir = path.join(root, 'scripts/docs-src'); const files = fs.readdirSync(dir).filter((f) => f.endsWith('.kd')).sort();
const chunks = []; const stats = { words: 0, callouts: 0, tables: 0, checklists: 0, lists: 0, headings: 0, chips: 0, codeblocks: 0, dividers: 0 }; const names = new Set(['keydown', 'radii', 'flowbin', 'pally', 'vida', 'phosphor', 'doxy', 'lib', 'writeout']);
for (const f of files) {
  const src = fs.readFileSync(path.join(dir, f), 'utf8'); const lines = src.split('\n'); let title = f.replace(/\.kd$/, ''), h2 = '', inCode = false, buf = [];
  const tm = /^#\s+(.+)$/m.exec(src); if (tm) title = strip(tm[1]); names.add(toks(title)[0] || ''); toks(f.replace(/\.kd$/, '').replace(/-/g, ' ')).forEach((x) => { if (x.length > 3) names.add(x); });
  stats.words += (src.match(/\b[a-z]{2,}\b/gi) || []).length; stats.callouts += (src.match(/^::(note|tip|info|warning|danger|success|important)\b/gm) || []).length; stats.tables += (src.match(/^\|[ -:|]+\|$/gm) || []).length; stats.checklists += (src.match(/^[-*] \[[ x]\]/gm) || []).length; stats.lists += (src.match(/^(?:[-*+] |\d+\. )/gm) || []).length; stats.headings += (src.match(/^#{1,6} /gm) || []).length; stats.chips += (src.match(/(?:#|\+\+|!!)[A-Z]{1,2}[#+]/g) || []).length; stats.codeblocks += (src.match(/^```/gm) || []).length / 2; stats.dividers += (src.match(/^::divider/gm) || []).length;
  const flush = () => { const t = strip(buf.join(' ')); buf = []; if (t.length >= 60 && t.length <= 300 && /[a-z]{3}/.test(t) && !/^[|:]/.test(t)) chunks.push({ h: title + (h2 ? ': ' + h2 : ''), x: t }); };
  for (const l of lines) {
    if (/^```/.test(l)) { inCode = !inCode; flush(); continue; } if (inCode) continue;
    const hm = /^(#{2,3})\s+(.+)$/.exec(l); if (hm) { flush(); h2 = strip(hm[2]).replace(/\{[^}]*\}/g, '').trim(); continue; }
    if (/^(#|::|\||\s*$|-#|\[Open)/.test(l)) { flush(); continue; }
    if (/^\s*[-*+]\s+/.test(l)) { flush(); buf.push(l); flush(); continue; }
    buf.push(l);
  }
  flush();
}
// keep the better chunks first, at most 420
const dedup = []; const seen = new Set(); chunks.forEach((c) => { const k = c.x.slice(0, 50); if (!seen.has(k)) { seen.add(k); dedup.push(c); } });
const kept2 = dedup.slice(0, 420);
const df = {}; kept2.forEach((c) => new Set(toks(c.x + ' ' + c.h).filter((t) => !STOP.has(t) && t.length > 2)).forEach((t) => { df[t] = (df[t] || 0) + 1; }));
const ids = {}; const idf = []; Object.keys(df).forEach((t) => { ids[t] = idf.length; idf.push(+Math.log(1 + kept2.length / df[t]).toFixed(2)); });
const idx = { names: [...names].filter((n) => n.length > 2), vocab: ids, idf, chunks: kept2.map((c) => { const tf = {}; toks(c.x + ' ' + c.h).filter((t) => ids[t] != null).forEach((t) => { tf[t] = (tf[t] || 0) + 1; }); const v = Object.keys(tf).map((t) => [ids[t], tf[t] * idf[ids[t]]]); const norm = Math.sqrt(v.reduce((a, b) => a + b[1] * b[1], 0)) || 1; return { h: c.h, x: c.x, v: v.map(([i, x]) => [i, +(x / norm).toFixed(3)]).sort((a, b) => b[1] - a[1]).slice(0, 18) }; }) };

// ---------- 3. Keydown habits ----------
const per1k = (n) => +(n / (stats.words / 1000)).toFixed(2);
const kd = { corpusWords: stats.words, callPer1k: per1k(stats.callouts), tablePer1k: per1k(stats.tables), listPer1k: per1k(stats.lists), headingPer1k: per1k(stats.headings), chipPer1k: per1k(stats.chips), checklistPer1k: per1k(stats.checklists), codePer1k: per1k(stats.codeblocks), dividerPer1k: per1k(stats.dividers) };

const model = { v: 1, trained: '2026-12-08', types: TYPES.map(({ ex, ...t }) => t), letters: Object.fromEntries(Object.entries(LETTER_WORDS).map(([k, words]) => [k, { words }])), docwords: DOCWORDS, kw: KW, nb, idx, kd, report: { trainExamples: train.length, testExamples: test.length, trainAccuracy: +trainAcc.toFixed(3), heldOutAccuracy: +testAcc.toFixed(3), handWrittenAccuracy: +realAcc.toFixed(3), features: kept, chunks: kept2.length } };
const json = JSON.stringify(model);
fs.writeFileSync(path.join(root, 'flowbin/libwrite-model.json'), json); fs.mkdirSync(path.join(root, 'lib'), { recursive: true }); fs.writeFileSync(path.join(root, 'lib/libwrite-model.json'), json);
console.log('Lib writer trained!');
console.log('  document types:', TYPES.length, ' training requests:', train.length, ' held-out requests:', test.length);
console.log('  accuracy: train', (trainAcc * 100).toFixed(1) + '%', ' held-out', (testAcc * 100).toFixed(1) + '%', ' hand-written', (realAcc * 100).toFixed(1) + '%');
if (missed.length) console.log('  missed:', missed.join(' | '));
console.log('  docs index:', kept2.length, 'chunks from', files.length, 'pages; Keydown habits:', JSON.stringify(kd));
console.log('  model size:', (json.length / 1024).toFixed(0), 'KB');

// ---------- 4. the fact shelf ----------
// A small index of checked facts: every phrasing becomes a bag of lightly stemmed words weighted by how rare they are. Lib only answers when a question matches one well.
const FSTOP = new Set('a an the of to in on for and or with is are was were be been it its this that these those you your we our they them from as at by can will would should do does did not no yes if then than so but also into out up down over about how what when where which who whom why more most some any each other such only just very too one two three i me my tell please there their his her'.split(' '));
const fstem = (w) => w.replace(/(ing|ed|es|s)$/, '');
const ftoks = (t) => toks(t).filter((w) => !FSTOP.has(w) && w.length > 1).map(fstem);
const fdf = {}; FACTS.forEach(([q]) => q.split('|').forEach((p) => new Set(ftoks(p)).forEach((w) => { fdf[w] = (fdf[w] || 0) + 1; })));
const fN = FACTS.reduce((a, [q]) => a + q.split('|').length, 0);
const fidf = {}; Object.keys(fdf).forEach((w) => { fidf[w] = +Math.log(1 + fN / fdf[w]).toFixed(2); });
const facts = { idf: fidf, items: FACTS.map(([q, a]) => ({ q: q.split('|')[0].replace(/^./, (c) => c.toUpperCase()) + '?', p: q.split('|').map((p) => [...new Set(ftoks(p))]), a })) };
const fjson = JSON.stringify(facts);
fs.writeFileSync(path.join(root, 'flowbin/libfacts.json'), fjson); fs.writeFileSync(path.join(root, 'lib/libfacts.json'), fjson);
console.log('  fact shelf:', FACTS.length, 'facts,', fN, 'phrasings,', (fjson.length / 1024).toFixed(0), 'KB');
