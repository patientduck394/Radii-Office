/* Vida, part 3: effects. A clip can carry a stack of effects (clip.fxs), applied in order to a picture of the clip, then drawn onto the frame.
   Raster effects change that picture (Chroma Key, Cutout, Glitch, Pixelate...). Two effects draw last: Shake moves the clip, and Explosion breaks it into pieces that fly out.
   fxDraw(c, clip, st, sz, paint, list) is called from the compositor (render.js) with the clip's own transform already on c. */
(() => {
  'use strict';
  const V = window.Vida, clamp = V.clamp;
  const hexRgb = (h) => { const n = parseInt(String(h).replace('#', '').padEnd(6, '0').slice(0, 6), 16); return [(n >> 16) & 255, (n >> 8) & 255, n & 255]; };
  const rand = (a, b) => { let t = (a * 374761393 + b * 668265263) | 0; t = Math.imul(t ^ (t >>> 13), 1274126177); return (((t ^ (t >>> 16)) >>> 0) % 100000) / 100000; };   // the same random number for the same two inputs

  // icons for the effect tiles (24 grid, stroked)
  Object.assign(V.ICONS, {
    fx_boom: '<path d="M12 3l1.6 4.4L18 5.5l-1.6 4.4L21 11l-4.2 1.8L19 17l-4.5-1.6L12 21l-1.5-5.6L6 17l2.2-4.2L3 11l4.6-1.1L6 5.5l4.4 1.9z"/>',
    fx_bolt: '<path d="M13.5 2L5 13.2h5.6L9.6 22 19 10.2h-5.8z"/>',
    fx_fire: '<path d="M12 3c1.2 4.2 5.2 5.2 5.2 10.2A5.2 5.2 0 0 1 6.8 13c0-2.2 1.2-3.4 2.4-4.6.1 2.2 1 3.2 2.1 3.4C11.6 8.6 10.8 6 12 3z"/>',
    fx_cut: '<path d="M4 8c3-5 12-5 16 0s0 11-8 11S1 13 4 8z" stroke-dasharray="3 2.4"/><circle cx="12" cy="12" r="2"/>',
    fx_key: '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="M3 14l5-5 6 7 3-3 4 4" />',
    fx_glitch: '<path d="M3 7h12M9 12h12M3 17h10"/><path d="M17 5v4M6 15v4"/>',
    fx_rgb: '<circle cx="9" cy="10" r="5"/><circle cx="15" cy="10" r="5"/><circle cx="12" cy="15" r="5"/>',
    fx_pix: '<rect x="4" y="4" width="7" height="7"/><rect x="13" y="4" width="7" height="7"/><rect x="4" y="13" width="7" height="7"/><rect x="13" y="13" width="7" height="7"/>',
    fx_glow: '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>',
    fx_vig: '<rect x="3" y="4" width="18" height="16" rx="8"/><rect x="8" y="9" width="8" height="6" rx="3"/>',
    fx_grain: '<circle cx="6" cy="7" r="1"/><circle cx="12" cy="5" r="1"/><circle cx="18" cy="8" r="1"/><circle cx="9" cy="12" r="1"/><circle cx="15" cy="13" r="1"/><circle cx="5" cy="17" r="1"/><circle cx="11" cy="18" r="1"/><circle cx="18" cy="18" r="1"/>',
    fx_shake: '<path d="M4 9l-2 3 2 3M20 9l2 3-2 3M8 6l-1 12M12 4v16M16 6l1 12"/>',
    fx_mirror: '<path d="M12 3v18" stroke-dasharray="2 2"/><path d="M9 6L3 12l6 6zM15 6l6 6-6 6z"/>',
    fx_duo: '<circle cx="9" cy="12" r="6"/><circle cx="15" cy="12" r="6"/>',
    fx_wave: '<path d="M2 9c3-4 5-4 8 0s5 4 8 0 3-3 4-2M2 16c3-4 5-4 8 0s5 4 8 0 3-3 4-2"/>',
    fx_flash: '<path d="M13 2L5 14h6l-1 8 9-13h-6z"/>',
    fx_shadow: '<rect x="4" y="4" width="11" height="11" rx="2"/><path d="M9 19h10a1 1 0 0 0 1-1V8"/>',
    fx_outline: '<rect x="5" y="5" width="14" height="14" rx="4"/><rect x="2.5" y="2.5" width="19" height="19" rx="6" stroke-dasharray="2 2.5"/>',
    fx_meme: '<path d="M4 6h16M12 6v13M8.5 19h7"/>',
    fx_bend: '<path d="M5 20V13a8 8 0 0 1 8-8h6"/><path d="M16 2l3 3-3 3"/>',
    fx_fry: '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="3.4"/><path d="M5 5l2 2M19 5l-2 2M5 19l2-2M19 19l-2-2"/>',
    fx_vhs: '<rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="8.5" cy="12" r="2"/><circle cx="15.5" cy="12" r="2"/><path d="M8.5 15.5h7"/>',
    fx_wasted: '<circle cx="12" cy="11" r="7"/><path d="M9.5 20v-2.2M14.5 20v-2.2M9.5 10.5h.01M14.5 10.5h.01M11 14.2h2"/>',
    fx_trig: '<path d="M12 4v10"/><circle cx="12" cy="19" r="1"/><path d="M4 8l-2 4 2 4M20 8l2 4-2 4"/>',
    fx_shades: '<path d="M2 10h20"/><path d="M4 10h7v4a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3zM13 10h7v4a3 3 0 0 1-3 3h-1a3 3 0 0 1-3-3z"/>',
    fx_bulge: '<circle cx="12" cy="12" r="8.5"/><path d="M3.5 12c3-6 14-6 17 0M3.5 12c3 6 14 6 17 0"/>',
    fx_speed: '<path d="M12 2v5M12 17v5M2 12h5M17 12h5M5 5l3 3M16 16l3 3M19 5l-3 3M8 16l-3 3"/>',
    fx_rainbow: '<path d="M3 18a9 9 0 0 1 18 0M6 18a6 6 0 0 1 12 0M9 18a3 3 0 0 1 6 0"/>',
    fx_punch: '<rect x="8" y="8" width="8" height="8"/><path d="M3 3l4 4M21 3l-4 4M3 21l4-4M21 21l-4-4"/>',
    fx_spin: '<path d="M20 12a8 8 0 1 1-3-6.2M20 4v4h-4"/>',
    fx_emoji: '<circle cx="12" cy="12" r="9"/><path d="M8 14c1 2 3 3 4 3s3-1 4-3M9 9.5h.01M15 9.5h.01"/>',
    fx_thresh: '<circle cx="12" cy="12" r="9"/><path d="M12 3a9 9 0 0 1 0 18z" fill="currentColor"/>',
    fx_censor: '<rect x="3" y="9" width="18" height="6" rx="1" fill="currentColor"/>',
    fx_flip: '<path d="M12 3v18" stroke-dasharray="2 2.2"/><path d="M9 7 3.5 17H9z"/><path d="M15 7l5.5 10H15z"/>',
    fx_hop: '<path d="M3 20h18"/><rect x="8.5" y="4" width="7" height="7" rx="1.5" transform="rotate(10 12 7.5)"/><path d="M4 17c0-4 1-7 2.5-9M20 17c0-4-1-7-2.5-9"/>',
    fx_wiggle: '<rect x="3" y="3" width="6" height="17" rx="1.5"/><rect x="12" y="11" width="9" height="9" rx="1.5"/>'
  });

  // ---------- the catalog: what each effect is called and which settings it has ----------
  // a setting: [key, label, min, max, step, default] for a number, or { k, label, kind: 'color' | 'bool' | 'choice', def, options }
  const N = (k, label, lo, hi, st, def) => ({ k, label, kind: 'num', min: lo, max: hi, step: st, def });
  const C = (k, label, def) => ({ k, label, kind: 'color', def });
  const Nw = (k, label, lo, hi, st, def, when) => ({ k, label, kind: 'num', min: lo, max: hi, step: st, def, when });
  const B = (k, label, def) => ({ k, label, kind: 'bool', def });
  const S = (k, label, options, def) => ({ k, label, kind: 'choice', options, def });
  const T = (k, label, def, max) => ({ k, label, kind: 'text', def, max: max || 60 });
  V.FX = {
    memetext: { name: 'Meme Text', icon: 'fx_meme', group: 'Meme', desc: 'Big white Impact words with a black outline on the top and bottom, the way memes have always been captioned.', ps: [T('top', 'Top text', 'WHEN THE CODE WORKS'), T('bottom', 'Bottom text', 'AND YOU DON\'T KNOW WHY'), N('size', 'Size', 3, 20, 0.5, 9), C('color', 'Text color', '#ffffff'), C('stroke', 'Outline color', '#000000'), B('caps', 'All capitals', true)] },
    deepfry: { name: 'Deep Fry', icon: 'fx_fry', group: 'Meme', desc: 'Crunchy, burnt, over-saturated and blocky, like a picture that was shared a thousand times.', ps: [N('amount', 'Fry level', 0, 1, 0.01, 0.8), B('crush', 'Crunchy blocks', true), B('noise', 'Static noise', true)] },
    vhs: { name: 'VHS Tape', icon: 'fx_vhs', group: 'Meme', desc: 'A worn-out tape: wobbling lines, color bleed, a rolling noise band and scanlines.', ps: [N('amount', 'Wear', 0, 1, 0.01, 0.6), B('osd', 'Show PLAY on screen', true)] },
    wasted: { name: 'Wasted', icon: 'fx_wasted', group: 'Meme', desc: 'The picture turns gray and dark, and a big banner slides in. Classic game-over moment.', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 1), N('dur', 'Fade in (s)', 0.1, 4, 0.05, 0.9), T('text', 'Words', 'WASTED', 24), C('color', 'Words color', '#d62828')] },
    triggered: { name: 'Triggered', icon: 'fx_trig', group: 'Meme', desc: 'The clip trembles and glows red, with a banner at the bottom.', ps: [N('amount', 'Shake (px)', 0, 40, 1, 9), B('bar', 'Show the banner', true), T('text', 'Banner words', 'TRIGGERED', 24)] },
    shades: { name: 'Deal With It', icon: 'fx_shades', group: 'Meme', desc: 'Pixel sunglasses slide straight down from above onto the face (put them where you want).', ps: [N('at', 'Drop at (s)', 0, 60, 0.05, 1), N('dur', 'Drop time (s)', 0.1, 3, 0.05, 0.7), N('x', 'Across (%)', 0, 100, 1, 50), N('y', 'Down (%)', 0, 100, 1, 40), N('size', 'Size (%)', 5, 100, 1, 36), C('color', 'Color', '#000000'), B('shine', 'White squares in the lenses', true)] },
    bulge: { name: 'Fisheye', icon: 'fx_bulge', group: 'Meme', desc: 'The middle swells up like a funhouse lens (or pinches in). Turn on pulse to make it breathe.', ps: [N('amount', 'Bulge (pinch below 0)', -1, 1, 0.01, 0.7), N('pulse', 'Pulse speed (0 = still)', 0, 8, 0.1, 0)] },
    bend: { name: 'Bend', icon: 'fx_bend', group: 'Warp', desc: 'Bends the clip along a circular arc, like a sheet of paper curling. The Origin side stays fixed and the opposite side swings round by the Angle. Angle and Start can have keyframes (press the key button) so the clip bends, unbends and swings over time. Works best on long, thin clips.', ps: [S('origin', 'Origin (the fixed side)', [['bottom', 'Bottom'], ['top', 'Top'], ['left', 'Left'], ['right', 'Right']], 'bottom'), N('angle', 'Angle', -180, 180, 1, 0), N('start', 'Start (%)', 0, 100, 1, 0), S('before', 'Before Start', [['freeze', 'Freeze'], ['same', 'Bend to same side'], ['opp', 'Bend to opposite side']], 'freeze')] },
    speedlines: { name: 'Speed Lines', icon: 'fx_speed', group: 'Meme', desc: 'Anime lines rush toward the middle: something dramatic is happening.', ps: [N('amount', 'Lines', 0, 1, 0.01, 0.6), N('speed', 'Flicker speed', 1, 30, 1, 14), C('color', 'Color', '#ffffff')] },
    rainbow: { name: 'Rainbow Spin', icon: 'fx_rainbow', group: 'Meme', desc: 'All the colors cycle around the color wheel.', ps: [N('speed', 'Cycles per second', 0, 5, 0.05, 0.6), N('sat', 'Color boost', 0, 3, 0.05, 1.4)] },
    threshold: { name: 'Black & White', icon: 'fx_thresh', group: 'Meme', desc: 'Only two tones, no grays (like the famous Bad Apple video). Move the cutoff to decide what turns white.', ps: [N('level', 'Cutoff', 0, 1, 0.01, 0.5), C('dark', 'Dark color', '#000000'), C('light', 'Light color', '#ffffff')] },
    emojirain: { name: 'Emoji Rain', icon: 'fx_emoji', group: 'Meme', desc: 'Emojis fall, float up or bounce all over the clip. Type any emojis you like.', ps: [T('emoji', 'Emojis', '😂💀🔥', 30), N('count', 'How many', 1, 80, 1, 24), N('size', 'Size (%)', 3, 40, 1, 10), N('speed', 'Speed', 0, 10, 0.1, 2.5), S('mode', 'Motion', [['fall', 'Fall down'], ['rise', 'Float up'], ['bounce', 'Bounce']], 'fall')] },
    punch: { name: 'Zoom Punch', icon: 'fx_punch', group: 'Meme', desc: 'A sudden crash zoom that snaps in and eases back. Repeat it to pulse to the beat.', ps: [N('at', 'First punch at (s)', 0, 60, 0.05, 1), N('amount', 'Zoom', 1, 3, 0.01, 1.4), N('dur', 'Length (s)', 0.05, 2, 0.01, 0.35), B('repeat', 'Repeat', false), S('unit', 'Measure the repeat in', [['bpm', 'BPM (beats per minute)'], ['sec', 'Seconds between punches']], 'bpm'), Object.assign(N('bpm', 'Repeat speed (BPM, one punch per beat)', 6, 600, 1, 120), { when: (f) => f.unit !== 'sec' }), Object.assign(N('every', 'Every (s)', 0.1, 10, 0.05, 0.5), { when: (f) => f.unit === 'sec' })] },
    spin: { name: 'Dizzy Spin', icon: 'fx_spin', group: 'Meme', desc: 'The whole clip turns around and around (or wobbles from side to side).', ps: [N('speed', 'Turns per second', -3, 3, 0.05, 0.5), B('wobble', 'Wobble instead of spinning', false), N('angle', 'Wobble angle', 1, 45, 1, 12)] },
    flip: { name: 'Flip', icon: 'fx_flip', group: 'Meme', desc: 'The clip flips sideways around its middle: its width goes from normal through nothing to backwards (a negative scale), with a smooth ease in and out. Turn on Keep flipping and it flips back and forth, with a pause between flips.', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 0), S('unit', 'Measure speed in', [['bpm', 'BPM (beats per minute)'], ['sec', 'Flips per second']], 'bpm'), Object.assign(N('bpm', 'Speed (BPM, one flip per beat)', 6, 480, 1, 90), { when: (f) => f.unit !== 'sec' }), Object.assign(N('speed', 'Flips per second', 0.1, 8, 0.05, 1.5), { when: (f) => f.unit === 'sec' }), B('repeat', 'Keep flipping', true), Object.assign(N('wait', 'Pause between flips (s)', 0, 10, 0.05, 0.5), { when: (f) => f.repeat !== false }), N('times', 'Stops after (0 = never)', 0, 60, 1, 0)] },
    hop: { name: 'Hop', icon: 'fx_hop', group: 'Meme', desc: 'The clip hops straight up and drops back down, again and again, rocking from side to side so it lands leaning the other way each time.', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 0), S('unit', 'Measure speed in', [['bpm', 'BPM (beats per minute)'], ['sec', 'Hops per second']], 'bpm'), Object.assign(N('bpm', 'Speed (BPM, one hop per beat)', 18, 480, 1, 125), { when: (f) => f.unit !== 'sec' }), Object.assign(N('speed', 'Hops per second', 0.3, 8, 0.01, 2.08), { when: (f) => f.unit === 'sec' }), N('height', 'Hop height (% of the clip)', 0, 200, 1, 44), N('tilt', 'Tilt (degrees, minus = other side first)', -45, 45, 0.5, 7), N('rise', 'Going up takes (% of a hop)', 10, 90, 1, 48), N('times', 'Stops after (0 = never)', 0, 60, 1, 0)] },
    wiggle: { name: 'Bounce', icon: 'fx_wiggle', group: 'Meme', desc: 'The clip squashes wide and slowly stretches back tall, then pops down fast, hopping up a little as it does, and does it again and again at the BPM you set. Turn on Reverse and each bounce plays backwards: a slow stretch up, then a quick drop down, in the same place. Made to match a motion built in Alight Motion.', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 0), S('unit', 'Measure speed in', [['bpm', 'BPM (beats per minute)'], ['sec', 'Bounces per second']], 'bpm'), Object.assign(N('bpm', 'Speed (BPM)', 18, 480, 1, 107), { when: (f) => f.unit !== 'sec' }), Object.assign(N('speed', 'Bounces per second', 0.3, 8, 0.05, 1.79), { when: (f) => f.unit === 'sec' }), N('amount', 'Squash and stretch', 0, 1.5, 0.01, 1), N('hop', 'Hop up on the pop (%)', 0, 20, 0.1, 6), N('sink', 'Sink while it swells (%)', 0, 10, 0.1, 1.5), N('pop', 'Pop takes (% of a bounce)', 8, 60, 1, 29), S('anchor', 'Stands on', [['bottom', 'The ground (bottom edge)'], ['center', 'The middle']], 'bottom'), N('times', 'Stops after (0 = never)', 0, 60, 1, 0), B('reverse', 'Reverse (stretch up slowly, drop down fast)', false)] },
    censor: { name: 'Censor', icon: 'fx_censor', group: 'Meme', desc: 'A black bar or blocky pixels over one spot, for things that should not be seen.', ps: [S('style', 'Kind', [['bar', 'Black bar'], ['pixel', 'Pixels']], 'bar'), N('x', 'Across (%)', 0, 100, 1, 50), N('y', 'Down (%)', 0, 100, 1, 50), N('w', 'Width (%)', 5, 100, 1, 40), N('h', 'Height (%)', 3, 60, 1, 12)] },
    explosion: { name: 'Explosion', icon: 'fx_fire', group: 'Break', desc: 'Rings of fire burst out from the middle and grow outward, flames flood the picture, then burn out. The clip stays whole underneath. It only covers the object it is on (put it on the Camera to cover the whole screen).', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 1), N('dur', 'Lasts (s)', 0.6, 8, 0.05, 2.4), B('twin', 'Two explosions (off = just one)', true), Nw('rings', 'Rings (more = longer blast)', 1, 5, 1, 3, (g) => g.twin !== false), N('power', 'Size', 0.3, 2.5, 0.05, 1), N('intensity', 'Brightness', 0.2, 1.6, 0.05, 1), N('seed', 'Look (pick a number)', 1, 99, 1, 7), B('flash', 'Bright core', true), B('shock', 'Shock ring', true), B('inside', 'Keep it on the object (off = let it spill out)', true), N('shake', 'Camera shake (px)', 0, 40, 1, 8), B('repeat', 'Repeat the explosion', false), Nw('every', 'Repeat every (s)', 0.3, 30, 0.1, 3, (g) => !!g.repeat), Nw('times', 'How many times (0 = until the clip ends)', 0, 50, 1, 0, (g) => !!g.repeat)] },
    lightning: { name: 'Lightning Flash', icon: 'fx_bolt', group: 'Break', desc: 'A lightning explosion: the object flashes bright and crackling bolts shoot out from the middle, with a few flickering re-strikes. Pick any color. It only covers the object it is on (put it on the Camera to cover the whole screen).', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 1), N('dur', 'Lasts (s)', 0.2, 6, 0.05, 1), C('color', 'Lightning color', '#9fd4ff'), N('bolts', 'Bolts', 1, 30, 1, 9), N('flicker', 'Re-strikes (flickers)', 0, 5, 1, 2), N('power', 'Size', 0.3, 2.5, 0.05, 1), N('intensity', 'Brightness', 0.2, 1.6, 0.05, 1), N('seed', 'Look (pick a number)', 1, 99, 1, 7), B('flash', 'Flash the whole object', true), B('shock', 'Shock ring', true), B('inside', 'Keep it on the object (off = let it spill out)', true), N('shake', 'Camera shake (px)', 0, 40, 1, 5), B('repeat', 'Repeat the lightning', false), Nw('every', 'Repeat every (s)', 0.3, 30, 0.1, 3, (g) => !!g.repeat), Nw('times', 'How many times (0 = until the clip ends)', 0, 50, 1, 0, (g) => !!g.repeat)] },
    shatter: { name: 'Shatter', icon: 'fx_boom', group: 'Break', desc: 'The clip breaks into square pieces that fly out (or come back together).', ps: [N('at', 'Starts at (s)', 0, 60, 0.05, 1), N('dur', 'Lasts (s)', 0.2, 6, 0.05, 1.4), N('cols', 'Pieces across', 4, 28, 1, 14), N('power', 'Power', 0.2, 3, 0.05, 1.2), N('spin', 'Spin', 0, 3, 0.05, 1), N('gravity', 'Gravity', 0, 2, 0.05, 0.6), B('flash', 'Flash', true), B('shock', 'Shock ring', true), S('mode', 'Direction', [['out', 'Blow apart'], ['in', 'Come together']], 'out')] },
    cutout: { name: 'Cutout', icon: 'fx_cut', group: 'Cut', desc: 'Click points around something on the picture (or draw freehand) and keep only that part. Edit points moves, adds or deletes them later.', ps: [N('feather', 'Soft edge', 0, 60, 1, 0), B('invert', 'Cut a hole instead', false), B('smooth', 'Smooth the outline', true)], pts: true },
    chroma: { name: 'Chroma Key', icon: 'fx_key', group: 'Cut', desc: 'Make one color see-through, like a green screen. Pick the color from the picture.', ps: [C('color', 'Key color', '#00ff00'), N('sim', 'Similarity', 0, 100, 1, 34), N('smooth', 'Smoothness', 0, 100, 1, 14), N('spill', 'Spill removal', 0, 100, 1, 45)], pick: true },
    glitch: { name: 'Glitch', icon: 'fx_glitch', group: 'Look', desc: 'Slices of the picture jump sideways with colored flickers.', ps: [N('amount', 'Amount', 0, 1, 0.01, 0.55), N('speed', 'Speed', 1, 30, 1, 10)] },
    rgbsplit: { name: 'RGB Split', icon: 'fx_rgb', group: 'Look', desc: 'The red and blue parts slide apart, like a bad signal.', ps: [N('amount', 'Distance (px)', 0, 80, 1, 12), N('angle', 'Angle', 0, 360, 1, 0), N('wobble', 'Wobble', 0, 40, 1, 0)] },
    pixelate: { name: 'Pixelate', icon: 'fx_pix', group: 'Look', desc: 'Big square pixels.', ps: [N('size', 'Pixel size', 2, 120, 1, 18)] },
    glow: { name: 'Glow', icon: 'fx_glow', group: 'Look', desc: 'A soft bloom around the bright parts.', ps: [N('radius', 'Spread', 2, 90, 1, 24), N('strength', 'Strength', 0, 2, 0.05, 1)] },
    vignette: { name: 'Vignette', icon: 'fx_vig', group: 'Look', desc: 'Dark corners.', ps: [N('amount', 'Darkness', 0, 1, 0.01, 0.6), N('size', 'Size', 0.2, 1, 0.01, 0.55)] },
    grain: { name: 'Film Grain', icon: 'fx_grain', group: 'Look', desc: 'Flickering film noise.', ps: [N('amount', 'Amount', 0, 1, 0.01, 0.4)] },
    duotone: { name: 'Duotone', icon: 'fx_duo', group: 'Look', desc: 'Two colors: dark parts and light parts.', ps: [C('dark', 'Dark color', '#0c2f4a'), C('light', 'Light color', '#ffb36b')] },
    mirror: { name: 'Mirror', icon: 'fx_mirror', group: 'Look', desc: 'The picture reflects across the middle.', ps: [S('mode', 'Kind', [['h', 'Left to right'], ['h2', 'Right to left'], ['v', 'Top to bottom'], ['quad', 'Four ways']], 'h')] },
    wave: { name: 'Wave', icon: 'fx_wave', group: 'Move', desc: 'The picture ripples like water.', ps: [N('amp', 'Height (px)', 0, 120, 1, 16), N('len', 'Wavelength (px)', 20, 600, 5, 140), N('speed', 'Speed', 0, 12, 0.1, 3)] },
    shake: { name: 'Shake', icon: 'fx_shake', group: 'Move', desc: 'The clip shakes like a rough camera. Turn on bursts to shake for a short time, rest, and shake again.', ps: [N('amount', 'Strength (px)', 0, 120, 1, 14), N('speed', 'Speed', 1, 40, 1, 18), B('bursts', 'Shake in bursts', false), Nw('at', 'First shake starts at (s)', 0, 60, 0.05, 0, (g) => !!g.bursts), Nw('len', 'Each shake lasts (s)', 0.05, 10, 0.05, 0.5, (g) => !!g.bursts), Nw('every', 'A new shake every (s)', 0.2, 30, 0.1, 2, (g) => !!g.bursts), Nw('times', 'How many shakes (0 = until the clip ends)', 0, 50, 1, 0, (g) => !!g.bursts), B('ease', 'Ease in and out', true)] },
    flash: { name: 'Flash', icon: 'fx_flash', group: 'Move', desc: 'A quick flash of color.', ps: [N('at', 'At (s)', 0, 60, 0.05, 0.5), N('dur', 'Lasts (s)', 0.05, 3, 0.05, 0.35), C('color', 'Color', '#ffffff')] },
    shadow: { name: 'Drop Shadow', icon: 'fx_shadow', group: 'Edge', desc: 'A soft shadow under the clip.', ps: [N('x', 'Across', -120, 120, 1, 14), N('y', 'Down', -120, 120, 1, 18), N('blur', 'Blur', 0, 80, 1, 18), C('color', 'Color', '#000000'), N('opacity', 'Opacity', 0, 1, 0.01, 0.55)] },
    outline: { name: 'Outline', icon: 'fx_outline', group: 'Edge', desc: 'A colored border around the shape of the clip.', ps: [N('width', 'Width (px)', 1, 40, 1, 6), C('color', 'Color', '#22d3ee')] }
  };
  V.FX_ORDER = ['bend', 'memetext', 'deepfry', 'vhs', 'wasted', 'triggered', 'shades', 'bulge', 'speedlines', 'rainbow', 'threshold', 'emojirain', 'punch', 'spin', 'hop', 'wiggle', 'flip', 'censor', 'explosion', 'lightning', 'shatter', 'cutout', 'chroma', 'glitch', 'rgbsplit', 'pixelate', 'glow', 'vignette', 'grain', 'duotone', 'mirror', 'wave', 'shake', 'flash', 'shadow', 'outline'];
  // Bend can be keyframed: Angle and Start of the clip's first Bend effect are clip properties (bend_angle, bend_start), like color and blur are
  V.bendOf = (clip) => (clip && clip.fxs ? clip.fxs.find((f) => f.type === 'bend') : null);
  V.BENDKEYS = [['Bend angle', 'angle', -180, 180, 1, 0], ['Bend start', 'start', 0, 100, 1, 0]];
  V.BENDKEYS.forEach(([label, k, lo, hi, step, def]) => { V.PROPS['bend_' + k] = { label: label, def: def, step: step }; V.MEDIA['bend_' + k] = (c) => { const f = V.bendOf(c); return f && f[k] != null ? f[k] : def; }; });
  V.fxNew = (type, clip) => { const d = V.FX[type], f = { id: V.uid(), type: type, on: true }; d.ps.forEach((p) => { f[p.k] = p.def; }); if (d.pts) f.pts = []; if ((type === 'explosion' || type === 'lightning' || type === 'shatter' || type === 'wasted' || type === 'shades' || type === 'punch') && clip) f.at = Math.round(Math.min(1, Math.max(0.1, clip.dur * 0.4)) * 20) / 20; if (type === 'flash' && clip) f.at = Math.round(clip.dur * 0.3 * 20) / 20; return f; };
  V.fxActive = (clip) => (clip.fxs && clip.fxs.length ? clip.fxs.filter((f) => f.on !== false && !f._skip && V.FX[f.type]) : []);

  // ---------- canvases: a few scratch pictures shared by every clip (a clip's effects finish before the next clip starts) ----------
  const slots = [0, 1, 2].map(() => { const c = document.createElement('canvas'); c.getContext('2d', { willReadFrequently: true }); return c; });
  const ctxOf = (cv) => cv.getContext('2d', { willReadFrequently: true });
  let cw = 0, ch = 0;
  const sizeSlots = (w, h) => { if (w === cw && h === ch) return; cw = w; ch = h; slots.forEach((s) => { s.width = w; s.height = h; }); };
  const wipe = (cv) => { const x = ctxOf(cv); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.filter = 'none'; x.shadowColor = 'transparent'; x.clearRect(0, 0, cv.width, cv.height); return x; };
  const other = (src) => { const d = slots.find((s) => s !== src && s !== slots[2]) || slots[1]; return wipe(d), d; };
  const scratch = () => wipe(slots[2]) && slots[2];
  let noise = null;
  const noiseTile = () => { if (noise) return noise; noise = document.createElement('canvas'); noise.width = noise.height = 160; const x = noise.getContext('2d'), d = x.createImageData(160, 160); for (let i = 0; i < d.data.length; i += 4) { const v = Math.random() * 255; d.data[i] = d.data[i + 1] = d.data[i + 2] = v; d.data[i + 3] = 255; } x.putImageData(d, 0, 0); return noise; };

  // ---------- the raster effects: (picture, settings, env) -> picture ----------
  const RAS = {
    chroma(src, f) {
      const x = ctxOf(src), d = x.getImageData(0, 0, src.width, src.height), px = d.data, [kr, kg, kb] = hexRgb(f.color);
      const kcb = -0.169 * kr - 0.331 * kg + 0.5 * kb, kcr = 0.5 * kr - 0.419 * kg - 0.081 * kb, sim = f.sim * 1.3, sm = Math.max(1, f.smooth * 1.3), sp = f.spill / 100, keyHi = kg >= kr && kg >= kb ? 1 : kb >= kr && kb >= kg ? 2 : 0;
      for (let i = 0; i < px.length; i += 4) {
        const a = px[i + 3]; if (!a) continue;
        const r = px[i], g = px[i + 1], b = px[i + 2], cb = -0.169 * r - 0.331 * g + 0.5 * b, cr = 0.5 * r - 0.419 * g - 0.081 * b, dist = Math.sqrt((cb - kcb) * (cb - kcb) + (cr - kcr) * (cr - kcr)), t = clamp((dist - sim) / sm, 0, 1);
        px[i + 3] = a * t;
        if (sp > 0 && t > 0) {   // spill: the key color bleeding onto the edges is pulled back toward gray
          const near = 1 - clamp((dist - sim) / (sm + 70), 0, 1), w = sp * near;
          if (w > 0.01) { const c3 = [r, g, b], oth = keyHi === 1 ? Math.max(r, b) : keyHi === 2 ? Math.max(r, g) : Math.max(g, b); if (c3[keyHi] > oth) { const v = c3[keyHi] + (oth - c3[keyHi]) * w; px[i + keyHi] = v; } }
        }
      }
      x.putImageData(d, 0, 0); return src;
    },
    cutout(src, f, e) {
      const pts = f.pts; if (!pts || pts.length < 3 || f._tr) return src;
      const m = scratch(), mx = ctxOf(m), k = e.k; mx.setTransform(k, 0, 0, k, m.width / 2, m.height / 2); mx.fillStyle = '#fff'; if (f.feather > 0) mx.filter = 'blur(' + f.feather * k + 'px)';
      mx.beginPath(); const P = pts.map((p) => [p[0] * e.sz.w, p[1] * e.sz.h]);
      if (f.smooth !== false && P.length > 3) { mx.moveTo((P[0][0] + P[P.length - 1][0]) / 2, (P[0][1] + P[P.length - 1][1]) / 2); for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length]; mx.quadraticCurveTo(a[0], a[1], (a[0] + b[0]) / 2, (a[1] + b[1]) / 2); } } else { mx.moveTo(P[0][0], P[0][1]); for (let i = 1; i < P.length; i++) mx.lineTo(P[i][0], P[i][1]); }
      mx.closePath(); mx.fill(); mx.filter = 'none';
      const x = ctxOf(src); x.setTransform(1, 0, 0, 1, 0, 0); x.globalCompositeOperation = f.invert ? 'destination-out' : 'destination-in'; x.drawImage(m, 0, 0); x.globalCompositeOperation = 'source-over'; return src;
    },
    glitch(src, f, e) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, seed = Math.floor(e.tl * f.speed), n = 4 + Math.round(f.amount * 14);
      x.drawImage(src, 0, 0);
      for (let i = 0; i < n; i++) {
        if (rand(seed, i * 7 + 1) > 0.35 + f.amount * 0.5) continue;
        const y = rand(seed, i * 13 + 2) * h, sh = (0.01 + rand(seed, i * 17 + 3) * 0.12 * (0.4 + f.amount)) * h, dx = (rand(seed, i * 19 + 4) - 0.5) * 2 * f.amount * w * 0.16;
        x.clearRect(0, y, w, sh); x.drawImage(src, 0, y, w, sh, dx, y, w, sh);
        if (rand(seed, i * 23 + 5) < 0.45) { x.globalCompositeOperation = 'source-atop'; x.fillStyle = rand(seed, i * 29 + 6) < 0.5 ? 'rgba(34,211,238,.38)' : 'rgba(249,115,22,.38)'; x.fillRect(0, y, w, sh); x.globalCompositeOperation = 'source-over'; }
      }
      return d;
    },
    rgbsplit(src, f, e) {
      const x = ctxOf(src), w = src.width, h = src.height, id = x.getImageData(0, 0, w, h), s = id.data, o = x.createImageData(w, h), out = o.data;
      const wob = f.wobble ? Math.sin(e.tl * 9) * f.wobble : 0, dist = (f.amount + wob) * e.k, ang = f.angle * Math.PI / 180, dx = Math.round(Math.cos(ang) * dist), dy = Math.round(Math.sin(ang) * dist);
      for (let yy = 0; yy < h; yy++) {
        const yr = clamp(yy - dy, 0, h - 1), yb = clamp(yy + dy, 0, h - 1);
        for (let xx = 0; xx < w; xx++) {
          const i = (yy * w + xx) * 4, ir = (yr * w + clamp(xx - dx, 0, w - 1)) * 4, ib = (yb * w + clamp(xx + dx, 0, w - 1)) * 4;
          out[i] = s[ir]; out[i + 1] = s[i + 1]; out[i + 2] = s[ib + 2]; out[i + 3] = Math.max(s[ir + 3], s[i + 3], s[ib + 3]);
        }
      }
      x.putImageData(o, 0, 0); return src;
    },
    pixelate(src, f, e) {
      const sz = Math.max(2, f.size * e.k), sw = Math.max(1, Math.ceil(src.width / sz)), sh = Math.max(1, Math.ceil(src.height / sz)), d = other(src), dx = ctxOf(d); dx.imageSmoothingEnabled = true; dx.drawImage(src, 0, 0, src.width, src.height, 0, 0, sw, sh);
      const x = wipe(src); x.imageSmoothingEnabled = false; x.drawImage(d, 0, 0, sw, sh, 0, 0, sw * sz, sh * sz); return src;
    },
    glow(src, f, e) {
      const d = other(src), dx = ctxOf(d); dx.filter = 'blur(' + Math.max(1, f.radius * e.k) + 'px)'; dx.drawImage(src, 0, 0); dx.filter = 'none';
      const x = ctxOf(src); x.setTransform(1, 0, 0, 1, 0, 0); x.globalCompositeOperation = 'lighter'; x.globalAlpha = clamp(f.strength, 0, 1); x.drawImage(d, 0, 0); if (f.strength > 1) { x.globalAlpha = f.strength - 1; x.drawImage(d, 0, 0); } x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; return src;
    },
    vignette(src, f) {
      const x = ctxOf(src), w = src.width, h = src.height, r = Math.hypot(w, h) / 2, g = x.createRadialGradient(w / 2, h / 2, r * f.size * 0.55, w / 2, h / 2, r * (0.55 + f.size * 0.45)); g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,' + f.amount + ')');
      x.globalCompositeOperation = 'source-atop'; x.fillStyle = g; x.fillRect(0, 0, w, h); x.globalCompositeOperation = 'source-over'; return src;
    },
    grain(src, f, e) {
      const x = ctxOf(src), nz = noiseTile(), pat = x.createPattern(nz, 'repeat'), s = Math.floor(e.tl * 24); x.save(); x.globalCompositeOperation = 'source-atop'; x.globalAlpha = f.amount * 0.5; x.translate(rand(s, 1) * 160, rand(s, 2) * 160); x.fillStyle = pat; x.fillRect(-160, -160, src.width + 320, src.height + 320); x.restore(); x.globalCompositeOperation = 'source-over'; x.globalAlpha = 1; return src;
    },
    duotone(src, f) {
      const x = ctxOf(src), d = x.getImageData(0, 0, src.width, src.height), px = d.data, [dr, dg, db] = hexRgb(f.dark), [lr, lg, lb] = hexRgb(f.light);
      for (let i = 0; i < px.length; i += 4) { if (!px[i + 3]) continue; const l = (px[i] * 0.299 + px[i + 1] * 0.587 + px[i + 2] * 0.114) / 255; px[i] = dr + (lr - dr) * l; px[i + 1] = dg + (lg - dg) * l; px[i + 2] = db + (lb - db) * l; }
      x.putImageData(d, 0, 0); return src;
    },
    mirror(src, f) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, half = (flipX, flipY, sx, sy, sw, sh, dx, dy) => { x.save(); x.translate(flipX ? dx + sw : dx, flipY ? dy + sh : dy); x.scale(flipX ? -1 : 1, flipY ? -1 : 1); x.drawImage(src, sx, sy, sw, sh, 0, 0, sw, sh); x.restore(); };
      if (f.mode === 'v') { x.drawImage(src, 0, 0, w, h / 2, 0, 0, w, h / 2); half(false, true, 0, 0, w, h / 2, 0, h / 2); }
      else if (f.mode === 'h2') { x.drawImage(src, w / 2, 0, w / 2, h, w / 2, 0, w / 2, h); half(true, false, w / 2, 0, w / 2, h, 0, 0); }
      else { x.drawImage(src, 0, 0, w / 2, h, 0, 0, w / 2, h); half(true, false, 0, 0, w / 2, h, w / 2, 0); }
      if (f.mode === 'quad') { const e2 = other(d), y2 = ctxOf(e2); y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2); y2.save(); y2.translate(0, h); y2.scale(1, -1); y2.drawImage(d, 0, 0, w, h / 2, 0, 0, w, h / 2); y2.restore(); return e2; }
      return d;
    },
    wave(src, f, e) {
      const d = other(src), x = ctxOf(d), w = src.width, h = src.height, k = e.k, step = Math.max(2, Math.round(2 * k));
      for (let y = 0; y < h; y += step) { const sh = Math.min(step, h - y), off = Math.sin(y / (f.len * k) * Math.PI * 2 + e.tl * f.speed) * f.amp * k; x.drawImage(src, 0, y, w, sh, off, y, w, sh); }
      return d;
    },
    flash(src, f, e) {
      const u = (e.tl - f.at) / f.dur; if (u < 0 || u > 1) return src;
      const x = ctxOf(src); x.globalCompositeOperation = 'source-atop'; x.globalAlpha = Math.pow(1 - u, 1.6); x.fillStyle = f.color; x.fillRect(0, 0, src.width, src.height); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; return src;
    },
    shadow(src, f, e) {
      const d = other(src), x = ctxOf(d), [r, g, b] = hexRgb(f.color); x.shadowColor = 'rgba(' + r + ',' + g + ',' + b + ',' + f.opacity + ')'; x.shadowBlur = f.blur * e.k; x.shadowOffsetX = f.x * e.k; x.shadowOffsetY = f.y * e.k; x.drawImage(src, 0, 0); x.shadowColor = 'transparent'; return d;
    },
    outline(src, f, e) {
      const d = other(src), x = ctxOf(d), r = f.width * e.k, n = 16;
      for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; x.drawImage(src, Math.cos(a) * r, Math.sin(a) * r); }
      x.globalCompositeOperation = 'source-in'; x.fillStyle = f.color; x.fillRect(0, 0, d.width, d.height); x.globalCompositeOperation = 'source-over'; x.drawImage(src, 0, 0); return d;
    }
  };
  // ---------- meme effects ----------
  const rectOf = (src, e) => { const w = e.sz.w * e.k, h = e.sz.h * e.k; return { x: (src.width - w) / 2, y: (src.height - h) / 2, w, h }; };
  const IMPACT = 'Impact, Haettenschweiler, "Arial Narrow Bold", "Arial Black", sans-serif';
  const clipTo = (x, R) => { x.save(); x.beginPath(); x.rect(R.x, R.y, R.w, R.h); x.clip(); };
  const glyphs = (t) => { const str = String(t || ''); const list = typeof Intl !== 'undefined' && Intl.Segmenter ? [...new Intl.Segmenter(undefined, { granularity: 'grapheme' }).segment(str)].map((g) => g.segment) : Array.from(str); return list.filter((g) => g.trim()); };
  const wrapText = (x, text, maxW) => { const words = String(text).split(/\s+/).filter(Boolean), lines = []; let cur = ''; for (const w of words) { const t = cur ? cur + ' ' + w : w; if (cur && x.measureText(t).width > maxW) { lines.push(cur); cur = w; } else cur = t; } if (cur) lines.push(cur); return lines; };
  function memeLines(x, text, R, size, color, stroke, top) {
    let px = size, lines = [];
    for (let t = 0; t < 10; t++) { x.font = '900 ' + px + 'px ' + IMPACT; lines = wrapText(x, text, R.w * 0.94); if (lines.length <= 3 && lines.every((l) => x.measureText(l).width <= R.w * 0.96)) break; px *= 0.86; }
    x.textAlign = 'center'; x.textBaseline = 'alphabetic'; x.lineJoin = 'round'; x.lineWidth = px * 0.14; x.strokeStyle = stroke; x.fillStyle = color;
    const lh = px * 1.05, y0 = top ? R.y + px : R.y + R.h - px * 0.28 - (lines.length - 1) * lh;
    lines.forEach((l, i) => { const yy = y0 + i * lh; x.strokeText(l, R.x + R.w / 2, yy); x.fillText(l, R.x + R.w / 2, yy); });
  }
  // the classic pixel shades, read pixel by pixel from the reference picture (27 across, 5 down): # black, w a white square in a lens, . see-through
  const SHADES = ['###########################', '##w#w########..#w#w########', '.##w#w#######..##w#w######.', '..##w#w#####....##w#w####..', '...########......#######...'];
  const bounceOut = (t) => { const n = 7.5625, d = 2.75; if (t < 1 / d) return n * t * t; if (t < 2 / d) return n * (t -= 1.5 / d) * t + 0.75; if (t < 2.5 / d) return n * (t -= 2.25 / d) * t + 0.9375; return n * (t -= 2.625 / d) * t + 0.984375; };
  Object.assign(RAS, {
    memetext(src, f, e) {
      const x = ctxOf(src), R = rectOf(src, e), size = R.h * f.size / 100, up = (t) => (f.caps === false ? String(t) : String(t).toUpperCase());
      clipTo(x, R); if (f.top) memeLines(x, up(f.top), R, size, f.color, f.stroke, true); if (f.bottom) memeLines(x, up(f.bottom), R, size, f.color, f.stroke, false); x.restore(); return src;
    },
    deepfry(src, f, e) {
      const a = f.amount, d = other(src), x = ctxOf(d), w = src.width, h = src.height, sc = f.crush === false ? 1 : 1 / (1 + a * 2.6), sw = Math.max(8, Math.round(w * sc)), sh = Math.max(8, Math.round(h * sc)), t = scratch(), tx = ctxOf(t);
      tx.drawImage(src, 0, 0, w, h, 0, 0, sw, sh);
      x.filter = 'saturate(' + (1 + a * 4) + ') contrast(' + (1 + a * 1.8) + ') brightness(' + (1 + a * 0.18) + ')'; x.imageSmoothingEnabled = !(f.crush !== false && a > 0.15); x.drawImage(t, 0, 0, sw, sh, 0, 0, w, h); x.filter = 'none'; x.imageSmoothingEnabled = true;
      x.globalCompositeOperation = 'source-atop'; x.fillStyle = 'rgba(255,120,0,' + 0.28 * a + ')'; x.fillRect(0, 0, w, h);
      if (f.noise !== false) { const pat = x.createPattern(noiseTile(), 'repeat'), s = Math.floor(e.tl * 24); x.save(); x.globalAlpha = a * 0.35; x.translate(rand(s, 1) * 160, rand(s, 2) * 160); x.fillStyle = pat; x.fillRect(-160, -160, w + 320, h + 320); x.restore(); }
      x.globalCompositeOperation = 'source-over'; return d;
    },
    vhs(src, f, e) {
      const a = f.amount, k = e.k, w = src.width, h = src.height, R = rectOf(src, e), d = other(src), x = ctxOf(d), step = Math.max(2, Math.round(2 * k)), seed = Math.floor(e.tl * 12), bandY = ((e.tl * 0.23 + rand(seed, 3) * 0.1) % 1) * h, bandH = h * (0.04 + 0.04 * a);
      for (let y = 0; y < h; y += step) { const sh = Math.min(step, h - y); let off = Math.sin(y / (40 * k) + e.tl * 5) * a * 2.2 * k; const dy = Math.abs(y - bandY); if (dy < bandH) off += (rand(seed, y | 0) - 0.3) * a * 30 * k * (1 - dy / bandH); x.drawImage(src, 0, y, w, sh, off, y, w, sh); }
      RAS.rgbsplit(d, { amount: a * 6, angle: 0, wobble: 0 }, e);
      x.globalCompositeOperation = 'source-atop'; x.fillStyle = 'rgba(0,0,0,' + (0.16 + 0.18 * a) + ')'; for (let y = R.y; y < R.y + R.h; y += 3 * k) x.fillRect(R.x, y, R.w, 1.3 * k);
      x.save(); x.globalAlpha = 0.55 * a; x.fillStyle = x.createPattern(noiseTile(), 'repeat'); x.translate(rand(seed, 9) * 160, 0); x.fillRect(-160, bandY - bandH * 0.4, w + 320, bandH * 0.8); x.restore();
      x.fillStyle = 'rgba(70,90,255,' + 0.07 * a + ')'; x.fillRect(0, 0, w, h); x.globalCompositeOperation = 'source-over';
      if (f.osd !== false) { const px = Math.max(10, R.h * 0.06); clipTo(x, R); x.font = '700 ' + px + 'px "Courier New", monospace'; x.textBaseline = 'top'; x.shadowColor = 'rgba(0,0,0,.8)'; x.shadowBlur = 3 * k; x.fillStyle = '#fff'; x.fillText('\u25B6 PLAY', R.x + R.w * 0.05, R.y + R.h * 0.06); x.restore(); }
      return d;
    },
    wasted(src, f, e) {
      const u = clamp((e.tl - f.at) / f.dur, 0, 1); if (u <= 0) return src;
      const R = rectOf(src, e), d = other(src), x = ctxOf(d); x.filter = 'grayscale(' + u + ') brightness(' + (1 - 0.3 * u) + ') contrast(' + (1 + 0.15 * u) + ')'; x.drawImage(src, 0, 0); x.filter = 'none';
      const bh = R.h * 0.2 * Math.min(1, u * 1.6), cy = R.y + R.h / 2; clipTo(x, R); x.globalAlpha = 0.72 * Math.min(1, u * 2); x.fillStyle = '#000'; x.fillRect(R.x, cy - bh / 2, R.w, bh); x.globalAlpha = Math.min(1, u * 2);
      const px = R.h * 0.15 * (0.92 + 0.08 * ease(u)); x.font = 'italic 900 ' + px + 'px "Arial Black", ' + IMPACT; x.textAlign = 'center'; x.textBaseline = 'middle'; x.lineJoin = 'round'; x.lineWidth = px * 0.06; x.strokeStyle = 'rgba(0,0,0,.6)'; x.fillStyle = f.color;
      const word = String(f.text || 'WASTED').toUpperCase(); x.strokeText(word, R.x + R.w / 2, cy + px * 0.04); x.fillText(word, R.x + R.w / 2, cy + px * 0.04); x.restore(); return d;
    },
    triggered(src, f, e) {
      const R = rectOf(src, e), d = other(src), x = ctxOf(d), s = Math.floor(e.tl * 24), j = f.amount * e.k;
      x.drawImage(src, (rand(s, 5) - 0.5) * 2 * j, (rand(s, 6) - 0.5) * 2 * j); x.globalCompositeOperation = 'source-atop'; x.fillStyle = 'rgba(255,40,40,' + (0.18 + 0.14 * rand(s, 7)) + ')'; x.fillRect(0, 0, d.width, d.height); x.globalCompositeOperation = 'source-over';
      if (f.bar !== false) { const bh = R.h * 0.14, ox = (rand(s, 8) - 0.5) * j * 0.6; clipTo(x, R); x.fillStyle = '#e11d1d'; x.fillRect(R.x + ox, R.y + R.h - bh, R.w, bh); x.fillStyle = '#fff'; x.font = '900 ' + bh * 0.62 + 'px ' + IMPACT; x.textAlign = 'center'; x.textBaseline = 'middle'; x.fillText(String(f.text || 'TRIGGERED').toUpperCase(), R.x + R.w / 2 + ox, R.y + R.h - bh / 2 + bh * 0.03); x.restore(); }
      return d;
    },
    shades(src, f, e) {
      const R = rectOf(src, e), x = ctxOf(src), t = e.tl - f.at; if (t < 0) return src;
      const cols = SHADES[0].length, px = R.w * f.size / 100 / cols, tx = R.x + R.w * f.x / 100 - px * cols / 2, ty = R.y + R.h * f.y / 100 - px * 2.5, u = clamp(t / f.dur, 0, 1), y0 = R.y - px * 7, ty2 = y0 + (ty - y0) * u;   // a straight, linear drop (no bounce)
      clipTo(x, R);
      SHADES.forEach((row, j) => { for (let i = 0; i < cols; i++) { const ch = row[i]; if (ch === '.') continue; x.fillStyle = ch === 'w' && f.shine !== false ? '#ffffff' : f.color; x.fillRect(Math.floor(tx + i * px), Math.floor(ty2 + j * px), Math.ceil(px) + 0.5, Math.ceil(px) + 0.5); } });
      x.restore(); return src;
    },
    bend(src, f, e) {
      // The layer is cut into thin strips along its length and each strip is placed on the arc with one rotation (the graphics card does the drawing), so it stays smooth while the angle is animated.
      const R = rectOf(src, e), cl = e.clip, keyed = cl && cl.kf && f === V.bendOf(cl);
      const kv = (k, def) => (keyed && V.kfList(cl, 'bend_' + k).length ? V.valueAt(cl, 'bend_' + k, e.tl) : f[k] != null ? f[k] : def);
      const ang = clamp(kv('angle', 0), -180, 180), th = Math.abs(ang) * Math.PI / 180, sg = ang < 0 ? -1 : 1; if (th < 1e-3) return src;
      const org = f.origin || 'bottom', horiz = org === 'left' || org === 'right', L = horiz ? R.w : R.h, Wd = horiz ? R.h : R.w, cx = R.x + R.w / 2, cy = R.y + R.h / 2;
      const s = clamp(kv('start', 0), 0, 99) / 100 * L, len = L - s, r = len / th, mode = f.before || 'freeze'; if (len < 1) return src;
      // the layer's own axis: u runs from the fixed side to the far side, b runs across. M turns (u, b) into canvas directions, O is where u = 0, b = 0
      const O = org === 'bottom' ? [cx, R.y + R.h] : org === 'top' ? [cx, R.y] : org === 'left' ? [R.x, cy] : [R.x + R.w, cy];
      const ea = org === 'bottom' ? [0, -1] : org === 'top' ? [0, 1] : org === 'left' ? [1, 0] : [-1, 0], eb = org === 'bottom' ? [1, 0] : org === 'top' ? [-1, 0] : org === 'left' ? [0, 1] : [0, -1];
      const d = other(src), x = ctxOf(d); x.drawImage(src, 0, 0); x.clearRect(R.x - 1, R.y - 1, R.w + 2, R.h + 2);
      // source box of the flat slice u0..u1 (canvas pixels)
      const slice = (u0, u1) => { const p1 = [O[0] + ea[0] * u0 - eb[0] * Wd / 2, O[1] + ea[1] * u0 - eb[1] * Wd / 2], p2 = [O[0] + ea[0] * u1 + eb[0] * Wd / 2, O[1] + ea[1] * u1 + eb[1] * Wd / 2]; return [Math.min(p1[0], p2[0]), Math.min(p1[1], p2[1]), Math.abs(p2[0] - p1[0]), Math.abs(p2[1] - p1[1])]; };
      x.save(); x.imageSmoothingEnabled = true;
      // the part that stays flat
      if (mode === 'freeze' && s > 0) { const b = slice(0, s + 0.6); x.drawImage(src, b[0], b[1], b[2], b[3], b[0], b[1], b[2], b[3]); }
      const strip = (u0, u1, back) => {
        const um = (u0 + u1) / 2, ph = (um - s) / r, co = Math.cos(ph), si = Math.sin(ph), opp = back && mode === 'opp';
        const c1 = co, c2 = opp ? si : -si, c3 = opp ? -si : si, c4 = co, A0 = s + (opp ? r : r) * si, B0 = opp ? -r + r * co : r - r * co;
        const q00 = c1, q01 = sg * c2, q10 = sg * c3, q11 = c4, qa = A0 - c1 * um, qb = sg * B0 - sg * c3 * um;
        // K = M Q M^T, t = O - K O + M q  (M has columns ea and eb)
        const M = [[ea[0], eb[0]], [ea[1], eb[1]]], QM = [[q00 * M[0][0] + q01 * M[0][1], q00 * M[1][0] + q01 * M[1][1]], [q10 * M[0][0] + q11 * M[0][1], q10 * M[1][0] + q11 * M[1][1]]];   // Q times M-transposed
        const K = [[M[0][0] * QM[0][0] + M[0][1] * QM[1][0], M[0][0] * QM[0][1] + M[0][1] * QM[1][1]], [M[1][0] * QM[0][0] + M[1][1] * QM[1][0], M[1][0] * QM[0][1] + M[1][1] * QM[1][1]]];
        const Mq = [M[0][0] * qa + M[0][1] * qb, M[1][0] * qa + M[1][1] * qb], tx = O[0] - (K[0][0] * O[0] + K[0][1] * O[1]) + Mq[0], ty = O[1] - (K[1][0] * O[0] + K[1][1] * O[1]) + Mq[1];
        const b = slice(Math.max(0, u0 - 0.6), Math.min(L, u1 + 0.6)); x.setTransform(K[0][0], K[1][0], K[0][1], K[1][1], tx, ty); x.drawImage(src, b[0], b[1], b[2], b[3], b[0], b[1], b[2], b[3]);
      };
      // how many strips: thin enough that the outer edge shows no gaps and the arc looks round
      const vmax = Wd / 2 + 1, step = (arc) => Math.max(L / 900, clamp(Math.min(0.7 * arc / vmax, arc * 0.024), 0.3, 6));
      for (let u = s; u < L - 1e-6;) { const u1 = Math.min(L, u + step(r)); strip(u, u1, false); u = u1; }
      if (mode !== 'freeze') for (let u = s; u > 1e-6;) { const u0 = Math.max(0, u - step(r)); strip(u0, u, true); u = u0; }
      x.restore(); return d;
    },
    bulge(src, f, e) {
      const R = rectOf(src, e), x = ctxOf(src), rx = Math.round(R.x), ry = Math.round(R.y), rw = Math.round(R.w), rh = Math.round(R.h); if (rw < 4 || rh < 4) return src;
      const id = x.getImageData(rx, ry, rw, rh), s = id.data, o = x.createImageData(rw, rh), out = o.data, amt = f.amount * (f.pulse > 0 ? 0.5 + 0.5 * Math.sin(e.tl * f.pulse * Math.PI * 2) : 1), cx = rw / 2, cy = rh / 2;
      for (let yy = 0; yy < rh; yy++) for (let xx = 0; xx < rw; xx++) {
        const nx = (xx - cx) / cx, ny = (yy - cy) / cy, r2 = nx * nx + ny * ny, i = (yy * rw + xx) * 4; let sx = xx, sy = yy;
        if (r2 < 1) { const q = 1 - amt * (1 - r2); sx = cx + nx * q * cx; sy = cy + ny * q * cy; }
        const j = (clamp(Math.round(sy), 0, rh - 1) * rw + clamp(Math.round(sx), 0, rw - 1)) * 4; out[i] = s[j]; out[i + 1] = s[j + 1]; out[i + 2] = s[j + 2]; out[i + 3] = s[j + 3];
      }
      x.putImageData(o, rx, ry); return src;
    },
    speedlines(src, f, e) {
      const R = rectOf(src, e), x = ctxOf(src), s = Math.floor(e.tl * f.speed), n = Math.round(20 + f.amount * 70), cx = R.x + R.w / 2, cy = R.y + R.h / 2, big = Math.hypot(R.w, R.h) / 2;
      clipTo(x, R); x.fillStyle = f.color;
      for (let i = 0; i < n; i++) { const a = rand(s, i * 3 + 1) * Math.PI * 2, wd = (0.004 + rand(s, i * 3 + 2) * 0.02) * (0.6 + f.amount), rin = big * (0.32 + rand(s, i * 3 + 3) * 0.3); x.globalAlpha = 0.55 + 0.4 * rand(s, i * 7 + 1); x.beginPath(); x.moveTo(cx + Math.cos(a - wd) * big * 1.05, cy + Math.sin(a - wd) * big * 1.05); x.lineTo(cx + Math.cos(a) * rin, cy + Math.sin(a) * rin); x.lineTo(cx + Math.cos(a + wd) * big * 1.05, cy + Math.sin(a + wd) * big * 1.05); x.closePath(); x.fill(); }
      x.restore(); return src;
    },
    rainbow(src, f, e) { const d = other(src), x = ctxOf(d); x.filter = 'hue-rotate(' + ((e.tl * f.speed * 360) % 360) + 'deg) saturate(' + f.sat + ')'; x.drawImage(src, 0, 0); x.filter = 'none'; return d; },
    threshold(src, f) {
      const x = ctxOf(src), d = x.getImageData(0, 0, src.width, src.height), px = d.data, [dr, dg, db] = hexRgb(f.dark), [lr, lg, lb] = hexRgb(f.light), cut = f.level * 255;
      for (let i = 0; i < px.length; i += 4) { if (!px[i + 3]) continue; const l = px[i] * 0.299 + px[i + 1] * 0.587 + px[i + 2] * 0.114, hi = l >= cut; px[i] = hi ? lr : dr; px[i + 1] = hi ? lg : dg; px[i + 2] = hi ? lb : db; }
      x.putImageData(d, 0, 0); return src;
    },
    emojirain(src, f, e) {
      const R = rectOf(src, e), x = ctxOf(src), list = glyphs(f.emoji || '\u{1F602}'); if (!list.length) return src;
      const size = R.h * f.size / 100, n = Math.round(f.count); clipTo(x, R); x.textAlign = 'center'; x.textBaseline = 'middle'; x.font = size + 'px "Apple Color Emoji","Segoe UI Emoji","Noto Color Emoji",sans-serif';
      for (let i = 0; i < n; i++) {
        const ph = rand(i, 11), sp = f.speed * (0.3 + rand(i, 12) * 0.7) * 0.12, px = R.x + rand(i, 13) * R.w; let py;
        if (f.mode === 'rise') py = R.y + R.h + size - ((ph + e.tl * sp) % 1) * (R.h + size * 2); else if (f.mode === 'bounce') py = R.y + R.h - size / 2 - Math.abs(Math.sin((e.tl * sp * 6 + ph * 6))) * R.h * (0.3 + rand(i, 14) * 0.6); else py = R.y + ((ph + e.tl * sp) % 1) * (R.h + size * 2) - size;
        x.save(); x.translate(px, py); x.rotate(Math.sin(e.tl * 2 + i) * 0.4); x.fillText(list[i % list.length], 0, 0); x.restore();
      }
      x.restore(); return src;
    },
    censor(src, f, e) {
      const R = rectOf(src, e), x = ctxOf(src), bw = R.w * f.w / 100, bh = R.h * f.h / 100, bx = R.x + R.w * f.x / 100 - bw / 2, by = R.y + R.h * f.y / 100 - bh / 2;
      if (f.style === 'pixel') { const cell = Math.max(3, bh / 4), sw = Math.max(1, Math.ceil(bw / cell)), sh = Math.max(1, Math.ceil(bh / cell)), t = scratch(), tx = ctxOf(t); tx.drawImage(src, bx, by, bw, bh, 0, 0, sw, sh); x.save(); x.imageSmoothingEnabled = false; x.beginPath(); x.rect(bx, by, bw, bh); x.clip(); x.drawImage(t, 0, 0, sw, sh, bx, by, sw * cell, sh * cell); x.restore(); }
      else { x.fillStyle = '#000'; x.fillRect(bx, by, bw, bh); }
      return src;
    }
  });
  // how far past the clip's own edge an effect can paint (so the picture has room for it)
  const room = (f) => f.type === 'glow' ? f.radius * 2 : f.type === 'shadow' ? Math.abs(f.x) + Math.abs(f.y) + f.blur * 2 : f.type === 'outline' ? f.width * 2 : f.type === 'rgbsplit' ? f.amount + (f.wobble || 0) + 4 : f.type === 'wave' ? f.amp + 4 : 0;

  // ---------- the two effects that draw last ----------
  const ease = (t) => 1 - Math.pow(1 - t, 3);
  function explode(c, pic, f, e) {
    const u = (e.tl - f.at) / f.dur, W = e.W, H = e.H, k = e.k, cols = Math.max(4, Math.round(f.cols)), rows = Math.max(2, Math.round(cols * H / W)), tw = pic.width / cols, th = pic.height / rows, inMode = f.mode === 'in';
    if (u <= 0 && !inMode) return 'whole';
    if (u >= 1) return inMode ? 'whole' : 'gone';   // done: pieces gone (blow apart) or the clip is whole again (come together)
    const p = inMode ? 1 - ease(u) : ease(u), ga = c.globalAlpha;
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
      const dx = ((i + 0.5) * tw - pic.width / 2) / k, dy = ((j + 0.5) * th - pic.height / 2) / k, len = Math.hypot(dx, dy) || 1, r1 = rand(i + 11, j + 5), r2 = rand(i + 31, j + 17), r3 = rand(i + 47, j + 61);
      const spd = f.power * Math.max(W, H) * (0.35 + r1 * 0.85), vx = dx / len * spd + (r2 - 0.5) * W * 0.3, vy = dy / len * spd + (r3 - 0.7) * H * 0.3;
      const x = dx + vx * p, y = dy + vy * p + f.gravity * H * 0.9 * p * p, rot = (r2 - 0.5) * 9 * f.spin * p, a = inMode ? clamp(u / 0.5, 0, 1) : 1 - clamp((u - 0.5) / 0.5, 0, 1), s = 1 - 0.55 * p * r3;
      c.save(); c.globalAlpha = ga * a; c.translate(x, y); c.rotate(rot); c.scale(s, s); c.drawImage(pic, i * tw, j * th, tw, th, -tw / 2 / k - 0.4, -th / 2 / k - 0.4, tw / k + 0.8, th / k + 0.8); c.restore();
    }
    c.globalAlpha = ga;
    const mid = inMode ? 1 - u : u;
    if (f.flash && mid < 0.28) { const a = (1 - mid / 0.28), g = c.createRadialGradient(0, 0, 0, 0, 0, Math.max(W, H) * 0.7); g.addColorStop(0, 'rgba(255,255,255,' + 0.95 * a + ')'); g.addColorStop(0.35, 'rgba(255,190,110,' + 0.6 * a + ')'); g.addColorStop(1, 'rgba(255,120,30,0)'); c.save(); c.globalCompositeOperation = 'lighter'; c.fillStyle = g; c.beginPath(); c.arc(0, 0, Math.max(W, H) * 0.7, 0, Math.PI * 2); c.fill(); c.restore(); }
    if (f.shock && mid < 0.6) { const q = mid / 0.6; c.save(); c.globalAlpha = ga * (1 - q); c.lineWidth = 3 + 16 * (1 - q); c.strokeStyle = '#ffffff'; c.beginPath(); c.arc(0, 0, ease(q) * Math.max(W, H) * 0.85, 0, Math.PI * 2); c.stroke(); c.lineWidth = 2; c.strokeStyle = '#22d3ee'; c.beginPath(); c.arc(0, 0, ease(q) * Math.max(W, H) * 0.75, 0, Math.PI * 2); c.stroke(); c.restore(); }
    return 'pieces';
  }


  // ---------- Explosion: a procedural fireball. Hundreds of soft flame sprites fly out of the middle (as radial streaks at first, then rising flames), with a hot core, a flame ring and a shock ring ----------
  const FIRE_COLORS = [[255, 238, 160], [255, 222, 110], [255, 200, 70], [255, 158, 38], [255, 118, 24], [245, 112, 28], [228, 88, 24], [196, 72, 24], [150, 62, 28], [110, 52, 34]];
  let flames = null;
  // wispy flame puffs: 3 irregular shapes for each color of the ramp (a few soft blobs piled up, so no two flames look like perfect circles)
  const flameSprites = () => {
    if (flames) return flames; flames = [];
    FIRE_COLORS.forEach(([r, g, b], ci) => {
      const row = [];
      for (let v = 0; v < 3; v++) {
        const cv = document.createElement('canvas'); cv.width = cv.height = 64; const x = cv.getContext('2d');
        for (let n = 0; n < 5; n++) { const ox = 32 + (rand(ci * 7 + v, n * 3 + 1) - 0.5) * 22, oy = 32 + (rand(ci * 7 + v, n * 3 + 2) - 0.5) * 30, rad = 11 + rand(ci * 7 + v, n * 3 + 3) * 16, gr = x.createRadialGradient(ox, oy, 0, ox, oy, rad); gr.addColorStop(0, 'rgba(' + r + ',' + g + ',' + b + ',.85)'); gr.addColorStop(0.5, 'rgba(' + r + ',' + g + ',' + b + ',.35)'); gr.addColorStop(1, 'rgba(' + r + ',' + g + ',' + b + ',0)'); x.fillStyle = gr; x.fillRect(0, 0, 64, 64); }
        row.push(cv);
      }
      flames.push(row);
    });
    return flames;
  };
  const blastAt = (f, tl) => { if (!f.repeat) return f.at; const every = Math.max(0.2, f.every || 3), t0 = tl - f.at; if (t0 < 0) return f.at; const cap = f.times > 0 ? f.times - 1 : Infinity; return f.at + Math.min(Math.floor(t0 / every), cap) * every; };
  // Shake in bursts: how strong the shake is right now (0 to 1) and which burst it is. Without bursts it is always 1.
  const shakeEnv = (f, tl) => {
    if (!f.bursts) return [1, 0];
    const every = Math.max(0.1, f.every || 2), len = Math.min(Math.max(0.05, f.len || 0.5), every), t0 = tl - (f.at || 0); if (t0 < 0) return [0, 0];
    const n = Math.floor(t0 / every), ph = t0 - n * every; if ((f.times > 0 && n >= f.times) || ph >= len) return [0, n];
    return [f.ease === false ? 1 : Math.pow(Math.sin(Math.PI * ph / len), 0.7), n];
  };
  V.shakeEnv = shakeEnv;
  const fireShake = (f, tl) => { const a = tl - blastAt(f, tl), sh = f.shake == null ? 8 : f.shake; if (a < 0 || a > 0.55 || !sh) return [0, 0]; const q = 1 - a / 0.55, s = Math.floor(a * 40); return [(rand(s, 31) - 0.5) * 2 * sh * q, (rand(s, 37) - 0.5) * 2 * sh * q]; };
  let fireCv = null;
  // one explosion, or a repeating one: every cycle is its own blast with its own look, and a slow one can still be burning when the next starts
  function fireball(c, f, env) {
    if (!f.repeat) return fireOnce(c, f, env, f.at, f.seed == null ? 7 : f.seed);
    const every = Math.max(0.2, f.every || 3), t0 = env.tl - f.at, dur = f.dur || 2.4; if (t0 < 0) return;
    const cap = f.times > 0 ? f.times - 1 : Infinity, last = Math.min(Math.floor(t0 / every), cap), first = Math.max(0, Math.ceil((t0 - dur - 0.5) / every));
    for (let n = first; n <= last; n++) fireOnce(c, f, env, f.at + n * every, (f.seed == null ? 7 : f.seed) + n * 3);
  }
  function fireOnce(c, f, env, at, seed) {
    const tl = env.tl, dur = f.dur || 2.4, a0 = tl - at; if (a0 < 0 || a0 > dur + 0.5) return;
    const U = Math.max(env.sz.w, env.sz.h) * (f.power == null ? 1 : f.power), inten = f.intensity == null ? 1 : f.intensity, spr = flameSprites(), ga = c.globalAlpha, ts = dur / 2.4, N = 4200;
    // the fire is painted small (512 px across) and scaled up once: it keeps every frame fast
    const SIDE = 640, R = U * 1.2, res = (R * 2) / SIDE; if (!fireCv) { fireCv = document.createElement('canvas'); fireCv.width = fireCv.height = SIDE; }
    const x = fireCv.getContext('2d'); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.clearRect(0, 0, SIDE, SIDE); x.setTransform(1 / res, 0, 0, 1 / res, SIDE / 2, SIDE / 2);
    const RINGS = f.twin === false ? 1 : Math.max(1, Math.min(5, Math.round(f.rings == null ? 3 : f.rings))), per = Math.floor(N / RINGS);
    for (let pass = 0; pass < 2; pass++) {
      x.globalCompositeOperation = pass === 0 ? 'lighter' : 'source-over';
      for (let j = 0; j < RINGS; j++) for (let n = 0; n < per; n++) {
        const i = j * per + n, r1 = rand(i * 5 + 1, seed), r2 = rand(i * 5 + 2, seed), r3 = rand(i * 5 + 3, seed), r4 = rand(i * 5 + 4, seed), r5 = rand(i * 5 + 5, seed);
        // ring j starts a little after the one before it. Its flames sit in a band just behind the front of the ring, which grows outward and slows down
        const age = a0 - j * 0.17 * ts - r3 * 0.05 * ts, L = (1.0 + 1.1 * r4) * ts * (r2 < 0.62 ? 1 : 1.35); if (age < 0 || age > L) continue;
        const q = age / L, hot = q < 0.22; if ((pass === 0) !== hot) continue;
        const front = U * (1.05 - j * 0.07) * (1 - Math.exp(-3.4 * age / ts)), tb = r2 < 0.62 ? 0.2 * r2 / 0.62 : 0.2 + 0.72 * (r2 - 0.62) / 0.38, rho = front * (1 - tb);   // most flames hug the front of the ring, the rest trail behind it
        const th = r1 * Math.PI * 2 + Math.sin(age * 3 + r5 * 9) * 0.1, settle = age / (age + 0.25), wob = Math.sin(age * 8 + r5 * 21) * U * 0.03 * settle, rise = age * age * U * 0.09 / ts;
        const px = Math.cos(th) * rho + wob, py = Math.sin(th) * rho * 0.97 - rise + Math.cos(age * 6 + r5 * 13) * U * 0.02 * settle;
        const size = U * (0.016 + 0.05 * r5) * (0.75 + Math.min(1, age / 0.3) * 0.45), early = age < 0.55 * ts, streak = early ? 1 + 4.2 * (1 - age / (0.55 * ts)) : 1;
        const A = Math.min(1, age / 0.035) * Math.pow(1 - q, 1.0) * inten * Math.pow(0.86, j) * (0.6 + 0.4 * r4) * (hot ? 0.05 : 1.15); if (A < 0.01) continue;
        x.globalAlpha = Math.min(0.92, A); x.save(); x.translate(px, py); if (early) x.rotate(th); else x.rotate((r1 - 0.5) * 0.5);
        const sp = spr[Math.min(9, Math.floor(Math.pow(q, 1.3) * 9.9))][Math.floor(r5 * 99) % 3], w = size * 2 * streak, h = size * 2 * (early ? 1 : 1.6);
        x.drawImage(sp, -w / 2, -h / 2, w, h); x.restore();
      }
    }
    x.globalCompositeOperation = 'lighter'; x.globalAlpha = 1;
    // a small hot core in the first moments, and a thin ring of flame
    if (f.flash !== false && a0 < 0.28) { const q = a0 / 0.28, rad = U * (0.05 + 0.22 * (1 - Math.pow(1 - q, 3))), gr = x.createRadialGradient(0, 0, 0, 0, 0, rad); gr.addColorStop(0, 'rgba(255,245,190,' + 0.5 * (1 - q) + ')'); gr.addColorStop(0.5, 'rgba(255,190,70,' + 0.3 * (1 - q) + ')'); gr.addColorStop(1, 'rgba(255,110,20,0)'); x.fillStyle = gr; x.beginPath(); x.arc(0, 0, rad, 0, Math.PI * 2); x.fill(); }
    for (let j = 0; j < RINGS; j++) { const age = a0 - j * 0.17 * ts; if (age < 0 || age > 1.1 * ts) continue; const q = age / (1.1 * ts), rad = U * (1.05 - j * 0.07) * (1 - Math.exp(-3.4 * age / ts)), gr = x.createRadialGradient(0, 0, Math.max(0, rad * 0.62), 0, 0, rad * 1.04); gr.addColorStop(0, 'rgba(255,170,40,0)'); gr.addColorStop(0.7, 'rgba(255,205,90,' + Math.min(1, 0.55 * (1 - q) * inten * Math.pow(0.86, j)) + ')'); gr.addColorStop(1, 'rgba(255,90,10,0)'); x.fillStyle = gr; x.beginPath(); x.arc(0, 0, rad * 1.04, 0, Math.PI * 2); x.fill(); }
    if (f.shock !== false && a0 < 0.5) { const q = a0 / 0.5; x.globalCompositeOperation = 'source-over'; x.globalAlpha = (1 - q) * 0.6; x.lineWidth = 2 + 8 * (1 - q); x.strokeStyle = 'rgba(255,238,205,1)'; x.beginPath(); x.arc(0, 0, U * (0.12 + 1.1 * (1 - Math.pow(1 - q, 3))), 0, Math.PI * 2); x.stroke(); }
    x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over';
    c.save(); c.globalAlpha = ga; c.drawImage(fireCv, -R, -R, R * 2, R * 2); c.restore();
  }


  // paint something (fn) only where the object's own picture is solid, so it never lands on the empty screen around it
  let overCv = null;
  function overObject(c, pic, env, fn) {
    const m = overCv || (overCv = document.createElement('canvas')); if (m.width !== pic.width || m.height !== pic.height) { m.width = pic.width; m.height = pic.height; }
    const x = m.getContext('2d'); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.clearRect(0, 0, m.width, m.height);
    x.setTransform(env.k, 0, 0, env.k, pic.width / 2, pic.height / 2); fn(x);
    x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'destination-in'; x.drawImage(pic, 0, 0); x.globalCompositeOperation = 'source-over';
    c.drawImage(m, 0, 0, m.width, m.height, -env.W / 2, -env.H / 2, env.W, env.H);
  }

  // ---------- Lightning Flash: a bright flash plus jagged, branching bolts that shoot out from the middle, then flicker back a few times ----------
  const hexRGB = (h) => { const m = /^#?([0-9a-f]{6})$/i.exec(h || ''); const n = m ? parseInt(m[1], 16) : 0x9fd4ff; return [(n >> 16) & 255, (n >> 8) & 255, n & 255]; };
  const toWhite = (rgb, t) => rgb.map((v) => Math.round(v + (255 - v) * t));
  // one bolt (and the little branches off it) as lists of points
  function boltPaths(out, x, y, ang, len, depth, seed, id) {
    const n = 14, step = len / n, pts = [[x, y]]; let a = ang;
    for (let i = 1; i <= n; i++) {
      a = ang + (a - ang) * 0.55 + (rand(id * 31 + i, seed) - 0.5) * 1.1;
      x += Math.cos(a) * step; y += Math.sin(a) * step; pts.push([x, y]);
      if (depth < 2 && i > 2 && i < n - 1 && rand(id * 53 + i, seed + 5) < 0.17) boltPaths(out, x, y, a + (rand(id * 7 + i, seed + 9) < 0.5 ? -1 : 1) * (0.45 + rand(id * 11 + i, seed + 2) * 0.6), len * (0.3 + rand(id * 13 + i, seed + 3) * 0.3) * (1 - i / n * 0.5), depth + 1, seed, id * 3 + i + 1);
    }
    out.push({ pts, depth });
  }
  function strike(c, f, rgb, U, W, H, age, ts, seed) {
    const grow = Math.min(1, age / (0.08 * ts)), fade = Math.exp(-Math.max(0, age - 0.08 * ts) * 6 / ts), inten = f.intensity == null ? 1 : f.intensity;
    if (fade < 0.01) return;
    c.save(); c.globalCompositeOperation = 'lighter';
    // the flash itself: the whole object lights up in the color, with a white-hot middle
    if (f.flash !== false) {
      c.fillStyle = 'rgba(' + rgb.join(',') + ',' + Math.min(0.7, 0.45 * fade * inten) + ')'; c.fillRect(-W / 2, -H / 2, W, H);
      const g = c.createRadialGradient(0, 0, 0, 0, 0, U * 0.9); g.addColorStop(0, 'rgba(255,255,255,' + Math.min(1, 0.95 * fade * inten) + ')'); g.addColorStop(0.3, 'rgba(' + toWhite(rgb, 0.5).join(',') + ',' + Math.min(1, 0.55 * fade * inten) + ')'); g.addColorStop(1, 'rgba(' + rgb.join(',') + ',0)');
      c.fillStyle = g; c.fillRect(-W / 2, -H / 2, W, H);
    }
    const nb = Math.max(1, Math.round(f.bolts == null ? 9 : f.bolts)), paths = [];
    for (let i = 0; i < nb; i++) boltPaths(paths, 0, 0, (i / nb) * Math.PI * 2 + (rand(i + 3, seed) - 0.5) * 0.9, U * (0.5 + 0.6 * rand(i + 40, seed)), 0, seed, i + 1);
    c.lineCap = 'round'; c.lineJoin = 'round';
    [[U * 0.034, 0.16, rgb], [U * 0.013, 0.5, toWhite(rgb, 0.35)], [U * 0.0045, 1, [255, 255, 255]]].forEach(([w, al, col]) => {
      c.strokeStyle = 'rgba(' + col.join(',') + ',' + Math.min(1, al * fade * inten) + ')';
      paths.forEach((p) => { const cnt = Math.max(2, Math.ceil(p.pts.length * grow)); c.lineWidth = w * (p.depth ? 0.55 : 1); c.beginPath(); c.moveTo(p.pts[0][0], p.pts[0][1]); for (let i = 1; i < cnt; i++) c.lineTo(p.pts[i][0], p.pts[i][1]); c.stroke(); });
    });
    if (f.shock !== false && age < 0.45 * ts) { const q = age / (0.45 * ts); c.globalCompositeOperation = 'source-over'; c.globalAlpha = (1 - q) * 0.7 * Math.min(1, inten); c.lineWidth = 2 + 7 * (1 - q); c.strokeStyle = 'rgb(' + toWhite(rgb, 0.7).join(',') + ')'; c.beginPath(); c.arc(0, 0, U * 1.05 * (1 - Math.pow(1 - q, 3)), 0, Math.PI * 2); c.stroke(); }
    c.restore();
  }
  function lightningOnce(c, f, env, at, seed) {
    const a0 = env.tl - at, dur = f.dur || 1, ts = dur / 1; if (a0 < 0 || a0 > dur + 0.3) return;
    const U = Math.max(env.sz.w, env.sz.h) * (f.power == null ? 1 : f.power), rgb = hexRGB(f.color), fl = Math.max(0, Math.min(5, Math.round(f.flicker == null ? 2 : f.flicker))), offs = [0, 0.13, 0.29, 0.5, 0.74, 1.0];
    for (let s = 0; s <= fl; s++) { const t = offs[s] * ts * 0.7, age = a0 - t; if (age < 0 || t > dur) continue; strike(c, f, rgb, U * (s ? 0.9 - s * 0.05 : 1), env.W, env.H, age, ts, seed * 17 + s * 5); }
  }
  function lightning(c, f, env) {
    const seed = f.seed == null ? 7 : f.seed;
    if (!f.repeat) return lightningOnce(c, f, env, f.at, seed);
    const every = Math.max(0.2, f.every || 3), t0 = env.tl - f.at, dur = f.dur || 1; if (t0 < 0) return;
    const cap = f.times > 0 ? f.times - 1 : Infinity, last = Math.min(Math.floor(t0 / every), cap), first = Math.max(0, Math.ceil((t0 - dur - 0.3) / every));
    for (let n = first; n <= last; n++) lightningOnce(c, f, env, f.at + n * every, seed + n * 3);
  }

  // How far a Bend can push the picture past the clip's own box. Worked out from the biggest angle it will ever have (the keyframes too), rounded up, so the working canvas does not change size from frame to frame.
  const bendRoom = (f, clip, sz) => {
    let mx = Math.abs(f.angle || 0); if (clip && clip.kf && f === V.bendOf(clip)) V.kfList(clip, 'bend_angle').forEach((k) => { mx = Math.max(mx, Math.abs(k.v)); });
    if (mx < 0.5) return 0;
    const org = f.origin || 'bottom', horiz = org === 'left' || org === 'right', L = horiz ? sz.w : sz.h, Wd = horiz ? sz.h : sz.w, th = Math.min(180, mx) * Math.PI / 180; let out = 0;
    [0, 0.25, 0.5, 0.75].forEach((st) => {
      const s = st * L, r = (L - s) / th, modes = f.before === 'freeze' || !f.before ? ['freeze'] : [f.before];
      for (let i = 0; i <= 24; i++) for (let j = 0; j <= 2; j++) for (const sg of [1, -1]) {
        const u = L * i / 24, v = (j / 2 - 0.5) * Wd; let a, b;
        if (u >= s) { const q = (u - s) / r, k = r - v; a = s + k * Math.sin(q); b = r - k * Math.cos(q); }
        else if (modes[0] === 'same') { const q = (s - u) / r, k = r - v; a = s - k * Math.sin(q); b = r - k * Math.cos(q); }
        else if (modes[0] === 'opp') { const q = (s - u) / r, k = r + v; a = s - k * Math.sin(q); b = -r + k * Math.cos(q); }
        else { a = u; b = v; }
        b *= sg; out = Math.max(out, a - L, -a, Math.abs(b) - Wd / 2);
      }
    });
    return Math.min(900, Math.ceil(out / 64) * 64);
  };

  // ---------- camera layers: the same effects, but they act on the whole picture. Each layer has a start and a length (0 = until the end) ----------
  const CAM_NO = { cutout: 1, chroma: 1, censor: 1, shades: 1, memetext: 1, outline: 1, shadow: 1 };
  V.camFxTypes = () => V.FX_ORDER.filter((t) => V.FX[t] && !CAM_NO[t] && !V.FX[t].pts && !V.FX[t].pick);
  V.camLayerNew = (type) => { const f = V.fxNew(type, { dur: 3 }); f.start = 0; f.len = 0; return f; };
  V.camLayersAt = (T) => { const c = V.proj.camera; if (!c || c.on === false || !c.layers) return []; return c.layers.filter((f) => f.on !== false && V.FX[f.type] && T >= (f.start || 0) && (!f.len || T < f.start + f.len)); };
  let layA = null, layB = null;
  // runs every active camera layer over the finished picture src (a canvas the size of the frame) and returns the canvas holding the result
  V.camFxRun = (src, T, list) => {
    const P = V.proj; if (!layA) { layA = document.createElement('canvas'); layB = document.createElement('canvas'); }
    [layA, layB].forEach((c) => { if (c.width !== P.w || c.height !== P.h) { c.width = P.w; c.height = P.h; } });
    let from = src, to = layA;
    list.forEach((f) => {
      const x = to.getContext('2d'); x.setTransform(1, 0, 0, 1, 0, 0); x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.filter = 'none'; x.clearRect(0, 0, to.width, to.height);
      x.translate(P.w / 2, P.h / 2);
      V.fxDraw(x, { id: 'camera', start: f.start || 0, dur: f.len || 1e6, fxs: [f] }, { tl: T - (f.start || 0) }, { w: P.w, h: P.h }, (p) => { p.drawImage(from, -P.w / 2, -P.h / 2); }, [f]);
      from = to; to = from === layA ? layB : layA;
    });
    return from;
  };

  // ---------- Hop: the curve, height and tilt come from a keyframed project (jump.vida): a 0.48 s cycle that shoots up, hangs, and drops fast ----------
  const HOPCURVE = { period: 1, amp: 1, rx1: 0.09, ry1: 0.21, rx2: 0.16, ry2: 1, fx1: 0.69, fy1: 0, fx2: 1, fy2: 1 };
  const hop = (c, f, st, sz) => {
    const t0 = st.tl - (f.at || 0); if (t0 < 0) return;
    const T = 1 / Math.max(0.3, f.unit === 'sec' ? f.speed : f.bpm / 60), n = Math.floor(t0 / T), q = t0 / T - n; if (f.times > 0 && n >= f.times) return;
    const up = V.EASE_TYPES.cyclic.fn(q, Object.assign({}, HOPCURVE, { peak: clamp(f.rise / 100, 0.1, 0.9) }));
    let tilt = -f.tilt * Math.cos(Math.PI * t0 / T);   // one full rock every two hops
    if (f.at > 0 && n === 0) tilt *= ease(Math.min(1, q * 2));                    // a late start leans in from upright
    if (f.times > 0 && n === f.times - 1) tilt *= 1 - ease(clamp(q * 2 - 1, 0, 1));   // and the last hop lands upright
    // c already carries the clip's rotation and scale: undo them, so the hop goes up on the screen and a stretched clip tilts without slanting
    const sc = st.sc == null ? 1 : st.sc, X = sc * (st.sx == null ? 1 : st.sx), Y = sc * (st.sy == null ? 1 : st.sy); if (!X || !Y) return;
    const r = (st.rot || 0) * Math.PI / 180;
    c.scale(1 / X, 1 / Y); c.rotate(-r); c.translate(0, -up * f.height / 100 * sz.h * Math.abs(Y)); c.rotate(r + tilt * Math.PI / 180); c.scale(X, Y);
  };

  // ---------- drawing a clip that has effects ----------
  V.fxDraw = (c, clip, st, sz, paint, list) => {
    const tl = st.tl, ex = list.filter((f) => f.type === 'shatter').pop(), fire = list.filter((f) => f.type === 'explosion').pop(), bolt = list.filter((f) => f.type === 'lightning').pop(), sh = list.filter((f) => f.type === 'shake').pop();
    let pad = Math.max(30, Math.round(Math.max(sz.w, sz.h) * 0.08)); let hasBend = false; list.forEach((f) => { if (f.type === 'bend') { hasBend = true; pad += bendRoom(f, clip, sz); } else pad += room(f); }); pad = Math.min(pad, hasBend ? 900 : 500);
    const W = Math.ceil(sz.w + pad * 2), H = Math.ceil(sz.h + pad * 2), k = Math.min(1, 1600 / Math.max(W, H));
    sizeSlots(Math.ceil(W * k), Math.ceil(H * k));
    let pic = slots[0], x = wipe(pic); x.setTransform(k, 0, 0, k, pic.width / 2, pic.height / 2); paint(x); x.setTransform(1, 0, 0, 1, 0, 0);
    const env = { k, W, H, sz, tl, clip };
    for (const f of list) { if (f.type === 'shatter' || f.type === 'explosion' || f.type === 'lightning' || f.type === 'shake' || f.type === 'punch' || f.type === 'spin' || f.type === 'hop' || f.type === 'wiggle' || f.type === 'flip') continue; const fn = RAS[f.type]; if (fn) pic = fn(pic, f, env) || pic; }
    c.save();
    if (sh) { const [env, burst] = shakeEnv(sh, tl), amt = sh.amount * env, s = Math.floor(tl * sh.speed) + burst * 101, t = tl * sh.speed + burst * 101; if (amt > 0) c.translate((rand(s, 3) * (1 - (t - s)) + rand(s + 1, 3) * (t - s) - 0.5) * 2 * amt, (rand(s, 9) * (1 - (t - s)) + rand(s + 1, 9) * (t - s) - 0.5) * 2 * amt); }
    const shk = fire || bolt; if (shk) { const [fx, fy] = fireShake(shk, tl); c.translate(fx, fy); }
    list.forEach((f) => { if (f.type === 'hop') hop(c, f, st, sz); });   // first, so the hop stays straight up whatever the other effects do
    // meme effects that move the whole clip: Zoom Punch (a quick crash zoom that eases back) and Dizzy Spin
    list.forEach((f) => {
      if (f.type === 'punch') { const every = Math.max(0.1, f.unit === 'sec' || f.bpm == null ? (f.every || 0.5) : 60 / f.bpm), t0 = tl - f.at; if (t0 >= 0) { const n = f.repeat ? Math.floor(t0 / every) : 0, u = (t0 - n * every) / Math.max(0.05, f.dur); if (u >= 0 && u <= 1) { const env2 = u < 0.15 ? u / 0.15 : 1 - ease((u - 0.15) / 0.85); const z = 1 + (f.amount - 1) * env2; c.scale(z, z); } } }
      else if (f.type === 'wiggle') {
        // Measured from a video made in Alight Motion: every bounce has a slow, soft swell from tall to wide, then a quick pop back to tall with a small hop up. wide = 1.48 wide and 0.56 high, tall = 0.85 wide and 1.14 high (at Squash and stretch 1)
        const t0 = tl - (f.at || 0);
        if (t0 >= 0) {
          const T = 1 / Math.max(0.3, f.unit === 'sec' || f.bpm == null ? f.speed : f.bpm / 60), a = f.amount,   // older projects stored bounces per second in speed
             popP = clamp((f.pop == null ? 29 : f.pop) / 100, 0.08, 0.6), cyc = Math.floor(t0 / T), q0 = (t0 - cyc * T) / T, rev = !!f.reverse, q = rev ? 1 - q0 : q0;   // Reverse plays each bounce backwards: a slow stretch up, then a quick drop down. Where the clip sits does not change.
          if (!(f.times > 0 && cyc >= f.times)) {
            const sm = (x) => x * x * (3 - 2 * x), soft = (x, k) => (1 - k) * x + k * sm(x), wide = [1 + 0.48 * a, 1 - 0.44 * a], tall = [1 - 0.15 * a, 1 + 0.14 * a], hopPx = (f.hop || 0) / 100 * sz.h, sinkPx = (f.sink || 0) / 100 * sz.h;
            let sx, sy, dy = 0;
            if (q < popP) { const u = soft(q / popP, 1), from = cyc === 0 && !rev ? [1, 1] : wide; sx = from[0] + (tall[0] - from[0]) * u; sy = from[1] + (tall[1] - from[1]) * u; }
            else { const u = soft((q - popP) / (1 - popP), 0.8); const st = cyc === 0 && rev ? [1, 1] : wide; sx = tall[0] + (st[0] - tall[0]) * u; sy = tall[1] + (st[1] - tall[1]) * u; dy = sinkPx * Math.sin(Math.PI * (q - popP) / (1 - popP)); }
            const lead = 0.06, w = (q + lead) / (popP + lead); if (w >= 0 && w <= 1) dy -= hopPx * Math.sin(Math.PI * w); else if (q > 1 - lead) dy -= hopPx * Math.sin(Math.PI * (q - 1 + lead) / (popP + lead));
            const foot = f.anchor === 'center' ? 0 : sz.h / 2; c.translate(0, foot + dy); c.scale(sx, sy); c.translate(0, -foot);
          }
        }
      }
      else if (f.type === 'flip') {
        // the width goes 1 -> -1 (or back) around the middle, easing in and out; the clip is edge-on for a moment halfway
        const D = 1 / Math.max(0.1, f.unit === 'sec' || f.bpm == null ? (f.speed || 1.5) : f.bpm / 60), gap = f.repeat === false ? 1e9 : Math.max(0, f.wait == null ? 0.5 : f.wait), per = D + gap, t0 = tl - (f.at || 0);
        if (t0 >= 0) {
          const n = Math.floor(t0 / per), q = Math.min(1, (t0 - n * per) / D), done = f.times > 0 ? Math.min(n, f.times) : n;
          if (!(f.times > 0 && n >= f.times)) { const e = q < 0.5 ? 2 * q * q : 1 - Math.pow(-2 * q + 2, 2) / 2; c.scale(((done % 2) ? -1 : 1) * (1 - 2 * e), 1); }   // the sign of the scale is what flips the picture
          else c.scale((f.times % 2) ? -1 : 1, 1);
        }
      }
      else if (f.type === 'spin') c.rotate(f.wobble ? Math.sin(tl * f.speed * Math.PI * 2) * f.angle * Math.PI / 180 : tl * f.speed * Math.PI * 2);
    });
    let whole = true; if (ex) whole = explode(c, pic, ex, env) === 'whole';
    if (whole) c.drawImage(pic, 0, 0, pic.width, pic.height, -W / 2, -H / 2, W, H);
    // Explosion and Lightning Flash stay on the object (its own shape) unless "keep it on the object" is off; on the Camera the object is the whole picture
    const onObj = (f) => f.inside !== false && clip.id !== 'camera';
    if (fire) { if (onObj(fire)) overObject(c, pic, env, (x) => fireball(x, fire, env)); else fireball(c, fire, env); }
    if (bolt) { if (onObj(bolt)) overObject(c, pic, env, (x) => lightning(x, bolt, env)); else lightning(c, bolt, env); }
    c.restore();
  };
})();
