# radix: js wrap
# =====================================================================
# Radii Office Shell! The Office-style layout (title bar, ribbon, File
# screen, status bar, menus, toasts) shared by Writeout, Amber and Bitbook!
# Each app keeps an identical copy of this file in its own folder (Tauri
# bundles one folder per app), so keep the copies in sync!
#
# Apps call OfficeShell.init({...}) with their tabs, backstage pages and
# settings. The original ("Classic") layout stays untouched underneath:
# body.os-office shows this shell, body.os-classic hides it!
# =====================================================================
js("'use strict'")
ICONS = {"save": "<path d=\"M5 3h11l3 3v13a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z\"/><path d=\"M7 3v5h8V3M7 21v-7h10v7\"/>", "undo": "<path d=\"M9 14L4 9l5-5\"/><path d=\"M4 9h11a5 5 0 0 1 0 10h-3\"/>", "redo": "<path d=\"M15 14l5-5-5-5\"/><path d=\"M20 9H9a5 5 0 0 0 0 10h3\"/>", "search": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5\"/>", "chevUp": "<path d=\"M6 15l6-6 6 6\"/>", "chevDown": "<path d=\"M6 9l6 6 6-6\"/>", "chevRight": "<path d=\"M9 6l6 6-6 6\"/>", "chevLeft": "<path d=\"M15 6l-6 6 6 6\"/>", "paste": "<rect x=\"5\" y=\"4\" width=\"14\" height=\"17\" rx=\"2\"/><path d=\"M9 2h6v4H9z\"/><path d=\"M8.5 11h7M8.5 15h4.5\"/>", "cut": "<circle cx=\"6\" cy=\"18\" r=\"3\"/><circle cx=\"18\" cy=\"18\" r=\"3\"/><path d=\"M8.2 16L18 3M15.8 16L6 3\"/>", "copy": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"13\" rx=\"2\"/><path d=\"M16 8V5a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h2\"/>", "brush": "<path d=\"M18.4 2.6l3 3-9.2 9.2-3-3z\"/><path d=\"M9.2 11.8c-2.9 0-4.7 2-4.7 4.6 0 1.6-1 3-2 3.1 2.2 1.2 6 .9 7.9-1 1.4-1.4 1.8-2.8 1.8-3.7\"/>", "growFont": "<path d=\"M2.5 19L8 5l5.5 14M4.6 14h6.8\"/><path d=\"M16 10l3-3 3 3M19 7v9\"/>", "shrinkFont": "<path d=\"M2.5 19L8 5l5.5 14M4.6 14h6.8\"/><path d=\"M16 13l3 3 3-3M19 16V7\"/>", "aLeft": "<path d=\"M3 5h18M3 10h12M3 15h18M3 20h12\"/>", "aCenter": "<path d=\"M3 5h18M6 10h12M3 15h18M6 20h12\"/>", "aRight": "<path d=\"M3 5h18M9 10h12M3 15h18M9 20h12\"/>", "aJustify": "<path d=\"M3 5h18M3 10h18M3 15h18M3 20h18\"/>", "indent": "<path d=\"M3 5h18M11 10h10M11 15h10M3 20h18M3 9l4 3-4 3\"/>", "outdent": "<path d=\"M3 5h18M11 10h10M11 15h10M3 20h18M7 9l-4 3 4 3\"/>", "bullets": "<circle cx=\"4.5\" cy=\"6\" r=\"1.4\" fill=\"currentColor\"/><circle cx=\"4.5\" cy=\"12\" r=\"1.4\" fill=\"currentColor\"/><circle cx=\"4.5\" cy=\"18\" r=\"1.4\" fill=\"currentColor\"/><path d=\"M9 6h12M9 12h12M9 18h12\"/>", "numbers": "<text x=\"1.5\" y=\"8.5\" font-size=\"7\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">1</text><text x=\"1.5\" y=\"14.5\" font-size=\"7\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">2</text><text x=\"1.5\" y=\"20.5\" font-size=\"7\" font-weight=\"700\" fill=\"currentColor\" stroke=\"none\">3</text><path d=\"M9 6h12M9 12h12M9 18h12\"/>", "quote": "<path d=\"M4 11h5v6H4zM4 11c0-3 1.5-5 4-6M14 11h5v6h-5zM14 11c0-3 1.5-5 4-6\"/>", "code": "<path d=\"M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 4l-3 16\"/>", "sigma": "<path d=\"M18 5H6l6 7-6 7h12\"/>", "clearFormat": "<path d=\"M5 5h12M11 5l-3 14M15 13l6 6M21 13l-6 6\"/>", "highlighter": "<path d=\"M14.5 4.5l5 5-8 8H6.5v-5z\"/><path d=\"M4 21h16\" stroke-width=\"3\"/>", "fontColor": "<path d=\"M6 17L12 3l6 14M8.3 12h7.4\"/>", "palette": "<path d=\"M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.8 1.8-1.7 0-1.2-1-1.6-1-2.6 0-.9.8-1.5 1.7-1.5H17a4 4 0 0 0 4-4c0-4.5-4-8.2-9-8.2z\"/><circle cx=\"7.5\" cy=\"11\" r=\"1.2\" fill=\"currentColor\"/><circle cx=\"10\" cy=\"7\" r=\"1.2\" fill=\"currentColor\"/><circle cx=\"15\" cy=\"7.2\" r=\"1.2\" fill=\"currentColor\"/>", "orb": "<circle cx=\"12\" cy=\"12\" r=\"8\"/><path d=\"M8.5 9a4 4 0 0 1 3.5-2.5\" stroke-width=\"2.2\"/>", "bubble": "<rect x=\"3\" y=\"7\" width=\"18\" height=\"10\" rx=\"5\"/><path d=\"M7 10.5a2 2 0 0 1 2-1.5h5\" stroke-width=\"2\"/>", "sparkle": "<path d=\"M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9z\"/><path d=\"M19 16l.9 2.1L22 19l-2.1.9L19 22l-.9-2.1L16 19l2.1-.9z\"/>", "image": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><circle cx=\"9\" cy=\"10\" r=\"2\"/><path d=\"M21 16l-5-5-9 9\"/>", "link": "<path d=\"M10 14a4.5 4.5 0 0 0 6.4 0l3-3a4.5 4.5 0 0 0-6.4-6.4l-1 1\"/><path d=\"M14 10a4.5 4.5 0 0 0-6.4 0l-3 3a4.5 4.5 0 0 0 6.4 6.4l1-1\"/>", "file": "<path d=\"M6 2h9l5 5v15H6z\"/><path d=\"M14 2v6h6\"/>", "attach": "<path d=\"M20 11.5l-8.2 8.2a5 5 0 0 1-7-7l8.5-8.5a3.3 3.3 0 0 1 4.7 4.7l-8.5 8.5a1.7 1.7 0 0 1-2.4-2.4L15 7\"/>", "table": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 9.5h18M3 14.8h18M9 9.5V20M15 9.5V20\"/>", "divider": "<path d=\"M3 12h18\"/><path d=\"M6 7h12M6 17h12\" opacity=\".4\"/>", "calendar": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 10h18M8 3v4M16 3v4\"/>", "clock": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M12 7v5l3 2\"/>", "newDoc": "<path d=\"M6 2h9l5 5v15H6z\"/><path d=\"M14 2v6h6M13 12v6M10 15h6\"/>", "folder": "<path d=\"M3 6a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\"/>", "export": "<path d=\"M12 15V3M7 8l5-5 5 5M4 21h16\"/>", "import": "<path d=\"M12 3v12M7 10l5 5 5-5M4 21h16\"/>", "download": "<path d=\"M12 3v12M7 10l5 5 5-5M4 21h16\"/>", "print": "<path d=\"M6 9V3h12v6\"/><rect x=\"3\" y=\"9\" width=\"18\" height=\"8\" rx=\"2\"/><path d=\"M6 14h12v7H6z\"/>", "home": "<path d=\"M3 11l9-8 9 8v10H3z\"/><path d=\"M9 21v-6h6v6\"/>", "gear": "<circle cx=\"12\" cy=\"12\" r=\"3\"/><path d=\"M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1z\"/>", "help": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6V14M12 17.5v.01\"/>", "info": "<circle cx=\"12\" cy=\"12\" r=\"9\"/><path d=\"M12 11v6M12 7.5v.01\"/>", "store": "<path d=\"M4 9l1.5-5h13L20 9\"/><path d=\"M4 9h16v2a2.7 2.7 0 0 1-5.3 0 2.7 2.7 0 0 1-5.4 0A2.7 2.7 0 0 1 4 11z\"/><path d=\"M5 13v8h14v-8M10 21v-5h4v5\"/>", "lock": "<rect x=\"5\" y=\"11\" width=\"14\" height=\"10\" rx=\"2\"/><path d=\"M8 11V7a4 4 0 0 1 8 0v4\"/>", "layout": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M9 4v16M9 10h12\"/>", "pages": "<rect x=\"4\" y=\"2.5\" width=\"12\" height=\"15\" rx=\"1.5\"/><rect x=\"8\" y=\"6.5\" width=\"12\" height=\"15\" rx=\"1.5\" fill=\"var(--os-ribbon, #fff)\"/>", "page": "<rect x=\"5\" y=\"2.5\" width=\"14\" height=\"19\" rx=\"1.5\"/><path d=\"M8.5 7h7M8.5 10.5h7M8.5 14h4.5\"/>", "web": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 9h18M6.5 6.5h.01M9 6.5h.01\"/>", "orientation": "<rect x=\"3\" y=\"6\" width=\"11\" height=\"15\" rx=\"1.5\"/><rect x=\"10\" y=\"3\" width=\"11\" height=\"8\" rx=\"1.5\" opacity=\".55\"/>", "size": "<rect x=\"5\" y=\"3\" width=\"14\" height=\"18\" rx=\"1.5\"/><path d=\"M9 7h6M12 7v10M9 17h6\" opacity=\".6\"/>", "margins": "<rect x=\"4\" y=\"3\" width=\"16\" height=\"18\" rx=\"1.5\"/><rect x=\"7.5\" y=\"6.5\" width=\"9\" height=\"11\" stroke-dasharray=\"2 1.6\"/>", "ruler": "<rect x=\"2\" y=\"8\" width=\"20\" height=\"8\" rx=\"1.5\"/><path d=\"M6 8v3M10 8v4M14 8v3M18 8v4\"/>", "zoom": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5M8 11h6M11 8v6\"/>", "zoomOut": "<circle cx=\"11\" cy=\"11\" r=\"7\"/><path d=\"M21 21l-5-5M8 11h6\"/>", "eye": "<path d=\"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "navPane": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M9 4v16\"/><path d=\"M5 8h2M5 11h2M5 14h2\"/>", "sidePane": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M15 4v16\"/><path d=\"M17 8h2M17 11h2M17 14h2\"/>", "focus": "<path d=\"M3 8V3h5M16 3h5v5M21 16v5h-5M8 21H3v-5\"/><circle cx=\"12\" cy=\"12\" r=\"3\"/>", "moon": "<path d=\"M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z\"/>", "droplets": "<circle cx=\"7\" cy=\"8\" r=\"3\"/><circle cx=\"16\" cy=\"6\" r=\"2\"/><circle cx=\"15\" cy=\"16\" r=\"4\"/>", "plus": "<path d=\"M12 5v14M5 12h14\"/>", "minus": "<path d=\"M5 12h14\"/>", "x": "<path d=\"M6 6l12 12M18 6L6 18\"/>", "check": "<path d=\"M5 12.5l4.5 4.5L19 7.5\"/>", "trash": "<path d=\"M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15M10 11v6M14 11v6\"/>", "duplicate": "<rect x=\"8\" y=\"8\" width=\"12\" height=\"12\" rx=\"2\"/><path d=\"M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2\"/><path d=\"M14 11v6M11 14h6\"/>", "arrowUp": "<path d=\"M12 19V5M6 11l6-6 6 6\"/>", "arrowDown": "<path d=\"M12 5v14M6 13l6 6 6-6\"/>", "slide": "<rect x=\"2.5\" y=\"4.5\" width=\"19\" height=\"13\" rx=\"1.5\"/><path d=\"M12 17.5V21M8 21h8\"/>", "newSlide": "<rect x=\"2.5\" y=\"4.5\" width=\"15\" height=\"11\" rx=\"1.5\"/><circle cx=\"18.5\" cy=\"17.5\" r=\"4\" fill=\"var(--os-ribbon, #fff)\"/><path d=\"M18.5 15.6v3.8M16.6 17.5h3.8\"/>", "play": "<path d=\"M7 4.5v15l12.5-7.5z\"/>", "playFrom": "<rect x=\"2.5\" y=\"4.5\" width=\"13\" height=\"10\" rx=\"1.5\"/><path d=\"M14 13v8l7-4z\" fill=\"currentColor\"/>", "stop": "<rect x=\"6\" y=\"6\" width=\"12\" height=\"12\" rx=\"1.5\"/>", "textbox": "<rect x=\"3\" y=\"5\" width=\"18\" height=\"14\" rx=\"1.5\" stroke-dasharray=\"2.5 2\"/><path d=\"M8 9h8M12 9v7\"/>", "shapes": "<circle cx=\"8\" cy=\"8\" r=\"4.5\"/><rect x=\"11\" y=\"11\" width=\"10\" height=\"10\" rx=\"1.5\"/><path d=\"M3 21l4-7 4 7z\"/>", "cube": "<path d=\"M12 2.8l8 4.4v9.6l-8 4.4-8-4.4V7.2z\"/><path d=\"M4 7.2l8 4.4 8-4.4M12 11.6v9.6\"/>", "bringFront": "<rect x=\"3\" y=\"3\" width=\"11\" height=\"11\" rx=\"1.5\" opacity=\".5\"/><rect x=\"10\" y=\"10\" width=\"11\" height=\"11\" rx=\"1.5\" fill=\"currentColor\" fill-opacity=\".25\"/>", "sendBack": "<rect x=\"3\" y=\"3\" width=\"11\" height=\"11\" rx=\"1.5\" fill=\"currentColor\" fill-opacity=\".25\"/><rect x=\"10\" y=\"10\" width=\"11\" height=\"11\" rx=\"1.5\" opacity=\".5\"/>", "grid": "<path d=\"M3 3h18v18H3zM3 9h18M3 15h18M9 3v18M15 3v18\"/>", "magnet": "<path d=\"M6 3v8a6 6 0 0 0 12 0V3h-4v8a2 2 0 0 1-4 0V3z\"/><path d=\"M6 7h4M14 7h4\"/>", "background": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 15l5-5 4 4 3-3 6 6\" /><circle cx=\"16\" cy=\"8.5\" r=\"1.5\"/>", "transition": "<rect x=\"2\" y=\"6\" width=\"11\" height=\"12\" rx=\"1.5\"/><rect x=\"11\" y=\"6\" width=\"11\" height=\"12\" rx=\"1.5\" fill=\"currentColor\" fill-opacity=\".25\"/><path d=\"M7 12h8M13 10l2 2-2 2\"/>", "star": "<path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-2.9-5.4 2.9 1.1-6-4.5-4.2 6.1-.8z\"/>", "animPane": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M15 4v16\"/><path d=\"M5.5 9l1.5-2 1.5 2M5.5 15l1.5-2 1.5 2\"/><path d=\"M17 8h2M17 12h2M17 16h2\"/>", "timer": "<circle cx=\"12\" cy=\"13\" r=\"8\"/><path d=\"M12 9v4l2.5 2M10 2h4\"/>", "notebook": "<rect x=\"5\" y=\"2.5\" width=\"14\" height=\"19\" rx=\"2\"/><path d=\"M5 7H3M5 12H3M5 17H3M9 2.5v19\"/>", "section": "<path d=\"M4 6h16M4 12h16M4 18h10\"/><rect x=\"2\" y=\"3\" width=\"20\" height=\"18\" rx=\"2\" opacity=\".4\"/>", "tag": "<path d=\"M3 12V4h8l10 10-8 8z\"/><circle cx=\"7.5\" cy=\"8.5\" r=\"1.4\"/>", "todo": "<rect x=\"3.5\" y=\"3.5\" width=\"17\" height=\"17\" rx=\"4\"/><path d=\"M7.5 12.5l3 3 6-7\"/>", "lightbulb": "<path d=\"M9 18h6M10 21h4M12 3a6 6 0 0 0-3.6 10.8c.8.6 1.1 1.4 1.1 2.2h5c0-.8.4-1.6 1.1-2.2A6 6 0 0 0 12 3z\"/>", "importantStar": "<path d=\"M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6-5.4-2.9-5.4 2.9 1.1-6-4.5-4.2 6.1-.8z\" fill=\"#f59e0b\" stroke=\"#b45309\"/>", "user": "<circle cx=\"12\" cy=\"8\" r=\"4\"/><path d=\"M4 21a8 8 0 0 1 16 0\"/>", "hash": "<path d=\"M5 9h15M4 15h15M10 3L8 21M16 3l-2 18\"/>", "symbol": "<path d=\"M6 19h4.5v-1.6a6.8 6.8 0 1 1 3 0V19H18\"/>", "music": "<path d=\"M9 18V5l11-2v13\"/><circle cx=\"6.5\" cy=\"18\" r=\"2.5\"/><circle cx=\"17.5\" cy=\"16\" r=\"2.5\"/>", "dice": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"4\"/><circle cx=\"8\" cy=\"8\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"16\" cy=\"16\" r=\"1.3\" fill=\"currentColor\"/><circle cx=\"12\" cy=\"12\" r=\"1.3\" fill=\"currentColor\"/>", "pixel": "<path d=\"M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z\"/>", "cards": "<rect x=\"3\" y=\"6\" width=\"14\" height=\"14\" rx=\"2\"/><path d=\"M7 6V4h14v14h-4\"/>", "capsule": "<rect x=\"4\" y=\"8\" width=\"16\" height=\"8\" rx=\"4\" transform=\"rotate(-35 12 12)\"/><path d=\"M9.5 8.5l5 7\" />", "pen": "<path d=\"M4 20h4L19 9l-4-4L4 16z\"/><path d=\"M13.5 6.5l4 4\"/>", "lines": "<path d=\"M3 6h18M3 10h18M3 14h18M3 18h18\" opacity=\".7\"/>", "pageColor": "<rect x=\"4\" y=\"3\" width=\"16\" height=\"18\" rx=\"2\" fill=\"currentColor\" fill-opacity=\".18\"/><path d=\"M8 8h8M8 12h8M8 16h5\"/>", "css": "<path d=\"M8 4c-2 0-3 1-3 3v2c0 1.5-1 3-2 3 1 0 2 1.5 2 3v2c0 2 1 3 3 3M16 4c2 0 3 1 3 3v2c0 1.5 1 3 2 3-1 0-2 1.5-2 3v2c0 2-1 3-3 3\"/>", "jumper": "<path d=\"M4 17c3-9 7-9 9-5s5 3 7-3\"/><circle cx=\"20\" cy=\"9\" r=\"1.5\" fill=\"currentColor\"/>", "annotate": "<path d=\"M4 4h16v12H9l-5 4z\"/><path d=\"M8 8h8M8 11.5h5\"/>", "font": "<path d=\"M5 20L11 4h2l6 16M7.5 14h9\"/>", "weight": "<path d=\"M7 4h6a4 4 0 0 1 0 8H7zM7 12h7a4 4 0 0 1 0 8H7z\"/>", "effects": "<circle cx=\"12\" cy=\"12\" r=\"4\"/><path d=\"M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9l2.1 2.1M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1\"/>", "reset": "<path d=\"M4 11a8 8 0 1 1 2.3 5.7\"/><path d=\"M4 4v7h7\"/>", "keyboard": "<rect x=\"2\" y=\"6\" width=\"20\" height=\"12\" rx=\"2\"/><path d=\"M6 10h.01M10 10h.01M14 10h.01M18 10h.01M7 14h10\"/>", "fullscreen": "<path d=\"M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5\"/>", "notes": "<rect x=\"3\" y=\"4\" width=\"18\" height=\"16\" rx=\"2\"/><path d=\"M3 14h18M6 17h8\"/>", "sorter": "<rect x=\"3\" y=\"4\" width=\"8\" height=\"6\" rx=\"1\"/><rect x=\"13\" y=\"4\" width=\"8\" height=\"6\" rx=\"1\"/><rect x=\"3\" y=\"14\" width=\"8\" height=\"6\" rx=\"1\"/><rect x=\"13\" y=\"14\" width=\"8\" height=\"6\" rx=\"1\"/>", "smallCaps": "<path d=\"M2.5 18L7 6l4.5 12M4.1 14h5.8\"/><path d=\"M14 18l3-7.5 3 7.5M15.1 16h3.8\"/>", "emphasisDots": "<circle cx=\"6\" cy=\"6\" r=\"1.4\" fill=\"currentColor\" stroke=\"none\"/><circle cx=\"12\" cy=\"6\" r=\"1.4\" fill=\"currentColor\" stroke=\"none\"/><circle cx=\"18\" cy=\"6\" r=\"1.4\" fill=\"currentColor\" stroke=\"none\"/><path d=\"M3.5 12h4M10 12h4M16.5 12h4M3.5 17h6M12 17h8.5\" stroke-width=\"2.2\"/>", "superscript": "<path d=\"M3 20l8-10M11 20L3 10\"/><path d=\"M14.5 8c0-2.5 4.5-2.5 4.5-.3 0 2-4.5 2.5-4.5 4.8h4.8\" stroke-width=\"1.5\"/>", "subscript": "<path d=\"M3 5l8 10M11 5L3 15\"/><path d=\"M14.5 17c0-2.5 4.5-2.5 4.5-.3 0 2-4.5 2.5-4.5 4.8h4.8\" stroke-width=\"1.5\"/>", "dim": "<circle cx=\"12\" cy=\"12\" r=\"4.2\" fill=\"currentColor\" fill-opacity=\".3\"/><path d=\"M12 3v2.2M12 18.8V21M3 12h2.2M18.8 12H21M5.6 5.6l1.6 1.6M16.8 16.8l1.6 1.6M5.6 18.4l1.6-1.6M16.8 7.2l1.6-1.6\" stroke-opacity=\".55\" stroke-dasharray=\"1.2 1.8\"/>", "changeBar": "<path d=\"M3.5 4v16\" stroke-width=\"3\"/><path d=\"M8.5 6h12M8.5 10h12M8.5 14h12M8.5 18h7\"/>", "tooltipUnderline": "<path d=\"M4 3.500h16v8.500h-6.500L10 15.500V12H4z\"/><path d=\"M4 20.500h16\" stroke-width=\"2.500\"/>", "marginMarks": "<rect x=\"8\" y=\"3\" width=\"13\" height=\"18\" rx=\"2\"/><path d=\"M12 8h5M12 12h5M12 16h3\"/><path d=\"M3.5 5v6\" stroke-width=\"2.6\"/><circle cx=\"4\" cy=\"16.5\" r=\"2\" fill=\"currentColor\"/>", "templates": "<path d=\"M6 3h9l4 4v14H6z\"/><path d=\"M15 3v4h4\"/><path d=\"M9 12h7M9 16h7M9 9h3\"/><path d=\"M3 8v12a2 2 0 0 0 2 2h10\" stroke-opacity=\".55\"/>", "codeTheme": "<path d=\"M8 7l-5 5 5 5M16 7l5 5-5 5\"/><circle cx=\"12\" cy=\"12\" r=\"3.4\" fill=\"currentColor\" fill-opacity=\".3\"/><path d=\"M12 6v2M12 16v2\" stroke-opacity=\".6\"/>", "js": "<rect x=\"3\" y=\"3\" width=\"18\" height=\"18\" rx=\"3\"/><path d=\"M10 9v5.5c0 1.5-.8 2.2-2 2.2-.9 0-1.5-.4-1.9-1.1M17.3 9.8c-.4-.5-1-.8-1.7-.8-1 0-1.7.6-1.7 1.4 0 2.1 3.6 1.1 3.6 3.2 0 .9-.8 1.6-1.9 1.6-.9 0-1.5-.3-2-1\"/>"}
def ico(name, cls):
    return ((("<svg class=\"os-ico" + ((" " + cls) if cls else "")) + "\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.7\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\">") + (ICONS[name] or ICONS.sparkle)) + "</svg>"
def esc(s):
    def _cbdikj_1(c):
        return {"&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;"}[c]
    return String("" if (s == None) else s).replace(regex("[&<>\"']", "g"), _cbdikj_1)
def lsGet(k, d):
    try:
        const v = localStorage.getItem(k)
        return d if (v is null) else v
    except Exception as e:
        return d
def lsSet(k, v):
    try:
        localStorage.setItem(k, v)
    except Exception as e:
        pass
def el(tag, cls, html):
    n = document.createElement(tag)
    if cls:
        n.className = cls
    if html != None:
        n.innerHTML = html
    return n
cfg = None
prefs = {"ribbonMin": False, "tab": "home", "dark": False, "anim": True}
controls = []
# registered ribbon controls for syncing!
commandIndex = []
# searchable commands!
savedRange = None
# the editor selection, kept while ribbon controls take focus!
syncQueued = False
menuEl = None
menuAnchor = None
def click(freq):
    try:
        if (typeof(window.playAeroClickSound)) == "function":
            window.playAeroClickSound(freq or 600, 0.05)
    except Exception as e:
        pass
def isOffice():
    return document.body.classList.contains("os-office")
def animOn():
    return prefs.anim and (not document.body.classList.contains("os-no-anim"))
def restartAnim(node, cls):
    if (not node) or (not animOn()):
        return
    node.classList.remove(cls)
    js(r"""void node.offsetWidth;""")
    node.classList.add(cls)
# ---------- Selection keeping (ribbon clicks never lose your text selection!) ----------
def editorEl():
    try:
        return cfg.editor() if (cfg and cfg.editor) else None
    except Exception as e:
        return None
def inShell(node):
    return not (not ((node and node.closest) and node.closest("#os-top, .os-menu, #os-backstage, .os-dlg-back, .nv")))
def trackSelection():
    ed = editorEl()
    sel = window.getSelection()
    if (((ed and sel) and sel.rangeCount) and ed.contains(sel.anchorNode)) and (not inShell(document.activeElement)):
        savedRange = sel.getRangeAt(0).cloneRange()
    queueSync()
def restoreSelection():
    ed = editorEl()
    if not ed:
        return False
    sel = window.getSelection()
    if ((sel and sel.rangeCount) and ed.contains(sel.anchorNode)) and (document.activeElement == ed):
        return True
    if ((not savedRange) or (not document.contains(savedRange.startContainer))) or (not ed.contains(savedRange.startContainer)):
        return False
    try:
        ed.focus({"preventScroll": True})
        sel.removeAllRanges()
        sel.addRange(savedRange)
        return True
    except Exception as e:
        return False
def run(item, ev):
    if not item:
        return
    keep = item.sel if (item.sel != undefined) else (not (not (cfg and cfg.keepSelection)))
    if keep:
        restoreSelection()
    click(item.freq)
    try:
        if item.run:
            item.run(ev and ev.currentTarget, ev)
    except Exception as err:
        console.error(err)
        toast("Something went wrong: " + err.message)
    queueSync()
# ---------- Ribbon controls ----------
def itemLabel(it):
    return it.label() if ((typeof(it.label)) == "function") else (it.label or "")
def buildButton(it):
    size = "big" if it.big else ("sm" if it.sm else "ic")
    b = el("button", ("os-rb " + size) + ((" " + it.cls) if it.cls else ""))
    b.type = "button"
    b.title = (it.title or itemLabel(it)) + (((" (" + it.kbd) + ")") if it.kbd else "")
    glyph = (((("<b class=\"os-glyph" + ((" " + it.glyphCls) if it.glyphCls else "")) + "\">") + it.glyph) + "</b>") if it.glyph else ico(it.icon)
    lab = ((("<span>" + esc(itemLabel(it)).replace(regex("\\n", "g"), "<br>")) + (" <i class=\"os-caret\">▾</i>" if (it.menu and it.big) else "")) + "</span>") if (it.big or it.sm) else ""
    b.innerHTML = (glyph + lab) + ("<i class=\"os-cbar\"></i>" if it.bar else "")
    if it.menu and (not it.run):
        def _cbdikj_2(e):
            toggleMenu(b, it.menu(b) if ((typeof(it.menu)) == "function") else it.menu, it.menuCls)
            e.stopPropagation()
        b.addEventListener("click", _cbdikj_2)
    else:
        def _cbdikj_3(e):
            run(it, e)
            restartAnim(b, "os-pop")
        b.addEventListener("click", _cbdikj_3)
    if it.menu and it.run:
        const wrap = el("div", "os-split " + size)
        const arrow = el("button", "os-split-arrow", "▾")
        arrow.type = "button"
        arrow.title = (it.title or itemLabel(it)) + " options"
        def _cbdikj_4(e):
            toggleMenu(arrow, it.menu(arrow) if ((typeof(it.menu)) == "function") else it.menu, it.menuCls)
            e.stopPropagation()
        arrow.addEventListener("click", _cbdikj_4)
        wrap.appendChild(b)
        wrap.appendChild(arrow)
        controls.push({"it": it, "el": b, "wrap": wrap})
        return wrap
    controls.push({"it": it, "el": b})
    return b
def buildSelect(it):
    wrap = el("label", "os-combo" + ((" " + it.cls) if it.cls else ""))
    wrap.title = it.title or itemLabel(it)
    s = el("select", "os-select")
    if it.width:
        s.style.width = it.width + "px"
    opts = it.options() if ((typeof(it.options)) == "function") else it.options
    def _cbdikj_5(o):
        v = o[0] if Array.isArray(o) else o
        t = o[1] if Array.isArray(o) else o
        op = document.createElement("option")
        op.value = v
        op.textContent = t
        if it.fontPreview:
            op.style.fontFamily = v
        s.appendChild(op)
    opts.forEach(_cbdikj_5)
    def _cbdikj_6():
        if cfg.keepSelection and (it.sel != False):
            restoreSelection()
        try:
            it.set(s.value)
        except Exception as e:
            console.error(e)
        queueSync()
    s.addEventListener("change", _cbdikj_6)
    wrap.appendChild(s)
    controls.push({"it": it, "el": s, "kind": "select"})
    return wrap
# Number box with real ▲/▼ spin buttons: clean rounding, min/max clamping,
# hold-to-repeat, and ↑/↓ keys while typing (no fragile native spinners)!
def stepDecimals(st):
    t = String(st)
    return 0 if (t.indexOf(".") == (-1)) else ((t.length - t.indexOf(".")) - 1)
def fmtNum(v, st):
    n = Number(v)
    if not isFinite(n):
        return ""
    return String(Number(n.toFixed(Math.max(stepDecimals(st), 2))))
def buildNumber(it):
    wrap = el("label", "os-combo os-num" + ((" " + it.cls) if it.cls else ""))
    wrap.title = it.title or itemLabel(it)
    if it.label:
        wrap.innerHTML = ("<span class=\"os-num-lab\">" + esc(itemLabel(it))) + "</span>"
    box = el("span", "os-spinbox")
    inp = el("input", "os-input")
    inp.type = "text"
    inp.inputMode = "decimal"
    inp.autocomplete = "off"
    inp.spellcheck = False
    if it.width:
        inp.style.width = it.width + "px"
    st = it.step or 1
    def _cbdikj_7(v):
        if it.min != None:
            v = Math.max(it.min, v)
        if it.max != None:
            v = Math.min(it.max, v)
        return Number(v.toFixed(Math.max(stepDecimals(st), 2)))
    clamp = _cbdikj_7
    def _cbdikj_8(v):
        if not isFinite(v):
            queueSync()
            return
        v = clamp(v)
        inp.value = fmtNum(v, st)
        if cfg.keepSelection and (it.sel != False):
            restoreSelection()
        try:
            it.set(v)
        except Exception as e:
            console.error(e)
        queueSync()
    commit = _cbdikj_8
    def _cbdikj_9(dir):
        if inp.disabled:
            return
        cur = parseFloat(inp.value)
        base = cur if isFinite(cur) else (it.min if (it.min != None) else 0)
        # Snap onto the step grid first, so 0.01 + 0.05 lands on 0.05, not 0.06!
        k = Math.round((base / st) * 1e6) / 1e6
        next = ((Math.floor(k) + 1) if (dir > 0) else (Math.ceil(k) - 1)) * st
        commit(next)
        click(680 if (dir > 0) else 560)
    bump = _cbdikj_9
    def _cbdikj_10():
        if inp.value.trim() != "":
            commit(parseFloat(inp.value))
    inp.addEventListener("change", _cbdikj_10)
    def _cbdikj_11(e):
        if e.key == "Enter":
            e.preventDefault()
            commit(parseFloat(inp.value))
            inp.blur()
            restoreSelection()
        elif (e.key == "ArrowUp") or (e.key == "ArrowDown"):
            e.preventDefault()
            bump(1 if (e.key == "ArrowUp") else (-1))
        elif e.key == "Escape":
            inp.blur()
            queueSync()
    inp.addEventListener("keydown", _cbdikj_11)
    spin = el("span", "os-spin")
    def _cbdikj_12(d):
        b = el("button", "os-spin-" + d[0], d[2])
        b.type = "button"
        b.tabIndex = -1
        b.title = ("Increase " if (d[1] > 0) else "Decrease ") + ((itemLabel(it) or it.title) or "")
        hold = None
        rep = None
        def _cbdikj_13():
            clearTimeout(hold)
            clearInterval(rep)
            hold = rep = None
        stop = _cbdikj_13
        def _cbdikj_14(e):
            e.preventDefault()
            if e.button != 0:
                return
            bump(d[1])
            stop()
            def _cbdikj_15():
                def _cbdikj_16():
                    bump(d[1])
                rep = setInterval(_cbdikj_16, 70)
            hold = setTimeout(_cbdikj_15, 380)
        b.addEventListener("mousedown", _cbdikj_14)
        b.addEventListener("mouseup", stop)
        b.addEventListener("mouseleave", stop)
        def _cbdikj_17(e):
            e.preventDefault()
            e.stopPropagation()
        b.addEventListener("click", _cbdikj_17)
        spin.appendChild(b)
    [["up", 1, "▲"], ["down", -1, "▼"]].forEach(_cbdikj_12)
    box.appendChild(inp)
    box.appendChild(spin)
    wrap.appendChild(box)
    if it.unit:
        wrap.appendChild(el("span", "os-num-unit", esc(it.unit)))
    controls.push({"it": it, "el": inp, "kind": "number", "wrap": wrap})
    return wrap
def buildCheck(it):
    lab = el("label", "os-check")
    lab.title = it.title or itemLabel(it)
    cb = el("input")
    cb.type = "checkbox"
    def _cbdikj_18():
        click()
        try:
            it.set(cb.checked)
        except Exception as e:
            console.error(e)
        queueSync()
    cb.addEventListener("change", _cbdikj_18)
    lab.appendChild(cb)
    lab.appendChild(el("span", None, esc(itemLabel(it))))
    controls.push({"it": it, "el": cb, "kind": "check"})
    return lab
def buildGallery(it):
    g = el("div", "os-gallery" + ((" " + it.cls) if it.cls else ""))
    list = el("div", "os-gal-list")
    g.appendChild(list)
    def _cbdikj_19():
        items = it.items() if ((typeof(it.items)) == "function") else it.items
        list.innerHTML = ""
        def _cbdikj_20(gi):
            b = el("button", "os-gal-item" + ((" " + gi.cls) if gi.cls else ""))
            b.type = "button"
            b.title = gi.title or gi.label
            b.innerHTML = (((gi.preview or "") + "<span>") + esc(gi.label)) + "</span>"
            def _cbdikj_21(e):
                run(gi, e)
                restartAnim(b, "os-pop")
            b.addEventListener("click", _cbdikj_21)
            b._gi = gi
            list.appendChild(b)
        items.forEach(_cbdikj_20)
    render = _cbdikj_19
    render()
    if it.menu:
        const more = el("button", "os-gal-more", ico("chevDown"))
        more.type = "button"
        more.title = "More"
        def _cbdikj_22(e):
            toggleMenu(more, it.menu(more) if ((typeof(it.menu)) == "function") else it.menu, it.menuCls)
            e.stopPropagation()
        more.addEventListener("click", _cbdikj_22)
        g.appendChild(more)
    controls.push({"it": it, "el": g, "kind": "gallery", "render": render, "list": list})
    return g
def buildItem(it):
    if it.sep:
        return el("span", "os-rsep")
    if it.stack:
        const s = el("div", "os-stack")
        def _cbdikj_23(x):
            s.appendChild(buildItem(x))
        it.stack.forEach(_cbdikj_23)
        return s
    if it.rows:
        const c = el("div", "os-rows")
        def _cbdikj_24(row):
            r = el("div", "os-row")
            def _cbdikj_25(x):
                r.appendChild(buildItem(x))
            row.forEach(_cbdikj_25)
            c.appendChild(r)
        it.rows.forEach(_cbdikj_24)
        return c
    if it.select:
        return buildSelect(it)
    if it.number:
        return buildNumber(it)
    if it.check:
        return buildCheck(it)
    if it.gallery:
        return buildGallery(it)
    if it.custom:
        const c = el("div", "os-custom")
        it.custom(c)
        if it.sync:
            controls.push({"it": it, "el": c, "kind": "custom"})
        return c
    return buildButton(it)
def indexCommands(items, tabLabel):
    def _cbdikj_26(it):
        if not it:
            return
        if it.stack:
            return indexCommands(it.stack, tabLabel)
        if it.rows:
            def _cbdikj_27(r):
                indexCommands(r, tabLabel)
            return it.rows.forEach(_cbdikj_27)
        if it.run and (it.label or it.title):
            commandIndex.push({"label": it.title or itemLabel(it), "icon": it.icon, "where": tabLabel, "it": it})
        if it.gallery and (not it.noIndex):
            const items2 = it.items() if ((typeof(it.items)) == "function") else it.items
            def _cbdikj_28(gi):
                if gi.run:
                    commandIndex.push({"label": gi.title or gi.label, "icon": it.icon or "sparkle", "where": tabLabel, "it": gi})
            items2.forEach(_cbdikj_28)
    items.forEach(_cbdikj_26)
def buildRibbon():
    ribbon = document.getElementById("os-ribbon")
    tabs = document.getElementById("os-tabs")
    ribbon.innerHTML = ""
    def _cbdikj_29(t):
        t.remove()
    tabs.querySelectorAll(".os-tab:not(.os-file)").forEach(_cbdikj_29)
    controls = []
    commandIndex = []
    ink = document.getElementById("os-ink")
    def _cbdikj_30(tab):
        tb = el("button", "os-tab" + (" os-ctx" if tab.contextual else ""), esc(tab.label))
        tb.type = "button"
        tb.dataset.tab = tab.id
        tb.setAttribute("role", "tab")
        tabs.insertBefore(tb, ink)
        panel = el("div", "os-panel")
        panel.dataset.panel = tab.id
        def _cbdikj_31(gr):
            g = el("div", "os-group" + ((" " + gr.cls) if gr.cls else ""))
            body = el("div", "os-gbody")
            def _cbdikj_32(it):
                body.appendChild(buildItem(it))
            gr.items.forEach(_cbdikj_32)
            g.appendChild(body)
            if gr.label:
                g.appendChild(el("div", "os-glabel", esc(gr.label)))
            panel.appendChild(g)
            indexCommands(gr.items, tab.label)
        tab.groups.forEach(_cbdikj_31)
        ribbon.appendChild(panel)
        if tab.contextual:
            controls.push({"it": {"visible": tab.visible}, "el": tb, "kind": "tab", "tabId": tab.id})
    cfg.tabs.forEach(_cbdikj_30)
    def _cbdikj_33(t):
        return (t.id == prefs.tab) and (not t.contextual)
    showTab(prefs.tab if cfg.tabs.some(_cbdikj_33) else cfg.tabs[0].id, True)
def showTab(id, silent):
    tabs = document.getElementById("os-tabs")
    t = tabs.querySelector((".os-tab[data-tab=\"" + id) + "\"]")
    if not t:
        return
    def _cbdikj_34(x):
        x.classList.toggle("on", x == t)
    tabs.querySelectorAll(".os-tab").forEach(_cbdikj_34)
    def _cbdikj_35(p):
        on = p.dataset.panel == id
        p.classList.toggle("on", on)
        if on and (not silent):
            restartAnim(p, "os-panel-in")
    document.querySelectorAll("#os-ribbon .os-panel").forEach(_cbdikj_35)
    def _cbdikj_36(x):
        return x.id == id
    tab = cfg.tabs.find(_cbdikj_36)
    if tab and (not tab.contextual):
        prefs.tab = id
        savePrefs()
    if prefs.ribbonMin and (not silent):
        document.body.classList.add("os-ribbon-peek")
    moveInk()
    queueSync()
def moveInk():
    tabs = document.getElementById("os-tabs")
    ink = document.getElementById("os-ink")
    if (not tabs) or (not ink):
        return
    t = tabs.querySelector(".os-tab.on")
    if (not t) or (not t.offsetWidth):
        ink.style.width = "0px"
        return
    ink.style.left = (t.offsetLeft + 10) + "px"
    ink.style.width = Math.max(10, t.offsetWidth - 20) + "px"
def queueSync():
    if syncQueued:
        return
    syncQueued = True
    def _cbdikj_37():
        syncQueued = False
        sync()
    requestAnimationFrame(_cbdikj_37)
def sync():
    if (not cfg) or (not isOffice()):
        return
    def _cbdikj_38(c):
        it = c.it
        try:
            if c.kind == "tab":
                const vis = (not (not it.visible())) if it.visible else True
                if c.el.hidden == vis:
                    c.el.hidden = not vis
                    if vis:
                        restartAnim(c.el, "os-ctx-in")
                    elif c.el.classList.contains("on"):
                        showTab(prefs.tab, True)
                    moveInk()
                return
            if it.disabled:
                const d = not (not it.disabled())
                if c.el.disabled != d:
                    c.el.disabled = d
            if c.kind == "select":
                if (document.activeElement != c.el) and it.get:
                    const v = it.get()
                    if (v != None) and (c.el.value != String(v)):
                        def _cbdikj_39(o):
                            return o.value == String(v)
                        if not [].some.call(c.el.options, _cbdikj_39):
                            const op = document.createElement("option")
                            op.value = v
                            op.textContent = v
                            c.el.appendChild(op)
                        c.el.value = v
            elif c.kind == "number":
                if (document.activeElement != c.el) and it.get:
                    const v = it.get()
                    const t = "" if (v == None) else fmtNum(v, it.step or 1)
                    if c.el.value != t:
                        c.el.value = t
                c.wrap.classList.toggle("os-disabled", not (not c.el.disabled))
                def _cbdikj_40(b):
                    b.disabled = c.el.disabled
                c.wrap.querySelectorAll(".os-spin button").forEach(_cbdikj_40)
            elif c.kind == "check":
                if it.get:
                    c.el.checked = not (not it.get())
            elif c.kind == "gallery":
                if it.refresh and it.refresh():
                    c.render()
                def _cbdikj_41(b):
                    b.classList.toggle("on", not (not (b._gi.active and b._gi.active())))
                [].forEach.call(c.list.children, _cbdikj_41)
            elif c.kind == "custom":
                it.sync(c.el)
            else:
                if it.checked:
                    c.el.classList.toggle("on", not (not it.checked()))
                if it.bar:
                    const col = it.bar()
                    const bar = c.el.querySelector(".os-cbar")
                    if bar:
                        bar.style.background = col or "transparent"
                if ((typeof(it.label)) == "function") and (it.big or it.sm):
                    const sp = c.el.querySelector("span")
                    const want = esc(itemLabel(it)).replace(regex("\\n", "g"), "<br>") + (" <i class=\"os-caret\">▾</i>" if (it.menu and it.big) else "")
                    if sp and (sp.innerHTML != want):
                        sp.innerHTML = want
        except Exception as e:
            pass
    controls.forEach(_cbdikj_38)
    updateTitle()
    updateStatus()
# ---------- Menus ----------
def closeMenu():
    if not menuEl:
        return
    m = menuEl
    menuEl = None
    if menuAnchor:
        menuAnchor.classList.remove("os-menu-on")
    menuAnchor = None
    if animOn():
        m.classList.add("os-closing")
        def _cbdikj_42():
            m.remove()
        setTimeout(_cbdikj_42, 110)
    else:
        m.remove()
def toggleMenu(anchor, items, cls):
    if menuEl and (menuAnchor == anchor):
        closeMenu()
        return
    openMenu(anchor, items, {"cls": cls})
def openMenu(anchor, items, opts):
    opts = opts or {}
    closeMenu()
    if not items:
        return None
    click(540)
    m = el("div", "os-menu" + ((" " + opts.cls) if opts.cls else ""))
    m.setAttribute("role", "menu")
    buttons = []
    def _cbdikj_43(mi):
        if not mi:
            return
        if mi.sep:
            m.appendChild(el("div", "os-msep"))
            return
        if mi.header:
            m.appendChild(el("div", "os-mhead", esc(mi.header)))
            return
        if mi.node:
            m.appendChild(mi.node)
            return
        if mi.swatches:
            const grid = el("div", "os-swatches" + ((" " + mi.cls) if mi.cls else ""))
            if mi.cols:
                grid.style.gridTemplateColumns = ("repeat(" + mi.cols) + ", 1fr)"
            def _cbdikj_44(sw):
                const b = el("button", "os-swatch" + ((" " + sw.cls) if sw.cls else ""), sw.html or "")
                b.type = "button"
                b.title = sw.title or ""
                if sw.color:
                    b.style.background = sw.color
                def _cbdikj_45(e):
                    closeMenu()
                    run(sw, e)
                b.addEventListener("click", _cbdikj_45)
                grid.appendChild(b)
            mi.swatches.forEach(_cbdikj_44)
            m.appendChild(grid)
            return
        b = el("button", ("os-mitem" + (" checked" if mi.checked else "")) + ((" " + mi.cls) if mi.cls else ""))
        b.type = "button"
        b.setAttribute("role", "menuitem")
        b.innerHTML = (((((((("<span class=\"os-mico\">" + (ico("check") if mi.checked else (ico(mi.icon) if mi.icon else ((("<i class=\"os-mdot\" style=\"background:" + esc(mi.dot)) + "\"></i>") if mi.dot else "")))) + "</span>") + "<span class=\"os-mlabel\"") + (((" style=\"" + esc(mi.style)) + "\"") if mi.style else "")) + ">") + esc(mi.label)) + ((("<small>" + esc(mi.hint)) + "</small>") if mi.hint else "")) + "</span>") + ((("<span class=\"os-mkbd\">" + esc(mi.kbd)) + "</span>") if mi.kbd else "")
        if mi.disabled:
            b.disabled = True
        def _cbdikj_46(e):
            closeMenu()
            run(mi, e)
        b.addEventListener("click", _cbdikj_46)
        m.appendChild(b)
        buttons.push(b)
    items.forEach(_cbdikj_43)
    document.body.appendChild(m)
    if opts.x != None:
        placeAt(m, opts.x, opts.y)
    else:
        placeUnder(m, anchor)
    restartAnim(m, "os-pop-in")
    menuEl = m
    menuAnchor = anchor or None
    if anchor:
        anchor.classList.add("os-menu-on")
    idx = -1
    def _cbdikj_47(e):
        if (e.key == "ArrowDown") or (e.key == "ArrowUp"):
            e.preventDefault()
            idx = ((idx + (1 if (e.key == "ArrowDown") else (-1))) + buttons.length) % buttons.length
            buttons[idx].focus()
    m.addEventListener("keydown", _cbdikj_47)
    return m
def placeUnder(m, anchor):
    r = anchor.getBoundingClientRect() if anchor else {"left": 100, "bottom": 100, "top": 100}
    mw = m.offsetWidth
    mh = m.offsetHeight
    x = r.left
    y = r.bottom + 3
    if (x + mw) > (window.innerWidth - 6):
        x = Math.max(6, (window.innerWidth - mw) - 6)
    if (y + mh) > (window.innerHeight - 6):
        y = Math.max(6, (r.top - mh) - 3)
    m.style.left = x + "px"
    m.style.top = y + "px"
def placeAt(m, x, y):
    mw = m.offsetWidth
    mh = m.offsetHeight
    if (x + mw) > (window.innerWidth - 6):
        x = Math.max(6, (window.innerWidth - mw) - 6)
    if (y + mh) > (window.innerHeight - 6):
        y = Math.max(6, y - mh)
    m.style.left = x + "px"
    m.style.top = y + "px"
# ---------- Toast + dialogs ----------
toastTimer = None
def toast(msg):
    t = document.getElementById("os-toast")
    if not t:
        return
    t.textContent = msg
    t.classList.add("show")
    clearTimeout(toastTimer)
    def _cbdikj_48():
        t.classList.remove("show")
    toastTimer = setTimeout(_cbdikj_48, 2400)
def dialog(title, bodyNode, buttons, opts):
    opts = opts or {}
    def _cbdikj_49(resolve):
        back = el("div", "os-dlg-back")
        d = el("div", "os-dlg" + ((" " + opts.cls) if opts.cls else ""))
        d.setAttribute("role", "dialog")
        d.innerHTML = ((("<div class=\"os-dlg-head\"><span>" + esc(title)) + "</span><button type=\"button\" class=\"os-dlg-x\" title=\"Close\">") + ico("x")) + "</button></div>"
        body = el("div", "os-dlg-body")
        if (typeof(bodyNode)) == "string":
            body.innerHTML = bodyNode
        elif bodyNode:
            body.appendChild(bodyNode)
        d.appendChild(body)
        foot = el("div", "os-dlg-foot")
        def _cbdikj_50(v):
            back.classList.add("os-closing")
            def _cbdikj_51():
                back.remove()
            setTimeout(_cbdikj_51, 150)
            document.removeEventListener("keydown", onKey, True)
            resolve(v)
        done = _cbdikj_50
        def _cbdikj_52(bt):
            b = el("button", ("os-dlg-btn" + (" primary" if bt.primary else "")) + (" danger" if bt.danger else ""), esc(bt.label))
            b.type = "button"
            def _cbdikj_53():
                if bt.keep:
                    bt.value(body)
                    return
                done(bt.value(body) if ((typeof(bt.value)) == "function") else bt.value)
            b.addEventListener("click", _cbdikj_53)
            foot.appendChild(b)
        (buttons or [{"label": "OK", "value": True, "primary": True}]).forEach(_cbdikj_52)
        d.appendChild(foot)
        back.appendChild(d)
        document.body.appendChild(back)
        def _cbdikj_54():
            done(None)
        d.querySelector(".os-dlg-x").addEventListener("click", _cbdikj_54)
        def _cbdikj_55(e):
            if e.target == back:
                done(None)
        back.addEventListener("mousedown", _cbdikj_55)
        def _cbdikj_56(e):
            if e.key == "Escape":
                e.preventDefault()
                e.stopPropagation()
                done(None)
            elif (e.key == "Enter") and (not (e.target and (e.target.tagName == "TEXTAREA"))):
                const p = foot.querySelector(".primary")
                if p:
                    e.preventDefault()
                    p.click()
        onKey = _cbdikj_56
        document.addEventListener("keydown", onKey, True)
        def _cbdikj_57():
            f = body.querySelector("input, select, textarea") or foot.querySelector(".primary")
            if f:
                f.focus()
                if f.select:
                    f.select()
        setTimeout(_cbdikj_57, 30)
    return new Promise(_cbdikj_49)
def prompt(title, label, value, okLabel):
    wrap = el("div")
    wrap.innerHTML = ("<label class=\"os-field\"><span>" + esc(label)) + "</span><input class=\"os-dlg-input\" spellcheck=\"false\"></label>"
    wrap.querySelector("input").value = value or ""
    def _cbdikj_58(b):
        return b.querySelector("input").value
    return dialog(title, wrap, [{"label": "Cancel", "value": None}, {"label": okLabel or "OK", "primary": True, "value": _cbdikj_58}])
def confirmBox(title, text, okLabel, danger):
    return dialog(title, ("<p class=\"os-dlg-text\">" + esc(text)) + "</p>", [{"label": "Cancel", "value": False}, {"label": okLabel or "OK", "value": True, "primary": True, "danger": not (not danger)}])
# ---------- Title + status ----------
def updateTitle():
    inp = document.getElementById("os-docname")
    if ((not inp) or (document.activeElement == inp)) or (not cfg.title):
        return
    t = cfg.title() or "Untitled"
    if inp.value != t:
        inp.value = t
    inp.size = Math.max(6, Math.min(40, t.length + 1))
def flashSaved(text):
    s = document.getElementById("os-saved")
    if not s:
        return
    s.textContent = text or "Saved"
    restartAnim(s, "blip")
def updateStatus():
    if (not cfg) or (not cfg.status):
        return
    l = document.getElementById("os-status-l")
    if not l:
        return
    parts = []
    try:
        parts = cfg.status() or []
    except Exception as e:
        pass
    def _cbdikj_59(p, i):
        return ((("<span class=\"os-st" + (" os-st-chip" if (i == 0) else "")) + "\">") + p) + "</span>"
    html = parts.map(_cbdikj_59).join("")
    if l._html != html:
        l._html = html
        l.innerHTML = html
    views = document.getElementById("os-views")
    if views and cfg.views:
        def _cbdikj_60(b, i):
            v = cfg.views[i]
            if v and v.active:
                b.classList.toggle("on", not (not v.active()))
        [].forEach.call(views.children, _cbdikj_60)
    z = cfg.zoom
    if z:
        const pct = Math.round(z.get() * 100)
        const sl = document.getElementById("os-zoom")
        const lab = document.getElementById("os-zoom-lab")
        if sl and (document.activeElement != sl):
            sl.value = pct
        if lab:
            lab.textContent = pct + "%"
# ---------- Backstage (File) ----------
def openBackstage(page):
    closeMenu()
    bs = document.getElementById("os-backstage")
    bs.hidden = False
    restartAnim(bs, "os-bs-in")
    showBackstagePage((page or (cfg.backstage[0] and cfg.backstage[0].id)) or "settings")
def closeBackstage():
    bs = document.getElementById("os-backstage")
    if bs.hidden:
        return
    if animOn():
        bs.classList.add("os-bs-out")
        def _cbdikj_61():
            bs.hidden = True
            bs.classList.remove("os-bs-out")
        setTimeout(_cbdikj_61, 190)
    else:
        bs.hidden = True
    if cfg.keepSelection:
        setTimeout(restoreSelection, 200)
def backstagePages():
    return cfg.backstage.concat([{"id": "settings", "label": "Settings", "icon": "gear", "bottom": True, "render": renderSettings}])
def buildBackstage():
    bs = document.getElementById("os-backstage")
    nav = bs.querySelector(".os-bs-nav")
    nav.innerHTML = ("<button type=\"button\" class=\"os-bs-back\" data-bs=\"close\">" + ico("chevLeft")) + "<span>Back</span></button>"
    addedGrow = False
    def _cbdikj_62(p):
        if p.bottom and (not addedGrow):
            nav.appendChild(el("span", "os-grow"))
            addedGrow = True
        b = el("button", None, ((ico(p.icon) + "<span>") + esc(p.label)) + "</span>")
        b.type = "button"
        b.dataset.bs = p.id
        nav.appendChild(b)
    backstagePages().forEach(_cbdikj_62)
    def _cbdikj_63(e):
        b = e.target.closest("[data-bs]")
        if not b:
            return
        click(560)
        if b.dataset.bs == "close":
            closeBackstage()
        else:
            def _cbdikj_64(x):
                return x.id == b.dataset.bs
            const p = backstagePages().find(_cbdikj_64)
            if p and p.action:
                closeBackstage()
                p.action()
            else:
                showBackstagePage(b.dataset.bs)
    nav.addEventListener("click", _cbdikj_63)
    def _cbdikj_65(e):
        if e.key == "Escape":
            e.preventDefault()
            closeBackstage()
    bs.addEventListener("keydown", _cbdikj_65)
def showBackstagePage(id):
    bs = document.getElementById("os-backstage")
    def _cbdikj_66(b):
        b.classList.toggle("on", b.dataset.bs == id)
    bs.querySelectorAll(".os-bs-nav [data-bs]").forEach(_cbdikj_66)
    body = bs.querySelector(".os-bs-body")
    def _cbdikj_67(x):
        return x.id == id
    p = backstagePages().find(_cbdikj_67)
    body.innerHTML = ""
    if p and p.render:
        p.render(body, api)
    restartAnim(body, "os-panel-in")
    f = bs.querySelector((".os-bs-nav [data-bs=\"" + id) + "\"]")
    if f:
        f.focus({"preventScroll": True})
# Big clickable cards for File pages!
def bsCards(cards):
    box = el("div", "os-bs-cards")
    def _cbdikj_68(c):
        b = el("button", "os-bs-card" + ((" " + c.cls) if c.cls else ""), ((((c.preview or ico(c.icon or "file")) + "<b>") + esc(c.label)) + "</b>") + ((("<span>" + esc(c.hint)) + "</span>") if c.hint else ""))
        b.type = "button"
        def _cbdikj_69(e):
            if not c.stay:
                closeBackstage()
            run(c, e)
        b.addEventListener("click", _cbdikj_69)
        box.appendChild(b)
    cards.forEach(_cbdikj_68)
    return box
# ---------- Layout switching + Settings ----------
def layoutKey():
    return cfg.key + "_layout"
def prefsKey():
    return cfg.key + "_office_prefs"
CALM_LAYOUTS = ["twilight", "graphite", "dawn"]
# quiet layouts built on Nova
def currentLayout():
    # a New-style phone page always opens in the New style (its Classic is a separate page)
    if document.documentElement.hasAttribute("data-os-classic-url"):
        return "office"
    saved = lsGet(layoutKey(), "twilight")
    if saved == "nova":
        return "nova" if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else "office"
    if CALM_LAYOUTS.indexOf(saved) >= 0:
        return saved if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else "office"
    return saved if ((saved == "classic") or (saved == "pool")) else "office"
def applyLayout(l):
    b = document.body
    # Poolside is an Office-style layout too (the app's own office page layout stays), with its own chrome on top
    b.classList.toggle("os-office", l != "classic")
    b.classList.toggle("os-classic", l == "classic")
    b.classList.toggle("os-pool", l == "pool")
    b.classList.toggle("os-nova", l == "nova")
    b.classList.toggle("os-tw", CALM_LAYOUTS.indexOf(l) >= 0)
    # Twilight, Graphite and Dawn: their own layout (nova.js draws it)
    def _cbdikj_70(c):
        b.classList.toggle("tw-" + c, l == c)
    CALM_LAYOUTS.forEach(_cbdikj_70)
    # Nova is an Office-style layout too: the page and panes stay, and Nova draws its own chrome (nova.js)
    try:
        window.dispatchEvent(new CustomEvent("os-layout", {"detail": l}))
    except Exception as e:
        pass
    if (l == "pool") and (not document.getElementById("os-bubbles")):
        const bub = document.createElement("div")
        bub.id = "os-bubbles"
        bub.setAttribute("aria-hidden", "true")
        bub.innerHTML = "<i></i><i></i><i></i><i></i><i></i><i></i>"
        document.body.insertBefore(bub, document.body.firstChild)
    b.classList.toggle("os-dark", not (not prefs.dark))
    b.classList.toggle("os-no-anim", not prefs.anim)
    b.classList.toggle("os-ribbon-min", not (not prefs.ribbonMin))
    if l != "classic":
        def _cbdikj_71():
            moveInk()
            sync()
        requestAnimationFrame(_cbdikj_71)
def setLayout(l):
    l = l if (((l == "classic") or (l == "pool")) or (((((l == "nova") or (CALM_LAYOUTS.indexOf(l) >= 0)) and cfg.nova) and window.WriteoutNova) and (not document.body.classList.contains("os-phone")))) else "office"
    # a phone page whose Classic style is a separate mobile app (Writeout and Bitbook): Classic goes there
    classicUrl = document.documentElement.getAttribute("data-os-classic-url")
    if (l == "classic") and classicUrl:
        try:
            localStorage.setItem("radii-mobile-style-" + cfg.key, "classic")
        except Exception as e:
            pass
        location.href = classicUrl
        return
    if (((currentLayout() == l) and document.body.classList.contains("os-classic" if (l == "classic") else "os-office")) and (document.body.classList.contains("os-pool") == (l == "pool"))) and (document.body.classList.contains("os-nova") == (l == "nova")):
        toast(((("Already in the " + l.charAt(0).toUpperCase()) + l.slice(1)) + " layout!") if (CALM_LAYOUTS.indexOf(l) >= 0) else ("Already in the Nova layout!" if (l == "nova") else ((("Already in the " + cfg.officeName) + " layout!") if (l == "office") else ("Already in the Poolside layout!" if (l == "pool") else (("Already in " + cfg.app) + " Classic!")))))
        syncLayoutCards()
        return
    lsSet(layoutKey(), l)
    def _cbdikj_72():
        closeMenu()
        bs = document.getElementById("os-backstage")
        if bs:
            bs.hidden = True
        applyLayout(l)
        syncLayoutCards()
        try:
            if cfg.onLayout:
                cfg.onLayout(l)
        except Exception as e:
            console.error(e)
        window.dispatchEvent(new Event("resize"))
        toast(((l.charAt(0).toUpperCase() + l.slice(1)) + " layout: a floating pill with your tabs, a tray of tools that slides down under it, and the whole window for the page!") if (CALM_LAYOUTS.indexOf(l) >= 0) else ("Nova layout: a tool dock, floating panels and a format capsule over the page!" if (l == "nova") else ("Poolside layout: a waterline on top and the tools on the pool deck!" if (l == "pool") else ((cfg.officeName + " layout: ribbon, tabs and a status bar!") if (l == "office") else (cfg.classicToast or (cfg.app + " Classic: the original glassy layout!"))))))
    swap = _cbdikj_72
    if not animOn():
        swap()
        return
    cur = el("div", "os-curtain", ("<img src=\"" + esc(cfg.icon)) + "\" alt=\"\">")
    document.body.appendChild(cur)
    def _cbdikj_73():
        cur.classList.add("in")
    requestAnimationFrame(_cbdikj_73)
    def _cbdikj_74():
        swap()
        cur.classList.remove("in")
        cur.classList.add("out")
        def _cbdikj_75():
            cur.remove()
        setTimeout(_cbdikj_75, 420)
    setTimeout(_cbdikj_74, 230)
def thumbHTML(kind):
    k = cfg.kind or "word"
    inner = "<i class=\"lt-strip\"></i><i class=\"lt-slide\"></i>" if (k == "ppt") else ("<i class=\"lt-list\"></i><i class=\"lt-note\"></i>" if (k == "onenote") else "<i class=\"lt-page\"></i>")
    return ((((("<div class=\"os-lay-thumb os-lt-" + kind) + " os-lt-") + k) + "\"><i class=\"lt-bar\"></i><i class=\"lt-side\"></i>") + inner) + "<i class=\"lt-orb\"></i></div>"
# Two cards: the Office layout and the original Classic layout!
def layoutCards():
    box = el("div", "os-lay-cards")
    def _cbdikj_76(c):
        b = el("button", "os-lay-card", ((((thumbHTML(c.id) + "<b>") + esc(c.name)) + "</b><span>") + esc(c.hint)) + "</span>")
        b.type = "button"
        b.dataset.layout = c.id
        def _cbdikj_77():
            click(620)
            setLayout(c.id)
        b.addEventListener("click", _cbdikj_77)
        box.appendChild(b)
    [{"id": "office", "name": cfg.officeName, "hint": cfg.officeHint or (("A ribbon, tabs and a status bar, like " + cfg.officeName) + "!")}, {"id": "pool", "name": "Poolside", "hint": "A waterline across the top, and every tool on a pool deck at the right, with numbered lanes for tabs!"}, {"id": "classic", "name": cfg.app + " Classic", "hint": cfg.classicHint or (("The original " + cfg.app) + ": glass sidebars, gel buttons and floating orbs!")}].concat([{"id": "nova", "name": "Nova", "hint": "A slim tool dock, flat soft buttons, floating panels and a format capsule over the page. Made for writing!"}] if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else []).concat([{"id": "twilight", "name": "Twilight", "hint": "Calm and dark: soft dusk blues, thin outlines and one quiet accent!"}, {"id": "graphite", "name": "Graphite", "hint": "Calm and dark: neutral grays with a warm accent!"}, {"id": "dawn", "name": "Dawn", "hint": "Calm and light: warm paper tones and a muted teal!"}] if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else []).forEach(_cbdikj_76)
    setTimeout(syncLayoutCards, 0)
    return box
def syncLayoutCards():
    l = currentLayout()
    def _cbdikj_78(b):
        b.classList.toggle("on", b.dataset.layout == l)
    document.querySelectorAll(".os-lay-card").forEach(_cbdikj_78)
def optRow(label, hint, get, set):
    lab = el("label", "os-opt")
    cb = el("input")
    cb.type = "checkbox"
    cb.checked = not (not get())
    def _cbdikj_79():
        click()
        set(cb.checked)
    cb.addEventListener("change", _cbdikj_79)
    lab.appendChild(cb)
    lab.appendChild(el("span", None, (("<b>" + esc(label)) + "</b>") + ((("<em>" + esc(hint)) + "</em>") if hint else "")))
    return lab
def renderSettings(body):
    body.appendChild(el("h1", None, "Settings"))
    body.appendChild(el("h2", "first", "Layout"))
    body.appendChild(layoutCards())
    if cfg.settings:
        cfg.settings(body, api)
    body.appendChild(el("h2", None, "Ribbon"))
    opts = el("div", "os-opts")
    def _cbdikj_80():
        return prefs.dark
    def _cbdikj_81(v):
        prefs.dark = v
        savePrefs()
        applyLayout(currentLayout())
    opts.appendChild(optRow("Dark ribbon", "A dark title bar, ribbon and status bar!", _cbdikj_80, _cbdikj_81))
    def _cbdikj_82():
        return prefs.anim
    def _cbdikj_83(v):
        prefs.anim = v
        savePrefs()
        applyLayout(currentLayout())
    opts.appendChild(optRow("Ribbon animations", "Sliding tab ink, popping menus and the layout swap curtain!", _cbdikj_82, _cbdikj_83))
    def _cbdikj_84():
        return RadiiSfx.enabled() if window.RadiiSfx else True
    def _cbdikj_85(v):
        if window.RadiiSfx:
            RadiiSfx.set(v)
    opts.appendChild(optRow("Interface sounds", "Soft clicks, swooshes and chimes, like Phosphor! (On by default)", _cbdikj_84, _cbdikj_85))
    def _cbdikj_86():
        return prefs.ribbonMin
    def _cbdikj_87(v):
        prefs.ribbonMin = v
        savePrefs()
        applyLayout(currentLayout())
    opts.appendChild(optRow("Collapse the ribbon", "Show just the tabs until you click one!", _cbdikj_86, _cbdikj_87))
    body.appendChild(opts)
def savePrefs():
    lsSet(prefsKey(), JSON.stringify(prefs))
# ---------- Command search ----------
# every hit for a query (what the top search box shows): tools, File pages, settings and the app's own extras; "temp:name" asks the app for templates
def searchHits(q, limit):
    extra = (cfg.searchExtra(q) if cfg.searchExtra else []) or []
    if regex("^temp:", "").test(q):
        return extra.slice(0, limit)
    def _cbdikj_88(p):
        def _cbdikj_89():
            if p.action:
                p.action()
            else:
                openBackstage(p.id)
        return {"label": p.label, "icon": p.icon, "where": "File", "it": {"run": _cbdikj_89}}
    pages = backstagePages().map(_cbdikj_88)
    def _cbdikj_90():
        setLayout("classic")
    def _cbdikj_91():
        setLayout("pool")
    all = commandIndex.concat(pages, [{"label": ("Switch to " + cfg.app) + " Classic layout", "icon": "layout", "where": "Settings", "it": {"run": _cbdikj_90}}, {"label": "Switch to the Poolside layout", "icon": "layout", "where": "Settings", "it": {"run": _cbdikj_91}}])
    def _cbdikj_92(c):
        return (c.label.toLowerCase().indexOf(q) != (-1)) or ((c.where or "").toLowerCase() == q)
    return extra.concat(all.filter(_cbdikj_92)).slice(0, limit)
# ---------- the ⌘K palette: a box in the middle of the page with the results below it, like Waterflow's quick switcher ----------
palEl = None
def openPalette():
    if (document.body.classList.contains("os-nova") and window.WriteoutNova) and window.WriteoutNova.openPalette:
        window.WriteoutNova.openPalette()
        return
    if palEl:
        palEl.querySelector("input").focus()
        return
    if not document.getElementById("os-pal-css"):
        const st = el("style")
        st.id = "os-pal-css"
        st.textContent = (((((".os-pal-back{position:fixed;inset:0;z-index:2147483100;display:grid;place-items:start center;padding:14vh 12px 12px;background:rgba(5,30,55,.38);-webkit-backdrop-filter:blur(4px);backdrop-filter:blur(4px)}" + ".os-pal{width:min(600px,100%);overflow:hidden;border-radius:16px;background:var(--os-menu,#fff);color:var(--os-text,#1f2937);border:1px solid var(--os-menu-line,rgba(0,0,0,.15));box-shadow:0 24px 70px rgba(0,0,0,.4);font:14px/1.4 system-ui,-apple-system,\"Segoe UI\",sans-serif}") + ".os-pal-in{display:flex;align-items:center;gap:10px;padding:0 16px;border-bottom:1px solid var(--os-menu-line,rgba(0,0,0,.12))}.os-pal-in svg{width:18px;height:18px;flex:none;opacity:.6}") + ".os-pal input{flex:1;min-width:0;border:0;background:none;color:inherit;padding:15px 0;font-size:17px;outline:none}") + ".os-pal-list{max-height:48vh;overflow:auto;padding:6px}.os-pal-row{display:flex;align-items:center;gap:10px;width:100%;padding:8px 12px;border:0;border-radius:10px;background:none;color:inherit;text-align:left;font:inherit;cursor:pointer}") + ".os-pal-row svg{width:18px;height:18px;flex:none;opacity:.75}.os-pal-row small{margin-left:auto;opacity:.65;font-size:11px;white-space:nowrap}.os-pal-row.on{background:var(--os-hover,#e6f0fa);box-shadow:inset 0 0 0 2px var(--os-accent,#2b7de9)}") + ".os-pal-hint{padding:8px 16px 10px;font-size:12px;opacity:.65;border-top:1px solid var(--os-menu-line,rgba(0,0,0,.12))}.os-pal-none{padding:14px;text-align:center;opacity:.7}"
        document.head.appendChild(st)
    back = el("div", "os-pal-back")
    back.innerHTML = ("<div class=\"os-pal\" role=\"dialog\" aria-label=\"Search for tools and help\"><div class=\"os-pal-in\">" + ico("search")) + "<input type=\"text\" placeholder=\"Search for tools and help (temp:name finds templates)\" spellcheck=\"false\" autocomplete=\"off\" aria-label=\"Search\"></div><div class=\"os-pal-list\" role=\"listbox\"></div><div class=\"os-pal-hint\">Up and down to choose, Enter to run, Esc to close</div></div>"
    document.body.appendChild(back)
    palEl = back
    inp = back.querySelector("input")
    list = back.querySelector(".os-pal-list")
    hits = []
    sel = 0
    def _cbdikj_93():
        back.remove()
        palEl = None
        restoreSelection()
    close = _cbdikj_93
    def _cbdikj_94():
        q = inp.value.trim().toLowerCase()
        hits = searchHits(q, 40) if q else commandIndex.slice(0, 8)
        sel = Math.min(sel, Math.max(0, hits.length - 1))
        def _cbdikj_95(h, i):
            return ((((((((("<button type=\"button\" class=\"os-pal-row" + (" on" if (i == sel) else "")) + "\" role=\"option\" data-i=\"") + i) + "\">") + ico(h.icon)) + "<span>") + esc(h.label)) + "</span><small>") + esc(h.where or "")) + "</small></button>"
        list.innerHTML = hits.map(_cbdikj_95).join("") if hits.length else (("<div class=\"os-pal-none\">" + ("No templates match! (Pre-made ones show up when you turn them on in Settings.)" if regex("^temp:", "").test(q) else "No matches!")) + "</div>")
        on = list.querySelector(".on")
        if on:
            on.scrollIntoView({"block": "nearest"})
    draw = _cbdikj_94
    def _cbdikj_96(i):
        h = hits[i]
        if not h:
            return
        back.remove()
        palEl = None
        run(h.it)
    go = _cbdikj_96
    def _cbdikj_97():
        sel = 0
        draw()
    inp.addEventListener("input", _cbdikj_97)
    def _cbdikj_98(e):
        if e.key == "ArrowDown":
            e.preventDefault()
            sel = Math.min(hits.length - 1, sel + 1)
            draw()
        elif e.key == "ArrowUp":
            e.preventDefault()
            sel = Math.max(0, sel - 1)
            draw()
        elif e.key == "Enter":
            e.preventDefault()
            go(sel)
        elif e.key == "Escape":
            e.preventDefault()
            e.stopPropagation()
            close()
    inp.addEventListener("keydown", _cbdikj_98)
    def _cbdikj_99(e):
        b = e.target.closest(".os-pal-row")
        if b:
            go(Number(b.dataset.i))
    list.addEventListener("click", _cbdikj_99)
    def _cbdikj_100(e):
        if e.target == back:
            close()
    back.addEventListener("mousedown", _cbdikj_100)
    draw()
    inp.focus()
def wireSearch():
    inp = document.getElementById("os-search")
    res = document.getElementById("os-search-res")
    hits = []
    idx = 0
    def _cbdikj_101():
        q = inp.value.trim().toLowerCase()
        if not q:
            res.hidden = True
            return
        hits = searchHits(q, 12)
        idx = 0
        def _cbdikj_102(h, i):
            return ((((((((("<button type=\"button\" class=\"os-mitem" + (" kb" if (i == 0) else "")) + "\" data-i=\"") + i) + "\"><span class=\"os-mico\">") + ico(h.icon)) + "</span><span class=\"os-mlabel\">") + esc(h.label)) + "<small>") + esc(h.where or "")) + "</small></span></button>"
        res.innerHTML = hits.map(_cbdikj_102).join("") if hits.length else "<div class=\"os-mhead\">No matches!</div>"
        res.hidden = False
    render = _cbdikj_101
    def _cbdikj_103(i):
        h = hits[i]
        if not h:
            return
        inp.value = ""
        res.hidden = True
        inp.blur()
        run(h.it)
    go = _cbdikj_103
    inp.addEventListener("input", render)
    def _cbdikj_104(e):
        if (e.key == "ArrowDown") or (e.key == "ArrowUp"):
            e.preventDefault()
            if not hits.length:
                return
            idx = ((idx + (1 if (e.key == "ArrowDown") else (-1))) + hits.length) % hits.length
            def _cbdikj_105(b, i):
                b.classList.toggle("kb", i == idx)
            res.querySelectorAll(".os-mitem").forEach(_cbdikj_105)
        elif e.key == "Enter":
            e.preventDefault()
            go(idx)
        elif e.key == "Escape":
            inp.value = ""
            res.hidden = True
            inp.blur()
            restoreSelection()
    inp.addEventListener("keydown", _cbdikj_104)
    def _cbdikj_106(e):
        e.preventDefault()
    res.addEventListener("mousedown", _cbdikj_106)
    def _cbdikj_107(e):
        b = e.target.closest("[data-i]")
        if b:
            go(+b.dataset.i)
    res.addEventListener("click", _cbdikj_107)
    def _cbdikj_108():
        def _cbdikj_109():
            res.hidden = True
        setTimeout(_cbdikj_109, 150)
    inp.addEventListener("blur", _cbdikj_108)
# ---------- Build the chrome ----------
def buildChrome():
    top = el("header", None)
    top.id = "os-top"
    top.innerHTML = (((((((((((((((((((((((("<div id=\"os-title\">" + "<div class=\"os-tl\"><img class=\"os-logo\" src=\"") + esc(cfg.icon)) + "\" alt=\"\"><div class=\"os-qat\"></div><span class=\"os-brand\">") + esc(cfg.app)) + "</span></div>") + "<div class=\"os-tc\"><input id=\"os-docname\" spellcheck=\"false\" aria-label=\"Name\"><span id=\"os-saved\" class=\"os-saved\">Saved</span></div>") + "<div class=\"os-tr\"><div class=\"os-search\">") + ico("search")) + "<input id=\"os-search\" placeholder=\"Search for tools and help (⌘K)\" spellcheck=\"false\" autocomplete=\"off\"><div id=\"os-search-res\" class=\"os-menu os-search-res\" hidden></div></div>") + "<button type=\"button\" class=\"os-qbtn\" data-os=\"layout\" title=\"Layout: ") + esc(cfg.officeName)) + ", Poolside or ") + esc(cfg.app)) + " Classic\">") + ico("layout")) + "</button>") + "<button type=\"button\" class=\"os-qbtn\" data-os=\"settings\" title=\"Settings\">") + ico("gear")) + "</button></div>") + "</div>") + "<nav id=\"os-tabs\" role=\"tablist\"><button type=\"button\" class=\"os-tab os-file\">File</button><span id=\"os-ink\"></span>") + "<button type=\"button\" id=\"os-collapse\" title=\"Collapse the ribbon\">") + ico("chevUp")) + "</button></nav>") + "<section id=\"os-ribbon\"></section>"
    document.body.insertBefore(top, document.body.firstChild)
    qat = top.querySelector(".os-qat")
    def _cbdikj_110(q):
        b = el("button", "os-qbtn", ico(q.icon))
        b.type = "button"
        b.title = q.title or q.label
        def _cbdikj_111(e):
            run(q, e)
            restartAnim(b, "os-pop")
        b.addEventListener("click", _cbdikj_111)
        qat.appendChild(b)
        controls.push({"it": q, "el": b})
    (cfg.qat or []).forEach(_cbdikj_110)
    status = el("footer", None, "<div id=\"os-status-l\"></div><span class=\"os-grow\"></span><div id=\"os-views\"></div><div class=\"os-zoom-box\"></div>")
    status.id = "os-status"
    document.body.appendChild(status)
    views = status.querySelector("#os-views")
    def _cbdikj_112(v):
        b = el("button", "os-view-btn", ico(v.icon))
        b.type = "button"
        b.title = v.title
        def _cbdikj_113(e):
            run(v, e)
        b.addEventListener("click", _cbdikj_113)
        views.appendChild(b)
    (cfg.views or []).forEach(_cbdikj_112)
    if cfg.zoom:
        const z = cfg.zoom
        const zb = status.querySelector(".os-zoom-box")
        zb.innerHTML = ((("<button type=\"button\" class=\"os-zbtn\" data-z=\"-\" title=\"Zoom Out\">−</button><input type=\"range\" id=\"os-zoom\" min=\"" + (z.min or 50)) + "\" max=\"") + (z.max or 200)) + "\" step=\"10\" value=\"100\" aria-label=\"Zoom\"><button type=\"button\" class=\"os-zbtn\" data-z=\"+\" title=\"Zoom In\">+</button><button type=\"button\" id=\"os-zoom-lab\" title=\"Reset zoom to 100%\">100%</button>"
        const sl = zb.querySelector("#os-zoom")
        def _cbdikj_114():
            z.set((+sl.value) / 100)
            updateStatus()
        sl.addEventListener("input", _cbdikj_114)
        def _cbdikj_115(e):
            b = e.target.closest("button")
            if not b:
                return
            cur = Math.round(z.get() * 100)
            if b.dataset.z == "-":
                z.set(Math.max(z.min or 50, cur - 10) / 100)
            elif b.dataset.z == "+":
                z.set(Math.min(z.max or 200, cur + 10) / 100)
            else:
                z.set(1)
            updateStatus()
        zb.addEventListener("click", _cbdikj_115)
    bs = el("div", None, "<nav class=\"os-bs-nav\"></nav><div class=\"os-bs-body\"></div>")
    bs.id = "os-backstage"
    bs.hidden = True
    document.body.appendChild(bs)
    t = el("div")
    t.id = "os-toast"
    document.body.appendChild(t)
def wireChrome():
    tabs = document.getElementById("os-tabs")
    def _cbdikj_116(e):
        t = e.target.closest(".os-tab")
        if not t:
            return
        click(520)
        if t.classList.contains("os-file"):
            openBackstage()
            return
        showTab(t.dataset.tab)
    tabs.addEventListener("click", _cbdikj_116)
    def _cbdikj_117(e):
        if not e.target.closest(".os-tab:not(.os-file)"):
            return
        prefs.ribbonMin = not prefs.ribbonMin
        savePrefs()
        document.body.classList.remove("os-ribbon-peek")
        applyLayout(currentLayout())
    tabs.addEventListener("dblclick", _cbdikj_117)
    def _cbdikj_118():
        prefs.ribbonMin = not prefs.ribbonMin
        savePrefs()
        document.body.classList.remove("os-ribbon-peek")
        applyLayout(currentLayout())
        click(480)
    document.getElementById("os-collapse").addEventListener("click", _cbdikj_118)
    def _cbdikj_119(e):
        b = e.target.closest("[data-os]")
        if not b:
            return
        if b.dataset.os == "settings":
            openBackstage("settings")
        elif b.dataset.os == "layout":
            def _cbdikj_120():
                setLayout("office")
            def _cbdikj_121():
                setLayout("pool")
            def _cbdikj_122():
                setLayout("classic")
            def _cbdikj_123():
                setLayout("nova")
            def _cbdikj_124():
                setLayout("twilight")
            def _cbdikj_125():
                setLayout("graphite")
            def _cbdikj_126():
                setLayout("dawn")
            def _cbdikj_127():
                openBackstage("settings")
            openMenu(b, [{"label": cfg.officeName, "icon": "layout", "checked": currentLayout() == "office", "run": _cbdikj_120}, {"label": "Poolside", "icon": "layout", "checked": currentLayout() == "pool", "run": _cbdikj_121}, {"label": cfg.app + " Classic", "icon": "sparkle", "checked": currentLayout() == "classic", "run": _cbdikj_122}, {"label": "Nova", "icon": "layout", "checked": currentLayout() == "nova", "run": _cbdikj_123} if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else None, {"label": "Twilight", "icon": "layout", "checked": currentLayout() == "twilight", "run": _cbdikj_124} if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else None, {"label": "Graphite", "icon": "layout", "checked": currentLayout() == "graphite", "run": _cbdikj_125} if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else None, {"label": "Dawn", "icon": "layout", "checked": currentLayout() == "dawn", "run": _cbdikj_126} if ((cfg.nova and window.WriteoutNova) and (not document.body.classList.contains("os-phone"))) else None, {"sep": True}, {"label": "Settings…", "icon": "gear", "run": _cbdikj_127}])
    document.querySelector("#os-title").addEventListener("click", _cbdikj_119)
    dn = document.getElementById("os-docname")
    def _cbdikj_128():
        if cfg.rename:
            try:
                cfg.rename(dn.value.trim() or "Untitled")
            except Exception as e:
                console.error(e)
        queueSync()
    dn.addEventListener("change", _cbdikj_128)
    def _cbdikj_129(e):
        if (e.key == "Enter") or (e.key == "Escape"):
            if e.key == "Escape":
                dn.value = cfg.title()
            dn.blur()
            restoreSelection()
    dn.addEventListener("keydown", _cbdikj_129)
    if not cfg.rename:
        dn.readOnly = True
    # Ribbon clicks never steal the editor's focus/selection (inputs still can)!
    def _cbdikj_130(e):
        if e.target.closest("input, select, textarea, label.os-check"):
            return
        if e.target.closest("button"):
            e.preventDefault()
    document.getElementById("os-top").addEventListener("mousedown", _cbdikj_130)
    def _cbdikj_131(e):
        if (menuEl and (not menuEl.contains(e.target))) and (not (menuAnchor and menuAnchor.contains(e.target))):
            closeMenu()
        if (document.body.classList.contains("os-ribbon-peek") and (not e.target.closest("#os-top"))) and (not e.target.closest(".os-menu")):
            document.body.classList.remove("os-ribbon-peek")
    document.addEventListener("mousedown", _cbdikj_131, True)
    def _cbdikj_132(e):
        if (menuEl and menuEl.contains(e.target)) and e.target.closest("button"):
            e.preventDefault()
    document.addEventListener("mousedown", _cbdikj_132)
    def _cbdikj_133(e):
        if not isOffice():
            return
        if (e.key == "Escape") and menuEl:
            e.preventDefault()
            e.stopPropagation()
            closeMenu()
            restoreSelection()
            return
        if (((e.metaKey or e.ctrlKey) and (not e.shiftKey)) and (not e.altKey)) and (e.key.toLowerCase() == "k"):
            e.preventDefault()
            openPalette()
    document.addEventListener("keydown", _cbdikj_133, True)
    document.addEventListener("selectionchange", trackSelection)
    def _cbdikj_134():
        moveInk()
        closeMenu()
    window.addEventListener("resize", _cbdikj_134)
    wireSearch()
def init(config):
    cfg = config
    try:
        Object.assign(prefs, JSON.parse(lsGet(prefsKey(), "{}")) or {})
    except Exception as e:
        pass
    root = document.documentElement.style
    th = cfg.theme or {}
    def _cbdikj_135(k):
        root.setProperty("--os-" + k, th[k])
    Object.keys(th).forEach(_cbdikj_135)
    document.body.classList.add("os-app-" + (cfg.kind or "word"))
    # Phone mode: on small screens, and always on an app's /mobile/ page (<html data-os-phone>)
    phoneMQ = window.matchMedia("(max-width: 700px)") if window.matchMedia else None
    def _cbdikj_136():
        on = document.documentElement.hasAttribute("data-os-phone") or (not (not (phoneMQ and phoneMQ.matches)))
        if document.body.classList.contains("os-phone") == on:
            return
        document.body.classList.toggle("os-phone", on)
        try:
            if cfg.onPhone:
                cfg.onPhone(on)
        except Exception as e:
            console.error(e)
        queueSync()
    setPhone = _cbdikj_136
    setPhone()
    if phoneMQ:
        if phoneMQ.addEventListener:
            phoneMQ.addEventListener("change", setPhone)
        elif phoneMQ.addListener:
            phoneMQ.addListener(setPhone)
    buildChrome()
    buildRibbon()
    buildBackstage()
    wireChrome()
    applyLayout(currentLayout())
    try:
        if cfg.onLayout:
            cfg.onLayout(currentLayout())
    except Exception as e:
        console.error(e)
    updateTitle()
    updateStatus()
    def _cbdikj_137():
        if isOffice() and (not document.hidden):
            updateStatus()
    setInterval(_cbdikj_137, 1500)
def _cbdikj_138():
    return document.body.classList.contains("os-pool")
def _cbdikj_139():
    return document.body.classList.contains("os-nova")
def _cbdikj_140():
    return cfg
def _cbdikj_141():
    try:
        return cfg.title()
    except Exception as e:
        return ""
def _cbdikj_142():
    return document.body.classList.contains("os-phone")
def _cbdikj_143():
    buildRibbon()
    queueSync()
def _cbdikj_144():
    return prefs
api = {"init": init, "ico": ico, "icons": ICONS, "esc": esc, "toast": toast, "dialog": dialog, "prompt": prompt, "confirm": confirmBox, "openMenu": openMenu, "closeMenu": closeMenu, "openBackstage": openBackstage, "closeBackstage": closeBackstage, "bsCards": bsCards, "layoutCards": layoutCards, "syncLayoutCards": syncLayoutCards, "setLayout": setLayout, "layout": currentLayout, "isOffice": isOffice, "isPool": _cbdikj_138, "isNova": _cbdikj_139, "config": _cbdikj_140, "run": run, "title": _cbdikj_141, "isPhone": _cbdikj_142, "sync": queueSync, "showTab": showTab, "flashSaved": flashSaved, "restoreSelection": restoreSelection, "rebuild": _cbdikj_143, "optRow": optRow, "el": el, "prefs": _cbdikj_144}
window.OfficeShell = api
