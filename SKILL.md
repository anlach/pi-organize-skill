---
name: organize
description: Proposes and executes directory restructuring for the current directory. Use when the user wants to tidy, sort, or reorganize files.
---

# Organize

## Goal

Analyze the current directory and propose a new structure that keeps no directory above 100 files or 1 GB.

## Rules

1. Use `ls`, `find`, `du`, and `stat` to inspect files.
2. Propose a grouping strategy (e.g., by extension, by date, by project).
3. Show the user a clear plan with before/after paths.
4. Wait for explicit user confirmation before making changes.
5. Execute changes using **only** these commands:
   - `mkdir -p <dir>`
   - `mv <src> <dst>`
   - `rmdir <empty-dir>`
6. Never use `rm`, `cp`, scripts, or bulk-move tools.
