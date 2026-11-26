"""Hash of everything web_html/ and assets/catalog.json depend on."""
import hashlib
from pathlib import Path

FILE_INPUTS = ["scripts/build.py", "vercel.json", "scripts/requirements.txt",
               "scripts/package-lock.json", "assets/icon/icon.png"]
DIR_INPUTS = ["scripts/catalog", "scripts/templates", "scripts/static", "data",
              "assets/screenshots", "assets/fonts"]
EXCLUDED_NAMES = {".DS_Store", "url_mapping.txt"}
SITE_DIR = "web_html"
FINGERPRINT_FILE = f"{SITE_DIR}/.build-fingerprint"


def _files(root: Path):
    found = {p for p in map(lambda f: root / f, FILE_INPUTS) if p.is_file()}
    for d in DIR_INPUTS:
        for p in (root / d).rglob("*"):
            if p.is_file() and p.name not in EXCLUDED_NAMES and "__pycache__" not in p.parts:
                found.add(p)
    return sorted(found, key=lambda p: p.relative_to(root).as_posix())


def compute(repo_root, site_url, site_name) -> str:
    root = Path(repo_root)
    h = hashlib.sha256()
    for p in _files(root):
        h.update(p.relative_to(root).as_posix().encode() + b"\0")
        h.update(p.read_bytes() + b"\0")
    h.update(f"SITE_URL={site_url}\0SITE_NAME={site_name}".encode())
    return h.hexdigest()


def write(repo_root, site_url, site_name) -> None:
    path = Path(repo_root) / FINGERPRINT_FILE
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(compute(repo_root, site_url, site_name) + "\n")


def matches(repo_root, site_url, site_name) -> bool:
    path = Path(repo_root) / FINGERPRINT_FILE
    return path.is_file() and path.read_text().strip() == compute(repo_root, site_url, site_name)
