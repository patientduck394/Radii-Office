/* Onehub catalog: every app Onehub can show on its home screen (the Radii Office apps, Phosphor and the other Radii sites, plus the mini apps made inside Onehub).
   url is where the app lives (a path on radii-office.com, or a full address); mode 'frame' opens it inside Onehub, 'tab' opens a new tab (for sites that do not allow being framed yet). */
(function () {
  'use strict';
  const R = (id, name, path, group, desc, o) => Object.assign({ id, name, url: path, group, desc, kind: 'radii', mode: 'frame', icon: 'icons/' + id + '.png' }, o || {});
  window.OH_CATALOG = [
    R('writeout', 'Writeout', '/writeout/', 'Make', 'Rich-text documents with real pages', { docs: true }),
    R('bitbook', 'Bitbook', '/bitbook/', 'Make', 'Notebooks and notes', { docs: true }),
    R('amber', 'Amber', '/amber/', 'Make', 'Slide decks and presentations', { docs: true }),
    R('imbuer', 'Imbuer', '/imbuer/', 'Make', 'Spreadsheets with formulas and charts', { docs: true }),
    R('mainkey', 'Mainkey', '/mainkey/', 'Make', 'Relational database and record manager', { docs: true }),
    R('inkpath', 'Inkpath', '/inkpath/', 'Create', 'Vector graphics editor', { docs: true }),
    R('pally', 'Pally', '/pally/', 'Create', 'Design studio: posters, posts and slides'),
    R('vida', 'Vida', '/vida/', 'Create', 'Video editor and motion design'),
    R('audy', 'Audy', '/audy/', 'Create', 'Music studio with every Suave instrument'),
    R('zonerider', 'Zonerider', '/zonerider/', 'Create', '3D modeling, animation and rendering', { docs: true }),
    R('omicron', 'Omicron', '/omicron/', 'Make', 'Visual web page builder', { docs: true }),
    R('hexa', 'Hexa', '/hexa/', 'Plan', 'Calendar with events and .ICS files', { docs: true }),
    R('taskra', 'Taskra', '/taskra/', 'Plan', 'To-do lists with priorities', { docs: true }),
    R('yuzu', 'Yuzu', '/yuzu/', 'Plan', 'Email with Keydown in every message', { docs: true }),
    R('waterflow', 'Waterflow', '/waterflow/', 'Make', 'A glassy notebook with live formatting', { docs: true }),
    R('delta', 'Delta', '/delta/', 'Learn', 'Graphing, LaTeX and a calculator'),
    R('cabinet', 'Cabinet', '/cabinet/', 'Make', 'A simple drive for your files', { docs: true }),
    R('peeker', 'Peeker', '/peeker/', 'Make', 'PDF editor: mark up, sign and fill forms', { docs: true }),
    R('formly', 'Formly', '/formly/', 'Make', 'Forms for everyone', { docs: true, hue: ['#a78bfa', '#6d28d9'], glyph: 'M6 4h12v16H6zM9 9h6M9 13h6M9 17h3' }),
    R('opendb', 'OpenDB', '/opendb/', 'Learn', 'A free database of articles and media that anyone can reuse'),
    R('antimony', 'Antimony', '/antimony/', 'Social', 'Message boards for any topic', { docs: true, hue: ['#5eead4', '#0f766e'], glyph: 'M4 5h16v10H9l-5 4zM8 9h8M8 12h5' }),
    R('trigger', 'Trigger', '/trigger/', 'Plan', 'Automation rules between your apps'),
    R('phosphor', 'Phosphor', 'https://phosphor.radii-office.com/', 'Social', 'Team chat with servers, voice and themes', { special: 'phosphor' }),
    R('hyperplay', 'Hyperplay', 'https://hyperplay.radii-office.com/', 'Create', 'Make and play 2D and 3D games'),
    R('beta', 'Beta', 'https://beta.radii-office.com/', 'Social', 'A friendly microblog', { mode: 'tab' }),
    R('mintcode', 'Mintcode', 'https://mintcode.radii-office.com/', 'Make', 'Host code with Mint', { mode: 'tab' }),
    R('overshare', 'Overshare', 'https://overshare.radii-office.com/', 'Social', 'Share and edit documents together', { mode: 'tab' })
  ];
  // mini apps built into Onehub (they work offline and keep what you make in Onehub)
  window.OH_NATIVE = [
    { id: 'files', name: 'Files', group: 'Onehub', desc: 'Every document from every Radii app, in one place', kind: 'native', core: true, hue: ['#22d3ee', '#0891b2'], glyph: 'M4 6a2 2 0 0 1 2-2h4l2 2h6a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2z' },
    { id: 'store', name: 'App Store', group: 'Onehub', desc: 'Get apps for your Onehub', kind: 'native', core: true, hue: ['#fb923c', '#ea580c'], glyph: 'M5 8h14l-1 11H6zM9 8a3 3 0 0 1 6 0' },
    { id: 'settings', name: 'Settings', group: 'Onehub', desc: 'Sync, Phosphor, looks and notifications', kind: 'native', core: true, hue: ['#94a3b8', '#475569'], glyph: 'M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2.1 2.1M16.3 16.3l2.1 2.1M18.4 5.6l-2.1 2.1M7.7 16.3l-2.1 2.1' },
    { id: 'notes', name: 'Notes', group: 'Mini apps', desc: 'Quick notes that stay in Onehub', kind: 'native', hue: ['#fde68a', '#f59e0b'], glyph: 'M6 4h9l4 4v12H6zM14 4v5h5M9 13h7M9 16h5' },
    { id: 'calc', name: 'Calculator', group: 'Mini apps', desc: 'A calculator for quick sums', kind: 'native', hue: ['#38bdf8', '#2563eb'], glyph: 'M6 3h12v18H6zM9 7h6M9 12h.01M12 12h.01M15 12h.01M9 16h.01M12 16h.01M15 16h.01' },
    { id: 'clock', name: 'Clock', group: 'Mini apps', desc: 'World time, stopwatch, timer and alarms', kind: 'native', hue: ['#67e8f9', '#0891b2'], glyph: 'M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM12 8v4l3 2' },
    { id: 'paint', name: 'Sketch', group: 'Mini apps', desc: 'Doodle with your finger or mouse', kind: 'native', hue: ['#fb7185', '#e11d48'], glyph: 'M4 20c3-1 4-3 5-5M20 4l-9 9M13 11l3 3-5 5c-1 1-3 1-4 0 0-1 0-3 1-4z' }
  ];
})();
