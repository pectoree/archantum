from __future__ import annotations

import pathlib
import stat
import struct
import sys
import zipfile


def patch_zip(path: pathlib.Path) -> None:
    data = bytearray(path.read_bytes())

    with zipfile.ZipFile(path, "r") as archive:
        entries = archive.infolist()
        position = archive.start_dir

        for entry in entries:
            if data[position:position + 4] != b"PK\x01\x02":
                raise RuntimeError(f"Invalid central directory entry at {position}")

            name_len, extra_len, comment_len = struct.unpack_from("<HHH", data, position + 28)
            flags = struct.unpack_from("<H", data, position + 8)[0]
            encoding = "utf-8" if flags & 0x800 else "cp437"
            name = data[position + 46:position + 46 + name_len].decode(encoding)
            if name != entry.filename:
                raise RuntimeError(f"Entry mismatch: {name!r} != {entry.filename!r}")

            made_by = struct.unpack_from("<H", data, position + 4)[0]
            struct.pack_into("<H", data, position + 4, (3 << 8) | (made_by & 0xFF))

            if name == "omp-server":
                mode = stat.S_IFREG | 0o755
            elif name.endswith("/"):
                mode = stat.S_IFDIR | 0o755
            else:
                mode = stat.S_IFREG | 0o644

            external = (mode << 16) | (0x10 if name.endswith("/") else 0)
            struct.pack_into("<I", data, position + 38, external)
            position += 46 + name_len + extra_len + comment_len

    path.write_bytes(data)

    with zipfile.ZipFile(path, "r") as archive:
        server = archive.getinfo("omp-server")
        unix_mode = (server.external_attr >> 16) & 0o777
        if server.create_system != 3 or unix_mode != 0o755:
            raise RuntimeError(
                f"omp-server permissions invalid: OS={server.create_system}, mode={oct(unix_mode)}"
            )

        for required in ("config.json", "gamemodes/arch.amx", "README.txt"):
            archive.getinfo(required)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: zipmode.py <hosting-zip>")
    patch_zip(pathlib.Path(sys.argv[1]))
