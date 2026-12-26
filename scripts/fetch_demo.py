"""Download a pinned demo ZIP, check its SHA-256, and unpack it.

    python scripts/fetch_demo.py <url> <sha256> <work folder>

The ZIP stays in the work folder as <sha256>.zip, and a later run uses it
again. The files go to <work folder>/<sha256>/. The script unpacks nothing
when a check fails. It uses the Python standard library only.
"""

import hashlib
import shutil
import stat
import sys
import urllib.request
import zipfile
from pathlib import Path, PurePosixPath

MAX_ZIP = 50 * 1024 * 1024
MAX_UNPACKED = 200 * 1024 * 1024


class DemoError(Exception):
    pass


def download(url: str, target: Path) -> None:
    part = target.with_suffix(".part")
    size = 0
    with urllib.request.urlopen(url, timeout=60) as response, part.open("wb") as out:
        while chunk := response.read(1 << 16):
            size += len(chunk)
            if size > MAX_ZIP:
                raise DemoError(f"the ZIP is larger than {MAX_ZIP} bytes")
            out.write(chunk)
    part.replace(target)


def digest(path: Path) -> str:
    with path.open("rb") as file:
        return hashlib.file_digest(file, "sha256").hexdigest()


def check_entries(archive: zipfile.ZipFile) -> None:
    total = 0
    for entry in archive.infolist():
        path = PurePosixPath(entry.filename)
        if (
            path.is_absolute()
            or ".." in path.parts
            or "\\" in entry.filename
            or ":" in entry.filename
        ):
            raise DemoError(f"unsafe path in the ZIP: {entry.filename}")
        if stat.S_ISLNK(entry.external_attr >> 16):
            raise DemoError(f"the ZIP has a link: {entry.filename}")
        total += entry.file_size
    if total > MAX_UNPACKED:
        raise DemoError(f"the files are larger than {MAX_UNPACKED} bytes")
    if "index.html" not in archive.namelist():
        raise DemoError("the ZIP has no index.html at its top")


def fetch(url: str, sha256: str, work: Path) -> Path:
    work.mkdir(parents=True, exist_ok=True)
    zip_path = work / f"{sha256}.zip"
    if not zip_path.exists() or digest(zip_path) != sha256:
        download(url, zip_path)
        actual = digest(zip_path)
        if actual != sha256:
            zip_path.unlink()
            raise DemoError(f"the SHA-256 is {actual}, but the pin has {sha256}")
    out = work / sha256
    # Unpack again each time, so a changed file does not go to the site.
    shutil.rmtree(out, ignore_errors=True)
    with zipfile.ZipFile(zip_path) as archive:
        check_entries(archive)
        archive.extractall(out)
    return out


def main(arguments: list[str]) -> int:
    if len(arguments) != 3:
        print("fetch_demo.py: give <url> <sha256> <work folder>.", file=sys.stderr)
        return 2
    try:
        print(fetch(arguments[0], arguments[1], Path(arguments[2])))
    except (DemoError, OSError, zipfile.BadZipFile) as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
