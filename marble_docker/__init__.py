"""Installed Docker build assets for Marble vehicles."""

from pathlib import Path


def asset_path(*parts: str) -> Path:
    """Return a path relative to this installed Python package."""
    package_root = Path(__file__).resolve().parent
    path = package_root.joinpath(*parts).resolve()
    if not path.is_relative_to(package_root) or not path.is_file():
        raise FileNotFoundError(path)
    return path
