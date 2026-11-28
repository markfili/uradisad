import shutil

import pytest

from catalog.load import LoadError, load


def test_curated_description_wins(catalog):
    alpha = catalog.listings[0]
    assert alpha.description == "Curated alpha text."
    assert alpha.title == "Alpha"


def test_og_fills_empty_description(catalog):
    assert catalog.listings[1].description == "OG beta text."


def test_image_copied_from_cache(catalog):
    alpha = catalog.listings[0]
    assert alpha.image == "aaaa.jpg"
    assert alpha.image_og == "https://alpha.example/og.png"
    assert alpha.site_name == "Alpha Site"


def test_missing_screenshot_gives_empty_image(catalog):
    assert catalog.listings[1].image == ""  # file missing on disk
    assert catalog.listings[2].image == ""  # no cache entry


def test_events_and_series_loaded(catalog):
    assert [e.id for e in catalog.events] == ["meetup-1", "meetup-2"]
    assert catalog.events[0].date == "2026-03-05"
    assert catalog.events[0].items[1].url == "https://external.example/"
    assert catalog.series[0].id == "meetup"


def test_vocabularies_keep_file_order(catalog):
    assert [d.id for d in catalog.domains] == ["novac", "promet"]
    assert [w.id for w in catalog.ways] == ["watch", "build"]
    assert [k.id for k in catalog.kinds] == ["data", "tool"]
    assert [r.id for r in catalog.regions] == ["zagreb", "croatia"]
    assert catalog.ways[0].first_person == "Pratim odluke i novac"
    assert (catalog.ways[0].color, catalog.ways[0].on_color, catalog.ways[0].icon) == (
        "#FFC20E", "#000000", "magnifier-coin")
    assert catalog.domains[0].dcat == ["ECON"]


def test_checked_date_becomes_iso_string(catalog):
    assert catalog.listings[0].checked == "2026-11-20"
    assert catalog.listings[1].checked == ""


def test_missing_vocabulary_file_named(root):
    (root / "data" / "kinds.yaml").unlink()
    with pytest.raises(LoadError, match="kinds.yaml"):
        load(root / "data", root / "assets")


def test_legacy_fields_recorded(root):
    p = root / "data" / "sources.yaml"
    p.write_text(p.read_text().replace("    kind: tool\n", "    type: tool\n    kind: tool\n", 1))
    cat = load(root / "data", root / "assets")
    assert cat.listings[0].legacy_fields == ["type"]
