#!/usr/bin/env bash
set -euo pipefail

DIR="${1:-$(pwd)}"
cd "$DIR"

# Exclude hidden files and the skill's own files if we're in a skill directory
mapfile -t FILES < <(find . -maxdepth 1 -type f ! -name ".*" ! -name "SKILL.md" ! -name "organize.sh" -print | sed 's|^\./||' | sort)

if [ ${#FILES[@]} -eq 0 ]; then
    echo "No files to organize in $DIR"
    exit 0
fi

# Collect info: ext, size, year from mtime
declare -A EXT_FILES
declare -A EXT_SIZE
declare -A EXT_COUNT
declare -A YEAR_FILES

for f in "${FILES[@]}"; do
    ext="${f##*.}"
    [ "$ext" = "$f" ] && ext="no-extension"
    ext="${ext,,}"  # lowercase
    size=$(stat -c%s "$f")
    year=$(date -r "$f" +%Y 2>/dev/null || stat -f "%Sm" -t "%Y" "$f")

    # By extension
    EXT_FILES[$ext]+="$f"$'\n'
    EXT_SIZE[$ext]=$((${EXT_SIZE[$ext]:-0} + size))
    EXT_COUNT[$ext]=$((${EXT_COUNT[$ext]:-0} + 1))

    # By year (for overflow)
    key="${ext}/${year}"
    YEAR_FILES[$key]+="$f"$'\n'
done

# Build proposed moves
declare -a MOVES_SRC
declare -a MOVES_DST
declare -a MOVES_SIZE

for f in "${FILES[@]}"; do
    ext="${f##*.}"
    [ "$ext" = "$f" ] && ext="no-extension"
    ext="${ext,,}"
    size=$(stat -c%s "$f")
    year=$(date -r "$f" +%Y 2>/dev/null || stat -f "%Sm" -t "%Y" "$f")

    count=${EXT_COUNT[$ext]}
    total_size=${EXT_SIZE[$ext]}

    if [ "$count" -gt 100 ] || [ "$total_size" -gt 1073741824 ]; then
        # Too big: split by year
        dst="${ext}/${year}/${f}"
    else
        dst="${ext}/${f}"
    fi

    MOVES_SRC+=("$f")
    MOVES_DST+=("$dst")
    MOVES_SIZE+=("$size")
done

# Preview
TOTAL=${#MOVES_SRC[@]}
echo "Proposed reorganization for: $DIR"
echo "Files to move: $TOTAL"
echo ""
printf "%-50s -> %s\n" "SOURCE" "DESTINATION"
printf "%.0s-" {1..100}; echo

for i in $(seq 0 $((TOTAL - 1))); do
    src="${MOVES_SRC[$i]}"
    dst="${MOVES_DST[$i]}"
    size="${MOVES_SIZE[$i]}"
    printf "%-50s -> %s (%s)\n" "$src" "$dst" "$(numfmt --to=iec-i $size 2>/dev/null || echo "${size}B")"
done

echo ""
read -p "Apply these changes? [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Aborted. No files were moved."
    exit 0
fi

# Apply
for i in $(seq 0 $((TOTAL - 1))); do
    src="${MOVES_SRC[$i]}"
    dst="${MOVES_DST[$i]}"
    mkdir -p "$(dirname "$dst")"
    mv "$src" "$dst"
done

echo "Done. Moved $TOTAL files."
