import copy

from catalog.model import EventItem
from catalog.load import load
from catalog.validate import find_warnings, validate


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


def test_item_without_id_or_title(catalog):
    catalog.events[0].items.append(EventItem(blurb="x", url="https://example.org/"))
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[2]")


def test_item_with_title_only_is_valid(catalog):
    catalog.events[0].items.append(EventItem(blurb="x", title="only title"))
    assert errs(catalog) == []


def test_empty_blurb(catalog):
    catalog.events[0].items[0].blurb = ""
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[0]")


def test_listing_twice_in_event(catalog):
    catalog.events[0].items.append(copy.copy(catalog.events[0].items[0]))
    one(catalog, "events/meetup-1.yaml", "meetup-1", "listings[2]")


def test_bad_date(catalog):
    catalog.events[0].date = "2026-13-40"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "date")


def test_unknown_domain(catalog):
    catalog.listings[0].domains = ["nope"]
    one(catalog, "sources.yaml", "alpha", "domains")


def test_unknown_way(catalog):
    catalog.listings[0].ways = ["nope"]
    one(catalog, "sources.yaml", "alpha", "ways")


def test_unknown_kind(catalog):
    catalog.listings[0].kind = "nope"
    one(catalog, "sources.yaml", "alpha", "kind")


def test_unknown_region(catalog):
    catalog.listings[0].region = "nope"
    one(catalog, "sources.yaml", "alpha", "region")


def test_too_many_domains(catalog):
    catalog.listings[0].domains = ["novac", "promet", "novac"]
    one(catalog, "sources.yaml", "alpha", "domains")


def test_three_distinct_domains(catalog):
    catalog.domains.append(copy.copy(catalog.domains[0]))
    catalog.domains[-1].id = "third"
    catalog.listings[0].domains = ["novac", "promet", "third"]
    one(catalog, "sources.yaml", "alpha", "domains")


def test_too_many_ways(catalog):
    catalog.ways.append(copy.copy(catalog.ways[0]))
    catalog.ways[-1].id = "third"
    catalog.listings[0].ways = ["watch", "build", "third"]
    one(catalog, "sources.yaml", "alpha", "ways")


def test_no_domain(catalog):
    catalog.listings[0].domains = []
    one(catalog, "sources.yaml", "alpha", "domains")


def test_no_way(catalog):
    catalog.listings[0].ways = []
    one(catalog, "sources.yaml", "alpha", "ways")


def test_duplicate_id_in_list(catalog):
    catalog.listings[0].domains = ["novac", "novac"]
    one(catalog, "sources.yaml", "alpha", "domains")


def test_scalar_domains(catalog):
    catalog.listings[0].domains = "novac"
    one(catalog, "sources.yaml", "alpha", "domains")


def test_scalar_ways(catalog):
    catalog.listings[0].ways = "watch"
    one(catalog, "sources.yaml", "alpha", "ways")


def test_missing_kind(catalog):
    catalog.listings[0].kind = ""
    one(catalog, "sources.yaml", "alpha", "kind")


def test_missing_region(catalog):
    catalog.listings[0].region = ""
    one(catalog, "sources.yaml", "alpha", "region")


def test_kind_not_a_string(catalog):
    catalog.listings[0].kind = ["tool"]
    one(catalog, "sources.yaml", "alpha", "kind")


def test_bad_checked_date(catalog):
    catalog.listings[0].checked = "2026-13-40"
    one(catalog, "sources.yaml", "alpha", "checked")


def test_legacy_field(catalog):
    catalog.listings[0].legacy_fields = ["categories"]
    one(catalog, "sources.yaml", "alpha", "categories")


def test_duplicate_vocabulary_id(catalog):
    catalog.domains[1].id = "novac"
    one(catalog, "domains.yaml", "novac", "id")


def test_empty_vocabulary_file(root):
    (root / "data" / "regions.yaml").write_text("regions: []\n")
    cat = load(root / "data", root / "assets")
    one(cat, "regions.yaml", "regions", "regions")


def test_vocabulary_missing_key_and_non_list(root):
    (root / "data" / "regions.yaml").write_text("other: []\n")
    (root / "data" / "kinds.yaml").write_text("kinds: x\n")
    cat = load(root / "data", root / "assets")
    one(cat, "regions.yaml", "regions", "regions")
    one(cat, "kinds.yaml", "kinds", "kinds")


def test_vocabulary_entry_not_a_mapping(root):
    (root / "data" / "kinds.yaml").write_text("kinds:\n  - data\n")
    cat = load(root / "data", root / "assets")
    one(cat, "kinds.yaml", "#0", "kinds")


def test_way_bad_colour_or_icon(catalog):
    catalog.ways[0].color = "#FFF"
    one(catalog, "ways.yaml", "watch", "color")
    catalog.ways[0].color = "#FFC20E"
    catalog.ways[0].on_color = "black"
    one(catalog, "ways.yaml", "watch", "on_color")
    catalog.ways[0].on_color = "#000000"
    catalog.ways[0].icon = ""
    one(catalog, "ways.yaml", "watch", "icon")


def test_way_with_empty_voice(catalog):
    catalog.ways[0].headline = ""
    one(catalog, "ways.yaml", "watch", "headline")


def test_domain_without_name(catalog):
    catalog.domains[0].name = ""
    one(catalog, "domains.yaml", "novac", "name")


def test_fixture_has_warnings_not_errors(catalog):
    assert errs(catalog) == []
    found = {(w.file, w.ref) for w in find_warnings(catalog)}
    assert found == {("domains.yaml", "novac"), ("domains.yaml", "promet"),
                     ("ways.yaml", "watch"), ("ways.yaml", "build")}


def test_warning_text_and_threshold(catalog):
    for _ in range(2):
        l = copy.copy(catalog.listings[0])
        l.domains = ["novac"]
        catalog.listings.append(l)
    w = [x for x in find_warnings(catalog) if x.ref == "novac"]
    assert w == []  # alpha + 2 copies + beta = 4
    novac_only = [x for x in find_warnings(catalog) if x.file == "domains.yaml"]
    assert [str(x) for x in novac_only] == [
        "domains.yaml: promet: count: used by 2 listing(s); minimum 3"]


def test_kinds_and_regions_never_warn(catalog):
    assert all(w.file in ("domains.yaml", "ways.yaml") for w in find_warnings(catalog))


def test_missing_event_image(catalog):
    catalog.events[0].image = "nope.jpg"
    one(catalog, "events/meetup-1.yaml", "meetup-1", "image")
