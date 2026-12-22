"""Install this checkout in Typst's local namespace. No external Python dependencies."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tomllib

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf-8"))["package"]
NAME, VERSION = PACKAGE["name"], PACKAGE["version"]
SPEC = f"@local/{NAME}:{VERSION}"
FILES = ("typst.toml", "lib.typ", "src", "static", "template", "assets", "LICENSE")


def package_path() -> Path:
    if override := os.environ.get("TYPST_PACKAGE_PATH"):
        return Path(override)
    # Ask the compiler so custom XDG directories and platform defaults also work.
    info = subprocess.check_output(["typst", "info", "--format", "json"])
    return Path(json.loads(info)["packages"]["package-path"])


def install(base: Path, *, link: bool) -> Path:
    target = base.expanduser().absolute() / "local" / NAME / VERSION
    if target.is_symlink() and link and target.resolve() == ROOT:
        return target
    if target.exists() or target.is_symlink():
        raise FileExistsError(f"Путь уже занят: {target}. Существующая версия сохранена.")
    target.parent.mkdir(parents=True, exist_ok=True)
    if link:
        target.symlink_to(ROOT, target_is_directory=True)
    else:
        # Reserve a fresh directory before writing. Never replace a user's existing version.
        target.mkdir()
        try:
            for name in FILES:
                source = ROOT / name
                if source.is_dir():
                    shutil.copytree(source, target / name)
                else:
                    shutil.copy2(source, target / name)
        except BaseException:
            shutil.rmtree(target)
            raise
    return target


def main() -> None:
    parser = argparse.ArgumentParser(description="Установка локального пакета Typst")
    parser.add_argument("--link", action="store_true", help="связать с рабочим каталогом")
    parser.add_argument("--package-path", type=Path, help="каталог пакетов Typst до local/")
    args = parser.parse_args()
    try:
        target = install(args.package_path or package_path(), link=args.link)
    except (OSError, subprocess.CalledProcessError, KeyError, ValueError) as error:
        print(f"Установка не выполнена. {error}", file=sys.stderr)
        if args.link and isinstance(error, PermissionError):
            print("Повторите без --link для установки копии.", file=sys.stderr)
        sys.exit(1)
    print(f"{SPEC} → {target}")
    print(f"typst init {SPEC} my-talk")
    print(f'typst compile --font-path "{target / "static/fonts"}" my-talk/main.typ')


if __name__ == "__main__":
    main()
