"""Copy the compiled supervision deck to the website at /supes/."""

import argparse
import html
import os
from pathlib import Path
import re
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_WEBSITE = ROOT.parents[1] / "website"
SOURCE = ROOT / "output/html/supervision-meetings.html"
RELATIVE = Path("supes") / "index.html"


def prepare(source, title):
    """Keep Touying's embedded slides and player, adding sharing metadata."""
    if "<head>" not in source or not re.search(r"<title>.*?</title>", source):
        raise ValueError("The Touying export has no HTML head/title.")
    source = re.sub(
        r"<title>.*?</title>",
        lambda _: f"<title>{html.escape(title)}</title>",
        source,
        count=1,
    )
    source = re.sub(r'<meta name="(?:description|author)"[^>]*>\s*', "", source)
    return source.replace(
        "<head>",
        """<head>
    <meta name="robots" content="noindex, nofollow, noarchive" />
    <meta name="referrer" content="no-referrer" />""",
        1,
    )


def base_url(website, override):
    if override:
        url = override.rstrip("/")
    else:
        cname = website / "CNAME"
        if not cname.is_file():
            raise ValueError(
                "No website CNAME found; supply --base-url (including any project path)."
            )
        url = "https://" + cname.read_text().strip()
    parsed = urlsplit(url)
    if (
        parsed.scheme not in ("http", "https")
        or not parsed.netloc
        or parsed.query
        or parsed.fragment
    ):
        raise ValueError(
            "The base URL must be an http(s) URL without a query or fragment."
        )
    return url


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--website",
        type=Path,
        help="Website checkout (defaults to the sibling website directory or SUPERVISION_WEBSITE_DIR). Does not commit or push.",
    )
    parser.add_argument(
        "--base-url", help="Override the website URL inferred from CNAME."
    )
    args = parser.parse_args()
    website = (
        args.website
        or Path(os.environ.get("SUPERVISION_WEBSITE_DIR", DEFAULT_WEBSITE))
    ).expanduser().resolve()
    if (
        not (website / "_config.yaml").is_file()
        and not (website / "_config.yml").is_file()
    ):
        parser.error(f"Not a Jekyll website checkout: {website}")
    try:
        url = base_url(website, args.base_url)
        if not SOURCE.is_file():
            raise ValueError(
                "No compiled HTML found. Run ./compile.sh supervision-meetings first."
            )
        source = SOURCE.read_text()
        exported = prepare(source, "Supervision meetings · Alex Inch")
        output = ROOT / "output/share" / RELATIVE
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(exported)
        print(f"Prepared {output}")
        destination = website / RELATIVE
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(exported)
        print(f"Copied {destination}")
        print(f"Share URL after publishing: {url}/supes/")
    except (ValueError, OSError) as error:
        parser.exit(1, f"Sharing export failed: {error}\n")


if __name__ == "__main__":
    main()
