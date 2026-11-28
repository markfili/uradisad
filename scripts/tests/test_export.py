import json

from catalog import export


def test_shape_and_version(catalog, tmp_path):
    export.derive_seen_at(catalog)
    path = tmp_path / "catalog.json"
    export.write_catalog_json(catalog, path, generated_at="2026-01-01T00:00:00Z")
    d = json.loads(path.read_text())
    assert list(d) == ["schemaVersion", "generatedAt", "domains", "ways", "kinds", "regions",
                       "listings", "series", "events"]
    assert d["schemaVersion"] == 3
    assert d["generatedAt"] == "2026-01-01T00:00:00Z"
    assert d["domains"][0] == {"id": "novac", "name": "Novac i tvrtke",
                               "description": "Proračuni, javna nabava, tvrtke i njihovo vlasništvo.",
                               "dcat": ["ECON"]}
    assert d["ways"][0] == {"id": "watch", "chip": "Transparentnost",
                            "imperative": "Prati odluke i novac",
                            "firstPerson": "Pratim odluke i novac",
                            "headline": "pratiti odluke i novac",
                            "color": "#FFC20E", "onColor": "#000000", "icon": "magnifier-coin"}
    assert d["kinds"][1] == {"id": "tool", "name": "Alat"}
    assert d["regions"][0] == {"id": "zagreb", "name": "Zagreb"}
    alpha = d["listings"][0]
    assert alpha["organizer"] == "Udruga Alpha" and alpha["image"] == "aaaa.jpg"
    assert "by" not in alpha and "socials" not in alpha
    assert list(alpha) == ["id", "url", "title", "description", "image", "image_og", "site_name",
                           "domains", "ways", "kind", "region", "checked", "organizer", "seenAt"]
    assert (alpha["domains"], alpha["ways"], alpha["kind"], alpha["region"]) == (
        ["novac"], ["watch"], "tool", "croatia")
    assert alpha["checked"] == "2026-11-20"
    for l in d["listings"]:
        assert not {"categories", "paths", "type"} & set(l)
    assert "checked" not in d["listings"][1]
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
