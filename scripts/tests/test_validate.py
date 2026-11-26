import copy

from catalog.model import EventItem
from catalog.validate import validate


def errs(cat):
    return validate(cat)


def one(cat, file, ref, field):
    found = [e for e in errs(cat) if (e.file, e.ref, e.field) == (file, ref, field)]
    assert found, [str(e) for e in errs(cat)]


def test_fixture_is_valid(catalog):
    assert errs(catalog) == []


def test_duplicate_id(catalog):
    catalog.listings[1].id = "alpha"
    one(catalog, "sources.yaml", "alpha", "id")


def test_malformed_id(catalog):
    catalog.listings[1].id = "Bad_ID"
    one(catalog, "sources.yaml", "Bad_ID", "id")


def test_missing_id_names_position(catalog):
    catalog.listings[2].id = ""
    one(catalog, "sources.yaml", "#2", "id")


def test_duplicate_url(catalog):
    catalog.listings[1].url = catalog.listings[0].url
    one(catalog, "sources.yaml", "beta", "url")


def test_dangling_series(catalog):
    catalog.events[0].series = "nope"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "series")


def test_dangling_listing(catalog):
    catalog.events[0].items[0].listing_id = "nope"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[0]")


def test_item_without_id_or_url(catalog):
    catalog.events[0].items.append(EventItem(blurb="x", title="only title"))
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[2]")


def test_empty_blurb(catalog):
    catalog.events[0].items[0].blurb = ""
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[0]")


def test_listing_twice_in_event(catalog):
    catalog.events[0].items.append(copy.copy(catalog.events[0].items[0]))
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[2]")


def test_bad_date(catalog):
    catalog.events[0].date = "2026-13-40"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "date")


def test_unknown_category(catalog):
    catalog.listings[0].categories = ["nope"]
    one(catalog, "sources.yaml", "alpha", "categories")


def test_unknown_path(catalog):
    catalog.listings[0].paths = ["nope"]
    one(catalog, "sources.yaml", "alpha", "paths")


def test_missing_event_image(catalog):
    catalog.events[0].image = "nope.jpg"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "image")
