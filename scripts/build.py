#!/usr/bin/env python3
"""Build assets/catalog.json and web_html/ from data/. Run from anywhere."""
import argparse
import functools
import http.server
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from catalog import export, fingerprint, site  # noqa: E402
from catalog.load import LoadError, load  # noqa: E402
from catalog.validate import find_warnings, validate  # noqa: E402


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="verify the build fingerprint only")
    ap.add_argument("--serve", action="store_true", help="build, then serve web_html/ on :8000")
    ap.add_argument("--no-search", action="store_true", help="skip Pagefind (no fingerprint)")
    args = ap.parse_args()

    site_url = os.environ.get("SITE_URL", "https://uradisad.vercel.app")
    site_name = os.environ.get("SITE_NAME", "Uradi sad")

    if args.check:
        if fingerprint.matches(ROOT, site_url, site_name):
            return 0
        print("Run scripts/update.sh (or build.py) before pushing.", file=sys.stderr)
        return 1

    try:
        cat = load(ROOT / "data", ROOT / "assets")
    except LoadError as e:
        print(f"ERROR {e}", file=sys.stderr)
        return 1
    errors = validate(cat)
    if errors:
        for e in errors:
            print(f"ERROR {e}", file=sys.stderr)
        print(f"{len(errors)} error(s); build stopped.", file=sys.stderr)
        return 1

    warnings = find_warnings(cat)
    for w in warnings:
        print(f"WARNING {w}", file=sys.stderr)
    if warnings:
        print(f"{len(warnings)} warning(s).", file=sys.stderr)

    export.derive_seen_at(cat)
    export.write_catalog_json(cat, ROOT / "assets" / "catalog.json")
    site.render_site(cat, ROOT / fingerprint.SITE_DIR, site_url, site_name)
    print(f"Rendered {len(cat.listings)} listings, {len(cat.events)} notes.")

    if not args.no_search:
        subprocess.run(["npx", "--prefix", "scripts", "pagefind", "--site", fingerprint.SITE_DIR],
                       cwd=ROOT, check=True)
        fingerprint.write(ROOT, site_url, site_name)

    if args.serve:
        handler = functools.partial(http.server.SimpleHTTPRequestHandler,
                                    directory=str(ROOT / fingerprint.SITE_DIR))
        print("Serving http://localhost:8000 (Ctrl+C to stop)")
        try:
            http.server.ThreadingHTTPServer(("localhost", 8000), handler).serve_forever()
        except KeyboardInterrupt:
            pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
