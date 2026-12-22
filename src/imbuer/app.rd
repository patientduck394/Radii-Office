# radix: js
# Imbuer — Radii Office's spreadsheet!
# app.js: Keydown text styles, the workbook model, the grid, selection (with
# its animations), editing, keyboard, clipboard, fill handle, moving and undo!
# ribbon.js builds the Excel-style ribbon, menus, dialogs and every feature
# panel on top of the globals defined here!
# ==========================================
# AERO AUDIO SOUND EFFECTS SYNTHESIZER
# ==========================================
def playAeroClickSound(frequency=600, duration=0.08):
    try:
        if (((typeof(prefs)) != "undefined") and prefs) and (not prefs.sound):
            return
        js(r"""const ctx = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();""")
        declare ctx
        if not window.audioCtx:
            window.audioCtx = ctx
        if ctx.state == "suspended":
            ctx.resume()
        const oscillator = ctx.createOscillator()
        const gainNode = ctx.createGain()
        oscillator.type = "sine"
        oscillator.frequency.value = frequency
        gainNode.gain.setValueAtTime(0.04, ctx.currentTime)
        gainNode.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration)
        oscillator.connect(gainNode)
        gainNode.connect(ctx.destination)
        oscillator.start()
        oscillator.stop(ctx.currentTime + duration)
    except Exception as e:
        pass
keydownDefinitions = [{"open": "=Y=", "close": "=Y=", "className": "gel-orb gel-y"}, {"open": "=R=", "close": "=R=", "className": "gel-orb gel-r"}, {"open": "=G=", "close": "=G=", "className": "gel-orb gel-g"}, {"open": "=C=", "close": "=C=", "className": "gel-orb gel-c"}, {"open": "=B=", "close": "=B=", "className": "gel-orb gel-b"}, {"open": "&&", "close": "&&", "className": "spark-text"}, {"open": "~G~", "close": "~G~", "className": "gel-green-flash"}, {"open": "~U~", "close": "~U~", "className": "liquid-underline"}, {"open": "~B~", "close": "~B~", "className": "glossy-border-badge"}, {"open": "~S~", "close": "~S~", "className": "cyber-glow-spark"}, {"open": "~L~", "close": "~L~", "className": "liquid-text-glow"}, {"open": "~E~", "close": "~E~", "className": "embossed-glass-text"}, {"open": "~WD~", "close": "~WD~", "className": "gel-chip-waterdrop"}, {"open": "~AW~", "close": "~AW~", "className": "gel-chip-aurorawave"}, {"open": "~SF~", "close": "~SF~", "className": "gel-chip-solarflare"}, {"open": "!#A#", "close": "#", "className": "aero-tag-chip tag-chip-a"}, {"open": "!#G#", "close": "#", "className": "aero-tag-chip tag-chip-g"}, {"open": "!#O#", "close": "#", "className": "aero-tag-chip tag-chip-o"}, {"open": "#C#", "close": "#", "className": "gel-bubble-chip gel-chip-cyan"}, {"open": "#O#", "close": "#", "className": "gel-bubble-chip gel-chip-orange"}, {"open": "#G#", "close": "#", "className": "gel-bubble-chip gel-chip-green"}, {"open": "~MP~", "close": "~MP~", "className": "effect-mercury-pearl"}, {"open": "~CB~", "close": "~CB~", "className": "effect-screen-cavity"}, {"open": "~DS~", "close": "~DS~", "className": "effect-drop-shadow-window"}, {"open": "~GL~", "close": "~GL~", "className": "effect-glow-tube"}, {"open": "~PM~", "close": "~PM~", "className": "effect-plasma-gel"}, {"open": "=V=", "close": "=V=", "className": "gel-orb gel-v"}, {"open": "=P=", "close": "=P=", "className": "gel-orb gel-p"}, {"open": "=O=", "close": "=O=", "className": "gel-orb gel-o"}, {"open": "=MG=", "close": "=MG=", "className": "gel-orb gel-mg"}, {"open": "=LM=", "close": "=LM=", "className": "gel-orb gel-lm"}, {"open": "=AQ=", "close": "=AQ=", "className": "gel-orb gel-aq"}, {"open": "=SL=", "close": "=SL=", "className": "gel-orb gel-sl"}, {"open": ";RU;", "close": ";RU;", "className": "gel-stone gel-st-ru"}, {"open": ";CN;", "close": ";CN;", "className": "gel-stone gel-st-cn"}, {"open": ";AM;", "close": ";AM;", "className": "gel-stone gel-st-am"}, {"open": ";CT;", "close": ";CT;", "className": "gel-stone gel-st-ct"}, {"open": ";PD;", "close": ";PD;", "className": "gel-stone gel-st-pd"}, {"open": ";EM;", "close": ";EM;", "className": "gel-stone gel-st-em"}, {"open": ";JD;", "close": ";JD;", "className": "gel-stone gel-st-jd"}, {"open": ";TQ;", "close": ";TQ;", "className": "gel-stone gel-st-tq"}, {"open": ";TZ;", "close": ";TZ;", "className": "gel-stone gel-st-tz"}, {"open": ";SP;", "close": ";SP;", "className": "gel-stone gel-st-sp"}, {"open": ";LP;", "close": ";LP;", "className": "gel-stone gel-st-lp"}, {"open": ";AT;", "close": ";AT;", "className": "gel-stone gel-st-at"}, {"open": ";RQ;", "close": ";RQ;", "className": "gel-stone gel-st-rq"}, {"open": ";OX;", "close": ";OX;", "className": "gel-stone gel-st-ox"}, {"open": "!#R#", "close": "#", "className": "aero-tag-chip tag-chip-r"}, {"open": "!#PR#", "close": "#", "className": "aero-tag-chip tag-chip-pr"}, {"open": "!#PK#", "close": "#", "className": "aero-tag-chip tag-chip-pk"}, {"open": "!#Y#", "close": "#", "className": "aero-tag-chip tag-chip-y"}, {"open": "!#SL#", "close": "#", "className": "aero-tag-chip tag-chip-sl"}, {"open": "#R#", "close": "#", "className": "gel-bubble-chip gel-chip-red"}, {"open": "#PR#", "close": "#", "className": "gel-bubble-chip gel-chip-purple"}, {"open": "#PK#", "close": "#", "className": "gel-bubble-chip gel-chip-pink"}, {"open": "#Y#", "close": "#", "className": "gel-bubble-chip gel-chip-yellow"}, {"open": "#B#", "close": "#", "className": "gel-bubble-chip gel-chip-blue"}, {"open": "#L#", "close": "#", "className": "gel-bubble-chip gel-chip-lime"}, {"open": "#T#", "close": "#", "className": "gel-bubble-chip gel-chip-teal"}, {"open": "#GL#", "close": "#", "className": "gel-bubble-chip gel-chip-gold"}, {"open": "#SL#", "close": "#", "className": "gel-bubble-chip gel-chip-slate"}, {"open": "#W#", "close": "#", "className": "gel-bubble-chip gel-chip-white"}, {"open": "#BK#", "close": "#", "className": "gel-bubble-chip gel-chip-black"}, {"open": "#FG#", "close": "#", "className": "gel-bubble-chip gel-chip-fog"}, {"open": "#TU#", "close": "#", "className": "gel-bubble-chip gel-chip-turquoise"}, {"open": "~SM~", "close": "~SM~", "className": "applet-glass-stamp"}, {"open": "~PG~", "close": "~PG~", "className": "effect-prism-refract"}, {"open": "~SR~", "close": "~SR~", "className": "effect-sunlight-ray"}, {"open": "~OA~", "close": "~OA~", "className": "effect-abyssal-plate"}, {"open": "~MM~", "close": "~MM~", "className": "effect-metallic-mesh"}, {"open": "~FE~", "close": "~FE~", "className": "effect-fluid-expand"}, {"open": "~MR~", "close": "~MR~", "className": "effect-metric-cavity"}, {"open": "~PO~", "close": "~PO~", "className": "effect-pearl-orb"}, {"open": "~LF~", "close": "~LF~", "className": "effect-lens-flare"}, {"open": "~HB~", "close": "~HB~", "className": "effect-hardware-bevel"}, {"open": "~IS~", "close": "~IS~", "className": "effect-screen-segment"}, {"open": "~GC~", "close": "~GC~", "className": "effect-gel-capsule"}, {"open": "~KO~", "close": "~KO~", "className": "effect-fluid-orbit"}, {"open": "~XG~", "close": "~XG~", "className": "effect-xray-glass"}, {"open": "~WL~", "close": "~WL~", "className": "effect-waveform-line"}, {"open": "~WB~", "close": "~WB~", "className": "effect-water-bubble"}, {"open": "~GLO~", "close": "~GLO~", "className": "effect-glow-tracer"}, {"open": "~ST~", "close": "~ST~", "className": "effect-shimmer-title"}, {"open": "~TL~", "close": "~TL~", "className": "effect-tinted-lens"}, {"open": "~SL~", "close": "~SL~", "className": "effect-audio-stream-loop"}, {"open": "~BG~", "close": "~BG~", "className": "effect-biogel-capsule"}, {"open": "~FT~", "close": "~FT~", "className": "jr-folder-tab"}, {"open": "~MC~", "close": "~MC~", "className": "jr-digital-counter"}, {"open": "~WR~", "close": "~WR~", "className": "effect-neon-ribbon"}, {"open": "~WD-Y~", "close": "~", "className": "droplet-amber"}, {"open": "~WD-R~", "close": "~", "className": "droplet-crimson"}, {"open": "~WD-PK~", "close": "~", "className": "droplet-fuchsia"}, {"open": "~WD-PR~", "close": "~", "className": "droplet-amethyst"}, {"open": "~WD-O~", "close": "~", "className": "droplet-tangerine"}, {"open": "~WD-SL~", "close": "~", "className": "droplet-slate"}, {"open": "~FUNC~", "close": "~FUNC~", "className": "dev-chip-function"}, {"open": "~VAR~", "close": "~VAR~", "className": "dev-chip-variable"}, {"open": "~STR~", "close": "~STR~", "className": "dev-chip-string"}, {"open": "~RS~", "close": "~RS~", "className": "av-chip-radar-sweep"}, {"open": "~HD~", "close": "~HD~", "className": "av-chip-heading"}, {"open": "~AL~", "close": "~AL~", "className": "av-chip-altimeter"}, {"open": "~PP-C~", "close": "~", "className": "megachip-plasma plasma-cyan"}, {"open": "~PP-O~", "close": "~", "className": "megachip-plasma plasma-orange"}, {"open": "~PP-R~", "close": "~", "className": "megachip-plasma plasma-crimson"}, {"open": "~PP-L~", "close": "~", "className": "megachip-plasma plasma-lime"}, {"open": "~GB-B~", "close": "~", "className": "megachip-glass-bracket bracket-blue"}, {"open": "~GB-PR~", "close": "~", "className": "megachip-glass-bracket bracket-amethyst"}, {"open": "~GB-PK~", "close": "~", "className": "megachip-glass-bracket bracket-fuchsia"}, {"open": "~GB-Y~", "close": "~", "className": "megachip-glass-bracket bracket-amber"}, {"open": "~B-B~", "close": "~", "className": "aero-glass-badge-chip badge-frame-sky"}, {"open": "~B-G~", "close": "~", "className": "aero-glass-badge-chip badge-frame-emerald"}, {"open": "~B-O~", "close": "~", "className": "aero-glass-badge-chip badge-frame-orange"}, {"open": "~B-R~", "close": "~", "className": "aero-glass-badge-chip badge-frame-crimson"}, {"open": "~B-PR~", "close": "~", "className": "aero-glass-badge-chip badge-frame-amethyst"}, {"open": "~B-Y~", "close": "~", "className": "aero-glass-badge-chip badge-frame-gold"}, {"open": "~SH-B~", "close": "~", "className": "gel-chip-swayed swayed-sky"}, {"open": "~SH-G~", "close": "~", "className": "gel-chip-swayed swayed-emerald"}, {"open": "~SH-O~", "close": "~", "className": "gel-chip-swayed swayed-orange"}, {"open": "~SH-PR~", "close": "~", "className": "gel-chip-swayed swayed-amethyst"}, {"open": "~PH-B~", "close": "~", "className": "gel-chip-pill-variant pill-sky"}, {"open": "~PH-G~", "close": "~", "className": "gel-chip-pill-variant pill-emerald"}, {"open": "~PH-O~", "close": "~", "className": "gel-chip-pill-variant pill-orange"}, {"open": "~PH-PR~", "close": "~", "className": "gel-chip-pill-variant pill-amethyst"}, {"open": "~PC-Y~", "close": "~", "className": "gel-chip-pastel pastel-yellow"}, {"open": "~PC-B~", "close": "~", "className": "gel-chip-pastel pastel-blue"}, {"open": "~PC-G~", "close": "~", "className": "gel-chip-pastel pastel-green"}, {"open": "~PC-PK~", "close": "~", "className": "gel-chip-pastel pastel-pink"}, {"open": "~PC-PR~", "close": "~", "className": "gel-chip-pastel pastel-purple"}, {"open": "~PC-O~", "close": "~", "className": "gel-chip-pastel pastel-orange"}, {"open": "~DR-O~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-tangerine"}, {"open": "~DR-Y~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-citrus"}, {"open": "~DR-G~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-emerald"}, {"open": "~DR-B~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-sapphire"}, {"open": "~DR-PR~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-amethyst"}, {"open": "~DR-PK~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-fuchsia"}, {"open": "~DR-R~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-crimson"}, {"open": "~DR-SL~", "close": "~", "className": "gel-chip-droplet-ribbon droplet-ribbon-slate"}, {"open": "~H1~", "close": "~H1~", "className": "header-1"}, {"open": "~H2~", "close": "~H2~", "className": "header-2"}, {"open": "~H3~", "close": "~H3~", "className": "header-3"}, {"open": "~H4~", "close": "~H4~", "className": "header-4"}, {"open": "~H5~", "close": "~H5~", "className": "header-5"}, {"open": "~H6~", "close": "~H6~", "className": "header-6"}, {"open": "~BQ~", "close": "~BQ~", "className": "blockquote-list"}, {"open": "~MH~", "close": "~MH~", "className": "mega-header"}, {"open": "`", "close": "`", "tagName": "code"}, {"open": "**", "close": "**", "tagName": "strong"}, {"open": "*", "close": "*", "tagName": "em"}, {"open": "~OL~", "close": "~OL~", "className": "mkt-outline-glow"}, {"open": "~OLM~", "close": "~OLM~", "className": "mkt-ol-magenta"}, {"open": "~OLV~", "close": "~OLV~", "className": "mkt-ol-violet"}, {"open": "~OLE~", "close": "~OLE~", "className": "mkt-ol-emerald"}, {"open": "~OLA~", "close": "~OLA~", "className": "mkt-ol-amber"}, {"open": "~OLR~", "close": "~OLR~", "className": "mkt-ol-rose"}, {"open": "~SUN~", "close": "~SUN~", "className": "mkt-kp-sunset"}, {"open": "~FOAM~", "close": "~FOAM~", "className": "mkt-kp-foam"}, {"open": "~GRAPE~", "close": "~GRAPE~", "className": "mkt-kp-grape"}, {"open": "~MATCHA~", "close": "~MATCHA~", "className": "mkt-kp-matcha"}, {"open": "~GUM~", "close": "~GUM~", "className": "mkt-kp-gum"}, {"open": "~LEMON~", "close": "~LEMON~", "className": "mkt-kp-lemon"}, {"open": "~NIGHT~", "close": "~NIGHT~", "className": "mkt-kp-night"}, {"open": "~CANDY~", "close": "~CANDY~", "className": "mkt-kp-candy"}, {"open": "~LAVA~", "close": "~LAVA~", "className": "mkt-kp-lava"}, {"open": "~FROST~", "close": "~FROST~", "className": "mkt-kp-frost"}, {"open": "~GOLD~", "close": "~GOLD~", "className": "mkt-kp-gold"}, {"open": "~MINT~", "close": "~MINT~", "className": "mkt-kp-mint"}, {"open": "~UV~", "close": "~UV~", "className": "mkt-kp-uv"}, {"open": "~KEY~", "close": "~KEY~", "className": "mkt-kp-key"}, {"open": "~STICK~", "close": "~STICK~", "className": "mkt-kp-stick"}, {"open": "~OR1~", "close": "~OR1~", "className": "orange-hl-1"}, {"open": "~OR2~", "close": "~OR2~", "className": "orange-hl-2"}, {"open": "~OR3~", "close": "~OR3~", "className": "orange-hl-3"}, {"open": "~OR4~", "close": "~OR4~", "className": "orange-hl-4"}, {"open": "~OR5~", "close": "~OR5~", "className": "orange-hl-5"}, {"open": "~OR6~", "close": "~OR6~", "className": "orange-hl-6"}, {"open": "~OR7~", "close": "~OR7~", "className": "orange-hl-7"}, {"open": "~OR8~", "close": "~OR8~", "className": "orange-hl-8"}, {"open": "~OR9~", "close": "~OR9~", "className": "orange-hl-9"}, {"open": "~OR10~", "close": "~OR10~", "className": "orange-hl-10"}, {"open": "~OR11~", "close": "~OR11~", "className": "orange-hl-11"}, {"open": "~OR12~", "close": "~OR12~", "className": "orange-hl-12"}, {"open": "~OR13~", "close": "~OR13~", "className": "orange-hl-13"}, {"open": "~OR14~", "close": "~OR14~", "className": "orange-hl-14"}, {"open": "~OR15~", "close": "~OR15~", "className": "orange-hl-15"}, {"open": "~OR16~", "close": "~OR16~", "className": "orange-hl-16"}, {"open": "~OR17~", "close": "~OR17~", "className": "orange-hl-17"}, {"open": "~OR18~", "close": "~OR18~", "className": "orange-hl-18"}, {"open": "~OR19~", "close": "~OR19~", "className": "orange-hl-19"}, {"open": "~OR20~", "close": "~OR20~", "className": "orange-hl-20"}, {"open": "~OR21~", "close": "~OR21~", "className": "orange-hl-21"}, {"open": "~OR22~", "close": "~OR22~", "className": "orange-hl-22"}, {"open": "~OR23~", "close": "~OR23~", "className": "orange-hl-23"}, {"open": "~OR24~", "close": "~OR24~", "className": "orange-hl-24"}, {"open": "~OR25~", "close": "~OR25~", "className": "orange-hl-25"}, {"open": "~OR26~", "close": "~OR26~", "className": "orange-hl-26"}, {"open": "~OR27~", "close": "~OR27~", "className": "orange-hl-27"}, {"open": "~OR28~", "close": "~OR28~", "className": "orange-hl-28"}, {"open": "~OR29~", "close": "~OR29~", "className": "orange-hl-29"}, {"open": "~OR30~", "close": "~OR30~", "className": "orange-hl-30"}, {"open": "~OR31~", "close": "~OR31~", "className": "orange-hl-31"}, {"open": "~OR32~", "close": "~OR32~", "className": "orange-hl-32"}, {"open": "~OR33~", "close": "~OR33~", "className": "orange-hl-33"}, {"open": "~OR34~", "close": "~OR34~", "className": "orange-hl-34"}, {"open": "~OR35~", "close": "~OR35~", "className": "orange-hl-35"}, {"open": "~OR36~", "close": "~OR36~", "className": "orange-hl-36"}, {"open": "~OR37~", "close": "~OR37~", "className": "orange-hl-37"}, {"open": "~OR38~", "close": "~OR38~", "className": "orange-hl-38"}, {"open": "~OR39~", "close": "~OR39~", "className": "orange-hl-39"}, {"open": "~OR40~", "close": "~OR40~", "className": "orange-hl-40"}, {"open": "~OR41~", "close": "~OR41~", "className": "orange-hl-41"}, {"open": "~OR42~", "close": "~OR42~", "className": "orange-hl-42"}, {"open": "~OR43~", "close": "~OR43~", "className": "orange-hl-43"}, {"open": "~OR44~", "close": "~OR44~", "className": "orange-hl-44"}, {"open": "~OR45~", "close": "~OR45~", "className": "orange-hl-45"}, {"open": "~OR46~", "close": "~OR46~", "className": "orange-hl-46"}, {"open": "~OR47~", "close": "~OR47~", "className": "orange-hl-47"}, {"open": "~OR48~", "close": "~OR48~", "className": "orange-hl-48"}, {"open": "~OR49~", "close": "~OR49~", "className": "orange-hl-49"}, {"open": "~OR50~", "close": "~OR50~", "className": "orange-hl-50"}, {"open": "~GR1~", "close": "~GR1~", "className": "green-hl-1"}, {"open": "~GR2~", "close": "~GR2~", "className": "green-hl-2"}, {"open": "~GR3~", "close": "~GR3~", "className": "green-hl-3"}, {"open": "~GR4~", "close": "~GR4~", "className": "green-hl-4"}, {"open": "~GR5~", "close": "~GR5~", "className": "green-hl-5"}, {"open": "~GR6~", "close": "~GR6~", "className": "green-hl-6"}, {"open": "~GR7~", "close": "~GR7~", "className": "green-hl-7"}, {"open": "~GR8~", "close": "~GR8~", "className": "green-hl-8"}, {"open": "~GR9~", "close": "~GR9~", "className": "green-hl-9"}, {"open": "~GR10~", "close": "~GR10~", "className": "green-hl-10"}, {"open": "~GR11~", "close": "~GR11~", "className": "green-hl-11"}, {"open": "~GR12~", "close": "~GR12~", "className": "green-hl-12"}, {"open": "~GR13~", "close": "~GR13~", "className": "green-hl-13"}, {"open": "~GR14~", "close": "~GR14~", "className": "green-hl-14"}, {"open": "~GR15~", "close": "~GR15~", "className": "green-hl-15"}, {"open": "~GR16~", "close": "~GR16~", "className": "green-hl-16"}, {"open": "~GR17~", "close": "~GR17~", "className": "green-hl-17"}, {"open": "~GR18~", "close": "~GR18~", "className": "green-hl-18"}, {"open": "~GR19~", "close": "~GR19~", "className": "green-hl-19"}, {"open": "~GR20~", "close": "~GR20~", "className": "green-hl-20"}, {"open": "~GR21~", "close": "~GR21~", "className": "green-hl-21"}, {"open": "~GR22~", "close": "~GR22~", "className": "green-hl-22"}, {"open": "~GR23~", "close": "~GR23~", "className": "green-hl-23"}, {"open": "~GR24~", "close": "~GR24~", "className": "green-hl-24"}, {"open": "~GR25~", "close": "~GR25~", "className": "green-hl-25"}, {"open": "~GR26~", "close": "~GR26~", "className": "green-hl-26"}, {"open": "~GR27~", "close": "~GR27~", "className": "green-hl-27"}, {"open": "~GR28~", "close": "~GR28~", "className": "green-hl-28"}, {"open": "~GR29~", "close": "~GR29~", "className": "green-hl-29"}, {"open": "~GR30~", "close": "~GR30~", "className": "green-hl-30"}, {"open": "~GR31~", "close": "~GR31~", "className": "green-hl-31"}, {"open": "~GR32~", "close": "~GR32~", "className": "green-hl-32"}, {"open": "~GR33~", "close": "~GR33~", "className": "green-hl-33"}, {"open": "~GR34~", "close": "~GR34~", "className": "green-hl-34"}, {"open": "~GR35~", "close": "~GR35~", "className": "green-hl-35"}, {"open": "~GR36~", "close": "~GR36~", "className": "green-hl-36"}, {"open": "~GR37~", "close": "~GR37~", "className": "green-hl-37"}, {"open": "~GR38~", "close": "~GR38~", "className": "green-hl-38"}, {"open": "~GR39~", "close": "~GR39~", "className": "green-hl-39"}, {"open": "~GR40~", "close": "~GR40~", "className": "green-hl-40"}, {"open": "~GR41~", "close": "~GR41~", "className": "green-hl-41"}, {"open": "~GR42~", "close": "~GR42~", "className": "green-hl-42"}, {"open": "~GR43~", "close": "~GR43~", "className": "green-hl-43"}, {"open": "~GR44~", "close": "~GR44~", "className": "green-hl-44"}, {"open": "~GR45~", "close": "~GR45~", "className": "green-hl-45"}, {"open": "~GR46~", "close": "~GR46~", "className": "green-hl-46"}, {"open": "~GR47~", "close": "~GR47~", "className": "green-hl-47"}, {"open": "~GR48~", "close": "~GR48~", "className": "green-hl-48"}, {"open": "~GR49~", "close": "~GR49~", "className": "green-hl-49"}, {"open": "~GR50~", "close": "~GR50~", "className": "green-hl-50"}, {"open": "~BL1~", "close": "~BL1~", "className": "blue-hl-1"}, {"open": "~BL2~", "close": "~BL2~", "className": "blue-hl-2"}, {"open": "~BL3~", "close": "~BL3~", "className": "blue-hl-3"}, {"open": "~BL4~", "close": "~BL4~", "className": "blue-hl-4"}, {"open": "~BL5~", "close": "~BL5~", "className": "blue-hl-5"}, {"open": "~BL6~", "close": "~BL6~", "className": "blue-hl-6"}, {"open": "~BL7~", "close": "~BL7~", "className": "blue-hl-7"}, {"open": "~BL8~", "close": "~BL8~", "className": "blue-hl-8"}, {"open": "~BL9~", "close": "~BL9~", "className": "blue-hl-9"}, {"open": "~BL10~", "close": "~BL10~", "className": "blue-hl-10"}, {"open": "~BL11~", "close": "~BL11~", "className": "blue-hl-11"}, {"open": "~BL12~", "close": "~BL12~", "className": "blue-hl-12"}, {"open": "~BL13~", "close": "~BL13~", "className": "blue-hl-13"}, {"open": "~BL14~", "close": "~BL14~", "className": "blue-hl-14"}, {"open": "~BL15~", "close": "~BL15~", "className": "blue-hl-15"}, {"open": "~BL16~", "close": "~BL16~", "className": "blue-hl-16"}, {"open": "~BL17~", "close": "~BL17~", "className": "blue-hl-17"}, {"open": "~BL18~", "close": "~BL18~", "className": "blue-hl-18"}, {"open": "~BL19~", "close": "~BL19~", "className": "blue-hl-19"}, {"open": "~BL20~", "close": "~BL20~", "className": "blue-hl-20"}, {"open": "~BL21~", "close": "~BL21~", "className": "blue-hl-21"}, {"open": "~BL22~", "close": "~BL22~", "className": "blue-hl-22"}, {"open": "~BL23~", "close": "~BL23~", "className": "blue-hl-23"}, {"open": "~BL24~", "close": "~BL24~", "className": "blue-hl-24"}, {"open": "~BL25~", "close": "~BL25~", "className": "blue-hl-25"}, {"open": "~BL26~", "close": "~BL26~", "className": "blue-hl-26"}, {"open": "~BL27~", "close": "~BL27~", "className": "blue-hl-27"}, {"open": "~BL28~", "close": "~BL28~", "className": "blue-hl-28"}, {"open": "~BL29~", "close": "~BL29~", "className": "blue-hl-29"}, {"open": "~BL30~", "close": "~BL30~", "className": "blue-hl-30"}, {"open": "~BL31~", "close": "~BL31~", "className": "blue-hl-31"}, {"open": "~BL32~", "close": "~BL32~", "className": "blue-hl-32"}, {"open": "~BL33~", "close": "~BL33~", "className": "blue-hl-33"}, {"open": "~BL34~", "close": "~BL34~", "className": "blue-hl-34"}, {"open": "~BL35~", "close": "~BL35~", "className": "blue-hl-35"}, {"open": "~BL36~", "close": "~BL36~", "className": "blue-hl-36"}, {"open": "~BL37~", "close": "~BL37~", "className": "blue-hl-37"}, {"open": "~BL38~", "close": "~BL38~", "className": "blue-hl-38"}, {"open": "~BL39~", "close": "~BL39~", "className": "blue-hl-39"}, {"open": "~BL40~", "close": "~BL40~", "className": "blue-hl-40"}, {"open": "~BL41~", "close": "~BL41~", "className": "blue-hl-41"}, {"open": "~BL42~", "close": "~BL42~", "className": "blue-hl-42"}, {"open": "~BL43~", "close": "~BL43~", "className": "blue-hl-43"}, {"open": "~BL44~", "close": "~BL44~", "className": "blue-hl-44"}, {"open": "~BL45~", "close": "~BL45~", "className": "blue-hl-45"}, {"open": "~BL46~", "close": "~BL46~", "className": "blue-hl-46"}, {"open": "~BL47~", "close": "~BL47~", "className": "blue-hl-47"}, {"open": "~BL48~", "close": "~BL48~", "className": "blue-hl-48"}, {"open": "~BL49~", "close": "~BL49~", "className": "blue-hl-49"}, {"open": "~BL50~", "close": "~BL50~", "className": "blue-hl-50"}, {"open": "~PU1~", "close": "~PU1~", "className": "pool-hl-1"}, {"open": "~PU2~", "close": "~PU2~", "className": "pool-hl-2"}, {"open": "~PU3~", "close": "~PU3~", "className": "pool-hl-3"}, {"open": "~PU4~", "close": "~PU4~", "className": "pool-hl-4"}, {"open": "~PU5~", "close": "~PU5~", "className": "pool-hl-5"}, {"open": "~PU6~", "close": "~PU6~", "className": "pool-hl-6"}, {"open": "~PU7~", "close": "~PU7~", "className": "pool-hl-7"}, {"open": "~PU8~", "close": "~PU8~", "className": "pool-hl-8"}, {"open": "~PU9~", "close": "~PU9~", "className": "pool-hl-9"}, {"open": "~PU10~", "close": "~PU10~", "className": "pool-hl-10"}, {"open": "~PU11~", "close": "~PU11~", "className": "pool-hl-11"}, {"open": "~PU12~", "close": "~PU12~", "className": "pool-hl-12"}, {"open": "~PU13~", "close": "~PU13~", "className": "pool-hl-13"}, {"open": "~PU14~", "close": "~PU14~", "className": "pool-hl-14"}, {"open": "~PU15~", "close": "~PU15~", "className": "pool-hl-15"}, {"open": "~PU16~", "close": "~PU16~", "className": "pool-hl-16"}, {"open": "~PU17~", "close": "~PU17~", "className": "pool-hl-17"}, {"open": "~PU18~", "close": "~PU18~", "className": "pool-hl-18"}, {"open": "~PU19~", "close": "~PU19~", "className": "pool-hl-19"}, {"open": "~PU20~", "close": "~PU20~", "className": "pool-hl-20"}, {"open": "~PU21~", "close": "~PU21~", "className": "pool-hl-21"}, {"open": "~PU22~", "close": "~PU22~", "className": "pool-hl-22"}, {"open": "~PU23~", "close": "~PU23~", "className": "pool-hl-23"}, {"open": "~PU24~", "close": "~PU24~", "className": "pool-hl-24"}, {"open": "~PU25~", "close": "~PU25~", "className": "pool-hl-25"}, {"open": "~PU26~", "close": "~PU26~", "className": "pool-hl-26"}, {"open": "~PU27~", "close": "~PU27~", "className": "pool-hl-27"}, {"open": "~PU28~", "close": "~PU28~", "className": "pool-hl-28"}, {"open": "~PU29~", "close": "~PU29~", "className": "pool-hl-29"}, {"open": "~PU30~", "close": "~PU30~", "className": "pool-hl-30"}, {"open": "~PU31~", "close": "~PU31~", "className": "pool-hl-31"}, {"open": "~PU32~", "close": "~PU32~", "className": "pool-hl-32"}, {"open": "~PU33~", "close": "~PU33~", "className": "pool-hl-33"}, {"open": "~PU34~", "close": "~PU34~", "className": "pool-hl-34"}, {"open": "~PU35~", "close": "~PU35~", "className": "pool-hl-35"}, {"open": "~PU36~", "close": "~PU36~", "className": "pool-hl-36"}, {"open": "~PU37~", "close": "~PU37~", "className": "pool-hl-37"}, {"open": "~PU38~", "close": "~PU38~", "className": "pool-hl-38"}, {"open": "~PU39~", "close": "~PU39~", "className": "pool-hl-39"}, {"open": "~PU40~", "close": "~PU40~", "className": "pool-hl-40"}, {"open": "~PU41~", "close": "~PU41~", "className": "pool-hl-41"}, {"open": "~PU42~", "close": "~PU42~", "className": "pool-hl-42"}, {"open": "~PU43~", "close": "~PU43~", "className": "pool-hl-43"}, {"open": "~PU44~", "close": "~PU44~", "className": "pool-hl-44"}, {"open": "~PU45~", "close": "~PU45~", "className": "pool-hl-45"}, {"open": "~PU46~", "close": "~PU46~", "className": "pool-hl-46"}, {"open": "~PU47~", "close": "~PU47~", "className": "pool-hl-47"}, {"open": "~PU48~", "close": "~PU48~", "className": "pool-hl-48"}, {"open": "~PU49~", "close": "~PU49~", "className": "pool-hl-49"}, {"open": "~PU50~", "close": "~PU50~", "className": "pool-hl-50"}, {"open": "~CPR~", "close": "~CPR~", "className": "mkt-cp-red"}, {"open": "~CPO~", "close": "~CPO~", "className": "mkt-cp-orange"}, {"open": "~CPA~", "close": "~CPA~", "className": "mkt-cp-amber"}, {"open": "~CPY~", "close": "~CPY~", "className": "mkt-cp-yellow"}, {"open": "~CPL~", "close": "~CPL~", "className": "mkt-cp-lime"}, {"open": "~CPG~", "close": "~CPG~", "className": "mkt-cp-green"}, {"open": "~CPE~", "close": "~CPE~", "className": "mkt-cp-emerald"}, {"open": "~CPT~", "close": "~CPT~", "className": "mkt-cp-teal"}, {"open": "~CPC~", "close": "~CPC~", "className": "mkt-cp-cyan"}, {"open": "~CPS~", "close": "~CPS~", "className": "mkt-cp-sky"}, {"open": "~CPB~", "close": "~CPB~", "className": "mkt-cp-blue"}, {"open": "~CPI~", "close": "~CPI~", "className": "mkt-cp-indigo"}, {"open": "~CPV~", "close": "~CPV~", "className": "mkt-cp-violet"}, {"open": "~CPF~", "close": "~CPF~", "className": "mkt-cp-fuchsia"}, {"open": "~CPP~", "close": "~CPP~", "className": "mkt-cp-pink"}, {"open": "~CPQ~", "close": "~CPQ~", "className": "mkt-cp-slate"}, {"open": "~BP1~", "close": "~BP1~", "className": "bcp-tide"}, {"open": "~BP2~", "close": "~BP2~", "className": "bcp-highlighter"}, {"open": "~BP3~", "close": "~BP3~", "className": "bcp-bevel"}, {"open": "~BP4~", "close": "~BP4~", "className": "bcp-stitch"}, {"open": "~BP5~", "close": "~BP5~", "className": "bcp-scan"}, {"open": "~BP6~", "close": "~BP6~", "className": "bcp-hatch"}, {"open": "~BP7~", "close": "~BP7~", "className": "bcp-emboss"}, {"open": "~BP8~", "close": "~BP8~", "className": "bcp-halo"}, {"open": "~BP9~", "close": "~BP9~", "className": "bcp-dots"}, {"open": "~BP10~", "close": "~BP10~", "className": "bcp-marker"}, {"open": "~PL1~", "close": "~PL1~", "className": "pill-hl-red"}, {"open": "~PL2~", "close": "~PL2~", "className": "pill-hl-orange"}, {"open": "~PL3~", "close": "~PL3~", "className": "pill-hl-amber"}, {"open": "~PL4~", "close": "~PL4~", "className": "pill-hl-yellow"}, {"open": "~PL5~", "close": "~PL5~", "className": "pill-hl-lime"}, {"open": "~PL6~", "close": "~PL6~", "className": "pill-hl-green"}, {"open": "~PL7~", "close": "~PL7~", "className": "pill-hl-emerald"}, {"open": "~PL8~", "close": "~PL8~", "className": "pill-hl-teal"}, {"open": "~PL9~", "close": "~PL9~", "className": "pill-hl-cyan"}, {"open": "~PL10~", "close": "~PL10~", "className": "pill-hl-sky"}, {"open": "~PL11~", "close": "~PL11~", "className": "pill-hl-blue"}, {"open": "~PL12~", "close": "~PL12~", "className": "pill-hl-indigo"}, {"open": "~PL13~", "close": "~PL13~", "className": "pill-hl-violet"}, {"open": "~PL14~", "close": "~PL14~", "className": "pill-hl-fuchsia"}, {"open": "~PL15~", "close": "~PL15~", "className": "pill-hl-pink"}, {"open": "~PL16~", "close": "~PL16~", "className": "pill-hl-slate"}, {"open": "~PS1~", "close": "~PS1~", "className": "mkt-pool-tide"}, {"open": "~PS2~", "close": "~PS2~", "className": "mkt-pool-sunset"}, {"open": "~PS3~", "close": "~PS3~", "className": "mkt-pool-chlorine"}, {"open": "~PS4~", "close": "~PS4~", "className": "mkt-pool-beachball"}, {"open": "~PS5~", "close": "~PS5~", "className": "mkt-pool-wave"}, {"open": "~PS6~", "close": "~PS6~", "className": "mkt-pool-lounger"}, {"open": "~PS7~", "close": "~PS7~", "className": "mkt-pool-deep"}, {"open": "~PS8~", "close": "~PS8~", "className": "mkt-pool-foam"}, {"open": "~PS9~", "close": "~PS9~", "className": "mkt-pool-lifeguard"}, {"open": "~PS10~", "close": "~PS10~", "className": "mkt-pool-fusion"}, {"open": "~AU1~", "close": "~AU1~", "className": "mkt-autumn-harvest"}, {"open": "~AU2~", "close": "~AU2~", "className": "mkt-autumn-pumpkin"}, {"open": "~AU3~", "close": "~AU3~", "className": "mkt-autumn-cider"}, {"open": "~AU4~", "close": "~AU4~", "className": "mkt-autumn-candy"}, {"open": "~AU5~", "close": "~AU5~", "className": "mkt-autumn-leaves"}, {"open": "~AU6~", "close": "~AU6~", "className": "mkt-autumn-golden"}, {"open": "~AU7~", "close": "~AU7~", "className": "mkt-autumn-bonfire"}, {"open": "~AU8~", "close": "~AU8~", "className": "mkt-autumn-frost"}, {"open": "~AU9~", "close": "~AU9~", "className": "mkt-autumn-flannel"}, {"open": "~AU10~", "close": "~AU10~", "className": "mkt-autumn-orchard"}, {"open": "~WN1~", "close": "~WN1~", "className": "mkt-winter-icicle"}, {"open": "~WN2~", "close": "~WN2~", "className": "mkt-winter-frost"}, {"open": "~WN3~", "close": "~WN3~", "className": "mkt-winter-pine"}, {"open": "~WN4~", "close": "~WN4~", "className": "mkt-winter-garnet"}, {"open": "~WN5~", "close": "~WN5~", "className": "mkt-winter-snowdrift"}, {"open": "~WN6~", "close": "~WN6~", "className": "mkt-winter-aurora"}, {"open": "~WN7~", "close": "~WN7~", "className": "mkt-winter-pond"}, {"open": "~WN8~", "close": "~WN8~", "className": "mkt-winter-seal"}, {"open": "~WN9~", "close": "~WN9~", "className": "mkt-winter-blizzard"}, {"open": "~WN10~", "close": "~WN10~", "className": "mkt-winter-cranberry"}, {"open": "~FR1~", "close": "~FR1~", "className": "mkt-fruit-apple"}, {"open": "~FR2~", "close": "~FR2~", "className": "mkt-fruit-mango"}, {"open": "~FR3~", "close": "~FR3~", "className": "mkt-fruit-grape"}, {"open": "~FR4~", "close": "~FR4~", "className": "mkt-fruit-strawberry"}, {"open": "~FR5~", "close": "~FR5~", "className": "mkt-fruit-blueberry"}, {"open": "~FR6~", "close": "~FR6~", "className": "mkt-fruit-orange"}, {"open": "~FR7~", "close": "~FR7~", "className": "mkt-fruit-lemon"}, {"open": "~FR8~", "close": "~FR8~", "className": "mkt-fruit-lime"}, {"open": "~FR9~", "close": "~FR9~", "className": "mkt-fruit-cherry"}, {"open": "~FR10~", "close": "~FR10~", "className": "mkt-fruit-peach"}, {"open": "~FR11~", "close": "~FR11~", "className": "mkt-fruit-pear"}, {"open": "~FR12~", "close": "~FR12~", "className": "mkt-fruit-plum"}, {"open": "~FR13~", "close": "~FR13~", "className": "mkt-fruit-kiwi"}, {"open": "~FR14~", "close": "~FR14~", "className": "mkt-fruit-pineapple"}, {"open": "~FR15~", "close": "~FR15~", "className": "mkt-fruit-watermelon"}, {"open": "~FR16~", "close": "~FR16~", "className": "mkt-fruit-banana"}, {"open": "~FR17~", "close": "~FR17~", "className": "mkt-fruit-coconut"}, {"open": "~FR18~", "close": "~FR18~", "className": "mkt-fruit-raspberry"}, {"open": "~FR19~", "close": "~FR19~", "className": "mkt-fruit-blackberry"}, {"open": "~FR20~", "close": "~FR20~", "className": "mkt-fruit-pomegranate"}, {"open": "~HK1~", "close": "~HK1~", "className": "mkt-hacker-prompt"}, {"open": "~HK2~", "close": "~HK2~", "className": "mkt-hacker-matrix"}, {"open": "~HK3~", "close": "~HK3~", "className": "mkt-hacker-amber"}, {"open": "~HK4~", "close": "~HK4~", "className": "mkt-hacker-scan"}, {"open": "~HK5~", "close": "~HK5~", "className": "mkt-hacker-alert"}, {"open": "~HK6~", "close": "~HK6~", "className": "mkt-hacker-hex"}, {"open": "~HK7~", "close": "~HK7~", "className": "mkt-hacker-root"}, {"open": "~HK8~", "close": "~HK8~", "className": "mkt-hacker-ghost"}, {"open": "~HK9~", "close": "~HK9~", "className": "mkt-hacker-ice"}, {"open": "~HK10~", "close": "~HK10~", "className": "mkt-hacker-panic"}, {"open": "~HK11~", "close": "~HK11~", "className": "mkt-hacker-null"}, {"open": "~HK12~", "close": "~HK12~", "className": "mkt-hacker-bitflip"}, {"open": "~HK13~", "close": "~HK13~", "className": "mkt-hacker-firewall"}, {"open": "~HK14~", "close": "~HK14~", "className": "mkt-hacker-darknet"}, {"open": "~HK15~", "close": "~HK15~", "className": "mkt-hacker-sniffer"}, {"open": "~HK16~", "close": "~HK16~", "className": "mkt-hacker-overclock"}, {"open": "~HK17~", "close": "~HK17~", "className": "mkt-hacker-leak"}, {"open": "~HK18~", "close": "~HK18~", "className": "mkt-hacker-zeroday"}, {"open": "~HK19~", "close": "~HK19~", "className": "mkt-hacker-backdoor"}, {"open": "~HK20~", "close": "~HK20~", "className": "mkt-hacker-cipher"}, {"open": "~HK21~", "close": "~HK21~", "className": "mkt-hacker-daemon"}, {"open": "~HK22~", "close": "~HK22~", "className": "mkt-hacker-fork"}, {"open": "~HK23~", "close": "~HK23~", "className": "mkt-hacker-segfault"}, {"open": "~HK24~", "close": "~HK24~", "className": "mkt-hacker-uptime"}, {"open": "~HK25~", "close": "~HK25~", "className": "mkt-hacker-latency"}, {"open": "~HK26~", "close": "~HK26~", "className": "mkt-hacker-mainframe"}, {"open": "~HK27~", "close": "~HK27~", "className": "mkt-hacker-punchcard"}, {"open": "~HK28~", "close": "~HK28~", "className": "mkt-hacker-turing"}, {"open": "~HK29~", "close": "~HK29~", "className": "mkt-hacker-quantum"}, {"open": "~HK30~", "close": "~HK30~", "className": "mkt-hacker-sudo"}, {"open": "~MG1~", "close": "~MG1~", "className": "mkt-mg-red"}, {"open": "~MG2~", "close": "~MG2~", "className": "mkt-mg-orange"}, {"open": "~MG3~", "close": "~MG3~", "className": "mkt-mg-amber"}, {"open": "~MG4~", "close": "~MG4~", "className": "mkt-mg-yellow"}, {"open": "~MG5~", "close": "~MG5~", "className": "mkt-mg-lime"}, {"open": "~MG6~", "close": "~MG6~", "className": "mkt-mg-green"}, {"open": "~MG7~", "close": "~MG7~", "className": "mkt-mg-emerald"}, {"open": "~MG8~", "close": "~MG8~", "className": "mkt-mg-teal"}, {"open": "~MG9~", "close": "~MG9~", "className": "mkt-mg-cyan"}, {"open": "~MG10~", "close": "~MG10~", "className": "mkt-mg-sky"}, {"open": "~MG11~", "close": "~MG11~", "className": "mkt-mg-blue"}, {"open": "~MG12~", "close": "~MG12~", "className": "mkt-mg-indigo"}, {"open": "~MG13~", "close": "~MG13~", "className": "mkt-mg-violet"}, {"open": "~MG14~", "close": "~MG14~", "className": "mkt-mg-fuchsia"}, {"open": "~MG15~", "close": "~MG15~", "className": "mkt-mg-pink"}, {"open": "~MG16~", "close": "~MG16~", "className": "mkt-mg-slate"}, {"open": "~DW1~", "close": "~DW1~", "className": "mkt-dew-cyan"}, {"open": "~DW2~", "close": "~DW2~", "className": "mkt-dew-orange"}, {"open": "~DW3~", "close": "~DW3~", "className": "mkt-dew-green"}, {"open": "~DW4~", "close": "~DW4~", "className": "mkt-dew-red"}, {"open": "~DW5~", "close": "~DW5~", "className": "mkt-dew-purple"}, {"open": "~DW6~", "close": "~DW6~", "className": "mkt-dew-pink"}, {"open": "~DW7~", "close": "~DW7~", "className": "mkt-dew-yellow"}, {"open": "~DW8~", "close": "~DW8~", "className": "mkt-dew-blue"}, {"open": "~DW9~", "close": "~DW9~", "className": "mkt-dew-lime"}, {"open": "~DW10~", "close": "~DW10~", "className": "mkt-dew-teal"}, {"open": "~DW11~", "close": "~DW11~", "className": "mkt-dew-gold"}, {"open": "~DW12~", "close": "~DW12~", "className": "mkt-dew-slate"}, {"open": "~DW13~", "close": "~DW13~", "className": "mkt-dew-white"}, {"open": "~DW14~", "close": "~DW14~", "className": "mkt-dew-black"}, {"open": "~DW15~", "close": "~DW15~", "className": "mkt-dew-fog"}, {"open": "~DW16~", "close": "~DW16~", "className": "mkt-dew-turquoise"}, {"open": "~BB1~", "close": "~BB1~", "className": "mkt-bubble-red"}, {"open": "~BB2~", "close": "~BB2~", "className": "mkt-bubble-coral"}, {"open": "~BB3~", "close": "~BB3~", "className": "mkt-bubble-orange"}, {"open": "~BB4~", "close": "~BB4~", "className": "mkt-bubble-amber"}, {"open": "~BB5~", "close": "~BB5~", "className": "mkt-bubble-gold"}, {"open": "~BB6~", "close": "~BB6~", "className": "mkt-bubble-yellow"}, {"open": "~BB7~", "close": "~BB7~", "className": "mkt-bubble-cream"}, {"open": "~BB8~", "close": "~BB8~", "className": "mkt-bubble-lime"}, {"open": "~BB9~", "close": "~BB9~", "className": "mkt-bubble-olive"}, {"open": "~BB10~", "close": "~BB10~", "className": "mkt-bubble-green"}, {"open": "~BB11~", "close": "~BB11~", "className": "mkt-bubble-emerald"}, {"open": "~BB12~", "close": "~BB12~", "className": "mkt-bubble-mint"}, {"open": "~BB13~", "close": "~BB13~", "className": "mkt-bubble-teal"}, {"open": "~BB14~", "close": "~BB14~", "className": "mkt-bubble-turquoise"}, {"open": "~BB15~", "close": "~BB15~", "className": "mkt-bubble-cyan"}, {"open": "~BB16~", "close": "~BB16~", "className": "mkt-bubble-sky"}, {"open": "~BB17~", "close": "~BB17~", "className": "mkt-bubble-blue"}, {"open": "~BB18~", "close": "~BB18~", "className": "mkt-bubble-navy"}, {"open": "~BB19~", "close": "~BB19~", "className": "mkt-bubble-indigo"}, {"open": "~BB20~", "close": "~BB20~", "className": "mkt-bubble-violet"}, {"open": "~BB21~", "close": "~BB21~", "className": "mkt-bubble-purple"}, {"open": "~BB22~", "close": "~BB22~", "className": "mkt-bubble-lavender"}, {"open": "~BB23~", "close": "~BB23~", "className": "mkt-bubble-fuchsia"}, {"open": "~BB24~", "close": "~BB24~", "className": "mkt-bubble-pink"}, {"open": "~BB25~", "close": "~BB25~", "className": "mkt-bubble-rose"}, {"open": "~BB26~", "close": "~BB26~", "className": "mkt-bubble-brown"}, {"open": "~BB27~", "close": "~BB27~", "className": "mkt-bubble-white"}, {"open": "~BB28~", "close": "~BB28~", "className": "mkt-bubble-fog"}, {"open": "~BB29~", "close": "~BB29~", "className": "mkt-bubble-slate"}, {"open": "~BB30~", "close": "~BB30~", "className": "mkt-bubble-black"}]
def getColumnName(colIndex):
    name = ""
    while colIndex >= 0:
        name = String.fromCharCode((colIndex % 26) + 65) + name
        colIndex = Math.floor(colIndex / 26) - 1
    return name
# Parse "A1" into { col: 0, row: 1 }
def parseCellId(cellId):
    colMatch = cellId.match(regex("[A-Z]+", ""))[0]
    rowMatch = parseInt(cellId.match(regex("\\d+", ""))[0])
    let colIdx = 0
    cfor let i = 0; i < colMatch.length; i += 1:
        colIdx = (colIdx * 26) + (colMatch.charCodeAt(i) - 64)
    return {"col": colIdx - 1, "row": rowMatch}
def escapeRegExp(string):
    return string.replace(regex("[.*+?^${}()|[\\]\\\\]", "g"), "\\$&")
def escapeHtml(s):
    return String(s).replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;").replace(regex("\"", "g"), "&quot;")
def applyKeydownFormatting(text):
    if not text:
        return ""
    # Placeholder alphabet: private-use chars (never typed, grep-safe)!
    PH = lambda i: f"{i}"
    PH_RE = regex("(\\d+)", "g")
    # Protect already-styled spans FIRST: re-renders must never destroy them!
    # (Without this, the escaping below turns live spans into dead text!)
    kept = []
    @arrow
    def _cbw2hi_1(html):
        kept.push(html)
        return PH(kept.length - 1)
    stash = _cbw2hi_1
    # Spark markers before escaping: & escaping would eat the && delimiters!
    @arrow
    def _cbw2hi_2(m, inner):
        safe = inner.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
        return stash(f"<span class=\"spark-text\">{safe}</span>")
    html = text.toString().replace(regex("(?<!\\+\\+[A-Z]{1,2})&&([\\s\\S]*?)(?<!\\+\\+[A-Z]{1,2})&&", "g"), _cbw2hi_2)
    html = html.replace(regex("<span class=\"[^\"<>]*\">[^<]*?<\\/span>", "g"), stash)
    html = html.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
    # Line shortcuts: "# " "## " "### " headings, "#### " to "###### " more headings, "#= " the mega header, "* " a bullet!
    @arrow
    def _cbw2hi_3(line):
        lp = regex("^(\\s*)(#{1,6}|#=|\\*)\\s+(\\S.*)$", "").exec(line)
        if not lp:
            return line
        if lp[2] == "*":
            return ((lp[1] + "<span class=\"bulleted-list\">") + lp[3]) + "</span>"
        marker = "~MH~" if (lp[2] == "#=") else (("~H" + lp[2].length) + "~")
        return ((lp[1] + marker) + lp[3]) + marker
    html = html.split("\n").map(_cbw2hi_3).join("\n")
    # (the text is HTML-escaped by now, so a style whose marks hold & < > must be looked for in its escaped form: ++R&& is ++R&amp;&amp; here)
    escMarks = lambda t: t.replace(regex("&", "g"), "&amp;").replace(regex("<", "g"), "&lt;").replace(regex(">", "g"), "&gt;")
    @arrow
    def _cbw2hi_4(def_):
        js(r"""const o = def_._o || (def_._o = escMarks(def_.open)), c = def_._c || (def_._c = escMarks(def_.close));""")
        declare o, c
        if html.indexOf(o) == (-1):
            return
        # nothing to do (there are ~2,000 styles now)
        js(r"""const regex_ = def_._re || (def_._re = new RegExp(escapeRegExp(o) + '(.*?)' + escapeRegExp(c), 'g'));""")
        declare regex_
        regex_.lastIndex = 0
        if def_.className:
            html = html.replace(regex_, f"<span class=\"{def_.className}\">$1</span>")
        elif def_.tagName:
            html = html.replace(regex_, f"<{def_.tagName}>$1</{def_.tagName}>")
    keydownDefinitions.forEach(_cbw2hi_4)
    html = html.replace(PH_RE, lambda m, i: kept[+i])
    return html
# Markers for a toolbar class, so styles stay as typeable Keydown text!
def keydownMarkersFor(className):
    # Headings are line shortcuts now: "# " to "###### ", and "#= " for the mega header!
    line = {"header-1": "# ", "header-2": "## ", "header-3": "### ", "header-4": "#### ", "header-5": "##### ", "header-6": "###### ", "mega-header": "#= "}[className]
    if line:
        return {"open": line, "close": ""}
    def_ = keydownDefinitions.find(lambda d: d.className == className)
    return {"open": def_.open, "close": def_.close} if def_ else None
# ==========================================
# WORKBOOK MODEL
# ==========================================
BOOK_KEY = "imbuer-book-v2"
LEGACY_KEY = "imbuer-sheet-v1"
PREFS_KEY = "imbuer-prefs-v1"
DEF_W = 88
DEF_H = 24
HDR_H = 24
ROWHDR_W = 46
MAX_ROWS = 2000
MAX_COLS = 104
REF_COLORS = ["#3b6fd8", "#d64545", "#8e44ad", "#1f9d55", "#e07b00", "#0e9fb8", "#d63384", "#6d5d00"]
book = None
prefs = {"limited": False, "gridlines": True, "headings": True, "formulaBar": True, "dark": False, "anim": True, "sound": True, "zoom": 1, "showFormulas": False, "layout": "excel", "sideCollapsed": False, "crosshair": False, "banded": False}
calc = {"values": [], "hints": []}
def uid():
    return Math.random().toString(36).slice(2, 9)
def newSheet(name, rows, cols):
    return {"id": uid(), "name": name, "rows": rows or 100, "cols": cols or 26, "data": {}, "styles": {}, "notes": {}, "colW": {}, "rowH": {}, "hiddenRows": {}, "hiddenCols": {}, "freeze": {"r": 0, "c": 0}, "cf": [], "charts": [], "sparks": {}, "filter": None, "tabColor": None, "validation": [], "merges": [], "links": {}}
def newBook():
    return {"name": "Book1", "sheets": [newSheet("Sheet1")], "active": 0}
def fixSheet(s):
    d = newSheet(s.name or "Sheet")
    for k in Object.keys(d):
        if (s[k] == undefined) or (((s[k] is null) and (k != "filter")) and (k != "tabColor")):
            s[k] = d[k]
    s.rows = Math.max(1, Math.min(MAX_ROWS, (s.rows | 0) or 100))
    s.cols = Math.max(1, Math.min(MAX_COLS, (s.cols | 0) or 26))
    return s
def sh():
    return book.sheets[book.active]
def idOf(r, c):
    return getColumnName(c) + r
def rcOf(id):
    p = parseCellId(id)
    return {"r": p.row, "c": p.col}
def persistSheets():
    clearTimeout(persistSheets.t)
    persistSheets.t = setTimeout(saveNow, 250)
def saveNow():
    try:
        if (typeof(localStorage)) == "undefined":
            return
        localStorage.setItem(BOOK_KEY, JSON.stringify(book))
    except Exception as e:
        pass
def savePrefs():
    try:
        localStorage.setItem(PREFS_KEY, JSON.stringify(prefs))
    except Exception as e:
        pass
# Old single-sheet saves (imbuer-sheet-v1) become Sheet1 of a new workbook!
def migrateLegacy(doc):
    b = newBook()
    s = b.sheets[0]
    if doc.cellData and ((typeof(doc.cellData)) == "object"):
        for k in Object.keys(doc.cellData):
            if regex("^[A-Z]+\\d+$", "").test(k) and (doc.cellData[k] != ""):
                s.data[k] = String(doc.cellData[k])
    if doc.cellStyles and ((typeof(doc.cellStyles)) == "object"):
        for k in Object.keys(doc.cellStyles):
            const o = doc.cellStyles[k] or {}
            const st = {}
            if o.bg and (o.bg.toLowerCase() != "#ffffff"):
                st.fill = o.bg
            if o.border and (o.border.toLowerCase() != "#cbd5e1"):
                st.bt = st.bb = st.bl = st.br = "thin " + o.border
            if Object.keys(st).length:
                s.styles[k] = st
    if Number.isInteger(doc.numRows):
        s.rows = Math.max(100, Math.min(MAX_ROWS, doc.numRows))
    if Number.isInteger(doc.numCols):
        s.cols = Math.max(26, Math.min(MAX_COLS, doc.numCols))
    return b
firstVisit = False
def restoreSheets():
    book = None
    try:
        if (typeof(localStorage)) != "undefined":
            firstVisit = (not localStorage.getItem(BOOK_KEY)) and (not localStorage.getItem(LEGACY_KEY))
            const raw = localStorage.getItem(BOOK_KEY)
            if raw:
                const b = JSON.parse(raw)
                if (b and Array.isArray(b.sheets)) and b.sheets.length:
                    b.sheets.forEach(fixSheet)
                    b.active = Math.max(0, Math.min(b.sheets.length - 1, b.active | 0))
                    b.name = b.name or "Book1"
                    book = b
            if not book:
                const old = localStorage.getItem(LEGACY_KEY)
                if old:
                    book = migrateLegacy(JSON.parse(old))
            const p = localStorage.getItem(PREFS_KEY)
            if p:
                Object.assign(prefs, JSON.parse(p))
            elif window.matchMedia and matchMedia("(prefers-reduced-motion: reduce)").matches:
                prefs.anim = False
    except Exception as e:
        pass
    if not book:
        book = newBook()
# ==========================================
# VALUES & DISPLAY FORMATTING
# ==========================================
def valueAt(r, c, si):
    v = (calc.values[book.active if (si == undefined) else si] or {})[idOf(r, c)]
    return None if (v == undefined) else v
def isErrVal(v):
    return ((not (not v)) and ((typeof(v)) == "object")) and ((typeof(v.code)) == "string")
def plainValue(v):
    return v.code if isErrVal(v) else v
def fmtGeneral(n):
    if Number.isInteger(n) and (Math.abs(n) < 1e11):
        return String(n)
    abs = Math.abs(n)
    if (abs != 0) and ((abs >= 1e11) or (abs < 1e-9)):
        return n.toExponential(5).replace(regex("\\.?0+e", ""), "E").replace("E+", "E+").replace(regex("e", ""), "E")
    s = String(parseFloat(n.toPrecision(10)))
    if s.length > 11:
        const intLen = String(Math.trunc(abs)).length + (1 if (n < 0) else 0)
        s = String(parseFloat(n.toFixed(Math.max(0, 10 - intLen))))
    return s
def withCommas(s):
    p = s.split(".")
    p[0] = p[0].replace(regex("\\B(?=(\\d{3})+(?!\\d))", "g"), ",")
    return p.join(".")
MONTHS_SHORT = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
MONTHS_LONG = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
DAYS_LONG = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
FORMATS = {"general": {"label": "General", "sample": "Abc 123"}, "number": {"label": "Number", "sample": "1234.00", "dec": 2}, "currency": {"label": "Currency", "sample": "$1,234.00", "dec": 2}, "accounting": {"label": "Accounting", "sample": "$ 1,234.00", "dec": 2}, "date": {"label": "Short Date", "sample": "10/18/2026"}, "longdate": {"label": "Long Date", "sample": "Sunday, October 18, 2026"}, "time": {"label": "Time", "sample": "2:30:00 PM"}, "percent": {"label": "Percentage", "sample": "12.34%", "dec": 2}, "comma": {"label": "Comma", "sample": "1,234.00", "dec": 2}, "fraction": {"label": "Fraction", "sample": "1 1/4"}, "scientific": {"label": "Scientific", "sample": "1.23E+03", "dec": 2}, "text": {"label": "Text", "sample": "Abc"}}
def fmtFraction(n):
    sign = "-" if (n < 0) else ""
    n = Math.abs(n)
    whole = Math.floor(n)
    frac = n - whole
    if frac < 1e-9:
        return sign + whole
    best = [0, 1]
    err = 1
    cfor let d = 1; d <= 16; d += 1:
        const nu = Math.round(frac * d)
        const e = Math.abs(frac - (nu / d))
        if e < (err - 1e-12):
            err = e
            best = [nu, d]
    if best[0] == 0:
        return sign + whole
    if best[0] == best[1]:
        return sign + (whole + 1)
    return (((sign + ((whole + " ") if whole else "")) + best[0]) + "/") + best[1]
def formatValue(v, st, hint):
    if (v is null) or (v == undefined):
        return ""
    if isErrVal(v):
        return v.code
    if (typeof(v)) == "boolean":
        return "TRUE" if v else "FALSE"
    if (typeof(v)) != "number":
        return String(v)
    fmt = ((st and st.fmt) or hint) or "general"
    dec = st.dec if (st and (st.dec != undefined)) else (FORMATS[fmt].dec if (FORMATS[fmt] and (FORMATS[fmt].dec != undefined)) else 2)
    switch fmt:
        case "number":
            return ("-" if (v < 0) else "") + (withCommas(Math.abs(v).toFixed(dec)) if (st and st.sep) else Math.abs(v).toFixed(dec))
        case "currency":
            return (("-" if (v < 0) else "") + "$") + withCommas(Math.abs(v).toFixed(dec))
        case "accounting":
            return (("$ (" + withCommas(Math.abs(v).toFixed(dec))) + ")") if (v < 0) else ("$ -" if (v == 0) else ("$ " + withCommas(v.toFixed(dec))))
        case "percent":
            return (v * 100).toFixed(st.dec if (st and (st.dec != undefined)) else 0) + "%"
        case "comma":
            return ("-" if (v < 0) else "") + withCommas(Math.abs(v).toFixed(dec))
        case "scientific":
            return v.toExponential(dec).replace("e", "E").replace(regex("E(\\d)", ""), "E+$1")
        case "fraction":
            return fmtFraction(v)
        case "date", "longdate", "time", "datetime":
            js(r"""{
            const d = new Date(Date.UTC(1899, 11, 30) + Math.round(v * 86400000));
            if (isNaN(d.getTime())) return '#####';
            const time = () => {
                const h = d.getUTCHours();
                return ((h + 11) % 12 + 1) + ':' + String(d.getUTCMinutes()).padStart(2, '0') + ':' + String(d.getUTCSeconds()).padStart(2, '0') + (h < 12 ? ' AM' : ' PM');
            };
            const short = (d.getUTCMonth() + 1) + '/' + d.getUTCDate() + '/' + d.getUTCFullYear();
            if (fmt === 'date') return short;
            if (fmt === 'longdate') return DAYS_LONG[d.getUTCDay()] + ', ' + MONTHS_LONG[d.getUTCMonth()] + ' ' + d.getUTCDate() + ', ' + d.getUTCFullYear();
            if (fmt === 'time') return time();
            return short + ' ' + time().replace(/:\d\d (AM|PM)$/, ' $1');
        }""")
        case "text":
            return fmtGeneral(v)
        default:
            return fmtGeneral(v)
# What a cell shows (string) given its raw entry and computed value!
def displayText(r, c, si):
    s = sh() if (si == undefined) else book.sheets[si]
    id = idOf(r, c)
    raw = s.data[id]
    if (raw == undefined) or (raw == ""):
        return ""
    if prefs.showFormulas and (String(raw)[0] == "="):
        return String(raw)
    st = s.styles[id]
    if st and (st.fmt == "text"):
        return String(raw).replace(regex("^'", ""), "")
    hint = (calc.hints[book.active if (si == undefined) else si] or {})[id]
    return formatValue(valueAt(r, c, si), st, hint)
# ==========================================
# LAYOUT (pixel positions from sizes, so overlays line up exactly)
# ==========================================
layout = {"colX": [0], "rowY": [0, 0]}
cellEls = []
colHdrEls = []
rowHdrEls = []
filterHidden = {}
def zf():
    return prefs.zoom or 1
# ----- Limited grid (a view over the full sheet): only the rows and columns that are used, plus one spare, show up; the "+" buttons add more.
# The sheet itself keeps all its rows and columns (and exports the same), the rest are simply hidden like hidden rows and columns are.
LIM_MIN_R = 12
LIM_MIN_C = 6
limCur = None
# { r, c }: how many rows and columns show right now (null when the grid is not limited)
limBusy = False
def limitedOn():
    return not (not prefs.limited)
# a whole row or column means every shown cell of it: with Limited Grid on that is the shown part, not the hidden rest
def lastCol():
    return (limCur.c - 1) if limCur else (sh().cols - 1)
def lastRow():
    return limCur.r if limCur else sh().rows
def limExtent(s):
    mr = 0
    mc = -1
    @arrow
    def _cbw2hi_5(o):
        forin k in o:
            const m = regex("^([A-Z]+)(\\d+)$", "").exec(k)
            if not m:
                continue
            const c = FormulaEngine.colToIndex(m[1]) if FormulaEngine.colToIndex else colIdx(m[1])
            const r = +m[2]
            if r > mr:
                mr = r
            if c > mc:
                mc = c
    eat = _cbw2hi_5
    eat(s.data)
    eat(s.notes)
    # (colors alone do not widen the grid: coloring a whole row or column would otherwise bring every row or column back)
    return {"r": Math.min(s.rows, Math.max(LIM_MIN_R, mr + 2, s.limR or 0)), "c": Math.min(s.cols, Math.max(LIM_MIN_C, mc + 2, s.limC or 0))}
def colIdx(name):
    i = 0
    for ch in name:
        i = ((i * 26) + ch.charCodeAt(0)) - 64
    return i - 1
def colHidden(c):
    return not (not (sh().hiddenCols[c] or (limCur and (c >= limCur.c))))
# moving or clicking onto a cell past the edge shows it (the grid expands as you go)
def limReveal(r, c):
    if (not limitedOn()) or (not limCur):
        return False
    s = sh()
    grew = False
    if r > limCur.r:
        s.limR = Math.min(s.rows, r)
        grew = True
    if c >= limCur.c:
        s.limC = Math.min(s.cols, c + 1)
        grew = True
    if grew:
        initGrid()
        persistSheets()
    return grew
def limGrow(kind):
    s = sh()
    e = limExtent(s)
    if kind == "c":
        if e.c >= MAX_COLS:
            toast("That is the last column!")
            return
        s.limC = e.c + 1
        if s.limC > s.cols:
            s.cols = s.limC
    else:
        if e.r >= MAX_ROWS:
            toast("That is the last row!")
            return
        s.limR = e.r + 1
        if s.limR > s.rows:
            s.rows = s.limR
    initGrid()
    persistSheets()
def colWidth(c):
    s = sh()
    return 0 if (s.hiddenCols[c] or (limCur and (c >= limCur.c))) else (s.colW[c] or DEF_W)
def rowHeight(r):
    s = sh()
    return 0 if ((s.hiddenRows[r] or filterHidden[r]) or (limCur and (r > limCur.r))) else (s.rowH[r] or DEF_H)
def isRowHidden(r):
    return not (not ((sh().hiddenRows[r] or filterHidden[r]) or (limCur and (r > limCur.r))))
def hdrW():
    return Math.round(ROWHDR_W * zf()) if prefs.headings else 0
def hdrH():
    return Math.round(HDR_H * zf()) if prefs.headings else 0
def computeLayout():
    s = sh()
    limCur = limExtent(s) if limitedOn() else None
    z = zf()
    colX = [hdrW()]
    cfor let c = 0; c < s.cols; c += 1:
        colX.push(colX[c] + Math.round(colWidth(c) * z))
    rowY = [0, hdrH()]
    cfor let r = 1; r <= s.rows; r += 1:
        rowY.push(rowY[r] + Math.round(rowHeight(r) * z))
    layout = {"colX": colX, "rowY": rowY}
def scroller():
    return document.getElementById("grid-scroll")
# Frozen cells are sticky, so their on-screen spot follows the scroll!
def cellRect(r, c):
    L = layout
    x = L.colX[c]
    y = L.rowY[r]
    w = L.colX[c + 1] - x
    h = L.rowY[r + 1] - y
    f = sh().freeze
    sc = scroller()
    if sc:
        if isStuckRow(r):
            y = (Math.max(y, sc.scrollTop + layout.rowY[1]) if f.table else (y + sc.scrollTop)) - curFreezeShift
        if f.c and (c < f.c):
            x += sc.scrollLeft
    return {"x": x, "y": y, "w": w, "h": h}
def rangeRect(R):
    a = cellRect(R.r0, R.c0)
    b = cellRect(R.r1, R.c1)
    return {"x": a.x, "y": a.y, "w": Math.max(0, (b.x + b.w) - a.x), "h": Math.max(0, (b.y + b.h) - a.y)}
# Content coordinates under a pointer, honoring frozen panes!
def cellAtPoint(clientX, clientY):
    sc = scroller()
    box = sc.getBoundingClientRect()
    s = sh()
    vx = clientX - box.left
    vy = clientY - box.top
    x = vx + sc.scrollLeft
    y = vy + sc.scrollTop
    if s.freeze.c and (vx < layout.colX[s.freeze.c]):
        x = vx
    if (s.freeze.r and (not s.freeze.table)) and (vy < (layout.rowY[s.freeze.r + 1] - curFreezeShift)):
        y = vy + curFreezeShift
    elif s.freeze.r and s.freeze.table:
        const top = Math.max(layout.rowY[s.freeze.r] - sc.scrollTop, layout.rowY[1]) - curFreezeShift
        const hh = layout.rowY[s.freeze.r + 1] - layout.rowY[s.freeze.r]
        if (vy >= top) and (vy < (top + hh)):
            y = layout.rowY[s.freeze.r] + 1
    L = layout
    c = 0
    while (c < (s.cols - 1)) and (L.colX[c + 1] <= x):
        c += 1
    r = 1
    while (r < s.rows) and (L.rowY[r + 1] <= y):
        r += 1
    while (c > 0) and (colWidth(c) == 0):
        c -= 1
    return {"r": r, "c": c}
# ==========================================
# GRID BUILD & RENDER
# ==========================================
# ----- Frozen rows that let go at the end of their table: with freeze.table on, the frozen rows stay while the table right under them
# is on screen and scroll away with it once the table ends (the first blank row ends a table), like a table header should.
curFreezeShift = 0
# In table mode only the table's header row (the last frozen row) sticks: the rows above it (a title, say) scroll away like normal rows.
def isStuckRow(r):
    f = sh().freeze
    return not (not (f.r and ((r == f.r) if f.table else (r <= f.r))))
def stickTop(r):
    return layout.rowY[1] if sh().freeze.table else layout.rowY[r]
def tableEndRow(s):
    f = s.freeze.r
    rows = new Set()
    forin k in s.data:
        if (s.data[k] == "") or (s.data[k] == None):
            continue
        const m = regex("^[A-Z]+(\\d+)$", "").exec(k)
        if m:
            rows.add(+m[1])
    r = f + 1
    if not rows.has(r):
        return f
    while rows.has(r + 1):
        r += 1
    return r
def calcFreezeShift():
    s = sh()
    f = s.freeze
    sc = scroller()
    if (((not sc) or (not f.r)) or (not f.table)) or (not layout):
        return 0
    end = tableEndRow(s)
    if end <= f.r:
        return 0
    blockH = layout.rowY[f.r + 1] - layout.rowY[f.r]
    barBottom = Math.max(layout.rowY[f.r], sc.scrollTop + layout.rowY[1]) + blockH
    # where the header's bottom edge is (stuck, or in its own place)
    return Math.max(0, Math.min(barBottom - layout.rowY[end + 1], blockH))
def applyFreezeShift():
    next = calcFreezeShift()
    if next == curFreezeShift:
        return False
    curFreezeShift = next
    f = sh().freeze
    t = f"translateY({-next}px)" if next else ""
    cfor let r = 1; r <= f.r; r += 1:
        if not isStuckRow(r):
            continue
        if rowHdrEls[r]:
            rowHdrEls[r].style.transform = t
        if cellEls[r]:
            for td in cellEls[r]:
                if td:
                    td.style.transform = t
    return True
def stickyStyle(r, c):
    f = sh().freeze
    css = ""
    fr = isStuckRow(r)
    fc = f.c and (c < f.c)
    if fr:
        css += f"position:sticky;top:{stickTop(r)}px;z-index:{4 if fc else 3};"
    if fc:
        css += ("" + String("" if fr else "position:sticky;") + "left:" + String(layout.colX[c]) + "px;" + String("" if fr else "z-index:3;"))
    # a frozen cell must cover what scrolls under it (a cell's own fill comes later and wins)
    if fr or fc:
        css += "background:var(--cell-bg);"
    if fr and curFreezeShift:
        css += f"transform:translateY({-curFreezeShift}px);"
    return css
def initGrid():
    s = sh()
    computeLayout()
    computeFilterHidden()
    computeLayout()
    curFreezeShift = calcFreezeShift()
    L = layout
    table = document.getElementById("grid")
    colgroup = document.getElementById("grid-cols")
    cols = f"<col style=\"width:{hdrW()}px\">"
    cfor let c = 0; c < s.cols; c += 1:
        cols += f"<col style=\"width:{L.colX[c + 1] - L.colX[c]}px\">"
    if limCur and (limCur.c < MAX_COLS):
        cols += "<col style=\"width:34px\">"
    colgroup.innerHTML = cols
    table.style.width = (L.colX[s.cols] + (34 if (limCur and (limCur.c < MAX_COLS)) else 0)) + "px"
    table.style.setProperty("--z", zf())
    head = "<th class=\"corner\" title=\"Select all\"><span class=\"corner-tri\"></span></th>"
    cfor let c = 0; c < s.cols; c += 1:
        head += ("<th class=\"ch" + String(" hc" if colHidden(c) else "") + "\" data-c=\"" + String(c) + "\"><span>" + String(getColumnName(c)) + "</span><i class=\"rz rz-c\" data-c=\"" + String(c) + "\"></i></th>")
    if limCur and (limCur.c < MAX_COLS):
        head += "<th class=\"addc\" title=\"Add a column\">+</th>"
    headRow = document.getElementById("table-header-row")
    headRow.innerHTML = head
    headRow.style.height = hdrH() + "px"
    body = ""
    cfor let r = 1; r <= s.rows; r += 1:
        const h = L.rowY[r + 1] - L.rowY[r]
        body += ("<tr data-r=\"" + String(r) + "\" style=\"height:" + String(h) + "px;--rh:" + String(h) + "px\"" + String(" class=\"hr\"" if (h == 0) else "") + "><th class=\"rh\" data-r=\"" + String(r) + "\">" + String(r) + "<i class=\"rz rz-r\" data-r=\"" + String(r) + "\"></i></th>")
        cfor let c = 0; c < s.cols; c += 1:
            body += ("<td data-r=\"" + String(r) + "\" data-c=\"" + String(c) + "\"" + String(" class=\"hc\"" if colHidden(c) else "") + "></td>")
        body += "</tr>"
    tbody = document.getElementById("table-body")
    tbody.innerHTML = body
    cellEls = [None]
    rowHdrEls = [None]
    trs = tbody.children
    cfor let i = 0; i < trs.length; i += 1:
        const tr = trs[i]
        rowHdrEls.push(tr.firstChild)
        const row = []
        cfor let k = 1; k < tr.children.length; k += 1:
            row.push(tr.children[k])
        cellEls.push(row)
    colHdrEls = Array.from(headRow.querySelectorAll("th.ch"))
    oldFoot = table.querySelector("tfoot")
    if oldFoot:
        oldFoot.remove()
    if limCur and (limCur.r < MAX_ROWS):
        const foot = document.createElement("tfoot")
        foot.innerHTML = "<tr class=\"addr-row\"><th class=\"rh addr\" title=\"Add a row\">+</th></tr>"
        table.appendChild(foot)
        foot.querySelector(".addr").addEventListener("click", lambda: limGrow("r"))
    addc = headRow.querySelector(".addc")
    if addc:
        addc.addEventListener("click", lambda: limGrow("c"))
    applyFreezeChrome()
    document.getElementById("grid-inner").style.width = (L.colX[s.cols] + (34 if (limCur and (limCur.c < MAX_COLS)) else 0)) + "px"
    document.getElementById("grid-inner").style.height = (L.rowY[s.rows + 1] + (30 if (limCur and (limCur.r < MAX_ROWS)) else 0)) + "px"
    renderAll(False)
    if (typeof(renderCharts)) == "function":
        renderCharts(False)
    drawSel({"animate": False})
def applyFreezeChrome():
    s = sh()
    f = s.freeze
    cfor let c = 0; c < colHdrEls.length; c += 1:
        const th = colHdrEls[c]
        th.style.left = ""
        th.style.zIndex = ""
        if f.c and (c < f.c):
            th.style.left = layout.colX[c] + "px"
            th.style.zIndex = 9
            th.classList.add("frz")
        else:
            th.classList.remove("frz")
        th.classList.toggle("frz-edge", (not (not f.c)) and (c == (f.c - 1)))
    cfor let r = 1; r < rowHdrEls.length; r += 1:
        const th = rowHdrEls[r]
        if isStuckRow(r):
            th.style.top = stickTop(r) + "px"
            th.style.zIndex = 8
            th.classList.add("frz")
            th.style.transform = f"translateY({-curFreezeShift}px)" if curFreezeShift else ""
        else:
            th.style.top = ""
            th.style.zIndex = ""
            th.style.transform = ""
            th.classList.remove("frz")
        th.classList.toggle("frz-edge", (not (not f.r)) and (r == f.r))
    document.getElementById("grid").classList.toggle("has-freeze", not (not (f.r or f.c)))
    cl = document.getElementById("charts-layer")
    if cl:
        cl.classList.toggle("under-freeze", not (not (f.r or f.c)))
def borderShadow(st, edge):
    # "thin #333", "thick #333", "double #333" → [border color override, inset shadows]
    v = st and st[edge]
    if not v:
        return None
    kind, color = v.split(" ")
    return {"kind": kind, "color": color or "#000"}
def cellView(r, c):
    s = sh()
    id = idOf(r, c)
    raw = s.data[id]
    st = s.styles[id] or {}
    v = valueAt(r, c)
    isFormula = FormulaEngine.isFormulaText(raw)
    cls = ""
    style = stickyStyle(r, c)
    text = displayText(r, c)
    cf = cfFor(r, c, v) if ((typeof(cfFor)) == "function") else None
    # Fill & font
    fill = (cf and cf.fill) or st.fill
    if fill:
        style += f"background:{fill};"
    if cf and cf.bar:
        style += f"background-image:{cf.bar};background-repeat:no-repeat;background-position:2px 50%;background-size:{cf.barSize} 72%;"
    color = (cf and cf.color) or st.color
    # Dark mode: automatic text on a light fill turns dark so it stays readable!
    if (((not color) and fill) and prefs.dark) and isLightFill(fill):
        color = "#1b1b1b"
    elif ((color and prefs.dark) and (not (fill and isLightFill(fill)))) and (hexLum(color) < 0.45):
        color = liftHex(color)
    if color:
        style += f"color:{color};"
    if st.font:
        style += f"font-family:{st.font};"
    if st.size:
        style += f"font-size:{(st.size * zf()).toFixed(2)}px;"
    if st.b or (cf and cf.b):
        style += "font-weight:700;"
    if st.i:
        style += "font-style:italic;"
    deco = []
    if st.u:
        deco.push("underline")
    if st.s:
        deco.push("line-through")
    if deco.length:
        style += ("text-decoration:" + String(deco.join(" ")) + ";")
    # Borders (bottom/right ride the gridline, top/left are inset shadows)
    shadows = []
    bb = borderShadow(st, "bb")
    brr = borderShadow(st, "br")
    bt = borderShadow(st, "bt")
    bl = borderShadow(st, "bl")
    if bb:
        style += f"border-bottom-color:{bb.color};"
        if bb.kind == "thick":
            shadows.push(f"inset 0 -1px 0 {bb.color}")
        if bb.kind == "double":
            shadows.push("inset 0 -2px 0 var(--cell-bg)", f"inset 0 -3px 0 {bb.color}")
    if brr:
        style += f"border-right-color:{brr.color};"
        if brr.kind == "thick":
            shadows.push(f"inset -1px 0 0 {brr.color}")
    if bt:
        shadows.unshift(("inset 0 " + String(2 if (bt.kind == "thick") else 1) + "px 0 " + String(bt.color)))
    if bl:
        shadows.unshift(("inset " + String(2 if (bl.kind == "thick") else 1) + "px 0 0 " + String(bl.color)))
    if shadows.length:
        style += ("box-shadow:" + String(shadows.join(",")) + ";")
    # Alignment: numbers right, booleans & errors centered, text left (like Excel)!
    h = st.align
    if not h:
        h = "right" if (((typeof(v)) == "number") and (not prefs.showFormulas)) else ("center" if (((typeof(v)) == "boolean") or isErrVal(v)) else "left")
    va = st.valign or "bottom"
    if st.wrap:
        cls += " wrap"
    if isErrVal(v):
        cls += " is-err"
    if s.notes[id]:
        cls += " has-note"
    if colHidden(c):
        cls += " hc"
    if isFormula:
        cls += " is-formula"
    inner = ""
    if st.check:
        const on = ((v == True) or (((typeof(v)) == "number") and (v != 0))) or (((typeof(v)) == "string") and (v.toUpperCase() == "TRUE"))
        inner = ("<span class=\"xcb" + String(" on" if on else "") + "\" data-cb=\"1\"><svg viewBox=\"0 0 16 16\"><path d=\"M3.5 8.5l3 3 6-7\"/></svg></span>")
        h = st.align or "center"
    elif (s.sparks and s.sparks[id]) and ((typeof(sparkSvg)) == "function"):
        inner = sparkSvg(s.sparks[id], r, c)
    elif text != "":
        const asText = (((typeof(v)) == "string") and (not prefs.showFormulas)) and (st.fmt != "text")
        inner = applyKeydownFormatting(text) if asText else escapeHtml(text)
        if cf and cf.icon:
            inner = f"<b class=\"cf-ico\" style=\"color:{cf.icon.color}\">{cf.icon.ch}</b>" + inner
    elif cf and cf.icon:
        inner = f"<b class=\"cf-ico\" style=\"color:{cf.icon.color}\">{cf.icon.ch}</b>"
    # Long text spills into empty neighbors on the right, just like Excel!
    spill = False
    if ((inner and (not st.wrap)) and (h == "left")) and ((typeof(v)) == "string"):
        const next = s.data[idOf(r, c + 1)]
        spill = ((c + 1) < s.cols) and ((next == undefined) or (next == ""))
    indent = f"padding-left:{((st.indent * 10) * zf()) + 4}px;" if st.indent else ""
    # a chip (Keydown style) is taller than the text, so it sits in the middle of its cell unless the cell says top or bottom itself
    hasChip = regex("<(span|mark)\\b[^>]*\\bclass=", "").test(inner or "")
    vaUse = st.valign or ("middle" if hasChip else va)
    html = ("<div class=\"cv a-" + String(h) + " v-" + String(vaUse) + String(" spill" if spill else "") + "\" style=\"" + String(indent) + "\"><span class=\"ct\">" + String(inner) + "</span></div>") if inner else ""
    if ((s.filter and (r == s.filter.r0)) and (c >= s.filter.c0)) and (c <= s.filter.c1):
        const on = (s.filter.cols and s.filter.cols[c]) and s.filter.cols[c].length
        html += ("<button class=\"flt-btn" + String(" on" if on else "") + "\" data-flt=\"" + String(c) + "\" tabindex=\"-1\" title=\"Filter\"><svg viewBox=\"0 0 16 16\">" + String("<path d=\"M2.5 3h11l-4.2 5v4.5l-2.6 1V8z\"/>" if on else "<path d=\"M4 6l4 4 4-4\"/>") + "</svg></button>")
        cls += " flt-head"
    return {"html": html, "cls": cls.trim(), "style": style}
def hexLum(hex):
    m = regex("^#([0-9a-f]{6})$", "i").exec(hex)
    if not m:
        return 1
    n = parseInt(m[1], 16)
    return (((0.299 * ((n >> 16) & 255)) + (0.587 * ((n >> 8) & 255))) + (0.114 * (n & 255))) / 255
def liftHex(hex):
    n = parseInt(hex.slice(1), 16)
    mix = lambda v: Math.round(v + ((255 - v) * 0.55)).toString(16).padStart(2, "0")
    return (("#" + mix((n >> 16) & 255)) + mix((n >> 8) & 255)) + mix(n & 255)
def isLightFill(fill):
    if regex("gradient", "").test(fill):
        return True
    if not regex("^#[0-9a-f]{6}$", "i").test(fill):
        return True
    return hexLum(fill) > 0.6
def renderCell(r, c):
    row = cellEls[r]
    if not row:
        return False
    td = row[c]
    if not td:
        return False
    v = cellView(r, c)
    sig = (((v.html + "\u0001") + v.cls) + "\u0001") + v.style
    if td._sig == sig:
        return False
    had = td._sig != undefined
    td._sig = sig
    td.className = v.cls
    td.style.cssText = v.style
    td.innerHTML = v.html
    if v.html.indexOf("<span class=\"ct\"><") > (-1):
        queueFit()
    return had
# Chips (Keydown styles) in cells are drawn at the sheet's zoom (their borders and padding scale too, see style.css) and shrink a little when
# the row is shorter than the chip, so a chip never runs into the lines above and below it.
fitQueued = False
def queueFit():
    if fitQueued:
        return
    fitQueued = True
    @arrow
    def _cbw2hi_6():
        fitQueued = False
        fitChips()
    requestAnimationFrame(_cbw2hi_6)
def fitChips():
    CH = ".ct > :is(span, mark)[class]"
    tds = [*new Set([*document.querySelectorAll("#grid td " + CH)].map(lambda e: e.closest("td")))]
    if not tds.length:
        return
    @arrow
    def _cbw2hi_7(td):
        cv = td.querySelector(".cv")
        if cv:
            cv.style.setProperty("--fit", "1")
    tds.forEach(_cbw2hi_7)
    @arrow
    def _cbw2hi_8(td):
        cv = td.querySelector(".cv")
        if not cv:
            return 1
        h = 0
        @arrow
        def _cbw2hi_9(e):
            h = Math.max(h, e.getBoundingClientRect().height)
        td.querySelectorAll(CH).forEach(_cbw2hi_9)
        room = cv.getBoundingClientRect().height - (3 * zf())
        return Math.max(0.55, room / h) if ((h > room) and (h > 0)) else 1
    fits = tds.map(_cbw2hi_8)
    @arrow
    def _cbw2hi_10(td, i):
        cv = td.querySelector(".cv")
        if cv:
            cv.style.setProperty("--fit", String(Math.round(fits[i] * 100) / 100))
    tds.forEach(_cbw2hi_10)
# Re-renders every cell; formula cells whose value changed get a flash!
def renderAll(flash, skipId):
    s = sh()
    if limitedOn() and (not limBusy):
        const e = limExtent(s)
        if ((not limCur) or (e.r != limCur.r)) or (e.c != limCur.c):
            limBusy = True
            try:
                initGrid()
            finally:
                limBusy = False
            return
    changed = []
    cfor let r = 1; r <= s.rows; r += 1:
        cfor let c = 0; c < s.cols; c += 1:
            const was = (cellEls[r] and cellEls[r][c]) and cellEls[r][c]._sig
            if (renderCell(r, c) and flash) and (was != undefined):
                const raw = s.data[idOf(r, c)]
                if (((typeof(raw)) == "string") and (raw[0] == "=")) and (idOf(r, c) != skipId):
                    changed.push([r, c])
    if flash:
        js(r"""changed.slice(0, 200).forEach(([r, c]) => animCell(r, c, 'flash'));""")
    if (typeof(renderCharts)) == "function":
        renderCharts(False)
def animCell(r, c, name, delay):
    if not prefs.anim:
        return
    td = cellEls[r] and cellEls[r][c]
    if not td:
        return
    td.classList.remove("fx-flash", "fx-in", "fx-pop")
    js(r"""void td.offsetWidth;""")
    if delay:
        td.style.animationDelay = delay + "ms"
    td.classList.add("fx-" + name)
    clearTimeout(td._fxT)
    @arrow
    def _cbw2hi_11():
        td.classList.remove("fx-" + name)
        td.style.animationDelay = ""
    td._fxT = setTimeout(_cbw2hi_11, 900 + (delay or 0))
# ==========================================
# RECALC
# ==========================================
def recalc():
    sheets = book.sheets.map(lambda s: {"name": s.name, "data": s.data, "rows": s.rows, "cols": s.cols})
    try:
        calc = FormulaEngine.evaluateWorkbook(sheets)
    except Exception as e:
        calc = {"values": book.sheets.map(lambda: {}), "hints": book.sheets.map(lambda: {})}
    if (typeof(cfPrepare)) == "function":
        cfPrepare()
def evaluateFormulas():
    recalc()
    renderAll(True)
def computeFormula(formula):
    # Live engine (see formula_engine.js + scripts/engines/imbuer.mjs)!
    return FormulaEngine.computeFormula(formula, sh().data)
# ==========================================
# UNDO / REDO
# ==========================================
undoStack = []
redoStack = []
def snapshot():
    return {"book": JSON.stringify(book), "sel": JSON.stringify({"sel": sel, "extras": extras})}
def pushUndo():
    undoStack.push(snapshot())
    if undoStack.length > 120:
        undoStack.shift()
    redoStack.length = 0
    updateUndoButtons()
def updateUndoButtons():
    js(r"""document.querySelectorAll('[data-cmd="undo"]').forEach(b => b.disabled = !undoStack.length);""")
    js(r"""document.querySelectorAll('[data-cmd="redo"]').forEach(b => b.disabled = !redoStack.length);""")
def restoreSnap(snap):
    before = sh()
    beforeData = before.data
    beforeId = before.id
    book = JSON.parse(snap.book)
    book.sheets.forEach(fixSheet)
    S = JSON.parse(snap.sel)
    sel = S.sel
    extras = S.extras or []
    recalc()
    initGrid()
    renderSheetTabs()
    # Flash what the undo touched!
    if sh().id == beforeId:
        const now = sh().data
        const keys = new Set([*Object.keys(beforeData), *Object.keys(now)])
        let n = 0
        for k in keys:
            js(r"""if (beforeData[k] !== now[k] && n++ < 300) {
                const p = rcOf(k);
                if (p.r <= sh().rows && p.c < sh().cols) animCell(p.r, p.c, 'pop');
            }""")
    drawSel({"scroll": True})
    persistSheets()
def undo():
    if mode != "ready":
        cancelEdit()
        return
    if not undoStack.length:
        return
    redoStack.push(snapshot())
    restoreSnap(undoStack.pop())
    updateUndoButtons()
    toast("Undone!")
def redo():
    if not redoStack.length:
        return
    undoStack.push(snapshot())
    restoreSnap(redoStack.pop())
    updateUndoButtons()
    toast("Redone!")
# Every edit goes through here: snapshot → change → recalc → render → save!
def change(fn, opts):
    opts = opts or {}
    pushUndo()
    fn()
    if opts.rebuild:
        recalc()
        initGrid()
    else:
        recalc()
        renderAll(True, opts.skipFlash)
    drawSel({"animate": opts.animate != False})
    persistSheets()
# ==========================================
# SELECTION
# ==========================================
sel = {"anchor": {"r": 1, "c": 0}, "focus": {"r": 1, "c": 0}, "act": {"r": 1, "c": 0}}
extras = []
mode = "ready"
drag = None
def rng():
    a = sel.anchor
    f = sel.focus
    return {"r0": Math.min(a.r, f.r), "r1": Math.max(a.r, f.r), "c0": Math.min(a.c, f.c), "c1": Math.max(a.c, f.c)}
def allRanges():
    return [rng(), *extras]
def rangeSize(R):
    return ((R.r1 - R.r0) + 1) * ((R.c1 - R.c0) + 1)
def inRange(R, r, c):
    return (((r >= R.r0) and (r <= R.r1)) and (c >= R.c0)) and (c <= R.c1)
def rangeText(R):
    a = idOf(R.r0, R.c0)
    b = idOf(R.r1, R.c1)
    return a if (a == b) else ((a + ":") + b)
def clampCell(p):
    s = sh()
    return {"r": Math.max(1, Math.min(s.rows, p.r)), "c": Math.max(0, Math.min(s.cols - 1, p.c))}
def selectCell(r, c, opts):
    p = clampCell({"r": r, "c": c})
    limReveal(p.r, p.c)
    sel = {"anchor": {**p}, "focus": {**p}, "act": {**p}}
    extras = []
    drawSel(Object.assign({"scroll": True}, opts or {}))
def selectRange(R, opts):
    s = sh()
    r0 = Math.max(1, R.r0)
    r1 = Math.min(s.rows, R.r1)
    c0 = Math.max(0, R.c0)
    c1 = Math.min(s.cols - 1, R.c1)
    limReveal(r0, c0)
    sel = {"anchor": {"r": r0, "c": c0}, "focus": {"r": r1, "c": c1}, "act": {"r": r0, "c": c0}}
    extras = []
    drawSel(Object.assign({"scroll": True}, opts or {}))
# Legacy helper (old drag-select API) — still selects a rectangle!
def selectCellRange(startId, endId):
    a = rcOf(startId)
    b = rcOf(endId)
    sel = {"anchor": a, "focus": b, "act": {**a}}
    drawSel({})
lastActRect = None
lastHdr = {"cols": new Set(), "rows": new Set()}
def placeBox(el, R, pad):
    pad = pad or 0
    el.style.left = (R.x - pad) + "px"
    el.style.top = (R.y - pad) + "px"
    el.style.width = Math.max(0, R.w + (pad * 2)) + "px"
    el.style.height = Math.max(0, R.h + (pad * 2)) + "px"
def restartAnim(el, cls):
    if not prefs.anim:
        return
    el.classList.remove(cls)
    js(r"""void el.offsetWidth;""")
    el.classList.add(cls)
# Draws the selection overlays (they glide between cells thanks to CSS transitions)!
def drawSel(opts):
    opts = opts or {}
    ov = document.getElementById("ov")
    if not ov:
        return
    animate = (opts.animate != False) and prefs.anim
    ov.classList.toggle("snap", not animate)
    ov.classList.toggle("dragging", not (not (drag and ((drag.kind == "select") or (drag.kind == "hsel")))))
    act = document.getElementById("sel-active")
    const range = document.getElementById("sel-range")
    R = rng()
    a = sel.act
    ar = cellRect(a.r, a.c)
    # Comet trail + landing ring when the active box jumps somewhere new!
    moved = ((((not lastActRect) or (lastActRect.x != ar.x)) or (lastActRect.y != ar.y)) or (lastActRect.w != ar.w)) or (lastActRect.h != ar.h)
    if ((moved and animate) and lastActRect) and (not (drag and (drag.kind == "select"))):
        const dist = Math.hypot(lastActRect.x - ar.x, lastActRect.y - ar.y)
        if dist > 2:
            const trail = document.createElement("div")
            trail.className = "sel-trail"
            placeBox(trail, lastActRect)
            ov.appendChild(trail)
            removeAfterAnim(trail)
            ov.style.setProperty("--glide", Math.min(0.36, 0.16 + (dist / 3000)) + "s")
            if dist > (Math.max(ar.w, ar.h) * 1.6):
                comet(lastActRect, ar, dist)
        restartAnim(act, "land")
    lastActRect = ar
    placeBox(act, ar)
    act.hidden = False
    multi = (rangeSize(R) > 1) or (extras.length > 0)
    act.classList.toggle("in-range", rangeSize(R) > 1)
    if multi:
        const wasHidden = range.hidden
        range.hidden = False
        if wasHidden and animate:
            ov.classList.add("snap")
            placeBox(range, ar)
            js(r"""void range.offsetWidth;""")
            ov.classList.remove("snap")
        placeBox(range, rangeRect(R))
        if (opts.shine and animate) and (rangeSize(R) > 1):
            restartAnim(range, "shine")
    else:
        range.hidden = True
        range.classList.remove("shine")
    # Ctrl/Cmd-click ranges bloom in on their own!
    ex = document.getElementById("sel-extras")
    while ex.children.length > extras.length:
        ex.lastChild.remove()
    @arrow
    def _cbw2hi_12(E, i):
        el = ex.children[i]
        if not el:
            el = document.createElement("div")
            el.className = "sel-extra"
            ex.appendChild(el)
            if animate:
                restartAnim(el, "bloom")
        placeBox(el, rangeRect(E))
    extras.forEach(_cbw2hi_12)
    # Fill handle & move edges follow the main range!
    rr = rangeRect(R)
    fh = document.getElementById("fill-handle")
    fh.hidden = (mode != "ready") or (extras.length > 0)
    fh.style.left = ((rr.x + rr.w) - 4) + "px"
    fh.style.top = ((rr.y + rr.h) - 4) + "px"
    edges = document.getElementById("sel-edges")
    edges.hidden = (mode != "ready") or (extras.length > 0)
    placeBox(edges, rr)
    ants = document.getElementById("copy-ants")
    if ants and ants._R:
        const here = (ants._sheet == sh().id) and (((typeof(clip)) != "undefined") and (clip or (((typeof(painterApply)) == "function") and painterApply.pending)))
        ants.hidden = not here
        if here:
            placeBox(ants, rangeRect(ants._R), 1)
    updateHeaders()
    if opts.scroll:
        scrollIntoView(a.r, a.c)
    updateNameBox()
    if mode == "ready":
        updateFormulaBar()
    if (typeof(updateStatus)) == "function":
        updateStatus()
    if (typeof(syncRibbonState)) == "function":
        syncRibbonState()
    if (typeof(positionEditorSink)) == "function":
        positionEditorSink()
# A glowing streak shoots from the old cell to the new one on long jumps!
def comet(from_, to, dist):
    ov = document.getElementById("ov")
    fx = from_.x + (from_.w / 2)
    fy = from_.y + (from_.h / 2)
    tx = to.x + (to.w / 2)
    ty = to.y + (to.h / 2)
    el = document.createElement("div")
    el.className = "comet"
    el.style.left = fx + "px"
    el.style.top = fy + "px"
    el.style.width = dist + "px"
    el.style.transform = f"rotate({Math.atan2(ty - fy, tx - fx)}rad)"
    ov.appendChild(el)
    removeAfterAnim(el)
# Effects clean themselves up when their animation ends (timer as a backstop)!
def removeAfterAnim(el, backstop):
    @arrow
    def _cbw2hi_13(e):
        if e.target == el:
            el.remove()
    el.addEventListener("animationend", _cbw2hi_13)
    setTimeout(lambda: el.remove(), backstop or 3000)
# Cells shimmer as a drag-selection sweeps over them!
lastDragRange = None
def shimmerNewCells(R):
    if not prefs.anim:
        lastDragRange = R
        return
    P = lastDragRange
    n = 0
    cfor let r = R.r0; (r <= R.r1) and (n < 160); r += 1:
        cfor let c = R.c0; (c <= R.c1) and (n < 160); c += 1:
            if (((P and (r >= P.r0)) and (r <= P.r1)) and (c >= P.c0)) and (c <= P.c1):
                continue
            const td = cellEls[r] and cellEls[r][c]
            if not td:
                continue
            td.classList.remove("fx-tick")
            js(r"""void td.offsetWidth;""")
            td.classList.add("fx-tick")
            clearTimeout(td._tickT)
            td._tickT = setTimeout(lambda: td.classList.remove("fx-tick"), 420)
            n += 1
    lastDragRange = R
def updateHeaders():
    s = sh()
    cols = new Set()
    rows = new Set()
    fullC = new Set()
    fullR = new Set()
    for R in allRanges():
        cfor let c = R.c0; c <= R.c1; c += 1:
            cols.add(c)
            if (R.r0 == 1) and (R.r1 == lastRow()):
                fullC.add(c)
        cfor let r = R.r0; r <= R.r1; r += 1:
            rows.add(r)
            if (R.c0 == 0) and (R.c1 == lastCol()):
                fullR.add(r)
    for c in lastHdr.cols:
        if (not cols.has(c)) and colHdrEls[c]:
            colHdrEls[c].classList.remove("on", "full")
    for r in lastHdr.rows:
        if (not rows.has(r)) and rowHdrEls[r]:
            rowHdrEls[r].classList.remove("on", "full")
    for c in cols:
        if colHdrEls[c]:
            colHdrEls[c].classList.add("on")
            colHdrEls[c].classList.toggle("full", fullC.has(c))
    for r in rows:
        if rowHdrEls[r]:
            rowHdrEls[r].classList.add("on")
            rowHdrEls[r].classList.toggle("full", fullR.has(r))
    lastHdr = {"cols": cols, "rows": rows}
def scrollIntoView(r, c):
    sc = scroller()
    if not sc:
        return
    s = sh()
    rect = {"x": layout.colX[c], "y": layout.rowY[r], "w": layout.colX[c + 1] - layout.colX[c], "h": layout.rowY[r + 1] - layout.rowY[r]}
    left = layout.colX[s.freeze.c or 0]
    top = ((layout.rowY[1] + layout.rowY[s.freeze.r + 1]) - layout.rowY[s.freeze.r]) if (s.freeze.table and s.freeze.r) else layout.rowY[(s.freeze.r or 0) + 1]
    if not (s.freeze.c and (c < s.freeze.c)):
        if (rect.x - left) < sc.scrollLeft:
            sc.scrollLeft = rect.x - left
        elif (rect.x + rect.w) > (sc.scrollLeft + sc.clientWidth):
            sc.scrollLeft = (rect.x + rect.w) - sc.clientWidth
    if (not isStuckRow(r)) and (not ((s.freeze.r and (not s.freeze.table)) and (r <= s.freeze.r))):
        if (rect.y - top) < sc.scrollTop:
            sc.scrollTop = rect.y - top
        elif (rect.y + rect.h) > (sc.scrollTop + sc.clientHeight):
            sc.scrollTop = (rect.y + rect.h) - sc.clientHeight
def updateNameBox():
    nb = document.getElementById("name-box")
    if (not nb) or (document.activeElement == nb):
        return
    R = rng()
    if (drag and (drag.kind == "select")) and (rangeSize(R) > 1):
        nb.value = ((((R.r1 - R.r0) + 1) + "R × ") + ((R.c1 - R.c0) + 1)) + "C"
    else:
        nb.value = idOf(sel.act.r, sel.act.c)
def updateFormulaBar():
    fi = document.getElementById("formula-input")
    if not fi:
        return
    raw = sh().data[idOf(sel.act.r, sel.act.c)]
    fi.value = "" if (raw == undefined) else String(raw)
    paintHighlight(fi, document.getElementById("fbar-hl"))
# Moving: arrows, Tab, Enter (inside a range it cycles like Excel)!
def moveAct(dr, dc, extend):
    if extend:
        let f = {"r": sel.focus.r + dr, "c": sel.focus.c + dc}
        f = clampCell(f)
        limReveal(f.r, f.c)
        f = skipHidden(f, dr, dc)
        sel.focus = f
        drawSel({})
        scrollIntoView(f.r, f.c)
        return
    p = skipHidden(clampCell({"r": sel.act.r + dr, "c": sel.act.c + dc}), dr, dc)
    selectCell(p.r, p.c)
def skipHidden(p, dr, dc):
    s = sh()
    guard = 0
    js(r"""while (dr && (s.hiddenRows[p.r] || filterHidden[p.r]) && guard++ < s.rows) {   // (rows the limited grid has not shown yet are not hidden rows: moving onto one shows it)
        const n = p.r + Math.sign(dr);
        if (n < 1 || n > s.rows) break;
        p.r = n;
    }""")
    js(r"""while (dc && s.hiddenCols[p.c] && guard++ < s.cols * 2) {
        const n = p.c + Math.sign(dc);
        if (n < 0 || n >= s.cols) break;
        p.c = n;
    }""")
    return p
def cycleInRange(dr, dc):
    R = rng()
    if (rangeSize(R) <= 1) or extras.length:
        moveAct(dr, dc, False)
        return
    js(r"""let { r, c } = sel.act;""")
    declare r, c
    if dc:
        c += dc
        if c > R.c1:
            c = R.c0
            r += 1
            if r > R.r1:
                r = R.r0
        if c < R.c0:
            c = R.c1
            r -= 1
            if r < R.r0:
                r = R.r1
    else:
        r += dr
        if r > R.r1:
            r = R.r0
            c += 1
            if c > R.c1:
                c = R.c0
        if r < R.r0:
            r = R.r1
            c -= 1
            if c < R.c0:
                c = R.c1
    sel.act = {"r": r, "c": c}
    drawSel({"scroll": True})
def hasData(r, c):
    v = sh().data[idOf(r, c)]
    return (v != undefined) and (v != "")
# Ctrl/Cmd + arrow: jump to the edge of the data block, like Excel!
def jumpEdge(dr, dc, extend):
    s = sh()
    from_ = sel.focus if extend else sel.act
    js(r"""let { r, c } = from_;""")
    declare r, c
    inb = lambda rr, cc: (((rr >= 1) and (rr <= s.rows)) and (cc >= 0)) and (cc < s.cols)
    nr = r + dr
    nc = c + dc
    if not inb(nr, nc):
        return
    if hasData(r, c) and hasData(nr, nc):
        while inb(r + dr, c + dc) and hasData(r + dr, c + dc):
            r += dr
            c += dc
    else:
        r = nr
        c = nc
        while (inb(r, c) and (not hasData(r, c))) and inb(r + dr, c + dc):
            r += dr
            c += dc
    if extend:
        sel.focus = {"r": r, "c": c}
        drawSel({})
        scrollIntoView(r, c)
    else:
        selectCell(r, c)
def usedBounds(s):
    s = s or sh()
    r1 = 0
    c1 = -1
    for k in Object.keys(s.data):
        if s.data[k] == "":
            continue
        const p = rcOf(k)
        if p.r > r1:
            r1 = p.r
        if p.c > c1:
            c1 = p.c
    return {"r1": r1, "c1": c1}
# The contiguous block of data around a cell (Ctrl+A, sort, charts, filters)!
def currentRegion(r, c):
    s = sh()
    R = {"r0": r, "r1": r, "c0": c, "c1": c}
    grew = True
    guard = 0
    js(r"""while (grew && guard++ < 500) {
        grew = false;
        const rowHas = (rr) => { for (let cc = Math.max(0, R.c0 - 1); cc <= Math.min(s.cols - 1, R.c1 + 1); cc++) if (hasData(rr, cc)) return true; return false; };
        const colHas = (cc) => { for (let rr = Math.max(1, R.r0 - 1); rr <= Math.min(s.rows, R.r1 + 1); rr++) if (hasData(rr, cc)) return true; return false; };
        if (R.r0 > 1 && rowHas(R.r0 - 1)) { R.r0--; grew = true; }
        if (R.r1 < s.rows && rowHas(R.r1 + 1)) { R.r1++; grew = true; }
        if (R.c0 > 0 && colHas(R.c0 - 1)) { R.c0--; grew = true; }
        if (R.c1 < s.cols - 1 && colHas(R.c1 + 1)) { R.c1++; grew = true; }
    }""")
    return R
# ==========================================
# CELL WRITES
# ==========================================
def setRaw(s, r, c, val):
    id = idOf(r, c)
    if ((val == "") or (val is null)) or (val == undefined):
        del s.data[id]
    else:
        s.data[id] = String(val)
# Typing "12%", "$5", "10/18/2026" picks a number format automatically!
def autoFormat(s, r, c, val):
    id = idOf(r, c)
    if (((typeof(val)) != "string") or (val == "")) or (val[0] == "="):
        return
    st = s.styles[id]
    if st and st.fmt:
        return
    lit = FormulaEngine.parseLiteral(val)
    if (not lit.fmt) or (lit.fmt == "text"):
        return
    nst = Object.assign({}, st or {})
    nst.fmt = lit.fmt
    if lit.fmt == "percent":
        nst.dec = (val.split(".")[1] or "").replace(regex("\\D", "g"), "").length if regex("\\.\\d", "").test(val) else 0
    if (lit.fmt == "currency") or (lit.fmt == "comma"):
        nst.dec = 2 if regex("\\.\\d", "").test(val) else 0
    s.styles[id] = nst
def setStyleProp(R, key, value):
    s = sh()
    cfor let r = R.r0; r <= R.r1; r += 1:
        cfor let c = R.c0; c <= R.c1; c += 1:
            const id = idOf(r, c)
            const st = Object.assign({}, s.styles[id] or {})
            if ((value is null) or (value == undefined)) or (value == False):
                del st[key]
            else:
                st[key] = value
            if Object.keys(st).length:
                s.styles[id] = st
            else:
                del s.styles[id]
def forEachSelected(fn):
    for R in allRanges():
        cfor let r = R.r0; r <= R.r1; r += 1:
            cfor let c = R.c0; c <= R.c1; c += 1:
                fn(r, c, R)
def clearContents(R, what):
    what = what or "contents"
    s = sh()
    ranges = [R] if R else allRanges()
    any = False
    for Q in ranges:
        cfor let r = Q.r0; r <= Q.r1; r += 1:
            cfor let c = Q.c0; c <= Q.c1; c += 1:
                const id = idOf(r, c)
                if ((what == "contents") or (what == "all")) and (s.data[id] != undefined):
                    del s.data[id]
                    any = True
                if ((what == "formats") or (what == "all")) and s.styles[id]:
                    del s.styles[id]
                    any = True
                if ((what == "notes") or (what == "all")) and s.notes[id]:
                    del s.notes[id]
                    any = True
                if (what == "all") and s.sparks[id]:
                    del s.sparks[id]
                    any = True
    return any
def poof(R):
    if not prefs.anim:
        return
    ov = document.getElementById("ov")
    el = document.createElement("div")
    el.className = "fx-poof"
    placeBox(el, rangeRect(R))
    ov.appendChild(el)
    setTimeout(lambda: el.remove(), 520)
def deleteSelection():
    ranges = allRanges()
    s = sh()
    @arrow
    def _cbw2hi_14(R):
        cfor let r = R.r0; r <= R.r1; r += 1:
            cfor let c = R.c0; c <= R.c1; c += 1:
                if s.data[idOf(r, c)] != undefined:
                    return True
        return False
    any = ranges.some(_cbw2hi_14)
    if not any:
        return
    ranges.forEach(poof)
    change(lambda: clearContents(None, "contents"))
# ==========================================
# EDITING (in-cell editor + formula bar, with point mode)
# ==========================================
edit = None
pointRef = None
tabStartCol = None
def editorEl():
    return document.getElementById("cell-editor")
def isEditing():
    return ((mode == "enter") or (mode == "edit")) or (mode == "point")
def setMode(m):
    mode = m
    lbl = {"ready": "Ready", "enter": "Enter", "edit": "Edit", "point": "Point"}[m]
    el = document.getElementById("status-mode")
    if el:
        el.textContent = lbl
    document.body.classList.toggle("is-editing", m != "ready")
# The editor textarea doubles as the keyboard sink while not editing (so IME works)!
def positionEditorSink():
    if isEditing():
        return
    wrap = document.getElementById("editor-wrap")
    if not wrap:
        return
    r = cellRect(sel.act.r, sel.act.c)
    wrap.style.left = r.x + "px"
    wrap.style.top = r.y + "px"
def cellFontCss(st):
    z = zf()
    return {"font": st.font or "", "size": ((st.size or 13) * z).toFixed(2) + "px", "weight": "700" if st.b else "400", "style": "italic" if st.i else "normal"}
def startEdit(opts):
    opts = opts or {}
    if isEditing():
        return
    s = sh()
    js(r"""const { r, c } = sel.act;""")
    declare r, c
    id = idOf(r, c)
    raw = s.data[id]
    st = s.styles[id] or {}
    if st.check and (opts.initial == undefined):
        toggleCheckbox(r, c)
        return
    edit = {"r": r, "c": c, "si": book.active, "orig": "" if (raw == undefined) else String(raw), "via": opts.via or "cell"}
    pointRef = None
    ed = editorEl()
    wrap = document.getElementById("editor-wrap")
    f = cellFontCss(st)
    wrap.style.fontFamily = f.font
    wrap.style.fontSize = f.size
    wrap.style.fontWeight = f.weight
    wrap.style.fontStyle = f.style
    wrap.style.color = st.color or ""
    wrap.style.background = st.fill if (st.fill and (not regex("gradient", "").test(st.fill))) else ""
    wrap.classList.toggle("wrap", not (not st.wrap))
    wrap.classList.toggle("a-right", st.align == "right")
    wrap.classList.toggle("a-center", st.align == "center")
    if opts.initial != undefined:
        ed.value = opts.initial
    else:
        ed.value = edit.orig
    setMode("enter" if (opts.initial != undefined) else "edit")
    wrap.classList.add("on")
    placeEditor()
    if opts.via == "bar":
        document.getElementById("formula-input").focus()
    else:
        ed.focus()
        const end = ed.value.length
        ed.setSelectionRange(end, end)
    syncBarFromEditor()
    drawSel({"animate": False})
    if prefs.anim:
        restartAnim(wrap, "pop-in")
    edInput()
def placeEditor():
    if not edit:
        return
    wrap = document.getElementById("editor-wrap")
    ed = editorEl()
    visible = edit.si == book.active
    wrap.classList.toggle("away", not visible)
    if not visible:
        return
    rect = cellRect(edit.r, edit.c)
    wrap.style.left = rect.x + "px"
    wrap.style.top = rect.y + "px"
    wrap.style.minWidth = rect.w + "px"
    wrap.style.minHeight = rect.h + "px"
    # Grow with the text, like Excel's in-cell editor!
    meas = document.getElementById("edit-measure")
    meas.style.font = getComputedStyle(ed).font
    lines = ed.value.split("\n")
    w = 0
    for line in lines:
        meas.textContent = line or " "
        w = Math.max(w, meas.offsetWidth)
    sc = scroller()
    maxW = Math.max(rect.w, ((sc.scrollLeft + sc.clientWidth) - rect.x) - 8)
    wrapOn = wrap.classList.contains("wrap")
    width = rect.w if wrapOn else Math.min(maxW, Math.max(rect.w, w + 14))
    wrap.style.width = width + "px"
    ed.style.height = "auto"
    ed.style.height = Math.max(rect.h, ed.scrollHeight) + "px"
def syncBarFromEditor():
    fi = document.getElementById("formula-input")
    fi.value = editorEl().value
    paintHighlight(fi, document.getElementById("fbar-hl"))
def syncEditorFromBar():
    editorEl().value = document.getElementById("formula-input").value
    placeEditor()
# Colors each reference in a formula (and its box on the grid)!
def formulaRefs(text):
    if (not text) or (text[0] != "="):
        return []
    refs = FormulaEngine.refsIn(text)
    colorOf = {}
    n = 0
    @arrow
    def _cbw2hi_15(x):
        key = x.text.toUpperCase().replace(regex("\\$", "g"), "")
        if not (key in colorOf):
            js(r"""colorOf[key] = REF_COLORS[n++ % REF_COLORS.length];""")
        return Object.assign({}, x, {"color": colorOf[key]})
    return refs.map(_cbw2hi_15)
def paintHighlight(input, hl):
    if not hl:
        return
    text = input.value
    isF = ((text[0] == "=") and (not isKdText(text))) and (isEditing() or (input.id == "formula-input"))
    input.classList.toggle("hl-on", isF)
    hl.hidden = not isF
    if not isF:
        return
    refs = formulaRefs(text)
    html = ""
    last = 0
    toks = FormulaEngine.tokensOf(text)
    fnStarts = new Set()
    @arrow
    def _cbw2hi_16(t, i):
        if ((t.t == "ident") and toks[i + 1]) and (toks[i + 1].t == "lp"):
            fnStarts.add(t.s)
    toks.forEach(_cbw2hi_16)
    marks = []
    refs.forEach(lambda x: marks.push({"s": x.s, "e": x.e, "style": f"color:{x.color}"}))
    @arrow
    def _cbw2hi_17(t):
        if t.t == "str":
            marks.push({"s": t.s, "e": t.e, "cls": "tk-str"})
        elif t.t == "num":
            marks.push({"s": t.s, "e": t.e, "cls": "tk-num"})
        elif (t.t == "ident") and fnStarts.has(t.s):
            marks.push({"s": t.s, "e": t.e, "cls": "tk-fn"})
        elif t.t == "err":
            marks.push({"s": t.s, "e": t.e, "cls": "tk-err"})
    toks.forEach(_cbw2hi_17)
    marks.sort(lambda a, b: a.s - b.s)
    for m in marks:
        if m.s < last:
            continue
        html += escapeHtml(text.slice(last, m.s))
        html += ("<span" + String(f" class=\"{m.cls}\"" if m.cls else "") + String(f" style=\"{m.style}\"" if m.style else "") + ">" + String(escapeHtml(text.slice(m.s, m.e))) + "</span>")
        last = m.e
    html += escapeHtml(text.slice(last)) + "\n"
    hl.innerHTML = html
    hl.scrollTop = input.scrollTop
    hl.scrollLeft = input.scrollLeft
def drawRefBoxes():
    layer = document.getElementById("ref-boxes")
    if not layer:
        return
    layer.innerHTML = ""
    if (not isEditing()) or (not edit):
        return
    text = editorEl().value
    curName = sh().name.toLowerCase()
    editName = book.sheets[edit.si].name.toLowerCase()
    s = sh()
    seen = new Set()
    @arrow
    def _cbw2hi_18(x):
        target = x.ref.sheet.toLowerCase() if x.ref.sheet else editName
        if target != curName:
            return
        key = x.text.toUpperCase()
        if seen.has(key):
            return
        seen.add(key)
        R = {"r0": Math.max(1, x.ref.r0), "r1": Math.min(s.rows, x.ref.r1), "c0": Math.max(0, x.ref.c0), "c1": Math.min(s.cols - 1, x.ref.c1)}
        if (R.r0 > R.r1) or (R.c0 > R.c1):
            return
        el = document.createElement("div")
        el.className = "ref-box"
        el.style.setProperty("--rc", x.color)
        placeBox(el, rangeRect(R))
        layer.appendChild(el)
    formulaRefs(text).forEach(_cbw2hi_18)
def edInput(fromBar):
    if not isEditing():
        return
    if fromBar:
        syncEditorFromBar()
    else:
        syncBarFromEditor()
    placeEditor()
    paintHighlight(editorEl(), document.getElementById("editor-hl"))
    drawRefBoxes()
    if (typeof(updateAutocomplete)) == "function":
        updateAutocomplete(document.getElementById("formula-input") if fromBar else editorEl())
def activeInput():
    return document.getElementById("formula-input") if (edit and (edit.via == "bar")) else editorEl()
# Point mode: clicking cells while typing a formula drops in references!
def canPoint():
    if (not isEditing()) or (not edit):
        return False
    inp = activeInput()
    text = inp.value
    if (text[0] != "=") or isKdText(text):
        return False
    caret = inp.selectionStart
    if inp.selectionEnd != caret:
        return False
    if pointRef and (caret == pointRef.e):
        return True
    before = text.slice(0, caret).replace(regex("\\s+$", ""), "")
    if before == "=":
        return True
    after = text.slice(caret)
    if regex("^[A-Za-z0-9_.$]", "").test(after):
        return False
    return regex("[(,;+\\-*/^&=<>:]$", "").test(before)
def insertPointRef(R, sheetIdx):
    inp = activeInput()
    s = book.sheets[sheetIdx]
    txt = rangeText(R)
    if sheetIdx != edit.si:
        const nm = s.name
        txt = ((nm if (regex("^[A-Za-z_][\\w.]*$", "").test(nm) and (not regex("^[A-Za-z]{1,3}\\d+$", "").test(nm))) else (("'" + nm.replace(regex("'", "g"), "''")) + "'")) + "!") + txt
    caret = inp.selectionStart
    start = caret
    if pointRef and (caret == pointRef.e):
        start = pointRef.s
    inp.value = (inp.value.slice(0, start) + txt) + inp.value.slice(caret)
    end = start + txt.length
    inp.setSelectionRange(end, end)
    pointRef = {"s": start, "e": end, "R": R, "si": sheetIdx}
    setMode("point")
    edInput(inp.id == "formula-input")
    pointRef = {"s": start, "e": end, "R": R, "si": sheetIdx}
# "=Y=hi=Y=" is Keydown gel-orb text, not a formula!
def isKdText(t):
    return regex("^=[A-Z]{1,2}=", "").test(t)
def closeParens(v):
    if (v[0] != "=") or isKdText(v):
        return v
    depth = 0
    inStr = False
    for ch in v:
        if ch == "\"":
            inStr = not inStr
        elif (not inStr) and (ch == "("):
            depth += 1
        elif (not inStr) and (ch == ")"):
            depth -= 1
    return (v + ")".repeat(depth)) if ((depth > 0) and (not inStr)) else v
# Commit: Enter/Tab/arrows. allCells = Ctrl/Cmd+Enter fills the whole selection!
def commitEdit(dr, dc, allCells):
    if (not isEditing()) or (not edit):
        return
    val = closeParens(activeInput().value)
    if val == "=":
        val = ""
    E = edit
    endEdit()
    if book.active != E.si:
        switchSheet(E.si, True)
    s = book.sheets[E.si]
    R = rng()
    ranges = allRanges()
    multi = allCells and ((rangeSize(R) > 1) or extras.length)
    single = (rangeSize(R) <= 1) and (not extras.length)
    tabStart = tabStartCol
    if dc and single:
        tabStartCol = E.c if (tabStartCol is null) else tabStartCol
    else:
        tabStartCol = None
    @arrow
    def _cbw2hi_19():
        if ((dr > 0) and single) and (tabStart is not null):
            selectCell(E.r + 1, tabStart)
            return
        if dr or dc:
            cycleInRange(dr, dc)
    move = _cbw2hi_19
    if (not multi) and (val == E.orig):
        move()
        return
    @arrow
    def _cbw2hi_20():
        if multi:
            for Q in ranges:
                cfor let r = Q.r0; r <= Q.r1; r += 1:
                    cfor let c = Q.c0; c <= Q.c1; c += 1:
                        const v = FormulaEngine.shiftFormula(val, r - E.r, c - E.c) if (val[0] == "=") else val
                        setRaw(s, r, c, v)
                        autoFormat(s, r, c, v)
        else:
            setRaw(s, E.r, E.c, val)
            autoFormat(s, E.r, E.c, val)
    change(_cbw2hi_20, {"skipFlash": idOf(E.r, E.c)})
    if multi:
        for Q in ranges:
            cfor let r = Q.r0; r <= Q.r1; r += 1:
                cfor let c = Q.c0; c <= Q.c1; c += 1:
                    animCell(r, c, "in", ((r - Q.r0) + (c - Q.c0)) * 18)
    else:
        animCell(E.r, E.c, "in")
    if (typeof(autoGrowRow)) == "function":
        autoGrowRow(E.r, E.c)
    move()
def cancelEdit():
    if not isEditing():
        return
    si = edit.si
    endEdit()
    if book.active != si:
        switchSheet(si, True)
    updateFormulaBar()
    drawSel({"animate": False})
def endEdit():
    wrap = document.getElementById("editor-wrap")
    wrap.classList.remove("on", "away")
    ed = editorEl()
    ed.value = ""
    ed.style.height = ""
    wrap.style.width = ""
    edit = None
    pointRef = None
    setMode("ready")
    document.getElementById("ref-boxes").innerHTML = ""
    if (typeof(hideAutocomplete)) == "function":
        hideAutocomplete()
    if (typeof(hideKeydownBar)) == "function":
        hideKeydownBar()
    paintHighlight(document.getElementById("formula-input"), document.getElementById("fbar-hl"))
    focusGrid()
def focusGrid():
    ed = editorEl()
    if document.activeElement != ed:
        ed.focus({"preventScroll": True})
def toggleCheckbox(r, c):
    s = sh()
    id = idOf(r, c)
    v = valueAt(r, c)
    on = ((v == True) or (((typeof(v)) == "number") and (v != 0))) or (((typeof(v)) == "string") and (v.toUpperCase() == "TRUE"))
    if ((typeof(s.data[id])) == "string") and (s.data[id][0] == "="):
        toast("That checkbox is driven by a formula!")
        return
    change(lambda: setRaw(s, r, c, "FALSE" if on else "TRUE"))
    animCell(r, c, "pop")
    playAeroClickSound(500 if on else 760, 0.06)
# ==========================================
# KEYBOARD
# ==========================================
def isMac():
    return regex("Mac|iPhone|iPad", "").test(navigator.platform or navigator.userAgent)
def modKey(e):
    return e.metaKey if isMac() else e.ctrlKey
def onSinkKeyDown(e):
    if (((typeof(menuOpen)) == "function") and menuOpen()) and (e.key == "Escape"):
        closeMenus()
        e.preventDefault()
        return
    if isEditing():
        onEditKeyDown(e)
        return
    k = e.key
    mod = modKey(e)
    pageRows = Math.max(1, Math.floor(scroller().clientHeight / (DEF_H * zf())) - 2)
    if ((typeof(handleShortcut)) == "function") and handleShortcut(e):
        e.preventDefault()
        return
    switch k:
        case "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight":
            js(r"""{
            tabStartCol = null;
            const dr = k === 'ArrowUp' ? -1 : k === 'ArrowDown' ? 1 : 0;
            const dc = k === 'ArrowLeft' ? -1 : k === 'ArrowRight' ? 1 : 0;
            if (mod) jumpEdge(dr, dc, e.shiftKey);
            else moveAct(dr, dc, e.shiftKey);
            e.preventDefault();
            return;
        }""")
        case "Tab":
            cycleInRange(0, (-1) if e.shiftKey else 1)
            e.preventDefault()
            return
        case "Enter":
            if mod:
                startEdit()
                e.preventDefault()
                return
            cycleInRange((-1) if e.shiftKey else 1, 0)
            e.preventDefault()
            return
        case "Home":
            if mod:
                selectCell(1, 0)
            else:
                selectCell(sel.act.r, 0)
            e.preventDefault()
            return
        case "End":
            if mod:
                const u = usedBounds()
                selectCell(Math.max(1, u.r1), Math.max(0, u.c1))
                e.preventDefault()
            return
        case "PageDown", "PageUp":
            js(r"""{
            const d = k === 'PageDown' ? pageRows : -pageRows;
            if (e.altKey) moveAct(0, d > 0 ? 10 : -10, e.shiftKey);
            else moveAct(d, 0, e.shiftKey);
            e.preventDefault(); return;
        }""")
        case "F2":
            startEdit()
            e.preventDefault()
            return
        case "Delete", "Backspace":
            if (k == "Backspace") and (not mod):
                # Backspace clears the active cell and starts editing, like Excel!
                if (rangeSize(rng()) == 1) and (not extras.length):
                    startEdit({"initial": ""})
                    e.preventDefault()
                    return
            deleteSelection()
            e.preventDefault()
            return
        case "Escape":
            if (typeof(clearClip)) == "function":
                clearClip()
            if (typeof(closeFind)) == "function":
                closeFind()
            e.preventDefault()
            return
        case " ":
            if e.shiftKey and (not mod):
                selectRange({"r0": sel.act.r, "r1": sel.act.r, "c0": 0, "c1": lastCol()}, {"scroll": False})
                e.preventDefault()
                return
            if e.ctrlKey:
                selectRange({"r0": 1, "r1": lastRow(), "c0": sel.act.c, "c1": sel.act.c}, {"scroll": False})
                e.preventDefault()
                return
            if sh().styles[idOf(sel.act.r, sel.act.c)] and sh().styles[idOf(sel.act.r, sel.act.c)].check:
                toggleCheckbox(sel.act.r, sel.act.c)
                e.preventDefault()
                return
            break
def onEditKeyDown(e):
    k = e.key
    mod = modKey(e)
    if ((typeof(autocompleteKey)) == "function") and autocompleteKey(e):
        return
    if k == "Enter":
        if e.altKey or (e.ctrlKey and isMac()):
            const inp = activeInput()
            const a = inp.selectionStart
            const b = inp.selectionEnd
            inp.value = (inp.value.slice(0, a) + "\n") + inp.value.slice(b)
            inp.setSelectionRange(a + 1, a + 1)
            edInput(inp.id == "formula-input")
            e.preventDefault()
            return
        e.preventDefault()
        commitEdit(0 if mod else ((-1) if e.shiftKey else 1), 0, mod)
        return
    if k == "Tab":
        e.preventDefault()
        commitEdit(0, (-1) if e.shiftKey else 1)
        return
    if k == "Escape":
        e.preventDefault()
        cancelEdit()
        return
    if k == "F2":
        e.preventDefault()
        setMode("enter" if (mode == "edit") else "edit")
        return
    if k == "F4":
        e.preventDefault()
        toggleAbsolute()
        return
    if regex("^Arrow", "").test(k) and ((mode == "enter") or (mode == "point")):
        const dr = (-1) if (k == "ArrowUp") else (1 if (k == "ArrowDown") else 0)
        const dc = (-1) if (k == "ArrowLeft") else (1 if (k == "ArrowRight") else 0)
        if canPoint():
            e.preventDefault()
            # Arrows walk a reference around; Shift+arrows stretch it into a range!
            let anchor = (pointRef.anchor or {"r": pointRef.R.r0, "c": pointRef.R.c0}) if pointRef else {"r": edit.r, "c": edit.c}
            let focus = (pointRef.focus or {"r": pointRef.R.r1, "c": pointRef.R.c1}) if pointRef else {"r": edit.r, "c": edit.c}
            if e.shiftKey and pointRef:
                focus = clampCell({"r": focus.r + dr, "c": focus.c + dc})
            else:
                anchor = clampCell({"r": anchor.r + dr, "c": anchor.c + dc})
                focus = {**anchor}
            const R = {"r0": Math.min(anchor.r, focus.r), "r1": Math.max(anchor.r, focus.r), "c0": Math.min(anchor.c, focus.c), "c1": Math.max(anchor.c, focus.c)}
            insertPointRef(R, book.active)
            pointRef.anchor = anchor
            pointRef.focus = focus
            scrollIntoView(focus.r, focus.c)
            return
        if ((mode == "enter") and (edit.via == "cell")) and (not (dc and (activeInput().value[0] == "="))):
            e.preventDefault()
            commitEdit(dr, dc)
            return
    if (mod and (((k == "b") or (k == "i")) or (k == "u"))) and ((typeof(wrapEditorSelection)) == "function"):
        const marks = {"b": ["**", "**"], "i": ["*", "*"], "u": ["~U~", "~U~"]}[k]
        if wrapEditorSelection(marks[0], marks[1]):
            e.preventDefault()
# F4 cycles A1 → $A$1 → A$1 → $A1 on the reference under the caret!
def toggleAbsolute():
    inp = activeInput()
    text = inp.value
    caret = inp.selectionStart
    refs = FormulaEngine.refsIn(text)
    hit = refs.find(lambda x: (caret >= x.s) and (caret <= x.e))
    if (not hit) or (hit.ref.kind != "cell"):
        return
    bang = hit.text.lastIndexOf("!")
    pre = hit.text.slice(0, bang + 1) if (bang >= 0) else ""
    body = hit.text.slice(pre.length)
    m = regex("^(\\$?)([A-Za-z]+)(\\$?)(\\d+)$", "").exec(body)
    if not m:
        return
    state = (2 if m[1] else 0) + (1 if m[3] else 0)
    next = {0: 3, 3: 1, 1: 2, 2: 0}[state]
    nb = ((("$" if (next & 2) else "") + m[2]) + ("$" if (next & 1) else "")) + m[4]
    inp.value = ((text.slice(0, hit.s) + pre) + nb) + text.slice(hit.e)
    end = (hit.s + pre.length) + nb.length
    inp.setSelectionRange(end, end)
    edInput(inp.id == "formula-input")
# ==========================================
# MOUSE: select, drag-select, headers, fill handle, move, resize
# ==========================================
def ripple(e):
    if not prefs.anim:
        return
    sc = scroller()
    box = sc.getBoundingClientRect()
    p = cellAtPoint(e.clientX, e.clientY)
    cr = cellRect(p.r, p.c)
    host = document.createElement("div")
    host.className = "ripple-host"
    placeBox(host, cr)
    dot = document.createElement("i")
    s = sh()
    x = (e.clientX - box.left) + sc.scrollLeft
    y = (e.clientY - box.top) + sc.scrollTop
    if s.freeze.c and (p.c < s.freeze.c):
        x = (e.clientX - box.left) + sc.scrollLeft
    if s.freeze.r and (p.r <= s.freeze.r):
        y = (e.clientY - box.top) + sc.scrollTop
    dot.style.left = (x - cr.x) + "px"
    dot.style.top = (y - cr.y) + "px"
    size = Math.max(cr.w, cr.h) * 2.4
    dot.style.width = dot.style.height = size + "px"
    host.appendChild(dot)
    document.getElementById("ov").appendChild(host)
    setTimeout(lambda: host.remove(), 600)
def onGridMouseDown(e):
    if e.button == 1:
        return
    t = e.target
    if t.closest(".chart-obj") or t.closest(".note-pop"):
        return
    if t.closest("#editor-wrap") and isEditing():
        return
    if (typeof(closeMenus)) == "function":
        closeMenus()
    rz = t.closest(".rz")
    if rz and (e.button == 0):
        startResize(e, rz)
        return
    fb = t.closest(".flt-btn")
    if fb:
        e.preventDefault()
        if (typeof(openFilterMenu)) == "function":
            openFilterMenu(+fb.dataset.flt, fb)
        return
    if t.closest("#fill-handle") and (e.button == 0):
        startFill(e)
        return
    if t.closest("#sel-edges") and (e.button == 0):
        startMove(e)
        return
    corner = t.closest("th.corner")
    if corner:
        e.preventDefault()
        if isEditing():
            commitEdit(0, 0)
        selectRange({"r0": 1, "r1": lastRow(), "c0": 0, "c1": lastCol()}, {"scroll": False, "shine": True})
        return
    ch = t.closest("th.ch")
    rh = t.closest("th.rh")
    if ch or rh:
        e.preventDefault()
        if isEditing():
            if canPoint():
                const R = {"r0": 1, "r1": lastRow(), "c0": +ch.dataset.c, "c1": +ch.dataset.c} if ch else {"r0": +rh.dataset.r, "r1": +rh.dataset.r, "c0": 0, "c1": lastCol()}
                insertPointRef(R, book.active)
                return
            commitEdit(0, 0)
        if e.button == 2:
            const idx = (+ch.dataset.c) if ch else (+rh.dataset.r)
            const R = rng()
            const inside = ((((idx >= R.c0) and (idx <= R.c1)) and (R.r0 == 1)) and (R.r1 == lastRow())) if ch else ((((idx >= R.r0) and (idx <= R.r1)) and (R.c0 == 0)) and (R.c1 == lastCol()))
            if inside:
                return
        const s = sh()
        if ch:
            const c = +ch.dataset.c
            if e.shiftKey:
                sel.focus = {"r": lastRow(), "c": c}
                sel.anchor = {"r": 1, "c": sel.anchor.c}
            else:
                if modKey(e):
                    extras.push(rng())
                else:
                    extras = []
                sel = {"anchor": {"r": 1, "c": c}, "focus": {"r": lastRow(), "c": c}, "act": {"r": firstVisibleRow(), "c": c}}
            drag = {"kind": "hsel", "axis": "c", "start": sel.anchor.c}
        else:
            const r = +rh.dataset.r
            if e.shiftKey:
                sel.focus = {"r": r, "c": lastCol()}
                sel.anchor = {"r": sel.anchor.r, "c": 0}
            else:
                if modKey(e):
                    extras.push(rng())
                else:
                    extras = []
                sel = {"anchor": {"r": r, "c": 0}, "focus": {"r": r, "c": lastCol()}, "act": {"r": r, "c": 0}}
            drag = {"kind": "hsel", "axis": "r", "start": sel.anchor.r}
        drawSel({})
        bindDrag()
        return
    td = t.closest("td[data-c]")
    if (not td) and (not t.closest("#ov")):
        return
    e.preventDefault()
    p = {"r": +td.dataset.r, "c": +td.dataset.c} if td else cellAtPoint(e.clientX, e.clientY)
    if not isEditing():
        tabStartCol = None
    if isEditing():
        if canPoint() or (pointRef and edit):
            if canPoint():
                insertPointRef({"r0": p.r, "r1": p.r, "c0": p.c, "c1": p.c}, book.active)
                pointRef.anchor = {**p}
                pointRef.focus = {**p}
                drag = {"kind": "point", "anchor": p}
                bindDrag()
                return
        if ((edit and (edit.si == book.active)) and (p.r == edit.r)) and (p.c == edit.c):
            return
        commitEdit(0, 0)
    if e.target.closest(".xcb") and (e.button == 0):
        selectCell(p.r, p.c, {"scroll": False})
        toggleCheckbox(p.r, p.c)
        return
    if e.button == 2:
        if allRanges().some(lambda R: inRange(R, p.r, p.c)):
            return
        selectCell(p.r, p.c, {"scroll": False})
        return
    if e.shiftKey:
        sel.focus = p
        drawSel({})
    else:
        if modKey(e):
            extras.push(rng())
        else:
            extras = []
        sel = {"anchor": {**p}, "focus": {**p}, "act": {**p}}
        drawSel({})
        ripple(e)
    if ((typeof(painterApply)) == "function") and painterApply.pending:
        drag = {"kind": "select", "painter": True}
        bindDrag()
        return
    drag = {"kind": "select"}
    lastDragRange = rng()
    bindDrag()
    playAeroClickSound(880, 0.03)
def firstVisibleRow():
    sc = scroller()
    top = sc.scrollTop + layout.rowY[1]
    r = 1
    while (r < sh().rows) and (layout.rowY[r + 1] <= top):
        r += 1
    return r
autoScrollTimer = None
lastPointer = None
def bindDrag():
    document.addEventListener("mousemove", onDragMove)
    document.addEventListener("mouseup", onDragUp, {"once": True})
def autoScroll():
    if (not drag) or (not lastPointer):
        return
    sc = scroller()
    box = sc.getBoundingClientRect()
    js(r"""const { x, y } = lastPointer;""")
    declare x, y
    dx = 0
    dy = 0
    edge = 24
    if x < ((box.left + layout.colX[0]) + 4):
        dx = -Math.min(40, (box.left + edge) - x)
    elif x > (box.right - edge):
        dx = Math.min(40, x - (box.right - edge))
    if y < ((box.top + layout.rowY[1]) + 4):
        dy = -Math.min(40, (box.top + edge) - y)
    elif y > (box.bottom - edge):
        dy = Math.min(40, y - (box.bottom - edge))
    if (drag.kind == "hsel") and (drag.axis == "c"):
        dy = 0
    if (drag.kind == "hsel") and (drag.axis == "r"):
        dx = 0
    if dx or dy:
        sc.scrollLeft += dx
        sc.scrollTop += dy
        dragTo(x, y)
    autoScrollTimer = requestAnimationFrame(autoScroll)
def onDragMove(e):
    lastPointer = {"x": e.clientX, "y": e.clientY}
    if not autoScrollTimer:
        autoScrollTimer = requestAnimationFrame(autoScroll)
    dragTo(e.clientX, e.clientY, e)
def dragTo(x, y, e):
    if not drag:
        return
    p = cellAtPoint(x, y)
    s = sh()
    switch drag.kind:
        case "select":
            if (sel.focus.r != p.r) or (sel.focus.c != p.c):
                sel.focus = p
                drawSel({})
                shimmerNewCells(rng())
            break
        case "hsel":
            if drag.axis == "c":
                if sel.focus.c != p.c:
                    sel.focus = {"r": lastRow(), "c": p.c}
                    drawSel({})
            elif sel.focus.r != p.r:
                sel.focus = {"r": p.r, "c": lastCol()}
                drawSel({})
            break
        case "point":
            js(r"""{
            const a = drag.anchor;
            const R = { r0: Math.min(a.r, p.r), r1: Math.max(a.r, p.r), c0: Math.min(a.c, p.c), c1: Math.max(a.c, p.c) };
            if (!pointRef || rangeText(pointRef.R) !== rangeText(R)) {
                insertPointRef(R, book.active);
                pointRef.anchor = a;
                pointRef.focus = p;
            }
            break;
        }""")
        case "fill":
            fillDragTo(p)
            break
        case "move":
            moveDragTo(p, e)
            break
        case "resize":
            resizeDragTo(x, y)
            break
def onDragUp(e):
    document.removeEventListener("mousemove", onDragMove)
    cancelAnimationFrame(autoScrollTimer)
    autoScrollTimer = None
    lastPointer = None
    d = drag
    drag = None
    if not d:
        return
    switch d.kind:
        case "select":
            drawSel({"shine": rangeSize(rng()) > 1})
            if d.painter and ((typeof(painterApply)) == "function"):
                painterApply()
            focusGrid()
            break
        case "hsel":
            drawSel({"shine": True})
            focusGrid()
            break
        case "point":
            js(r"""{
            const inp = activeInput();
            inp.focus();
            break;
        }""")
        case "fill":
            finishFill(d)
            break
        case "move":
            finishMove(d)
            break
        case "resize":
            finishResize(d)
            break
# ---------- Fill handle (series, copies, shifted formulas) ----------
def startFill(e):
    e.preventDefault()
    e.stopPropagation()
    if isEditing():
        commitEdit(0, 0)
    drag = {"kind": "fill", "src": rng(), "target": None}
    pv = document.getElementById("fill-preview")
    pv.hidden = False
    placeBox(pv, rangeRect(drag.src))
    bindDrag()
def fillDragTo(p):
    S = drag.src
    s = sh()
    T = {**S}
    below = p.r - S.r1
    above = S.r0 - p.r
    right = p.c - S.c1
    left = S.c0 - p.c
    best = Math.max(below, above, right, left)
    if best <= 0:
        T = {**S}
    elif best == below:
        T.r1 = p.r
    elif best == above:
        T.r0 = p.r
    elif best == right:
        T.c1 = p.c
    else:
        T.c0 = p.c
    T.r1 = Math.min(T.r1, s.rows)
    T.c1 = Math.min(T.c1, s.cols - 1)
    drag.target = T
    placeBox(document.getElementById("fill-preview"), rangeRect(T))
    tip = document.getElementById("drag-tip")
    preview = fillPreviewValue(S, T)
    if preview is not null:
        tip.hidden = False
        tip.textContent = preview
        const rr = rangeRect(T)
        tip.style.left = ((rr.x + rr.w) + 6) + "px"
        tip.style.top = ((rr.y + rr.h) + 4) + "px"
    else:
        tip.hidden = True
SERIES_LISTS = [MONTHS_SHORT, MONTHS_LONG, ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], DAYS_LONG, ["Q1", "Q2", "Q3", "Q4"]]
# Works out what comes next in a run of cells (numbers, dates, "Item 3", months...)!
def seriesFor(raws):
    # raws: raw strings along the fill axis!
    n = raws.length
    allNum = raws.every(lambda x: (((x != undefined) and (x != "")) and (x[0] != "=")) and ((typeof(FormulaEngine.parseLiteral(x).value)) == "number"))
    if allNum and (n >= 2):
        const nums = raws.map(lambda x: FormulaEngine.parseLiteral(x).value)
        const step = (nums[n - 1] - nums[0]) / (n - 1)
        return lambda k: fmtSeriesNum(nums[0] + (step * k), raws[0])
    if allNum and (n == 1):
        const lit = FormulaEngine.parseLiteral(raws[0])
        if lit.fmt == "date":
            return lambda k: fmtSeriesNum(lit.value + k, raws[0])
        return None
    if ((n == 1) and raws[0]) and (raws[0][0] != "="):
        const t = raws[0]
        for list in SERIES_LISTS:
            const i = list.findIndex(lambda x: x.toLowerCase() == t.toLowerCase())
            if i >= 0:
                const caseFn = (lambda x: x.toUpperCase()) if (t == t.toUpperCase()) else ((lambda x: x.toLowerCase()) if (t == t.toLowerCase()) else (lambda x: x))
                return lambda k: caseFn(list[(((i + k) % list.length) + list.length) % list.length])
        const m = regex("^(.*?)(\\d+)(\\D*)$", "").exec(t)
        if m and (not regex("^\\d+$", "").test(t)):
            return lambda k: (m[1] + String(Math.max(0, (+m[2]) + k)).padStart(m[2].length, "0")) + m[3]
    if (n >= 2) and raws.every(lambda x: x and (x[0] != "=")):
        const ms = raws.map(lambda x: regex("^(.*?)(\\d+)(\\D*)$", "").exec(x))
        if ms.every(lambda m: (m and (m[1] == ms[0][1])) and (m[3] == ms[0][3])):
            const a = +ms[0][2]
            const step = ((+ms[n - 1][2]) - a) / (n - 1)
            if Number.isInteger(step):
                return lambda k: (ms[0][1] + (a + (step * k))) + ms[0][3]
    return None
def fmtSeriesNum(v, sample):
    lit = FormulaEngine.parseLiteral(sample)
    if lit.fmt == "date":
        const d = new Date(Date.UTC(1899, 11, 30) + (Math.round(v) * 86400000))
        if regex("^\\d{4}-", "").test(sample.trim()):
            return d.toISOString().slice(0, 10)
        return ((((d.getUTCMonth() + 1) + "/") + d.getUTCDate()) + "/") + d.getUTCFullYear()
    if lit.fmt == "percent":
        return String(parseFloat((v * 100).toPrecision(12))) + "%"
    if lit.fmt == "currency":
        return "$" + String(parseFloat(v.toPrecision(12)))
    return String(parseFloat(v.toPrecision(12)))
# Computes the fill as a list of {r, c, raw, style} writes!
def planFill(S, T):
    s = sh()
    out = []
    vertical = (T.r0 != S.r0) or (T.r1 != S.r1)
    if vertical:
        const down = T.r1 > S.r1
        const h = (S.r1 - S.r0) + 1
        cfor let c = S.c0; c <= S.c1; c += 1:
            const raws = []
            const styles = []
            cfor let r = S.r0; r <= S.r1; r += 1:
                raws.push(s.data[idOf(r, c)])
                styles.push(s.styles[idOf(r, c)])
            const series = seriesFor(raws)
            const rows = range(S.r1 + 1, T.r1) if down else range(T.r0, S.r0 - 1).reverse()
            @arrow
            def _cbw2hi_21(r, i):
                k = (h + i) if down else (-(i + 1))
                srcIdx = ((k % h) + h) % h
                srcR = S.r0 + srcIdx
                src = raws[srcIdx]
                let raw
                if series:
                    raw = series(k)
                elif src and (src[0] == "="):
                    raw = FormulaEngine.shiftFormula(src, r - srcR, 0)
                else:
                    raw = src
                out.push({"r": r, "c": c, "raw": raw, "style": styles[srcIdx]})
            rows.forEach(_cbw2hi_21)
    else:
        const right = T.c1 > S.c1
        const w = (S.c1 - S.c0) + 1
        cfor let r = S.r0; r <= S.r1; r += 1:
            const raws = []
            const styles = []
            cfor let c = S.c0; c <= S.c1; c += 1:
                raws.push(s.data[idOf(r, c)])
                styles.push(s.styles[idOf(r, c)])
            const series = seriesFor(raws)
            const cols = range(S.c1 + 1, T.c1) if right else range(T.c0, S.c0 - 1).reverse()
            @arrow
            def _cbw2hi_22(c, i):
                k = (w + i) if right else (-(i + 1))
                srcIdx = ((k % w) + w) % w
                srcC = S.c0 + srcIdx
                src = raws[srcIdx]
                let raw
                if series:
                    raw = series(k)
                elif src and (src[0] == "="):
                    raw = FormulaEngine.shiftFormula(src, 0, c - srcC)
                else:
                    raw = src
                out.push({"r": r, "c": c, "raw": raw, "style": styles[srcIdx]})
            cols.forEach(_cbw2hi_22)
    return out
def range(a, b):
    o = []
    cfor let i = a; i <= b; i += 1:
        o.push(i)
    return o
def fillPreviewValue(S, T):
    if (((T.r0 == S.r0) and (T.r1 == S.r1)) and (T.c0 == S.c0)) and (T.c1 == S.c1):
        return None
    plan = planFill(S, T)
    if not plan.length:
        return None
    last = plan[plan.length - 1]
    if last.raw == undefined:
        return "(blank)"
    return (String(last.raw).slice(0, 26) + "…") if (String(last.raw).length > 28) else String(last.raw)
def finishFill(d):
    document.getElementById("fill-preview").hidden = True
    document.getElementById("drag-tip").hidden = True
    if not d.target:
        return
    applyFill(d.src, d.target)
def applyFill(S, T):
    if (((T.r0 == S.r0) and (T.r1 == S.r1)) and (T.c0 == S.c0)) and (T.c1 == S.c1):
        return
    plan = planFill(S, T)
    s = sh()
    @arrow
    def _cbw2hi_23():
        for w in plan:
            setRaw(s, w.r, w.c, w.raw)
            const id = idOf(w.r, w.c)
            if w.style:
                s.styles[id] = JSON.parse(JSON.stringify(w.style))
            else:
                del s.styles[id]
        sel.anchor = {"r": T.r0, "c": T.c0}
        sel.focus = {"r": T.r1, "c": T.c1}
        sel.act = {"r": S.r0, "c": S.c0}
    change(_cbw2hi_23)
    # Cascade the new cells in, rippling away from the source!
    @arrow
    def _cbw2hi_24(w):
        dist = Math.max(Math.abs(w.r - (S.r1 if (w.r > S.r1) else S.r0)), Math.abs(w.c - (S.c1 if (w.c > S.c1) else S.c0)))
        animCell(w.r, w.c, "in", Math.min(600, dist * 28))
    plan.slice(0, 400).forEach(_cbw2hi_24)
    drawSel({"shine": True})
# ---------- Move a block by dragging its border ----------
def startMove(e):
    e.preventDefault()
    if isEditing():
        commitEdit(0, 0)
    R = rng()
    p = cellAtPoint(e.clientX, e.clientY)
    drag = {"kind": "move", "src": R, "grab": {"r": p.r - R.r0, "c": p.c - R.c0}, "dest": None}
    g = document.getElementById("move-ghost")
    g.hidden = False
    placeBox(g, rangeRect(R))
    document.body.classList.add("moving")
    bindDrag()
def moveDragTo(p, e):
    s = sh()
    S = drag.src
    h = S.r1 - S.r0
    w = S.c1 - S.c0
    r0 = Math.max(1, Math.min(s.rows - h, p.r - drag.grab.r))
    c0 = Math.max(0, Math.min((s.cols - 1) - w, p.c - drag.grab.c))
    drag.dest = {"r0": r0, "c0": c0, "r1": r0 + h, "c1": c0 + w}
    drag.copy = not (not (e and (e.altKey or modKey(e))))
    g = document.getElementById("move-ghost")
    g.classList.toggle("copy", drag.copy)
    placeBox(g, rangeRect(drag.dest))
    tip = document.getElementById("drag-tip")
    tip.hidden = False
    tip.textContent = ("Copy to " if drag.copy else "") + rangeText(drag.dest)
    rr = rangeRect(drag.dest)
    tip.style.left = ((rr.x + rr.w) + 6) + "px"
    tip.style.top = ((rr.y + rr.h) + 4) + "px"
async def finishMove(d):
    document.getElementById("move-ghost").hidden = True
    document.getElementById("drag-tip").hidden = True
    document.body.classList.remove("moving")
    if not d.dest:
        return
    S = d.src
    D = d.dest
    if (S.r0 == D.r0) and (S.c0 == D.c0):
        return
    s = sh()
    # Ask before covering data, like Excel!
    covers = False
    cfor let r = D.r0; (r <= D.r1) and (not covers); r += 1:
        cfor let c = D.c0; c <= D.c1; c += 1:
            if (not inRange(S, r, c)) and hasData(r, c):
                covers = True
                break
    if covers and ((typeof(confirmDialog)) == "function"):
        const ok = await confirmDialog("Replace the data there?", ("There is already data in " + rangeText(D)) + ". Do you want to replace it?", "Replace")
        if not ok:
            return
    flyBlock(S, D)
    change(lambda: moveBlock(s, S, D, d.copy))
    sel = {"anchor": {"r": D.r0, "c": D.c0}, "focus": {"r": D.r1, "c": D.c1}, "act": {"r": D.r0 + (sel.act.r - S.r0), "c": D.c0 + (sel.act.c - S.c0)}}
    drawSel({"shine": True})
    playAeroClickSound(700, 0.08)
def moveBlock(s, S, D, copy):
    cells = []
    cfor let r = S.r0; r <= S.r1; r += 1:
        cfor let c = S.c0; c <= S.c1; c += 1:
            const id = idOf(r, c)
            cells.push({"dr": r - S.r0, "dc": c - S.c0, "raw": s.data[id], "st": s.styles[id], "note": s.notes[id], "spark": s.sparks[id]})
            if not copy:
                del s.data[id]
                del s.styles[id]
                del s.notes[id]
                del s.sparks[id]
    for x in cells:
        const r = D.r0 + x.dr
        const c = D.c0 + x.dc
        const id = idOf(r, c)
        let raw = x.raw
        if (copy and raw) and (raw[0] == "="):
            raw = FormulaEngine.shiftFormula(raw, D.r0 - S.r0, D.c0 - S.c0)
        setRaw(s, r, c, raw)
        if x.st:
            s.styles[id] = JSON.parse(JSON.stringify(x.st))
        else:
            del s.styles[id]
        if x.note:
            s.notes[id] = x.note
        else:
            del s.notes[id]
        if x.spark:
            s.sparks[id] = x.spark
        else:
            del s.sparks[id]
    if not copy:
        followMove(s, S, D.r0 - S.r0, D.c0 - S.c0)
# Formulas anywhere in the workbook that pointed into a moved block follow it!
def followMove(s, S, dr, dc):
    for other in book.sheets:
        for k in Object.keys(other.data):
            const v = other.data[k]
            if ((typeof(v)) == "string") and (v[0] == "="):
                other.data[k] = FormulaEngine.moveRefs(v, {"sheet": s.name, "formulaSheet": other.name, "r0": S.r0, "c0": S.c0, "r1": S.r1, "c1": S.c1, "dr": dr, "dc": dc})
# FLIP-style flight: a snapshot of the block glides to its new home!
def flyBlock(S, D):
    if not prefs.anim:
        return
    ov = document.getElementById("ov")
    from_ = rangeRect(S)
    to = rangeRect(D)
    ghost = document.createElement("div")
    ghost.className = "fly-block"
    placeBox(ghost, from_)
    html = ""
    cfor let r = S.r0; r <= Math.min(S.r1, S.r0 + 60); r += 1:
        const top = layout.rowY[r] - layout.rowY[S.r0]
        cfor let c = S.c0; c <= Math.min(S.c1, S.c0 + 30); c += 1:
            const td = cellEls[r][c]
            if (not td) or (not td.innerHTML):
                continue
            const left = layout.colX[c] - layout.colX[S.c0]
            html += ("<div class=\"fly-cell\" style=\"left:" + String(left) + "px;top:" + String(top) + "px;width:" + String(layout.colX[c + 1] - layout.colX[c]) + "px;height:" + String(layout.rowY[r + 1] - layout.rowY[r]) + "px;" + String(td.style.cssText.replace(regex("position:\\s*sticky;?|top:[^;]+;|left:[^;]+;|z-index:[^;]+;", "g"), "")) + "\">" + String(td.innerHTML) + "</div>")
    ghost.innerHTML = html
    ov.appendChild(ghost)
    @arrow
    def _cbw2hi_25():
        ghost.style.transform = f"translate({to.x - from_.x}px, {to.y - from_.y}px)"
        ghost.classList.add("go")
    requestAnimationFrame(_cbw2hi_25)
    setTimeout(lambda: ghost.remove(), 520)
# ---------- Column / row resize ----------
def startResize(e, rz):
    e.preventDefault()
    e.stopPropagation()
    if isEditing():
        commitEdit(0, 0)
    isCol = rz.classList.contains("rz-c")
    idx = (+rz.dataset.c) if isCol else (+rz.dataset.r)
    if e.detail == 2:
        autoFit("col" if isCol else "row", idx)
        return
    guide = document.getElementById("resize-guide")
    guide.hidden = False
    guide.className = "col" if isCol else "row"
    drag = {"kind": "resize", "isCol": isCol, "idx": idx, "start": e.clientX if isCol else e.clientY, "size": colWidth(idx) if isCol else (sh().rowH[idx] or DEF_H), "cur": None}
    resizeDragTo(e.clientX, e.clientY)
    bindDrag()
def resizeDragTo(x, y):
    d = drag
    delta = ((x if d.isCol else y) - d.start) / zf()
    d.cur = Math.max(12 if d.isCol else 10, Math.round(d.size + delta))
    guide = document.getElementById("resize-guide")
    tip = document.getElementById("drag-tip")
    tip.hidden = False
    if d.isCol:
        const gx = layout.colX[d.idx] + (d.cur * zf())
        guide.style.left = gx + "px"
        guide.style.top = scroller().scrollTop + "px"
        tip.textContent = ("Width: " + d.cur) + "px"
        tip.style.left = (gx + 6) + "px"
        tip.style.top = ((scroller().scrollTop + hdrH()) + 4) + "px"
    else:
        const gy = layout.rowY[d.idx] + (d.cur * zf())
        guide.style.top = gy + "px"
        guide.style.left = scroller().scrollLeft + "px"
        tip.textContent = ("Height: " + d.cur) + "px"
        tip.style.left = ((scroller().scrollLeft + hdrW()) + 6) + "px"
        tip.style.top = (gy + 4) + "px"
def finishResize(d):
    document.getElementById("resize-guide").hidden = True
    document.getElementById("drag-tip").hidden = True
    if d.cur is null:
        return
    # Resizing one column inside a full-column selection resizes them all!
    R = rng()
    s = sh()
    targets = [d.idx]
    if (((d.isCol and (R.r0 == 1)) and (R.r1 == lastRow())) and (d.idx >= R.c0)) and (d.idx <= R.c1):
        targets = range(R.c0, R.c1)
    if ((((not d.isCol) and (R.c0 == 0)) and (R.c1 == lastCol())) and (d.idx >= R.r0)) and (d.idx <= R.r1):
        targets = range(R.r0, R.r1)
    @arrow
    def _cbw2hi_26():
        for i in targets:
            if d.isCol:
                if d.cur == DEF_W:
                    del s.colW[i]
                else:
                    s.colW[i] = d.cur
            else:
                if d.cur == DEF_H:
                    del s.rowH[i]
                else:
                    s.rowH[i] = d.cur
    change(_cbw2hi_26, {"rebuild": True})
def measureText(text, st):
    meas = document.getElementById("edit-measure")
    meas.style.font = ("" + String("italic " if st.i else "") + String("700 " if st.b else "") + String(st.size or 13) + "px " + String(st.font or getComputedStyle(document.getElementById("grid")).fontFamily))
    meas.textContent = text
    return meas.offsetWidth
# Double-click a header border to fit the contents!
def autoFit(axis, idx, noUndo):
    s = sh()
    @arrow
    def _cbw2hi_27():
        if axis == "col":
            let w = 24
            cfor let r = 1; r <= s.rows; r += 1:
                const t = displayText(r, idx)
                if not t:
                    continue
                const st = s.styles[idOf(r, idx)] or {}
                w = Math.max(w, measureText(t.replace(regex("[~=#!&*`]{1,2}[A-Z0-9-]*[~=#]?", "g"), ""), st) + 16)
            w = Math.min(600, Math.ceil(w))
            if w == DEF_W:
                del s.colW[idx]
            else:
                s.colW[idx] = w
        else:
            let h = DEF_H
            cfor let c = 0; c < s.cols; c += 1:
                const st = s.styles[idOf(idx, c)] or {}
                const t = displayText(idx, c)
                if not t:
                    continue
                const lines = Math.ceil(measureText(t, st) / Math.max(20, colWidth(c) - 10)) if st.wrap else t.split("\n").length
                h = Math.max(h, Math.ceil((((st.size or 13) * 1.45) * lines) + 6))
            if h == DEF_H:
                del s.rowH[idx]
            else:
                s.rowH[idx] = h
    run = _cbw2hi_27
    if noUndo:
        run()
        return
    change(run, {"rebuild": True})
def autoGrowRow(r, c):
    s = sh()
    st = s.styles[idOf(r, c)] or {}
    t = displayText(r, c)
    if not t:
        return
    need = (((Math.ceil(measureText(t, st) / Math.max(20, colWidth(c) - 10)) * (st.size or 13)) * 1.45) + 6) if st.wrap else (((t.split("\n").length * (st.size or 13)) * 1.45) + 6)
    if need > ((s.rowH[r] or DEF_H) + 1):
        s.rowH[r] = Math.ceil(need)
        initGrid()
        persistSheets()
# ==========================================
# SHEETS
# ==========================================
def switchSheet(i, keepEdit):
    if ((i == book.active) or (i < 0)) or (i >= book.sheets.length):
        return
    if (not keepEdit) and isEditing():
        if canPoint():
            keepEdit = True
        else:
            commitEdit(0, 0)
    if book.sheets[book.active]:
        book.sheets[book.active]._sel = JSON.parse(JSON.stringify(sel))
    book.active = i
    filterHidden = {}
    lastActRect = None
    sel = {"anchor": {"r": 1, "c": 0}, "focus": {"r": 1, "c": 0}, "act": {"r": 1, "c": 0}}
    extras = []
    s = sh()
    if s._sel:
        sel = JSON.parse(JSON.stringify(s._sel))
    initGrid()
    if isEditing():
        placeEditor()
        drawRefBoxes()
    renderSheetTabs()
    inner = document.getElementById("grid-inner")
    if prefs.anim:
        restartAnim(inner, "sheet-in")
    scroller().scrollTop = 0
    scroller().scrollLeft = 0
    drawSel({"animate": False, "scroll": True})
    persistSheets()
def renderSheetTabs():
    if (typeof(drawSheetTabs)) == "function":
        drawSheetTabs()
# ==========================================
# TOAST
# ==========================================
def toast(msg):
    t = document.getElementById("toast")
    if not t:
        return
    t.textContent = msg
    t.classList.remove("show")
    js(r"""void t.offsetWidth;""")
    t.classList.add("show")
    clearTimeout(toast.t)
    toast.t = setTimeout(lambda: t.classList.remove("show"), 1800)
# ==========================================
# BOOT
# ==========================================
def boot():
    restoreSheets()
    applyPrefs()
    recalc()
    s = sh()
    if s._sel:
        sel = JSON.parse(JSON.stringify(s._sel))
    sel.anchor = clampCell(sel.anchor)
    sel.focus = clampCell(sel.focus)
    sel.act = clampCell(sel.act)
    if (typeof(buildUi)) == "function":
        buildUi()
    initGrid()
    renderSheetTabs()
    wireCore()
    updateUndoButtons()
    focusGrid()
    drawSel({"animate": False, "scroll": True})
    if firstVisit:
        setTimeout(lambda: toast("Welcome to the new Imbuer! File → New has templates to try!"), 700)
def applyPrefs():
    document.body.classList.toggle("dark", not (not prefs.dark))
    document.body.classList.toggle("no-anim", not prefs.anim)
    document.body.classList.toggle("no-grid", not prefs.gridlines)
    document.body.classList.toggle("xl-cross", not (not prefs.crosshair))
    document.body.classList.toggle("xl-band", not (not prefs.banded))
    document.body.classList.toggle("no-heads", not prefs.headings)
    document.body.classList.toggle("no-fbar", not prefs.formulaBar)
    document.body.classList.toggle("show-formulas", not (not prefs.showFormulas))
    # (Nova is the layout when it is on: an older saved "classic" must not paint its gel headers over it every time a setting changes)
    document.body.classList.toggle("layout-classic", (prefs.layout == "classic") and (not document.body.classList.contains("nvi-on")))
    document.body.classList.toggle("side-collapsed", not (not prefs.sideCollapsed))
def wireCore():
    sc = scroller()
    inner = document.getElementById("grid-inner")
    inner.addEventListener("mousedown", onGridMouseDown)
    @arrow
    def _cbw2hi_28(e):
        if (e.target.closest(".rz") or e.target.closest(".chart-obj")) or e.target.closest("th"):
            return
        td = e.target.closest("td[data-c]")
        if (not td) or isEditing():
            return
        selectCell(+td.dataset.r, +td.dataset.c, {"scroll": False})
        if e.target.closest(".xcb"):
            return
        startEdit()
    inner.addEventListener("dblclick", _cbw2hi_28)
    ed = editorEl()
    ed.addEventListener("keydown", onSinkKeyDown)
    @arrow
    def _cbw2hi_29():
        if not isEditing():
            # Typing while a cell is selected starts a fresh entry!
            const v = ed.value
            ed.value = ""
            startEdit({"initial": v})
            return
        if pointRef and (ed.selectionStart != pointRef.e):
            pointRef = None
        if mode == "point":
            setMode("enter")
        edInput(False)
    ed.addEventListener("input", _cbw2hi_29)
    @arrow
    def _cbw2hi_30():
        if not isEditing():
            startEdit({"initial": ""})
    ed.addEventListener("compositionstart", _cbw2hi_30)
    @arrow
    def _cbw2hi_31():
        if (typeof(checkKeydownBar)) == "function":
            checkKeydownBar()
    ed.addEventListener("select", _cbw2hi_31)
    @arrow
    def _cbw2hi_32():
        if (typeof(checkKeydownBar)) == "function":
            checkKeydownBar()
        if isEditing() and ((typeof(updateAutocomplete)) == "function"):
            updateAutocomplete(ed, True)
    ed.addEventListener("keyup", _cbw2hi_32)
    @arrow
    def _cbw2hi_33():
        if (typeof(checkKeydownBar)) == "function":
            checkKeydownBar()
    ed.addEventListener("mouseup", _cbw2hi_33)
    ed.addEventListener("scroll", lambda: paintHighlight(ed, document.getElementById("editor-hl")))
    fi = document.getElementById("formula-input")
    @arrow
    def _cbw2hi_34():
        if not isEditing():
            startEdit({"via": "bar"})
        elif edit:
            edit.via = "bar"
    fi.addEventListener("focus", _cbw2hi_34)
    @arrow
    def _cbw2hi_35():
        if not isEditing():
            startEdit({"via": "bar"})
        if pointRef and (fi.selectionStart != pointRef.e):
            pointRef = None
        if mode == "point":
            setMode("enter")
        edInput(True)
    fi.addEventListener("input", _cbw2hi_35)
    @arrow
    def _cbw2hi_36(e):
        if not isEditing():
            return
        onEditKeyDown(e)
    fi.addEventListener("keydown", _cbw2hi_36)
    @arrow
    def _cbw2hi_37():
        if (typeof(checkKeydownBar)) == "function":
            checkKeydownBar()
        if isEditing() and ((typeof(updateAutocomplete)) == "function"):
            updateAutocomplete(fi, True)
    fi.addEventListener("keyup", _cbw2hi_37)
    @arrow
    def _cbw2hi_38():
        if (typeof(checkKeydownBar)) == "function":
            checkKeydownBar()
    fi.addEventListener("select", _cbw2hi_38)
    fi.addEventListener("scroll", lambda: paintHighlight(fi, document.getElementById("fbar-hl")))
    @arrow
    def _cbw2hi_39():
        f = sh().freeze
        if f.table:
            applyFreezeShift()
        if f.r or f.c:
            drawSel({"animate": False})
            if isEditing():
                placeEditor()
                drawRefBoxes()
        if (typeof(onGridScroll)) == "function":
            onGridScroll()
    sc.addEventListener("scroll", _cbw2hi_39)
    @arrow
    def _cbw2hi_40():
        if isEditing():
            placeEditor()
    window.addEventListener("resize", _cbw2hi_40)
    # Clipboard events land on the focused sink textarea!
    @arrow
    def _cbw2hi_41(e):
        if (not isEditing()) and ((typeof(onCopy)) == "function"):
            onCopy(e, False)
    document.addEventListener("copy", _cbw2hi_41)
    @arrow
    def _cbw2hi_42(e):
        if (not isEditing()) and ((typeof(onCopy)) == "function"):
            onCopy(e, True)
    document.addEventListener("cut", _cbw2hi_42)
    @arrow
    def _cbw2hi_43(e):
        if (not isEditing()) and ((typeof(onPaste)) == "function"):
            onPaste(e)
    document.addEventListener("paste", _cbw2hi_43)
    # Keep the keyboard sink focused when clicking empty chrome!
    @arrow
    def _cbw2hi_44():
        @arrow
        def _cbw2hi_45():
            a = document.activeElement
            if (not isEditing()) and ((not a) or (a == document.body)):
                focusGrid()
        setTimeout(_cbw2hi_45, 0)
    document.addEventListener("mouseup", _cbw2hi_44)
    window.addEventListener("beforeunload", saveNow)
if (typeof(document)) != "undefined":
    if document.readyState == "loading":
        document.addEventListener("DOMContentLoaded", boot)
    else:
        boot()
# Export helpers for build-time testing in Node!
if ((typeof(module)) != "undefined") and module.exports:
    module.exports = {"getColumnName": getColumnName, "parseCellId": parseCellId, "applyKeydownFormatting": applyKeydownFormatting, "keydownDefinitions": keydownDefinitions, "keydownMarkersFor": keydownMarkersFor, "formatValue": formatValue, "fmtGeneral": fmtGeneral, "seriesFor": seriesFor, "escapeHtml": escapeHtml}
# Crosshair: the column of the selected cell is lit with a rule made from the header that is marked (the row uses :has in style.css)
def _cbw2hi_46():
    grid = document.getElementById("grid")
    if not grid:
        return
    tag = document.createElement("style")
    document.head.appendChild(tag)
    last = ""
    def paint():
        cols = Array.from(grid.querySelectorAll("thead th.on[data-c]"), lambda th: +th.dataset.c) if document.body.classList.contains("xl-cross") else []
        css = cols.map(lambda c: ("body.xl-cross #grid td[data-c=\"" + c) + "\"]").join(",")
        if css != last:
            last = css
            tag.textContent = (css + "{box-shadow:inset 0 0 0 100vmax var(--sel-fill)}") if css else ""
    new MutationObserver(paint).observe(grid, {"subtree": True, "childList": True, "attributes": True, "attributeFilter": ["class"]})
    new MutationObserver(paint).observe(document.body, {"attributes": True, "attributeFilter": ["class"]})
    paint()
_cbw2hi_46()
