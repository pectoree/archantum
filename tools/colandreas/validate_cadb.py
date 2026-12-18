#!/usr/bin/env python3
"""Validate the basic ColAndreas database header before publishing an artifact."""

from pathlib import Path
import struct
import sys


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: validate_cadb.py <file.cadb>", file=sys.stderr)
        return 2

    path = Path(sys.argv[1])
    if not path.is_file():
        print("ERROR: CADB output does not exist.", file=sys.stderr)
        return 1

    data = path.read_bytes()
    if len(data) < 12:
        print("ERROR: CADB output is too small.", file=sys.stderr)
        return 1

    signature = data[:4]
    version, collision_count = struct.unpack_from("<HH", data, 4)
    placement_count = struct.unpack_from("<I", data, 8)[0]

    if signature != b"cadf":
        print(f"ERROR: invalid signature {signature!r}", file=sys.stderr)
        return 1
    if version != 2:
        print(f"ERROR: unexpected database version {version}", file=sys.stderr)
        return 1
    if collision_count == 0 or placement_count == 0:
        print(
            f"ERROR: empty database counts (collisions={collision_count}, "
            f"placements={placement_count})",
            file=sys.stderr,
        )
        return 1

    print(f"CADB signature: {signature.decode('ascii')}")
    print(f"Database version: {version}")
    print(f"Collision models: {collision_count}")
    print(f"Placement entries: {placement_count}")
    print(f"File size: {len(data):,} bytes")
    print("Basic CADB validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
