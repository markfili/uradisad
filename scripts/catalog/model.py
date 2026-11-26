"""Plain dataclasses mirroring the catalog.json shape."""
from dataclasses import dataclass, field
from pathlib import Path


@dataclass
class Category:
    id: str
    name_en: str
    name_hr: str
    description: str


@dataclass
class Listing:
    id: str
    url: str
    title: str
    description: str
    image: str = ""
    image_og: str = ""
    site_name: str = ""
    categories: list = field(default_factory=list)
    paths: list = field(default_factory=list)
    by: dict | None = None
    organizer: str = ""
    type: str = ""
    region: str = ""
    socials: dict | None = None
    seen_at: list = field(default_factory=list)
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
    categories: list = field(default_factory=list)
    listings: list = field(default_factory=list)
    series: list = field(default_factory=list)
    events: list = field(default_factory=list)
    data_dir: Path = Path("data")
    assets_dir: Path = Path("assets")
