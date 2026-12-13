"""Build one DCT Launcher ZIP; no publishing or external dependencies."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parent.parent
REQUIRED = ("id", "name", "version", "author", "description", "min_modkit")
MOD = "CduCheck"

BUILD_SWITCH = re.compile(rb'(?m)^([ \t]*local[ \t]+BUILD_MODE[ \t]*=[ \t]*)["\x27](?:dev-test|release)["\x27]([ \t]*(?:--[^\r\n]*)?\r?)$')
SWITCH_LINES = re.compile(rb'(?m)^[ \t]*(?:local[ \t]+)?BUILD_MODE[ \t]*=(?!=)')

def release_source(data):
    """Force the guarded switch off in the ZIP, not in the working tree."""
    safe, count = BUILD_SWITCH.subn(rb'\g<1>"release"\g<2>', data)
    if len(SWITCH_LINES.findall(data)) != count:
        raise ValueError("unexpected BUILD_MODE assignment; refusing to package")
    return safe

def test_release_mode():
    raw = b'local BUILD_MODE = "dev-test"\nif BUILD_MODE ~= "dev-test" then return end\n'
    expected = raw.replace(b'= "dev-test"', b'= "release"', 1)
    assert release_source(raw) == expected
    assert release_source(expected) == expected
    try:
        release_source(b"local BUILD_MODE = choose_mode()\n")
    except ValueError:
        pass
    else:
        raise AssertionError("an unrecognised switch should fail packaging")




def pack(mod, tag):
    source = ROOT / mod
    manifest_path = source / "mod.json"
    if manifest_path.is_symlink():
        raise ValueError("the manifest must be a regular file")
    info = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    if not isinstance(info, dict) or any(
        not isinstance(info.get(key), str) or not info[key].strip() for key in REQUIRED
    ):
        raise ValueError(f"missing or empty manifest fields: {', '.join(REQUIRED)}")
    version = r"(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}"
    if info["id"] != mod or not all(re.fullmatch(version, info[key]) for key in ("version", "min_modkit")):
        raise ValueError("manifest needs the exact folder ID and numeric MAJOR.MINOR.PATCH versions")
    expected = f'{mod}-v{info["version"]}'
    if tag and tag != expected:
        raise ValueError(f"tag {tag!r} does not match manifest ({expected})")
    notes = (ROOT / "RELEASE_NOTES.md").read_text(encoding="utf-8-sig")
    first_line = notes.partition("\n")[0].strip()
    if not first_line or first_line.startswith(("#", "-", "*", "`", ">")):
        raise ValueError("release notes must start with a plain description for the launcher")
    files = {manifest_path.name: manifest_path.read_bytes()}
    for path in sorted(source.glob("*.lua")):
        data = path.read_bytes()
        if path.is_symlink() or not re.fullmatch(r"[A-Za-z0-9_-]+\.lua", path.name) or data.startswith((b"\x1bLua", b"\x1bLJ")):
            raise ValueError(f"not a supported plain Lua source: {path.name}")
        data.decode("utf-8-sig")
        files[path.name] = release_source(data)
    if info.get("main", "main.lua") not in files:
        raise ValueError("Lua entry point missing")
    out = ROOT / "dist" / f"{expected}.zip"
    out.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(out, "w") as archive:
        for name, data in sorted(files.items()):
            entry = zipfile.ZipInfo(f"{mod}/{name}", (1980, 1, 1, 0, 0, 0))
            archive.writestr(entry, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    with zipfile.ZipFile(out) as archive:
        if archive.testzip() or {name: archive.read(f"{mod}/{name}") for name in files} != files:
            raise ValueError("ZIP failed verification")
    print(f"{hashlib.sha256(out.read_bytes()).hexdigest()}  {out.relative_to(ROOT).as_posix()}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--test-release-mode", action="store_true")
    parser.add_argument("--tag", help="refuse to package if this tag disagrees with mod.json")
    args = parser.parse_args()
    try:
        if args.test_release_mode:
            test_release_mode()
        pack(MOD, args.tag)
    except (ValueError, OSError, zipfile.BadZipFile) as error:
        parser.exit(1, f"{error}\n")
