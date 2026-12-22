# Quick Notes: a whole site in plain Radix. Notes are kept in this browser.
notes = JSON.parse(localStorage.getItem("quick-notes") or "[]")

def save():
    localStorage.setItem("quick-notes", JSON.stringify(notes))

def show():
    list = document.getElementById("list")
    list.innerHTML = ""
    for i in range(notes.length):
        item = document.createElement("li")
        item.textContent = notes[i]
        item.title = "Click to remove"
        item.addEventListener("click", remove)
        item.dataset.index = i
        list.appendChild(item)

def remove(event):
    notes.splice(Number(event.target.dataset.index), 1)
    save()
    show()

def add(event):
    event.preventDefault()
    box = document.getElementById("text")
    if box.value.trim():
        notes.push(box.value.trim())
        box.value = ""
        save()
        show()

document.getElementById("add").addEventListener("submit", add)
show()
