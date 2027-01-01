// ==========================================
// PART 1: GLOBAL ELEMENT SELECTORS & STATE
// ==========================================
const canvas = document.getElementById('wysiwyg-canvas');
const sidebar = document.getElementById('sidebar');
const toggleZone = document.getElementById('toggle-zone');
const toggleIcon = document.getElementById('toggle-icon');

// Track active document tracking loops
let currentActivePadId = "1"; 
let isInitialBootSync = true; // CRITICAL FLAG: Blocks empty save overwrites on refresh

// Temporary volatile memory variable to hold your Table notes while app stays open
let temporaryTableScratchContent = `<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>`;

function loadActivePadDataStream(padId) {
    // Only execute autoSave if we are NOT on the initial application boot cycle
    if (!isInitialBootSync) {
        autoSaveCanvasContent();
    }
    
    currentActivePadId = padId;
    
    // Synchronize your left side button highlighting states precisely
    document.querySelectorAll('.pad-toggle-btn').forEach(btn => {
        if (btn.getAttribute('data-pad') === padId) {
            btn.classList.add('active');
        } else {
            btn.classList.remove('active');
        }
    });

    // --- FORCE NATIVE INLINE STRUCTURAL BLOCKING ---
    // Forces the browser engine to drop clean <div> rows on enter instead of bloated paragraphs
    document.execCommand('defaultParagraphSeparator', false, 'div');
    // Lower the gate flag right after our very first clean boot load completes
    isInitialBootSync = false;
}

function autoSaveCanvasContent() {
    // Prevent saves if initial boot streaming is still executing setup hooks
    if (!canvas || isInitialBootSync) return;

    // One serialization per save: innerHTML is the expensive part on big docs!
    const htmlNow = canvas.innerHTML;
    if (currentActivePadId === "3") {
        temporaryTableScratchContent = htmlNow;
    } else {
        const saveKeyId = `writedown_save_slot_${currentActivePadId}`;
        localStorage.setItem(saveKeyId, htmlNow);
    }
    // Keep the tab snapshot in lockstep (programmatic edits fire no input event)!
    try {
        if (typeof kdActiveTab === 'function' && typeof kdSaveTabs === 'function') {
            const t = kdActiveTab();
            if (t) t.html = htmlNow;
            kdSaveTabs();
        }
    } catch (e) {}
}

// Intercept characters and input modifications to process notes
if (canvas) {
    canvas.addEventListener('input', autoSaveCanvasContent);
}

// ==========================================
// PART 2: AUDIO SOUND EFFECTS ENGINE
// ==========================================
function playAeroClickSound(frequency = 600, duration = 0.08) {
    try {
        const ctx = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();
        if (!window.audioCtx) window.audioCtx = ctx;
        const oscillator = ctx.createOscillator();
        const gainNode = ctx.createGain();
        oscillator.type = 'sine'; oscillator.frequency.value = frequency;
        gainNode.gain.setValueAtTime(0.04, ctx.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration);
        oscillator.connect(gainNode); gainNode.connect(ctx.destination);
        oscillator.start(); oscillator.stop(ctx.currentTime + duration);
    } catch (e) {}
}

// ==========================================
// PART 3: UI SIDEBAR & FULL CANVAS PAD SELECTION
// ==========================================
// ==========================================
// PART 3: UI SIDEBAR BUTTON INTERACTIVE LOGIC
// ==========================================
if (toggleZone) {
    toggleZone.addEventListener('click', function() {
        playAeroClickSound(450, 0.12);
        sidebar.classList.toggle('collapsed');
        const sidebarCollapsed = sidebar.classList.contains('collapsed');
        if (toggleIcon) toggleIcon.style.transform = sidebarCollapsed ? 'rotate(180deg)' : 'rotate(0deg)';
        // Opening the sidebar moves keyboard focus straight into it!
        if (!sidebarCollapsed && typeof sidebar.focus === 'function') {
            try { sidebar.focus(); } catch (e) {}
        }
    });
}

// RESTORED SIDEBAR ACTIONS: Handlers strictly trigger our explicit filesystem saving loops
document.querySelectorAll('.pad-toggle-btn, #btn-one-time-table').forEach(btn => {
    btn.addEventListener('click', function() {
        // Play the responsive audio blip on every button hover click state
        playAeroClickSound(550, 0.1);

        // The Download button toggles its own popup via inline onclick — skip it here!
        if (btn.id === 'download-menu-btn') return;

        // Use short checks to handle your import actions cleanly based on button text
        const actionLabelText = btn.innerText.trim().toLowerCase();

        if (actionLabelText.includes('import')) {
            document.getElementById('file-loader-gate').click();
        }
    });
});


function initializeAmbientDroplets() {
    const dropletCount = 6;
    for (let i = 0; i < dropletCount; i++) {
        const drop = document.createElement('div'); drop.className = 'ambient-droplet';
        const size = Math.random() * 80 + 40;
        drop.style.width = size + 'px'; drop.style.height = size + 'px';
        drop.style.top = Math.random() * 80 + 'vh'; drop.style.left = Math.random() * 90 + 'vw';
        drop.style.animationDelay = (Math.random() * -15) + 's'; drop.style.animationDuration = (Math.random() * 10 + 15) + 's';
        document.body.appendChild(drop);
    }
}

// Floating spheres on/off (Settings persists writeout_hide_ambient = '1')!
function kdAmbientHidden() {
    try { return localStorage.getItem('writeout_hide_ambient') === '1'; } catch (e) { return false; }
}
try {
    if (kdAmbientHidden() && document.body) document.body.classList.add('hide-ambient');
} catch (e) {}
if (!kdAmbientHidden()) initializeAmbientDroplets();

// Launch on application boot directly to Slot 1


// ==========================================
// PART 4: KEYDOWN SHORTCUT & MACRO ENGINE (SECTION A)
// ==========================================
if (canvas) {
    canvas.addEventListener('click', function (e) {
        const pb = e.target && e.target.closest ? e.target.closest('.kd-pagebreak') : null;
        if (!pb || !canvas.contains(pb)) return;
        const r = document.createRange();
        r.selectNode(pb);
        const s = window.getSelection();
        s.removeAllRanges();
        s.addRange(r);
    });
    canvas.addEventListener('keydown', function(e) {
        // --- TAB: Tab indents the line and Shift+Tab outdents it (inside code, Tab types a tab)! ---
        if (e.key === 'Tab' && !e.ctrlKey && !e.metaKey && !e.altKey && e.target && e.target.tagName !== 'INPUT' && e.target.tagName !== 'TEXTAREA') {
            e.preventDefault();
            const tabAt = window.getSelection().anchorNode;
            const tabEl = tabAt && (tabAt.nodeType === 3 ? tabAt.parentElement : tabAt);
            if (!e.shiftKey && tabEl && tabEl.closest && tabEl.closest('pre')) { document.execCommand('insertText', false, '\t'); return; }
            if (typeof fmtIndentBlocks === 'function') fmtIndentBlocks(e.shiftKey ? -1 : 1);
            return;
        }
        // --- PAGE BREAK: Backspace at the start of the line after it, Delete at the end of the line before it, or Delete on the selected break, take it away ---
        if ((e.key === 'Backspace' || e.key === 'Delete') && !e.ctrlKey && !e.metaKey && !e.altKey && typeof kdRemovePageBreakAtCaret === 'function' && kdRemovePageBreakAtCaret(e.key === 'Backspace')) {
            e.preventDefault();
            return;
        }
        // --- PAGE BREAK: Ctrl/Cmd+Enter starts a new page, like Word! ---
        if ((e.ctrlKey || e.metaKey) && !e.altKey && !e.shiftKey && e.key === 'Enter' && e.target && e.target.tagName !== 'INPUT' && e.target.tagName !== 'TEXTAREA') {
            e.preventDefault();
            if (typeof runInsertKind === 'function') runInsertKind('pagebreak');
            return;
        }
        // --- DENT SHORTCUTS: Ctrl/Cmd+[ outdents, Ctrl/Cmd+] indents! ---
        if ((e.ctrlKey || e.metaKey) && (e.key === '[' || e.key === ']')) {
            e.preventDefault();
            if (typeof fmtIndentBlocks === 'function') fmtIndentBlocks(e.key === ']' ? 1 : -1);
            return;
        }
        // --- STYLE SHORTCUTS: Ctrl/Cmd+B/I/U on selections, Ctrl/Cmd+S exports! ---
        if ((e.ctrlKey || e.metaKey) && e.target && e.target.tagName !== 'INPUT' && e.target.tagName !== 'TEXTAREA') {
            const k = String(e.key || '').toLowerCase();
            if (k === 'b' || k === 'i' || k === 'u') {
                const sel = window.getSelection();
                if (sel.rangeCount && !sel.isCollapsed && canvas.contains(sel.anchorNode)) {
                    e.preventDefault();
                    // Hand-rolled toggle first (Windows-safe!), execCommand fallback inside!
                    if (typeof applyTextFormatting === 'function') {
                        applyTextFormatting(k === 'b' ? 'bold' : (k === 'i' ? 'italic' : 'underline'));
                    }
                }
                return;
            }
            if (k === 's') {
                e.preventDefault();
                if (typeof exportKeydownFile === 'function') exportKeydownFile();
                return;
            }
        }
        const selection = window.getSelection();
        if (!selection.rangeCount) return;

        const range = selection.getRangeAt(0);

        // --- EMPTY FORMAT EXIT: Enter inside an empty chip/format clears it + line breaks! ---
        if (e.key === 'Enter' && !e.ctrlKey && !e.metaKey) {
            const ae = document.activeElement;
            const aNodeX = selection.anchorNode;
            const inField = (ae && /^(INPUT|TEXTAREA|SELECT)$/.test(ae.tagName)) ||
                (aNodeX && aNodeX.nodeType === 1 && /^(INPUT|TEXTAREA|SELECT|BUTTON)$/.test(aNodeX.tagName));
            // --- FOOTNOTES: "[^1]: text" + Enter becomes the definition block! ---
            if (!inField && !(window.kdDoc && kdDoc.inFence && selection.anchorNode && kdDoc.inFence(selection.anchorNode, canvas)) && kdTryFootnoteEnter(e, selection, range)) return;
            // --- ENTER AT THE END OF A LINE: every Keydown tag on the line turns into its formatting, right where it is! ---
            const kdLineDone = !inField && window.kdDoc ? kdDoc.formatLine(canvas) : false;
            if (kdLineDone) {
                e.preventDefault();
                // ('line' means a whole block was made and a fresh line already waits below it)
                if (kdLineDone !== 'line') { try { if (typeof window.kdSplitBlock === 'function') window.kdSplitBlock(); else document.execCommand('insertParagraph'); } catch (err) {} }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return;
            }
            if (!inField && (function () {
                let startEl = null;
                if (aNodeX) startEl = (aNodeX.nodeType === Node.TEXT_NODE) ? aNodeX.parentElement : aNodeX;
                const INLINE_FMT = {SPAN:0,B:0,STRONG:0,I:0,EM:0,U:0,S:0,STRIKE:0,CODE:0,FONT:0,A:0};
                const BLOCK_FMT = {BLOCKQUOTE:0,H1:0,H2:0,H3:0};
                const isEmptyFmt = function (el) {
                    if (!el || el.nodeType !== 1 || el === canvas || !canvas.contains(el)) return false;
                    if (el.querySelector('input,textarea,button,select,[contenteditable="false"]')) return false;
                    if (((el.textContent || '').replace(/[\s\u200B]/g, '')) !== '') return false;
                    const tag = el.tagName;
                    if (tag === 'SPAN') return !!(el.className && String(el.className).trim());
                    if (tag in INLINE_FMT || tag in BLOCK_FMT) return true;
                    if ((tag === 'DIV' || tag === 'P' || tag === 'LI') && el.className && String(el.className).trim()) return true;
                    return false;
                };
                let outer = null;
                let probe = startEl;
                while (probe && isEmptyFmt(probe)) { outer = probe; probe = probe.parentElement; }
                if (!outer) return false;
                e.preventDefault();
                playAeroClickSound(600, 0.08);
                const parent = outer.parentNode;
                const wasBlock = /^(DIV|P|LI|H1|H2|H3|BLOCKQUOTE|UL|OL)$/.test(outer.tagName);
                const fresh = document.createElement('div');
                fresh.appendChild(document.createElement('br'));
                if (wasBlock) {
                    parent.insertBefore(fresh, outer);
                    outer.remove();
                } else {
                    outer.remove();
                    let block = parent;
                    while (block && block !== canvas && !/^(DIV|P|LI|H1|H2|H3|BLOCKQUOTE|UL|OL)$/.test(block.tagName)) block = block.parentNode;
                    if (!block || block === canvas) canvas.appendChild(fresh);
                    else block.parentNode.insertBefore(fresh, block.nextSibling);
                }
                const nr = document.createRange();
                nr.setStart(fresh, 0);
                nr.collapse(true);
                selection.removeAllRanges();
                selection.addRange(nr);
                if (window.KdBlockEditor) { try { fresh.setAttribute('contenteditable', 'true'); fresh.focus({ preventScroll: true }); selection.removeAllRanges(); selection.addRange(nr); window.KdBlockEditor.keepFocus(); } catch (err) {} }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return true;
            })()) return;
        }

        // --- ESCAPE MECHANIC: Break out cleanly to the right when typing \\ ---
        if (e.key === ' ' || e.key === 'Enter') {
            const container = range.startContainer;
            
            const formattingWrapper = container.nodeType === Node.TEXT_NODE 
                ? container.parentElement.closest('span, code, strong, em') 
                : container.closest('span, code, strong, em');

            if (formattingWrapper && formattingWrapper !== canvas) {
                const textContent = formattingWrapper.innerText || formattingWrapper.textContent;
                
                if (textContent.endsWith('\\\\')) {
                    e.preventDefault();
                    playAeroClickSound(550, 0.08);

                    // 1. Strip the trailing \\ from the wrapper
                    formattingWrapper.innerText = textContent.slice(0, -2);

                    // 2. Create a clean text node with a space outside to the right
                    const outerTextNode = document.createTextNode('\u00A0');
                    formattingWrapper.parentNode.insertBefore(outerTextNode, formattingWrapper.nextSibling);

                    // 3. Force focus and move the cursor directly into the new node
                    const newRange = document.createRange();
                    newRange.setStart(outerTextNode, 1);
                    newRange.collapse(true);
                    selection.removeAllRanges();
                    selection.addRange(newRange);
                    
                    autoSaveCanvasContent();
                    return;
                }
            }
        }

        const textNode = range.startContainer;
        if (textNode.nodeType !== Node.TEXT_NODE) return;

        const rawNodeTextValue = textNode.nodeValue;
        const currentCaretOffset = range.startOffset;
        
        // Unifying all line tracking under your exact variable name match
        const currentLineText = rawNodeTextValue.substring(0, currentCaretOffset);
        
        // Keydown never formats on Space: tags, headings, bullets, math and blocks format on Enter (or with Re-format)!
        if (e.key === ' ') return;
        if (e.key === ' ') {
            // --- Double Colon Visual Component Injections ---
            // --- QUICK BLOCKS: "> " becomes a blockquote, "* " a bulleted list! ---
            if (currentLineText === '>') {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                const bq = document.createElement('blockquote');
                bq.className = 'blockquote-list';
                const bzw = document.createTextNode('\u200B');
                bq.appendChild(bzw);
                range.insertNode(bq); textNode.nodeValue = '';
                const bnr = document.createRange();
                bnr.setStart(bzw, 1); bnr.collapse(true);
                selection.removeAllRanges(); selection.addRange(bnr);
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return;
            }
            if (currentLineText === '*') {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                const ul = document.createElement('ul');
                ul.className = 'bulleted-list';
                const li = document.createElement('li');
                const lzw = document.createTextNode('\u200B');
                li.appendChild(lzw);
                ul.appendChild(li);
                range.insertNode(ul); textNode.nodeValue = '';
                const lnr = document.createRange();
                lnr.setStart(lzw, 1); lnr.collapse(true);
                selection.removeAllRanges(); selection.addRange(lnr);
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return;
            }
            // --- LINE SHORTCUTS: "# " "## " "### " are headings, "#### " to "###### " more headings, "#= " the mega header, "* " a list! ---
            if (/^(#{1,6}|#=|[*+\-.~=])$/.test(currentLineText) && !(textNode.parentNode && textNode.parentNode.closest && textNode.parentNode.closest('h1,h2,h3,h4,h5,h6,li,pre,code,blockquote'))) {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                const lvl = currentLineText.length;
                let blockEl, holder;
                if (/^[*+\-.~=]$/.test(currentLineText)) {
                    blockEl = document.createElement('ul'); blockEl.className = 'bulleted-list' + ({ '-': ' kd-bl-dash', '+': ' kd-bl-plus', '.': ' kd-bl-ring', '~': ' kd-bl-diamond', '=': ' kd-bl-arrow' }[currentLineText] || '');
                    holder = document.createElement('li'); blockEl.appendChild(holder);
                } else {
                    const mega = currentLineText === '#=';
                    blockEl = document.createElement(mega ? 'h1' : 'h' + lvl);
                    blockEl.className = mega ? 'mega-header' : 'header-' + lvl;
                    holder = blockEl;
                }
                const hzw = document.createTextNode('​');
                holder.appendChild(hzw);
                range.insertNode(blockEl); textNode.nodeValue = '';
                const hnr = document.createRange();
                hnr.setStart(hzw, 1); hnr.collapse(true);
                selection.removeAllRanges(); selection.addRange(hnr);
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return;
            }
            // --- LaTeX: "$x^2$" or "$$...$$" then Space becomes typeset math (latex.js)! ---
            if (typeof window.kdMathTryConvert === 'function' && window.kdMathTryConvert(e, currentLineText, textNode, range, selection)) return;
            // --- FOOTNOTES: "[^1] " becomes a linkable chip, "[^1]: text " a definition! ---
            if (kdTryFootnoteSpace(e, currentLineText, textNode, range, selection)) return;
            // --- ::name{your text} : a block with your own text in it (| splits a title from its text)! ---
            if (window.kdDoc && /^::[a-z]+\{[^}]*\}$/.test(currentLineText) && kdDoc.blockFromLine(currentLineText)) {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                const blockTpl = document.createElement('template');
                blockTpl.innerHTML = kdDoc.blockFromLine(currentLineText);
                const blockEl = blockTpl.content.firstElementChild;
                range.insertNode(blockEl); textNode.nodeValue = '';
                const afterBlock = document.createTextNode('\u200B ');
                blockEl.parentNode.insertBefore(afterBlock, blockEl.nextSibling);
                range.setStart(afterBlock, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range);
                if (typeof kdHydrateInteractions === 'function') { try { kdHydrateInteractions(); } catch (err) {} }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                return;
            }
            if (currentLineText === '::glass') {
                e.preventDefault(); playAeroClickSound(750, 0.15);
                const glassBlock = document.createElement('div');
                glassBlock.className = 'aero-glass-block';
                glassBlock.innerHTML = 'Glass Header';
                range.insertNode(glassBlock); textNode.nodeValue = '';
                const targetNode = document.createTextNode('\u200B ');
                glassBlock.parentNode.insertBefore(targetNode, glassBlock.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
            if (currentLineText === '::bubble') {
                e.preventDefault(); playAeroClickSound(850, 0.08);
                const bubbleSpan = document.createElement('span');
                bubbleSpan.className = 'aqua-bubble-text';
                bubbleSpan.innerText = 'Liquid Stream';
                range.insertNode(bubbleSpan); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode(' ');
                bubbleSpan.parentNode.insertBefore(targetNode, bubbleSpan.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
            if (currentLineText === '::alert') {
                e.preventDefault(); playAeroClickSound(300, 0.2);
                const alertPlate = document.createElement('div');
                alertPlate.className = 'tactile-alert-plate';
                alertPlate.innerHTML = '<div class="alert-icon-orb">!</div> ⚠️ CRITICAL WARNING SYSTEM INITIALIZED';
                range.insertNode(alertPlate); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                alertPlate.parentNode.insertBefore(targetNode, alertPlate.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
            if (currentLineText === '::media') {
                e.preventDefault(); playAeroClickSound(900, 0.05);
                const playerDeck = document.createElement('div');
                playerDeck.className = 'media-track-wrap';
                playerDeck.contentEditable = 'true';
                playerDeck.innerHTML = `<span class="media-track-text">NOW PLAYING: Track_Audio_Stream.wav</span><div class="media-control-orb"></div>`;
                range.insertNode(playerDeck); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                playerDeck.parentNode.insertBefore(targetNode, playerDeck.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
            // --- Injected 3D Aqua Box Element Shortcut ---
            if (currentLineText === '::aqua') {
                e.preventDefault();
                playAeroClickSound(850, 0.15);
                
                // 1. Build the background container (Non-editable structure wrapper)
                const aquaBox = document.createElement('div');
                aquaBox.className = 'aqua-aero-box';
                aquaBox.setAttribute('contenteditable', 'false'); 
                
                // 2. Build the explicit foreground text area layer (EDIT-SAFE NODE)
                const innerContent = document.createElement('div');
                innerContent.className = 'aqua-box-content';
                innerContent.setAttribute('contenteditable', 'true'); // UNLOCKS EDITING CODES
                innerContent.innerHTML = '🌊 Start typing your aqua summary notes here...';
                
                // 3. Spawning the interactive upward-floating bubble clusters
                const bubbleCount = 5;
                for (let i = 0; i < bubbleCount; i++) {
                    const orb = document.createElement('div');
                    orb.className = 'aero-box-orb';
                    const size = Math.random() * 25 + 15; 
                    orb.style.width = size + 'px'; orb.style.height = size + 'px';
                    orb.style.left = (Math.random() * 80 + 10) + '%';
                    orb.style.animationDelay = (Math.random() * 4) + 's';
                    orb.style.animationDuration = (Math.random() * 3 + 4) + 's';
                    aquaBox.appendChild(orb);
                }
                
                aquaBox.appendChild(innerContent);
                range.insertNode(aquaBox);
                textNode.nodeValue = '';
                
                // 4. Force cursor focus cleanly INSIDE the newly generated text box area layer
                const newRange = document.createRange();
                newRange.selectNodeContents(innerContent);
                newRange.collapse(false); // Snap caret end position bounds
                selection.removeAllRanges();
                selection.addRange(newRange);
                innerContent.focus();
                return;
            }
            if (currentLineText === '::code') {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                const codeBlockWrapper = document.createElement('div');
                codeBlockWrapper.className = 'writedown-code-block';
                codeBlockWrapper.setAttribute('contenteditable', 'false');
                const header = document.createElement('div');
                header.className = 'code-block-header'; header.innerHTML = '<span>CODE SPEC</span>';
                const contentArea = document.createElement('pre');
                contentArea.className = 'code-block-content'; contentArea.setAttribute('contenteditable', 'true');
                contentArea.innerText = '// Write text lines here...';
                codeBlockWrapper.appendChild(header); codeBlockWrapper.appendChild(contentArea);
                range.insertNode(codeBlockWrapper); textNode.nodeValue = '';
                const newRange = document.createRange(); newRange.selectNodeContents(contentArea);
                newRange.collapse(false); selection.removeAllRanges(); selection.addRange(newRange);
                contentArea.focus(); return;
            }
            // --- Helper Function to Spawn Edit-Safe Colored Bubble Boxes ---
            function createAeroBubbleBox(themeClass, placeholderText, textNode, range, selection) {
                playAeroClickSound(850, 0.15);
                
                const wrapper = document.createElement('div');
                wrapper.className = 'aqua-aero-box ' + themeClass;
                wrapper.setAttribute('contenteditable', 'false'); 
                
                const innerContent = document.createElement('div');
                innerContent.className = 'aqua-box-content';
                innerContent.setAttribute('contenteditable', 'true');
                innerContent.innerHTML = placeholderText;
                
                const bubbleCount = 5;
                for (let i = 0; i < bubbleCount; i++) {
                    const orb = document.createElement('div');
                    orb.className = 'aero-box-orb';
                    const size = Math.random() * 25 + 15; 
                    orb.style.width = size + 'px'; orb.style.height = size + 'px';
                    orb.style.left = (Math.random() * 80 + 10) + '%';
                    orb.style.animationDelay = (Math.random() * 4) + 's';
                    orb.style.animationDuration = (Math.random() * 3 + 4) + 's';
                    wrapper.appendChild(orb);
                }
                
                wrapper.appendChild(innerContent);
                range.insertNode(wrapper);
                textNode.nodeValue = '';
                
                const newRange = document.createRange();
                newRange.selectNodeContents(innerContent);
                newRange.collapse(false);
                selection.removeAllRanges();
                selection.addRange(newRange);
                innerContent.focus();
            }
                    // --- New Multi-Color Bubble Box Shortcut Intercepts ---
            if (currentLineText === '::emerald') {
                e.preventDefault();
                createAeroBubbleBox('aqua-emerald-box', '🌿 Start writing your eco-project logs here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::amber') {
                e.preventDefault();
                createAeroBubbleBox('aqua-amber-box', '☀️ Start writing your highlight notes here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::crimson') {
                e.preventDefault();
                createAeroBubbleBox('aqua-crimson-box', '🚨 Start writing urgent system tasks here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::amethyst') {
                e.preventDefault();
                createAeroBubbleBox('aqua-amethyst-box', '🔮 Start writing creative drafts here...', textNode, range, selection);
                return;
            }
                // --- Helper Function to Spawn Edit-Safe Embossed Glass Header Panels ---
                // --- Helper Function to Spawn 100% Fully Editable Glass Header Panels ---
            function createAeroGlassPanel(themeClass, headerLabel, placeholderText, textNode, range, selection) {
                playAeroClickSound(750, 0.12);
                
                // 1. Build the main structural chassis
                const panelWrapper = document.createElement('div');
                panelWrapper.className = 'aero-glass-panel ' + themeClass;
                panelWrapper.setAttribute('contenteditable', 'true'); // Unlocks typing across the entire container
                
                // 2. Build the top header banner deck (NOW OPEN FOR TYPING)
                const header = document.createElement('div');
                header.className = 'glass-panel-header';
                
                // Using a span inside ensures your custom font properties apply cleanly
                const headerSpan = document.createElement('span');
                headerSpan.innerText = headerLabel;
                headerSpan.setAttribute('placeholder', 'CLICK TO NAMING...'); // Set title placeholder bounds
                
                header.appendChild(headerSpan);
                
                // 3. Build the inner text area paragraph element
                const contentArea = document.createElement('p');
                contentArea.className = 'glass-panel-content';
                contentArea.innerHTML = placeholderText;
                
                // 4. Assemble the layout node tree
                panelWrapper.appendChild(header);
                panelWrapper.appendChild(contentArea);
                
                range.insertNode(panelWrapper);
                textNode.nodeValue = '';
                
                // 5. Force selection caret inside the body paragraph layer by default
                const newRange = document.createRange();
                newRange.selectNodeContents(contentArea);
                newRange.collapse(false);
                selection.removeAllRanges();
                selection.addRange(newRange);
                contentArea.focus();
            }
                        // --- New 3D Embossed Glass Panel Macro Intercepts ---
            if (currentLineText === '::gsky') {
                e.preventDefault();
                createAeroGlassPanel('panel-sky', '🔹 SKY COMPONENT', 'Start writing sky log notes here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::gemerald') {
                e.preventDefault();
                createAeroGlassPanel('panel-emerald', '🌿 ECO COMPONENT', 'Start writing organic project logs here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::gamber') {
                e.preventDefault();
                createAeroGlassPanel('panel-amber', '☀️ AMBER MATRIX', 'Start writing highlights or bullet specs here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::gcrimson') {
                e.preventDefault();
                createAeroGlassPanel('panel-crimson', '🚨 ALERT MANIFEST', 'Start writing urgent warning items here...', textNode, range, selection);
                return;
            }
            if (currentLineText === '::foldout') {
                e.preventDefault();
                playAeroClickSound(750, 0.12);
                
                // 1. Build the main parent box (Container Chassis)
                const foldoutBox = document.createElement('div');
                foldoutBox.className = 'aero-foldout-panel';
                foldoutBox.setAttribute('contenteditable', 'false'); // Secures parent layout frameworks
                
                // 2. Build the top header panel banner deck strip
                const header = document.createElement('div');
                header.className = 'foldout-panel-header';
                
                // Tactile caret toggle button arrow orb matching your wireframe example
                const arrowOrb = document.createElement('div');
                arrowOrb.className = 'foldout-arrow-orb';
                arrowOrb.innerText = '▲'; 
                
                const titleInput = document.createElement('div');
                titleInput.className = 'foldout-panel-title-input';
                titleInput.setAttribute('contenteditable', 'true'); // Unlocks editing on the title line text string
                titleInput.innerText = 'TITLE';
                
                header.appendChild(arrowOrb);
                header.appendChild(titleInput);
                
                // 3. Build the inner multi-line text paragraph element cavity
                const contentArea = document.createElement('div');
                contentArea.className = 'foldout-panel-content';
                contentArea.setAttribute('contenteditable', 'true'); // Unlocks multi-line body text typing
                contentArea.innerHTML = '<p>TEXT</p>';
                
                // 4. Wire up the foldout macro trigger action click hook
                arrowOrb.addEventListener('click', function() {
                    playAeroClickSound(450, 0.1);
                    foldoutBox.classList.toggle('panel-collapsed');
                });
                
                // 5. Assemble the node tree components
                foldoutBox.appendChild(header);
                foldoutBox.appendChild(contentArea);
                
                range.insertNode(foldoutBox);
                textNode.nodeValue = '';
                
                // 6. Force focus directly inside the text area body container cleanly
                const newRange = document.createRange();
                newRange.selectNodeContents(contentArea);
                newRange.collapse(false);
                selection.removeAllRanges();
                selection.addRange(newRange);
                contentArea.focus();
                return;
            }
            // --- Translucent Aqua Divider Line Shortcut ---
            if (currentLineText === '::divider') {
                e.preventDefault(); playAeroClickSound(400, 0.05);
                const divider = document.createElement('div');
                divider.className = 'aero-liquid-divider';
                divider.setAttribute('contenteditable', 'false');
                range.insertNode(divider); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                divider.parentNode.insertBefore(targetNode, divider.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range);
                return;
            }
            // --- Brushed Hardware Debug Terminal Panel Shortcut ---
            if (currentLineText === '::console') {
                e.preventDefault(); playAeroClickSound(300, 0.2);
                
                const consoleBlock = document.createElement('div');
                consoleBlock.className = 'writedown-console-block';
                consoleBlock.setAttribute('contenteditable', 'false');
                
                const header = document.createElement('div');
                header.className = 'console-block-header';
                header.innerHTML = '<span>⚠️ SYSTEM DEBUG CONSOLE</span>';
                
                const contentArea = document.createElement('pre');
                contentArea.className = 'console-block-content';
                contentArea.setAttribute('contenteditable', 'true');
                contentArea.innerText = 'error: Undefined reference tracking index bounds fault.';
                
                consoleBlock.appendChild(header); consoleBlock.appendChild(contentArea);
                range.insertNode(consoleBlock); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                consoleBlock.parentNode.insertBefore(targetNode, consoleBlock.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }

            // --- Translucent Revision Compare Block Shortcut ---
            if (currentLineText === '::diff') {
                e.preventDefault(); playAeroClickSound(500, 0.1);
                
                const diffBlock = document.createElement('div');
                diffBlock.className = 'writedown-diff-block';
                diffBlock.setAttribute('contenteditable', 'false');
                
                const contentArea = document.createElement('div');
                contentArea.className = 'diff-row-content';
                contentArea.setAttribute('contenteditable', 'true');
                contentArea.innerHTML = '<p class="diff-add">+ function initializeWorkspace() {</p><p class="diff-del">- function setupOldEngine() {</p>';
                
                diffBlock.appendChild(contentArea);
                range.insertNode(diffBlock); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                diffBlock.parentNode.insertBefore(targetNode, diffBlock.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
                        // --- Cockpit Artificial Horizon Indicator Shortcut ---
            }
            if (currentLineText === '::horizon') {
                e.preventDefault(); playAeroClickSound(600, 0.1);
                
                const horizonBlock = document.createElement('div');
                horizonBlock.className = 'writedown-horizon-block';
                horizonBlock.setAttribute('contenteditable', 'false');
                
                const pitchLine = document.createElement('div');
                pitchLine.className = 'horizon-pitch-line';
                
                let angles = [-15, 0, 15, 30, 0];
                let currentStep = 0;
                horizonBlock.addEventListener('click', function() {
                    currentStep = (currentStep + 1) % angles.length;
                    playAeroClickSound(550, 0.06);
                    pitchLine.style.transform = `rotate(${angles[currentStep]}deg) translateY(${angles[currentStep] * -0.5}px)`;
                });
                
                horizonBlock.appendChild(pitchLine);
                range.insertNode(horizonBlock); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                horizonBlock.parentNode.insertBefore(targetNode, horizonBlock.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }

            // --- Glowing Neon-Cyan Waypoint Navigation Plate Shortcut ---
            if (currentLineText === '::waypoint') {
                e.preventDefault(); playAeroClickSound(750, 0.12);
                
                const waypointBlock = document.createElement('div');
                waypointBlock.className = 'writedown-waypoint-block';
                waypointBlock.setAttribute('contenteditable', 'false');
                
                const header = document.createElement('div');
                header.className = 'waypoint-block-header';
                header.innerHTML = '<span>🛰️ FLIGHT WAYPOINT MONITOR</span>';
                
                const contentArea = document.createElement('div');
                contentArea.className = 'waypoint-block-content';
                contentArea.setAttribute('contenteditable', 'true');
                contentArea.innerHTML = 'NAV: WP_01 // COORD: 34.1803° N, 118.3090° W // ALT: ~2,400 FT';
                
                waypointBlock.appendChild(header); waypointBlock.appendChild(contentArea);
                range.insertNode(waypointBlock); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                waypointBlock.parentNode.insertBefore(targetNode, waypointBlock.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
            // --- Skeuomorphic Ring Binder Journal Sheet Shortcut ---
            if (currentLineText === '::entry') {
                e.preventDefault(); playAeroClickSound(450, 0.12);
                
                const entryWrapper = document.createElement('div');
                entryWrapper.className = 'writedown-journal-entry';
                entryWrapper.setAttribute('contenteditable', 'false');
                
                const contentArea = document.createElement('div');
                contentArea.className = 'journal-entry-content';
                contentArea.setAttribute('contenteditable', 'true'); // Unlocks internal notebook rows
                contentArea.innerHTML = '<p>Write today\'s logs inside the ring binder entry...</p>';
                
                entryWrapper.appendChild(contentArea);
                range.insertNode(entryWrapper); textNode.nodeValue = '';
                
                const targetNode = document.createTextNode('\u200B ');
                entryWrapper.parentNode.insertBefore(targetNode, entryWrapper.nextSibling);
                range.setStart(targetNode, 1); range.collapse(true);
                selection.removeAllRanges(); selection.addRange(range); return;
            }
                        // --- Skeuomorphic Cockpit Speedo Gauge Block Shortcut ---
            
            // --- Genuine Real-Time Graphical Equalizer Block Shortcut ---
            
            // --- Interactive 3D Sketchpad Console Shortcut ---
            // --- Pixel-Perfect Multi-Line Sketchpad Console Shortcut ---
            // --- Pixel-Perfect, Color-Corrected Sketchpad Console ---
            // --- Pixel-Perfect, Color-Corrected Sketchpad Console Trigger ---
            if (currentLineText === '::draw') {
                e.preventDefault();
                playAeroClickSound(750, 0.12);
                
                // 1. Build the main parent box wrapper (Layout Chassis)
                const consoleWrapper = document.createElement('div');
                consoleWrapper.className = 'aero-draw-console';
                consoleWrapper.setAttribute('contenteditable', 'false'); // Secures parent frame border limits
                
                // 2. Build the top tool dashboard deck strip
                const dashboard = document.createElement('div');
                dashboard.className = 'draw-console-dashboard';
                
                const leftCluster = document.createElement('div');
                leftCluster.className = 'draw-tool-cluster';
                leftCluster.innerHTML = `<label>Color:</label>`;
                
                const colorPicker = document.createElement('input');
                colorPicker.type = 'color';
                colorPicker.className = 'draw-picker-orb';
                colorPicker.value = '#0369a1'; // Set signature sky blue theme color out of the box
                leftCluster.appendChild(colorPicker);
                
                leftCluster.innerHTML += `<label style="margin-left:8px;">Size:</label>
                                         <input type="range" class="draw-slider-fluid brush-size-slider" min="1" max="20" value="4">`;
                
                const rightCluster = document.createElement('div');
                rightCluster.className = 'draw-tool-cluster';
                rightCluster.innerHTML = `<label>Opacity:</label>
                                          <input type="range" class="draw-slider-fluid brush-opacity-slider" min="1" max="100" value="100">`;
                
                const clearBtn = document.createElement('button');
                clearBtn.className = 'draw-clear-orb';
                clearBtn.innerText = 'CLEAR';
                rightCluster.appendChild(clearBtn);
                
                dashboard.appendChild(leftCluster);
                dashboard.appendChild(rightCluster);
                
                // 3. Build the hardware canvas node element with fixed resolution bounds
                const paintCanvas = document.createElement('canvas');
                paintCanvas.className = 'draw-surface-canvas';
                paintCanvas.width = 540;  // Direct coordinate resolution assignments stop stretching artifacts
                paintCanvas.height = 180; 
                
                consoleWrapper.appendChild(dashboard);
                consoleWrapper.appendChild(paintCanvas);
                
                // Clear out the raw typed trigger characters from the line track node right before insertion
                textNode.nodeValue = beforeText; 
                range.insertNode(consoleWrapper);
                
                // 4. Initialize Core HTML5 2D Graphics Context Operations
                const ctx = paintCanvas.getContext('2d');
                ctx.lineCap = 'round';
                ctx.lineJoin = 'round';
                
                let isDrawing = false;
                let lastX = 0;
                let lastY = 0;
                
                // Hardware calculation matrix to synchronize your exact mouse cursor tip positions
                function getMouseCoordinates(evt) {
                    const rect = paintCanvas.getBoundingClientRect();
                    return {
                        x: (evt.clientX - rect.left) * (paintCanvas.width / rect.width),
                        y: (evt.clientY - rect.top) * (paintCanvas.height / rect.height)
                    };
                }
                
                // Track draw loop vectors sequentially on mouse events
                paintCanvas.addEventListener('mousedown', function(evt) {
                    isDrawing = true;
                    const coords = getMouseCoordinates(evt);
                    lastX = coords.x;
                    lastY = coords.y;
                });
                
                paintCanvas.addEventListener('mousemove', function(evt) {
                    if (!isDrawing) return;
                    
                    const coords = getMouseCoordinates(evt);
                    
                    const sizeSlider = consoleWrapper.querySelector('.brush-size-slider');
                    const opacitySlider = consoleWrapper.querySelector('.brush-opacity-slider');
                    
                    // PULL COLOR SELECTION DYNAMICALLY: Fixes color-locking failure bug
                    const baseHexColor = colorPicker.value;
                    const alphaValue = opacitySlider.value / 100;
                    
                    // Convert hex to rgb smoothly inline on every frame movement loop tick
                    const r = parseInt(baseHexColor.slice(1, 3), 16);
                    const g = parseInt(baseHexColor.slice(3, 5), 16);
                    const b = parseInt(baseHexColor.slice(5, 7), 16);
                    
                    ctx.beginPath();
                    ctx.moveTo(lastX, lastY);
                    ctx.lineTo(coords.x, coords.y);
                    
                    ctx.strokeStyle = `rgba(${r}, ${g}, ${b}, ${alphaValue})`;
                    ctx.lineWidth = sizeSlider.value;
                    ctx.stroke();
                    
                    lastX = coords.x;
                    lastY = coords.y;
                });
                
                paintCanvas.addEventListener('mouseup', function() { isDrawing = false; });
                paintCanvas.addEventListener('mouseleave', function() { isDrawing = false; });
                
                clearBtn.addEventListener('click', function() {
                    playAeroClickSound(350, 0.1);
                    ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height);
                });
                
                // 5. Append trailing character text spacer element node to anchor your blinking cursor below the block element
                const targetNode = document.createTextNode('\u200B ');
                consoleWrapper.parentNode.insertBefore(targetNode, consoleWrapper.nextSibling);
                
                const newRange = document.createRange();
                newRange.setStart(targetNode, 1);
                newRange.collapse(true);
                selection.removeAllRanges();
                selection.addRange(newRange);
                return;
            }

        }
        // --- SECTION B: Inline Saturated Formatting Definition Matrix ---
        // Only Space or Enter compile a macro (any other key used to fire it mid-typing, e.g. "**" + "b")!
        if (e.key !== ' ' && e.key !== 'Enter') return;
        // ``` fences: nothing on a fenced line (or between fences, even many lines apart) is ever formatted!
        if (/```/.test(rawNodeTextValue) || (window.kdDoc && kdDoc.inFence && kdDoc.inFence(textNode, canvas))) return;
        const definitions = [
            { open: '++R=}', close: '++', className: 'gel-mkdouble-chip gel-aero-red' },
            { open: '++O=}', close: '++', className: 'gel-mkdouble-chip gel-aero-orange' },
            { open: '++GL=}', close: '++', className: 'gel-mkdouble-chip gel-aero-gold' },
            { open: '++Y=}', close: '++', className: 'gel-mkdouble-chip gel-aero-yellow' },
            { open: '++L=}', close: '++', className: 'gel-mkdouble-chip gel-aero-lime' },
            { open: '++G=}', close: '++', className: 'gel-mkdouble-chip gel-aero-green' },
            { open: '++TU=}', close: '++', className: 'gel-mkdouble-chip gel-aero-turquoise' },
            { open: '++T=}', close: '++', className: 'gel-mkdouble-chip gel-aero-teal' },
            { open: '++C=}', close: '++', className: 'gel-mkdouble-chip gel-aero-cyan' },
            { open: '++B=}', close: '++', className: 'gel-mkdouble-chip gel-aero-blue' },
            { open: '++PR=}', close: '++', className: 'gel-mkdouble-chip gel-aero-purple' },
            { open: '++PK=}', close: '++', className: 'gel-mkdouble-chip gel-aero-pink' },
            { open: '++W=}', close: '++', className: 'gel-mkdouble-chip gel-aero-white' },
            { open: '++FG=}', close: '++', className: 'gel-mkdouble-chip gel-aero-fog' },
            { open: '++SL=}', close: '++', className: 'gel-mkdouble-chip gel-aero-slate' },
            { open: '++BK=}', close: '++', className: 'gel-mkdouble-chip gel-aero-black' },
            { open: '++R~}', close: '++', className: 'gel-mkchisel-chip gel-aero-red' },
            { open: '++O~}', close: '++', className: 'gel-mkchisel-chip gel-aero-orange' },
            { open: '++GL~}', close: '++', className: 'gel-mkchisel-chip gel-aero-gold' },
            { open: '++Y~}', close: '++', className: 'gel-mkchisel-chip gel-aero-yellow' },
            { open: '++L~}', close: '++', className: 'gel-mkchisel-chip gel-aero-lime' },
            { open: '++G~}', close: '++', className: 'gel-mkchisel-chip gel-aero-green' },
            { open: '++TU~}', close: '++', className: 'gel-mkchisel-chip gel-aero-turquoise' },
            { open: '++T~}', close: '++', className: 'gel-mkchisel-chip gel-aero-teal' },
            { open: '++C~}', close: '++', className: 'gel-mkchisel-chip gel-aero-cyan' },
            { open: '++B~}', close: '++', className: 'gel-mkchisel-chip gel-aero-blue' },
            { open: '++PR~}', close: '++', className: 'gel-mkchisel-chip gel-aero-purple' },
            { open: '++PK~}', close: '++', className: 'gel-mkchisel-chip gel-aero-pink' },
            { open: '++W~}', close: '++', className: 'gel-mkchisel-chip gel-aero-white' },
            { open: '++FG~}', close: '++', className: 'gel-mkchisel-chip gel-aero-fog' },
            { open: '++SL~}', close: '++', className: 'gel-mkchisel-chip gel-aero-slate' },
            { open: '++BK~}', close: '++', className: 'gel-mkchisel-chip gel-aero-black' },
            { open: '++R^}', close: '++', className: 'gel-mkbrush-chip gel-aero-red' },
            { open: '++O^}', close: '++', className: 'gel-mkbrush-chip gel-aero-orange' },
            { open: '++GL^}', close: '++', className: 'gel-mkbrush-chip gel-aero-gold' },
            { open: '++Y^}', close: '++', className: 'gel-mkbrush-chip gel-aero-yellow' },
            { open: '++L^}', close: '++', className: 'gel-mkbrush-chip gel-aero-lime' },
            { open: '++G^}', close: '++', className: 'gel-mkbrush-chip gel-aero-green' },
            { open: '++TU^}', close: '++', className: 'gel-mkbrush-chip gel-aero-turquoise' },
            { open: '++T^}', close: '++', className: 'gel-mkbrush-chip gel-aero-teal' },
            { open: '++C^}', close: '++', className: 'gel-mkbrush-chip gel-aero-cyan' },
            { open: '++B^}', close: '++', className: 'gel-mkbrush-chip gel-aero-blue' },
            { open: '++PR^}', close: '++', className: 'gel-mkbrush-chip gel-aero-purple' },
            { open: '++PK^}', close: '++', className: 'gel-mkbrush-chip gel-aero-pink' },
            { open: '++W^}', close: '++', className: 'gel-mkbrush-chip gel-aero-white' },
            { open: '++FG^}', close: '++', className: 'gel-mkbrush-chip gel-aero-fog' },
            { open: '++SL^}', close: '++', className: 'gel-mkbrush-chip gel-aero-slate' },
            { open: '++BK^}', close: '++', className: 'gel-mkbrush-chip gel-aero-black' },
            { open: '++R!}', close: '++', className: 'gel-mktorn-chip gel-aero-red' },
            { open: '++O!}', close: '++', className: 'gel-mktorn-chip gel-aero-orange' },
            { open: '++GL!}', close: '++', className: 'gel-mktorn-chip gel-aero-gold' },
            { open: '++Y!}', close: '++', className: 'gel-mktorn-chip gel-aero-yellow' },
            { open: '++L!}', close: '++', className: 'gel-mktorn-chip gel-aero-lime' },
            { open: '++G!}', close: '++', className: 'gel-mktorn-chip gel-aero-green' },
            { open: '++TU!}', close: '++', className: 'gel-mktorn-chip gel-aero-turquoise' },
            { open: '++T!}', close: '++', className: 'gel-mktorn-chip gel-aero-teal' },
            { open: '++C!}', close: '++', className: 'gel-mktorn-chip gel-aero-cyan' },
            { open: '++B!}', close: '++', className: 'gel-mktorn-chip gel-aero-blue' },
            { open: '++PR!}', close: '++', className: 'gel-mktorn-chip gel-aero-purple' },
            { open: '++PK!}', close: '++', className: 'gel-mktorn-chip gel-aero-pink' },
            { open: '++W!}', close: '++', className: 'gel-mktorn-chip gel-aero-white' },
            { open: '++FG!}', close: '++', className: 'gel-mktorn-chip gel-aero-fog' },
            { open: '++SL!}', close: '++', className: 'gel-mktorn-chip gel-aero-slate' },
            { open: '++BK!}', close: '++', className: 'gel-mktorn-chip gel-aero-black' },
            { open: '++R%}', close: '++', className: 'gel-mkpencil-chip gel-aero-red' },
            { open: '++O%}', close: '++', className: 'gel-mkpencil-chip gel-aero-orange' },
            { open: '++GL%}', close: '++', className: 'gel-mkpencil-chip gel-aero-gold' },
            { open: '++Y%}', close: '++', className: 'gel-mkpencil-chip gel-aero-yellow' },
            { open: '++L%}', close: '++', className: 'gel-mkpencil-chip gel-aero-lime' },
            { open: '++G%}', close: '++', className: 'gel-mkpencil-chip gel-aero-green' },
            { open: '++TU%}', close: '++', className: 'gel-mkpencil-chip gel-aero-turquoise' },
            { open: '++T%}', close: '++', className: 'gel-mkpencil-chip gel-aero-teal' },
            { open: '++C%}', close: '++', className: 'gel-mkpencil-chip gel-aero-cyan' },
            { open: '++B%}', close: '++', className: 'gel-mkpencil-chip gel-aero-blue' },
            { open: '++PR%}', close: '++', className: 'gel-mkpencil-chip gel-aero-purple' },
            { open: '++PK%}', close: '++', className: 'gel-mkpencil-chip gel-aero-pink' },
            { open: '++W%}', close: '++', className: 'gel-mkpencil-chip gel-aero-white' },
            { open: '++FG%}', close: '++', className: 'gel-mkpencil-chip gel-aero-fog' },
            { open: '++SL%}', close: '++', className: 'gel-mkpencil-chip gel-aero-slate' },
            { open: '++BK%}', close: '++', className: 'gel-mkpencil-chip gel-aero-black' },
            { open: '++R?}', close: '++', className: 'gel-mkdash-chip gel-aero-red' },
            { open: '++O?}', close: '++', className: 'gel-mkdash-chip gel-aero-orange' },
            { open: '++GL?}', close: '++', className: 'gel-mkdash-chip gel-aero-gold' },
            { open: '++Y?}', close: '++', className: 'gel-mkdash-chip gel-aero-yellow' },
            { open: '++L?}', close: '++', className: 'gel-mkdash-chip gel-aero-lime' },
            { open: '++G?}', close: '++', className: 'gel-mkdash-chip gel-aero-green' },
            { open: '++TU?}', close: '++', className: 'gel-mkdash-chip gel-aero-turquoise' },
            { open: '++T?}', close: '++', className: 'gel-mkdash-chip gel-aero-teal' },
            { open: '++C?}', close: '++', className: 'gel-mkdash-chip gel-aero-cyan' },
            { open: '++B?}', close: '++', className: 'gel-mkdash-chip gel-aero-blue' },
            { open: '++PR?}', close: '++', className: 'gel-mkdash-chip gel-aero-purple' },
            { open: '++PK?}', close: '++', className: 'gel-mkdash-chip gel-aero-pink' },
            { open: '++W?}', close: '++', className: 'gel-mkdash-chip gel-aero-white' },
            { open: '++FG?}', close: '++', className: 'gel-mkdash-chip gel-aero-fog' },
            { open: '++SL?}', close: '++', className: 'gel-mkdash-chip gel-aero-slate' },
            { open: '++BK?}', close: '++', className: 'gel-mkdash-chip gel-aero-black' },
            { open: '++R*}', close: '++', className: 'gel-mkneon-chip gel-aero-red' },
            { open: '++O*}', close: '++', className: 'gel-mkneon-chip gel-aero-orange' },
            { open: '++GL*}', close: '++', className: 'gel-mkneon-chip gel-aero-gold' },
            { open: '++Y*}', close: '++', className: 'gel-mkneon-chip gel-aero-yellow' },
            { open: '++L*}', close: '++', className: 'gel-mkneon-chip gel-aero-lime' },
            { open: '++G*}', close: '++', className: 'gel-mkneon-chip gel-aero-green' },
            { open: '++TU*}', close: '++', className: 'gel-mkneon-chip gel-aero-turquoise' },
            { open: '++T*}', close: '++', className: 'gel-mkneon-chip gel-aero-teal' },
            { open: '++C*}', close: '++', className: 'gel-mkneon-chip gel-aero-cyan' },
            { open: '++B*}', close: '++', className: 'gel-mkneon-chip gel-aero-blue' },
            { open: '++PR*}', close: '++', className: 'gel-mkneon-chip gel-aero-purple' },
            { open: '++PK*}', close: '++', className: 'gel-mkneon-chip gel-aero-pink' },
            { open: '++W*}', close: '++', className: 'gel-mkneon-chip gel-aero-white' },
            { open: '++FG*}', close: '++', className: 'gel-mkneon-chip gel-aero-fog' },
            { open: '++SL*}', close: '++', className: 'gel-mkneon-chip gel-aero-slate' },
            { open: '++BK*}', close: '++', className: 'gel-mkneon-chip gel-aero-black' },
            { open: '++R#}', close: '++', className: 'gel-mkwash-chip gel-aero-red' },
            { open: '++O#}', close: '++', className: 'gel-mkwash-chip gel-aero-orange' },
            { open: '++GL#}', close: '++', className: 'gel-mkwash-chip gel-aero-gold' },
            { open: '++Y#}', close: '++', className: 'gel-mkwash-chip gel-aero-yellow' },
            { open: '++L#}', close: '++', className: 'gel-mkwash-chip gel-aero-lime' },
            { open: '++G#}', close: '++', className: 'gel-mkwash-chip gel-aero-green' },
            { open: '++TU#}', close: '++', className: 'gel-mkwash-chip gel-aero-turquoise' },
            { open: '++T#}', close: '++', className: 'gel-mkwash-chip gel-aero-teal' },
            { open: '++C#}', close: '++', className: 'gel-mkwash-chip gel-aero-cyan' },
            { open: '++B#}', close: '++', className: 'gel-mkwash-chip gel-aero-blue' },
            { open: '++PR#}', close: '++', className: 'gel-mkwash-chip gel-aero-purple' },
            { open: '++PK#}', close: '++', className: 'gel-mkwash-chip gel-aero-pink' },
            { open: '++W#}', close: '++', className: 'gel-mkwash-chip gel-aero-white' },
            { open: '++FG#}', close: '++', className: 'gel-mkwash-chip gel-aero-fog' },
            { open: '++SL#}', close: '++', className: 'gel-mkwash-chip gel-aero-slate' },
            { open: '++BK#}', close: '++', className: 'gel-mkwash-chip gel-aero-black' },
            { open: '++R-}', close: '++', className: 'gel-mkcross-chip gel-aero-red' },
            { open: '++O-}', close: '++', className: 'gel-mkcross-chip gel-aero-orange' },
            { open: '++GL-}', close: '++', className: 'gel-mkcross-chip gel-aero-gold' },
            { open: '++Y-}', close: '++', className: 'gel-mkcross-chip gel-aero-yellow' },
            { open: '++L-}', close: '++', className: 'gel-mkcross-chip gel-aero-lime' },
            { open: '++G-}', close: '++', className: 'gel-mkcross-chip gel-aero-green' },
            { open: '++TU-}', close: '++', className: 'gel-mkcross-chip gel-aero-turquoise' },
            { open: '++T-}', close: '++', className: 'gel-mkcross-chip gel-aero-teal' },
            { open: '++C-}', close: '++', className: 'gel-mkcross-chip gel-aero-cyan' },
            { open: '++B-}', close: '++', className: 'gel-mkcross-chip gel-aero-blue' },
            { open: '++PR-}', close: '++', className: 'gel-mkcross-chip gel-aero-purple' },
            { open: '++PK-}', close: '++', className: 'gel-mkcross-chip gel-aero-pink' },
            { open: '++W-}', close: '++', className: 'gel-mkcross-chip gel-aero-white' },
            { open: '++FG-}', close: '++', className: 'gel-mkcross-chip gel-aero-fog' },
            { open: '++SL-}', close: '++', className: 'gel-mkcross-chip gel-aero-slate' },
            { open: '++BK-}', close: '++', className: 'gel-mkcross-chip gel-aero-black' },
            { open: '++R/}', close: '++', className: 'gel-mkdog-chip gel-aero-red' },
            { open: '++O/}', close: '++', className: 'gel-mkdog-chip gel-aero-orange' },
            { open: '++GL/}', close: '++', className: 'gel-mkdog-chip gel-aero-gold' },
            { open: '++Y/}', close: '++', className: 'gel-mkdog-chip gel-aero-yellow' },
            { open: '++L/}', close: '++', className: 'gel-mkdog-chip gel-aero-lime' },
            { open: '++G/}', close: '++', className: 'gel-mkdog-chip gel-aero-green' },
            { open: '++TU/}', close: '++', className: 'gel-mkdog-chip gel-aero-turquoise' },
            { open: '++T/}', close: '++', className: 'gel-mkdog-chip gel-aero-teal' },
            { open: '++C/}', close: '++', className: 'gel-mkdog-chip gel-aero-cyan' },
            { open: '++B/}', close: '++', className: 'gel-mkdog-chip gel-aero-blue' },
            { open: '++PR/}', close: '++', className: 'gel-mkdog-chip gel-aero-purple' },
            { open: '++PK/}', close: '++', className: 'gel-mkdog-chip gel-aero-pink' },
            { open: '++W/}', close: '++', className: 'gel-mkdog-chip gel-aero-white' },
            { open: '++FG/}', close: '++', className: 'gel-mkdog-chip gel-aero-fog' },
            { open: '++SL/}', close: '++', className: 'gel-mkdog-chip gel-aero-slate' },
            { open: '++BK/}', close: '++', className: 'gel-mkdog-chip gel-aero-black' },
            { open: '++R.}', close: '++', className: 'gel-mkpin-chip gel-aero-red' },
            { open: '++O.}', close: '++', className: 'gel-mkpin-chip gel-aero-orange' },
            { open: '++GL.}', close: '++', className: 'gel-mkpin-chip gel-aero-gold' },
            { open: '++Y.}', close: '++', className: 'gel-mkpin-chip gel-aero-yellow' },
            { open: '++L.}', close: '++', className: 'gel-mkpin-chip gel-aero-lime' },
            { open: '++G.}', close: '++', className: 'gel-mkpin-chip gel-aero-green' },
            { open: '++TU.}', close: '++', className: 'gel-mkpin-chip gel-aero-turquoise' },
            { open: '++T.}', close: '++', className: 'gel-mkpin-chip gel-aero-teal' },
            { open: '++C.}', close: '++', className: 'gel-mkpin-chip gel-aero-cyan' },
            { open: '++B.}', close: '++', className: 'gel-mkpin-chip gel-aero-blue' },
            { open: '++PR.}', close: '++', className: 'gel-mkpin-chip gel-aero-purple' },
            { open: '++PK.}', close: '++', className: 'gel-mkpin-chip gel-aero-pink' },
            { open: '++W.}', close: '++', className: 'gel-mkpin-chip gel-aero-white' },
            { open: '++FG.}', close: '++', className: 'gel-mkpin-chip gel-aero-fog' },
            { open: '++SL.}', close: '++', className: 'gel-mkpin-chip gel-aero-slate' },
            { open: '++BK.}', close: '++', className: 'gel-mkpin-chip gel-aero-black' },
            { open: '++R,}', close: '++', className: 'gel-mkstamp-chip gel-aero-red' },
            { open: '++O,}', close: '++', className: 'gel-mkstamp-chip gel-aero-orange' },
            { open: '++GL,}', close: '++', className: 'gel-mkstamp-chip gel-aero-gold' },
            { open: '++Y,}', close: '++', className: 'gel-mkstamp-chip gel-aero-yellow' },
            { open: '++L,}', close: '++', className: 'gel-mkstamp-chip gel-aero-lime' },
            { open: '++G,}', close: '++', className: 'gel-mkstamp-chip gel-aero-green' },
            { open: '++TU,}', close: '++', className: 'gel-mkstamp-chip gel-aero-turquoise' },
            { open: '++T,}', close: '++', className: 'gel-mkstamp-chip gel-aero-teal' },
            { open: '++C,}', close: '++', className: 'gel-mkstamp-chip gel-aero-cyan' },
            { open: '++B,}', close: '++', className: 'gel-mkstamp-chip gel-aero-blue' },
            { open: '++PR,}', close: '++', className: 'gel-mkstamp-chip gel-aero-purple' },
            { open: '++PK,}', close: '++', className: 'gel-mkstamp-chip gel-aero-pink' },
            { open: '++W,}', close: '++', className: 'gel-mkstamp-chip gel-aero-white' },
            { open: '++FG,}', close: '++', className: 'gel-mkstamp-chip gel-aero-fog' },
            { open: '++SL,}', close: '++', className: 'gel-mkstamp-chip gel-aero-slate' },
            { open: '++BK,}', close: '++', className: 'gel-mkstamp-chip gel-aero-black' },
            { open: '++R;}', close: '++', className: 'gel-mktriple-chip gel-aero-red' },
            { open: '++O;}', close: '++', className: 'gel-mktriple-chip gel-aero-orange' },
            { open: '++GL;}', close: '++', className: 'gel-mktriple-chip gel-aero-gold' },
            { open: '++Y;}', close: '++', className: 'gel-mktriple-chip gel-aero-yellow' },
            { open: '++L;}', close: '++', className: 'gel-mktriple-chip gel-aero-lime' },
            { open: '++G;}', close: '++', className: 'gel-mktriple-chip gel-aero-green' },
            { open: '++TU;}', close: '++', className: 'gel-mktriple-chip gel-aero-turquoise' },
            { open: '++T;}', close: '++', className: 'gel-mktriple-chip gel-aero-teal' },
            { open: '++C;}', close: '++', className: 'gel-mktriple-chip gel-aero-cyan' },
            { open: '++B;}', close: '++', className: 'gel-mktriple-chip gel-aero-blue' },
            { open: '++PR;}', close: '++', className: 'gel-mktriple-chip gel-aero-purple' },
            { open: '++PK;}', close: '++', className: 'gel-mktriple-chip gel-aero-pink' },
            { open: '++W;}', close: '++', className: 'gel-mktriple-chip gel-aero-white' },
            { open: '++FG;}', close: '++', className: 'gel-mktriple-chip gel-aero-fog' },
            { open: '++SL;}', close: '++', className: 'gel-mktriple-chip gel-aero-slate' },
            { open: '++BK;}', close: '++', className: 'gel-mktriple-chip gel-aero-black' },
            { open: '++R&}', close: '++', className: 'gel-mkbracket-chip gel-aero-red' },
            { open: '++O&}', close: '++', className: 'gel-mkbracket-chip gel-aero-orange' },
            { open: '++GL&}', close: '++', className: 'gel-mkbracket-chip gel-aero-gold' },
            { open: '++Y&}', close: '++', className: 'gel-mkbracket-chip gel-aero-yellow' },
            { open: '++L&}', close: '++', className: 'gel-mkbracket-chip gel-aero-lime' },
            { open: '++G&}', close: '++', className: 'gel-mkbracket-chip gel-aero-green' },
            { open: '++TU&}', close: '++', className: 'gel-mkbracket-chip gel-aero-turquoise' },
            { open: '++T&}', close: '++', className: 'gel-mkbracket-chip gel-aero-teal' },
            { open: '++C&}', close: '++', className: 'gel-mkbracket-chip gel-aero-cyan' },
            { open: '++B&}', close: '++', className: 'gel-mkbracket-chip gel-aero-blue' },
            { open: '++PR&}', close: '++', className: 'gel-mkbracket-chip gel-aero-purple' },
            { open: '++PK&}', close: '++', className: 'gel-mkbracket-chip gel-aero-pink' },
            { open: '++W&}', close: '++', className: 'gel-mkbracket-chip gel-aero-white' },
            { open: '++FG&}', close: '++', className: 'gel-mkbracket-chip gel-aero-fog' },
            { open: '++SL&}', close: '++', className: 'gel-mkbracket-chip gel-aero-slate' },
            { open: '++BK&}', close: '++', className: 'gel-mkbracket-chip gel-aero-black' },
            { open: '++R+}', close: '++', className: 'gel-mkblot-chip gel-aero-red' },
            { open: '++O+}', close: '++', className: 'gel-mkblot-chip gel-aero-orange' },
            { open: '++GL+}', close: '++', className: 'gel-mkblot-chip gel-aero-gold' },
            { open: '++Y+}', close: '++', className: 'gel-mkblot-chip gel-aero-yellow' },
            { open: '++L+}', close: '++', className: 'gel-mkblot-chip gel-aero-lime' },
            { open: '++G+}', close: '++', className: 'gel-mkblot-chip gel-aero-green' },
            { open: '++TU+}', close: '++', className: 'gel-mkblot-chip gel-aero-turquoise' },
            { open: '++T+}', close: '++', className: 'gel-mkblot-chip gel-aero-teal' },
            { open: '++C+}', close: '++', className: 'gel-mkblot-chip gel-aero-cyan' },
            { open: '++B+}', close: '++', className: 'gel-mkblot-chip gel-aero-blue' },
            { open: '++PR+}', close: '++', className: 'gel-mkblot-chip gel-aero-purple' },
            { open: '++PK+}', close: '++', className: 'gel-mkblot-chip gel-aero-pink' },
            { open: '++W+}', close: '++', className: 'gel-mkblot-chip gel-aero-white' },
            { open: '++FG+}', close: '++', className: 'gel-mkblot-chip gel-aero-fog' },
            { open: '++SL+}', close: '++', className: 'gel-mkblot-chip gel-aero-slate' },
            { open: '++BK+}', close: '++', className: 'gel-mkblot-chip gel-aero-black' },
            { open: '++R$}', close: '++', className: 'gel-mksweep-chip gel-aero-red' },
            { open: '++O$}', close: '++', className: 'gel-mksweep-chip gel-aero-orange' },
            { open: '++GL$}', close: '++', className: 'gel-mksweep-chip gel-aero-gold' },
            { open: '++Y$}', close: '++', className: 'gel-mksweep-chip gel-aero-yellow' },
            { open: '++L$}', close: '++', className: 'gel-mksweep-chip gel-aero-lime' },
            { open: '++G$}', close: '++', className: 'gel-mksweep-chip gel-aero-green' },
            { open: '++TU$}', close: '++', className: 'gel-mksweep-chip gel-aero-turquoise' },
            { open: '++T$}', close: '++', className: 'gel-mksweep-chip gel-aero-teal' },
            { open: '++C$}', close: '++', className: 'gel-mksweep-chip gel-aero-cyan' },
            { open: '++B$}', close: '++', className: 'gel-mksweep-chip gel-aero-blue' },
            { open: '++PR$}', close: '++', className: 'gel-mksweep-chip gel-aero-purple' },
            { open: '++PK$}', close: '++', className: 'gel-mksweep-chip gel-aero-pink' },
            { open: '++W$}', close: '++', className: 'gel-mksweep-chip gel-aero-white' },
            { open: '++FG$}', close: '++', className: 'gel-mksweep-chip gel-aero-fog' },
            { open: '++SL$}', close: '++', className: 'gel-mksweep-chip gel-aero-slate' },
            { open: '++BK$}', close: '++', className: 'gel-mksweep-chip gel-aero-black' },
            { open: '++R@}', close: '++', className: 'gel-mksweepr-chip gel-aero-red' },
            { open: '++O@}', close: '++', className: 'gel-mksweepr-chip gel-aero-orange' },
            { open: '++GL@}', close: '++', className: 'gel-mksweepr-chip gel-aero-gold' },
            { open: '++Y@}', close: '++', className: 'gel-mksweepr-chip gel-aero-yellow' },
            { open: '++L@}', close: '++', className: 'gel-mksweepr-chip gel-aero-lime' },
            { open: '++G@}', close: '++', className: 'gel-mksweepr-chip gel-aero-green' },
            { open: '++TU@}', close: '++', className: 'gel-mksweepr-chip gel-aero-turquoise' },
            { open: '++T@}', close: '++', className: 'gel-mksweepr-chip gel-aero-teal' },
            { open: '++C@}', close: '++', className: 'gel-mksweepr-chip gel-aero-cyan' },
            { open: '++B@}', close: '++', className: 'gel-mksweepr-chip gel-aero-blue' },
            { open: '++PR@}', close: '++', className: 'gel-mksweepr-chip gel-aero-purple' },
            { open: '++PK@}', close: '++', className: 'gel-mksweepr-chip gel-aero-pink' },
            { open: '++W@}', close: '++', className: 'gel-mksweepr-chip gel-aero-white' },
            { open: '++FG@}', close: '++', className: 'gel-mksweepr-chip gel-aero-fog' },
            { open: '++SL@}', close: '++', className: 'gel-mksweepr-chip gel-aero-slate' },
            { open: '++BK@}', close: '++', className: 'gel-mksweepr-chip gel-aero-black' },
            { open: '++R_}', close: '++', className: 'gel-mkcandy-chip gel-aero-red' },
            { open: '++O_}', close: '++', className: 'gel-mkcandy-chip gel-aero-orange' },
            { open: '++GL_}', close: '++', className: 'gel-mkcandy-chip gel-aero-gold' },
            { open: '++Y_}', close: '++', className: 'gel-mkcandy-chip gel-aero-yellow' },
            { open: '++L_}', close: '++', className: 'gel-mkcandy-chip gel-aero-lime' },
            { open: '++G_}', close: '++', className: 'gel-mkcandy-chip gel-aero-green' },
            { open: '++TU_}', close: '++', className: 'gel-mkcandy-chip gel-aero-turquoise' },
            { open: '++T_}', close: '++', className: 'gel-mkcandy-chip gel-aero-teal' },
            { open: '++C_}', close: '++', className: 'gel-mkcandy-chip gel-aero-cyan' },
            { open: '++B_}', close: '++', className: 'gel-mkcandy-chip gel-aero-blue' },
            { open: '++PR_}', close: '++', className: 'gel-mkcandy-chip gel-aero-purple' },
            { open: '++PK_}', close: '++', className: 'gel-mkcandy-chip gel-aero-pink' },
            { open: '++W_}', close: '++', className: 'gel-mkcandy-chip gel-aero-white' },
            { open: '++FG_}', close: '++', className: 'gel-mkcandy-chip gel-aero-fog' },
            { open: '++SL_}', close: '++', className: 'gel-mkcandy-chip gel-aero-slate' },
            { open: '++BK_}', close: '++', className: 'gel-mkcandy-chip gel-aero-black' },
            { open: '++R1}', close: '++', className: 'gel-mkruled-chip gel-aero-red' },
            { open: '++O1}', close: '++', className: 'gel-mkruled-chip gel-aero-orange' },
            { open: '++GL1}', close: '++', className: 'gel-mkruled-chip gel-aero-gold' },
            { open: '++Y1}', close: '++', className: 'gel-mkruled-chip gel-aero-yellow' },
            { open: '++L1}', close: '++', className: 'gel-mkruled-chip gel-aero-lime' },
            { open: '++G1}', close: '++', className: 'gel-mkruled-chip gel-aero-green' },
            { open: '++TU1}', close: '++', className: 'gel-mkruled-chip gel-aero-turquoise' },
            { open: '++T1}', close: '++', className: 'gel-mkruled-chip gel-aero-teal' },
            { open: '++C1}', close: '++', className: 'gel-mkruled-chip gel-aero-cyan' },
            { open: '++B1}', close: '++', className: 'gel-mkruled-chip gel-aero-blue' },
            { open: '++PR1}', close: '++', className: 'gel-mkruled-chip gel-aero-purple' },
            { open: '++PK1}', close: '++', className: 'gel-mkruled-chip gel-aero-pink' },
            { open: '++W1}', close: '++', className: 'gel-mkruled-chip gel-aero-white' },
            { open: '++FG1}', close: '++', className: 'gel-mkruled-chip gel-aero-fog' },
            { open: '++SL1}', close: '++', className: 'gel-mkruled-chip gel-aero-slate' },
            { open: '++BK1}', close: '++', className: 'gel-mkruled-chip gel-aero-black' },
            { open: '++R2}', close: '++', className: 'gel-mkgrid-chip gel-aero-red' },
            { open: '++O2}', close: '++', className: 'gel-mkgrid-chip gel-aero-orange' },
            { open: '++GL2}', close: '++', className: 'gel-mkgrid-chip gel-aero-gold' },
            { open: '++Y2}', close: '++', className: 'gel-mkgrid-chip gel-aero-yellow' },
            { open: '++L2}', close: '++', className: 'gel-mkgrid-chip gel-aero-lime' },
            { open: '++G2}', close: '++', className: 'gel-mkgrid-chip gel-aero-green' },
            { open: '++TU2}', close: '++', className: 'gel-mkgrid-chip gel-aero-turquoise' },
            { open: '++T2}', close: '++', className: 'gel-mkgrid-chip gel-aero-teal' },
            { open: '++C2}', close: '++', className: 'gel-mkgrid-chip gel-aero-cyan' },
            { open: '++B2}', close: '++', className: 'gel-mkgrid-chip gel-aero-blue' },
            { open: '++PR2}', close: '++', className: 'gel-mkgrid-chip gel-aero-purple' },
            { open: '++PK2}', close: '++', className: 'gel-mkgrid-chip gel-aero-pink' },
            { open: '++W2}', close: '++', className: 'gel-mkgrid-chip gel-aero-white' },
            { open: '++FG2}', close: '++', className: 'gel-mkgrid-chip gel-aero-fog' },
            { open: '++SL2}', close: '++', className: 'gel-mkgrid-chip gel-aero-slate' },
            { open: '++BK2}', close: '++', className: 'gel-mkgrid-chip gel-aero-black' },
            { open: '++R3}', close: '++', className: 'gel-mkdots-chip gel-aero-red' },
            { open: '++O3}', close: '++', className: 'gel-mkdots-chip gel-aero-orange' },
            { open: '++GL3}', close: '++', className: 'gel-mkdots-chip gel-aero-gold' },
            { open: '++Y3}', close: '++', className: 'gel-mkdots-chip gel-aero-yellow' },
            { open: '++L3}', close: '++', className: 'gel-mkdots-chip gel-aero-lime' },
            { open: '++G3}', close: '++', className: 'gel-mkdots-chip gel-aero-green' },
            { open: '++TU3}', close: '++', className: 'gel-mkdots-chip gel-aero-turquoise' },
            { open: '++T3}', close: '++', className: 'gel-mkdots-chip gel-aero-teal' },
            { open: '++C3}', close: '++', className: 'gel-mkdots-chip gel-aero-cyan' },
            { open: '++B3}', close: '++', className: 'gel-mkdots-chip gel-aero-blue' },
            { open: '++PR3}', close: '++', className: 'gel-mkdots-chip gel-aero-purple' },
            { open: '++PK3}', close: '++', className: 'gel-mkdots-chip gel-aero-pink' },
            { open: '++W3}', close: '++', className: 'gel-mkdots-chip gel-aero-white' },
            { open: '++FG3}', close: '++', className: 'gel-mkdots-chip gel-aero-fog' },
            { open: '++SL3}', close: '++', className: 'gel-mkdots-chip gel-aero-slate' },
            { open: '++BK3}', close: '++', className: 'gel-mkdots-chip gel-aero-black' },
            { open: '++R4}', close: '++', className: 'gel-mkzig-chip gel-aero-red' },
            { open: '++O4}', close: '++', className: 'gel-mkzig-chip gel-aero-orange' },
            { open: '++GL4}', close: '++', className: 'gel-mkzig-chip gel-aero-gold' },
            { open: '++Y4}', close: '++', className: 'gel-mkzig-chip gel-aero-yellow' },
            { open: '++L4}', close: '++', className: 'gel-mkzig-chip gel-aero-lime' },
            { open: '++G4}', close: '++', className: 'gel-mkzig-chip gel-aero-green' },
            { open: '++TU4}', close: '++', className: 'gel-mkzig-chip gel-aero-turquoise' },
            { open: '++T4}', close: '++', className: 'gel-mkzig-chip gel-aero-teal' },
            { open: '++C4}', close: '++', className: 'gel-mkzig-chip gel-aero-cyan' },
            { open: '++B4}', close: '++', className: 'gel-mkzig-chip gel-aero-blue' },
            { open: '++PR4}', close: '++', className: 'gel-mkzig-chip gel-aero-purple' },
            { open: '++PK4}', close: '++', className: 'gel-mkzig-chip gel-aero-pink' },
            { open: '++W4}', close: '++', className: 'gel-mkzig-chip gel-aero-white' },
            { open: '++FG4}', close: '++', className: 'gel-mkzig-chip gel-aero-fog' },
            { open: '++SL4}', close: '++', className: 'gel-mkzig-chip gel-aero-slate' },
            { open: '++BK4}', close: '++', className: 'gel-mkzig-chip gel-aero-black' },
            { open: '++R5}', close: '++', className: 'gel-mkwave-chip gel-aero-red' },
            { open: '++O5}', close: '++', className: 'gel-mkwave-chip gel-aero-orange' },
            { open: '++GL5}', close: '++', className: 'gel-mkwave-chip gel-aero-gold' },
            { open: '++Y5}', close: '++', className: 'gel-mkwave-chip gel-aero-yellow' },
            { open: '++L5}', close: '++', className: 'gel-mkwave-chip gel-aero-lime' },
            { open: '++G5}', close: '++', className: 'gel-mkwave-chip gel-aero-green' },
            { open: '++TU5}', close: '++', className: 'gel-mkwave-chip gel-aero-turquoise' },
            { open: '++T5}', close: '++', className: 'gel-mkwave-chip gel-aero-teal' },
            { open: '++C5}', close: '++', className: 'gel-mkwave-chip gel-aero-cyan' },
            { open: '++B5}', close: '++', className: 'gel-mkwave-chip gel-aero-blue' },
            { open: '++PR5}', close: '++', className: 'gel-mkwave-chip gel-aero-purple' },
            { open: '++PK5}', close: '++', className: 'gel-mkwave-chip gel-aero-pink' },
            { open: '++W5}', close: '++', className: 'gel-mkwave-chip gel-aero-white' },
            { open: '++FG5}', close: '++', className: 'gel-mkwave-chip gel-aero-fog' },
            { open: '++SL5}', close: '++', className: 'gel-mkwave-chip gel-aero-slate' },
            { open: '++BK5}', close: '++', className: 'gel-mkwave-chip gel-aero-black' },
            { open: '++R6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-red' },
            { open: '++O6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-orange' },
            { open: '++GL6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-gold' },
            { open: '++Y6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-yellow' },
            { open: '++L6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-lime' },
            { open: '++G6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-green' },
            { open: '++TU6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-turquoise' },
            { open: '++T6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-teal' },
            { open: '++C6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-cyan' },
            { open: '++B6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-blue' },
            { open: '++PR6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-purple' },
            { open: '++PK6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-pink' },
            { open: '++W6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-white' },
            { open: '++FG6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-fog' },
            { open: '++SL6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-slate' },
            { open: '++BK6}', close: '++', className: 'gel-mkwaveup-chip gel-aero-black' },
            { open: '++R7}', close: '++', className: 'gel-mktick-chip gel-aero-red' },
            { open: '++O7}', close: '++', className: 'gel-mktick-chip gel-aero-orange' },
            { open: '++GL7}', close: '++', className: 'gel-mktick-chip gel-aero-gold' },
            { open: '++Y7}', close: '++', className: 'gel-mktick-chip gel-aero-yellow' },
            { open: '++L7}', close: '++', className: 'gel-mktick-chip gel-aero-lime' },
            { open: '++G7}', close: '++', className: 'gel-mktick-chip gel-aero-green' },
            { open: '++TU7}', close: '++', className: 'gel-mktick-chip gel-aero-turquoise' },
            { open: '++T7}', close: '++', className: 'gel-mktick-chip gel-aero-teal' },
            { open: '++C7}', close: '++', className: 'gel-mktick-chip gel-aero-cyan' },
            { open: '++B7}', close: '++', className: 'gel-mktick-chip gel-aero-blue' },
            { open: '++PR7}', close: '++', className: 'gel-mktick-chip gel-aero-purple' },
            { open: '++PK7}', close: '++', className: 'gel-mktick-chip gel-aero-pink' },
            { open: '++W7}', close: '++', className: 'gel-mktick-chip gel-aero-white' },
            { open: '++FG7}', close: '++', className: 'gel-mktick-chip gel-aero-fog' },
            { open: '++SL7}', close: '++', className: 'gel-mktick-chip gel-aero-slate' },
            { open: '++BK7}', close: '++', className: 'gel-mktick-chip gel-aero-black' },
            { open: '++R=:', close: '++', className: 'gel-mkarrow-chip gel-aero-red' },
            { open: '++O=:', close: '++', className: 'gel-mkarrow-chip gel-aero-orange' },
            { open: '++GL=:', close: '++', className: 'gel-mkarrow-chip gel-aero-gold' },
            { open: '++Y=:', close: '++', className: 'gel-mkarrow-chip gel-aero-yellow' },
            { open: '++L=:', close: '++', className: 'gel-mkarrow-chip gel-aero-lime' },
            { open: '++G=:', close: '++', className: 'gel-mkarrow-chip gel-aero-green' },
            { open: '++TU=:', close: '++', className: 'gel-mkarrow-chip gel-aero-turquoise' },
            { open: '++T=:', close: '++', className: 'gel-mkarrow-chip gel-aero-teal' },
            { open: '++C=:', close: '++', className: 'gel-mkarrow-chip gel-aero-cyan' },
            { open: '++B=:', close: '++', className: 'gel-mkarrow-chip gel-aero-blue' },
            { open: '++PR=:', close: '++', className: 'gel-mkarrow-chip gel-aero-purple' },
            { open: '++PK=:', close: '++', className: 'gel-mkarrow-chip gel-aero-pink' },
            { open: '++W=:', close: '++', className: 'gel-mkarrow-chip gel-aero-white' },
            { open: '++FG=:', close: '++', className: 'gel-mkarrow-chip gel-aero-fog' },
            { open: '++SL=:', close: '++', className: 'gel-mkarrow-chip gel-aero-slate' },
            { open: '++BK=:', close: '++', className: 'gel-mkarrow-chip gel-aero-black' },
            { open: '++R~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-red' },
            { open: '++O~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-orange' },
            { open: '++GL~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-gold' },
            { open: '++Y~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-yellow' },
            { open: '++L~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-lime' },
            { open: '++G~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-green' },
            { open: '++TU~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-turquoise' },
            { open: '++T~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-teal' },
            { open: '++C~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-cyan' },
            { open: '++B~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-blue' },
            { open: '++PR~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-purple' },
            { open: '++PK~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-pink' },
            { open: '++W~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-white' },
            { open: '++FG~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-fog' },
            { open: '++SL~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-slate' },
            { open: '++BK~:', close: '++', className: 'gel-mkarrowl-chip gel-aero-black' },
            { open: '++R^:', close: '++', className: 'gel-mkhex-chip gel-aero-red' },
            { open: '++O^:', close: '++', className: 'gel-mkhex-chip gel-aero-orange' },
            { open: '++GL^:', close: '++', className: 'gel-mkhex-chip gel-aero-gold' },
            { open: '++Y^:', close: '++', className: 'gel-mkhex-chip gel-aero-yellow' },
            { open: '++L^:', close: '++', className: 'gel-mkhex-chip gel-aero-lime' },
            { open: '++G^:', close: '++', className: 'gel-mkhex-chip gel-aero-green' },
            { open: '++TU^:', close: '++', className: 'gel-mkhex-chip gel-aero-turquoise' },
            { open: '++T^:', close: '++', className: 'gel-mkhex-chip gel-aero-teal' },
            { open: '++C^:', close: '++', className: 'gel-mkhex-chip gel-aero-cyan' },
            { open: '++B^:', close: '++', className: 'gel-mkhex-chip gel-aero-blue' },
            { open: '++PR^:', close: '++', className: 'gel-mkhex-chip gel-aero-purple' },
            { open: '++PK^:', close: '++', className: 'gel-mkhex-chip gel-aero-pink' },
            { open: '++W^:', close: '++', className: 'gel-mkhex-chip gel-aero-white' },
            { open: '++FG^:', close: '++', className: 'gel-mkhex-chip gel-aero-fog' },
            { open: '++SL^:', close: '++', className: 'gel-mkhex-chip gel-aero-slate' },
            { open: '++BK^:', close: '++', className: 'gel-mkhex-chip gel-aero-black' },
            { open: '++R!:', close: '++', className: 'gel-mktab-chip gel-aero-red' },
            { open: '++O!:', close: '++', className: 'gel-mktab-chip gel-aero-orange' },
            { open: '++GL!:', close: '++', className: 'gel-mktab-chip gel-aero-gold' },
            { open: '++Y!:', close: '++', className: 'gel-mktab-chip gel-aero-yellow' },
            { open: '++L!:', close: '++', className: 'gel-mktab-chip gel-aero-lime' },
            { open: '++G!:', close: '++', className: 'gel-mktab-chip gel-aero-green' },
            { open: '++TU!:', close: '++', className: 'gel-mktab-chip gel-aero-turquoise' },
            { open: '++T!:', close: '++', className: 'gel-mktab-chip gel-aero-teal' },
            { open: '++C!:', close: '++', className: 'gel-mktab-chip gel-aero-cyan' },
            { open: '++B!:', close: '++', className: 'gel-mktab-chip gel-aero-blue' },
            { open: '++PR!:', close: '++', className: 'gel-mktab-chip gel-aero-purple' },
            { open: '++PK!:', close: '++', className: 'gel-mktab-chip gel-aero-pink' },
            { open: '++W!:', close: '++', className: 'gel-mktab-chip gel-aero-white' },
            { open: '++FG!:', close: '++', className: 'gel-mktab-chip gel-aero-fog' },
            { open: '++SL!:', close: '++', className: 'gel-mktab-chip gel-aero-slate' },
            { open: '++BK!:', close: '++', className: 'gel-mktab-chip gel-aero-black' },
            { open: '++R%:', close: '++', className: 'gel-mkfolder-chip gel-aero-red' },
            { open: '++O%:', close: '++', className: 'gel-mkfolder-chip gel-aero-orange' },
            { open: '++GL%:', close: '++', className: 'gel-mkfolder-chip gel-aero-gold' },
            { open: '++Y%:', close: '++', className: 'gel-mkfolder-chip gel-aero-yellow' },
            { open: '++L%:', close: '++', className: 'gel-mkfolder-chip gel-aero-lime' },
            { open: '++G%:', close: '++', className: 'gel-mkfolder-chip gel-aero-green' },
            { open: '++TU%:', close: '++', className: 'gel-mkfolder-chip gel-aero-turquoise' },
            { open: '++T%:', close: '++', className: 'gel-mkfolder-chip gel-aero-teal' },
            { open: '++C%:', close: '++', className: 'gel-mkfolder-chip gel-aero-cyan' },
            { open: '++B%:', close: '++', className: 'gel-mkfolder-chip gel-aero-blue' },
            { open: '++PR%:', close: '++', className: 'gel-mkfolder-chip gel-aero-purple' },
            { open: '++PK%:', close: '++', className: 'gel-mkfolder-chip gel-aero-pink' },
            { open: '++W%:', close: '++', className: 'gel-mkfolder-chip gel-aero-white' },
            { open: '++FG%:', close: '++', className: 'gel-mkfolder-chip gel-aero-fog' },
            { open: '++SL%:', close: '++', className: 'gel-mkfolder-chip gel-aero-slate' },
            { open: '++BK%:', close: '++', className: 'gel-mkfolder-chip gel-aero-black' },
            { open: '++R?:', close: '++', className: 'gel-mknotch-chip gel-aero-red' },
            { open: '++O?:', close: '++', className: 'gel-mknotch-chip gel-aero-orange' },
            { open: '++GL?:', close: '++', className: 'gel-mknotch-chip gel-aero-gold' },
            { open: '++Y?:', close: '++', className: 'gel-mknotch-chip gel-aero-yellow' },
            { open: '++L?:', close: '++', className: 'gel-mknotch-chip gel-aero-lime' },
            { open: '++G?:', close: '++', className: 'gel-mknotch-chip gel-aero-green' },
            { open: '++TU?:', close: '++', className: 'gel-mknotch-chip gel-aero-turquoise' },
            { open: '++T?:', close: '++', className: 'gel-mknotch-chip gel-aero-teal' },
            { open: '++C?:', close: '++', className: 'gel-mknotch-chip gel-aero-cyan' },
            { open: '++B?:', close: '++', className: 'gel-mknotch-chip gel-aero-blue' },
            { open: '++PR?:', close: '++', className: 'gel-mknotch-chip gel-aero-purple' },
            { open: '++PK?:', close: '++', className: 'gel-mknotch-chip gel-aero-pink' },
            { open: '++W?:', close: '++', className: 'gel-mknotch-chip gel-aero-white' },
            { open: '++FG?:', close: '++', className: 'gel-mknotch-chip gel-aero-fog' },
            { open: '++SL?:', close: '++', className: 'gel-mknotch-chip gel-aero-slate' },
            { open: '++BK?:', close: '++', className: 'gel-mknotch-chip gel-aero-black' },
            { open: '++R*:', close: '++', className: 'gel-mkticket-chip gel-aero-red' },
            { open: '++O*:', close: '++', className: 'gel-mkticket-chip gel-aero-orange' },
            { open: '++GL*:', close: '++', className: 'gel-mkticket-chip gel-aero-gold' },
            { open: '++Y*:', close: '++', className: 'gel-mkticket-chip gel-aero-yellow' },
            { open: '++L*:', close: '++', className: 'gel-mkticket-chip gel-aero-lime' },
            { open: '++G*:', close: '++', className: 'gel-mkticket-chip gel-aero-green' },
            { open: '++TU*:', close: '++', className: 'gel-mkticket-chip gel-aero-turquoise' },
            { open: '++T*:', close: '++', className: 'gel-mkticket-chip gel-aero-teal' },
            { open: '++C*:', close: '++', className: 'gel-mkticket-chip gel-aero-cyan' },
            { open: '++B*:', close: '++', className: 'gel-mkticket-chip gel-aero-blue' },
            { open: '++PR*:', close: '++', className: 'gel-mkticket-chip gel-aero-purple' },
            { open: '++PK*:', close: '++', className: 'gel-mkticket-chip gel-aero-pink' },
            { open: '++W*:', close: '++', className: 'gel-mkticket-chip gel-aero-white' },
            { open: '++FG*:', close: '++', className: 'gel-mkticket-chip gel-aero-fog' },
            { open: '++SL*:', close: '++', className: 'gel-mkticket-chip gel-aero-slate' },
            { open: '++BK*:', close: '++', className: 'gel-mkticket-chip gel-aero-black' },
            { open: '++R#:', close: '++', className: 'gel-mkoutline-chip gel-aero-red' },
            { open: '++O#:', close: '++', className: 'gel-mkoutline-chip gel-aero-orange' },
            { open: '++GL#:', close: '++', className: 'gel-mkoutline-chip gel-aero-gold' },
            { open: '++Y#:', close: '++', className: 'gel-mkoutline-chip gel-aero-yellow' },
            { open: '++L#:', close: '++', className: 'gel-mkoutline-chip gel-aero-lime' },
            { open: '++G#:', close: '++', className: 'gel-mkoutline-chip gel-aero-green' },
            { open: '++TU#:', close: '++', className: 'gel-mkoutline-chip gel-aero-turquoise' },
            { open: '++T#:', close: '++', className: 'gel-mkoutline-chip gel-aero-teal' },
            { open: '++C#:', close: '++', className: 'gel-mkoutline-chip gel-aero-cyan' },
            { open: '++B#:', close: '++', className: 'gel-mkoutline-chip gel-aero-blue' },
            { open: '++PR#:', close: '++', className: 'gel-mkoutline-chip gel-aero-purple' },
            { open: '++PK#:', close: '++', className: 'gel-mkoutline-chip gel-aero-pink' },
            { open: '++W#:', close: '++', className: 'gel-mkoutline-chip gel-aero-white' },
            { open: '++FG#:', close: '++', className: 'gel-mkoutline-chip gel-aero-fog' },
            { open: '++SL#:', close: '++', className: 'gel-mkoutline-chip gel-aero-slate' },
            { open: '++BK#:', close: '++', className: 'gel-mkoutline-chip gel-aero-black' },
            { open: '++R-:', close: '++', className: 'gel-mkoffset-chip gel-aero-red' },
            { open: '++O-:', close: '++', className: 'gel-mkoffset-chip gel-aero-orange' },
            { open: '++GL-:', close: '++', className: 'gel-mkoffset-chip gel-aero-gold' },
            { open: '++Y-:', close: '++', className: 'gel-mkoffset-chip gel-aero-yellow' },
            { open: '++L-:', close: '++', className: 'gel-mkoffset-chip gel-aero-lime' },
            { open: '++G-:', close: '++', className: 'gel-mkoffset-chip gel-aero-green' },
            { open: '++TU-:', close: '++', className: 'gel-mkoffset-chip gel-aero-turquoise' },
            { open: '++T-:', close: '++', className: 'gel-mkoffset-chip gel-aero-teal' },
            { open: '++C-:', close: '++', className: 'gel-mkoffset-chip gel-aero-cyan' },
            { open: '++B-:', close: '++', className: 'gel-mkoffset-chip gel-aero-blue' },
            { open: '++PR-:', close: '++', className: 'gel-mkoffset-chip gel-aero-purple' },
            { open: '++PK-:', close: '++', className: 'gel-mkoffset-chip gel-aero-pink' },
            { open: '++W-:', close: '++', className: 'gel-mkoffset-chip gel-aero-white' },
            { open: '++FG-:', close: '++', className: 'gel-mkoffset-chip gel-aero-fog' },
            { open: '++SL-:', close: '++', className: 'gel-mkoffset-chip gel-aero-slate' },
            { open: '++BK-:', close: '++', className: 'gel-mkoffset-chip gel-aero-black' },
            { open: '++R/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-red' },
            { open: '++O/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-orange' },
            { open: '++GL/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-gold' },
            { open: '++Y/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-yellow' },
            { open: '++L/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-lime' },
            { open: '++G/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-green' },
            { open: '++TU/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-turquoise' },
            { open: '++T/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-teal' },
            { open: '++C/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-cyan' },
            { open: '++B/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-blue' },
            { open: '++PR/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-purple' },
            { open: '++PK/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-pink' },
            { open: '++W/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-white' },
            { open: '++FG/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-fog' },
            { open: '++SL/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-slate' },
            { open: '++BK/:', close: '++', className: 'gel-mkmisprint-chip gel-aero-black' },
            { open: '++R.:', close: '++', className: 'gel-mkframe-chip gel-aero-red' },
            { open: '++O.:', close: '++', className: 'gel-mkframe-chip gel-aero-orange' },
            { open: '++GL.:', close: '++', className: 'gel-mkframe-chip gel-aero-gold' },
            { open: '++Y.:', close: '++', className: 'gel-mkframe-chip gel-aero-yellow' },
            { open: '++L.:', close: '++', className: 'gel-mkframe-chip gel-aero-lime' },
            { open: '++G.:', close: '++', className: 'gel-mkframe-chip gel-aero-green' },
            { open: '++TU.:', close: '++', className: 'gel-mkframe-chip gel-aero-turquoise' },
            { open: '++T.:', close: '++', className: 'gel-mkframe-chip gel-aero-teal' },
            { open: '++C.:', close: '++', className: 'gel-mkframe-chip gel-aero-cyan' },
            { open: '++B.:', close: '++', className: 'gel-mkframe-chip gel-aero-blue' },
            { open: '++PR.:', close: '++', className: 'gel-mkframe-chip gel-aero-purple' },
            { open: '++PK.:', close: '++', className: 'gel-mkframe-chip gel-aero-pink' },
            { open: '++W.:', close: '++', className: 'gel-mkframe-chip gel-aero-white' },
            { open: '++FG.:', close: '++', className: 'gel-mkframe-chip gel-aero-fog' },
            { open: '++SL.:', close: '++', className: 'gel-mkframe-chip gel-aero-slate' },
            { open: '++BK.:', close: '++', className: 'gel-mkframe-chip gel-aero-black' },
            { open: '++R,:', close: '++', className: 'gel-mkglowline-chip gel-aero-red' },
            { open: '++O,:', close: '++', className: 'gel-mkglowline-chip gel-aero-orange' },
            { open: '++GL,:', close: '++', className: 'gel-mkglowline-chip gel-aero-gold' },
            { open: '++Y,:', close: '++', className: 'gel-mkglowline-chip gel-aero-yellow' },
            { open: '++L,:', close: '++', className: 'gel-mkglowline-chip gel-aero-lime' },
            { open: '++G,:', close: '++', className: 'gel-mkglowline-chip gel-aero-green' },
            { open: '++TU,:', close: '++', className: 'gel-mkglowline-chip gel-aero-turquoise' },
            { open: '++T,:', close: '++', className: 'gel-mkglowline-chip gel-aero-teal' },
            { open: '++C,:', close: '++', className: 'gel-mkglowline-chip gel-aero-cyan' },
            { open: '++B,:', close: '++', className: 'gel-mkglowline-chip gel-aero-blue' },
            { open: '++PR,:', close: '++', className: 'gel-mkglowline-chip gel-aero-purple' },
            { open: '++PK,:', close: '++', className: 'gel-mkglowline-chip gel-aero-pink' },
            { open: '++W,:', close: '++', className: 'gel-mkglowline-chip gel-aero-white' },
            { open: '++FG,:', close: '++', className: 'gel-mkglowline-chip gel-aero-fog' },
            { open: '++SL,:', close: '++', className: 'gel-mkglowline-chip gel-aero-slate' },
            { open: '++BK,:', close: '++', className: 'gel-mkglowline-chip gel-aero-black' },
            { open: '++R;:', close: '++', className: 'gel-mkblock-chip gel-aero-red' },
            { open: '++O;:', close: '++', className: 'gel-mkblock-chip gel-aero-orange' },
            { open: '++GL;:', close: '++', className: 'gel-mkblock-chip gel-aero-gold' },
            { open: '++Y;:', close: '++', className: 'gel-mkblock-chip gel-aero-yellow' },
            { open: '++L;:', close: '++', className: 'gel-mkblock-chip gel-aero-lime' },
            { open: '++G;:', close: '++', className: 'gel-mkblock-chip gel-aero-green' },
            { open: '++TU;:', close: '++', className: 'gel-mkblock-chip gel-aero-turquoise' },
            { open: '++T;:', close: '++', className: 'gel-mkblock-chip gel-aero-teal' },
            { open: '++C;:', close: '++', className: 'gel-mkblock-chip gel-aero-cyan' },
            { open: '++B;:', close: '++', className: 'gel-mkblock-chip gel-aero-blue' },
            { open: '++PR;:', close: '++', className: 'gel-mkblock-chip gel-aero-purple' },
            { open: '++PK;:', close: '++', className: 'gel-mkblock-chip gel-aero-pink' },
            { open: '++W;:', close: '++', className: 'gel-mkblock-chip gel-aero-white' },
            { open: '++FG;:', close: '++', className: 'gel-mkblock-chip gel-aero-fog' },
            { open: '++SL;:', close: '++', className: 'gel-mkblock-chip gel-aero-slate' },
            { open: '++BK;:', close: '++', className: 'gel-mkblock-chip gel-aero-black' },
            { open: '++R&:', close: '++', className: 'gel-mkhalf-chip gel-aero-red' },
            { open: '++O&:', close: '++', className: 'gel-mkhalf-chip gel-aero-orange' },
            { open: '++GL&:', close: '++', className: 'gel-mkhalf-chip gel-aero-gold' },
            { open: '++Y&:', close: '++', className: 'gel-mkhalf-chip gel-aero-yellow' },
            { open: '++L&:', close: '++', className: 'gel-mkhalf-chip gel-aero-lime' },
            { open: '++G&:', close: '++', className: 'gel-mkhalf-chip gel-aero-green' },
            { open: '++TU&:', close: '++', className: 'gel-mkhalf-chip gel-aero-turquoise' },
            { open: '++T&:', close: '++', className: 'gel-mkhalf-chip gel-aero-teal' },
            { open: '++C&:', close: '++', className: 'gel-mkhalf-chip gel-aero-cyan' },
            { open: '++B&:', close: '++', className: 'gel-mkhalf-chip gel-aero-blue' },
            { open: '++PR&:', close: '++', className: 'gel-mkhalf-chip gel-aero-purple' },
            { open: '++PK&:', close: '++', className: 'gel-mkhalf-chip gel-aero-pink' },
            { open: '++W&:', close: '++', className: 'gel-mkhalf-chip gel-aero-white' },
            { open: '++FG&:', close: '++', className: 'gel-mkhalf-chip gel-aero-fog' },
            { open: '++SL&:', close: '++', className: 'gel-mkhalf-chip gel-aero-slate' },
            { open: '++BK&:', close: '++', className: 'gel-mkhalf-chip gel-aero-black' },
            { open: '++R+:', close: '++', className: 'gel-mkspot-chip gel-aero-red' },
            { open: '++O+:', close: '++', className: 'gel-mkspot-chip gel-aero-orange' },
            { open: '++GL+:', close: '++', className: 'gel-mkspot-chip gel-aero-gold' },
            { open: '++Y+:', close: '++', className: 'gel-mkspot-chip gel-aero-yellow' },
            { open: '++L+:', close: '++', className: 'gel-mkspot-chip gel-aero-lime' },
            { open: '++G+:', close: '++', className: 'gel-mkspot-chip gel-aero-green' },
            { open: '++TU+:', close: '++', className: 'gel-mkspot-chip gel-aero-turquoise' },
            { open: '++T+:', close: '++', className: 'gel-mkspot-chip gel-aero-teal' },
            { open: '++C+:', close: '++', className: 'gel-mkspot-chip gel-aero-cyan' },
            { open: '++B+:', close: '++', className: 'gel-mkspot-chip gel-aero-blue' },
            { open: '++PR+:', close: '++', className: 'gel-mkspot-chip gel-aero-purple' },
            { open: '++PK+:', close: '++', className: 'gel-mkspot-chip gel-aero-pink' },
            { open: '++W+:', close: '++', className: 'gel-mkspot-chip gel-aero-white' },
            { open: '++FG+:', close: '++', className: 'gel-mkspot-chip gel-aero-fog' },
            { open: '++SL+:', close: '++', className: 'gel-mkspot-chip gel-aero-slate' },
            { open: '++BK+:', close: '++', className: 'gel-mkspot-chip gel-aero-black' },
            { open: '++R$:', close: '++', className: 'gel-mkglass-chip gel-aero-red' },
            { open: '++O$:', close: '++', className: 'gel-mkglass-chip gel-aero-orange' },
            { open: '++GL$:', close: '++', className: 'gel-mkglass-chip gel-aero-gold' },
            { open: '++Y$:', close: '++', className: 'gel-mkglass-chip gel-aero-yellow' },
            { open: '++L$:', close: '++', className: 'gel-mkglass-chip gel-aero-lime' },
            { open: '++G$:', close: '++', className: 'gel-mkglass-chip gel-aero-green' },
            { open: '++TU$:', close: '++', className: 'gel-mkglass-chip gel-aero-turquoise' },
            { open: '++T$:', close: '++', className: 'gel-mkglass-chip gel-aero-teal' },
            { open: '++C$:', close: '++', className: 'gel-mkglass-chip gel-aero-cyan' },
            { open: '++B$:', close: '++', className: 'gel-mkglass-chip gel-aero-blue' },
            { open: '++PR$:', close: '++', className: 'gel-mkglass-chip gel-aero-purple' },
            { open: '++PK$:', close: '++', className: 'gel-mkglass-chip gel-aero-pink' },
            { open: '++W$:', close: '++', className: 'gel-mkglass-chip gel-aero-white' },
            { open: '++FG$:', close: '++', className: 'gel-mkglass-chip gel-aero-fog' },
            { open: '++SL$:', close: '++', className: 'gel-mkglass-chip gel-aero-slate' },
            { open: '++BK$:', close: '++', className: 'gel-mkglass-chip gel-aero-black' },
            { open: '++R@:', close: '++', className: 'gel-mkpen-chip gel-aero-red' },
            { open: '++O@:', close: '++', className: 'gel-mkpen-chip gel-aero-orange' },
            { open: '++GL@:', close: '++', className: 'gel-mkpen-chip gel-aero-gold' },
            { open: '++Y@:', close: '++', className: 'gel-mkpen-chip gel-aero-yellow' },
            { open: '++L@:', close: '++', className: 'gel-mkpen-chip gel-aero-lime' },
            { open: '++G@:', close: '++', className: 'gel-mkpen-chip gel-aero-green' },
            { open: '++TU@:', close: '++', className: 'gel-mkpen-chip gel-aero-turquoise' },
            { open: '++T@:', close: '++', className: 'gel-mkpen-chip gel-aero-teal' },
            { open: '++C@:', close: '++', className: 'gel-mkpen-chip gel-aero-cyan' },
            { open: '++B@:', close: '++', className: 'gel-mkpen-chip gel-aero-blue' },
            { open: '++PR@:', close: '++', className: 'gel-mkpen-chip gel-aero-purple' },
            { open: '++PK@:', close: '++', className: 'gel-mkpen-chip gel-aero-pink' },
            { open: '++W@:', close: '++', className: 'gel-mkpen-chip gel-aero-white' },
            { open: '++FG@:', close: '++', className: 'gel-mkpen-chip gel-aero-fog' },
            { open: '++SL@:', close: '++', className: 'gel-mkpen-chip gel-aero-slate' },
            { open: '++BK@:', close: '++', className: 'gel-mkpen-chip gel-aero-black' },
            { open: '++R_:', close: '++', className: 'gel-mkquote-chip gel-aero-red' },
            { open: '++O_:', close: '++', className: 'gel-mkquote-chip gel-aero-orange' },
            { open: '++GL_:', close: '++', className: 'gel-mkquote-chip gel-aero-gold' },
            { open: '++Y_:', close: '++', className: 'gel-mkquote-chip gel-aero-yellow' },
            { open: '++L_:', close: '++', className: 'gel-mkquote-chip gel-aero-lime' },
            { open: '++G_:', close: '++', className: 'gel-mkquote-chip gel-aero-green' },
            { open: '++TU_:', close: '++', className: 'gel-mkquote-chip gel-aero-turquoise' },
            { open: '++T_:', close: '++', className: 'gel-mkquote-chip gel-aero-teal' },
            { open: '++C_:', close: '++', className: 'gel-mkquote-chip gel-aero-cyan' },
            { open: '++B_:', close: '++', className: 'gel-mkquote-chip gel-aero-blue' },
            { open: '++PR_:', close: '++', className: 'gel-mkquote-chip gel-aero-purple' },
            { open: '++PK_:', close: '++', className: 'gel-mkquote-chip gel-aero-pink' },
            { open: '++W_:', close: '++', className: 'gel-mkquote-chip gel-aero-white' },
            { open: '++FG_:', close: '++', className: 'gel-mkquote-chip gel-aero-fog' },
            { open: '++SL_:', close: '++', className: 'gel-mkquote-chip gel-aero-slate' },
            { open: '++BK_:', close: '++', className: 'gel-mkquote-chip gel-aero-black' },
            { open: '++R1:', close: '++', className: 'gel-mkstar-chip gel-aero-red' },
            { open: '++O1:', close: '++', className: 'gel-mkstar-chip gel-aero-orange' },
            { open: '++GL1:', close: '++', className: 'gel-mkstar-chip gel-aero-gold' },
            { open: '++Y1:', close: '++', className: 'gel-mkstar-chip gel-aero-yellow' },
            { open: '++L1:', close: '++', className: 'gel-mkstar-chip gel-aero-lime' },
            { open: '++G1:', close: '++', className: 'gel-mkstar-chip gel-aero-green' },
            { open: '++TU1:', close: '++', className: 'gel-mkstar-chip gel-aero-turquoise' },
            { open: '++T1:', close: '++', className: 'gel-mkstar-chip gel-aero-teal' },
            { open: '++C1:', close: '++', className: 'gel-mkstar-chip gel-aero-cyan' },
            { open: '++B1:', close: '++', className: 'gel-mkstar-chip gel-aero-blue' },
            { open: '++PR1:', close: '++', className: 'gel-mkstar-chip gel-aero-purple' },
            { open: '++PK1:', close: '++', className: 'gel-mkstar-chip gel-aero-pink' },
            { open: '++W1:', close: '++', className: 'gel-mkstar-chip gel-aero-white' },
            { open: '++FG1:', close: '++', className: 'gel-mkstar-chip gel-aero-fog' },
            { open: '++SL1:', close: '++', className: 'gel-mkstar-chip gel-aero-slate' },
            { open: '++BK1:', close: '++', className: 'gel-mkstar-chip gel-aero-black' },
            { open: '++R2:', close: '++', className: 'gel-mkrough-chip gel-aero-red' },
            { open: '++O2:', close: '++', className: 'gel-mkrough-chip gel-aero-orange' },
            { open: '++GL2:', close: '++', className: 'gel-mkrough-chip gel-aero-gold' },
            { open: '++Y2:', close: '++', className: 'gel-mkrough-chip gel-aero-yellow' },
            { open: '++L2:', close: '++', className: 'gel-mkrough-chip gel-aero-lime' },
            { open: '++G2:', close: '++', className: 'gel-mkrough-chip gel-aero-green' },
            { open: '++TU2:', close: '++', className: 'gel-mkrough-chip gel-aero-turquoise' },
            { open: '++T2:', close: '++', className: 'gel-mkrough-chip gel-aero-teal' },
            { open: '++C2:', close: '++', className: 'gel-mkrough-chip gel-aero-cyan' },
            { open: '++B2:', close: '++', className: 'gel-mkrough-chip gel-aero-blue' },
            { open: '++PR2:', close: '++', className: 'gel-mkrough-chip gel-aero-purple' },
            { open: '++PK2:', close: '++', className: 'gel-mkrough-chip gel-aero-pink' },
            { open: '++W2:', close: '++', className: 'gel-mkrough-chip gel-aero-white' },
            { open: '++FG2:', close: '++', className: 'gel-mkrough-chip gel-aero-fog' },
            { open: '++SL2:', close: '++', className: 'gel-mkrough-chip gel-aero-slate' },
            { open: '++BK2:', close: '++', className: 'gel-mkrough-chip gel-aero-black' },
            { open: '++R3:', close: '++', className: 'gel-mkhatch-chip gel-aero-red' },
            { open: '++O3:', close: '++', className: 'gel-mkhatch-chip gel-aero-orange' },
            { open: '++GL3:', close: '++', className: 'gel-mkhatch-chip gel-aero-gold' },
            { open: '++Y3:', close: '++', className: 'gel-mkhatch-chip gel-aero-yellow' },
            { open: '++L3:', close: '++', className: 'gel-mkhatch-chip gel-aero-lime' },
            { open: '++G3:', close: '++', className: 'gel-mkhatch-chip gel-aero-green' },
            { open: '++TU3:', close: '++', className: 'gel-mkhatch-chip gel-aero-turquoise' },
            { open: '++T3:', close: '++', className: 'gel-mkhatch-chip gel-aero-teal' },
            { open: '++C3:', close: '++', className: 'gel-mkhatch-chip gel-aero-cyan' },
            { open: '++B3:', close: '++', className: 'gel-mkhatch-chip gel-aero-blue' },
            { open: '++PR3:', close: '++', className: 'gel-mkhatch-chip gel-aero-purple' },
            { open: '++PK3:', close: '++', className: 'gel-mkhatch-chip gel-aero-pink' },
            { open: '++W3:', close: '++', className: 'gel-mkhatch-chip gel-aero-white' },
            { open: '++FG3:', close: '++', className: 'gel-mkhatch-chip gel-aero-fog' },
            { open: '++SL3:', close: '++', className: 'gel-mkhatch-chip gel-aero-slate' },
            { open: '++BK3:', close: '++', className: 'gel-mkhatch-chip gel-aero-black' },
            { open: '++R4:', close: '++', className: 'gel-mkfade-chip gel-aero-red' },
            { open: '++O4:', close: '++', className: 'gel-mkfade-chip gel-aero-orange' },
            { open: '++GL4:', close: '++', className: 'gel-mkfade-chip gel-aero-gold' },
            { open: '++Y4:', close: '++', className: 'gel-mkfade-chip gel-aero-yellow' },
            { open: '++L4:', close: '++', className: 'gel-mkfade-chip gel-aero-lime' },
            { open: '++G4:', close: '++', className: 'gel-mkfade-chip gel-aero-green' },
            { open: '++TU4:', close: '++', className: 'gel-mkfade-chip gel-aero-turquoise' },
            { open: '++T4:', close: '++', className: 'gel-mkfade-chip gel-aero-teal' },
            { open: '++C4:', close: '++', className: 'gel-mkfade-chip gel-aero-cyan' },
            { open: '++B4:', close: '++', className: 'gel-mkfade-chip gel-aero-blue' },
            { open: '++PR4:', close: '++', className: 'gel-mkfade-chip gel-aero-purple' },
            { open: '++PK4:', close: '++', className: 'gel-mkfade-chip gel-aero-pink' },
            { open: '++W4:', close: '++', className: 'gel-mkfade-chip gel-aero-white' },
            { open: '++FG4:', close: '++', className: 'gel-mkfade-chip gel-aero-fog' },
            { open: '++SL4:', close: '++', className: 'gel-mkfade-chip gel-aero-slate' },
            { open: '++BK4:', close: '++', className: 'gel-mkfade-chip gel-aero-black' },
            { open: '++R5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-red' },
            { open: '++O5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-orange' },
            { open: '++GL5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-gold' },
            { open: '++Y5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-yellow' },
            { open: '++L5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-lime' },
            { open: '++G5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-green' },
            { open: '++TU5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-turquoise' },
            { open: '++T5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-teal' },
            { open: '++C5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-cyan' },
            { open: '++B5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-blue' },
            { open: '++PR5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-purple' },
            { open: '++PK5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-pink' },
            { open: '++W5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-white' },
            { open: '++FG5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-fog' },
            { open: '++SL5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-slate' },
            { open: '++BK5:', close: '++', className: 'gel-mkcapsule-chip gel-aero-black' },
            { open: '++R6:', close: '++', className: 'gel-mkribbon-chip gel-aero-red' },
            { open: '++O6:', close: '++', className: 'gel-mkribbon-chip gel-aero-orange' },
            { open: '++GL6:', close: '++', className: 'gel-mkribbon-chip gel-aero-gold' },
            { open: '++Y6:', close: '++', className: 'gel-mkribbon-chip gel-aero-yellow' },
            { open: '++L6:', close: '++', className: 'gel-mkribbon-chip gel-aero-lime' },
            { open: '++G6:', close: '++', className: 'gel-mkribbon-chip gel-aero-green' },
            { open: '++TU6:', close: '++', className: 'gel-mkribbon-chip gel-aero-turquoise' },
            { open: '++T6:', close: '++', className: 'gel-mkribbon-chip gel-aero-teal' },
            { open: '++C6:', close: '++', className: 'gel-mkribbon-chip gel-aero-cyan' },
            { open: '++B6:', close: '++', className: 'gel-mkribbon-chip gel-aero-blue' },
            { open: '++PR6:', close: '++', className: 'gel-mkribbon-chip gel-aero-purple' },
            { open: '++PK6:', close: '++', className: 'gel-mkribbon-chip gel-aero-pink' },
            { open: '++W6:', close: '++', className: 'gel-mkribbon-chip gel-aero-white' },
            { open: '++FG6:', close: '++', className: 'gel-mkribbon-chip gel-aero-fog' },
            { open: '++SL6:', close: '++', className: 'gel-mkribbon-chip gel-aero-slate' },
            { open: '++BK6:', close: '++', className: 'gel-mkribbon-chip gel-aero-black' },
            { open: '++R7:', close: '++', className: 'gel-mksticker-chip gel-aero-red' },
            { open: '++O7:', close: '++', className: 'gel-mksticker-chip gel-aero-orange' },
            { open: '++GL7:', close: '++', className: 'gel-mksticker-chip gel-aero-gold' },
            { open: '++Y7:', close: '++', className: 'gel-mksticker-chip gel-aero-yellow' },
            { open: '++L7:', close: '++', className: 'gel-mksticker-chip gel-aero-lime' },
            { open: '++G7:', close: '++', className: 'gel-mksticker-chip gel-aero-green' },
            { open: '++TU7:', close: '++', className: 'gel-mksticker-chip gel-aero-turquoise' },
            { open: '++T7:', close: '++', className: 'gel-mksticker-chip gel-aero-teal' },
            { open: '++C7:', close: '++', className: 'gel-mksticker-chip gel-aero-cyan' },
            { open: '++B7:', close: '++', className: 'gel-mksticker-chip gel-aero-blue' },
            { open: '++PR7:', close: '++', className: 'gel-mksticker-chip gel-aero-purple' },
            { open: '++PK7:', close: '++', className: 'gel-mksticker-chip gel-aero-pink' },
            { open: '++W7:', close: '++', className: 'gel-mksticker-chip gel-aero-white' },
            { open: '++FG7:', close: '++', className: 'gel-mksticker-chip gel-aero-fog' },
            { open: '++SL7:', close: '++', className: 'gel-mksticker-chip gel-aero-slate' },
            { open: '++BK7:', close: '++', className: 'gel-mksticker-chip gel-aero-black' },
            { open: '++R:(', close: '++', className: 'gel-eozipper-chip gel-aero-red' },
            { open: '++O:(', close: '++', className: 'gel-eozipper-chip gel-aero-orange' },
            { open: '++GL:(', close: '++', className: 'gel-eozipper-chip gel-aero-gold' },
            { open: '++Y:(', close: '++', className: 'gel-eozipper-chip gel-aero-yellow' },
            { open: '++L:(', close: '++', className: 'gel-eozipper-chip gel-aero-lime' },
            { open: '++G:(', close: '++', className: 'gel-eozipper-chip gel-aero-green' },
            { open: '++TU:(', close: '++', className: 'gel-eozipper-chip gel-aero-turquoise' },
            { open: '++T:(', close: '++', className: 'gel-eozipper-chip gel-aero-teal' },
            { open: '++C:(', close: '++', className: 'gel-eozipper-chip gel-aero-cyan' },
            { open: '++B:(', close: '++', className: 'gel-eozipper-chip gel-aero-blue' },
            { open: '++PR:(', close: '++', className: 'gel-eozipper-chip gel-aero-purple' },
            { open: '++PK:(', close: '++', className: 'gel-eozipper-chip gel-aero-pink' },
            { open: '++W:(', close: '++', className: 'gel-eozipper-chip gel-aero-white' },
            { open: '++FG:(', close: '++', className: 'gel-eozipper-chip gel-aero-fog' },
            { open: '++SL:(', close: '++', className: 'gel-eozipper-chip gel-aero-slate' },
            { open: '++BK:(', close: '++', className: 'gel-eozipper-chip gel-aero-black' },
            { open: '++R.(', close: '++', className: 'gel-eobattery-chip gel-aero-red' },
            { open: '++O.(', close: '++', className: 'gel-eobattery-chip gel-aero-orange' },
            { open: '++GL.(', close: '++', className: 'gel-eobattery-chip gel-aero-gold' },
            { open: '++Y.(', close: '++', className: 'gel-eobattery-chip gel-aero-yellow' },
            { open: '++L.(', close: '++', className: 'gel-eobattery-chip gel-aero-lime' },
            { open: '++G.(', close: '++', className: 'gel-eobattery-chip gel-aero-green' },
            { open: '++TU.(', close: '++', className: 'gel-eobattery-chip gel-aero-turquoise' },
            { open: '++T.(', close: '++', className: 'gel-eobattery-chip gel-aero-teal' },
            { open: '++C.(', close: '++', className: 'gel-eobattery-chip gel-aero-cyan' },
            { open: '++B.(', close: '++', className: 'gel-eobattery-chip gel-aero-blue' },
            { open: '++PR.(', close: '++', className: 'gel-eobattery-chip gel-aero-purple' },
            { open: '++PK.(', close: '++', className: 'gel-eobattery-chip gel-aero-pink' },
            { open: '++W.(', close: '++', className: 'gel-eobattery-chip gel-aero-white' },
            { open: '++FG.(', close: '++', className: 'gel-eobattery-chip gel-aero-fog' },
            { open: '++SL.(', close: '++', className: 'gel-eobattery-chip gel-aero-slate' },
            { open: '++BK.(', close: '++', className: 'gel-eobattery-chip gel-aero-black' },
            { open: '++R=(', close: '++', className: 'gel-wtwave-chip gel-aero-red' },
            { open: '++O=(', close: '++', className: 'gel-wtwave-chip gel-aero-orange' },
            { open: '++GL=(', close: '++', className: 'gel-wtwave-chip gel-aero-gold' },
            { open: '++Y=(', close: '++', className: 'gel-wtwave-chip gel-aero-yellow' },
            { open: '++L=(', close: '++', className: 'gel-wtwave-chip gel-aero-lime' },
            { open: '++G=(', close: '++', className: 'gel-wtwave-chip gel-aero-green' },
            { open: '++TU=(', close: '++', className: 'gel-wtwave-chip gel-aero-turquoise' },
            { open: '++T=(', close: '++', className: 'gel-wtwave-chip gel-aero-teal' },
            { open: '++C=(', close: '++', className: 'gel-wtwave-chip gel-aero-cyan' },
            { open: '++B=(', close: '++', className: 'gel-wtwave-chip gel-aero-blue' },
            { open: '++PR=(', close: '++', className: 'gel-wtwave-chip gel-aero-purple' },
            { open: '++PK=(', close: '++', className: 'gel-wtwave-chip gel-aero-pink' },
            { open: '++W=(', close: '++', className: 'gel-wtwave-chip gel-aero-white' },
            { open: '++FG=(', close: '++', className: 'gel-wtwave-chip gel-aero-fog' },
            { open: '++SL=(', close: '++', className: 'gel-wtwave-chip gel-aero-slate' },
            { open: '++BK=(', close: '++', className: 'gel-wtwave-chip gel-aero-black' },
            { open: '++R~(', close: '++', className: 'gel-wtclown-chip gel-aero-red' },
            { open: '++O~(', close: '++', className: 'gel-wtclown-chip gel-aero-orange' },
            { open: '++GL~(', close: '++', className: 'gel-wtclown-chip gel-aero-gold' },
            { open: '++Y~(', close: '++', className: 'gel-wtclown-chip gel-aero-yellow' },
            { open: '++L~(', close: '++', className: 'gel-wtclown-chip gel-aero-lime' },
            { open: '++G~(', close: '++', className: 'gel-wtclown-chip gel-aero-green' },
            { open: '++TU~(', close: '++', className: 'gel-wtclown-chip gel-aero-turquoise' },
            { open: '++T~(', close: '++', className: 'gel-wtclown-chip gel-aero-teal' },
            { open: '++C~(', close: '++', className: 'gel-wtclown-chip gel-aero-cyan' },
            { open: '++B~(', close: '++', className: 'gel-wtclown-chip gel-aero-blue' },
            { open: '++PR~(', close: '++', className: 'gel-wtclown-chip gel-aero-purple' },
            { open: '++PK~(', close: '++', className: 'gel-wtclown-chip gel-aero-pink' },
            { open: '++W~(', close: '++', className: 'gel-wtclown-chip gel-aero-white' },
            { open: '++FG~(', close: '++', className: 'gel-wtclown-chip gel-aero-fog' },
            { open: '++SL~(', close: '++', className: 'gel-wtclown-chip gel-aero-slate' },
            { open: '++BK~(', close: '++', className: 'gel-wtclown-chip gel-aero-black' },
            { open: '++R^(', close: '++', className: 'gel-wtroad-chip gel-aero-red' },
            { open: '++O^(', close: '++', className: 'gel-wtroad-chip gel-aero-orange' },
            { open: '++GL^(', close: '++', className: 'gel-wtroad-chip gel-aero-gold' },
            { open: '++Y^(', close: '++', className: 'gel-wtroad-chip gel-aero-yellow' },
            { open: '++L^(', close: '++', className: 'gel-wtroad-chip gel-aero-lime' },
            { open: '++G^(', close: '++', className: 'gel-wtroad-chip gel-aero-green' },
            { open: '++TU^(', close: '++', className: 'gel-wtroad-chip gel-aero-turquoise' },
            { open: '++T^(', close: '++', className: 'gel-wtroad-chip gel-aero-teal' },
            { open: '++C^(', close: '++', className: 'gel-wtroad-chip gel-aero-cyan' },
            { open: '++B^(', close: '++', className: 'gel-wtroad-chip gel-aero-blue' },
            { open: '++PR^(', close: '++', className: 'gel-wtroad-chip gel-aero-purple' },
            { open: '++PK^(', close: '++', className: 'gel-wtroad-chip gel-aero-pink' },
            { open: '++W^(', close: '++', className: 'gel-wtroad-chip gel-aero-white' },
            { open: '++FG^(', close: '++', className: 'gel-wtroad-chip gel-aero-fog' },
            { open: '++SL^(', close: '++', className: 'gel-wtroad-chip gel-aero-slate' },
            { open: '++BK^(', close: '++', className: 'gel-wtroad-chip gel-aero-black' },
            { open: '++R!(', close: '++', className: 'gel-wttitle-chip gel-aero-red' },
            { open: '++O!(', close: '++', className: 'gel-wttitle-chip gel-aero-orange' },
            { open: '++GL!(', close: '++', className: 'gel-wttitle-chip gel-aero-gold' },
            { open: '++Y!(', close: '++', className: 'gel-wttitle-chip gel-aero-yellow' },
            { open: '++L!(', close: '++', className: 'gel-wttitle-chip gel-aero-lime' },
            { open: '++G!(', close: '++', className: 'gel-wttitle-chip gel-aero-green' },
            { open: '++TU!(', close: '++', className: 'gel-wttitle-chip gel-aero-turquoise' },
            { open: '++T!(', close: '++', className: 'gel-wttitle-chip gel-aero-teal' },
            { open: '++C!(', close: '++', className: 'gel-wttitle-chip gel-aero-cyan' },
            { open: '++B!(', close: '++', className: 'gel-wttitle-chip gel-aero-blue' },
            { open: '++PR!(', close: '++', className: 'gel-wttitle-chip gel-aero-purple' },
            { open: '++PK!(', close: '++', className: 'gel-wttitle-chip gel-aero-pink' },
            { open: '++W!(', close: '++', className: 'gel-wttitle-chip gel-aero-white' },
            { open: '++FG!(', close: '++', className: 'gel-wttitle-chip gel-aero-fog' },
            { open: '++SL!(', close: '++', className: 'gel-wttitle-chip gel-aero-slate' },
            { open: '++BK!(', close: '++', className: 'gel-wttitle-chip gel-aero-black' },
            { open: '++R%(', close: '++', className: 'gel-wtdrops-chip gel-aero-red' },
            { open: '++O%(', close: '++', className: 'gel-wtdrops-chip gel-aero-orange' },
            { open: '++GL%(', close: '++', className: 'gel-wtdrops-chip gel-aero-gold' },
            { open: '++Y%(', close: '++', className: 'gel-wtdrops-chip gel-aero-yellow' },
            { open: '++L%(', close: '++', className: 'gel-wtdrops-chip gel-aero-lime' },
            { open: '++G%(', close: '++', className: 'gel-wtdrops-chip gel-aero-green' },
            { open: '++TU%(', close: '++', className: 'gel-wtdrops-chip gel-aero-turquoise' },
            { open: '++T%(', close: '++', className: 'gel-wtdrops-chip gel-aero-teal' },
            { open: '++C%(', close: '++', className: 'gel-wtdrops-chip gel-aero-cyan' },
            { open: '++B%(', close: '++', className: 'gel-wtdrops-chip gel-aero-blue' },
            { open: '++PR%(', close: '++', className: 'gel-wtdrops-chip gel-aero-purple' },
            { open: '++PK%(', close: '++', className: 'gel-wtdrops-chip gel-aero-pink' },
            { open: '++W%(', close: '++', className: 'gel-wtdrops-chip gel-aero-white' },
            { open: '++FG%(', close: '++', className: 'gel-wtdrops-chip gel-aero-fog' },
            { open: '++SL%(', close: '++', className: 'gel-wtdrops-chip gel-aero-slate' },
            { open: '++BK%(', close: '++', className: 'gel-wtdrops-chip gel-aero-black' },
            { open: '++R?(', close: '++', className: 'gel-wtshell-chip gel-aero-red' },
            { open: '++O?(', close: '++', className: 'gel-wtshell-chip gel-aero-orange' },
            { open: '++GL?(', close: '++', className: 'gel-wtshell-chip gel-aero-gold' },
            { open: '++Y?(', close: '++', className: 'gel-wtshell-chip gel-aero-yellow' },
            { open: '++L?(', close: '++', className: 'gel-wtshell-chip gel-aero-lime' },
            { open: '++G?(', close: '++', className: 'gel-wtshell-chip gel-aero-green' },
            { open: '++TU?(', close: '++', className: 'gel-wtshell-chip gel-aero-turquoise' },
            { open: '++T?(', close: '++', className: 'gel-wtshell-chip gel-aero-teal' },
            { open: '++C?(', close: '++', className: 'gel-wtshell-chip gel-aero-cyan' },
            { open: '++B?(', close: '++', className: 'gel-wtshell-chip gel-aero-blue' },
            { open: '++PR?(', close: '++', className: 'gel-wtshell-chip gel-aero-purple' },
            { open: '++PK?(', close: '++', className: 'gel-wtshell-chip gel-aero-pink' },
            { open: '++W?(', close: '++', className: 'gel-wtshell-chip gel-aero-white' },
            { open: '++FG?(', close: '++', className: 'gel-wtshell-chip gel-aero-fog' },
            { open: '++SL?(', close: '++', className: 'gel-wtshell-chip gel-aero-slate' },
            { open: '++BK?(', close: '++', className: 'gel-wtshell-chip gel-aero-black' },
            { open: '++R*(', close: '++', className: 'gel-wtcoral-chip gel-aero-red' },
            { open: '++O*(', close: '++', className: 'gel-wtcoral-chip gel-aero-orange' },
            { open: '++GL*(', close: '++', className: 'gel-wtcoral-chip gel-aero-gold' },
            { open: '++Y*(', close: '++', className: 'gel-wtcoral-chip gel-aero-yellow' },
            { open: '++L*(', close: '++', className: 'gel-wtcoral-chip gel-aero-lime' },
            { open: '++G*(', close: '++', className: 'gel-wtcoral-chip gel-aero-green' },
            { open: '++TU*(', close: '++', className: 'gel-wtcoral-chip gel-aero-turquoise' },
            { open: '++T*(', close: '++', className: 'gel-wtcoral-chip gel-aero-teal' },
            { open: '++C*(', close: '++', className: 'gel-wtcoral-chip gel-aero-cyan' },
            { open: '++B*(', close: '++', className: 'gel-wtcoral-chip gel-aero-blue' },
            { open: '++PR*(', close: '++', className: 'gel-wtcoral-chip gel-aero-purple' },
            { open: '++PK*(', close: '++', className: 'gel-wtcoral-chip gel-aero-pink' },
            { open: '++W*(', close: '++', className: 'gel-wtcoral-chip gel-aero-white' },
            { open: '++FG*(', close: '++', className: 'gel-wtcoral-chip gel-aero-fog' },
            { open: '++SL*(', close: '++', className: 'gel-wtcoral-chip gel-aero-slate' },
            { open: '++BK*(', close: '++', className: 'gel-wtcoral-chip gel-aero-black' },
            { open: '++R#(', close: '++', className: 'gel-wtlily-chip gel-aero-red' },
            { open: '++O#(', close: '++', className: 'gel-wtlily-chip gel-aero-orange' },
            { open: '++GL#(', close: '++', className: 'gel-wtlily-chip gel-aero-gold' },
            { open: '++Y#(', close: '++', className: 'gel-wtlily-chip gel-aero-yellow' },
            { open: '++L#(', close: '++', className: 'gel-wtlily-chip gel-aero-lime' },
            { open: '++G#(', close: '++', className: 'gel-wtlily-chip gel-aero-green' },
            { open: '++TU#(', close: '++', className: 'gel-wtlily-chip gel-aero-turquoise' },
            { open: '++T#(', close: '++', className: 'gel-wtlily-chip gel-aero-teal' },
            { open: '++C#(', close: '++', className: 'gel-wtlily-chip gel-aero-cyan' },
            { open: '++B#(', close: '++', className: 'gel-wtlily-chip gel-aero-blue' },
            { open: '++PR#(', close: '++', className: 'gel-wtlily-chip gel-aero-purple' },
            { open: '++PK#(', close: '++', className: 'gel-wtlily-chip gel-aero-pink' },
            { open: '++W#(', close: '++', className: 'gel-wtlily-chip gel-aero-white' },
            { open: '++FG#(', close: '++', className: 'gel-wtlily-chip gel-aero-fog' },
            { open: '++SL#(', close: '++', className: 'gel-wtlily-chip gel-aero-slate' },
            { open: '++BK#(', close: '++', className: 'gel-wtlily-chip gel-aero-black' },
            { open: '++R-(', close: '++', className: 'gel-wtsun-chip gel-aero-red' },
            { open: '++O-(', close: '++', className: 'gel-wtsun-chip gel-aero-orange' },
            { open: '++GL-(', close: '++', className: 'gel-wtsun-chip gel-aero-gold' },
            { open: '++Y-(', close: '++', className: 'gel-wtsun-chip gel-aero-yellow' },
            { open: '++L-(', close: '++', className: 'gel-wtsun-chip gel-aero-lime' },
            { open: '++G-(', close: '++', className: 'gel-wtsun-chip gel-aero-green' },
            { open: '++TU-(', close: '++', className: 'gel-wtsun-chip gel-aero-turquoise' },
            { open: '++T-(', close: '++', className: 'gel-wtsun-chip gel-aero-teal' },
            { open: '++C-(', close: '++', className: 'gel-wtsun-chip gel-aero-cyan' },
            { open: '++B-(', close: '++', className: 'gel-wtsun-chip gel-aero-blue' },
            { open: '++PR-(', close: '++', className: 'gel-wtsun-chip gel-aero-purple' },
            { open: '++PK-(', close: '++', className: 'gel-wtsun-chip gel-aero-pink' },
            { open: '++W-(', close: '++', className: 'gel-wtsun-chip gel-aero-white' },
            { open: '++FG-(', close: '++', className: 'gel-wtsun-chip gel-aero-fog' },
            { open: '++SL-(', close: '++', className: 'gel-wtsun-chip gel-aero-slate' },
            { open: '++BK-(', close: '++', className: 'gel-wtsun-chip gel-aero-black' },
            { open: '++R/(', close: '++', className: 'gel-wtpebble-chip gel-aero-red' },
            { open: '++O/(', close: '++', className: 'gel-wtpebble-chip gel-aero-orange' },
            { open: '++GL/(', close: '++', className: 'gel-wtpebble-chip gel-aero-gold' },
            { open: '++Y/(', close: '++', className: 'gel-wtpebble-chip gel-aero-yellow' },
            { open: '++L/(', close: '++', className: 'gel-wtpebble-chip gel-aero-lime' },
            { open: '++G/(', close: '++', className: 'gel-wtpebble-chip gel-aero-green' },
            { open: '++TU/(', close: '++', className: 'gel-wtpebble-chip gel-aero-turquoise' },
            { open: '++T/(', close: '++', className: 'gel-wtpebble-chip gel-aero-teal' },
            { open: '++C/(', close: '++', className: 'gel-wtpebble-chip gel-aero-cyan' },
            { open: '++B/(', close: '++', className: 'gel-wtpebble-chip gel-aero-blue' },
            { open: '++PR/(', close: '++', className: 'gel-wtpebble-chip gel-aero-purple' },
            { open: '++PK/(', close: '++', className: 'gel-wtpebble-chip gel-aero-pink' },
            { open: '++W/(', close: '++', className: 'gel-wtpebble-chip gel-aero-white' },
            { open: '++FG/(', close: '++', className: 'gel-wtpebble-chip gel-aero-fog' },
            { open: '++SL/(', close: '++', className: 'gel-wtpebble-chip gel-aero-slate' },
            { open: '++BK/(', close: '++', className: 'gel-wtpebble-chip gel-aero-black' },
            { open: '++R5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-red' },
            { open: '++O5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-orange' },
            { open: '++GL5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-gold' },
            { open: '++Y5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-yellow' },
            { open: '++L5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-lime' },
            { open: '++G5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-green' },
            { open: '++TU5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-turquoise' },
            { open: '++T5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-teal' },
            { open: '++C5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-cyan' },
            { open: '++B5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-blue' },
            { open: '++PR5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-purple' },
            { open: '++PK5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-pink' },
            { open: '++W5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-white' },
            { open: '++FG5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-fog' },
            { open: '++SL5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-slate' },
            { open: '++BK5(', close: '++', className: 'gel-wtsparkle-chip gel-aero-black' },
            { open: '++R6(', close: '++', className: 'gel-wtskyline-chip gel-aero-red' },
            { open: '++O6(', close: '++', className: 'gel-wtskyline-chip gel-aero-orange' },
            { open: '++GL6(', close: '++', className: 'gel-wtskyline-chip gel-aero-gold' },
            { open: '++Y6(', close: '++', className: 'gel-wtskyline-chip gel-aero-yellow' },
            { open: '++L6(', close: '++', className: 'gel-wtskyline-chip gel-aero-lime' },
            { open: '++G6(', close: '++', className: 'gel-wtskyline-chip gel-aero-green' },
            { open: '++TU6(', close: '++', className: 'gel-wtskyline-chip gel-aero-turquoise' },
            { open: '++T6(', close: '++', className: 'gel-wtskyline-chip gel-aero-teal' },
            { open: '++C6(', close: '++', className: 'gel-wtskyline-chip gel-aero-cyan' },
            { open: '++B6(', close: '++', className: 'gel-wtskyline-chip gel-aero-blue' },
            { open: '++PR6(', close: '++', className: 'gel-wtskyline-chip gel-aero-purple' },
            { open: '++PK6(', close: '++', className: 'gel-wtskyline-chip gel-aero-pink' },
            { open: '++W6(', close: '++', className: 'gel-wtskyline-chip gel-aero-white' },
            { open: '++FG6(', close: '++', className: 'gel-wtskyline-chip gel-aero-fog' },
            { open: '++SL6(', close: '++', className: 'gel-wtskyline-chip gel-aero-slate' },
            { open: '++BK6(', close: '++', className: 'gel-wtskyline-chip gel-aero-black' },
            { open: '++R7(', close: '++', className: 'gel-wtripple-chip gel-aero-red' },
            { open: '++O7(', close: '++', className: 'gel-wtripple-chip gel-aero-orange' },
            { open: '++GL7(', close: '++', className: 'gel-wtripple-chip gel-aero-gold' },
            { open: '++Y7(', close: '++', className: 'gel-wtripple-chip gel-aero-yellow' },
            { open: '++L7(', close: '++', className: 'gel-wtripple-chip gel-aero-lime' },
            { open: '++G7(', close: '++', className: 'gel-wtripple-chip gel-aero-green' },
            { open: '++TU7(', close: '++', className: 'gel-wtripple-chip gel-aero-turquoise' },
            { open: '++T7(', close: '++', className: 'gel-wtripple-chip gel-aero-teal' },
            { open: '++C7(', close: '++', className: 'gel-wtripple-chip gel-aero-cyan' },
            { open: '++B7(', close: '++', className: 'gel-wtripple-chip gel-aero-blue' },
            { open: '++PR7(', close: '++', className: 'gel-wtripple-chip gel-aero-purple' },
            { open: '++PK7(', close: '++', className: 'gel-wtripple-chip gel-aero-pink' },
            { open: '++W7(', close: '++', className: 'gel-wtripple-chip gel-aero-white' },
            { open: '++FG7(', close: '++', className: 'gel-wtripple-chip gel-aero-fog' },
            { open: '++SL7(', close: '++', className: 'gel-wtripple-chip gel-aero-slate' },
            { open: '++BK7(', close: '++', className: 'gel-wtripple-chip gel-aero-black' },
            { open: '++R8(', close: '++', className: 'gel-wtarch-chip gel-aero-red' },
            { open: '++O8(', close: '++', className: 'gel-wtarch-chip gel-aero-orange' },
            { open: '++GL8(', close: '++', className: 'gel-wtarch-chip gel-aero-gold' },
            { open: '++Y8(', close: '++', className: 'gel-wtarch-chip gel-aero-yellow' },
            { open: '++L8(', close: '++', className: 'gel-wtarch-chip gel-aero-lime' },
            { open: '++G8(', close: '++', className: 'gel-wtarch-chip gel-aero-green' },
            { open: '++TU8(', close: '++', className: 'gel-wtarch-chip gel-aero-turquoise' },
            { open: '++T8(', close: '++', className: 'gel-wtarch-chip gel-aero-teal' },
            { open: '++C8(', close: '++', className: 'gel-wtarch-chip gel-aero-cyan' },
            { open: '++B8(', close: '++', className: 'gel-wtarch-chip gel-aero-blue' },
            { open: '++PR8(', close: '++', className: 'gel-wtarch-chip gel-aero-purple' },
            { open: '++PK8(', close: '++', className: 'gel-wtarch-chip gel-aero-pink' },
            { open: '++W8(', close: '++', className: 'gel-wtarch-chip gel-aero-white' },
            { open: '++FG8(', close: '++', className: 'gel-wtarch-chip gel-aero-fog' },
            { open: '++SL8(', close: '++', className: 'gel-wtarch-chip gel-aero-slate' },
            { open: '++BK8(', close: '++', className: 'gel-wtarch-chip gel-aero-black' },
            { open: '++R9(', close: '++', className: 'gel-wtweed-chip gel-aero-red' },
            { open: '++O9(', close: '++', className: 'gel-wtweed-chip gel-aero-orange' },
            { open: '++GL9(', close: '++', className: 'gel-wtweed-chip gel-aero-gold' },
            { open: '++Y9(', close: '++', className: 'gel-wtweed-chip gel-aero-yellow' },
            { open: '++L9(', close: '++', className: 'gel-wtweed-chip gel-aero-lime' },
            { open: '++G9(', close: '++', className: 'gel-wtweed-chip gel-aero-green' },
            { open: '++TU9(', close: '++', className: 'gel-wtweed-chip gel-aero-turquoise' },
            { open: '++T9(', close: '++', className: 'gel-wtweed-chip gel-aero-teal' },
            { open: '++C9(', close: '++', className: 'gel-wtweed-chip gel-aero-cyan' },
            { open: '++B9(', close: '++', className: 'gel-wtweed-chip gel-aero-blue' },
            { open: '++PR9(', close: '++', className: 'gel-wtweed-chip gel-aero-purple' },
            { open: '++PK9(', close: '++', className: 'gel-wtweed-chip gel-aero-pink' },
            { open: '++W9(', close: '++', className: 'gel-wtweed-chip gel-aero-white' },
            { open: '++FG9(', close: '++', className: 'gel-wtweed-chip gel-aero-fog' },
            { open: '++SL9(', close: '++', className: 'gel-wtweed-chip gel-aero-slate' },
            { open: '++BK9(', close: '++', className: 'gel-wtweed-chip gel-aero-black' },
            { open: '++R0(', close: '++', className: 'gel-wtfish-chip gel-aero-red' },
            { open: '++O0(', close: '++', className: 'gel-wtfish-chip gel-aero-orange' },
            { open: '++GL0(', close: '++', className: 'gel-wtfish-chip gel-aero-gold' },
            { open: '++Y0(', close: '++', className: 'gel-wtfish-chip gel-aero-yellow' },
            { open: '++L0(', close: '++', className: 'gel-wtfish-chip gel-aero-lime' },
            { open: '++G0(', close: '++', className: 'gel-wtfish-chip gel-aero-green' },
            { open: '++TU0(', close: '++', className: 'gel-wtfish-chip gel-aero-turquoise' },
            { open: '++T0(', close: '++', className: 'gel-wtfish-chip gel-aero-teal' },
            { open: '++C0(', close: '++', className: 'gel-wtfish-chip gel-aero-cyan' },
            { open: '++B0(', close: '++', className: 'gel-wtfish-chip gel-aero-blue' },
            { open: '++PR0(', close: '++', className: 'gel-wtfish-chip gel-aero-purple' },
            { open: '++PK0(', close: '++', className: 'gel-wtfish-chip gel-aero-pink' },
            { open: '++W0(', close: '++', className: 'gel-wtfish-chip gel-aero-white' },
            { open: '++FG0(', close: '++', className: 'gel-wtfish-chip gel-aero-fog' },
            { open: '++SL0(', close: '++', className: 'gel-wtfish-chip gel-aero-slate' },
            { open: '++BK0(', close: '++', className: 'gel-wtfish-chip gel-aero-black' },
            { open: '++R+(', close: '++', className: 'gel-wtmenu-chip gel-aero-red' },
            { open: '++O+(', close: '++', className: 'gel-wtmenu-chip gel-aero-orange' },
            { open: '++GL+(', close: '++', className: 'gel-wtmenu-chip gel-aero-gold' },
            { open: '++Y+(', close: '++', className: 'gel-wtmenu-chip gel-aero-yellow' },
            { open: '++L+(', close: '++', className: 'gel-wtmenu-chip gel-aero-lime' },
            { open: '++G+(', close: '++', className: 'gel-wtmenu-chip gel-aero-green' },
            { open: '++TU+(', close: '++', className: 'gel-wtmenu-chip gel-aero-turquoise' },
            { open: '++T+(', close: '++', className: 'gel-wtmenu-chip gel-aero-teal' },
            { open: '++C+(', close: '++', className: 'gel-wtmenu-chip gel-aero-cyan' },
            { open: '++B+(', close: '++', className: 'gel-wtmenu-chip gel-aero-blue' },
            { open: '++PR+(', close: '++', className: 'gel-wtmenu-chip gel-aero-purple' },
            { open: '++PK+(', close: '++', className: 'gel-wtmenu-chip gel-aero-pink' },
            { open: '++W+(', close: '++', className: 'gel-wtmenu-chip gel-aero-white' },
            { open: '++FG+(', close: '++', className: 'gel-wtmenu-chip gel-aero-fog' },
            { open: '++SL+(', close: '++', className: 'gel-wtmenu-chip gel-aero-slate' },
            { open: '++BK+(', close: '++', className: 'gel-wtmenu-chip gel-aero-black' },
            { open: '++R$(', close: '++', className: 'gel-wtfilm-chip gel-aero-red' },
            { open: '++O$(', close: '++', className: 'gel-wtfilm-chip gel-aero-orange' },
            { open: '++GL$(', close: '++', className: 'gel-wtfilm-chip gel-aero-gold' },
            { open: '++Y$(', close: '++', className: 'gel-wtfilm-chip gel-aero-yellow' },
            { open: '++L$(', close: '++', className: 'gel-wtfilm-chip gel-aero-lime' },
            { open: '++G$(', close: '++', className: 'gel-wtfilm-chip gel-aero-green' },
            { open: '++TU$(', close: '++', className: 'gel-wtfilm-chip gel-aero-turquoise' },
            { open: '++T$(', close: '++', className: 'gel-wtfilm-chip gel-aero-teal' },
            { open: '++C$(', close: '++', className: 'gel-wtfilm-chip gel-aero-cyan' },
            { open: '++B$(', close: '++', className: 'gel-wtfilm-chip gel-aero-blue' },
            { open: '++PR$(', close: '++', className: 'gel-wtfilm-chip gel-aero-purple' },
            { open: '++PK$(', close: '++', className: 'gel-wtfilm-chip gel-aero-pink' },
            { open: '++W$(', close: '++', className: 'gel-wtfilm-chip gel-aero-white' },
            { open: '++FG$(', close: '++', className: 'gel-wtfilm-chip gel-aero-fog' },
            { open: '++SL$(', close: '++', className: 'gel-wtfilm-chip gel-aero-slate' },
            { open: '++BK$(', close: '++', className: 'gel-wtfilm-chip gel-aero-black' },
            { open: '++R@(', close: '++', className: 'gel-wtcloud-chip gel-aero-red' },
            { open: '++O@(', close: '++', className: 'gel-wtcloud-chip gel-aero-orange' },
            { open: '++GL@(', close: '++', className: 'gel-wtcloud-chip gel-aero-gold' },
            { open: '++Y@(', close: '++', className: 'gel-wtcloud-chip gel-aero-yellow' },
            { open: '++L@(', close: '++', className: 'gel-wtcloud-chip gel-aero-lime' },
            { open: '++G@(', close: '++', className: 'gel-wtcloud-chip gel-aero-green' },
            { open: '++TU@(', close: '++', className: 'gel-wtcloud-chip gel-aero-turquoise' },
            { open: '++T@(', close: '++', className: 'gel-wtcloud-chip gel-aero-teal' },
            { open: '++C@(', close: '++', className: 'gel-wtcloud-chip gel-aero-cyan' },
            { open: '++B@(', close: '++', className: 'gel-wtcloud-chip gel-aero-blue' },
            { open: '++PR@(', close: '++', className: 'gel-wtcloud-chip gel-aero-purple' },
            { open: '++PK@(', close: '++', className: 'gel-wtcloud-chip gel-aero-pink' },
            { open: '++W@(', close: '++', className: 'gel-wtcloud-chip gel-aero-white' },
            { open: '++FG@(', close: '++', className: 'gel-wtcloud-chip gel-aero-fog' },
            { open: '++SL@(', close: '++', className: 'gel-wtcloud-chip gel-aero-slate' },
            { open: '++BK@(', close: '++', className: 'gel-wtcloud-chip gel-aero-black' },
            { open: '++R_(', close: '++', className: 'gel-wtbeam-chip gel-aero-red' },
            { open: '++O_(', close: '++', className: 'gel-wtbeam-chip gel-aero-orange' },
            { open: '++GL_(', close: '++', className: 'gel-wtbeam-chip gel-aero-gold' },
            { open: '++Y_(', close: '++', className: 'gel-wtbeam-chip gel-aero-yellow' },
            { open: '++L_(', close: '++', className: 'gel-wtbeam-chip gel-aero-lime' },
            { open: '++G_(', close: '++', className: 'gel-wtbeam-chip gel-aero-green' },
            { open: '++TU_(', close: '++', className: 'gel-wtbeam-chip gel-aero-turquoise' },
            { open: '++T_(', close: '++', className: 'gel-wtbeam-chip gel-aero-teal' },
            { open: '++C_(', close: '++', className: 'gel-wtbeam-chip gel-aero-cyan' },
            { open: '++B_(', close: '++', className: 'gel-wtbeam-chip gel-aero-blue' },
            { open: '++PR_(', close: '++', className: 'gel-wtbeam-chip gel-aero-purple' },
            { open: '++PK_(', close: '++', className: 'gel-wtbeam-chip gel-aero-pink' },
            { open: '++W_(', close: '++', className: 'gel-wtbeam-chip gel-aero-white' },
            { open: '++FG_(', close: '++', className: 'gel-wtbeam-chip gel-aero-fog' },
            { open: '++SL_(', close: '++', className: 'gel-wtbeam-chip gel-aero-slate' },
            { open: '++BK_(', close: '++', className: 'gel-wtbeam-chip gel-aero-black' },
            { open: '++R1(', close: '++', className: 'gel-wtterra-chip gel-aero-red' },
            { open: '++O1(', close: '++', className: 'gel-wtterra-chip gel-aero-orange' },
            { open: '++GL1(', close: '++', className: 'gel-wtterra-chip gel-aero-gold' },
            { open: '++Y1(', close: '++', className: 'gel-wtterra-chip gel-aero-yellow' },
            { open: '++L1(', close: '++', className: 'gel-wtterra-chip gel-aero-lime' },
            { open: '++G1(', close: '++', className: 'gel-wtterra-chip gel-aero-green' },
            { open: '++TU1(', close: '++', className: 'gel-wtterra-chip gel-aero-turquoise' },
            { open: '++T1(', close: '++', className: 'gel-wtterra-chip gel-aero-teal' },
            { open: '++C1(', close: '++', className: 'gel-wtterra-chip gel-aero-cyan' },
            { open: '++B1(', close: '++', className: 'gel-wtterra-chip gel-aero-blue' },
            { open: '++PR1(', close: '++', className: 'gel-wtterra-chip gel-aero-purple' },
            { open: '++PK1(', close: '++', className: 'gel-wtterra-chip gel-aero-pink' },
            { open: '++W1(', close: '++', className: 'gel-wtterra-chip gel-aero-white' },
            { open: '++FG1(', close: '++', className: 'gel-wtterra-chip gel-aero-fog' },
            { open: '++SL1(', close: '++', className: 'gel-wtterra-chip gel-aero-slate' },
            { open: '++BK1(', close: '++', className: 'gel-wtterra-chip gel-aero-black' },
            { open: '++R2(', close: '++', className: 'gel-wtbubble-chip gel-aero-red' },
            { open: '++O2(', close: '++', className: 'gel-wtbubble-chip gel-aero-orange' },
            { open: '++GL2(', close: '++', className: 'gel-wtbubble-chip gel-aero-gold' },
            { open: '++Y2(', close: '++', className: 'gel-wtbubble-chip gel-aero-yellow' },
            { open: '++L2(', close: '++', className: 'gel-wtbubble-chip gel-aero-lime' },
            { open: '++G2(', close: '++', className: 'gel-wtbubble-chip gel-aero-green' },
            { open: '++TU2(', close: '++', className: 'gel-wtbubble-chip gel-aero-turquoise' },
            { open: '++T2(', close: '++', className: 'gel-wtbubble-chip gel-aero-teal' },
            { open: '++C2(', close: '++', className: 'gel-wtbubble-chip gel-aero-cyan' },
            { open: '++B2(', close: '++', className: 'gel-wtbubble-chip gel-aero-blue' },
            { open: '++PR2(', close: '++', className: 'gel-wtbubble-chip gel-aero-purple' },
            { open: '++PK2(', close: '++', className: 'gel-wtbubble-chip gel-aero-pink' },
            { open: '++W2(', close: '++', className: 'gel-wtbubble-chip gel-aero-white' },
            { open: '++FG2(', close: '++', className: 'gel-wtbubble-chip gel-aero-fog' },
            { open: '++SL2(', close: '++', className: 'gel-wtbubble-chip gel-aero-slate' },
            { open: '++BK2(', close: '++', className: 'gel-wtbubble-chip gel-aero-black' },
            { open: '++R3(', close: '++', className: 'gel-wtpad-chip gel-aero-red' },
            { open: '++O3(', close: '++', className: 'gel-wtpad-chip gel-aero-orange' },
            { open: '++GL3(', close: '++', className: 'gel-wtpad-chip gel-aero-gold' },
            { open: '++Y3(', close: '++', className: 'gel-wtpad-chip gel-aero-yellow' },
            { open: '++L3(', close: '++', className: 'gel-wtpad-chip gel-aero-lime' },
            { open: '++G3(', close: '++', className: 'gel-wtpad-chip gel-aero-green' },
            { open: '++TU3(', close: '++', className: 'gel-wtpad-chip gel-aero-turquoise' },
            { open: '++T3(', close: '++', className: 'gel-wtpad-chip gel-aero-teal' },
            { open: '++C3(', close: '++', className: 'gel-wtpad-chip gel-aero-cyan' },
            { open: '++B3(', close: '++', className: 'gel-wtpad-chip gel-aero-blue' },
            { open: '++PR3(', close: '++', className: 'gel-wtpad-chip gel-aero-purple' },
            { open: '++PK3(', close: '++', className: 'gel-wtpad-chip gel-aero-pink' },
            { open: '++W3(', close: '++', className: 'gel-wtpad-chip gel-aero-white' },
            { open: '++FG3(', close: '++', className: 'gel-wtpad-chip gel-aero-fog' },
            { open: '++SL3(', close: '++', className: 'gel-wtpad-chip gel-aero-slate' },
            { open: '++BK3(', close: '++', className: 'gel-wtpad-chip gel-aero-black' },
            { open: '++R4(', close: '++', className: 'gel-wtfolder-chip gel-aero-red' },
            { open: '++O4(', close: '++', className: 'gel-wtfolder-chip gel-aero-orange' },
            { open: '++GL4(', close: '++', className: 'gel-wtfolder-chip gel-aero-gold' },
            { open: '++Y4(', close: '++', className: 'gel-wtfolder-chip gel-aero-yellow' },
            { open: '++L4(', close: '++', className: 'gel-wtfolder-chip gel-aero-lime' },
            { open: '++G4(', close: '++', className: 'gel-wtfolder-chip gel-aero-green' },
            { open: '++TU4(', close: '++', className: 'gel-wtfolder-chip gel-aero-turquoise' },
            { open: '++T4(', close: '++', className: 'gel-wtfolder-chip gel-aero-teal' },
            { open: '++C4(', close: '++', className: 'gel-wtfolder-chip gel-aero-cyan' },
            { open: '++B4(', close: '++', className: 'gel-wtfolder-chip gel-aero-blue' },
            { open: '++PR4(', close: '++', className: 'gel-wtfolder-chip gel-aero-purple' },
            { open: '++PK4(', close: '++', className: 'gel-wtfolder-chip gel-aero-pink' },
            { open: '++W4(', close: '++', className: 'gel-wtfolder-chip gel-aero-white' },
            { open: '++FG4(', close: '++', className: 'gel-wtfolder-chip gel-aero-fog' },
            { open: '++SL4(', close: '++', className: 'gel-wtfolder-chip gel-aero-slate' },
            { open: '++BK4(', close: '++', className: 'gel-wtfolder-chip gel-aero-black' },
            { open: '++R+)', close: '++', className: 'gel-mqcloud-chip gel-aero-red' },
            { open: '++O+)', close: '++', className: 'gel-mqcloud-chip gel-aero-orange' },
            { open: '++GL+)', close: '++', className: 'gel-mqcloud-chip gel-aero-gold' },
            { open: '++Y+)', close: '++', className: 'gel-mqcloud-chip gel-aero-yellow' },
            { open: '++L+)', close: '++', className: 'gel-mqcloud-chip gel-aero-lime' },
            { open: '++G+)', close: '++', className: 'gel-mqcloud-chip gel-aero-green' },
            { open: '++TU+)', close: '++', className: 'gel-mqcloud-chip gel-aero-turquoise' },
            { open: '++T+)', close: '++', className: 'gel-mqcloud-chip gel-aero-teal' },
            { open: '++C+)', close: '++', className: 'gel-mqcloud-chip gel-aero-cyan' },
            { open: '++B+)', close: '++', className: 'gel-mqcloud-chip gel-aero-blue' },
            { open: '++PR+)', close: '++', className: 'gel-mqcloud-chip gel-aero-purple' },
            { open: '++PK+)', close: '++', className: 'gel-mqcloud-chip gel-aero-pink' },
            { open: '++W+)', close: '++', className: 'gel-mqcloud-chip gel-aero-white' },
            { open: '++FG+)', close: '++', className: 'gel-mqcloud-chip gel-aero-fog' },
            { open: '++SL+)', close: '++', className: 'gel-mqcloud-chip gel-aero-slate' },
            { open: '++BK+)', close: '++', className: 'gel-mqcloud-chip gel-aero-black' },
            { open: '++R$)', close: '++', className: 'gel-mqscroll-chip gel-aero-red' },
            { open: '++O$)', close: '++', className: 'gel-mqscroll-chip gel-aero-orange' },
            { open: '++GL$)', close: '++', className: 'gel-mqscroll-chip gel-aero-gold' },
            { open: '++Y$)', close: '++', className: 'gel-mqscroll-chip gel-aero-yellow' },
            { open: '++L$)', close: '++', className: 'gel-mqscroll-chip gel-aero-lime' },
            { open: '++G$)', close: '++', className: 'gel-mqscroll-chip gel-aero-green' },
            { open: '++TU$)', close: '++', className: 'gel-mqscroll-chip gel-aero-turquoise' },
            { open: '++T$)', close: '++', className: 'gel-mqscroll-chip gel-aero-teal' },
            { open: '++C$)', close: '++', className: 'gel-mqscroll-chip gel-aero-cyan' },
            { open: '++B$)', close: '++', className: 'gel-mqscroll-chip gel-aero-blue' },
            { open: '++PR$)', close: '++', className: 'gel-mqscroll-chip gel-aero-purple' },
            { open: '++PK$)', close: '++', className: 'gel-mqscroll-chip gel-aero-pink' },
            { open: '++W$)', close: '++', className: 'gel-mqscroll-chip gel-aero-white' },
            { open: '++FG$)', close: '++', className: 'gel-mqscroll-chip gel-aero-fog' },
            { open: '++SL$)', close: '++', className: 'gel-mqscroll-chip gel-aero-slate' },
            { open: '++BK$)', close: '++', className: 'gel-mqscroll-chip gel-aero-black' },
            { open: '++R@)', close: '++', className: 'gel-mqcut-chip gel-aero-red' },
            { open: '++O@)', close: '++', className: 'gel-mqcut-chip gel-aero-orange' },
            { open: '++GL@)', close: '++', className: 'gel-mqcut-chip gel-aero-gold' },
            { open: '++Y@)', close: '++', className: 'gel-mqcut-chip gel-aero-yellow' },
            { open: '++L@)', close: '++', className: 'gel-mqcut-chip gel-aero-lime' },
            { open: '++G@)', close: '++', className: 'gel-mqcut-chip gel-aero-green' },
            { open: '++TU@)', close: '++', className: 'gel-mqcut-chip gel-aero-turquoise' },
            { open: '++T@)', close: '++', className: 'gel-mqcut-chip gel-aero-teal' },
            { open: '++C@)', close: '++', className: 'gel-mqcut-chip gel-aero-cyan' },
            { open: '++B@)', close: '++', className: 'gel-mqcut-chip gel-aero-blue' },
            { open: '++PR@)', close: '++', className: 'gel-mqcut-chip gel-aero-purple' },
            { open: '++PK@)', close: '++', className: 'gel-mqcut-chip gel-aero-pink' },
            { open: '++W@)', close: '++', className: 'gel-mqcut-chip gel-aero-white' },
            { open: '++FG@)', close: '++', className: 'gel-mqcut-chip gel-aero-fog' },
            { open: '++SL@)', close: '++', className: 'gel-mqcut-chip gel-aero-slate' },
            { open: '++BK@)', close: '++', className: 'gel-mqcut-chip gel-aero-black' },
            { open: '++R_)', close: '++', className: 'gel-mqbrick-chip gel-aero-red' },
            { open: '++O_)', close: '++', className: 'gel-mqbrick-chip gel-aero-orange' },
            { open: '++GL_)', close: '++', className: 'gel-mqbrick-chip gel-aero-gold' },
            { open: '++Y_)', close: '++', className: 'gel-mqbrick-chip gel-aero-yellow' },
            { open: '++L_)', close: '++', className: 'gel-mqbrick-chip gel-aero-lime' },
            { open: '++G_)', close: '++', className: 'gel-mqbrick-chip gel-aero-green' },
            { open: '++TU_)', close: '++', className: 'gel-mqbrick-chip gel-aero-turquoise' },
            { open: '++T_)', close: '++', className: 'gel-mqbrick-chip gel-aero-teal' },
            { open: '++C_)', close: '++', className: 'gel-mqbrick-chip gel-aero-cyan' },
            { open: '++B_)', close: '++', className: 'gel-mqbrick-chip gel-aero-blue' },
            { open: '++PR_)', close: '++', className: 'gel-mqbrick-chip gel-aero-purple' },
            { open: '++PK_)', close: '++', className: 'gel-mqbrick-chip gel-aero-pink' },
            { open: '++W_)', close: '++', className: 'gel-mqbrick-chip gel-aero-white' },
            { open: '++FG_)', close: '++', className: 'gel-mqbrick-chip gel-aero-fog' },
            { open: '++SL_)', close: '++', className: 'gel-mqbrick-chip gel-aero-slate' },
            { open: '++BK_)', close: '++', className: 'gel-mqbrick-chip gel-aero-black' },
            { open: '++R1)', close: '++', className: 'gel-mqslant-chip gel-aero-red' },
            { open: '++O1)', close: '++', className: 'gel-mqslant-chip gel-aero-orange' },
            { open: '++GL1)', close: '++', className: 'gel-mqslant-chip gel-aero-gold' },
            { open: '++Y1)', close: '++', className: 'gel-mqslant-chip gel-aero-yellow' },
            { open: '++L1)', close: '++', className: 'gel-mqslant-chip gel-aero-lime' },
            { open: '++G1)', close: '++', className: 'gel-mqslant-chip gel-aero-green' },
            { open: '++TU1)', close: '++', className: 'gel-mqslant-chip gel-aero-turquoise' },
            { open: '++T1)', close: '++', className: 'gel-mqslant-chip gel-aero-teal' },
            { open: '++C1)', close: '++', className: 'gel-mqslant-chip gel-aero-cyan' },
            { open: '++B1)', close: '++', className: 'gel-mqslant-chip gel-aero-blue' },
            { open: '++PR1)', close: '++', className: 'gel-mqslant-chip gel-aero-purple' },
            { open: '++PK1)', close: '++', className: 'gel-mqslant-chip gel-aero-pink' },
            { open: '++W1)', close: '++', className: 'gel-mqslant-chip gel-aero-white' },
            { open: '++FG1)', close: '++', className: 'gel-mqslant-chip gel-aero-fog' },
            { open: '++SL1)', close: '++', className: 'gel-mqslant-chip gel-aero-slate' },
            { open: '++BK1)', close: '++', className: 'gel-mqslant-chip gel-aero-black' },
            { open: '++R2)', close: '++', className: 'gel-mqband-chip gel-aero-red' },
            { open: '++O2)', close: '++', className: 'gel-mqband-chip gel-aero-orange' },
            { open: '++GL2)', close: '++', className: 'gel-mqband-chip gel-aero-gold' },
            { open: '++Y2)', close: '++', className: 'gel-mqband-chip gel-aero-yellow' },
            { open: '++L2)', close: '++', className: 'gel-mqband-chip gel-aero-lime' },
            { open: '++G2)', close: '++', className: 'gel-mqband-chip gel-aero-green' },
            { open: '++TU2)', close: '++', className: 'gel-mqband-chip gel-aero-turquoise' },
            { open: '++T2)', close: '++', className: 'gel-mqband-chip gel-aero-teal' },
            { open: '++C2)', close: '++', className: 'gel-mqband-chip gel-aero-cyan' },
            { open: '++B2)', close: '++', className: 'gel-mqband-chip gel-aero-blue' },
            { open: '++PR2)', close: '++', className: 'gel-mqband-chip gel-aero-purple' },
            { open: '++PK2)', close: '++', className: 'gel-mqband-chip gel-aero-pink' },
            { open: '++W2)', close: '++', className: 'gel-mqband-chip gel-aero-white' },
            { open: '++FG2)', close: '++', className: 'gel-mqband-chip gel-aero-fog' },
            { open: '++SL2)', close: '++', className: 'gel-mqband-chip gel-aero-slate' },
            { open: '++BK2)', close: '++', className: 'gel-mqband-chip gel-aero-black' },
            { open: '++R3)', close: '++', className: 'gel-mqglint-chip gel-aero-red' },
            { open: '++O3)', close: '++', className: 'gel-mqglint-chip gel-aero-orange' },
            { open: '++GL3)', close: '++', className: 'gel-mqglint-chip gel-aero-gold' },
            { open: '++Y3)', close: '++', className: 'gel-mqglint-chip gel-aero-yellow' },
            { open: '++L3)', close: '++', className: 'gel-mqglint-chip gel-aero-lime' },
            { open: '++G3)', close: '++', className: 'gel-mqglint-chip gel-aero-green' },
            { open: '++TU3)', close: '++', className: 'gel-mqglint-chip gel-aero-turquoise' },
            { open: '++T3)', close: '++', className: 'gel-mqglint-chip gel-aero-teal' },
            { open: '++C3)', close: '++', className: 'gel-mqglint-chip gel-aero-cyan' },
            { open: '++B3)', close: '++', className: 'gel-mqglint-chip gel-aero-blue' },
            { open: '++PR3)', close: '++', className: 'gel-mqglint-chip gel-aero-purple' },
            { open: '++PK3)', close: '++', className: 'gel-mqglint-chip gel-aero-pink' },
            { open: '++W3)', close: '++', className: 'gel-mqglint-chip gel-aero-white' },
            { open: '++FG3)', close: '++', className: 'gel-mqglint-chip gel-aero-fog' },
            { open: '++SL3)', close: '++', className: 'gel-mqglint-chip gel-aero-slate' },
            { open: '++BK3)', close: '++', className: 'gel-mqglint-chip gel-aero-black' },
            { open: '++R4)', close: '++', className: 'gel-mqfoam-chip gel-aero-red' },
            { open: '++O4)', close: '++', className: 'gel-mqfoam-chip gel-aero-orange' },
            { open: '++GL4)', close: '++', className: 'gel-mqfoam-chip gel-aero-gold' },
            { open: '++Y4)', close: '++', className: 'gel-mqfoam-chip gel-aero-yellow' },
            { open: '++L4)', close: '++', className: 'gel-mqfoam-chip gel-aero-lime' },
            { open: '++G4)', close: '++', className: 'gel-mqfoam-chip gel-aero-green' },
            { open: '++TU4)', close: '++', className: 'gel-mqfoam-chip gel-aero-turquoise' },
            { open: '++T4)', close: '++', className: 'gel-mqfoam-chip gel-aero-teal' },
            { open: '++C4)', close: '++', className: 'gel-mqfoam-chip gel-aero-cyan' },
            { open: '++B4)', close: '++', className: 'gel-mqfoam-chip gel-aero-blue' },
            { open: '++PR4)', close: '++', className: 'gel-mqfoam-chip gel-aero-purple' },
            { open: '++PK4)', close: '++', className: 'gel-mqfoam-chip gel-aero-pink' },
            { open: '++W4)', close: '++', className: 'gel-mqfoam-chip gel-aero-white' },
            { open: '++FG4)', close: '++', className: 'gel-mqfoam-chip gel-aero-fog' },
            { open: '++SL4)', close: '++', className: 'gel-mqfoam-chip gel-aero-slate' },
            { open: '++BK4)', close: '++', className: 'gel-mqfoam-chip gel-aero-black' },
            { open: '++R5)', close: '++', className: 'gel-mqnote-chip gel-aero-red' },
            { open: '++O5)', close: '++', className: 'gel-mqnote-chip gel-aero-orange' },
            { open: '++GL5)', close: '++', className: 'gel-mqnote-chip gel-aero-gold' },
            { open: '++Y5)', close: '++', className: 'gel-mqnote-chip gel-aero-yellow' },
            { open: '++L5)', close: '++', className: 'gel-mqnote-chip gel-aero-lime' },
            { open: '++G5)', close: '++', className: 'gel-mqnote-chip gel-aero-green' },
            { open: '++TU5)', close: '++', className: 'gel-mqnote-chip gel-aero-turquoise' },
            { open: '++T5)', close: '++', className: 'gel-mqnote-chip gel-aero-teal' },
            { open: '++C5)', close: '++', className: 'gel-mqnote-chip gel-aero-cyan' },
            { open: '++B5)', close: '++', className: 'gel-mqnote-chip gel-aero-blue' },
            { open: '++PR5)', close: '++', className: 'gel-mqnote-chip gel-aero-purple' },
            { open: '++PK5)', close: '++', className: 'gel-mqnote-chip gel-aero-pink' },
            { open: '++W5)', close: '++', className: 'gel-mqnote-chip gel-aero-white' },
            { open: '++FG5)', close: '++', className: 'gel-mqnote-chip gel-aero-fog' },
            { open: '++SL5)', close: '++', className: 'gel-mqnote-chip gel-aero-slate' },
            { open: '++BK5)', close: '++', className: 'gel-mqnote-chip gel-aero-black' },
            { open: '++R6)', close: '++', className: 'gel-mqpunch-chip gel-aero-red' },
            { open: '++O6)', close: '++', className: 'gel-mqpunch-chip gel-aero-orange' },
            { open: '++GL6)', close: '++', className: 'gel-mqpunch-chip gel-aero-gold' },
            { open: '++Y6)', close: '++', className: 'gel-mqpunch-chip gel-aero-yellow' },
            { open: '++L6)', close: '++', className: 'gel-mqpunch-chip gel-aero-lime' },
            { open: '++G6)', close: '++', className: 'gel-mqpunch-chip gel-aero-green' },
            { open: '++TU6)', close: '++', className: 'gel-mqpunch-chip gel-aero-turquoise' },
            { open: '++T6)', close: '++', className: 'gel-mqpunch-chip gel-aero-teal' },
            { open: '++C6)', close: '++', className: 'gel-mqpunch-chip gel-aero-cyan' },
            { open: '++B6)', close: '++', className: 'gel-mqpunch-chip gel-aero-blue' },
            { open: '++PR6)', close: '++', className: 'gel-mqpunch-chip gel-aero-purple' },
            { open: '++PK6)', close: '++', className: 'gel-mqpunch-chip gel-aero-pink' },
            { open: '++W6)', close: '++', className: 'gel-mqpunch-chip gel-aero-white' },
            { open: '++FG6)', close: '++', className: 'gel-mqpunch-chip gel-aero-fog' },
            { open: '++SL6)', close: '++', className: 'gel-mqpunch-chip gel-aero-slate' },
            { open: '++BK6)', close: '++', className: 'gel-mqpunch-chip gel-aero-black' },
            { open: '++R7)', close: '++', className: 'gel-mqcheck-chip gel-aero-red' },
            { open: '++O7)', close: '++', className: 'gel-mqcheck-chip gel-aero-orange' },
            { open: '++GL7)', close: '++', className: 'gel-mqcheck-chip gel-aero-gold' },
            { open: '++Y7)', close: '++', className: 'gel-mqcheck-chip gel-aero-yellow' },
            { open: '++L7)', close: '++', className: 'gel-mqcheck-chip gel-aero-lime' },
            { open: '++G7)', close: '++', className: 'gel-mqcheck-chip gel-aero-green' },
            { open: '++TU7)', close: '++', className: 'gel-mqcheck-chip gel-aero-turquoise' },
            { open: '++T7)', close: '++', className: 'gel-mqcheck-chip gel-aero-teal' },
            { open: '++C7)', close: '++', className: 'gel-mqcheck-chip gel-aero-cyan' },
            { open: '++B7)', close: '++', className: 'gel-mqcheck-chip gel-aero-blue' },
            { open: '++PR7)', close: '++', className: 'gel-mqcheck-chip gel-aero-purple' },
            { open: '++PK7)', close: '++', className: 'gel-mqcheck-chip gel-aero-pink' },
            { open: '++W7)', close: '++', className: 'gel-mqcheck-chip gel-aero-white' },
            { open: '++FG7)', close: '++', className: 'gel-mqcheck-chip gel-aero-fog' },
            { open: '++SL7)', close: '++', className: 'gel-mqcheck-chip gel-aero-slate' },
            { open: '++BK7)', close: '++', className: 'gel-mqcheck-chip gel-aero-black' },
            { open: '++R8)', close: '++', className: 'gel-mqscan-chip gel-aero-red' },
            { open: '++O8)', close: '++', className: 'gel-mqscan-chip gel-aero-orange' },
            { open: '++GL8)', close: '++', className: 'gel-mqscan-chip gel-aero-gold' },
            { open: '++Y8)', close: '++', className: 'gel-mqscan-chip gel-aero-yellow' },
            { open: '++L8)', close: '++', className: 'gel-mqscan-chip gel-aero-lime' },
            { open: '++G8)', close: '++', className: 'gel-mqscan-chip gel-aero-green' },
            { open: '++TU8)', close: '++', className: 'gel-mqscan-chip gel-aero-turquoise' },
            { open: '++T8)', close: '++', className: 'gel-mqscan-chip gel-aero-teal' },
            { open: '++C8)', close: '++', className: 'gel-mqscan-chip gel-aero-cyan' },
            { open: '++B8)', close: '++', className: 'gel-mqscan-chip gel-aero-blue' },
            { open: '++PR8)', close: '++', className: 'gel-mqscan-chip gel-aero-purple' },
            { open: '++PK8)', close: '++', className: 'gel-mqscan-chip gel-aero-pink' },
            { open: '++W8)', close: '++', className: 'gel-mqscan-chip gel-aero-white' },
            { open: '++FG8)', close: '++', className: 'gel-mqscan-chip gel-aero-fog' },
            { open: '++SL8)', close: '++', className: 'gel-mqscan-chip gel-aero-slate' },
            { open: '++BK8)', close: '++', className: 'gel-mqscan-chip gel-aero-black' },
            { open: '++R9)', close: '++', className: 'gel-mqroller-chip gel-aero-red' },
            { open: '++O9)', close: '++', className: 'gel-mqroller-chip gel-aero-orange' },
            { open: '++GL9)', close: '++', className: 'gel-mqroller-chip gel-aero-gold' },
            { open: '++Y9)', close: '++', className: 'gel-mqroller-chip gel-aero-yellow' },
            { open: '++L9)', close: '++', className: 'gel-mqroller-chip gel-aero-lime' },
            { open: '++G9)', close: '++', className: 'gel-mqroller-chip gel-aero-green' },
            { open: '++TU9)', close: '++', className: 'gel-mqroller-chip gel-aero-turquoise' },
            { open: '++T9)', close: '++', className: 'gel-mqroller-chip gel-aero-teal' },
            { open: '++C9)', close: '++', className: 'gel-mqroller-chip gel-aero-cyan' },
            { open: '++B9)', close: '++', className: 'gel-mqroller-chip gel-aero-blue' },
            { open: '++PR9)', close: '++', className: 'gel-mqroller-chip gel-aero-purple' },
            { open: '++PK9)', close: '++', className: 'gel-mqroller-chip gel-aero-pink' },
            { open: '++W9)', close: '++', className: 'gel-mqroller-chip gel-aero-white' },
            { open: '++FG9)', close: '++', className: 'gel-mqroller-chip gel-aero-fog' },
            { open: '++SL9)', close: '++', className: 'gel-mqroller-chip gel-aero-slate' },
            { open: '++BK9)', close: '++', className: 'gel-mqroller-chip gel-aero-black' },
            { open: '++R0)', close: '++', className: 'gel-mqtide-chip gel-aero-red' },
            { open: '++O0)', close: '++', className: 'gel-mqtide-chip gel-aero-orange' },
            { open: '++GL0)', close: '++', className: 'gel-mqtide-chip gel-aero-gold' },
            { open: '++Y0)', close: '++', className: 'gel-mqtide-chip gel-aero-yellow' },
            { open: '++L0)', close: '++', className: 'gel-mqtide-chip gel-aero-lime' },
            { open: '++G0)', close: '++', className: 'gel-mqtide-chip gel-aero-green' },
            { open: '++TU0)', close: '++', className: 'gel-mqtide-chip gel-aero-turquoise' },
            { open: '++T0)', close: '++', className: 'gel-mqtide-chip gel-aero-teal' },
            { open: '++C0)', close: '++', className: 'gel-mqtide-chip gel-aero-cyan' },
            { open: '++B0)', close: '++', className: 'gel-mqtide-chip gel-aero-blue' },
            { open: '++PR0)', close: '++', className: 'gel-mqtide-chip gel-aero-purple' },
            { open: '++PK0)', close: '++', className: 'gel-mqtide-chip gel-aero-pink' },
            { open: '++W0)', close: '++', className: 'gel-mqtide-chip gel-aero-white' },
            { open: '++FG0)', close: '++', className: 'gel-mqtide-chip gel-aero-fog' },
            { open: '++SL0)', close: '++', className: 'gel-mqtide-chip gel-aero-slate' },
            { open: '++BK0)', close: '++', className: 'gel-mqtide-chip gel-aero-black' },
            { open: '++R8}', close: '++', className: 'gel-mqcurl-chip gel-aero-red' },
            { open: '++O8}', close: '++', className: 'gel-mqcurl-chip gel-aero-orange' },
            { open: '++GL8}', close: '++', className: 'gel-mqcurl-chip gel-aero-gold' },
            { open: '++Y8}', close: '++', className: 'gel-mqcurl-chip gel-aero-yellow' },
            { open: '++L8}', close: '++', className: 'gel-mqcurl-chip gel-aero-lime' },
            { open: '++G8}', close: '++', className: 'gel-mqcurl-chip gel-aero-green' },
            { open: '++TU8}', close: '++', className: 'gel-mqcurl-chip gel-aero-turquoise' },
            { open: '++T8}', close: '++', className: 'gel-mqcurl-chip gel-aero-teal' },
            { open: '++C8}', close: '++', className: 'gel-mqcurl-chip gel-aero-cyan' },
            { open: '++B8}', close: '++', className: 'gel-mqcurl-chip gel-aero-blue' },
            { open: '++PR8}', close: '++', className: 'gel-mqcurl-chip gel-aero-purple' },
            { open: '++PK8}', close: '++', className: 'gel-mqcurl-chip gel-aero-pink' },
            { open: '++W8}', close: '++', className: 'gel-mqcurl-chip gel-aero-white' },
            { open: '++FG8}', close: '++', className: 'gel-mqcurl-chip gel-aero-fog' },
            { open: '++SL8}', close: '++', className: 'gel-mqcurl-chip gel-aero-slate' },
            { open: '++BK8}', close: '++', className: 'gel-mqcurl-chip gel-aero-black' },
            { open: '++R9}', close: '++', className: 'gel-mqseal-chip gel-aero-red' },
            { open: '++O9}', close: '++', className: 'gel-mqseal-chip gel-aero-orange' },
            { open: '++GL9}', close: '++', className: 'gel-mqseal-chip gel-aero-gold' },
            { open: '++Y9}', close: '++', className: 'gel-mqseal-chip gel-aero-yellow' },
            { open: '++L9}', close: '++', className: 'gel-mqseal-chip gel-aero-lime' },
            { open: '++G9}', close: '++', className: 'gel-mqseal-chip gel-aero-green' },
            { open: '++TU9}', close: '++', className: 'gel-mqseal-chip gel-aero-turquoise' },
            { open: '++T9}', close: '++', className: 'gel-mqseal-chip gel-aero-teal' },
            { open: '++C9}', close: '++', className: 'gel-mqseal-chip gel-aero-cyan' },
            { open: '++B9}', close: '++', className: 'gel-mqseal-chip gel-aero-blue' },
            { open: '++PR9}', close: '++', className: 'gel-mqseal-chip gel-aero-purple' },
            { open: '++PK9}', close: '++', className: 'gel-mqseal-chip gel-aero-pink' },
            { open: '++W9}', close: '++', className: 'gel-mqseal-chip gel-aero-white' },
            { open: '++FG9}', close: '++', className: 'gel-mqseal-chip gel-aero-fog' },
            { open: '++SL9}', close: '++', className: 'gel-mqseal-chip gel-aero-slate' },
            { open: '++BK9}', close: '++', className: 'gel-mqseal-chip gel-aero-black' },
            { open: '++R0}', close: '++', className: 'gel-mqhalo-chip gel-aero-red' },
            { open: '++O0}', close: '++', className: 'gel-mqhalo-chip gel-aero-orange' },
            { open: '++GL0}', close: '++', className: 'gel-mqhalo-chip gel-aero-gold' },
            { open: '++Y0}', close: '++', className: 'gel-mqhalo-chip gel-aero-yellow' },
            { open: '++L0}', close: '++', className: 'gel-mqhalo-chip gel-aero-lime' },
            { open: '++G0}', close: '++', className: 'gel-mqhalo-chip gel-aero-green' },
            { open: '++TU0}', close: '++', className: 'gel-mqhalo-chip gel-aero-turquoise' },
            { open: '++T0}', close: '++', className: 'gel-mqhalo-chip gel-aero-teal' },
            { open: '++C0}', close: '++', className: 'gel-mqhalo-chip gel-aero-cyan' },
            { open: '++B0}', close: '++', className: 'gel-mqhalo-chip gel-aero-blue' },
            { open: '++PR0}', close: '++', className: 'gel-mqhalo-chip gel-aero-purple' },
            { open: '++PK0}', close: '++', className: 'gel-mqhalo-chip gel-aero-pink' },
            { open: '++W0}', close: '++', className: 'gel-mqhalo-chip gel-aero-white' },
            { open: '++FG0}', close: '++', className: 'gel-mqhalo-chip gel-aero-fog' },
            { open: '++SL0}', close: '++', className: 'gel-mqhalo-chip gel-aero-slate' },
            { open: '++BK0}', close: '++', className: 'gel-mqhalo-chip gel-aero-black' },
            { open: '++R8:', close: '++', className: 'gel-mqpebble-chip gel-aero-red' },
            { open: '++O8:', close: '++', className: 'gel-mqpebble-chip gel-aero-orange' },
            { open: '++GL8:', close: '++', className: 'gel-mqpebble-chip gel-aero-gold' },
            { open: '++Y8:', close: '++', className: 'gel-mqpebble-chip gel-aero-yellow' },
            { open: '++L8:', close: '++', className: 'gel-mqpebble-chip gel-aero-lime' },
            { open: '++G8:', close: '++', className: 'gel-mqpebble-chip gel-aero-green' },
            { open: '++TU8:', close: '++', className: 'gel-mqpebble-chip gel-aero-turquoise' },
            { open: '++T8:', close: '++', className: 'gel-mqpebble-chip gel-aero-teal' },
            { open: '++C8:', close: '++', className: 'gel-mqpebble-chip gel-aero-cyan' },
            { open: '++B8:', close: '++', className: 'gel-mqpebble-chip gel-aero-blue' },
            { open: '++PR8:', close: '++', className: 'gel-mqpebble-chip gel-aero-purple' },
            { open: '++PK8:', close: '++', className: 'gel-mqpebble-chip gel-aero-pink' },
            { open: '++W8:', close: '++', className: 'gel-mqpebble-chip gel-aero-white' },
            { open: '++FG8:', close: '++', className: 'gel-mqpebble-chip gel-aero-fog' },
            { open: '++SL8:', close: '++', className: 'gel-mqpebble-chip gel-aero-slate' },
            { open: '++BK8:', close: '++', className: 'gel-mqpebble-chip gel-aero-black' },
            { open: '++R9:', close: '++', className: 'gel-mqlaser-chip gel-aero-red' },
            { open: '++O9:', close: '++', className: 'gel-mqlaser-chip gel-aero-orange' },
            { open: '++GL9:', close: '++', className: 'gel-mqlaser-chip gel-aero-gold' },
            { open: '++Y9:', close: '++', className: 'gel-mqlaser-chip gel-aero-yellow' },
            { open: '++L9:', close: '++', className: 'gel-mqlaser-chip gel-aero-lime' },
            { open: '++G9:', close: '++', className: 'gel-mqlaser-chip gel-aero-green' },
            { open: '++TU9:', close: '++', className: 'gel-mqlaser-chip gel-aero-turquoise' },
            { open: '++T9:', close: '++', className: 'gel-mqlaser-chip gel-aero-teal' },
            { open: '++C9:', close: '++', className: 'gel-mqlaser-chip gel-aero-cyan' },
            { open: '++B9:', close: '++', className: 'gel-mqlaser-chip gel-aero-blue' },
            { open: '++PR9:', close: '++', className: 'gel-mqlaser-chip gel-aero-purple' },
            { open: '++PK9:', close: '++', className: 'gel-mqlaser-chip gel-aero-pink' },
            { open: '++W9:', close: '++', className: 'gel-mqlaser-chip gel-aero-white' },
            { open: '++FG9:', close: '++', className: 'gel-mqlaser-chip gel-aero-fog' },
            { open: '++SL9:', close: '++', className: 'gel-mqlaser-chip gel-aero-slate' },
            { open: '++BK9:', close: '++', className: 'gel-mqlaser-chip gel-aero-black' },
            { open: '++R0:', close: '++', className: 'gel-mqdusk-chip gel-aero-red' },
            { open: '++O0:', close: '++', className: 'gel-mqdusk-chip gel-aero-orange' },
            { open: '++GL0:', close: '++', className: 'gel-mqdusk-chip gel-aero-gold' },
            { open: '++Y0:', close: '++', className: 'gel-mqdusk-chip gel-aero-yellow' },
            { open: '++L0:', close: '++', className: 'gel-mqdusk-chip gel-aero-lime' },
            { open: '++G0:', close: '++', className: 'gel-mqdusk-chip gel-aero-green' },
            { open: '++TU0:', close: '++', className: 'gel-mqdusk-chip gel-aero-turquoise' },
            { open: '++T0:', close: '++', className: 'gel-mqdusk-chip gel-aero-teal' },
            { open: '++C0:', close: '++', className: 'gel-mqdusk-chip gel-aero-cyan' },
            { open: '++B0:', close: '++', className: 'gel-mqdusk-chip gel-aero-blue' },
            { open: '++PR0:', close: '++', className: 'gel-mqdusk-chip gel-aero-purple' },
            { open: '++PK0:', close: '++', className: 'gel-mqdusk-chip gel-aero-pink' },
            { open: '++W0:', close: '++', className: 'gel-mqdusk-chip gel-aero-white' },
            { open: '++FG0:', close: '++', className: 'gel-mqdusk-chip gel-aero-fog' },
            { open: '++SL0:', close: '++', className: 'gel-mqdusk-chip gel-aero-slate' },
            { open: '++BK0:', close: '++', className: 'gel-mqdusk-chip gel-aero-black' },
            { open: '++R=)', close: '++', className: 'gel-hvbar-chip gel-aero-red' },
            { open: '++O=)', close: '++', className: 'gel-hvbar-chip gel-aero-orange' },
            { open: '++GL=)', close: '++', className: 'gel-hvbar-chip gel-aero-gold' },
            { open: '++Y=)', close: '++', className: 'gel-hvbar-chip gel-aero-yellow' },
            { open: '++L=)', close: '++', className: 'gel-hvbar-chip gel-aero-lime' },
            { open: '++G=)', close: '++', className: 'gel-hvbar-chip gel-aero-green' },
            { open: '++TU=)', close: '++', className: 'gel-hvbar-chip gel-aero-turquoise' },
            { open: '++T=)', close: '++', className: 'gel-hvbar-chip gel-aero-teal' },
            { open: '++C=)', close: '++', className: 'gel-hvbar-chip gel-aero-cyan' },
            { open: '++B=)', close: '++', className: 'gel-hvbar-chip gel-aero-blue' },
            { open: '++PR=)', close: '++', className: 'gel-hvbar-chip gel-aero-purple' },
            { open: '++PK=)', close: '++', className: 'gel-hvbar-chip gel-aero-pink' },
            { open: '++W=)', close: '++', className: 'gel-hvbar-chip gel-aero-white' },
            { open: '++FG=)', close: '++', className: 'gel-hvbar-chip gel-aero-fog' },
            { open: '++SL=)', close: '++', className: 'gel-hvbar-chip gel-aero-slate' },
            { open: '++BK=)', close: '++', className: 'gel-hvbar-chip gel-aero-black' },
            { open: '++R~)', close: '++', className: 'gel-hvdome-chip gel-aero-red' },
            { open: '++O~)', close: '++', className: 'gel-hvdome-chip gel-aero-orange' },
            { open: '++GL~)', close: '++', className: 'gel-hvdome-chip gel-aero-gold' },
            { open: '++Y~)', close: '++', className: 'gel-hvdome-chip gel-aero-yellow' },
            { open: '++L~)', close: '++', className: 'gel-hvdome-chip gel-aero-lime' },
            { open: '++G~)', close: '++', className: 'gel-hvdome-chip gel-aero-green' },
            { open: '++TU~)', close: '++', className: 'gel-hvdome-chip gel-aero-turquoise' },
            { open: '++T~)', close: '++', className: 'gel-hvdome-chip gel-aero-teal' },
            { open: '++C~)', close: '++', className: 'gel-hvdome-chip gel-aero-cyan' },
            { open: '++B~)', close: '++', className: 'gel-hvdome-chip gel-aero-blue' },
            { open: '++PR~)', close: '++', className: 'gel-hvdome-chip gel-aero-purple' },
            { open: '++PK~)', close: '++', className: 'gel-hvdome-chip gel-aero-pink' },
            { open: '++W~)', close: '++', className: 'gel-hvdome-chip gel-aero-white' },
            { open: '++FG~)', close: '++', className: 'gel-hvdome-chip gel-aero-fog' },
            { open: '++SL~)', close: '++', className: 'gel-hvdome-chip gel-aero-slate' },
            { open: '++BK~)', close: '++', className: 'gel-hvdome-chip gel-aero-black' },
            { open: '++R^)', close: '++', className: 'gel-hvring-chip gel-aero-red' },
            { open: '++O^)', close: '++', className: 'gel-hvring-chip gel-aero-orange' },
            { open: '++GL^)', close: '++', className: 'gel-hvring-chip gel-aero-gold' },
            { open: '++Y^)', close: '++', className: 'gel-hvring-chip gel-aero-yellow' },
            { open: '++L^)', close: '++', className: 'gel-hvring-chip gel-aero-lime' },
            { open: '++G^)', close: '++', className: 'gel-hvring-chip gel-aero-green' },
            { open: '++TU^)', close: '++', className: 'gel-hvring-chip gel-aero-turquoise' },
            { open: '++T^)', close: '++', className: 'gel-hvring-chip gel-aero-teal' },
            { open: '++C^)', close: '++', className: 'gel-hvring-chip gel-aero-cyan' },
            { open: '++B^)', close: '++', className: 'gel-hvring-chip gel-aero-blue' },
            { open: '++PR^)', close: '++', className: 'gel-hvring-chip gel-aero-purple' },
            { open: '++PK^)', close: '++', className: 'gel-hvring-chip gel-aero-pink' },
            { open: '++W^)', close: '++', className: 'gel-hvring-chip gel-aero-white' },
            { open: '++FG^)', close: '++', className: 'gel-hvring-chip gel-aero-fog' },
            { open: '++SL^)', close: '++', className: 'gel-hvring-chip gel-aero-slate' },
            { open: '++BK^)', close: '++', className: 'gel-hvring-chip gel-aero-black' },
            { open: '++R!)', close: '++', className: 'gel-hvglint-chip gel-aero-red' },
            { open: '++O!)', close: '++', className: 'gel-hvglint-chip gel-aero-orange' },
            { open: '++GL!)', close: '++', className: 'gel-hvglint-chip gel-aero-gold' },
            { open: '++Y!)', close: '++', className: 'gel-hvglint-chip gel-aero-yellow' },
            { open: '++L!)', close: '++', className: 'gel-hvglint-chip gel-aero-lime' },
            { open: '++G!)', close: '++', className: 'gel-hvglint-chip gel-aero-green' },
            { open: '++TU!)', close: '++', className: 'gel-hvglint-chip gel-aero-turquoise' },
            { open: '++T!)', close: '++', className: 'gel-hvglint-chip gel-aero-teal' },
            { open: '++C!)', close: '++', className: 'gel-hvglint-chip gel-aero-cyan' },
            { open: '++B!)', close: '++', className: 'gel-hvglint-chip gel-aero-blue' },
            { open: '++PR!)', close: '++', className: 'gel-hvglint-chip gel-aero-purple' },
            { open: '++PK!)', close: '++', className: 'gel-hvglint-chip gel-aero-pink' },
            { open: '++W!)', close: '++', className: 'gel-hvglint-chip gel-aero-white' },
            { open: '++FG!)', close: '++', className: 'gel-hvglint-chip gel-aero-fog' },
            { open: '++SL!)', close: '++', className: 'gel-hvglint-chip gel-aero-slate' },
            { open: '++BK!)', close: '++', className: 'gel-hvglint-chip gel-aero-black' },
            { open: '++R%)', close: '++', className: 'gel-hvbevel-chip gel-aero-red' },
            { open: '++O%)', close: '++', className: 'gel-hvbevel-chip gel-aero-orange' },
            { open: '++GL%)', close: '++', className: 'gel-hvbevel-chip gel-aero-gold' },
            { open: '++Y%)', close: '++', className: 'gel-hvbevel-chip gel-aero-yellow' },
            { open: '++L%)', close: '++', className: 'gel-hvbevel-chip gel-aero-lime' },
            { open: '++G%)', close: '++', className: 'gel-hvbevel-chip gel-aero-green' },
            { open: '++TU%)', close: '++', className: 'gel-hvbevel-chip gel-aero-turquoise' },
            { open: '++T%)', close: '++', className: 'gel-hvbevel-chip gel-aero-teal' },
            { open: '++C%)', close: '++', className: 'gel-hvbevel-chip gel-aero-cyan' },
            { open: '++B%)', close: '++', className: 'gel-hvbevel-chip gel-aero-blue' },
            { open: '++PR%)', close: '++', className: 'gel-hvbevel-chip gel-aero-purple' },
            { open: '++PK%)', close: '++', className: 'gel-hvbevel-chip gel-aero-pink' },
            { open: '++W%)', close: '++', className: 'gel-hvbevel-chip gel-aero-white' },
            { open: '++FG%)', close: '++', className: 'gel-hvbevel-chip gel-aero-fog' },
            { open: '++SL%)', close: '++', className: 'gel-hvbevel-chip gel-aero-slate' },
            { open: '++BK%)', close: '++', className: 'gel-hvbevel-chip gel-aero-black' },
            { open: '++R?)', close: '++', className: 'gel-hvunder-chip gel-aero-red' },
            { open: '++O?)', close: '++', className: 'gel-hvunder-chip gel-aero-orange' },
            { open: '++GL?)', close: '++', className: 'gel-hvunder-chip gel-aero-gold' },
            { open: '++Y?)', close: '++', className: 'gel-hvunder-chip gel-aero-yellow' },
            { open: '++L?)', close: '++', className: 'gel-hvunder-chip gel-aero-lime' },
            { open: '++G?)', close: '++', className: 'gel-hvunder-chip gel-aero-green' },
            { open: '++TU?)', close: '++', className: 'gel-hvunder-chip gel-aero-turquoise' },
            { open: '++T?)', close: '++', className: 'gel-hvunder-chip gel-aero-teal' },
            { open: '++C?)', close: '++', className: 'gel-hvunder-chip gel-aero-cyan' },
            { open: '++B?)', close: '++', className: 'gel-hvunder-chip gel-aero-blue' },
            { open: '++PR?)', close: '++', className: 'gel-hvunder-chip gel-aero-purple' },
            { open: '++PK?)', close: '++', className: 'gel-hvunder-chip gel-aero-pink' },
            { open: '++W?)', close: '++', className: 'gel-hvunder-chip gel-aero-white' },
            { open: '++FG?)', close: '++', className: 'gel-hvunder-chip gel-aero-fog' },
            { open: '++SL?)', close: '++', className: 'gel-hvunder-chip gel-aero-slate' },
            { open: '++BK?)', close: '++', className: 'gel-hvunder-chip gel-aero-black' },
            { open: '++R*)', close: '++', className: 'gel-hvhalo-chip gel-aero-red' },
            { open: '++O*)', close: '++', className: 'gel-hvhalo-chip gel-aero-orange' },
            { open: '++GL*)', close: '++', className: 'gel-hvhalo-chip gel-aero-gold' },
            { open: '++Y*)', close: '++', className: 'gel-hvhalo-chip gel-aero-yellow' },
            { open: '++L*)', close: '++', className: 'gel-hvhalo-chip gel-aero-lime' },
            { open: '++G*)', close: '++', className: 'gel-hvhalo-chip gel-aero-green' },
            { open: '++TU*)', close: '++', className: 'gel-hvhalo-chip gel-aero-turquoise' },
            { open: '++T*)', close: '++', className: 'gel-hvhalo-chip gel-aero-teal' },
            { open: '++C*)', close: '++', className: 'gel-hvhalo-chip gel-aero-cyan' },
            { open: '++B*)', close: '++', className: 'gel-hvhalo-chip gel-aero-blue' },
            { open: '++PR*)', close: '++', className: 'gel-hvhalo-chip gel-aero-purple' },
            { open: '++PK*)', close: '++', className: 'gel-hvhalo-chip gel-aero-pink' },
            { open: '++W*)', close: '++', className: 'gel-hvhalo-chip gel-aero-white' },
            { open: '++FG*)', close: '++', className: 'gel-hvhalo-chip gel-aero-fog' },
            { open: '++SL*)', close: '++', className: 'gel-hvhalo-chip gel-aero-slate' },
            { open: '++BK*)', close: '++', className: 'gel-hvhalo-chip gel-aero-black' },
            { open: '++R#)', close: '++', className: 'gel-hvbubble-chip gel-aero-red' },
            { open: '++O#)', close: '++', className: 'gel-hvbubble-chip gel-aero-orange' },
            { open: '++GL#)', close: '++', className: 'gel-hvbubble-chip gel-aero-gold' },
            { open: '++Y#)', close: '++', className: 'gel-hvbubble-chip gel-aero-yellow' },
            { open: '++L#)', close: '++', className: 'gel-hvbubble-chip gel-aero-lime' },
            { open: '++G#)', close: '++', className: 'gel-hvbubble-chip gel-aero-green' },
            { open: '++TU#)', close: '++', className: 'gel-hvbubble-chip gel-aero-turquoise' },
            { open: '++T#)', close: '++', className: 'gel-hvbubble-chip gel-aero-teal' },
            { open: '++C#)', close: '++', className: 'gel-hvbubble-chip gel-aero-cyan' },
            { open: '++B#)', close: '++', className: 'gel-hvbubble-chip gel-aero-blue' },
            { open: '++PR#)', close: '++', className: 'gel-hvbubble-chip gel-aero-purple' },
            { open: '++PK#)', close: '++', className: 'gel-hvbubble-chip gel-aero-pink' },
            { open: '++W#)', close: '++', className: 'gel-hvbubble-chip gel-aero-white' },
            { open: '++FG#)', close: '++', className: 'gel-hvbubble-chip gel-aero-fog' },
            { open: '++SL#)', close: '++', className: 'gel-hvbubble-chip gel-aero-slate' },
            { open: '++BK#)', close: '++', className: 'gel-hvbubble-chip gel-aero-black' },
            { open: '++R-)', close: '++', className: 'gel-hvflag-chip gel-aero-red' },
            { open: '++O-)', close: '++', className: 'gel-hvflag-chip gel-aero-orange' },
            { open: '++GL-)', close: '++', className: 'gel-hvflag-chip gel-aero-gold' },
            { open: '++Y-)', close: '++', className: 'gel-hvflag-chip gel-aero-yellow' },
            { open: '++L-)', close: '++', className: 'gel-hvflag-chip gel-aero-lime' },
            { open: '++G-)', close: '++', className: 'gel-hvflag-chip gel-aero-green' },
            { open: '++TU-)', close: '++', className: 'gel-hvflag-chip gel-aero-turquoise' },
            { open: '++T-)', close: '++', className: 'gel-hvflag-chip gel-aero-teal' },
            { open: '++C-)', close: '++', className: 'gel-hvflag-chip gel-aero-cyan' },
            { open: '++B-)', close: '++', className: 'gel-hvflag-chip gel-aero-blue' },
            { open: '++PR-)', close: '++', className: 'gel-hvflag-chip gel-aero-purple' },
            { open: '++PK-)', close: '++', className: 'gel-hvflag-chip gel-aero-pink' },
            { open: '++W-)', close: '++', className: 'gel-hvflag-chip gel-aero-white' },
            { open: '++FG-)', close: '++', className: 'gel-hvflag-chip gel-aero-fog' },
            { open: '++SL-)', close: '++', className: 'gel-hvflag-chip gel-aero-slate' },
            { open: '++BK-)', close: '++', className: 'gel-hvflag-chip gel-aero-black' },
            { open: '++R/)', close: '++', className: 'gel-hvcard-chip gel-aero-red' },
            { open: '++O/)', close: '++', className: 'gel-hvcard-chip gel-aero-orange' },
            { open: '++GL/)', close: '++', className: 'gel-hvcard-chip gel-aero-gold' },
            { open: '++Y/)', close: '++', className: 'gel-hvcard-chip gel-aero-yellow' },
            { open: '++L/)', close: '++', className: 'gel-hvcard-chip gel-aero-lime' },
            { open: '++G/)', close: '++', className: 'gel-hvcard-chip gel-aero-green' },
            { open: '++TU/)', close: '++', className: 'gel-hvcard-chip gel-aero-turquoise' },
            { open: '++T/)', close: '++', className: 'gel-hvcard-chip gel-aero-teal' },
            { open: '++C/)', close: '++', className: 'gel-hvcard-chip gel-aero-cyan' },
            { open: '++B/)', close: '++', className: 'gel-hvcard-chip gel-aero-blue' },
            { open: '++PR/)', close: '++', className: 'gel-hvcard-chip gel-aero-purple' },
            { open: '++PK/)', close: '++', className: 'gel-hvcard-chip gel-aero-pink' },
            { open: '++W/)', close: '++', className: 'gel-hvcard-chip gel-aero-white' },
            { open: '++FG/)', close: '++', className: 'gel-hvcard-chip gel-aero-fog' },
            { open: '++SL/)', close: '++', className: 'gel-hvcard-chip gel-aero-slate' },
            { open: '++BK/)', close: '++', className: 'gel-hvcard-chip gel-aero-black' },
            { open: '++R:)', close: '++', className: 'gel-hvdots-chip gel-aero-red' },
            { open: '++O:)', close: '++', className: 'gel-hvdots-chip gel-aero-orange' },
            { open: '++GL:)', close: '++', className: 'gel-hvdots-chip gel-aero-gold' },
            { open: '++Y:)', close: '++', className: 'gel-hvdots-chip gel-aero-yellow' },
            { open: '++L:)', close: '++', className: 'gel-hvdots-chip gel-aero-lime' },
            { open: '++G:)', close: '++', className: 'gel-hvdots-chip gel-aero-green' },
            { open: '++TU:)', close: '++', className: 'gel-hvdots-chip gel-aero-turquoise' },
            { open: '++T:)', close: '++', className: 'gel-hvdots-chip gel-aero-teal' },
            { open: '++C:)', close: '++', className: 'gel-hvdots-chip gel-aero-cyan' },
            { open: '++B:)', close: '++', className: 'gel-hvdots-chip gel-aero-blue' },
            { open: '++PR:)', close: '++', className: 'gel-hvdots-chip gel-aero-purple' },
            { open: '++PK:)', close: '++', className: 'gel-hvdots-chip gel-aero-pink' },
            { open: '++W:)', close: '++', className: 'gel-hvdots-chip gel-aero-white' },
            { open: '++FG:)', close: '++', className: 'gel-hvdots-chip gel-aero-fog' },
            { open: '++SL:)', close: '++', className: 'gel-hvdots-chip gel-aero-slate' },
            { open: '++BK:)', close: '++', className: 'gel-hvdots-chip gel-aero-black' },
            { open: '++R.)', close: '++', className: 'gel-hvfade-chip gel-aero-red' },
            { open: '++O.)', close: '++', className: 'gel-hvfade-chip gel-aero-orange' },
            { open: '++GL.)', close: '++', className: 'gel-hvfade-chip gel-aero-gold' },
            { open: '++Y.)', close: '++', className: 'gel-hvfade-chip gel-aero-yellow' },
            { open: '++L.)', close: '++', className: 'gel-hvfade-chip gel-aero-lime' },
            { open: '++G.)', close: '++', className: 'gel-hvfade-chip gel-aero-green' },
            { open: '++TU.)', close: '++', className: 'gel-hvfade-chip gel-aero-turquoise' },
            { open: '++T.)', close: '++', className: 'gel-hvfade-chip gel-aero-teal' },
            { open: '++C.)', close: '++', className: 'gel-hvfade-chip gel-aero-cyan' },
            { open: '++B.)', close: '++', className: 'gel-hvfade-chip gel-aero-blue' },
            { open: '++PR.)', close: '++', className: 'gel-hvfade-chip gel-aero-purple' },
            { open: '++PK.)', close: '++', className: 'gel-hvfade-chip gel-aero-pink' },
            { open: '++W.)', close: '++', className: 'gel-hvfade-chip gel-aero-white' },
            { open: '++FG.)', close: '++', className: 'gel-hvfade-chip gel-aero-fog' },
            { open: '++SL.)', close: '++', className: 'gel-hvfade-chip gel-aero-slate' },
            { open: '++BK.)', close: '++', className: 'gel-hvfade-chip gel-aero-black' },
            { open: '++R,)', close: '++', className: 'gel-hvspark-chip gel-aero-red' },
            { open: '++O,)', close: '++', className: 'gel-hvspark-chip gel-aero-orange' },
            { open: '++GL,)', close: '++', className: 'gel-hvspark-chip gel-aero-gold' },
            { open: '++Y,)', close: '++', className: 'gel-hvspark-chip gel-aero-yellow' },
            { open: '++L,)', close: '++', className: 'gel-hvspark-chip gel-aero-lime' },
            { open: '++G,)', close: '++', className: 'gel-hvspark-chip gel-aero-green' },
            { open: '++TU,)', close: '++', className: 'gel-hvspark-chip gel-aero-turquoise' },
            { open: '++T,)', close: '++', className: 'gel-hvspark-chip gel-aero-teal' },
            { open: '++C,)', close: '++', className: 'gel-hvspark-chip gel-aero-cyan' },
            { open: '++B,)', close: '++', className: 'gel-hvspark-chip gel-aero-blue' },
            { open: '++PR,)', close: '++', className: 'gel-hvspark-chip gel-aero-purple' },
            { open: '++PK,)', close: '++', className: 'gel-hvspark-chip gel-aero-pink' },
            { open: '++W,)', close: '++', className: 'gel-hvspark-chip gel-aero-white' },
            { open: '++FG,)', close: '++', className: 'gel-hvspark-chip gel-aero-fog' },
            { open: '++SL,)', close: '++', className: 'gel-hvspark-chip gel-aero-slate' },
            { open: '++BK,)', close: '++', className: 'gel-hvspark-chip gel-aero-black' },
            { open: '++R;)', close: '++', className: 'gel-hvlens-chip gel-aero-red' },
            { open: '++O;)', close: '++', className: 'gel-hvlens-chip gel-aero-orange' },
            { open: '++GL;)', close: '++', className: 'gel-hvlens-chip gel-aero-gold' },
            { open: '++Y;)', close: '++', className: 'gel-hvlens-chip gel-aero-yellow' },
            { open: '++L;)', close: '++', className: 'gel-hvlens-chip gel-aero-lime' },
            { open: '++G;)', close: '++', className: 'gel-hvlens-chip gel-aero-green' },
            { open: '++TU;)', close: '++', className: 'gel-hvlens-chip gel-aero-turquoise' },
            { open: '++T;)', close: '++', className: 'gel-hvlens-chip gel-aero-teal' },
            { open: '++C;)', close: '++', className: 'gel-hvlens-chip gel-aero-cyan' },
            { open: '++B;)', close: '++', className: 'gel-hvlens-chip gel-aero-blue' },
            { open: '++PR;)', close: '++', className: 'gel-hvlens-chip gel-aero-purple' },
            { open: '++PK;)', close: '++', className: 'gel-hvlens-chip gel-aero-pink' },
            { open: '++W;)', close: '++', className: 'gel-hvlens-chip gel-aero-white' },
            { open: '++FG;)', close: '++', className: 'gel-hvlens-chip gel-aero-fog' },
            { open: '++SL;)', close: '++', className: 'gel-hvlens-chip gel-aero-slate' },
            { open: '++BK;)', close: '++', className: 'gel-hvlens-chip gel-aero-black' },
            { open: '++R&)', close: '++', className: 'gel-hvgem-chip gel-aero-red' },
            { open: '++O&)', close: '++', className: 'gel-hvgem-chip gel-aero-orange' },
            { open: '++GL&)', close: '++', className: 'gel-hvgem-chip gel-aero-gold' },
            { open: '++Y&)', close: '++', className: 'gel-hvgem-chip gel-aero-yellow' },
            { open: '++L&)', close: '++', className: 'gel-hvgem-chip gel-aero-lime' },
            { open: '++G&)', close: '++', className: 'gel-hvgem-chip gel-aero-green' },
            { open: '++TU&)', close: '++', className: 'gel-hvgem-chip gel-aero-turquoise' },
            { open: '++T&)', close: '++', className: 'gel-hvgem-chip gel-aero-teal' },
            { open: '++C&)', close: '++', className: 'gel-hvgem-chip gel-aero-cyan' },
            { open: '++B&)', close: '++', className: 'gel-hvgem-chip gel-aero-blue' },
            { open: '++PR&)', close: '++', className: 'gel-hvgem-chip gel-aero-purple' },
            { open: '++PK&)', close: '++', className: 'gel-hvgem-chip gel-aero-pink' },
            { open: '++W&)', close: '++', className: 'gel-hvgem-chip gel-aero-white' },
            { open: '++FG&)', close: '++', className: 'gel-hvgem-chip gel-aero-fog' },
            { open: '++SL&)', close: '++', className: 'gel-hvgem-chip gel-aero-slate' },
            { open: '++BK&)', close: '++', className: 'gel-hvgem-chip gel-aero-black' },
            { open: '++R&]', close: '++', className: 'gel-hwshine-chip gel-aero-red' },
            { open: '++O&]', close: '++', className: 'gel-hwshine-chip gel-aero-orange' },
            { open: '++GL&]', close: '++', className: 'gel-hwshine-chip gel-aero-gold' },
            { open: '++Y&]', close: '++', className: 'gel-hwshine-chip gel-aero-yellow' },
            { open: '++L&]', close: '++', className: 'gel-hwshine-chip gel-aero-lime' },
            { open: '++G&]', close: '++', className: 'gel-hwshine-chip gel-aero-green' },
            { open: '++TU&]', close: '++', className: 'gel-hwshine-chip gel-aero-turquoise' },
            { open: '++T&]', close: '++', className: 'gel-hwshine-chip gel-aero-teal' },
            { open: '++C&]', close: '++', className: 'gel-hwshine-chip gel-aero-cyan' },
            { open: '++B&]', close: '++', className: 'gel-hwshine-chip gel-aero-blue' },
            { open: '++PR&]', close: '++', className: 'gel-hwshine-chip gel-aero-purple' },
            { open: '++PK&]', close: '++', className: 'gel-hwshine-chip gel-aero-pink' },
            { open: '++W&]', close: '++', className: 'gel-hwshine-chip gel-aero-white' },
            { open: '++FG&]', close: '++', className: 'gel-hwshine-chip gel-aero-fog' },
            { open: '++SL&]', close: '++', className: 'gel-hwshine-chip gel-aero-slate' },
            { open: '++BK&]', close: '++', className: 'gel-hwshine-chip gel-aero-black' },
            { open: '++R"]', close: '++', className: 'gel-hwlow-chip gel-aero-red' },
            { open: '++O"]', close: '++', className: 'gel-hwlow-chip gel-aero-orange' },
            { open: '++GL"]', close: '++', className: 'gel-hwlow-chip gel-aero-gold' },
            { open: '++Y"]', close: '++', className: 'gel-hwlow-chip gel-aero-yellow' },
            { open: '++L"]', close: '++', className: 'gel-hwlow-chip gel-aero-lime' },
            { open: '++G"]', close: '++', className: 'gel-hwlow-chip gel-aero-green' },
            { open: '++TU"]', close: '++', className: 'gel-hwlow-chip gel-aero-turquoise' },
            { open: '++T"]', close: '++', className: 'gel-hwlow-chip gel-aero-teal' },
            { open: '++C"]', close: '++', className: 'gel-hwlow-chip gel-aero-cyan' },
            { open: '++B"]', close: '++', className: 'gel-hwlow-chip gel-aero-blue' },
            { open: '++PR"]', close: '++', className: 'gel-hwlow-chip gel-aero-purple' },
            { open: '++PK"]', close: '++', className: 'gel-hwlow-chip gel-aero-pink' },
            { open: '++W"]', close: '++', className: 'gel-hwlow-chip gel-aero-white' },
            { open: '++FG"]', close: '++', className: 'gel-hwlow-chip gel-aero-fog' },
            { open: '++SL"]', close: '++', className: 'gel-hwlow-chip gel-aero-slate' },
            { open: '++BK"]', close: '++', className: 'gel-hwlow-chip gel-aero-black' },
            { open: '++R\']', close: '++', className: 'gel-hwrim-chip gel-aero-red' },
            { open: '++O\']', close: '++', className: 'gel-hwrim-chip gel-aero-orange' },
            { open: '++GL\']', close: '++', className: 'gel-hwrim-chip gel-aero-gold' },
            { open: '++Y\']', close: '++', className: 'gel-hwrim-chip gel-aero-yellow' },
            { open: '++L\']', close: '++', className: 'gel-hwrim-chip gel-aero-lime' },
            { open: '++G\']', close: '++', className: 'gel-hwrim-chip gel-aero-green' },
            { open: '++TU\']', close: '++', className: 'gel-hwrim-chip gel-aero-turquoise' },
            { open: '++T\']', close: '++', className: 'gel-hwrim-chip gel-aero-teal' },
            { open: '++C\']', close: '++', className: 'gel-hwrim-chip gel-aero-cyan' },
            { open: '++B\']', close: '++', className: 'gel-hwrim-chip gel-aero-blue' },
            { open: '++PR\']', close: '++', className: 'gel-hwrim-chip gel-aero-purple' },
            { open: '++PK\']', close: '++', className: 'gel-hwrim-chip gel-aero-pink' },
            { open: '++W\']', close: '++', className: 'gel-hwrim-chip gel-aero-white' },
            { open: '++FG\']', close: '++', className: 'gel-hwrim-chip gel-aero-fog' },
            { open: '++SL\']', close: '++', className: 'gel-hwrim-chip gel-aero-slate' },
            { open: '++BK\']', close: '++', className: 'gel-hwrim-chip gel-aero-black' },
            { open: '++R{]', close: '++', className: 'gel-hwtab-chip gel-aero-red' },
            { open: '++O{]', close: '++', className: 'gel-hwtab-chip gel-aero-orange' },
            { open: '++GL{]', close: '++', className: 'gel-hwtab-chip gel-aero-gold' },
            { open: '++Y{]', close: '++', className: 'gel-hwtab-chip gel-aero-yellow' },
            { open: '++L{]', close: '++', className: 'gel-hwtab-chip gel-aero-lime' },
            { open: '++G{]', close: '++', className: 'gel-hwtab-chip gel-aero-green' },
            { open: '++TU{]', close: '++', className: 'gel-hwtab-chip gel-aero-turquoise' },
            { open: '++T{]', close: '++', className: 'gel-hwtab-chip gel-aero-teal' },
            { open: '++C{]', close: '++', className: 'gel-hwtab-chip gel-aero-cyan' },
            { open: '++B{]', close: '++', className: 'gel-hwtab-chip gel-aero-blue' },
            { open: '++PR{]', close: '++', className: 'gel-hwtab-chip gel-aero-purple' },
            { open: '++PK{]', close: '++', className: 'gel-hwtab-chip gel-aero-pink' },
            { open: '++W{]', close: '++', className: 'gel-hwtab-chip gel-aero-white' },
            { open: '++FG{]', close: '++', className: 'gel-hwtab-chip gel-aero-fog' },
            { open: '++SL{]', close: '++', className: 'gel-hwtab-chip gel-aero-slate' },
            { open: '++BK{]', close: '++', className: 'gel-hwtab-chip gel-aero-black' },
            { open: '++R1]', close: '++', className: 'gel-hwsplit-chip gel-aero-red' },
            { open: '++O1]', close: '++', className: 'gel-hwsplit-chip gel-aero-orange' },
            { open: '++GL1]', close: '++', className: 'gel-hwsplit-chip gel-aero-gold' },
            { open: '++Y1]', close: '++', className: 'gel-hwsplit-chip gel-aero-yellow' },
            { open: '++L1]', close: '++', className: 'gel-hwsplit-chip gel-aero-lime' },
            { open: '++G1]', close: '++', className: 'gel-hwsplit-chip gel-aero-green' },
            { open: '++TU1]', close: '++', className: 'gel-hwsplit-chip gel-aero-turquoise' },
            { open: '++T1]', close: '++', className: 'gel-hwsplit-chip gel-aero-teal' },
            { open: '++C1]', close: '++', className: 'gel-hwsplit-chip gel-aero-cyan' },
            { open: '++B1]', close: '++', className: 'gel-hwsplit-chip gel-aero-blue' },
            { open: '++PR1]', close: '++', className: 'gel-hwsplit-chip gel-aero-purple' },
            { open: '++PK1]', close: '++', className: 'gel-hwsplit-chip gel-aero-pink' },
            { open: '++W1]', close: '++', className: 'gel-hwsplit-chip gel-aero-white' },
            { open: '++FG1]', close: '++', className: 'gel-hwsplit-chip gel-aero-fog' },
            { open: '++SL1]', close: '++', className: 'gel-hwsplit-chip gel-aero-slate' },
            { open: '++BK1]', close: '++', className: 'gel-hwsplit-chip gel-aero-black' },
            { open: '++R2]', close: '++', className: 'gel-hwbead-chip gel-aero-red' },
            { open: '++O2]', close: '++', className: 'gel-hwbead-chip gel-aero-orange' },
            { open: '++GL2]', close: '++', className: 'gel-hwbead-chip gel-aero-gold' },
            { open: '++Y2]', close: '++', className: 'gel-hwbead-chip gel-aero-yellow' },
            { open: '++L2]', close: '++', className: 'gel-hwbead-chip gel-aero-lime' },
            { open: '++G2]', close: '++', className: 'gel-hwbead-chip gel-aero-green' },
            { open: '++TU2]', close: '++', className: 'gel-hwbead-chip gel-aero-turquoise' },
            { open: '++T2]', close: '++', className: 'gel-hwbead-chip gel-aero-teal' },
            { open: '++C2]', close: '++', className: 'gel-hwbead-chip gel-aero-cyan' },
            { open: '++B2]', close: '++', className: 'gel-hwbead-chip gel-aero-blue' },
            { open: '++PR2]', close: '++', className: 'gel-hwbead-chip gel-aero-purple' },
            { open: '++PK2]', close: '++', className: 'gel-hwbead-chip gel-aero-pink' },
            { open: '++W2]', close: '++', className: 'gel-hwbead-chip gel-aero-white' },
            { open: '++FG2]', close: '++', className: 'gel-hwbead-chip gel-aero-fog' },
            { open: '++SL2]', close: '++', className: 'gel-hwbead-chip gel-aero-slate' },
            { open: '++BK2]', close: '++', className: 'gel-hwbead-chip gel-aero-black' },
            { open: '++R3]', close: '++', className: 'gel-hwsweep-chip gel-aero-red' },
            { open: '++O3]', close: '++', className: 'gel-hwsweep-chip gel-aero-orange' },
            { open: '++GL3]', close: '++', className: 'gel-hwsweep-chip gel-aero-gold' },
            { open: '++Y3]', close: '++', className: 'gel-hwsweep-chip gel-aero-yellow' },
            { open: '++L3]', close: '++', className: 'gel-hwsweep-chip gel-aero-lime' },
            { open: '++G3]', close: '++', className: 'gel-hwsweep-chip gel-aero-green' },
            { open: '++TU3]', close: '++', className: 'gel-hwsweep-chip gel-aero-turquoise' },
            { open: '++T3]', close: '++', className: 'gel-hwsweep-chip gel-aero-teal' },
            { open: '++C3]', close: '++', className: 'gel-hwsweep-chip gel-aero-cyan' },
            { open: '++B3]', close: '++', className: 'gel-hwsweep-chip gel-aero-blue' },
            { open: '++PR3]', close: '++', className: 'gel-hwsweep-chip gel-aero-purple' },
            { open: '++PK3]', close: '++', className: 'gel-hwsweep-chip gel-aero-pink' },
            { open: '++W3]', close: '++', className: 'gel-hwsweep-chip gel-aero-white' },
            { open: '++FG3]', close: '++', className: 'gel-hwsweep-chip gel-aero-fog' },
            { open: '++SL3]', close: '++', className: 'gel-hwsweep-chip gel-aero-slate' },
            { open: '++BK3]', close: '++', className: 'gel-hwsweep-chip gel-aero-black' },
            { open: '++R4]', close: '++', className: 'gel-hwmirror-chip gel-aero-red' },
            { open: '++O4]', close: '++', className: 'gel-hwmirror-chip gel-aero-orange' },
            { open: '++GL4]', close: '++', className: 'gel-hwmirror-chip gel-aero-gold' },
            { open: '++Y4]', close: '++', className: 'gel-hwmirror-chip gel-aero-yellow' },
            { open: '++L4]', close: '++', className: 'gel-hwmirror-chip gel-aero-lime' },
            { open: '++G4]', close: '++', className: 'gel-hwmirror-chip gel-aero-green' },
            { open: '++TU4]', close: '++', className: 'gel-hwmirror-chip gel-aero-turquoise' },
            { open: '++T4]', close: '++', className: 'gel-hwmirror-chip gel-aero-teal' },
            { open: '++C4]', close: '++', className: 'gel-hwmirror-chip gel-aero-cyan' },
            { open: '++B4]', close: '++', className: 'gel-hwmirror-chip gel-aero-blue' },
            { open: '++PR4]', close: '++', className: 'gel-hwmirror-chip gel-aero-purple' },
            { open: '++PK4]', close: '++', className: 'gel-hwmirror-chip gel-aero-pink' },
            { open: '++W4]', close: '++', className: 'gel-hwmirror-chip gel-aero-white' },
            { open: '++FG4]', close: '++', className: 'gel-hwmirror-chip gel-aero-fog' },
            { open: '++SL4]', close: '++', className: 'gel-hwmirror-chip gel-aero-slate' },
            { open: '++BK4]', close: '++', className: 'gel-hwmirror-chip gel-aero-black' },
            { open: '++R5]', close: '++', className: 'gel-hwpearl-chip gel-aero-red' },
            { open: '++O5]', close: '++', className: 'gel-hwpearl-chip gel-aero-orange' },
            { open: '++GL5]', close: '++', className: 'gel-hwpearl-chip gel-aero-gold' },
            { open: '++Y5]', close: '++', className: 'gel-hwpearl-chip gel-aero-yellow' },
            { open: '++L5]', close: '++', className: 'gel-hwpearl-chip gel-aero-lime' },
            { open: '++G5]', close: '++', className: 'gel-hwpearl-chip gel-aero-green' },
            { open: '++TU5]', close: '++', className: 'gel-hwpearl-chip gel-aero-turquoise' },
            { open: '++T5]', close: '++', className: 'gel-hwpearl-chip gel-aero-teal' },
            { open: '++C5]', close: '++', className: 'gel-hwpearl-chip gel-aero-cyan' },
            { open: '++B5]', close: '++', className: 'gel-hwpearl-chip gel-aero-blue' },
            { open: '++PR5]', close: '++', className: 'gel-hwpearl-chip gel-aero-purple' },
            { open: '++PK5]', close: '++', className: 'gel-hwpearl-chip gel-aero-pink' },
            { open: '++W5]', close: '++', className: 'gel-hwpearl-chip gel-aero-white' },
            { open: '++FG5]', close: '++', className: 'gel-hwpearl-chip gel-aero-fog' },
            { open: '++SL5]', close: '++', className: 'gel-hwpearl-chip gel-aero-slate' },
            { open: '++BK5]', close: '++', className: 'gel-hwpearl-chip gel-aero-black' },
            { open: '++R6]', close: '++', className: 'gel-hwpin-chip gel-aero-red' },
            { open: '++O6]', close: '++', className: 'gel-hwpin-chip gel-aero-orange' },
            { open: '++GL6]', close: '++', className: 'gel-hwpin-chip gel-aero-gold' },
            { open: '++Y6]', close: '++', className: 'gel-hwpin-chip gel-aero-yellow' },
            { open: '++L6]', close: '++', className: 'gel-hwpin-chip gel-aero-lime' },
            { open: '++G6]', close: '++', className: 'gel-hwpin-chip gel-aero-green' },
            { open: '++TU6]', close: '++', className: 'gel-hwpin-chip gel-aero-turquoise' },
            { open: '++T6]', close: '++', className: 'gel-hwpin-chip gel-aero-teal' },
            { open: '++C6]', close: '++', className: 'gel-hwpin-chip gel-aero-cyan' },
            { open: '++B6]', close: '++', className: 'gel-hwpin-chip gel-aero-blue' },
            { open: '++PR6]', close: '++', className: 'gel-hwpin-chip gel-aero-purple' },
            { open: '++PK6]', close: '++', className: 'gel-hwpin-chip gel-aero-pink' },
            { open: '++W6]', close: '++', className: 'gel-hwpin-chip gel-aero-white' },
            { open: '++FG6]', close: '++', className: 'gel-hwpin-chip gel-aero-fog' },
            { open: '++SL6]', close: '++', className: 'gel-hwpin-chip gel-aero-slate' },
            { open: '++BK6]', close: '++', className: 'gel-hwpin-chip gel-aero-black' },
            { open: '++R7]', close: '++', className: 'gel-hwcap-chip gel-aero-red' },
            { open: '++O7]', close: '++', className: 'gel-hwcap-chip gel-aero-orange' },
            { open: '++GL7]', close: '++', className: 'gel-hwcap-chip gel-aero-gold' },
            { open: '++Y7]', close: '++', className: 'gel-hwcap-chip gel-aero-yellow' },
            { open: '++L7]', close: '++', className: 'gel-hwcap-chip gel-aero-lime' },
            { open: '++G7]', close: '++', className: 'gel-hwcap-chip gel-aero-green' },
            { open: '++TU7]', close: '++', className: 'gel-hwcap-chip gel-aero-turquoise' },
            { open: '++T7]', close: '++', className: 'gel-hwcap-chip gel-aero-teal' },
            { open: '++C7]', close: '++', className: 'gel-hwcap-chip gel-aero-cyan' },
            { open: '++B7]', close: '++', className: 'gel-hwcap-chip gel-aero-blue' },
            { open: '++PR7]', close: '++', className: 'gel-hwcap-chip gel-aero-purple' },
            { open: '++PK7]', close: '++', className: 'gel-hwcap-chip gel-aero-pink' },
            { open: '++W7]', close: '++', className: 'gel-hwcap-chip gel-aero-white' },
            { open: '++FG7]', close: '++', className: 'gel-hwcap-chip gel-aero-fog' },
            { open: '++SL7]', close: '++', className: 'gel-hwcap-chip gel-aero-slate' },
            { open: '++BK7]', close: '++', className: 'gel-hwcap-chip gel-aero-black' },
            { open: '++R8]', close: '++', className: 'gel-hwtide-chip gel-aero-red' },
            { open: '++O8]', close: '++', className: 'gel-hwtide-chip gel-aero-orange' },
            { open: '++GL8]', close: '++', className: 'gel-hwtide-chip gel-aero-gold' },
            { open: '++Y8]', close: '++', className: 'gel-hwtide-chip gel-aero-yellow' },
            { open: '++L8]', close: '++', className: 'gel-hwtide-chip gel-aero-lime' },
            { open: '++G8]', close: '++', className: 'gel-hwtide-chip gel-aero-green' },
            { open: '++TU8]', close: '++', className: 'gel-hwtide-chip gel-aero-turquoise' },
            { open: '++T8]', close: '++', className: 'gel-hwtide-chip gel-aero-teal' },
            { open: '++C8]', close: '++', className: 'gel-hwtide-chip gel-aero-cyan' },
            { open: '++B8]', close: '++', className: 'gel-hwtide-chip gel-aero-blue' },
            { open: '++PR8]', close: '++', className: 'gel-hwtide-chip gel-aero-purple' },
            { open: '++PK8]', close: '++', className: 'gel-hwtide-chip gel-aero-pink' },
            { open: '++W8]', close: '++', className: 'gel-hwtide-chip gel-aero-white' },
            { open: '++FG8]', close: '++', className: 'gel-hwtide-chip gel-aero-fog' },
            { open: '++SL8]', close: '++', className: 'gel-hwtide-chip gel-aero-slate' },
            { open: '++BK8]', close: '++', className: 'gel-hwtide-chip gel-aero-black' },
            { open: '++R9]', close: '++', className: 'gel-hwfrost-chip gel-aero-red' },
            { open: '++O9]', close: '++', className: 'gel-hwfrost-chip gel-aero-orange' },
            { open: '++GL9]', close: '++', className: 'gel-hwfrost-chip gel-aero-gold' },
            { open: '++Y9]', close: '++', className: 'gel-hwfrost-chip gel-aero-yellow' },
            { open: '++L9]', close: '++', className: 'gel-hwfrost-chip gel-aero-lime' },
            { open: '++G9]', close: '++', className: 'gel-hwfrost-chip gel-aero-green' },
            { open: '++TU9]', close: '++', className: 'gel-hwfrost-chip gel-aero-turquoise' },
            { open: '++T9]', close: '++', className: 'gel-hwfrost-chip gel-aero-teal' },
            { open: '++C9]', close: '++', className: 'gel-hwfrost-chip gel-aero-cyan' },
            { open: '++B9]', close: '++', className: 'gel-hwfrost-chip gel-aero-blue' },
            { open: '++PR9]', close: '++', className: 'gel-hwfrost-chip gel-aero-purple' },
            { open: '++PK9]', close: '++', className: 'gel-hwfrost-chip gel-aero-pink' },
            { open: '++W9]', close: '++', className: 'gel-hwfrost-chip gel-aero-white' },
            { open: '++FG9]', close: '++', className: 'gel-hwfrost-chip gel-aero-fog' },
            { open: '++SL9]', close: '++', className: 'gel-hwfrost-chip gel-aero-slate' },
            { open: '++BK9]', close: '++', className: 'gel-hwfrost-chip gel-aero-black' },
            { open: '++R0]', close: '++', className: 'gel-hwspot-chip gel-aero-red' },
            { open: '++O0]', close: '++', className: 'gel-hwspot-chip gel-aero-orange' },
            { open: '++GL0]', close: '++', className: 'gel-hwspot-chip gel-aero-gold' },
            { open: '++Y0]', close: '++', className: 'gel-hwspot-chip gel-aero-yellow' },
            { open: '++L0]', close: '++', className: 'gel-hwspot-chip gel-aero-lime' },
            { open: '++G0]', close: '++', className: 'gel-hwspot-chip gel-aero-green' },
            { open: '++TU0]', close: '++', className: 'gel-hwspot-chip gel-aero-turquoise' },
            { open: '++T0]', close: '++', className: 'gel-hwspot-chip gel-aero-teal' },
            { open: '++C0]', close: '++', className: 'gel-hwspot-chip gel-aero-cyan' },
            { open: '++B0]', close: '++', className: 'gel-hwspot-chip gel-aero-blue' },
            { open: '++PR0]', close: '++', className: 'gel-hwspot-chip gel-aero-purple' },
            { open: '++PK0]', close: '++', className: 'gel-hwspot-chip gel-aero-pink' },
            { open: '++W0]', close: '++', className: 'gel-hwspot-chip gel-aero-white' },
            { open: '++FG0]', close: '++', className: 'gel-hwspot-chip gel-aero-fog' },
            { open: '++SL0]', close: '++', className: 'gel-hwspot-chip gel-aero-slate' },
            { open: '++BK0]', close: '++', className: 'gel-hwspot-chip gel-aero-black' },
            { open: '++R[]', close: '++', className: 'gel-hwrib-chip gel-aero-red' },
            { open: '++O[]', close: '++', className: 'gel-hwrib-chip gel-aero-orange' },
            { open: '++GL[]', close: '++', className: 'gel-hwrib-chip gel-aero-gold' },
            { open: '++Y[]', close: '++', className: 'gel-hwrib-chip gel-aero-yellow' },
            { open: '++L[]', close: '++', className: 'gel-hwrib-chip gel-aero-lime' },
            { open: '++G[]', close: '++', className: 'gel-hwrib-chip gel-aero-green' },
            { open: '++TU[]', close: '++', className: 'gel-hwrib-chip gel-aero-turquoise' },
            { open: '++T[]', close: '++', className: 'gel-hwrib-chip gel-aero-teal' },
            { open: '++C[]', close: '++', className: 'gel-hwrib-chip gel-aero-cyan' },
            { open: '++B[]', close: '++', className: 'gel-hwrib-chip gel-aero-blue' },
            { open: '++PR[]', close: '++', className: 'gel-hwrib-chip gel-aero-purple' },
            { open: '++PK[]', close: '++', className: 'gel-hwrib-chip gel-aero-pink' },
            { open: '++W[]', close: '++', className: 'gel-hwrib-chip gel-aero-white' },
            { open: '++FG[]', close: '++', className: 'gel-hwrib-chip gel-aero-fog' },
            { open: '++SL[]', close: '++', className: 'gel-hwrib-chip gel-aero-slate' },
            { open: '++BK[]', close: '++', className: 'gel-hwrib-chip gel-aero-black' },
            { open: '++R<]', close: '++', className: 'gel-hzbub-chip gel-aero-red' },
            { open: '++O<]', close: '++', className: 'gel-hzbub-chip gel-aero-orange' },
            { open: '++GL<]', close: '++', className: 'gel-hzbub-chip gel-aero-gold' },
            { open: '++Y<]', close: '++', className: 'gel-hzbub-chip gel-aero-yellow' },
            { open: '++L<]', close: '++', className: 'gel-hzbub-chip gel-aero-lime' },
            { open: '++G<]', close: '++', className: 'gel-hzbub-chip gel-aero-green' },
            { open: '++TU<]', close: '++', className: 'gel-hzbub-chip gel-aero-turquoise' },
            { open: '++T<]', close: '++', className: 'gel-hzbub-chip gel-aero-teal' },
            { open: '++C<]', close: '++', className: 'gel-hzbub-chip gel-aero-cyan' },
            { open: '++B<]', close: '++', className: 'gel-hzbub-chip gel-aero-blue' },
            { open: '++PR<]', close: '++', className: 'gel-hzbub-chip gel-aero-purple' },
            { open: '++PK<]', close: '++', className: 'gel-hzbub-chip gel-aero-pink' },
            { open: '++W<]', close: '++', className: 'gel-hzbub-chip gel-aero-white' },
            { open: '++FG<]', close: '++', className: 'gel-hzbub-chip gel-aero-fog' },
            { open: '++SL<]', close: '++', className: 'gel-hzbub-chip gel-aero-slate' },
            { open: '++BK<]', close: '++', className: 'gel-hzbub-chip gel-aero-black' },
            { open: '++R>]', close: '++', className: 'gel-hzsplit-chip gel-aero-red' },
            { open: '++O>]', close: '++', className: 'gel-hzsplit-chip gel-aero-orange' },
            { open: '++GL>]', close: '++', className: 'gel-hzsplit-chip gel-aero-gold' },
            { open: '++Y>]', close: '++', className: 'gel-hzsplit-chip gel-aero-yellow' },
            { open: '++L>]', close: '++', className: 'gel-hzsplit-chip gel-aero-lime' },
            { open: '++G>]', close: '++', className: 'gel-hzsplit-chip gel-aero-green' },
            { open: '++TU>]', close: '++', className: 'gel-hzsplit-chip gel-aero-turquoise' },
            { open: '++T>]', close: '++', className: 'gel-hzsplit-chip gel-aero-teal' },
            { open: '++C>]', close: '++', className: 'gel-hzsplit-chip gel-aero-cyan' },
            { open: '++B>]', close: '++', className: 'gel-hzsplit-chip gel-aero-blue' },
            { open: '++PR>]', close: '++', className: 'gel-hzsplit-chip gel-aero-purple' },
            { open: '++PK>]', close: '++', className: 'gel-hzsplit-chip gel-aero-pink' },
            { open: '++W>]', close: '++', className: 'gel-hzsplit-chip gel-aero-white' },
            { open: '++FG>]', close: '++', className: 'gel-hzsplit-chip gel-aero-fog' },
            { open: '++SL>]', close: '++', className: 'gel-hzsplit-chip gel-aero-slate' },
            { open: '++BK>]', close: '++', className: 'gel-hzsplit-chip gel-aero-black' },
            { open: '++R|]', close: '++', className: 'gel-hzarrow-chip gel-aero-red' },
            { open: '++O|]', close: '++', className: 'gel-hzarrow-chip gel-aero-orange' },
            { open: '++GL|]', close: '++', className: 'gel-hzarrow-chip gel-aero-gold' },
            { open: '++Y|]', close: '++', className: 'gel-hzarrow-chip gel-aero-yellow' },
            { open: '++L|]', close: '++', className: 'gel-hzarrow-chip gel-aero-lime' },
            { open: '++G|]', close: '++', className: 'gel-hzarrow-chip gel-aero-green' },
            { open: '++TU|]', close: '++', className: 'gel-hzarrow-chip gel-aero-turquoise' },
            { open: '++T|]', close: '++', className: 'gel-hzarrow-chip gel-aero-teal' },
            { open: '++C|]', close: '++', className: 'gel-hzarrow-chip gel-aero-cyan' },
            { open: '++B|]', close: '++', className: 'gel-hzarrow-chip gel-aero-blue' },
            { open: '++PR|]', close: '++', className: 'gel-hzarrow-chip gel-aero-purple' },
            { open: '++PK|]', close: '++', className: 'gel-hzarrow-chip gel-aero-pink' },
            { open: '++W|]', close: '++', className: 'gel-hzarrow-chip gel-aero-white' },
            { open: '++FG|]', close: '++', className: 'gel-hzarrow-chip gel-aero-fog' },
            { open: '++SL|]', close: '++', className: 'gel-hzarrow-chip gel-aero-slate' },
            { open: '++BK|]', close: '++', className: 'gel-hzarrow-chip gel-aero-black' },
            { open: '++R_]', close: '++', className: 'gel-hzcloud-chip gel-aero-red' },
            { open: '++O_]', close: '++', className: 'gel-hzcloud-chip gel-aero-orange' },
            { open: '++GL_]', close: '++', className: 'gel-hzcloud-chip gel-aero-gold' },
            { open: '++Y_]', close: '++', className: 'gel-hzcloud-chip gel-aero-yellow' },
            { open: '++L_]', close: '++', className: 'gel-hzcloud-chip gel-aero-lime' },
            { open: '++G_]', close: '++', className: 'gel-hzcloud-chip gel-aero-green' },
            { open: '++TU_]', close: '++', className: 'gel-hzcloud-chip gel-aero-turquoise' },
            { open: '++T_]', close: '++', className: 'gel-hzcloud-chip gel-aero-teal' },
            { open: '++C_]', close: '++', className: 'gel-hzcloud-chip gel-aero-cyan' },
            { open: '++B_]', close: '++', className: 'gel-hzcloud-chip gel-aero-blue' },
            { open: '++PR_]', close: '++', className: 'gel-hzcloud-chip gel-aero-purple' },
            { open: '++PK_]', close: '++', className: 'gel-hzcloud-chip gel-aero-pink' },
            { open: '++W_]', close: '++', className: 'gel-hzcloud-chip gel-aero-white' },
            { open: '++FG_]', close: '++', className: 'gel-hzcloud-chip gel-aero-fog' },
            { open: '++SL_]', close: '++', className: 'gel-hzcloud-chip gel-aero-slate' },
            { open: '++BK_]', close: '++', className: 'gel-hzcloud-chip gel-aero-black' },
            { open: '++R+]', close: '++', className: 'gel-hzzebra-chip gel-aero-red' },
            { open: '++O+]', close: '++', className: 'gel-hzzebra-chip gel-aero-orange' },
            { open: '++GL+]', close: '++', className: 'gel-hzzebra-chip gel-aero-gold' },
            { open: '++Y+]', close: '++', className: 'gel-hzzebra-chip gel-aero-yellow' },
            { open: '++L+]', close: '++', className: 'gel-hzzebra-chip gel-aero-lime' },
            { open: '++G+]', close: '++', className: 'gel-hzzebra-chip gel-aero-green' },
            { open: '++TU+]', close: '++', className: 'gel-hzzebra-chip gel-aero-turquoise' },
            { open: '++T+]', close: '++', className: 'gel-hzzebra-chip gel-aero-teal' },
            { open: '++C+]', close: '++', className: 'gel-hzzebra-chip gel-aero-cyan' },
            { open: '++B+]', close: '++', className: 'gel-hzzebra-chip gel-aero-blue' },
            { open: '++PR+]', close: '++', className: 'gel-hzzebra-chip gel-aero-purple' },
            { open: '++PK+]', close: '++', className: 'gel-hzzebra-chip gel-aero-pink' },
            { open: '++W+]', close: '++', className: 'gel-hzzebra-chip gel-aero-white' },
            { open: '++FG+]', close: '++', className: 'gel-hzzebra-chip gel-aero-fog' },
            { open: '++SL+]', close: '++', className: 'gel-hzzebra-chip gel-aero-slate' },
            { open: '++BK+]', close: '++', className: 'gel-hzzebra-chip gel-aero-black' },
            { open: '++R$]', close: '++', className: 'gel-hzdrops-chip gel-aero-red' },
            { open: '++O$]', close: '++', className: 'gel-hzdrops-chip gel-aero-orange' },
            { open: '++GL$]', close: '++', className: 'gel-hzdrops-chip gel-aero-gold' },
            { open: '++Y$]', close: '++', className: 'gel-hzdrops-chip gel-aero-yellow' },
            { open: '++L$]', close: '++', className: 'gel-hzdrops-chip gel-aero-lime' },
            { open: '++G$]', close: '++', className: 'gel-hzdrops-chip gel-aero-green' },
            { open: '++TU$]', close: '++', className: 'gel-hzdrops-chip gel-aero-turquoise' },
            { open: '++T$]', close: '++', className: 'gel-hzdrops-chip gel-aero-teal' },
            { open: '++C$]', close: '++', className: 'gel-hzdrops-chip gel-aero-cyan' },
            { open: '++B$]', close: '++', className: 'gel-hzdrops-chip gel-aero-blue' },
            { open: '++PR$]', close: '++', className: 'gel-hzdrops-chip gel-aero-purple' },
            { open: '++PK$]', close: '++', className: 'gel-hzdrops-chip gel-aero-pink' },
            { open: '++W$]', close: '++', className: 'gel-hzdrops-chip gel-aero-white' },
            { open: '++FG$]', close: '++', className: 'gel-hzdrops-chip gel-aero-fog' },
            { open: '++SL$]', close: '++', className: 'gel-hzdrops-chip gel-aero-slate' },
            { open: '++BK$]', close: '++', className: 'gel-hzdrops-chip gel-aero-black' },
            { open: '++R)]', close: '++', className: 'gel-hzoffset-chip gel-aero-red' },
            { open: '++O)]', close: '++', className: 'gel-hzoffset-chip gel-aero-orange' },
            { open: '++GL)]', close: '++', className: 'gel-hzoffset-chip gel-aero-gold' },
            { open: '++Y)]', close: '++', className: 'gel-hzoffset-chip gel-aero-yellow' },
            { open: '++L)]', close: '++', className: 'gel-hzoffset-chip gel-aero-lime' },
            { open: '++G)]', close: '++', className: 'gel-hzoffset-chip gel-aero-green' },
            { open: '++TU)]', close: '++', className: 'gel-hzoffset-chip gel-aero-turquoise' },
            { open: '++T)]', close: '++', className: 'gel-hzoffset-chip gel-aero-teal' },
            { open: '++C)]', close: '++', className: 'gel-hzoffset-chip gel-aero-cyan' },
            { open: '++B)]', close: '++', className: 'gel-hzoffset-chip gel-aero-blue' },
            { open: '++PR)]', close: '++', className: 'gel-hzoffset-chip gel-aero-purple' },
            { open: '++PK)]', close: '++', className: 'gel-hzoffset-chip gel-aero-pink' },
            { open: '++W)]', close: '++', className: 'gel-hzoffset-chip gel-aero-white' },
            { open: '++FG)]', close: '++', className: 'gel-hzoffset-chip gel-aero-fog' },
            { open: '++SL)]', close: '++', className: 'gel-hzoffset-chip gel-aero-slate' },
            { open: '++BK)]', close: '++', className: 'gel-hzoffset-chip gel-aero-black' },
            { open: '++R}]', close: '++', className: 'gel-hzchev-chip gel-aero-red' },
            { open: '++O}]', close: '++', className: 'gel-hzchev-chip gel-aero-orange' },
            { open: '++GL}]', close: '++', className: 'gel-hzchev-chip gel-aero-gold' },
            { open: '++Y}]', close: '++', className: 'gel-hzchev-chip gel-aero-yellow' },
            { open: '++L}]', close: '++', className: 'gel-hzchev-chip gel-aero-lime' },
            { open: '++G}]', close: '++', className: 'gel-hzchev-chip gel-aero-green' },
            { open: '++TU}]', close: '++', className: 'gel-hzchev-chip gel-aero-turquoise' },
            { open: '++T}]', close: '++', className: 'gel-hzchev-chip gel-aero-teal' },
            { open: '++C}]', close: '++', className: 'gel-hzchev-chip gel-aero-cyan' },
            { open: '++B}]', close: '++', className: 'gel-hzchev-chip gel-aero-blue' },
            { open: '++PR}]', close: '++', className: 'gel-hzchev-chip gel-aero-purple' },
            { open: '++PK}]', close: '++', className: 'gel-hzchev-chip gel-aero-pink' },
            { open: '++W}]', close: '++', className: 'gel-hzchev-chip gel-aero-white' },
            { open: '++FG}]', close: '++', className: 'gel-hzchev-chip gel-aero-fog' },
            { open: '++SL}]', close: '++', className: 'gel-hzchev-chip gel-aero-slate' },
            { open: '++BK}]', close: '++', className: 'gel-hzchev-chip gel-aero-black' },
            { open: '++R@]', close: '++', className: 'gel-hzpatch-chip gel-aero-red' },
            { open: '++O@]', close: '++', className: 'gel-hzpatch-chip gel-aero-orange' },
            { open: '++GL@]', close: '++', className: 'gel-hzpatch-chip gel-aero-gold' },
            { open: '++Y@]', close: '++', className: 'gel-hzpatch-chip gel-aero-yellow' },
            { open: '++L@]', close: '++', className: 'gel-hzpatch-chip gel-aero-lime' },
            { open: '++G@]', close: '++', className: 'gel-hzpatch-chip gel-aero-green' },
            { open: '++TU@]', close: '++', className: 'gel-hzpatch-chip gel-aero-turquoise' },
            { open: '++T@]', close: '++', className: 'gel-hzpatch-chip gel-aero-teal' },
            { open: '++C@]', close: '++', className: 'gel-hzpatch-chip gel-aero-cyan' },
            { open: '++B@]', close: '++', className: 'gel-hzpatch-chip gel-aero-blue' },
            { open: '++PR@]', close: '++', className: 'gel-hzpatch-chip gel-aero-purple' },
            { open: '++PK@]', close: '++', className: 'gel-hzpatch-chip gel-aero-pink' },
            { open: '++W@]', close: '++', className: 'gel-hzpatch-chip gel-aero-white' },
            { open: '++FG@]', close: '++', className: 'gel-hzpatch-chip gel-aero-fog' },
            { open: '++SL@]', close: '++', className: 'gel-hzpatch-chip gel-aero-slate' },
            { open: '++BK@]', close: '++', className: 'gel-hzpatch-chip gel-aero-black' },
            { open: '++R(]', close: '++', className: 'gel-hzmesh-chip gel-aero-red' },
            { open: '++O(]', close: '++', className: 'gel-hzmesh-chip gel-aero-orange' },
            { open: '++GL(]', close: '++', className: 'gel-hzmesh-chip gel-aero-gold' },
            { open: '++Y(]', close: '++', className: 'gel-hzmesh-chip gel-aero-yellow' },
            { open: '++L(]', close: '++', className: 'gel-hzmesh-chip gel-aero-lime' },
            { open: '++G(]', close: '++', className: 'gel-hzmesh-chip gel-aero-green' },
            { open: '++TU(]', close: '++', className: 'gel-hzmesh-chip gel-aero-turquoise' },
            { open: '++T(]', close: '++', className: 'gel-hzmesh-chip gel-aero-teal' },
            { open: '++C(]', close: '++', className: 'gel-hzmesh-chip gel-aero-cyan' },
            { open: '++B(]', close: '++', className: 'gel-hzmesh-chip gel-aero-blue' },
            { open: '++PR(]', close: '++', className: 'gel-hzmesh-chip gel-aero-purple' },
            { open: '++PK(]', close: '++', className: 'gel-hzmesh-chip gel-aero-pink' },
            { open: '++W(]', close: '++', className: 'gel-hzmesh-chip gel-aero-white' },
            { open: '++FG(]', close: '++', className: 'gel-hzmesh-chip gel-aero-fog' },
            { open: '++SL(]', close: '++', className: 'gel-hzmesh-chip gel-aero-slate' },
            { open: '++BK(]', close: '++', className: 'gel-hzmesh-chip gel-aero-black' },
            { open: '++R@@', close: '++', className: 'gel-hyneon-chip gel-aero-red' },
            { open: '++O@@', close: '++', className: 'gel-hyneon-chip gel-aero-orange' },
            { open: '++GL@@', close: '++', className: 'gel-hyneon-chip gel-aero-gold' },
            { open: '++Y@@', close: '++', className: 'gel-hyneon-chip gel-aero-yellow' },
            { open: '++L@@', close: '++', className: 'gel-hyneon-chip gel-aero-lime' },
            { open: '++G@@', close: '++', className: 'gel-hyneon-chip gel-aero-green' },
            { open: '++TU@@', close: '++', className: 'gel-hyneon-chip gel-aero-turquoise' },
            { open: '++T@@', close: '++', className: 'gel-hyneon-chip gel-aero-teal' },
            { open: '++C@@', close: '++', className: 'gel-hyneon-chip gel-aero-cyan' },
            { open: '++B@@', close: '++', className: 'gel-hyneon-chip gel-aero-blue' },
            { open: '++PR@@', close: '++', className: 'gel-hyneon-chip gel-aero-purple' },
            { open: '++PK@@', close: '++', className: 'gel-hyneon-chip gel-aero-pink' },
            { open: '++W@@', close: '++', className: 'gel-hyneon-chip gel-aero-white' },
            { open: '++FG@@', close: '++', className: 'gel-hyneon-chip gel-aero-fog' },
            { open: '++SL@@', close: '++', className: 'gel-hyneon-chip gel-aero-slate' },
            { open: '++BK@@', close: '++', className: 'gel-hyneon-chip gel-aero-black' },
            { open: '++R=]', close: '++', className: 'gel-hycolor-chip gel-aero-red' },
            { open: '++O=]', close: '++', className: 'gel-hycolor-chip gel-aero-orange' },
            { open: '++GL=]', close: '++', className: 'gel-hycolor-chip gel-aero-gold' },
            { open: '++Y=]', close: '++', className: 'gel-hycolor-chip gel-aero-yellow' },
            { open: '++L=]', close: '++', className: 'gel-hycolor-chip gel-aero-lime' },
            { open: '++G=]', close: '++', className: 'gel-hycolor-chip gel-aero-green' },
            { open: '++TU=]', close: '++', className: 'gel-hycolor-chip gel-aero-turquoise' },
            { open: '++T=]', close: '++', className: 'gel-hycolor-chip gel-aero-teal' },
            { open: '++C=]', close: '++', className: 'gel-hycolor-chip gel-aero-cyan' },
            { open: '++B=]', close: '++', className: 'gel-hycolor-chip gel-aero-blue' },
            { open: '++PR=]', close: '++', className: 'gel-hycolor-chip gel-aero-purple' },
            { open: '++PK=]', close: '++', className: 'gel-hycolor-chip gel-aero-pink' },
            { open: '++W=]', close: '++', className: 'gel-hycolor-chip gel-aero-white' },
            { open: '++FG=]', close: '++', className: 'gel-hycolor-chip gel-aero-fog' },
            { open: '++SL=]', close: '++', className: 'gel-hycolor-chip gel-aero-slate' },
            { open: '++BK=]', close: '++', className: 'gel-hycolor-chip gel-aero-black' },
            { open: '++R~]', close: '++', className: 'gel-hyarrow-chip gel-aero-red' },
            { open: '++O~]', close: '++', className: 'gel-hyarrow-chip gel-aero-orange' },
            { open: '++GL~]', close: '++', className: 'gel-hyarrow-chip gel-aero-gold' },
            { open: '++Y~]', close: '++', className: 'gel-hyarrow-chip gel-aero-yellow' },
            { open: '++L~]', close: '++', className: 'gel-hyarrow-chip gel-aero-lime' },
            { open: '++G~]', close: '++', className: 'gel-hyarrow-chip gel-aero-green' },
            { open: '++TU~]', close: '++', className: 'gel-hyarrow-chip gel-aero-turquoise' },
            { open: '++T~]', close: '++', className: 'gel-hyarrow-chip gel-aero-teal' },
            { open: '++C~]', close: '++', className: 'gel-hyarrow-chip gel-aero-cyan' },
            { open: '++B~]', close: '++', className: 'gel-hyarrow-chip gel-aero-blue' },
            { open: '++PR~]', close: '++', className: 'gel-hyarrow-chip gel-aero-purple' },
            { open: '++PK~]', close: '++', className: 'gel-hyarrow-chip gel-aero-pink' },
            { open: '++W~]', close: '++', className: 'gel-hyarrow-chip gel-aero-white' },
            { open: '++FG~]', close: '++', className: 'gel-hyarrow-chip gel-aero-fog' },
            { open: '++SL~]', close: '++', className: 'gel-hyarrow-chip gel-aero-slate' },
            { open: '++BK~]', close: '++', className: 'gel-hyarrow-chip gel-aero-black' },
            { open: '++R^]', close: '++', className: 'gel-hytape-chip gel-aero-red' },
            { open: '++O^]', close: '++', className: 'gel-hytape-chip gel-aero-orange' },
            { open: '++GL^]', close: '++', className: 'gel-hytape-chip gel-aero-gold' },
            { open: '++Y^]', close: '++', className: 'gel-hytape-chip gel-aero-yellow' },
            { open: '++L^]', close: '++', className: 'gel-hytape-chip gel-aero-lime' },
            { open: '++G^]', close: '++', className: 'gel-hytape-chip gel-aero-green' },
            { open: '++TU^]', close: '++', className: 'gel-hytape-chip gel-aero-turquoise' },
            { open: '++T^]', close: '++', className: 'gel-hytape-chip gel-aero-teal' },
            { open: '++C^]', close: '++', className: 'gel-hytape-chip gel-aero-cyan' },
            { open: '++B^]', close: '++', className: 'gel-hytape-chip gel-aero-blue' },
            { open: '++PR^]', close: '++', className: 'gel-hytape-chip gel-aero-purple' },
            { open: '++PK^]', close: '++', className: 'gel-hytape-chip gel-aero-pink' },
            { open: '++W^]', close: '++', className: 'gel-hytape-chip gel-aero-white' },
            { open: '++FG^]', close: '++', className: 'gel-hytape-chip gel-aero-fog' },
            { open: '++SL^]', close: '++', className: 'gel-hytape-chip gel-aero-slate' },
            { open: '++BK^]', close: '++', className: 'gel-hytape-chip gel-aero-black' },
            { open: '++R!]', close: '++', className: 'gel-hylasso-chip gel-aero-red' },
            { open: '++O!]', close: '++', className: 'gel-hylasso-chip gel-aero-orange' },
            { open: '++GL!]', close: '++', className: 'gel-hylasso-chip gel-aero-gold' },
            { open: '++Y!]', close: '++', className: 'gel-hylasso-chip gel-aero-yellow' },
            { open: '++L!]', close: '++', className: 'gel-hylasso-chip gel-aero-lime' },
            { open: '++G!]', close: '++', className: 'gel-hylasso-chip gel-aero-green' },
            { open: '++TU!]', close: '++', className: 'gel-hylasso-chip gel-aero-turquoise' },
            { open: '++T!]', close: '++', className: 'gel-hylasso-chip gel-aero-teal' },
            { open: '++C!]', close: '++', className: 'gel-hylasso-chip gel-aero-cyan' },
            { open: '++B!]', close: '++', className: 'gel-hylasso-chip gel-aero-blue' },
            { open: '++PR!]', close: '++', className: 'gel-hylasso-chip gel-aero-purple' },
            { open: '++PK!]', close: '++', className: 'gel-hylasso-chip gel-aero-pink' },
            { open: '++W!]', close: '++', className: 'gel-hylasso-chip gel-aero-white' },
            { open: '++FG!]', close: '++', className: 'gel-hylasso-chip gel-aero-fog' },
            { open: '++SL!]', close: '++', className: 'gel-hylasso-chip gel-aero-slate' },
            { open: '++BK!]', close: '++', className: 'gel-hylasso-chip gel-aero-black' },
            { open: '++R%]', close: '++', className: 'gel-hyglit-chip gel-aero-red' },
            { open: '++O%]', close: '++', className: 'gel-hyglit-chip gel-aero-orange' },
            { open: '++GL%]', close: '++', className: 'gel-hyglit-chip gel-aero-gold' },
            { open: '++Y%]', close: '++', className: 'gel-hyglit-chip gel-aero-yellow' },
            { open: '++L%]', close: '++', className: 'gel-hyglit-chip gel-aero-lime' },
            { open: '++G%]', close: '++', className: 'gel-hyglit-chip gel-aero-green' },
            { open: '++TU%]', close: '++', className: 'gel-hyglit-chip gel-aero-turquoise' },
            { open: '++T%]', close: '++', className: 'gel-hyglit-chip gel-aero-teal' },
            { open: '++C%]', close: '++', className: 'gel-hyglit-chip gel-aero-cyan' },
            { open: '++B%]', close: '++', className: 'gel-hyglit-chip gel-aero-blue' },
            { open: '++PR%]', close: '++', className: 'gel-hyglit-chip gel-aero-purple' },
            { open: '++PK%]', close: '++', className: 'gel-hyglit-chip gel-aero-pink' },
            { open: '++W%]', close: '++', className: 'gel-hyglit-chip gel-aero-white' },
            { open: '++FG%]', close: '++', className: 'gel-hyglit-chip gel-aero-fog' },
            { open: '++SL%]', close: '++', className: 'gel-hyglit-chip gel-aero-slate' },
            { open: '++BK%]', close: '++', className: 'gel-hyglit-chip gel-aero-black' },
            { open: '++R?]', close: '++', className: 'gel-hyglass-chip gel-aero-red' },
            { open: '++O?]', close: '++', className: 'gel-hyglass-chip gel-aero-orange' },
            { open: '++GL?]', close: '++', className: 'gel-hyglass-chip gel-aero-gold' },
            { open: '++Y?]', close: '++', className: 'gel-hyglass-chip gel-aero-yellow' },
            { open: '++L?]', close: '++', className: 'gel-hyglass-chip gel-aero-lime' },
            { open: '++G?]', close: '++', className: 'gel-hyglass-chip gel-aero-green' },
            { open: '++TU?]', close: '++', className: 'gel-hyglass-chip gel-aero-turquoise' },
            { open: '++T?]', close: '++', className: 'gel-hyglass-chip gel-aero-teal' },
            { open: '++C?]', close: '++', className: 'gel-hyglass-chip gel-aero-cyan' },
            { open: '++B?]', close: '++', className: 'gel-hyglass-chip gel-aero-blue' },
            { open: '++PR?]', close: '++', className: 'gel-hyglass-chip gel-aero-purple' },
            { open: '++PK?]', close: '++', className: 'gel-hyglass-chip gel-aero-pink' },
            { open: '++W?]', close: '++', className: 'gel-hyglass-chip gel-aero-white' },
            { open: '++FG?]', close: '++', className: 'gel-hyglass-chip gel-aero-fog' },
            { open: '++SL?]', close: '++', className: 'gel-hyglass-chip gel-aero-slate' },
            { open: '++BK?]', close: '++', className: 'gel-hyglass-chip gel-aero-black' },
            { open: '++R*]', close: '++', className: 'gel-hyfrost-chip gel-aero-red' },
            { open: '++O*]', close: '++', className: 'gel-hyfrost-chip gel-aero-orange' },
            { open: '++GL*]', close: '++', className: 'gel-hyfrost-chip gel-aero-gold' },
            { open: '++Y*]', close: '++', className: 'gel-hyfrost-chip gel-aero-yellow' },
            { open: '++L*]', close: '++', className: 'gel-hyfrost-chip gel-aero-lime' },
            { open: '++G*]', close: '++', className: 'gel-hyfrost-chip gel-aero-green' },
            { open: '++TU*]', close: '++', className: 'gel-hyfrost-chip gel-aero-turquoise' },
            { open: '++T*]', close: '++', className: 'gel-hyfrost-chip gel-aero-teal' },
            { open: '++C*]', close: '++', className: 'gel-hyfrost-chip gel-aero-cyan' },
            { open: '++B*]', close: '++', className: 'gel-hyfrost-chip gel-aero-blue' },
            { open: '++PR*]', close: '++', className: 'gel-hyfrost-chip gel-aero-purple' },
            { open: '++PK*]', close: '++', className: 'gel-hyfrost-chip gel-aero-pink' },
            { open: '++W*]', close: '++', className: 'gel-hyfrost-chip gel-aero-white' },
            { open: '++FG*]', close: '++', className: 'gel-hyfrost-chip gel-aero-fog' },
            { open: '++SL*]', close: '++', className: 'gel-hyfrost-chip gel-aero-slate' },
            { open: '++BK*]', close: '++', className: 'gel-hyfrost-chip gel-aero-black' },
            { open: '++R#]', close: '++', className: 'gel-hyruled-chip gel-aero-red' },
            { open: '++O#]', close: '++', className: 'gel-hyruled-chip gel-aero-orange' },
            { open: '++GL#]', close: '++', className: 'gel-hyruled-chip gel-aero-gold' },
            { open: '++Y#]', close: '++', className: 'gel-hyruled-chip gel-aero-yellow' },
            { open: '++L#]', close: '++', className: 'gel-hyruled-chip gel-aero-lime' },
            { open: '++G#]', close: '++', className: 'gel-hyruled-chip gel-aero-green' },
            { open: '++TU#]', close: '++', className: 'gel-hyruled-chip gel-aero-turquoise' },
            { open: '++T#]', close: '++', className: 'gel-hyruled-chip gel-aero-teal' },
            { open: '++C#]', close: '++', className: 'gel-hyruled-chip gel-aero-cyan' },
            { open: '++B#]', close: '++', className: 'gel-hyruled-chip gel-aero-blue' },
            { open: '++PR#]', close: '++', className: 'gel-hyruled-chip gel-aero-purple' },
            { open: '++PK#]', close: '++', className: 'gel-hyruled-chip gel-aero-pink' },
            { open: '++W#]', close: '++', className: 'gel-hyruled-chip gel-aero-white' },
            { open: '++FG#]', close: '++', className: 'gel-hyruled-chip gel-aero-fog' },
            { open: '++SL#]', close: '++', className: 'gel-hyruled-chip gel-aero-slate' },
            { open: '++BK#]', close: '++', className: 'gel-hyruled-chip gel-aero-black' },
            { open: '++R-]', close: '++', className: 'gel-hysplat-chip gel-aero-red' },
            { open: '++O-]', close: '++', className: 'gel-hysplat-chip gel-aero-orange' },
            { open: '++GL-]', close: '++', className: 'gel-hysplat-chip gel-aero-gold' },
            { open: '++Y-]', close: '++', className: 'gel-hysplat-chip gel-aero-yellow' },
            { open: '++L-]', close: '++', className: 'gel-hysplat-chip gel-aero-lime' },
            { open: '++G-]', close: '++', className: 'gel-hysplat-chip gel-aero-green' },
            { open: '++TU-]', close: '++', className: 'gel-hysplat-chip gel-aero-turquoise' },
            { open: '++T-]', close: '++', className: 'gel-hysplat-chip gel-aero-teal' },
            { open: '++C-]', close: '++', className: 'gel-hysplat-chip gel-aero-cyan' },
            { open: '++B-]', close: '++', className: 'gel-hysplat-chip gel-aero-blue' },
            { open: '++PR-]', close: '++', className: 'gel-hysplat-chip gel-aero-purple' },
            { open: '++PK-]', close: '++', className: 'gel-hysplat-chip gel-aero-pink' },
            { open: '++W-]', close: '++', className: 'gel-hysplat-chip gel-aero-white' },
            { open: '++FG-]', close: '++', className: 'gel-hysplat-chip gel-aero-fog' },
            { open: '++SL-]', close: '++', className: 'gel-hysplat-chip gel-aero-slate' },
            { open: '++BK-]', close: '++', className: 'gel-hysplat-chip gel-aero-black' },
            { open: '++R/]', close: '++', className: 'gel-hystamp-chip gel-aero-red' },
            { open: '++O/]', close: '++', className: 'gel-hystamp-chip gel-aero-orange' },
            { open: '++GL/]', close: '++', className: 'gel-hystamp-chip gel-aero-gold' },
            { open: '++Y/]', close: '++', className: 'gel-hystamp-chip gel-aero-yellow' },
            { open: '++L/]', close: '++', className: 'gel-hystamp-chip gel-aero-lime' },
            { open: '++G/]', close: '++', className: 'gel-hystamp-chip gel-aero-green' },
            { open: '++TU/]', close: '++', className: 'gel-hystamp-chip gel-aero-turquoise' },
            { open: '++T/]', close: '++', className: 'gel-hystamp-chip gel-aero-teal' },
            { open: '++C/]', close: '++', className: 'gel-hystamp-chip gel-aero-cyan' },
            { open: '++B/]', close: '++', className: 'gel-hystamp-chip gel-aero-blue' },
            { open: '++PR/]', close: '++', className: 'gel-hystamp-chip gel-aero-purple' },
            { open: '++PK/]', close: '++', className: 'gel-hystamp-chip gel-aero-pink' },
            { open: '++W/]', close: '++', className: 'gel-hystamp-chip gel-aero-white' },
            { open: '++FG/]', close: '++', className: 'gel-hystamp-chip gel-aero-fog' },
            { open: '++SL/]', close: '++', className: 'gel-hystamp-chip gel-aero-slate' },
            { open: '++BK/]', close: '++', className: 'gel-hystamp-chip gel-aero-black' },
            { open: '++R:]', close: '++', className: 'gel-hyrain-chip gel-aero-red' },
            { open: '++O:]', close: '++', className: 'gel-hyrain-chip gel-aero-orange' },
            { open: '++GL:]', close: '++', className: 'gel-hyrain-chip gel-aero-gold' },
            { open: '++Y:]', close: '++', className: 'gel-hyrain-chip gel-aero-yellow' },
            { open: '++L:]', close: '++', className: 'gel-hyrain-chip gel-aero-lime' },
            { open: '++G:]', close: '++', className: 'gel-hyrain-chip gel-aero-green' },
            { open: '++TU:]', close: '++', className: 'gel-hyrain-chip gel-aero-turquoise' },
            { open: '++T:]', close: '++', className: 'gel-hyrain-chip gel-aero-teal' },
            { open: '++C:]', close: '++', className: 'gel-hyrain-chip gel-aero-cyan' },
            { open: '++B:]', close: '++', className: 'gel-hyrain-chip gel-aero-blue' },
            { open: '++PR:]', close: '++', className: 'gel-hyrain-chip gel-aero-purple' },
            { open: '++PK:]', close: '++', className: 'gel-hyrain-chip gel-aero-pink' },
            { open: '++W:]', close: '++', className: 'gel-hyrain-chip gel-aero-white' },
            { open: '++FG:]', close: '++', className: 'gel-hyrain-chip gel-aero-fog' },
            { open: '++SL:]', close: '++', className: 'gel-hyrain-chip gel-aero-slate' },
            { open: '++BK:]', close: '++', className: 'gel-hyrain-chip gel-aero-black' },
            { open: '++R.]', close: '++', className: 'gel-hycut-chip gel-aero-red' },
            { open: '++O.]', close: '++', className: 'gel-hycut-chip gel-aero-orange' },
            { open: '++GL.]', close: '++', className: 'gel-hycut-chip gel-aero-gold' },
            { open: '++Y.]', close: '++', className: 'gel-hycut-chip gel-aero-yellow' },
            { open: '++L.]', close: '++', className: 'gel-hycut-chip gel-aero-lime' },
            { open: '++G.]', close: '++', className: 'gel-hycut-chip gel-aero-green' },
            { open: '++TU.]', close: '++', className: 'gel-hycut-chip gel-aero-turquoise' },
            { open: '++T.]', close: '++', className: 'gel-hycut-chip gel-aero-teal' },
            { open: '++C.]', close: '++', className: 'gel-hycut-chip gel-aero-cyan' },
            { open: '++B.]', close: '++', className: 'gel-hycut-chip gel-aero-blue' },
            { open: '++PR.]', close: '++', className: 'gel-hycut-chip gel-aero-purple' },
            { open: '++PK.]', close: '++', className: 'gel-hycut-chip gel-aero-pink' },
            { open: '++W.]', close: '++', className: 'gel-hycut-chip gel-aero-white' },
            { open: '++FG.]', close: '++', className: 'gel-hycut-chip gel-aero-fog' },
            { open: '++SL.]', close: '++', className: 'gel-hycut-chip gel-aero-slate' },
            { open: '++BK.]', close: '++', className: 'gel-hycut-chip gel-aero-black' },
            { open: '++R,]', close: '++', className: 'gel-hyemboss-chip gel-aero-red' },
            { open: '++O,]', close: '++', className: 'gel-hyemboss-chip gel-aero-orange' },
            { open: '++GL,]', close: '++', className: 'gel-hyemboss-chip gel-aero-gold' },
            { open: '++Y,]', close: '++', className: 'gel-hyemboss-chip gel-aero-yellow' },
            { open: '++L,]', close: '++', className: 'gel-hyemboss-chip gel-aero-lime' },
            { open: '++G,]', close: '++', className: 'gel-hyemboss-chip gel-aero-green' },
            { open: '++TU,]', close: '++', className: 'gel-hyemboss-chip gel-aero-turquoise' },
            { open: '++T,]', close: '++', className: 'gel-hyemboss-chip gel-aero-teal' },
            { open: '++C,]', close: '++', className: 'gel-hyemboss-chip gel-aero-cyan' },
            { open: '++B,]', close: '++', className: 'gel-hyemboss-chip gel-aero-blue' },
            { open: '++PR,]', close: '++', className: 'gel-hyemboss-chip gel-aero-purple' },
            { open: '++PK,]', close: '++', className: 'gel-hyemboss-chip gel-aero-pink' },
            { open: '++W,]', close: '++', className: 'gel-hyemboss-chip gel-aero-white' },
            { open: '++FG,]', close: '++', className: 'gel-hyemboss-chip gel-aero-fog' },
            { open: '++SL,]', close: '++', className: 'gel-hyemboss-chip gel-aero-slate' },
            { open: '++BK,]', close: '++', className: 'gel-hyemboss-chip gel-aero-black' },
            { open: '++R;]', close: '++', className: 'gel-hyscan-chip gel-aero-red' },
            { open: '++O;]', close: '++', className: 'gel-hyscan-chip gel-aero-orange' },
            { open: '++GL;]', close: '++', className: 'gel-hyscan-chip gel-aero-gold' },
            { open: '++Y;]', close: '++', className: 'gel-hyscan-chip gel-aero-yellow' },
            { open: '++L;]', close: '++', className: 'gel-hyscan-chip gel-aero-lime' },
            { open: '++G;]', close: '++', className: 'gel-hyscan-chip gel-aero-green' },
            { open: '++TU;]', close: '++', className: 'gel-hyscan-chip gel-aero-turquoise' },
            { open: '++T;]', close: '++', className: 'gel-hyscan-chip gel-aero-teal' },
            { open: '++C;]', close: '++', className: 'gel-hyscan-chip gel-aero-cyan' },
            { open: '++B;]', close: '++', className: 'gel-hyscan-chip gel-aero-blue' },
            { open: '++PR;]', close: '++', className: 'gel-hyscan-chip gel-aero-purple' },
            { open: '++PK;]', close: '++', className: 'gel-hyscan-chip gel-aero-pink' },
            { open: '++W;]', close: '++', className: 'gel-hyscan-chip gel-aero-white' },
            { open: '++FG;]', close: '++', className: 'gel-hyscan-chip gel-aero-fog' },
            { open: '++SL;]', close: '++', className: 'gel-hyscan-chip gel-aero-slate' },
            { open: '++BK;]', close: '++', className: 'gel-hyscan-chip gel-aero-black' },
            { open: '++R??', close: '++', className: 'gel-hxscrib-chip gel-aero-red' },
            { open: '++O??', close: '++', className: 'gel-hxscrib-chip gel-aero-orange' },
            { open: '++GL??', close: '++', className: 'gel-hxscrib-chip gel-aero-gold' },
            { open: '++Y??', close: '++', className: 'gel-hxscrib-chip gel-aero-yellow' },
            { open: '++L??', close: '++', className: 'gel-hxscrib-chip gel-aero-lime' },
            { open: '++G??', close: '++', className: 'gel-hxscrib-chip gel-aero-green' },
            { open: '++TU??', close: '++', className: 'gel-hxscrib-chip gel-aero-turquoise' },
            { open: '++T??', close: '++', className: 'gel-hxscrib-chip gel-aero-teal' },
            { open: '++C??', close: '++', className: 'gel-hxscrib-chip gel-aero-cyan' },
            { open: '++B??', close: '++', className: 'gel-hxscrib-chip gel-aero-blue' },
            { open: '++PR??', close: '++', className: 'gel-hxscrib-chip gel-aero-purple' },
            { open: '++PK??', close: '++', className: 'gel-hxscrib-chip gel-aero-pink' },
            { open: '++W??', close: '++', className: 'gel-hxscrib-chip gel-aero-white' },
            { open: '++FG??', close: '++', className: 'gel-hxscrib-chip gel-aero-fog' },
            { open: '++SL??', close: '++', className: 'gel-hxscrib-chip gel-aero-slate' },
            { open: '++BK??', close: '++', className: 'gel-hxscrib-chip gel-aero-black' },
            { open: '++R##', close: '++', className: 'gel-hxdouble-chip gel-aero-red' },
            { open: '++O##', close: '++', className: 'gel-hxdouble-chip gel-aero-orange' },
            { open: '++GL##', close: '++', className: 'gel-hxdouble-chip gel-aero-gold' },
            { open: '++Y##', close: '++', className: 'gel-hxdouble-chip gel-aero-yellow' },
            { open: '++L##', close: '++', className: 'gel-hxdouble-chip gel-aero-lime' },
            { open: '++G##', close: '++', className: 'gel-hxdouble-chip gel-aero-green' },
            { open: '++TU##', close: '++', className: 'gel-hxdouble-chip gel-aero-turquoise' },
            { open: '++T##', close: '++', className: 'gel-hxdouble-chip gel-aero-teal' },
            { open: '++C##', close: '++', className: 'gel-hxdouble-chip gel-aero-cyan' },
            { open: '++B##', close: '++', className: 'gel-hxdouble-chip gel-aero-blue' },
            { open: '++PR##', close: '++', className: 'gel-hxdouble-chip gel-aero-purple' },
            { open: '++PK##', close: '++', className: 'gel-hxdouble-chip gel-aero-pink' },
            { open: '++W##', close: '++', className: 'gel-hxdouble-chip gel-aero-white' },
            { open: '++FG##', close: '++', className: 'gel-hxdouble-chip gel-aero-fog' },
            { open: '++SL##', close: '++', className: 'gel-hxdouble-chip gel-aero-slate' },
            { open: '++BK##', close: '++', className: 'gel-hxdouble-chip gel-aero-black' },
            { open: '++R..', close: '++', className: 'gel-hxbleed-chip gel-aero-red' },
            { open: '++O..', close: '++', className: 'gel-hxbleed-chip gel-aero-orange' },
            { open: '++GL..', close: '++', className: 'gel-hxbleed-chip gel-aero-gold' },
            { open: '++Y..', close: '++', className: 'gel-hxbleed-chip gel-aero-yellow' },
            { open: '++L..', close: '++', className: 'gel-hxbleed-chip gel-aero-lime' },
            { open: '++G..', close: '++', className: 'gel-hxbleed-chip gel-aero-green' },
            { open: '++TU..', close: '++', className: 'gel-hxbleed-chip gel-aero-turquoise' },
            { open: '++T..', close: '++', className: 'gel-hxbleed-chip gel-aero-teal' },
            { open: '++C..', close: '++', className: 'gel-hxbleed-chip gel-aero-cyan' },
            { open: '++B..', close: '++', className: 'gel-hxbleed-chip gel-aero-blue' },
            { open: '++PR..', close: '++', className: 'gel-hxbleed-chip gel-aero-purple' },
            { open: '++PK..', close: '++', className: 'gel-hxbleed-chip gel-aero-pink' },
            { open: '++W..', close: '++', className: 'gel-hxbleed-chip gel-aero-white' },
            { open: '++FG..', close: '++', className: 'gel-hxbleed-chip gel-aero-fog' },
            { open: '++SL..', close: '++', className: 'gel-hxbleed-chip gel-aero-slate' },
            { open: '++BK..', close: '++', className: 'gel-hxbleed-chip gel-aero-black' },
            { open: '++R--', close: '++', className: 'gel-hxdot-chip gel-aero-red' },
            { open: '++O--', close: '++', className: 'gel-hxdot-chip gel-aero-orange' },
            { open: '++GL--', close: '++', className: 'gel-hxdot-chip gel-aero-gold' },
            { open: '++Y--', close: '++', className: 'gel-hxdot-chip gel-aero-yellow' },
            { open: '++L--', close: '++', className: 'gel-hxdot-chip gel-aero-lime' },
            { open: '++G--', close: '++', className: 'gel-hxdot-chip gel-aero-green' },
            { open: '++TU--', close: '++', className: 'gel-hxdot-chip gel-aero-turquoise' },
            { open: '++T--', close: '++', className: 'gel-hxdot-chip gel-aero-teal' },
            { open: '++C--', close: '++', className: 'gel-hxdot-chip gel-aero-cyan' },
            { open: '++B--', close: '++', className: 'gel-hxdot-chip gel-aero-blue' },
            { open: '++PR--', close: '++', className: 'gel-hxdot-chip gel-aero-purple' },
            { open: '++PK--', close: '++', className: 'gel-hxdot-chip gel-aero-pink' },
            { open: '++W--', close: '++', className: 'gel-hxdot-chip gel-aero-white' },
            { open: '++FG--', close: '++', className: 'gel-hxdot-chip gel-aero-fog' },
            { open: '++SL--', close: '++', className: 'gel-hxdot-chip gel-aero-slate' },
            { open: '++BK--', close: '++', className: 'gel-hxdot-chip gel-aero-black' },
            { open: '++R,,', close: '++', className: 'gel-hxcorner-chip gel-aero-red' },
            { open: '++O,,', close: '++', className: 'gel-hxcorner-chip gel-aero-orange' },
            { open: '++GL,,', close: '++', className: 'gel-hxcorner-chip gel-aero-gold' },
            { open: '++Y,,', close: '++', className: 'gel-hxcorner-chip gel-aero-yellow' },
            { open: '++L,,', close: '++', className: 'gel-hxcorner-chip gel-aero-lime' },
            { open: '++G,,', close: '++', className: 'gel-hxcorner-chip gel-aero-green' },
            { open: '++TU,,', close: '++', className: 'gel-hxcorner-chip gel-aero-turquoise' },
            { open: '++T,,', close: '++', className: 'gel-hxcorner-chip gel-aero-teal' },
            { open: '++C,,', close: '++', className: 'gel-hxcorner-chip gel-aero-cyan' },
            { open: '++B,,', close: '++', className: 'gel-hxcorner-chip gel-aero-blue' },
            { open: '++PR,,', close: '++', className: 'gel-hxcorner-chip gel-aero-purple' },
            { open: '++PK,,', close: '++', className: 'gel-hxcorner-chip gel-aero-pink' },
            { open: '++W,,', close: '++', className: 'gel-hxcorner-chip gel-aero-white' },
            { open: '++FG,,', close: '++', className: 'gel-hxcorner-chip gel-aero-fog' },
            { open: '++SL,,', close: '++', className: 'gel-hxcorner-chip gel-aero-slate' },
            { open: '++BK,,', close: '++', className: 'gel-hxcorner-chip gel-aero-black' },
            { open: '++R||', close: '++', className: 'gel-hxwave-chip gel-aero-red' },
            { open: '++O||', close: '++', className: 'gel-hxwave-chip gel-aero-orange' },
            { open: '++GL||', close: '++', className: 'gel-hxwave-chip gel-aero-gold' },
            { open: '++Y||', close: '++', className: 'gel-hxwave-chip gel-aero-yellow' },
            { open: '++L||', close: '++', className: 'gel-hxwave-chip gel-aero-lime' },
            { open: '++G||', close: '++', className: 'gel-hxwave-chip gel-aero-green' },
            { open: '++TU||', close: '++', className: 'gel-hxwave-chip gel-aero-turquoise' },
            { open: '++T||', close: '++', className: 'gel-hxwave-chip gel-aero-teal' },
            { open: '++C||', close: '++', className: 'gel-hxwave-chip gel-aero-cyan' },
            { open: '++B||', close: '++', className: 'gel-hxwave-chip gel-aero-blue' },
            { open: '++PR||', close: '++', className: 'gel-hxwave-chip gel-aero-purple' },
            { open: '++PK||', close: '++', className: 'gel-hxwave-chip gel-aero-pink' },
            { open: '++W||', close: '++', className: 'gel-hxwave-chip gel-aero-white' },
            { open: '++FG||', close: '++', className: 'gel-hxwave-chip gel-aero-fog' },
            { open: '++SL||', close: '++', className: 'gel-hxwave-chip gel-aero-slate' },
            { open: '++BK||', close: '++', className: 'gel-hxwave-chip gel-aero-black' },
            { open: '++R<<', close: '++', className: 'gel-hxribbon-chip gel-aero-red' },
            { open: '++O<<', close: '++', className: 'gel-hxribbon-chip gel-aero-orange' },
            { open: '++GL<<', close: '++', className: 'gel-hxribbon-chip gel-aero-gold' },
            { open: '++Y<<', close: '++', className: 'gel-hxribbon-chip gel-aero-yellow' },
            { open: '++L<<', close: '++', className: 'gel-hxribbon-chip gel-aero-lime' },
            { open: '++G<<', close: '++', className: 'gel-hxribbon-chip gel-aero-green' },
            { open: '++TU<<', close: '++', className: 'gel-hxribbon-chip gel-aero-turquoise' },
            { open: '++T<<', close: '++', className: 'gel-hxribbon-chip gel-aero-teal' },
            { open: '++C<<', close: '++', className: 'gel-hxribbon-chip gel-aero-cyan' },
            { open: '++B<<', close: '++', className: 'gel-hxribbon-chip gel-aero-blue' },
            { open: '++PR<<', close: '++', className: 'gel-hxribbon-chip gel-aero-purple' },
            { open: '++PK<<', close: '++', className: 'gel-hxribbon-chip gel-aero-pink' },
            { open: '++W<<', close: '++', className: 'gel-hxribbon-chip gel-aero-white' },
            { open: '++FG<<', close: '++', className: 'gel-hxribbon-chip gel-aero-fog' },
            { open: '++SL<<', close: '++', className: 'gel-hxribbon-chip gel-aero-slate' },
            { open: '++BK<<', close: '++', className: 'gel-hxribbon-chip gel-aero-black' },
            { open: '++R>>', close: '++', className: 'gel-hxbox-chip gel-aero-red' },
            { open: '++O>>', close: '++', className: 'gel-hxbox-chip gel-aero-orange' },
            { open: '++GL>>', close: '++', className: 'gel-hxbox-chip gel-aero-gold' },
            { open: '++Y>>', close: '++', className: 'gel-hxbox-chip gel-aero-yellow' },
            { open: '++L>>', close: '++', className: 'gel-hxbox-chip gel-aero-lime' },
            { open: '++G>>', close: '++', className: 'gel-hxbox-chip gel-aero-green' },
            { open: '++TU>>', close: '++', className: 'gel-hxbox-chip gel-aero-turquoise' },
            { open: '++T>>', close: '++', className: 'gel-hxbox-chip gel-aero-teal' },
            { open: '++C>>', close: '++', className: 'gel-hxbox-chip gel-aero-cyan' },
            { open: '++B>>', close: '++', className: 'gel-hxbox-chip gel-aero-blue' },
            { open: '++PR>>', close: '++', className: 'gel-hxbox-chip gel-aero-purple' },
            { open: '++PK>>', close: '++', className: 'gel-hxbox-chip gel-aero-pink' },
            { open: '++W>>', close: '++', className: 'gel-hxbox-chip gel-aero-white' },
            { open: '++FG>>', close: '++', className: 'gel-hxbox-chip gel-aero-fog' },
            { open: '++SL>>', close: '++', className: 'gel-hxbox-chip gel-aero-slate' },
            { open: '++BK>>', close: '++', className: 'gel-hxbox-chip gel-aero-black' },
            { open: '++R((', close: '++', className: 'gel-hxdotted-chip gel-aero-red' },
            { open: '++O((', close: '++', className: 'gel-hxdotted-chip gel-aero-orange' },
            { open: '++GL((', close: '++', className: 'gel-hxdotted-chip gel-aero-gold' },
            { open: '++Y((', close: '++', className: 'gel-hxdotted-chip gel-aero-yellow' },
            { open: '++L((', close: '++', className: 'gel-hxdotted-chip gel-aero-lime' },
            { open: '++G((', close: '++', className: 'gel-hxdotted-chip gel-aero-green' },
            { open: '++TU((', close: '++', className: 'gel-hxdotted-chip gel-aero-turquoise' },
            { open: '++T((', close: '++', className: 'gel-hxdotted-chip gel-aero-teal' },
            { open: '++C((', close: '++', className: 'gel-hxdotted-chip gel-aero-cyan' },
            { open: '++B((', close: '++', className: 'gel-hxdotted-chip gel-aero-blue' },
            { open: '++PR((', close: '++', className: 'gel-hxdotted-chip gel-aero-purple' },
            { open: '++PK((', close: '++', className: 'gel-hxdotted-chip gel-aero-pink' },
            { open: '++W((', close: '++', className: 'gel-hxdotted-chip gel-aero-white' },
            { open: '++FG((', close: '++', className: 'gel-hxdotted-chip gel-aero-fog' },
            { open: '++SL((', close: '++', className: 'gel-hxdotted-chip gel-aero-slate' },
            { open: '++BK((', close: '++', className: 'gel-hxdotted-chip gel-aero-black' },
            { open: '++R))', close: '++', className: 'gel-hxsunrise-chip gel-aero-red' },
            { open: '++O))', close: '++', className: 'gel-hxsunrise-chip gel-aero-orange' },
            { open: '++GL))', close: '++', className: 'gel-hxsunrise-chip gel-aero-gold' },
            { open: '++Y))', close: '++', className: 'gel-hxsunrise-chip gel-aero-yellow' },
            { open: '++L))', close: '++', className: 'gel-hxsunrise-chip gel-aero-lime' },
            { open: '++G))', close: '++', className: 'gel-hxsunrise-chip gel-aero-green' },
            { open: '++TU))', close: '++', className: 'gel-hxsunrise-chip gel-aero-turquoise' },
            { open: '++T))', close: '++', className: 'gel-hxsunrise-chip gel-aero-teal' },
            { open: '++C))', close: '++', className: 'gel-hxsunrise-chip gel-aero-cyan' },
            { open: '++B))', close: '++', className: 'gel-hxsunrise-chip gel-aero-blue' },
            { open: '++PR))', close: '++', className: 'gel-hxsunrise-chip gel-aero-purple' },
            { open: '++PK))', close: '++', className: 'gel-hxsunrise-chip gel-aero-pink' },
            { open: '++W))', close: '++', className: 'gel-hxsunrise-chip gel-aero-white' },
            { open: '++FG))', close: '++', className: 'gel-hxsunrise-chip gel-aero-fog' },
            { open: '++SL))', close: '++', className: 'gel-hxsunrise-chip gel-aero-slate' },
            { open: '++BK))', close: '++', className: 'gel-hxsunrise-chip gel-aero-black' },
            { open: '++R""', close: '++', className: 'gel-hxlens-chip gel-aero-red' },
            { open: '++O""', close: '++', className: 'gel-hxlens-chip gel-aero-orange' },
            { open: '++GL""', close: '++', className: 'gel-hxlens-chip gel-aero-gold' },
            { open: '++Y""', close: '++', className: 'gel-hxlens-chip gel-aero-yellow' },
            { open: '++L""', close: '++', className: 'gel-hxlens-chip gel-aero-lime' },
            { open: '++G""', close: '++', className: 'gel-hxlens-chip gel-aero-green' },
            { open: '++TU""', close: '++', className: 'gel-hxlens-chip gel-aero-turquoise' },
            { open: '++T""', close: '++', className: 'gel-hxlens-chip gel-aero-teal' },
            { open: '++C""', close: '++', className: 'gel-hxlens-chip gel-aero-cyan' },
            { open: '++B""', close: '++', className: 'gel-hxlens-chip gel-aero-blue' },
            { open: '++PR""', close: '++', className: 'gel-hxlens-chip gel-aero-purple' },
            { open: '++PK""', close: '++', className: 'gel-hxlens-chip gel-aero-pink' },
            { open: '++W""', close: '++', className: 'gel-hxlens-chip gel-aero-white' },
            { open: '++FG""', close: '++', className: 'gel-hxlens-chip gel-aero-fog' },
            { open: '++SL""', close: '++', className: 'gel-hxlens-chip gel-aero-slate' },
            { open: '++BK""', close: '++', className: 'gel-hxlens-chip gel-aero-black' },
            { open: '++R\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-red' },
            { open: '++O\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-orange' },
            { open: '++GL\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-gold' },
            { open: '++Y\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-yellow' },
            { open: '++L\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-lime' },
            { open: '++G\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-green' },
            { open: '++TU\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-turquoise' },
            { open: '++T\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-teal' },
            { open: '++C\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-cyan' },
            { open: '++B\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-blue' },
            { open: '++PR\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-purple' },
            { open: '++PK\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-pink' },
            { open: '++W\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-white' },
            { open: '++FG\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-fog' },
            { open: '++SL\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-slate' },
            { open: '++BK\'\'', close: '++', className: 'gel-hxcrayon-chip gel-aero-black' },
            { open: '++R]]', close: '++', className: 'gel-hxfelt-chip gel-aero-red' },
            { open: '++O]]', close: '++', className: 'gel-hxfelt-chip gel-aero-orange' },
            { open: '++GL]]', close: '++', className: 'gel-hxfelt-chip gel-aero-gold' },
            { open: '++Y]]', close: '++', className: 'gel-hxfelt-chip gel-aero-yellow' },
            { open: '++L]]', close: '++', className: 'gel-hxfelt-chip gel-aero-lime' },
            { open: '++G]]', close: '++', className: 'gel-hxfelt-chip gel-aero-green' },
            { open: '++TU]]', close: '++', className: 'gel-hxfelt-chip gel-aero-turquoise' },
            { open: '++T]]', close: '++', className: 'gel-hxfelt-chip gel-aero-teal' },
            { open: '++C]]', close: '++', className: 'gel-hxfelt-chip gel-aero-cyan' },
            { open: '++B]]', close: '++', className: 'gel-hxfelt-chip gel-aero-blue' },
            { open: '++PR]]', close: '++', className: 'gel-hxfelt-chip gel-aero-purple' },
            { open: '++PK]]', close: '++', className: 'gel-hxfelt-chip gel-aero-pink' },
            { open: '++W]]', close: '++', className: 'gel-hxfelt-chip gel-aero-white' },
            { open: '++FG]]', close: '++', className: 'gel-hxfelt-chip gel-aero-fog' },
            { open: '++SL]]', close: '++', className: 'gel-hxfelt-chip gel-aero-slate' },
            { open: '++BK]]', close: '++', className: 'gel-hxfelt-chip gel-aero-black' },
            { open: '++R}}', close: '++', className: 'gel-hxgrid-chip gel-aero-red' },
            { open: '++O}}', close: '++', className: 'gel-hxgrid-chip gel-aero-orange' },
            { open: '++GL}}', close: '++', className: 'gel-hxgrid-chip gel-aero-gold' },
            { open: '++Y}}', close: '++', className: 'gel-hxgrid-chip gel-aero-yellow' },
            { open: '++L}}', close: '++', className: 'gel-hxgrid-chip gel-aero-lime' },
            { open: '++G}}', close: '++', className: 'gel-hxgrid-chip gel-aero-green' },
            { open: '++TU}}', close: '++', className: 'gel-hxgrid-chip gel-aero-turquoise' },
            { open: '++T}}', close: '++', className: 'gel-hxgrid-chip gel-aero-teal' },
            { open: '++C}}', close: '++', className: 'gel-hxgrid-chip gel-aero-cyan' },
            { open: '++B}}', close: '++', className: 'gel-hxgrid-chip gel-aero-blue' },
            { open: '++PR}}', close: '++', className: 'gel-hxgrid-chip gel-aero-purple' },
            { open: '++PK}}', close: '++', className: 'gel-hxgrid-chip gel-aero-pink' },
            { open: '++W}}', close: '++', className: 'gel-hxgrid-chip gel-aero-white' },
            { open: '++FG}}', close: '++', className: 'gel-hxgrid-chip gel-aero-fog' },
            { open: '++SL}}', close: '++', className: 'gel-hxgrid-chip gel-aero-slate' },
            { open: '++BK}}', close: '++', className: 'gel-hxgrid-chip gel-aero-black' },
            { open: '++R::', close: '++', className: 'gel-hxroller-chip gel-aero-red' },
            { open: '++O::', close: '++', className: 'gel-hxroller-chip gel-aero-orange' },
            { open: '++GL::', close: '++', className: 'gel-hxroller-chip gel-aero-gold' },
            { open: '++Y::', close: '++', className: 'gel-hxroller-chip gel-aero-yellow' },
            { open: '++L::', close: '++', className: 'gel-hxroller-chip gel-aero-lime' },
            { open: '++G::', close: '++', className: 'gel-hxroller-chip gel-aero-green' },
            { open: '++TU::', close: '++', className: 'gel-hxroller-chip gel-aero-turquoise' },
            { open: '++T::', close: '++', className: 'gel-hxroller-chip gel-aero-teal' },
            { open: '++C::', close: '++', className: 'gel-hxroller-chip gel-aero-cyan' },
            { open: '++B::', close: '++', className: 'gel-hxroller-chip gel-aero-blue' },
            { open: '++PR::', close: '++', className: 'gel-hxroller-chip gel-aero-purple' },
            { open: '++PK::', close: '++', className: 'gel-hxroller-chip gel-aero-pink' },
            { open: '++W::', close: '++', className: 'gel-hxroller-chip gel-aero-white' },
            { open: '++FG::', close: '++', className: 'gel-hxroller-chip gel-aero-fog' },
            { open: '++SL::', close: '++', className: 'gel-hxroller-chip gel-aero-slate' },
            { open: '++BK::', close: '++', className: 'gel-hxroller-chip gel-aero-black' },
            { open: '++R//', close: '++', className: 'gel-hxpixel-chip gel-aero-red' },
            { open: '++O//', close: '++', className: 'gel-hxpixel-chip gel-aero-orange' },
            { open: '++GL//', close: '++', className: 'gel-hxpixel-chip gel-aero-gold' },
            { open: '++Y//', close: '++', className: 'gel-hxpixel-chip gel-aero-yellow' },
            { open: '++L//', close: '++', className: 'gel-hxpixel-chip gel-aero-lime' },
            { open: '++G//', close: '++', className: 'gel-hxpixel-chip gel-aero-green' },
            { open: '++TU//', close: '++', className: 'gel-hxpixel-chip gel-aero-turquoise' },
            { open: '++T//', close: '++', className: 'gel-hxpixel-chip gel-aero-teal' },
            { open: '++C//', close: '++', className: 'gel-hxpixel-chip gel-aero-cyan' },
            { open: '++B//', close: '++', className: 'gel-hxpixel-chip gel-aero-blue' },
            { open: '++PR//', close: '++', className: 'gel-hxpixel-chip gel-aero-purple' },
            { open: '++PK//', close: '++', className: 'gel-hxpixel-chip gel-aero-pink' },
            { open: '++W//', close: '++', className: 'gel-hxpixel-chip gel-aero-white' },
            { open: '++FG//', close: '++', className: 'gel-hxpixel-chip gel-aero-fog' },
            { open: '++SL//', close: '++', className: 'gel-hxpixel-chip gel-aero-slate' },
            { open: '++BK//', close: '++', className: 'gel-hxpixel-chip gel-aero-black' },
            { open: '++R;;', close: '++', className: 'gel-hxsticky-chip gel-aero-red' },
            { open: '++O;;', close: '++', className: 'gel-hxsticky-chip gel-aero-orange' },
            { open: '++GL;;', close: '++', className: 'gel-hxsticky-chip gel-aero-gold' },
            { open: '++Y;;', close: '++', className: 'gel-hxsticky-chip gel-aero-yellow' },
            { open: '++L;;', close: '++', className: 'gel-hxsticky-chip gel-aero-lime' },
            { open: '++G;;', close: '++', className: 'gel-hxsticky-chip gel-aero-green' },
            { open: '++TU;;', close: '++', className: 'gel-hxsticky-chip gel-aero-turquoise' },
            { open: '++T;;', close: '++', className: 'gel-hxsticky-chip gel-aero-teal' },
            { open: '++C;;', close: '++', className: 'gel-hxsticky-chip gel-aero-cyan' },
            { open: '++B;;', close: '++', className: 'gel-hxsticky-chip gel-aero-blue' },
            { open: '++PR;;', close: '++', className: 'gel-hxsticky-chip gel-aero-purple' },
            { open: '++PK;;', close: '++', className: 'gel-hxsticky-chip gel-aero-pink' },
            { open: '++W;;', close: '++', className: 'gel-hxsticky-chip gel-aero-white' },
            { open: '++FG;;', close: '++', className: 'gel-hxsticky-chip gel-aero-fog' },
            { open: '++SL;;', close: '++', className: 'gel-hxsticky-chip gel-aero-slate' },
            { open: '++BK;;', close: '++', className: 'gel-hxsticky-chip gel-aero-black' },
            { open: '++R**', close: '++', className: 'gel-hxspray-chip gel-aero-red' },
            { open: '++O**', close: '++', className: 'gel-hxspray-chip gel-aero-orange' },
            { open: '++GL**', close: '++', className: 'gel-hxspray-chip gel-aero-gold' },
            { open: '++Y**', close: '++', className: 'gel-hxspray-chip gel-aero-yellow' },
            { open: '++L**', close: '++', className: 'gel-hxspray-chip gel-aero-lime' },
            { open: '++G**', close: '++', className: 'gel-hxspray-chip gel-aero-green' },
            { open: '++TU**', close: '++', className: 'gel-hxspray-chip gel-aero-turquoise' },
            { open: '++T**', close: '++', className: 'gel-hxspray-chip gel-aero-teal' },
            { open: '++C**', close: '++', className: 'gel-hxspray-chip gel-aero-cyan' },
            { open: '++B**', close: '++', className: 'gel-hxspray-chip gel-aero-blue' },
            { open: '++PR**', close: '++', className: 'gel-hxspray-chip gel-aero-purple' },
            { open: '++PK**', close: '++', className: 'gel-hxspray-chip gel-aero-pink' },
            { open: '++W**', close: '++', className: 'gel-hxspray-chip gel-aero-white' },
            { open: '++FG**', close: '++', className: 'gel-hxspray-chip gel-aero-fog' },
            { open: '++SL**', close: '++', className: 'gel-hxspray-chip gel-aero-slate' },
            { open: '++BK**', close: '++', className: 'gel-hxspray-chip gel-aero-black' },
            { open: '++R__', close: '++', className: 'gel-hxblot-chip gel-aero-red' },
            { open: '++O__', close: '++', className: 'gel-hxblot-chip gel-aero-orange' },
            { open: '++GL__', close: '++', className: 'gel-hxblot-chip gel-aero-gold' },
            { open: '++Y__', close: '++', className: 'gel-hxblot-chip gel-aero-yellow' },
            { open: '++L__', close: '++', className: 'gel-hxblot-chip gel-aero-lime' },
            { open: '++G__', close: '++', className: 'gel-hxblot-chip gel-aero-green' },
            { open: '++TU__', close: '++', className: 'gel-hxblot-chip gel-aero-turquoise' },
            { open: '++T__', close: '++', className: 'gel-hxblot-chip gel-aero-teal' },
            { open: '++C__', close: '++', className: 'gel-hxblot-chip gel-aero-cyan' },
            { open: '++B__', close: '++', className: 'gel-hxblot-chip gel-aero-blue' },
            { open: '++PR__', close: '++', className: 'gel-hxblot-chip gel-aero-purple' },
            { open: '++PK__', close: '++', className: 'gel-hxblot-chip gel-aero-pink' },
            { open: '++W__', close: '++', className: 'gel-hxblot-chip gel-aero-white' },
            { open: '++FG__', close: '++', className: 'gel-hxblot-chip gel-aero-fog' },
            { open: '++SL__', close: '++', className: 'gel-hxblot-chip gel-aero-slate' },
            { open: '++BK__', close: '++', className: 'gel-hxblot-chip gel-aero-black' },
            { open: '++R&&', close: '++', className: 'gel-hxfoil-chip gel-aero-red' },
            { open: '++O&&', close: '++', className: 'gel-hxfoil-chip gel-aero-orange' },
            { open: '++GL&&', close: '++', className: 'gel-hxfoil-chip gel-aero-gold' },
            { open: '++Y&&', close: '++', className: 'gel-hxfoil-chip gel-aero-yellow' },
            { open: '++L&&', close: '++', className: 'gel-hxfoil-chip gel-aero-lime' },
            { open: '++G&&', close: '++', className: 'gel-hxfoil-chip gel-aero-green' },
            { open: '++TU&&', close: '++', className: 'gel-hxfoil-chip gel-aero-turquoise' },
            { open: '++T&&', close: '++', className: 'gel-hxfoil-chip gel-aero-teal' },
            { open: '++C&&', close: '++', className: 'gel-hxfoil-chip gel-aero-cyan' },
            { open: '++B&&', close: '++', className: 'gel-hxfoil-chip gel-aero-blue' },
            { open: '++PR&&', close: '++', className: 'gel-hxfoil-chip gel-aero-purple' },
            { open: '++PK&&', close: '++', className: 'gel-hxfoil-chip gel-aero-pink' },
            { open: '++W&&', close: '++', className: 'gel-hxfoil-chip gel-aero-white' },
            { open: '++FG&&', close: '++', className: 'gel-hxfoil-chip gel-aero-fog' },
            { open: '++SL&&', close: '++', className: 'gel-hxfoil-chip gel-aero-slate' },
            { open: '++BK&&', close: '++', className: 'gel-hxfoil-chip gel-aero-black' },
            { open: '++R4', close: '++', className: 'gel-hlband-chip gel-aero-red' },
            { open: '++O4', close: '++', className: 'gel-hlband-chip gel-aero-orange' },
            { open: '++GL4', close: '++', className: 'gel-hlband-chip gel-aero-gold' },
            { open: '++Y4', close: '++', className: 'gel-hlband-chip gel-aero-yellow' },
            { open: '++L4', close: '++', className: 'gel-hlband-chip gel-aero-lime' },
            { open: '++G4', close: '++', className: 'gel-hlband-chip gel-aero-green' },
            { open: '++TU4', close: '++', className: 'gel-hlband-chip gel-aero-turquoise' },
            { open: '++T4', close: '++', className: 'gel-hlband-chip gel-aero-teal' },
            { open: '++C4', close: '++', className: 'gel-hlband-chip gel-aero-cyan' },
            { open: '++B4', close: '++', className: 'gel-hlband-chip gel-aero-blue' },
            { open: '++PR4', close: '++', className: 'gel-hlband-chip gel-aero-purple' },
            { open: '++PK4', close: '++', className: 'gel-hlband-chip gel-aero-pink' },
            { open: '++W4', close: '++', className: 'gel-hlband-chip gel-aero-white' },
            { open: '++FG4', close: '++', className: 'gel-hlband-chip gel-aero-fog' },
            { open: '++SL4', close: '++', className: 'gel-hlband-chip gel-aero-slate' },
            { open: '++BK4', close: '++', className: 'gel-hlband-chip gel-aero-black' },
            { open: '++R5', close: '++', className: 'gel-hlrule-chip gel-aero-red' },
            { open: '++O5', close: '++', className: 'gel-hlrule-chip gel-aero-orange' },
            { open: '++GL5', close: '++', className: 'gel-hlrule-chip gel-aero-gold' },
            { open: '++Y5', close: '++', className: 'gel-hlrule-chip gel-aero-yellow' },
            { open: '++L5', close: '++', className: 'gel-hlrule-chip gel-aero-lime' },
            { open: '++G5', close: '++', className: 'gel-hlrule-chip gel-aero-green' },
            { open: '++TU5', close: '++', className: 'gel-hlrule-chip gel-aero-turquoise' },
            { open: '++T5', close: '++', className: 'gel-hlrule-chip gel-aero-teal' },
            { open: '++C5', close: '++', className: 'gel-hlrule-chip gel-aero-cyan' },
            { open: '++B5', close: '++', className: 'gel-hlrule-chip gel-aero-blue' },
            { open: '++PR5', close: '++', className: 'gel-hlrule-chip gel-aero-purple' },
            { open: '++PK5', close: '++', className: 'gel-hlrule-chip gel-aero-pink' },
            { open: '++W5', close: '++', className: 'gel-hlrule-chip gel-aero-white' },
            { open: '++FG5', close: '++', className: 'gel-hlrule-chip gel-aero-fog' },
            { open: '++SL5', close: '++', className: 'gel-hlrule-chip gel-aero-slate' },
            { open: '++BK5', close: '++', className: 'gel-hlrule-chip gel-aero-black' },
            { open: '++R6', close: '++', className: 'gel-hlbrush-chip gel-aero-red' },
            { open: '++O6', close: '++', className: 'gel-hlbrush-chip gel-aero-orange' },
            { open: '++GL6', close: '++', className: 'gel-hlbrush-chip gel-aero-gold' },
            { open: '++Y6', close: '++', className: 'gel-hlbrush-chip gel-aero-yellow' },
            { open: '++L6', close: '++', className: 'gel-hlbrush-chip gel-aero-lime' },
            { open: '++G6', close: '++', className: 'gel-hlbrush-chip gel-aero-green' },
            { open: '++TU6', close: '++', className: 'gel-hlbrush-chip gel-aero-turquoise' },
            { open: '++T6', close: '++', className: 'gel-hlbrush-chip gel-aero-teal' },
            { open: '++C6', close: '++', className: 'gel-hlbrush-chip gel-aero-cyan' },
            { open: '++B6', close: '++', className: 'gel-hlbrush-chip gel-aero-blue' },
            { open: '++PR6', close: '++', className: 'gel-hlbrush-chip gel-aero-purple' },
            { open: '++PK6', close: '++', className: 'gel-hlbrush-chip gel-aero-pink' },
            { open: '++W6', close: '++', className: 'gel-hlbrush-chip gel-aero-white' },
            { open: '++FG6', close: '++', className: 'gel-hlbrush-chip gel-aero-fog' },
            { open: '++SL6', close: '++', className: 'gel-hlbrush-chip gel-aero-slate' },
            { open: '++BK6', close: '++', className: 'gel-hlbrush-chip gel-aero-black' },
            { open: '++R7', close: '++', className: 'gel-hlneon-chip gel-aero-red' },
            { open: '++O7', close: '++', className: 'gel-hlneon-chip gel-aero-orange' },
            { open: '++GL7', close: '++', className: 'gel-hlneon-chip gel-aero-gold' },
            { open: '++Y7', close: '++', className: 'gel-hlneon-chip gel-aero-yellow' },
            { open: '++L7', close: '++', className: 'gel-hlneon-chip gel-aero-lime' },
            { open: '++G7', close: '++', className: 'gel-hlneon-chip gel-aero-green' },
            { open: '++TU7', close: '++', className: 'gel-hlneon-chip gel-aero-turquoise' },
            { open: '++T7', close: '++', className: 'gel-hlneon-chip gel-aero-teal' },
            { open: '++C7', close: '++', className: 'gel-hlneon-chip gel-aero-cyan' },
            { open: '++B7', close: '++', className: 'gel-hlneon-chip gel-aero-blue' },
            { open: '++PR7', close: '++', className: 'gel-hlneon-chip gel-aero-purple' },
            { open: '++PK7', close: '++', className: 'gel-hlneon-chip gel-aero-pink' },
            { open: '++W7', close: '++', className: 'gel-hlneon-chip gel-aero-white' },
            { open: '++FG7', close: '++', className: 'gel-hlneon-chip gel-aero-fog' },
            { open: '++SL7', close: '++', className: 'gel-hlneon-chip gel-aero-slate' },
            { open: '++BK7', close: '++', className: 'gel-hlneon-chip gel-aero-black' },
            { open: '++R8', close: '++', className: 'gel-hlpencil-chip gel-aero-red' },
            { open: '++O8', close: '++', className: 'gel-hlpencil-chip gel-aero-orange' },
            { open: '++GL8', close: '++', className: 'gel-hlpencil-chip gel-aero-gold' },
            { open: '++Y8', close: '++', className: 'gel-hlpencil-chip gel-aero-yellow' },
            { open: '++L8', close: '++', className: 'gel-hlpencil-chip gel-aero-lime' },
            { open: '++G8', close: '++', className: 'gel-hlpencil-chip gel-aero-green' },
            { open: '++TU8', close: '++', className: 'gel-hlpencil-chip gel-aero-turquoise' },
            { open: '++T8', close: '++', className: 'gel-hlpencil-chip gel-aero-teal' },
            { open: '++C8', close: '++', className: 'gel-hlpencil-chip gel-aero-cyan' },
            { open: '++B8', close: '++', className: 'gel-hlpencil-chip gel-aero-blue' },
            { open: '++PR8', close: '++', className: 'gel-hlpencil-chip gel-aero-purple' },
            { open: '++PK8', close: '++', className: 'gel-hlpencil-chip gel-aero-pink' },
            { open: '++W8', close: '++', className: 'gel-hlpencil-chip gel-aero-white' },
            { open: '++FG8', close: '++', className: 'gel-hlpencil-chip gel-aero-fog' },
            { open: '++SL8', close: '++', className: 'gel-hlpencil-chip gel-aero-slate' },
            { open: '++BK8', close: '++', className: 'gel-hlpencil-chip gel-aero-black' },
            { open: '++R9', close: '++', className: 'gel-hltorn-chip gel-aero-red' },
            { open: '++O9', close: '++', className: 'gel-hltorn-chip gel-aero-orange' },
            { open: '++GL9', close: '++', className: 'gel-hltorn-chip gel-aero-gold' },
            { open: '++Y9', close: '++', className: 'gel-hltorn-chip gel-aero-yellow' },
            { open: '++L9', close: '++', className: 'gel-hltorn-chip gel-aero-lime' },
            { open: '++G9', close: '++', className: 'gel-hltorn-chip gel-aero-green' },
            { open: '++TU9', close: '++', className: 'gel-hltorn-chip gel-aero-turquoise' },
            { open: '++T9', close: '++', className: 'gel-hltorn-chip gel-aero-teal' },
            { open: '++C9', close: '++', className: 'gel-hltorn-chip gel-aero-cyan' },
            { open: '++B9', close: '++', className: 'gel-hltorn-chip gel-aero-blue' },
            { open: '++PR9', close: '++', className: 'gel-hltorn-chip gel-aero-purple' },
            { open: '++PK9', close: '++', className: 'gel-hltorn-chip gel-aero-pink' },
            { open: '++W9', close: '++', className: 'gel-hltorn-chip gel-aero-white' },
            { open: '++FG9', close: '++', className: 'gel-hltorn-chip gel-aero-fog' },
            { open: '++SL9', close: '++', className: 'gel-hltorn-chip gel-aero-slate' },
            { open: '++BK9', close: '++', className: 'gel-hltorn-chip gel-aero-black' },
            { open: '++R0', close: '++', className: 'gel-hlspot-chip gel-aero-red' },
            { open: '++O0', close: '++', className: 'gel-hlspot-chip gel-aero-orange' },
            { open: '++GL0', close: '++', className: 'gel-hlspot-chip gel-aero-gold' },
            { open: '++Y0', close: '++', className: 'gel-hlspot-chip gel-aero-yellow' },
            { open: '++L0', close: '++', className: 'gel-hlspot-chip gel-aero-lime' },
            { open: '++G0', close: '++', className: 'gel-hlspot-chip gel-aero-green' },
            { open: '++TU0', close: '++', className: 'gel-hlspot-chip gel-aero-turquoise' },
            { open: '++T0', close: '++', className: 'gel-hlspot-chip gel-aero-teal' },
            { open: '++C0', close: '++', className: 'gel-hlspot-chip gel-aero-cyan' },
            { open: '++B0', close: '++', className: 'gel-hlspot-chip gel-aero-blue' },
            { open: '++PR0', close: '++', className: 'gel-hlspot-chip gel-aero-purple' },
            { open: '++PK0', close: '++', className: 'gel-hlspot-chip gel-aero-pink' },
            { open: '++W0', close: '++', className: 'gel-hlspot-chip gel-aero-white' },
            { open: '++FG0', close: '++', className: 'gel-hlspot-chip gel-aero-fog' },
            { open: '++SL0', close: '++', className: 'gel-hlspot-chip gel-aero-slate' },
            { open: '++BK0', close: '++', className: 'gel-hlspot-chip gel-aero-black' },
            { open: '++R==', close: '++', className: 'gel-hlsel-chip gel-aero-red' },
            { open: '++O==', close: '++', className: 'gel-hlsel-chip gel-aero-orange' },
            { open: '++GL==', close: '++', className: 'gel-hlsel-chip gel-aero-gold' },
            { open: '++Y==', close: '++', className: 'gel-hlsel-chip gel-aero-yellow' },
            { open: '++L==', close: '++', className: 'gel-hlsel-chip gel-aero-lime' },
            { open: '++G==', close: '++', className: 'gel-hlsel-chip gel-aero-green' },
            { open: '++TU==', close: '++', className: 'gel-hlsel-chip gel-aero-turquoise' },
            { open: '++T==', close: '++', className: 'gel-hlsel-chip gel-aero-teal' },
            { open: '++C==', close: '++', className: 'gel-hlsel-chip gel-aero-cyan' },
            { open: '++B==', close: '++', className: 'gel-hlsel-chip gel-aero-blue' },
            { open: '++PR==', close: '++', className: 'gel-hlsel-chip gel-aero-purple' },
            { open: '++PK==', close: '++', className: 'gel-hlsel-chip gel-aero-pink' },
            { open: '++W==', close: '++', className: 'gel-hlsel-chip gel-aero-white' },
            { open: '++FG==', close: '++', className: 'gel-hlsel-chip gel-aero-fog' },
            { open: '++SL==', close: '++', className: 'gel-hlsel-chip gel-aero-slate' },
            { open: '++BK==', close: '++', className: 'gel-hlsel-chip gel-aero-black' },
            { open: '++R~~', close: '++', className: 'gel-hlstrike-chip gel-aero-red' },
            { open: '++O~~', close: '++', className: 'gel-hlstrike-chip gel-aero-orange' },
            { open: '++GL~~', close: '++', className: 'gel-hlstrike-chip gel-aero-gold' },
            { open: '++Y~~', close: '++', className: 'gel-hlstrike-chip gel-aero-yellow' },
            { open: '++L~~', close: '++', className: 'gel-hlstrike-chip gel-aero-lime' },
            { open: '++G~~', close: '++', className: 'gel-hlstrike-chip gel-aero-green' },
            { open: '++TU~~', close: '++', className: 'gel-hlstrike-chip gel-aero-turquoise' },
            { open: '++T~~', close: '++', className: 'gel-hlstrike-chip gel-aero-teal' },
            { open: '++C~~', close: '++', className: 'gel-hlstrike-chip gel-aero-cyan' },
            { open: '++B~~', close: '++', className: 'gel-hlstrike-chip gel-aero-blue' },
            { open: '++PR~~', close: '++', className: 'gel-hlstrike-chip gel-aero-purple' },
            { open: '++PK~~', close: '++', className: 'gel-hlstrike-chip gel-aero-pink' },
            { open: '++W~~', close: '++', className: 'gel-hlstrike-chip gel-aero-white' },
            { open: '++FG~~', close: '++', className: 'gel-hlstrike-chip gel-aero-fog' },
            { open: '++SL~~', close: '++', className: 'gel-hlstrike-chip gel-aero-slate' },
            { open: '++BK~~', close: '++', className: 'gel-hlstrike-chip gel-aero-black' },
            { open: '++R^^', close: '++', className: 'gel-hldots-chip gel-aero-red' },
            { open: '++O^^', close: '++', className: 'gel-hldots-chip gel-aero-orange' },
            { open: '++GL^^', close: '++', className: 'gel-hldots-chip gel-aero-gold' },
            { open: '++Y^^', close: '++', className: 'gel-hldots-chip gel-aero-yellow' },
            { open: '++L^^', close: '++', className: 'gel-hldots-chip gel-aero-lime' },
            { open: '++G^^', close: '++', className: 'gel-hldots-chip gel-aero-green' },
            { open: '++TU^^', close: '++', className: 'gel-hldots-chip gel-aero-turquoise' },
            { open: '++T^^', close: '++', className: 'gel-hldots-chip gel-aero-teal' },
            { open: '++C^^', close: '++', className: 'gel-hldots-chip gel-aero-cyan' },
            { open: '++B^^', close: '++', className: 'gel-hldots-chip gel-aero-blue' },
            { open: '++PR^^', close: '++', className: 'gel-hldots-chip gel-aero-purple' },
            { open: '++PK^^', close: '++', className: 'gel-hldots-chip gel-aero-pink' },
            { open: '++W^^', close: '++', className: 'gel-hldots-chip gel-aero-white' },
            { open: '++FG^^', close: '++', className: 'gel-hldots-chip gel-aero-fog' },
            { open: '++SL^^', close: '++', className: 'gel-hldots-chip gel-aero-slate' },
            { open: '++BK^^', close: '++', className: 'gel-hldots-chip gel-aero-black' },
            { open: '++R!!', close: '++', className: 'gel-hlfade-chip gel-aero-red' },
            { open: '++O!!', close: '++', className: 'gel-hlfade-chip gel-aero-orange' },
            { open: '++GL!!', close: '++', className: 'gel-hlfade-chip gel-aero-gold' },
            { open: '++Y!!', close: '++', className: 'gel-hlfade-chip gel-aero-yellow' },
            { open: '++L!!', close: '++', className: 'gel-hlfade-chip gel-aero-lime' },
            { open: '++G!!', close: '++', className: 'gel-hlfade-chip gel-aero-green' },
            { open: '++TU!!', close: '++', className: 'gel-hlfade-chip gel-aero-turquoise' },
            { open: '++T!!', close: '++', className: 'gel-hlfade-chip gel-aero-teal' },
            { open: '++C!!', close: '++', className: 'gel-hlfade-chip gel-aero-cyan' },
            { open: '++B!!', close: '++', className: 'gel-hlfade-chip gel-aero-blue' },
            { open: '++PR!!', close: '++', className: 'gel-hlfade-chip gel-aero-purple' },
            { open: '++PK!!', close: '++', className: 'gel-hlfade-chip gel-aero-pink' },
            { open: '++W!!', close: '++', className: 'gel-hlfade-chip gel-aero-white' },
            { open: '++FG!!', close: '++', className: 'gel-hlfade-chip gel-aero-fog' },
            { open: '++SL!!', close: '++', className: 'gel-hlfade-chip gel-aero-slate' },
            { open: '++BK!!', close: '++', className: 'gel-hlfade-chip gel-aero-black' },
            { open: '++R%%', close: '++', className: 'gel-hlchalk-chip gel-aero-red' },
            { open: '++O%%', close: '++', className: 'gel-hlchalk-chip gel-aero-orange' },
            { open: '++GL%%', close: '++', className: 'gel-hlchalk-chip gel-aero-gold' },
            { open: '++Y%%', close: '++', className: 'gel-hlchalk-chip gel-aero-yellow' },
            { open: '++L%%', close: '++', className: 'gel-hlchalk-chip gel-aero-lime' },
            { open: '++G%%', close: '++', className: 'gel-hlchalk-chip gel-aero-green' },
            { open: '++TU%%', close: '++', className: 'gel-hlchalk-chip gel-aero-turquoise' },
            { open: '++T%%', close: '++', className: 'gel-hlchalk-chip gel-aero-teal' },
            { open: '++C%%', close: '++', className: 'gel-hlchalk-chip gel-aero-cyan' },
            { open: '++B%%', close: '++', className: 'gel-hlchalk-chip gel-aero-blue' },
            { open: '++PR%%', close: '++', className: 'gel-hlchalk-chip gel-aero-purple' },
            { open: '++PK%%', close: '++', className: 'gel-hlchalk-chip gel-aero-pink' },
            { open: '++W%%', close: '++', className: 'gel-hlchalk-chip gel-aero-white' },
            { open: '++FG%%', close: '++', className: 'gel-hlchalk-chip gel-aero-fog' },
            { open: '++SL%%', close: '++', className: 'gel-hlchalk-chip gel-aero-slate' },
            { open: '++BK%%', close: '++', className: 'gel-hlchalk-chip gel-aero-black' },
            // Gel highlights, the Annotator's first three tools, in its 13 colors: #R#text## highlights,
            // #R#text#_ is the gel underline and #R#text#~ the gel strike (checked before the #R#chip# ones)!
            ...[['R', 'red'], ['O', 'orange'], ['GL', 'gold'], ['Y', 'yellow'], ['L', 'lime'], ['G', 'green'], ['TU', 'turquoise'],
                ['T', 'teal'], ['C', 'cyan'], ['B', 'blue'], ['PR', 'purple'], ['PK', 'pink'], ['SL', 'slate']].flatMap(([k, c]) => [
                { open: '#' + k + '#', close: '##', tagName: 'mark', className: 'an-hl an-hl-' + c },
                { open: '#' + k + '#', close: '#_', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-ul' },
                { open: '#' + k + '#', close: '#~', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-st' },
                { open: '#' + k + '#', close: '#=', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-bx' },
                { open: '#' + k + '#', close: '#]', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-cb' },
                { open: '#' + k + '#', close: '#[', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-br' },
                { open: '#' + k + '#', close: '#>', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-gu' },
                { open: '#' + k + '#', close: '#[[', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-db' },
                { open: '#' + k + '#', close: '#-', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-sl' },
                { open: '#' + k + '(', close: ')', tagName: 'mark', className: 'an-hl an-hl-' + c + ' an-s-ink' },
                // every other Annotate style by name: #R.halo(text), #B.neon(text), #Y.marker(text)...
                ...[["marker"," an-s-mk"],["glow"," an-s-gl"],["lasso"," an-s-ls"],["halo"," an-s-ha"],["spotlight"," an-s-gf"],["accent"," an-s-ga"],["bubble"," an-s-gb"],["dusk"," an-s-dk"],["prism"," an-s-pr"],["complement"," an-s-cm"],["ticket"," an-s-tk"],["neon"," an-s-nn"],["stamp"," an-s-sm"],["washi"," an-s-tp"],["checker"," an-s-ck"],["halftone"," an-s-ht"],["aurora"," an-s-au"],["mild"," an-s-ml"],["wrap"," an-s-gw"],["belt"," an-s-bt"],["bucket"," an-s-bk"],["torpedo"," an-s-tr"],["bottle"," an-s-bo"],["packet"," an-s-pk"],["capsule"," an-s-cs"],["frost"," an-s-fr"],["pixel"," an-s-px"],["flag"," an-s-fl"],["gem"," an-s-gm"],["half"," an-s-hf"],["sweep"," an-s-sw"],["pop"," an-s-po"],["tick"," an-s-tc"],["hatch"," an-s-hc"],["grid"," an-s-gr"],["dashbox"," an-s-dx"],["stitch"," an-s-sh"],["squiggle"," an-s-sq"],["double"," an-s-dl"],["spot"," an-s-sp"],["leaf"," an-s-lf"],["underbar"," an-s-ub"],["overbar"," an-s-ob"],["zigzag"," an-s-zz"],["dotted"," an-s-dt"],["sunken"," an-s-sk"],["glass"," an-s-gs"],["pinstripe"," an-s-pn"],["band"," an-s-bn"],["misprint"," an-s-mp"],["ring"," an-s-rg"],["dashline"," an-s-dn"],["weave"," an-s-wv"],["todo"," an-s-td"],["question"," an-s-qn"],["idea"," an-s-id"],["warning"," an-s-wn"],["source"," an-s-sn"],["done"," an-s-dd"],["important"," an-s-ip"],["note"," an-s-nt"],["grain"," an-s-gn"],["linen"," an-s-ln"],["crosshatch"," an-s-xh"],["fade"," an-s-fd"],["speckle"," an-s-sx"],["corrugated"," an-s-cg"],["terrazzo"," an-s-tz"],["pastel"," an-s-pt"],["electric"," an-s-el"],["hipen"," an-s-hp"],["vintage"," an-s-vt"],["midnight"," an-s-mn"],["circle"," an-s-ci"],["scribble"," an-s-sb"],["doubleunder"," an-s-du"],["bracketspan"," an-s-bs"],["pill"," an-s-pl"],["slant"," an-s-sv"],["chisel"," an-s-ch"],["fatmarker"," an-s-fm"],["drybrush"," an-s-dr"],["crayon"," an-s-cr"],["watercolor"," an-s-wc"],["pencil"," an-s-pc"],["chalk"," an-s-cl"],["felt"," an-s-ft"],["lacquer"," an-s-lq"],["papercut"," an-s-pp"]].map(([name, cls]) => ({ open: '#' + k + '.' + name + '(', close: ')', tagName: 'mark', className: 'an-hl an-hl-' + c + cls })),
            ]),
            { open: '=Y=',  close: '=Y=',  className: 'gel-orb gel-y' },
            { open: '=R=',  close: '=R=',  className: 'gel-orb gel-r' },
            { open: '=G=',  close: '=G=',  className: 'gel-orb gel-g' },
            { open: '=C=',  close: '=C=',  className: 'gel-orb gel-c' },
            { open: '=B=',  close: '=B=',  className: 'gel-orb gel-b' },
            { open: '=V=',  close: '=V=',  className: 'gel-orb gel-v' },
            { open: '=P=',  close: '=P=',  className: 'gel-orb gel-p' },
            { open: '=O=',  close: '=O=',  className: 'gel-orb gel-o' },
            { open: '=MG=', close: '=MG=', className: 'gel-orb gel-mg' },
            { open: '=LM=', close: '=LM=', className: 'gel-orb gel-lm' },
            { open: '=AQ=', close: '=AQ=', className: 'gel-orb gel-aq' },
            { open: '=SL=', close: '=SL=', className: 'gel-orb gel-sl' },
            { open: ';RU;', close: ';RU;', className: 'gel-stone gel-st-ru' },
            { open: ';CN;', close: ';CN;', className: 'gel-stone gel-st-cn' },
            { open: ';AM;', close: ';AM;', className: 'gel-stone gel-st-am' },
            { open: ';CT;', close: ';CT;', className: 'gel-stone gel-st-ct' },
            { open: ';PD;', close: ';PD;', className: 'gel-stone gel-st-pd' },
            { open: ';EM;', close: ';EM;', className: 'gel-stone gel-st-em' },
            { open: ';JD;', close: ';JD;', className: 'gel-stone gel-st-jd' },
            { open: ';TQ;', close: ';TQ;', className: 'gel-stone gel-st-tq' },
            { open: ';TZ;', close: ';TZ;', className: 'gel-stone gel-st-tz' },
            { open: ';SP;', close: ';SP;', className: 'gel-stone gel-st-sp' },
            { open: ';LP;', close: ';LP;', className: 'gel-stone gel-st-lp' },
            { open: ';AT;', close: ';AT;', className: 'gel-stone gel-st-at' },
            { open: ';RQ;', close: ';RQ;', className: 'gel-stone gel-st-rq' },
            { open: ';OX;', close: ';OX;', className: 'gel-stone gel-st-ox' },
            
            { open: '&&',    close: '&&',    className: 'spark-text' },
            { open: '&',     close: '&',     className: 'sparklet-text', hug: true },
            { open: '*sp(',  close: ')',     className: 'kd-spoiler' },
            { open: '~CPR~', close: '~CPR~', className: 'mkt-cp-red' },
            { open: '~CPO~', close: '~CPO~', className: 'mkt-cp-orange' },
            { open: '~CPA~', close: '~CPA~', className: 'mkt-cp-amber' },
            { open: '~CPY~', close: '~CPY~', className: 'mkt-cp-yellow' },
            { open: '~CPL~', close: '~CPL~', className: 'mkt-cp-lime' },
            { open: '~CPG~', close: '~CPG~', className: 'mkt-cp-green' },
            { open: '~CPE~', close: '~CPE~', className: 'mkt-cp-emerald' },
            { open: '~CPT~', close: '~CPT~', className: 'mkt-cp-teal' },
            { open: '~CPC~', close: '~CPC~', className: 'mkt-cp-cyan' },
            { open: '~CPS~', close: '~CPS~', className: 'mkt-cp-sky' },
            { open: '~CPB~', close: '~CPB~', className: 'mkt-cp-blue' },
            { open: '~CPI~', close: '~CPI~', className: 'mkt-cp-indigo' },
            { open: '~CPV~', close: '~CPV~', className: 'mkt-cp-violet' },
            { open: '~CPF~', close: '~CPF~', className: 'mkt-cp-fuchsia' },
            { open: '~CPP~', close: '~CPP~', className: 'mkt-cp-pink' },
            { open: '~CPQ~', close: '~CPQ~', className: 'mkt-cp-slate' },
            
            { open: '~G~', close: '~G~', className: 'gel-green-flash' },
            { open: '~U~', close: '~U~', className: 'liquid-underline' },
            { open: '~B~', close: '~B~', className: 'glossy-border-badge' },
            { open: '~S~', close: '~S~', className: 'cyber-glow-spark' },
            { open: '~L~',  close: '~L~',  className: 'liquid-text-glow' },
            { open: '~M~',  close: '~M~',  className: 'reflected-text-block', isMirror: true },
            { open: '~E~',  close: '~E~',  className: 'embossed-glass-text' },
            { open: '~W~',  close: '~W~',  className: 'kinetic-wave-text', isWave: true },
            
            { open: '`',    close: '`',    tagName: 'code' },
            { open: '**',   close: '**',   tagName: 'strong' },
            { open: '*',    close: '*',    tagName: 'em', isItalic: true },
            
            // Tag Chips: !#R#text# (a Bubble Chip cousin shaped like a luggage tag, in the 16 Bubble Chip colors; !#A# is the old aqua, now cyan)
            { open: '!#R#', close: '#', className: 'aero-tag-chip tag-chip-r' },
            { open: '!#O#', close: '#', className: 'aero-tag-chip tag-chip-o' },
            { open: '!#GL#', close: '#', className: 'aero-tag-chip tag-chip-gl' },
            { open: '!#Y#', close: '#', className: 'aero-tag-chip tag-chip-y' },
            { open: '!#L#', close: '#', className: 'aero-tag-chip tag-chip-l' },
            { open: '!#G#', close: '#', className: 'aero-tag-chip tag-chip-g' },
            { open: '!#TU#', close: '#', className: 'aero-tag-chip tag-chip-tu' },
            { open: '!#T#', close: '#', className: 'aero-tag-chip tag-chip-t' },
            { open: '!#C#', close: '#', className: 'aero-tag-chip tag-chip-c' },
            { open: '!#B#', close: '#', className: 'aero-tag-chip tag-chip-b' },
            { open: '!#PR#', close: '#', className: 'aero-tag-chip tag-chip-pr' },
            { open: '!#PK#', close: '#', className: 'aero-tag-chip tag-chip-pk' },
            { open: '!#W#', close: '#', className: 'aero-tag-chip tag-chip-w' },
            { open: '!#FG#', close: '#', className: 'aero-tag-chip tag-chip-fg' },
            { open: '!#SL#', close: '#', className: 'aero-tag-chip tag-chip-sl' },
            { open: '!#BK#', close: '#', className: 'aero-tag-chip tag-chip-bk' },
            { open: '!#A#', close: '#', className: 'aero-tag-chip tag-chip-a' },

            { open: '#C#', close: '#', className: 'gel-bubble-chip gel-chip-cyan' },
            { open: '#O#', close: '#', className: 'gel-bubble-chip gel-chip-orange' },
            { open: '#G#', close: '#', className: 'gel-bubble-chip gel-chip-green' },
            { open: '#R#', close: '#', className: 'gel-bubble-chip gel-chip-red' },
            { open: '#PR#', close: '#', className: 'gel-bubble-chip gel-chip-purple' },
            { open: '#PK#', close: '#', className: 'gel-bubble-chip gel-chip-pink' },
            { open: '#Y#', close: '#', className: 'gel-bubble-chip gel-chip-yellow' },
            { open: '#B#', close: '#', className: 'gel-bubble-chip gel-chip-blue' },
            { open: '#L#', close: '#', className: 'gel-bubble-chip gel-chip-lime' },
            { open: '#T#', close: '#', className: 'gel-bubble-chip gel-chip-teal' },
            { open: '#GL#', close: '#', className: 'gel-bubble-chip gel-chip-gold' },
            { open: '#SL#', close: '#', className: 'gel-bubble-chip gel-chip-slate' },
            { open: '#W#', close: '#', className: 'gel-bubble-chip gel-chip-white' },
            { open: '#BK#', close: '#', className: 'gel-bubble-chip gel-chip-black' },
            { open: '#FG#', close: '#', className: 'gel-bubble-chip gel-chip-fog' },
            { open: '#TU#', close: '#', className: 'gel-bubble-chip gel-chip-turquoise' },
            // Gel Tabs: #^R^text^ (another Bubble Chip cousin, same 16 colors!)
            { open: '#^R^', close: '^', className: 'gel-tab-chip gel-tab-red' },
            { open: '#^O^', close: '^', className: 'gel-tab-chip gel-tab-orange' },
            { open: '#^GL^', close: '^', className: 'gel-tab-chip gel-tab-gold' },
            { open: '#^Y^', close: '^', className: 'gel-tab-chip gel-tab-yellow' },
            { open: '#^L^', close: '^', className: 'gel-tab-chip gel-tab-lime' },
            { open: '#^G^', close: '^', className: 'gel-tab-chip gel-tab-green' },
            { open: '#^TU^', close: '^', className: 'gel-tab-chip gel-tab-turquoise' },
            { open: '#^T^', close: '^', className: 'gel-tab-chip gel-tab-teal' },
            { open: '#^C^', close: '^', className: 'gel-tab-chip gel-tab-cyan' },
            { open: '#^B^', close: '^', className: 'gel-tab-chip gel-tab-blue' },
            { open: '#^PR^', close: '^', className: 'gel-tab-chip gel-tab-purple' },
            { open: '#^PK^', close: '^', className: 'gel-tab-chip gel-tab-pink' },
            { open: '#^W^', close: '^', className: 'gel-tab-chip gel-tab-white' },
            { open: '#^FG^', close: '^', className: 'gel-tab-chip gel-tab-fog' },
            { open: '#^SL^', close: '^', className: 'gel-tab-chip gel-tab-slate' },
            { open: '#^BK^', close: '^', className: 'gel-tab-chip gel-tab-black' },
            // Gel Drops: #+R+text+ (another Bubble Chip cousin, same 16 colors!)
            { open: '#+R+', close: '+', className: 'gel-drop-chip gel-drop-red' },
            { open: '#+O+', close: '+', className: 'gel-drop-chip gel-drop-orange' },
            { open: '#+GL+', close: '+', className: 'gel-drop-chip gel-drop-gold' },
            { open: '#+Y+', close: '+', className: 'gel-drop-chip gel-drop-yellow' },
            { open: '#+L+', close: '+', className: 'gel-drop-chip gel-drop-lime' },
            { open: '#+G+', close: '+', className: 'gel-drop-chip gel-drop-green' },
            { open: '#+TU+', close: '+', className: 'gel-drop-chip gel-drop-turquoise' },
            { open: '#+T+', close: '+', className: 'gel-drop-chip gel-drop-teal' },
            { open: '#+C+', close: '+', className: 'gel-drop-chip gel-drop-cyan' },
            { open: '#+B+', close: '+', className: 'gel-drop-chip gel-drop-blue' },
            { open: '#+PR+', close: '+', className: 'gel-drop-chip gel-drop-purple' },
            { open: '#+PK+', close: '+', className: 'gel-drop-chip gel-drop-pink' },
            { open: '#+W+', close: '+', className: 'gel-drop-chip gel-drop-white' },
            { open: '#+FG+', close: '+', className: 'gel-drop-chip gel-drop-fog' },
            { open: '#+SL+', close: '+', className: 'gel-drop-chip gel-drop-slate' },
            { open: '#+BK+', close: '+', className: 'gel-drop-chip gel-drop-black' },
            // Gel Splits: #:R:text: (another Bubble Chip cousin, same 16 colors!)
            { open: '#:R:', close: ':', className: 'gel-split-chip gel-split-red' },
            { open: '#:O:', close: ':', className: 'gel-split-chip gel-split-orange' },
            { open: '#:GL:', close: ':', className: 'gel-split-chip gel-split-gold' },
            { open: '#:Y:', close: ':', className: 'gel-split-chip gel-split-yellow' },
            { open: '#:L:', close: ':', className: 'gel-split-chip gel-split-lime' },
            { open: '#:G:', close: ':', className: 'gel-split-chip gel-split-green' },
            { open: '#:TU:', close: ':', className: 'gel-split-chip gel-split-turquoise' },
            { open: '#:T:', close: ':', className: 'gel-split-chip gel-split-teal' },
            { open: '#:C:', close: ':', className: 'gel-split-chip gel-split-cyan' },
            { open: '#:B:', close: ':', className: 'gel-split-chip gel-split-blue' },
            { open: '#:PR:', close: ':', className: 'gel-split-chip gel-split-purple' },
            { open: '#:PK:', close: ':', className: 'gel-split-chip gel-split-pink' },
            { open: '#:W:', close: ':', className: 'gel-split-chip gel-split-white' },
            { open: '#:FG:', close: ':', className: 'gel-split-chip gel-split-fog' },
            { open: '#:SL:', close: ':', className: 'gel-split-chip gel-split-slate' },
            { open: '#:BK:', close: ':', className: 'gel-split-chip gel-split-black' },
            // Gel Lenses: #;R;text; (another Bubble Chip cousin, same 16 colors!)
            { open: '#;R;', close: ';', className: 'gel-lens-chip gel-lens-red' },
            { open: '#;O;', close: ';', className: 'gel-lens-chip gel-lens-orange' },
            { open: '#;GL;', close: ';', className: 'gel-lens-chip gel-lens-gold' },
            { open: '#;Y;', close: ';', className: 'gel-lens-chip gel-lens-yellow' },
            { open: '#;L;', close: ';', className: 'gel-lens-chip gel-lens-lime' },
            { open: '#;G;', close: ';', className: 'gel-lens-chip gel-lens-green' },
            { open: '#;TU;', close: ';', className: 'gel-lens-chip gel-lens-turquoise' },
            { open: '#;T;', close: ';', className: 'gel-lens-chip gel-lens-teal' },
            { open: '#;C;', close: ';', className: 'gel-lens-chip gel-lens-cyan' },
            { open: '#;B;', close: ';', className: 'gel-lens-chip gel-lens-blue' },
            { open: '#;PR;', close: ';', className: 'gel-lens-chip gel-lens-purple' },
            { open: '#;PK;', close: ';', className: 'gel-lens-chip gel-lens-pink' },
            { open: '#;W;', close: ';', className: 'gel-lens-chip gel-lens-white' },
            { open: '#;FG;', close: ';', className: 'gel-lens-chip gel-lens-fog' },
            { open: '#;SL;', close: ';', className: 'gel-lens-chip gel-lens-slate' },
            { open: '#;BK;', close: ';', className: 'gel-lens-chip gel-lens-black' },
            { open: '#/R/', close: '/', className: 'jelly-chip jelly-red' },
            { open: '#/O/', close: '/', className: 'jelly-chip jelly-orange' },
            { open: '#/GL/', close: '/', className: 'jelly-chip jelly-gold' },
            { open: '#/Y/', close: '/', className: 'jelly-chip jelly-yellow' },
            { open: '#/L/', close: '/', className: 'jelly-chip jelly-lime' },
            { open: '#/G/', close: '/', className: 'jelly-chip jelly-green' },
            { open: '#/TU/', close: '/', className: 'jelly-chip jelly-turquoise' },
            { open: '#/T/', close: '/', className: 'jelly-chip jelly-teal' },
            { open: '#/C/', close: '/', className: 'jelly-chip jelly-cyan' },
            { open: '#/B/', close: '/', className: 'jelly-chip jelly-blue' },
            { open: '#/PR/', close: '/', className: 'jelly-chip jelly-purple' },
            { open: '#/PK/', close: '/', className: 'jelly-chip jelly-pink' },
            { open: '#/W/', close: '/', className: 'jelly-chip jelly-white' },
            { open: '#/FG/', close: '/', className: 'jelly-chip jelly-fog' },
            { open: '#/SL/', close: '/', className: 'jelly-chip jelly-slate' },
            { open: '#/BK/', close: '/', className: 'jelly-chip jelly-black' },
            { open: '#/R=', close: '=', className: 'gel-jbean-chip jx-red' },
            { open: '#/O=', close: '=', className: 'gel-jbean-chip jx-orange' },
            { open: '#/GL=', close: '=', className: 'gel-jbean-chip jx-gold' },
            { open: '#/Y=', close: '=', className: 'gel-jbean-chip jx-yellow' },
            { open: '#/L=', close: '=', className: 'gel-jbean-chip jx-lime' },
            { open: '#/G=', close: '=', className: 'gel-jbean-chip jx-green' },
            { open: '#/TU=', close: '=', className: 'gel-jbean-chip jx-turquoise' },
            { open: '#/T=', close: '=', className: 'gel-jbean-chip jx-teal' },
            { open: '#/C=', close: '=', className: 'gel-jbean-chip jx-cyan' },
            { open: '#/B=', close: '=', className: 'gel-jbean-chip jx-blue' },
            { open: '#/PR=', close: '=', className: 'gel-jbean-chip jx-purple' },
            { open: '#/PK=', close: '=', className: 'gel-jbean-chip jx-pink' },
            { open: '#/W=', close: '=', className: 'gel-jbean-chip jx-white' },
            { open: '#/FG=', close: '=', className: 'gel-jbean-chip jx-fog' },
            { open: '#/SL=', close: '=', className: 'gel-jbean-chip jx-slate' },
            { open: '#/BK=', close: '=', className: 'gel-jbean-chip jx-black' },
            { open: '#/R~', close: '~', className: 'gel-gummy-chip jx-red' },
            { open: '#/O~', close: '~', className: 'gel-gummy-chip jx-orange' },
            { open: '#/GL~', close: '~', className: 'gel-gummy-chip jx-gold' },
            { open: '#/Y~', close: '~', className: 'gel-gummy-chip jx-yellow' },
            { open: '#/L~', close: '~', className: 'gel-gummy-chip jx-lime' },
            { open: '#/G~', close: '~', className: 'gel-gummy-chip jx-green' },
            { open: '#/TU~', close: '~', className: 'gel-gummy-chip jx-turquoise' },
            { open: '#/T~', close: '~', className: 'gel-gummy-chip jx-teal' },
            { open: '#/C~', close: '~', className: 'gel-gummy-chip jx-cyan' },
            { open: '#/B~', close: '~', className: 'gel-gummy-chip jx-blue' },
            { open: '#/PR~', close: '~', className: 'gel-gummy-chip jx-purple' },
            { open: '#/PK~', close: '~', className: 'gel-gummy-chip jx-pink' },
            { open: '#/W~', close: '~', className: 'gel-gummy-chip jx-white' },
            { open: '#/FG~', close: '~', className: 'gel-gummy-chip jx-fog' },
            { open: '#/SL~', close: '~', className: 'gel-gummy-chip jx-slate' },
            { open: '#/BK~', close: '~', className: 'gel-gummy-chip jx-black' },
            { open: '#/R+', close: '+', className: 'gel-jlayer-chip jx-red' },
            { open: '#/O+', close: '+', className: 'gel-jlayer-chip jx-orange' },
            { open: '#/GL+', close: '+', className: 'gel-jlayer-chip jx-gold' },
            { open: '#/Y+', close: '+', className: 'gel-jlayer-chip jx-yellow' },
            { open: '#/L+', close: '+', className: 'gel-jlayer-chip jx-lime' },
            { open: '#/G+', close: '+', className: 'gel-jlayer-chip jx-green' },
            { open: '#/TU+', close: '+', className: 'gel-jlayer-chip jx-turquoise' },
            { open: '#/T+', close: '+', className: 'gel-jlayer-chip jx-teal' },
            { open: '#/C+', close: '+', className: 'gel-jlayer-chip jx-cyan' },
            { open: '#/B+', close: '+', className: 'gel-jlayer-chip jx-blue' },
            { open: '#/PR+', close: '+', className: 'gel-jlayer-chip jx-purple' },
            { open: '#/PK+', close: '+', className: 'gel-jlayer-chip jx-pink' },
            { open: '#/W+', close: '+', className: 'gel-jlayer-chip jx-white' },
            { open: '#/FG+', close: '+', className: 'gel-jlayer-chip jx-fog' },
            { open: '#/SL+', close: '+', className: 'gel-jlayer-chip jx-slate' },
            { open: '#/BK+', close: '+', className: 'gel-jlayer-chip jx-black' },
            { open: '#/R^', close: '^', className: 'gel-jcube-chip jx-red' },
            { open: '#/O^', close: '^', className: 'gel-jcube-chip jx-orange' },
            { open: '#/GL^', close: '^', className: 'gel-jcube-chip jx-gold' },
            { open: '#/Y^', close: '^', className: 'gel-jcube-chip jx-yellow' },
            { open: '#/L^', close: '^', className: 'gel-jcube-chip jx-lime' },
            { open: '#/G^', close: '^', className: 'gel-jcube-chip jx-green' },
            { open: '#/TU^', close: '^', className: 'gel-jcube-chip jx-turquoise' },
            { open: '#/T^', close: '^', className: 'gel-jcube-chip jx-teal' },
            { open: '#/C^', close: '^', className: 'gel-jcube-chip jx-cyan' },
            { open: '#/B^', close: '^', className: 'gel-jcube-chip jx-blue' },
            { open: '#/PR^', close: '^', className: 'gel-jcube-chip jx-purple' },
            { open: '#/PK^', close: '^', className: 'gel-jcube-chip jx-pink' },
            { open: '#/W^', close: '^', className: 'gel-jcube-chip jx-white' },
            { open: '#/FG^', close: '^', className: 'gel-jcube-chip jx-fog' },
            { open: '#/SL^', close: '^', className: 'gel-jcube-chip jx-slate' },
            { open: '#/BK^', close: '^', className: 'gel-jcube-chip jx-black' },
            { open: '#/R%', close: '%', className: 'gel-jfruit-chip jx-red' },
            { open: '#/O%', close: '%', className: 'gel-jfruit-chip jx-orange' },
            { open: '#/GL%', close: '%', className: 'gel-jfruit-chip jx-gold' },
            { open: '#/Y%', close: '%', className: 'gel-jfruit-chip jx-yellow' },
            { open: '#/L%', close: '%', className: 'gel-jfruit-chip jx-lime' },
            { open: '#/G%', close: '%', className: 'gel-jfruit-chip jx-green' },
            { open: '#/TU%', close: '%', className: 'gel-jfruit-chip jx-turquoise' },
            { open: '#/T%', close: '%', className: 'gel-jfruit-chip jx-teal' },
            { open: '#/C%', close: '%', className: 'gel-jfruit-chip jx-cyan' },
            { open: '#/B%', close: '%', className: 'gel-jfruit-chip jx-blue' },
            { open: '#/PR%', close: '%', className: 'gel-jfruit-chip jx-purple' },
            { open: '#/PK%', close: '%', className: 'gel-jfruit-chip jx-pink' },
            { open: '#/W%', close: '%', className: 'gel-jfruit-chip jx-white' },
            { open: '#/FG%', close: '%', className: 'gel-jfruit-chip jx-fog' },
            { open: '#/SL%', close: '%', className: 'gel-jfruit-chip jx-slate' },
            { open: '#/BK%', close: '%', className: 'gel-jfruit-chip jx-black' },
            { open: '#/R!', close: '!', className: 'gel-jdrop-chip jx-red' },
            { open: '#/O!', close: '!', className: 'gel-jdrop-chip jx-orange' },
            { open: '#/GL!', close: '!', className: 'gel-jdrop-chip jx-gold' },
            { open: '#/Y!', close: '!', className: 'gel-jdrop-chip jx-yellow' },
            { open: '#/L!', close: '!', className: 'gel-jdrop-chip jx-lime' },
            { open: '#/G!', close: '!', className: 'gel-jdrop-chip jx-green' },
            { open: '#/TU!', close: '!', className: 'gel-jdrop-chip jx-turquoise' },
            { open: '#/T!', close: '!', className: 'gel-jdrop-chip jx-teal' },
            { open: '#/C!', close: '!', className: 'gel-jdrop-chip jx-cyan' },
            { open: '#/B!', close: '!', className: 'gel-jdrop-chip jx-blue' },
            { open: '#/PR!', close: '!', className: 'gel-jdrop-chip jx-purple' },
            { open: '#/PK!', close: '!', className: 'gel-jdrop-chip jx-pink' },
            { open: '#/W!', close: '!', className: 'gel-jdrop-chip jx-white' },
            { open: '#/FG!', close: '!', className: 'gel-jdrop-chip jx-fog' },
            { open: '#/SL!', close: '!', className: 'gel-jdrop-chip jx-slate' },
            { open: '#/BK!', close: '!', className: 'gel-jdrop-chip jx-black' },
            { open: '#/R?', close: '?', className: 'gel-jswirl-chip jx-red' },
            { open: '#/O?', close: '?', className: 'gel-jswirl-chip jx-orange' },
            { open: '#/GL?', close: '?', className: 'gel-jswirl-chip jx-gold' },
            { open: '#/Y?', close: '?', className: 'gel-jswirl-chip jx-yellow' },
            { open: '#/L?', close: '?', className: 'gel-jswirl-chip jx-lime' },
            { open: '#/G?', close: '?', className: 'gel-jswirl-chip jx-green' },
            { open: '#/TU?', close: '?', className: 'gel-jswirl-chip jx-turquoise' },
            { open: '#/T?', close: '?', className: 'gel-jswirl-chip jx-teal' },
            { open: '#/C?', close: '?', className: 'gel-jswirl-chip jx-cyan' },
            { open: '#/B?', close: '?', className: 'gel-jswirl-chip jx-blue' },
            { open: '#/PR?', close: '?', className: 'gel-jswirl-chip jx-purple' },
            { open: '#/PK?', close: '?', className: 'gel-jswirl-chip jx-pink' },
            { open: '#/W?', close: '?', className: 'gel-jswirl-chip jx-white' },
            { open: '#/FG?', close: '?', className: 'gel-jswirl-chip jx-fog' },
            { open: '#/SL?', close: '?', className: 'gel-jswirl-chip jx-slate' },
            { open: '#/BK?', close: '?', className: 'gel-jswirl-chip jx-black' },
            { open: '#/R#', close: '#', className: 'gel-jtart-chip jx-red' },
            { open: '#/O#', close: '#', className: 'gel-jtart-chip jx-orange' },
            { open: '#/GL#', close: '#', className: 'gel-jtart-chip jx-gold' },
            { open: '#/Y#', close: '#', className: 'gel-jtart-chip jx-yellow' },
            { open: '#/L#', close: '#', className: 'gel-jtart-chip jx-lime' },
            { open: '#/G#', close: '#', className: 'gel-jtart-chip jx-green' },
            { open: '#/TU#', close: '#', className: 'gel-jtart-chip jx-turquoise' },
            { open: '#/T#', close: '#', className: 'gel-jtart-chip jx-teal' },
            { open: '#/C#', close: '#', className: 'gel-jtart-chip jx-cyan' },
            { open: '#/B#', close: '#', className: 'gel-jtart-chip jx-blue' },
            { open: '#/PR#', close: '#', className: 'gel-jtart-chip jx-purple' },
            { open: '#/PK#', close: '#', className: 'gel-jtart-chip jx-pink' },
            { open: '#/W#', close: '#', className: 'gel-jtart-chip jx-white' },
            { open: '#/FG#', close: '#', className: 'gel-jtart-chip jx-fog' },
            { open: '#/SL#', close: '#', className: 'gel-jtart-chip jx-slate' },
            { open: '#/BK#', close: '#', className: 'gel-jtart-chip jx-black' },
            { open: '#/R-', close: '-', className: 'gel-jwobble-chip jx-red' },
            { open: '#/O-', close: '-', className: 'gel-jwobble-chip jx-orange' },
            { open: '#/GL-', close: '-', className: 'gel-jwobble-chip jx-gold' },
            { open: '#/Y-', close: '-', className: 'gel-jwobble-chip jx-yellow' },
            { open: '#/L-', close: '-', className: 'gel-jwobble-chip jx-lime' },
            { open: '#/G-', close: '-', className: 'gel-jwobble-chip jx-green' },
            { open: '#/TU-', close: '-', className: 'gel-jwobble-chip jx-turquoise' },
            { open: '#/T-', close: '-', className: 'gel-jwobble-chip jx-teal' },
            { open: '#/C-', close: '-', className: 'gel-jwobble-chip jx-cyan' },
            { open: '#/B-', close: '-', className: 'gel-jwobble-chip jx-blue' },
            { open: '#/PR-', close: '-', className: 'gel-jwobble-chip jx-purple' },
            { open: '#/PK-', close: '-', className: 'gel-jwobble-chip jx-pink' },
            { open: '#/W-', close: '-', className: 'gel-jwobble-chip jx-white' },
            { open: '#/FG-', close: '-', className: 'gel-jwobble-chip jx-fog' },
            { open: '#/SL-', close: '-', className: 'gel-jwobble-chip jx-slate' },
            { open: '#/BK-', close: '-', className: 'gel-jwobble-chip jx-black' },
            { open: '#/R.', close: '.', className: 'gel-jglit-chip jx-red' },
            { open: '#/O.', close: '.', className: 'gel-jglit-chip jx-orange' },
            { open: '#/GL.', close: '.', className: 'gel-jglit-chip jx-gold' },
            { open: '#/Y.', close: '.', className: 'gel-jglit-chip jx-yellow' },
            { open: '#/L.', close: '.', className: 'gel-jglit-chip jx-lime' },
            { open: '#/G.', close: '.', className: 'gel-jglit-chip jx-green' },
            { open: '#/TU.', close: '.', className: 'gel-jglit-chip jx-turquoise' },
            { open: '#/T.', close: '.', className: 'gel-jglit-chip jx-teal' },
            { open: '#/C.', close: '.', className: 'gel-jglit-chip jx-cyan' },
            { open: '#/B.', close: '.', className: 'gel-jglit-chip jx-blue' },
            { open: '#/PR.', close: '.', className: 'gel-jglit-chip jx-purple' },
            { open: '#/PK.', close: '.', className: 'gel-jglit-chip jx-pink' },
            { open: '#/W.', close: '.', className: 'gel-jglit-chip jx-white' },
            { open: '#/FG.', close: '.', className: 'gel-jglit-chip jx-fog' },
            { open: '#/SL.', close: '.', className: 'gel-jglit-chip jx-slate' },
            { open: '#/BK.', close: '.', className: 'gel-jglit-chip jx-black' },
            { open: '#/R*', close: '*', className: 'gel-jstar-chip jx-red' },
            { open: '#/O*', close: '*', className: 'gel-jstar-chip jx-orange' },
            { open: '#/GL*', close: '*', className: 'gel-jstar-chip jx-gold' },
            { open: '#/Y*', close: '*', className: 'gel-jstar-chip jx-yellow' },
            { open: '#/L*', close: '*', className: 'gel-jstar-chip jx-lime' },
            { open: '#/G*', close: '*', className: 'gel-jstar-chip jx-green' },
            { open: '#/TU*', close: '*', className: 'gel-jstar-chip jx-turquoise' },
            { open: '#/T*', close: '*', className: 'gel-jstar-chip jx-teal' },
            { open: '#/C*', close: '*', className: 'gel-jstar-chip jx-cyan' },
            { open: '#/B*', close: '*', className: 'gel-jstar-chip jx-blue' },
            { open: '#/PR*', close: '*', className: 'gel-jstar-chip jx-purple' },
            { open: '#/PK*', close: '*', className: 'gel-jstar-chip jx-pink' },
            { open: '#/W*', close: '*', className: 'gel-jstar-chip jx-white' },
            { open: '#/FG*', close: '*', className: 'gel-jstar-chip jx-fog' },
            { open: '#/SL*', close: '*', className: 'gel-jstar-chip jx-slate' },
            { open: '#/BK*', close: '*', className: 'gel-jstar-chip jx-black' },
            { open: '#/R@', close: '@', className: 'gel-jegg-chip jx-red' },
            { open: '#/O@', close: '@', className: 'gel-jegg-chip jx-orange' },
            { open: '#/GL@', close: '@', className: 'gel-jegg-chip jx-gold' },
            { open: '#/Y@', close: '@', className: 'gel-jegg-chip jx-yellow' },
            { open: '#/L@', close: '@', className: 'gel-jegg-chip jx-lime' },
            { open: '#/G@', close: '@', className: 'gel-jegg-chip jx-green' },
            { open: '#/TU@', close: '@', className: 'gel-jegg-chip jx-turquoise' },
            { open: '#/T@', close: '@', className: 'gel-jegg-chip jx-teal' },
            { open: '#/C@', close: '@', className: 'gel-jegg-chip jx-cyan' },
            { open: '#/B@', close: '@', className: 'gel-jegg-chip jx-blue' },
            { open: '#/PR@', close: '@', className: 'gel-jegg-chip jx-purple' },
            { open: '#/PK@', close: '@', className: 'gel-jegg-chip jx-pink' },
            { open: '#/W@', close: '@', className: 'gel-jegg-chip jx-white' },
            { open: '#/FG@', close: '@', className: 'gel-jegg-chip jx-fog' },
            { open: '#/SL@', close: '@', className: 'gel-jegg-chip jx-slate' },
            { open: '#/BK@', close: '@', className: 'gel-jegg-chip jx-black' },
            { open: '#/R&', close: '&', className: 'gel-jworm-chip jx-red' },
            { open: '#/O&', close: '&', className: 'gel-jworm-chip jx-orange' },
            { open: '#/GL&', close: '&', className: 'gel-jworm-chip jx-gold' },
            { open: '#/Y&', close: '&', className: 'gel-jworm-chip jx-yellow' },
            { open: '#/L&', close: '&', className: 'gel-jworm-chip jx-lime' },
            { open: '#/G&', close: '&', className: 'gel-jworm-chip jx-green' },
            { open: '#/TU&', close: '&', className: 'gel-jworm-chip jx-turquoise' },
            { open: '#/T&', close: '&', className: 'gel-jworm-chip jx-teal' },
            { open: '#/C&', close: '&', className: 'gel-jworm-chip jx-cyan' },
            { open: '#/B&', close: '&', className: 'gel-jworm-chip jx-blue' },
            { open: '#/PR&', close: '&', className: 'gel-jworm-chip jx-purple' },
            { open: '#/PK&', close: '&', className: 'gel-jworm-chip jx-pink' },
            { open: '#/W&', close: '&', className: 'gel-jworm-chip jx-white' },
            { open: '#/FG&', close: '&', className: 'gel-jworm-chip jx-fog' },
            { open: '#/SL&', close: '&', className: 'gel-jworm-chip jx-slate' },
            { open: '#/BK&', close: '&', className: 'gel-jworm-chip jx-black' },
            { open: '#/R$', close: '$', className: 'gel-jcitrus-chip jx-red' },
            { open: '#/O$', close: '$', className: 'gel-jcitrus-chip jx-orange' },
            { open: '#/GL$', close: '$', className: 'gel-jcitrus-chip jx-gold' },
            { open: '#/Y$', close: '$', className: 'gel-jcitrus-chip jx-yellow' },
            { open: '#/L$', close: '$', className: 'gel-jcitrus-chip jx-lime' },
            { open: '#/G$', close: '$', className: 'gel-jcitrus-chip jx-green' },
            { open: '#/TU$', close: '$', className: 'gel-jcitrus-chip jx-turquoise' },
            { open: '#/T$', close: '$', className: 'gel-jcitrus-chip jx-teal' },
            { open: '#/C$', close: '$', className: 'gel-jcitrus-chip jx-cyan' },
            { open: '#/B$', close: '$', className: 'gel-jcitrus-chip jx-blue' },
            { open: '#/PR$', close: '$', className: 'gel-jcitrus-chip jx-purple' },
            { open: '#/PK$', close: '$', className: 'gel-jcitrus-chip jx-pink' },
            { open: '#/W$', close: '$', className: 'gel-jcitrus-chip jx-white' },
            { open: '#/FG$', close: '$', className: 'gel-jcitrus-chip jx-fog' },
            { open: '#/SL$', close: '$', className: 'gel-jcitrus-chip jx-slate' },
            { open: '#/BK$', close: '$', className: 'gel-jcitrus-chip jx-black' },
            { open: '#/R|', close: '|', className: 'gel-jstripe-chip jx-red' },
            { open: '#/O|', close: '|', className: 'gel-jstripe-chip jx-orange' },
            { open: '#/GL|', close: '|', className: 'gel-jstripe-chip jx-gold' },
            { open: '#/Y|', close: '|', className: 'gel-jstripe-chip jx-yellow' },
            { open: '#/L|', close: '|', className: 'gel-jstripe-chip jx-lime' },
            { open: '#/G|', close: '|', className: 'gel-jstripe-chip jx-green' },
            { open: '#/TU|', close: '|', className: 'gel-jstripe-chip jx-turquoise' },
            { open: '#/T|', close: '|', className: 'gel-jstripe-chip jx-teal' },
            { open: '#/C|', close: '|', className: 'gel-jstripe-chip jx-cyan' },
            { open: '#/B|', close: '|', className: 'gel-jstripe-chip jx-blue' },
            { open: '#/PR|', close: '|', className: 'gel-jstripe-chip jx-purple' },
            { open: '#/PK|', close: '|', className: 'gel-jstripe-chip jx-pink' },
            { open: '#/W|', close: '|', className: 'gel-jstripe-chip jx-white' },
            { open: '#/FG|', close: '|', className: 'gel-jstripe-chip jx-fog' },
            { open: '#/SL|', close: '|', className: 'gel-jstripe-chip jx-slate' },
            { open: '#/BK|', close: '|', className: 'gel-jstripe-chip jx-black' },
            { open: '#/R<', close: '<', className: 'gel-jheart-chip jx-red' },
            { open: '#/O<', close: '<', className: 'gel-jheart-chip jx-orange' },
            { open: '#/GL<', close: '<', className: 'gel-jheart-chip jx-gold' },
            { open: '#/Y<', close: '<', className: 'gel-jheart-chip jx-yellow' },
            { open: '#/L<', close: '<', className: 'gel-jheart-chip jx-lime' },
            { open: '#/G<', close: '<', className: 'gel-jheart-chip jx-green' },
            { open: '#/TU<', close: '<', className: 'gel-jheart-chip jx-turquoise' },
            { open: '#/T<', close: '<', className: 'gel-jheart-chip jx-teal' },
            { open: '#/C<', close: '<', className: 'gel-jheart-chip jx-cyan' },
            { open: '#/B<', close: '<', className: 'gel-jheart-chip jx-blue' },
            { open: '#/PR<', close: '<', className: 'gel-jheart-chip jx-purple' },
            { open: '#/PK<', close: '<', className: 'gel-jheart-chip jx-pink' },
            { open: '#/W<', close: '<', className: 'gel-jheart-chip jx-white' },
            { open: '#/FG<', close: '<', className: 'gel-jheart-chip jx-fog' },
            { open: '#/SL<', close: '<', className: 'gel-jheart-chip jx-slate' },
            { open: '#/BK<', close: '<', className: 'gel-jheart-chip jx-black' },
            { open: '#/R>', close: '>', className: 'gel-jpill-chip jx-red' },
            { open: '#/O>', close: '>', className: 'gel-jpill-chip jx-orange' },
            { open: '#/GL>', close: '>', className: 'gel-jpill-chip jx-gold' },
            { open: '#/Y>', close: '>', className: 'gel-jpill-chip jx-yellow' },
            { open: '#/L>', close: '>', className: 'gel-jpill-chip jx-lime' },
            { open: '#/G>', close: '>', className: 'gel-jpill-chip jx-green' },
            { open: '#/TU>', close: '>', className: 'gel-jpill-chip jx-turquoise' },
            { open: '#/T>', close: '>', className: 'gel-jpill-chip jx-teal' },
            { open: '#/C>', close: '>', className: 'gel-jpill-chip jx-cyan' },
            { open: '#/B>', close: '>', className: 'gel-jpill-chip jx-blue' },
            { open: '#/PR>', close: '>', className: 'gel-jpill-chip jx-purple' },
            { open: '#/PK>', close: '>', className: 'gel-jpill-chip jx-pink' },
            { open: '#/W>', close: '>', className: 'gel-jpill-chip jx-white' },
            { open: '#/FG>', close: '>', className: 'gel-jpill-chip jx-fog' },
            { open: '#/SL>', close: '>', className: 'gel-jpill-chip jx-slate' },
            { open: '#/BK>', close: '>', className: 'gel-jpill-chip jx-black' },
            { open: '#/R_', close: '_', className: 'gel-jboba-chip jx-red' },
            { open: '#/O_', close: '_', className: 'gel-jboba-chip jx-orange' },
            { open: '#/GL_', close: '_', className: 'gel-jboba-chip jx-gold' },
            { open: '#/Y_', close: '_', className: 'gel-jboba-chip jx-yellow' },
            { open: '#/L_', close: '_', className: 'gel-jboba-chip jx-lime' },
            { open: '#/G_', close: '_', className: 'gel-jboba-chip jx-green' },
            { open: '#/TU_', close: '_', className: 'gel-jboba-chip jx-turquoise' },
            { open: '#/T_', close: '_', className: 'gel-jboba-chip jx-teal' },
            { open: '#/C_', close: '_', className: 'gel-jboba-chip jx-cyan' },
            { open: '#/B_', close: '_', className: 'gel-jboba-chip jx-blue' },
            { open: '#/PR_', close: '_', className: 'gel-jboba-chip jx-purple' },
            { open: '#/PK_', close: '_', className: 'gel-jboba-chip jx-pink' },
            { open: '#/W_', close: '_', className: 'gel-jboba-chip jx-white' },
            { open: '#/FG_', close: '_', className: 'gel-jboba-chip jx-fog' },
            { open: '#/SL_', close: '_', className: 'gel-jboba-chip jx-slate' },
            { open: '#/BK_', close: '_', className: 'gel-jboba-chip jx-black' },
            { open: '#/R[', close: '[', className: 'gel-jmold-chip jx-red' },
            { open: '#/O[', close: '[', className: 'gel-jmold-chip jx-orange' },
            { open: '#/GL[', close: '[', className: 'gel-jmold-chip jx-gold' },
            { open: '#/Y[', close: '[', className: 'gel-jmold-chip jx-yellow' },
            { open: '#/L[', close: '[', className: 'gel-jmold-chip jx-lime' },
            { open: '#/G[', close: '[', className: 'gel-jmold-chip jx-green' },
            { open: '#/TU[', close: '[', className: 'gel-jmold-chip jx-turquoise' },
            { open: '#/T[', close: '[', className: 'gel-jmold-chip jx-teal' },
            { open: '#/C[', close: '[', className: 'gel-jmold-chip jx-cyan' },
            { open: '#/B[', close: '[', className: 'gel-jmold-chip jx-blue' },
            { open: '#/PR[', close: '[', className: 'gel-jmold-chip jx-purple' },
            { open: '#/PK[', close: '[', className: 'gel-jmold-chip jx-pink' },
            { open: '#/W[', close: '[', className: 'gel-jmold-chip jx-white' },
            { open: '#/FG[', close: '[', className: 'gel-jmold-chip jx-fog' },
            { open: '#/SL[', close: '[', className: 'gel-jmold-chip jx-slate' },
            { open: '#/BK[', close: '[', className: 'gel-jmold-chip jx-black' },
            { open: '#/R]', close: ']', className: 'gel-jsplat-chip jx-red' },
            { open: '#/O]', close: ']', className: 'gel-jsplat-chip jx-orange' },
            { open: '#/GL]', close: ']', className: 'gel-jsplat-chip jx-gold' },
            { open: '#/Y]', close: ']', className: 'gel-jsplat-chip jx-yellow' },
            { open: '#/L]', close: ']', className: 'gel-jsplat-chip jx-lime' },
            { open: '#/G]', close: ']', className: 'gel-jsplat-chip jx-green' },
            { open: '#/TU]', close: ']', className: 'gel-jsplat-chip jx-turquoise' },
            { open: '#/T]', close: ']', className: 'gel-jsplat-chip jx-teal' },
            { open: '#/C]', close: ']', className: 'gel-jsplat-chip jx-cyan' },
            { open: '#/B]', close: ']', className: 'gel-jsplat-chip jx-blue' },
            { open: '#/PR]', close: ']', className: 'gel-jsplat-chip jx-purple' },
            { open: '#/PK]', close: ']', className: 'gel-jsplat-chip jx-pink' },
            { open: '#/W]', close: ']', className: 'gel-jsplat-chip jx-white' },
            { open: '#/FG]', close: ']', className: 'gel-jsplat-chip jx-fog' },
            { open: '#/SL]', close: ']', className: 'gel-jsplat-chip jx-slate' },
            { open: '#/BK]', close: ']', className: 'gel-jsplat-chip jx-black' },
            { open: '#/R{', close: '{', className: 'gel-jfrost-chip jx-red' },
            { open: '#/O{', close: '{', className: 'gel-jfrost-chip jx-orange' },
            { open: '#/GL{', close: '{', className: 'gel-jfrost-chip jx-gold' },
            { open: '#/Y{', close: '{', className: 'gel-jfrost-chip jx-yellow' },
            { open: '#/L{', close: '{', className: 'gel-jfrost-chip jx-lime' },
            { open: '#/G{', close: '{', className: 'gel-jfrost-chip jx-green' },
            { open: '#/TU{', close: '{', className: 'gel-jfrost-chip jx-turquoise' },
            { open: '#/T{', close: '{', className: 'gel-jfrost-chip jx-teal' },
            { open: '#/C{', close: '{', className: 'gel-jfrost-chip jx-cyan' },
            { open: '#/B{', close: '{', className: 'gel-jfrost-chip jx-blue' },
            { open: '#/PR{', close: '{', className: 'gel-jfrost-chip jx-purple' },
            { open: '#/PK{', close: '{', className: 'gel-jfrost-chip jx-pink' },
            { open: '#/W{', close: '{', className: 'gel-jfrost-chip jx-white' },
            { open: '#/FG{', close: '{', className: 'gel-jfrost-chip jx-fog' },
            { open: '#/SL{', close: '{', className: 'gel-jfrost-chip jx-slate' },
            { open: '#/BK{', close: '{', className: 'gel-jfrost-chip jx-black' },
            { open: '#/R}', close: '}', className: 'gel-jice-chip jx-red' },
            { open: '#/O}', close: '}', className: 'gel-jice-chip jx-orange' },
            { open: '#/GL}', close: '}', className: 'gel-jice-chip jx-gold' },
            { open: '#/Y}', close: '}', className: 'gel-jice-chip jx-yellow' },
            { open: '#/L}', close: '}', className: 'gel-jice-chip jx-lime' },
            { open: '#/G}', close: '}', className: 'gel-jice-chip jx-green' },
            { open: '#/TU}', close: '}', className: 'gel-jice-chip jx-turquoise' },
            { open: '#/T}', close: '}', className: 'gel-jice-chip jx-teal' },
            { open: '#/C}', close: '}', className: 'gel-jice-chip jx-cyan' },
            { open: '#/B}', close: '}', className: 'gel-jice-chip jx-blue' },
            { open: '#/PR}', close: '}', className: 'gel-jice-chip jx-purple' },
            { open: '#/PK}', close: '}', className: 'gel-jice-chip jx-pink' },
            { open: '#/W}', close: '}', className: 'gel-jice-chip jx-white' },
            { open: '#/FG}', close: '}', className: 'gel-jice-chip jx-fog' },
            { open: '#/SL}', close: '}', className: 'gel-jice-chip jx-slate' },
            { open: '#/BK}', close: '}', className: 'gel-jice-chip jx-black' },
            { open: '#/R(', close: '(', className: 'gel-jglow-chip jx-red' },
            { open: '#/O(', close: '(', className: 'gel-jglow-chip jx-orange' },
            { open: '#/GL(', close: '(', className: 'gel-jglow-chip jx-gold' },
            { open: '#/Y(', close: '(', className: 'gel-jglow-chip jx-yellow' },
            { open: '#/L(', close: '(', className: 'gel-jglow-chip jx-lime' },
            { open: '#/G(', close: '(', className: 'gel-jglow-chip jx-green' },
            { open: '#/TU(', close: '(', className: 'gel-jglow-chip jx-turquoise' },
            { open: '#/T(', close: '(', className: 'gel-jglow-chip jx-teal' },
            { open: '#/C(', close: '(', className: 'gel-jglow-chip jx-cyan' },
            { open: '#/B(', close: '(', className: 'gel-jglow-chip jx-blue' },
            { open: '#/PR(', close: '(', className: 'gel-jglow-chip jx-purple' },
            { open: '#/PK(', close: '(', className: 'gel-jglow-chip jx-pink' },
            { open: '#/W(', close: '(', className: 'gel-jglow-chip jx-white' },
            { open: '#/FG(', close: '(', className: 'gel-jglow-chip jx-fog' },
            { open: '#/SL(', close: '(', className: 'gel-jglow-chip jx-slate' },
            { open: '#/BK(', close: '(', className: 'gel-jglow-chip jx-black' },
            { open: '#/R)', close: ')', className: 'gel-jmarble-chip jx-red' },
            { open: '#/O)', close: ')', className: 'gel-jmarble-chip jx-orange' },
            { open: '#/GL)', close: ')', className: 'gel-jmarble-chip jx-gold' },
            { open: '#/Y)', close: ')', className: 'gel-jmarble-chip jx-yellow' },
            { open: '#/L)', close: ')', className: 'gel-jmarble-chip jx-lime' },
            { open: '#/G)', close: ')', className: 'gel-jmarble-chip jx-green' },
            { open: '#/TU)', close: ')', className: 'gel-jmarble-chip jx-turquoise' },
            { open: '#/T)', close: ')', className: 'gel-jmarble-chip jx-teal' },
            { open: '#/C)', close: ')', className: 'gel-jmarble-chip jx-cyan' },
            { open: '#/B)', close: ')', className: 'gel-jmarble-chip jx-blue' },
            { open: '#/PR)', close: ')', className: 'gel-jmarble-chip jx-purple' },
            { open: '#/PK)', close: ')', className: 'gel-jmarble-chip jx-pink' },
            { open: '#/W)', close: ')', className: 'gel-jmarble-chip jx-white' },
            { open: '#/FG)', close: ')', className: 'gel-jmarble-chip jx-fog' },
            { open: '#/SL)', close: ')', className: 'gel-jmarble-chip jx-slate' },
            { open: '#/BK)', close: ')', className: 'gel-jmarble-chip jx-black' },
            { open: '#/R"', close: '"', className: 'gel-jdusk-chip jx-red' },
            { open: '#/O"', close: '"', className: 'gel-jdusk-chip jx-orange' },
            { open: '#/GL"', close: '"', className: 'gel-jdusk-chip jx-gold' },
            { open: '#/Y"', close: '"', className: 'gel-jdusk-chip jx-yellow' },
            { open: '#/L"', close: '"', className: 'gel-jdusk-chip jx-lime' },
            { open: '#/G"', close: '"', className: 'gel-jdusk-chip jx-green' },
            { open: '#/TU"', close: '"', className: 'gel-jdusk-chip jx-turquoise' },
            { open: '#/T"', close: '"', className: 'gel-jdusk-chip jx-teal' },
            { open: '#/C"', close: '"', className: 'gel-jdusk-chip jx-cyan' },
            { open: '#/B"', close: '"', className: 'gel-jdusk-chip jx-blue' },
            { open: '#/PR"', close: '"', className: 'gel-jdusk-chip jx-purple' },
            { open: '#/PK"', close: '"', className: 'gel-jdusk-chip jx-pink' },
            { open: '#/W"', close: '"', className: 'gel-jdusk-chip jx-white' },
            { open: '#/FG"', close: '"', className: 'gel-jdusk-chip jx-fog' },
            { open: '#/SL"', close: '"', className: 'gel-jdusk-chip jx-slate' },
            { open: '#/BK"', close: '"', className: 'gel-jdusk-chip jx-black' },
            { open: '#/R1', close: '1', className: 'gel-jdring-chip jx-red' },
            { open: '#/O1', close: '1', className: 'gel-jdring-chip jx-orange' },
            { open: '#/GL1', close: '1', className: 'gel-jdring-chip jx-gold' },
            { open: '#/Y1', close: '1', className: 'gel-jdring-chip jx-yellow' },
            { open: '#/L1', close: '1', className: 'gel-jdring-chip jx-lime' },
            { open: '#/G1', close: '1', className: 'gel-jdring-chip jx-green' },
            { open: '#/TU1', close: '1', className: 'gel-jdring-chip jx-turquoise' },
            { open: '#/T1', close: '1', className: 'gel-jdring-chip jx-teal' },
            { open: '#/C1', close: '1', className: 'gel-jdring-chip jx-cyan' },
            { open: '#/B1', close: '1', className: 'gel-jdring-chip jx-blue' },
            { open: '#/PR1', close: '1', className: 'gel-jdring-chip jx-purple' },
            { open: '#/PK1', close: '1', className: 'gel-jdring-chip jx-pink' },
            { open: '#/W1', close: '1', className: 'gel-jdring-chip jx-white' },
            { open: '#/FG1', close: '1', className: 'gel-jdring-chip jx-fog' },
            { open: '#/SL1', close: '1', className: 'gel-jdring-chip jx-slate' },
            { open: '#/BK1', close: '1', className: 'gel-jdring-chip jx-black' },
            { open: '#/R2', close: '2', className: 'gel-jdash-chip jx-red' },
            { open: '#/O2', close: '2', className: 'gel-jdash-chip jx-orange' },
            { open: '#/GL2', close: '2', className: 'gel-jdash-chip jx-gold' },
            { open: '#/Y2', close: '2', className: 'gel-jdash-chip jx-yellow' },
            { open: '#/L2', close: '2', className: 'gel-jdash-chip jx-lime' },
            { open: '#/G2', close: '2', className: 'gel-jdash-chip jx-green' },
            { open: '#/TU2', close: '2', className: 'gel-jdash-chip jx-turquoise' },
            { open: '#/T2', close: '2', className: 'gel-jdash-chip jx-teal' },
            { open: '#/C2', close: '2', className: 'gel-jdash-chip jx-cyan' },
            { open: '#/B2', close: '2', className: 'gel-jdash-chip jx-blue' },
            { open: '#/PR2', close: '2', className: 'gel-jdash-chip jx-purple' },
            { open: '#/PK2', close: '2', className: 'gel-jdash-chip jx-pink' },
            { open: '#/W2', close: '2', className: 'gel-jdash-chip jx-white' },
            { open: '#/FG2', close: '2', className: 'gel-jdash-chip jx-fog' },
            { open: '#/SL2', close: '2', className: 'gel-jdash-chip jx-slate' },
            { open: '#/BK2', close: '2', className: 'gel-jdash-chip jx-black' },
            { open: '#/R3', close: '3', className: 'gel-jdrip-chip jx-red' },
            { open: '#/O3', close: '3', className: 'gel-jdrip-chip jx-orange' },
            { open: '#/GL3', close: '3', className: 'gel-jdrip-chip jx-gold' },
            { open: '#/Y3', close: '3', className: 'gel-jdrip-chip jx-yellow' },
            { open: '#/L3', close: '3', className: 'gel-jdrip-chip jx-lime' },
            { open: '#/G3', close: '3', className: 'gel-jdrip-chip jx-green' },
            { open: '#/TU3', close: '3', className: 'gel-jdrip-chip jx-turquoise' },
            { open: '#/T3', close: '3', className: 'gel-jdrip-chip jx-teal' },
            { open: '#/C3', close: '3', className: 'gel-jdrip-chip jx-cyan' },
            { open: '#/B3', close: '3', className: 'gel-jdrip-chip jx-blue' },
            { open: '#/PR3', close: '3', className: 'gel-jdrip-chip jx-purple' },
            { open: '#/PK3', close: '3', className: 'gel-jdrip-chip jx-pink' },
            { open: '#/W3', close: '3', className: 'gel-jdrip-chip jx-white' },
            { open: '#/FG3', close: '3', className: 'gel-jdrip-chip jx-fog' },
            { open: '#/SL3', close: '3', className: 'gel-jdrip-chip jx-slate' },
            { open: '#/BK3', close: '3', className: 'gel-jdrip-chip jx-black' },
            { open: '#/R4', close: '4', className: 'gel-jbead-chip jx-red' },
            { open: '#/O4', close: '4', className: 'gel-jbead-chip jx-orange' },
            { open: '#/GL4', close: '4', className: 'gel-jbead-chip jx-gold' },
            { open: '#/Y4', close: '4', className: 'gel-jbead-chip jx-yellow' },
            { open: '#/L4', close: '4', className: 'gel-jbead-chip jx-lime' },
            { open: '#/G4', close: '4', className: 'gel-jbead-chip jx-green' },
            { open: '#/TU4', close: '4', className: 'gel-jbead-chip jx-turquoise' },
            { open: '#/T4', close: '4', className: 'gel-jbead-chip jx-teal' },
            { open: '#/C4', close: '4', className: 'gel-jbead-chip jx-cyan' },
            { open: '#/B4', close: '4', className: 'gel-jbead-chip jx-blue' },
            { open: '#/PR4', close: '4', className: 'gel-jbead-chip jx-purple' },
            { open: '#/PK4', close: '4', className: 'gel-jbead-chip jx-pink' },
            { open: '#/W4', close: '4', className: 'gel-jbead-chip jx-white' },
            { open: '#/FG4', close: '4', className: 'gel-jbead-chip jx-fog' },
            { open: '#/SL4', close: '4', className: 'gel-jbead-chip jx-slate' },
            { open: '#/BK4', close: '4', className: 'gel-jbead-chip jx-black' },
            { open: '#&R&', close: '&', className: 'gel-label-chip gel-label-red' },
            { open: '#&O&', close: '&', className: 'gel-label-chip gel-label-orange' },
            { open: '#&GL&', close: '&', className: 'gel-label-chip gel-label-gold' },
            { open: '#&Y&', close: '&', className: 'gel-label-chip gel-label-yellow' },
            { open: '#&L&', close: '&', className: 'gel-label-chip gel-label-lime' },
            { open: '#&G&', close: '&', className: 'gel-label-chip gel-label-green' },
            { open: '#&TU&', close: '&', className: 'gel-label-chip gel-label-turquoise' },
            { open: '#&T&', close: '&', className: 'gel-label-chip gel-label-teal' },
            { open: '#&C&', close: '&', className: 'gel-label-chip gel-label-cyan' },
            { open: '#&B&', close: '&', className: 'gel-label-chip gel-label-blue' },
            { open: '#&PR&', close: '&', className: 'gel-label-chip gel-label-purple' },
            { open: '#&PK&', close: '&', className: 'gel-label-chip gel-label-pink' },
            { open: '#&W&', close: '&', className: 'gel-label-chip gel-label-white' },
            { open: '#&FG&', close: '&', className: 'gel-label-chip gel-label-fog' },
            { open: '#&SL&', close: '&', className: 'gel-label-chip gel-label-slate' },
            { open: '#&BK&', close: '&', className: 'gel-label-chip gel-label-black' },
            { open: '#@R@', close: '@', className: 'gel-aqua-chip gel-aqua-red' },
            { open: '#@O@', close: '@', className: 'gel-aqua-chip gel-aqua-orange' },
            { open: '#@GL@', close: '@', className: 'gel-aqua-chip gel-aqua-gold' },
            { open: '#@Y@', close: '@', className: 'gel-aqua-chip gel-aqua-yellow' },
            { open: '#@L@', close: '@', className: 'gel-aqua-chip gel-aqua-lime' },
            { open: '#@G@', close: '@', className: 'gel-aqua-chip gel-aqua-green' },
            { open: '#@TU@', close: '@', className: 'gel-aqua-chip gel-aqua-turquoise' },
            { open: '#@T@', close: '@', className: 'gel-aqua-chip gel-aqua-teal' },
            { open: '#@C@', close: '@', className: 'gel-aqua-chip gel-aqua-cyan' },
            { open: '#@B@', close: '@', className: 'gel-aqua-chip gel-aqua-blue' },
            { open: '#@PR@', close: '@', className: 'gel-aqua-chip gel-aqua-purple' },
            { open: '#@PK@', close: '@', className: 'gel-aqua-chip gel-aqua-pink' },
            { open: '#@W@', close: '@', className: 'gel-aqua-chip gel-aqua-white' },
            { open: '#@FG@', close: '@', className: 'gel-aqua-chip gel-aqua-fog' },
            { open: '#@SL@', close: '@', className: 'gel-aqua-chip gel-aqua-slate' },
            { open: '#@BK@', close: '@', className: 'gel-aqua-chip gel-aqua-black' },
            { open: '%night.red(', close: ')', className: 'night-glass ng-c-red' }, { open: '%night.R(', close: ')', className: 'night-glass ng-c-red' },
            { open: '%night.orange(', close: ')', className: 'night-glass ng-c-orange' }, { open: '%night.O(', close: ')', className: 'night-glass ng-c-orange' },
            { open: '%night.amber(', close: ')', className: 'night-glass ng-c-amber' }, { open: '%night.A(', close: ')', className: 'night-glass ng-c-amber' },
            { open: '%night.gold(', close: ')', className: 'night-glass ng-c-gold' }, { open: '%night.Y(', close: ')', className: 'night-glass ng-c-gold' },
            { open: '%night.lime(', close: ')', className: 'night-glass ng-c-lime' }, { open: '%night.L(', close: ')', className: 'night-glass ng-c-lime' },
            { open: '%night.green(', close: ')', className: 'night-glass ng-c-green' }, { open: '%night.G(', close: ')', className: 'night-glass ng-c-green' },
            { open: '%night.turquoise(', close: ')', className: 'night-glass ng-c-turquoise' }, { open: '%night.T(', close: ')', className: 'night-glass ng-c-turquoise' },
            { open: '%night.cyan(', close: ')', className: 'night-glass ng-c-cyan' }, { open: '%night.C(', close: ')', className: 'night-glass ng-c-cyan' },
            { open: '%night.blue(', close: ')', className: 'night-glass ng-c-blue' }, { open: '%night.B(', close: ')', className: 'night-glass ng-c-blue' },
            { open: '%night.indigo(', close: ')', className: 'night-glass ng-c-indigo' }, { open: '%night.I(', close: ')', className: 'night-glass ng-c-indigo' },
            { open: '%night.purple(', close: ')', className: 'night-glass ng-c-purple' }, { open: '%night.P(', close: ')', className: 'night-glass ng-c-purple' },
            { open: '%night.pink(', close: ')', className: 'night-glass ng-c-pink' }, { open: '%night.PK(', close: ')', className: 'night-glass ng-c-pink' },
            { open: '%night.rose(', close: ')', className: 'night-glass ng-c-rose' }, { open: '%night.RO(', close: ')', className: 'night-glass ng-c-rose' },
            { open: '%night.white(', close: ')', className: 'night-glass ng-c-white' }, { open: '%night.W(', close: ')', className: 'night-glass ng-c-white' },
            { open: '%night.slate(', close: ')', className: 'night-glass ng-c-slate' }, { open: '%night.S(', close: ')', className: 'night-glass ng-c-slate' },
            { open: '%night.black(', close: ')', className: 'night-glass ng-c-black' }, { open: '%night.K(', close: ')', className: 'night-glass ng-c-black' }, { open: '%wash.red(', close: ')', className: 'hl-wash hlx-red' }, { open: '%wash.R(', close: ')', className: 'hl-wash hlx-red' }, { open: '%wash.orange(', close: ')', className: 'hl-wash hlx-orange' }, { open: '%wash.O(', close: ')', className: 'hl-wash hlx-orange' }, { open: '%wash.amber(', close: ')', className: 'hl-wash hlx-amber' }, { open: '%wash.A(', close: ')', className: 'hl-wash hlx-amber' }, { open: '%wash.gold(', close: ')', className: 'hl-wash hlx-gold' }, { open: '%wash.Y(', close: ')', className: 'hl-wash hlx-gold' }, { open: '%wash.lime(', close: ')', className: 'hl-wash hlx-lime' }, { open: '%wash.L(', close: ')', className: 'hl-wash hlx-lime' }, { open: '%wash.green(', close: ')', className: 'hl-wash hlx-green' }, { open: '%wash.G(', close: ')', className: 'hl-wash hlx-green' }, { open: '%wash.turquoise(', close: ')', className: 'hl-wash hlx-turquoise' }, { open: '%wash.T(', close: ')', className: 'hl-wash hlx-turquoise' }, { open: '%wash.cyan(', close: ')', className: 'hl-wash hlx-cyan' }, { open: '%wash.C(', close: ')', className: 'hl-wash hlx-cyan' }, { open: '%wash.blue(', close: ')', className: 'hl-wash hlx-blue' }, { open: '%wash.B(', close: ')', className: 'hl-wash hlx-blue' }, { open: '%wash.indigo(', close: ')', className: 'hl-wash hlx-indigo' }, { open: '%wash.I(', close: ')', className: 'hl-wash hlx-indigo' }, { open: '%wash.purple(', close: ')', className: 'hl-wash hlx-purple' }, { open: '%wash.P(', close: ')', className: 'hl-wash hlx-purple' }, { open: '%wash.pink(', close: ')', className: 'hl-wash hlx-pink' }, { open: '%wash.PK(', close: ')', className: 'hl-wash hlx-pink' }, { open: '%wash.rose(', close: ')', className: 'hl-wash hlx-rose' }, { open: '%wash.RO(', close: ')', className: 'hl-wash hlx-rose' }, { open: '%wash.white(', close: ')', className: 'hl-wash hlx-white' }, { open: '%wash.W(', close: ')', className: 'hl-wash hlx-white' }, { open: '%wash.slate(', close: ')', className: 'hl-wash hlx-slate' }, { open: '%wash.S(', close: ')', className: 'hl-wash hlx-slate' }, { open: '%wash.black(', close: ')', className: 'hl-wash hlx-black' }, { open: '%wash.K(', close: ')', className: 'hl-wash hlx-black' }, { open: '%spine.red(', close: ')', className: 'hl-spine hlx-red' }, { open: '%spine.R(', close: ')', className: 'hl-spine hlx-red' }, { open: '%spine.orange(', close: ')', className: 'hl-spine hlx-orange' }, { open: '%spine.O(', close: ')', className: 'hl-spine hlx-orange' }, { open: '%spine.amber(', close: ')', className: 'hl-spine hlx-amber' }, { open: '%spine.A(', close: ')', className: 'hl-spine hlx-amber' }, { open: '%spine.gold(', close: ')', className: 'hl-spine hlx-gold' }, { open: '%spine.Y(', close: ')', className: 'hl-spine hlx-gold' }, { open: '%spine.lime(', close: ')', className: 'hl-spine hlx-lime' }, { open: '%spine.L(', close: ')', className: 'hl-spine hlx-lime' }, { open: '%spine.green(', close: ')', className: 'hl-spine hlx-green' }, { open: '%spine.G(', close: ')', className: 'hl-spine hlx-green' }, { open: '%spine.turquoise(', close: ')', className: 'hl-spine hlx-turquoise' }, { open: '%spine.T(', close: ')', className: 'hl-spine hlx-turquoise' }, { open: '%spine.cyan(', close: ')', className: 'hl-spine hlx-cyan' }, { open: '%spine.C(', close: ')', className: 'hl-spine hlx-cyan' }, { open: '%spine.blue(', close: ')', className: 'hl-spine hlx-blue' }, { open: '%spine.B(', close: ')', className: 'hl-spine hlx-blue' }, { open: '%spine.indigo(', close: ')', className: 'hl-spine hlx-indigo' }, { open: '%spine.I(', close: ')', className: 'hl-spine hlx-indigo' }, { open: '%spine.purple(', close: ')', className: 'hl-spine hlx-purple' }, { open: '%spine.P(', close: ')', className: 'hl-spine hlx-purple' }, { open: '%spine.pink(', close: ')', className: 'hl-spine hlx-pink' }, { open: '%spine.PK(', close: ')', className: 'hl-spine hlx-pink' }, { open: '%spine.rose(', close: ')', className: 'hl-spine hlx-rose' }, { open: '%spine.RO(', close: ')', className: 'hl-spine hlx-rose' }, { open: '%spine.white(', close: ')', className: 'hl-spine hlx-white' }, { open: '%spine.W(', close: ')', className: 'hl-spine hlx-white' }, { open: '%spine.slate(', close: ')', className: 'hl-spine hlx-slate' }, { open: '%spine.S(', close: ')', className: 'hl-spine hlx-slate' }, { open: '%spine.black(', close: ')', className: 'hl-spine hlx-black' }, { open: '%spine.K(', close: ')', className: 'hl-spine hlx-black' }, { open: '%ledge.red(', close: ')', className: 'hl-ledge hlx-red' }, { open: '%ledge.R(', close: ')', className: 'hl-ledge hlx-red' }, { open: '%ledge.orange(', close: ')', className: 'hl-ledge hlx-orange' }, { open: '%ledge.O(', close: ')', className: 'hl-ledge hlx-orange' }, { open: '%ledge.amber(', close: ')', className: 'hl-ledge hlx-amber' }, { open: '%ledge.A(', close: ')', className: 'hl-ledge hlx-amber' }, { open: '%ledge.gold(', close: ')', className: 'hl-ledge hlx-gold' }, { open: '%ledge.Y(', close: ')', className: 'hl-ledge hlx-gold' }, { open: '%ledge.lime(', close: ')', className: 'hl-ledge hlx-lime' }, { open: '%ledge.L(', close: ')', className: 'hl-ledge hlx-lime' }, { open: '%ledge.green(', close: ')', className: 'hl-ledge hlx-green' }, { open: '%ledge.G(', close: ')', className: 'hl-ledge hlx-green' }, { open: '%ledge.turquoise(', close: ')', className: 'hl-ledge hlx-turquoise' }, { open: '%ledge.T(', close: ')', className: 'hl-ledge hlx-turquoise' }, { open: '%ledge.cyan(', close: ')', className: 'hl-ledge hlx-cyan' }, { open: '%ledge.C(', close: ')', className: 'hl-ledge hlx-cyan' }, { open: '%ledge.blue(', close: ')', className: 'hl-ledge hlx-blue' }, { open: '%ledge.B(', close: ')', className: 'hl-ledge hlx-blue' }, { open: '%ledge.indigo(', close: ')', className: 'hl-ledge hlx-indigo' }, { open: '%ledge.I(', close: ')', className: 'hl-ledge hlx-indigo' }, { open: '%ledge.purple(', close: ')', className: 'hl-ledge hlx-purple' }, { open: '%ledge.P(', close: ')', className: 'hl-ledge hlx-purple' }, { open: '%ledge.pink(', close: ')', className: 'hl-ledge hlx-pink' }, { open: '%ledge.PK(', close: ')', className: 'hl-ledge hlx-pink' }, { open: '%ledge.rose(', close: ')', className: 'hl-ledge hlx-rose' }, { open: '%ledge.RO(', close: ')', className: 'hl-ledge hlx-rose' }, { open: '%ledge.white(', close: ')', className: 'hl-ledge hlx-white' }, { open: '%ledge.W(', close: ')', className: 'hl-ledge hlx-white' }, { open: '%ledge.slate(', close: ')', className: 'hl-ledge hlx-slate' }, { open: '%ledge.S(', close: ')', className: 'hl-ledge hlx-slate' }, { open: '%ledge.black(', close: ')', className: 'hl-ledge hlx-black' }, { open: '%ledge.K(', close: ')', className: 'hl-ledge hlx-black' }, { open: '%rail.red(', close: ')', className: 'hl-rail hlx-red' }, { open: '%rail.R(', close: ')', className: 'hl-rail hlx-red' }, { open: '%rail.orange(', close: ')', className: 'hl-rail hlx-orange' }, { open: '%rail.O(', close: ')', className: 'hl-rail hlx-orange' }, { open: '%rail.amber(', close: ')', className: 'hl-rail hlx-amber' }, { open: '%rail.A(', close: ')', className: 'hl-rail hlx-amber' }, { open: '%rail.gold(', close: ')', className: 'hl-rail hlx-gold' }, { open: '%rail.Y(', close: ')', className: 'hl-rail hlx-gold' }, { open: '%rail.lime(', close: ')', className: 'hl-rail hlx-lime' }, { open: '%rail.L(', close: ')', className: 'hl-rail hlx-lime' }, { open: '%rail.green(', close: ')', className: 'hl-rail hlx-green' }, { open: '%rail.G(', close: ')', className: 'hl-rail hlx-green' }, { open: '%rail.turquoise(', close: ')', className: 'hl-rail hlx-turquoise' }, { open: '%rail.T(', close: ')', className: 'hl-rail hlx-turquoise' }, { open: '%rail.cyan(', close: ')', className: 'hl-rail hlx-cyan' }, { open: '%rail.C(', close: ')', className: 'hl-rail hlx-cyan' }, { open: '%rail.blue(', close: ')', className: 'hl-rail hlx-blue' }, { open: '%rail.B(', close: ')', className: 'hl-rail hlx-blue' }, { open: '%rail.indigo(', close: ')', className: 'hl-rail hlx-indigo' }, { open: '%rail.I(', close: ')', className: 'hl-rail hlx-indigo' }, { open: '%rail.purple(', close: ')', className: 'hl-rail hlx-purple' }, { open: '%rail.P(', close: ')', className: 'hl-rail hlx-purple' }, { open: '%rail.pink(', close: ')', className: 'hl-rail hlx-pink' }, { open: '%rail.PK(', close: ')', className: 'hl-rail hlx-pink' }, { open: '%rail.rose(', close: ')', className: 'hl-rail hlx-rose' }, { open: '%rail.RO(', close: ')', className: 'hl-rail hlx-rose' }, { open: '%rail.white(', close: ')', className: 'hl-rail hlx-white' }, { open: '%rail.W(', close: ')', className: 'hl-rail hlx-white' }, { open: '%rail.slate(', close: ')', className: 'hl-rail hlx-slate' }, { open: '%rail.S(', close: ')', className: 'hl-rail hlx-slate' }, { open: '%rail.black(', close: ')', className: 'hl-rail hlx-black' }, { open: '%rail.K(', close: ')', className: 'hl-rail hlx-black' }, { open: '%wire.red(', close: ')', className: 'hl-wire hlx-red' }, { open: '%wire.R(', close: ')', className: 'hl-wire hlx-red' }, { open: '%wire.orange(', close: ')', className: 'hl-wire hlx-orange' }, { open: '%wire.O(', close: ')', className: 'hl-wire hlx-orange' }, { open: '%wire.amber(', close: ')', className: 'hl-wire hlx-amber' }, { open: '%wire.A(', close: ')', className: 'hl-wire hlx-amber' }, { open: '%wire.gold(', close: ')', className: 'hl-wire hlx-gold' }, { open: '%wire.Y(', close: ')', className: 'hl-wire hlx-gold' }, { open: '%wire.lime(', close: ')', className: 'hl-wire hlx-lime' }, { open: '%wire.L(', close: ')', className: 'hl-wire hlx-lime' }, { open: '%wire.green(', close: ')', className: 'hl-wire hlx-green' }, { open: '%wire.G(', close: ')', className: 'hl-wire hlx-green' }, { open: '%wire.turquoise(', close: ')', className: 'hl-wire hlx-turquoise' }, { open: '%wire.T(', close: ')', className: 'hl-wire hlx-turquoise' }, { open: '%wire.cyan(', close: ')', className: 'hl-wire hlx-cyan' }, { open: '%wire.C(', close: ')', className: 'hl-wire hlx-cyan' }, { open: '%wire.blue(', close: ')', className: 'hl-wire hlx-blue' }, { open: '%wire.B(', close: ')', className: 'hl-wire hlx-blue' }, { open: '%wire.indigo(', close: ')', className: 'hl-wire hlx-indigo' }, { open: '%wire.I(', close: ')', className: 'hl-wire hlx-indigo' }, { open: '%wire.purple(', close: ')', className: 'hl-wire hlx-purple' }, { open: '%wire.P(', close: ')', className: 'hl-wire hlx-purple' }, { open: '%wire.pink(', close: ')', className: 'hl-wire hlx-pink' }, { open: '%wire.PK(', close: ')', className: 'hl-wire hlx-pink' }, { open: '%wire.rose(', close: ')', className: 'hl-wire hlx-rose' }, { open: '%wire.RO(', close: ')', className: 'hl-wire hlx-rose' }, { open: '%wire.white(', close: ')', className: 'hl-wire hlx-white' }, { open: '%wire.W(', close: ')', className: 'hl-wire hlx-white' }, { open: '%wire.slate(', close: ')', className: 'hl-wire hlx-slate' }, { open: '%wire.S(', close: ')', className: 'hl-wire hlx-slate' }, { open: '%wire.black(', close: ')', className: 'hl-wire hlx-black' }, { open: '%wire.K(', close: ')', className: 'hl-wire hlx-black' }, { open: '%corner.red(', close: ')', className: 'hl-corner hlx-red' }, { open: '%corner.R(', close: ')', className: 'hl-corner hlx-red' }, { open: '%corner.orange(', close: ')', className: 'hl-corner hlx-orange' }, { open: '%corner.O(', close: ')', className: 'hl-corner hlx-orange' }, { open: '%corner.amber(', close: ')', className: 'hl-corner hlx-amber' }, { open: '%corner.A(', close: ')', className: 'hl-corner hlx-amber' }, { open: '%corner.gold(', close: ')', className: 'hl-corner hlx-gold' }, { open: '%corner.Y(', close: ')', className: 'hl-corner hlx-gold' }, { open: '%corner.lime(', close: ')', className: 'hl-corner hlx-lime' }, { open: '%corner.L(', close: ')', className: 'hl-corner hlx-lime' }, { open: '%corner.green(', close: ')', className: 'hl-corner hlx-green' }, { open: '%corner.G(', close: ')', className: 'hl-corner hlx-green' }, { open: '%corner.turquoise(', close: ')', className: 'hl-corner hlx-turquoise' }, { open: '%corner.T(', close: ')', className: 'hl-corner hlx-turquoise' }, { open: '%corner.cyan(', close: ')', className: 'hl-corner hlx-cyan' }, { open: '%corner.C(', close: ')', className: 'hl-corner hlx-cyan' }, { open: '%corner.blue(', close: ')', className: 'hl-corner hlx-blue' }, { open: '%corner.B(', close: ')', className: 'hl-corner hlx-blue' }, { open: '%corner.indigo(', close: ')', className: 'hl-corner hlx-indigo' }, { open: '%corner.I(', close: ')', className: 'hl-corner hlx-indigo' }, { open: '%corner.purple(', close: ')', className: 'hl-corner hlx-purple' }, { open: '%corner.P(', close: ')', className: 'hl-corner hlx-purple' }, { open: '%corner.pink(', close: ')', className: 'hl-corner hlx-pink' }, { open: '%corner.PK(', close: ')', className: 'hl-corner hlx-pink' }, { open: '%corner.rose(', close: ')', className: 'hl-corner hlx-rose' }, { open: '%corner.RO(', close: ')', className: 'hl-corner hlx-rose' }, { open: '%corner.white(', close: ')', className: 'hl-corner hlx-white' }, { open: '%corner.W(', close: ')', className: 'hl-corner hlx-white' }, { open: '%corner.slate(', close: ')', className: 'hl-corner hlx-slate' }, { open: '%corner.S(', close: ')', className: 'hl-corner hlx-slate' }, { open: '%corner.black(', close: ')', className: 'hl-corner hlx-black' }, { open: '%corner.K(', close: ')', className: 'hl-corner hlx-black' }, { open: '%twill.red(', close: ')', className: 'hl-twill hlx-red' }, { open: '%twill.R(', close: ')', className: 'hl-twill hlx-red' }, { open: '%twill.orange(', close: ')', className: 'hl-twill hlx-orange' }, { open: '%twill.O(', close: ')', className: 'hl-twill hlx-orange' }, { open: '%twill.amber(', close: ')', className: 'hl-twill hlx-amber' }, { open: '%twill.A(', close: ')', className: 'hl-twill hlx-amber' }, { open: '%twill.gold(', close: ')', className: 'hl-twill hlx-gold' }, { open: '%twill.Y(', close: ')', className: 'hl-twill hlx-gold' }, { open: '%twill.lime(', close: ')', className: 'hl-twill hlx-lime' }, { open: '%twill.L(', close: ')', className: 'hl-twill hlx-lime' }, { open: '%twill.green(', close: ')', className: 'hl-twill hlx-green' }, { open: '%twill.G(', close: ')', className: 'hl-twill hlx-green' }, { open: '%twill.turquoise(', close: ')', className: 'hl-twill hlx-turquoise' }, { open: '%twill.T(', close: ')', className: 'hl-twill hlx-turquoise' }, { open: '%twill.cyan(', close: ')', className: 'hl-twill hlx-cyan' }, { open: '%twill.C(', close: ')', className: 'hl-twill hlx-cyan' }, { open: '%twill.blue(', close: ')', className: 'hl-twill hlx-blue' }, { open: '%twill.B(', close: ')', className: 'hl-twill hlx-blue' }, { open: '%twill.indigo(', close: ')', className: 'hl-twill hlx-indigo' }, { open: '%twill.I(', close: ')', className: 'hl-twill hlx-indigo' }, { open: '%twill.purple(', close: ')', className: 'hl-twill hlx-purple' }, { open: '%twill.P(', close: ')', className: 'hl-twill hlx-purple' }, { open: '%twill.pink(', close: ')', className: 'hl-twill hlx-pink' }, { open: '%twill.PK(', close: ')', className: 'hl-twill hlx-pink' }, { open: '%twill.rose(', close: ')', className: 'hl-twill hlx-rose' }, { open: '%twill.RO(', close: ')', className: 'hl-twill hlx-rose' }, { open: '%twill.white(', close: ')', className: 'hl-twill hlx-white' }, { open: '%twill.W(', close: ')', className: 'hl-twill hlx-white' }, { open: '%twill.slate(', close: ')', className: 'hl-twill hlx-slate' }, { open: '%twill.S(', close: ')', className: 'hl-twill hlx-slate' }, { open: '%twill.black(', close: ')', className: 'hl-twill hlx-black' }, { open: '%twill.K(', close: ')', className: 'hl-twill hlx-black' }, { open: '%comet.red(', close: ')', className: 'hl-comet hlx-red' }, { open: '%comet.R(', close: ')', className: 'hl-comet hlx-red' }, { open: '%comet.orange(', close: ')', className: 'hl-comet hlx-orange' }, { open: '%comet.O(', close: ')', className: 'hl-comet hlx-orange' }, { open: '%comet.amber(', close: ')', className: 'hl-comet hlx-amber' }, { open: '%comet.A(', close: ')', className: 'hl-comet hlx-amber' }, { open: '%comet.gold(', close: ')', className: 'hl-comet hlx-gold' }, { open: '%comet.Y(', close: ')', className: 'hl-comet hlx-gold' }, { open: '%comet.lime(', close: ')', className: 'hl-comet hlx-lime' }, { open: '%comet.L(', close: ')', className: 'hl-comet hlx-lime' }, { open: '%comet.green(', close: ')', className: 'hl-comet hlx-green' }, { open: '%comet.G(', close: ')', className: 'hl-comet hlx-green' }, { open: '%comet.turquoise(', close: ')', className: 'hl-comet hlx-turquoise' }, { open: '%comet.T(', close: ')', className: 'hl-comet hlx-turquoise' }, { open: '%comet.cyan(', close: ')', className: 'hl-comet hlx-cyan' }, { open: '%comet.C(', close: ')', className: 'hl-comet hlx-cyan' }, { open: '%comet.blue(', close: ')', className: 'hl-comet hlx-blue' }, { open: '%comet.B(', close: ')', className: 'hl-comet hlx-blue' }, { open: '%comet.indigo(', close: ')', className: 'hl-comet hlx-indigo' }, { open: '%comet.I(', close: ')', className: 'hl-comet hlx-indigo' }, { open: '%comet.purple(', close: ')', className: 'hl-comet hlx-purple' }, { open: '%comet.P(', close: ')', className: 'hl-comet hlx-purple' }, { open: '%comet.pink(', close: ')', className: 'hl-comet hlx-pink' }, { open: '%comet.PK(', close: ')', className: 'hl-comet hlx-pink' }, { open: '%comet.rose(', close: ')', className: 'hl-comet hlx-rose' }, { open: '%comet.RO(', close: ')', className: 'hl-comet hlx-rose' }, { open: '%comet.white(', close: ')', className: 'hl-comet hlx-white' }, { open: '%comet.W(', close: ')', className: 'hl-comet hlx-white' }, { open: '%comet.slate(', close: ')', className: 'hl-comet hlx-slate' }, { open: '%comet.S(', close: ')', className: 'hl-comet hlx-slate' }, { open: '%comet.black(', close: ')', className: 'hl-comet hlx-black' }, { open: '%comet.K(', close: ')', className: 'hl-comet hlx-black' }, { open: '%signal.red(', close: ')', className: 'hl-signal hlx-red' }, { open: '%signal.R(', close: ')', className: 'hl-signal hlx-red' }, { open: '%signal.orange(', close: ')', className: 'hl-signal hlx-orange' }, { open: '%signal.O(', close: ')', className: 'hl-signal hlx-orange' }, { open: '%signal.amber(', close: ')', className: 'hl-signal hlx-amber' }, { open: '%signal.A(', close: ')', className: 'hl-signal hlx-amber' }, { open: '%signal.gold(', close: ')', className: 'hl-signal hlx-gold' }, { open: '%signal.Y(', close: ')', className: 'hl-signal hlx-gold' }, { open: '%signal.lime(', close: ')', className: 'hl-signal hlx-lime' }, { open: '%signal.L(', close: ')', className: 'hl-signal hlx-lime' }, { open: '%signal.green(', close: ')', className: 'hl-signal hlx-green' }, { open: '%signal.G(', close: ')', className: 'hl-signal hlx-green' }, { open: '%signal.turquoise(', close: ')', className: 'hl-signal hlx-turquoise' }, { open: '%signal.T(', close: ')', className: 'hl-signal hlx-turquoise' }, { open: '%signal.cyan(', close: ')', className: 'hl-signal hlx-cyan' }, { open: '%signal.C(', close: ')', className: 'hl-signal hlx-cyan' }, { open: '%signal.blue(', close: ')', className: 'hl-signal hlx-blue' }, { open: '%signal.B(', close: ')', className: 'hl-signal hlx-blue' }, { open: '%signal.indigo(', close: ')', className: 'hl-signal hlx-indigo' }, { open: '%signal.I(', close: ')', className: 'hl-signal hlx-indigo' }, { open: '%signal.purple(', close: ')', className: 'hl-signal hlx-purple' }, { open: '%signal.P(', close: ')', className: 'hl-signal hlx-purple' }, { open: '%signal.pink(', close: ')', className: 'hl-signal hlx-pink' }, { open: '%signal.PK(', close: ')', className: 'hl-signal hlx-pink' }, { open: '%signal.rose(', close: ')', className: 'hl-signal hlx-rose' }, { open: '%signal.RO(', close: ')', className: 'hl-signal hlx-rose' }, { open: '%signal.white(', close: ')', className: 'hl-signal hlx-white' }, { open: '%signal.W(', close: ')', className: 'hl-signal hlx-white' }, { open: '%signal.slate(', close: ')', className: 'hl-signal hlx-slate' }, { open: '%signal.S(', close: ')', className: 'hl-signal hlx-slate' }, { open: '%signal.black(', close: ')', className: 'hl-signal hlx-black' }, { open: '%signal.K(', close: ')', className: 'hl-signal hlx-black' }, { open: '%block.red(', close: ')', className: 'hl-block hlx-red' }, { open: '%block.R(', close: ')', className: 'hl-block hlx-red' }, { open: '%block.orange(', close: ')', className: 'hl-block hlx-orange' }, { open: '%block.O(', close: ')', className: 'hl-block hlx-orange' }, { open: '%block.amber(', close: ')', className: 'hl-block hlx-amber' }, { open: '%block.A(', close: ')', className: 'hl-block hlx-amber' }, { open: '%block.gold(', close: ')', className: 'hl-block hlx-gold' }, { open: '%block.Y(', close: ')', className: 'hl-block hlx-gold' }, { open: '%block.lime(', close: ')', className: 'hl-block hlx-lime' }, { open: '%block.L(', close: ')', className: 'hl-block hlx-lime' }, { open: '%block.green(', close: ')', className: 'hl-block hlx-green' }, { open: '%block.G(', close: ')', className: 'hl-block hlx-green' }, { open: '%block.turquoise(', close: ')', className: 'hl-block hlx-turquoise' }, { open: '%block.T(', close: ')', className: 'hl-block hlx-turquoise' }, { open: '%block.cyan(', close: ')', className: 'hl-block hlx-cyan' }, { open: '%block.C(', close: ')', className: 'hl-block hlx-cyan' }, { open: '%block.blue(', close: ')', className: 'hl-block hlx-blue' }, { open: '%block.B(', close: ')', className: 'hl-block hlx-blue' }, { open: '%block.indigo(', close: ')', className: 'hl-block hlx-indigo' }, { open: '%block.I(', close: ')', className: 'hl-block hlx-indigo' }, { open: '%block.purple(', close: ')', className: 'hl-block hlx-purple' }, { open: '%block.P(', close: ')', className: 'hl-block hlx-purple' }, { open: '%block.pink(', close: ')', className: 'hl-block hlx-pink' }, { open: '%block.PK(', close: ')', className: 'hl-block hlx-pink' }, { open: '%block.rose(', close: ')', className: 'hl-block hlx-rose' }, { open: '%block.RO(', close: ')', className: 'hl-block hlx-rose' }, { open: '%block.white(', close: ')', className: 'hl-block hlx-white' }, { open: '%block.W(', close: ')', className: 'hl-block hlx-white' }, { open: '%block.slate(', close: ')', className: 'hl-block hlx-slate' }, { open: '%block.S(', close: ')', className: 'hl-block hlx-slate' }, { open: '%block.black(', close: ')', className: 'hl-block hlx-black' }, { open: '%block.K(', close: ')', className: 'hl-block hlx-black' }, { open: '%satin.red(', close: ')', className: 'hl-satin hlx-red' }, { open: '%satin.R(', close: ')', className: 'hl-satin hlx-red' }, { open: '%satin.orange(', close: ')', className: 'hl-satin hlx-orange' }, { open: '%satin.O(', close: ')', className: 'hl-satin hlx-orange' }, { open: '%satin.amber(', close: ')', className: 'hl-satin hlx-amber' }, { open: '%satin.A(', close: ')', className: 'hl-satin hlx-amber' }, { open: '%satin.gold(', close: ')', className: 'hl-satin hlx-gold' }, { open: '%satin.Y(', close: ')', className: 'hl-satin hlx-gold' }, { open: '%satin.lime(', close: ')', className: 'hl-satin hlx-lime' }, { open: '%satin.L(', close: ')', className: 'hl-satin hlx-lime' }, { open: '%satin.green(', close: ')', className: 'hl-satin hlx-green' }, { open: '%satin.G(', close: ')', className: 'hl-satin hlx-green' }, { open: '%satin.turquoise(', close: ')', className: 'hl-satin hlx-turquoise' }, { open: '%satin.T(', close: ')', className: 'hl-satin hlx-turquoise' }, { open: '%satin.cyan(', close: ')', className: 'hl-satin hlx-cyan' }, { open: '%satin.C(', close: ')', className: 'hl-satin hlx-cyan' }, { open: '%satin.blue(', close: ')', className: 'hl-satin hlx-blue' }, { open: '%satin.B(', close: ')', className: 'hl-satin hlx-blue' }, { open: '%satin.indigo(', close: ')', className: 'hl-satin hlx-indigo' }, { open: '%satin.I(', close: ')', className: 'hl-satin hlx-indigo' }, { open: '%satin.purple(', close: ')', className: 'hl-satin hlx-purple' }, { open: '%satin.P(', close: ')', className: 'hl-satin hlx-purple' }, { open: '%satin.pink(', close: ')', className: 'hl-satin hlx-pink' }, { open: '%satin.PK(', close: ')', className: 'hl-satin hlx-pink' }, { open: '%satin.rose(', close: ')', className: 'hl-satin hlx-rose' }, { open: '%satin.RO(', close: ')', className: 'hl-satin hlx-rose' }, { open: '%satin.white(', close: ')', className: 'hl-satin hlx-white' }, { open: '%satin.W(', close: ')', className: 'hl-satin hlx-white' }, { open: '%satin.slate(', close: ')', className: 'hl-satin hlx-slate' }, { open: '%satin.S(', close: ')', className: 'hl-satin hlx-slate' }, { open: '%satin.black(', close: ')', className: 'hl-satin hlx-black' }, { open: '%satin.K(', close: ')', className: 'hl-satin hlx-black' }, { open: '%pebble.red(', close: ')', className: 'hl-pebble hlx-red' }, { open: '%pebble.R(', close: ')', className: 'hl-pebble hlx-red' }, { open: '%pebble.orange(', close: ')', className: 'hl-pebble hlx-orange' }, { open: '%pebble.O(', close: ')', className: 'hl-pebble hlx-orange' }, { open: '%pebble.amber(', close: ')', className: 'hl-pebble hlx-amber' }, { open: '%pebble.A(', close: ')', className: 'hl-pebble hlx-amber' }, { open: '%pebble.gold(', close: ')', className: 'hl-pebble hlx-gold' }, { open: '%pebble.Y(', close: ')', className: 'hl-pebble hlx-gold' }, { open: '%pebble.lime(', close: ')', className: 'hl-pebble hlx-lime' }, { open: '%pebble.L(', close: ')', className: 'hl-pebble hlx-lime' }, { open: '%pebble.green(', close: ')', className: 'hl-pebble hlx-green' }, { open: '%pebble.G(', close: ')', className: 'hl-pebble hlx-green' }, { open: '%pebble.turquoise(', close: ')', className: 'hl-pebble hlx-turquoise' }, { open: '%pebble.T(', close: ')', className: 'hl-pebble hlx-turquoise' }, { open: '%pebble.cyan(', close: ')', className: 'hl-pebble hlx-cyan' }, { open: '%pebble.C(', close: ')', className: 'hl-pebble hlx-cyan' }, { open: '%pebble.blue(', close: ')', className: 'hl-pebble hlx-blue' }, { open: '%pebble.B(', close: ')', className: 'hl-pebble hlx-blue' }, { open: '%pebble.indigo(', close: ')', className: 'hl-pebble hlx-indigo' }, { open: '%pebble.I(', close: ')', className: 'hl-pebble hlx-indigo' }, { open: '%pebble.purple(', close: ')', className: 'hl-pebble hlx-purple' }, { open: '%pebble.P(', close: ')', className: 'hl-pebble hlx-purple' }, { open: '%pebble.pink(', close: ')', className: 'hl-pebble hlx-pink' }, { open: '%pebble.PK(', close: ')', className: 'hl-pebble hlx-pink' }, { open: '%pebble.rose(', close: ')', className: 'hl-pebble hlx-rose' }, { open: '%pebble.RO(', close: ')', className: 'hl-pebble hlx-rose' }, { open: '%pebble.white(', close: ')', className: 'hl-pebble hlx-white' }, { open: '%pebble.W(', close: ')', className: 'hl-pebble hlx-white' }, { open: '%pebble.slate(', close: ')', className: 'hl-pebble hlx-slate' }, { open: '%pebble.S(', close: ')', className: 'hl-pebble hlx-slate' }, { open: '%pebble.black(', close: ')', className: 'hl-pebble hlx-black' }, { open: '%pebble.K(', close: ')', className: 'hl-pebble hlx-black' },
            { open: '-#R#', close: '#', className: 'gel-glacier-chip gel-glacier-red' },
            { open: '-#O#', close: '#', className: 'gel-glacier-chip gel-glacier-orange' },
            { open: '-#GL#', close: '#', className: 'gel-glacier-chip gel-glacier-gold' },
            { open: '-#Y#', close: '#', className: 'gel-glacier-chip gel-glacier-yellow' },
            { open: '-#L#', close: '#', className: 'gel-glacier-chip gel-glacier-lime' },
            { open: '-#G#', close: '#', className: 'gel-glacier-chip gel-glacier-green' },
            { open: '-#TU#', close: '#', className: 'gel-glacier-chip gel-glacier-turquoise' },
            { open: '-#T#', close: '#', className: 'gel-glacier-chip gel-glacier-teal' },
            { open: '-#C#', close: '#', className: 'gel-glacier-chip gel-glacier-cyan' },
            { open: '-#B#', close: '#', className: 'gel-glacier-chip gel-glacier-blue' },
            { open: '-#PR#', close: '#', className: 'gel-glacier-chip gel-glacier-purple' },
            { open: '-#PK#', close: '#', className: 'gel-glacier-chip gel-glacier-pink' },
            { open: '-#W#', close: '#', className: 'gel-glacier-chip gel-glacier-white' },
            { open: '-#FG#', close: '#', className: 'gel-glacier-chip gel-glacier-fog' },
            { open: '-#SL#', close: '#', className: 'gel-glacier-chip gel-glacier-slate' },
            { open: '-#BK#', close: '#', className: 'gel-glacier-chip gel-glacier-black' },
            { open: '%floor.R(', close: ')', className: 'gel-floor-chip floor-chip-red' },
            { open: '%floor.O(', close: ')', className: 'gel-floor-chip floor-chip-orange' },
            { open: '%floor.GL(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.Y(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.L(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.G(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.TU(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.T(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.C(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.B(', close: ')', className: 'gel-floor-chip floor-chip-blue' },
            { open: '%floor.PR(', close: ')', className: 'gel-floor-chip floor-chip-purple' },
            { open: '%floor.PK(', close: ')', className: 'gel-floor-chip floor-chip-pink' },
            { open: '%edge.R(', close: ')', className: 'gel-dual-chip lens-chip-red' },
            { open: '%edge.O(', close: ')', className: 'gel-dual-chip lens-chip-orange' },
            { open: '%edge.GL(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.Y(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.L(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.G(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.TU(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.T(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.C(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.B(', close: ')', className: 'gel-dual-chip lens-chip-blue' },
            { open: '%edge.PR(', close: ')', className: 'gel-dual-chip lens-chip-purple' },
            { open: '%edge.PK(', close: ')', className: 'gel-dual-chip lens-chip-pink' },
            { open: '%bingo.R(', close: ')', className: 'gel-bingo-chip bingo-chip-red' },
            { open: '%bingo.O(', close: ')', className: 'gel-bingo-chip bingo-chip-orange' },
            { open: '%bingo.GL(', close: ')', className: 'gel-bingo-chip bingo-chip-gold' },
            { open: '%bingo.Y(', close: ')', className: 'gel-bingo-chip bingo-chip-amber' },
            { open: '%bingo.L(', close: ')', className: 'gel-bingo-chip bingo-chip-lime' },
            { open: '%bingo.G(', close: ')', className: 'gel-bingo-chip bingo-chip-green' },
            { open: '%bingo.TU(', close: ')', className: 'gel-bingo-chip bingo-chip-turquoise' },
            { open: '%bingo.T(', close: ')', className: 'gel-bingo-chip bingo-chip-teal' },
            { open: '%bingo.C(', close: ')', className: 'gel-bingo-chip bingo-chip-cyan' },
            { open: '%bingo.B(', close: ')', className: 'gel-bingo-chip bingo-chip-blue' },
            { open: '%bingo.PR(', close: ')', className: 'gel-bingo-chip bingo-chip-purple' },
            { open: '%bingo.PK(', close: ')', className: 'gel-bingo-chip bingo-chip-pink' },
            { open: '%bingo.W(', close: ')', className: 'gel-bingo-chip bingo-chip-quartz' },
            { open: '%bingo.FG(', close: ')', className: 'gel-bingo-chip bingo-chip-foggy' },
            { open: '%bingo.SL(', close: ')', className: 'gel-bingo-chip bingo-chip-slate' },
            { open: '%bingo.BK(', close: ')', className: 'gel-bingo-chip bingo-chip-void' },
            { open: '%game.R(', close: ')', className: 'gel-game-chip game-chip-red' },
            { open: '%game.O(', close: ')', className: 'gel-game-chip game-chip-orange' },
            { open: '%game.GL(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.Y(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.L(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.G(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.TU(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.T(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.C(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.B(', close: ')', className: 'gel-game-chip game-chip-blue' },
            { open: '%game.PR(', close: ')', className: 'gel-game-chip game-chip-purple' },
            { open: '%game.PK(', close: ')', className: 'gel-game-chip game-chip-pink' },
            { open: '%sea.R(', close: ')', className: 'sea-glass-chip seaglass-chip-red' },
            { open: '%sea.O(', close: ')', className: 'sea-glass-chip seaglass-chip-orange' },
            { open: '%sea.GL(', close: ')', className: 'sea-glass-chip seaglass-chip-gold' },
            { open: '%sea.Y(', close: ')', className: 'sea-glass-chip seaglass-chip-amber' },
            { open: '%sea.L(', close: ')', className: 'sea-glass-chip seaglass-chip-lime' },
            { open: '%sea.G(', close: ')', className: 'sea-glass-chip seaglass-chip-green' },
            { open: '%sea.TU(', close: ')', className: 'sea-glass-chip seaglass-chip-turquoise' },
            { open: '%sea.T(', close: ')', className: 'sea-glass-chip seaglass-chip-teal' },
            { open: '%sea.C(', close: ')', className: 'sea-glass-chip seaglass-chip-cyan' },
            { open: '%sea.B(', close: ')', className: 'sea-glass-chip seaglass-chip-blue' },
            { open: '%sea.PR(', close: ')', className: 'sea-glass-chip seaglass-chip-purple' },
            { open: '%sea.PK(', close: ')', className: 'sea-glass-chip seaglass-chip-pink' },
            { open: '%sea.W(', close: ')', className: 'sea-glass-chip seaglass-chip-quartz' },
            { open: '%sea.FG(', close: ')', className: 'sea-glass-chip seaglass-chip-foggy' },
            { open: '%sea.SL(', close: ')', className: 'sea-glass-chip seaglass-chip-slate' },
            { open: '%cling.R(', close: ')', className: 'gel-cling-chip cling-chip-red' },
            { open: '%cling.O(', close: ')', className: 'gel-cling-chip cling-chip-orange' },
            { open: '%cling.GL(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.Y(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.L(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.G(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.TU(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.T(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.C(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.B(', close: ')', className: 'gel-cling-chip cling-chip-blue' },
            { open: '%cling.PR(', close: ')', className: 'gel-cling-chip cling-chip-purple' },
            { open: '%cling.PK(', close: ')', className: 'gel-cling-chip cling-chip-pink' },
            { open: '%milk.R(', close: ')', className: 'milk-gel mg-R' },
            { open: '%milk.CR(', close: ')', className: 'milk-gel mg-CR' },
            { open: '%milk.CO(', close: ')', className: 'milk-gel mg-CO' },
            { open: '%milk.O(', close: ')', className: 'milk-gel mg-O' },
            { open: '%milk.GL(', close: ')', className: 'milk-gel mg-GL' },
            { open: '%milk.Y(', close: ')', className: 'milk-gel mg-Y' },
            { open: '%milk.V(', close: ')', className: 'milk-gel mg-V' },
            { open: '%milk.L(', close: ')', className: 'milk-gel mg-L' },
            { open: '%milk.M(', close: ')', className: 'milk-gel mg-M' },
            { open: '%milk.G(', close: ')', className: 'milk-gel mg-G' },
            { open: '%milk.TU(', close: ')', className: 'milk-gel mg-TU' },
            { open: '%milk.C(', close: ')', className: 'milk-gel mg-C' },
            { open: '%milk.S(', close: ')', className: 'milk-gel mg-S' },
            { open: '%milk.B(', close: ')', className: 'milk-gel mg-B' },
            { open: '%milk.IN(', close: ')', className: 'milk-gel mg-IN' },
            { open: '%milk.PR(', close: ')', className: 'milk-gel mg-PR' },
            { open: '%milk.MG(', close: ')', className: 'milk-gel mg-MG' },
            { open: '%milk.PK(', close: ')', className: 'milk-gel mg-PK' },
            { open: '%milk.W(', close: ')', className: 'milk-gel mg-W' },
            { open: '%milk.SL(', close: ')', className: 'milk-gel mg-SL' },
            { open: '%floor.red(', close: ')', className: 'gel-floor-chip floor-chip-red' },
            { open: '%floor.orange(', close: ')', className: 'gel-floor-chip floor-chip-orange' },
            { open: '%floor.amber(', close: ')', className: 'gel-floor-chip floor-chip-amber' },
            { open: '%floor.green(', close: ')', className: 'gel-floor-chip floor-chip-green' },
            { open: '%floor.cyan(', close: ')', className: 'gel-floor-chip floor-chip-cyan' },
            { open: '%floor.blue(', close: ')', className: 'gel-floor-chip floor-chip-blue' },
            { open: '%floor.purple(', close: ')', className: 'gel-floor-chip floor-chip-purple' },
            { open: '%floor.pink(', close: ')', className: 'gel-floor-chip floor-chip-pink' },
            { open: '%edge.red(', close: ')', className: 'gel-dual-chip lens-chip-red' },
            { open: '%edge.orange(', close: ')', className: 'gel-dual-chip lens-chip-orange' },
            { open: '%edge.amber(', close: ')', className: 'gel-dual-chip lens-chip-amber' },
            { open: '%edge.green(', close: ')', className: 'gel-dual-chip lens-chip-green' },
            { open: '%edge.cyan(', close: ')', className: 'gel-dual-chip lens-chip-cyan' },
            { open: '%edge.blue(', close: ')', className: 'gel-dual-chip lens-chip-blue' },
            { open: '%edge.purple(', close: ')', className: 'gel-dual-chip lens-chip-purple' },
            { open: '%edge.pink(', close: ')', className: 'gel-dual-chip lens-chip-pink' },
            { open: '%bingo.red(', close: ')', className: 'gel-bingo-chip bingo-chip-red' },
            { open: '%bingo.orange(', close: ')', className: 'gel-bingo-chip bingo-chip-orange' },
            { open: '%bingo.amber(', close: ')', className: 'gel-bingo-chip bingo-chip-amber' },
            { open: '%bingo.green(', close: ')', className: 'gel-bingo-chip bingo-chip-green' },
            { open: '%bingo.cyan(', close: ')', className: 'gel-bingo-chip bingo-chip-cyan' },
            { open: '%bingo.blue(', close: ')', className: 'gel-bingo-chip bingo-chip-blue' },
            { open: '%bingo.purple(', close: ')', className: 'gel-bingo-chip bingo-chip-purple' },
            { open: '%bingo.pink(', close: ')', className: 'gel-bingo-chip bingo-chip-pink' },
            { open: '%bingo.gold(', close: ')', className: 'gel-bingo-chip bingo-chip-gold' },
            { open: '%bingo.lime(', close: ')', className: 'gel-bingo-chip bingo-chip-lime' },
            { open: '%bingo.turquoise(', close: ')', className: 'gel-bingo-chip bingo-chip-turquoise' },
            { open: '%bingo.teal(', close: ')', className: 'gel-bingo-chip bingo-chip-teal' },
            { open: '%bingo.quartz(', close: ')', className: 'gel-bingo-chip bingo-chip-quartz' },
            { open: '%bingo.foggy(', close: ')', className: 'gel-bingo-chip bingo-chip-foggy' },
            { open: '%bingo.slate(', close: ')', className: 'gel-bingo-chip bingo-chip-slate' },
            { open: '%bingo.void(', close: ')', className: 'gel-bingo-chip bingo-chip-void' },
            { open: '%game.red(', close: ')', className: 'gel-game-chip game-chip-red' },
            { open: '%game.orange(', close: ')', className: 'gel-game-chip game-chip-orange' },
            { open: '%game.amber(', close: ')', className: 'gel-game-chip game-chip-amber' },
            { open: '%game.green(', close: ')', className: 'gel-game-chip game-chip-green' },
            { open: '%game.cyan(', close: ')', className: 'gel-game-chip game-chip-cyan' },
            { open: '%game.blue(', close: ')', className: 'gel-game-chip game-chip-blue' },
            { open: '%game.purple(', close: ')', className: 'gel-game-chip game-chip-purple' },
            { open: '%game.pink(', close: ')', className: 'gel-game-chip game-chip-pink' },
            { open: '%sea.red(', close: ')', className: 'sea-glass-chip seaglass-chip-red' },
            { open: '%sea.orange(', close: ')', className: 'sea-glass-chip seaglass-chip-orange' },
            { open: '%sea.amber(', close: ')', className: 'sea-glass-chip seaglass-chip-amber' },
            { open: '%sea.green(', close: ')', className: 'sea-glass-chip seaglass-chip-green' },
            { open: '%sea.cyan(', close: ')', className: 'sea-glass-chip seaglass-chip-cyan' },
            { open: '%sea.blue(', close: ')', className: 'sea-glass-chip seaglass-chip-blue' },
            { open: '%sea.purple(', close: ')', className: 'sea-glass-chip seaglass-chip-purple' },
            { open: '%sea.pink(', close: ')', className: 'sea-glass-chip seaglass-chip-pink' },
            { open: '%sea.gold(', close: ')', className: 'sea-glass-chip seaglass-chip-gold' },
            { open: '%sea.lime(', close: ')', className: 'sea-glass-chip seaglass-chip-lime' },
            { open: '%sea.turquoise(', close: ')', className: 'sea-glass-chip seaglass-chip-turquoise' },
            { open: '%sea.teal(', close: ')', className: 'sea-glass-chip seaglass-chip-teal' },
            { open: '%sea.quartz(', close: ')', className: 'sea-glass-chip seaglass-chip-quartz' },
            { open: '%sea.foggy(', close: ')', className: 'sea-glass-chip seaglass-chip-foggy' },
            { open: '%sea.slate(', close: ')', className: 'sea-glass-chip seaglass-chip-slate' },
            { open: '%sea.rose(', close: ')', className: 'sea-glass-chip seaglass-chip-rose' },
            { open: '%cling.red(', close: ')', className: 'gel-cling-chip cling-chip-red' },
            { open: '%cling.orange(', close: ')', className: 'gel-cling-chip cling-chip-orange' },
            { open: '%cling.amber(', close: ')', className: 'gel-cling-chip cling-chip-amber' },
            { open: '%cling.green(', close: ')', className: 'gel-cling-chip cling-chip-green' },
            { open: '%cling.cyan(', close: ')', className: 'gel-cling-chip cling-chip-cyan' },
            { open: '%cling.blue(', close: ')', className: 'gel-cling-chip cling-chip-blue' },
            { open: '%cling.purple(', close: ')', className: 'gel-cling-chip cling-chip-purple' },
            { open: '%cling.pink(', close: ')', className: 'gel-cling-chip cling-chip-pink' },
            { open: '%prism.1(', close: ')', className: 'prism-cap pr-1' },
            { open: '%prism.2(', close: ')', className: 'prism-cap pr-2' },
            { open: '%prism.3(', close: ')', className: 'prism-cap pr-3' },
            { open: '%prism.4(', close: ')', className: 'prism-cap pr-4' },
            { open: '%prism.5(', close: ')', className: 'prism-cap pr-5' },
            { open: '%prism.6(', close: ')', className: 'prism-cap pr-6' },
            { open: '%prism.7(', close: ')', className: 'prism-cap pr-7' },
            { open: '%prism.8(', close: ')', className: 'prism-cap pr-8' },
            { open: '%prism.9(', close: ')', className: 'prism-cap pr-9' },
            { open: '%prism.10(', close: ')', className: 'prism-cap pr-10' },
            { open: '%prism.11(', close: ')', className: 'prism-cap pr-11' },
            { open: '%prism.12(', close: ')', className: 'prism-cap pr-12' },
            { open: '%prism.13(', close: ')', className: 'prism-cap pr-13' },
            { open: '%prism.14(', close: ')', className: 'prism-cap pr-14' },
            { open: '%prism.15(', close: ')', className: 'prism-cap pr-15' },
            { open: '%prism.16(', close: ')', className: 'prism-cap pr-16' },
            { open: '%prism.17(', close: ')', className: 'prism-cap pr-17' },
            { open: '%prism.18(', close: ')', className: 'prism-cap pr-18' },
            { open: '%prism.19(', close: ')', className: 'prism-cap pr-19' },
            { open: '%prism.20(', close: ')', className: 'prism-cap pr-20' },
            { open: '%jelly.R(', close: ')', className: 'jelly-bub jb-R' },
            { open: '%jelly.CR(', close: ')', className: 'jelly-bub jb-CR' },
            { open: '%jelly.CO(', close: ')', className: 'jelly-bub jb-CO' },
            { open: '%jelly.O(', close: ')', className: 'jelly-bub jb-O' },
            { open: '%jelly.AM(', close: ')', className: 'jelly-bub jb-AM' },
            { open: '%jelly.Y(', close: ')', className: 'jelly-bub jb-Y' },
            { open: '%jelly.V(', close: ')', className: 'jelly-bub jb-V' },
            { open: '%jelly.LM(', close: ')', className: 'jelly-bub jb-LM' },
            { open: '%jelly.M(', close: ')', className: 'jelly-bub jb-M' },
            { open: '%jelly.EM(', close: ')', className: 'jelly-bub jb-EM' },
            { open: '%jelly.T(', close: ')', className: 'jelly-bub jb-T' },
            { open: '%jelly.AQ(', close: ')', className: 'jelly-bub jb-AQ' },
            { open: '%jelly.S(', close: ')', className: 'jelly-bub jb-S' },
            { open: '%jelly.B(', close: ')', className: 'jelly-bub jb-B' },
            { open: '%jelly.IN(', close: ')', className: 'jelly-bub jb-IN' },
            { open: '%jelly.PU(', close: ')', className: 'jelly-bub jb-PU' },
            { open: '%jelly.MG(', close: ')', className: 'jelly-bub jb-MG' },
            { open: '%jelly.P(', close: ')', className: 'jelly-bub jb-P' },
            { open: '%jelly.SL(', close: ')', className: 'jelly-bub jb-SL' },
            { open: '%jelly.IC(', close: ')', className: 'jelly-bub jb-IC' },
            { open: '#];R];', close: '];', className: 'gel-sweep-chip gel-sweep-red' },
            { open: '#];O];', close: '];', className: 'gel-sweep-chip gel-sweep-orange' },
            { open: '#];GL];', close: '];', className: 'gel-sweep-chip gel-sweep-gold' },
            { open: '#];Y];', close: '];', className: 'gel-sweep-chip gel-sweep-yellow' },
            { open: '#];L];', close: '];', className: 'gel-sweep-chip gel-sweep-lime' },
            { open: '#];G];', close: '];', className: 'gel-sweep-chip gel-sweep-green' },
            { open: '#];TU];', close: '];', className: 'gel-sweep-chip gel-sweep-turquoise' },
            { open: '#];T];', close: '];', className: 'gel-sweep-chip gel-sweep-teal' },
            { open: '#];C];', close: '];', className: 'gel-sweep-chip gel-sweep-cyan' },
            { open: '#];B];', close: '];', className: 'gel-sweep-chip gel-sweep-blue' },
            { open: '#];PR];', close: '];', className: 'gel-sweep-chip gel-sweep-purple' },
            { open: '#];PK];', close: '];', className: 'gel-sweep-chip gel-sweep-pink' },
            { open: '#];W];', close: '];', className: 'gel-sweep-chip gel-sweep-white' },
            { open: '#];FG];', close: '];', className: 'gel-sweep-chip gel-sweep-fog' },
            { open: '#];SL];', close: '];', className: 'gel-sweep-chip gel-sweep-slate' },
            { open: '#];BK];', close: '];', className: 'gel-sweep-chip gel-sweep-black' },
            { open: '#,;R,;', close: ',;', className: 'gel-stripey-chip gel-stripey-red' },
            { open: '#,;O,;', close: ',;', className: 'gel-stripey-chip gel-stripey-orange' },
            { open: '#,;GL,;', close: ',;', className: 'gel-stripey-chip gel-stripey-gold' },
            { open: '#,;Y,;', close: ',;', className: 'gel-stripey-chip gel-stripey-yellow' },
            { open: '#,;L,;', close: ',;', className: 'gel-stripey-chip gel-stripey-lime' },
            { open: '#,;G,;', close: ',;', className: 'gel-stripey-chip gel-stripey-green' },
            { open: '#,;TU,;', close: ',;', className: 'gel-stripey-chip gel-stripey-turquoise' },
            { open: '#,;T,;', close: ',;', className: 'gel-stripey-chip gel-stripey-teal' },
            { open: '#,;C,;', close: ',;', className: 'gel-stripey-chip gel-stripey-cyan' },
            { open: '#,;B,;', close: ',;', className: 'gel-stripey-chip gel-stripey-blue' },
            { open: '#,;PR,;', close: ',;', className: 'gel-stripey-chip gel-stripey-purple' },
            { open: '#,;PK,;', close: ',;', className: 'gel-stripey-chip gel-stripey-pink' },
            { open: '#,;W,;', close: ',;', className: 'gel-stripey-chip gel-stripey-white' },
            { open: '#,;FG,;', close: ',;', className: 'gel-stripey-chip gel-stripey-fog' },
            { open: '#,;SL,;', close: ',;', className: 'gel-stripey-chip gel-stripey-slate' },
            { open: '#,;BK,;', close: ',;', className: 'gel-stripey-chip gel-stripey-black' },
            { open: '#_;R_;', close: '_;', className: 'gel-dotty-chip gel-dotty-red' },
            { open: '#_;O_;', close: '_;', className: 'gel-dotty-chip gel-dotty-orange' },
            { open: '#_;GL_;', close: '_;', className: 'gel-dotty-chip gel-dotty-gold' },
            { open: '#_;Y_;', close: '_;', className: 'gel-dotty-chip gel-dotty-yellow' },
            { open: '#_;L_;', close: '_;', className: 'gel-dotty-chip gel-dotty-lime' },
            { open: '#_;G_;', close: '_;', className: 'gel-dotty-chip gel-dotty-green' },
            { open: '#_;TU_;', close: '_;', className: 'gel-dotty-chip gel-dotty-turquoise' },
            { open: '#_;T_;', close: '_;', className: 'gel-dotty-chip gel-dotty-teal' },
            { open: '#_;C_;', close: '_;', className: 'gel-dotty-chip gel-dotty-cyan' },
            { open: '#_;B_;', close: '_;', className: 'gel-dotty-chip gel-dotty-blue' },
            { open: '#_;PR_;', close: '_;', className: 'gel-dotty-chip gel-dotty-purple' },
            { open: '#_;PK_;', close: '_;', className: 'gel-dotty-chip gel-dotty-pink' },
            { open: '#_;W_;', close: '_;', className: 'gel-dotty-chip gel-dotty-white' },
            { open: '#_;FG_;', close: '_;', className: 'gel-dotty-chip gel-dotty-fog' },
            { open: '#_;SL_;', close: '_;', className: 'gel-dotty-chip gel-dotty-slate' },
            { open: '#_;BK_;', close: '_;', className: 'gel-dotty-chip gel-dotty-black' },
            { open: '#>;R>;', close: '>;', className: 'gel-cushion-chip gel-cushion-red' },
            { open: '#>;O>;', close: '>;', className: 'gel-cushion-chip gel-cushion-orange' },
            { open: '#>;GL>;', close: '>;', className: 'gel-cushion-chip gel-cushion-gold' },
            { open: '#>;Y>;', close: '>;', className: 'gel-cushion-chip gel-cushion-yellow' },
            { open: '#>;L>;', close: '>;', className: 'gel-cushion-chip gel-cushion-lime' },
            { open: '#>;G>;', close: '>;', className: 'gel-cushion-chip gel-cushion-green' },
            { open: '#>;TU>;', close: '>;', className: 'gel-cushion-chip gel-cushion-turquoise' },
            { open: '#>;T>;', close: '>;', className: 'gel-cushion-chip gel-cushion-teal' },
            { open: '#>;C>;', close: '>;', className: 'gel-cushion-chip gel-cushion-cyan' },
            { open: '#>;B>;', close: '>;', className: 'gel-cushion-chip gel-cushion-blue' },
            { open: '#>;PR>;', close: '>;', className: 'gel-cushion-chip gel-cushion-purple' },
            { open: '#>;PK>;', close: '>;', className: 'gel-cushion-chip gel-cushion-pink' },
            { open: '#>;W>;', close: '>;', className: 'gel-cushion-chip gel-cushion-white' },
            { open: '#>;FG>;', close: '>;', className: 'gel-cushion-chip gel-cushion-fog' },
            { open: '#>;SL>;', close: '>;', className: 'gel-cushion-chip gel-cushion-slate' },
            { open: '#>;BK>;', close: '>;', className: 'gel-cushion-chip gel-cushion-black' },
            { open: '#-;R-;', close: '-;', className: 'gel-aurora-chip gel-aurora-red' },
            { open: '#-;O-;', close: '-;', className: 'gel-aurora-chip gel-aurora-orange' },
            { open: '#-;GL-;', close: '-;', className: 'gel-aurora-chip gel-aurora-gold' },
            { open: '#-;Y-;', close: '-;', className: 'gel-aurora-chip gel-aurora-yellow' },
            { open: '#-;L-;', close: '-;', className: 'gel-aurora-chip gel-aurora-lime' },
            { open: '#-;G-;', close: '-;', className: 'gel-aurora-chip gel-aurora-green' },
            { open: '#-;TU-;', close: '-;', className: 'gel-aurora-chip gel-aurora-turquoise' },
            { open: '#-;T-;', close: '-;', className: 'gel-aurora-chip gel-aurora-teal' },
            { open: '#-;C-;', close: '-;', className: 'gel-aurora-chip gel-aurora-cyan' },
            { open: '#-;B-;', close: '-;', className: 'gel-aurora-chip gel-aurora-blue' },
            { open: '#-;PR-;', close: '-;', className: 'gel-aurora-chip gel-aurora-purple' },
            { open: '#-;PK-;', close: '-;', className: 'gel-aurora-chip gel-aurora-pink' },
            { open: '#-;W-;', close: '-;', className: 'gel-aurora-chip gel-aurora-white' },
            { open: '#-;FG-;', close: '-;', className: 'gel-aurora-chip gel-aurora-fog' },
            { open: '#-;SL-;', close: '-;', className: 'gel-aurora-chip gel-aurora-slate' },
            { open: '#-;BK-;', close: '-;', className: 'gel-aurora-chip gel-aurora-black' },
            { open: '#?;R?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-red' },
            { open: '#?;O?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-orange' },
            { open: '#?;GL?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-gold' },
            { open: '#?;Y?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-yellow' },
            { open: '#?;L?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-lime' },
            { open: '#?;G?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-green' },
            { open: '#?;TU?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-turquoise' },
            { open: '#?;T?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-teal' },
            { open: '#?;C?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-cyan' },
            { open: '#?;B?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-blue' },
            { open: '#?;PR?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-purple' },
            { open: '#?;PK?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-pink' },
            { open: '#?;W?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-white' },
            { open: '#?;FG?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-fog' },
            { open: '#?;SL?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-slate' },
            { open: '#?;BK?;', close: '?;', className: 'gel-sorbet-chip gel-sorbet-black' },
            { open: '#.;R.;', close: '.;', className: 'gel-marble-chip gel-marble-red' },
            { open: '#.;O.;', close: '.;', className: 'gel-marble-chip gel-marble-orange' },
            { open: '#.;GL.;', close: '.;', className: 'gel-marble-chip gel-marble-gold' },
            { open: '#.;Y.;', close: '.;', className: 'gel-marble-chip gel-marble-yellow' },
            { open: '#.;L.;', close: '.;', className: 'gel-marble-chip gel-marble-lime' },
            { open: '#.;G.;', close: '.;', className: 'gel-marble-chip gel-marble-green' },
            { open: '#.;TU.;', close: '.;', className: 'gel-marble-chip gel-marble-turquoise' },
            { open: '#.;T.;', close: '.;', className: 'gel-marble-chip gel-marble-teal' },
            { open: '#.;C.;', close: '.;', className: 'gel-marble-chip gel-marble-cyan' },
            { open: '#.;B.;', close: '.;', className: 'gel-marble-chip gel-marble-blue' },
            { open: '#.;PR.;', close: '.;', className: 'gel-marble-chip gel-marble-purple' },
            { open: '#.;PK.;', close: '.;', className: 'gel-marble-chip gel-marble-pink' },
            { open: '#.;W.;', close: '.;', className: 'gel-marble-chip gel-marble-white' },
            { open: '#.;FG.;', close: '.;', className: 'gel-marble-chip gel-marble-fog' },
            { open: '#.;SL.;', close: '.;', className: 'gel-marble-chip gel-marble-slate' },
            { open: '#.;BK.;', close: '.;', className: 'gel-marble-chip gel-marble-black' },
            { open: '#(;R(;', close: '(;', className: 'gel-pop-chip gel-pop-red' },
            { open: '#(;O(;', close: '(;', className: 'gel-pop-chip gel-pop-orange' },
            { open: '#(;GL(;', close: '(;', className: 'gel-pop-chip gel-pop-gold' },
            { open: '#(;Y(;', close: '(;', className: 'gel-pop-chip gel-pop-yellow' },
            { open: '#(;L(;', close: '(;', className: 'gel-pop-chip gel-pop-lime' },
            { open: '#(;G(;', close: '(;', className: 'gel-pop-chip gel-pop-green' },
            { open: '#(;TU(;', close: '(;', className: 'gel-pop-chip gel-pop-turquoise' },
            { open: '#(;T(;', close: '(;', className: 'gel-pop-chip gel-pop-teal' },
            { open: '#(;C(;', close: '(;', className: 'gel-pop-chip gel-pop-cyan' },
            { open: '#(;B(;', close: '(;', className: 'gel-pop-chip gel-pop-blue' },
            { open: '#(;PR(;', close: '(;', className: 'gel-pop-chip gel-pop-purple' },
            { open: '#(;PK(;', close: '(;', className: 'gel-pop-chip gel-pop-pink' },
            { open: '#(;W(;', close: '(;', className: 'gel-pop-chip gel-pop-white' },
            { open: '#(;FG(;', close: '(;', className: 'gel-pop-chip gel-pop-fog' },
            { open: '#(;SL(;', close: '(;', className: 'gel-pop-chip gel-pop-slate' },
            { open: '#(;BK(;', close: '(;', className: 'gel-pop-chip gel-pop-black' },
            { open: '#/;R/;', close: '/;', className: 'gel-keyline-chip gel-keyline-red' },
            { open: '#/;O/;', close: '/;', className: 'gel-keyline-chip gel-keyline-orange' },
            { open: '#/;GL/;', close: '/;', className: 'gel-keyline-chip gel-keyline-gold' },
            { open: '#/;Y/;', close: '/;', className: 'gel-keyline-chip gel-keyline-yellow' },
            { open: '#/;L/;', close: '/;', className: 'gel-keyline-chip gel-keyline-lime' },
            { open: '#/;G/;', close: '/;', className: 'gel-keyline-chip gel-keyline-green' },
            { open: '#/;TU/;', close: '/;', className: 'gel-keyline-chip gel-keyline-turquoise' },
            { open: '#/;T/;', close: '/;', className: 'gel-keyline-chip gel-keyline-teal' },
            { open: '#/;C/;', close: '/;', className: 'gel-keyline-chip gel-keyline-cyan' },
            { open: '#/;B/;', close: '/;', className: 'gel-keyline-chip gel-keyline-blue' },
            { open: '#/;PR/;', close: '/;', className: 'gel-keyline-chip gel-keyline-purple' },
            { open: '#/;PK/;', close: '/;', className: 'gel-keyline-chip gel-keyline-pink' },
            { open: '#/;W/;', close: '/;', className: 'gel-keyline-chip gel-keyline-white' },
            { open: '#/;FG/;', close: '/;', className: 'gel-keyline-chip gel-keyline-fog' },
            { open: '#/;SL/;', close: '/;', className: 'gel-keyline-chip gel-keyline-slate' },
            { open: '#/;BK/;', close: '/;', className: 'gel-keyline-chip gel-keyline-black' },
            { open: '#<;R<;', close: '<;', className: 'gel-leaf-chip gel-leaf-red' },
            { open: '#<;O<;', close: '<;', className: 'gel-leaf-chip gel-leaf-orange' },
            { open: '#<;GL<;', close: '<;', className: 'gel-leaf-chip gel-leaf-gold' },
            { open: '#<;Y<;', close: '<;', className: 'gel-leaf-chip gel-leaf-yellow' },
            { open: '#<;L<;', close: '<;', className: 'gel-leaf-chip gel-leaf-lime' },
            { open: '#<;G<;', close: '<;', className: 'gel-leaf-chip gel-leaf-green' },
            { open: '#<;TU<;', close: '<;', className: 'gel-leaf-chip gel-leaf-turquoise' },
            { open: '#<;T<;', close: '<;', className: 'gel-leaf-chip gel-leaf-teal' },
            { open: '#<;C<;', close: '<;', className: 'gel-leaf-chip gel-leaf-cyan' },
            { open: '#<;B<;', close: '<;', className: 'gel-leaf-chip gel-leaf-blue' },
            { open: '#<;PR<;', close: '<;', className: 'gel-leaf-chip gel-leaf-purple' },
            { open: '#<;PK<;', close: '<;', className: 'gel-leaf-chip gel-leaf-pink' },
            { open: '#<;W<;', close: '<;', className: 'gel-leaf-chip gel-leaf-white' },
            { open: '#<;FG<;', close: '<;', className: 'gel-leaf-chip gel-leaf-fog' },
            { open: '#<;SL<;', close: '<;', className: 'gel-leaf-chip gel-leaf-slate' },
            { open: '#<;BK<;', close: '<;', className: 'gel-leaf-chip gel-leaf-black' },
            { open: '#@;R@;', close: '@;', className: 'gel-sachet-chip gel-sachet-red' },
            { open: '#@;O@;', close: '@;', className: 'gel-sachet-chip gel-sachet-orange' },
            { open: '#@;GL@;', close: '@;', className: 'gel-sachet-chip gel-sachet-gold' },
            { open: '#@;Y@;', close: '@;', className: 'gel-sachet-chip gel-sachet-yellow' },
            { open: '#@;L@;', close: '@;', className: 'gel-sachet-chip gel-sachet-lime' },
            { open: '#@;G@;', close: '@;', className: 'gel-sachet-chip gel-sachet-green' },
            { open: '#@;TU@;', close: '@;', className: 'gel-sachet-chip gel-sachet-turquoise' },
            { open: '#@;T@;', close: '@;', className: 'gel-sachet-chip gel-sachet-teal' },
            { open: '#@;C@;', close: '@;', className: 'gel-sachet-chip gel-sachet-cyan' },
            { open: '#@;B@;', close: '@;', className: 'gel-sachet-chip gel-sachet-blue' },
            { open: '#@;PR@;', close: '@;', className: 'gel-sachet-chip gel-sachet-purple' },
            { open: '#@;PK@;', close: '@;', className: 'gel-sachet-chip gel-sachet-pink' },
            { open: '#@;W@;', close: '@;', className: 'gel-sachet-chip gel-sachet-white' },
            { open: '#@;FG@;', close: '@;', className: 'gel-sachet-chip gel-sachet-fog' },
            { open: '#@;SL@;', close: '@;', className: 'gel-sachet-chip gel-sachet-slate' },
            { open: '#@;BK@;', close: '@;', className: 'gel-sachet-chip gel-sachet-black' },
            { open: '#:,R:,', close: ':,', className: 'gel-satin-chip gel-aero-red' },
            { open: '#:,O:,', close: ':,', className: 'gel-satin-chip gel-aero-orange' },
            { open: '#:,GL:,', close: ':,', className: 'gel-satin-chip gel-aero-gold' },
            { open: '#:,Y:,', close: ':,', className: 'gel-satin-chip gel-aero-yellow' },
            { open: '#:,L:,', close: ':,', className: 'gel-satin-chip gel-aero-lime' },
            { open: '#:,G:,', close: ':,', className: 'gel-satin-chip gel-aero-green' },
            { open: '#:,TU:,', close: ':,', className: 'gel-satin-chip gel-aero-turquoise' },
            { open: '#:,T:,', close: ':,', className: 'gel-satin-chip gel-aero-teal' },
            { open: '#:,C:,', close: ':,', className: 'gel-satin-chip gel-aero-cyan' },
            { open: '#:,B:,', close: ':,', className: 'gel-satin-chip gel-aero-blue' },
            { open: '#:,PR:,', close: ':,', className: 'gel-satin-chip gel-aero-purple' },
            { open: '#:,PK:,', close: ':,', className: 'gel-satin-chip gel-aero-pink' },
            { open: '#:,W:,', close: ':,', className: 'gel-satin-chip gel-aero-white' },
            { open: '#:,FG:,', close: ':,', className: 'gel-satin-chip gel-aero-fog' },
            { open: '#:,SL:,', close: ':,', className: 'gel-satin-chip gel-aero-slate' },
            { open: '#:,BK:,', close: ':,', className: 'gel-satin-chip gel-aero-black' },
            { open: '#;,R;,', close: ';,', className: 'gel-gmist-chip gel-aero-red' },
            { open: '#;,O;,', close: ';,', className: 'gel-gmist-chip gel-aero-orange' },
            { open: '#;,GL;,', close: ';,', className: 'gel-gmist-chip gel-aero-gold' },
            { open: '#;,Y;,', close: ';,', className: 'gel-gmist-chip gel-aero-yellow' },
            { open: '#;,L;,', close: ';,', className: 'gel-gmist-chip gel-aero-lime' },
            { open: '#;,G;,', close: ';,', className: 'gel-gmist-chip gel-aero-green' },
            { open: '#;,TU;,', close: ';,', className: 'gel-gmist-chip gel-aero-turquoise' },
            { open: '#;,T;,', close: ';,', className: 'gel-gmist-chip gel-aero-teal' },
            { open: '#;,C;,', close: ';,', className: 'gel-gmist-chip gel-aero-cyan' },
            { open: '#;,B;,', close: ';,', className: 'gel-gmist-chip gel-aero-blue' },
            { open: '#;,PR;,', close: ';,', className: 'gel-gmist-chip gel-aero-purple' },
            { open: '#;,PK;,', close: ';,', className: 'gel-gmist-chip gel-aero-pink' },
            { open: '#;,W;,', close: ';,', className: 'gel-gmist-chip gel-aero-white' },
            { open: '#;,FG;,', close: ';,', className: 'gel-gmist-chip gel-aero-fog' },
            { open: '#;,SL;,', close: ';,', className: 'gel-gmist-chip gel-aero-slate' },
            { open: '#;,BK;,', close: ';,', className: 'gel-gmist-chip gel-aero-black' },
            { open: '#?,R?,', close: '?,', className: 'gel-glens-chip gel-aero-red' },
            { open: '#?,O?,', close: '?,', className: 'gel-glens-chip gel-aero-orange' },
            { open: '#?,GL?,', close: '?,', className: 'gel-glens-chip gel-aero-gold' },
            { open: '#?,Y?,', close: '?,', className: 'gel-glens-chip gel-aero-yellow' },
            { open: '#?,L?,', close: '?,', className: 'gel-glens-chip gel-aero-lime' },
            { open: '#?,G?,', close: '?,', className: 'gel-glens-chip gel-aero-green' },
            { open: '#?,TU?,', close: '?,', className: 'gel-glens-chip gel-aero-turquoise' },
            { open: '#?,T?,', close: '?,', className: 'gel-glens-chip gel-aero-teal' },
            { open: '#?,C?,', close: '?,', className: 'gel-glens-chip gel-aero-cyan' },
            { open: '#?,B?,', close: '?,', className: 'gel-glens-chip gel-aero-blue' },
            { open: '#?,PR?,', close: '?,', className: 'gel-glens-chip gel-aero-purple' },
            { open: '#?,PK?,', close: '?,', className: 'gel-glens-chip gel-aero-pink' },
            { open: '#?,W?,', close: '?,', className: 'gel-glens-chip gel-aero-white' },
            { open: '#?,FG?,', close: '?,', className: 'gel-glens-chip gel-aero-fog' },
            { open: '#?,SL?,', close: '?,', className: 'gel-glens-chip gel-aero-slate' },
            { open: '#?,BK?,', close: '?,', className: 'gel-glens-chip gel-aero-black' },
            { open: '#|,R|,', close: '|,', className: 'gel-gglass-chip gel-aero-red' },
            { open: '#|,O|,', close: '|,', className: 'gel-gglass-chip gel-aero-orange' },
            { open: '#|,GL|,', close: '|,', className: 'gel-gglass-chip gel-aero-gold' },
            { open: '#|,Y|,', close: '|,', className: 'gel-gglass-chip gel-aero-yellow' },
            { open: '#|,L|,', close: '|,', className: 'gel-gglass-chip gel-aero-lime' },
            { open: '#|,G|,', close: '|,', className: 'gel-gglass-chip gel-aero-green' },
            { open: '#|,TU|,', close: '|,', className: 'gel-gglass-chip gel-aero-turquoise' },
            { open: '#|,T|,', close: '|,', className: 'gel-gglass-chip gel-aero-teal' },
            { open: '#|,C|,', close: '|,', className: 'gel-gglass-chip gel-aero-cyan' },
            { open: '#|,B|,', close: '|,', className: 'gel-gglass-chip gel-aero-blue' },
            { open: '#|,PR|,', close: '|,', className: 'gel-gglass-chip gel-aero-purple' },
            { open: '#|,PK|,', close: '|,', className: 'gel-gglass-chip gel-aero-pink' },
            { open: '#|,W|,', close: '|,', className: 'gel-gglass-chip gel-aero-white' },
            { open: '#|,FG|,', close: '|,', className: 'gel-gglass-chip gel-aero-fog' },
            { open: '#|,SL|,', close: '|,', className: 'gel-gglass-chip gel-aero-slate' },
            { open: '#|,BK|,', close: '|,', className: 'gel-gglass-chip gel-aero-black' },
            { open: '#(,R(,', close: '(,', className: 'gel-gpearl-chip gel-aero-red' },
            { open: '#(,O(,', close: '(,', className: 'gel-gpearl-chip gel-aero-orange' },
            { open: '#(,GL(,', close: '(,', className: 'gel-gpearl-chip gel-aero-gold' },
            { open: '#(,Y(,', close: '(,', className: 'gel-gpearl-chip gel-aero-yellow' },
            { open: '#(,L(,', close: '(,', className: 'gel-gpearl-chip gel-aero-lime' },
            { open: '#(,G(,', close: '(,', className: 'gel-gpearl-chip gel-aero-green' },
            { open: '#(,TU(,', close: '(,', className: 'gel-gpearl-chip gel-aero-turquoise' },
            { open: '#(,T(,', close: '(,', className: 'gel-gpearl-chip gel-aero-teal' },
            { open: '#(,C(,', close: '(,', className: 'gel-gpearl-chip gel-aero-cyan' },
            { open: '#(,B(,', close: '(,', className: 'gel-gpearl-chip gel-aero-blue' },
            { open: '#(,PR(,', close: '(,', className: 'gel-gpearl-chip gel-aero-purple' },
            { open: '#(,PK(,', close: '(,', className: 'gel-gpearl-chip gel-aero-pink' },
            { open: '#(,W(,', close: '(,', className: 'gel-gpearl-chip gel-aero-white' },
            { open: '#(,FG(,', close: '(,', className: 'gel-gpearl-chip gel-aero-fog' },
            { open: '#(,SL(,', close: '(,', className: 'gel-gpearl-chip gel-aero-slate' },
            { open: '#(,BK(,', close: '(,', className: 'gel-gpearl-chip gel-aero-black' },
            { open: '#/,R/,', close: '/,', className: 'gel-gpool-chip gel-aero-red' },
            { open: '#/,O/,', close: '/,', className: 'gel-gpool-chip gel-aero-orange' },
            { open: '#/,GL/,', close: '/,', className: 'gel-gpool-chip gel-aero-gold' },
            { open: '#/,Y/,', close: '/,', className: 'gel-gpool-chip gel-aero-yellow' },
            { open: '#/,L/,', close: '/,', className: 'gel-gpool-chip gel-aero-lime' },
            { open: '#/,G/,', close: '/,', className: 'gel-gpool-chip gel-aero-green' },
            { open: '#/,TU/,', close: '/,', className: 'gel-gpool-chip gel-aero-turquoise' },
            { open: '#/,T/,', close: '/,', className: 'gel-gpool-chip gel-aero-teal' },
            { open: '#/,C/,', close: '/,', className: 'gel-gpool-chip gel-aero-cyan' },
            { open: '#/,B/,', close: '/,', className: 'gel-gpool-chip gel-aero-blue' },
            { open: '#/,PR/,', close: '/,', className: 'gel-gpool-chip gel-aero-purple' },
            { open: '#/,PK/,', close: '/,', className: 'gel-gpool-chip gel-aero-pink' },
            { open: '#/,W/,', close: '/,', className: 'gel-gpool-chip gel-aero-white' },
            { open: '#/,FG/,', close: '/,', className: 'gel-gpool-chip gel-aero-fog' },
            { open: '#/,SL/,', close: '/,', className: 'gel-gpool-chip gel-aero-slate' },
            { open: '#/,BK/,', close: '/,', className: 'gel-gpool-chip gel-aero-black' },
            { open: '#_,R_,', close: '_,', className: 'gel-gwave-chip gel-aero-red' },
            { open: '#_,O_,', close: '_,', className: 'gel-gwave-chip gel-aero-orange' },
            { open: '#_,GL_,', close: '_,', className: 'gel-gwave-chip gel-aero-gold' },
            { open: '#_,Y_,', close: '_,', className: 'gel-gwave-chip gel-aero-yellow' },
            { open: '#_,L_,', close: '_,', className: 'gel-gwave-chip gel-aero-lime' },
            { open: '#_,G_,', close: '_,', className: 'gel-gwave-chip gel-aero-green' },
            { open: '#_,TU_,', close: '_,', className: 'gel-gwave-chip gel-aero-turquoise' },
            { open: '#_,T_,', close: '_,', className: 'gel-gwave-chip gel-aero-teal' },
            { open: '#_,C_,', close: '_,', className: 'gel-gwave-chip gel-aero-cyan' },
            { open: '#_,B_,', close: '_,', className: 'gel-gwave-chip gel-aero-blue' },
            { open: '#_,PR_,', close: '_,', className: 'gel-gwave-chip gel-aero-purple' },
            { open: '#_,PK_,', close: '_,', className: 'gel-gwave-chip gel-aero-pink' },
            { open: '#_,W_,', close: '_,', className: 'gel-gwave-chip gel-aero-white' },
            { open: '#_,FG_,', close: '_,', className: 'gel-gwave-chip gel-aero-fog' },
            { open: '#_,SL_,', close: '_,', className: 'gel-gwave-chip gel-aero-slate' },
            { open: '#_,BK_,', close: '_,', className: 'gel-gwave-chip gel-aero-black' },
            { open: '#<,R<,', close: '<,', className: 'gel-gfrost-chip gel-aero-red' },
            { open: '#<,O<,', close: '<,', className: 'gel-gfrost-chip gel-aero-orange' },
            { open: '#<,GL<,', close: '<,', className: 'gel-gfrost-chip gel-aero-gold' },
            { open: '#<,Y<,', close: '<,', className: 'gel-gfrost-chip gel-aero-yellow' },
            { open: '#<,L<,', close: '<,', className: 'gel-gfrost-chip gel-aero-lime' },
            { open: '#<,G<,', close: '<,', className: 'gel-gfrost-chip gel-aero-green' },
            { open: '#<,TU<,', close: '<,', className: 'gel-gfrost-chip gel-aero-turquoise' },
            { open: '#<,T<,', close: '<,', className: 'gel-gfrost-chip gel-aero-teal' },
            { open: '#<,C<,', close: '<,', className: 'gel-gfrost-chip gel-aero-cyan' },
            { open: '#<,B<,', close: '<,', className: 'gel-gfrost-chip gel-aero-blue' },
            { open: '#<,PR<,', close: '<,', className: 'gel-gfrost-chip gel-aero-purple' },
            { open: '#<,PK<,', close: '<,', className: 'gel-gfrost-chip gel-aero-pink' },
            { open: '#<,W<,', close: '<,', className: 'gel-gfrost-chip gel-aero-white' },
            { open: '#<,FG<,', close: '<,', className: 'gel-gfrost-chip gel-aero-fog' },
            { open: '#<,SL<,', close: '<,', className: 'gel-gfrost-chip gel-aero-slate' },
            { open: '#<,BK<,', close: '<,', className: 'gel-gfrost-chip gel-aero-black' },
            { open: '#>,R>,', close: '>,', className: 'gel-halo-chip gel-aero-red' },
            { open: '#>,O>,', close: '>,', className: 'gel-halo-chip gel-aero-orange' },
            { open: '#>,GL>,', close: '>,', className: 'gel-halo-chip gel-aero-gold' },
            { open: '#>,Y>,', close: '>,', className: 'gel-halo-chip gel-aero-yellow' },
            { open: '#>,L>,', close: '>,', className: 'gel-halo-chip gel-aero-lime' },
            { open: '#>,G>,', close: '>,', className: 'gel-halo-chip gel-aero-green' },
            { open: '#>,TU>,', close: '>,', className: 'gel-halo-chip gel-aero-turquoise' },
            { open: '#>,T>,', close: '>,', className: 'gel-halo-chip gel-aero-teal' },
            { open: '#>,C>,', close: '>,', className: 'gel-halo-chip gel-aero-cyan' },
            { open: '#>,B>,', close: '>,', className: 'gel-halo-chip gel-aero-blue' },
            { open: '#>,PR>,', close: '>,', className: 'gel-halo-chip gel-aero-purple' },
            { open: '#>,PK>,', close: '>,', className: 'gel-halo-chip gel-aero-pink' },
            { open: '#>,W>,', close: '>,', className: 'gel-halo-chip gel-aero-white' },
            { open: '#>,FG>,', close: '>,', className: 'gel-halo-chip gel-aero-fog' },
            { open: '#>,SL>,', close: '>,', className: 'gel-halo-chip gel-aero-slate' },
            { open: '#>,BK>,', close: '>,', className: 'gel-halo-chip gel-aero-black' },
            { open: '#-,R-,', close: '-,', className: 'gel-cell-chip gel-aero-red' },
            { open: '#-,O-,', close: '-,', className: 'gel-cell-chip gel-aero-orange' },
            { open: '#-,GL-,', close: '-,', className: 'gel-cell-chip gel-aero-gold' },
            { open: '#-,Y-,', close: '-,', className: 'gel-cell-chip gel-aero-yellow' },
            { open: '#-,L-,', close: '-,', className: 'gel-cell-chip gel-aero-lime' },
            { open: '#-,G-,', close: '-,', className: 'gel-cell-chip gel-aero-green' },
            { open: '#-,TU-,', close: '-,', className: 'gel-cell-chip gel-aero-turquoise' },
            { open: '#-,T-,', close: '-,', className: 'gel-cell-chip gel-aero-teal' },
            { open: '#-,C-,', close: '-,', className: 'gel-cell-chip gel-aero-cyan' },
            { open: '#-,B-,', close: '-,', className: 'gel-cell-chip gel-aero-blue' },
            { open: '#-,PR-,', close: '-,', className: 'gel-cell-chip gel-aero-purple' },
            { open: '#-,PK-,', close: '-,', className: 'gel-cell-chip gel-aero-pink' },
            { open: '#-,W-,', close: '-,', className: 'gel-cell-chip gel-aero-white' },
            { open: '#-,FG-,', close: '-,', className: 'gel-cell-chip gel-aero-fog' },
            { open: '#-,SL-,', close: '-,', className: 'gel-cell-chip gel-aero-slate' },
            { open: '#-,BK-,', close: '-,', className: 'gel-cell-chip gel-aero-black' },
            { open: '#.,R.,', close: '.,', className: 'gel-flow-chip gel-aero-red' },
            { open: '#.,O.,', close: '.,', className: 'gel-flow-chip gel-aero-orange' },
            { open: '#.,GL.,', close: '.,', className: 'gel-flow-chip gel-aero-gold' },
            { open: '#.,Y.,', close: '.,', className: 'gel-flow-chip gel-aero-yellow' },
            { open: '#.,L.,', close: '.,', className: 'gel-flow-chip gel-aero-lime' },
            { open: '#.,G.,', close: '.,', className: 'gel-flow-chip gel-aero-green' },
            { open: '#.,TU.,', close: '.,', className: 'gel-flow-chip gel-aero-turquoise' },
            { open: '#.,T.,', close: '.,', className: 'gel-flow-chip gel-aero-teal' },
            { open: '#.,C.,', close: '.,', className: 'gel-flow-chip gel-aero-cyan' },
            { open: '#.,B.,', close: '.,', className: 'gel-flow-chip gel-aero-blue' },
            { open: '#.,PR.,', close: '.,', className: 'gel-flow-chip gel-aero-purple' },
            { open: '#.,PK.,', close: '.,', className: 'gel-flow-chip gel-aero-pink' },
            { open: '#.,W.,', close: '.,', className: 'gel-flow-chip gel-aero-white' },
            { open: '#.,FG.,', close: '.,', className: 'gel-flow-chip gel-aero-fog' },
            { open: '#.,SL.,', close: '.,', className: 'gel-flow-chip gel-aero-slate' },
            { open: '#.,BK.,', close: '.,', className: 'gel-flow-chip gel-aero-black' },
            { open: '#=,R=,', close: '=,', className: 'gel-gdew-chip gel-aero-red' },
            { open: '#=,O=,', close: '=,', className: 'gel-gdew-chip gel-aero-orange' },
            { open: '#=,GL=,', close: '=,', className: 'gel-gdew-chip gel-aero-gold' },
            { open: '#=,Y=,', close: '=,', className: 'gel-gdew-chip gel-aero-yellow' },
            { open: '#=,L=,', close: '=,', className: 'gel-gdew-chip gel-aero-lime' },
            { open: '#=,G=,', close: '=,', className: 'gel-gdew-chip gel-aero-green' },
            { open: '#=,TU=,', close: '=,', className: 'gel-gdew-chip gel-aero-turquoise' },
            { open: '#=,T=,', close: '=,', className: 'gel-gdew-chip gel-aero-teal' },
            { open: '#=,C=,', close: '=,', className: 'gel-gdew-chip gel-aero-cyan' },
            { open: '#=,B=,', close: '=,', className: 'gel-gdew-chip gel-aero-blue' },
            { open: '#=,PR=,', close: '=,', className: 'gel-gdew-chip gel-aero-purple' },
            { open: '#=,PK=,', close: '=,', className: 'gel-gdew-chip gel-aero-pink' },
            { open: '#=,W=,', close: '=,', className: 'gel-gdew-chip gel-aero-white' },
            { open: '#=,FG=,', close: '=,', className: 'gel-gdew-chip gel-aero-fog' },
            { open: '#=,SL=,', close: '=,', className: 'gel-gdew-chip gel-aero-slate' },
            { open: '#=,BK=,', close: '=,', className: 'gel-gdew-chip gel-aero-black' },
            { open: '#~,R~,', close: '~,', className: 'gel-gair-chip gel-aero-red' },
            { open: '#~,O~,', close: '~,', className: 'gel-gair-chip gel-aero-orange' },
            { open: '#~,GL~,', close: '~,', className: 'gel-gair-chip gel-aero-gold' },
            { open: '#~,Y~,', close: '~,', className: 'gel-gair-chip gel-aero-yellow' },
            { open: '#~,L~,', close: '~,', className: 'gel-gair-chip gel-aero-lime' },
            { open: '#~,G~,', close: '~,', className: 'gel-gair-chip gel-aero-green' },
            { open: '#~,TU~,', close: '~,', className: 'gel-gair-chip gel-aero-turquoise' },
            { open: '#~,T~,', close: '~,', className: 'gel-gair-chip gel-aero-teal' },
            { open: '#~,C~,', close: '~,', className: 'gel-gair-chip gel-aero-cyan' },
            { open: '#~,B~,', close: '~,', className: 'gel-gair-chip gel-aero-blue' },
            { open: '#~,PR~,', close: '~,', className: 'gel-gair-chip gel-aero-purple' },
            { open: '#~,PK~,', close: '~,', className: 'gel-gair-chip gel-aero-pink' },
            { open: '#~,W~,', close: '~,', className: 'gel-gair-chip gel-aero-white' },
            { open: '#~,FG~,', close: '~,', className: 'gel-gair-chip gel-aero-fog' },
            { open: '#~,SL~,', close: '~,', className: 'gel-gair-chip gel-aero-slate' },
            { open: '#~,BK~,', close: '~,', className: 'gel-gair-chip gel-aero-black' },
            { open: '#%,R%,', close: '%,', className: 'gel-pearl-chip gel-aero-red' },
            { open: '#%,O%,', close: '%,', className: 'gel-pearl-chip gel-aero-orange' },
            { open: '#%,GL%,', close: '%,', className: 'gel-pearl-chip gel-aero-gold' },
            { open: '#%,Y%,', close: '%,', className: 'gel-pearl-chip gel-aero-yellow' },
            { open: '#%,L%,', close: '%,', className: 'gel-pearl-chip gel-aero-lime' },
            { open: '#%,G%,', close: '%,', className: 'gel-pearl-chip gel-aero-green' },
            { open: '#%,TU%,', close: '%,', className: 'gel-pearl-chip gel-aero-turquoise' },
            { open: '#%,T%,', close: '%,', className: 'gel-pearl-chip gel-aero-teal' },
            { open: '#%,C%,', close: '%,', className: 'gel-pearl-chip gel-aero-cyan' },
            { open: '#%,B%,', close: '%,', className: 'gel-pearl-chip gel-aero-blue' },
            { open: '#%,PR%,', close: '%,', className: 'gel-pearl-chip gel-aero-purple' },
            { open: '#%,PK%,', close: '%,', className: 'gel-pearl-chip gel-aero-pink' },
            { open: '#%,W%,', close: '%,', className: 'gel-pearl-chip gel-aero-white' },
            { open: '#%,FG%,', close: '%,', className: 'gel-pearl-chip gel-aero-fog' },
            { open: '#%,SL%,', close: '%,', className: 'gel-pearl-chip gel-aero-slate' },
            { open: '#%,BK%,', close: '%,', className: 'gel-pearl-chip gel-aero-black' },
            { open: '#&,R&,', close: '&,', className: 'gel-peppermint-chip gel-aero-red' },
            { open: '#&,O&,', close: '&,', className: 'gel-peppermint-chip gel-aero-orange' },
            { open: '#&,GL&,', close: '&,', className: 'gel-peppermint-chip gel-aero-gold' },
            { open: '#&,Y&,', close: '&,', className: 'gel-peppermint-chip gel-aero-yellow' },
            { open: '#&,L&,', close: '&,', className: 'gel-peppermint-chip gel-aero-lime' },
            { open: '#&,G&,', close: '&,', className: 'gel-peppermint-chip gel-aero-green' },
            { open: '#&,TU&,', close: '&,', className: 'gel-peppermint-chip gel-aero-turquoise' },
            { open: '#&,T&,', close: '&,', className: 'gel-peppermint-chip gel-aero-teal' },
            { open: '#&,C&,', close: '&,', className: 'gel-peppermint-chip gel-aero-cyan' },
            { open: '#&,B&,', close: '&,', className: 'gel-peppermint-chip gel-aero-blue' },
            { open: '#&,PR&,', close: '&,', className: 'gel-peppermint-chip gel-aero-purple' },
            { open: '#&,PK&,', close: '&,', className: 'gel-peppermint-chip gel-aero-pink' },
            { open: '#&,W&,', close: '&,', className: 'gel-peppermint-chip gel-aero-white' },
            { open: '#&,FG&,', close: '&,', className: 'gel-peppermint-chip gel-aero-fog' },
            { open: '#&,SL&,', close: '&,', className: 'gel-peppermint-chip gel-aero-slate' },
            { open: '#&,BK&,', close: '&,', className: 'gel-peppermint-chip gel-aero-black' },
            { open: '#^,R^,', close: '^,', className: 'gel-neon-chip gel-aero-red' },
            { open: '#^,O^,', close: '^,', className: 'gel-neon-chip gel-aero-orange' },
            { open: '#^,GL^,', close: '^,', className: 'gel-neon-chip gel-aero-gold' },
            { open: '#^,Y^,', close: '^,', className: 'gel-neon-chip gel-aero-yellow' },
            { open: '#^,L^,', close: '^,', className: 'gel-neon-chip gel-aero-lime' },
            { open: '#^,G^,', close: '^,', className: 'gel-neon-chip gel-aero-green' },
            { open: '#^,TU^,', close: '^,', className: 'gel-neon-chip gel-aero-turquoise' },
            { open: '#^,T^,', close: '^,', className: 'gel-neon-chip gel-aero-teal' },
            { open: '#^,C^,', close: '^,', className: 'gel-neon-chip gel-aero-cyan' },
            { open: '#^,B^,', close: '^,', className: 'gel-neon-chip gel-aero-blue' },
            { open: '#^,PR^,', close: '^,', className: 'gel-neon-chip gel-aero-purple' },
            { open: '#^,PK^,', close: '^,', className: 'gel-neon-chip gel-aero-pink' },
            { open: '#^,W^,', close: '^,', className: 'gel-neon-chip gel-aero-white' },
            { open: '#^,FG^,', close: '^,', className: 'gel-neon-chip gel-aero-fog' },
            { open: '#^,SL^,', close: '^,', className: 'gel-neon-chip gel-aero-slate' },
            { open: '#^,BK^,', close: '^,', className: 'gel-neon-chip gel-aero-black' },
            { open: '#+,R+,', close: '+,', className: 'gel-facet-chip gel-aero-red' },
            { open: '#+,O+,', close: '+,', className: 'gel-facet-chip gel-aero-orange' },
            { open: '#+,GL+,', close: '+,', className: 'gel-facet-chip gel-aero-gold' },
            { open: '#+,Y+,', close: '+,', className: 'gel-facet-chip gel-aero-yellow' },
            { open: '#+,L+,', close: '+,', className: 'gel-facet-chip gel-aero-lime' },
            { open: '#+,G+,', close: '+,', className: 'gel-facet-chip gel-aero-green' },
            { open: '#+,TU+,', close: '+,', className: 'gel-facet-chip gel-aero-turquoise' },
            { open: '#+,T+,', close: '+,', className: 'gel-facet-chip gel-aero-teal' },
            { open: '#+,C+,', close: '+,', className: 'gel-facet-chip gel-aero-cyan' },
            { open: '#+,B+,', close: '+,', className: 'gel-facet-chip gel-aero-blue' },
            { open: '#+,PR+,', close: '+,', className: 'gel-facet-chip gel-aero-purple' },
            { open: '#+,PK+,', close: '+,', className: 'gel-facet-chip gel-aero-pink' },
            { open: '#+,W+,', close: '+,', className: 'gel-facet-chip gel-aero-white' },
            { open: '#+,FG+,', close: '+,', className: 'gel-facet-chip gel-aero-fog' },
            { open: '#+,SL+,', close: '+,', className: 'gel-facet-chip gel-aero-slate' },
            { open: '#+,BK+,', close: '+,', className: 'gel-facet-chip gel-aero-black' },
            { open: '#!,R!,', close: '!,', className: 'gel-lumen-chip gel-aero-red' },
            { open: '#!,O!,', close: '!,', className: 'gel-lumen-chip gel-aero-orange' },
            { open: '#!,GL!,', close: '!,', className: 'gel-lumen-chip gel-aero-gold' },
            { open: '#!,Y!,', close: '!,', className: 'gel-lumen-chip gel-aero-yellow' },
            { open: '#!,L!,', close: '!,', className: 'gel-lumen-chip gel-aero-lime' },
            { open: '#!,G!,', close: '!,', className: 'gel-lumen-chip gel-aero-green' },
            { open: '#!,TU!,', close: '!,', className: 'gel-lumen-chip gel-aero-turquoise' },
            { open: '#!,T!,', close: '!,', className: 'gel-lumen-chip gel-aero-teal' },
            { open: '#!,C!,', close: '!,', className: 'gel-lumen-chip gel-aero-cyan' },
            { open: '#!,B!,', close: '!,', className: 'gel-lumen-chip gel-aero-blue' },
            { open: '#!,PR!,', close: '!,', className: 'gel-lumen-chip gel-aero-purple' },
            { open: '#!,PK!,', close: '!,', className: 'gel-lumen-chip gel-aero-pink' },
            { open: '#!,W!,', close: '!,', className: 'gel-lumen-chip gel-aero-white' },
            { open: '#!,FG!,', close: '!,', className: 'gel-lumen-chip gel-aero-fog' },
            { open: '#!,SL!,', close: '!,', className: 'gel-lumen-chip gel-aero-slate' },
            { open: '#!,BK!,', close: '!,', className: 'gel-lumen-chip gel-aero-black' },
            { open: '#*,R*,', close: '*,', className: 'gel-sunray-chip gel-aero-red' },
            { open: '#*,O*,', close: '*,', className: 'gel-sunray-chip gel-aero-orange' },
            { open: '#*,GL*,', close: '*,', className: 'gel-sunray-chip gel-aero-gold' },
            { open: '#*,Y*,', close: '*,', className: 'gel-sunray-chip gel-aero-yellow' },
            { open: '#*,L*,', close: '*,', className: 'gel-sunray-chip gel-aero-lime' },
            { open: '#*,G*,', close: '*,', className: 'gel-sunray-chip gel-aero-green' },
            { open: '#*,TU*,', close: '*,', className: 'gel-sunray-chip gel-aero-turquoise' },
            { open: '#*,T*,', close: '*,', className: 'gel-sunray-chip gel-aero-teal' },
            { open: '#*,C*,', close: '*,', className: 'gel-sunray-chip gel-aero-cyan' },
            { open: '#*,B*,', close: '*,', className: 'gel-sunray-chip gel-aero-blue' },
            { open: '#*,PR*,', close: '*,', className: 'gel-sunray-chip gel-aero-purple' },
            { open: '#*,PK*,', close: '*,', className: 'gel-sunray-chip gel-aero-pink' },
            { open: '#*,W*,', close: '*,', className: 'gel-sunray-chip gel-aero-white' },
            { open: '#*,FG*,', close: '*,', className: 'gel-sunray-chip gel-aero-fog' },
            { open: '#*,SL*,', close: '*,', className: 'gel-sunray-chip gel-aero-slate' },
            { open: '#*,BK*,', close: '*,', className: 'gel-sunray-chip gel-aero-black' },
            { open: '#^;R^;', close: '^;', className: 'gel-gleam-chip gel-aero-red' },
            { open: '#^;O^;', close: '^;', className: 'gel-gleam-chip gel-aero-orange' },
            { open: '#^;GL^;', close: '^;', className: 'gel-gleam-chip gel-aero-gold' },
            { open: '#^;Y^;', close: '^;', className: 'gel-gleam-chip gel-aero-yellow' },
            { open: '#^;L^;', close: '^;', className: 'gel-gleam-chip gel-aero-lime' },
            { open: '#^;G^;', close: '^;', className: 'gel-gleam-chip gel-aero-green' },
            { open: '#^;TU^;', close: '^;', className: 'gel-gleam-chip gel-aero-turquoise' },
            { open: '#^;T^;', close: '^;', className: 'gel-gleam-chip gel-aero-teal' },
            { open: '#^;C^;', close: '^;', className: 'gel-gleam-chip gel-aero-cyan' },
            { open: '#^;B^;', close: '^;', className: 'gel-gleam-chip gel-aero-blue' },
            { open: '#^;PR^;', close: '^;', className: 'gel-gleam-chip gel-aero-purple' },
            { open: '#^;PK^;', close: '^;', className: 'gel-gleam-chip gel-aero-pink' },
            { open: '#^;W^;', close: '^;', className: 'gel-gleam-chip gel-aero-white' },
            { open: '#^;FG^;', close: '^;', className: 'gel-gleam-chip gel-aero-fog' },
            { open: '#^;SL^;', close: '^;', className: 'gel-gleam-chip gel-aero-slate' },
            { open: '#^;BK^;', close: '^;', className: 'gel-gleam-chip gel-aero-black' },
            { open: '#&;R&;', close: '&;', className: 'gel-crescent-chip gel-aero-red' },
            { open: '#&;O&;', close: '&;', className: 'gel-crescent-chip gel-aero-orange' },
            { open: '#&;GL&;', close: '&;', className: 'gel-crescent-chip gel-aero-gold' },
            { open: '#&;Y&;', close: '&;', className: 'gel-crescent-chip gel-aero-yellow' },
            { open: '#&;L&;', close: '&;', className: 'gel-crescent-chip gel-aero-lime' },
            { open: '#&;G&;', close: '&;', className: 'gel-crescent-chip gel-aero-green' },
            { open: '#&;TU&;', close: '&;', className: 'gel-crescent-chip gel-aero-turquoise' },
            { open: '#&;T&;', close: '&;', className: 'gel-crescent-chip gel-aero-teal' },
            { open: '#&;C&;', close: '&;', className: 'gel-crescent-chip gel-aero-cyan' },
            { open: '#&;B&;', close: '&;', className: 'gel-crescent-chip gel-aero-blue' },
            { open: '#&;PR&;', close: '&;', className: 'gel-crescent-chip gel-aero-purple' },
            { open: '#&;PK&;', close: '&;', className: 'gel-crescent-chip gel-aero-pink' },
            { open: '#&;W&;', close: '&;', className: 'gel-crescent-chip gel-aero-white' },
            { open: '#&;FG&;', close: '&;', className: 'gel-crescent-chip gel-aero-fog' },
            { open: '#&;SL&;', close: '&;', className: 'gel-crescent-chip gel-aero-slate' },
            { open: '#&;BK&;', close: '&;', className: 'gel-crescent-chip gel-aero-black' },
            { open: '#%;R%;', close: '%;', className: 'gel-cabochon-chip gel-aero-red' },
            { open: '#%;O%;', close: '%;', className: 'gel-cabochon-chip gel-aero-orange' },
            { open: '#%;GL%;', close: '%;', className: 'gel-cabochon-chip gel-aero-gold' },
            { open: '#%;Y%;', close: '%;', className: 'gel-cabochon-chip gel-aero-yellow' },
            { open: '#%;L%;', close: '%;', className: 'gel-cabochon-chip gel-aero-lime' },
            { open: '#%;G%;', close: '%;', className: 'gel-cabochon-chip gel-aero-green' },
            { open: '#%;TU%;', close: '%;', className: 'gel-cabochon-chip gel-aero-turquoise' },
            { open: '#%;T%;', close: '%;', className: 'gel-cabochon-chip gel-aero-teal' },
            { open: '#%;C%;', close: '%;', className: 'gel-cabochon-chip gel-aero-cyan' },
            { open: '#%;B%;', close: '%;', className: 'gel-cabochon-chip gel-aero-blue' },
            { open: '#%;PR%;', close: '%;', className: 'gel-cabochon-chip gel-aero-purple' },
            { open: '#%;PK%;', close: '%;', className: 'gel-cabochon-chip gel-aero-pink' },
            { open: '#%;W%;', close: '%;', className: 'gel-cabochon-chip gel-aero-white' },
            { open: '#%;FG%;', close: '%;', className: 'gel-cabochon-chip gel-aero-fog' },
            { open: '#%;SL%;', close: '%;', className: 'gel-cabochon-chip gel-aero-slate' },
            { open: '#%;BK%;', close: '%;', className: 'gel-cabochon-chip gel-aero-black' },
            { open: '#+;R+;', close: '+;', className: 'gel-glassbar-chip gel-aero-red' },
            { open: '#+;O+;', close: '+;', className: 'gel-glassbar-chip gel-aero-orange' },
            { open: '#+;GL+;', close: '+;', className: 'gel-glassbar-chip gel-aero-gold' },
            { open: '#+;Y+;', close: '+;', className: 'gel-glassbar-chip gel-aero-yellow' },
            { open: '#+;L+;', close: '+;', className: 'gel-glassbar-chip gel-aero-lime' },
            { open: '#+;G+;', close: '+;', className: 'gel-glassbar-chip gel-aero-green' },
            { open: '#+;TU+;', close: '+;', className: 'gel-glassbar-chip gel-aero-turquoise' },
            { open: '#+;T+;', close: '+;', className: 'gel-glassbar-chip gel-aero-teal' },
            { open: '#+;C+;', close: '+;', className: 'gel-glassbar-chip gel-aero-cyan' },
            { open: '#+;B+;', close: '+;', className: 'gel-glassbar-chip gel-aero-blue' },
            { open: '#+;PR+;', close: '+;', className: 'gel-glassbar-chip gel-aero-purple' },
            { open: '#+;PK+;', close: '+;', className: 'gel-glassbar-chip gel-aero-pink' },
            { open: '#+;W+;', close: '+;', className: 'gel-glassbar-chip gel-aero-white' },
            { open: '#+;FG+;', close: '+;', className: 'gel-glassbar-chip gel-aero-fog' },
            { open: '#+;SL+;', close: '+;', className: 'gel-glassbar-chip gel-aero-slate' },
            { open: '#+;BK+;', close: '+;', className: 'gel-glassbar-chip gel-aero-black' },
            { open: '#!;R!;', close: '!;', className: 'gel-glimmer-chip gel-aero-red' },
            { open: '#!;O!;', close: '!;', className: 'gel-glimmer-chip gel-aero-orange' },
            { open: '#!;GL!;', close: '!;', className: 'gel-glimmer-chip gel-aero-gold' },
            { open: '#!;Y!;', close: '!;', className: 'gel-glimmer-chip gel-aero-yellow' },
            { open: '#!;L!;', close: '!;', className: 'gel-glimmer-chip gel-aero-lime' },
            { open: '#!;G!;', close: '!;', className: 'gel-glimmer-chip gel-aero-green' },
            { open: '#!;TU!;', close: '!;', className: 'gel-glimmer-chip gel-aero-turquoise' },
            { open: '#!;T!;', close: '!;', className: 'gel-glimmer-chip gel-aero-teal' },
            { open: '#!;C!;', close: '!;', className: 'gel-glimmer-chip gel-aero-cyan' },
            { open: '#!;B!;', close: '!;', className: 'gel-glimmer-chip gel-aero-blue' },
            { open: '#!;PR!;', close: '!;', className: 'gel-glimmer-chip gel-aero-purple' },
            { open: '#!;PK!;', close: '!;', className: 'gel-glimmer-chip gel-aero-pink' },
            { open: '#!;W!;', close: '!;', className: 'gel-glimmer-chip gel-aero-white' },
            { open: '#!;FG!;', close: '!;', className: 'gel-glimmer-chip gel-aero-fog' },
            { open: '#!;SL!;', close: '!;', className: 'gel-glimmer-chip gel-aero-slate' },
            { open: '#!;BK!;', close: '!;', className: 'gel-glimmer-chip gel-aero-black' },
            { open: '#:;R:;', close: ':;', className: 'gel-visor-chip gel-aero-red' },
            { open: '#:;O:;', close: ':;', className: 'gel-visor-chip gel-aero-orange' },
            { open: '#:;GL:;', close: ':;', className: 'gel-visor-chip gel-aero-gold' },
            { open: '#:;Y:;', close: ':;', className: 'gel-visor-chip gel-aero-yellow' },
            { open: '#:;L:;', close: ':;', className: 'gel-visor-chip gel-aero-lime' },
            { open: '#:;G:;', close: ':;', className: 'gel-visor-chip gel-aero-green' },
            { open: '#:;TU:;', close: ':;', className: 'gel-visor-chip gel-aero-turquoise' },
            { open: '#:;T:;', close: ':;', className: 'gel-visor-chip gel-aero-teal' },
            { open: '#:;C:;', close: ':;', className: 'gel-visor-chip gel-aero-cyan' },
            { open: '#:;B:;', close: ':;', className: 'gel-visor-chip gel-aero-blue' },
            { open: '#:;PR:;', close: ':;', className: 'gel-visor-chip gel-aero-purple' },
            { open: '#:;PK:;', close: ':;', className: 'gel-visor-chip gel-aero-pink' },
            { open: '#:;W:;', close: ':;', className: 'gel-visor-chip gel-aero-white' },
            { open: '#:;FG:;', close: ':;', className: 'gel-visor-chip gel-aero-fog' },
            { open: '#:;SL:;', close: ':;', className: 'gel-visor-chip gel-aero-slate' },
            { open: '#:;BK:;', close: ':;', className: 'gel-visor-chip gel-aero-black' },
            { open: '#||R||', close: '||', className: 'gel-dewdrop-chip gel-aero-red' },
            { open: '#||O||', close: '||', className: 'gel-dewdrop-chip gel-aero-orange' },
            { open: '#||GL||', close: '||', className: 'gel-dewdrop-chip gel-aero-gold' },
            { open: '#||Y||', close: '||', className: 'gel-dewdrop-chip gel-aero-yellow' },
            { open: '#||L||', close: '||', className: 'gel-dewdrop-chip gel-aero-lime' },
            { open: '#||G||', close: '||', className: 'gel-dewdrop-chip gel-aero-green' },
            { open: '#||TU||', close: '||', className: 'gel-dewdrop-chip gel-aero-turquoise' },
            { open: '#||T||', close: '||', className: 'gel-dewdrop-chip gel-aero-teal' },
            { open: '#||C||', close: '||', className: 'gel-dewdrop-chip gel-aero-cyan' },
            { open: '#||B||', close: '||', className: 'gel-dewdrop-chip gel-aero-blue' },
            { open: '#||PR||', close: '||', className: 'gel-dewdrop-chip gel-aero-purple' },
            { open: '#||PK||', close: '||', className: 'gel-dewdrop-chip gel-aero-pink' },
            { open: '#||W||', close: '||', className: 'gel-dewdrop-chip gel-aero-white' },
            { open: '#||FG||', close: '||', className: 'gel-dewdrop-chip gel-aero-fog' },
            { open: '#||SL||', close: '||', className: 'gel-dewdrop-chip gel-aero-slate' },
            { open: '#||BK||', close: '||', className: 'gel-dewdrop-chip gel-aero-black' },
            { open: '#==R==', close: '==', className: 'gel-chrome-chip gel-aero-red' },
            { open: '#==O==', close: '==', className: 'gel-chrome-chip gel-aero-orange' },
            { open: '#==GL==', close: '==', className: 'gel-chrome-chip gel-aero-gold' },
            { open: '#==Y==', close: '==', className: 'gel-chrome-chip gel-aero-yellow' },
            { open: '#==L==', close: '==', className: 'gel-chrome-chip gel-aero-lime' },
            { open: '#==G==', close: '==', className: 'gel-chrome-chip gel-aero-green' },
            { open: '#==TU==', close: '==', className: 'gel-chrome-chip gel-aero-turquoise' },
            { open: '#==T==', close: '==', className: 'gel-chrome-chip gel-aero-teal' },
            { open: '#==C==', close: '==', className: 'gel-chrome-chip gel-aero-cyan' },
            { open: '#==B==', close: '==', className: 'gel-chrome-chip gel-aero-blue' },
            { open: '#==PR==', close: '==', className: 'gel-chrome-chip gel-aero-purple' },
            { open: '#==PK==', close: '==', className: 'gel-chrome-chip gel-aero-pink' },
            { open: '#==W==', close: '==', className: 'gel-chrome-chip gel-aero-white' },
            { open: '#==FG==', close: '==', className: 'gel-chrome-chip gel-aero-fog' },
            { open: '#==SL==', close: '==', className: 'gel-chrome-chip gel-aero-slate' },
            { open: '#==BK==', close: '==', className: 'gel-chrome-chip gel-aero-black' },
            { open: '#<<R<<', close: '<<', className: 'gel-gem-chip gel-aero-red' },
            { open: '#<<O<<', close: '<<', className: 'gel-gem-chip gel-aero-orange' },
            { open: '#<<GL<<', close: '<<', className: 'gel-gem-chip gel-aero-gold' },
            { open: '#<<Y<<', close: '<<', className: 'gel-gem-chip gel-aero-yellow' },
            { open: '#<<L<<', close: '<<', className: 'gel-gem-chip gel-aero-lime' },
            { open: '#<<G<<', close: '<<', className: 'gel-gem-chip gel-aero-green' },
            { open: '#<<TU<<', close: '<<', className: 'gel-gem-chip gel-aero-turquoise' },
            { open: '#<<T<<', close: '<<', className: 'gel-gem-chip gel-aero-teal' },
            { open: '#<<C<<', close: '<<', className: 'gel-gem-chip gel-aero-cyan' },
            { open: '#<<B<<', close: '<<', className: 'gel-gem-chip gel-aero-blue' },
            { open: '#<<PR<<', close: '<<', className: 'gel-gem-chip gel-aero-purple' },
            { open: '#<<PK<<', close: '<<', className: 'gel-gem-chip gel-aero-pink' },
            { open: '#<<W<<', close: '<<', className: 'gel-gem-chip gel-aero-white' },
            { open: '#<<FG<<', close: '<<', className: 'gel-gem-chip gel-aero-fog' },
            { open: '#<<SL<<', close: '<<', className: 'gel-gem-chip gel-aero-slate' },
            { open: '#<<BK<<', close: '<<', className: 'gel-gem-chip gel-aero-black' },
            { open: '#>>R>>', close: '>>', className: 'gel-ember-chip gel-aero-red' },
            { open: '#>>O>>', close: '>>', className: 'gel-ember-chip gel-aero-orange' },
            { open: '#>>GL>>', close: '>>', className: 'gel-ember-chip gel-aero-gold' },
            { open: '#>>Y>>', close: '>>', className: 'gel-ember-chip gel-aero-yellow' },
            { open: '#>>L>>', close: '>>', className: 'gel-ember-chip gel-aero-lime' },
            { open: '#>>G>>', close: '>>', className: 'gel-ember-chip gel-aero-green' },
            { open: '#>>TU>>', close: '>>', className: 'gel-ember-chip gel-aero-turquoise' },
            { open: '#>>T>>', close: '>>', className: 'gel-ember-chip gel-aero-teal' },
            { open: '#>>C>>', close: '>>', className: 'gel-ember-chip gel-aero-cyan' },
            { open: '#>>B>>', close: '>>', className: 'gel-ember-chip gel-aero-blue' },
            { open: '#>>PR>>', close: '>>', className: 'gel-ember-chip gel-aero-purple' },
            { open: '#>>PK>>', close: '>>', className: 'gel-ember-chip gel-aero-pink' },
            { open: '#>>W>>', close: '>>', className: 'gel-ember-chip gel-aero-white' },
            { open: '#>>FG>>', close: '>>', className: 'gel-ember-chip gel-aero-fog' },
            { open: '#>>SL>>', close: '>>', className: 'gel-ember-chip gel-aero-slate' },
            { open: '#>>BK>>', close: '>>', className: 'gel-ember-chip gel-aero-black' },
            { open: '#~~R~~', close: '~~', className: 'gel-syrup-chip gel-aero-red' },
            { open: '#~~O~~', close: '~~', className: 'gel-syrup-chip gel-aero-orange' },
            { open: '#~~GL~~', close: '~~', className: 'gel-syrup-chip gel-aero-gold' },
            { open: '#~~Y~~', close: '~~', className: 'gel-syrup-chip gel-aero-yellow' },
            { open: '#~~L~~', close: '~~', className: 'gel-syrup-chip gel-aero-lime' },
            { open: '#~~G~~', close: '~~', className: 'gel-syrup-chip gel-aero-green' },
            { open: '#~~TU~~', close: '~~', className: 'gel-syrup-chip gel-aero-turquoise' },
            { open: '#~~T~~', close: '~~', className: 'gel-syrup-chip gel-aero-teal' },
            { open: '#~~C~~', close: '~~', className: 'gel-syrup-chip gel-aero-cyan' },
            { open: '#~~B~~', close: '~~', className: 'gel-syrup-chip gel-aero-blue' },
            { open: '#~~PR~~', close: '~~', className: 'gel-syrup-chip gel-aero-purple' },
            { open: '#~~PK~~', close: '~~', className: 'gel-syrup-chip gel-aero-pink' },
            { open: '#~~W~~', close: '~~', className: 'gel-syrup-chip gel-aero-white' },
            { open: '#~~FG~~', close: '~~', className: 'gel-syrup-chip gel-aero-fog' },
            { open: '#~~SL~~', close: '~~', className: 'gel-syrup-chip gel-aero-slate' },
            { open: '#~~BK~~', close: '~~', className: 'gel-syrup-chip gel-aero-black' },
            { open: '#!!R!!', close: '!!', className: 'gel-enamel-chip gel-aero-red' },
            { open: '#!!O!!', close: '!!', className: 'gel-enamel-chip gel-aero-orange' },
            { open: '#!!GL!!', close: '!!', className: 'gel-enamel-chip gel-aero-gold' },
            { open: '#!!Y!!', close: '!!', className: 'gel-enamel-chip gel-aero-yellow' },
            { open: '#!!L!!', close: '!!', className: 'gel-enamel-chip gel-aero-lime' },
            { open: '#!!G!!', close: '!!', className: 'gel-enamel-chip gel-aero-green' },
            { open: '#!!TU!!', close: '!!', className: 'gel-enamel-chip gel-aero-turquoise' },
            { open: '#!!T!!', close: '!!', className: 'gel-enamel-chip gel-aero-teal' },
            { open: '#!!C!!', close: '!!', className: 'gel-enamel-chip gel-aero-cyan' },
            { open: '#!!B!!', close: '!!', className: 'gel-enamel-chip gel-aero-blue' },
            { open: '#!!PR!!', close: '!!', className: 'gel-enamel-chip gel-aero-purple' },
            { open: '#!!PK!!', close: '!!', className: 'gel-enamel-chip gel-aero-pink' },
            { open: '#!!W!!', close: '!!', className: 'gel-enamel-chip gel-aero-white' },
            { open: '#!!FG!!', close: '!!', className: 'gel-enamel-chip gel-aero-fog' },
            { open: '#!!SL!!', close: '!!', className: 'gel-enamel-chip gel-aero-slate' },
            { open: '#!!BK!!', close: '!!', className: 'gel-enamel-chip gel-aero-black' },
            { open: '#::R::', close: '::', className: 'gel-soda-chip gel-aero-red' },
            { open: '#::O::', close: '::', className: 'gel-soda-chip gel-aero-orange' },
            { open: '#::GL::', close: '::', className: 'gel-soda-chip gel-aero-gold' },
            { open: '#::Y::', close: '::', className: 'gel-soda-chip gel-aero-yellow' },
            { open: '#::L::', close: '::', className: 'gel-soda-chip gel-aero-lime' },
            { open: '#::G::', close: '::', className: 'gel-soda-chip gel-aero-green' },
            { open: '#::TU::', close: '::', className: 'gel-soda-chip gel-aero-turquoise' },
            { open: '#::T::', close: '::', className: 'gel-soda-chip gel-aero-teal' },
            { open: '#::C::', close: '::', className: 'gel-soda-chip gel-aero-cyan' },
            { open: '#::B::', close: '::', className: 'gel-soda-chip gel-aero-blue' },
            { open: '#::PR::', close: '::', className: 'gel-soda-chip gel-aero-purple' },
            { open: '#::PK::', close: '::', className: 'gel-soda-chip gel-aero-pink' },
            { open: '#::W::', close: '::', className: 'gel-soda-chip gel-aero-white' },
            { open: '#::FG::', close: '::', className: 'gel-soda-chip gel-aero-fog' },
            { open: '#::SL::', close: '::', className: 'gel-soda-chip gel-aero-slate' },
            { open: '#::BK::', close: '::', className: 'gel-soda-chip gel-aero-black' },
            { open: '#^^R^^', close: '^^', className: 'gel-ripple-chip gel-aero-red' },
            { open: '#^^O^^', close: '^^', className: 'gel-ripple-chip gel-aero-orange' },
            { open: '#^^GL^^', close: '^^', className: 'gel-ripple-chip gel-aero-gold' },
            { open: '#^^Y^^', close: '^^', className: 'gel-ripple-chip gel-aero-yellow' },
            { open: '#^^L^^', close: '^^', className: 'gel-ripple-chip gel-aero-lime' },
            { open: '#^^G^^', close: '^^', className: 'gel-ripple-chip gel-aero-green' },
            { open: '#^^TU^^', close: '^^', className: 'gel-ripple-chip gel-aero-turquoise' },
            { open: '#^^T^^', close: '^^', className: 'gel-ripple-chip gel-aero-teal' },
            { open: '#^^C^^', close: '^^', className: 'gel-ripple-chip gel-aero-cyan' },
            { open: '#^^B^^', close: '^^', className: 'gel-ripple-chip gel-aero-blue' },
            { open: '#^^PR^^', close: '^^', className: 'gel-ripple-chip gel-aero-purple' },
            { open: '#^^PK^^', close: '^^', className: 'gel-ripple-chip gel-aero-pink' },
            { open: '#^^W^^', close: '^^', className: 'gel-ripple-chip gel-aero-white' },
            { open: '#^^FG^^', close: '^^', className: 'gel-ripple-chip gel-aero-fog' },
            { open: '#^^SL^^', close: '^^', className: 'gel-ripple-chip gel-aero-slate' },
            { open: '#^^BK^^', close: '^^', className: 'gel-ripple-chip gel-aero-black' },
            { open: '#&&R&&', close: '&&', className: 'gel-peel-chip gel-aero-red' },
            { open: '#&&O&&', close: '&&', className: 'gel-peel-chip gel-aero-orange' },
            { open: '#&&GL&&', close: '&&', className: 'gel-peel-chip gel-aero-gold' },
            { open: '#&&Y&&', close: '&&', className: 'gel-peel-chip gel-aero-yellow' },
            { open: '#&&L&&', close: '&&', className: 'gel-peel-chip gel-aero-lime' },
            { open: '#&&G&&', close: '&&', className: 'gel-peel-chip gel-aero-green' },
            { open: '#&&TU&&', close: '&&', className: 'gel-peel-chip gel-aero-turquoise' },
            { open: '#&&T&&', close: '&&', className: 'gel-peel-chip gel-aero-teal' },
            { open: '#&&C&&', close: '&&', className: 'gel-peel-chip gel-aero-cyan' },
            { open: '#&&B&&', close: '&&', className: 'gel-peel-chip gel-aero-blue' },
            { open: '#&&PR&&', close: '&&', className: 'gel-peel-chip gel-aero-purple' },
            { open: '#&&PK&&', close: '&&', className: 'gel-peel-chip gel-aero-pink' },
            { open: '#&&W&&', close: '&&', className: 'gel-peel-chip gel-aero-white' },
            { open: '#&&FG&&', close: '&&', className: 'gel-peel-chip gel-aero-fog' },
            { open: '#&&SL&&', close: '&&', className: 'gel-peel-chip gel-aero-slate' },
            { open: '#&&BK&&', close: '&&', className: 'gel-peel-chip gel-aero-black' },
            { open: '#++R++', close: '++', className: 'gel-opal-chip gel-aero-red' },
            { open: '#++O++', close: '++', className: 'gel-opal-chip gel-aero-orange' },
            { open: '#++GL++', close: '++', className: 'gel-opal-chip gel-aero-gold' },
            { open: '#++Y++', close: '++', className: 'gel-opal-chip gel-aero-yellow' },
            { open: '#++L++', close: '++', className: 'gel-opal-chip gel-aero-lime' },
            { open: '#++G++', close: '++', className: 'gel-opal-chip gel-aero-green' },
            { open: '#++TU++', close: '++', className: 'gel-opal-chip gel-aero-turquoise' },
            { open: '#++T++', close: '++', className: 'gel-opal-chip gel-aero-teal' },
            { open: '#++C++', close: '++', className: 'gel-opal-chip gel-aero-cyan' },
            { open: '#++B++', close: '++', className: 'gel-opal-chip gel-aero-blue' },
            { open: '#++PR++', close: '++', className: 'gel-opal-chip gel-aero-purple' },
            { open: '#++PK++', close: '++', className: 'gel-opal-chip gel-aero-pink' },
            { open: '#++W++', close: '++', className: 'gel-opal-chip gel-aero-white' },
            { open: '#++FG++', close: '++', className: 'gel-opal-chip gel-aero-fog' },
            { open: '#++SL++', close: '++', className: 'gel-opal-chip gel-aero-slate' },
            { open: '#++BK++', close: '++', className: 'gel-opal-chip gel-aero-black' },
            { open: '#((R((', close: '((', className: 'gel-quilt-chip gel-aero-red' },
            { open: '#((O((', close: '((', className: 'gel-quilt-chip gel-aero-orange' },
            { open: '#((GL((', close: '((', className: 'gel-quilt-chip gel-aero-gold' },
            { open: '#((Y((', close: '((', className: 'gel-quilt-chip gel-aero-yellow' },
            { open: '#((L((', close: '((', className: 'gel-quilt-chip gel-aero-lime' },
            { open: '#((G((', close: '((', className: 'gel-quilt-chip gel-aero-green' },
            { open: '#((TU((', close: '((', className: 'gel-quilt-chip gel-aero-turquoise' },
            { open: '#((T((', close: '((', className: 'gel-quilt-chip gel-aero-teal' },
            { open: '#((C((', close: '((', className: 'gel-quilt-chip gel-aero-cyan' },
            { open: '#((B((', close: '((', className: 'gel-quilt-chip gel-aero-blue' },
            { open: '#((PR((', close: '((', className: 'gel-quilt-chip gel-aero-purple' },
            { open: '#((PK((', close: '((', className: 'gel-quilt-chip gel-aero-pink' },
            { open: '#((W((', close: '((', className: 'gel-quilt-chip gel-aero-white' },
            { open: '#((FG((', close: '((', className: 'gel-quilt-chip gel-aero-fog' },
            { open: '#((SL((', close: '((', className: 'gel-quilt-chip gel-aero-slate' },
            { open: '#((BK((', close: '((', className: 'gel-quilt-chip gel-aero-black' },
            { open: '#))R))', close: '))', className: 'gel-polka-chip gel-aero-red' },
            { open: '#))O))', close: '))', className: 'gel-polka-chip gel-aero-orange' },
            { open: '#))GL))', close: '))', className: 'gel-polka-chip gel-aero-gold' },
            { open: '#))Y))', close: '))', className: 'gel-polka-chip gel-aero-yellow' },
            { open: '#))L))', close: '))', className: 'gel-polka-chip gel-aero-lime' },
            { open: '#))G))', close: '))', className: 'gel-polka-chip gel-aero-green' },
            { open: '#))TU))', close: '))', className: 'gel-polka-chip gel-aero-turquoise' },
            { open: '#))T))', close: '))', className: 'gel-polka-chip gel-aero-teal' },
            { open: '#))C))', close: '))', className: 'gel-polka-chip gel-aero-cyan' },
            { open: '#))B))', close: '))', className: 'gel-polka-chip gel-aero-blue' },
            { open: '#))PR))', close: '))', className: 'gel-polka-chip gel-aero-purple' },
            { open: '#))PK))', close: '))', className: 'gel-polka-chip gel-aero-pink' },
            { open: '#))W))', close: '))', className: 'gel-polka-chip gel-aero-white' },
            { open: '#))FG))', close: '))', className: 'gel-polka-chip gel-aero-fog' },
            { open: '#))SL))', close: '))', className: 'gel-polka-chip gel-aero-slate' },
            { open: '#))BK))', close: '))', className: 'gel-polka-chip gel-aero-black' },
            { open: '#%%R%%', close: '%%', className: 'gel-silk-chip gel-aero-red' },
            { open: '#%%O%%', close: '%%', className: 'gel-silk-chip gel-aero-orange' },
            { open: '#%%GL%%', close: '%%', className: 'gel-silk-chip gel-aero-gold' },
            { open: '#%%Y%%', close: '%%', className: 'gel-silk-chip gel-aero-yellow' },
            { open: '#%%L%%', close: '%%', className: 'gel-silk-chip gel-aero-lime' },
            { open: '#%%G%%', close: '%%', className: 'gel-silk-chip gel-aero-green' },
            { open: '#%%TU%%', close: '%%', className: 'gel-silk-chip gel-aero-turquoise' },
            { open: '#%%T%%', close: '%%', className: 'gel-silk-chip gel-aero-teal' },
            { open: '#%%C%%', close: '%%', className: 'gel-silk-chip gel-aero-cyan' },
            { open: '#%%B%%', close: '%%', className: 'gel-silk-chip gel-aero-blue' },
            { open: '#%%PR%%', close: '%%', className: 'gel-silk-chip gel-aero-purple' },
            { open: '#%%PK%%', close: '%%', className: 'gel-silk-chip gel-aero-pink' },
            { open: '#%%W%%', close: '%%', className: 'gel-silk-chip gel-aero-white' },
            { open: '#%%FG%%', close: '%%', className: 'gel-silk-chip gel-aero-fog' },
            { open: '#%%SL%%', close: '%%', className: 'gel-silk-chip gel-aero-slate' },
            { open: '#%%BK%%', close: '%%', className: 'gel-silk-chip gel-aero-black' },
            { open: '#|;R|;', close: '|;', className: 'gel-vignette-chip gel-aero-red' },
            { open: '#|;O|;', close: '|;', className: 'gel-vignette-chip gel-aero-orange' },
            { open: '#|;GL|;', close: '|;', className: 'gel-vignette-chip gel-aero-gold' },
            { open: '#|;Y|;', close: '|;', className: 'gel-vignette-chip gel-aero-yellow' },
            { open: '#|;L|;', close: '|;', className: 'gel-vignette-chip gel-aero-lime' },
            { open: '#|;G|;', close: '|;', className: 'gel-vignette-chip gel-aero-green' },
            { open: '#|;TU|;', close: '|;', className: 'gel-vignette-chip gel-aero-turquoise' },
            { open: '#|;T|;', close: '|;', className: 'gel-vignette-chip gel-aero-teal' },
            { open: '#|;C|;', close: '|;', className: 'gel-vignette-chip gel-aero-cyan' },
            { open: '#|;B|;', close: '|;', className: 'gel-vignette-chip gel-aero-blue' },
            { open: '#|;PR|;', close: '|;', className: 'gel-vignette-chip gel-aero-purple' },
            { open: '#|;PK|;', close: '|;', className: 'gel-vignette-chip gel-aero-pink' },
            { open: '#|;W|;', close: '|;', className: 'gel-vignette-chip gel-aero-white' },
            { open: '#|;FG|;', close: '|;', className: 'gel-vignette-chip gel-aero-fog' },
            { open: '#|;SL|;', close: '|;', className: 'gel-vignette-chip gel-aero-slate' },
            { open: '#|;BK|;', close: '|;', className: 'gel-vignette-chip gel-aero-black' },
            { open: '#=;R=;', close: '=;', className: 'gel-pane-chip gel-aero-red' },
            { open: '#=;O=;', close: '=;', className: 'gel-pane-chip gel-aero-orange' },
            { open: '#=;GL=;', close: '=;', className: 'gel-pane-chip gel-aero-gold' },
            { open: '#=;Y=;', close: '=;', className: 'gel-pane-chip gel-aero-yellow' },
            { open: '#=;L=;', close: '=;', className: 'gel-pane-chip gel-aero-lime' },
            { open: '#=;G=;', close: '=;', className: 'gel-pane-chip gel-aero-green' },
            { open: '#=;TU=;', close: '=;', className: 'gel-pane-chip gel-aero-turquoise' },
            { open: '#=;T=;', close: '=;', className: 'gel-pane-chip gel-aero-teal' },
            { open: '#=;C=;', close: '=;', className: 'gel-pane-chip gel-aero-cyan' },
            { open: '#=;B=;', close: '=;', className: 'gel-pane-chip gel-aero-blue' },
            { open: '#=;PR=;', close: '=;', className: 'gel-pane-chip gel-aero-purple' },
            { open: '#=;PK=;', close: '=;', className: 'gel-pane-chip gel-aero-pink' },
            { open: '#=;W=;', close: '=;', className: 'gel-pane-chip gel-aero-white' },
            { open: '#=;FG=;', close: '=;', className: 'gel-pane-chip gel-aero-fog' },
            { open: '#=;SL=;', close: '=;', className: 'gel-pane-chip gel-aero-slate' },
            { open: '#=;BK=;', close: '=;', className: 'gel-pane-chip gel-aero-black' },
            { open: '#}}R}}', close: '}}', className: 'gel-flare-chip gel-aero-red' },
            { open: '#}}O}}', close: '}}', className: 'gel-flare-chip gel-aero-orange' },
            { open: '#}}GL}}', close: '}}', className: 'gel-flare-chip gel-aero-gold' },
            { open: '#}}Y}}', close: '}}', className: 'gel-flare-chip gel-aero-yellow' },
            { open: '#}}L}}', close: '}}', className: 'gel-flare-chip gel-aero-lime' },
            { open: '#}}G}}', close: '}}', className: 'gel-flare-chip gel-aero-green' },
            { open: '#}}TU}}', close: '}}', className: 'gel-flare-chip gel-aero-turquoise' },
            { open: '#}}T}}', close: '}}', className: 'gel-flare-chip gel-aero-teal' },
            { open: '#}}C}}', close: '}}', className: 'gel-flare-chip gel-aero-cyan' },
            { open: '#}}B}}', close: '}}', className: 'gel-flare-chip gel-aero-blue' },
            { open: '#}}PR}}', close: '}}', className: 'gel-flare-chip gel-aero-purple' },
            { open: '#}}PK}}', close: '}}', className: 'gel-flare-chip gel-aero-pink' },
            { open: '#}}W}}', close: '}}', className: 'gel-flare-chip gel-aero-white' },
            { open: '#}}FG}}', close: '}}', className: 'gel-flare-chip gel-aero-fog' },
            { open: '#}}SL}}', close: '}}', className: 'gel-flare-chip gel-aero-slate' },
            { open: '#}}BK}}', close: '}}', className: 'gel-flare-chip gel-aero-black' },
            { open: '#~;R~;', close: '~;', className: 'gel-cap-chip gel-aero-red' },
            { open: '#~;O~;', close: '~;', className: 'gel-cap-chip gel-aero-orange' },
            { open: '#~;GL~;', close: '~;', className: 'gel-cap-chip gel-aero-gold' },
            { open: '#~;Y~;', close: '~;', className: 'gel-cap-chip gel-aero-yellow' },
            { open: '#~;L~;', close: '~;', className: 'gel-cap-chip gel-aero-lime' },
            { open: '#~;G~;', close: '~;', className: 'gel-cap-chip gel-aero-green' },
            { open: '#~;TU~;', close: '~;', className: 'gel-cap-chip gel-aero-turquoise' },
            { open: '#~;T~;', close: '~;', className: 'gel-cap-chip gel-aero-teal' },
            { open: '#~;C~;', close: '~;', className: 'gel-cap-chip gel-aero-cyan' },
            { open: '#~;B~;', close: '~;', className: 'gel-cap-chip gel-aero-blue' },
            { open: '#~;PR~;', close: '~;', className: 'gel-cap-chip gel-aero-purple' },
            { open: '#~;PK~;', close: '~;', className: 'gel-cap-chip gel-aero-pink' },
            { open: '#~;W~;', close: '~;', className: 'gel-cap-chip gel-aero-white' },
            { open: '#~;FG~;', close: '~;', className: 'gel-cap-chip gel-aero-fog' },
            { open: '#~;SL~;', close: '~;', className: 'gel-cap-chip gel-aero-slate' },
            { open: '#~;BK~;', close: '~;', className: 'gel-cap-chip gel-aero-black' },
            { open: '#,,R,,', close: ',,', className: 'gel-rain-chip gel-aero-red' },
            { open: '#,,O,,', close: ',,', className: 'gel-rain-chip gel-aero-orange' },
            { open: '#,,GL,,', close: ',,', className: 'gel-rain-chip gel-aero-gold' },
            { open: '#,,Y,,', close: ',,', className: 'gel-rain-chip gel-aero-yellow' },
            { open: '#,,L,,', close: ',,', className: 'gel-rain-chip gel-aero-lime' },
            { open: '#,,G,,', close: ',,', className: 'gel-rain-chip gel-aero-green' },
            { open: '#,,TU,,', close: ',,', className: 'gel-rain-chip gel-aero-turquoise' },
            { open: '#,,T,,', close: ',,', className: 'gel-rain-chip gel-aero-teal' },
            { open: '#,,C,,', close: ',,', className: 'gel-rain-chip gel-aero-cyan' },
            { open: '#,,B,,', close: ',,', className: 'gel-rain-chip gel-aero-blue' },
            { open: '#,,PR,,', close: ',,', className: 'gel-rain-chip gel-aero-purple' },
            { open: '#,,PK,,', close: ',,', className: 'gel-rain-chip gel-aero-pink' },
            { open: '#,,W,,', close: ',,', className: 'gel-rain-chip gel-aero-white' },
            { open: '#,,FG,,', close: ',,', className: 'gel-rain-chip gel-aero-fog' },
            { open: '#,,SL,,', close: ',,', className: 'gel-rain-chip gel-aero-slate' },
            { open: '#,,BK,,', close: ',,', className: 'gel-rain-chip gel-aero-black' },
            { open: '#--R--', close: '--', className: 'gel-slide-chip gel-aero-red' },
            { open: '#--O--', close: '--', className: 'gel-slide-chip gel-aero-orange' },
            { open: '#--GL--', close: '--', className: 'gel-slide-chip gel-aero-gold' },
            { open: '#--Y--', close: '--', className: 'gel-slide-chip gel-aero-yellow' },
            { open: '#--L--', close: '--', className: 'gel-slide-chip gel-aero-lime' },
            { open: '#--G--', close: '--', className: 'gel-slide-chip gel-aero-green' },
            { open: '#--TU--', close: '--', className: 'gel-slide-chip gel-aero-turquoise' },
            { open: '#--T--', close: '--', className: 'gel-slide-chip gel-aero-teal' },
            { open: '#--C--', close: '--', className: 'gel-slide-chip gel-aero-cyan' },
            { open: '#--B--', close: '--', className: 'gel-slide-chip gel-aero-blue' },
            { open: '#--PR--', close: '--', className: 'gel-slide-chip gel-aero-purple' },
            { open: '#--PK--', close: '--', className: 'gel-slide-chip gel-aero-pink' },
            { open: '#--W--', close: '--', className: 'gel-slide-chip gel-aero-white' },
            { open: '#--FG--', close: '--', className: 'gel-slide-chip gel-aero-fog' },
            { open: '#--SL--', close: '--', className: 'gel-slide-chip gel-aero-slate' },
            { open: '#--BK--', close: '--', className: 'gel-slide-chip gel-aero-black' },
            { open: '#]]R]]', close: ']]', className: 'gel-bokeh-chip gel-aero-red' },
            { open: '#]]O]]', close: ']]', className: 'gel-bokeh-chip gel-aero-orange' },
            { open: '#]]GL]]', close: ']]', className: 'gel-bokeh-chip gel-aero-gold' },
            { open: '#]]Y]]', close: ']]', className: 'gel-bokeh-chip gel-aero-yellow' },
            { open: '#]]L]]', close: ']]', className: 'gel-bokeh-chip gel-aero-lime' },
            { open: '#]]G]]', close: ']]', className: 'gel-bokeh-chip gel-aero-green' },
            { open: '#]]TU]]', close: ']]', className: 'gel-bokeh-chip gel-aero-turquoise' },
            { open: '#]]T]]', close: ']]', className: 'gel-bokeh-chip gel-aero-teal' },
            { open: '#]]C]]', close: ']]', className: 'gel-bokeh-chip gel-aero-cyan' },
            { open: '#]]B]]', close: ']]', className: 'gel-bokeh-chip gel-aero-blue' },
            { open: '#]]PR]]', close: ']]', className: 'gel-bokeh-chip gel-aero-purple' },
            { open: '#]]PK]]', close: ']]', className: 'gel-bokeh-chip gel-aero-pink' },
            { open: '#]]W]]', close: ']]', className: 'gel-bokeh-chip gel-aero-white' },
            { open: '#]]FG]]', close: ']]', className: 'gel-bokeh-chip gel-aero-fog' },
            { open: '#]]SL]]', close: ']]', className: 'gel-bokeh-chip gel-aero-slate' },
            { open: '#]]BK]]', close: ']]', className: 'gel-bokeh-chip gel-aero-black' },
            { open: '#|R|', close: '|', className: 'gel-glint-chip gel-aero-red' },
            { open: '#|O|', close: '|', className: 'gel-glint-chip gel-aero-orange' },
            { open: '#|GL|', close: '|', className: 'gel-glint-chip gel-aero-gold' },
            { open: '#|Y|', close: '|', className: 'gel-glint-chip gel-aero-yellow' },
            { open: '#|L|', close: '|', className: 'gel-glint-chip gel-aero-lime' },
            { open: '#|G|', close: '|', className: 'gel-glint-chip gel-aero-green' },
            { open: '#|TU|', close: '|', className: 'gel-glint-chip gel-aero-turquoise' },
            { open: '#|T|', close: '|', className: 'gel-glint-chip gel-aero-teal' },
            { open: '#|C|', close: '|', className: 'gel-glint-chip gel-aero-cyan' },
            { open: '#|B|', close: '|', className: 'gel-glint-chip gel-aero-blue' },
            { open: '#|PR|', close: '|', className: 'gel-glint-chip gel-aero-purple' },
            { open: '#|PK|', close: '|', className: 'gel-glint-chip gel-aero-pink' },
            { open: '#|W|', close: '|', className: 'gel-glint-chip gel-aero-white' },
            { open: '#|FG|', close: '|', className: 'gel-glint-chip gel-aero-fog' },
            { open: '#|SL|', close: '|', className: 'gel-glint-chip gel-aero-slate' },
            { open: '#|BK|', close: '|', className: 'gel-glint-chip gel-aero-black' },
            { open: '#=R=', close: '=', className: 'gel-backlit-chip gel-aero-red' },
            { open: '#=O=', close: '=', className: 'gel-backlit-chip gel-aero-orange' },
            { open: '#=GL=', close: '=', className: 'gel-backlit-chip gel-aero-gold' },
            { open: '#=Y=', close: '=', className: 'gel-backlit-chip gel-aero-yellow' },
            { open: '#=L=', close: '=', className: 'gel-backlit-chip gel-aero-lime' },
            { open: '#=G=', close: '=', className: 'gel-backlit-chip gel-aero-green' },
            { open: '#=TU=', close: '=', className: 'gel-backlit-chip gel-aero-turquoise' },
            { open: '#=T=', close: '=', className: 'gel-backlit-chip gel-aero-teal' },
            { open: '#=C=', close: '=', className: 'gel-backlit-chip gel-aero-cyan' },
            { open: '#=B=', close: '=', className: 'gel-backlit-chip gel-aero-blue' },
            { open: '#=PR=', close: '=', className: 'gel-backlit-chip gel-aero-purple' },
            { open: '#=PK=', close: '=', className: 'gel-backlit-chip gel-aero-pink' },
            { open: '#=W=', close: '=', className: 'gel-backlit-chip gel-aero-white' },
            { open: '#=FG=', close: '=', className: 'gel-backlit-chip gel-aero-fog' },
            { open: '#=SL=', close: '=', className: 'gel-backlit-chip gel-aero-slate' },
            { open: '#=BK=', close: '=', className: 'gel-backlit-chip gel-aero-black' },
            { open: '#<R<', close: '<', className: 'gel-ring-chip gel-aero-red' },
            { open: '#<O<', close: '<', className: 'gel-ring-chip gel-aero-orange' },
            { open: '#<GL<', close: '<', className: 'gel-ring-chip gel-aero-gold' },
            { open: '#<Y<', close: '<', className: 'gel-ring-chip gel-aero-yellow' },
            { open: '#<L<', close: '<', className: 'gel-ring-chip gel-aero-lime' },
            { open: '#<G<', close: '<', className: 'gel-ring-chip gel-aero-green' },
            { open: '#<TU<', close: '<', className: 'gel-ring-chip gel-aero-turquoise' },
            { open: '#<T<', close: '<', className: 'gel-ring-chip gel-aero-teal' },
            { open: '#<C<', close: '<', className: 'gel-ring-chip gel-aero-cyan' },
            { open: '#<B<', close: '<', className: 'gel-ring-chip gel-aero-blue' },
            { open: '#<PR<', close: '<', className: 'gel-ring-chip gel-aero-purple' },
            { open: '#<PK<', close: '<', className: 'gel-ring-chip gel-aero-pink' },
            { open: '#<W<', close: '<', className: 'gel-ring-chip gel-aero-white' },
            { open: '#<FG<', close: '<', className: 'gel-ring-chip gel-aero-fog' },
            { open: '#<SL<', close: '<', className: 'gel-ring-chip gel-aero-slate' },
            { open: '#<BK<', close: '<', className: 'gel-ring-chip gel-aero-black' },
            { open: '#_R_', close: '_', className: 'gel-obsidian-chip gel-aero-red' },
            { open: '#_O_', close: '_', className: 'gel-obsidian-chip gel-aero-orange' },
            { open: '#_GL_', close: '_', className: 'gel-obsidian-chip gel-aero-gold' },
            { open: '#_Y_', close: '_', className: 'gel-obsidian-chip gel-aero-yellow' },
            { open: '#_L_', close: '_', className: 'gel-obsidian-chip gel-aero-lime' },
            { open: '#_G_', close: '_', className: 'gel-obsidian-chip gel-aero-green' },
            { open: '#_TU_', close: '_', className: 'gel-obsidian-chip gel-aero-turquoise' },
            { open: '#_T_', close: '_', className: 'gel-obsidian-chip gel-aero-teal' },
            { open: '#_C_', close: '_', className: 'gel-obsidian-chip gel-aero-cyan' },
            { open: '#_B_', close: '_', className: 'gel-obsidian-chip gel-aero-blue' },
            { open: '#_PR_', close: '_', className: 'gel-obsidian-chip gel-aero-purple' },
            { open: '#_PK_', close: '_', className: 'gel-obsidian-chip gel-aero-pink' },
            { open: '#_W_', close: '_', className: 'gel-obsidian-chip gel-aero-white' },
            { open: '#_FG_', close: '_', className: 'gel-obsidian-chip gel-aero-fog' },
            { open: '#_SL_', close: '_', className: 'gel-obsidian-chip gel-aero-slate' },
            { open: '#_BK_', close: '_', className: 'gel-obsidian-chip gel-aero-black' },
            { open: '#$R$', close: '$', className: 'gel-prism-chip gel-aero-red' },
            { open: '#$O$', close: '$', className: 'gel-prism-chip gel-aero-orange' },
            { open: '#$GL$', close: '$', className: 'gel-prism-chip gel-aero-gold' },
            { open: '#$Y$', close: '$', className: 'gel-prism-chip gel-aero-yellow' },
            { open: '#$L$', close: '$', className: 'gel-prism-chip gel-aero-lime' },
            { open: '#$G$', close: '$', className: 'gel-prism-chip gel-aero-green' },
            { open: '#$TU$', close: '$', className: 'gel-prism-chip gel-aero-turquoise' },
            { open: '#$T$', close: '$', className: 'gel-prism-chip gel-aero-teal' },
            { open: '#$C$', close: '$', className: 'gel-prism-chip gel-aero-cyan' },
            { open: '#$B$', close: '$', className: 'gel-prism-chip gel-aero-blue' },
            { open: '#$PR$', close: '$', className: 'gel-prism-chip gel-aero-purple' },
            { open: '#$PK$', close: '$', className: 'gel-prism-chip gel-aero-pink' },
            { open: '#$W$', close: '$', className: 'gel-prism-chip gel-aero-white' },
            { open: '#$FG$', close: '$', className: 'gel-prism-chip gel-aero-fog' },
            { open: '#$SL$', close: '$', className: 'gel-prism-chip gel-aero-slate' },
            { open: '#$BK$', close: '$', className: 'gel-prism-chip gel-aero-black' },
            { open: '#!R!', close: '!', className: 'gel-tide-chip gel-aero-red' },
            { open: '#!O!', close: '!', className: 'gel-tide-chip gel-aero-orange' },
            { open: '#!GL!', close: '!', className: 'gel-tide-chip gel-aero-gold' },
            { open: '#!Y!', close: '!', className: 'gel-tide-chip gel-aero-yellow' },
            { open: '#!L!', close: '!', className: 'gel-tide-chip gel-aero-lime' },
            { open: '#!G!', close: '!', className: 'gel-tide-chip gel-aero-green' },
            { open: '#!TU!', close: '!', className: 'gel-tide-chip gel-aero-turquoise' },
            { open: '#!T!', close: '!', className: 'gel-tide-chip gel-aero-teal' },
            { open: '#!C!', close: '!', className: 'gel-tide-chip gel-aero-cyan' },
            { open: '#!B!', close: '!', className: 'gel-tide-chip gel-aero-blue' },
            { open: '#!PR!', close: '!', className: 'gel-tide-chip gel-aero-purple' },
            { open: '#!PK!', close: '!', className: 'gel-tide-chip gel-aero-pink' },
            { open: '#!W!', close: '!', className: 'gel-tide-chip gel-aero-white' },
            { open: '#!FG!', close: '!', className: 'gel-tide-chip gel-aero-fog' },
            { open: '#!SL!', close: '!', className: 'gel-tide-chip gel-aero-slate' },
            { open: '#!BK!', close: '!', className: 'gel-tide-chip gel-aero-black' },
            { open: '#~R~', close: '~', className: 'gel-well-chip gel-aero-red' },
            { open: '#~O~', close: '~', className: 'gel-well-chip gel-aero-orange' },
            { open: '#~GL~', close: '~', className: 'gel-well-chip gel-aero-gold' },
            { open: '#~Y~', close: '~', className: 'gel-well-chip gel-aero-yellow' },
            { open: '#~L~', close: '~', className: 'gel-well-chip gel-aero-lime' },
            { open: '#~G~', close: '~', className: 'gel-well-chip gel-aero-green' },
            { open: '#~TU~', close: '~', className: 'gel-well-chip gel-aero-turquoise' },
            { open: '#~T~', close: '~', className: 'gel-well-chip gel-aero-teal' },
            { open: '#~C~', close: '~', className: 'gel-well-chip gel-aero-cyan' },
            { open: '#~B~', close: '~', className: 'gel-well-chip gel-aero-blue' },
            { open: '#~PR~', close: '~', className: 'gel-well-chip gel-aero-purple' },
            { open: '#~PK~', close: '~', className: 'gel-well-chip gel-aero-pink' },
            { open: '#~W~', close: '~', className: 'gel-well-chip gel-aero-white' },
            { open: '#~FG~', close: '~', className: 'gel-well-chip gel-aero-fog' },
            { open: '#~SL~', close: '~', className: 'gel-well-chip gel-aero-slate' },
            { open: '#~BK~', close: '~', className: 'gel-well-chip gel-aero-black' },
            { open: '#!R!', close: '!', className: 'gel-satin-chip gel-satin-red' },
            { open: '#!O!', close: '!', className: 'gel-satin-chip gel-satin-orange' },
            { open: '#!GL!', close: '!', className: 'gel-satin-chip gel-satin-gold' },
            { open: '#!Y!', close: '!', className: 'gel-satin-chip gel-satin-yellow' },
            { open: '#!L!', close: '!', className: 'gel-satin-chip gel-satin-lime' },
            { open: '#!G!', close: '!', className: 'gel-satin-chip gel-satin-green' },
            { open: '#!TU!', close: '!', className: 'gel-satin-chip gel-satin-turquoise' },
            { open: '#!T!', close: '!', className: 'gel-satin-chip gel-satin-teal' },
            { open: '#!C!', close: '!', className: 'gel-satin-chip gel-satin-cyan' },
            { open: '#!B!', close: '!', className: 'gel-satin-chip gel-satin-blue' },
            { open: '#!PR!', close: '!', className: 'gel-satin-chip gel-satin-purple' },
            { open: '#!PK!', close: '!', className: 'gel-satin-chip gel-satin-pink' },
            { open: '#!W!', close: '!', className: 'gel-satin-chip gel-satin-white' },
            { open: '#!FG!', close: '!', className: 'gel-satin-chip gel-satin-fog' },
            { open: '#!SL!', close: '!', className: 'gel-satin-chip gel-satin-slate' },
            { open: '#!BK!', close: '!', className: 'gel-satin-chip gel-satin-black' },
            { open: '#?R?', close: '?', className: 'gel-glaze-chip gel-glaze-red' },
            { open: '#?O?', close: '?', className: 'gel-glaze-chip gel-glaze-orange' },
            { open: '#?GL?', close: '?', className: 'gel-glaze-chip gel-glaze-gold' },
            { open: '#?Y?', close: '?', className: 'gel-glaze-chip gel-glaze-yellow' },
            { open: '#?L?', close: '?', className: 'gel-glaze-chip gel-glaze-lime' },
            { open: '#?G?', close: '?', className: 'gel-glaze-chip gel-glaze-green' },
            { open: '#?TU?', close: '?', className: 'gel-glaze-chip gel-glaze-turquoise' },
            { open: '#?T?', close: '?', className: 'gel-glaze-chip gel-glaze-teal' },
            { open: '#?C?', close: '?', className: 'gel-glaze-chip gel-glaze-cyan' },
            { open: '#?B?', close: '?', className: 'gel-glaze-chip gel-glaze-blue' },
            { open: '#?PR?', close: '?', className: 'gel-glaze-chip gel-glaze-purple' },
            { open: '#?PK?', close: '?', className: 'gel-glaze-chip gel-glaze-pink' },
            { open: '#?W?', close: '?', className: 'gel-glaze-chip gel-glaze-white' },
            { open: '#?FG?', close: '?', className: 'gel-glaze-chip gel-glaze-fog' },
            { open: '#?SL?', close: '?', className: 'gel-glaze-chip gel-glaze-slate' },
            { open: '#?BK?', close: '?', className: 'gel-glaze-chip gel-glaze-black' },
            // Gel Series: %N%R%text%## (twenty numbered Bubble Chip cousins, same 16 colors; checked before the pills!)
            { open: '%10%R%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-red' },
            { open: '%10%O%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-orange' },
            { open: '%10%GL%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-gold' },
            { open: '%10%Y%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-yellow' },
            { open: '%10%L%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-lime' },
            { open: '%10%G%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-green' },
            { open: '%10%TU%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-turquoise' },
            { open: '%10%T%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-teal' },
            { open: '%10%C%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-cyan' },
            { open: '%10%B%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-blue' },
            { open: '%10%PR%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-purple' },
            { open: '%10%PK%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-pink' },
            { open: '%10%W%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-white' },
            { open: '%10%FG%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-fog' },
            { open: '%10%SL%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-slate' },
            { open: '%10%BK%', close: '%##', className: 'gel-sx-chip gel-sx-10 gel-sx-black' },
            { open: '%9%R%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-red' },
            { open: '%9%O%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-orange' },
            { open: '%9%GL%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-gold' },
            { open: '%9%Y%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-yellow' },
            { open: '%9%L%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-lime' },
            { open: '%9%G%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-green' },
            { open: '%9%TU%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-turquoise' },
            { open: '%9%T%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-teal' },
            { open: '%9%C%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-cyan' },
            { open: '%9%B%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-blue' },
            { open: '%9%PR%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-purple' },
            { open: '%9%PK%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-pink' },
            { open: '%9%W%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-white' },
            { open: '%9%FG%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-fog' },
            { open: '%9%SL%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-slate' },
            { open: '%9%BK%', close: '%##', className: 'gel-sx-chip gel-sx-9 gel-sx-black' },
            { open: '%8%R%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-red' },
            { open: '%8%O%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-orange' },
            { open: '%8%GL%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-gold' },
            { open: '%8%Y%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-yellow' },
            { open: '%8%L%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-lime' },
            { open: '%8%G%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-green' },
            { open: '%8%TU%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-turquoise' },
            { open: '%8%T%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-teal' },
            { open: '%8%C%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-cyan' },
            { open: '%8%B%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-blue' },
            { open: '%8%PR%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-purple' },
            { open: '%8%PK%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-pink' },
            { open: '%8%W%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-white' },
            { open: '%8%FG%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-fog' },
            { open: '%8%SL%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-slate' },
            { open: '%8%BK%', close: '%##', className: 'gel-sx-chip gel-sx-8 gel-sx-black' },
            { open: '%7%R%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-red' },
            { open: '%7%O%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-orange' },
            { open: '%7%GL%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-gold' },
            { open: '%7%Y%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-yellow' },
            { open: '%7%L%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-lime' },
            { open: '%7%G%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-green' },
            { open: '%7%TU%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-turquoise' },
            { open: '%7%T%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-teal' },
            { open: '%7%C%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-cyan' },
            { open: '%7%B%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-blue' },
            { open: '%7%PR%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-purple' },
            { open: '%7%PK%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-pink' },
            { open: '%7%W%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-white' },
            { open: '%7%FG%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-fog' },
            { open: '%7%SL%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-slate' },
            { open: '%7%BK%', close: '%##', className: 'gel-sx-chip gel-sx-7 gel-sx-black' },
            { open: '%6%R%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-red' },
            { open: '%6%O%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-orange' },
            { open: '%6%GL%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-gold' },
            { open: '%6%Y%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-yellow' },
            { open: '%6%L%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-lime' },
            { open: '%6%G%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-green' },
            { open: '%6%TU%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-turquoise' },
            { open: '%6%T%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-teal' },
            { open: '%6%C%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-cyan' },
            { open: '%6%B%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-blue' },
            { open: '%6%PR%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-purple' },
            { open: '%6%PK%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-pink' },
            { open: '%6%W%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-white' },
            { open: '%6%FG%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-fog' },
            { open: '%6%SL%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-slate' },
            { open: '%6%BK%', close: '%##', className: 'gel-sx-chip gel-sx-6 gel-sx-black' },
            { open: '%5%R%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-red' },
            { open: '%5%O%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-orange' },
            { open: '%5%GL%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-gold' },
            { open: '%5%Y%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-yellow' },
            { open: '%5%L%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-lime' },
            { open: '%5%G%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-green' },
            { open: '%5%TU%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-turquoise' },
            { open: '%5%T%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-teal' },
            { open: '%5%C%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-cyan' },
            { open: '%5%B%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-blue' },
            { open: '%5%PR%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-purple' },
            { open: '%5%PK%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-pink' },
            { open: '%5%W%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-white' },
            { open: '%5%FG%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-fog' },
            { open: '%5%SL%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-slate' },
            { open: '%5%BK%', close: '%##', className: 'gel-sx-chip gel-sx-5 gel-sx-black' },
            { open: '%4%R%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-red' },
            { open: '%4%O%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-orange' },
            { open: '%4%GL%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-gold' },
            { open: '%4%Y%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-yellow' },
            { open: '%4%L%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-lime' },
            { open: '%4%G%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-green' },
            { open: '%4%TU%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-turquoise' },
            { open: '%4%T%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-teal' },
            { open: '%4%C%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-cyan' },
            { open: '%4%B%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-blue' },
            { open: '%4%PR%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-purple' },
            { open: '%4%PK%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-pink' },
            { open: '%4%W%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-white' },
            { open: '%4%FG%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-fog' },
            { open: '%4%SL%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-slate' },
            { open: '%4%BK%', close: '%##', className: 'gel-sx-chip gel-sx-4 gel-sx-black' },
            { open: '%3%R%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-red' },
            { open: '%3%O%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-orange' },
            { open: '%3%GL%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-gold' },
            { open: '%3%Y%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-yellow' },
            { open: '%3%L%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-lime' },
            { open: '%3%G%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-green' },
            { open: '%3%TU%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-turquoise' },
            { open: '%3%T%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-teal' },
            { open: '%3%C%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-cyan' },
            { open: '%3%B%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-blue' },
            { open: '%3%PR%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-purple' },
            { open: '%3%PK%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-pink' },
            { open: '%3%W%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-white' },
            { open: '%3%FG%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-fog' },
            { open: '%3%SL%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-slate' },
            { open: '%3%BK%', close: '%##', className: 'gel-sx-chip gel-sx-3 gel-sx-black' },
            { open: '%2%R%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-red' },
            { open: '%2%O%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-orange' },
            { open: '%2%GL%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-gold' },
            { open: '%2%Y%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-yellow' },
            { open: '%2%L%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-lime' },
            { open: '%2%G%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-green' },
            { open: '%2%TU%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-turquoise' },
            { open: '%2%T%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-teal' },
            { open: '%2%C%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-cyan' },
            { open: '%2%B%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-blue' },
            { open: '%2%PR%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-purple' },
            { open: '%2%PK%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-pink' },
            { open: '%2%W%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-white' },
            { open: '%2%FG%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-fog' },
            { open: '%2%SL%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-slate' },
            { open: '%2%BK%', close: '%##', className: 'gel-sx-chip gel-sx-2 gel-sx-black' },
            { open: '%1%R%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-red' },
            { open: '%1%O%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-orange' },
            { open: '%1%GL%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-gold' },
            { open: '%1%Y%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-yellow' },
            { open: '%1%L%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-lime' },
            { open: '%1%G%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-green' },
            { open: '%1%TU%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-turquoise' },
            { open: '%1%T%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-teal' },
            { open: '%1%C%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-cyan' },
            { open: '%1%B%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-blue' },
            { open: '%1%PR%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-purple' },
            { open: '%1%PK%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-pink' },
            { open: '%1%W%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-white' },
            { open: '%1%FG%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-fog' },
            { open: '%1%SL%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-slate' },
            { open: '%1%BK%', close: '%##', className: 'gel-sx-chip gel-sx-1 gel-sx-black' },
            { open: '%20%R%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-red' },
            { open: '%20%O%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-orange' },
            { open: '%20%GL%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-gold' },
            { open: '%20%Y%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-yellow' },
            { open: '%20%L%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-lime' },
            { open: '%20%G%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-green' },
            { open: '%20%TU%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-turquoise' },
            { open: '%20%T%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-teal' },
            { open: '%20%C%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-cyan' },
            { open: '%20%B%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-blue' },
            { open: '%20%PR%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-purple' },
            { open: '%20%PK%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-pink' },
            { open: '%20%W%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-white' },
            { open: '%20%FG%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-fog' },
            { open: '%20%SL%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-slate' },
            { open: '%20%BK%', close: '%##', className: 'gel-sx-chip gel-sx-20 gel-sx-black' },
            { open: '%19%R%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-red' },
            { open: '%19%O%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-orange' },
            { open: '%19%GL%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-gold' },
            { open: '%19%Y%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-yellow' },
            { open: '%19%L%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-lime' },
            { open: '%19%G%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-green' },
            { open: '%19%TU%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-turquoise' },
            { open: '%19%T%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-teal' },
            { open: '%19%C%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-cyan' },
            { open: '%19%B%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-blue' },
            { open: '%19%PR%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-purple' },
            { open: '%19%PK%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-pink' },
            { open: '%19%W%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-white' },
            { open: '%19%FG%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-fog' },
            { open: '%19%SL%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-slate' },
            { open: '%19%BK%', close: '%##', className: 'gel-sx-chip gel-sx-19 gel-sx-black' },
            { open: '%18%R%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-red' },
            { open: '%18%O%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-orange' },
            { open: '%18%GL%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-gold' },
            { open: '%18%Y%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-yellow' },
            { open: '%18%L%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-lime' },
            { open: '%18%G%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-green' },
            { open: '%18%TU%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-turquoise' },
            { open: '%18%T%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-teal' },
            { open: '%18%C%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-cyan' },
            { open: '%18%B%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-blue' },
            { open: '%18%PR%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-purple' },
            { open: '%18%PK%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-pink' },
            { open: '%18%W%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-white' },
            { open: '%18%FG%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-fog' },
            { open: '%18%SL%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-slate' },
            { open: '%18%BK%', close: '%##', className: 'gel-sx-chip gel-sx-18 gel-sx-black' },
            { open: '%17%R%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-red' },
            { open: '%17%O%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-orange' },
            { open: '%17%GL%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-gold' },
            { open: '%17%Y%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-yellow' },
            { open: '%17%L%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-lime' },
            { open: '%17%G%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-green' },
            { open: '%17%TU%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-turquoise' },
            { open: '%17%T%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-teal' },
            { open: '%17%C%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-cyan' },
            { open: '%17%B%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-blue' },
            { open: '%17%PR%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-purple' },
            { open: '%17%PK%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-pink' },
            { open: '%17%W%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-white' },
            { open: '%17%FG%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-fog' },
            { open: '%17%SL%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-slate' },
            { open: '%17%BK%', close: '%##', className: 'gel-sx-chip gel-sx-17 gel-sx-black' },
            { open: '%16%R%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-red' },
            { open: '%16%O%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-orange' },
            { open: '%16%GL%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-gold' },
            { open: '%16%Y%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-yellow' },
            { open: '%16%L%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-lime' },
            { open: '%16%G%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-green' },
            { open: '%16%TU%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-turquoise' },
            { open: '%16%T%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-teal' },
            { open: '%16%C%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-cyan' },
            { open: '%16%B%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-blue' },
            { open: '%16%PR%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-purple' },
            { open: '%16%PK%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-pink' },
            { open: '%16%W%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-white' },
            { open: '%16%FG%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-fog' },
            { open: '%16%SL%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-slate' },
            { open: '%16%BK%', close: '%##', className: 'gel-sx-chip gel-sx-16 gel-sx-black' },
            { open: '%15%R%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-red' },
            { open: '%15%O%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-orange' },
            { open: '%15%GL%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-gold' },
            { open: '%15%Y%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-yellow' },
            { open: '%15%L%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-lime' },
            { open: '%15%G%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-green' },
            { open: '%15%TU%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-turquoise' },
            { open: '%15%T%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-teal' },
            { open: '%15%C%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-cyan' },
            { open: '%15%B%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-blue' },
            { open: '%15%PR%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-purple' },
            { open: '%15%PK%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-pink' },
            { open: '%15%W%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-white' },
            { open: '%15%FG%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-fog' },
            { open: '%15%SL%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-slate' },
            { open: '%15%BK%', close: '%##', className: 'gel-sx-chip gel-sx-15 gel-sx-black' },
            { open: '%14%R%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-red' },
            { open: '%14%O%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-orange' },
            { open: '%14%GL%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-gold' },
            { open: '%14%Y%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-yellow' },
            { open: '%14%L%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-lime' },
            { open: '%14%G%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-green' },
            { open: '%14%TU%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-turquoise' },
            { open: '%14%T%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-teal' },
            { open: '%14%C%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-cyan' },
            { open: '%14%B%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-blue' },
            { open: '%14%PR%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-purple' },
            { open: '%14%PK%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-pink' },
            { open: '%14%W%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-white' },
            { open: '%14%FG%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-fog' },
            { open: '%14%SL%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-slate' },
            { open: '%14%BK%', close: '%##', className: 'gel-sx-chip gel-sx-14 gel-sx-black' },
            { open: '%13%R%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-red' },
            { open: '%13%O%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-orange' },
            { open: '%13%GL%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-gold' },
            { open: '%13%Y%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-yellow' },
            { open: '%13%L%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-lime' },
            { open: '%13%G%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-green' },
            { open: '%13%TU%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-turquoise' },
            { open: '%13%T%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-teal' },
            { open: '%13%C%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-cyan' },
            { open: '%13%B%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-blue' },
            { open: '%13%PR%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-purple' },
            { open: '%13%PK%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-pink' },
            { open: '%13%W%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-white' },
            { open: '%13%FG%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-fog' },
            { open: '%13%SL%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-slate' },
            { open: '%13%BK%', close: '%##', className: 'gel-sx-chip gel-sx-13 gel-sx-black' },
            { open: '%12%R%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-red' },
            { open: '%12%O%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-orange' },
            { open: '%12%GL%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-gold' },
            { open: '%12%Y%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-yellow' },
            { open: '%12%L%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-lime' },
            { open: '%12%G%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-green' },
            { open: '%12%TU%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-turquoise' },
            { open: '%12%T%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-teal' },
            { open: '%12%C%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-cyan' },
            { open: '%12%B%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-blue' },
            { open: '%12%PR%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-purple' },
            { open: '%12%PK%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-pink' },
            { open: '%12%W%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-white' },
            { open: '%12%FG%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-fog' },
            { open: '%12%SL%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-slate' },
            { open: '%12%BK%', close: '%##', className: 'gel-sx-chip gel-sx-12 gel-sx-black' },
            { open: '%11%R%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-red' },
            { open: '%11%O%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-orange' },
            { open: '%11%GL%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-gold' },
            { open: '%11%Y%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-yellow' },
            { open: '%11%L%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-lime' },
            { open: '%11%G%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-green' },
            { open: '%11%TU%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-turquoise' },
            { open: '%11%T%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-teal' },
            { open: '%11%C%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-cyan' },
            { open: '%11%B%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-blue' },
            { open: '%11%PR%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-purple' },
            { open: '%11%PK%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-pink' },
            { open: '%11%W%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-white' },
            { open: '%11%FG%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-fog' },
            { open: '%11%SL%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-slate' },
            { open: '%11%BK%', close: '%##', className: 'gel-sx-chip gel-sx-11 gel-sx-black' },
            // Aero Chips: ++R+text++ (glossy Aero pills) and Logo Chips: ;;B;text;; (like the app icons), in 16 colors (the 13 Annotate colors plus White, Fog and Black)!
            { open: '++R+', close: '++', className: 'gel-aero-chip gel-aero-red' },
            { open: '++O+', close: '++', className: 'gel-aero-chip gel-aero-orange' },
            { open: '++GL+', close: '++', className: 'gel-aero-chip gel-aero-gold' },
            { open: '++Y+', close: '++', className: 'gel-aero-chip gel-aero-yellow' },
            { open: '++L+', close: '++', className: 'gel-aero-chip gel-aero-lime' },
            { open: '++G+', close: '++', className: 'gel-aero-chip gel-aero-green' },
            { open: '++TU+', close: '++', className: 'gel-aero-chip gel-aero-turquoise' },
            { open: '++T+', close: '++', className: 'gel-aero-chip gel-aero-teal' },
            { open: '++C+', close: '++', className: 'gel-aero-chip gel-aero-cyan' },
            { open: '++B+', close: '++', className: 'gel-aero-chip gel-aero-blue' },
            { open: '++PR+', close: '++', className: 'gel-aero-chip gel-aero-purple' },
            { open: '++PK+', close: '++', className: 'gel-aero-chip gel-aero-pink' },
            { open: '++SL+', close: '++', className: 'gel-aero-chip gel-aero-slate' },
            { open: '++W+', close: '++', className: 'gel-aero-chip gel-aero-white' },
            { open: '++FG+', close: '++', className: 'gel-aero-chip gel-aero-fog' },
            { open: '++BK+', close: '++', className: 'gel-aero-chip gel-aero-black' },
            { open: '++R:', close: '++', className: 'gel-aeroring-chip gel-aero-red' },
            { open: '++O:', close: '++', className: 'gel-aeroring-chip gel-aero-orange' },
            { open: '++GL:', close: '++', className: 'gel-aeroring-chip gel-aero-gold' },
            { open: '++Y:', close: '++', className: 'gel-aeroring-chip gel-aero-yellow' },
            { open: '++L:', close: '++', className: 'gel-aeroring-chip gel-aero-lime' },
            { open: '++G:', close: '++', className: 'gel-aeroring-chip gel-aero-green' },
            { open: '++TU:', close: '++', className: 'gel-aeroring-chip gel-aero-turquoise' },
            { open: '++T:', close: '++', className: 'gel-aeroring-chip gel-aero-teal' },
            { open: '++C:', close: '++', className: 'gel-aeroring-chip gel-aero-cyan' },
            { open: '++B:', close: '++', className: 'gel-aeroring-chip gel-aero-blue' },
            { open: '++PR:', close: '++', className: 'gel-aeroring-chip gel-aero-purple' },
            { open: '++PK:', close: '++', className: 'gel-aeroring-chip gel-aero-pink' },
            { open: '++SL:', close: '++', className: 'gel-aeroring-chip gel-aero-slate' },
            { open: '++W:', close: '++', className: 'gel-aeroring-chip gel-aero-white' },
            { open: '++FG:', close: '++', className: 'gel-aeroring-chip gel-aero-fog' },
            { open: '++BK:', close: '++', className: 'gel-aeroring-chip gel-aero-black' },
            { open: '++R!', close: '++', className: 'gel-aerobubble-chip gel-aero-red' },
            { open: '++O!', close: '++', className: 'gel-aerobubble-chip gel-aero-orange' },
            { open: '++GL!', close: '++', className: 'gel-aerobubble-chip gel-aero-gold' },
            { open: '++Y!', close: '++', className: 'gel-aerobubble-chip gel-aero-yellow' },
            { open: '++L!', close: '++', className: 'gel-aerobubble-chip gel-aero-lime' },
            { open: '++G!', close: '++', className: 'gel-aerobubble-chip gel-aero-green' },
            { open: '++TU!', close: '++', className: 'gel-aerobubble-chip gel-aero-turquoise' },
            { open: '++T!', close: '++', className: 'gel-aerobubble-chip gel-aero-teal' },
            { open: '++C!', close: '++', className: 'gel-aerobubble-chip gel-aero-cyan' },
            { open: '++B!', close: '++', className: 'gel-aerobubble-chip gel-aero-blue' },
            { open: '++PR!', close: '++', className: 'gel-aerobubble-chip gel-aero-purple' },
            { open: '++PK!', close: '++', className: 'gel-aerobubble-chip gel-aero-pink' },
            { open: '++SL!', close: '++', className: 'gel-aerobubble-chip gel-aero-slate' },
            { open: '++W!', close: '++', className: 'gel-aerobubble-chip gel-aero-white' },
            { open: '++FG!', close: '++', className: 'gel-aerobubble-chip gel-aero-fog' },
            { open: '++BK!', close: '++', className: 'gel-aerobubble-chip gel-aero-black' },
            { open: '++R~', close: '++', className: 'gel-aerotoast-chip gel-aero-red' },
            { open: '++R%', close: '++', className: 'gel-aeronotice-chip gel-aero-red' },
            { open: '++R?', close: '++', className: 'gel-aeromark-chip gel-aero-red' },
            { open: '++O~', close: '++', className: 'gel-aerotoast-chip gel-aero-orange' },
            { open: '++O%', close: '++', className: 'gel-aeronotice-chip gel-aero-orange' },
            { open: '++O?', close: '++', className: 'gel-aeromark-chip gel-aero-orange' },
            { open: '++GL~', close: '++', className: 'gel-aerotoast-chip gel-aero-gold' },
            { open: '++GL%', close: '++', className: 'gel-aeronotice-chip gel-aero-gold' },
            { open: '++GL?', close: '++', className: 'gel-aeromark-chip gel-aero-gold' },
            { open: '++Y~', close: '++', className: 'gel-aerotoast-chip gel-aero-yellow' },
            { open: '++Y%', close: '++', className: 'gel-aeronotice-chip gel-aero-yellow' },
            { open: '++Y?', close: '++', className: 'gel-aeromark-chip gel-aero-yellow' },
            { open: '++L~', close: '++', className: 'gel-aerotoast-chip gel-aero-lime' },
            { open: '++L%', close: '++', className: 'gel-aeronotice-chip gel-aero-lime' },
            { open: '++L?', close: '++', className: 'gel-aeromark-chip gel-aero-lime' },
            { open: '++G~', close: '++', className: 'gel-aerotoast-chip gel-aero-green' },
            { open: '++G%', close: '++', className: 'gel-aeronotice-chip gel-aero-green' },
            { open: '++G?', close: '++', className: 'gel-aeromark-chip gel-aero-green' },
            { open: '++TU~', close: '++', className: 'gel-aerotoast-chip gel-aero-turquoise' },
            { open: '++TU%', close: '++', className: 'gel-aeronotice-chip gel-aero-turquoise' },
            { open: '++TU?', close: '++', className: 'gel-aeromark-chip gel-aero-turquoise' },
            { open: '++T~', close: '++', className: 'gel-aerotoast-chip gel-aero-teal' },
            { open: '++T%', close: '++', className: 'gel-aeronotice-chip gel-aero-teal' },
            { open: '++T?', close: '++', className: 'gel-aeromark-chip gel-aero-teal' },
            { open: '++C~', close: '++', className: 'gel-aerotoast-chip gel-aero-cyan' },
            { open: '++C%', close: '++', className: 'gel-aeronotice-chip gel-aero-cyan' },
            { open: '++C?', close: '++', className: 'gel-aeromark-chip gel-aero-cyan' },
            { open: '++B~', close: '++', className: 'gel-aerotoast-chip gel-aero-blue' },
            { open: '++B%', close: '++', className: 'gel-aeronotice-chip gel-aero-blue' },
            { open: '++B?', close: '++', className: 'gel-aeromark-chip gel-aero-blue' },
            { open: '++PR~', close: '++', className: 'gel-aerotoast-chip gel-aero-purple' },
            { open: '++PR%', close: '++', className: 'gel-aeronotice-chip gel-aero-purple' },
            { open: '++PR?', close: '++', className: 'gel-aeromark-chip gel-aero-purple' },
            { open: '++PK~', close: '++', className: 'gel-aerotoast-chip gel-aero-pink' },
            { open: '++PK%', close: '++', className: 'gel-aeronotice-chip gel-aero-pink' },
            { open: '++PK?', close: '++', className: 'gel-aeromark-chip gel-aero-pink' },
            { open: '++SL~', close: '++', className: 'gel-aerotoast-chip gel-aero-slate' },
            { open: '++SL%', close: '++', className: 'gel-aeronotice-chip gel-aero-slate' },
            { open: '++SL?', close: '++', className: 'gel-aeromark-chip gel-aero-slate' },
            { open: '++W~', close: '++', className: 'gel-aerotoast-chip gel-aero-white' },
            { open: '++W%', close: '++', className: 'gel-aeronotice-chip gel-aero-white' },
            { open: '++W?', close: '++', className: 'gel-aeromark-chip gel-aero-white' },
            { open: '++FG~', close: '++', className: 'gel-aerotoast-chip gel-aero-fog' },
            { open: '++FG%', close: '++', className: 'gel-aeronotice-chip gel-aero-fog' },
            { open: '++FG?', close: '++', className: 'gel-aeromark-chip gel-aero-fog' },
            { open: '++BK~', close: '++', className: 'gel-aerotoast-chip gel-aero-black' },
            { open: '++BK%', close: '++', className: 'gel-aeronotice-chip gel-aero-black' },
            { open: '++BK?', close: '++', className: 'gel-aeromark-chip gel-aero-black' },
            { open: '++R$', close: '++', className: 'gel-amcheck-chip gel-aero-red' },
            { open: '++O$', close: '++', className: 'gel-amcheck-chip gel-aero-orange' },
            { open: '++GL$', close: '++', className: 'gel-amcheck-chip gel-aero-gold' },
            { open: '++Y$', close: '++', className: 'gel-amcheck-chip gel-aero-yellow' },
            { open: '++L$', close: '++', className: 'gel-amcheck-chip gel-aero-lime' },
            { open: '++G$', close: '++', className: 'gel-amcheck-chip gel-aero-green' },
            { open: '++TU$', close: '++', className: 'gel-amcheck-chip gel-aero-turquoise' },
            { open: '++T$', close: '++', className: 'gel-amcheck-chip gel-aero-teal' },
            { open: '++C$', close: '++', className: 'gel-amcheck-chip gel-aero-cyan' },
            { open: '++B$', close: '++', className: 'gel-amcheck-chip gel-aero-blue' },
            { open: '++PR$', close: '++', className: 'gel-amcheck-chip gel-aero-purple' },
            { open: '++PK$', close: '++', className: 'gel-amcheck-chip gel-aero-pink' },
            { open: '++W$', close: '++', className: 'gel-amcheck-chip gel-aero-white' },
            { open: '++FG$', close: '++', className: 'gel-amcheck-chip gel-aero-fog' },
            { open: '++SL$', close: '++', className: 'gel-amcheck-chip gel-aero-slate' },
            { open: '++BK$', close: '++', className: 'gel-amcheck-chip gel-aero-black' },
            { open: '++R\'', close: '++', className: 'gel-ampin-chip gel-aero-red' },
            { open: '++O\'', close: '++', className: 'gel-ampin-chip gel-aero-orange' },
            { open: '++GL\'', close: '++', className: 'gel-ampin-chip gel-aero-gold' },
            { open: '++Y\'', close: '++', className: 'gel-ampin-chip gel-aero-yellow' },
            { open: '++L\'', close: '++', className: 'gel-ampin-chip gel-aero-lime' },
            { open: '++G\'', close: '++', className: 'gel-ampin-chip gel-aero-green' },
            { open: '++TU\'', close: '++', className: 'gel-ampin-chip gel-aero-turquoise' },
            { open: '++T\'', close: '++', className: 'gel-ampin-chip gel-aero-teal' },
            { open: '++C\'', close: '++', className: 'gel-ampin-chip gel-aero-cyan' },
            { open: '++B\'', close: '++', className: 'gel-ampin-chip gel-aero-blue' },
            { open: '++PR\'', close: '++', className: 'gel-ampin-chip gel-aero-purple' },
            { open: '++PK\'', close: '++', className: 'gel-ampin-chip gel-aero-pink' },
            { open: '++W\'', close: '++', className: 'gel-ampin-chip gel-aero-white' },
            { open: '++FG\'', close: '++', className: 'gel-ampin-chip gel-aero-fog' },
            { open: '++SL\'', close: '++', className: 'gel-ampin-chip gel-aero-slate' },
            { open: '++BK\'', close: '++', className: 'gel-ampin-chip gel-aero-black' },
            { open: '++R|', close: '++', className: 'gel-amruler-chip gel-aero-red' },
            { open: '++O|', close: '++', className: 'gel-amruler-chip gel-aero-orange' },
            { open: '++GL|', close: '++', className: 'gel-amruler-chip gel-aero-gold' },
            { open: '++Y|', close: '++', className: 'gel-amruler-chip gel-aero-yellow' },
            { open: '++L|', close: '++', className: 'gel-amruler-chip gel-aero-lime' },
            { open: '++G|', close: '++', className: 'gel-amruler-chip gel-aero-green' },
            { open: '++TU|', close: '++', className: 'gel-amruler-chip gel-aero-turquoise' },
            { open: '++T|', close: '++', className: 'gel-amruler-chip gel-aero-teal' },
            { open: '++C|', close: '++', className: 'gel-amruler-chip gel-aero-cyan' },
            { open: '++B|', close: '++', className: 'gel-amruler-chip gel-aero-blue' },
            { open: '++PR|', close: '++', className: 'gel-amruler-chip gel-aero-purple' },
            { open: '++PK|', close: '++', className: 'gel-amruler-chip gel-aero-pink' },
            { open: '++W|', close: '++', className: 'gel-amruler-chip gel-aero-white' },
            { open: '++FG|', close: '++', className: 'gel-amruler-chip gel-aero-fog' },
            { open: '++SL|', close: '++', className: 'gel-amruler-chip gel-aero-slate' },
            { open: '++BK|', close: '++', className: 'gel-amruler-chip gel-aero-black' },
            { open: '++R<', close: '++', className: 'gel-amtag-chip gel-aero-red' },
            { open: '++O<', close: '++', className: 'gel-amtag-chip gel-aero-orange' },
            { open: '++GL<', close: '++', className: 'gel-amtag-chip gel-aero-gold' },
            { open: '++Y<', close: '++', className: 'gel-amtag-chip gel-aero-yellow' },
            { open: '++L<', close: '++', className: 'gel-amtag-chip gel-aero-lime' },
            { open: '++G<', close: '++', className: 'gel-amtag-chip gel-aero-green' },
            { open: '++TU<', close: '++', className: 'gel-amtag-chip gel-aero-turquoise' },
            { open: '++T<', close: '++', className: 'gel-amtag-chip gel-aero-teal' },
            { open: '++C<', close: '++', className: 'gel-amtag-chip gel-aero-cyan' },
            { open: '++B<', close: '++', className: 'gel-amtag-chip gel-aero-blue' },
            { open: '++PR<', close: '++', className: 'gel-amtag-chip gel-aero-purple' },
            { open: '++PK<', close: '++', className: 'gel-amtag-chip gel-aero-pink' },
            { open: '++W<', close: '++', className: 'gel-amtag-chip gel-aero-white' },
            { open: '++FG<', close: '++', className: 'gel-amtag-chip gel-aero-fog' },
            { open: '++SL<', close: '++', className: 'gel-amtag-chip gel-aero-slate' },
            { open: '++BK<', close: '++', className: 'gel-amtag-chip gel-aero-black' },
            { open: '++R>', close: '++', className: 'gel-amarrow-chip gel-aero-red' },
            { open: '++O>', close: '++', className: 'gel-amarrow-chip gel-aero-orange' },
            { open: '++GL>', close: '++', className: 'gel-amarrow-chip gel-aero-gold' },
            { open: '++Y>', close: '++', className: 'gel-amarrow-chip gel-aero-yellow' },
            { open: '++L>', close: '++', className: 'gel-amarrow-chip gel-aero-lime' },
            { open: '++G>', close: '++', className: 'gel-amarrow-chip gel-aero-green' },
            { open: '++TU>', close: '++', className: 'gel-amarrow-chip gel-aero-turquoise' },
            { open: '++T>', close: '++', className: 'gel-amarrow-chip gel-aero-teal' },
            { open: '++C>', close: '++', className: 'gel-amarrow-chip gel-aero-cyan' },
            { open: '++B>', close: '++', className: 'gel-amarrow-chip gel-aero-blue' },
            { open: '++PR>', close: '++', className: 'gel-amarrow-chip gel-aero-purple' },
            { open: '++PK>', close: '++', className: 'gel-amarrow-chip gel-aero-pink' },
            { open: '++W>', close: '++', className: 'gel-amarrow-chip gel-aero-white' },
            { open: '++FG>', close: '++', className: 'gel-amarrow-chip gel-aero-fog' },
            { open: '++SL>', close: '++', className: 'gel-amarrow-chip gel-aero-slate' },
            { open: '++BK>', close: '++', className: 'gel-amarrow-chip gel-aero-black' },
            { open: '++R(', close: '++', className: 'gel-ambook-chip gel-aero-red' },
            { open: '++O(', close: '++', className: 'gel-ambook-chip gel-aero-orange' },
            { open: '++GL(', close: '++', className: 'gel-ambook-chip gel-aero-gold' },
            { open: '++Y(', close: '++', className: 'gel-ambook-chip gel-aero-yellow' },
            { open: '++L(', close: '++', className: 'gel-ambook-chip gel-aero-lime' },
            { open: '++G(', close: '++', className: 'gel-ambook-chip gel-aero-green' },
            { open: '++TU(', close: '++', className: 'gel-ambook-chip gel-aero-turquoise' },
            { open: '++T(', close: '++', className: 'gel-ambook-chip gel-aero-teal' },
            { open: '++C(', close: '++', className: 'gel-ambook-chip gel-aero-cyan' },
            { open: '++B(', close: '++', className: 'gel-ambook-chip gel-aero-blue' },
            { open: '++PR(', close: '++', className: 'gel-ambook-chip gel-aero-purple' },
            { open: '++PK(', close: '++', className: 'gel-ambook-chip gel-aero-pink' },
            { open: '++W(', close: '++', className: 'gel-ambook-chip gel-aero-white' },
            { open: '++FG(', close: '++', className: 'gel-ambook-chip gel-aero-fog' },
            { open: '++SL(', close: '++', className: 'gel-ambook-chip gel-aero-slate' },
            { open: '++BK(', close: '++', className: 'gel-ambook-chip gel-aero-black' },
            { open: '++R)', close: '++', className: 'gel-amdog-chip gel-aero-red' },
            { open: '++O)', close: '++', className: 'gel-amdog-chip gel-aero-orange' },
            { open: '++GL)', close: '++', className: 'gel-amdog-chip gel-aero-gold' },
            { open: '++Y)', close: '++', className: 'gel-amdog-chip gel-aero-yellow' },
            { open: '++L)', close: '++', className: 'gel-amdog-chip gel-aero-lime' },
            { open: '++G)', close: '++', className: 'gel-amdog-chip gel-aero-green' },
            { open: '++TU)', close: '++', className: 'gel-amdog-chip gel-aero-turquoise' },
            { open: '++T)', close: '++', className: 'gel-amdog-chip gel-aero-teal' },
            { open: '++C)', close: '++', className: 'gel-amdog-chip gel-aero-cyan' },
            { open: '++B)', close: '++', className: 'gel-amdog-chip gel-aero-blue' },
            { open: '++PR)', close: '++', className: 'gel-amdog-chip gel-aero-purple' },
            { open: '++PK)', close: '++', className: 'gel-amdog-chip gel-aero-pink' },
            { open: '++W)', close: '++', className: 'gel-amdog-chip gel-aero-white' },
            { open: '++FG)', close: '++', className: 'gel-amdog-chip gel-aero-fog' },
            { open: '++SL)', close: '++', className: 'gel-amdog-chip gel-aero-slate' },
            { open: '++BK)', close: '++', className: 'gel-amdog-chip gel-aero-black' },
            { open: '++R[', close: '++', className: 'gel-ambrack-chip gel-aero-red' },
            { open: '++O[', close: '++', className: 'gel-ambrack-chip gel-aero-orange' },
            { open: '++GL[', close: '++', className: 'gel-ambrack-chip gel-aero-gold' },
            { open: '++Y[', close: '++', className: 'gel-ambrack-chip gel-aero-yellow' },
            { open: '++L[', close: '++', className: 'gel-ambrack-chip gel-aero-lime' },
            { open: '++G[', close: '++', className: 'gel-ambrack-chip gel-aero-green' },
            { open: '++TU[', close: '++', className: 'gel-ambrack-chip gel-aero-turquoise' },
            { open: '++T[', close: '++', className: 'gel-ambrack-chip gel-aero-teal' },
            { open: '++C[', close: '++', className: 'gel-ambrack-chip gel-aero-cyan' },
            { open: '++B[', close: '++', className: 'gel-ambrack-chip gel-aero-blue' },
            { open: '++PR[', close: '++', className: 'gel-ambrack-chip gel-aero-purple' },
            { open: '++PK[', close: '++', className: 'gel-ambrack-chip gel-aero-pink' },
            { open: '++W[', close: '++', className: 'gel-ambrack-chip gel-aero-white' },
            { open: '++FG[', close: '++', className: 'gel-ambrack-chip gel-aero-fog' },
            { open: '++SL[', close: '++', className: 'gel-ambrack-chip gel-aero-slate' },
            { open: '++BK[', close: '++', className: 'gel-ambrack-chip gel-aero-black' },
            { open: '++R]', close: '++', className: 'gel-amcrop-chip gel-aero-red' },
            { open: '++O]', close: '++', className: 'gel-amcrop-chip gel-aero-orange' },
            { open: '++GL]', close: '++', className: 'gel-amcrop-chip gel-aero-gold' },
            { open: '++Y]', close: '++', className: 'gel-amcrop-chip gel-aero-yellow' },
            { open: '++L]', close: '++', className: 'gel-amcrop-chip gel-aero-lime' },
            { open: '++G]', close: '++', className: 'gel-amcrop-chip gel-aero-green' },
            { open: '++TU]', close: '++', className: 'gel-amcrop-chip gel-aero-turquoise' },
            { open: '++T]', close: '++', className: 'gel-amcrop-chip gel-aero-teal' },
            { open: '++C]', close: '++', className: 'gel-amcrop-chip gel-aero-cyan' },
            { open: '++B]', close: '++', className: 'gel-amcrop-chip gel-aero-blue' },
            { open: '++PR]', close: '++', className: 'gel-amcrop-chip gel-aero-purple' },
            { open: '++PK]', close: '++', className: 'gel-amcrop-chip gel-aero-pink' },
            { open: '++W]', close: '++', className: 'gel-amcrop-chip gel-aero-white' },
            { open: '++FG]', close: '++', className: 'gel-amcrop-chip gel-aero-fog' },
            { open: '++SL]', close: '++', className: 'gel-amcrop-chip gel-aero-slate' },
            { open: '++BK]', close: '++', className: 'gel-amcrop-chip gel-aero-black' },
            { open: '++R{', close: '++', className: 'gel-amstamp-chip gel-aero-red' },
            { open: '++O{', close: '++', className: 'gel-amstamp-chip gel-aero-orange' },
            { open: '++GL{', close: '++', className: 'gel-amstamp-chip gel-aero-gold' },
            { open: '++Y{', close: '++', className: 'gel-amstamp-chip gel-aero-yellow' },
            { open: '++L{', close: '++', className: 'gel-amstamp-chip gel-aero-lime' },
            { open: '++G{', close: '++', className: 'gel-amstamp-chip gel-aero-green' },
            { open: '++TU{', close: '++', className: 'gel-amstamp-chip gel-aero-turquoise' },
            { open: '++T{', close: '++', className: 'gel-amstamp-chip gel-aero-teal' },
            { open: '++C{', close: '++', className: 'gel-amstamp-chip gel-aero-cyan' },
            { open: '++B{', close: '++', className: 'gel-amstamp-chip gel-aero-blue' },
            { open: '++PR{', close: '++', className: 'gel-amstamp-chip gel-aero-purple' },
            { open: '++PK{', close: '++', className: 'gel-amstamp-chip gel-aero-pink' },
            { open: '++W{', close: '++', className: 'gel-amstamp-chip gel-aero-white' },
            { open: '++FG{', close: '++', className: 'gel-amstamp-chip gel-aero-fog' },
            { open: '++SL{', close: '++', className: 'gel-amstamp-chip gel-aero-slate' },
            { open: '++BK{', close: '++', className: 'gel-amstamp-chip gel-aero-black' },
            { open: '++R}', close: '++', className: 'gel-amsquig-chip gel-aero-red' },
            { open: '++O}', close: '++', className: 'gel-amsquig-chip gel-aero-orange' },
            { open: '++GL}', close: '++', className: 'gel-amsquig-chip gel-aero-gold' },
            { open: '++Y}', close: '++', className: 'gel-amsquig-chip gel-aero-yellow' },
            { open: '++L}', close: '++', className: 'gel-amsquig-chip gel-aero-lime' },
            { open: '++G}', close: '++', className: 'gel-amsquig-chip gel-aero-green' },
            { open: '++TU}', close: '++', className: 'gel-amsquig-chip gel-aero-turquoise' },
            { open: '++T}', close: '++', className: 'gel-amsquig-chip gel-aero-teal' },
            { open: '++C}', close: '++', className: 'gel-amsquig-chip gel-aero-cyan' },
            { open: '++B}', close: '++', className: 'gel-amsquig-chip gel-aero-blue' },
            { open: '++PR}', close: '++', className: 'gel-amsquig-chip gel-aero-purple' },
            { open: '++PK}', close: '++', className: 'gel-amsquig-chip gel-aero-pink' },
            { open: '++W}', close: '++', className: 'gel-amsquig-chip gel-aero-white' },
            { open: '++FG}', close: '++', className: 'gel-amsquig-chip gel-aero-fog' },
            { open: '++SL}', close: '++', className: 'gel-amsquig-chip gel-aero-slate' },
            { open: '++BK}', close: '++', className: 'gel-amsquig-chip gel-aero-black' },
            { open: '++R"', close: '++', className: 'gel-amquote-chip gel-aero-red' },
            { open: '++O"', close: '++', className: 'gel-amquote-chip gel-aero-orange' },
            { open: '++GL"', close: '++', className: 'gel-amquote-chip gel-aero-gold' },
            { open: '++Y"', close: '++', className: 'gel-amquote-chip gel-aero-yellow' },
            { open: '++L"', close: '++', className: 'gel-amquote-chip gel-aero-lime' },
            { open: '++G"', close: '++', className: 'gel-amquote-chip gel-aero-green' },
            { open: '++TU"', close: '++', className: 'gel-amquote-chip gel-aero-turquoise' },
            { open: '++T"', close: '++', className: 'gel-amquote-chip gel-aero-teal' },
            { open: '++C"', close: '++', className: 'gel-amquote-chip gel-aero-cyan' },
            { open: '++B"', close: '++', className: 'gel-amquote-chip gel-aero-blue' },
            { open: '++PR"', close: '++', className: 'gel-amquote-chip gel-aero-purple' },
            { open: '++PK"', close: '++', className: 'gel-amquote-chip gel-aero-pink' },
            { open: '++W"', close: '++', className: 'gel-amquote-chip gel-aero-white' },
            { open: '++FG"', close: '++', className: 'gel-amquote-chip gel-aero-fog' },
            { open: '++SL"', close: '++', className: 'gel-amquote-chip gel-aero-slate' },
            { open: '++BK"', close: '++', className: 'gel-amquote-chip gel-aero-black' },
            { open: '++R1', close: '++', className: 'gel-amstar-chip gel-aero-red' },
            { open: '++O1', close: '++', className: 'gel-amstar-chip gel-aero-orange' },
            { open: '++GL1', close: '++', className: 'gel-amstar-chip gel-aero-gold' },
            { open: '++Y1', close: '++', className: 'gel-amstar-chip gel-aero-yellow' },
            { open: '++L1', close: '++', className: 'gel-amstar-chip gel-aero-lime' },
            { open: '++G1', close: '++', className: 'gel-amstar-chip gel-aero-green' },
            { open: '++TU1', close: '++', className: 'gel-amstar-chip gel-aero-turquoise' },
            { open: '++T1', close: '++', className: 'gel-amstar-chip gel-aero-teal' },
            { open: '++C1', close: '++', className: 'gel-amstar-chip gel-aero-cyan' },
            { open: '++B1', close: '++', className: 'gel-amstar-chip gel-aero-blue' },
            { open: '++PR1', close: '++', className: 'gel-amstar-chip gel-aero-purple' },
            { open: '++PK1', close: '++', className: 'gel-amstar-chip gel-aero-pink' },
            { open: '++W1', close: '++', className: 'gel-amstar-chip gel-aero-white' },
            { open: '++FG1', close: '++', className: 'gel-amstar-chip gel-aero-fog' },
            { open: '++SL1', close: '++', className: 'gel-amstar-chip gel-aero-slate' },
            { open: '++BK1', close: '++', className: 'gel-amstar-chip gel-aero-black' },
            { open: '++R2', close: '++', className: 'gel-amcircle-chip gel-aero-red' },
            { open: '++O2', close: '++', className: 'gel-amcircle-chip gel-aero-orange' },
            { open: '++GL2', close: '++', className: 'gel-amcircle-chip gel-aero-gold' },
            { open: '++Y2', close: '++', className: 'gel-amcircle-chip gel-aero-yellow' },
            { open: '++L2', close: '++', className: 'gel-amcircle-chip gel-aero-lime' },
            { open: '++G2', close: '++', className: 'gel-amcircle-chip gel-aero-green' },
            { open: '++TU2', close: '++', className: 'gel-amcircle-chip gel-aero-turquoise' },
            { open: '++T2', close: '++', className: 'gel-amcircle-chip gel-aero-teal' },
            { open: '++C2', close: '++', className: 'gel-amcircle-chip gel-aero-cyan' },
            { open: '++B2', close: '++', className: 'gel-amcircle-chip gel-aero-blue' },
            { open: '++PR2', close: '++', className: 'gel-amcircle-chip gel-aero-purple' },
            { open: '++PK2', close: '++', className: 'gel-amcircle-chip gel-aero-pink' },
            { open: '++W2', close: '++', className: 'gel-amcircle-chip gel-aero-white' },
            { open: '++FG2', close: '++', className: 'gel-amcircle-chip gel-aero-fog' },
            { open: '++SL2', close: '++', className: 'gel-amcircle-chip gel-aero-slate' },
            { open: '++BK2', close: '++', className: 'gel-amcircle-chip gel-aero-black' },
            { open: '++R3', close: '++', className: 'gel-ampunch-chip gel-aero-red' },
            { open: '++O3', close: '++', className: 'gel-ampunch-chip gel-aero-orange' },
            { open: '++GL3', close: '++', className: 'gel-ampunch-chip gel-aero-gold' },
            { open: '++Y3', close: '++', className: 'gel-ampunch-chip gel-aero-yellow' },
            { open: '++L3', close: '++', className: 'gel-ampunch-chip gel-aero-lime' },
            { open: '++G3', close: '++', className: 'gel-ampunch-chip gel-aero-green' },
            { open: '++TU3', close: '++', className: 'gel-ampunch-chip gel-aero-turquoise' },
            { open: '++T3', close: '++', className: 'gel-ampunch-chip gel-aero-teal' },
            { open: '++C3', close: '++', className: 'gel-ampunch-chip gel-aero-cyan' },
            { open: '++B3', close: '++', className: 'gel-ampunch-chip gel-aero-blue' },
            { open: '++PR3', close: '++', className: 'gel-ampunch-chip gel-aero-purple' },
            { open: '++PK3', close: '++', className: 'gel-ampunch-chip gel-aero-pink' },
            { open: '++W3', close: '++', className: 'gel-ampunch-chip gel-aero-white' },
            { open: '++FG3', close: '++', className: 'gel-ampunch-chip gel-aero-fog' },
            { open: '++SL3', close: '++', className: 'gel-ampunch-chip gel-aero-slate' },
            { open: '++BK3', close: '++', className: 'gel-ampunch-chip gel-aero-black' },
            { open: '%%R%', close: '%%', className: 'gel-gloss-chip gel-aero-red' },
            { open: '%%O%', close: '%%', className: 'gel-gloss-chip gel-aero-orange' },
            { open: '%%GL%', close: '%%', className: 'gel-gloss-chip gel-aero-gold' },
            { open: '%%Y%', close: '%%', className: 'gel-gloss-chip gel-aero-yellow' },
            { open: '%%L%', close: '%%', className: 'gel-gloss-chip gel-aero-lime' },
            { open: '%%G%', close: '%%', className: 'gel-gloss-chip gel-aero-green' },
            { open: '%%TU%', close: '%%', className: 'gel-gloss-chip gel-aero-turquoise' },
            { open: '%%T%', close: '%%', className: 'gel-gloss-chip gel-aero-teal' },
            { open: '%%C%', close: '%%', className: 'gel-gloss-chip gel-aero-cyan' },
            { open: '%%B%', close: '%%', className: 'gel-gloss-chip gel-aero-blue' },
            { open: '%%PR%', close: '%%', className: 'gel-gloss-chip gel-aero-purple' },
            { open: '%%PK%', close: '%%', className: 'gel-gloss-chip gel-aero-pink' },
            { open: '%%SL%', close: '%%', className: 'gel-gloss-chip gel-aero-slate' },
            { open: '%%W%', close: '%%', className: 'gel-gloss-chip gel-aero-white' },
            { open: '%%FG%', close: '%%', className: 'gel-gloss-chip gel-aero-fog' },
            { open: '%%BK%', close: '%%', className: 'gel-gloss-chip gel-aero-black' },
            { open: '%%R+', close: '%%', className: 'gel-glosstube-chip gel-aero-red' },
            { open: '%%O+', close: '%%', className: 'gel-glosstube-chip gel-aero-orange' },
            { open: '%%GL+', close: '%%', className: 'gel-glosstube-chip gel-aero-gold' },
            { open: '%%Y+', close: '%%', className: 'gel-glosstube-chip gel-aero-yellow' },
            { open: '%%L+', close: '%%', className: 'gel-glosstube-chip gel-aero-lime' },
            { open: '%%G+', close: '%%', className: 'gel-glosstube-chip gel-aero-green' },
            { open: '%%TU+', close: '%%', className: 'gel-glosstube-chip gel-aero-turquoise' },
            { open: '%%T+', close: '%%', className: 'gel-glosstube-chip gel-aero-teal' },
            { open: '%%C+', close: '%%', className: 'gel-glosstube-chip gel-aero-cyan' },
            { open: '%%B+', close: '%%', className: 'gel-glosstube-chip gel-aero-blue' },
            { open: '%%PR+', close: '%%', className: 'gel-glosstube-chip gel-aero-purple' },
            { open: '%%PK+', close: '%%', className: 'gel-glosstube-chip gel-aero-pink' },
            { open: '%%SL+', close: '%%', className: 'gel-glosstube-chip gel-aero-slate' },
            { open: '%%W+', close: '%%', className: 'gel-glosstube-chip gel-aero-white' },
            { open: '%%FG+', close: '%%', className: 'gel-glosstube-chip gel-aero-fog' },
            { open: '%%BK+', close: '%%', className: 'gel-glosstube-chip gel-aero-black' },
            { open: '%%R=', close: '%%', className: 'gel-glossdew-chip gel-aero-red' },
            { open: '%%O=', close: '%%', className: 'gel-glossdew-chip gel-aero-orange' },
            { open: '%%GL=', close: '%%', className: 'gel-glossdew-chip gel-aero-gold' },
            { open: '%%Y=', close: '%%', className: 'gel-glossdew-chip gel-aero-yellow' },
            { open: '%%L=', close: '%%', className: 'gel-glossdew-chip gel-aero-lime' },
            { open: '%%G=', close: '%%', className: 'gel-glossdew-chip gel-aero-green' },
            { open: '%%TU=', close: '%%', className: 'gel-glossdew-chip gel-aero-turquoise' },
            { open: '%%T=', close: '%%', className: 'gel-glossdew-chip gel-aero-teal' },
            { open: '%%C=', close: '%%', className: 'gel-glossdew-chip gel-aero-cyan' },
            { open: '%%B=', close: '%%', className: 'gel-glossdew-chip gel-aero-blue' },
            { open: '%%PR=', close: '%%', className: 'gel-glossdew-chip gel-aero-purple' },
            { open: '%%PK=', close: '%%', className: 'gel-glossdew-chip gel-aero-pink' },
            { open: '%%SL=', close: '%%', className: 'gel-glossdew-chip gel-aero-slate' },
            { open: '%%W=', close: '%%', className: 'gel-glossdew-chip gel-aero-white' },
            { open: '%%FG=', close: '%%', className: 'gel-glossdew-chip gel-aero-fog' },
            { open: '%%BK=', close: '%%', className: 'gel-glossdew-chip gel-aero-black' },
            { open: '++R#', close: '++', className: 'gel-aeropane-chip gel-aero-red' },
            { open: '++O#', close: '++', className: 'gel-aeropane-chip gel-aero-orange' },
            { open: '++GL#', close: '++', className: 'gel-aeropane-chip gel-aero-gold' },
            { open: '++Y#', close: '++', className: 'gel-aeropane-chip gel-aero-yellow' },
            { open: '++L#', close: '++', className: 'gel-aeropane-chip gel-aero-lime' },
            { open: '++G#', close: '++', className: 'gel-aeropane-chip gel-aero-green' },
            { open: '++TU#', close: '++', className: 'gel-aeropane-chip gel-aero-turquoise' },
            { open: '++T#', close: '++', className: 'gel-aeropane-chip gel-aero-teal' },
            { open: '++C#', close: '++', className: 'gel-aeropane-chip gel-aero-cyan' },
            { open: '++B#', close: '++', className: 'gel-aeropane-chip gel-aero-blue' },
            { open: '++PR#', close: '++', className: 'gel-aeropane-chip gel-aero-purple' },
            { open: '++PK#', close: '++', className: 'gel-aeropane-chip gel-aero-pink' },
            { open: '++SL#', close: '++', className: 'gel-aeropane-chip gel-aero-slate' },
            { open: '++W#', close: '++', className: 'gel-aeropane-chip gel-aero-white' },
            { open: '++FG#', close: '++', className: 'gel-aeropane-chip gel-aero-fog' },
            { open: '++BK#', close: '++', className: 'gel-aeropane-chip gel-aero-black' },
            { open: '++R&', close: '++', className: 'gel-aerowindow-chip gel-aero-red' },
            { open: '++O&', close: '++', className: 'gel-aerowindow-chip gel-aero-orange' },
            { open: '++GL&', close: '++', className: 'gel-aerowindow-chip gel-aero-gold' },
            { open: '++Y&', close: '++', className: 'gel-aerowindow-chip gel-aero-yellow' },
            { open: '++L&', close: '++', className: 'gel-aerowindow-chip gel-aero-lime' },
            { open: '++G&', close: '++', className: 'gel-aerowindow-chip gel-aero-green' },
            { open: '++TU&', close: '++', className: 'gel-aerowindow-chip gel-aero-turquoise' },
            { open: '++T&', close: '++', className: 'gel-aerowindow-chip gel-aero-teal' },
            { open: '++C&', close: '++', className: 'gel-aerowindow-chip gel-aero-cyan' },
            { open: '++B&', close: '++', className: 'gel-aerowindow-chip gel-aero-blue' },
            { open: '++PR&', close: '++', className: 'gel-aerowindow-chip gel-aero-purple' },
            { open: '++PK&', close: '++', className: 'gel-aerowindow-chip gel-aero-pink' },
            { open: '++SL&', close: '++', className: 'gel-aerowindow-chip gel-aero-slate' },
            { open: '++W&', close: '++', className: 'gel-aerowindow-chip gel-aero-white' },
            { open: '++FG&', close: '++', className: 'gel-aerowindow-chip gel-aero-fog' },
            { open: '++BK&', close: '++', className: 'gel-aerowindow-chip gel-aero-black' },
            { open: '++R.', close: '++', className: 'gel-aerotab-chip gel-aero-red' },
            { open: '++O.', close: '++', className: 'gel-aerotab-chip gel-aero-orange' },
            { open: '++GL.', close: '++', className: 'gel-aerotab-chip gel-aero-gold' },
            { open: '++Y.', close: '++', className: 'gel-aerotab-chip gel-aero-yellow' },
            { open: '++L.', close: '++', className: 'gel-aerotab-chip gel-aero-lime' },
            { open: '++G.', close: '++', className: 'gel-aerotab-chip gel-aero-green' },
            { open: '++TU.', close: '++', className: 'gel-aerotab-chip gel-aero-turquoise' },
            { open: '++T.', close: '++', className: 'gel-aerotab-chip gel-aero-teal' },
            { open: '++C.', close: '++', className: 'gel-aerotab-chip gel-aero-cyan' },
            { open: '++B.', close: '++', className: 'gel-aerotab-chip gel-aero-blue' },
            { open: '++PR.', close: '++', className: 'gel-aerotab-chip gel-aero-purple' },
            { open: '++PK.', close: '++', className: 'gel-aerotab-chip gel-aero-pink' },
            { open: '++SL.', close: '++', className: 'gel-aerotab-chip gel-aero-slate' },
            { open: '++W.', close: '++', className: 'gel-aerotab-chip gel-aero-white' },
            { open: '++FG.', close: '++', className: 'gel-aerotab-chip gel-aero-fog' },
            { open: '++BK.', close: '++', className: 'gel-aerotab-chip gel-aero-black' },
            { open: '++R,', close: '++', className: 'gel-aerometer-chip gel-aero-red' },
            { open: '++O,', close: '++', className: 'gel-aerometer-chip gel-aero-orange' },
            { open: '++GL,', close: '++', className: 'gel-aerometer-chip gel-aero-gold' },
            { open: '++Y,', close: '++', className: 'gel-aerometer-chip gel-aero-yellow' },
            { open: '++L,', close: '++', className: 'gel-aerometer-chip gel-aero-lime' },
            { open: '++G,', close: '++', className: 'gel-aerometer-chip gel-aero-green' },
            { open: '++TU,', close: '++', className: 'gel-aerometer-chip gel-aero-turquoise' },
            { open: '++T,', close: '++', className: 'gel-aerometer-chip gel-aero-teal' },
            { open: '++C,', close: '++', className: 'gel-aerometer-chip gel-aero-cyan' },
            { open: '++B,', close: '++', className: 'gel-aerometer-chip gel-aero-blue' },
            { open: '++PR,', close: '++', className: 'gel-aerometer-chip gel-aero-purple' },
            { open: '++PK,', close: '++', className: 'gel-aerometer-chip gel-aero-pink' },
            { open: '++SL,', close: '++', className: 'gel-aerometer-chip gel-aero-slate' },
            { open: '++W,', close: '++', className: 'gel-aerometer-chip gel-aero-white' },
            { open: '++FG,', close: '++', className: 'gel-aerometer-chip gel-aero-fog' },
            { open: '++BK,', close: '++', className: 'gel-aerometer-chip gel-aero-black' },
            { open: '++R_', close: '++', className: 'gel-aerobevel-chip gel-aero-red' },
            { open: '++O_', close: '++', className: 'gel-aerobevel-chip gel-aero-orange' },
            { open: '++GL_', close: '++', className: 'gel-aerobevel-chip gel-aero-gold' },
            { open: '++Y_', close: '++', className: 'gel-aerobevel-chip gel-aero-yellow' },
            { open: '++L_', close: '++', className: 'gel-aerobevel-chip gel-aero-lime' },
            { open: '++G_', close: '++', className: 'gel-aerobevel-chip gel-aero-green' },
            { open: '++TU_', close: '++', className: 'gel-aerobevel-chip gel-aero-turquoise' },
            { open: '++T_', close: '++', className: 'gel-aerobevel-chip gel-aero-teal' },
            { open: '++C_', close: '++', className: 'gel-aerobevel-chip gel-aero-cyan' },
            { open: '++B_', close: '++', className: 'gel-aerobevel-chip gel-aero-blue' },
            { open: '++PR_', close: '++', className: 'gel-aerobevel-chip gel-aero-purple' },
            { open: '++PK_', close: '++', className: 'gel-aerobevel-chip gel-aero-pink' },
            { open: '++SL_', close: '++', className: 'gel-aerobevel-chip gel-aero-slate' },
            { open: '++W_', close: '++', className: 'gel-aerobevel-chip gel-aero-white' },
            { open: '++FG_', close: '++', className: 'gel-aerobevel-chip gel-aero-fog' },
            { open: '++BK_', close: '++', className: 'gel-aerobevel-chip gel-aero-black' },
            { open: '++R/', close: '++', className: 'gel-aeroswipe-chip gel-aero-red' },
            { open: '++O/', close: '++', className: 'gel-aeroswipe-chip gel-aero-orange' },
            { open: '++GL/', close: '++', className: 'gel-aeroswipe-chip gel-aero-gold' },
            { open: '++Y/', close: '++', className: 'gel-aeroswipe-chip gel-aero-yellow' },
            { open: '++L/', close: '++', className: 'gel-aeroswipe-chip gel-aero-lime' },
            { open: '++G/', close: '++', className: 'gel-aeroswipe-chip gel-aero-green' },
            { open: '++TU/', close: '++', className: 'gel-aeroswipe-chip gel-aero-turquoise' },
            { open: '++T/', close: '++', className: 'gel-aeroswipe-chip gel-aero-teal' },
            { open: '++C/', close: '++', className: 'gel-aeroswipe-chip gel-aero-cyan' },
            { open: '++B/', close: '++', className: 'gel-aeroswipe-chip gel-aero-blue' },
            { open: '++PR/', close: '++', className: 'gel-aeroswipe-chip gel-aero-purple' },
            { open: '++PK/', close: '++', className: 'gel-aeroswipe-chip gel-aero-pink' },
            { open: '++SL/', close: '++', className: 'gel-aeroswipe-chip gel-aero-slate' },
            { open: '++W/', close: '++', className: 'gel-aeroswipe-chip gel-aero-white' },
            { open: '++FG/', close: '++', className: 'gel-aeroswipe-chip gel-aero-fog' },
            { open: '++BK/', close: '++', className: 'gel-aeroswipe-chip gel-aero-black' },
            { open: '++R-', close: '++', className: 'gel-aerotape-chip gel-aero-red' },
            { open: '++O-', close: '++', className: 'gel-aerotape-chip gel-aero-orange' },
            { open: '++GL-', close: '++', className: 'gel-aerotape-chip gel-aero-gold' },
            { open: '++Y-', close: '++', className: 'gel-aerotape-chip gel-aero-yellow' },
            { open: '++L-', close: '++', className: 'gel-aerotape-chip gel-aero-lime' },
            { open: '++G-', close: '++', className: 'gel-aerotape-chip gel-aero-green' },
            { open: '++TU-', close: '++', className: 'gel-aerotape-chip gel-aero-turquoise' },
            { open: '++T-', close: '++', className: 'gel-aerotape-chip gel-aero-teal' },
            { open: '++C-', close: '++', className: 'gel-aerotape-chip gel-aero-cyan' },
            { open: '++B-', close: '++', className: 'gel-aerotape-chip gel-aero-blue' },
            { open: '++PR-', close: '++', className: 'gel-aerotape-chip gel-aero-purple' },
            { open: '++PK-', close: '++', className: 'gel-aerotape-chip gel-aero-pink' },
            { open: '++SL-', close: '++', className: 'gel-aerotape-chip gel-aero-slate' },
            { open: '++W-', close: '++', className: 'gel-aerotape-chip gel-aero-white' },
            { open: '++FG-', close: '++', className: 'gel-aerotape-chip gel-aero-fog' },
            { open: '++BK-', close: '++', className: 'gel-aerotape-chip gel-aero-black' },
            { open: '++R@', close: '++', className: 'gel-aerotail-chip gel-aero-red' },
            { open: '++O@', close: '++', className: 'gel-aerotail-chip gel-aero-orange' },
            { open: '++GL@', close: '++', className: 'gel-aerotail-chip gel-aero-gold' },
            { open: '++Y@', close: '++', className: 'gel-aerotail-chip gel-aero-yellow' },
            { open: '++L@', close: '++', className: 'gel-aerotail-chip gel-aero-lime' },
            { open: '++G@', close: '++', className: 'gel-aerotail-chip gel-aero-green' },
            { open: '++TU@', close: '++', className: 'gel-aerotail-chip gel-aero-turquoise' },
            { open: '++T@', close: '++', className: 'gel-aerotail-chip gel-aero-teal' },
            { open: '++C@', close: '++', className: 'gel-aerotail-chip gel-aero-cyan' },
            { open: '++B@', close: '++', className: 'gel-aerotail-chip gel-aero-blue' },
            { open: '++PR@', close: '++', className: 'gel-aerotail-chip gel-aero-purple' },
            { open: '++PK@', close: '++', className: 'gel-aerotail-chip gel-aero-pink' },
            { open: '++SL@', close: '++', className: 'gel-aerotail-chip gel-aero-slate' },
            { open: '++W@', close: '++', className: 'gel-aerotail-chip gel-aero-white' },
            { open: '++FG@', close: '++', className: 'gel-aerotail-chip gel-aero-fog' },
            { open: '++BK@', close: '++', className: 'gel-aerotail-chip gel-aero-black' },
            { open: '++R;', close: '++', className: 'gel-aerostack-chip gel-aero-red' },
            { open: '++O;', close: '++', className: 'gel-aerostack-chip gel-aero-orange' },
            { open: '++GL;', close: '++', className: 'gel-aerostack-chip gel-aero-gold' },
            { open: '++Y;', close: '++', className: 'gel-aerostack-chip gel-aero-yellow' },
            { open: '++L;', close: '++', className: 'gel-aerostack-chip gel-aero-lime' },
            { open: '++G;', close: '++', className: 'gel-aerostack-chip gel-aero-green' },
            { open: '++TU;', close: '++', className: 'gel-aerostack-chip gel-aero-turquoise' },
            { open: '++T;', close: '++', className: 'gel-aerostack-chip gel-aero-teal' },
            { open: '++C;', close: '++', className: 'gel-aerostack-chip gel-aero-cyan' },
            { open: '++B;', close: '++', className: 'gel-aerostack-chip gel-aero-blue' },
            { open: '++PR;', close: '++', className: 'gel-aerostack-chip gel-aero-purple' },
            { open: '++PK;', close: '++', className: 'gel-aerostack-chip gel-aero-pink' },
            { open: '++SL;', close: '++', className: 'gel-aerostack-chip gel-aero-slate' },
            { open: '++W;', close: '++', className: 'gel-aerostack-chip gel-aero-white' },
            { open: '++FG;', close: '++', className: 'gel-aerostack-chip gel-aero-fog' },
            { open: '++BK;', close: '++', className: 'gel-aerostack-chip gel-aero-black' },
            { open: '!!#R#', close: '#', className: 'gel-rim-chip gel-rim-red' },
            { open: '!!#O#', close: '#', className: 'gel-rim-chip gel-rim-orange' },
            { open: '!!#GL#', close: '#', className: 'gel-rim-chip gel-rim-gold' },
            { open: '!!#Y#', close: '#', className: 'gel-rim-chip gel-rim-yellow' },
            { open: '!!#L#', close: '#', className: 'gel-rim-chip gel-rim-lime' },
            { open: '!!#G#', close: '#', className: 'gel-rim-chip gel-rim-green' },
            { open: '!!#TU#', close: '#', className: 'gel-rim-chip gel-rim-turquoise' },
            { open: '!!#T#', close: '#', className: 'gel-rim-chip gel-rim-teal' },
            { open: '!!#C#', close: '#', className: 'gel-rim-chip gel-rim-cyan' },
            { open: '!!#B#', close: '#', className: 'gel-rim-chip gel-rim-blue' },
            { open: '!!#PR#', close: '#', className: 'gel-rim-chip gel-rim-purple' },
            { open: '!!#PK#', close: '#', className: 'gel-rim-chip gel-rim-pink' },
            { open: '!!#SL#', close: '#', className: 'gel-rim-chip gel-rim-slate' },
            { open: '!!#W#', close: '#', className: 'gel-rim-chip gel-rim-white' },
            { open: '!!#FG#', close: '#', className: 'gel-rim-chip gel-rim-fog' },
            { open: '!!#BK#', close: '#', className: 'gel-rim-chip gel-rim-black' },
            { open: '!!^R#', close: '#', className: 'gel-rimliquid-chip gel-rim-red' },
            { open: '!!^O#', close: '#', className: 'gel-rimliquid-chip gel-rim-orange' },
            { open: '!!^GL#', close: '#', className: 'gel-rimliquid-chip gel-rim-gold' },
            { open: '!!^Y#', close: '#', className: 'gel-rimliquid-chip gel-rim-yellow' },
            { open: '!!^L#', close: '#', className: 'gel-rimliquid-chip gel-rim-lime' },
            { open: '!!^G#', close: '#', className: 'gel-rimliquid-chip gel-rim-green' },
            { open: '!!^TU#', close: '#', className: 'gel-rimliquid-chip gel-rim-turquoise' },
            { open: '!!^T#', close: '#', className: 'gel-rimliquid-chip gel-rim-teal' },
            { open: '!!^C#', close: '#', className: 'gel-rimliquid-chip gel-rim-cyan' },
            { open: '!!^B#', close: '#', className: 'gel-rimliquid-chip gel-rim-blue' },
            { open: '!!^PR#', close: '#', className: 'gel-rimliquid-chip gel-rim-purple' },
            { open: '!!^PK#', close: '#', className: 'gel-rimliquid-chip gel-rim-pink' },
            { open: '!!^SL#', close: '#', className: 'gel-rimliquid-chip gel-rim-slate' },
            { open: '!!^W#', close: '#', className: 'gel-rimliquid-chip gel-rim-white' },
            { open: '!!^FG#', close: '#', className: 'gel-rimliquid-chip gel-rim-fog' },
            { open: '!!^BK#', close: '#', className: 'gel-rimliquid-chip gel-rim-black' },
            { open: '!!~R#', close: '#', className: 'gel-rimstripe-chip gel-rim-red' },
            { open: '!!~O#', close: '#', className: 'gel-rimstripe-chip gel-rim-orange' },
            { open: '!!~GL#', close: '#', className: 'gel-rimstripe-chip gel-rim-gold' },
            { open: '!!~Y#', close: '#', className: 'gel-rimstripe-chip gel-rim-yellow' },
            { open: '!!~L#', close: '#', className: 'gel-rimstripe-chip gel-rim-lime' },
            { open: '!!~G#', close: '#', className: 'gel-rimstripe-chip gel-rim-green' },
            { open: '!!~TU#', close: '#', className: 'gel-rimstripe-chip gel-rim-turquoise' },
            { open: '!!~T#', close: '#', className: 'gel-rimstripe-chip gel-rim-teal' },
            { open: '!!~C#', close: '#', className: 'gel-rimstripe-chip gel-rim-cyan' },
            { open: '!!~B#', close: '#', className: 'gel-rimstripe-chip gel-rim-blue' },
            { open: '!!~PR#', close: '#', className: 'gel-rimstripe-chip gel-rim-purple' },
            { open: '!!~PK#', close: '#', className: 'gel-rimstripe-chip gel-rim-pink' },
            { open: '!!~SL#', close: '#', className: 'gel-rimstripe-chip gel-rim-slate' },
            { open: '!!~W#', close: '#', className: 'gel-rimstripe-chip gel-rim-white' },
            { open: '!!~FG#', close: '#', className: 'gel-rimstripe-chip gel-rim-fog' },
            { open: '!!~BK#', close: '#', className: 'gel-rimstripe-chip gel-rim-black' },
            { open: '!!=R#', close: '#', className: 'gel-rimaccent-chip gel-rim-red' },
            { open: '!!=O#', close: '#', className: 'gel-rimaccent-chip gel-rim-orange' },
            { open: '!!=GL#', close: '#', className: 'gel-rimaccent-chip gel-rim-gold' },
            { open: '!!=Y#', close: '#', className: 'gel-rimaccent-chip gel-rim-yellow' },
            { open: '!!=L#', close: '#', className: 'gel-rimaccent-chip gel-rim-lime' },
            { open: '!!=G#', close: '#', className: 'gel-rimaccent-chip gel-rim-green' },
            { open: '!!=TU#', close: '#', className: 'gel-rimaccent-chip gel-rim-turquoise' },
            { open: '!!=T#', close: '#', className: 'gel-rimaccent-chip gel-rim-teal' },
            { open: '!!=C#', close: '#', className: 'gel-rimaccent-chip gel-rim-cyan' },
            { open: '!!=B#', close: '#', className: 'gel-rimaccent-chip gel-rim-blue' },
            { open: '!!=PR#', close: '#', className: 'gel-rimaccent-chip gel-rim-purple' },
            { open: '!!=PK#', close: '#', className: 'gel-rimaccent-chip gel-rim-pink' },
            { open: '!!=SL#', close: '#', className: 'gel-rimaccent-chip gel-rim-slate' },
            { open: '!!=W#', close: '#', className: 'gel-rimaccent-chip gel-rim-white' },
            { open: '!!=FG#', close: '#', className: 'gel-rimaccent-chip gel-rim-fog' },
            { open: '!!=BK#', close: '#', className: 'gel-rimaccent-chip gel-rim-black' },
            { open: '!!+R#', close: '#', className: 'gel-rimneon-chip gel-rim-red' },
            { open: '!!+O#', close: '#', className: 'gel-rimneon-chip gel-rim-orange' },
            { open: '!!+GL#', close: '#', className: 'gel-rimneon-chip gel-rim-gold' },
            { open: '!!+Y#', close: '#', className: 'gel-rimneon-chip gel-rim-yellow' },
            { open: '!!+L#', close: '#', className: 'gel-rimneon-chip gel-rim-lime' },
            { open: '!!+G#', close: '#', className: 'gel-rimneon-chip gel-rim-green' },
            { open: '!!+TU#', close: '#', className: 'gel-rimneon-chip gel-rim-turquoise' },
            { open: '!!+T#', close: '#', className: 'gel-rimneon-chip gel-rim-teal' },
            { open: '!!+C#', close: '#', className: 'gel-rimneon-chip gel-rim-cyan' },
            { open: '!!+B#', close: '#', className: 'gel-rimneon-chip gel-rim-blue' },
            { open: '!!+PR#', close: '#', className: 'gel-rimneon-chip gel-rim-purple' },
            { open: '!!+PK#', close: '#', className: 'gel-rimneon-chip gel-rim-pink' },
            { open: '!!+SL#', close: '#', className: 'gel-rimneon-chip gel-rim-slate' },
            { open: '!!+W#', close: '#', className: 'gel-rimneon-chip gel-rim-white' },
            { open: '!!+FG#', close: '#', className: 'gel-rimneon-chip gel-rim-fog' },
            { open: '!!+BK#', close: '#', className: 'gel-rimneon-chip gel-rim-black' },
            { open: '!!%R#', close: '#', className: 'gel-rimfrost-chip gel-rim-red' },
            { open: '!!%O#', close: '#', className: 'gel-rimfrost-chip gel-rim-orange' },
            { open: '!!%GL#', close: '#', className: 'gel-rimfrost-chip gel-rim-gold' },
            { open: '!!%Y#', close: '#', className: 'gel-rimfrost-chip gel-rim-yellow' },
            { open: '!!%L#', close: '#', className: 'gel-rimfrost-chip gel-rim-lime' },
            { open: '!!%G#', close: '#', className: 'gel-rimfrost-chip gel-rim-green' },
            { open: '!!%TU#', close: '#', className: 'gel-rimfrost-chip gel-rim-turquoise' },
            { open: '!!%T#', close: '#', className: 'gel-rimfrost-chip gel-rim-teal' },
            { open: '!!%C#', close: '#', className: 'gel-rimfrost-chip gel-rim-cyan' },
            { open: '!!%B#', close: '#', className: 'gel-rimfrost-chip gel-rim-blue' },
            { open: '!!%PR#', close: '#', className: 'gel-rimfrost-chip gel-rim-purple' },
            { open: '!!%PK#', close: '#', className: 'gel-rimfrost-chip gel-rim-pink' },
            { open: '!!%SL#', close: '#', className: 'gel-rimfrost-chip gel-rim-slate' },
            { open: '!!%W#', close: '#', className: 'gel-rimfrost-chip gel-rim-white' },
            { open: '!!%FG#', close: '#', className: 'gel-rimfrost-chip gel-rim-fog' },
            { open: '!!%BK#', close: '#', className: 'gel-rimfrost-chip gel-rim-black' },
            { open: '!!:R#', close: '#', className: 'gel-rimdouble-chip gel-rim-red' },
            { open: '!!:O#', close: '#', className: 'gel-rimdouble-chip gel-rim-orange' },
            { open: '!!:GL#', close: '#', className: 'gel-rimdouble-chip gel-rim-gold' },
            { open: '!!:Y#', close: '#', className: 'gel-rimdouble-chip gel-rim-yellow' },
            { open: '!!:L#', close: '#', className: 'gel-rimdouble-chip gel-rim-lime' },
            { open: '!!:G#', close: '#', className: 'gel-rimdouble-chip gel-rim-green' },
            { open: '!!:TU#', close: '#', className: 'gel-rimdouble-chip gel-rim-turquoise' },
            { open: '!!:T#', close: '#', className: 'gel-rimdouble-chip gel-rim-teal' },
            { open: '!!:C#', close: '#', className: 'gel-rimdouble-chip gel-rim-cyan' },
            { open: '!!:B#', close: '#', className: 'gel-rimdouble-chip gel-rim-blue' },
            { open: '!!:PR#', close: '#', className: 'gel-rimdouble-chip gel-rim-purple' },
            { open: '!!:PK#', close: '#', className: 'gel-rimdouble-chip gel-rim-pink' },
            { open: '!!:SL#', close: '#', className: 'gel-rimdouble-chip gel-rim-slate' },
            { open: '!!:W#', close: '#', className: 'gel-rimdouble-chip gel-rim-white' },
            { open: '!!:FG#', close: '#', className: 'gel-rimdouble-chip gel-rim-fog' },
            { open: '!!:BK#', close: '#', className: 'gel-rimdouble-chip gel-rim-black' },
            { open: '!!;R#', close: '#', className: 'gel-rimdots-chip gel-rim-red' },
            { open: '!!;O#', close: '#', className: 'gel-rimdots-chip gel-rim-orange' },
            { open: '!!;GL#', close: '#', className: 'gel-rimdots-chip gel-rim-gold' },
            { open: '!!;Y#', close: '#', className: 'gel-rimdots-chip gel-rim-yellow' },
            { open: '!!;L#', close: '#', className: 'gel-rimdots-chip gel-rim-lime' },
            { open: '!!;G#', close: '#', className: 'gel-rimdots-chip gel-rim-green' },
            { open: '!!;TU#', close: '#', className: 'gel-rimdots-chip gel-rim-turquoise' },
            { open: '!!;T#', close: '#', className: 'gel-rimdots-chip gel-rim-teal' },
            { open: '!!;C#', close: '#', className: 'gel-rimdots-chip gel-rim-cyan' },
            { open: '!!;B#', close: '#', className: 'gel-rimdots-chip gel-rim-blue' },
            { open: '!!;PR#', close: '#', className: 'gel-rimdots-chip gel-rim-purple' },
            { open: '!!;PK#', close: '#', className: 'gel-rimdots-chip gel-rim-pink' },
            { open: '!!;SL#', close: '#', className: 'gel-rimdots-chip gel-rim-slate' },
            { open: '!!;W#', close: '#', className: 'gel-rimdots-chip gel-rim-white' },
            { open: '!!;FG#', close: '#', className: 'gel-rimdots-chip gel-rim-fog' },
            { open: '!!;BK#', close: '#', className: 'gel-rimdots-chip gel-rim-black' },
            { open: '!!-R#', close: '#', className: 'gel-rimpearl-chip gel-rim-red' },
            { open: '!!-O#', close: '#', className: 'gel-rimpearl-chip gel-rim-orange' },
            { open: '!!-GL#', close: '#', className: 'gel-rimpearl-chip gel-rim-gold' },
            { open: '!!-Y#', close: '#', className: 'gel-rimpearl-chip gel-rim-yellow' },
            { open: '!!-L#', close: '#', className: 'gel-rimpearl-chip gel-rim-lime' },
            { open: '!!-G#', close: '#', className: 'gel-rimpearl-chip gel-rim-green' },
            { open: '!!-TU#', close: '#', className: 'gel-rimpearl-chip gel-rim-turquoise' },
            { open: '!!-T#', close: '#', className: 'gel-rimpearl-chip gel-rim-teal' },
            { open: '!!-C#', close: '#', className: 'gel-rimpearl-chip gel-rim-cyan' },
            { open: '!!-B#', close: '#', className: 'gel-rimpearl-chip gel-rim-blue' },
            { open: '!!-PR#', close: '#', className: 'gel-rimpearl-chip gel-rim-purple' },
            { open: '!!-PK#', close: '#', className: 'gel-rimpearl-chip gel-rim-pink' },
            { open: '!!-SL#', close: '#', className: 'gel-rimpearl-chip gel-rim-slate' },
            { open: '!!-W#', close: '#', className: 'gel-rimpearl-chip gel-rim-white' },
            { open: '!!-FG#', close: '#', className: 'gel-rimpearl-chip gel-rim-fog' },
            { open: '!!-BK#', close: '#', className: 'gel-rimpearl-chip gel-rim-black' },
            { open: '!!?R#', close: '#', className: 'gel-rimsteel-chip gel-rim-red' },
            { open: '!!?O#', close: '#', className: 'gel-rimsteel-chip gel-rim-orange' },
            { open: '!!?GL#', close: '#', className: 'gel-rimsteel-chip gel-rim-gold' },
            { open: '!!?Y#', close: '#', className: 'gel-rimsteel-chip gel-rim-yellow' },
            { open: '!!?L#', close: '#', className: 'gel-rimsteel-chip gel-rim-lime' },
            { open: '!!?G#', close: '#', className: 'gel-rimsteel-chip gel-rim-green' },
            { open: '!!?TU#', close: '#', className: 'gel-rimsteel-chip gel-rim-turquoise' },
            { open: '!!?T#', close: '#', className: 'gel-rimsteel-chip gel-rim-teal' },
            { open: '!!?C#', close: '#', className: 'gel-rimsteel-chip gel-rim-cyan' },
            { open: '!!?B#', close: '#', className: 'gel-rimsteel-chip gel-rim-blue' },
            { open: '!!?PR#', close: '#', className: 'gel-rimsteel-chip gel-rim-purple' },
            { open: '!!?PK#', close: '#', className: 'gel-rimsteel-chip gel-rim-pink' },
            { open: '!!?SL#', close: '#', className: 'gel-rimsteel-chip gel-rim-slate' },
            { open: '!!?W#', close: '#', className: 'gel-rimsteel-chip gel-rim-white' },
            { open: '!!?FG#', close: '#', className: 'gel-rimsteel-chip gel-rim-fog' },
            { open: '!!?BK#', close: '#', className: 'gel-rimsteel-chip gel-rim-black' },
            { open: '!!/R#', close: '#', className: 'gel-rimaurora-chip gel-rim-red' },
            { open: '!!/O#', close: '#', className: 'gel-rimaurora-chip gel-rim-orange' },
            { open: '!!/GL#', close: '#', className: 'gel-rimaurora-chip gel-rim-gold' },
            { open: '!!/Y#', close: '#', className: 'gel-rimaurora-chip gel-rim-yellow' },
            { open: '!!/L#', close: '#', className: 'gel-rimaurora-chip gel-rim-lime' },
            { open: '!!/G#', close: '#', className: 'gel-rimaurora-chip gel-rim-green' },
            { open: '!!/TU#', close: '#', className: 'gel-rimaurora-chip gel-rim-turquoise' },
            { open: '!!/T#', close: '#', className: 'gel-rimaurora-chip gel-rim-teal' },
            { open: '!!/C#', close: '#', className: 'gel-rimaurora-chip gel-rim-cyan' },
            { open: '!!/B#', close: '#', className: 'gel-rimaurora-chip gel-rim-blue' },
            { open: '!!/PR#', close: '#', className: 'gel-rimaurora-chip gel-rim-purple' },
            { open: '!!/PK#', close: '#', className: 'gel-rimaurora-chip gel-rim-pink' },
            { open: '!!/SL#', close: '#', className: 'gel-rimaurora-chip gel-rim-slate' },
            { open: '!!/W#', close: '#', className: 'gel-rimaurora-chip gel-rim-white' },
            { open: '!!/FG#', close: '#', className: 'gel-rimaurora-chip gel-rim-fog' },
            { open: '!!/BK#', close: '#', className: 'gel-rimaurora-chip gel-rim-black' },
            { open: '!!*R#', close: '#', className: 'gel-rimjelly-chip gel-rim-red' },
            { open: '!!*O#', close: '#', className: 'gel-rimjelly-chip gel-rim-orange' },
            { open: '!!*GL#', close: '#', className: 'gel-rimjelly-chip gel-rim-gold' },
            { open: '!!*Y#', close: '#', className: 'gel-rimjelly-chip gel-rim-yellow' },
            { open: '!!*L#', close: '#', className: 'gel-rimjelly-chip gel-rim-lime' },
            { open: '!!*G#', close: '#', className: 'gel-rimjelly-chip gel-rim-green' },
            { open: '!!*TU#', close: '#', className: 'gel-rimjelly-chip gel-rim-turquoise' },
            { open: '!!*T#', close: '#', className: 'gel-rimjelly-chip gel-rim-teal' },
            { open: '!!*C#', close: '#', className: 'gel-rimjelly-chip gel-rim-cyan' },
            { open: '!!*B#', close: '#', className: 'gel-rimjelly-chip gel-rim-blue' },
            { open: '!!*PR#', close: '#', className: 'gel-rimjelly-chip gel-rim-purple' },
            { open: '!!*PK#', close: '#', className: 'gel-rimjelly-chip gel-rim-pink' },
            { open: '!!*SL#', close: '#', className: 'gel-rimjelly-chip gel-rim-slate' },
            { open: '!!*W#', close: '#', className: 'gel-rimjelly-chip gel-rim-white' },
            { open: '!!*FG#', close: '#', className: 'gel-rimjelly-chip gel-rim-fog' },
            { open: '!!*BK#', close: '#', className: 'gel-rimjelly-chip gel-rim-black' },
            { open: '!!@R#', close: '#', className: 'gel-rimhail-chip gel-rim-red' },
            { open: '!!@O#', close: '#', className: 'gel-rimhail-chip gel-rim-orange' },
            { open: '!!@GL#', close: '#', className: 'gel-rimhail-chip gel-rim-gold' },
            { open: '!!@Y#', close: '#', className: 'gel-rimhail-chip gel-rim-yellow' },
            { open: '!!@L#', close: '#', className: 'gel-rimhail-chip gel-rim-lime' },
            { open: '!!@G#', close: '#', className: 'gel-rimhail-chip gel-rim-green' },
            { open: '!!@TU#', close: '#', className: 'gel-rimhail-chip gel-rim-turquoise' },
            { open: '!!@T#', close: '#', className: 'gel-rimhail-chip gel-rim-teal' },
            { open: '!!@C#', close: '#', className: 'gel-rimhail-chip gel-rim-cyan' },
            { open: '!!@B#', close: '#', className: 'gel-rimhail-chip gel-rim-blue' },
            { open: '!!@PR#', close: '#', className: 'gel-rimhail-chip gel-rim-purple' },
            { open: '!!@PK#', close: '#', className: 'gel-rimhail-chip gel-rim-pink' },
            { open: '!!@SL#', close: '#', className: 'gel-rimhail-chip gel-rim-slate' },
            { open: '!!@W#', close: '#', className: 'gel-rimhail-chip gel-rim-white' },
            { open: '!!@FG#', close: '#', className: 'gel-rimhail-chip gel-rim-fog' },
            { open: '!!@BK#', close: '#', className: 'gel-rimhail-chip gel-rim-black' },
            { open: '!!&R#', close: '#', className: 'gel-rhwash-chip gel-rim-red' },
            { open: '!!&O#', close: '#', className: 'gel-rhwash-chip gel-rim-orange' },
            { open: '!!&GL#', close: '#', className: 'gel-rhwash-chip gel-rim-gold' },
            { open: '!!&Y#', close: '#', className: 'gel-rhwash-chip gel-rim-yellow' },
            { open: '!!&L#', close: '#', className: 'gel-rhwash-chip gel-rim-lime' },
            { open: '!!&G#', close: '#', className: 'gel-rhwash-chip gel-rim-green' },
            { open: '!!&TU#', close: '#', className: 'gel-rhwash-chip gel-rim-turquoise' },
            { open: '!!&T#', close: '#', className: 'gel-rhwash-chip gel-rim-teal' },
            { open: '!!&C#', close: '#', className: 'gel-rhwash-chip gel-rim-cyan' },
            { open: '!!&B#', close: '#', className: 'gel-rhwash-chip gel-rim-blue' },
            { open: '!!&PR#', close: '#', className: 'gel-rhwash-chip gel-rim-purple' },
            { open: '!!&PK#', close: '#', className: 'gel-rhwash-chip gel-rim-pink' },
            { open: '!!&W#', close: '#', className: 'gel-rhwash-chip gel-rim-white' },
            { open: '!!&FG#', close: '#', className: 'gel-rhwash-chip gel-rim-fog' },
            { open: '!!&SL#', close: '#', className: 'gel-rhwash-chip gel-rim-slate' },
            { open: '!!&BK#', close: '#', className: 'gel-rhwash-chip gel-rim-black' },
            { open: '!!<R#', close: '#', className: 'gel-rhneon-chip gel-rim-red' },
            { open: '!!<O#', close: '#', className: 'gel-rhneon-chip gel-rim-orange' },
            { open: '!!<GL#', close: '#', className: 'gel-rhneon-chip gel-rim-gold' },
            { open: '!!<Y#', close: '#', className: 'gel-rhneon-chip gel-rim-yellow' },
            { open: '!!<L#', close: '#', className: 'gel-rhneon-chip gel-rim-lime' },
            { open: '!!<G#', close: '#', className: 'gel-rhneon-chip gel-rim-green' },
            { open: '!!<TU#', close: '#', className: 'gel-rhneon-chip gel-rim-turquoise' },
            { open: '!!<T#', close: '#', className: 'gel-rhneon-chip gel-rim-teal' },
            { open: '!!<C#', close: '#', className: 'gel-rhneon-chip gel-rim-cyan' },
            { open: '!!<B#', close: '#', className: 'gel-rhneon-chip gel-rim-blue' },
            { open: '!!<PR#', close: '#', className: 'gel-rhneon-chip gel-rim-purple' },
            { open: '!!<PK#', close: '#', className: 'gel-rhneon-chip gel-rim-pink' },
            { open: '!!<W#', close: '#', className: 'gel-rhneon-chip gel-rim-white' },
            { open: '!!<FG#', close: '#', className: 'gel-rhneon-chip gel-rim-fog' },
            { open: '!!<SL#', close: '#', className: 'gel-rhneon-chip gel-rim-slate' },
            { open: '!!<BK#', close: '#', className: 'gel-rhneon-chip gel-rim-black' },
            { open: '!!>R#', close: '#', className: 'gel-rhpencil-chip gel-rim-red' },
            { open: '!!>O#', close: '#', className: 'gel-rhpencil-chip gel-rim-orange' },
            { open: '!!>GL#', close: '#', className: 'gel-rhpencil-chip gel-rim-gold' },
            { open: '!!>Y#', close: '#', className: 'gel-rhpencil-chip gel-rim-yellow' },
            { open: '!!>L#', close: '#', className: 'gel-rhpencil-chip gel-rim-lime' },
            { open: '!!>G#', close: '#', className: 'gel-rhpencil-chip gel-rim-green' },
            { open: '!!>TU#', close: '#', className: 'gel-rhpencil-chip gel-rim-turquoise' },
            { open: '!!>T#', close: '#', className: 'gel-rhpencil-chip gel-rim-teal' },
            { open: '!!>C#', close: '#', className: 'gel-rhpencil-chip gel-rim-cyan' },
            { open: '!!>B#', close: '#', className: 'gel-rhpencil-chip gel-rim-blue' },
            { open: '!!>PR#', close: '#', className: 'gel-rhpencil-chip gel-rim-purple' },
            { open: '!!>PK#', close: '#', className: 'gel-rhpencil-chip gel-rim-pink' },
            { open: '!!>W#', close: '#', className: 'gel-rhpencil-chip gel-rim-white' },
            { open: '!!>FG#', close: '#', className: 'gel-rhpencil-chip gel-rim-fog' },
            { open: '!!>SL#', close: '#', className: 'gel-rhpencil-chip gel-rim-slate' },
            { open: '!!>BK#', close: '#', className: 'gel-rhpencil-chip gel-rim-black' },
            { open: '!!(R#', close: '#', className: 'gel-rhbrush-chip gel-rim-red' },
            { open: '!!(O#', close: '#', className: 'gel-rhbrush-chip gel-rim-orange' },
            { open: '!!(GL#', close: '#', className: 'gel-rhbrush-chip gel-rim-gold' },
            { open: '!!(Y#', close: '#', className: 'gel-rhbrush-chip gel-rim-yellow' },
            { open: '!!(L#', close: '#', className: 'gel-rhbrush-chip gel-rim-lime' },
            { open: '!!(G#', close: '#', className: 'gel-rhbrush-chip gel-rim-green' },
            { open: '!!(TU#', close: '#', className: 'gel-rhbrush-chip gel-rim-turquoise' },
            { open: '!!(T#', close: '#', className: 'gel-rhbrush-chip gel-rim-teal' },
            { open: '!!(C#', close: '#', className: 'gel-rhbrush-chip gel-rim-cyan' },
            { open: '!!(B#', close: '#', className: 'gel-rhbrush-chip gel-rim-blue' },
            { open: '!!(PR#', close: '#', className: 'gel-rhbrush-chip gel-rim-purple' },
            { open: '!!(PK#', close: '#', className: 'gel-rhbrush-chip gel-rim-pink' },
            { open: '!!(W#', close: '#', className: 'gel-rhbrush-chip gel-rim-white' },
            { open: '!!(FG#', close: '#', className: 'gel-rhbrush-chip gel-rim-fog' },
            { open: '!!(SL#', close: '#', className: 'gel-rhbrush-chip gel-rim-slate' },
            { open: '!!(BK#', close: '#', className: 'gel-rhbrush-chip gel-rim-black' },
            { open: '!!)R#', close: '#', className: 'gel-rhtape-chip gel-rim-red' },
            { open: '!!)O#', close: '#', className: 'gel-rhtape-chip gel-rim-orange' },
            { open: '!!)GL#', close: '#', className: 'gel-rhtape-chip gel-rim-gold' },
            { open: '!!)Y#', close: '#', className: 'gel-rhtape-chip gel-rim-yellow' },
            { open: '!!)L#', close: '#', className: 'gel-rhtape-chip gel-rim-lime' },
            { open: '!!)G#', close: '#', className: 'gel-rhtape-chip gel-rim-green' },
            { open: '!!)TU#', close: '#', className: 'gel-rhtape-chip gel-rim-turquoise' },
            { open: '!!)T#', close: '#', className: 'gel-rhtape-chip gel-rim-teal' },
            { open: '!!)C#', close: '#', className: 'gel-rhtape-chip gel-rim-cyan' },
            { open: '!!)B#', close: '#', className: 'gel-rhtape-chip gel-rim-blue' },
            { open: '!!)PR#', close: '#', className: 'gel-rhtape-chip gel-rim-purple' },
            { open: '!!)PK#', close: '#', className: 'gel-rhtape-chip gel-rim-pink' },
            { open: '!!)W#', close: '#', className: 'gel-rhtape-chip gel-rim-white' },
            { open: '!!)FG#', close: '#', className: 'gel-rhtape-chip gel-rim-fog' },
            { open: '!!)SL#', close: '#', className: 'gel-rhtape-chip gel-rim-slate' },
            { open: '!!)BK#', close: '#', className: 'gel-rhtape-chip gel-rim-black' },
            { open: '!![R#', close: '#', className: 'gel-rhbars-chip gel-rim-red' },
            { open: '!![O#', close: '#', className: 'gel-rhbars-chip gel-rim-orange' },
            { open: '!![GL#', close: '#', className: 'gel-rhbars-chip gel-rim-gold' },
            { open: '!![Y#', close: '#', className: 'gel-rhbars-chip gel-rim-yellow' },
            { open: '!![L#', close: '#', className: 'gel-rhbars-chip gel-rim-lime' },
            { open: '!![G#', close: '#', className: 'gel-rhbars-chip gel-rim-green' },
            { open: '!![TU#', close: '#', className: 'gel-rhbars-chip gel-rim-turquoise' },
            { open: '!![T#', close: '#', className: 'gel-rhbars-chip gel-rim-teal' },
            { open: '!![C#', close: '#', className: 'gel-rhbars-chip gel-rim-cyan' },
            { open: '!![B#', close: '#', className: 'gel-rhbars-chip gel-rim-blue' },
            { open: '!![PR#', close: '#', className: 'gel-rhbars-chip gel-rim-purple' },
            { open: '!![PK#', close: '#', className: 'gel-rhbars-chip gel-rim-pink' },
            { open: '!![W#', close: '#', className: 'gel-rhbars-chip gel-rim-white' },
            { open: '!![FG#', close: '#', className: 'gel-rhbars-chip gel-rim-fog' },
            { open: '!![SL#', close: '#', className: 'gel-rhbars-chip gel-rim-slate' },
            { open: '!![BK#', close: '#', className: 'gel-rhbars-chip gel-rim-black' },
            { open: '!!]R#', close: '#', className: 'gel-rhdots-chip gel-rim-red' },
            { open: '!!]O#', close: '#', className: 'gel-rhdots-chip gel-rim-orange' },
            { open: '!!]GL#', close: '#', className: 'gel-rhdots-chip gel-rim-gold' },
            { open: '!!]Y#', close: '#', className: 'gel-rhdots-chip gel-rim-yellow' },
            { open: '!!]L#', close: '#', className: 'gel-rhdots-chip gel-rim-lime' },
            { open: '!!]G#', close: '#', className: 'gel-rhdots-chip gel-rim-green' },
            { open: '!!]TU#', close: '#', className: 'gel-rhdots-chip gel-rim-turquoise' },
            { open: '!!]T#', close: '#', className: 'gel-rhdots-chip gel-rim-teal' },
            { open: '!!]C#', close: '#', className: 'gel-rhdots-chip gel-rim-cyan' },
            { open: '!!]B#', close: '#', className: 'gel-rhdots-chip gel-rim-blue' },
            { open: '!!]PR#', close: '#', className: 'gel-rhdots-chip gel-rim-purple' },
            { open: '!!]PK#', close: '#', className: 'gel-rhdots-chip gel-rim-pink' },
            { open: '!!]W#', close: '#', className: 'gel-rhdots-chip gel-rim-white' },
            { open: '!!]FG#', close: '#', className: 'gel-rhdots-chip gel-rim-fog' },
            { open: '!!]SL#', close: '#', className: 'gel-rhdots-chip gel-rim-slate' },
            { open: '!!]BK#', close: '#', className: 'gel-rhdots-chip gel-rim-black' },
            { open: '!!{R#', close: '#', className: 'gel-rhsel-chip gel-rim-red' },
            { open: '!!{O#', close: '#', className: 'gel-rhsel-chip gel-rim-orange' },
            { open: '!!{GL#', close: '#', className: 'gel-rhsel-chip gel-rim-gold' },
            { open: '!!{Y#', close: '#', className: 'gel-rhsel-chip gel-rim-yellow' },
            { open: '!!{L#', close: '#', className: 'gel-rhsel-chip gel-rim-lime' },
            { open: '!!{G#', close: '#', className: 'gel-rhsel-chip gel-rim-green' },
            { open: '!!{TU#', close: '#', className: 'gel-rhsel-chip gel-rim-turquoise' },
            { open: '!!{T#', close: '#', className: 'gel-rhsel-chip gel-rim-teal' },
            { open: '!!{C#', close: '#', className: 'gel-rhsel-chip gel-rim-cyan' },
            { open: '!!{B#', close: '#', className: 'gel-rhsel-chip gel-rim-blue' },
            { open: '!!{PR#', close: '#', className: 'gel-rhsel-chip gel-rim-purple' },
            { open: '!!{PK#', close: '#', className: 'gel-rhsel-chip gel-rim-pink' },
            { open: '!!{W#', close: '#', className: 'gel-rhsel-chip gel-rim-white' },
            { open: '!!{FG#', close: '#', className: 'gel-rhsel-chip gel-rim-fog' },
            { open: '!!{SL#', close: '#', className: 'gel-rhsel-chip gel-rim-slate' },
            { open: '!!{BK#', close: '#', className: 'gel-rhsel-chip gel-rim-black' },
            { open: '!!}R#', close: '#', className: 'gel-rhspot-chip gel-rim-red' },
            { open: '!!}O#', close: '#', className: 'gel-rhspot-chip gel-rim-orange' },
            { open: '!!}GL#', close: '#', className: 'gel-rhspot-chip gel-rim-gold' },
            { open: '!!}Y#', close: '#', className: 'gel-rhspot-chip gel-rim-yellow' },
            { open: '!!}L#', close: '#', className: 'gel-rhspot-chip gel-rim-lime' },
            { open: '!!}G#', close: '#', className: 'gel-rhspot-chip gel-rim-green' },
            { open: '!!}TU#', close: '#', className: 'gel-rhspot-chip gel-rim-turquoise' },
            { open: '!!}T#', close: '#', className: 'gel-rhspot-chip gel-rim-teal' },
            { open: '!!}C#', close: '#', className: 'gel-rhspot-chip gel-rim-cyan' },
            { open: '!!}B#', close: '#', className: 'gel-rhspot-chip gel-rim-blue' },
            { open: '!!}PR#', close: '#', className: 'gel-rhspot-chip gel-rim-purple' },
            { open: '!!}PK#', close: '#', className: 'gel-rhspot-chip gel-rim-pink' },
            { open: '!!}W#', close: '#', className: 'gel-rhspot-chip gel-rim-white' },
            { open: '!!}FG#', close: '#', className: 'gel-rhspot-chip gel-rim-fog' },
            { open: '!!}SL#', close: '#', className: 'gel-rhspot-chip gel-rim-slate' },
            { open: '!!}BK#', close: '#', className: 'gel-rhspot-chip gel-rim-black' },
            { open: '!!|R#', close: '#', className: 'gel-rhchalk-chip gel-rim-red' },
            { open: '!!|O#', close: '#', className: 'gel-rhchalk-chip gel-rim-orange' },
            { open: '!!|GL#', close: '#', className: 'gel-rhchalk-chip gel-rim-gold' },
            { open: '!!|Y#', close: '#', className: 'gel-rhchalk-chip gel-rim-yellow' },
            { open: '!!|L#', close: '#', className: 'gel-rhchalk-chip gel-rim-lime' },
            { open: '!!|G#', close: '#', className: 'gel-rhchalk-chip gel-rim-green' },
            { open: '!!|TU#', close: '#', className: 'gel-rhchalk-chip gel-rim-turquoise' },
            { open: '!!|T#', close: '#', className: 'gel-rhchalk-chip gel-rim-teal' },
            { open: '!!|C#', close: '#', className: 'gel-rhchalk-chip gel-rim-cyan' },
            { open: '!!|B#', close: '#', className: 'gel-rhchalk-chip gel-rim-blue' },
            { open: '!!|PR#', close: '#', className: 'gel-rhchalk-chip gel-rim-purple' },
            { open: '!!|PK#', close: '#', className: 'gel-rhchalk-chip gel-rim-pink' },
            { open: '!!|W#', close: '#', className: 'gel-rhchalk-chip gel-rim-white' },
            { open: '!!|FG#', close: '#', className: 'gel-rhchalk-chip gel-rim-fog' },
            { open: '!!|SL#', close: '#', className: 'gel-rhchalk-chip gel-rim-slate' },
            { open: '!!|BK#', close: '#', className: 'gel-rhchalk-chip gel-rim-black' },
            { open: '!!_R#', close: '#', className: 'gel-rhcrayon-chip gel-rim-red' },
            { open: '!!_O#', close: '#', className: 'gel-rhcrayon-chip gel-rim-orange' },
            { open: '!!_GL#', close: '#', className: 'gel-rhcrayon-chip gel-rim-gold' },
            { open: '!!_Y#', close: '#', className: 'gel-rhcrayon-chip gel-rim-yellow' },
            { open: '!!_L#', close: '#', className: 'gel-rhcrayon-chip gel-rim-lime' },
            { open: '!!_G#', close: '#', className: 'gel-rhcrayon-chip gel-rim-green' },
            { open: '!!_TU#', close: '#', className: 'gel-rhcrayon-chip gel-rim-turquoise' },
            { open: '!!_T#', close: '#', className: 'gel-rhcrayon-chip gel-rim-teal' },
            { open: '!!_C#', close: '#', className: 'gel-rhcrayon-chip gel-rim-cyan' },
            { open: '!!_B#', close: '#', className: 'gel-rhcrayon-chip gel-rim-blue' },
            { open: '!!_PR#', close: '#', className: 'gel-rhcrayon-chip gel-rim-purple' },
            { open: '!!_PK#', close: '#', className: 'gel-rhcrayon-chip gel-rim-pink' },
            { open: '!!_W#', close: '#', className: 'gel-rhcrayon-chip gel-rim-white' },
            { open: '!!_FG#', close: '#', className: 'gel-rhcrayon-chip gel-rim-fog' },
            { open: '!!_SL#', close: '#', className: 'gel-rhcrayon-chip gel-rim-slate' },
            { open: '!!_BK#', close: '#', className: 'gel-rhcrayon-chip gel-rim-black' },
            { open: '!!,R#', close: '#', className: 'gel-rhglit-chip gel-rim-red' },
            { open: '!!,O#', close: '#', className: 'gel-rhglit-chip gel-rim-orange' },
            { open: '!!,GL#', close: '#', className: 'gel-rhglit-chip gel-rim-gold' },
            { open: '!!,Y#', close: '#', className: 'gel-rhglit-chip gel-rim-yellow' },
            { open: '!!,L#', close: '#', className: 'gel-rhglit-chip gel-rim-lime' },
            { open: '!!,G#', close: '#', className: 'gel-rhglit-chip gel-rim-green' },
            { open: '!!,TU#', close: '#', className: 'gel-rhglit-chip gel-rim-turquoise' },
            { open: '!!,T#', close: '#', className: 'gel-rhglit-chip gel-rim-teal' },
            { open: '!!,C#', close: '#', className: 'gel-rhglit-chip gel-rim-cyan' },
            { open: '!!,B#', close: '#', className: 'gel-rhglit-chip gel-rim-blue' },
            { open: '!!,PR#', close: '#', className: 'gel-rhglit-chip gel-rim-purple' },
            { open: '!!,PK#', close: '#', className: 'gel-rhglit-chip gel-rim-pink' },
            { open: '!!,W#', close: '#', className: 'gel-rhglit-chip gel-rim-white' },
            { open: '!!,FG#', close: '#', className: 'gel-rhglit-chip gel-rim-fog' },
            { open: '!!,SL#', close: '#', className: 'gel-rhglit-chip gel-rim-slate' },
            { open: '!!,BK#', close: '#', className: 'gel-rhglit-chip gel-rim-black' },
            { open: '!!.R#', close: '#', className: 'gel-rhwater-chip gel-rim-red' },
            { open: '!!.O#', close: '#', className: 'gel-rhwater-chip gel-rim-orange' },
            { open: '!!.GL#', close: '#', className: 'gel-rhwater-chip gel-rim-gold' },
            { open: '!!.Y#', close: '#', className: 'gel-rhwater-chip gel-rim-yellow' },
            { open: '!!.L#', close: '#', className: 'gel-rhwater-chip gel-rim-lime' },
            { open: '!!.G#', close: '#', className: 'gel-rhwater-chip gel-rim-green' },
            { open: '!!.TU#', close: '#', className: 'gel-rhwater-chip gel-rim-turquoise' },
            { open: '!!.T#', close: '#', className: 'gel-rhwater-chip gel-rim-teal' },
            { open: '!!.C#', close: '#', className: 'gel-rhwater-chip gel-rim-cyan' },
            { open: '!!.B#', close: '#', className: 'gel-rhwater-chip gel-rim-blue' },
            { open: '!!.PR#', close: '#', className: 'gel-rhwater-chip gel-rim-purple' },
            { open: '!!.PK#', close: '#', className: 'gel-rhwater-chip gel-rim-pink' },
            { open: '!!.W#', close: '#', className: 'gel-rhwater-chip gel-rim-white' },
            { open: '!!.FG#', close: '#', className: 'gel-rhwater-chip gel-rim-fog' },
            { open: '!!.SL#', close: '#', className: 'gel-rhwater-chip gel-rim-slate' },
            { open: '!!.BK#', close: '#', className: 'gel-rhwater-chip gel-rim-black' },
            { open: '!!"R#', close: '#', className: 'gel-rhscrib-chip gel-rim-red' },
            { open: '!!"O#', close: '#', className: 'gel-rhscrib-chip gel-rim-orange' },
            { open: '!!"GL#', close: '#', className: 'gel-rhscrib-chip gel-rim-gold' },
            { open: '!!"Y#', close: '#', className: 'gel-rhscrib-chip gel-rim-yellow' },
            { open: '!!"L#', close: '#', className: 'gel-rhscrib-chip gel-rim-lime' },
            { open: '!!"G#', close: '#', className: 'gel-rhscrib-chip gel-rim-green' },
            { open: '!!"TU#', close: '#', className: 'gel-rhscrib-chip gel-rim-turquoise' },
            { open: '!!"T#', close: '#', className: 'gel-rhscrib-chip gel-rim-teal' },
            { open: '!!"C#', close: '#', className: 'gel-rhscrib-chip gel-rim-cyan' },
            { open: '!!"B#', close: '#', className: 'gel-rhscrib-chip gel-rim-blue' },
            { open: '!!"PR#', close: '#', className: 'gel-rhscrib-chip gel-rim-purple' },
            { open: '!!"PK#', close: '#', className: 'gel-rhscrib-chip gel-rim-pink' },
            { open: '!!"W#', close: '#', className: 'gel-rhscrib-chip gel-rim-white' },
            { open: '!!"FG#', close: '#', className: 'gel-rhscrib-chip gel-rim-fog' },
            { open: '!!"SL#', close: '#', className: 'gel-rhscrib-chip gel-rim-slate' },
            { open: '!!"BK#', close: '#', className: 'gel-rhscrib-chip gel-rim-black' },
            { open: '!!\'R#', close: '#', className: 'gel-rhsticky-chip gel-rim-red' },
            { open: '!!\'O#', close: '#', className: 'gel-rhsticky-chip gel-rim-orange' },
            { open: '!!\'GL#', close: '#', className: 'gel-rhsticky-chip gel-rim-gold' },
            { open: '!!\'Y#', close: '#', className: 'gel-rhsticky-chip gel-rim-yellow' },
            { open: '!!\'L#', close: '#', className: 'gel-rhsticky-chip gel-rim-lime' },
            { open: '!!\'G#', close: '#', className: 'gel-rhsticky-chip gel-rim-green' },
            { open: '!!\'TU#', close: '#', className: 'gel-rhsticky-chip gel-rim-turquoise' },
            { open: '!!\'T#', close: '#', className: 'gel-rhsticky-chip gel-rim-teal' },
            { open: '!!\'C#', close: '#', className: 'gel-rhsticky-chip gel-rim-cyan' },
            { open: '!!\'B#', close: '#', className: 'gel-rhsticky-chip gel-rim-blue' },
            { open: '!!\'PR#', close: '#', className: 'gel-rhsticky-chip gel-rim-purple' },
            { open: '!!\'PK#', close: '#', className: 'gel-rhsticky-chip gel-rim-pink' },
            { open: '!!\'W#', close: '#', className: 'gel-rhsticky-chip gel-rim-white' },
            { open: '!!\'FG#', close: '#', className: 'gel-rhsticky-chip gel-rim-fog' },
            { open: '!!\'SL#', close: '#', className: 'gel-rhsticky-chip gel-rim-slate' },
            { open: '!!\'BK#', close: '#', className: 'gel-rhsticky-chip gel-rim-black' },
            { open: '!!1R#', close: '#', className: 'gel-rhglow-chip gel-rim-red' },
            { open: '!!1O#', close: '#', className: 'gel-rhglow-chip gel-rim-orange' },
            { open: '!!1GL#', close: '#', className: 'gel-rhglow-chip gel-rim-gold' },
            { open: '!!1Y#', close: '#', className: 'gel-rhglow-chip gel-rim-yellow' },
            { open: '!!1L#', close: '#', className: 'gel-rhglow-chip gel-rim-lime' },
            { open: '!!1G#', close: '#', className: 'gel-rhglow-chip gel-rim-green' },
            { open: '!!1TU#', close: '#', className: 'gel-rhglow-chip gel-rim-turquoise' },
            { open: '!!1T#', close: '#', className: 'gel-rhglow-chip gel-rim-teal' },
            { open: '!!1C#', close: '#', className: 'gel-rhglow-chip gel-rim-cyan' },
            { open: '!!1B#', close: '#', className: 'gel-rhglow-chip gel-rim-blue' },
            { open: '!!1PR#', close: '#', className: 'gel-rhglow-chip gel-rim-purple' },
            { open: '!!1PK#', close: '#', className: 'gel-rhglow-chip gel-rim-pink' },
            { open: '!!1W#', close: '#', className: 'gel-rhglow-chip gel-rim-white' },
            { open: '!!1FG#', close: '#', className: 'gel-rhglow-chip gel-rim-fog' },
            { open: '!!1SL#', close: '#', className: 'gel-rhglow-chip gel-rim-slate' },
            { open: '!!1BK#', close: '#', className: 'gel-rhglow-chip gel-rim-black' },
            { open: '!!2R#', close: '#', className: 'gel-rhsun-chip gel-rim-red' },
            { open: '!!2O#', close: '#', className: 'gel-rhsun-chip gel-rim-orange' },
            { open: '!!2GL#', close: '#', className: 'gel-rhsun-chip gel-rim-gold' },
            { open: '!!2Y#', close: '#', className: 'gel-rhsun-chip gel-rim-yellow' },
            { open: '!!2L#', close: '#', className: 'gel-rhsun-chip gel-rim-lime' },
            { open: '!!2G#', close: '#', className: 'gel-rhsun-chip gel-rim-green' },
            { open: '!!2TU#', close: '#', className: 'gel-rhsun-chip gel-rim-turquoise' },
            { open: '!!2T#', close: '#', className: 'gel-rhsun-chip gel-rim-teal' },
            { open: '!!2C#', close: '#', className: 'gel-rhsun-chip gel-rim-cyan' },
            { open: '!!2B#', close: '#', className: 'gel-rhsun-chip gel-rim-blue' },
            { open: '!!2PR#', close: '#', className: 'gel-rhsun-chip gel-rim-purple' },
            { open: '!!2PK#', close: '#', className: 'gel-rhsun-chip gel-rim-pink' },
            { open: '!!2W#', close: '#', className: 'gel-rhsun-chip gel-rim-white' },
            { open: '!!2FG#', close: '#', className: 'gel-rhsun-chip gel-rim-fog' },
            { open: '!!2SL#', close: '#', className: 'gel-rhsun-chip gel-rim-slate' },
            { open: '!!2BK#', close: '#', className: 'gel-rhsun-chip gel-rim-black' },
            { open: '!!3R#', close: '#', className: 'gel-rhbleed-chip gel-rim-red' },
            { open: '!!3O#', close: '#', className: 'gel-rhbleed-chip gel-rim-orange' },
            { open: '!!3GL#', close: '#', className: 'gel-rhbleed-chip gel-rim-gold' },
            { open: '!!3Y#', close: '#', className: 'gel-rhbleed-chip gel-rim-yellow' },
            { open: '!!3L#', close: '#', className: 'gel-rhbleed-chip gel-rim-lime' },
            { open: '!!3G#', close: '#', className: 'gel-rhbleed-chip gel-rim-green' },
            { open: '!!3TU#', close: '#', className: 'gel-rhbleed-chip gel-rim-turquoise' },
            { open: '!!3T#', close: '#', className: 'gel-rhbleed-chip gel-rim-teal' },
            { open: '!!3C#', close: '#', className: 'gel-rhbleed-chip gel-rim-cyan' },
            { open: '!!3B#', close: '#', className: 'gel-rhbleed-chip gel-rim-blue' },
            { open: '!!3PR#', close: '#', className: 'gel-rhbleed-chip gel-rim-purple' },
            { open: '!!3PK#', close: '#', className: 'gel-rhbleed-chip gel-rim-pink' },
            { open: '!!3W#', close: '#', className: 'gel-rhbleed-chip gel-rim-white' },
            { open: '!!3FG#', close: '#', className: 'gel-rhbleed-chip gel-rim-fog' },
            { open: '!!3SL#', close: '#', className: 'gel-rhbleed-chip gel-rim-slate' },
            { open: '!!3BK#', close: '#', className: 'gel-rhbleed-chip gel-rim-black' },
            { open: '!!4R#', close: '#', className: 'gel-rhcut-chip gel-rim-red' },
            { open: '!!4O#', close: '#', className: 'gel-rhcut-chip gel-rim-orange' },
            { open: '!!4GL#', close: '#', className: 'gel-rhcut-chip gel-rim-gold' },
            { open: '!!4Y#', close: '#', className: 'gel-rhcut-chip gel-rim-yellow' },
            { open: '!!4L#', close: '#', className: 'gel-rhcut-chip gel-rim-lime' },
            { open: '!!4G#', close: '#', className: 'gel-rhcut-chip gel-rim-green' },
            { open: '!!4TU#', close: '#', className: 'gel-rhcut-chip gel-rim-turquoise' },
            { open: '!!4T#', close: '#', className: 'gel-rhcut-chip gel-rim-teal' },
            { open: '!!4C#', close: '#', className: 'gel-rhcut-chip gel-rim-cyan' },
            { open: '!!4B#', close: '#', className: 'gel-rhcut-chip gel-rim-blue' },
            { open: '!!4PR#', close: '#', className: 'gel-rhcut-chip gel-rim-purple' },
            { open: '!!4PK#', close: '#', className: 'gel-rhcut-chip gel-rim-pink' },
            { open: '!!4W#', close: '#', className: 'gel-rhcut-chip gel-rim-white' },
            { open: '!!4FG#', close: '#', className: 'gel-rhcut-chip gel-rim-fog' },
            { open: '!!4SL#', close: '#', className: 'gel-rhcut-chip gel-rim-slate' },
            { open: '!!4BK#', close: '#', className: 'gel-rhcut-chip gel-rim-black' },
            { open: '!!5R#', close: '#', className: 'gel-rhscan-chip gel-rim-red' },
            { open: '!!5O#', close: '#', className: 'gel-rhscan-chip gel-rim-orange' },
            { open: '!!5GL#', close: '#', className: 'gel-rhscan-chip gel-rim-gold' },
            { open: '!!5Y#', close: '#', className: 'gel-rhscan-chip gel-rim-yellow' },
            { open: '!!5L#', close: '#', className: 'gel-rhscan-chip gel-rim-lime' },
            { open: '!!5G#', close: '#', className: 'gel-rhscan-chip gel-rim-green' },
            { open: '!!5TU#', close: '#', className: 'gel-rhscan-chip gel-rim-turquoise' },
            { open: '!!5T#', close: '#', className: 'gel-rhscan-chip gel-rim-teal' },
            { open: '!!5C#', close: '#', className: 'gel-rhscan-chip gel-rim-cyan' },
            { open: '!!5B#', close: '#', className: 'gel-rhscan-chip gel-rim-blue' },
            { open: '!!5PR#', close: '#', className: 'gel-rhscan-chip gel-rim-purple' },
            { open: '!!5PK#', close: '#', className: 'gel-rhscan-chip gel-rim-pink' },
            { open: '!!5W#', close: '#', className: 'gel-rhscan-chip gel-rim-white' },
            { open: '!!5FG#', close: '#', className: 'gel-rhscan-chip gel-rim-fog' },
            { open: '!!5SL#', close: '#', className: 'gel-rhscan-chip gel-rim-slate' },
            { open: '!!5BK#', close: '#', className: 'gel-rhscan-chip gel-rim-black' },
            { open: '!!6R#', close: '#', className: 'gel-rharrow-chip gel-rim-red' },
            { open: '!!6O#', close: '#', className: 'gel-rharrow-chip gel-rim-orange' },
            { open: '!!6GL#', close: '#', className: 'gel-rharrow-chip gel-rim-gold' },
            { open: '!!6Y#', close: '#', className: 'gel-rharrow-chip gel-rim-yellow' },
            { open: '!!6L#', close: '#', className: 'gel-rharrow-chip gel-rim-lime' },
            { open: '!!6G#', close: '#', className: 'gel-rharrow-chip gel-rim-green' },
            { open: '!!6TU#', close: '#', className: 'gel-rharrow-chip gel-rim-turquoise' },
            { open: '!!6T#', close: '#', className: 'gel-rharrow-chip gel-rim-teal' },
            { open: '!!6C#', close: '#', className: 'gel-rharrow-chip gel-rim-cyan' },
            { open: '!!6B#', close: '#', className: 'gel-rharrow-chip gel-rim-blue' },
            { open: '!!6PR#', close: '#', className: 'gel-rharrow-chip gel-rim-purple' },
            { open: '!!6PK#', close: '#', className: 'gel-rharrow-chip gel-rim-pink' },
            { open: '!!6W#', close: '#', className: 'gel-rharrow-chip gel-rim-white' },
            { open: '!!6FG#', close: '#', className: 'gel-rharrow-chip gel-rim-fog' },
            { open: '!!6SL#', close: '#', className: 'gel-rharrow-chip gel-rim-slate' },
            { open: '!!6BK#', close: '#', className: 'gel-rharrow-chip gel-rim-black' },
            { open: '!!7R#', close: '#', className: 'gel-rhgrid-chip gel-rim-red' },
            { open: '!!7O#', close: '#', className: 'gel-rhgrid-chip gel-rim-orange' },
            { open: '!!7GL#', close: '#', className: 'gel-rhgrid-chip gel-rim-gold' },
            { open: '!!7Y#', close: '#', className: 'gel-rhgrid-chip gel-rim-yellow' },
            { open: '!!7L#', close: '#', className: 'gel-rhgrid-chip gel-rim-lime' },
            { open: '!!7G#', close: '#', className: 'gel-rhgrid-chip gel-rim-green' },
            { open: '!!7TU#', close: '#', className: 'gel-rhgrid-chip gel-rim-turquoise' },
            { open: '!!7T#', close: '#', className: 'gel-rhgrid-chip gel-rim-teal' },
            { open: '!!7C#', close: '#', className: 'gel-rhgrid-chip gel-rim-cyan' },
            { open: '!!7B#', close: '#', className: 'gel-rhgrid-chip gel-rim-blue' },
            { open: '!!7PR#', close: '#', className: 'gel-rhgrid-chip gel-rim-purple' },
            { open: '!!7PK#', close: '#', className: 'gel-rhgrid-chip gel-rim-pink' },
            { open: '!!7W#', close: '#', className: 'gel-rhgrid-chip gel-rim-white' },
            { open: '!!7FG#', close: '#', className: 'gel-rhgrid-chip gel-rim-fog' },
            { open: '!!7SL#', close: '#', className: 'gel-rhgrid-chip gel-rim-slate' },
            { open: '!!7BK#', close: '#', className: 'gel-rhgrid-chip gel-rim-black' },
            { open: '!!8R#', close: '#', className: 'gel-rhhalf-chip gel-rim-red' },
            { open: '!!8O#', close: '#', className: 'gel-rhhalf-chip gel-rim-orange' },
            { open: '!!8GL#', close: '#', className: 'gel-rhhalf-chip gel-rim-gold' },
            { open: '!!8Y#', close: '#', className: 'gel-rhhalf-chip gel-rim-yellow' },
            { open: '!!8L#', close: '#', className: 'gel-rhhalf-chip gel-rim-lime' },
            { open: '!!8G#', close: '#', className: 'gel-rhhalf-chip gel-rim-green' },
            { open: '!!8TU#', close: '#', className: 'gel-rhhalf-chip gel-rim-turquoise' },
            { open: '!!8T#', close: '#', className: 'gel-rhhalf-chip gel-rim-teal' },
            { open: '!!8C#', close: '#', className: 'gel-rhhalf-chip gel-rim-cyan' },
            { open: '!!8B#', close: '#', className: 'gel-rhhalf-chip gel-rim-blue' },
            { open: '!!8PR#', close: '#', className: 'gel-rhhalf-chip gel-rim-purple' },
            { open: '!!8PK#', close: '#', className: 'gel-rhhalf-chip gel-rim-pink' },
            { open: '!!8W#', close: '#', className: 'gel-rhhalf-chip gel-rim-white' },
            { open: '!!8FG#', close: '#', className: 'gel-rhhalf-chip gel-rim-fog' },
            { open: '!!8SL#', close: '#', className: 'gel-rhhalf-chip gel-rim-slate' },
            { open: '!!8BK#', close: '#', className: 'gel-rhhalf-chip gel-rim-black' },
            { open: '!!9R#', close: '#', className: 'gel-rhwavy-chip gel-rim-red' },
            { open: '!!9O#', close: '#', className: 'gel-rhwavy-chip gel-rim-orange' },
            { open: '!!9GL#', close: '#', className: 'gel-rhwavy-chip gel-rim-gold' },
            { open: '!!9Y#', close: '#', className: 'gel-rhwavy-chip gel-rim-yellow' },
            { open: '!!9L#', close: '#', className: 'gel-rhwavy-chip gel-rim-lime' },
            { open: '!!9G#', close: '#', className: 'gel-rhwavy-chip gel-rim-green' },
            { open: '!!9TU#', close: '#', className: 'gel-rhwavy-chip gel-rim-turquoise' },
            { open: '!!9T#', close: '#', className: 'gel-rhwavy-chip gel-rim-teal' },
            { open: '!!9C#', close: '#', className: 'gel-rhwavy-chip gel-rim-cyan' },
            { open: '!!9B#', close: '#', className: 'gel-rhwavy-chip gel-rim-blue' },
            { open: '!!9PR#', close: '#', className: 'gel-rhwavy-chip gel-rim-purple' },
            { open: '!!9PK#', close: '#', className: 'gel-rhwavy-chip gel-rim-pink' },
            { open: '!!9W#', close: '#', className: 'gel-rhwavy-chip gel-rim-white' },
            { open: '!!9FG#', close: '#', className: 'gel-rhwavy-chip gel-rim-fog' },
            { open: '!!9SL#', close: '#', className: 'gel-rhwavy-chip gel-rim-slate' },
            { open: '!!9BK#', close: '#', className: 'gel-rhwavy-chip gel-rim-black' },
            { open: '!!0R#', close: '#', className: 'gel-rhbrack-chip gel-rim-red' },
            { open: '!!0O#', close: '#', className: 'gel-rhbrack-chip gel-rim-orange' },
            { open: '!!0GL#', close: '#', className: 'gel-rhbrack-chip gel-rim-gold' },
            { open: '!!0Y#', close: '#', className: 'gel-rhbrack-chip gel-rim-yellow' },
            { open: '!!0L#', close: '#', className: 'gel-rhbrack-chip gel-rim-lime' },
            { open: '!!0G#', close: '#', className: 'gel-rhbrack-chip gel-rim-green' },
            { open: '!!0TU#', close: '#', className: 'gel-rhbrack-chip gel-rim-turquoise' },
            { open: '!!0T#', close: '#', className: 'gel-rhbrack-chip gel-rim-teal' },
            { open: '!!0C#', close: '#', className: 'gel-rhbrack-chip gel-rim-cyan' },
            { open: '!!0B#', close: '#', className: 'gel-rhbrack-chip gel-rim-blue' },
            { open: '!!0PR#', close: '#', className: 'gel-rhbrack-chip gel-rim-purple' },
            { open: '!!0PK#', close: '#', className: 'gel-rhbrack-chip gel-rim-pink' },
            { open: '!!0W#', close: '#', className: 'gel-rhbrack-chip gel-rim-white' },
            { open: '!!0FG#', close: '#', className: 'gel-rhbrack-chip gel-rim-fog' },
            { open: '!!0SL#', close: '#', className: 'gel-rhbrack-chip gel-rim-slate' },
            { open: '!!0BK#', close: '#', className: 'gel-rhbrack-chip gel-rim-black' },
            { open: '!!<]R#', close: '#', className: 'gel-rhribbon-chip gel-rim-red' },
            { open: '!!<]O#', close: '#', className: 'gel-rhribbon-chip gel-rim-orange' },
            { open: '!!<]GL#', close: '#', className: 'gel-rhribbon-chip gel-rim-gold' },
            { open: '!!<]Y#', close: '#', className: 'gel-rhribbon-chip gel-rim-yellow' },
            { open: '!!<]L#', close: '#', className: 'gel-rhribbon-chip gel-rim-lime' },
            { open: '!!<]G#', close: '#', className: 'gel-rhribbon-chip gel-rim-green' },
            { open: '!!<]TU#', close: '#', className: 'gel-rhribbon-chip gel-rim-turquoise' },
            { open: '!!<]T#', close: '#', className: 'gel-rhribbon-chip gel-rim-teal' },
            { open: '!!<]C#', close: '#', className: 'gel-rhribbon-chip gel-rim-cyan' },
            { open: '!!<]B#', close: '#', className: 'gel-rhribbon-chip gel-rim-blue' },
            { open: '!!<]PR#', close: '#', className: 'gel-rhribbon-chip gel-rim-purple' },
            { open: '!!<]PK#', close: '#', className: 'gel-rhribbon-chip gel-rim-pink' },
            { open: '!!<]W#', close: '#', className: 'gel-rhribbon-chip gel-rim-white' },
            { open: '!!<]FG#', close: '#', className: 'gel-rhribbon-chip gel-rim-fog' },
            { open: '!!<]SL#', close: '#', className: 'gel-rhribbon-chip gel-rim-slate' },
            { open: '!!<]BK#', close: '#', className: 'gel-rhribbon-chip gel-rim-black' },
            { open: '!!>]R#', close: '#', className: 'gel-rhburst-chip gel-rim-red' },
            { open: '!!>]O#', close: '#', className: 'gel-rhburst-chip gel-rim-orange' },
            { open: '!!>]GL#', close: '#', className: 'gel-rhburst-chip gel-rim-gold' },
            { open: '!!>]Y#', close: '#', className: 'gel-rhburst-chip gel-rim-yellow' },
            { open: '!!>]L#', close: '#', className: 'gel-rhburst-chip gel-rim-lime' },
            { open: '!!>]G#', close: '#', className: 'gel-rhburst-chip gel-rim-green' },
            { open: '!!>]TU#', close: '#', className: 'gel-rhburst-chip gel-rim-turquoise' },
            { open: '!!>]T#', close: '#', className: 'gel-rhburst-chip gel-rim-teal' },
            { open: '!!>]C#', close: '#', className: 'gel-rhburst-chip gel-rim-cyan' },
            { open: '!!>]B#', close: '#', className: 'gel-rhburst-chip gel-rim-blue' },
            { open: '!!>]PR#', close: '#', className: 'gel-rhburst-chip gel-rim-purple' },
            { open: '!!>]PK#', close: '#', className: 'gel-rhburst-chip gel-rim-pink' },
            { open: '!!>]W#', close: '#', className: 'gel-rhburst-chip gel-rim-white' },
            { open: '!!>]FG#', close: '#', className: 'gel-rhburst-chip gel-rim-fog' },
            { open: '!!>]SL#', close: '#', className: 'gel-rhburst-chip gel-rim-slate' },
            { open: '!!>]BK#', close: '#', className: 'gel-rhburst-chip gel-rim-black' },
            { open: '!!|]R#', close: '#', className: 'gel-rhfoil-chip gel-rim-red' },
            { open: '!!|]O#', close: '#', className: 'gel-rhfoil-chip gel-rim-orange' },
            { open: '!!|]GL#', close: '#', className: 'gel-rhfoil-chip gel-rim-gold' },
            { open: '!!|]Y#', close: '#', className: 'gel-rhfoil-chip gel-rim-yellow' },
            { open: '!!|]L#', close: '#', className: 'gel-rhfoil-chip gel-rim-lime' },
            { open: '!!|]G#', close: '#', className: 'gel-rhfoil-chip gel-rim-green' },
            { open: '!!|]TU#', close: '#', className: 'gel-rhfoil-chip gel-rim-turquoise' },
            { open: '!!|]T#', close: '#', className: 'gel-rhfoil-chip gel-rim-teal' },
            { open: '!!|]C#', close: '#', className: 'gel-rhfoil-chip gel-rim-cyan' },
            { open: '!!|]B#', close: '#', className: 'gel-rhfoil-chip gel-rim-blue' },
            { open: '!!|]PR#', close: '#', className: 'gel-rhfoil-chip gel-rim-purple' },
            { open: '!!|]PK#', close: '#', className: 'gel-rhfoil-chip gel-rim-pink' },
            { open: '!!|]W#', close: '#', className: 'gel-rhfoil-chip gel-rim-white' },
            { open: '!!|]FG#', close: '#', className: 'gel-rhfoil-chip gel-rim-fog' },
            { open: '!!|]SL#', close: '#', className: 'gel-rhfoil-chip gel-rim-slate' },
            { open: '!!|]BK#', close: '#', className: 'gel-rhfoil-chip gel-rim-black' },
            { open: '!!_]R#', close: '#', className: 'gel-rhstamp-chip gel-rim-red' },
            { open: '!!_]O#', close: '#', className: 'gel-rhstamp-chip gel-rim-orange' },
            { open: '!!_]GL#', close: '#', className: 'gel-rhstamp-chip gel-rim-gold' },
            { open: '!!_]Y#', close: '#', className: 'gel-rhstamp-chip gel-rim-yellow' },
            { open: '!!_]L#', close: '#', className: 'gel-rhstamp-chip gel-rim-lime' },
            { open: '!!_]G#', close: '#', className: 'gel-rhstamp-chip gel-rim-green' },
            { open: '!!_]TU#', close: '#', className: 'gel-rhstamp-chip gel-rim-turquoise' },
            { open: '!!_]T#', close: '#', className: 'gel-rhstamp-chip gel-rim-teal' },
            { open: '!!_]C#', close: '#', className: 'gel-rhstamp-chip gel-rim-cyan' },
            { open: '!!_]B#', close: '#', className: 'gel-rhstamp-chip gel-rim-blue' },
            { open: '!!_]PR#', close: '#', className: 'gel-rhstamp-chip gel-rim-purple' },
            { open: '!!_]PK#', close: '#', className: 'gel-rhstamp-chip gel-rim-pink' },
            { open: '!!_]W#', close: '#', className: 'gel-rhstamp-chip gel-rim-white' },
            { open: '!!_]FG#', close: '#', className: 'gel-rhstamp-chip gel-rim-fog' },
            { open: '!!_]SL#', close: '#', className: 'gel-rhstamp-chip gel-rim-slate' },
            { open: '!!_]BK#', close: '#', className: 'gel-rhstamp-chip gel-rim-black' },
            { open: '!!,]R#', close: '#', className: 'gel-rhlens-chip gel-rim-red' },
            { open: '!!,]O#', close: '#', className: 'gel-rhlens-chip gel-rim-orange' },
            { open: '!!,]GL#', close: '#', className: 'gel-rhlens-chip gel-rim-gold' },
            { open: '!!,]Y#', close: '#', className: 'gel-rhlens-chip gel-rim-yellow' },
            { open: '!!,]L#', close: '#', className: 'gel-rhlens-chip gel-rim-lime' },
            { open: '!!,]G#', close: '#', className: 'gel-rhlens-chip gel-rim-green' },
            { open: '!!,]TU#', close: '#', className: 'gel-rhlens-chip gel-rim-turquoise' },
            { open: '!!,]T#', close: '#', className: 'gel-rhlens-chip gel-rim-teal' },
            { open: '!!,]C#', close: '#', className: 'gel-rhlens-chip gel-rim-cyan' },
            { open: '!!,]B#', close: '#', className: 'gel-rhlens-chip gel-rim-blue' },
            { open: '!!,]PR#', close: '#', className: 'gel-rhlens-chip gel-rim-purple' },
            { open: '!!,]PK#', close: '#', className: 'gel-rhlens-chip gel-rim-pink' },
            { open: '!!,]W#', close: '#', className: 'gel-rhlens-chip gel-rim-white' },
            { open: '!!,]FG#', close: '#', className: 'gel-rhlens-chip gel-rim-fog' },
            { open: '!!,]SL#', close: '#', className: 'gel-rhlens-chip gel-rim-slate' },
            { open: '!!,]BK#', close: '#', className: 'gel-rhlens-chip gel-rim-black' },
            { open: '!!!R#', close: '#', className: 'gel-rimbadge-chip gel-rim-red' },
            { open: '!!!O#', close: '#', className: 'gel-rimbadge-chip gel-rim-orange' },
            { open: '!!!GL#', close: '#', className: 'gel-rimbadge-chip gel-rim-gold' },
            { open: '!!!Y#', close: '#', className: 'gel-rimbadge-chip gel-rim-yellow' },
            { open: '!!!L#', close: '#', className: 'gel-rimbadge-chip gel-rim-lime' },
            { open: '!!!G#', close: '#', className: 'gel-rimbadge-chip gel-rim-green' },
            { open: '!!!TU#', close: '#', className: 'gel-rimbadge-chip gel-rim-turquoise' },
            { open: '!!!T#', close: '#', className: 'gel-rimbadge-chip gel-rim-teal' },
            { open: '!!!C#', close: '#', className: 'gel-rimbadge-chip gel-rim-cyan' },
            { open: '!!!B#', close: '#', className: 'gel-rimbadge-chip gel-rim-blue' },
            { open: '!!!PR#', close: '#', className: 'gel-rimbadge-chip gel-rim-purple' },
            { open: '!!!PK#', close: '#', className: 'gel-rimbadge-chip gel-rim-pink' },
            { open: '!!!SL#', close: '#', className: 'gel-rimbadge-chip gel-rim-slate' },
            { open: '!!!W#', close: '#', className: 'gel-rimbadge-chip gel-rim-white' },
            { open: '!!!FG#', close: '#', className: 'gel-rimbadge-chip gel-rim-fog' },
            { open: '!!!BK#', close: '#', className: 'gel-rimbadge-chip gel-rim-black' },
            { open: '==R^', close: '==', className: 'gel-tape-chip cx-red' },
            { open: '==O^', close: '==', className: 'gel-tape-chip cx-orange' },
            { open: '==GL^', close: '==', className: 'gel-tape-chip cx-gold' },
            { open: '==Y^', close: '==', className: 'gel-tape-chip cx-yellow' },
            { open: '==L^', close: '==', className: 'gel-tape-chip cx-lime' },
            { open: '==G^', close: '==', className: 'gel-tape-chip cx-green' },
            { open: '==TU^', close: '==', className: 'gel-tape-chip cx-turquoise' },
            { open: '==T^', close: '==', className: 'gel-tape-chip cx-teal' },
            { open: '==C^', close: '==', className: 'gel-tape-chip cx-cyan' },
            { open: '==B^', close: '==', className: 'gel-tape-chip cx-blue' },
            { open: '==PR^', close: '==', className: 'gel-tape-chip cx-purple' },
            { open: '==PK^', close: '==', className: 'gel-tape-chip cx-pink' },
            { open: '==SL^', close: '==', className: 'gel-tape-chip cx-slate' },
            { open: '==W^', close: '==', className: 'gel-tape-chip cx-white' },
            { open: '==FG^', close: '==', className: 'gel-tape-chip cx-fog' },
            { open: '==BK^', close: '==', className: 'gel-tape-chip cx-black' },
            { open: '~~R~', close: '~~', className: 'gel-wax-chip cx-red' },
            { open: '~~O~', close: '~~', className: 'gel-wax-chip cx-orange' },
            { open: '~~GL~', close: '~~', className: 'gel-wax-chip cx-gold' },
            { open: '~~Y~', close: '~~', className: 'gel-wax-chip cx-yellow' },
            { open: '~~L~', close: '~~', className: 'gel-wax-chip cx-lime' },
            { open: '~~G~', close: '~~', className: 'gel-wax-chip cx-green' },
            { open: '~~TU~', close: '~~', className: 'gel-wax-chip cx-turquoise' },
            { open: '~~T~', close: '~~', className: 'gel-wax-chip cx-teal' },
            { open: '~~C~', close: '~~', className: 'gel-wax-chip cx-cyan' },
            { open: '~~B~', close: '~~', className: 'gel-wax-chip cx-blue' },
            { open: '~~PR~', close: '~~', className: 'gel-wax-chip cx-purple' },
            { open: '~~PK~', close: '~~', className: 'gel-wax-chip cx-pink' },
            { open: '~~SL~', close: '~~', className: 'gel-wax-chip cx-slate' },
            { open: '~~W~', close: '~~', className: 'gel-wax-chip cx-white' },
            { open: '~~FG~', close: '~~', className: 'gel-wax-chip cx-fog' },
            { open: '~~BK~', close: '~~', className: 'gel-wax-chip cx-black' },
            { open: '~~R=', close: '~~', className: 'gel-pixel-chip cx-red' },
            { open: '~~O=', close: '~~', className: 'gel-pixel-chip cx-orange' },
            { open: '~~GL=', close: '~~', className: 'gel-pixel-chip cx-gold' },
            { open: '~~Y=', close: '~~', className: 'gel-pixel-chip cx-yellow' },
            { open: '~~L=', close: '~~', className: 'gel-pixel-chip cx-lime' },
            { open: '~~G=', close: '~~', className: 'gel-pixel-chip cx-green' },
            { open: '~~TU=', close: '~~', className: 'gel-pixel-chip cx-turquoise' },
            { open: '~~T=', close: '~~', className: 'gel-pixel-chip cx-teal' },
            { open: '~~C=', close: '~~', className: 'gel-pixel-chip cx-cyan' },
            { open: '~~B=', close: '~~', className: 'gel-pixel-chip cx-blue' },
            { open: '~~PR=', close: '~~', className: 'gel-pixel-chip cx-purple' },
            { open: '~~PK=', close: '~~', className: 'gel-pixel-chip cx-pink' },
            { open: '~~SL=', close: '~~', className: 'gel-pixel-chip cx-slate' },
            { open: '~~W=', close: '~~', className: 'gel-pixel-chip cx-white' },
            { open: '~~FG=', close: '~~', className: 'gel-pixel-chip cx-fog' },
            { open: '~~BK=', close: '~~', className: 'gel-pixel-chip cx-black' },
            { open: '~~R.', close: '~~', className: 'gel-candy-chip cx-red' },
            { open: '~~O.', close: '~~', className: 'gel-candy-chip cx-orange' },
            { open: '~~GL.', close: '~~', className: 'gel-candy-chip cx-gold' },
            { open: '~~Y.', close: '~~', className: 'gel-candy-chip cx-yellow' },
            { open: '~~L.', close: '~~', className: 'gel-candy-chip cx-lime' },
            { open: '~~G.', close: '~~', className: 'gel-candy-chip cx-green' },
            { open: '~~TU.', close: '~~', className: 'gel-candy-chip cx-turquoise' },
            { open: '~~T.', close: '~~', className: 'gel-candy-chip cx-teal' },
            { open: '~~C.', close: '~~', className: 'gel-candy-chip cx-cyan' },
            { open: '~~B.', close: '~~', className: 'gel-candy-chip cx-blue' },
            { open: '~~PR.', close: '~~', className: 'gel-candy-chip cx-purple' },
            { open: '~~PK.', close: '~~', className: 'gel-candy-chip cx-pink' },
            { open: '~~SL.', close: '~~', className: 'gel-candy-chip cx-slate' },
            { open: '~~W.', close: '~~', className: 'gel-candy-chip cx-white' },
            { open: '~~FG.', close: '~~', className: 'gel-candy-chip cx-fog' },
            { open: '~~BK.', close: '~~', className: 'gel-candy-chip cx-black' },
            { open: '==R=', close: '==', className: 'gel-tube-chip cx-red' },
            { open: '==O=', close: '==', className: 'gel-tube-chip cx-orange' },
            { open: '==GL=', close: '==', className: 'gel-tube-chip cx-gold' },
            { open: '==Y=', close: '==', className: 'gel-tube-chip cx-yellow' },
            { open: '==L=', close: '==', className: 'gel-tube-chip cx-lime' },
            { open: '==G=', close: '==', className: 'gel-tube-chip cx-green' },
            { open: '==TU=', close: '==', className: 'gel-tube-chip cx-turquoise' },
            { open: '==T=', close: '==', className: 'gel-tube-chip cx-teal' },
            { open: '==C=', close: '==', className: 'gel-tube-chip cx-cyan' },
            { open: '==B=', close: '==', className: 'gel-tube-chip cx-blue' },
            { open: '==PR=', close: '==', className: 'gel-tube-chip cx-purple' },
            { open: '==PK=', close: '==', className: 'gel-tube-chip cx-pink' },
            { open: '==SL=', close: '==', className: 'gel-tube-chip cx-slate' },
            { open: '==W=', close: '==', className: 'gel-tube-chip cx-white' },
            { open: '==FG=', close: '==', className: 'gel-tube-chip cx-fog' },
            { open: '==BK=', close: '==', className: 'gel-tube-chip cx-black' },
            { open: '==R~', close: '==', className: 'gel-marquee-chip cx-red' },
            { open: '==O~', close: '==', className: 'gel-marquee-chip cx-orange' },
            { open: '==GL~', close: '==', className: 'gel-marquee-chip cx-gold' },
            { open: '==Y~', close: '==', className: 'gel-marquee-chip cx-yellow' },
            { open: '==L~', close: '==', className: 'gel-marquee-chip cx-lime' },
            { open: '==G~', close: '==', className: 'gel-marquee-chip cx-green' },
            { open: '==TU~', close: '==', className: 'gel-marquee-chip cx-turquoise' },
            { open: '==T~', close: '==', className: 'gel-marquee-chip cx-teal' },
            { open: '==C~', close: '==', className: 'gel-marquee-chip cx-cyan' },
            { open: '==B~', close: '==', className: 'gel-marquee-chip cx-blue' },
            { open: '==PR~', close: '==', className: 'gel-marquee-chip cx-purple' },
            { open: '==PK~', close: '==', className: 'gel-marquee-chip cx-pink' },
            { open: '==SL~', close: '==', className: 'gel-marquee-chip cx-slate' },
            { open: '==W~', close: '==', className: 'gel-marquee-chip cx-white' },
            { open: '==FG~', close: '==', className: 'gel-marquee-chip cx-fog' },
            { open: '==BK~', close: '==', className: 'gel-marquee-chip cx-black' },
            { open: '==R.', close: '==', className: 'gel-crystal-chip cx-red' },
            { open: '==O.', close: '==', className: 'gel-crystal-chip cx-orange' },
            { open: '==GL.', close: '==', className: 'gel-crystal-chip cx-gold' },
            { open: '==Y.', close: '==', className: 'gel-crystal-chip cx-yellow' },
            { open: '==L.', close: '==', className: 'gel-crystal-chip cx-lime' },
            { open: '==G.', close: '==', className: 'gel-crystal-chip cx-green' },
            { open: '==TU.', close: '==', className: 'gel-crystal-chip cx-turquoise' },
            { open: '==T.', close: '==', className: 'gel-crystal-chip cx-teal' },
            { open: '==C.', close: '==', className: 'gel-crystal-chip cx-cyan' },
            { open: '==B.', close: '==', className: 'gel-crystal-chip cx-blue' },
            { open: '==PR.', close: '==', className: 'gel-crystal-chip cx-purple' },
            { open: '==PK.', close: '==', className: 'gel-crystal-chip cx-pink' },
            { open: '==SL.', close: '==', className: 'gel-crystal-chip cx-slate' },
            { open: '==W.', close: '==', className: 'gel-crystal-chip cx-white' },
            { open: '==FG.', close: '==', className: 'gel-crystal-chip cx-fog' },
            { open: '==BK.', close: '==', className: 'gel-crystal-chip cx-black' },
            { open: '//R/', close: '//', className: 'gel-washi-chip cx-red' },
            { open: '//O/', close: '//', className: 'gel-washi-chip cx-orange' },
            { open: '//GL/', close: '//', className: 'gel-washi-chip cx-gold' },
            { open: '//Y/', close: '//', className: 'gel-washi-chip cx-yellow' },
            { open: '//L/', close: '//', className: 'gel-washi-chip cx-lime' },
            { open: '//G/', close: '//', className: 'gel-washi-chip cx-green' },
            { open: '//TU/', close: '//', className: 'gel-washi-chip cx-turquoise' },
            { open: '//T/', close: '//', className: 'gel-washi-chip cx-teal' },
            { open: '//C/', close: '//', className: 'gel-washi-chip cx-cyan' },
            { open: '//B/', close: '//', className: 'gel-washi-chip cx-blue' },
            { open: '//PR/', close: '//', className: 'gel-washi-chip cx-purple' },
            { open: '//PK/', close: '//', className: 'gel-washi-chip cx-pink' },
            { open: '//SL/', close: '//', className: 'gel-washi-chip cx-slate' },
            { open: '//W/', close: '//', className: 'gel-washi-chip cx-white' },
            { open: '//FG/', close: '//', className: 'gel-washi-chip cx-fog' },
            { open: '//BK/', close: '//', className: 'gel-washi-chip cx-black' },
            { open: '//R~', close: '//', className: 'gel-sticker-chip cx-red' },
            { open: '//O~', close: '//', className: 'gel-sticker-chip cx-orange' },
            { open: '//GL~', close: '//', className: 'gel-sticker-chip cx-gold' },
            { open: '//Y~', close: '//', className: 'gel-sticker-chip cx-yellow' },
            { open: '//L~', close: '//', className: 'gel-sticker-chip cx-lime' },
            { open: '//G~', close: '//', className: 'gel-sticker-chip cx-green' },
            { open: '//TU~', close: '//', className: 'gel-sticker-chip cx-turquoise' },
            { open: '//T~', close: '//', className: 'gel-sticker-chip cx-teal' },
            { open: '//C~', close: '//', className: 'gel-sticker-chip cx-cyan' },
            { open: '//B~', close: '//', className: 'gel-sticker-chip cx-blue' },
            { open: '//PR~', close: '//', className: 'gel-sticker-chip cx-purple' },
            { open: '//PK~', close: '//', className: 'gel-sticker-chip cx-pink' },
            { open: '//SL~', close: '//', className: 'gel-sticker-chip cx-slate' },
            { open: '//W~', close: '//', className: 'gel-sticker-chip cx-white' },
            { open: '//FG~', close: '//', className: 'gel-sticker-chip cx-fog' },
            { open: '//BK~', close: '//', className: 'gel-sticker-chip cx-black' },
            { open: '//R.', close: '//', className: 'gel-foil-chip cx-red' },
            { open: '//O.', close: '//', className: 'gel-foil-chip cx-orange' },
            { open: '//GL.', close: '//', className: 'gel-foil-chip cx-gold' },
            { open: '//Y.', close: '//', className: 'gel-foil-chip cx-yellow' },
            { open: '//L.', close: '//', className: 'gel-foil-chip cx-lime' },
            { open: '//G.', close: '//', className: 'gel-foil-chip cx-green' },
            { open: '//TU.', close: '//', className: 'gel-foil-chip cx-turquoise' },
            { open: '//T.', close: '//', className: 'gel-foil-chip cx-teal' },
            { open: '//C.', close: '//', className: 'gel-foil-chip cx-cyan' },
            { open: '//B.', close: '//', className: 'gel-foil-chip cx-blue' },
            { open: '//PR.', close: '//', className: 'gel-foil-chip cx-purple' },
            { open: '//PK.', close: '//', className: 'gel-foil-chip cx-pink' },
            { open: '//SL.', close: '//', className: 'gel-foil-chip cx-slate' },
            { open: '//W.', close: '//', className: 'gel-foil-chip cx-white' },
            { open: '//FG.', close: '//', className: 'gel-foil-chip cx-fog' },
            { open: '//BK.', close: '//', className: 'gel-foil-chip cx-black' },
            { open: '((R(', close: '))', className: 'gel-blueprint-chip cx-red' },
            { open: '((O(', close: '))', className: 'gel-blueprint-chip cx-orange' },
            { open: '((GL(', close: '))', className: 'gel-blueprint-chip cx-gold' },
            { open: '((Y(', close: '))', className: 'gel-blueprint-chip cx-yellow' },
            { open: '((L(', close: '))', className: 'gel-blueprint-chip cx-lime' },
            { open: '((G(', close: '))', className: 'gel-blueprint-chip cx-green' },
            { open: '((TU(', close: '))', className: 'gel-blueprint-chip cx-turquoise' },
            { open: '((T(', close: '))', className: 'gel-blueprint-chip cx-teal' },
            { open: '((C(', close: '))', className: 'gel-blueprint-chip cx-cyan' },
            { open: '((B(', close: '))', className: 'gel-blueprint-chip cx-blue' },
            { open: '((PR(', close: '))', className: 'gel-blueprint-chip cx-purple' },
            { open: '((PK(', close: '))', className: 'gel-blueprint-chip cx-pink' },
            { open: '((SL(', close: '))', className: 'gel-blueprint-chip cx-slate' },
            { open: '((W(', close: '))', className: 'gel-blueprint-chip cx-white' },
            { open: '((FG(', close: '))', className: 'gel-blueprint-chip cx-fog' },
            { open: '((BK(', close: '))', className: 'gel-blueprint-chip cx-black' },
            { open: '((R=', close: '))', className: 'gel-pebble-chip cx-red' },
            { open: '((O=', close: '))', className: 'gel-pebble-chip cx-orange' },
            { open: '((GL=', close: '))', className: 'gel-pebble-chip cx-gold' },
            { open: '((Y=', close: '))', className: 'gel-pebble-chip cx-yellow' },
            { open: '((L=', close: '))', className: 'gel-pebble-chip cx-lime' },
            { open: '((G=', close: '))', className: 'gel-pebble-chip cx-green' },
            { open: '((TU=', close: '))', className: 'gel-pebble-chip cx-turquoise' },
            { open: '((T=', close: '))', className: 'gel-pebble-chip cx-teal' },
            { open: '((C=', close: '))', className: 'gel-pebble-chip cx-cyan' },
            { open: '((B=', close: '))', className: 'gel-pebble-chip cx-blue' },
            { open: '((PR=', close: '))', className: 'gel-pebble-chip cx-purple' },
            { open: '((PK=', close: '))', className: 'gel-pebble-chip cx-pink' },
            { open: '((SL=', close: '))', className: 'gel-pebble-chip cx-slate' },
            { open: '((W=', close: '))', className: 'gel-pebble-chip cx-white' },
            { open: '((FG=', close: '))', className: 'gel-pebble-chip cx-fog' },
            { open: '((BK=', close: '))', className: 'gel-pebble-chip cx-black' },
            { open: '((R.', close: '))', className: 'gel-stub-chip cx-red' },
            { open: '((O.', close: '))', className: 'gel-stub-chip cx-orange' },
            { open: '((GL.', close: '))', className: 'gel-stub-chip cx-gold' },
            { open: '((Y.', close: '))', className: 'gel-stub-chip cx-yellow' },
            { open: '((L.', close: '))', className: 'gel-stub-chip cx-lime' },
            { open: '((G.', close: '))', className: 'gel-stub-chip cx-green' },
            { open: '((TU.', close: '))', className: 'gel-stub-chip cx-turquoise' },
            { open: '((T.', close: '))', className: 'gel-stub-chip cx-teal' },
            { open: '((C.', close: '))', className: 'gel-stub-chip cx-cyan' },
            { open: '((B.', close: '))', className: 'gel-stub-chip cx-blue' },
            { open: '((PR.', close: '))', className: 'gel-stub-chip cx-purple' },
            { open: '((PK.', close: '))', className: 'gel-stub-chip cx-pink' },
            { open: '((SL.', close: '))', className: 'gel-stub-chip cx-slate' },
            { open: '((W.', close: '))', className: 'gel-stub-chip cx-white' },
            { open: '((FG.', close: '))', className: 'gel-stub-chip cx-fog' },
            { open: '((BK.', close: '))', className: 'gel-stub-chip cx-black' },
            { open: '++R=', close: '++', className: 'gel-aeroglass-chip gel-aero-red' },
            { open: '++O=', close: '++', className: 'gel-aeroglass-chip gel-aero-orange' },
            { open: '++GL=', close: '++', className: 'gel-aeroglass-chip gel-aero-gold' },
            { open: '++Y=', close: '++', className: 'gel-aeroglass-chip gel-aero-yellow' },
            { open: '++L=', close: '++', className: 'gel-aeroglass-chip gel-aero-lime' },
            { open: '++G=', close: '++', className: 'gel-aeroglass-chip gel-aero-green' },
            { open: '++TU=', close: '++', className: 'gel-aeroglass-chip gel-aero-turquoise' },
            { open: '++T=', close: '++', className: 'gel-aeroglass-chip gel-aero-teal' },
            { open: '++C=', close: '++', className: 'gel-aeroglass-chip gel-aero-cyan' },
            { open: '++B=', close: '++', className: 'gel-aeroglass-chip gel-aero-blue' },
            { open: '++PR=', close: '++', className: 'gel-aeroglass-chip gel-aero-purple' },
            { open: '++PK=', close: '++', className: 'gel-aeroglass-chip gel-aero-pink' },
            { open: '++SL=', close: '++', className: 'gel-aeroglass-chip gel-aero-slate' },
            { open: '++W=', close: '++', className: 'gel-aeroglass-chip gel-aero-white' },
            { open: '++FG=', close: '++', className: 'gel-aeroglass-chip gel-aero-fog' },
            { open: '++BK=', close: '++', className: 'gel-aeroglass-chip gel-aero-black' },
            { open: '++R*', close: '++', className: 'gel-aeroorb-chip gel-aero-red' },
            { open: '++O*', close: '++', className: 'gel-aeroorb-chip gel-aero-orange' },
            { open: '++GL*', close: '++', className: 'gel-aeroorb-chip gel-aero-gold' },
            { open: '++Y*', close: '++', className: 'gel-aeroorb-chip gel-aero-yellow' },
            { open: '++L*', close: '++', className: 'gel-aeroorb-chip gel-aero-lime' },
            { open: '++G*', close: '++', className: 'gel-aeroorb-chip gel-aero-green' },
            { open: '++TU*', close: '++', className: 'gel-aeroorb-chip gel-aero-turquoise' },
            { open: '++T*', close: '++', className: 'gel-aeroorb-chip gel-aero-teal' },
            { open: '++C*', close: '++', className: 'gel-aeroorb-chip gel-aero-cyan' },
            { open: '++B*', close: '++', className: 'gel-aeroorb-chip gel-aero-blue' },
            { open: '++PR*', close: '++', className: 'gel-aeroorb-chip gel-aero-purple' },
            { open: '++PK*', close: '++', className: 'gel-aeroorb-chip gel-aero-pink' },
            { open: '++SL*', close: '++', className: 'gel-aeroorb-chip gel-aero-slate' },
            { open: '++W*', close: '++', className: 'gel-aeroorb-chip gel-aero-white' },
            { open: '++FG*', close: '++', className: 'gel-aeroorb-chip gel-aero-fog' },
            { open: '++BK*', close: '++', className: 'gel-aeroorb-chip gel-aero-black' },
            { open: '++R^', close: '++', className: 'gel-aeroglow-chip gel-aero-red' },
            { open: '++O^', close: '++', className: 'gel-aeroglow-chip gel-aero-orange' },
            { open: '++GL^', close: '++', className: 'gel-aeroglow-chip gel-aero-gold' },
            { open: '++Y^', close: '++', className: 'gel-aeroglow-chip gel-aero-yellow' },
            { open: '++L^', close: '++', className: 'gel-aeroglow-chip gel-aero-lime' },
            { open: '++G^', close: '++', className: 'gel-aeroglow-chip gel-aero-green' },
            { open: '++TU^', close: '++', className: 'gel-aeroglow-chip gel-aero-turquoise' },
            { open: '++T^', close: '++', className: 'gel-aeroglow-chip gel-aero-teal' },
            { open: '++C^', close: '++', className: 'gel-aeroglow-chip gel-aero-cyan' },
            { open: '++B^', close: '++', className: 'gel-aeroglow-chip gel-aero-blue' },
            { open: '++PR^', close: '++', className: 'gel-aeroglow-chip gel-aero-purple' },
            { open: '++PK^', close: '++', className: 'gel-aeroglow-chip gel-aero-pink' },
            { open: '++SL^', close: '++', className: 'gel-aeroglow-chip gel-aero-slate' },
            { open: '++W^', close: '++', className: 'gel-aeroglow-chip gel-aero-white' },
            { open: '++FG^', close: '++', className: 'gel-aeroglow-chip gel-aero-fog' },
            { open: '++BK^', close: '++', className: 'gel-aeroglow-chip gel-aero-black' },
            { open: ';;R;', close: ';;', className: 'gel-logo-chip gel-logo-red' },
            { open: ';;O;', close: ';;', className: 'gel-logo-chip gel-logo-orange' },
            { open: ';;GL;', close: ';;', className: 'gel-logo-chip gel-logo-gold' },
            { open: ';;Y;', close: ';;', className: 'gel-logo-chip gel-logo-yellow' },
            { open: ';;L;', close: ';;', className: 'gel-logo-chip gel-logo-lime' },
            { open: ';;G;', close: ';;', className: 'gel-logo-chip gel-logo-green' },
            { open: ';;TU;', close: ';;', className: 'gel-logo-chip gel-logo-turquoise' },
            { open: ';;T;', close: ';;', className: 'gel-logo-chip gel-logo-teal' },
            { open: ';;C;', close: ';;', className: 'gel-logo-chip gel-logo-cyan' },
            { open: ';;B;', close: ';;', className: 'gel-logo-chip gel-logo-blue' },
            { open: ';;PR;', close: ';;', className: 'gel-logo-chip gel-logo-purple' },
            { open: ';;PK;', close: ';;', className: 'gel-logo-chip gel-logo-pink' },
            { open: ';;SL;', close: ';;', className: 'gel-logo-chip gel-logo-slate' },
            { open: ';;W;', close: ';;', className: 'gel-logo-chip gel-logo-white' },
            { open: ';;FG;', close: ';;', className: 'gel-logo-chip gel-logo-fog' },
            { open: ';;BK;', close: ';;', className: 'gel-logo-chip gel-logo-black' },
            { open: ';;R:', close: ';;', className: 'gel-logoglass-chip gel-logo-red' },
            { open: ';;O:', close: ';;', className: 'gel-logoglass-chip gel-logo-orange' },
            { open: ';;GL:', close: ';;', className: 'gel-logoglass-chip gel-logo-gold' },
            { open: ';;Y:', close: ';;', className: 'gel-logoglass-chip gel-logo-yellow' },
            { open: ';;L:', close: ';;', className: 'gel-logoglass-chip gel-logo-lime' },
            { open: ';;G:', close: ';;', className: 'gel-logoglass-chip gel-logo-green' },
            { open: ';;TU:', close: ';;', className: 'gel-logoglass-chip gel-logo-turquoise' },
            { open: ';;T:', close: ';;', className: 'gel-logoglass-chip gel-logo-teal' },
            { open: ';;C:', close: ';;', className: 'gel-logoglass-chip gel-logo-cyan' },
            { open: ';;B:', close: ';;', className: 'gel-logoglass-chip gel-logo-blue' },
            { open: ';;PR:', close: ';;', className: 'gel-logoglass-chip gel-logo-purple' },
            { open: ';;PK:', close: ';;', className: 'gel-logoglass-chip gel-logo-pink' },
            { open: ';;SL:', close: ';;', className: 'gel-logoglass-chip gel-logo-slate' },
            { open: ';;W:', close: ';;', className: 'gel-logoglass-chip gel-logo-white' },
            { open: ';;FG:', close: ';;', className: 'gel-logoglass-chip gel-logo-fog' },
            { open: ';;BK:', close: ';;', className: 'gel-logoglass-chip gel-logo-black' },
            { open: ';;R~', close: ';;', className: 'gel-logoribbon-chip gel-logo-red' },
            { open: ';;O~', close: ';;', className: 'gel-logoribbon-chip gel-logo-orange' },
            { open: ';;GL~', close: ';;', className: 'gel-logoribbon-chip gel-logo-gold' },
            { open: ';;Y~', close: ';;', className: 'gel-logoribbon-chip gel-logo-yellow' },
            { open: ';;L~', close: ';;', className: 'gel-logoribbon-chip gel-logo-lime' },
            { open: ';;G~', close: ';;', className: 'gel-logoribbon-chip gel-logo-green' },
            { open: ';;TU~', close: ';;', className: 'gel-logoribbon-chip gel-logo-turquoise' },
            { open: ';;T~', close: ';;', className: 'gel-logoribbon-chip gel-logo-teal' },
            { open: ';;C~', close: ';;', className: 'gel-logoribbon-chip gel-logo-cyan' },
            { open: ';;B~', close: ';;', className: 'gel-logoribbon-chip gel-logo-blue' },
            { open: ';;PR~', close: ';;', className: 'gel-logoribbon-chip gel-logo-purple' },
            { open: ';;PK~', close: ';;', className: 'gel-logoribbon-chip gel-logo-pink' },
            { open: ';;SL~', close: ';;', className: 'gel-logoribbon-chip gel-logo-slate' },
            { open: ';;W~', close: ';;', className: 'gel-logoribbon-chip gel-logo-white' },
            { open: ';;FG~', close: ';;', className: 'gel-logoribbon-chip gel-logo-fog' },
            { open: ';;BK~', close: ';;', className: 'gel-logoribbon-chip gel-logo-black' },
            // Gel Speech: ^^R^text^^ (a speech-bubble Bubble Chip cousin, same 16 colors!)
            { open: '^^R^', close: '^^', className: 'gel-speech-chip gel-speech-red' },
            { open: '^^O^', close: '^^', className: 'gel-speech-chip gel-speech-orange' },
            { open: '^^GL^', close: '^^', className: 'gel-speech-chip gel-speech-gold' },
            { open: '^^Y^', close: '^^', className: 'gel-speech-chip gel-speech-yellow' },
            { open: '^^L^', close: '^^', className: 'gel-speech-chip gel-speech-lime' },
            { open: '^^G^', close: '^^', className: 'gel-speech-chip gel-speech-green' },
            { open: '^^TU^', close: '^^', className: 'gel-speech-chip gel-speech-turquoise' },
            { open: '^^T^', close: '^^', className: 'gel-speech-chip gel-speech-teal' },
            { open: '^^C^', close: '^^', className: 'gel-speech-chip gel-speech-cyan' },
            { open: '^^B^', close: '^^', className: 'gel-speech-chip gel-speech-blue' },
            { open: '^^PR^', close: '^^', className: 'gel-speech-chip gel-speech-purple' },
            { open: '^^PK^', close: '^^', className: 'gel-speech-chip gel-speech-pink' },
            { open: '^^W^', close: '^^', className: 'gel-speech-chip gel-speech-white' },
            { open: '^^FG^', close: '^^', className: 'gel-speech-chip gel-speech-fog' },
            { open: '^^SL^', close: '^^', className: 'gel-speech-chip gel-speech-slate' },
            { open: '^^BK^', close: '^^', className: 'gel-speech-chip gel-speech-black' },
            // Gel Beacon (the Gel Orb cousin) =+Y+=, and the Bubble Chip cousins !!R! Ticket, ??R? Arrow, ,,R, Dogear, __R_ Keycap (16 colors!)
            { open: '=+Y+=', close: '=+Y+=', className: 'gel-beacon-chip gel-beacon-y' },
            { open: '=+R+=', close: '=+R+=', className: 'gel-beacon-chip gel-beacon-r' },
            { open: '=+G+=', close: '=+G+=', className: 'gel-beacon-chip gel-beacon-g' },
            { open: '=+C+=', close: '=+C+=', className: 'gel-beacon-chip gel-beacon-c' },
            { open: '=+B+=', close: '=+B+=', className: 'gel-beacon-chip gel-beacon-b' },
            { open: '=+V+=', close: '=+V+=', className: 'gel-beacon-chip gel-beacon-v' },
            { open: '=+P+=', close: '=+P+=', className: 'gel-beacon-chip gel-beacon-p' },
            { open: '=+O+=', close: '=+O+=', className: 'gel-beacon-chip gel-beacon-o' },
            { open: '=+MG+=', close: '=+MG+=', className: 'gel-beacon-chip gel-beacon-mg' },
            { open: '=+LM+=', close: '=+LM+=', className: 'gel-beacon-chip gel-beacon-lm' },
            { open: '=+AQ+=', close: '=+AQ+=', className: 'gel-beacon-chip gel-beacon-aq' },
            { open: '=+SL+=', close: '=+SL+=', className: 'gel-beacon-chip gel-beacon-sl' },
            { open: '!!R!', close: '!!', className: 'gel-ticket-chip gel-ticket-red' },
            { open: '!!O!', close: '!!', className: 'gel-ticket-chip gel-ticket-orange' },
            { open: '!!GL!', close: '!!', className: 'gel-ticket-chip gel-ticket-gold' },
            { open: '!!Y!', close: '!!', className: 'gel-ticket-chip gel-ticket-yellow' },
            { open: '!!L!', close: '!!', className: 'gel-ticket-chip gel-ticket-lime' },
            { open: '!!G!', close: '!!', className: 'gel-ticket-chip gel-ticket-green' },
            { open: '!!TU!', close: '!!', className: 'gel-ticket-chip gel-ticket-turquoise' },
            { open: '!!T!', close: '!!', className: 'gel-ticket-chip gel-ticket-teal' },
            { open: '!!C!', close: '!!', className: 'gel-ticket-chip gel-ticket-cyan' },
            { open: '!!B!', close: '!!', className: 'gel-ticket-chip gel-ticket-blue' },
            { open: '!!PR!', close: '!!', className: 'gel-ticket-chip gel-ticket-purple' },
            { open: '!!PK!', close: '!!', className: 'gel-ticket-chip gel-ticket-pink' },
            { open: '!!W!', close: '!!', className: 'gel-ticket-chip gel-ticket-white' },
            { open: '!!FG!', close: '!!', className: 'gel-ticket-chip gel-ticket-fog' },
            { open: '!!SL!', close: '!!', className: 'gel-ticket-chip gel-ticket-slate' },
            { open: '!!BK!', close: '!!', className: 'gel-ticket-chip gel-ticket-black' },
            { open: '??R?', close: '??', className: 'gel-arrow-chip gel-arrow-red' },
            { open: '??O?', close: '??', className: 'gel-arrow-chip gel-arrow-orange' },
            { open: '??GL?', close: '??', className: 'gel-arrow-chip gel-arrow-gold' },
            { open: '??Y?', close: '??', className: 'gel-arrow-chip gel-arrow-yellow' },
            { open: '??L?', close: '??', className: 'gel-arrow-chip gel-arrow-lime' },
            { open: '??G?', close: '??', className: 'gel-arrow-chip gel-arrow-green' },
            { open: '??TU?', close: '??', className: 'gel-arrow-chip gel-arrow-turquoise' },
            { open: '??T?', close: '??', className: 'gel-arrow-chip gel-arrow-teal' },
            { open: '??C?', close: '??', className: 'gel-arrow-chip gel-arrow-cyan' },
            { open: '??B?', close: '??', className: 'gel-arrow-chip gel-arrow-blue' },
            { open: '??PR?', close: '??', className: 'gel-arrow-chip gel-arrow-purple' },
            { open: '??PK?', close: '??', className: 'gel-arrow-chip gel-arrow-pink' },
            { open: '??W?', close: '??', className: 'gel-arrow-chip gel-arrow-white' },
            { open: '??FG?', close: '??', className: 'gel-arrow-chip gel-arrow-fog' },
            { open: '??SL?', close: '??', className: 'gel-arrow-chip gel-arrow-slate' },
            { open: '??BK?', close: '??', className: 'gel-arrow-chip gel-arrow-black' },
            { open: ',,R,', close: ',,', className: 'gel-dogear-chip gel-dogear-red' },
            { open: ',,O,', close: ',,', className: 'gel-dogear-chip gel-dogear-orange' },
            { open: ',,GL,', close: ',,', className: 'gel-dogear-chip gel-dogear-gold' },
            { open: ',,Y,', close: ',,', className: 'gel-dogear-chip gel-dogear-yellow' },
            { open: ',,L,', close: ',,', className: 'gel-dogear-chip gel-dogear-lime' },
            { open: ',,G,', close: ',,', className: 'gel-dogear-chip gel-dogear-green' },
            { open: ',,TU,', close: ',,', className: 'gel-dogear-chip gel-dogear-turquoise' },
            { open: ',,T,', close: ',,', className: 'gel-dogear-chip gel-dogear-teal' },
            { open: ',,C,', close: ',,', className: 'gel-dogear-chip gel-dogear-cyan' },
            { open: ',,B,', close: ',,', className: 'gel-dogear-chip gel-dogear-blue' },
            { open: ',,PR,', close: ',,', className: 'gel-dogear-chip gel-dogear-purple' },
            { open: ',,PK,', close: ',,', className: 'gel-dogear-chip gel-dogear-pink' },
            { open: ',,W,', close: ',,', className: 'gel-dogear-chip gel-dogear-white' },
            { open: ',,FG,', close: ',,', className: 'gel-dogear-chip gel-dogear-fog' },
            { open: ',,SL,', close: ',,', className: 'gel-dogear-chip gel-dogear-slate' },
            { open: ',,BK,', close: ',,', className: 'gel-dogear-chip gel-dogear-black' },
            { open: '__R_', close: '__', className: 'gel-keycap-chip gel-keycap-red' },
            { open: '__O_', close: '__', className: 'gel-keycap-chip gel-keycap-orange' },
            { open: '__GL_', close: '__', className: 'gel-keycap-chip gel-keycap-gold' },
            { open: '__Y_', close: '__', className: 'gel-keycap-chip gel-keycap-yellow' },
            { open: '__L_', close: '__', className: 'gel-keycap-chip gel-keycap-lime' },
            { open: '__G_', close: '__', className: 'gel-keycap-chip gel-keycap-green' },
            { open: '__TU_', close: '__', className: 'gel-keycap-chip gel-keycap-turquoise' },
            { open: '__T_', close: '__', className: 'gel-keycap-chip gel-keycap-teal' },
            { open: '__C_', close: '__', className: 'gel-keycap-chip gel-keycap-cyan' },
            { open: '__B_', close: '__', className: 'gel-keycap-chip gel-keycap-blue' },
            { open: '__PR_', close: '__', className: 'gel-keycap-chip gel-keycap-purple' },
            { open: '__PK_', close: '__', className: 'gel-keycap-chip gel-keycap-pink' },
            { open: '__W_', close: '__', className: 'gel-keycap-chip gel-keycap-white' },
            { open: '__FG_', close: '__', className: 'gel-keycap-chip gel-keycap-fog' },
            { open: '__SL_', close: '__', className: 'gel-keycap-chip gel-keycap-slate' },
            { open: '__BK_', close: '__', className: 'gel-keycap-chip gel-keycap-black' },
            // Gel Flags: #%R%text% (another Bubble Chip cousin, same 16 colors; checked before the pills!)
            { open: '#%R%', close: '%', className: 'gel-flag-chip gel-flag-red' },
            { open: '#%O%', close: '%', className: 'gel-flag-chip gel-flag-orange' },
            { open: '#%GL%', close: '%', className: 'gel-flag-chip gel-flag-gold' },
            { open: '#%Y%', close: '%', className: 'gel-flag-chip gel-flag-yellow' },
            { open: '#%L%', close: '%', className: 'gel-flag-chip gel-flag-lime' },
            { open: '#%G%', close: '%', className: 'gel-flag-chip gel-flag-green' },
            { open: '#%TU%', close: '%', className: 'gel-flag-chip gel-flag-turquoise' },
            { open: '#%T%', close: '%', className: 'gel-flag-chip gel-flag-teal' },
            { open: '#%C%', close: '%', className: 'gel-flag-chip gel-flag-cyan' },
            { open: '#%B%', close: '%', className: 'gel-flag-chip gel-flag-blue' },
            { open: '#%PR%', close: '%', className: 'gel-flag-chip gel-flag-purple' },
            { open: '#%PK%', close: '%', className: 'gel-flag-chip gel-flag-pink' },
            { open: '#%W%', close: '%', className: 'gel-flag-chip gel-flag-white' },
            { open: '#%FG%', close: '%', className: 'gel-flag-chip gel-flag-fog' },
            { open: '#%SL%', close: '%', className: 'gel-flag-chip gel-flag-slate' },
            { open: '#%BK%', close: '%', className: 'gel-flag-chip gel-flag-black' },
            // Gloss Pills: %R%text% (the Bubble Chips' pill-shaped sibling, same 16 colors)!
            { open: '%C%', close: '%', className: 'gel-pill-chip gel-pill-cyan' },
            { open: '%O%', close: '%', className: 'gel-pill-chip gel-pill-orange' },
            { open: '%G%', close: '%', className: 'gel-pill-chip gel-pill-green' },
            { open: '%R%', close: '%', className: 'gel-pill-chip gel-pill-red' },
            { open: '%PR%', close: '%', className: 'gel-pill-chip gel-pill-purple' },
            { open: '%PK%', close: '%', className: 'gel-pill-chip gel-pill-pink' },
            { open: '%Y%', close: '%', className: 'gel-pill-chip gel-pill-yellow' },
            { open: '%B%', close: '%', className: 'gel-pill-chip gel-pill-blue' },
            { open: '%L%', close: '%', className: 'gel-pill-chip gel-pill-lime' },
            { open: '%T%', close: '%', className: 'gel-pill-chip gel-pill-teal' },
            { open: '%GL%', close: '%', className: 'gel-pill-chip gel-pill-gold' },
            { open: '%SL%', close: '%', className: 'gel-pill-chip gel-pill-slate' },
            { open: '%W%', close: '%', className: 'gel-pill-chip gel-pill-white' },
            { open: '%BK%', close: '%', className: 'gel-pill-chip gel-pill-black' },
            { open: '%FG%', close: '%', className: 'gel-pill-chip gel-pill-fog' },
            { open: '%TU%', close: '%', className: 'gel-pill-chip gel-pill-turquoise' },

            { open: '~WD~', close: '~WD~', className: 'gel-chip-waterdrop' },
            { open: '~SF~', close: '~SF~', className: 'gel-chip-solarflare' },
            { open: '~AW~', close: '~AW~', className: 'gel-chip-aurorawave' },

            { open: '~FN~', close: '~FN~', className: 'applet-foldout-tab', isFoldout: true },
            { open: '~TS~', close: '~TS~', className: 'applet-aqua-switch', isToggle: true },
            { open: '~SM~', close: '~SM~', className: 'applet-glass-stamp' },
            
            { open: '~TB~', close: '~TB~', className: 'applet-state-button state-green', isStateToggle: true },
            { open: '~VD~', close: '~VD~', className: 'applet-volume-dial', isVolumeDial: true },
            { open: '~BC~', close: '~BC~', className: 'applet-battery-cell', isBatteryCell: true },
            { open: '~CD~', close: '~CD~', className: 'applet-calendar-desk', isCalendarDesk: true },
            { open: '~SR~', close: '~SR~', className: 'applet-star-rating', isStarRating: true },
            { open: '~CC~', close: '~CC~', className: 'applet-counter-badge', isCounterBadge: true },
            { open: '~LK~', close: '~LK~', className: 'applet-security-latch', isSecurityLatch: true },
            
            { open: '~PR~', close: '~PR~', className: 'applet-playback-ribbon', isPlaybackRibbon: true },
            { open: '~CR~', close: '~CR~', className: 'applet-cpu-gauge', isCpuGauge: true },
            { open: '~SI~', close: '~SI~', className: 'applet-stepper-mesh', isStepperMesh: true },

            { open: '~MP~', close: '~MP~', className: 'effect-mercury-pearl' },
            { open: '~PG~', close: '~PG~', className: 'effect-prism-refract' },
            { open: '~CB~', close: '~CB~', className: 'effect-screen-cavity' },
            { open: '~SR~', close: '~SR~', className: 'effect-sunlight-ray' },
            { open: '~OA~', close: '~OA~', className: 'effect-abyssal-plate' },
            { open: '~MM~', close: '~MM~', className: 'effect-metallic-mesh' },
            { open: '~FE~', close: '~FE~', className: 'effect-fluid-expand' },

            { open: '~MR~', close: '~MR~', className: 'effect-metric-cavity' },
            { open: '~PO~', close: '~PO~', className: 'effect-pearl-orb' },
            { open: '~LF~', close: '~LF~', className: 'effect-lens-flare' },

            { open: '~DS~', close: '~DS~', className: 'effect-drop-shadow-window' },
            { open: '~GL~', close: '~GL~', className: 'effect-glow-tube' },
            { open: '~HB~', close: '~HB~', className: 'effect-hardware-bevel' },
            { open: '~IS~', close: '~IS~', className: 'effect-screen-segment' },
            { open: '~GC~', close: '~GC~', className: 'effect-gel-capsule' },
            { open: '~KO~', close: '~KO~', className: 'effect-fluid-orbit' },

            { open: '~XG~',  close: '~XG~',  className: 'effect-xray-glass' },
            { open: '~ORB~', close: '~ORB~', className: 'applet-hydro-orb orb-blue', isHydroOrb: true },
            { open: '~WL~',  close: '~WL~',  className: 'effect-waveform-line' }, // Did not include in guide
            { open: '~PM~',  close: '~PM~',  className: 'effect-plasma-gel' },
            { open: '~SLS~', close: '~SLS~', className: 'applet-lock-slider', isLockSlider: true },
            { open: '~VM~',  close: '~VM~',  className: 'applet-gadget-clock', isGadclock: true },

            { open: '~WB~',  close: '~WB~',  className: 'effect-water-bubble' },
            { open: '~GLO~', close: '~GLO~', className: 'effect-glow-tracer' },
            { open: '~MT~',  close: '~MT~',  className: 'applet-metal-trigger', isMetalTrigger: true },
            { open: '~IC~',  close: '~IC~',  className: 'applet-inset-check', isInsetCheck: true },
            { open: '~ST~',  close: '~ST~',  className: 'effect-shimmer-title' },

            { open: '~WD-Y~', close: '~', className: 'droplet-amber' },
            { open: '~WD-R~', close: '~', className: 'droplet-crimson' },
            { open: '~WD-PK~', close: '~', className: 'droplet-fuchsia' },
            { open: '~WD-PR~', close: '~', className: 'droplet-amethyst' },
            { open: '~WD-O~', close: '~', className: 'droplet-tangerine' },
            { open: '~WD-SL~', close: '~', className: 'droplet-slate' },

            { open: '~FUNC~',  close: '~FUNC~',  className: 'dev-chip-function' },
            { open: '~VAR~', close: '~VAR~', className: 'dev-chip-variable' },
            { open: '~HEX~', close: '~HEX~', className: 'dev-chip-hex', isHexSwatch: true },
            { open: '~STR~', close: '~STR~', className: 'dev-chip-string' },

            { open: '~RS~', close: '~RS~', className: 'av-chip-radar-sweep' },
            { open: '~HD~', close: '~HD~', className: 'av-chip-heading' },
            { open: '~AL~', close: '~AL~', className: 'av-chip-altimeter' },
            { open: '~SG~', close: '~SG~', className: 'av-chip-signal', isSignalNode: true },

            // STYLE 1: Liquid Plasma Pods (4 Colors)
            { open: '~PP-C~', close: '~', className: 'megachip-plasma plasma-cyan' },
            { open: '~PP-O~', close: '~', className: 'megachip-plasma plasma-orange' },
            { open: '~PP-R~', close: '~', className: 'megachip-plasma plasma-crimson' },
            { open: '~PP-L~', close: '~', className: 'megachip-plasma plasma-lime' },

            // STYLE 2: Glossy Glass Badge Brackets (4 Colors)
            { open: '~GB-B~', close: '~', className: 'megachip-glass-bracket bracket-blue' },
            { open: '~GB-PR~', close: '~', className: 'megachip-glass-bracket bracket-amethyst' },
            { open: '~GB-PK~', close: '~', className: 'megachip-glass-bracket bracket-fuchsia' },
            { open: '~GB-Y~', close: '~', className: 'megachip-glass-bracket bracket-amber' },

            // STYLE 3: Tactile Circuit Node Strips (4 Colors)
            { open: '~CN-SL~', close: '~', className: 'megachip-circuit-node circuit-slate', isCircuitNode: true },
            { open: '~CN-T~', close: '~', className: 'megachip-circuit-node circuit-teal', isCircuitNode: true },
            { open: '~CN-GL~', close: '~', className: 'megachip-circuit-node circuit-gold', isCircuitNode: true },
            { open: '~CN-R~', close: '~', className: 'megachip-circuit-node circuit-ruby', isCircuitNode: true },

            { open: '~DR~', close: '~DR~', className: 'jr-chip-date-plate' },
            { open: '~MD~', close: '~MD~', className: 'jr-chip-mood' },
            { open: '~VO~', close: '~VO~', className: 'jr-chip-voice-tag', isVoiceTag: true },
            { open: '~WX~', close: '~WX~', className: 'jr-chip-weather' },
            { open: '~WS~', close: '~WS~', className: 'jr-chip-wax-stamp', isWaxStamp: true },

            { open: '~B-B~', close: '~', className: 'aero-glass-badge-chip badge-frame-sky' },
            { open: '~B-G~', close: '~', className: 'aero-glass-badge-chip badge-frame-emerald' },
            { open: '~B-O~', close: '~', className: 'aero-glass-badge-chip badge-frame-orange' },
            { open: '~B-R~', close: '~', className: 'aero-glass-badge-chip badge-frame-crimson' },
            { open: '~B-PR~', close: '~', className: 'aero-glass-badge-chip badge-frame-amethyst' },
            { open: '~B-Y~', close: '~', className: 'aero-glass-badge-chip badge-frame-gold' },

            { open: '~TL~',  close: '~TL~',  className: 'effect-tinted-lens' },
            { open: '~NO~',  close: '~NO~',  className: 'applet-neon-node node-cyan', isNeonNode: true },
            { open: '~SL~',  close: '~SL~',  className: 'effect-audio-stream-loop' },
            { open: '~BG~',  close: '~BG~',  className: 'effect-biogel-capsule' },
            { open: '~LS~',  close: '~LS~',  className: 'applet-latch-toggle', isLatchToggle: true },
            { open: '~TIM~',  close: '~TIM~',  className: 'applet-gadget-system-clock', isSystemGadclock: true },

            { open: '~FT~',  close: '~FT~',  className: 'jr-folder-tab' },
            { open: '~PT~',  close: '~PT~',  className: 'jr-progress-capsule', isProgCapsule: true },
            { open: '~MC~',  close: '~MC~',  className: 'jr-digital-counter' },
            { open: '~RD~',  close: '~RD~',  className: 'jr-dot-matrix', isDotMatrix: true },
            { open: '~LL~',  close: '~ST~',  className: 'jr-latch-lock', isLatchLock: true },
            { open: '~WR~',  close: '~WR~',  className: 'effect-neon-ribbon' },

            { open: '~DH-B~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-sky', isMultiDuplex: true },
            { open: '~DH-G~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-emerald', isMultiDuplex: true },
            { open: '~DH-O~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-orange', isMultiDuplex: true },
            { open: '~DH-PR~', close: '~', className: 'aero-duplex-input-chassis duplex-chassis-amethyst', isMultiDuplex: true },
            // Style 2: Swayed Rounded Square Variations
            { open: '~SH-B~', close: '~', className: 'gel-chip-swayed swayed-sky' },
            { open: '~SH-G~', close: '~', className: 'gel-chip-swayed swayed-emerald' },
            { open: '~SH-O~', close: '~', className: 'gel-chip-swayed swayed-orange' },
            { open: '~SH-PR~', close: '~', className: 'gel-chip-swayed swayed-amethyst' },
            // Style 3: Rounded Pill Chip Variations
            { open: '~PH-B~', close: '~', className: 'gel-chip-pill-variant pill-sky' },
            { open: '~PH-G~', close: '~', className: 'gel-chip-pill-variant pill-emerald' },
            { open: '~PH-O~', close: '~', className: 'gel-chip-pill-variant pill-orange' },
            { open: '~PH-PR~', close: '~', className: 'gel-chip-pill-variant pill-amethyst' },

            { open: '~PC-Y~', close: '~', className: 'gel-chip-pastel pastel-yellow' },
            { open: '~PC-B~', close: '~', className: 'gel-chip-pastel pastel-blue' },
            { open: '~PC-G~', close: '~', className: 'gel-chip-pastel pastel-green' },
            { open: '~PC-PK~', close: '~', className: 'gel-chip-pastel pastel-pink' },
            { open: '~PC-PR~', close: '~', className: 'gel-chip-pastel pastel-purple' },
            { open: '~PC-O~', close: '~', className: 'gel-chip-pastel pastel-orange' },

            { open: '~DR-O~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-tangerine' },
            { open: '~DR-Y~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-citrus' },
            { open: '~DR-G~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-emerald' },
            { open: '~DR-B~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-sapphire' },
            { open: '~DR-PR~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-amethyst' },
            { open: '~DR-PK~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-fuchsia' },
            { open: '~DR-R~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-crimson' },
            { open: '~DR-SL~', close: '~', className: 'gel-chip-droplet-ribbon droplet-ribbon-slate' },

            { open: '~H1~',  close: '~H1~',  className: 'header-1'},
            { open: '~H2~',  close: '~H2~',  className: 'header-2'},
            { open: '~H3~',  close: '~H3~',  className: 'header-3'},
            { open: '~BQ~',  close: '~BQ~',  className: 'blockquote-list'},
            { open: '~BUL~', close: '~BUL~', className: 'bulleted-list'},
            { open: '~MH~',  close: '~MH~',  className: 'mega-header'},
        ];
        // inside an unfinished ::block{...} the tags wait: the whole block (tags and all) is made at its closing }
        if (/^\s*::[a-z]+\{[^}]*$/.test(currentLineText)) return;
        for (let def of definitions) {
            let openIdx = currentLineText.indexOf(def.open);
            // a lone & (&sparklet&) must hug its words, not sit inside a word (AT&T) or be part of &&: find the first pair that does
            let hugEnd = -1;
            if (def.hug) {
              const hm = /(^|[^\w&])&(?=[^\s&])([^\s&](?:[^&\n]*[^\s&])?)&(?![\w&])/.exec(currentLineText);
              if (!hm) continue;
              openIdx = hm.index + hm[1].length; hugEnd = openIdx + 1 + hm[2].length;
            }
            if (openIdx === -1) continue;

            let closeIdx = hugEnd !== -1 ? hugEnd : currentLineText.indexOf(def.close, openIdx + def.open.length);
            if (closeIdx === -1) continue;
            // a gel highlight ends at ITS nearest ## / #_ / #~ / #= / #] / #- (no # inside), never at a later highlight's ending!
            if (def.tagName === 'mark' && currentLineText.slice(openIdx + def.open.length, closeIdx).indexOf('#') !== -1) continue;

            // Match established across your text nodes. Intercept standard input dump
            e.preventDefault();

                        // --- CLEAN, WORKING CHARACTER COMPILER SPLIT MATRIX ---
            let beforeText = currentLineText.substring(0, openIdx);
            let targetText = currentLineText.substring(openIdx + def.open.length, closeIdx).trim();
            let afterText = currentLineText.substring(closeIdx + def.close.length);

            // 1. Shrink the primary text node up to your starting token boundary marker
            textNode.nodeValue = beforeText;
            // (Setting the text collapses the caret to offset 0, which put the chip BEFORE the text in front of it!)
            range.setStart(textNode, beforeText.length);
            range.collapse(true);

            // 2. Build out the replacement node element using the single correct variable name
            let newNode;
            if (def.className) {
                newNode = document.createElement(def.tagName || 'span');
                newNode.className = def.className;
                newNode.setAttribute('spellcheck', 'false');
                newNode.innerText = targetText;
                playAeroClickSound(850, 0.12);
            } else {
                newNode = document.createElement(def.tagName);
                newNode.innerText = targetText;
                playAeroClickSound(500, 0.05);
            }



            // 3. CORRECT MATCH: Insert only the singular newly validated element node
            range.insertNode(newNode);

            // 4. Reconstruct your trailing content stream bounds to anchor your blinking caret
            // Enter must really START A NEW LINE (a fake "\n" put the caret back on the old line)!
            // (the words after the caret stay where they were: they used to vanish when you formatted mid-line!)
            const trailingText = afterText + (e.key === ' ' ? ' ' : '') + rawNodeTextValue.substring(currentCaretOffset);
            const trailingNode = document.createTextNode(trailingText);
            newNode.parentNode.insertBefore(trailingNode, newNode.nextSibling);

            const newRange = document.createRange();
            newRange.setStart(trailingNode, afterText.length + (e.key === ' ' ? 1 : 0)); // Positions caret directly right after the element
            newRange.collapse(true);
            selection.removeAllRanges();
            selection.addRange(newRange);
            if (e.key !== ' ') { try { if (typeof window.kdSplitBlock === 'function') window.kdSplitBlock(); else document.execCommand('insertParagraph'); } catch (err) {} }

            if (def.isFoldout) {
                newNode.addEventListener('click', function() { 
                    playAeroClickSound(500, 0.15); 
                }); 
            } 
            if (def.isToggle) { 
                newNode.innerHTML = `<span>${targetText}</span><div class="switch-pill"></div>`; 
                newNode.addEventListener('click', function() { 
                    playAeroClickSound(650, 0.08); newNode.classList.toggle('turned-on'); 
                }); 
            }
            if (def.isStateToggle) {
                newNode.innerText = targetText;
                newNode.addEventListener('click', function() {
                    // Determine which color tone direction to play based on active states
                    if (newNode.classList.contains('state-green')) {
                        playAeroClickSound(400, 0.12); // Deeper glass toggle click tone
                        newNode.classList.remove('state-green');
                        newNode.classList.add('state-red');
                    } else {
                        playAeroClickSound(650, 0.08); // Higher responsive click tone
                        newNode.classList.remove('state-red');
                        newNode.classList.add('state-green');
                    }
                });
            }
            if (def.isVolumeDial) {
                newNode.innerHTML = `<span>${targetText}: 0%</span><div class="dial-knob"></div>`;
                let level = 0;
                newNode.addEventListener('click', function() {
                    level = (level + 25) % 125; // Loop steps: 0% -> 25% -> 50% -> 75% -> 100%
                    newNode.querySelector('span').innerText = `${targetText}: ${level}%`;
                    newNode.querySelector('.dial-knob').style.transform = `rotate(${(level / 100) * 270}deg)`;
                    playAeroClickSound(400 + (level * 2), 0.08);
                });
            }
            if (def.isBatteryCell) {
                newNode.innerHTML = `<span>${targetText}</span><div class="battery-juice-grid"><div class="juice-block"></div><div class="juice-block"></div><div class="juice-block"></div></div>`;
                let capacity = 3;
                newNode.addEventListener('click', function() {
                    capacity = capacity === 0 ? 3 : capacity - 1;
                    playAeroClickSound(300 + (capacity * 100), 0.1);
                    const blocks = newNode.querySelectorAll('.juice-block');
                    blocks.forEach((block, idx) => {
                        if (idx < capacity) block.classList.remove('drain');
                        else block.classList.add('drain');
                    });
                });
            }
            if (def.isCalendarDesk) {
                const now = new Date();
                const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
                newNode.innerHTML = `<div class="cal-deck-top">${months[now.getMonth()]}</div><div class="cal-deck-body">${now.getDate()}</div>`;
                newNode.addEventListener('click', function() { playAeroClickSound(700, 0.05); });
            }
            if (def.isStarRating) {
                newNode.innerHTML = `<span style="margin-right:6px;">${targetText}</span><span class="rating-star-node">★</span><span class="rating-star-node">★</span><span class="rating-star-node">★</span>`;
                let rating = 0;
                newNode.addEventListener('click', function(e) {
                    rating = (rating + 1) % 4; playAeroClickSound(600 + (rating * 50), 0.06);
                    const stars = newNode.querySelectorAll('.rating-star-node');
                    stars.forEach((star, idx) => {
                        if (idx < rating) star.classList.add('star-glow');
                        else star.classList.remove('star-glow');
                    });
                });
            }
            if (def.isCounterBadge) {
                let count = 0;
                newNode.innerHTML = `<span>${targetText}</span><div class="badge-count-orb">${count}</div>`;
                newNode.addEventListener('click', function() {
                    count++; playAeroClickSound(800, 0.05);
                    newNode.querySelector('.badge-count-orb').innerText = count;
                });
            }
            if (def.isSecurityLatch) {
                newNode.innerHTML = `<span class="latch-icon-frame">🔒</span> <span>${targetText}: LOCKED</span>`;
                let locked = true;
                newNode.addEventListener('click', function() {
                    locked = !locked;
                    if (!locked) {
                        playAeroClickSound(900, 0.15); // Clear chime
                        newNode.classList.add('latch-unlocked');
                        newNode.querySelector('.latch-icon-frame').innerText = "🔓";
                        newNode.querySelector('span:not(.latch-icon-frame)').innerText = `${targetText}: OPEN`;
                    } else {
                        playAeroClickSound(350, 0.12); // Lock thud
                        newNode.classList.remove('latch-unlocked');
                        newNode.querySelector('.latch-icon-frame').innerText = "🔒";
                        newNode.querySelector('span:not(.latch-icon-frame)').innerText = `${targetText}: LOCKED`;
                    }
                });
            }
            if (def.isPlaybackRibbon) {
                newNode.innerHTML = `<span>${targetText}</span><div class="playback-track-bar"><div class="playback-fill-fluid"></div></div>`;
                let activeInterval = null;
                let percent = 0;
                newNode.addEventListener('click', function() {
                    if (activeInterval) {
                        clearInterval(activeInterval);
                        activeInterval = null;
                        playAeroClickSound(400, 0.05); // Pause tone
                    } else {
                        playAeroClickSound(600, 0.05); // Play tone
                        activeInterval = setInterval(() => {
                            percent = percent >= 100 ? 0 : percent + 2;
                            newNode.querySelector('.playback-fill-fluid').style.width = percent + '%';
                        }, 100);
                    }
                });
            }
            if (def.isCpuGauge) {
                newNode.innerHTML = '<div class="gauge-needle-vector"></div>';
                let angles = [-90, -45, 0, 45, 90];
                let step = 0;
                newNode.addEventListener('click', function() {
                    step = (step + 1) % angles.length;
                    playAeroClickSound(500 + (step * 80), 0.06);
                    newNode.querySelector('.gauge-needle-vector').style.transform = `rotate(${angles[step]}deg)`;
                });
            }
            if (def.isStepperMesh) {
                let val = 1;
                newNode.innerHTML = `<span>${targetText}: ${val}</span><div class="stepper-arrow-box">▲<br>▼</div>`;
                newNode.addEventListener('click', function(e) {
                    val++;
                    playAeroClickSound(750, 0.04);
                    newNode.querySelector('span').innerText = `${targetText}: ${val}`;
                });
            }
            // --- Attach Aero Expansion Block 3 Interaction Logic ---
            if (def.isHydroOrb) {
                newNode.innerHTML = '<div class="hydro-sphere"></div> <span>' + targetText + ': SAFE</span>';
                let state = 0; // 0 = Blue, 1 = Yellow, 2 = Red
                newNode.addEventListener('click', function() {
                    state = (state + 1) % 3;
                    newNode.className = 'applet-hydro-orb'; // Reset classes
                    if (state === 0) {
                        playAeroClickSound(700, 0.06);
                        newNode.classList.add('orb-blue');
                        newNode.querySelector('span').innerText = targetText + ': SAFE';
                    } else if (state === 1) {
                        playAeroClickSound(550, 0.08);
                        newNode.classList.add('orb-yellow');
                        newNode.querySelector('span').innerText = targetText + ': WARN';
                    } else {
                        playAeroClickSound(350, 0.12);
                        newNode.classList.add('orb-red');
                        newNode.querySelector('span').innerText = targetText + ': CRIT';
                    }
                });
            }
            if (def.isLockSlider) {
                newNode.innerHTML = '<span>' + targetText + '</span><div class="slider-chassis"><div class="slider-handle-metal"></div></div>';
                let open = false;
                newNode.addEventListener('click', function() {
                    open = !open;
                    if (open) {
                        playAeroClickSound(850, 0.1);
                        newNode.classList.add('unlocked-state');
                    } else {
                        playAeroClickSound(400, 0.08);
                        newNode.classList.remove('unlocked-state');
                    }
                });
            }
            if (def.isGadclock) {
                newNode.innerHTML = '<div class="clock-hand-vector"></div>';
                setInterval(() => {
                    const now = new Date();
                    const secondsAngle = now.getSeconds() * 6; // 360 degrees / 60 seconds
                    const hand = newNode.querySelector('.clock-hand-vector');
                    if (hand) hand.style.transform = `rotate(${secondsAngle}deg)`;
                }, 1000);
            }
            // --- Attach Aero Expansion Block 4 Interaction Logic ---
            if (def.isMetalTrigger) {
                newNode.innerHTML = `<span>▶ ${targetText}</span>`;
                let playing = false;
                newNode.addEventListener('click', function() {
                    playing = !playing;
                    playAeroClickSound(playing ? 650 : 450, 0.08);
                    newNode.className = 'applet-metal-trigger';
                    if (playing) {
                        newNode.classList.add('trigger-playing');
                        newNode.querySelector('span').innerText = `■ ${targetText}`;
                    } else {
                        newNode.querySelector('span').innerText = `▶ ${targetText}`;
                    }
                });
            }
            if (def.isInsetCheck) {
                newNode.innerHTML = '<div class="check-cavity-box"></div> <span>' + targetText + '</span>';
                newNode.addEventListener('click', function() {
                    playAeroClickSound(600, 0.05);
                    newNode.classList.toggle('box-checked');
                });
            }
            // --- Attach Code Matrix Swatch Interaction Logic ---
            if (def.isHexSwatch) {
                newNode.innerHTML = `<div class="hex-color-orb" style="background-color: ${targetText};"></div> <span>${targetText}</span>`;
                newNode.addEventListener('click', function() {
                    playAeroClickSound(750, 0.05);
                    newNode.classList.toggle('swatch-active');
                });
            }
            // --- Attach Cockpit Telemetry Interaction Logic ---
            if (def.isSignalNode) {
                newNode.innerHTML = '<div class="signal-ping-orb"></div> <span>' + targetText + ': CONNECTED</span>';
                let connected = true;
                newNode.addEventListener('click', function() {
                    connected = !connected;
                    if (connected) {
                        playAeroClickSound(800, 0.05); // High link ping
                        newNode.classList.remove('sig-disconnect');
                        newNode.querySelector('span').innerText = targetText + ': CONNECTED';
                    } else {
                        playAeroClickSound(300, 0.12); // Warning thud
                        newNode.classList.add('sig-disconnect');
                        newNode.querySelector('span').innerText = targetText + ': DISCONNECT';
                    }
                });
            }
            // --- Attach Circuit Node Internal Infrastructure Logic ---
            if (def.isCircuitNode) {
                newNode.innerHTML = '<div class="node-dot"></div> <span>' + targetText + '</span>';
                newNode.addEventListener('click', function() { playAeroClickSound(750, 0.05); });
            }
            // --- Attach Journal Theme Interaction Logic ---
            if (def.isVoiceTag) {
                newNode.innerHTML = `<span>🔊 PLAY DICTATION: ${targetText}</span>`;
                let playing = false;
                newNode.addEventListener('click', function() {
                    playing = !playing;
                    playAeroClickSound(playing ? 500 : 350, 0.2); // Simulated playback note
                    newNode.querySelector('span').innerText = playing ? `⏳ PLAYING: ${targetText}` : `🔊 PLAY DICTATION: ${targetText}`;
                });
            }
            if (def.isWaxStamp) {
                newNode.innerText = targetText;
                newNode.addEventListener('click', function() {
                    playAeroClickSound(250, 0.15); // Deep thud crack sound
                });
            }
            // --- Attach Aero Expansion Block 11 Interaction Logic ---
            if (def.isNeonNode) {
                newNode.innerHTML = '<div class="neon-node-sphere"></div> <span>' + targetText + ': INFO</span>';
                let cycleState = 0; // 0 = Cyan, 1 = Yellow, 2 = Pink
                newNode.addEventListener('click', function() {
                    cycleState = (cycleState + 1) % 3;
                    newNode.className = 'applet-neon-node'; // Purge styles
                    if (cycleState === 0) {
                        playAeroClickSound(750, 0.05);
                        newNode.classList.add('node-cyan');
                        newNode.querySelector('span').innerText = targetText + ': INFO';
                    } else if (cycleState === 1) {
                        playAeroClickSound(550, 0.08);
                        newNode.classList.add('node-yellow');
                        newNode.querySelector('span').innerText = targetText + ': WARN';
                    } else {
                        playAeroClickSound(350, 0.12);
                        newNode.classList.add('node-pink');
                        newNode.querySelector('span').innerText = targetText + ': ALERT';
                    }
                });
            }
            if (def.isLatchToggle) {
                newNode.innerHTML = '<span>' + targetText + '</span><div class="latch-track-chassis"><div class="latch-slider-handle"></div></div>';
                let active = false;
                newNode.addEventListener('click', function() {
                    active = !active;
                    playAeroClickSound(active ? 800 : 400, 0.08);
                    if (active) newNode.classList.add('latch-active-state');
                    else newNode.classList.remove('latch-active-state');
                });
            }
            if (def.isSystemGadclock) {
                newNode.innerHTML = '<div class="gadget-clock-hand"></div>';
                setInterval(() => {
                    const now = new Date();
                    const angleValue = now.getSeconds() * 6; // 360 deg / 60 seconds
                    const pointer = newNode.querySelector('.gadget-clock-hand');
                    if (pointer) pointer.style.transform = `rotate(${angleValue}deg)`;
                }, 1000);
            }
            // --- Attach Overhauled Master Interaction Logic ---
            if (def.isProgCapsule) {
                newNode.innerHTML = `<span>${targetText}</span><div class="capsule-fluid-bar"><div class="capsule-fluid-fill"></div></div>`;
                let fillWidth = 35;
                newNode.addEventListener('click', function() {
                    fillWidth = fillWidth >= 95 ? 15 : fillWidth + 20;
                    playAeroClickSound(550 + fillWidth, 0.05);
                    newNode.querySelector('.capsule-fluid-fill').style.width = fillWidth + '%';
                });
            }
            if (def.isDotMatrix) {
                newNode.innerHTML = `<span style="margin-right:6px;">${targetText}</span><div class="matrix-bead"></div><div class="matrix-bead"></div><div class="matrix-bead"></div>`;
                let rating = 0;
                newNode.addEventListener('click', function() {
                    rating = (rating + 1) % 4;
                    playAeroClickSound(600, 0.05);
                    const beads = newNode.querySelectorAll('.matrix-bead');
                    beads.forEach((bead, idx) => {
                        if (idx < rating) bead.classList.add('bead-glow');
                        else bead.classList.remove('bead-glow');
                    });
                });
            }
            if (def.isLatchLock) {
                newNode.innerHTML = '<div class="latch-bolt"></div> <span>' + targetText + '</span>';
                let secure = false;
                newNode.addEventListener('click', function() {
                    secure = !secure;
                    playAeroClickSound(secure ? 850 : 350, 0.1);
                    if (secure) newNode.classList.add('latch-secure');
                    else newNode.classList.remove('latch-secure');
                });
            }
            // --- Attach Horizontal Slot Separation Logic ---
            if (def.isDuplexSlot) {
                // Cuts the text container into two stacked horizontal rows
                newNode.innerHTML = `
                    <div class="slot-top">${targetText}</div>
                    <div class="slot-bottom">${targetText}</div>
                `;
                newNode.addEventListener('click', function() { playAeroClickSound(700, 0.05); });
            }
            if (def.isMultiDuplex) {
                // ~DH-B~one|two|three~ : every | starts another box (two boxes at least)!
                const parts = targetText.split('|').map(function (t) { return t.trim(); });
                if (parts.length < 2) parts.push('');
                newNode.textContent = '';
                parts.forEach(function (t, i) {
                    const box = document.createElement('span');
                    box.className = i < parts.length - 1 ? 'input-left' : 'input-right';
                    box.textContent = t || '\u200B';
                    newNode.appendChild(box);
                });
                break;
            }
            break;
        }
    });
}

// ==========================================
// PART 8: FORMATTING HELP DIALOG PANEL MODAL
// ==========================================
document.addEventListener('DOMContentLoaded', function() {
    const helpBtn = document.getElementById('help-trigger-btn');
    const closeBtn = document.getElementById('dialog-close-btn');
    const confirmBtn = document.getElementById('dialog-confirm-btn');
    const overlay = document.getElementById('aero-modal-overlay');

    function openHelpDialog() {
        playAeroClickSound(750, 0.15); // Glass expansion ping
        if (overlay) overlay.classList.add('active');
    }

    function closeHelpDialog() {
        playAeroClickSound(450, 0.08); // Liquid escape click
        if (overlay) overlay.classList.remove('active');
    }

    // Attach click listeners to UI element nodes safely
    if (helpBtn) helpBtn.addEventListener('click', openHelpDialog);
    if (closeBtn) closeBtn.addEventListener('click', closeHelpDialog);
    if (confirmBtn) confirmBtn.addEventListener('click', closeHelpDialog);

    // Close the dialogue card automatically if a user clicks outside the frame limits
    if (overlay) {
        overlay.addEventListener('click', function(e) {
            if (e.target === overlay) closeHelpDialog();
        });
    }
});

// ==========================================
// PART 9: MANAGEMENT CONTROL CENTER (SETTINGS)
// ==========================================
document.addEventListener('DOMContentLoaded', function() {
    const settingsBtn = document.getElementById('settings-trigger-btn');
    const closeBtn = document.getElementById('settings-close-btn');
    const confirmBtn = document.getElementById('settings-confirm-btn');
    const overlay = document.getElementById('settings-modal-overlay');
    const wipeBtn = document.getElementById('btn-wipe-history');

    function openSettingsWindow() {
        playAeroClickSound(750, 0.15); // Glass expand tone
        if (overlay) overlay.classList.add('active');
    }

    function closeSettingsWindow() {
        playAeroClickSound(450, 0.08); // Liquid toggle close tone
        if (overlay) overlay.classList.remove('active');
    }

    if (settingsBtn) settingsBtn.addEventListener('click', openSettingsWindow);
    if (closeBtn) closeBtn.addEventListener('click', closeSettingsWindow);
    if (confirmBtn) confirmBtn.addEventListener('click', closeSettingsWindow);

    if (overlay) {
        overlay.addEventListener('click', function(e) {
            if (e.target === overlay) closeSettingsWindow();
        });
    }

    // --- WIPE HISTORY ENGINE FUNCTION ---
    if (wipeBtn) {
        wipeBtn.addEventListener('click', function() {
            // Fire deep thud alarm warnings
            playAeroClickSound(250, 0.25);
            
            if (confirm("Are you sure you want to wipe all history? This will clear all pad contents completely.")) {
                // 1. Purge persistent local storage registry indices
                localStorage.removeItem('writedown_save_slot_1');
                localStorage.removeItem('writedown_save_slot_2');
                
                // 2. Clear out volatile table string cache memory parameters
                temporaryTableScratchContent = `<h1>One-Time Table Pad</h1><p>This is a temporary scratch space. Everything typed here will wipe completely clean when you close or refresh the app...</p>`;
                
                // 3. Reset the application interface back to boot configuration states
                isInitialBootSync = true;
                
                // 4. Update display banner states to confirm execution success
                wipeBtn.innerText = "REGISTRY PURGED SUCCESS!";
                setTimeout(() => { wipeBtn.innerText = "WIPE ALL PAD HISTORY"; }, 2000);
                closeSettingsWindow();
            }
        });
    }
});
// ========================================================
// RE-ENGINEERED ARRAYS: PURE STREAM INTERCEPT FILESYSTEM
// ========================================================
const canvasViewport = document.getElementById('wysiwyg-canvas');
const sidebarPanel = document.getElementById('sidebar');
const toggleZoneContainer = document.getElementById('toggle-zone');
const toggleIconGlyph = document.getElementById('toggle-icon');

// Sound feedback system engine helper
function playAeroClickSound(frequency = 600, duration = 0.08) {
    try {
        const context = window.audioCtx || new (window.AudioContext || window.webkitAudioContext)();
        if (!window.audioCtx) window.audioCtx = context;
        const oscillator = context.createOscillator();
        const gainNode = context.createGain();
        oscillator.type = 'sine'; oscillator.frequency.value = frequency;
        gainNode.gain.setValueAtTime(0.04, context.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.001, context.currentTime + duration);
        oscillator.connect(gainNode); gainNode.connect(context.destination);
        oscillator.start(); oscillator.stop(context.currentTime + duration);
    } catch (e) {}
}
// ========================================================
// DOWNLOAD CENTER: multi-format export engine (KD/PDF/DOCX/ODT/TXT/EPUB/Web)
// ========================================================
let isExporting = false; // Add this global flag variable near the top of your script if not already present

// --- Minimal CRC32 (for hand-rolled stored ZIP archives) ---
var kdCrcTable = null;
function kdCrc32(bytes) {
    if (!kdCrcTable) {
        kdCrcTable = new Uint32Array(256);
        for (let n = 0; n < 256; n++) {
            let c = n;
            for (let k = 0; k < 8; k++) c = (c & 1) ? (0xEDB88320 ^ (c >>> 1)) : (c >>> 1);
            kdCrcTable[n] = c >>> 0;
        }
    }
    let crc = 0xFFFFFFFF;
    for (let i = 0; i < bytes.length; i++) crc = kdCrcTable[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);
    return (crc ^ 0xFFFFFFFF) >>> 0;
}

function kdUtf8(str) {
    if (typeof TextEncoder !== 'undefined') return new TextEncoder().encode(str);
    const out = [];
    for (let i = 0; i < str.length; i++) {
        let c = str.charCodeAt(i);
        if (c < 0x80) out.push(c);
        else if (c < 0x800) out.push(0xC0 | (c >> 6), 0x80 | (c & 0x3F));
        else if (c >= 0xD800 && c <= 0xDBFF && i + 1 < str.length) {
            const hi = c, lo = str.charCodeAt(++i);
            const cp = 0x10000 + ((hi - 0xD800) << 10) + (lo - 0xDC00);
            out.push(0xF0 | (cp >> 18), 0x80 | ((cp >> 12) & 0x3F), 0x80 | ((cp >> 6) & 0x3F), 0x80 | (cp & 0x3F));
        } else out.push(0xE0 | (c >> 12), 0x80 | ((c >> 6) & 0x3F), 0x80 | (c & 0x3F));
    }
    return new Uint8Array(out);
}

// --- Stored (uncompressed) ZIP builder: [{ name, data }] -> Uint8Array ---
function kdBuildZip(files) {
    const enc = function (s) { return kdUtf8(s); };
    const chunks = [];
    const central = [];
    let offset = 0;
    const pushU16 = function (arr, v) { arr.push(v & 0xFF, (v >> 8) & 0xFF); };
    const pushU32 = function (arr, v) { arr.push(v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF); };
    files.forEach(function (f) {
        const nameBytes = enc(f.name);
        const dataBytes = (typeof f.data === 'string') ? enc(f.data) : f.data;
        const crc = kdCrc32(dataBytes);
        const local = [0x50, 0x4B, 0x03, 0x04];
        pushU16(local, 20);
        pushU16(local, 0x0800);
        pushU16(local, 0);
        pushU16(local, 0); pushU16(local, 0);
        pushU32(local, crc);
        pushU32(local, dataBytes.length);
        pushU32(local, dataBytes.length);
        pushU16(local, nameBytes.length);
        pushU16(local, 0);
        const localBytes = new Uint8Array([...local, ...nameBytes, ...dataBytes]);
        chunks.push({ bytes: localBytes, offset: offset });
        offset += localBytes.length;
        const cen = [0x50, 0x4B, 0x01, 0x02];
        pushU16(cen, 20); pushU16(cen, 20);
        pushU16(cen, 0x0800); pushU16(cen, 0);
        pushU16(cen, 0); pushU16(cen, 0);
        pushU32(cen, crc);
        pushU32(cen, dataBytes.length);
        pushU32(cen, dataBytes.length);
        pushU16(cen, nameBytes.length);
        pushU16(cen, 0); pushU16(cen, 0); pushU16(cen, 0); pushU16(cen, 0);
        pushU32(cen, 0);
        pushU32(cen, chunks[chunks.length - 1].offset);
        central.push({ bytes: new Uint8Array([...cen, ...nameBytes]) });
    });
    let centralSize = 0;
    central.forEach(function (c) { centralSize += c.bytes.length; });
    const centralOffset = offset;
    const end = [0x50, 0x4B, 0x05, 0x06];
    pushU16(end, 0); pushU16(end, 0);
    pushU16(end, files.length); pushU16(end, files.length);
    pushU32(end, centralSize);
    pushU32(end, centralOffset);
    pushU16(end, 0);
    const total = offset + centralSize + end.length;
    const out = new Uint8Array(total);
    let p = 0;
    chunks.forEach(function (c) { out.set(c.bytes, p); p += c.bytes.length; });
    central.forEach(function (c) { out.set(c.bytes, p); p += c.bytes.length; });
    out.set(end, p);
    return out;
}

function kdEscapeXml(s) {
    return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

// Download helper (records the payload for automated checks)!
function kdDownloadBlob(blob, filename) {
    try { window.__lastDownload = { blob: blob, filename: filename }; } catch (e) {}
    try {
        const blobUrl = URL.createObjectURL(blob);
        const phantomAnchorLink = document.createElement('a');
        phantomAnchorLink.href = blobUrl;
        phantomAnchorLink.download = filename;
        phantomAnchorLink.style.display = 'none';
        document.body.appendChild(phantomAnchorLink);
        phantomAnchorLink.click();
        setTimeout(() => {
            document.body.removeChild(phantomAnchorLink);
            URL.revokeObjectURL(blobUrl);
        }, 100);
        return true;
    } catch (e) {
        return false;
    }
}

function kdExportBaseName() {
    try {
        const head = canvasViewport.querySelector('h1, h2, h3');
        const raw = head ? head.textContent.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '') : '';
        if (raw) return raw.substring(0, 40);
    } catch (e) {}
    return 'writeout';
}

// Structured blocks: [{ style, runs: [{ text, bold, italic, underline }] }]
function kdCanvasBlocks(html) {
    const tmp = document.createElement('div');
    tmp.innerHTML = html || '';
    const blocks = [];
    const walkRuns = function (node, fmt, runs) {
        if (node.nodeType === 3) {
            if (node.nodeValue) runs.push({ text: node.nodeValue, bold: fmt.bold, italic: fmt.italic, underline: fmt.underline });
            return;
        }
        if (node.nodeType !== 1) return;
        const tag = node.tagName;
        const f2 = {
            bold: fmt.bold || tag === 'B' || tag === 'STRONG',
            italic: fmt.italic || tag === 'I' || tag === 'EM',
            underline: fmt.underline || tag === 'U'
        };
        if (tag === 'BR') { runs.push({ text: '\n', bold: f2.bold, italic: f2.italic, underline: f2.underline }); return; }
        Array.from(node.childNodes).forEach(function (c) { walkRuns(c, f2, runs); });
    };
    Array.from(tmp.childNodes).forEach(function (kid) {
        if (kid.nodeType === 3) {
            if (kid.nodeValue.trim()) blocks.push({ style: 'p', runs: [{ text: kid.nodeValue, bold: false, italic: false, underline: false }] });
            return;
        }
        if (kid.nodeType !== 1) return;
        const tag = kid.tagName;
        if (tag === 'UL' || tag === 'OL') {
            Array.from(kid.children).forEach(function (li) {
                const runs = [];
                walkRuns(li, { bold: false, italic: false, underline: false }, runs);
                blocks.push({ style: 'li', runs: runs });
            });
            return;
        }
        let style = 'p';
        if (tag === 'H1') style = 'h1';
        else if (tag === 'H2') style = 'h2';
        else if (tag === 'H3') style = 'h3';
        else if (tag === 'BLOCKQUOTE') style = 'quote';
        else if (tag === 'LI') style = 'li';
        const runs = [];
        walkRuns(kid, { bold: false, italic: false, underline: false }, runs);
        blocks.push({ style: style, runs: runs });
    });
    return blocks;
}

// Plain headers: headers keep only a size and a weight. Saved in .kd files as {{plainheaders=true}} and in the page style (body.kd-plain-headers).
var KD_PLAIN_KEY = 'writeout_plain_headers';
var kdPlainHeaders = false;
try { kdPlainHeaders = localStorage.getItem(KD_PLAIN_KEY) === '1'; } catch (e) {}
function kdApplyPlainHeaders(on, remember) {
    kdPlainHeaders = !!on;
    if (document.body) document.body.classList.toggle('kd-plain-headers', kdPlainHeaders);
    if (remember !== false) { try { localStorage.setItem(KD_PLAIN_KEY, kdPlainHeaders ? '1' : '0'); } catch (e) {} }
}
if (document.body) kdApplyPlainHeaders(kdPlainHeaders, false); else document.addEventListener('DOMContentLoaded', function () { kdApplyPlainHeaders(kdPlainHeaders, false); });

// Dark Document: the page itself turns dark ('on'), or dark with a slight tint of the current theme ('tint'). While it is on, Writeout also swaps in
// Dark Keydown (writeout/dark/*.css): the same Keydown styles, with their see-through fades turned white so chips look right on a dark page.
var KD_DARKDOC_KEY = 'writeout_dark_doc';
var kdDarkDoc = 'off';
try { kdDarkDoc = localStorage.getItem(KD_DARKDOC_KEY) || 'off'; } catch (e) {}
if (kdDarkDoc !== 'on' && kdDarkDoc !== 'tint') kdDarkDoc = 'off';
function kdApplyDarkDoc(mode, remember) {
    kdDarkDoc = (mode === 'on' || mode === 'tint') ? mode : 'off';
    const on = kdDarkDoc !== 'off';
    if (document.body) {
        document.body.classList.toggle('kd-dark-doc', on);
        document.body.classList.toggle('kd-dark-tint', kdDarkDoc === 'tint');
    }
    document.querySelectorAll('link[rel="stylesheet"]').forEach(function (l) {
        const href = l.getAttribute('href') || '';
        if (!/^(?:dark\/)?(keydown|poolside-embed|annotate-hl)\.css(?:\?|$)/.test(href)) return;
        if (on && !l.dataset.lightHref) { l.dataset.lightHref = href; l.setAttribute('href', 'dark/' + href); }
        else if (!on && l.dataset.lightHref) { l.setAttribute('href', l.dataset.lightHref); delete l.dataset.lightHref; }
    });
    if (remember !== false) { try { localStorage.setItem(KD_DARKDOC_KEY, kdDarkDoc); } catch (e) {} }
}
if (document.body) kdApplyDarkDoc(kdDarkDoc, false); else document.addEventListener('DOMContentLoaded', function () { kdApplyDarkDoc(kdDarkDoc, false); });

function kdKeydownPayload(html) {
    const currentTimestampString = new Date().toISOString();
    let yamlConfigBlock = "---\n";
    yamlConfigBlock += "app: \"Writeout\"\n";
    yamlConfigBlock += "format: \"keydown-yaml-canvas\"\n";
    yamlConfigBlock += `exported_at: \"${currentTimestampString}\"\n`;
    yamlConfigBlock += `page_size: \"${kdPageSizeId}\"\n`;
    yamlConfigBlock += `page_orientation: \"${kdPageOrient}\"\n`;
    if (kdDocPasswordHash) yamlConfigBlock += `doc_password: \"${kdDocPasswordHash}\"\n`;
    if (kdPlainHeaders) yamlConfigBlock += 'plain_headers: "true"\n';
    yamlConfigBlock += "---\n\n";
    return yamlConfigBlock + html;
}

// The file's settings (app, page size, orientation, password), from the same front matter the old files used!
function kdFileMeta() {
    const meta = {};
    kdKeydownPayload('').split('\n').forEach(function (ln) {
        const m = ln.match(/^([A-Za-z][\w.-]*):\s*(.*)$/);
        if (!m || m[1] === 'format') return;
        let v = m[2].trim();
        try { v = JSON.parse(v); } catch (e) {}
        meta[m[1]] = v;
    });
    return meta;
}

// Every tab's contents (the open tab straight from the page)!
function kdTabsForFile() {
    return kdTabs.map(function (t) {
        return { name: t.name, html: (t.id === kdActiveTabId && canvasViewport) ? canvasViewport.innerHTML : (t.html || '') };
    });
}

// A file written as Keydown text: its tabs and settings come back, formatted again!
const KD_TEXT_FILE = /^\uFEFF?(?:---\r?\n(?:[^\n]*\n)*?format:\s*"keydown-text"|\{\{(?:size|orientation|plainheaders)=)/;
function kdLoadKeydownFile(text) {
    return kdDoc.fromFileText(text, 'Main').then(function (doc) {
        const dm = doc.meta || {};
        kdApplyDocSettings((dm.page_size ? 'page_size: "' + dm.page_size + '"\n' : '') + (dm.page_orientation ? 'page_orientation: "' + dm.page_orientation + '"\n' : '') + (dm.doc_password ? 'doc_password: "' + dm.doc_password + '"\n' : '') + (dm.plain_headers ? 'plain_headers: "true"\n' : ''));
        canvasViewport.innerHTML = kdRestoreTabs(doc.tabs);
        kdHydrateInteractions();
        kdRenderTabs();
        kdRenderOutline();
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    });
}
// The file the Share panel's "Keep a file on this computer" writes and reads: this app's own format (a Keydown text file)
window.radiiFileFormat = { ext: '.kd', mime: 'text/plain', make: function () { return kdDoc.toFileText(kdFileMeta(), kdTabsForFile()); }, load: function (text) { return kdLoadKeydownFile(text); } };

function exportKeydownFile() {
    if (isExporting) return; // Prevent double firing completely!
    isExporting = true;
    setTimeout(() => { isExporting = false; }, 500);

    playAeroClickSound(750, 0.12);
    try {
        const curTab = (typeof kdActiveTab === 'function') ? kdActiveTab() : null;
        if (curTab) curTab.html = canvasViewport.innerHTML;
        if (typeof kdSaveTabs === 'function') kdSaveTabs();
    } catch (e) {}
    // The file is the document as Keydown text: a short front matter, then the text itself (readable anywhere,
    // formatted again when it opens)! Every tab comes along, each after a ::tab{name="..."} line!
    const completePayloadContent = (window.kdDoc && kdDoc.toFileText)
        ? kdDoc.toFileText(kdFileMeta(), kdTabsForFile())
        : kdKeydownPayload(canvasViewport.innerHTML) + kdTabsFence();
    const dataBlobPayload = new Blob([completePayloadContent], { type: 'text/plain;charset=utf-8' });
    kdDownloadBlob(dataBlobPayload, 'canvas_snapshot.kd');
}

function exportTXTFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const text = canvasViewport.innerText || canvasViewport.textContent || '';
    kdDownloadBlob(new Blob([text], { type: 'text/plain;charset=utf-8' }), kdExportBaseName() + '.txt');
}

function exportPDFFile() {
    closeDownloadMenu();
    printWriteoutPage();
}

function exportDOCXFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const bytes = kdBuildDOCX(canvasViewport.innerHTML);
    kdDownloadBlob(new Blob([bytes], { type: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' }), kdExportBaseName() + '.docx');
}

function exportODTFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const bytes = kdBuildODT(canvasViewport.innerHTML);
    kdDownloadBlob(new Blob([bytes], { type: 'application/vnd.oasis.opendocument.text' }), kdExportBaseName() + '.odt');
}

function exportEPUBFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const bytes = kdBuildEPUB(kdExportBaseName(), canvasViewport.innerHTML);
    kdDownloadBlob(new Blob([bytes], { type: 'application/epub+zip' }), kdExportBaseName() + '.epub');
}

function kdImageSVG(html, cssText, w, h) {
    const safeHtml = String(html)
        .replace(/<(br|hr|input|img|link|meta|source|wbr)([^>]*?)>/gi, '<$1$2/>');
    return '<svg xmlns="http://www.w3.org/2000/svg" width="' + w + '" height="' + h + '">' +
        '<foreignObject x="0" y="0" width="100%" height="100%">' +
        '<div xmlns="http://www.w3.org/1999/xhtml" style="width:' + w + 'px;background:#ffffff;">' +
        '<style>' + (cssText || '') + '</style>' +
        safeHtml +
        '</div></foreignObject></svg>';
}

function kdCollectPageCSS() {
    let css = '';
    try {
        Array.from(document.styleSheets || []).forEach(function (sheet) {
            let rules = null;
            try { rules = sheet.cssRules; } catch (e) { rules = null; }
            if (!rules) return;
            Array.from(rules).forEach(function (rule) {
                try { css += rule.cssText + '\n'; } catch (e) {}
            });
        });
    } catch (e) {}
    return css;
}

function kdB64Decode(b64) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    const clean = String(b64).replace(/[^A-Za-z0-9+/=]/g, '');
    const bytes = [];
    for (let i = 0; i < clean.length; i += 4) {
        const a = chars.indexOf(clean[i]);
        const b = chars.indexOf(clean[i + 1]);
        const c = clean[i + 2] === '=' ? 0 : chars.indexOf(clean[i + 2]);
        const d = clean[i + 3] === '=' ? 0 : chars.indexOf(clean[i + 3]);
        const n = (a << 18) | (b << 12) | (c << 6) | d;
        bytes.push((n >> 16) & 0xFF);
        if (clean[i + 2] !== '=') bytes.push((n >> 8) & 0xFF);
        if (clean[i + 3] !== '=') bytes.push(n & 0xFF);
    }
    return new Uint8Array(bytes);
}

function kdDataURLToBlob(dataUrl) {
    const parts = String(dataUrl).split(',');
    return new Blob([kdB64Decode(parts[1] || '')], { type: 'image/jpeg' });
}

// --- True vector SVG export: rect/text/fill tags any vector editor parses!
// (JPEG keeps the foreignObject raster path; SVG gets real geometry!) ---
function kdFlattenColor(css) {
    const s = String(css || '').trim();
    const hexed = s.match(/^#([0-9a-f]{3}|[0-9a-f]{6})$/i);
    if (hexed) {
        let h = hexed[1].toLowerCase();
        if (h.length === 3) h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
        return '#' + h;
    }
    const m = s.match(/^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+)\s*)?\)$/);
    if (!m) return '#ffffff';
    const a = m[4] === undefined ? 1 : parseFloat(m[4]);
    const mix = function (c) { return Math.round(parseInt(c, 10) * a + 255 * (1 - a)); };
    return '#' + ((1 << 24) + (mix(m[1]) << 16) + (mix(m[2]) << 8) + mix(m[3])).toString(16).slice(1);
}

function kdVectorFont(el) {
    const f = { family: 'sans-serif', size: 16, weight: 'normal', style: 'normal', deco: '', fill: '#000000' };
    try {
        const cs = window.getComputedStyle(el);
        if (cs.fontFamily) f.family = cs.fontFamily.split(',')[0].replace(/['"]/g, '').trim() || f.family;
        if (cs.fontSize) {
            const px = parseFloat(cs.fontSize);
            if (!isNaN(px) && px > 0) f.size = px;
        }
        const wNum = parseInt(cs.fontWeight, 10);
        f.weight = !isNaN(wNum) ? (wNum >= 600 ? 'bold' : 'normal') : (cs.fontWeight || 'normal');
        if (cs.fontStyle && cs.fontStyle !== 'normal') f.style = cs.fontStyle;
        const td = ((cs.textDecorationLine || cs.textDecoration) || '').toLowerCase();
        if (td.indexOf('underline') !== -1 && td.indexOf('line-through') !== -1) f.deco = 'underline line-through';
        else if (td.indexOf('underline') !== -1) f.deco = 'underline';
        else if (td.indexOf('line-through') !== -1) f.deco = 'line-through';
        if (cs.color) f.fill = kdFlattenColor(cs.color);
    } catch (e) {}
    return f;
}

function kdVectorMeasure(measCtx, text, f) {
    if (measCtx) {
        try {
            measCtx.font = f.style + ' ' + f.weight + ' ' + f.size + 'px ' + f.family;
            return measCtx.measureText(text).width;
        } catch (e) {}
    }
    return text.length * f.size * 0.6;
}

function kdVectorText(text, f, x, y) {
    let attrs = 'x="' + x.toFixed(1) + '" y="' + y.toFixed(1) + '" fill="' + f.fill + '"';
    attrs += ' font-family="' + kdEscapeXml(f.family) + '" font-size="' + f.size + '"';
    attrs += ' font-weight="' + f.weight + '" font-style="' + f.style + '"';
    if (f.deco) attrs += ' text-decoration="' + f.deco + '"';
    return '<text ' + attrs + '>' + kdEscapeXml(text) + '</text>';
}

var kdGradSeq = 0;
function kdNextGradId() {
    kdGradSeq++;
    return 'kdgrad' + kdGradSeq;
}

// Split on top-level commas (never inside parens)!
function kdSplitTop(s) {
    const parts = [];
    let depth = 0;
    let cur = '';
    for (let i = 0; i < s.length; i++) {
        const ch = s[i];
        if (ch === '(') depth++;
        else if (ch === ')') depth = Math.max(0, depth - 1);
        if (ch === ',' && depth === 0) {
            parts.push(cur);
            cur = '';
        } else {
            cur += ch;
        }
    }
    parts.push(cur);
    return parts;
}

var kdNamedColors = {aliceblue:'#f0f8ff',antiquewhite:'#faebd7',aqua:'#00ffff',aquamarine:'#7fffd4',azure:'#f0ffff',beige:'#f5f5dc',bisque:'#ffe4c4',black:'#000000',blanchedalmond:'#ffebcd',blue:'#0000ff',blueviolet:'#8a2be2',brown:'#a52a2a',burlywood:'#deb887',cadetblue:'#5f9ea0',chartreuse:'#7fff00',chocolate:'#d2691e',coral:'#ff7f50',cornflowerblue:'#6495ed',cornsilk:'#fff8dc',crimson:'#dc143c',cyan:'#00ffff',darkblue:'#00008b',darkcyan:'#008b8b',darkgoldenrod:'#b8860b',darkgray:'#a9a9a9',darkgrey:'#a9a9a9',darkgreen:'#006400',darkkhaki:'#bdb76b',darkmagenta:'#8b008b',darkolivegreen:'#556b2f',darkorange:'#ff8c00',darkorchid:'#9932cc',darkred:'#8b0000',darksalmon:'#e9967a',darkseagreen:'#8fbc8f',darkslateblue:'#483d8b',darkslategray:'#2f4f4f',darkslategrey:'#2f4f4f',darkturquoise:'#00ced1',darkviolet:'#9400d3',deeppink:'#ff1493',deepskyblue:'#00bfff',dimgray:'#696969',dimgrey:'#696969',dodgerblue:'#1e90ff',firebrick:'#b22222',floralwhite:'#fffaf0',forestgreen:'#228b22',fuchsia:'#ff00ff',gainsboro:'#dcdcdc',ghostwhite:'#f8f8ff',gold:'#ffd700',goldenrod:'#daa520',gray:'#808080',grey:'#808080',green:'#008000',greenyellow:'#adff2f',honeydew:'#f0fff0',hotpink:'#ff69b4',indianred:'#cd5c5c',indigo:'#4b0082',ivory:'#fffff0',khaki:'#f0e68c',lavender:'#e6e6fa',lavenderblush:'#fff0f5',lawngreen:'#7cfc00',lemonchiffon:'#fffacd',lightblue:'#add8e6',lightcoral:'#f08080',lightcyan:'#e0ffff',lightgoldenrodyellow:'#fafad2',lightgray:'#d3d3d3',lightgrey:'#d3d3d3',lightgreen:'#90ee90',lightpink:'#ffb6c1',lightsalmon:'#ffa07a',lightseagreen:'#20b2aa',lightskyblue:'#87cefa',lightslategray:'#778899',lightslategrey:'#778899',lightsteelblue:'#b0c4de',lightyellow:'#ffffe0',lime:'#00ff00',limegreen:'#32cd32',linen:'#faf0e6',magenta:'#ff00ff',maroon:'#800000',mediumaquamarine:'#66cdaa',mediumblue:'#0000cd',mediumorchid:'#ba55d3',mediumpurple:'#9370db',mediumseagreen:'#3cb371',mediumslateblue:'#7b68ee',mediumspringgreen:'#00fa9a',mediumturquoise:'#48d1cc',mediumvioletred:'#c71585',midnightblue:'#191970',mintcream:'#f5fffa',mistyrose:'#ffe4e1',moccasin:'#ffe4b5',navajowhite:'#ffdead',navy:'#000080',oldlace:'#fdf5e6',olive:'#808000',olivedrab:'#6b8e23',orange:'#ffa500',orangered:'#ff4500',orchid:'#da70d6',palegoldenrod:'#eee8aa',palegreen:'#98fb98',paleturquoise:'#afeeee',palevioletred:'#db7093',papayawhip:'#ffefd5',peachpuff:'#ffdab9',peru:'#cd853f',pink:'#ffc0cb',plum:'#dda0dd',powderblue:'#b0e0e6',purple:'#800080',rebeccapurple:'#663399',red:'#ff0000',rosybrown:'#bc8f8f',royalblue:'#4169e1',saddlebrown:'#8b4513',salmon:'#fa8072',sandybrown:'#f4a460',seagreen:'#2e8b57',seashell:'#fff5ee',sienna:'#a0522d',silver:'#c0c0c0',skyblue:'#87ceeb',slateblue:'#6a5acd',slategray:'#708090',slategrey:'#708090',snow:'#fffafa',springgreen:'#00ff7f',steelblue:'#4682b4',tan:'#d2b48c',teal:'#008080',thistle:'#d8bfd8',tomato:'#ff6347',turquoise:'#40e0d0',violet:'#ee82ee',wheat:'#f5deb3',white:'#ffffff',whitesmoke:'#f5f5f5',yellow:'#ffff00',yellowgreen:'#9acd32'};

function kdHslToRgb(h, s, l) {
    h = ((parseFloat(h) % 360) + 360) % 360;
    s = Math.min(1, Math.max(0, parseFloat(s) / 100));
    l = Math.min(1, Math.max(0, parseFloat(l) / 100));
    const c = (1 - Math.abs(2 * l - 1)) * s;
    const x = c * (1 - Math.abs(((h / 60) % 2) - 1));
    const m = l - c / 2;
    let r = 0; let gg = 0; let b = 0;
    if (h < 60) { r = c; gg = x; b = 0; }
    else if (h < 120) { r = x; gg = c; b = 0; }
    else if (h < 180) { r = 0; gg = c; b = x; }
    else if (h < 240) { r = 0; gg = x; b = c; }
    else if (h < 300) { r = x; gg = 0; b = c; }
    else { r = c; gg = 0; b = x; }
    return [Math.round((r + m) * 255), Math.round((gg + m) * 255), Math.round((b + m) * 255)];
}

function kdParseColor(token) {
    const s = String(token || '').trim().toLowerCase();
    if (s === 'transparent') return { hex: 'transparent', opacity: 0 };
    if (kdNamedColors[s]) return { hex: kdNamedColors[s], opacity: 1 };
    let m = s.match(/^#([0-9a-f]{3}|[0-9a-f]{4}|[0-9a-f]{6}|[0-9a-f]{8})$/);
    if (m) {
        let h = m[1];
        if (h.length === 3) h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2];
        else if (h.length === 4) h = h[0] + h[0] + h[1] + h[1] + h[2] + h[2] + h[3] + h[3];
        if (h.length === 8) {
            return { hex: '#' + h.substring(0, 6), opacity: Math.round((parseInt(h.substring(6, 8), 16) / 255) * 10000) / 10000 };
        }
        return { hex: '#' + h, opacity: 1 };
    }
    m = s.match(/^hsla?\(\s*(-?[\d.]+)(deg|turn|rad|grad)?\s*[,\s]+\s*(\d+(?:\.\d+)?)%\s*[,\s]+\s*(\d+(?:\.\d+)?)%\s*(?:[,\/\s]+\s*([\d.]+%|[\d.]+)\s*)?\)$/);
    if (m) {
        let hue = parseFloat(m[1]);
        const u = m[2] || 'deg';
        if (u === 'turn') hue = hue * 360;
        else if (u === 'rad') hue = hue * 180 / Math.PI;
        else if (u === 'grad') hue = hue * 0.9;
        const rgb = kdHslToRgb(hue, m[3], m[4]);
        let a = 1;
        if (m[5] !== undefined) a = m[5].indexOf('%') !== -1 ? parseFloat(m[5]) / 100 : parseFloat(m[5]);
        return {
            hex: '#' + ((1 << 24) + (rgb[0] << 16) + (rgb[1] << 8) + rgb[2]).toString(16).slice(1),
            opacity: isNaN(a) ? 1 : a
        };
    }
    m = s.match(/^rgba?\(\s*(\d+(?:\.\d+)?%|[\d.]+)\s*[,\s]+\s*(\d+(?:\.\d+)?%|[\d.]+)\s*[,\s]+\s*(\d+(?:\.\d+)?%|[\d.]+)\s*(?:[,\/\s]+\s*([\d.]+%|[\d.]+)\s*)?\)$/);
    if (!m) return null;
    const chan = function (v) {
        v = String(v);
        if (v.indexOf('%') !== -1) return Math.round(parseFloat(v) * 255 / 100);
        return parseInt(v, 10);
    };
    let a = 1;
    if (m[4] !== undefined) a = String(m[4]).indexOf('%') !== -1 ? parseFloat(m[4]) / 100 : parseFloat(m[4]);
    return {
        hex: '#' + ((1 << 24) + (chan(m[1]) << 16) + (chan(m[2]) << 8) + chan(m[3])).toString(16).slice(1),
        opacity: isNaN(a) ? 1 : a
    };
}

function kdAngleVector(deg) {
    const rad = (parseFloat(deg) * Math.PI) / 180;
    const dx = Math.sin(rad);
    const dy = -Math.cos(rad);
    const r2 = function (v) { return Math.round((v + Number.EPSILON) * 10000) / 10000; };
    return { x1: r2(0.5 - dx / 2), y1: r2(0.5 - dy / 2), x2: r2(0.5 + dx / 2), y2: r2(0.5 + dy / 2) };
}

function kdDirectionVector(dir) {
    const d = String(dir || '').trim().toLowerCase().replace(/\s+/g, ' ');
    const map = {
        'to top': [0.5, 1, 0.5, 0],
        'to bottom': [0.5, 0, 0.5, 1],
        'to left': [1, 0.5, 0, 0.5],
        'to right': [0, 0.5, 1, 0.5],
        'to top left': [1, 1, 0, 0],
        'to top right': [0, 1, 1, 0],
        'to bottom left': [1, 0, 0, 1],
        'to bottom right': [0, 0, 1, 1]
    };
    const v = map[d] || map['to bottom'];
    return { x1: v[0], y1: v[1], x2: v[2], y2: v[3] };
}

function kdNormalizeStops(stops) {
    const out = stops.map(function (s) { return { color: s.color, opacity: s.opacity, offset: s.offset }; });
    if (!out.length) return out;
    if (out[0].offset === null || out[0].offset === undefined) out[0].offset = 0;
    if (out[out.length - 1].offset === null || out[out.length - 1].offset === undefined) {
        out[out.length - 1].offset = 1;
    }
    let runStart = 0;
    for (let i = 1; i < out.length; i++) {
        if (out[i].offset === null || out[i].offset === undefined) continue;
        const from = out[runStart].offset;
        const to = out[i].offset;
        const gap = i - runStart;
        for (let j = 1; j < gap; j++) {
            out[runStart + j].offset = from + ((to - from) * j) / gap;
        }
        runStart = i;
    }
    return out;
}

function kdPosToOffset(pos) {
    pos = String(pos).trim();
    if (pos.indexOf('%') !== -1) return parseFloat(pos) / 100;
    return parseFloat(pos);
}

function kdParseStop(raw) {
    const s = String(raw || '').trim();
    if (!s) return null;
    // Double position: "color 0% 50%" -> hard stop pair!
    let m2 = s.match(/^(.*\S)\s+(-?[\d.]+%|-?[\d.]+)\s+(-?[\d.]+%|-?[\d.]+)$/);
    if (m2 && kdParseColor(m2[1])) {
        const c = kdParseColor(m2[1]);
        return [
            { color: c.hex, opacity: c.opacity, offset: kdPosToOffset(m2[2]) },
            { color: c.hex, opacity: c.opacity, offset: kdPosToOffset(m2[3]) }
        ];
    }
    let colorPart = s;
    let offset = null;
    const m = s.match(/^(.*\S)\s+(-?[\d.]+%|-?[\d.]+)$/);
    if (m && kdParseColor(m[1])) {
        colorPart = m[1];
        offset = kdPosToOffset(m[2]);
    }
    const c = kdParseColor(colorPart);
    if (!c) return null;
    return { color: c.hex, opacity: c.opacity, offset: offset };
}

function kdParseGradient(layer) {
    const s = String(layer || '').trim();
    const m = s.match(/^(?:-webkit-|-moz-)?(repeating-)?(linear|radial)-gradient\s*\((.*)\)$/i);
    if (!m) return null;
    const repeating = !!m[1];
    const kind = m[2].toLowerCase();
    const args = kdSplitTop(m[3]);
    if (!args.length) return null;
    const g = { kind: kind, repeating: repeating, stops: [] };
    let stopArgs = args;
    if (kind === 'linear') {
        const first = (args[0] || '').trim();
        const ang = first.match(/^(-?[\d.]+)(deg|turn|rad|grad)$/i);
        const toDir = first.match(/^to\s+[a-z ]+$/i);
        if (ang || toDir) {
            let degVal = '180';
            if (ang) {
                const n = parseFloat(ang[1]);
                const u = ang[2].toLowerCase();
                degVal = u === 'turn' ? n * 360 : (u === 'rad' ? n * 180 / Math.PI : (u === 'grad' ? n * 0.9 : n));
            }
            const v = ang ? kdAngleVector(degVal) : kdDirectionVector(first);
            g.x1 = v.x1; g.y1 = v.y1; g.x2 = v.x2; g.y2 = v.y2;
            stopArgs = args.slice(1);
        } else {
            g.x1 = 0.5; g.y1 = 0; g.x2 = 0.5; g.y2 = 1;
        }
    } else {
        g.cx = 0.5; g.cy = 0.5; g.r = 0.75;
        const first = (args[0] || '').trim();
        const at = first.match(/^(?:circle|ellipse)?\s*at\s+([^\s,]+)\s+([^\s,]+)/i);
        if (at) {
            const px = function (v, fb) {
                const pm = String(v).match(/^(-?[\d.]+)%$/);
                return pm ? parseFloat(pm[1]) / 100 : fb;
            };
            g.cx = px(at[1], 0.5);
            g.cy = px(at[2], 0.5);
            stopArgs = args.slice(1);
        } else if (/^(circle|ellipse|closest-side|closest-corner|farthest-side|farthest-corner|contain|cover)/i.test(first) && !kdParseColor(first)) {
            stopArgs = args.slice(1);
        }
    }
    stopArgs.forEach(function (raw) {
        const st = kdParseStop(raw);
        if (!st) return;
        if (Array.isArray(st)) st.forEach(function (one) { g.stops.push(one); });
        else g.stops.push(st);
    });
    if (!g.stops.length) return null;
    g.stops = kdNormalizeStops(g.stops);
    g.stops = kdResolveTransparentStops(g.stops);
    return g;
}

// A bare `transparent` keyword carries NO hue! Worse: real browsers hand us the
// COMPUTED value -- `rgba(0, 0, 0, 0)`, transparent BLACK -- so the keyword never
// even reaches us in production! Either form drags the fade through muddy gray,
// so any fully-transparent stop WITHOUT its own hue inherits the nearest
// hue-carrying stop instead! (Explicit hues like rgba(255,0,0,0) keep theirs!)
function kdHueLess(st) {
    if (!st || st.opacity !== 0) return false;
    return st.color === 'transparent' || st.color === '#000000';
}
function kdResolveTransparentStops(stops) {
    return stops.map(function (st, i) {
        if (!kdHueLess(st)) return st;
        let hue = null;
        for (let d = 1; d < stops.length && !hue; d++) {
            const left = stops[i - d];
            if (left && left.color && !kdHueLess(left)) hue = left.color === 'transparent' ? null : left.color;
            if (hue) break;
            const right = stops[i + d];
            if (right && right.color && !kdHueLess(right)) hue = right.color === 'transparent' ? null : right.color;
        }
        return { color: hue || '#000000', opacity: 0, offset: st.offset };
    });
}

function kdGradientDef(g, id) {
    const parts = [];
    if (g.kind === 'radial') {
        parts.push('<radialGradient id="' + id + '" gradientUnits="objectBoundingBox" cx="' + g.cx +
            '" cy="' + g.cy + '" r="' + g.r + '"' + (g.repeating ? ' spreadMethod="repeat"' : '') + '>');
    } else {
        parts.push('<linearGradient id="' + id + '" gradientUnits="objectBoundingBox" x1="' + g.x1 +
            '" y1="' + g.y1 + '" x2="' + g.x2 + '" y2="' + g.y2 + '"' + (g.repeating ? ' spreadMethod="repeat"' : '') + '>');
    }
    g.stops.forEach(function (st) {
        parts.push('<stop offset="' + (+st.offset.toFixed(4)) + '" stop-color="' + st.color + '"' +
            (st.opacity < 1 ? ' stop-opacity="' + (+st.opacity.toFixed(4)) + '"' : '') + '/>');
    });
    parts.push(g.kind === 'radial' ? '</radialGradient>' : '</linearGradient>');
    return parts.join('');
}

// Element background as paint layers, back-to-front (base color last)!
function kdBackgroundFills(cs) {
    const fills = [];
    let layers = [];
    try { layers = kdSplitTop(cs.backgroundImage || ''); } catch (e) { layers = []; }
    for (let i = layers.length - 1; i >= 0; i--) {
        const layer = layers[i].trim();
        if (!layer || layer.toLowerCase() === 'none') continue;
        const g = kdParseGradient(layer);
        if (g) fills.push({ kind: 'gradient', g: g });
    }
    let base = null;
    try { base = kdParseColor(cs.backgroundColor); } catch (e) {}
    if (base && base.hex !== 'transparent' && !(base.opacity === 1 && base.hex === '#ffffff')) {
        fills.push({ kind: 'solid', color: base.hex, opacity: base.opacity });
    }
    return fills;
}

function kdBorderOf(cs) {
    try {
        const w = parseFloat(cs.borderTopWidth);
        const style = (cs.borderTopStyle || '').toLowerCase();
        if (!w || isNaN(w) || style === 'none' || style === 'hidden' || !style) return null;
        let c = kdParseColor(cs.borderTopColor) || { hex: '#000000', opacity: 1 };
        if (c.hex === 'transparent') c = { hex: '#000000', opacity: 0 };
        let dash = '';
        if (style === 'dotted') dash = '2,3';
        else if (style === 'dashed') dash = '8,5';
        return { width: w, color: c.hex, opacity: c.opacity, dash: dash };
    } catch (e) { return null; }
}

function kdCornerRadius(cs) {
    try {
        const direct = parseFloat(cs.borderTopLeftRadius);
        if (!isNaN(direct) && direct > 0) return direct;
        const m = String(cs.borderRadius || '').match(/(-?[\d.]+)px/);
        if (m) {
            const v = parseFloat(m[1]);
            if (!isNaN(v) && v > 0) return v;
        }
    } catch (e) {}
    return 0;
}

// Paint one element's box: stacked fills, stroke on top, rounded corners!
// (Box-shadows stay out: shadow rects only washed the chips out!)
function kdPaintBox(out, defs, el, box, forceBase) {
    let fills = [];
    let border = null;
    let rx = 0;
    try {
        const cs = window.getComputedStyle(el);
        fills = kdBackgroundFills(cs);
        border = kdBorderOf(cs);
        rx = kdCornerRadius(cs);
    } catch (e) {}
    if (!fills.length && !border) {
        if (!forceBase) return;
        fills = [{ kind: 'solid', color: '#ffffff', opacity: 1 }];
    }
    const geom = 'x="' + box.x.toFixed(1) + '" y="' + box.y.toFixed(1) +
        '" width="' + Math.max(0, box.w).toFixed(1) + '" height="' + Math.max(0, box.h).toFixed(1) + '"';
    const rxAttr = rx ? ' rx="' + rx.toFixed(1) + '"' : '';
    fills.forEach(function (f, idx) {
        const top = idx === fills.length - 1;
        let stroke = '';
        if (top && border) {
            stroke = ' stroke="' + border.color + '" stroke-width="' + border.width + '"';
            if (border.opacity < 1) stroke += ' stroke-opacity="' + (+border.opacity.toFixed(4)) + '"';
            if (border.dash) stroke += ' stroke-dasharray="' + border.dash + '"';
        }
        if (f.kind === 'gradient') {
            const id = kdNextGradId();
            defs.push(kdGradientDef(f.g, id));
            out.push('<rect ' + geom + rxAttr + ' fill="url(#' + id + ')"' + stroke + '/>');
        } else {
            let fill = ' fill="' + f.color + '"';
            if (f.opacity < 1) fill += ' fill-opacity="' + (+f.opacity.toFixed(4)) + '"';
            out.push('<rect ' + geom + rxAttr + fill + stroke + '/>');
        }
    });
}

function kdBuildVectorSVG() {
    const W = canvasViewport.scrollWidth || canvasViewport.offsetWidth || 900;
    const H = canvasViewport.scrollHeight || canvasViewport.offsetHeight || 600;
    let measCtx = null;
    try {
        const mc = document.createElement('canvas');
        measCtx = mc.getContext('2d');
    } catch (e) { measCtx = null; }
    const defs = [];
    const body = ['<rect x="0" y="0" width="' + W + '" height="' + H + '" fill="#ffffff"/>'];
    let crect = null;
    try { crect = canvasViewport.getBoundingClientRect(); } catch (e) {}
    const rel = function (r) {
        if (!crect) return { x: r.left, y: r.top, w: r.width, h: r.height };
        return { x: r.left - crect.left, y: r.top - crect.top, w: r.width, h: r.height };
    };
    const boxOf = function (el) {
        try {
            if (typeof el.getBoundingClientRect !== 'function') return null;
            return rel(el.getBoundingClientRect());
        } catch (e) { return null; }
    };
    Array.from(canvasViewport.children).forEach(function (block) {
        if (!block || block.nodeType !== 1) return;
        const bb = boxOf(block);
        if (bb) kdPaintBox(body, defs, block, bb, true);
        // Inline highlights + nested boxes: paint every descendant with its own fill/border!
        let kids = [];
        try { kids = Array.from(block.querySelectorAll('*')); } catch (e) { kids = []; }
        kids.forEach(function (el) {
            const b = boxOf(el);
            if (!b || b.w <= 0 || b.h <= 0) return;
            kdPaintBox(body, defs, el, b, false);
        });
        let estX = bb ? bb.x : 0;
        const estY = bb ? bb.y : 0;
        const texts = [];
        (function walk(node) {
            if (node.nodeType === 3) {
                if (node.nodeValue) texts.push(node);
                return;
            }
            if (node.nodeType !== 1) return;
            Array.from(node.childNodes).forEach(walk);
        })(block);
        texts.forEach(function (tn) {
            const parent = tn.parentElement || block;
            const f = kdVectorFont(parent);
            let boxes = [];
            try {
                const rr = document.createRange();
                rr.selectNode(tn);
                boxes = Array.from(rr.getClientRects());
            } catch (e) { boxes = []; }
            if (boxes.length) {
                boxes.forEach(function (b) {
                    const lb = rel(b);
                    body.push(kdVectorText(tn.nodeValue, f, lb.x, lb.y + lb.h - f.size * 0.2));
                });
            } else {
                const wdt = kdVectorMeasure(measCtx, tn.nodeValue, f);
                body.push(kdVectorText(tn.nodeValue, f, estX, estY + f.size * 0.8));
                estX += wdt;
            }
        });
    });
    const head = '<svg xmlns="http://www.w3.org/2000/svg" width="' + W + '" height="' + H + '">';
    const defStr = defs.length ? '<defs>' + defs.join('') + '</defs>' : '';
    return head + defStr + body.join('') + '</svg>';
}

function kdRenderImage(svgText, w, h, onDone) {
    let img = null;
    try { img = new window.Image(); } catch (e) { onDone(null); return; }
    img.onload = function () {
        try {
            const c = document.createElement('canvas');
            c.width = w;
            c.height = h;
            const ctx = c.getContext('2d');
            if (!ctx) { onDone(null); return; }
            ctx.fillStyle = '#ffffff';
            ctx.fillRect(0, 0, w, h);
            ctx.drawImage(img, 0, 0, w, h);
            onDone(c.toDataURL('image/jpeg', 0.92));
        } catch (e) { onDone(null); }
    };
    img.onerror = function () { onDone(null); };
    try {
        img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svgText);
    } catch (e) { onDone(null); }
}

function exportJPEGFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const w = canvasViewport.scrollWidth || canvasViewport.offsetWidth || 900;
    const h = canvasViewport.scrollHeight || canvasViewport.offsetHeight || 600;
    const svg = kdImageSVG(canvasViewport.innerHTML, kdCollectPageCSS(), w, h);
    const name = kdExportBaseName() + '.jpg';
    kdRenderImage(svg, w, h, function (dataUrl) {
        if (!dataUrl) {
            try { alert('JPEG export needs a browser with image rendering!'); } catch (e) {}
            return;
        }
        kdDownloadBlob(kdDataURLToBlob(dataUrl), name);
    });
}

function exportSVGFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const svg = kdBuildVectorSVG();
    kdDownloadBlob(new Blob([svg], { type: 'image/svg+xml;charset=utf-8' }), kdExportBaseName() + '.svg');
}

function exportWebFile() {
    playAeroClickSound(750, 0.12);
    autoSaveCanvasContent();
    const title = kdExportBaseName();
    const html = canvasViewport.innerHTML;
    const finish = function (cssText) {
        const bytes = kdBuildWeb(title, html, cssText);
        kdDownloadBlob(new Blob([bytes], { type: 'application/zip' }), title + '-web.zip');
    };
    try {
        if (typeof fetch === 'function') {
            Promise.all([
                fetch('keydown.css').then(r => r.ok ? r.text() : '').catch(() => ''),
                fetch('style.css').then(r => r.ok ? r.text() : '').catch(() => '')
            ]).then(parts => finish('/* keydown.css */\n' + parts[0] + '\n/* style.css */\n' + parts[1]))
              .catch(() => finish('/* styles unavailable offline */\n'));
        } else {
            finish('/* styles unavailable offline */\n');
        }
    } catch (e) {
        finish('/* styles unavailable offline */\n');
    }
}

function kdBuildDOCX(html) {
    const blocks = kdCanvasBlocks(html);
    const styleFor = function (s) {
        if (s === 'h1') return 'Heading1';
        if (s === 'h2') return 'Heading2';
        if (s === 'h3') return 'Heading3';
        if (s === 'li') return 'ListParagraph';
        return 'Normal';
    };
    let paras = '';
    blocks.forEach(function (b) {
        let runs = '';
        b.runs.forEach(function (r) {
            let rPr = '';
            if (r.bold || r.italic || r.underline) {
                rPr = '<w:rPr>' + (r.bold ? '<w:b/>' : '') + (r.italic ? '<w:i/>' : '') + (r.underline ? '<w:u w:val="single"/>' : '') + '</w:rPr>';
            }
            runs += '<w:r>' + rPr + '<w:t xml:space="preserve">' + kdEscapeXml(r.text) + '</w:t></w:r>';
        });
        if (!runs) runs = '<w:r><w:t xml:space="preserve"></w:t></w:r>';
        paras += '<w:p><w:pPr><w:pStyle w:val="' + styleFor(b.style) + '"/></w:pPr>' + runs + '</w:p>';
    });
    if (!paras) paras = '<w:p><w:pPr><w:pStyle w:val="Normal"/></w:pPr><w:r><w:t xml:space="preserve"></w:t></w:r></w:p>';
    const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">' +
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
        '<Default Extension="xml" ContentType="application/xml"/>' +
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>' +
        '</Types>';
    const rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">' +
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>' +
        '</Relationships>';
    const doc = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>' +
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>' +
        paras +
        '<w:sectPr><w:pgSz w:w="12240" w:h="15840"/></w:sectPr></w:body></w:document>';
    return kdBuildZip([
        { name: '[Content_Types].xml', data: contentTypes },
        { name: '_rels/.rels', data: rels },
        { name: 'word/document.xml', data: doc }
    ]);
}

function kdBuildODT(html) {
    const blocks = kdCanvasBlocks(html);
    const paraFor = function (b) {
        let inner = '';
        const emitRun = function (r) {
            let t = kdEscapeXml(r.text);
            if (r.italic) t = '<text:span text:style-name="I">' + t + '</text:span>';
            if (r.bold) t = '<text:span text:style-name="B">' + t + '</text:span>';
            if (r.underline) t = '<text:span text:style-name="U">' + t + '</text:span>';
            return t;
        };
        b.runs.forEach(function (r) { inner += emitRun(r); });
        if (!inner) inner = '';
        if (b.style === 'h1') return '<text:h text:outline-level="1">' + inner + '</text:h>';
        if (b.style === 'h2') return '<text:h text:outline-level="2">' + inner + '</text:h>';
        if (b.style === 'h3') return '<text:h text:outline-level="3">' + inner + '</text:h>';
        if (b.style === 'li') return '<text:list><text:list-item><text:p>' + inner + '</text:p></text:list-item></text:list>';
        return '<text:p>' + inner + '</text:p>';
    };
    let body = '';
    blocks.forEach(function (b) { body += paraFor(b); });
    if (!body) body = '<text:p/>';
    const content = '<?xml version="1.0" encoding="UTF-8"?>' +
        '<office:document-content xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" ' +
        'xmlns:text="urn:oasis:names:tc:opendocument:xmlns:text:1.0" ' +
        'xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" ' +
        'xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" office:version="1.2">' +
        '<office:automatic-styles>' +
        '<style:style style:name="B" style:family="text"><style:text-properties fo:font-weight="bold"/></style:style>' +
        '<style:style style:name="I" style:family="text"><style:text-properties fo:font-style="italic"/></style:style>' +
        '<style:style style:name="U" style:family="text"><style:text-properties style:text-underline-style="solid"/></style:style>' +
        '</office:automatic-styles>' +
        '<office:body><office:text>' + body + '</office:text></office:body></office:document-content>';
    const styles = '<?xml version="1.0" encoding="UTF-8"?>' +
        '<office:document-styles xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" office:version="1.2">' +
        '<office:styles></office:styles></office:document-styles>';
    const manifest = '<?xml version="1.0" encoding="UTF-8"?>' +
        '<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0">' +
        '<manifest:file-entry manifest:full-path="/" manifest:media-type="application/vnd.oasis.opendocument.text"/>' +
        '<manifest:file-entry manifest:full-path="content.xml" manifest:media-type="text/xml"/>' +
        '<manifest:file-entry manifest:full-path="styles.xml" manifest:media-type="text/xml"/>' +
        '</manifest:manifest>';
    return kdBuildZip([
        { name: 'mimetype', data: 'application/vnd.oasis.opendocument.text' },
        { name: 'content.xml', data: content },
        { name: 'styles.xml', data: styles },
        { name: 'META-INF/manifest.xml', data: manifest }
    ]);
}

function kdBuildEPUB(title, html) {
    const blocks = kdCanvasBlocks(html);
    const tagFor = function (s) {
        if (s === 'h1') return 'h1';
        if (s === 'h2') return 'h2';
        if (s === 'h3') return 'h3';
        if (s === 'quote') return 'blockquote';
        if (s === 'li') return 'li';
        return 'p';
    };
    let body = '';
    let openList = false;
    blocks.forEach(function (b) {
        const tag = tagFor(b.style);
        if (tag === 'li' && !openList) { body += '<ul>'; openList = true; }
        if (tag !== 'li' && openList) { body += '</ul>'; openList = false; }
        let inner = '';
        b.runs.forEach(function (r) {
            let t = kdEscapeXml(r.text);
            if (r.underline) t = '<u>' + t + '</u>';
            if (r.italic) t = '<em>' + t + '</em>';
            if (r.bold) t = '<strong>' + t + '</strong>';
            inner += t;
        });
        body += '<' + tag + '>' + inner + '</' + tag + '>';
    });
    if (openList) body += '</ul>';
    if (!body) body = '<p></p>';
    const safeTitle = kdEscapeXml(title || 'writeout');
    const chapter = '<?xml version="1.0" encoding="UTF-8"?>\n' +
        '<!DOCTYPE html>\n<html xmlns="http://www.w3.org/1999/xhtml"><head><title>' + safeTitle + '</title>' +
        '<style>body{font-family:sans-serif;line-height:1.6;}blockquote{border-left:3px solid #888;margin:1em 0;padding:.5em 1em;color:#555;}</style>' +
        '</head><body>' + body + '</body></html>';
    const container = '<?xml version="1.0" encoding="UTF-8"?>' +
        '<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">' +
        '<rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>';
    const opf = '<?xml version="1.0" encoding="UTF-8"?>' +
        '<package version="3.0" unique-identifier="wid" xmlns="http://www.idpf.org/2007/opf">' +
        '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">' +
        '<dc:title>' + safeTitle + '</dc:title><dc:language>en</dc:language>' +
        '<dc:identifier id="wid">writeout-export</dc:identifier>' +
        '<meta property="dcterms:modified">2024-01-01T00:00:00Z</meta></metadata>' +
        '<manifest><item id="chapter" href="chapter.xhtml" media-type="application/xhtml+xml"/>' +
        '<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/></manifest>' +
        '<spine><itemref idref="chapter"/></spine></package>';
    const nav = '<?xml version="1.0" encoding="UTF-8"?>\n' +
        '<!DOCTYPE html>\n<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">' +
        '<head><title>Contents</title></head><body><nav epub:type="toc"><ol>' +
        '<li><a href="chapter.xhtml">' + safeTitle + '</a></li></ol></nav></body></html>';
    return kdBuildZip([
        { name: 'mimetype', data: 'application/epub+zip' },
        { name: 'META-INF/container.xml', data: container },
        { name: 'OEBPS/content.opf', data: opf },
        { name: 'OEBPS/nav.xhtml', data: nav },
        { name: 'OEBPS/chapter.xhtml', data: chapter }
    ]);
}

function kdBuildWeb(title, html, cssText) {
    const safeTitle = kdEscapeXml(title || 'writeout');
    const page = '<!DOCTYPE html>\n<html lang="en">\n<head>\n<meta charset="UTF-8" />\n' +
        '<meta name="viewport" content="width=device-width, initial-scale=1.0" />\n' +
        '<title>' + safeTitle + '</title>\n<link rel="stylesheet" href="styles.css" />\n</head>\n' +
        '<body>\n<main class="writeout-export">\n<h1>' + safeTitle + '</h1>\n' +
        '<div id="wysiwyg-canvas">\n' + html + '\n</div>\n</main>\n</body>\n</html>';
    return kdBuildZip([
        { name: 'index.html', data: page },
        { name: 'styles.css', data: cssText || '/* styles unavailable */\n' }
    ]);
}

// --- Download popup menu wiring ---
let downloadMenuWired = false;
function toggleDownloadMenu(e) {
    if (e) e.stopPropagation();
    const menu = document.getElementById('download-menu');
    if (!menu) return;
    const isOpen = menu.style.display !== 'none';
    menu.style.display = isOpen ? 'none' : 'block';
    if (!isOpen && !downloadMenuWired) {
        downloadMenuWired = true;
        document.addEventListener('click', function (ev) {
            const m = document.getElementById('download-menu');
            const b = document.getElementById('download-menu-btn');
            if (!m || m.style.display === 'none') return;
            if (m.contains(ev.target) || (b && b.contains(ev.target))) return;
            m.style.display = 'none';
        });
        document.addEventListener('keydown', function (ev) {
            if (ev.key === 'Escape') closeDownloadMenu();
        });
    }
}

function closeDownloadMenu() {
    const menu = document.getElementById('download-menu');
    if (menu) menu.style.display = 'none';
}

// ==========================================
// INSERT MENU (top format bar!)
// ==========================================
var insertMenuWired = false;

function toggleInsertMenu(e) {
    if (e) e.stopPropagation();
    const menu = document.getElementById('insert-menu-popup');
    if (!menu) return;
    const isOpen = menu.style.display !== 'none';
    menu.style.display = isOpen ? 'none' : 'block';
    if (!isOpen && !insertMenuWired) {
        insertMenuWired = true;
        document.addEventListener('click', function (ev) {
            const m = document.getElementById('insert-menu-popup');
            const b = document.getElementById('insert-menu-btn');
            if (!m || m.style.display === 'none') return;
            if (m.contains(ev.target) || (b && b.contains(ev.target))) return;
            m.style.display = 'none';
        });
        document.addEventListener('keydown', function (ev) {
            if (ev.key === 'Escape') closeInsertMenu();
        });
    }
}

function closeInsertMenu() {
    const menu = document.getElementById('insert-menu-popup');
    if (menu) menu.style.display = 'none';
}

// Drop one node at the caret (ranged selections collapse to the end first)!
// One divider design everywhere (menu + typed share it)!
// The divider styles (::divider{poolside} and friends): Insert > Divider lists them!
const KD_DIVIDER_STYLES = [['aqua', 'Aqua (original)'], ['poolside', 'Poolside'], ['dual', 'Dual'], ['notched', 'Notched'], ['wavy', 'Wavy'], ['dotted', 'Dotted'], ['dashed', 'Dashed'], ['zigzag', 'Zigzag'], ['glow', 'Glow'], ['ruler', 'Ruler'], ['stitched', 'Stitched'], ['bubbles', 'Bubbles'], ['scallop', 'Scallop'], ['neon', 'Neon'], ['arrows', 'Arrows'], ['fade', 'Fade'], ['swallow', 'Swallowtail'], ['triple', 'Triple notch'], ['stepped', 'Stepped'], ['crest', 'Crest'], ['ticket', 'Ticket'], ['gel', 'Gel'], ['glass', 'Glass'], ['rim', 'Rim']];
function kdBuildDivider(style) {
    if (style && style !== 'aqua' && window.kdDoc && typeof window.kdDoc.blockFromLine === 'function') {
        const t = document.createElement('template');
        t.innerHTML = window.kdDoc.blockFromLine('::divider{' + style + '}') || '';
        if (t.content.firstElementChild) return t.content.firstElementChild;
    }
    const div = document.createElement('div');
    div.className = 'aero-liquid-divider';
    div.setAttribute('contenteditable', 'false');
    return div;
}

// A page break: a line of its own in the document, and what comes after it starts on a new page!
function kdBuildPageBreak() {
    const t = document.createElement('template');
    t.innerHTML = (window.kdDoc && kdDoc.blockFromLine) ? (kdDoc.blockFromLine('::pagebreak') || '') : '';
    if (t.content.firstElementChild) return t.content.firstElementChild;
    const div = document.createElement('div');
    div.className = 'kd-pagebreak';
    div.setAttribute('contenteditable', 'false');
    div.innerHTML = '<span>Page break</span>';
    return div;
}
// Puts a page break at the caret, always between two lines of the document (a line is split in two if the caret is inside it),
// leaves the caret on the line after it, and returns that line
function kdInsertPageBreak() {
    if (typeof canvas === 'undefined' || !canvas) return null;
    const node = kdBuildPageBreak();
    const sel = window.getSelection();
    const range = sel.rangeCount && canvas.contains(sel.anchorNode) ? sel.getRangeAt(0) : null;
    const withBr = (el) => { if (el && !el.textContent.replace(/[\u200B\s]/g, '') && !el.querySelector('br, img, svg, input, table, video, audio')) el.appendChild(document.createElement('br')); };
    let top = null, tail = null;
    if (!range) canvas.appendChild(node);
    else {
        if (!sel.isCollapsed) range.collapse(false);
        top = range.startContainer;
        while (top && top.parentNode !== canvas) top = top.parentNode;
        if (!top || top === canvas) range.insertNode(node);          // bare text right in the page: the text node is split
        else if (/^(DIV|P|H1|H2|H3|H4|H5|H6|UL|OL|BLOCKQUOTE)$/.test(top.tagName)) {
            const rest = document.createRange();
            rest.setStart(range.startContainer, range.startOffset);
            rest.setEnd(top, top.childNodes.length);
            tail = top.cloneNode(false);                                   // the rest of the line moves to a copy of it, after the break
            tail.removeAttribute('id');
            tail.appendChild(rest.extractContents());
            canvas.insertBefore(node, top.nextSibling);
            canvas.insertBefore(tail, node.nextSibling);
            withBr(top);
        } else canvas.insertBefore(node, top.nextSibling);         // a table, picture, code box...: the break goes right after it
    }
    let next = node.nextElementSibling;
    if (!next) { next = document.createElement('div'); next.innerHTML = '<br>'; canvas.appendChild(next); }
    else if (next === tail) withBr(tail);
    try {
        const caret = document.createRange();
        caret.setStart(next, 0);
        caret.collapse(true);
        sel.removeAllRanges();
        sel.addRange(caret);
    } catch (e) {}
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    return next;
}

// Takes away the page break the caret is touching (true when there was one)
function kdRemovePageBreakAtCaret(backward) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const r = sel.getRangeAt(0);
    let pb = null;
    if (!r.collapsed) {
        // the break itself is selected (clicked)
        if (r.startContainer === canvas && r.endContainer === canvas && r.endOffset - r.startOffset === 1) {
            const n = canvas.childNodes[r.startOffset];
            if (n && n.classList && n.classList.contains('kd-pagebreak')) pb = n;
        }
    } else {
        let block = r.startContainer;
        while (block && block.parentNode !== canvas) block = block.parentNode;
        if (!block || block === canvas) return false;
        const empty = (range) => !range.cloneContents().textContent.replace(/[\u200B\s]/g, '') && !range.cloneContents().querySelector('img, svg, input, video, audio, table, .kd-math');
        if (backward) {
            const before = document.createRange();
            before.setStart(block, 0);
            before.setEnd(r.startContainer, r.startOffset);
            const prev = block.previousElementSibling;
            if (prev && prev.classList.contains('kd-pagebreak') && empty(before)) pb = prev;
        } else {
            const after = document.createRange();
            after.setStart(r.startContainer, r.startOffset);
            after.setEnd(block, block.childNodes.length);
            const next = block.nextElementSibling;
            if (next && next.classList.contains('kd-pagebreak') && empty(after)) pb = next;
        }
    }
    if (!pb) return false;
    pb.remove();
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    return true;
}

function fmtInsertNodeAtCaret(node) {
    if (typeof canvas === 'undefined' || !canvas || !node) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    try {
        const range = sel.getRangeAt(0);
        if (!sel.isCollapsed) range.collapse(false);
        range.insertNode(node);
        // Splitting leaves empty husks around the insert -- sweep them!
        try {
            const prev = node.previousSibling;
            if (prev && prev.nodeType === 3 && prev.nodeValue === '') prev.remove();
            const next = node.nextSibling;
            if (next && next.nodeType === 3 && next.nodeValue === '') next.remove();
        } catch (e) {}
        const caret = document.createRange();
        caret.setStartAfter(node);
        caret.collapse(true);
        sel.removeAllRanges();
        sel.addRange(caret);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        return true;
    } catch (e) { return false; }
}

function fmtInsertTextAtCaret(text) {
    return fmtInsertNodeAtCaret(document.createTextNode(String(text)));
}

function runInsertKind(kind) {
    closeInsertMenu();
    // a table: the Insert Table dialog (a new one, or one from Imbuer) from radii-table.js!
    if (kind === 'table') { if (window.RadiiTable && typeof canvas !== 'undefined' && canvas) window.RadiiTable.insertIntoEditor(canvas); return; }
    if (typeof canvas === 'undefined' || !canvas) return;
    playAeroClickSound(700, 0.08);
    // Snapshot the range: focusing the canvas may nudge the caret!
    let saved = null;
    try {
        const sel = window.getSelection();
        if (sel.rangeCount && canvas.contains(sel.anchorNode)) saved = sel.getRangeAt(0).cloneRange();
    } catch (e) {}
    try { canvas.focus(); } catch (e) {}
    try {
        if (saved) {
            const sel = window.getSelection();
            sel.removeAllRanges();
            sel.addRange(saved);
        }
    } catch (e) {}
    if (kind === 'timestamp') {
        fmtInsertTextAtCaret(new Date().toLocaleString());
    } else if (kind === 'date') {
        fmtInsertTextAtCaret(new Date().toLocaleDateString());
    } else if (kind === 'pagebreak') {
        kdInsertPageBreak();
    } else if (kind === 'divider' || kind.indexOf('divider:') === 0) {
        // Dividers render at the caret -- or the very end with no selection! (divider:wavy picks a style)
        const dividerStyle = kind.indexOf(':') > 0 ? kind.split(':')[1] : '';
        if (!fmtInsertNodeAtCaret(kdBuildDivider(dividerStyle))) {
            const node = kdBuildDivider(dividerStyle);
            canvas.appendChild(node);
            try {
                const caret = document.createRange();
                caret.setStartAfter(node);
                caret.collapse(true);
                const sel = window.getSelection();
                sel.removeAllRanges();
                sel.addRange(caret);
            } catch (e) {}
            if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        }
    } else if (kind.indexOf('pagenums:') === 0) {
        // pagenums:roman puts a page number marker at the caret: the numbers change from the page it sits on
        const t = document.createElement('template');
        t.innerHTML = (window.kdDoc && kdDoc.blockFromLine) ? (kdDoc.blockFromLine('::pagenumbers{' + kind.slice(9) + '|1}') || '') : '';
        const node = t.content.firstElementChild;
        if (node && !fmtInsertNodeAtCaret(node)) canvas.appendChild(node);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    } else if (kind.indexOf('blank:') === 0) {
        // blank:lines gives an empty practice box with ruled lines (box, dashed, lines, grid, dots)
        const t = document.createElement('template');
        t.innerHTML = (window.kdDoc && kdDoc.blockFromLine) ? (kdDoc.blockFromLine('::blank{' + kind.slice(6) + '|4}') || '') : '';
        const node = t.content.firstElementChild;
        if (node && !fmtInsertNodeAtCaret(node)) canvas.appendChild(node);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    } else if (kind === 'image') {
        const picker = document.getElementById('insert-image-input');
        if (picker) picker.click();
    } else if (kind === 'file') {
        const picker = document.getElementById('insert-file-input');
        if (picker) picker.click();
    } else if (kind === 'link') {
        let url = null;
        try { url = (typeof window.prompt === 'function') ? window.prompt('Link URL:', 'https://') : null; } catch (e) { url = null; }
        if (!url) return;
        if (!/^https?:\/\//i.test(url)) url = 'https://' + url;
        const a = document.createElement('a');
        a.href = url;
        a.textContent = url;
        a.target = '_blank';
        fmtInsertNodeAtCaret(a);
    }
}

function fmtFileSize(bytes) {
    const n = Number(bytes) || 0;
    if (n < 1024) return n + ' B';
    if (n < 1024 * 1024) return (Math.round(n / 102.4) / 10) + ' KB';
    return (Math.round(n / 104857.6) / 10) + ' MB';
}

function fmtFileStem(name) {
    const s = String(name || 'file');
    const m = s.match(/^(.*)(\.[a-z0-9]{1,8})$/i);
    return { stem: m ? (m[1] || s) : s, ext: m ? m[2] : '' };
}

function fmtFileExt(name, type) {
    const m = String(name || '').match(/\.([a-z0-9]{1,8})$/i);
    const ext = m ? m[1].toUpperCase() : '';
    if (ext && type) return ext + ' · ' + type;
    return ext || type || 'file';
}

// Uploaded-file pill (bytes ride along in attributes so reloads keep working)!
function fmtInsertFileChip(name, type, size, dataUrl) {
    if (!dataUrl) return false;
    const chip = document.createElement('span');
    chip.className = 'file-chip';
    chip.setAttribute('spellcheck', 'false');
    chip.setAttribute('contenteditable', 'false');
    chip.setAttribute('data-filename', name || 'file');
    chip.setAttribute('data-filetype', type || '');
    chip.setAttribute('data-filesize', String(size || 0));
    chip.setAttribute('data-filedata', dataUrl);
    const ico = document.createElement('span');
    ico.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="M0 0h24v24H0z" fill="none" /><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>';
    const nm = document.createElement('span');
    nm.className = 'file-chip-name';
    nm.textContent = fmtFileStem(name || 'file').stem;
    chip.appendChild(ico);
    chip.appendChild(nm);
    return fmtInsertNodeAtCaret(chip);
}

var fmtFileChipData = null;

function fmtOpenFileChip(chip, x, y) {
    if (!chip) return false;
    fmtFileChipNode = chip;
    fmtFileChipData = {
        name: chip.getAttribute('data-filename') || 'file',
        type: chip.getAttribute('data-filetype') || '',
        size: parseInt(chip.getAttribute('data-filesize') || '0', 10) || 0,
        dataUrl: chip.getAttribute('data-filedata') || ''
    };
    const popup = document.getElementById('file-chip-popup');
    const nm = document.getElementById('file-chip-name');
    const meta = document.getElementById('file-chip-meta');
    const prev = document.getElementById('file-chip-prev');
    if (!popup || !nm || !meta || !prev) return false;
    nm.textContent = fmtFileStem(fmtFileChipData.name).stem;
    meta.textContent = fmtFileExt(fmtFileChipData.name, fmtFileChipData.type) + ' · ' + fmtFileSize(fmtFileChipData.size);
    prev.innerHTML = '';
    if (/^image\//.test(fmtFileChipData.type) && fmtFileChipData.dataUrl) {
        const thumb = document.createElement('img');
        thumb.src = fmtFileChipData.dataUrl;
        thumb.alt = fmtFileChipData.name;
        prev.appendChild(thumb);
    } else {
        prev.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path d="M0 0h24v24H0z" fill="none" /><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" /></svg>';
    }
    popup.hidden = false;
    try {
        const vw = window.innerWidth || 1024;
        const vh = window.innerHeight || 768;
        popup.style.left = Math.max(8, Math.min(typeof x === 'number' ? x : 100, vw - 250)) + 'px';
        popup.style.top = Math.max(8, Math.min(typeof y === 'number' ? y : 100, vh - 160)) + 'px';
    } catch (e) {}
    return true;
}

var fmtFileChipNode = null;

function fmtShowFileRename() {
    const row = document.getElementById('file-chip-rename');
    const input = document.getElementById('file-chip-rename-input');
    if (!row || !input || !fmtFileChipData) return false;
    input.value = fmtFileStem(fmtFileChipData.name).stem;
    row.hidden = false;
    try { input.focus(); input.select(); } catch (e) {}
    return true;
}

function fmtApplyFileRename() {
    const row = document.getElementById('file-chip-rename');
    const input = document.getElementById('file-chip-rename-input');
    if (!row || !input || !fmtFileChipData) return false;
    const typed = String(input.value || '').trim();
    if (!typed) return false;
    const own = fmtFileStem(typed);
    const keep = fmtFileStem(fmtFileChipData.name);
    const next = own.ext ? typed : typed + keep.ext;
    fmtFileChipData.name = next;
    try {
        if (fmtFileChipNode && fmtFileChipNode.setAttribute) {
            fmtFileChipNode.setAttribute('data-filename', next);
            const label = fmtFileChipNode.querySelector('.file-chip-name');
            if (label) label.textContent = fmtFileStem(next).stem;
        }
    } catch (e) {}
    const title = document.getElementById('file-chip-name');
    if (title) title.textContent = fmtFileStem(next).stem;
    row.hidden = true;
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    return true;
}

function fmtHideFileChip() {
    fmtFileChipData = null;
    fmtFileChipNode = null;
    const row = document.getElementById('file-chip-rename');
    if (row) row.hidden = true;
    const popup = document.getElementById('file-chip-popup');
    if (popup) popup.hidden = true;
}

function fmtFileChipDownload() {
    const d = fmtFileChipData;
    if (!d || !d.dataUrl) return false;
    try {
        const parts = String(d.dataUrl).split(',');
        const mime = (parts[0].match(/data:([^;]+)/) || [])[1] || 'application/octet-stream';
        const bin = atob(parts[1] || '');
        const bytes = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
        const blob = new Blob([bytes], { type: mime });
        if (!window.URL || typeof window.URL.createObjectURL !== 'function') return false;
        const url = window.URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = d.name;
        document.body.appendChild(a);
        a.click();
        setTimeout(function () {
            try { a.remove(); } catch (e) {}
            try { window.URL.revokeObjectURL(url); } catch (e) {}
        }, 100);
        return true;
    } catch (e) { return false; }
}

function fmtWireFileChip() {
    if (fmtWireFileChip._done) return;
    fmtWireFileChip._done = true;
    if (typeof canvas !== 'undefined' && canvas) {
        canvas.addEventListener('click', function (e) {
            const chip = e.target.closest ? e.target.closest('.file-chip') : null;
            if (!chip || !canvas.contains(chip)) return;
            playAeroClickSound(700, 0.1);
            fmtOpenFileChip(chip, e.clientX, e.clientY);
        });
        canvas.addEventListener('mousedown', function (e) {
            const popup = document.getElementById('file-chip-popup');
            if (popup && !popup.hidden && !(e.target.closest && e.target.closest('.file-chip'))) fmtHideFileChip();
        });
    }
    const popup = document.getElementById('file-chip-popup');
    const x = document.getElementById('file-chip-x');
    const rn = document.getElementById('file-chip-rename-btn');
    const ok = document.getElementById('file-chip-rename-ok');
    const ri = document.getElementById('file-chip-rename-input');
    if (rn) rn.addEventListener('click', function () { playAeroClickSound(600, 0.08); fmtShowFileRename(); });
    if (ok) ok.addEventListener('click', function () { playAeroClickSound(600, 0.08); fmtApplyFileRename(); });
    if (ri) ri.addEventListener('keydown', function (e) {
        if (e.key === 'Enter') { e.preventDefault(); fmtApplyFileRename(); }
    });
    const dl = document.getElementById('file-chip-download-btn');
    if (x) x.addEventListener('click', function () { playAeroClickSound(450, 0.08); fmtHideFileChip(); });
    if (dl) dl.addEventListener('click', function () { playAeroClickSound(700, 0.08); fmtFileChipDownload(); });
    document.addEventListener('mousedown', function (e) {
        const pop = document.getElementById('file-chip-popup');
        if (pop && !pop.hidden && !(e.target.closest && e.target.closest('#file-chip-popup')) &&
            !(e.target.closest && e.target.closest('.file-chip'))) fmtHideFileChip();
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') fmtHideFileChip();
    });
}

function fmtInsertImageDataURL(dataUrl, name) {
    if (!dataUrl) return false;
    const holder = document.createElement('span');
    holder.className = 'img-resize';
    const img = document.createElement('img');
    img.src = dataUrl;
    img.alt = name || 'image';
    holder.appendChild(img);
    return fmtInsertNodeAtCaret(holder);
}

function fmtWireInsertMenu() {
    if (fmtWireInsertMenu._done) return;
    fmtWireInsertMenu._done = true;
    const btn = document.getElementById('insert-menu-btn');
    if (btn) btn.addEventListener('click', toggleInsertMenu);
    document.querySelectorAll('#insert-menu-popup .insert-item').forEach(function (item) {
        item.addEventListener('click', function () {
            runInsertKind(item.getAttribute('data-insert'));
        });
    });
    const filePicker = document.getElementById('insert-file-input');
    if (filePicker) filePicker.addEventListener('change', function () {
        if (!filePicker.files || !filePicker.files[0]) return;
        const file = filePicker.files[0];
        try {
            const reader = new FileReader();
            reader.onload = function () {
                fmtInsertFileChip(file.name, file.type, file.size, String(reader.result || ''));
            };
            reader.readAsDataURL(file);
        } catch (e) {}
        try { filePicker.value = ''; } catch (err) {}
    });
    const picker = document.getElementById('insert-image-input');
    if (picker) picker.addEventListener('change', function () {
        if (!picker.files || !picker.files[0]) return;
        const file = picker.files[0];
        try {
            const reader = new FileReader();
            reader.onload = function () {
                fmtInsertImageDataURL(String(reader.result || ''), file.name);
            };
            reader.readAsDataURL(file);
        } catch (e) {}
        try { picker.value = ''; } catch (err) {}
    });
}

function runDownloadFormat(fmt) {
    closeDownloadMenu();
    if (fmt === 'kd') exportKeydownFile();
    else if (fmt === 'pdf') exportPDFFile();
    else if (fmt === 'docx') exportDOCXFile();
    else if (fmt === 'odt') exportODTFile();
    else if (fmt === 'txt') exportTXTFile();
    else if (fmt === 'epub') exportEPUBFile();
    else if (fmt === 'jpeg') exportJPEGFile();
    else if (fmt === 'svg') exportSVGFile();
    else if (fmt === 'web') exportWebFile();
}

document.querySelectorAll('#download-menu .download-item').forEach(function (item) {
    item.addEventListener('click', function (e) {
        e.stopPropagation();
        playAeroClickSound(600, 0.08);
        runDownloadFormat(item.getAttribute('data-fmt'));
    });
});

// Action: Read .kd files, strip out the YAML configurations, and render HTML variables
function importKeydownFile(inputEvent) {
    playAeroClickSound(850, 0.15);
    const fileTarget = inputEvent.target.files[0];
    if (!fileTarget) return;

    const fileReaderInstance = new FileReader();
    fileReaderInstance.onload = function(readEvent) {
        const fullFileStringContent = readEvent.target.result;
        // Files saved as Keydown text (a password asks first, like before)!
        if (window.kdDoc && kdDoc.fromFileText && KD_TEXT_FILE.test(fullFileStringContent)) {
            const front = (fullFileStringContent.match(/^\uFEFF?---\r?\n([\s\S]*?)\r?\n---/) || [])[1] || '';
            const lockHash = (front.match(/doc_password:\s*"([^"]+)"/) || [])[1];
            if (lockHash) {
                kdPendingLock = { hash: lockHash, keydownText: fullFileStringContent };
                kdShowLockDialog();
                return;
            }
            kdLoadKeydownFile(fullFileStringContent);
            return;
        }
        // OpenDB entries are Keydown text: draw them as a document (title, summary, math, links and all)!
        if (window.kdDoc && kdDoc.isKeydownText(fullFileStringContent)) {
            kdDoc.toEditorHtml(fullFileStringContent).then(function (html) {
                kdApplyDocSettings('');
                kdLoadDocContent(html);
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            });
            return;
        }
        
        if (fullFileStringContent.startsWith("---")) {
            const closingGateIndexValue = fullFileStringContent.indexOf("---", 3);
            if (closingGateIndexValue !== -1) {
                const pureContentTextOffset = closingGateIndexValue + 3;
                const frontGate = fullFileStringContent.substring(3, closingGateIndexValue);
                const lockMatch = frontGate.match(/doc_password:\s*"([^"]+)"/);
                const afterText = fullFileStringContent.substring(pureContentTextOffset).trim();
                if (lockMatch && lockMatch[1]) {
                    kdPendingLock = { hash: lockMatch[1], frontGate: frontGate, afterText: afterText };
                    kdShowLockDialog();
                    return;
                }
                kdApplyDocSettings(frontGate);
                kdLoadDocContent(afterText);
                return;
            }
        }
        kdApplyDocSettings('');
        const kdParsedRaw = kdParseTabsFence(fullFileStringContent);
        canvasViewport.innerHTML = kdParsedRaw.tabs ? kdRestoreTabs(kdParsedRaw.tabs) : kdRestoreTabs([{ name: 'Main', html: kdParsedRaw.html }]);
        kdHydrateInteractions();
        kdRenderTabs();
        kdRenderOutline();
    };
    fileReaderInstance.readAsText(fileTarget);
}

// Sidebar toggle lives in PART 3 above — single owner, no double-toggle!

// ========================================================
// RE-ENGINEERED SOVEREIGN MARKDOWN INGESTION (.md IMPORT)
// ========================================================
function importMarkdownFile(inputEvent) {
    playAeroClickSound(850, 0.15);
    const fileTarget = inputEvent.target.files[0];
    if (!fileTarget) return;

    const fileReader = new FileReader();
    fileReader.onload = function(readEvent) {
        const rawMarkdownText = readEvent.target.result;
        
        // Split the markdown raw data string cleanly line-by-line
        let mdLines = rawMarkdownText.split('\n');
        let parsedHTMLOutput = "";
        
        for (let i = 0; i < mdLines.length; i++) {
            let line = mdLines[i].trim();
            if (line === "") continue;

            // --- Block Element Level Parsing Logic ---
            if (line.startsWith('# ')) {
                parsedHTMLOutput += `<h1>${parseMarkdownInlineTokens(line.substring(2))}</h1>`;
            } else if (line.startsWith('## ')) {
                parsedHTMLOutput += `<h2>${parseMarkdownInlineTokens(line.substring(3))}</h2>`;
            } else if (line.startsWith('### ')) {
                parsedHTMLOutput += `<h3>${parseMarkdownInlineTokens(line.substring(4))}</h3>`;
            } else if (line.startsWith('> ')) {
                parsedHTMLOutput += `<blockquote>${parseMarkdownInlineTokens(line.substring(2))}</blockquote>`;
            } else if (line.startsWith('- ') || line.startsWith('* ')) {
                parsedHTMLOutput += `<ul><li>${parseMarkdownInlineTokens(line.substring(2))}</li></ul>`;
            } else {
                parsedHTMLOutput += `<div>${parseMarkdownInlineTokens(line)}</div>`;
            }
        }
        
        // Hydrate your JetBrains Mono canvas cleanly with the converted HTML blocks
        canvasViewport.innerHTML = parsedHTMLOutput;
        kdHydrateInteractions();
        try {
            let mdName = 'Main';
            const mdTitle = rawMarkdownText.split('\n').find(function (l) { return l.trim().startsWith('# '); });
            if (mdTitle) mdName = mdTitle.replace(/^#+\s*/, '').trim().substring(0, 60) || 'Main';
            kdRestoreTabs([{ name: mdName, html: parsedHTMLOutput }]);
        } catch (e) {}
        kdRenderTabs();
        kdRenderOutline();
    };
    fileReader.readAsText(fileTarget);
}

// Helper utility to parse inline markdown typography styles dynamically
function parseMarkdownInlineTokens(textStr) {
    let html = textStr.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    
    // Convert Markdown bold (**text**) -> standard strong html tags
    html = html.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
    
    // Convert Markdown italics (*text*) -> standard emphasis html tags
    html = html.replace(/\*([^*]+)\*/g, '<em>$1</em>');
    
    // Convert Markdown inline code blocks (`code`) -> code layout elements
    html = html.replace(/`([^`]+)`/g, '<code>$1</code>');
    
    return html;
}

// Add these relative token checks inside your local markdown parser utility area
function parseMarkdownInlineTokens(textStr) {
    let html = textStr.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    
    // Convert new structural text block pairs into standard browser tags dynamically
    // Line shortcuts first: # ## ### headings, #### to ###### more headings, #= the mega header, * list items!
    html = html.replace(/^#= (.+)$/gm, '<h1 class="mega-header">$1</h1>');
    html = html.replace(/^###### (.+)$/gm, '<h6 class="header-6">$1</h6>');
    html = html.replace(/^##### (.+)$/gm, '<h5 class="header-5">$1</h5>');
    html = html.replace(/^#### (.+)$/gm, '<h4 class="header-4">$1</h4>');
    html = html.replace(/^### (.+)$/gm, '<h3>$1</h3>');
    html = html.replace(/^## (.+)$/gm, '<h2>$1</h2>');
    html = html.replace(/^# (.+)$/gm, '<h1>$1</h1>');
    html = html.replace(/^\* (.+)$/gm, '<ul><li>$1</li></ul>');
    html = html.replace(/~H1~([^~]+)~H1~/g, '<h1>$1</h1>');
    html = html.replace(/~H2~([^~]+)~H2~/g, '<h2>$1</h2>');
    html = html.replace(/~H3~([^~]+)~H3~/g, '<h3>$1</h3>');
    html = html.replace(/~BQ~([^~]+)~BQ~/g, '<blockquote>$1</blockquote>');
    html = html.replace(/~BUL~([^~]+)~BUL~/g, '<ul><li>$1</li></ul>');

    return html;
}
// ==========================================
// PART 11: DUAL-TOOLBAR MANAGEMENT ENGINE
// ==========================================
document.addEventListener('DOMContentLoaded', function() {
    const selToolbar = document.getElementById('aero-selection-toolbar');
    const blockToolbar = document.getElementById('aero-block-toolbar');
    const canvas = document.getElementById('wysiwyg-canvas');

    if (!canvas || !selToolbar || !blockToolbar) return;

    const pageScroller = canvas.parentElement;
    if (pageScroller && pageScroller.addEventListener) {
        pageScroller.addEventListener('scroll', function () {
            selToolbar.style.display = 'none';
            blockToolbar.style.display = 'none';
        });
    }

    function updateToolbars() {
        const selection = window.getSelection();
        if (!selection.rangeCount || !canvas.contains(selection.anchorNode)) {
            selToolbar.style.display = 'none';
            blockToolbar.style.display = 'none';
            return;
        }

        const range = selection.getRangeAt(0);
        const rect = range.getBoundingClientRect();
        const canvasRect = canvas.getBoundingClientRect();
        const wrapperRect = wrapper.getBoundingClientRect(); // Ensure wrapper is defined in your scope

        const anchorNode = selection.anchorNode;
        const textContent = anchorNode.nodeType === Node.TEXT_NODE ? anchorNode.nodeValue : anchorNode.innerText || "";
        const isEmptyLine = selection.isCollapsed && textContent.trim() === "";

        // 1. Text is selected/highlighted -> Show Selection Toolbar above text
        if (!selection.isCollapsed && selection.toString().trim().length > 0) {
            blockToolbar.style.display = 'none';
            const topPos = rect.top - wrapperRect.top - 50;
            const leftPos = rect.left - wrapperRect.left + (rect.width / 2) - (selToolbar.offsetWidth / 2);

            selToolbar.style.top = `${Math.max(10, topPos)}px`;
            selToolbar.style.left = `${Math.max(10, leftPos)}px`;
            selToolbar.style.display = 'flex';
        } 
        // 2. Cursor is on an empty new line -> hover right above the cursor!
        else if (isEmptyLine) {
            selToolbar.style.display = 'none';
            document.querySelectorAll('.aero-dropdown').forEach(d => d.classList.remove('active'));

            // Zeroed range rect? Measure the caret's own block instead!
            let caretRect = rect;
            if (!caretRect || (caretRect.top === 0 && caretRect.left === 0 && !caretRect.width && !caretRect.height)) {
                try {
                    const aNode = selection.anchorNode;
                    const aEl = aNode && aNode.nodeType === Node.TEXT_NODE ? aNode.parentElement : aNode;
                    const blk = aEl && aEl.closest ? aEl.closest('div, p, li, h1, h2, h3, blockquote, ul') : null;
                    if (blk && typeof blk.getBoundingClientRect === 'function') caretRect = blk.getBoundingClientRect();
                } catch (e) {}
            }
            const tbH = (typeof blockToolbar.offsetHeight === 'number' && blockToolbar.offsetHeight) || 40;
            const tbW = (typeof blockToolbar.offsetWidth === 'number' && blockToolbar.offsetWidth) || 120;
            let topPos, leftPos;
            if (caretRect && (caretRect.top !== 0 || caretRect.left !== 0 || caretRect.width !== 0 || caretRect.height !== 0)) {
                // Beside the empty line (never over the lines above, where it blocked clicks)!
                topPos = caretRect.top - wrapperRect.top + ((caretRect.height || 24) - tbH) / 2;
                leftPos = caretRect.left - wrapperRect.left + 28;
            } else {
                // Last resort: the canvas head -- never the dead corner!
                topPos = canvasRect.top - wrapperRect.top + 10;
                leftPos = canvasRect.left - wrapperRect.left + 10;
            }

            blockToolbar.style.top = `${Math.max(10, topPos)}px`;
            blockToolbar.style.left = `${Math.max(10, Math.min(leftPos, Math.max(10, wrapperRect.width - tbW - 10)))}px`;
            blockToolbar.style.display = 'flex';
        }
        // 3. Actively typing inside text -> Hide both completely
        else {
            selToolbar.style.display = 'none';
            blockToolbar.style.display = 'none';
            document.querySelectorAll('.aero-dropdown').forEach(d => d.classList.remove('active'));
        }
    }

    canvas.addEventListener('mouseup', updateToolbars);
    canvas.addEventListener('keyup', updateToolbars);

    // Update these existing canvas listeners to also trigger your style sync:
    canvas.addEventListener('mouseup', () => {
        updateToolbars();
        syncToolbarWithSelection();
    });
    
    canvas.addEventListener('keyup', () => {
        updateToolbars();
        syncToolbarWithSelection();
    });

    // Close everything when clicking outside
    document.addEventListener('mousedown', function(e) {
        if (!selToolbar.contains(e.target) && !blockToolbar.contains(e.target) && !canvas.contains(e.target)) {
            selToolbar.style.display = 'none';
            blockToolbar.style.display = 'none';
            document.querySelectorAll('.aero-dropdown').forEach(d => d.classList.remove('active'));
        }
    });

    // Dropdown toggles for selection toolbar
    selToolbar.querySelectorAll('.dropdown-toggle').forEach(toggle => {
        toggle.addEventListener('click', function(e) {
            e.stopPropagation();
            const parentDropdown = this.parentElement;
            selToolbar.querySelectorAll('.aero-dropdown').forEach(d => {
                if (d !== parentDropdown) d.classList.remove('active');
            });
            parentDropdown.classList.toggle('active');
        });
    });

    // Handle selection dropdown item clicks across all grid trays
    selToolbar.querySelectorAll('.color-swatch-item, .chip-swatch-item, .effect-swatch-item').forEach(item => {
        item.addEventListener('click', function() {
            playAeroClickSound(750, 0.1);
            const className = this.getAttribute('data-class');
            const selection = window.getSelection();
            if (!selection.rangeCount) return;
            
            const range = selection.getRangeAt(0);
            const selectedText = selection.toString();

            const wrapper = document.createElement('span');
            wrapper.className = className;
            wrapper.innerText = selectedText.length > 0 ? selectedText : 'Highlight';

            range.deleteContents();
            range.insertNode(wrapper);

            selToolbar.querySelectorAll('.aero-dropdown').forEach(d => d.classList.remove('active'));
            selToolbar.style.display = 'none';
            autoSaveCanvasContent();
        });
    });

    // Handle block toolbar format inserts on new lines (Blank elements ready for instant typing)
    blockToolbar.querySelectorAll('.style-bar-btn[data-tag]').forEach(btn => {
        btn.addEventListener('click', function() {
            playAeroClickSound(700, 0.08);
            const tag = this.getAttribute('data-tag');
            
            const selection = window.getSelection();
            if (!selection.rangeCount) return;
            const range = selection.getRangeAt(0);

            let newElement;
            if (tag === '~H1~') {
                newElement = document.createElement('h1');
                newElement.className = 'header-1';
            } else if (tag === '~H2~') {
                newElement = document.createElement('h2');
                newElement.className = 'header-2';
            } else if (tag === '~H3~') {
                newElement = document.createElement('h3');
                newElement.className = 'header-3';
            } else if (tag === '~BQ~') {
                newElement = document.createElement('blockquote');
                newElement.className = 'blockquote-list';
            } else if (tag === '~BUL~') {
                newElement = document.createElement('ul');
                newElement.className = 'bulleted-list';
                const li = document.createElement('li');
                // Insert a zero-width space node to anchor the bullet precisely without placeholder text
                li.appendChild(document.createTextNode('\u200B'));
                newElement.appendChild(li);
            }

            if (newElement) {
                range.insertNode(newElement);
                
                // Snap cursor instantly inside the clean new element
                const targetNode = tag === '~BUL~' ? newElement.querySelector('li') : newElement;
                const newRange = document.createRange();
                newRange.selectNodeContents(targetNode);
                newRange.collapse(true);
                selection.removeAllRanges();
                selection.addRange(newRange);
            }

            blockToolbar.style.display = 'none';
            autoSaveCanvasContent();
        });
    });
});

// Action: Open the Help Deck dialog box
function openHelpDeck() {
    playAeroClickSound(600, 0.1);
    const helpDialog = document.getElementById('help-deck-dialog');
    if (helpDialog) {
        if (typeof helpDialog.showModal === 'function') {
            helpDialog.showModal();
        } else {
            helpDialog.style.display = 'block';
        }
    }
}

// Bind click handler to the Help Deck toolbar button
document.addEventListener('DOMContentLoaded', () => {
    const helpBtn = document.getElementById('help-deck-btn');
    if (helpBtn) {
        helpBtn.addEventListener('click', openHelpDeck);
    }
});

// Action: Apply text formatting toggles (Bold, Italic, Underline, Strikethrough)
// Hand-rolled toggle path first (works everywhere, incl. Windows browsers
// where deprecated execCommand silently fails!), execCommand fallback!
function applyTextFormatting(commandName) {
    playAeroClickSound(600, 0.08);
    const cmd = String(commandName || '').toLowerCase();
    const tagMap = { bold: 'b', italic: 'i', underline: 'u', strikethrough: 's', strikeThrough: 's', strike: 's' };
    if (tagMap[cmd] && typeof fmtApplyBasicStyle === 'function' && fmtApplyBasicStyle(tagMap[cmd])) {
        return;
    }
    try {
        if (typeof document.execCommand === 'function') document.execCommand(commandName, false, null);
    } catch (e) {}
    autoSaveCanvasContent();
}

// Action: Insert interactive applets (Calculator or Sticky Note) into the canvas
function insertApplet(appletType) {
    playAeroClickSound(700, 0.1);
    const selection = window.getSelection();
    if (!selection.rangeCount) return;
    const range = selection.getRangeAt(0);

    let appletContainer = document.createElement('span');
    appletContainer.className = 'aero-applet-box';
    appletContainer.style.cssText = 'display: inline-block; background: linear-gradient(135deg, #f0f8ff, #d2e6fa); border: 1.5px solid #7baed3; border-radius: 8px; padding: 8px 12px; margin: 4px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); vertical-align: middle;';

    if (appletType === 'calculator') {
        appletContainer.innerHTML = `
            <div style="font-size: 11px; font-weight: bold; color: #1a4a75; margin-bottom: 4px;">🧮 Quick Calculator</div>
            <div style="display: flex; gap: 4px;">
                <input type="text" class="calc-input" placeholder="e.g. 5 + 5" style="width: 90px; padding: 2px 4px; border: 1px solid #7baed3; border-radius: 4px; font-size: 12px;" />
                <button class="style-bar-btn" style="padding: 2px 6px; font-size: 11px;" onclick="try { this.previousElementSibling.value = eval(this.previousElementSibling.value); } catch(e) { this.previousElementSibling.value = 'Error'; }">=</button>
            </div>
        `;
    } else if (appletType === 'notes') {
        appletContainer.innerHTML = `
            <div style="font-size: 11px; font-weight: bold; color: #1a4a75; margin-bottom: 4px;">📝 Sticky Note</div>
            <textarea placeholder="Type a quick note..." style="width: 140px; height: 40px; padding: 4px; border: 1px solid #7baed3; border-radius: 4px; font-size: 12px; resize: vertical; font-family: inherit;"></textarea>
        `;
    }

    range.deleteContents();
    range.insertNode(appletContainer);
    
    // Move cursor safely after the applet container
    range.setStartAfter(appletContainer);
    range.collapse(true);
    selection.removeAllRanges();
    selection.addRange(range);
    
    autoSaveCanvasContent();
}
// Wire up the floating selection toolbar buttons
document.querySelectorAll('#aero-selection-toolbar .style-bar-btn').forEach(button => {
    button.addEventListener('click', (e) => {
        const styleType = button.getAttribute('data-style');
        // Only own data-style buttons here; dropdown toggles & swatches are handled elsewhere.
        if (!styleType) return;
        // Stop the click from bubbling to the delegated selectionToolbar handler below,
        // which would fire the same execCommand a second time and toggle the style back off.
        e.stopPropagation();
        playAeroClickSound(600, 0.08);
        
        if (styleType === 'bold') {
            if (typeof fmtApplyBasicStyle === 'function' && fmtApplyBasicStyle('b')) { autoSaveCanvasContent(); return; }
            try { document.execCommand('bold', false, null); } catch (e) {}
        } else if (styleType === 'italic') {
            if (typeof fmtApplyBasicStyle === 'function' && fmtApplyBasicStyle('i')) { autoSaveCanvasContent(); return; }
            try { document.execCommand('italic', false, null); } catch (e) {}
        } else if (styleType === 'underline') {
            if (typeof fmtApplyBasicStyle === 'function' && fmtApplyBasicStyle('u')) { autoSaveCanvasContent(); return; }
            try { document.execCommand('underline', false, null); } catch (e) {}
        } else if (styleType === 'strike') {
            if (typeof fmtApplyBasicStyle === 'function' && fmtApplyBasicStyle('s')) { autoSaveCanvasContent(); return; }
            try { document.execCommand('strikeThrough', false, null); } catch (e) {}
        } else if (styleType === 'code') {
            // Apply inline code wrapping
            const selection = window.getSelection();
            if (selection.rangeCount) {
                const range = selection.getRangeAt(0);
                const codeSpan = document.createElement('code');
                codeSpan.style.cssText = 'background: rgba(0,0,0,0.06); padding: 2px 4px; border-radius: 4px; font-family: monospace;';
                codeSpan.appendChild(range.extractContents());
                range.insertNode(codeSpan);
            }
        }
        autoSaveCanvasContent();
    });
});

// Wire up the block toolbar buttons using your app's native handler
document.querySelectorAll('#aero-block-toolbar .style-bar-btn').forEach(button => {
    button.addEventListener('click', (e) => {
        e.preventDefault();
        playAeroClickSound(600, 0.08);

        const blockTag = button.getAttribute('data-tag');
        const appletType = button.getAttribute('data-applet');

        if (blockTag) {
            insertBlockTag(blockTag); // Passes ::glass, ::gsky, ::foldout right to your app
        } else if (appletType) {
            insertApplet(appletType);
        }
        autoSaveCanvasContent();
    });
});

// Toggle dropdown menus on click
document.querySelectorAll('.aero-dropdown .dropdown-toggle').forEach(toggleBtn => {
    toggleBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        playAeroClickSound(500, 0.05);
        
        // Close all other dropdowns first
        document.querySelectorAll('.aero-dropdown .dropdown-menu').forEach(menu => {
            if (menu !== toggleBtn.nextElementSibling) {
                menu.style.display = 'none';
            }
        });

        // Toggle current dropdown
        const menu = toggleBtn.nextElementSibling;
        if (menu) {
            menu.style.display = menu.style.display === 'flex' ? 'none' : 'flex';
        }
    });
});

// Close dropdowns when clicking outside
window.addEventListener('click', () => {
    document.querySelectorAll('.aero-dropdown .dropdown-menu').forEach(menu => {
        menu.style.display = 'none';
    });
});
document.getElementById('top-format-bar').addEventListener('change', (e) => {
  const action = e.target.getAttribute('data-edit-action');
  if (!action) return;
  
  const value = e.target.value;
  document.execCommand(action, false, value);
});

const selectionToolbar = document.getElementById('aero-selection-toolbar');
const wrapper = document.querySelector('.workspace-viewport-wrapper');

// Show/Position toolbar on text selection
document.addEventListener('mouseup', () => {
    const selection = window.getSelection();
    if (!selection.isCollapsed && canvas.contains(selection.anchorNode)) {
        const range = selection.getRangeAt(0);
        const rangeRect = range.getBoundingClientRect();
        const wrapperRect = wrapper.getBoundingClientRect();

        // Calculate position relative to the workspace wrapper
        const top = rangeRect.top - wrapperRect.top - selectionToolbar.offsetHeight - 10;
        const left = rangeRect.left - wrapperRect.left + (rangeRect.width / 2) - (selectionToolbar.offsetWidth / 2);

        selectionToolbar.style.top = `${Math.max(10, top)}px`;
        selectionToolbar.style.left = `${Math.max(10, left)}px`;
        selectionToolbar.style.display = 'flex';
    } else {
        // Hide toolbar if clicking away
        if (!selectionToolbar.contains(document.activeElement)) {
            selectionToolbar.style.display = 'none';
        }
    }
});

// Handle selection toolbar button clicks (Styles & Gel Orbs)
selectionToolbar.addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;

    const styleAction = btn.getAttribute('data-style');
    const classAction = btn.getAttribute('data-class');

    // data-style buttons (B/I/U/S/code) are already handled by their direct
    // per-button listener above — skip them here to avoid double-toggling.
    if (styleAction) {
        return;
    } else if (classAction) {
        const selection = window.getSelection();
        if (!selection.isCollapsed) {
            const span = document.createElement('span');
            span.className = classAction;
            span.setAttribute('spellcheck', 'false');
            span.textContent = selection.toString();
            
            const range = selection.getRangeAt(0);
            range.deleteContents();
            range.insertNode(span);
        }
    }
});

// Grab your toolbar elements once
const fontSelect = document.getElementById('font-family-select');
const blockSelect = document.getElementById('block-format-select');
const textColorPicker = document.getElementById('text-color-picker');
const highlighterPicker = document.getElementById('highlighter-picker');

// Prevent toolbar clicks from stealing focus away from the canvas selection
selectionToolbar.addEventListener('mousedown', (e) => {
    e.preventDefault(); 
});

// 1. Handle Font Family Dropdown
if (fontSelect) {
    fontSelect.addEventListener('change', (e) => {
        canvas.focus();
        document.execCommand('fontName', false, e.target.value);
    });
}

// 2. Handle Block Formatting Dropdown
if (blockSelect) {
    blockSelect.addEventListener('change', (e) => {
        canvas.focus();
        const bt = String(e.target.value || 'div').toLowerCase();
        const cls = { h1: 'header-1', h2: 'header-2', h3: 'header-3', blockquote: 'blockquote-list' }[bt];
        if (!(window.KdBlockEditor && window.KdBlockEditor.setBlock(bt === 'p' ? 'div' : bt, cls))) document.execCommand('formatBlock', false, `<${e.target.value}>`);
    });
}

// 3. Handle Text Color Picker
if (textColorPicker) {
    textColorPicker.addEventListener('input', (e) => {
        canvas.focus();
        document.execCommand('foreColor', false, e.target.value);
    });
}

// 4. Handle Highlighter / Background Color Picker
if (highlighterPicker) {
    highlighterPicker.addEventListener('input', (e) => {
        canvas.focus();
        document.execCommand('hiliteColor', false, e.target.value);
    });
}

function rgbToHex(rgb) {
    if (!rgb || rgb === 'transparent') return null;
    const match = rgb.match(/^rgba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*([\d.]+))?\)$/);
    if (!match) return null;
    if (match[4] !== undefined && parseFloat(match[4]) === 0) return null;
    return "#" + match.slice(1, 4).map(x => {
        const hex = parseInt(x).toString(16);
        return hex.length === 1 ? "0" + hex : hex;
    }).join('');
}

function syncToolbarWithSelection() {
    const selection = window.getSelection();
    if (!selection.rangeCount) return;

    let node = selection.anchorNode;
    if (!node) return;
    
    // If it's a text node, grab its parent element
    if (node.nodeType === Node.TEXT_NODE) {
        node = node.parentElement;
    }

    // Safety check: ensure node is valid and inside the canvas
    if (!node || !canvas.contains(node)) return;

    const computed = window.getComputedStyle(node);

    // 1. Sync Font Family Dropdown Safely
    const fontSelectEl = document.getElementById('font-family-select');
    if (fontSelectEl && computed.fontFamily) {
        const fontFamily = computed.fontFamily.replace(/['"]+/g, '').toLowerCase();
        for (let option of fontSelectEl.options) {
            if (fontFamily.includes(option.value.toLowerCase())) {
                fontSelectEl.value = option.value;
                break;
            }
        }
    }

    // 2. Sync Block Format Dropdown Safely
    const blockSelectEl = document.getElementById('block-format-select');
    if (blockSelectEl && node.tagName) {
        const tagName = node.tagName.toLowerCase();
        if (['h1', 'h2', 'h3', 'p', 'blockquote', 'pre'].includes(tagName)) {
            blockSelectEl.value = tagName;
        } else {
            blockSelectEl.value = 'p';
        }
    }

    // 3. Sync Text Color Picker Safely
    const textColorPickerEl = document.getElementById('text-color-picker');
    if (textColorPickerEl && computed.color) {
        const hexColor = rgbToHex(computed.color);
        if (hexColor) textColorPickerEl.value = hexColor;
    }

    // 4. Sync Highlighter Color Picker Safely
    const highlighterPickerEl = document.getElementById('highlighter-picker');
    if (highlighterPickerEl && computed.backgroundColor) {
        const hexBg = rgbToHex(computed.backgroundColor);
        if (hexBg) highlighterPickerEl.value = hexBg;
    }
}

// Strip an explicit color so the text inherits its ancestor rule (or theme default)!
function fmtResetColor(prop) {
    if (typeof canvas === 'undefined' || !canvas) return 0;
    const sel = window.getSelection();
    if (!sel.rangeCount || sel.isCollapsed) return 0;
    const range = sel.getRangeAt(0);
    if (!canvas.contains(range.commonAncestorContainer)) return 0;
    const container = range.commonAncestorContainer;
    const root = container.nodeType === Node.TEXT_NODE ? container.parentElement : container;
    const scopeEl = (root && canvas.contains(root)) ? root : canvas;
    const isText = prop === 'foreColor';
    const cssProp = isText ? 'color' : 'background-color';
    const cands = [];
    if (scopeEl.querySelectorAll) Array.from(scopeEl.querySelectorAll('font, span')).reverse().forEach(function (el) { cands.push(el); });
    fmtScopeChain(scopeEl).forEach(function (el) {
        if (el.tagName === 'FONT' || el.tagName === 'SPAN') cands.push(el);
    });
    return fmtEachTouching(scopeEl, range, function () { return cands; }, function (el) {
        let touched = false;
        if (isText && el.tagName === 'FONT' && el.hasAttribute && el.hasAttribute('color')) {
            try { el.removeAttribute('color'); } catch (e) {}
            touched = true;
        }
        if (el.style) {
            let v = '';
            try { v = el.style.getPropertyValue(cssProp) || ''; } catch (e) {}
            if (v) {
                try { el.style.removeProperty(cssProp); } catch (e) {}
                touched = true;
            }
        }
        if (touched) {
            fmtStripBare(el);
            return true;
        }
        return false;
    }, true);
}

// Show each reset button only while the caret sits under an explicit color!
// (Class-ruled chip colors and plain theme text have nothing to reset!)
function fmtUpdateResetButtons() {
    if (typeof canvas === 'undefined' || !canvas) return;
    const textBtn = document.querySelector('#format-text-controls [data-reset-action="foreColor"]');
    const hlBtn = document.querySelector('#format-text-controls [data-reset-action="hiliteColor"]');
    if (!textBtn && !hlBtn) return;
    const sel = window.getSelection();
    let anchorEl = null;
    if (sel.rangeCount) {
        const a = sel.anchorNode;
        if (a && canvas.contains(a)) anchorEl = a.nodeType === Node.TEXT_NODE ? a.parentElement : a;
    }
    const hasExplicit = function (prop, isText) {
        let el = anchorEl;
        while (el && el !== canvas && canvas.contains(el)) {
            if (isText && el.tagName === 'FONT') {
                try { if (el.hasAttribute && el.hasAttribute('color')) return true; } catch (e) {}
            }
            try {
                if (el.style && el.style.getPropertyValue(prop)) return true;
            } catch (e) {}
            el = el.parentElement;
        }
        return false;
    };
    if (textBtn) textBtn.style.display = (anchorEl && hasExplicit('color', true)) ? '' : 'none';
    if (hlBtn) hlBtn.style.display = (anchorEl && hasExplicit('background-color', false)) ? '' : 'none';
}

// Align one selection's blocks (execCommand first, inline style fallback)!
var FMT_ALIGN_CMDS = { left: 'justifyLeft', center: 'justifyCenter', right: 'justifyRight', justify: 'justifyFull' };

function fmtAlignBlocks(align) {
    if (typeof canvas === 'undefined' || !canvas) return;
    const cmd = FMT_ALIGN_CMDS[align];
    if (!cmd) return;
    if (window.KdBlockEditor && window.KdBlockEditor.align(align)) {
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof fmtSyncAlignButtons === 'function') fmtSyncAlignButtons();
        return;
    }
    if (typeof document.execCommand === 'function') {
        try {
            canvas.focus();
            document.execCommand(cmd, false, null);
            if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            fmtSyncAlignButtons();
            return;
        } catch (e) {}
    }
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return;
    const range = sel.getRangeAt(0);
    const blocks = [];
    Array.from(canvas.children).forEach(function (kid) {
        try {
            if (range.intersectsNode(kid)) blocks.push(kid);
        } catch (e) {}
    });
    if (!blocks.length) {
        const node = sel.anchorNode;
        const el = node.nodeType === Node.TEXT_NODE ? node.parentElement : node;
        const block = (el && el.closest) ? fmtAlignScope(el) : null;
        if (block && canvas.contains(block)) blocks.push(block);
    }
    blocks.forEach(function (b) { b.style.textAlign = align; });
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    fmtSyncAlignButtons();
}

// Indent pushes in the first line of the block (text-indent, 2.5rem a step, up to 8 steps), like a Tab in a paragraph:
// the wrapped lines stay at the normal margin, and Keydown at the start of a line keeps working!
// dir is 1 / -1 (or 'in' / 'out' from the mobile toolbar). Outdent at step 0 also strips one old-style leading tab!
function fmtIndentBlocks(dir) {
    if (typeof canvas === 'undefined' || !canvas) return;
    if (typeof dir === 'string') dir = dir === 'in' ? 1 : -1;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return;
    const STEP = 2.5;
    const MAX = 8;
    const range = sel.getRangeAt(0);
    const saved = { a: sel.anchorNode, ao: sel.anchorOffset, f: sel.focusNode, fo: sel.focusOffset };
    const isBlock = function (n) {
        if (n.nodeType !== 1 || n.tagName === 'BR') return false;
        try { return String(window.getComputedStyle(n).display || '') !== 'inline'; } catch (e) { return true; }
    };
    // Text typed straight into the page (no line box yet) gets wrapped into its own line first
    const wrapRun = function (node) {
        let start = node;
        while (start.previousSibling && !isBlock(start.previousSibling) && start.previousSibling.nodeName !== 'BR') start = start.previousSibling;
        const div = document.createElement('div');
        canvas.insertBefore(div, start);
        let n = start;
        while (n && !isBlock(n)) {
            const next = n.nextSibling;
            div.appendChild(n);
            if (n.nodeName === 'BR') break;
            n = next;
        }
        return div;
    };
    const blocks = [];
    const add = function (b) {
        if (/^(UL|OL)$/.test(b.tagName)) {
            // in a list, each picked item indents on its own
            const items = Array.from(b.children).filter(function (li) { try { return range.intersectsNode(li); } catch (e) { return false; } });
            (items.length ? items : [b]).forEach(function (li) { if (blocks.indexOf(li) < 0) blocks.push(li); });
        } else if (blocks.indexOf(b) < 0) blocks.push(b);
    };
    Array.from(canvas.childNodes).forEach(function (kid) {
        let hit = false;
        try { hit = range.intersectsNode(kid); } catch (e) {}
        if (!hit || !kid.parentNode) return;
        if (isBlock(kid)) add(kid);
        else if (kid.nodeType === 3 ? kid.nodeValue.trim() !== '' || kid.contains(saved.a) : kid.nodeName !== 'BR') add(wrapRun(kid));
    });
    if (!blocks.length) {
        const el = saved.a && saved.a.nodeType === 3 ? saved.a.parentElement : saved.a;
        const b = el && el.closest ? el.closest('li, div, p, h1, h2, h3, h4, blockquote') : null;
        if (b && b !== canvas && canvas.contains(b)) blocks.push(b);
    }
    const level = function (b) {
        const m = /^([\d.]+)r?em$/.exec(b.style.textIndent || b.style.marginLeft || '');
        return m ? Math.round(parseFloat(m[1]) / STEP) : 0;
    };
    blocks.forEach(function (b) {
        const was = level(b);
        if (dir < 0 && was === 0) {
            // an old-style indent (a typed tab at the start): take one away
            const walker = document.createTreeWalker(b, NodeFilter.SHOW_TEXT);
            let t = walker.nextNode();
            while (t && t.nodeValue === '') t = walker.nextNode();
            if (t && t.nodeValue.charAt(0) === '\t') {
                t.nodeValue = t.nodeValue.substring(1);
                if (saved.a === t) saved.ao = Math.max(0, saved.ao - 1);
                if (saved.f === t) saved.fo = Math.max(0, saved.fo - 1);
            }
            return;
        }
        const n = Math.max(0, Math.min(MAX, was + (dir > 0 ? 1 : -1)));
        // rem, so a big heading lines up with the text around it
        // only the first line is pushed in, like a Tab in a paragraph (an old block margin becomes a first-line indent)
        b.style.marginLeft = '';
        b.style.textIndent = n ? (n * STEP) + 'rem' : '';
        if (!b.getAttribute('style')) b.removeAttribute('style');
    });
    // put the selection back exactly where it was (wrapping a line can move it)
    try {
        if (saved.a && canvas.contains(saved.a) && saved.f && canvas.contains(saved.f)) sel.setBaseAndExtent(saved.a, saved.ao, saved.f, saved.fo);
    } catch (e) {}
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
}

// Nearest block-level box owns the line's alignment! Never guess tag names
// (closest('div,p,...') is blind to <center>, <section>, table cells, pasted
// markup!) -- ask layout: first non-inline ancestor-or-self wins!
function fmtAlignScope(el) {
    let node = el;
    while (node && typeof canvas !== 'undefined' && canvas && canvas.contains(node)) {
        if (node === canvas) return canvas;
        let disp = '';
        try { disp = String((window.getComputedStyle(node) || {}).display || '').toLowerCase(); } catch (e) {}
        if (disp !== 'inline') return node;
        node = node.parentElement;
    }
    return (typeof canvas !== 'undefined' && canvas) ? canvas : null;
}

function fmtSyncAlignButtons() {
    const bar = document.getElementById('format-text-controls');
    if (!bar) return;
    // Null = cursor is NOT in text: leave the last highlight alone (never lie)!
    // NOTE: the blinking cursor lives at the FOCUS end (anchor == focus collapsed)!
    let align = null;
    try {
        const sel = window.getSelection();
        if (sel.rangeCount) {
            let node = sel.focusNode || sel.anchorNode;
            if (node && typeof canvas !== 'undefined' && canvas && canvas.contains(node)) {
                align = 'left';
                const el = node.nodeType === Node.TEXT_NODE ? node.parentElement : node;
                const scope = (el && el.closest) ? (fmtAlignScope(el) || canvas) : canvas;
                const computed = window.getComputedStyle(scope);
                const t = ((computed && computed.textAlign) || scope.style.textAlign || '').toLowerCase();
                if (t === 'center' || t === '-webkit-center') align = 'center';
                else if (t === 'right' || t === 'end' || t === '-webkit-right') align = 'right';
                else if (t === 'justify') align = 'justify';
            }
        }
    } catch (e) { align = null; }
    if (!align) return;
    bar.querySelectorAll('[data-align]').forEach(function (btn) {
        if (btn.getAttribute('data-align') === align) btn.classList.add('active');
        else btn.classList.remove('active');
    });
}

// ==========================================
// TOP FORMAT BAR & SELECTION SYNC ENGINE
// (Controls live in the Format sidebar now; the bar docks utility buttons!)
// ==========================================
const topFormatBar = document.getElementById('format-text-controls') || document.getElementById('top-format-bar');

var FMT_WEIGHT_STEPS = ['300', '400', '500', '600', '700', '800', '900'];

// Wrap the selection (or park a collapsed caret) in a styled span!
function fmtWrapInline(prop, value) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const range = sel.getRangeAt(0);
    try {
        const span = document.createElement('span');
        span.style.setProperty(prop, value);
        if (range.collapsed) {
            span.appendChild(document.createTextNode(''));
            range.insertNode(span);
            const caret = document.createRange();
            caret.setStart(span.firstChild, 0);
            caret.collapse(true);
            sel.removeAllRanges();
            sel.addRange(caret);
        } else {
            span.appendChild(range.extractContents());
            range.insertNode(span);
            const reselected = document.createRange();
            reselected.selectNodeContents(span);
            sel.removeAllRanges();
            sel.addRange(reselected);
        }
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
        return true;
    } catch (e) { return false; }
}

function fmtApplyWeight(value) {
    let v = String(value || '').trim().toLowerCase();
    if (v === 'normal') v = '400';
    else if (v === 'bold') v = '700';
    if (FMT_WEIGHT_STEPS.indexOf(v) === -1) {
        const n = parseInt(v, 10);
        v = isNaN(n) ? '400' : String(Math.min(900, Math.max(100, Math.round(n / 100) * 100)));
    }
    playAeroClickSound(600, 0.08);
    return fmtWrapInline('font-weight', v);
}

function fmtApplySizePx(value) {
    let px = Math.round(parseFloat(value));
    if (isNaN(px)) return false;
    px = Math.min(200, Math.max(6, px));
    playAeroClickSound(600, 0.08);
    return fmtWrapInline('font-size', px + 'px');
}

// ==========================================
// STYLE PICKER (Add Style + Extension, inside the Style group!)
// ==========================================
var FMT_DEFAULT_STYLES = [
    { label: 'Orb Yellow', cls: 'gel-orb gel-y' },
    { label: 'Orb Red', cls: 'gel-orb gel-r' },
    { label: 'Orb Green', cls: 'gel-orb gel-g' },
    { label: 'Orb Cyan', cls: 'gel-orb gel-c' },
    { label: 'Orb Blue', cls: 'gel-orb gel-b' },
    { label: 'Orb Violet', cls: 'gel-orb gel-v' },
    { label: 'Orb Pink', cls: 'gel-orb gel-p' },
    { label: 'Orb Orange', cls: 'gel-orb gel-o' },
    { label: 'Orb Magenta', cls: 'gel-orb gel-mg' },
    { label: 'Orb Lime', cls: 'gel-orb gel-lm' },
    { label: 'Orb Aqua', cls: 'gel-orb gel-aq' },
    { label: 'Orb Slate', cls: 'gel-orb gel-sl' },
    { label: 'Spark Text', cls: 'spark-text' },
    { label: 'Sparklet', cls: 'sparklet-text' },
    { label: 'Green Flash', cls: 'gel-green-flash' },
    { label: 'Liquid Underline', cls: 'liquid-underline' },
    { label: 'Glossy Border', cls: 'glossy-border-badge' },
    { label: 'Cyber Spark', cls: 'cyber-glow-spark' },
    { label: 'Liquid Glow', cls: 'liquid-text-glow' },
    { label: 'Mirror Block', cls: 'reflected-text-block' },
    { label: 'Embossed Glass', cls: 'embossed-glass-text' },
    { label: 'Wave Text', cls: 'kinetic-wave-text' },
    { label: 'Tag Amber', cls: 'aero-tag-chip tag-chip-a' },
    { label: 'Tag Green', cls: 'aero-tag-chip tag-chip-g' },
    { label: 'Tag Orange', cls: 'aero-tag-chip tag-chip-o' },
    { label: 'Tag Red', cls: 'aero-tag-chip tag-chip-r' },
    { label: 'Tag Purple', cls: 'aero-tag-chip tag-chip-pr' },
    { label: 'Tag Pink', cls: 'aero-tag-chip tag-chip-pk' },
    { label: 'Tag Yellow', cls: 'aero-tag-chip tag-chip-y' },
    { label: 'Tag Slate', cls: 'aero-tag-chip tag-chip-sl' },
    { label: 'Bubble Cyan', cls: 'gel-bubble-chip gel-chip-cyan' },
    { label: 'Bubble Orange', cls: 'gel-bubble-chip gel-chip-orange' },
    { label: 'Bubble Green', cls: 'gel-bubble-chip gel-chip-green' },
    { label: 'Bubble Red', cls: 'gel-bubble-chip gel-chip-red' },
    { label: 'Bubble Purple', cls: 'gel-bubble-chip gel-chip-purple' },
    { label: 'Bubble Pink', cls: 'gel-bubble-chip gel-chip-pink' },
    { label: 'Bubble Yellow', cls: 'gel-bubble-chip gel-chip-yellow' },
    { label: 'Bubble Blue', cls: 'gel-bubble-chip gel-chip-blue' },
    { label: 'Bubble Lime', cls: 'gel-bubble-chip gel-chip-lime' },
    { label: 'Bubble Teal', cls: 'gel-bubble-chip gel-chip-teal' },
    { label: 'Bubble Gold', cls: 'gel-bubble-chip gel-chip-gold' },
    { label: 'Bubble Slate', cls: 'gel-bubble-chip gel-chip-slate' },
    { label: 'Bubble White', cls: 'gel-bubble-chip gel-chip-white' },
    { label: 'Bubble Black', cls: 'gel-bubble-chip gel-chip-black' },
    { label: 'Bubble Fog', cls: 'gel-bubble-chip gel-chip-fog' },
    { label: 'Bubble Turquoise', cls: 'gel-bubble-chip gel-chip-turquoise' },
    { label: 'Mercury Pearl', cls: 'effect-mercury-pearl' },
    { label: 'Prism Refract', cls: 'effect-prism-refract' },
    { label: 'Screen Cavity', cls: 'effect-screen-cavity' },
    { label: 'Sunlight Ray', cls: 'effect-sunlight-ray' },
    { label: 'Abyssal Plate', cls: 'effect-abyssal-plate' },
    { label: 'Metallic Mesh', cls: 'effect-metallic-mesh' },
    { label: 'Fluid Expand', cls: 'effect-fluid-expand' },
    { label: 'Metric Cavity', cls: 'effect-metric-cavity' },
    { label: 'Pearl Orb', cls: 'effect-pearl-orb' },
    { label: 'Lens Flare', cls: 'effect-lens-flare' },
    { label: 'Waterdrop Chip', cls: 'gel-chip-waterdrop' },
    { label: 'Solarflare Chip', cls: 'gel-chip-solarflare' },
    { label: 'Aurorawave Chip', cls: 'gel-chip-aurorawave' },
    { label: 'Glass Stamp', cls: 'applet-glass-stamp' },
    { label: 'Drop Shadow', cls: 'effect-drop-shadow-window' },
    { label: 'Glow Tube', cls: 'effect-glow-tube' },
    { label: 'Hardware Bevel', cls: 'effect-hardware-bevel' },
    { label: 'Screen Segment', cls: 'effect-screen-segment' },
    { label: 'Gel Capsule', cls: 'effect-gel-capsule' },
    { label: 'Fluid Orbit', cls: 'effect-fluid-orbit' },
    { label: 'X-Ray Glass', cls: 'effect-xray-glass' },
    { label: 'Waveform Line', cls: 'effect-waveform-line' },
    { label: 'Plasma Gel', cls: 'effect-plasma-gel' },
    { label: 'Water Bubble', cls: 'effect-water-bubble' },
    { label: 'Glow Tracer', cls: 'effect-glow-tracer' },
    { label: 'Shimmer Title', cls: 'effect-shimmer-title' },
    { label: 'Tinted Lens', cls: 'effect-tinted-lens' },
    { label: 'Audio Loop', cls: 'effect-audio-stream-loop' },
    { label: 'Biogel Capsule', cls: 'effect-biogel-capsule' },
    { label: 'Neon Ribbon', cls: 'effect-neon-ribbon' },
    { label: 'Droplet Amber', cls: 'droplet-amber' },
    { label: 'Droplet Crimson', cls: 'droplet-crimson' },
    { label: 'Droplet Fuchsia', cls: 'droplet-fuchsia' },
    { label: 'Droplet Amethyst', cls: 'droplet-amethyst' },
    { label: 'Droplet Tangerine', cls: 'droplet-tangerine' },
    { label: 'Droplet Slate', cls: 'droplet-slate' },
    { label: 'Plasma Cyan', cls: 'megachip-plasma plasma-cyan' },
    { label: 'Plasma Orange', cls: 'megachip-plasma plasma-orange' },
    { label: 'Plasma Crimson', cls: 'megachip-plasma plasma-crimson' },
    { label: 'Plasma Lime', cls: 'megachip-plasma plasma-lime' },
    { label: 'Bracket Blue', cls: 'megachip-glass-bracket bracket-blue' },
    { label: 'Bracket Amethyst', cls: 'megachip-glass-bracket bracket-amethyst' },
    { label: 'Bracket Fuchsia', cls: 'megachip-glass-bracket bracket-fuchsia' },
    { label: 'Bracket Amber', cls: 'megachip-glass-bracket bracket-amber' },
    { label: 'Badge Sky', cls: 'aero-glass-badge-chip badge-frame-sky' },
    { label: 'Badge Emerald', cls: 'aero-glass-badge-chip badge-frame-emerald' },
    { label: 'Badge Orange', cls: 'aero-glass-badge-chip badge-frame-orange' },
    { label: 'Badge Crimson', cls: 'aero-glass-badge-chip badge-frame-crimson' },
    { label: 'Badge Amethyst', cls: 'aero-glass-badge-chip badge-frame-amethyst' },
    { label: 'Badge Gold', cls: 'aero-glass-badge-chip badge-frame-gold' },
    { label: 'Swayed Sky', cls: 'gel-chip-swayed swayed-sky' },
    { label: 'Swayed Emerald', cls: 'gel-chip-swayed swayed-emerald' },
    { label: 'Swayed Orange', cls: 'gel-chip-swayed swayed-orange' },
    { label: 'Swayed Amethyst', cls: 'gel-chip-swayed swayed-amethyst' },
    { label: 'Pill Sky', cls: 'gel-chip-pill-variant pill-sky' },
    { label: 'Pill Emerald', cls: 'gel-chip-pill-variant pill-emerald' },
    { label: 'Pill Orange', cls: 'gel-chip-pill-variant pill-orange' },
    { label: 'Pill Amethyst', cls: 'gel-chip-pill-variant pill-amethyst' },
    { label: 'Pastel Yellow', cls: 'gel-chip-pastel pastel-yellow' },
    { label: 'Pastel Blue', cls: 'gel-chip-pastel pastel-blue' },
    { label: 'Pastel Green', cls: 'gel-chip-pastel pastel-green' },
    { label: 'Pastel Pink', cls: 'gel-chip-pastel pastel-pink' },
    { label: 'Pastel Purple', cls: 'gel-chip-pastel pastel-purple' },
    { label: 'Pastel Orange', cls: 'gel-chip-pastel pastel-orange' },
    { label: 'Ribbon Tangerine', cls: 'gel-chip-droplet-ribbon droplet-ribbon-tangerine' },
    { label: 'Ribbon Citrus', cls: 'gel-chip-droplet-ribbon droplet-ribbon-citrus' },
    { label: 'Ribbon Emerald', cls: 'gel-chip-droplet-ribbon droplet-ribbon-emerald' },
    { label: 'Ribbon Sapphire', cls: 'gel-chip-droplet-ribbon droplet-ribbon-sapphire' },
    { label: 'Ribbon Amethyst', cls: 'gel-chip-droplet-ribbon droplet-ribbon-amethyst' },
    { label: 'Ribbon Fuchsia', cls: 'gel-chip-droplet-ribbon droplet-ribbon-fuchsia' },
    { label: 'Ribbon Crimson', cls: 'gel-chip-droplet-ribbon droplet-ribbon-crimson' },
    { label: 'Ribbon Slate', cls: 'gel-chip-droplet-ribbon droplet-ribbon-slate' },
    { label: 'Heading 1', cls: 'header-1' },
    { label: 'Heading 2', cls: 'header-2' },
    { label: 'Heading 3', cls: 'header-3' },
    { label: 'Blockquote', cls: 'blockquote-list' },
    { label: 'Bullet List', cls: 'bulleted-list' },
    { label: 'Mega Header', cls: 'mega-header' },
    { label: 'Code Function', cls: 'dev-chip-function' },
    { label: 'Code Variable', cls: 'dev-chip-variable' },
    { label: 'Code String', cls: 'dev-chip-string' },
    { label: 'Radar Sweep', cls: 'av-chip-radar-sweep' },
    { label: 'AV Heading', cls: 'av-chip-heading' },
    { label: 'Altimeter', cls: 'av-chip-altimeter' },
    { label: 'Folder Tab', cls: 'jr-folder-tab' }
];

// Every extension style that EXISTS, live from the Keydown style packs!
function fmtExtensionVariants() {
    const out = [];
    try {
        const M = window.KeydownPacks;
        if (!M || !M.catalog || typeof M.installed !== 'function') return out;
        const installed = M.installed();
        M.catalog.forEach(function (ext) {
            if (ext.category !== 'styles') return;
            const isIn = installed.indexOf(ext.id) !== -1;
            let variants = [];
            if (ext.kind === 'style-pack' && Array.isArray(ext.styles)) variants = ext.styles;
            else if (ext.kind === 'toolbar-style' && ext.toolbarClass) {
                variants = [{ name: ext.name, className: ext.toolbarClass }];
            }
            variants.forEach(function (v) {
                if (v && v.className) {
                    out.push({ label: (v.name || v.className) + ' \u00B7 ' + ext.name, cls: v.className, extId: ext.id, installed: isIn });
                }
            });
        });
    } catch (e) {}
    return out;
}

// One shared apply path (the style packs own it; local fallback if missing)!
// Set when a collapsed insert parks the caret on purpose: rescue must NOT
// yank it back to the old offset (that lands AFTER the fresh style)!
var fmtParkedCaret = false;
function fmtApplyPickerClass(cls) {
    try {
        if (typeof canvas === 'undefined' || !canvas) return false;
        const sel = window.getSelection();
        if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
        // Collapsed caret? Park a fresh styled span, just like the highlight washes!
        if (sel.isCollapsed) {
            try {
                const range = sel.getRangeAt(0);
                const span = document.createElement('span');
                span.className = cls;
                span.setAttribute('spellcheck', 'false');
                span.appendChild(document.createTextNode(''));
                range.insertNode(span);
                const caret = document.createRange();
                caret.setStart(span.firstChild, 0);
                caret.collapse(true);
                sel.removeAllRanges();
                sel.addRange(caret);
                fmtParkedCaret = true;
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
                return true;
            } catch (e) { return false; }
        }
        const M = window.KeydownPacks;
        if (M && typeof M.apply === 'function') { M.apply(cls); return true; }
    } catch (e) {}
    try {
        if (typeof canvas === 'undefined' || !canvas) return false;
        const sel = window.getSelection();
        if (!sel.rangeCount || sel.isCollapsed || !canvas.contains(sel.anchorNode)) return false;
        const range = sel.getRangeAt(0);
        const span = document.createElement('span');
        span.className = cls;
        span.setAttribute('spellcheck', 'false');
        span.appendChild(range.extractContents());
        range.insertNode(span);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        return true;
    } catch (e) { return false; }
}

// ==========================================
// HIGHLIGHTER (25 fresh washes in the Main group!)
// ==========================================
var FMT_HIGHLIGHT_STYLES = [
    { label: 'Marker Yellow', cls: 'hl-1' },
    { label: 'Marker Pink', cls: 'hl-2' },
    { label: 'Marker Green', cls: 'hl-3' },
    { label: 'Marker Blue', cls: 'hl-4' },
    { label: 'Marker Orange', cls: 'hl-5' },
    { label: 'Marker Purple', cls: 'hl-6' },
    { label: 'Marker Teal', cls: 'hl-7' },
    { label: 'Marker Red', cls: 'hl-8' },
    { label: 'Neon Lemon', cls: 'hl-9' },
    { label: 'Neon Magenta', cls: 'hl-10' },
    { label: 'Neon Mint', cls: 'hl-11' },
    { label: 'Neon Cyan', cls: 'hl-12' },
    { label: 'Pastel Lemon', cls: 'hl-13' },
    { label: 'Pastel Rose', cls: 'hl-14' },
    { label: 'Pastel Mint', cls: 'hl-15' },
    { label: 'Pastel Sky', cls: 'hl-16' },
    { label: 'Pastel Peach', cls: 'hl-17' },
    { label: 'Pastel Lilac', cls: 'hl-18' },
    { label: 'Sunset', cls: 'hl-19' },
    { label: 'Ocean', cls: 'hl-20' },
    { label: 'Berry', cls: 'hl-21' },
    { label: 'Citrus', cls: 'hl-22' },
    { label: 'Midnight', cls: 'hl-23' },
    { label: 'Espresso', cls: 'hl-24' },
    { label: 'Slate', cls: 'hl-25' }
];

function fmtApplyHighlight(cls) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const range = sel.getRangeAt(0);
    try {
        const span = document.createElement('span');
        span.className = cls;
        span.setAttribute('spellcheck', 'false');
        if (range.collapsed) {
            span.appendChild(document.createTextNode(''));
            range.insertNode(span);
            const caret = document.createRange();
            caret.setStart(span.firstChild, 0);
            caret.collapse(true);
            sel.removeAllRanges();
            sel.addRange(caret);
        } else {
            span.appendChild(range.extractContents());
            range.insertNode(span);
            const reselected = document.createRange();
            reselected.selectNodeContents(span);
            sel.removeAllRanges();
            sel.addRange(reselected);
        }
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
        return true;
    } catch (e) { return false; }
}

var hlPopupWired = false;

function fmtToggleHighlightPopup() {
    const popup = document.getElementById('hl-popup');
    if (!popup) return;
    popup.hidden = !popup.hidden;
}

function fmtWireHighlighter() {
    if (fmtWireHighlighter._done) return;
    fmtWireHighlighter._done = true;
    const grid = document.getElementById('hl-grid');
    if (grid && !grid.children.length) {
        FMT_HIGHLIGHT_STYLES.forEach(function (item) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'hl-swatch ' + item.cls;
            btn.title = item.label;
            btn.textContent = 'Aa';
            btn.setAttribute('data-hl-class', item.cls);
            grid.appendChild(btn);
        });
    }
    const main = document.getElementById('hl-main-btn');
    if (main) main.addEventListener('click', function () {
        playAeroClickSound(600, 0.08);
        fmtToggleHighlightPopup();
    });
    const chev = document.getElementById('hl-chevron-btn');
    if (chev) chev.addEventListener('click', function () {
        playAeroClickSound(600, 0.08);
        fmtToggleHighlightPopup();
    });
    if (grid) grid.addEventListener('click', function (e) {
        const btn = e.target.closest ? e.target.closest('[data-hl-class]') : null;
        if (!btn) return;
        playAeroClickSound(600, 0.08);
        fmtApplyHighlight(btn.getAttribute('data-hl-class'));
    });
    if (!hlPopupWired) {
        hlPopupWired = true;
        document.addEventListener('click', function (ev) {
            const pop = document.getElementById('hl-popup');
            const m = document.getElementById('hl-main-btn');
            const c = document.getElementById('hl-chevron-btn');
            if (!pop || pop.hidden) return;
            if (pop.contains(ev.target)) return;
            if ((m && m.contains(ev.target)) || (c && c.contains(ev.target))) return;
            pop.hidden = true;
        });
        document.addEventListener('keydown', function (ev) {
            if (ev.key === 'Escape') {
                const pop = document.getElementById('hl-popup');
                if (pop) pop.hidden = true;
            }
        });
    }
}

// ==========================================
// RAINBOW CHIPS (25 non-Keydown chips in the Highlight section!)
// Same split-button + popup architecture as the washes!
// ==========================================
var FMT_CHIP_STYLES = [
    { label: 'Orb Red', cls: 'gel-orb gel-r' },
    { label: 'Orb Orange', cls: 'gel-orb gel-o' },
    { label: 'Orb Yellow', cls: 'gel-orb gel-y' },
    { label: 'Orb Lime', cls: 'gel-orb gel-lm' },
    { label: 'Orb Green', cls: 'gel-orb gel-g' },
    { label: 'Orb Aqua', cls: 'gel-orb gel-aq' },
    { label: 'Orb Cyan', cls: 'gel-orb gel-c' },
    { label: 'Orb Blue', cls: 'gel-orb gel-b' },
    { label: 'Orb Violet', cls: 'gel-orb gel-v' },
    { label: 'Orb Magenta', cls: 'gel-orb gel-mg' },
    { label: 'Orb Pink', cls: 'gel-orb gel-p' },
    { label: 'Orb Slate', cls: 'gel-orb gel-sl' }
];

function fmtApplyChip(cls) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const range = sel.getRangeAt(0);
    try {
        const span = document.createElement('span');
        span.className = cls;
        span.setAttribute('spellcheck', 'false');
        if (range.collapsed) {
            span.appendChild(document.createTextNode(''));
            range.insertNode(span);
            const caret = document.createRange();
            caret.setStart(span.firstChild, 0);
            caret.collapse(true);
            sel.removeAllRanges();
            sel.addRange(caret);
        } else {
            span.appendChild(range.extractContents());
            range.insertNode(span);
            const reselected = document.createRange();
            reselected.selectNodeContents(span);
            sel.removeAllRanges();
            sel.addRange(reselected);
        }
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
        return true;
    } catch (e) { return false; }
}

var chipPopupWired = false;

function fmtToggleChipPopup() {
    const popup = document.getElementById('cp-popup');
    if (!popup) return;
    popup.hidden = !popup.hidden;
}

function fmtWireChips() {
    if (fmtWireChips._done) return;
    fmtWireChips._done = true;
    const grid = document.getElementById('cp-grid');
    if (grid && !grid.children.length) {
        FMT_CHIP_STYLES.forEach(function (item) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'cp-swatch ' + item.cls;
            btn.title = item.label;
            btn.textContent = 'Aa';
            btn.setAttribute('data-chip-class', item.cls);
            grid.appendChild(btn);
        });
    }
    const main = document.getElementById('cp-main-btn');
    if (main) {
        main.addEventListener('mousedown', function (e) { e.preventDefault(); });
        main.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            fmtToggleChipPopup();
        });
    }
    const chev = document.getElementById('cp-chevron-btn');
    if (chev) {
        chev.addEventListener('mousedown', function (e) { e.preventDefault(); });
        chev.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            fmtToggleChipPopup();
        });
    }
    if (grid) {
        grid.addEventListener('mousedown', function (e) {
            if (e.target.closest && e.target.closest('[data-chip-class]')) e.preventDefault();
        });
        grid.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-chip-class]') : null;
            if (!btn) return;
            playAeroClickSound(600, 0.08);
            fmtApplyChip(btn.getAttribute('data-chip-class'));
        });
    }
    if (!chipPopupWired) {
        chipPopupWired = true;
        document.addEventListener('click', function (ev) {
            const pop = document.getElementById('cp-popup');
            const m = document.getElementById('cp-main-btn');
            const c = document.getElementById('cp-chevron-btn');
            if (!pop || pop.hidden) return;
            if (pop.contains(ev.target)) return;
            if ((m && m.contains(ev.target)) || (c && c.contains(ev.target))) return;
            pop.hidden = true;
        });
        document.addEventListener('keydown', function (ev) {
            if (ev.key === 'Escape') {
                const pop = document.getElementById('cp-popup');
                if (pop) pop.hidden = true;
            }
        });
    }
}

// ==========================================
// AQUA CHIPS (25 hand-tuned droplet pills in the Highlight section!)
// Same split-button + popup architecture as the rainbow chips!
// ==========================================
var FMT_AQUA_STYLES = [
    { label: 'Bubble Red', cls: 'gel-bubble-chip gel-chip-red' },
    { label: 'Bubble Orange', cls: 'gel-bubble-chip gel-chip-orange' },
    { label: 'Bubble Yellow', cls: 'gel-bubble-chip gel-chip-yellow' },
    { label: 'Bubble Gold', cls: 'gel-bubble-chip gel-chip-gold' },
    { label: 'Bubble Lime', cls: 'gel-bubble-chip gel-chip-lime' },
    { label: 'Bubble Green', cls: 'gel-bubble-chip gel-chip-green' },
    { label: 'Bubble Teal', cls: 'gel-bubble-chip gel-chip-teal' },
    { label: 'Bubble Turquoise', cls: 'gel-bubble-chip gel-chip-turquoise' },
    { label: 'Bubble Cyan', cls: 'gel-bubble-chip gel-chip-cyan' },
    { label: 'Bubble Blue', cls: 'gel-bubble-chip gel-chip-blue' },
    { label: 'Bubble Purple', cls: 'gel-bubble-chip gel-chip-purple' },
    { label: 'Bubble Pink', cls: 'gel-bubble-chip gel-chip-pink' },
    { label: 'Bubble White', cls: 'gel-bubble-chip gel-chip-white' },
    { label: 'Bubble Fog', cls: 'gel-bubble-chip gel-chip-fog' },
    { label: 'Bubble Slate', cls: 'gel-bubble-chip gel-chip-slate' },
    { label: 'Bubble Black', cls: 'gel-bubble-chip gel-chip-black' }
];

function fmtApplyAqua(cls) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const range = sel.getRangeAt(0);
    try {
        const span = document.createElement('span');
        span.className = cls;
        span.setAttribute('spellcheck', 'false');
        if (range.collapsed) {
            span.appendChild(document.createTextNode(''));
            range.insertNode(span);
            const caret = document.createRange();
            caret.setStart(span.firstChild, 0);
            caret.collapse(true);
            sel.removeAllRanges();
            sel.addRange(caret);
        } else {
            span.appendChild(range.extractContents());
            range.insertNode(span);
            const reselected = document.createRange();
            reselected.selectNodeContents(span);
            sel.removeAllRanges();
            sel.addRange(reselected);
        }
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
        return true;
    } catch (e) { return false; }
}

var aquaPopupWired = false;

function fmtToggleAquaPopup() {
    const popup = document.getElementById('aq-popup');
    if (!popup) return;
    popup.hidden = !popup.hidden;
}

function fmtWireAqua() {
    if (fmtWireAqua._done) return;
    fmtWireAqua._done = true;
    const grid = document.getElementById('aq-grid');
    if (grid && !grid.children.length) {
        FMT_AQUA_STYLES.forEach(function (item) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'aq-swatch ' + item.cls;
            btn.title = item.label;
            btn.textContent = 'Aa';
            btn.setAttribute('data-aqua-class', item.cls);
            grid.appendChild(btn);
        });
    }
    const main = document.getElementById('aq-main-btn');
    if (main) {
        main.addEventListener('mousedown', function (e) { e.preventDefault(); });
        main.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            fmtToggleAquaPopup();
        });
    }
    const chev = document.getElementById('aq-chevron-btn');
    if (chev) {
        chev.addEventListener('mousedown', function (e) { e.preventDefault(); });
        chev.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            fmtToggleAquaPopup();
        });
    }
    if (grid) {
        grid.addEventListener('mousedown', function (e) {
            if (e.target.closest && e.target.closest('[data-aqua-class]')) e.preventDefault();
        });
        grid.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-aqua-class]') : null;
            if (!btn) return;
            playAeroClickSound(600, 0.08);
            fmtApplyAqua(btn.getAttribute('data-aqua-class'));
        });
    }
    if (!aquaPopupWired) {
        aquaPopupWired = true;
        document.addEventListener('click', function (ev) {
            const pop = document.getElementById('aq-popup');
            const m = document.getElementById('aq-main-btn');
            const c = document.getElementById('aq-chevron-btn');
            if (!pop || pop.hidden) return;
            if (pop.contains(ev.target)) return;
            if ((m && m.contains(ev.target)) || (c && c.contains(ev.target))) return;
            pop.hidden = true;
        });
        document.addEventListener('keydown', function (ev) {
            if (ev.key === 'Escape') {
                const pop = document.getElementById('aq-popup');
                if (pop) pop.hidden = true;
            }
        });
    }
}

var FMT_PICKER_VIEW_KEY = 'writeout_picker_view';
var fmtPickerTab = 'default';
var fmtPickerView = 'list';
try {
    const pv = localStorage.getItem(FMT_PICKER_VIEW_KEY);
    if (pv === 'mini' || pv === 'list') fmtPickerView = pv;
} catch (e) {}

function fmtRenderStylePicker() {
    const popup = document.getElementById('style-picker-popup');
    const list = document.getElementById('style-picker-list');
    if (!popup || !list) return;
    const tabs = document.getElementById('style-picker-tabs');
    if (tabs) {
        tabs.querySelectorAll('[data-picker-tab]').forEach(function (btn) {
            if (btn.getAttribute('data-picker-tab') === fmtPickerTab) btn.classList.add('active');
            else btn.classList.remove('active');
        });
    }
    const views = popup.querySelectorAll ? popup.querySelectorAll('[data-picker-view]') : [];
    Array.from(views).forEach(function (btn) {
        if (btn.getAttribute('data-picker-view') === fmtPickerView) btn.classList.add('active');
        else btn.classList.remove('active');
    });
    const isExt = fmtPickerTab === 'ext';
    const mini = fmtPickerView === 'mini';
    const items = isExt ? fmtExtensionVariants() : FMT_DEFAULT_STYLES;
    if (mini) list.classList.add('mini');
    else list.classList.remove('mini');
    list.innerHTML = '';
    if (!items.length) {
        const p = document.createElement('p');
        p.className = 'style-picker-empty';
        p.textContent = isExt ? 'No extension styles installed yet.' : 'No default styles found.';
        list.appendChild(p);
        return;
    }
    items.forEach(function (item) {
        if (mini) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'style-picker-mini';
            btn.title = item.label;
            btn.setAttribute('data-picker-class', item.cls);
            if (item.extId) btn.setAttribute('data-picker-ext', item.extId);
            const sw = document.createElement('span');
            sw.className = item.cls;
            sw.textContent = 'Aa';
            btn.appendChild(sw);
            list.appendChild(btn);
        } else {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'style-picker-item';
            btn.setAttribute('data-picker-class', item.cls);
            if (item.extId) btn.setAttribute('data-picker-ext', item.extId);
            const sw = document.createElement('span');
            sw.className = 'picker-preview ' + item.cls;
            sw.textContent = 'Ab';
            const nm = document.createElement('span');
            nm.className = 'picker-name';
            nm.textContent = item.label + (item.extId && !item.installed ? ' (Get)' : '');
            btn.appendChild(sw);
            btn.appendChild(nm);
            list.appendChild(btn);
        }
    });
}

function fmtOpenStylePicker(kind) {
    fmtPickerTab = (kind === 'ext') ? 'ext' : 'default';
    const popup = document.getElementById('style-picker-popup');
    if (!popup) return;
    popup.removeAttribute('hidden');
    fmtRenderStylePicker();
}

function fmtToggleStylePicker(kind) {
    const popup = document.getElementById('style-picker-popup');
    if (!popup) return;
    const want = (kind === 'ext') ? 'ext' : 'default';
    if (!popup.hasAttribute('hidden') && fmtPickerTab === want) {
        popup.setAttribute('hidden', '');
        return;
    }
    fmtOpenStylePicker(want);
}

function fmtWireStylePicker() {
    const group = document.getElementById('format-group-style');
    if (group && !group._fmtMouseWired) {
        group._fmtMouseWired = true;
        group.addEventListener('mousedown', function (e) {
            if (e.target.closest && e.target.closest('button')) e.preventDefault();
        });
    }
    const add = document.getElementById('style-add-btn');
    if (add && !add._fmtPickerWired) {
        add._fmtPickerWired = true;
        add.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            fmtToggleStylePicker('default');
        });
    }
    const x = document.getElementById('style-picker-x');
    if (x && !x._fmtPickerWired) {
        x._fmtPickerWired = true;
        x.addEventListener('click', function () {
            const popup = document.getElementById('style-picker-popup');
            if (popup) popup.setAttribute('hidden', '');
        });
    }
    const list = document.getElementById('style-picker-list');
    if (list && !list._fmtPickerWired) {
        list._fmtPickerWired = true;
        list.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-picker-class]') : null;
            if (!btn) return;
            playAeroClickSound(600, 0.08);
            const cls = btn.getAttribute('data-picker-class');
            const extId = btn.getAttribute('data-picker-ext');
            try {
                const M = window.KeydownPacks;
                if (extId && M && typeof M.installed === 'function' && typeof M.install === 'function') {
                    if (M.installed().indexOf(extId) === -1) {
                        M.install(extId);
                        fmtRenderStylePicker();
                    }
                }
            } catch (err) {}
            if (typeof fmtRescueSelection === 'function') {
                fmtRescueSelection(function () { fmtApplyPickerClass(cls); });
            } else {
                fmtApplyPickerClass(cls);
            }
        });
    }
    const tabs = document.getElementById('style-picker-tabs');
    if (tabs && !tabs._fmtPickerWired) {
        tabs._fmtPickerWired = true;
        tabs.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-picker-tab]') : null;
            if (!btn) return;
            playAeroClickSound(600, 0.08);
            fmtPickerTab = btn.getAttribute('data-picker-tab') === 'ext' ? 'ext' : 'default';
            fmtRenderStylePicker();
        });
    }
    const popup = document.getElementById('style-picker-popup');
    if (popup && !popup._fmtViewWired) {
        popup._fmtViewWired = true;
        popup.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-picker-view]') : null;
            if (!btn) return;
            playAeroClickSound(600, 0.08);
            fmtPickerView = btn.getAttribute('data-picker-view') === 'mini' ? 'mini' : 'list';
            try { localStorage.setItem(FMT_PICKER_VIEW_KEY, fmtPickerView); } catch (err) {}
            fmtRenderStylePicker();
        });
    }
}

if (topFormatBar) {
    // 1. Handle changes from top toolbar dropdowns & pickers using data-edit-action
    topFormatBar.addEventListener('change', (e) => {
        const action = e.target.getAttribute('data-edit-action');
        if (!action) return;

        if (action === 'fontWeight' || action === 'fontSizePx') {
            // Snapshot the range: focusing the canvas may nudge the caret!
            let saved = null;
            try {
                const sel = window.getSelection();
                if (sel.rangeCount && canvas.contains(sel.anchorNode)) saved = sel.getRangeAt(0).cloneRange();
            } catch (e) {}
            canvas.focus();
            try {
                if (saved) {
                    const sel = window.getSelection();
                    sel.removeAllRanges();
                    sel.addRange(saved);
                }
            } catch (e) {}
            if (action === 'fontWeight') fmtApplyWeight(e.target.value);
            else fmtApplySizePx(e.target.value);
            autoSaveCanvasContent();
            return;
        }

        canvas.focus();
        const value = e.target.value;
        document.execCommand(action, false, value);
        autoSaveCanvasContent();
    });

    topFormatBar.addEventListener('input', (e) => {
        // Handles live color picker updates if using 'input' events
        const action = e.target.getAttribute('data-edit-action');
        if (!action) return;
        // Weight + size apply on commit (change) only -- never mid-keystroke!
        if (action === 'fontWeight' || action === 'fontSizePx') return;

        canvas.focus();
        const value = e.target.value;
        document.execCommand(action, false, value);
        autoSaveCanvasContent();
    });

    topFormatBar.addEventListener('click', (e) => {
        // Reset buttons strip back to the inherited color!
        const reset = e.target.closest ? e.target.closest('[data-reset-action]') : null;
        if (!reset) return;
        playAeroClickSound(600, 0.08);
        fmtResetColor(reset.getAttribute('data-reset-action'));
        autoSaveCanvasContent();
        fmtUpdateResetButtons();
    });

    // Mousedown on sidebar buttons must not steal the text selection!
    topFormatBar.addEventListener('mousedown', (e) => {
        if (e.target.closest && e.target.closest('button')) e.preventDefault();
    });

    topFormatBar.addEventListener('click', (e) => {
        // Paragraph alignment buttons!
        const alignBtn = e.target.closest ? e.target.closest('[data-align]') : null;
        if (!alignBtn) return;
        playAeroClickSound(600, 0.08);
        fmtAlignBlocks(alignBtn.getAttribute('data-align'));
    });

// ==========================================
// FORMAT SIDEBAR GROUPS + DOCUMENT PAGE SIZE
// (Page size rides along inside every .KD snapshot!)
// ==========================================
var FMT_GROUP_KEY = 'writeout_format_group';
var KD_PAGE_SIZE_KEY = 'writeout_page_size';
var KD_PAGE_ORIENT_KEY = 'writeout_page_orientation';
var KD_PAGE_SIZES = [
    { id: 'kd', name: 'KD Document', hint: 'current canvas size' },
    { id: 'a4', name: 'A4', w: 794, h: 1123 },
    { id: 'a5', name: 'A5', w: 559, h: 794 },
    { id: 'a3', name: 'A3', w: 1123, h: 1587 },
    { id: 'letter', name: 'Letter', w: 816, h: 1056 },
    { id: 'legal', name: 'Legal', w: 816, h: 1344 }
];
var kdPageSizeId = 'kd';
var kdPageOrient = 'portrait';
var KD_DOC_PASSWORD_KEY = 'writeout_doc_password';
var kdDocPasswordHash = '';
try {
    const ph = localStorage.getItem(KD_DOC_PASSWORD_KEY);
    if (ph) kdDocPasswordHash = ph;
} catch (e) {}

// Salted sync hash (lock-screen deterrent, not encryption)!
function kdHashPassword(pw) {
    const s = 'writeout-doc-lock:' + String(pw);
    let h1 = 0xdeadbeef, h2 = 0x41c6ce57;
    for (let i = 0; i < s.length; i++) {
        const ch = s.charCodeAt(i);
        h1 = Math.imul(h1 ^ ch, 2654435761);
        h2 = Math.imul(h2 ^ ch, 1597334677);
    }
    h1 = Math.imul(h1 ^ (h1 >>> 16), 2246822507) ^ Math.imul(h2 ^ (h2 >>> 13), 3266489909);
    h2 = Math.imul(h2 ^ (h2 >>> 16), 2246822507) ^ Math.imul(h1 ^ (h1 >>> 13), 3266489909);
    return ('00000000' + (h2 >>> 0).toString(16)).slice(-8) + ('00000000' + (h1 >>> 0).toString(16)).slice(-8);
}

function kdSetDocPassword(value) {
    kdDocPasswordHash = value ? kdHashPassword(value) : '';
    try {
        if (kdDocPasswordHash) localStorage.setItem(KD_DOC_PASSWORD_KEY, kdDocPasswordHash);
        else localStorage.removeItem(KD_DOC_PASSWORD_KEY);
    } catch (e) {}
    kdRenderDocSettings();
}

var kdPendingLock = null;

function kdLockDialogEls() {
    return {
        overlay: document.getElementById('doc-lock-overlay'),
        input: document.getElementById('doc-lock-input'),
        error: document.getElementById('doc-lock-error')
    };
}

function kdShowLockDialog() {
    const els = kdLockDialogEls();
    if (!els.overlay) return;
    if (els.input) els.input.value = '';
    if (els.error) els.error.setAttribute('hidden', '');
    els.overlay.classList.add('active');
    if (els.input && typeof els.input.focus === 'function') {
        try { els.input.focus(); } catch (e) {}
    }
}

function kdHideLockDialog() {
    const els = kdLockDialogEls();
    if (els.overlay) els.overlay.classList.remove('active');
    if (els.input) els.input.value = '';
    kdPendingLock = null;
}

function kdUnlockAttempt() {
    if (!kdPendingLock) return;
    const els = kdLockDialogEls();
    const attempt = els.input ? els.input.value : '';
    if (attempt && kdHashPassword(attempt) === kdPendingLock.hash) {
        const pending = kdPendingLock;
        kdHideLockDialog();
        if (pending.keydownText) { kdLoadKeydownFile(pending.keydownText); return; }
        kdApplyDocSettings(pending.frontGate);
        kdLoadDocContent(pending.afterText);
    } else {
        if (els.error) els.error.removeAttribute('hidden');
        if (els.input) {
            els.input.value = '';
            try { els.input.focus(); } catch (e) {}
        }
    }
}

function kdWireLockDialog() {
    if (kdWireLockDialog._done) return;
    kdWireLockDialog._done = true;
    const overlay = document.getElementById('doc-lock-overlay');
    const unlock = document.getElementById('doc-lock-unlock-btn');
    const cancel = document.getElementById('doc-lock-cancel-btn');
    const close = document.getElementById('doc-lock-close-btn');
    const input = document.getElementById('doc-lock-input');
    if (unlock) unlock.addEventListener('click', function () { playAeroClickSound(700, 0.1); kdUnlockAttempt(); });
    if (cancel) cancel.addEventListener('click', function () { playAeroClickSound(450, 0.08); kdHideLockDialog(); });
    if (close) close.addEventListener('click', function () { playAeroClickSound(450, 0.08); kdHideLockDialog(); });
    if (overlay) {
        overlay.addEventListener('click', function (e) {
            if (e.target === overlay) kdHideLockDialog();
        });
    }
    if (input) {
        input.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); kdUnlockAttempt(); }
        });
    }
}

// Shared .KD content loader (locked imports resume here after unlock)!
function kdLoadDocContent(afterText) {
    const kdParsedFile = kdParseTabsFence(String(afterText || '').trim());
    canvasViewport.innerHTML = kdParsedFile.tabs ? kdRestoreTabs(kdParsedFile.tabs) : kdRestoreTabs([{ name: 'Main', html: kdParsedFile.html }]);
    kdHydrateInteractions();
    kdRenderTabs();
    kdRenderOutline();
}
try {
    const sid = localStorage.getItem(KD_PAGE_SIZE_KEY);
    if (sid && KD_PAGE_SIZES.some(function (s) { return s.id === sid; })) kdPageSizeId = sid;
    const so = localStorage.getItem(KD_PAGE_ORIENT_KEY);
    if (so === 'landscape' || so === 'portrait') kdPageOrient = so;
} catch (e) {}

function kdPageSizeDef(id) {
    for (let i = 0; i < KD_PAGE_SIZES.length; i++) {
        if (KD_PAGE_SIZES[i].id === id) return KD_PAGE_SIZES[i];
    }
    return KD_PAGE_SIZES[0];
}

// Effective canvas width (null = KD Document = no override)!
function kdPageWidth() {
    const def = kdPageSizeDef(kdPageSizeId);
    if (!def.w) return null;
    return kdPageOrient === 'landscape' ? Math.max(def.w, def.h) : Math.min(def.w, def.h);
}

// Effective canvas height: fixed sizes use their page height, KD starts extended!
function kdPageHeight() {
    const def = kdPageSizeDef(kdPageSizeId);
    if (!def.h) return 1123;
    return kdPageOrient === 'landscape' ? Math.min(def.w, def.h) : Math.max(def.w, def.h);
}

function kdApplyPageSize() {
    try {
        if (typeof canvasViewport !== 'undefined' && canvasViewport) {
            const w = kdPageWidth();
            if (w) canvasViewport.style.maxWidth = w + 'px';
            else canvasViewport.style.removeProperty('max-width');
            canvasViewport.style.minHeight = kdPageHeight() + 'px';
        }
    } catch (e) {}
    kdRenderDocSettings();
}

function kdSetPageSize(id) {
    kdPageSizeId = kdPageSizeDef(id).id;
    try { localStorage.setItem(KD_PAGE_SIZE_KEY, kdPageSizeId); } catch (e) {}
    playAeroClickSound(600, 0.08);
    kdApplyPageSize();
}

function kdSetOrient(o) {
    kdPageOrient = (o === 'landscape') ? 'landscape' : 'portrait';
    try { localStorage.setItem(KD_PAGE_ORIENT_KEY, kdPageOrient); } catch (e) {}
    playAeroClickSound(600, 0.08);
    kdApplyPageSize();
}

function kdRenderDocSettings() {
    const box = document.getElementById('format-page-sizes');
    if (box) {
        box.innerHTML = '';
        KD_PAGE_SIZES.forEach(function (def) {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'format-page-row' + (def.id === kdPageSizeId ? ' active' : '');
            btn.setAttribute('data-page-size', def.id);
            btn.textContent = def.name;
            box.appendChild(btn);
        });
    }
    const pwBox = document.getElementById('format-doc-password');
    if (pwBox && document.activeElement !== pwBox) {
        pwBox.placeholder = kdDocPasswordHash ? 'Protected - clear to unlock' : 'Set a password...';
    }
    const orow = document.getElementById('format-orient-row');
    if (orow) {
        orow.querySelectorAll('[data-orient]').forEach(function (btn) {
            if (btn.getAttribute('data-orient') === kdPageOrient) btn.classList.add('active');
            else btn.classList.remove('active');
        });
    }
}

var FMT_GROUPS = ['main', 'style', 'doc'];

function fmtStoredGroup() {
    try {
        const g = localStorage.getItem(FMT_GROUP_KEY);
        if (FMT_GROUPS.indexOf(g) !== -1) return g;
    } catch (e) {}
    return 'main';
}

function fmtSetGroup(g, silent) {
    if (FMT_GROUPS.indexOf(g) === -1) g = 'main';
    try { localStorage.setItem(FMT_GROUP_KEY, g); } catch (e) {}
    if (!silent) playAeroClickSound(600, 0.08);
    document.querySelectorAll('[data-fmt-group]').forEach(function (btn) {
        if (btn.getAttribute('data-fmt-group') === g) btn.classList.add('active');
        else btn.classList.remove('active');
    });
    const panes = [['format-group-main', 'main'], ['format-group-style', 'style'], ['format-group-document', 'doc']];
    panes.forEach(function (pair) {
        const el = document.getElementById(pair[0]);
        if (!el) return;
        if (g === pair[1]) {
            el.removeAttribute('hidden');
            if (pair[1] === 'doc') kdRenderDocSettings();
        } else {
            el.setAttribute('hidden', '');
        }
    });
}

function fmtWireDocSettings() {
    const seg = document.querySelector('.format-segmented');
    if (seg && !seg._fmtGroupWired) {
        seg._fmtGroupWired = true;
        seg.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-fmt-group]') : null;
            if (!btn) return;
            fmtSetGroup(btn.getAttribute('data-fmt-group'));
        });
    }
    const box = document.getElementById('format-page-sizes');
    if (box && !box._fmtSizeWired) {
        box._fmtSizeWired = true;
        box.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-page-size]') : null;
            if (!btn) return;
            kdSetPageSize(btn.getAttribute('data-page-size'));
        });
    }
    const pwBox = document.getElementById('format-doc-password');
    if (pwBox && !pwBox._fmtPasswordWired) {
        pwBox._fmtPasswordWired = true;
        pwBox.addEventListener('input', function () {
            kdSetDocPassword(pwBox.value);
        });
    }
    const orow = document.getElementById('format-orient-row');
    if (orow && !orow._fmtOrientWired) {
        orow._fmtOrientWired = true;
        orow.addEventListener('click', function (e) {
            const btn = e.target.closest ? e.target.closest('[data-orient]') : null;
            if (!btn) return;
            kdSetOrient(btn.getAttribute('data-orient'));
        });
    }
}

// Front-matter document settings ride inside every .KD file!
function kdApplyDocSettings(frontMatter) {
    const m = String(frontMatter || '');
    const size = (m.match(/page_size:\s*"([^"]+)"/) || [])[1];
    const orient = (m.match(/page_orientation:\s*"([^"]+)"/) || [])[1];
    const lock = (m.match(/doc_password:\s*"([^"]+)"/) || [])[1];
    kdApplyPlainHeaders(/plain_headers:\s*"?(true|1)/i.test(m));
    kdDocPasswordHash = lock || '';
    try {
        if (kdDocPasswordHash) localStorage.setItem(KD_DOC_PASSWORD_KEY, kdDocPasswordHash);
        else localStorage.removeItem(KD_DOC_PASSWORD_KEY);
    } catch (e) {}
    kdPageSizeId = kdPageSizeDef(size).id;
    kdPageOrient = (orient === 'landscape' || orient === 'portrait') ? orient : 'portrait';
    try {
        localStorage.setItem(KD_PAGE_SIZE_KEY, kdPageSizeId);
        localStorage.setItem(KD_PAGE_ORIENT_KEY, kdPageOrient);
    } catch (e) {}
    kdApplyPageSize();
}

    topFormatBar.addEventListener('click', (e) => {
        // Paragraph indent/outdent buttons!
        const indBtn = e.target.closest ? e.target.closest('[data-indent]') : null;
        if (!indBtn) return;
        playAeroClickSound(600, 0.08);
        fmtIndentBlocks(indBtn.getAttribute('data-indent') === 'out' ? -1 : 1);
    });
}

// 2. Dynamic Synchronization: Update top bar controls to match selected text
function syncTopBarWithSelection() {
    const selection = window.getSelection();
    if (!selection.rangeCount || !topFormatBar) return;

    let node = selection.anchorNode;
    if (!node) return;
    if (node.nodeType === Node.TEXT_NODE) {
        node = node.parentElement;
    }

    if (!node || !canvas.contains(node)) return;
    const computed = window.getComputedStyle(node);

    // Sync Font Name Dropdown
    const fontSelect = topFormatBar.querySelector('[data-edit-action="fontName"]');
    if (fontSelect && computed.fontFamily) {
        const fontFamily = computed.fontFamily.replace(/['"]+/g, '').toLowerCase();
        for (let option of fontSelect.options) {
            if (fontFamily.includes(option.value.toLowerCase())) {
                fontSelect.value = option.value;
                break;
            }
        }
    }

    // Sync Font Weight Dropdown (snap the caret's computed weight to the nearest step!)
    const weightSelect = topFormatBar.querySelector('[data-edit-action="fontWeight"]');
    if (weightSelect && computed.fontWeight) {
        const w = String(computed.fontWeight).toLowerCase();
        const num = w === 'normal' ? 400 : (w === 'bold' ? 700 : parseInt(w, 10));
        if (!isNaN(num)) {
            const steps = [300, 400, 500, 600, 700, 800, 900];
            let best = steps[0];
            let bestDist = Math.abs(num - steps[0]);
            steps.forEach(function (s) {
                const dist = Math.abs(num - s);
                if (dist < bestDist) { bestDist = dist; best = s; }
            });
            const match = Array.from(weightSelect.options).some(function (o) { return o.value === String(best); });
            if (match) weightSelect.value = String(best);
        }
    }

    // Sync Text Size Number (raw pixels -- never clobber while the user types!)
    const sizeNumber = topFormatBar.querySelector('[data-edit-action="fontSizePx"]');
    if (sizeNumber && computed.fontSize && document.activeElement !== sizeNumber) {
        const px = Math.round(parseFloat(computed.fontSize));
        if (!isNaN(px)) sizeNumber.value = String(px);
    }

    // Sync Text Color Picker
    const forePicker = topFormatBar.querySelector('[data-edit-action="foreColor"]');
    if (forePicker && computed.color) {
        const hexColor = rgbToHex(computed.color);
        if (hexColor) forePicker.value = hexColor;
    }

    // Sync Highlight Color Picker (transparent stays untouched!)
    const hilitePicker = topFormatBar.querySelector('[data-edit-action="hiliteColor"]');
    if (hilitePicker && computed.backgroundColor) {
        const hexBg = rgbToHex(computed.backgroundColor);
        if (hexBg) hilitePicker.value = hexBg;
    }

    fmtUpdateResetButtons();
    fmtSyncAlignButtons();
}

// Hook synchronization into your existing canvas mouse/key events
canvas.addEventListener('mouseup', () => {
    syncTopBarWithSelection();
});

canvas.addEventListener('keyup', () => {
    syncTopBarWithSelection();
});

function printWriteoutPage() {
    playAeroClickSound(700, 0.12);
    
    // Auto-save content state before opening print dialog
    autoSaveCanvasContent();
    
    // Trigger the browser print/export modal window (in Firefox, once the chips and dividers have their high-resolution pictures)
    try { if (window.KdPrintRaster && KdPrintRaster.active) { KdPrintRaster.prepare(document.getElementById('wysiwyg-canvas')).then(function () { window.print(); }, function () { window.print(); }); return; } } catch (e) {}
    window.print();
}

// ==========================================
// ON-START MOBILE REDIRECT ENGINE
// ==========================================
function checkAndRedirectMobile() {
    // 1. Set your target mobile page URL here
    // (Relative to this page at /writeout/, so it lands on /writeout/mobile/index.html!)
    const mobileTargetUrl = 'mobile/index.html'; 
    
    // 2. Detect mobile via screen width (e.g., tablets/phones under 768px) and User Agent regex
    const isMobileScreen = window.innerWidth <= 768;
    const isMobileUserAgent = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);
    
    // 3. Redirect if on mobile AND not already on a mobile page (prevents infinite loops);
    //    a phone page (this app's own New-style phone copy) never redirects
    if (document.documentElement.hasAttribute('data-os-phone') || window.location.pathname.includes('/mobile/')) return;
    if (isMobileScreen || isMobileUserAgent) {
        // the mobile style used last: New (this app in phone mode) or Classic (the separate mobile app)
        let style = 'new';
        try { style = localStorage.getItem('radii-mobile-style-writeout') || 'new'; } catch (e) {}
        window.location.href = style === 'classic' ? mobileTargetUrl : 'mobile/new/';
    }
}

// Run automatically the exact moment the DOM loads on start
window.addEventListener('DOMContentLoaded', checkAndRedirectMobile);

// ==========================================
// PART 13: IMPORT HYDRATION (REVIVE IMPORTED CONTROLS)
// innerHTML hydration drops all listeners — this pass re-attaches every
// interactive behavior (state seeded from the surviving markup!), so an
// opened file works exactly like freshly typed formatting!
// ==========================================
var kdWiredSet = new WeakSet();

function kdWireOnce(el, fn) {
    if (!el || kdWiredSet.has(el)) return false;
    try { fn(el); } catch (e) {}
    kdWiredSet.add(el);
    return true;
}

function kdNum(text, fallback) {
    const m = String(text || '').match(/(-?\d+(?:\.\d+)?)/);
    return m ? parseFloat(m[1]) : fallback;
}

function kdBaseLabel(text) {
    const t = String(text || '');
    const i = t.lastIndexOf(':');
    return (i > 0 ? t.substring(0, i) : t).trim();
}

function kdHydrateInteractions(root) {
    const scope = root || ((typeof canvas !== 'undefined') ? canvas : null);
    if (!scope || !scope.querySelectorAll) return 0;
    let wired = 0;
    const each = function (sel, fn) {
        scope.querySelectorAll(sel).forEach(function (el) {
            if (kdWireOnce(el, fn)) wired++;
        });
    };

    // --- Foldout panels (::foldout): arrow orb toggles collapse! ---
    each('.aero-foldout-panel .foldout-arrow-orb', function (orb) {
        const panel = orb.closest('.aero-foldout-panel');
        orb.addEventListener('click', function () {
            playAeroClickSound(450, 0.1);
            if (panel) panel.classList.toggle('panel-collapsed');
        });
    });

    // --- Foldout tab applet (~FN~): responsive blip! ---
    each('.applet-foldout-tab', function (el) {
        el.addEventListener('click', function () {
            playAeroClickSound(500, 0.15);
        });
    });

    // --- Aqua switch applet (~TS~): on/off toggle! ---
    each('.applet-aqua-switch', function (el) {
        el.addEventListener('click', function () {
            playAeroClickSound(650, 0.08);
            el.classList.toggle('turned-on');
        });
    });

    // --- State button applet (~TB~): green/red toggle! ---
    each('.applet-state-button', function (el) {
        el.addEventListener('click', function () {
            if (el.classList.contains('state-green')) {
                playAeroClickSound(400, 0.12);
                el.classList.remove('state-green');
                el.classList.add('state-red');
            } else {
                playAeroClickSound(650, 0.08);
                el.classList.remove('state-red');
                el.classList.add('state-green');
            }
        });
    });

    // --- Volume dial applet (~VD~): level seeded from its own label! ---
    each('.applet-volume-dial', function (el) {
        const label = el.querySelector('span');
        const knob = el.querySelector('.dial-knob');
        let level = label ? kdNum(label.textContent.split(':').pop(), 0) : 0;
        el.addEventListener('click', function () {
            level = (level + 25) % 125;
            if (label) label.textContent = kdBaseLabel(label.textContent) + ': ' + level + '%';
            if (knob) knob.style.transform = `rotate(${(level / 100) * 270}deg)`;
            playAeroClickSound(400 + (level * 2), 0.08);
        });
    });

    // --- Battery cell applet (~BC~): capacity seeded from lit blocks! ---
    each('.applet-battery-cell', function (el) {
        const blocks = el.querySelectorAll('.juice-block');
        let capacity = 0;
        blocks.forEach(function (b) { if (!b.classList.contains('drain')) capacity++; });
        if (!blocks.length) capacity = 3;
        el.addEventListener('click', function () {
            capacity = capacity === 0 ? 3 : capacity - 1;
            playAeroClickSound(300 + (capacity * 100), 0.1);
            blocks.forEach(function (block, idx) {
                if (idx < capacity) block.classList.remove('drain');
                else block.classList.add('drain');
            });
        });
    });

    // --- Calendar desk applet (~CD~): responsive blip! ---
    each('.applet-calendar-desk', function (el) {
        el.addEventListener('click', function () { playAeroClickSound(700, 0.05); });
    });

    // --- Star rating applet (~SR~): rating seeded from glowing stars! ---
    each('.applet-star-rating', function (el) {
        let rating = el.querySelectorAll('.rating-star-node.star-glow').length;
        el.addEventListener('click', function () {
            rating = (rating + 1) % 4;
            playAeroClickSound(600 + (rating * 50), 0.06);
            el.querySelectorAll('.rating-star-node').forEach(function (star, idx) {
                if (idx < rating) star.classList.add('star-glow');
                else star.classList.remove('star-glow');
            });
        });
    });

    // --- Counter badge applet (~CC~): count seeded from its own orb! ---
    each('.applet-counter-badge', function (el) {
        const orb = el.querySelector('.badge-count-orb');
        let count = orb ? kdNum(orb.textContent, 0) : 0;
        el.addEventListener('click', function () {
            count++;
            playAeroClickSound(800, 0.05);
            if (orb) orb.textContent = count;
        });
    });

    // --- Security latch applet (~LK~): lock state seeded from its label! ---
    each('.applet-security-latch', function (el) {
        const icon = el.querySelector('.latch-icon-frame');
        const label = el.querySelector('span:not(.latch-icon-frame)');
        const baseName = label ? kdBaseLabel(label.textContent) : '';
        let locked = !(label && /OPEN/.test(label.textContent));
        el.addEventListener('click', function () {
            locked = !locked;
            if (!locked) {
                playAeroClickSound(900, 0.15);
                el.classList.add('latch-unlocked');
                if (icon) icon.textContent = '🔓';
                if (label) label.textContent = baseName + ': OPEN';
            } else {
                playAeroClickSound(350, 0.12);
                el.classList.remove('latch-unlocked');
                if (icon) icon.textContent = '🔒';
                if (label) label.textContent = baseName + ': LOCKED';
            }
        });
    });

    // --- Playback ribbon applet (~PR~): play/pause progress! ---
    each('.applet-playback-ribbon', function (el) {
        const fill = el.querySelector('.playback-fill-fluid');
        let activeInterval = null;
        let percent = fill ? kdNum(fill.style.width, 0) : 0;
        el.addEventListener('click', function () {
            if (activeInterval) {
                clearInterval(activeInterval);
                activeInterval = null;
                playAeroClickSound(400, 0.05);
            } else {
                playAeroClickSound(600, 0.05);
                activeInterval = setInterval(() => {
                    percent = percent >= 100 ? 0 : percent + 2;
                    const bar = el.querySelector('.playback-fill-fluid');
                    if (bar) bar.style.width = percent + '%';
                }, 100);
            }
        });
    });

    // --- CPU gauge applet (~CR~): needle step seeded from its angle! ---
    each('.applet-cpu-gauge', function (el) {
        const angles = [-90, -45, 0, 45, 90];
        const needle = el.querySelector('.gauge-needle-vector');
        let step = 0;
        if (needle) {
            const found = angles.indexOf(kdNum(needle.style.transform, 0));
            if (found !== -1) step = found;
        }
        el.addEventListener('click', function () {
            step = (step + 1) % angles.length;
            playAeroClickSound(500 + (step * 80), 0.06);
            const pin = el.querySelector('.gauge-needle-vector');
            if (pin) pin.style.transform = `rotate(${angles[step]}deg)`;
        });
    });

    // --- Stepper mesh applet (~SI~): value seeded from its label! ---
    each('.applet-stepper-mesh', function (el) {
        const label = el.querySelector('span');
        let val = label ? kdNum(label.textContent, 1) : 1;
        if (!val) val = 1;
        el.addEventListener('click', function () {
            val++;
            playAeroClickSound(750, 0.04);
            if (label) label.textContent = kdBaseLabel(label.textContent) + ': ' + val;
        });
    });

    // --- Hydro orb applet (~ORB~): alert state seeded from its orb class! ---
    each('.applet-hydro-orb', function (el) {
        const label = el.querySelector('span');
        const baseName = label ? kdBaseLabel(label.textContent) : '';
        let state = 0;
        if (el.classList.contains('orb-yellow')) state = 1;
        else if (el.classList.contains('orb-red')) state = 2;
        el.addEventListener('click', function () {
            state = (state + 1) % 3;
            el.className = 'applet-hydro-orb';
            const tag = el.querySelector('span');
            if (state === 0) {
                playAeroClickSound(700, 0.06);
                el.classList.add('orb-blue');
                if (tag) tag.textContent = baseName + ': SAFE';
            } else if (state === 1) {
                playAeroClickSound(550, 0.08);
                el.classList.add('orb-yellow');
                if (tag) tag.textContent = baseName + ': WARN';
            } else {
                playAeroClickSound(350, 0.12);
                el.classList.add('orb-red');
                if (tag) tag.textContent = baseName + ': CRIT';
            }
        });
    });

    // --- Lock slider applet (~SLS~): seeded from its unlocked class! ---
    each('.applet-lock-slider', function (el) {
        let open = el.classList.contains('unlocked-state');
        el.addEventListener('click', function () {
            open = !open;
            if (open) {
                playAeroClickSound(850, 0.1);
                el.classList.add('unlocked-state');
            } else {
                playAeroClickSound(400, 0.08);
                el.classList.remove('unlocked-state');
            }
        });
    });

    // --- Gadget clocks (~VM~ / ~TIM~): restart the second hand! ---
    each('.applet-gadget-clock', function (el) {
        setInterval(() => {
            const now = new Date();
            const hand = el.querySelector('.clock-hand-vector');
            if (hand) hand.style.transform = `rotate(${now.getSeconds() * 6}deg)`;
        }, 1000);
    });
    each('.applet-gadget-system-clock', function (el) {
        setInterval(() => {
            const now = new Date();
            const pointer = el.querySelector('.gadget-clock-hand');
            if (pointer) pointer.style.transform = `rotate(${now.getSeconds() * 6}deg)`;
        }, 1000);
    });

    // --- Metal trigger applet (~MT~): play state seeded from its class! ---
    each('.applet-metal-trigger', function (el) {
        const label = el.querySelector('span');
        const baseName = label ? label.textContent.replace(/^[▶■]\s*/, '') : '';
        let playing = el.classList.contains('trigger-playing');
        el.addEventListener('click', function () {
            playing = !playing;
            playAeroClickSound(playing ? 650 : 450, 0.08);
            el.className = 'applet-metal-trigger';
            const tag = el.querySelector('span');
            if (playing) {
                el.classList.add('trigger-playing');
                if (tag) tag.textContent = `■ ${baseName}`;
            } else {
                if (tag) tag.textContent = `▶ ${baseName}`;
            }
        });
    });

    // --- Inset check applet (~IC~): stateless check toggle! ---
    each('.applet-inset-check', function (el) {
        el.addEventListener('click', function () {
            playAeroClickSound(600, 0.05);
            el.classList.toggle('box-checked');
        });
    });

    // --- Hex swatch applet (~HEX~): stateless active toggle! ---
    each('.dev-chip-hex', function (el) {
        el.addEventListener('click', function () {
            playAeroClickSound(750, 0.05);
            el.classList.toggle('swatch-active');
        });
    });

    // --- Signal node applet (~SG~): link state seeded from its class! ---
    each('.av-chip-signal', function (el) {
        const label = el.querySelector('span');
        const baseName = label ? kdBaseLabel(label.textContent) : '';
        let connected = !el.classList.contains('sig-disconnect');
        el.addEventListener('click', function () {
            connected = !connected;
            if (connected) {
                playAeroClickSound(800, 0.05);
                el.classList.remove('sig-disconnect');
                if (label) label.textContent = baseName + ': CONNECTED';
            } else {
                playAeroClickSound(300, 0.12);
                el.classList.add('sig-disconnect');
                if (label) label.textContent = baseName + ': DISCONNECT';
            }
        });
    });

    // --- Circuit node strips (~CN-*~): responsive blip! ---
    each('.megachip-circuit-node', function (el) {
        el.addEventListener('click', function () { playAeroClickSound(750, 0.05); });
    });

    // --- Voice tag applet (~VO~): playback flag seeded from its label! ---
    each('.jr-chip-voice-tag', function (el) {
        const label = el.querySelector('span');
        const baseName = label ? label.textContent.replace(/^[🔊⏳]\s*(PLAYING|PLAY DICTATION):\s*/, '') : '';
        let playing = !!(label && label.textContent.includes('PLAYING'));
        el.addEventListener('click', function () {
            playing = !playing;
            playAeroClickSound(playing ? 500 : 350, 0.2);
            if (label) label.textContent = playing ? `⏳ PLAYING: ${baseName}` : `🔊 PLAY DICTATION: ${baseName}`;
        });
    });

    // --- Wax stamp applet (~WS~): deep seal thud! ---
    each('.jr-chip-wax-stamp', function (el) {
        el.addEventListener('click', function () { playAeroClickSound(250, 0.15); });
    });

    // --- Neon node applet (~NO~): alert state seeded from its node class! ---
    each('.applet-neon-node', function (el) {
        const label = el.querySelector('span');
        const baseName = label ? kdBaseLabel(label.textContent) : '';
        let cycleState = 0;
        if (el.classList.contains('node-yellow')) cycleState = 1;
        else if (el.classList.contains('node-pink')) cycleState = 2;
        el.addEventListener('click', function () {
            cycleState = (cycleState + 1) % 3;
            el.className = 'applet-neon-node';
            const tag = el.querySelector('span');
            if (cycleState === 0) {
                playAeroClickSound(750, 0.05);
                el.classList.add('node-cyan');
                if (tag) tag.textContent = baseName + ': INFO';
            } else if (cycleState === 1) {
                playAeroClickSound(550, 0.08);
                el.classList.add('node-yellow');
                if (tag) tag.textContent = baseName + ': WARN';
            } else {
                playAeroClickSound(350, 0.12);
                el.classList.add('node-pink');
                if (tag) tag.textContent = baseName + ': ALERT';
            }
        });
    });

    // --- Latch toggle applet (~LS~): seeded from its active class! ---
    each('.applet-latch-toggle', function (el) {
        let active = el.classList.contains('latch-active-state');
        el.addEventListener('click', function () {
            active = !active;
            playAeroClickSound(active ? 800 : 400, 0.08);
            if (active) el.classList.add('latch-active-state');
            else el.classList.remove('latch-active-state');
        });
    });

    // --- Progress capsule applet (~PT~): fill seeded from its own bar! ---
    each('.jr-progress-capsule', function (el) {
        const fill = el.querySelector('.capsule-fluid-fill');
        let fillWidth = fill ? kdNum(fill.style.width, 35) : 35;
        el.addEventListener('click', function () {
            fillWidth = fillWidth >= 95 ? 15 : fillWidth + 20;
            playAeroClickSound(550 + fillWidth, 0.05);
            const bar = el.querySelector('.capsule-fluid-fill');
            if (bar) bar.style.width = fillWidth + '%';
        });
    });

    // --- Dot matrix applet (~RD~): rating seeded from glowing beads! ---
    each('.jr-dot-matrix', function (el) {
        let rating = el.querySelectorAll('.matrix-bead.bead-glow').length;
        el.addEventListener('click', function () {
            rating = (rating + 1) % 4;
            playAeroClickSound(600, 0.05);
            el.querySelectorAll('.matrix-bead').forEach(function (bead, idx) {
                if (idx < rating) bead.classList.add('bead-glow');
                else bead.classList.remove('bead-glow');
            });
        });
    });

    // --- Latch lock applet (~LL~): seeded from its secure class! ---
    each('.jr-latch-lock', function (el) {
        let secure = el.classList.contains('latch-secure');
        el.addEventListener('click', function () {
            secure = !secure;
            playAeroClickSound(secure ? 850 : 350, 0.1);
            if (secure) el.classList.add('latch-secure');
            else el.classList.remove('latch-secure');
        });
    });

    // --- Cockpit horizon block (::horizon): pitch step seeded from its line! ---
    each('.writedown-horizon-block', function (el) {
        const angles = [-15, 0, 15, 30, 0];
        const pitch = el.querySelector('.horizon-pitch-line');
        let currentStep = 0;
        if (pitch) {
            const found = angles.indexOf(kdNum(pitch.style.transform, 0));
            if (found !== -1) currentStep = found;
        }
        el.addEventListener('click', function () {
            currentStep = (currentStep + 1) % angles.length;
            playAeroClickSound(550, 0.06);
            const line = el.querySelector('.horizon-pitch-line');
            if (line) line.style.transform = `rotate(${angles[currentStep]}deg) translateY(${angles[currentStep] * -0.5}px)`;
        });
    });

    // --- Sketchpad console (::draw): rewire the paint engine (fresh strokes)! ---
    each('.aero-draw-console', function (box) {
        const paintCanvas = box.querySelector('canvas.draw-surface-canvas');
        if (!paintCanvas) return;
        let ctx = null;
        try { ctx = paintCanvas.getContext('2d'); } catch (e) {}
        if (!ctx) return;
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';
        const colorPicker = box.querySelector('.draw-picker-orb');
        const sizeSlider = box.querySelector('.brush-size-slider');
        const opacitySlider = box.querySelector('.brush-opacity-slider');
        const clearBtn = box.querySelector('.draw-clear-orb');
        let isDrawing = false;
        let lastX = 0;
        let lastY = 0;
        function coords(evt) {
            const rect = paintCanvas.getBoundingClientRect();
            return {
                x: (evt.clientX - rect.left) * (paintCanvas.width / rect.width),
                y: (evt.clientY - rect.top) * (paintCanvas.height / rect.height)
            };
        }
        paintCanvas.addEventListener('mousedown', function (evt) {
            isDrawing = true;
            const c = coords(evt);
            lastX = c.x;
            lastY = c.y;
        });
        paintCanvas.addEventListener('mousemove', function (evt) {
            if (!isDrawing) return;
            const c = coords(evt);
            const baseHex = colorPicker ? colorPicker.value : '#0369a1';
            const alpha = opacitySlider ? (opacitySlider.value / 100) : 1;
            const r = parseInt(baseHex.slice(1, 3), 16);
            const g = parseInt(baseHex.slice(3, 5), 16);
            const b = parseInt(baseHex.slice(5, 7), 16);
            ctx.beginPath();
            ctx.moveTo(lastX, lastY);
            ctx.lineTo(c.x, c.y);
            ctx.strokeStyle = `rgba(${r}, ${g}, ${b}, ${alpha})`;
            ctx.lineWidth = sizeSlider ? sizeSlider.value : 4;
            ctx.stroke();
            lastX = c.x;
            lastY = c.y;
        });
        paintCanvas.addEventListener('mouseup', function () { isDrawing = false; });
        paintCanvas.addEventListener('mouseleave', function () { isDrawing = false; });
        if (clearBtn) {
            clearBtn.addEventListener('click', function () {
                playAeroClickSound(350, 0.1);
                ctx.clearRect(0, 0, paintCanvas.width, paintCanvas.height);
            });
        }
    });

    return wired;
}

// ==========================================
// PART 14: RIGHT FORMAT SIDEBAR (REMOVE FORMATTING)
// Buttons act on the text selection when one exists inside the canvas,
// otherwise they act on the whole document. The scope hint says which!
// ==========================================
var fmtWired = false;
var FMT_HIGHLIGHT_SEL = '.gel-orb, .gel-bubble-chip, .aero-tag-chip, .aero-glass-badge-chip, ' +
    'span[class*="gel-chip-"], span[class*="megachip-"], span[class*="droplet-"]';
var FMT_EFFECT_SEL = '.spark-text, .sparklet-text, .liquid-underline, .glossy-border-badge, .cyber-glow-spark, ' +
    '.liquid-text-glow, .aqua-bubble-text, .reflected-text-block, .embossed-glass-text, ' +
    '.kinetic-wave-text, span[class*="effect-"], span[class*="mkt-"], span[class*="orange-hl-"], ' +
    'span[class*="dev-chip-"], span[class*="av-chip-"], span[class*="jr-chip-"]';
var FMT_INLINE_TAGS = 'b, strong, i, em, u, strike, s, font';

// The live range when text is selected, else a range over the whole canvas!
function fmtScopeRange() {
    const sel = window.getSelection();
    if (sel.rangeCount) {
        const r = sel.getRangeAt(0);
        if (!sel.isCollapsed && canvas.contains(r.commonAncestorContainer)) return { range: r, whole: false };
    }
    const full = document.createRange();
    full.selectNodeContents(canvas);
    return { range: full, whole: true };
}

function fmtScopeEl(scope) {
    const container = scope.range.commonAncestorContainer;
    const root = container.nodeType === Node.TEXT_NODE ? container.parentElement : container;
    return (root && canvas.contains(root)) ? root : canvas;
}

function fmtUpdateScopeHint() {
    const hint = document.getElementById('format-scope-hint');
    if (!hint || typeof canvas === 'undefined' || !canvas) return;
    hint.textContent = fmtScopeRange().whole ? 'Scope: Document' : 'Scope: Selection';
}

function fmtUnwrap(el) {
    // Lift real child nodes (never flatten!) so nested styles survive!
    const parent = el.parentNode;
    const moved = [];
    while (el.firstChild) {
        const kid = el.firstChild;
        parent.insertBefore(kid, el);
        moved.push(kid);
    }
    parent.removeChild(el);
    return moved.length ? moved[moved.length - 1] : null;
}

// Unwrap only when truly bare (an emptied style="" still counts as an attribute)!
function fmtStripBare(el) {
    try {
        if (el.hasAttribute && el.hasAttribute('style') && !(el.getAttribute('style') || '').trim()) {
            el.removeAttribute('style');
        }
    } catch (e) {}
    if (!el.attributes.length) fmtUnwrap(el);
}

// Self + every ancestor up to the canvas — nested styles hide up there!
function fmtScopeChain(scopeEl) {
    const chain = [scopeEl];
    let p = scopeEl.parentElement;
    while (p && (typeof canvas === 'undefined' || !canvas || canvas.contains(p))) {
        chain.push(p);
        p = p.parentElement;
    }
    return chain;
}

// One shared, mutation-proof sweep: snapshot candidates + the original range
// ONCE, then test each candidate against the snapshot (never live nodes)!
function fmtEachTouching(scopeEl, range, collect, fn, strict) {
    const cac = range.commonAncestorContainer;
    const cacPar = (cac.nodeType === Node.TEXT_NODE && cac.parentElement) ? cac.parentElement : null;
    let root = null;
    let snap = null;
    try {
        const node = cac;
        const el = node.nodeType === Node.TEXT_NODE ? node.parentElement : node;
        if (el && el.closest) {
            const block = el.closest('div, p, li, h1, h2, h3, blockquote');
            if (block && canvas.contains(block)) root = block;
        }
        if (!root) root = canvas;
        const preS = range.cloneRange();
        preS.selectNodeContents(root);
        preS.setEnd(range.startContainer, range.startOffset);
        const preE = range.cloneRange();
        preE.selectNodeContents(root);
        preE.setEnd(range.endContainer, range.endOffset);
        snap = { s: preS.toString().length, e: preE.toString().length };
    } catch (e) { snap = null; }
    const owned = function (el) {
        if (!el || el === cac) return true;
        if (cacPar) {
            if (el === cacPar) return true;
            try { return cacPar.contains(el) && el !== cacPar; } catch (e) { return false; }
        }
        try { return !!(cac.contains && cac.contains(el)); } catch (e) { return false; }
    };
    const touches = function (el) {
        // Strict mode (property stripping) skips ancestor context; unwrap
        // mode keeps it — matching wrappers ARE the style being removed!
        if (strict && !owned(el)) return false;
        if (snap && root) {
            try {
                const r = document.createRange();
                r.selectNodeContents(root);
                r.setEnd(el, 0);
                const s = r.toString().length;
                const e = s + (el.textContent || '').length;
                return s < snap.e && e > snap.s;
            } catch (err) { return false; }
        }
        try { return range.intersectsNode(el); } catch (err) { return false; }
    };
    const cands = collect();
    let count = 0;
    cands.forEach(function (el) {
        if (!el || el.isConnected === false) return;
        if (touches(el) && fn(el)) count++;
    });
    return count;
}

// Unwrap every matching element touched by the scope (self included)!
function fmtStripInScope(selector) {
    if (typeof canvas === 'undefined' || !canvas) return 0;
    const scope = fmtScopeRange();
    const scopeEl = fmtScopeEl(scope);
    const descs = scopeEl.querySelectorAll ? Array.from(scopeEl.querySelectorAll(selector)).reverse() : [];
    const chain = fmtScopeChain(scopeEl).filter(function (el) {
        if (!el.matches) return false;
        try { return el.matches(selector); } catch (e) { return false; }
    });
    return fmtEachTouching(scopeEl, scope.range, function () { return descs.concat(chain); }, function (el) {
        fmtUnwrap(el);
        return true;
    }, false);
}

// Run an execCommand across the scope, restoring the caret afterwards!
// Manual fallback when execCommand is missing: unwrap the tag itself!
function fmtUnwrapTagsInScope(tagList) {
    if (typeof canvas === 'undefined' || !canvas) return 0;
    const scope = fmtScopeRange();
    const scopeEl = fmtScopeEl(scope);
    let count = 0;
    const tags = tagList.split(',').map(function (s) { return s.trim().toUpperCase(); });
    const walker = document.createTreeWalker(scopeEl, NodeFilter.SHOW_ELEMENT);
    const found = [];
    let n;
    while ((n = walker.nextNode())) {
        if (tags.indexOf(n.tagName) !== -1) found.push(n);
    }
    found.reverse();
    fmtScopeChain(scopeEl).forEach(function (el) {
        if (tags.indexOf(el.tagName) !== -1 && found.indexOf(el) === -1) found.push(el);
    });
    return fmtEachTouching(scopeEl, scope.range, function () { return found; }, function (el) {
        fmtUnwrap(el);
        return true;
    }, false);
}

var FMT_STYLE_TAGS = ['B', 'STRONG', 'I', 'EM', 'U', 'STRIKE', 'S', 'A', 'CODE'];
var FMT_STYLE_SPAN_SEL = FMT_HIGHLIGHT_SEL + ', ' + FMT_EFFECT_SEL + ', span[class*="orange-hl-"], span[class*="green-hl-"], span[class*="blue-hl-"], span[class*="pool-hl-"], span[class*="mkt-cp-"], span[class*="bcp-"], span[class*="pill-hl-"], span[class*="hl-"], span[class*="cp-"], span[class*="aq-"]';
var FMT_INLINE_PROPS = [
    { prop: 'fontWeight', cssProp: 'font-weight', css: 'bold', label: 'Bold', test: function (v) { return v === 'bold' || v === 'bolder' || parseInt(v, 10) >= 600; } },
    { prop: 'fontStyle', cssProp: 'font-style', css: 'italic', label: 'Italic', test: function (v) { return v === 'italic' || v === 'oblique'; } },
    { prop: 'fontSize', cssProp: 'font-size', css: '18px', label: 'Size', test: function (v) { return !!(v || '').trim(); } },
    { prop: 'textDecoration', cssProp: 'text-decoration', css: 'underline', label: 'Underline', test: function (v) { return (v || '').indexOf('underline') !== -1; } },
    { prop: 'textDecoration', cssProp: 'text-decoration', css: 'line-through', label: 'Strikethrough', test: function (v) { return (v || '').indexOf('line-through') !== -1; } }
];

function fmtCheckInline(el, consider) {
    if (!el || !el.style) return;
    FMT_INLINE_PROPS.forEach(function (rule) {
        let v = '';
        try { v = el.style[rule.prop] || ''; } catch (e) {}
        if (rule.test(v)) consider('inline:' + rule.prop + ':' + rule.css, { kind: 'inline', prop: rule.prop, cssProp: rule.cssProp, css: rule.css, label: rule.label, el: el });
    });
}

function fmtTagLabel(tag) {
    switch (tag) {
        case 'B': case 'STRONG': return 'Bold';
        case 'I': case 'EM': return 'Italic';
        case 'U': return 'Underline';
        case 'STRIKE': case 'S': return 'Strikethrough';
        case 'FONT': return 'Font';
        case 'A': return 'Link';
        case 'CODE': return 'Code';
        default: return tag;
    }
}

// Extra selector covering every Keydown style pack!
function fmtPackSuffix() {
    const sels = [];
    try {
        const M = window.KeydownPacks;
        if (!M || !M.catalog || typeof M.installed !== 'function') return '';
        const installed = M.installed();
        M.catalog.forEach(function (ext) {
            if (installed.indexOf(ext.id) === -1) return;
            let variants = [];
            if (ext.kind === 'style-pack' && Array.isArray(ext.styles)) variants = ext.styles;
            else if (ext.kind === 'toolbar-style' && ext.toolbarClass) variants = [{ className: ext.toolbarClass }];
            variants.forEach(function (v) {
                if (v.className) sels.push('span.' + String(v.className).trim().split(/\s+/).join('.'));
            });
        });
    } catch (e) {}
    return sels.length ? ', ' + sels.join(', ') : '';
}

// Every removable style touching the current selection!
function fmtDetectStyles() {
    const found = [];
    if (typeof canvas === 'undefined' || !canvas) return found;
    const sel = window.getSelection();
    if (!sel.rangeCount || sel.isCollapsed) return found;
    const range = sel.getRangeAt(0);
    if (!canvas.contains(range.commonAncestorContainer)) return found;
    const seen = {};
    const consider = function (key, style) {
        try {
            if (!range.intersectsNode(style.el)) return;
        } catch (e) { return; }
        if (seen[key]) return;
        seen[key] = true;
        found.push(style);
    };
    const checkEl = function (el) {
        if (!el || !el.tagName) return;
        const tag = el.tagName;
        if (FMT_STYLE_TAGS.indexOf(tag) !== -1) {
            consider('tag:' + tag, { kind: 'tag', tag: tag, label: fmtTagLabel(tag), el: el });
        } else if (tag === 'SPAN') {
            if (el.className && typeof el.matches === 'function') {
                try {
                    if (el.matches(FMT_STYLE_SPAN_SEL + fmtPackSuffix())) {
                        consider('cls:' + el.className, { kind: 'cls', cls: el.className, label: el.className, el: el });
                    }
                } catch (e) {}
            }
            fmtCheckInline(el, consider);
        }
    };
    const container = range.commonAncestorContainer;
    const root = container.nodeType === Node.TEXT_NODE ? container.parentElement : container;
    const scopeEl = (root && canvas.contains(root)) ? root : canvas;
    checkEl(scopeEl);
    if (scopeEl.querySelectorAll) {
        scopeEl.querySelectorAll('b, strong, i, em, u, strike, s, a, code, span').forEach(checkEl);
    }
    // Walk UP too: nested styles live on ancestors above the common ancestor!
    let ancestor = scopeEl.parentElement;
    while (ancestor && canvas.contains(ancestor)) {
        checkEl(ancestor);
        ancestor = ancestor.parentElement;
    }
    return found;
}

// Run fn while keeping the user's selection anchored by block offsets!
function fmtRescueSelection(fn) {
    const sel = window.getSelection();
    let saved = null;
    if (sel.rangeCount) {
        const r = sel.getRangeAt(0);
        let node = r.commonAncestorContainer;
        const el = node.nodeType === Node.TEXT_NODE ? node.parentElement : node;
        const block = (el && el.closest) ? (el.closest('div, p, li, h1, h2, h3, blockquote') || canvas) : canvas;
        if (canvas.contains(block)) {
            try {
                const preS = r.cloneRange();
                preS.selectNodeContents(block);
                preS.setEnd(r.startContainer, r.startOffset);
                const preE = r.cloneRange();
                preE.selectNodeContents(block);
                preE.setEnd(r.endContainer, r.endOffset);
                saved = { block: block, s: preS.toString().length, e: preE.toString().length };
            } catch (err) { saved = null; }
        }
    }
    const out = fn();
    // Fresh style parked the caret ON purpose: leave it inside, not after!
    if (typeof fmtParkedCaret !== 'undefined' && fmtParkedCaret) {
        fmtParkedCaret = false;
        return out;
    }
    if (saved && canvas.contains(saved.block)) {
        try {
            const walker = document.createTreeWalker(saved.block, NodeFilter.SHOW_TEXT);
            const nodes = [];
            let n;
            while ((n = walker.nextNode())) nodes.push(n);
            if (nodes.length) {
                const total = nodes.reduce(function (a, t) { return a + t.nodeValue.length; }, 0);
                const point = function (abs) {
                    abs = Math.max(0, Math.min(abs, total));
                    let acc = 0;
                    for (const t of nodes) {
                        if (acc + t.nodeValue.length >= abs) return { node: t, off: abs - acc };
                        acc += t.nodeValue.length;
                    }
                    const last = nodes[nodes.length - 1];
                    return { node: last, off: last.nodeValue.length };
                };
                const a = point(saved.s);
                const b = point(saved.e);
                const nr = document.createRange();
                nr.setStart(a.node, a.off);
                nr.setEnd(b.node, b.off);
                sel.removeAllRanges();
                sel.addRange(nr);
            }
        } catch (err) {}
    }
    return out;
}

function fmtRemoveStyle(style) {
    const sel = window.getSelection();
    if (!sel.rangeCount || sel.isCollapsed) return 0;
    if (style.kind === 'tag') return fmtUnwrapTagsInScope(style.tag);
    if (style.kind === 'inline') {
        const range = sel.getRangeAt(0);
        if (!canvas.contains(range.commonAncestorContainer)) return 0;
        const scope = { range: range };
        const scopeEl = fmtScopeEl(scope);
        const cands = [];
        if (scopeEl.querySelectorAll) Array.from(scopeEl.querySelectorAll('span')).reverse().forEach(function (el) { cands.push(el); });
        fmtScopeChain(scopeEl).forEach(function (el) { if (el.tagName === 'SPAN') cands.push(el); });
        return fmtEachTouching(scopeEl, range, function () { return cands; }, function (el) {
            let v = '';
            try { v = el.style ? (el.style[style.prop] || '') : ''; } catch (e) {}
            if (!v) return false;
            try { el.style.removeProperty(style.cssProp); } catch (e) {}
            fmtStripBare(el);
            return true;
        }, true);
    }
    return fmtStripInScope('[class="' + style.cls + '"]');
}

function fmtRenderStyleList() {
    const list = document.getElementById('format-style-list');
    if (!list) return;
    list.innerHTML = '';
    const sel = window.getSelection();
    const hasSel = sel.rangeCount && !sel.isCollapsed &&
        typeof canvas !== 'undefined' && canvas && canvas.contains(sel.getRangeAt(0).commonAncestorContainer);
    if (!hasSel) {
        const p = document.createElement('p');
        p.className = 'format-empty';
        p.textContent = 'Select text to see its styles.';
        list.appendChild(p);
        return;
    }
    const styles = fmtDetectStyles();
    if (!styles.length) {
        const p = document.createElement('p');
        p.className = 'format-empty';
        p.textContent = 'No removable styles here.';
        list.appendChild(p);
        return;
    }
    styles.forEach(function (style) {
        const row = document.createElement('div');
        row.className = 'fmt-style-row';
        const preview = document.createElement('span');
        preview.className = 'fmt-style-preview';
        const sample = document.createElement(style.kind === 'tag' ? style.tag.toLowerCase() : 'span');
        if (style.kind === 'cls') sample.className = style.cls;
        if (style.kind === 'inline') { try { sample.style[style.prop] = style.css; } catch (e) {} }
        sample.textContent = 'Ab';
        preview.appendChild(sample);
        const name = document.createElement('span');
        name.className = 'fmt-style-name';
        name.textContent = style.label;
        name.title = style.label;
        const x = document.createElement('button');
        x.type = 'button';
        x.className = 'fmt-style-x';
        x.textContent = '✕';
        x.title = 'Remove ' + style.label;
        x.addEventListener('mousedown', function (e) { e.preventDefault(); });
        x.addEventListener('click', function (e) {
            e.stopPropagation();
            playAeroClickSound(350, 0.1);
            fmtRescueSelection(function () { return fmtRemoveStyle(style); });
            if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            fmtRenderStyleList();
            fmtUpdateScopeHint();
            fmtUpdateResetButtons();
        });
        row.appendChild(preview);
        row.appendChild(name);
        row.appendChild(x);
        list.appendChild(row);
    });
}

function fmtWireSidebar() {
    fmtSetGroup(fmtStoredGroup(), true);
    kdApplyPageSize();
    if (fmtWired) return;
    fmtWired = true;
    fmtWireDocSettings();
    fmtWireStylePicker();
    fmtWireHighlighter();
    fmtWireChips();
    fmtWireAqua();
    kdWireFootnotes();
    fmtWireExitAndBasic();
    fmtRenderStyleList();
    const toggle = document.getElementById('format-toggle-zone');
    if (toggle) toggle.addEventListener('click', function () {
        playAeroClickSound(450, 0.12);
        const collapsed = document.body.classList.toggle('format-collapsed');
        const panel = document.getElementById('format-sidebar');
        if (!collapsed && panel && typeof panel.focus === 'function') {
            try { panel.focus(); } catch (e) {}
        }
    });
}

// --- EXIT FORMATTING (global!): Cmd/Ctrl+Shift+E hops out of the current
// style from ANY focus -- canvas, sidebar, or popup -- nodes untouched! ---
// Button path shares the same hop via fmtExitFormattingNow()!
// --- Text selected? The escape button strips styles off the selection! ---
function fmtExitRemoveSelectedStyles() {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const selection = window.getSelection();
    if (!selection.rangeCount || selection.isCollapsed) return false;
    const range = selection.getRangeAt(0);
    if (!canvas.contains(range.commonAncestorContainer)) return false;
    // NOTE: span[style] covers class-less weight/size spans too!
    const SEL = 'span[class],span[style],b,strong,i,em,u,s,strike,code,font,a';
    const nodeEl = function (n) {
        if (!n) return null;
        return (n.nodeType === Node.TEXT_NODE) ? n.parentElement : n;
    };
    const found = [];
    [selection.anchorNode, selection.focusNode].forEach(function (n) {
        let el = nodeEl(n);
        while (el && el !== canvas && canvas.contains(el)) {
            if (el.matches && el.matches(SEL)) found.push(el);
            el = el.parentElement;
        }
    });
    try {
        const host = range.commonAncestorContainer;
        const scope = (host && host.nodeType === 1) ? host : (host && host.parentElement);
        if (scope && scope.querySelectorAll) {
            Array.from(scope.querySelectorAll(SEL)).forEach(function (el) {
                let inside = false;
                try {
                    if (typeof range.intersectsNode === 'function') inside = range.intersectsNode(el);
                    else if (selection.containsNode) inside = selection.containsNode(el, true);
                } catch (e) { inside = false; }
                if (inside) found.push(el);
            });
        }
    } catch (e) {}
    const uniq = [];
    found.forEach(function (el) { if (uniq.indexOf(el) === -1) uniq.push(el); });
    uniq.sort(function (a, b) { return a.contains(b) ? -1 : (b.contains(a) ? 1 : 0); });
    const saved = range.cloneRange();
    let n = 0;
    uniq.forEach(function (el) {
        if (!el.isConnected || !canvas.contains(el) || el === canvas) return;
        // Hands off applets + form fields: unwrap text styles only!
        try {
            if (el.querySelector && el.querySelector('input,textarea,select,button,[contenteditable="false"]')) return;
        } catch (e) {}
        if (typeof fmtUnwrapInline === 'function') { fmtUnwrapInline(el); n++; }
    });
    if (!n) return false;
    try { selection.removeAllRanges(); selection.addRange(saved); } catch (e) {}
    playAeroClickSound(450, 0.08);
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
    if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
    return true;
}
function fmtExitFormattingNow() {
    if (typeof canvas === 'undefined' || !canvas) return false;
    // Only the selection (or the caret's spot) leaves its formatting: the chip is split there, never wiped out!
    if (window.kdDoc && kdDoc.exitFormatting) {
        let done = false;
        try { done = kdDoc.exitFormatting(canvas); } catch (err) { done = false; }
        if (done) { playAeroClickSound(450, 0.08); if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent(); return true; }
    }
    const selection = window.getSelection();
    if (!selection.rangeCount) return false;
    // Text selected? Strip its styles instead of hopping!
    if (!selection.isCollapsed) return fmtExitRemoveSelectedStyles();
    const n = selection.anchorNode;
    if (!n || !canvas.contains(n)) return false;
    if (n.nodeType === 1 && /^(INPUT|TEXTAREA|SELECT|BUTTON)$/.test(n.tagName)) return false;
    if (n.parentElement && n.parentElement.closest && n.parentElement.closest('input,textarea,select,button')) return false;
    const el = (n.nodeType === Node.TEXT_NODE) ? n.parentElement : n;
    // NOTE: span[style] covers class-less weight/size spans (font-weight dropdown,
    // font-size input) that span[class] alone can never match!
    const styled = (el && el.closest && el !== canvas)
        ? el.closest('span[class],span[style],b,strong,i,em,u,s,strike,code,font,a')
        : null;
    if (!styled || styled === canvas || !canvas.contains(styled)) return false;
    playAeroClickSound(450, 0.08);
    // At the very start? Hop back out front. Otherwise hop forward!
    let atStart = false;
    try {
        const probe = document.createRange();
        probe.selectNodeContents(styled);
        probe.setEnd(selection.anchorNode, selection.anchorOffset);
        atStart = probe.toString().length === 0;
    } catch (err) { atStart = false; }
    const r = document.createRange();
    if (atStart) r.setStartBefore(styled);
    else r.setStartAfter(styled);
    r.collapse(true);
    selection.removeAllRanges();
    selection.addRange(r);
    return true;
}
function fmtExitFormatting(e) {
    if (!e || (e.key !== 'E' && e.key !== 'e') || !e.shiftKey || !(e.metaKey || e.ctrlKey)) return false;
    if (typeof canvas === 'undefined' || !canvas) return false;
    const selection = window.getSelection();
    if (!selection.rangeCount) return false;
    const popOpen = document.querySelector('.modal-blur-gate.active') ||
        ['hl-popup', 'style-picker-popup', 'file-chip-popup'].some(function (id) {
            const p = document.getElementById(id);
            return p && !p.hidden;
        }) ||
        ['download-menu', 'insert-menu-popup'].some(function (id) {
            const p = document.getElementById(id);
            return p && p.style.display !== 'none';
        });
    if (popOpen) return false;
    try {
        return fmtExitFormattingNow();
    } catch (e) {
        return false;
    }
}

// --- BASIC INLINE STYLES (sidebar B/I/U/S!): selection wraps, collapsed caret
// gets a fresh element with the caret parked inside -- zero dependencies!
// Second press toggles OFF: unwraps the run instead of nesting! ---
function fmtBasicTagMatches(el, tag) {
    if (!el || el.nodeType !== 1) return false;
    const t = String(el.tagName || '').toUpperCase();
    if (tag === 'b') return t === 'B' || t === 'STRONG';
    if (tag === 'i') return t === 'I' || t === 'EM';
    if (tag === 'u') return t === 'U';
    if (tag === 's') return t === 'S' || t === 'STRIKE' || t === 'DEL';
    return false;
}
function fmtUnwrapInline(el) {
    if (!el || !el.parentNode) return;
    const parent = el.parentNode;
    while (el.firstChild) parent.insertBefore(el.firstChild, el);
    parent.removeChild(el);
    parent.normalize();
}
function fmtApplyBasicStyle(tag) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const allowed = { b: 1, i: 1, u: 1, s: 1 };
    tag = String(tag || '').toLowerCase();
    if (!allowed[tag]) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return false;
    const range = sel.getRangeAt(0);
    try {
        const nodeEl = function (n) {
            if (!n) return null;
            return (n.nodeType === Node.TEXT_NODE) ? n.parentElement : n;
        };
        // --- TOGGLE OFF: collapsed caret sitting in the style exits it for
        // the NEXT letter -- the word keeps its style, future typing is plain!
        // (Only a fresh empty tag gets removed outright!) ---
        if (range.collapsed) {
            const here = nodeEl(sel.anchorNode);
            const wrap = (here && here.closest && here !== canvas)
                ? here.closest('b,strong,i,em,u,s,strike,del')
                : null;
            let mine = wrap;
            while (mine && !fmtBasicTagMatches(mine, tag)) {
                mine = mine.parentElement && mine.parentElement.closest
                    ? mine.parentElement.closest('b,strong,i,em,u,s,strike,del')
                    : null;
            }
            if (mine && mine !== canvas && canvas.contains(mine)) {
                // Fresh empty pending tag? Remove it outright!
                if (((mine.textContent || '').replace(/[\s\u200B]/g, '')) === '') {
                    fmtUnwrapInline(mine);
                    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                    if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
                    return true;
                }
                // Real word: split-and-exit! Style stays, caret parks outside!
                let atStart = false, atEnd = false;
                try {
                    const p1 = document.createRange();
                    p1.selectNodeContents(mine);
                    p1.setEnd(sel.anchorNode, sel.anchorOffset);
                    atStart = p1.toString().length === 0;
                } catch (e) { atStart = false; }
                try {
                    const p2 = document.createRange();
                    p2.setStart(sel.anchorNode, sel.anchorOffset);
                    p2.setEnd(mine, mine.childNodes.length);
                    atEnd = p2.toString().length === 0;
                } catch (e) { atEnd = false; }
                try {
                    if (atStart) {
                        const caret = document.createRange();
                        caret.setStartBefore(mine);
                        caret.collapse(true);
                        sel.removeAllRanges();
                        sel.addRange(caret);
                    } else if (atEnd) {
                        const caret = document.createRange();
                        caret.setStartAfter(mine);
                        caret.collapse(true);
                        sel.removeAllRanges();
                        sel.addRange(caret);
                    } else {
                        const after = document.createRange();
                        after.setStart(sel.anchorNode, sel.anchorOffset);
                        after.setEnd(mine, mine.childNodes.length);
                        const frag = after.extractContents();
                        const clone = mine.cloneNode(false);
                        clone.appendChild(frag);
                        mine.parentNode.insertBefore(clone, mine.nextSibling);
                        const parent = mine.parentNode;
                        const idx = Array.prototype.indexOf.call(parent.childNodes, clone);
                        const caret = document.createRange();
                        caret.setStart(parent, idx);
                        caret.collapse(true);
                        sel.removeAllRanges();
                        sel.addRange(caret);
                    }
                } catch (e) {
                    const caret = document.createRange();
                    caret.setStartAfter(mine);
                    caret.collapse(true);
                    sel.removeAllRanges();
                    sel.addRange(caret);
                }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
                if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
                return true;
            }
            const el = document.createElement(tag);
            el.appendChild(document.createTextNode(''));
            range.insertNode(el);
            const caret = document.createRange();
            caret.setStart(el.firstChild, 0);
            caret.collapse(true);
            sel.removeAllRanges();
            sel.addRange(caret);
            if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
            return true;
        }
        // --- TOGGLE OFF: selection anchored inside the style unwraps it! ---
        const aWrapRaw = (function () {
            const a = nodeEl(sel.anchorNode);
            return (a && a.closest) ? a.closest('b,strong,i,em,u,s,strike,del') : null;
        })();
        const fWrapRaw = (function () {
            const f = nodeEl(sel.focusNode);
            return (f && f.closest) ? f.closest('b,strong,i,em,u,s,strike,del') : null;
        })();
        const matchUp = function (w) {
            let m = w;
            while (m && !fmtBasicTagMatches(m, tag)) {
                m = m.parentElement && m.parentElement.closest
                    ? m.parentElement.closest('b,strong,i,em,u,s,strike,del')
                    : null;
            }
            return (m && m !== canvas && canvas.contains(m)) ? m : null;
        };
        const aMine = matchUp(aWrapRaw);
        const fMine = matchUp(fWrapRaw);
        if (aMine || fMine) {
            const saved = range.cloneRange();
            if (aMine) fmtUnwrapInline(aMine);
            if (fMine && fMine !== aMine && fMine.isConnected) fmtUnwrapInline(fMine);
            // Styled descendants fully covered by the selection come off too!
            try {
                const host = range.commonAncestorContainer;
                const scope = (host && host.nodeType === 1) ? host : (host && host.parentElement);
                if (scope && scope.querySelectorAll) {
                    Array.from(scope.querySelectorAll('b,strong,i,em,u,s,strike,del')).forEach(function (d) {
                        if (!d.isConnected || !canvas.contains(d)) return;
                        if (!fmtBasicTagMatches(d, tag)) return;
                        let inside = false;
                        try {
                            if (typeof range.intersectsNode === 'function') inside = range.intersectsNode(d);
                            else if (sel.containsNode) inside = sel.containsNode(d, true);
                        } catch (e) { inside = false; }
                        if (inside) fmtUnwrapInline(d);
                    });
                }
            } catch (e) {}
            try {
                sel.removeAllRanges();
                sel.addRange(saved);
            } catch (e) {}
            if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
            return true;
        }
        const el = document.createElement(tag);
        el.appendChild(range.extractContents());
        range.insertNode(el);
        const reselected = document.createRange();
        reselected.selectNodeContents(el);
        sel.removeAllRanges();
        sel.addRange(reselected);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        if (typeof syncTopBarWithSelection === 'function') syncTopBarWithSelection();
        return true;
    } catch (err) { return false; }
}

function fmtWireExitAndBasic() {
    if (fmtWireExitAndBasic._done) return;
    fmtWireExitAndBasic._done = true;
    const ids = [
        ['fmt-exit-btn', null],
        ['fmt-bold-btn', 'b'],
        ['fmt-italic-btn', 'i'],
        ['fmt-underline-btn', 'u'],
        ['fmt-strike-btn', 's']
    ];
    ids.forEach(function (pair) {
        const btn = document.getElementById(pair[0]);
        if (!btn) return;
        btn.addEventListener('mousedown', function (e) { e.preventDefault(); });
        btn.addEventListener('click', function () {
            if (!pair[1]) {
                const pop = document.getElementById('hl-popup');
                if (pop) pop.hidden = true;
                // Sound + guarded call: a silent no-op here is exactly the
                // "click heard, nothing happens" symptom, so never fail quiet!
                playAeroClickSound(450, 0.08);
                try {
                    fmtExitFormattingNow();
                } catch (e) {
                    try {
                        if (typeof document.execCommand === 'function') {
                            canvas.focus();
                            document.execCommand('removeFormat', false, null);
                        }
                    } catch (ignore) {}
                }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            } else {
                playAeroClickSound(600, 0.08);
                let done = false;
                try {
                    done = fmtApplyBasicStyle(pair[1]);
                } catch (e) { done = false; }
                if (!done) {
                    // Helper bailed: fall back to execCommand rather than nothing!
                    try {
                        if (typeof document.execCommand === 'function') {
                            document.execCommand(
                                pair[1] === 'b' ? 'bold'
                                : pair[1] === 'i' ? 'italic'
                                : pair[1] === 'u' ? 'underline' : 'strikeThrough',
                                false, null);
                        }
                    } catch (e) {}
                }
                if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
            }
        });
    });
}

if (typeof canvas !== 'undefined' && canvas) {
    fmtWireSidebar();
    kdWireLockDialog();
    fmtWireInsertMenu();
    fmtWireFileChip();
    // Throttled: selectionchange storms (scroll/IME/caret drift) coalesce here
    // instead of rebuilding the inspector on every single tick!
    let fmtRefreshArmed = true;
    let fmtRefreshQueued = false;
    const fmtRefresh = function () {
        if (!fmtRefreshArmed) { fmtRefreshQueued = true; return; }
        fmtRefreshArmed = false;
        fmtUpdateScopeHint(); fmtRenderStyleList(); fmtSyncAlignButtons();
        setTimeout(function () {
            fmtRefreshArmed = true;
            if (fmtRefreshQueued) { fmtRefreshQueued = false; fmtRefresh(); }
        }, 120);
    };
    canvas.addEventListener('keyup', fmtRefresh);
    canvas.addEventListener('mouseup', fmtRefresh);
    document.addEventListener('selectionchange', fmtRefresh);
    document.addEventListener('keydown', function (e) {
        fmtExitFormatting(e);
    });
    document.addEventListener('DOMContentLoaded', function () {
        fmtWireSidebar();
        fmtRefresh();
        fmtUpdateResetButtons();
    });
}

// ==========================================
// LINKABLE FOOTNOTE CHIPS ([^label] refs + definitions!)
// Type "[^1] " for a jump chip, "[^1]: text " for its definition!
// ==========================================
function kdFootnoteSlug(label) {
    const s = String(label || '').toLowerCase().trim().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
    return s || 'note';
}
function kdFootnoteEnsureBacklink(slug) {
    if (typeof canvas === 'undefined' || !canvas) return;
    const def = document.getElementById('fn-' + slug);
    if (!def || !canvas.contains(def)) return;
    const refs = canvas.querySelectorAll('a.kd-footnote-ref[href="#fn-' + slug + '"]');
    if (!refs.length) return;
    let back = def.querySelector('a.kd-footnote-back');
    if (!back) {
        back = document.createElement('a');
        back.className = 'kd-footnote-back';
        back.textContent = '\u21A9';
        back.setAttribute('spellcheck', 'false');
        def.insertBefore(back, def.firstChild);
    }
    back.setAttribute('href', '#' + refs[0].id);
}
function kdInsertFootnoteRef(label, textNode, caretOffset, range, selection) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    const slug = kdFootnoteSlug(label);
    try {
        const tail = String(label || '');
        const r = document.createRange();
        r.setStart(textNode, caretOffset - (tail.length + 3));
        r.setEnd(textNode, caretOffset);
        r.deleteContents();
        const a = document.createElement('a');
        const existing = canvas.querySelectorAll('a.kd-footnote-ref[href="#fn-' + slug + '"]').length;
        a.id = 'fnref-' + slug + '-' + (existing + 1);
        a.className = 'kd-footnote-ref';
        a.setAttribute('href', '#fn-' + slug);
        a.setAttribute('spellcheck', 'false');
        a.textContent = label;
        r.insertNode(a);
        const sp = document.createTextNode(' ');
        a.parentNode.insertBefore(sp, a.nextSibling);
        const caret = document.createRange();
        caret.setStart(sp, 1);
        caret.collapse(true);
        selection.removeAllRanges();
        selection.addRange(caret);
        playAeroClickSound(600, 0.08);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        kdFootnoteEnsureBacklink(slug);
        return true;
    } catch (e) { return false; }
}
function kdInsertFootnoteDef(slug, label, bodyText, textNode, range, selection) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    try {
        const block = textNode.parentElement;
        if (!block || !canvas.contains(block) || textNode.previousSibling) return false;
        block.textContent = '';
        const def = document.createElement('div');
        def.className = 'kd-footnote-def';
        def.id = 'fn-' + slug;
        const tag = document.createElement('span');
        tag.className = 'kd-footnote-tag';
        tag.textContent = label;
        def.appendChild(tag);
        def.appendChild(document.createTextNode(' '));
        const span = document.createElement('span');
        span.className = 'kd-footnote-text';
        span.textContent = bodyText;
        def.appendChild(span);
        def.appendChild(document.createTextNode(' '));
        block.appendChild(def);
        const caret = document.createRange();
        caret.setStart(def.lastChild, 1);
        caret.collapse(true);
        selection.removeAllRanges();
        selection.addRange(caret);
        playAeroClickSound(600, 0.08);
        if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
        kdFootnoteEnsureBacklink(slug);
        return true;
    } catch (e) { return false; }
}
function kdTryFootnoteSpace(e, currentLineText, textNode, range, selection) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    if (!selection.isCollapsed) return false;
    try {
        const anchorEl = (textNode.nodeType === Node.TEXT_NODE) ? textNode.parentElement : textNode;
        if (anchorEl && anchorEl.closest && anchorEl.closest('a.kd-footnote-ref')) return false;
        // Reference only here: tail "[^label]" anywhere in the line!
        // (Definitions wait for Enter via kdTryFootnoteEnter!)
        const rm = /\[\^([^\]\s][^\]]*)\]$/.exec(currentLineText);
        if (rm) {
            e.preventDefault();
            return kdInsertFootnoteRef(rm[1], textNode, range.startOffset, range, selection);
        }
    } catch (err) {}
    return false;
}
function kdTryFootnoteEnter(e, selection, range) {
    if (typeof canvas === 'undefined' || !canvas) return false;
    if (!selection.isCollapsed) return false;
    try {
        const textNode = range.startContainer;
        if (!textNode || textNode.nodeType !== Node.TEXT_NODE) return false;
        // Whole line "[^label]: text" with caret at the very end!
        if (range.startOffset !== textNode.nodeValue.length) return false;
        const dm = /^\[\^([^\]\s][^\]]*)\]:\s(\S[\s\S]*)$/.exec(textNode.nodeValue);
        if (!dm) return false;
        e.preventDefault();
        return kdInsertFootnoteDef(kdFootnoteSlug(dm[1]), dm[1], dm[2], textNode, range, selection);
    } catch (err) {}
    return false;
}
function kdWireFootnotes() {
    if (kdWireFootnotes._done) return;
    kdWireFootnotes._done = true;
    if (typeof canvas === 'undefined' || !canvas) return;
    // Contenteditable eats link clicks: jump manually instead!
    canvas.addEventListener('click', function (e) {
        const a = e.target.closest ? e.target.closest('a.kd-footnote-ref,a.kd-footnote-back') : null;
        if (!a || !canvas.contains(a)) return;
        const href = a.getAttribute('href');
        if (!href || href.charAt(0) !== '#') return;
        const target = document.getElementById(href.slice(1));
        if (!target) return;
        e.preventDefault();
        try {
            if (typeof target.scrollIntoView === 'function') target.scrollIntoView();
        } catch (err) {}
        try {
            const r = document.createRange();
            r.selectNodeContents(target);
            r.collapse(true);
            const sel = window.getSelection();
            sel.removeAllRanges();
            sel.addRange(r);
        } catch (err) {}
    });
}

// ==========================================
// PART 15: DOCUMENT OUTLINE NAVIGATOR
// Live heading index in the left sidebar: click to jump,
// active row follows your caret!
// ==========================================
function kdOutlineJump(el) {
    if (!el || typeof canvas === 'undefined' || !canvas) return;
    try {
        canvas.focus();
        const r = document.createRange();
        r.selectNodeContents(el);
        r.collapse(true);
        const sel = window.getSelection();
        sel.removeAllRanges();
        sel.addRange(r);
        if (typeof el.scrollIntoView === 'function') {
            try { el.scrollIntoView({ block: 'start' }); } catch (e) { el.scrollIntoView(); }
        }
    } catch (e) {}
}

function kdActiveHeading() {
    if (typeof canvas === 'undefined' || !canvas) return null;
    const sel = window.getSelection();
    if (!sel.rangeCount || !canvas.contains(sel.anchorNode)) return null;
    const heads = Array.from(canvas.querySelectorAll('h1, h2, h3'));
    if (!heads.length) return null;
    const caret = sel.getRangeAt(0);
    let current = null;
    heads.forEach(function (h) {
        try {
            const hr = document.createRange();
            hr.selectNodeContents(h);
            hr.collapse(true);
            if (caret.compareBoundaryPoints(window.Range.START_TO_START, hr) >= 0) current = h;
        } catch (e) {}
    });
    return current;
}

function kdRenderOutline() {
    const list = document.getElementById('doc-outline-list');
    if (!list || typeof canvas === 'undefined' || !canvas) return;
    list.innerHTML = '';
    const heads = Array.from(canvas.querySelectorAll('h1, h2, h3'));
    if (!heads.length) {
        const p = document.createElement('p');
        p.className = 'outline-empty';
        p.textContent = 'No headings yet.';
        list.appendChild(p);
        return;
    }
    const active = kdActiveHeading();
    heads.forEach(function (h) {
        const level = h.tagName === 'H1' ? 1 : (h.tagName === 'H2' ? 2 : 3);
        const btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'outline-item outline-item-l' + level + (h === active ? ' active' : '');
        btn.textContent = h.textContent.trim().substring(0, 60) || ('Heading ' + level);
        btn.title = h.textContent.trim();
        btn.addEventListener('click', function () {
            playAeroClickSound(600, 0.08);
            kdOutlineJump(h);
            kdRenderOutline();
        });
        list.appendChild(btn);
    });
}

if (typeof canvas !== 'undefined' && canvas) {
    const kdOutlineRefresh = function () { kdRenderOutline(); };
    canvas.addEventListener('input', kdOutlineRefresh);
    canvas.addEventListener('keyup', kdOutlineRefresh);
    canvas.addEventListener('mouseup', kdOutlineRefresh);
    document.addEventListener('selectionchange', kdOutlineRefresh);
    document.addEventListener('DOMContentLoaded', function () {
        kdRenderOutline();
    });
    const outlineToggle = document.getElementById('outline-toggle-btn');
    if (outlineToggle) outlineToggle.addEventListener('click', function () {
        playAeroClickSound(450, 0.1);
        const section = document.querySelector('.outline-section');
        if (section) section.classList.toggle('collapsed');
    });
}

// ==========================================
// PART 16: DOCUMENT TABS (PAGES IN ONE DOCUMENT)
// Each tab is its own document; outlines nest inside tabs;
// everything persists to localStorage AND inside .kd files!
// ==========================================
var kdTabs = [];
var kdActiveTabId = null;
var kdExpandedTabs = {};
var KD_TABS_KEY = 'writeout_tabs_v1';
var KD_TAB_ACTIVE_KEY = 'writeout_tabs_active';

function kdTabId() {
    return 'tab-' + Date.now().toString(36) + '-' + Math.floor(Math.random() * 1e6).toString(36);
}

function kdActiveTab() {
    for (let i = 0; i < kdTabs.length; i++) {
        if (kdTabs[i].id === kdActiveTabId) return kdTabs[i];
    }
    return kdTabs[0] || null;
}

function kdSaveTabs() {
    try {
        localStorage.setItem(KD_TABS_KEY, JSON.stringify(kdTabs));
        localStorage.setItem(KD_TAB_ACTIVE_KEY, kdActiveTabId || '');
    } catch (e) {}
}

var KD_RESTORE_KEY = 'writeout_restore_docs';

// Restoring is ON by default (only an explicit '0' wipes on boot)!
function kdRestoreEnabled() {
    try { return localStorage.getItem(KD_RESTORE_KEY) !== '0'; } catch (e) { return true; }
}

function kdFreshTabs() {
    // Fresh start: wipe all pages + outlines, then seed one empty Main!
    try {
        localStorage.removeItem(KD_TABS_KEY);
        localStorage.removeItem(KD_TAB_ACTIVE_KEY);
        localStorage.removeItem('writedown_save_slot_1');
        localStorage.removeItem('writedown_save_slot_2');
    } catch (e) {}
    kdTabs = [{ id: kdTabId(), name: 'Main', html: '' }];
    kdActiveTabId = kdTabs[0].id;
    kdExpandedTabs = {};
    kdSaveTabs();
}

// There are no tabs any more: every tab a document has (an older save, a file, another editor) becomes PAGES of one document!
// Each one is separated by a page break, and a tab with a real name keeps it as a heading on its first page.
function kdTabsToPages(tabs) {
    if (!tabs || tabs.length <= 1) return tabs;
    const brk = '<div class="kd-pagebreak" contenteditable="false"><span>Page break</span></div>';
    const html = tabs.map(function (t, i) {
        const named = i > 0 && t.name && !/^(Main|Untitled|Tab \d+|Page \d+)$/.test(t.name);
        const esc = String(t.name || '').replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; });
        return (named ? '<h2 class="header-2">' + esc + '</h2>' : '') + (t.html || '');
    }).join(brk);
    return [{ id: tabs[0].id, name: 'Main', html: html }];
}

function kdLoadTabs() {
    if (!kdRestoreEnabled()) { kdFreshTabs(); return; }
    // Restore the saved document: pages, outlines, and active tab survive reloads!
    kdTabs = [];
    kdActiveTabId = null;
    try {
        const raw = localStorage.getItem(KD_TABS_KEY);
        if (raw) {
            const parsed = JSON.parse(raw);
            if (Array.isArray(parsed)) {
                parsed.forEach(function (t) {
                    if (t && typeof t.id === 'string') {
                        kdTabs.push({ id: t.id, name: String(t.name || 'Untitled').substring(0, 60), html: typeof t.html === 'string' ? t.html : '' });
                    }
                });
            }
        }
    } catch (e) { kdTabs = []; }
    kdTabs = kdTabsToPages(kdTabs);
    if (!kdTabs.length) {
        let legacy = '';
        try { legacy = localStorage.getItem('writedown_save_slot_1') || ''; } catch (e) {}
        kdTabs = [{ id: kdTabId(), name: 'Main', html: legacy }];
    }
    try {
        const aid = localStorage.getItem(KD_TAB_ACTIVE_KEY);
        if (aid && kdTabs.some(function (t) { return t.id === aid; })) kdActiveTabId = aid;
    } catch (e) {}
    if (!kdActiveTabId || !kdTabs.some(function (t) { return t.id === kdActiveTabId; })) kdActiveTabId = kdTabs[0].id;
    kdSaveTabs();
}

function kdTabHeadings(tab) {
    try {
        const tmp = document.createElement('div');
        tmp.innerHTML = tab.html || '';
        return Array.from(tmp.querySelectorAll('h1, h2, h3')).map(function (h) {
            return { level: h.tagName === 'H1' ? 1 : (h.tagName === 'H2' ? 2 : 3), text: (h.textContent || '').trim().substring(0, 60) || ('Heading') };
        });
    } catch (e) { return []; }
}

function kdActivateTab(id, headIdx) {
    const tab = kdTabs.find(function (t) { return t.id === id; });
    if (!tab || typeof canvas === 'undefined' || !canvas) return;
    const cur = kdActiveTab();
    if (cur) cur.html = canvas.innerHTML;
    kdActiveTabId = id;
    canvas.innerHTML = tab.html || '';
    kdSaveTabs();
    kdHydrateInteractions();
    kdRenderTabs();
    kdRenderOutline();
    if (typeof headIdx === 'number') {
        const heads = canvas.querySelectorAll('h1, h2, h3');
        if (heads[headIdx]) kdOutlineJump(heads[headIdx]);
    } else {
        try {
            const r = document.createRange();
            r.selectNodeContents(canvas);
            r.collapse(true);
            const sel = window.getSelection();
            sel.removeAllRanges();
            sel.addRange(r);
            canvas.focus();
        } catch (e) {}
    }
    if (typeof autoSaveCanvasContent === 'function') autoSaveCanvasContent();
}

function kdRenderTabs() {
    const list = document.getElementById('doc-tabs-list');
    if (!list) return;
    list.innerHTML = '';
    kdTabs.forEach(function (tab) {
        const row = document.createElement('div');
        row.className = 'tab-row';
        const heads = kdTabHeadings(tab);
        if (heads.length) {
            const exp = document.createElement('button');
            exp.type = 'button';
            exp.className = 'outline-toggle';
            exp.title = kdExpandedTabs[tab.id] ? 'Hide outline' : 'Show outline';
            exp.textContent = kdExpandedTabs[tab.id] ? '▾' : '▸';
            exp.addEventListener('click', function (e) {
                e.stopPropagation();
                playAeroClickSound(500, 0.06);
                if (kdExpandedTabs[tab.id]) delete kdExpandedTabs[tab.id];
                else kdExpandedTabs[tab.id] = true;
                kdRenderTabs();
            });
            row.appendChild(exp);
        }
        const name = document.createElement('button');
        name.type = 'button';
        name.className = 'outline-item' + (tab.id === kdActiveTabId ? ' active' : '');
        name.textContent = tab.name;
        name.title = tab.name;
        name.addEventListener('click', function () {
            if (tab.id === kdActiveTabId) return;
            playAeroClickSound(600, 0.08);
            kdActivateTab(tab.id);
        });
        name.addEventListener('dblclick', function (e) {
            e.stopPropagation();
            if (name.querySelector('input')) return;
            playAeroClickSound(600, 0.08);
            const input = document.createElement('input');
            input.type = 'text';
            input.className = 'tab-rename-input';
            input.value = tab.name;
            input.maxLength = 60;
            name.textContent = '';
            name.appendChild(input);
            try { input.focus(); input.select(); } catch (err) {}
            let done = false;
            const commit = function (save) {
                if (done) return;
                done = true;
                const next = input.value.trim().substring(0, 60);
                if (save && next) {
                    tab.name = next;
                    kdSaveTabs();
                }
                kdRenderTabs();
            };
            input.addEventListener('keydown', function (ev) {
                ev.stopPropagation();
                if (ev.key === 'Enter') { ev.preventDefault(); commit(true); }
                else if (ev.key === 'Escape') { commit(false); }
            });
            input.addEventListener('blur', function () { commit(true); });
            input.addEventListener('click', function (ev) { ev.stopPropagation(); });
            input.addEventListener('mousedown', function (ev) { ev.stopPropagation(); });
            input.addEventListener('dblclick', function (ev) { ev.stopPropagation(); });
        });
        row.appendChild(name);
        if (kdTabs.length > 1) {
            const close = document.createElement('button');
            close.type = 'button';
            close.className = 'outline-toggle';
            close.textContent = '✕';
            close.title = 'Close page';
            close.addEventListener('click', function (e) {
                e.stopPropagation();
                let ok = true;
                if (tab.html && tab.html.trim()) {
                    try { ok = !window.confirm || window.confirm('Delete page "' + tab.name + '"?') !== false; }
                    catch (err) { ok = true; }
                }
                if (!ok) return;
                playAeroClickSound(350, 0.1);
                kdTabs = kdTabs.filter(function (t) { return t.id !== tab.id; });
                delete kdExpandedTabs[tab.id];
                if (kdActiveTabId === tab.id) {
                    kdActiveTabId = kdTabs[0].id;
                    canvas.innerHTML = kdTabs[0].html || '';
                    kdHydrateInteractions();
                    kdRenderOutline();
                }
                kdSaveTabs();
                kdRenderTabs();
            });
            row.appendChild(close);
        }
        list.appendChild(row);
        if (kdExpandedTabs[tab.id]) {
            heads.forEach(function (h, idx) {
                const hb = document.createElement('button');
                hb.type = 'button';
                hb.className = 'outline-item tab-head outline-item-l' + h.level;
                hb.textContent = h.text;
                hb.title = h.text;
                hb.addEventListener('click', function () {
                    playAeroClickSound(600, 0.08);
                    kdActivateTab(tab.id, idx);
                });
                list.appendChild(hb);
            });
        }
    });
}

// --- Tabs fence inside .kd files (appended after the canvas HTML!) ---
function kdTabsFence() {
    let out = '\n---tabs---\n';
    kdTabs.forEach(function (t) {
        const html = (t.id === kdActiveTabId && typeof canvasViewport !== 'undefined' && canvasViewport)
            ? canvasViewport.innerHTML : t.html;
        out += '- name: ' + JSON.stringify(t.name) + '\n';
        out += '  html: ' + JSON.stringify(html || '') + '\n';
    });
    return out;
}

function kdParseTabsFence(text) {
    const marker = '\n---tabs---\n';
    const idx = text.indexOf(marker);
    if (idx === -1) return { html: text, tabs: null };
    const tabs = [];
    let cur = null;
    text.substring(idx + marker.length).split('\n').forEach(function (ln) {
        let m = ln.match(/^\s*-\s*name:\s*(.*)\s*$/);
        if (m) {
            cur = { name: '', html: '' };
            tabs.push(cur);
            try { cur.name = JSON.parse(m[1]); } catch (e) { cur.name = m[1]; }
            return;
        }
        m = ln.match(/^\s*html:\s*(.*)\s*$/);
        if (m && cur) {
            try { cur.html = JSON.parse(m[1]); } catch (e) { cur.html = m[1]; }
        }
    });
    return { html: text.substring(0, idx), tabs: tabs.length ? tabs : null };
}

function kdRestoreTabs(tabs) {
    kdTabs = tabs.map(function (t) {
        return { id: kdTabId(), name: String(t.name || 'Untitled').substring(0, 60), html: typeof t.html === 'string' ? t.html : '' };
    });
    kdTabs = kdTabsToPages(kdTabs);
    if (!kdTabs.length) kdTabs = [{ id: kdTabId(), name: 'Main', html: '' }];
    kdActiveTabId = kdTabs[0].id;
    kdExpandedTabs = {};
    kdSaveTabs();
    return kdTabs[0].html || '';
}

if (typeof canvas !== 'undefined' && canvas) {
    kdLoadTabs();
    try { canvas.innerHTML = (kdActiveTab() || {}).html || ''; } catch (e) {}
    kdRenderTabs();
    kdRenderOutline();
    kdHydrateInteractions();
    isInitialBootSync = false;
    // Tag compiles + applet builds mutate the DOM with no input event --
    // watch mutations (debounced) so nothing un-renders on reload!
    // (Clock hands tick every second: pure clock batches never schedule saves!)
    let kdSaveTimer = null;
    if (typeof MutationObserver === 'function') {
        try {
            const kdObs = new MutationObserver(function (recs) {
                let relevant = false;
                for (const r of recs) {
                    const t = r.target;
                    const scope = (t && t.nodeType === 1) ? t : (t && t.parentElement);
                    if (scope && scope.closest && scope.closest('.applet-gadget-clock, .applet-gadget-system-clock')) continue;
                    relevant = true;
                    break;
                }
                if (!relevant || kdSaveTimer) return;
                kdSaveTimer = setTimeout(function () {
                    kdSaveTimer = null;
                    try {
                        if (typeof kdActiveTab === 'function' && typeof kdSaveTabs === 'function') {
                            const t = kdActiveTab();
                            if (t) t.html = canvas.innerHTML;
                            kdSaveTabs();
                        }
                    } catch (e) {}
                }, 300);
            });
            kdObs.observe(canvas, { childList: true, subtree: true, characterData: true, attributes: true });
        } catch (e) {}
    }
    canvas.addEventListener('input', function () {
        const t = kdActiveTab();
        if (t) {
            t.html = canvas.innerHTML;
            kdSaveTabs();
        }
        kdRenderTabs();
        kdRenderOutline();
    });
    document.addEventListener('DOMContentLoaded', function () {
        kdRenderTabs();
        kdRenderOutline();
    });
    const tabsAddBtn = document.getElementById('tabs-add-btn');
    if (tabsAddBtn) tabsAddBtn.addEventListener('click', function () {
        playAeroClickSound(700, 0.1);
        let n = kdTabs.length + 1;
        while (kdTabs.some(function (t) { return t.name === 'Tab ' + n; })) n++;
        kdTabs.push({ id: kdTabId(), name: 'Tab ' + n, html: '' });
        kdSaveTabs();
        kdActivateTab(kdTabs[kdTabs.length - 1].id);
    });
    const tabsToggleBtn = document.getElementById('tabs-toggle-btn');
    if (tabsToggleBtn) tabsToggleBtn.addEventListener('click', function () {
        playAeroClickSound(450, 0.1);
        const section = document.querySelector('.tabs-section');
        if (section) section.classList.toggle('collapsed');
    });
}
// ==========================================
// ENTER NEVER DRAGS A CHIP ONTO THE NEW LINE!
// Browsers copy an inline style (like a Keydown chip) onto the empty new line, so
// the next letters came out chipped and Enter seemed to "bring the cursor back"!
// ==========================================
if (typeof canvas !== 'undefined' && canvas) {
    canvas.addEventListener('input', function (e) {
        if (e.inputType !== 'insertParagraph' && e.inputType !== 'insertLineBreak') return;
        const sel = window.getSelection();
        if (!sel.rangeCount || !sel.isCollapsed) return;
        const n = sel.anchorNode;
        let el = n && (n.nodeType === 1 ? n : n.parentElement);
        let top = null;
        while (el && el !== canvas && canvas.contains(el) && el.tagName === 'SPAN' && el.className && String(el.className).trim() &&
               !(el.textContent || '').replace(/[\s​]/g, '') && !el.querySelector('input,select,textarea,[contenteditable="false"]')) {
            top = el;
            el = el.parentElement;
        }
        if (!top) return;
        const host = top.parentNode;
        const idx = Array.prototype.indexOf.call(host.childNodes, top);
        while (top.firstChild) host.insertBefore(top.firstChild, top);
        top.remove();
        if (!host.firstChild) host.appendChild(document.createElement('br'));
        const r = document.createRange();
        r.setStart(host, Math.min(idx, host.childNodes.length));
        r.collapse(true);
        sel.removeAllRanges();
        sel.addRange(r);
    });
}

// ==========================================
// SELECTION TRUTH: the highlight must show EXACTLY what Delete will remove!
// When a drag ends at the page margin the browser may select a line break without
// painting it, so every selected line break gets its own little highlight tab!
// ==========================================
(function () {
    if (typeof canvas === 'undefined' || !canvas) return;
    const COLOR = location.pathname.indexOf('bitbook') !== -1 ? 'rgba(168, 85, 247, 0.4)' : 'rgba(20, 149, 255, 0.35)';
    let layer = null, queued = false;
    const LEAF_BLOCKS = 'div, p, h1, h2, h3, h4, h5, h6, blockquote, li, pre';
    const NESTED = 'div, p, h1, h2, h3, h4, h5, h6, blockquote, li, ul, ol, pre';
    function ensure() {
        if (layer) return layer;
        layer = document.createElement('div');
        layer.id = 'selection-linebreak-layer';
        layer.setAttribute('aria-hidden', 'true');
        layer.style.cssText = 'position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;z-index:40';
        document.body.appendChild(layer);
        return layer;
    }
    function draw() {
        queued = false;
        const L = ensure();
        L.textContent = '';
        const sel = window.getSelection();
        if (!sel || !sel.rangeCount || sel.isCollapsed || !canvas.contains(sel.anchorNode) || !canvas.contains(sel.focusNode)) return;
        const R = sel.getRangeAt(0);
        const blocks = [].filter.call(canvas.querySelectorAll(LEAF_BLOCKS), function (b) { return !b.querySelector(NESTED); });
        const frag = document.createDocumentFragment();
        blocks.forEach(function (b, i) {
            if (!R.intersectsNode(b) || i === blocks.length - 1) return;
            const br = document.createRange();
            br.selectNodeContents(b);
            // The selection must run PAST the end of this line to include its line break!
            if (R.compareBoundaryPoints(Range.END_TO_END, br) <= 0) return;
            let rect = null;
            const rs = br.getClientRects();
            if (rs.length && (b.textContent || '').length) rect = rs[rs.length - 1];
            const bb = b.getBoundingClientRect();
            const x = rect ? rect.right : bb.left;
            const y = rect ? rect.top : bb.top;
            const h = rect ? rect.height : Math.min(bb.height, 28);
            if (!h || y + h < 0 || y > window.innerHeight) return;
            const tab = document.createElement('div');
            tab.style.cssText = 'position:fixed;left:' + x + 'px;top:' + y + 'px;width:9px;height:' + h + 'px;background:' + COLOR + ';border-radius:0 3px 3px 0';
            frag.appendChild(tab);
        });
        L.appendChild(frag);
    }
    function soon() { if (!queued) { queued = true; requestAnimationFrame(draw); } }
    document.addEventListener('selectionchange', soon);
    document.addEventListener('mouseup', soon, true);
    window.addEventListener('resize', soon);
    document.addEventListener('scroll', soon, true);
})();

// ==========================================
// MULTI-LINE DELETE, THE SAME IN EVERY BROWSER!
// When a selection spans several lines, the app deletes EXACTLY the range you see
// highlighted (some browsers only delete the last line when a drag ends at the margin)!
// ==========================================
(function () {
    if (typeof canvas === 'undefined' || !canvas) return;
    const ed = canvas;
    return; // Replaced by block-editor.js (every line is its own box now)!
    const LEAF = 'div, p, h1, h2, h3, h4, h5, h6, blockquote, li, pre';
    const NESTED = 'div, p, h1, h2, h3, h4, h5, h6, blockquote, li, ul, ol, pre, table';
    let busy = false, lastUndo = null;

    function leafOf(node) {
        let n = node && (node.nodeType === 1 ? node : node.parentNode);
        while (n && n !== ed) {
            if (n.matches && n.matches(LEAF) && !n.querySelector(NESTED)) return n;
            n = n.parentNode;
        }
        return null;
    }
    // A boundary that sits directly on the canvas points at a child: use that child's leaf!
    function boundaryLeaf(container, offset, isEnd) {
        if (container === ed) {
            const kids = ed.childNodes;
            const k = isEnd ? kids[offset - 1] : kids[offset];
            if (!k) return null;
            if (k.nodeType === 1) { const inner = k.matches && k.matches(LEAF) && !k.querySelector(NESTED) ? k : null; if (inner) return inner; const leaves = k.querySelectorAll(LEAF); const flt = [].filter.call(leaves, function (x) { return !x.querySelector(NESTED); }); return flt.length ? (isEnd ? flt[flt.length - 1] : flt[0]) : null; }
            return null;
        }
        return leafOf(container);
    }
    function spans() {
        const sel = window.getSelection();
        if (!sel || !sel.rangeCount || sel.isCollapsed || !ed.contains(sel.anchorNode) || !ed.contains(sel.focusNode)) return null;
        const R = sel.getRangeAt(0);
        const sb = boundaryLeaf(R.startContainer, R.startOffset, false);
        const eb = boundaryLeaf(R.endContainer, R.endOffset, true);
        // Both ends inside the same line (or the same loose text): the browser handles it!
        if (sb === eb) return null;
        return { R: R, sb: sb, eb: eb, sel: sel };
    }
    function textOffset(range) {
        const pre = document.createRange();
        pre.selectNodeContents(ed);
        pre.setEnd(range.startContainer, range.startOffset);
        return pre.toString().length;
    }
    function deleteSpan(info) {
        if (busy) return;
        busy = true;
        try {
            const R = info.R, sb = info.sb, eb = info.eb, sel = info.sel;
            lastUndo = { html: ed.innerHTML, off: textOffset(R), at: Date.now() };
            const sc = R.startContainer, so = R.startOffset;
            R.deleteContents();
            if (eb && eb !== sb && eb.isConnected) {
                const parent = eb.parentNode;
                if (sb && sb.isConnected && sb !== eb) {
                    // Join the rest of the last line onto the first line!
                    if (!sb.textContent.length && !sb.querySelector('img, input, select, [contenteditable="false"]')) sb.querySelectorAll('br').forEach(function (b) { b.remove(); });
                    while (eb.firstChild) {
                        if (eb.firstChild.nodeName === 'BR' && eb.childNodes.length === 1 && sb.childNodes.length) { eb.firstChild.remove(); break; }
                        sb.appendChild(eb.firstChild);
                    }
                    if (!sb.firstChild) sb.appendChild(document.createElement('br'));
                } else {
                    // The first line is loose text on the canvas: pull the last line's content out beside it!
                    while (eb.firstChild) parent.insertBefore(eb.firstChild, eb);
                }
                let p = parent;
                eb.remove();
                while (p && p !== ed && !p.firstChild) { const up = p.parentNode; p.remove(); p = up; }
            }
            const r = document.createRange();
            try {
                if (sc.isConnected) { r.setStart(sc, Math.min(so, sc.nodeType === 3 ? sc.nodeValue.length : sc.childNodes.length)); }
                else if (sb && sb.isConnected) r.setStart(sb, 0);
                else r.setStart(ed, 0);
            } catch (e) { r.setStart(ed, 0); }
            r.collapse(true);
            sel.removeAllRanges();
            sel.addRange(r);
            const mine = lastUndo;
            ed.dispatchEvent(new InputEvent('input', { bubbles: true, inputType: 'deleteContent' }));
            mine.after = ed.innerHTML;
            lastUndo = mine;
        } finally { busy = false; }
    }
    ed.addEventListener('keydown', function (e) {
        if (e.isComposing || e.ctrlKey || e.metaKey || e.altKey) return;
        const del = e.key === 'Backspace' || e.key === 'Delete';
        const typing = e.key === 'Enter' || (e.key && e.key.length === 1);
        if (!del && !typing) return;
        const info = spans();
        if (!info) return;
        if (del) e.preventDefault();
        deleteSpan(info);
    }, true);
    ed.addEventListener('beforeinput', function (e) {
        if (busy || !e.inputType) return;
        const del = e.inputType.indexOf('delete') === 0;
        const ins = e.inputType.indexOf('insert') === 0 && e.inputType !== 'insertParagraph';
        if (!del && !ins) return;
        const info = spans();
        if (!info) return;
        if (del) e.preventDefault();
        deleteSpan(info);
    });
    ed.addEventListener('cut', function (e) {
        const info = spans();
        if (!info) return;
        try {
            const holder = document.createElement('div');
            holder.appendChild(info.R.cloneContents());
            e.clipboardData.setData('text/plain', info.sel.toString());
            e.clipboardData.setData('text/html', holder.innerHTML);
            e.preventDefault();
        } catch (err) { return; }
        deleteSpan(info);
    }, true);
    // Writeout has no snapshot undo: Cmd/Ctrl+Z right after a multi-line delete puts it back!
    if (typeof bbUndo !== 'function') {
        ed.addEventListener('input', function (e) { if (e.isTrusted) lastUndo = null; });
        ed.addEventListener('keydown', function (e) {
            if (!lastUndo || !lastUndo.after || !(e.metaKey || e.ctrlKey) || e.shiftKey || String(e.key).toLowerCase() !== 'z') return;
            if (ed.innerHTML !== lastUndo.after) { lastUndo = null; return; }
            e.preventDefault();
            ed.innerHTML = lastUndo.html;
            const w = document.createTreeWalker(ed, NodeFilter.SHOW_TEXT);
            let t, left = lastUndo.off;
            const r = document.createRange();
            r.setStart(ed, 0);
            while ((t = w.nextNode())) { if (left <= t.nodeValue.length) { r.setStart(t, left); break; } left -= t.nodeValue.length; }
            r.collapse(true);
            const s = window.getSelection();
            s.removeAllRanges();
            s.addRange(r);
            lastUndo = null;
            ed.dispatchEvent(new InputEvent('input', { bubbles: true, inputType: 'historyUndo' }));
        }, true);
    }
})();
