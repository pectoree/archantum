#!/usr/bin/env python3
"""Validate Wizard-required GTA SA assets and stage case-correct paths."""

from pathlib import Path
import argparse
import re
import shutil
import sys


def locate_root(root: Path) -> Path:
    candidates = [root]
    candidates.extend(p.parent.parent for p in root.rglob("gta3.img"))
    for candidate in candidates:
        if (candidate / "models" / "gta3.img").is_file() and (
            candidate / "data" / "maps"
        ).is_dir():
            return candidate
    raise RuntimeError(
        "Could not locate asset root containing models/gta3.img and data/maps/"
    )


def resolve_case_insensitive(root: Path, relative: str) -> Path:
    current = root
    for part in Path(relative).parts:
        if not current.is_dir():
            raise FileNotFoundError(relative)
        matches = [entry for entry in current.iterdir()
                   if entry.name.casefold() == part.casefold()]
        if len(matches) != 1:
            raise FileNotFoundError(relative)
        current = matches[0]
    if not current.is_file():
        raise FileNotFoundError(relative)
    return current


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--asset-root", required=True, type=Path)
    parser.add_argument("--upstream-root", required=True, type=Path)
    parser.add_argument("--work-dir", required=True, type=Path)
    args = parser.parse_args()

    build_cpp = args.upstream_root / "WizardApp" / "src" / "BuildManager.cpp"
    source = build_cpp.read_text(encoding="utf-8")

    root = locate_root(args.asset_root.resolve())
    required = []
    pattern = re.compile(
        r'(ImageFileNames|CollisionFileNames|ItemPlacementFileNames|'
        r'ItemDefinitionFileNames)\.push_back\("([^"]+)"\)'
    )
    for kind, raw in pattern.findall(source):
        if "\\\\SAMP\\\\" in raw:
            continue
        relative = raw.replace("\\\\", "/").lstrip("/")
        if relative not in required:
            required.append(relative)

    if not required:
        raise RuntimeError("No required paths were discovered in BuildManager.cpp")

    if args.work_dir.exists():
        shutil.rmtree(args.work_dir)
    args.work_dir.mkdir(parents=True)

    missing = []
    staged = []
    for relative in required:
        try:
            actual = resolve_case_insensitive(root, relative)
        except FileNotFoundError:
            missing.append(relative)
            continue

        destination = args.work_dir / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.symlink_to(actual)
        staged.append(relative)

    print(f"Asset root: {root}")
    print(f"Required files: {len(required)}")
    print(f"Staged files: {len(staged)}")
    print(f"Missing files: {len(missing)}")

    if missing:
        print("Missing Wizard inputs:", file=sys.stderr)
        for item in missing:
            print(f"  - {item}", file=sys.stderr)
        return 1

    print("All required upstream Wizard input paths are present.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
