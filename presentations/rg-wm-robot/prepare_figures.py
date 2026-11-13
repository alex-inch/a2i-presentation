#!/usr/bin/env python3
"""Extract cited paper figures for starter.typ using Poppler.

Run from any directory. The local PDFs are in the ignored papers/ directory.
Figures are faithful rectangular page crops, with no redrawing or relabelling.
"""

from pathlib import Path
import math
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
DPI = 180
# name, paper, one-based PDF page, normalized (left, top, right, bottom)
FIGURES = [
    ("daydreamer-robots", "daydreamer", 1, (0.16, 0.682, 0.85, 0.812)),
    ("daydreamer-async", "daydreamer", 2, (0.56, 0.126, 0.83, 0.298)),
    ("daydreamer-learning", "daydreamer", 3, (0.17, 0.055, 0.86, 0.28)),
    ("modem-hardware-results", "modem-v2", 6, (0.08, 0.055, 0.49, 0.275)),
    ("simdist-manipulation", "simdist", 1, (0.078, 0.22, 0.93, 0.457)),
    ("simdist-pipeline", "simdist", 2, (0.08, 0.065, 0.95, 0.365)),
    ("simdist-pretraining", "simdist", 2, (0.08, 0.065, 0.95, 0.230)),
    ("simdist-adaptation", "simdist", 2, (0.08, 0.230, 0.95, 0.365)),
    ("simdist-results", "simdist", 7, (0.075, 0.055, 0.95, 0.492)),
    ("simdist-results-wide", "simdist", 7, (0.065, 0.165, 0.65, 0.317)),
    ("simdist-results-legend", "simdist", 7, (0.075, 0.464, 0.95, 0.492)),
    ("simdist-freezing", "simdist", 9, (0.075, 0.505, 0.50, 0.626)),
    ("tactile-platform", "tactile-insertion", 1, (0.51, 0.20, 0.965, 0.475)),
    ("tactile-results", "tactile-insertion", 2, (0.075, 0.065, 0.49, 0.19)),
    ("skydreamer-supervision", "skydreamer", 7, (0.07, 0.335, 0.50, 0.55)),
    ("fowm-overview", "fowm", 2, (0.23, 0.073, 0.79, 0.255)),
    ("fowm-pick-transfer", "fowm", 17, (0.506, 0.511, 0.824, 0.568)),
    ("supermimic-loop", "supermimic", 4, (0.17, 0.055, 0.84, 0.255)),
    ("supermimic-gradients", "supermimic", 8, (0.17, 0.075, 0.85, 0.225)),
    ("diwa-pipeline", "diwa", 4, (0.15, 0.095, 0.86, 0.305)),
    ("diwa-results", "diwa", 8, (0.51, 0.09, 0.85, 0.25)),
]


def main():
    out = ROOT / "assets"
    out.mkdir(exist_ok=True)
    for name, paper, page, crop in FIGURES:
        if sys.argv[1:] and name not in sys.argv[1:]:
            continue
        pdf = ROOT / "papers" / f"{paper}.pdf"
        info = subprocess.check_output(["pdfinfo", str(pdf)], text=True)
        match = re.search(r"Page\s+size:\s+([\d.]+)\s+x\s+([\d.]+)\s+pts", info)
        if not match:
            raise RuntimeError(f"Could not determine page dimensions: {pdf}")
        width, height = (float(value) * DPI / 72 for value in match.groups())
        left, top, right, bottom = crop
        x, y = math.floor(left * width), math.floor(top * height)
        w, h = math.ceil(right * width) - x, math.ceil(bottom * height) - y
        subprocess.run([
            "pdftoppm", "-f", str(page), "-l", str(page), "-singlefile",
            "-r", str(DPI), "-x", str(x), "-y", str(y), "-W", str(w), "-H", str(h),
            "-png", str(pdf), str(out / name),
        ], check=True, capture_output=True)
        print(f"{name}.png: {paper}, PDF p. {page}", flush=True)


if __name__ == "__main__":
    main()
