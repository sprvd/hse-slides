"""Exercise the installed package in a temporary project, independently of the checkout."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path
import subprocess
import sys
import tempfile
import tomllib

ROOT = Path(__file__).resolve().parents[1]
PKG = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf-8"))["package"]
SPEC = f"@local/{PKG['name']}:{PKG['version']}"


def check(work: Path) -> None:
    base = work / "packages"
    env = {
        **os.environ,
        "TYPST_PACKAGE_PATH": str(base),
        "TYPST_PACKAGE_CACHE_PATH": str(work / "cache"),
        "TYPST_FONT_PATHS": str(base / "local" / PKG["name"] / PKG["version"] / "static/fonts"),
    }

    def run(*cmd: str | Path, fails: bool = False) -> str:
        result = subprocess.run(cmd, cwd=work, env=env, capture_output=True, encoding="utf-8")
        if (result.returncode != 0) != fails or "warning:" in result.stderr:
            raise RuntimeError(f"{cmd}\n{result.stdout}\n{result.stderr}")
        return result.stdout + result.stderr

    def render(source: Path, pages: int) -> None:
        out = work / "renders" / source.stem
        out.mkdir(parents=True)
        run("typst", "compile", source, out / "slides.pdf")
        run("typst", "compile", source, out / "{p}.svg")
        images = list(out.glob("*.svg"))
        assert len(images) == pages, (source, len(images), pages)
        for image in images:
            assert 'viewBox="0 0 960 540"' in image.read_text(encoding="utf-8")[:180], image
        print(f"{source.name}: {pages} pages")

    installer = ROOT / "scripts/install.py"
    run(sys.executable, installer)
    assert "уже занят" in run(sys.executable, installer, fails=True)
    run("typst", "init", SPEC, "talk")
    render(work / "talk/main.typ", 6)
    for name, count in (("examples/demo", 9), ("examples/catalog", 21),
                        ("tests/api", 7), ("tests/legacy", 3)):
        render(ROOT / f"{name}.typ", count)
    # The skill must remain usable when installed separately from the repository.
    skill = ROOT / "skills/hse-slides"
    instructions = (skill / "SKILL.md").read_text(encoding="utf-8")
    assert instructions.startswith("---\nname: hse-slides\ndescription: ")
    for path in re.findall(r"\]\(((?:assets|references)/[^)]+)\)", instructions):
        assert (skill / path).is_file(), path
    for name in ("assets/mini-talk.typ", "references/typst.md"):
        assert SPEC in (skill / name).read_text(encoding="utf-8"), name
    render(skill / "assets/mini-talk.typ", 4)
    guide = (skill / "references/typst.md").read_text(encoding="utf-8")
    snippet = re.search(r"```typst\n(.*?)\n```", guide, re.S)
    assert snippet, "Missing Typst example in the skill guide"
    (work / "guide.typ").write_text(snippet[1], encoding="utf-8")
    render(work / "guide.typ", 2)
    headings = run(
        "typst", "eval", "query(heading).map(it => it.body)", "--in", ROOT / "tests/api.typ",
    )
    assert json.loads(headings)[1]["text"] == "Introduction"
    assert "превышение высоты" in run(
        "typst", "compile", ROOT / "tests/overflow.typ", "overflow.pdf", fails=True,
    )
    if os.name != "nt":
        env["TYPST_PACKAGE_PATH"] = str(work / "links")
        env["TYPST_FONT_PATHS"] = str(ROOT / "static/fonts")
        for _ in range(2):
            run(sys.executable, installer, "--link")
        run("typst", "compile", "talk/main.typ", "linked.pdf")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as directory:
        check(Path(directory).resolve())
