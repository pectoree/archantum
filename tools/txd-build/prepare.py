#!/usr/bin/env python3
"""Prepare audited HUD PNGs as BGRA mip chains for the libtxd builder."""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

from PIL import Image

SPECS = {
    "HUD": [
        ("radar_LocoSyndicate", "radar_LocoSyndicate.png"),
        ("radar_centre", "radar_centre.png"),
        ("radar_diner", "radar_diner.png"),
        ("radar_girlfriend", "radar_girlfriend.png"),
        ("radar_hospital", "radar_hostpital.png"),
        ("radar_pizza", "radar_pizza.png"),
        ("radar_tshirt", "radar_tshirt.png"),
    ],
    "LD_BEAT": [
        ("left", "left.png"),
        ("right", "right.png"),
    ],
    "LD_SPAC": [("white", "blkdot.png")],
    "ld_bum": [("blkdot", "blkdot.png")],
    "ld_drv": [("blkdot", "blkdot.png")],
}


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def write_chain(image: Image.Image, target: Path) -> int:
    count = 0
    current = image.convert("RGBA")
    with target.open("wb") as stream:
        while True:
            rgba = current.tobytes()
            bgra = bytearray(len(rgba))
            bgra[0::4] = rgba[2::4]
            bgra[1::4] = rgba[1::4]
            bgra[2::4] = rgba[0::4]
            bgra[3::4] = rgba[3::4]
            stream.write(bgra)
            count += 1
            width, height = current.size
            if width == 1 and height == 1:
                break
            current = current.resize(
                (max(1, width // 2), max(1, height // 2)),
                Image.Resampling.LANCZOS,
            )
    return count


def main() -> int:
    if len(sys.argv) != 3:
        raise SystemExit("usage: prepare.py SPRITE_DIR OUTPUT_DIR")

    sprite_dir = Path(sys.argv[1]).resolve()
    output_dir = Path(sys.argv[2]).resolve()
    raw_dir = output_dir / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)

    manifest_rows = []
    audit = []
    texture_count = 0

    for dictionary, textures in SPECS.items():
        for texture_name, source_name in textures:
            source = sprite_dir / source_name
            if not source.is_file():
                raise FileNotFoundError(f"Required audited sprite missing: {source}")

            with Image.open(source) as opened:
                image = opened.convert("RGBA")
            width, height = image.size
            if width < 1 or height < 1 or width > 1024 or height > 1024:
                raise ValueError(f"Unexpected dimensions for {source_name}: {width}x{height}")
            alpha_min, alpha_max = image.getchannel("A").getextrema()
            has_alpha = int(alpha_min < 255)
            raw_file = raw_dir / f"{dictionary}_{texture_name}.bgra"
            mip_count = write_chain(image, raw_file)

            manifest_rows.append(
                "\t".join(
                    [
                        dictionary,
                        texture_name,
                        str(width),
                        str(height),
                        str(has_alpha),
                        str(raw_file),
                    ]
                )
            )
            audit.append(
                {
                    "dictionary": dictionary,
                    "texture": texture_name,
                    "source": source_name,
                    "source_sha256": sha256(source),
                    "width": width,
                    "height": height,
                    "alpha": bool(has_alpha),
                    "mipmaps": mip_count,
                    "raw_bytes": raw_file.stat().st_size,
                }
            )
            texture_count += 1

    if texture_count != 11:
        raise RuntimeError(f"Expected 11 dictionary entries, prepared {texture_count}")

    (output_dir / "manifest.tsv").write_text(
        "\n".join(manifest_rows) + "\n", encoding="utf-8"
    )
    (output_dir / "sources.json").write_text(
        json.dumps(
            {
                "format": "GTA San Andreas RenderWare TXD",
                "platform": "D3D8",
                "raster": "B8G8R8A8",
                "pixel_storage": "BGRA",
                "mipmaps": "full chain down to 1x1",
                "texture_count": texture_count,
                "dictionaries": sorted(SPECS),
                "textures": audit,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"Prepared {texture_count} TXD texture entries across {len(SPECS)} dictionaries.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
