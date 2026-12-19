/* Prodly catalog: software products only. Each line: name | category | what it is | tags | platforms | price | address | level | who.
   Descriptions are written fresh for Prodly. Price: free, oss (open source), freemium, paid. Level: 1 easy, 2 some learning, 3 expert. Who: solo, team, both. */
(function () {
  var P = 'web win mac linux ios android'.split(' ');
  var rows = [
    // ---- notes and writing
    ['Obsidian', 'Notes and writing', 'Notes kept as plain files you own, joined together with links into a web of ideas.', 'notes markdown linking second-brain offline knowledge plugins writing', 'win mac linux ios android', 'freemium', 'https://obsidian.md', 2, 'both'],
    ['Notion', 'Notes and writing', 'One workspace for notes, documents, wikis and simple databases.', 'notes docs wiki database planning collaboration templates tasks', 'web win mac ios android', 'freemium', 'https://notion.so', 1, 'both'],
    ['Logseq', 'Notes and writing', 'An outliner for daily journals and linked notes that stays on your own computer.', 'notes outliner journal markdown privacy offline linking open-source', 'win mac linux ios android', 'oss', 'https://logseq.com', 2, 'solo'],
    ['Joplin', 'Notes and writing', 'A free note app with markdown, sync of your choice and end to end encryption.', 'notes markdown sync encryption privacy offline open-source', 'win mac linux ios android', 'oss', 'https://joplinapp.org', 1, 'solo'],
    ['Standard Notes', 'Notes and writing', 'Simple private notes that are encrypted before they leave your device.', 'notes privacy encryption simple sync minimal', 'web win mac linux ios android', 'freemium', 'https://standardnotes.com', 1, 'solo'],
    ['Typora', 'Notes and writing', 'A calm markdown editor that shows the finished look while you type.', 'writing markdown editor minimal distraction-free documents', 'win mac linux', 'paid', 'https://typora.io', 1, 'solo'],
    ['iA Writer', 'Notes and writing', 'A focused writing app with a clean page and a focus mode for one sentence at a time.', 'writing focus minimal markdown distraction-free editor', 'win mac ios android', 'paid', 'https://ia.net/writer', 1, 'solo'],
    ['Scrivener', 'Notes and writing', 'A big writing studio for books, scripts and long research projects.', 'writing novel book long-form research outline manuscripts', 'win mac ios', 'paid', 'https://literatureandlatte.com', 2, 'solo'],
    ['Google Docs', 'Notes and writing', 'Documents in the browser that many people can edit at the same moment.', 'docs writing collaboration comments sharing office free', 'web ios android', 'free', 'https://docs.google.com', 1, 'both'],
    ['LibreOffice', 'Notes and writing', 'A complete free office suite with documents, sheets and slides.', 'office docs spreadsheet slides offline open-source free word-processor', 'win mac linux', 'oss', 'https://libreoffice.org', 1, 'both'],
    ['Zotero', 'Notes and writing', 'Collects sources, keeps your references and builds citations for papers.', 'research citations references papers academic bibliography students', 'win mac linux', 'oss', 'https://zotero.org', 2, 'both'],
    // ---- tasks and projects
    ['Todoist', 'Tasks and projects', 'A to-do list that understands plain sentences like "pay rent every month".', 'tasks todo reminders planning lists recurring simple', 'web win mac linux ios android', 'freemium', 'https://todoist.com', 1, 'both'],
    ['Things', 'Tasks and projects', 'A beautiful task manager for Apple devices with projects and a daily plan.', 'tasks todo planning gtd calm apple', 'mac ios', 'paid', 'https://culturedcode.com/things', 1, 'solo'],
    ['TickTick', 'Tasks and projects', 'Tasks, calendar, habits and a focus timer in one place.', 'tasks todo habits calendar timer pomodoro planning', 'web win mac linux ios android', 'freemium', 'https://ticktick.com', 1, 'both'],
    ['Trello', 'Tasks and projects', 'Cards on boards that you drag from column to column.', 'kanban boards tasks projects teams visual simple', 'web ios android', 'freemium', 'https://trello.com', 1, 'team'],
    ['Linear', 'Tasks and projects', 'Fast issue tracking built for software teams that like keyboard shortcuts.', 'issues bugs sprints software teams planning roadmap fast', 'web mac ios', 'freemium', 'https://linear.app', 2, 'team'],
    ['Jira', 'Tasks and projects', 'Heavy duty tracking of work for software teams, with reports and workflows.', 'issues bugs sprints agile software teams enterprise workflows', 'web ios android', 'freemium', 'https://atlassian.com/software/jira', 3, 'team'],
    ['Asana', 'Tasks and projects', 'Plan work across a team with lists, timelines and goals.', 'projects tasks teams timeline planning goals management', 'web ios android', 'freemium', 'https://asana.com', 2, 'team'],
    ['Taiga', 'Tasks and projects', 'An open source agile board for scrum and kanban teams.', 'agile scrum kanban projects open-source teams self-host', 'web', 'oss', 'https://taiga.io', 2, 'team'],
    ['Super Productivity', 'Tasks and projects', 'A to-do list with a built-in time tracker that connects to issue trackers.', 'tasks timer time-tracking planning open-source offline focus', 'win mac linux', 'oss', 'https://super-productivity.com', 2, 'solo'],
    // ---- design
    ['Figma', 'Design', 'Design screens and prototypes in the browser, together with your team.', 'design ui ux prototype wireframe collaboration vector interface', 'web win mac', 'freemium', 'https://figma.com', 2, 'both'],
    ['Penpot', 'Design', 'Open source design and prototyping that teams can host themselves.', 'design ui prototype open-source vector self-host collaboration', 'web', 'oss', 'https://penpot.app', 2, 'both'],
    ['Inkscape', 'Design', 'A free drawing program for logos, icons and illustrations made of shapes.', 'vector illustration logo drawing svg open-source free', 'win mac linux', 'oss', 'https://inkscape.org', 2, 'solo'],
    ['GIMP', 'Design', 'A free photo editor with layers, brushes and many filters.', 'photo editing image layers retouch open-source free raster', 'win mac linux', 'oss', 'https://gimp.org', 3, 'solo'],
    ['Krita', 'Design', 'A free painting program made for artists and comic makers.', 'painting drawing illustration art comics animation brushes open-source tablet', 'win mac linux', 'oss', 'https://krita.org', 2, 'solo'],
    ['Affinity Designer', 'Design', 'A one time purchase vector design app with fast tools.', 'vector illustration design logo icons one-time-purchase', 'win mac ios', 'paid', 'https://affinity.serif.com', 2, 'solo'],
    ['Canva', 'Design', 'Make posters, slides and social posts from ready made templates.', 'design templates posters social slides easy marketing beginners', 'web ios android', 'freemium', 'https://canva.com', 1, 'both'],
    ['Blender', 'Design', 'A free studio for 3D models, animation, rendering and even video editing.', '3d modeling animation rendering sculpting games open-source free vfx', 'win mac linux', 'oss', 'https://blender.org', 3, 'both'],
    ['Excalidraw', 'Design', 'A virtual whiteboard where everything looks hand drawn.', 'whiteboard diagram sketch brainstorming collaboration simple free', 'web', 'oss', 'https://excalidraw.com', 1, 'both'],
    ['Miro', 'Design', 'An endless online board for workshops, maps and brainstorming.', 'whiteboard brainstorming workshops diagrams collaboration teams', 'web ios android', 'freemium', 'https://miro.com', 1, 'team'],
    // ---- audio and video
    ['DaVinci Resolve', 'Video and audio', 'Professional video editing, color grading and sound in a free download.', 'video editing color-grading film youtube audio effects free', 'win mac linux', 'freemium', 'https://blackmagicdesign.com/products/davinciresolve', 3, 'both'],
    ['Kdenlive', 'Video and audio', 'A friendly open source video editor with a clear timeline.', 'video editing timeline open-source free youtube beginners', 'win mac linux', 'oss', 'https://kdenlive.org', 2, 'solo'],
    ['Shotcut', 'Video and audio', 'A simple free video editor that runs on every computer.', 'video editing free simple open-source cutting', 'win mac linux', 'oss', 'https://shotcut.org', 1, 'solo'],
    ['OBS Studio', 'Video and audio', 'Record your screen or stream live with scenes and overlays.', 'recording streaming screen-capture live twitch youtube open-source free', 'win mac linux', 'oss', 'https://obsproject.com', 2, 'solo'],
    ['Audacity', 'Video and audio', 'Record and edit audio, clean up noise and export podcasts.', 'audio editing podcast recording noise open-source free music', 'win mac linux', 'oss', 'https://audacityteam.org', 1, 'solo'],
    ['Reaper', 'Video and audio', 'A light and deep music studio for recording and mixing songs.', 'music production recording mixing daw audio cheap', 'win mac linux', 'paid', 'https://reaper.fm', 3, 'solo'],
    ['LMMS', 'Video and audio', 'Make beats and songs with a free studio and built in synths.', 'music production beats daw synth free open-source', 'win mac linux', 'oss', 'https://lmms.io', 2, 'solo'],
    ['VLC', 'Video and audio', 'Plays almost any video or audio file you throw at it.', 'media player video audio free open-source streaming', 'win mac linux ios android', 'oss', 'https://videolan.org', 1, 'solo'],
    ['Handbrake', 'Video and audio', 'Turns videos into other formats and smaller files.', 'video convert transcode compress free open-source', 'win mac linux', 'oss', 'https://handbrake.fr', 1, 'solo'],
    // ---- developer tools
    ['Visual Studio Code', 'Code editors', 'A popular code editor with thousands of add-ons for every language.', 'code editor programming extensions debugging git free web javascript python', 'win mac linux', 'free', 'https://code.visualstudio.com', 2, 'both'],
    ['Neovim', 'Code editors', 'A keyboard driven editor that is fast, tiny and endlessly customizable.', 'code editor terminal vim keyboard open-source programming fast', 'win mac linux', 'oss', 'https://neovim.io', 3, 'solo'],
    ['Zed', 'Code editors', 'A very fast code editor with editing together built in.', 'code editor fast collaboration programming rust', 'mac linux', 'oss', 'https://zed.dev', 2, 'both'],
    ['JetBrains IntelliJ IDEA', 'Code editors', 'A smart environment for Java and Kotlin that finishes and checks your code.', 'ide java kotlin programming debugging refactoring enterprise', 'win mac linux', 'freemium', 'https://jetbrains.com/idea', 3, 'both'],
    ['PyCharm', 'Code editors', 'A Python environment with testing, debugging and data tools.', 'ide python programming debugging data-science django', 'win mac linux', 'freemium', 'https://jetbrains.com/pycharm', 2, 'both'],
    ['Sublime Text', 'Code editors', 'A quick, light editor that opens huge files in a blink.', 'code editor fast lightweight text programming', 'win mac linux', 'paid', 'https://sublimetext.com', 2, 'solo'],
    ['Git', 'Developer tools', 'Keeps the history of your code so you can go back and work in branches.', 'version-control programming collaboration open-source command-line history', 'win mac linux', 'oss', 'https://git-scm.com', 2, 'both'],
    ['GitHub', 'Developer tools', 'Home for code projects with reviews, issues and automated checks.', 'git hosting code collaboration open-source ci issues reviews', 'web ios android', 'freemium', 'https://github.com', 2, 'both'],
    ['GitLab', 'Developer tools', 'Code hosting plus automation, which you can also run on your own server.', 'git hosting ci devops self-host teams pipelines', 'web', 'freemium', 'https://gitlab.com', 3, 'team'],
    ['Docker', 'Developer tools', 'Packs an app and everything it needs so it runs the same everywhere.', 'containers devops deployment servers development environment', 'win mac linux', 'freemium', 'https://docker.com', 3, 'both'],
    ['Postman', 'Developer tools', 'Try out and document web APIs without writing code first.', 'api testing http rest development debugging teams', 'web win mac linux', 'freemium', 'https://postman.com', 2, 'both'],
    ['Insomnia', 'Developer tools', 'A clean tool for sending requests to web APIs.', 'api testing http rest graphql development open-source', 'win mac linux', 'freemium', 'https://insomnia.rest', 2, 'both'],
    ['Warp', 'Developer tools', 'A modern terminal with blocks, suggestions and a shared history.', 'terminal command-line shell developers productivity', 'mac linux win', 'freemium', 'https://warp.dev', 2, 'both'],
    ['Cloudflare Pages', 'Developer tools', 'Put a website online straight from your code with free hosting.', 'hosting deploy website static free frontend', 'web', 'freemium', 'https://pages.cloudflare.com', 2, 'both'],
    ['Vercel', 'Developer tools', 'Publish web apps in one step, with previews for every change.', 'hosting deploy frontend nextjs website previews serverless', 'web', 'freemium', 'https://vercel.com', 2, 'both'],
    // ---- data
    ['SQLite', 'Data and databases', 'A whole database inside one file, with nothing to install or run.', 'database sql embedded small apps open-source offline', 'win mac linux', 'oss', 'https://sqlite.org', 2, 'solo'],
    ['PostgreSQL', 'Data and databases', 'A trusted, powerful database for serious applications.', 'database sql servers backend open-source reliable', 'win mac linux', 'oss', 'https://postgresql.org', 3, 'team'],
    ['DBeaver', 'Data and databases', 'Look at and edit almost any database through one friendly window.', 'database sql client browse tables free open-source', 'win mac linux', 'oss', 'https://dbeaver.io', 2, 'both'],
    ['Airtable', 'Data and databases', 'A spreadsheet that works like a database, with forms and views.', 'spreadsheet database forms tracking no-code teams', 'web ios android', 'freemium', 'https://airtable.com', 1, 'both'],
    ['Metabase', 'Data and databases', 'Ask questions about your data and turn the answers into charts.', 'analytics dashboards charts sql business-intelligence open-source self-host', 'web', 'oss', 'https://metabase.com', 2, 'team'],
    ['Jupyter', 'Data and databases', 'Notebooks that mix code, charts and writing, loved for data work.', 'python data-science analysis notebooks research students charts', 'web win mac linux', 'oss', 'https://jupyter.org', 2, 'both'],
    ['Google Sheets', 'Data and databases', 'Spreadsheets in the browser that others can edit with you.', 'spreadsheet formulas collaboration free tables budgeting', 'web ios android', 'free', 'https://sheets.google.com', 1, 'both'],
    // ---- talk
    ['Discord', 'Chat and calls', 'Servers with text, voice and video rooms for communities and friends.', 'chat voice video community gaming friends groups bots', 'web win mac linux ios android', 'freemium', 'https://discord.com', 1, 'both'],
    ['Slack', 'Chat and calls', 'Workplace chat sorted into channels, with many connected tools.', 'chat teams work channels integrations messaging', 'web win mac linux ios android', 'freemium', 'https://slack.com', 1, 'team'],
    ['Signal', 'Chat and calls', 'Private messaging that keeps your words between you and the other person.', 'messaging privacy encryption calls secure open-source friends', 'win mac linux ios android', 'oss', 'https://signal.org', 1, 'solo'],
    ['Element', 'Chat and calls', 'Encrypted chat on an open network that you can host yourself.', 'chat privacy encryption matrix self-host open-source communities', 'web win mac linux ios android', 'oss', 'https://element.io', 2, 'both'],
    ['Zoom', 'Chat and calls', 'Video meetings that work well even with big groups.', 'video meetings calls webinars teams remote', 'web win mac linux ios android', 'freemium', 'https://zoom.us', 1, 'both'],
    ['Jitsi Meet', 'Chat and calls', 'Free video calls with no account, even on your own server.', 'video meetings calls free open-source self-host privacy', 'web ios android', 'oss', 'https://meet.jit.si', 1, 'both'],
    ['Thunderbird', 'Chat and calls', 'A free mail program with calendars and many accounts in one place.', 'email calendar contacts open-source free offline', 'win mac linux', 'oss', 'https://thunderbird.net', 1, 'solo'],
    ['Proton Mail', 'Chat and calls', 'Email that is encrypted so that not even the company can read it.', 'email privacy encryption secure swiss calendar', 'web win mac linux ios android', 'freemium', 'https://proton.me/mail', 1, 'solo'],
    // ---- safety
    ['Bitwarden', 'Security and privacy', 'Stores all your passwords safely and fills them in for you.', 'passwords security manager autofill open-source privacy sharing', 'web win mac linux ios android', 'freemium', 'https://bitwarden.com', 1, 'both'],
    ['KeePassXC', 'Security and privacy', 'A password vault that keeps everything in a file on your computer.', 'passwords security offline open-source privacy vault', 'win mac linux', 'oss', 'https://keepassxc.org', 2, 'solo'],
    ['Cryptomator', 'Security and privacy', 'Locks the files you keep in cloud storage so only you can open them.', 'encryption cloud files privacy security open-source vault', 'win mac linux ios android', 'oss', 'https://cryptomator.org', 2, 'solo'],
    ['Tailscale', 'Security and privacy', 'Joins your devices into one private network without any fuss.', 'vpn network remote-access devices secure homelab', 'win mac linux ios android', 'freemium', 'https://tailscale.com', 2, 'both'],
    ['WireGuard', 'Security and privacy', 'A fast and simple private tunnel between devices.', 'vpn network privacy secure open-source', 'win mac linux ios android', 'oss', 'https://wireguard.com', 3, 'both'],
    ['uBlock Origin', 'Security and privacy', 'Blocks ads and trackers in your browser without slowing it down.', 'adblock privacy browser extension tracking free open-source', 'web', 'oss', 'https://ublockorigin.com', 1, 'solo'],
    // ---- browsers and sync
    ['Firefox', 'Browsers and sync', 'A browser that puts privacy first and is made by a non-profit.', 'browser privacy web extensions open-source containers free', 'win mac linux ios android', 'oss', 'https://firefox.com', 1, 'solo'],
    ['Brave', 'Browsers and sync', 'A fast browser that blocks ads and trackers right away.', 'browser privacy adblock web speed chromium free', 'win mac linux ios android', 'oss', 'https://brave.com', 1, 'solo'],
    ['Vivaldi', 'Browsers and sync', 'A browser you can bend to your liking, with tab stacks and side panels.', 'browser customization tabs productivity chromium power-users', 'win mac linux ios android', 'free', 'https://vivaldi.com', 1, 'solo'],
    ['Syncthing', 'Browsers and sync', 'Keeps folders the same on all your devices without any cloud company.', 'sync files backup privacy open-source devices peer-to-peer', 'win mac linux android', 'oss', 'https://syncthing.net', 2, 'solo'],
    ['Nextcloud', 'Browsers and sync', 'Your own cloud for files, calendars, contacts and documents.', 'cloud storage files calendar self-host open-source privacy teams', 'web win mac linux ios android', 'oss', 'https://nextcloud.com', 3, 'both'],
    ['Dropbox', 'Browsers and sync', 'Put a file in a folder and it shows up on all your devices.', 'cloud storage files sync sharing backup simple', 'web win mac linux ios android', 'freemium', 'https://dropbox.com', 1, 'both'],
    ['Restic', 'Browsers and sync', 'Makes careful, encrypted backups of your computer.', 'backup encryption command-line open-source security', 'win mac linux', 'oss', 'https://restic.net', 3, 'solo'],
    // ---- automation and ai
    ['Zapier', 'Automation and AI', 'Connect apps so that when one thing happens, another follows.', 'automation integrations workflows no-code apps', 'web', 'freemium', 'https://zapier.com', 1, 'both'],
    ['n8n', 'Automation and AI', 'Draw your own automations on a canvas, and host them yourself if you like.', 'automation workflows no-code self-host open-source integrations', 'web', 'freemium', 'https://n8n.io', 2, 'both'],
    ['Raycast', 'Automation and AI', 'A launcher for your Mac that runs commands, snippets and small tools.', 'launcher productivity shortcuts clipboard snippets mac automation', 'mac', 'freemium', 'https://raycast.com', 1, 'solo'],
    ['AutoHotkey', 'Automation and AI', 'Script keys and clicks on Windows to automate boring chores.', 'automation scripting windows shortcuts hotkeys macros', 'win', 'oss', 'https://autohotkey.com', 3, 'solo'],
    ['Home Assistant', 'Automation and AI', 'Runs your smart home locally and joins devices from many makers.', 'smart-home automation iot self-host open-source privacy', 'web android ios', 'oss', 'https://home-assistant.io', 3, 'both'],
    ['Claude', 'Automation and AI', 'An AI assistant for writing, coding, reading long documents and thinking things through.', 'ai assistant chat writing coding analysis research summarize', 'web ios android mac win', 'freemium', 'https://claude.ai', 1, 'both'],
    ['Ollama', 'Automation and AI', 'Run language models on your own computer, with nothing sent away.', 'ai local models privacy offline open-source llm developers', 'win mac linux', 'oss', 'https://ollama.com', 2, 'solo'],
    ['LM Studio', 'Automation and AI', 'A friendly window for downloading and chatting with local AI models.', 'ai local models offline privacy chat beginners', 'win mac linux', 'free', 'https://lmstudio.ai', 1, 'solo'],
    // ---- learning, money, games
    ['Anki', 'Learning', 'Flashcards that show you things just before you would forget them.', 'learning memorize flashcards study students languages spaced-repetition open-source', 'win mac linux ios android', 'oss', 'https://apps.ankiweb.net', 2, 'solo'],
    ['Duolingo', 'Learning', 'Learn a language in tiny, playful lessons every day.', 'language learning lessons beginners gamified mobile', 'web ios android', 'freemium', 'https://duolingo.com', 1, 'solo'],
    ['Khan Academy', 'Learning', 'Free lessons and practice in maths, science and much more.', 'learning school students maths science free courses', 'web ios android', 'free', 'https://khanacademy.org', 1, 'solo'],
    ['Scratch', 'Learning', 'Learn to program by snapping colorful blocks together.', 'programming kids beginners blocks games learning education free', 'web', 'free', 'https://scratch.mit.edu', 1, 'solo'],
    ['Godot', 'Games', 'A free engine for making 2D and 3D games.', 'game-engine gamedev 2d 3d open-source indie free', 'win mac linux', 'oss', 'https://godotengine.org', 2, 'both'],
    ['Unity', 'Games', 'A big engine for games and interactive 3D on many platforms.', 'game-engine gamedev 3d mobile vr indie c-sharp', 'win mac linux', 'freemium', 'https://unity.com', 3, 'both'],
    ['Tiled', 'Games', 'A map editor for building the levels of 2D games.', 'gamedev maps levels 2d tilemap free open-source', 'win mac linux', 'oss', 'https://mapeditor.org', 2, 'solo'],
    ['Actual Budget', 'Money and business', 'A private budgeting app that you can keep on your own computer.', 'budget money finance personal envelope privacy open-source self-host', 'web win mac linux', 'oss', 'https://actualbudget.org', 1, 'solo'],
    ['GnuCash', 'Money and business', 'Proper double entry accounting for home or a small business.', 'accounting finance invoices bookkeeping open-source free', 'win mac linux', 'oss', 'https://gnucash.org', 3, 'solo'],
    ['Wave', 'Money and business', 'Free invoices and accounting for freelancers and tiny companies.', 'invoices accounting freelancers small-business payments free', 'web', 'freemium', 'https://waveapps.com', 1, 'solo'],
    ['Calendly', 'Money and business', 'Let people book time with you without all the back and forth.', 'scheduling meetings calendar booking freelancers clients', 'web ios android', 'freemium', 'https://calendly.com', 1, 'both'],
    ['Plausible', 'Money and business', 'Simple website statistics that respect your visitors.', 'analytics website privacy statistics open-source self-host marketing', 'web', 'oss', 'https://plausible.io', 1, 'both']
  ];
  var all = ['web', 'win', 'mac', 'linux', 'ios', 'android'];
  window.PRODLY_DATA = rows.map(function (r, i) {
    return { id: i, name: r[0], cat: r[1], desc: r[2], tags: r[3].split(' '), plat: r[4].split(' '), price: r[5], url: r[6], level: r[7], who: r[8] };
  });
  window.PRODLY_PLATS = all;
  void P;
})();
