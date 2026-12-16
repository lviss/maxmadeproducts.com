#!/usr/bin/env bash
# Generate index.md front matter for new piece folders under content/.
#
# For each immediate subdirectory of the content directory that doesn't already
# have an index.md, this writes one using the photos already dropped into that
# folder: title left empty for the owner to fill in later, id taken from the
# trailing digits in the folder name (e.g. piece_36 -> '00036'), and one
# Markdown image line per photo found. See README.md for usage.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd -P)"
REPO_ROOT="$(dirname -- "$SCRIPT_DIR")"
DEFAULT_CONTENT_DIR="$REPO_ROOT/content"

usage() {
  cat <<EOF
Usage: $(basename "$0") [--content-dir DIR] [--contact NAME]

Options:
  --content-dir DIR  Content directory to scan (default: content/)
  --contact NAME     Optional contact name to write into each new piece's front matter
EOF
}

content_dir="$DEFAULT_CONTENT_DIR"
contact=""

while [ $# -gt 0 ]; do
  case "$1" in
    --content-dir)
      [ $# -ge 2 ] || { echo "error: --content-dir requires a value" >&2; exit 1; }
      content_dir="$2"
      shift 2
      ;;
    --contact)
      [ $# -ge 2 ] || { echo "error: --contact requires a value" >&2; exit 1; }
      contact="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unexpected argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [ ! -d "$content_dir" ]; then
  echo "error: $content_dir is not a directory" >&2
  exit 1
fi

created=()
skipped=()

for dir in "$content_dir"/*/; do
  [ -d "$dir" ] || continue
  dir="${dir%/}"
  name="$(basename "$dir")"

  if [ -e "$dir/index.md" ]; then
    skipped+=("$name: already has index.md")
    continue
  fi

  if [[ ! "$name" =~ ([0-9]+)$ ]]; then
    echo "warning: $name has no trailing digits, skipping" >&2
    skipped+=("$name: no trailing digits in folder name")
    continue
  fi
  piece_id="$(printf '%05d' "$((10#${BASH_REMATCH[1]}))")"

  images=()
  while IFS= read -r -d '' image; do
    images+=("$(basename "$image")")
  done < <(find "$dir" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.heic' \) \
    -print0 | sort -z)

  if [ "${#images[@]}" -eq 0 ]; then
    echo "warning: $name has no photos, skipping" >&2
    skipped+=("$name: no photos found")
    continue
  fi

  date_now="$(date +%Y-%m-%dT%H:%M:%S%:z)"
  contact_line=""
  [ -n "$contact" ] && contact_line="contact = '$contact'"$'\n'

  {
    printf "+++\n"
    printf "date = '%s'\n" "$date_now"
    printf "draft = false\n"
    printf "title = ''\n"
    printf "id = '%s'\n" "$piece_id"
    printf "%s" "$contact_line"
    printf "+++\n"

    if [ "${#images[@]}" -eq 1 ]; then
      printf '![Piece %s](%s "Piece %s")\n' "$piece_id" "${images[0]}" "$piece_id"
    else
      for i in "${!images[@]}"; do
        n=$((i + 1))
        [ "$i" -gt 0 ] && printf '\n'
        printf '![Piece %s photo %d](%s "Piece %s photo %d")\n' "$piece_id" "$n" "${images[$i]}" "$piece_id" "$n"
      done
    fi
  } > "$dir/index.md"

  created+=("$name (id $piece_id, ${#images[@]} photo(s))")
done

echo "Generated index.md for ${#created[@]} piece(s) in $content_dir:"
for entry in "${created[@]}"; do
  echo "  $entry"
done

if [ "${#skipped[@]}" -gt 0 ]; then
  echo "Skipped ${#skipped[@]} folder(s):"
  for entry in "${skipped[@]}"; do
    echo "  $entry"
  done
fi
