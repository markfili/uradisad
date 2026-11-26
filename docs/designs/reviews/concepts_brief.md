# HR AKTIVIZAM: notes, "uses" and a taxonomy redo

* **Author:** Marko Filipović
* **Date:** 2026-11-26

## Overview

HR AKTIVIZAM is a Flutter app (Android, web, desktop) that lists 44 Croatian civic-activism, civic-tech and open-data resources. The data is hand-curated in `data/sources.yaml`, built into JSON assets by shell scripts, bundled with the app, and refreshed from GitHub raw. There is no backend.

The next step is to turn it into a curated collection of Croatian and EU open data, civic tech and activism. It is aimed mainly at civic hackers who look for data and project ideas, and it should still work for citizens who want to get involved. It has four parts:

1. **Event notes.** A few notes a year about events and event series (for example the ZGBit series and its event #12). Each note links the listings that were presented, with a 1–2 sentence blurb about what was shown.
2. **"Uses".** Data portals and platforms (nipp.hr, OpenStreetMap, Alaveteli, Službeni glasnik) become listings of their own, and other listings point to them. A small set of technology tags may follow.
3. **Taxonomy redo.** Categories become data domains, for civic hackers. Paths become ways to act, for citizens.
4. **Content refresh.** All 44 descriptions and their classifications are cleaned up.

Constraints: one curator, a few notes a year, no backend, offline cache, Croatian content, scope "anything useful to people in Croatia" (Croatia + EU). There is no usage data yet; the app is about to be relaunched on Google Play.

## Analysis

Six review lenses looked at the concept: scope/YAGNI, data model, codebase, UX, content/taxonomy, and information structure. The main findings, merged and ranked:

### 1. Prerequisites the ideas depend on (blocking)

- **Listings have no stable ID.** The URL is the key everywhere: `lib/data/activism_source.dart:28-41`, `scripts/merge_sources.sh:43`, and `og_metadata.json`. `uses`, links from notes, and back-links all need a reference that survives a URL change. Several listings point to deep links or Google Sheets/Looker URLs, which tend to change (`data/sources.yaml:157`, `:174`).
- **Installed apps will silently stop updating when the taxonomy changes.** *(Update: there are no active installs, so today this only argues for adding `schemaVersion` before the first public release.)* Old versions fetch `assets/sources.json` and `assets/categories.json` from `main` (`lib/data/activism_api.dart:11-19`).
  - `ActivismCategory.fromJson` requires all four fields (`lib/data/activitsm_categories.dart:14-19`). If the shape of a category changes, parsing throws, the fetch fails, and the app stays on its bundled data without telling the user.
  - `_categoriesFromJson` drops category IDs it doesn't know (`lib/data/activism_source.dart:7`). If IDs are renamed, old apps show listings with no category chips.
  - New fields are safe, because unknown JSON keys are ignored. Renaming or removing things is not.
- **The fetch is hard-wired to exactly 3 files.** `_RawCatalog`, three cache keys and a `Future.wait` of 3 fetches live in `lib/data/source_repository.dart:12-18,56-60`. A missing file invalidates the cache (`:78-81`). Every new entity file would multiply this code, and fetching files separately can produce mixed versions, such as a note pointing at a listing that hasn't arrived yet.

### 2. The taxonomy is the real problem, not a missing feature

- **Categories mix three different things.** They hold tactics (lobbying, protests, coalition), causes (climate_action, refugee_rights) and methods or formats (open_data, app_development, documentary). That mix is why categories and paths overlap.
- **The two biggest categories don't separate anything.** `information` (26 listings) and `open_data` (23) appear together on about 20 listings. In practice they mean "this is a website".
- **11 of 25 categories are used by exactly one listing.** As filters they return a single card each. Several Croatian names read like translations ("Etičko potrošačko ponašanje", "Napori očuvanja").
- **The audience you chose can't find itself in the paths.** 13 of 44 listings have no path, and they are almost all the open-data ones (data.gov.hr, NPT, Poslovna, North Data, …). This shows paths really are a citizen axis, which supports splitting the two axes.
- **Paths are code, categories are data.** Paths are hardcoded in `lib/data/activism_path.dart:14-19`, so changing them needs an app release.
- **A data-domain axis doesn't describe everything.** It fits the ~25 data and tool listings. Organisations, communities and events need either an optional domain or a "topic of work" that reuses the same domain list.

### 3. The model already has overlapping, half-used fields

- **`type` is inconsistent.** `type: tool` is used for registers and viewers (`sources.yaml:72`, `:509`, `:385`). `type: information` appears exactly once (`:592`). None of `type`, `language`, `region` or `socials` is shown in the UI.
- **"Event" already exists.** Three listings have `type: event` (`:119` GONG programme, `:312` Srce DEI 2026, `:418` Bajsanje), so event notes and series would be a second meaning of the word. GONG's entry is a programme, not an event.
- **`group`** (`activism_source.dart:36`; values srce, bajs, grad_zagreb, predizborna_obecanja) already acts as a rough "organiser/family" grouping. The detail page prints it as a raw uppercase slug (`source_detail.dart:119-128`). It must not be overloaded as "series".

### 4. UI: filters are already at their limit

- **Mobile** already stacks two chip rows: paths, then all 25 categories (`mobile_layout.dart:87-172`). **Desktop** shows a wall of 25 pills (`desktop_layout.dart:66-79`). A third row for tags or uses would break both.
- **The filters behave inconsistently.** Choosing a path clears the selected categories, but choosing a category keeps the path (`filter_provider.dart:34-36`).
- **Search covers only the title and description** (`filter_provider.dart:68-73`), so "GIS", "ZGBit" or "nipp.hr" find nothing.
- **Nothing tells a first-time visitor what the app is for.** The sidebar opens with "PUTOVI" and the search hint says "Pretraži resurse…" (`desktop_layout.dart:47,149`).

### 5. Scope and demand (strongest counter-arguments)

- **No demand signal.** Every new feature assumes civic hackers want it, and nothing confirms that yet. The relaunch on Play is itself the cheapest test.
- **A permanent tag-extraction pipeline isn't worth it at 44–60 listings.** It would also repeat what produced the current taxonomy: AI-invented labels nobody checked. One curator can tag this many listings by hand.
- **A backend is not justified.** It would be the first server and spam/privacy surface, solving a problem that doesn't exist yet. Suggestions already go by email (`suggest_form.dart:107`), and a prefilled GitHub issue link is a no-backend upgrade.
- **"News" and "a few notes a year" can't coexist.** A news section is judged by how recent it is. An archive is judged by how useful it is.

### 6. Content quality

- **Description length** varies from 90 to 190 characters.
- **Promotional or dated words** appear: "Vodeća" (`:431`), "Najveća" (`:508`), "Prvo… na svijetu" (`:590`), and a year in a title (`:305`).
- **One sentence is ungrammatical** and looks machine-written (`:590`).
- **English leftovers** remain in titles (`:278`, `:292`).
- **`by` has problems.** It contains placeholders ("Nepoznat autor" `:191`, "Neformalni autor" `:479`, `:532`) and mixes creator, adapter and host (`:22`).
- **`description_source: editorial`** is on 17 of 44 listings, and nobody has decided what the other 27 mean.

## Content workflow: turning event notes into a note and listings

The curator's raw event notes and each project's web page feed **different fields**. They are never blended into one text.

| Source | Goes into | Rules |
| --- | --- | --- |
| Project web page (OG description + page text) | Listing description | Timeless. One sentence, 80–140 characters: what it is plus what you can do with it. No superlatives or years. The page text is only raw material for a draft; once the curator approves a description, it is never overwritten ("curated always wins"). |
| Curator's notes, per project | Note blurb | 1–2 sentences on what was shown or what stood out. Only facts present in the notes. Never repeats the description, because the note card already shows the listing's title, image and description. |
| Curator's notes, overall | Event summary | A short text about the event or series as a whole. |

**Routine per event**
1. The curator pastes raw notes (e.g. the ZGBit #12 text) into a session.
2. The existing OG fetch pulls each project page's title, description, image and page text.
3. An LLM session drafts a YAML diff:
   * new listing entries, only for projects not yet in the catalog, with description, domains, ways to act and `uses`;
   * the note, with its event summary and one blurb per project.
4. The curator reviews, edits or rejects parts of the diff, then commits. The build derives back-links, pages and link previews.

This is a one-off, curator-reviewed draft each time, not an automated pipeline. That is consistent with the decision against a tag-extraction pipeline.

**Drafting guardrails**
* Nothing that isn't in the notes or on the page. Unclear fragments get a `# TODO: ?` comment instead of a guess.
* Talk content is written as what was presented ("Pokazali su…"), not as verified fact.
* If a project is already listed, only the blurb and the back-link are added; its description stays untouched.
* Out-of-scope projects (e.g. BizRadar, if so decided) may appear in the blurb text without becoming listings.

**Example (ZaGreen; illustrative, page not fetched):**
* Description: "Karta toplinskih otoka Zagreba izrađena iz satelitskih, LiDAR i katastarskih podataka."
* Blurb: "Pokazali su kako se ravni krovovi i raslinje vide u podacima. Najzeleniji otok u gradu ispao je krov bolnice u Blatu."

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Stable slug IDs on every entity, and a versioned data contract that doesn't break installed apps.
  * A redone taxonomy:
    * `kind` (what it is: data, tool, organisation, community, event, reading).
    * Data domains (around 8, Croatian names, each mapped to an EU DCAT-AP theme).
    * Ways to act (around 5, verb-based, at most 2 per listing, stored as data, not code).
  * Resource listings plus a one-directional `uses` reference, with "Koriste ga" back-links derived automatically.
  * Event notes and event series, with "Viđeno na" back-links derived automatically. ZGBit #12 is the pilot.
  * A content refresh of all 44 listings against one style rule.
  * Search that also matches domains, `uses`, tags and note titles.
  * A one-line explanation for first-time visitors.
* **Out-of-Scope Non-Goals:**
  * A news feed or anything with a posting cadence.
  * A backend (Firebase, Supabase) for now.
  * An automated tag-extraction pipeline, or automatic tech-stack detection.
  * Calendars or upcoming-event listings (link to Meetup instead).
  * Mirroring data.gov.hr or data.europa.eu catalogs (link out instead).
  * The app's name (deferred).

## Alternatives Weighed

* **Keep the URL as the identifier.** Rejected: one URL change would break every `uses` reference and back-link.
* **Generated hash IDs.** Rejected: they're unreadable in YAML and in diffs.
* **Separate JSON files per entity, each fetched and cached on its own.** Rejected: it multiplies the 3-file plumbing and allows mixed-version snapshots.
* **One YAML file with sections for everything.** Rejected: it's unwieldy and gives noisy diffs. Use one file per entity kind, with events moving to a folder once there are more than about 10.
* **Notes mixed into the main list as cards.** Rejected: it turns the list into a feed, contradicts the archive framing, and breaks counts and filters.
* **Top-level tabs for listings, resources and notes.** Rejected: resources are listings, and a notes tab would mostly be empty at a few notes a year.
* **Tags or `uses` as a third filter row.** Rejected: filters are already at their limit. Use search plus chips on the detail page.
* **A single tag space with prefixes** (`domain:`, `act:`, `tech:`). Rejected: it weakens validation and the filter UI.
* **Adopting the 13 DCAT-AP themes directly as categories.** Rejected as the primary axis: GOVE would swallow about 15 listings, and there is no theme for geodata, business registers or civic-tech tools. Kept as a stored mapping instead.
* **Civic Tech Field Guide topics as the primary axis.** Rejected: too broad and activism-oriented for a data-domain axis. Kept as inspiration.
* **Deriving paths from domains.** Rejected: ways to act and data domains are independent, which is the reason for having two axes.
* **Reusing `group` as "series".** Rejected: `group` means organiser/family. Series is a recurring event.
* **A `status` enum.** Deferred: a `checked` date plus a link check covers it.
* **Splitting `by` into several fields.** Deferred until it's needed.
* **Technology tags before `uses`.** Deferred: `uses` may cover most of what tags would.
* **A permanent LLM extraction pipeline.** Rejected in favour of one-off, curator-reviewed suggestion passes.
* **Flutter web as the website.** Rejected: it serves one `index.html` for every URL, so shared links can't have their own previews. It also downloads several MB before it shows anything and can't be indexed by search engines.
* **Jaspr (Dart static site).** Not chosen for now, but kept as the fallback if JavaScript grows: it would share the models with the app, at the cost of a second framework and a repo restructure.
* **Pelican, django-distill/django-bakery, MkDocs, Lektor.** Rejected in favour of plain Jinja2. Pelican is built around Markdown articles, Django would mean running a whole project for a handful of pages, and MkDocs and Lektor target docs and CMS editing. Jinja2's syntax is close to Django's, so the templates would move to Django with few changes if that's ever needed.
* **Rotating labels on the filter chips.** Rejected: filter labels must stay put for scanning, screen readers and reduced motion. The rotating voices live in the headline instead.
* **Firebase or Supabase for suggestions.** Rejected for now in favour of mailto or a prefilled GitHub issue.

## Key Decisions & Staging for Next Steps

**Proposed order (each step can ship on its own):**

1. **Data contract first.**
   * Add slug IDs.
   * Add a `schemaVersion` to the manifest.
   * Publish one versioned bundle (e.g. `v2/catalog.json` with listings, resources, series, events and all vocabularies) for new app versions.
   * ~~Keep generating the legacy files for installed versions.~~ Not needed: there are no active installs and no public Play listing (confirmed 2026-11-26). The old `sources.json` and `categories.json` can be replaced outright. The `schemaVersion` stays, because it is cheap and protects the first real users from the next change.
2. **Merge step.** Move the merge logic from bash/yq/jq to Python (`scripts/suggest_assignments.py` already exists). Python makes joins, ID uniqueness, dangling-reference checks and the "≥2 listings" rule practical. Keep OG and screenshot fetching in bash. Every vocabulary is a data registry, and an unknown ID fails the build. The curated description always wins over OG text.
2a. **Static website + first note (moved up, 2026-11-26).** The same Python build renders Jinja2 templates into a static site, which replaces Flutter web:
   * the catalog page with Pagefind search and filters;
   * a page per listing;
   * note pages with Open Graph preview tags;
   * the privacy page.
   ZGBit #12 is the pilot note, published so its link can be shared. This is the first real use case and needs only steps 1–2.
3. **Taxonomy and content refresh together.**
   * Write the style rule first: one sentence, 80–140 characters, present tense, what it is plus what you can do with it, no superlatives or years.
   * Pilot it on 5 listings.
   * Then do LLM-suggested diffs in batches of about 10, which you accept or edit.
   * Migrate the 3 `type: event` listings.
   * Update `suggest_assignments.py` to the new vocabulary.
4. **Resources and `uses`**, starting with about 5 core data resources.
5. **Notes in the Android app.** The series is its own entity, and back-links are derived. Notes are featured on the home screen as an "Iz bilježaka" block, matching the website.
6. **Relaunch on Play, then review after about 3 months** (installs, suggestions received) before adding technology tags or anything larger.

**Decided during ideation:**
* The proposed order above is accepted (2026-11-26).
* New use case: today the curator copy-pastes text lists (names, links, descriptions) into messaging-app channels. The goal is to share a single link to the list instead.
* What gets shared is "here's what I found at an event", so the shared link is a note page. Whoever opens it should see a readable page with the related listings. This moves notes ahead of the taxonomy work: a note needs only IDs (step 1) and a page that renders.
* Link previews need real per-page HTML with meta tags, which the single-page Flutter web build can't provide. Shareable pages will be generated as static HTML by the Python build step, using an existing template library (not a home-made one), and hosted on a free static host.
* In a year the website, not the Android app, is expected to be the main surface.
* The website replaces the Flutter web build. It is a full static portal: the catalog, a page per listing, note pages, and filters and search. Python + Jinja2 templates generate HTML and CSS from the same data that feeds the Android app.
  * JavaScript stays minimal. Pagefind handles search and facet filters, built at build time and run in the browser. A classless or light CSS framework (e.g. Pico CSS) gives the base styles with no build step.
  * Fallback: if JavaScript grows into a real obstacle, revisit Jaspr (Dart, shares the models with the app).
  * Home page: the catalog with filters, as the app has today, plus a small featured block of the latest 2–3 notes. Most visitors will land on a note page from a shared link. Mitigation for a sparse archive: the block reads as "Iz bilježaka" (from the notes) with the event date shown small, never "Novo" or "prije N dana", and it is hidden when there are no notes. Assumed the same for the Android app home, for consistency.
  * The Play listing will need a privacy-policy URL. The static site should serve `web/privacy.html`'s content at a stable URL.
* Ways to act: each has a stable ID and one stable chip label (noun style). All three voices (imperative, first person, noun) are stored per ID and shown in a rotating "Želim …" headline above the catalog; tapping it selects that filter, and it is static under reduced motion. Proposed set, to be confirmed (max 2 per listing):

  | ID | Imperative | First person | Chip (noun) | Headline "Želim …" | Absorbs |
  | --- | --- | --- | --- | --- | --- |
  | `inform` | Saznaj | Tražim informacije | Informacije | saznati | `information`, `voting` (partly) |
  | `watch` | Prati odluke i novac | Pratim odluke i novac | Transparentnost | pratiti odluke i novac | path `vlast`, `media_advocacy` |
  | `request` | Zatraži i prijavi | Tražim odgovor | Zahtjevi i prijave | zatražiti odgovor | FOI tools, complaints, path `prava` (partly) |
  | `join` | Uključi se | Pridružujem se | Zajednica | se uključiti | `grassroots`, `coalition`, `protests`, `lobbying` |
  | `learn` | Nauči | Učim | Edukacija | naučiti | `public_education`, courses, schools |
  | `build` | Izgradi nešto | Radim projekt | Podaci i alati | nešto izgraditi | `open_data`, `app_development` |

  The current paths `okolis`, `grad` and `digitalno` are topics, not actions. They become data domains.
* Fields: `group` is renamed `organizer` and shown as a link. `region` is kept (useful for the Croatia + EU scope: Hrvatska / EU / city). `language` and `description_source` are dropped. (`socials` wasn't discussed and stays for now.)
  * Dropping `description_source` needs one fixed rule in its place. Today the merge lets the website's own Open Graph text win by default (`scripts/merge_sources.sh:65-76`), and only the 13 listings marked `editorial` show the curated text. The new rule: the curated description always wins, and OG text only fills a listing that has none yet. Without this, the content refresh and style rule would be overwritten by each site's marketing text on the next merge.
* Success check after ~3 months (proposed): visits to note pages compared with times shared, suggestions received, Play installs and 30-day retention, and whether the curator has stopped copy-pasting lists. Analytics: cookie-free, no banner. Preferred: host on Cloudflare Pages with its built-in Web Analytics; alternative: GitHub Pages + GoatCounter. Pricing and free tiers not re-checked on 2026-11-26.
* Domains: up to 2 per listing. Organisations and communities get a "topic of work" from the same domain list, so there is one vocabulary.
* Main audience: civic hackers. Citizens are second.
* Scope: Croatia + EU.
* Two axes: data domains (hackers) and ways to act (citizens). "Pratim vlast" is renamed.
* Notes are an archive, not news.
* Listing descriptions are timeless. Note blurbs hold what was shown at the talk.
* An event lists its listings, and back-links are derived.
* No backend for now.

**Open questions, resolved on 2026-11-26** (details under "Decided during ideation"):
1. Navigation: the website replaces Flutter web. Home = catalog + filters + an "Iz bilježaka" block; notes have their own pages.
2. Entry point: same as today, with latest notes featured. A rotating "Želim …" headline links to the ways to act.
3. Domains: up to 2 per listing; organisations get a topic of work.
4. Ways to act: 6 IDs with three voices each (table above), to be confirmed during the content refresh.
5. Old installs: none exist, so no legacy files.
6. Fields: `group` becomes `organizer`, `region` stays, `language` and `description_source` go, and the curated description always wins.
7. Toolchain: Python + Jinja2 for the merge and site build; Pagefind for search and filters; a light CSS framework (e.g. Pico CSS). Jaspr is the fallback.
8. Web: static pages, so every listing and note has its own shareable URL with preview tags.
9. Success check: see the proposal above; hosting (Cloudflare Pages vs GitHub Pages + GoatCounter) still to be picked.

**Hosting (leaning, 2026-11-26):** Cloudflare Pages with its built-in Web Analytics, on a subdomain of the curator's own `arilus.hr` (e.g. `<name>.arilus.hr`). Start with a single CNAME record at the current DNS provider, so the nameservers don't need to move. Check the free .hr domain's rules before moving the nameservers. Decide the subdomain (tied to the app name) before sharing the first note, so shared links never change.

**Still open:** the app's name, and with it the subdomain (deferred); the final wording of the 6 ways to act and the ~8 data domains.

## Superseded by the design draft (2026-11-26)

`design_draft.md` (steps 1–2a) overrides this brief on four points, confirmed by the owner:
* **Hosting:** the existing Vercel project (`uradisad.vercel.app`, already live) with Vercel Web Analytics, not Cloudflare Pages.
* **Website filters at launch:** search only until step 3, not the app's current filters.
* **Event files:** one file per note (`data/events/<id>.yaml`) from the start.
* **`organizer`:** shown as plain text until an organizer page exists.
