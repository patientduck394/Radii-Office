# radix: js
# keydown-doc.js — one .kd family for Writeout, Bitbook and OpenDB!
# Writeout documents (.kd) and Bitbook notes (.kn) hold the editor's HTML after their header;
# OpenDB entries (.kd) hold Keydown text. This file reads all of them:
# - kdDoc.parse(fileText) splits any of them into { meta, kind: 'html' | 'keydown', body, tabs }!
# - kdDoc.textToHtml(keydown) draws Keydown text as editor HTML (headings, bullets, chips,
# highlights, math, footnotes, [[links]], images and {{templates}})!
# - kdDoc.htmlToText(html) turns editor HTML back into Keydown text, so nothing is lost!
# - kdDoc.toEditorHtml(fileText) opens an OpenDB entry in Writeout or Bitbook (title, summary and all)!
# One identical copy lives in writeout/ and bitbook/, and OpenDB loads the Writeout one!
def _cbjteo_1(root):
    js("'use strict'")
    try:
        var kdA = ((location.pathname.split("/")[1] or location.hostname.split(".")[0]) or "").toLowerCase().replace(regex("[^a-z0-9-]", "g"), "")
        if (kdA and document.documentElement) and (not document.documentElement.hasAttribute("data-kd-app")):
            document.documentElement.setAttribute("data-kd-app", kdA)
    except Exception as e:
        # no page
        pass
    # Where OpenDB lives, worked out from this script's own address (works from every app and page)
    SCRIPT = ((((typeof(document)) != "undefined") and document.currentScript) and document.currentScript.src) or ""
    OPENDB = new URL("../opendb/", SCRIPT).href if SCRIPT else "../opendb/"
    # Gel highlights, the Annotator's tools: #R#text## #R#text#_ #R#text#~, plus its Gel Box #R#text#=, Corner Brackets #R#text#] Gel Select #R#text#- and Color Ink #R(text), in its 13 colors!
    HL_COLORS = [["R", "red"], ["O", "orange"], ["GL", "gold"], ["Y", "yellow"], ["L", "lime"], ["G", "green"], ["TU", "turquoise"], ["T", "teal"], ["C", "cyan"], ["B", "blue"], ["PR", "purple"], ["PK", "pink"], ["SL", "slate"]]
    HL_STYLES = [["##", ""], ["#_", " an-s-ul"], ["#~", " an-s-st"], ["#=", " an-s-bx"], ["#]", " an-s-cb"], ["#-", " an-s-sl"], ["#[", " an-s-br"], ["#>", " an-s-gu"], ["#[[", " an-s-db"]]
    HIGHLIGHTS = []
    js(r"""HL_COLORS.forEach(([k, c]) => HL_STYLES.forEach(([close, s]) => HIGHLIGHTS.push(['#' + k + '#', close, 'mark', 'an-hl an-hl-' + c + s])));""")
    # Color Ink, the Annotator's Color Ink pen: #R(text) writes the words in the color (its text has no parentheses)!
    js(r"""HL_COLORS.forEach(([k, c]) => HIGHLIGHTS.push(['#' + k + '(', ')', 'mark', 'an-hl an-hl-' + c + ' an-s-ink']));""")
    # every other Annotate style, by name: #R.halo(text)
    # Writeout's own trigger table: [open, close, tag, classes]
    TRIGGERS = [["=Y=", "=Y=", "span", "gel-orb gel-y"], ["=R=", "=R=", "span", "gel-orb gel-r"], ["=G=", "=G=", "span", "gel-orb gel-g"], ["=C=", "=C=", "span", "gel-orb gel-c"], ["=B=", "=B=", "span", "gel-orb gel-b"], ["=V=", "=V=", "span", "gel-orb gel-v"], ["=P=", "=P=", "span", "gel-orb gel-p"], ["=O=", "=O=", "span", "gel-orb gel-o"], ["=MG=", "=MG=", "span", "gel-orb gel-mg"], ["=LM=", "=LM=", "span", "gel-orb gel-lm"], ["=AQ=", "=AQ=", "span", "gel-orb gel-aq"], ["=SL=", "=SL=", "span", "gel-orb gel-sl"], [";RU;", ";RU;", "span", "gel-stone gel-st-ru"], [";CN;", ";CN;", "span", "gel-stone gel-st-cn"], [";AM;", ";AM;", "span", "gel-stone gel-st-am"], [";CT;", ";CT;", "span", "gel-stone gel-st-ct"], [";PD;", ";PD;", "span", "gel-stone gel-st-pd"], [";EM;", ";EM;", "span", "gel-stone gel-st-em"], [";JD;", ";JD;", "span", "gel-stone gel-st-jd"], [";TQ;", ";TQ;", "span", "gel-stone gel-st-tq"], [";TZ;", ";TZ;", "span", "gel-stone gel-st-tz"], [";SP;", ";SP;", "span", "gel-stone gel-st-sp"], [";LP;", ";LP;", "span", "gel-stone gel-st-lp"], [";AT;", ";AT;", "span", "gel-stone gel-st-at"], [";RQ;", ";RQ;", "span", "gel-stone gel-st-rq"], [";OX;", ";OX;", "span", "gel-stone gel-st-ox"], ["&&", "&&", "span", "spark-text"], ["&", "&", "span", "sparklet-text"], ["*sp(", ")", "span", "kd-spoiler"], ["~G~", "~G~", "span", "gel-green-flash"], ["~U~", "~U~", "span", "liquid-underline"], ["~B~", "~B~", "span", "glossy-border-badge"], ["~S~", "~S~", "span", "cyber-glow-spark"], ["~L~", "~L~", "span", "liquid-text-glow"], ["~M~", "~M~", "span", "reflected-text-block"], ["~E~", "~E~", "span", "embossed-glass-text"], ["~W~", "~W~", "span", "kinetic-wave-text"], ["`", "`", "code", ""], ["**", "**", "strong", ""], ["*", "*", "em", ""], ["!#R#", "#", "span", "aero-tag-chip tag-chip-r"], ["!#O#", "#", "span", "aero-tag-chip tag-chip-o"], ["!#GL#", "#", "span", "aero-tag-chip tag-chip-gl"], ["!#Y#", "#", "span", "aero-tag-chip tag-chip-y"], ["!#L#", "#", "span", "aero-tag-chip tag-chip-l"], ["!#G#", "#", "span", "aero-tag-chip tag-chip-g"], ["!#TU#", "#", "span", "aero-tag-chip tag-chip-tu"], ["!#T#", "#", "span", "aero-tag-chip tag-chip-t"], ["!#C#", "#", "span", "aero-tag-chip tag-chip-c"], ["!#B#", "#", "span", "aero-tag-chip tag-chip-b"], ["!#PR#", "#", "span", "aero-tag-chip tag-chip-pr"], ["!#PK#", "#", "span", "aero-tag-chip tag-chip-pk"], ["!#W#", "#", "span", "aero-tag-chip tag-chip-w"], ["!#FG#", "#", "span", "aero-tag-chip tag-chip-fg"], ["!#SL#", "#", "span", "aero-tag-chip tag-chip-sl"], ["!#BK#", "#", "span", "aero-tag-chip tag-chip-bk"], ["!#A#", "#", "span", "aero-tag-chip tag-chip-a"], ["#C#", "#", "span", "gel-bubble-chip gel-chip-cyan"], ["#O#", "#", "span", "gel-bubble-chip gel-chip-orange"], ["#G#", "#", "span", "gel-bubble-chip gel-chip-green"], ["#R#", "#", "span", "gel-bubble-chip gel-chip-red"], ["#PR#", "#", "span", "gel-bubble-chip gel-chip-purple"], ["#PK#", "#", "span", "gel-bubble-chip gel-chip-pink"], ["#Y#", "#", "span", "gel-bubble-chip gel-chip-yellow"], ["#B#", "#", "span", "gel-bubble-chip gel-chip-blue"], ["#L#", "#", "span", "gel-bubble-chip gel-chip-lime"], ["#T#", "#", "span", "gel-bubble-chip gel-chip-teal"], ["#GL#", "#", "span", "gel-bubble-chip gel-chip-gold"], ["#SL#", "#", "span", "gel-bubble-chip gel-chip-slate"], ["#W#", "#", "span", "gel-bubble-chip gel-chip-white"], ["#BK#", "#", "span", "gel-bubble-chip gel-chip-black"], ["#FG#", "#", "span", "gel-bubble-chip gel-chip-fog"], ["#TU#", "#", "span", "gel-bubble-chip gel-chip-turquoise"], ["#^R^", "^", "span", "gel-tab-chip gel-tab-red"], ["#^O^", "^", "span", "gel-tab-chip gel-tab-orange"], ["#^GL^", "^", "span", "gel-tab-chip gel-tab-gold"], ["#^Y^", "^", "span", "gel-tab-chip gel-tab-yellow"], ["#^L^", "^", "span", "gel-tab-chip gel-tab-lime"], ["#^G^", "^", "span", "gel-tab-chip gel-tab-green"], ["#^TU^", "^", "span", "gel-tab-chip gel-tab-turquoise"], ["#^T^", "^", "span", "gel-tab-chip gel-tab-teal"], ["#^C^", "^", "span", "gel-tab-chip gel-tab-cyan"], ["#^B^", "^", "span", "gel-tab-chip gel-tab-blue"], ["#^PR^", "^", "span", "gel-tab-chip gel-tab-purple"], ["#^PK^", "^", "span", "gel-tab-chip gel-tab-pink"], ["#^W^", "^", "span", "gel-tab-chip gel-tab-white"], ["#^FG^", "^", "span", "gel-tab-chip gel-tab-fog"], ["#^SL^", "^", "span", "gel-tab-chip gel-tab-slate"], ["#^BK^", "^", "span", "gel-tab-chip gel-tab-black"], ["#+R+", "+", "span", "gel-drop-chip gel-drop-red"], ["#+O+", "+", "span", "gel-drop-chip gel-drop-orange"], ["#+GL+", "+", "span", "gel-drop-chip gel-drop-gold"], ["#+Y+", "+", "span", "gel-drop-chip gel-drop-yellow"], ["#+L+", "+", "span", "gel-drop-chip gel-drop-lime"], ["#+G+", "+", "span", "gel-drop-chip gel-drop-green"], ["#+TU+", "+", "span", "gel-drop-chip gel-drop-turquoise"], ["#+T+", "+", "span", "gel-drop-chip gel-drop-teal"], ["#+C+", "+", "span", "gel-drop-chip gel-drop-cyan"], ["#+B+", "+", "span", "gel-drop-chip gel-drop-blue"], ["#+PR+", "+", "span", "gel-drop-chip gel-drop-purple"], ["#+PK+", "+", "span", "gel-drop-chip gel-drop-pink"], ["#+W+", "+", "span", "gel-drop-chip gel-drop-white"], ["#+FG+", "+", "span", "gel-drop-chip gel-drop-fog"], ["#+SL+", "+", "span", "gel-drop-chip gel-drop-slate"], ["#+BK+", "+", "span", "gel-drop-chip gel-drop-black"], ["#:R:", ":", "span", "gel-split-chip gel-split-red"], ["#:O:", ":", "span", "gel-split-chip gel-split-orange"], ["#:GL:", ":", "span", "gel-split-chip gel-split-gold"], ["#:Y:", ":", "span", "gel-split-chip gel-split-yellow"], ["#:L:", ":", "span", "gel-split-chip gel-split-lime"], ["#:G:", ":", "span", "gel-split-chip gel-split-green"], ["#:TU:", ":", "span", "gel-split-chip gel-split-turquoise"], ["#:T:", ":", "span", "gel-split-chip gel-split-teal"], ["#:C:", ":", "span", "gel-split-chip gel-split-cyan"], ["#:B:", ":", "span", "gel-split-chip gel-split-blue"], ["#:PR:", ":", "span", "gel-split-chip gel-split-purple"], ["#:PK:", ":", "span", "gel-split-chip gel-split-pink"], ["#:W:", ":", "span", "gel-split-chip gel-split-white"], ["#:FG:", ":", "span", "gel-split-chip gel-split-fog"], ["#:SL:", ":", "span", "gel-split-chip gel-split-slate"], ["#:BK:", ":", "span", "gel-split-chip gel-split-black"], ["#;R;", ";", "span", "gel-lens-chip gel-lens-red"], ["#;O;", ";", "span", "gel-lens-chip gel-lens-orange"], ["#;GL;", ";", "span", "gel-lens-chip gel-lens-gold"], ["#;Y;", ";", "span", "gel-lens-chip gel-lens-yellow"], ["#;L;", ";", "span", "gel-lens-chip gel-lens-lime"], ["#;G;", ";", "span", "gel-lens-chip gel-lens-green"], ["#;TU;", ";", "span", "gel-lens-chip gel-lens-turquoise"], ["#;T;", ";", "span", "gel-lens-chip gel-lens-teal"], ["#;C;", ";", "span", "gel-lens-chip gel-lens-cyan"], ["#;B;", ";", "span", "gel-lens-chip gel-lens-blue"], ["#;PR;", ";", "span", "gel-lens-chip gel-lens-purple"], ["#;PK;", ";", "span", "gel-lens-chip gel-lens-pink"], ["#;W;", ";", "span", "gel-lens-chip gel-lens-white"], ["#;FG;", ";", "span", "gel-lens-chip gel-lens-fog"], ["#;SL;", ";", "span", "gel-lens-chip gel-lens-slate"], ["#;BK;", ";", "span", "gel-lens-chip gel-lens-black"], ["#/R/", "/", "span", "jelly-chip jelly-red"], ["#/O/", "/", "span", "jelly-chip jelly-orange"], ["#/GL/", "/", "span", "jelly-chip jelly-gold"], ["#/Y/", "/", "span", "jelly-chip jelly-yellow"], ["#/L/", "/", "span", "jelly-chip jelly-lime"], ["#/G/", "/", "span", "jelly-chip jelly-green"], ["#/TU/", "/", "span", "jelly-chip jelly-turquoise"], ["#/T/", "/", "span", "jelly-chip jelly-teal"], ["#/C/", "/", "span", "jelly-chip jelly-cyan"], ["#/B/", "/", "span", "jelly-chip jelly-blue"], ["#/PR/", "/", "span", "jelly-chip jelly-purple"], ["#/PK/", "/", "span", "jelly-chip jelly-pink"], ["#/W/", "/", "span", "jelly-chip jelly-white"], ["#/FG/", "/", "span", "jelly-chip jelly-fog"], ["#/SL/", "/", "span", "jelly-chip jelly-slate"], ["#/BK/", "/", "span", "jelly-chip jelly-black"], ["#&R&", "&", "span", "gel-label-chip gel-label-red"], ["#&O&", "&", "span", "gel-label-chip gel-label-orange"], ["#&GL&", "&", "span", "gel-label-chip gel-label-gold"], ["#&Y&", "&", "span", "gel-label-chip gel-label-yellow"], ["#&L&", "&", "span", "gel-label-chip gel-label-lime"], ["#&G&", "&", "span", "gel-label-chip gel-label-green"], ["#&TU&", "&", "span", "gel-label-chip gel-label-turquoise"], ["#&T&", "&", "span", "gel-label-chip gel-label-teal"], ["#&C&", "&", "span", "gel-label-chip gel-label-cyan"], ["#&B&", "&", "span", "gel-label-chip gel-label-blue"], ["#&PR&", "&", "span", "gel-label-chip gel-label-purple"], ["#&PK&", "&", "span", "gel-label-chip gel-label-pink"], ["#&W&", "&", "span", "gel-label-chip gel-label-white"], ["#&FG&", "&", "span", "gel-label-chip gel-label-fog"], ["#&SL&", "&", "span", "gel-label-chip gel-label-slate"], ["#&BK&", "&", "span", "gel-label-chip gel-label-black"], ["#@R@", "@", "span", "gel-aqua-chip gel-aqua-red"], ["#@O@", "@", "span", "gel-aqua-chip gel-aqua-orange"], ["#@GL@", "@", "span", "gel-aqua-chip gel-aqua-gold"], ["#@Y@", "@", "span", "gel-aqua-chip gel-aqua-yellow"], ["#@L@", "@", "span", "gel-aqua-chip gel-aqua-lime"], ["#@G@", "@", "span", "gel-aqua-chip gel-aqua-green"], ["#@TU@", "@", "span", "gel-aqua-chip gel-aqua-turquoise"], ["#@T@", "@", "span", "gel-aqua-chip gel-aqua-teal"], ["#@C@", "@", "span", "gel-aqua-chip gel-aqua-cyan"], ["#@B@", "@", "span", "gel-aqua-chip gel-aqua-blue"], ["#@PR@", "@", "span", "gel-aqua-chip gel-aqua-purple"], ["#@PK@", "@", "span", "gel-aqua-chip gel-aqua-pink"], ["#@W@", "@", "span", "gel-aqua-chip gel-aqua-white"], ["#@FG@", "@", "span", "gel-aqua-chip gel-aqua-fog"], ["#@SL@", "@", "span", "gel-aqua-chip gel-aqua-slate"], ["#@BK@", "@", "span", "gel-aqua-chip gel-aqua-black"], ["-#R#", "#", "span", "gel-glacier-chip gel-glacier-red"], ["-#O#", "#", "span", "gel-glacier-chip gel-glacier-orange"], ["-#GL#", "#", "span", "gel-glacier-chip gel-glacier-gold"], ["-#Y#", "#", "span", "gel-glacier-chip gel-glacier-yellow"], ["-#L#", "#", "span", "gel-glacier-chip gel-glacier-lime"], ["-#G#", "#", "span", "gel-glacier-chip gel-glacier-green"], ["-#TU#", "#", "span", "gel-glacier-chip gel-glacier-turquoise"], ["-#T#", "#", "span", "gel-glacier-chip gel-glacier-teal"], ["-#C#", "#", "span", "gel-glacier-chip gel-glacier-cyan"], ["-#B#", "#", "span", "gel-glacier-chip gel-glacier-blue"], ["-#PR#", "#", "span", "gel-glacier-chip gel-glacier-purple"], ["-#PK#", "#", "span", "gel-glacier-chip gel-glacier-pink"], ["-#W#", "#", "span", "gel-glacier-chip gel-glacier-white"], ["-#FG#", "#", "span", "gel-glacier-chip gel-glacier-fog"], ["-#SL#", "#", "span", "gel-glacier-chip gel-glacier-slate"], ["-#BK#", "#", "span", "gel-glacier-chip gel-glacier-black"], ["%floor.R(", ")", "span", "gel-floor-chip floor-chip-red"], ["%floor.O(", ")", "span", "gel-floor-chip floor-chip-orange"], ["%floor.GL(", ")", "span", "gel-floor-chip floor-chip-amber"], ["%floor.Y(", ")", "span", "gel-floor-chip floor-chip-amber"], ["%floor.L(", ")", "span", "gel-floor-chip floor-chip-green"], ["%floor.G(", ")", "span", "gel-floor-chip floor-chip-green"], ["%floor.TU(", ")", "span", "gel-floor-chip floor-chip-cyan"], ["%floor.T(", ")", "span", "gel-floor-chip floor-chip-cyan"], ["%floor.C(", ")", "span", "gel-floor-chip floor-chip-cyan"], ["%floor.B(", ")", "span", "gel-floor-chip floor-chip-blue"], ["%floor.PR(", ")", "span", "gel-floor-chip floor-chip-purple"], ["%floor.PK(", ")", "span", "gel-floor-chip floor-chip-pink"], ["%edge.R(", ")", "span", "gel-dual-chip lens-chip-red"], ["%edge.O(", ")", "span", "gel-dual-chip lens-chip-orange"], ["%edge.GL(", ")", "span", "gel-dual-chip lens-chip-amber"], ["%edge.Y(", ")", "span", "gel-dual-chip lens-chip-amber"], ["%edge.L(", ")", "span", "gel-dual-chip lens-chip-green"], ["%edge.G(", ")", "span", "gel-dual-chip lens-chip-green"], ["%edge.TU(", ")", "span", "gel-dual-chip lens-chip-cyan"], ["%edge.T(", ")", "span", "gel-dual-chip lens-chip-cyan"], ["%edge.C(", ")", "span", "gel-dual-chip lens-chip-cyan"], ["%edge.B(", ")", "span", "gel-dual-chip lens-chip-blue"], ["%edge.PR(", ")", "span", "gel-dual-chip lens-chip-purple"], ["%edge.PK(", ")", "span", "gel-dual-chip lens-chip-pink"], ["%bingo.R(", ")", "span", "gel-bingo-chip bingo-chip-red"], ["%bingo.O(", ")", "span", "gel-bingo-chip bingo-chip-orange"], ["%bingo.GL(", ")", "span", "gel-bingo-chip bingo-chip-gold"], ["%bingo.Y(", ")", "span", "gel-bingo-chip bingo-chip-amber"], ["%bingo.L(", ")", "span", "gel-bingo-chip bingo-chip-lime"], ["%bingo.G(", ")", "span", "gel-bingo-chip bingo-chip-green"], ["%bingo.TU(", ")", "span", "gel-bingo-chip bingo-chip-turquoise"], ["%bingo.T(", ")", "span", "gel-bingo-chip bingo-chip-teal"], ["%bingo.C(", ")", "span", "gel-bingo-chip bingo-chip-cyan"], ["%bingo.B(", ")", "span", "gel-bingo-chip bingo-chip-blue"], ["%bingo.PR(", ")", "span", "gel-bingo-chip bingo-chip-purple"], ["%bingo.PK(", ")", "span", "gel-bingo-chip bingo-chip-pink"], ["%bingo.W(", ")", "span", "gel-bingo-chip bingo-chip-quartz"], ["%bingo.FG(", ")", "span", "gel-bingo-chip bingo-chip-foggy"], ["%bingo.SL(", ")", "span", "gel-bingo-chip bingo-chip-slate"], ["%bingo.BK(", ")", "span", "gel-bingo-chip bingo-chip-void"], ["%game.R(", ")", "span", "gel-game-chip game-chip-red"], ["%game.O(", ")", "span", "gel-game-chip game-chip-orange"], ["%game.GL(", ")", "span", "gel-game-chip game-chip-amber"], ["%game.Y(", ")", "span", "gel-game-chip game-chip-amber"], ["%game.L(", ")", "span", "gel-game-chip game-chip-green"], ["%game.G(", ")", "span", "gel-game-chip game-chip-green"], ["%game.TU(", ")", "span", "gel-game-chip game-chip-cyan"], ["%game.T(", ")", "span", "gel-game-chip game-chip-cyan"], ["%game.C(", ")", "span", "gel-game-chip game-chip-cyan"], ["%game.B(", ")", "span", "gel-game-chip game-chip-blue"], ["%game.PR(", ")", "span", "gel-game-chip game-chip-purple"], ["%game.PK(", ")", "span", "gel-game-chip game-chip-pink"], ["%sea.R(", ")", "span", "sea-glass-chip seaglass-chip-red"], ["%sea.O(", ")", "span", "sea-glass-chip seaglass-chip-orange"], ["%sea.GL(", ")", "span", "sea-glass-chip seaglass-chip-gold"], ["%sea.Y(", ")", "span", "sea-glass-chip seaglass-chip-amber"], ["%sea.L(", ")", "span", "sea-glass-chip seaglass-chip-lime"], ["%sea.G(", ")", "span", "sea-glass-chip seaglass-chip-green"], ["%sea.TU(", ")", "span", "sea-glass-chip seaglass-chip-turquoise"], ["%sea.T(", ")", "span", "sea-glass-chip seaglass-chip-teal"], ["%sea.C(", ")", "span", "sea-glass-chip seaglass-chip-cyan"], ["%sea.B(", ")", "span", "sea-glass-chip seaglass-chip-blue"], ["%sea.PR(", ")", "span", "sea-glass-chip seaglass-chip-purple"], ["%sea.PK(", ")", "span", "sea-glass-chip seaglass-chip-pink"], ["%sea.W(", ")", "span", "sea-glass-chip seaglass-chip-quartz"], ["%sea.FG(", ")", "span", "sea-glass-chip seaglass-chip-foggy"], ["%sea.SL(", ")", "span", "sea-glass-chip seaglass-chip-slate"], ["%cling.R(", ")", "span", "gel-cling-chip cling-chip-red"], ["%cling.O(", ")", "span", "gel-cling-chip cling-chip-orange"], ["%cling.GL(", ")", "span", "gel-cling-chip cling-chip-amber"], ["%cling.Y(", ")", "span", "gel-cling-chip cling-chip-amber"], ["%cling.L(", ")", "span", "gel-cling-chip cling-chip-green"], ["%cling.G(", ")", "span", "gel-cling-chip cling-chip-green"], ["%cling.TU(", ")", "span", "gel-cling-chip cling-chip-cyan"], ["%cling.T(", ")", "span", "gel-cling-chip cling-chip-cyan"], ["%cling.C(", ")", "span", "gel-cling-chip cling-chip-cyan"], ["%cling.B(", ")", "span", "gel-cling-chip cling-chip-blue"], ["%cling.PR(", ")", "span", "gel-cling-chip cling-chip-purple"], ["%cling.PK(", ")", "span", "gel-cling-chip cling-chip-pink"], ["%milk.R(", ")", "span", "milk-gel mg-R"], ["%milk.CR(", ")", "span", "milk-gel mg-CR"], ["%milk.CO(", ")", "span", "milk-gel mg-CO"], ["%milk.O(", ")", "span", "milk-gel mg-O"], ["%milk.GL(", ")", "span", "milk-gel mg-GL"], ["%milk.Y(", ")", "span", "milk-gel mg-Y"], ["%milk.V(", ")", "span", "milk-gel mg-V"], ["%milk.L(", ")", "span", "milk-gel mg-L"], ["%milk.M(", ")", "span", "milk-gel mg-M"], ["%milk.G(", ")", "span", "milk-gel mg-G"], ["%milk.TU(", ")", "span", "milk-gel mg-TU"], ["%milk.C(", ")", "span", "milk-gel mg-C"], ["%milk.S(", ")", "span", "milk-gel mg-S"], ["%milk.B(", ")", "span", "milk-gel mg-B"], ["%milk.IN(", ")", "span", "milk-gel mg-IN"], ["%milk.PR(", ")", "span", "milk-gel mg-PR"], ["%milk.MG(", ")", "span", "milk-gel mg-MG"], ["%milk.PK(", ")", "span", "milk-gel mg-PK"], ["%milk.W(", ")", "span", "milk-gel mg-W"], ["%milk.SL(", ")", "span", "milk-gel mg-SL"], ["%floor.red(", ")", "span", "gel-floor-chip floor-chip-red"], ["%floor.orange(", ")", "span", "gel-floor-chip floor-chip-orange"], ["%floor.amber(", ")", "span", "gel-floor-chip floor-chip-amber"], ["%floor.green(", ")", "span", "gel-floor-chip floor-chip-green"], ["%floor.cyan(", ")", "span", "gel-floor-chip floor-chip-cyan"], ["%floor.blue(", ")", "span", "gel-floor-chip floor-chip-blue"], ["%floor.purple(", ")", "span", "gel-floor-chip floor-chip-purple"], ["%floor.pink(", ")", "span", "gel-floor-chip floor-chip-pink"], ["%edge.red(", ")", "span", "gel-dual-chip lens-chip-red"], ["%edge.orange(", ")", "span", "gel-dual-chip lens-chip-orange"], ["%edge.amber(", ")", "span", "gel-dual-chip lens-chip-amber"], ["%edge.green(", ")", "span", "gel-dual-chip lens-chip-green"], ["%edge.cyan(", ")", "span", "gel-dual-chip lens-chip-cyan"], ["%edge.blue(", ")", "span", "gel-dual-chip lens-chip-blue"], ["%edge.purple(", ")", "span", "gel-dual-chip lens-chip-purple"], ["%edge.pink(", ")", "span", "gel-dual-chip lens-chip-pink"], ["%bingo.red(", ")", "span", "gel-bingo-chip bingo-chip-red"], ["%bingo.orange(", ")", "span", "gel-bingo-chip bingo-chip-orange"], ["%bingo.amber(", ")", "span", "gel-bingo-chip bingo-chip-amber"], ["%bingo.green(", ")", "span", "gel-bingo-chip bingo-chip-green"], ["%bingo.cyan(", ")", "span", "gel-bingo-chip bingo-chip-cyan"], ["%bingo.blue(", ")", "span", "gel-bingo-chip bingo-chip-blue"], ["%bingo.purple(", ")", "span", "gel-bingo-chip bingo-chip-purple"], ["%bingo.pink(", ")", "span", "gel-bingo-chip bingo-chip-pink"], ["%bingo.gold(", ")", "span", "gel-bingo-chip bingo-chip-gold"], ["%bingo.lime(", ")", "span", "gel-bingo-chip bingo-chip-lime"], ["%bingo.turquoise(", ")", "span", "gel-bingo-chip bingo-chip-turquoise"], ["%bingo.teal(", ")", "span", "gel-bingo-chip bingo-chip-teal"], ["%bingo.quartz(", ")", "span", "gel-bingo-chip bingo-chip-quartz"], ["%bingo.foggy(", ")", "span", "gel-bingo-chip bingo-chip-foggy"], ["%bingo.slate(", ")", "span", "gel-bingo-chip bingo-chip-slate"], ["%bingo.void(", ")", "span", "gel-bingo-chip bingo-chip-void"], ["%game.red(", ")", "span", "gel-game-chip game-chip-red"], ["%game.orange(", ")", "span", "gel-game-chip game-chip-orange"], ["%game.amber(", ")", "span", "gel-game-chip game-chip-amber"], ["%game.green(", ")", "span", "gel-game-chip game-chip-green"], ["%game.cyan(", ")", "span", "gel-game-chip game-chip-cyan"], ["%game.blue(", ")", "span", "gel-game-chip game-chip-blue"], ["%game.purple(", ")", "span", "gel-game-chip game-chip-purple"], ["%game.pink(", ")", "span", "gel-game-chip game-chip-pink"], ["%sea.red(", ")", "span", "sea-glass-chip seaglass-chip-red"], ["%sea.orange(", ")", "span", "sea-glass-chip seaglass-chip-orange"], ["%sea.amber(", ")", "span", "sea-glass-chip seaglass-chip-amber"], ["%sea.green(", ")", "span", "sea-glass-chip seaglass-chip-green"], ["%sea.cyan(", ")", "span", "sea-glass-chip seaglass-chip-cyan"], ["%sea.blue(", ")", "span", "sea-glass-chip seaglass-chip-blue"], ["%sea.purple(", ")", "span", "sea-glass-chip seaglass-chip-purple"], ["%sea.pink(", ")", "span", "sea-glass-chip seaglass-chip-pink"], ["%sea.gold(", ")", "span", "sea-glass-chip seaglass-chip-gold"], ["%sea.lime(", ")", "span", "sea-glass-chip seaglass-chip-lime"], ["%sea.turquoise(", ")", "span", "sea-glass-chip seaglass-chip-turquoise"], ["%sea.teal(", ")", "span", "sea-glass-chip seaglass-chip-teal"], ["%sea.quartz(", ")", "span", "sea-glass-chip seaglass-chip-quartz"], ["%sea.foggy(", ")", "span", "sea-glass-chip seaglass-chip-foggy"], ["%sea.slate(", ")", "span", "sea-glass-chip seaglass-chip-slate"], ["%sea.rose(", ")", "span", "sea-glass-chip seaglass-chip-rose"], ["%cling.red(", ")", "span", "gel-cling-chip cling-chip-red"], ["%cling.orange(", ")", "span", "gel-cling-chip cling-chip-orange"], ["%cling.amber(", ")", "span", "gel-cling-chip cling-chip-amber"], ["%cling.green(", ")", "span", "gel-cling-chip cling-chip-green"], ["%cling.cyan(", ")", "span", "gel-cling-chip cling-chip-cyan"], ["%cling.blue(", ")", "span", "gel-cling-chip cling-chip-blue"], ["%cling.purple(", ")", "span", "gel-cling-chip cling-chip-purple"], ["%cling.pink(", ")", "span", "gel-cling-chip cling-chip-pink"], ["%prism.1(", ")", "span", "prism-cap pr-1"], ["%prism.2(", ")", "span", "prism-cap pr-2"], ["%prism.3(", ")", "span", "prism-cap pr-3"], ["%prism.4(", ")", "span", "prism-cap pr-4"], ["%prism.5(", ")", "span", "prism-cap pr-5"], ["%prism.6(", ")", "span", "prism-cap pr-6"], ["%prism.7(", ")", "span", "prism-cap pr-7"], ["%prism.8(", ")", "span", "prism-cap pr-8"], ["%prism.9(", ")", "span", "prism-cap pr-9"], ["%prism.10(", ")", "span", "prism-cap pr-10"], ["%prism.11(", ")", "span", "prism-cap pr-11"], ["%prism.12(", ")", "span", "prism-cap pr-12"], ["%prism.13(", ")", "span", "prism-cap pr-13"], ["%prism.14(", ")", "span", "prism-cap pr-14"], ["%prism.15(", ")", "span", "prism-cap pr-15"], ["%prism.16(", ")", "span", "prism-cap pr-16"], ["%prism.17(", ")", "span", "prism-cap pr-17"], ["%prism.18(", ")", "span", "prism-cap pr-18"], ["%prism.19(", ")", "span", "prism-cap pr-19"], ["%prism.20(", ")", "span", "prism-cap pr-20"], ["%jelly.R(", ")", "span", "jelly-bub jb-R"], ["%jelly.CR(", ")", "span", "jelly-bub jb-CR"], ["%jelly.CO(", ")", "span", "jelly-bub jb-CO"], ["%jelly.O(", ")", "span", "jelly-bub jb-O"], ["%jelly.AM(", ")", "span", "jelly-bub jb-AM"], ["%jelly.Y(", ")", "span", "jelly-bub jb-Y"], ["%jelly.V(", ")", "span", "jelly-bub jb-V"], ["%jelly.LM(", ")", "span", "jelly-bub jb-LM"], ["%jelly.M(", ")", "span", "jelly-bub jb-M"], ["%jelly.EM(", ")", "span", "jelly-bub jb-EM"], ["%jelly.T(", ")", "span", "jelly-bub jb-T"], ["%jelly.AQ(", ")", "span", "jelly-bub jb-AQ"], ["%jelly.S(", ")", "span", "jelly-bub jb-S"], ["%jelly.B(", ")", "span", "jelly-bub jb-B"], ["%jelly.IN(", ")", "span", "jelly-bub jb-IN"], ["%jelly.PU(", ")", "span", "jelly-bub jb-PU"], ["%jelly.MG(", ")", "span", "jelly-bub jb-MG"], ["%jelly.P(", ")", "span", "jelly-bub jb-P"], ["%jelly.SL(", ")", "span", "jelly-bub jb-SL"], ["%jelly.IC(", ")", "span", "jelly-bub jb-IC"], ["#];R];", "];", "span", "gel-sweep-chip gel-sweep-red"], ["#];O];", "];", "span", "gel-sweep-chip gel-sweep-orange"], ["#];GL];", "];", "span", "gel-sweep-chip gel-sweep-gold"], ["#];Y];", "];", "span", "gel-sweep-chip gel-sweep-yellow"], ["#];L];", "];", "span", "gel-sweep-chip gel-sweep-lime"], ["#];G];", "];", "span", "gel-sweep-chip gel-sweep-green"], ["#];TU];", "];", "span", "gel-sweep-chip gel-sweep-turquoise"], ["#];T];", "];", "span", "gel-sweep-chip gel-sweep-teal"], ["#];C];", "];", "span", "gel-sweep-chip gel-sweep-cyan"], ["#];B];", "];", "span", "gel-sweep-chip gel-sweep-blue"], ["#];PR];", "];", "span", "gel-sweep-chip gel-sweep-purple"], ["#];PK];", "];", "span", "gel-sweep-chip gel-sweep-pink"], ["#];W];", "];", "span", "gel-sweep-chip gel-sweep-white"], ["#];FG];", "];", "span", "gel-sweep-chip gel-sweep-fog"], ["#];SL];", "];", "span", "gel-sweep-chip gel-sweep-slate"], ["#];BK];", "];", "span", "gel-sweep-chip gel-sweep-black"], ["#,;R,;", ",;", "span", "gel-stripey-chip gel-stripey-red"], ["#,;O,;", ",;", "span", "gel-stripey-chip gel-stripey-orange"], ["#,;GL,;", ",;", "span", "gel-stripey-chip gel-stripey-gold"], ["#,;Y,;", ",;", "span", "gel-stripey-chip gel-stripey-yellow"], ["#,;L,;", ",;", "span", "gel-stripey-chip gel-stripey-lime"], ["#,;G,;", ",;", "span", "gel-stripey-chip gel-stripey-green"], ["#,;TU,;", ",;", "span", "gel-stripey-chip gel-stripey-turquoise"], ["#,;T,;", ",;", "span", "gel-stripey-chip gel-stripey-teal"], ["#,;C,;", ",;", "span", "gel-stripey-chip gel-stripey-cyan"], ["#,;B,;", ",;", "span", "gel-stripey-chip gel-stripey-blue"], ["#,;PR,;", ",;", "span", "gel-stripey-chip gel-stripey-purple"], ["#,;PK,;", ",;", "span", "gel-stripey-chip gel-stripey-pink"], ["#,;W,;", ",;", "span", "gel-stripey-chip gel-stripey-white"], ["#,;FG,;", ",;", "span", "gel-stripey-chip gel-stripey-fog"], ["#,;SL,;", ",;", "span", "gel-stripey-chip gel-stripey-slate"], ["#,;BK,;", ",;", "span", "gel-stripey-chip gel-stripey-black"], ["#_;R_;", "_;", "span", "gel-dotty-chip gel-dotty-red"], ["#_;O_;", "_;", "span", "gel-dotty-chip gel-dotty-orange"], ["#_;GL_;", "_;", "span", "gel-dotty-chip gel-dotty-gold"], ["#_;Y_;", "_;", "span", "gel-dotty-chip gel-dotty-yellow"], ["#_;L_;", "_;", "span", "gel-dotty-chip gel-dotty-lime"], ["#_;G_;", "_;", "span", "gel-dotty-chip gel-dotty-green"], ["#_;TU_;", "_;", "span", "gel-dotty-chip gel-dotty-turquoise"], ["#_;T_;", "_;", "span", "gel-dotty-chip gel-dotty-teal"], ["#_;C_;", "_;", "span", "gel-dotty-chip gel-dotty-cyan"], ["#_;B_;", "_;", "span", "gel-dotty-chip gel-dotty-blue"], ["#_;PR_;", "_;", "span", "gel-dotty-chip gel-dotty-purple"], ["#_;PK_;", "_;", "span", "gel-dotty-chip gel-dotty-pink"], ["#_;W_;", "_;", "span", "gel-dotty-chip gel-dotty-white"], ["#_;FG_;", "_;", "span", "gel-dotty-chip gel-dotty-fog"], ["#_;SL_;", "_;", "span", "gel-dotty-chip gel-dotty-slate"], ["#_;BK_;", "_;", "span", "gel-dotty-chip gel-dotty-black"], ["#>;R>;", ">;", "span", "gel-cushion-chip gel-cushion-red"], ["#>;O>;", ">;", "span", "gel-cushion-chip gel-cushion-orange"], ["#>;GL>;", ">;", "span", "gel-cushion-chip gel-cushion-gold"], ["#>;Y>;", ">;", "span", "gel-cushion-chip gel-cushion-yellow"], ["#>;L>;", ">;", "span", "gel-cushion-chip gel-cushion-lime"], ["#>;G>;", ">;", "span", "gel-cushion-chip gel-cushion-green"], ["#>;TU>;", ">;", "span", "gel-cushion-chip gel-cushion-turquoise"], ["#>;T>;", ">;", "span", "gel-cushion-chip gel-cushion-teal"], ["#>;C>;", ">;", "span", "gel-cushion-chip gel-cushion-cyan"], ["#>;B>;", ">;", "span", "gel-cushion-chip gel-cushion-blue"], ["#>;PR>;", ">;", "span", "gel-cushion-chip gel-cushion-purple"], ["#>;PK>;", ">;", "span", "gel-cushion-chip gel-cushion-pink"], ["#>;W>;", ">;", "span", "gel-cushion-chip gel-cushion-white"], ["#>;FG>;", ">;", "span", "gel-cushion-chip gel-cushion-fog"], ["#>;SL>;", ">;", "span", "gel-cushion-chip gel-cushion-slate"], ["#>;BK>;", ">;", "span", "gel-cushion-chip gel-cushion-black"], ["#-;R-;", "-;", "span", "gel-aurora-chip gel-aurora-red"], ["#-;O-;", "-;", "span", "gel-aurora-chip gel-aurora-orange"], ["#-;GL-;", "-;", "span", "gel-aurora-chip gel-aurora-gold"], ["#-;Y-;", "-;", "span", "gel-aurora-chip gel-aurora-yellow"], ["#-;L-;", "-;", "span", "gel-aurora-chip gel-aurora-lime"], ["#-;G-;", "-;", "span", "gel-aurora-chip gel-aurora-green"], ["#-;TU-;", "-;", "span", "gel-aurora-chip gel-aurora-turquoise"], ["#-;T-;", "-;", "span", "gel-aurora-chip gel-aurora-teal"], ["#-;C-;", "-;", "span", "gel-aurora-chip gel-aurora-cyan"], ["#-;B-;", "-;", "span", "gel-aurora-chip gel-aurora-blue"], ["#-;PR-;", "-;", "span", "gel-aurora-chip gel-aurora-purple"], ["#-;PK-;", "-;", "span", "gel-aurora-chip gel-aurora-pink"], ["#-;W-;", "-;", "span", "gel-aurora-chip gel-aurora-white"], ["#-;FG-;", "-;", "span", "gel-aurora-chip gel-aurora-fog"], ["#-;SL-;", "-;", "span", "gel-aurora-chip gel-aurora-slate"], ["#-;BK-;", "-;", "span", "gel-aurora-chip gel-aurora-black"], ["#?;R?;", "?;", "span", "gel-sorbet-chip gel-sorbet-red"], ["#?;O?;", "?;", "span", "gel-sorbet-chip gel-sorbet-orange"], ["#?;GL?;", "?;", "span", "gel-sorbet-chip gel-sorbet-gold"], ["#?;Y?;", "?;", "span", "gel-sorbet-chip gel-sorbet-yellow"], ["#?;L?;", "?;", "span", "gel-sorbet-chip gel-sorbet-lime"], ["#?;G?;", "?;", "span", "gel-sorbet-chip gel-sorbet-green"], ["#?;TU?;", "?;", "span", "gel-sorbet-chip gel-sorbet-turquoise"], ["#?;T?;", "?;", "span", "gel-sorbet-chip gel-sorbet-teal"], ["#?;C?;", "?;", "span", "gel-sorbet-chip gel-sorbet-cyan"], ["#?;B?;", "?;", "span", "gel-sorbet-chip gel-sorbet-blue"], ["#?;PR?;", "?;", "span", "gel-sorbet-chip gel-sorbet-purple"], ["#?;PK?;", "?;", "span", "gel-sorbet-chip gel-sorbet-pink"], ["#?;W?;", "?;", "span", "gel-sorbet-chip gel-sorbet-white"], ["#?;FG?;", "?;", "span", "gel-sorbet-chip gel-sorbet-fog"], ["#?;SL?;", "?;", "span", "gel-sorbet-chip gel-sorbet-slate"], ["#?;BK?;", "?;", "span", "gel-sorbet-chip gel-sorbet-black"], ["#.;R.;", ".;", "span", "gel-marble-chip gel-marble-red"], ["#.;O.;", ".;", "span", "gel-marble-chip gel-marble-orange"], ["#.;GL.;", ".;", "span", "gel-marble-chip gel-marble-gold"], ["#.;Y.;", ".;", "span", "gel-marble-chip gel-marble-yellow"], ["#.;L.;", ".;", "span", "gel-marble-chip gel-marble-lime"], ["#.;G.;", ".;", "span", "gel-marble-chip gel-marble-green"], ["#.;TU.;", ".;", "span", "gel-marble-chip gel-marble-turquoise"], ["#.;T.;", ".;", "span", "gel-marble-chip gel-marble-teal"], ["#.;C.;", ".;", "span", "gel-marble-chip gel-marble-cyan"], ["#.;B.;", ".;", "span", "gel-marble-chip gel-marble-blue"], ["#.;PR.;", ".;", "span", "gel-marble-chip gel-marble-purple"], ["#.;PK.;", ".;", "span", "gel-marble-chip gel-marble-pink"], ["#.;W.;", ".;", "span", "gel-marble-chip gel-marble-white"], ["#.;FG.;", ".;", "span", "gel-marble-chip gel-marble-fog"], ["#.;SL.;", ".;", "span", "gel-marble-chip gel-marble-slate"], ["#.;BK.;", ".;", "span", "gel-marble-chip gel-marble-black"], ["#(;R(;", "(;", "span", "gel-pop-chip gel-pop-red"], ["#(;O(;", "(;", "span", "gel-pop-chip gel-pop-orange"], ["#(;GL(;", "(;", "span", "gel-pop-chip gel-pop-gold"], ["#(;Y(;", "(;", "span", "gel-pop-chip gel-pop-yellow"], ["#(;L(;", "(;", "span", "gel-pop-chip gel-pop-lime"], ["#(;G(;", "(;", "span", "gel-pop-chip gel-pop-green"], ["#(;TU(;", "(;", "span", "gel-pop-chip gel-pop-turquoise"], ["#(;T(;", "(;", "span", "gel-pop-chip gel-pop-teal"], ["#(;C(;", "(;", "span", "gel-pop-chip gel-pop-cyan"], ["#(;B(;", "(;", "span", "gel-pop-chip gel-pop-blue"], ["#(;PR(;", "(;", "span", "gel-pop-chip gel-pop-purple"], ["#(;PK(;", "(;", "span", "gel-pop-chip gel-pop-pink"], ["#(;W(;", "(;", "span", "gel-pop-chip gel-pop-white"], ["#(;FG(;", "(;", "span", "gel-pop-chip gel-pop-fog"], ["#(;SL(;", "(;", "span", "gel-pop-chip gel-pop-slate"], ["#(;BK(;", "(;", "span", "gel-pop-chip gel-pop-black"], ["#/;R/;", "/;", "span", "gel-keyline-chip gel-keyline-red"], ["#/;O/;", "/;", "span", "gel-keyline-chip gel-keyline-orange"], ["#/;GL/;", "/;", "span", "gel-keyline-chip gel-keyline-gold"], ["#/;Y/;", "/;", "span", "gel-keyline-chip gel-keyline-yellow"], ["#/;L/;", "/;", "span", "gel-keyline-chip gel-keyline-lime"], ["#/;G/;", "/;", "span", "gel-keyline-chip gel-keyline-green"], ["#/;TU/;", "/;", "span", "gel-keyline-chip gel-keyline-turquoise"], ["#/;T/;", "/;", "span", "gel-keyline-chip gel-keyline-teal"], ["#/;C/;", "/;", "span", "gel-keyline-chip gel-keyline-cyan"], ["#/;B/;", "/;", "span", "gel-keyline-chip gel-keyline-blue"], ["#/;PR/;", "/;", "span", "gel-keyline-chip gel-keyline-purple"], ["#/;PK/;", "/;", "span", "gel-keyline-chip gel-keyline-pink"], ["#/;W/;", "/;", "span", "gel-keyline-chip gel-keyline-white"], ["#/;FG/;", "/;", "span", "gel-keyline-chip gel-keyline-fog"], ["#/;SL/;", "/;", "span", "gel-keyline-chip gel-keyline-slate"], ["#/;BK/;", "/;", "span", "gel-keyline-chip gel-keyline-black"], ["#<;R<;", "<;", "span", "gel-leaf-chip gel-leaf-red"], ["#<;O<;", "<;", "span", "gel-leaf-chip gel-leaf-orange"], ["#<;GL<;", "<;", "span", "gel-leaf-chip gel-leaf-gold"], ["#<;Y<;", "<;", "span", "gel-leaf-chip gel-leaf-yellow"], ["#<;L<;", "<;", "span", "gel-leaf-chip gel-leaf-lime"], ["#<;G<;", "<;", "span", "gel-leaf-chip gel-leaf-green"], ["#<;TU<;", "<;", "span", "gel-leaf-chip gel-leaf-turquoise"], ["#<;T<;", "<;", "span", "gel-leaf-chip gel-leaf-teal"], ["#<;C<;", "<;", "span", "gel-leaf-chip gel-leaf-cyan"], ["#<;B<;", "<;", "span", "gel-leaf-chip gel-leaf-blue"], ["#<;PR<;", "<;", "span", "gel-leaf-chip gel-leaf-purple"], ["#<;PK<;", "<;", "span", "gel-leaf-chip gel-leaf-pink"], ["#<;W<;", "<;", "span", "gel-leaf-chip gel-leaf-white"], ["#<;FG<;", "<;", "span", "gel-leaf-chip gel-leaf-fog"], ["#<;SL<;", "<;", "span", "gel-leaf-chip gel-leaf-slate"], ["#<;BK<;", "<;", "span", "gel-leaf-chip gel-leaf-black"], ["#@;R@;", "@;", "span", "gel-sachet-chip gel-sachet-red"], ["#@;O@;", "@;", "span", "gel-sachet-chip gel-sachet-orange"], ["#@;GL@;", "@;", "span", "gel-sachet-chip gel-sachet-gold"], ["#@;Y@;", "@;", "span", "gel-sachet-chip gel-sachet-yellow"], ["#@;L@;", "@;", "span", "gel-sachet-chip gel-sachet-lime"], ["#@;G@;", "@;", "span", "gel-sachet-chip gel-sachet-green"], ["#@;TU@;", "@;", "span", "gel-sachet-chip gel-sachet-turquoise"], ["#@;T@;", "@;", "span", "gel-sachet-chip gel-sachet-teal"], ["#@;C@;", "@;", "span", "gel-sachet-chip gel-sachet-cyan"], ["#@;B@;", "@;", "span", "gel-sachet-chip gel-sachet-blue"], ["#@;PR@;", "@;", "span", "gel-sachet-chip gel-sachet-purple"], ["#@;PK@;", "@;", "span", "gel-sachet-chip gel-sachet-pink"], ["#@;W@;", "@;", "span", "gel-sachet-chip gel-sachet-white"], ["#@;FG@;", "@;", "span", "gel-sachet-chip gel-sachet-fog"], ["#@;SL@;", "@;", "span", "gel-sachet-chip gel-sachet-slate"], ["#@;BK@;", "@;", "span", "gel-sachet-chip gel-sachet-black"], ["#:,R:,", ":,", "span", "gel-satin-chip gel-aero-red"], ["#:,O:,", ":,", "span", "gel-satin-chip gel-aero-orange"], ["#:,GL:,", ":,", "span", "gel-satin-chip gel-aero-gold"], ["#:,Y:,", ":,", "span", "gel-satin-chip gel-aero-yellow"], ["#:,L:,", ":,", "span", "gel-satin-chip gel-aero-lime"], ["#:,G:,", ":,", "span", "gel-satin-chip gel-aero-green"], ["#:,TU:,", ":,", "span", "gel-satin-chip gel-aero-turquoise"], ["#:,T:,", ":,", "span", "gel-satin-chip gel-aero-teal"], ["#:,C:,", ":,", "span", "gel-satin-chip gel-aero-cyan"], ["#:,B:,", ":,", "span", "gel-satin-chip gel-aero-blue"], ["#:,PR:,", ":,", "span", "gel-satin-chip gel-aero-purple"], ["#:,PK:,", ":,", "span", "gel-satin-chip gel-aero-pink"], ["#:,W:,", ":,", "span", "gel-satin-chip gel-aero-white"], ["#:,FG:,", ":,", "span", "gel-satin-chip gel-aero-fog"], ["#:,SL:,", ":,", "span", "gel-satin-chip gel-aero-slate"], ["#:,BK:,", ":,", "span", "gel-satin-chip gel-aero-black"], ["#;,R;,", ";,", "span", "gel-gmist-chip gel-aero-red"], ["#;,O;,", ";,", "span", "gel-gmist-chip gel-aero-orange"], ["#;,GL;,", ";,", "span", "gel-gmist-chip gel-aero-gold"], ["#;,Y;,", ";,", "span", "gel-gmist-chip gel-aero-yellow"], ["#;,L;,", ";,", "span", "gel-gmist-chip gel-aero-lime"], ["#;,G;,", ";,", "span", "gel-gmist-chip gel-aero-green"], ["#;,TU;,", ";,", "span", "gel-gmist-chip gel-aero-turquoise"], ["#;,T;,", ";,", "span", "gel-gmist-chip gel-aero-teal"], ["#;,C;,", ";,", "span", "gel-gmist-chip gel-aero-cyan"], ["#;,B;,", ";,", "span", "gel-gmist-chip gel-aero-blue"], ["#;,PR;,", ";,", "span", "gel-gmist-chip gel-aero-purple"], ["#;,PK;,", ";,", "span", "gel-gmist-chip gel-aero-pink"], ["#;,W;,", ";,", "span", "gel-gmist-chip gel-aero-white"], ["#;,FG;,", ";,", "span", "gel-gmist-chip gel-aero-fog"], ["#;,SL;,", ";,", "span", "gel-gmist-chip gel-aero-slate"], ["#;,BK;,", ";,", "span", "gel-gmist-chip gel-aero-black"], ["#?,R?,", "?,", "span", "gel-glens-chip gel-aero-red"], ["#?,O?,", "?,", "span", "gel-glens-chip gel-aero-orange"], ["#?,GL?,", "?,", "span", "gel-glens-chip gel-aero-gold"], ["#?,Y?,", "?,", "span", "gel-glens-chip gel-aero-yellow"], ["#?,L?,", "?,", "span", "gel-glens-chip gel-aero-lime"], ["#?,G?,", "?,", "span", "gel-glens-chip gel-aero-green"], ["#?,TU?,", "?,", "span", "gel-glens-chip gel-aero-turquoise"], ["#?,T?,", "?,", "span", "gel-glens-chip gel-aero-teal"], ["#?,C?,", "?,", "span", "gel-glens-chip gel-aero-cyan"], ["#?,B?,", "?,", "span", "gel-glens-chip gel-aero-blue"], ["#?,PR?,", "?,", "span", "gel-glens-chip gel-aero-purple"], ["#?,PK?,", "?,", "span", "gel-glens-chip gel-aero-pink"], ["#?,W?,", "?,", "span", "gel-glens-chip gel-aero-white"], ["#?,FG?,", "?,", "span", "gel-glens-chip gel-aero-fog"], ["#?,SL?,", "?,", "span", "gel-glens-chip gel-aero-slate"], ["#?,BK?,", "?,", "span", "gel-glens-chip gel-aero-black"], ["#|,R|,", "|,", "span", "gel-gglass-chip gel-aero-red"], ["#|,O|,", "|,", "span", "gel-gglass-chip gel-aero-orange"], ["#|,GL|,", "|,", "span", "gel-gglass-chip gel-aero-gold"], ["#|,Y|,", "|,", "span", "gel-gglass-chip gel-aero-yellow"], ["#|,L|,", "|,", "span", "gel-gglass-chip gel-aero-lime"], ["#|,G|,", "|,", "span", "gel-gglass-chip gel-aero-green"], ["#|,TU|,", "|,", "span", "gel-gglass-chip gel-aero-turquoise"], ["#|,T|,", "|,", "span", "gel-gglass-chip gel-aero-teal"], ["#|,C|,", "|,", "span", "gel-gglass-chip gel-aero-cyan"], ["#|,B|,", "|,", "span", "gel-gglass-chip gel-aero-blue"], ["#|,PR|,", "|,", "span", "gel-gglass-chip gel-aero-purple"], ["#|,PK|,", "|,", "span", "gel-gglass-chip gel-aero-pink"], ["#|,W|,", "|,", "span", "gel-gglass-chip gel-aero-white"], ["#|,FG|,", "|,", "span", "gel-gglass-chip gel-aero-fog"], ["#|,SL|,", "|,", "span", "gel-gglass-chip gel-aero-slate"], ["#|,BK|,", "|,", "span", "gel-gglass-chip gel-aero-black"], ["#(,R(,", "(,", "span", "gel-gpearl-chip gel-aero-red"], ["#(,O(,", "(,", "span", "gel-gpearl-chip gel-aero-orange"], ["#(,GL(,", "(,", "span", "gel-gpearl-chip gel-aero-gold"], ["#(,Y(,", "(,", "span", "gel-gpearl-chip gel-aero-yellow"], ["#(,L(,", "(,", "span", "gel-gpearl-chip gel-aero-lime"], ["#(,G(,", "(,", "span", "gel-gpearl-chip gel-aero-green"], ["#(,TU(,", "(,", "span", "gel-gpearl-chip gel-aero-turquoise"], ["#(,T(,", "(,", "span", "gel-gpearl-chip gel-aero-teal"], ["#(,C(,", "(,", "span", "gel-gpearl-chip gel-aero-cyan"], ["#(,B(,", "(,", "span", "gel-gpearl-chip gel-aero-blue"], ["#(,PR(,", "(,", "span", "gel-gpearl-chip gel-aero-purple"], ["#(,PK(,", "(,", "span", "gel-gpearl-chip gel-aero-pink"], ["#(,W(,", "(,", "span", "gel-gpearl-chip gel-aero-white"], ["#(,FG(,", "(,", "span", "gel-gpearl-chip gel-aero-fog"], ["#(,SL(,", "(,", "span", "gel-gpearl-chip gel-aero-slate"], ["#(,BK(,", "(,", "span", "gel-gpearl-chip gel-aero-black"], ["#/,R/,", "/,", "span", "gel-gpool-chip gel-aero-red"], ["#/,O/,", "/,", "span", "gel-gpool-chip gel-aero-orange"], ["#/,GL/,", "/,", "span", "gel-gpool-chip gel-aero-gold"], ["#/,Y/,", "/,", "span", "gel-gpool-chip gel-aero-yellow"], ["#/,L/,", "/,", "span", "gel-gpool-chip gel-aero-lime"], ["#/,G/,", "/,", "span", "gel-gpool-chip gel-aero-green"], ["#/,TU/,", "/,", "span", "gel-gpool-chip gel-aero-turquoise"], ["#/,T/,", "/,", "span", "gel-gpool-chip gel-aero-teal"], ["#/,C/,", "/,", "span", "gel-gpool-chip gel-aero-cyan"], ["#/,B/,", "/,", "span", "gel-gpool-chip gel-aero-blue"], ["#/,PR/,", "/,", "span", "gel-gpool-chip gel-aero-purple"], ["#/,PK/,", "/,", "span", "gel-gpool-chip gel-aero-pink"], ["#/,W/,", "/,", "span", "gel-gpool-chip gel-aero-white"], ["#/,FG/,", "/,", "span", "gel-gpool-chip gel-aero-fog"], ["#/,SL/,", "/,", "span", "gel-gpool-chip gel-aero-slate"], ["#/,BK/,", "/,", "span", "gel-gpool-chip gel-aero-black"], ["#_,R_,", "_,", "span", "gel-gwave-chip gel-aero-red"], ["#_,O_,", "_,", "span", "gel-gwave-chip gel-aero-orange"], ["#_,GL_,", "_,", "span", "gel-gwave-chip gel-aero-gold"], ["#_,Y_,", "_,", "span", "gel-gwave-chip gel-aero-yellow"], ["#_,L_,", "_,", "span", "gel-gwave-chip gel-aero-lime"], ["#_,G_,", "_,", "span", "gel-gwave-chip gel-aero-green"], ["#_,TU_,", "_,", "span", "gel-gwave-chip gel-aero-turquoise"], ["#_,T_,", "_,", "span", "gel-gwave-chip gel-aero-teal"], ["#_,C_,", "_,", "span", "gel-gwave-chip gel-aero-cyan"], ["#_,B_,", "_,", "span", "gel-gwave-chip gel-aero-blue"], ["#_,PR_,", "_,", "span", "gel-gwave-chip gel-aero-purple"], ["#_,PK_,", "_,", "span", "gel-gwave-chip gel-aero-pink"], ["#_,W_,", "_,", "span", "gel-gwave-chip gel-aero-white"], ["#_,FG_,", "_,", "span", "gel-gwave-chip gel-aero-fog"], ["#_,SL_,", "_,", "span", "gel-gwave-chip gel-aero-slate"], ["#_,BK_,", "_,", "span", "gel-gwave-chip gel-aero-black"], ["#<,R<,", "<,", "span", "gel-gfrost-chip gel-aero-red"], ["#<,O<,", "<,", "span", "gel-gfrost-chip gel-aero-orange"], ["#<,GL<,", "<,", "span", "gel-gfrost-chip gel-aero-gold"], ["#<,Y<,", "<,", "span", "gel-gfrost-chip gel-aero-yellow"], ["#<,L<,", "<,", "span", "gel-gfrost-chip gel-aero-lime"], ["#<,G<,", "<,", "span", "gel-gfrost-chip gel-aero-green"], ["#<,TU<,", "<,", "span", "gel-gfrost-chip gel-aero-turquoise"], ["#<,T<,", "<,", "span", "gel-gfrost-chip gel-aero-teal"], ["#<,C<,", "<,", "span", "gel-gfrost-chip gel-aero-cyan"], ["#<,B<,", "<,", "span", "gel-gfrost-chip gel-aero-blue"], ["#<,PR<,", "<,", "span", "gel-gfrost-chip gel-aero-purple"], ["#<,PK<,", "<,", "span", "gel-gfrost-chip gel-aero-pink"], ["#<,W<,", "<,", "span", "gel-gfrost-chip gel-aero-white"], ["#<,FG<,", "<,", "span", "gel-gfrost-chip gel-aero-fog"], ["#<,SL<,", "<,", "span", "gel-gfrost-chip gel-aero-slate"], ["#<,BK<,", "<,", "span", "gel-gfrost-chip gel-aero-black"], ["#>,R>,", ">,", "span", "gel-halo-chip gel-aero-red"], ["#>,O>,", ">,", "span", "gel-halo-chip gel-aero-orange"], ["#>,GL>,", ">,", "span", "gel-halo-chip gel-aero-gold"], ["#>,Y>,", ">,", "span", "gel-halo-chip gel-aero-yellow"], ["#>,L>,", ">,", "span", "gel-halo-chip gel-aero-lime"], ["#>,G>,", ">,", "span", "gel-halo-chip gel-aero-green"], ["#>,TU>,", ">,", "span", "gel-halo-chip gel-aero-turquoise"], ["#>,T>,", ">,", "span", "gel-halo-chip gel-aero-teal"], ["#>,C>,", ">,", "span", "gel-halo-chip gel-aero-cyan"], ["#>,B>,", ">,", "span", "gel-halo-chip gel-aero-blue"], ["#>,PR>,", ">,", "span", "gel-halo-chip gel-aero-purple"], ["#>,PK>,", ">,", "span", "gel-halo-chip gel-aero-pink"], ["#>,W>,", ">,", "span", "gel-halo-chip gel-aero-white"], ["#>,FG>,", ">,", "span", "gel-halo-chip gel-aero-fog"], ["#>,SL>,", ">,", "span", "gel-halo-chip gel-aero-slate"], ["#>,BK>,", ">,", "span", "gel-halo-chip gel-aero-black"], ["#-,R-,", "-,", "span", "gel-cell-chip gel-aero-red"], ["#-,O-,", "-,", "span", "gel-cell-chip gel-aero-orange"], ["#-,GL-,", "-,", "span", "gel-cell-chip gel-aero-gold"], ["#-,Y-,", "-,", "span", "gel-cell-chip gel-aero-yellow"], ["#-,L-,", "-,", "span", "gel-cell-chip gel-aero-lime"], ["#-,G-,", "-,", "span", "gel-cell-chip gel-aero-green"], ["#-,TU-,", "-,", "span", "gel-cell-chip gel-aero-turquoise"], ["#-,T-,", "-,", "span", "gel-cell-chip gel-aero-teal"], ["#-,C-,", "-,", "span", "gel-cell-chip gel-aero-cyan"], ["#-,B-,", "-,", "span", "gel-cell-chip gel-aero-blue"], ["#-,PR-,", "-,", "span", "gel-cell-chip gel-aero-purple"], ["#-,PK-,", "-,", "span", "gel-cell-chip gel-aero-pink"], ["#-,W-,", "-,", "span", "gel-cell-chip gel-aero-white"], ["#-,FG-,", "-,", "span", "gel-cell-chip gel-aero-fog"], ["#-,SL-,", "-,", "span", "gel-cell-chip gel-aero-slate"], ["#-,BK-,", "-,", "span", "gel-cell-chip gel-aero-black"], ["#.,R.,", ".,", "span", "gel-flow-chip gel-aero-red"], ["#.,O.,", ".,", "span", "gel-flow-chip gel-aero-orange"], ["#.,GL.,", ".,", "span", "gel-flow-chip gel-aero-gold"], ["#.,Y.,", ".,", "span", "gel-flow-chip gel-aero-yellow"], ["#.,L.,", ".,", "span", "gel-flow-chip gel-aero-lime"], ["#.,G.,", ".,", "span", "gel-flow-chip gel-aero-green"], ["#.,TU.,", ".,", "span", "gel-flow-chip gel-aero-turquoise"], ["#.,T.,", ".,", "span", "gel-flow-chip gel-aero-teal"], ["#.,C.,", ".,", "span", "gel-flow-chip gel-aero-cyan"], ["#.,B.,", ".,", "span", "gel-flow-chip gel-aero-blue"], ["#.,PR.,", ".,", "span", "gel-flow-chip gel-aero-purple"], ["#.,PK.,", ".,", "span", "gel-flow-chip gel-aero-pink"], ["#.,W.,", ".,", "span", "gel-flow-chip gel-aero-white"], ["#.,FG.,", ".,", "span", "gel-flow-chip gel-aero-fog"], ["#.,SL.,", ".,", "span", "gel-flow-chip gel-aero-slate"], ["#.,BK.,", ".,", "span", "gel-flow-chip gel-aero-black"], ["#=,R=,", "=,", "span", "gel-gdew-chip gel-aero-red"], ["#=,O=,", "=,", "span", "gel-gdew-chip gel-aero-orange"], ["#=,GL=,", "=,", "span", "gel-gdew-chip gel-aero-gold"], ["#=,Y=,", "=,", "span", "gel-gdew-chip gel-aero-yellow"], ["#=,L=,", "=,", "span", "gel-gdew-chip gel-aero-lime"], ["#=,G=,", "=,", "span", "gel-gdew-chip gel-aero-green"], ["#=,TU=,", "=,", "span", "gel-gdew-chip gel-aero-turquoise"], ["#=,T=,", "=,", "span", "gel-gdew-chip gel-aero-teal"], ["#=,C=,", "=,", "span", "gel-gdew-chip gel-aero-cyan"], ["#=,B=,", "=,", "span", "gel-gdew-chip gel-aero-blue"], ["#=,PR=,", "=,", "span", "gel-gdew-chip gel-aero-purple"], ["#=,PK=,", "=,", "span", "gel-gdew-chip gel-aero-pink"], ["#=,W=,", "=,", "span", "gel-gdew-chip gel-aero-white"], ["#=,FG=,", "=,", "span", "gel-gdew-chip gel-aero-fog"], ["#=,SL=,", "=,", "span", "gel-gdew-chip gel-aero-slate"], ["#=,BK=,", "=,", "span", "gel-gdew-chip gel-aero-black"], ["#~,R~,", "~,", "span", "gel-gair-chip gel-aero-red"], ["#~,O~,", "~,", "span", "gel-gair-chip gel-aero-orange"], ["#~,GL~,", "~,", "span", "gel-gair-chip gel-aero-gold"], ["#~,Y~,", "~,", "span", "gel-gair-chip gel-aero-yellow"], ["#~,L~,", "~,", "span", "gel-gair-chip gel-aero-lime"], ["#~,G~,", "~,", "span", "gel-gair-chip gel-aero-green"], ["#~,TU~,", "~,", "span", "gel-gair-chip gel-aero-turquoise"], ["#~,T~,", "~,", "span", "gel-gair-chip gel-aero-teal"], ["#~,C~,", "~,", "span", "gel-gair-chip gel-aero-cyan"], ["#~,B~,", "~,", "span", "gel-gair-chip gel-aero-blue"], ["#~,PR~,", "~,", "span", "gel-gair-chip gel-aero-purple"], ["#~,PK~,", "~,", "span", "gel-gair-chip gel-aero-pink"], ["#~,W~,", "~,", "span", "gel-gair-chip gel-aero-white"], ["#~,FG~,", "~,", "span", "gel-gair-chip gel-aero-fog"], ["#~,SL~,", "~,", "span", "gel-gair-chip gel-aero-slate"], ["#~,BK~,", "~,", "span", "gel-gair-chip gel-aero-black"], ["#%,R%,", "%,", "span", "gel-pearl-chip gel-aero-red"], ["#%,O%,", "%,", "span", "gel-pearl-chip gel-aero-orange"], ["#%,GL%,", "%,", "span", "gel-pearl-chip gel-aero-gold"], ["#%,Y%,", "%,", "span", "gel-pearl-chip gel-aero-yellow"], ["#%,L%,", "%,", "span", "gel-pearl-chip gel-aero-lime"], ["#%,G%,", "%,", "span", "gel-pearl-chip gel-aero-green"], ["#%,TU%,", "%,", "span", "gel-pearl-chip gel-aero-turquoise"], ["#%,T%,", "%,", "span", "gel-pearl-chip gel-aero-teal"], ["#%,C%,", "%,", "span", "gel-pearl-chip gel-aero-cyan"], ["#%,B%,", "%,", "span", "gel-pearl-chip gel-aero-blue"], ["#%,PR%,", "%,", "span", "gel-pearl-chip gel-aero-purple"], ["#%,PK%,", "%,", "span", "gel-pearl-chip gel-aero-pink"], ["#%,W%,", "%,", "span", "gel-pearl-chip gel-aero-white"], ["#%,FG%,", "%,", "span", "gel-pearl-chip gel-aero-fog"], ["#%,SL%,", "%,", "span", "gel-pearl-chip gel-aero-slate"], ["#%,BK%,", "%,", "span", "gel-pearl-chip gel-aero-black"], ["#&,R&,", "&,", "span", "gel-peppermint-chip gel-aero-red"], ["#&,O&,", "&,", "span", "gel-peppermint-chip gel-aero-orange"], ["#&,GL&,", "&,", "span", "gel-peppermint-chip gel-aero-gold"], ["#&,Y&,", "&,", "span", "gel-peppermint-chip gel-aero-yellow"], ["#&,L&,", "&,", "span", "gel-peppermint-chip gel-aero-lime"], ["#&,G&,", "&,", "span", "gel-peppermint-chip gel-aero-green"], ["#&,TU&,", "&,", "span", "gel-peppermint-chip gel-aero-turquoise"], ["#&,T&,", "&,", "span", "gel-peppermint-chip gel-aero-teal"], ["#&,C&,", "&,", "span", "gel-peppermint-chip gel-aero-cyan"], ["#&,B&,", "&,", "span", "gel-peppermint-chip gel-aero-blue"], ["#&,PR&,", "&,", "span", "gel-peppermint-chip gel-aero-purple"], ["#&,PK&,", "&,", "span", "gel-peppermint-chip gel-aero-pink"], ["#&,W&,", "&,", "span", "gel-peppermint-chip gel-aero-white"], ["#&,FG&,", "&,", "span", "gel-peppermint-chip gel-aero-fog"], ["#&,SL&,", "&,", "span", "gel-peppermint-chip gel-aero-slate"], ["#&,BK&,", "&,", "span", "gel-peppermint-chip gel-aero-black"], ["#^,R^,", "^,", "span", "gel-neon-chip gel-aero-red"], ["#^,O^,", "^,", "span", "gel-neon-chip gel-aero-orange"], ["#^,GL^,", "^,", "span", "gel-neon-chip gel-aero-gold"], ["#^,Y^,", "^,", "span", "gel-neon-chip gel-aero-yellow"], ["#^,L^,", "^,", "span", "gel-neon-chip gel-aero-lime"], ["#^,G^,", "^,", "span", "gel-neon-chip gel-aero-green"], ["#^,TU^,", "^,", "span", "gel-neon-chip gel-aero-turquoise"], ["#^,T^,", "^,", "span", "gel-neon-chip gel-aero-teal"], ["#^,C^,", "^,", "span", "gel-neon-chip gel-aero-cyan"], ["#^,B^,", "^,", "span", "gel-neon-chip gel-aero-blue"], ["#^,PR^,", "^,", "span", "gel-neon-chip gel-aero-purple"], ["#^,PK^,", "^,", "span", "gel-neon-chip gel-aero-pink"], ["#^,W^,", "^,", "span", "gel-neon-chip gel-aero-white"], ["#^,FG^,", "^,", "span", "gel-neon-chip gel-aero-fog"], ["#^,SL^,", "^,", "span", "gel-neon-chip gel-aero-slate"], ["#^,BK^,", "^,", "span", "gel-neon-chip gel-aero-black"], ["#+,R+,", "+,", "span", "gel-facet-chip gel-aero-red"], ["#+,O+,", "+,", "span", "gel-facet-chip gel-aero-orange"], ["#+,GL+,", "+,", "span", "gel-facet-chip gel-aero-gold"], ["#+,Y+,", "+,", "span", "gel-facet-chip gel-aero-yellow"], ["#+,L+,", "+,", "span", "gel-facet-chip gel-aero-lime"], ["#+,G+,", "+,", "span", "gel-facet-chip gel-aero-green"], ["#+,TU+,", "+,", "span", "gel-facet-chip gel-aero-turquoise"], ["#+,T+,", "+,", "span", "gel-facet-chip gel-aero-teal"], ["#+,C+,", "+,", "span", "gel-facet-chip gel-aero-cyan"], ["#+,B+,", "+,", "span", "gel-facet-chip gel-aero-blue"], ["#+,PR+,", "+,", "span", "gel-facet-chip gel-aero-purple"], ["#+,PK+,", "+,", "span", "gel-facet-chip gel-aero-pink"], ["#+,W+,", "+,", "span", "gel-facet-chip gel-aero-white"], ["#+,FG+,", "+,", "span", "gel-facet-chip gel-aero-fog"], ["#+,SL+,", "+,", "span", "gel-facet-chip gel-aero-slate"], ["#+,BK+,", "+,", "span", "gel-facet-chip gel-aero-black"], ["#!,R!,", "!,", "span", "gel-lumen-chip gel-aero-red"], ["#!,O!,", "!,", "span", "gel-lumen-chip gel-aero-orange"], ["#!,GL!,", "!,", "span", "gel-lumen-chip gel-aero-gold"], ["#!,Y!,", "!,", "span", "gel-lumen-chip gel-aero-yellow"], ["#!,L!,", "!,", "span", "gel-lumen-chip gel-aero-lime"], ["#!,G!,", "!,", "span", "gel-lumen-chip gel-aero-green"], ["#!,TU!,", "!,", "span", "gel-lumen-chip gel-aero-turquoise"], ["#!,T!,", "!,", "span", "gel-lumen-chip gel-aero-teal"], ["#!,C!,", "!,", "span", "gel-lumen-chip gel-aero-cyan"], ["#!,B!,", "!,", "span", "gel-lumen-chip gel-aero-blue"], ["#!,PR!,", "!,", "span", "gel-lumen-chip gel-aero-purple"], ["#!,PK!,", "!,", "span", "gel-lumen-chip gel-aero-pink"], ["#!,W!,", "!,", "span", "gel-lumen-chip gel-aero-white"], ["#!,FG!,", "!,", "span", "gel-lumen-chip gel-aero-fog"], ["#!,SL!,", "!,", "span", "gel-lumen-chip gel-aero-slate"], ["#!,BK!,", "!,", "span", "gel-lumen-chip gel-aero-black"], ["#*,R*,", "*,", "span", "gel-sunray-chip gel-aero-red"], ["#*,O*,", "*,", "span", "gel-sunray-chip gel-aero-orange"], ["#*,GL*,", "*,", "span", "gel-sunray-chip gel-aero-gold"], ["#*,Y*,", "*,", "span", "gel-sunray-chip gel-aero-yellow"], ["#*,L*,", "*,", "span", "gel-sunray-chip gel-aero-lime"], ["#*,G*,", "*,", "span", "gel-sunray-chip gel-aero-green"], ["#*,TU*,", "*,", "span", "gel-sunray-chip gel-aero-turquoise"], ["#*,T*,", "*,", "span", "gel-sunray-chip gel-aero-teal"], ["#*,C*,", "*,", "span", "gel-sunray-chip gel-aero-cyan"], ["#*,B*,", "*,", "span", "gel-sunray-chip gel-aero-blue"], ["#*,PR*,", "*,", "span", "gel-sunray-chip gel-aero-purple"], ["#*,PK*,", "*,", "span", "gel-sunray-chip gel-aero-pink"], ["#*,W*,", "*,", "span", "gel-sunray-chip gel-aero-white"], ["#*,FG*,", "*,", "span", "gel-sunray-chip gel-aero-fog"], ["#*,SL*,", "*,", "span", "gel-sunray-chip gel-aero-slate"], ["#*,BK*,", "*,", "span", "gel-sunray-chip gel-aero-black"], ["#^;R^;", "^;", "span", "gel-gleam-chip gel-aero-red"], ["#^;O^;", "^;", "span", "gel-gleam-chip gel-aero-orange"], ["#^;GL^;", "^;", "span", "gel-gleam-chip gel-aero-gold"], ["#^;Y^;", "^;", "span", "gel-gleam-chip gel-aero-yellow"], ["#^;L^;", "^;", "span", "gel-gleam-chip gel-aero-lime"], ["#^;G^;", "^;", "span", "gel-gleam-chip gel-aero-green"], ["#^;TU^;", "^;", "span", "gel-gleam-chip gel-aero-turquoise"], ["#^;T^;", "^;", "span", "gel-gleam-chip gel-aero-teal"], ["#^;C^;", "^;", "span", "gel-gleam-chip gel-aero-cyan"], ["#^;B^;", "^;", "span", "gel-gleam-chip gel-aero-blue"], ["#^;PR^;", "^;", "span", "gel-gleam-chip gel-aero-purple"], ["#^;PK^;", "^;", "span", "gel-gleam-chip gel-aero-pink"], ["#^;W^;", "^;", "span", "gel-gleam-chip gel-aero-white"], ["#^;FG^;", "^;", "span", "gel-gleam-chip gel-aero-fog"], ["#^;SL^;", "^;", "span", "gel-gleam-chip gel-aero-slate"], ["#^;BK^;", "^;", "span", "gel-gleam-chip gel-aero-black"], ["#&;R&;", "&;", "span", "gel-crescent-chip gel-aero-red"], ["#&;O&;", "&;", "span", "gel-crescent-chip gel-aero-orange"], ["#&;GL&;", "&;", "span", "gel-crescent-chip gel-aero-gold"], ["#&;Y&;", "&;", "span", "gel-crescent-chip gel-aero-yellow"], ["#&;L&;", "&;", "span", "gel-crescent-chip gel-aero-lime"], ["#&;G&;", "&;", "span", "gel-crescent-chip gel-aero-green"], ["#&;TU&;", "&;", "span", "gel-crescent-chip gel-aero-turquoise"], ["#&;T&;", "&;", "span", "gel-crescent-chip gel-aero-teal"], ["#&;C&;", "&;", "span", "gel-crescent-chip gel-aero-cyan"], ["#&;B&;", "&;", "span", "gel-crescent-chip gel-aero-blue"], ["#&;PR&;", "&;", "span", "gel-crescent-chip gel-aero-purple"], ["#&;PK&;", "&;", "span", "gel-crescent-chip gel-aero-pink"], ["#&;W&;", "&;", "span", "gel-crescent-chip gel-aero-white"], ["#&;FG&;", "&;", "span", "gel-crescent-chip gel-aero-fog"], ["#&;SL&;", "&;", "span", "gel-crescent-chip gel-aero-slate"], ["#&;BK&;", "&;", "span", "gel-crescent-chip gel-aero-black"], ["#%;R%;", "%;", "span", "gel-cabochon-chip gel-aero-red"], ["#%;O%;", "%;", "span", "gel-cabochon-chip gel-aero-orange"], ["#%;GL%;", "%;", "span", "gel-cabochon-chip gel-aero-gold"], ["#%;Y%;", "%;", "span", "gel-cabochon-chip gel-aero-yellow"], ["#%;L%;", "%;", "span", "gel-cabochon-chip gel-aero-lime"], ["#%;G%;", "%;", "span", "gel-cabochon-chip gel-aero-green"], ["#%;TU%;", "%;", "span", "gel-cabochon-chip gel-aero-turquoise"], ["#%;T%;", "%;", "span", "gel-cabochon-chip gel-aero-teal"], ["#%;C%;", "%;", "span", "gel-cabochon-chip gel-aero-cyan"], ["#%;B%;", "%;", "span", "gel-cabochon-chip gel-aero-blue"], ["#%;PR%;", "%;", "span", "gel-cabochon-chip gel-aero-purple"], ["#%;PK%;", "%;", "span", "gel-cabochon-chip gel-aero-pink"], ["#%;W%;", "%;", "span", "gel-cabochon-chip gel-aero-white"], ["#%;FG%;", "%;", "span", "gel-cabochon-chip gel-aero-fog"], ["#%;SL%;", "%;", "span", "gel-cabochon-chip gel-aero-slate"], ["#%;BK%;", "%;", "span", "gel-cabochon-chip gel-aero-black"], ["#+;R+;", "+;", "span", "gel-glassbar-chip gel-aero-red"], ["#+;O+;", "+;", "span", "gel-glassbar-chip gel-aero-orange"], ["#+;GL+;", "+;", "span", "gel-glassbar-chip gel-aero-gold"], ["#+;Y+;", "+;", "span", "gel-glassbar-chip gel-aero-yellow"], ["#+;L+;", "+;", "span", "gel-glassbar-chip gel-aero-lime"], ["#+;G+;", "+;", "span", "gel-glassbar-chip gel-aero-green"], ["#+;TU+;", "+;", "span", "gel-glassbar-chip gel-aero-turquoise"], ["#+;T+;", "+;", "span", "gel-glassbar-chip gel-aero-teal"], ["#+;C+;", "+;", "span", "gel-glassbar-chip gel-aero-cyan"], ["#+;B+;", "+;", "span", "gel-glassbar-chip gel-aero-blue"], ["#+;PR+;", "+;", "span", "gel-glassbar-chip gel-aero-purple"], ["#+;PK+;", "+;", "span", "gel-glassbar-chip gel-aero-pink"], ["#+;W+;", "+;", "span", "gel-glassbar-chip gel-aero-white"], ["#+;FG+;", "+;", "span", "gel-glassbar-chip gel-aero-fog"], ["#+;SL+;", "+;", "span", "gel-glassbar-chip gel-aero-slate"], ["#+;BK+;", "+;", "span", "gel-glassbar-chip gel-aero-black"], ["#!;R!;", "!;", "span", "gel-glimmer-chip gel-aero-red"], ["#!;O!;", "!;", "span", "gel-glimmer-chip gel-aero-orange"], ["#!;GL!;", "!;", "span", "gel-glimmer-chip gel-aero-gold"], ["#!;Y!;", "!;", "span", "gel-glimmer-chip gel-aero-yellow"], ["#!;L!;", "!;", "span", "gel-glimmer-chip gel-aero-lime"], ["#!;G!;", "!;", "span", "gel-glimmer-chip gel-aero-green"], ["#!;TU!;", "!;", "span", "gel-glimmer-chip gel-aero-turquoise"], ["#!;T!;", "!;", "span", "gel-glimmer-chip gel-aero-teal"], ["#!;C!;", "!;", "span", "gel-glimmer-chip gel-aero-cyan"], ["#!;B!;", "!;", "span", "gel-glimmer-chip gel-aero-blue"], ["#!;PR!;", "!;", "span", "gel-glimmer-chip gel-aero-purple"], ["#!;PK!;", "!;", "span", "gel-glimmer-chip gel-aero-pink"], ["#!;W!;", "!;", "span", "gel-glimmer-chip gel-aero-white"], ["#!;FG!;", "!;", "span", "gel-glimmer-chip gel-aero-fog"], ["#!;SL!;", "!;", "span", "gel-glimmer-chip gel-aero-slate"], ["#!;BK!;", "!;", "span", "gel-glimmer-chip gel-aero-black"], ["#:;R:;", ":;", "span", "gel-visor-chip gel-aero-red"], ["#:;O:;", ":;", "span", "gel-visor-chip gel-aero-orange"], ["#:;GL:;", ":;", "span", "gel-visor-chip gel-aero-gold"], ["#:;Y:;", ":;", "span", "gel-visor-chip gel-aero-yellow"], ["#:;L:;", ":;", "span", "gel-visor-chip gel-aero-lime"], ["#:;G:;", ":;", "span", "gel-visor-chip gel-aero-green"], ["#:;TU:;", ":;", "span", "gel-visor-chip gel-aero-turquoise"], ["#:;T:;", ":;", "span", "gel-visor-chip gel-aero-teal"], ["#:;C:;", ":;", "span", "gel-visor-chip gel-aero-cyan"], ["#:;B:;", ":;", "span", "gel-visor-chip gel-aero-blue"], ["#:;PR:;", ":;", "span", "gel-visor-chip gel-aero-purple"], ["#:;PK:;", ":;", "span", "gel-visor-chip gel-aero-pink"], ["#:;W:;", ":;", "span", "gel-visor-chip gel-aero-white"], ["#:;FG:;", ":;", "span", "gel-visor-chip gel-aero-fog"], ["#:;SL:;", ":;", "span", "gel-visor-chip gel-aero-slate"], ["#:;BK:;", ":;", "span", "gel-visor-chip gel-aero-black"], ["#||R||", "||", "span", "gel-dewdrop-chip gel-aero-red"], ["#||O||", "||", "span", "gel-dewdrop-chip gel-aero-orange"], ["#||GL||", "||", "span", "gel-dewdrop-chip gel-aero-gold"], ["#||Y||", "||", "span", "gel-dewdrop-chip gel-aero-yellow"], ["#||L||", "||", "span", "gel-dewdrop-chip gel-aero-lime"], ["#||G||", "||", "span", "gel-dewdrop-chip gel-aero-green"], ["#||TU||", "||", "span", "gel-dewdrop-chip gel-aero-turquoise"], ["#||T||", "||", "span", "gel-dewdrop-chip gel-aero-teal"], ["#||C||", "||", "span", "gel-dewdrop-chip gel-aero-cyan"], ["#||B||", "||", "span", "gel-dewdrop-chip gel-aero-blue"], ["#||PR||", "||", "span", "gel-dewdrop-chip gel-aero-purple"], ["#||PK||", "||", "span", "gel-dewdrop-chip gel-aero-pink"], ["#||W||", "||", "span", "gel-dewdrop-chip gel-aero-white"], ["#||FG||", "||", "span", "gel-dewdrop-chip gel-aero-fog"], ["#||SL||", "||", "span", "gel-dewdrop-chip gel-aero-slate"], ["#||BK||", "||", "span", "gel-dewdrop-chip gel-aero-black"], ["#==R==", "==", "span", "gel-chrome-chip gel-aero-red"], ["#==O==", "==", "span", "gel-chrome-chip gel-aero-orange"], ["#==GL==", "==", "span", "gel-chrome-chip gel-aero-gold"], ["#==Y==", "==", "span", "gel-chrome-chip gel-aero-yellow"], ["#==L==", "==", "span", "gel-chrome-chip gel-aero-lime"], ["#==G==", "==", "span", "gel-chrome-chip gel-aero-green"], ["#==TU==", "==", "span", "gel-chrome-chip gel-aero-turquoise"], ["#==T==", "==", "span", "gel-chrome-chip gel-aero-teal"], ["#==C==", "==", "span", "gel-chrome-chip gel-aero-cyan"], ["#==B==", "==", "span", "gel-chrome-chip gel-aero-blue"], ["#==PR==", "==", "span", "gel-chrome-chip gel-aero-purple"], ["#==PK==", "==", "span", "gel-chrome-chip gel-aero-pink"], ["#==W==", "==", "span", "gel-chrome-chip gel-aero-white"], ["#==FG==", "==", "span", "gel-chrome-chip gel-aero-fog"], ["#==SL==", "==", "span", "gel-chrome-chip gel-aero-slate"], ["#==BK==", "==", "span", "gel-chrome-chip gel-aero-black"], ["#<<R<<", "<<", "span", "gel-gem-chip gel-aero-red"], ["#<<O<<", "<<", "span", "gel-gem-chip gel-aero-orange"], ["#<<GL<<", "<<", "span", "gel-gem-chip gel-aero-gold"], ["#<<Y<<", "<<", "span", "gel-gem-chip gel-aero-yellow"], ["#<<L<<", "<<", "span", "gel-gem-chip gel-aero-lime"], ["#<<G<<", "<<", "span", "gel-gem-chip gel-aero-green"], ["#<<TU<<", "<<", "span", "gel-gem-chip gel-aero-turquoise"], ["#<<T<<", "<<", "span", "gel-gem-chip gel-aero-teal"], ["#<<C<<", "<<", "span", "gel-gem-chip gel-aero-cyan"], ["#<<B<<", "<<", "span", "gel-gem-chip gel-aero-blue"], ["#<<PR<<", "<<", "span", "gel-gem-chip gel-aero-purple"], ["#<<PK<<", "<<", "span", "gel-gem-chip gel-aero-pink"], ["#<<W<<", "<<", "span", "gel-gem-chip gel-aero-white"], ["#<<FG<<", "<<", "span", "gel-gem-chip gel-aero-fog"], ["#<<SL<<", "<<", "span", "gel-gem-chip gel-aero-slate"], ["#<<BK<<", "<<", "span", "gel-gem-chip gel-aero-black"], ["#>>R>>", ">>", "span", "gel-ember-chip gel-aero-red"], ["#>>O>>", ">>", "span", "gel-ember-chip gel-aero-orange"], ["#>>GL>>", ">>", "span", "gel-ember-chip gel-aero-gold"], ["#>>Y>>", ">>", "span", "gel-ember-chip gel-aero-yellow"], ["#>>L>>", ">>", "span", "gel-ember-chip gel-aero-lime"], ["#>>G>>", ">>", "span", "gel-ember-chip gel-aero-green"], ["#>>TU>>", ">>", "span", "gel-ember-chip gel-aero-turquoise"], ["#>>T>>", ">>", "span", "gel-ember-chip gel-aero-teal"], ["#>>C>>", ">>", "span", "gel-ember-chip gel-aero-cyan"], ["#>>B>>", ">>", "span", "gel-ember-chip gel-aero-blue"], ["#>>PR>>", ">>", "span", "gel-ember-chip gel-aero-purple"], ["#>>PK>>", ">>", "span", "gel-ember-chip gel-aero-pink"], ["#>>W>>", ">>", "span", "gel-ember-chip gel-aero-white"], ["#>>FG>>", ">>", "span", "gel-ember-chip gel-aero-fog"], ["#>>SL>>", ">>", "span", "gel-ember-chip gel-aero-slate"], ["#>>BK>>", ">>", "span", "gel-ember-chip gel-aero-black"], ["#~~R~~", "~~", "span", "gel-syrup-chip gel-aero-red"], ["#~~O~~", "~~", "span", "gel-syrup-chip gel-aero-orange"], ["#~~GL~~", "~~", "span", "gel-syrup-chip gel-aero-gold"], ["#~~Y~~", "~~", "span", "gel-syrup-chip gel-aero-yellow"], ["#~~L~~", "~~", "span", "gel-syrup-chip gel-aero-lime"], ["#~~G~~", "~~", "span", "gel-syrup-chip gel-aero-green"], ["#~~TU~~", "~~", "span", "gel-syrup-chip gel-aero-turquoise"], ["#~~T~~", "~~", "span", "gel-syrup-chip gel-aero-teal"], ["#~~C~~", "~~", "span", "gel-syrup-chip gel-aero-cyan"], ["#~~B~~", "~~", "span", "gel-syrup-chip gel-aero-blue"], ["#~~PR~~", "~~", "span", "gel-syrup-chip gel-aero-purple"], ["#~~PK~~", "~~", "span", "gel-syrup-chip gel-aero-pink"], ["#~~W~~", "~~", "span", "gel-syrup-chip gel-aero-white"], ["#~~FG~~", "~~", "span", "gel-syrup-chip gel-aero-fog"], ["#~~SL~~", "~~", "span", "gel-syrup-chip gel-aero-slate"], ["#~~BK~~", "~~", "span", "gel-syrup-chip gel-aero-black"], ["#!!R!!", "!!", "span", "gel-enamel-chip gel-aero-red"], ["#!!O!!", "!!", "span", "gel-enamel-chip gel-aero-orange"], ["#!!GL!!", "!!", "span", "gel-enamel-chip gel-aero-gold"], ["#!!Y!!", "!!", "span", "gel-enamel-chip gel-aero-yellow"], ["#!!L!!", "!!", "span", "gel-enamel-chip gel-aero-lime"], ["#!!G!!", "!!", "span", "gel-enamel-chip gel-aero-green"], ["#!!TU!!", "!!", "span", "gel-enamel-chip gel-aero-turquoise"], ["#!!T!!", "!!", "span", "gel-enamel-chip gel-aero-teal"], ["#!!C!!", "!!", "span", "gel-enamel-chip gel-aero-cyan"], ["#!!B!!", "!!", "span", "gel-enamel-chip gel-aero-blue"], ["#!!PR!!", "!!", "span", "gel-enamel-chip gel-aero-purple"], ["#!!PK!!", "!!", "span", "gel-enamel-chip gel-aero-pink"], ["#!!W!!", "!!", "span", "gel-enamel-chip gel-aero-white"], ["#!!FG!!", "!!", "span", "gel-enamel-chip gel-aero-fog"], ["#!!SL!!", "!!", "span", "gel-enamel-chip gel-aero-slate"], ["#!!BK!!", "!!", "span", "gel-enamel-chip gel-aero-black"], ["#::R::", "::", "span", "gel-soda-chip gel-aero-red"], ["#::O::", "::", "span", "gel-soda-chip gel-aero-orange"], ["#::GL::", "::", "span", "gel-soda-chip gel-aero-gold"], ["#::Y::", "::", "span", "gel-soda-chip gel-aero-yellow"], ["#::L::", "::", "span", "gel-soda-chip gel-aero-lime"], ["#::G::", "::", "span", "gel-soda-chip gel-aero-green"], ["#::TU::", "::", "span", "gel-soda-chip gel-aero-turquoise"], ["#::T::", "::", "span", "gel-soda-chip gel-aero-teal"], ["#::C::", "::", "span", "gel-soda-chip gel-aero-cyan"], ["#::B::", "::", "span", "gel-soda-chip gel-aero-blue"], ["#::PR::", "::", "span", "gel-soda-chip gel-aero-purple"], ["#::PK::", "::", "span", "gel-soda-chip gel-aero-pink"], ["#::W::", "::", "span", "gel-soda-chip gel-aero-white"], ["#::FG::", "::", "span", "gel-soda-chip gel-aero-fog"], ["#::SL::", "::", "span", "gel-soda-chip gel-aero-slate"], ["#::BK::", "::", "span", "gel-soda-chip gel-aero-black"], ["#^^R^^", "^^", "span", "gel-ripple-chip gel-aero-red"], ["#^^O^^", "^^", "span", "gel-ripple-chip gel-aero-orange"], ["#^^GL^^", "^^", "span", "gel-ripple-chip gel-aero-gold"], ["#^^Y^^", "^^", "span", "gel-ripple-chip gel-aero-yellow"], ["#^^L^^", "^^", "span", "gel-ripple-chip gel-aero-lime"], ["#^^G^^", "^^", "span", "gel-ripple-chip gel-aero-green"], ["#^^TU^^", "^^", "span", "gel-ripple-chip gel-aero-turquoise"], ["#^^T^^", "^^", "span", "gel-ripple-chip gel-aero-teal"], ["#^^C^^", "^^", "span", "gel-ripple-chip gel-aero-cyan"], ["#^^B^^", "^^", "span", "gel-ripple-chip gel-aero-blue"], ["#^^PR^^", "^^", "span", "gel-ripple-chip gel-aero-purple"], ["#^^PK^^", "^^", "span", "gel-ripple-chip gel-aero-pink"], ["#^^W^^", "^^", "span", "gel-ripple-chip gel-aero-white"], ["#^^FG^^", "^^", "span", "gel-ripple-chip gel-aero-fog"], ["#^^SL^^", "^^", "span", "gel-ripple-chip gel-aero-slate"], ["#^^BK^^", "^^", "span", "gel-ripple-chip gel-aero-black"], ["#&&R&&", "&&", "span", "gel-peel-chip gel-aero-red"], ["#&&O&&", "&&", "span", "gel-peel-chip gel-aero-orange"], ["#&&GL&&", "&&", "span", "gel-peel-chip gel-aero-gold"], ["#&&Y&&", "&&", "span", "gel-peel-chip gel-aero-yellow"], ["#&&L&&", "&&", "span", "gel-peel-chip gel-aero-lime"], ["#&&G&&", "&&", "span", "gel-peel-chip gel-aero-green"], ["#&&TU&&", "&&", "span", "gel-peel-chip gel-aero-turquoise"], ["#&&T&&", "&&", "span", "gel-peel-chip gel-aero-teal"], ["#&&C&&", "&&", "span", "gel-peel-chip gel-aero-cyan"], ["#&&B&&", "&&", "span", "gel-peel-chip gel-aero-blue"], ["#&&PR&&", "&&", "span", "gel-peel-chip gel-aero-purple"], ["#&&PK&&", "&&", "span", "gel-peel-chip gel-aero-pink"], ["#&&W&&", "&&", "span", "gel-peel-chip gel-aero-white"], ["#&&FG&&", "&&", "span", "gel-peel-chip gel-aero-fog"], ["#&&SL&&", "&&", "span", "gel-peel-chip gel-aero-slate"], ["#&&BK&&", "&&", "span", "gel-peel-chip gel-aero-black"], ["#++R++", "++", "span", "gel-opal-chip gel-aero-red"], ["#++O++", "++", "span", "gel-opal-chip gel-aero-orange"], ["#++GL++", "++", "span", "gel-opal-chip gel-aero-gold"], ["#++Y++", "++", "span", "gel-opal-chip gel-aero-yellow"], ["#++L++", "++", "span", "gel-opal-chip gel-aero-lime"], ["#++G++", "++", "span", "gel-opal-chip gel-aero-green"], ["#++TU++", "++", "span", "gel-opal-chip gel-aero-turquoise"], ["#++T++", "++", "span", "gel-opal-chip gel-aero-teal"], ["#++C++", "++", "span", "gel-opal-chip gel-aero-cyan"], ["#++B++", "++", "span", "gel-opal-chip gel-aero-blue"], ["#++PR++", "++", "span", "gel-opal-chip gel-aero-purple"], ["#++PK++", "++", "span", "gel-opal-chip gel-aero-pink"], ["#++W++", "++", "span", "gel-opal-chip gel-aero-white"], ["#++FG++", "++", "span", "gel-opal-chip gel-aero-fog"], ["#++SL++", "++", "span", "gel-opal-chip gel-aero-slate"], ["#++BK++", "++", "span", "gel-opal-chip gel-aero-black"], ["#((R((", "((", "span", "gel-quilt-chip gel-aero-red"], ["#((O((", "((", "span", "gel-quilt-chip gel-aero-orange"], ["#((GL((", "((", "span", "gel-quilt-chip gel-aero-gold"], ["#((Y((", "((", "span", "gel-quilt-chip gel-aero-yellow"], ["#((L((", "((", "span", "gel-quilt-chip gel-aero-lime"], ["#((G((", "((", "span", "gel-quilt-chip gel-aero-green"], ["#((TU((", "((", "span", "gel-quilt-chip gel-aero-turquoise"], ["#((T((", "((", "span", "gel-quilt-chip gel-aero-teal"], ["#((C((", "((", "span", "gel-quilt-chip gel-aero-cyan"], ["#((B((", "((", "span", "gel-quilt-chip gel-aero-blue"], ["#((PR((", "((", "span", "gel-quilt-chip gel-aero-purple"], ["#((PK((", "((", "span", "gel-quilt-chip gel-aero-pink"], ["#((W((", "((", "span", "gel-quilt-chip gel-aero-white"], ["#((FG((", "((", "span", "gel-quilt-chip gel-aero-fog"], ["#((SL((", "((", "span", "gel-quilt-chip gel-aero-slate"], ["#((BK((", "((", "span", "gel-quilt-chip gel-aero-black"], ["#))R))", "))", "span", "gel-polka-chip gel-aero-red"], ["#))O))", "))", "span", "gel-polka-chip gel-aero-orange"], ["#))GL))", "))", "span", "gel-polka-chip gel-aero-gold"], ["#))Y))", "))", "span", "gel-polka-chip gel-aero-yellow"], ["#))L))", "))", "span", "gel-polka-chip gel-aero-lime"], ["#))G))", "))", "span", "gel-polka-chip gel-aero-green"], ["#))TU))", "))", "span", "gel-polka-chip gel-aero-turquoise"], ["#))T))", "))", "span", "gel-polka-chip gel-aero-teal"], ["#))C))", "))", "span", "gel-polka-chip gel-aero-cyan"], ["#))B))", "))", "span", "gel-polka-chip gel-aero-blue"], ["#))PR))", "))", "span", "gel-polka-chip gel-aero-purple"], ["#))PK))", "))", "span", "gel-polka-chip gel-aero-pink"], ["#))W))", "))", "span", "gel-polka-chip gel-aero-white"], ["#))FG))", "))", "span", "gel-polka-chip gel-aero-fog"], ["#))SL))", "))", "span", "gel-polka-chip gel-aero-slate"], ["#))BK))", "))", "span", "gel-polka-chip gel-aero-black"], ["#%%R%%", "%%", "span", "gel-silk-chip gel-aero-red"], ["#%%O%%", "%%", "span", "gel-silk-chip gel-aero-orange"], ["#%%GL%%", "%%", "span", "gel-silk-chip gel-aero-gold"], ["#%%Y%%", "%%", "span", "gel-silk-chip gel-aero-yellow"], ["#%%L%%", "%%", "span", "gel-silk-chip gel-aero-lime"], ["#%%G%%", "%%", "span", "gel-silk-chip gel-aero-green"], ["#%%TU%%", "%%", "span", "gel-silk-chip gel-aero-turquoise"], ["#%%T%%", "%%", "span", "gel-silk-chip gel-aero-teal"], ["#%%C%%", "%%", "span", "gel-silk-chip gel-aero-cyan"], ["#%%B%%", "%%", "span", "gel-silk-chip gel-aero-blue"], ["#%%PR%%", "%%", "span", "gel-silk-chip gel-aero-purple"], ["#%%PK%%", "%%", "span", "gel-silk-chip gel-aero-pink"], ["#%%W%%", "%%", "span", "gel-silk-chip gel-aero-white"], ["#%%FG%%", "%%", "span", "gel-silk-chip gel-aero-fog"], ["#%%SL%%", "%%", "span", "gel-silk-chip gel-aero-slate"], ["#%%BK%%", "%%", "span", "gel-silk-chip gel-aero-black"], ["#|;R|;", "|;", "span", "gel-vignette-chip gel-aero-red"], ["#|;O|;", "|;", "span", "gel-vignette-chip gel-aero-orange"], ["#|;GL|;", "|;", "span", "gel-vignette-chip gel-aero-gold"], ["#|;Y|;", "|;", "span", "gel-vignette-chip gel-aero-yellow"], ["#|;L|;", "|;", "span", "gel-vignette-chip gel-aero-lime"], ["#|;G|;", "|;", "span", "gel-vignette-chip gel-aero-green"], ["#|;TU|;", "|;", "span", "gel-vignette-chip gel-aero-turquoise"], ["#|;T|;", "|;", "span", "gel-vignette-chip gel-aero-teal"], ["#|;C|;", "|;", "span", "gel-vignette-chip gel-aero-cyan"], ["#|;B|;", "|;", "span", "gel-vignette-chip gel-aero-blue"], ["#|;PR|;", "|;", "span", "gel-vignette-chip gel-aero-purple"], ["#|;PK|;", "|;", "span", "gel-vignette-chip gel-aero-pink"], ["#|;W|;", "|;", "span", "gel-vignette-chip gel-aero-white"], ["#|;FG|;", "|;", "span", "gel-vignette-chip gel-aero-fog"], ["#|;SL|;", "|;", "span", "gel-vignette-chip gel-aero-slate"], ["#|;BK|;", "|;", "span", "gel-vignette-chip gel-aero-black"], ["#=;R=;", "=;", "span", "gel-pane-chip gel-aero-red"], ["#=;O=;", "=;", "span", "gel-pane-chip gel-aero-orange"], ["#=;GL=;", "=;", "span", "gel-pane-chip gel-aero-gold"], ["#=;Y=;", "=;", "span", "gel-pane-chip gel-aero-yellow"], ["#=;L=;", "=;", "span", "gel-pane-chip gel-aero-lime"], ["#=;G=;", "=;", "span", "gel-pane-chip gel-aero-green"], ["#=;TU=;", "=;", "span", "gel-pane-chip gel-aero-turquoise"], ["#=;T=;", "=;", "span", "gel-pane-chip gel-aero-teal"], ["#=;C=;", "=;", "span", "gel-pane-chip gel-aero-cyan"], ["#=;B=;", "=;", "span", "gel-pane-chip gel-aero-blue"], ["#=;PR=;", "=;", "span", "gel-pane-chip gel-aero-purple"], ["#=;PK=;", "=;", "span", "gel-pane-chip gel-aero-pink"], ["#=;W=;", "=;", "span", "gel-pane-chip gel-aero-white"], ["#=;FG=;", "=;", "span", "gel-pane-chip gel-aero-fog"], ["#=;SL=;", "=;", "span", "gel-pane-chip gel-aero-slate"], ["#=;BK=;", "=;", "span", "gel-pane-chip gel-aero-black"], ["#}}R}}", "}}", "span", "gel-flare-chip gel-aero-red"], ["#}}O}}", "}}", "span", "gel-flare-chip gel-aero-orange"], ["#}}GL}}", "}}", "span", "gel-flare-chip gel-aero-gold"], ["#}}Y}}", "}}", "span", "gel-flare-chip gel-aero-yellow"], ["#}}L}}", "}}", "span", "gel-flare-chip gel-aero-lime"], ["#}}G}}", "}}", "span", "gel-flare-chip gel-aero-green"], ["#}}TU}}", "}}", "span", "gel-flare-chip gel-aero-turquoise"], ["#}}T}}", "}}", "span", "gel-flare-chip gel-aero-teal"], ["#}}C}}", "}}", "span", "gel-flare-chip gel-aero-cyan"], ["#}}B}}", "}}", "span", "gel-flare-chip gel-aero-blue"], ["#}}PR}}", "}}", "span", "gel-flare-chip gel-aero-purple"], ["#}}PK}}", "}}", "span", "gel-flare-chip gel-aero-pink"], ["#}}W}}", "}}", "span", "gel-flare-chip gel-aero-white"], ["#}}FG}}", "}}", "span", "gel-flare-chip gel-aero-fog"], ["#}}SL}}", "}}", "span", "gel-flare-chip gel-aero-slate"], ["#}}BK}}", "}}", "span", "gel-flare-chip gel-aero-black"], ["#~;R~;", "~;", "span", "gel-cap-chip gel-aero-red"], ["#~;O~;", "~;", "span", "gel-cap-chip gel-aero-orange"], ["#~;GL~;", "~;", "span", "gel-cap-chip gel-aero-gold"], ["#~;Y~;", "~;", "span", "gel-cap-chip gel-aero-yellow"], ["#~;L~;", "~;", "span", "gel-cap-chip gel-aero-lime"], ["#~;G~;", "~;", "span", "gel-cap-chip gel-aero-green"], ["#~;TU~;", "~;", "span", "gel-cap-chip gel-aero-turquoise"], ["#~;T~;", "~;", "span", "gel-cap-chip gel-aero-teal"], ["#~;C~;", "~;", "span", "gel-cap-chip gel-aero-cyan"], ["#~;B~;", "~;", "span", "gel-cap-chip gel-aero-blue"], ["#~;PR~;", "~;", "span", "gel-cap-chip gel-aero-purple"], ["#~;PK~;", "~;", "span", "gel-cap-chip gel-aero-pink"], ["#~;W~;", "~;", "span", "gel-cap-chip gel-aero-white"], ["#~;FG~;", "~;", "span", "gel-cap-chip gel-aero-fog"], ["#~;SL~;", "~;", "span", "gel-cap-chip gel-aero-slate"], ["#~;BK~;", "~;", "span", "gel-cap-chip gel-aero-black"], ["#,,R,,", ",,", "span", "gel-rain-chip gel-aero-red"], ["#,,O,,", ",,", "span", "gel-rain-chip gel-aero-orange"], ["#,,GL,,", ",,", "span", "gel-rain-chip gel-aero-gold"], ["#,,Y,,", ",,", "span", "gel-rain-chip gel-aero-yellow"], ["#,,L,,", ",,", "span", "gel-rain-chip gel-aero-lime"], ["#,,G,,", ",,", "span", "gel-rain-chip gel-aero-green"], ["#,,TU,,", ",,", "span", "gel-rain-chip gel-aero-turquoise"], ["#,,T,,", ",,", "span", "gel-rain-chip gel-aero-teal"], ["#,,C,,", ",,", "span", "gel-rain-chip gel-aero-cyan"], ["#,,B,,", ",,", "span", "gel-rain-chip gel-aero-blue"], ["#,,PR,,", ",,", "span", "gel-rain-chip gel-aero-purple"], ["#,,PK,,", ",,", "span", "gel-rain-chip gel-aero-pink"], ["#,,W,,", ",,", "span", "gel-rain-chip gel-aero-white"], ["#,,FG,,", ",,", "span", "gel-rain-chip gel-aero-fog"], ["#,,SL,,", ",,", "span", "gel-rain-chip gel-aero-slate"], ["#,,BK,,", ",,", "span", "gel-rain-chip gel-aero-black"], ["#--R--", "--", "span", "gel-slide-chip gel-aero-red"], ["#--O--", "--", "span", "gel-slide-chip gel-aero-orange"], ["#--GL--", "--", "span", "gel-slide-chip gel-aero-gold"], ["#--Y--", "--", "span", "gel-slide-chip gel-aero-yellow"], ["#--L--", "--", "span", "gel-slide-chip gel-aero-lime"], ["#--G--", "--", "span", "gel-slide-chip gel-aero-green"], ["#--TU--", "--", "span", "gel-slide-chip gel-aero-turquoise"], ["#--T--", "--", "span", "gel-slide-chip gel-aero-teal"], ["#--C--", "--", "span", "gel-slide-chip gel-aero-cyan"], ["#--B--", "--", "span", "gel-slide-chip gel-aero-blue"], ["#--PR--", "--", "span", "gel-slide-chip gel-aero-purple"], ["#--PK--", "--", "span", "gel-slide-chip gel-aero-pink"], ["#--W--", "--", "span", "gel-slide-chip gel-aero-white"], ["#--FG--", "--", "span", "gel-slide-chip gel-aero-fog"], ["#--SL--", "--", "span", "gel-slide-chip gel-aero-slate"], ["#--BK--", "--", "span", "gel-slide-chip gel-aero-black"], ["#]]R]]", "]]", "span", "gel-bokeh-chip gel-aero-red"], ["#]]O]]", "]]", "span", "gel-bokeh-chip gel-aero-orange"], ["#]]GL]]", "]]", "span", "gel-bokeh-chip gel-aero-gold"], ["#]]Y]]", "]]", "span", "gel-bokeh-chip gel-aero-yellow"], ["#]]L]]", "]]", "span", "gel-bokeh-chip gel-aero-lime"], ["#]]G]]", "]]", "span", "gel-bokeh-chip gel-aero-green"], ["#]]TU]]", "]]", "span", "gel-bokeh-chip gel-aero-turquoise"], ["#]]T]]", "]]", "span", "gel-bokeh-chip gel-aero-teal"], ["#]]C]]", "]]", "span", "gel-bokeh-chip gel-aero-cyan"], ["#]]B]]", "]]", "span", "gel-bokeh-chip gel-aero-blue"], ["#]]PR]]", "]]", "span", "gel-bokeh-chip gel-aero-purple"], ["#]]PK]]", "]]", "span", "gel-bokeh-chip gel-aero-pink"], ["#]]W]]", "]]", "span", "gel-bokeh-chip gel-aero-white"], ["#]]FG]]", "]]", "span", "gel-bokeh-chip gel-aero-fog"], ["#]]SL]]", "]]", "span", "gel-bokeh-chip gel-aero-slate"], ["#]]BK]]", "]]", "span", "gel-bokeh-chip gel-aero-black"], ["#|R|", "|", "span", "gel-glint-chip gel-aero-red"], ["#|O|", "|", "span", "gel-glint-chip gel-aero-orange"], ["#|GL|", "|", "span", "gel-glint-chip gel-aero-gold"], ["#|Y|", "|", "span", "gel-glint-chip gel-aero-yellow"], ["#|L|", "|", "span", "gel-glint-chip gel-aero-lime"], ["#|G|", "|", "span", "gel-glint-chip gel-aero-green"], ["#|TU|", "|", "span", "gel-glint-chip gel-aero-turquoise"], ["#|T|", "|", "span", "gel-glint-chip gel-aero-teal"], ["#|C|", "|", "span", "gel-glint-chip gel-aero-cyan"], ["#|B|", "|", "span", "gel-glint-chip gel-aero-blue"], ["#|PR|", "|", "span", "gel-glint-chip gel-aero-purple"], ["#|PK|", "|", "span", "gel-glint-chip gel-aero-pink"], ["#|W|", "|", "span", "gel-glint-chip gel-aero-white"], ["#|FG|", "|", "span", "gel-glint-chip gel-aero-fog"], ["#|SL|", "|", "span", "gel-glint-chip gel-aero-slate"], ["#|BK|", "|", "span", "gel-glint-chip gel-aero-black"], ["#=R=", "=", "span", "gel-backlit-chip gel-aero-red"], ["#=O=", "=", "span", "gel-backlit-chip gel-aero-orange"], ["#=GL=", "=", "span", "gel-backlit-chip gel-aero-gold"], ["#=Y=", "=", "span", "gel-backlit-chip gel-aero-yellow"], ["#=L=", "=", "span", "gel-backlit-chip gel-aero-lime"], ["#=G=", "=", "span", "gel-backlit-chip gel-aero-green"], ["#=TU=", "=", "span", "gel-backlit-chip gel-aero-turquoise"], ["#=T=", "=", "span", "gel-backlit-chip gel-aero-teal"], ["#=C=", "=", "span", "gel-backlit-chip gel-aero-cyan"], ["#=B=", "=", "span", "gel-backlit-chip gel-aero-blue"], ["#=PR=", "=", "span", "gel-backlit-chip gel-aero-purple"], ["#=PK=", "=", "span", "gel-backlit-chip gel-aero-pink"], ["#=W=", "=", "span", "gel-backlit-chip gel-aero-white"], ["#=FG=", "=", "span", "gel-backlit-chip gel-aero-fog"], ["#=SL=", "=", "span", "gel-backlit-chip gel-aero-slate"], ["#=BK=", "=", "span", "gel-backlit-chip gel-aero-black"], ["#<R<", "<", "span", "gel-ring-chip gel-aero-red"], ["#<O<", "<", "span", "gel-ring-chip gel-aero-orange"], ["#<GL<", "<", "span", "gel-ring-chip gel-aero-gold"], ["#<Y<", "<", "span", "gel-ring-chip gel-aero-yellow"], ["#<L<", "<", "span", "gel-ring-chip gel-aero-lime"], ["#<G<", "<", "span", "gel-ring-chip gel-aero-green"], ["#<TU<", "<", "span", "gel-ring-chip gel-aero-turquoise"], ["#<T<", "<", "span", "gel-ring-chip gel-aero-teal"], ["#<C<", "<", "span", "gel-ring-chip gel-aero-cyan"], ["#<B<", "<", "span", "gel-ring-chip gel-aero-blue"], ["#<PR<", "<", "span", "gel-ring-chip gel-aero-purple"], ["#<PK<", "<", "span", "gel-ring-chip gel-aero-pink"], ["#<W<", "<", "span", "gel-ring-chip gel-aero-white"], ["#<FG<", "<", "span", "gel-ring-chip gel-aero-fog"], ["#<SL<", "<", "span", "gel-ring-chip gel-aero-slate"], ["#<BK<", "<", "span", "gel-ring-chip gel-aero-black"], ["#_R_", "_", "span", "gel-obsidian-chip gel-aero-red"], ["#_O_", "_", "span", "gel-obsidian-chip gel-aero-orange"], ["#_GL_", "_", "span", "gel-obsidian-chip gel-aero-gold"], ["#_Y_", "_", "span", "gel-obsidian-chip gel-aero-yellow"], ["#_L_", "_", "span", "gel-obsidian-chip gel-aero-lime"], ["#_G_", "_", "span", "gel-obsidian-chip gel-aero-green"], ["#_TU_", "_", "span", "gel-obsidian-chip gel-aero-turquoise"], ["#_T_", "_", "span", "gel-obsidian-chip gel-aero-teal"], ["#_C_", "_", "span", "gel-obsidian-chip gel-aero-cyan"], ["#_B_", "_", "span", "gel-obsidian-chip gel-aero-blue"], ["#_PR_", "_", "span", "gel-obsidian-chip gel-aero-purple"], ["#_PK_", "_", "span", "gel-obsidian-chip gel-aero-pink"], ["#_W_", "_", "span", "gel-obsidian-chip gel-aero-white"], ["#_FG_", "_", "span", "gel-obsidian-chip gel-aero-fog"], ["#_SL_", "_", "span", "gel-obsidian-chip gel-aero-slate"], ["#_BK_", "_", "span", "gel-obsidian-chip gel-aero-black"], ["#$R$", "$", "span", "gel-prism-chip gel-aero-red"], ["#$O$", "$", "span", "gel-prism-chip gel-aero-orange"], ["#$GL$", "$", "span", "gel-prism-chip gel-aero-gold"], ["#$Y$", "$", "span", "gel-prism-chip gel-aero-yellow"], ["#$L$", "$", "span", "gel-prism-chip gel-aero-lime"], ["#$G$", "$", "span", "gel-prism-chip gel-aero-green"], ["#$TU$", "$", "span", "gel-prism-chip gel-aero-turquoise"], ["#$T$", "$", "span", "gel-prism-chip gel-aero-teal"], ["#$C$", "$", "span", "gel-prism-chip gel-aero-cyan"], ["#$B$", "$", "span", "gel-prism-chip gel-aero-blue"], ["#$PR$", "$", "span", "gel-prism-chip gel-aero-purple"], ["#$PK$", "$", "span", "gel-prism-chip gel-aero-pink"], ["#$W$", "$", "span", "gel-prism-chip gel-aero-white"], ["#$FG$", "$", "span", "gel-prism-chip gel-aero-fog"], ["#$SL$", "$", "span", "gel-prism-chip gel-aero-slate"], ["#$BK$", "$", "span", "gel-prism-chip gel-aero-black"], ["#!R!", "!", "span", "gel-tide-chip gel-aero-red"], ["#!O!", "!", "span", "gel-tide-chip gel-aero-orange"], ["#!GL!", "!", "span", "gel-tide-chip gel-aero-gold"], ["#!Y!", "!", "span", "gel-tide-chip gel-aero-yellow"], ["#!L!", "!", "span", "gel-tide-chip gel-aero-lime"], ["#!G!", "!", "span", "gel-tide-chip gel-aero-green"], ["#!TU!", "!", "span", "gel-tide-chip gel-aero-turquoise"], ["#!T!", "!", "span", "gel-tide-chip gel-aero-teal"], ["#!C!", "!", "span", "gel-tide-chip gel-aero-cyan"], ["#!B!", "!", "span", "gel-tide-chip gel-aero-blue"], ["#!PR!", "!", "span", "gel-tide-chip gel-aero-purple"], ["#!PK!", "!", "span", "gel-tide-chip gel-aero-pink"], ["#!W!", "!", "span", "gel-tide-chip gel-aero-white"], ["#!FG!", "!", "span", "gel-tide-chip gel-aero-fog"], ["#!SL!", "!", "span", "gel-tide-chip gel-aero-slate"], ["#!BK!", "!", "span", "gel-tide-chip gel-aero-black"], ["#~R~", "~", "span", "gel-well-chip gel-aero-red"], ["#~O~", "~", "span", "gel-well-chip gel-aero-orange"], ["#~GL~", "~", "span", "gel-well-chip gel-aero-gold"], ["#~Y~", "~", "span", "gel-well-chip gel-aero-yellow"], ["#~L~", "~", "span", "gel-well-chip gel-aero-lime"], ["#~G~", "~", "span", "gel-well-chip gel-aero-green"], ["#~TU~", "~", "span", "gel-well-chip gel-aero-turquoise"], ["#~T~", "~", "span", "gel-well-chip gel-aero-teal"], ["#~C~", "~", "span", "gel-well-chip gel-aero-cyan"], ["#~B~", "~", "span", "gel-well-chip gel-aero-blue"], ["#~PR~", "~", "span", "gel-well-chip gel-aero-purple"], ["#~PK~", "~", "span", "gel-well-chip gel-aero-pink"], ["#~W~", "~", "span", "gel-well-chip gel-aero-white"], ["#~FG~", "~", "span", "gel-well-chip gel-aero-fog"], ["#~SL~", "~", "span", "gel-well-chip gel-aero-slate"], ["#~BK~", "~", "span", "gel-well-chip gel-aero-black"], ["#!R!", "!", "span", "gel-satin-chip gel-satin-red"], ["#!O!", "!", "span", "gel-satin-chip gel-satin-orange"], ["#!GL!", "!", "span", "gel-satin-chip gel-satin-gold"], ["#!Y!", "!", "span", "gel-satin-chip gel-satin-yellow"], ["#!L!", "!", "span", "gel-satin-chip gel-satin-lime"], ["#!G!", "!", "span", "gel-satin-chip gel-satin-green"], ["#!TU!", "!", "span", "gel-satin-chip gel-satin-turquoise"], ["#!T!", "!", "span", "gel-satin-chip gel-satin-teal"], ["#!C!", "!", "span", "gel-satin-chip gel-satin-cyan"], ["#!B!", "!", "span", "gel-satin-chip gel-satin-blue"], ["#!PR!", "!", "span", "gel-satin-chip gel-satin-purple"], ["#!PK!", "!", "span", "gel-satin-chip gel-satin-pink"], ["#!W!", "!", "span", "gel-satin-chip gel-satin-white"], ["#!FG!", "!", "span", "gel-satin-chip gel-satin-fog"], ["#!SL!", "!", "span", "gel-satin-chip gel-satin-slate"], ["#!BK!", "!", "span", "gel-satin-chip gel-satin-black"], ["#?R?", "?", "span", "gel-glaze-chip gel-glaze-red"], ["#?O?", "?", "span", "gel-glaze-chip gel-glaze-orange"], ["#?GL?", "?", "span", "gel-glaze-chip gel-glaze-gold"], ["#?Y?", "?", "span", "gel-glaze-chip gel-glaze-yellow"], ["#?L?", "?", "span", "gel-glaze-chip gel-glaze-lime"], ["#?G?", "?", "span", "gel-glaze-chip gel-glaze-green"], ["#?TU?", "?", "span", "gel-glaze-chip gel-glaze-turquoise"], ["#?T?", "?", "span", "gel-glaze-chip gel-glaze-teal"], ["#?C?", "?", "span", "gel-glaze-chip gel-glaze-cyan"], ["#?B?", "?", "span", "gel-glaze-chip gel-glaze-blue"], ["#?PR?", "?", "span", "gel-glaze-chip gel-glaze-purple"], ["#?PK?", "?", "span", "gel-glaze-chip gel-glaze-pink"], ["#?W?", "?", "span", "gel-glaze-chip gel-glaze-white"], ["#?FG?", "?", "span", "gel-glaze-chip gel-glaze-fog"], ["#?SL?", "?", "span", "gel-glaze-chip gel-glaze-slate"], ["#?BK?", "?", "span", "gel-glaze-chip gel-glaze-black"], ["%1%R%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-red"], ["%1%O%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-orange"], ["%1%GL%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-gold"], ["%1%Y%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-yellow"], ["%1%L%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-lime"], ["%1%G%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-green"], ["%1%TU%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-turquoise"], ["%1%T%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-teal"], ["%1%C%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-cyan"], ["%1%B%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-blue"], ["%1%PR%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-purple"], ["%1%PK%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-pink"], ["%1%W%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-white"], ["%1%FG%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-fog"], ["%1%SL%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-slate"], ["%1%BK%", "%##", "span", "gel-sx-chip gel-sx-1 gel-sx-black"], ["%2%R%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-red"], ["%2%O%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-orange"], ["%2%GL%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-gold"], ["%2%Y%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-yellow"], ["%2%L%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-lime"], ["%2%G%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-green"], ["%2%TU%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-turquoise"], ["%2%T%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-teal"], ["%2%C%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-cyan"], ["%2%B%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-blue"], ["%2%PR%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-purple"], ["%2%PK%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-pink"], ["%2%W%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-white"], ["%2%FG%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-fog"], ["%2%SL%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-slate"], ["%2%BK%", "%##", "span", "gel-sx-chip gel-sx-2 gel-sx-black"], ["%3%R%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-red"], ["%3%O%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-orange"], ["%3%GL%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-gold"], ["%3%Y%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-yellow"], ["%3%L%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-lime"], ["%3%G%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-green"], ["%3%TU%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-turquoise"], ["%3%T%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-teal"], ["%3%C%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-cyan"], ["%3%B%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-blue"], ["%3%PR%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-purple"], ["%3%PK%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-pink"], ["%3%W%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-white"], ["%3%FG%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-fog"], ["%3%SL%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-slate"], ["%3%BK%", "%##", "span", "gel-sx-chip gel-sx-3 gel-sx-black"], ["%4%R%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-red"], ["%4%O%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-orange"], ["%4%GL%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-gold"], ["%4%Y%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-yellow"], ["%4%L%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-lime"], ["%4%G%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-green"], ["%4%TU%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-turquoise"], ["%4%T%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-teal"], ["%4%C%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-cyan"], ["%4%B%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-blue"], ["%4%PR%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-purple"], ["%4%PK%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-pink"], ["%4%W%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-white"], ["%4%FG%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-fog"], ["%4%SL%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-slate"], ["%4%BK%", "%##", "span", "gel-sx-chip gel-sx-4 gel-sx-black"], ["%5%R%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-red"], ["%5%O%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-orange"], ["%5%GL%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-gold"], ["%5%Y%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-yellow"], ["%5%L%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-lime"], ["%5%G%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-green"], ["%5%TU%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-turquoise"], ["%5%T%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-teal"], ["%5%C%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-cyan"], ["%5%B%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-blue"], ["%5%PR%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-purple"], ["%5%PK%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-pink"], ["%5%W%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-white"], ["%5%FG%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-fog"], ["%5%SL%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-slate"], ["%5%BK%", "%##", "span", "gel-sx-chip gel-sx-5 gel-sx-black"], ["%6%R%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-red"], ["%6%O%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-orange"], ["%6%GL%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-gold"], ["%6%Y%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-yellow"], ["%6%L%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-lime"], ["%6%G%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-green"], ["%6%TU%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-turquoise"], ["%6%T%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-teal"], ["%6%C%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-cyan"], ["%6%B%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-blue"], ["%6%PR%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-purple"], ["%6%PK%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-pink"], ["%6%W%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-white"], ["%6%FG%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-fog"], ["%6%SL%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-slate"], ["%6%BK%", "%##", "span", "gel-sx-chip gel-sx-6 gel-sx-black"], ["%7%R%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-red"], ["%7%O%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-orange"], ["%7%GL%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-gold"], ["%7%Y%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-yellow"], ["%7%L%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-lime"], ["%7%G%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-green"], ["%7%TU%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-turquoise"], ["%7%T%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-teal"], ["%7%C%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-cyan"], ["%7%B%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-blue"], ["%7%PR%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-purple"], ["%7%PK%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-pink"], ["%7%W%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-white"], ["%7%FG%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-fog"], ["%7%SL%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-slate"], ["%7%BK%", "%##", "span", "gel-sx-chip gel-sx-7 gel-sx-black"], ["%8%R%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-red"], ["%8%O%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-orange"], ["%8%GL%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-gold"], ["%8%Y%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-yellow"], ["%8%L%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-lime"], ["%8%G%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-green"], ["%8%TU%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-turquoise"], ["%8%T%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-teal"], ["%8%C%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-cyan"], ["%8%B%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-blue"], ["%8%PR%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-purple"], ["%8%PK%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-pink"], ["%8%W%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-white"], ["%8%FG%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-fog"], ["%8%SL%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-slate"], ["%8%BK%", "%##", "span", "gel-sx-chip gel-sx-8 gel-sx-black"], ["%9%R%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-red"], ["%9%O%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-orange"], ["%9%GL%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-gold"], ["%9%Y%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-yellow"], ["%9%L%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-lime"], ["%9%G%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-green"], ["%9%TU%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-turquoise"], ["%9%T%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-teal"], ["%9%C%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-cyan"], ["%9%B%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-blue"], ["%9%PR%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-purple"], ["%9%PK%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-pink"], ["%9%W%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-white"], ["%9%FG%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-fog"], ["%9%SL%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-slate"], ["%9%BK%", "%##", "span", "gel-sx-chip gel-sx-9 gel-sx-black"], ["%10%R%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-red"], ["%10%O%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-orange"], ["%10%GL%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-gold"], ["%10%Y%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-yellow"], ["%10%L%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-lime"], ["%10%G%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-green"], ["%10%TU%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-turquoise"], ["%10%T%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-teal"], ["%10%C%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-cyan"], ["%10%B%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-blue"], ["%10%PR%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-purple"], ["%10%PK%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-pink"], ["%10%W%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-white"], ["%10%FG%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-fog"], ["%10%SL%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-slate"], ["%10%BK%", "%##", "span", "gel-sx-chip gel-sx-10 gel-sx-black"], ["%11%R%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-red"], ["%11%O%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-orange"], ["%11%GL%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-gold"], ["%11%Y%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-yellow"], ["%11%L%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-lime"], ["%11%G%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-green"], ["%11%TU%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-turquoise"], ["%11%T%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-teal"], ["%11%C%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-cyan"], ["%11%B%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-blue"], ["%11%PR%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-purple"], ["%11%PK%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-pink"], ["%11%W%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-white"], ["%11%FG%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-fog"], ["%11%SL%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-slate"], ["%11%BK%", "%##", "span", "gel-sx-chip gel-sx-11 gel-sx-black"], ["%12%R%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-red"], ["%12%O%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-orange"], ["%12%GL%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-gold"], ["%12%Y%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-yellow"], ["%12%L%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-lime"], ["%12%G%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-green"], ["%12%TU%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-turquoise"], ["%12%T%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-teal"], ["%12%C%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-cyan"], ["%12%B%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-blue"], ["%12%PR%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-purple"], ["%12%PK%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-pink"], ["%12%W%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-white"], ["%12%FG%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-fog"], ["%12%SL%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-slate"], ["%12%BK%", "%##", "span", "gel-sx-chip gel-sx-12 gel-sx-black"], ["%13%R%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-red"], ["%13%O%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-orange"], ["%13%GL%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-gold"], ["%13%Y%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-yellow"], ["%13%L%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-lime"], ["%13%G%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-green"], ["%13%TU%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-turquoise"], ["%13%T%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-teal"], ["%13%C%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-cyan"], ["%13%B%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-blue"], ["%13%PR%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-purple"], ["%13%PK%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-pink"], ["%13%W%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-white"], ["%13%FG%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-fog"], ["%13%SL%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-slate"], ["%13%BK%", "%##", "span", "gel-sx-chip gel-sx-13 gel-sx-black"], ["%14%R%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-red"], ["%14%O%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-orange"], ["%14%GL%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-gold"], ["%14%Y%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-yellow"], ["%14%L%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-lime"], ["%14%G%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-green"], ["%14%TU%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-turquoise"], ["%14%T%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-teal"], ["%14%C%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-cyan"], ["%14%B%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-blue"], ["%14%PR%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-purple"], ["%14%PK%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-pink"], ["%14%W%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-white"], ["%14%FG%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-fog"], ["%14%SL%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-slate"], ["%14%BK%", "%##", "span", "gel-sx-chip gel-sx-14 gel-sx-black"], ["%15%R%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-red"], ["%15%O%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-orange"], ["%15%GL%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-gold"], ["%15%Y%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-yellow"], ["%15%L%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-lime"], ["%15%G%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-green"], ["%15%TU%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-turquoise"], ["%15%T%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-teal"], ["%15%C%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-cyan"], ["%15%B%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-blue"], ["%15%PR%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-purple"], ["%15%PK%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-pink"], ["%15%W%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-white"], ["%15%FG%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-fog"], ["%15%SL%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-slate"], ["%15%BK%", "%##", "span", "gel-sx-chip gel-sx-15 gel-sx-black"], ["%16%R%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-red"], ["%16%O%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-orange"], ["%16%GL%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-gold"], ["%16%Y%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-yellow"], ["%16%L%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-lime"], ["%16%G%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-green"], ["%16%TU%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-turquoise"], ["%16%T%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-teal"], ["%16%C%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-cyan"], ["%16%B%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-blue"], ["%16%PR%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-purple"], ["%16%PK%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-pink"], ["%16%W%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-white"], ["%16%FG%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-fog"], ["%16%SL%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-slate"], ["%16%BK%", "%##", "span", "gel-sx-chip gel-sx-16 gel-sx-black"], ["%17%R%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-red"], ["%17%O%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-orange"], ["%17%GL%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-gold"], ["%17%Y%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-yellow"], ["%17%L%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-lime"], ["%17%G%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-green"], ["%17%TU%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-turquoise"], ["%17%T%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-teal"], ["%17%C%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-cyan"], ["%17%B%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-blue"], ["%17%PR%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-purple"], ["%17%PK%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-pink"], ["%17%W%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-white"], ["%17%FG%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-fog"], ["%17%SL%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-slate"], ["%17%BK%", "%##", "span", "gel-sx-chip gel-sx-17 gel-sx-black"], ["%18%R%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-red"], ["%18%O%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-orange"], ["%18%GL%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-gold"], ["%18%Y%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-yellow"], ["%18%L%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-lime"], ["%18%G%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-green"], ["%18%TU%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-turquoise"], ["%18%T%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-teal"], ["%18%C%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-cyan"], ["%18%B%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-blue"], ["%18%PR%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-purple"], ["%18%PK%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-pink"], ["%18%W%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-white"], ["%18%FG%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-fog"], ["%18%SL%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-slate"], ["%18%BK%", "%##", "span", "gel-sx-chip gel-sx-18 gel-sx-black"], ["%19%R%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-red"], ["%19%O%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-orange"], ["%19%GL%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-gold"], ["%19%Y%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-yellow"], ["%19%L%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-lime"], ["%19%G%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-green"], ["%19%TU%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-turquoise"], ["%19%T%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-teal"], ["%19%C%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-cyan"], ["%19%B%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-blue"], ["%19%PR%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-purple"], ["%19%PK%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-pink"], ["%19%W%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-white"], ["%19%FG%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-fog"], ["%19%SL%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-slate"], ["%19%BK%", "%##", "span", "gel-sx-chip gel-sx-19 gel-sx-black"], ["%20%R%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-red"], ["%20%O%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-orange"], ["%20%GL%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-gold"], ["%20%Y%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-yellow"], ["%20%L%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-lime"], ["%20%G%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-green"], ["%20%TU%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-turquoise"], ["%20%T%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-teal"], ["%20%C%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-cyan"], ["%20%B%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-blue"], ["%20%PR%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-purple"], ["%20%PK%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-pink"], ["%20%W%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-white"], ["%20%FG%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-fog"], ["%20%SL%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-slate"], ["%20%BK%", "%##", "span", "gel-sx-chip gel-sx-20 gel-sx-black"], ["^^R^", "^^", "span", "gel-speech-chip gel-speech-red"], ["^^O^", "^^", "span", "gel-speech-chip gel-speech-orange"], ["^^GL^", "^^", "span", "gel-speech-chip gel-speech-gold"], ["^^Y^", "^^", "span", "gel-speech-chip gel-speech-yellow"], ["^^L^", "^^", "span", "gel-speech-chip gel-speech-lime"], ["^^G^", "^^", "span", "gel-speech-chip gel-speech-green"], ["^^TU^", "^^", "span", "gel-speech-chip gel-speech-turquoise"], ["^^T^", "^^", "span", "gel-speech-chip gel-speech-teal"], ["^^C^", "^^", "span", "gel-speech-chip gel-speech-cyan"], ["^^B^", "^^", "span", "gel-speech-chip gel-speech-blue"], ["^^PR^", "^^", "span", "gel-speech-chip gel-speech-purple"], ["^^PK^", "^^", "span", "gel-speech-chip gel-speech-pink"], ["^^W^", "^^", "span", "gel-speech-chip gel-speech-white"], ["^^FG^", "^^", "span", "gel-speech-chip gel-speech-fog"], ["^^SL^", "^^", "span", "gel-speech-chip gel-speech-slate"], ["^^BK^", "^^", "span", "gel-speech-chip gel-speech-black"], ["=+Y+=", "=+Y+=", "span", "gel-beacon-chip gel-beacon-y"], ["=+R+=", "=+R+=", "span", "gel-beacon-chip gel-beacon-r"], ["=+G+=", "=+G+=", "span", "gel-beacon-chip gel-beacon-g"], ["=+C+=", "=+C+=", "span", "gel-beacon-chip gel-beacon-c"], ["=+B+=", "=+B+=", "span", "gel-beacon-chip gel-beacon-b"], ["=+V+=", "=+V+=", "span", "gel-beacon-chip gel-beacon-v"], ["=+P+=", "=+P+=", "span", "gel-beacon-chip gel-beacon-p"], ["=+O+=", "=+O+=", "span", "gel-beacon-chip gel-beacon-o"], ["=+MG+=", "=+MG+=", "span", "gel-beacon-chip gel-beacon-mg"], ["=+LM+=", "=+LM+=", "span", "gel-beacon-chip gel-beacon-lm"], ["=+AQ+=", "=+AQ+=", "span", "gel-beacon-chip gel-beacon-aq"], ["=+SL+=", "=+SL+=", "span", "gel-beacon-chip gel-beacon-sl"], ["!!R!", "!!", "span", "gel-ticket-chip gel-ticket-red"], ["!!O!", "!!", "span", "gel-ticket-chip gel-ticket-orange"], ["!!GL!", "!!", "span", "gel-ticket-chip gel-ticket-gold"], ["!!Y!", "!!", "span", "gel-ticket-chip gel-ticket-yellow"], ["!!L!", "!!", "span", "gel-ticket-chip gel-ticket-lime"], ["!!G!", "!!", "span", "gel-ticket-chip gel-ticket-green"], ["!!TU!", "!!", "span", "gel-ticket-chip gel-ticket-turquoise"], ["!!T!", "!!", "span", "gel-ticket-chip gel-ticket-teal"], ["!!C!", "!!", "span", "gel-ticket-chip gel-ticket-cyan"], ["!!B!", "!!", "span", "gel-ticket-chip gel-ticket-blue"], ["!!PR!", "!!", "span", "gel-ticket-chip gel-ticket-purple"], ["!!PK!", "!!", "span", "gel-ticket-chip gel-ticket-pink"], ["!!W!", "!!", "span", "gel-ticket-chip gel-ticket-white"], ["!!FG!", "!!", "span", "gel-ticket-chip gel-ticket-fog"], ["!!SL!", "!!", "span", "gel-ticket-chip gel-ticket-slate"], ["!!BK!", "!!", "span", "gel-ticket-chip gel-ticket-black"], ["??R?", "??", "span", "gel-arrow-chip gel-arrow-red"], ["??O?", "??", "span", "gel-arrow-chip gel-arrow-orange"], ["??GL?", "??", "span", "gel-arrow-chip gel-arrow-gold"], ["??Y?", "??", "span", "gel-arrow-chip gel-arrow-yellow"], ["??L?", "??", "span", "gel-arrow-chip gel-arrow-lime"], ["??G?", "??", "span", "gel-arrow-chip gel-arrow-green"], ["??TU?", "??", "span", "gel-arrow-chip gel-arrow-turquoise"], ["??T?", "??", "span", "gel-arrow-chip gel-arrow-teal"], ["??C?", "??", "span", "gel-arrow-chip gel-arrow-cyan"], ["??B?", "??", "span", "gel-arrow-chip gel-arrow-blue"], ["??PR?", "??", "span", "gel-arrow-chip gel-arrow-purple"], ["??PK?", "??", "span", "gel-arrow-chip gel-arrow-pink"], ["??W?", "??", "span", "gel-arrow-chip gel-arrow-white"], ["??FG?", "??", "span", "gel-arrow-chip gel-arrow-fog"], ["??SL?", "??", "span", "gel-arrow-chip gel-arrow-slate"], ["??BK?", "??", "span", "gel-arrow-chip gel-arrow-black"], [",,R,", ",,", "span", "gel-dogear-chip gel-dogear-red"], [",,O,", ",,", "span", "gel-dogear-chip gel-dogear-orange"], [",,GL,", ",,", "span", "gel-dogear-chip gel-dogear-gold"], [",,Y,", ",,", "span", "gel-dogear-chip gel-dogear-yellow"], [",,L,", ",,", "span", "gel-dogear-chip gel-dogear-lime"], [",,G,", ",,", "span", "gel-dogear-chip gel-dogear-green"], [",,TU,", ",,", "span", "gel-dogear-chip gel-dogear-turquoise"], [",,T,", ",,", "span", "gel-dogear-chip gel-dogear-teal"], [",,C,", ",,", "span", "gel-dogear-chip gel-dogear-cyan"], [",,B,", ",,", "span", "gel-dogear-chip gel-dogear-blue"], [",,PR,", ",,", "span", "gel-dogear-chip gel-dogear-purple"], [",,PK,", ",,", "span", "gel-dogear-chip gel-dogear-pink"], [",,W,", ",,", "span", "gel-dogear-chip gel-dogear-white"], [",,FG,", ",,", "span", "gel-dogear-chip gel-dogear-fog"], [",,SL,", ",,", "span", "gel-dogear-chip gel-dogear-slate"], [",,BK,", ",,", "span", "gel-dogear-chip gel-dogear-black"], ["__R_", "__", "span", "gel-keycap-chip gel-keycap-red"], ["__O_", "__", "span", "gel-keycap-chip gel-keycap-orange"], ["__GL_", "__", "span", "gel-keycap-chip gel-keycap-gold"], ["__Y_", "__", "span", "gel-keycap-chip gel-keycap-yellow"], ["__L_", "__", "span", "gel-keycap-chip gel-keycap-lime"], ["__G_", "__", "span", "gel-keycap-chip gel-keycap-green"], ["__TU_", "__", "span", "gel-keycap-chip gel-keycap-turquoise"], ["__T_", "__", "span", "gel-keycap-chip gel-keycap-teal"], ["__C_", "__", "span", "gel-keycap-chip gel-keycap-cyan"], ["__B_", "__", "span", "gel-keycap-chip gel-keycap-blue"], ["__PR_", "__", "span", "gel-keycap-chip gel-keycap-purple"], ["__PK_", "__", "span", "gel-keycap-chip gel-keycap-pink"], ["__W_", "__", "span", "gel-keycap-chip gel-keycap-white"], ["__FG_", "__", "span", "gel-keycap-chip gel-keycap-fog"], ["__SL_", "__", "span", "gel-keycap-chip gel-keycap-slate"], ["__BK_", "__", "span", "gel-keycap-chip gel-keycap-black"], ["#%R%", "%", "span", "gel-flag-chip gel-flag-red"], ["#%O%", "%", "span", "gel-flag-chip gel-flag-orange"], ["#%GL%", "%", "span", "gel-flag-chip gel-flag-gold"], ["#%Y%", "%", "span", "gel-flag-chip gel-flag-yellow"], ["#%L%", "%", "span", "gel-flag-chip gel-flag-lime"], ["#%G%", "%", "span", "gel-flag-chip gel-flag-green"], ["#%TU%", "%", "span", "gel-flag-chip gel-flag-turquoise"], ["#%T%", "%", "span", "gel-flag-chip gel-flag-teal"], ["#%C%", "%", "span", "gel-flag-chip gel-flag-cyan"], ["#%B%", "%", "span", "gel-flag-chip gel-flag-blue"], ["#%PR%", "%", "span", "gel-flag-chip gel-flag-purple"], ["#%PK%", "%", "span", "gel-flag-chip gel-flag-pink"], ["#%W%", "%", "span", "gel-flag-chip gel-flag-white"], ["#%FG%", "%", "span", "gel-flag-chip gel-flag-fog"], ["#%SL%", "%", "span", "gel-flag-chip gel-flag-slate"], ["#%BK%", "%", "span", "gel-flag-chip gel-flag-black"], ["%C%", "%", "span", "gel-pill-chip gel-pill-cyan"], ["%O%", "%", "span", "gel-pill-chip gel-pill-orange"], ["%G%", "%", "span", "gel-pill-chip gel-pill-green"], ["%R%", "%", "span", "gel-pill-chip gel-pill-red"], ["%PR%", "%", "span", "gel-pill-chip gel-pill-purple"], ["%PK%", "%", "span", "gel-pill-chip gel-pill-pink"], ["%Y%", "%", "span", "gel-pill-chip gel-pill-yellow"], ["%B%", "%", "span", "gel-pill-chip gel-pill-blue"], ["%L%", "%", "span", "gel-pill-chip gel-pill-lime"], ["%T%", "%", "span", "gel-pill-chip gel-pill-teal"], ["%GL%", "%", "span", "gel-pill-chip gel-pill-gold"], ["%SL%", "%", "span", "gel-pill-chip gel-pill-slate"], ["%W%", "%", "span", "gel-pill-chip gel-pill-white"], ["%BK%", "%", "span", "gel-pill-chip gel-pill-black"], ["%FG%", "%", "span", "gel-pill-chip gel-pill-fog"], ["%TU%", "%", "span", "gel-pill-chip gel-pill-turquoise"], ["#/R=", "=", "span", "gel-jbean-chip jx-red"], ["#/O=", "=", "span", "gel-jbean-chip jx-orange"], ["#/GL=", "=", "span", "gel-jbean-chip jx-gold"], ["#/Y=", "=", "span", "gel-jbean-chip jx-yellow"], ["#/L=", "=", "span", "gel-jbean-chip jx-lime"], ["#/G=", "=", "span", "gel-jbean-chip jx-green"], ["#/TU=", "=", "span", "gel-jbean-chip jx-turquoise"], ["#/T=", "=", "span", "gel-jbean-chip jx-teal"], ["#/C=", "=", "span", "gel-jbean-chip jx-cyan"], ["#/B=", "=", "span", "gel-jbean-chip jx-blue"], ["#/PR=", "=", "span", "gel-jbean-chip jx-purple"], ["#/PK=", "=", "span", "gel-jbean-chip jx-pink"], ["#/W=", "=", "span", "gel-jbean-chip jx-white"], ["#/FG=", "=", "span", "gel-jbean-chip jx-fog"], ["#/SL=", "=", "span", "gel-jbean-chip jx-slate"], ["#/BK=", "=", "span", "gel-jbean-chip jx-black"], ["#/R~", "~", "span", "gel-gummy-chip jx-red"], ["#/O~", "~", "span", "gel-gummy-chip jx-orange"], ["#/GL~", "~", "span", "gel-gummy-chip jx-gold"], ["#/Y~", "~", "span", "gel-gummy-chip jx-yellow"], ["#/L~", "~", "span", "gel-gummy-chip jx-lime"], ["#/G~", "~", "span", "gel-gummy-chip jx-green"], ["#/TU~", "~", "span", "gel-gummy-chip jx-turquoise"], ["#/T~", "~", "span", "gel-gummy-chip jx-teal"], ["#/C~", "~", "span", "gel-gummy-chip jx-cyan"], ["#/B~", "~", "span", "gel-gummy-chip jx-blue"], ["#/PR~", "~", "span", "gel-gummy-chip jx-purple"], ["#/PK~", "~", "span", "gel-gummy-chip jx-pink"], ["#/W~", "~", "span", "gel-gummy-chip jx-white"], ["#/FG~", "~", "span", "gel-gummy-chip jx-fog"], ["#/SL~", "~", "span", "gel-gummy-chip jx-slate"], ["#/BK~", "~", "span", "gel-gummy-chip jx-black"], ["#/R+", "+", "span", "gel-jlayer-chip jx-red"], ["#/O+", "+", "span", "gel-jlayer-chip jx-orange"], ["#/GL+", "+", "span", "gel-jlayer-chip jx-gold"], ["#/Y+", "+", "span", "gel-jlayer-chip jx-yellow"], ["#/L+", "+", "span", "gel-jlayer-chip jx-lime"], ["#/G+", "+", "span", "gel-jlayer-chip jx-green"], ["#/TU+", "+", "span", "gel-jlayer-chip jx-turquoise"], ["#/T+", "+", "span", "gel-jlayer-chip jx-teal"], ["#/C+", "+", "span", "gel-jlayer-chip jx-cyan"], ["#/B+", "+", "span", "gel-jlayer-chip jx-blue"], ["#/PR+", "+", "span", "gel-jlayer-chip jx-purple"], ["#/PK+", "+", "span", "gel-jlayer-chip jx-pink"], ["#/W+", "+", "span", "gel-jlayer-chip jx-white"], ["#/FG+", "+", "span", "gel-jlayer-chip jx-fog"], ["#/SL+", "+", "span", "gel-jlayer-chip jx-slate"], ["#/BK+", "+", "span", "gel-jlayer-chip jx-black"], ["#/R^", "^", "span", "gel-jcube-chip jx-red"], ["#/O^", "^", "span", "gel-jcube-chip jx-orange"], ["#/GL^", "^", "span", "gel-jcube-chip jx-gold"], ["#/Y^", "^", "span", "gel-jcube-chip jx-yellow"], ["#/L^", "^", "span", "gel-jcube-chip jx-lime"], ["#/G^", "^", "span", "gel-jcube-chip jx-green"], ["#/TU^", "^", "span", "gel-jcube-chip jx-turquoise"], ["#/T^", "^", "span", "gel-jcube-chip jx-teal"], ["#/C^", "^", "span", "gel-jcube-chip jx-cyan"], ["#/B^", "^", "span", "gel-jcube-chip jx-blue"], ["#/PR^", "^", "span", "gel-jcube-chip jx-purple"], ["#/PK^", "^", "span", "gel-jcube-chip jx-pink"], ["#/W^", "^", "span", "gel-jcube-chip jx-white"], ["#/FG^", "^", "span", "gel-jcube-chip jx-fog"], ["#/SL^", "^", "span", "gel-jcube-chip jx-slate"], ["#/BK^", "^", "span", "gel-jcube-chip jx-black"], ["#/R%", "%", "span", "gel-jfruit-chip jx-red"], ["#/O%", "%", "span", "gel-jfruit-chip jx-orange"], ["#/GL%", "%", "span", "gel-jfruit-chip jx-gold"], ["#/Y%", "%", "span", "gel-jfruit-chip jx-yellow"], ["#/L%", "%", "span", "gel-jfruit-chip jx-lime"], ["#/G%", "%", "span", "gel-jfruit-chip jx-green"], ["#/TU%", "%", "span", "gel-jfruit-chip jx-turquoise"], ["#/T%", "%", "span", "gel-jfruit-chip jx-teal"], ["#/C%", "%", "span", "gel-jfruit-chip jx-cyan"], ["#/B%", "%", "span", "gel-jfruit-chip jx-blue"], ["#/PR%", "%", "span", "gel-jfruit-chip jx-purple"], ["#/PK%", "%", "span", "gel-jfruit-chip jx-pink"], ["#/W%", "%", "span", "gel-jfruit-chip jx-white"], ["#/FG%", "%", "span", "gel-jfruit-chip jx-fog"], ["#/SL%", "%", "span", "gel-jfruit-chip jx-slate"], ["#/BK%", "%", "span", "gel-jfruit-chip jx-black"], ["#/R!", "!", "span", "gel-jdrop-chip jx-red"], ["#/O!", "!", "span", "gel-jdrop-chip jx-orange"], ["#/GL!", "!", "span", "gel-jdrop-chip jx-gold"], ["#/Y!", "!", "span", "gel-jdrop-chip jx-yellow"], ["#/L!", "!", "span", "gel-jdrop-chip jx-lime"], ["#/G!", "!", "span", "gel-jdrop-chip jx-green"], ["#/TU!", "!", "span", "gel-jdrop-chip jx-turquoise"], ["#/T!", "!", "span", "gel-jdrop-chip jx-teal"], ["#/C!", "!", "span", "gel-jdrop-chip jx-cyan"], ["#/B!", "!", "span", "gel-jdrop-chip jx-blue"], ["#/PR!", "!", "span", "gel-jdrop-chip jx-purple"], ["#/PK!", "!", "span", "gel-jdrop-chip jx-pink"], ["#/W!", "!", "span", "gel-jdrop-chip jx-white"], ["#/FG!", "!", "span", "gel-jdrop-chip jx-fog"], ["#/SL!", "!", "span", "gel-jdrop-chip jx-slate"], ["#/BK!", "!", "span", "gel-jdrop-chip jx-black"], ["#/R?", "?", "span", "gel-jswirl-chip jx-red"], ["#/O?", "?", "span", "gel-jswirl-chip jx-orange"], ["#/GL?", "?", "span", "gel-jswirl-chip jx-gold"], ["#/Y?", "?", "span", "gel-jswirl-chip jx-yellow"], ["#/L?", "?", "span", "gel-jswirl-chip jx-lime"], ["#/G?", "?", "span", "gel-jswirl-chip jx-green"], ["#/TU?", "?", "span", "gel-jswirl-chip jx-turquoise"], ["#/T?", "?", "span", "gel-jswirl-chip jx-teal"], ["#/C?", "?", "span", "gel-jswirl-chip jx-cyan"], ["#/B?", "?", "span", "gel-jswirl-chip jx-blue"], ["#/PR?", "?", "span", "gel-jswirl-chip jx-purple"], ["#/PK?", "?", "span", "gel-jswirl-chip jx-pink"], ["#/W?", "?", "span", "gel-jswirl-chip jx-white"], ["#/FG?", "?", "span", "gel-jswirl-chip jx-fog"], ["#/SL?", "?", "span", "gel-jswirl-chip jx-slate"], ["#/BK?", "?", "span", "gel-jswirl-chip jx-black"], ["#/R#", "#", "span", "gel-jtart-chip jx-red"], ["#/O#", "#", "span", "gel-jtart-chip jx-orange"], ["#/GL#", "#", "span", "gel-jtart-chip jx-gold"], ["#/Y#", "#", "span", "gel-jtart-chip jx-yellow"], ["#/L#", "#", "span", "gel-jtart-chip jx-lime"], ["#/G#", "#", "span", "gel-jtart-chip jx-green"], ["#/TU#", "#", "span", "gel-jtart-chip jx-turquoise"], ["#/T#", "#", "span", "gel-jtart-chip jx-teal"], ["#/C#", "#", "span", "gel-jtart-chip jx-cyan"], ["#/B#", "#", "span", "gel-jtart-chip jx-blue"], ["#/PR#", "#", "span", "gel-jtart-chip jx-purple"], ["#/PK#", "#", "span", "gel-jtart-chip jx-pink"], ["#/W#", "#", "span", "gel-jtart-chip jx-white"], ["#/FG#", "#", "span", "gel-jtart-chip jx-fog"], ["#/SL#", "#", "span", "gel-jtart-chip jx-slate"], ["#/BK#", "#", "span", "gel-jtart-chip jx-black"], ["#/R-", "-", "span", "gel-jwobble-chip jx-red"], ["#/O-", "-", "span", "gel-jwobble-chip jx-orange"], ["#/GL-", "-", "span", "gel-jwobble-chip jx-gold"], ["#/Y-", "-", "span", "gel-jwobble-chip jx-yellow"], ["#/L-", "-", "span", "gel-jwobble-chip jx-lime"], ["#/G-", "-", "span", "gel-jwobble-chip jx-green"], ["#/TU-", "-", "span", "gel-jwobble-chip jx-turquoise"], ["#/T-", "-", "span", "gel-jwobble-chip jx-teal"], ["#/C-", "-", "span", "gel-jwobble-chip jx-cyan"], ["#/B-", "-", "span", "gel-jwobble-chip jx-blue"], ["#/PR-", "-", "span", "gel-jwobble-chip jx-purple"], ["#/PK-", "-", "span", "gel-jwobble-chip jx-pink"], ["#/W-", "-", "span", "gel-jwobble-chip jx-white"], ["#/FG-", "-", "span", "gel-jwobble-chip jx-fog"], ["#/SL-", "-", "span", "gel-jwobble-chip jx-slate"], ["#/BK-", "-", "span", "gel-jwobble-chip jx-black"], ["#/R.", ".", "span", "gel-jglit-chip jx-red"], ["#/O.", ".", "span", "gel-jglit-chip jx-orange"], ["#/GL.", ".", "span", "gel-jglit-chip jx-gold"], ["#/Y.", ".", "span", "gel-jglit-chip jx-yellow"], ["#/L.", ".", "span", "gel-jglit-chip jx-lime"], ["#/G.", ".", "span", "gel-jglit-chip jx-green"], ["#/TU.", ".", "span", "gel-jglit-chip jx-turquoise"], ["#/T.", ".", "span", "gel-jglit-chip jx-teal"], ["#/C.", ".", "span", "gel-jglit-chip jx-cyan"], ["#/B.", ".", "span", "gel-jglit-chip jx-blue"], ["#/PR.", ".", "span", "gel-jglit-chip jx-purple"], ["#/PK.", ".", "span", "gel-jglit-chip jx-pink"], ["#/W.", ".", "span", "gel-jglit-chip jx-white"], ["#/FG.", ".", "span", "gel-jglit-chip jx-fog"], ["#/SL.", ".", "span", "gel-jglit-chip jx-slate"], ["#/BK.", ".", "span", "gel-jglit-chip jx-black"], ["#/R*", "*", "span", "gel-jstar-chip jx-red"], ["#/O*", "*", "span", "gel-jstar-chip jx-orange"], ["#/GL*", "*", "span", "gel-jstar-chip jx-gold"], ["#/Y*", "*", "span", "gel-jstar-chip jx-yellow"], ["#/L*", "*", "span", "gel-jstar-chip jx-lime"], ["#/G*", "*", "span", "gel-jstar-chip jx-green"], ["#/TU*", "*", "span", "gel-jstar-chip jx-turquoise"], ["#/T*", "*", "span", "gel-jstar-chip jx-teal"], ["#/C*", "*", "span", "gel-jstar-chip jx-cyan"], ["#/B*", "*", "span", "gel-jstar-chip jx-blue"], ["#/PR*", "*", "span", "gel-jstar-chip jx-purple"], ["#/PK*", "*", "span", "gel-jstar-chip jx-pink"], ["#/W*", "*", "span", "gel-jstar-chip jx-white"], ["#/FG*", "*", "span", "gel-jstar-chip jx-fog"], ["#/SL*", "*", "span", "gel-jstar-chip jx-slate"], ["#/BK*", "*", "span", "gel-jstar-chip jx-black"], ["#/R@", "@", "span", "gel-jegg-chip jx-red"], ["#/O@", "@", "span", "gel-jegg-chip jx-orange"], ["#/GL@", "@", "span", "gel-jegg-chip jx-gold"], ["#/Y@", "@", "span", "gel-jegg-chip jx-yellow"], ["#/L@", "@", "span", "gel-jegg-chip jx-lime"], ["#/G@", "@", "span", "gel-jegg-chip jx-green"], ["#/TU@", "@", "span", "gel-jegg-chip jx-turquoise"], ["#/T@", "@", "span", "gel-jegg-chip jx-teal"], ["#/C@", "@", "span", "gel-jegg-chip jx-cyan"], ["#/B@", "@", "span", "gel-jegg-chip jx-blue"], ["#/PR@", "@", "span", "gel-jegg-chip jx-purple"], ["#/PK@", "@", "span", "gel-jegg-chip jx-pink"], ["#/W@", "@", "span", "gel-jegg-chip jx-white"], ["#/FG@", "@", "span", "gel-jegg-chip jx-fog"], ["#/SL@", "@", "span", "gel-jegg-chip jx-slate"], ["#/BK@", "@", "span", "gel-jegg-chip jx-black"], ["#/R&", "&", "span", "gel-jworm-chip jx-red"], ["#/O&", "&", "span", "gel-jworm-chip jx-orange"], ["#/GL&", "&", "span", "gel-jworm-chip jx-gold"], ["#/Y&", "&", "span", "gel-jworm-chip jx-yellow"], ["#/L&", "&", "span", "gel-jworm-chip jx-lime"], ["#/G&", "&", "span", "gel-jworm-chip jx-green"], ["#/TU&", "&", "span", "gel-jworm-chip jx-turquoise"], ["#/T&", "&", "span", "gel-jworm-chip jx-teal"], ["#/C&", "&", "span", "gel-jworm-chip jx-cyan"], ["#/B&", "&", "span", "gel-jworm-chip jx-blue"], ["#/PR&", "&", "span", "gel-jworm-chip jx-purple"], ["#/PK&", "&", "span", "gel-jworm-chip jx-pink"], ["#/W&", "&", "span", "gel-jworm-chip jx-white"], ["#/FG&", "&", "span", "gel-jworm-chip jx-fog"], ["#/SL&", "&", "span", "gel-jworm-chip jx-slate"], ["#/BK&", "&", "span", "gel-jworm-chip jx-black"], ["#/R$", "$", "span", "gel-jcitrus-chip jx-red"], ["#/O$", "$", "span", "gel-jcitrus-chip jx-orange"], ["#/GL$", "$", "span", "gel-jcitrus-chip jx-gold"], ["#/Y$", "$", "span", "gel-jcitrus-chip jx-yellow"], ["#/L$", "$", "span", "gel-jcitrus-chip jx-lime"], ["#/G$", "$", "span", "gel-jcitrus-chip jx-green"], ["#/TU$", "$", "span", "gel-jcitrus-chip jx-turquoise"], ["#/T$", "$", "span", "gel-jcitrus-chip jx-teal"], ["#/C$", "$", "span", "gel-jcitrus-chip jx-cyan"], ["#/B$", "$", "span", "gel-jcitrus-chip jx-blue"], ["#/PR$", "$", "span", "gel-jcitrus-chip jx-purple"], ["#/PK$", "$", "span", "gel-jcitrus-chip jx-pink"], ["#/W$", "$", "span", "gel-jcitrus-chip jx-white"], ["#/FG$", "$", "span", "gel-jcitrus-chip jx-fog"], ["#/SL$", "$", "span", "gel-jcitrus-chip jx-slate"], ["#/BK$", "$", "span", "gel-jcitrus-chip jx-black"], ["#/R|", "|", "span", "gel-jstripe-chip jx-red"], ["#/O|", "|", "span", "gel-jstripe-chip jx-orange"], ["#/GL|", "|", "span", "gel-jstripe-chip jx-gold"], ["#/Y|", "|", "span", "gel-jstripe-chip jx-yellow"], ["#/L|", "|", "span", "gel-jstripe-chip jx-lime"], ["#/G|", "|", "span", "gel-jstripe-chip jx-green"], ["#/TU|", "|", "span", "gel-jstripe-chip jx-turquoise"], ["#/T|", "|", "span", "gel-jstripe-chip jx-teal"], ["#/C|", "|", "span", "gel-jstripe-chip jx-cyan"], ["#/B|", "|", "span", "gel-jstripe-chip jx-blue"], ["#/PR|", "|", "span", "gel-jstripe-chip jx-purple"], ["#/PK|", "|", "span", "gel-jstripe-chip jx-pink"], ["#/W|", "|", "span", "gel-jstripe-chip jx-white"], ["#/FG|", "|", "span", "gel-jstripe-chip jx-fog"], ["#/SL|", "|", "span", "gel-jstripe-chip jx-slate"], ["#/BK|", "|", "span", "gel-jstripe-chip jx-black"], ["#/R<", "<", "span", "gel-jheart-chip jx-red"], ["#/O<", "<", "span", "gel-jheart-chip jx-orange"], ["#/GL<", "<", "span", "gel-jheart-chip jx-gold"], ["#/Y<", "<", "span", "gel-jheart-chip jx-yellow"], ["#/L<", "<", "span", "gel-jheart-chip jx-lime"], ["#/G<", "<", "span", "gel-jheart-chip jx-green"], ["#/TU<", "<", "span", "gel-jheart-chip jx-turquoise"], ["#/T<", "<", "span", "gel-jheart-chip jx-teal"], ["#/C<", "<", "span", "gel-jheart-chip jx-cyan"], ["#/B<", "<", "span", "gel-jheart-chip jx-blue"], ["#/PR<", "<", "span", "gel-jheart-chip jx-purple"], ["#/PK<", "<", "span", "gel-jheart-chip jx-pink"], ["#/W<", "<", "span", "gel-jheart-chip jx-white"], ["#/FG<", "<", "span", "gel-jheart-chip jx-fog"], ["#/SL<", "<", "span", "gel-jheart-chip jx-slate"], ["#/BK<", "<", "span", "gel-jheart-chip jx-black"], ["#/R>", ">", "span", "gel-jpill-chip jx-red"], ["#/O>", ">", "span", "gel-jpill-chip jx-orange"], ["#/GL>", ">", "span", "gel-jpill-chip jx-gold"], ["#/Y>", ">", "span", "gel-jpill-chip jx-yellow"], ["#/L>", ">", "span", "gel-jpill-chip jx-lime"], ["#/G>", ">", "span", "gel-jpill-chip jx-green"], ["#/TU>", ">", "span", "gel-jpill-chip jx-turquoise"], ["#/T>", ">", "span", "gel-jpill-chip jx-teal"], ["#/C>", ">", "span", "gel-jpill-chip jx-cyan"], ["#/B>", ">", "span", "gel-jpill-chip jx-blue"], ["#/PR>", ">", "span", "gel-jpill-chip jx-purple"], ["#/PK>", ">", "span", "gel-jpill-chip jx-pink"], ["#/W>", ">", "span", "gel-jpill-chip jx-white"], ["#/FG>", ">", "span", "gel-jpill-chip jx-fog"], ["#/SL>", ">", "span", "gel-jpill-chip jx-slate"], ["#/BK>", ">", "span", "gel-jpill-chip jx-black"], ["#/R_", "_", "span", "gel-jboba-chip jx-red"], ["#/O_", "_", "span", "gel-jboba-chip jx-orange"], ["#/GL_", "_", "span", "gel-jboba-chip jx-gold"], ["#/Y_", "_", "span", "gel-jboba-chip jx-yellow"], ["#/L_", "_", "span", "gel-jboba-chip jx-lime"], ["#/G_", "_", "span", "gel-jboba-chip jx-green"], ["#/TU_", "_", "span", "gel-jboba-chip jx-turquoise"], ["#/T_", "_", "span", "gel-jboba-chip jx-teal"], ["#/C_", "_", "span", "gel-jboba-chip jx-cyan"], ["#/B_", "_", "span", "gel-jboba-chip jx-blue"], ["#/PR_", "_", "span", "gel-jboba-chip jx-purple"], ["#/PK_", "_", "span", "gel-jboba-chip jx-pink"], ["#/W_", "_", "span", "gel-jboba-chip jx-white"], ["#/FG_", "_", "span", "gel-jboba-chip jx-fog"], ["#/SL_", "_", "span", "gel-jboba-chip jx-slate"], ["#/BK_", "_", "span", "gel-jboba-chip jx-black"], ["#/R[", "[", "span", "gel-jmold-chip jx-red"], ["#/O[", "[", "span", "gel-jmold-chip jx-orange"], ["#/GL[", "[", "span", "gel-jmold-chip jx-gold"], ["#/Y[", "[", "span", "gel-jmold-chip jx-yellow"], ["#/L[", "[", "span", "gel-jmold-chip jx-lime"], ["#/G[", "[", "span", "gel-jmold-chip jx-green"], ["#/TU[", "[", "span", "gel-jmold-chip jx-turquoise"], ["#/T[", "[", "span", "gel-jmold-chip jx-teal"], ["#/C[", "[", "span", "gel-jmold-chip jx-cyan"], ["#/B[", "[", "span", "gel-jmold-chip jx-blue"], ["#/PR[", "[", "span", "gel-jmold-chip jx-purple"], ["#/PK[", "[", "span", "gel-jmold-chip jx-pink"], ["#/W[", "[", "span", "gel-jmold-chip jx-white"], ["#/FG[", "[", "span", "gel-jmold-chip jx-fog"], ["#/SL[", "[", "span", "gel-jmold-chip jx-slate"], ["#/BK[", "[", "span", "gel-jmold-chip jx-black"], ["#/R]", "]", "span", "gel-jsplat-chip jx-red"], ["#/O]", "]", "span", "gel-jsplat-chip jx-orange"], ["#/GL]", "]", "span", "gel-jsplat-chip jx-gold"], ["#/Y]", "]", "span", "gel-jsplat-chip jx-yellow"], ["#/L]", "]", "span", "gel-jsplat-chip jx-lime"], ["#/G]", "]", "span", "gel-jsplat-chip jx-green"], ["#/TU]", "]", "span", "gel-jsplat-chip jx-turquoise"], ["#/T]", "]", "span", "gel-jsplat-chip jx-teal"], ["#/C]", "]", "span", "gel-jsplat-chip jx-cyan"], ["#/B]", "]", "span", "gel-jsplat-chip jx-blue"], ["#/PR]", "]", "span", "gel-jsplat-chip jx-purple"], ["#/PK]", "]", "span", "gel-jsplat-chip jx-pink"], ["#/W]", "]", "span", "gel-jsplat-chip jx-white"], ["#/FG]", "]", "span", "gel-jsplat-chip jx-fog"], ["#/SL]", "]", "span", "gel-jsplat-chip jx-slate"], ["#/BK]", "]", "span", "gel-jsplat-chip jx-black"], ["#/R{", "{", "span", "gel-jfrost-chip jx-red"], ["#/O{", "{", "span", "gel-jfrost-chip jx-orange"], ["#/GL{", "{", "span", "gel-jfrost-chip jx-gold"], ["#/Y{", "{", "span", "gel-jfrost-chip jx-yellow"], ["#/L{", "{", "span", "gel-jfrost-chip jx-lime"], ["#/G{", "{", "span", "gel-jfrost-chip jx-green"], ["#/TU{", "{", "span", "gel-jfrost-chip jx-turquoise"], ["#/T{", "{", "span", "gel-jfrost-chip jx-teal"], ["#/C{", "{", "span", "gel-jfrost-chip jx-cyan"], ["#/B{", "{", "span", "gel-jfrost-chip jx-blue"], ["#/PR{", "{", "span", "gel-jfrost-chip jx-purple"], ["#/PK{", "{", "span", "gel-jfrost-chip jx-pink"], ["#/W{", "{", "span", "gel-jfrost-chip jx-white"], ["#/FG{", "{", "span", "gel-jfrost-chip jx-fog"], ["#/SL{", "{", "span", "gel-jfrost-chip jx-slate"], ["#/BK{", "{", "span", "gel-jfrost-chip jx-black"], ["#/R}", "}", "span", "gel-jice-chip jx-red"], ["#/O}", "}", "span", "gel-jice-chip jx-orange"], ["#/GL}", "}", "span", "gel-jice-chip jx-gold"], ["#/Y}", "}", "span", "gel-jice-chip jx-yellow"], ["#/L}", "}", "span", "gel-jice-chip jx-lime"], ["#/G}", "}", "span", "gel-jice-chip jx-green"], ["#/TU}", "}", "span", "gel-jice-chip jx-turquoise"], ["#/T}", "}", "span", "gel-jice-chip jx-teal"], ["#/C}", "}", "span", "gel-jice-chip jx-cyan"], ["#/B}", "}", "span", "gel-jice-chip jx-blue"], ["#/PR}", "}", "span", "gel-jice-chip jx-purple"], ["#/PK}", "}", "span", "gel-jice-chip jx-pink"], ["#/W}", "}", "span", "gel-jice-chip jx-white"], ["#/FG}", "}", "span", "gel-jice-chip jx-fog"], ["#/SL}", "}", "span", "gel-jice-chip jx-slate"], ["#/BK}", "}", "span", "gel-jice-chip jx-black"], ["#/R(", "(", "span", "gel-jglow-chip jx-red"], ["#/O(", "(", "span", "gel-jglow-chip jx-orange"], ["#/GL(", "(", "span", "gel-jglow-chip jx-gold"], ["#/Y(", "(", "span", "gel-jglow-chip jx-yellow"], ["#/L(", "(", "span", "gel-jglow-chip jx-lime"], ["#/G(", "(", "span", "gel-jglow-chip jx-green"], ["#/TU(", "(", "span", "gel-jglow-chip jx-turquoise"], ["#/T(", "(", "span", "gel-jglow-chip jx-teal"], ["#/C(", "(", "span", "gel-jglow-chip jx-cyan"], ["#/B(", "(", "span", "gel-jglow-chip jx-blue"], ["#/PR(", "(", "span", "gel-jglow-chip jx-purple"], ["#/PK(", "(", "span", "gel-jglow-chip jx-pink"], ["#/W(", "(", "span", "gel-jglow-chip jx-white"], ["#/FG(", "(", "span", "gel-jglow-chip jx-fog"], ["#/SL(", "(", "span", "gel-jglow-chip jx-slate"], ["#/BK(", "(", "span", "gel-jglow-chip jx-black"], ["#/R)", ")", "span", "gel-jmarble-chip jx-red"], ["#/O)", ")", "span", "gel-jmarble-chip jx-orange"], ["#/GL)", ")", "span", "gel-jmarble-chip jx-gold"], ["#/Y)", ")", "span", "gel-jmarble-chip jx-yellow"], ["#/L)", ")", "span", "gel-jmarble-chip jx-lime"], ["#/G)", ")", "span", "gel-jmarble-chip jx-green"], ["#/TU)", ")", "span", "gel-jmarble-chip jx-turquoise"], ["#/T)", ")", "span", "gel-jmarble-chip jx-teal"], ["#/C)", ")", "span", "gel-jmarble-chip jx-cyan"], ["#/B)", ")", "span", "gel-jmarble-chip jx-blue"], ["#/PR)", ")", "span", "gel-jmarble-chip jx-purple"], ["#/PK)", ")", "span", "gel-jmarble-chip jx-pink"], ["#/W)", ")", "span", "gel-jmarble-chip jx-white"], ["#/FG)", ")", "span", "gel-jmarble-chip jx-fog"], ["#/SL)", ")", "span", "gel-jmarble-chip jx-slate"], ["#/BK)", ")", "span", "gel-jmarble-chip jx-black"], ["#/R\"", "\"", "span", "gel-jdusk-chip jx-red"], ["#/O\"", "\"", "span", "gel-jdusk-chip jx-orange"], ["#/GL\"", "\"", "span", "gel-jdusk-chip jx-gold"], ["#/Y\"", "\"", "span", "gel-jdusk-chip jx-yellow"], ["#/L\"", "\"", "span", "gel-jdusk-chip jx-lime"], ["#/G\"", "\"", "span", "gel-jdusk-chip jx-green"], ["#/TU\"", "\"", "span", "gel-jdusk-chip jx-turquoise"], ["#/T\"", "\"", "span", "gel-jdusk-chip jx-teal"], ["#/C\"", "\"", "span", "gel-jdusk-chip jx-cyan"], ["#/B\"", "\"", "span", "gel-jdusk-chip jx-blue"], ["#/PR\"", "\"", "span", "gel-jdusk-chip jx-purple"], ["#/PK\"", "\"", "span", "gel-jdusk-chip jx-pink"], ["#/W\"", "\"", "span", "gel-jdusk-chip jx-white"], ["#/FG\"", "\"", "span", "gel-jdusk-chip jx-fog"], ["#/SL\"", "\"", "span", "gel-jdusk-chip jx-slate"], ["#/BK\"", "\"", "span", "gel-jdusk-chip jx-black"], ["#/R1", "1", "span", "gel-jdring-chip jx-red"], ["#/O1", "1", "span", "gel-jdring-chip jx-orange"], ["#/GL1", "1", "span", "gel-jdring-chip jx-gold"], ["#/Y1", "1", "span", "gel-jdring-chip jx-yellow"], ["#/L1", "1", "span", "gel-jdring-chip jx-lime"], ["#/G1", "1", "span", "gel-jdring-chip jx-green"], ["#/TU1", "1", "span", "gel-jdring-chip jx-turquoise"], ["#/T1", "1", "span", "gel-jdring-chip jx-teal"], ["#/C1", "1", "span", "gel-jdring-chip jx-cyan"], ["#/B1", "1", "span", "gel-jdring-chip jx-blue"], ["#/PR1", "1", "span", "gel-jdring-chip jx-purple"], ["#/PK1", "1", "span", "gel-jdring-chip jx-pink"], ["#/W1", "1", "span", "gel-jdring-chip jx-white"], ["#/FG1", "1", "span", "gel-jdring-chip jx-fog"], ["#/SL1", "1", "span", "gel-jdring-chip jx-slate"], ["#/BK1", "1", "span", "gel-jdring-chip jx-black"], ["#/R2", "2", "span", "gel-jdash-chip jx-red"], ["#/O2", "2", "span", "gel-jdash-chip jx-orange"], ["#/GL2", "2", "span", "gel-jdash-chip jx-gold"], ["#/Y2", "2", "span", "gel-jdash-chip jx-yellow"], ["#/L2", "2", "span", "gel-jdash-chip jx-lime"], ["#/G2", "2", "span", "gel-jdash-chip jx-green"], ["#/TU2", "2", "span", "gel-jdash-chip jx-turquoise"], ["#/T2", "2", "span", "gel-jdash-chip jx-teal"], ["#/C2", "2", "span", "gel-jdash-chip jx-cyan"], ["#/B2", "2", "span", "gel-jdash-chip jx-blue"], ["#/PR2", "2", "span", "gel-jdash-chip jx-purple"], ["#/PK2", "2", "span", "gel-jdash-chip jx-pink"], ["#/W2", "2", "span", "gel-jdash-chip jx-white"], ["#/FG2", "2", "span", "gel-jdash-chip jx-fog"], ["#/SL2", "2", "span", "gel-jdash-chip jx-slate"], ["#/BK2", "2", "span", "gel-jdash-chip jx-black"], ["#/R3", "3", "span", "gel-jdrip-chip jx-red"], ["#/O3", "3", "span", "gel-jdrip-chip jx-orange"], ["#/GL3", "3", "span", "gel-jdrip-chip jx-gold"], ["#/Y3", "3", "span", "gel-jdrip-chip jx-yellow"], ["#/L3", "3", "span", "gel-jdrip-chip jx-lime"], ["#/G3", "3", "span", "gel-jdrip-chip jx-green"], ["#/TU3", "3", "span", "gel-jdrip-chip jx-turquoise"], ["#/T3", "3", "span", "gel-jdrip-chip jx-teal"], ["#/C3", "3", "span", "gel-jdrip-chip jx-cyan"], ["#/B3", "3", "span", "gel-jdrip-chip jx-blue"], ["#/PR3", "3", "span", "gel-jdrip-chip jx-purple"], ["#/PK3", "3", "span", "gel-jdrip-chip jx-pink"], ["#/W3", "3", "span", "gel-jdrip-chip jx-white"], ["#/FG3", "3", "span", "gel-jdrip-chip jx-fog"], ["#/SL3", "3", "span", "gel-jdrip-chip jx-slate"], ["#/BK3", "3", "span", "gel-jdrip-chip jx-black"], ["#/R4", "4", "span", "gel-jbead-chip jx-red"], ["#/O4", "4", "span", "gel-jbead-chip jx-orange"], ["#/GL4", "4", "span", "gel-jbead-chip jx-gold"], ["#/Y4", "4", "span", "gel-jbead-chip jx-yellow"], ["#/L4", "4", "span", "gel-jbead-chip jx-lime"], ["#/G4", "4", "span", "gel-jbead-chip jx-green"], ["#/TU4", "4", "span", "gel-jbead-chip jx-turquoise"], ["#/T4", "4", "span", "gel-jbead-chip jx-teal"], ["#/C4", "4", "span", "gel-jbead-chip jx-cyan"], ["#/B4", "4", "span", "gel-jbead-chip jx-blue"], ["#/PR4", "4", "span", "gel-jbead-chip jx-purple"], ["#/PK4", "4", "span", "gel-jbead-chip jx-pink"], ["#/W4", "4", "span", "gel-jbead-chip jx-white"], ["#/FG4", "4", "span", "gel-jbead-chip jx-fog"], ["#/SL4", "4", "span", "gel-jbead-chip jx-slate"], ["#/BK4", "4", "span", "gel-jbead-chip jx-black"], ["~WD~", "~WD~", "span", "gel-chip-waterdrop"], ["~SF~", "~SF~", "span", "gel-chip-solarflare"], ["~AW~", "~AW~", "span", "gel-chip-aurorawave"], ["~FN~", "~FN~", "span", "applet-foldout-tab"], ["~TS~", "~TS~", "span", "applet-aqua-switch"], ["~SM~", "~SM~", "span", "applet-glass-stamp"], ["~TB~", "~TB~", "span", "applet-state-button state-green"], ["~VD~", "~VD~", "span", "applet-volume-dial"], ["~BC~", "~BC~", "span", "applet-battery-cell"], ["~CD~", "~CD~", "span", "applet-calendar-desk"], ["~SR~", "~SR~", "span", "applet-star-rating"], ["~CC~", "~CC~", "span", "applet-counter-badge"], ["~LK~", "~LK~", "span", "applet-security-latch"], ["~PR~", "~PR~", "span", "applet-playback-ribbon"], ["~CR~", "~CR~", "span", "applet-cpu-gauge"], ["~SI~", "~SI~", "span", "applet-stepper-mesh"], ["~MP~", "~MP~", "span", "effect-mercury-pearl"], ["~PG~", "~PG~", "span", "effect-prism-refract"], ["~CB~", "~CB~", "span", "effect-screen-cavity"], ["~SR~", "~SR~", "span", "effect-sunlight-ray"], ["~OA~", "~OA~", "span", "effect-abyssal-plate"], ["~MM~", "~MM~", "span", "effect-metallic-mesh"], ["~FE~", "~FE~", "span", "effect-fluid-expand"], ["~MR~", "~MR~", "span", "effect-metric-cavity"], ["~PO~", "~PO~", "span", "effect-pearl-orb"], ["~LF~", "~LF~", "span", "effect-lens-flare"], ["~DS~", "~DS~", "span", "effect-drop-shadow-window"], ["~GL~", "~GL~", "span", "effect-glow-tube"], ["~HB~", "~HB~", "span", "effect-hardware-bevel"], ["~IS~", "~IS~", "span", "effect-screen-segment"], ["~GC~", "~GC~", "span", "effect-gel-capsule"], ["~KO~", "~KO~", "span", "effect-fluid-orbit"], ["~XG~", "~XG~", "span", "effect-xray-glass"], ["~ORB~", "~ORB~", "span", "applet-hydro-orb orb-blue"], ["~WL~", "~WL~", "span", "effect-waveform-line"], ["~PM~", "~PM~", "span", "effect-plasma-gel"], ["~SLS~", "~SLS~", "span", "applet-lock-slider"], ["~VM~", "~VM~", "span", "applet-gadget-clock"], ["~WB~", "~WB~", "span", "effect-water-bubble"], ["~GLO~", "~GLO~", "span", "effect-glow-tracer"], ["~MT~", "~MT~", "span", "applet-metal-trigger"], ["~IC~", "~IC~", "span", "applet-inset-check"], ["~ST~", "~ST~", "span", "effect-shimmer-title"], ["~WD-Y~", "~", "span", "droplet-amber"], ["~WD-R~", "~", "span", "droplet-crimson"], ["~WD-PK~", "~", "span", "droplet-fuchsia"], ["~WD-PR~", "~", "span", "droplet-amethyst"], ["~WD-O~", "~", "span", "droplet-tangerine"], ["~WD-SL~", "~", "span", "droplet-slate"], ["~FUNC~", "~FUNC~", "span", "dev-chip-function"], ["~VAR~", "~VAR~", "span", "dev-chip-variable"], ["~HEX~", "~HEX~", "span", "dev-chip-hex"], ["~STR~", "~STR~", "span", "dev-chip-string"], ["~RS~", "~RS~", "span", "av-chip-radar-sweep"], ["~HD~", "~HD~", "span", "av-chip-heading"], ["~AL~", "~AL~", "span", "av-chip-altimeter"], ["~SG~", "~SG~", "span", "av-chip-signal"], ["~PP-C~", "~", "span", "megachip-plasma plasma-cyan"], ["~PP-O~", "~", "span", "megachip-plasma plasma-orange"], ["~PP-R~", "~", "span", "megachip-plasma plasma-crimson"], ["~PP-L~", "~", "span", "megachip-plasma plasma-lime"], ["~GB-B~", "~", "span", "megachip-glass-bracket bracket-blue"], ["~GB-PR~", "~", "span", "megachip-glass-bracket bracket-amethyst"], ["~GB-PK~", "~", "span", "megachip-glass-bracket bracket-fuchsia"], ["~GB-Y~", "~", "span", "megachip-glass-bracket bracket-amber"], ["~CN-SL~", "~", "span", "megachip-circuit-node circuit-slate"], ["~CN-T~", "~", "span", "megachip-circuit-node circuit-teal"], ["~CN-GL~", "~", "span", "megachip-circuit-node circuit-gold"], ["~CN-R~", "~", "span", "megachip-circuit-node circuit-ruby"], ["~DR~", "~DR~", "span", "jr-chip-date-plate"], ["~MD~", "~MD~", "span", "jr-chip-mood"], ["~VO~", "~VO~", "span", "jr-chip-voice-tag"], ["~WX~", "~WX~", "span", "jr-chip-weather"], ["~WS~", "~WS~", "span", "jr-chip-wax-stamp"], ["~B-B~", "~", "span", "aero-glass-badge-chip badge-frame-sky"], ["~B-G~", "~", "span", "aero-glass-badge-chip badge-frame-emerald"], ["~B-O~", "~", "span", "aero-glass-badge-chip badge-frame-orange"], ["~B-R~", "~", "span", "aero-glass-badge-chip badge-frame-crimson"], ["~B-PR~", "~", "span", "aero-glass-badge-chip badge-frame-amethyst"], ["~B-Y~", "~", "span", "aero-glass-badge-chip badge-frame-gold"], ["~TL~", "~TL~", "span", "effect-tinted-lens"], ["~NO~", "~NO~", "span", "applet-neon-node node-cyan"], ["~SL~", "~SL~", "span", "effect-audio-stream-loop"], ["~BG~", "~BG~", "span", "effect-biogel-capsule"], ["~LS~", "~LS~", "span", "applet-latch-toggle"], ["~TIM~", "~TIM~", "span", "applet-gadget-system-clock"], ["~FT~", "~FT~", "span", "jr-folder-tab"], ["~PT~", "~PT~", "span", "jr-progress-capsule"], ["~MC~", "~MC~", "span", "jr-digital-counter"], ["~RD~", "~RD~", "span", "jr-dot-matrix"], ["~LL~", "~ST~", "span", "jr-latch-lock"], ["~WR~", "~WR~", "span", "effect-neon-ribbon"], ["~DH-B~", "~", "span", "aero-duplex-input-chassis duplex-chassis-sky"], ["~DH-G~", "~", "span", "aero-duplex-input-chassis duplex-chassis-emerald"], ["~DH-O~", "~", "span", "aero-duplex-input-chassis duplex-chassis-orange"], ["~DH-PR~", "~", "span", "aero-duplex-input-chassis duplex-chassis-amethyst"], ["~SH-B~", "~", "span", "gel-chip-swayed swayed-sky"], ["~SH-G~", "~", "span", "gel-chip-swayed swayed-emerald"], ["~SH-O~", "~", "span", "gel-chip-swayed swayed-orange"], ["~SH-PR~", "~", "span", "gel-chip-swayed swayed-amethyst"], ["~PH-B~", "~", "span", "gel-chip-pill-variant pill-sky"], ["~PH-G~", "~", "span", "gel-chip-pill-variant pill-emerald"], ["~PH-O~", "~", "span", "gel-chip-pill-variant pill-orange"], ["~PH-PR~", "~", "span", "gel-chip-pill-variant pill-amethyst"], ["~PC-Y~", "~", "span", "gel-chip-pastel pastel-yellow"], ["~PC-B~", "~", "span", "gel-chip-pastel pastel-blue"], ["~PC-G~", "~", "span", "gel-chip-pastel pastel-green"], ["~PC-PK~", "~", "span", "gel-chip-pastel pastel-pink"], ["~PC-PR~", "~", "span", "gel-chip-pastel pastel-purple"], ["~PC-O~", "~", "span", "gel-chip-pastel pastel-orange"], ["~DR-O~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-tangerine"], ["~DR-Y~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-citrus"], ["~DR-G~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-emerald"], ["~DR-B~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-sapphire"], ["~DR-PR~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-amethyst"], ["~DR-PK~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"], ["~DR-R~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-crimson"], ["~DR-SL~", "~", "span", "gel-chip-droplet-ribbon droplet-ribbon-slate"], ["~H1~", "~H1~", "span", "header-1"], ["~H2~", "~H2~", "span", "header-2"], ["~H3~", "~H3~", "span", "header-3"], ["~H4~", "~H4~", "span", "header-4"], ["~H5~", "~H5~", "span", "header-5"], ["~H6~", "~H6~", "span", "header-6"], ["~BQ~", "~BQ~", "span", "blockquote-list"], ["~BUL~", "~BUL~", "span", "bulleted-list"], ["~MH~", "~MH~", "span", "mega-header"], ["~CPR~", "~CPR~", "span", "mkt-cp-red"], ["~CPO~", "~CPO~", "span", "mkt-cp-orange"], ["~CPA~", "~CPA~", "span", "mkt-cp-amber"], ["~CPY~", "~CPY~", "span", "mkt-cp-yellow"], ["~CPL~", "~CPL~", "span", "mkt-cp-lime"], ["~CPG~", "~CPG~", "span", "mkt-cp-green"], ["~CPE~", "~CPE~", "span", "mkt-cp-emerald"], ["~CPT~", "~CPT~", "span", "mkt-cp-teal"], ["~CPC~", "~CPC~", "span", "mkt-cp-cyan"], ["~CPS~", "~CPS~", "span", "mkt-cp-sky"], ["~CPB~", "~CPB~", "span", "mkt-cp-blue"], ["~CPI~", "~CPI~", "span", "mkt-cp-indigo"], ["~CPV~", "~CPV~", "span", "mkt-cp-violet"], ["~CPF~", "~CPF~", "span", "mkt-cp-fuchsia"], ["~CPP~", "~CPP~", "span", "mkt-cp-pink"], ["~CPQ~", "~CPQ~", "span", "mkt-cp-slate"], ["++R+", "++", "span", "gel-aero-chip gel-aero-red"], ["++O+", "++", "span", "gel-aero-chip gel-aero-orange"], ["++GL+", "++", "span", "gel-aero-chip gel-aero-gold"], ["++Y+", "++", "span", "gel-aero-chip gel-aero-yellow"], ["++L+", "++", "span", "gel-aero-chip gel-aero-lime"], ["++G+", "++", "span", "gel-aero-chip gel-aero-green"], ["++TU+", "++", "span", "gel-aero-chip gel-aero-turquoise"], ["++T+", "++", "span", "gel-aero-chip gel-aero-teal"], ["++C+", "++", "span", "gel-aero-chip gel-aero-cyan"], ["++B+", "++", "span", "gel-aero-chip gel-aero-blue"], ["++PR+", "++", "span", "gel-aero-chip gel-aero-purple"], ["++PK+", "++", "span", "gel-aero-chip gel-aero-pink"], ["++SL+", "++", "span", "gel-aero-chip gel-aero-slate"], ["++W+", "++", "span", "gel-aero-chip gel-aero-white"], ["++FG+", "++", "span", "gel-aero-chip gel-aero-fog"], ["++BK+", "++", "span", "gel-aero-chip gel-aero-black"], ["++R:", "++", "span", "gel-aeroring-chip gel-aero-red"], ["++O:", "++", "span", "gel-aeroring-chip gel-aero-orange"], ["++GL:", "++", "span", "gel-aeroring-chip gel-aero-gold"], ["++Y:", "++", "span", "gel-aeroring-chip gel-aero-yellow"], ["++L:", "++", "span", "gel-aeroring-chip gel-aero-lime"], ["++G:", "++", "span", "gel-aeroring-chip gel-aero-green"], ["++TU:", "++", "span", "gel-aeroring-chip gel-aero-turquoise"], ["++T:", "++", "span", "gel-aeroring-chip gel-aero-teal"], ["++C:", "++", "span", "gel-aeroring-chip gel-aero-cyan"], ["++B:", "++", "span", "gel-aeroring-chip gel-aero-blue"], ["++PR:", "++", "span", "gel-aeroring-chip gel-aero-purple"], ["++PK:", "++", "span", "gel-aeroring-chip gel-aero-pink"], ["++SL:", "++", "span", "gel-aeroring-chip gel-aero-slate"], ["++W:", "++", "span", "gel-aeroring-chip gel-aero-white"], ["++FG:", "++", "span", "gel-aeroring-chip gel-aero-fog"], ["++BK:", "++", "span", "gel-aeroring-chip gel-aero-black"], ["++R!", "++", "span", "gel-aerobubble-chip gel-aero-red"], ["++O!", "++", "span", "gel-aerobubble-chip gel-aero-orange"], ["++GL!", "++", "span", "gel-aerobubble-chip gel-aero-gold"], ["++Y!", "++", "span", "gel-aerobubble-chip gel-aero-yellow"], ["++L!", "++", "span", "gel-aerobubble-chip gel-aero-lime"], ["++G!", "++", "span", "gel-aerobubble-chip gel-aero-green"], ["++TU!", "++", "span", "gel-aerobubble-chip gel-aero-turquoise"], ["++T!", "++", "span", "gel-aerobubble-chip gel-aero-teal"], ["++C!", "++", "span", "gel-aerobubble-chip gel-aero-cyan"], ["++B!", "++", "span", "gel-aerobubble-chip gel-aero-blue"], ["++PR!", "++", "span", "gel-aerobubble-chip gel-aero-purple"], ["++PK!", "++", "span", "gel-aerobubble-chip gel-aero-pink"], ["++SL!", "++", "span", "gel-aerobubble-chip gel-aero-slate"], ["++W!", "++", "span", "gel-aerobubble-chip gel-aero-white"], ["++FG!", "++", "span", "gel-aerobubble-chip gel-aero-fog"], ["++BK!", "++", "span", "gel-aerobubble-chip gel-aero-black"], ["++R~", "++", "span", "gel-aerotoast-chip gel-aero-red"], ["++R%", "++", "span", "gel-aeronotice-chip gel-aero-red"], ["++R?", "++", "span", "gel-aeromark-chip gel-aero-red"], ["++O~", "++", "span", "gel-aerotoast-chip gel-aero-orange"], ["++O%", "++", "span", "gel-aeronotice-chip gel-aero-orange"], ["++O?", "++", "span", "gel-aeromark-chip gel-aero-orange"], ["++GL~", "++", "span", "gel-aerotoast-chip gel-aero-gold"], ["++GL%", "++", "span", "gel-aeronotice-chip gel-aero-gold"], ["++GL?", "++", "span", "gel-aeromark-chip gel-aero-gold"], ["++Y~", "++", "span", "gel-aerotoast-chip gel-aero-yellow"], ["++Y%", "++", "span", "gel-aeronotice-chip gel-aero-yellow"], ["++Y?", "++", "span", "gel-aeromark-chip gel-aero-yellow"], ["++L~", "++", "span", "gel-aerotoast-chip gel-aero-lime"], ["++L%", "++", "span", "gel-aeronotice-chip gel-aero-lime"], ["++L?", "++", "span", "gel-aeromark-chip gel-aero-lime"], ["++G~", "++", "span", "gel-aerotoast-chip gel-aero-green"], ["++G%", "++", "span", "gel-aeronotice-chip gel-aero-green"], ["++G?", "++", "span", "gel-aeromark-chip gel-aero-green"], ["++TU~", "++", "span", "gel-aerotoast-chip gel-aero-turquoise"], ["++TU%", "++", "span", "gel-aeronotice-chip gel-aero-turquoise"], ["++TU?", "++", "span", "gel-aeromark-chip gel-aero-turquoise"], ["++T~", "++", "span", "gel-aerotoast-chip gel-aero-teal"], ["++T%", "++", "span", "gel-aeronotice-chip gel-aero-teal"], ["++T?", "++", "span", "gel-aeromark-chip gel-aero-teal"], ["++C~", "++", "span", "gel-aerotoast-chip gel-aero-cyan"], ["++C%", "++", "span", "gel-aeronotice-chip gel-aero-cyan"], ["++C?", "++", "span", "gel-aeromark-chip gel-aero-cyan"], ["++B~", "++", "span", "gel-aerotoast-chip gel-aero-blue"], ["++B%", "++", "span", "gel-aeronotice-chip gel-aero-blue"], ["++B?", "++", "span", "gel-aeromark-chip gel-aero-blue"], ["++PR~", "++", "span", "gel-aerotoast-chip gel-aero-purple"], ["++PR%", "++", "span", "gel-aeronotice-chip gel-aero-purple"], ["++PR?", "++", "span", "gel-aeromark-chip gel-aero-purple"], ["++PK~", "++", "span", "gel-aerotoast-chip gel-aero-pink"], ["++PK%", "++", "span", "gel-aeronotice-chip gel-aero-pink"], ["++PK?", "++", "span", "gel-aeromark-chip gel-aero-pink"], ["++SL~", "++", "span", "gel-aerotoast-chip gel-aero-slate"], ["++SL%", "++", "span", "gel-aeronotice-chip gel-aero-slate"], ["++SL?", "++", "span", "gel-aeromark-chip gel-aero-slate"], ["++W~", "++", "span", "gel-aerotoast-chip gel-aero-white"], ["++W%", "++", "span", "gel-aeronotice-chip gel-aero-white"], ["++W?", "++", "span", "gel-aeromark-chip gel-aero-white"], ["++FG~", "++", "span", "gel-aerotoast-chip gel-aero-fog"], ["++FG%", "++", "span", "gel-aeronotice-chip gel-aero-fog"], ["++FG?", "++", "span", "gel-aeromark-chip gel-aero-fog"], ["++BK~", "++", "span", "gel-aerotoast-chip gel-aero-black"], ["++BK%", "++", "span", "gel-aeronotice-chip gel-aero-black"], ["++BK?", "++", "span", "gel-aeromark-chip gel-aero-black"], ["++R$", "++", "span", "gel-amcheck-chip gel-aero-red"], ["++O$", "++", "span", "gel-amcheck-chip gel-aero-orange"], ["++GL$", "++", "span", "gel-amcheck-chip gel-aero-gold"], ["++Y$", "++", "span", "gel-amcheck-chip gel-aero-yellow"], ["++L$", "++", "span", "gel-amcheck-chip gel-aero-lime"], ["++G$", "++", "span", "gel-amcheck-chip gel-aero-green"], ["++TU$", "++", "span", "gel-amcheck-chip gel-aero-turquoise"], ["++T$", "++", "span", "gel-amcheck-chip gel-aero-teal"], ["++C$", "++", "span", "gel-amcheck-chip gel-aero-cyan"], ["++B$", "++", "span", "gel-amcheck-chip gel-aero-blue"], ["++PR$", "++", "span", "gel-amcheck-chip gel-aero-purple"], ["++PK$", "++", "span", "gel-amcheck-chip gel-aero-pink"], ["++W$", "++", "span", "gel-amcheck-chip gel-aero-white"], ["++FG$", "++", "span", "gel-amcheck-chip gel-aero-fog"], ["++SL$", "++", "span", "gel-amcheck-chip gel-aero-slate"], ["++BK$", "++", "span", "gel-amcheck-chip gel-aero-black"], ["++R'", "++", "span", "gel-ampin-chip gel-aero-red"], ["++O'", "++", "span", "gel-ampin-chip gel-aero-orange"], ["++GL'", "++", "span", "gel-ampin-chip gel-aero-gold"], ["++Y'", "++", "span", "gel-ampin-chip gel-aero-yellow"], ["++L'", "++", "span", "gel-ampin-chip gel-aero-lime"], ["++G'", "++", "span", "gel-ampin-chip gel-aero-green"], ["++TU'", "++", "span", "gel-ampin-chip gel-aero-turquoise"], ["++T'", "++", "span", "gel-ampin-chip gel-aero-teal"], ["++C'", "++", "span", "gel-ampin-chip gel-aero-cyan"], ["++B'", "++", "span", "gel-ampin-chip gel-aero-blue"], ["++PR'", "++", "span", "gel-ampin-chip gel-aero-purple"], ["++PK'", "++", "span", "gel-ampin-chip gel-aero-pink"], ["++W'", "++", "span", "gel-ampin-chip gel-aero-white"], ["++FG'", "++", "span", "gel-ampin-chip gel-aero-fog"], ["++SL'", "++", "span", "gel-ampin-chip gel-aero-slate"], ["++BK'", "++", "span", "gel-ampin-chip gel-aero-black"], ["++R|", "++", "span", "gel-amruler-chip gel-aero-red"], ["++O|", "++", "span", "gel-amruler-chip gel-aero-orange"], ["++GL|", "++", "span", "gel-amruler-chip gel-aero-gold"], ["++Y|", "++", "span", "gel-amruler-chip gel-aero-yellow"], ["++L|", "++", "span", "gel-amruler-chip gel-aero-lime"], ["++G|", "++", "span", "gel-amruler-chip gel-aero-green"], ["++TU|", "++", "span", "gel-amruler-chip gel-aero-turquoise"], ["++T|", "++", "span", "gel-amruler-chip gel-aero-teal"], ["++C|", "++", "span", "gel-amruler-chip gel-aero-cyan"], ["++B|", "++", "span", "gel-amruler-chip gel-aero-blue"], ["++PR|", "++", "span", "gel-amruler-chip gel-aero-purple"], ["++PK|", "++", "span", "gel-amruler-chip gel-aero-pink"], ["++W|", "++", "span", "gel-amruler-chip gel-aero-white"], ["++FG|", "++", "span", "gel-amruler-chip gel-aero-fog"], ["++SL|", "++", "span", "gel-amruler-chip gel-aero-slate"], ["++BK|", "++", "span", "gel-amruler-chip gel-aero-black"], ["++R<", "++", "span", "gel-amtag-chip gel-aero-red"], ["++O<", "++", "span", "gel-amtag-chip gel-aero-orange"], ["++GL<", "++", "span", "gel-amtag-chip gel-aero-gold"], ["++Y<", "++", "span", "gel-amtag-chip gel-aero-yellow"], ["++L<", "++", "span", "gel-amtag-chip gel-aero-lime"], ["++G<", "++", "span", "gel-amtag-chip gel-aero-green"], ["++TU<", "++", "span", "gel-amtag-chip gel-aero-turquoise"], ["++T<", "++", "span", "gel-amtag-chip gel-aero-teal"], ["++C<", "++", "span", "gel-amtag-chip gel-aero-cyan"], ["++B<", "++", "span", "gel-amtag-chip gel-aero-blue"], ["++PR<", "++", "span", "gel-amtag-chip gel-aero-purple"], ["++PK<", "++", "span", "gel-amtag-chip gel-aero-pink"], ["++W<", "++", "span", "gel-amtag-chip gel-aero-white"], ["++FG<", "++", "span", "gel-amtag-chip gel-aero-fog"], ["++SL<", "++", "span", "gel-amtag-chip gel-aero-slate"], ["++BK<", "++", "span", "gel-amtag-chip gel-aero-black"], ["++R>", "++", "span", "gel-amarrow-chip gel-aero-red"], ["++O>", "++", "span", "gel-amarrow-chip gel-aero-orange"], ["++GL>", "++", "span", "gel-amarrow-chip gel-aero-gold"], ["++Y>", "++", "span", "gel-amarrow-chip gel-aero-yellow"], ["++L>", "++", "span", "gel-amarrow-chip gel-aero-lime"], ["++G>", "++", "span", "gel-amarrow-chip gel-aero-green"], ["++TU>", "++", "span", "gel-amarrow-chip gel-aero-turquoise"], ["++T>", "++", "span", "gel-amarrow-chip gel-aero-teal"], ["++C>", "++", "span", "gel-amarrow-chip gel-aero-cyan"], ["++B>", "++", "span", "gel-amarrow-chip gel-aero-blue"], ["++PR>", "++", "span", "gel-amarrow-chip gel-aero-purple"], ["++PK>", "++", "span", "gel-amarrow-chip gel-aero-pink"], ["++W>", "++", "span", "gel-amarrow-chip gel-aero-white"], ["++FG>", "++", "span", "gel-amarrow-chip gel-aero-fog"], ["++SL>", "++", "span", "gel-amarrow-chip gel-aero-slate"], ["++BK>", "++", "span", "gel-amarrow-chip gel-aero-black"], ["++R(", "++", "span", "gel-ambook-chip gel-aero-red"], ["++O(", "++", "span", "gel-ambook-chip gel-aero-orange"], ["++GL(", "++", "span", "gel-ambook-chip gel-aero-gold"], ["++Y(", "++", "span", "gel-ambook-chip gel-aero-yellow"], ["++L(", "++", "span", "gel-ambook-chip gel-aero-lime"], ["++G(", "++", "span", "gel-ambook-chip gel-aero-green"], ["++TU(", "++", "span", "gel-ambook-chip gel-aero-turquoise"], ["++T(", "++", "span", "gel-ambook-chip gel-aero-teal"], ["++C(", "++", "span", "gel-ambook-chip gel-aero-cyan"], ["++B(", "++", "span", "gel-ambook-chip gel-aero-blue"], ["++PR(", "++", "span", "gel-ambook-chip gel-aero-purple"], ["++PK(", "++", "span", "gel-ambook-chip gel-aero-pink"], ["++W(", "++", "span", "gel-ambook-chip gel-aero-white"], ["++FG(", "++", "span", "gel-ambook-chip gel-aero-fog"], ["++SL(", "++", "span", "gel-ambook-chip gel-aero-slate"], ["++BK(", "++", "span", "gel-ambook-chip gel-aero-black"], ["++R)", "++", "span", "gel-amdog-chip gel-aero-red"], ["++O)", "++", "span", "gel-amdog-chip gel-aero-orange"], ["++GL)", "++", "span", "gel-amdog-chip gel-aero-gold"], ["++Y)", "++", "span", "gel-amdog-chip gel-aero-yellow"], ["++L)", "++", "span", "gel-amdog-chip gel-aero-lime"], ["++G)", "++", "span", "gel-amdog-chip gel-aero-green"], ["++TU)", "++", "span", "gel-amdog-chip gel-aero-turquoise"], ["++T)", "++", "span", "gel-amdog-chip gel-aero-teal"], ["++C)", "++", "span", "gel-amdog-chip gel-aero-cyan"], ["++B)", "++", "span", "gel-amdog-chip gel-aero-blue"], ["++PR)", "++", "span", "gel-amdog-chip gel-aero-purple"], ["++PK)", "++", "span", "gel-amdog-chip gel-aero-pink"], ["++W)", "++", "span", "gel-amdog-chip gel-aero-white"], ["++FG)", "++", "span", "gel-amdog-chip gel-aero-fog"], ["++SL)", "++", "span", "gel-amdog-chip gel-aero-slate"], ["++BK)", "++", "span", "gel-amdog-chip gel-aero-black"], ["++R[", "++", "span", "gel-ambrack-chip gel-aero-red"], ["++O[", "++", "span", "gel-ambrack-chip gel-aero-orange"], ["++GL[", "++", "span", "gel-ambrack-chip gel-aero-gold"], ["++Y[", "++", "span", "gel-ambrack-chip gel-aero-yellow"], ["++L[", "++", "span", "gel-ambrack-chip gel-aero-lime"], ["++G[", "++", "span", "gel-ambrack-chip gel-aero-green"], ["++TU[", "++", "span", "gel-ambrack-chip gel-aero-turquoise"], ["++T[", "++", "span", "gel-ambrack-chip gel-aero-teal"], ["++C[", "++", "span", "gel-ambrack-chip gel-aero-cyan"], ["++B[", "++", "span", "gel-ambrack-chip gel-aero-blue"], ["++PR[", "++", "span", "gel-ambrack-chip gel-aero-purple"], ["++PK[", "++", "span", "gel-ambrack-chip gel-aero-pink"], ["++W[", "++", "span", "gel-ambrack-chip gel-aero-white"], ["++FG[", "++", "span", "gel-ambrack-chip gel-aero-fog"], ["++SL[", "++", "span", "gel-ambrack-chip gel-aero-slate"], ["++BK[", "++", "span", "gel-ambrack-chip gel-aero-black"], ["++R]", "++", "span", "gel-amcrop-chip gel-aero-red"], ["++O]", "++", "span", "gel-amcrop-chip gel-aero-orange"], ["++GL]", "++", "span", "gel-amcrop-chip gel-aero-gold"], ["++Y]", "++", "span", "gel-amcrop-chip gel-aero-yellow"], ["++L]", "++", "span", "gel-amcrop-chip gel-aero-lime"], ["++G]", "++", "span", "gel-amcrop-chip gel-aero-green"], ["++TU]", "++", "span", "gel-amcrop-chip gel-aero-turquoise"], ["++T]", "++", "span", "gel-amcrop-chip gel-aero-teal"], ["++C]", "++", "span", "gel-amcrop-chip gel-aero-cyan"], ["++B]", "++", "span", "gel-amcrop-chip gel-aero-blue"], ["++PR]", "++", "span", "gel-amcrop-chip gel-aero-purple"], ["++PK]", "++", "span", "gel-amcrop-chip gel-aero-pink"], ["++W]", "++", "span", "gel-amcrop-chip gel-aero-white"], ["++FG]", "++", "span", "gel-amcrop-chip gel-aero-fog"], ["++SL]", "++", "span", "gel-amcrop-chip gel-aero-slate"], ["++BK]", "++", "span", "gel-amcrop-chip gel-aero-black"], ["++R{", "++", "span", "gel-amstamp-chip gel-aero-red"], ["++O{", "++", "span", "gel-amstamp-chip gel-aero-orange"], ["++GL{", "++", "span", "gel-amstamp-chip gel-aero-gold"], ["++Y{", "++", "span", "gel-amstamp-chip gel-aero-yellow"], ["++L{", "++", "span", "gel-amstamp-chip gel-aero-lime"], ["++G{", "++", "span", "gel-amstamp-chip gel-aero-green"], ["++TU{", "++", "span", "gel-amstamp-chip gel-aero-turquoise"], ["++T{", "++", "span", "gel-amstamp-chip gel-aero-teal"], ["++C{", "++", "span", "gel-amstamp-chip gel-aero-cyan"], ["++B{", "++", "span", "gel-amstamp-chip gel-aero-blue"], ["++PR{", "++", "span", "gel-amstamp-chip gel-aero-purple"], ["++PK{", "++", "span", "gel-amstamp-chip gel-aero-pink"], ["++W{", "++", "span", "gel-amstamp-chip gel-aero-white"], ["++FG{", "++", "span", "gel-amstamp-chip gel-aero-fog"], ["++SL{", "++", "span", "gel-amstamp-chip gel-aero-slate"], ["++BK{", "++", "span", "gel-amstamp-chip gel-aero-black"], ["++R}", "++", "span", "gel-amsquig-chip gel-aero-red"], ["++O}", "++", "span", "gel-amsquig-chip gel-aero-orange"], ["++GL}", "++", "span", "gel-amsquig-chip gel-aero-gold"], ["++Y}", "++", "span", "gel-amsquig-chip gel-aero-yellow"], ["++L}", "++", "span", "gel-amsquig-chip gel-aero-lime"], ["++G}", "++", "span", "gel-amsquig-chip gel-aero-green"], ["++TU}", "++", "span", "gel-amsquig-chip gel-aero-turquoise"], ["++T}", "++", "span", "gel-amsquig-chip gel-aero-teal"], ["++C}", "++", "span", "gel-amsquig-chip gel-aero-cyan"], ["++B}", "++", "span", "gel-amsquig-chip gel-aero-blue"], ["++PR}", "++", "span", "gel-amsquig-chip gel-aero-purple"], ["++PK}", "++", "span", "gel-amsquig-chip gel-aero-pink"], ["++W}", "++", "span", "gel-amsquig-chip gel-aero-white"], ["++FG}", "++", "span", "gel-amsquig-chip gel-aero-fog"], ["++SL}", "++", "span", "gel-amsquig-chip gel-aero-slate"], ["++BK}", "++", "span", "gel-amsquig-chip gel-aero-black"], ["++R\"", "++", "span", "gel-amquote-chip gel-aero-red"], ["++O\"", "++", "span", "gel-amquote-chip gel-aero-orange"], ["++GL\"", "++", "span", "gel-amquote-chip gel-aero-gold"], ["++Y\"", "++", "span", "gel-amquote-chip gel-aero-yellow"], ["++L\"", "++", "span", "gel-amquote-chip gel-aero-lime"], ["++G\"", "++", "span", "gel-amquote-chip gel-aero-green"], ["++TU\"", "++", "span", "gel-amquote-chip gel-aero-turquoise"], ["++T\"", "++", "span", "gel-amquote-chip gel-aero-teal"], ["++C\"", "++", "span", "gel-amquote-chip gel-aero-cyan"], ["++B\"", "++", "span", "gel-amquote-chip gel-aero-blue"], ["++PR\"", "++", "span", "gel-amquote-chip gel-aero-purple"], ["++PK\"", "++", "span", "gel-amquote-chip gel-aero-pink"], ["++W\"", "++", "span", "gel-amquote-chip gel-aero-white"], ["++FG\"", "++", "span", "gel-amquote-chip gel-aero-fog"], ["++SL\"", "++", "span", "gel-amquote-chip gel-aero-slate"], ["++BK\"", "++", "span", "gel-amquote-chip gel-aero-black"], ["++R1", "++", "span", "gel-amstar-chip gel-aero-red"], ["++O1", "++", "span", "gel-amstar-chip gel-aero-orange"], ["++GL1", "++", "span", "gel-amstar-chip gel-aero-gold"], ["++Y1", "++", "span", "gel-amstar-chip gel-aero-yellow"], ["++L1", "++", "span", "gel-amstar-chip gel-aero-lime"], ["++G1", "++", "span", "gel-amstar-chip gel-aero-green"], ["++TU1", "++", "span", "gel-amstar-chip gel-aero-turquoise"], ["++T1", "++", "span", "gel-amstar-chip gel-aero-teal"], ["++C1", "++", "span", "gel-amstar-chip gel-aero-cyan"], ["++B1", "++", "span", "gel-amstar-chip gel-aero-blue"], ["++PR1", "++", "span", "gel-amstar-chip gel-aero-purple"], ["++PK1", "++", "span", "gel-amstar-chip gel-aero-pink"], ["++W1", "++", "span", "gel-amstar-chip gel-aero-white"], ["++FG1", "++", "span", "gel-amstar-chip gel-aero-fog"], ["++SL1", "++", "span", "gel-amstar-chip gel-aero-slate"], ["++BK1", "++", "span", "gel-amstar-chip gel-aero-black"], ["++R2", "++", "span", "gel-amcircle-chip gel-aero-red"], ["++O2", "++", "span", "gel-amcircle-chip gel-aero-orange"], ["++GL2", "++", "span", "gel-amcircle-chip gel-aero-gold"], ["++Y2", "++", "span", "gel-amcircle-chip gel-aero-yellow"], ["++L2", "++", "span", "gel-amcircle-chip gel-aero-lime"], ["++G2", "++", "span", "gel-amcircle-chip gel-aero-green"], ["++TU2", "++", "span", "gel-amcircle-chip gel-aero-turquoise"], ["++T2", "++", "span", "gel-amcircle-chip gel-aero-teal"], ["++C2", "++", "span", "gel-amcircle-chip gel-aero-cyan"], ["++B2", "++", "span", "gel-amcircle-chip gel-aero-blue"], ["++PR2", "++", "span", "gel-amcircle-chip gel-aero-purple"], ["++PK2", "++", "span", "gel-amcircle-chip gel-aero-pink"], ["++W2", "++", "span", "gel-amcircle-chip gel-aero-white"], ["++FG2", "++", "span", "gel-amcircle-chip gel-aero-fog"], ["++SL2", "++", "span", "gel-amcircle-chip gel-aero-slate"], ["++BK2", "++", "span", "gel-amcircle-chip gel-aero-black"], ["++R3", "++", "span", "gel-ampunch-chip gel-aero-red"], ["++O3", "++", "span", "gel-ampunch-chip gel-aero-orange"], ["++GL3", "++", "span", "gel-ampunch-chip gel-aero-gold"], ["++Y3", "++", "span", "gel-ampunch-chip gel-aero-yellow"], ["++L3", "++", "span", "gel-ampunch-chip gel-aero-lime"], ["++G3", "++", "span", "gel-ampunch-chip gel-aero-green"], ["++TU3", "++", "span", "gel-ampunch-chip gel-aero-turquoise"], ["++T3", "++", "span", "gel-ampunch-chip gel-aero-teal"], ["++C3", "++", "span", "gel-ampunch-chip gel-aero-cyan"], ["++B3", "++", "span", "gel-ampunch-chip gel-aero-blue"], ["++PR3", "++", "span", "gel-ampunch-chip gel-aero-purple"], ["++PK3", "++", "span", "gel-ampunch-chip gel-aero-pink"], ["++W3", "++", "span", "gel-ampunch-chip gel-aero-white"], ["++FG3", "++", "span", "gel-ampunch-chip gel-aero-fog"], ["++SL3", "++", "span", "gel-ampunch-chip gel-aero-slate"], ["++BK3", "++", "span", "gel-ampunch-chip gel-aero-black"], ["++R4", "++", "span", "gel-hlband-chip gel-aero-red"], ["++O4", "++", "span", "gel-hlband-chip gel-aero-orange"], ["++GL4", "++", "span", "gel-hlband-chip gel-aero-gold"], ["++Y4", "++", "span", "gel-hlband-chip gel-aero-yellow"], ["++L4", "++", "span", "gel-hlband-chip gel-aero-lime"], ["++G4", "++", "span", "gel-hlband-chip gel-aero-green"], ["++TU4", "++", "span", "gel-hlband-chip gel-aero-turquoise"], ["++T4", "++", "span", "gel-hlband-chip gel-aero-teal"], ["++C4", "++", "span", "gel-hlband-chip gel-aero-cyan"], ["++B4", "++", "span", "gel-hlband-chip gel-aero-blue"], ["++PR4", "++", "span", "gel-hlband-chip gel-aero-purple"], ["++PK4", "++", "span", "gel-hlband-chip gel-aero-pink"], ["++W4", "++", "span", "gel-hlband-chip gel-aero-white"], ["++FG4", "++", "span", "gel-hlband-chip gel-aero-fog"], ["++SL4", "++", "span", "gel-hlband-chip gel-aero-slate"], ["++BK4", "++", "span", "gel-hlband-chip gel-aero-black"], ["++R5", "++", "span", "gel-hlrule-chip gel-aero-red"], ["++O5", "++", "span", "gel-hlrule-chip gel-aero-orange"], ["++GL5", "++", "span", "gel-hlrule-chip gel-aero-gold"], ["++Y5", "++", "span", "gel-hlrule-chip gel-aero-yellow"], ["++L5", "++", "span", "gel-hlrule-chip gel-aero-lime"], ["++G5", "++", "span", "gel-hlrule-chip gel-aero-green"], ["++TU5", "++", "span", "gel-hlrule-chip gel-aero-turquoise"], ["++T5", "++", "span", "gel-hlrule-chip gel-aero-teal"], ["++C5", "++", "span", "gel-hlrule-chip gel-aero-cyan"], ["++B5", "++", "span", "gel-hlrule-chip gel-aero-blue"], ["++PR5", "++", "span", "gel-hlrule-chip gel-aero-purple"], ["++PK5", "++", "span", "gel-hlrule-chip gel-aero-pink"], ["++W5", "++", "span", "gel-hlrule-chip gel-aero-white"], ["++FG5", "++", "span", "gel-hlrule-chip gel-aero-fog"], ["++SL5", "++", "span", "gel-hlrule-chip gel-aero-slate"], ["++BK5", "++", "span", "gel-hlrule-chip gel-aero-black"], ["++R6", "++", "span", "gel-hlbrush-chip gel-aero-red"], ["++O6", "++", "span", "gel-hlbrush-chip gel-aero-orange"], ["++GL6", "++", "span", "gel-hlbrush-chip gel-aero-gold"], ["++Y6", "++", "span", "gel-hlbrush-chip gel-aero-yellow"], ["++L6", "++", "span", "gel-hlbrush-chip gel-aero-lime"], ["++G6", "++", "span", "gel-hlbrush-chip gel-aero-green"], ["++TU6", "++", "span", "gel-hlbrush-chip gel-aero-turquoise"], ["++T6", "++", "span", "gel-hlbrush-chip gel-aero-teal"], ["++C6", "++", "span", "gel-hlbrush-chip gel-aero-cyan"], ["++B6", "++", "span", "gel-hlbrush-chip gel-aero-blue"], ["++PR6", "++", "span", "gel-hlbrush-chip gel-aero-purple"], ["++PK6", "++", "span", "gel-hlbrush-chip gel-aero-pink"], ["++W6", "++", "span", "gel-hlbrush-chip gel-aero-white"], ["++FG6", "++", "span", "gel-hlbrush-chip gel-aero-fog"], ["++SL6", "++", "span", "gel-hlbrush-chip gel-aero-slate"], ["++BK6", "++", "span", "gel-hlbrush-chip gel-aero-black"], ["++R7", "++", "span", "gel-hlneon-chip gel-aero-red"], ["++O7", "++", "span", "gel-hlneon-chip gel-aero-orange"], ["++GL7", "++", "span", "gel-hlneon-chip gel-aero-gold"], ["++Y7", "++", "span", "gel-hlneon-chip gel-aero-yellow"], ["++L7", "++", "span", "gel-hlneon-chip gel-aero-lime"], ["++G7", "++", "span", "gel-hlneon-chip gel-aero-green"], ["++TU7", "++", "span", "gel-hlneon-chip gel-aero-turquoise"], ["++T7", "++", "span", "gel-hlneon-chip gel-aero-teal"], ["++C7", "++", "span", "gel-hlneon-chip gel-aero-cyan"], ["++B7", "++", "span", "gel-hlneon-chip gel-aero-blue"], ["++PR7", "++", "span", "gel-hlneon-chip gel-aero-purple"], ["++PK7", "++", "span", "gel-hlneon-chip gel-aero-pink"], ["++W7", "++", "span", "gel-hlneon-chip gel-aero-white"], ["++FG7", "++", "span", "gel-hlneon-chip gel-aero-fog"], ["++SL7", "++", "span", "gel-hlneon-chip gel-aero-slate"], ["++BK7", "++", "span", "gel-hlneon-chip gel-aero-black"], ["++R8", "++", "span", "gel-hlpencil-chip gel-aero-red"], ["++O8", "++", "span", "gel-hlpencil-chip gel-aero-orange"], ["++GL8", "++", "span", "gel-hlpencil-chip gel-aero-gold"], ["++Y8", "++", "span", "gel-hlpencil-chip gel-aero-yellow"], ["++L8", "++", "span", "gel-hlpencil-chip gel-aero-lime"], ["++G8", "++", "span", "gel-hlpencil-chip gel-aero-green"], ["++TU8", "++", "span", "gel-hlpencil-chip gel-aero-turquoise"], ["++T8", "++", "span", "gel-hlpencil-chip gel-aero-teal"], ["++C8", "++", "span", "gel-hlpencil-chip gel-aero-cyan"], ["++B8", "++", "span", "gel-hlpencil-chip gel-aero-blue"], ["++PR8", "++", "span", "gel-hlpencil-chip gel-aero-purple"], ["++PK8", "++", "span", "gel-hlpencil-chip gel-aero-pink"], ["++W8", "++", "span", "gel-hlpencil-chip gel-aero-white"], ["++FG8", "++", "span", "gel-hlpencil-chip gel-aero-fog"], ["++SL8", "++", "span", "gel-hlpencil-chip gel-aero-slate"], ["++BK8", "++", "span", "gel-hlpencil-chip gel-aero-black"], ["++R9", "++", "span", "gel-hltorn-chip gel-aero-red"], ["++O9", "++", "span", "gel-hltorn-chip gel-aero-orange"], ["++GL9", "++", "span", "gel-hltorn-chip gel-aero-gold"], ["++Y9", "++", "span", "gel-hltorn-chip gel-aero-yellow"], ["++L9", "++", "span", "gel-hltorn-chip gel-aero-lime"], ["++G9", "++", "span", "gel-hltorn-chip gel-aero-green"], ["++TU9", "++", "span", "gel-hltorn-chip gel-aero-turquoise"], ["++T9", "++", "span", "gel-hltorn-chip gel-aero-teal"], ["++C9", "++", "span", "gel-hltorn-chip gel-aero-cyan"], ["++B9", "++", "span", "gel-hltorn-chip gel-aero-blue"], ["++PR9", "++", "span", "gel-hltorn-chip gel-aero-purple"], ["++PK9", "++", "span", "gel-hltorn-chip gel-aero-pink"], ["++W9", "++", "span", "gel-hltorn-chip gel-aero-white"], ["++FG9", "++", "span", "gel-hltorn-chip gel-aero-fog"], ["++SL9", "++", "span", "gel-hltorn-chip gel-aero-slate"], ["++BK9", "++", "span", "gel-hltorn-chip gel-aero-black"], ["++R0", "++", "span", "gel-hlspot-chip gel-aero-red"], ["++O0", "++", "span", "gel-hlspot-chip gel-aero-orange"], ["++GL0", "++", "span", "gel-hlspot-chip gel-aero-gold"], ["++Y0", "++", "span", "gel-hlspot-chip gel-aero-yellow"], ["++L0", "++", "span", "gel-hlspot-chip gel-aero-lime"], ["++G0", "++", "span", "gel-hlspot-chip gel-aero-green"], ["++TU0", "++", "span", "gel-hlspot-chip gel-aero-turquoise"], ["++T0", "++", "span", "gel-hlspot-chip gel-aero-teal"], ["++C0", "++", "span", "gel-hlspot-chip gel-aero-cyan"], ["++B0", "++", "span", "gel-hlspot-chip gel-aero-blue"], ["++PR0", "++", "span", "gel-hlspot-chip gel-aero-purple"], ["++PK0", "++", "span", "gel-hlspot-chip gel-aero-pink"], ["++W0", "++", "span", "gel-hlspot-chip gel-aero-white"], ["++FG0", "++", "span", "gel-hlspot-chip gel-aero-fog"], ["++SL0", "++", "span", "gel-hlspot-chip gel-aero-slate"], ["++BK0", "++", "span", "gel-hlspot-chip gel-aero-black"], ["++R==", "++", "span", "gel-hlsel-chip gel-aero-red"], ["++O==", "++", "span", "gel-hlsel-chip gel-aero-orange"], ["++GL==", "++", "span", "gel-hlsel-chip gel-aero-gold"], ["++Y==", "++", "span", "gel-hlsel-chip gel-aero-yellow"], ["++L==", "++", "span", "gel-hlsel-chip gel-aero-lime"], ["++G==", "++", "span", "gel-hlsel-chip gel-aero-green"], ["++TU==", "++", "span", "gel-hlsel-chip gel-aero-turquoise"], ["++T==", "++", "span", "gel-hlsel-chip gel-aero-teal"], ["++C==", "++", "span", "gel-hlsel-chip gel-aero-cyan"], ["++B==", "++", "span", "gel-hlsel-chip gel-aero-blue"], ["++PR==", "++", "span", "gel-hlsel-chip gel-aero-purple"], ["++PK==", "++", "span", "gel-hlsel-chip gel-aero-pink"], ["++W==", "++", "span", "gel-hlsel-chip gel-aero-white"], ["++FG==", "++", "span", "gel-hlsel-chip gel-aero-fog"], ["++SL==", "++", "span", "gel-hlsel-chip gel-aero-slate"], ["++BK==", "++", "span", "gel-hlsel-chip gel-aero-black"], ["++R~~", "++", "span", "gel-hlstrike-chip gel-aero-red"], ["++O~~", "++", "span", "gel-hlstrike-chip gel-aero-orange"], ["++GL~~", "++", "span", "gel-hlstrike-chip gel-aero-gold"], ["++Y~~", "++", "span", "gel-hlstrike-chip gel-aero-yellow"], ["++L~~", "++", "span", "gel-hlstrike-chip gel-aero-lime"], ["++G~~", "++", "span", "gel-hlstrike-chip gel-aero-green"], ["++TU~~", "++", "span", "gel-hlstrike-chip gel-aero-turquoise"], ["++T~~", "++", "span", "gel-hlstrike-chip gel-aero-teal"], ["++C~~", "++", "span", "gel-hlstrike-chip gel-aero-cyan"], ["++B~~", "++", "span", "gel-hlstrike-chip gel-aero-blue"], ["++PR~~", "++", "span", "gel-hlstrike-chip gel-aero-purple"], ["++PK~~", "++", "span", "gel-hlstrike-chip gel-aero-pink"], ["++W~~", "++", "span", "gel-hlstrike-chip gel-aero-white"], ["++FG~~", "++", "span", "gel-hlstrike-chip gel-aero-fog"], ["++SL~~", "++", "span", "gel-hlstrike-chip gel-aero-slate"], ["++BK~~", "++", "span", "gel-hlstrike-chip gel-aero-black"], ["++R^^", "++", "span", "gel-hldots-chip gel-aero-red"], ["++O^^", "++", "span", "gel-hldots-chip gel-aero-orange"], ["++GL^^", "++", "span", "gel-hldots-chip gel-aero-gold"], ["++Y^^", "++", "span", "gel-hldots-chip gel-aero-yellow"], ["++L^^", "++", "span", "gel-hldots-chip gel-aero-lime"], ["++G^^", "++", "span", "gel-hldots-chip gel-aero-green"], ["++TU^^", "++", "span", "gel-hldots-chip gel-aero-turquoise"], ["++T^^", "++", "span", "gel-hldots-chip gel-aero-teal"], ["++C^^", "++", "span", "gel-hldots-chip gel-aero-cyan"], ["++B^^", "++", "span", "gel-hldots-chip gel-aero-blue"], ["++PR^^", "++", "span", "gel-hldots-chip gel-aero-purple"], ["++PK^^", "++", "span", "gel-hldots-chip gel-aero-pink"], ["++W^^", "++", "span", "gel-hldots-chip gel-aero-white"], ["++FG^^", "++", "span", "gel-hldots-chip gel-aero-fog"], ["++SL^^", "++", "span", "gel-hldots-chip gel-aero-slate"], ["++BK^^", "++", "span", "gel-hldots-chip gel-aero-black"], ["++R!!", "++", "span", "gel-hlfade-chip gel-aero-red"], ["++O!!", "++", "span", "gel-hlfade-chip gel-aero-orange"], ["++GL!!", "++", "span", "gel-hlfade-chip gel-aero-gold"], ["++Y!!", "++", "span", "gel-hlfade-chip gel-aero-yellow"], ["++L!!", "++", "span", "gel-hlfade-chip gel-aero-lime"], ["++G!!", "++", "span", "gel-hlfade-chip gel-aero-green"], ["++TU!!", "++", "span", "gel-hlfade-chip gel-aero-turquoise"], ["++T!!", "++", "span", "gel-hlfade-chip gel-aero-teal"], ["++C!!", "++", "span", "gel-hlfade-chip gel-aero-cyan"], ["++B!!", "++", "span", "gel-hlfade-chip gel-aero-blue"], ["++PR!!", "++", "span", "gel-hlfade-chip gel-aero-purple"], ["++PK!!", "++", "span", "gel-hlfade-chip gel-aero-pink"], ["++W!!", "++", "span", "gel-hlfade-chip gel-aero-white"], ["++FG!!", "++", "span", "gel-hlfade-chip gel-aero-fog"], ["++SL!!", "++", "span", "gel-hlfade-chip gel-aero-slate"], ["++BK!!", "++", "span", "gel-hlfade-chip gel-aero-black"], ["++R%%", "++", "span", "gel-hlchalk-chip gel-aero-red"], ["++O%%", "++", "span", "gel-hlchalk-chip gel-aero-orange"], ["++GL%%", "++", "span", "gel-hlchalk-chip gel-aero-gold"], ["++Y%%", "++", "span", "gel-hlchalk-chip gel-aero-yellow"], ["++L%%", "++", "span", "gel-hlchalk-chip gel-aero-lime"], ["++G%%", "++", "span", "gel-hlchalk-chip gel-aero-green"], ["++TU%%", "++", "span", "gel-hlchalk-chip gel-aero-turquoise"], ["++T%%", "++", "span", "gel-hlchalk-chip gel-aero-teal"], ["++C%%", "++", "span", "gel-hlchalk-chip gel-aero-cyan"], ["++B%%", "++", "span", "gel-hlchalk-chip gel-aero-blue"], ["++PR%%", "++", "span", "gel-hlchalk-chip gel-aero-purple"], ["++PK%%", "++", "span", "gel-hlchalk-chip gel-aero-pink"], ["++W%%", "++", "span", "gel-hlchalk-chip gel-aero-white"], ["++FG%%", "++", "span", "gel-hlchalk-chip gel-aero-fog"], ["++SL%%", "++", "span", "gel-hlchalk-chip gel-aero-slate"], ["++BK%%", "++", "span", "gel-hlchalk-chip gel-aero-black"], ["++R??", "++", "span", "gel-hxscrib-chip gel-aero-red"], ["++O??", "++", "span", "gel-hxscrib-chip gel-aero-orange"], ["++GL??", "++", "span", "gel-hxscrib-chip gel-aero-gold"], ["++Y??", "++", "span", "gel-hxscrib-chip gel-aero-yellow"], ["++L??", "++", "span", "gel-hxscrib-chip gel-aero-lime"], ["++G??", "++", "span", "gel-hxscrib-chip gel-aero-green"], ["++TU??", "++", "span", "gel-hxscrib-chip gel-aero-turquoise"], ["++T??", "++", "span", "gel-hxscrib-chip gel-aero-teal"], ["++C??", "++", "span", "gel-hxscrib-chip gel-aero-cyan"], ["++B??", "++", "span", "gel-hxscrib-chip gel-aero-blue"], ["++PR??", "++", "span", "gel-hxscrib-chip gel-aero-purple"], ["++PK??", "++", "span", "gel-hxscrib-chip gel-aero-pink"], ["++W??", "++", "span", "gel-hxscrib-chip gel-aero-white"], ["++FG??", "++", "span", "gel-hxscrib-chip gel-aero-fog"], ["++SL??", "++", "span", "gel-hxscrib-chip gel-aero-slate"], ["++BK??", "++", "span", "gel-hxscrib-chip gel-aero-black"], ["++R##", "++", "span", "gel-hxdouble-chip gel-aero-red"], ["++O##", "++", "span", "gel-hxdouble-chip gel-aero-orange"], ["++GL##", "++", "span", "gel-hxdouble-chip gel-aero-gold"], ["++Y##", "++", "span", "gel-hxdouble-chip gel-aero-yellow"], ["++L##", "++", "span", "gel-hxdouble-chip gel-aero-lime"], ["++G##", "++", "span", "gel-hxdouble-chip gel-aero-green"], ["++TU##", "++", "span", "gel-hxdouble-chip gel-aero-turquoise"], ["++T##", "++", "span", "gel-hxdouble-chip gel-aero-teal"], ["++C##", "++", "span", "gel-hxdouble-chip gel-aero-cyan"], ["++B##", "++", "span", "gel-hxdouble-chip gel-aero-blue"], ["++PR##", "++", "span", "gel-hxdouble-chip gel-aero-purple"], ["++PK##", "++", "span", "gel-hxdouble-chip gel-aero-pink"], ["++W##", "++", "span", "gel-hxdouble-chip gel-aero-white"], ["++FG##", "++", "span", "gel-hxdouble-chip gel-aero-fog"], ["++SL##", "++", "span", "gel-hxdouble-chip gel-aero-slate"], ["++BK##", "++", "span", "gel-hxdouble-chip gel-aero-black"], ["++R..", "++", "span", "gel-hxbleed-chip gel-aero-red"], ["++O..", "++", "span", "gel-hxbleed-chip gel-aero-orange"], ["++GL..", "++", "span", "gel-hxbleed-chip gel-aero-gold"], ["++Y..", "++", "span", "gel-hxbleed-chip gel-aero-yellow"], ["++L..", "++", "span", "gel-hxbleed-chip gel-aero-lime"], ["++G..", "++", "span", "gel-hxbleed-chip gel-aero-green"], ["++TU..", "++", "span", "gel-hxbleed-chip gel-aero-turquoise"], ["++T..", "++", "span", "gel-hxbleed-chip gel-aero-teal"], ["++C..", "++", "span", "gel-hxbleed-chip gel-aero-cyan"], ["++B..", "++", "span", "gel-hxbleed-chip gel-aero-blue"], ["++PR..", "++", "span", "gel-hxbleed-chip gel-aero-purple"], ["++PK..", "++", "span", "gel-hxbleed-chip gel-aero-pink"], ["++W..", "++", "span", "gel-hxbleed-chip gel-aero-white"], ["++FG..", "++", "span", "gel-hxbleed-chip gel-aero-fog"], ["++SL..", "++", "span", "gel-hxbleed-chip gel-aero-slate"], ["++BK..", "++", "span", "gel-hxbleed-chip gel-aero-black"], ["++R--", "++", "span", "gel-hxdot-chip gel-aero-red"], ["++O--", "++", "span", "gel-hxdot-chip gel-aero-orange"], ["++GL--", "++", "span", "gel-hxdot-chip gel-aero-gold"], ["++Y--", "++", "span", "gel-hxdot-chip gel-aero-yellow"], ["++L--", "++", "span", "gel-hxdot-chip gel-aero-lime"], ["++G--", "++", "span", "gel-hxdot-chip gel-aero-green"], ["++TU--", "++", "span", "gel-hxdot-chip gel-aero-turquoise"], ["++T--", "++", "span", "gel-hxdot-chip gel-aero-teal"], ["++C--", "++", "span", "gel-hxdot-chip gel-aero-cyan"], ["++B--", "++", "span", "gel-hxdot-chip gel-aero-blue"], ["++PR--", "++", "span", "gel-hxdot-chip gel-aero-purple"], ["++PK--", "++", "span", "gel-hxdot-chip gel-aero-pink"], ["++W--", "++", "span", "gel-hxdot-chip gel-aero-white"], ["++FG--", "++", "span", "gel-hxdot-chip gel-aero-fog"], ["++SL--", "++", "span", "gel-hxdot-chip gel-aero-slate"], ["++BK--", "++", "span", "gel-hxdot-chip gel-aero-black"], ["++R,,", "++", "span", "gel-hxcorner-chip gel-aero-red"], ["++O,,", "++", "span", "gel-hxcorner-chip gel-aero-orange"], ["++GL,,", "++", "span", "gel-hxcorner-chip gel-aero-gold"], ["++Y,,", "++", "span", "gel-hxcorner-chip gel-aero-yellow"], ["++L,,", "++", "span", "gel-hxcorner-chip gel-aero-lime"], ["++G,,", "++", "span", "gel-hxcorner-chip gel-aero-green"], ["++TU,,", "++", "span", "gel-hxcorner-chip gel-aero-turquoise"], ["++T,,", "++", "span", "gel-hxcorner-chip gel-aero-teal"], ["++C,,", "++", "span", "gel-hxcorner-chip gel-aero-cyan"], ["++B,,", "++", "span", "gel-hxcorner-chip gel-aero-blue"], ["++PR,,", "++", "span", "gel-hxcorner-chip gel-aero-purple"], ["++PK,,", "++", "span", "gel-hxcorner-chip gel-aero-pink"], ["++W,,", "++", "span", "gel-hxcorner-chip gel-aero-white"], ["++FG,,", "++", "span", "gel-hxcorner-chip gel-aero-fog"], ["++SL,,", "++", "span", "gel-hxcorner-chip gel-aero-slate"], ["++BK,,", "++", "span", "gel-hxcorner-chip gel-aero-black"], ["++R||", "++", "span", "gel-hxwave-chip gel-aero-red"], ["++O||", "++", "span", "gel-hxwave-chip gel-aero-orange"], ["++GL||", "++", "span", "gel-hxwave-chip gel-aero-gold"], ["++Y||", "++", "span", "gel-hxwave-chip gel-aero-yellow"], ["++L||", "++", "span", "gel-hxwave-chip gel-aero-lime"], ["++G||", "++", "span", "gel-hxwave-chip gel-aero-green"], ["++TU||", "++", "span", "gel-hxwave-chip gel-aero-turquoise"], ["++T||", "++", "span", "gel-hxwave-chip gel-aero-teal"], ["++C||", "++", "span", "gel-hxwave-chip gel-aero-cyan"], ["++B||", "++", "span", "gel-hxwave-chip gel-aero-blue"], ["++PR||", "++", "span", "gel-hxwave-chip gel-aero-purple"], ["++PK||", "++", "span", "gel-hxwave-chip gel-aero-pink"], ["++W||", "++", "span", "gel-hxwave-chip gel-aero-white"], ["++FG||", "++", "span", "gel-hxwave-chip gel-aero-fog"], ["++SL||", "++", "span", "gel-hxwave-chip gel-aero-slate"], ["++BK||", "++", "span", "gel-hxwave-chip gel-aero-black"], ["++R<<", "++", "span", "gel-hxribbon-chip gel-aero-red"], ["++O<<", "++", "span", "gel-hxribbon-chip gel-aero-orange"], ["++GL<<", "++", "span", "gel-hxribbon-chip gel-aero-gold"], ["++Y<<", "++", "span", "gel-hxribbon-chip gel-aero-yellow"], ["++L<<", "++", "span", "gel-hxribbon-chip gel-aero-lime"], ["++G<<", "++", "span", "gel-hxribbon-chip gel-aero-green"], ["++TU<<", "++", "span", "gel-hxribbon-chip gel-aero-turquoise"], ["++T<<", "++", "span", "gel-hxribbon-chip gel-aero-teal"], ["++C<<", "++", "span", "gel-hxribbon-chip gel-aero-cyan"], ["++B<<", "++", "span", "gel-hxribbon-chip gel-aero-blue"], ["++PR<<", "++", "span", "gel-hxribbon-chip gel-aero-purple"], ["++PK<<", "++", "span", "gel-hxribbon-chip gel-aero-pink"], ["++W<<", "++", "span", "gel-hxribbon-chip gel-aero-white"], ["++FG<<", "++", "span", "gel-hxribbon-chip gel-aero-fog"], ["++SL<<", "++", "span", "gel-hxribbon-chip gel-aero-slate"], ["++BK<<", "++", "span", "gel-hxribbon-chip gel-aero-black"], ["++R>>", "++", "span", "gel-hxbox-chip gel-aero-red"], ["++O>>", "++", "span", "gel-hxbox-chip gel-aero-orange"], ["++GL>>", "++", "span", "gel-hxbox-chip gel-aero-gold"], ["++Y>>", "++", "span", "gel-hxbox-chip gel-aero-yellow"], ["++L>>", "++", "span", "gel-hxbox-chip gel-aero-lime"], ["++G>>", "++", "span", "gel-hxbox-chip gel-aero-green"], ["++TU>>", "++", "span", "gel-hxbox-chip gel-aero-turquoise"], ["++T>>", "++", "span", "gel-hxbox-chip gel-aero-teal"], ["++C>>", "++", "span", "gel-hxbox-chip gel-aero-cyan"], ["++B>>", "++", "span", "gel-hxbox-chip gel-aero-blue"], ["++PR>>", "++", "span", "gel-hxbox-chip gel-aero-purple"], ["++PK>>", "++", "span", "gel-hxbox-chip gel-aero-pink"], ["++W>>", "++", "span", "gel-hxbox-chip gel-aero-white"], ["++FG>>", "++", "span", "gel-hxbox-chip gel-aero-fog"], ["++SL>>", "++", "span", "gel-hxbox-chip gel-aero-slate"], ["++BK>>", "++", "span", "gel-hxbox-chip gel-aero-black"], ["++R((", "++", "span", "gel-hxdotted-chip gel-aero-red"], ["++O((", "++", "span", "gel-hxdotted-chip gel-aero-orange"], ["++GL((", "++", "span", "gel-hxdotted-chip gel-aero-gold"], ["++Y((", "++", "span", "gel-hxdotted-chip gel-aero-yellow"], ["++L((", "++", "span", "gel-hxdotted-chip gel-aero-lime"], ["++G((", "++", "span", "gel-hxdotted-chip gel-aero-green"], ["++TU((", "++", "span", "gel-hxdotted-chip gel-aero-turquoise"], ["++T((", "++", "span", "gel-hxdotted-chip gel-aero-teal"], ["++C((", "++", "span", "gel-hxdotted-chip gel-aero-cyan"], ["++B((", "++", "span", "gel-hxdotted-chip gel-aero-blue"], ["++PR((", "++", "span", "gel-hxdotted-chip gel-aero-purple"], ["++PK((", "++", "span", "gel-hxdotted-chip gel-aero-pink"], ["++W((", "++", "span", "gel-hxdotted-chip gel-aero-white"], ["++FG((", "++", "span", "gel-hxdotted-chip gel-aero-fog"], ["++SL((", "++", "span", "gel-hxdotted-chip gel-aero-slate"], ["++BK((", "++", "span", "gel-hxdotted-chip gel-aero-black"], ["++R))", "++", "span", "gel-hxsunrise-chip gel-aero-red"], ["++O))", "++", "span", "gel-hxsunrise-chip gel-aero-orange"], ["++GL))", "++", "span", "gel-hxsunrise-chip gel-aero-gold"], ["++Y))", "++", "span", "gel-hxsunrise-chip gel-aero-yellow"], ["++L))", "++", "span", "gel-hxsunrise-chip gel-aero-lime"], ["++G))", "++", "span", "gel-hxsunrise-chip gel-aero-green"], ["++TU))", "++", "span", "gel-hxsunrise-chip gel-aero-turquoise"], ["++T))", "++", "span", "gel-hxsunrise-chip gel-aero-teal"], ["++C))", "++", "span", "gel-hxsunrise-chip gel-aero-cyan"], ["++B))", "++", "span", "gel-hxsunrise-chip gel-aero-blue"], ["++PR))", "++", "span", "gel-hxsunrise-chip gel-aero-purple"], ["++PK))", "++", "span", "gel-hxsunrise-chip gel-aero-pink"], ["++W))", "++", "span", "gel-hxsunrise-chip gel-aero-white"], ["++FG))", "++", "span", "gel-hxsunrise-chip gel-aero-fog"], ["++SL))", "++", "span", "gel-hxsunrise-chip gel-aero-slate"], ["++BK))", "++", "span", "gel-hxsunrise-chip gel-aero-black"], ["++R\"\"", "++", "span", "gel-hxlens-chip gel-aero-red"], ["++O\"\"", "++", "span", "gel-hxlens-chip gel-aero-orange"], ["++GL\"\"", "++", "span", "gel-hxlens-chip gel-aero-gold"], ["++Y\"\"", "++", "span", "gel-hxlens-chip gel-aero-yellow"], ["++L\"\"", "++", "span", "gel-hxlens-chip gel-aero-lime"], ["++G\"\"", "++", "span", "gel-hxlens-chip gel-aero-green"], ["++TU\"\"", "++", "span", "gel-hxlens-chip gel-aero-turquoise"], ["++T\"\"", "++", "span", "gel-hxlens-chip gel-aero-teal"], ["++C\"\"", "++", "span", "gel-hxlens-chip gel-aero-cyan"], ["++B\"\"", "++", "span", "gel-hxlens-chip gel-aero-blue"], ["++PR\"\"", "++", "span", "gel-hxlens-chip gel-aero-purple"], ["++PK\"\"", "++", "span", "gel-hxlens-chip gel-aero-pink"], ["++W\"\"", "++", "span", "gel-hxlens-chip gel-aero-white"], ["++FG\"\"", "++", "span", "gel-hxlens-chip gel-aero-fog"], ["++SL\"\"", "++", "span", "gel-hxlens-chip gel-aero-slate"], ["++BK\"\"", "++", "span", "gel-hxlens-chip gel-aero-black"], ["++R''", "++", "span", "gel-hxcrayon-chip gel-aero-red"], ["++O''", "++", "span", "gel-hxcrayon-chip gel-aero-orange"], ["++GL''", "++", "span", "gel-hxcrayon-chip gel-aero-gold"], ["++Y''", "++", "span", "gel-hxcrayon-chip gel-aero-yellow"], ["++L''", "++", "span", "gel-hxcrayon-chip gel-aero-lime"], ["++G''", "++", "span", "gel-hxcrayon-chip gel-aero-green"], ["++TU''", "++", "span", "gel-hxcrayon-chip gel-aero-turquoise"], ["++T''", "++", "span", "gel-hxcrayon-chip gel-aero-teal"], ["++C''", "++", "span", "gel-hxcrayon-chip gel-aero-cyan"], ["++B''", "++", "span", "gel-hxcrayon-chip gel-aero-blue"], ["++PR''", "++", "span", "gel-hxcrayon-chip gel-aero-purple"], ["++PK''", "++", "span", "gel-hxcrayon-chip gel-aero-pink"], ["++W''", "++", "span", "gel-hxcrayon-chip gel-aero-white"], ["++FG''", "++", "span", "gel-hxcrayon-chip gel-aero-fog"], ["++SL''", "++", "span", "gel-hxcrayon-chip gel-aero-slate"], ["++BK''", "++", "span", "gel-hxcrayon-chip gel-aero-black"], ["++R]]", "++", "span", "gel-hxfelt-chip gel-aero-red"], ["++O]]", "++", "span", "gel-hxfelt-chip gel-aero-orange"], ["++GL]]", "++", "span", "gel-hxfelt-chip gel-aero-gold"], ["++Y]]", "++", "span", "gel-hxfelt-chip gel-aero-yellow"], ["++L]]", "++", "span", "gel-hxfelt-chip gel-aero-lime"], ["++G]]", "++", "span", "gel-hxfelt-chip gel-aero-green"], ["++TU]]", "++", "span", "gel-hxfelt-chip gel-aero-turquoise"], ["++T]]", "++", "span", "gel-hxfelt-chip gel-aero-teal"], ["++C]]", "++", "span", "gel-hxfelt-chip gel-aero-cyan"], ["++B]]", "++", "span", "gel-hxfelt-chip gel-aero-blue"], ["++PR]]", "++", "span", "gel-hxfelt-chip gel-aero-purple"], ["++PK]]", "++", "span", "gel-hxfelt-chip gel-aero-pink"], ["++W]]", "++", "span", "gel-hxfelt-chip gel-aero-white"], ["++FG]]", "++", "span", "gel-hxfelt-chip gel-aero-fog"], ["++SL]]", "++", "span", "gel-hxfelt-chip gel-aero-slate"], ["++BK]]", "++", "span", "gel-hxfelt-chip gel-aero-black"], ["++R}}", "++", "span", "gel-hxgrid-chip gel-aero-red"], ["++O}}", "++", "span", "gel-hxgrid-chip gel-aero-orange"], ["++GL}}", "++", "span", "gel-hxgrid-chip gel-aero-gold"], ["++Y}}", "++", "span", "gel-hxgrid-chip gel-aero-yellow"], ["++L}}", "++", "span", "gel-hxgrid-chip gel-aero-lime"], ["++G}}", "++", "span", "gel-hxgrid-chip gel-aero-green"], ["++TU}}", "++", "span", "gel-hxgrid-chip gel-aero-turquoise"], ["++T}}", "++", "span", "gel-hxgrid-chip gel-aero-teal"], ["++C}}", "++", "span", "gel-hxgrid-chip gel-aero-cyan"], ["++B}}", "++", "span", "gel-hxgrid-chip gel-aero-blue"], ["++PR}}", "++", "span", "gel-hxgrid-chip gel-aero-purple"], ["++PK}}", "++", "span", "gel-hxgrid-chip gel-aero-pink"], ["++W}}", "++", "span", "gel-hxgrid-chip gel-aero-white"], ["++FG}}", "++", "span", "gel-hxgrid-chip gel-aero-fog"], ["++SL}}", "++", "span", "gel-hxgrid-chip gel-aero-slate"], ["++BK}}", "++", "span", "gel-hxgrid-chip gel-aero-black"], ["++R::", "++", "span", "gel-hxroller-chip gel-aero-red"], ["++O::", "++", "span", "gel-hxroller-chip gel-aero-orange"], ["++GL::", "++", "span", "gel-hxroller-chip gel-aero-gold"], ["++Y::", "++", "span", "gel-hxroller-chip gel-aero-yellow"], ["++L::", "++", "span", "gel-hxroller-chip gel-aero-lime"], ["++G::", "++", "span", "gel-hxroller-chip gel-aero-green"], ["++TU::", "++", "span", "gel-hxroller-chip gel-aero-turquoise"], ["++T::", "++", "span", "gel-hxroller-chip gel-aero-teal"], ["++C::", "++", "span", "gel-hxroller-chip gel-aero-cyan"], ["++B::", "++", "span", "gel-hxroller-chip gel-aero-blue"], ["++PR::", "++", "span", "gel-hxroller-chip gel-aero-purple"], ["++PK::", "++", "span", "gel-hxroller-chip gel-aero-pink"], ["++W::", "++", "span", "gel-hxroller-chip gel-aero-white"], ["++FG::", "++", "span", "gel-hxroller-chip gel-aero-fog"], ["++SL::", "++", "span", "gel-hxroller-chip gel-aero-slate"], ["++BK::", "++", "span", "gel-hxroller-chip gel-aero-black"], ["++R//", "++", "span", "gel-hxpixel-chip gel-aero-red"], ["++O//", "++", "span", "gel-hxpixel-chip gel-aero-orange"], ["++GL//", "++", "span", "gel-hxpixel-chip gel-aero-gold"], ["++Y//", "++", "span", "gel-hxpixel-chip gel-aero-yellow"], ["++L//", "++", "span", "gel-hxpixel-chip gel-aero-lime"], ["++G//", "++", "span", "gel-hxpixel-chip gel-aero-green"], ["++TU//", "++", "span", "gel-hxpixel-chip gel-aero-turquoise"], ["++T//", "++", "span", "gel-hxpixel-chip gel-aero-teal"], ["++C//", "++", "span", "gel-hxpixel-chip gel-aero-cyan"], ["++B//", "++", "span", "gel-hxpixel-chip gel-aero-blue"], ["++PR//", "++", "span", "gel-hxpixel-chip gel-aero-purple"], ["++PK//", "++", "span", "gel-hxpixel-chip gel-aero-pink"], ["++W//", "++", "span", "gel-hxpixel-chip gel-aero-white"], ["++FG//", "++", "span", "gel-hxpixel-chip gel-aero-fog"], ["++SL//", "++", "span", "gel-hxpixel-chip gel-aero-slate"], ["++BK//", "++", "span", "gel-hxpixel-chip gel-aero-black"], ["++R;;", "++", "span", "gel-hxsticky-chip gel-aero-red"], ["++O;;", "++", "span", "gel-hxsticky-chip gel-aero-orange"], ["++GL;;", "++", "span", "gel-hxsticky-chip gel-aero-gold"], ["++Y;;", "++", "span", "gel-hxsticky-chip gel-aero-yellow"], ["++L;;", "++", "span", "gel-hxsticky-chip gel-aero-lime"], ["++G;;", "++", "span", "gel-hxsticky-chip gel-aero-green"], ["++TU;;", "++", "span", "gel-hxsticky-chip gel-aero-turquoise"], ["++T;;", "++", "span", "gel-hxsticky-chip gel-aero-teal"], ["++C;;", "++", "span", "gel-hxsticky-chip gel-aero-cyan"], ["++B;;", "++", "span", "gel-hxsticky-chip gel-aero-blue"], ["++PR;;", "++", "span", "gel-hxsticky-chip gel-aero-purple"], ["++PK;;", "++", "span", "gel-hxsticky-chip gel-aero-pink"], ["++W;;", "++", "span", "gel-hxsticky-chip gel-aero-white"], ["++FG;;", "++", "span", "gel-hxsticky-chip gel-aero-fog"], ["++SL;;", "++", "span", "gel-hxsticky-chip gel-aero-slate"], ["++BK;;", "++", "span", "gel-hxsticky-chip gel-aero-black"], ["++R**", "++", "span", "gel-hxspray-chip gel-aero-red"], ["++O**", "++", "span", "gel-hxspray-chip gel-aero-orange"], ["++GL**", "++", "span", "gel-hxspray-chip gel-aero-gold"], ["++Y**", "++", "span", "gel-hxspray-chip gel-aero-yellow"], ["++L**", "++", "span", "gel-hxspray-chip gel-aero-lime"], ["++G**", "++", "span", "gel-hxspray-chip gel-aero-green"], ["++TU**", "++", "span", "gel-hxspray-chip gel-aero-turquoise"], ["++T**", "++", "span", "gel-hxspray-chip gel-aero-teal"], ["++C**", "++", "span", "gel-hxspray-chip gel-aero-cyan"], ["++B**", "++", "span", "gel-hxspray-chip gel-aero-blue"], ["++PR**", "++", "span", "gel-hxspray-chip gel-aero-purple"], ["++PK**", "++", "span", "gel-hxspray-chip gel-aero-pink"], ["++W**", "++", "span", "gel-hxspray-chip gel-aero-white"], ["++FG**", "++", "span", "gel-hxspray-chip gel-aero-fog"], ["++SL**", "++", "span", "gel-hxspray-chip gel-aero-slate"], ["++BK**", "++", "span", "gel-hxspray-chip gel-aero-black"], ["++R__", "++", "span", "gel-hxblot-chip gel-aero-red"], ["++O__", "++", "span", "gel-hxblot-chip gel-aero-orange"], ["++GL__", "++", "span", "gel-hxblot-chip gel-aero-gold"], ["++Y__", "++", "span", "gel-hxblot-chip gel-aero-yellow"], ["++L__", "++", "span", "gel-hxblot-chip gel-aero-lime"], ["++G__", "++", "span", "gel-hxblot-chip gel-aero-green"], ["++TU__", "++", "span", "gel-hxblot-chip gel-aero-turquoise"], ["++T__", "++", "span", "gel-hxblot-chip gel-aero-teal"], ["++C__", "++", "span", "gel-hxblot-chip gel-aero-cyan"], ["++B__", "++", "span", "gel-hxblot-chip gel-aero-blue"], ["++PR__", "++", "span", "gel-hxblot-chip gel-aero-purple"], ["++PK__", "++", "span", "gel-hxblot-chip gel-aero-pink"], ["++W__", "++", "span", "gel-hxblot-chip gel-aero-white"], ["++FG__", "++", "span", "gel-hxblot-chip gel-aero-fog"], ["++SL__", "++", "span", "gel-hxblot-chip gel-aero-slate"], ["++BK__", "++", "span", "gel-hxblot-chip gel-aero-black"], ["++R&&", "++", "span", "gel-hxfoil-chip gel-aero-red"], ["++O&&", "++", "span", "gel-hxfoil-chip gel-aero-orange"], ["++GL&&", "++", "span", "gel-hxfoil-chip gel-aero-gold"], ["++Y&&", "++", "span", "gel-hxfoil-chip gel-aero-yellow"], ["++L&&", "++", "span", "gel-hxfoil-chip gel-aero-lime"], ["++G&&", "++", "span", "gel-hxfoil-chip gel-aero-green"], ["++TU&&", "++", "span", "gel-hxfoil-chip gel-aero-turquoise"], ["++T&&", "++", "span", "gel-hxfoil-chip gel-aero-teal"], ["++C&&", "++", "span", "gel-hxfoil-chip gel-aero-cyan"], ["++B&&", "++", "span", "gel-hxfoil-chip gel-aero-blue"], ["++PR&&", "++", "span", "gel-hxfoil-chip gel-aero-purple"], ["++PK&&", "++", "span", "gel-hxfoil-chip gel-aero-pink"], ["++W&&", "++", "span", "gel-hxfoil-chip gel-aero-white"], ["++FG&&", "++", "span", "gel-hxfoil-chip gel-aero-fog"], ["++SL&&", "++", "span", "gel-hxfoil-chip gel-aero-slate"], ["++BK&&", "++", "span", "gel-hxfoil-chip gel-aero-black"], ["++R@@", "++", "span", "gel-hyneon-chip gel-aero-red"], ["++O@@", "++", "span", "gel-hyneon-chip gel-aero-orange"], ["++GL@@", "++", "span", "gel-hyneon-chip gel-aero-gold"], ["++Y@@", "++", "span", "gel-hyneon-chip gel-aero-yellow"], ["++L@@", "++", "span", "gel-hyneon-chip gel-aero-lime"], ["++G@@", "++", "span", "gel-hyneon-chip gel-aero-green"], ["++TU@@", "++", "span", "gel-hyneon-chip gel-aero-turquoise"], ["++T@@", "++", "span", "gel-hyneon-chip gel-aero-teal"], ["++C@@", "++", "span", "gel-hyneon-chip gel-aero-cyan"], ["++B@@", "++", "span", "gel-hyneon-chip gel-aero-blue"], ["++PR@@", "++", "span", "gel-hyneon-chip gel-aero-purple"], ["++PK@@", "++", "span", "gel-hyneon-chip gel-aero-pink"], ["++W@@", "++", "span", "gel-hyneon-chip gel-aero-white"], ["++FG@@", "++", "span", "gel-hyneon-chip gel-aero-fog"], ["++SL@@", "++", "span", "gel-hyneon-chip gel-aero-slate"], ["++BK@@", "++", "span", "gel-hyneon-chip gel-aero-black"], ["++R=]", "++", "span", "gel-hycolor-chip gel-aero-red"], ["++O=]", "++", "span", "gel-hycolor-chip gel-aero-orange"], ["++GL=]", "++", "span", "gel-hycolor-chip gel-aero-gold"], ["++Y=]", "++", "span", "gel-hycolor-chip gel-aero-yellow"], ["++L=]", "++", "span", "gel-hycolor-chip gel-aero-lime"], ["++G=]", "++", "span", "gel-hycolor-chip gel-aero-green"], ["++TU=]", "++", "span", "gel-hycolor-chip gel-aero-turquoise"], ["++T=]", "++", "span", "gel-hycolor-chip gel-aero-teal"], ["++C=]", "++", "span", "gel-hycolor-chip gel-aero-cyan"], ["++B=]", "++", "span", "gel-hycolor-chip gel-aero-blue"], ["++PR=]", "++", "span", "gel-hycolor-chip gel-aero-purple"], ["++PK=]", "++", "span", "gel-hycolor-chip gel-aero-pink"], ["++W=]", "++", "span", "gel-hycolor-chip gel-aero-white"], ["++FG=]", "++", "span", "gel-hycolor-chip gel-aero-fog"], ["++SL=]", "++", "span", "gel-hycolor-chip gel-aero-slate"], ["++BK=]", "++", "span", "gel-hycolor-chip gel-aero-black"], ["++R~]", "++", "span", "gel-hyarrow-chip gel-aero-red"], ["++O~]", "++", "span", "gel-hyarrow-chip gel-aero-orange"], ["++GL~]", "++", "span", "gel-hyarrow-chip gel-aero-gold"], ["++Y~]", "++", "span", "gel-hyarrow-chip gel-aero-yellow"], ["++L~]", "++", "span", "gel-hyarrow-chip gel-aero-lime"], ["++G~]", "++", "span", "gel-hyarrow-chip gel-aero-green"], ["++TU~]", "++", "span", "gel-hyarrow-chip gel-aero-turquoise"], ["++T~]", "++", "span", "gel-hyarrow-chip gel-aero-teal"], ["++C~]", "++", "span", "gel-hyarrow-chip gel-aero-cyan"], ["++B~]", "++", "span", "gel-hyarrow-chip gel-aero-blue"], ["++PR~]", "++", "span", "gel-hyarrow-chip gel-aero-purple"], ["++PK~]", "++", "span", "gel-hyarrow-chip gel-aero-pink"], ["++W~]", "++", "span", "gel-hyarrow-chip gel-aero-white"], ["++FG~]", "++", "span", "gel-hyarrow-chip gel-aero-fog"], ["++SL~]", "++", "span", "gel-hyarrow-chip gel-aero-slate"], ["++BK~]", "++", "span", "gel-hyarrow-chip gel-aero-black"], ["++R^]", "++", "span", "gel-hytape-chip gel-aero-red"], ["++O^]", "++", "span", "gel-hytape-chip gel-aero-orange"], ["++GL^]", "++", "span", "gel-hytape-chip gel-aero-gold"], ["++Y^]", "++", "span", "gel-hytape-chip gel-aero-yellow"], ["++L^]", "++", "span", "gel-hytape-chip gel-aero-lime"], ["++G^]", "++", "span", "gel-hytape-chip gel-aero-green"], ["++TU^]", "++", "span", "gel-hytape-chip gel-aero-turquoise"], ["++T^]", "++", "span", "gel-hytape-chip gel-aero-teal"], ["++C^]", "++", "span", "gel-hytape-chip gel-aero-cyan"], ["++B^]", "++", "span", "gel-hytape-chip gel-aero-blue"], ["++PR^]", "++", "span", "gel-hytape-chip gel-aero-purple"], ["++PK^]", "++", "span", "gel-hytape-chip gel-aero-pink"], ["++W^]", "++", "span", "gel-hytape-chip gel-aero-white"], ["++FG^]", "++", "span", "gel-hytape-chip gel-aero-fog"], ["++SL^]", "++", "span", "gel-hytape-chip gel-aero-slate"], ["++BK^]", "++", "span", "gel-hytape-chip gel-aero-black"], ["++R!]", "++", "span", "gel-hylasso-chip gel-aero-red"], ["++O!]", "++", "span", "gel-hylasso-chip gel-aero-orange"], ["++GL!]", "++", "span", "gel-hylasso-chip gel-aero-gold"], ["++Y!]", "++", "span", "gel-hylasso-chip gel-aero-yellow"], ["++L!]", "++", "span", "gel-hylasso-chip gel-aero-lime"], ["++G!]", "++", "span", "gel-hylasso-chip gel-aero-green"], ["++TU!]", "++", "span", "gel-hylasso-chip gel-aero-turquoise"], ["++T!]", "++", "span", "gel-hylasso-chip gel-aero-teal"], ["++C!]", "++", "span", "gel-hylasso-chip gel-aero-cyan"], ["++B!]", "++", "span", "gel-hylasso-chip gel-aero-blue"], ["++PR!]", "++", "span", "gel-hylasso-chip gel-aero-purple"], ["++PK!]", "++", "span", "gel-hylasso-chip gel-aero-pink"], ["++W!]", "++", "span", "gel-hylasso-chip gel-aero-white"], ["++FG!]", "++", "span", "gel-hylasso-chip gel-aero-fog"], ["++SL!]", "++", "span", "gel-hylasso-chip gel-aero-slate"], ["++BK!]", "++", "span", "gel-hylasso-chip gel-aero-black"], ["++R%]", "++", "span", "gel-hyglit-chip gel-aero-red"], ["++O%]", "++", "span", "gel-hyglit-chip gel-aero-orange"], ["++GL%]", "++", "span", "gel-hyglit-chip gel-aero-gold"], ["++Y%]", "++", "span", "gel-hyglit-chip gel-aero-yellow"], ["++L%]", "++", "span", "gel-hyglit-chip gel-aero-lime"], ["++G%]", "++", "span", "gel-hyglit-chip gel-aero-green"], ["++TU%]", "++", "span", "gel-hyglit-chip gel-aero-turquoise"], ["++T%]", "++", "span", "gel-hyglit-chip gel-aero-teal"], ["++C%]", "++", "span", "gel-hyglit-chip gel-aero-cyan"], ["++B%]", "++", "span", "gel-hyglit-chip gel-aero-blue"], ["++PR%]", "++", "span", "gel-hyglit-chip gel-aero-purple"], ["++PK%]", "++", "span", "gel-hyglit-chip gel-aero-pink"], ["++W%]", "++", "span", "gel-hyglit-chip gel-aero-white"], ["++FG%]", "++", "span", "gel-hyglit-chip gel-aero-fog"], ["++SL%]", "++", "span", "gel-hyglit-chip gel-aero-slate"], ["++BK%]", "++", "span", "gel-hyglit-chip gel-aero-black"], ["++R?]", "++", "span", "gel-hyglass-chip gel-aero-red"], ["++O?]", "++", "span", "gel-hyglass-chip gel-aero-orange"], ["++GL?]", "++", "span", "gel-hyglass-chip gel-aero-gold"], ["++Y?]", "++", "span", "gel-hyglass-chip gel-aero-yellow"], ["++L?]", "++", "span", "gel-hyglass-chip gel-aero-lime"], ["++G?]", "++", "span", "gel-hyglass-chip gel-aero-green"], ["++TU?]", "++", "span", "gel-hyglass-chip gel-aero-turquoise"], ["++T?]", "++", "span", "gel-hyglass-chip gel-aero-teal"], ["++C?]", "++", "span", "gel-hyglass-chip gel-aero-cyan"], ["++B?]", "++", "span", "gel-hyglass-chip gel-aero-blue"], ["++PR?]", "++", "span", "gel-hyglass-chip gel-aero-purple"], ["++PK?]", "++", "span", "gel-hyglass-chip gel-aero-pink"], ["++W?]", "++", "span", "gel-hyglass-chip gel-aero-white"], ["++FG?]", "++", "span", "gel-hyglass-chip gel-aero-fog"], ["++SL?]", "++", "span", "gel-hyglass-chip gel-aero-slate"], ["++BK?]", "++", "span", "gel-hyglass-chip gel-aero-black"], ["++R*]", "++", "span", "gel-hyfrost-chip gel-aero-red"], ["++O*]", "++", "span", "gel-hyfrost-chip gel-aero-orange"], ["++GL*]", "++", "span", "gel-hyfrost-chip gel-aero-gold"], ["++Y*]", "++", "span", "gel-hyfrost-chip gel-aero-yellow"], ["++L*]", "++", "span", "gel-hyfrost-chip gel-aero-lime"], ["++G*]", "++", "span", "gel-hyfrost-chip gel-aero-green"], ["++TU*]", "++", "span", "gel-hyfrost-chip gel-aero-turquoise"], ["++T*]", "++", "span", "gel-hyfrost-chip gel-aero-teal"], ["++C*]", "++", "span", "gel-hyfrost-chip gel-aero-cyan"], ["++B*]", "++", "span", "gel-hyfrost-chip gel-aero-blue"], ["++PR*]", "++", "span", "gel-hyfrost-chip gel-aero-purple"], ["++PK*]", "++", "span", "gel-hyfrost-chip gel-aero-pink"], ["++W*]", "++", "span", "gel-hyfrost-chip gel-aero-white"], ["++FG*]", "++", "span", "gel-hyfrost-chip gel-aero-fog"], ["++SL*]", "++", "span", "gel-hyfrost-chip gel-aero-slate"], ["++BK*]", "++", "span", "gel-hyfrost-chip gel-aero-black"], ["++R#]", "++", "span", "gel-hyruled-chip gel-aero-red"], ["++O#]", "++", "span", "gel-hyruled-chip gel-aero-orange"], ["++GL#]", "++", "span", "gel-hyruled-chip gel-aero-gold"], ["++Y#]", "++", "span", "gel-hyruled-chip gel-aero-yellow"], ["++L#]", "++", "span", "gel-hyruled-chip gel-aero-lime"], ["++G#]", "++", "span", "gel-hyruled-chip gel-aero-green"], ["++TU#]", "++", "span", "gel-hyruled-chip gel-aero-turquoise"], ["++T#]", "++", "span", "gel-hyruled-chip gel-aero-teal"], ["++C#]", "++", "span", "gel-hyruled-chip gel-aero-cyan"], ["++B#]", "++", "span", "gel-hyruled-chip gel-aero-blue"], ["++PR#]", "++", "span", "gel-hyruled-chip gel-aero-purple"], ["++PK#]", "++", "span", "gel-hyruled-chip gel-aero-pink"], ["++W#]", "++", "span", "gel-hyruled-chip gel-aero-white"], ["++FG#]", "++", "span", "gel-hyruled-chip gel-aero-fog"], ["++SL#]", "++", "span", "gel-hyruled-chip gel-aero-slate"], ["++BK#]", "++", "span", "gel-hyruled-chip gel-aero-black"], ["++R-]", "++", "span", "gel-hysplat-chip gel-aero-red"], ["++O-]", "++", "span", "gel-hysplat-chip gel-aero-orange"], ["++GL-]", "++", "span", "gel-hysplat-chip gel-aero-gold"], ["++Y-]", "++", "span", "gel-hysplat-chip gel-aero-yellow"], ["++L-]", "++", "span", "gel-hysplat-chip gel-aero-lime"], ["++G-]", "++", "span", "gel-hysplat-chip gel-aero-green"], ["++TU-]", "++", "span", "gel-hysplat-chip gel-aero-turquoise"], ["++T-]", "++", "span", "gel-hysplat-chip gel-aero-teal"], ["++C-]", "++", "span", "gel-hysplat-chip gel-aero-cyan"], ["++B-]", "++", "span", "gel-hysplat-chip gel-aero-blue"], ["++PR-]", "++", "span", "gel-hysplat-chip gel-aero-purple"], ["++PK-]", "++", "span", "gel-hysplat-chip gel-aero-pink"], ["++W-]", "++", "span", "gel-hysplat-chip gel-aero-white"], ["++FG-]", "++", "span", "gel-hysplat-chip gel-aero-fog"], ["++SL-]", "++", "span", "gel-hysplat-chip gel-aero-slate"], ["++BK-]", "++", "span", "gel-hysplat-chip gel-aero-black"], ["++R/]", "++", "span", "gel-hystamp-chip gel-aero-red"], ["++O/]", "++", "span", "gel-hystamp-chip gel-aero-orange"], ["++GL/]", "++", "span", "gel-hystamp-chip gel-aero-gold"], ["++Y/]", "++", "span", "gel-hystamp-chip gel-aero-yellow"], ["++L/]", "++", "span", "gel-hystamp-chip gel-aero-lime"], ["++G/]", "++", "span", "gel-hystamp-chip gel-aero-green"], ["++TU/]", "++", "span", "gel-hystamp-chip gel-aero-turquoise"], ["++T/]", "++", "span", "gel-hystamp-chip gel-aero-teal"], ["++C/]", "++", "span", "gel-hystamp-chip gel-aero-cyan"], ["++B/]", "++", "span", "gel-hystamp-chip gel-aero-blue"], ["++PR/]", "++", "span", "gel-hystamp-chip gel-aero-purple"], ["++PK/]", "++", "span", "gel-hystamp-chip gel-aero-pink"], ["++W/]", "++", "span", "gel-hystamp-chip gel-aero-white"], ["++FG/]", "++", "span", "gel-hystamp-chip gel-aero-fog"], ["++SL/]", "++", "span", "gel-hystamp-chip gel-aero-slate"], ["++BK/]", "++", "span", "gel-hystamp-chip gel-aero-black"], ["++R:]", "++", "span", "gel-hyrain-chip gel-aero-red"], ["++O:]", "++", "span", "gel-hyrain-chip gel-aero-orange"], ["++GL:]", "++", "span", "gel-hyrain-chip gel-aero-gold"], ["++Y:]", "++", "span", "gel-hyrain-chip gel-aero-yellow"], ["++L:]", "++", "span", "gel-hyrain-chip gel-aero-lime"], ["++G:]", "++", "span", "gel-hyrain-chip gel-aero-green"], ["++TU:]", "++", "span", "gel-hyrain-chip gel-aero-turquoise"], ["++T:]", "++", "span", "gel-hyrain-chip gel-aero-teal"], ["++C:]", "++", "span", "gel-hyrain-chip gel-aero-cyan"], ["++B:]", "++", "span", "gel-hyrain-chip gel-aero-blue"], ["++PR:]", "++", "span", "gel-hyrain-chip gel-aero-purple"], ["++PK:]", "++", "span", "gel-hyrain-chip gel-aero-pink"], ["++W:]", "++", "span", "gel-hyrain-chip gel-aero-white"], ["++FG:]", "++", "span", "gel-hyrain-chip gel-aero-fog"], ["++SL:]", "++", "span", "gel-hyrain-chip gel-aero-slate"], ["++BK:]", "++", "span", "gel-hyrain-chip gel-aero-black"], ["++R.]", "++", "span", "gel-hycut-chip gel-aero-red"], ["++O.]", "++", "span", "gel-hycut-chip gel-aero-orange"], ["++GL.]", "++", "span", "gel-hycut-chip gel-aero-gold"], ["++Y.]", "++", "span", "gel-hycut-chip gel-aero-yellow"], ["++L.]", "++", "span", "gel-hycut-chip gel-aero-lime"], ["++G.]", "++", "span", "gel-hycut-chip gel-aero-green"], ["++TU.]", "++", "span", "gel-hycut-chip gel-aero-turquoise"], ["++T.]", "++", "span", "gel-hycut-chip gel-aero-teal"], ["++C.]", "++", "span", "gel-hycut-chip gel-aero-cyan"], ["++B.]", "++", "span", "gel-hycut-chip gel-aero-blue"], ["++PR.]", "++", "span", "gel-hycut-chip gel-aero-purple"], ["++PK.]", "++", "span", "gel-hycut-chip gel-aero-pink"], ["++W.]", "++", "span", "gel-hycut-chip gel-aero-white"], ["++FG.]", "++", "span", "gel-hycut-chip gel-aero-fog"], ["++SL.]", "++", "span", "gel-hycut-chip gel-aero-slate"], ["++BK.]", "++", "span", "gel-hycut-chip gel-aero-black"], ["++R,]", "++", "span", "gel-hyemboss-chip gel-aero-red"], ["++O,]", "++", "span", "gel-hyemboss-chip gel-aero-orange"], ["++GL,]", "++", "span", "gel-hyemboss-chip gel-aero-gold"], ["++Y,]", "++", "span", "gel-hyemboss-chip gel-aero-yellow"], ["++L,]", "++", "span", "gel-hyemboss-chip gel-aero-lime"], ["++G,]", "++", "span", "gel-hyemboss-chip gel-aero-green"], ["++TU,]", "++", "span", "gel-hyemboss-chip gel-aero-turquoise"], ["++T,]", "++", "span", "gel-hyemboss-chip gel-aero-teal"], ["++C,]", "++", "span", "gel-hyemboss-chip gel-aero-cyan"], ["++B,]", "++", "span", "gel-hyemboss-chip gel-aero-blue"], ["++PR,]", "++", "span", "gel-hyemboss-chip gel-aero-purple"], ["++PK,]", "++", "span", "gel-hyemboss-chip gel-aero-pink"], ["++W,]", "++", "span", "gel-hyemboss-chip gel-aero-white"], ["++FG,]", "++", "span", "gel-hyemboss-chip gel-aero-fog"], ["++SL,]", "++", "span", "gel-hyemboss-chip gel-aero-slate"], ["++BK,]", "++", "span", "gel-hyemboss-chip gel-aero-black"], ["++R;]", "++", "span", "gel-hyscan-chip gel-aero-red"], ["++O;]", "++", "span", "gel-hyscan-chip gel-aero-orange"], ["++GL;]", "++", "span", "gel-hyscan-chip gel-aero-gold"], ["++Y;]", "++", "span", "gel-hyscan-chip gel-aero-yellow"], ["++L;]", "++", "span", "gel-hyscan-chip gel-aero-lime"], ["++G;]", "++", "span", "gel-hyscan-chip gel-aero-green"], ["++TU;]", "++", "span", "gel-hyscan-chip gel-aero-turquoise"], ["++T;]", "++", "span", "gel-hyscan-chip gel-aero-teal"], ["++C;]", "++", "span", "gel-hyscan-chip gel-aero-cyan"], ["++B;]", "++", "span", "gel-hyscan-chip gel-aero-blue"], ["++PR;]", "++", "span", "gel-hyscan-chip gel-aero-purple"], ["++PK;]", "++", "span", "gel-hyscan-chip gel-aero-pink"], ["++W;]", "++", "span", "gel-hyscan-chip gel-aero-white"], ["++FG;]", "++", "span", "gel-hyscan-chip gel-aero-fog"], ["++SL;]", "++", "span", "gel-hyscan-chip gel-aero-slate"], ["++BK;]", "++", "span", "gel-hyscan-chip gel-aero-black"], ["++R<]", "++", "span", "gel-hzbub-chip gel-aero-red"], ["++O<]", "++", "span", "gel-hzbub-chip gel-aero-orange"], ["++GL<]", "++", "span", "gel-hzbub-chip gel-aero-gold"], ["++Y<]", "++", "span", "gel-hzbub-chip gel-aero-yellow"], ["++L<]", "++", "span", "gel-hzbub-chip gel-aero-lime"], ["++G<]", "++", "span", "gel-hzbub-chip gel-aero-green"], ["++TU<]", "++", "span", "gel-hzbub-chip gel-aero-turquoise"], ["++T<]", "++", "span", "gel-hzbub-chip gel-aero-teal"], ["++C<]", "++", "span", "gel-hzbub-chip gel-aero-cyan"], ["++B<]", "++", "span", "gel-hzbub-chip gel-aero-blue"], ["++PR<]", "++", "span", "gel-hzbub-chip gel-aero-purple"], ["++PK<]", "++", "span", "gel-hzbub-chip gel-aero-pink"], ["++W<]", "++", "span", "gel-hzbub-chip gel-aero-white"], ["++FG<]", "++", "span", "gel-hzbub-chip gel-aero-fog"], ["++SL<]", "++", "span", "gel-hzbub-chip gel-aero-slate"], ["++BK<]", "++", "span", "gel-hzbub-chip gel-aero-black"], ["++R>]", "++", "span", "gel-hzsplit-chip gel-aero-red"], ["++O>]", "++", "span", "gel-hzsplit-chip gel-aero-orange"], ["++GL>]", "++", "span", "gel-hzsplit-chip gel-aero-gold"], ["++Y>]", "++", "span", "gel-hzsplit-chip gel-aero-yellow"], ["++L>]", "++", "span", "gel-hzsplit-chip gel-aero-lime"], ["++G>]", "++", "span", "gel-hzsplit-chip gel-aero-green"], ["++TU>]", "++", "span", "gel-hzsplit-chip gel-aero-turquoise"], ["++T>]", "++", "span", "gel-hzsplit-chip gel-aero-teal"], ["++C>]", "++", "span", "gel-hzsplit-chip gel-aero-cyan"], ["++B>]", "++", "span", "gel-hzsplit-chip gel-aero-blue"], ["++PR>]", "++", "span", "gel-hzsplit-chip gel-aero-purple"], ["++PK>]", "++", "span", "gel-hzsplit-chip gel-aero-pink"], ["++W>]", "++", "span", "gel-hzsplit-chip gel-aero-white"], ["++FG>]", "++", "span", "gel-hzsplit-chip gel-aero-fog"], ["++SL>]", "++", "span", "gel-hzsplit-chip gel-aero-slate"], ["++BK>]", "++", "span", "gel-hzsplit-chip gel-aero-black"], ["++R|]", "++", "span", "gel-hzarrow-chip gel-aero-red"], ["++O|]", "++", "span", "gel-hzarrow-chip gel-aero-orange"], ["++GL|]", "++", "span", "gel-hzarrow-chip gel-aero-gold"], ["++Y|]", "++", "span", "gel-hzarrow-chip gel-aero-yellow"], ["++L|]", "++", "span", "gel-hzarrow-chip gel-aero-lime"], ["++G|]", "++", "span", "gel-hzarrow-chip gel-aero-green"], ["++TU|]", "++", "span", "gel-hzarrow-chip gel-aero-turquoise"], ["++T|]", "++", "span", "gel-hzarrow-chip gel-aero-teal"], ["++C|]", "++", "span", "gel-hzarrow-chip gel-aero-cyan"], ["++B|]", "++", "span", "gel-hzarrow-chip gel-aero-blue"], ["++PR|]", "++", "span", "gel-hzarrow-chip gel-aero-purple"], ["++PK|]", "++", "span", "gel-hzarrow-chip gel-aero-pink"], ["++W|]", "++", "span", "gel-hzarrow-chip gel-aero-white"], ["++FG|]", "++", "span", "gel-hzarrow-chip gel-aero-fog"], ["++SL|]", "++", "span", "gel-hzarrow-chip gel-aero-slate"], ["++BK|]", "++", "span", "gel-hzarrow-chip gel-aero-black"], ["++R_]", "++", "span", "gel-hzcloud-chip gel-aero-red"], ["++O_]", "++", "span", "gel-hzcloud-chip gel-aero-orange"], ["++GL_]", "++", "span", "gel-hzcloud-chip gel-aero-gold"], ["++Y_]", "++", "span", "gel-hzcloud-chip gel-aero-yellow"], ["++L_]", "++", "span", "gel-hzcloud-chip gel-aero-lime"], ["++G_]", "++", "span", "gel-hzcloud-chip gel-aero-green"], ["++TU_]", "++", "span", "gel-hzcloud-chip gel-aero-turquoise"], ["++T_]", "++", "span", "gel-hzcloud-chip gel-aero-teal"], ["++C_]", "++", "span", "gel-hzcloud-chip gel-aero-cyan"], ["++B_]", "++", "span", "gel-hzcloud-chip gel-aero-blue"], ["++PR_]", "++", "span", "gel-hzcloud-chip gel-aero-purple"], ["++PK_]", "++", "span", "gel-hzcloud-chip gel-aero-pink"], ["++W_]", "++", "span", "gel-hzcloud-chip gel-aero-white"], ["++FG_]", "++", "span", "gel-hzcloud-chip gel-aero-fog"], ["++SL_]", "++", "span", "gel-hzcloud-chip gel-aero-slate"], ["++BK_]", "++", "span", "gel-hzcloud-chip gel-aero-black"], ["++R+]", "++", "span", "gel-hzzebra-chip gel-aero-red"], ["++O+]", "++", "span", "gel-hzzebra-chip gel-aero-orange"], ["++GL+]", "++", "span", "gel-hzzebra-chip gel-aero-gold"], ["++Y+]", "++", "span", "gel-hzzebra-chip gel-aero-yellow"], ["++L+]", "++", "span", "gel-hzzebra-chip gel-aero-lime"], ["++G+]", "++", "span", "gel-hzzebra-chip gel-aero-green"], ["++TU+]", "++", "span", "gel-hzzebra-chip gel-aero-turquoise"], ["++T+]", "++", "span", "gel-hzzebra-chip gel-aero-teal"], ["++C+]", "++", "span", "gel-hzzebra-chip gel-aero-cyan"], ["++B+]", "++", "span", "gel-hzzebra-chip gel-aero-blue"], ["++PR+]", "++", "span", "gel-hzzebra-chip gel-aero-purple"], ["++PK+]", "++", "span", "gel-hzzebra-chip gel-aero-pink"], ["++W+]", "++", "span", "gel-hzzebra-chip gel-aero-white"], ["++FG+]", "++", "span", "gel-hzzebra-chip gel-aero-fog"], ["++SL+]", "++", "span", "gel-hzzebra-chip gel-aero-slate"], ["++BK+]", "++", "span", "gel-hzzebra-chip gel-aero-black"], ["++R$]", "++", "span", "gel-hzdrops-chip gel-aero-red"], ["++O$]", "++", "span", "gel-hzdrops-chip gel-aero-orange"], ["++GL$]", "++", "span", "gel-hzdrops-chip gel-aero-gold"], ["++Y$]", "++", "span", "gel-hzdrops-chip gel-aero-yellow"], ["++L$]", "++", "span", "gel-hzdrops-chip gel-aero-lime"], ["++G$]", "++", "span", "gel-hzdrops-chip gel-aero-green"], ["++TU$]", "++", "span", "gel-hzdrops-chip gel-aero-turquoise"], ["++T$]", "++", "span", "gel-hzdrops-chip gel-aero-teal"], ["++C$]", "++", "span", "gel-hzdrops-chip gel-aero-cyan"], ["++B$]", "++", "span", "gel-hzdrops-chip gel-aero-blue"], ["++PR$]", "++", "span", "gel-hzdrops-chip gel-aero-purple"], ["++PK$]", "++", "span", "gel-hzdrops-chip gel-aero-pink"], ["++W$]", "++", "span", "gel-hzdrops-chip gel-aero-white"], ["++FG$]", "++", "span", "gel-hzdrops-chip gel-aero-fog"], ["++SL$]", "++", "span", "gel-hzdrops-chip gel-aero-slate"], ["++BK$]", "++", "span", "gel-hzdrops-chip gel-aero-black"], ["++R)]", "++", "span", "gel-hzoffset-chip gel-aero-red"], ["++O)]", "++", "span", "gel-hzoffset-chip gel-aero-orange"], ["++GL)]", "++", "span", "gel-hzoffset-chip gel-aero-gold"], ["++Y)]", "++", "span", "gel-hzoffset-chip gel-aero-yellow"], ["++L)]", "++", "span", "gel-hzoffset-chip gel-aero-lime"], ["++G)]", "++", "span", "gel-hzoffset-chip gel-aero-green"], ["++TU)]", "++", "span", "gel-hzoffset-chip gel-aero-turquoise"], ["++T)]", "++", "span", "gel-hzoffset-chip gel-aero-teal"], ["++C)]", "++", "span", "gel-hzoffset-chip gel-aero-cyan"], ["++B)]", "++", "span", "gel-hzoffset-chip gel-aero-blue"], ["++PR)]", "++", "span", "gel-hzoffset-chip gel-aero-purple"], ["++PK)]", "++", "span", "gel-hzoffset-chip gel-aero-pink"], ["++W)]", "++", "span", "gel-hzoffset-chip gel-aero-white"], ["++FG)]", "++", "span", "gel-hzoffset-chip gel-aero-fog"], ["++SL)]", "++", "span", "gel-hzoffset-chip gel-aero-slate"], ["++BK)]", "++", "span", "gel-hzoffset-chip gel-aero-black"], ["++R}]", "++", "span", "gel-hzchev-chip gel-aero-red"], ["++O}]", "++", "span", "gel-hzchev-chip gel-aero-orange"], ["++GL}]", "++", "span", "gel-hzchev-chip gel-aero-gold"], ["++Y}]", "++", "span", "gel-hzchev-chip gel-aero-yellow"], ["++L}]", "++", "span", "gel-hzchev-chip gel-aero-lime"], ["++G}]", "++", "span", "gel-hzchev-chip gel-aero-green"], ["++TU}]", "++", "span", "gel-hzchev-chip gel-aero-turquoise"], ["++T}]", "++", "span", "gel-hzchev-chip gel-aero-teal"], ["++C}]", "++", "span", "gel-hzchev-chip gel-aero-cyan"], ["++B}]", "++", "span", "gel-hzchev-chip gel-aero-blue"], ["++PR}]", "++", "span", "gel-hzchev-chip gel-aero-purple"], ["++PK}]", "++", "span", "gel-hzchev-chip gel-aero-pink"], ["++W}]", "++", "span", "gel-hzchev-chip gel-aero-white"], ["++FG}]", "++", "span", "gel-hzchev-chip gel-aero-fog"], ["++SL}]", "++", "span", "gel-hzchev-chip gel-aero-slate"], ["++BK}]", "++", "span", "gel-hzchev-chip gel-aero-black"], ["++R@]", "++", "span", "gel-hzpatch-chip gel-aero-red"], ["++O@]", "++", "span", "gel-hzpatch-chip gel-aero-orange"], ["++GL@]", "++", "span", "gel-hzpatch-chip gel-aero-gold"], ["++Y@]", "++", "span", "gel-hzpatch-chip gel-aero-yellow"], ["++L@]", "++", "span", "gel-hzpatch-chip gel-aero-lime"], ["++G@]", "++", "span", "gel-hzpatch-chip gel-aero-green"], ["++TU@]", "++", "span", "gel-hzpatch-chip gel-aero-turquoise"], ["++T@]", "++", "span", "gel-hzpatch-chip gel-aero-teal"], ["++C@]", "++", "span", "gel-hzpatch-chip gel-aero-cyan"], ["++B@]", "++", "span", "gel-hzpatch-chip gel-aero-blue"], ["++PR@]", "++", "span", "gel-hzpatch-chip gel-aero-purple"], ["++PK@]", "++", "span", "gel-hzpatch-chip gel-aero-pink"], ["++W@]", "++", "span", "gel-hzpatch-chip gel-aero-white"], ["++FG@]", "++", "span", "gel-hzpatch-chip gel-aero-fog"], ["++SL@]", "++", "span", "gel-hzpatch-chip gel-aero-slate"], ["++BK@]", "++", "span", "gel-hzpatch-chip gel-aero-black"], ["++R(]", "++", "span", "gel-hzmesh-chip gel-aero-red"], ["++O(]", "++", "span", "gel-hzmesh-chip gel-aero-orange"], ["++GL(]", "++", "span", "gel-hzmesh-chip gel-aero-gold"], ["++Y(]", "++", "span", "gel-hzmesh-chip gel-aero-yellow"], ["++L(]", "++", "span", "gel-hzmesh-chip gel-aero-lime"], ["++G(]", "++", "span", "gel-hzmesh-chip gel-aero-green"], ["++TU(]", "++", "span", "gel-hzmesh-chip gel-aero-turquoise"], ["++T(]", "++", "span", "gel-hzmesh-chip gel-aero-teal"], ["++C(]", "++", "span", "gel-hzmesh-chip gel-aero-cyan"], ["++B(]", "++", "span", "gel-hzmesh-chip gel-aero-blue"], ["++PR(]", "++", "span", "gel-hzmesh-chip gel-aero-purple"], ["++PK(]", "++", "span", "gel-hzmesh-chip gel-aero-pink"], ["++W(]", "++", "span", "gel-hzmesh-chip gel-aero-white"], ["++FG(]", "++", "span", "gel-hzmesh-chip gel-aero-fog"], ["++SL(]", "++", "span", "gel-hzmesh-chip gel-aero-slate"], ["++BK(]", "++", "span", "gel-hzmesh-chip gel-aero-black"], ["++R&]", "++", "span", "gel-hwshine-chip gel-aero-red"], ["++O&]", "++", "span", "gel-hwshine-chip gel-aero-orange"], ["++GL&]", "++", "span", "gel-hwshine-chip gel-aero-gold"], ["++Y&]", "++", "span", "gel-hwshine-chip gel-aero-yellow"], ["++L&]", "++", "span", "gel-hwshine-chip gel-aero-lime"], ["++G&]", "++", "span", "gel-hwshine-chip gel-aero-green"], ["++TU&]", "++", "span", "gel-hwshine-chip gel-aero-turquoise"], ["++T&]", "++", "span", "gel-hwshine-chip gel-aero-teal"], ["++C&]", "++", "span", "gel-hwshine-chip gel-aero-cyan"], ["++B&]", "++", "span", "gel-hwshine-chip gel-aero-blue"], ["++PR&]", "++", "span", "gel-hwshine-chip gel-aero-purple"], ["++PK&]", "++", "span", "gel-hwshine-chip gel-aero-pink"], ["++W&]", "++", "span", "gel-hwshine-chip gel-aero-white"], ["++FG&]", "++", "span", "gel-hwshine-chip gel-aero-fog"], ["++SL&]", "++", "span", "gel-hwshine-chip gel-aero-slate"], ["++BK&]", "++", "span", "gel-hwshine-chip gel-aero-black"], ["++R\"]", "++", "span", "gel-hwlow-chip gel-aero-red"], ["++O\"]", "++", "span", "gel-hwlow-chip gel-aero-orange"], ["++GL\"]", "++", "span", "gel-hwlow-chip gel-aero-gold"], ["++Y\"]", "++", "span", "gel-hwlow-chip gel-aero-yellow"], ["++L\"]", "++", "span", "gel-hwlow-chip gel-aero-lime"], ["++G\"]", "++", "span", "gel-hwlow-chip gel-aero-green"], ["++TU\"]", "++", "span", "gel-hwlow-chip gel-aero-turquoise"], ["++T\"]", "++", "span", "gel-hwlow-chip gel-aero-teal"], ["++C\"]", "++", "span", "gel-hwlow-chip gel-aero-cyan"], ["++B\"]", "++", "span", "gel-hwlow-chip gel-aero-blue"], ["++PR\"]", "++", "span", "gel-hwlow-chip gel-aero-purple"], ["++PK\"]", "++", "span", "gel-hwlow-chip gel-aero-pink"], ["++W\"]", "++", "span", "gel-hwlow-chip gel-aero-white"], ["++FG\"]", "++", "span", "gel-hwlow-chip gel-aero-fog"], ["++SL\"]", "++", "span", "gel-hwlow-chip gel-aero-slate"], ["++BK\"]", "++", "span", "gel-hwlow-chip gel-aero-black"], ["++R']", "++", "span", "gel-hwrim-chip gel-aero-red"], ["++O']", "++", "span", "gel-hwrim-chip gel-aero-orange"], ["++GL']", "++", "span", "gel-hwrim-chip gel-aero-gold"], ["++Y']", "++", "span", "gel-hwrim-chip gel-aero-yellow"], ["++L']", "++", "span", "gel-hwrim-chip gel-aero-lime"], ["++G']", "++", "span", "gel-hwrim-chip gel-aero-green"], ["++TU']", "++", "span", "gel-hwrim-chip gel-aero-turquoise"], ["++T']", "++", "span", "gel-hwrim-chip gel-aero-teal"], ["++C']", "++", "span", "gel-hwrim-chip gel-aero-cyan"], ["++B']", "++", "span", "gel-hwrim-chip gel-aero-blue"], ["++PR']", "++", "span", "gel-hwrim-chip gel-aero-purple"], ["++PK']", "++", "span", "gel-hwrim-chip gel-aero-pink"], ["++W']", "++", "span", "gel-hwrim-chip gel-aero-white"], ["++FG']", "++", "span", "gel-hwrim-chip gel-aero-fog"], ["++SL']", "++", "span", "gel-hwrim-chip gel-aero-slate"], ["++BK']", "++", "span", "gel-hwrim-chip gel-aero-black"], ["++R{]", "++", "span", "gel-hwtab-chip gel-aero-red"], ["++O{]", "++", "span", "gel-hwtab-chip gel-aero-orange"], ["++GL{]", "++", "span", "gel-hwtab-chip gel-aero-gold"], ["++Y{]", "++", "span", "gel-hwtab-chip gel-aero-yellow"], ["++L{]", "++", "span", "gel-hwtab-chip gel-aero-lime"], ["++G{]", "++", "span", "gel-hwtab-chip gel-aero-green"], ["++TU{]", "++", "span", "gel-hwtab-chip gel-aero-turquoise"], ["++T{]", "++", "span", "gel-hwtab-chip gel-aero-teal"], ["++C{]", "++", "span", "gel-hwtab-chip gel-aero-cyan"], ["++B{]", "++", "span", "gel-hwtab-chip gel-aero-blue"], ["++PR{]", "++", "span", "gel-hwtab-chip gel-aero-purple"], ["++PK{]", "++", "span", "gel-hwtab-chip gel-aero-pink"], ["++W{]", "++", "span", "gel-hwtab-chip gel-aero-white"], ["++FG{]", "++", "span", "gel-hwtab-chip gel-aero-fog"], ["++SL{]", "++", "span", "gel-hwtab-chip gel-aero-slate"], ["++BK{]", "++", "span", "gel-hwtab-chip gel-aero-black"], ["++R1]", "++", "span", "gel-hwsplit-chip gel-aero-red"], ["++O1]", "++", "span", "gel-hwsplit-chip gel-aero-orange"], ["++GL1]", "++", "span", "gel-hwsplit-chip gel-aero-gold"], ["++Y1]", "++", "span", "gel-hwsplit-chip gel-aero-yellow"], ["++L1]", "++", "span", "gel-hwsplit-chip gel-aero-lime"], ["++G1]", "++", "span", "gel-hwsplit-chip gel-aero-green"], ["++TU1]", "++", "span", "gel-hwsplit-chip gel-aero-turquoise"], ["++T1]", "++", "span", "gel-hwsplit-chip gel-aero-teal"], ["++C1]", "++", "span", "gel-hwsplit-chip gel-aero-cyan"], ["++B1]", "++", "span", "gel-hwsplit-chip gel-aero-blue"], ["++PR1]", "++", "span", "gel-hwsplit-chip gel-aero-purple"], ["++PK1]", "++", "span", "gel-hwsplit-chip gel-aero-pink"], ["++W1]", "++", "span", "gel-hwsplit-chip gel-aero-white"], ["++FG1]", "++", "span", "gel-hwsplit-chip gel-aero-fog"], ["++SL1]", "++", "span", "gel-hwsplit-chip gel-aero-slate"], ["++BK1]", "++", "span", "gel-hwsplit-chip gel-aero-black"], ["++R2]", "++", "span", "gel-hwbead-chip gel-aero-red"], ["++O2]", "++", "span", "gel-hwbead-chip gel-aero-orange"], ["++GL2]", "++", "span", "gel-hwbead-chip gel-aero-gold"], ["++Y2]", "++", "span", "gel-hwbead-chip gel-aero-yellow"], ["++L2]", "++", "span", "gel-hwbead-chip gel-aero-lime"], ["++G2]", "++", "span", "gel-hwbead-chip gel-aero-green"], ["++TU2]", "++", "span", "gel-hwbead-chip gel-aero-turquoise"], ["++T2]", "++", "span", "gel-hwbead-chip gel-aero-teal"], ["++C2]", "++", "span", "gel-hwbead-chip gel-aero-cyan"], ["++B2]", "++", "span", "gel-hwbead-chip gel-aero-blue"], ["++PR2]", "++", "span", "gel-hwbead-chip gel-aero-purple"], ["++PK2]", "++", "span", "gel-hwbead-chip gel-aero-pink"], ["++W2]", "++", "span", "gel-hwbead-chip gel-aero-white"], ["++FG2]", "++", "span", "gel-hwbead-chip gel-aero-fog"], ["++SL2]", "++", "span", "gel-hwbead-chip gel-aero-slate"], ["++BK2]", "++", "span", "gel-hwbead-chip gel-aero-black"], ["++R3]", "++", "span", "gel-hwsweep-chip gel-aero-red"], ["++O3]", "++", "span", "gel-hwsweep-chip gel-aero-orange"], ["++GL3]", "++", "span", "gel-hwsweep-chip gel-aero-gold"], ["++Y3]", "++", "span", "gel-hwsweep-chip gel-aero-yellow"], ["++L3]", "++", "span", "gel-hwsweep-chip gel-aero-lime"], ["++G3]", "++", "span", "gel-hwsweep-chip gel-aero-green"], ["++TU3]", "++", "span", "gel-hwsweep-chip gel-aero-turquoise"], ["++T3]", "++", "span", "gel-hwsweep-chip gel-aero-teal"], ["++C3]", "++", "span", "gel-hwsweep-chip gel-aero-cyan"], ["++B3]", "++", "span", "gel-hwsweep-chip gel-aero-blue"], ["++PR3]", "++", "span", "gel-hwsweep-chip gel-aero-purple"], ["++PK3]", "++", "span", "gel-hwsweep-chip gel-aero-pink"], ["++W3]", "++", "span", "gel-hwsweep-chip gel-aero-white"], ["++FG3]", "++", "span", "gel-hwsweep-chip gel-aero-fog"], ["++SL3]", "++", "span", "gel-hwsweep-chip gel-aero-slate"], ["++BK3]", "++", "span", "gel-hwsweep-chip gel-aero-black"], ["++R4]", "++", "span", "gel-hwmirror-chip gel-aero-red"], ["++O4]", "++", "span", "gel-hwmirror-chip gel-aero-orange"], ["++GL4]", "++", "span", "gel-hwmirror-chip gel-aero-gold"], ["++Y4]", "++", "span", "gel-hwmirror-chip gel-aero-yellow"], ["++L4]", "++", "span", "gel-hwmirror-chip gel-aero-lime"], ["++G4]", "++", "span", "gel-hwmirror-chip gel-aero-green"], ["++TU4]", "++", "span", "gel-hwmirror-chip gel-aero-turquoise"], ["++T4]", "++", "span", "gel-hwmirror-chip gel-aero-teal"], ["++C4]", "++", "span", "gel-hwmirror-chip gel-aero-cyan"], ["++B4]", "++", "span", "gel-hwmirror-chip gel-aero-blue"], ["++PR4]", "++", "span", "gel-hwmirror-chip gel-aero-purple"], ["++PK4]", "++", "span", "gel-hwmirror-chip gel-aero-pink"], ["++W4]", "++", "span", "gel-hwmirror-chip gel-aero-white"], ["++FG4]", "++", "span", "gel-hwmirror-chip gel-aero-fog"], ["++SL4]", "++", "span", "gel-hwmirror-chip gel-aero-slate"], ["++BK4]", "++", "span", "gel-hwmirror-chip gel-aero-black"], ["++R5]", "++", "span", "gel-hwpearl-chip gel-aero-red"], ["++O5]", "++", "span", "gel-hwpearl-chip gel-aero-orange"], ["++GL5]", "++", "span", "gel-hwpearl-chip gel-aero-gold"], ["++Y5]", "++", "span", "gel-hwpearl-chip gel-aero-yellow"], ["++L5]", "++", "span", "gel-hwpearl-chip gel-aero-lime"], ["++G5]", "++", "span", "gel-hwpearl-chip gel-aero-green"], ["++TU5]", "++", "span", "gel-hwpearl-chip gel-aero-turquoise"], ["++T5]", "++", "span", "gel-hwpearl-chip gel-aero-teal"], ["++C5]", "++", "span", "gel-hwpearl-chip gel-aero-cyan"], ["++B5]", "++", "span", "gel-hwpearl-chip gel-aero-blue"], ["++PR5]", "++", "span", "gel-hwpearl-chip gel-aero-purple"], ["++PK5]", "++", "span", "gel-hwpearl-chip gel-aero-pink"], ["++W5]", "++", "span", "gel-hwpearl-chip gel-aero-white"], ["++FG5]", "++", "span", "gel-hwpearl-chip gel-aero-fog"], ["++SL5]", "++", "span", "gel-hwpearl-chip gel-aero-slate"], ["++BK5]", "++", "span", "gel-hwpearl-chip gel-aero-black"], ["++R6]", "++", "span", "gel-hwpin-chip gel-aero-red"], ["++O6]", "++", "span", "gel-hwpin-chip gel-aero-orange"], ["++GL6]", "++", "span", "gel-hwpin-chip gel-aero-gold"], ["++Y6]", "++", "span", "gel-hwpin-chip gel-aero-yellow"], ["++L6]", "++", "span", "gel-hwpin-chip gel-aero-lime"], ["++G6]", "++", "span", "gel-hwpin-chip gel-aero-green"], ["++TU6]", "++", "span", "gel-hwpin-chip gel-aero-turquoise"], ["++T6]", "++", "span", "gel-hwpin-chip gel-aero-teal"], ["++C6]", "++", "span", "gel-hwpin-chip gel-aero-cyan"], ["++B6]", "++", "span", "gel-hwpin-chip gel-aero-blue"], ["++PR6]", "++", "span", "gel-hwpin-chip gel-aero-purple"], ["++PK6]", "++", "span", "gel-hwpin-chip gel-aero-pink"], ["++W6]", "++", "span", "gel-hwpin-chip gel-aero-white"], ["++FG6]", "++", "span", "gel-hwpin-chip gel-aero-fog"], ["++SL6]", "++", "span", "gel-hwpin-chip gel-aero-slate"], ["++BK6]", "++", "span", "gel-hwpin-chip gel-aero-black"], ["++R7]", "++", "span", "gel-hwcap-chip gel-aero-red"], ["++O7]", "++", "span", "gel-hwcap-chip gel-aero-orange"], ["++GL7]", "++", "span", "gel-hwcap-chip gel-aero-gold"], ["++Y7]", "++", "span", "gel-hwcap-chip gel-aero-yellow"], ["++L7]", "++", "span", "gel-hwcap-chip gel-aero-lime"], ["++G7]", "++", "span", "gel-hwcap-chip gel-aero-green"], ["++TU7]", "++", "span", "gel-hwcap-chip gel-aero-turquoise"], ["++T7]", "++", "span", "gel-hwcap-chip gel-aero-teal"], ["++C7]", "++", "span", "gel-hwcap-chip gel-aero-cyan"], ["++B7]", "++", "span", "gel-hwcap-chip gel-aero-blue"], ["++PR7]", "++", "span", "gel-hwcap-chip gel-aero-purple"], ["++PK7]", "++", "span", "gel-hwcap-chip gel-aero-pink"], ["++W7]", "++", "span", "gel-hwcap-chip gel-aero-white"], ["++FG7]", "++", "span", "gel-hwcap-chip gel-aero-fog"], ["++SL7]", "++", "span", "gel-hwcap-chip gel-aero-slate"], ["++BK7]", "++", "span", "gel-hwcap-chip gel-aero-black"], ["++R8]", "++", "span", "gel-hwtide-chip gel-aero-red"], ["++O8]", "++", "span", "gel-hwtide-chip gel-aero-orange"], ["++GL8]", "++", "span", "gel-hwtide-chip gel-aero-gold"], ["++Y8]", "++", "span", "gel-hwtide-chip gel-aero-yellow"], ["++L8]", "++", "span", "gel-hwtide-chip gel-aero-lime"], ["++G8]", "++", "span", "gel-hwtide-chip gel-aero-green"], ["++TU8]", "++", "span", "gel-hwtide-chip gel-aero-turquoise"], ["++T8]", "++", "span", "gel-hwtide-chip gel-aero-teal"], ["++C8]", "++", "span", "gel-hwtide-chip gel-aero-cyan"], ["++B8]", "++", "span", "gel-hwtide-chip gel-aero-blue"], ["++PR8]", "++", "span", "gel-hwtide-chip gel-aero-purple"], ["++PK8]", "++", "span", "gel-hwtide-chip gel-aero-pink"], ["++W8]", "++", "span", "gel-hwtide-chip gel-aero-white"], ["++FG8]", "++", "span", "gel-hwtide-chip gel-aero-fog"], ["++SL8]", "++", "span", "gel-hwtide-chip gel-aero-slate"], ["++BK8]", "++", "span", "gel-hwtide-chip gel-aero-black"], ["++R9]", "++", "span", "gel-hwfrost-chip gel-aero-red"], ["++O9]", "++", "span", "gel-hwfrost-chip gel-aero-orange"], ["++GL9]", "++", "span", "gel-hwfrost-chip gel-aero-gold"], ["++Y9]", "++", "span", "gel-hwfrost-chip gel-aero-yellow"], ["++L9]", "++", "span", "gel-hwfrost-chip gel-aero-lime"], ["++G9]", "++", "span", "gel-hwfrost-chip gel-aero-green"], ["++TU9]", "++", "span", "gel-hwfrost-chip gel-aero-turquoise"], ["++T9]", "++", "span", "gel-hwfrost-chip gel-aero-teal"], ["++C9]", "++", "span", "gel-hwfrost-chip gel-aero-cyan"], ["++B9]", "++", "span", "gel-hwfrost-chip gel-aero-blue"], ["++PR9]", "++", "span", "gel-hwfrost-chip gel-aero-purple"], ["++PK9]", "++", "span", "gel-hwfrost-chip gel-aero-pink"], ["++W9]", "++", "span", "gel-hwfrost-chip gel-aero-white"], ["++FG9]", "++", "span", "gel-hwfrost-chip gel-aero-fog"], ["++SL9]", "++", "span", "gel-hwfrost-chip gel-aero-slate"], ["++BK9]", "++", "span", "gel-hwfrost-chip gel-aero-black"], ["++R0]", "++", "span", "gel-hwspot-chip gel-aero-red"], ["++O0]", "++", "span", "gel-hwspot-chip gel-aero-orange"], ["++GL0]", "++", "span", "gel-hwspot-chip gel-aero-gold"], ["++Y0]", "++", "span", "gel-hwspot-chip gel-aero-yellow"], ["++L0]", "++", "span", "gel-hwspot-chip gel-aero-lime"], ["++G0]", "++", "span", "gel-hwspot-chip gel-aero-green"], ["++TU0]", "++", "span", "gel-hwspot-chip gel-aero-turquoise"], ["++T0]", "++", "span", "gel-hwspot-chip gel-aero-teal"], ["++C0]", "++", "span", "gel-hwspot-chip gel-aero-cyan"], ["++B0]", "++", "span", "gel-hwspot-chip gel-aero-blue"], ["++PR0]", "++", "span", "gel-hwspot-chip gel-aero-purple"], ["++PK0]", "++", "span", "gel-hwspot-chip gel-aero-pink"], ["++W0]", "++", "span", "gel-hwspot-chip gel-aero-white"], ["++FG0]", "++", "span", "gel-hwspot-chip gel-aero-fog"], ["++SL0]", "++", "span", "gel-hwspot-chip gel-aero-slate"], ["++BK0]", "++", "span", "gel-hwspot-chip gel-aero-black"], ["++R[]", "++", "span", "gel-hwrib-chip gel-aero-red"], ["++O[]", "++", "span", "gel-hwrib-chip gel-aero-orange"], ["++GL[]", "++", "span", "gel-hwrib-chip gel-aero-gold"], ["++Y[]", "++", "span", "gel-hwrib-chip gel-aero-yellow"], ["++L[]", "++", "span", "gel-hwrib-chip gel-aero-lime"], ["++G[]", "++", "span", "gel-hwrib-chip gel-aero-green"], ["++TU[]", "++", "span", "gel-hwrib-chip gel-aero-turquoise"], ["++T[]", "++", "span", "gel-hwrib-chip gel-aero-teal"], ["++C[]", "++", "span", "gel-hwrib-chip gel-aero-cyan"], ["++B[]", "++", "span", "gel-hwrib-chip gel-aero-blue"], ["++PR[]", "++", "span", "gel-hwrib-chip gel-aero-purple"], ["++PK[]", "++", "span", "gel-hwrib-chip gel-aero-pink"], ["++W[]", "++", "span", "gel-hwrib-chip gel-aero-white"], ["++FG[]", "++", "span", "gel-hwrib-chip gel-aero-fog"], ["++SL[]", "++", "span", "gel-hwrib-chip gel-aero-slate"], ["++BK[]", "++", "span", "gel-hwrib-chip gel-aero-black"], ["++R=)", "++", "span", "gel-hvbar-chip gel-aero-red"], ["++O=)", "++", "span", "gel-hvbar-chip gel-aero-orange"], ["++GL=)", "++", "span", "gel-hvbar-chip gel-aero-gold"], ["++Y=)", "++", "span", "gel-hvbar-chip gel-aero-yellow"], ["++L=)", "++", "span", "gel-hvbar-chip gel-aero-lime"], ["++G=)", "++", "span", "gel-hvbar-chip gel-aero-green"], ["++TU=)", "++", "span", "gel-hvbar-chip gel-aero-turquoise"], ["++T=)", "++", "span", "gel-hvbar-chip gel-aero-teal"], ["++C=)", "++", "span", "gel-hvbar-chip gel-aero-cyan"], ["++B=)", "++", "span", "gel-hvbar-chip gel-aero-blue"], ["++PR=)", "++", "span", "gel-hvbar-chip gel-aero-purple"], ["++PK=)", "++", "span", "gel-hvbar-chip gel-aero-pink"], ["++W=)", "++", "span", "gel-hvbar-chip gel-aero-white"], ["++FG=)", "++", "span", "gel-hvbar-chip gel-aero-fog"], ["++SL=)", "++", "span", "gel-hvbar-chip gel-aero-slate"], ["++BK=)", "++", "span", "gel-hvbar-chip gel-aero-black"], ["++R~)", "++", "span", "gel-hvdome-chip gel-aero-red"], ["++O~)", "++", "span", "gel-hvdome-chip gel-aero-orange"], ["++GL~)", "++", "span", "gel-hvdome-chip gel-aero-gold"], ["++Y~)", "++", "span", "gel-hvdome-chip gel-aero-yellow"], ["++L~)", "++", "span", "gel-hvdome-chip gel-aero-lime"], ["++G~)", "++", "span", "gel-hvdome-chip gel-aero-green"], ["++TU~)", "++", "span", "gel-hvdome-chip gel-aero-turquoise"], ["++T~)", "++", "span", "gel-hvdome-chip gel-aero-teal"], ["++C~)", "++", "span", "gel-hvdome-chip gel-aero-cyan"], ["++B~)", "++", "span", "gel-hvdome-chip gel-aero-blue"], ["++PR~)", "++", "span", "gel-hvdome-chip gel-aero-purple"], ["++PK~)", "++", "span", "gel-hvdome-chip gel-aero-pink"], ["++W~)", "++", "span", "gel-hvdome-chip gel-aero-white"], ["++FG~)", "++", "span", "gel-hvdome-chip gel-aero-fog"], ["++SL~)", "++", "span", "gel-hvdome-chip gel-aero-slate"], ["++BK~)", "++", "span", "gel-hvdome-chip gel-aero-black"], ["++R^)", "++", "span", "gel-hvring-chip gel-aero-red"], ["++O^)", "++", "span", "gel-hvring-chip gel-aero-orange"], ["++GL^)", "++", "span", "gel-hvring-chip gel-aero-gold"], ["++Y^)", "++", "span", "gel-hvring-chip gel-aero-yellow"], ["++L^)", "++", "span", "gel-hvring-chip gel-aero-lime"], ["++G^)", "++", "span", "gel-hvring-chip gel-aero-green"], ["++TU^)", "++", "span", "gel-hvring-chip gel-aero-turquoise"], ["++T^)", "++", "span", "gel-hvring-chip gel-aero-teal"], ["++C^)", "++", "span", "gel-hvring-chip gel-aero-cyan"], ["++B^)", "++", "span", "gel-hvring-chip gel-aero-blue"], ["++PR^)", "++", "span", "gel-hvring-chip gel-aero-purple"], ["++PK^)", "++", "span", "gel-hvring-chip gel-aero-pink"], ["++W^)", "++", "span", "gel-hvring-chip gel-aero-white"], ["++FG^)", "++", "span", "gel-hvring-chip gel-aero-fog"], ["++SL^)", "++", "span", "gel-hvring-chip gel-aero-slate"], ["++BK^)", "++", "span", "gel-hvring-chip gel-aero-black"], ["++R!)", "++", "span", "gel-hvglint-chip gel-aero-red"], ["++O!)", "++", "span", "gel-hvglint-chip gel-aero-orange"], ["++GL!)", "++", "span", "gel-hvglint-chip gel-aero-gold"], ["++Y!)", "++", "span", "gel-hvglint-chip gel-aero-yellow"], ["++L!)", "++", "span", "gel-hvglint-chip gel-aero-lime"], ["++G!)", "++", "span", "gel-hvglint-chip gel-aero-green"], ["++TU!)", "++", "span", "gel-hvglint-chip gel-aero-turquoise"], ["++T!)", "++", "span", "gel-hvglint-chip gel-aero-teal"], ["++C!)", "++", "span", "gel-hvglint-chip gel-aero-cyan"], ["++B!)", "++", "span", "gel-hvglint-chip gel-aero-blue"], ["++PR!)", "++", "span", "gel-hvglint-chip gel-aero-purple"], ["++PK!)", "++", "span", "gel-hvglint-chip gel-aero-pink"], ["++W!)", "++", "span", "gel-hvglint-chip gel-aero-white"], ["++FG!)", "++", "span", "gel-hvglint-chip gel-aero-fog"], ["++SL!)", "++", "span", "gel-hvglint-chip gel-aero-slate"], ["++BK!)", "++", "span", "gel-hvglint-chip gel-aero-black"], ["++R%)", "++", "span", "gel-hvbevel-chip gel-aero-red"], ["++O%)", "++", "span", "gel-hvbevel-chip gel-aero-orange"], ["++GL%)", "++", "span", "gel-hvbevel-chip gel-aero-gold"], ["++Y%)", "++", "span", "gel-hvbevel-chip gel-aero-yellow"], ["++L%)", "++", "span", "gel-hvbevel-chip gel-aero-lime"], ["++G%)", "++", "span", "gel-hvbevel-chip gel-aero-green"], ["++TU%)", "++", "span", "gel-hvbevel-chip gel-aero-turquoise"], ["++T%)", "++", "span", "gel-hvbevel-chip gel-aero-teal"], ["++C%)", "++", "span", "gel-hvbevel-chip gel-aero-cyan"], ["++B%)", "++", "span", "gel-hvbevel-chip gel-aero-blue"], ["++PR%)", "++", "span", "gel-hvbevel-chip gel-aero-purple"], ["++PK%)", "++", "span", "gel-hvbevel-chip gel-aero-pink"], ["++W%)", "++", "span", "gel-hvbevel-chip gel-aero-white"], ["++FG%)", "++", "span", "gel-hvbevel-chip gel-aero-fog"], ["++SL%)", "++", "span", "gel-hvbevel-chip gel-aero-slate"], ["++BK%)", "++", "span", "gel-hvbevel-chip gel-aero-black"], ["++R?)", "++", "span", "gel-hvunder-chip gel-aero-red"], ["++O?)", "++", "span", "gel-hvunder-chip gel-aero-orange"], ["++GL?)", "++", "span", "gel-hvunder-chip gel-aero-gold"], ["++Y?)", "++", "span", "gel-hvunder-chip gel-aero-yellow"], ["++L?)", "++", "span", "gel-hvunder-chip gel-aero-lime"], ["++G?)", "++", "span", "gel-hvunder-chip gel-aero-green"], ["++TU?)", "++", "span", "gel-hvunder-chip gel-aero-turquoise"], ["++T?)", "++", "span", "gel-hvunder-chip gel-aero-teal"], ["++C?)", "++", "span", "gel-hvunder-chip gel-aero-cyan"], ["++B?)", "++", "span", "gel-hvunder-chip gel-aero-blue"], ["++PR?)", "++", "span", "gel-hvunder-chip gel-aero-purple"], ["++PK?)", "++", "span", "gel-hvunder-chip gel-aero-pink"], ["++W?)", "++", "span", "gel-hvunder-chip gel-aero-white"], ["++FG?)", "++", "span", "gel-hvunder-chip gel-aero-fog"], ["++SL?)", "++", "span", "gel-hvunder-chip gel-aero-slate"], ["++BK?)", "++", "span", "gel-hvunder-chip gel-aero-black"], ["++R*)", "++", "span", "gel-hvhalo-chip gel-aero-red"], ["++O*)", "++", "span", "gel-hvhalo-chip gel-aero-orange"], ["++GL*)", "++", "span", "gel-hvhalo-chip gel-aero-gold"], ["++Y*)", "++", "span", "gel-hvhalo-chip gel-aero-yellow"], ["++L*)", "++", "span", "gel-hvhalo-chip gel-aero-lime"], ["++G*)", "++", "span", "gel-hvhalo-chip gel-aero-green"], ["++TU*)", "++", "span", "gel-hvhalo-chip gel-aero-turquoise"], ["++T*)", "++", "span", "gel-hvhalo-chip gel-aero-teal"], ["++C*)", "++", "span", "gel-hvhalo-chip gel-aero-cyan"], ["++B*)", "++", "span", "gel-hvhalo-chip gel-aero-blue"], ["++PR*)", "++", "span", "gel-hvhalo-chip gel-aero-purple"], ["++PK*)", "++", "span", "gel-hvhalo-chip gel-aero-pink"], ["++W*)", "++", "span", "gel-hvhalo-chip gel-aero-white"], ["++FG*)", "++", "span", "gel-hvhalo-chip gel-aero-fog"], ["++SL*)", "++", "span", "gel-hvhalo-chip gel-aero-slate"], ["++BK*)", "++", "span", "gel-hvhalo-chip gel-aero-black"], ["++R#)", "++", "span", "gel-hvbubble-chip gel-aero-red"], ["++O#)", "++", "span", "gel-hvbubble-chip gel-aero-orange"], ["++GL#)", "++", "span", "gel-hvbubble-chip gel-aero-gold"], ["++Y#)", "++", "span", "gel-hvbubble-chip gel-aero-yellow"], ["++L#)", "++", "span", "gel-hvbubble-chip gel-aero-lime"], ["++G#)", "++", "span", "gel-hvbubble-chip gel-aero-green"], ["++TU#)", "++", "span", "gel-hvbubble-chip gel-aero-turquoise"], ["++T#)", "++", "span", "gel-hvbubble-chip gel-aero-teal"], ["++C#)", "++", "span", "gel-hvbubble-chip gel-aero-cyan"], ["++B#)", "++", "span", "gel-hvbubble-chip gel-aero-blue"], ["++PR#)", "++", "span", "gel-hvbubble-chip gel-aero-purple"], ["++PK#)", "++", "span", "gel-hvbubble-chip gel-aero-pink"], ["++W#)", "++", "span", "gel-hvbubble-chip gel-aero-white"], ["++FG#)", "++", "span", "gel-hvbubble-chip gel-aero-fog"], ["++SL#)", "++", "span", "gel-hvbubble-chip gel-aero-slate"], ["++BK#)", "++", "span", "gel-hvbubble-chip gel-aero-black"], ["++R-)", "++", "span", "gel-hvflag-chip gel-aero-red"], ["++O-)", "++", "span", "gel-hvflag-chip gel-aero-orange"], ["++GL-)", "++", "span", "gel-hvflag-chip gel-aero-gold"], ["++Y-)", "++", "span", "gel-hvflag-chip gel-aero-yellow"], ["++L-)", "++", "span", "gel-hvflag-chip gel-aero-lime"], ["++G-)", "++", "span", "gel-hvflag-chip gel-aero-green"], ["++TU-)", "++", "span", "gel-hvflag-chip gel-aero-turquoise"], ["++T-)", "++", "span", "gel-hvflag-chip gel-aero-teal"], ["++C-)", "++", "span", "gel-hvflag-chip gel-aero-cyan"], ["++B-)", "++", "span", "gel-hvflag-chip gel-aero-blue"], ["++PR-)", "++", "span", "gel-hvflag-chip gel-aero-purple"], ["++PK-)", "++", "span", "gel-hvflag-chip gel-aero-pink"], ["++W-)", "++", "span", "gel-hvflag-chip gel-aero-white"], ["++FG-)", "++", "span", "gel-hvflag-chip gel-aero-fog"], ["++SL-)", "++", "span", "gel-hvflag-chip gel-aero-slate"], ["++BK-)", "++", "span", "gel-hvflag-chip gel-aero-black"], ["++R/)", "++", "span", "gel-hvcard-chip gel-aero-red"], ["++O/)", "++", "span", "gel-hvcard-chip gel-aero-orange"], ["++GL/)", "++", "span", "gel-hvcard-chip gel-aero-gold"], ["++Y/)", "++", "span", "gel-hvcard-chip gel-aero-yellow"], ["++L/)", "++", "span", "gel-hvcard-chip gel-aero-lime"], ["++G/)", "++", "span", "gel-hvcard-chip gel-aero-green"], ["++TU/)", "++", "span", "gel-hvcard-chip gel-aero-turquoise"], ["++T/)", "++", "span", "gel-hvcard-chip gel-aero-teal"], ["++C/)", "++", "span", "gel-hvcard-chip gel-aero-cyan"], ["++B/)", "++", "span", "gel-hvcard-chip gel-aero-blue"], ["++PR/)", "++", "span", "gel-hvcard-chip gel-aero-purple"], ["++PK/)", "++", "span", "gel-hvcard-chip gel-aero-pink"], ["++W/)", "++", "span", "gel-hvcard-chip gel-aero-white"], ["++FG/)", "++", "span", "gel-hvcard-chip gel-aero-fog"], ["++SL/)", "++", "span", "gel-hvcard-chip gel-aero-slate"], ["++BK/)", "++", "span", "gel-hvcard-chip gel-aero-black"], ["++R:)", "++", "span", "gel-hvdots-chip gel-aero-red"], ["++O:)", "++", "span", "gel-hvdots-chip gel-aero-orange"], ["++GL:)", "++", "span", "gel-hvdots-chip gel-aero-gold"], ["++Y:)", "++", "span", "gel-hvdots-chip gel-aero-yellow"], ["++L:)", "++", "span", "gel-hvdots-chip gel-aero-lime"], ["++G:)", "++", "span", "gel-hvdots-chip gel-aero-green"], ["++TU:)", "++", "span", "gel-hvdots-chip gel-aero-turquoise"], ["++T:)", "++", "span", "gel-hvdots-chip gel-aero-teal"], ["++C:)", "++", "span", "gel-hvdots-chip gel-aero-cyan"], ["++B:)", "++", "span", "gel-hvdots-chip gel-aero-blue"], ["++PR:)", "++", "span", "gel-hvdots-chip gel-aero-purple"], ["++PK:)", "++", "span", "gel-hvdots-chip gel-aero-pink"], ["++W:)", "++", "span", "gel-hvdots-chip gel-aero-white"], ["++FG:)", "++", "span", "gel-hvdots-chip gel-aero-fog"], ["++SL:)", "++", "span", "gel-hvdots-chip gel-aero-slate"], ["++BK:)", "++", "span", "gel-hvdots-chip gel-aero-black"], ["++R.)", "++", "span", "gel-hvfade-chip gel-aero-red"], ["++O.)", "++", "span", "gel-hvfade-chip gel-aero-orange"], ["++GL.)", "++", "span", "gel-hvfade-chip gel-aero-gold"], ["++Y.)", "++", "span", "gel-hvfade-chip gel-aero-yellow"], ["++L.)", "++", "span", "gel-hvfade-chip gel-aero-lime"], ["++G.)", "++", "span", "gel-hvfade-chip gel-aero-green"], ["++TU.)", "++", "span", "gel-hvfade-chip gel-aero-turquoise"], ["++T.)", "++", "span", "gel-hvfade-chip gel-aero-teal"], ["++C.)", "++", "span", "gel-hvfade-chip gel-aero-cyan"], ["++B.)", "++", "span", "gel-hvfade-chip gel-aero-blue"], ["++PR.)", "++", "span", "gel-hvfade-chip gel-aero-purple"], ["++PK.)", "++", "span", "gel-hvfade-chip gel-aero-pink"], ["++W.)", "++", "span", "gel-hvfade-chip gel-aero-white"], ["++FG.)", "++", "span", "gel-hvfade-chip gel-aero-fog"], ["++SL.)", "++", "span", "gel-hvfade-chip gel-aero-slate"], ["++BK.)", "++", "span", "gel-hvfade-chip gel-aero-black"], ["++R,)", "++", "span", "gel-hvspark-chip gel-aero-red"], ["++O,)", "++", "span", "gel-hvspark-chip gel-aero-orange"], ["++GL,)", "++", "span", "gel-hvspark-chip gel-aero-gold"], ["++Y,)", "++", "span", "gel-hvspark-chip gel-aero-yellow"], ["++L,)", "++", "span", "gel-hvspark-chip gel-aero-lime"], ["++G,)", "++", "span", "gel-hvspark-chip gel-aero-green"], ["++TU,)", "++", "span", "gel-hvspark-chip gel-aero-turquoise"], ["++T,)", "++", "span", "gel-hvspark-chip gel-aero-teal"], ["++C,)", "++", "span", "gel-hvspark-chip gel-aero-cyan"], ["++B,)", "++", "span", "gel-hvspark-chip gel-aero-blue"], ["++PR,)", "++", "span", "gel-hvspark-chip gel-aero-purple"], ["++PK,)", "++", "span", "gel-hvspark-chip gel-aero-pink"], ["++W,)", "++", "span", "gel-hvspark-chip gel-aero-white"], ["++FG,)", "++", "span", "gel-hvspark-chip gel-aero-fog"], ["++SL,)", "++", "span", "gel-hvspark-chip gel-aero-slate"], ["++BK,)", "++", "span", "gel-hvspark-chip gel-aero-black"], ["++R;)", "++", "span", "gel-hvlens-chip gel-aero-red"], ["++O;)", "++", "span", "gel-hvlens-chip gel-aero-orange"], ["++GL;)", "++", "span", "gel-hvlens-chip gel-aero-gold"], ["++Y;)", "++", "span", "gel-hvlens-chip gel-aero-yellow"], ["++L;)", "++", "span", "gel-hvlens-chip gel-aero-lime"], ["++G;)", "++", "span", "gel-hvlens-chip gel-aero-green"], ["++TU;)", "++", "span", "gel-hvlens-chip gel-aero-turquoise"], ["++T;)", "++", "span", "gel-hvlens-chip gel-aero-teal"], ["++C;)", "++", "span", "gel-hvlens-chip gel-aero-cyan"], ["++B;)", "++", "span", "gel-hvlens-chip gel-aero-blue"], ["++PR;)", "++", "span", "gel-hvlens-chip gel-aero-purple"], ["++PK;)", "++", "span", "gel-hvlens-chip gel-aero-pink"], ["++W;)", "++", "span", "gel-hvlens-chip gel-aero-white"], ["++FG;)", "++", "span", "gel-hvlens-chip gel-aero-fog"], ["++SL;)", "++", "span", "gel-hvlens-chip gel-aero-slate"], ["++BK;)", "++", "span", "gel-hvlens-chip gel-aero-black"], ["++R&)", "++", "span", "gel-hvgem-chip gel-aero-red"], ["++O&)", "++", "span", "gel-hvgem-chip gel-aero-orange"], ["++GL&)", "++", "span", "gel-hvgem-chip gel-aero-gold"], ["++Y&)", "++", "span", "gel-hvgem-chip gel-aero-yellow"], ["++L&)", "++", "span", "gel-hvgem-chip gel-aero-lime"], ["++G&)", "++", "span", "gel-hvgem-chip gel-aero-green"], ["++TU&)", "++", "span", "gel-hvgem-chip gel-aero-turquoise"], ["++T&)", "++", "span", "gel-hvgem-chip gel-aero-teal"], ["++C&)", "++", "span", "gel-hvgem-chip gel-aero-cyan"], ["++B&)", "++", "span", "gel-hvgem-chip gel-aero-blue"], ["++PR&)", "++", "span", "gel-hvgem-chip gel-aero-purple"], ["++PK&)", "++", "span", "gel-hvgem-chip gel-aero-pink"], ["++W&)", "++", "span", "gel-hvgem-chip gel-aero-white"], ["++FG&)", "++", "span", "gel-hvgem-chip gel-aero-fog"], ["++SL&)", "++", "span", "gel-hvgem-chip gel-aero-slate"], ["++BK&)", "++", "span", "gel-hvgem-chip gel-aero-black"], ["++R=}", "++", "span", "gel-mkdouble-chip gel-aero-red"], ["++O=}", "++", "span", "gel-mkdouble-chip gel-aero-orange"], ["++GL=}", "++", "span", "gel-mkdouble-chip gel-aero-gold"], ["++Y=}", "++", "span", "gel-mkdouble-chip gel-aero-yellow"], ["++L=}", "++", "span", "gel-mkdouble-chip gel-aero-lime"], ["++G=}", "++", "span", "gel-mkdouble-chip gel-aero-green"], ["++TU=}", "++", "span", "gel-mkdouble-chip gel-aero-turquoise"], ["++T=}", "++", "span", "gel-mkdouble-chip gel-aero-teal"], ["++C=}", "++", "span", "gel-mkdouble-chip gel-aero-cyan"], ["++B=}", "++", "span", "gel-mkdouble-chip gel-aero-blue"], ["++PR=}", "++", "span", "gel-mkdouble-chip gel-aero-purple"], ["++PK=}", "++", "span", "gel-mkdouble-chip gel-aero-pink"], ["++W=}", "++", "span", "gel-mkdouble-chip gel-aero-white"], ["++FG=}", "++", "span", "gel-mkdouble-chip gel-aero-fog"], ["++SL=}", "++", "span", "gel-mkdouble-chip gel-aero-slate"], ["++BK=}", "++", "span", "gel-mkdouble-chip gel-aero-black"], ["++R~}", "++", "span", "gel-mkchisel-chip gel-aero-red"], ["++O~}", "++", "span", "gel-mkchisel-chip gel-aero-orange"], ["++GL~}", "++", "span", "gel-mkchisel-chip gel-aero-gold"], ["++Y~}", "++", "span", "gel-mkchisel-chip gel-aero-yellow"], ["++L~}", "++", "span", "gel-mkchisel-chip gel-aero-lime"], ["++G~}", "++", "span", "gel-mkchisel-chip gel-aero-green"], ["++TU~}", "++", "span", "gel-mkchisel-chip gel-aero-turquoise"], ["++T~}", "++", "span", "gel-mkchisel-chip gel-aero-teal"], ["++C~}", "++", "span", "gel-mkchisel-chip gel-aero-cyan"], ["++B~}", "++", "span", "gel-mkchisel-chip gel-aero-blue"], ["++PR~}", "++", "span", "gel-mkchisel-chip gel-aero-purple"], ["++PK~}", "++", "span", "gel-mkchisel-chip gel-aero-pink"], ["++W~}", "++", "span", "gel-mkchisel-chip gel-aero-white"], ["++FG~}", "++", "span", "gel-mkchisel-chip gel-aero-fog"], ["++SL~}", "++", "span", "gel-mkchisel-chip gel-aero-slate"], ["++BK~}", "++", "span", "gel-mkchisel-chip gel-aero-black"], ["++R^}", "++", "span", "gel-mkbrush-chip gel-aero-red"], ["++O^}", "++", "span", "gel-mkbrush-chip gel-aero-orange"], ["++GL^}", "++", "span", "gel-mkbrush-chip gel-aero-gold"], ["++Y^}", "++", "span", "gel-mkbrush-chip gel-aero-yellow"], ["++L^}", "++", "span", "gel-mkbrush-chip gel-aero-lime"], ["++G^}", "++", "span", "gel-mkbrush-chip gel-aero-green"], ["++TU^}", "++", "span", "gel-mkbrush-chip gel-aero-turquoise"], ["++T^}", "++", "span", "gel-mkbrush-chip gel-aero-teal"], ["++C^}", "++", "span", "gel-mkbrush-chip gel-aero-cyan"], ["++B^}", "++", "span", "gel-mkbrush-chip gel-aero-blue"], ["++PR^}", "++", "span", "gel-mkbrush-chip gel-aero-purple"], ["++PK^}", "++", "span", "gel-mkbrush-chip gel-aero-pink"], ["++W^}", "++", "span", "gel-mkbrush-chip gel-aero-white"], ["++FG^}", "++", "span", "gel-mkbrush-chip gel-aero-fog"], ["++SL^}", "++", "span", "gel-mkbrush-chip gel-aero-slate"], ["++BK^}", "++", "span", "gel-mkbrush-chip gel-aero-black"], ["++R!}", "++", "span", "gel-mktorn-chip gel-aero-red"], ["++O!}", "++", "span", "gel-mktorn-chip gel-aero-orange"], ["++GL!}", "++", "span", "gel-mktorn-chip gel-aero-gold"], ["++Y!}", "++", "span", "gel-mktorn-chip gel-aero-yellow"], ["++L!}", "++", "span", "gel-mktorn-chip gel-aero-lime"], ["++G!}", "++", "span", "gel-mktorn-chip gel-aero-green"], ["++TU!}", "++", "span", "gel-mktorn-chip gel-aero-turquoise"], ["++T!}", "++", "span", "gel-mktorn-chip gel-aero-teal"], ["++C!}", "++", "span", "gel-mktorn-chip gel-aero-cyan"], ["++B!}", "++", "span", "gel-mktorn-chip gel-aero-blue"], ["++PR!}", "++", "span", "gel-mktorn-chip gel-aero-purple"], ["++PK!}", "++", "span", "gel-mktorn-chip gel-aero-pink"], ["++W!}", "++", "span", "gel-mktorn-chip gel-aero-white"], ["++FG!}", "++", "span", "gel-mktorn-chip gel-aero-fog"], ["++SL!}", "++", "span", "gel-mktorn-chip gel-aero-slate"], ["++BK!}", "++", "span", "gel-mktorn-chip gel-aero-black"], ["++R%}", "++", "span", "gel-mkpencil-chip gel-aero-red"], ["++O%}", "++", "span", "gel-mkpencil-chip gel-aero-orange"], ["++GL%}", "++", "span", "gel-mkpencil-chip gel-aero-gold"], ["++Y%}", "++", "span", "gel-mkpencil-chip gel-aero-yellow"], ["++L%}", "++", "span", "gel-mkpencil-chip gel-aero-lime"], ["++G%}", "++", "span", "gel-mkpencil-chip gel-aero-green"], ["++TU%}", "++", "span", "gel-mkpencil-chip gel-aero-turquoise"], ["++T%}", "++", "span", "gel-mkpencil-chip gel-aero-teal"], ["++C%}", "++", "span", "gel-mkpencil-chip gel-aero-cyan"], ["++B%}", "++", "span", "gel-mkpencil-chip gel-aero-blue"], ["++PR%}", "++", "span", "gel-mkpencil-chip gel-aero-purple"], ["++PK%}", "++", "span", "gel-mkpencil-chip gel-aero-pink"], ["++W%}", "++", "span", "gel-mkpencil-chip gel-aero-white"], ["++FG%}", "++", "span", "gel-mkpencil-chip gel-aero-fog"], ["++SL%}", "++", "span", "gel-mkpencil-chip gel-aero-slate"], ["++BK%}", "++", "span", "gel-mkpencil-chip gel-aero-black"], ["++R?}", "++", "span", "gel-mkdash-chip gel-aero-red"], ["++O?}", "++", "span", "gel-mkdash-chip gel-aero-orange"], ["++GL?}", "++", "span", "gel-mkdash-chip gel-aero-gold"], ["++Y?}", "++", "span", "gel-mkdash-chip gel-aero-yellow"], ["++L?}", "++", "span", "gel-mkdash-chip gel-aero-lime"], ["++G?}", "++", "span", "gel-mkdash-chip gel-aero-green"], ["++TU?}", "++", "span", "gel-mkdash-chip gel-aero-turquoise"], ["++T?}", "++", "span", "gel-mkdash-chip gel-aero-teal"], ["++C?}", "++", "span", "gel-mkdash-chip gel-aero-cyan"], ["++B?}", "++", "span", "gel-mkdash-chip gel-aero-blue"], ["++PR?}", "++", "span", "gel-mkdash-chip gel-aero-purple"], ["++PK?}", "++", "span", "gel-mkdash-chip gel-aero-pink"], ["++W?}", "++", "span", "gel-mkdash-chip gel-aero-white"], ["++FG?}", "++", "span", "gel-mkdash-chip gel-aero-fog"], ["++SL?}", "++", "span", "gel-mkdash-chip gel-aero-slate"], ["++BK?}", "++", "span", "gel-mkdash-chip gel-aero-black"], ["++R*}", "++", "span", "gel-mkneon-chip gel-aero-red"], ["++O*}", "++", "span", "gel-mkneon-chip gel-aero-orange"], ["++GL*}", "++", "span", "gel-mkneon-chip gel-aero-gold"], ["++Y*}", "++", "span", "gel-mkneon-chip gel-aero-yellow"], ["++L*}", "++", "span", "gel-mkneon-chip gel-aero-lime"], ["++G*}", "++", "span", "gel-mkneon-chip gel-aero-green"], ["++TU*}", "++", "span", "gel-mkneon-chip gel-aero-turquoise"], ["++T*}", "++", "span", "gel-mkneon-chip gel-aero-teal"], ["++C*}", "++", "span", "gel-mkneon-chip gel-aero-cyan"], ["++B*}", "++", "span", "gel-mkneon-chip gel-aero-blue"], ["++PR*}", "++", "span", "gel-mkneon-chip gel-aero-purple"], ["++PK*}", "++", "span", "gel-mkneon-chip gel-aero-pink"], ["++W*}", "++", "span", "gel-mkneon-chip gel-aero-white"], ["++FG*}", "++", "span", "gel-mkneon-chip gel-aero-fog"], ["++SL*}", "++", "span", "gel-mkneon-chip gel-aero-slate"], ["++BK*}", "++", "span", "gel-mkneon-chip gel-aero-black"], ["++R#}", "++", "span", "gel-mkwash-chip gel-aero-red"], ["++O#}", "++", "span", "gel-mkwash-chip gel-aero-orange"], ["++GL#}", "++", "span", "gel-mkwash-chip gel-aero-gold"], ["++Y#}", "++", "span", "gel-mkwash-chip gel-aero-yellow"], ["++L#}", "++", "span", "gel-mkwash-chip gel-aero-lime"], ["++G#}", "++", "span", "gel-mkwash-chip gel-aero-green"], ["++TU#}", "++", "span", "gel-mkwash-chip gel-aero-turquoise"], ["++T#}", "++", "span", "gel-mkwash-chip gel-aero-teal"], ["++C#}", "++", "span", "gel-mkwash-chip gel-aero-cyan"], ["++B#}", "++", "span", "gel-mkwash-chip gel-aero-blue"], ["++PR#}", "++", "span", "gel-mkwash-chip gel-aero-purple"], ["++PK#}", "++", "span", "gel-mkwash-chip gel-aero-pink"], ["++W#}", "++", "span", "gel-mkwash-chip gel-aero-white"], ["++FG#}", "++", "span", "gel-mkwash-chip gel-aero-fog"], ["++SL#}", "++", "span", "gel-mkwash-chip gel-aero-slate"], ["++BK#}", "++", "span", "gel-mkwash-chip gel-aero-black"], ["++R-}", "++", "span", "gel-mkcross-chip gel-aero-red"], ["++O-}", "++", "span", "gel-mkcross-chip gel-aero-orange"], ["++GL-}", "++", "span", "gel-mkcross-chip gel-aero-gold"], ["++Y-}", "++", "span", "gel-mkcross-chip gel-aero-yellow"], ["++L-}", "++", "span", "gel-mkcross-chip gel-aero-lime"], ["++G-}", "++", "span", "gel-mkcross-chip gel-aero-green"], ["++TU-}", "++", "span", "gel-mkcross-chip gel-aero-turquoise"], ["++T-}", "++", "span", "gel-mkcross-chip gel-aero-teal"], ["++C-}", "++", "span", "gel-mkcross-chip gel-aero-cyan"], ["++B-}", "++", "span", "gel-mkcross-chip gel-aero-blue"], ["++PR-}", "++", "span", "gel-mkcross-chip gel-aero-purple"], ["++PK-}", "++", "span", "gel-mkcross-chip gel-aero-pink"], ["++W-}", "++", "span", "gel-mkcross-chip gel-aero-white"], ["++FG-}", "++", "span", "gel-mkcross-chip gel-aero-fog"], ["++SL-}", "++", "span", "gel-mkcross-chip gel-aero-slate"], ["++BK-}", "++", "span", "gel-mkcross-chip gel-aero-black"], ["++R/}", "++", "span", "gel-mkdog-chip gel-aero-red"], ["++O/}", "++", "span", "gel-mkdog-chip gel-aero-orange"], ["++GL/}", "++", "span", "gel-mkdog-chip gel-aero-gold"], ["++Y/}", "++", "span", "gel-mkdog-chip gel-aero-yellow"], ["++L/}", "++", "span", "gel-mkdog-chip gel-aero-lime"], ["++G/}", "++", "span", "gel-mkdog-chip gel-aero-green"], ["++TU/}", "++", "span", "gel-mkdog-chip gel-aero-turquoise"], ["++T/}", "++", "span", "gel-mkdog-chip gel-aero-teal"], ["++C/}", "++", "span", "gel-mkdog-chip gel-aero-cyan"], ["++B/}", "++", "span", "gel-mkdog-chip gel-aero-blue"], ["++PR/}", "++", "span", "gel-mkdog-chip gel-aero-purple"], ["++PK/}", "++", "span", "gel-mkdog-chip gel-aero-pink"], ["++W/}", "++", "span", "gel-mkdog-chip gel-aero-white"], ["++FG/}", "++", "span", "gel-mkdog-chip gel-aero-fog"], ["++SL/}", "++", "span", "gel-mkdog-chip gel-aero-slate"], ["++BK/}", "++", "span", "gel-mkdog-chip gel-aero-black"], ["++R.}", "++", "span", "gel-mkpin-chip gel-aero-red"], ["++O.}", "++", "span", "gel-mkpin-chip gel-aero-orange"], ["++GL.}", "++", "span", "gel-mkpin-chip gel-aero-gold"], ["++Y.}", "++", "span", "gel-mkpin-chip gel-aero-yellow"], ["++L.}", "++", "span", "gel-mkpin-chip gel-aero-lime"], ["++G.}", "++", "span", "gel-mkpin-chip gel-aero-green"], ["++TU.}", "++", "span", "gel-mkpin-chip gel-aero-turquoise"], ["++T.}", "++", "span", "gel-mkpin-chip gel-aero-teal"], ["++C.}", "++", "span", "gel-mkpin-chip gel-aero-cyan"], ["++B.}", "++", "span", "gel-mkpin-chip gel-aero-blue"], ["++PR.}", "++", "span", "gel-mkpin-chip gel-aero-purple"], ["++PK.}", "++", "span", "gel-mkpin-chip gel-aero-pink"], ["++W.}", "++", "span", "gel-mkpin-chip gel-aero-white"], ["++FG.}", "++", "span", "gel-mkpin-chip gel-aero-fog"], ["++SL.}", "++", "span", "gel-mkpin-chip gel-aero-slate"], ["++BK.}", "++", "span", "gel-mkpin-chip gel-aero-black"], ["++R,}", "++", "span", "gel-mkstamp-chip gel-aero-red"], ["++O,}", "++", "span", "gel-mkstamp-chip gel-aero-orange"], ["++GL,}", "++", "span", "gel-mkstamp-chip gel-aero-gold"], ["++Y,}", "++", "span", "gel-mkstamp-chip gel-aero-yellow"], ["++L,}", "++", "span", "gel-mkstamp-chip gel-aero-lime"], ["++G,}", "++", "span", "gel-mkstamp-chip gel-aero-green"], ["++TU,}", "++", "span", "gel-mkstamp-chip gel-aero-turquoise"], ["++T,}", "++", "span", "gel-mkstamp-chip gel-aero-teal"], ["++C,}", "++", "span", "gel-mkstamp-chip gel-aero-cyan"], ["++B,}", "++", "span", "gel-mkstamp-chip gel-aero-blue"], ["++PR,}", "++", "span", "gel-mkstamp-chip gel-aero-purple"], ["++PK,}", "++", "span", "gel-mkstamp-chip gel-aero-pink"], ["++W,}", "++", "span", "gel-mkstamp-chip gel-aero-white"], ["++FG,}", "++", "span", "gel-mkstamp-chip gel-aero-fog"], ["++SL,}", "++", "span", "gel-mkstamp-chip gel-aero-slate"], ["++BK,}", "++", "span", "gel-mkstamp-chip gel-aero-black"], ["++R;}", "++", "span", "gel-mktriple-chip gel-aero-red"], ["++O;}", "++", "span", "gel-mktriple-chip gel-aero-orange"], ["++GL;}", "++", "span", "gel-mktriple-chip gel-aero-gold"], ["++Y;}", "++", "span", "gel-mktriple-chip gel-aero-yellow"], ["++L;}", "++", "span", "gel-mktriple-chip gel-aero-lime"], ["++G;}", "++", "span", "gel-mktriple-chip gel-aero-green"], ["++TU;}", "++", "span", "gel-mktriple-chip gel-aero-turquoise"], ["++T;}", "++", "span", "gel-mktriple-chip gel-aero-teal"], ["++C;}", "++", "span", "gel-mktriple-chip gel-aero-cyan"], ["++B;}", "++", "span", "gel-mktriple-chip gel-aero-blue"], ["++PR;}", "++", "span", "gel-mktriple-chip gel-aero-purple"], ["++PK;}", "++", "span", "gel-mktriple-chip gel-aero-pink"], ["++W;}", "++", "span", "gel-mktriple-chip gel-aero-white"], ["++FG;}", "++", "span", "gel-mktriple-chip gel-aero-fog"], ["++SL;}", "++", "span", "gel-mktriple-chip gel-aero-slate"], ["++BK;}", "++", "span", "gel-mktriple-chip gel-aero-black"], ["++R&}", "++", "span", "gel-mkbracket-chip gel-aero-red"], ["++O&}", "++", "span", "gel-mkbracket-chip gel-aero-orange"], ["++GL&}", "++", "span", "gel-mkbracket-chip gel-aero-gold"], ["++Y&}", "++", "span", "gel-mkbracket-chip gel-aero-yellow"], ["++L&}", "++", "span", "gel-mkbracket-chip gel-aero-lime"], ["++G&}", "++", "span", "gel-mkbracket-chip gel-aero-green"], ["++TU&}", "++", "span", "gel-mkbracket-chip gel-aero-turquoise"], ["++T&}", "++", "span", "gel-mkbracket-chip gel-aero-teal"], ["++C&}", "++", "span", "gel-mkbracket-chip gel-aero-cyan"], ["++B&}", "++", "span", "gel-mkbracket-chip gel-aero-blue"], ["++PR&}", "++", "span", "gel-mkbracket-chip gel-aero-purple"], ["++PK&}", "++", "span", "gel-mkbracket-chip gel-aero-pink"], ["++W&}", "++", "span", "gel-mkbracket-chip gel-aero-white"], ["++FG&}", "++", "span", "gel-mkbracket-chip gel-aero-fog"], ["++SL&}", "++", "span", "gel-mkbracket-chip gel-aero-slate"], ["++BK&}", "++", "span", "gel-mkbracket-chip gel-aero-black"], ["++R+}", "++", "span", "gel-mkblot-chip gel-aero-red"], ["++O+}", "++", "span", "gel-mkblot-chip gel-aero-orange"], ["++GL+}", "++", "span", "gel-mkblot-chip gel-aero-gold"], ["++Y+}", "++", "span", "gel-mkblot-chip gel-aero-yellow"], ["++L+}", "++", "span", "gel-mkblot-chip gel-aero-lime"], ["++G+}", "++", "span", "gel-mkblot-chip gel-aero-green"], ["++TU+}", "++", "span", "gel-mkblot-chip gel-aero-turquoise"], ["++T+}", "++", "span", "gel-mkblot-chip gel-aero-teal"], ["++C+}", "++", "span", "gel-mkblot-chip gel-aero-cyan"], ["++B+}", "++", "span", "gel-mkblot-chip gel-aero-blue"], ["++PR+}", "++", "span", "gel-mkblot-chip gel-aero-purple"], ["++PK+}", "++", "span", "gel-mkblot-chip gel-aero-pink"], ["++W+}", "++", "span", "gel-mkblot-chip gel-aero-white"], ["++FG+}", "++", "span", "gel-mkblot-chip gel-aero-fog"], ["++SL+}", "++", "span", "gel-mkblot-chip gel-aero-slate"], ["++BK+}", "++", "span", "gel-mkblot-chip gel-aero-black"], ["++R$}", "++", "span", "gel-mksweep-chip gel-aero-red"], ["++O$}", "++", "span", "gel-mksweep-chip gel-aero-orange"], ["++GL$}", "++", "span", "gel-mksweep-chip gel-aero-gold"], ["++Y$}", "++", "span", "gel-mksweep-chip gel-aero-yellow"], ["++L$}", "++", "span", "gel-mksweep-chip gel-aero-lime"], ["++G$}", "++", "span", "gel-mksweep-chip gel-aero-green"], ["++TU$}", "++", "span", "gel-mksweep-chip gel-aero-turquoise"], ["++T$}", "++", "span", "gel-mksweep-chip gel-aero-teal"], ["++C$}", "++", "span", "gel-mksweep-chip gel-aero-cyan"], ["++B$}", "++", "span", "gel-mksweep-chip gel-aero-blue"], ["++PR$}", "++", "span", "gel-mksweep-chip gel-aero-purple"], ["++PK$}", "++", "span", "gel-mksweep-chip gel-aero-pink"], ["++W$}", "++", "span", "gel-mksweep-chip gel-aero-white"], ["++FG$}", "++", "span", "gel-mksweep-chip gel-aero-fog"], ["++SL$}", "++", "span", "gel-mksweep-chip gel-aero-slate"], ["++BK$}", "++", "span", "gel-mksweep-chip gel-aero-black"], ["++R@}", "++", "span", "gel-mksweepr-chip gel-aero-red"], ["++O@}", "++", "span", "gel-mksweepr-chip gel-aero-orange"], ["++GL@}", "++", "span", "gel-mksweepr-chip gel-aero-gold"], ["++Y@}", "++", "span", "gel-mksweepr-chip gel-aero-yellow"], ["++L@}", "++", "span", "gel-mksweepr-chip gel-aero-lime"], ["++G@}", "++", "span", "gel-mksweepr-chip gel-aero-green"], ["++TU@}", "++", "span", "gel-mksweepr-chip gel-aero-turquoise"], ["++T@}", "++", "span", "gel-mksweepr-chip gel-aero-teal"], ["++C@}", "++", "span", "gel-mksweepr-chip gel-aero-cyan"], ["++B@}", "++", "span", "gel-mksweepr-chip gel-aero-blue"], ["++PR@}", "++", "span", "gel-mksweepr-chip gel-aero-purple"], ["++PK@}", "++", "span", "gel-mksweepr-chip gel-aero-pink"], ["++W@}", "++", "span", "gel-mksweepr-chip gel-aero-white"], ["++FG@}", "++", "span", "gel-mksweepr-chip gel-aero-fog"], ["++SL@}", "++", "span", "gel-mksweepr-chip gel-aero-slate"], ["++BK@}", "++", "span", "gel-mksweepr-chip gel-aero-black"], ["++R_}", "++", "span", "gel-mkcandy-chip gel-aero-red"], ["++O_}", "++", "span", "gel-mkcandy-chip gel-aero-orange"], ["++GL_}", "++", "span", "gel-mkcandy-chip gel-aero-gold"], ["++Y_}", "++", "span", "gel-mkcandy-chip gel-aero-yellow"], ["++L_}", "++", "span", "gel-mkcandy-chip gel-aero-lime"], ["++G_}", "++", "span", "gel-mkcandy-chip gel-aero-green"], ["++TU_}", "++", "span", "gel-mkcandy-chip gel-aero-turquoise"], ["++T_}", "++", "span", "gel-mkcandy-chip gel-aero-teal"], ["++C_}", "++", "span", "gel-mkcandy-chip gel-aero-cyan"], ["++B_}", "++", "span", "gel-mkcandy-chip gel-aero-blue"], ["++PR_}", "++", "span", "gel-mkcandy-chip gel-aero-purple"], ["++PK_}", "++", "span", "gel-mkcandy-chip gel-aero-pink"], ["++W_}", "++", "span", "gel-mkcandy-chip gel-aero-white"], ["++FG_}", "++", "span", "gel-mkcandy-chip gel-aero-fog"], ["++SL_}", "++", "span", "gel-mkcandy-chip gel-aero-slate"], ["++BK_}", "++", "span", "gel-mkcandy-chip gel-aero-black"], ["++R1}", "++", "span", "gel-mkruled-chip gel-aero-red"], ["++O1}", "++", "span", "gel-mkruled-chip gel-aero-orange"], ["++GL1}", "++", "span", "gel-mkruled-chip gel-aero-gold"], ["++Y1}", "++", "span", "gel-mkruled-chip gel-aero-yellow"], ["++L1}", "++", "span", "gel-mkruled-chip gel-aero-lime"], ["++G1}", "++", "span", "gel-mkruled-chip gel-aero-green"], ["++TU1}", "++", "span", "gel-mkruled-chip gel-aero-turquoise"], ["++T1}", "++", "span", "gel-mkruled-chip gel-aero-teal"], ["++C1}", "++", "span", "gel-mkruled-chip gel-aero-cyan"], ["++B1}", "++", "span", "gel-mkruled-chip gel-aero-blue"], ["++PR1}", "++", "span", "gel-mkruled-chip gel-aero-purple"], ["++PK1}", "++", "span", "gel-mkruled-chip gel-aero-pink"], ["++W1}", "++", "span", "gel-mkruled-chip gel-aero-white"], ["++FG1}", "++", "span", "gel-mkruled-chip gel-aero-fog"], ["++SL1}", "++", "span", "gel-mkruled-chip gel-aero-slate"], ["++BK1}", "++", "span", "gel-mkruled-chip gel-aero-black"], ["++R2}", "++", "span", "gel-mkgrid-chip gel-aero-red"], ["++O2}", "++", "span", "gel-mkgrid-chip gel-aero-orange"], ["++GL2}", "++", "span", "gel-mkgrid-chip gel-aero-gold"], ["++Y2}", "++", "span", "gel-mkgrid-chip gel-aero-yellow"], ["++L2}", "++", "span", "gel-mkgrid-chip gel-aero-lime"], ["++G2}", "++", "span", "gel-mkgrid-chip gel-aero-green"], ["++TU2}", "++", "span", "gel-mkgrid-chip gel-aero-turquoise"], ["++T2}", "++", "span", "gel-mkgrid-chip gel-aero-teal"], ["++C2}", "++", "span", "gel-mkgrid-chip gel-aero-cyan"], ["++B2}", "++", "span", "gel-mkgrid-chip gel-aero-blue"], ["++PR2}", "++", "span", "gel-mkgrid-chip gel-aero-purple"], ["++PK2}", "++", "span", "gel-mkgrid-chip gel-aero-pink"], ["++W2}", "++", "span", "gel-mkgrid-chip gel-aero-white"], ["++FG2}", "++", "span", "gel-mkgrid-chip gel-aero-fog"], ["++SL2}", "++", "span", "gel-mkgrid-chip gel-aero-slate"], ["++BK2}", "++", "span", "gel-mkgrid-chip gel-aero-black"], ["++R3}", "++", "span", "gel-mkdots-chip gel-aero-red"], ["++O3}", "++", "span", "gel-mkdots-chip gel-aero-orange"], ["++GL3}", "++", "span", "gel-mkdots-chip gel-aero-gold"], ["++Y3}", "++", "span", "gel-mkdots-chip gel-aero-yellow"], ["++L3}", "++", "span", "gel-mkdots-chip gel-aero-lime"], ["++G3}", "++", "span", "gel-mkdots-chip gel-aero-green"], ["++TU3}", "++", "span", "gel-mkdots-chip gel-aero-turquoise"], ["++T3}", "++", "span", "gel-mkdots-chip gel-aero-teal"], ["++C3}", "++", "span", "gel-mkdots-chip gel-aero-cyan"], ["++B3}", "++", "span", "gel-mkdots-chip gel-aero-blue"], ["++PR3}", "++", "span", "gel-mkdots-chip gel-aero-purple"], ["++PK3}", "++", "span", "gel-mkdots-chip gel-aero-pink"], ["++W3}", "++", "span", "gel-mkdots-chip gel-aero-white"], ["++FG3}", "++", "span", "gel-mkdots-chip gel-aero-fog"], ["++SL3}", "++", "span", "gel-mkdots-chip gel-aero-slate"], ["++BK3}", "++", "span", "gel-mkdots-chip gel-aero-black"], ["++R4}", "++", "span", "gel-mkzig-chip gel-aero-red"], ["++O4}", "++", "span", "gel-mkzig-chip gel-aero-orange"], ["++GL4}", "++", "span", "gel-mkzig-chip gel-aero-gold"], ["++Y4}", "++", "span", "gel-mkzig-chip gel-aero-yellow"], ["++L4}", "++", "span", "gel-mkzig-chip gel-aero-lime"], ["++G4}", "++", "span", "gel-mkzig-chip gel-aero-green"], ["++TU4}", "++", "span", "gel-mkzig-chip gel-aero-turquoise"], ["++T4}", "++", "span", "gel-mkzig-chip gel-aero-teal"], ["++C4}", "++", "span", "gel-mkzig-chip gel-aero-cyan"], ["++B4}", "++", "span", "gel-mkzig-chip gel-aero-blue"], ["++PR4}", "++", "span", "gel-mkzig-chip gel-aero-purple"], ["++PK4}", "++", "span", "gel-mkzig-chip gel-aero-pink"], ["++W4}", "++", "span", "gel-mkzig-chip gel-aero-white"], ["++FG4}", "++", "span", "gel-mkzig-chip gel-aero-fog"], ["++SL4}", "++", "span", "gel-mkzig-chip gel-aero-slate"], ["++BK4}", "++", "span", "gel-mkzig-chip gel-aero-black"], ["++R5}", "++", "span", "gel-mkwave-chip gel-aero-red"], ["++O5}", "++", "span", "gel-mkwave-chip gel-aero-orange"], ["++GL5}", "++", "span", "gel-mkwave-chip gel-aero-gold"], ["++Y5}", "++", "span", "gel-mkwave-chip gel-aero-yellow"], ["++L5}", "++", "span", "gel-mkwave-chip gel-aero-lime"], ["++G5}", "++", "span", "gel-mkwave-chip gel-aero-green"], ["++TU5}", "++", "span", "gel-mkwave-chip gel-aero-turquoise"], ["++T5}", "++", "span", "gel-mkwave-chip gel-aero-teal"], ["++C5}", "++", "span", "gel-mkwave-chip gel-aero-cyan"], ["++B5}", "++", "span", "gel-mkwave-chip gel-aero-blue"], ["++PR5}", "++", "span", "gel-mkwave-chip gel-aero-purple"], ["++PK5}", "++", "span", "gel-mkwave-chip gel-aero-pink"], ["++W5}", "++", "span", "gel-mkwave-chip gel-aero-white"], ["++FG5}", "++", "span", "gel-mkwave-chip gel-aero-fog"], ["++SL5}", "++", "span", "gel-mkwave-chip gel-aero-slate"], ["++BK5}", "++", "span", "gel-mkwave-chip gel-aero-black"], ["++R6}", "++", "span", "gel-mkwaveup-chip gel-aero-red"], ["++O6}", "++", "span", "gel-mkwaveup-chip gel-aero-orange"], ["++GL6}", "++", "span", "gel-mkwaveup-chip gel-aero-gold"], ["++Y6}", "++", "span", "gel-mkwaveup-chip gel-aero-yellow"], ["++L6}", "++", "span", "gel-mkwaveup-chip gel-aero-lime"], ["++G6}", "++", "span", "gel-mkwaveup-chip gel-aero-green"], ["++TU6}", "++", "span", "gel-mkwaveup-chip gel-aero-turquoise"], ["++T6}", "++", "span", "gel-mkwaveup-chip gel-aero-teal"], ["++C6}", "++", "span", "gel-mkwaveup-chip gel-aero-cyan"], ["++B6}", "++", "span", "gel-mkwaveup-chip gel-aero-blue"], ["++PR6}", "++", "span", "gel-mkwaveup-chip gel-aero-purple"], ["++PK6}", "++", "span", "gel-mkwaveup-chip gel-aero-pink"], ["++W6}", "++", "span", "gel-mkwaveup-chip gel-aero-white"], ["++FG6}", "++", "span", "gel-mkwaveup-chip gel-aero-fog"], ["++SL6}", "++", "span", "gel-mkwaveup-chip gel-aero-slate"], ["++BK6}", "++", "span", "gel-mkwaveup-chip gel-aero-black"], ["++R7}", "++", "span", "gel-mktick-chip gel-aero-red"], ["++O7}", "++", "span", "gel-mktick-chip gel-aero-orange"], ["++GL7}", "++", "span", "gel-mktick-chip gel-aero-gold"], ["++Y7}", "++", "span", "gel-mktick-chip gel-aero-yellow"], ["++L7}", "++", "span", "gel-mktick-chip gel-aero-lime"], ["++G7}", "++", "span", "gel-mktick-chip gel-aero-green"], ["++TU7}", "++", "span", "gel-mktick-chip gel-aero-turquoise"], ["++T7}", "++", "span", "gel-mktick-chip gel-aero-teal"], ["++C7}", "++", "span", "gel-mktick-chip gel-aero-cyan"], ["++B7}", "++", "span", "gel-mktick-chip gel-aero-blue"], ["++PR7}", "++", "span", "gel-mktick-chip gel-aero-purple"], ["++PK7}", "++", "span", "gel-mktick-chip gel-aero-pink"], ["++W7}", "++", "span", "gel-mktick-chip gel-aero-white"], ["++FG7}", "++", "span", "gel-mktick-chip gel-aero-fog"], ["++SL7}", "++", "span", "gel-mktick-chip gel-aero-slate"], ["++BK7}", "++", "span", "gel-mktick-chip gel-aero-black"], ["++R=:", "++", "span", "gel-mkarrow-chip gel-aero-red"], ["++O=:", "++", "span", "gel-mkarrow-chip gel-aero-orange"], ["++GL=:", "++", "span", "gel-mkarrow-chip gel-aero-gold"], ["++Y=:", "++", "span", "gel-mkarrow-chip gel-aero-yellow"], ["++L=:", "++", "span", "gel-mkarrow-chip gel-aero-lime"], ["++G=:", "++", "span", "gel-mkarrow-chip gel-aero-green"], ["++TU=:", "++", "span", "gel-mkarrow-chip gel-aero-turquoise"], ["++T=:", "++", "span", "gel-mkarrow-chip gel-aero-teal"], ["++C=:", "++", "span", "gel-mkarrow-chip gel-aero-cyan"], ["++B=:", "++", "span", "gel-mkarrow-chip gel-aero-blue"], ["++PR=:", "++", "span", "gel-mkarrow-chip gel-aero-purple"], ["++PK=:", "++", "span", "gel-mkarrow-chip gel-aero-pink"], ["++W=:", "++", "span", "gel-mkarrow-chip gel-aero-white"], ["++FG=:", "++", "span", "gel-mkarrow-chip gel-aero-fog"], ["++SL=:", "++", "span", "gel-mkarrow-chip gel-aero-slate"], ["++BK=:", "++", "span", "gel-mkarrow-chip gel-aero-black"], ["++R~:", "++", "span", "gel-mkarrowl-chip gel-aero-red"], ["++O~:", "++", "span", "gel-mkarrowl-chip gel-aero-orange"], ["++GL~:", "++", "span", "gel-mkarrowl-chip gel-aero-gold"], ["++Y~:", "++", "span", "gel-mkarrowl-chip gel-aero-yellow"], ["++L~:", "++", "span", "gel-mkarrowl-chip gel-aero-lime"], ["++G~:", "++", "span", "gel-mkarrowl-chip gel-aero-green"], ["++TU~:", "++", "span", "gel-mkarrowl-chip gel-aero-turquoise"], ["++T~:", "++", "span", "gel-mkarrowl-chip gel-aero-teal"], ["++C~:", "++", "span", "gel-mkarrowl-chip gel-aero-cyan"], ["++B~:", "++", "span", "gel-mkarrowl-chip gel-aero-blue"], ["++PR~:", "++", "span", "gel-mkarrowl-chip gel-aero-purple"], ["++PK~:", "++", "span", "gel-mkarrowl-chip gel-aero-pink"], ["++W~:", "++", "span", "gel-mkarrowl-chip gel-aero-white"], ["++FG~:", "++", "span", "gel-mkarrowl-chip gel-aero-fog"], ["++SL~:", "++", "span", "gel-mkarrowl-chip gel-aero-slate"], ["++BK~:", "++", "span", "gel-mkarrowl-chip gel-aero-black"], ["++R^:", "++", "span", "gel-mkhex-chip gel-aero-red"], ["++O^:", "++", "span", "gel-mkhex-chip gel-aero-orange"], ["++GL^:", "++", "span", "gel-mkhex-chip gel-aero-gold"], ["++Y^:", "++", "span", "gel-mkhex-chip gel-aero-yellow"], ["++L^:", "++", "span", "gel-mkhex-chip gel-aero-lime"], ["++G^:", "++", "span", "gel-mkhex-chip gel-aero-green"], ["++TU^:", "++", "span", "gel-mkhex-chip gel-aero-turquoise"], ["++T^:", "++", "span", "gel-mkhex-chip gel-aero-teal"], ["++C^:", "++", "span", "gel-mkhex-chip gel-aero-cyan"], ["++B^:", "++", "span", "gel-mkhex-chip gel-aero-blue"], ["++PR^:", "++", "span", "gel-mkhex-chip gel-aero-purple"], ["++PK^:", "++", "span", "gel-mkhex-chip gel-aero-pink"], ["++W^:", "++", "span", "gel-mkhex-chip gel-aero-white"], ["++FG^:", "++", "span", "gel-mkhex-chip gel-aero-fog"], ["++SL^:", "++", "span", "gel-mkhex-chip gel-aero-slate"], ["++BK^:", "++", "span", "gel-mkhex-chip gel-aero-black"], ["++R!:", "++", "span", "gel-mktab-chip gel-aero-red"], ["++O!:", "++", "span", "gel-mktab-chip gel-aero-orange"], ["++GL!:", "++", "span", "gel-mktab-chip gel-aero-gold"], ["++Y!:", "++", "span", "gel-mktab-chip gel-aero-yellow"], ["++L!:", "++", "span", "gel-mktab-chip gel-aero-lime"], ["++G!:", "++", "span", "gel-mktab-chip gel-aero-green"], ["++TU!:", "++", "span", "gel-mktab-chip gel-aero-turquoise"], ["++T!:", "++", "span", "gel-mktab-chip gel-aero-teal"], ["++C!:", "++", "span", "gel-mktab-chip gel-aero-cyan"], ["++B!:", "++", "span", "gel-mktab-chip gel-aero-blue"], ["++PR!:", "++", "span", "gel-mktab-chip gel-aero-purple"], ["++PK!:", "++", "span", "gel-mktab-chip gel-aero-pink"], ["++W!:", "++", "span", "gel-mktab-chip gel-aero-white"], ["++FG!:", "++", "span", "gel-mktab-chip gel-aero-fog"], ["++SL!:", "++", "span", "gel-mktab-chip gel-aero-slate"], ["++BK!:", "++", "span", "gel-mktab-chip gel-aero-black"], ["++R%:", "++", "span", "gel-mkfolder-chip gel-aero-red"], ["++O%:", "++", "span", "gel-mkfolder-chip gel-aero-orange"], ["++GL%:", "++", "span", "gel-mkfolder-chip gel-aero-gold"], ["++Y%:", "++", "span", "gel-mkfolder-chip gel-aero-yellow"], ["++L%:", "++", "span", "gel-mkfolder-chip gel-aero-lime"], ["++G%:", "++", "span", "gel-mkfolder-chip gel-aero-green"], ["++TU%:", "++", "span", "gel-mkfolder-chip gel-aero-turquoise"], ["++T%:", "++", "span", "gel-mkfolder-chip gel-aero-teal"], ["++C%:", "++", "span", "gel-mkfolder-chip gel-aero-cyan"], ["++B%:", "++", "span", "gel-mkfolder-chip gel-aero-blue"], ["++PR%:", "++", "span", "gel-mkfolder-chip gel-aero-purple"], ["++PK%:", "++", "span", "gel-mkfolder-chip gel-aero-pink"], ["++W%:", "++", "span", "gel-mkfolder-chip gel-aero-white"], ["++FG%:", "++", "span", "gel-mkfolder-chip gel-aero-fog"], ["++SL%:", "++", "span", "gel-mkfolder-chip gel-aero-slate"], ["++BK%:", "++", "span", "gel-mkfolder-chip gel-aero-black"], ["++R?:", "++", "span", "gel-mknotch-chip gel-aero-red"], ["++O?:", "++", "span", "gel-mknotch-chip gel-aero-orange"], ["++GL?:", "++", "span", "gel-mknotch-chip gel-aero-gold"], ["++Y?:", "++", "span", "gel-mknotch-chip gel-aero-yellow"], ["++L?:", "++", "span", "gel-mknotch-chip gel-aero-lime"], ["++G?:", "++", "span", "gel-mknotch-chip gel-aero-green"], ["++TU?:", "++", "span", "gel-mknotch-chip gel-aero-turquoise"], ["++T?:", "++", "span", "gel-mknotch-chip gel-aero-teal"], ["++C?:", "++", "span", "gel-mknotch-chip gel-aero-cyan"], ["++B?:", "++", "span", "gel-mknotch-chip gel-aero-blue"], ["++PR?:", "++", "span", "gel-mknotch-chip gel-aero-purple"], ["++PK?:", "++", "span", "gel-mknotch-chip gel-aero-pink"], ["++W?:", "++", "span", "gel-mknotch-chip gel-aero-white"], ["++FG?:", "++", "span", "gel-mknotch-chip gel-aero-fog"], ["++SL?:", "++", "span", "gel-mknotch-chip gel-aero-slate"], ["++BK?:", "++", "span", "gel-mknotch-chip gel-aero-black"], ["++R*:", "++", "span", "gel-mkticket-chip gel-aero-red"], ["++O*:", "++", "span", "gel-mkticket-chip gel-aero-orange"], ["++GL*:", "++", "span", "gel-mkticket-chip gel-aero-gold"], ["++Y*:", "++", "span", "gel-mkticket-chip gel-aero-yellow"], ["++L*:", "++", "span", "gel-mkticket-chip gel-aero-lime"], ["++G*:", "++", "span", "gel-mkticket-chip gel-aero-green"], ["++TU*:", "++", "span", "gel-mkticket-chip gel-aero-turquoise"], ["++T*:", "++", "span", "gel-mkticket-chip gel-aero-teal"], ["++C*:", "++", "span", "gel-mkticket-chip gel-aero-cyan"], ["++B*:", "++", "span", "gel-mkticket-chip gel-aero-blue"], ["++PR*:", "++", "span", "gel-mkticket-chip gel-aero-purple"], ["++PK*:", "++", "span", "gel-mkticket-chip gel-aero-pink"], ["++W*:", "++", "span", "gel-mkticket-chip gel-aero-white"], ["++FG*:", "++", "span", "gel-mkticket-chip gel-aero-fog"], ["++SL*:", "++", "span", "gel-mkticket-chip gel-aero-slate"], ["++BK*:", "++", "span", "gel-mkticket-chip gel-aero-black"], ["++R#:", "++", "span", "gel-mkoutline-chip gel-aero-red"], ["++O#:", "++", "span", "gel-mkoutline-chip gel-aero-orange"], ["++GL#:", "++", "span", "gel-mkoutline-chip gel-aero-gold"], ["++Y#:", "++", "span", "gel-mkoutline-chip gel-aero-yellow"], ["++L#:", "++", "span", "gel-mkoutline-chip gel-aero-lime"], ["++G#:", "++", "span", "gel-mkoutline-chip gel-aero-green"], ["++TU#:", "++", "span", "gel-mkoutline-chip gel-aero-turquoise"], ["++T#:", "++", "span", "gel-mkoutline-chip gel-aero-teal"], ["++C#:", "++", "span", "gel-mkoutline-chip gel-aero-cyan"], ["++B#:", "++", "span", "gel-mkoutline-chip gel-aero-blue"], ["++PR#:", "++", "span", "gel-mkoutline-chip gel-aero-purple"], ["++PK#:", "++", "span", "gel-mkoutline-chip gel-aero-pink"], ["++W#:", "++", "span", "gel-mkoutline-chip gel-aero-white"], ["++FG#:", "++", "span", "gel-mkoutline-chip gel-aero-fog"], ["++SL#:", "++", "span", "gel-mkoutline-chip gel-aero-slate"], ["++BK#:", "++", "span", "gel-mkoutline-chip gel-aero-black"], ["++R-:", "++", "span", "gel-mkoffset-chip gel-aero-red"], ["++O-:", "++", "span", "gel-mkoffset-chip gel-aero-orange"], ["++GL-:", "++", "span", "gel-mkoffset-chip gel-aero-gold"], ["++Y-:", "++", "span", "gel-mkoffset-chip gel-aero-yellow"], ["++L-:", "++", "span", "gel-mkoffset-chip gel-aero-lime"], ["++G-:", "++", "span", "gel-mkoffset-chip gel-aero-green"], ["++TU-:", "++", "span", "gel-mkoffset-chip gel-aero-turquoise"], ["++T-:", "++", "span", "gel-mkoffset-chip gel-aero-teal"], ["++C-:", "++", "span", "gel-mkoffset-chip gel-aero-cyan"], ["++B-:", "++", "span", "gel-mkoffset-chip gel-aero-blue"], ["++PR-:", "++", "span", "gel-mkoffset-chip gel-aero-purple"], ["++PK-:", "++", "span", "gel-mkoffset-chip gel-aero-pink"], ["++W-:", "++", "span", "gel-mkoffset-chip gel-aero-white"], ["++FG-:", "++", "span", "gel-mkoffset-chip gel-aero-fog"], ["++SL-:", "++", "span", "gel-mkoffset-chip gel-aero-slate"], ["++BK-:", "++", "span", "gel-mkoffset-chip gel-aero-black"], ["++R/:", "++", "span", "gel-mkmisprint-chip gel-aero-red"], ["++O/:", "++", "span", "gel-mkmisprint-chip gel-aero-orange"], ["++GL/:", "++", "span", "gel-mkmisprint-chip gel-aero-gold"], ["++Y/:", "++", "span", "gel-mkmisprint-chip gel-aero-yellow"], ["++L/:", "++", "span", "gel-mkmisprint-chip gel-aero-lime"], ["++G/:", "++", "span", "gel-mkmisprint-chip gel-aero-green"], ["++TU/:", "++", "span", "gel-mkmisprint-chip gel-aero-turquoise"], ["++T/:", "++", "span", "gel-mkmisprint-chip gel-aero-teal"], ["++C/:", "++", "span", "gel-mkmisprint-chip gel-aero-cyan"], ["++B/:", "++", "span", "gel-mkmisprint-chip gel-aero-blue"], ["++PR/:", "++", "span", "gel-mkmisprint-chip gel-aero-purple"], ["++PK/:", "++", "span", "gel-mkmisprint-chip gel-aero-pink"], ["++W/:", "++", "span", "gel-mkmisprint-chip gel-aero-white"], ["++FG/:", "++", "span", "gel-mkmisprint-chip gel-aero-fog"], ["++SL/:", "++", "span", "gel-mkmisprint-chip gel-aero-slate"], ["++BK/:", "++", "span", "gel-mkmisprint-chip gel-aero-black"], ["++R.:", "++", "span", "gel-mkframe-chip gel-aero-red"], ["++O.:", "++", "span", "gel-mkframe-chip gel-aero-orange"], ["++GL.:", "++", "span", "gel-mkframe-chip gel-aero-gold"], ["++Y.:", "++", "span", "gel-mkframe-chip gel-aero-yellow"], ["++L.:", "++", "span", "gel-mkframe-chip gel-aero-lime"], ["++G.:", "++", "span", "gel-mkframe-chip gel-aero-green"], ["++TU.:", "++", "span", "gel-mkframe-chip gel-aero-turquoise"], ["++T.:", "++", "span", "gel-mkframe-chip gel-aero-teal"], ["++C.:", "++", "span", "gel-mkframe-chip gel-aero-cyan"], ["++B.:", "++", "span", "gel-mkframe-chip gel-aero-blue"], ["++PR.:", "++", "span", "gel-mkframe-chip gel-aero-purple"], ["++PK.:", "++", "span", "gel-mkframe-chip gel-aero-pink"], ["++W.:", "++", "span", "gel-mkframe-chip gel-aero-white"], ["++FG.:", "++", "span", "gel-mkframe-chip gel-aero-fog"], ["++SL.:", "++", "span", "gel-mkframe-chip gel-aero-slate"], ["++BK.:", "++", "span", "gel-mkframe-chip gel-aero-black"], ["++R,:", "++", "span", "gel-mkglowline-chip gel-aero-red"], ["++O,:", "++", "span", "gel-mkglowline-chip gel-aero-orange"], ["++GL,:", "++", "span", "gel-mkglowline-chip gel-aero-gold"], ["++Y,:", "++", "span", "gel-mkglowline-chip gel-aero-yellow"], ["++L,:", "++", "span", "gel-mkglowline-chip gel-aero-lime"], ["++G,:", "++", "span", "gel-mkglowline-chip gel-aero-green"], ["++TU,:", "++", "span", "gel-mkglowline-chip gel-aero-turquoise"], ["++T,:", "++", "span", "gel-mkglowline-chip gel-aero-teal"], ["++C,:", "++", "span", "gel-mkglowline-chip gel-aero-cyan"], ["++B,:", "++", "span", "gel-mkglowline-chip gel-aero-blue"], ["++PR,:", "++", "span", "gel-mkglowline-chip gel-aero-purple"], ["++PK,:", "++", "span", "gel-mkglowline-chip gel-aero-pink"], ["++W,:", "++", "span", "gel-mkglowline-chip gel-aero-white"], ["++FG,:", "++", "span", "gel-mkglowline-chip gel-aero-fog"], ["++SL,:", "++", "span", "gel-mkglowline-chip gel-aero-slate"], ["++BK,:", "++", "span", "gel-mkglowline-chip gel-aero-black"], ["++R;:", "++", "span", "gel-mkblock-chip gel-aero-red"], ["++O;:", "++", "span", "gel-mkblock-chip gel-aero-orange"], ["++GL;:", "++", "span", "gel-mkblock-chip gel-aero-gold"], ["++Y;:", "++", "span", "gel-mkblock-chip gel-aero-yellow"], ["++L;:", "++", "span", "gel-mkblock-chip gel-aero-lime"], ["++G;:", "++", "span", "gel-mkblock-chip gel-aero-green"], ["++TU;:", "++", "span", "gel-mkblock-chip gel-aero-turquoise"], ["++T;:", "++", "span", "gel-mkblock-chip gel-aero-teal"], ["++C;:", "++", "span", "gel-mkblock-chip gel-aero-cyan"], ["++B;:", "++", "span", "gel-mkblock-chip gel-aero-blue"], ["++PR;:", "++", "span", "gel-mkblock-chip gel-aero-purple"], ["++PK;:", "++", "span", "gel-mkblock-chip gel-aero-pink"], ["++W;:", "++", "span", "gel-mkblock-chip gel-aero-white"], ["++FG;:", "++", "span", "gel-mkblock-chip gel-aero-fog"], ["++SL;:", "++", "span", "gel-mkblock-chip gel-aero-slate"], ["++BK;:", "++", "span", "gel-mkblock-chip gel-aero-black"], ["++R&:", "++", "span", "gel-mkhalf-chip gel-aero-red"], ["++O&:", "++", "span", "gel-mkhalf-chip gel-aero-orange"], ["++GL&:", "++", "span", "gel-mkhalf-chip gel-aero-gold"], ["++Y&:", "++", "span", "gel-mkhalf-chip gel-aero-yellow"], ["++L&:", "++", "span", "gel-mkhalf-chip gel-aero-lime"], ["++G&:", "++", "span", "gel-mkhalf-chip gel-aero-green"], ["++TU&:", "++", "span", "gel-mkhalf-chip gel-aero-turquoise"], ["++T&:", "++", "span", "gel-mkhalf-chip gel-aero-teal"], ["++C&:", "++", "span", "gel-mkhalf-chip gel-aero-cyan"], ["++B&:", "++", "span", "gel-mkhalf-chip gel-aero-blue"], ["++PR&:", "++", "span", "gel-mkhalf-chip gel-aero-purple"], ["++PK&:", "++", "span", "gel-mkhalf-chip gel-aero-pink"], ["++W&:", "++", "span", "gel-mkhalf-chip gel-aero-white"], ["++FG&:", "++", "span", "gel-mkhalf-chip gel-aero-fog"], ["++SL&:", "++", "span", "gel-mkhalf-chip gel-aero-slate"], ["++BK&:", "++", "span", "gel-mkhalf-chip gel-aero-black"], ["++R+:", "++", "span", "gel-mkspot-chip gel-aero-red"], ["++O+:", "++", "span", "gel-mkspot-chip gel-aero-orange"], ["++GL+:", "++", "span", "gel-mkspot-chip gel-aero-gold"], ["++Y+:", "++", "span", "gel-mkspot-chip gel-aero-yellow"], ["++L+:", "++", "span", "gel-mkspot-chip gel-aero-lime"], ["++G+:", "++", "span", "gel-mkspot-chip gel-aero-green"], ["++TU+:", "++", "span", "gel-mkspot-chip gel-aero-turquoise"], ["++T+:", "++", "span", "gel-mkspot-chip gel-aero-teal"], ["++C+:", "++", "span", "gel-mkspot-chip gel-aero-cyan"], ["++B+:", "++", "span", "gel-mkspot-chip gel-aero-blue"], ["++PR+:", "++", "span", "gel-mkspot-chip gel-aero-purple"], ["++PK+:", "++", "span", "gel-mkspot-chip gel-aero-pink"], ["++W+:", "++", "span", "gel-mkspot-chip gel-aero-white"], ["++FG+:", "++", "span", "gel-mkspot-chip gel-aero-fog"], ["++SL+:", "++", "span", "gel-mkspot-chip gel-aero-slate"], ["++BK+:", "++", "span", "gel-mkspot-chip gel-aero-black"], ["++R$:", "++", "span", "gel-mkglass-chip gel-aero-red"], ["++O$:", "++", "span", "gel-mkglass-chip gel-aero-orange"], ["++GL$:", "++", "span", "gel-mkglass-chip gel-aero-gold"], ["++Y$:", "++", "span", "gel-mkglass-chip gel-aero-yellow"], ["++L$:", "++", "span", "gel-mkglass-chip gel-aero-lime"], ["++G$:", "++", "span", "gel-mkglass-chip gel-aero-green"], ["++TU$:", "++", "span", "gel-mkglass-chip gel-aero-turquoise"], ["++T$:", "++", "span", "gel-mkglass-chip gel-aero-teal"], ["++C$:", "++", "span", "gel-mkglass-chip gel-aero-cyan"], ["++B$:", "++", "span", "gel-mkglass-chip gel-aero-blue"], ["++PR$:", "++", "span", "gel-mkglass-chip gel-aero-purple"], ["++PK$:", "++", "span", "gel-mkglass-chip gel-aero-pink"], ["++W$:", "++", "span", "gel-mkglass-chip gel-aero-white"], ["++FG$:", "++", "span", "gel-mkglass-chip gel-aero-fog"], ["++SL$:", "++", "span", "gel-mkglass-chip gel-aero-slate"], ["++BK$:", "++", "span", "gel-mkglass-chip gel-aero-black"], ["++R@:", "++", "span", "gel-mkpen-chip gel-aero-red"], ["++O@:", "++", "span", "gel-mkpen-chip gel-aero-orange"], ["++GL@:", "++", "span", "gel-mkpen-chip gel-aero-gold"], ["++Y@:", "++", "span", "gel-mkpen-chip gel-aero-yellow"], ["++L@:", "++", "span", "gel-mkpen-chip gel-aero-lime"], ["++G@:", "++", "span", "gel-mkpen-chip gel-aero-green"], ["++TU@:", "++", "span", "gel-mkpen-chip gel-aero-turquoise"], ["++T@:", "++", "span", "gel-mkpen-chip gel-aero-teal"], ["++C@:", "++", "span", "gel-mkpen-chip gel-aero-cyan"], ["++B@:", "++", "span", "gel-mkpen-chip gel-aero-blue"], ["++PR@:", "++", "span", "gel-mkpen-chip gel-aero-purple"], ["++PK@:", "++", "span", "gel-mkpen-chip gel-aero-pink"], ["++W@:", "++", "span", "gel-mkpen-chip gel-aero-white"], ["++FG@:", "++", "span", "gel-mkpen-chip gel-aero-fog"], ["++SL@:", "++", "span", "gel-mkpen-chip gel-aero-slate"], ["++BK@:", "++", "span", "gel-mkpen-chip gel-aero-black"], ["++R_:", "++", "span", "gel-mkquote-chip gel-aero-red"], ["++O_:", "++", "span", "gel-mkquote-chip gel-aero-orange"], ["++GL_:", "++", "span", "gel-mkquote-chip gel-aero-gold"], ["++Y_:", "++", "span", "gel-mkquote-chip gel-aero-yellow"], ["++L_:", "++", "span", "gel-mkquote-chip gel-aero-lime"], ["++G_:", "++", "span", "gel-mkquote-chip gel-aero-green"], ["++TU_:", "++", "span", "gel-mkquote-chip gel-aero-turquoise"], ["++T_:", "++", "span", "gel-mkquote-chip gel-aero-teal"], ["++C_:", "++", "span", "gel-mkquote-chip gel-aero-cyan"], ["++B_:", "++", "span", "gel-mkquote-chip gel-aero-blue"], ["++PR_:", "++", "span", "gel-mkquote-chip gel-aero-purple"], ["++PK_:", "++", "span", "gel-mkquote-chip gel-aero-pink"], ["++W_:", "++", "span", "gel-mkquote-chip gel-aero-white"], ["++FG_:", "++", "span", "gel-mkquote-chip gel-aero-fog"], ["++SL_:", "++", "span", "gel-mkquote-chip gel-aero-slate"], ["++BK_:", "++", "span", "gel-mkquote-chip gel-aero-black"], ["++R1:", "++", "span", "gel-mkstar-chip gel-aero-red"], ["++O1:", "++", "span", "gel-mkstar-chip gel-aero-orange"], ["++GL1:", "++", "span", "gel-mkstar-chip gel-aero-gold"], ["++Y1:", "++", "span", "gel-mkstar-chip gel-aero-yellow"], ["++L1:", "++", "span", "gel-mkstar-chip gel-aero-lime"], ["++G1:", "++", "span", "gel-mkstar-chip gel-aero-green"], ["++TU1:", "++", "span", "gel-mkstar-chip gel-aero-turquoise"], ["++T1:", "++", "span", "gel-mkstar-chip gel-aero-teal"], ["++C1:", "++", "span", "gel-mkstar-chip gel-aero-cyan"], ["++B1:", "++", "span", "gel-mkstar-chip gel-aero-blue"], ["++PR1:", "++", "span", "gel-mkstar-chip gel-aero-purple"], ["++PK1:", "++", "span", "gel-mkstar-chip gel-aero-pink"], ["++W1:", "++", "span", "gel-mkstar-chip gel-aero-white"], ["++FG1:", "++", "span", "gel-mkstar-chip gel-aero-fog"], ["++SL1:", "++", "span", "gel-mkstar-chip gel-aero-slate"], ["++BK1:", "++", "span", "gel-mkstar-chip gel-aero-black"], ["++R2:", "++", "span", "gel-mkrough-chip gel-aero-red"], ["++O2:", "++", "span", "gel-mkrough-chip gel-aero-orange"], ["++GL2:", "++", "span", "gel-mkrough-chip gel-aero-gold"], ["++Y2:", "++", "span", "gel-mkrough-chip gel-aero-yellow"], ["++L2:", "++", "span", "gel-mkrough-chip gel-aero-lime"], ["++G2:", "++", "span", "gel-mkrough-chip gel-aero-green"], ["++TU2:", "++", "span", "gel-mkrough-chip gel-aero-turquoise"], ["++T2:", "++", "span", "gel-mkrough-chip gel-aero-teal"], ["++C2:", "++", "span", "gel-mkrough-chip gel-aero-cyan"], ["++B2:", "++", "span", "gel-mkrough-chip gel-aero-blue"], ["++PR2:", "++", "span", "gel-mkrough-chip gel-aero-purple"], ["++PK2:", "++", "span", "gel-mkrough-chip gel-aero-pink"], ["++W2:", "++", "span", "gel-mkrough-chip gel-aero-white"], ["++FG2:", "++", "span", "gel-mkrough-chip gel-aero-fog"], ["++SL2:", "++", "span", "gel-mkrough-chip gel-aero-slate"], ["++BK2:", "++", "span", "gel-mkrough-chip gel-aero-black"], ["++R3:", "++", "span", "gel-mkhatch-chip gel-aero-red"], ["++O3:", "++", "span", "gel-mkhatch-chip gel-aero-orange"], ["++GL3:", "++", "span", "gel-mkhatch-chip gel-aero-gold"], ["++Y3:", "++", "span", "gel-mkhatch-chip gel-aero-yellow"], ["++L3:", "++", "span", "gel-mkhatch-chip gel-aero-lime"], ["++G3:", "++", "span", "gel-mkhatch-chip gel-aero-green"], ["++TU3:", "++", "span", "gel-mkhatch-chip gel-aero-turquoise"], ["++T3:", "++", "span", "gel-mkhatch-chip gel-aero-teal"], ["++C3:", "++", "span", "gel-mkhatch-chip gel-aero-cyan"], ["++B3:", "++", "span", "gel-mkhatch-chip gel-aero-blue"], ["++PR3:", "++", "span", "gel-mkhatch-chip gel-aero-purple"], ["++PK3:", "++", "span", "gel-mkhatch-chip gel-aero-pink"], ["++W3:", "++", "span", "gel-mkhatch-chip gel-aero-white"], ["++FG3:", "++", "span", "gel-mkhatch-chip gel-aero-fog"], ["++SL3:", "++", "span", "gel-mkhatch-chip gel-aero-slate"], ["++BK3:", "++", "span", "gel-mkhatch-chip gel-aero-black"], ["++R4:", "++", "span", "gel-mkfade-chip gel-aero-red"], ["++O4:", "++", "span", "gel-mkfade-chip gel-aero-orange"], ["++GL4:", "++", "span", "gel-mkfade-chip gel-aero-gold"], ["++Y4:", "++", "span", "gel-mkfade-chip gel-aero-yellow"], ["++L4:", "++", "span", "gel-mkfade-chip gel-aero-lime"], ["++G4:", "++", "span", "gel-mkfade-chip gel-aero-green"], ["++TU4:", "++", "span", "gel-mkfade-chip gel-aero-turquoise"], ["++T4:", "++", "span", "gel-mkfade-chip gel-aero-teal"], ["++C4:", "++", "span", "gel-mkfade-chip gel-aero-cyan"], ["++B4:", "++", "span", "gel-mkfade-chip gel-aero-blue"], ["++PR4:", "++", "span", "gel-mkfade-chip gel-aero-purple"], ["++PK4:", "++", "span", "gel-mkfade-chip gel-aero-pink"], ["++W4:", "++", "span", "gel-mkfade-chip gel-aero-white"], ["++FG4:", "++", "span", "gel-mkfade-chip gel-aero-fog"], ["++SL4:", "++", "span", "gel-mkfade-chip gel-aero-slate"], ["++BK4:", "++", "span", "gel-mkfade-chip gel-aero-black"], ["++R5:", "++", "span", "gel-mkcapsule-chip gel-aero-red"], ["++O5:", "++", "span", "gel-mkcapsule-chip gel-aero-orange"], ["++GL5:", "++", "span", "gel-mkcapsule-chip gel-aero-gold"], ["++Y5:", "++", "span", "gel-mkcapsule-chip gel-aero-yellow"], ["++L5:", "++", "span", "gel-mkcapsule-chip gel-aero-lime"], ["++G5:", "++", "span", "gel-mkcapsule-chip gel-aero-green"], ["++TU5:", "++", "span", "gel-mkcapsule-chip gel-aero-turquoise"], ["++T5:", "++", "span", "gel-mkcapsule-chip gel-aero-teal"], ["++C5:", "++", "span", "gel-mkcapsule-chip gel-aero-cyan"], ["++B5:", "++", "span", "gel-mkcapsule-chip gel-aero-blue"], ["++PR5:", "++", "span", "gel-mkcapsule-chip gel-aero-purple"], ["++PK5:", "++", "span", "gel-mkcapsule-chip gel-aero-pink"], ["++W5:", "++", "span", "gel-mkcapsule-chip gel-aero-white"], ["++FG5:", "++", "span", "gel-mkcapsule-chip gel-aero-fog"], ["++SL5:", "++", "span", "gel-mkcapsule-chip gel-aero-slate"], ["++BK5:", "++", "span", "gel-mkcapsule-chip gel-aero-black"], ["++R6:", "++", "span", "gel-mkribbon-chip gel-aero-red"], ["++O6:", "++", "span", "gel-mkribbon-chip gel-aero-orange"], ["++GL6:", "++", "span", "gel-mkribbon-chip gel-aero-gold"], ["++Y6:", "++", "span", "gel-mkribbon-chip gel-aero-yellow"], ["++L6:", "++", "span", "gel-mkribbon-chip gel-aero-lime"], ["++G6:", "++", "span", "gel-mkribbon-chip gel-aero-green"], ["++TU6:", "++", "span", "gel-mkribbon-chip gel-aero-turquoise"], ["++T6:", "++", "span", "gel-mkribbon-chip gel-aero-teal"], ["++C6:", "++", "span", "gel-mkribbon-chip gel-aero-cyan"], ["++B6:", "++", "span", "gel-mkribbon-chip gel-aero-blue"], ["++PR6:", "++", "span", "gel-mkribbon-chip gel-aero-purple"], ["++PK6:", "++", "span", "gel-mkribbon-chip gel-aero-pink"], ["++W6:", "++", "span", "gel-mkribbon-chip gel-aero-white"], ["++FG6:", "++", "span", "gel-mkribbon-chip gel-aero-fog"], ["++SL6:", "++", "span", "gel-mkribbon-chip gel-aero-slate"], ["++BK6:", "++", "span", "gel-mkribbon-chip gel-aero-black"], ["++R7:", "++", "span", "gel-mksticker-chip gel-aero-red"], ["++O7:", "++", "span", "gel-mksticker-chip gel-aero-orange"], ["++GL7:", "++", "span", "gel-mksticker-chip gel-aero-gold"], ["++Y7:", "++", "span", "gel-mksticker-chip gel-aero-yellow"], ["++L7:", "++", "span", "gel-mksticker-chip gel-aero-lime"], ["++G7:", "++", "span", "gel-mksticker-chip gel-aero-green"], ["++TU7:", "++", "span", "gel-mksticker-chip gel-aero-turquoise"], ["++T7:", "++", "span", "gel-mksticker-chip gel-aero-teal"], ["++C7:", "++", "span", "gel-mksticker-chip gel-aero-cyan"], ["++B7:", "++", "span", "gel-mksticker-chip gel-aero-blue"], ["++PR7:", "++", "span", "gel-mksticker-chip gel-aero-purple"], ["++PK7:", "++", "span", "gel-mksticker-chip gel-aero-pink"], ["++W7:", "++", "span", "gel-mksticker-chip gel-aero-white"], ["++FG7:", "++", "span", "gel-mksticker-chip gel-aero-fog"], ["++SL7:", "++", "span", "gel-mksticker-chip gel-aero-slate"], ["++BK7:", "++", "span", "gel-mksticker-chip gel-aero-black"], ["++R:(", "++", "span", "gel-eozipper-chip gel-aero-red"], ["++O:(", "++", "span", "gel-eozipper-chip gel-aero-orange"], ["++GL:(", "++", "span", "gel-eozipper-chip gel-aero-gold"], ["++Y:(", "++", "span", "gel-eozipper-chip gel-aero-yellow"], ["++L:(", "++", "span", "gel-eozipper-chip gel-aero-lime"], ["++G:(", "++", "span", "gel-eozipper-chip gel-aero-green"], ["++TU:(", "++", "span", "gel-eozipper-chip gel-aero-turquoise"], ["++T:(", "++", "span", "gel-eozipper-chip gel-aero-teal"], ["++C:(", "++", "span", "gel-eozipper-chip gel-aero-cyan"], ["++B:(", "++", "span", "gel-eozipper-chip gel-aero-blue"], ["++PR:(", "++", "span", "gel-eozipper-chip gel-aero-purple"], ["++PK:(", "++", "span", "gel-eozipper-chip gel-aero-pink"], ["++W:(", "++", "span", "gel-eozipper-chip gel-aero-white"], ["++FG:(", "++", "span", "gel-eozipper-chip gel-aero-fog"], ["++SL:(", "++", "span", "gel-eozipper-chip gel-aero-slate"], ["++BK:(", "++", "span", "gel-eozipper-chip gel-aero-black"], ["++R.(", "++", "span", "gel-eobattery-chip gel-aero-red"], ["++O.(", "++", "span", "gel-eobattery-chip gel-aero-orange"], ["++GL.(", "++", "span", "gel-eobattery-chip gel-aero-gold"], ["++Y.(", "++", "span", "gel-eobattery-chip gel-aero-yellow"], ["++L.(", "++", "span", "gel-eobattery-chip gel-aero-lime"], ["++G.(", "++", "span", "gel-eobattery-chip gel-aero-green"], ["++TU.(", "++", "span", "gel-eobattery-chip gel-aero-turquoise"], ["++T.(", "++", "span", "gel-eobattery-chip gel-aero-teal"], ["++C.(", "++", "span", "gel-eobattery-chip gel-aero-cyan"], ["++B.(", "++", "span", "gel-eobattery-chip gel-aero-blue"], ["++PR.(", "++", "span", "gel-eobattery-chip gel-aero-purple"], ["++PK.(", "++", "span", "gel-eobattery-chip gel-aero-pink"], ["++W.(", "++", "span", "gel-eobattery-chip gel-aero-white"], ["++FG.(", "++", "span", "gel-eobattery-chip gel-aero-fog"], ["++SL.(", "++", "span", "gel-eobattery-chip gel-aero-slate"], ["++BK.(", "++", "span", "gel-eobattery-chip gel-aero-black"], ["++R=(", "++", "span", "gel-wtwave-chip gel-aero-red"], ["++O=(", "++", "span", "gel-wtwave-chip gel-aero-orange"], ["++GL=(", "++", "span", "gel-wtwave-chip gel-aero-gold"], ["++Y=(", "++", "span", "gel-wtwave-chip gel-aero-yellow"], ["++L=(", "++", "span", "gel-wtwave-chip gel-aero-lime"], ["++G=(", "++", "span", "gel-wtwave-chip gel-aero-green"], ["++TU=(", "++", "span", "gel-wtwave-chip gel-aero-turquoise"], ["++T=(", "++", "span", "gel-wtwave-chip gel-aero-teal"], ["++C=(", "++", "span", "gel-wtwave-chip gel-aero-cyan"], ["++B=(", "++", "span", "gel-wtwave-chip gel-aero-blue"], ["++PR=(", "++", "span", "gel-wtwave-chip gel-aero-purple"], ["++PK=(", "++", "span", "gel-wtwave-chip gel-aero-pink"], ["++W=(", "++", "span", "gel-wtwave-chip gel-aero-white"], ["++FG=(", "++", "span", "gel-wtwave-chip gel-aero-fog"], ["++SL=(", "++", "span", "gel-wtwave-chip gel-aero-slate"], ["++BK=(", "++", "span", "gel-wtwave-chip gel-aero-black"], ["++R~(", "++", "span", "gel-wtclown-chip gel-aero-red"], ["++O~(", "++", "span", "gel-wtclown-chip gel-aero-orange"], ["++GL~(", "++", "span", "gel-wtclown-chip gel-aero-gold"], ["++Y~(", "++", "span", "gel-wtclown-chip gel-aero-yellow"], ["++L~(", "++", "span", "gel-wtclown-chip gel-aero-lime"], ["++G~(", "++", "span", "gel-wtclown-chip gel-aero-green"], ["++TU~(", "++", "span", "gel-wtclown-chip gel-aero-turquoise"], ["++T~(", "++", "span", "gel-wtclown-chip gel-aero-teal"], ["++C~(", "++", "span", "gel-wtclown-chip gel-aero-cyan"], ["++B~(", "++", "span", "gel-wtclown-chip gel-aero-blue"], ["++PR~(", "++", "span", "gel-wtclown-chip gel-aero-purple"], ["++PK~(", "++", "span", "gel-wtclown-chip gel-aero-pink"], ["++W~(", "++", "span", "gel-wtclown-chip gel-aero-white"], ["++FG~(", "++", "span", "gel-wtclown-chip gel-aero-fog"], ["++SL~(", "++", "span", "gel-wtclown-chip gel-aero-slate"], ["++BK~(", "++", "span", "gel-wtclown-chip gel-aero-black"], ["++R^(", "++", "span", "gel-wtroad-chip gel-aero-red"], ["++O^(", "++", "span", "gel-wtroad-chip gel-aero-orange"], ["++GL^(", "++", "span", "gel-wtroad-chip gel-aero-gold"], ["++Y^(", "++", "span", "gel-wtroad-chip gel-aero-yellow"], ["++L^(", "++", "span", "gel-wtroad-chip gel-aero-lime"], ["++G^(", "++", "span", "gel-wtroad-chip gel-aero-green"], ["++TU^(", "++", "span", "gel-wtroad-chip gel-aero-turquoise"], ["++T^(", "++", "span", "gel-wtroad-chip gel-aero-teal"], ["++C^(", "++", "span", "gel-wtroad-chip gel-aero-cyan"], ["++B^(", "++", "span", "gel-wtroad-chip gel-aero-blue"], ["++PR^(", "++", "span", "gel-wtroad-chip gel-aero-purple"], ["++PK^(", "++", "span", "gel-wtroad-chip gel-aero-pink"], ["++W^(", "++", "span", "gel-wtroad-chip gel-aero-white"], ["++FG^(", "++", "span", "gel-wtroad-chip gel-aero-fog"], ["++SL^(", "++", "span", "gel-wtroad-chip gel-aero-slate"], ["++BK^(", "++", "span", "gel-wtroad-chip gel-aero-black"], ["++R!(", "++", "span", "gel-wttitle-chip gel-aero-red"], ["++O!(", "++", "span", "gel-wttitle-chip gel-aero-orange"], ["++GL!(", "++", "span", "gel-wttitle-chip gel-aero-gold"], ["++Y!(", "++", "span", "gel-wttitle-chip gel-aero-yellow"], ["++L!(", "++", "span", "gel-wttitle-chip gel-aero-lime"], ["++G!(", "++", "span", "gel-wttitle-chip gel-aero-green"], ["++TU!(", "++", "span", "gel-wttitle-chip gel-aero-turquoise"], ["++T!(", "++", "span", "gel-wttitle-chip gel-aero-teal"], ["++C!(", "++", "span", "gel-wttitle-chip gel-aero-cyan"], ["++B!(", "++", "span", "gel-wttitle-chip gel-aero-blue"], ["++PR!(", "++", "span", "gel-wttitle-chip gel-aero-purple"], ["++PK!(", "++", "span", "gel-wttitle-chip gel-aero-pink"], ["++W!(", "++", "span", "gel-wttitle-chip gel-aero-white"], ["++FG!(", "++", "span", "gel-wttitle-chip gel-aero-fog"], ["++SL!(", "++", "span", "gel-wttitle-chip gel-aero-slate"], ["++BK!(", "++", "span", "gel-wttitle-chip gel-aero-black"], ["++R%(", "++", "span", "gel-wtdrops-chip gel-aero-red"], ["++O%(", "++", "span", "gel-wtdrops-chip gel-aero-orange"], ["++GL%(", "++", "span", "gel-wtdrops-chip gel-aero-gold"], ["++Y%(", "++", "span", "gel-wtdrops-chip gel-aero-yellow"], ["++L%(", "++", "span", "gel-wtdrops-chip gel-aero-lime"], ["++G%(", "++", "span", "gel-wtdrops-chip gel-aero-green"], ["++TU%(", "++", "span", "gel-wtdrops-chip gel-aero-turquoise"], ["++T%(", "++", "span", "gel-wtdrops-chip gel-aero-teal"], ["++C%(", "++", "span", "gel-wtdrops-chip gel-aero-cyan"], ["++B%(", "++", "span", "gel-wtdrops-chip gel-aero-blue"], ["++PR%(", "++", "span", "gel-wtdrops-chip gel-aero-purple"], ["++PK%(", "++", "span", "gel-wtdrops-chip gel-aero-pink"], ["++W%(", "++", "span", "gel-wtdrops-chip gel-aero-white"], ["++FG%(", "++", "span", "gel-wtdrops-chip gel-aero-fog"], ["++SL%(", "++", "span", "gel-wtdrops-chip gel-aero-slate"], ["++BK%(", "++", "span", "gel-wtdrops-chip gel-aero-black"], ["++R?(", "++", "span", "gel-wtshell-chip gel-aero-red"], ["++O?(", "++", "span", "gel-wtshell-chip gel-aero-orange"], ["++GL?(", "++", "span", "gel-wtshell-chip gel-aero-gold"], ["++Y?(", "++", "span", "gel-wtshell-chip gel-aero-yellow"], ["++L?(", "++", "span", "gel-wtshell-chip gel-aero-lime"], ["++G?(", "++", "span", "gel-wtshell-chip gel-aero-green"], ["++TU?(", "++", "span", "gel-wtshell-chip gel-aero-turquoise"], ["++T?(", "++", "span", "gel-wtshell-chip gel-aero-teal"], ["++C?(", "++", "span", "gel-wtshell-chip gel-aero-cyan"], ["++B?(", "++", "span", "gel-wtshell-chip gel-aero-blue"], ["++PR?(", "++", "span", "gel-wtshell-chip gel-aero-purple"], ["++PK?(", "++", "span", "gel-wtshell-chip gel-aero-pink"], ["++W?(", "++", "span", "gel-wtshell-chip gel-aero-white"], ["++FG?(", "++", "span", "gel-wtshell-chip gel-aero-fog"], ["++SL?(", "++", "span", "gel-wtshell-chip gel-aero-slate"], ["++BK?(", "++", "span", "gel-wtshell-chip gel-aero-black"], ["++R*(", "++", "span", "gel-wtcoral-chip gel-aero-red"], ["++O*(", "++", "span", "gel-wtcoral-chip gel-aero-orange"], ["++GL*(", "++", "span", "gel-wtcoral-chip gel-aero-gold"], ["++Y*(", "++", "span", "gel-wtcoral-chip gel-aero-yellow"], ["++L*(", "++", "span", "gel-wtcoral-chip gel-aero-lime"], ["++G*(", "++", "span", "gel-wtcoral-chip gel-aero-green"], ["++TU*(", "++", "span", "gel-wtcoral-chip gel-aero-turquoise"], ["++T*(", "++", "span", "gel-wtcoral-chip gel-aero-teal"], ["++C*(", "++", "span", "gel-wtcoral-chip gel-aero-cyan"], ["++B*(", "++", "span", "gel-wtcoral-chip gel-aero-blue"], ["++PR*(", "++", "span", "gel-wtcoral-chip gel-aero-purple"], ["++PK*(", "++", "span", "gel-wtcoral-chip gel-aero-pink"], ["++W*(", "++", "span", "gel-wtcoral-chip gel-aero-white"], ["++FG*(", "++", "span", "gel-wtcoral-chip gel-aero-fog"], ["++SL*(", "++", "span", "gel-wtcoral-chip gel-aero-slate"], ["++BK*(", "++", "span", "gel-wtcoral-chip gel-aero-black"], ["++R#(", "++", "span", "gel-wtlily-chip gel-aero-red"], ["++O#(", "++", "span", "gel-wtlily-chip gel-aero-orange"], ["++GL#(", "++", "span", "gel-wtlily-chip gel-aero-gold"], ["++Y#(", "++", "span", "gel-wtlily-chip gel-aero-yellow"], ["++L#(", "++", "span", "gel-wtlily-chip gel-aero-lime"], ["++G#(", "++", "span", "gel-wtlily-chip gel-aero-green"], ["++TU#(", "++", "span", "gel-wtlily-chip gel-aero-turquoise"], ["++T#(", "++", "span", "gel-wtlily-chip gel-aero-teal"], ["++C#(", "++", "span", "gel-wtlily-chip gel-aero-cyan"], ["++B#(", "++", "span", "gel-wtlily-chip gel-aero-blue"], ["++PR#(", "++", "span", "gel-wtlily-chip gel-aero-purple"], ["++PK#(", "++", "span", "gel-wtlily-chip gel-aero-pink"], ["++W#(", "++", "span", "gel-wtlily-chip gel-aero-white"], ["++FG#(", "++", "span", "gel-wtlily-chip gel-aero-fog"], ["++SL#(", "++", "span", "gel-wtlily-chip gel-aero-slate"], ["++BK#(", "++", "span", "gel-wtlily-chip gel-aero-black"], ["++R-(", "++", "span", "gel-wtsun-chip gel-aero-red"], ["++O-(", "++", "span", "gel-wtsun-chip gel-aero-orange"], ["++GL-(", "++", "span", "gel-wtsun-chip gel-aero-gold"], ["++Y-(", "++", "span", "gel-wtsun-chip gel-aero-yellow"], ["++L-(", "++", "span", "gel-wtsun-chip gel-aero-lime"], ["++G-(", "++", "span", "gel-wtsun-chip gel-aero-green"], ["++TU-(", "++", "span", "gel-wtsun-chip gel-aero-turquoise"], ["++T-(", "++", "span", "gel-wtsun-chip gel-aero-teal"], ["++C-(", "++", "span", "gel-wtsun-chip gel-aero-cyan"], ["++B-(", "++", "span", "gel-wtsun-chip gel-aero-blue"], ["++PR-(", "++", "span", "gel-wtsun-chip gel-aero-purple"], ["++PK-(", "++", "span", "gel-wtsun-chip gel-aero-pink"], ["++W-(", "++", "span", "gel-wtsun-chip gel-aero-white"], ["++FG-(", "++", "span", "gel-wtsun-chip gel-aero-fog"], ["++SL-(", "++", "span", "gel-wtsun-chip gel-aero-slate"], ["++BK-(", "++", "span", "gel-wtsun-chip gel-aero-black"], ["++R/(", "++", "span", "gel-wtpebble-chip gel-aero-red"], ["++O/(", "++", "span", "gel-wtpebble-chip gel-aero-orange"], ["++GL/(", "++", "span", "gel-wtpebble-chip gel-aero-gold"], ["++Y/(", "++", "span", "gel-wtpebble-chip gel-aero-yellow"], ["++L/(", "++", "span", "gel-wtpebble-chip gel-aero-lime"], ["++G/(", "++", "span", "gel-wtpebble-chip gel-aero-green"], ["++TU/(", "++", "span", "gel-wtpebble-chip gel-aero-turquoise"], ["++T/(", "++", "span", "gel-wtpebble-chip gel-aero-teal"], ["++C/(", "++", "span", "gel-wtpebble-chip gel-aero-cyan"], ["++B/(", "++", "span", "gel-wtpebble-chip gel-aero-blue"], ["++PR/(", "++", "span", "gel-wtpebble-chip gel-aero-purple"], ["++PK/(", "++", "span", "gel-wtpebble-chip gel-aero-pink"], ["++W/(", "++", "span", "gel-wtpebble-chip gel-aero-white"], ["++FG/(", "++", "span", "gel-wtpebble-chip gel-aero-fog"], ["++SL/(", "++", "span", "gel-wtpebble-chip gel-aero-slate"], ["++BK/(", "++", "span", "gel-wtpebble-chip gel-aero-black"], ["++R5(", "++", "span", "gel-wtsparkle-chip gel-aero-red"], ["++O5(", "++", "span", "gel-wtsparkle-chip gel-aero-orange"], ["++GL5(", "++", "span", "gel-wtsparkle-chip gel-aero-gold"], ["++Y5(", "++", "span", "gel-wtsparkle-chip gel-aero-yellow"], ["++L5(", "++", "span", "gel-wtsparkle-chip gel-aero-lime"], ["++G5(", "++", "span", "gel-wtsparkle-chip gel-aero-green"], ["++TU5(", "++", "span", "gel-wtsparkle-chip gel-aero-turquoise"], ["++T5(", "++", "span", "gel-wtsparkle-chip gel-aero-teal"], ["++C5(", "++", "span", "gel-wtsparkle-chip gel-aero-cyan"], ["++B5(", "++", "span", "gel-wtsparkle-chip gel-aero-blue"], ["++PR5(", "++", "span", "gel-wtsparkle-chip gel-aero-purple"], ["++PK5(", "++", "span", "gel-wtsparkle-chip gel-aero-pink"], ["++W5(", "++", "span", "gel-wtsparkle-chip gel-aero-white"], ["++FG5(", "++", "span", "gel-wtsparkle-chip gel-aero-fog"], ["++SL5(", "++", "span", "gel-wtsparkle-chip gel-aero-slate"], ["++BK5(", "++", "span", "gel-wtsparkle-chip gel-aero-black"], ["++R6(", "++", "span", "gel-wtskyline-chip gel-aero-red"], ["++O6(", "++", "span", "gel-wtskyline-chip gel-aero-orange"], ["++GL6(", "++", "span", "gel-wtskyline-chip gel-aero-gold"], ["++Y6(", "++", "span", "gel-wtskyline-chip gel-aero-yellow"], ["++L6(", "++", "span", "gel-wtskyline-chip gel-aero-lime"], ["++G6(", "++", "span", "gel-wtskyline-chip gel-aero-green"], ["++TU6(", "++", "span", "gel-wtskyline-chip gel-aero-turquoise"], ["++T6(", "++", "span", "gel-wtskyline-chip gel-aero-teal"], ["++C6(", "++", "span", "gel-wtskyline-chip gel-aero-cyan"], ["++B6(", "++", "span", "gel-wtskyline-chip gel-aero-blue"], ["++PR6(", "++", "span", "gel-wtskyline-chip gel-aero-purple"], ["++PK6(", "++", "span", "gel-wtskyline-chip gel-aero-pink"], ["++W6(", "++", "span", "gel-wtskyline-chip gel-aero-white"], ["++FG6(", "++", "span", "gel-wtskyline-chip gel-aero-fog"], ["++SL6(", "++", "span", "gel-wtskyline-chip gel-aero-slate"], ["++BK6(", "++", "span", "gel-wtskyline-chip gel-aero-black"], ["++R7(", "++", "span", "gel-wtripple-chip gel-aero-red"], ["++O7(", "++", "span", "gel-wtripple-chip gel-aero-orange"], ["++GL7(", "++", "span", "gel-wtripple-chip gel-aero-gold"], ["++Y7(", "++", "span", "gel-wtripple-chip gel-aero-yellow"], ["++L7(", "++", "span", "gel-wtripple-chip gel-aero-lime"], ["++G7(", "++", "span", "gel-wtripple-chip gel-aero-green"], ["++TU7(", "++", "span", "gel-wtripple-chip gel-aero-turquoise"], ["++T7(", "++", "span", "gel-wtripple-chip gel-aero-teal"], ["++C7(", "++", "span", "gel-wtripple-chip gel-aero-cyan"], ["++B7(", "++", "span", "gel-wtripple-chip gel-aero-blue"], ["++PR7(", "++", "span", "gel-wtripple-chip gel-aero-purple"], ["++PK7(", "++", "span", "gel-wtripple-chip gel-aero-pink"], ["++W7(", "++", "span", "gel-wtripple-chip gel-aero-white"], ["++FG7(", "++", "span", "gel-wtripple-chip gel-aero-fog"], ["++SL7(", "++", "span", "gel-wtripple-chip gel-aero-slate"], ["++BK7(", "++", "span", "gel-wtripple-chip gel-aero-black"], ["++R8(", "++", "span", "gel-wtarch-chip gel-aero-red"], ["++O8(", "++", "span", "gel-wtarch-chip gel-aero-orange"], ["++GL8(", "++", "span", "gel-wtarch-chip gel-aero-gold"], ["++Y8(", "++", "span", "gel-wtarch-chip gel-aero-yellow"], ["++L8(", "++", "span", "gel-wtarch-chip gel-aero-lime"], ["++G8(", "++", "span", "gel-wtarch-chip gel-aero-green"], ["++TU8(", "++", "span", "gel-wtarch-chip gel-aero-turquoise"], ["++T8(", "++", "span", "gel-wtarch-chip gel-aero-teal"], ["++C8(", "++", "span", "gel-wtarch-chip gel-aero-cyan"], ["++B8(", "++", "span", "gel-wtarch-chip gel-aero-blue"], ["++PR8(", "++", "span", "gel-wtarch-chip gel-aero-purple"], ["++PK8(", "++", "span", "gel-wtarch-chip gel-aero-pink"], ["++W8(", "++", "span", "gel-wtarch-chip gel-aero-white"], ["++FG8(", "++", "span", "gel-wtarch-chip gel-aero-fog"], ["++SL8(", "++", "span", "gel-wtarch-chip gel-aero-slate"], ["++BK8(", "++", "span", "gel-wtarch-chip gel-aero-black"], ["++R9(", "++", "span", "gel-wtweed-chip gel-aero-red"], ["++O9(", "++", "span", "gel-wtweed-chip gel-aero-orange"], ["++GL9(", "++", "span", "gel-wtweed-chip gel-aero-gold"], ["++Y9(", "++", "span", "gel-wtweed-chip gel-aero-yellow"], ["++L9(", "++", "span", "gel-wtweed-chip gel-aero-lime"], ["++G9(", "++", "span", "gel-wtweed-chip gel-aero-green"], ["++TU9(", "++", "span", "gel-wtweed-chip gel-aero-turquoise"], ["++T9(", "++", "span", "gel-wtweed-chip gel-aero-teal"], ["++C9(", "++", "span", "gel-wtweed-chip gel-aero-cyan"], ["++B9(", "++", "span", "gel-wtweed-chip gel-aero-blue"], ["++PR9(", "++", "span", "gel-wtweed-chip gel-aero-purple"], ["++PK9(", "++", "span", "gel-wtweed-chip gel-aero-pink"], ["++W9(", "++", "span", "gel-wtweed-chip gel-aero-white"], ["++FG9(", "++", "span", "gel-wtweed-chip gel-aero-fog"], ["++SL9(", "++", "span", "gel-wtweed-chip gel-aero-slate"], ["++BK9(", "++", "span", "gel-wtweed-chip gel-aero-black"], ["++R0(", "++", "span", "gel-wtfish-chip gel-aero-red"], ["++O0(", "++", "span", "gel-wtfish-chip gel-aero-orange"], ["++GL0(", "++", "span", "gel-wtfish-chip gel-aero-gold"], ["++Y0(", "++", "span", "gel-wtfish-chip gel-aero-yellow"], ["++L0(", "++", "span", "gel-wtfish-chip gel-aero-lime"], ["++G0(", "++", "span", "gel-wtfish-chip gel-aero-green"], ["++TU0(", "++", "span", "gel-wtfish-chip gel-aero-turquoise"], ["++T0(", "++", "span", "gel-wtfish-chip gel-aero-teal"], ["++C0(", "++", "span", "gel-wtfish-chip gel-aero-cyan"], ["++B0(", "++", "span", "gel-wtfish-chip gel-aero-blue"], ["++PR0(", "++", "span", "gel-wtfish-chip gel-aero-purple"], ["++PK0(", "++", "span", "gel-wtfish-chip gel-aero-pink"], ["++W0(", "++", "span", "gel-wtfish-chip gel-aero-white"], ["++FG0(", "++", "span", "gel-wtfish-chip gel-aero-fog"], ["++SL0(", "++", "span", "gel-wtfish-chip gel-aero-slate"], ["++BK0(", "++", "span", "gel-wtfish-chip gel-aero-black"], ["++R+(", "++", "span", "gel-wtmenu-chip gel-aero-red"], ["++O+(", "++", "span", "gel-wtmenu-chip gel-aero-orange"], ["++GL+(", "++", "span", "gel-wtmenu-chip gel-aero-gold"], ["++Y+(", "++", "span", "gel-wtmenu-chip gel-aero-yellow"], ["++L+(", "++", "span", "gel-wtmenu-chip gel-aero-lime"], ["++G+(", "++", "span", "gel-wtmenu-chip gel-aero-green"], ["++TU+(", "++", "span", "gel-wtmenu-chip gel-aero-turquoise"], ["++T+(", "++", "span", "gel-wtmenu-chip gel-aero-teal"], ["++C+(", "++", "span", "gel-wtmenu-chip gel-aero-cyan"], ["++B+(", "++", "span", "gel-wtmenu-chip gel-aero-blue"], ["++PR+(", "++", "span", "gel-wtmenu-chip gel-aero-purple"], ["++PK+(", "++", "span", "gel-wtmenu-chip gel-aero-pink"], ["++W+(", "++", "span", "gel-wtmenu-chip gel-aero-white"], ["++FG+(", "++", "span", "gel-wtmenu-chip gel-aero-fog"], ["++SL+(", "++", "span", "gel-wtmenu-chip gel-aero-slate"], ["++BK+(", "++", "span", "gel-wtmenu-chip gel-aero-black"], ["++R$(", "++", "span", "gel-wtfilm-chip gel-aero-red"], ["++O$(", "++", "span", "gel-wtfilm-chip gel-aero-orange"], ["++GL$(", "++", "span", "gel-wtfilm-chip gel-aero-gold"], ["++Y$(", "++", "span", "gel-wtfilm-chip gel-aero-yellow"], ["++L$(", "++", "span", "gel-wtfilm-chip gel-aero-lime"], ["++G$(", "++", "span", "gel-wtfilm-chip gel-aero-green"], ["++TU$(", "++", "span", "gel-wtfilm-chip gel-aero-turquoise"], ["++T$(", "++", "span", "gel-wtfilm-chip gel-aero-teal"], ["++C$(", "++", "span", "gel-wtfilm-chip gel-aero-cyan"], ["++B$(", "++", "span", "gel-wtfilm-chip gel-aero-blue"], ["++PR$(", "++", "span", "gel-wtfilm-chip gel-aero-purple"], ["++PK$(", "++", "span", "gel-wtfilm-chip gel-aero-pink"], ["++W$(", "++", "span", "gel-wtfilm-chip gel-aero-white"], ["++FG$(", "++", "span", "gel-wtfilm-chip gel-aero-fog"], ["++SL$(", "++", "span", "gel-wtfilm-chip gel-aero-slate"], ["++BK$(", "++", "span", "gel-wtfilm-chip gel-aero-black"], ["++R@(", "++", "span", "gel-wtcloud-chip gel-aero-red"], ["++O@(", "++", "span", "gel-wtcloud-chip gel-aero-orange"], ["++GL@(", "++", "span", "gel-wtcloud-chip gel-aero-gold"], ["++Y@(", "++", "span", "gel-wtcloud-chip gel-aero-yellow"], ["++L@(", "++", "span", "gel-wtcloud-chip gel-aero-lime"], ["++G@(", "++", "span", "gel-wtcloud-chip gel-aero-green"], ["++TU@(", "++", "span", "gel-wtcloud-chip gel-aero-turquoise"], ["++T@(", "++", "span", "gel-wtcloud-chip gel-aero-teal"], ["++C@(", "++", "span", "gel-wtcloud-chip gel-aero-cyan"], ["++B@(", "++", "span", "gel-wtcloud-chip gel-aero-blue"], ["++PR@(", "++", "span", "gel-wtcloud-chip gel-aero-purple"], ["++PK@(", "++", "span", "gel-wtcloud-chip gel-aero-pink"], ["++W@(", "++", "span", "gel-wtcloud-chip gel-aero-white"], ["++FG@(", "++", "span", "gel-wtcloud-chip gel-aero-fog"], ["++SL@(", "++", "span", "gel-wtcloud-chip gel-aero-slate"], ["++BK@(", "++", "span", "gel-wtcloud-chip gel-aero-black"], ["++R_(", "++", "span", "gel-wtbeam-chip gel-aero-red"], ["++O_(", "++", "span", "gel-wtbeam-chip gel-aero-orange"], ["++GL_(", "++", "span", "gel-wtbeam-chip gel-aero-gold"], ["++Y_(", "++", "span", "gel-wtbeam-chip gel-aero-yellow"], ["++L_(", "++", "span", "gel-wtbeam-chip gel-aero-lime"], ["++G_(", "++", "span", "gel-wtbeam-chip gel-aero-green"], ["++TU_(", "++", "span", "gel-wtbeam-chip gel-aero-turquoise"], ["++T_(", "++", "span", "gel-wtbeam-chip gel-aero-teal"], ["++C_(", "++", "span", "gel-wtbeam-chip gel-aero-cyan"], ["++B_(", "++", "span", "gel-wtbeam-chip gel-aero-blue"], ["++PR_(", "++", "span", "gel-wtbeam-chip gel-aero-purple"], ["++PK_(", "++", "span", "gel-wtbeam-chip gel-aero-pink"], ["++W_(", "++", "span", "gel-wtbeam-chip gel-aero-white"], ["++FG_(", "++", "span", "gel-wtbeam-chip gel-aero-fog"], ["++SL_(", "++", "span", "gel-wtbeam-chip gel-aero-slate"], ["++BK_(", "++", "span", "gel-wtbeam-chip gel-aero-black"], ["++R1(", "++", "span", "gel-wtterra-chip gel-aero-red"], ["++O1(", "++", "span", "gel-wtterra-chip gel-aero-orange"], ["++GL1(", "++", "span", "gel-wtterra-chip gel-aero-gold"], ["++Y1(", "++", "span", "gel-wtterra-chip gel-aero-yellow"], ["++L1(", "++", "span", "gel-wtterra-chip gel-aero-lime"], ["++G1(", "++", "span", "gel-wtterra-chip gel-aero-green"], ["++TU1(", "++", "span", "gel-wtterra-chip gel-aero-turquoise"], ["++T1(", "++", "span", "gel-wtterra-chip gel-aero-teal"], ["++C1(", "++", "span", "gel-wtterra-chip gel-aero-cyan"], ["++B1(", "++", "span", "gel-wtterra-chip gel-aero-blue"], ["++PR1(", "++", "span", "gel-wtterra-chip gel-aero-purple"], ["++PK1(", "++", "span", "gel-wtterra-chip gel-aero-pink"], ["++W1(", "++", "span", "gel-wtterra-chip gel-aero-white"], ["++FG1(", "++", "span", "gel-wtterra-chip gel-aero-fog"], ["++SL1(", "++", "span", "gel-wtterra-chip gel-aero-slate"], ["++BK1(", "++", "span", "gel-wtterra-chip gel-aero-black"], ["++R2(", "++", "span", "gel-wtbubble-chip gel-aero-red"], ["++O2(", "++", "span", "gel-wtbubble-chip gel-aero-orange"], ["++GL2(", "++", "span", "gel-wtbubble-chip gel-aero-gold"], ["++Y2(", "++", "span", "gel-wtbubble-chip gel-aero-yellow"], ["++L2(", "++", "span", "gel-wtbubble-chip gel-aero-lime"], ["++G2(", "++", "span", "gel-wtbubble-chip gel-aero-green"], ["++TU2(", "++", "span", "gel-wtbubble-chip gel-aero-turquoise"], ["++T2(", "++", "span", "gel-wtbubble-chip gel-aero-teal"], ["++C2(", "++", "span", "gel-wtbubble-chip gel-aero-cyan"], ["++B2(", "++", "span", "gel-wtbubble-chip gel-aero-blue"], ["++PR2(", "++", "span", "gel-wtbubble-chip gel-aero-purple"], ["++PK2(", "++", "span", "gel-wtbubble-chip gel-aero-pink"], ["++W2(", "++", "span", "gel-wtbubble-chip gel-aero-white"], ["++FG2(", "++", "span", "gel-wtbubble-chip gel-aero-fog"], ["++SL2(", "++", "span", "gel-wtbubble-chip gel-aero-slate"], ["++BK2(", "++", "span", "gel-wtbubble-chip gel-aero-black"], ["++R3(", "++", "span", "gel-wtpad-chip gel-aero-red"], ["++O3(", "++", "span", "gel-wtpad-chip gel-aero-orange"], ["++GL3(", "++", "span", "gel-wtpad-chip gel-aero-gold"], ["++Y3(", "++", "span", "gel-wtpad-chip gel-aero-yellow"], ["++L3(", "++", "span", "gel-wtpad-chip gel-aero-lime"], ["++G3(", "++", "span", "gel-wtpad-chip gel-aero-green"], ["++TU3(", "++", "span", "gel-wtpad-chip gel-aero-turquoise"], ["++T3(", "++", "span", "gel-wtpad-chip gel-aero-teal"], ["++C3(", "++", "span", "gel-wtpad-chip gel-aero-cyan"], ["++B3(", "++", "span", "gel-wtpad-chip gel-aero-blue"], ["++PR3(", "++", "span", "gel-wtpad-chip gel-aero-purple"], ["++PK3(", "++", "span", "gel-wtpad-chip gel-aero-pink"], ["++W3(", "++", "span", "gel-wtpad-chip gel-aero-white"], ["++FG3(", "++", "span", "gel-wtpad-chip gel-aero-fog"], ["++SL3(", "++", "span", "gel-wtpad-chip gel-aero-slate"], ["++BK3(", "++", "span", "gel-wtpad-chip gel-aero-black"], ["++R4(", "++", "span", "gel-wtfolder-chip gel-aero-red"], ["++O4(", "++", "span", "gel-wtfolder-chip gel-aero-orange"], ["++GL4(", "++", "span", "gel-wtfolder-chip gel-aero-gold"], ["++Y4(", "++", "span", "gel-wtfolder-chip gel-aero-yellow"], ["++L4(", "++", "span", "gel-wtfolder-chip gel-aero-lime"], ["++G4(", "++", "span", "gel-wtfolder-chip gel-aero-green"], ["++TU4(", "++", "span", "gel-wtfolder-chip gel-aero-turquoise"], ["++T4(", "++", "span", "gel-wtfolder-chip gel-aero-teal"], ["++C4(", "++", "span", "gel-wtfolder-chip gel-aero-cyan"], ["++B4(", "++", "span", "gel-wtfolder-chip gel-aero-blue"], ["++PR4(", "++", "span", "gel-wtfolder-chip gel-aero-purple"], ["++PK4(", "++", "span", "gel-wtfolder-chip gel-aero-pink"], ["++W4(", "++", "span", "gel-wtfolder-chip gel-aero-white"], ["++FG4(", "++", "span", "gel-wtfolder-chip gel-aero-fog"], ["++SL4(", "++", "span", "gel-wtfolder-chip gel-aero-slate"], ["++BK4(", "++", "span", "gel-wtfolder-chip gel-aero-black"], ["++R+)", "++", "span", "gel-mqcloud-chip gel-aero-red"], ["++O+)", "++", "span", "gel-mqcloud-chip gel-aero-orange"], ["++GL+)", "++", "span", "gel-mqcloud-chip gel-aero-gold"], ["++Y+)", "++", "span", "gel-mqcloud-chip gel-aero-yellow"], ["++L+)", "++", "span", "gel-mqcloud-chip gel-aero-lime"], ["++G+)", "++", "span", "gel-mqcloud-chip gel-aero-green"], ["++TU+)", "++", "span", "gel-mqcloud-chip gel-aero-turquoise"], ["++T+)", "++", "span", "gel-mqcloud-chip gel-aero-teal"], ["++C+)", "++", "span", "gel-mqcloud-chip gel-aero-cyan"], ["++B+)", "++", "span", "gel-mqcloud-chip gel-aero-blue"], ["++PR+)", "++", "span", "gel-mqcloud-chip gel-aero-purple"], ["++PK+)", "++", "span", "gel-mqcloud-chip gel-aero-pink"], ["++W+)", "++", "span", "gel-mqcloud-chip gel-aero-white"], ["++FG+)", "++", "span", "gel-mqcloud-chip gel-aero-fog"], ["++SL+)", "++", "span", "gel-mqcloud-chip gel-aero-slate"], ["++BK+)", "++", "span", "gel-mqcloud-chip gel-aero-black"], ["++R$)", "++", "span", "gel-mqscroll-chip gel-aero-red"], ["++O$)", "++", "span", "gel-mqscroll-chip gel-aero-orange"], ["++GL$)", "++", "span", "gel-mqscroll-chip gel-aero-gold"], ["++Y$)", "++", "span", "gel-mqscroll-chip gel-aero-yellow"], ["++L$)", "++", "span", "gel-mqscroll-chip gel-aero-lime"], ["++G$)", "++", "span", "gel-mqscroll-chip gel-aero-green"], ["++TU$)", "++", "span", "gel-mqscroll-chip gel-aero-turquoise"], ["++T$)", "++", "span", "gel-mqscroll-chip gel-aero-teal"], ["++C$)", "++", "span", "gel-mqscroll-chip gel-aero-cyan"], ["++B$)", "++", "span", "gel-mqscroll-chip gel-aero-blue"], ["++PR$)", "++", "span", "gel-mqscroll-chip gel-aero-purple"], ["++PK$)", "++", "span", "gel-mqscroll-chip gel-aero-pink"], ["++W$)", "++", "span", "gel-mqscroll-chip gel-aero-white"], ["++FG$)", "++", "span", "gel-mqscroll-chip gel-aero-fog"], ["++SL$)", "++", "span", "gel-mqscroll-chip gel-aero-slate"], ["++BK$)", "++", "span", "gel-mqscroll-chip gel-aero-black"], ["++R@)", "++", "span", "gel-mqcut-chip gel-aero-red"], ["++O@)", "++", "span", "gel-mqcut-chip gel-aero-orange"], ["++GL@)", "++", "span", "gel-mqcut-chip gel-aero-gold"], ["++Y@)", "++", "span", "gel-mqcut-chip gel-aero-yellow"], ["++L@)", "++", "span", "gel-mqcut-chip gel-aero-lime"], ["++G@)", "++", "span", "gel-mqcut-chip gel-aero-green"], ["++TU@)", "++", "span", "gel-mqcut-chip gel-aero-turquoise"], ["++T@)", "++", "span", "gel-mqcut-chip gel-aero-teal"], ["++C@)", "++", "span", "gel-mqcut-chip gel-aero-cyan"], ["++B@)", "++", "span", "gel-mqcut-chip gel-aero-blue"], ["++PR@)", "++", "span", "gel-mqcut-chip gel-aero-purple"], ["++PK@)", "++", "span", "gel-mqcut-chip gel-aero-pink"], ["++W@)", "++", "span", "gel-mqcut-chip gel-aero-white"], ["++FG@)", "++", "span", "gel-mqcut-chip gel-aero-fog"], ["++SL@)", "++", "span", "gel-mqcut-chip gel-aero-slate"], ["++BK@)", "++", "span", "gel-mqcut-chip gel-aero-black"], ["++R_)", "++", "span", "gel-mqbrick-chip gel-aero-red"], ["++O_)", "++", "span", "gel-mqbrick-chip gel-aero-orange"], ["++GL_)", "++", "span", "gel-mqbrick-chip gel-aero-gold"], ["++Y_)", "++", "span", "gel-mqbrick-chip gel-aero-yellow"], ["++L_)", "++", "span", "gel-mqbrick-chip gel-aero-lime"], ["++G_)", "++", "span", "gel-mqbrick-chip gel-aero-green"], ["++TU_)", "++", "span", "gel-mqbrick-chip gel-aero-turquoise"], ["++T_)", "++", "span", "gel-mqbrick-chip gel-aero-teal"], ["++C_)", "++", "span", "gel-mqbrick-chip gel-aero-cyan"], ["++B_)", "++", "span", "gel-mqbrick-chip gel-aero-blue"], ["++PR_)", "++", "span", "gel-mqbrick-chip gel-aero-purple"], ["++PK_)", "++", "span", "gel-mqbrick-chip gel-aero-pink"], ["++W_)", "++", "span", "gel-mqbrick-chip gel-aero-white"], ["++FG_)", "++", "span", "gel-mqbrick-chip gel-aero-fog"], ["++SL_)", "++", "span", "gel-mqbrick-chip gel-aero-slate"], ["++BK_)", "++", "span", "gel-mqbrick-chip gel-aero-black"], ["++R1)", "++", "span", "gel-mqslant-chip gel-aero-red"], ["++O1)", "++", "span", "gel-mqslant-chip gel-aero-orange"], ["++GL1)", "++", "span", "gel-mqslant-chip gel-aero-gold"], ["++Y1)", "++", "span", "gel-mqslant-chip gel-aero-yellow"], ["++L1)", "++", "span", "gel-mqslant-chip gel-aero-lime"], ["++G1)", "++", "span", "gel-mqslant-chip gel-aero-green"], ["++TU1)", "++", "span", "gel-mqslant-chip gel-aero-turquoise"], ["++T1)", "++", "span", "gel-mqslant-chip gel-aero-teal"], ["++C1)", "++", "span", "gel-mqslant-chip gel-aero-cyan"], ["++B1)", "++", "span", "gel-mqslant-chip gel-aero-blue"], ["++PR1)", "++", "span", "gel-mqslant-chip gel-aero-purple"], ["++PK1)", "++", "span", "gel-mqslant-chip gel-aero-pink"], ["++W1)", "++", "span", "gel-mqslant-chip gel-aero-white"], ["++FG1)", "++", "span", "gel-mqslant-chip gel-aero-fog"], ["++SL1)", "++", "span", "gel-mqslant-chip gel-aero-slate"], ["++BK1)", "++", "span", "gel-mqslant-chip gel-aero-black"], ["++R2)", "++", "span", "gel-mqband-chip gel-aero-red"], ["++O2)", "++", "span", "gel-mqband-chip gel-aero-orange"], ["++GL2)", "++", "span", "gel-mqband-chip gel-aero-gold"], ["++Y2)", "++", "span", "gel-mqband-chip gel-aero-yellow"], ["++L2)", "++", "span", "gel-mqband-chip gel-aero-lime"], ["++G2)", "++", "span", "gel-mqband-chip gel-aero-green"], ["++TU2)", "++", "span", "gel-mqband-chip gel-aero-turquoise"], ["++T2)", "++", "span", "gel-mqband-chip gel-aero-teal"], ["++C2)", "++", "span", "gel-mqband-chip gel-aero-cyan"], ["++B2)", "++", "span", "gel-mqband-chip gel-aero-blue"], ["++PR2)", "++", "span", "gel-mqband-chip gel-aero-purple"], ["++PK2)", "++", "span", "gel-mqband-chip gel-aero-pink"], ["++W2)", "++", "span", "gel-mqband-chip gel-aero-white"], ["++FG2)", "++", "span", "gel-mqband-chip gel-aero-fog"], ["++SL2)", "++", "span", "gel-mqband-chip gel-aero-slate"], ["++BK2)", "++", "span", "gel-mqband-chip gel-aero-black"], ["++R3)", "++", "span", "gel-mqglint-chip gel-aero-red"], ["++O3)", "++", "span", "gel-mqglint-chip gel-aero-orange"], ["++GL3)", "++", "span", "gel-mqglint-chip gel-aero-gold"], ["++Y3)", "++", "span", "gel-mqglint-chip gel-aero-yellow"], ["++L3)", "++", "span", "gel-mqglint-chip gel-aero-lime"], ["++G3)", "++", "span", "gel-mqglint-chip gel-aero-green"], ["++TU3)", "++", "span", "gel-mqglint-chip gel-aero-turquoise"], ["++T3)", "++", "span", "gel-mqglint-chip gel-aero-teal"], ["++C3)", "++", "span", "gel-mqglint-chip gel-aero-cyan"], ["++B3)", "++", "span", "gel-mqglint-chip gel-aero-blue"], ["++PR3)", "++", "span", "gel-mqglint-chip gel-aero-purple"], ["++PK3)", "++", "span", "gel-mqglint-chip gel-aero-pink"], ["++W3)", "++", "span", "gel-mqglint-chip gel-aero-white"], ["++FG3)", "++", "span", "gel-mqglint-chip gel-aero-fog"], ["++SL3)", "++", "span", "gel-mqglint-chip gel-aero-slate"], ["++BK3)", "++", "span", "gel-mqglint-chip gel-aero-black"], ["++R4)", "++", "span", "gel-mqfoam-chip gel-aero-red"], ["++O4)", "++", "span", "gel-mqfoam-chip gel-aero-orange"], ["++GL4)", "++", "span", "gel-mqfoam-chip gel-aero-gold"], ["++Y4)", "++", "span", "gel-mqfoam-chip gel-aero-yellow"], ["++L4)", "++", "span", "gel-mqfoam-chip gel-aero-lime"], ["++G4)", "++", "span", "gel-mqfoam-chip gel-aero-green"], ["++TU4)", "++", "span", "gel-mqfoam-chip gel-aero-turquoise"], ["++T4)", "++", "span", "gel-mqfoam-chip gel-aero-teal"], ["++C4)", "++", "span", "gel-mqfoam-chip gel-aero-cyan"], ["++B4)", "++", "span", "gel-mqfoam-chip gel-aero-blue"], ["++PR4)", "++", "span", "gel-mqfoam-chip gel-aero-purple"], ["++PK4)", "++", "span", "gel-mqfoam-chip gel-aero-pink"], ["++W4)", "++", "span", "gel-mqfoam-chip gel-aero-white"], ["++FG4)", "++", "span", "gel-mqfoam-chip gel-aero-fog"], ["++SL4)", "++", "span", "gel-mqfoam-chip gel-aero-slate"], ["++BK4)", "++", "span", "gel-mqfoam-chip gel-aero-black"], ["++R5)", "++", "span", "gel-mqnote-chip gel-aero-red"], ["++O5)", "++", "span", "gel-mqnote-chip gel-aero-orange"], ["++GL5)", "++", "span", "gel-mqnote-chip gel-aero-gold"], ["++Y5)", "++", "span", "gel-mqnote-chip gel-aero-yellow"], ["++L5)", "++", "span", "gel-mqnote-chip gel-aero-lime"], ["++G5)", "++", "span", "gel-mqnote-chip gel-aero-green"], ["++TU5)", "++", "span", "gel-mqnote-chip gel-aero-turquoise"], ["++T5)", "++", "span", "gel-mqnote-chip gel-aero-teal"], ["++C5)", "++", "span", "gel-mqnote-chip gel-aero-cyan"], ["++B5)", "++", "span", "gel-mqnote-chip gel-aero-blue"], ["++PR5)", "++", "span", "gel-mqnote-chip gel-aero-purple"], ["++PK5)", "++", "span", "gel-mqnote-chip gel-aero-pink"], ["++W5)", "++", "span", "gel-mqnote-chip gel-aero-white"], ["++FG5)", "++", "span", "gel-mqnote-chip gel-aero-fog"], ["++SL5)", "++", "span", "gel-mqnote-chip gel-aero-slate"], ["++BK5)", "++", "span", "gel-mqnote-chip gel-aero-black"], ["++R6)", "++", "span", "gel-mqpunch-chip gel-aero-red"], ["++O6)", "++", "span", "gel-mqpunch-chip gel-aero-orange"], ["++GL6)", "++", "span", "gel-mqpunch-chip gel-aero-gold"], ["++Y6)", "++", "span", "gel-mqpunch-chip gel-aero-yellow"], ["++L6)", "++", "span", "gel-mqpunch-chip gel-aero-lime"], ["++G6)", "++", "span", "gel-mqpunch-chip gel-aero-green"], ["++TU6)", "++", "span", "gel-mqpunch-chip gel-aero-turquoise"], ["++T6)", "++", "span", "gel-mqpunch-chip gel-aero-teal"], ["++C6)", "++", "span", "gel-mqpunch-chip gel-aero-cyan"], ["++B6)", "++", "span", "gel-mqpunch-chip gel-aero-blue"], ["++PR6)", "++", "span", "gel-mqpunch-chip gel-aero-purple"], ["++PK6)", "++", "span", "gel-mqpunch-chip gel-aero-pink"], ["++W6)", "++", "span", "gel-mqpunch-chip gel-aero-white"], ["++FG6)", "++", "span", "gel-mqpunch-chip gel-aero-fog"], ["++SL6)", "++", "span", "gel-mqpunch-chip gel-aero-slate"], ["++BK6)", "++", "span", "gel-mqpunch-chip gel-aero-black"], ["++R7)", "++", "span", "gel-mqcheck-chip gel-aero-red"], ["++O7)", "++", "span", "gel-mqcheck-chip gel-aero-orange"], ["++GL7)", "++", "span", "gel-mqcheck-chip gel-aero-gold"], ["++Y7)", "++", "span", "gel-mqcheck-chip gel-aero-yellow"], ["++L7)", "++", "span", "gel-mqcheck-chip gel-aero-lime"], ["++G7)", "++", "span", "gel-mqcheck-chip gel-aero-green"], ["++TU7)", "++", "span", "gel-mqcheck-chip gel-aero-turquoise"], ["++T7)", "++", "span", "gel-mqcheck-chip gel-aero-teal"], ["++C7)", "++", "span", "gel-mqcheck-chip gel-aero-cyan"], ["++B7)", "++", "span", "gel-mqcheck-chip gel-aero-blue"], ["++PR7)", "++", "span", "gel-mqcheck-chip gel-aero-purple"], ["++PK7)", "++", "span", "gel-mqcheck-chip gel-aero-pink"], ["++W7)", "++", "span", "gel-mqcheck-chip gel-aero-white"], ["++FG7)", "++", "span", "gel-mqcheck-chip gel-aero-fog"], ["++SL7)", "++", "span", "gel-mqcheck-chip gel-aero-slate"], ["++BK7)", "++", "span", "gel-mqcheck-chip gel-aero-black"], ["++R8)", "++", "span", "gel-mqscan-chip gel-aero-red"], ["++O8)", "++", "span", "gel-mqscan-chip gel-aero-orange"], ["++GL8)", "++", "span", "gel-mqscan-chip gel-aero-gold"], ["++Y8)", "++", "span", "gel-mqscan-chip gel-aero-yellow"], ["++L8)", "++", "span", "gel-mqscan-chip gel-aero-lime"], ["++G8)", "++", "span", "gel-mqscan-chip gel-aero-green"], ["++TU8)", "++", "span", "gel-mqscan-chip gel-aero-turquoise"], ["++T8)", "++", "span", "gel-mqscan-chip gel-aero-teal"], ["++C8)", "++", "span", "gel-mqscan-chip gel-aero-cyan"], ["++B8)", "++", "span", "gel-mqscan-chip gel-aero-blue"], ["++PR8)", "++", "span", "gel-mqscan-chip gel-aero-purple"], ["++PK8)", "++", "span", "gel-mqscan-chip gel-aero-pink"], ["++W8)", "++", "span", "gel-mqscan-chip gel-aero-white"], ["++FG8)", "++", "span", "gel-mqscan-chip gel-aero-fog"], ["++SL8)", "++", "span", "gel-mqscan-chip gel-aero-slate"], ["++BK8)", "++", "span", "gel-mqscan-chip gel-aero-black"], ["++R9)", "++", "span", "gel-mqroller-chip gel-aero-red"], ["++O9)", "++", "span", "gel-mqroller-chip gel-aero-orange"], ["++GL9)", "++", "span", "gel-mqroller-chip gel-aero-gold"], ["++Y9)", "++", "span", "gel-mqroller-chip gel-aero-yellow"], ["++L9)", "++", "span", "gel-mqroller-chip gel-aero-lime"], ["++G9)", "++", "span", "gel-mqroller-chip gel-aero-green"], ["++TU9)", "++", "span", "gel-mqroller-chip gel-aero-turquoise"], ["++T9)", "++", "span", "gel-mqroller-chip gel-aero-teal"], ["++C9)", "++", "span", "gel-mqroller-chip gel-aero-cyan"], ["++B9)", "++", "span", "gel-mqroller-chip gel-aero-blue"], ["++PR9)", "++", "span", "gel-mqroller-chip gel-aero-purple"], ["++PK9)", "++", "span", "gel-mqroller-chip gel-aero-pink"], ["++W9)", "++", "span", "gel-mqroller-chip gel-aero-white"], ["++FG9)", "++", "span", "gel-mqroller-chip gel-aero-fog"], ["++SL9)", "++", "span", "gel-mqroller-chip gel-aero-slate"], ["++BK9)", "++", "span", "gel-mqroller-chip gel-aero-black"], ["++R0)", "++", "span", "gel-mqtide-chip gel-aero-red"], ["++O0)", "++", "span", "gel-mqtide-chip gel-aero-orange"], ["++GL0)", "++", "span", "gel-mqtide-chip gel-aero-gold"], ["++Y0)", "++", "span", "gel-mqtide-chip gel-aero-yellow"], ["++L0)", "++", "span", "gel-mqtide-chip gel-aero-lime"], ["++G0)", "++", "span", "gel-mqtide-chip gel-aero-green"], ["++TU0)", "++", "span", "gel-mqtide-chip gel-aero-turquoise"], ["++T0)", "++", "span", "gel-mqtide-chip gel-aero-teal"], ["++C0)", "++", "span", "gel-mqtide-chip gel-aero-cyan"], ["++B0)", "++", "span", "gel-mqtide-chip gel-aero-blue"], ["++PR0)", "++", "span", "gel-mqtide-chip gel-aero-purple"], ["++PK0)", "++", "span", "gel-mqtide-chip gel-aero-pink"], ["++W0)", "++", "span", "gel-mqtide-chip gel-aero-white"], ["++FG0)", "++", "span", "gel-mqtide-chip gel-aero-fog"], ["++SL0)", "++", "span", "gel-mqtide-chip gel-aero-slate"], ["++BK0)", "++", "span", "gel-mqtide-chip gel-aero-black"], ["++R8}", "++", "span", "gel-mqcurl-chip gel-aero-red"], ["++O8}", "++", "span", "gel-mqcurl-chip gel-aero-orange"], ["++GL8}", "++", "span", "gel-mqcurl-chip gel-aero-gold"], ["++Y8}", "++", "span", "gel-mqcurl-chip gel-aero-yellow"], ["++L8}", "++", "span", "gel-mqcurl-chip gel-aero-lime"], ["++G8}", "++", "span", "gel-mqcurl-chip gel-aero-green"], ["++TU8}", "++", "span", "gel-mqcurl-chip gel-aero-turquoise"], ["++T8}", "++", "span", "gel-mqcurl-chip gel-aero-teal"], ["++C8}", "++", "span", "gel-mqcurl-chip gel-aero-cyan"], ["++B8}", "++", "span", "gel-mqcurl-chip gel-aero-blue"], ["++PR8}", "++", "span", "gel-mqcurl-chip gel-aero-purple"], ["++PK8}", "++", "span", "gel-mqcurl-chip gel-aero-pink"], ["++W8}", "++", "span", "gel-mqcurl-chip gel-aero-white"], ["++FG8}", "++", "span", "gel-mqcurl-chip gel-aero-fog"], ["++SL8}", "++", "span", "gel-mqcurl-chip gel-aero-slate"], ["++BK8}", "++", "span", "gel-mqcurl-chip gel-aero-black"], ["++R9}", "++", "span", "gel-mqseal-chip gel-aero-red"], ["++O9}", "++", "span", "gel-mqseal-chip gel-aero-orange"], ["++GL9}", "++", "span", "gel-mqseal-chip gel-aero-gold"], ["++Y9}", "++", "span", "gel-mqseal-chip gel-aero-yellow"], ["++L9}", "++", "span", "gel-mqseal-chip gel-aero-lime"], ["++G9}", "++", "span", "gel-mqseal-chip gel-aero-green"], ["++TU9}", "++", "span", "gel-mqseal-chip gel-aero-turquoise"], ["++T9}", "++", "span", "gel-mqseal-chip gel-aero-teal"], ["++C9}", "++", "span", "gel-mqseal-chip gel-aero-cyan"], ["++B9}", "++", "span", "gel-mqseal-chip gel-aero-blue"], ["++PR9}", "++", "span", "gel-mqseal-chip gel-aero-purple"], ["++PK9}", "++", "span", "gel-mqseal-chip gel-aero-pink"], ["++W9}", "++", "span", "gel-mqseal-chip gel-aero-white"], ["++FG9}", "++", "span", "gel-mqseal-chip gel-aero-fog"], ["++SL9}", "++", "span", "gel-mqseal-chip gel-aero-slate"], ["++BK9}", "++", "span", "gel-mqseal-chip gel-aero-black"], ["++R0}", "++", "span", "gel-mqhalo-chip gel-aero-red"], ["++O0}", "++", "span", "gel-mqhalo-chip gel-aero-orange"], ["++GL0}", "++", "span", "gel-mqhalo-chip gel-aero-gold"], ["++Y0}", "++", "span", "gel-mqhalo-chip gel-aero-yellow"], ["++L0}", "++", "span", "gel-mqhalo-chip gel-aero-lime"], ["++G0}", "++", "span", "gel-mqhalo-chip gel-aero-green"], ["++TU0}", "++", "span", "gel-mqhalo-chip gel-aero-turquoise"], ["++T0}", "++", "span", "gel-mqhalo-chip gel-aero-teal"], ["++C0}", "++", "span", "gel-mqhalo-chip gel-aero-cyan"], ["++B0}", "++", "span", "gel-mqhalo-chip gel-aero-blue"], ["++PR0}", "++", "span", "gel-mqhalo-chip gel-aero-purple"], ["++PK0}", "++", "span", "gel-mqhalo-chip gel-aero-pink"], ["++W0}", "++", "span", "gel-mqhalo-chip gel-aero-white"], ["++FG0}", "++", "span", "gel-mqhalo-chip gel-aero-fog"], ["++SL0}", "++", "span", "gel-mqhalo-chip gel-aero-slate"], ["++BK0}", "++", "span", "gel-mqhalo-chip gel-aero-black"], ["++R8:", "++", "span", "gel-mqpebble-chip gel-aero-red"], ["++O8:", "++", "span", "gel-mqpebble-chip gel-aero-orange"], ["++GL8:", "++", "span", "gel-mqpebble-chip gel-aero-gold"], ["++Y8:", "++", "span", "gel-mqpebble-chip gel-aero-yellow"], ["++L8:", "++", "span", "gel-mqpebble-chip gel-aero-lime"], ["++G8:", "++", "span", "gel-mqpebble-chip gel-aero-green"], ["++TU8:", "++", "span", "gel-mqpebble-chip gel-aero-turquoise"], ["++T8:", "++", "span", "gel-mqpebble-chip gel-aero-teal"], ["++C8:", "++", "span", "gel-mqpebble-chip gel-aero-cyan"], ["++B8:", "++", "span", "gel-mqpebble-chip gel-aero-blue"], ["++PR8:", "++", "span", "gel-mqpebble-chip gel-aero-purple"], ["++PK8:", "++", "span", "gel-mqpebble-chip gel-aero-pink"], ["++W8:", "++", "span", "gel-mqpebble-chip gel-aero-white"], ["++FG8:", "++", "span", "gel-mqpebble-chip gel-aero-fog"], ["++SL8:", "++", "span", "gel-mqpebble-chip gel-aero-slate"], ["++BK8:", "++", "span", "gel-mqpebble-chip gel-aero-black"], ["++R9:", "++", "span", "gel-mqlaser-chip gel-aero-red"], ["++O9:", "++", "span", "gel-mqlaser-chip gel-aero-orange"], ["++GL9:", "++", "span", "gel-mqlaser-chip gel-aero-gold"], ["++Y9:", "++", "span", "gel-mqlaser-chip gel-aero-yellow"], ["++L9:", "++", "span", "gel-mqlaser-chip gel-aero-lime"], ["++G9:", "++", "span", "gel-mqlaser-chip gel-aero-green"], ["++TU9:", "++", "span", "gel-mqlaser-chip gel-aero-turquoise"], ["++T9:", "++", "span", "gel-mqlaser-chip gel-aero-teal"], ["++C9:", "++", "span", "gel-mqlaser-chip gel-aero-cyan"], ["++B9:", "++", "span", "gel-mqlaser-chip gel-aero-blue"], ["++PR9:", "++", "span", "gel-mqlaser-chip gel-aero-purple"], ["++PK9:", "++", "span", "gel-mqlaser-chip gel-aero-pink"], ["++W9:", "++", "span", "gel-mqlaser-chip gel-aero-white"], ["++FG9:", "++", "span", "gel-mqlaser-chip gel-aero-fog"], ["++SL9:", "++", "span", "gel-mqlaser-chip gel-aero-slate"], ["++BK9:", "++", "span", "gel-mqlaser-chip gel-aero-black"], ["++R0:", "++", "span", "gel-mqdusk-chip gel-aero-red"], ["++O0:", "++", "span", "gel-mqdusk-chip gel-aero-orange"], ["++GL0:", "++", "span", "gel-mqdusk-chip gel-aero-gold"], ["++Y0:", "++", "span", "gel-mqdusk-chip gel-aero-yellow"], ["++L0:", "++", "span", "gel-mqdusk-chip gel-aero-lime"], ["++G0:", "++", "span", "gel-mqdusk-chip gel-aero-green"], ["++TU0:", "++", "span", "gel-mqdusk-chip gel-aero-turquoise"], ["++T0:", "++", "span", "gel-mqdusk-chip gel-aero-teal"], ["++C0:", "++", "span", "gel-mqdusk-chip gel-aero-cyan"], ["++B0:", "++", "span", "gel-mqdusk-chip gel-aero-blue"], ["++PR0:", "++", "span", "gel-mqdusk-chip gel-aero-purple"], ["++PK0:", "++", "span", "gel-mqdusk-chip gel-aero-pink"], ["++W0:", "++", "span", "gel-mqdusk-chip gel-aero-white"], ["++FG0:", "++", "span", "gel-mqdusk-chip gel-aero-fog"], ["++SL0:", "++", "span", "gel-mqdusk-chip gel-aero-slate"], ["++BK0:", "++", "span", "gel-mqdusk-chip gel-aero-black"], ["%%R%", "%%", "span", "gel-gloss-chip gel-aero-red"], ["%%O%", "%%", "span", "gel-gloss-chip gel-aero-orange"], ["%%GL%", "%%", "span", "gel-gloss-chip gel-aero-gold"], ["%%Y%", "%%", "span", "gel-gloss-chip gel-aero-yellow"], ["%%L%", "%%", "span", "gel-gloss-chip gel-aero-lime"], ["%%G%", "%%", "span", "gel-gloss-chip gel-aero-green"], ["%%TU%", "%%", "span", "gel-gloss-chip gel-aero-turquoise"], ["%%T%", "%%", "span", "gel-gloss-chip gel-aero-teal"], ["%%C%", "%%", "span", "gel-gloss-chip gel-aero-cyan"], ["%%B%", "%%", "span", "gel-gloss-chip gel-aero-blue"], ["%%PR%", "%%", "span", "gel-gloss-chip gel-aero-purple"], ["%%PK%", "%%", "span", "gel-gloss-chip gel-aero-pink"], ["%%SL%", "%%", "span", "gel-gloss-chip gel-aero-slate"], ["%%W%", "%%", "span", "gel-gloss-chip gel-aero-white"], ["%%FG%", "%%", "span", "gel-gloss-chip gel-aero-fog"], ["%%BK%", "%%", "span", "gel-gloss-chip gel-aero-black"], ["%%R+", "%%", "span", "gel-glosstube-chip gel-aero-red"], ["%%O+", "%%", "span", "gel-glosstube-chip gel-aero-orange"], ["%%GL+", "%%", "span", "gel-glosstube-chip gel-aero-gold"], ["%%Y+", "%%", "span", "gel-glosstube-chip gel-aero-yellow"], ["%%L+", "%%", "span", "gel-glosstube-chip gel-aero-lime"], ["%%G+", "%%", "span", "gel-glosstube-chip gel-aero-green"], ["%%TU+", "%%", "span", "gel-glosstube-chip gel-aero-turquoise"], ["%%T+", "%%", "span", "gel-glosstube-chip gel-aero-teal"], ["%%C+", "%%", "span", "gel-glosstube-chip gel-aero-cyan"], ["%%B+", "%%", "span", "gel-glosstube-chip gel-aero-blue"], ["%%PR+", "%%", "span", "gel-glosstube-chip gel-aero-purple"], ["%%PK+", "%%", "span", "gel-glosstube-chip gel-aero-pink"], ["%%SL+", "%%", "span", "gel-glosstube-chip gel-aero-slate"], ["%%W+", "%%", "span", "gel-glosstube-chip gel-aero-white"], ["%%FG+", "%%", "span", "gel-glosstube-chip gel-aero-fog"], ["%%BK+", "%%", "span", "gel-glosstube-chip gel-aero-black"], ["%%R=", "%%", "span", "gel-glossdew-chip gel-aero-red"], ["%%O=", "%%", "span", "gel-glossdew-chip gel-aero-orange"], ["%%GL=", "%%", "span", "gel-glossdew-chip gel-aero-gold"], ["%%Y=", "%%", "span", "gel-glossdew-chip gel-aero-yellow"], ["%%L=", "%%", "span", "gel-glossdew-chip gel-aero-lime"], ["%%G=", "%%", "span", "gel-glossdew-chip gel-aero-green"], ["%%TU=", "%%", "span", "gel-glossdew-chip gel-aero-turquoise"], ["%%T=", "%%", "span", "gel-glossdew-chip gel-aero-teal"], ["%%C=", "%%", "span", "gel-glossdew-chip gel-aero-cyan"], ["%%B=", "%%", "span", "gel-glossdew-chip gel-aero-blue"], ["%%PR=", "%%", "span", "gel-glossdew-chip gel-aero-purple"], ["%%PK=", "%%", "span", "gel-glossdew-chip gel-aero-pink"], ["%%SL=", "%%", "span", "gel-glossdew-chip gel-aero-slate"], ["%%W=", "%%", "span", "gel-glossdew-chip gel-aero-white"], ["%%FG=", "%%", "span", "gel-glossdew-chip gel-aero-fog"], ["%%BK=", "%%", "span", "gel-glossdew-chip gel-aero-black"], ["++R#", "++", "span", "gel-aeropane-chip gel-aero-red"], ["++O#", "++", "span", "gel-aeropane-chip gel-aero-orange"], ["++GL#", "++", "span", "gel-aeropane-chip gel-aero-gold"], ["++Y#", "++", "span", "gel-aeropane-chip gel-aero-yellow"], ["++L#", "++", "span", "gel-aeropane-chip gel-aero-lime"], ["++G#", "++", "span", "gel-aeropane-chip gel-aero-green"], ["++TU#", "++", "span", "gel-aeropane-chip gel-aero-turquoise"], ["++T#", "++", "span", "gel-aeropane-chip gel-aero-teal"], ["++C#", "++", "span", "gel-aeropane-chip gel-aero-cyan"], ["++B#", "++", "span", "gel-aeropane-chip gel-aero-blue"], ["++PR#", "++", "span", "gel-aeropane-chip gel-aero-purple"], ["++PK#", "++", "span", "gel-aeropane-chip gel-aero-pink"], ["++SL#", "++", "span", "gel-aeropane-chip gel-aero-slate"], ["++W#", "++", "span", "gel-aeropane-chip gel-aero-white"], ["++FG#", "++", "span", "gel-aeropane-chip gel-aero-fog"], ["++BK#", "++", "span", "gel-aeropane-chip gel-aero-black"], ["++R&", "++", "span", "gel-aerowindow-chip gel-aero-red"], ["++O&", "++", "span", "gel-aerowindow-chip gel-aero-orange"], ["++GL&", "++", "span", "gel-aerowindow-chip gel-aero-gold"], ["++Y&", "++", "span", "gel-aerowindow-chip gel-aero-yellow"], ["++L&", "++", "span", "gel-aerowindow-chip gel-aero-lime"], ["++G&", "++", "span", "gel-aerowindow-chip gel-aero-green"], ["++TU&", "++", "span", "gel-aerowindow-chip gel-aero-turquoise"], ["++T&", "++", "span", "gel-aerowindow-chip gel-aero-teal"], ["++C&", "++", "span", "gel-aerowindow-chip gel-aero-cyan"], ["++B&", "++", "span", "gel-aerowindow-chip gel-aero-blue"], ["++PR&", "++", "span", "gel-aerowindow-chip gel-aero-purple"], ["++PK&", "++", "span", "gel-aerowindow-chip gel-aero-pink"], ["++SL&", "++", "span", "gel-aerowindow-chip gel-aero-slate"], ["++W&", "++", "span", "gel-aerowindow-chip gel-aero-white"], ["++FG&", "++", "span", "gel-aerowindow-chip gel-aero-fog"], ["++BK&", "++", "span", "gel-aerowindow-chip gel-aero-black"], ["++R.", "++", "span", "gel-aerotab-chip gel-aero-red"], ["++O.", "++", "span", "gel-aerotab-chip gel-aero-orange"], ["++GL.", "++", "span", "gel-aerotab-chip gel-aero-gold"], ["++Y.", "++", "span", "gel-aerotab-chip gel-aero-yellow"], ["++L.", "++", "span", "gel-aerotab-chip gel-aero-lime"], ["++G.", "++", "span", "gel-aerotab-chip gel-aero-green"], ["++TU.", "++", "span", "gel-aerotab-chip gel-aero-turquoise"], ["++T.", "++", "span", "gel-aerotab-chip gel-aero-teal"], ["++C.", "++", "span", "gel-aerotab-chip gel-aero-cyan"], ["++B.", "++", "span", "gel-aerotab-chip gel-aero-blue"], ["++PR.", "++", "span", "gel-aerotab-chip gel-aero-purple"], ["++PK.", "++", "span", "gel-aerotab-chip gel-aero-pink"], ["++SL.", "++", "span", "gel-aerotab-chip gel-aero-slate"], ["++W.", "++", "span", "gel-aerotab-chip gel-aero-white"], ["++FG.", "++", "span", "gel-aerotab-chip gel-aero-fog"], ["++BK.", "++", "span", "gel-aerotab-chip gel-aero-black"], ["++R,", "++", "span", "gel-aerometer-chip gel-aero-red"], ["++O,", "++", "span", "gel-aerometer-chip gel-aero-orange"], ["++GL,", "++", "span", "gel-aerometer-chip gel-aero-gold"], ["++Y,", "++", "span", "gel-aerometer-chip gel-aero-yellow"], ["++L,", "++", "span", "gel-aerometer-chip gel-aero-lime"], ["++G,", "++", "span", "gel-aerometer-chip gel-aero-green"], ["++TU,", "++", "span", "gel-aerometer-chip gel-aero-turquoise"], ["++T,", "++", "span", "gel-aerometer-chip gel-aero-teal"], ["++C,", "++", "span", "gel-aerometer-chip gel-aero-cyan"], ["++B,", "++", "span", "gel-aerometer-chip gel-aero-blue"], ["++PR,", "++", "span", "gel-aerometer-chip gel-aero-purple"], ["++PK,", "++", "span", "gel-aerometer-chip gel-aero-pink"], ["++SL,", "++", "span", "gel-aerometer-chip gel-aero-slate"], ["++W,", "++", "span", "gel-aerometer-chip gel-aero-white"], ["++FG,", "++", "span", "gel-aerometer-chip gel-aero-fog"], ["++BK,", "++", "span", "gel-aerometer-chip gel-aero-black"], ["++R_", "++", "span", "gel-aerobevel-chip gel-aero-red"], ["++O_", "++", "span", "gel-aerobevel-chip gel-aero-orange"], ["++GL_", "++", "span", "gel-aerobevel-chip gel-aero-gold"], ["++Y_", "++", "span", "gel-aerobevel-chip gel-aero-yellow"], ["++L_", "++", "span", "gel-aerobevel-chip gel-aero-lime"], ["++G_", "++", "span", "gel-aerobevel-chip gel-aero-green"], ["++TU_", "++", "span", "gel-aerobevel-chip gel-aero-turquoise"], ["++T_", "++", "span", "gel-aerobevel-chip gel-aero-teal"], ["++C_", "++", "span", "gel-aerobevel-chip gel-aero-cyan"], ["++B_", "++", "span", "gel-aerobevel-chip gel-aero-blue"], ["++PR_", "++", "span", "gel-aerobevel-chip gel-aero-purple"], ["++PK_", "++", "span", "gel-aerobevel-chip gel-aero-pink"], ["++SL_", "++", "span", "gel-aerobevel-chip gel-aero-slate"], ["++W_", "++", "span", "gel-aerobevel-chip gel-aero-white"], ["++FG_", "++", "span", "gel-aerobevel-chip gel-aero-fog"], ["++BK_", "++", "span", "gel-aerobevel-chip gel-aero-black"], ["++R/", "++", "span", "gel-aeroswipe-chip gel-aero-red"], ["++O/", "++", "span", "gel-aeroswipe-chip gel-aero-orange"], ["++GL/", "++", "span", "gel-aeroswipe-chip gel-aero-gold"], ["++Y/", "++", "span", "gel-aeroswipe-chip gel-aero-yellow"], ["++L/", "++", "span", "gel-aeroswipe-chip gel-aero-lime"], ["++G/", "++", "span", "gel-aeroswipe-chip gel-aero-green"], ["++TU/", "++", "span", "gel-aeroswipe-chip gel-aero-turquoise"], ["++T/", "++", "span", "gel-aeroswipe-chip gel-aero-teal"], ["++C/", "++", "span", "gel-aeroswipe-chip gel-aero-cyan"], ["++B/", "++", "span", "gel-aeroswipe-chip gel-aero-blue"], ["++PR/", "++", "span", "gel-aeroswipe-chip gel-aero-purple"], ["++PK/", "++", "span", "gel-aeroswipe-chip gel-aero-pink"], ["++SL/", "++", "span", "gel-aeroswipe-chip gel-aero-slate"], ["++W/", "++", "span", "gel-aeroswipe-chip gel-aero-white"], ["++FG/", "++", "span", "gel-aeroswipe-chip gel-aero-fog"], ["++BK/", "++", "span", "gel-aeroswipe-chip gel-aero-black"], ["++R-", "++", "span", "gel-aerotape-chip gel-aero-red"], ["++O-", "++", "span", "gel-aerotape-chip gel-aero-orange"], ["++GL-", "++", "span", "gel-aerotape-chip gel-aero-gold"], ["++Y-", "++", "span", "gel-aerotape-chip gel-aero-yellow"], ["++L-", "++", "span", "gel-aerotape-chip gel-aero-lime"], ["++G-", "++", "span", "gel-aerotape-chip gel-aero-green"], ["++TU-", "++", "span", "gel-aerotape-chip gel-aero-turquoise"], ["++T-", "++", "span", "gel-aerotape-chip gel-aero-teal"], ["++C-", "++", "span", "gel-aerotape-chip gel-aero-cyan"], ["++B-", "++", "span", "gel-aerotape-chip gel-aero-blue"], ["++PR-", "++", "span", "gel-aerotape-chip gel-aero-purple"], ["++PK-", "++", "span", "gel-aerotape-chip gel-aero-pink"], ["++SL-", "++", "span", "gel-aerotape-chip gel-aero-slate"], ["++W-", "++", "span", "gel-aerotape-chip gel-aero-white"], ["++FG-", "++", "span", "gel-aerotape-chip gel-aero-fog"], ["++BK-", "++", "span", "gel-aerotape-chip gel-aero-black"], ["++R@", "++", "span", "gel-aerotail-chip gel-aero-red"], ["++O@", "++", "span", "gel-aerotail-chip gel-aero-orange"], ["++GL@", "++", "span", "gel-aerotail-chip gel-aero-gold"], ["++Y@", "++", "span", "gel-aerotail-chip gel-aero-yellow"], ["++L@", "++", "span", "gel-aerotail-chip gel-aero-lime"], ["++G@", "++", "span", "gel-aerotail-chip gel-aero-green"], ["++TU@", "++", "span", "gel-aerotail-chip gel-aero-turquoise"], ["++T@", "++", "span", "gel-aerotail-chip gel-aero-teal"], ["++C@", "++", "span", "gel-aerotail-chip gel-aero-cyan"], ["++B@", "++", "span", "gel-aerotail-chip gel-aero-blue"], ["++PR@", "++", "span", "gel-aerotail-chip gel-aero-purple"], ["++PK@", "++", "span", "gel-aerotail-chip gel-aero-pink"], ["++SL@", "++", "span", "gel-aerotail-chip gel-aero-slate"], ["++W@", "++", "span", "gel-aerotail-chip gel-aero-white"], ["++FG@", "++", "span", "gel-aerotail-chip gel-aero-fog"], ["++BK@", "++", "span", "gel-aerotail-chip gel-aero-black"], ["++R;", "++", "span", "gel-aerostack-chip gel-aero-red"], ["++O;", "++", "span", "gel-aerostack-chip gel-aero-orange"], ["++GL;", "++", "span", "gel-aerostack-chip gel-aero-gold"], ["++Y;", "++", "span", "gel-aerostack-chip gel-aero-yellow"], ["++L;", "++", "span", "gel-aerostack-chip gel-aero-lime"], ["++G;", "++", "span", "gel-aerostack-chip gel-aero-green"], ["++TU;", "++", "span", "gel-aerostack-chip gel-aero-turquoise"], ["++T;", "++", "span", "gel-aerostack-chip gel-aero-teal"], ["++C;", "++", "span", "gel-aerostack-chip gel-aero-cyan"], ["++B;", "++", "span", "gel-aerostack-chip gel-aero-blue"], ["++PR;", "++", "span", "gel-aerostack-chip gel-aero-purple"], ["++PK;", "++", "span", "gel-aerostack-chip gel-aero-pink"], ["++SL;", "++", "span", "gel-aerostack-chip gel-aero-slate"], ["++W;", "++", "span", "gel-aerostack-chip gel-aero-white"], ["++FG;", "++", "span", "gel-aerostack-chip gel-aero-fog"], ["++BK;", "++", "span", "gel-aerostack-chip gel-aero-black"], ["!!#R#", "#", "span", "gel-rim-chip gel-rim-red"], ["!!#O#", "#", "span", "gel-rim-chip gel-rim-orange"], ["!!#GL#", "#", "span", "gel-rim-chip gel-rim-gold"], ["!!#Y#", "#", "span", "gel-rim-chip gel-rim-yellow"], ["!!#L#", "#", "span", "gel-rim-chip gel-rim-lime"], ["!!#G#", "#", "span", "gel-rim-chip gel-rim-green"], ["!!#TU#", "#", "span", "gel-rim-chip gel-rim-turquoise"], ["!!#T#", "#", "span", "gel-rim-chip gel-rim-teal"], ["!!#C#", "#", "span", "gel-rim-chip gel-rim-cyan"], ["!!#B#", "#", "span", "gel-rim-chip gel-rim-blue"], ["!!#PR#", "#", "span", "gel-rim-chip gel-rim-purple"], ["!!#PK#", "#", "span", "gel-rim-chip gel-rim-pink"], ["!!#SL#", "#", "span", "gel-rim-chip gel-rim-slate"], ["!!#W#", "#", "span", "gel-rim-chip gel-rim-white"], ["!!#FG#", "#", "span", "gel-rim-chip gel-rim-fog"], ["!!#BK#", "#", "span", "gel-rim-chip gel-rim-black"], ["!!^R#", "#", "span", "gel-rimliquid-chip gel-rim-red"], ["!!^O#", "#", "span", "gel-rimliquid-chip gel-rim-orange"], ["!!^GL#", "#", "span", "gel-rimliquid-chip gel-rim-gold"], ["!!^Y#", "#", "span", "gel-rimliquid-chip gel-rim-yellow"], ["!!^L#", "#", "span", "gel-rimliquid-chip gel-rim-lime"], ["!!^G#", "#", "span", "gel-rimliquid-chip gel-rim-green"], ["!!^TU#", "#", "span", "gel-rimliquid-chip gel-rim-turquoise"], ["!!^T#", "#", "span", "gel-rimliquid-chip gel-rim-teal"], ["!!^C#", "#", "span", "gel-rimliquid-chip gel-rim-cyan"], ["!!^B#", "#", "span", "gel-rimliquid-chip gel-rim-blue"], ["!!^PR#", "#", "span", "gel-rimliquid-chip gel-rim-purple"], ["!!^PK#", "#", "span", "gel-rimliquid-chip gel-rim-pink"], ["!!^SL#", "#", "span", "gel-rimliquid-chip gel-rim-slate"], ["!!^W#", "#", "span", "gel-rimliquid-chip gel-rim-white"], ["!!^FG#", "#", "span", "gel-rimliquid-chip gel-rim-fog"], ["!!^BK#", "#", "span", "gel-rimliquid-chip gel-rim-black"], ["!!~R#", "#", "span", "gel-rimstripe-chip gel-rim-red"], ["!!~O#", "#", "span", "gel-rimstripe-chip gel-rim-orange"], ["!!~GL#", "#", "span", "gel-rimstripe-chip gel-rim-gold"], ["!!~Y#", "#", "span", "gel-rimstripe-chip gel-rim-yellow"], ["!!~L#", "#", "span", "gel-rimstripe-chip gel-rim-lime"], ["!!~G#", "#", "span", "gel-rimstripe-chip gel-rim-green"], ["!!~TU#", "#", "span", "gel-rimstripe-chip gel-rim-turquoise"], ["!!~T#", "#", "span", "gel-rimstripe-chip gel-rim-teal"], ["!!~C#", "#", "span", "gel-rimstripe-chip gel-rim-cyan"], ["!!~B#", "#", "span", "gel-rimstripe-chip gel-rim-blue"], ["!!~PR#", "#", "span", "gel-rimstripe-chip gel-rim-purple"], ["!!~PK#", "#", "span", "gel-rimstripe-chip gel-rim-pink"], ["!!~SL#", "#", "span", "gel-rimstripe-chip gel-rim-slate"], ["!!~W#", "#", "span", "gel-rimstripe-chip gel-rim-white"], ["!!~FG#", "#", "span", "gel-rimstripe-chip gel-rim-fog"], ["!!~BK#", "#", "span", "gel-rimstripe-chip gel-rim-black"], ["!!=R#", "#", "span", "gel-rimaccent-chip gel-rim-red"], ["!!=O#", "#", "span", "gel-rimaccent-chip gel-rim-orange"], ["!!=GL#", "#", "span", "gel-rimaccent-chip gel-rim-gold"], ["!!=Y#", "#", "span", "gel-rimaccent-chip gel-rim-yellow"], ["!!=L#", "#", "span", "gel-rimaccent-chip gel-rim-lime"], ["!!=G#", "#", "span", "gel-rimaccent-chip gel-rim-green"], ["!!=TU#", "#", "span", "gel-rimaccent-chip gel-rim-turquoise"], ["!!=T#", "#", "span", "gel-rimaccent-chip gel-rim-teal"], ["!!=C#", "#", "span", "gel-rimaccent-chip gel-rim-cyan"], ["!!=B#", "#", "span", "gel-rimaccent-chip gel-rim-blue"], ["!!=PR#", "#", "span", "gel-rimaccent-chip gel-rim-purple"], ["!!=PK#", "#", "span", "gel-rimaccent-chip gel-rim-pink"], ["!!=SL#", "#", "span", "gel-rimaccent-chip gel-rim-slate"], ["!!=W#", "#", "span", "gel-rimaccent-chip gel-rim-white"], ["!!=FG#", "#", "span", "gel-rimaccent-chip gel-rim-fog"], ["!!=BK#", "#", "span", "gel-rimaccent-chip gel-rim-black"], ["!!+R#", "#", "span", "gel-rimneon-chip gel-rim-red"], ["!!+O#", "#", "span", "gel-rimneon-chip gel-rim-orange"], ["!!+GL#", "#", "span", "gel-rimneon-chip gel-rim-gold"], ["!!+Y#", "#", "span", "gel-rimneon-chip gel-rim-yellow"], ["!!+L#", "#", "span", "gel-rimneon-chip gel-rim-lime"], ["!!+G#", "#", "span", "gel-rimneon-chip gel-rim-green"], ["!!+TU#", "#", "span", "gel-rimneon-chip gel-rim-turquoise"], ["!!+T#", "#", "span", "gel-rimneon-chip gel-rim-teal"], ["!!+C#", "#", "span", "gel-rimneon-chip gel-rim-cyan"], ["!!+B#", "#", "span", "gel-rimneon-chip gel-rim-blue"], ["!!+PR#", "#", "span", "gel-rimneon-chip gel-rim-purple"], ["!!+PK#", "#", "span", "gel-rimneon-chip gel-rim-pink"], ["!!+SL#", "#", "span", "gel-rimneon-chip gel-rim-slate"], ["!!+W#", "#", "span", "gel-rimneon-chip gel-rim-white"], ["!!+FG#", "#", "span", "gel-rimneon-chip gel-rim-fog"], ["!!+BK#", "#", "span", "gel-rimneon-chip gel-rim-black"], ["!!%R#", "#", "span", "gel-rimfrost-chip gel-rim-red"], ["!!%O#", "#", "span", "gel-rimfrost-chip gel-rim-orange"], ["!!%GL#", "#", "span", "gel-rimfrost-chip gel-rim-gold"], ["!!%Y#", "#", "span", "gel-rimfrost-chip gel-rim-yellow"], ["!!%L#", "#", "span", "gel-rimfrost-chip gel-rim-lime"], ["!!%G#", "#", "span", "gel-rimfrost-chip gel-rim-green"], ["!!%TU#", "#", "span", "gel-rimfrost-chip gel-rim-turquoise"], ["!!%T#", "#", "span", "gel-rimfrost-chip gel-rim-teal"], ["!!%C#", "#", "span", "gel-rimfrost-chip gel-rim-cyan"], ["!!%B#", "#", "span", "gel-rimfrost-chip gel-rim-blue"], ["!!%PR#", "#", "span", "gel-rimfrost-chip gel-rim-purple"], ["!!%PK#", "#", "span", "gel-rimfrost-chip gel-rim-pink"], ["!!%SL#", "#", "span", "gel-rimfrost-chip gel-rim-slate"], ["!!%W#", "#", "span", "gel-rimfrost-chip gel-rim-white"], ["!!%FG#", "#", "span", "gel-rimfrost-chip gel-rim-fog"], ["!!%BK#", "#", "span", "gel-rimfrost-chip gel-rim-black"], ["!!:R#", "#", "span", "gel-rimdouble-chip gel-rim-red"], ["!!:O#", "#", "span", "gel-rimdouble-chip gel-rim-orange"], ["!!:GL#", "#", "span", "gel-rimdouble-chip gel-rim-gold"], ["!!:Y#", "#", "span", "gel-rimdouble-chip gel-rim-yellow"], ["!!:L#", "#", "span", "gel-rimdouble-chip gel-rim-lime"], ["!!:G#", "#", "span", "gel-rimdouble-chip gel-rim-green"], ["!!:TU#", "#", "span", "gel-rimdouble-chip gel-rim-turquoise"], ["!!:T#", "#", "span", "gel-rimdouble-chip gel-rim-teal"], ["!!:C#", "#", "span", "gel-rimdouble-chip gel-rim-cyan"], ["!!:B#", "#", "span", "gel-rimdouble-chip gel-rim-blue"], ["!!:PR#", "#", "span", "gel-rimdouble-chip gel-rim-purple"], ["!!:PK#", "#", "span", "gel-rimdouble-chip gel-rim-pink"], ["!!:SL#", "#", "span", "gel-rimdouble-chip gel-rim-slate"], ["!!:W#", "#", "span", "gel-rimdouble-chip gel-rim-white"], ["!!:FG#", "#", "span", "gel-rimdouble-chip gel-rim-fog"], ["!!:BK#", "#", "span", "gel-rimdouble-chip gel-rim-black"], ["!!;R#", "#", "span", "gel-rimdots-chip gel-rim-red"], ["!!;O#", "#", "span", "gel-rimdots-chip gel-rim-orange"], ["!!;GL#", "#", "span", "gel-rimdots-chip gel-rim-gold"], ["!!;Y#", "#", "span", "gel-rimdots-chip gel-rim-yellow"], ["!!;L#", "#", "span", "gel-rimdots-chip gel-rim-lime"], ["!!;G#", "#", "span", "gel-rimdots-chip gel-rim-green"], ["!!;TU#", "#", "span", "gel-rimdots-chip gel-rim-turquoise"], ["!!;T#", "#", "span", "gel-rimdots-chip gel-rim-teal"], ["!!;C#", "#", "span", "gel-rimdots-chip gel-rim-cyan"], ["!!;B#", "#", "span", "gel-rimdots-chip gel-rim-blue"], ["!!;PR#", "#", "span", "gel-rimdots-chip gel-rim-purple"], ["!!;PK#", "#", "span", "gel-rimdots-chip gel-rim-pink"], ["!!;SL#", "#", "span", "gel-rimdots-chip gel-rim-slate"], ["!!;W#", "#", "span", "gel-rimdots-chip gel-rim-white"], ["!!;FG#", "#", "span", "gel-rimdots-chip gel-rim-fog"], ["!!;BK#", "#", "span", "gel-rimdots-chip gel-rim-black"], ["!!-R#", "#", "span", "gel-rimpearl-chip gel-rim-red"], ["!!-O#", "#", "span", "gel-rimpearl-chip gel-rim-orange"], ["!!-GL#", "#", "span", "gel-rimpearl-chip gel-rim-gold"], ["!!-Y#", "#", "span", "gel-rimpearl-chip gel-rim-yellow"], ["!!-L#", "#", "span", "gel-rimpearl-chip gel-rim-lime"], ["!!-G#", "#", "span", "gel-rimpearl-chip gel-rim-green"], ["!!-TU#", "#", "span", "gel-rimpearl-chip gel-rim-turquoise"], ["!!-T#", "#", "span", "gel-rimpearl-chip gel-rim-teal"], ["!!-C#", "#", "span", "gel-rimpearl-chip gel-rim-cyan"], ["!!-B#", "#", "span", "gel-rimpearl-chip gel-rim-blue"], ["!!-PR#", "#", "span", "gel-rimpearl-chip gel-rim-purple"], ["!!-PK#", "#", "span", "gel-rimpearl-chip gel-rim-pink"], ["!!-SL#", "#", "span", "gel-rimpearl-chip gel-rim-slate"], ["!!-W#", "#", "span", "gel-rimpearl-chip gel-rim-white"], ["!!-FG#", "#", "span", "gel-rimpearl-chip gel-rim-fog"], ["!!-BK#", "#", "span", "gel-rimpearl-chip gel-rim-black"], ["!!?R#", "#", "span", "gel-rimsteel-chip gel-rim-red"], ["!!?O#", "#", "span", "gel-rimsteel-chip gel-rim-orange"], ["!!?GL#", "#", "span", "gel-rimsteel-chip gel-rim-gold"], ["!!?Y#", "#", "span", "gel-rimsteel-chip gel-rim-yellow"], ["!!?L#", "#", "span", "gel-rimsteel-chip gel-rim-lime"], ["!!?G#", "#", "span", "gel-rimsteel-chip gel-rim-green"], ["!!?TU#", "#", "span", "gel-rimsteel-chip gel-rim-turquoise"], ["!!?T#", "#", "span", "gel-rimsteel-chip gel-rim-teal"], ["!!?C#", "#", "span", "gel-rimsteel-chip gel-rim-cyan"], ["!!?B#", "#", "span", "gel-rimsteel-chip gel-rim-blue"], ["!!?PR#", "#", "span", "gel-rimsteel-chip gel-rim-purple"], ["!!?PK#", "#", "span", "gel-rimsteel-chip gel-rim-pink"], ["!!?SL#", "#", "span", "gel-rimsteel-chip gel-rim-slate"], ["!!?W#", "#", "span", "gel-rimsteel-chip gel-rim-white"], ["!!?FG#", "#", "span", "gel-rimsteel-chip gel-rim-fog"], ["!!?BK#", "#", "span", "gel-rimsteel-chip gel-rim-black"], ["!!/R#", "#", "span", "gel-rimaurora-chip gel-rim-red"], ["!!/O#", "#", "span", "gel-rimaurora-chip gel-rim-orange"], ["!!/GL#", "#", "span", "gel-rimaurora-chip gel-rim-gold"], ["!!/Y#", "#", "span", "gel-rimaurora-chip gel-rim-yellow"], ["!!/L#", "#", "span", "gel-rimaurora-chip gel-rim-lime"], ["!!/G#", "#", "span", "gel-rimaurora-chip gel-rim-green"], ["!!/TU#", "#", "span", "gel-rimaurora-chip gel-rim-turquoise"], ["!!/T#", "#", "span", "gel-rimaurora-chip gel-rim-teal"], ["!!/C#", "#", "span", "gel-rimaurora-chip gel-rim-cyan"], ["!!/B#", "#", "span", "gel-rimaurora-chip gel-rim-blue"], ["!!/PR#", "#", "span", "gel-rimaurora-chip gel-rim-purple"], ["!!/PK#", "#", "span", "gel-rimaurora-chip gel-rim-pink"], ["!!/SL#", "#", "span", "gel-rimaurora-chip gel-rim-slate"], ["!!/W#", "#", "span", "gel-rimaurora-chip gel-rim-white"], ["!!/FG#", "#", "span", "gel-rimaurora-chip gel-rim-fog"], ["!!/BK#", "#", "span", "gel-rimaurora-chip gel-rim-black"], ["!!*R#", "#", "span", "gel-rimjelly-chip gel-rim-red"], ["!!*O#", "#", "span", "gel-rimjelly-chip gel-rim-orange"], ["!!*GL#", "#", "span", "gel-rimjelly-chip gel-rim-gold"], ["!!*Y#", "#", "span", "gel-rimjelly-chip gel-rim-yellow"], ["!!*L#", "#", "span", "gel-rimjelly-chip gel-rim-lime"], ["!!*G#", "#", "span", "gel-rimjelly-chip gel-rim-green"], ["!!*TU#", "#", "span", "gel-rimjelly-chip gel-rim-turquoise"], ["!!*T#", "#", "span", "gel-rimjelly-chip gel-rim-teal"], ["!!*C#", "#", "span", "gel-rimjelly-chip gel-rim-cyan"], ["!!*B#", "#", "span", "gel-rimjelly-chip gel-rim-blue"], ["!!*PR#", "#", "span", "gel-rimjelly-chip gel-rim-purple"], ["!!*PK#", "#", "span", "gel-rimjelly-chip gel-rim-pink"], ["!!*SL#", "#", "span", "gel-rimjelly-chip gel-rim-slate"], ["!!*W#", "#", "span", "gel-rimjelly-chip gel-rim-white"], ["!!*FG#", "#", "span", "gel-rimjelly-chip gel-rim-fog"], ["!!*BK#", "#", "span", "gel-rimjelly-chip gel-rim-black"], ["!!@R#", "#", "span", "gel-rimhail-chip gel-rim-red"], ["!!@O#", "#", "span", "gel-rimhail-chip gel-rim-orange"], ["!!@GL#", "#", "span", "gel-rimhail-chip gel-rim-gold"], ["!!@Y#", "#", "span", "gel-rimhail-chip gel-rim-yellow"], ["!!@L#", "#", "span", "gel-rimhail-chip gel-rim-lime"], ["!!@G#", "#", "span", "gel-rimhail-chip gel-rim-green"], ["!!@TU#", "#", "span", "gel-rimhail-chip gel-rim-turquoise"], ["!!@T#", "#", "span", "gel-rimhail-chip gel-rim-teal"], ["!!@C#", "#", "span", "gel-rimhail-chip gel-rim-cyan"], ["!!@B#", "#", "span", "gel-rimhail-chip gel-rim-blue"], ["!!@PR#", "#", "span", "gel-rimhail-chip gel-rim-purple"], ["!!@PK#", "#", "span", "gel-rimhail-chip gel-rim-pink"], ["!!@SL#", "#", "span", "gel-rimhail-chip gel-rim-slate"], ["!!@W#", "#", "span", "gel-rimhail-chip gel-rim-white"], ["!!@FG#", "#", "span", "gel-rimhail-chip gel-rim-fog"], ["!!@BK#", "#", "span", "gel-rimhail-chip gel-rim-black"], ["!!&R#", "#", "span", "gel-rhwash-chip gel-rim-red"], ["!!&O#", "#", "span", "gel-rhwash-chip gel-rim-orange"], ["!!&GL#", "#", "span", "gel-rhwash-chip gel-rim-gold"], ["!!&Y#", "#", "span", "gel-rhwash-chip gel-rim-yellow"], ["!!&L#", "#", "span", "gel-rhwash-chip gel-rim-lime"], ["!!&G#", "#", "span", "gel-rhwash-chip gel-rim-green"], ["!!&TU#", "#", "span", "gel-rhwash-chip gel-rim-turquoise"], ["!!&T#", "#", "span", "gel-rhwash-chip gel-rim-teal"], ["!!&C#", "#", "span", "gel-rhwash-chip gel-rim-cyan"], ["!!&B#", "#", "span", "gel-rhwash-chip gel-rim-blue"], ["!!&PR#", "#", "span", "gel-rhwash-chip gel-rim-purple"], ["!!&PK#", "#", "span", "gel-rhwash-chip gel-rim-pink"], ["!!&W#", "#", "span", "gel-rhwash-chip gel-rim-white"], ["!!&FG#", "#", "span", "gel-rhwash-chip gel-rim-fog"], ["!!&SL#", "#", "span", "gel-rhwash-chip gel-rim-slate"], ["!!&BK#", "#", "span", "gel-rhwash-chip gel-rim-black"], ["!!<R#", "#", "span", "gel-rhneon-chip gel-rim-red"], ["!!<O#", "#", "span", "gel-rhneon-chip gel-rim-orange"], ["!!<GL#", "#", "span", "gel-rhneon-chip gel-rim-gold"], ["!!<Y#", "#", "span", "gel-rhneon-chip gel-rim-yellow"], ["!!<L#", "#", "span", "gel-rhneon-chip gel-rim-lime"], ["!!<G#", "#", "span", "gel-rhneon-chip gel-rim-green"], ["!!<TU#", "#", "span", "gel-rhneon-chip gel-rim-turquoise"], ["!!<T#", "#", "span", "gel-rhneon-chip gel-rim-teal"], ["!!<C#", "#", "span", "gel-rhneon-chip gel-rim-cyan"], ["!!<B#", "#", "span", "gel-rhneon-chip gel-rim-blue"], ["!!<PR#", "#", "span", "gel-rhneon-chip gel-rim-purple"], ["!!<PK#", "#", "span", "gel-rhneon-chip gel-rim-pink"], ["!!<W#", "#", "span", "gel-rhneon-chip gel-rim-white"], ["!!<FG#", "#", "span", "gel-rhneon-chip gel-rim-fog"], ["!!<SL#", "#", "span", "gel-rhneon-chip gel-rim-slate"], ["!!<BK#", "#", "span", "gel-rhneon-chip gel-rim-black"], ["!!>R#", "#", "span", "gel-rhpencil-chip gel-rim-red"], ["!!>O#", "#", "span", "gel-rhpencil-chip gel-rim-orange"], ["!!>GL#", "#", "span", "gel-rhpencil-chip gel-rim-gold"], ["!!>Y#", "#", "span", "gel-rhpencil-chip gel-rim-yellow"], ["!!>L#", "#", "span", "gel-rhpencil-chip gel-rim-lime"], ["!!>G#", "#", "span", "gel-rhpencil-chip gel-rim-green"], ["!!>TU#", "#", "span", "gel-rhpencil-chip gel-rim-turquoise"], ["!!>T#", "#", "span", "gel-rhpencil-chip gel-rim-teal"], ["!!>C#", "#", "span", "gel-rhpencil-chip gel-rim-cyan"], ["!!>B#", "#", "span", "gel-rhpencil-chip gel-rim-blue"], ["!!>PR#", "#", "span", "gel-rhpencil-chip gel-rim-purple"], ["!!>PK#", "#", "span", "gel-rhpencil-chip gel-rim-pink"], ["!!>W#", "#", "span", "gel-rhpencil-chip gel-rim-white"], ["!!>FG#", "#", "span", "gel-rhpencil-chip gel-rim-fog"], ["!!>SL#", "#", "span", "gel-rhpencil-chip gel-rim-slate"], ["!!>BK#", "#", "span", "gel-rhpencil-chip gel-rim-black"], ["!!(R#", "#", "span", "gel-rhbrush-chip gel-rim-red"], ["!!(O#", "#", "span", "gel-rhbrush-chip gel-rim-orange"], ["!!(GL#", "#", "span", "gel-rhbrush-chip gel-rim-gold"], ["!!(Y#", "#", "span", "gel-rhbrush-chip gel-rim-yellow"], ["!!(L#", "#", "span", "gel-rhbrush-chip gel-rim-lime"], ["!!(G#", "#", "span", "gel-rhbrush-chip gel-rim-green"], ["!!(TU#", "#", "span", "gel-rhbrush-chip gel-rim-turquoise"], ["!!(T#", "#", "span", "gel-rhbrush-chip gel-rim-teal"], ["!!(C#", "#", "span", "gel-rhbrush-chip gel-rim-cyan"], ["!!(B#", "#", "span", "gel-rhbrush-chip gel-rim-blue"], ["!!(PR#", "#", "span", "gel-rhbrush-chip gel-rim-purple"], ["!!(PK#", "#", "span", "gel-rhbrush-chip gel-rim-pink"], ["!!(W#", "#", "span", "gel-rhbrush-chip gel-rim-white"], ["!!(FG#", "#", "span", "gel-rhbrush-chip gel-rim-fog"], ["!!(SL#", "#", "span", "gel-rhbrush-chip gel-rim-slate"], ["!!(BK#", "#", "span", "gel-rhbrush-chip gel-rim-black"], ["!!)R#", "#", "span", "gel-rhtape-chip gel-rim-red"], ["!!)O#", "#", "span", "gel-rhtape-chip gel-rim-orange"], ["!!)GL#", "#", "span", "gel-rhtape-chip gel-rim-gold"], ["!!)Y#", "#", "span", "gel-rhtape-chip gel-rim-yellow"], ["!!)L#", "#", "span", "gel-rhtape-chip gel-rim-lime"], ["!!)G#", "#", "span", "gel-rhtape-chip gel-rim-green"], ["!!)TU#", "#", "span", "gel-rhtape-chip gel-rim-turquoise"], ["!!)T#", "#", "span", "gel-rhtape-chip gel-rim-teal"], ["!!)C#", "#", "span", "gel-rhtape-chip gel-rim-cyan"], ["!!)B#", "#", "span", "gel-rhtape-chip gel-rim-blue"], ["!!)PR#", "#", "span", "gel-rhtape-chip gel-rim-purple"], ["!!)PK#", "#", "span", "gel-rhtape-chip gel-rim-pink"], ["!!)W#", "#", "span", "gel-rhtape-chip gel-rim-white"], ["!!)FG#", "#", "span", "gel-rhtape-chip gel-rim-fog"], ["!!)SL#", "#", "span", "gel-rhtape-chip gel-rim-slate"], ["!!)BK#", "#", "span", "gel-rhtape-chip gel-rim-black"], ["!![R#", "#", "span", "gel-rhbars-chip gel-rim-red"], ["!![O#", "#", "span", "gel-rhbars-chip gel-rim-orange"], ["!![GL#", "#", "span", "gel-rhbars-chip gel-rim-gold"], ["!![Y#", "#", "span", "gel-rhbars-chip gel-rim-yellow"], ["!![L#", "#", "span", "gel-rhbars-chip gel-rim-lime"], ["!![G#", "#", "span", "gel-rhbars-chip gel-rim-green"], ["!![TU#", "#", "span", "gel-rhbars-chip gel-rim-turquoise"], ["!![T#", "#", "span", "gel-rhbars-chip gel-rim-teal"], ["!![C#", "#", "span", "gel-rhbars-chip gel-rim-cyan"], ["!![B#", "#", "span", "gel-rhbars-chip gel-rim-blue"], ["!![PR#", "#", "span", "gel-rhbars-chip gel-rim-purple"], ["!![PK#", "#", "span", "gel-rhbars-chip gel-rim-pink"], ["!![W#", "#", "span", "gel-rhbars-chip gel-rim-white"], ["!![FG#", "#", "span", "gel-rhbars-chip gel-rim-fog"], ["!![SL#", "#", "span", "gel-rhbars-chip gel-rim-slate"], ["!![BK#", "#", "span", "gel-rhbars-chip gel-rim-black"], ["!!]R#", "#", "span", "gel-rhdots-chip gel-rim-red"], ["!!]O#", "#", "span", "gel-rhdots-chip gel-rim-orange"], ["!!]GL#", "#", "span", "gel-rhdots-chip gel-rim-gold"], ["!!]Y#", "#", "span", "gel-rhdots-chip gel-rim-yellow"], ["!!]L#", "#", "span", "gel-rhdots-chip gel-rim-lime"], ["!!]G#", "#", "span", "gel-rhdots-chip gel-rim-green"], ["!!]TU#", "#", "span", "gel-rhdots-chip gel-rim-turquoise"], ["!!]T#", "#", "span", "gel-rhdots-chip gel-rim-teal"], ["!!]C#", "#", "span", "gel-rhdots-chip gel-rim-cyan"], ["!!]B#", "#", "span", "gel-rhdots-chip gel-rim-blue"], ["!!]PR#", "#", "span", "gel-rhdots-chip gel-rim-purple"], ["!!]PK#", "#", "span", "gel-rhdots-chip gel-rim-pink"], ["!!]W#", "#", "span", "gel-rhdots-chip gel-rim-white"], ["!!]FG#", "#", "span", "gel-rhdots-chip gel-rim-fog"], ["!!]SL#", "#", "span", "gel-rhdots-chip gel-rim-slate"], ["!!]BK#", "#", "span", "gel-rhdots-chip gel-rim-black"], ["!!{R#", "#", "span", "gel-rhsel-chip gel-rim-red"], ["!!{O#", "#", "span", "gel-rhsel-chip gel-rim-orange"], ["!!{GL#", "#", "span", "gel-rhsel-chip gel-rim-gold"], ["!!{Y#", "#", "span", "gel-rhsel-chip gel-rim-yellow"], ["!!{L#", "#", "span", "gel-rhsel-chip gel-rim-lime"], ["!!{G#", "#", "span", "gel-rhsel-chip gel-rim-green"], ["!!{TU#", "#", "span", "gel-rhsel-chip gel-rim-turquoise"], ["!!{T#", "#", "span", "gel-rhsel-chip gel-rim-teal"], ["!!{C#", "#", "span", "gel-rhsel-chip gel-rim-cyan"], ["!!{B#", "#", "span", "gel-rhsel-chip gel-rim-blue"], ["!!{PR#", "#", "span", "gel-rhsel-chip gel-rim-purple"], ["!!{PK#", "#", "span", "gel-rhsel-chip gel-rim-pink"], ["!!{W#", "#", "span", "gel-rhsel-chip gel-rim-white"], ["!!{FG#", "#", "span", "gel-rhsel-chip gel-rim-fog"], ["!!{SL#", "#", "span", "gel-rhsel-chip gel-rim-slate"], ["!!{BK#", "#", "span", "gel-rhsel-chip gel-rim-black"], ["!!}R#", "#", "span", "gel-rhspot-chip gel-rim-red"], ["!!}O#", "#", "span", "gel-rhspot-chip gel-rim-orange"], ["!!}GL#", "#", "span", "gel-rhspot-chip gel-rim-gold"], ["!!}Y#", "#", "span", "gel-rhspot-chip gel-rim-yellow"], ["!!}L#", "#", "span", "gel-rhspot-chip gel-rim-lime"], ["!!}G#", "#", "span", "gel-rhspot-chip gel-rim-green"], ["!!}TU#", "#", "span", "gel-rhspot-chip gel-rim-turquoise"], ["!!}T#", "#", "span", "gel-rhspot-chip gel-rim-teal"], ["!!}C#", "#", "span", "gel-rhspot-chip gel-rim-cyan"], ["!!}B#", "#", "span", "gel-rhspot-chip gel-rim-blue"], ["!!}PR#", "#", "span", "gel-rhspot-chip gel-rim-purple"], ["!!}PK#", "#", "span", "gel-rhspot-chip gel-rim-pink"], ["!!}W#", "#", "span", "gel-rhspot-chip gel-rim-white"], ["!!}FG#", "#", "span", "gel-rhspot-chip gel-rim-fog"], ["!!}SL#", "#", "span", "gel-rhspot-chip gel-rim-slate"], ["!!}BK#", "#", "span", "gel-rhspot-chip gel-rim-black"], ["!!|R#", "#", "span", "gel-rhchalk-chip gel-rim-red"], ["!!|O#", "#", "span", "gel-rhchalk-chip gel-rim-orange"], ["!!|GL#", "#", "span", "gel-rhchalk-chip gel-rim-gold"], ["!!|Y#", "#", "span", "gel-rhchalk-chip gel-rim-yellow"], ["!!|L#", "#", "span", "gel-rhchalk-chip gel-rim-lime"], ["!!|G#", "#", "span", "gel-rhchalk-chip gel-rim-green"], ["!!|TU#", "#", "span", "gel-rhchalk-chip gel-rim-turquoise"], ["!!|T#", "#", "span", "gel-rhchalk-chip gel-rim-teal"], ["!!|C#", "#", "span", "gel-rhchalk-chip gel-rim-cyan"], ["!!|B#", "#", "span", "gel-rhchalk-chip gel-rim-blue"], ["!!|PR#", "#", "span", "gel-rhchalk-chip gel-rim-purple"], ["!!|PK#", "#", "span", "gel-rhchalk-chip gel-rim-pink"], ["!!|W#", "#", "span", "gel-rhchalk-chip gel-rim-white"], ["!!|FG#", "#", "span", "gel-rhchalk-chip gel-rim-fog"], ["!!|SL#", "#", "span", "gel-rhchalk-chip gel-rim-slate"], ["!!|BK#", "#", "span", "gel-rhchalk-chip gel-rim-black"], ["!!_R#", "#", "span", "gel-rhcrayon-chip gel-rim-red"], ["!!_O#", "#", "span", "gel-rhcrayon-chip gel-rim-orange"], ["!!_GL#", "#", "span", "gel-rhcrayon-chip gel-rim-gold"], ["!!_Y#", "#", "span", "gel-rhcrayon-chip gel-rim-yellow"], ["!!_L#", "#", "span", "gel-rhcrayon-chip gel-rim-lime"], ["!!_G#", "#", "span", "gel-rhcrayon-chip gel-rim-green"], ["!!_TU#", "#", "span", "gel-rhcrayon-chip gel-rim-turquoise"], ["!!_T#", "#", "span", "gel-rhcrayon-chip gel-rim-teal"], ["!!_C#", "#", "span", "gel-rhcrayon-chip gel-rim-cyan"], ["!!_B#", "#", "span", "gel-rhcrayon-chip gel-rim-blue"], ["!!_PR#", "#", "span", "gel-rhcrayon-chip gel-rim-purple"], ["!!_PK#", "#", "span", "gel-rhcrayon-chip gel-rim-pink"], ["!!_W#", "#", "span", "gel-rhcrayon-chip gel-rim-white"], ["!!_FG#", "#", "span", "gel-rhcrayon-chip gel-rim-fog"], ["!!_SL#", "#", "span", "gel-rhcrayon-chip gel-rim-slate"], ["!!_BK#", "#", "span", "gel-rhcrayon-chip gel-rim-black"], ["!!,R#", "#", "span", "gel-rhglit-chip gel-rim-red"], ["!!,O#", "#", "span", "gel-rhglit-chip gel-rim-orange"], ["!!,GL#", "#", "span", "gel-rhglit-chip gel-rim-gold"], ["!!,Y#", "#", "span", "gel-rhglit-chip gel-rim-yellow"], ["!!,L#", "#", "span", "gel-rhglit-chip gel-rim-lime"], ["!!,G#", "#", "span", "gel-rhglit-chip gel-rim-green"], ["!!,TU#", "#", "span", "gel-rhglit-chip gel-rim-turquoise"], ["!!,T#", "#", "span", "gel-rhglit-chip gel-rim-teal"], ["!!,C#", "#", "span", "gel-rhglit-chip gel-rim-cyan"], ["!!,B#", "#", "span", "gel-rhglit-chip gel-rim-blue"], ["!!,PR#", "#", "span", "gel-rhglit-chip gel-rim-purple"], ["!!,PK#", "#", "span", "gel-rhglit-chip gel-rim-pink"], ["!!,W#", "#", "span", "gel-rhglit-chip gel-rim-white"], ["!!,FG#", "#", "span", "gel-rhglit-chip gel-rim-fog"], ["!!,SL#", "#", "span", "gel-rhglit-chip gel-rim-slate"], ["!!,BK#", "#", "span", "gel-rhglit-chip gel-rim-black"], ["!!.R#", "#", "span", "gel-rhwater-chip gel-rim-red"], ["!!.O#", "#", "span", "gel-rhwater-chip gel-rim-orange"], ["!!.GL#", "#", "span", "gel-rhwater-chip gel-rim-gold"], ["!!.Y#", "#", "span", "gel-rhwater-chip gel-rim-yellow"], ["!!.L#", "#", "span", "gel-rhwater-chip gel-rim-lime"], ["!!.G#", "#", "span", "gel-rhwater-chip gel-rim-green"], ["!!.TU#", "#", "span", "gel-rhwater-chip gel-rim-turquoise"], ["!!.T#", "#", "span", "gel-rhwater-chip gel-rim-teal"], ["!!.C#", "#", "span", "gel-rhwater-chip gel-rim-cyan"], ["!!.B#", "#", "span", "gel-rhwater-chip gel-rim-blue"], ["!!.PR#", "#", "span", "gel-rhwater-chip gel-rim-purple"], ["!!.PK#", "#", "span", "gel-rhwater-chip gel-rim-pink"], ["!!.W#", "#", "span", "gel-rhwater-chip gel-rim-white"], ["!!.FG#", "#", "span", "gel-rhwater-chip gel-rim-fog"], ["!!.SL#", "#", "span", "gel-rhwater-chip gel-rim-slate"], ["!!.BK#", "#", "span", "gel-rhwater-chip gel-rim-black"], ["!!\"R#", "#", "span", "gel-rhscrib-chip gel-rim-red"], ["!!\"O#", "#", "span", "gel-rhscrib-chip gel-rim-orange"], ["!!\"GL#", "#", "span", "gel-rhscrib-chip gel-rim-gold"], ["!!\"Y#", "#", "span", "gel-rhscrib-chip gel-rim-yellow"], ["!!\"L#", "#", "span", "gel-rhscrib-chip gel-rim-lime"], ["!!\"G#", "#", "span", "gel-rhscrib-chip gel-rim-green"], ["!!\"TU#", "#", "span", "gel-rhscrib-chip gel-rim-turquoise"], ["!!\"T#", "#", "span", "gel-rhscrib-chip gel-rim-teal"], ["!!\"C#", "#", "span", "gel-rhscrib-chip gel-rim-cyan"], ["!!\"B#", "#", "span", "gel-rhscrib-chip gel-rim-blue"], ["!!\"PR#", "#", "span", "gel-rhscrib-chip gel-rim-purple"], ["!!\"PK#", "#", "span", "gel-rhscrib-chip gel-rim-pink"], ["!!\"W#", "#", "span", "gel-rhscrib-chip gel-rim-white"], ["!!\"FG#", "#", "span", "gel-rhscrib-chip gel-rim-fog"], ["!!\"SL#", "#", "span", "gel-rhscrib-chip gel-rim-slate"], ["!!\"BK#", "#", "span", "gel-rhscrib-chip gel-rim-black"], ["!!'R#", "#", "span", "gel-rhsticky-chip gel-rim-red"], ["!!'O#", "#", "span", "gel-rhsticky-chip gel-rim-orange"], ["!!'GL#", "#", "span", "gel-rhsticky-chip gel-rim-gold"], ["!!'Y#", "#", "span", "gel-rhsticky-chip gel-rim-yellow"], ["!!'L#", "#", "span", "gel-rhsticky-chip gel-rim-lime"], ["!!'G#", "#", "span", "gel-rhsticky-chip gel-rim-green"], ["!!'TU#", "#", "span", "gel-rhsticky-chip gel-rim-turquoise"], ["!!'T#", "#", "span", "gel-rhsticky-chip gel-rim-teal"], ["!!'C#", "#", "span", "gel-rhsticky-chip gel-rim-cyan"], ["!!'B#", "#", "span", "gel-rhsticky-chip gel-rim-blue"], ["!!'PR#", "#", "span", "gel-rhsticky-chip gel-rim-purple"], ["!!'PK#", "#", "span", "gel-rhsticky-chip gel-rim-pink"], ["!!'W#", "#", "span", "gel-rhsticky-chip gel-rim-white"], ["!!'FG#", "#", "span", "gel-rhsticky-chip gel-rim-fog"], ["!!'SL#", "#", "span", "gel-rhsticky-chip gel-rim-slate"], ["!!'BK#", "#", "span", "gel-rhsticky-chip gel-rim-black"], ["!!1R#", "#", "span", "gel-rhglow-chip gel-rim-red"], ["!!1O#", "#", "span", "gel-rhglow-chip gel-rim-orange"], ["!!1GL#", "#", "span", "gel-rhglow-chip gel-rim-gold"], ["!!1Y#", "#", "span", "gel-rhglow-chip gel-rim-yellow"], ["!!1L#", "#", "span", "gel-rhglow-chip gel-rim-lime"], ["!!1G#", "#", "span", "gel-rhglow-chip gel-rim-green"], ["!!1TU#", "#", "span", "gel-rhglow-chip gel-rim-turquoise"], ["!!1T#", "#", "span", "gel-rhglow-chip gel-rim-teal"], ["!!1C#", "#", "span", "gel-rhglow-chip gel-rim-cyan"], ["!!1B#", "#", "span", "gel-rhglow-chip gel-rim-blue"], ["!!1PR#", "#", "span", "gel-rhglow-chip gel-rim-purple"], ["!!1PK#", "#", "span", "gel-rhglow-chip gel-rim-pink"], ["!!1W#", "#", "span", "gel-rhglow-chip gel-rim-white"], ["!!1FG#", "#", "span", "gel-rhglow-chip gel-rim-fog"], ["!!1SL#", "#", "span", "gel-rhglow-chip gel-rim-slate"], ["!!1BK#", "#", "span", "gel-rhglow-chip gel-rim-black"], ["!!2R#", "#", "span", "gel-rhsun-chip gel-rim-red"], ["!!2O#", "#", "span", "gel-rhsun-chip gel-rim-orange"], ["!!2GL#", "#", "span", "gel-rhsun-chip gel-rim-gold"], ["!!2Y#", "#", "span", "gel-rhsun-chip gel-rim-yellow"], ["!!2L#", "#", "span", "gel-rhsun-chip gel-rim-lime"], ["!!2G#", "#", "span", "gel-rhsun-chip gel-rim-green"], ["!!2TU#", "#", "span", "gel-rhsun-chip gel-rim-turquoise"], ["!!2T#", "#", "span", "gel-rhsun-chip gel-rim-teal"], ["!!2C#", "#", "span", "gel-rhsun-chip gel-rim-cyan"], ["!!2B#", "#", "span", "gel-rhsun-chip gel-rim-blue"], ["!!2PR#", "#", "span", "gel-rhsun-chip gel-rim-purple"], ["!!2PK#", "#", "span", "gel-rhsun-chip gel-rim-pink"], ["!!2W#", "#", "span", "gel-rhsun-chip gel-rim-white"], ["!!2FG#", "#", "span", "gel-rhsun-chip gel-rim-fog"], ["!!2SL#", "#", "span", "gel-rhsun-chip gel-rim-slate"], ["!!2BK#", "#", "span", "gel-rhsun-chip gel-rim-black"], ["!!3R#", "#", "span", "gel-rhbleed-chip gel-rim-red"], ["!!3O#", "#", "span", "gel-rhbleed-chip gel-rim-orange"], ["!!3GL#", "#", "span", "gel-rhbleed-chip gel-rim-gold"], ["!!3Y#", "#", "span", "gel-rhbleed-chip gel-rim-yellow"], ["!!3L#", "#", "span", "gel-rhbleed-chip gel-rim-lime"], ["!!3G#", "#", "span", "gel-rhbleed-chip gel-rim-green"], ["!!3TU#", "#", "span", "gel-rhbleed-chip gel-rim-turquoise"], ["!!3T#", "#", "span", "gel-rhbleed-chip gel-rim-teal"], ["!!3C#", "#", "span", "gel-rhbleed-chip gel-rim-cyan"], ["!!3B#", "#", "span", "gel-rhbleed-chip gel-rim-blue"], ["!!3PR#", "#", "span", "gel-rhbleed-chip gel-rim-purple"], ["!!3PK#", "#", "span", "gel-rhbleed-chip gel-rim-pink"], ["!!3W#", "#", "span", "gel-rhbleed-chip gel-rim-white"], ["!!3FG#", "#", "span", "gel-rhbleed-chip gel-rim-fog"], ["!!3SL#", "#", "span", "gel-rhbleed-chip gel-rim-slate"], ["!!3BK#", "#", "span", "gel-rhbleed-chip gel-rim-black"], ["!!4R#", "#", "span", "gel-rhcut-chip gel-rim-red"], ["!!4O#", "#", "span", "gel-rhcut-chip gel-rim-orange"], ["!!4GL#", "#", "span", "gel-rhcut-chip gel-rim-gold"], ["!!4Y#", "#", "span", "gel-rhcut-chip gel-rim-yellow"], ["!!4L#", "#", "span", "gel-rhcut-chip gel-rim-lime"], ["!!4G#", "#", "span", "gel-rhcut-chip gel-rim-green"], ["!!4TU#", "#", "span", "gel-rhcut-chip gel-rim-turquoise"], ["!!4T#", "#", "span", "gel-rhcut-chip gel-rim-teal"], ["!!4C#", "#", "span", "gel-rhcut-chip gel-rim-cyan"], ["!!4B#", "#", "span", "gel-rhcut-chip gel-rim-blue"], ["!!4PR#", "#", "span", "gel-rhcut-chip gel-rim-purple"], ["!!4PK#", "#", "span", "gel-rhcut-chip gel-rim-pink"], ["!!4W#", "#", "span", "gel-rhcut-chip gel-rim-white"], ["!!4FG#", "#", "span", "gel-rhcut-chip gel-rim-fog"], ["!!4SL#", "#", "span", "gel-rhcut-chip gel-rim-slate"], ["!!4BK#", "#", "span", "gel-rhcut-chip gel-rim-black"], ["!!5R#", "#", "span", "gel-rhscan-chip gel-rim-red"], ["!!5O#", "#", "span", "gel-rhscan-chip gel-rim-orange"], ["!!5GL#", "#", "span", "gel-rhscan-chip gel-rim-gold"], ["!!5Y#", "#", "span", "gel-rhscan-chip gel-rim-yellow"], ["!!5L#", "#", "span", "gel-rhscan-chip gel-rim-lime"], ["!!5G#", "#", "span", "gel-rhscan-chip gel-rim-green"], ["!!5TU#", "#", "span", "gel-rhscan-chip gel-rim-turquoise"], ["!!5T#", "#", "span", "gel-rhscan-chip gel-rim-teal"], ["!!5C#", "#", "span", "gel-rhscan-chip gel-rim-cyan"], ["!!5B#", "#", "span", "gel-rhscan-chip gel-rim-blue"], ["!!5PR#", "#", "span", "gel-rhscan-chip gel-rim-purple"], ["!!5PK#", "#", "span", "gel-rhscan-chip gel-rim-pink"], ["!!5W#", "#", "span", "gel-rhscan-chip gel-rim-white"], ["!!5FG#", "#", "span", "gel-rhscan-chip gel-rim-fog"], ["!!5SL#", "#", "span", "gel-rhscan-chip gel-rim-slate"], ["!!5BK#", "#", "span", "gel-rhscan-chip gel-rim-black"], ["!!6R#", "#", "span", "gel-rharrow-chip gel-rim-red"], ["!!6O#", "#", "span", "gel-rharrow-chip gel-rim-orange"], ["!!6GL#", "#", "span", "gel-rharrow-chip gel-rim-gold"], ["!!6Y#", "#", "span", "gel-rharrow-chip gel-rim-yellow"], ["!!6L#", "#", "span", "gel-rharrow-chip gel-rim-lime"], ["!!6G#", "#", "span", "gel-rharrow-chip gel-rim-green"], ["!!6TU#", "#", "span", "gel-rharrow-chip gel-rim-turquoise"], ["!!6T#", "#", "span", "gel-rharrow-chip gel-rim-teal"], ["!!6C#", "#", "span", "gel-rharrow-chip gel-rim-cyan"], ["!!6B#", "#", "span", "gel-rharrow-chip gel-rim-blue"], ["!!6PR#", "#", "span", "gel-rharrow-chip gel-rim-purple"], ["!!6PK#", "#", "span", "gel-rharrow-chip gel-rim-pink"], ["!!6W#", "#", "span", "gel-rharrow-chip gel-rim-white"], ["!!6FG#", "#", "span", "gel-rharrow-chip gel-rim-fog"], ["!!6SL#", "#", "span", "gel-rharrow-chip gel-rim-slate"], ["!!6BK#", "#", "span", "gel-rharrow-chip gel-rim-black"], ["!!7R#", "#", "span", "gel-rhgrid-chip gel-rim-red"], ["!!7O#", "#", "span", "gel-rhgrid-chip gel-rim-orange"], ["!!7GL#", "#", "span", "gel-rhgrid-chip gel-rim-gold"], ["!!7Y#", "#", "span", "gel-rhgrid-chip gel-rim-yellow"], ["!!7L#", "#", "span", "gel-rhgrid-chip gel-rim-lime"], ["!!7G#", "#", "span", "gel-rhgrid-chip gel-rim-green"], ["!!7TU#", "#", "span", "gel-rhgrid-chip gel-rim-turquoise"], ["!!7T#", "#", "span", "gel-rhgrid-chip gel-rim-teal"], ["!!7C#", "#", "span", "gel-rhgrid-chip gel-rim-cyan"], ["!!7B#", "#", "span", "gel-rhgrid-chip gel-rim-blue"], ["!!7PR#", "#", "span", "gel-rhgrid-chip gel-rim-purple"], ["!!7PK#", "#", "span", "gel-rhgrid-chip gel-rim-pink"], ["!!7W#", "#", "span", "gel-rhgrid-chip gel-rim-white"], ["!!7FG#", "#", "span", "gel-rhgrid-chip gel-rim-fog"], ["!!7SL#", "#", "span", "gel-rhgrid-chip gel-rim-slate"], ["!!7BK#", "#", "span", "gel-rhgrid-chip gel-rim-black"], ["!!8R#", "#", "span", "gel-rhhalf-chip gel-rim-red"], ["!!8O#", "#", "span", "gel-rhhalf-chip gel-rim-orange"], ["!!8GL#", "#", "span", "gel-rhhalf-chip gel-rim-gold"], ["!!8Y#", "#", "span", "gel-rhhalf-chip gel-rim-yellow"], ["!!8L#", "#", "span", "gel-rhhalf-chip gel-rim-lime"], ["!!8G#", "#", "span", "gel-rhhalf-chip gel-rim-green"], ["!!8TU#", "#", "span", "gel-rhhalf-chip gel-rim-turquoise"], ["!!8T#", "#", "span", "gel-rhhalf-chip gel-rim-teal"], ["!!8C#", "#", "span", "gel-rhhalf-chip gel-rim-cyan"], ["!!8B#", "#", "span", "gel-rhhalf-chip gel-rim-blue"], ["!!8PR#", "#", "span", "gel-rhhalf-chip gel-rim-purple"], ["!!8PK#", "#", "span", "gel-rhhalf-chip gel-rim-pink"], ["!!8W#", "#", "span", "gel-rhhalf-chip gel-rim-white"], ["!!8FG#", "#", "span", "gel-rhhalf-chip gel-rim-fog"], ["!!8SL#", "#", "span", "gel-rhhalf-chip gel-rim-slate"], ["!!8BK#", "#", "span", "gel-rhhalf-chip gel-rim-black"], ["!!9R#", "#", "span", "gel-rhwavy-chip gel-rim-red"], ["!!9O#", "#", "span", "gel-rhwavy-chip gel-rim-orange"], ["!!9GL#", "#", "span", "gel-rhwavy-chip gel-rim-gold"], ["!!9Y#", "#", "span", "gel-rhwavy-chip gel-rim-yellow"], ["!!9L#", "#", "span", "gel-rhwavy-chip gel-rim-lime"], ["!!9G#", "#", "span", "gel-rhwavy-chip gel-rim-green"], ["!!9TU#", "#", "span", "gel-rhwavy-chip gel-rim-turquoise"], ["!!9T#", "#", "span", "gel-rhwavy-chip gel-rim-teal"], ["!!9C#", "#", "span", "gel-rhwavy-chip gel-rim-cyan"], ["!!9B#", "#", "span", "gel-rhwavy-chip gel-rim-blue"], ["!!9PR#", "#", "span", "gel-rhwavy-chip gel-rim-purple"], ["!!9PK#", "#", "span", "gel-rhwavy-chip gel-rim-pink"], ["!!9W#", "#", "span", "gel-rhwavy-chip gel-rim-white"], ["!!9FG#", "#", "span", "gel-rhwavy-chip gel-rim-fog"], ["!!9SL#", "#", "span", "gel-rhwavy-chip gel-rim-slate"], ["!!9BK#", "#", "span", "gel-rhwavy-chip gel-rim-black"], ["!!0R#", "#", "span", "gel-rhbrack-chip gel-rim-red"], ["!!0O#", "#", "span", "gel-rhbrack-chip gel-rim-orange"], ["!!0GL#", "#", "span", "gel-rhbrack-chip gel-rim-gold"], ["!!0Y#", "#", "span", "gel-rhbrack-chip gel-rim-yellow"], ["!!0L#", "#", "span", "gel-rhbrack-chip gel-rim-lime"], ["!!0G#", "#", "span", "gel-rhbrack-chip gel-rim-green"], ["!!0TU#", "#", "span", "gel-rhbrack-chip gel-rim-turquoise"], ["!!0T#", "#", "span", "gel-rhbrack-chip gel-rim-teal"], ["!!0C#", "#", "span", "gel-rhbrack-chip gel-rim-cyan"], ["!!0B#", "#", "span", "gel-rhbrack-chip gel-rim-blue"], ["!!0PR#", "#", "span", "gel-rhbrack-chip gel-rim-purple"], ["!!0PK#", "#", "span", "gel-rhbrack-chip gel-rim-pink"], ["!!0W#", "#", "span", "gel-rhbrack-chip gel-rim-white"], ["!!0FG#", "#", "span", "gel-rhbrack-chip gel-rim-fog"], ["!!0SL#", "#", "span", "gel-rhbrack-chip gel-rim-slate"], ["!!0BK#", "#", "span", "gel-rhbrack-chip gel-rim-black"], ["!!<]R#", "#", "span", "gel-rhribbon-chip gel-rim-red"], ["!!<]O#", "#", "span", "gel-rhribbon-chip gel-rim-orange"], ["!!<]GL#", "#", "span", "gel-rhribbon-chip gel-rim-gold"], ["!!<]Y#", "#", "span", "gel-rhribbon-chip gel-rim-yellow"], ["!!<]L#", "#", "span", "gel-rhribbon-chip gel-rim-lime"], ["!!<]G#", "#", "span", "gel-rhribbon-chip gel-rim-green"], ["!!<]TU#", "#", "span", "gel-rhribbon-chip gel-rim-turquoise"], ["!!<]T#", "#", "span", "gel-rhribbon-chip gel-rim-teal"], ["!!<]C#", "#", "span", "gel-rhribbon-chip gel-rim-cyan"], ["!!<]B#", "#", "span", "gel-rhribbon-chip gel-rim-blue"], ["!!<]PR#", "#", "span", "gel-rhribbon-chip gel-rim-purple"], ["!!<]PK#", "#", "span", "gel-rhribbon-chip gel-rim-pink"], ["!!<]W#", "#", "span", "gel-rhribbon-chip gel-rim-white"], ["!!<]FG#", "#", "span", "gel-rhribbon-chip gel-rim-fog"], ["!!<]SL#", "#", "span", "gel-rhribbon-chip gel-rim-slate"], ["!!<]BK#", "#", "span", "gel-rhribbon-chip gel-rim-black"], ["!!>]R#", "#", "span", "gel-rhburst-chip gel-rim-red"], ["!!>]O#", "#", "span", "gel-rhburst-chip gel-rim-orange"], ["!!>]GL#", "#", "span", "gel-rhburst-chip gel-rim-gold"], ["!!>]Y#", "#", "span", "gel-rhburst-chip gel-rim-yellow"], ["!!>]L#", "#", "span", "gel-rhburst-chip gel-rim-lime"], ["!!>]G#", "#", "span", "gel-rhburst-chip gel-rim-green"], ["!!>]TU#", "#", "span", "gel-rhburst-chip gel-rim-turquoise"], ["!!>]T#", "#", "span", "gel-rhburst-chip gel-rim-teal"], ["!!>]C#", "#", "span", "gel-rhburst-chip gel-rim-cyan"], ["!!>]B#", "#", "span", "gel-rhburst-chip gel-rim-blue"], ["!!>]PR#", "#", "span", "gel-rhburst-chip gel-rim-purple"], ["!!>]PK#", "#", "span", "gel-rhburst-chip gel-rim-pink"], ["!!>]W#", "#", "span", "gel-rhburst-chip gel-rim-white"], ["!!>]FG#", "#", "span", "gel-rhburst-chip gel-rim-fog"], ["!!>]SL#", "#", "span", "gel-rhburst-chip gel-rim-slate"], ["!!>]BK#", "#", "span", "gel-rhburst-chip gel-rim-black"], ["!!|]R#", "#", "span", "gel-rhfoil-chip gel-rim-red"], ["!!|]O#", "#", "span", "gel-rhfoil-chip gel-rim-orange"], ["!!|]GL#", "#", "span", "gel-rhfoil-chip gel-rim-gold"], ["!!|]Y#", "#", "span", "gel-rhfoil-chip gel-rim-yellow"], ["!!|]L#", "#", "span", "gel-rhfoil-chip gel-rim-lime"], ["!!|]G#", "#", "span", "gel-rhfoil-chip gel-rim-green"], ["!!|]TU#", "#", "span", "gel-rhfoil-chip gel-rim-turquoise"], ["!!|]T#", "#", "span", "gel-rhfoil-chip gel-rim-teal"], ["!!|]C#", "#", "span", "gel-rhfoil-chip gel-rim-cyan"], ["!!|]B#", "#", "span", "gel-rhfoil-chip gel-rim-blue"], ["!!|]PR#", "#", "span", "gel-rhfoil-chip gel-rim-purple"], ["!!|]PK#", "#", "span", "gel-rhfoil-chip gel-rim-pink"], ["!!|]W#", "#", "span", "gel-rhfoil-chip gel-rim-white"], ["!!|]FG#", "#", "span", "gel-rhfoil-chip gel-rim-fog"], ["!!|]SL#", "#", "span", "gel-rhfoil-chip gel-rim-slate"], ["!!|]BK#", "#", "span", "gel-rhfoil-chip gel-rim-black"], ["!!_]R#", "#", "span", "gel-rhstamp-chip gel-rim-red"], ["!!_]O#", "#", "span", "gel-rhstamp-chip gel-rim-orange"], ["!!_]GL#", "#", "span", "gel-rhstamp-chip gel-rim-gold"], ["!!_]Y#", "#", "span", "gel-rhstamp-chip gel-rim-yellow"], ["!!_]L#", "#", "span", "gel-rhstamp-chip gel-rim-lime"], ["!!_]G#", "#", "span", "gel-rhstamp-chip gel-rim-green"], ["!!_]TU#", "#", "span", "gel-rhstamp-chip gel-rim-turquoise"], ["!!_]T#", "#", "span", "gel-rhstamp-chip gel-rim-teal"], ["!!_]C#", "#", "span", "gel-rhstamp-chip gel-rim-cyan"], ["!!_]B#", "#", "span", "gel-rhstamp-chip gel-rim-blue"], ["!!_]PR#", "#", "span", "gel-rhstamp-chip gel-rim-purple"], ["!!_]PK#", "#", "span", "gel-rhstamp-chip gel-rim-pink"], ["!!_]W#", "#", "span", "gel-rhstamp-chip gel-rim-white"], ["!!_]FG#", "#", "span", "gel-rhstamp-chip gel-rim-fog"], ["!!_]SL#", "#", "span", "gel-rhstamp-chip gel-rim-slate"], ["!!_]BK#", "#", "span", "gel-rhstamp-chip gel-rim-black"], ["!!,]R#", "#", "span", "gel-rhlens-chip gel-rim-red"], ["!!,]O#", "#", "span", "gel-rhlens-chip gel-rim-orange"], ["!!,]GL#", "#", "span", "gel-rhlens-chip gel-rim-gold"], ["!!,]Y#", "#", "span", "gel-rhlens-chip gel-rim-yellow"], ["!!,]L#", "#", "span", "gel-rhlens-chip gel-rim-lime"], ["!!,]G#", "#", "span", "gel-rhlens-chip gel-rim-green"], ["!!,]TU#", "#", "span", "gel-rhlens-chip gel-rim-turquoise"], ["!!,]T#", "#", "span", "gel-rhlens-chip gel-rim-teal"], ["!!,]C#", "#", "span", "gel-rhlens-chip gel-rim-cyan"], ["!!,]B#", "#", "span", "gel-rhlens-chip gel-rim-blue"], ["!!,]PR#", "#", "span", "gel-rhlens-chip gel-rim-purple"], ["!!,]PK#", "#", "span", "gel-rhlens-chip gel-rim-pink"], ["!!,]W#", "#", "span", "gel-rhlens-chip gel-rim-white"], ["!!,]FG#", "#", "span", "gel-rhlens-chip gel-rim-fog"], ["!!,]SL#", "#", "span", "gel-rhlens-chip gel-rim-slate"], ["!!,]BK#", "#", "span", "gel-rhlens-chip gel-rim-black"], ["!!!R#", "#", "span", "gel-rimbadge-chip gel-rim-red"], ["!!!O#", "#", "span", "gel-rimbadge-chip gel-rim-orange"], ["!!!GL#", "#", "span", "gel-rimbadge-chip gel-rim-gold"], ["!!!Y#", "#", "span", "gel-rimbadge-chip gel-rim-yellow"], ["!!!L#", "#", "span", "gel-rimbadge-chip gel-rim-lime"], ["!!!G#", "#", "span", "gel-rimbadge-chip gel-rim-green"], ["!!!TU#", "#", "span", "gel-rimbadge-chip gel-rim-turquoise"], ["!!!T#", "#", "span", "gel-rimbadge-chip gel-rim-teal"], ["!!!C#", "#", "span", "gel-rimbadge-chip gel-rim-cyan"], ["!!!B#", "#", "span", "gel-rimbadge-chip gel-rim-blue"], ["!!!PR#", "#", "span", "gel-rimbadge-chip gel-rim-purple"], ["!!!PK#", "#", "span", "gel-rimbadge-chip gel-rim-pink"], ["!!!SL#", "#", "span", "gel-rimbadge-chip gel-rim-slate"], ["!!!W#", "#", "span", "gel-rimbadge-chip gel-rim-white"], ["!!!FG#", "#", "span", "gel-rimbadge-chip gel-rim-fog"], ["!!!BK#", "#", "span", "gel-rimbadge-chip gel-rim-black"], ["++R=", "++", "span", "gel-aeroglass-chip gel-aero-red"], ["++O=", "++", "span", "gel-aeroglass-chip gel-aero-orange"], ["++GL=", "++", "span", "gel-aeroglass-chip gel-aero-gold"], ["++Y=", "++", "span", "gel-aeroglass-chip gel-aero-yellow"], ["++L=", "++", "span", "gel-aeroglass-chip gel-aero-lime"], ["++G=", "++", "span", "gel-aeroglass-chip gel-aero-green"], ["++TU=", "++", "span", "gel-aeroglass-chip gel-aero-turquoise"], ["++T=", "++", "span", "gel-aeroglass-chip gel-aero-teal"], ["++C=", "++", "span", "gel-aeroglass-chip gel-aero-cyan"], ["++B=", "++", "span", "gel-aeroglass-chip gel-aero-blue"], ["++PR=", "++", "span", "gel-aeroglass-chip gel-aero-purple"], ["++PK=", "++", "span", "gel-aeroglass-chip gel-aero-pink"], ["++SL=", "++", "span", "gel-aeroglass-chip gel-aero-slate"], ["++W=", "++", "span", "gel-aeroglass-chip gel-aero-white"], ["++FG=", "++", "span", "gel-aeroglass-chip gel-aero-fog"], ["++BK=", "++", "span", "gel-aeroglass-chip gel-aero-black"], ["++R*", "++", "span", "gel-aeroorb-chip gel-aero-red"], ["++O*", "++", "span", "gel-aeroorb-chip gel-aero-orange"], ["++GL*", "++", "span", "gel-aeroorb-chip gel-aero-gold"], ["++Y*", "++", "span", "gel-aeroorb-chip gel-aero-yellow"], ["++L*", "++", "span", "gel-aeroorb-chip gel-aero-lime"], ["++G*", "++", "span", "gel-aeroorb-chip gel-aero-green"], ["++TU*", "++", "span", "gel-aeroorb-chip gel-aero-turquoise"], ["++T*", "++", "span", "gel-aeroorb-chip gel-aero-teal"], ["++C*", "++", "span", "gel-aeroorb-chip gel-aero-cyan"], ["++B*", "++", "span", "gel-aeroorb-chip gel-aero-blue"], ["++PR*", "++", "span", "gel-aeroorb-chip gel-aero-purple"], ["++PK*", "++", "span", "gel-aeroorb-chip gel-aero-pink"], ["++SL*", "++", "span", "gel-aeroorb-chip gel-aero-slate"], ["++W*", "++", "span", "gel-aeroorb-chip gel-aero-white"], ["++FG*", "++", "span", "gel-aeroorb-chip gel-aero-fog"], ["++BK*", "++", "span", "gel-aeroorb-chip gel-aero-black"], ["++R^", "++", "span", "gel-aeroglow-chip gel-aero-red"], ["++O^", "++", "span", "gel-aeroglow-chip gel-aero-orange"], ["++GL^", "++", "span", "gel-aeroglow-chip gel-aero-gold"], ["++Y^", "++", "span", "gel-aeroglow-chip gel-aero-yellow"], ["++L^", "++", "span", "gel-aeroglow-chip gel-aero-lime"], ["++G^", "++", "span", "gel-aeroglow-chip gel-aero-green"], ["++TU^", "++", "span", "gel-aeroglow-chip gel-aero-turquoise"], ["++T^", "++", "span", "gel-aeroglow-chip gel-aero-teal"], ["++C^", "++", "span", "gel-aeroglow-chip gel-aero-cyan"], ["++B^", "++", "span", "gel-aeroglow-chip gel-aero-blue"], ["++PR^", "++", "span", "gel-aeroglow-chip gel-aero-purple"], ["++PK^", "++", "span", "gel-aeroglow-chip gel-aero-pink"], ["++SL^", "++", "span", "gel-aeroglow-chip gel-aero-slate"], ["++W^", "++", "span", "gel-aeroglow-chip gel-aero-white"], ["++FG^", "++", "span", "gel-aeroglow-chip gel-aero-fog"], ["++BK^", "++", "span", "gel-aeroglow-chip gel-aero-black"], ["~~R~", "~~", "span", "gel-wax-chip cx-red"], ["~~O~", "~~", "span", "gel-wax-chip cx-orange"], ["~~GL~", "~~", "span", "gel-wax-chip cx-gold"], ["~~Y~", "~~", "span", "gel-wax-chip cx-yellow"], ["~~L~", "~~", "span", "gel-wax-chip cx-lime"], ["~~G~", "~~", "span", "gel-wax-chip cx-green"], ["~~TU~", "~~", "span", "gel-wax-chip cx-turquoise"], ["~~T~", "~~", "span", "gel-wax-chip cx-teal"], ["~~C~", "~~", "span", "gel-wax-chip cx-cyan"], ["~~B~", "~~", "span", "gel-wax-chip cx-blue"], ["~~PR~", "~~", "span", "gel-wax-chip cx-purple"], ["~~PK~", "~~", "span", "gel-wax-chip cx-pink"], ["~~SL~", "~~", "span", "gel-wax-chip cx-slate"], ["~~W~", "~~", "span", "gel-wax-chip cx-white"], ["~~FG~", "~~", "span", "gel-wax-chip cx-fog"], ["~~BK~", "~~", "span", "gel-wax-chip cx-black"], ["~~R=", "~~", "span", "gel-pixel-chip cx-red"], ["~~O=", "~~", "span", "gel-pixel-chip cx-orange"], ["~~GL=", "~~", "span", "gel-pixel-chip cx-gold"], ["~~Y=", "~~", "span", "gel-pixel-chip cx-yellow"], ["~~L=", "~~", "span", "gel-pixel-chip cx-lime"], ["~~G=", "~~", "span", "gel-pixel-chip cx-green"], ["~~TU=", "~~", "span", "gel-pixel-chip cx-turquoise"], ["~~T=", "~~", "span", "gel-pixel-chip cx-teal"], ["~~C=", "~~", "span", "gel-pixel-chip cx-cyan"], ["~~B=", "~~", "span", "gel-pixel-chip cx-blue"], ["~~PR=", "~~", "span", "gel-pixel-chip cx-purple"], ["~~PK=", "~~", "span", "gel-pixel-chip cx-pink"], ["~~SL=", "~~", "span", "gel-pixel-chip cx-slate"], ["~~W=", "~~", "span", "gel-pixel-chip cx-white"], ["~~FG=", "~~", "span", "gel-pixel-chip cx-fog"], ["~~BK=", "~~", "span", "gel-pixel-chip cx-black"], ["~~R.", "~~", "span", "gel-candy-chip cx-red"], ["~~O.", "~~", "span", "gel-candy-chip cx-orange"], ["~~GL.", "~~", "span", "gel-candy-chip cx-gold"], ["~~Y.", "~~", "span", "gel-candy-chip cx-yellow"], ["~~L.", "~~", "span", "gel-candy-chip cx-lime"], ["~~G.", "~~", "span", "gel-candy-chip cx-green"], ["~~TU.", "~~", "span", "gel-candy-chip cx-turquoise"], ["~~T.", "~~", "span", "gel-candy-chip cx-teal"], ["~~C.", "~~", "span", "gel-candy-chip cx-cyan"], ["~~B.", "~~", "span", "gel-candy-chip cx-blue"], ["~~PR.", "~~", "span", "gel-candy-chip cx-purple"], ["~~PK.", "~~", "span", "gel-candy-chip cx-pink"], ["~~SL.", "~~", "span", "gel-candy-chip cx-slate"], ["~~W.", "~~", "span", "gel-candy-chip cx-white"], ["~~FG.", "~~", "span", "gel-candy-chip cx-fog"], ["~~BK.", "~~", "span", "gel-candy-chip cx-black"], ["==R=", "==", "span", "gel-tube-chip cx-red"], ["==O=", "==", "span", "gel-tube-chip cx-orange"], ["==GL=", "==", "span", "gel-tube-chip cx-gold"], ["==Y=", "==", "span", "gel-tube-chip cx-yellow"], ["==L=", "==", "span", "gel-tube-chip cx-lime"], ["==G=", "==", "span", "gel-tube-chip cx-green"], ["==TU=", "==", "span", "gel-tube-chip cx-turquoise"], ["==T=", "==", "span", "gel-tube-chip cx-teal"], ["==C=", "==", "span", "gel-tube-chip cx-cyan"], ["==B=", "==", "span", "gel-tube-chip cx-blue"], ["==PR=", "==", "span", "gel-tube-chip cx-purple"], ["==PK=", "==", "span", "gel-tube-chip cx-pink"], ["==SL=", "==", "span", "gel-tube-chip cx-slate"], ["==W=", "==", "span", "gel-tube-chip cx-white"], ["==FG=", "==", "span", "gel-tube-chip cx-fog"], ["==BK=", "==", "span", "gel-tube-chip cx-black"], ["==R~", "==", "span", "gel-marquee-chip cx-red"], ["==O~", "==", "span", "gel-marquee-chip cx-orange"], ["==GL~", "==", "span", "gel-marquee-chip cx-gold"], ["==Y~", "==", "span", "gel-marquee-chip cx-yellow"], ["==L~", "==", "span", "gel-marquee-chip cx-lime"], ["==G~", "==", "span", "gel-marquee-chip cx-green"], ["==TU~", "==", "span", "gel-marquee-chip cx-turquoise"], ["==T~", "==", "span", "gel-marquee-chip cx-teal"], ["==C~", "==", "span", "gel-marquee-chip cx-cyan"], ["==B~", "==", "span", "gel-marquee-chip cx-blue"], ["==PR~", "==", "span", "gel-marquee-chip cx-purple"], ["==PK~", "==", "span", "gel-marquee-chip cx-pink"], ["==SL~", "==", "span", "gel-marquee-chip cx-slate"], ["==W~", "==", "span", "gel-marquee-chip cx-white"], ["==FG~", "==", "span", "gel-marquee-chip cx-fog"], ["==BK~", "==", "span", "gel-marquee-chip cx-black"], ["==R.", "==", "span", "gel-crystal-chip cx-red"], ["==O.", "==", "span", "gel-crystal-chip cx-orange"], ["==GL.", "==", "span", "gel-crystal-chip cx-gold"], ["==Y.", "==", "span", "gel-crystal-chip cx-yellow"], ["==L.", "==", "span", "gel-crystal-chip cx-lime"], ["==G.", "==", "span", "gel-crystal-chip cx-green"], ["==TU.", "==", "span", "gel-crystal-chip cx-turquoise"], ["==T.", "==", "span", "gel-crystal-chip cx-teal"], ["==C.", "==", "span", "gel-crystal-chip cx-cyan"], ["==B.", "==", "span", "gel-crystal-chip cx-blue"], ["==PR.", "==", "span", "gel-crystal-chip cx-purple"], ["==PK.", "==", "span", "gel-crystal-chip cx-pink"], ["==SL.", "==", "span", "gel-crystal-chip cx-slate"], ["==W.", "==", "span", "gel-crystal-chip cx-white"], ["==FG.", "==", "span", "gel-crystal-chip cx-fog"], ["==BK.", "==", "span", "gel-crystal-chip cx-black"], ["//R/", "//", "span", "gel-washi-chip cx-red"], ["//O/", "//", "span", "gel-washi-chip cx-orange"], ["//GL/", "//", "span", "gel-washi-chip cx-gold"], ["//Y/", "//", "span", "gel-washi-chip cx-yellow"], ["//L/", "//", "span", "gel-washi-chip cx-lime"], ["//G/", "//", "span", "gel-washi-chip cx-green"], ["//TU/", "//", "span", "gel-washi-chip cx-turquoise"], ["//T/", "//", "span", "gel-washi-chip cx-teal"], ["//C/", "//", "span", "gel-washi-chip cx-cyan"], ["//B/", "//", "span", "gel-washi-chip cx-blue"], ["//PR/", "//", "span", "gel-washi-chip cx-purple"], ["//PK/", "//", "span", "gel-washi-chip cx-pink"], ["//SL/", "//", "span", "gel-washi-chip cx-slate"], ["//W/", "//", "span", "gel-washi-chip cx-white"], ["//FG/", "//", "span", "gel-washi-chip cx-fog"], ["//BK/", "//", "span", "gel-washi-chip cx-black"], ["//R~", "//", "span", "gel-sticker-chip cx-red"], ["//O~", "//", "span", "gel-sticker-chip cx-orange"], ["//GL~", "//", "span", "gel-sticker-chip cx-gold"], ["//Y~", "//", "span", "gel-sticker-chip cx-yellow"], ["//L~", "//", "span", "gel-sticker-chip cx-lime"], ["//G~", "//", "span", "gel-sticker-chip cx-green"], ["//TU~", "//", "span", "gel-sticker-chip cx-turquoise"], ["//T~", "//", "span", "gel-sticker-chip cx-teal"], ["//C~", "//", "span", "gel-sticker-chip cx-cyan"], ["//B~", "//", "span", "gel-sticker-chip cx-blue"], ["//PR~", "//", "span", "gel-sticker-chip cx-purple"], ["//PK~", "//", "span", "gel-sticker-chip cx-pink"], ["//SL~", "//", "span", "gel-sticker-chip cx-slate"], ["//W~", "//", "span", "gel-sticker-chip cx-white"], ["//FG~", "//", "span", "gel-sticker-chip cx-fog"], ["//BK~", "//", "span", "gel-sticker-chip cx-black"], ["//R.", "//", "span", "gel-foil-chip cx-red"], ["//O.", "//", "span", "gel-foil-chip cx-orange"], ["//GL.", "//", "span", "gel-foil-chip cx-gold"], ["//Y.", "//", "span", "gel-foil-chip cx-yellow"], ["//L.", "//", "span", "gel-foil-chip cx-lime"], ["//G.", "//", "span", "gel-foil-chip cx-green"], ["//TU.", "//", "span", "gel-foil-chip cx-turquoise"], ["//T.", "//", "span", "gel-foil-chip cx-teal"], ["//C.", "//", "span", "gel-foil-chip cx-cyan"], ["//B.", "//", "span", "gel-foil-chip cx-blue"], ["//PR.", "//", "span", "gel-foil-chip cx-purple"], ["//PK.", "//", "span", "gel-foil-chip cx-pink"], ["//SL.", "//", "span", "gel-foil-chip cx-slate"], ["//W.", "//", "span", "gel-foil-chip cx-white"], ["//FG.", "//", "span", "gel-foil-chip cx-fog"], ["//BK.", "//", "span", "gel-foil-chip cx-black"], ["((R(", "))", "span", "gel-blueprint-chip cx-red"], ["((O(", "))", "span", "gel-blueprint-chip cx-orange"], ["((GL(", "))", "span", "gel-blueprint-chip cx-gold"], ["((Y(", "))", "span", "gel-blueprint-chip cx-yellow"], ["((L(", "))", "span", "gel-blueprint-chip cx-lime"], ["((G(", "))", "span", "gel-blueprint-chip cx-green"], ["((TU(", "))", "span", "gel-blueprint-chip cx-turquoise"], ["((T(", "))", "span", "gel-blueprint-chip cx-teal"], ["((C(", "))", "span", "gel-blueprint-chip cx-cyan"], ["((B(", "))", "span", "gel-blueprint-chip cx-blue"], ["((PR(", "))", "span", "gel-blueprint-chip cx-purple"], ["((PK(", "))", "span", "gel-blueprint-chip cx-pink"], ["((SL(", "))", "span", "gel-blueprint-chip cx-slate"], ["((W(", "))", "span", "gel-blueprint-chip cx-white"], ["((FG(", "))", "span", "gel-blueprint-chip cx-fog"], ["((BK(", "))", "span", "gel-blueprint-chip cx-black"], ["((R=", "))", "span", "gel-pebble-chip cx-red"], ["((O=", "))", "span", "gel-pebble-chip cx-orange"], ["((GL=", "))", "span", "gel-pebble-chip cx-gold"], ["((Y=", "))", "span", "gel-pebble-chip cx-yellow"], ["((L=", "))", "span", "gel-pebble-chip cx-lime"], ["((G=", "))", "span", "gel-pebble-chip cx-green"], ["((TU=", "))", "span", "gel-pebble-chip cx-turquoise"], ["((T=", "))", "span", "gel-pebble-chip cx-teal"], ["((C=", "))", "span", "gel-pebble-chip cx-cyan"], ["((B=", "))", "span", "gel-pebble-chip cx-blue"], ["((PR=", "))", "span", "gel-pebble-chip cx-purple"], ["((PK=", "))", "span", "gel-pebble-chip cx-pink"], ["((SL=", "))", "span", "gel-pebble-chip cx-slate"], ["((W=", "))", "span", "gel-pebble-chip cx-white"], ["((FG=", "))", "span", "gel-pebble-chip cx-fog"], ["((BK=", "))", "span", "gel-pebble-chip cx-black"], ["((R.", "))", "span", "gel-stub-chip cx-red"], ["((O.", "))", "span", "gel-stub-chip cx-orange"], ["((GL.", "))", "span", "gel-stub-chip cx-gold"], ["((Y.", "))", "span", "gel-stub-chip cx-yellow"], ["((L.", "))", "span", "gel-stub-chip cx-lime"], ["((G.", "))", "span", "gel-stub-chip cx-green"], ["((TU.", "))", "span", "gel-stub-chip cx-turquoise"], ["((T.", "))", "span", "gel-stub-chip cx-teal"], ["((C.", "))", "span", "gel-stub-chip cx-cyan"], ["((B.", "))", "span", "gel-stub-chip cx-blue"], ["((PR.", "))", "span", "gel-stub-chip cx-purple"], ["((PK.", "))", "span", "gel-stub-chip cx-pink"], ["((SL.", "))", "span", "gel-stub-chip cx-slate"], ["((W.", "))", "span", "gel-stub-chip cx-white"], ["((FG.", "))", "span", "gel-stub-chip cx-fog"], ["((BK.", "))", "span", "gel-stub-chip cx-black"], ["==R^", "==", "span", "gel-tape-chip cx-red"], ["==O^", "==", "span", "gel-tape-chip cx-orange"], ["==GL^", "==", "span", "gel-tape-chip cx-gold"], ["==Y^", "==", "span", "gel-tape-chip cx-yellow"], ["==L^", "==", "span", "gel-tape-chip cx-lime"], ["==G^", "==", "span", "gel-tape-chip cx-green"], ["==TU^", "==", "span", "gel-tape-chip cx-turquoise"], ["==T^", "==", "span", "gel-tape-chip cx-teal"], ["==C^", "==", "span", "gel-tape-chip cx-cyan"], ["==B^", "==", "span", "gel-tape-chip cx-blue"], ["==PR^", "==", "span", "gel-tape-chip cx-purple"], ["==PK^", "==", "span", "gel-tape-chip cx-pink"], ["==SL^", "==", "span", "gel-tape-chip cx-slate"], ["==W^", "==", "span", "gel-tape-chip cx-white"], ["==FG^", "==", "span", "gel-tape-chip cx-fog"], ["==BK^", "==", "span", "gel-tape-chip cx-black"], [";;R;", ";;", "span", "gel-logo-chip gel-logo-red"], [";;O;", ";;", "span", "gel-logo-chip gel-logo-orange"], [";;GL;", ";;", "span", "gel-logo-chip gel-logo-gold"], [";;Y;", ";;", "span", "gel-logo-chip gel-logo-yellow"], [";;L;", ";;", "span", "gel-logo-chip gel-logo-lime"], [";;G;", ";;", "span", "gel-logo-chip gel-logo-green"], [";;TU;", ";;", "span", "gel-logo-chip gel-logo-turquoise"], [";;T;", ";;", "span", "gel-logo-chip gel-logo-teal"], [";;C;", ";;", "span", "gel-logo-chip gel-logo-cyan"], [";;B;", ";;", "span", "gel-logo-chip gel-logo-blue"], [";;PR;", ";;", "span", "gel-logo-chip gel-logo-purple"], [";;PK;", ";;", "span", "gel-logo-chip gel-logo-pink"], [";;SL;", ";;", "span", "gel-logo-chip gel-logo-slate"], [";;W;", ";;", "span", "gel-logo-chip gel-logo-white"], [";;FG;", ";;", "span", "gel-logo-chip gel-logo-fog"], [";;BK;", ";;", "span", "gel-logo-chip gel-logo-black"], [";;R:", ";;", "span", "gel-logoglass-chip gel-logo-red"], [";;O:", ";;", "span", "gel-logoglass-chip gel-logo-orange"], [";;GL:", ";;", "span", "gel-logoglass-chip gel-logo-gold"], [";;Y:", ";;", "span", "gel-logoglass-chip gel-logo-yellow"], [";;L:", ";;", "span", "gel-logoglass-chip gel-logo-lime"], [";;G:", ";;", "span", "gel-logoglass-chip gel-logo-green"], [";;TU:", ";;", "span", "gel-logoglass-chip gel-logo-turquoise"], [";;T:", ";;", "span", "gel-logoglass-chip gel-logo-teal"], [";;C:", ";;", "span", "gel-logoglass-chip gel-logo-cyan"], [";;B:", ";;", "span", "gel-logoglass-chip gel-logo-blue"], [";;PR:", ";;", "span", "gel-logoglass-chip gel-logo-purple"], [";;PK:", ";;", "span", "gel-logoglass-chip gel-logo-pink"], [";;SL:", ";;", "span", "gel-logoglass-chip gel-logo-slate"], [";;W:", ";;", "span", "gel-logoglass-chip gel-logo-white"], [";;FG:", ";;", "span", "gel-logoglass-chip gel-logo-fog"], [";;BK:", ";;", "span", "gel-logoglass-chip gel-logo-black"], [";;R~", ";;", "span", "gel-logoribbon-chip gel-logo-red"], [";;O~", ";;", "span", "gel-logoribbon-chip gel-logo-orange"], [";;GL~", ";;", "span", "gel-logoribbon-chip gel-logo-gold"], [";;Y~", ";;", "span", "gel-logoribbon-chip gel-logo-yellow"], [";;L~", ";;", "span", "gel-logoribbon-chip gel-logo-lime"], [";;G~", ";;", "span", "gel-logoribbon-chip gel-logo-green"], [";;TU~", ";;", "span", "gel-logoribbon-chip gel-logo-turquoise"], [";;T~", ";;", "span", "gel-logoribbon-chip gel-logo-teal"], [";;C~", ";;", "span", "gel-logoribbon-chip gel-logo-cyan"], [";;B~", ";;", "span", "gel-logoribbon-chip gel-logo-blue"], [";;PR~", ";;", "span", "gel-logoribbon-chip gel-logo-purple"], [";;PK~", ";;", "span", "gel-logoribbon-chip gel-logo-pink"], [";;SL~", ";;", "span", "gel-logoribbon-chip gel-logo-slate"], [";;W~", ";;", "span", "gel-logoribbon-chip gel-logo-white"], [";;FG~", ";;", "span", "gel-logoribbon-chip gel-logo-fog"], [";;BK~", ";;", "span", "gel-logoribbon-chip gel-logo-black"]]
    # the extra style packs (~NE~text~NE~ and friends) come from keydown-packs.js, loaded first
    try:
        if window.KeydownPacks:
            const have = new Set(TRIGGERS.map(lambda d: (d[0] + "|") + d[1]))
            @arrow
            def _cbjteo_2(t):
                if not have.has((t[0] + "|") + t[1]):
                    have.add((t[0] + "|") + t[1])
                    TRIGGERS.push(t)
            window.KeydownPacks.triggers().forEach(_cbjteo_2)
    except Exception as e:
        pass
    # longest openers first (so ** beats * and !#R# beats #R#); highlights go before all of them, each with its NEAREST ending
    # (a lone & is matched by its own rule below, so "AT&T and R&D" stays as typed)
    ORDER = TRIGGERS.slice().filter(lambda d: d[0] != "&").sort(lambda a, b: b[0].length - a[0].length)
    HL_RE = new RegExp(("#(" + HL_COLORS.map(lambda x: x[0]).sort(lambda a, b: b.length - a.length).join("|")) + ")#([^#]+?)#(\\[\\[|[#_~=\\]\\[>-])", "g")
    INK_RE = new RegExp(("#(" + HL_COLORS.map(lambda x: x[0]).sort(lambda a, b: b.length - a.length).join("|")) + ")\\(([^()]+?)\\)", "g")
    # Every Annotate style by name: #R.halo(text), #B.neon(text), #Y.marker(text)... ([name, class, label])
    AN_STYLES = [["highlight", "", "Highlight"], ["underline", " an-s-ul", "Gel Underline"], ["strike", " an-s-st", "Gel Strike"], ["box", " an-s-bx", "Gel Box"], ["brackets", " an-s-cb", "Corner Brackets"], ["select", " an-s-sl", "Gel Select"], ["ink", " an-s-ink", "Color Ink"], ["marker", " an-s-mk", "Marker"], ["glow", " an-s-gl", "Glow Pen"], ["lasso", " an-s-ls", "Lasso"], ["halo", " an-s-ha", "Halo"], ["spotlight", " an-s-gf", "Spotlight"], ["accent", " an-s-ga", "Gel Accent"], ["bubble", " an-s-gb", "Gel Bubble"], ["dusk", " an-s-dk", "Dusk"], ["prism", " an-s-pr", "Prism"], ["complement", " an-s-cm", "Complement"], ["ticket", " an-s-tk", "Ticket"], ["neon", " an-s-nn", "Neon"], ["stamp", " an-s-sm", "Stamp"], ["washi", " an-s-tp", "Washi Tape"], ["checker", " an-s-ck", "Checker"], ["halftone", " an-s-ht", "Halftone"], ["aurora", " an-s-au", "Aurora"], ["mild", " an-s-ml", "Mild"], ["wrap", " an-s-gw", "Gel Wrap"], ["belt", " an-s-bt", "Highlight Belt"], ["bucket", " an-s-bk", "Gel Bucket"], ["torpedo", " an-s-tr", "Gel Torpedo"], ["bottle", " an-s-bo", "Gel Bottle"], ["packet", " an-s-pk", "Gel Packet"], ["capsule", " an-s-cs", "Gel Capsule"], ["frost", " an-s-fr", "Frost"], ["pixel", " an-s-px", "Pixel"], ["flag", " an-s-fl", "Gel Flag"], ["gem", " an-s-gm", "Gel Gem"], ["bracket", " an-s-br", "Gel Bracket"], ["guillemets", " an-s-gu", "Gel Guillemets"], ["dbracket", " an-s-db", "Gel Double Brackets"], ["half", " an-s-hf", "Half"], ["sweep", " an-s-sw", "Sweep"], ["pop", " an-s-po", "Pop"], ["tick", " an-s-tc", "Tick"], ["hatch", " an-s-hc", "Hatch"], ["grid", " an-s-gr", "Grid"], ["dashbox", " an-s-dx", "Dashbox"], ["stitch", " an-s-sh", "Stitch"], ["squiggle", " an-s-sq", "Squiggle"], ["double", " an-s-dl", "Double Underline"], ["spot", " an-s-sp", "Spot"], ["leaf", " an-s-lf", "Leaf"], ["underbar", " an-s-ub", "Underbar"], ["overbar", " an-s-ob", "Overbar"], ["zigzag", " an-s-zz", "Zigzag"], ["dotted", " an-s-dt", "Dotted"], ["sunken", " an-s-sk", "Sunken"], ["glass", " an-s-gs", "Glass"], ["pinstripe", " an-s-pn", "Pinstripe"], ["band", " an-s-bn", "Band"], ["misprint", " an-s-mp", "Misprint"], ["ring", " an-s-rg", "Ring"], ["dashline", " an-s-dn", "Dashline"], ["weave", " an-s-wv", "Weave"], ["todo", " an-s-td", "To do"], ["question", " an-s-qn", "Question"], ["idea", " an-s-id", "Idea"], ["warning", " an-s-wn", "Warning"], ["source", " an-s-sn", "Source needed"], ["done", " an-s-dd", "Done"], ["important", " an-s-ip", "Important"], ["note", " an-s-nt", "Note"], ["grain", " an-s-gn", "Grain"], ["linen", " an-s-ln", "Linen"], ["crosshatch", " an-s-xh", "Crosshatch"], ["fade", " an-s-fd", "Fade"], ["speckle", " an-s-sx", "Speckle"], ["corrugated", " an-s-cg", "Corrugated"], ["terrazzo", " an-s-tz", "Terrazzo"], ["pastel", " an-s-pt", "Pastel"], ["electric", " an-s-el", "Electric"], ["hipen", " an-s-hp", "Hi-pen"], ["vintage", " an-s-vt", "Vintage"], ["midnight", " an-s-mn", "Midnight"], ["circle", " an-s-ci", "Circle"], ["scribble", " an-s-sb", "Scribble"], ["doubleunder", " an-s-du", "Double under"], ["bracketspan", " an-s-bs", "Bracket span"], ["pill", " an-s-pl", "Pill"], ["slant", " an-s-sv", "Slant"], ["chisel", " an-s-ch", "Chisel"], ["fatmarker", " an-s-fm", "Fat marker"], ["drybrush", " an-s-dr", "Dry brush"], ["crayon", " an-s-cr", "Crayon"], ["watercolor", " an-s-wc", "Watercolor"], ["pencil", " an-s-pc", "Pencil"], ["chalk", " an-s-cl", "Chalk"], ["felt", " an-s-ft", "Felt tip"], ["lacquer", " an-s-lq", "Lacquer"], ["papercut", " an-s-pp", "Papercut"]]
    AN_BY = Object.fromEntries(AN_STYLES.map(lambda x: [x[0], x[1]]))
    js(r"""AN_STYLES.slice(7).forEach(([name, cls]) => HL_COLORS.forEach(([k, c]) => HIGHLIGHTS.push(['#' + k + '.' + name + '(', ')', 'mark', 'an-hl an-hl-' + c + cls])));""")
    AN_RE = new RegExp(("#(" + HL_COLORS.map(lambda x: x[0]).sort(lambda a, b: b.length - a.length).join("|")) + ")\\.([a-z]+)\\(([^()]+?)\\)", "g")
    # Unique Styles Gallery as Keydown: @family-N@text@ (N is the colorway, 1 to 5; @family@text@ is colorway 1)!
    US_FAMS = new Set("neontube lava holo retrosun vapor sprinkles jelly puffy comic graffiti circuit blueprint led crt pixel aurora galaxy gem foil marble wood washi postit dymo enamel neumorph glassblob ring element origami bubblewrap denim leather chrome window receipt brick scales plaid gingham chevron cyber camo barber sunburst topo glitch hud hazard typewriter crayon brickneon marquee polaroid film brush watercolor stained tiedye popart riso scroll wax banner notebook capsule battery loading cloud glowtext patch softinset clay layers longshadow engraved webtwo retrodesk coderain bokeh ombre mesh swoosh circled spoiler gradtext shimmer extruded diecut letterpress faaqua fabubble faglass fameadow fawater faleaf faflare faswoosh facrystal faunderwater faorb fafrost fadew faeco fasunrise fapinstripe faclouds fataskbar faaquarium faribbon faluna fataskband fagadget fachannel famediawave fablade fapocket fablackglass fatoolbar faprogress fasearch fagltab faballoon fagrass fahorizon farainbow fasunbeam fapetals fawavecrest faripples farainglass faicecube fasnowglobe fashafts faglobe faveins fabamboo faskytext faliquidchrome faliquid faprism fasmoked faneonedge fahologlass fagelring fajellybean facandygloss famarble fawaterdrop fareflect faorbs fabrightribbon faswirl fabanner fabadge fatoggle faicontile fadunes fasunsetsea fatropical fawaterfall facluster fawaveline faecoleaf farecycle fasolar faenergy fapebble fashard faripplering falightleak faicetext fawatertext faglosstext fachrometext faleaftext faskypill famusicnote faflowcard faslider fbcapsule fbwand fbtitlebar fbvalley fbcaustic fbpetal fbstreak fbtwinswoosh fbfacet fbsoda fbpearl fbstacked fbdewbeads fbstatus fbsundisc fbbrushed fbcloudbank fbdockitem fbtank fbsash fbtaskpane fbtray fbgauge fbmenububble fbvisualizer fbhubtile fbclickwheel fbpiano fbribbongroup fbmarquee fbaddress fbdocktab fbtooltip fbflowers fbisland fbrainstreak fbskybeams fbdaisy fbsurf fbpuddle fbmisted fbfrostcorner fbsnowcap fbdappled fbplanet fbfern fbmat fbcloudtext fbchromerim fbleveltube fbprismedge fbgrille fbneonring fbiridescent fbtwinring fbgummy fbpeppermint fbsuperball fbwaterbead fbmirrorpill fbbokeh fbsilk fbflourish fbweb2 fbstarburst fbradio fbrunapp fbpastellayers fbmoonpath fbpalmshade fbrainshower fbfizztrail fbsignalwave fbdropbadge fbcycle fbbattery fbsignalbars fbfroststone fbbevel fbbreathe fbbloom fbfroststroke fbbubbletext fbstickertext fbglasstext fbmeadowtext fbskywindow fbpeel fbsideflow fbcheckbox fckeycap fctwinbubble fcthumb fchillsil fcbelow fcwillow fcsparkle fcvistaglow fccolumn fccurtain fcjewel fcfrostheader fcdewcorner fcecocap fcdawnbands fcgraph fccotton fcstartbar fcfishbowl fccornerribbon fclunawindow fcquicklaunch fcweather fcconsolecard fclightbars fcarrow fcminiscreen fcblackpearl fcsplit fcblocks fclens fcfoldertab fcchat fclawn fcsail fcrainbowrim fcsunburst fcblossomrow fcoceanbands fclilypad fcdrips fcicicle fcsnowflake fcpines fcmoon fcleaffan fcgrove fchorizontext fcsilver fcwavefill fcprismfan fcvisor fcunderglow fcfoil fcbrackets fcjellycube fcwrapper fcgumball fcsplash fcshelf fcspheres fctwist fcrings fcpricetag fcaward fcstepper fcnotify fcwindripple fcretrosun fcvines fccurrent fcfoam fcarc fcsprout fcloop fcplug fcbarchart fcstonestack fcbrick fccorona fcstreak fcglaciertext fcrippletext fccandytext fcmetaltext fcspringtext fccontrail fcpatch fcheadercard fcrange plripple plcaustic plsurface plscallop plsplash plbubbles pldeep plshimmer plclear plrays pldrop plshore plwake plmist plsunref pltiles plmosaic pllane plrope plbuoy pldepth plnodive plcoping plgutter pldrain plladder plboard plblock pllight plskimmer pldeck plterrazzo plwaterline plnighttile plpenny plring plbeachball plnoodle pltube plkick plgoggles plcap plfloatie plraft plwhistle plrescue pltower plflags plumbrella plcabana pltowel plweave plflipflop plsunscreen plshades plicepop plsoda plslush plcitrus plcocktail plmotel plneon plpalms platomic plpostcard plsunset plmorning plheat plchlorine plscore plpace plcaution plslide plcannon plpass plband plsticker plpatch plpin plvarsity plstencil plinflate plgel plfade plsplashtext plripplet plpolaroid pltape plradio plwaveedge pwcrest pwrefract pwshallows pwringlet pwdroptrail pwfoam pwwhirl pwjets pwburst pwglass pwwetglass pwshine pwundertow pwmistglow pwtidegrad pwbigtile pwsubway pwhexpenny pwbullnose pwlanenum pwdraincover pwsteps pwhandrail pwchevron pwdashrope pwplanks pwconcrete pwgate pwlattice pwgauge pwpleats pwthermo pwcover pwinfinity pwarc pwdivering pwdivestick pwsquirt pwballoon pwsnorkel pwflippers pwdonut pwmattress pwducky pwbuckethat pwvisor pwtowelroll pwbagweave pwcooler pwstraw pwsmoothie pwfreezepop pwsnowcone pwtwistrim pwsunhat pwsandal pwroundshades pwdrip pwwatch pwmegaphone pwneontube pwarrowsign pwmarquee pwsnackbar pwpolka pwstripesuit pwgingham pwhalfsun pwriso pwbadge pwribbon pwpennant pwstamp pwmedal pwtrophy pwlcd pwlapcount pwpixelwave pwglitch pwholo pwjelly pwmarble pwbubble pwlongshadow pwoutline pwdotted pwwavyline pwhighlight pwduo pwsunsetmono ptglitter ptdapple ptcrown ptcolumn pttarget ptwaveunder ptombre ptrain ptnightglow ptsunbeam pthorizon pticecube ptsteam ptfizz ptwavegloss ptkidney ptlapfloats ptdivewell ptspajets ptchecker ptorangegrout ptmosaicstrip ptdepthtile ptstones ptswag ptdeckdiag ptpickets ptwaterfall ptguardseat ptbeacon ptpipes ptporthole ptshower ptrules ptstripering ptwings ptvolley ptpolocap ptpaddles pttorpedo pthoop ptlounge ptbucket ptmask ptstrap ptvtowel ptaviator ptsqueeze ptorangeade ptlolly ptfloat ptshaved ptjuicebox ptbitten ptlanyard ptziplock ptbagtag ptcap ptrescueboard ptnoodles ptfirstaid ptscript ptinvite ptneonwave ptboomerang ptgoogie ptboomprint pttileletters ptsleeve ptjersey ptsplitflap ptadmit ptbooth ptslide ptwavestamp ptcalendar ptmixtape ptspeakers ptsurf ptgumbubble ptpopdots ptcomicburst ptextrude ptoutlineduo ptvgrad ptchrome ptfrosted ptcapsule pttoggle ptsunring pfcaustics pfwhitecap pfeddy pfrippleedge pftidepool pfseafoam pfmisting pfwakewash pfsurfline pfdewdrop pfglassy pfmoonbeam pfcurrentarrow pfbubbletrail pfdepthfade pfsparkleswim pfmosaicfade pfzigtile pfhexpave pfbrickborder pfcolumns pfarchway pfbalcony pfcabanastripe pfpergola pfstairrail pfdrain pfskimmer pflightbulb pfwallart pfterrazzo pfgateway pffountain pfflippers pfsnorkelset pfswimcap pfgoggles pfkickboard pfpullbuoy pfwhistle pfrescuetube pfpoolnet pfhose pfchlorine pftestkit pfthermo pftimer pflemonade pfpunch pfpopsicle pficecream pfwatermelon pfcoconut pfsmoothie pfchips pfseasonpass pfwristtag pflessoncard pflockerkey pfcheckin pfnametag pfmembercard pfstamp pfretrosun pfpostcard pfdinerstripe pfatomic pfpalmprint pfsunsetband pfmotelsign pfpennant pfbadge pfpatch pflongshadow pfstacktext pfgloweredge pfsplashtext pfwettext pfdashoutline pfinline pfglasstext pfcutpaper pfdoublewave pfpillswitch pfcornerdot pfpoolcard pfticker pfdivewave pfsplitgrad pfhalo fewindowrim fedialog fewizard fedesktopicon fetray fejump fetile fegadgetframe fethumbnail fealttab feribbontab fequickbar feprogressring fenotice fehelp fetoolkit fecontext feexplorer fesearchglass felock fespringrain fesummerglare feautumnleaf fewinterfrost fesnowdrift fethunder fefog fesunshower fehailglass fedewdawn feharvest feaurora fetwilight fesandstorm fetide fecherry felemon felime fegrape fekiwi fepeach feberry fejellybean fesprinkle fecaramel fesoda fegummy fecandycane fetaffy femarsh fecircuit fechip fedrive feusb fesd feled feantenna fewifi fefiber fecable fekeys fetouch feplay feeq fescanner feframeglass feticketaero felabelgel fecorners fenotch fecapsulebar fedoublebar fearcade fesheen fehalfmoon feaquatext fechromeink feglowink fegelink fewetink fefoilink feneoninkaero fedripink fefrostink feshineink fesplitink feoutlineink feblurink fehaloink feglassink pvlane pvdive pvsurge pvbrine pvriptide pvspray pvflow pvglint pvtrickle pvpuddle pvdew pvwaterline pvbubbly pvkelp pvtidal pvvortex pvtilemix pvharlequin pvstripetile pvcheckerlane pvbalustrade pvawning pvshutters pvlattice pvbeam pvstep pvgutter pvplank pvgravel pvmarble pvgrout pvarchrow pvpillar pvmaskstrap pvfinset pvfloatvest pvtubeinfl pvboardrail pvbuoyline pvanchor pvoar pvsup pvsail pvlifering pvflagbuoy pvdrybag pvcoolbox pvlollyswirl pvshavedcone pvmango pvlimeade pvcherrysoda pvpineslice pvwaffle pvsundae pvwristband pvtokens pvvoucher pvlogbook pvbadgepin pvclipboard pvlabeltape pvsignpost pvsunsetgrid pvpalmstripe pvdeco pvpoolparty pvbeachtowel pvsurfboard pvtikipattern pvpostage pvmatchbook pvbingo pvfloattext pvripplefill pvduotone pvlineart pvshadowstep pvbeadtext pvstamptext pvcutout pvhaloedge pvsplashbar pvdashrule pvtwocap pvtagline pvflagtext pvribbonrule pvbracketpool pvdotlead pxvolleyballnetmesh pxwaterpologoal pxrelaybaton pxdivingplatformedge pxsurfwaxbar pxpaddleboardrail pxkayakhullstripe pxcanoepaddleblade pxjetskihandle pxsailbatten pxsnorkeltubebend pxboogieboarddeck pxwakeboardbinding pxoarlockring pxlifejacketbuckle pxrashguardseam pxwetsuitzipper pxdivefinrubber pxtowropehandle pxwaterskitip pxtagbeltflag pxpaddleballface pxpoolfrisbeerim pxdartboardrings pxringtosspost pxsinkinggemtoy pxwaterpistolnozzle pxpoolbasketballnet pxkickballseams pxsandbaganchor pxbuoyancybelt pxfoambarbell pxaquajoggerbelt pxstepplatform pxwaterbikepedal pxpaceboardmarker pxaquaaerobicspole pxteamcapnumber pxscorenetcorner pxspikesplash pxdiveentryrip pxlapwakefan pxwaveballbounce pxtagtidering pxracelaneshimmer pxpoolpartybubbles pxkickturnfoam pxunderwatercheer pxgoalsplashcrest pxmatchpointglint pxscoreflipcard pxmatchclockbezel pxteamrosterstrip pxgamedaypass pxcaptainarmband pxrefereewhistletag pxwinnerbannerfold pxscoreboarddigits pxroundrobinchart pxpoolgametab pxmedalcountpill pxsportstenciltext pxteamslidetext pxgoallinetext pxscorechalktext pxbounceechotext pxrallyoutlinetext pxcourtmarkpill pxtimeouttoggle pxlevelupbadge pxmatchnotetag pxlaneracestrip pxdeckgamechalk pxsplashdodgeball pxtreasuredivechest pxpoolobstaclearch pxswimthroughhoop pxtugropeknot pxsprintstartmark pxpoolconestack pxdunktankseat pxraftracenumber pxpennantrelay pxsplashzonerope pxfairplayseal pxunderwaterhockeypu pxkidsrelaybib pxnetpostcap pxwavemachinepanel pxbeachcourtline pyterracottapot pyplanterbox pyhangingbasket pyfernfrondedge pysucculentrosette pyseedpacket pyplantmarkerstake pytrowelblade pywateringcanspout pygardenhosecoil pywheelbarrowtray pycompostbinslats pyflowerbededge pywindowbox pybirdbathripple pyraingaugetube pywindchimebars pysunstakelight pydewdropleaf pysteppingstonepath pygravelborder pyhedgetrim pytrellisdiamonds pypergolashade pymosaictabletop pypatioumbrellapole pycafechairback pyironscrollrail pybrickedging pyfountaintier pyrainchaincups pygardengatebars pypicketrow pydeckboardrun pylawnstripe pypoolfencepost pylatticescreen pyarborarch pygardenbenchslats pypaversbasketweave pytiledbacksplash pyoutdoorshowerpipe pypoolhouseroof pygardenlanterncage pystringlightbulbs pyhammockstand pydripline pysprinklerrow pyrainshowerstreaks pypuddlereflection pymorningmist pypondlilyring pywaterfallwallii pygardenpondedge pysundapplegrass pybreezesway pyeveningglowfade pygardenwelcomesign pyplantlabeltab pygardenjournalline pybrasshosetap pypotstandtag pybloomschedule pypationumberplate pyterracetab pyseedlingslidetext pyclayglazetext pygardenscript pystakeunderline pyleafshadowtext pychalkgardenboard pydewdroppill pyterracetoggle pyplantedstripecap pybirdhouseroof pyherbspiral pyraisedbedcorner pygardensundial pygazingball pypottingbenchtop pytwinespool pyprunerhandle pymulchchips pyvinetendril pymossstone pyfencerailcap pyclaysaucer pydownspoutrun pypondfountainspray pyhoneypotlid pzhotdogbun pzsoftpretzeltwist pznachochip pzfrybasketcone pzcorncobrows pzburgerstack pzpizzaslicewedge pzcorndogstick pzpopcornboxstripes pztacoshellfold pzgrilledskewer pzsandwichwedge pzchipbagcrimp pzwafflefrygrid pzeggrollcut pzbreadbasketcloth pzsnowconepaper pzmilkshakeglass pzsodafloatfoam pzsundaeboat pzpopsiclebite pzicecreamscoopdrip pzfrozenyogurtswirl pzicepopduo pzslushmachinewindow pzfrostedcuprim pzshavedicemound pzcandyappleglaze pzcottoncandycloud pzfunnelcakeswirl pzchurroridges pzwaffleconelattice pzlemonwheel pzorangeslicefan pzcherrystempair pzbendystrawbend pzcupliddome pzcocktailpickflag pzsodafountainnozzle pzfizzytonic pzsparklingsodapop pzlayeredpunch pzbluecuracaorim pzicedteaglass pzjuiceboxstraw pzsmoothiecupstripe pzwaterpitcherhandle pzcoconutwaterstraw pzicecubetray pzmenuboardchalk pzpricetagtie pzorderticketperf pzservingtrayrim pznapkindispenser pzcounterstoolseat pzorderwindowawning pzspecialboardbanner pzreceipttape pzloyaltypunchcard pzdailyspecialtab pzcombomealbadge pzcashdrawerslot pztipjarlid pzsundaescript pzsodapoptext pzfrostingtext pzsyrupdriptext pzorderuppill pzmenuitemrow pzkitchentimerdial pzallergydotbadge pzsnackcountdigits pzchefhatband pzpantrylabel pzdessertforktine pztraynumbertent pzfreshsqueezedseal pzcoldtab pzhottab pzberryskewer pzwatermelonrind pzpineapplecrown pzbananasplitdish pzlollipopspiral pzgummyring pzpoprockspack pzsprinkledust pzchocolatedipedge pzwhippedcreampeak pzpuddingcupfoil pqadmitticketperf pqrafflestub pqcoatchecktag pqlanyardbadge pqlostandfoundtag pqsigninsheet pqpunchcardholes pqstampcardgrid pqgiftcardstripe pqdaypassstrap pqfamilypassfold pqguestpasscorner pqseasonpassseal pqlockercombodial pqvaultkeytag pqziptietag pqluggagestraptag pqbookmarkribbon pqstickyflag pqindextab pqfoldertabedge pqlabelmakerstrip pqbarcodestrip pqcornermarkframe pqledgerline pqinvoiceheader pqtimesheetrow pqshiftcardslot pqrosterclip pqcalendarpagetop pqpartyinvitefold pqthankyounote pqenvelopeflap pqpostageperfedge pqhandstampsmudge pqcertificateborder pqawardrosettetail pqreportcardgrid pqswimtestcard pqlevelbadgepatch pqlessonschedulechar pqpoolrulescard pqclassrollcheck pqparentpickupsign pqwaiverline pqtearawaywristband pqwaterparkband pqeventbandwave pqvipbandfoil pqkidsbanddots pqdivestickerround pqsplashstickerburst pqhellonamelabel pqteachergoldstar pqhonorrollribbon pqminipennanttag pqeventwavebanner pqraffledrumnumber pqprizeticketstrip pqpassportpagemark pqclubcardcorner pqticketnumbertext pqstampedsealtext pqhandwrittenfill pqtypedformtext pqblackoutstrip pqhighlightpasstext pqdatestamprow pqpassslidetext pqlabelshadowtext pqclipframetext pqpinnotetext pqmemotab pqcheckedpill pquncheckedpill pqpriorityflagtext pqarchivefoldertab pqringbinderedge pqspiralnotebookedge pqgraphpapercell pqblueprintsheettick pqtornpageedge pqstickersheetrow pqwashitapedots pqwashitapestripe pqpapercliploop pqrubberbandloop pqstapleline pqholepunchstrip pqdesknameplate pjseigaihawavesprint pjginghamtowel pjhoundstoothdeck pjtropicalleafprint pjsunsetstripes pjshellprintfan pjfishscaleprint pjlatticediamondprin pjargylebeach pjterrazzochips pjmoirewaves pjopartrings pjmemphissquiggle pjconfettiburst pjpinstripecabana pjbuntingtriangles pjatomicstarburstpop pjboomerangwave pjbeachsidechecker pjpoolhalldiamonds pjrainbowarcprint pjretrosunrise pjwavepennantprint pjtickerstripe pjsailboatrow pjpostcardstamprow pjtoggleswitchon pjtoggleswitchoff pjslidertrack pjstepperdots pjsegmentedleft pjsegmentedright pjtooltipbubble pjnotificationtoast pjsearchfieldrim pjinputfocusglow pjcheckboxtile pjradiofloat pjtabpillactive pjtabpillidle pjbreadcrumbchevron pjpaginationdot pjcountbadge pjavatarring pjprogressringchip pjskeletonloader pjratingstars pjribbonbannerfold pjaccordionheader pjmenuitemhover pjdropdownchip pjdatechip pjtaginputpill pjcommandkeycap pjloadingbar pjdialogtitlebar pjstatusdotonline pjstatusdotbusy pjretromarqueetext pjsunsetgradienttext pjwavefilltext pjblockprintshadow pjoffsetprinttext pjinktraptext pjhairlinecaps pjpostercapstext pjneonprinttext pjlinocuttext pjgoogieboomerangbar pjmotelarrowsign pjdinercounterchrome pjjukeboxglowstripe pjsurfrockheader pjtikitotemband pjpolkadotsuit pjsunglasseslensrow pjparlourstripeawnin pjrollerrinkcarpet pjdriveinscreenframe pjbowlingpanelchevro pjhotrodflameedge pjscooterracingstrip pjseasidecarouselpol pjferriswheelspokes pjcottonstripecloud pjlidodeckrail pjcarnivalticketroll pjpoolhallsigntube pjpastelpapercut pjlinenweaveprint qacannonballcrown qatidalstripes qaskippingstone qaraindroprows qasprinklerfan qalapwake qafogbank qapondrings qawaterlinescallop qapuddleedge qadockreflection qaaquaprism qaladderrungs qadivingboardgrip qalanehook qaskimmerbasket qapoolwallclock qaconcretesteppingst qapoolumbrellastand qaslattedfence qapoolfloordots qadraincross qatileborderstrip qahottubcover qapoolgatelatch qalifeguardchairleg qapoolnoodleends qabeachballwedges qapoolloungerback qatubevalve qawatergunbarrel qasandpailhandle qashovelblade qakitetailbows qapoolraftseams qagogglestrapclip qabathtoyboat qadivebrick qawaterbombknot qaflipflopthong qaswimtrunkswaistban qarashvestpanels qawidebrimhat qasunblockbottle qatanlineband qazincnosestripe qaseashellridges qaanchortattoopatch qasandcastlecrenels qapalmfrondfan qacoconutshellhalves qaicedteacubes qalimewheel qapretzelsalt qacorndogskewer qanachocheesedrizzle qapizzasliceedge qafrankbunsplit qaicepopstick qasundaecherry qaslushielayers qahoneydipper qawaterbottlecap qaswimtestsign qabewaretriangle qahoursboard qaarrowpost qashowerheadplate qanumberdisc qawaxsealstamp qafoldedcornertag qaluggagestrap qaropeframe qaseigaihawaves qalifebuoybands qasunburstpanel qafishscaletiles qatropicalleafrows qacrosshatchtowel qadotmatrixsun qaargylefloat qaaquabead qafrostedlens qawaterlevelgauge qadigitaldepthsign qapagerdisplay qawetglasspane qadashunderglow qadoubleunderlinewav qacornerbrackets qbcafelightstrand qbpaperlanternribs qbglowsticksnap qbdiscoballfacets qbspotlightbeam qbneontubearc qbledstripsegments qbsparklerrays qbfireworkburst qbfloatingcandle qblaserfan qblavadotgrid qbballoonarchbubbles qbconfettipop qbstreamercurl qbpartyhorncone qbpinatafringe qbcupcakelinerpleats qbbirthdaycandlestri qbgiftribboncross qbpennantbunting qbcakelayers qbnapkintrianglefold qbphotopropmustache qbvinylgrooves qbequalizerbars qbspeakerconerings qbcassettewindow qbheadphoneband qbmicwindscreen qbpianokeyrow qbtapereelspokes qbpineapplerindscale qbmangoslicehatch qbcottoncandyfluff qbgummybearring qbjellybeanspeckle qbmarshmallowpillow qbcandiedpeeltwist qbbobapearls qbswirlpopcandy qbwafflebowlgrid qbwristbandloop qbticketstubperforat qbrafflerolledge qbboardingpassstrip qblanyardclip qbstickersheetpeel qbembossedlabeltape qbindexcardruling qbmaskingtapestrip qbstickynotecurl qbreceiptzigzag qbpostmarkcircles qbrescuebinocularlen qbraftvalvecap qbdrybagrolltop qbseascootergrip qbkelpribbon qbchannelmarkerbuoy qbfishingbobber qbnetfloatbeads qbanchorchainlinks qbhullwaterline qbshipwheelspokes qbmemphissquiggles qbatomicorbitrings qbcheckerflag qbzigzagchevronroll qbbauhausshapes qbstarburstbadge qbpolkaringdots qbsunrayposter qbplaidblanket qbquiltsquares qbdoilylace qbrickracktrim qbneonscriptunderlin qbblockshadowstack qbstencilcut qbwobbleoutline qbmarkerscribbleunde qbstickerhalotext qbchalkboardtext qbembossedlettering qbombresplitletters qbtickerhighlightbar qbunderconstructiont qbcloudbubble qbconfetticannonstre qcwrenchjaw qctapemeasureticks qchexbolthead qcscrewslot qcpaintchipstrip qcsawtoothedge qcpegboardholes qctoolboxlatch qclevelbubble qcclampjaw qcrivetplate qcworkbenchgrain qctentpeak qcsleepingbagquilt qccampfirelogs qccompassrose qctrailmarkerblaze qclanternmesh qccanteenstrap qcropecoil qcbinocularcord qcpinetreerow qcmarshmallowskewer qccampmugenamel qcfishbonespine qcsunriseoverhills qcwhittlestick qcboardwalkplanks qcobservationwheelsp qcskeeballrings qcarcadetoken qcclawmachineglass qcpinballbumper qcredemptionticketst qccarouselstripe qccottoncandycone qcrollercoastertrack qcbumpercarrail qcdunktanktarget qcsouvenirpennypress qcpipingedge qcribbontails qcscallopvalance qcfringetassels qcbindingtapeedge qcbuttonrow qczipteeth qcgrommetedge qcbasketweaveband qcherringbonestrip qcstitchedpatch qcwovenlabeledge qcriverbendlines qclakeglasssheen qccreekstonepath qcreedbed qcdragonflywing qclilypadnotch qctidechartwave qcpebblebeachdots qcwaterfallstreaks qcmoonlitwater qcdewonglass qcsaltsprayfleck qcthermosband qccoolerlidridge qciceblockchill qclemonwedge qcjuicepouchstraw qcpicniccheckcloth qcbasketlidhandle qccoffeesteam qcfieldguidetab qcmapfoldcrease qcmeritbadgeedge qcluggagetaghole qcpassportstampring qcseedpacketfold qctrailsigncarve qcreflectiontext qcneonoutlinesign qcpennantbannertext qcstrikeinkpen qcboldunderlinebar qcrubberstampslant qcgradientruletext qcledgerlinepaper qcfishingnetmesh qcweathervanearrow qcbarndoorbrace qllagoonripples qlrollingswell qlfoamlace qlunderwatersunrays qlpoolfloorglow qlglasssurface qlwavecomb qlrisingbeads qlchlorinecloud qlaquamarinefade qltidalladder qlsplashring qllappingfringe qldewbeads qllightlattice qlraintaps qlripplestack qlglimmerrow qlmoondip qlsunglare qlsparklewake qlseafoamcap qlwhitewaterstreaks qlshallowshimmer qldeepbluecore qlbluehourline qlsunsetripple qldropletpair qlpuddlegleam qlsurfcurl qlcrestingwave qlreeflight qltidechartlines qlwaterlevelmark qlslowcurrent qljetstream qlmirrorpool qlcoolmistband qlseaglass qlmaelstrommini qlrippleletters qldrippingletters qlfrostedink qlaquaoutline qltidemarktext qlwaterslidetext qlsparkletext qlwetedgepill qlherringbonefloor qlbasketweavetile qlharlequindiamonds qloctagondottile qlchevronmosaic qlpebblemosaic qlquatrefoiltile qlwidegroutgrid qltrianglemosaic qlgreekkeyband qlplustilegrid qlrunningbondbrick qlcobblestones qlrippletile qlpinwheeltile qlcornercuttiles qlstripetileedge qlwavetileband qlarchtilerow qldotgridtile qlstarbursttile qldoubletileborder qllanefloorline qldepthnumbertile qlantislipdots qlminicheckfill qldiamondlatticetile qlnestedsquares qlpatchworksquares qlgraphpaperpool qlwavebrickrow qlportholerow qlstainedpoolglass qlropetwist qlchainlinkfence qlpoolmatgrip qlwaffletowel qlreedweave qlglassbrick qlterracesteps qlmosaictext qlgroutlinetext qlstencilcuttext qltileshadowtext qlsquarelabeltile qldivingboardspring qlblocknumberplate qlfloatdiscrope qlturnmarkerbunting qlvacuumhose qlpumpdial qlheaterfins qlreturnjetnozzle qlladderhandrailarch qldeckdrainslots qlexpansionjoint qlcoverreel qlsunshelfsteps qltanningledge qlretainingwallblock qlplantertrough qlcabanacurtain qlsailshade qlumbrellapanels qlcedardeckgrain qlboardwalknails qlrailingposts qlstonewallcourses qlhingebar qlpadlockplate qllampcage qlstringlightbulb qllanternframe qltikitorch qlfirepitring qlspajetsrow qlspastephandle qlsaunabenchslats qlsteamvent qlrinseshowerstalk qlfootrinsebasin qlwaterspigot qlhosereelcoil qltelescopicpole qlchemicaldrumstripe qlnetframe qlbrushbristles qlstampedplatetext qlflamingofloatneck qlunicornhornfloat qlpizzaslicefloat qldonutsprinklefloat qlpineapplefloat qlavocadohalffloat qlsharkfinfloat qldolphinwavetoy qlwhalespout qlstarfishtoy qlcrabclawpincer qlturtleshellfloat qltoysailboat qlpaddlewheelboat qlsubmarineporthole qlrafthandleloop qlslidechutecurve qlsprayringpad qlwigglesprinkler qlflyingdisc qlboomerangtoy qljumpropegrip qlhulahoopstripes qlhoopnet qlringtosspegs qldivegem qlbubblewand qlbubbleblowerfoam qlsidewalkchalk qltoybuckethandle qlvolleyballseams qlpaddleballracket qlnoodleslicering qlinnertubering qltireswing qlfloatingduckrow qltoyblockstuds qlwatertablebasin qlpartyhatcone qlconfettipopper qlballoonletters qlfoamletters qltoyblockletters qlgumballspiral qlnoseclip qlearplugpair qlswimparachute qldragsuitmesh qltechsuitseams qlracingbriefstripe qlcentersnorkeltube qlmeshswimbag qltowelhook qlcombinationdial qlsportsdrinksqueeze qlpaceclockface qlpaceclockticks qlwhistlecord qlstarterhorn qllanerulerticks qlledgewedge qltouchpadplate qlmeetboarddigits qlheatsheetrows qlpodiumsteps qlrelaybatongrip qlbuoyband qlresistanceband qltempobeeper qlheartratestrap qltrackerscreen qlfitnessring qlyogamatroll qlaquajogbelt qlaquadumbbell qlpooltreadmillbelt qlnoodlebend qlzipsealstrip qlsurfleashcoil qlskimboardedge qlbodyboardgrip qlwetsuitpanels qldiveweightbelt qldepthgaugedial qlracebib qlracingnumerals qlscoreboardtext qlsunscreensqueeze qllipbalmstick qlbeachtowelstripes qltowelfringe qlbeachblanketplaid qlsandduneripples qlseashellspiral qlscallopshellfan qlconchhorn qlstarfishdots qlsandpailstripe qlbeachumbrellapole qlsunvisorbrim qlstrawhatweave qlhatbandribbon qlsunglassesframe qllensgradientshades qlflipflopstrap qlsandalbuckle qlcoolerlatch qlpicnicbasketweave qlcheckernapkin qlbeachchairslings qlhammockcurve qlpalmfrondstrip qlcoconuthusk qlsunrayburst qltanlinefade qlheatshimmer qllighthousebeam qlpierposts qldriftwoodplank qlmessageinbottle qltreasuremapedge qlcompassrosedot qlanchorropeknot qllifeguardflagpair qlsaltspray qlbeachhutroof qlsunsetpostcardbeac qlsunbathetext qlsandwriting qlsaltwaterlabel qlbeachdayticket qlmocktailumbrella qltropicalpunchlayer qlbluelagoonglass qlsunrisestripes qlfoamtoppedcup qlcoconutwatercarton qlsparklingbubbles qlseltzercan qlcanpulltab qltoniclabel qlicedcoffeefoam qltapiocapearls qlbubbleteadome qlmilkshakewhip qlpairedstraws qllemonwedgerim qlsaltrim qlsugarrimsparkle qlcubetraygrid qlicebucketrim qlthermosflask qlwaterjugspout qlcoolerbubble qlpitcherhandle qlmasonjarlid qlstrawwrappertwist qlcocktailshaker qlpapercupsleeve qlbentstraw qlcitrussqueezer qlfruitskewer qlicepopdrip qlfrozenslushcup qlsmoothiebowltoppin qljuicebarmenu qltaphandle qlcoasterround qlcrownbottlecap qlfizzletters qlstrawletters qlicecubetext qlsoftserveswirl qlwaffleconegrid qlsprinkledonut qlcupcakeliner qlcookiechips qlmacaronlayers qlcandyflosspuff qlcornkernelrows qlpopcornbucket qlfrycarton qlburgerlayers qlmustardzigzag qltacofold qltortillachip qlsandwichcut qlpizzaboxlid qlpicklechips qlorangeslicering qlpineappleround qlberrycluster qlcherrypair qlgrapebunch qlmangoslice qlkiwislice qlfruitsaladcup qlyogurtparfait qlgranolabar qlhoneycombcells qllollywhorl qlgumdroprow qljellybeanpair qlchocolatesquares qlcandywrappertwist qlcandystripepole qlicecreamsandwich qlfrozenyogurtcup qlsnacktraydivider qllunchboxlatch qlbentocompartments qlcheesewedgeholes qlcrackerdots qlgummyletters qlsprinkletext qlfrostingdriptext qlicingpipeedge qldaypassstub qlholepunchcard qllanyardclasp qlhangtagstring qlpricestickerburst qlsalebannercorner qlgiftcardstrip qlloyaltystampsrow qlmembershipchipcard qlmagneticstripe qlparkingticket qlraffletickettear qlboardingpasscut qlmovieticketnotch qlconcertwristband qlglowwristband qlidbadgewindow qlvisitorlabel qlnamestickerhello qllibrarycardpocket qlbustransfer qltollreceipt qlluggagelabel qlkeytagring qlroomkeycard qldogtagchain qlhouserulescard qlswimlessonlevel qlprogressstickercha qlreportcardedge qlbusinesscardstack qlindexcardlines qlfoldertablabel qlstickynotecorner qlpaperclipcorner qlbinderringholes qlwaxtagtie qlbarcodelabelbar qlqrcornermarks qlserialnumbertext qlstampdatetext qladmitwristlettext qlnodivingroundel qlwalkdonotrun qlwetfloorwedge qldepthmarkerpost qlshallowendplate qldeependplate qlguardondutyflag qlbeachclosedflag qlcheckindesk qllockerroomarrow qlrestroomsquare qlshowerfirstsign qltowelsheresign qlexitdoorsign qlemergencyphonestri qlrescuecrosspanel qlaedheartbox qlcapacityplate qldoorhangerhours qltrailmarkerpost qlstreetnameblade qlbusstopflag qldirectionfingerpos qlwelcomematstripe qlchevronwayband qlparkingbaynumber qlbikerackloops qlconestripeband qlbarriertape qlhazardedge qlspeedbumphumps qlcrosswalkzebra qlroadedgedash qlbuntingstring qltwintriangleflags qlwindsockstripes qlhangingbannerpole qlsandwichboard qlchalkboardmenu qlfrostwindowdecal qlopenneonsign qllightboxpanel qlbillboardframe qlstreetlampglow qlstencilsignletters qlmarqueeletters qlmemphistriangles qlconfettiprint qlwavystripeprint qlscallopprint qlhoundstoothpool qlpooltartan qlpinstripesuit qlcandycheck qlhibiscusspot qlpalmshadowstripes qltikiband qlmidcenturystarburs qlatomicorbit qlspaceagedots qlmodsquares qlopringtarget qlgroovywaves qlrainbowarch qlrecordgrooves qlrecordsleeve qlcassettelabel qlvhsstripe qlinstantphotoframe qlfilmstripborder qldriveinmarquee qlneonpalm qlsynthgridhorizon qlglossyorbpill qleightbitwater qlcrossstitchborder qlrunningstitch qlmacramefringe qlknitrib qlquilteddiamonds qldenimstitch qlflannelplaid qllinenweave qlburlapsack qlpaperdoilylace qlwallpaperdots qlbandanadots qlbatikwaves qltiedyerings qldipdyeombre qlikatblurstripes qlkilimdiamonds qlmudclothmarks qlretroscripttext qlgoogieletters qlvinyldecaltext qlpennantscripttext qlgoldstarseal qlrosetteribbon qlparticipationribbo qlfirstplaceband qlmedalribbonv qllaurelsides qlshieldcrest qlrankchevrons qlmeritbadgestar qlsashdiagonal qlvarsitypatch qlembroideredoval qlirononpatch qlscallopseal qlstarburststicker qlnotarysealring qlpostmarkcircle qlairmailframe qlpostageperforation qlcustomsovalstamp qlrubberstampbox qlinkpadedge qldatestampwheel qlapprovedtilt qlcertifiedtails qlhonorrollbar qltrophycuphandles qlmedalhangerloop qlpinbackbutton qlenamelpinoutline qllapelflagpin qlnameplaque qlplaquescrews qlengravedplate qlcrestbannercurl qlmonogramcircle qlheraldicbar qlhalloffameframe qlwalkoffamestar qlchampionbeltplate qllanewinnerflag qlrecordholdertag qlperfectscorebadge qlstreakflametag qllevelupchevron qlachievementbar qlembossedsealtext qlfoilstamptext fdglassbtn fdtaskbar fdtitlebar fdaddress fdtab fdtooltip fdmenuitem fdscroll fdslider fdswitch fdcheck fdradio fdprogress fdspinner fdbadge fdsearchbox fdcombo fdtoolbar fdstatus fdsidebar fdmeadow fdrainbow fdcloudbank fddaisy fdsunrise fdreeds fdpebble fddewleaf fdseedling fdbutterfly fdladybug fdfireflies fdstarfield fdwaves fdcanyon fdtulips fdbirch fdmoss fdskyline fdrss fdcalendar fdclock fdbattery fdsignal fdvolume fddial fdtoggle fdnotepad fdcpu fddisk fdmail fdraindrop fdthermo fdcompass fdradar fdcamera fdmic fdspeaker fdremote fdpillduo fdhexgel fdoval fdtabletop fdgelstripe fdmirror fdbevel fdsoftbox fdemboss fdchrome fdpearlstrip fdruby fdcrystal fdlamp fdglasstxt fdreflect fdglowtxt fdgeltxt fdshadowtxt fdoutlinetxt fdgradtxt fdembosstxt fdneontxt fdwatertxt fdstripetxt fdbubbletxt fdfrosttxt fdmarkertxt fdcaps fdbreadcrumb fdlinkhover".split(" "))
    US_RE = regex("@([a-z0-9]+)(?:-([1-5]))?@([^@\\n]+?)@", "g")
    classKey = lambda cls: String(cls or "").trim().split(regex("\\s+", "")).filter(Boolean).sort().join(" ")
    BY_CLASS = new Map()
    @arrow
    def _cbjteo_3(d):
        if d[3] and (not BY_CLASS.has(classKey(d[3]))):
            BY_CLASS.set(classKey(d[3]), d)
    TRIGGERS.concat(HIGHLIGHTS).forEach(_cbjteo_3)
    esc = lambda s: String("" if (s == None) else s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    slug = lambda s: String(s or "").toLowerCase().trim().replace(regex("[^a-z0-9]+", "g"), "-").replace(regex("^-+|-+$", "g"), "") or "note"
    # Short notices for OpenDB's {{templates}}, so Writeout and Bitbook show what they mean, with OpenDB's own glossy icons!
    NOTICES = {"stub": ["stub", "This is a stub: it could be expanded!"], "more citations": ["question", "This needs more sources!"], "unreferenced": ["question", "This does not cite any sources yet!"], "file improvement": ["image", "This file could be improved!"], "images needed": ["photo", "This needs images!"], "image needed": ["photo", "This needs images!"], "cleanup": ["tip", "This may need cleanup!"], "copy edit": ["tip", "This may need copy editing!"], "too technical": ["tip", "This may be too technical for most readers!"], "outdated": ["exclamation", "Parts of this may be out of date!"], "disputed": ["exclamation", "The accuracy of this is disputed!"], "expand": ["stub", "This section needs more detail!"], "orphan": ["info", "No other entries link here yet!"], "in use": ["info", "This is being written right now!"], "merge": ["info", "It has been suggested that this be merged with another entry!"]}
    noticeIcon = lambda name: ((("<img src=\"" + OPENDB) + "icons/") + name) + ".png\" alt=\"\" aria-hidden=\"true\" style=\"width:1.25em;height:1.25em;vertical-align:-0.25em;margin-right:0.3em\">"
    INLINE_TAGS = {"citation needed": "citation needed", "cn": "citation needed", "fact": "citation needed", "clarify": "clarification needed", "dubious": "dubious", "vague": "vague", "when": "when?", "who": "who?", "which": "which?", "page needed": "page needed"}
    tplName = lambda raw: String(raw).split("|")[0].trim().toLowerCase().replace(regex("[\\s_-]+", "g"), " ")
    def tplHtml(raw, block):
        name = tplName(raw)
        args = String(raw).split("|").slice(1).map(lambda s: s.trim()).filter(Boolean)
        text = (("[" + INLINE_TAGS[name]) + "]") if INLINE_TAGS[name] else (NOTICES[name] and NOTICES[name][1])
        if (not text) and regex("^(main|see also|further|distinguish|about)$", "").test(name):
            text = (("↪ " + name.replace(regex("^.", ""), lambda c: c.toUpperCase())) + ": ") + args.join(", ")
        if not text:
            text = ("⚑ {{" + raw) + "}}"
        elif args.length and NOTICES[name]:
            text += (" (" + args.join(", ")) + ")"
        tag = "div" if block else "span"
        return (((((((((("<" + tag) + " class=\"kd-tpl") + (" kd-tpl-block" if block else "")) + "\" data-kd-tpl=\"") + esc(raw)) + "\" contenteditable=\"false\">") + (noticeIcon(NOTICES[name][0]) if NOTICES[name] else "")) + esc(text)) + "</") + tag) + ">"
    def mathHtml(tex, display):
        tex = String(tex).replace(regex("\\u00A0", "g"), " ")
        inner = root.kdMathHTML(tex, display) if ((typeof(root.kdMathHTML)) == "function") else (("<code class=\"kd-math-src\">" + esc((("$$" if display else "$") + tex) + ("$$" if display else "$"))) + "</code>")
        tag = "div" if display else "span"
        return ((((((((((("<" + tag) + " class=\"kd-math") + (" kd-math-display" if display else "")) + "\" contenteditable=\"false\" data-tex=\"") + esc(tex)) + "\" data-display=\"") + ("1" if display else "0")) + "\" title=\"Double-click to edit this equation!\">") + inner) + "</") + tag) + ">"
    # ---------- The toolbar's formatting, pictures and files, as Keydown ----------
    # [words]{color=#dc2626 bg=#fde047 font="Georgia" size=24px weight=600}: any of them, in any order
    STYLED_RE = regex("\\[([^[\\]\\n]+)\\]\\{((?:\\s*(?:color|bg|font|size|weight)=(?:\"[^\"\\n]*\"|[^\\s}\"]+))+\\s*)\\}", "g")
    STYLE_PROPS = {"color": "color", "bg": "background-color", "font": "font-family", "size": "font-size", "weight": "font-weight"}
    COLOR_OK = regex("^(#[0-9a-f]{3,8}|[a-z]{3,20}|rgba?\\(\\s*[\\d.]+%?\\s*,\\s*[\\d.]+%?\\s*,\\s*[\\d.]+%?\\s*(,\\s*[\\d.]+\\s*)?\\))$", "i")
    def styleCss(attrs):
        css = []
        @arrow
        def _cbjteo_4(_, k, raw, quoted):
            v = (quoted if (quoted != undefined) else raw).trim()
            ok = COLOR_OK.test(v) if ((k == "color") or (k == "bg")) else (regex("^\\d+(\\.\\d+)?(px|pt|em|rem|%)$", "").test(v) if (k == "size") else (regex("^([1-9]00|bold|normal)$", "").test(v) if (k == "weight") else regex("^[^;:<>\"{}]{1,80}$", "").test(v)))
            if ok:
                css.push((STYLE_PROPS[k] + ": ") + ((("'" + v.replace(regex("'", "g"), "")) + "'") if (k == "font") else v))
            return ""
        String(attrs).replace(regex("(color|bg|font|size|weight)=(\"([^\"\\n]*)\"|[^\\s}\"]+)", "g"), _cbjteo_4)
        return esc(css.join("; "))
    hex2 = lambda n: Math.max(0, Math.min(255, Math.round(n))).toString(16).padStart(2, "0")
    # rgb(220, 38, 38) -> #dc2626 (and rgba with its alpha), so saved colors stay short and readable
    def cssColor(v):
        m = regex("^rgba?\\(\\s*(\\d+)\\s*,\\s*(\\d+)\\s*,\\s*(\\d+)\\s*(?:,\\s*([\\d.]+)\\s*)?\\)$", "").exec(String(v).trim())
        if not m:
            return String(v).trim().replace(regex("\\s+", "g"), "")
        return ((("#" + hex2(+m[1])) + hex2(+m[2])) + hex2(+m[3])) + (hex2((+m[4]) * 255) if ((m[4] != undefined) and ((+m[4]) < 1)) else "")
    DECO_PAL = {"R": "#ef4444", "O": "#f97316", "GL": "#ea9f08", "Y": "#ead708", "L": "#84cc16", "G": "#10b981", "TU": "#30e5cd", "T": "#06b6d4", "C": "#30d3e5", "B": "#3b82f6", "PR": "#a855f7", "PK": "#ec4899", "SL": "#b4b4b4"}
    # the Annotate / Draw ink colors
    # an underline/strike's own color as the [color] that goes before its markers: a code (R) for the palette colors, else #hex, else nothing
    def decoPrefix(el):
        c = el.style and el.style.textDecorationColor
        if not c:
            return ""
        h = cssColor(c).toLowerCase()
        if not regex("^#[0-9a-f]{3,8}$", "").test(h):
            return ""
        code = Object.keys(DECO_PAL).find(lambda k: DECO_PAL[k] == h)
        return ("[" + (code or h)) + "]"
    def decoMarks(el):
        t = el.tagName
        pre = decoPrefix(el)
        if t == "U":
            return [pre + "~_", "_~"] if el.classList.contains("kd-wavy") else [pre + "__", "__"]
        return [pre + "-_", "_-"]
    quoteIf = lambda v: (("\"" + v.replace(regex("\"", "g"), "")) + "\"") if regex("[\\s}\"]", "").test(v) else v
    # an element's own toolbar styles as {color=... bg=...}, or '' when it has none
    FONT_SIZES = {1: "10px", 2: "13px", 3: "16px", 4: "18px", 5: "24px", 6: "32px", 7: "48px"}
    def styleAttrs(el):
        out = []
        const st = el.style or {}
        color = (st.color or ((el.tagName == "FONT") and el.getAttribute("color"))) or ""
        bg = st.backgroundColor or ""
        font = ((st.fontFamily or ((el.tagName == "FONT") and el.getAttribute("face"))) or "").replace(regex("[\"']", "g"), "").trim()
        size = (st.fontSize or ((el.tagName == "FONT") and FONT_SIZES[el.getAttribute("size")])) or ""
        weight = st.fontWeight or ""
        if color:
            out.push("color=" + quoteIf(cssColor(color)))
        if bg and (not regex("^(transparent|rgba\\(0,\\s*0,\\s*0,\\s*0\\))$", "").test(bg)):
            out.push("bg=" + quoteIf(cssColor(bg)))
        if font:
            out.push("font=" + quoteIf(font))
        if regex("^\\d+(\\.\\d+)?(px|pt|em|rem|%)$", "").test(size):
            out.push("size=" + size)
        if regex("^([1-9]00|bold|normal)$", "").test(weight):
            out.push("weight=" + weight)
        return (("{" + out.join(" ")) + "}") if out.length else ""
    FILE_ICON = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\"><path d=\"M0 0h24v24H0z\" fill=\"none\" /><path d=\"M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6\" fill=\"none\" stroke=\"currentColor\" stroke-linecap=\"round\" stroke-linejoin=\"round\" stroke-width=\"2\" /></svg>"
    # the same pill Writeout and Bitbook make when you attach a file (its bytes ride along in the attributes)
    def fileChipHtml(name, type, src, b64):
        size = Math.max(0, Math.floor((String(b64 or "").length * 3) / 4) - (2 if regex("==$", "").test(b64) else (1 if regex("=$", "").test(b64) else 0)))
        stem = String(name).replace(regex("\\.[a-z0-9]{1,8}$", "i"), "") or name
        return ((((((((((("<span class=\"file-chip\" spellcheck=\"false\" contenteditable=\"false\" data-filename=\"" + esc(name)) + "\" data-filetype=\"") + esc(type)) + "\" data-filesize=\"") + size) + "\" data-filedata=\"") + esc(src)) + "\"><span>") + FILE_ICON) + "</span><span class=\"file-chip-name\">") + esc(stem)) + "</span></span>"
    # ---------- @@table=[a1h:'Name',b1:'Score',a2:'Ann',b2:'#O#9#']{green}: a table, cell by cell ----------
    # a1, b2, c3... name the cells (columns a to o, rows 1 and up), and an h after the name (a1h) makes it a header.
    # A row is a header row when its first cell is a header (aNh), and then its whole row is headers! An h cell on
    # another row moves up to the nearest header row above it (or the first one, when none is above). Each header row
    # after the first starts a new part of the table. Cell text is Keydown (chips, bold...), and \' writes a quote.
    AT_TABLE = "@@table=["
    def readAtTable(s, at):
        i = at + AT_TABLE.length
        cells = []
        closed = False
        while i < s.length:
            while (s[i] == " ") or (s[i] == ","):
                i += 1
            if s[i] == "]":
                i += 1
                closed = True
                break
            const m = regex("^([a-oA-O])(\\d{1,3})([hH]?)\\s*:\\s*'", "").exec(s.slice(i, i + 12))
            if (not m) or ((+m[2]) < 1):
                return None
            i += m[0].length
            let text = ""
            while (i < s.length) and (s[i] != "'"):
                if (s[i] == "\\") and (s[i + 1] == "'"):
                    text += "'"
                    i += 2
                else:
                    js(r"""text += s[i++];""")
            if s[i] != "'":
                return None
            i += 1
            cells.push({"col": m[1].toLowerCase().charCodeAt(0) - 97, "row": +m[2], "h": not (not m[3]), "text": text})
            if cells.length > 3000:
                return None
        if not closed:
            return None
        sm = regex("^\\{([a-z]+)\\}", "").exec(s.slice(i))
        if sm:
            i += sm[0].length
        return {"cells": cells, "end": i, "style": sm[1] if sm else "blue"}
    def atTableHtml(t, opts):
        cells = t.cells
        heads = [*new Set(cells.filter(lambda c: c.h and (c.col == 0)).map(lambda c: c.row))].sort(lambda a, b: a - b)
        if (not heads.length) and cells.some(lambda c: c.h):
            heads = [Math.min(*cells.filter(lambda c: c.h).map(lambda c: c.row))]
        grid = new Map()
        key = lambda r, c: (r + ":") + c
        # the cells as written first, then the header cells moved up to their header row (never over a written cell)
        @arrow
        def _cbjteo_5(c):
            if (not c.h) or heads.includes(c.row):
                grid.set(key(c.row, c.col), c.text)
        cells.forEach(_cbjteo_5)
        @arrow
        def _cbjteo_6(c):
            above = heads.filter(lambda h: h <= c.row)
            const r = above[above.length - 1] if above.length else heads[0]
            if not grid.get(key(r, c.col)):
                grid.set(key(r, c.col), c.text)
            elif not grid.has(key(c.row, c.col)):
                grid.set(key(c.row, c.col), c.text)
        cells.filter(lambda c: c.h and (not heads.includes(c.row))).forEach(_cbjteo_6)
        rows = Math.max(1, *[*grid.keys()].map(lambda k: +k.split(":")[0]))
        cols = Math.max(1, *cells.map(lambda c: c.col + 1))
        @arrow
        def _cbjteo_7(r):
            head = heads.includes(r)
            h = ("<tr" + (" class=\"rt-head-row\"" if (head and (r != 1)) else "")) + ">"
            cfor let c = 0; c < cols; c += 1:
                const v = grid.get(key(r, c))
                const tag = "th" if head else "td"
                h += ((((("<" + tag) + ">") + (inline(v, opts) if v else "<br>")) + "</") + tag) + ">"
            return h + "</tr>"
        rowHtml = _cbjteo_7
        html = ("<table class=\"rt-table rt-" + esc(t.style)) + "\" data-kd-at=\"1\">"
        r = 1
        if heads.includes(1):
            html += ("<thead>" + rowHtml(1)) + "</thead>"
            r = 2
        html += "<tbody>"
        cfor ; r <= rows; r += 1:
            html += rowHtml(r)
        return html + "</tbody></table>"
    # every @@table=[...] in a piece of text, drawn as a table
    def atTables(s, opts, stash):
        at = s.indexOf(AT_TABLE)
        while at != (-1):
            const t = readAtTable(s, at)
            if not t:
                at = s.indexOf(AT_TABLE, at + AT_TABLE.length)
                continue
            const ph = stash(atTableHtml(t, Object.assign({}, opts, {"notes": opts.notes or {}})))
            s = (s.slice(0, at) + ph) + s.slice(t.end)
            at = s.indexOf(AT_TABLE, at + ph.length)
        return s
    # a table back as @@table=[...]: header rows say so with their first cell (a1h), every other cell as written
    def atTableText(el):
        parts = []
        rows = Array.from(el.rows)
        lastRow = 0
        lastCol = 0
        @arrow
        def _cbjteo_8(tr, ri):
            cells = Array.from(tr.cells).slice(0, 15)
            head = (cells.length > 0) and cells.every(lambda c: c.tagName == "TH")
            @arrow
            def _cbjteo_9(c, ci):
                lastRow = Math.max(lastRow, ri + 1)
                lastCol = Math.max(lastCol, ci)
                text = Array.from(c.childNodes).map(inlineText).join("").replace(regex("\\s*\\n\\s*", "g"), " ").trim()
                if (not text) and (not (head and (ci == 0))):
                    return
                parts.push(((((String.fromCharCode(97 + ci) + (ri + 1)) + ("h" if (head and (ci == 0)) else "")) + ":'") + text.replace(regex("'", "g"), "\\'")) + "'")
            cells.forEach(_cbjteo_9)
        rows.forEach(_cbjteo_8)
        # the bottom-right cell is always written, so empty rows and columns at the end come back too
        corner = String.fromCharCode(97 + lastCol) + lastRow
        if lastRow and (not parts.some(lambda p: p.startsWith(corner + ":") or p.startsWith(corner + "h:"))):
            parts.push(corner + ":''")
        style = (regex("(?:^|\\s)rt-(?!table)([a-z]+)", "").exec(el.className) or [])[1]
        return (("@@table=[" + parts.join(",")) + "]") + ((("{" + style) + "}") if (style and (style != "auto")) else "")
    # ---------- Keydown text -> editor HTML ----------
    # opts: { title(id) -> a title for [[id]] links, media(id) -> an image address or null, notes: { count } }
    def inline(text, opts):
        store = []
        @arrow
        def _cbjteo_10(html):
            store.push(html)
            return ("\u0001" + (store.length - 1)) + "\u0001"
        stash = _cbjteo_10
        s = String(text)
        # ``` fences are taken literally too (up to the closing ```, or the end if it never comes)
        s = s.replace(regex("```[\\s\\S]*?(?:```|$)", "g"), lambda m: stash(esc(m)))
        # @@table=[a1h:'Name',b1:'Score'...] tables, before anything else can touch the text in their cells
        s = atTables(s, opts, stash)
        # `code` is taken literally, so nothing inside it turns into links, math or chips
        s = s.replace(regex("`([^`\\n]+)`(?:\\{(terminal|dark|paper|blueprint|neon|ember|gel|key)\\})?", "g"), lambda _, t, st: stash((((("<code class=\"kd-ic kd-ic-" + st) + "\">") + esc(t)) + "</code>") if st else (("<code>" + esc(t)) + "</code>")))
        # [__8] is a blank to write in ([##8] is an empty box instead) (8 characters wide); [__8|answer] hides the answer until it is clicked (width and answer are optional)
        s = s.replace(regex("\\[(__|##)(\\d{1,2})?(?:\\|([^\\]\\n]*))?\\]", "g"), lambda _, kind, w, ans: stash(((((((("<span class=\"kd-fill" + (" kd-fill-box" if (kind == "##") else "")) + "\" data-w=\"") + (w or 6)) + "\"") + (((" data-answer=\"" + esc(ans)) + "\"") if ans else "")) + " style=\"--w:") + (w or 6)) + "\" contenteditable=\"false\"></span>"))
        # {{templates}} and Keydown Next's {{live values}} before math, so a "$" inside them stays a "$"
        s = s.replace(regex("\\{\\{([^{}]+)\\}\\}", "g"), lambda _, raw: stash(tplHtml(raw, False)))
        s = s.replace(regex("\\\\\\$", "g"), lambda: stash("<span class=\"kd-esc\">$</span>"))
        s = s.replace(regex("\\$\\$([\\s\\S]+?)\\$\\$", "g"), lambda _, t: stash(mathHtml(t.trim(), True)))
        s = s.replace(regex("(^|[^\\w$])\\$(?=\\S)([^$\\n]*?\\S)\\$(?![\\w$])", "g"), lambda _, pre, t: pre + stash(mathHtml(t, False)))
        # a backslash keeps the next symbol as itself (\#R#x# stays "#R#x#"), and \\ is one backslash; letters and digits are never touched
        s = s.replace(regex("\\\\([^A-Za-z0-9\\s])", "g"), lambda _, c: stash(("<span class=\"kd-esc\">" + esc(c)) + "</span>"))
        @arrow
        def _cbjteo_11(m, name, raw):
            if not SKILL_NAMES.test(name):
                return m
            h = skillHtml(name, parseParams(raw.replace(regex("\\\\\"", "g"), "\"")))
            return stash(h) if h else m
        s = s.replace(new RegExp(SKILL_RE), _cbjteo_11)
        # [[id]] shows the entry's title; data-kd-auto remembers that, so it saves back as [[id]] (unless you change the words)
        @arrow
        def _cbjteo_12(_, id, label):
            const text = (label or (opts.title and opts.title(id))) or id
            return stash(((((((((("<a class=\"kd-link\" data-kd-link=\"" + id) + "\"") + ("" if label else ((" data-kd-auto=\"" + esc(text)) + "\""))) + " href=\"") + OPENDB) + "#/e/") + id) + "\" target=\"_blank\" rel=\"noopener\">") + esc(text)) + "</a>")
        s = s.replace(regex("\\[\\[([a-z0-9-]+)(?:\\|([^\\]]+))?\\]\\]", "g"), _cbjteo_12)
        @arrow
        def _cbjteo_13(_, label):
            js(r"""const n = (opts.notes[slug(label)] = (opts.notes[slug(label)] || 0) + 1);""")
            declare n
            return stash(((((((("<a class=\"kd-footnote-ref\" id=\"fnref-" + slug(label)) + "-") + n) + "\" href=\"#fn-") + slug(label)) + "\" spellcheck=\"false\">") + esc(label)) + "</a>")
        s = s.replace(regex("\\[\\^([^\\]\\s][^\\]]*)\\]", "g"), _cbjteo_13)
        # pictures and attached files that travel inside the file itself:
        # ![alt](data:image/png;base64,...){width=240px} and [report.pdf](data:application/pdf;base64,...){file}
        # (an image on top of the document: ![alt](data:...){overlay x=120 y=60 w=240 h=180 r=30})
        @arrow
        def _cbjteo_14(_, alt, src, w, ov):
            if ov != undefined:
                @arrow
                def _cbjteo_15(k):
                    m = new RegExp(("(?:^|\\s)" + k) + "=(-?\\d+(?:\\.\\d+)?)").exec(ov)
                    return (+m[1]) if m else 0
                const g = _cbjteo_15
                const ow = Math.max(24, g("w") or 240)
                const oh = Math.max(24, g("h") or ow)
                return stash(((((((((((((("<div class=\"kd-overlay\" contenteditable=\"false\" data-kd-overlay=\"1\" style=\"position:absolute;z-index:40;left:" + g("x")) + "px;top:") + g("y")) + "px;width:") + ow) + "px;height:") + oh) + "px;") + ((("transform:rotate(" + g("r")) + "deg);") if g("r") else "")) + "\"><img src=\"") + src) + "\" alt=\"") + esc(alt)) + "\" draggable=\"false\"></div>")
            return stash(((((("<span class=\"img-resize\"" + (((" style=\"width: " + w) + "px;\"") if w else "")) + "><img src=\"") + src) + "\" alt=\"") + esc(alt)) + "\"></span>")
        s = s.replace(regex("!\\[([^\\]\\n]*)\\]\\((data:image\\/[a-z0-9.+-]+;base64,[A-Za-z0-9+/=]+)\\)(?:\\{width=(\\d+(?:\\.\\d+)?)px\\}|\\{overlay ([^}\\n]*)\\})?", "gi"), _cbjteo_14)
        s = s.replace(regex("\\[([^\\]\\n]+)\\]\\((data:([a-z0-9.+-]+\\/[a-z0-9.+-]+)?;base64,([A-Za-z0-9+/=]*))\\)\\{file\\}", "gi"), lambda _, name, src, type, b64: stash(fileChipHtml(name, type or "", src, b64)))
        # (the words of a link are drawn like any other text, so styles can sit inside a link: [**bold** and #R#red#](https://...))
        s = s.replace(regex("\\[((?:[^[\\]]|\\[[^[\\]]*\\]\\{[^}\\n]*\\})+)\\]\\(((?:https?:\\/\\/|mailto:|#)[^)\\s]+)\\)", "g"), lambda _, t, u: stash(((("<a href=\"" + esc(u)) + "\" target=\"_blank\" rel=\"noopener\">\u0006") + t) + "\u0007</a>"))
        # Keydown triggers: the inside of each goes through the triggers too, so a highlight can hold bold or a chip!
        @arrow
        def _cbjteo_16(str):
            # the toolbar's own formatting: [words]{color=#dc2626 bg=#fde047 font="Georgia" size=24px weight=600}
            # (styled words can hold other styled words: [[a]{color=red} b]{bg=yellow}, so it repeats until nothing is left, innermost first)
            cfor let again = 0, before; again < 8; again += 1:
                before = str
                @arrow
                def _cbjteo_17(m, body, attrs):
                    css = styleCss(attrs)
                    return stash(((("<span style=\"" + css) + "\">\u0002") + triggers(body)) + "\u0003</span>") if css else m
                str = str.replace(new RegExp(STYLED_RE), _cbjteo_17)
                if str == before:
                    break
            str = str.replace(new RegExp(US_RE), lambda m, fam, n, body: stash(((((((("<span class=\"us-chip us-" + fam) + " us-") + fam) + "-") + (n or 1)) + "\" spellcheck=\"false\">\u0002") + triggers(body.trim())) + "\u0003</span>") if US_FAMS.has(fam) else m)
            # (a fresh copy each time: the same /g pattern used again inside its own replace would loop forever)
            str = str.replace(new RegExp(HL_RE), lambda m, k, body, end: stash((((("<mark class=\"an-hl an-hl-" + HL_COLORS.find(lambda x: x[0] == k)[1]) + HL_STYLES.find(lambda x: x[0] == ("#" + end))[1]) + "\" spellcheck=\"false\">\u0002") + triggers(body.trim())) + "\u0003</mark>"))
            str = str.replace(new RegExp(AN_RE), lambda m, k, name, body: stash((((("<mark class=\"an-hl an-hl-" + HL_COLORS.find(lambda x: x[0] == k)[1]) + AN_BY[name]) + "\" spellcheck=\"false\">\u0002") + triggers(body.trim())) + "\u0003</mark>") if (name in AN_BY) else m)
            str = str.replace(new RegExp(INK_RE), lambda m, k, body: stash(((("<mark class=\"an-hl an-hl-" + HL_COLORS.find(lambda x: x[0] == k)[1]) + " an-s-ink\" spellcheck=\"false\">\u0002") + triggers(body.trim())) + "\u0003</mark>"))
            js(r"""ORDER.forEach(([open, close, tag, cls]) => {
                let at = str.indexOf(open);
                while (at !== -1) {
                    const end = str.indexOf(close, at + open.length);
                    if (end === -1) break;
                    const body = str.slice(at + open.length, end).trim();
                    if (!body) { at = str.indexOf(open, at + open.length); continue; }
                    const html = /aero-duplex-input-chassis/.test(cls)
                        // duplex chips: every | starts another box
                        ? '<span class="' + cls + '" spellcheck="false">' + (body.split('|').length < 2 ? body.split('|').concat(['']) : body.split('|')).map((t, i, all) =>
                            '<span class="' + (i < all.length - 1 ? 'input-left' : 'input-right') + '">\u0002' + (triggers(t.trim()) || '\u200B') + '\u0003</span>').join('') + '</span>'
                        : '<' + tag + (cls ? ' class="' + cls + '" spellcheck="false"' : '') + '>\u0002' + triggers(body) + '\u0003</' + tag + '>';
                    str = str.slice(0, at) + stash(html) + str.slice(end + close.length);
                    at = str.indexOf(open);
                }
            });""")
            # &sparklet&: a lone & on each side, hugging the words (not inside a word like AT&T, and never part of &&)
            str = str.replace(regex("(^|[^\\w&])&(?=[^\\s&])([^\\s&](?:[^&\\n]*[^\\s&])?)&(?![\\w&])", "g"), lambda m, pre, body: pre + stash(("<span class=\"sparklet-text\" spellcheck=\"false\">\u0002" + triggers(body)) + "\u0003</span>"))
            # [color]__underline__, [color]~_wavy underline_~ and [color]-_strike_-, hugging the words (the [color] is optional: a code like R or a #hex)
            # (the old single _underline_ still reads as an underline too; never inside snake_case words, and not a [__ fill-in blank)
            @arrow
            def _cbjteo_18(kind, c, body, pre):
                col = (DECO_PAL[c] or (c if regex("^#", "").test(c) else "")) if c else ""
                if c and (not col):
                    return None
                const st = ((" style=\"text-decoration-color:" + col) + "\"") if col else ""
                open = (("<s" + st) + ">") if (kind == "s") else ((("<u class=\"kd-wavy\"" + st) + ">") if (kind == "w") else (("<u" + st) + ">"))
                return pre + stash(((((open + "\u0002") + triggers(body)) + "\u0003</") + ("s" if (kind == "s") else "u")) + ">")
            decoTag = _cbjteo_18
            str = str.replace(regex("(^|[^\\w\\[])(?:\\[(#[0-9a-fA-F]{3,8}|[A-Z]{1,2})\\])?~_(?=[^\\s_])([^\\n]*?[^\\s_])_~(?!\\w)", "g"), lambda m, pre, c, body: decoTag("w", c, body, pre) or m)
            str = str.replace(regex("(^|[^\\w\\[-])(?:\\[(#[0-9a-fA-F]{3,8}|[A-Z]{1,2})\\])?-_(?=[^\\s_])([^\\n]*?[^\\s_])_-(?!\\w)", "g"), lambda m, pre, c, body: decoTag("s", c, body, pre) or m)
            str = str.replace(regex("(^|[^\\w_\\[])(?:\\[(#[0-9a-fA-F]{3,8}|[A-Z]{1,2})\\])?__(?=[^\\s_])([^\\n]*?[^\\s_])__(?![\\w_\\]])", "g"), lambda m, pre, c, body: decoTag("u", c, body, pre) or m)
            str = str.replace(regex("(^|[^\\w_\\[])_(?=[^\\s_])([^_\\n]*?[^\\s_])_(?![\\w_\\]])", "g"), lambda m, pre, body: pre + stash(("<u>\u0002" + triggers(body)) + "\u0003</u>"))
            return str
        triggers = _cbjteo_16
        s = triggers(s)
        # escape what is left as plain text, then put the stashed pieces back (a trigger's inside is drawn the same way, so they can nest)
        render = lambda raw: esc(raw).replace(regex("\\u0001(\\d+)\\u0001", "g"), lambda _, i: (store[+i] or "").replace(regex("\\u0002([\\s\\S]*?)\\u0003", "g"), lambda __, inner: render(inner)).replace(regex("\\u0006([\\s\\S]*?)\\u0007", "g"), lambda __, inner: render(triggers(inner))))
        return render(s)
    # Tables are pipe tables: | a | b | rows, a | --- | --- | line under the header row (or first, for no header),
    # and an optional {style} after it (| --- | --- |{green}). A | inside a cell is written \|.
    TABLE_SEP = regex("^\\|(\\s*:?-{3,}:?\\s*\\|)+(\\{([a-z]+)\\})?$", "")
    def tableHtml(block, opts):
        sep = block.findIndex(lambda l: TABLE_SEP.test(l))
        if (sep != 0) and (sep != 1):
            return None
        style = TABLE_SEP.exec(block[sep])[3] or "auto"
        cells = lambda line: line.replace(regex("^\\|", ""), "").replace(regex("(^|[^\\\\])\\|$", ""), "$1").split(regex("(?<!\\\\)\\|", "")).map(lambda c: c.trim().replace(regex("\\\\\\|", "g"), "|"))
        row = lambda line, tag: ("<tr>" + cells(line).map(lambda c: ((((("<" + tag) + ">") + (inline(c, opts) if c else "<br>")) + "</") + tag) + ">").join("")) + "</tr>"
        body = block.filter(lambda l, k: (k != sep) and (not ((sep == 1) and (k == 0))))
        return ((((("<table class=\"rt-table rt-" + esc(style)) + "\">") + ((("<thead>" + row(block[0], "th")) + "</thead>") if (sep == 1) else "")) + "<tbody>") + (body.map(lambda l: row(l, "td")).join("") if body.length else "")) + "</tbody></table>"
    # Bullet styles! "* " is the round bullet; "- " a dash, "+ " a plus, ". " a ring, "~ " a diamond and "= " an arrow.
    BL_CLS = {"*": "", "-": "kd-bl-dash", "+": "kd-bl-plus", ".": "kd-bl-ring", "~": "kd-bl-diamond", "=": "kd-bl-arrow"}
    # "[ ] text" and "[x] text" at the start of a list item turn it into a checkbox item (the box is drawn by CSS; clicking it ticks it)
    def todoize(li):
        first = li.firstChild
        if (not first) or (first.nodeType != 3):
            return
        m = regex("^\\[( |x|X)\\]\\s?", "").exec(first.nodeValue)
        if not m:
            return
        first.nodeValue = first.nodeValue.slice(m[0].length)
        li.classList.add("kd-todo")
        if m[1] != " ":
            li.classList.add("done")
        cb = document.createElement("span")
        cb.className = "kd-tick"
        cb.setAttribute("contenteditable", "false")
        cb.setAttribute("role", "checkbox")
        cb.setAttribute("aria-checked", "true" if (m[1] != " ") else "false")
        li.insertBefore(cb, li.firstChild)
    @arrow
    def _cbjteo_19(el):
        forin k in BL_CLS:
            if (BL_CLS[k] and el.classList) and el.classList.contains(BL_CLS[k]):
                return k
        return "*"
    BL_MARK = _cbjteo_19
    # ``` code blocks: ```lang{style lines|Title} ... ``` (style = terminal mac dark paper blueprint neon ember gel diff)
    CODE_STYLES = ["terminal", "mac", "dark", "paper", "blueprint", "neon", "ember", "gel", "diff"]
    # ---- syntax colors for ```lang code blocks: one small scanner with a few language tables (written for Keydown, no outside code) ----
    @arrow
    def _cbjteo_20(s):
        o = Object.create(None)
        @arrow
        def _cbjteo_21(w):
            if w:
                o[w] = 1
        s.split(" ").forEach(_cbjteo_21)
        return o
    kdWords = _cbjteo_20
    KD_C_LIKE = {"line": ["//"], "block": ["/*", "*/"], "str": "\"'", "fn": True}
    def _cbjteo_22():
        L = {}
        jsKw = kdWords("break case catch class const continue debugger default delete do else export extends finally for function if import in instanceof new return super switch this throw try typeof var let void while with yield async await of static get set from as enum interface type implements namespace declare public private protected readonly abstract")
        jsB = kdWords("true false null undefined NaN Infinity console window document Math JSON Promise Array Object String Number Boolean Map Set Date Error RegExp Symbol require module exports process string number boolean any unknown never void")
        L.js = Object.assign({}, KD_C_LIKE, {"str": "\"'`", "kw": jsKw, "bi": jsB, "num": True})
        py = {"line": ["#"], "str": "\"'", "triple": True, "kw": kdWords("def return if elif else while for in break continue pass and or not is lambda try except finally raise global nonlocal class import from as with yield async await del assert match case"), "bi": kdWords("True False None self cls print len range str int float bool list dict set tuple type isinstance enumerate zip map filter sum min max abs round sorted reversed open super input any all"), "at": True, "fn": True, "num": True}
        L.python = py
        L.c = Object.assign({}, KD_C_LIKE, {"kw": kdWords("auto break case char const continue default do double else enum extern float for goto if inline int long register restrict return short signed sizeof static struct switch typedef union unsigned void volatile while class namespace template typename using new delete public private protected virtual override try catch throw bool final constexpr nullptr this operator explicit friend mutable"), "bi": kdWords("true false NULL nullptr std string vector map size_t uint8_t uint32_t int32_t int64_t"), "num": True, "meta": "#"})
        L.java = Object.assign({}, KD_C_LIKE, {"kw": kdWords("abstract assert boolean break byte case catch char class const continue default do double else enum extends final finally float for goto if implements import instanceof int interface long native new package private protected public return short static strictfp super switch synchronized this throw throws transient try void volatile while var record sealed permits"), "bi": kdWords("true false null String Integer Long Double Boolean List Map Set Object System"), "at": True, "num": True})
        L.csharp = Object.assign({}, KD_C_LIKE, {"kw": kdWords("abstract as base bool break byte case catch char checked class const continue decimal default delegate do double else enum event explicit extern finally fixed float for foreach goto if implicit in int interface internal is lock long namespace new object operator out override params private protected public readonly ref return sbyte sealed short sizeof stackalloc static string struct switch this throw try typeof uint ulong unchecked unsafe ushort using var virtual void volatile while async await record init get set"), "bi": kdWords("true false null Console List Dictionary String Task"), "num": True, "str": "\"'"})
        L.go = Object.assign({}, KD_C_LIKE, {"str": "\"'`", "kw": kdWords("break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var"), "bi": kdWords("true false nil iota string int int8 int16 int32 int64 uint uint8 uint32 uint64 float32 float64 bool byte rune error any make new len cap append copy delete panic recover fmt"), "num": True})
        L.rust = Object.assign({}, KD_C_LIKE, {"kw": kdWords("as async await break const continue crate dyn else enum extern fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait type unsafe use where while"), "bi": kdWords("true false None Some Ok Err String Vec Option Result Box i8 i16 i32 i64 u8 u16 u32 u64 usize isize f32 f64 bool str char println vec"), "at": True, "num": True})
        L.kotlin = Object.assign({}, KD_C_LIKE, {"kw": kdWords("as break class continue do else for fun if in interface is null object package return super this throw try typealias val var when while by catch constructor delegate dynamic field file finally get import init param property receiver set setparam value where abstract actual annotation companion const crossinline data enum expect external final infix inline inner internal lateinit noinline open operator out override private protected public reified sealed suspend tailrec vararg"), "bi": kdWords("true false null String Int Long Double Boolean List Map Set Unit Any"), "at": True, "num": True})
        L.swift = Object.assign({}, KD_C_LIKE, {"kw": kdWords("associatedtype class deinit enum extension fileprivate func import init inout internal let open operator private precedencegroup protocol public rethrows static struct subscript typealias var break case catch continue default defer do else fallthrough for guard if in repeat return throw switch where while as Any await is nil self Self super throws try async actor"), "bi": kdWords("true false nil String Int Double Bool Array Dictionary Set Optional"), "at": True, "num": True})
        L.php = Object.assign({}, KD_C_LIKE, {"line": ["//", "#"], "kw": kdWords("abstract and array as break callable case catch class clone const continue declare default do echo else elseif empty enddeclare endfor endforeach endif endswitch endwhile extends final finally fn for foreach function global goto if implements include include_once instanceof insteadof interface isset list match namespace new or print private protected public readonly require require_once return static switch throw trait try unset use var while xor yield"), "bi": kdWords("true false null TRUE FALSE NULL self parent"), "dollar": True, "num": True})
        L.ruby = {"line": ["#"], "str": "\"'", "kw": kdWords("alias and begin break case class def defined? do else elsif end ensure for if in module next nil not or redo rescue retry return self super then undef unless until when while yield"), "bi": kdWords("true false nil puts print require attr_accessor attr_reader attr_writer"), "fn": True, "num": True}
        L.sql = {"line": ["--"], "block": ["/*", "*/"], "str": "'\"", "ci": True, "kw": kdWords("select from where and or not in is null as join inner left right full outer cross on group by order having limit offset insert into values update set delete create table drop alter add column index view primary key foreign references unique default constraint distinct union all case when then else end exists between like ilike asc desc with returning truncate begin commit rollback if"), "bi": kdWords("count sum avg min max coalesce now date int integer text varchar char boolean bool float real numeric timestamp serial true false"), "num": True, "fn": True}
        L.bash = {"line": ["#"], "str": "\"'`", "kw": kdWords("if then else elif fi for while until do done case esac in function select time return exit break continue local export readonly declare unset source alias set shift trap"), "bi": kdWords("echo cd ls cat grep sed awk curl wget git npm node python pip sudo rm mv cp mkdir touch chmod chown tar head tail sort uniq find xargs kill ps docker make true false"), "dollar": True, "num": True, "flag": True}
        L.json = {"json": True, "str": "\"", "kw": kdWords("true false null"), "num": True}
        L.yaml = {"yaml": True, "line": ["#"], "str": "\"'", "kw": kdWords("true false null yes no on off"), "num": True}
        L.toml = {"yaml": True, "line": ["#"], "str": "\"'", "kw": kdWords("true false"), "num": True}
        L.css = {"css": True, "block": ["/*", "*/"], "str": "\"'"}
        L.html = {"html": True}
        L.diff = {"diff": True}
        return L
    KD_LANGS = _cbjteo_22()
    KD_ALIAS = {"js": "js", "javascript": "js", "jsx": "js", "ts": "js", "typescript": "js", "tsx": "js", "mjs": "js", "cjs": "js", "node": "js", "json": "json", "jsonc": "json", "json5": "json", "py": "python", "python": "python", "python3": "python", "py3": "python", "c": "c", "h": "c", "cpp": "c", "c++": "c", "cc": "c", "hpp": "c", "cxx": "c", "objc": "c", "java": "java", "cs": "csharp", "csharp": "csharp", "c#": "csharp", "go": "go", "golang": "go", "rs": "rust", "rust": "rust", "kt": "kotlin", "kotlin": "kotlin", "swift": "swift", "php": "php", "rb": "ruby", "ruby": "ruby", "sql": "sql", "mysql": "sql", "postgres": "sql", "postgresql": "sql", "sqlite": "sql", "sh": "bash", "bash": "bash", "zsh": "bash", "shell": "bash", "console": "bash", "fish": "bash", "yaml": "yaml", "yml": "yaml", "toml": "toml", "ini": "toml", "css": "css", "scss": "css", "less": "css", "html": "html", "xml": "html", "svg": "html", "htm": "html", "vue": "html", "diff": "diff", "patch": "diff"}
    def kdTokens(L, src):
        toks = []
        i = 0
        n = src.length
        @arrow
        def _cbjteo_23(c, t):
            if not t:
                return
            last = toks[toks.length - 1]
            if last and (last[0] == c):
                last[1] += t
            else:
                toks.push([c, t])
        push = _cbjteo_23
        idStart = regex("[A-Za-z_$À-￿]", "")
        idChar = regex("[\\w$À-￿-]", "")
        @arrow
        def _cbjteo_24(j):
            while (j < n) and ((src[j] == " ") or (src[j] == "\t")):
                j += 1
            return src[j]
        nextNonSpace = _cbjteo_24
        @arrow
        def _cbjteo_25(j):
            let k = j - 1
            while (k >= 0) and (((src[k] == " ") or (src[k] == "\t")) or (src[k] == "-")):
                k -= 1
            return (k < 0) or (src[k] == "\n")
        atLineStart = _cbjteo_25
        if L.html:
            while i < n:
                if src.startsWith("<!--", i):
                    let e = src.indexOf("-->", i + 4)
                    e = n if (e < 0) else (e + 3)
                    push("c", src.slice(i, e))
                    i = e
                    continue
                if (src[i] == "<") and regex("[A-Za-z\\/!?]", "").test(src[i + 1] or ""):
                    let j = i + 1
                    if ((src[j] == "/") or (src[j] == "!")) or (src[j] == "?"):
                        j += 1
                    push("", src.slice(i, j))
                    i = j
                    let k = i
                    while (k < n) and regex("[\\w:.-]", "").test(src[k]):
                        k += 1
                    push("t", src.slice(i, k))
                    i = k
                    while (i < n) and (src[i] != ">"):
                        const ch = src[i]
                        if (ch == "\"") or (ch == "'"):
                            let e = src.indexOf(ch, i + 1)
                            e = n if (e < 0) else (e + 1)
                            push("s", src.slice(i, e))
                            i = e
                        elif regex("[A-Za-z_:@]", "").test(ch):
                            let e = i
                            while (e < n) and regex("[\\w:.@-]", "").test(src[e]):
                                e += 1
                            push("p", src.slice(i, e))
                            i = e
                        else:
                            push("", ch)
                            i += 1
                    if i < n:
                        push("", ">")
                        i += 1
                    continue
                if src[i] == "&":
                    const m = regex("^&#?\\w+;", "").exec(src.slice(i, i + 12))
                    if m:
                        push("n", m[0])
                        i += m[0].length
                        continue
                push("", src[i])
                i += 1
            return toks
        if L.diff:
            @arrow
            def _cbjteo_26(line, li):
                const c = "d" if regex("^(\\+\\+\\+|---)", "").test(line) else ("b" if regex("^@@", "").test(line) else ("ga" if regex("^\\+", "").test(line) else ("gd" if regex("^-", "").test(line) else ("d" if regex("^(diff|index) ", "").test(line) else ""))))
                if li:
                    push("", "\n")
                push(c, line)
            src.split("\n").forEach(_cbjteo_26)
            return toks
        depth = 0
        while i < n:
            const ch = src[i]
            if (((ch == "\n") or (ch == " ")) or (ch == "\t")) or (ch == "\r"):
                push("", ch)
                i += 1
                continue
            if L.line:
                let hit = None
                for s in L.line:
                    if src.startsWith(s, i):
                        hit = s
                        break
                if hit and (not (L.meta and False)):
                    let e = src.indexOf("\n", i)
                    if e < 0:
                        e = n
                    push("c", src.slice(i, e))
                    i = e
                    continue
            if L.block and src.startsWith(L.block[0], i):
                let e = src.indexOf(L.block[1], i + L.block[0].length)
                e = n if (e < 0) else (e + L.block[1].length)
                push("c", src.slice(i, e))
                i = e
                continue
            if (L.meta and (ch == L.meta)) and atLineStart(i):
                let e = src.indexOf("\n", i)
                if e < 0:
                    e = n
                push("d", src.slice(i, e))
                i = e
                continue
            if L.triple and (src.startsWith("\"\"\"", i) or src.startsWith("'''", i)):
                const q = src.slice(i, i + 3)
                let e = src.indexOf(q, i + 3)
                e = n if (e < 0) else (e + 3)
                push("s", src.slice(i, e))
                i = e
                continue
            if L.str and (L.str.indexOf(ch) >= 0):
                let j = i + 1
                const multi = ch == "`"
                while (j < n) and (src[j] != ch):
                    if src[j] == "\\":
                        j += 1
                    elif (src[j] == "\n") and (not multi):
                        break
                    j += 1
                if (j < n) and (src[j] == ch):
                    j += 1
                const text = src.slice(i, j)
                let c = "s"
                if ((L.json or L.yaml) and (ch == "\"")) and (nextNonSpace(j) == ":"):
                    c = "p"
                push(c, text)
                i = j
                continue
            if L.css:
                if ch == "{":
                    depth += 1
                    push("", ch)
                    i += 1
                    continue
                if ch == "}":
                    depth = Math.max(0, depth - 1)
                    push("", ch)
                    i += 1
                    continue
                if ch == "@":
                    const m = regex("^@[\\w-]+", "").exec(src.slice(i, i + 40))
                    if m:
                        push("k", m[0])
                        i += m[0].length
                        continue
                if ch == "#":
                    const m = regex("^#[0-9a-fA-F]{3,8}\\b", "").exec(src.slice(i, i + 12))
                    if m and (depth > 0):
                        push("n", m[0])
                        i += m[0].length
                        continue
                if ((depth == 0) and ((ch == ".") or (ch == "#"))) and regex("[A-Za-z_-]", "").test(src[i + 1] or ""):
                    let e = i + 1
                    while (e < n) and idChar.test(src[e]):
                        e += 1
                    push("f", src.slice(i, e))
                    i = e
                    continue
                const nm = regex("^-?\\d*\\.?\\d+(?:px|em|rem|%|vh|vw|vmin|vmax|s|ms|deg|fr|ch|pt)?", "").exec(src.slice(i, i + 24))
                if ((nm and nm[0]) and (regex("\\d", "").test(ch) or (((ch == "-") or (ch == ".")) and regex("\\d", "").test(src[i + 1] or "")))) and (depth > 0):
                    push("n", nm[0])
                    i += nm[0].length
                    continue
                if idStart.test(ch) or (ch == "-"):
                    let e = i + 1
                    while (e < n) and idChar.test(src[e]):
                        e += 1
                    const w = src.slice(i, e)
                    if (depth > 0) and (nextNonSpace(e) == ":"):
                        push("p", w)
                    elif depth == 0:
                        push("b", w)
                    else:
                        push("", w)
                    i = e
                    continue
                push("", ch)
                i += 1
                continue
            if L.dollar and (ch == "$"):
                const m = regex("^\\$(?:\\{[^}]*\\}|[A-Za-z_]\\w*|[0-9@#?*!$-])", "").exec(src.slice(i, i + 60))
                if m:
                    push("b", m[0])
                    i += m[0].length
                    continue
            if (L.at and (ch == "@")) and regex("[A-Za-z_]", "").test(src[i + 1] or ""):
                let e = i + 1
                while (e < n) and regex("[\\w.]", "").test(src[e]):
                    e += 1
                push("d", src.slice(i, e))
                i = e
                continue
            if ((L.flag and (ch == "-")) and regex("[A-Za-z-]", "").test(src[i + 1] or "")) and regex("[\\s]", "").test(src[i - 1] or " "):
                let e = i + 1
                while (e < n) and regex("[\\w-]", "").test(src[e]):
                    e += 1
                push("p", src.slice(i, e))
                i = e
                continue
            if (L.num and regex("\\d", "").test(ch)) and (not ((i > 0) and regex("[\\w$]", "").test(src[i - 1]))):
                const m = regex("^(?:0[xX][0-9a-fA-F_]+|0[bB][01_]+|\\d[\\d_]*\\.?\\d*(?:[eE][+-]?\\d+)?)", "").exec(src.slice(i, i + 40))
                if m:
                    push("n", m[0])
                    i += m[0].length
                    continue
            if idStart.test(ch):
                let e = i + 1
                while (e < n) and regex("[\\w$À-￿]", "").test(src[e]):
                    e += 1
                if L.sql and False:
                    e = e
                const w = src.slice(i, e)
                const key = w.toLowerCase() if L.ci else w
                if ((L.yaml and (not L.kw[key])) and (nextNonSpace(e) == ":")) and atLineStart(i):
                    push("p", w)
                    i = e
                    continue
                if L.kw and (L.kw[key] == 1):
                    push("n" if (((L.json or L.yaml) or (L.bi and L.bi[key])) and regex("^(true|false|null|yes|no|on|off)$", "").test(key)) else "k", w)
                elif L.bi and (L.bi[key] == 1):
                    push("b", w)
                elif L.fn and (nextNonSpace(e) == "("):
                    push("f", w)
                else:
                    push("", w)
                i = e
                continue
            push("", ch)
            i += 1
        return toks
    # the colored HTML of each line of a block (null when the language is not known)
    def kdHighlightLines(lang, src):
        key = KD_ALIAS[String(lang or "").toLowerCase()]
        if (not key) or (src.length > 30000):
            return None
        L = KD_LANGS[key]
        if not L:
            return None
        let toks
        try:
            toks = kdTokens(L, src)
        except Exception as e:
            return None
        lines = [""]
        for c, t in toks:
            const parts = t.split("\n")
            @arrow
            def _cbjteo_27(part, pi):
                if pi > 0:
                    lines.push("")
                if part:
                    lines[lines.length - 1] += (((("<span class=\"kd-t-" + c) + "\">") + esc(part)) + "</span>") if c else esc(part)
            parts.forEach(_cbjteo_27)
        return lines
    # ```botscript (also bs, pluginscript, bot): BotScript colors, drawn by Keydown's own little tokenizer
    BS_KW = {"def": 1, "return": 1, "if": 1, "elif": 1, "else": 1, "while": 1, "for": 1, "in": 1, "break": 1, "continue": 1, "pass": 1, "and": 1, "or": 1, "not": 1, "is": 1, "lambda": 1, "try": 1, "except": 1, "finally": 1, "raise": 1, "global": 1}
    BS_FN = {}
    @arrow
    def _cbjteo_28(w):
        BS_FN[w] = 1
    "send reply edit delete react unreact pin unpin mention timeout untimeout kick ban warn store_get store_set store_remove store_keys store_add random randint choice shuffle now today timestamp log tr cmd on new_design load_design my_design save_design send_design psend set_name set_bio set_status set_color set_avatar print len range str int float bool list dict sum min max abs round sorted reversed enumerate zip map filter any all type isinstance respond emit".split(" ").forEach(_cbjteo_28)
    BS_RE = regex("(#[^\\n]*)|([fFrR]{0,2}\"(?:\\\\.|[^\"\\\\\\n])*\"|[fFrR]{0,2}'(?:\\\\.|[^'\\\\\\n])*')|(@[A-Za-z_]\\w*)|(\\b\\d[\\d_]*\\.?\\d*\\b)|([A-Za-z_]\\w*)|([\\s\\S])", "g")
    def kdBotHl(line):
        out = ""
        let m
        prev = ""
        sp = lambda c, t: ((("<span class=\"kd-t-" + c) + "\">") + esc(t)) + "</span>"
        BS_RE.lastIndex = 0
        js(r"""while ((m = BS_RE.exec(line))) {
            if (m[1] !== undefined) { out += sp('c', m[1]); continue; }
            if (m[2] !== undefined) { out += sp('s', m[2]); prev = ''; continue; }
            if (m[3] !== undefined) { out += sp('d', m[3]); prev = ''; continue; }
            if (m[4] !== undefined) { out += sp('n', m[4]); prev = ''; continue; }
            if (m[5] !== undefined) {
                const w = m[5];
                if (BS_KW[w] === 1) { out += sp('k', w); prev = w; continue; }
                if (w === 'True' || w === 'False' || w === 'None') { out += sp('n', w); prev = ''; continue; }
                if (prev === 'def') { out += sp('f', w); prev = ''; continue; }
                if (BS_FN[w] === 1 && Object.prototype.hasOwnProperty.call(BS_FN, w)) { out += sp('b', w); prev = ''; continue; }
                out += esc(w); prev = ''; continue;
            }
            out += esc(m[6]); if (!/\s/.test(m[6])) prev = '';
        }""")
        return out
    def codeFence(info, body):
        m = regex("^\\s*([A-Za-z0-9_+#.-]*)\\s*(?:\\{([^{}]*)\\})?\\s*$", "").exec(info or "")
        raw = body.join("\n")
        if (not m) or ((not m[1]) and (not m[2])):
            return ("<pre><code>" + esc(raw)) + "</code></pre>"
        parts = (m[2] or "").split("|")
        words = parts[0].split(regex("\\s+", "")).filter(Boolean)
        style = words.filter(lambda w: CODE_STYLES.indexOf(w) != (-1))[0] or ""
        lines = words.indexOf("lines") != (-1)
        title = parts.slice(1).join("|").trim()
        diff = style == "diff"
        botLang = regex("^(botscript|bs|pluginscript|bot)$", "i").test(m[1] or "")
        hlLines = None if botLang else kdHighlightLines(m[1], raw)
        rows = body.map(lambda l, li: ((("<span class=\"kd-ln" + ((" kd-ln-add" if regex("^\\+", "").test(l) else (" kd-ln-del" if regex("^-", "").test(l) else "")) if diff else "")) + "\">") + (kdBotHl(l) if botLang else (hlLines[li] if (hlLines and (hlLines.length == body.length)) else esc(l)))) + "</span>").join("\n")
        return ((((((((("<pre class=\"kd-cb" + ((" kd-cb-" + style) if style else "")) + (" kd-cb-lines" if lines else "")) + "\" data-kd-info=\"") + esc(info.trim())) + "\"") + (((" data-title=\"" + esc(title)) + "\"") if title else "")) + (((" data-lang=\"" + esc(m[1])) + "\"") if m[1] else "")) + "><code>") + rows) + "</code></pre>"
    def textToHtml(src, opts):
        opts = Object.assign({"notes": {}}, opts or {})
        plain = not (not opts.plainHeaders)
        # {{plainheaders=true}} at the top of the text (or the option): headers keep only a size and a weight
        src = String(src or "")
        if regex("\\{\\{plainheaders=", "i").test(src):
            const hb = regex("^(?:\\s*\\{\\{[a-z]+=[^}\\n]*\\}\\}[ \\t]*(?:\\n|$))+", "i").exec(src)
            if hb and regex("plainheaders=", "i").test(hb[0]):
                plain = regex("plainheaders=true", "i").test(hb[0])
                src = hb[0].replace(regex("\\s*\\{\\{plainheaders=[^}\\n]*\\}\\}[ \\t]*(?:\\n|$)", "i"), "\n") + src.slice(hb[0].length)
        lines = src.replace(regex("\\r", "g"), "").split("\n")
        out = []
        list = None
        listCls = ""
        @arrow
        def _cbjteo_29():
            if list:
                out.push(((("<ul class=\"bulleted-list" + ((" " + listCls) if listCls else "")) + "\">") + list.join("")) + "</ul>")
                list = None
        endList = _cbjteo_29
        cfor let i = 0; i < lines.length; i += 1:
            let t = lines[i].trim()
            let m
            # ">+ Title" (closed) or ">- Title" (open): a foldout; the indented lines under it fold away
            js(r"""if ((m = /^>([+-])[ \t]+(\S.*)$/.exec(t))) {
                const body = []; let j = i + 1, pad = 0;
                for (; j < lines.length; j++) {
                    const l = lines[j];
                    if (!l.trim()) { let k = j + 1; while (k < lines.length && !lines[k].trim()) k++; if (body.length && k < lines.length && /^( {2}|\t)/.test(lines[k])) { body.push(''); continue; } break; }
                    const lead = /^( {2,}|\t|\|(?![^\n]*\|\s*(\{[a-z]+\})?$))/.exec(l);
                    if (!lead) break;
                    if (!pad) pad = lead[0].charAt(0) !== ' ' ? 1 : Math.min(4, lead[0].length);   // one level is 2, 3 or 4 spaces (or a tab or |)
                    body.push(l.slice(Math.min(pad, lead[0].length)));
                }
                endList();
                const open = m[1] === '-';
                out.push('<details class="kd-foldout" data-kd-open="' + (open ? 1 : 0) + '" data-kd-pad="' + (pad > 2 ? pad : 2) + '"' + (open ? ' open' : '') + '><summary>' + inline(m[2], opts) + '</summary><div class="kd-foldout-body">' + (body.length ? textToHtml(body.join('\n'), opts) : '<div><br></div>') + '</div></details>');
                i = j - 1;
                continue;
            }""")
            # ;;pk{ Poolside Keydown } is read as ONE block (its lines are not Keydown, so none of them is formatted here)
            if t.startsWith(";;pk{"):
                let acc = ""
                let end = -1
                let j = i
                cfor ; (j < lines.length) and ((j - i) < 150); j += 1:
                    acc += ("\n" if (j > i) else "") + (lines[j].replace(regex("^\\s+", ""), "") if (j == i) else lines[j])
                    let depth = 0
                    cfor let k = 4; k < acc.length; k += 1:
                        const c = acc[k]
                        if c == "{":
                            depth += 1
                        elif c == "}":
                            depth -= 1
                            if not depth:
                                end = k
                                break
                    if end >= 0:
                        break
                if (end >= 0) and (not acc.slice(end + 1).trim()):
                    endList()
                    const srcText = acc.slice(0, end + 1)
                    const inner = srcText.slice(srcText.indexOf("{") + 1, srcText.lastIndexOf("}")).replace(regex("^\\n", ""), "").replace(regex("\\n$", ""), "")
                    let body
                    try:
                        body = textToHtml(root.PK.toKD(inner), opts) if (root.PK and root.PK.toKD) else esc(srcText)
                    except Exception as e:
                        body = esc(srcText)
                    out.push(((("<div class=\"kdx kdx-block kdx-pk kd-pk\" contenteditable=\"false\" data-kd-src=\"" + esc(srcText)) + "\">") + body) + "</div>")
                    i = j
                    continue
            # a pipe table is checked first (| a | b | rows with a | --- | line), so a leading | on any other line can be an indent
            if regex("^\\|.*\\|(\\{[a-z]+\\})?$", "").test(t):
                const block = []
                let j = i
                while (j < lines.length) and regex("^\\|.*\\|(\\{[a-z]+\\})?$", "").test(lines[j].trim()):
                    js(r"""block.push(lines[j++].trim());""")
                const html = tableHtml(block, opts)
                if html:
                    endList()
                    out.push(html)
                    i = j - 1
                    continue
            # each | (or old-style tab) at the start of a line is one indent step
            const lead = (regex("^[\\t|]*", "").exec(t) or [""])[0].length
            const tabs = Math.min(8, lead)
            if lead:
                t = t.slice(lead).trim()
            # {align=center} at the start of a line lines it up like the toolbar's align buttons
            const am = regex("^\\{align=(left|center|right|justify)\\}\\s*", "").exec(t)
            const align = am[1] if am else ""
            if am:
                t = t.slice(am[0].length)
            @arrow
            def _cbjteo_30(h):
                const st = ((("text-indent: " + (tabs * 2.5)) + "rem;") if tabs else "") + (((" text-align: " + align) + ";") if align else "")
                return h.replace(regex("^<(\\w+)", ""), ("<$1 style=\"" + st.trim()) + "\"") if st else h
            const ind = _cbjteo_30
            js(r"""if ((m = /^@@program(?:="((?:[^"\\]|\\.)*)")?=```$/.exec(t))) {
                endList();
                const body = [];
                for (i++; i < lines.length && !/^```$/.test(lines[i].trim()); i++) body.push(lines[i]);
                const h = skillHtml('program', parseParams((m[1] || '').replace(/\\"/g, '"')), body.join('\n'));
                out.push(h ? '<p>' + h + '</p>' : '<pre><code>' + esc(['@@program=```'].concat(body, ['```']).join('\n')) + '</code></pre>');
                continue;
            }""")
            if regex("^(-{3,}|\\*{3,}|_{3,})$", "").test(t):
                endList()
                out.push("<hr class=\"kd-hr\">")
                continue
            if regex("^```", "").test(t):
                endList()
                const body = []
                cfor i += 1; (i < lines.length) and (not regex("^```", "").test(lines[i].trim())); i += 1:
                    body.push(lines[i])
                out.push(codeFence(t.slice(3), body))
                continue
            if t.startsWith(AT_TABLE):
                const at = readAtTable(t, 0)
                if at and (at.end == t.length):
                    endList()
                    out.push(ind(atTableHtml(at, opts)))
                    continue
            js(r"""if ((m = /^([*+\-.~=])\s+(\S.*)$/.exec(t))) { if (list && listCls !== BL_CLS[m[1]]) endList(); listCls = BL_CLS[m[1]]; const tm = /^\[( |x|X)\]\s+(\S.*)$/.exec(m[2]); (list = list || []).push(tm ? '<li class="kd-todo' + (tm[1] === ' ' ? '' : ' done') + '"><span class="kd-tick" contenteditable="false" role="checkbox" aria-checked="' + (tm[1] === ' ' ? 'false' : 'true') + '"></span>' + inline(tm[2], opts) + '</li>' : '<li>' + inline(m[2], opts) + '</li>'); continue; }""")
            endList()
            if not t:
                out.push("<div><br></div>")
                continue
            js(r"""if ((m = /^\{\{([^{}]+)\}\}$/.exec(t)) && !INLINE_TAGS[tplName(m[1])]) { out.push(tplHtml(m[1], true)); continue; }""")
            js(r"""if ((m = /^(#{1,6}|#=)\s+(\S.*)$/.exec(t))) {
                const n = m[1].length;
                out.push(ind(m[1] === '#=' ? '<h1 class="mega-header"' + (plain ? ' data-plain="1"' : '') + '>' + inline(m[2], opts) + '</h1>' : '<h' + n + ' class="header-' + n + '"' + (plain ? ' data-plain="1"' : '') + '>' + inline(m[2], opts) + '</h' + n + '>'));
                continue;
            }""")
            # !> ?> >> %> *> +> -> => ~> $> #> ^> @> &> start a styled quote (a warning, a question, a pull quote...)
            # (quote lines that follow with the SAME symbol join the quote as its next lines; a line with only the symbol is a blank line inside it)
            @arrow
            def _cbjteo_31(sym):
                parts = []
                let n = 0
                cfor let j = i + 1; j < lines.length; j += 1:
                    const q = BQ_LINE.exec(lines[j].trim())
                    if (not q) or (q[1] != sym):
                        break
                    parts.push(q[2] or "")
                    if q[2]:
                        n = parts.length
                parts.length = n
                i += n
                return parts.map(lambda x: "<br>" + (inline(x, opts) if x else "<br>")).join("").replace(regex("<br><br><br>", "g"), "<br><br>")
            const quoteMore = _cbjteo_31
            js(r"""if ((m = /^(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>)\s+(\S.*)$/.exec(t))) { const first = inline(m[2], opts); out.push(ind('<blockquote class="blockquote-list kd-bq kd-bq-' + BQ_BY_SYM[m[1]] + '">' + first + quoteMore(m[1]) + '</blockquote>')); continue; }""")
            js(r"""if ((m = /^-#\s+(\S.*)$/.exec(t))) { out.push(ind('<div class="kd-subtext">' + inline(m[1], opts) + '</div>')); continue; }""")
            # -# Text: small, dim subtext
            js(r"""if ((m = /^>\s+(\S.*)$/.exec(t))) { const first = inline(m[1], opts); out.push(ind('<blockquote class="blockquote-list">' + first + quoteMore('>') + '</blockquote>')); continue; }""")
            js(r"""if ((m = /^\[\^([^\]\s][^\]]*)\]:\s*(.*)$/.exec(t))) {
                out.push('<div class="kd-footnote-def" id="fn-' + slug(m[1]) + '"><span class="kd-footnote-tag">' + esc(m[1]) + '</span> <span class="kd-footnote-text">' + inline(m[2], opts) + '</span></div>');
                continue;
            }""")
            js(r"""if ((m = /^!\[([^\]]*)\]\(([^)\s]+)\)$/.exec(t))) {
                const target = m[2];
                const src2 = target.startsWith('media:') ? (opts.media && opts.media(target.slice(6))) : (/^https:\/\//.test(target) ? target : null);
                // pictures, music (MP3, OGG, WAV) and videos (MP4, MOV, MKV) each get the right player
                const player = !src2 ? '' : /\.(mp3|ogg|oga|wav)(\?|#|$)/i.test(src2) ? '<audio controls preload="metadata" src="' + esc(src2) + '"></audio>'
                    : /\.(mp4|m4v|mov|mkv)(\?|#|$)/i.test(src2) ? '<video controls playsinline preload="metadata" src="' + esc(src2) + '"></video>' : '<img src="' + esc(src2) + '" alt="' + esc(m[1]) + '">';
                out.push('<figure class="kd-figure" data-kd-media="' + esc(target) + '" contenteditable="false">' + player +
                    '<figcaption>' + esc(m[1] || target) + '</figcaption></figure>');
                continue;
            }""")
            if regex("^\\$\\$", "").test(t) and ((t.match(regex("\\$\\$", "g")) or []).length == 1):
                # $$ ... (more lines) ... $$: one centered equation
                let j = i + 1
                while ((j < lines.length) and ((j - i) <= 400)) and ((lines[j].match(regex("\\$\\$", "g")) or []).length == 0):
                    j += 1
                if ((j < lines.length) and ((lines[j].match(regex("\\$\\$", "g")) or []).length == 1)) and regex("\\$\\$\\s*$", "").test(lines[j]):
                    const tex = [t].concat(lines.slice(i + 1, j + 1)).join("\n").replace(regex("^\\$\\$", ""), "").replace(regex("\\$\\$\\s*$", ""), "").trim()
                    if tex:
                        out.push(mathHtml(tex, True))
                        i = j
                        continue
            if regex("^\\$\\$[\\s\\S]*\\$\\$$", "").test(t):
                out.push(mathHtml(t.slice(2, -2).trim(), True))
                continue
            if regex("^::[a-z]+(\\{[^}]*\\})?$", "").test(t) and blockFromLine(t):
                out.push(blockFromLine(t))
                continue
            out.push(ind(("<div>" + inline(t, opts)) + "</div>"))
        endList()
        return out.join("")
    # ---------- editor HTML -> Keydown text ----------
    BLOCK = regex("^(P|DIV|H1|H2|H3|H4|H5|H6|UL|OL|LI|BLOCKQUOTE|PRE|FIGURE|TABLE|SECTION|ARTICLE|HR|DETAILS)$", "")
    # Plain words that only look like Keydown (#R#x##, **y**) keep their symbols as themselves when the file opens: \#R\#x\#\#
    MAYBE_TAG = regex("[#*~=%!@^_+;[\\]{}$`|\\\\<>&]", "")
    unEsc = lambda h: h.replace(regex("<span class=\"kd-esc\">([^<]*)<\\/span>", "g"), "$1")
    RAW_TEXT = False
    def asPlain(raw):
        if RAW_TEXT:
            return raw
        t = raw.replace(regex("\\$", "g"), "\\$")
        if (not MAYBE_TAG.test(raw)) or (unEsc(inline(t, {"notes": {}})) == esc(raw)):
            return t
        return raw.replace(regex("[#*~=%!@^_+;[\\]{}$`|\\\\<>&]", "g"), "\\$&")
    def inlineText(node):
        if node.nodeType == 3:
            return asPlain(node.nodeValue.replace(regex("​", "g"), "").replace(regex(" ", "g"), " "))
        if node.nodeType != 1:
            return ""
        el = node
        kids = lambda: Array.from(el.childNodes).map(inlineText).join("")
        tag = el.tagName
        if el.hasAttribute("data-kd-tpl"):
            return ("{{" + el.getAttribute("data-kd-tpl")) + "}}"
        # Keydown Next (keydown-next.js): blocks, live values and @style lines save as the text they were made from
        if el.classList.contains("kdx") and el.hasAttribute("data-kd-src"):
            return el.getAttribute("data-kd-src")
        # an escaped symbol saves with its backslash, so it stays plain next time too
        if el.classList.contains("kd-fill"):
            return ((("[##" if el.classList.contains("kd-fill-box") else "[__") + (el.getAttribute("data-w") if (el.getAttribute("data-w") and (el.getAttribute("data-w") != "6")) else "")) + (("|" + el.getAttribute("data-answer")) if el.getAttribute("data-answer") else "")) + "]"
        if el.classList.contains("kd-esc"):
            return "\\" + el.textContent
        if el.matches(SKILL_SEL) and (not el.classList.contains("bl-prog")):
            return skillToText(el)
        if el.classList.contains("kd-math"):
            const tex = el.getAttribute("data-tex") or ""
            return (("$$" + tex) + "$$") if (el.getAttribute("data-display") == "1") else (("$" + tex) + "$")
        if tag == "BR":
            return "\n"
        if tag == "IMG":
            const src = el.getAttribute("src") or ""
            return (((("![" + (el.getAttribute("alt") or "").replace(regex("[\\]\\n]", "g"), "")) + "](") + src) + ")") if regex("^(https:\\/\\/|data:image\\/[a-z0-9.+-]+;base64,)", "i").test(src) else ""
        # an image on top of the document: ![alt](data:...){overlay x=120 y=60 w=240 h=180}
        if el.classList.contains("kd-overlay"):
            const img = el.querySelector("img")
            const pic = inlineText(img) if img else ""
            const n = lambda p: Math.round((parseFloat(el.style[p]) or 0) * 10) / 10
            const tr = regex("rotate\\((-?[\\d.]+)deg\\)", "").exec(el.style.transform or "")
            return ((((((((((pic + "{overlay x=") + n("left")) + " y=") + n("top")) + " w=") + n("width")) + " h=") + n("height")) + ((" r=" + (Math.round(parseFloat(tr[1]) * 10) / 10)) if (tr and parseFloat(tr[1])) else "")) + "}") if pic else ""
        # a picture you inserted (in its resizable frame): ![alt](data:...){width=240px}
        if el.classList.contains("img-resize"):
            const img = el.querySelector("img")
            const pic = inlineText(img) if img else ""
            const w = regex("^(\\d+(?:\\.\\d+)?)px$", "").exec((el.style and el.style.width) or "")
            return (pic + ((("{width=" + w[1]) + "px}") if w else "")) if pic else kids()
        # an attached file: [report.pdf](data:application/pdf;base64,...){file}
        if el.classList.contains("file-chip") and regex("^data:", "").test(el.getAttribute("data-filedata") or ""):
            return ((("[" + (el.getAttribute("data-filename") or "file").replace(regex("[\\]\\n]", "g"), "")) + "](") + el.getAttribute("data-filedata")) + "){file}"
        if tag == "A":
            if el.classList.contains("kd-footnote-ref"):
                return ("[^" + el.textContent.trim()) + "]"
            if el.classList.contains("kd-footnote-back"):
                return ""
            const id = el.getAttribute("data-kd-link")
            if id:
                const t = el.textContent.trim()
                return (("[[" + id) + (("|" + t) if ((t and (t != id)) and (t != el.getAttribute("data-kd-auto"))) else "")) + "]]"
            const href = el.getAttribute("href") or ""
            return (((("[" + kids()) + "](") + href) + ")") if (regex("^(https?:|mailto:|#)", "").test(href) and (not regex("[\\s)]", "").test(href))) else kids()
        if (tag == "STRONG") or (tag == "B"):
            return wrap("**", kids())
        if (tag == "EM") or (tag == "I"):
            return wrap("*", kids())
        if (((tag == "U") or (tag == "S")) or (tag == "STRIKE")) or (tag == "DEL"):
            const mk = decoMarks(el)
            const m = regex("^(\\s*)([\\s\\S]*?)(\\s*)$", "").exec(kids())
            return ((((m[1] + mk[0]) + m[2]) + mk[1]) + m[3]) if m[2] else kids()
        if tag == "CODE":
            const ic = regex("kd-ic-(\\w+)", "").exec(el.className or "")
            return wrap("`", el.textContent) + ((("{" + ic[1]) + "}") if ic else "")
        if (tag == "MARK") and (el.classList.contains("an-hl") or el.classList.contains("wa-hl")):
            const color = (Array.from(el.classList).find(lambda c: regex("^an-hl-", "").test(c)) or "an-hl-yellow").slice(6)
            const code = (HL_COLORS.find(lambda x: x[1] == color) or [])[0]
            # (marks the Writeout Annotator made before its pens were Keydown: wa-marker, wa-glow, wa-lasso, wa-ink)
            const wa = {"marker": "marker", "glow": "glow", "lasso": "lasso", "ink": "ink"}[(Array.from(el.classList).find(lambda c: regex("^wa-(marker|glow|lasso|ink)$", "").test(c)) or "").slice(3)] if el.classList.contains("wa-hl") else None
            if code and (wa == "ink"):
                return ((("#" + code) + "(") + kids()) + ")"
            if code and wa:
                return ((((("#" + code) + ".") + wa) + "(") + kids()) + ")"
            if code and el.classList.contains("an-s-ink"):
                return ((("#" + code) + "(") + kids()) + ")"
            const named = AN_STYLES.slice(7).find(lambda x: el.classList.contains(x[1].trim()) and (not HL_STYLES.some(lambda h: h[1] == x[1])))
            if code and named:
                return ((((("#" + code) + ".") + named[0]) + "(") + kids()) + ")"
            const kdStyle = HL_STYLES.find(lambda x: x[1] and el.classList.contains(x[1].trim()))
            const style = kdStyle[0] if kdStyle else (None if Array.from(el.classList).some(lambda c: regex("^an-s-", "").test(c)) else "##")
            return (((("#" + code) + "#") + kids()) + style) if (code and style) else kids()
        # the editor's own line styles (a bullet's or heading's inner span): a whole line saves as "# ..." (see htmlToText),
        # one in the middle of a line keeps its tag (~MH~Sample~MH~)
        if regex("^(header-[1-6]|mega-header|bulleted-list|blockquote-list)$", "").test(String(el.className).trim()):
            const lt = BY_CLASS.get(classKey(el.className)) if (tag == "SPAN") else None
            return ((lt[0] + kids().trim()) + lt[1]) if lt else kids()
        if (tag == "SPAN") and el.classList.contains("us-chip"):
            const c = Array.from(el.classList).find(lambda k: regex("^us-[a-z0-9]+-[1-5]$", "").test(k))
            if c:
                const m = regex("^us-([a-z0-9]+)-([1-5])$", "").exec(c)
                return (((("@" + m[1]) + ("" if (m[2] == "1") else ("-" + m[2]))) + "@") + kids()) + "@"
        # (an applet that was clicked changed its classes: it saves as the chip it was made as)
        d = BY_CLASS.get(classKey(el.getAttribute("data-kd-cls") or el.className)) if el.className else None
        # duplex chips come back as ~DH-B~one|two|three~
        if d and el.classList.contains("aero-duplex-input-chassis"):
            return (d[0] + Array.from(el.children).map(lambda b: b.textContent.replace(regex("\\u200B", "g"), "").trim()).join("|")) + d[1]
        if d and (d[2] == "span"):
            # (math, bold, highlights... inside a chip keep their own tags, so un-formatting never loses an equation)
            const rich = (not el.getAttribute("data-label")) and el.querySelector(".kd-math, mark.an-hl, strong, b, em, i, code, .kd-esc")
            const label = Array.from(el.childNodes).map(inlineText).join("") if rich else (el.getAttribute("data-label") or (el.querySelector("span").textContent if (el.querySelector("span") and (not regex("^(gel-|aero-tag|spark|liquid|glossy|cyber|embossed)", "").test(d[3]))) else el.textContent))
            return (d[0] + String(label).replace(regex("​", "g"), "").trim()) + d[1]
        # the toolbar's colors, fonts, sizes and weights: [words]{color=#dc2626 font="Georgia"} (line by line, since a style never spans lines)
        sa = styleAttrs(el) if ((tag == "SPAN") or (tag == "FONT")) else ""
        if sa:
            return kids().split("\n").map(lambda part: part.replace(regex("^(\\s*)([\\s\\S]*?)(\\s*)$", ""), lambda _, a, b, c: ((((a + "[") + b) + "]") + sa) + c) if (regex("[^\\s]", "").test(part) and (not regex("[[\\]]", "").test(part))) else part).join("\n")
        return kids()
    # **x** keeps its spaces outside the markers, so "a **b** c" stays readable
    def wrap(mark, t):
        m = regex("^(\\s*)([\\s\\S]*?)(\\s*)$", "").exec(t)
        return ((((m[1] + mark) + m[2]) + mark) + m[3]) if m[2] else t
    # a block's contents (its own classes are the block, like header-2, so they never become triggers)
    kidsText = lambda el: Array.from(el.childNodes).map(inlineText).join("")
    # a block's indent step (Writeout and Bitbook indent with a 2.5rem left margin a step)
    # {align=center} for a line the toolbar centered (or aligned right, or justified)
    @arrow
    def _cbjteo_32(el):
        a = ((el.style and el.style.textAlign) or el.getAttribute("align")) or ""
        return (("{align=" + a) + "} ") if regex("^(center|right|justify)$", "").test(a) else ""
    alignOf = _cbjteo_32
    # a line the editor styled as a whole (~H1~ makes <div><span class="header-1">...</span></div>)
    LINE_SPANS = {"header-1": "# ", "header-2": "## ", "header-3": "### ", "header-4": "#### ", "header-5": "##### ", "header-6": "###### ", "mega-header": "#= ", "blockquote-list": "> ", "bulleted-list": "* ", "bulleted-list kd-bl-dash": "- ", "bulleted-list kd-bl-plus": "+ ", "bulleted-list kd-bl-ring": ". ", "bulleted-list kd-bl-diamond": "~ ", "bulleted-list kd-bl-arrow": "= "}
    def lineSpanOf(el):
        parts = Array.from(el.childNodes).filter(lambda n: (not ((n.nodeType == 3) and (not n.nodeValue.replace(regex("\\u200B", "g"), "").trim()))) and (not ((n.nodeType == 1) and (n.tagName == "BR"))))
        only = parts[0] if ((parts.length == 1) and (parts[0].nodeType == 1)) else None
        return only if (only and LINE_SPANS[String(only.className).trim()]) else None
    # a plain line that starts like a heading, bullet, quote, block, table, fence or footnote keeps that start as itself
    LINE_MARK = regex("^(\\||(?:#{1,6}|#=)\\s|[*+\\-.~=]\\s|-#\\s|>\\s|::[a-z]|\\{align=|\\{\\{[^{}]+\\}\\}$|```|\\[\\^[^\\]\\s][^\\]]*\\]:|\\|.*\\|(\\{[a-z]+\\})?$|@@program)", "")
    plainLine = lambda l: ("\\" + l) if LINE_MARK.test(l) else l
    @arrow
    def _cbjteo_33(el):
        m = regex("^([\\d.]+)r?em$", "").exec((el.style and (el.style.textIndent or el.style.marginLeft)) or "")
        return Math.min(8, Math.round(parseFloat(m[1]) / 2.5)) if m else 0
    indentOf = _cbjteo_33
    def htmlToText(html):
        box = document.createElement("div")
        box.innerHTML = String(html or "")
        lines = []
        cur = ""
        @arrow
        def _cbjteo_34():
            if cur.trim() != "":
                cur.split("\n").forEach(lambda l: lines.push(l.trim()))
            cur = ""
        flush = _cbjteo_34
        @arrow
        def _cbjteo_35(line):
            flush()
            lines.push(line)
        push = _cbjteo_35
        def walk(node):
            if node.nodeType == 3:
                cur += inlineText(node)
                return
            if node.nodeType != 1:
                return
            el = node
            tag = el.tagName
            if el.classList.contains("kd-meta") or regex("^(SCRIPT|STYLE|TEMPLATE)$", "").test(tag):
                return
            if el.classList.contains("bl-prog"):
                push("")
                skillToText(el).split("\n").forEach(lambda l: lines.push(l))
                return
            # an image on top of the document gets a line of its own
            if el.classList.contains("kd-overlay"):
                const t = inlineText(el)
                if t:
                    push(t)
                return
            if el.matches(BLOCK_SEL) and (not el.parentElement.closest(BLOCK_SEL)):
                const bk = blockOf(el)
                if bk:
                    push(blockLine(bk))
                    return
            if el.hasAttribute("data-kd-tpl") and el.classList.contains("kd-tpl-block"):
                push(("{{" + el.getAttribute("data-kd-tpl")) + "}}")
                return
            if (el.classList.contains("kdx") and el.hasAttribute("data-kd-src")) and regex("^(DIV|P)$", "").test(tag):
                flush()
                el.getAttribute("data-kd-src").split("\n").forEach(lambda l: lines.push(l))
                return
            if el.classList.contains("kd-math") and (el.getAttribute("data-display") == "1"):
                push(("$$" + (el.getAttribute("data-tex") or "")) + "$$")
                return
            if el.hasAttribute("data-kd-media"):
                const cap = el.querySelector("figcaption")
                const target = el.getAttribute("data-kd-media")
                push(((("![" + (cap.textContent.trim() if (cap and (cap.textContent != target)) else "")) + "](") + target) + ")")
                return
            if el.classList.contains("kd-footnote-def"):
                const tagEl = el.querySelector(".kd-footnote-tag")
                const textEl = el.querySelector(".kd-footnote-text")
                push((("[^" + (tagEl.textContent.trim() if tagEl else slug(el.id.replace(regex("^fn-", ""), "")))) + "]: ") + (inlineText(textEl).trim() if textEl else ""))
                return
            if regex("^H[1-6]$", "").test(tag):
                const n = "#=" if el.classList.contains("mega-header") else "#".repeat(+tag[1])
                push(((("|".repeat(indentOf(el)) + alignOf(el)) + n) + " ") + kidsText(el).replace(regex("\\n+", "g"), " ").trim())
                return
            if (tag == "UL") or (tag == "OL"):
                @arrow
                def _cbjteo_36(li):
                    const t = Array.from(li.childNodes).filter(lambda c: not ((c.nodeType == 1) and (regex("^(UL|OL)$", "").test(c.tagName) or c.classList.contains("kd-tick")))).map(inlineText).join("").replace(regex("\\n+", "g"), " ").trim()
                    const box = ("[x] " if li.classList.contains("done") else "[ ] ") if li.classList.contains("kd-todo") else ""
                    if t:
                        push((((BL_MARK(el) if (el.tagName == "UL") else "*") + " ") + box) + t)
                Array.from(el.querySelectorAll("li")).forEach(_cbjteo_36)
                return
            if ((tag == "DIV") or (tag == "P")) and el.classList.contains("kd-subtext"):
                push((("|".repeat(indentOf(el)) + alignOf(el)) + "-# ") + kidsText(el).replace(regex("\\n+", "g"), " ").replace(regex("\\u200b", "g"), "").trim())
                return
            if tag == "BLOCKQUOTE":
                const sym = bqSym(el)
                const rows = kidsText(el).replace(regex("\\u200b", "g"), "").split("\n").map(lambda x: x.trim())
                while rows.length and (not rows[0]):
                    rows.shift()
                while rows.length and (not rows[rows.length - 1]):
                    rows.pop()
                if not rows.length:
                    rows.push("")
                rows.forEach(lambda row, k: push((("" if k else ("|".repeat(indentOf(el)) + alignOf(el))) + sym) + ((" " + row) if row else "")))
                return
            if tag == "TABLE":
                flush()
                const rows = Array.from(el.rows)
                if not rows.length:
                    return
                # a table written as @@table, or one with header rows further down (pipe tables can't say that), saves as @@table
                const headRows = rows.filter(lambda r: r.cells.length and Array.from(r.cells).every(lambda c: c.tagName == "TH"))
                if el.hasAttribute("data-kd-at") or headRows.some(lambda r: r != rows[0]):
                    lines.push(atTableText(el))
                    return
                const width = Math.max(*rows.map(lambda r: r.cells.length))
                const cellText = lambda c: Array.from(c.childNodes).map(inlineText).join("").replace(regex("\\s*\\n\\s*", "g"), " ").trim().replace(regex("\\|", "g"), "\\|") if c else ""
                const line = lambda r: ("| " + Array.from({"length": width}, lambda _, k: cellText(r.cells[k])).join(" | ")) + " |"
                const style = (regex("(?:^|\\s)rt-(?!table)([a-z]+)", "").exec(el.className) or [])[1]
                const sepLine = ("|" + " --- |".repeat(width)) + ((("{" + style) + "}") if (style and (style != "auto")) else "")
                const head = el.tHead.rows[0] if (el.tHead and el.tHead.rows.length) else (rows[0] if Array.from(rows[0].cells).every(lambda c: c.tagName == "TH") else None)
                if head:
                    lines.push(line(head))
                lines.push(sepLine)
                rows.filter(lambda r: r != head).forEach(lambda r: lines.push(line(r)))
                return
            if tag == "PRE":
                flush()
                lines.push("```" + (el.getAttribute("data-kd-info") or ""))
                el.textContent.replace(regex("\\n$", ""), "").split("\n").forEach(lambda l: lines.push(l))
                lines.push("```")
                return
            if tag == "HR":
                push("---")
                return
            if (tag == "DETAILS") and el.classList.contains("kd-foldout"):
                flush()
                const head = el.querySelector(":scope > summary")
                const body = el.querySelector(":scope > .kd-foldout-body")
                const title = Array.from(head.childNodes).map(inlineText).join("").replace(regex("\\u200b", "g"), "").replace(regex("\\s*\\n\\s*", "g"), " ").trim() if head else ""
                lines.push(((">-" if (el.getAttribute("data-kd-open") == "1") else ">+") + " ") + (title or "More"))
                if body:
                    htmlToText(body.innerHTML).replace(regex("\\n+$", ""), "").split("\n").forEach(lambda l: lines.push((" ".repeat((+el.getAttribute("data-kd-pad")) or 2) + l) if l else ""))
                return
            if BLOCK.test(tag):
                flush()
                const hasBlocks = Array.from(el.children).some(lambda c: ((BLOCK.test(c.tagName) or c.classList.contains("kd-math-display")) or c.hasAttribute("data-kd-media")) or c.classList.contains("bl-prog"))
                if hasBlocks:
                    Array.from(el.childNodes).forEach(walk)
                    flush()
                    return
                const ls = lineSpanOf(el)
                if ls:
                    lines.push((("" if regex("^[*+\\-.~=] $", "").test(LINE_SPANS[String(ls.className).trim()]) else ("|".repeat(indentOf(el)) + alignOf(el))) + LINE_SPANS[String(ls.className).trim()]) + kidsText(ls).replace(regex("\\n+", "g"), " ").trim())
                    return
                const t = kidsText(el).replace(regex("\\s+$", ""), "")
                if t.trim() == "":
                    lines.push("")
                else:
                    # (only a line that starts with typed words: a template or chip at the start is real Keydown)
                    const first = Array.from(el.childNodes).find(lambda n: not ((n.nodeType == 3) and (not n.nodeValue.trim())))
                    const typed = (not (not first)) and (first.nodeType == 3)
                    t.split("\n").forEach(lambda l, k: lines.push((("|".repeat(indentOf(el)) + alignOf(el)) + (plainLine(l.trim()) if (typed or (k > 0)) else l.trim())) if l.trim() else ""))
                return
            cur += inlineText(el)
        Array.from(box.childNodes).forEach(walk)
        flush()
        # Source mode shows every blank line the page has (two empty lines stay two); saved text keeps at most one
        if RAW_TEXT:
            return lines.join("\n").replace(regex("[ \\t]+$", ""), "")
        return lines.join("\n").replace(regex("\\n{3,}", "g"), "\n\n").replace(regex("^\\n+|\\s+$", "g"), "")
    # ---------- Files ----------
    def parseValue(v):
        v = String(v).trim()
        if regex("^\".*\"$", "").test(v):
            try:
                return JSON.parse(v)
            except Exception as e:
                return v.slice(1, -1).replace(regex("\\\\\"", "g"), "\"")
        if regex("^\\[.*\\]$", "").test(v):
            return v.slice(1, -1).split(",").map(lambda x: x.trim()).filter(Boolean)
        return v
    def parseTabs(text):
        marker = "\n---tabs---\n"
        idx = text.indexOf(marker)
        if idx == (-1):
            return {"html": text, "tabs": None}
        tabs = []
        cur = None
        @arrow
        def _cbjteo_37(ln):
            m = regex("^\\s*-\\s*name:\\s*(.*)\\s*$", "").exec(ln)
            if m:
                cur = {"name": "", "html": ""}
                tabs.push(cur)
                try:
                    cur.name = JSON.parse(m[1])
                except Exception as e:
                    cur.name = m[1]
                return
            m = regex("^\\s*html:\\s*(.*)\\s*$", "").exec(ln)
            if m and cur:
                try:
                    cur.html = JSON.parse(m[1])
                except Exception as e:
                    cur.html = m[1]
        text.substring(idx + marker.length).split("\n").forEach(_cbjteo_37)
        return {"html": text.substring(0, idx), "tabs": tabs if tabs.length else None}
    # Any .kd or .kn file: { meta, kind, body, tabs }
    def parse(fileText):
        text = String(fileText or "").replace(regex("^﻿", ""), "").replace(regex("\\r\\n", "g"), "\n")
        meta = {"infobox": {}}
        body = text
        m = regex("^---\\n([\\s\\S]*?)\\n---\\n?([\\s\\S]*)$", "").exec(text)
        if m:
            @arrow
            def _cbjteo_38(line):
                kv = regex("^([A-Za-z][\\w .-]*?):\\s?(.*)$", "").exec(line)
                if not kv:
                    return
                key = kv[1].trim()
                if key.startsWith("infobox."):
                    meta.infobox[key.slice(8)] = String(parseValue(kv[2]))
                else:
                    meta[key] = parseValue(kv[2])
            m[1].split("\n").forEach(_cbjteo_38)
            body = m[2]
        # the top of a file: {{size=a4}} {{orientation=landscape}} (and {{password=...}} for a locked page) instead of a YAML block
        hdr = False
        js(r"""{ let hm; body = body.replace(/^\n+/, ''); while ((hm = /^\{\{(size|orientation|password|plainheaders)=([^}\n]*)\}\}[ \t]*(?:\n|$)/.exec(body))) { hdr = true; const hv = hm[2].trim(); if (hm[1] === 'size') meta.page_size = hv; else if (hm[1] === 'orientation') meta.page_orientation = hv; else if (hm[1] === 'plainheaders') meta.plain_headers = /^(true|1|yes|on)$/i.test(hv); else meta.doc_password = hv; body = body.slice(hm[0].length).replace(/^\n+/, ''); } }""")
        keydown = ((hdr or (meta.format == "keydown-text")) or (((not (not meta.id)) and (not (not meta.type))) and (not meta.page_size))) or ((not m) and (not regex("<[a-z][\\s\\S]*>", "i").test(text)))
        if keydown:
            return {"meta": meta, "kind": "keydown", "body": body.trim(), "tabs": None}
        t = parseTabs(body.trim())
        return {"meta": meta, "kind": "html", "body": t.html.trim(), "tabs": t.tabs}
    isKeydownText = lambda fileText: parse(fileText).kind == "keydown"
    # OpenDB's index, for entry titles and media files (loaded once, only when needed)
    indexP = None
    def opendbIndex():
        if not indexP:
            indexP = fetch(OPENDB + "data/index.json").then(lambda r: r.json() if r.ok else {"entries": []}).catch(lambda: {"entries": []})
        return indexP
    # An OpenDB entry, ready for Writeout's or Bitbook's editor: title, summary, then the text!
    # Source mode: the whole page as Keydown text, exactly as typed (tags that never got formatted stay tags)
    def sourceOf(el):
        RAW_TEXT = True
        try:
            return htmlToText(el.innerHTML)
        finally:
            RAW_TEXT = False
    def toEditorHtml(fileText):
        doc = parse(fileText)
        needIndex = regex("\\[\\[|media:", "").test(doc.body)
        @arrow
        def _cbjteo_39(index):
            byId = new Map((index.entries or []).map(lambda e: [e.id, e]))
            @arrow
            def _cbjteo_40(id):
                const e = byId.get(id)
                return ((OPENDB + "data/") + e.file) if (e and e.file) else None
            opts = {"title": lambda id: (byId.get(id) or {}).title, "media": _cbjteo_40}
            meta = doc.meta
            keep = {}
            @arrow
            def _cbjteo_41(k):
                if not regex("^(format|app|exported_at)$", "").test(k):
                    keep[k] = meta[k]
            Object.keys(meta).forEach(_cbjteo_41)
            return (((((("<div class=\"kd-meta\" hidden data-kd-meta=\"" + esc(JSON.stringify(keep))) + "\"></div>") if ((Object.keys(keep).length > 1) or Object.keys(meta.infobox or {}).length) else "") + ((("<h1 class=\"header-1\" data-kd-title=\"1\">" + esc(meta.title)) + "</h1>") if meta.title else "")) + ((("<div data-kd-summary=\"1\"><em>" + esc(meta.summary)) + "</em></div><div><br></div>") if meta.summary else "")) + ((("<blockquote class=\"blockquote-list\" data-kd-abstract=\"1\">" + esc(meta.abstract)) + "</blockquote>") if meta.abstract else "")) + textToHtml(doc.body, opts)
        return (opendbIndex() if needIndex else Promise.resolve({"entries": []})).then(_cbjteo_39)
    # The other way: any .kd/.kn file as an OpenDB entry draft { title, summary, body, ...meta }
    clean = lambda t: String(t or "").replace(regex("[\\u200B\\u00A0]", "g"), " ").replace(regex("\\s+", "g"), " ").trim()
    def toEntry(fileText):
        doc = parse(fileText)
        if doc.kind == "keydown":
            return Object.assign({}, doc.meta, {"body": doc.body})
        parts = doc.tabs if (doc.tabs and (doc.tabs.length > 1)) else [{"name": "", "html": doc.tabs[0].html if doc.tabs else doc.body}]
        box = document.createElement("div")
        box.innerHTML = parts.map(lambda p: ((("<h2>" + esc(p.name)) + "</h2>") if (p.name and (parts.length > 1)) else "") + p.html).join("")
        entry = {}
        metaEl = box.querySelector(".kd-meta[data-kd-meta]")
        if metaEl:
            try:
                entry = JSON.parse(metaEl.getAttribute("data-kd-meta")) or {}
            except Exception as e:
                entry = {}
            metaEl.remove()
        titleEl = box.querySelector("[data-kd-title]") or (box.firstElementChild if (box.firstElementChild and regex("^H1$", "").test(box.firstElementChild.tagName)) else None)
        if titleEl:
            entry.title = clean(titleEl.textContent)
            titleEl.remove()
        sumEl = box.querySelector("[data-kd-summary]")
        if sumEl:
            entry.summary = clean(sumEl.textContent)
            const gap = sumEl.nextElementSibling
            sumEl.remove()
            if ((gap and (gap.tagName == "DIV")) and (not gap.textContent.trim())) and (not gap.querySelector("img")):
                gap.remove()
        absEl = box.querySelector("[data-kd-abstract]")
        if absEl:
            entry.abstract = clean(absEl.textContent)
            absEl.remove()
        if (not entry.summary) and doc.meta.note_info:
            entry.summary = String(doc.meta.note_info).split("\n")[0].slice(0, 300)
        entry.body = htmlToText(box.innerHTML)
        return entry
    # ---------- Writeout + Bitbook files, written as Keydown text ----------
    # A file is a short front matter (format: "keydown-text", page size, ...) and then the document as Keydown text!
    # Each extra tab starts with a ::tab{name="Notes"} line. Loading turns the text back into formatting.
    TAB_LINE = regex("^::tab\\{name=\"((?:[^\"\\\\]|\\\\.)*)\"\\}$", "")
    # the app's own settings (everything else in a front matter is an OpenDB entry's details)
    OWN_KEYS = regex("^(format|app|exported_at|page_size|page_orientation|doc_password|plain_headers|note_info|infobox)$", "")
    # An OpenDB entry opened in the editor keeps its title, summary, abstract and details (infobox, tags...) in hidden
    # markers: they go back into the front matter, so the entry saves and opens as itself!
    def entryHead(html, meta):
        if not regex("data-kd-(meta|title|summary|abstract)", "").test(html):
            return html
        box = document.createElement("div")
        box.innerHTML = html
        metaEl = box.querySelector(".kd-meta[data-kd-meta]")
        if metaEl:
            try:
                const m = JSON.parse(metaEl.getAttribute("data-kd-meta")) or {}
                @arrow
                def _cbjteo_42(k):
                    if ((not OWN_KEYS.test(k)) or (k == "infobox")) and (not (k in meta)):
                        meta[k] = m[k]
                Object.keys(m).forEach(_cbjteo_42)
            except Exception as e:
                pass
            metaEl.remove()
        t = box.querySelector("[data-kd-title]")
        if t:
            meta.title = clean(t.textContent)
            t.remove()
        su = box.querySelector("[data-kd-summary]")
        if su:
            meta.summary = clean(su.textContent)
            const gap = su.nextElementSibling
            su.remove()
            if ((gap and (gap.tagName == "DIV")) and (not gap.textContent.trim())) and (not gap.querySelector("img")):
                gap.remove()
        ab = box.querySelector("[data-kd-abstract]")
        if ab:
            meta.abstract = clean(ab.textContent)
            ab.remove()
        return box.innerHTML
    # the front matter's lines: "quoted" text, [lists] and infobox.Name lines
    def metaLines(meta):
        out = ""
        @arrow
        def _cbjteo_43(k):
            v = meta[k]
            if ((((v == undefined) or (v is null)) or (v == "")) or (not regex("^[A-Za-z][\\w .-]*$", "").test(k))) or (k == "format"):
                return
            if (k == "infobox") and ((typeof(v)) == "object"):
                @arrow
                def _cbjteo_44(n):
                    if regex("^[^:\\n]+$", "").test(n) and (v[n] != ""):
                        out += ((("infobox." + n) + ": ") + JSON.stringify(String(v[n]))) + "\n"
                Object.keys(v).forEach(_cbjteo_44)
                return
            if Array.isArray(v):
                out += ((k + ": [") + v.map(lambda x: String(x).replace(regex("[,[\\]\\n]", "g"), " ").trim()).join(", ")) + "]\n"
                return
            if (typeof(v)) == "object":
                return
            out += ((k + ": ") + JSON.stringify(String(v))) + "\n"
        Object.keys(meta or {}).forEach(_cbjteo_43)
        return out
    def toFileText(meta, tabs):
        meta = Object.assign({}, meta or {})
        list = (tabs or []).filter(Boolean).map(lambda t, i: Object.assign({}, t, {"html": entryHead(t.html or "", meta)}) if (i == 0) else t)
        # no YAML block any more: only an OpenDB entry's own details (title, summary, infobox...) keep one;
        # the page size and orientation sit at the top as {{size=...}} and {{orientation=...}}
        extras = {}
        @arrow
        def _cbjteo_45(k):
            if (not OWN_KEYS.test(k)) or (k == "infobox"):
                extras[k] = meta[k]
        Object.keys(meta).forEach(_cbjteo_45)
        extraYaml = metaLines(extras)
        head = (("---\nformat: \"keydown-text\"\n" + extraYaml) + "---\n\n") if extraYaml else ""
        plainOn = (meta.plain_headers == True) or regex("^(true|1|yes|on)$", "i").test(String(meta.plain_headers or ""))
        if (meta.page_size or meta.page_orientation) or plainOn:
            head += (((((("{{size=" + (meta.page_size or "a4")) + "}}\n{{orientation=") + (meta.page_orientation or "portrait")) + "}}\n") + ("{{plainheaders=true}}\n" if plainOn else "")) + ((("{{password=" + meta.doc_password) + "}}\n") if meta.doc_password else "")) + "\n"
        elif not extraYaml:
            head = ""
        if list.length <= 1:
            return (head + htmlToText(list[0].html if list[0] else "")) + "\n"
        return (head + list.map(lambda t: (("::tab{name=" + JSON.stringify(String(t.name or "Tab"))) + "}\n") + htmlToText(t.html or "")).join("\n\n")) + "\n"
    # The other way: { meta, tabs: [{ name, html }] }, ready for the editor (firstName names a file without tabs)
    def fromFileText(fileText, firstName):
        doc = parse(fileText)
        parts = []
        cur = None
        @arrow
        def _cbjteo_46(ln):
            m = TAB_LINE.exec(ln.trim())
            if m:
                let name = m[1]
                try:
                    name = JSON.parse(("\"" + m[1]) + "\"")
                except Exception as e:
                    pass
                cur = {"name": name, "lines": []}
                parts.push(cur)
                return
            if not cur:
                cur = {"name": firstName or "Main", "lines": []}
                parts.push(cur)
            cur.lines.push(ln)
        doc.body.split("\n").forEach(_cbjteo_46)
        # (text before the first ::tab line is only kept when there is some)
        if (((parts.length > 1) and (parts[0].name == (firstName or "Main"))) and (not TAB_LINE.test(doc.body.split("\n")[0].trim()))) and (not parts[0].lines.join("").trim()):
            parts.shift()
        if not parts.length:
            parts.push({"name": firstName or "Main", "lines": []})
        needIndex = regex("\\[\\[|media:", "").test(doc.body)
        @arrow
        def _cbjteo_47(index):
            byId = new Map((index.entries or []).map(lambda e: [e.id, e]))
            @arrow
            def _cbjteo_48(id):
                const e = byId.get(id)
                return ((OPENDB + "data/") + e.file) if (e and e.file) else None
            opts = {"title": lambda id: (byId.get(id) or {}).title, "media": _cbjteo_48}
            # an OpenDB entry's title, summary and details come back at the top, like when it was first opened
            meta = doc.meta
            keep = {}
            @arrow
            def _cbjteo_49(k):
                if not OWN_KEYS.test(k):
                    keep[k] = meta[k]
            Object.keys(meta).forEach(_cbjteo_49)
            if Object.keys(meta.infobox or {}).length:
                keep.infobox = meta.infobox
            top = ((((("<div class=\"kd-meta\" hidden data-kd-meta=\"" + esc(JSON.stringify(keep))) + "\"></div>") if Object.keys(keep).length else "") + ((("<h1 class=\"header-1\" data-kd-title=\"1\">" + esc(meta.title)) + "</h1>") if meta.title else "")) + ((("<div data-kd-summary=\"1\"><em>" + esc(meta.summary)) + "</em></div><div><br></div>") if meta.summary else "")) + ((("<blockquote class=\"blockquote-list\" data-kd-abstract=\"1\">" + esc(meta.abstract)) + "</blockquote>") if meta.abstract else "")
            return {"meta": meta, "tabs": parts.map(lambda p, i: {"name": p.name, "html": (top if (i == 0) else "") + textToHtml(p.lines.join("\n").replace(regex("^\\n+|\\n+$", "g"), ""), opts)})}
        return (opendbIndex() if needIndex else Promise.resolve({"entries": []})).then(_cbjteo_47)
    # ---------- Enter at the end of a line: every Keydown tag on it becomes its formatting, in place ----------
    LINE_BLOCK = regex("^(DETAILS|SUMMARY|DIV|P|LI|H1|H2|H3|H4|H5|H6|BLOCKQUOTE|PRE|UL|OL|TABLE|FIGURE)$", "")
    SKIP = "code, pre, a, .kd-math, .kd-tpl, [contenteditable=\"false\"]"
    # ``` fences: a line that starts with ``` opens one and the next such line closes it; nothing on those lines
    # or between them is ever formatted, even many lines apart! (```like this``` on one line just covers itself)
    # the document's lines, in order: { nodes (its text pieces), text, key (the block it sits in) }
    def docLines(root):
        lines = []
        line = None
        key = None
        broke = True
        w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT)
        cfor let n = w.nextNode(); n; n = w.nextNode():
            if n.nodeType == 1:
                if (n.tagName == "BR") or regex("^(TD|TH)$", "").test(n.tagName):
                    broke = True
                continue
            let b = n.parentElement
            while ((b and (b != root)) and (not LINE_BLOCK.test(b.tagName))) and (not regex("^(TD|TH)$", "").test(b.tagName)):
                b = b.parentElement
            if (broke or (b != key)) or (not line):
                line = {"nodes": [], "text": "", "key": b}
                lines.push(line)
            key = b
            broke = False
            line.nodes.push(n)
        @arrow
        def _cbjteo_50(ln):
            ln.text = ln.nodes.map(lambda n: n.nodeValue).join("").replace(regex("\\u200B", "g"), "").replace(regex("\\u00A0", "g"), " ")
        lines.forEach(_cbjteo_50)
        return lines
    # A line with an odd number of ``` opens (or closes) a fence: a lone ```, or one that ends in it like @@program=```
    def fencedTexts(root):
        out = new Set()
        open = False
        @arrow
        def _cbjteo_51(ln):
            t = ln.text.trim()
            odd = ((t.split("```").length - 1) % 2) == 1
            if (open or odd) or regex("^```", "").test(t):
                ln.nodes.forEach(lambda n: out.add(n))
            if odd:
                open = not open
        docLines(root).forEach(_cbjteo_51)
        return out
    # Enter on the closing ``` of a typed-out program (@@program="..."=``` ... ```) turns it into the Program block!
    PROGRAM_OPEN = regex("^@@program(?:=\"((?:[^\"\\\\]|\\\\.)*)\")?=```$", "")
    def programAt(canvas, nodes):
        lines = docLines(canvas)
        at = lines.findIndex(lambda ln: ln.nodes.some(lambda n: nodes.some(lambda x: (x == n) or ((x.nodeType == 1) and x.contains(n)))))
        if (at < 1) or (lines[at].text.trim() != "```"):
            return False
        start = -1
        cfor let k = at - 1; k >= 0; k -= 1:
            const t = lines[k].text.trim()
            if PROGRAM_OPEN.test(t):
                start = k
                break
            if regex("```", "").test(t):
                return False
        if start < 0:
            return False
        # the code, with each line's indent (spaces, or the editor's own indent steps) kept
        @arrow
        def _cbjteo_52(ln):
            blk = ln.key if (ln.key and (ln.key != canvas)) else None
            steps = Math.round((parseFloat(blk.style.textIndent or blk.style.marginLeft) or 0) / 2.5) if blk else 0
            return "    ".repeat(steps) + ln.text.replace(regex("\\s+$", ""), "")
        body = lines.slice(start + 1, at).map(_cbjteo_52)
        m = PROGRAM_OPEN.exec(lines[start].text.trim())
        html = skillHtml("program", parseParams((m[1] or "").replace(regex("\\\\\"", "g"), "\"")), body.join("\n"))
        if not html:
            return False
        @arrow
        def _cbjteo_53(n):
            while n and (n.parentNode != canvas):
                n = n.parentNode
            return n
        topOf = _cbjteo_53
        first = topOf(lines[start].nodes[0])
        last = topOf(lines[at].nodes[lines[at].nodes.length - 1])
        r = document.createRange()
        whole = ((((((first and last) and (first.nodeType == 1)) and (last.nodeType == 1)) and LINE_BLOCK.test(first.tagName)) and LINE_BLOCK.test(last.tagName)) and (not first.contains(lines[at].nodes[0]))) and (not last.contains(lines[start].nodes[0]))
        editable = (canvas.getAttribute("contenteditable") == "false") or (not (not canvas.querySelector(":scope > [contenteditable=\"true\"]")))
        holder = document.createElement("div")
        if editable:
            holder.setAttribute("contenteditable", "true")
        holder.innerHTML = html
        if whole:
            r.setStartBefore(first)
            r.setEndAfter(last)
        else:
            r.setStart(lines[start].nodes[0], 0)
            const z = lines[at].nodes[lines[at].nodes.length - 1]
            r.setEnd(z, z.nodeValue.length)
        r.deleteContents()
        r.insertNode(holder)
        next = document.createElement("div")
        if editable:
            next.setAttribute("contenteditable", "true")
        next.appendChild(document.createTextNode("​"))
        holder.after(next)
        sel = window.getSelection()
        c2 = document.createRange()
        c2.setStart(next.firstChild, 1)
        c2.collapse(True)
        sel.removeAllRanges()
        sel.addRange(c2)
        try:
            next.focus({"preventScroll": True})
            sel.removeAllRanges()
            sel.addRange(c2)
        except Exception as e:
            pass
        try:
            if window.BitLang and window.BitLang.hydrate:
                window.BitLang.hydrate(holder)
        except Exception as e:
            pass
        return "line"
    # ---------- A display equation typed over several lines ----------
    # "$$a = b \\" Enter "c = d$$": Enter on the line that closes it (or Re-format) turns the whole run into one centered
    # equation, with the lines between kept as typed (LaTeX line breaks and all)!
    dollars = lambda t: (String(t).match(regex("\\$\\$", "g")) or []).length
    MATH_MAX = 400
    # the line (index) where the equation closed by line "at" was opened, or -1
    def mathStart(lines, at):
        t = lines[at].text.trim()
        if (not regex("\\$\\$$", "").test(t)) or (dollars(t) != 1):
            return -1
        cfor let k = at - 1; (k >= 0) and ((at - k) <= MATH_MAX); k -= 1:
            const s = lines[k].text.trim()
            const c = dollars(s)
            if (c == 1) and regex("^\\$\\$", "").test(s):
                return k
            if c > 0:
                return -1
        return -1
    mathTex = lambda lines, start, at: lines.slice(start, at + 1).map(lambda ln: ln.text.replace(regex("\\s+$", ""), "")).join("\n").trim().replace(regex("^\\$\\$", ""), "").replace(regex("\\$\\$$", ""), "").trim()
    # swaps lines start..at for some html (the same swap the typed-out Program block uses)
    def replaceLineRange(canvas, lines, start, at, html):
        @arrow
        def _cbjteo_54(n):
            while n and (n.parentNode != canvas):
                n = n.parentNode
            return n
        topOf = _cbjteo_54
        first = topOf(lines[start].nodes[0])
        last = topOf(lines[at].nodes[lines[at].nodes.length - 1])
        whole = ((((((first and last) and (first.nodeType == 1)) and (last.nodeType == 1)) and LINE_BLOCK.test(first.tagName)) and LINE_BLOCK.test(last.tagName)) and (not first.contains(lines[at].nodes[0]))) and (not last.contains(lines[start].nodes[0]))
        editable = (canvas.getAttribute("contenteditable") == "false") or (not (not canvas.querySelector(":scope > [contenteditable=\"true\"]")))
        holder = document.createElement("div")
        if editable:
            holder.setAttribute("contenteditable", "true")
        holder.innerHTML = html
        r = document.createRange()
        if whole:
            r.setStartBefore(first)
            r.setEndAfter(last)
        else:
            r.setStart(lines[start].nodes[0], 0)
            const z = lines[at].nodes[lines[at].nodes.length - 1]
            r.setEnd(z, z.nodeValue.length)
        r.deleteContents()
        r.insertNode(holder)
        return {"holder": holder, "editable": editable}
    lineIdx = lambda lines, nodes: lines.findIndex(lambda ln: ln.nodes.some(lambda n: nodes.some(lambda x: (x == n) or ((x.nodeType == 1) and x.contains(n)))))
    # is line "at" in the middle of (or the start of) an equation that is still open? Then Enter must not format it
    def inOpenMath(lines, at):
        open = False
        cfor let k = 0; k < at; k += 1:
            if (dollars(lines[k].text) % 2) == 1:
                open = not open
        c = dollars(lines[at].text)
        return ((c % 2) == 0) if open else ((c % 2) == 1)
    def mathAt(canvas, nodes):
        lines = docLines(canvas)
        at = lineIdx(lines, nodes)
        if at < 1:
            return False
        start = mathStart(lines, at)
        if start < 0:
            return False
        tex = mathTex(lines, start, at)
        if not tex:
            return False
        put = replaceLineRange(canvas, lines, start, at, mathHtml(tex, True))
        next = document.createElement("div")
        if put.editable:
            next.setAttribute("contenteditable", "true")
        next.appendChild(document.createTextNode("​"))
        put.holder.after(next)
        sel = window.getSelection()
        c2 = document.createRange()
        c2.setStart(next.firstChild, 1)
        c2.collapse(True)
        sel.removeAllRanges()
        sel.addRange(c2)
        try:
            next.focus({"preventScroll": True})
            sel.removeAllRanges()
            sel.addRange(c2)
        except Exception as e:
            pass
        return "line"
    # Re-format: every multi-line equation on the page
    def mergeMathLines(root):
        n = 0
        # the shape Un-format leaves: one block holding "$ ... (newline) ... $" in a single piece of text
        js(r"""{
            const fenced0 = fencedTexts(root);
            Array.from(root.querySelectorAll('div, p')).forEach((b) => {
                if (!b.isConnected || b.children.length || b.closest('pre, code, .kd-math, .kd-tpl, figure')) return;
                const t = b.textContent.replace(/\u200B/g, '');
                const m = /^\s*\$\$([\s\S]+)\$\$\s*$/.exec(t);
                if (!m || dollars(t) !== 2 || !/\n/.test(m[1]) || !m[1].trim()) return;
                if (Array.from(b.childNodes).some((x) => fenced0.has(x))) return;
                const tpl = document.createElement('template');
                tpl.innerHTML = mathHtml(m[1].trim(), true);
                b.replaceWith(tpl.content);
                n++;
            });
        }""")
        cfor let guard = 0; guard < 300; guard += 1:
            const lines = docLines(root)
            const fenced = fencedTexts(root)
            const skip = lambda ln: ln.nodes.some(lambda x: fenced.has(x) or (x.parentElement and x.parentElement.closest("pre, code, .kd-math, .kd-tpl, figure")))
            let found = None
            cfor let k = 1; (k < lines.length) and (not found); k += 1:
                if skip(lines[k]):
                    continue
                const s = mathStart(lines, k)
                if (s >= 0) and (not lines.slice(s, k + 1).some(skip)):
                    found = [s, k]
            if not found:
                break
            const tex = mathTex(lines, found[0], found[1])
            if not tex:
                break
            replaceLineRange(root, lines, found[0], found[1], mathHtml(tex, True))
            n += 1
        return n
    def inFence(node, root):
        set = fencedTexts(root)
        if node.nodeType == 3:
            return set.has(node)
        w = document.createTreeWalker(node, NodeFilter.SHOW_TEXT)
        cfor let t = w.nextNode(); t; t = w.nextNode():
            if set.has(t):
                return True
        return False
    def formatLine(canvas):
        sel = window.getSelection()
        if (((not canvas) or (not sel)) or (not sel.rangeCount)) or (not sel.isCollapsed):
            return False
        r = sel.getRangeAt(0)
        if not canvas.contains(r.startContainer):
            return False
        # the line: the block around the caret, or (text sitting right in the canvas) the run of inline nodes around it
        block = r.startContainer if (r.startContainer.nodeType == 1) else r.startContainer.parentElement
        # (a table cell is a line of its own: its tags format on their own, and never the whole table at once)
        while ((block and (block != canvas)) and (not LINE_BLOCK.test(block.tagName))) and (not regex("^(TD|TH)$", "").test(block.tagName)):
            block = block.parentElement
        if not block:
            return False
        cell = regex("^(TD|TH)$", "").test(block.tagName)
        let nodes
        if block == canvas:
            # (the caret can sit right in the canvas, between its lines: then the line is the node just before it)
            let top = (canvas.childNodes[r.startOffset - 1] or canvas.childNodes[r.startOffset]) if (r.startContainer == canvas) else r.startContainer
            while top and (top.parentNode != canvas):
                top = top.parentNode
            if not top:
                return False
            const inline = lambda n: (n and (not ((n.nodeType == 1) and ((n.tagName == "BR") or LINE_BLOCK.test(n.tagName))))) and (not ((n.nodeType == 3) and regex("\\n", "").test(n.nodeValue)))
            let first = top
            let last = top
            while inline(first.previousSibling):
                first = first.previousSibling
            while inline(last.nextSibling):
                last = last.nextSibling
            nodes = []
            cfor let n = first; n; n = n.nextSibling:
                nodes.push(n)
                if n == last:
                    break
        else:
            nodes = Array.from(block.childNodes)
        if not nodes.length:
            return False
        # the closing ``` of a typed-out program: it becomes the Program block
        js(r"""{ const prog = programAt(canvas, nodes); if (prog) return prog; }""")
        # inside a ``` fence (or on its ``` lines): Enter is just Enter, nothing gets formatted
        js(r"""{
            const fenced = fencedTexts(canvas);
            const inside = (n) => (n.nodeType === 3 ? fenced.has(n) : Array.from(n.childNodes).some(inside));
            if (nodes.some(inside)) return false;
        }""")
        # only at the END of the line (an Enter in the middle just splits it, like always); a table cell is small,
        # so Enter anywhere in it formats the whole cell
        rest = document.createRange()
        rest.setStart(r.startContainer, r.startOffset)
        rest.setEndAfter(nodes[nodes.length - 1])
        if (not cell) and (rest.toString().replace(regex("[\\s\\u200B\\u00A0]", "g"), "") != ""):
            return False
        # a display equation typed over several lines: the closing $$ turns them all into one; lines in the middle stay as typed
        js(r"""{
            const mLines = docLines(canvas), mAt = lineIdx(mLines, nodes);
            if (mAt >= 0 && mLines[mAt].text.indexOf('$$') >= 0 || (mAt > 0 && inOpenMath(mLines, mAt))) {
                const done = mathAt(canvas, nodes);
                if (done) return done;
                if (inOpenMath(mLines, mAt)) return false;
            }
        }""")
        # the line itself first: "# Title", "* item", "> quote", ::block{...}, $math$... becomes what it says
        lineEl2 = None
        runText = nodes.map(lambda n: n.textContent).join("").replace(regex("\\u200B", "g"), "")
        if regex("^\\s*((?:#{1,6}|#=)\\s+\\S|[*+\\-.~=]\\s+\\S|>\\s+\\S|(?:!>|\\?>|>>|%>|\\*>|\\+>|->|=>|~>|\\$>|#>|\\^>|@>|&>)\\s+\\S|-#\\s+\\S|::[a-z]+|\\$\\$|\\[\\^[^\\]]+\\]:|\\{\\{|!\\[)", "").test(runText) and (not isProtected(block, canvas)):
            if block == canvas:
                # text sitting right in the canvas gets a line of its own first
                const d = document.createElement("div")
                nodes[0].before(d)
                nodes.forEach(lambda n: d.appendChild(n))
                block = d
            if regex("^(DIV|P)$", "").test(block.tagName):
                lineEl2 = lineToBlock(block)
                if lineEl2:
                    block = lineEl2
                    nodes = Array.from(lineEl2.childNodes)
        texts = []
        @arrow
        def _cbjteo_55(n):
            if n.nodeType == 3:
                texts.push(n)
            elif (n.nodeType == 1) and (not n.matches(SKIP)):
                const w = document.createTreeWalker(n, NodeFilter.SHOW_TEXT)
                # (look for code, links and widgets only up to the line: the page itself is contenteditable=false too)
                @arrow
                def _cbjteo_56(t):
                    cfor let e = t.parentElement; (e and (e != block)) and (e != canvas); e = e.parentElement:
                        if e.matches(SKIP):
                            return True
                    return False
                const skipped = _cbjteo_56
                cfor let t = w.nextNode(); t; t = w.nextNode():
                    if not skipped(t):
                        texts.push(t)
        nodes.forEach(_cbjteo_55)
        changed = False
        @arrow
        def _cbjteo_57(t):
            text = t.nodeValue
            if not regex("[#*=~`&$[{!@%^+:;\\\\]", "").test(text):
                return
            html = inline(text, {"notes": {}})
            if html == esc(text):
                return
            tpl = document.createElement("template")
            tpl.innerHTML = html
            t.parentNode.replaceChild(tpl.content, t)
            changed = True
        texts.forEach(_cbjteo_57)
        # tags cut apart by spans ("*#TU(" in one piece, "tensor product)*" in another): the whole line, in one go
        if ((((not lineEl2) and (block != canvas)) and (not cell)) and regex("^(DIV|P|LI|H[1-6]|BLOCKQUOTE)$", "").test(block.tagName)) and rebuildLine(block, canvas, fencedTexts(canvas)):
            changed = True
        if (not changed) and (not lineEl2):
            return False
        # the caret goes after the line's last piece (outside any new chip), ready for the new line;
        # a whole block (a panel, a picture, centered math) gets the caret right after it
        whole = lineEl2 and ((lineEl2.matches(BLOCK_SEL) or lineEl2.matches(".kd-math, figure, .kd-tpl")) or lineEl2.querySelector(".kd-footnote-def"))
        if whole:
            # a whole block gets a fresh line right below it, with the caret in it (the Enter is already done)
            const next = document.createElement("div")
            if canvas.getAttribute("contenteditable") == "false":
                next.setAttribute("contenteditable", "true")
            next.appendChild(document.createTextNode("​"))
            lineEl2.after(next)
            const c2 = document.createRange()
            c2.setStart(next.firstChild, 1)
            c2.collapse(True)
            sel.removeAllRanges()
            sel.addRange(c2)
            try:
                next.focus({"preventScroll": True})
                sel.removeAllRanges()
                sel.addRange(c2)
            except Exception as e:
                pass
            return "line"
        lastNode = lineEl2 if whole else ((nodes.filter(lambda n: n.isConnected).pop() or None) if (block == canvas) else block.lastChild)
        holder = document.createTextNode("​" if (lastNode and (lastNode.nodeType == 1)) else "")
        if lastNode and lastNode.parentNode:
            lastNode.parentNode.insertBefore(holder, lastNode.nextSibling)
        else:
            block.appendChild(holder)
        caret = document.createRange()
        caret.setStart(holder, holder.nodeValue.length)
        caret.collapse(True)
        sel.removeAllRanges()
        sel.addRange(caret)
        # (in a cell the Enter is used up by formatting: no new line inside the cell)
        return "line" if cell else True
    # ::name{your text}: every block takes your own text (| splits a title from its text, or one line from the next)!
    KD_BLOCK_BOXES = {"aqua": ["", "🌊 Aqua notes..."], "emerald": ["aqua-emerald-box", "🌿 Eco logs..."], "amber": ["aqua-amber-box", "☀️ Highlights..."], "crimson": ["aqua-crimson-box", "🚨 Urgent tasks..."], "amethyst": ["aqua-amethyst-box", "🔮 Creative drafts..."]}
    KD_BLOCK_PANELS = {"gsky": ["panel-sky", "🔹 SKY COMPONENT", "Sky log notes..."], "gemerald": ["panel-emerald", "🌿 ECO COMPONENT", "Organic project logs..."], "gamber": ["panel-amber", "☀️ AMBER MATRIX", "Highlights..."], "gcrimson": ["panel-crimson", "🚨 ALERT MANIFEST", "Urgent warnings..."]}
    # ::divider{style} or ::divider{style|Title}: the original aqua strip and twelve more styles, each can carry a title
    BQ_STYLES = [["!>", "neon"], ["?>", "glass"], [">>", "pull"], ["%>", "gradient"], ["*>", "marker"], ["+>", "green"], ["->", "red"], ["=>", "dashed"], ["~>", "whisper"], ["$>", "paper"], ["#>", "terminal"], ["^>", "ribbon"], ["@>", "bubble"], ["&>", "card"]]
    # a line of a quote: its symbol, then (usually) its words (a symbol alone is a blank line inside the quote)
    BQ_LINE = regex("^(!>|\\?>|>>|%>|\\*>|\\+>|->|=>|~>|\\$>|#>|\\^>|@>|&>|>)(?:\\s+(.*))?$", "")
    BQ_BY_SYM = {}
    BQ_BY_NAME = {}
    @arrow
    def _cbjteo_58(q):
        BQ_BY_SYM[q[0]] = q[1]
        BQ_BY_NAME[q[1]] = q[0]
    BQ_STYLES.forEach(_cbjteo_58)
    @arrow
    def _cbjteo_59(el):
        c = Array.from(el.classList or []).find(lambda k: regex("^kd-bq-", "").test(k))
        return (c and BQ_BY_NAME[c.slice(6)]) or ">"
    bqSym = _cbjteo_59
    KD_DIVIDERS = ["aqua", "poolside", "dual", "notched", "wavy", "dotted", "dashed", "zigzag", "glow", "ruler", "stitched", "bubbles", "scallop", "neon", "arrows", "fade", "swallow", "triple", "stepped", "crest", "ticket", "gel", "glass", "rim"]
    # *sp(text) spoilers: a click shows or hides the words (the state is a data attribute, so saved text stays *sp(text))
    if ((typeof(document)) != "undefined") and (not window.__kdSpoilerClick):
        window.__kdSpoilerClick = True
        @arrow
        def _cbjteo_60(e):
            fl = (e.target and e.target.closest) and e.target.closest(".kd-fill[data-answer]")
            if fl:
                if fl.hasAttribute("data-open"):
                    fl.removeAttribute("data-open")
                else:
                    fl.setAttribute("data-open", "1")
            sp = (e.target and e.target.closest) and e.target.closest(".kd-spoiler")
            if sp:
                if sp.hasAttribute("data-open"):
                    sp.removeAttribute("data-open")
                else:
                    sp.setAttribute("data-open", "1")
        document.addEventListener("click", _cbjteo_60)
    KD_DIVIDER_COLORS = ["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "slate", "white", "fog", "black"]
    def kdDividerHtml(style, label, fmt, color):
        style = String(style or "").trim().toLowerCase()
        named = KD_DIVIDERS.includes(style)
        label = String(label or "").trim()
        color = String(color or "").trim().toLowerCase()
        if not named:
            style = "aqua"
        # a color only goes with a style that was named (::divider{wavy||red}, ::divider{poolside|Title|blue})
        cc = (" kd-div-c-" + color) if (named and KD_DIVIDER_COLORS.includes(color)) else ""
        if ((style == "aqua") and (not label)) and (not cc):
            return "<div class=\"aero-liquid-divider\"></div>"
        line = "<i class=\"kd-div-line\"></i>"
        return ((((("<div class=\"kd-div kd-div-" + style) + cc) + (" kd-div-labeled" if label else "")) + "\" contenteditable=\"false\">") + (((((line + "<span class=\"kd-div-label\">") + fmt(label)) + "</span>") + line) if label else line)) + "</div>"
    def kdBlockMarkup(name, data, fmt):
        parts = [] if ((data == undefined) or (data is null)) else String(data).split("|")
        f = lambda i, dflt: fmt(parts[i].trim() if ((parts[i] != undefined) and (parts[i].trim() != "")) else dflt)
        lines = lambda dflt: (parts if parts.length else dflt).map(lambda t: t.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")).join("\n")
        if KD_BLOCK_BOXES[name]:
            return ((("<div class=\"aqua-aero-box" + ((" " + KD_BLOCK_BOXES[name][0]) if KD_BLOCK_BOXES[name][0] else "")) + "\"><div class=\"aqua-box-content\">") + f(0, KD_BLOCK_BOXES[name][1])) + "</div></div>"
        if KD_BLOCK_PANELS[name]:
            return ((((("<div class=\"aero-glass-panel " + KD_BLOCK_PANELS[name][0]) + "\"><div class=\"glass-panel-header\"><span>") + f(0, KD_BLOCK_PANELS[name][1])) + "</span></div><p class=\"glass-panel-content\">") + f(1, KD_BLOCK_PANELS[name][2])) + "</p></div>"
        switch name:
            case "glass":
                return ("<div class=\"aero-glass-block\">" + f(0, "Glass Header")) + "</div>"
            case "bubble":
                return ("<span class=\"aqua-bubble-text\">" + f(0, "Liquid Stream")) + "</span>"
            case "alert":
                return ("<div class=\"tactile-alert-plate\"><div class=\"alert-icon-orb\">!</div> " + f(0, "⚠️ CRITICAL WARNING SYSTEM INITIALIZED")) + "</div>"
            case "media":
                return ("<div class=\"media-track-wrap\"><span class=\"media-track-text\">" + f(0, "NOW PLAYING: Track_Audio_Stream.wav")) + "</span><div class=\"media-control-orb\"></div></div>"
            case "foldout":
                return ((("<div class=\"aero-foldout-panel\"><div class=\"foldout-panel-header\"><div class=\"foldout-arrow-orb\">▲</div><div class=\"foldout-panel-title-input\">" + f(0, "TITLE")) + "</div></div><div class=\"foldout-panel-content\"><p>") + f(1, "TEXT")) + "</p></div></div>"
            case "divider":
                return kdDividerHtml(parts[0], parts[1], fmt, parts[2])
            case "blank":
                js(r"""{
                let st = (parts[0] || '').trim().toLowerCase(), rows = parts[1];
                if (/^\d+$/.test(st)) { rows = st; st = 'box'; }
                if (['box', 'dashed', 'lines', 'grid', 'dots'].indexOf(st) === -1) st = 'box';
                const n = Math.max(1, Math.min(40, parseInt(rows, 10) || 4)), lab = (parts[2] || '').trim();
                return '<div class="kd-blank kd-blank-' + st + '" style="--kd-rows:' + n + '" data-rows="' + n + '" contenteditable="false">' + (lab ? '<span class="kd-blank-label">' + fmt(lab) + '</span>' : '') + '</div>';
            }""")
            case "pagenumbers":
                js(r"""{
                const FM = { none: 'No page numbers (front matter)', arabic: 'Numbers (1, 2, 3)', roman: 'Roman numerals (i, ii, iii)', 'upper-roman': 'Roman numerals (I, II, III)', alpha: 'Latin letters (a, b, c)', 'upper-alpha': 'Latin letters (A, B, C)', greek: 'Greek letters (α, β, γ)', 'upper-greek': 'Greek letters (Α, Β, Γ)' };
                let fm = (parts[0] || '').trim().toLowerCase();
                if (!FM[fm]) fm = 'arabic';
                const n = Math.max(1, Math.min(9999, parseInt(parts[1], 10) || 1));
                return '<div class="kd-pagenums" contenteditable="false" data-fmt="' + fm + '" data-start="' + n + '" title="Page numbers change from the page this sits on (it does not print)"><span>Page numbers: ' + FM[fm] + (fm !== 'none' ? ', starting at ' + n : '') + '</span></div>';
            }""")
            case "pagebreak":
                return "<div class=\"kd-pagebreak\" contenteditable=\"false\" title=\"Page break: what comes after it starts on a new page!\"><span>Page break</span></div>"
            case "code":
                return ("<div class=\"writedown-code-block\"><div class=\"code-block-header\"><span>CODE SPEC</span></div><pre class=\"code-block-content\">" + lines(["// Write text lines here..."])) + "</pre></div>"
            case "console":
                return ("<div class=\"writedown-console-block\"><div class=\"console-block-header\"><span>⚠️ SYSTEM DEBUG CONSOLE</span></div><pre class=\"console-block-content\">" + lines(["error: Undefined reference tracking index bounds fault."])) + "</pre></div>"
            case "diff":
                @arrow
                def _cbjteo_61(t):
                    t = t.trim()
                    return ((("<p" + (" class=\"diff-add\"" if (t[0] == "+") else (" class=\"diff-del\"" if (t[0] == "-") else ""))) + ">") + fmt(t)) + "</p>"
                return ("<div class=\"writedown-diff-block\"><div class=\"diff-row-content\">" + (parts if parts.length else ["+ function initializeWorkspace() {", "- function setupOldEngine() {"]).map(_cbjteo_61).join("")) + "</div></div>"
            case "horizon":
                return "<div class=\"writedown-horizon-block\"><div class=\"horizon-pitch-line\"></div></div>"
            case "waypoint":
                return ("<div class=\"writedown-waypoint-block\"><div class=\"waypoint-block-header\"><span>🛰️ FLIGHT WAYPOINT MONITOR</span></div><div class=\"waypoint-block-content\">" + f(0, "NAV: WP_01 // COORD: 34.1803° N, 118.3090° W // ALT: ~2,400 FT")) + "</div></div>"
            case "entry":
                return ("<div class=\"writedown-journal-entry\"><div class=\"journal-entry-content\"><p>" + f(0, "Ring binder entry...")) + "</p></div></div>"
            case "draw":
                return "<div class=\"writedown-code-block\"><div class=\"code-block-header\"><span>SKETCHPAD</span></div><pre class=\"code-block-content\">🎨 Sketchpad lives in Writeout!</pre></div>"
            default:
                return None
    # The other way: a block on the page -> ['glass', ['My heading']] (null when it is not a block)
    def blockOf(el):
        if (not el) or (el.nodeType != 1):
            return None
        c = el.classList
        @arrow
        def _cbjteo_62(sel):
            x = el.querySelector(sel)
            return kidsText(x).replace(regex("\\s+", "g"), " ").trim() if x else ""
        txt = _cbjteo_62
        @arrow
        def _cbjteo_63(sel):
            x = el.querySelector(sel)
            return x.textContent.replace(regex("\\n$", ""), "").split("\n") if x else []
        raw = _cbjteo_63
        if c.contains("aero-glass-block"):
            return ["glass", [kidsText(el).replace(regex("[\\s\\u200B]+", "g"), " ").trim()]]
        if c.contains("aqua-bubble-text"):
            return ["bubble", [kidsText(el).trim()]]
        if c.contains("tactile-alert-plate"):
            const k = el.cloneNode(True)
            k.querySelectorAll(".alert-icon-orb").forEach(lambda o: o.remove())
            return ["alert", [kidsText(k).replace(regex("\\s+", "g"), " ").trim()]]
        if c.contains("media-track-wrap"):
            return ["media", [txt(".media-track-text")]]
        if c.contains("aqua-aero-box"):
            return [Object.keys(KD_BLOCK_BOXES).find(lambda k: KD_BLOCK_BOXES[k][0] and c.contains(KD_BLOCK_BOXES[k][0])) or "aqua", [txt(".aqua-box-content")]]
        if c.contains("aero-glass-panel"):
            return [Object.keys(KD_BLOCK_PANELS).find(lambda k: c.contains(KD_BLOCK_PANELS[k][0])) or "gsky", [txt(".glass-panel-header"), txt(".glass-panel-content")]]
        if c.contains("aero-foldout-panel"):
            return ["foldout", [txt(".foldout-panel-title-input"), txt(".foldout-panel-content")]]
        if c.contains("kd-pagebreak"):
            return ["pagebreak", []]
        if c.contains("kd-pagenums"):
            return ["pagenumbers", [el.getAttribute("data-fmt") or "arabic", el.getAttribute("data-start") or "1"]]
        if c.contains("kd-blank"):
            const st = (Array.from(c).find(lambda k: regex("^kd-blank-", "").test(k)) or "kd-blank-box").slice(9)
            const lab = txt(".kd-blank-label")
            const n = el.getAttribute("data-rows") or "4"
            return ["blank", [st, n, lab] if lab else [st, n]]
        if c.contains("kd-div"):
            const st = (Array.from(c).find(lambda k: regex("^kd-div-(?!labeled|c-)", "").test(k)) or "kd-div-aqua").slice(7)
            const lab = txt(".kd-div-label")
            const cm = Array.from(c).find(lambda k: regex("^kd-div-c-", "").test(k))
            const col = cm.slice(9) if cm else ""
            return ["divider", [st, lab or "", col] if col else ([st, lab] if lab else [st])]
        if c.contains("aero-liquid-divider"):
            return ["divider", []]
        if c.contains("writedown-code-block"):
            return ["draw", []] if regex("SKETCH", "i").test(txt(".code-block-header")) else ["code", raw(".code-block-content")]
        if c.contains("writedown-console-block"):
            return ["console", raw(".console-block-content")]
        if c.contains("writedown-diff-block"):
            return ["diff", Array.from(el.querySelectorAll(".diff-row-content p")).map(lambda p: kidsText(p).trim())]
        if c.contains("writedown-horizon-block"):
            return ["horizon", []]
        if c.contains("writedown-waypoint-block"):
            return ["waypoint", [txt(".waypoint-block-content")]]
        if c.contains("writedown-journal-entry"):
            return ["entry", [txt(".journal-entry-content")]]
        return None
    BLOCK_SEL = ".aero-glass-block, .aqua-bubble-text, .tactile-alert-plate, .media-track-wrap, .aqua-aero-box, .aero-glass-panel, .aero-foldout-panel, .aero-liquid-divider, .kd-div, .kd-blank, .kd-pagenums, .kd-pagebreak, .writedown-code-block, .writedown-console-block, .writedown-diff-block, .writedown-horizon-block, .writedown-waypoint-block, .writedown-journal-entry"
    blockLine = lambda b: ("::" + b[0]) + ((("{" + b[1].map(lambda t: String(t).replace(regex("[{}|]", "g"), " ")).join("|")) + "}") if (b[1].length and (b[0] != "draw")) else "")
    @arrow
    def _cbjteo_64(line):
        m = regex("^\\s*::([a-z]+)(?:\\{([^}]*)\\})?\\s*$", "").exec(line)
        return kdBlockMarkup(m[1], m[2], lambda t: inline(t, {"notes": {}})) if m else None
    blockFromLine = _cbjteo_64
    # ---------- Un-format and Re-format a whole document ----------
    # Un-format turns every piece of Keydown formatting back into the tags that make it, so mistakes are easy to see.
    # Anything that isn't Keydown (pictures, tables, colors from the toolbar) stays exactly as it is!
    INLINE_KD = "mark.an-hl, mark.wa-hl, strong, b, em, i, code, .kd-math, a.kd-footnote-ref, a.kd-link, .kd-tpl, span[class]"
    # Skills and other app pieces are never touched: BeepBox chips, Bitbook tags, dice, file chips... Anything locked
    # against editing (except plain lists, tables and Keydown's own blocks), or carrying its own data, is left alone!
    KD_DATA = regex("^data-(kd|tex|display|label|text)", "")
    def isProtected(el, root):
        cfor let n = el; (n and (n != root)) and (n.nodeType == 1); n = n.parentElement:
            # (Writeout's own wrappers carry data- labels but are no widget: a tracked insertion, a comment, a bookmark)
            if n.matches and n.matches("ins.wo-ins, span.wo-cmt, span.wo-bm"):
                continue
            if Array.from(n.attributes).some(lambda a: a.name.startsWith("data-") and (not KD_DATA.test(a.name))):
                return True
            if (((((n.getAttribute("contenteditable") == "false") and (not regex("^(UL|OL|TABLE|TBODY|THEAD|TR)$", "").test(n.tagName))) and (not n.classList.contains("kd-math"))) and (not n.classList.contains("kd-tpl"))) and (not n.matches(BLOCK_SEL))) and (not n.hasAttribute("data-kd-media")):
                return True
        return False
    # Why Re-format leaves this text alone (null: it doesn't): the reason, in words, naming what is in the way
    def skipReason(t, root, fenced):
        if fenced.has(t):
            return "it is inside a ``` code fence (an earlier line opens one and nothing closes it)"
        cfor let n = t.parentElement; (n and (n != root)) and (n.nodeType == 1); n = n.parentElement:
            if regex("^(CODE|PRE)$", "").test(n.tagName):
                return ("it is inside code (<" + n.tagName.toLowerCase()) + ">)"
            if n.classList.contains("kd-math"):
                return None
            if n.matches and n.matches("ins.wo-ins, span.wo-cmt, span.wo-bm"):
                continue
            const d = Array.from(n.attributes).find(lambda a: a.name.startsWith("data-") and (not KD_DATA.test(a.name)))
            if d:
                return ((("it is inside <" + n.tagName.toLowerCase()) + (((" class=\"" + String(n.className).slice(0, 60)) + "\"") if n.className else "")) + "> which has ") + d.name
            if ((((n.getAttribute("contenteditable") == "false") and (not regex("^(UL|OL|TABLE|TBODY|THEAD|TR)$", "").test(n.tagName))) and (not n.classList.contains("kd-tpl"))) and (not n.matches(BLOCK_SEL))) and (not n.hasAttribute("data-kd-media")):
                return (("it is inside a locked <" + n.tagName.toLowerCase()) + (((" class=\"" + String(n.className).slice(0, 60)) + "\"") if n.className else "")) + "> (contenteditable=false)"
        return None
    def skippedTags(root):
        out = []
        fenced = fencedTexts(root)
        w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
        cfor let t = w.nextNode(); t; t = w.nextNode():
            if not regex("\\$\\$|\\*[^\\s*][^*]*\\*|#[A-Z]{1,2}[#(.]", "").test(t.nodeValue):
                continue
            const why = skipReason(t, root, fenced)
            if why:
                out.push({"text": t.nodeValue.replace(regex("\\s+", "g"), " ").trim().slice(0, 80), "why": why})
            if out.length >= 30:
                break
        return out
    def isKeydownInline(el, root):
        if el.closest("pre") or isProtected(el, root):
            return False
        if (regex("^(STRONG|B|EM|I|CODE)$", "").test(el.tagName) or el.classList.contains("kd-math")) or el.classList.contains("kd-tpl"):
            return True
        if el.tagName == "MARK":
            return el.classList.contains("an-hl") or el.classList.contains("wa-hl")
        if el.tagName == "A":
            return el.classList.contains("kd-footnote-ref") or el.hasAttribute("data-kd-link")
        if (el.tagName == "SPAN") and el.classList.contains("us-chip"):
            return True
        return ((el.tagName == "SPAN") and BY_CLASS.has(classKey(el.className))) and (not regex("^(header-|mega-header|bulleted-list|blockquote-list)", "").test(el.className))
    def lineEl(text, like):
        d = document.createElement("div")
        if like and like.hasAttribute("contenteditable"):
            d.setAttribute("contenteditable", "true")
        d.textContent = text
        if not text:
            d.appendChild(document.createElement("br"))
        return d
    def unformat(root):
        n = 0
        # escaped symbols go back to their backslash form
        @arrow
        def _cbjteo_65(sp):
            sp.replaceWith(document.createTextNode("\\" + sp.textContent))
            n += 1
        root.querySelectorAll("span.kd-esc").forEach(_cbjteo_65)
        root.querySelectorAll("a.kd-footnote-back").forEach(lambda a: a.remove())
        # blocks become ::name{their text} lines (a live sketchpad stays as it is)
        @arrow
        def _cbjteo_66(el):
            if (((not root.contains(el)) or (el.parentElement and el.parentElement.closest(BLOCK_SEL))) or el.querySelector("canvas")) or isProtected(el.parentElement, root):
                return
            bk = blockOf(el)
            if bk:
                el.replaceWith(lineEl(blockLine(bk), el.closest("[contenteditable]") or el))
                n += 1
        Array.from(root.querySelectorAll(BLOCK_SEL)).forEach(_cbjteo_66)
        # whole lines first: headings, bullets, quotes, footnote texts, centered math, notices and media
        @arrow
        def _cbjteo_67(h):
            if ((not root.contains(h)) or h.closest("pre")) or isProtected(h, root):
                return
            level = "#=" if h.classList.contains("mega-header") else "#".repeat(+h.tagName[1])
            h.replaceWith(lineEl((level + " ") + kidsText(h).replace(regex("\\n+", "g"), " ").trim(), h))
            n += 1
        root.querySelectorAll("h1, h2, h3, h4, h5, h6").forEach(_cbjteo_67)
        # (a bullet typed inside a list makes a list inside the item: every item becomes its own "* " line)
        @arrow
        def _cbjteo_68(ul):
            out = []
            @arrow
            def _cbjteo_69(li):
                own = Array.from(li.childNodes).filter(lambda c: not ((c.nodeType == 1) and (regex("^(UL|OL)$", "").test(c.tagName) or c.classList.contains("kd-tick")))).map(inlineText).join("").replace(regex("[\\n\\u200B]+", "g"), " ").trim()
                box = ("[x] " if li.classList.contains("done") else "[ ] ") if li.classList.contains("kd-todo") else ""
                if own:
                    out.push(lineEl(((BL_MARK(ul) + " ") + box) + own, li))
                Array.from(li.children).filter(lambda c: regex("^(UL|OL)$", "").test(c.tagName)).forEach(lambda sub: out.push(*listLines(sub)))
            Array.from(ul.children).filter(lambda li: li.tagName == "LI").forEach(_cbjteo_69)
            return out
        listLines = _cbjteo_68
        @arrow
        def _cbjteo_70(ul):
            if (not root.contains(ul)) or isProtected(ul.parentElement, root):
                return
            lines = listLines(ul)
            ul.replaceWith(*lines)
            n += lines.length
        root.querySelectorAll("ul.bulleted-list").forEach(_cbjteo_70)
        @arrow
        def _cbjteo_71(q):
            if root.contains(q) and (not isProtected(q, root)):
                const sym = bqSym(q)
                const rows = kidsText(q).replace(regex("\\u200b", "g"), "").split("\n").map(lambda x: x.trim())
                while rows.length and (not rows[rows.length - 1]):
                    rows.pop()
                q.replaceWith(*(rows if rows.length else [""]).map(lambda row, k: lineEl(sym + ((" " + row) if row else ""), None if k else q)))
                n += 1
        root.querySelectorAll("blockquote.blockquote-list").forEach(_cbjteo_71)
        @arrow
        def _cbjteo_72(d):
            if not root.contains(d):
                return
            tag = d.querySelector(".kd-footnote-tag")
            text = d.querySelector(".kd-footnote-text")
            d.replaceWith(lineEl((("[^" + (tag.textContent.trim() if tag else d.id.replace(regex("^fn-", ""), ""))) + "]: ") + (kidsText(text).trim() if text else ""), d if (d.parentElement == root) else d.parentElement))
            n += 1
        root.querySelectorAll(".kd-footnote-def").forEach(_cbjteo_72)
        @arrow
        def _cbjteo_73(el):
            if not root.contains(el):
                return
            let t
            if el.classList.contains("kd-math"):
                t = ("$$" + (el.getAttribute("data-tex") or "")) + "$$"
            elif el.hasAttribute("data-kd-tpl"):
                t = ("{{" + el.getAttribute("data-kd-tpl")) + "}}"
            else:
                const cap = el.querySelector("figcaption")
                const target = el.getAttribute("data-kd-media")
                t = ((("![" + (cap.textContent.trim() if (cap and (cap.textContent != target)) else "")) + "](") + target) + ")"
            el.replaceWith(lineEl(t, el))
            n += 1
        root.querySelectorAll(".kd-math-display, [data-kd-tpl].kd-tpl-block, figure[data-kd-media]").forEach(_cbjteo_73)
        # then everything inside the lines: chips, highlights, bold, math, links...
        again = True
        while again:
            again = False
            @arrow
            def _cbjteo_74(el):
                if (not root.contains(el)) or (not isKeydownInline(el, root)):
                    return
                el.replaceWith(document.createTextNode(inlineText(el)))
                n += 1
                again = True
            Array.from(root.querySelectorAll(INLINE_KD)).forEach(_cbjteo_74)
        root.normalize()
        return n
    # One line becomes what it says: "# " a heading, "* " a bullet, "> " a quote, ::block{...}, $$math$$, a footnote,
    # a {{notice}} or a picture. Returns the new element (null when it is plain text). Enter and Re-format both use it!
    # A line's text as it was typed, with the bits a half-finished format pass may have changed put back
    # (an escaped \ shows one backslash, *italics* and **bold** lost their stars); plain spans just give their text
    def lineSource(el):
        out = ""
        @arrow
        def _cbjteo_75(n):
            if n.nodeType == 3:
                out += n.nodeValue
                return
            if n.nodeType != 1:
                return
            t = n.tagName
            if t == "BR":
                out += "\n"
                return
            if n.classList.contains("kd-fill"):
                out += ((("[##" if n.classList.contains("kd-fill-box") else "[__") + (n.getAttribute("data-w") if (n.getAttribute("data-w") and (n.getAttribute("data-w") != "6")) else "")) + (("|" + n.getAttribute("data-answer")) if n.getAttribute("data-answer") else "")) + "]"
                return
            if n.classList.contains("kd-esc"):
                out += "\\" + n.textContent
                return
            if (t == "EM") or (t == "I"):
                out += ("*" + lineSource(n)) + "*"
                return
            if (t == "STRONG") or (t == "B"):
                out += ("**" + lineSource(n)) + "**"
                return
            if (((t == "U") or (t == "S")) or (t == "STRIKE")) or (t == "DEL"):
                const mk = decoMarks(n)
                out += (mk[0] + lineSource(n)) + mk[1]
                return
            if t == "CODE":
                const ic = regex("kd-ic-(\\w+)", "").exec(n.className or "")
                out += (("`" + n.textContent) + "`") + ((("{" + ic[1]) + "}") if ic else "")
                return
            out += lineSource(n)
        el.childNodes.forEach(_cbjteo_75)
        return out
    # The line as Keydown text: its own text as typed, plain spans read through, formatted pieces (bold, chips, math,
    # links, colors...) written back as their tags. null when the line holds something that has no Keydown form.
    def lineKeydown(el, root, noStyles):
        out = ""
        for n in Array.from(el.childNodes):
            if n.nodeType == 3:
                out += n.nodeValue
                continue
            if n.nodeType != 1:
                continue
            const t = n.tagName
            if t == "BR":
                out += "\n"
                continue
            if n.classList.contains("kd-fill"):
                out += ((("[##" if n.classList.contains("kd-fill-box") else "[__") + (n.getAttribute("data-w") if (n.getAttribute("data-w") and (n.getAttribute("data-w") != "6")) else "")) + (("|" + n.getAttribute("data-answer")) if n.getAttribute("data-answer") else "")) + "]"
                continue
            if n.classList.contains("kd-esc"):
                out += "\\" + n.textContent
                continue
            # (a span with no class and no Keydown-able style, like the leftovers of a paste, is just its text)
            const plain = ((((t == "SPAN") or (t == "FONT")) and (not n.className)) and (not styleAttrs(n))) and Array.from(n.attributes).every(lambda x: regex("^(style|dir|lang|class)$", "").test(x.name))
            if plain:
                const inner = lineKeydown(n, root, noStyles)
                if inner is null:
                    return None
                out += inner
                continue
            if (t == "SPAN") or (t == "FONT"):
                if styleAttrs(n) and (not n.className):
                    const inner = lineKeydown(n, root, noStyles)
                    if inner is null:
                        return None
                    if noStyles:
                        out += inner
                        continue
                    out += inner.split("\n").map(lambda p: ((("[" + p) + "]") + styleAttrs(n)) if regex("[^\\s]", "").test(p) else p).join("\n")
                    continue
            if isKeydownInline(n, root):
                out += inlineText(n)
                continue
            return None
        return out
    def rebuildCutLines(root):
        n = 0
        fenced = fencedTexts(root)
        @arrow
        def _cbjteo_76(b):
            try:
                if rebuildLine(b, root, fenced):
                    n += 1
            except Exception as e:
                try:
                    console.error("[Keydown] could not rebuild a line", e)
                except Exception as x:
                    pass
        Array.from(root.querySelectorAll("div, p, li, h1, h2, h3, h4, h5, h6, blockquote, td, th")).forEach(_cbjteo_76)
        return n
    def rebuildLine(b, root, fenced):
        js(r"""{
            if (!root.contains(b) || !b.children.length || b.querySelector('div, p, li, ul, ol, table, h1, h2, h3, h4, h5, h6, blockquote, pre')) return;
            if (b.closest('pre, code, .kd-math, .kd-tpl, figure') || isProtected(b, root)) return;
            if (Array.from(b.querySelectorAll('*')).some((x) => x.tagName !== 'BR' && !x.closest('.kd-math') && isProtected(x, root))) return;
            const w = document.createTreeWalker(b, NodeFilter.SHOW_TEXT);
            for (let t = w.nextNode(); t; t = w.nextNode()) if (fenced.has(t)) return;
            const before = b.textContent.replace(/[\u200B\s]/g, '').length;
            // (first keeping the toolbar's colors; when a colored piece cuts a tag in two, once more without them)
            let tpl = null;
            for (const noStyles of [false, true]) {
                const src = lineKeydown(b, root, noStyles);
                if (src === null || !/[#*=~`&$@%^+:;!\[{]/.test(src)) return;
                const t2 = document.createElement('template');
                t2.innerHTML = inline(src, { notes: {} });
                // only when the rebuild actually turned some tags into formatting (tag characters were used up)
                if (t2.content.textContent.replace(/[\u200B\s]/g, '').length < before) { tpl = t2; break; }
            }
            if (!tpl) return;
            while (b.firstChild) b.firstChild.remove();
            b.appendChild(tpl.content);
            return true;
        }""")
    def lineToBlock(b):
        text = b.textContent.replace(regex("​", "g"), "")
        let m
        # (the new heading / item / quote keeps the line's indent)
        @arrow
        def _cbjteo_77(tag, cls):
            el = document.createElement(tag)
            if cls:
                el.className = cls
            if b.hasAttribute("contenteditable"):
                el.setAttribute("contenteditable", "true")
            if b.style and b.style.textIndent:
                el.style.textIndent = b.style.textIndent
            elif b.style and b.style.marginLeft:
                el.style.marginLeft = b.style.marginLeft
            return el
        make = _cbjteo_77
        # move the line's own nodes in, dropping the "# " / "* " / "> " in front
        @arrow
        def _cbjteo_78(el, prefixLen):
            skip = prefixLen
            @arrow
            def _cbjteo_79(c):
                if (skip > 0) and (c.nodeType == 3):
                    const v = c.nodeValue.replace(regex("\\u200B", "g"), "")
                    if v.length <= skip:
                        skip -= v.length
                        return
                    c.nodeValue = v.slice(skip)
                    skip = 0
                el.appendChild(c)
            Array.from(b.childNodes).forEach(_cbjteo_79)
            return el
        takeRest = _cbjteo_78
        lead = text.length - text.replace(regex("^\\s+", ""), "").length
        js(r"""if ((m = /^\s*(#{1,6}|#=)\s+\S/.exec(text))) {
            const lvl = m[1].length, mega = m[1] === '#=';
            const h = takeRest(make(mega ? 'h1' : 'h' + lvl, mega ? 'mega-header' : 'header-' + lvl), lead + lvl + 1);
            b.replaceWith(h);
            return h;
        }""")
        js(r"""if ((m = /^\s*([*+\-.~=])\s+\S/.exec(text))) {
            const li = takeRest(make('li'), lead + 2);
            todoize(li);
            const prev = b.previousElementSibling;
            const bcls = 'bulleted-list' + (BL_CLS[m[1]] ? ' ' + BL_CLS[m[1]] : '');
            if (prev && prev.tagName === 'UL' && prev.classList.contains('bulleted-list') && BL_MARK(prev) === m[1]) { prev.appendChild(li); b.remove(); }
            else { const ul = document.createElement('ul'); ul.className = bcls; ul.appendChild(li); b.replaceWith(ul); }
            return li;
        }""")
        js(r"""if ((m = /^\s*(!>|\?>|>>|%>|\*>|\+>|->|=>|~>|\$>|#>|\^>|@>|&>)\s+\S/.exec(text))) { const q = takeRest(make('blockquote', 'blockquote-list kd-bq kd-bq-' + BQ_BY_SYM[m[1]]), lead + 3); b.replaceWith(q); return q; }""")
        if regex("^\\s*-#\\s+\\S", "").test(text):
            const q = takeRest(make("div", "kd-subtext"), lead + 3)
            b.replaceWith(q)
            return q
        if regex("^\\s*>\\s+\\S", "").test(text):
            const q = takeRest(make("blockquote", "blockquote-list"), lead + 2)
            b.replaceWith(q)
            return q
        js(r"""if ((m = /^\s*\[\^([^\]\s][^\]]*)\]:\s*(.*)$/.exec(text)) && !b.children.length) {
            const d = document.createElement('div');
            d.innerHTML = '<div class="kd-footnote-def" id="fn-' + slug(m[1]) + '"><span class="kd-footnote-tag">' + esc(m[1]) + '</span> <span class="kd-footnote-text">' + inline(m[2], { notes: {} }) + '</span></div>';
            if (b.hasAttribute('contenteditable')) d.setAttribute('contenteditable', 'true');
            b.replaceWith(d);
            return d;
        }""")
        html = None
        js(r"""if (!b.children.length && /^\s*::[a-z]+(\{[^}]*\})?\s*$/.test(text)) html = blockFromLine(text);
        else if (!b.children.length && (/^\s*\$\$([\s\S]+)\$\$\s*$/.test(text) || ((m = /^\s*\{\{([^{}]+)\}\}\s*$/.exec(text)) && !INLINE_TAGS[tplName(m[1])]) || /^\s*!\[([^\]]*)\]\(([^)\s]+)\)\s*$/.test(text))) html = textToHtml(text.trim(), { notes: {} });""")
        # a $...$ line that is in pieces (split text, spans, a <br> at the end): read the line's own Keydown source
        if (((((not html) and b.children.length) and regex("^\\s*\\$\\$[\\s\\S]+\\$\\$\\s*$", "").test(text)) and (dollars(text) == 2)) and (not b.querySelector("img, video, audio, iframe, table, figure, .kd-math, .kd-tpl, [contenteditable=\"false\"]"))) and (not Array.from(b.children).some(lambda c: LINE_BLOCK.test(c.tagName))):
            const src = lineSource(b).replace(regex("\\u200B", "g"), "").trim()
            const mm = regex("^\\$\\$([\\s\\S]+)\\$\\$$", "").exec(src)
            if (mm and mm[1].trim()) and (dollars(src) == 2):
                html = mathHtml(mm[1].trim(), True)
        if html:
            const tpl = document.createElement("template")
            tpl.innerHTML = html
            const first = tpl.content.firstElementChild
            b.replaceWith(tpl.content)
            return first
        return None
    # ---------- Backspace on formatting with no text in it removes that formatting ----------
    # (instead of the character, or the whole line break, before it!)
    FMT_INLINE = regex("^(SPAN|B|STRONG|I|EM|U|S|STRIKE|DEL|INS|CODE|MARK|FONT|SUB|SUP|SMALL|A)$", "")
    FMT_BLOCK = regex("^(H1|H2|H3|H4|H5|H6|BLOCKQUOTE|PRE)$", "")
    blankFmt = lambda el: (((el and (el.nodeType == 1)) and (el.getAttribute("contenteditable") != "false")) and (not (el.textContent or "").replace(regex("[​﻿\\s]", "g"), ""))) and (not el.querySelector("img, video, audio, svg, canvas, input, select, textarea, iframe, table, [contenteditable=\"false\"]"))
    isInlineFmt = lambda el: (((el and (el.nodeType == 1)) and FMT_INLINE.test(el.tagName)) and ((el.tagName != "SPAN") or (not (not el.className)))) and blankFmt(el)
    def emptyFormatAt(canvas, range):
        n = range.startContainer
        hit = None
        # the caret is inside it (the outermost empty one wins: an empty bold inside an empty chip takes both)
        cfor let x = n if (n.nodeType == 1) else n.parentElement; (x and (x != canvas)) and canvas.contains(x); x = x.parentElement:
            if isInlineFmt(x):
                hit = x
            else:
                break
        if hit:
            return {"el": hit}
        # ...or right after it, with nothing but zero-width spaces in between
        prev = None
        if n.nodeType == 3:
            if not n.nodeValue.slice(0, range.startOffset).replace(regex("[​﻿]", "g"), ""):
                prev = n.previousSibling
        else:
            prev = n.childNodes[range.startOffset - 1] or None
        while (prev and (prev.nodeType == 3)) and (not prev.nodeValue.replace(regex("[​﻿]", "g"), "")):
            prev = prev.previousSibling
        if isInlineFmt(prev):
            return {"el": prev}
        # an empty heading, quote or code line becomes a plain empty line (it doesn't join the line above)
        cfor let x = n if (n.nodeType == 1) else n.parentElement; (x and (x != canvas)) and canvas.contains(x); x = x.parentElement:
            if FMT_BLOCK.test(x.tagName):
                return {"el": x, "block": True} if blankFmt(x) else None
            if LINE_BLOCK.test(x.tagName):
                break
        return None
    def removeEmptyFormat(canvas, hit):
        sel = window.getSelection()
        r = document.createRange()
        if hit.block:
            const d = document.createElement("div")
            if hit.el.hasAttribute("contenteditable"):
                d.setAttribute("contenteditable", hit.el.getAttribute("contenteditable"))
            if hit.el.style.textIndent:
                d.style.textIndent = hit.el.style.textIndent
            elif hit.el.style.marginLeft:
                d.style.marginLeft = hit.el.style.marginLeft
            d.appendChild(document.createElement("br"))
            hit.el.replaceWith(d)
            r.setStart(d, 0)
            try:
                if d.getAttribute("contenteditable") == "true":
                    d.focus({"preventScroll": True})
            except Exception as e:
                pass
        else:
            const parent = hit.el.parentNode
            const holder = document.createTextNode("")
            parent.insertBefore(holder, hit.el)
            hit.el.remove()
            # a line left with nothing in it keeps its height
            let line = parent
            while (line and (line != canvas)) and (not LINE_BLOCK.test(line.tagName)):
                line = line.parentNode
            if ((line and (line != canvas)) and (not (line.textContent or "").replace(regex("[​﻿]", "g"), ""))) and (not line.querySelector("br, img, [contenteditable=\"false\"]")):
                line.appendChild(document.createElement("br"))
            r.setStart(holder, 0)
        r.collapse(True)
        sel.removeAllRanges()
        sel.addRange(r)
        canvas.dispatchEvent(new Event("input", {"bubbles": True}))
    if (typeof(document)) != "undefined":
        @arrow
        def _cbjteo_80(e):
            if (((((e.key != "Backspace") or e.ctrlKey) or e.metaKey) or e.altKey) or e.shiftKey) or e.isComposing:
                return
            canvas = document.getElementById("wysiwyg-canvas")
            sel = window.getSelection()
            if ((((not canvas) or (not sel)) or (not sel.rangeCount)) or (not sel.isCollapsed)) or (not canvas.contains(sel.anchorNode)):
                return
            hit = emptyFormatAt(canvas, sel.getRangeAt(0))
            if not hit:
                return
            e.preventDefault()
            e.stopImmediatePropagation()
            removeEmptyFormat(canvas, hit)
        document.addEventListener("keydown", _cbjteo_80, True)
    # Re-format: format the whole document again, then check it for tags that could not be formatted
    LEFTOVER = regex("@(?:[a-z0-9]+)(?:-[1-5])?@(?=\\S)|!?#(?:GL|TU|PR|PK|SL|BK|FG|[ROYLGTCBWA])#|#([\\^+:;])(?:GL|TU|PR|PK|SL|BK|FG|[ROYLGTCBW])\\1|%(?:1\\d|20|[1-9])%(?:GL|TU|PR|PK|SL|BK|FG|[ROYLGTCBW])%|\\^\\^(?:GL|TU|PR|PK|SL|BK|FG|[ROYLGTCBW])\\^(?!\\^)|=(?:MG|LM|AQ|SL|[YRGCBVPO])=|~[A-Z0-9]{1,5}(?:-[A-Z]{1,2})?~|#(?:GL|TU|PR|PK|SL|[ROYLGTCB])\\.?[a-z]*\\(|\\*\\*|\\{\\{|\\}\\}|\\[\\[|\\]\\]|\\$\\$", "g")
    def reformat(root):
        n = 0
        errors = []
        root.normalize()
        try:
            n += mergeMathLines(root)
        except Exception as e:
            errors.push(e)
        fenced = fencedTexts(root)
        @arrow
        def _cbjteo_81(el):
            w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT)
            cfor let t = w.nextNode(); t; t = w.nextNode():
                if fenced.has(t):
                    return True
            return False
        hasFenced = _cbjteo_81
        blocks = Array.from(root.querySelectorAll("div, p")).filter(lambda b: not hasFenced(b)).filter(lambda b: (((not b.closest("pre, code, figure, [contenteditable=\"false\"] [contenteditable=\"false\"], .kd-math, .kd-tpl")) and (not isProtected(b, root))) and (not b.closest(BLOCK_SEL))) and (not Array.from(b.children).some(lambda c: LINE_BLOCK.test(c.tagName) or (((c.tagName == "BR") and (b.childNodes.length > 1)) and (c != b.lastChild)))))
        @arrow
        def _cbjteo_82(b):
            try:
                if lineToBlock(b):
                    n += 1
            except Exception as e:
                errors.push(e)
        blocks.forEach(_cbjteo_82)
        # every text piece left: chips, highlights, bold, math, footnotes...
        SKIP_RE = "code, pre, a, .kd-math, .kd-tpl, figure, [contenteditable=\"false\"] [contenteditable=\"false\"]"
        walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
        texts = []
        cfor let t = walker.nextNode(); t; t = walker.nextNode():
            if (not fenced.has(t)) and (not (t.parentElement and (t.parentElement.closest(SKIP_RE) or isProtected(t.parentElement, root)))):
                texts.push(t)
        @arrow
        def _cbjteo_83(t):
            try:
                const text = t.nodeValue
                if not regex("[#*=~`&$[{!@%^+:;\\\\]", "").test(text):
                    return
                const html = inline(text, {"notes": {}})
                if html == esc(text):
                    return
                const tpl = document.createElement("template")
                tpl.innerHTML = html
                n += 1 if tpl.content.querySelectorAll("*").length else 0
                t.parentNode.replaceChild(tpl.content, t)
            except Exception as e:
                errors.push(e)
        texts.forEach(_cbjteo_83)
        # a line whose tags are cut apart by spans (pasted or recolored text: "*#TU(" in one piece, "tensor product)*" in
        # another) never formats piece by piece: read the whole line back as Keydown and format it in one go
        try:
            n += rebuildCutLines(root)
        except Exception as e:
            errors.push(e)
        problems = []
        try:
            problems = checkKeydown(root)
        except Exception as e:
            errors.push(e)
        if errors.length:
            try:
                console.error(("[Keydown] Re-format hit " + errors.length) + " error(s):", errors)
            except Exception as e:
                pass
        skipped = []
        try:
            skipped = skippedTags(root)
        except Exception as e:
            pass
        return {"formatted": n, "problems": problems, "errors": errors.map(lambda e: String((e and e.message) or e)), "skipped": skipped}
    # The check: tags still sitting in the text after formatting are mistakes (a missing closing tag, a typo...)
    def checkKeydown(root):
        problems = []
        fenced = fencedTexts(root)
        walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT)
        cfor let t = walker.nextNode(); t; t = walker.nextNode():
            if fenced.has(t) or (t.parentElement and (t.parentElement.closest("code, pre, .kd-math") or isProtected(t.parentElement, root))):
                continue
            const re = new RegExp(LEFTOVER)
            # (```inline fences``` are blanked out first: tags inside them are meant to stay as typed)
            const val = t.nodeValue.replace(regex("```[\\s\\S]*?(?:```|$)", "g"), lambda x: " ".repeat(x.length))
            let m
            js(r"""while ((m = re.exec(val))) {
                const line = (t.parentElement && t.parentElement.closest('td, th, div, p, li, h1, h2, h3, blockquote') || t.parentElement || t).textContent.replace(/\s+/g, ' ').trim();
                problems.push({ tag: m[0], line: line.slice(0, 90), node: t, start: m.index, end: m.index + m[0].length });
            }""")
        # underline them in place (without changing the document), until the next edit
        try:
            if (window.CSS and CSS.highlights) and window.Highlight:
                @arrow
                def _cbjteo_84(p):
                    r = document.createRange()
                    r.setStart(p.node, p.start)
                    r.setEnd(p.node, p.end)
                    return r
                const ranges = problems.map(_cbjteo_84)
                CSS.highlights.set("kd-problem", new Highlight(*ranges))
                @arrow
                def _cbjteo_85():
                    CSS.highlights.delete("kd-problem")
                    root.removeEventListener("input", clear)
                const clear = _cbjteo_85
                root.addEventListener("input", clear)
        except Exception as e:
            # older browsers just get the list
            pass
        return problems.map(lambda p: {"tag": p.tag, "line": p.line})
    # ---------- Skills as Keydown (Bitbook): @@name="key='value',..." and @@program=``` code ``` ----------
    # BeepBox chips, programs, dice, timers, flashcards, time capsules, sprites, Uni-Chips, Custom Chips, Custom CSS
    # chips and jumpers all have a Keydown form, so they travel as text and come back as the real, working skill!
    SKILL_SEL = ".an-ink-layer, .bb-chip, .bl-prog, .dc-chip, .tc-chip, .pm-chip, .fl-chip, .px-chip, .kd-emoji, .uni-chip, .cc-chip, .bbcss-chip, .jumper-anchor"
    SKILL_RE = regex("@@([a-z]+)=\"((?:[^\"\\\\]|\\\\.)*)\"", "g")
    qv = lambda v: String("" if (v == None) else v).replace(regex("\\\\", "g"), "\\\\").replace(regex("'", "g"), "\\'").replace(regex("\"", "g"), "\\\"").replace(regex("\\n", "g"), "\\n")
    # Custom Emoji / Symbol: a little drawing (strokes in a 100 x 100 square) shown as an inline picture, written @@emoji="d='...',size='md'"
    # a stroke is ink:color:width:x,y;x,y;... (inks: p pen, g gel, m marker, n neon, d dashed), strokes are joined with |
    # Custom emoji are drawn with the Annotator's inks (bitbook/annotate-ink.js): each stroke is  ink:color:width:path  (an ink like gel, pen,
    # marker, neon, crayon or a theme pack style, a color name like red, a width in the 100x100 square, an SVG path), strokes joined with |.
    # Older emoji (p/g/m/n/d inks, hex colors, x,y;x,y points) still open and are drawn with the nearest Annotator ink and color.
    EMOJI_HEX = [["red", "#ef4444"], ["orange", "#f97316"], ["gold", "#ea9f08"], ["yellow", "#ead708"], ["lime", "#84cc16"], ["green", "#10b981"], ["turquoise", "#30e5cd"], ["teal", "#06b6d4"], ["cyan", "#30d3e5"], ["blue", "#3b82f6"], ["purple", "#a855f7"], ["pink", "#ec4899"], ["slate", "#b4b4b4"]]
    def emojiPath(pts):
        r = lambda n: Math.round(n * 10) / 10
        if not pts.length:
            return ""
        if pts.length == 1:
            return ((("M" + r(pts[0][0])) + " ") + r(pts[0][1])) + "l0.1 0"
        out = (("M" + r(pts[0][0])) + " ") + r(pts[0][1])
        cfor let i = 1; i < (pts.length - 1); i += 1:
            out += (((((("Q" + r(pts[i][0])) + " ") + r(pts[i][1])) + " ") + r((pts[i][0] + pts[i + 1][0]) / 2)) + " ") + r((pts[i][1] + pts[i + 1][1]) / 2)
        l = pts[pts.length - 1]
        return (((out + "L") + r(l[0])) + " ") + r(l[1])
    def emojiStrokes(d):
        AI = root.AnnotateInk
        cols = AI.COLORS.map(lambda c: [c[0], c[1]]) if (AI and AI.COLORS) else EMOJI_HEX
        @arrow
        def _cbjteo_86(hex):
            v = [1, 3, 5].map(lambda i: parseInt(hex.slice(i, i + 2), 16))
            best = cols[0][0]
            bd = 1e9
            @arrow
            def _cbjteo_87(c):
                dd = [1, 3, 5].reduce(lambda a, i, k: a + Math.pow(parseInt(c[1].slice(i, i + 2), 16) - v[k], 2), 0)
                if dd < bd:
                    bd = dd
                    best = c[0]
            cols.forEach(_cbjteo_87)
            return best
        near = _cbjteo_86
        LEG = {"p": "pen", "g": "gel", "m": "marker", "n": "neon", "d": "pen"}
        @arrow
        def _cbjteo_88(s):
            a = s.split(":")
            rest = a.slice(3).join(":")
            if regex("^M", "").test(rest):
                return {"t": a[0], "c": a[1], "w": Math.max(0.5, Math.min(40, (+a[2]) or 4)), "d": rest} if ((regex("^[A-Za-z0-9_-]+$", "").test(a[0]) and regex("^[a-z]+$", "").test(a[1] or "")) and regex("^[MLQl0-9 .\\-]+$", "").test(rest)) else None
            pts = rest.split(";").map(lambda p: p.split(",").map(Number)).filter(lambda p: ((p.length == 2) and isFinite(p[0])) and isFinite(p[1]))
            if not pts.length:
                return None
            hex = "#" + String(a[1] or "000000").replace(regex("[^0-9a-fA-F]", "g"), "").padEnd(6, "0").slice(0, 6)
            return {"t": LEG[a[0]] or "pen", "c": near(hex), "w": Math.max(1, Math.min(24, (+a[2]) or 4)) * (1.7 if (a[0] == "m") else 1), "d": emojiPath(pts)}
        return String(d or "").split("|").filter(Boolean).map(_cbjteo_88).filter(Boolean)
    emojiSer = lambda strokes: strokes.map(lambda s: (((((s.t + ":") + s.c) + ":") + s.w) + ":") + s.d).join("|")
    def emojiSvg(d):
        AI = root.AnnotateInk
        strokes = emojiStrokes(d)
        out = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 100 100\" width=\"100%\" height=\"100%\" aria-hidden=\"true\">"
        if AI and AI.strokeSvg:
            out += AI.DEFS
            @arrow
            def _cbjteo_89(s):
                try:
                    out += ("<g>" + AI.strokeSvg(s)) + "</g>"
                except Exception as e:
                    pass
            strokes.forEach(_cbjteo_89)
        else:
            @arrow
            def _cbjteo_90(s):
                hex = (EMOJI_HEX.find(lambda c: c[0] == s.c) or EMOJI_HEX[0])[1]
                out += ((((((("<path d=\"" + s.d) + "\" fill=\"none\" stroke=\"") + hex) + "\" stroke-width=\"") + s.w) + "\" stroke-linecap=\"round\" stroke-linejoin=\"round\"") + (" opacity=\"0.4\"" if (s.t == "marker") else "")) + "/>"
            strokes.forEach(_cbjteo_90)
        return out + "</svg>"
    def emojiChip(d, size):
        size = size if regex("^(sm|md|lg)$", "").test(size) else "md"
        el = document.createElement("span")
        el.className = "kd-emoji kd-emoji-" + size
        el.setAttribute("contenteditable", "false")
        el.setAttribute("data-emoji", d or "")
        el.setAttribute("data-emoji-size", size)
        el.setAttribute("title", "Custom emoji: double-click to edit it!")
        el.innerHTML = emojiSvg(d)
        return el
    params = lambda obj: Object.keys(obj).filter(lambda k: ((obj[k] != undefined) and (obj[k] is not null)) and (obj[k] != "")).map(lambda k: ((k + "='") + qv(obj[k])) + "'").join(",")
    def parseParams(str):
        out = {}
        re = regex("([a-z]+)\\s*=\\s*'((?:[^'\\\\]|\\\\.)*)'", "gi")
        let m
        js(r"""while ((m = re.exec(str))) out[m[1].toLowerCase()] = m[2].replace(/\\n/g, '\n').replace(/\\(['"\\])/g, '$1');""")
        return out
    cssVar = lambda el, name: ((el.style and el.style.getPropertyValue(name)) or "").trim()
    # a skill on the page -> its Keydown text (null when it is not a skill)
    def skillToText(el):
        if ((not el) or (el.nodeType != 1)) or (not el.matches(SKILL_SEL)):
            return None
        c = el.classList
        @arrow
        def _cbjteo_91(sel):
            x = el.querySelector(sel)
            return x.textContent if x else ""
        txt = _cbjteo_91
        if c.contains("bl-prog"):
            const code = (el.querySelector(".bl-code") or {}).value or txt(".bl-code")
            const bbml = (el.querySelector(".bl-bbml") or {}).value or txt(".bl-bbml")
            const title = el.getAttribute("data-bl-title") or "Program"
            const p = params({"title": "" if (title == "Program") else title, "bbml": bbml.replace(regex("^\\n", ""), "")})
            return ((("@@program" + ((("=\"" + p) + "\"") if p else "")) + "=```\n") + code.replace(regex("^\\n", ""), "").replace(regex("\\n+$", ""), "")) + "\n```"
        if c.contains("bb-chip"):
            const z = el.getAttribute("data-bb-z")
            const style = (Array.from(c).find(lambda k: regex("^bb-st-", "").test(k)) or "bb-st-cartridge").slice(6)
            return ("@@beepbox=\"" + params({"link": ("z:" + z) if z else el.getAttribute("data-bb-song"), "style": style, "label": txt(".bb-chip-text")})) + "\""
        # Annotate drawings: every stroke, as JSON
        if c.contains("an-ink-layer"):
            # ink:color:width:path for each stroke, | between them (no quotes, so nothing needs escaping)
            let list = []
            try:
                list = JSON.parse(el.getAttribute("data-ink") or "[]")
            except Exception as e:
                pass
            return ("@@ink=\"" + params({"strokes": list.map(lambda s: [s.t, s.c, s.w, s.d].join(":")).join("|"), "paper": el.getAttribute("data-paper") or ""})) + "\""
        if c.contains("dc-chip"):
            return ("@@dice=\"" + params({"dice": el.getAttribute("data-dc")})) + "\""
        if c.contains("tc-chip"):
            return ("@@capsule=\"" + params({"label": txt(".tc-chip-name"), "open": el.getAttribute("data-tc-open"), "message": el.getAttribute("data-tc-msg")})) + "\""
        if c.contains("pm-chip"):
            return ("@@timer=\"" + params({"label": txt(".pm-chip-name"), "minutes": el.getAttribute("data-pm-min")})) + "\""
        if c.contains("fl-chip"):
            return ("@@flashcard=\"" + params({"front": txt(".fl-front"), "back": txt(".fl-back")})) + "\""
        if c.contains("kd-emoji"):
            return ("@@emoji=\"" + params({"d": el.getAttribute("data-emoji"), "size": el.getAttribute("data-emoji-size")})) + "\""
        if c.contains("px-chip"):
            return ("@@sprite=\"" + params({"pixels": el.getAttribute("data-px"), "size": el.getAttribute("data-px-size")})) + "\""
        if c.contains("uni-chip"):
            return ("@@unichip=\"" + params({"color": el.getAttribute("data-uni-color"), "accent": cssVar(el, "--uni-accent"), "text": kidsText(el)})) + "\""
        if c.contains("cc-chip"):
            return ("@@customchip=\"" + params({"style": (Array.from(c).find(lambda k: regex("^cc-s\\d+$", "").test(k)) or "cc-s1").slice(4), "color": cssVar(el, "--cc"), "ink": cssVar(el, "--cc-ink"), "text": kidsText(el)})) + "\""
        if c.contains("bbcss-chip"):
            return ("@@customcss=\"" + params({"id": (Array.from(c).find(lambda k: regex("^bbcss-(?!chip)", "").test(k)) or "").slice(6), "name": el.getAttribute("data-bbcss-name"), "css": el.getAttribute("style"), "text": kidsText(el)})) + "\""
        if c.contains("jumper-anchor"):
            return ("@@jumper=\"" + params({"id": el.getAttribute("data-jumper-id"), "label": el.getAttribute("data-jumper-label")})) + "\""
        return None
    # Keydown text -> the skill's HTML (built by Bitbook's own builders when they are here; null elsewhere)
    def skillHtml(name, p, body):
        W = root
        @arrow
        def _cbjteo_92(cls, attrs, text):
            const e = document.createElement("span")
            e.className = cls
            @arrow
            def _cbjteo_93(k):
                if (attrs[k] != undefined) and (attrs[k] != ""):
                    e.setAttribute(k, attrs[k])
            Object.keys(attrs or {}).forEach(_cbjteo_93)
            if text != undefined:
                e.innerHTML = text
            return e
        span = _cbjteo_92
        el = None
        try:
            if (name == "ink") and W.AnnotateInk:
                @arrow
                def _cbjteo_94(x):
                    q = x.split(":")
                    return {"t": q[0], "c": q[1], "w": parseFloat(q[2]) or 6, "d": q.slice(3).join(":")}
                const list = String(p.strokes or "").split("|").filter(Boolean).map(_cbjteo_94)
                return W.AnnotateInk.layerHtml(list, p.paper)
            if ((name == "program") and W.BitLang) and W.BitLang.blockHTML:
                return W.BitLang.blockHTML(body, None, p.title or "Program", p.bbml or "")
            if (name == "beepbox") and ((typeof(W.bbBuildChip)) == "function"):
                let link = p.link or ""
                const z = regex("^z:", "").test(link)
                if (not z) and regex("#", "").test(link):
                    link = link.slice(link.indexOf("#") + 1)
                el = W.bbBuildChip({"attr": "data-bb-z" if z else "data-bb-song", "value": link.slice(2) if z else link}, p.label or "BeepBox Song", p.style or "cartridge")
            elif (name == "dice") and ((typeof(W.dcBuildChip)) == "function"):
                const m = regex("^(\\d+)d(\\d+)$", "i").exec(p.dice or "1d6") or [0, 1, 6]
                el = W.dcBuildChip(parseInt(m[1], 10), parseInt(m[2], 10))
            elif (name == "capsule") and ((typeof(W.tcBuildChip)) == "function"):
                el = W.tcBuildChip(p.label or "Time capsule", "", parseInt(p.open, 10) or Date.now())
                if p.message:
                    el.setAttribute("data-tc-msg", p.message)
            elif (name == "timer") and ((typeof(W.pmBuildChip)) == "function"):
                el = W.pmBuildChip(p.label or "Focus", parseFloat(p.minutes) or 25)
            elif (name == "flashcard") and ((typeof(W.flBuildChip)) == "function"):
                el = W.flBuildChip(p.front or "", p.back or "")
            elif name == "emoji":
                el = emojiChip(p.d or "", p.size)
            elif ((name == "sprite") and ((typeof(W.pxDecode)) == "function")) and ((typeof(W.pxToDataUrl)) == "function"):
                el = span("px-chip px-" + (p.size or "md"), {"contenteditable": "false", "data-px": p.pixels, "data-px-size": p.size or "md", "title": "Pixel sprite: click to edit!"})
                const img = document.createElement("img")
                img.src = W.pxToDataUrl(W.pxDecode(p.pixels or ""))
                img.alt = "Pixel sprite"
                img.setAttribute("draggable", "false")
                el.appendChild(img)
            elif (name == "unichip") and ((typeof(W.uniApplyStyle)) == "function"):
                el = span("uni-chip", {"spellcheck": "false", "data-uni-color": p.color}, inline(p.text or "Text", {"notes": {}}))
                if p.accent:
                    el.style.setProperty("--uni-accent", p.accent)
            elif (name == "customchip") and ((typeof(W.ccApplyStyle)) == "function"):
                el = span("cc-chip cc-s" + (parseInt(p.style, 10) or 1), {"spellcheck": "false"}, inline(p.text or "Text", {"notes": {}}))
                if p.color:
                    el.style.setProperty("--cc", p.color)
                if p.ink:
                    el.style.setProperty("--cc-ink", p.ink)
            elif (name == "customcss") and ((typeof(W.cscPaintChip)) == "function"):
                el = span("bbcss-chip" + ((" bbcss-" + p.id) if p.id else ""), {"spellcheck": "false", "data-bbcss-name": p.name, "style": p.css}, inline(p.text or "Text", {"notes": {}}))
            elif (name == "jumper") and ((typeof(W.jumperJumpToId)) == "function"):
                el = span("jumper-anchor", {"contenteditable": "false", "data-jumper-id": p.id or ("j" + Date.now().toString(36)), "data-jumper-label": p.label or "Jump", "aria-hidden": "true"}, "​")
        except Exception as e:
            el = None
        return el.outerHTML if el else None
    SKILL_NAMES = regex("^(ink|beepbox|dice|capsule|timer|flashcard|sprite|emoji|unichip|customchip|customcss|jumper)$", "")
    # ---------- Exit Formatting: only the selected text (or the caret's spot) leaves its formatting ----------
    # The chip is split there, so the parts before and after keep their style, and you keep typing in plain text!
    FMT_SEL = "mark, span[class], span[style], b, strong, i, em, u, s, strike, code, font"
    def exitFormatting(canvas):
        sel = window.getSelection()
        if ((not canvas) or (not sel)) or (not sel.rangeCount):
            return False
        range = sel.getRangeAt(0)
        if not canvas.contains(range.commonAncestorContainer):
            return False
        @arrow
        def _cbjteo_95(n):
            b = n if (n.nodeType == 1) else n.parentElement
            while (b and (b != canvas)) and (not LINE_BLOCK.test(b.tagName)):
                b = b.parentElement
            return b or canvas
        lineOf = _cbjteo_95
        fmt = lambda el: ((((el and (el.nodeType == 1)) and el.matches(FMT_SEL)) and (not isProtected(el, canvas))) and (not el.classList.contains("kd-math"))) and (not el.classList.contains("kd-tpl"))
        @arrow
        def _cbjteo_96(node):
            stop = lineOf(node)
            top = None
            cfor let n = node.parentElement; (n and (n != stop)) and (n != canvas); n = n.parentElement:
                if fmt(n):
                    top = n
            return top
        outermost = _cbjteo_96
        # split the formatting around a marker: everything after it moves into a copy of the chip, and the marker steps out between them
        @arrow
        def _cbjteo_97(marker):
            top = outermost(marker)
            if not top:
                return False
            rest = document.createRange()
            rest.setStartAfter(marker)
            rest.setEnd(top, top.childNodes.length)
            copy = top.cloneNode(False)
            copy.appendChild(rest.extractContents())
            top.after(copy)
            top.after(marker)
            @arrow
            def _cbjteo_98(el):
                if (not el.textContent.replace(regex("​", "g"), "")) and (not el.querySelector("img, br, [contenteditable=\"false\"]")):
                    el.remove()
            [top, copy].forEach(_cbjteo_98)
            return True
        splitAt = _cbjteo_97
        mStart = document.createTextNode("")
        mEnd = document.createTextNode("")
        collapsed = range.collapsed
        if not collapsed:
            const e = range.cloneRange()
            e.collapse(False)
            e.insertNode(mEnd)
        const st = range.cloneRange()
        st.collapse(True)
        st.insertNode(mStart)
        changed = False
        if collapsed:
            changed = splitAt(mStart)
            if not changed:
                mStart.remove()
                return False
            # a zero-width space holds the caret outside both halves, so typing is plain
            const hold = document.createTextNode("​")
            mStart.replaceWith(hold)
            const r = document.createRange()
            r.setStart(hold, 1)
            r.collapse(True)
            sel.removeAllRanges()
            sel.addRange(r)
            return True
        changed = splitAt(mEnd) | splitAt(mStart)
        # now every formatting piece between the markers is fully selected: unwrap them (innermost first)
        between = document.createRange()
        between.setStartAfter(mStart)
        between.setEndBefore(mEnd)
        host = between.commonAncestorContainer if (between.commonAncestorContainer.nodeType == 1) else between.commonAncestorContainer.parentElement
        @arrow
        def _cbjteo_99(el):
            el.replaceWith(*el.childNodes)
            changed = True
        Array.from(host.querySelectorAll(FMT_SEL)).filter(lambda el: (fmt(el) and (between.comparePoint(el, 0) == 0)) and (between.comparePoint(el, el.childNodes.length) == 0)).reverse().forEach(_cbjteo_99)
        const r = document.createRange()
        r.setStartAfter(mStart)
        r.setEndBefore(mEnd)
        sel.removeAllRanges()
        sel.addRange(r)
        p1 = mStart.parentNode
        p2 = mEnd.parentNode
        mStart.remove()
        mEnd.remove()
        if p1:
            p1.normalize()
        if p2 and (p2 != p1):
            p2.normalize()
        return not (not changed)
    # ---------- The Keydown Styles menu (Writeout and Bitbook's ribbon): every style, by category ----------
    COLOR_WORD = {"r": "Red", "o": "Orange", "gl": "Gold", "y": "Yellow", "l": "Lime", "g": "Green", "tu": "Turquoise", "t": "Teal", "c": "Cyan", "b": "Blue", "pr": "Purple", "pk": "Pink", "w": "White", "fg": "Fog", "sl": "Slate", "bk": "Black", "v": "Violet", "p": "Pink", "mg": "Magenta", "lm": "Lime", "aq": "Aqua"}
    NEEDS_TYPING = regex("^(applet-|aero-duplex|megachip-circuit-node|dev-chip-hex|av-chip-signal|jr-chip-voice-tag|jr-chip-wax-stamp|jr-progress-capsule|jr-dot-matrix|jr-latch-lock|reflected-text-block|kinetic-wave-text|header-|mega-header|bulleted-list|blockquote-list)", "")
    def styleName(d):
        cls = d[3]
        last = cls.split(regex("\\s+", "")).pop()
        color = lambda m: m.charAt(0).toUpperCase() + m.slice(1)
        if regex("^an-hl", "").test(cls):
            return color(cls.split(regex("\\s+", ""))[1].slice(6))
        if regex("^(gel-jbean-chip|gel-gummy-chip|gel-jlayer-chip|gel-jcube-chip|gel-jfruit-chip|gel-jdrop-chip|gel-jswirl-chip|gel-jtart-chip|gel-jwobble-chip|gel-jglit-chip|gel-jstar-chip|gel-jegg-chip|gel-jworm-chip|gel-jcitrus-chip|gel-jstripe-chip|gel-jheart-chip|gel-jpill-chip|gel-jboba-chip|gel-jmold-chip|gel-jsplat-chip|gel-jfrost-chip|gel-jice-chip|gel-jglow-chip|gel-jmarble-chip|gel-jdusk-chip|gel-jdring-chip|gel-jdash-chip|gel-jdrip-chip|gel-jbead-chip|gel-tape-chip|gel-wax-chip|gel-pixel-chip|gel-candy-chip|gel-tube-chip|gel-marquee-chip|gel-crystal-chip|gel-washi-chip|gel-sticker-chip|gel-foil-chip|gel-blueprint-chip|gel-pebble-chip|gel-stub-chip|gel-bubble-chip|gel-pill-chip|gel-flag-chip|gel-tab-chip|gel-drop-chip|gel-split-chip|gel-lens-chip|jelly-chip|gel-label-chip|gel-aqua-chip|gel-glacier-chip|milk-gel|gel-floor-chip|gel-dual-chip|gel-bingo-chip|gel-game-chip|sea-glass-chip|gel-cling-chip|prism-cap|jelly-bub|gel-sweep-chip|gel-candy-chip|gel-dotty-chip|gel-cushion-chip|gel-aurora-chip|gel-sorbet-chip|gel-marble-chip|gel-pop-chip|gel-keyline-chip|gel-leaf-chip|gel-sachet-chip|gel-satin-chip|gel-gmist-chip|gel-glens-chip|gel-gglass-chip|gel-gpearl-chip|gel-gpool-chip|gel-gwave-chip|gel-gfrost-chip|gel-halo-chip|gel-cell-chip|gel-flow-chip|gel-gdew-chip|gel-gair-chip|gel-pearl-chip|gel-peppermint-chip|gel-neon-chip|gel-facet-chip|gel-lumen-chip|gel-sunray-chip|gel-gleam-chip|gel-crescent-chip|gel-cabochon-chip|gel-glassbar-chip|gel-glimmer-chip|gel-visor-chip|gel-dewdrop-chip|gel-chrome-chip|gel-gem-chip|gel-ember-chip|gel-syrup-chip|gel-enamel-chip|gel-soda-chip|gel-ripple-chip|gel-peel-chip|gel-opal-chip|gel-quilt-chip|gel-polka-chip|gel-silk-chip|gel-vignette-chip|gel-pane-chip|gel-flare-chip|gel-cap-chip|gel-rain-chip|gel-slide-chip|gel-bokeh-chip|gel-glint-chip|gel-backlit-chip|gel-ring-chip|gel-obsidian-chip|gel-prism-chip|gel-tide-chip|gel-well-chip|gel-satin-chip|gel-glaze-chip|gel-sx-chip|gel-speech-chip|gel-aero-chip|gel-aeroglass-chip|gel-aeroorb-chip|gel-aeroglow-chip|gel-aeroring-chip|gel-aerobubble-chip|gel-aerotoast-chip|gel-aeronotice-chip|gel-aeromark-chip|gel-mkdouble-chip|gel-mkchisel-chip|gel-mkbrush-chip|gel-mktorn-chip|gel-mkpencil-chip|gel-mkdash-chip|gel-mkneon-chip|gel-mkwash-chip|gel-mkcross-chip|gel-mkdog-chip|gel-mkpin-chip|gel-mkstamp-chip|gel-mktriple-chip|gel-mkbracket-chip|gel-mkblot-chip|gel-mksweep-chip|gel-mksweepr-chip|gel-mkcandy-chip|gel-mkruled-chip|gel-mkgrid-chip|gel-mkdots-chip|gel-mkzig-chip|gel-mkwave-chip|gel-mkwaveup-chip|gel-mktick-chip|gel-mkarrow-chip|gel-mkarrowl-chip|gel-mkhex-chip|gel-mktab-chip|gel-mkfolder-chip|gel-mknotch-chip|gel-mkticket-chip|gel-mkoutline-chip|gel-mkoffset-chip|gel-mkmisprint-chip|gel-mkframe-chip|gel-mkglowline-chip|gel-mkblock-chip|gel-mkhalf-chip|gel-mkspot-chip|gel-mkglass-chip|gel-mkpen-chip|gel-mkquote-chip|gel-mkstar-chip|gel-mkrough-chip|gel-mkhatch-chip|gel-mkfade-chip|gel-mkcapsule-chip|gel-mkribbon-chip|gel-mksticker-chip|gel-eozipper-chip|gel-eobattery-chip|gel-wtwave-chip|gel-wtclown-chip|gel-wtroad-chip|gel-wttitle-chip|gel-wtdrops-chip|gel-wtshell-chip|gel-wtcoral-chip|gel-wtlily-chip|gel-wtsun-chip|gel-wtpebble-chip|gel-wtsparkle-chip|gel-wtskyline-chip|gel-wtripple-chip|gel-wtarch-chip|gel-wtweed-chip|gel-wtfish-chip|gel-wtmenu-chip|gel-wtfilm-chip|gel-wtcloud-chip|gel-wtbeam-chip|gel-wtterra-chip|gel-wtbubble-chip|gel-wtpad-chip|gel-wtfolder-chip|gel-mqcloud-chip|gel-mqscroll-chip|gel-mqcut-chip|gel-mqbrick-chip|gel-mqslant-chip|gel-mqband-chip|gel-mqglint-chip|gel-mqfoam-chip|gel-mqnote-chip|gel-mqpunch-chip|gel-mqcheck-chip|gel-mqscan-chip|gel-mqroller-chip|gel-mqtide-chip|gel-mqcurl-chip|gel-mqseal-chip|gel-mqhalo-chip|gel-mqpebble-chip|gel-mqlaser-chip|gel-mqdusk-chip|gel-hvbar-chip|gel-hvdome-chip|gel-hvring-chip|gel-hvglint-chip|gel-hvbevel-chip|gel-hvunder-chip|gel-hvhalo-chip|gel-hvbubble-chip|gel-hvflag-chip|gel-hvcard-chip|gel-hvdots-chip|gel-hvfade-chip|gel-hvspark-chip|gel-hvlens-chip|gel-hvgem-chip|gel-hwshine-chip|gel-hwlow-chip|gel-hwrim-chip|gel-hwtab-chip|gel-hwsplit-chip|gel-hwbead-chip|gel-hwsweep-chip|gel-hwmirror-chip|gel-hwpearl-chip|gel-hwpin-chip|gel-hwcap-chip|gel-hwtide-chip|gel-hwfrost-chip|gel-hwspot-chip|gel-hwrib-chip|gel-hzbub-chip|gel-hzsplit-chip|gel-hzarrow-chip|gel-hzcloud-chip|gel-hzzebra-chip|gel-hzdrops-chip|gel-hzoffset-chip|gel-hzchev-chip|gel-hzpatch-chip|gel-hzmesh-chip|gel-hyneon-chip|gel-hycolor-chip|gel-hyarrow-chip|gel-hytape-chip|gel-hylasso-chip|gel-hyglit-chip|gel-hyglass-chip|gel-hyfrost-chip|gel-hyruled-chip|gel-hysplat-chip|gel-hystamp-chip|gel-hyrain-chip|gel-hycut-chip|gel-hyemboss-chip|gel-hyscan-chip|gel-hxscrib-chip|gel-hxdouble-chip|gel-hxbleed-chip|gel-hxdot-chip|gel-hxcorner-chip|gel-hxwave-chip|gel-hxribbon-chip|gel-hxbox-chip|gel-hxdotted-chip|gel-hxsunrise-chip|gel-hxlens-chip|gel-hxcrayon-chip|gel-hxfelt-chip|gel-hxgrid-chip|gel-hxroller-chip|gel-hxpixel-chip|gel-hxsticky-chip|gel-hxspray-chip|gel-hxblot-chip|gel-hxfoil-chip|gel-hlband-chip|gel-hlrule-chip|gel-hlbrush-chip|gel-hlneon-chip|gel-hlpencil-chip|gel-hltorn-chip|gel-hlspot-chip|gel-hlsel-chip|gel-hlstrike-chip|gel-hldots-chip|gel-hlfade-chip|gel-hlchalk-chip|gel-amcheck-chip|gel-ampin-chip|gel-amruler-chip|gel-amtag-chip|gel-amarrow-chip|gel-ambook-chip|gel-amdog-chip|gel-ambrack-chip|gel-amcrop-chip|gel-amstamp-chip|gel-amsquig-chip|gel-amquote-chip|gel-amstar-chip|gel-amcircle-chip|gel-ampunch-chip|gel-gloss-chip|gel-glosstube-chip|gel-glossdew-chip|gel-aeropane-chip|gel-aerowindow-chip|gel-aerotab-chip|gel-aerometer-chip|gel-aerobevel-chip|gel-aeroswipe-chip|gel-aerotape-chip|gel-aerotail-chip|gel-aerostack-chip|gel-rim-chip|gel-rimliquid-chip|gel-rimstripe-chip|gel-rimaccent-chip|gel-rimneon-chip|gel-rimfrost-chip|gel-rimdouble-chip|gel-rimdots-chip|gel-rimpearl-chip|gel-rimsteel-chip|gel-rimaurora-chip|gel-rimjelly-chip|gel-rimhail-chip|gel-rhwash-chip|gel-rhneon-chip|gel-rhpencil-chip|gel-rhbrush-chip|gel-rhtape-chip|gel-rhbars-chip|gel-rhdots-chip|gel-rhsel-chip|gel-rhspot-chip|gel-rhchalk-chip|gel-rhcrayon-chip|gel-rhglit-chip|gel-rhwater-chip|gel-rhscrib-chip|gel-rhsticky-chip|gel-rhglow-chip|gel-rhsun-chip|gel-rhbleed-chip|gel-rhcut-chip|gel-rhscan-chip|gel-rharrow-chip|gel-rhgrid-chip|gel-rhhalf-chip|gel-rhwavy-chip|gel-rhbrack-chip|gel-rhribbon-chip|gel-rhburst-chip|gel-rhfoil-chip|gel-rhstamp-chip|gel-rhlens-chip|gel-rimbadge-chip|gel-logo-chip|gel-logoglass-chip|gel-logoribbon-chip|mkt-cp)", "").test(cls):
            return color(last.split("-").pop())
        if regex("^gel-beacon-chip", "").test(cls):
            return COLOR_WORD[last.split("-").pop()] or color(last.split("-").pop())
        if regex("^gel-(ticket|arrow|dogear|keycap)-chip", "").test(cls):
            return color(last.split("-").pop())
        if regex("^aero-tag-chip", "").test(cls):
            return COLOR_WORD[last.replace("tag-chip-", "")] or last
        if regex("^gel-orb", "").test(cls):
            return COLOR_WORD[last.replace("gel-", "")] or last
        if regex("^gel-stone", "").test(cls):
            return {"ru": "Ruby", "cn": "Carnelian", "am": "Amber", "ct": "Citrine", "pd": "Peridot", "em": "Emerald", "jd": "Jade", "tq": "Turquoise", "tz": "Topaz", "sp": "Sapphire", "lp": "Lapis", "at": "Amethyst", "rq": "Rose Quartz", "ox": "Onyx"}[last.replace("gel-st-", "")] or last
        main = cls.split(regex("\\s+", ""))[0].replace(regex("^(effect-|megachip-|gel-chip-|jr-chip-|jr-|dev-chip-|av-chip-|aero-)", ""), "").replace(regex("-", "g"), " ")
        variant = cls.split(regex("\\s+", ""))[1]
        return color(main) + (((" (" + variant.split("-").pop()) + ")") if (variant and (variant.split("-").pop() != main.split(" ").pop())) else "")
    def styleCategories():
        all = HIGHLIGHTS.concat(TRIGGERS).filter(lambda d: (d[3] and (not NEEDS_TYPING.test(d[3]))) and (d[0] != "!#A#"))
        pick = lambda re: all.filter(lambda d: re.test(d[3]))
        @arrow
        def _cbjteo_100(e):
            set = new Set(e.styles.map(lambda x: x.className))
            return [e.name, all.filter(lambda d: set.has(d[3]))]
        @arrow
        def _cbjteo_101(e):
            set = new Set(e.styles.map(lambda x: x.className))
            return [e.name, all.filter(lambda d: set.has(d[3]))]
        cats = [["Highlights", pick(regex("^an-hl an-hl-\\w+$", ""))], ["Gel Underlines", pick(regex("an-s-ul$", ""))], ["Gel Strikes", pick(regex("an-s-st$", ""))], ["Gel Boxes", pick(regex("an-s-bx$", ""))], ["Corner Brackets", pick(regex("an-s-cb$", ""))], ["Gel Selects", pick(regex("an-s-sl$", ""))], ["Color Inks", pick(regex("an-s-ink$", ""))], *AN_STYLES.slice(7).map(lambda x: [x[2], pick(new RegExp(x[1].trim() + "$"))]), ["Dark Gel Chips", pick(regex("^mkt-cp-", ""))], *(window.KeydownPacks.catalog if window.KeydownPacks else []).map(_cbjteo_101), ["Bubble Chips", pick(regex("^gel-bubble-chip", ""))], ["Gloss Pills", pick(regex("^gel-pill-chip", ""))], ["Gel Flags", pick(regex("^gel-flag-chip", ""))], ["Gel Tabs", pick(regex("^gel-tab-chip", ""))], ["Gel Drops", pick(regex("^gel-drop-chip", ""))], ["Gel Splits", pick(regex("^gel-split-chip", ""))], ["Gel Lenses", pick(regex("^gel-lens-chip", ""))], ["Jelly Chips", pick(regex("^jelly-chip", ""))], ["Jelly Bean Chips", pick(regex("^gel-jbean-chip", ""))], ["Gummy Chips", pick(regex("^gel-gummy-chip", ""))], ["Layered Jelly Chips", pick(regex("^gel-jlayer-chip", ""))], ["Jelly Cube Chips", pick(regex("^gel-jcube-chip", ""))], ["Fruit Jelly Chips", pick(regex("^gel-jfruit-chip", ""))], ["Jelly Drop Chips", pick(regex("^gel-jdrop-chip", ""))], ["Swirl Jelly Chips", pick(regex("^gel-jswirl-chip", ""))], ["Jelly Tart Chips", pick(regex("^gel-jtart-chip", ""))], ["Wobble Ring Chips", pick(regex("^gel-jwobble-chip", ""))], ["Glitter Jelly Chips", pick(regex("^gel-jglit-chip", ""))], ["Star Jelly Chips", pick(regex("^gel-jstar-chip", ""))], ["Jelly Egg Chips", pick(regex("^gel-jegg-chip", ""))], ["Jelly Worm Chips", pick(regex("^gel-jworm-chip", ""))], ["Citrus Jelly Chips", pick(regex("^gel-jcitrus-chip", ""))], ["Stripe Jelly Chips", pick(regex("^gel-jstripe-chip", ""))], ["Heart Jelly Chips", pick(regex("^gel-jheart-chip", ""))], ["Jelly Capsule Chips", pick(regex("^gel-jpill-chip", ""))], ["Boba Jelly Chips", pick(regex("^gel-jboba-chip", ""))], ["Molded Jelly Chips", pick(regex("^gel-jmold-chip", ""))], ["Jelly Splat Chips", pick(regex("^gel-jsplat-chip", ""))], ["Frosted Jelly Chips", pick(regex("^gel-jfrost-chip", ""))], ["Ice Jelly Chips", pick(regex("^gel-jice-chip", ""))], ["Glow Jelly Chips", pick(regex("^gel-jglow-chip", ""))], ["Marbled Jelly Chips", pick(regex("^gel-jmarble-chip", ""))], ["Dusk Jelly Chips", pick(regex("^gel-jdusk-chip", ""))], ["Double Wobble Chips", pick(regex("^gel-jdring-chip", ""))], ["Dashed Wobble Chips", pick(regex("^gel-jdash-chip", ""))], ["Drippy Wobble Chips", pick(regex("^gel-jdrip-chip", ""))], ["Beaded Wobble Chips", pick(regex("^gel-jbead-chip", ""))], ["Gel Label Chips", pick(regex("^gel-label-chip", ""))], ["Gel Aqua Chips", pick(regex("^gel-aqua-chip", ""))], ["Gel Glacier Chips", pick(regex("^gel-glacier-chip", ""))], ["Milky Gel Lozenge Chips", pick(regex("^milk-gel", ""))], ["Liquid Pool Chips", pick(regex("^gel-floor-chip", ""))], ["Dual-Edge Glass Lens Chips", pick(regex("^gel-dual-chip", ""))], ["Gel Bingo Chips", pick(regex("^gel-bingo-chip", ""))], ["Gel Game Chips", pick(regex("^gel-game-chip", ""))], ["Sea-Glass Pebble Chips", pick(regex("^sea-glass-chip", ""))], ["Gel Cling Chips", pick(regex("^gel-cling-chip", ""))], ["Aero Prism Capsule Chips", pick(regex("^prism-cap", ""))], ["Aero Jelly Bubble Chips", pick(regex("^jelly-bub", ""))], ["Gel Sweep Chips", pick(regex("^gel-sweep-chip", ""))], ["Gel Stripey Chips", pick(regex("^gel-stripey-chip", ""))], ["Gel Dotty Chips", pick(regex("^gel-dotty-chip", ""))], ["Gel Cushion Chips", pick(regex("^gel-cushion-chip", ""))], ["Gel Aurora Chips", pick(regex("^gel-aurora-chip", ""))], ["Gel Sorbet Chips", pick(regex("^gel-sorbet-chip", ""))], ["Gel Marble Chips", pick(regex("^gel-marble-chip", ""))], ["Gel Pop Chips", pick(regex("^gel-pop-chip", ""))], ["Gel Keyline Chips", pick(regex("^gel-keyline-chip", ""))], ["Gel Leaf Chips", pick(regex("^gel-leaf-chip", ""))], ["Gel Sachet Chips", pick(regex("^gel-sachet-chip", ""))], ["Gel Satin Chips", pick(regex("^gel-satin-chip", ""))], ["Gel Mist Chips", pick(regex("^gel-gmist-chip", ""))], ["Gel Lens Chips", pick(regex("^gel-glens-chip", ""))], ["Gel Glass Chips", pick(regex("^gel-gglass-chip", ""))], ["Gel Pearl Chips", pick(regex("^gel-gpearl-chip", ""))], ["Gel Pool Chips", pick(regex("^gel-gpool-chip", ""))], ["Gel Wave Chips", pick(regex("^gel-gwave-chip", ""))], ["Gel Frost Chips", pick(regex("^gel-gfrost-chip", ""))], ["Gel Halo Chips", pick(regex("^gel-halo-chip", ""))], ["Gel Cell Chips", pick(regex("^gel-cell-chip", ""))], ["Gel Flow Chips", pick(regex("^gel-flow-chip", ""))], ["Gel Dewdrop Chips", pick(regex("^gel-gdew-chip", ""))], ["Gel Air Chips", pick(regex("^gel-gair-chip", ""))], ["Pearl Chips", pick(regex("^gel-pearl-chip", ""))], ["Peppermint Chips", pick(regex("^gel-peppermint-chip", ""))], ["Neon Chips", pick(regex("^gel-neon-chip", ""))], ["Facet Chips", pick(regex("^gel-facet-chip", ""))], ["Lumen Chips", pick(regex("^gel-lumen-chip", ""))], ["Sunray Chips", pick(regex("^gel-sunray-chip", ""))], ["Gleam Chips", pick(regex("^gel-gleam-chip", ""))], ["Crescent Chips", pick(regex("^gel-crescent-chip", ""))], ["Cabochon Chips", pick(regex("^gel-cabochon-chip", ""))], ["Glassbar Chips", pick(regex("^gel-glassbar-chip", ""))], ["Glimmer Chips", pick(regex("^gel-glimmer-chip", ""))], ["Visor Chips", pick(regex("^gel-visor-chip", ""))], ["Dewdrop Chips", pick(regex("^gel-dewdrop-chip", ""))], ["Chrome Chips", pick(regex("^gel-chrome-chip", ""))], ["Gem Chips", pick(regex("^gel-gem-chip", ""))], ["Ember Chips", pick(regex("^gel-ember-chip", ""))], ["Syrup Chips", pick(regex("^gel-syrup-chip", ""))], ["Enamel Chips", pick(regex("^gel-enamel-chip", ""))], ["Soda Chips", pick(regex("^gel-soda-chip", ""))], ["Ripple Chips", pick(regex("^gel-ripple-chip", ""))], ["Peel Chips", pick(regex("^gel-peel-chip", ""))], ["Opal Chips", pick(regex("^gel-opal-chip", ""))], ["Quilt Chips", pick(regex("^gel-quilt-chip", ""))], ["Polka Chips", pick(regex("^gel-polka-chip", ""))], ["Silk Chips", pick(regex("^gel-silk-chip", ""))], ["Vignette Chips", pick(regex("^gel-vignette-chip", ""))], ["Pane Chips", pick(regex("^gel-pane-chip", ""))], ["Flare Chips", pick(regex("^gel-flare-chip", ""))], ["Cap Chips", pick(regex("^gel-cap-chip", ""))], ["Rain Chips", pick(regex("^gel-rain-chip", ""))], ["Slide Chips", pick(regex("^gel-slide-chip", ""))], ["Bokeh Chips", pick(regex("^gel-bokeh-chip", ""))], ["Glint Chips", pick(regex("^gel-glint-chip", ""))], ["Backlit Chips", pick(regex("^gel-backlit-chip", ""))], ["Ring Chips", pick(regex("^gel-ring-chip", ""))], ["Obsidian Chips", pick(regex("^gel-obsidian-chip", ""))], ["Prism Chips", pick(regex("^gel-prism-chip", ""))], ["Tide Chips", pick(regex("^gel-tide-chip", ""))], ["Well Chips", pick(regex("^gel-well-chip", ""))], ["Satin Chips", pick(regex("^gel-satin-chip", ""))], ["Gel Satin Chips", pick(regex("^gel-glaze-chip", ""))], ["Gel Speech", pick(regex("^gel-speech-chip", ""))], ["Gel Speech", pick(regex("^gel-speech-chip", ""))], ["Gel Tickets", pick(regex("^gel-ticket-chip", ""))], ["Gel Arrows", pick(regex("^gel-arrow-chip", ""))], ["Gel Dogears", pick(regex("^gel-dogear-chip", ""))], ["Gel Keycaps", pick(regex("^gel-keycap-chip", ""))], ["Aero Chips", pick(regex("^gel-aero-chip", ""))], ["Aero Glass Chips", pick(regex("^gel-aeroglass-chip", ""))], ["Aero Orb Chips", pick(regex("^gel-aeroorb-chip", ""))], ["Aero Glow Chips", pick(regex("^gel-aeroglow-chip", ""))], ["Aero Ring Chips", pick(regex("^gel-aeroring-chip", ""))], ["Aero Bubble Chips", pick(regex("^gel-aerobubble-chip", ""))], ["Aero Toast Chips", pick(regex("^gel-aerotoast-chip", ""))], ["Aero Notice Chips", pick(regex("^gel-aeronotice-chip", ""))], ["Aero Mark Chips", pick(regex("^gel-aeromark-chip", ""))], ["Check Mark Chips", pick(regex("^gel-amcheck-chip", ""))], ["Pushpin Mark Chips", pick(regex("^gel-ampin-chip", ""))], ["Ruler Mark Chips", pick(regex("^gel-amruler-chip", ""))], ["Price Tag Mark Chips", pick(regex("^gel-amtag-chip", ""))], ["Arrow Mark Chips", pick(regex("^gel-amarrow-chip", ""))], ["Bookmark Mark Chips", pick(regex("^gel-ambook-chip", ""))], ["Dog-ear Mark Chips", pick(regex("^gel-amdog-chip", ""))], ["Bracket Mark Chips", pick(regex("^gel-ambrack-chip", ""))], ["Crop Mark Chips", pick(regex("^gel-amcrop-chip", ""))], ["Stamp Mark Chips", pick(regex("^gel-amstamp-chip", ""))], ["Squiggle Mark Chips", pick(regex("^gel-amsquig-chip", ""))], ["Quote Mark Chips", pick(regex("^gel-amquote-chip", ""))], ["Star Mark Chips", pick(regex("^gel-amstar-chip", ""))], ["Circled Mark Chips", pick(regex("^gel-amcircle-chip", ""))], ["Ticket Punch Mark Chips", pick(regex("^gel-ampunch-chip", ""))], ["Marker Band Chips", pick(regex("^gel-hlband-chip", ""))], ["Double Rule Chips", pick(regex("^gel-hlrule-chip", ""))], ["Brush Wash Chips", pick(regex("^gel-hlbrush-chip", ""))], ["Neon Marker Chips", pick(regex("^gel-hlneon-chip", ""))], ["Pencil Shade Chips", pick(regex("^gel-hlpencil-chip", ""))], ["Torn Strip Chips", pick(regex("^gel-hltorn-chip", ""))], ["Spotlight Chips", pick(regex("^gel-hlspot-chip", ""))], ["Selection Bar Chips", pick(regex("^gel-hlsel-chip", ""))], ["Strike Marker Chips", pick(regex("^gel-hlstrike-chip", ""))], ["Halftone Dots Chips", pick(regex("^gel-hldots-chip", ""))], ["Fade Swipe Chips", pick(regex("^gel-hlfade-chip", ""))], ["Chalk Smudge Chips", pick(regex("^gel-hlchalk-chip", ""))], ["Scribble Fill Chips", pick(regex("^gel-hxscrib-chip", ""))], ["Double Marker Chips", pick(regex("^gel-hxdouble-chip", ""))], ["Ink Bleed Chips", pick(regex("^gel-hxbleed-chip", ""))], ["Dot Pill Chips", pick(regex("^gel-hxdot-chip", ""))], ["Corner Frame Chips", pick(regex("^gel-hxcorner-chip", ""))], ["Wave Glow Chips", pick(regex("^gel-hxwave-chip", ""))], ["Ribbon Banner Chips", pick(regex("^gel-hxribbon-chip", ""))], ["Hand Box Chips", pick(regex("^gel-hxbox-chip", ""))], ["Dotted Pen Chips", pick(regex("^gel-hxdotted-chip", ""))], ["Sunrise Wash Chips", pick(regex("^gel-hxsunrise-chip", ""))], ["Magnifier Chips", pick(regex("^gel-hxlens-chip", ""))], ["Crayon Chips", pick(regex("^gel-hxcrayon-chip", ""))], ["Felt Dashes Chips", pick(regex("^gel-hxfelt-chip", ""))], ["Blueprint Grid Chips", pick(regex("^gel-hxgrid-chip", ""))], ["Paint Roller Chips", pick(regex("^gel-hxroller-chip", ""))], ["Pixel Blocks Chips", pick(regex("^gel-hxpixel-chip", ""))], ["Sticky Tint Chips", pick(regex("^gel-hxsticky-chip", ""))], ["Spray Glow Chips", pick(regex("^gel-hxspray-chip", ""))], ["Ink Blot Chips", pick(regex("^gel-hxblot-chip", ""))], ["Foil Bar Chips", pick(regex("^gel-hxfoil-chip", ""))], ["Neon Tube Underline Chips", pick(regex("^gel-hyneon-chip", ""))], ["Watercolor Chips", pick(regex("^gel-hycolor-chip", ""))], ["Pointer Marker Chips", pick(regex("^gel-hyarrow-chip", ""))], ["Fluorescent Tape Chips", pick(regex("^gel-hytape-chip", ""))], ["Lasso Loop Chips", pick(regex("^gel-hylasso-chip", ""))], ["Glitter Chips", pick(regex("^gel-hyglit-chip", ""))], ["Stained Glass Chips", pick(regex("^gel-hyglass-chip", ""))], ["Frosted Label Chips", pick(regex("^gel-hyfrost-chip", ""))], ["Ruled Line Chips", pick(regex("^gel-hyruled-chip", ""))], ["Ink Splatter Chips", pick(regex("^gel-hysplat-chip", ""))], ["Rubber Stamp Chips", pick(regex("^gel-hystamp-chip", ""))], ["Gradient Marker Chips", pick(regex("^gel-hyrain-chip", ""))], ["Paper Cut-out Chips", pick(regex("^gel-hycut-chip", ""))], ["Letterpress Chips", pick(regex("^gel-hyemboss-chip", ""))], ["Scanner Beam Chips", pick(regex("^gel-hyscan-chip", ""))], ["Bubble Highlight Chips", pick(regex("^gel-hzbub-chip", ""))], ["Two-Tone Split Chips", pick(regex("^gel-hzsplit-chip", ""))], ["Span Arrow Chips", pick(regex("^gel-hzarrow-chip", ""))], ["Cloud Chips", pick(regex("^gel-hzcloud-chip", ""))], ["Caution Stripes Chips", pick(regex("^gel-hzzebra-chip", ""))], ["Droplets Chips", pick(regex("^gel-hzdrops-chip", ""))], ["Offset Shadow Bar Chips", pick(regex("^gel-hzoffset-chip", ""))], ["Chevron Wipe Chips", pick(regex("^gel-hzchev-chip", ""))], ["Stitched Patch Chips", pick(regex("^gel-hzpatch-chip", ""))], ["Aurora Mesh Chips", pick(regex("^gel-hzmesh-chip", ""))], ["Shine Wash Chips", pick(regex("^gel-hwshine-chip", ""))], ["Lower Wash Chips", pick(regex("^gel-hwlow-chip", ""))], ["Rim Light Chips", pick(regex("^gel-hwrim-chip", ""))], ["Glass Tab Chips", pick(regex("^gel-hwtab-chip", ""))], ["Split Capsule Chips", pick(regex("^gel-hwsplit-chip", ""))], ["Specular Bead Chips", pick(regex("^gel-hwbead-chip", ""))], ["Light Sweep Chips", pick(regex("^gel-hwsweep-chip", ""))], ["Mirror Floor Chips", pick(regex("^gel-hwmirror-chip", ""))], ["Pearl Chips", pick(regex("^gel-hwpearl-chip", ""))], ["Aqua Pinstripe Chips", pick(regex("^gel-hwpin-chip", ""))], ["Round Cap Chips", pick(regex("^gel-hwcap-chip", ""))], ["Water Level Chips", pick(regex("^gel-hwtide-chip", ""))], ["Frost Glow Chips", pick(regex("^gel-hwfrost-chip", ""))], ["Spotlight Chips", pick(regex("^gel-hwspot-chip", ""))], ["Ribbed Gloss Chips", pick(regex("^gel-hwrib-chip", ""))], ["Split Gel Bar Chips", pick(regex("^gel-hvbar-chip", ""))], ["Dome Shine Chips", pick(regex("^gel-hvdome-chip", ""))], ["Inner Ring Chips", pick(regex("^gel-hvring-chip", ""))], ["Corner Glints Chips", pick(regex("^gel-hvglint-chip", ""))], ["Bevel Button Chips", pick(regex("^gel-hvbevel-chip", ""))], ["Glossy Underline Chips", pick(regex("^gel-hvunder-chip", ""))], ["Halo Chips", pick(regex("^gel-hvhalo-chip", ""))], ["Speech Pill Chips", pick(regex("^gel-hvbubble-chip", ""))], ["Swallowtail Flag Chips", pick(regex("^gel-hvflag-chip", ""))], ["Gloss Card Chips", pick(regex("^gel-hvcard-chip", ""))], ["Dotted Gloss Chips", pick(regex("^gel-hvdots-chip", ""))], ["Fading Gloss Chips", pick(regex("^gel-hvfade-chip", ""))], ["Sparkle Pill Chips", pick(regex("^gel-hvspark-chip", ""))], ["Lens Chips", pick(regex("^gel-hvlens-chip", ""))], ["Cut Gem Chips", pick(regex("^gel-hvgem-chip", ""))], ["Double Stroke Chips", pick(regex("^gel-mkdouble-chip", ""))], ["Chisel Tip Chips", pick(regex("^gel-mkchisel-chip", ""))], ["Brush Ends Chips", pick(regex("^gel-mkbrush-chip", ""))], ["Torn Ends Chips", pick(regex("^gel-mktorn-chip", ""))], ["Pencil Underline Chips", pick(regex("^gel-mkpencil-chip", ""))], ["Dashed Marker Chips", pick(regex("^gel-mkdash-chip", ""))], ["Neon Marker Chips", pick(regex("^gel-mkneon-chip", ""))], ["Soft Wash Chips", pick(regex("^gel-mkwash-chip", ""))], ["Crossed Out Chips", pick(regex("^gel-mkcross-chip", ""))], ["Dog Ear Chips", pick(regex("^gel-mkdog-chip", ""))], ["Pinned Chips", pick(regex("^gel-mkpin-chip", ""))], ["Stamp Mark Chips", pick(regex("^gel-mkstamp-chip", ""))], ["Triple Underline Chips", pick(regex("^gel-mktriple-chip", ""))], ["Bracket Edges Chips", pick(regex("^gel-mkbracket-chip", ""))], ["Ink Blot Chips", pick(regex("^gel-mkblot-chip", ""))], ["Sweep Out Chips", pick(regex("^gel-mksweep-chip", ""))], ["Sweep In Chips", pick(regex("^gel-mksweepr-chip", ""))], ["Candy Stripe Chips", pick(regex("^gel-mkcandy-chip", ""))], ["Ruled Paper Chips", pick(regex("^gel-mkruled-chip", ""))], ["Graph Paper Chips", pick(regex("^gel-mkgrid-chip", ""))], ["Dot Marker Chips", pick(regex("^gel-mkdots-chip", ""))], ["Zigzag Under Chips", pick(regex("^gel-mkzig-chip", ""))], ["Wavy Under Chips", pick(regex("^gel-mkwave-chip", ""))], ["Wavy Over Chips", pick(regex("^gel-mkwaveup-chip", ""))], ["Measure Ticks Chips", pick(regex("^gel-mktick-chip", ""))], ["Arrow Right Chips", pick(regex("^gel-mkarrow-chip", ""))], ["Arrow Left Chips", pick(regex("^gel-mkarrowl-chip", ""))], ["Hexagon Ends Chips", pick(regex("^gel-mkhex-chip", ""))], ["Round Tab Chips", pick(regex("^gel-mktab-chip", ""))], ["Folder Tab Chips", pick(regex("^gel-mkfolder-chip", ""))], ["Ribbon Notch Chips", pick(regex("^gel-mknotch-chip", ""))], ["Ticket Ends Chips", pick(regex("^gel-mkticket-chip", ""))], ["Pill Outline Chips", pick(regex("^gel-mkoutline-chip", ""))], ["Offset Shadow Chips", pick(regex("^gel-mkoffset-chip", ""))], ["Misprint Chips", pick(regex("^gel-mkmisprint-chip", ""))], ["Inset Frame Chips", pick(regex("^gel-mkframe-chip", ""))], ["Glow Underline Chips", pick(regex("^gel-mkglowline-chip", ""))], ["Heavy Base Chips", pick(regex("^gel-mkblock-chip", ""))], ["Top Half Chips", pick(regex("^gel-mkhalf-chip", ""))], ["Spot Corner Chips", pick(regex("^gel-mkspot-chip", ""))], ["Glass Marker Chips", pick(regex("^gel-mkglass-chip", ""))], ["Pen Dot Chips", pick(regex("^gel-mkpen-chip", ""))], ["Quote Bar Chips", pick(regex("^gel-mkquote-chip", ""))], ["Star Glint Chips", pick(regex("^gel-mkstar-chip", ""))], ["Rough Hand Chips", pick(regex("^gel-mkrough-chip", ""))], ["Hatch Band Chips", pick(regex("^gel-mkhatch-chip", ""))], ["Faded Ends Chips", pick(regex("^gel-mkfade-chip", ""))], ["Capsule Bar Chips", pick(regex("^gel-mkcapsule-chip", ""))], ["Ribbon Bar Chips", pick(regex("^gel-mkribbon-chip", ""))], ["Sticker Mark Chips", pick(regex("^gel-mksticker-chip", ""))], ["Zipper Chips", pick(regex("^gel-eozipper-chip", ""))], ["Battery Cell Chips", pick(regex("^gel-eobattery-chip", ""))], ["Wave Crest Chips", pick(regex("^gel-wtwave-chip", ""))], ["Clownfish Chips", pick(regex("^gel-wtclown-chip", ""))], ["Grass Road Chips", pick(regex("^gel-wtroad-chip", ""))], ["Title Bar Chips", pick(regex("^gel-wttitle-chip", ""))], ["Droplets Chips", pick(regex("^gel-wtdrops-chip", ""))], ["Seashell Chips", pick(regex("^gel-wtshell-chip", ""))], ["Coral Reef Chips", pick(regex("^gel-wtcoral-chip", ""))], ["Lily Pad Chips", pick(regex("^gel-wtlily-chip", ""))], ["Sun Glint Chips", pick(regex("^gel-wtsun-chip", ""))], ["Pebble Shore Chips", pick(regex("^gel-wtpebble-chip", ""))], ["Sparkle Water Chips", pick(regex("^gel-wtsparkle-chip", ""))], ["City Skyline Chips", pick(regex("^gel-wtskyline-chip", ""))], ["Ripple Pool Chips", pick(regex("^gel-wtripple-chip", ""))], ["Glass Arch Chips", pick(regex("^gel-wtarch-chip", ""))], ["Seaweed Chips", pick(regex("^gel-wtweed-chip", ""))], ["Goldfish Chips", pick(regex("^gel-wtfish-chip", ""))], ["Menu Arrow Chips", pick(regex("^gel-wtmenu-chip", ""))], ["Film Road Chips", pick(regex("^gel-wtfilm-chip", ""))], ["Cloud Sky Chips", pick(regex("^gel-wtcloud-chip", ""))], ["Sunbeam Chips", pick(regex("^gel-wtbeam-chip", ""))], ["Terrarium Chips", pick(regex("^gel-wtterra-chip", ""))], ["Bubble Water Chips", pick(regex("^gel-wtbubble-chip", ""))], ["Gel Pad Chips", pick(regex("^gel-wtpad-chip", ""))], ["Folder Tab Chips", pick(regex("^gel-wtfolder-chip", ""))], ["Cloud Wash Chips", pick(regex("^gel-mqcloud-chip", ""))], ["Scroll Ends Chips", pick(regex("^gel-mqscroll-chip", ""))], ["Cut Corners Chips", pick(regex("^gel-mqcut-chip", ""))], ["Brick Wall Chips", pick(regex("^gel-mqbrick-chip", ""))], ["Slant Slab Chips", pick(regex("^gel-mqslant-chip", ""))], ["Band Under Chips", pick(regex("^gel-mqband-chip", ""))], ["Glint Sweep Chips", pick(regex("^gel-mqglint-chip", ""))], ["Foam Ends Chips", pick(regex("^gel-mqfoam-chip", ""))], ["Notebook Page Chips", pick(regex("^gel-mqnote-chip", ""))], ["Punch Card Chips", pick(regex("^gel-mqpunch-chip", ""))], ["Checker Base Chips", pick(regex("^gel-mqcheck-chip", ""))], ["Scan Lines Chips", pick(regex("^gel-mqscan-chip", ""))], ["Paint Roller Chips", pick(regex("^gel-mqroller-chip", ""))], ["Tide Line Chips", pick(regex("^gel-mqtide-chip", ""))], ["Page Curl Chips", pick(regex("^gel-mqcurl-chip", ""))], ["Seal Stamp Chips", pick(regex("^gel-mqseal-chip", ""))], ["Halo Glow Chips", pick(regex("^gel-mqhalo-chip", ""))], ["Pebble Chips", pick(regex("^gel-mqpebble-chip", ""))], ["Laser Line Chips", pick(regex("^gel-mqlaser-chip", ""))], ["Dusk Fade Chips", pick(regex("^gel-mqdusk-chip", ""))], ["Gloss Chips", pick(regex("^gel-gloss-chip", ""))], ["Gloss Tube Chips", pick(regex("^gel-glosstube-chip", ""))], ["Gloss Dew Chips", pick(regex("^gel-glossdew-chip", ""))], ["Aero Pane Chips", pick(regex("^gel-aeropane-chip", ""))], ["Aero Window Chips", pick(regex("^gel-aerowindow-chip", ""))], ["Aero Tab Chips", pick(regex("^gel-aerotab-chip", ""))], ["Aero Meter Chips", pick(regex("^gel-aerometer-chip", ""))], ["Aero Bevel Chips", pick(regex("^gel-aerobevel-chip", ""))], ["Aero Swipe Chips", pick(regex("^gel-aeroswipe-chip", ""))], ["Aero Tape Chips", pick(regex("^gel-aerotape-chip", ""))], ["Aero Tail Chips", pick(regex("^gel-aerotail-chip", ""))], ["Aero Stack Chips", pick(regex("^gel-aerostack-chip", ""))], ["Rim Chips", pick(regex("^gel-rim-chip", ""))], ["Rim Liquid Chips", pick(regex("^gel-rimliquid-chip", ""))], ["Rim Stripe Chips", pick(regex("^gel-rimstripe-chip", ""))], ["Accent Rim Chips", pick(regex("^gel-rimaccent-chip", ""))], ["Rim Neon Chips", pick(regex("^gel-rimneon-chip", ""))], ["Rim Frost Chips", pick(regex("^gel-rimfrost-chip", ""))], ["Rim Double Chips", pick(regex("^gel-rimdouble-chip", ""))], ["Rim Dots Chips", pick(regex("^gel-rimdots-chip", ""))], ["Rim Pearl Chips", pick(regex("^gel-rimpearl-chip", ""))], ["Rim Steel Chips", pick(regex("^gel-rimsteel-chip", ""))], ["Rim Aurora Chips", pick(regex("^gel-rimaurora-chip", ""))], ["Rim Jelly Chips", pick(regex("^gel-rimjelly-chip", ""))], ["Rim Hail Chips", pick(regex("^gel-rimhail-chip", ""))], ["Rim Marker Wash Chips", pick(regex("^gel-rhwash-chip", ""))], ["Rim Neon Tube Chips", pick(regex("^gel-rhneon-chip", ""))], ["Rim Pencil Shade Chips", pick(regex("^gel-rhpencil-chip", ""))], ["Rim Brush Stroke Chips", pick(regex("^gel-rhbrush-chip", ""))], ["Rim Torn Tape Chips", pick(regex("^gel-rhtape-chip", ""))], ["Rim Double Bars Chips", pick(regex("^gel-rhbars-chip", ""))], ["Rim Dotted Pen Chips", pick(regex("^gel-rhdots-chip", ""))], ["Rim Selection Chips", pick(regex("^gel-rhsel-chip", ""))], ["Rim Spotlight Chips", pick(regex("^gel-rhspot-chip", ""))], ["Rim Chalk Chips", pick(regex("^gel-rhchalk-chip", ""))], ["Rim Crayon Chips", pick(regex("^gel-rhcrayon-chip", ""))], ["Rim Glitter Marker Chips", pick(regex("^gel-rhglit-chip", ""))], ["Rim Watercolor Chips", pick(regex("^gel-rhwater-chip", ""))], ["Rim Scribble Chips", pick(regex("^gel-rhscrib-chip", ""))], ["Rim Sticky Tint Chips", pick(regex("^gel-rhsticky-chip", ""))], ["Rim Fluorescent Chips", pick(regex("^gel-rhglow-chip", ""))], ["Rim Sunrise Chips", pick(regex("^gel-rhsun-chip", ""))], ["Rim Ink Bleed Chips", pick(regex("^gel-rhbleed-chip", ""))], ["Rim Paper Cut-out Chips", pick(regex("^gel-rhcut-chip", ""))], ["Rim Scanner Beam Chips", pick(regex("^gel-rhscan-chip", ""))], ["Rim Arrow Tip Chips", pick(regex("^gel-rharrow-chip", ""))], ["Rim Graph Paper Chips", pick(regex("^gel-rhgrid-chip", ""))], ["Rim Halftone Chips", pick(regex("^gel-rhhalf-chip", ""))], ["Rim Wavy Pen Chips", pick(regex("^gel-rhwavy-chip", ""))], ["Rim Corner Brackets Chips", pick(regex("^gel-rhbrack-chip", ""))], ["Rim Ribbon Chips", pick(regex("^gel-rhribbon-chip", ""))], ["Rim Comic Burst Chips", pick(regex("^gel-rhburst-chip", ""))], ["Rim Foil Chips", pick(regex("^gel-rhfoil-chip", ""))], ["Rim Stamp Ink Chips", pick(regex("^gel-rhstamp-chip", ""))], ["Rim Lens Chips", pick(regex("^gel-rhlens-chip", ""))], ["Rim Badge Chips", pick(regex("^gel-rimbadge-chip", ""))], ["Tape Chips", pick(regex("^gel-tape-chip", ""))], ["Wax Seal Chips", pick(regex("^gel-wax-chip", ""))], ["Pixel Chips", pick(regex("^gel-pixel-chip", ""))], ["Candy Cane Chips", pick(regex("^gel-candy-chip", ""))], ["Neon Tube Chips", pick(regex("^gel-tube-chip", ""))], ["Marquee Chips", pick(regex("^gel-marquee-chip", ""))], ["Crystal Chips", pick(regex("^gel-crystal-chip", ""))], ["Washi Tape Chips", pick(regex("^gel-washi-chip", ""))], ["Sticker Chips", pick(regex("^gel-sticker-chip", ""))], ["Holo Foil Chips", pick(regex("^gel-foil-chip", ""))], ["Blueprint Chips", pick(regex("^gel-blueprint-chip", ""))], ["Pebble Chips", pick(regex("^gel-pebble-chip", ""))], ["Ticket Stub Chips", pick(regex("^gel-stub-chip", ""))], ["Logo Chips", pick(regex("^gel-logo-chip", ""))], ["Logo Glass Chips", pick(regex("^gel-logoglass-chip", ""))], ["Logo Ribbon Chips", pick(regex("^gel-logoribbon-chip", ""))], ["Gel Bevels", pick(regex("^gel-sx-chip gel-sx-1 ", ""))], ["Gel Stripes", pick(regex("^gel-sx-chip gel-sx-2 ", ""))], ["Gel Halos", pick(regex("^gel-sx-chip gel-sx-3 ", ""))], ["Gel Dots", pick(regex("^gel-sx-chip gel-sx-4 ", ""))], ["Gel Shelves", pick(regex("^gel-sx-chip gel-sx-5 ", ""))], ["Gel Corners", pick(regex("^gel-sx-chip gel-sx-6 ", ""))], ["Gel Rings", pick(regex("^gel-sx-chip gel-sx-7 ", ""))], ["Gel Frames", pick(regex("^gel-sx-chip gel-sx-8 ", ""))], ["Gel Bands", pick(regex("^gel-sx-chip gel-sx-9 ", ""))], ["Gel Stitches", pick(regex("^gel-sx-chip gel-sx-10 ", ""))], ["Gel Pebbles", pick(regex("^gel-sx-chip gel-sx-11 ", ""))], ["Gel Rulers", pick(regex("^gel-sx-chip gel-sx-12 ", ""))], ["Gel Waves", pick(regex("^gel-sx-chip gel-sx-13 ", ""))], ["Gel Checks", pick(regex("^gel-sx-chip gel-sx-14 ", ""))], ["Gel Bookends", pick(regex("^gel-sx-chip gel-sx-15 ", ""))], ["Gel Sparkles", pick(regex("^gel-sx-chip gel-sx-16 ", ""))], ["Gel Grids", pick(regex("^gel-sx-chip gel-sx-17 ", ""))], ["Gel Insets", pick(regex("^gel-sx-chip gel-sx-18 ", ""))], ["Gel Glows", pick(regex("^gel-sx-chip gel-sx-19 ", ""))], ["Gel Beads", pick(regex("^gel-sx-chip gel-sx-20 ", ""))], ["Tag Chips", pick(regex("^aero-tag-chip", ""))], ["Gel Orbs", pick(regex("^gel-orb", ""))], ["Gel Orbs", pick(regex("^gel-orb", ""))], ["Gel Stones", pick(regex("^gel-stone", ""))], ["Gel Beacons", pick(regex("^gel-beacon-chip", ""))], ["Text Effects", pick(regex("^(spark-text|gel-green-flash|liquid-underline|glossy-border-badge|cyber-glow-spark|liquid-text-glow|embossed-glass-text)$", ""))], ["Effects", pick(regex("^effect-", ""))], ["Megachips & Badges", pick(regex("^(megachip-|aero-glass-badge|gel-chip-|droplet-)", ""))], ["Dev & Journal", pick(regex("^(dev-|av-|jr-)", ""))]]
        const ORDER = ["red", "orange", "gold", "yellow", "lime", "green", "turquoise", "teal", "cyan", "blue", "purple", "pink", "white", "fog", "slate", "black"]
        js(r"""return cats.filter((c) => c[1].length).map(([name, list]) => ({ name, styles: list.map((d) => ({ tag: d[2], cls: d[3], open: d[0], close: d[1], label: styleName(d) }))
            .sort((x, y) => { const a = ORDER.indexOf(x.label.toLowerCase()), b = ORDER.indexOf(y.label.toLowerCase()); return a >= 0 && b >= 0 ? a - b : 0; }) }));""")
    # Wrap the selection (or drop a "Text" placeholder at the caret) in a style
    def applyStyle(range, tag, cls):
        sel = window.getSelection()
        el = document.createElement(tag if ((tag == "span") or (tag == "mark")) else (tag or "span"))
        if cls:
            el.className = cls
        el.setAttribute("spellcheck", "false")
        if range.collapsed:
            el.textContent = "Text"
        else:
            el.appendChild(range.extractContents())
        range.insertNode(el)
        r = document.createRange()
        r.selectNodeContents(el)
        sel.removeAllRanges()
        sel.addRange(r)
        try:
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
        except Exception as e:
            pass
    # The ribbon menu: categories first, then that category's styles drawn as live previews
    def styleMenu(OS, anchor, openPane):
        cv = document.getElementById("wysiwyg-canvas")
        sel = window.getSelection()
        saved = sel.getRangeAt(0).cloneRange() if ((sel.rangeCount and cv) and cv.contains(sel.anchorNode)) else None
        @arrow
        def _cbjteo_102(cat):
            items = [{"header": ((cat.name + " (") + cat.styles.length) + ")"}]
            @arrow
            def _cbjteo_103(st):
                b = document.createElement("button")
                b.type = "button"
                b.className = "os-mitem kd-style-pick"
                b.title = (st.open + "text") + st.close
                b.innerHTML = (((((((("<span class=\"os-mlabel\"><" + ("mark" if (st.tag == "mark") else st.tag)) + (((" class=\"" + st.cls) + "\"") if st.cls else "")) + ">") + esc(st.label)) + "</") + ("mark" if (st.tag == "mark") else st.tag)) + "></span><span class=\"os-mkbd\">") + esc((st.open + "…") + st.close)) + "</span>"
                b.addEventListener("mousedown", lambda e: e.preventDefault())
                @arrow
                def _cbjteo_104():
                    OS.closeMenu()
                    if not saved:
                        OS.toast("Click in the page (or select some text) first, then pick a style!")
                        return
                    applyStyle(saved, st.tag, st.cls)
                b.addEventListener("click", _cbjteo_104)
                items.push({"node": b})
            cat.styles.forEach(_cbjteo_103)
            items.push({"sep": True}, {"label": "← All categories", "icon": "chevLeft", "run": lambda: setTimeout(lambda: OS.openMenu(anchor, cats(), {"cls": "kd-style-menu"}), 0)})
            setTimeout(lambda: OS.openMenu(anchor, items, {"cls": "kd-style-menu"}), 0)
        showCat = _cbjteo_102
        cats = lambda: styleCategories().map(lambda c: {"label": c.name, "hint": c.styles.length + " styles", "icon": "sparkle", "run": lambda: showCat(c)}).concat([{"sep": True}, {"label": "Open the Format pane", "icon": "layout", "run": lambda: openPane()}] if openPane else [])
        return cats()
    # How OpenDB's pieces look inside Writeout and Bitbook's editor
    if (((typeof(document)) != "undefined") and document.head) and (not document.getElementById("kd-doc-style")):
        const st = document.createElement("style")
        st.id = "kd-doc-style"
        st.textContent = (".kd-tpl{display:inline-block;padding:0 6px;border-radius:999px;font-size:.8em;font-style:italic;background:rgba(56,189,248,.14);color:#0369a1;user-select:none}" + ".kd-tpl-block{display:block;margin:6px 0;padding:8px 12px;border-radius:10px;border-left:6px solid #f28500;background:#fff9f2;color:#5b3a00;font-style:normal;font-size:.95em}") + ".kd-figure{margin:10px 0;text-align:center}.kd-figure img,.kd-figure video{max-width:100%;border-radius:10px}.kd-figure audio{width:min(480px,100%)}.kd-style-menu{max-height:min(70vh,560px);overflow:auto}.kd-style-pick .os-mlabel{line-height:2}::highlight(kd-problem){background-color:rgba(239,68,68,.25);text-decoration:wavy underline #dc2626}.kd-figure figcaption{font-size:.85em;opacity:.75;margin-top:4px}"
        document.head.appendChild(st)
    # -# subtext: Enter at the end of a subtext line starts a normal line (the browser would copy the subtext look to the next line)
    if ((typeof(document)) != "undefined") and (not root.__kdSubtextEnter):
        root.__kdSubtextEnter = True
        # kd-subtext-enter
        def _cbjteo_105(e):
            if e.inputType != "insertParagraph":
                return
            sel = window.getSelection()
            if (not sel) or (not sel.rangeCount):
                return
            n = sel.anchorNode
            el = n and (n if (n.nodeType == 1) else n.parentElement)
            sub = (el and el.closest) and el.closest(".kd-subtext")
            if (not sub) or (not sub.isContentEditable):
                return
            e.preventDefault()
            range = sel.getRangeAt(0)
            rest = document.createRange()
            rest.selectNodeContents(sub)
            rest.setStart(range.endContainer, range.endOffset)
            frag = rest.extractContents()
            d = document.createElement("div")
            if sub.hasAttribute("contenteditable"):
                d.setAttribute("contenteditable", sub.getAttribute("contenteditable"))
            d.appendChild(frag)
            if not d.textContent.replace(regex("\\u200b", "g"), ""):
                d.textContent = ""
                d.appendChild(document.createElement("br"))
            if not sub.textContent.replace(regex("\\u200b", "g"), ""):
                sub.appendChild(document.createElement("br"))
            sub.after(d)
            r = document.createRange()
            r.setStart(d, 0)
            r.collapse(True)
            sel.removeAllRanges()
            sel.addRange(r)
            sub.dispatchEvent(new Event("input", {"bubbles": True}))
        document.addEventListener("beforeinput", _cbjteo_105, True)
    # =====================================================================
    # RECALL KEYDOWN: a search box for every Keydown style and its syntax. Type a bit of syntax (#R#, !!, @neon...) or a name (rim chip, wavy,
    # jelly) and the matching styles show up drawn as they will look, each with the syntax to write. Enter (or a click) puts the style into the
    # page or the Source text, Copy keeps just the syntax. Searches: the style catalog, the core syntax, Poolside styles and Unique Styles!
    # Open it with the "Recall" button next to Keydown Styles or with Ctrl+Alt+J (Ctrl+J opens it too, and Ask Lib is a button inside).
    # =====================================================================
    RC_RECENT_KEY = "radii_recall_recent_v1"
    CORE_SYNTAX = [["Bold", "**text**", "**Bold words**", "Strong text"], ["Italic", "*text*", "*Slanted words*", "Emphasis"], ["Inline code", "`text`", "`code`", "Monospace words"], ["Underline", "__text__", "__Underlined__", "A plain underline"], ["Wavy underline", "~_text_~", "~_Wavy_~", "A wavy line under the words"], ["Strikethrough", "-_text_-", "-_Struck out_-", "A line through the words"], ["Heading 1", "# Heading", "# Heading one", "The biggest heading"], ["Heading 2", "## Heading", "## Heading two", "Second level"], ["Heading 3", "### Heading", "### Heading three", "Third level"], ["Heading 4", "#### Heading", "#### Heading four", "Fourth level"], ["Heading 5", "##### Heading", "##### Heading five", "Fifth level"], ["Heading 6", "###### Heading", "###### Heading six", "Sixth level"], ["Mega header", "#= Title", "#= Mega", "An extra big title"], ["Subtext", "-# small text", "-# A quiet small line", "A small, dim line"], ["Highlight pen", "#R#text##", "#R#Marked words##", "A gel highlight; the letter picks the color (R O Y G L T C B PR PK SL)"], ["Color Ink", "#R(text)", "#R(Red words)", "Words written in a color"], ["Chip", "#C#text#", "#C#a chip#", "A gel chip in a color"], ["Spoiler", "*sp(text)", "*sp(hidden words)", "Hidden until clicked"], ["Badge", "{badge Words | color | style | icon}", "{badge New | green}", "A little label with a color and an icon"], ["Quote", "> text", "> A quote", "A blockquote"], ["Callout quote", "!> text", "!> Careful!", "A quote styled as a warning (also ?> >> %> and more)"], ["Checkbox (to do)", "- [ ] text", "- [ ] Buy milk", "A checkbox item you can tick"], ["Checkbox (done)", "- [x] text", "- [x] Buy milk", "A ticked checkbox item"], ["Bullet", "- item", "- First\n- Second", "A bullet list (also + . ~ = as other bullet marks)"], ["Indent", "| text", "| Indented line", "One indent step"], ["Divider", "---", "---", "A horizontal line"], ["Styled divider", "::divider{style|Title}", "::divider{gel|Title}", "A decorated divider with a title"], ["Page break", "::pagebreak", "::pagebreak", "Start a new page"], ["Blank box", "::blank", "::blank", "A fill-in box"], ["Table of contents", "::toc", "::toc", "A contents list of your headings"], ["Table", "| a | b |", "| Name | Score |\n| Ada | 10 |", "A table with pipes"], ["Code block", "```lang", "```js\nlet x = 1;\n```", "A fenced code block; add {style|Title} for a styled one"], ["Poolside style", "@id-1@text@", "@plripple-1@Poolside@", "Any Poolside or Unique style: @family-colorway@words@"], ["Keyboard keys", "{key Ctrl+Shift+P}", "{key Ctrl+Shift+P}", "Keycaps for a shortcut: write the keys with + between them", "Ctrl+Shift+P"], ["Keyboard key (one)", "{key Enter}", "{key Enter}", "A single keycap", "Enter"], ["Keyboard key (kbd tag)", "{kbd}K{/kbd}", "{kbd}K{/kbd}", "Any words as a keycap, closed with {/kbd}", "K"], ["Copy shortcut", "{key Ctrl+C}", "{key Ctrl+C}", "Keycaps for Copy", "Ctrl+C"], ["Paste shortcut", "{key Ctrl+V}", "{key Ctrl+V}", "Keycaps for Paste", "Ctrl+V"], ["Undo shortcut", "{key Ctrl+Z}", "{key Ctrl+Z}", "Keycaps for Undo", "Ctrl+Z"], ["Save shortcut", "{key Ctrl+S}", "{key Ctrl+S}", "Keycaps for Save", "Ctrl+S"], ["Find shortcut", "{key Ctrl+F}", "{key Ctrl+F}", "Keycaps for Find", "Ctrl+F"], ["Mac command key", "{key Cmd+Shift+4}", "{key Cmd+Shift+4}", "Keycaps with the Command key", "Cmd+Shift+4"], ["Escape key", "{key Esc}", "{key Esc}", "The Escape keycap", "Esc"]]
    rcIndex = None
    rcUnique = None
    rcOpen = None
    rcEsc = lambda s: String(s).replace(regex("[&<>\"]", "g"), lambda c: {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;"}[c])
    rcPretty = lambda s: String(s).replace(regex("(^|[-_ ])([a-z])", "g"), lambda m, a, b: (" " if ((a == "-") or (a == "_")) else a) + b.toUpperCase())
    # quick things to drop in: dates and times, little labels, starters, arrows, symbols, math, money and emoji (Ctrl+J > Snippets)
    @arrow
    def _cbjteo_106():
        D = lambda: new Date()
        pad = lambda n: String(n).padStart(2, "0")
        out = []
        add = lambda cat, name, syn, extra: out.push(Object.assign({"cat": cat, "name": name, "syn": syn}, extra or {}))
        # dates and times are worked out when you insert them
        dyn = lambda cat, name, fn: add(cat, name, fn(), {"dyn": fn})
        dyn("Dates and time", "Today's date", lambda: D().toLocaleDateString(undefined, {"weekday": "long", "year": "numeric", "month": "long", "day": "numeric"}))
        dyn("Dates and time", "Short date", lambda: D().toLocaleDateString())
        dyn("Dates and time", "Date as 2026-12-31", lambda: (((D().getFullYear() + "-") + pad(D().getMonth() + 1)) + "-") + pad(D().getDate()))
        dyn("Dates and time", "Time now", lambda: D().toLocaleTimeString(undefined, {"hour": "numeric", "minute": "2-digit"}))
        dyn("Dates and time", "Date and time", lambda: D().toLocaleString(undefined, {"dateStyle": "medium", "timeStyle": "short"}))
        dyn("Dates and time", "Weekday", lambda: D().toLocaleDateString(undefined, {"weekday": "long"}))
        dyn("Dates and time", "Month and year", lambda: D().toLocaleDateString(undefined, {"month": "long", "year": "numeric"}))
        dyn("Dates and time", "Tomorrow", lambda: new Date(Date.now() + 864e5).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"}))
        dyn("Dates and time", "Next week", lambda: new Date(Date.now() + (7 * 864e5)).toLocaleDateString(undefined, {"weekday": "long", "month": "short", "day": "numeric"}))
        # little labels written as chips
        js(r"""[['TODO', 'O'], ['NOTE', 'B'], ['IDEA', 'Y'], ['WARNING', 'R'], ['DONE', 'G'], ['IMPORTANT', 'PR'], ['FIXME', 'R'], ['DRAFT', 'SL'], ['NEW', 'C'], ['BETA', 'PK'], ['FYI', 'T'], ['REVIEW', 'GL'], ['BLOCKED', 'R'], ['IN PROGRESS', 'O'], ['LATER', 'FG']].forEach(([w, c]) => add('Labels', w + ' label', '#' + c + '#' + w + '#'));""")
        # starters
        add("Templates", "Action item", "- [ ] Name: what needs doing (due Friday)", {"ph": "what needs doing"})
        add("Templates", "Meeting line", "**Meeting:** Title · Date · Who is there", {"ph": "Title"})
        add("Templates", "Pros and cons", "**Pros:** this is good · **Cons:** this is not", {"ph": "this is good"})
        add("Templates", "Decision", "**Decision:** what we chose, because why", {"ph": "what we chose"})
        add("Templates", "Question and answer", "**Q:** the question · **A:** the answer", {"ph": "the question"})
        add("Templates", "Quote with author", "> \"A quote goes here\" — Author", {"ph": "A quote goes here"})
        add("Templates", "Link", "[link words](https://example.com)", {"ph": "link words"})
        add("Templates", "Picture", "![what the picture shows](https://example.com/picture.png)", {"ph": "what the picture shows"})
        add("Templates", "Email link", "[Write to me](mailto:name@example.com)", {"ph": "Write to me"})
        add("Templates", "Signature", "— Your name", {"ph": "Your name"})
        add("Templates", "Rating with stars", "★★★★☆ four out of five")
        add("Templates", "Progress bar", "▰▰▰▰▱▱ 66%")
        add("Templates", "Lorem ipsum", "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.")
        add("Templates", "Placeholder name", "Alex Morgan")
        add("Templates", "Zero width break", "​")
        # symbols
        sym = lambda cat, list: list.split(" ").forEach(lambda s: add(cat, s + " symbol", s))
        sym("Arrows", "→ ← ↑ ↓ ↔ ⇒ ⇐ ⇔ ➜ ↩ ↪ ⟶ ⟵ ↗ ↘")
        sym("Symbols", "✓ ✔ ✗ ✘ ★ ☆ ♥ ♡ • ◦ … — – © ® ™ § ¶ † ‡ № ✦ ✧ ❖ ☀ ☾ ☁ ✿")
        sym("Math", "± × ÷ ≈ ≠ ≤ ≥ ∞ π √ ∑ ∆ µ ° ² ³ ½ ¼ ¾ ‰ ∈ ∩ ∪ ⊂ ∀ ∃ ¬ ∴")
        sym("Money", "€ £ ¥ ¢ ₹ ₩ ₽ ฿ ₿ ¤")
        sym("Emoji", "😀 😂 🙂 😍 😎 🤔 😢 😡 👍 👎 👏 🙌 🎉 ❤️ 💔 ✅ ❌ ⚠️ 💡 🔥 ⭐ 🚀 📌 📎 📝 📅 🔒 🔑 ☕ 🍕 🎵 🌈")
        return out
    SNIPPETS = _cbjteo_106()
    rcBase = None
    def rcBuild():
        if rcBase:
            return rcBase
        out = []
        try:
            @arrow
            def _cbjteo_108(cat):
                @arrow
                def _cbjteo_109(st):
                    syn = (st.open + "text") + st.close
                    out.push({"k": (("c:" + st.cls) + "|") + st.open, "src": "styles", "name": st.label, "cat": cat.name, "syn": syn, "open": st.open, "close": st.close, "tag": st.tag, "cls": st.cls, "hay": ((((((st.label + " ") + cat.name) + " ") + st.cls) + " ") + syn).toLowerCase()})
                return cat.styles.forEach(_cbjteo_109)
            styleCategories().forEach(_cbjteo_108)
        except Exception as e:
            console.error("[Recall] catalog", e)
        CORE_SYNTAX.forEach(lambda c, i: out.push({"k": "s:" + i, "src": "syntax", "name": c[0], "cat": "Core syntax", "syn": c[1], "sample": c[2], "note": c[3], "ph": c[4] or None, "hay": (((((c[0] + " syntax core ") + c[1]) + " ") + c[3]) + (" keyboard key keycap shortcut" if c[4] else "")).toLowerCase()}))
        SNIPPETS.forEach(lambda c, i: out.push({"k": "n:" + i, "src": "snippet", "name": c.name, "cat": c.cat, "syn": c.syn, "sample": (c.syn.slice(0, 60) + "…") if (c.syn.length > 60) else c.syn, "ph": c.ph or None, "dyn": c.dyn or None, "hay": ((((c.name + " ") + c.cat) + " snippet ") + c.syn).toLowerCase()}))
        fams = (root.PSL_DATA and root.PSL_DATA.fams) or []
        cols = (root.PSL_DATA and root.PSL_DATA.cols) or {}
        @arrow
        def _cbjteo_111(f):
            @arrow
            def _cbjteo_112(pal, i):
                id = (f[0] + "-") + (i + 1)
                out.push({"k": "p:" + id, "src": "poolside", "name": (f[1] + " · ") + pal, "cat": cols[f[3]] or "Poolside", "syn": ("@" + id) + "@Text@", "tag": "span", "cls": (("us-chip us-" + f[0]) + " us-") + id, "hay": ((((((f[1] + " ") + pal) + " ") + id) + " poolside ") + (cols[f[3]] or "")).toLowerCase()})
            return f[2].forEach(_cbjteo_112)
        fams.forEach(_cbjteo_111)
        rcBase = out
        rcIndex = out
        return out
    # EVERYTHING the Keydown article lists (7,000+ tags: every chip cousin, Mark chip, Jelly design...): its bullets look like  * `++R?text++` ++R?red++
    rcDocs = None
    def rcLoadDocs(done):
        if rcDocs:
            done()
            return
        @arrow
        def _cbjteo_113(n):
            try:
                return new URL("../opendb/data/entries/" + n, SCRIPT).href
            except Exception as e:
                return "../opendb/data/entries/" + n
        rel = _cbjteo_113
        @arrow
        def _cbjteo_118(n):
            @arrow
            def _cbjteo_119(r):
                if not r.ok:
                    raise new Error(r.status)
                return r.text()
            @arrow
            def _cbjteo_121():
                @arrow
                def _cbjteo_122(r):
                    if not r.ok:
                        raise new Error(r.status)
                    return r.text()
                return fetch("https://radii-office.com/opendb/data/entries/" + n).then(_cbjteo_122)
            return fetch(rel(n)).then(_cbjteo_119).catch(_cbjteo_121)
        grab = _cbjteo_118
        @arrow
        def _cbjteo_123(texts):
            const have = new Set(rcBuild().map(lambda e: e.syn))
            rcDocs = []
            @arrow
            def _cbjteo_124(t):
                head = "Keydown docs"
                @arrow
                def _cbjteo_125(line):
                    m = regex("^#{2,3} (.+)$", "").exec(line)
                    if m:
                        head = m[1].replace(regex("\\{[^}]*\\}", "g"), "").trim()
                        return
                    # bullets that name several tags in one line: take every {tag ...} and ::block, with a placeholder to select
                    if regex("^\\* ", "").test(line) and regex("`\\{|`::", "").test(line):
                        const closes = regex("\\{\\/[a-z]+\\}", "").test(line)
                        for sp in line.matchAll(regex("`(\\{[^`]+\\}|::[^`]+)`", "g")):
                            const code = sp[1]
                            if have.has(code) or (code.length > 70):
                                continue
                            let e = None
                            const pair = regex("^\\{([a-z]+)\\}$", "").exec(code)
                            const withArg = regex("^\\{([a-z]+) ([^}]+)\\}$", "").exec(code)
                            const block = regex("^::([a-z]+)(?: (.+))?$", "").exec(code)
                            if pair and closes:
                                const nm = pair[1]
                                e = {"open": ("{" + nm) + "}", "close": ("{/" + nm) + "}", "syn": ((("{" + nm) + "}text{/") + nm) + "}", "sample": ((("{" + nm) + "}Sample{/") + nm) + "}", "name": rcPretty(nm) + " text tag"}
                            elif withArg:
                                e = {"syn": code, "ph": withArg[2].split(" | ")[0].trim(), "sample": code, "name": rcPretty(withArg[1]) + " tag"}
                            elif block and block[2]:
                                e = {"syn": code, "ph": block[2].trim(), "sample": code, "name": rcPretty(block[1]) + " block"}
                            if not e:
                                continue
                            have.add(code)
                            rcDocs.push(Object.assign({"k": "d:" + code, "src": "docs", "cat": head, "hay": ((((head + " ") + code) + " docs ") + ("keyboard key keycap" if regex("\\{key|\\{kbd", "").test(code) else "")).toLowerCase()}, e))
                    m = regex("^\\* `([^`]+)`(?: (.*))?$", "").exec(line)
                    if not m:
                        return
                    const code = m[1]
                    rest = m[2] or ""
                    if (((rest.indexOf("`") >= 0) or regex("-N@", "").test(code)) or have.has(code)) or (code.length > 80):
                        return
                    have.add(code)
                    i = code.indexOf("text")
                    const nm = regex("([A-Za-z][A-Za-z0-9 '\\-]*[A-Za-z0-9])\\W*$", "").exec(rest)
                    const e = {"k": "d:" + code, "src": "docs", "name": ((rcPretty(nm[1].trim()) + " · ") if nm else "") + head.replace(regex(" chips$", "i"), " chip"), "cat": head, "syn": code, "hay": (((((head + " ") + code) + " ") + rest) + " docs").toLowerCase()}
                    if i >= 0:
                        e.open = code.slice(0, i)
                        e.close = code.slice(i + 4)
                        e.sample = code.replace("text", "Sample")
                    else:
                        e.sample = rest or code
                    rcDocs.push(e)
                String(t).replace(regex("\\r", "g"), "").split("\n").forEach(_cbjteo_125)
            texts.forEach(_cbjteo_124)
            rcIndex = rcBuild().concat(rcUnique or [], rcDocs)
            done()
        Promise.all(["keydown.kd", "poolside-keydown.kd"].map(lambda n: grab(n).catch(lambda: ""))).then(_cbjteo_123)
    def rcLoadUnique(done):
        if rcUnique:
            done()
            return
        @arrow
        def _cbjteo_126():
            try:
                return new URL("unique-styles.css", SCRIPT).href
            except Exception as e:
                return "unique-styles.css"
        sheet = _cbjteo_126()
        if not document.querySelector("link[href*=\"unique-styles.css\"]"):
            const l = document.createElement("link")
            l.rel = "stylesheet"
            l.href = sheet
            document.head.appendChild(l)
        @arrow
        def _cbjteo_128(u):
            @arrow
            def _cbjteo_129(r):
                if not r.ok:
                    raise new Error(r.status)
                return r.json()
            return fetch(u).then(_cbjteo_129)
        grab = _cbjteo_128
        @arrow
        def _cbjteo_130():
            try:
                return new URL("../omicron/unique-styles.json", SCRIPT).href
            except Exception as e:
                return "../omicron/unique-styles.json"
        rel = _cbjteo_130()
        @arrow
        def _cbjteo_131(list):
            rcUnique = []
            @arrow
            def _cbjteo_133(f):
                @arrow
                def _cbjteo_134(pal, i):
                    id = (f[0] + "-") + (i + 1)
                    rcUnique.push({"k": "u:" + id, "src": "unique", "name": (f[1] + " · ") + pal, "cat": "Unique Styles" + ((" · " + rcPretty(f[3])) if (f[3] and (f[3] != "regular")) else ""), "syn": ("@" + id) + "@Text@", "tag": "span", "cls": (("us-chip us-" + f[0]) + " us-") + id, "hay": ((((((f[1] + " ") + pal) + " ") + id) + " unique ") + (f[3] or "")).toLowerCase()})
                return f[2].forEach(_cbjteo_134)
            list.forEach(_cbjteo_133)
            rcIndex = rcBuild().concat(rcUnique, rcDocs or [])
            done()
        @arrow
        def _cbjteo_135():
            rcUnique = []
            done()
        grab(rel).catch(lambda: grab("https://radii-office.com/omicron/unique-styles.json")).then(_cbjteo_131).catch(_cbjteo_135)
    # how well an entry matches: higher is better, 0 is no match
    def rcScore(e, q, ql, tokens):
        syn = e.syn.toLowerCase()
        s = 0
        if e.open and e.open.startsWith(q):
            s = 100 - Math.min(40, Math.abs(e.open.length - q.length) * 3)
        elif e.syn.startsWith(q):
            s = 95
        elif syn.startsWith(ql):
            s = 85
        if e.name.toLowerCase() == ql:
            s = Math.max(s, 98)
        elif e.name.toLowerCase().startsWith(ql):
            s = Math.max(s, 80)
        if (not s) and tokens.every(lambda t: e.hay.indexOf(t) >= 0):
            s = (40 + (20 if (e.name.toLowerCase().indexOf(tokens[0]) == 0) else 0)) - (5 if ((e.src == "poolside") or (e.src == "unique")) else 0)
        return s
    def rcRecent():
        try:
            const a = JSON.parse(localStorage.getItem(RC_RECENT_KEY) or "[]")
            return a if Array.isArray(a) else []
        except Exception as e:
            return []
    def rcRemember(k):
        try:
            localStorage.setItem(RC_RECENT_KEY, JSON.stringify([k].concat(rcRecent().filter(lambda x: x != k)).slice(0, 12)))
        except Exception as e:
            pass
    def rcPreview(e):
        if e.sample != None:
            try:
                return inline(e.sample, {"notes": {}})
            except Exception as x:
                return rcEsc(e.sample)
        t = "mark" if (e.tag == "mark") else (e.tag or "span")
        return (((("<" + t) + (((" class=\"" + rcEsc(e.cls)) + "\"") if e.cls else "")) + " spellcheck=\"false\">Sample</") + t) + ">"
    # what goes around the placeholder word: { pre, inner, post }. inner is null when the entry has no placeholder (it is typed as is)
    def rcParts(e, chosen):
        if e.dyn:
            return {"pre": e.dyn(), "inner": None, "post": ""}
        if e.ph and (e.syn.indexOf(e.ph) >= 0):
            const q = e.syn.indexOf(e.ph)
            return {"pre": e.syn.slice(0, q), "inner": chosen or e.ph, "post": e.syn.slice(q + e.ph.length)}
        if e.src == "syntax":
            const i = e.syn.indexOf("text")
            return {"pre": e.syn.slice(0, i), "inner": chosen or "text", "post": e.syn.slice(i + 4)} if (i >= 0) else {"pre": e.syn, "inner": None, "post": ""}
        if e.src == "snippet":
            return {"pre": e.syn, "inner": None, "post": ""}
        if (e.src == "docs") and (e.open == None):
            return {"pre": e.syn, "inner": None, "post": ""}
        k = e.syn.indexOf("Text")
        return {"pre": e.open if (e.open != None) else e.syn.slice(0, k), "inner": chosen or "Text", "post": e.close if (e.close != None) else e.syn.slice(k + 4)}
    # Source mode keeps the page as text in its own box: put the tag at the cursor and select its "Text" part, ready to type over
    def rcInsertSource(e, ta):
        start = ta.selectionStart
        end = ta.selectionEnd
        p = rcParts(e, ta.value.slice(start, end))
        text = (p.pre + (p.inner or "")) + p.post
        ta.focus()
        ta.setSelectionRange(start, end)
        ok = False
        try:
            ok = document.execCommand("insertText", False, text)
        except Exception as x:
            ok = False
        if not ok:
            ta.setRangeText(text, start, end, "end")
            ta.dispatchEvent(new Event("input", {"bubbles": True}))
        a = start + p.pre.length
        if p.inner:
            ta.setSelectionRange(a, a + p.inner.length)
        else:
            ta.setSelectionRange(start + text.length, start + text.length)
        return True
    def rcInsert(e, saved):
        cv = document.getElementById("wysiwyg-canvas")
        mode = root.KdModes.get() if (root.KdModes and root.KdModes.get) else "visual"
        if mode == "source":
            const ta = document.querySelector("textarea[aria-label=\"Page source (Keydown text)\"]")
            if ta:
                return rcInsertSource(e, ta)
        if not cv:
            return False
        cv.focus()
        sel = window.getSelection()
        if saved:
            sel.removeAllRanges()
            sel.addRange(saved)
        if (not sel.rangeCount) or (not cv.contains(sel.anchorNode)):
            const r = document.createRange()
            r.selectNodeContents(cv)
            r.collapse(False)
            sel.removeAllRanges()
            sel.addRange(r)
        range = sel.getRangeAt(0)
        if ((mode != "source") and (e.cls != None)) and e.tag:
            applyStyle(range, e.tag, e.cls)
            return True
        chosen = "" if range.collapsed else range.toString()
        # the placeholder word is followed by an invisible marker so it can be found again (even after the tag turns into formatting) and selected: type to replace it
        MARK = "​"
        p = rcParts(e, chosen)
        document.execCommand("insertText", False, (p.pre + ((p.inner + MARK) if p.inner else "")) + p.post)
        if (((e.src == "docs") or (e.src == "poolside")) or (e.src == "unique")) or (e.src == "snippet"):
            try:
                formatLine(cv)
            except Exception as x:
                pass
        if p.inner:
            selectMarked(cv, p.inner.length, MARK)
        return True
    # find the invisible marker, select the word in front of it (the "Text" part) and drop the marker
    def selectMarked(cv, len, MARK):
        w = document.createTreeWalker(cv, NodeFilter.SHOW_TEXT)
        hit = None
        while w.nextNode():
            if w.currentNode.nodeValue.indexOf(MARK) >= 0:
                hit = w.currentNode
        if not hit:
            return
        v = hit.nodeValue
        at = v.lastIndexOf(MARK)
        hit.nodeValue = v.slice(0, at) + v.slice(at + 1)
        r = document.createRange()
        r.setStart(hit, Math.max(0, at - len))
        r.setEnd(hit, at)
        sel = window.getSelection()
        sel.removeAllRanges()
        sel.addRange(r)
        cv.dispatchEvent(new Event("input", {"bubbles": True}))
    def recallOpen():
        if rcOpen:
            rcOpen.focusInput()
            return
        cv = document.getElementById("wysiwyg-canvas")
        sel = window.getSelection()
        saved = sel.getRangeAt(0).cloneRange() if ((sel.rangeCount and cv) and cv.contains(sel.anchorNode)) else None
        if not document.getElementById("kd-recall-css"):
            const st = document.createElement("style")
            st.id = "kd-recall-css"
            st.textContent = ((((((((((((((((((("#kd-recall{position:fixed;inset:0;z-index:2147482500;display:flex;justify-content:center;align-items:flex-start;padding:9vh 16px 16px;background:rgba(8,10,20,.5);-webkit-backdrop-filter:blur(6px);backdrop-filter:blur(6px);font-family:\"Inter\",\"Segoe UI\",system-ui,sans-serif;animation:rcIn .18s ease both}" + "@keyframes rcIn{from{opacity:0}}@keyframes rcPop{from{opacity:0;transform:translateY(-10px) scale(.98)}}") + "#kd-recall .rc-box{width:min(820px,100%);max-height:78vh;display:flex;flex-direction:column;border-radius:22px;background:#171a2a;color:#e6e9f5;border:1px solid #2d3350;box-shadow:0 30px 80px rgba(0,0,0,.55);overflow:hidden;animation:rcPop .26s cubic-bezier(.2,1.2,.4,1) both}") + "#kd-recall .rc-top{display:flex;align-items:center;gap:10px;padding:14px 16px;border-bottom:1px solid #2d3350}") + "#kd-recall .rc-top svg{width:20px;height:20px;color:#8aa4ff;flex:none}") + "#kd-recall input{flex:1;background:transparent;border:0;outline:0;color:#fff;font:600 18px \"Inter\",system-ui,sans-serif;min-width:0}#kd-recall input::placeholder{color:#7d86a6;font-weight:500}") + "#kd-recall .rc-lib{display:inline-flex;align-items:center;gap:6px;font:700 13px system-ui;color:#031319;background:#22d3ee;border:0;border-radius:999px;padding:4px 14px 4px 9px;cursor:pointer}#kd-recall .rc-lib img{display:block}#kd-recall .rc-lib:hover{filter:brightness(1.1)}") + "#kd-recall .rc-esc{font:600 11px system-ui;color:#7d86a6;border:1px solid #2d3350;border-radius:7px;padding:3px 7px}") + "#kd-recall .rc-tabs{display:flex;gap:6px;padding:10px 16px 4px;flex-wrap:wrap}#kd-recall .rc-tabs button.rc-tab{flex:0 0 auto;width:auto;white-space:nowrap;line-height:1.2;padding:6px 13px;min-height:0;border-radius:999px}") + "#kd-recall .rc-tab{border:1px solid #2d3350;background:transparent;color:#9aa3c4;border-radius:999px;padding:5px 12px;font:600 12px system-ui;cursor:pointer}#kd-recall .rc-tab:hover{background:#22273f;color:#fff}#kd-recall .rc-tab.on{background:#8aa4ff22;color:#cfd9ff;border-color:#8aa4ff88}") + "#kd-recall .rc-list{overflow:auto;padding:8px 10px 12px;display:grid;gap:6px}") + "#kd-recall .rc-item{display:grid;grid-template-columns:minmax(150px,200px) 1fr auto;gap:14px;align-items:center;padding:9px 10px;border-radius:14px;border:1px solid transparent;cursor:pointer;animation:rcPop .22s ease both}") + "#kd-recall .rc-item:hover,#kd-recall .rc-item.sel{background:#1f2440;border-color:#3a4270}") + "#kd-recall .rc-prev{background:#fff;color:#1b2133;border-radius:10px;padding:10px 12px;min-height:22px;display:flex;align-items:center;overflow:hidden;font:15px/1.3 \"Inter\",system-ui,sans-serif;white-space:pre-wrap}") + "#kd-recall .rc-name{font:700 14px system-ui;color:#f1f3fb}#kd-recall .rc-cat{font:600 11.5px system-ui;color:#8189aa;margin-top:2px}") + "#kd-recall .rc-syn{display:inline-block;margin-top:6px;font:600 12.5px ui-monospace,Menlo,monospace;color:#ffcf99;background:#2a2230;border:1px solid #4a3a3a;border-radius:8px;padding:3px 8px;word-break:break-all;white-space:pre-wrap}") + "#kd-recall .rc-note{font:500 12px system-ui;color:#9aa3c4;margin-top:4px}") + "#kd-recall .rc-acts{display:flex;gap:6px}#kd-recall .rc-act{border:1px solid #3a4270;background:#22273f;color:#cfd9ff;border-radius:9px;padding:6px 10px;font:600 12px system-ui;cursor:pointer}#kd-recall .rc-act:hover{background:#2b3254}#kd-recall .rc-act.pri{background:#8aa4ff30;border-color:#8aa4ff99}") + "#kd-recall .rc-empty{padding:28px;text-align:center;color:#8189aa;font:500 14px system-ui}#kd-recall .rc-foot{padding:8px 16px;border-top:1px solid #2d3350;color:#7d86a6;font:500 12px system-ui;display:flex;justify-content:space-between;gap:10px}") + "#kd-recall .rc-more{display:flex;gap:8px;justify-content:center;padding:10px}#kd-recall .rc-head{display:flex;align-items:center;gap:12px;padding:4px 6px 8px;color:#e6e9f5;font:600 13px system-ui}#kd-recall .rc-head span{color:#8189aa;margin-left:auto}") + "@media (max-width:640px){#kd-recall .rc-item{grid-template-columns:1fr}#kd-recall .rc-acts{justify-content:flex-start}}@media (prefers-reduced-motion:reduce){#kd-recall,#kd-recall .rc-box,#kd-recall .rc-item{animation:none}}"
            document.head.appendChild(st)
        ov = document.createElement("div")
        ov.id = "kd-recall"
        ov.innerHTML = ((("<div class=\"rc-box\" role=\"dialog\" aria-label=\"Recall Keydown\"><div class=\"rc-top\"><svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-4.3-4.3\"/></svg>" + "<input type=\"text\" spellcheck=\"false\" autocomplete=\"off\" placeholder=\"Type syntax (#R#, !!, @neon) or a style name (rim chip, wavy, jelly)...\" aria-label=\"Search Keydown styles and syntax\">") + ((("<button type=\"button\" class=\"rc-lib\" title=\"Ask Lib, the helper bear\" aria-label=\"Ask Lib\">" + ((("<img src=\"" + window.__LIBIMG) + "\" alt=\"\" width=\"22\" height=\"16\">") if window.__LIBIMG else "")) + "Lib</button>") if window.RadiiLib else "")) + "<span class=\"rc-esc\">Esc</span></div>") + "<div class=\"rc-tabs\"></div><div class=\"rc-list\" role=\"listbox\"></div><div class=\"rc-foot\"><span class=\"rc-count\"></span><span>↑ ↓ choose · Enter inserts · Esc closes</span></div></div>"
        document.body.appendChild(ov)
        input = ov.querySelector("input")
        list = ov.querySelector(".rc-list")
        tabsEl = ov.querySelector(".rc-tabs")
        countEl = ov.querySelector(".rc-count")
        filter = "all"
        results = []
        selIdx = 0
        TABS = [["all", "Everything"], ["syntax", "Core syntax"], ["styles", "Styles"], ["chips", "Chips"], ["aero", "Aero chips"], ["rim", "Rim chips"], ["gel", "Gel styles"], ["marks", "Mark chips"], ["hl", "Highlights"], ["wobble", "Wobble and jelly"], ["dark", "Dark chips"], ["effects", "Effects"], ["packs", "Style packs"], ["poolside", "Poolside"], ["unique", "Unique Styles"], ["snippet", "Snippets"], ["docs", "More from the docs"]]
        # the category tabs filter by the style's category name; the first few filter by where the entry comes from
        TABP = {"chips": lambda e: (regex("chip", "i").test(e.cat or "") and (not regex("pack", "i").test(e.cat or ""))) and (not regex("(^|\\s)mkt-", "").test(e.cls or "")), "aero": lambda e: regex("aero", "i").test(e.cat or ""), "rim": lambda e: regex("^rim", "i").test(e.cat or ""), "gel": lambda e: regex("^gel|\\bgel\\b", "i").test(e.cat or ""), "marks": lambda e: regex("mark", "i").test(e.cat or ""), "hl": lambda e: regex("highlight|marker|select|underline|strike|^gel box|bracket|accent|halo|spotlight", "i").test(e.cat or ""), "wobble": lambda e: regex("wobble|jelly", "i").test(e.cat or ""), "dark": lambda e: regex("^dark|^midnight", "i").test(e.cat or ""), "effects": lambda e: regex("effect|neon|glow", "i").test(e.cat or ""), "packs": lambda e: regex("pack", "i").test(e.cat or "")}
        tabOk = lambda e: (filter == "all") or (TABP[filter](e) if TABP[filter] else (e.src == filter))
        tabsEl.innerHTML = TABS.map(lambda t: ((((("<button type=\"button\" class=\"rc-tab" + (" on" if (t[0] == "all") else "")) + "\" data-f=\"") + t[0]) + "\">") + t[1]) + "</button>").join("")
        @arrow
        def _cbjteo_136():
            ov.remove()
            rcOpen = None
            document.removeEventListener("keydown", onKey, True)
            if cv:
                cv.focus()
        close = _cbjteo_136
        libBtn = ov.querySelector(".rc-lib")
        if libBtn:
            @arrow
            def _cbjteo_137():
                close()
                try:
                    window.RadiiLib.open()
                except Exception as x:
                    pass
            libBtn.addEventListener("click", _cbjteo_137)
        @arrow
        def _cbjteo_138(e):
            rcRemember(e.k)
            close()
            if (not rcInsert(e, saved)) and root.alert:
                root.alert("Click in the page first!")
        insert = _cbjteo_138
        @arrow
        def _cbjteo_139(e, btn):
            try:
                navigator.clipboard.writeText(e.syn)
                btn.textContent = "Copied!"
                @arrow
                def _cbjteo_140():
                    btn.textContent = "Copy syntax"
                setTimeout(_cbjteo_140, 1200)
            except Exception as x:
                pass
        copy = _cbjteo_139
        groupView = None
        STEP = 60
        srcLabel = {"syntax": "Core syntax", "styles": "Styles", "poolside": "Poolside", "unique": "Unique Styles", "snippet": "Snippets", "docs": "From the docs"}
        def entryRow(e, i):
            row = document.createElement("div")
            row.className = "rc-item"
            row.setAttribute("role", "option")
            row.style.animationDelay = (Math.min(i % STEP, 10) * 18) + "ms"
            row.innerHTML = (((((((((("<div class=\"rc-prev\">" + rcPreview(e)) + "</div><div><div class=\"rc-name\">") + rcEsc(e.name)) + "</div><div class=\"rc-cat\">") + rcEsc(e.cat)) + "</div><code class=\"rc-syn\">") + rcEsc(e.syn)) + "</code>") + ((("<div class=\"rc-note\">" + rcEsc(((e.note + ". ") if e.note else "") + "After you type your words, press Enter at the end of the line to draw it!")) + "</div>") if (e.note or regex("^\\{|^::", "").test(e.syn)) else "")) + "</div>") + "<div class=\"rc-acts\"><button type=\"button\" class=\"rc-act\">Copy syntax</button><button type=\"button\" class=\"rc-act pri\">Insert</button></div>"
            if root.KeydownNext and regex("\\{\\/?[a-z]+[ }]|^::", "").test(e.sample or ""):
                try:
                    root.KeydownNext.apply(row.querySelector(".rc-prev"), {"editing": False})
                except Exception as x:
                    # plain text preview
                    pass
            row.addEventListener("mousedown", lambda ev: ev.preventDefault())
            @arrow
            def _cbjteo_141(ev):
                ev.stopPropagation()
                insert(e)
            row.querySelector(".rc-act.pri").addEventListener("click", _cbjteo_141)
            @arrow
            def _cbjteo_142(ev):
                ev.stopPropagation()
                copy(e, ev.currentTarget)
            row.querySelector(".rc-act:not(.pri)").addEventListener("click", _cbjteo_142)
            row.addEventListener("click", lambda: insert(e))
            return row
        def groupRow(g, i):
            row = document.createElement("div")
            row.className = "rc-item"
            row.setAttribute("role", "option")
            row.style.animationDelay = (Math.min(i % STEP, 10) * 18) + "ms"
            row.innerHTML = (((((((((((("<div class=\"rc-prev\">" + rcPreview(g.first)) + "</div><div><div class=\"rc-name\">") + rcEsc(g.name)) + "</div><div class=\"rc-cat\">") + rcEsc(srcLabel[g.src] or g.src)) + " · ") + g.count) + " style") + ("" if (g.count == 1) else "s")) + "</div></div>") + "<div class=\"rc-acts\"><button type=\"button\" class=\"rc-act pri\">Show all ") + g.count) + "</button></div>"
            @arrow
            def _cbjteo_143():
                groupView = g.name
                paint()
                list.scrollTop = 0
            go = _cbjteo_143
            row.addEventListener("mousedown", lambda ev: ev.preventDefault())
            row.addEventListener("click", go)
            row.go = go
            return row
        # the list is drawn a screenful at a time; a button at the bottom shows the rest (so a huge list does not eat memory)
        def drawList(items, label):
            results = []
            shown = 0
            more = document.createElement("div")
            more.className = "rc-more"
            @arrow
            def _cbjteo_144(n):
                end = Math.min(items.length, shown + n)
                cfor ; shown < end; shown += 1:
                    const it = items[shown]
                    const row = groupRow(it.group, shown) if it.group else entryRow(it, shown)
                    results.push(it)
                    if more.parentNode:
                        list.insertBefore(row, more)
                    else:
                        list.appendChild(row)
                if shown >= items.length:
                    more.remove()
                    return
                left = items.length - shown
                more.innerHTML = ((("<button type=\"button\" class=\"rc-act pri\">Show " + ((STEP + " more") if (left > STEP) else ("the last " + left))) + "</button><button type=\"button\" class=\"rc-act\">Show all ") + left) + " left</button>"
                @arrow
                def _cbjteo_145():
                    draw(STEP)
                more.children[0].onclick = _cbjteo_145
                @arrow
                def _cbjteo_146():
                    draw(items.length)
                more.children[1].onclick = _cbjteo_146
                list.appendChild(more)
            draw = _cbjteo_144
            @arrow
            def _cbjteo_147():
                if shown < items.length:
                    draw(STEP)
                    return True
                return False
            drawList.more = _cbjteo_147
            draw(STEP)
        def paint():
            raw = input.value.trim()
            rcBuild()
            pool = rcIndex
            list.innerHTML = ""
            selIdx = 0
            loading = " · loading every style..." if ((rcUnique is null) or (rcDocs is null)) else ""
            let items
            let text
            if groupView:
                items = pool.filter(lambda e: (e.cat == groupView) and tabOk(e))
                const head = document.createElement("div")
                head.className = "rc-head"
                head.innerHTML = ((("<button type=\"button\" class=\"rc-act\">← All groups</button><b>" + rcEsc(groupView)) + "</b><span>") + items.length) + " styles</span>"
                @arrow
                def _cbjteo_148():
                    groupView = None
                    paint()
                head.firstChild.onclick = _cbjteo_148
                list.appendChild(head)
                text = "Every style in " + groupView
            elif not raw:
                const rec = rcRecent().map(lambda k: pool.find(lambda e: e.k == k)).filter(Boolean)
                const groups = new Map()
                @arrow
                def _cbjteo_149(e):
                    if not tabOk(e):
                        return
                    k = (e.src + "|") + e.cat
                    g = groups.get(k)
                    if not g:
                        js(r"""groups.set(k, g = { name: e.cat, src: e.src, count: 0, first: e });""")
                    g.count += 1
                pool.forEach(_cbjteo_149)
                items = rec.filter(lambda e: tabOk(e)).concat(Array.from(groups.values()).map(lambda g: {"group": g}))
                text = "Recent picks, then every group (press Show all to list its styles)"
            else:
                const ql = raw.toLowerCase()
                const tokens = ql.split(regex("\\s+", "")).filter(Boolean)
                items = pool.map(lambda e: [rcScore(e, raw, ql, tokens), e]).filter(lambda x: (x[0] > 0) and tabOk(x[1])).sort(lambda a, b: b[0] - a[0]).map(lambda x: x[1])
                text = (items.length + " match") + ("" if (items.length == 1) else "es")
            countEl.textContent = text + loading
            if not items.length:
                list.insertAdjacentHTML("beforeend", ("<div class=\"rc-empty\">Nothing matches \"" + rcEsc(raw)) + "\". Clear the box to browse every group, or try part of a style name!</div>")
                results = []
                return
            drawList(items)
            setSel(0, False)
        def setSel(i, scroll):
            rows = list.querySelectorAll(".rc-item")
            if not rows.length:
                return
            if ((i >= rows.length) and drawList.more) and drawList.more():
                setSel(i, scroll)
                return
            selIdx = Math.max(0, Math.min(rows.length - 1, i))
            rows.forEach(lambda r, j: r.classList.toggle("sel", j == selIdx))
            @arrow
            def _cbjteo_150(r, j):
                r.onmouseenter = lambda: setSel(j, False)
            list.querySelectorAll(".rc-item").forEach(_cbjteo_150)
            if scroll:
                rows[selIdx].scrollIntoView({"block": "nearest"})
        def onKey(e):
            if e.key == "Escape":
                e.preventDefault()
                e.stopPropagation()
                close()
            elif e.key == "ArrowDown":
                e.preventDefault()
                setSel(selIdx + 1, True)
            elif e.key == "ArrowUp":
                e.preventDefault()
                setSel(selIdx - 1, True)
            elif (e.key == "Enter") and results[selIdx]:
                e.preventDefault()
                const r = results[selIdx]
                if r.group:
                    groupView = r.group.name
                    paint()
                else:
                    insert(r)
        document.addEventListener("keydown", onKey, True)
        @arrow
        def _cbjteo_151():
            groupView = None
            paint()
        input.addEventListener("input", _cbjteo_151)
        @arrow
        def _cbjteo_152(e):
            b = e.target.closest("[data-f]")
            if not b:
                return
            filter = b.dataset.f
            groupView = None
            tabsEl.querySelectorAll(".rc-tab").forEach(lambda t: t.classList.toggle("on", t == b))
            paint()
            input.focus()
        tabsEl.addEventListener("click", _cbjteo_152)
        @arrow
        def _cbjteo_153(e):
            if e.target == ov:
                close()
        ov.addEventListener("mousedown", _cbjteo_153)
        rcOpen = {"focusInput": lambda: input.focus()}
        paint()
        input.focus()
        @arrow
        def _cbjteo_154():
            if rcOpen:
                paint()
        rcLoadUnique(_cbjteo_154)
        @arrow
        def _cbjteo_155():
            if rcOpen:
                paint()
        rcLoadDocs(_cbjteo_155)
    if ((typeof(document)) != "undefined") and (not root.__kdRecallKey):
        root.__kdRecallKey = True
        def _cbjteo_156(e):
            if (((e.ctrlKey or e.metaKey) and (not e.shiftKey)) and (((e.key == "J") or (e.key == "j")) or (e.code == "KeyJ"))) and document.getElementById("wysiwyg-canvas"):
                e.preventDefault()
                recallOpen()
        document.addEventListener("keydown", _cbjteo_156)
    root.kdEmojiSvg = emojiSvg
    root.kdEmojiStrokes = emojiStrokes
    root.kdEmojiSer = emojiSer
    root.kdEmojiChip = emojiChip
    @arrow
    def _cbjteo_157(e):
        cv = document.getElementById("wysiwyg-canvas")
        if ((not cv) or (not e.target)) or ((e.target != cv) and (not cv.contains(e.target))):
            return
        @arrow
        def _cbjteo_158(li):
            if not li.querySelector(":scope > .kd-tick"):
                li.classList.remove("done")
                const cb = document.createElement("span")
                cb.className = "kd-tick"
                cb.setAttribute("contenteditable", "false")
                cb.setAttribute("role", "checkbox")
                cb.setAttribute("aria-checked", "false")
                li.insertBefore(cb, li.firstChild)
        cv.querySelectorAll("li.kd-todo").forEach(_cbjteo_158)
    document.addEventListener("input", _cbjteo_157)
    @arrow
    def _cbjteo_159(e):
        cb = (e.target and e.target.closest) and e.target.closest(".kd-tick")
        cv = document.getElementById("wysiwyg-canvas")
        if ((not cb) or (not cv)) or (not cv.contains(cb)):
            return
        # only in the editor: a shown page keeps its boxes as they are
        li = cb.parentElement
        if not li:
            return
        on = li.classList.toggle("done")
        cb.setAttribute("aria-checked", "true" if on else "false")
        try:
            if (typeof(autoSaveCanvasContent)) == "function":
                autoSaveCanvasContent()
        except Exception as x:
            pass
    document.addEventListener("click", _cbjteo_159)
    @arrow
    def _cbjteo_160(c):
        try:
            return formatLine(c)
        except Exception as e:
            try:
                console.error("[Keydown] Enter formatting failed", e)
                root.kdLastError = e
            except Exception as x:
                pass
            return False
    @arrow
    def _cbjteo_161(spec, opts):
        t = readAtTable(String(spec), 0)
        return atTableHtml(t, Object.assign({"notes": {}}, opts)) if t else None
    root.kdDoc = {"recall": recallOpen, "recallIndex": lambda cb: rcLoadUnique(lambda: rcLoadDocs(lambda: cb(rcIndex))), "inlineHtml": lambda t: inline(t, {"notes": {}}), "sourceOf": sourceOf, "parse": parse, "isKeydownText": isKeydownText, "formatLine": _cbjteo_160, "inFence": inFence, "skillToText": skillToText, "skillHtml": skillHtml, "exitFormatting": exitFormatting, "styleCategories": styleCategories, "styleMenu": styleMenu, "applyStyle": applyStyle, "unformat": unformat, "reformat": reformat, "checkKeydown": checkKeydown, "blockFromLine": blockFromLine, "blockOf": blockOf, "textToHtml": textToHtml, "htmlToText": htmlToText, "toEditorHtml": toEditorHtml, "toEntry": toEntry, "toFileText": toFileText, "fromFileText": fromFileText, "styleCss": styleCss, "atTableHtml": _cbjteo_161, "HL_COLORS": HL_COLORS}
_cbjteo_1(window if ((typeof(window)) != "undefined") else globalThis)
