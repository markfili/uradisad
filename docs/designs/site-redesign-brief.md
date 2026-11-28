# Design brief: website redesign (and the system the app inherits)

Status: draft for review. Scope: the static site in `scripts/templates/` and `scripts/static/`. The Flutter app follows later, from the same `DESIGN.md`.

The name, logo and brand colour are being worked out in a separate session. This brief treats them as placeholders (see "Brand slots"), so a rename changes tokens, not the design.

## 1. Subject, audience, job

**Subject.** A curated directory of Croatian (mostly Zagreb) open data, civic tech and activism resources: about 50 listings, plus event notes from meetups such as ZGBit. Each listing answers "what can I *do* with this": find out, follow decisions and money, request and report, join, learn, build.

**Audience.** Citizens who already want to act and don't know where to start. Second, people active in civic tech who use it as a reference and send it to others. Most arrive on a phone from a shared link.

**Primary job.** Get someone from "Želim …" to the right listing in two taps: pick a way, narrow it if needed, open the listing. Everything bold about the design has to serve that, not compete with it.

**Modes** (impeccable's terms): the home page is *Operate*: filtering, scanning, deciding. Listing pages, notes and the about page are *Read*: quiet, typographic, one column.

## 2. What exists today

- Pico CSS defaults, Plus Jakarta Sans, one accent (#2B4BEE, from the app icon), light and dark themes from Pico.
- Home: title, one-line intro, the "Želim [headline]" sentence that cycles through the six ways, way chips, a search box, a Tema/Vrsta/Mjesto filter panel (sidebar on desktop), a grid of identical image cards (OG screenshots).
- Listing: title, screenshot, description, a definition list (Tema, Želim, Vrsta, Mjesto), "Provjereno", "Viđeno na".
- It works and it's accessible, but it looks like every Pico site. Item 4 of the frontend-design list (identical cards, one radius, soft shadow) is exactly what it does now.

## 3. Constraints (non-negotiable)

- **Croatian diacritics.** Every typeface must have č ć đ š ž and their capitals, including **Đ**, in every weight we use. Check before choosing; many display faces lack Đđ.
- **Self-hosted fonts, no third-party CDNs.** The site promises cookie-free and has a privacy page. SIL OFL fonts, bundled for the web and the Flutter app alike.
- **Works without JavaScript.** Without JS the page shows the full catalog and no controls; the design must look finished in that state too.
- **Filter state stays in the URL** (`zelim`, `tema`, `vrsta`, `mjesto`, `q`) and `filter.js` keeps working. Pagefind keeps working.
- **Accessibility floor:** WCAG AA contrast for all text, visible keyboard focus, `prefers-reduced-motion` respected, 44 px touch targets, readable at 320 px wide, 200% zoom.
- **Light and dark.** The app has both; the system defines both from the start.
- **Nonpartisan.** The footer says it's not tied to any party or institution. Avoid imagery read as party colours or one political camp (red star, šahovnica, raised fists).
- **Images:** listing images are OG screenshots of very different sites. The design has to make that mess look intentional (one treatment for all) or not depend on it.
- **Portable to Flutter.** Every core effect must be reproducible in Flutter without a web view: flat colour, type, borders, simple blend modes. No effect that only CSS can do may carry meaning.

## 4. Brand slots (swappable)

The name and logo session fills these. Nothing else in the system may hard-code them.

| Slot | Today | Where it is used |
| --- | --- | --- |
| `brand.name` | Uradi sad | `SITE_NAME` env var, `<title>`, OG tags, Play listing |
| `brand.wordmark` | text in `.brand` | header, OG image, app splash; one SVG, rendered in `ink` |
| `brand.mark` | app icon | favicon, app icon, OG image |
| `colors.brand` | #2B4BEE | **alias only**: points at one palette colour, never used directly in components |

The system's own palette (below) is designed to stand without the brand colour. When the brand arrives, `colors.brand` is mapped to the nearest palette colour, or the palette adds it as a sixth colour.

## 5. Three directions

Each is a full token plan. Before Stitch mockups, each was checked against frontend-design's list of generic defaults; section 6 says what changed.

### A. Plakat: risograph street poster

The look of photocopied and riso-printed flyers on Zagreb lamp posts: two spot inks printed slightly out of register, overprint where they cross, big, loud type.

- **Colour:** Paper `#EEF0EC` (cool newsprint, not cream), Riso blue `#0078BF`, Fluorescent pink `#FF48B0`, Overprint `#3B2A8C` (blue over pink), Ink `#000000`.
- **Type:** *Anybody* (OFL, variable width axis) for display, set extra-condensed and huge; *Literata* (OFL) for body. Verify Đđ in both.
- **Layout:** a giant "Želim [___]" poster headline across the full width, then a dense, poster-board grid of listings like flyers pinned up, slightly different sizes based on how many ways a listing covers.

```
+--------------------------------------------------+
| UradiSad                       Bilješke  O nama   |
|                                                   |
|  ŽELIM PRATITI                                    |
|  ODLUKE I NOVAC     (pink over blue, misregister) |
|                                                   |
| [Saznaj][Prati][Zatraži][Uključi se][Nauči][Gradi]|
| [ search ......................... ] [Filteri]    |
| +--------+ +----+ +---------+ +----+              |
| | flyer  | |    | |  flyer  | |    |              |
| +--------+ +----+ +---------+ +----+              |
+--------------------------------------------------+
```

- **Principles:** two inks only; misregistration on the headline only, never on body text; every screenshot printed as a duotone in the two inks, which fixes the mismatched OG images.
- **Strengths:** the loudest and most "artistic". The duotone solves the image problem.
- **Risks:** the poster-board grid fights fast scanning; fluorescent pink on paper fails contrast for text (it can only be a fill under black text). Overprint relies on `mix-blend-mode: multiply` (Flutter has `BlendMode.multiply`, so it ports).

### B. Signalizacija: wayfinding (recommended)

From the Zagreb school of graphic design and public wayfinding: EXAT 51, Picelj, Bućan's posters, tram line boards, railway departure boards. The six ways become **lines**, like a transit map: each has its own colour and pictogram, and every listing shows which lines stop at it.

- **Colour:** Signal white `#FFFFFF`, Ink `#000000`, then six line colours, one per way:
  Saznaj `#1E50A0` (blue), Prati odluke i novac `#FFC20E` (signal yellow), Zatraži i prijavi `#D52B1E` (red), Uključi se `#00843D` (green), Nauči `#E87722` (orange), Izgradi nešto `#6A3D9A` (violet). Base palette is white, ink, and the six lines; no other decorative colour.
- **Type:** one family, a signage grotesk. Candidates to test for Đđ and weight range: *Big Shoulders* (OFL; designed for Chicago's signage) for display with *Atkinson Hyperlegible Next* (OFL) for body; or one family across both. A paid option with a truly local voice: Typonine, the Zagreb foundry; worth a look if a budget appears.
- **Layout:** the home page is a departure board. "Želim [___]" sits on a black board at full width; the way chips under it are line badges (colour block plus pictogram plus name). Picking a way recolours the board and filters the list. The catalog is a list, not a card grid: each row is a stop, with line badges for its ways, title, one-line description, kind and region. Left-aligned throughout; type is the hierarchy, not boxes.

```
+--------------------------------------------------+
| [wordmark]               Katalog Bilješke O nama  |
| +----------------------------------------------+ |
| | Želim                                        | |
| | pratiti odluke i novac     (black board,     | |
| |                             yellow line bar)  | |
| +----------------------------------------------+ |
| [■ Saznaj][■ Prati][■ Zatraži][■ Uključi][■ …]   |
| [ search .......................... ] [Filteri 2]|
|                                                   |
| ■■ GONG                         Organizacija      |
|    Prati izbore i rad vlasti…   Hrvatska          |
| ---------------------------------------------     |
| ■  Imamo pravo znati            Alat              |
|    Zahtjevi za pristup informacijama…             |
+--------------------------------------------------+
```

- **Listing page (Read):** the line badges at the top like a station sign, then a quiet single column: description, "Otvori stranicu", Tema, Provjereno, Viđeno na. The screenshot goes lower and smaller, or is dropped.
- **Principles:**
  1. *Colour is information.* A line colour means a way, everywhere, on web and app. Nothing else uses those six colours.
  2. *Spend the boldness on the board.* The departure board headline is the one memorable thing; the list below is quiet and dense.
  3. *Sentence case on the signs.* Real signage is often all caps; here it isn't (readability, and all-caps labels are a generic tell).
  4. *The pictograms do work.* Six simple pictograms, one per way, drawn on one grid; they also become the app's navigation icons.
- **Strengths:** the metaphor *is* the filter model, so being bold and being easy to find point the same way. Local design heritage, not a borrowed style. Ports to Flutter almost one to one (flat colour, type, borders, icons). Sidesteps the screenshot problem.
- **Risks:** yellow needs ink text on top (white on yellow fails contrast). Six colours must stay distinguishable for colour-blind users; the pictogram and name always go with the colour, never the colour alone. Avoid "Yugo nostalgia" readings: the references are Zagreb design and public signage, not state symbols.

### C. Zin: photocopied zine

Cut-and-paste fanzine: photocopy texture, tape, mismatched scraps, handwriting.

- **Colour:** Toner `#000000`, Copy white `#F4F4F2`, Highlighter `#FF5FA2`, Correction tape `#FFFFFF`.
- **Type:** *Courier Prime* for body (OFL), cut-out display letters as images.
- **Layout:** collage spreads, each listing a scrap taped on.
- **Why it's ranked last:** it fights the primary job. Collage hides structure, a typewriter face at body size is tiring, and cut-out letters are images that break search, translation and the app. Keep it as a flavour for event notes at most (a "Bilješke" page could feel like a zine).

## 6. Review against the generic defaults

What the first pass produced and what changed:

- **A's paper** started as warm cream; that is default #1 on the list. Changed to a cool newsprint grey.
- **C's highlighter** started as acid yellow-green on black, close to default #2. Changed to pink on white, and C is not recommended anyway.
- **B's labels** started as tracked-out ALL-CAPS signage text (default #5). Changed to sentence case; the colour badge carries the "sign".
- **Card meta** today joins kind and organiser with middle dots ("Alat · GONG"), default #5. In B, kind and region become their own right-aligned column.
- **External links** end in "↗". That one carries information (leaves the site), so it stays, but as an icon with an accessible label, not appended text.
- **No numbered markers.** The six ways are not a sequence, so no "01 / 02". In B the lines are told apart by colour and pictogram.
- **No monospace for small labels**, in any direction.
- **Card grid with one radius and one shadow** (default #4), which the site uses today: B replaces it with a list; A with varied flyers.
- **Motion:** one moment only. In B, the board changes its headline when you pick a way (a short split-flap flip, off with reduced motion). The current auto-cycling headline stops cycling once the user picks a way; whether it should cycle at all is an open question (8).

## 7. What becomes the shared spec

Once a direction is chosen and mocked:

1. `PRODUCT.md` (project root): subject, audience, job, tone and modes from section 1. Impeccable and mobile-design both read it.
2. `DESIGN.md` (project root), in the DESIGN.md format: YAML tokens (colours including the six line colours, type roles, spacing, radius, components such as `line-badge`, `board`, `listing-row`), then Overview, Colors, Typography, Layout, Elevation & Depth, Shapes, Components, Do's and Don'ts. Written for both platforms: tokens are platform-neutral; web-only and Flutter-only notes go under each component.
3. Fonts in one place (`assets/fonts/`?), used by both `scripts/static/` and `pubspec.yaml`.
4. Way colours and pictograms become data: added to `data/ways.yaml` (`color`, `icon`), so `catalog.json` carries them and the app doesn't hard-code them. This is a data contract change; check whether it needs a `schemaVersion` bump (adding optional fields shouldn't).

## 8. Open questions

1. **Direction:** A, B or C, or a mix (for example B for the catalog, with A's duotone for images)?
2. **Pico:** keep it as a base or drop it? A bold system fights Pico's defaults; dropping it means writing perhaps 300 lines of CSS ourselves. Recommendation: drop it.
3. **Screenshots:** keep them on the home page at all? B works without them; listing pages can keep one.
4. **Cycling headline:** keep auto-cycling through the six ways, or show a static "Želim …" with the line badges as the answer?
5. **Dark mode for B:** a black board on a black page loses the board. Proposal: in dark mode the page is ink and the board inverts to white.

### Decisions (2026-11-28)

1. **Direction:** mock A and B side by side (home and one listing, phone and desktop) before choosing.
2. **Pico:** keep it. Override its variables with selectors that match Pico's own specificity (`:root:not([data-theme=dark])` and the dark-scheme pair); today's `:root` override loses, so the brand colour never reaches chips or buttons.
3. **Screenshots:** keep them on the home page, but process them into much smaller files (resized for the card width, `srcset`, modern format).
4. **Headline:** keep cycling until the user picks a way, then hold; static under reduced motion.
5. Dark mode for B: open until the mocks.

Audit baseline: `.impeccable/audit/2026-11-28T11-29-05Z__project.md` (site 13/20, app 9/20).

## 9. Next steps

1. You review this brief and answer section 8 (at least the direction).
2. Mock the home page and one listing page in Stitch for the chosen direction (or for A and B side by side), at phone and desktop widths.
3. Write `PRODUCT.md` and `DESIGN.md`.
4. Build on this branch: templates, CSS, pictograms, the `ways.yaml` fields.
5. Review with impeccable (critique, audit), then polish.
6. Fill the brand slots when the naming session settles.
7. Carry `DESIGN.md` to Flutter with mobile-design.
