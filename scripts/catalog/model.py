"""Plain dataclasses mirroring the catalog.json shape."""
from dataclasses import dataclass, field
from pathlib import Path


@dataclass
class Domain:
    id: str
    name: str
    description: str
    dcat: list = field(default_factory=list)


@dataclass
class Way:
    id: str
    chip: str
    imperative: str
    first_person: str
    headline: str
    color: str = ""
    on_color: str = ""
    icon: str = ""


@dataclass
class Term:
    """A kind or a region."""
    id: str
    name: str


@dataclass
class Listing:
    id: str
    url: str
    title: str
    description: str
    image: str = ""
    image_og: str = ""
    site_name: str = ""
    domains: list = field(default_factory=list)  # raw YAML value; validated
    ways: list = field(default_factory=list)  # raw YAML value; validated
    kind: str = ""
    region: str = ""
    checked: str = ""
    by: dict | None = None
    organizer: str = ""
    socials: dict | None = None
    seen_at: list = field(default_factory=list)
    legacy_fields: list = field(default_factory=list)  # removed keys found in the YAML
    index: int = 0  # position in sources.yaml, for error messages


@dataclass
class Series:
    id: str
    title: str
    url: str
    description: str
    index: int = 0


@dataclass
class EventItem:
    blurb: str = ""
    listing_id: str = ""
    title: str = ""
    url: str = ""


@dataclass
class Event:
    id: str
    title: str
    date: str
    url: str
    summary: str
    series: str = ""
    image: str = ""
    items: list = field(default_factory=list)
    source_file: str = ""


@dataclass
class Catalog:
    domains: list = field(default_factory=list)
    ways: list = field(default_factory=list)
    kinds: list = field(default_factory=list)
    regions: list = field(default_factory=list)
    listings: list = field(default_factory=list)
    series: list = field(default_factory=list)
    events: list = field(default_factory=list)
    vocab_errors: list = field(default_factory=list)  # structural errors found while loading
    data_dir: Path = Path("data")
    assets_dir: Path = Path("assets")
