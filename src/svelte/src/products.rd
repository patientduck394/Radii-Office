# radix: js
# The Products page's Svelte parts: the "Find an app" bar above the cards and the Download popup!
from "svelte" import mount
from "./ProductFinder.svelte" import default as ProductFinder
from "./DownloadDialog.svelte" import default as DownloadDialog
# Each app's name exactly as its desktop files are named in the release (Writeout-Windows.exe...)!
APPS = {"inkpath": "Inkpath", "mainkey": "Mainkey", "imbuer": "Imbuer", "writeout": "Writeout", "amber": "Amber", "omicron": "Omicron", "formly": "Formly", "opendb": "OpenDB", "peeker": "Peeker", "cabinet": "Cabinet", "phosphor": "Phosphor", "bitbook": "Bitbook", "hexa": "Hexa", "taskra": "Taskra", "waterflow": "Waterflow", "zonerider": "Zonerider", "trigger": "Trigger", "waterflow-legacy": "Waterflow Legacy", "yuzu": "Yuzu", "delta": "Delta"}
def start():
    grid = document.querySelector(".product-grid")
    if grid:
        host = document.createElement("div")
        grid.parentNode.insertBefore(host, grid)
        mount(ProductFinder, {"target": host, "props": {"grid": grid, "archives": document.getElementById("archives")}})
    # One popup for every card's Download button (data-download-app="writeout" -> Writeout's builds)!
    popup = mount(DownloadDialog, {"target": document.body})
    def each_b(b):
        name = APPS[b.getAttribute("data-download-app")]
        if name:
            def on_click():
                return popup.open(name)
            b.addEventListener("click", on_click)
    document.querySelectorAll("[data-download-app]").forEach(each_b)
if document.readyState == "loading":
    document.addEventListener("DOMContentLoaded", start)
else:
    start()
