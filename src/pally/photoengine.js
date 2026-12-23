/* Pally Photo engine (Unlicense / CC0): non-destructive photo adjustments for ANY element (pictures, shapes, paths, chips). The element is drawn to a canvas first
   (vectors included), then this engine changes its pixels: exposure, contrast, highlights, shadows, whites, blacks, levels, curves, white balance, vibrance, saturation,
   hue, fade, clarity, sharpen, noise reduction, vignette and grain. Settings live in e.photo and are applied wherever the element is drawn (screen, PNG, PDF, bots). */
(function () {
  'use strict';
  var PL = window.PL = window.PL || {};
  PL.PHOTO_DEFAULT = { ex: 0, br: 0, co: 0, hi: 0, sh: 0, wh: 0, bl: 0, lb: 0, lw: 255, lg: 1, temp: 0, tint: 0, vib: 0, sat: 0, hue: 0, fade: 0, clar: 0, shp: 0, nr: 0, vig: 0, vigs: 50, grain: 0, curves: null };
  var D = PL.PHOTO_DEFAULT;
  PL.photoNew = function () { return JSON.parse(JSON.stringify(D)); };
  PL.photoActive = function (p) {
    if (!p) return false;
    for (var k in D) { if (k === 'curves') { if (p.curves && ['m', 'r', 'g', 'b'].some(function (c) { return p.curves[c] && !isIdentity(p.curves[c]); })) return true; continue; } if (p[k] != null && p[k] !== D[k]) return true; }
    return false;
  };
  function isIdentity(pts) { return !pts || pts.every(function (q) { return Math.abs(q[0] - q[1]) < 0.5; }); }
  var clamp = function (v, a, b) { return v < a ? a : v > b ? b : v; };

  /* a smooth curve through points (monotone cubic, so it never overshoots) -> 256 values 0..255 */
  PL.curveLut = function (pts) {
    var L = new Float32Array(256), i; if (!pts || pts.length < 2 || isIdentity(pts)) { for (i = 0; i < 256; i++) L[i] = i; return L; }
    var P = pts.map(function (q) { return [clamp(q[0], 0, 255), clamp(q[1], 0, 255)]; }).sort(function (a, b) { return a[0] - b[0]; });
    if (P[0][0] > 0) P.unshift([0, P[0][1]]); if (P[P.length - 1][0] < 255) P.push([255, P[P.length - 1][1]]);
    var n = P.length, dx = [], dy = [], m = [], t = [];
    for (i = 0; i < n - 1; i++) { dx[i] = Math.max(1e-6, P[i + 1][0] - P[i][0]); dy[i] = P[i + 1][1] - P[i][1]; m[i] = dy[i] / dx[i]; }
    t[0] = m[0]; t[n - 1] = m[n - 2];
    for (i = 1; i < n - 1; i++) t[i] = m[i - 1] * m[i] <= 0 ? 0 : (m[i - 1] + m[i]) / 2;
    for (i = 0; i < n - 1; i++) { if (m[i] === 0) { t[i] = 0; t[i + 1] = 0; } else { var a = t[i] / m[i], b = t[i + 1] / m[i], s = a * a + b * b; if (s > 9) { var k = 3 / Math.sqrt(s); t[i] = k * a * m[i]; t[i + 1] = k * b * m[i]; } } }
    var seg = 0;
    for (i = 0; i < 256; i++) {
      while (seg < n - 2 && i > P[seg + 1][0]) seg++;
      var h = dx[seg], u = (i - P[seg][0]) / h, u2 = u * u, u3 = u2 * u;
      L[i] = clamp((2 * u3 - 3 * u2 + 1) * P[seg][1] + (u3 - 2 * u2 + u) * h * t[seg] + (-2 * u3 + 3 * u2) * P[seg + 1][1] + (u3 - u2) * h * t[seg + 1], 0, 255);
    }
    return L;
  };

  /* tones: levels, exposure, brightness, contrast, highlights, shadows, whites, blacks, fade, then the master curve and each color's own curve */
  function toneLuts(p) {
    var master = PL.curveLut(p.curves && p.curves.m), cr = PL.curveLut(p.curves && p.curves.r), cg = PL.curveLut(p.curves && p.curves.g), cb = PL.curveLut(p.curves && p.curves.b);
    var R = new Uint8ClampedArray(256), G = new Uint8ClampedArray(256), B = new Uint8ClampedArray(256);
    var lb = (p.lb || 0) / 255, lw = Math.max(lb + 0.004, (p.lw == null ? 255 : p.lw) / 255), gam = Math.max(0.1, p.lg || 1), ex = Math.pow(2, p.ex || 0), brt = (p.br || 0) / 100 * 0.35;
    var co = p.co || 0, cf = co >= 0 ? 1 + co / 100 * 1.3 : 1 + co / 100, hi = (p.hi || 0) / 100, sh = (p.sh || 0) / 100, wh = (p.wh || 0) / 100, bk = (p.bl || 0) / 100, fade = (p.fade || 0) / 100;
    for (var i = 0; i < 256; i++) {
      var t = clamp((i / 255 - lb) / (lw - lb), 0, 1); if (gam !== 1) t = Math.pow(t, 1 / gam);
      t *= ex; t += brt;
      var tc = clamp(t, 0, 1);
      t += sh * 0.35 * Math.pow(1 - tc, 2) * Math.min(1, tc * 5) + hi * 0.35 * Math.pow(tc, 2) * Math.min(1, (1 - tc) * 5) + bk * 0.16 * Math.pow(1 - tc, 6) + wh * 0.16 * Math.pow(tc, 6);
      t = (t - 0.5) * cf + 0.5;
      if (fade) t = t * (1 - fade * 0.25) + fade * 0.12;
      var v = master[Math.round(clamp(t, 0, 1) * 255)];
      R[i] = cr[Math.round(v)]; G[i] = cg[Math.round(v)]; B[i] = cb[Math.round(v)];
    }
    return [R, G, B];
  }

  /* a fast blur (three box passes) on the color channels of RGBA data, alpha is left alone */
  function boxPass(src, dst, w, h, r, horiz) {
    var len = horiz ? w : h, lines = horiz ? h : w, step = horiz ? 4 : w * 4, lineStep = horiz ? w * 4 : 4, div = 2 * r + 1;
    for (var c = 0; c < 3; c++) {
      for (var l = 0; l < lines; l++) {
        var base = l * lineStep + c, acc = 0, i;
        for (i = -r; i <= r; i++) acc += src[base + clamp(i, 0, len - 1) * step];
        for (i = 0; i < len; i++) { dst[base + i * step] = acc / div; acc += src[base + clamp(i + r + 1, 0, len - 1) * step] - src[base + clamp(i - r, 0, len - 1) * step]; }
      }
    }
  }
  function blurData(data, w, h, r) {
    r = Math.max(1, Math.round(r)); var a = new Float32Array(data.length), b = new Float32Array(data.length), i;
    for (i = 0; i < data.length; i++) a[i] = data[i];
    for (var pass = 0; pass < 3; pass++) { boxPass(a, b, w, h, r, true); boxPass(b, a, w, h, r, false); }
    return a;
  }
  function seeded(seed) { var t = seed >>> 0; return function () { t += 0x6D2B79F5; var r = Math.imul(t ^ t >>> 15, 1 | t); r ^= r + Math.imul(r ^ r >>> 7, 61 | r); return ((r ^ r >>> 14) >>> 0) / 4294967296; }; }

  /* the whole pipeline on a canvas (a new canvas comes back); q is how many canvas pixels are one page pixel */
  PL.photoProcess = function (src, p, q) {
    if (!PL.photoActive(p)) return src;
    q = q || 1; var w = src.width, h = src.height, out = document.createElement('canvas'); out.width = w; out.height = h;
    var ox = out.getContext('2d', { willReadFrequently: true }), sx = src.getContext('2d', { willReadFrequently: true }), img = sx.getImageData(0, 0, w, h), d = img.data, n = w * h, i;
    var L = toneLuts(p), LR = L[0], LG = L[1], LB = L[2];
    var tmp = (p.temp || 0) / 100, tint = (p.tint || 0) / 100, sat = 1 + (p.sat || 0) / 100, vib = (p.vib || 0) / 100, hueA = (p.hue || 0) * Math.PI / 180;
    var rK = 1 + 0.28 * tmp, bK = 1 - 0.28 * tmp, gK = 1 - 0.18 * tint, rt = 1 + 0.06 * tint, bt = 1 + 0.06 * tint;
    var cosA = Math.cos(hueA), sinA = Math.sin(hueA), hm = null;
    if (hueA) hm = [0.213 + cosA * 0.787 - sinA * 0.213, 0.715 - cosA * 0.715 - sinA * 0.715, 0.072 - cosA * 0.072 + sinA * 0.928, 0.213 - cosA * 0.213 + sinA * 0.143, 0.715 + cosA * 0.285 + sinA * 0.140, 0.072 - cosA * 0.072 - sinA * 0.283, 0.213 - cosA * 0.213 - sinA * 0.787, 0.715 - cosA * 0.715 + sinA * 0.715, 0.072 + cosA * 0.928 + sinA * 0.072];
    var colorful = tmp || tint || vib || sat !== 1 || hueA;
    for (i = 0; i < n; i++) {
      var o = i * 4; if (d[o + 3] === 0) continue;
      var r = LR[d[o]], g = LG[d[o + 1]], b = LB[d[o + 2]];
      if (colorful) {
        if (tmp || tint) { r *= rK * rt; g *= gK; b *= bK * bt; }
        var lum = 0.299 * r + 0.587 * g + 0.114 * b, mx = Math.max(r, g, b), mn = Math.min(r, g, b), sp = mx > 0 ? (mx - mn) / mx : 0, sf = sat * (1 + vib * (1 - sp));
        if (sf !== 1) { r = lum + (r - lum) * sf; g = lum + (g - lum) * sf; b = lum + (b - lum) * sf; }
        if (hm) { var r2 = hm[0] * r + hm[1] * g + hm[2] * b, g2 = hm[3] * r + hm[4] * g + hm[5] * b, b2 = hm[6] * r + hm[7] * g + hm[8] * b; r = r2; g = g2; b = b2; }
      }
      d[o] = r; d[o + 1] = g; d[o + 2] = b;
    }
    // detail: clarity (a big soft unsharp mask on the midtones), sharpen (a small one), noise reduction (blur that spares edges)
    var clar = (p.clar || 0) / 100, shp = (p.shp || 0) / 100, nr = (p.nr || 0) / 100, bl;
    if (nr > 0) {
      bl = blurData(d, w, h, Math.max(1, 1.6 * q));
      for (i = 0; i < n; i++) { var o2 = i * 4; if (d[o2 + 3] === 0) continue; for (var c = 0; c < 3; c++) { var df = Math.abs(d[o2 + c] - bl[o2 + c]), wgt = nr * (1 - Math.min(1, df / 36)); d[o2 + c] = d[o2 + c] + (bl[o2 + c] - d[o2 + c]) * wgt; } }
    }
    if (clar) {
      bl = blurData(d, w, h, Math.max(3, Math.min(w, h) / 60));
      for (i = 0; i < n; i++) { var o3 = i * 4; if (d[o3 + 3] === 0) continue; var lm = (0.299 * d[o3] + 0.587 * d[o3 + 1] + 0.114 * d[o3 + 2]) / 255, wt = clar * 1.3 * (1 - Math.abs(lm * 2 - 1) * 0.65); for (var c2 = 0; c2 < 3; c2++) d[o3 + c2] += (d[o3 + c2] - bl[o3 + c2]) * wt; }
    }
    if (shp) {
      bl = blurData(d, w, h, Math.max(1, 1.1 * q));
      for (i = 0; i < n; i++) { var o4 = i * 4; if (d[o4 + 3] === 0) continue; for (var c3 = 0; c3 < 3; c3++) d[o4 + c3] += (d[o4 + c3] - bl[o4 + c3]) * shp * 1.6; }
    }
    // vignette and grain
    var vig = (p.vig || 0) / 100, grain = (p.grain || 0) / 100;
    if (vig || grain) {
      var cx = w / 2, cy = h / 2, inner = 0.25 + (p.vigs == null ? 50 : p.vigs) / 100 * 0.6, rnd = seeded(20261213), amp = grain * 46;
      for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) {
        var oo = (y * w + x) * 4; if (d[oo + 3] === 0) continue;
        if (vig) { var dx = (x - cx) / cx, dy = (y - cy) / cy, dist = Math.sqrt(dx * dx + dy * dy) / 1.414, v = clamp((dist - inner * 0.55) / (1.05 - inner * 0.55), 0, 1); v = v * v * (3 - 2 * v); if (vig > 0) { var m = 1 - vig * v; d[oo] *= m; d[oo + 1] *= m; d[oo + 2] *= m; } else { var a = -vig * v; d[oo] += (255 - d[oo]) * a; d[oo + 1] += (255 - d[oo + 1]) * a; d[oo + 2] += (255 - d[oo + 2]) * a; } }
        if (grain) { var lm2 = (d[oo] + d[oo + 1] + d[oo + 2]) / 765, nz = (rnd() + rnd() - 1) * amp * (1 - Math.abs(lm2 * 2 - 1) * 0.55); d[oo] += nz; d[oo + 1] += nz; d[oo + 2] += nz; }
      }
    }
    ox.putImageData(img, 0, 0); return out;
  };

  /* a ready-made look is a set of changes on top of the neutral settings */
  PL.PHOTO_LOOKS = [
    ['Original', {}],
    ['Vivid', { co: 14, vib: 38, sat: 10, clar: 14 }],
    ['Matte', { fade: 55, co: -6, sat: -8, sh: 18 }],
    ['Warm film', { temp: 26, tint: 6, fade: 24, co: 8, grain: 26, vig: 18 }],
    ['Cool cinema', { temp: -24, co: 18, sh: 12, hi: -16, vib: 14, vig: 26 }],
    ['B&W punch', { sat: -100, co: 38, clar: 26, vig: 20 }],
    ['Soft dream', { br: 10, co: -14, fade: 30, clar: -18, vib: 18, hi: -12 }],
    ['HDR', { hi: -52, sh: 58, clar: 45, vib: 28, co: 8 }],
    ['Vintage', { temp: 20, sat: -22, fade: 42, grain: 36, vig: 34, co: -4 }],
    ['Dramatic', { co: 34, hi: -30, sh: -12, bl: -26, clar: 34, vig: 40, sat: -10 }]
  ];
  PL.photoLook = function (name) { var f = PL.PHOTO_LOOKS.filter(function (l) { return l[0] === name; })[0]; return Object.assign(PL.photoNew(), f ? f[1] : {}); };

  /* auto enhance: stretch the levels to where the picture really starts and ends, add a little life */
  PL.photoAuto = function (canvas) {
    var w = canvas.width, h = canvas.height, d = canvas.getContext('2d', { willReadFrequently: true }).getImageData(0, 0, w, h).data, hist = new Uint32Array(256), cnt = 0, i;
    for (i = 0; i < d.length; i += 4) { if (d[i + 3] < 128) continue; hist[Math.round(0.299 * d[i] + 0.587 * d[i + 1] + 0.114 * d[i + 2])]++; cnt++; }
    var p = PL.photoNew(); if (!cnt) return p;
    var lo = 0, hi = 255, acc = 0; for (i = 0; i < 256; i++) { acc += hist[i]; if (acc >= cnt * 0.006) { lo = i; break; } } acc = 0; for (i = 255; i >= 0; i--) { acc += hist[i]; if (acc >= cnt * 0.006) { hi = i; break; } }
    if (hi - lo < 40) { lo = 0; hi = 255; } p.lb = lo; p.lw = hi; p.vib = 22; p.clar = 10; p.sh = 8;
    var mean = 0; for (i = 0; i < 256; i++) mean += i * hist[i]; mean /= cnt; var mid = (mean - lo) / Math.max(1, hi - lo); if (mid < 0.4) p.lg = 1.15; else if (mid > 0.62) p.lg = 0.9;
    return p;
  };
})();
