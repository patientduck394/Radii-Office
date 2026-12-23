# @license = Unlicense
page("Quick Notes")

title("Quick Notes")
count = text("")
note = input("Write a note")
add_button = button("Add")
row(note, add_button)
shown = items()

notes = store_get("notes", [])

def redraw():
    fill(shown, notes)
    edit(count, "You have " + str(len(notes)) + " notes. Click a note to remove it.")

def add_note():
    words = read(note).strip()
    if words != "":
        notes.append(words)
        store_set("notes", notes)
        clear(note)
        redraw()

@click(add_button)
def add_clicked(ev):
    add_note()

@enter(note)
def entered(ev):
    add_note()

@click(shown)
def remove(ev):
    notes.pop(ev.index)
    store_set("notes", notes)
    redraw()

@on("open")
def start(ev):
    redraw()
