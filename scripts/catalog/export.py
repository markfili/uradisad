"""Derived data and assets/catalog.json."""
import json
from datetime import datetime, timezone

SCHEMA_VERSION = 3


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
         "domains": l.domains, "ways": l.ways, "kind": l.kind, "region": l.region}
    for key in ("checked", "by", "organizer", "socials"):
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
        else {"title": it.title, **({"url": it.url} if it.url else {}), "blurb": it.blurb}
        for it in e.items
    ]
    return d


def to_dict(catalog, generated_at=None) -> dict:
    generated_at = generated_at or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return {
        "schemaVersion": SCHEMA_VERSION,
        "generatedAt": generated_at,
        "domains": [{"id": d.id, "name": d.name, "description": d.description, "dcat": d.dcat}
                    for d in catalog.domains],
        "ways": [{"id": w.id, "chip": w.chip, "imperative": w.imperative,
                  "firstPerson": w.first_person, "headline": w.headline, "color": w.color, "onColor": w.on_color,
                  "icon": w.icon} for w in catalog.ways],
        "kinds": [{"id": k.id, "name": k.name} for k in catalog.kinds],
        "regions": [{"id": r.id, "name": r.name} for r in catalog.regions],
        "listings": [_listing(l) for l in catalog.listings],
        "series": [{"id": s.id, "title": s.title, "url": s.url, "description": s.description}
                   for s in catalog.series],
        "events": [_event(e) for e in sorted_events(catalog)],
    }


def write_catalog_json(catalog, path, generated_at=None) -> None:
    text = json.dumps(to_dict(catalog, generated_at), indent=2, ensure_ascii=False)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text + "\n", encoding="utf-8")
