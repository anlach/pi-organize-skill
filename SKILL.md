---
name: organize
description: Proposes and optionally applies a directory reorganization for the current directory. Use when the user wants to tidy, sort, or restructure files.
---

# Organize

Analyzes files in the current directory and proposes a new structure.

## Usage

```bash
./organize.sh
```

The script will:
1. Scan the current directory (non-recursively, excluding hidden files and this skill's own files).
2. Propose a new directory structure grouped by file type and date.
3. Print a preview of moves without modifying anything.
4. Prompt for confirmation before making any changes.

## Goals

- No directory should exceed 100 files.
- No directory should exceed 1GB total.
- Grouping by file extension first, then by year if a directory would be too large.
