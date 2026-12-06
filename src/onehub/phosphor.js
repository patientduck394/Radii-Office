/* Onehub + Phosphor: shows your Phosphor account, its themes and its unread messages inside Onehub (Phosphor lets onehub.radii-office.com ask for them with your sign-in cookie). */
(function () {
  'use strict';
  const OH = window.OH, P = OH.phos = { status: 'unknown', me: null, accounts: [], servers: [], themes: [], theme: '', unread: 0, mentions: 0, error: '' };
  async function api(path, opt) {
    const r = await fetch(OH.PHOSPHOR + path, Object.assign({ credentials: 'include' }, opt || {}));
    const j = await r.json().catch(() => ({})); if (!r.ok) { const e = new Error(j.error || 'Phosphor said ' + r.status); e.status = r.status; throw e; } return j;
  }
  P.api = api;
  P.poll = async () => {
    try {
      const b = await api('/api/bootstrap');
      P.me = b.me; P.servers = (b.servers || []).map((s) => ({ id: s.id, name: s.name })); P.settings = b.settings || {};
      let un = 0, me = 0; for (const k in (b.reads || {})) { const r = b.reads[k]; un += r.unread || 0; me += r.mentions || 0; }
      const muted = new Set((b.muted || []).map(String)); void muted;
      const grew = un > P.unread || me > P.mentions; const prevU = P.unread, prevM = P.mentions;
      P.unread = un; P.mentions = me; P.status = 'in';
      try { const l = JSON.parse(P.settings.themes || '[]'); P.themes = Array.isArray(l) ? l.filter((t) => t && Array.isArray(t.c) && t.c.length >= 4) : []; } catch (e) { P.themes = []; } P.theme = P.settings.theme || '';
      OH.badges.phosphor = un;
      if (grew && P.ready) OH.notify({ app: 'phosphor', title: me > prevM ? 'You were mentioned in Phosphor' : 'New messages in Phosphor', body: un + ' unread' + (me ? ', ' + me + ' mention' + (me === 1 ? '' : 's') : ''), key: 'phos:' + un + ':' + me });
      P.ready = true; OH.emit('phosphor'); OH.emit('badges');
    } catch (e) {
      P.status = e.status === 401 ? 'out' : 'blocked'; P.error = e.message; P.ready = true; OH.badges.phosphor = 0; OH.emit('phosphor'); OH.emit('badges');
    }
  };
  P.loadAccounts = async () => { try { const a = await api('/api/accounts'); P.accounts = (a.accounts || []); P.current = a.current; } catch (e) { P.accounts = []; } OH.emit('phosphor'); };
  P.switchTo = async (id) => { await api('/api/accounts/switch', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ id }) }); await P.poll(); await P.loadAccounts(); };
  P.start = () => {
    P.poll(); setInterval(() => { if (!document.hidden) P.poll(); }, 25000);
    // instant: a live connection tells us when something arrives (best effort: needs Phosphor's Onehub update)
    let ws, t; const open = () => { try { ws = new WebSocket('wss://phosphor.radii-office.com/ws'); ws.onmessage = () => { clearTimeout(t); t = setTimeout(P.poll, 600); }; ws.onclose = () => { setTimeout(() => { if (P.status === 'in' && OH.isHub) open(); }, 8000); }; } catch (e) { /* no sockets */ } };
    OH.on('phosphor', () => { if (P.status === 'in' && !ws && OH.isHub) open(); });
  };
})();
