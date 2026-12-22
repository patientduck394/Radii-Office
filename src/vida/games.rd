# radix: js strict wrap
# Vida games, part 5: the menu behind the Break button. Pick a game; leaving a game (Esc or the X) brings you back here.
root = None
HK = "123456789abcdefghijkl"
def best(k):
    try:
        return +localStorage.getItem(k) or 0
    except Exception as e:
        return 0
def go_2():
    return window.VidaVolley.open()
def go_3():
    return window.GameKit.shake(back)
def go_4():
    return window.GameKit.dodge(back)
def go_5():
    return window.GameKit.splash(back)
def go_6():
    return window.GameKit.swim(back)
def go_7():
    return window.GameKit.hop(back)
def go_8():
    return window.GameKit.cannon(back)
def go_9():
    return window.GameKit.balloon(back)
def go_10():
    return window.GameKit.duck(back)
def go_11():
    return window.GameKit.slide(back)
def go_12():
    return window.GameKit.beats(back)
def go_13():
    return window.GameKit.echo(back)
def go_14():
    return window.GameKit.tune(back)
def go_15():
    return window.GameKit.ripple(back)
def go_16():
    return window.GameKit.swing(back)
def go_17():
    return window.GameKit.fight(back)
GAMES = [{"name": "Pool Volleyball", "desc": "Swim around a pool seen from above and keep the rally going with your pool buddy.", "icon": "ball", "key": "vida_volley_best", "unit": " points", "go": go_2}, {"name": "Poolshake Bar", "desc": "Pick the right ingredients, blend a Poolshake and serve it to the customer who ordered it.", "icon": "cup", "key": "vida_shake_best", "unit": " coins", "go": go_3}, {"name": "Poolside Dodgeball", "desc": "Dodge the throws, grab the loose balls and knock out the other team.", "icon": "dodge", "key": "vida_dodge_best", "unit": " knockouts", "go": go_4}, {"name": "Don't Get Splashed", "desc": "Cross a new playground every level, dodge the water and go down the slide to win.", "icon": "drop", "key": "vida_splash_best", "unit": " levels", "go": go_5}, {"name": "Lap Splash", "desc": "Tap left and right to swim, change lanes to dodge floaties, and beat your rivals to the wall.", "icon": "swim", "key": "vida_swim_best", "unit": " points", "go": go_6}, {"name": "Floatie Hopper", "desc": "Hop across the pool from floatie to floatie before you fall in the water.", "icon": "hop", "key": "vida_hop_best", "unit": " crossings", "go": go_7}, {"name": "Cannonball Contest", "desc": "Lock the angle and the power, jump off the board and splash into the target ring.", "icon": "cannon", "key": "vida_cannon_best", "unit": " points", "go": go_8}, {"name": "Balloon Catch", "desc": "Catch falling water balloons in your bucket and dodge the rocks.", "icon": "bucket", "key": "vida_balloon_best", "unit": " points", "go": go_9}, {"name": "Duck Pop", "desc": "Pop the ducks as they bob up out of the water, and leave the spiky urchins alone.", "icon": "duck", "key": "vida_duck_best", "unit": " points", "go": go_10}, {"name": "Slide Runner", "desc": "Race down a winding water slide, dodge the floaties and grab the rings.", "icon": "slide", "key": "vida_slide_best", "unit": " points", "go": go_11}, {"name": "Splash Beats", "desc": "A rhythm game: hit each drop on the line in time with the beat.", "icon": "beat", "key": "vida_beats_best", "unit": " points", "go": go_12}, {"name": "Echo Swimmers", "desc": "A time loop: every run you finish comes back as an echo that can hold a plate while you swim through the gate.", "icon": "echo", "key": "vida_echo_best", "unit": " levels", "go": go_13}, {"name": "Tween Tuner", "desc": "Copy a hidden motion by tuning an easing curve. The same curves Vida animates with.", "icon": "tune", "key": "vida_tune_best", "unit": " points", "go": go_14}, {"name": "Duck Ripples", "desc": "Send out waves to herd the ducklings into the safe ring. Waves push, so aim from the other side.", "icon": "ripple", "key": "vida_ripple_best", "unit": " levels", "go": go_15}, {"name": "Noodle Swing", "desc": "Swing on a pool noodle from hook to hook. Let go at the right moment to fly far.", "icon": "swing", "key": "vida_swing_best", "unit": " metres", "go": go_16}, {"name": "Poolfight", "desc": "Gear up in the plaza shop with a pool noodle and 12 unique water weapons (bubbles, jellyfish, mines, turrets and more), then fight wave after wave. Your gear is saved.", "icon": "fight", "key": "vida_fight_best", "unit": " waves", "go": go_17}]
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
    if n >= 0 and n < GAMES.length:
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
    root.innerHTML = "<div class=\"hubcard\"><button class=\"ib hubx\" aria-label=\"Close\" title=\"Back to editing (Esc)\">" + window.Vida.icon("x") + "</button><h2><i>Take a</i> <u>break</u></h2><p class=\"note\">Pick a game. Your project stays exactly as it is.</p><div class=\"hubgrid\"></div></div>"
    grid = root.querySelector(".hubgrid")
    def each_g(g, i):
        b = best(g.key)
        c = document.createElement("button")
        c.className = "gcard"
        c.innerHTML = "<span class=\"gpv\">" + window.Vida.icon(g.icon) + "</span><b>" + g.name + "</b><span class=\"gd\">" + g.desc + "</span><span class=\"gb\">" + ("Best: " + b + g.unit if b else "Not played yet") + "</span><kbd>" + HK[i].toUpperCase() + "</kbd>"
        def onclick_2():
            return launch(i)
        c.onclick = onclick_2
        grid.appendChild(c)
    GAMES.forEach(each_g)
    def onclick_3():
        return close()
    root.querySelector(".hubx").onclick = onclick_3
    def on_pointerdown(e):
        if e.target == root:
            close()
    root.addEventListener("pointerdown", on_pointerdown)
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
    if not keepBg and window.VidaBg:
        VidaBg.paused = False
def back():
    setTimeout(open, 0)
js(r"""window.VidaGames = { open, close, back, get isOpen() { return !!root; } };""")
