"""Render the static website with Jinja2."""
import json
import shutil
from pathlib import Path

from jinja2 import Environment, FileSystemLoader, select_autoescape
from PIL import Image

from .export import sorted_events

SCRIPTS = Path(__file__).resolve().parent.parent
BRAND = "#2B4BEE"
MONTHS = ["siječnja", "veljače", "ožujka", "travnja", "svibnja", "lipnja",
          "srpnja", "kolovoza", "rujna", "listopada", "studenoga", "prosinca"]
SUGGEST_EMAIL = "arilus.hr@gmail.com"
TAGLINE = "Imenik hrvatskih organizacija, alata i izvora za građanski aktivizam."
DEFAULT_IMAGE = ("/static/og-default.png", 1024, 500)


def hr_date(iso: str) -> str:
    y, m, d = iso.split("-")
    return f"{int(d)}. {MONTHS[int(m) - 1]} {y}."


def truncate(text: str, limit: int = 200) -> str:
    text = " ".join((text or "").split())
    if len(text) <= limit:
        return text
    return text[:limit].rsplit(" ", 1)[0].rstrip(",.;:") + "…"


def _resize(src: Path, dst: Path, size=None, max_width=None) -> tuple:
    """Write a JPEG copy of src; returns (width, height)."""
    with Image.open(src) as im:
        im = im.convert("RGB")
        if size:
            im = im.resize(size, Image.LANCZOS)
        elif im.width > max_width:
            im = im.resize((max_width, round(im.height * max_width / im.width)), Image.LANCZOS)
        dst.parent.mkdir(parents=True, exist_ok=True)
        im.save(dst, "JPEG", quality=80)
        return im.size


WEBP_WIDTHS = (240, 480, 960)


def _webp_set(src: Path, out_img: Path) -> None:
    """Write <stem>-<w>.webp for each width, 1200x750 aspect ratio."""
    with Image.open(src) as im:
        im = im.convert("RGB")
        for w in WEBP_WIDTHS:
            im.resize((w, round(w * 750 / 1200)), Image.LANCZOS).save(
                out_img / f"{src.stem}-{w}.webp", "WEBP", quality=70, method=6)


def _srcset(l, widths) -> str:
    if not l.image:
        return ""
    stem = Path(l.image).stem
    return ", ".join(f"/img/{stem}-{w}.webp {w}w" for w in widths)


def _write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def _clean(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    for child in out.iterdir():
        if child.name in (".gitkeep", "pagefind"):
            continue
        shutil.rmtree(child) if child.is_dir() else child.unlink()


def _icons(icon_src: Path, out: Path, site_name: str) -> None:
    with Image.open(icon_src) as im:
        im = im.convert("RGBA")
        for name, px in (("favicon-32.png", 32), ("icon-192.png", 192), ("icon-512.png", 512)):
            im.resize((px, px), Image.LANCZOS).save(out / name)
        flat = Image.new("RGB", im.size, BRAND)
        flat.paste(im, mask=im.getchannel("A"))
        flat.resize((180, 180), Image.LANCZOS).save(out / "apple-touch-icon.png")
    manifest = {
        "name": site_name, "short_name": site_name, "lang": "hr", "start_url": "/",
        "display": "browser", "theme_color": BRAND, "background_color": BRAND,
        "icons": [{"src": "/icon-192.png", "sizes": "192x192", "type": "image/png"},
                  {"src": "/icon-512.png", "sizes": "512x512", "type": "image/png"}],
    }
    _write(out / "site.webmanifest", json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")


def render_site(catalog, out_dir, site_url, site_name) -> None:
    out = Path(out_dir)
    site_url = site_url.rstrip("/")
    _clean(out)

    env = Environment(loader=FileSystemLoader(SCRIPTS / "templates"),
                      autoescape=select_autoescape(["html", "xml"]))
    env.filters["hr_date"] = hr_date
    events = sorted_events(catalog)
    listings = {l.id: l for l in catalog.listings}
    series = {s.id: s for s in catalog.series}
    env.globals.update(site_name=site_name, suggest_email=SUGGEST_EMAIL, series=series,
                       listings=listings, events_by_id={e.id: e for e in events},
                       domains=catalog.domains, ways=catalog.ways, kinds=catalog.kinds,
                       regions=catalog.regions,
                       domain_by_id={d.id: d for d in catalog.domains},
                       way_by_id={w.id: w for w in catalog.ways},
                       kind_by_id={k.id: k for k in catalog.kinds},
                       region_by_id={r.id: r for r in catalog.regions})

    # Images: screenshots at 1200x750, note images at most 1200 wide.
    shots = {}
    for l in catalog.listings:
        if l.image and l.image not in shots:
            shots[l.image] = _resize(catalog.assets_dir / "screenshots" / l.image,
                                     out / "img" / l.image, size=(1200, 750))
            _webp_set(out / "img" / l.image, out / "img")
    note_imgs = {}
    for e in events:
        if e.image:
            note_imgs[e.id] = _resize(catalog.data_dir / "events" / "img" / e.image,
                                      out / "img" / "events" / e.image, max_width=1200)

    def listing_image(l):
        return (f"/img/{l.image}", *shots[l.image]) if l.image else DEFAULT_IMAGE

    def note_image(e):
        if e.image:
            return (f"/img/events/{e.image}", *note_imgs[e.id])
        for it in e.items:
            if it.listing_id in listings and listings[it.listing_id].image:
                return listing_image(listings[it.listing_id])
        return DEFAULT_IMAGE

    env.globals["card_image"] = lambda l: listing_image(l)[0]

    env.globals["card_srcset"] = lambda l: _srcset(l, (240, 480))
    env.globals["listing_srcset"] = lambda l: _srcset(l, (480, 960))
    pages = []  # URL paths of every rendered page, for the sitemap

    def page(path, template, title, description, image=DEFAULT_IMAGE, og_type="website",
             published=None, **ctx):
        full_title = f"{title} · {site_name}" if title else site_name
        meta = {
            "title": full_title, "og_title": title or site_name,
            "description": truncate(description), "og_type": og_type,
            "canonical": site_url + path, "image": site_url + image[0],
            "image_width": image[1], "image_height": image[2], "published": published,
        }
        html = env.get_template(template).render(meta=meta, **ctx)
        _write(out / path.lstrip("/") / "index.html", html)
        pages.append(path)

    page("/", "index.html", "", TAGLINE, listings=catalog.listings, latest=events[:3])
    for l in catalog.listings:
        page(f"/izvori/{l.id}/", "listing.html", l.title, l.description, listing_image(l),
             listing=l, seen=[env.globals["events_by_id"][i] for i in l.seen_at])
    years = []
    for e in events:
        year = e.date[:4]
        if not years or years[-1][0] != year:
            years.append((year, []))
        years[-1][1].append(e)
    page("/biljeske/", "notes.html", "Bilješke",
         "Bilješke s događanja i susreta: što smo naučili i koje smo izvore pronašli.",
         years=years)
    for e in events:
        page(f"/biljeske/{e.id}/", "note.html", e.title, e.summary, note_image(e),
             og_type="article", published=e.date, note=e)
    page("/privatnost/", "privacy.html", "Privatnost",
         "Politika privatnosti: ne prikupljamo osobne podatke.")
    page("/o-projektu/", "about.html", "O projektu",
         "Što je ovaj imenik, kome je namijenjen i kako se biraju izvori.")

    _write(out / "404.html", env.get_template("404.html").render(
        meta={"title": f"Stranica nije pronađena · {site_name}", "og_title": "Stranica nije pronađena",
              "description": "Tražena stranica ne postoji.", "og_type": "website",
              "canonical": site_url + "/", "image": site_url + DEFAULT_IMAGE[0],
              "image_width": DEFAULT_IMAGE[1], "image_height": DEFAULT_IMAGE[2],
              "published": None}))

    urls = "".join(f"  <url><loc>{site_url}{p}</loc></url>\n" for p in pages)
    _write(out / "sitemap.xml",
           '<?xml version="1.0" encoding="UTF-8"?>\n'
           f'<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n{urls}</urlset>\n')
    _write(out / "robots.txt", f"User-agent: *\nAllow: /\n\nSitemap: {site_url}/sitemap.xml\n")

    shutil.copytree(SCRIPTS / "static", out / "static")
    fonts = out / "static" / "fonts"
    fonts.mkdir()
    web_fonts = catalog.assets_dir / "fonts" / "web"
    for font in sorted(web_fonts.glob("*.woff2")):
        shutil.copy(font, fonts / font.name)
    for licence in sorted((catalog.assets_dir / "fonts").glob("*-OFL.txt")):
        shutil.copy(licence, fonts / licence.name)
    _icons(catalog.assets_dir / "icon" / "icon.png", out, site_name)
