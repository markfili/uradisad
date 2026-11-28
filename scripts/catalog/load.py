"""Read the curated YAML/JSON inputs and the OG cache into a Catalog."""
import json
from datetime import date, datetime
from pathlib import Path

import yaml

from .model import Catalog, Domain, Event, EventItem, Listing, Series, Term, Way
from .validate import Error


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


class LoadError(Exception):
    """An input file is missing."""


LEGACY_FIELDS = ("categories", "paths", "type")


def _vocab(data_dir: Path, name: str, build, errors: list) -> list:
    """Entries of data/<name>.yaml, in file order. Structural problems go to errors."""
    path = data_dir / f"{name}.yaml"
    if not path.is_file():
        raise LoadError(f"missing vocabulary file: {path}")
    file = path.name
    raw = _yaml(path)
    if not isinstance(raw, dict) or name not in raw:
        errors.append(Error(file, name, name, "missing top-level key"))
        return []
    items = raw[name]
    if not isinstance(items, list):
        errors.append(Error(file, name, name, "not a list"))
        return []
    if not items:
        errors.append(Error(file, name, name, "empty list"))
    out = []
    for pos, item in enumerate(items):
        if not isinstance(item, dict):
            errors.append(Error(file, f"#{pos}", name, "entry is not a mapping"))
            continue
        out.append(build(item))
    return out


def load(data_dir, assets_dir=None) -> Catalog:
    data_dir = Path(data_dir)
    assets_dir = Path(assets_dir) if assets_dir else data_dir.parent / "assets"

    og_path = data_dir / "og_metadata.json"
    og = json.loads(og_path.read_text(encoding="utf-8")) if og_path.exists() else {}

    vocab_errors = []
    domains = _vocab(data_dir, "domains", lambda r: Domain(
        _s(r.get("id")), _s(r.get("name")), _s(r.get("description")),
        r.get("dcat") if r.get("dcat") is not None else []), vocab_errors)
    ways = _vocab(data_dir, "ways", lambda r: Way(
        _s(r.get("id")), _s(r.get("chip")), _s(r.get("imperative")),
        _s(r.get("first_person")), _s(r.get("headline")),
        _s(r.get("color")), _s(r.get("on_color")), _s(r.get("icon"))), vocab_errors)
    kinds = _vocab(data_dir, "kinds", lambda r: Term(_s(r.get("id")), _s(r.get("name"))),
                   vocab_errors)
    regions = _vocab(data_dir, "regions", lambda r: Term(_s(r.get("id")), _s(r.get("name"))),
                     vocab_errors)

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
            domains=raw["domains"] if raw.get("domains") is not None else [],
            ways=raw["ways"] if raw.get("ways") is not None else [],
            kind=raw["kind"] if raw.get("kind") is not None else "",
            region=raw["region"] if raw.get("region") is not None else "",
            checked=_s(raw.get("checked")),
            by=raw.get("by") or None,
            organizer=_s(raw.get("organizer")),
            socials=raw.get("socials") or None,
            legacy_fields=[k for k in LEGACY_FIELDS if k in raw],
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

    return Catalog(domains=domains, ways=ways, kinds=kinds, regions=regions, listings=listings,
                   series=series, events=events, data_dir=data_dir, assets_dir=assets_dir,
                   vocab_errors=vocab_errors)
