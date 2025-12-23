#!/bin/bash

# PDF Generation Script
# Converts _index.md to _index.pdf using Pandoc
# Uses XeLaTeX for full Unicode support

# Check if pandoc is installed
if ! command -v pandoc &> /dev/null; then
    echo "Pandoc is not installed on this system."
    read -p "Would you like to install Pandoc now? (y/n): " response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo "Installing Pandoc and required LaTeX packages..."
        sudo apt update
        sudo apt install -y pandoc texlive-latex-recommended texlive-pictures texlive-latex-extra texlive-xetex
        
        if [ $? -ne 0 ]; then
            echo "Error: Failed to install Pandoc. Please check your internet connection and try again."
            exit 1
        fi
        echo "Pandoc installed successfully!"
    else
        echo "Pandoc is required to generate the PDF. Exiting."
        exit 1
    fi
fi

# Check if xelatex is installed
if ! command -v xelatex &> /dev/null; then
    echo "XeLaTeX is not installed on this system."
    read -p "Would you like to install XeLaTeX now? (y/n): " response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo "Installing XeLaTeX..."
        sudo apt update
        sudo apt install -y texlive-xetex
        
        if [ $? -ne 0 ]; then
            echo "Error: Failed to install XeLaTeX. Please check your internet connection and try again."
            exit 1
        fi
        echo "XeLaTeX installed successfully!"
    else
        echo "XeLaTeX is required to generate the PDF with Unicode support. Exiting."
        exit 1
    fi
fi

# Check if mermaid-filter is installed (for Mermaid diagram support)
if ! command -v mermaid-filter &> /dev/null; then
    echo "mermaid-filter is not installed on this system."
    echo "This is required to render Mermaid diagrams in the PDF."
    read -p "Would you like to install mermaid-filter now? (y/n): " response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        # Check if npm is installed first
        if ! command -v npm &> /dev/null; then
            echo "npm is not installed. Installing npm first..."
            sudo apt update
            sudo apt install -y npm
            
            if [ $? -ne 0 ]; then
                echo "Error: Failed to install npm. Please check your internet connection and try again."
                exit 1
            fi
            echo "npm installed successfully!"
        fi
        
        echo "Installing mermaid-filter..."
        # Install globally for the current user (works better with nvm)
        npm install --global mermaid-filter
        
        if [ $? -ne 0 ]; then
            echo "Error: Failed to install mermaid-filter."
            echo "You may need to install Chromium: sudo apt install chromium-browser"
            exit 1
        fi
        echo "mermaid-filter installed successfully!"
    else
        echo "Warning: Mermaid diagrams will not render without mermaid-filter."
        echo "Continuing without Mermaid support..."
    fi
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ask user if they want to regenerate the index file
read -p "Would you like to regenerate _index.md from markdown files? (y/n): " response

if [[ "$response" =~ ^[Yy]$ ]]; then
    echo "Generating _index.md from markdown files..."
    "$SCRIPT_DIR/generate-index.sh"
    if [ $? -ne 0 ]; then
        echo "Error: Failed to generate _index.md"
        exit 1
    fi
else
    echo "Skipping _index.md generation..."
fi

# Check if _index.md exists
if [ ! -f "_index.md" ]; then
    echo "Error: _index.md not found in the current directory."
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Build the pandoc command with optional mermaid filter
PANDOC_CMD="pandoc _index.md -o _index.pdf --pdf-engine=xelatex --metadata-file=\"$SCRIPT_DIR/pdf-settings.yaml\""

# Add glossary filter (Lua filter for {Term} -> link replacement)
if [ -f "$SCRIPT_DIR/glossary-filter.lua" ]; then
    PANDOC_CMD="$PANDOC_CMD -L \"$SCRIPT_DIR/glossary-filter.lua\""
    echo "Glossary filter detected - {Term} patterns will be linked."
fi

# Add mermaid filter if available (must come BEFORE pandoc-crossref)
if command -v mermaid-filter &> /dev/null; then
    PANDOC_CMD="$PANDOC_CMD -F mermaid-filter"
    echo "Mermaid filter detected - diagrams will be rendered."
fi

# Generate the PDF
echo "Generating PDF from _index.md..."
eval $PANDOC_CMD

if [ $? -eq 0 ]; then
    echo "Success! PDF generated: _index.pdf"
else
    echo "Error: Failed to generate PDF."
    exit 1
fi
