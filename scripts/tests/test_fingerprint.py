import pytest

from catalog import fingerprint

INPUTS = ["scripts/build.py", "scripts/catalog/x.py", "scripts/templates/a.html",
          "scripts/static/s.css", "data/sources.yaml", "assets/screenshots/a.jpg",
          "assets/fonts/f.ttf", "assets/icon/icon.png", "vercel.json",
          "scripts/requirements.txt", "scripts/package-lock.json"]
OUTPUTS = ["assets/catalog.json", "web_html/index.html", "web_html/pagefind/x.js", "data/url_mapping.txt"]


@pytest.fixture
def repo(tmp_path):
    for f in INPUTS + OUTPUTS:
        p = tmp_path / f
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text("v1")
    return tmp_path


def h(repo, url="https://a.test"):
    return fingerprint.compute(repo, url, "N")


@pytest.mark.parametrize("f", INPUTS)
def test_input_change_changes_hash(repo, f):
    before = h(repo)
    (repo / f).write_text("v2")
    assert h(repo) != before


@pytest.mark.parametrize("f", OUTPUTS)
def test_output_change_keeps_hash(repo, f):
    before = h(repo)
    (repo / f).write_text("v2")
    assert h(repo) == before


def test_settings_change_hash(repo):
    assert h(repo) != h(repo, url="https://b.test")
    assert fingerprint.compute(repo, "u", "A") != fingerprint.compute(repo, "u", "B")


def test_write_and_matches(repo):
    assert not fingerprint.matches(repo, "u", "N")
    fingerprint.write(repo, "u", "N")
    assert fingerprint.matches(repo, "u", "N")
    (repo / "data/sources.yaml").write_text("changed")
    assert not fingerprint.matches(repo, "u", "N")
