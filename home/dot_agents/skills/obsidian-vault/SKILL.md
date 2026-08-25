---
name: obsidian-vault
description: Search, create, and manage notes in Jeff's Obsidian vault at /mnt/brain-dump — wikilinks, MOCs, Bases, and frontmatter conventions. Use when the user wants to find, create, or organize notes in Obsidian.
---

# Obsidian Vault

## Location

`/mnt/brain-dump` — ~900 markdown notes. Not code. No build, no tests.

**Read [`00 Vault Structure.md`](/mnt/brain-dump/00%20Vault%20Structure.md) before reorganizing anything.** It is the source of truth for folders, naming, tags, frontmatter, and the MOC/Base split, and it stays current as conventions change. This file is a summary; that file wins on any conflict.

The vault is **not flat**. One folder per domain, each with a MOC.

## Rules

- **Never edit `📅 Journal/`** unless asked. 640 personal journal notes.
- **Never hand-list in a MOC what a Base can query.** Type collections (recipes, credit cards, video games) are driven by frontmatter tags plus `📇 Bases/*.base`.
- **Preserve frontmatter.** Don't strip or reformat `created at:` / `modified at:`.
- **Path-qualify ambiguous wikilinks.** Duplicate basenames exist — `Resources`, `Retro`, `Emi`, `Corne-ish Zen`. Write `[[Work/Retro|Retro]]`.
- **Don't touch `.obsidian/`** unless the task is explicitly a config change. Plugin state syncs across devices.
- `Relationships/`, `Self/`, `Medical/` hold sensitive personal content. Read only when the task needs it.

## Structure

Three layers:

| Layer | Purpose | Where |
|---|---|---|
| **MOCs** | Curated entry points. Prose, opinionated, hand-maintained. | `00 <Topic> MOC.md` inside each domain folder |
| **Bases** | Auto-queried tables of same-shaped notes. Never hand-maintained. | `📇 Bases/*.base` |
| **Journal** | Time-addressed notes, navigated by date. | `📅 Journal/` |

Bases answer *"all things of type X."* MOCs answer *"what do I know about Y, where do I start."*

MOCs link **down** to notes. Notes do **not** link back up — backlinks handle that.

Domain folders with MOCs: `PC/` `Work/` `Contract Work/` `Personal Finance/` `Gaming/` `Programming/` `Keyboards/` `Self/` `Projects/`. Root-level MOCs cover home/life and vault meta. `Inbox/` holds unfiled notes. `# Templates/` and other `# `-prefixed folders are machinery.

## Conventions

**Naming** — Title Case. MOCs are `00 <Topic> MOC.md` and live inside the folder they map.

**Frontmatter** — every note:

```yaml
---
created at: YYYY-MM-DD HH:mm
modified at: YYYY-MM-DD HH:mm
---
```

Get the timestamp from `date '+%Y-%m-%d %H:%M'` rather than guessing.

**Tags** are *type markers*, not topics — one per note, and only when a Base queries that type: `moc` · `daily-note` · `recipe` · `credit-card` · `video-game`. Topics are expressed with links. A note that isn't a Base type gets no tag.

Type-tagged notes must carry the properties their Base queries — a recipe needs `cuisine`, `ingredients`, `yield`, `prep_time`, `cook_time`, `total_time`.

**Links** — link every key term the page doesn't explain. Related notes go in a `## Related` section at the bottom.

## Workflows

### Search

```bash
find /mnt/brain-dump -name "*.md" | grep -i "keyword"          # by filename
grep -ril "keyword" /mnt/brain-dump --include="*.md"           # by content
grep -rl "\[\[Note Title\]\]" /mnt/brain-dump --include="*.md" # backlinks
```

Exclude `📅 Journal/` from broad searches unless journals are the point. Prefer the Grep/Glob tools over shell for most of this.

### Create a note

1. Title Case filename, in the domain folder it belongs to — or `Inbox/` if unsure
2. Frontmatter with real timestamps
3. Write it as one unit of learning
4. `## Related` section with wikilinks at the bottom
5. **Link it from its folder's MOC**, or leave it in `Inbox/`

Step 5 is the part that gets forgotten. `Loose Ends.base` surfaces notes that aren't linked from their folder's MOC, so an unlinked note isn't lost — but it is debt.

### Verify links after bulk edits

Wikilinks resolve by basename across the whole vault. Bases, attachments, and `.excalidraw.md` files are all valid targets.

**Check only the files you touched.** A vault-wide scan is useless here — roughly 400 unresolved links are *intentional*: recipe frontmatter uses link-type properties (`cuisine: "[[American]]"`, `ingredients: "[[Banana]]"`) that point at notes which don't exist, plus ~380 `[[YYYY-MM Calendar]]` links from months that never got notes.

Pass the edited paths as arguments:

```bash
cd /mnt/brain-dump && python3 - "Personal Finance/Some Note.md" <<'PY'
import re, os, sys, glob
names = set()
for p in glob.glob('**/*', recursive=True):
    if os.path.isfile(p) and not p.startswith('.obsidian'):
        b = os.path.basename(p)
        names |= {b, os.path.splitext(b)[0], p, os.path.splitext(p)[0]}
for p in sys.argv[1:]:
    body = re.sub(r'^---\n.*?\n---\n', '', open(p, errors='ignore').read(), flags=re.S)
    for l in re.findall(r'\[\[([^\]|#]+)', body):
        t = l.strip().rstrip('\\').strip()
        if t and '<%' not in t and '${' not in t and t not in names:
            print(f'BROKEN {p}: [[{t}]]')
PY
```

It strips frontmatter (where intentional unresolved links live), ignores Templater placeholders, and indexes every file type — not just `.md`.

## Maintenance ritual

- **On note creation** — link it from a MOC, or leave it in `Inbox/`
- **Weekly** — drain `Inbox/`, clear each MOC's Loose Ends
- **Folder passes ~25 notes** — split the MOC, or give the folder a type tag and a Base
