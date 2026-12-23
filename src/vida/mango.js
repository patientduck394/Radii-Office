/* Vida and MangoTube: send a finished video straight to MangoTube, pick a video from your Storage Hub inside MangoTube, or edit a MangoTube video here.
   It works with two windows talking through postMessage, and only with the real Mango address (and localhost while testing). Uncopyright, my own code. */
(function () {
  'use strict';
  const V = window.Vida, A = window.VidaApp, $ = (id) => document.getElementById(id);
  const local = /^(localhost|127\.0\.0\.1)$/.test(location.hostname);
  const okOrigin = (o) => o === 'https://mango.radii-office.com' || (local && /^http:\/\/(localhost|127\.0\.0\.1):\d+$/.test(o));
  const MANGO = local && localStorage.getItem('vida_mango_origin') ? localStorage.getItem('vida_mango_origin') : 'https://mango.radii-office.com';
  const q = new URLSearchParams(location.search), mode = q.get('mango'), from = q.get('from');
  const M = { linked: false, origin: null };
  // opened by MangoTube? then answers go back to that window, and only if it really is Mango
  if (mode && window.opener && from && okOrigin(from)) { M.linked = true; M.origin = from; }
  window.VidaMango = M;

  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const pack = (d) => ({ type: 'vida-video', file: new File([d.blob], (d.name || 'My video').replace(/[^\w .-]+/g, '') + '.' + d.ext, { type: d.blob.type }), name: d.name, duration: d.duration, w: d.w, h: d.h, thumb: d.thumb });

  // Mango picked a Hub video: render it here, inside Mango's hidden frame, and hand the finished file back
  if (mode === 'render' && window.parent !== window && from && okOrigin(from)) {
    const tell = (d) => window.parent.postMessage(d, from);
    window.addEventListener('load', async () => {
      try {
        const H = window.VidaHub, id = q.get('id'); if (!H) throw new Error('no hub');
        H.id = null; H.quiet = true;
        H.keepCurrent = async () => {};
        if (!(await H.open(id))) throw new Error('missing');
        H.id = null;   // nothing is written back to the Hub
        if (!(V.endTime() > 0)) throw new Error('empty');
        await new Promise((r) => setTimeout(r, 1200));   // let the pictures and clips load
        const card = document.createElement('div');
        card.innerHTML = '<div id="exbar"><i></i></div><p id="exmsg"></p><button id="exg"></button><button id="exm"></button><button id="exf"></button>';
        M.deliver = (d) => tell(pack(d));   // (M.deliver below is the two-window way; here the answer goes to the frame's parent)
        const tick = setInterval(() => tell({ type: 'vida-progress', p: parseFloat(card.querySelector('i').style.width) || 0 }), 400);
        await A.runExport(8e6, card, true);
        clearInterval(tick);
      } catch (e) { tell({ type: 'vida-failed', why: String(e && e.message || e) }); }
    });
    return;
  }
  // Vida Lite: the same Vida, inside Mango, for remixing a video. Fewer buttons, plus a Music tab with songs from MangoTunes
  if (mode === 'lite' && window.parent !== window && from && okOrigin(from)) {
    const tell = (d) => window.parent.postMessage(d, from);
    let songs = [], wanted = null, loaded = false, untouched = null, fresh = false;   // fresh = a brand new video made from nothing
    // a remix has to change something. This is what the video looks and sounds like (names, ids and leftovers from just looking around do not count)
    const shape = () => {
      const P = V.proj, used = [...new Set(P.clips.map((c) => c.track))].sort((a, b) => a - b), cam = P.camera;
      const tidy = (k, v) => (k[0] === '_' || k === 'id' || k === 'name' || k === 'film' || (k === 'crop' && v && !v.l && !v.t && !v.r && !v.b) || (k === 'kf' && v && !Object.keys(v).length) ? undefined : k === 'crop' && !v ? undefined : v);
      return JSON.stringify([P.w, P.h, P.bg, !!(P.watermark && P.watermark.on), cam && cam.on !== false && (Object.keys(cam.kf || {}).length || Object.keys(cam.p || {}).length || (cam.layers || []).length) ? [cam.kf, cam.p, cam.layers] : 0,
        P.clips.map((c) => { const t = P.tracks[c.track] || {}; return JSON.stringify(Object.assign({}, c, { track: used.indexOf(c.track), off: !!t.hidden, quiet: !!t.muted }), tidy); }).sort()]);
    };
    const same = () => fresh ? !V.proj.clips.length : untouched !== null && shape() === untouched, nudge = () => A.toast(fresh ? 'Add something first! Import a video or picture, add text or a song.' : 'Change something first! Trim it, add text, an effect or a song.');
    document.addEventListener('click', (e) => { if (e.target.closest && e.target.closest('#export, #exm') && same()) { e.preventDefault(); e.stopImmediatePropagation(); nudge(); } }, true);
    M.lite = true;
    document.documentElement.classList.add('lite');
    const css = document.createElement('style');
    css.textContent = 'html.lite #break,html.lite #hub,html.lite #open,html.lite #save,html.lite #graphbtn,html.lite #autokey,html.lite #kfpick,html.lite #ltabs [data-t=tpl],html.lite [class^=rc-],html.lite [id^=rc-]{display:none!important}.lsong{display:block;width:100%;text-align:left;margin:0 0 6px}.lsong small{display:block;opacity:.7}';
    document.head.appendChild(css);
    document.querySelector('#ltabs [data-t=music]').hidden = false;
    const brand = document.querySelector('.brand b'); if (brand) brand.insertAdjacentHTML('beforeend', ' <small>Lite</small>');
    const upd = q.get('update') === '1';   // Edit in Vida from a video of yours: the result replaces that video
    $('export').lastChild.textContent = upd ? 'Update my video' : 'Make my remix';
    const close = document.createElement('button'); close.className = 'btn'; close.id = 'lclose'; close.textContent = 'Close'; close.onclick = () => tell({ type: 'vida-close' });
    $('export').after(close);
    M.musicPanel = (body) => {
      const note = document.createElement('p'); note.className = 'note'; note.textContent = songs.length ? 'CC0 songs from MangoTunes. Click one to add it at the playhead. Your own sound files go in Media.' : 'No songs on MangoTunes yet. Add your own sound file in Media.';
      body.appendChild(note);
      songs.forEach((x) => { const b = document.createElement('button'); b.className = 'btn lsong'; b.innerHTML = esc(x.title) + '<small>' + esc(x.artist) + '</small>'; b.onclick = () => { wanted = x.id; A.toast('Getting the song...'); tell({ type: 'vida-song', id: x.id }); }; body.appendChild(b); });
    };
    M.dressExport = (card) => { card.querySelector('h2').textContent = fresh ? 'Make my video' : upd ? 'Update my video' : 'Make my remix'; card.querySelector('#exg').hidden = true; card.querySelector('#exf').hidden = true; const go = card.querySelector('#exm'); go.textContent = fresh ? 'Make my video' : upd ? 'Update my video' : 'Make my remix'; go.classList.add('pri'); };
    M.deliver = async (d) => {
      if (same()) return nudge();
      let project = null; try { project = await V.toPack(); if (project.size > 140 * 1048576) project = null; } catch (x) { project = null; }   // what the video is made of, so it can be edited again later
      tell(Object.assign(pack(d), { type: 'vida-remix', project: project }));
    };
    window.addEventListener('message', async (e) => {
      if (e.origin !== from || e.source !== window.parent || !e.data) return;
      const d = e.data;
      try {
        if (d.type === 'mango-project' && d.file instanceof Blob && !loaded) {   // a video made here before: open the clips, text, effects and music it was made of
          loaded = true; songs = Array.isArray(d.songs) ? d.songs : [];
          const o = await V.fromPack(d.file); if (window.RadiiFonts && o.fonts) RadiiFonts.adopt(o.fonts);
          A.loadProject(o.project, o.assets); V.proj.name = String(d.name || o.project.name || 'My video').slice(0, 60); $('title').value = V.proj.name; V.onChange(); untouched = shape();
          tell({ type: 'vida-loaded' });
        } else if (d.type === 'mango-new' && !loaded) {
          loaded = true; fresh = true; songs = Array.isArray(d.songs) ? d.songs : [];
          V.proj.name = 'My new video'; $('title').value = V.proj.name; if (d.tall) { V.proj.w = 720; V.proj.h = 1280; } V.onChange();
          $('export').lastChild.textContent = 'Make my video'; tell({ type: 'vida-loaded' });
        } else if (d.type === 'mango-video' && d.file instanceof Blob && !loaded) {
          loaded = true; songs = Array.isArray(d.songs) ? d.songs : [];
          const a = await A.importFile(d.file); if (!a) throw new Error('bad file');
          if (a.w && a.h) { const k = Math.min(1, 1280 / Math.max(a.w, a.h)); V.proj.w = Math.round(a.w * k / 2) * 2; V.proj.h = Math.round(a.h * k / 2) * 2; }
          V.proj.name = String(d.name || 'My remix').slice(0, 60); $('title').value = V.proj.name;
          A.addAssetClip(a); A.seek(0); V.onChange(); untouched = shape();
          tell({ type: 'vida-loaded' });
        } else if (d.type === 'mango-song' && d.file instanceof Blob && d.id === wanted) {
          wanted = null; const a = await A.importFile(d.file); if (a) { A.addAssetClip(a); A.toast('The song is on the timeline!'); }
        }
      } catch (x) { A.toast('That could not be opened'); }
    });
    const hello = () => tell({ type: 'vida-ready', mode: 'lite' });
    if (document.readyState === 'complete') setTimeout(hello, 300); else window.addEventListener('load', () => setTimeout(hello, 300));
    return;
  }

  // the export is done: hand the video to MangoTube
  M.deliver = M.deliver || async function (d) {
    if (M.linked && window.opener && !window.opener.closed) {
      let project = null; if (M.fromProject) { try { project = await V.toPack(); if (project.size > 140 * 1048576) project = null; } catch (x) { project = null; } }
      window.opener.postMessage(Object.assign(pack(d), { project: project }), M.origin);
      A.toast('Sent to MangoTube!');
      const c = A.modal('<h2>Sent to MangoTube!</h2><p class="note">Your video is waiting on the MangoTube upload page. Give it a title there and press Publish. You can close this window or keep editing.</p><div class="row"><button class="btn" id="mgk">Keep editing</button><button class="btn pri" id="mgc">Close Vida</button></div>');
      c.querySelector('#mgk').onclick = () => A.closeModal(); c.querySelector('#mgc').onclick = () => window.close();
      try { window.opener.focus(); } catch (e) { /* the browser decides */ }
      return;
    }
    // Vida on its own: a click opens MangoTube, which says when it is ready
    const mb = (d.blob.size / 1048576).toFixed(1);
    const c = A.modal('<h2>Ready for MangoTube</h2><p class="note">Your video "' + esc(d.name) + '" is ready (' + esc(d.ext.toUpperCase()) + ', ' + mb + ' MB). MangoTube opens in a new window and the video goes there by itself. You need to be signed in to Mango (it is in private beta).</p><p class="note" id="mgs"></p><div class="row"><button class="btn" id="mgx">Not now</button><button class="btn" id="mgd">Save it as a file instead</button><button class="btn pri" id="mgo">Open MangoTube and send</button></div>');
    c.querySelector('#mgx').onclick = () => A.closeModal();
    c.querySelector('#mgd').onclick = () => { const a = document.createElement('a'); a.href = URL.createObjectURL(d.blob); a.download = (d.name || 'video').replace(/[^\w .-]+/g, '') + '.' + d.ext; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 1500); };
    c.querySelector('#mgo').onclick = () => {
      const st = c.querySelector('#mgs'), w = window.open(MANGO + '/tube/upload?from=vida', 'mango-upload');
      if (!w) { st.textContent = 'The browser blocked the new window. Allow pop-ups for Vida and press the button again.'; return; }
      st.textContent = 'Waiting for MangoTube to open...';
      const on = (e) => { if (e.origin !== new URL(MANGO).origin || e.source !== w || !e.data || e.data.type !== 'mango-ready') return; window.removeEventListener('message', on); clearTimeout(t); w.postMessage(pack(d), e.origin); st.textContent = 'Sent! Finish on the MangoTube window.'; };
      const t = setTimeout(() => { window.removeEventListener('message', on); st.textContent = 'MangoTube did not answer. If it asked you to sign in, sign in and press the button again.'; }, 45000);
      window.addEventListener('message', on);
    };
  };

  // MangoTube asks to edit one of its videos: it arrives as a clip on the timeline
  window.addEventListener('message', async (e) => {
    if (!M.linked || e.origin !== M.origin || e.source !== window.opener || !e.data) return;
    if (e.data.type === 'mango-project' && e.data.file instanceof Blob) {
      try { const o = await V.fromPack(e.data.file); if (window.RadiiFonts && o.fonts) RadiiFonts.adopt(o.fonts); A.loadProject(o.project, o.assets); M.fromProject = true; A.toast('Your video is open with everything it was made of!'); }
      catch (x) { A.toast('That project could not be opened'); }
    } else if (e.data.type === 'mango-video' && e.data.file instanceof Blob) {
      try {
        const f = e.data.file instanceof File ? e.data.file : new File([e.data.file], (e.data.name || 'MangoTube video') + '.webm', { type: e.data.file.type });
        const a = await A.importFile(f);
        if (a) { A.addAssetClip(a); A.toast('Your MangoTube video is on the timeline!'); }
      } catch (x) { A.toast('That video could not be opened'); }
    }
  });
  if (M.linked) {
    if (window.VidaBg) VidaBg.paused = true;   // the dot background is hidden in the Mango look
    // tell MangoTube we are ready (it replies with the video if you chose "Edit in Vida")
    const hello = () => { try { window.opener.postMessage({ type: 'vida-ready', mode: mode }, M.origin); } catch (e) { /* no opener */ } };
    window.addEventListener('load', () => setTimeout(hello, 400)); if (document.readyState === 'complete') setTimeout(hello, 400);
    // a small note at the top so it is clear this window sends to MangoTube
    const bar = document.createElement('div'); bar.className = 'mgbar';
    bar.innerHTML = '<b>MangoTube</b><span>' + (mode === 'pick' ? 'Pick a video from your Hub, then press Export and send to MangoTube.' : mode === 'edit' ? 'Edit your video, then press Export and send to MangoTube.' : 'Make your video, then press Export and send to MangoTube.') + '</span>' + (mode === 'pick' ? '<button class="btn" id="mgh">Open my Hub</button>' : '') + '<button class="btn" id="mgq" title="Back to MangoTube">Back to MangoTube</button>';
    document.body.appendChild(bar);
    bar.querySelector('#mgq').onclick = () => { try { window.opener.focus(); } catch (e) { /* the browser decides */ } };
    const bh = bar.querySelector('#mgh'); if (bh) bh.onclick = () => { if (window.VidaHub) VidaHub.show(); };
    if (mode === 'pick') setTimeout(() => { if (window.VidaHub) VidaHub.show(); }, 700);
  }
  // in pick mode, opening a video from the Hub goes on to the export window
  document.addEventListener('click', (e) => {
    if (!(M.linked && mode === 'pick')) return;
    const b = e.target.closest && e.target.closest('#hubwin .hubw-th'); if (!b) return;
    setTimeout(() => { if (!$('hubwin')) { const x = $('export'); if (x) x.click(); } }, 900);
  }, true);
})();
