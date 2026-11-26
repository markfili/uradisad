"""Read the curated YAML/JSON inputs and the OG cache into a Catalog."""
import json
from datetime import date, datetime
from pathlib import Path

import yaml

from .model import Catalog, Category, Event, EventItem, Listing, Series


def _s(value) -> str:
    """YAML value as a stripped string ('' for None); dates become ISO."""
    if value is None:
        return ""
    if isinstance(value, (date, datetime)):
        return value.isoformat()[:10]
    return str(value).strip()


def _yaml(path: Path):
    with open(path, encoding="utf-8") as f:
        return yaml.safe_load(f) or {}


def load(data_dir, assets_dir=None) -> Catalog:
    data_dir = Path(data_dir)
    assets_dir = Path(assets_dir) if assets_dir else data_dir.parent / "assets"

    og_path = data_dir / "og_metadata.json"
    og = json.loads(og_path.read_text(encoding="utf-8")) if og_path.exists() else {}

    categories = [
        Category(c["id"], c.get("nameEn", ""), c.get("nameHr", ""), c.get("description", ""))
        for c in json.loads((data_dir / "categories.json").read_text(encoding="utf-8"))
    ]

    listings = []
    for i, raw in enumerate(_yaml(data_dir / "sources.yaml").get("sources") or []):
        cache = og.get(_s(raw.get("url"))) or {}
        image = cache.get("image") or ""
        if image and not (assets_dir / "screenshots" / image).exists():
            image = ""
        listings.append(Listing(
            id=_s(raw.get("id")),
            url=_s(raw.get("url")),
            title=_s(raw.get("title")) or _s(cache.get("title")),
            description=_s(raw.get("description")) or _s(cache.get("description")),
            image=image,
            image_og=_s(cache.get("image_og")),
            site_name=_s(cache.get("site_name")),
            categories=list(raw.get("categories") or []),
            paths=list(raw.get("paths") or []),
            by=raw.get("by") or None,
            organizer=_s(raw.get("organizer")),
            type=_s(raw.get("type")),
            region=_s(raw.get("region")),
            socials=raw.get("socials") or None,
            index=i,
        ))

    series = []
    series_path = data_dir / "series.yaml"
    if series_path.exists():
        for i, raw in enumerate(_yaml(series_path).get("series") or []):
            series.append(Series(_s(raw.get("id")), _s(raw.get("title")),
                                 _s(raw.get("url")), _s(raw.get("description")), i))

    events = []
    for path in sorted((data_dir / "events").glob("*.yaml")):
        raw = _yaml(path)
        items = [
            EventItem(blurb=_s(it.get("blurb")), listing_id=_s(it.get("id")),
                      title=_s(it.get("title")), url=_s(it.get("url")))
            for it in raw.get("listings") or []
        ]
        events.append(Event(
            id=_s(raw.get("id")), series=_s(raw.get("series")), title=_s(raw.get("title")),
            date=_s(raw.get("date")), url=_s(raw.get("url")), summary=_s(raw.get("summary")),
            image=_s(raw.get("image")), items=items, source_file=f"events/{path.name}",
        ))

    return Catalog(categories, listings, series, events, data_dir, assets_dir)
