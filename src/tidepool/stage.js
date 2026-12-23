/* Tidepool stage: the canvas, variable and list monitors and the "ask and wait" box, shared by the editor and by exported players. */
(function (global) {
    'use strict';
    const R = global.TidepoolRuntime, U = R.util;
    const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
    function create(host, opts) {
        opts = opts || {};
        host.classList.add('tp-stagebox');
        host.innerHTML = '<canvas class="tp-canvas" tabindex="0" aria-label="Stage"></canvas><div class="tp-mons"></div><form class="tp-ask" hidden><div class="tp-ask-q"></div><div class="tp-ask-row"><input type="text" autocomplete="off"><button type="submit" aria-label="Answer">&#10003;</button></div></form>';
        const canvas = host.querySelector('canvas'), mons = host.querySelector('.tp-mons'), ask = host.querySelector('.tp-ask'), askIn = ask.querySelector('input'), askQ = ask.querySelector('.tp-ask-q');
        let askReq = null, tick = 0;
        const rt = new R(canvas, {
            onError: opts.onError, say: opts.say,
            onAsk: (req) => { askReq = req; if (!req) { ask.hidden = true; return; } askQ.textContent = req.q; askIn.value = ''; ask.hidden = false; setTimeout(() => askIn.focus(), 0); },
            onChange: () => { if (++tick % 3 === 0) drawMonitors(); }
        });
        ask.addEventListener('submit', (e) => { e.preventDefault(); if (askReq) askReq.done(askIn.value); });
        const typing = (e) => { const t = e.target; return t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.tagName === 'SELECT' || t.isContentEditable); };
        const kd = (e) => { if (typing(e) || (opts.keysWhen && !opts.keysWhen())) return; if (e.key.startsWith('Arrow') || e.key === ' ') { if (document.activeElement === canvas || opts.captureKeys) e.preventDefault(); } rt.keyDown(e); };
        const ku = (e) => { if (!typing(e)) rt.keyUp(e); };
        document.addEventListener('keydown', kd); document.addEventListener('keyup', ku);
        const fit = () => { const k = host.clientWidth / 480; mons.style.transform = 'scale(' + k + ')'; ask.style.setProperty('--k', k); };
        if (window.ResizeObserver) new ResizeObserver(fit).observe(host); fit();
        const els = {};
        function drawMonitors() {
            const p = rt.proj; if (!p) return;
            const seen = {};
            for (const k in p.monitors) {
                const m = p.monitors[k]; if (!m.visible) continue; seen[k] = 1;
                let el = els[k];
                if (!el) {
                    el = els[k] = document.createElement('div'); el.className = 'tp-mon ' + (m.kind === 'l' ? 'list' : 'var');
                    el.style.left = (m.x || 6) + 'px'; el.style.top = (m.y || 6) + 'px'; mons.appendChild(el);
                    if (opts.dragMonitors !== false) { let sx, sy, ox, oy; el.addEventListener('pointerdown', (e) => { sx = e.clientX; sy = e.clientY; ox = m.x || 6; oy = m.y || 6; el.setPointerCapture(e.pointerId); el._drag = true; e.stopPropagation(); }); el.addEventListener('pointermove', (e) => { if (!el._drag) return; const sc = canvas.getBoundingClientRect().width / 480; m.x = Math.max(0, ox + (e.clientX - sx) / sc); m.y = Math.max(0, oy + (e.clientY - sy) / sc); el.style.left = m.x + 'px'; el.style.top = m.y + 'px'; }); el.addEventListener('pointerup', () => { el._drag = false; }); }
                }
                const t = rt.targets.find((q) => !q._clone && q.vars && m.name in (m.kind === 'l' ? q.lists : q.vars));
                const local = t && !t.isStage ? t : null;
                if (m.kind === 'l') {
                    const list = rt.getList(local || rt.stage(), m.name);
                    const html = '<div class="tp-mon-h">' + esc(m.name) + '</div><div class="tp-mon-items">' + list.slice(0, 200).map((v, i) => '<div><i>' + (i + 1) + '</i>' + esc(v) + '</div>').join('') + '</div><div class="tp-mon-f">length ' + list.length + '</div>';
                    if (el._h !== html) { el.innerHTML = html; el._h = html; }
                } else {
                    const v = rt.getVar(local || rt.stage(), m.name), html = '<span class="n">' + esc(m.name) + '</span><b>' + esc(U.str(v)) + '</b>';
                    if (el._h !== html) { el.innerHTML = html; el._h = html; }
                }
            }
            for (const k in els) if (!seen[k]) { els[k].remove(); delete els[k]; }
        }
        function reset() { for (const k in els) { els[k].remove(); delete els[k]; } drawMonitors(); }
        return { rt, canvas, host, drawMonitors, reset, destroy() { document.removeEventListener('keydown', kd); document.removeEventListener('keyup', ku); rt.halt(); } };
    }
    global.TidepoolStage = { create };
})(window);
