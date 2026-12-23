/* Prodly catalog: Radii Office products only (community products come from the Prodly server). Each line: name | topic | what it is | tags | platforms | price | address | level | who.
   Price: free (every Radii Office product). Level: 1 easy, 2 some learning, 3 expert. Who: solo, team, both. */
(function () {
  var rows = [
    // ---- write and read
    ['Writeout', 'Write and read', 'A document writer with pages, styles, tables, pictures and live Keydown formatting.', 'writing documents word-processor essays letters reports keydown pages print templates', 'web', 'free', '/writeout/', 1, 'both'],
    ['Bitbook', 'Write and read', 'A book and long-document writer with real pages, print layout and a side pane of chapters.', 'writing books documents chapters print pages novels reports keydown', 'web', 'free', '/bitbook/', 1, 'solo'],
    ['Humidnotes', 'Write and read', 'A notebook where every note is written in Keydown, in the look of your choice.', 'notes notebook keydown writing journal themes offline', 'web', 'free', '/humidnotes/', 1, 'solo'],
    ['Waterflow', 'Write and read', 'A clear notebook with streams, notebooks, tags, a quick switcher and wiki links.', 'notes notebook tags wiki links tasks calendar keydown offline knowledge', 'web', 'free', '/waterflow/', 1, 'solo'],
    ['iKD Notebook', 'Write and read', 'Notebooks that mix Keydown writing with cells of JavaScript you can run.', 'notebook code javascript keydown notes programming data learning runnable', 'web', 'free', '/ikd/', 2, 'solo'],
    ['Amber', 'Write and read', 'A slide deck maker for presentations, with shapes, diagrams and speaker tools.', 'presentation slides deck talk pitch shapes diagrams keydown', 'web', 'free', '/amber/', 1, 'both'],
    ['Peeker', 'Write and read', 'Mark up, sign, fill in and rearrange PDF files, and edit the text inside them.', 'pdf sign forms edit annotate documents pages merge', 'web', 'free', '/peeker/', 1, 'solo'],
    ['Doxy', 'Write and read', 'Turns pages you write in Keydown into a documentation site with search and dark mode.', 'documentation docs website wiki handbook manual keydown export host', 'web', 'free', '/doxy/', 2, 'team'],
    ['Keydown', 'Write and read', 'A writing language where short marks make headings, chips, boxes and math, used in every Radii app.', 'markup writing markdown language formatting text keydown chips', 'web', 'free', '/docs.html', 2, 'both'],
    ['Lib', 'Write and read', 'A small trained assistant that drafts letters, reports and other documents without inventing facts.', 'ai writing assistant drafts letters reports documents templates', 'web', 'free', '/lib/', 1, 'solo'],
    // ---- plan and organize
    ['Taskra', 'Plan and organize', 'To-do lists with priorities, due dates, filters and .TK files.', 'tasks todo lists priorities deadlines planning productivity reminders', 'web', 'free', '/taskra/', 1, 'solo'],
    ['Hexa', 'Plan and organize', 'A calendar with month views, agendas and .ICS import and export.', 'calendar events schedule planning ics agenda dates', 'web', 'free', '/hexa/', 1, 'both'],
    ['Imbuer', 'Plan and organize', 'A spreadsheet with formulas, charts, SQL and a data grid that handles large tables.', 'spreadsheet excel formulas charts data tables sql budget numbers csv', 'web', 'free', '/imbuer/', 2, 'both'],
    ['Mainkey', 'Plan and organize', 'A relational database app with custom fields, filters, table grids and gallery views.', 'database records inventory catalog collection tables relational airtable organize', 'web', 'free', '/mainkey/', 2, 'both'],
    ['Formly', 'Plan and organize', 'Build and share forms and surveys in a glossy look.', 'forms surveys quiz questionnaire collect responses sign-up', 'web', 'free', '/formly/', 1, 'both'],
    ['Delta', 'Plan and organize', 'A math workspace with a live graphing calculator, LaTeX and a calculator.', 'math graphing calculator latex equations homework science students', 'web', 'free', '/delta/', 2, 'solo'],
    ['Flowbin', 'Plan and organize', 'Pages, databases, forms and agents in one workspace, shared live with your team.', 'workspace notion wiki database agents ai team collaboration docs projects live', 'web', 'free', '/flowbin/', 2, 'team'],
    ['Prodly', 'Plan and organize', 'Describe the job and get software that fits, with the reasons.', 'recommend software finder search apps products discover', 'web', 'free', '/prodly/', 1, 'both'],
    ['Cabinet', 'Plan and organize', 'A drive app for keeping and downloading your files in your browser.', 'files drive storage folders documents backup downloads', 'web', 'free', '/cabinet/', 1, 'solo'],
    ['Trigger', 'Plan and organize', 'Type automation rules and watch glowing pods react when your Radii files change.', 'automation rules triggers workflows files no-code', 'web', 'free', '/trigger/', 2, 'solo'],
    // ---- design and media
    ['Pally', 'Design and media', 'A design studio for posters, social posts and slides, from templates.', 'design canva poster social-media graphics templates flyer logo slides branding', 'web', 'free', '/pally/', 1, 'both'],
    ['Pally Cloud', 'Design and media', 'Design together: share a link and edit the same poster, post or slide live.', 'design collaboration live share team poster slides canva figma', 'web', 'free', 'https://pally.radii-office.com', 1, 'team'],
    ['Vida', 'Design and media', 'A video editor and motion design studio with keyframes, effects and pool games for breaks.', 'video editing motion graphics animation youtube keyframes effects export collaboration', 'web', 'free', '/vida/', 2, 'both'],
    ['Audy', 'Design and media', 'A music studio with a piano roll, drum kit, sampler and every Suave instrument.', 'music audio studio beats songs piano drums sampler producer instruments wav', 'web', 'free', '/audy/', 2, 'solo'],
    ['Zonerider', 'Design and media', '3D modeling, animation and rendering that runs in the browser.', '3d modeling animation rendering scenes models blender graphics', 'web', 'free', '/zonerider/', 3, 'solo'],
    ['Inkpath', 'Design and media', 'A vector studio with Bezier editing, layers, gradients, animation and SVG export.', 'vector drawing illustrator svg logo icons illustration inkscape paths gradients', 'web', 'free', '/inkpath/', 2, 'solo'],
    ['Boardly', 'Design and media', 'An endless whiteboard with pens, shapes, sticky notes and text.', 'whiteboard brainstorming sketch sticky-notes diagrams teaching miro drawing', 'web', 'free', '/boardly/', 1, 'both'],
    ['Lattice', 'Design and media', 'Diagrams with arrows that stay attached, auto layout, and diagrams from plain text.', 'diagrams flowcharts charts arrows layout mind-map uml drawio', 'web', 'free', '/lattice/', 2, 'both'],
    ['Tidepool', 'Design and media', 'Snap coloured blocks together to make games, art and music, then share them as a page.', 'blocks coding games art music kids beginners scratch sprites learning', 'web', 'free', '/tidepool/', 1, 'solo'],
    // ---- build and code
    ['Omicron', 'Build and code', 'A visual web page builder, with an app builder and a code workspace inside.', 'website builder pages layout no-code apps web design html', 'web', 'free', '/omicron/', 2, 'both'],
    ['Tiv', 'Build and code', 'A code editor in your browser with 36 languages, synced with Mintcode.', 'code editor ide programming developer languages sync vscode', 'web', 'free', 'https://tiv.radii-office.com/', 2, 'solo'],
    ['Coda', 'Build and code', 'A coding assistant that writes from patterns, explains code, writes tests and decodes errors.', 'coding assistant ai programming tests review explain errors javascript', 'web', 'free', '/coda/', 2, 'solo'],
    ['Mintcode', 'Build and code', 'Code hosting with the Mint version control system, issues and a web editor.', 'code hosting repositories version-control git github issues developers', 'web', 'free', 'https://mintcode.radii-office.com', 3, 'team'],
    ['Nextweb', 'Build and code', 'Make your own sites with NWML pages, NWSS looks and Wython code, and a browser of its own.', 'website language programming pages styles python javascript browser developers', 'web', 'free', 'https://nextweb.radii-office.com', 3, 'solo'],
    ['Suave', 'Build and code', 'A programming language with pools, quantum tricks and 59 built-in modules.', 'programming language developers scripting cli quantum', 'web', 'free', '/suave/', 3, 'solo'],
    ['OpenDB', 'Build and code', 'A free, open database of articles, media and papers, all public domain.', 'database open public-domain articles papers media reference research', 'web', 'free', '/opendb/', 1, 'both'],
    // ---- chat and share
    ['Phosphor', 'Chat and share', 'Chat for communities: servers, channels, voice, roles, forums, galleries and bots in BotScript.', 'chat discord community servers voice messaging bots friends gaming', 'web', 'free', 'https://phosphor.radii-office.com', 1, 'both'],
    ['Binlet', 'Chat and share', 'Private chat for teams: channels, threads, calls, whiteboards and files.', 'chat team slack work class club messaging private threads calls', 'web', 'free', 'https://binlet.radii-office.com', 1, 'team'],
    ['Yuzu', 'Chat and share', 'Email with Keydown in every message.', 'email mail inbox messages gmail outlook keydown', 'web', 'free', '/yuzu/', 1, 'solo'],
    ['Beta', 'Chat and share', 'A friendly microblog with topics, friends, questions and events you can run yourself.', 'microblog social posts twitter friends topics events community', 'web', 'free', 'https://beta.radii-office.com', 1, 'both'],
    ['Antimony', 'Chat and share', 'A message board app with fresh posts, live.', 'forum message-board posts discussion community threads', 'web', 'free', '/antimony/', 1, 'both'],
    ['TGMS', 'Chat and share', 'Write news once and choose, for every reader, where each message goes.', 'news newsletter syndication messages announcements publishing readers', 'web', 'free', '/tgms/', 2, 'team'],
    ['Overshare', 'Chat and share', 'Live shared files with groups, like a small SharePoint.', 'files sharing collaboration sharepoint groups live documents team', 'web', 'free', 'https://overshare.radii-office.com', 1, 'team'],
    ['Onehub', 'Chat and share', 'A tablet on a website with every Radii app, your documents and notifications.', 'hub launcher apps tablet desktop notifications documents home', 'web', 'free', '/onehub/', 1, 'solo'],
    // ---- games and learning
    ['Plunge', 'Games and learning', 'Live multiplayer games you host with a code and play with friends.', 'games multiplayer competitive friends quiz party play volleyball', 'web', 'free', 'https://plunge.radii-office.com', 1, 'both']
  ];
  window.PRODLY_DATA = rows.map(function (r, i) {
    return { id: i, name: r[0], cat: r[1], desc: r[2], tags: r[3].split(' '), plat: r[4].split(' '), price: r[5], url: r[6], level: r[7], who: r[8], by: 'radii' };
  });
  window.PRODLY_TOPICS = ['Write and read', 'Plan and organize', 'Design and media', 'Build and code', 'Chat and share', 'Games and learning', 'Something else'];
})();
