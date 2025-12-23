# Markdown to PDF Generator

A shell-based toolset for converting a collection of Markdown files into a professionally formatted PDF document. This project uses Pandoc with XeLaTeX to produce high-quality PDFs with support for LaTeX math equations, Mermaid diagrams, and an automatic glossary linking system.

This is a template project which contains an example document which happens to be an introduction to Calculus, but to use this project you should first verify that it works by generating the calculus PDF, and then delete the Calculus markdown files and replace with your own mark down. Another approach would be to Simply paste the shell Scripts, YAML, and LUA files from the root of this project into your own project with markdown files, and that will work as well because those are the only files you need to generate PDFs from your markdown.

## Overview

This project provides a complete workflow for:

1. **Organizing** your content across multiple Markdown files (with optional subfolders)
2. **Consolidating** all Markdown files into a single `_index.md` file in sorted order
3. **Generating** a PDF with full support for mathematical notation, diagrams, and glossary terms

The included sample content demonstrates these features using a document about **Calculus and Derivatives**.

## Features

- **Multi-file Support**: Organize your content across multiple Markdown files and subfolders
- **Automatic File Ordering**: Files are sorted by filename, supporting numeric prefixes (e.g., `00010_`, `00020_`) for precise ordering
- **LaTeX Math**: Full support for mathematical equations using `$...$` (inline) and `$$...$$` (block) notation
- **Mermaid Diagrams**: Embed flowcharts, sequence diagrams, and other Mermaid visualizations
- **Glossary System**: Define terms in a glossary file and reference them with `{Term}` syntax for automatic linking
- **Unicode Support**: XeLaTeX engine ensures proper rendering of Unicode characters
- **Automatic Dependency Installation**: Scripts will prompt to install missing tools as needed

## Project Structure

```
├── generate-pdf.sh          # Main script - generates the PDF
├── generate-index.sh        # Consolidates all .md files into _index.md
├── pdf-settings.yaml        # Pandoc/LaTeX configuration (fonts, formatting)
├── glossary-filter.lua      # Lua filter for glossary term linking
├── _index.md                # Generated consolidated Markdown (auto-created)
├── _index.pdf               # Generated PDF output (auto-created)
├── img/                     # Image assets
│   └── *.png
├── 00010_introduction.md    # Content files (numbered for ordering)
├── 00020_limit-definition.md
├── ...
└── 00130_Glossary_of_Terms.md
```

## File Naming Convention

Files and folders are processed in **sorted order**, so use numeric prefixes to control the sequence:

```
00010_introduction.md       # First
00020_chapter-one.md        # Second
00030_chapter-two.md        # Third
00035_subfolder/            # Subfolder processed between 00030 and 00040
    00010_sub-topic.md
    00020_another-topic.md
00040_chapter-three.md      # Fourth
00130_Glossary_of_Terms.md  # Last (glossary should typically be at the end)
```

**Note**: The `_index.md` file is auto-generated and will be overwritten each time you run the scripts.

## Quick Start

### 1. Clone and Test

```bash
# Clone the repository
git clone <repository-url>
cd pdf-generator

# Make scripts executable (if needed)
chmod +x generate-pdf.sh generate-index.sh

# Generate the PDF (will prompt to install dependencies if missing)
./generate-pdf.sh
```

### 2. Use for Your Own Project

1. Delete the sample `.md` files (keep the shell scripts, yaml, lua, and img folder structure)
2. Create your own Markdown files with numeric prefixes
3. Optionally create a `*Glossary_of_Terms.md` file for glossary support
4. Run `./generate-pdf.sh` to generate your PDF

## Scripts

### `generate-pdf.sh`

The main script that orchestrates the entire PDF generation process:

1. Checks for and offers to install required dependencies
2. Calls `generate-index.sh` to consolidate all Markdown files
3. Runs Pandoc with XeLaTeX to generate the PDF

**Usage:**
```bash
./generate-pdf.sh
```

**Output:** `_index.pdf`

### `generate-index.sh`

Consolidates all Markdown files in the project into a single `_index.md` file:

- Recursively finds all `.md` files (excluding `_index.md` itself)
- Sorts files alphabetically (respecting numeric prefixes)
- Concatenates content with `---` separators between files
- Fixes relative image paths (e.g., `../img/` becomes `img/`)

**Usage:**
```bash
./generate-index.sh
```

**Output:** `_index.md`

This script can be run independently if you just need the consolidated Markdown file without generating a PDF.

## Dependencies

The following tools are used by this project. The `generate-pdf.sh` script will **automatically prompt to install** any missing dependencies:

| Tool | Purpose | Installation |
|------|---------|--------------|
| **Pandoc** | Document converter | `apt install pandoc` |
| **XeLaTeX** | PDF rendering with Unicode support | `apt install texlive-xetex` |
| **texlive-latex-recommended** | Core LaTeX packages | `apt install texlive-latex-recommended` |
| **texlive-latex-extra** | Additional LaTeX packages | `apt install texlive-latex-extra` |
| **texlive-pictures** | Graphics support | `apt install texlive-pictures` |
| **npm** | Package manager (for mermaid-filter) | `apt install npm` |
| **mermaid-filter** | Mermaid diagram rendering | `npm install -g mermaid-filter` |

## Special Features

### LaTeX Math Equations

Use standard LaTeX math notation:

**Inline math:**
```markdown
The derivative $f'(x)$ represents the rate of change.
```

**Block equations:**
```markdown
$$f'(x) = \lim_{h \to 0} \frac{f(x + h) - f(x)}{h}$$
```

### Mermaid Diagrams

Embed Mermaid diagrams using fenced code blocks:

````markdown
```mermaid
graph TD
    A[Start] --> B{Decision}
    B -->|Yes| C[Do something]
    B -->|No| D[Do something else]
```
````

### Glossary Terms

1. Create a file ending with `Glossary_of_Terms.md` (e.g., `00130_Glossary_of_Terms.md`)
2. Define terms as level-1 headings:
   ```markdown
   # derivative
   The rate of change of a function with respect to a variable.
   
   # limit
   The value that a function approaches as the input approaches some value.
   ```
3. Reference terms anywhere in your content using curly braces:
   ```markdown
   The {derivative} is calculated using a {limit}.
   ```
4. Terms will automatically become links to the glossary definitions in the PDF

### Images

Place images in the `img/` folder and reference them:

```markdown
![Description](img/my-image.png)
```

For images referenced from subfolders, use relative paths—they'll be automatically corrected during consolidation:

```markdown
![Description](../img/my-image.png)  <!-- Will become img/my-image.png -->
```

## Configuration

### `pdf-settings.yaml`

Controls PDF formatting options:

```yaml
mainfont: "DejaVu Serif"      # Body text font
sansfont: "DejaVu Sans"       # Sans-serif font
monofont: "DejaVu Sans Mono"  # Code font
mathfont: "DejaVu Math TeX Gyre"  # Math equations font
```

You can customize fonts, margins, and other LaTeX settings in this file.

## Troubleshooting

### "Pandoc is not installed"
Run the script and answer `y` when prompted to install, or manually install:
```bash
sudo apt install pandoc texlive-latex-recommended texlive-pictures texlive-latex-extra texlive-xetex
```

### Mermaid diagrams not rendering
Ensure mermaid-filter is installed:
```bash
npm install -g mermaid-filter
```
You may also need Chromium for rendering:
```bash
sudo apt install chromium-browser
```

### Font errors
Install the DejaVu fonts or modify `pdf-settings.yaml` to use fonts available on your system:
```bash
sudo apt install fonts-dejavu
```

