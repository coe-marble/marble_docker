"""Command-line helpers for locating bundled Marble Docker assets."""

from __future__ import annotations

import argparse
from pathlib import Path
from typing import Sequence


def main(argv: Sequence[str] | None = None) -> int:
    """Print the absolute path of a bundled Docker asset."""
    parser = argparse.ArgumentParser(
        description="Print the absolute path of a Marble Docker asset."
    )
    parser.add_argument(
        "asset",
        type=Path,
        help="Path relative to the marble_docker package, e.g. ros_image/Dockerfile.",
    )
    args = parser.parse_args(argv)

    package_root = Path(__file__).resolve().parent
    if args.asset.is_absolute():
        parser.error("asset must be a relative path")

    asset = (package_root / args.asset).resolve()
    try:
        asset.relative_to(package_root)
    except ValueError:
        parser.error("asset must stay within the marble_docker package")

    if not asset.is_file():
        parser.error(f"bundled asset does not exist: {args.asset}")

    print(asset)
    return 0
