"""Validation rules from the design doc. Returns all errors, never raises."""
import re
from dataclasses import dataclass
from datetime import date

ID_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
MIN_USES = 3
MAX_PER_LISTING = 2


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


def _vocab_fields(entries, file, required, errors):
    for pos, e in enumerate(entries):
        ref = e.id or f"#{pos}"
        for name in required:
            if not getattr(e, name):
                errors.append(Error(file, ref, name, "empty"))


def _check_list(l, ref, field, value, known, errors):
    """A listing's domains or ways: a list of 1-2 distinct known IDs."""
    if not isinstance(value, list):
        errors.append(Error("sources.yaml", ref, field, "must be a list"))
        return
    if not value:
        errors.append(Error("sources.yaml", ref, field, "needs at least 1 value"))
    elif len(value) > MAX_PER_LISTING:
        errors.append(Error("sources.yaml", ref, field, f"at most {MAX_PER_LISTING} values"))
    seen = set()
    for v in value:
        if not isinstance(v, str) or v not in known:
            errors.append(Error("sources.yaml", ref, field, f"unknown {field[:-1]} {v!r}"))
        elif v in seen:
            errors.append(Error("sources.yaml", ref, field, f"{v!r} appears twice"))
        seen.add(v if isinstance(v, str) else repr(v))


HEX_RE = re.compile(r"^#[0-9a-fA-F]{6}$")


def _check_single(ref, field, value, known, errors):
    if not isinstance(value, str):
        errors.append(Error("sources.yaml", ref, field, "must be a string"))
    elif not value:
        errors.append(Error("sources.yaml", ref, field, "missing"))
    elif value not in known:
        errors.append(Error("sources.yaml", ref, field, f"unknown {field} {value!r}"))


def validate(catalog) -> list:
    errors = list(catalog.vocab_errors)
    _check_ids(catalog.domains, "domains.yaml", errors)
    _check_ids(catalog.ways, "ways.yaml", errors)
    _check_ids(catalog.kinds, "kinds.yaml", errors)
    _check_ids(catalog.regions, "regions.yaml", errors)
    _vocab_fields(catalog.domains, "domains.yaml", ("name", "description"), errors)
    for pos, d in enumerate(catalog.domains):
        if not isinstance(d.dcat, list):
            errors.append(Error("domains.yaml", d.id or f"#{pos}", "dcat", "must be a list"))
    _vocab_fields(catalog.ways, "ways.yaml",
                  ("chip", "imperative", "first_person", "headline"), errors)
    _vocab_fields(catalog.ways, "ways.yaml", ("icon",), errors)
    for pos, w in enumerate(catalog.ways):
        for name in ("color", "on_color"):
            if not HEX_RE.match(getattr(w, name)):
                errors.append(Error("ways.yaml", w.id or f"#{pos}", name,
                                    "must be a 6-digit hex colour like #1E50A0"))
    _vocab_fields(catalog.kinds, "kinds.yaml", ("name",), errors)
    _vocab_fields(catalog.regions, "regions.yaml", ("name",), errors)
    _check_ids(catalog.listings, "sources.yaml", errors)
    _check_ids(catalog.series, "series.yaml", errors)
    _check_ids(catalog.events, "events/*.yaml", errors)

    domains = {d.id for d in catalog.domains}
    ways = {w.id for w in catalog.ways}
    kinds = {k.id for k in catalog.kinds}
    regions = {r.id for r in catalog.regions}
    urls = {}
    for pos, l in enumerate(catalog.listings):
        ref = l.id or f"#{pos}"
        if l.url in urls:
            errors.append(Error("sources.yaml", ref, "url", f"same url as {urls[l.url]}"))
        urls.setdefault(l.url, ref)
        _check_list(l, ref, "domains", l.domains, domains, errors)
        _check_list(l, ref, "ways", l.ways, ways, errors)
        _check_single(ref, "kind", l.kind, kinds, errors)
        _check_single(ref, "region", l.region, regions, errors)
        if l.checked:
            try:
                date.fromisoformat(l.checked)
            except ValueError:
                errors.append(Error("sources.yaml", ref, "checked",
                                    f"not an ISO date: {l.checked!r}"))
        for old in l.legacy_fields:
            errors.append(Error("sources.yaml", ref, old,
                                "removed field; see data/domains.yaml, ways.yaml, kinds.yaml"))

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
            elif not it.title:
                errors.append(Error(f, ref, field, "needs an id or a title"))
            if not it.blurb:
                errors.append(Error(f, ref, field, "empty blurb"))
    return errors


def find_warnings(catalog) -> list:
    """Domains and ways used by fewer than MIN_USES listings. They do not stop the build."""
    warnings = []
    for file, entries, field in (("domains.yaml", catalog.domains, "domains"),
                                 ("ways.yaml", catalog.ways, "ways")):
        for v in entries:
            n = sum(1 for l in catalog.listings
                    if isinstance(getattr(l, field), list) and v.id in getattr(l, field))
            if n < MIN_USES:
                warnings.append(Error(file, v.id, "count",
                                      f"used by {n} listing(s); minimum {MIN_USES}"))
    return warnings
