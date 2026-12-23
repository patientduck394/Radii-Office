# @license = Unlicense
page("Counter")
look("light")
accent("blue")

title("Counter")
number = heading("0")
less = button("-")
more = button("+")
again = button("Start again")
row(less, more, again)

def show_count(n):
    edit(number, str(n))

@click(more)
def up(ev):
    show_count(store_add("count", 1))

@click(less)
def down(ev):
    show_count(store_add("count", -1))

@click(again)
def reset(ev):
    store_set("count", 0)
    show_count(0)

@on("open")
def start(ev):
    show_count(store_get("count", 0))
