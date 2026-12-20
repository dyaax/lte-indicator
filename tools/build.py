"""Builds the flashable ZIP: python tools/build.py"""
import pathlib
import re
import zipfile

root = pathlib.Path(__file__).resolve().parent.parent
src = root / "module"
version = re.search(r"^version=(.+)$", (src / "module.prop").read_text(), re.M).group(1)
out = root / f"lte-indicator-{version}.zip"
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for p in sorted(x for x in src.rglob("*") if x.is_file()):
        data = p.read_bytes()
        assert b"\r" not in data, f"{p} has Windows line endings"
        info = zipfile.ZipInfo(p.relative_to(src).as_posix(), (2025, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o100644 << 16
        z.writestr(info, data)
print(out)
