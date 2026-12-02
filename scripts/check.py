#!/usr/bin/env python3
"""Check both Touying themes, reveal state, and copied-starter workflows."""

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
    "personal-starter": (5, 4),
    "personal-reveals": (7, 4),
    "auto-fit": (7, 6),
    "personal-auto-fit": (7, 6),
    "title-slides": (7, 7),
    "personal-title-slides": (7, 7),
    "supervision-meetings": (16, 13),
    "meeting-oct_28": (9, 7),
    "meeting-nov_4": (7, 6),
    "meeting-nov_18": (7, 6),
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
    subtitles = evaluate(source,
        'query(<observed-subtitle>).map(it => if it.value == none { none } else { it.value == [Equation context] })',
        options)
    expected = [True, None] if handout else [True, True, True, None, None]
    if subtitles != expected:
        raise AssertionError(f"Subtitle changed across reveals or leaked to the next slide: {subtitles}")
    sources = evaluate(source,
        'query(<observed-sources>).map(it => if it.value == [] { none } '
        'else { it.value == (link("https://example.com/first")[First source], '
        '[Second source]).join([; ]) })',
        options)
    if sources != expected:
        raise AssertionError(f"Sources changed across reveals or leaked to the next slide: {sources}")


def check_auto_fit(source, options, handout, destination):
    sizes = evaluate(source,
        '(sparse: query(<sparse-size>).map(it => it.value / 1pt), '
        'dense: query(<dense-size>).map(it => it.value / 1pt), '
        'header: query(<header-size>).map(it => it.value / 1pt), '
        'fixed: query(<fixed-size>).map(it => it.value / 1pt))', options)
    if sizes["sparse"] != [20] or sizes["fixed"] != [20]:
        raise AssertionError(f"Sparse or opted-out text changed size: {sizes}")
    count = 1 if handout else 2
    if len(sizes["dense"]) != count or not all(0 < size < 20 for size in sizes["dense"]):
        raise AssertionError(f"Dense content did not shrink: {sizes}")
    if len(set(sizes["dense"])) != 1 or sizes["header"] != [15] * count:
        raise AssertionError(f"Reveal or header size changed: {sizes}")
    # The fixture's 55 mm image must stay centred while shrinking. The SVG
    # matrix is relative to the slide body, whose width is 320 - 2 * 14 mm.
    images = 0
    points_per_mm = 72 / 25.4
    for page in destination.glob("*.svg"):
        for element in ET.parse(page).getroot().iter():
            if element.tag.rsplit("}", 1)[-1] != "image":
                continue
            if abs(float(element.attrib.get("height", 0)) - 55 * points_per_mm) > 0.01:
                continue
            transform = re.fullmatch(r"matrix\(([^)]+)\)", element.attrib.get("transform", ""))
            if transform is None:
                raise AssertionError("Fitted image has no scaling matrix")
            a, _, _, _, x, _ = map(float, transform.group(1).replace(",", " ").split())
            centre = x + a * float(element.attrib["width"]) / 2
            if abs(centre - 292 * points_per_mm / 2) > 0.1:
                raise AssertionError(f"Fitted image lost its centre alignment: {centre}")
            images += 1
    if images != count:
        raise AssertionError(f"Expected {count} fitted images, got {images}")


def check_titles(source, options):
    text = evaluate(source,
        'query(<observed-text>).map(it => (page: it.location().page(), text: it.value))', options)
    def on_page(page):
        return " ".join(it["text"] for it in text if it["page"] == page)
    for page in (1, 5):
        if not all(value in on_page(page) for value in ("Default title", "Default author", "Default date")):
            raise AssertionError(f"Default title metadata missing on page {page}")
    if not all(value in on_page(3) for value in ("Second meeting", "Another author", "4 November 2026")):
        raise AssertionError("Repeated title did not use its local metadata")
    if "Default date" in on_page(7) or "2026" not in on_page(7):
        raise AssertionError("Datetime title override was not formatted")
    numbers = evaluate(source,
        'query(<pdfpc>).filter(it => it.value.t == "LogicalSlide").map(it => it.value.v)', options)
    if numbers != [1, 1, 1, 2, 2, 3, 3]:
        raise AssertionError(f"Repeated titles changed content slide numbering: {numbers}")


def check_supervision(source, options, handout):
    expression = 'query(<pdfpc>).filter(it => it.value.t == "LogicalSlide").map(it => it.value.v)'
    numbers = evaluate(source, expression, options)
    expected = ([1, 1, 2, 3, 4, 5, 5, 6, 7, 8, 9, 10, 11] if handout else
                [1, 1, 2, 2, 3, 4, 5, 5, 6, 7, 7, 8, 9, 9, 10, 11])
    if numbers != expected:
        raise AssertionError(f"Combined meeting numbering changed: {numbers}")
    for meeting in source.parent.glob("*.typ"):
        if meeting.name == "master.typ":
            continue
        standalone = evaluate(meeting, expression, options)
        selected = evaluate(source, expression, options + ["--input", f"meeting={meeting.name}"])
        if standalone != selected:
            raise AssertionError(f"{meeting.name}: standalone and master numbering differ")


def main():
    version = subprocess.run(["typst", "--version"], capture_output=True, text=True, check=True)
    print(version.stdout.strip(), flush=True)
    sources = {
        p.parent.name: p
        for p in sorted((ROOT / "presentations").glob("*/*.typ"))
        if not p.parent.name.startswith(".")
    }
    # Prefer the deck entry point over included meeting fragments.
    for name, source in sources.items():
        sources[name] = next(
            (source.parent / filename for filename in ("master.typ", "starter.typ")
             if (source.parent / filename).is_file()), source)
    sources["reveals"] = ROOT / "tests" / "reveals.typ"
    sources["personal-reveals"] = ROOT / "tests" / "reveals.typ"
    sources["auto-fit"] = ROOT / "tests" / "auto-fit.typ"
    sources["personal-auto-fit"] = ROOT / "tests" / "auto-fit.typ"
    sources["title-slides"] = ROOT / "tests" / "title-slides.typ"
    sources["personal-title-slides"] = ROOT / "tests" / "title-slides.typ"
    for meeting in (ROOT / "presentations" / "supervision-meetings").glob("*.typ"):
        if meeting.name != "master.typ":
            sources[f"meeting-{meeting.stem}"] = meeting
    with tempfile.TemporaryDirectory(prefix="a2i-check-") as temporary:
        temporary = Path(temporary)
        for handout in (False, True):
            mode = "handout" if handout else "presentation"
            options = ["--input", f"handout={str(handout).lower()}"]
            for name, source in sources.items():
                deck_options = options.copy()
                if name.startswith("personal-"):
                    deck_options += ["--input", "theme=personal"]
                destination = temporary / f"{mode}-{name}"
                destination.mkdir()
                expected = EXPECTED_PAGES.get(name, (None, None))[int(handout)]
                count = check_deck(name, source, expected, deck_options, destination)
                if name in ("reveals", "personal-reveals"):
                    check_reveals(source, deck_options, handout)
                if name in ("auto-fit", "personal-auto-fit"):
                    check_auto_fit(source, deck_options, handout, destination)
                if name in ("title-slides", "personal-title-slides"):
                    check_titles(source, deck_options)
                if name == "supervision-meetings":
                    check_supervision(source, deck_options, handout)
                print(f"PASS {name}: {count} pages, 16:9, no warnings ({mode})", flush=True)

        for starter in ("starter", "personal-starter"):
            with tempfile.TemporaryDirectory(prefix=".starter-copy-", dir=ROOT / "presentations") as copied:
                copied = Path(copied)
                shutil.copytree(ROOT / "presentations" / starter, copied, dirs_exist_ok=True)
                destination = temporary / f"copied-{starter}"
                destination.mkdir()
                check_deck("copied-starter", copied / "starter.typ", 5, [], destination)
                print(f"PASS copied {starter}", flush=True)


if __name__ == "__main__":
    main()
