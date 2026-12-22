# radix: js wrap
# Vida games, part 5: the menu behind the Break button. Pick a game; leaving a game (Esc or the X) brings you back here.
js("'use strict'")
root = None
HK = "123456789abcdefghijkl"
@arrow
def _cbcrze_1(k):
    try:
        return (+localStorage.getItem(k)) or 0
    except Exception as e:
        return 0
best = _cbcrze_1
GAMES = [{"name": "Pool Volleyball", "desc": "Swim around a pool seen from above and keep the rally going with your pool buddy.", "icon": "ball", "key": "vida_volley_best", "unit": " points", "go": lambda: window.VidaVolley.open()}, {"name": "Poolshake Bar", "desc": "Pick the right ingredients, blend a Poolshake and serve it to the customer who ordered it.", "icon": "cup", "key": "vida_shake_best", "unit": " coins", "go": lambda: window.GameKit.shake(back)}, {"name": "Poolside Dodgeball", "desc": "Dodge the throws, grab the loose balls and knock out the other team.", "icon": "dodge", "key": "vida_dodge_best", "unit": " knockouts", "go": lambda: window.GameKit.dodge(back)}, {"name": "Don't Get Splashed", "desc": "Cross a new playground every level, dodge the water and go down the slide to win.", "icon": "drop", "key": "vida_splash_best", "unit": " levels", "go": lambda: window.GameKit.splash(back)}, {"name": "Lap Splash", "desc": "Tap left and right to swim, change lanes to dodge floaties, and beat your rivals to the wall.", "icon": "swim", "key": "vida_swim_best", "unit": " points", "go": lambda: window.GameKit.swim(back)}, {"name": "Floatie Hopper", "desc": "Hop across the pool from floatie to floatie before you fall in the water.", "icon": "hop", "key": "vida_hop_best", "unit": " crossings", "go": lambda: window.GameKit.hop(back)}, {"name": "Cannonball Contest", "desc": "Lock the angle and the power, jump off the board and splash into the target ring.", "icon": "cannon", "key": "vida_cannon_best", "unit": " points", "go": lambda: window.GameKit.cannon(back)}, {"name": "Balloon Catch", "desc": "Catch falling water balloons in your bucket and dodge the rocks.", "icon": "bucket", "key": "vida_balloon_best", "unit": " points", "go": lambda: window.GameKit.balloon(back)}, {"name": "Duck Pop", "desc": "Pop the ducks as they bob up out of the water, and leave the spiky urchins alone.", "icon": "duck", "key": "vida_duck_best", "unit": " points", "go": lambda: window.GameKit.duck(back)}, {"name": "Slide Runner", "desc": "Race down a winding water slide, dodge the floaties and grab the rings.", "icon": "slide", "key": "vida_slide_best", "unit": " points", "go": lambda: window.GameKit.slide(back)}, {"name": "Splash Beats", "desc": "A rhythm game: hit each drop on the line in time with the beat.", "icon": "beat", "key": "vida_beats_best", "unit": " points", "go": lambda: window.GameKit.beats(back)}, {"name": "Echo Swimmers", "desc": "A time loop: every run you finish comes back as an echo that can hold a plate while you swim through the gate.", "icon": "echo", "key": "vida_echo_best", "unit": " levels", "go": lambda: window.GameKit.echo(back)}, {"name": "Tween Tuner", "desc": "Copy a hidden motion by tuning an easing curve. The same curves Vida animates with.", "icon": "tune", "key": "vida_tune_best", "unit": " points", "go": lambda: window.GameKit.tune(back)}, {"name": "Duck Ripples", "desc": "Send out waves to herd the ducklings into the safe ring. Waves push, so aim from the other side.", "icon": "ripple", "key": "vida_ripple_best", "unit": " levels", "go": lambda: window.GameKit.ripple(back)}, {"name": "Noodle Swing", "desc": "Swing on a pool noodle from hook to hook. Let go at the right moment to fly far.", "icon": "swing", "key": "vida_swing_best", "unit": " metres", "go": lambda: window.GameKit.swing(back)}, {"name": "Poolfight", "desc": "Gear up in the plaza shop with a pool noodle and 12 unique water weapons (bubbles, jellyfish, mines, turrets and more), then fight wave after wave. Your gear is saved.", "icon": "fight", "key": "vida_fight_best", "unit": " waves", "go": lambda: window.GameKit.fight(back)}]
def onKey(e):
    if not root:
        return
    e.stopImmediatePropagation()
    if e.type != "keydown":
        return
    if e.key == "Escape":
        close()
        return
    n = HK.indexOf(e.key.toLowerCase())
    if (n >= 0) and (n < GAMES.length):
        e.preventDefault()
        launch(n)
def launch(i):
    close(True)
    GAMES[i].go()
def open():
    if root:
        return
    root = document.createElement("div")
    root.className = "hub"
    root.innerHTML = ("<div class=\"hubcard\"><button class=\"ib hubx\" aria-label=\"Close\" title=\"Back to editing (Esc)\">" + window.Vida.icon("x")) + "</button><h2><i>Take a</i> <u>break</u></h2><p class=\"note\">Pick a game. Your project stays exactly as it is.</p><div class=\"hubgrid\"></div></div>"
    grid = root.querySelector(".hubgrid")
    @arrow
    def _cbcrze_2(g, i):
        b = best(g.key)
        c = document.createElement("button")
        c.className = "gcard"
        c.innerHTML = ((((((((("<span class=\"gpv\">" + window.Vida.icon(g.icon)) + "</span><b>") + g.name) + "</b><span class=\"gd\">") + g.desc) + "</span><span class=\"gb\">") + ((("Best: " + b) + g.unit) if b else "Not played yet")) + "</span><kbd>") + HK[i].toUpperCase()) + "</kbd>"
        c.onclick = lambda: launch(i)
        grid.appendChild(c)
    GAMES.forEach(_cbcrze_2)
    root.querySelector(".hubx").onclick = lambda: close()
    @arrow
    def _cbcrze_3(e):
        if e.target == root:
            close()
    root.addEventListener("pointerdown", _cbcrze_3)
    document.addEventListener("keydown", onKey, True)
    document.addEventListener("keyup", onKey, True)
    document.body.appendChild(root)
    if window.VidaBg:
        VidaBg.paused = True
def close(keepBg):
    if not root:
        return
    document.removeEventListener("keydown", onKey, True)
    document.removeEventListener("keyup", onKey, True)
    root.remove()
    root = None
    if (not keepBg) and window.VidaBg:
        VidaBg.paused = False
def back():
    setTimeout(open, 0)
js(r"""window.VidaGames = { open, close, back, get isOpen() { return !!root; } };""")
