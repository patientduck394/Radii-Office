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
  // the export is done: hand the video to MangoTube
  M.deliver = M.deliver || function (d) {
    if (M.linked && window.opener && !window.opener.closed) {
      window.opener.postMessage(pack(d), M.origin);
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
    if (e.data.type === 'mango-video' && e.data.file instanceof Blob) {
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
