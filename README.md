# favorites-opml

`favorites-opml` converts a favorites-style Markdown review to OPML, and converts that OPML back to Markdown. The outline is meant to be edited in MindNode or Traverse, then turned back into the post.

The script is plain Ruby and uses only the standard library. It does not run the Markdown through a parser that rewrites prose. Paragraphs are copied as you wrote them.

```bash
./favorites-opml md2opml POST.md OUT.opml
./favorites-opml opml2md LIST.opml OUT.md
```

Omit a path, or pass `-`, to use standard input or standard output.

```bash
./favorites-opml md2opml POST.md
./favorites-opml opml2md - OUT.md
```

If the input is a terminal and no file is given, the script prints usage and exits. That keeps a bare command from waiting on the keyboard.

A copy also lives at `~/bin/favorites-opml`.

## What the converter keeps

MindNode and Traverse store the node title and the note. Extra XML attributes are dropped, so every piece of information is in one of those two places.

The OPML file has this shape:

```text
Document title
  >>METADATA<<          YAML front matter, raw, in the note
  Section               ### heading
    App (https://…)     one reviewed app
    Another section     #### heading
      Nested app
  >>FOOTER<<            footnote and reference-link definitions, raw, in the note
```

`>>METADATA<<` and `>>FOOTER<<` are direct children of the document. Their notes are not scanned for `@` tags. On the way back to Markdown, metadata is placed at the top and the footer at the bottom. Older outlines that still have `>>FOOTNOTES<<` or `>>LINKS<<` are read the same way. If more than one of those nodes exists, their notes are joined in outline order with a blank line between them. New files get a single `>>FOOTER<<` node.

The document node's title is the post title. Its note is the introduction, the paragraphs that sit before the first heading. Child order in the outline is the order of the Markdown.

A node that contains other nodes is a section. The first level under the document is a `###` heading. The next level is `####`, then `#####`, and so on. A node with no children is an app. The exception is a heading that has only prose: that node is marked `@section` so it stays a heading. "To Cap It Off" is the usual case. Leave that tag in place. Removing it makes the node an app, and the prose becomes definition text under the heading's name.

## Markdown the script expects

A post looks like this:

```markdown
---
title: Brett's Favorites 2026
---

Intro paragraph.

* Table of contents
{:toc}

### Writing

[Hookmark](https://hookproductivity.com/ "Links beat searching") {% topapp 8 %} [Hookmark on Setapp](https://setapp.sjv.io/X4eM4o){:.setapplink}
: Once you get into the groove, every selection becomes a link.

### To Cap It Off

Closing prose, with no apps under this heading.

[^src]: The source note.
[marked]: https://markedapp.com/ "Markdown preview"
```

### Headings

`###` and deeper headings become nested outlines. A `##` heading is stored as a first-level section and comes back as `###`. A single `#` line is ordinary paragraph text.

Prose between a heading and its first app, or between apps, is that section's note. On the way back it is placed under the heading, before the apps.

### Apps

An app is a definition list. The term is the name, usually a link, and each `: ` line is a paragraph of the review:

```markdown
[Hookmark](https://hookproductivity.com/ "Links beat searching") {% topapp 8 %} [Hookmark on Setapp](https://setapp.sjv.io/X4eM4o "Hookmark"){:.setapplink}
: First paragraph.
still the first paragraph
: Second paragraph.
```

The script treats a line as an app when the next non-blank line starts with `: `, or when the line is a Markdown link alone on its own paragraph. A name with no URL is allowed. An app with no review text is written back with an empty `: ` line so the node survives the round trip.

A line that continues a definition item, such as a wrapped sentence, stays in that paragraph. A blank line ends the app unless the next non-blank line is another `: ` item. Extra blank lines collapse on the round trip.

In the outline the app node title is:

```text
Hookmark (https://hookproductivity.com/)
```

The link title, the topapp badge, the Setapp link, and the review paragraphs live in the note.

## Tags

Tags are lines at the top of a note. A blank line ends the tag block, and the paragraphs follow. In the outline those paragraphs are separated by a blank line.

```text
@topapp 8
@title Links beat searching
@setapp https://setapp.sjv.io/X4eM4o | Hookmark on Setapp | Hookmark

Once you get into the groove, every selection becomes a link.
```

| Tag | Where | Markdown result |
|---|---|---|
| `@toc` | Document note | `* Table of contents` and `{:toc}` after the introduction |
| `@section` | A heading with no children | The node stays a heading. The rest of the note is the prose under it. |
| `@topapp N` | App note, or the end of the app title | `{% topapp N %}` after the app link |
| `@title …` | App note | The title on the app's link: `[Name](url "title")` |
| `@setapp URL \| Label \| Title` | App note | `[Label](URL "Title"){:.setapplink}` after the topapp badge |

`@setapp` needs a URL. The label and the link title are optional, separated by `|`. If the label is empty, the Markdown uses `Name on Setapp`.

`@topapp 8` and `@topapp: 8` are both read. You can also put `@topapp 8` at the end of the node title.

These tags are removed from the note when the Markdown is written. They come back as the formatting above.

## YAML

Front matter has to be the `---` block at the start of the file. The script stores the YAML between the fences, without the fences, in the `>>METADATA<<` note. It does not interpret any key except `title:`.

`title:` becomes the OPML document title and the text of the root outline. If there is no `title:`, the file name is the title. When the Markdown is piped in, `MARKED_PATH` supplies that name, and otherwise the title is `Untitled`.

On the way back, the note is wrapped in `---` fences if they are missing. A closing fence is added unless the note already ends with a `---` line. The body starts on the next line.

Edit the YAML in that note. The fences are added for you.

## Footnotes and reference links

Two kinds of definition line are lifted out of the body, from wherever they appear, and stored in `>>FOOTER<<` in their original order:

```markdown
[^src]: A footnote.
    An indented continuation stays with it.

[marked]: https://markedapp.com/ "Markdown preview"
[docs]: </docs/help>
[local]: /reviews/2026
[jump]: #writing
```

A footnote definition is a line beginning with `[^id]:`. A reference link definition is a line beginning with `[id]:` followed by an `http://` or `https://` URL, a `<url>`, a `/path`, or a `#anchor`. An indented line after either one stays with that definition. A blank line stays in the block when another definition or an indented line follows it.

Inline uses stay in the prose: `[^src]` and `[Marked][marked]`.

The footer is written at the end of the Markdown, after a blank line. A definition in an app note is kept as a footnote or reference-link line. It is not given a leading `: `, so it does not become a definition-list entry. Child nodes under `>>FOOTER<<` are included. A child named `[^id]` or `[id]` uses its note as the definition.

## Line breaks in the OPML

A note is an XML attribute, so a newline is stored as `&#10;`. A blank line between paragraphs is `&#10;&#10;`. Those sequences are line breaks, not characters you will see in the Markdown. The converter turns them back into newlines.

## Marked

To preview an OPML file as the Markdown post, add a Custom Preprocessor rule in Marked:

- Extension: `opml`
- Command: `/Users/ttscoff/bin/favorites-opml opml2md`

Marked passes the file on standard input and shows standard output in the preview. `MARKED_PATH` is available if a piped conversion needs a title and the YAML has none.

Marked's command environment does not include the Ruby installed by mise. The script looks up that Ruby itself, then Homebrew's, then `/usr/bin/ruby`, so the `#!/usr/bin/env ruby` failure does not happen.

## Round trip

Converting to OPML and back keeps the title, introduction, table of contents, heading nesting, app order, link titles, topapp badges, Setapp links, review paragraphs, YAML, and footer definitions.

Blank lines that only separate paragraphs are reduced to a single blank line. A definition item's wrapped lines stay wrapped. The tags themselves appear only in the outline.

## Demo


There's an OPML file for Brett's 2026 review in this folder you can run the script against to produce Markdown and HTML outline versions.