/* Humidnotes live text (Unlicense / CC0): changes to a note's text are lists of tiny steps, ['i', place, text] (insert) and ['d', place, count]
   (delete). When two people change the same note at once, each side moves the other's steps over its own, so both end up with the same text.
   This one file is used by the server (src/room.js) and by the app (humidnotes/live.js). */
(function (root) {
  'use strict';
  function apply(text, ops) {
    for (var i = 0; i < ops.length; i++) {
      var o = ops[i];
      if (o[0] === 'i') text = text.slice(0, o[1]) + o[2] + text.slice(o[1]);
      else text = text.slice(0, o[1]) + text.slice(o[1] + o[2]);
    }
    return text;
  }
  // a after b has already happened (aFirst: who wins when both insert in the very same place)
  function tr(a, b, aFirst) {
    var ap = a[1], bp = b[1];
    if (a[0] === 'i') {
      if (b[0] === 'i') {
        if (ap < bp || (ap === bp && aFirst)) return [a];
        return [['i', ap + b[2].length, a[2]]];
      }
      if (ap <= bp) return [a];
      if (ap >= bp + b[2]) return [['i', ap - b[2], a[2]]];
      return [['i', bp, a[2]]];
    }
    var n = a[2];
    if (b[0] === 'i') {
      var len = b[2].length;
      if (bp >= ap + n) return [a];
      if (bp <= ap) return [['d', ap + len, n]];
      return [['d', bp + len, ap + n - bp], ['d', ap, bp - ap]];   // the insert landed inside what a deletes: delete both sides (later part first)
    }
    var m = b[2], out = [];
    var rs = Math.max(ap, bp + m), re = ap + n;                     // the part after b's deleted range
    if (re > rs) out.push(['d', rs - m, re - rs]);
    var le = Math.min(ap + n, bp);                                  // the part before it
    if (le > ap) out.push(['d', ap, le - ap]);
    return out;
  }
  function xfLL(A, B, aFirst) {
    if (!A.length || !B.length) return [A, B];
    if (A.length === 1 && B.length === 1) return [tr(A[0], B[0], aFirst), tr(B[0], A[0], !aFirst)];
    if (A.length > 1) {
      var r1 = xfLL([A[0]], B, aFirst), r2 = xfLL(A.slice(1), r1[1], aFirst);
      return [r1[0].concat(r2[0]), r2[1]];
    }
    var q1 = xfLL(A, [B[0]], aFirst), q2 = xfLL(q1[0], B.slice(1), aFirst);
    return [q2[0], q1[1].concat(q2[1])];
  }
  // what changed between two texts, as steps (keeps pairs of UTF-16 halves together)
  function diff(a, b) {
    if (a === b) return [];
    var s = 0, ea = a.length, eb = b.length, max = Math.min(ea, eb);
    while (s < max && a.charCodeAt(s) === b.charCodeAt(s)) s++;
    if (s && s < max + 1 && /[\ud800-\udbff]/.test(a.charAt(s - 1))) s--;
    while (ea > s && eb > s && a.charCodeAt(ea - 1) === b.charCodeAt(eb - 1)) { ea--; eb--; }
    if (ea < a.length && /[\udc00-\udfff]/.test(a.charAt(ea))) { ea++; eb++; }
    var out = [];
    if (ea > s) out.push(['d', s, ea - s]);
    if (eb > s) out.push(['i', s, b.slice(s, eb)]);
    return out;
  }
  // where a caret at place p ends up after steps
  function mapPos(p, ops, stick) {
    for (var i = 0; i < ops.length; i++) {
      var o = ops[i];
      if (o[0] === 'i') { if (o[1] < p || (o[1] === p && stick)) p += o[2].length; }
      else if (o[1] < p) p = Math.max(o[1], p - o[2]);
    }
    return p;
  }
  function clean(ops, max) {      // checks steps that came from the network
    if (!Array.isArray(ops) || ops.length > 8) return null;
    var out = [];
    for (var i = 0; i < ops.length; i++) {
      var o = ops[i];
      if (!Array.isArray(o) || (o[0] !== 'i' && o[0] !== 'd') || !(o[1] >= 0) || o[1] % 1) return null;
      if (o[0] === 'i') { if (typeof o[2] !== 'string' || o[2].length > max) return null; if (o[2]) out.push(['i', o[1], o[2]]); }
      else { if (!(o[2] >= 0) || o[2] % 1) return null; if (o[2]) out.push(['d', o[1], o[2]]); }
    }
    return out;
  }
  root.HNOT = { apply: apply, tr: tr, xf: xfLL, diff: diff, mapPos: mapPos, clean: clean };
})(typeof globalThis !== 'undefined' ? globalThis : window);
