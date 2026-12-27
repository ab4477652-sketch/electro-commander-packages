import importlib.util
import io
import pathlib
import tarfile
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / "scripts" / "validate-agent-archive.py"
SPEC = importlib.util.spec_from_file_location("archive_validator", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class ArchiveValidationTests(unittest.TestCase):
    def make_archive(self, root, entries):
        path = root / "agent.tar.gz"
        with tarfile.open(path, "w:gz") as archive:
            for name, kind in entries:
                info = tarfile.TarInfo(name)
                if kind == "file":
                    data = b"[project]\nname='ecs'\n"
                    info.size = len(data)
                    archive.addfile(info, io.BytesIO(data))
                elif kind == "dir":
                    info.type = tarfile.DIRTYPE
                    archive.addfile(info)
                elif kind == "symlink":
                    info.type = tarfile.SYMTYPE
                    info.linkname = "../../outside"
                    archive.addfile(info)
        return path

    def test_accepts_expected_agent_layout(self):
        with tempfile.TemporaryDirectory() as directory:
            archive = self.make_archive(pathlib.Path(directory), [
                ("agent", "dir"),
                ("agent/pyproject.toml", "file"),
            ])
            MODULE.validate_archive(str(archive))

    def test_rejects_parent_traversal(self):
        with tempfile.TemporaryDirectory() as directory:
            archive = self.make_archive(pathlib.Path(directory), [
                ("agent/pyproject.toml", "file"),
                ("../outside.txt", "file"),
            ])
            with self.assertRaisesRegex(ValueError, "Unsafe archive path"):
                MODULE.validate_archive(str(archive))

    def test_rejects_absolute_paths(self):
        with tempfile.TemporaryDirectory() as directory:
            archive = self.make_archive(pathlib.Path(directory), [
                ("agent/pyproject.toml", "file"),
                ("/tmp/outside.txt", "file"),
            ])
            with self.assertRaisesRegex(ValueError, "Unsafe archive path"):
                MODULE.validate_archive(str(archive))

    def test_rejects_links(self):
        with tempfile.TemporaryDirectory() as directory:
            archive = self.make_archive(pathlib.Path(directory), [
                ("agent/pyproject.toml", "file"),
                ("agent/outside", "symlink"),
            ])
            with self.assertRaisesRegex(ValueError, "links are not permitted"):
                MODULE.validate_archive(str(archive))

    def test_requires_project_metadata(self):
        with tempfile.TemporaryDirectory() as directory:
            archive = self.make_archive(pathlib.Path(directory), [
                ("other/pyproject.toml", "file"),
            ])
            with self.assertRaisesRegex(ValueError, "does not contain"):
                MODULE.validate_archive(str(archive))


if __name__ == "__main__":
    unittest.main()
