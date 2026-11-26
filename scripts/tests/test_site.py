import re
import shutil
from xml.etree import ElementTree

import pytest
from PIL import Image

from catalog import export, site

URL = "https://example.test"


def build(catalog, tmp_path, name="site"):
    export.derive_seen_at(catalog)
    out = tmp_path / name
    site.render_site(catalog, out, URL, "TEST")
    return out


@pytest.fixture
def out(catalog, tmp_path):
    return build(catalog, tmp_path)


def test_expected_files(out):
    for f in ["index.html", "izvori/alpha/index.html", "biljeske/index.html",
              "biljeske/meetup-1/index.html", "privatnost/index.html", "o-projektu/index.html",
              "404.html", "sitemap.xml", "robots.txt", "static/pico.min.css",
              "static/site.css", "static/og-default.png", "img/aaaa.jpg"]:
        assert (out / f).is_file(), f


def test_note_meta(out):
    html = (out / "biljeske/meetup-1/index.html").read_text()
    assert '<meta property="og:title" content="Prvi susret">' in html
    assert '<meta property="og:description" content="Sažetak prvog susreta.">' in html
    assert '<meta property="og:type" content="article">' in html
    assert '<meta property="article:published_time" content="2026-03-05">' in html
    assert f'<meta property="og:url" content="{URL}/biljeske/meetup-1/">' in html
    # no note image: first referenced listing's screenshot, absolute
    assert f'<meta property="og:image" content="{URL}/img/aaaa.jpg">' in html
    assert "<title>Prvi susret · TEST</title>" in html
    assert "5. ožujka 2026." in html
    assert "Meetup serija" in html


def test_listing_page_seen_at_and_default_image(out):
    html = (out / "izvori/alpha/index.html").read_text()
    assert "<h2>Viđeno na</h2>" in html
    assert "Drugi susret (12. studenoga 2026.)" in html
    beta = (out / "izvori/beta/index.html").read_text()
    assert "Viđeno na" not in beta
    assert f'content="{URL}/static/og-default.png"' in beta


def test_home_has_notes_block(out):
    html = (out / "index.html").read_text()
    assert "Iz bilježaka" in html
    assert 'id="search"' in html


def test_no_notes(catalog, tmp_path):
    catalog.events = []
    out = build(catalog, tmp_path)
    assert "Iz bilježaka" not in (out / "index.html").read_text()
    assert "Još nema bilježaka." in (out / "biljeske/index.html").read_text()


def test_canonical_everywhere(out):
    for p in out.rglob("*.html"):
        if p.name == "404.html":
            continue
        assert re.search(r'<link rel="canonical" href="https://example\.test/[^"]*">',
                         p.read_text()), p


def test_sitemap(out):
    ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    locs = {e.text for e in ElementTree.parse(out / "sitemap.xml").findall(".//s:loc", ns)}
    expected = {URL + "/" + p.parent.relative_to(out).as_posix() + "/"
                for p in out.rglob("index.html") if p.parent != out}
    expected.add(URL + "/")
    assert locs == expected
    assert not any("404" in l for l in locs)
    assert f"Sitemap: {URL}/sitemap.xml" in (out / "robots.txt").read_text()


def test_icons_and_manifest(out):
    for name, px in [("favicon-32.png", 32), ("apple-touch-icon.png", 180),
                     ("icon-192.png", 192), ("icon-512.png", 512)]:
        assert Image.open(out / name).size == (px, px)
    manifest = (out / "site.webmanifest").read_text()
    assert '"short_name": "TEST"' in manifest and '"lang": "hr"' in manifest


def test_screenshot_width(out):
    assert Image.open(out / "img/aaaa.jpg").size == (1200, 750)


def test_note_image_resized(catalog, root, tmp_path):
    Image.new("RGB", (2400, 1000), "blue").save(root / "data/events/img/n.jpg")
    catalog.events[0].image = "n.jpg"
    out = build(catalog, tmp_path)
    assert Image.open(out / "img/events/n.jpg").size == (1200, 500)
    assert f'content="{URL}/img/events/n.jpg"' in (out / "biljeske/meetup-1/index.html").read_text()


def test_truncate():
    assert site.truncate("a" * 10) == "a" * 10
    t = site.truncate("word " * 100)
    assert t.endswith("…") and len(t) <= 201 and " …" not in t


def test_listing_page_taxonomy_and_checked(out):
    html = (out / "izvori/alpha/index.html").read_text()
    assert "Novac i tvrtke" in html and "Prati odluke i novac" in html
    assert "Alat" in html and "Hrvatska" in html
    assert "Provjereno: 20. studenoga 2026." in html
    beta = (out / "izvori/beta/index.html").read_text()
    assert "Promet i mobilnost, Novac i tvrtke" in beta
    assert "Izgradi nešto, Prati odluke i novac" in beta
    assert "Provjereno" not in beta
