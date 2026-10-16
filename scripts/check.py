#!/usr/bin/env python3
"""Check the A2I Touying decks, reveal state, and copied-starter workflow."""

from pathlib import Path
import json
import re
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
EXPECTED_PAGES = {
    "starter": (5, 4),  # One pause adds a PDF page in presentation mode.
    "example": (8, 8),
    "reveals": (7, 4),
}


def typst(command, arguments, options):
    result = subprocess.run(
        ["typst", command, "--root", str(ROOT), *map(str, arguments), *options],
        cwd=ROOT, capture_output=True, text=True,
    )
    if result.returncode or result.stderr.strip():
        raise RuntimeError(result.stderr or f"Typst exited with {result.returncode}")
    return result.stdout


def evaluate(source, expression, options):
    return json.loads(typst("eval", ["--in", source, expression], options))


def check_deck(name, source, expected, options, destination):
    pdf = destination / f"{name}.pdf"
    typst("compile", [source, pdf], options)
    typst("compile", [source, destination / f"{name}-{{p}}.svg"], options)
    pages = list(destination.glob(f"{name}-*.svg"))
    if expected is not None and len(pages) != expected:
        raise AssertionError(f"{name}: expected {expected} pages, got {len(pages)}")
    for page in pages:
        svg = ET.parse(page).getroot()
        _, _, width, height = map(float, svg.attrib["viewBox"].split())
        if abs(width / height - 16 / 9) > 0.0001:
            raise AssertionError(f"{page.name}: aspect ratio is not 16:9")
    pdf_pages = len(re.findall(rb"/Type\s*/Page\b", pdf.read_bytes()))
    if pdf_pages != len(pages):
        raise AssertionError(f"{name}: PDF and SVG pagination differ")
    return pdf_pages


def check_reveals(source, options, handout):
    numbers = evaluate(source,
        'query(<pdfpc>).filter(it => it.value.t == "LogicalSlide").map(it => it.value.v)',
        options)
    expected = [1, 1, 2, 2] if handout else [1, 1, 1, 1, 2, 2, 2]
    if numbers != expected:
        raise AssertionError(f"Reveal slide numbering: {numbers}")
    footnotes = evaluate(source,
        'query(footnote).map(it => (page: it.location().page(), number: counter(footnote).at(it.location()).first()))',
        options)
    expected = [{"page": 2, "number": 1}] if handout else [
        {"page": 3, "number": 1}, {"page": 4, "number": 1}]
    if footnotes != expected:
        raise AssertionError(f"Hidden or duplicated footnotes: {footnotes}")
    equations = evaluate(source,
        'query(math.equation).map(it => counter(math.equation).at(it.location()).first())',
        options)
    # The hidden equation reserves space in the first reveal as well.
    if equations != ([1] if handout else [1, 1, 1]):
        raise AssertionError(f"Equation numbers changed between reveals: {equations}")
    positions = evaluate(source,
        'query(<persistent-anchor>).map(it => it.location().position().y)',
        options)
    if len(set(positions)) != 1:
        raise AssertionError(f"Content shifts between reveals: {positions}")


def main():
    version = subprocess.run(["typst", "--version"], capture_output=True, text=True, check=True)
    print(version.stdout.strip(), flush=True)
    sources = {
        p.parent.name: p
        for p in sorted((ROOT / "presentations").glob("*/*.typ"))
        if not p.parent.name.startswith(".")
    }
    sources["reveals"] = ROOT / "tests" / "reveals.typ"
    with tempfile.TemporaryDirectory(prefix="a2i-check-") as temporary:
        temporary = Path(temporary)
        for font_mode, font_options in (
            ("default", []),
            ("portable", ["--ignore-system-fonts", "--input", "font=Libertinus Serif"]),
        ):
            for handout in (False, True):
                mode = f"{font_mode}-{'handout' if handout else 'presentation'}"
                options = [*font_options, "--input", f"handout={str(handout).lower()}"]
                for name, source in sources.items():
                    destination = temporary / f"{mode}-{name}"
                    destination.mkdir()
                    expected = EXPECTED_PAGES.get(name, (None, None))[int(handout)]
                    count = check_deck(name, source, expected, options, destination)
                    if name == "reveals":
                        check_reveals(source, options, handout)
                    print(f"PASS {name}: {count} pages, 16:9, no warnings ({mode})", flush=True)

            with tempfile.TemporaryDirectory(prefix=".starter-copy-", dir=ROOT / "presentations") as copied:
                copied = Path(copied)
                shutil.copytree(ROOT / "presentations" / "starter", copied, dirs_exist_ok=True)
                destination = temporary / f"{font_mode}-copied-starter"
                destination.mkdir()
                check_deck("copied-starter", copied / "starter.typ", 5, font_options, destination)
                print(f"PASS copied starter ({font_mode})", flush=True)


if __name__ == "__main__":
    main()
