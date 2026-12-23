/* Onehub notifications: one list for everything. Sources: Phosphor (unread messages), Hexa (events today), Taskra (tasks due), Clock (timers and alarms) and Onehub itself (syncing). */
(function () {
  'use strict';
  const OH = window.OH, st = OH.state;
  OH.notify = (n) => {
    const kind = n.app === 'sync' ? 'sync' : n.app === 'phosphor' ? 'phosphor' : n.app === 'hexa' ? 'calendar' : n.app === 'taskra' ? 'tasks' : n.app === 'clock' ? 'clock' : 'system';
    if (st.notify[kind] === false) return null;
    if (n.key && st.notifs.some((x) => x.key === n.key)) return null;
    const item = { id: OH.uid(), app: n.app, title: n.title, body: n.body || '', t: Date.now(), read: false, key: n.key || '', open: n.open || n.app };
    st.notifs.unshift(item); st.notifs = st.notifs.slice(0, 120); OH.save(); OH.emit('notify', item);
    if (!st.dnd && 'Notification' in window && Notification.permission === 'granted' && document.hidden) { try { new Notification(n.title, { body: n.body || '', tag: item.id }); } catch (e) { /* not allowed */ } }
    return item;
  };
  OH.unreadCount = () => st.notifs.filter((n) => !n.read).length;
  OH.markRead = () => { st.notifs.forEach((n) => { n.read = true; }); OH.save(); OH.emit('notify', null); };
  OH.clearNotifs = () => { st.notifs = []; OH.save(); OH.emit('notify', null); };

  // ---------- badges on icons: how many things wait in each app ----------
  OH.badges = {};
  const day = () => { const d = new Date(); return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); };
  const parse = (k) => { try { return JSON.parse(OH.mirror[k] || 'null'); } catch (e) { return null; } };
  OH.todayEvents = () => { const s = parse('hexa-calendar-v1'), d = day(); return ((s && s.events) || []).filter((e) => e.date === d).sort((a, b) => String(a.time || '99').localeCompare(String(b.time || '99'))); };
  OH.dueTasks = () => { const s = parse('tasks-app-v1'), d = day(); return ((s && s.tasks) || []).filter((t) => !t.done && t.due && t.due <= d); };
  function watch() {
    const d = day(), ev = OH.todayEvents(), tasks = OH.dueTasks(), now = new Date(), mins = now.getHours() * 60 + now.getMinutes();
    OH.badges.hexa = ev.length; OH.badges.taskra = tasks.length;
    if (ev.length) OH.notify({ app: 'hexa', title: ev.length + ' event' + (ev.length === 1 ? '' : 's') + ' today', body: ev.slice(0, 3).map((e) => (e.time ? e.time + ' ' : '') + e.title).join(', '), key: 'hexa:day:' + d });
    ev.forEach((e) => { const m = /^(\d{1,2}):(\d{2})/.exec(e.time || ''); if (!m) return; const at = +m[1] * 60 + +m[2]; if (at - mins <= 15 && at - mins >= -1) OH.notify({ app: 'hexa', title: e.title + ' starts soon', body: 'Today at ' + e.time, key: 'hexa:soon:' + e.id + ':' + d }); });
    if (tasks.length) { const over = tasks.filter((t) => t.due < d).length; OH.notify({ app: 'taskra', title: tasks.length + ' task' + (tasks.length === 1 ? '' : 's') + ' to do', body: (over ? over + ' overdue. ' : '') + tasks.slice(0, 3).map((t) => t.title).join(', '), key: 'tasks:day:' + d }); }
    // alarms and timers set in Clock
    st.alarms.forEach((a) => { if (!a.on) return; const m = /^(\d{1,2}):(\d{2})$/.exec(a.time || ''); if (!m) return; if (+m[1] * 60 + +m[2] === mins && (a.days == null || !a.days.length || a.days.includes(now.getDay()))) OH.notify({ app: 'clock', title: a.label || 'Alarm', body: a.time, key: 'alarm:' + a.id + ':' + d + ':' + a.time }); });
    OH.emit('badges');
  }
  OH.watchStart = () => { watch(); setInterval(watch, 30000); OH.on('saves', watch); };
})();
