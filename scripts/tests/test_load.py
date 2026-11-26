from catalog.load import load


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
