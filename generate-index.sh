#!/bin/bash

# Index Generation Script
# Concatenates all markdown files in the project into _index.md
# Files are sorted by their numeric prefixes (e.g., 00010_, 00020_)
# Subfolders are processed recursively in sorted order

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change to script directory to ensure relative paths work
cd "$SCRIPT_DIR"

# Output file
OUTPUT_FILE="_index.md"

# Temporary file for building the index
TEMP_FILE=$(mktemp)

# Function to recursively find and concatenate markdown files
# Arguments:
#   $1 - directory to process (relative path)
process_directory() {
    local dir="$1"
    
    # Get all markdown files and directories in the current directory, sorted
    # Use find to get items at depth 1, then sort them
    local items=()
    
    while IFS= read -r -d '' item; do
        items+=("$item")
    done < <(find "$dir" -maxdepth 1 \( -type f -name "*.md" -o -type d \) ! -path "$dir" -print0 | sort -z)
    
    for item in "${items[@]}"; do
        # Skip the output file itself
        if [[ "$(basename "$item")" == "$OUTPUT_FILE" ]]; then
            continue
        fi
        
        if [[ -d "$item" ]]; then
            # Skip special directories (img, hidden directories, etc.)
            local basename="$(basename "$item")"
            if [[ "$basename" == "img" ]] || [[ "$basename" == .* ]]; then
                continue
            fi
            
            # Recursively process subdirectory
            process_directory "$item"
        elif [[ -f "$item" ]] && [[ "$item" == *.md ]]; then
            # Add file content to the output
            # Add a separator (horizontal rule) between files for clarity
            if [[ -s "$TEMP_FILE" ]]; then
                echo "" >> "$TEMP_FILE"
                echo "---" >> "$TEMP_FILE"
                echo "" >> "$TEMP_FILE"
            fi
            
            cat "$item" >> "$TEMP_FILE"
        fi
    done
}

echo "Generating $OUTPUT_FILE..."

# Clear/create the temp file
> "$TEMP_FILE"

# Process the root directory
process_directory "."

# Move temp file to output
mv "$TEMP_FILE" "$OUTPUT_FILE"

# Post-process: Fix relative paths in markdown links
# Strips leading ../ sequences from markdown link URLs
# e.g., ![](../img/foo.png) becomes ![](img/foo.png)
# e.g., [link](../../docs/bar.md) becomes [link](docs/bar.md)
sed -i -E 's/\]\((\.\.\/)+/\](/g' "$OUTPUT_FILE"

echo "Done! Generated $OUTPUT_FILE with all markdown content."
echo ""
echo "Files included:"
find . -name "*.md" ! -name "$OUTPUT_FILE" -type f | sort | while read -r file; do
    echo "  - $file"
done
