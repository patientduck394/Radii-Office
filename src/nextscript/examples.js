/* NextScript examples for the playground. Uncopyright. */
window.NS_EXAMPLES = {
  'Hello counter': `app "Hello NextScript"

state count = 0
state name = "friend"

style:
    title:
        color: cyan
    button.big:
        size: 20
        round: 30

page:
    title f"Hello, {name}!"
    input name "Type your name"
    card:
        text f"You clicked {count} times"
        row:
            button.big "Add one":
                count += 1
            button "Start over":
                count = 0
        if count >= 10:
            text "That is a lot of clicking!"
`,
  'To-do list (saved)': `app "To-do"

saved todos = ["Learn NextScript", "Make a website"]
state entry = ""

def add():
    global entry
    if entry.trim():
        todos.push(entry.trim())
        entry = ""

page:
    title "To-do"
    row:
        input entry "What needs doing?"
        button "Add":
            add()
    for i, todo in enumerate(todos):
        card:
            row:
                text todo
                button "Done":
                    todos.splice(i, 1)
    text f"{len(todos)} left"
`,
  'Custom Keydown styles': `app "My notes"

state who = "you"

keystyle fire "!!":
    color: orange
    weight: bold

keystyle whisper "~(" ")~":
    color: gray
    size: 13

page:
    title "Keydown inside NextScript"
    keydown:
        ## A heading for {who}

        This is **bold**, *italic* and !!on fire!!. ~(a quiet note)~

        - [x] Write Keydown
        - [ ] Add your own styles

        ---

        > Keydown quotes work too.
    input who "Who is this for?"
`,
  'Two pages and a timer': `app "Stopwatch"

state seconds = 0
state running = False

every 1s:
    if running:
        seconds += 1

page:
    title "Stopwatch"
    text f"{seconds} seconds"
    row:
        button "Start / stop":
            running = not running
        button "Reset":
            seconds = 0
    link "About this site", "#about"

page "about":
    title "About"
    text "Made with NextScript."
    button "Back":
        go("home")
`
};
