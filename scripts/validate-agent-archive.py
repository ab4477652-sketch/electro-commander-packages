#!/usr/bin/env python3
"""Validate an ECS source archive before extracting it."""

from pathlib import PurePosixPath
import sys
import tarfile


def validate_archive(path: str) -> None:
    try:
        archive = tarfile.open(path, mode="r:gz")
    except (OSError, tarfile.TarError) as exc:
        raise ValueError(f"Invalid ECS agent archive: {exc}") from exc

    with archive:
        names = set()
        for member in archive.getmembers():
            name = PurePosixPath(member.name)
            if name.is_absolute() or ".." in name.parts:
                raise ValueError(f"Unsafe archive path: {member.name!r}")
            if member.issym() or member.islnk():
                raise ValueError(f"Archive links are not permitted: {member.name!r}")
            if not (member.isfile() or member.isdir()):
                raise ValueError(f"Unsupported archive entry: {member.name!r}")
            names.add(name.as_posix())

        if "agent/pyproject.toml" not in names:
            raise ValueError("Archive does not contain agent/pyproject.toml")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Usage: validate-agent-archive.py ARCHIVE.tar.gz")
    try:
        validate_archive(sys.argv[1])
    except ValueError as exc:
        print(exc, file=sys.stderr)
        raise SystemExit(1)
    print("ECS agent archive structure is valid.")
