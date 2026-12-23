/* Onehub catalog: every app Onehub can show on its home screen (the Radii Office apps, Phosphor and the other Radii sites, plus the mini apps made inside Onehub).
   url is where the app lives (a path on radii-office.com, or a full address); mode 'frame' opens it inside Onehub, 'tab' opens a new tab (for sites that do not allow being framed yet). */
(function () {
  'use strict';
  const R = (id, name, path, group, desc, o) => Object.assign({ id, name, url: path, group, desc, kind: 'radii', mode: 'frame', icon: 'icons/' + id + '.svg' }, o || {});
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
    R('waterflow', 'Waterflow', '/waterflow/', 'Make', 'A glassy notebook with live formatting', { docs: true, plain: true }),
    R('delta', 'Delta', '/delta/', 'Learn', 'Graphing, LaTeX and a calculator'),
    R('cabinet', 'Cabinet', '/cabinet/', 'Make', 'A simple drive for your files', { docs: true }),
    R('peeker', 'Peeker', '/peeker/', 'Make', 'PDF editor: mark up, sign and fill forms', { docs: true }),
    R('formly', 'Formly', '/formly/', 'Make', 'Forms for everyone', { docs: true, plain: true }),
    R('opendb', 'OpenDB', '/opendb/', 'Learn', 'A free database of articles and media that anyone can reuse'),
    R('antimony', 'Antimony', '/antimony/', 'Social', 'Message boards for any topic', { docs: true, plain: true }),
    R('trigger', 'Trigger', '/trigger/', 'Plan', 'Automation rules between your apps'),
    R('phosphor', 'Phosphor', 'https://phosphor.radii-office.com/', 'Social', 'Team chat with servers, voice and themes', { special: 'phosphor' }),
    R('hyperplay', 'Hyperplay', 'https://hyperplay.radii-office.com/', 'Create', 'Make and play 2D and 3D games', { plain: true }),
    R('beta', 'Beta', 'https://beta.radii-office.com/', 'Social', 'A friendly microblog', { mode: 'tab', icon: 'icons/beta.png', plain: true }),
    R('mintcode', 'Mintcode', 'https://mintcode.radii-office.com/', 'Make', 'Host code with Mint', { mode: 'tab', icon: 'icons/mintcode.png', plain: true }),
    R('overshare', 'Overshare', 'https://overshare.radii-office.com/', 'Social', 'Share and edit documents together', { mode: 'tab' })
  ];
  // mini apps built into Onehub (they work offline and keep what you make in Onehub)
  window.OH_NATIVE = [
    { id: 'files', name: 'Files', group: 'Onehub', desc: 'Every document from every Radii app, in one place', kind: 'native', core: true, vi: 'folder', polka: 'chlorine' },
    { id: 'store', name: 'App Store', group: 'Onehub', desc: 'Get apps for your Onehub', kind: 'native', core: true, vi: 'store', polka: 'tangerine' },
    { id: 'settings', name: 'Settings', group: 'Onehub', desc: 'Sync, Phosphor, looks and notifications', kind: 'native', core: true, vi: 'settings', polka: 'sky' },
    { id: 'notes', name: 'Notes', group: 'Mini apps', desc: 'Quick notes that stay in Onehub', kind: 'native', vi: 'notebook', polka: 'amber' },
    { id: 'calc', name: 'Calculator', group: 'Mini apps', desc: 'A calculator for quick sums', kind: 'native', vi: 'calculator', polka: 'sky' },
    { id: 'clock', name: 'Clock', group: 'Mini apps', desc: 'World time, stopwatch, timer and alarms', kind: 'native', vi: 'clock', polka: 'chlorine' },
    { id: 'paint', name: 'Sketch', group: 'Mini apps', desc: 'Doodle with your finger or mouse', kind: 'native', vi: 'brush', polka: 'peach' }
  ];
})();
