
#!/usr/bin/env bash
set -euo pipefail

# Generate index.md files for piece_N directories under content/.
# Existing index.md files are never overwritten.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONTENT_DIR="$REPO_ROOT/content"

if [[ ! -d "$CONTENT_DIR" ]]; then
    echo "Error: content directory not found: $CONTENT_DIR" >&2
    exit 1
fi

created=0
skipped=0

# Generate ISO 8601 timestamp with local timezone offset.
timestamp() {
    date '+%Y-%m-%dT%H:%M:%S%z' |
        sed -E 's/([+-][0-9]{2})([0-9]{2})$/\1:\2/'
}

shopt -s nullglob

for dir in "$CONTENT_DIR"/piece_[0-9]*; do
    [[ -d "$dir" ]] || continue

    folder_name="$(basename "$dir")"

    # Only accept folders named exactly piece_N (numeric suffix).
    [[ "$folder_name" =~ ^piece_([0-9]+)$ ]] || continue

    raw_id="${BASH_REMATCH[1]}"

    # Normalize to five digits.
    piece_id="$(printf '%05d' "$((10#$raw_id))")"

    index_file="$dir/index.md"

    if [[ -e "$index_file" ]]; then
        echo "Skipping $folder_name (index.md already exists)"
        ((skipped+=1))
        continue
    fi

    # Find images, sorted alphabetically.
    images=()

    for file in "$dir"/*; do
        [[ -f "$file" ]] || continue

        case "${file##*.}" in
            jpg|JPG|jpeg|JPEG|png|PNG|webp|WEBP|gif|GIF|heic|HEIC)
                images+=("$file")
                ;;
        esac
    done

    if (( ${#images[@]} == 0 )); then
        echo "Skipping $folder_name (no images found)"
        ((skipped+=1))
        continue
    fi

    {
        printf "+++\n"
        printf "date = '%s'\n" "$(timestamp)"
        printf "draft = false\n"
        printf "title = ''\n"
        printf "id = '%s'\n" "$piece_id"
        printf "contact = 'Timo'\n"
        printf "+++\n"

        photo_number=0

        for file in "${images[@]}"; do
            ((photo_number+=1))

            filename="$(basename "$file")"
            description="Piece $piece_id photo $photo_number"

            printf '\n![%s](<%s> "%s")\n' \
                "$description" "$filename" "$description"
        done
    } > "$index_file"

    echo "Created $index_file (${#images[@]} photos)"
    ((created+=1))
done

echo
echo "Finished: $created created, $skipped skipped."

