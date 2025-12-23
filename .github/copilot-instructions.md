# Copilot Instructions for pdf-generator

## Project Overview

This is a **shell-based Markdown-to-PDF pipeline** that consolidates multiple `.md` files into a single document and renders it as a PDF using Pandoc + XeLaTeX.

**Data flow:** `*.md files` → `generate-index.sh` → `_index.md` → `generate-pdf.sh` → `_index.pdf`

## Key Architecture Decisions

- **Numeric prefix ordering**: Files like `00010_intro.md`, `00020_chapter.md` control document sequence via alphabetical sort
- **Subfolders sort inline**: A folder `00035_appendix/` is processed between `00030_*.md` and `00040_*.md`
- **Generated files**: `_index.md` and `_index.pdf` are always overwritten—never edit `_index.md` directly
- **Relative path fix**: `generate-index.sh` strips `../` prefixes from image links so consolidated file works from project root

## File Roles

| File | Purpose |
|------|---------|
| `generate-pdf.sh` | Main entry point—installs deps, calls index generator, runs Pandoc |
| `generate-index.sh` | Concatenates all `.md` files recursively in sorted order |
| `pdf-settings.yaml` | Pandoc metadata (fonts, LaTeX config) |
| `glossary-filter.lua` | Converts `{Term}` syntax to `[Term](#term)` links |
| `*Glossary_of_Terms.md` | Defines glossary terms as `# heading` entries |

## Critical Patterns

### Adding new content
1. Create `.md` file with numeric prefix: `00025_new-section.md`
2. Run `./generate-pdf.sh`—it handles everything

### Glossary usage
- Define in glossary file: `# derivative` (h1 heading)
- Reference anywhere: `{derivative}` → auto-linked in PDF

### Image references
- From root files: `![](img/foo.png)`
- From subfolders: `![](../img/foo.png)` (auto-corrected during consolidation)

## Shell Script Conventions

- Scripts use `SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"` for portability
- Dependencies auto-install with user confirmation prompts
- Exit code checking with `if [ $? -ne 0 ]` pattern after critical commands
- Skipped directories: `img/`, hidden dirs (`.git`, etc.)

## Testing Changes

```bash
./generate-index.sh          # Test consolidation only
./generate-pdf.sh            # Full pipeline (calls generate-index.sh internally)
```

## Don't Forget

- The `README.md` is user documentation, **not** part of the PDF content
- Glossary file must match pattern `*Glossary_of_Terms.md` for the Lua filter to find it
