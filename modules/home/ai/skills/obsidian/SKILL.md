---
name: obsidian
description: "Work with the Obsidian vault at ~/Documents/Memex: search and answer questions grounded in notes, edit or create notes, and follow Obsidian Flavored Markdown syntax and vault conventions. Read before interacting with the vault."
---

# Obsidian (Memex vault)

Vault root: `~/Documents/Memex`.

- **Searching and answering is read-only.** Never create, edit, move, or delete a file when answering a question.
- **Editing happens only when explicitly requested.** Read the target note, neighbouring notes, and the matching template in `04 Meta/Templates/` first.

## Search

### Rules

- **Read-only.** Never create, edit, move, or delete any file in the vault.
- **Ground every answer.** Read the source material first, then answer. No answers from memory alone.
- **Cite explicitly.** For each claim, name the note it came from (e.g. `[[Note Title]]` or `Memex/folder/note.md`).
- **If the vault has nothing**, say so. Do not invent or fill gaps with general knowledge unless explicitly asked.

### Source hierarchy (most reliable first)

1. Lecture slides and PDFs referenced in notes
2. The internet (only to fill gaps the vault doesn't cover)
3. Exercise sheets
4. The user's own prose notes (may contain mistakes)

### Workflow

1. Parse the question into key concepts, topic names, and possible note filenames.
2. Search broadly with `rg`, then read every relevant hit in full.
3. Read YAML properties first. They hold important metadata such as exercises, videos, sources, and status.
4. Follow links (`[[...]]`) and embeds (`![[...]]`). Extract referenced PDFs with `pdftotext` when needed.
5. Answer with citations. If nothing in the vault covers it, say so.

```bash
rg -i "term" ~/Documents/Memex --glob '*.md'
rg -C 3 "term" ~/Documents/Memex --glob '*.md'
pdftotext -layout ~/Documents/Memex/path/to/file.pdf -
```

## Editing

Edits should be minimal and focused on improving clarity, grammar, and formatting. Avoid changing the meaning of the text. Ask before deleting or rewriting large chunks. Match the tone, structure, and formatting of the surrounding notes.

- Prefer bullet points over long prose.
- Aim for 10 to 20 words per sentence on average.
- Use short sentences for important points that need more stress. Do not bury your main point in a 45-word sentence.
- Use the plain school of writing: active voice, short to medium sentences, clear, concrete, concise. No filler or padding.
- Use Obsidian syntax below. Prefer Markdown over raw HTML.

### Vault conventions

- **Tags:** Do not add tags by yourself. Tags are rarely used, mostly for flashcards. Vault structure comes from nested folders and inline links.
- **Folders:** Follow the existing nested-folder structure and the relevant template. Do not create new top-level structure.
- **Properties:** Always read existing file properties first. Preserve them. Add or update only metadata the note/template needs; never invent values.
- **Links:** Use wiki-links (`[[...]]`) inline on key words in a sentence or bullet, like Wikipedia links. Never collect links in a "Related Notes" section. Link related concepts or notes that explain the current one.
- **Callouts:** Use callouts to highlight important information. Choose an appropriate type. Collapse examples by default with `-`.
- **Formulas:** Use LaTeX with `$...$` inline or `$$...$$` for centered display math.

## Obsidian Flavored Markdown

Obsidian supports CommonMark, GitHub Flavored Markdown, LaTeX, and Obsidian extensions. Markdown inside raw HTML tags is not rendered, so prefer Markdown syntax.

### Paragraphs, line breaks, headings

- Separate paragraphs with a **blank line**.
- A single newline is a soft wrap and stays in the same paragraph. For a line break inside a paragraph, add **two trailing spaces** before the newline or use `<br>`.
- Headings use 1 to 6 `#` symbols followed by a space: `# Heading` through `###### Heading`.
- Heading text is the target for heading links. Keep heading text stable and match it exactly when linking.

### Emphasis and highlights

| Style | Syntax |
|-------|--------|
| Bold | `**text**` |
| Italic | `*text*` |
| Bold and italic | `***text***` |
| Strikethrough | `~~text~~` |
| Highlight | `==text==` |

- Optional highlight colors use an emoji right after the opening `==`: `==🔴text==`, `==🟠text==`, `==🟡text==`, `==🟢text==`, `==🔵text==`, `==🟣text==`.
- Escape formatting characters with a backslash: `\*not bold\*`.

### Lists and tasks

- Unordered list: `- item` (preferred), `* item`, or `+ item`.
- Ordered list: `1. item` or `1) item`.
- Nest by indenting list items.
- Tasks: `- [ ] incomplete` and `- [x] complete`.

```md
- First item
  - Nested item
- [ ] Open task
- [x] Done task
```

### Links

Internal links:

```md
[[Note Title]]                  Note by name
[[Folder/Note Title]]           Note by vault-root path
[[Note Title|Display text]]     Custom display text
[[Note Title#Heading]]         Link to a heading
[[Note Title#Heading#Subheading]]
[[Note Title#^block-id]]        Link to a block
[[#Heading in same note]]       Heading in the current note
```

Markdown-style internal and external links:

```md
[Note Title](Note%20Title.md)   URL-encode spaces in internal paths
[Obsidian Help](https://help.obsidian.md)
```

- Internal links use `[[...]]` in this vault unless a note explicitly uses Markdown links.
- Links resolve by filename or path, not by `aliases`. Write `[[Note|Alias]]`; a bare `[[Alias]]` stays unresolved.
- Link only to notes, headings, and blocks that exist, unless the user asked to create the target.
- In tables, escape the pipe in a wikilink alias: `[[Note Title\|Display text]]`.
- In Markdown links, spaces must be `%20` or the destination wrapped in `<...>`.
- Avoid `# | ^ : %% [[ ]]` in filenames; they can break links.
- Define a block id with a space and `^id` at the end of a paragraph: `Some paragraph. ^my-block-id`.
- For a list, quote, callout, or table, put `^block-id` on its own line after the block, with blank lines before and after.
- Block ids may contain letters, digits, and hyphens only.

### Embeds

Prefix an internal link with `!` to embed it inline. Embedded content stays up to date.

```md
![[Note Title]]                 Embed a whole note
![[Note Title#Heading]]         Embed a section
![[Note Title#^block-id]]       Embed a block or list
![[image.png]]                  Embed an image
![[image.png|300]]              Image width 300 (aspect ratio kept)
![[image.png|640x480]]          Image width and height
![[Document.pdf]]               Embed a PDF
![[Document.pdf#page=3]]        Open a specific PDF page
![[Document.pdf#page=3&height=400]]
![[audio.ogg]]                  Embed audio
![[My canvas.canvas]]           Embed a canvas (shapes only)
```

External image: `![alt text|100](https://example.com/image.png)`.

### Callouts

A callout is a blockquote whose first line is `> [!type]`. Every body line must start with `>`.

```md
> [!note] Title
> Body text with **Markdown**, [[links]], and embeds.

> [!example]- Collapsed example
> Collapsed by default because of the minus sign.

> [!tip]+ Expanded callout
> Plus sign means expanded by default.
```

- `-` after the type makes the callout collapsed by default; `+` makes it expanded.
- Title is optional. Custom titles go after the type.
- Nest callouts by adding another `> ` level.
- Supported types (aliases in parentheses): `note`, `abstract` (summary, tldr), `info`, `todo`, `tip` (hint, important), `success` (check, done), `question` (help, faq), `warning` (caution, attention), `failure` (fail, missing), `danger` (error), `bug`, `example`, `quote` (cite).
- Unsupported types fall back to `note`. Type identifiers are case-insensitive.
- **Vault convention:** examples in callouts should be collapsed: `> [!example]- Title`.

### Properties (YAML frontmatter)

Properties are YAML at the very top of the note, enclosed by `---` lines.

```yaml
---
title: My Note
date: 2025-06-12
status: reading
tags:
  - example
links:
  - "[[Related Note]]"
aliases:
  - Short Name
cssclasses:
  - wide
---
```

- Format: `name: value`, one unique name per property. No Markdown formatting inside property values.
- Types: text, number, checkbox (`true`/`false`), date (`YYYY-MM-DD`), date and time (`YYYY-MM-DDTHH:mm:ss`), list (`- item`), tags (list).
- Lists and internal links: put each value on its own `- ` line. Quote internal links: `- "[[Note]]"` or `link: "[[Note]]"`.
- Default properties: `tags`, `aliases`, `cssclasses`. Use plural forms; `tag`, `alias`, and `cssclass` are deprecated.
- Always read existing properties before editing. Preserve their values and conventions.

### Tags

- Inline tag: `#topic`. Nested tag: `#parent/child`.
- Frontmatter form: `tags:` with each tag on its own `- ` line, without `#`.
- Tags may contain letters, numbers, `_`, `-`, and `/`. They cannot contain spaces and must include at least one non-numeric character.
- Tags are case-insensitive.
- **Vault convention:** do not add tags unless the user asks or the template requires them.

### Math (LaTeX / MathJax)

```md
Inline math: $e^{2i\pi} = 1$

Display math:
$$
\begin{vmatrix}a & b\\
c & d
\end{vmatrix}=ad-bc
$$
```

### Tables

```md
| Left | Center | Right |
| :--- | :----: | ----: |
| a    | b      | c     |
```

- Separate the header from the body with `---` in each column (at least two hyphens).
- Leave a blank line before a table so it renders correctly.
- Leading and trailing pipes are optional but recommended for readability.
- Escape pipes inside tables: wikilink alias `[[Note\|Display]]`, image `![[image.png\|200]]`.

### Code, comments, footnotes, quotes, rules

- Inline code: `` `code` ``. If it contains a backtick, wrap it in double backticks.
- Code block: triple backticks or triple tildes, optionally with a language: ```` ```python ````. For nested code blocks, the outer fence needs more fence characters or the other fence type.
- Comments are hidden in Reading view: `%%inline comment%%` or a block starting and ending with `%%` on their own lines. Close every block comment or the rest of the note is hidden.
- Footnote reference: `[^1]`. Definition: `[^1]: text`. Inline footnotes: `^[text]` (Reading view only).
- Quote: start each line with `> `. Adding `[!type]` makes it a callout.
- Horizontal rule: `***`, `---`, or `___` on its own line after a blank line. Be careful: `---` on line 1 of a file opens YAML frontmatter, not a horizontal rule.
- Escape Markdown characters with `\`: `\*`, `\_`, `\#`, `` \` ``, `\|`, `\~`. To stop an ordered list, escape the period: `1\.`.

### Diagrams

Use Mermaid in a fenced `mermaid` code block.

````md
```mermaid
graph TD
  Biology --> Chemistry
```
````

To make diagram nodes link to notes, add the `internal-link` class: `class Biology,Chemistry internal-link;`.

## Final checks when editing

- Frontmatter starts on line 1, is valid YAML, and closes with `---`.
- Links point to real notes/headings/blocks, are inline on key words, and do not form a "Related Notes" section.
- New tags were not added without asking.
- Callout body lines all start with `>`, and examples use `-` to collapse.
- Tables escape pipes in links/embeds, math delimiters and code fences are closed, and the meaning of the text is unchanged.
