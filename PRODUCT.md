# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

The static website (`scripts/templates/`, `scripts/static/`, built into `web_html/`) is designed first. The Android Flutter app ("Uradi sad", `lib/`) follows from the same `DESIGN.md`. It adopts the tokens, line colours and pictograms, and keeps Android and Material conventions for navigation, back, sheets and insets.

## Users

- **Primary:** citizens who already want to act and don't know where to start. Most arrive on a phone from a link someone shared.
- **Secondary:** people active in civic tech, who use it as a reference and send it to others.

## Product Purpose

A curated directory of Croatian (mostly Zagreb) and EU open data, civic tech and activism resources: about 50 listings, plus event notes from meetups such as ZGBit. Each listing answers "what can I *do* with this?"

**The job:** get someone from "Želim …" to the right listing in two taps. They pick a way to act, narrow it down if needed, and open the listing.

## Positioning

The catalog is organised by what a person wants to *do*, not by who publishes the resource. The six ways are Saznaj, Prati odluke i novac, Zatraži i prijavi, Uključi se, Nauči and Izgradi nešto. Every listing is curated and written in Croatian, and the event notes link back to the listings they mention ("Viđeno na").

## Operating Context

- One data source (`data/`) generates both the website and the app's `catalog.json`. The vocabularies (ways, domains, kinds, regions) are data, not code.
- Filter state lives in the URL (`zelim`, `tema`, `vrsta`, `mjesto`, `q`). Search uses Pagefind.
- The site is hosted on Vercel as static files with no build step. The app is distributed through Google Play.

## Capabilities and Constraints

- **Croatian diacritics:** every typeface must have č ć đ š ž and their capitals, including Đ, in every weight used.
- **Self-hosted fonts and no third-party CDNs.** The site is cookie-free and has a privacy page. Fonts are SIL OFL and bundled for both the web and Flutter.
- **Works without JavaScript:** the page shows the full catalog with no controls, and must look finished in that state.
- **Listing images** are Open Graph screenshots of very different sites. They stay on the home page, processed into small files and given one consistent treatment.
- **Portable to Flutter:** any effect that carries meaning must be reproducible without a web view (flat colour, type, borders, simple blend modes).
- **The brand is not settled:** the name, logo and brand colour are being worked out separately. `brand.name`, `brand.wordmark`, `brand.mark` and `colors.brand` are swappable slots (see `docs/designs/site-redesign-brief.md`, section 4).
- **Pico CSS stays as the base.** Overrides must match Pico's own selector specificity.

## Brand Commitments

- **Name:** "Uradi sad" for now (the `SITE_NAME` environment variable).
- **Nonpartisan:** the footer says the project is not tied to any party or institution. Avoid imagery read as party colours or as one political camp: no red star, šahovnica or raised fists.
- **Voice:** plain Croatian, second person, verbs first. Sentence case.

## Evidence on Hand

- Real listings: `data/sources.yaml` (about 50) with OG screenshots in `assets/screenshots/`.
- Event notes: `data/events/`.
- There are no testimonials, usage figures or press, and none should be invented.

## Product Principles

1. **Ways first:** every surface starts from what the person wants to do.
2. **Curated, not exhaustive:** each listing earns its place and says plainly what it is for.
3. **Neutral and trustworthy:** nonpartisan, no tracking, sources linked openly.
4. **One source, two surfaces:** the website and the app show the same data and the same vocabulary.

## Accessibility & Inclusion

- WCAG 2.2 AA contrast for all text, in both light and dark.
- Visible keyboard focus, and `prefers-reduced-motion` respected.
- Touch targets of at least 44 px (48 dp in the app).
- Readable at 320 px wide and at 200% zoom.
- Colour never carries meaning alone: a way's colour always comes with its pictogram and name.
