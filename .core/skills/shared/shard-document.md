# Skill: Shard Document

## Purpose

Split a large markdown document into smaller, organized files, one per level-2 (`##`) section. Creates an `index.md` in the destination folder that lists all shards.

---

## When to Use

- A markdown document has grown too large to manage as a single file.
- The user says "shard", "split", or "explode" a document into sections.
- A document contains 5+ level-2 sections that are independently navigable.

---

## Steps

### Step 1: Identify Source Document

- If the user provided a path, verify the file exists and is a `.md` file.
- If no path was provided, ask: "Which markdown file would you like to shard?"
- Halt with error if the file is not found or not a markdown file.

### Step 2: Determine Destination Folder

- Default destination: a folder in the same directory as the source file, named after the source file (without `.md`).
  - Example: `docs/tars-ux/ux/architecture/information-architecture.md` → `docs/tars-ux/ux/architecture/information-architecture/`
- Ask user: "Destination folder: `[suggested path]` — confirm with [y] or provide a different path."
- Proceed once confirmed.

### Step 3: Read and Parse the Document

- Read the full document.
- Identify all level-2 (`##`) sections.
- Count sections and list their headings for the user to review.
- Halt if fewer than 2 sections found — sharding a single-section document serves no purpose.

### Step 4: Create Shard Files

For each level-2 section:
1. Create a file named after the section heading (slugified, lowercase, hyphens):
   - Example: `## Architecture Design` → `architecture-design.md`
2. Include the section heading and all content under it (up to the next level-2 heading).
3. Add a 1-line context header at the top (after frontmatter if present):
   ```
   <!-- Part of: [source document name] — Section: [section heading] -->
   ```

### Step 5: Create index.md

Create `index.md` in the destination folder:

```markdown
# [Original Document Title]

> Sharded from: `[source path]` — [date]

## Sections

| File | Section |
|---|---|
| [section-slug.md](section-slug.md) | ## Section Heading |
| ... | ... |
```

### Step 6: Handle the Original Document

Present options for the original document:

```
What would you like to do with the original file `[source path]`?

[d] Delete — Remove it (shards can always be recombined)
[m] Move to archive — Move to `[source-dir]/archive/[filename]`
[k] Keep — Leave in place (not recommended — creates duplicate content)
```

- **d**: Delete the original. Confirm deletion.
- **m**: Move to archive folder. Create archive folder if it does not exist. Confirm move.
- **k**: Warn the user about duplicate content risk. Keep file. Confirm choice.

### Step 7: Report Completion

Report:
- Source document processed
- Destination folder created
- Number of shard files created
- index.md location
- Action taken on original file

---

## Output

A folder containing one `.md` file per level-2 section and an `index.md` manifest.
