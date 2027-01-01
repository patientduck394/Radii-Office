// Builds the legal pages (Terms of Service, Privacy Policy, Community Rules, Cookies and Storage, Data and Deletion) for Phosphor, Binlet, Pally and Flowbin.
// Run: node scripts/build_legal.mjs   Output goes into each product's own public folder (Pally's goes into landing/ so sync.sh copies it). Uncopyright.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const DATE = 'December 12, 2026';
const CONTACT = 'https://radii-office.com/about';

const P = {
  phosphor: {
    name: 'Phosphor', host: 'phosphor.radii-office.com', accent: '#0ea5e9', accent2: '#38bdf8', out: 'phosphor/public', app: '/',
    what: 'a community chat app with servers, channels, direct messages, voice, forums, galleries, apps (bots) and more',
    data: [
      ['Account details', 'your username, display name, a password (stored only as a salted hash, never in readable form), an email address (new accounts need one; only site administrators can see it), your profile picture, banner, bio, status and settings.'],
      ['What you post', 'messages, direct messages, reactions, polls, forum and gallery posts, voice and audio you share, files and pictures you upload, whiteboard drawings, notebook entries, favorites and server settings. Messages in servers are visible to the people in those servers and to that server\'s moderators.'],
      ['Safety and abuse prevention', 'when you sign in or open Phosphor, your device receives a random device id kept in a long-lived cookie, and a fingerprint of your network is derived (a one-way mark, not your address in readable form). These are used to enforce bans and to stop ban evasion, and are visible only to site administrators.'],
      ['Technical records', 'sign-in sessions (a hashed token, when it was made, the browser type), rate-limit counters, and error logs kept by our hosting provider.'],
      ['Apps (bots)', 'if you use or build an App, its script (which is public, under the Unlicense), its stored values and the actions it takes are stored. Commands you send to an App are not posted in the channel and are not saved there; only you and that App receive them (whatever the App then posts in the channel is seen by everyone there). An App can only do what its server allowed it to do.'],
      ['Automatic message checks', 'to keep people safe, Phosphor automatically checks new and edited messages, including direct messages, for words and phrases that may be threatening, hateful, sexual, about self-harm, or swearing. Nothing is blocked by this. If a message matches, a copy of that one message, with who wrote it and where, is shown to site administrators (and to site moderators they have given this permission), who may act on it. To understand it, they can also open up to 20 messages before it and 20 after it, in servers and in direct messages, and every time they do that it is written in a log. Staff can add their own words to look for, words to leave alone, and can run the same check again on older messages. The check runs on our own server and sends nothing to another company. It can be wrong. Copies are deleted after 90 days (for a message staff already decided on, a mark without its words stays, so it is not checked again), also when the message itself was deleted earlier.'],
      ['Staff access to direct messages', 'direct messages and private group chats are not end-to-end encrypted. For safety reasons only (for example a report, a threat, a scam or someone who may be in danger), a site administrator can open and read the private chats of any account, including messages sent before this was added. Site moderators cannot. The administrator has to write down the reason first, and the reason and every chat that is opened are kept in a log. They can only read: nothing is changed, and the people in the chat are not told.'],
      ['Who saw a message', 'people who can see a message can look up who has read that far in the chat. You can leave yourself out in Settings, under Security, with "Show when I have seen messages".'],
      ['The official Phosphor account', 'the staff can write to you, or warn you, through the verified account @phosphor. Everything in your direct messages with @phosphor is read by the staff members who may use that account. We keep a record of official warnings and of which staff member wrote each message. @phosphor never asks for your password.']
    ],
    date: 'December 31, 2026',
    extra_terms: [
      ['Servers, moderators and administrators', 'Servers are run by their owners and moderators, who set their own rules on top of ours and can remove content, time out, kick or ban members of that server. Site administrators can additionally warn, suspend or ban accounts across all of Phosphor and remove content that breaks these Terms or the Community Rules.'],
      ['Apps and bots', 'Apps are written by users. Every App on Phosphor is released under the Unlicense: its code is public to anyone signed in, and anyone may copy and reuse it. By making or keeping an App here you agree to that. We review none of them in advance. Only add an App to a server if you trust its author. App builders are responsible for what their Apps do and must not use Apps for spam, harassment, scraping, or to get around permissions. Games connected to an App (for example from Hyperplay) can only send commands the App owner allowed.'],
      ['Bans and ban evasion', 'If an account is banned, creating or using another account to return is not allowed and may lead to the new account being blocked too. We use device and network marks to detect this. If you think a ban was a mistake, contact us.']
    ],
    deletion: 'In Settings you can delete your account. Your profile is removed and your sign-in stops working. Messages you posted in servers may be removed or shown as from a deleted user, depending on the server. You can also archive your account. When an account is closed we keep a small record (username, display name, email and the date) so that the name cannot be used to impersonate people and so that we can answer abuse reports and appeals. Ban records and device marks are kept for as long as the ban lasts and for a reasonable time after, to stop evasion.',
    storage: [['Sign-in session', 'Keeps you signed in. Required.'], ['Device id (cookie)', 'A random id used to enforce bans and stop ban evasion. It is not used for advertising.'], ['Local storage in your browser', 'Your settings, theme, layout, tabs, drafts and notebook cache, so Phosphor feels the same each time.']]
  },
  pally: {
    name: 'Pally', host: 'pally.radii-office.com', accent: '#f97316', accent2: '#fb923c', out: 'pally-cloud/landing', app: '/app.html',
    what: 'a design studio for graphics, slides, whiteboards, paths and more, with optional live sharing',
    data: [
      ['Your designs on your device', 'by default your designs, pictures, fonts and settings stay in your browser\'s own storage on your computer. We do not receive them unless you share them.'],
      ['Designs you share', 'when you press Share or start live collaboration, the design, its pictures and the fonts it uses are uploaded to our servers so other people can open it. A design shared with a view link can be seen by anyone who has the link. View links stay valid until you stop sharing. Live shared designs are stored while sharing is on.'],
      ['Cursor and presence', 'during live collaboration, the names you choose, cursor positions and edits are sent to the others in the same design.'],
      ['Technical records', 'your network address is used briefly to limit abuse (for example too many new designs), and our hosting provider keeps ordinary request logs. Pally has no accounts and no advertising.'],
      ['Phosphor Apps', 'if a Phosphor App creates or posts a design, a copy of that design is processed by Pally to draw a picture of it.']
    ],
    extra_terms: [
      ['Your designs and our license to run them', 'You own what you make. When you share a design, you give us permission to store it, process it and show it to the people you shared it with, only so that sharing works. Pally itself is free software released under the Unlicense and CC0; these Terms govern the hosted service, not the code.'],
      ['Sharing and view links', 'Anyone with a view link can see that design. Do not share designs that contain private information unless you are happy for everyone with the link to see it. You can stop sharing at any time, which ends access for everyone who had the link.'],
      ['Fonts, pictures and templates', 'Only upload fonts, pictures and other material you have the right to use. The included mascots and icons have their own licenses (Bun, Froggy and Lib are CC0; Vadivam icons are MIT).']
    ],
    deletion: 'Designs on your device are deleted by deleting them in Pally or clearing your browser data. For a shared design, stop sharing from the Share menu: live rooms are closed and the stored copy is deleted. If you chose to freeze a view link when stopping, a read-only copy is kept so that existing links keep working; stop sharing with deletion to remove it completely. If you cannot reach a design anymore and need something removed, contact us with the link.',
    storage: [['Browser storage (IndexedDB and local storage)', 'Holds your designs, custom fonts and settings on your device. Required for Pally to save your work.'], ['No tracking cookies', 'Pally does not use advertising or analytics cookies.']]
  },
  flowbin: {
    name: 'Flowbin', host: 'flowbin.radii-office.com', accent: '#16a34a', accent2: '#4ade80', out: 'radii-office deployment/flowbin', app: '/app',
    what: 'a workspace for pages, databases, tasks and workflows, with optional accounts, shared workspaces and live collaboration for people and agents',
    data: [
      ['Work on your device', 'without an account, your workspace is stored in your browser on your device. We do not receive it.'],
      ['Account details', 'if you make an account: your username, display name and a password stored only as a salted hash.'],
      ['Shared workspace content', 'the pages, databases, tasks, comments, files and workflows in any workspace you put in the cloud, with who changed what and when (the activity feed), members and their roles, invitations, and inbox notifications. Everyone in a workspace can see what the workspace\'s roles allow them to.'],
      ['Agents and tokens', 'agents you add to a workspace get a token (stored only as a hash). What an agent can do is limited by the role you give it; its actions appear in the activity feed.'],
      ['Public links', 'pages you publish or forms you share are visible to anyone with the link until you remove the share.'],
      ['Technical records', 'sign-in sessions (a hashed token, dates, browser type), rate-limit counters that use your network address, and request logs kept by our hosting provider.']
    ],
    extra_terms: [
      ['Workspaces, owners and members', 'A workspace belongs to its owner, who decides who can join and with which role. Owners are responsible for the content and the people they invite. Members should only add content they are allowed to share with the other members.'],
      ['Agents and automation', 'Agents, workflows, webhooks and integrations act with the permissions you give them. You are responsible for what they do and for keeping their tokens secret. Do not use automation to overload the service, to scrape other people\'s data or to send spam.'],
      ['Your content', 'You own your content. You give us permission to store and process it only to run Flowbin for you and the people you share it with. Flowbin has no built-in AI that reads your content; if you connect an outside agent, that agent and its provider have their own terms.']
    ],
    deletion: 'Without an account, clear the workspace or your browser data to delete it. With an account, owners can delete a workspace (its content is then removed from our servers) and you can leave a workspace at any time. To delete your account and its data, contact us. Some records, such as the activity feed in a workspace you left, may remain for the remaining members until that workspace is deleted. Hosting backups may keep data for a short time after deletion.',
    storage: [['Sign-in session', 'Keeps you signed in on this device. Required if you use an account.'], ['Browser storage', 'Holds your workspace on this device, your preferences and your offline copy.'], ['No tracking cookies', 'Flowbin does not use advertising or analytics cookies.']]
  }
};

const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const li = (a) => '<ul>' + a.map((x) => '<li>' + x + '</li>').join('') + '</ul>';
const sec = (n, h, body) => '<section id="s' + n + '"><h2>' + n + '. ' + esc(h) + '</h2>' + body + '</section>';

function terms(p) {
  let n = 0, out = '';
  out += sec(++n, 'Who we are and what this is', '<p>' + p.name + ' (the "Service") is ' + p.what + '. It is a Radii Office product, offered at ' + p.host + '. In these Terms, "we", "us" and "our" mean the Radii Office project that runs the Service, and "you" means anyone who uses it.</p>');
  out += sec(++n, 'Agreeing to these Terms', '<p>By using the Service you agree to these Terms, the <a href="/privacy">Privacy Policy</a> and the <a href="/rules">Community Rules</a>. If you do not agree, please do not use the Service. If you use it for an organization, you confirm you may accept these Terms for that organization.</p>');
  if (p.name !== 'Pally') out += sec(++n, 'Your account', '<p>Give accurate details, keep your password and tokens secret, and tell us if you think someone else has used your account. You are responsible for what happens under your account. You may not sell, share or transfer your account, or pretend to be someone else.</p>');
  p.extra_terms.forEach((x) => { out += sec(++n, x[0], '<p>' + x[1] + '</p>'); });
  if (p.name === 'Pally') out += sec(++n, 'Using Pally with other people', '<p>What you make on your own, on your own device, is yours to do as you like, apart from the law. When you collaborate live with someone else, another person is involved, so the <a href="/rules">Collaboration Guidelines</a> apply. They are strong suggestions, not strict rules, although we may remove a shared design or end a live room if something is clearly harmful or illegal, and we may limit abuse of the Service (for example flooding it).</p>');
  else out += sec(++n, 'What you may not do', '<p>Follow the <a href="/rules">Community Rules</a>. In short: do not break the law, harm or harass people, post illegal or abusive content, spread malware, attack or overload the Service, probe it for weaknesses outside of responsible reporting, scrape or copy it at scale, or get around limits, bans or permissions.</p>');
  out += sec(++n, 'Your content and ownership', '<p>You keep the rights to what you create and post. You give us a worldwide, non-exclusive, royalty-free permission to host, store, copy, process and display your content as needed to run the Service and to show it to the people you chose to share it with. This permission ends when you delete the content or the account, except for copies kept for a short time in backups and for the records described in the Privacy Policy. You promise you have the right to post what you post. The Radii Office software and name, and the Service as a whole, belong to their respective owners and licensors; free software parts keep their own open licenses.</p>');
  out += sec(++n, 'Copyright and reports', '<p>If you believe something on the Service infringes your rights or breaks these Terms, tell us through <a href="' + CONTACT + '">our contact page</a> with enough detail to find it. We may remove content and may close accounts of people who repeatedly infringe.</p>');
  out += sec(++n, 'Changes, downtime and ending', '<p>We may change, pause or end parts of the Service. We try to give notice of big changes. We may suspend or end your access if you break these Terms or if we must by law. You may stop using the Service at any time and delete your account as described in <a href="/data">Your data and deleting it</a>.</p>');
  out += sec(++n, 'No warranty', '<p>The Service is provided "as is" and "as available". We do not promise it will be uninterrupted, error-free or that it will never lose data, so keep your own copies of anything important (the Service lets you export your work). To the fullest extent the law allows, we disclaim all warranties, express or implied.</p>');
  out += sec(++n, 'Limit of liability', '<p>To the fullest extent the law allows, we are not liable for indirect, incidental, special or consequential losses, or for lost profits, data or goodwill, arising from your use of the Service. Because the Service is free, our total liability for any claim is limited to the greater of what you paid us in the last 12 months (probably nothing) and 50 US dollars. Nothing in these Terms limits liability that cannot be limited by law.</p>');
  out += sec(++n, 'Your responsibility', '<p>You agree to be responsible for your content and your use of the Service, and to cover reasonable losses we suffer because you broke these Terms or the law, to the extent the law allows.</p>');
  out += sec(++n, 'Law and disputes', '<p>These Terms are governed by the laws that apply where the Service\'s operator is based, without regard to conflict-of-law rules, and subject to any consumer rights you have in your own country that cannot be waived. Please contact us first so we can try to fix a problem informally.</p>');
  out += sec(++n, 'Changes to these Terms and contact', '<p>We may update these Terms. The date at the top shows the latest version, and continuing to use the Service after a change means you accept it. Questions: <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a>.</p>');
  return out;
}

function privacy(p) {
  let n = 0, out = '';
  out += sec(++n, 'The short version', '<p>' + p.name + ' collects only what it needs to work. We do not sell your data, we do not show advertising, and we do not use your content to train AI models. This page explains what is collected, why, who can see it and how to delete it.</p>' + (p === P.phosphor ? '<p><b>Direct messages are private from other people, but not from the site administrators.</b> They can read them for safety reasons, must write down why, and every look is kept in a log.</p>' : ''));
  out += sec(++n, 'What we collect and keep', '<dl>' + p.data.map((d) => '<dt>' + esc(d[0]) + '</dt><dd>' + d[1] + '</dd>').join('') + '</dl>');
  out += sec(++n, 'Why we use it', li(['To provide the Service: sign you in, store and show your content, and let you share and collaborate.', 'To keep it safe: limit abuse, enforce bans and the Community Rules, and investigate reports.', 'To keep it running: fix bugs, prevent outages and meet legal duties.', 'We do not use your data for advertising, profiling or sale.']));
  out += sec(++n, 'Who can see your data', li(['The people you share with, according to the roles and permissions you set.', p === P.phosphor ? 'The few administrators of the Service, when needed to run it, keep it safe or answer a report. For safety reasons this can include your direct messages and private group chats: see "Staff access to direct messages" above.' : 'The few administrators of the Service, when needed to run it, keep it safe or answer a report.', 'Our hosting and infrastructure provider (Cloudflare), which stores and delivers the data for us under its own terms and privacy commitments.', 'Authorities, only when the law requires it. We do not give data to anyone else.']));
  out += sec(++n, 'Where it is stored', '<p>Data is stored on Cloudflare\'s global network and may be processed in countries other than yours. We take reasonable steps to protect it: passwords and tokens are stored only as hashes, connections use HTTPS, and access is limited. No system is perfectly secure, so please use a strong, unique password.</p>');
  out += sec(++n, 'How long we keep it', '<p>We keep your data while you use the Service and delete it when you delete it or your account, as described in <a href="/data">Your data and deleting it</a>. Some records (for example abuse and ban records, and backups) are kept longer for the reasons given there.</p>');
  out += sec(++n, 'Your choices and rights', '<p>You can look at, change, export and delete much of your data in the Service itself. Depending on where you live, you may also have the right to ask us for a copy of your data, to correct it, to delete it, to object to or restrict some uses, and to complain to a data protection authority. Contact us at <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a> and we will answer within a reasonable time.</p>');
  out += sec(++n, 'Cookies and browser storage', '<p>See <a href="/cookies">Cookies and storage</a>. We use only what the Service needs to work and no advertising or analytics cookies.</p>');
  if (p.name === 'Phosphor') out += sec(++n, 'Children and parental approval', '<p>Phosphor is a chat service where you can meet other people, so if you are a child or teenager, please make sure a parent or guardian knows you use it and has approved. Parents and guardians: you can ask us to look at, correct or delete your child\'s account and data at any time, and we will take that request seriously. Contact us at <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a> and we may ask you to confirm who you are.</p>');
  out += sec(++n, 'Changes', '<p>If we change how we handle data, we will update this page and its date, and tell you about big changes in the Service.</p>');
  return out;
}

function pallyRules() {
  let out = '<p>Pally is a place to make things, and most of it is just you and your own designs, where there is nobody else to affect. These guidelines are only about <b>live collaboration and shared designs</b>, because that is where another person is involved. They are <b>strong suggestions, not strict rules</b>: we trust you to use good judgment.</p>';
  out += sec(1, 'When you collaborate', li(['Be kind to the people in the room. Do not harass, bully or threaten them.', 'Do not draw or write hateful, sexually exploitative or illegal material in a shared design. Anything involving children being harmed is never okay.', 'Do not share other people\'s private information, or work you have no right to share.', 'Do not impersonate someone else in a shared design, or use a shared design to scam or deceive people.', 'Do not flood a room with junk, or try to break or overload the live service.', 'Only share a view link of something you are happy for everyone with the link to see.']));
  out += sec(2, 'Not in collaboration', '<p>Designs that stay on your own device, or that you only share with yourself, are not covered by these guidelines. We do not look at them, and the guidelines do not tell you what to make. The law, and the <a href="/terms">Terms</a>, still apply.</p>');
  out += sec(3, 'If something goes wrong', '<p>Most problems can be fixed by talking, leaving the room or stopping the share. If a shared design or live room is clearly harmful or illegal, or someone keeps abusing the service, we may remove it or limit access to it. You can tell us at <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a> with the link, and if you think we made a mistake, say so and we will take another look.</p>');
  return out;
}

function rules(p) {
  if (p.name === 'Pally') return pallyRules();
  const base = ['Be kind. No harassment, bullying, threats, hate or targeting of people for who they are.', 'No illegal content or activity, and no content that sexually exploits or endangers children. This is reported and permanently banned.', 'No graphic violence, or sexual content that is not clearly labeled and allowed where you post it.', 'No spam, scams, phishing, fake giveaways or impersonation of people or organizations.', 'Respect privacy. Do not share other people\'s private information (doxxing), or content you have no right to share.', 'Respect other people\'s work. Do not post material that infringes copyright or trademarks.', 'No malware, and no attacks on the Service or other people\'s devices. Report security issues to us instead of exploiting them.', 'Do not get around bans, limits, permissions or moderation.'];
  const extra = {
    phosphor: ['Follow your server\'s own rules too. Moderators can remove content and members from their server.', 'Do not mass-message, raid or flood channels, and do not use Apps (bots) to do it.', 'Keep Apps honest: say what they do, only ask for the permissions they need, and never collect people\'s data secretly.', 'Mark or avoid sensitive topics where they are not welcome. Use report and block tools when something bothers you.'],
    pally: ['Only share designs you are happy for people with the link to see.', 'Do not use Pally to make fake documents, IDs, receipts or anything meant to deceive people.', 'Do not use live collaboration to harass others in a shared design.'],
    flowbin: ['Only invite people who should see a workspace, and give them the smallest role they need.', 'Keep agent tokens secret and give agents only the role they need. Do not run agents or workflows that spam, scrape or overload.', 'Do not publish pages or forms that collect people\'s private details under false pretenses.']
    , binlet: ['Follow your team\'s own rules too. Team owners and admins can remove content and members.', 'Only add people who agreed to join, and do not use invite links to flood or spam anyone.', 'Do not use Apps (bots) to harass people or to collect what your teammates write without telling them.']
  }[p.name.toLowerCase()];
  let out = '<p>These rules keep ' + p.name + ' a good place. They apply to everything you do and make here, including names, pictures and what you share.</p>';
  out += sec(1, 'The rules', li(base.concat(extra)));
  out += sec(2, 'What happens if rules are broken', '<p>Depending on how serious it is and whether it repeats, we may remove content, warn you, limit what you can do, suspend you for a while, or ban you permanently. The most serious things, such as threats or child exploitation, lead to an immediate ban and may be reported to the authorities. We try to be fair, but we may act first and explain afterwards when safety is at stake.</p>');
  out += sec(3, 'Reporting and appeals', '<p>' + (p.name === 'Phosphor' || p.name === 'Binlet' ? 'Use the report options in the app, or tell a moderator or administrator. ' : '') + 'You can also contact us at <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a> with a link or description. If you think we made a mistake, tell us and we will take another look.</p>');
  return out;
}

function cookies(p) {
  let out = '<p>' + p.name + ' uses cookies and your browser\'s storage only for the things below. We do not use advertising or analytics cookies, and we do not track you across other websites.</p>';
  out += sec(1, 'What is stored on your device', '<dl>' + p.storage.map((d) => '<dt>' + esc(d[0]) + '</dt><dd>' + d[1] + '</dd>').join('') + '</dl>');
  out += sec(2, 'Controlling it', '<p>You can clear cookies and site data in your browser at any time. Doing so signs you out' + (p.name === 'Phosphor' || p.name === 'Binlet' ? '' : ' and, for work kept only on this device, deletes it, so export anything you want to keep first') + '. Blocking all storage may stop ' + p.name + ' from working.</p>');
  return out;
}

function data(p) {
  let out = '<p>Your data is yours. Here is how to take it with you and how to delete it.</p>';
  out += sec(1, 'Getting your data', '<p>' + (p.name === 'Phosphor' || p.name === 'Binlet' ? 'You can see and save your profile, messages you wrote, saved items and notebook inside ' + p.name + '. To ask for a copy of everything we hold about you, contact us.' : p.name === 'Pally' ? 'Download your designs from Pally in the format you like (PNG, PDF, SVG or a Pally file that can be opened again).' : 'Export your pages, databases and tasks from Flowbin (Markdown, CSV, JSON and more). To ask for a copy of everything we hold about you, contact us.') + '</p>');
  out += sec(2, 'Deleting your data', '<p>' + p.deletion + '</p>');
  out += sec(3, 'Asking us', '<p>For anything these tools do not cover, contact us at <a href="' + CONTACT + '">' + CONTACT.replace('https://', '') + '</a>. We may need to check it is really you before we act.</p>');
  return out;
}

const PAGES = { terms: ['Terms of Service', terms], privacy: ['Privacy Policy', privacy], rules: ['Community Rules', rules], cookies: ['Cookies and Storage', cookies], data: ['Your Data and Deleting It', data] };

function page(p, key) {
  const [title0, fn] = PAGES[key]; const title = key === 'rules' && p.name === 'Pally' ? 'Collaboration Guidelines' : title0;
  const nav = Object.keys(PAGES).map((k) => '<a href="/' + k + '"' + (k === key ? ' aria-current="page"' : '') + '>' + (k === 'rules' && p.name === 'Pally' ? 'Collaboration Guidelines' : PAGES[k][0]) + '</a>').join('');
  const html = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)} · ${p.name}</title>
<meta name="description" content="${esc(title)} for ${p.name}, a Radii Office product.">
<link rel="canonical" href="https://${p.host}/${key}">
<style>
:root{--bg:#f6f8fb;--card:#fff;--ink:#14181f;--dim:#5b6573;--line:#dde3ea;--ac:${p.accent};--ac2:${p.accent2}}
@media (prefers-color-scheme:dark){:root{--bg:#0f1218;--card:#171b23;--ink:#e8edf4;--dim:#9aa6b6;--line:#272e3a}}
*{box-sizing:border-box}html{scroll-behavior:smooth}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.65 Inter,system-ui,-apple-system,"Segoe UI",sans-serif}
a{color:var(--ac)}a:hover{text-decoration:none}
.top{border-bottom:1px solid var(--line);background:var(--card)}
.wrap{max-width:820px;margin:0 auto;padding:0 20px}
.top .wrap{display:flex;align-items:center;gap:14px;padding-top:14px;padding-bottom:14px;flex-wrap:wrap}
.brand{font-weight:800;font-size:1.15rem;color:var(--ink);text-decoration:none;display:flex;align-items:center;gap:8px}
.brand img{display:block;border-radius:7px}
.top .sp{flex:1}.open{background:var(--ac);color:#fff;text-decoration:none;font-weight:700;padding:8px 16px;border-radius:999px;font-size:.9rem}
nav.legal{display:flex;gap:6px;flex-wrap:wrap;padding:14px 0}
nav.legal a{color:var(--dim);text-decoration:none;font-size:.9rem;padding:6px 12px;border:1px solid var(--line);border-radius:999px;background:var(--card)}
nav.legal a[aria-current]{color:#fff;background:var(--ac);border-color:var(--ac)}
main{padding:10px 0 60px}
h1{font-size:2rem;line-height:1.2;margin:18px 0 4px;letter-spacing:-.02em}
.date{color:var(--dim);margin:0 0 22px;font-size:.92rem}
.note{background:var(--card);border:1px solid var(--line);border-left:4px solid var(--ac);border-radius:10px;padding:12px 16px;color:var(--dim);font-size:.93rem;margin-bottom:22px}
section{background:var(--card);border:1px solid var(--line);border-radius:14px;padding:18px 22px;margin:14px 0}
h2{font-size:1.12rem;margin:0 0 8px}
p{margin:8px 0}ul{margin:8px 0;padding-left:22px}li{margin:5px 0}
dt{font-weight:700;margin-top:10px}dd{margin:2px 0 0;color:var(--dim)}
footer{border-top:1px solid var(--line);color:var(--dim);font-size:.88rem;padding:20px 0 40px}
footer .wrap{display:flex;gap:14px;flex-wrap:wrap}
</style></head><body>
<header class="top"><div class="wrap"><a class="brand" href="/"><img src="/favicon.svg" alt="" width="28" height="28">${p.name}</a><span class="sp"></span><a class="open" href="${p.app}">Open ${p.name}</a></div></header>
<div class="wrap"><nav class="legal" aria-label="Legal">${nav}</nav>
<main><h1>${esc(title)}</h1><p class="date">${p.name} · last updated ${p.date || DATE}</p>
<div class="note">This page is written in plain language and describes how ${p.name} really works today. It is not legal advice.</div>
${fn(p)}
</main></div>
<footer><div class="wrap"><span>${p.name} is a Radii Office product.</span><a href="https://radii-office.com/">Radii Office</a><a href="${CONTACT}">Contact</a></div></footer>
</body></html>
`;
  return p.name === 'Pally' ? html.replace(/Community Rules/g, 'Collaboration Guidelines').replace('and the <a href="/rules">Collaboration Guidelines</a>. If you do not agree', 'and the <a href="/rules">Collaboration Guidelines</a> (strong suggestions for live collaboration). If you do not agree') : html;
}

{
  const ph = P.phosphor;
  P.binlet = {
    name: 'Binlet', host: 'binlet.radii-office.com', accent: '#2f6fe0', accent2: '#6aa8ff', out: 'binlet/public', app: '/',
    what: 'a private chat app for teams, with invite-only teams, channels, threads, direct messages, voice calls, whiteboards, files and apps (bots)',
    data: [
      ph.data[0],
      ['What you post', 'messages, direct messages, reactions, polls, posts, voice you share, files and pictures you upload, whiteboard drawings, notebook entries, favorites and team settings. What you post in a team is seen by members of that team who can open the channel.'],
      ['Safety and abuse prevention', ph.data[2][1].replaceAll('Phosphor', 'Binlet')],
      ph.data[3],
      ph.data[4]
    ],
    extra_terms: [
      ['Teams, owners and admins', 'Teams are private and invite-only. A team belongs to its owner, who decides with the team admins who joins, what members may do, and what is kept. They can remove content and people. If you use Binlet for an employer, school or club, their own rules apply too. Binlet site staff have no way in the app to open or join your team; they handle reports, suspensions and bans. Whoever operates the service still stores the data and may access it where the law or the safety of the service requires it.'],
      ['Apps and bots', 'Apps are written by users. An App works only in teams where someone allowed to manage the team added it, with the powers they gave it. You are responsible for the Apps you make or add.'],
      ph.extra_terms[2]
    ],
    deletion: ph.deletion.replaceAll('servers', 'teams').replaceAll('server', 'team').replaceAll('Phosphor', 'Binlet'),
    storage: ph.storage
  };
}
for (const [k, p] of Object.entries(P)) {
  const dir = path.join(ROOT, p.out);
  fs.mkdirSync(dir, { recursive: true });
  for (const key of Object.keys(PAGES)) fs.writeFileSync(path.join(dir, key + '.html'), page(p, key));
  console.log('legal pages written for ' + p.name + ' into ' + p.out);
}
