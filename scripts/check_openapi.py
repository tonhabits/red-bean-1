#!/usr/bin/env python3
"""Pastikan daftar path di RB1_OPENAPI.yaml sama dengan rute di src/main.cpp,
dan info.version sama dengan VERSION di CMakeLists.txt."""
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
code_path = Path(sys.argv[1]) if len(sys.argv) > 1 else root / "src/main.cpp"
yaml_path = Path(sys.argv[2]) if len(sys.argv) > 2 else root / "docs/research/RB1_OPENAPI.yaml"
cmake_path = Path(sys.argv[3]) if len(sys.argv) > 3 else root / "CMakeLists.txt"

yaml_text = yaml_path.read_text()
code_text = code_path.read_text()
cmake_text = cmake_path.read_text()

yaml_paths = set(re.findall(r"^  (/[^:\s]+):", yaml_text, re.M))
code_paths = set(re.findall(r'path == "([^"]+)"', code_text))

missing_in_yaml = sorted(code_paths - yaml_paths)
extra_in_yaml = sorted(yaml_paths - code_paths)

ok = True
if missing_in_yaml:
    print("PATH tidak ada di OpenAPI:", ", ".join(missing_in_yaml))
    ok = False
if extra_in_yaml:
    print("PATH di OpenAPI tanpa handler:", ", ".join(extra_in_yaml))
    ok = False

version_match = re.search(r"^\s*VERSION\s+(\S+)", cmake_text, re.M)
info_match = re.search(r"^  version:\s*(\S+)", yaml_text, re.M)
if not version_match or not info_match:
    print("VERSION tidak ditemukan di CMakeLists.txt atau info.version di OpenAPI")
    ok = False
elif version_match.group(1) != info_match.group(1):
    print(
        "Versi tidak sinkron: CMakeLists.txt="
        + version_match.group(1)
        + " OpenAPI="
        + info_match.group(1)
    )
    ok = False

if not ok:
    sys.exit(1)

print(f"OPENAPI_OK paths={len(yaml_paths)} version={info_match.group(1)}")
