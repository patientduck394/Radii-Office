# TGMS 1: Transformable Gamut Messaging Syndication

A feed is one JSON file.

```json
{
  "tgms": 1,
  "title": "Radii news",
  "description": "Updates from the Radii Office team",
  "link": "https://example.com/",
  "author": "Radii",
  "updated": "2026-12-14T10:00:00Z",
  "routes": [ { "name": "Short for chat", "kind": "webhook", "format": "short", "include": ["release"] } ],
  "messages": [
    { "id": "abc", "title": "Coda is out", "body": "# Coda\n\nA coding assistant!", "tags": ["release"], "time": "2026-12-14T10:00:00Z", "author": "Radii", "link": "https://example.com/coda" }
  ]
}
```

* **messages** are Keydown text with tags, a time and an optional link.
* **routes** are the publisher's suggested gamut. A reader may use, change or ignore them.
* A **route** has `kind` (webhook, humidnotes, download, clipboard, mailto, feed), `format` (keydown, markdown, html, plain, short), `include` and `exclude` tags, `words`, a `template` using {title} {body} {link} {tags} {author} {date}, and `url` for web routes.
* The same messages are also given as RSS 2.0 and JSON Feed 1.1, and a TGMS reader accepts RSS, Atom and JSON Feed as input.

Unlicense / CC0.
