"""Derived data and assets/catalog.json."""
import json
from datetime import datetime, timezone

SCHEMA_VERSION = 2


def sorted_events(catalog) -> list:
    """Newest first, then by id."""
    events = sorted(catalog.events, key=lambda e: e.id)
    return sorted(events, key=lambda e: e.date, reverse=True)


def derive_seen_at(catalog) -> None:
    by_id = {l.id: l for l in catalog.listings}
    for l in catalog.listings:
        l.seen_at = []
    for e in sorted_events(catalog):
        for it in e.items:
            l = by_id.get(it.listing_id)
            if l and e.id not in l.seen_at:
                l.seen_at.append(e.id)


def _listing(l) -> dict:
    d = {"id": l.id, "url": l.url, "title": l.title, "description": l.description,
         "image": l.image, "image_og": l.image_og, "site_name": l.site_name,
         "categories": l.categories, "paths": l.paths}
    for key in ("by", "organizer", "type", "region", "socials"):
        if getattr(l, key):
            d[key] = getattr(l, key)
    d["seenAt"] = l.seen_at
    return d


def _event(e) -> dict:
    d = {"id": e.id}
    if e.series:
        d["series"] = e.series
    d.update(title=e.title, date=e.date, url=e.url, summary=e.summary)
    if e.image:
        d["image"] = e.image
    d["listings"] = [
        {"id": it.listing_id, "blurb": it.blurb} if it.listing_id
        else {"title": it.title, "url": it.url, "blurb": it.blurb}
        for it in e.items
    ]
    return d


def to_dict(catalog, generated_at=None) -> dict:
    generated_at = generated_at or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return {
        "schemaVersion": SCHEMA_VERSION,
        "generatedAt": generated_at,
        "categories": [{"id": c.id, "nameEn": c.name_en, "nameHr": c.name_hr,
                        "description": c.description} for c in catalog.categories],
        "listings": [_listing(l) for l in catalog.listings],
        "series": [{"id": s.id, "title": s.title, "url": s.url, "description": s.description}
                   for s in catalog.series],
        "events": [_event(e) for e in sorted_events(catalog)],
    }


def write_catalog_json(catalog, path, generated_at=None) -> None:
    text = json.dumps(to_dict(catalog, generated_at), indent=2, ensure_ascii=False)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text + "\n", encoding="utf-8")
