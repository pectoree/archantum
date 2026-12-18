#!/usr/bin/env python3
"""Apply narrow, version-pinned correctness fixes to upstream BuildManager.cpp."""

from pathlib import Path
import sys


def patch_function(source: str, signature: str, next_signature: str,
                   add_return_flag: bool = False,
                   mark_img_failure: bool = False) -> str:
    start = source.find(signature)
    if start < 0:
        raise RuntimeError(f"Upstream signature not found: {signature}")

    end = source.find(next_signature, start + len(signature))
    if end < 0:
        raise RuntimeError(f"Next function boundary not found: {next_signature}")

    block = source[start:end]
    if "return ReturnValue;" in block:
        return source

    opening = block.find("{")
    if opening < 0:
        raise RuntimeError(f"Function body not found: {signature}")

    if add_return_flag and "bool ReturnValue = true;" not in block:
        block = block[:opening + 1] + "\n\tbool ReturnValue = true;" + block[opening + 1:]

    if mark_img_failure:
        old = (
            '\t\telse\n\t\t{\n'
            '\t\t\tmainWindow->addMessage("\\t\\tERROR: Failed to open file!\\n");\n'
            '\t\t}'
        )
        new = (
            'else\n\t\t{\n'
            '\t\t\tmainWindow->addMessage("\\t\\tERROR: Failed to open file!\\n");\n'
            '\t\t\tReturnValue = false;\n'
            '\t\t}'
        )
        if old not in block:
            raise RuntimeError("Could not locate IMG archive failure branch")
        block = block.replace(old, new, 1)

    pos = block.rfind("return true;")
    if pos < 0:
        raise RuntimeError(f"Success return not found in {signature}")
    block = block[:pos] + "return ReturnValue;" + block[pos + len("return true;"):]

    return source[:start] + block + source[end:]


def patch_empty_line_guards(source: str) -> str:
    for stream in ("IPLFile", "IDEFile"):
        old = (
            f"while(std::getline({stream}, thisLine))\n"
            "\t\t\t{\n"
            "\t\t\t\tif(thisLine.at(0) == '#') continue;"
        )
        new = (
            f"while(std::getline({stream}, thisLine))\n"
            "\t\t\t{\n"
            "\t\t\t\tif(thisLine.empty()) continue;\n"
            "\t\t\t\tif(thisLine.at(0) == '#') continue;"
        )
        if old in source:
            source = source.replace(old, new, 1)
    return source


def patch_output_status(source: str) -> str:
    signature = "bool BuildManager::WriteBinaryFile(const char fname[])"
    start = source.find(signature)
    if start < 0:
        raise RuntimeError(f"Upstream signature not found: {signature}")
    end = source.find("\n}", start)
    if end < 0:
        raise RuntimeError("WriteBinaryFile end not found")
    block = source[start:end + 2]
    if "ColAndreasBinaryfile.flush();" in block:
        return source
    pos = block.rfind("return true;")
    if pos < 0:
        raise RuntimeError("WriteBinaryFile success return not found")
    replacement = (
        "ColAndreasBinaryfile.flush();\n"
        "\t\treturn ColAndreasBinaryfile.good();"
    )
    block = block[:pos] + replacement + block[pos + len("return true;"):]
    return source[:start] + block + source[end + 2:]


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: patch_buildmanager.py <BuildManager.cpp>", file=sys.stderr)
        return 2

    path = Path(sys.argv[1])
    source = path.read_text(encoding="utf-8")

    # The upstream translation unit uses memcpy/strcmp without declaring them.
    if "#include <cstring>" not in source:
        source = source.replace(
            "#include <sstream>",
            "#include <sstream>\n#include <cstring>",
            1,
        )

    source = patch_function(
        source,
        "bool BuildManager::ExtractImageFiles()",
        "bool BuildManager::ExtractCollisionFiles()",
        add_return_flag=True,
        mark_img_failure=True,
    )
    source = patch_function(
        source,
        "bool BuildManager::ExtractCollisionFiles()",
        "void BuildManager::ReadBinaryItemPlacementData",
    )
    source = patch_function(
        source,
        "bool BuildManager::ExtractItemPlacementFiles()",
        "bool BuildManager::ExtractItemDefinitionFiles",
    )
    source = patch_empty_line_guards(source)
    source = patch_output_status(source)

    path.write_text(source, encoding="utf-8")
    print(
        "BuildManager.cpp patched: IMG/COL/IPL failures propagate, blank "
        "IPL/IDE lines are safe, and output write status is checked."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
