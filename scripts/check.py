#!/usr/bin/env python3
"""Compile the two decks and check pagination, aspect ratio, and font portability."""

from pathlib import Path
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[1]
EXPECTED_PAGES = {"starter": 4, "example": 8}


def compile_deck(source, output, options):
    result = subprocess.run(
        ["typst", "compile", str(source), str(output), *options],
        cwd=ROOT, capture_output=True, text=True,
    )
    if result.returncode or result.stderr.strip():
        raise RuntimeError(result.stderr or f"Typst exited with {result.returncode}")


def check_deck(name, expected, options, destination):
    source = ROOT / f"{name}.typ"
    pdf = destination / f"{name}.pdf"
    compile_deck(source, pdf, options)
    compile_deck(source, destination / f"{name}-{{p}}.svg", options)
    pages = list(destination.glob(f"{name}-*.svg"))
    if len(pages) != expected:
        raise AssertionError(f"{name}: expected {expected} pages, got {len(pages)}")
    for page in pages:
        svg = ET.parse(page).getroot()
        _, _, width, height = map(float, svg.attrib["viewBox"].split())
        if abs(width / height - 16 / 9) > 0.0001:
            raise AssertionError(f"{page.name}: aspect ratio is not 16:9")
    # Typst currently emits page dictionaries directly in its PDF output.
    # Check the actual preview pagination as well as the SVG rendering.
    pdf_pages = len(re.findall(rb"/Type\s*/Page\b", pdf.read_bytes()))
    if pdf_pages != expected:
        raise AssertionError(f"{name}: PDF has {pdf_pages} pages, expected {expected}")


def main():
    version = subprocess.run(["typst", "--version"], capture_output=True, text=True, check=True)
    print(version.stdout.strip())
    with tempfile.TemporaryDirectory(prefix="a2i-check-") as temporary:
        temporary = Path(temporary)
        for mode, options in (
            ("default", []),
            ("portable", ["--ignore-system-fonts", "--input", "font=Libertinus Serif"]),
        ):
            for name, count in EXPECTED_PAGES.items():
                destination = temporary / f"{mode}-{name}"
                destination.mkdir()
                check_deck(name, count, options, destination)
                print(f"PASS {name}: {count} pages, 16:9, no compiler warnings ({mode})")


if __name__ == "__main__":
    main()
