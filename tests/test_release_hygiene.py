"""Release-hygiene guards.

These tests pin facts that must stay true for a shippable release: the
distributed version is single-sourced and consistent, the licence declared in
the packaging metadata is actually present, and the removed web surface has not
crept back into the core dependency set.
"""

import subprocess
import sys
from pathlib import Path

import core

ROOT = Path(__file__).resolve().parent.parent


def _pyproject_text() -> str:
    return (ROOT / "pyproject.toml").read_text(encoding="utf-8")


def test_version_matches_pyproject():
    """``core.__version__`` and the packaged version must not drift apart."""
    text = _pyproject_text()
    line = next(ln for ln in text.splitlines() if ln.startswith("version ="))
    packaged = line.split("=", 1)[1].strip().strip('"').strip("'")
    assert packaged == core.__version__, (
        f"version drift: pyproject={packaged!r} core={core.__version__!r}"
    )


def test_license_file_exists_and_is_mit():
    license_path = ROOT / "LICENSE"
    assert license_path.exists(), "LICENSE file is missing"
    text = license_path.read_text(encoding="utf-8")
    assert "MIT License" in text
    pyproject = _pyproject_text()
    assert 'license = "MIT"' in pyproject
    assert 'license-files = ["LICENSE"]' in pyproject


def test_web_surface_removed():
    """The CLI-first tool must not ship the optional FastAPI surface."""
    assert not (ROOT / "web").exists(), "web/ should have been removed"


def test_core_dependencies_exclude_web_stack():
    text = _pyproject_text()
    deps_block = text.split("[project.optional-dependencies]")[0]
    for banned in ("fastapi", "uvicorn"):
        assert banned not in deps_block, f"{banned} must not be a core dependency"


def test_cli_imports_without_optional_dependencies():
    """A bare ``pip install`` must import the CLI with no optional extras.

    Regression: ``ai.docgen_workflow`` imported langgraph at module level, so
    the console script died with ModuleNotFoundError before printing anything.
    """
    code = """
import builtins
_real_import = builtins.__import__
def _guard(name, *args, **kwargs):
    if name.split(".")[0] in {"langgraph", "docxtpl", "docx", "fitz", "matplotlib"}:
        raise ImportError(name)
    return _real_import(name, *args, **kwargs)
builtins.__import__ = _guard
import cli
print("ok")
"""
    result = subprocess.run(
        [sys.executable, "-c", code],
        capture_output=True,
        text=True,
        cwd=ROOT,
    )
    assert result.returncode == 0, result.stderr
    assert result.stdout.strip() == "ok"
