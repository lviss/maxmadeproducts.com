#!/usr/bin/env python3
"""Bulk-import a folder of image files into content/ as new gallery pieces.

Each image becomes its own content bundle under content/piece_NNNNN/, with a
fresh unique id (continuing from the highest id already used in content/),
draft = false, today's date, and a placeholder title ("Piece NNNNN") the
owner can rename later. See README.md for usage.
"""

import argparse
import datetime
import re
import shutil
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CONTENT_DIR = REPO_ROOT / "content"

ID_RE = re.compile(r"""^id\s*=\s*['"](\d+)['"]""", re.MULTILINE)

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp", ".gif", ".heic"}


def highest_existing_id(content_dir: Path) -> int:
    highest = 0
    for index_md in content_dir.glob("*/index.md"):
        text = index_md.read_text(encoding="utf-8")
        match = ID_RE.search(text)
        if match:
            highest = max(highest, int(match.group(1)))
    return highest


def build_front_matter(piece_id: str, title: str, image_name: str, contact: str | None) -> str:
    date = datetime.datetime.now().astimezone().isoformat(timespec="seconds")
    contact_line = f"contact = '{contact}'\n" if contact else ""
    return (
        "+++\n"
        f"date = '{date}'\n"
        "draft = false\n"
        f"title = '{title}'\n"
        f"id = '{piece_id}'\n"
        f"{contact_line}"
        "+++\n"
        f'![{title}]({image_name} "{title}")\n'
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_dir", type=Path, help="Folder of image files to import")
    parser.add_argument(
        "--content-dir",
        type=Path,
        default=CONTENT_DIR,
        help="Content directory to import into (default: content/)",
    )
    parser.add_argument(
        "--contact",
        type=str,
        default=None,
        help="Optional contact name to write into each new piece's front matter",
    )
    args = parser.parse_args()

    source_dir: Path = args.source_dir
    content_dir: Path = args.content_dir

    if not source_dir.is_dir():
        print(f"error: {source_dir} is not a directory", file=sys.stderr)
        return 1

    images = sorted(
        p for p in source_dir.iterdir()
        if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS
    )
    if not images:
        print(f"error: no image files found in {source_dir}", file=sys.stderr)
        return 1

    next_id = highest_existing_id(content_dir) + 1
    created = []
    for image_path in images:
        piece_id = f"{next_id:05d}"
        slug = f"piece_{piece_id}"
        bundle_dir = content_dir / slug
        if bundle_dir.exists():
            print(f"error: {bundle_dir} already exists, aborting", file=sys.stderr)
            return 1

        title = f"Piece {piece_id}"
        bundle_dir.mkdir(parents=True)
        shutil.copy2(image_path, bundle_dir / image_path.name)
        (bundle_dir / "index.md").write_text(
            build_front_matter(piece_id, title, image_path.name, args.contact), encoding="utf-8"
        )

        created.append(slug)
        next_id += 1

    print(f"Imported {len(created)} piece(s) into {content_dir}:")
    for slug in created:
        print(f"  {slug}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
