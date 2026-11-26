"""Validation rules from the design doc. Returns all errors, never raises."""
import re
from dataclasses import dataclass
from datetime import date

ID_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
PATH_IDS = {"vlast", "okolis", "grad", "digitalno", "prava"}  # lib/data/activism_path.dart


@dataclass
class Error:
    file: str
    ref: str  # entry id, or "#<position>" when it has none
    field: str
    message: str

    def __str__(self):
        return f"{self.file}: {self.ref}: {self.field}: {self.message}"


def _check_ids(entries, file, errors, seen_label="id"):
    seen = {}
    for pos, e in enumerate(entries):
        ref = e.id or f"#{pos}"
        if not e.id:
            errors.append(Error(file, ref, "id", "missing"))
        elif not ID_RE.match(e.id):
            errors.append(Error(file, ref, "id", "malformed (lowercase letters, digits, hyphens)"))
        elif e.id in seen:
            errors.append(Error(file, ref, "id", "used twice"))
        seen[e.id] = True


def validate(catalog) -> list:
    errors = []
    _check_ids(catalog.listings, "sources.yaml", errors)
    _check_ids(catalog.series, "series.yaml", errors)
    _check_ids(catalog.events, "events/*.yaml", errors)

    categories = {c.id for c in catalog.categories}
    urls = {}
    for pos, l in enumerate(catalog.listings):
        ref = l.id or f"#{pos}"
        if l.url in urls:
            errors.append(Error("sources.yaml", ref, "url", f"same url as {urls[l.url]}"))
        urls.setdefault(l.url, ref)
        for c in l.categories:
            if c not in categories:
                errors.append(Error("sources.yaml", ref, "categories", f"unknown category {c!r}"))
        for p in l.paths:
            if p not in PATH_IDS:
                errors.append(Error("sources.yaml", ref, "paths", f"unknown path {p!r}"))

    listing_ids = {l.id for l in catalog.listings}
    series_ids = {s.id for s in catalog.series}
    for pos, e in enumerate(catalog.events):
        ref = e.id or f"#{pos}"
        f = e.source_file
        if e.series and e.series not in series_ids:
            errors.append(Error(f, ref, "series", f"unknown series {e.series!r}"))
        try:
            date.fromisoformat(e.date)
        except ValueError:
            errors.append(Error(f, ref, "date", f"not an ISO date: {e.date!r}"))
        if e.image and not (catalog.data_dir / "events" / "img" / e.image).is_file():
            errors.append(Error(f, ref, "image", f"file not found: events/img/{e.image}"))
        used = set()
        for i, it in enumerate(e.items):
            field = f"listings[{i}]"
            if it.listing_id:
                if it.listing_id not in listing_ids:
                    errors.append(Error(f, ref, field, f"unknown listing {it.listing_id!r}"))
                if it.listing_id in used:
                    errors.append(Error(f, ref, field, f"listing {it.listing_id!r} appears twice"))
                used.add(it.listing_id)
            elif not (it.title and it.url):
                errors.append(Error(f, ref, field, "needs an id, or both title and url"))
            if not it.blurb:
                errors.append(Error(f, ref, field, "empty blurb"))
    return errors
