/* NWSS: the style language of Nextweb, CSS made friendly. No braces, no semicolons, no units to remember: words like "big", "soft" and "round"
   mean the right thing. It also has the power tools of bigger style languages:

     $cyan: #30d3e5                       a variable
     mixin gel(fill, edge, ink):          a reusable bundle of styles with parts you fill in
       background: gradient down $fill to clear
       border: 2 $edge
       color: $ink
       shadow: 0 3 6 rgba(0,0,0,.06), inset 0 1 1 rgba(255,255,255,.4)
     chip.bubble:
       use gel(#30d3e5, #26a3b1, #043e44)
       before:                            a pretend element drawn inside
         position: absolute
         ...
       hover:
         lift: 1
     keyframes pulse:                     an animation
       from:
         opacity: 1
       to:
         opacity: .5

   NWSS.compile(text) gives { css, problems }. Only known styles and checked values become CSS, so a stylesheet can never load anything
   or run anything (no url(), no @import, no scripts). NWSS.inline({color: "red"}) checks styles for one element. Uncopyright. */
(function (root) {
  'use strict';
  var SIZE = { tiny: '12px', small: '14px', normal: '16px', medium: '18px', big: '22px', large: '30px', huge: '46px', giant: '68px' };
  var SPACE = { none: '0', tiny: '4px', small: '8px', medium: '16px', big: '24px', large: '32px', huge: '56px', giant: '88px' };
  var ROUND = { none: '0', small: '6px', medium: '12px', big: '24px', round: '999px', full: '999px', circle: '50%' };
  var SHADOW = { none: 'none', soft: '0 4px 14px rgba(0,0,0,.18)', medium: '0 8px 24px rgba(0,0,0,.28)', big: '0 16px 44px rgba(0,0,0,.4)', glow: '0 0 26px var(--accent)' };
  var THEMEC = { accent: 'var(--accent)', 'accent2': 'var(--accent2)', text: 'var(--text)', dim: 'var(--dim)', panel: 'var(--panel)', background: 'var(--bg)', line: 'var(--line)' };
  var FRIEND = { sky: '#38bdf8', ocean: '#0ea5e9', mint: '#34d399', peach: '#fdba74', lavender: '#c4b5fd', coral: '#fb7185', sand: '#e7d9b8', sun: '#fbbf24', night: '#0f172a', snow: '#f8fafc', slate: '#475569', rose: '#f43f5e', lime: '#a3e635', plum: '#7e22ce' };
  var FONTS = { nice: 'var(--font)', code: 'var(--mono)', fancy: 'Georgia, "Times New Roman", serif', classic: 'Georgia, "Times New Roman", serif', plain: 'Arial, Helvetica, sans-serif' };
  var DIRS = { down: '180deg', up: '0deg', right: '90deg', left: '270deg', diagonal: '135deg' };
  var COMPS = 'title item heading text button link image icon input textarea checkbox select slider row column card grid box group list table divider spacer badge chip keydown code quote progress'.split(' ');
  var CURSORS = 'pointer default text grab move not-allowed help'.split(' ');
  var EASE = { smooth: 'ease', ease: 'ease', linear: 'linear', in: 'ease-in', out: 'ease-out', 'in-out': 'ease-in-out', bounce: 'cubic-bezier(.34,1.56,.64,1)' };
  var TPROP = { all: 'all', color: 'color', background: 'background-color', border: 'border-color', shadow: 'box-shadow', size: 'font-size', move: 'transform', transform: 'transform', opacity: 'opacity', space: 'padding', width: 'width', height: 'height' };

  var COLOR = /^(#[0-9a-f]{3,8}|(?:rgba?|hsla?|oklab|oklch)\([-+0-9eE., %\/deg]+\)|[a-z]{3,22})$/i;
  function splitTop(s, sep) {   // split on a separator that is outside brackets
    var out = [], d = 0, cur = '';
    for (var i = 0; i < s.length; i++) { var c = s[i]; if (c === '(') d++; else if (c === ')') d--; if (c === sep && d === 0) { out.push(cur); cur = ''; } else cur += c; }
    out.push(cur); return out.map(function (x) { return x.trim(); }).filter(Boolean);
  }
  function tokens(s) {   // words, keeping rgba(...) together
    var out = [], d = 0, cur = '';
    for (var i = 0; i < s.length; i++) { var c = s[i]; if (c === '(') d++; else if (c === ')') d--; if (/\s/.test(c) && d === 0) { if (cur) out.push(cur); cur = ''; } else cur += c; }
    if (cur) out.push(cur); return out;
  }
  function color(v) {
    v = String(v).trim().toLowerCase(); if (THEMEC[v]) return THEMEC[v]; if (FRIEND[v]) return FRIEND[v];
    if (v === 'clear' || v === 'transparent') return 'transparent';
    var fm = /^(lighten|darken|fade|mix)\((.+)\)$/.exec(v);
    if (fm) {
      var a = splitTop(fm[2], ','), base = color(a[0]), n = parseFloat(a[1]);
      if (fm[1] === 'mix') { if (a.length < 2) throw new Error('mix(color1, color2, percent) needs two colors'); return 'color-mix(in srgb, ' + base + ' ' + (isFinite(parseFloat(a[2])) ? Math.max(0, Math.min(100, parseFloat(a[2]))) : 50) + '%, ' + color(a[1]) + ')'; }
      if (!(n >= 0 && n <= 100)) throw new Error(fm[1] + '(color, amount) takes an amount from 0 to 100');
      if (fm[1] === 'lighten') return 'color-mix(in srgb, ' + base + ', white ' + n + '%)';
      if (fm[1] === 'darken') return 'color-mix(in srgb, ' + base + ', black ' + n + '%)';
      return 'color-mix(in srgb, ' + base + ' ' + (100 - n) + '%, transparent)';
    }
    if (COLOR.test(v)) return v; throw new Error('"' + v + '" is not a color. Try a name like orange, a code like #ff9b3d, accent, or lighten(accent, 20)');
  }
  function len(v, table) {
    v = String(v).trim().toLowerCase(); if (table && table[v] !== undefined) return table[v];
    if (/^-?[0-9.]+$/.test(v)) return v + 'px'; if (/^-?[0-9.]+(px|%|em|rem|vh|vw)$/.test(v)) return v;
    throw new Error('"' + v + '" is not a size. Use a number like 12, or a word like ' + Object.keys(table || SPACE).slice(0, 5).join(', '));
  }
  function lens(v, table) { return tokens(String(v)).slice(0, 4).map(function (x) { return len(x, table); }).join(' '); }
  function dimen(v) { v = String(v).trim().toLowerCase(); if (v === 'full') return '100%'; if (v === 'half') return '50%'; if (v === 'auto') return 'auto'; if (v === 'screen') return '100vh'; return len(v, {}); }
  function time(v) { v = String(v); if (/^[0-9.]+(s|ms)$/.test(v)) return v; if (/^[0-9.]+$/.test(v)) return v + 's'; throw new Error('"' + v + '" is not a time. Try .3s or 200ms'); }
  // gradient [direction or 160deg] stop to stop ...   (a stop is a color and an optional percent)
  function gradient(v) {
    var parts = String(v).trim().split(/\s+to\s+/i), first = tokens(parts[0]), dir = '135deg';
    if (first.length > 1 && (DIRS[first[0].toLowerCase()] || /^-?[0-9.]+deg$/.test(first[0]))) { dir = DIRS[first[0].toLowerCase()] || first[0]; parts[0] = first.slice(1).join(' '); }
    if (parts.length < 2) throw new Error('A gradient needs two colors, like "gradient orange to pink"');
    return 'linear-gradient(' + dir + ', ' + parts.slice(0, 6).map(function (p) { var t = tokens(p), pc = /^-?[0-9.]+%$/.test(t[t.length - 1] || '') ? ' ' + t.pop() : ''; return color(t.join(' ')) + pc; }).join(', ') + ')';
  }
  function bg(v) { return /^gradient\s+/i.test(v) ? 'background:' + gradient(v.replace(/^gradient\s+/i, '')) : 'background:' + color(v); }
  // shadow lists: "0 3 6 rgba(0,0,0,.06), inset 0 1 1 white"
  function shadowList(v) {
    return splitTop(String(v), ',').slice(0, 6).map(function (one) {
      var t = tokens(one), inset = false, nums = [], col = null;
      t.forEach(function (x) { if (x.toLowerCase() === 'inset') inset = true; else if (/^-?[0-9.]+(px)?$/.test(x)) nums.push(parseFloat(x) + 'px'); else col = color(x); });
      if (nums.length < 2 || nums.length > 4) throw new Error('A shadow looks like "0 4 12 black": across, down, then optional blur and spread');
      return (inset ? 'inset ' : '') + nums.join(' ') + ' ' + (col || 'rgba(0,0,0,.25)');
    }).join(', ');
  }
  function offset(side) { return function (v) { return side + ':' + len(v, {}); }; }

  // each style: a function from the value (true for a bare word) to a CSS declaration (or several, joined by ;)
  var P = {
    color: function (v) { return 'color:' + color(v); },
    background: function (v) { return bg(String(v)); }, bg: function (v) { return bg(String(v)); },
    size: function (v) { return 'font-size:' + len(v, SIZE); },
    bold: function (v) { return 'font-weight:' + (v === true || /^(yes|on|true)$/i.test(v) ? 700 : 400); },
    weight: function (v) { if (/^(bold|normal|[1-9]00)$/.test(String(v))) return 'font-weight:' + (v === 'bold' ? 700 : v); throw new Error('weight is bold, normal or a number like 600'); },
    italic: function (v) { return 'font-style:' + (v === true || /^(yes|on|true)$/i.test(v) ? 'italic' : 'normal'); },
    underline: function (v) { return 'text-decoration:' + (v === true || /^(yes|on|true)$/i.test(v) ? 'underline' : 'none'); },
    strike: function () { return 'text-decoration:line-through'; },
    center: function () { return 'text-align:center'; }, left: function () { return 'text-align:left'; }, right: function () { return 'text-align:right'; },
    align: function (v) { v = String(v).toLowerCase(); if (/^(left|center|right)$/.test(v)) return 'text-align:' + v; throw new Error('align is left, center or right'); },
    font: function (v) { v = String(v).toLowerCase(); if (FONTS[v]) return 'font-family:' + FONTS[v]; throw new Error('font is one of ' + Object.keys(FONTS).join(', ')); },
    letter_space: function (v) { return 'letter-spacing:' + len(v, {}); },
    line_space: function (v) { if (!/^[0-9.]+$/.test(String(v))) throw new Error('line space is a number like 1.6'); return 'line-height:' + v; },
    space: function (v) { return 'padding:' + lens(v, SPACE); }, margin: function (v) { return 'margin:' + lens(v, SPACE); },
    gap: function (v) { return 'gap:' + len(v, SPACE); },
    round: function (v) { return 'border-radius:' + (v === true ? '12px' : lens(v, ROUND)); },
    border: function (v) {
      if (v === true) return 'border:1px solid var(--line)'; if (/^(none|off|no)$/i.test(v)) return 'border:none';
      var t = tokens(String(v)), w = '1px', c = 'var(--line)', st = 'solid';
      t.forEach(function (x) { if (/^[0-9.]+(px)?$/.test(x)) w = parseFloat(x) + 'px'; else if (/^(solid|dashed|dotted)$/i.test(x)) st = x.toLowerCase(); else c = color(x); });
      return 'border:' + w + ' ' + st + ' ' + c;
    },
    shadow: function (v) { if (v === true) v = 'soft'; var k = String(v).toLowerCase(); if (SHADOW[k]) return 'box-shadow:' + SHADOW[k]; return 'box-shadow:' + shadowList(v); },
    text_shadow: function (v) { return 'text-shadow:' + shadowList(v).replace(/inset /g, ''); },
    width: function (v) { return 'width:' + dimen(v); }, height: function (v) { return 'height:' + dimen(v); },
    max_width: function (v) { return 'max-width:' + dimen(v); }, min_width: function (v) { return 'min-width:' + dimen(v); },
    min_height: function (v) { return 'min-height:' + dimen(v); }, max_height: function (v) { return 'max-height:' + dimen(v); },
    opacity: function (v) { var n = /%$/.test(String(v)) ? parseFloat(v) / 100 : Number(v); if (!(n >= 0 && n <= 1)) throw new Error('opacity is between 0 and 1, like 0.5, or 50%'); return 'opacity:' + n; },
    hide: function () { return 'display:none'; },
    display: function (v) {
      var k = String(v).toLowerCase().replace(/\s+/g, ' '), map = { inline: 'inline', block: 'block', flex: 'flex', grid: 'grid', none: 'none', 'inline block': 'inline-block', 'inline flex': 'inline-flex', 'inline grid': 'inline-grid' };
      if (!map[k]) throw new Error('display is one of ' + Object.keys(map).join(', ')); return 'display:' + map[k];
    },
    vertical: function (v) { v = String(v).toLowerCase(); if (!/^(top|middle|bottom|baseline)$/.test(v)) throw new Error('vertical is top, middle, bottom or baseline'); return 'vertical-align:' + v; },
    nowrap: function () { return 'white-space:nowrap'; },
    spread: function () { return 'justify-content:space-between'; },
    middle: function () { return 'align-items:center'; },
    wrap: function () { return 'flex-wrap:wrap'; }, no_wrap: function () { return 'flex-wrap:nowrap'; },
    cursor: function (v) { v = String(v).toLowerCase(); if (CURSORS.indexOf(v) < 0) throw new Error('cursor is one of ' + CURSORS.join(', ')); return 'cursor:' + v; },
    smooth: function () { return 'transition:all .2s ease'; },
    transition: function (v) {
      return 'transition:' + splitTop(String(v), ',').slice(0, 5).map(function (one) {
        var t = tokens(one), prop = 'all', dur = '.2s', ease = 'ease';
        t.forEach(function (x, i) { var k = x.toLowerCase(); if (TPROP[k]) prop = TPROP[k]; else if (EASE[k]) ease = EASE[k]; else if (/^[0-9.]+(s|ms)?$/.test(k)) dur = time(k); else throw new Error('"' + x + '" is not part of a transition. Try: transition: background .3s, move .2s bounce'); });
        return prop + ' ' + dur + ' ' + ease;
      }).join(', ');
    },
    animation: function (v) {
      var t = tokens(String(v)), name = null, dur = '1s', ease = 'ease', iter = '1', dir = '', delay = '';
      t.forEach(function (x) {
        var k = x.toLowerCase();
        if (/^[0-9.]+(s|ms)$/.test(k)) { if (dur === '1s' && !name) dur = k; else if (name && dur !== '1s') delay = k; else dur = k; }
        else if (k === 'forever') iter = 'infinite'; else if (/^[0-9]+$/.test(k)) iter = k; else if (EASE[k]) ease = EASE[k]; else if (k === 'alternate' || k === 'reverse') dir = k;
        else if (/^[a-z][a-z0-9-]{0,30}$/.test(k) && !name) name = k; else throw new Error('"' + x + '" is not part of an animation. Try: animation: pulse 2s forever');
      });
      if (!name) throw new Error('animation needs the name of a keyframes block, like "animation: pulse 2s forever"');
      return 'animation:nwk-' + name + ' ' + dur + ' ' + ease + (delay ? ' ' + delay : '') + ' ' + iter + (dir ? ' ' + dir : '');
    },
    grow: function (v) { var n = v === true ? 1.05 : Number(v); if (!(n > 0 && n < 4)) throw new Error('grow is a number like 1.05'); return 'transform:scale(' + n + ')'; },
    turn: function (v) { var n = Number(v); if (!isFinite(n)) throw new Error('turn is a number of degrees, like 5'); return 'transform:rotate(' + n + 'deg)'; },
    lift: function (v) { var n = v === true ? 3 : Number(v); if (!isFinite(n)) throw new Error('lift is a number like 4'); return 'transform:translateY(' + (-n) + 'px)'; },
    blur: function (v) { var n = Number(v); if (!(n >= 0 && n <= 40)) throw new Error('blur is a number from 0 to 40'); return 'backdrop-filter:blur(' + n + 'px);-webkit-backdrop-filter:blur(' + n + 'px)'; },
    position: function (v) { v = String(v).toLowerCase(); if (!/^(relative|absolute|sticky)$/.test(v)) throw new Error('position is relative, absolute or sticky'); return 'position:' + v; },
    top: offset('top'), bottom: offset('bottom'), inset: function (v) { return 'inset:' + lens(v, {}); },
    z: function (v) { var n = Number(v); if (!(n >= -10 && n <= 100)) throw new Error('z is a number from -10 to 100'); return 'z-index:' + n; },
    overflow: function (v) { v = String(v).toLowerCase(); if (!/^(hidden|auto|visible|clip)$/.test(v)) throw new Error('overflow is hidden, auto, visible or clip'); return 'overflow:' + v; },
    pointer: function (v) { v = String(v).toLowerCase(); if (!/^(none|auto)$/.test(v)) throw new Error('pointer is none or auto'); return 'pointer-events:' + v; },
    content: function (v) {
      v = String(v).trim(); if (v === 'empty') return 'content:""';
      var m = /^"([^"\\\n]*)"$/.exec(v) || /^'([^'\\\n]*)'$/.exec(v); if (!m) throw new Error('content is text in quotes, like content: "Hi", or the word empty');
      return 'content:"' + m[1].replace(/[<>]/g, '') + '"';
    },
  };
  ['top', 'bottom', 'left', 'right'].forEach(function (d) {
    P['space_' + d] = function (v) { return 'padding-' + d + ':' + len(v, SPACE); }; P['margin_' + d] = function (v) { return 'margin-' + d + ':' + len(v, SPACE); };
  });
  // left and right are both a bare word (text-align) and an offset with a value
  P.left = function (v) { return v === true ? 'text-align:left' : 'left:' + len(v, {}); };
  P.right = function (v) { return v === true ? 'text-align:right' : 'right:' + len(v, {}); };
  P.fill = function () { return 'top:0;left:0;right:0;bottom:0'; };
  var NAMES = Object.keys(P);
  var MEDIA = { phone: '(max-width: 640px)', tablet: '(max-width: 980px)', wide: '(min-width: 1100px)', dark: '(prefers-color-scheme: dark)', light: '(prefers-color-scheme: light)' };
  var PSEUDO = { hover: ':hover', focus: ':focus', active: ':active', disabled: ':disabled' };
  var PSEUDOEL = { before: '::before', after: '::after' };

  function near(w) {
    var best = null, bd = 99; NAMES.forEach(function (n) { var d = lev(w, n.replace(/_/g, ' ')); if (d < bd) { bd = d; best = n; } });
    return bd <= 2 ? best.replace(/_/g, ' ') : null;
  }
  function lev(a, b) { var m = []; for (var i = 0; i <= a.length; i++) { m[i] = [i]; } for (var j = 0; j <= b.length; j++) m[0][j] = j; for (i = 1; i <= a.length; i++) for (j = 1; j <= b.length; j++) m[i][j] = Math.min(m[i - 1][j] + 1, m[i][j - 1] + 1, m[i - 1][j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1)); return m[a.length][b.length]; }

  // "card heading" "button.big" ".note" "page" "nav" -> scoped selectors (without the .nw-site front)
  function selector(text, line, problems) {
    var out = [];
    String(text).split(',').forEach(function (part) {
      var toks = part.trim().split(/\s+/).filter(Boolean), css = [], ok = true;
      if (!toks.length) return;
      toks.forEach(function (t) {
        var m = /^([a-z]*)((?:\.[a-z0-9_-]+)*)$/i.exec(t);
        if (!m) { problems.push('Line ' + line + ': "' + t + '" is not something I can style'); ok = false; return; }
        var base = m[1].toLowerCase(), cls = m[2], s;
        if (base === 'page') s = '.nw-site'; else if (base === 'header') s = '.nw-head'; else if (base === 'footer') s = '.nw-foot'; else if (base === 'content') s = '.nw-page';
        else if (base === 'nav') s = '.nw-head nav a'; else if (base === '') s = '';
        else if (COMPS.indexOf(base) >= 0) s = '.c-' + base;
        else { problems.push('Line ' + line + ': I do not know "' + base + '". I can style page, header, nav, footer, content and ' + COMPS.join(', ') + ', and your own .classes'); ok = false; return; }
        if (cls) s += cls.replace(/\.([a-z0-9_-]+)/gi, function (x, n) { return '.u-' + n.toLowerCase(); });
        css.push(s);
      });
      if (ok && css.length) out.push(css.join(' '));
    });
    return out;
  }
  var front = function (s) { return s === '.nw-site' ? '.nw-site.nw-site' : /^\.nw-site(\.|$)/.test(s) ? s : '.nw-site ' + s; };

  function Compiler(text) {
    var self = this; self.problems = []; self.vars = {}; self.mixins = {}; self.kf = '';
    self.add = function (line, msg) { self.problems.push('Line ' + line + ': ' + msg); };
    self.sub = function (v, line) { return String(v).replace(/\$([A-Za-z_][\w-]*)/g, function (m, n) { if (self.vars[n] !== undefined) return self.vars[n]; self.add(line, 'There is no variable called $' + n + '. Make one with "$' + n + ': value" at the top'); return m; }); };
    // "use name(a, b)" lines become the mixin's own lines, with the parts filled in
    self.expand = function (kids, depth) {
      var out = []; depth = depth || 0;
      kids.forEach(function (c) {
        var um = c.key && /^use\s+([\w-]+)\s*(?:\((.*)\))?\s*$/.exec(c.flag ? c.key : (c.text || ''));
        if (!um && c.text && /^use\s/.test(c.text)) um = /^use\s+([\w-]+)\s*(?:\((.*)\))?\s*$/.exec(c.text);
        if (!um) { out.push(c); return; }
        var mx = self.mixins[um[1]];
        if (!mx) { self.add(c.line, 'There is no mixin called "' + um[1] + '". Make one with "mixin ' + um[1] + '(...):"'); return; }
        if (depth > 6) { self.add(c.line, 'Mixins use each other too deeply'); return; }
        var args = um[2] ? splitTop(um[2], ',') : [], body = mx.body;
        mx.params.forEach(function (p, i) { body = body.replace(new RegExp('\\$' + p.replace(/[^\w]/g, '') + '(?![\\w-])', 'g'), args[i] !== undefined ? args[i] : ''); });
        var made; try { made = root.NWML.tree(body); } catch (e) { self.add(c.line, 'The mixin "' + um[1] + '" has a mistake: ' + e.message); return; }
        made.forEach(function (m) { shiftLines(m, c.line); });
        self.expand(made, depth + 1).forEach(function (m) { out.push(m); });
      });
      return out;
    };
    function shiftLines(n, line) { n.line = line; n.children.forEach(function (k) { shiftLines(k, line); }); }
    self.decls = function (kids) {
      var out = [];
      kids.forEach(function (c) {
        if (c.directive || c.dash) return;
        var rawKey = c.key || c.text;
        if (!c.flag && c.valText == null && !c.block) return;   // a nested block, read elsewhere
        var key = root.NWML.norm(rawKey), v = c.flag ? true : (c.block ? root.NWML.blockText(c, true) : String(c.valText == null ? '' : c.valText).trim());
        if (key === 'when' || PSEUDO[key] || PSEUDOEL[key]) return;
        var fn = P[key];
        if (!fn) { var n = near(key.replace(/_/g, ' ')); self.add(c.line, 'I do not know the style "' + rawKey + '"' + (n ? '. Did you mean "' + n + '"?' : '. Styles I know: ' + NAMES.slice(0, 14).join(', ').replace(/_/g, ' ') + ', and more')); return; }
        if (v === '') { self.add(c.line, '"' + rawKey + '" needs a value, like "' + rawKey + ': big"'); return; }
        try { out.push(fn(v === true ? true : self.sub(v, c.line))); } catch (e) { self.add(c.line, e.message); }
      });
      return out;
    };
    self.emit = function (node, sels, depth) {
      depth = depth || 0; if (depth > 8) { self.add(node.line, 'Blocks are nested too deeply'); return ''; }
      var kids = self.expand(node.children), css = '', d = self.decls(kids), pseudoEl = depth > 0 && sels[0] && /::(before|after)$/.test(sels[0]);
      if (pseudoEl && !kids.some(function (k) { return k.key === 'content'; })) d.unshift('content:""');
      if (d.length) css += sels.join(',') + '{' + d.join(';') + '}\n';
      kids.forEach(function (c) {
        if (c.dash || c.directive || c.flag || c.valText != null || c.block) return;
        var text = c.text.replace(/:$/, '').trim(), key = root.NWML.norm(text);
        if (PSEUDO[key]) { css += self.emit(c, sels.map(function (s) { return s + PSEUDO[key]; }), depth + 1); return; }
        if (PSEUDOEL[key]) { css += self.emit(c, sels.map(function (s) { return s + PSEUDOEL[key]; }), depth + 1); return; }
        var wm = /^when\s+([a-z]+)$/i.exec(text);
        if (wm) { var q = MEDIA[wm[1].toLowerCase()]; if (!q) { self.add(c.line, 'I do not know "when ' + wm[1] + '". Try phone, tablet, wide, dark or light'); return; } css += '@media ' + q + '{\n' + self.emit(c, sels, depth + 1) + '}\n'; return; }
        if (text.charAt(0) === '&') {   // &.big : the same element with one more class
          var rest = text.slice(1); if (!/^(\.[a-z0-9_-]+)+$/i.test(rest)) { self.add(c.line, '"&" can be followed by a class, like &.big'); return; }
          css += self.emit(c, sels.map(function (s) { return s + rest.replace(/\.([a-z0-9_-]+)/gi, function (x, n) { return '.u-' + n.toLowerCase(); }); }), depth + 1); return;
        }
        var inner = selector(text, c.line, self.problems); if (!inner.length) return;   // a block inside a block means "inside it"
        var all = []; sels.forEach(function (s) { inner.forEach(function (i) { all.push(s + ' ' + i.replace(/^\.nw-site /, '')); }); });
        css += self.emit(c, all, depth + 1);
      });
      return css;
    };
    self.run = function () {
      var nodes; try { nodes = root.NWML.tree(text); } catch (e) { return { css: '', problems: ['Line ' + e.line + ': ' + e.message] }; }
      // first the variables, mixins and keyframes
      nodes.forEach(function (n) {
        var vm = /^\$([A-Za-z_][\w-]*)\s*:\s*(.*)$/.exec(n.text);
        if (vm) { if (!vm[2]) self.add(n.line, '"$' + vm[1] + '" needs a value'); else self.vars[vm[1]] = vm[2].replace(/\s+#(\s.*)?$/, '').trim(); n.done = true; return; }
        var mm = /^mixin\s+([\w-]+)\s*(?:\(([^)]*)\))?\s*:?$/.exec(n.text);
        if (mm) { self.mixins[mm[1]] = { params: mm[2] ? mm[2].split(',').map(function (p) { return p.trim().replace(/^\$/, ''); }).filter(Boolean) : [], body: root.NWML.blockText({ rawLines: n.rawLines }, false) }; n.done = true; }
      });
      var css = '';
      nodes.forEach(function (n) {
        if (n.done) return;
        if (n.dash || n.directive) { self.add(n.line, 'a style file is made of blocks like "button:" with styles indented under them'); return; }
        var km = /^keyframes\s+([a-z][a-z0-9-]{0,30})\s*:?$/i.exec(n.text);
        if (km) {
          var frames = '';
          n.children.forEach(function (f) {
            var step = f.text.replace(/:$/, '').trim().toLowerCase();
            if (!/^(from|to|[0-9]{1,3}%)$/.test(step)) { self.add(f.line, 'inside keyframes write from:, to: or a percent like 50%:'); return; }
            var d = self.decls(self.expand(f.children)); if (d.length) frames += step + '{' + d.join(';') + '}';
          });
          if (frames) css += '@keyframes nwk-' + km[1].toLowerCase() + '{' + frames + '}\n'; return;
        }
        var wm = /^when\s+([a-z]+)\s*:$/i.exec(n.text);
        if (wm) {
          var q = MEDIA[wm[1].toLowerCase()]; if (!q) { self.add(n.line, 'I do not know "when ' + wm[1] + '". Try phone, tablet, wide, dark or light'); return; }
          var inner = ''; n.children.forEach(function (c) { if (c.valText != null || c.flag || c.dash) { self.add(c.line, 'inside "when ' + wm[1] + '" write blocks like "heading:" with styles under them'); return; } var sels = selector(c.text.replace(/:$/, ''), c.line, self.problems); if (sels.length) inner += self.emit(c, sels.map(front)); });
          if (inner) css += '@media ' + q + '{\n' + inner + '}\n'; return;
        }
        if (n.valText != null || n.flag) { self.add(n.line, '"' + n.text + '" is outside a block. Write something like "button:" and put the style under it'); return; }
        var sels2 = selector(n.text.replace(/:$/, ''), n.line, self.problems); if (sels2.length) css += self.emit(n, sels2.map(front));
      });
      return { css: css, problems: self.problems };
    };
  }
  function compile(text) { return new Compiler(text).run(); }
  // checked styles for one element: NWSS.inline({color: "red", size: "big"}) -> "color:red;font-size:22px"
  function inline(obj) {
    var out = [], problems = [];
    Object.keys(obj || {}).forEach(function (k) {
      var key = root.NWML.norm(k), fn = P[key]; if (!fn) { problems.push('I do not know the style "' + k + '"'); return; }
      try { out.push(fn(obj[k] === true ? true : String(obj[k]))); } catch (e) { problems.push(e.message); }
    });
    return { css: out.join(';'), problems: problems };
  }
  root.NWSS = { compile: compile, inline: inline, properties: NAMES.map(function (n) { return n.replace(/_/g, ' '); }) };
})(typeof window !== 'undefined' ? window : globalThis);
