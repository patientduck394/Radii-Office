/* Vida games, part 5: the menu behind the Break button. Pick a game; leaving a game (Esc or the X) brings you back here. */
(function () {
  'use strict';
  let root = null; const HK = '123456789abcdefghijkl';
  const best = (k) => { try { return +localStorage.getItem(k) || 0; } catch (e) { return 0; } };
  const GAMES = [
    { name: 'Pool Volleyball', desc: 'Swim around a pool seen from above and keep the rally going with your pool buddy.', icon: 'ball', key: 'vida_volley_best', unit: ' points', go: () => window.VidaVolley.open() },
    { name: 'Poolshake Bar', desc: 'Pick the right ingredients, blend a Poolshake and serve it to the customer who ordered it.', icon: 'cup', key: 'vida_shake_best', unit: ' coins', go: () => window.GameKit.shake(back) },
    { name: 'Poolside Dodgeball', desc: 'Dodge the throws, grab the loose balls and knock out the other team.', icon: 'dodge', key: 'vida_dodge_best', unit: ' knockouts', go: () => window.GameKit.dodge(back) },
    { name: "Don't Get Splashed", desc: 'Cross a new playground every level, dodge the water and go down the slide to win.', icon: 'drop', key: 'vida_splash_best', unit: ' levels', go: () => window.GameKit.splash(back) },
    { name: 'Lap Splash', desc: 'Tap left and right to swim, change lanes to dodge floaties, and beat your rivals to the wall.', icon: 'swim', key: 'vida_swim_best', unit: ' points', go: () => window.GameKit.swim(back) },
    { name: 'Floatie Hopper', desc: 'Hop across the pool from floatie to floatie before you fall in the water.', icon: 'hop', key: 'vida_hop_best', unit: ' crossings', go: () => window.GameKit.hop(back) },
    { name: 'Cannonball Contest', desc: 'Lock the angle and the power, jump off the board and splash into the target ring.', icon: 'cannon', key: 'vida_cannon_best', unit: ' points', go: () => window.GameKit.cannon(back) },
    { name: 'Balloon Catch', desc: 'Catch falling water balloons in your bucket and dodge the rocks.', icon: 'bucket', key: 'vida_balloon_best', unit: ' points', go: () => window.GameKit.balloon(back) },
    { name: 'Duck Pop', desc: 'Pop the ducks as they bob up out of the water, and leave the spiky urchins alone.', icon: 'duck', key: 'vida_duck_best', unit: ' points', go: () => window.GameKit.duck(back) },
    { name: 'Slide Runner', desc: 'Race down a winding water slide, dodge the floaties and grab the rings.', icon: 'slide', key: 'vida_slide_best', unit: ' points', go: () => window.GameKit.slide(back) },
    { name: 'Splash Beats', desc: 'A rhythm game: hit each drop on the line in time with the beat.', icon: 'beat', key: 'vida_beats_best', unit: ' points', go: () => window.GameKit.beats(back) },
    { name: 'Echo Swimmers', desc: 'A time loop: every run you finish comes back as an echo that can hold a plate while you swim through the gate.', icon: 'echo', key: 'vida_echo_best', unit: ' levels', go: () => window.GameKit.echo(back) },
    { name: 'Tween Tuner', desc: 'Copy a hidden motion by tuning an easing curve. The same curves Vida animates with.', icon: 'tune', key: 'vida_tune_best', unit: ' points', go: () => window.GameKit.tune(back) },
    { name: 'Duck Ripples', desc: 'Send out waves to herd the ducklings into the safe ring. Waves push, so aim from the other side.', icon: 'ripple', key: 'vida_ripple_best', unit: ' levels', go: () => window.GameKit.ripple(back) },
    { name: 'Noodle Swing', desc: 'Swing on a pool noodle from hook to hook. Let go at the right moment to fly far.', icon: 'swing', key: 'vida_swing_best', unit: ' metres', go: () => window.GameKit.swing(back) },
    { name: 'Poolfight', desc: 'Gear up in the plaza shop with a pool noodle and 12 unique water weapons (bubbles, jellyfish, mines, turrets and more), then fight wave after wave. Your gear is saved.', icon: 'fight', key: 'vida_fight_best', unit: ' waves', go: () => window.GameKit.fight(back) }
  ];
  function onKey(e) { if (!root) return; e.stopImmediatePropagation(); if (e.type !== 'keydown') return; if (e.key === 'Escape') { close(); return; } const n = HK.indexOf(e.key.toLowerCase()); if (n >= 0 && n < GAMES.length) { e.preventDefault(); launch(n); } }
  function launch(i) { close(true); GAMES[i].go(); }
  function open() {
    if (root) return; root = document.createElement('div'); root.className = 'hub';
    root.innerHTML = '<div class="hubcard"><button class="ib hubx" aria-label="Close" title="Back to editing (Esc)">' + window.Vida.icon('x') + '</button><h2><i>Take a</i> <u>break</u></h2><p class="note">Pick a game. Your project stays exactly as it is.</p><div class="hubgrid"></div><p class="note cc0n">All the games, their art, sounds and animations are CC0: free for anyone to use, copy and change, no credit needed.</p></div>';
    const grid = root.querySelector('.hubgrid'); GAMES.forEach((g, i) => { const b = best(g.key), c = document.createElement('button'); c.className = 'gcard'; c.innerHTML = '<span class="gpv">' + window.Vida.icon(g.icon) + '</span><b>' + g.name + '</b><span class="gd">' + g.desc + '</span><span class="gb">' + (b ? 'Best: ' + b + g.unit : 'Not played yet') + '</span><kbd>' + HK[i].toUpperCase() + '</kbd>'; c.onclick = () => launch(i); grid.appendChild(c); });
    root.querySelector('.hubx').onclick = () => close(); root.addEventListener('pointerdown', (e) => { if (e.target === root) close(); });
    document.addEventListener('keydown', onKey, true); document.addEventListener('keyup', onKey, true); document.body.appendChild(root); if (window.VidaBg) VidaBg.paused = true;
  }
  function close(keepBg) { if (!root) return; document.removeEventListener('keydown', onKey, true); document.removeEventListener('keyup', onKey, true); root.remove(); root = null; if (!keepBg && window.VidaBg) VidaBg.paused = false; }
  function back() { setTimeout(open, 0); }
  window.VidaGames = { open, close, back, get isOpen() { return !!root; } };
})();