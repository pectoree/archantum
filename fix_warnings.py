from pathlib import Path
import shutil

root = Path("gamemodes")
targets = [
    root / "DATA/TEXTDRAW.pwn",
    root / "BUATAN/INVENTORY.pwn",
    root / "BUATAN/FIRE_SYSTEM.pwn",
    root / "CMD/ADMIN.pwn",
    root / "arch.pwn",
]

backup = Path("backup_warning_cleanup")
if backup.exists():
    raise SystemExit("Backup sudah ada. Hentikan agar tidak menimpa cadangan.")

backup.mkdir()
for p in targets:
    shutil.copy2(p, backup / p.name)

def indent(lines, number, spaces):
    i = number - 1
    ending = "\n" if lines[i].endswith("\n") else ""
    lines[i] = " " * spaces + lines[i].strip() + ending

# DATA/TEXTDRAW.pwn
p = root / "DATA/TEXTDRAW.pwn"
lines = p.read_text().splitlines(keepends=True)

for n in [368, 394, 395]:
    indent(lines, n, 1)

indent(lines, 1654, 1)

for n in range(2453, 2493):
    if lines[n - 1].strip():
        indent(lines, n, 1)

p.write_text("".join(lines))

# BUATAN/INVENTORY.pwn
p = root / "BUATAN/INVENTORY.pwn"
lines = p.read_text().splitlines(keepends=True)

indent(lines, 475, 2)
indent(lines, 476, 3)

for n in range(492, 496):
    indent(lines, n, 2)

p.write_text("".join(lines))

# CMD/ADMIN.pwn
p = root / "CMD/ADMIN.pwn"
lines = p.read_text().splitlines(keepends=True)
indent(lines, 2858, 1)
p.write_text("".join(lines))

# arch.pwn: blok waktu WIB
p = root / "arch.pwn"
lines = p.read_text().splitlines(keepends=True)

for n in range(2605, 2610):
    indent(lines, n, 1)

# arch.pwn: blok HUD stres
for n in range(6589, 6597):
    indent(lines, n, 2)

p.write_text("".join(lines))

# FIRE_SYSTEM.pwn: deklarasi forward
p = root / "BUATAN/FIRE_SYSTEM.pwn"
source = p.read_text()

for name in ["SetBusinessOnFire", "SetHouseOnFire"]:
    if f"forward {name}(" in source:
        raise SystemExit(f"Forward {name} sudah ada. Periksa file.")

include = "#include <YSI/y_hooks>"
if include not in source:
    raise SystemExit("Include YSI/y_hooks tidak ditemukan.")

source = source.replace(
    include,
    include + "\n\nforward SetBusinessOnFire(playerid, bid);\nforward SetHouseOnFire(playerid, hid);",
    1
)
p.write_text(source)

print("PATCH SELESAI")
print("Backup tersimpan di:", backup)
