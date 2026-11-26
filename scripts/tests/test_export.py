import json

from catalog import export


def test_shape_and_version(catalog, tmp_path):
    export.derive_seen_at(catalog)
    path = tmp_path / "catalog.json"
    export.write_catalog_json(catalog, path, generated_at="2026-01-01T00:00:00Z")
    d = json.loads(path.read_text())
    assert list(d) == ["schemaVersion", "generatedAt", "categories", "listings", "series", "events"]
    assert d["schemaVersion"] == 2
    assert d["generatedAt"] == "2026-01-01T00:00:00Z"
    assert d["categories"][0] == {"id": "voting", "nameEn": "Voting", "nameHr": "Glasanje",
                                  "description": "Opis."}
    alpha = d["listings"][0]
    assert alpha["organizer"] == "Udruga Alpha" and alpha["image"] == "aaaa.jpg"
    assert "by" not in alpha and "socials" not in alpha
    assert d["series"][0]["id"] == "meetup"
    assert d["events"][1]["listings"][1] == {"title": "Vanjski projekt",
                                             "url": "https://external.example/",
                                             "blurb": "Nije u katalogu."}


def test_seen_at_newest_first(catalog):
    export.derive_seen_at(catalog)
    by_id = {l.id: l for l in catalog.listings}
    assert by_id["alpha"].seen_at == ["meetup-2", "meetup-1"]
    assert by_id["gamma"].seen_at == ["meetup-2"]
    assert by_id["beta"].seen_at == []


def test_ordering(catalog, tmp_path):
    path = tmp_path / "c.json"
    export.write_catalog_json(catalog, path)
    d = json.loads(path.read_text())
    assert [l["id"] for l in d["listings"]] == ["alpha", "beta", "gamma"]  # YAML order
    assert [e["id"] for e in d["events"]] == ["meetup-2", "meetup-1"]  # newest first
